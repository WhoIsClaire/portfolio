# Changelog

This changelog records notable project changes. Entries are grouped under the unreleased section until a release is made.

## Unreleased

### Added

- Added typed demo data models and an in-memory `DemoRepository` with local fixtures and basic operations.
- Added validation and guarded local state updates for loan applications, contract status, receipts, and extension requests.
- Added an app-scoped `DemoLoanReviewProvider` that simulates review outcomes with existing statuses: 60% approved (`1`), 25% still pending (`0`, retry), and 15% rejected (`91`). Each attempt is delayed by a random 5–20 seconds.
- Added six initial repository tests; expanded focused repository and provider coverage to 31 passing tests through validation and simulator work.

### Notes

- The review simulator is not yet connected to the Plan or Order UI.
- Demo data and review state are in memory only and do not survive app process termination.
- If an order is created while the provider is being disposed, it remains pending without a review timer.
- `flutter analyze` continues to report 292 existing project issues; no diagnostics were reported in the new simulator logic.
