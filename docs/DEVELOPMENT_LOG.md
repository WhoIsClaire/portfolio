# Development Log

This log records completed development phases, their scope, decisions, validation, and known follow-up work.

## Phase 0 — Project analysis and planning

**Date:** 2026-12-10

### Objective

Understand the existing Flutter application and plan its transition to a standalone portfolio demo using local data.

### Summary

- Reviewed the existing Flutter routes, providers, services, models, and UI workflows.
- Used the existing Graphify knowledge graph to orient the architecture review.
- Identified that the current feature pages and services still depend on the original HTTP APIs.
- Agreed to preserve the existing Flutter project and Provider, use local mock data, and avoid adding a backend or database.

### Files created, modified, or deleted

- None during this analysis phase.

### Technical decisions

- Keep Provider and introduce local demo data incrementally.
- Preserve existing pages and workflows where practical.
- Disable sensitive automatic device-data collection in the standalone demo.

### Validation

- `flutter analyze`: 292 findings were reported: 99 warnings and 193 info-level findings.
- `flutter test`: the existing counter-template widget test failed because it expects counter UI that the app does not provide and pumps the app without its required `AuthProvider`.

### Known issues and unfinished work

- The original backend APIs and external systems are unavailable.
- The application has not yet been converted to use local data.
- The existing widget test does not test the current application.

### Git commit

- No commit was created.

## Phase 1 — Establish the local demo data foundation

**Date:** 2026-12-10

### Objective

Add typed demo models, an in-memory repository, and focused repository tests without changing existing pages, providers, services, or dependencies.

### Summary

- Added typed models for demo users and sessions, merchants, loan plans, loan orders, repayment orders, repayment extensions, user profiles, and bank details.
- Added in-memory fixtures and operations for loading demo data, login/logout, profile updates, loan-order creation, receipt submission, and extension requests.
- Added six repository tests.
- No existing files or dependencies were changed.

### Files created

- `lib/models/demo_models.dart`
- `lib/repositories/demo_repository.dart`
- `test/repositories/demo_repository_test.dart`

### Technical decisions

- Use Dart fixtures and in-memory state; do not add JSON assets or persistent storage in this phase.
- Keep the repository concrete and minimal, with no repository interfaces or alternate implementations.
- Preserve async method signatures for data loading and operations.

### Validation

- `dart format lib/models/demo_models.dart lib/repositories/demo_repository.dart test/repositories/demo_repository_test.dart`: completed; no further formatting changes were needed on the final run.
- `flutter test test/repositories/demo_repository_test.dart`: all 6 tests passed.
- `flutter test`: 6 tests passed and the existing `Counter increments smoke test` failed. It expects counter UI and pumps `MyApp` without the required `AuthProvider`.
- `flutter analyze`: 292 findings remained (99 warnings, 193 info-level findings); no findings were reported in the three new files.
- `git diff --check`: passed.

### Known issues and unfinished work

- The demo repository is not yet connected to `AuthProvider`, routes, or UI.
- Existing feature pages and API services still depend on the original backend.
- Demo changes are in memory and do not persist across app restarts.
- The full test suite still includes a failing counter-template test.
- Phase 2 has not started.

### Git commit

- No commit was created.

## Phase 1 follow-up — Repository corrections and loan review simulator core

**Date:** 2026-12-10

### Objective

Strengthen the in-memory demo repository and add an app-scoped, local-only loan review simulator without connecting it to existing feature UI.

### Summary

- Added loan amount validation against both maximum fields and blocked duplicate applications while a plan is marked active.
- Added validation for receipt paths and extension requests, and guarded local contract and loan review status updates.
- Added copy operations needed to update immutable loan and repayment order state.
- Registered one `DemoRepository` and one `DemoLoanReviewProvider` at the app root.
- Added a simulated review after an inclusive random delay of 5–20 seconds per attempt:
  - 60% sets the existing approved status `1`.
  - 25% leaves the order at pending status `0` and schedules another attempt.
  - 15% sets the existing rejection status `91`.
