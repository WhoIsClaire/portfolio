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
