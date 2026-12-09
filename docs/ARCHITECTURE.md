# Architecture

This document describes the architecture supported by the current source code, including the app-scoped demo repository and loan review simulator. The simulator is not yet connected to the application UI.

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
              └── Existing pages and dialogs
                    └── Existing feature services
                          └── Original HTTP APIs
```

Pages use `AuthProvider` for shared session-related values. Existing feature services perform API requests and parse response data, which pages then use to update local widget state. The app-scoped demo repository and review provider are currently separate from those UI data flows.

### External and device integrations

The current source includes HTTP API calls, URL launching, document downloads, file uploads, and device-related features involving permissions, contacts, call logs, location, photos, camera, and video. These integrations are still present in the existing application code.

## Phase 1 local demo foundation and review simulator

The local demo foundation includes:

- Typed demo models in `lib/models/demo_models.dart`.
- A concrete in-memory `DemoRepository` in `lib/repositories/demo_repository.dart`.
- Repository tests in `test/repositories/demo_repository_test.dart`.

The repository provides local fixtures and operations for demo sessions, merchant and plan data, profile data, loan orders, and repayment orders. Loan application amounts are checked against both maximum fields, duplicate applications are blocked while a plan is marked active, and receipt/extension operations validate their inputs and pending states. Review updates only accept an existing pending loan order and the approved status `1` or rejected status `91`.

`DemoLoanReviewProvider` owns the review timers and listens to the shared repository. After each random 5–20 second delay, it selects among 60% approved (`1`), 25% still pending (`0`, which schedules another attempt), and 15% rejected (`91`). It does not simulate disbursement, sign a contract, create repayment orders, or call backend services. Timers are keyed per order, guarded against duplicate callbacks, and cancelled when the provider is disposed.

**The simulator is app-scoped but is not yet connected to the Plan or Order UI.** Existing pages and services continue to use their current API-backed flows.

Demo repository records and review state are in memory only; they do not survive app process termination. If an order is created while the provider is being disposed, it remains at status `0` with its plan marked active and no review timer. The repository does not delete or roll back that order. The active-plan flag is not cleared automatically because no terminal-state release rule has been established.

The focused repository and provider test suites contain 31 passing tests. `flutter analyze` continues to report 292 project issues, with no diagnostics in the new simulator logic.