- The provider owns per-order timers, prevents duplicate scheduling, and cancels outstanding timers when disposed.
- The simulator does not call backend services, sign contracts, or create repayment orders.

### Files created, modified, or deleted

- Created `lib/providers/demo_loan_review_provider.dart`.
- Created `test/providers/demo_loan_review_provider_test.dart`.
- Modified `lib/main.dart`, `lib/models/demo_models.dart`, `lib/repositories/demo_repository.dart`, and `test/repositories/demo_repository_test.dart`.
- No files were deleted.

### Technical decisions

- Keep repository data and simulator state in memory; no persistence dependency was added.
- Use only the existing loan status codes `0`, `1`, and `91` for this simulation. Pending review remains status `0`; no disbursement status is simulated.
- Keep timers in the app-scoped provider rather than route widgets so route navigation does not restart review attempts.
- Do not clear `hasActiveOrder` based on an assumed terminal-state rule.

### Validation

- `dart format` on the simulator and focused-test files: completed.
- `flutter test test/providers/demo_loan_review_provider_test.dart test/repositories/demo_repository_test.dart`: all 31 focused tests passed.
- `flutter analyze`: 292 project issues remain; no diagnostics were reported in the new simulator logic.
- `git diff --check`: passed.
- The full test suite was not rerun during this follow-up.

### Known issues and unfinished work

- The simulator provider is not yet connected to the Plan or Order UI; those flows continue to use their existing data sources.
- Demo data and review results do not survive app process termination.
- If an order is created while the provider is being disposed, the repository retains it at status `0` with its plan marked active, but no review timer is scheduled. The order is not deleted or rolled back.
- The active-plan flag is not cleared after review because no release rule has been established.
- UI integration remains future work; no later phase was started here.

### Git commit

- No commit was created.

## Stage 2B — Local plan application integration

**Date:** 2026-12-10

### Objective

Connect fixed and flexible plan application submission to the existing in-memory repository and loan review simulator, without entering the backend-dependent Order page.

### Summary

- Replaced the backend submission calls in the fixed and flexible plan dialogs with `DemoLoanReviewProvider.createLoanOrder`, reusing the app-scoped provider and repository.
- Preserved existing plan display, fee calculations, selected amount behavior, and flexible-plan amount validation.
- After successful local creation, close the dialog and update the plan card's active-order indicator instead of navigating to `OrderPage`.
- Added a visible local-demo disclaimer before submission and a success message that clarifies the application is not a real approval or disbursement.
- Added widget-flow tests for fixed and flexible applications, including pending status, selected amount, simulator scheduling, active-plan indication, and staying on the Plan screen.
- No repository fixtures, backend services, Order page, contract-signing flow, or repayment behavior were changed.

### Files created and modified

- Created `test/widgets/plan_application_flow_test.dart`.
- Modified `lib/widgets/fixed_plan_dalog.dart`, `lib/widgets/flexibled_plan_dialog.dart`, and `lib/widgets/loan_plan.dart`.
- Updated `docs/DEVELOPMENT_LOG.md`, `docs/CHANGELOG.md`, and `docs/ARCHITECTURE.md`.
- No files were deleted.

### Technical decisions

- Keep repository validation as the authority for whether an application can be created; do not duplicate or change its business rules in the dialogs.
- Return a success result from each dialog so `LoanPlan` can update its local active-order overlay without routing to the still backend-dependent Order page.
- Keep review outcomes separate from contract signing, repayment-order creation, and disbursement.
- Leave the existing fixed-plan fixture unchanged. It is already marked as having an active order, so the default fixture remains unavailable for a new application.

### Validation

- `dart format lib/widgets/fixed_plan_dalog.dart lib/widgets/flexibled_plan_dialog.dart lib/widgets/loan_plan.dart test/widgets/plan_application_flow_test.dart`: completed; no further formatting changes were needed.
- `flutter test test/widgets/plan_application_flow_test.dart test/repositories/demo_repository_test.dart test/providers/demo_loan_review_provider_test.dart`: all 33 focused tests passed.
- `flutter analyze`: 251 project findings were reported. No diagnostics were reported in the new widget test or the added submission/disclaimer logic; existing `withOpacity` deprecation infos remain in legacy UI code in the touched widgets.
- `git diff --check`: passed before documentation updates; rerun after final documentation changes.
- The full test suite was not run.

