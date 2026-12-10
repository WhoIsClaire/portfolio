# Architecture

This document describes the architecture supported by the current source code, including local demo login, Plan data and applications, local signature demonstration, and Order data. Other feature flows still depend on the original backend.

## Current application

### Startup

`lib/main.dart` runs the Flutter app inside a `MultiProvider` that creates `AuthProvider`, one app-scoped `DemoRepository`, and one `DemoLoanReviewProvider` that receives that repository instance. `MyApp` builds a `MaterialApp` whose initial page is `HomePage`.

### Main code areas

- `lib/routes/` contains the home, login, plan, order, personal, and password-reset pages.
- `lib/widgets/` contains reusable interface elements, order cards, dialogs, and upload widgets.
- `lib/providers/` contains `AuthProvider`, the app-scoped `DemoLoanReviewProvider`, and authorization-related device-data handling.
- `lib/services/` contains feature-specific services, most of which currently make HTTP requests to the original backend.
- `lib/models/` contains a small number of models; many service and page data flows use `Map<String, dynamic>`.

### Current data flow

```text
main.dart
  └── MultiProvider
        ├── AuthProvider
        ├── DemoRepository ── DemoLoanReviewProvider
        └── MaterialApp / routes
              ├── LoginPage ── DemoRepository.login ── AuthProvider
              ├── HomePage ── DemoRepository merchant / profile (guest and demo)
              ├── PlanPage ── DemoLoanReviewProvider ── DemoRepository
              │     └── LoanPlan
              │           ├── FixedPlanDialog ── createLoanOrder
              │           └── FlexiblePlanDialog ── createLoanOrder
              │                 └── DemoLoanReviewProvider ── review timers
              ├── OrderPage ── DemoRepository ── loan / repayment orders
              │     ├── DemoLoanReviewProvider notifications refresh loan orders
              │     ├── eligible loan ── SignatureDialog ── DemoLoanReviewProvider
              │                               └── DemoRepository guarded status update
              │     └── repayment ── PaidSettleDialog ── DemoRepository
              │                               └── pending receipt status `11`
              ├── PersonalPage ── DemoRepository profile (read-only demo)
              └── Other existing pages and dialogs
                    └── Existing feature services
                          └── Original HTTP APIs
```

Login uses the app-scoped repository to authenticate the local demo credentials and marks the resulting `AuthProvider` session as demo-only. The session source is explicit; pages do not infer it from the demo token value. Both the guest HomePage and a demo-session HomePage load merchant data locally; a demo session also loads profile readiness from `DemoRepository` without invoking backend user-data or authorization services. Demo logout clears the local repository session and AuthProvider fields.

`PersonalPage` displays the synthetic profile from the shared repository in a read-only demo view. Its demo branch does not fetch backend profile data, request permission, collect media, or expose the personal-data upload action. The existing remote profile and upload paths remain for non-demo sessions. `PlanPage` loads local plans and profile readiness through the app-scoped demo provider/repository. The existing `LoanPlan` widget adapts the typed plan data to its legacy map inputs. Fixed and flexible dialogs submit through the shared `DemoLoanReviewProvider`; successful local submission closes the dialog and updates the plan card's active-order indicator rather than navigating to `OrderPage`.

The local application flow preserves existing fee calculations and amount selection/validation. Repository validation remains authoritative. The dialogs identify the flow as a local demonstration and explain that no real application or disbursement occurs. Creating a local order does not sign a contract or create a repayment order.

`OrderPage` loads loan and repayment orders from the shared in-memory repository and adapts typed models to the existing order-card map fields. The app-scoped review provider notifies the page when loan review state changes, allowing it to reload the local loan list. Demo statuses are labeled as simulated. For an approved demo loan in a contract state accepted by the repository, the user can open a local signature demonstration. The signature pad verifies that the user drew a stroke, but the application does not export, retain, or transmit the signature. On explicit confirmation, the provider delegates to the repository's guarded contract-status update and notifies the page to reload. This changes only in-memory demo state; it does not create or sign a real contract and has no legal effect.

For an eligible local repayment order with no pending receipt or extension action, the user can explicitly record a demo receipt submission. The app passes a `demo://receipt` placeholder to `DemoRepository.submitRepaymentReceipt`, which sets status `11`; no image is selected or uploaded, and no payment is made. `OrderPage` reloads the repayment list after submission. The pending status is not automatically approved or cleared. Extension controls remain disabled. The order-detail dialog displays local details and an explicit no-contract-PDF notice instead of fetching a PDF.

Existing non-demo feature paths still contain API calls and parse backend responses. Real contract retrieval/signing, actual settlement/receipt upload, extension quotes and submissions, and other features remain backend-dependent or unavailable through the demo Order page. Guest and demo HomePage startup no longer fetches merchant data remotely, and demo HomePage/PersonalPage flows do not invoke automatic device-data collection or the remote profile/upload services. The local receipt demonstration and signature demonstration also remain local-only.

### External and device integrations

The source still includes HTTP API calls, URL launching, document downloads, file uploads, and device-related features involving permissions, contacts, call logs, location, photos, camera, and video. The demo and guest HomePage paths skip automatic permission collection; the demo PersonalPage hides the real media collection and upload controls. Other non-demo paths may still use the existing integrations.

## Phase 1 local demo foundation and review simulator

The local demo foundation includes:

- Typed demo models in `lib/models/demo_models.dart`.
- A concrete in-memory `DemoRepository` in `lib/repositories/demo_repository.dart`.
- Repository tests in `test/repositories/demo_repository_test.dart`.

The repository provides local fixtures and operations for demo sessions, merchant and plan data, profile data, loan orders, and repayment orders. Loan application amounts are checked against both maximum fields, duplicate applications are blocked while a plan is marked active, and receipt/extension operations validate their inputs and pending states. Receipt submission sets status `11` and stores only an in-memory demo placeholder; it rejects a second pending receipt and blocks while an extension status `2` or a pending extension record exists. Extension submission still requires caller-supplied fee and dates; no local quote calculation or approval/completion transition is provided. Review updates only accept an existing pending loan order and the approved status `1` or rejected status `91`.

`DemoLoanReviewProvider` owns the review timers and uses the shared repository. After each random 5–20 second delay, it selects among 60% approved (`1`), 25% still pending (`0`, which schedules another attempt), and 15% rejected (`91`). It does not simulate disbursement, sign a contract, create repayment orders, or call backend services. Timers are keyed per order, guarded against duplicate callbacks, and cancelled when the provider is disposed.

The review simulator remains app-scoped and serves the Plan application flow. OrderPage reads the resulting local loan-order state; its signature and repayment demonstrations are separate, explicit local status transitions and do not cause the review simulator to sign contracts, process payments, or create repayment orders.

Demo repository records, review state, contract status, and repayment receipt status are in memory only; they do not survive app process termination. Signature strokes are used only to validate the local demonstration interaction and are not retained. The demo receipt placeholder is not a real image or payment record. If an order is created while the provider is being disposed, it remains at status `0` with its plan marked active and no review timer. The repository does not delete or roll back that order. The active-plan flag is not cleared automatically because no terminal-state release rule has been established.

The focused repository, provider, Plan application, and Order page suites passed 36 tests together in Stage 2C-2, including the local signature flow. The Stage 2D-1 Order page and Repository suites passed 29 tests. `flutter analyze` reported 217 project issues in Stage 2D-1; the Stage 2C-2 and Stage 2C-1 validation runs reported 233 and 241 findings respectively.
