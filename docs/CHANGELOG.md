# Changelog

This changelog records notable project changes. Entries are grouped under the unreleased section until a release is made.

## Unreleased

### Added

- Added typed demo data models and an in-memory `DemoRepository` with local fixtures and basic operations.
- Added validation and guarded local state updates for loan applications, contract status, receipts, and extension requests.
- Added an app-scoped `DemoLoanReviewProvider` that simulates review outcomes with existing statuses: 60% approved (`1`), 25% still pending (`0`, retry), and 15% rejected (`91`). Each attempt is delayed by a random 5–20 seconds.
- Added six initial repository tests; expanded focused repository and provider coverage to 31 passing tests through validation and simulator work.
- Connected fixed and flexible plan application submission to the shared local demo repository and review simulator, with a clear demo-only disclaimer and no navigation to the backend-dependent Order page.
- Added fixed and flexible plan application widget-flow tests; the repository, simulator, and application-flow focused suites now pass 33 tests together.
- Connected OrderPage to local loan and repayment order data while preserving the existing cards; demo contract, settlement, and extension actions are read-only and do not call backend services.
- Replaced the order-detail contract fetch with a local demonstration notice and added OrderPage flow tests for local data, simulator refresh, and disabled backend actions.
- Added a local-only signature demonstration for approved demo loan orders. The signature pad only checks for drawn input; it does not save or upload signature data, create a contract PDF, or call backend services.
- Added local-only demo repayment receipt submission. It records the existing pending-confirmation status with a demo placeholder and does not upload a file, process payment, or enable extensions.
- Added an explicit Demo-session marker and isolated guest/demo HomePage and PersonalPage flows from backend profile, authorization, media collection, and upload calls. Demo logout now clears the local session.

### Notes

- The review simulator serves the Plan application flow, and OrderPage displays local orders. Eligible approved demo orders can update their local contract status through an explicitly labeled signature demonstration; real contract, settlement, and extension operations remain unavailable.
- Demo data and review state are in memory only and do not survive app process termination.
- The signature demonstration updates only the in-memory contract status; it has no legal effect and does not retain signature strokes.
- The Stage 2D-1 focused Order page and Repository suites passed 29 tests. `flutter analyze` reported 217 project issues; existing unused-import diagnostics remain in legacy Order page/card files.
- The Demo-session isolation suite and related Plan, Order, provider, and repository suites passed 44 tests together. `flutter analyze` reported 216 project issues and exited non-zero; diagnostics remain in legacy HomePage and PersonalPage code.
- A demo repayment receipt remains pending confirmation and does not mean payment or repayment completion. The state and placeholder are in memory only.
- The Stage 2C-2 focused Order, Plan, provider, and repository suites passed 36 tests; `flutter analyze` reported 233 project issues with no diagnostics in the modified Dart files.
- If an order is created while the provider is being disposed, it remains pending without a review timer.
- The repository, provider, Plan application, and read-only Order page focused suites passed 36 tests together.
- `flutter analyze` reported 241 project findings in the Stage 2C-1 validation run; existing unused-import diagnostics remain in legacy Order page/card files.
- A simulated review approval does not mean a real loan is approved, signed, or disbursed.