### Known issues and unfinished work

- `OrderPage`, HomePage operations, repayment, contract retrieval/signing, and other original backend-dependent flows remain outside this stage.
- Applications, active-order state, and review outcomes remain in memory and do not survive app process termination.
- A simulated approval is not a real loan approval and does not imply contract execution or funds disbursement.
- The default fixed-plan fixture is already active; changing its availability or clearing the active-order state requires a separately approved business rule.

### Git commit

- No commit was created.

## Stage 2C-1 — Read-only local Order page

**Date:** 2026-12-10

### Objective

Replace OrderPage's backend order loading with shared in-memory demo data while preventing the existing order cards from starting real contract, settlement, or extension operations.

### Summary

- OrderPage now loads loan and repayment orders from the app-scoped `DemoRepository`; it does not create another repository or call the order-list APIs.
- Adapted `LoanOrder` and `RepaymentOrder` data to the existing order-card map fields and reload loan orders when the review provider notifies about a state change.
- Added loading, retryable error, and empty states for the local order lists.
- Marked loan review states and repayment summaries as demo data; the repayment card no longer labels a synthetic repayment fixture as an actual disbursement.
- Disabled contract signing, settlement, and extension controls in the read-only demo cards.
- Changed the order-detail dialog to display local order details and a no-contract-PDF disclaimer instead of fetching and downloading a backend contract.
- Added OrderPage widget tests for local loan/repayment display, provider refresh, safe disabled actions, and the local contract placeholder.
- Did not modify Repository/Provider implementations, API services, signature/payment/extension dialogs, fixtures, or other routes.

### Files created and modified

- Created `test/widgets/order_page_flow_test.dart`.
- Modified `lib/routes/order_page.dart`, `lib/widgets/order_progress_card.dart`, `lib/widgets/order_ongoing_card.dart`, and `lib/widgets/order_detail_dialog.dart`.
- Updated `docs/DEVELOPMENT_LOG.md`, `docs/CHANGELOG.md`, and `docs/ARCHITECTURE.md`.
- No files were deleted.

### Technical decisions

- Use the already shared repository and review provider; keep the existing cards' legacy map inputs to minimize UI rewrites.
- Preserve the existing card layout and summary structure while identifying amounts, statuses, and due dates as synthetic demo values.
- Keep contract, settlement, and extension operations read-only until their local behavior and business rules receive separate approval. No local contract PDF is available, so the detail view explicitly says none is provided.
- Keep the repayment fixtures unchanged and do not create repayment orders when the loan simulator approves an application.

### Validation

- `dart format lib/routes/order_page.dart lib/widgets/order_progress_card.dart lib/widgets/order_ongoing_card.dart lib/widgets/order_detail_dialog.dart test/widgets/order_page_flow_test.dart`: completed.
- `flutter test test/widgets/order_page_flow_test.dart test/widgets/plan_application_flow_test.dart test/repositories/demo_repository_test.dart test/providers/demo_loan_review_provider_test.dart`: all 36 focused tests passed.
- `flutter analyze`: 241 project findings were reported. Existing unused-import diagnostics remain in legacy Order page/card files; no diagnostics were reported in the new Order page test or local order mapping.
- `git diff --check`: passed after the final documentation edits.
- The full test suite was not run.

### Known issues and unfinished work

- OrderPage is read-only for contract signing, settlement, and extension. The existing dialogs and services remain unchanged and must not be reconnected without a separate approved local-demo design.
- HomePage operations and other non-Order features still use backend-dependent flows.
- The existing demo data is in memory only. Newly approved simulated loans do not automatically create repayment orders.
- No local contract PDF or local extension quote calculation is available; no fee or contract behavior was invented.

### Git commit

- No commit was created.

## Stage 2C-2 — Local signature demonstration

**Date:** 2026-12-10

### Objective

Replace the backend-dependent contract-signing dialog in the demo Order flow with an explicit, local-only signature demonstration.

### Summary

- Added a local signature demonstration for approved demo loan orders whose contract state is accepted by the existing repository guard.
- The user must draw a stroke and explicitly confirm before the local contract status is updated.
- The signature canvas is used only to check for drawn input. No signature image is generated, retained, or uploaded, and no contract PDF is created or fetched.
- The app-scoped provider delegates the transition to `DemoRepository` and notifies OrderPage so the local order state refreshes.
- The demonstration clearly states that it is not a real contract and has no legal effect.
- Updated the OrderPage flow test to cover the empty-signature guard, explicit local submission, and refreshed demo status.

### Files modified

- `lib/providers/demo_loan_review_provider.dart`
- `lib/widgets/signature_dialog.dart`
- `lib/widgets/order_progress_card.dart`
- `test/widgets/order_page_flow_test.dart`
- `docs/DEVELOPMENT_LOG.md`
- `docs/CHANGELOG.md`
- `docs/ARCHITECTURE.md`

### Technical decisions

- Reuse the app-scoped `DemoLoanReviewProvider` and existing repository status guard; do not create another repository or alter status mappings.
- Check the signature controller's local non-empty state instead of encoding a signature image.
- Keep the legacy backend service files unchanged; the local demonstration does not call them.
- Do not create a contract document, persist signature strokes, or trigger settlement, extension, or repayment behavior.

### Validation

- `dart format lib/providers/demo_loan_review_provider.dart lib/widgets/signature_dialog.dart lib/widgets/order_progress_card.dart test/widgets/order_page_flow_test.dart`: completed.
- `flutter test test/widgets/order_page_flow_test.dart test/widgets/plan_application_flow_test.dart test/providers/demo_loan_review_provider_test.dart test/repositories/demo_repository_test.dart`: all 36 focused tests passed.
- `flutter analyze`: reported 233 project issues and exited with a non-zero status; no diagnostics were reported in the modified Dart files. The Stage 2C-1 log recorded 241 findings.
- `git diff --check`: passed after the final documentation update.
- The full test suite was not run.

### Known issues and unfinished work

- The local contract status and all demo data remain in memory and do not survive app process termination.
- No local contract PDF is provided, and signature strokes are deliberately not saved.
- This demonstration does not sign a real contract, authorize a loan, or trigger disbursement.
- Settlement, extension, repayment, and other backend-dependent flows remain outside this stage.

### Git commit

- No commit was created.

## Stage 2D-1 — Local demo repayment receipt

**Date:** 2026-12-10

### Objective

Enable a clearly labeled local demo receipt-submission state for repayment orders without performing a real payment, selecting a file, or calling backend services.

### Summary

- Added a demo-only receipt confirmation dialog that uses the app-scoped `DemoRepository` and a `demo://receipt` placeholder.
- A confirmed demo submission updates the repayment order to the existing pending-confirmation status `11`; it does not imply payment or repayment completion.
- OrderPage reloads the repayment list after a successful local submission.
- Kept extension actions disabled and added a repository guard preventing receipt submissions while an extension status `2` or pending extension record exists.
- Added repository and OrderPage flow tests for the conflict guard, local status update, refresh, disclaimer, and continued read-only extension behavior.

### Files modified

- `lib/repositories/demo_repository.dart`
- `lib/routes/order_page.dart`
- `lib/widgets/order_ongoing_card.dart`
- `lib/widgets/paid_settle_dialog.dart`
- `test/repositories/demo_repository_test.dart`
- `test/widgets/order_page_flow_test.dart`
- `docs/DEVELOPMENT_LOG.md`
- `docs/CHANGELOG.md`
- `docs/ARCHITECTURE.md`

### Technical decisions

- Reuse the shared `DemoRepository`; do not create a repository or provider instance.
- Use a non-file demo placeholder for the existing receipt-path field; remove image-picker and upload behavior from this dialog.
- Preserve status `11` as pending confirmation. Do not automatically approve a payment, alter balances, or mark repayment complete.
- Keep extension quotes, fees, dates, and submission behavior unchanged and unavailable in the demo UI.
- Guard the known conflicting state in which a receipt could otherwise overwrite a pending extension state.

### Validation

- `dart format lib/repositories/demo_repository.dart lib/routes/order_page.dart lib/widgets/order_ongoing_card.dart lib/widgets/paid_settle_dialog.dart test/repositories/demo_repository_test.dart test/widgets/order_page_flow_test.dart`: completed.
- `flutter test test/widgets/order_page_flow_test.dart test/repositories/demo_repository_test.dart`: all 29 tests passed.
- `flutter analyze`: reported 217 project issues and exited with a non-zero status. Existing unused-import diagnostics remain in `order_page.dart` and `order_ongoing_card.dart`; no diagnostics were reported in the repository logic, rewritten dialog, or focused tests.
- `git diff --check`: passed after the final documentation update.
- The full test suite was not run.

### Known issues and unfinished work

- A submitted demo receipt remains at status `11`; there is no local confirmation, rejection, or completion flow.
- The `demo://receipt` placeholder is in-memory only and does not represent an image, transfer, or payment.
- Demo data and state do not survive app process termination.
- Extension pricing, quote generation, payment, and review remain unresolved and read-only.
- Newly approved loan applications still do not create repayment orders.

### Git commit

- No commit was created.

## Stage 2E — Demo session isolation

**Date:** 2026-12-10

### Objective

Keep guest and local Demo sessions away from backend profile, authorization, device-data collection, and upload flows.

### Summary

- Added an explicit Demo-session flag to `AuthProvider`; local login sets it and Demo logout clears the local repository session and auth fields.
- Guest and Demo HomePage flows load merchant data from the shared `DemoRepository`. Demo sessions load local profile readiness and skip backend user-data and automatic permission/data-collection calls.
- Demo PersonalPage displays a synthetic read-only profile and does not expose personal media upload controls or call remote profile services.
- Prevented a Demo login that requires a password reset from entering the backend-dependent reset page.
- Added widget tests covering guest startup, Demo login, reset-required Demo login, PersonalPage isolation, and local logout.

### Files created and modified

- Modified `lib/providers/auth_provider.dart`, `lib/routes/login_page.dart`, `lib/routes/home_page.dart`, and `lib/routes/personal_page.dart`.
- Created `test/widgets/demo_session_isolation_test.dart`.
- Updated `docs/DEVELOPMENT_LOG.md`, `docs/CHANGELOG.md`, and `docs/ARCHITECTURE.md`.
- No files were deleted.

### Technical decisions

- Use an explicit `isDemoSession` flag; do not infer session type from the synthetic token.
- Preserve the app-scoped `DemoRepository` and use its existing merchant, profile, and logout methods.
- Keep non-Demo backend code paths unchanged. Demo profile editing, photo/video capture, and upload remain unavailable.
- Preserve the extension flow as read-only.

### Validation

- `dart format lib/providers/auth_provider.dart lib/routes/login_page.dart lib/routes/home_page.dart lib/routes/personal_page.dart test/widgets/demo_session_isolation_test.dart`: completed.
- `flutter test test/widgets/demo_session_isolation_test.dart test/widgets/order_page_flow_test.dart test/widgets/plan_application_flow_test.dart test/repositories/demo_repository_test.dart test/providers/demo_loan_review_provider_test.dart`: all 44 tests passed.
- `flutter analyze`: reported 216 project issues and exited with a non-zero status. Existing diagnostics remain in legacy HomePage and PersonalPage code; no diagnostics were reported in the new AuthProvider, LoginPage, or Demo isolation test code.
- `git diff --check`: passed after the final documentation update.
- The full test suite was not run.

### Known issues and unfinished work

- Non-Demo sessions retain the existing backend-dependent HomePage and PersonalPage paths.
- Demo profile data and session state remain in memory and do not persist across app restarts.
- Resetting a Demo password is intentionally unavailable; a reset-required Demo login remains on the login screen with an explanation.
- Extension pricing, submission, and state transitions remain unavailable and read-only.

### Git commit

- No commit was created.
