# Development Log

# 開發日誌

This log records completed development phases, their scope, decisions, validation, and known follow-up work.

本日誌記錄已完成的開發階段、範圍、技術決策、驗證與已知後續工作；每個階段下方保留繁體中文標題與摘要以對照英文原文。

## Phase 0 — Project analysis and planning

## 階段 0 — 專案分析與規劃

**Date:** 2026-12-10

### Objective

### 目標

Understand the existing Flutter application and plan its transition to a standalone portfolio demo using local data.

了解既有 Flutter 應用程式，並規劃使用本機資料將其轉換為獨立作品集示範。

### Summary

### 摘要

- Reviewed the existing Flutter routes, providers, services, models, and UI workflows.
- Used the existing Graphify knowledge graph to orient the architecture review.
- Identified that the current feature pages and services still depend on the original HTTP APIs.
- Agreed to preserve the existing Flutter project and Provider, use local mock data, and avoid adding a backend or database.

### Files created, modified, or deleted

- None during this analysis phase.

### Technical decisions

### 技術決策

- Keep Provider and introduce local demo data incrementally.
- Preserve existing pages and workflows where practical.
- Disable sensitive automatic device-data collection in the standalone demo.

### Validation

### 驗證

- `flutter analyze`: 292 findings were reported: 99 warnings and 193 info-level findings.
- `flutter test`: the existing counter-template widget test failed because it expects counter UI that the app does not provide and pumps the app without its required `AuthProvider`.

### Known issues and unfinished work

### 已知問題與未完成工作

- The original backend APIs and external systems are unavailable.
- The application has not yet been converted to use local data.
- The existing widget test does not test the current application.

### Git commit

- No commit was created.

## Phase 1 — Establish the local demo data foundation

## 階段 1 — 建立本機示範資料基礎

**Date:** 2026-12-10

### Objective

### 目標

Add typed demo models, an in-memory repository, and focused repository tests without changing existing pages, providers, services, or dependencies.

### Summary

### 摘要

- Added typed models for demo users and sessions, merchants, loan plans, loan orders, repayment orders, repayment extensions, user profiles, and bank details.
- Added in-memory fixtures and operations for loading demo data, login/logout, profile updates, loan-order creation, receipt submission, and extension requests.
- Added six repository tests.
- No existing files or dependencies were changed.

### Files created

- `lib/models/demo_models.dart`
- `lib/repositories/demo_repository.dart`
- `test/repositories/demo_repository_test.dart`

### Technical decisions

### 技術決策

- Use Dart fixtures and in-memory state; do not add JSON assets or persistent storage in this phase.
- Keep the repository concrete and minimal, with no repository interfaces or alternate implementations.
- Preserve async method signatures for data loading and operations.

### Validation

### 驗證

- `dart format lib/models/demo_models.dart lib/repositories/demo_repository.dart test/repositories/demo_repository_test.dart`: completed; no further formatting changes were needed on the final run.
- `flutter test test/repositories/demo_repository_test.dart`: all 6 tests passed.
- `flutter test`: 6 tests passed and the existing `Counter increments smoke test` failed. It expects counter UI and pumps `MyApp` without the required `AuthProvider`.
- `flutter analyze`: 292 findings remained (99 warnings, 193 info-level findings); no findings were reported in the three new files.
- `git diff --check`: passed.

### Known issues and unfinished work

### 已知問題與未完成工作

- The demo repository is not yet connected to `AuthProvider`, routes, or UI.
- Existing feature pages and API services still depend on the original backend.
- Demo changes are in memory and do not persist across app restarts.
- The full test suite still includes a failing counter-template test.
- Phase 2 has not started.

### Git commit

- No commit was created.

## Phase 1 follow-up — Repository corrections and loan review simulator core

## 階段 1 後續 — Repository 修正與貸款審核模擬器核心

**Date:** 2026-12-10

### Objective

### 目標

Strengthen the in-memory demo repository and add an app-scoped, local-only loan review simulator without connecting it to existing feature UI.

### Summary

### 摘要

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

## 階段 2B — 本機方案申請整合

**Date:** 2026-12-10

### Objective

### 目標

Connect fixed and flexible plan application submission to the existing in-memory repository and loan review simulator, without entering the backend-dependent Order page.

### Summary

### 摘要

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

### 技術決策

- Keep repository validation as the authority for whether an application can be created; do not duplicate or change its business rules in the dialogs.
- Return a success result from each dialog so `LoanPlan` can update its local active-order overlay without routing to the still backend-dependent Order page.
- Keep review outcomes separate from contract signing, repayment-order creation, and disbursement.
- Leave the existing fixed-plan fixture unchanged. It is already marked as having an active order, so the default fixture remains unavailable for a new application.

### Validation

### 驗證

- `dart format lib/widgets/fixed_plan_dalog.dart lib/widgets/flexibled_plan_dialog.dart lib/widgets/loan_plan.dart test/widgets/plan_application_flow_test.dart`: completed; no further formatting changes were needed.
- `flutter test test/widgets/plan_application_flow_test.dart test/repositories/demo_repository_test.dart test/providers/demo_loan_review_provider_test.dart`: all 33 focused tests passed.
- `flutter analyze`: 251 project findings were reported. No diagnostics were reported in the new widget test or the added submission/disclaimer logic; existing `withOpacity` deprecation infos remain in legacy UI code in the touched widgets.
- `git diff --check`: passed before documentation updates; rerun after final documentation changes.
- The full test suite was not run.

### Known issues and unfinished work

### 已知問題與未完成工作

- `OrderPage`, HomePage operations, repayment, contract retrieval/signing, and other original backend-dependent flows remain outside this stage.
- Applications, active-order state, and review outcomes remain in memory and do not survive app process termination.
- A simulated approval is not a real loan approval and does not imply contract execution or funds disbursement.
- The default fixed-plan fixture is already active; changing its availability or clearing the active-order state requires a separately approved business rule.

### Git commit

- No commit was created.

## Stage 2C-1 — Read-only local Order page

## 階段 2C-1 — 唯讀本機訂單頁面

**Date:** 2026-12-10

### Objective

### 目標

Replace OrderPage's backend order loading with shared in-memory demo data while preventing the existing order cards from starting real contract, settlement, or extension operations.

### Summary

### 摘要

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

### 技術決策

- Use the already shared repository and review provider; keep the existing cards' legacy map inputs to minimize UI rewrites.
- Preserve the existing card layout and summary structure while identifying amounts, statuses, and due dates as synthetic demo values.
- Keep contract, settlement, and extension operations read-only until their local behavior and business rules receive separate approval. No local contract PDF is available, so the detail view explicitly says none is provided.
- Keep the repayment fixtures unchanged and do not create repayment orders when the loan simulator approves an application.

### Validation

### 驗證

- `dart format lib/routes/order_page.dart lib/widgets/order_progress_card.dart lib/widgets/order_ongoing_card.dart lib/widgets/order_detail_dialog.dart test/widgets/order_page_flow_test.dart`: completed.
- `flutter test test/widgets/order_page_flow_test.dart test/widgets/plan_application_flow_test.dart test/repositories/demo_repository_test.dart test/providers/demo_loan_review_provider_test.dart`: all 36 focused tests passed.
- `flutter analyze`: 241 project findings were reported. Existing unused-import diagnostics remain in legacy Order page/card files; no diagnostics were reported in the new Order page test or local order mapping.
- `git diff --check`: passed after the final documentation edits.
- The full test suite was not run.

### Known issues and unfinished work

### 已知問題與未完成工作

- OrderPage is read-only for contract signing, settlement, and extension. The existing dialogs and services remain unchanged and must not be reconnected without a separate approved local-demo design.
- HomePage operations and other non-Order features still use backend-dependent flows.
- The existing demo data is in memory only. Newly approved simulated loans do not automatically create repayment orders.
- No local contract PDF or local extension quote calculation is available; no fee or contract behavior was invented.

### Git commit

- No commit was created.

## Stage 2C-2 — Local signature demonstration

## 階段 2C-2 — 本機簽名示範

**Date:** 2026-12-10

### Objective

### 目標

Replace the backend-dependent contract-signing dialog in the demo Order flow with an explicit, local-only signature demonstration.

### Summary

### 摘要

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

## 階段 2D-1 — 本機示範還款收據

**Date:** 2026-12-10

### Objective

### 目標

Enable a clearly labeled local demo receipt-submission state for repayment orders without performing a real payment, selecting a file, or calling backend services.

### Summary

### 摘要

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

### 技術決策

- Reuse the shared `DemoRepository`; do not create a repository or provider instance.
- Use a non-file demo placeholder for the existing receipt-path field; remove image-picker and upload behavior from this dialog.
- Preserve status `11` as pending confirmation. Do not automatically approve a payment, alter balances, or mark repayment complete.
- Keep extension quotes, fees, dates, and submission behavior unchanged and unavailable in the demo UI.
- Guard the known conflicting state in which a receipt could otherwise overwrite a pending extension state.

### Validation

### 驗證

- `dart format lib/repositories/demo_repository.dart lib/routes/order_page.dart lib/widgets/order_ongoing_card.dart lib/widgets/paid_settle_dialog.dart test/repositories/demo_repository_test.dart test/widgets/order_page_flow_test.dart`: completed.
- `flutter test test/widgets/order_page_flow_test.dart test/repositories/demo_repository_test.dart`: all 29 tests passed.
- `flutter analyze`: reported 217 project issues and exited with a non-zero status. Existing unused-import diagnostics remain in `order_page.dart` and `order_ongoing_card.dart`; no diagnostics were reported in the repository logic, rewritten dialog, or focused tests.
- `git diff --check`: passed after the final documentation update.
- The full test suite was not run.

### Known issues and unfinished work

### 已知問題與未完成工作

- A submitted demo receipt remains at status `11`; there is no local confirmation, rejection, or completion flow.
- The `demo://receipt` placeholder is in-memory only and does not represent an image, transfer, or payment.
- Demo data and state do not survive app process termination.
- Extension pricing, quote generation, payment, and review remain unresolved and read-only.
- Newly approved loan applications still do not create repayment orders.

### Git commit

- No commit was created.

## Stage 2E — Demo session isolation

## 階段 2E — 示範工作階段隔離

**Date:** 2026-12-10

### Objective

### 目標

Keep guest and local Demo sessions away from backend profile, authorization, device-data collection, and upload flows.

### Summary

### 摘要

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

## Stage 3A — Release readiness audit

## 階段 3A — 發布就緒度稽核

**Date:** 2026-12-10

### Objective

Assess publication readiness without changing project files, dependencies, or bundled artifacts.

在不修改專案檔案、依賴或既有封裝產物的前提下，評估發布就緒度。

### Summary

- Found that the README was still the Flutter starter template and that no CI workflow existed at the time of the audit.
- Found 45 tests in total: 44 passed and the counter-template widget test failed because it did not match the app.
- `flutter analyze` reported 216 diagnostics (80 warnings and 136 infos).
- Identified seven tracked IPA artifacts totaling approximately 105 MB; their contents and suitability for public distribution were not assessed.
- Found Android release builds use the debug signing configuration, and the iOS Podfile target (13) differs from the Xcode project target (12).
- No files or dependencies were changed during this audit.

### Files created, modified, or deleted

- None during this analysis phase.

### Technical decisions

- Do not delete or inspect-release IPA artifacts without confirming distribution intent and contents.
- Do not change Android release signing or iOS minimum deployment versions without confirmed release and platform-support requirements.
- Address the stale widget test and missing CI separately in Stage 3B.

### Validation

- `flutter test`: 44 passed; the counter-template smoke test failed.
- `flutter analyze`: 216 diagnostics (80 warnings and 136 infos); command exited non-zero.
- Reviewed tracked IPA count and aggregate file size; no archive was modified or deleted.

### Known issues and unfinished work

- Tracked IPA artifacts still require an owner review before public distribution.
- Android release signing still uses the debug signing configuration.
- iOS deployment targets remain inconsistent; the required minimum platform version has not been selected.
- No commit was created.

## Stage 3B — Portfolio test and CI readiness

## 階段 3B — 作品集測試與 CI 就緒

**Date:** 2026-12-10

### Objective

### 目標

Replace the obsolete Flutter counter test and document a reproducible local test workflow for the portfolio demo.

### Summary

### 摘要

- Replaced the counter-template widget test with a startup smoke test that builds `MyApp` with the app's required providers and verifies the local guest home content.
- Added GitHub Actions to install Flutter 3.29.2 and run `flutter pub get` and the complete `flutter test` suite on pushes and pull requests.
- Rewrote the starter README with project overview, local run/test instructions, demo credentials, and safety boundaries.
- Kept analyzer diagnostics outside the CI gate while the existing baseline contains 216 warnings and infos.

### Files created and modified

- Created `.github/workflows/flutter-ci.yml`.
- Modified `test/widget_test.dart` and `README.md`.
- Updated `docs/CHANGELOG.md` and `docs/DEVELOPMENT_LOG.md`.
- No files were deleted.

### Technical decisions

### 技術決策

- Pin the workflow to Flutter 3.29.2, matching the locally verified Flutter/Dart toolchain and the project's Dart `^3.7.0` constraint.
- Keep CI focused on tests; do not hide or suppress the existing analyzer diagnostics.
- Document that demo data is synthetic and in-memory, that no real payment or contract is performed, and that extensions remain read-only.
- Do not add or upgrade dependencies.

### Validation

### 驗證

- `dart format test/widget_test.dart`: completed; no formatting changes were needed.
- `flutter test`: all 45 tests passed.
- `flutter analyze`: 216 diagnostics (80 warnings, 136 infos, no errors); command exited non-zero. No diagnostics were reported in `test/widget_test.dart`.
- GitHub Actions was not executed in this local environment; native Android/iOS builds were not run.
- `git diff --check`: passed after the final documentation update.

### Known issues and unfinished work

### 已知問題與未完成工作

- Analyzer cleanup remains separate; CI runs tests and the Android debug build but does not gate on analyzer diagnostics.
- Android release signing still uses the debug signing configuration, and the iOS deployment targets remain inconsistent.
- Seven old tracked IPA artifacts should be reviewed before publishing the repository.
- Demo data remains in memory; extension pricing and submission remain read-only.

### Git commit

- No commit was created.

## Stage 3C — Traditional Chinese documentation translations

## 階段 3C — 文件繁體中文翻譯

**Date:** 2026-12-10

### Objective

### 目標

Add Traditional Chinese translations below the English descriptions in the primary documentation files without removing or rewriting existing technical records.

在主要文件的英文描述下方新增繁體中文譯文，不刪除或改寫既有技術紀錄。

### Summary

### 摘要

- Added bilingual headings and translated prose to `docs/ARCHITECTURE.md`.
- Added Traditional Chinese translations for the changelog introduction, feature entries, and notes in `docs/CHANGELOG.md`.
- Added bilingual phase and section headings to `docs/DEVELOPMENT_LOG.md`, while preserving all original English records.

### Files modified

- `docs/ARCHITECTURE.md`
- `docs/CHANGELOG.md`
- `docs/DEVELOPMENT_LOG.md`

### Technical decisions

### 技術決策

- Preserve existing English text and technical identifiers exactly.
- Place Traditional Chinese translations immediately after the corresponding English prose or as a clearly labeled bilingual block.
- Keep code architecture and application behavior unchanged.

### Validation

### 驗證

- `git diff --check -- docs/ARCHITECTURE.md docs/CHANGELOG.md docs/DEVELOPMENT_LOG.md`: passed.
- No application code or dependency changes were made; Flutter tests were not required for this documentation-only phase.

### Known issues and unfinished work

### 已知問題與未完成工作

- Detailed English bullet lists in `docs/DEVELOPMENT_LOG.md` retain bilingual section headings but are not individually translated line by line.
- Future documentation entries should follow the English-first, Traditional Chinese-second format.

## Stage 3D — Native build readiness

## 階段 3D — 原生建置就緒

**Date:** 2026-12-10

### Objective

Resolve the machine-specific Android JDK configuration, validate native builds, and make the Android build environment reproducible in CI without upgrading dependencies or changing platform support targets.

移除機器限定的 Android JDK 設定、驗證原生建置，並在不升級依賴或變更平台支援最低版本的情況下，讓 CI 的 Android 建置環境可重現。

### Summary

- Removed the hard-coded Windows JDK path from `android/gradle.properties`.
- Confirmed the project uses Android Java/Kotlin target 17 and Kotlin Gradle plugin 1.8.22; this plugin does not accept JVM target 21.
- Updated GitHub Actions to select JDK 17 explicitly, run the full Flutter test suite, and build the `m00001` Android debug APK.
- Documented the JDK 17 requirement and Android debug build command in the README.
- Android debug APK build succeeded after temporarily configuring Flutter to use the installed JDK 17. The temporary Flutter setting was cleared after the build.
- The iOS Simulator build failed because Xcode 27.2 requires iOS deployment targets of at least 15, while the project and CocoaPods targets include lower versions. No target was raised because that would change supported iOS versions.
- No dependencies were upgraded and no IPA artifacts were deleted.

### Files created and modified

- Modified `.github/workflows/flutter-ci.yml`, `README.md`, `android/gradle.properties`, `docs/CHANGELOG.md`, and `docs/DEVELOPMENT_LOG.md`.
- No files were deleted.

### Technical decisions

- Keep JDK selection out of the committed Gradle properties; use an explicit JDK 17 in CI and document the local Flutter JDK requirement instead of committing a machine-specific path.
- Do not upgrade the Kotlin plugin or Android dependencies to target JVM 21.
- Do not raise the iOS deployment target until the intended minimum supported iOS version is confirmed.

### Validation

- `android/gradlew -p android assembleM00001Debug` with `JAVA_HOME` set to JDK 17: passed.
- `flutter build apk --debug --flavor m00001` with Flutter temporarily configured to use JDK 17: passed; output was `build/app/outputs/flutter-apk/app-m00001-debug.apk`.
- `flutter build apk --debug --flavor m00001` with only `JAVA_HOME` set to JDK 17: failed because Flutter selected Android Studio's JDK 21; this confirmed that Flutter's JDK setting must be explicit on this machine.
- `flutter build ios --simulator --no-codesign`: failed on Xcode deployment-target validation (minimum supported by installed Xcode is 15.0).
- `flutter test`: all 45 tests passed.
- `flutter analyze`: 216 diagnostics (80 warnings and 136 infos, no errors); command exited non-zero.
- `git diff --check`: passed after the final documentation and CI updates.
- GitHub Actions was not executed remotely.

### Known issues and unfinished work

- Local Android builds require Flutter to be configured to use JDK 17 when Android Studio supplies JDK 21.
- The iOS simulator build remains blocked until the project selects and applies a supported minimum iOS deployment target, including plugin targets.
- Android release signing remains configured to use the debug signing configuration.
- Seven tracked IPA artifacts remain for owner review before public distribution.
- No commit was created.

### Git commit

- No commit was created.

## Stage 4 — Release scope decision

## 階段 4 — 發布範圍決策

**Date:** 2026-12-10

### Objective

Confirm supported platforms and release-artifact requirements before changing platform build settings.

在變更平台建置設定前，確認支援平台與發布產物需求。

### Summary

- Selected Android and iOS support, with iOS 15 or later.
- Selected debug-demo only for Android; signed release APK/AAB work is out of scope.
- No IPA or source files were changed during this decision.

### Files created, modified, or deleted

- None during this decision phase.

### Technical decisions

- Keep extension behavior read-only.
- Defer Android release signing and binary-distribution decisions.
- Require iOS Simulator build verification before claiming iOS support.

### Validation

- Confirmed existing Android flavors/signing, iOS deployment targets, and tracked IPA count.
- No build or test was run during this decision phase.

### Known issues and unfinished work

- iOS deployment targets were inconsistent and below the installed Xcode minimum.
- Seven old IPA artifacts remained tracked and had not been assessed for public distribution.
- No commit was created.

## Stage 5 — Tracked IPA metadata audit

## 階段 5 — 已追蹤 IPA 中繼資料稽核

**Date:** 2026-12-10

### Objective

Review tracked IPA structure and signing-profile metadata without exposing identifiers or modifying the archives.

在不公開識別資料或修改封裝檔的前提下，檢視已追蹤 IPA 結構與簽署 profile 中繼資料。

### Summary

- Reviewed seven tracked IPA files totaling 105,000,370 bytes.
- All seven contained readable app metadata with `MinimumOSVersion` 12.0 and an embedded Ad Hoc provisioning profile.
- All embedded profiles were expired as of the audit date; each profile listed 6–7 registered devices.
- No device identifiers, team identifiers, or profile contents were printed or recorded.
- The archives were not modified or deleted.

### Files created, modified, or deleted

- None during this read-only audit.

### Technical decisions

- Do not distribute these old IPA files as current demo binaries.
- Do not remove the tracked archives without explicit approval.
- This audit covered ZIP structure, app minimum-version metadata, and profile type/expiry/device counts; it did not inspect all app binary contents for embedded credentials or other sensitive material.

### Validation

- Parsed ZIP entries and app `Info.plist` metadata for all seven archives.
- Decoded embedded provisioning profiles locally and reported only profile type, expiry status, and device counts.
- Confirmed the repository worktree remained unchanged after the audit.

### Known issues and unfinished work

- The seven IPA files remain tracked and contain expired Ad Hoc profiles with registered device identifiers.
- Full binary-content and distribution-rights review remains outstanding.
- No commit was created.

## Stage 6 — iOS deployment target alignment

## 階段 6 — iOS deployment target 對齊

**Date:** 2026-12-10

### Objective

Align iOS deployment targets to the selected minimum of iOS 15 and attempt a no-code-sign Simulator build without upgrading dependencies or changing signing.

將 iOS deployment target 對齊至已選定的最低 iOS 15，並在不升級依賴或變更簽署設定下嘗試免簽章 Simulator 建置。

### Summary

- Set the Podfile platform, Runner project configurations, Flutter framework minimum, and generated CocoaPods targets to iOS 15.0.
- CocoaPods updated only the Podfile checksum in `ios/Podfile.lock`; dependency versions and spec checksums were unchanged.
- The previous iOS deployment-target validation failures no longer appeared.
- Simulator builds remain blocked: Flutter 3.29.2 invokes `lipo -verify_arch` with both `arm64` and `x86_64`; Xcode 27.2's `lipo` rejects that combined invocation although the framework contains both architectures and each single-architecture check succeeds.
- The `m00001` Debug configuration resolves to the wrong product flavor. This was not changed because it is outside the approved deployment-target scope.
- No IPA files, release signing settings, or dependency versions were changed.

### Files created and modified

- Modified `ios/Podfile`, `ios/Runner.xcodeproj/project.pbxproj`, `ios/Flutter/AppFrameworkInfo.plist`, and `ios/Podfile.lock`.
- Updated `README.md`, `docs/CHANGELOG.md`, and `docs/DEVELOPMENT_LOG.md`.
- No files were deleted.

### Technical decisions

- Align app and plugin targets to iOS 15.0, matching the selected platform floor and installed Xcode requirement.
- Do not change bundle identifiers or upgrade Flutter/dependencies without a separate approved scope.
- Defer iOS Simulator CI and distribution claims until the local build blockers are resolved.

### Validation

- `flutter build ios --simulator --no-codesign --flavor m00001`: failed at `debug_unpack_ios` architecture verification after deployment-target warnings were resolved.
- `flutter build ios --simulator --debug --no-codesign --flavor m00001`: failed with the same architecture verification error.
- `ARCHS=arm64 flutter build ios --simulator --debug --no-codesign --flavor m00001`: Flutter/Xcode retained the configured multi-architecture list and failed identically.
- Direct `xcodebuild` with `ARCHS=arm64` bypassed the Flutter CLI check but failed because the `camera_avfoundation` module could not be resolved; this was not a successful app build.
- Direct `xcodebuild` using the CocoaPods workspace, single `arm64`, and a temporary bundle-ID override bypassed the Flutter CLI check but failed app Info.plist validation because `NSBonjourServices` and `NSLocalNetworkUsageDescription` were missing.
- `lipo -info` confirmed both `arm64` and `x86_64`; individual `lipo -verify_arch` checks passed, while the combined check failed under Xcode 27.2.
- `xcodebuild -showBuildSettings` confirmed the `m00001` Debug configuration resolves to a different flavor identifier; the Release configuration resolves to `m00001`.
- GitHub Actions was not executed remotely.

### Known issues and unfinished work

- The iOS Simulator build cannot be claimed as passing until Flutter/Xcode architecture validation is resolved.
- The `m00001` Debug configuration's flavor mapping needs separate review and approval.
- The tracked IPA files remain unmodified; their future retention or removal still needs owner approval.
- No commit was created.

## Stage 7 — Flutter toolchain upgrade

## 階段 7 — Flutter 工具鏈升級

**Date:** 2026-12-10

### Objective

Move the project and CI from Flutter 3.29.2 to Flutter 3.44.9, preserve direct dependency constraints, verify the existing test and Android build paths, and determine whether the Xcode 27.2 iOS `lipo` blocker is resolved.

將專案與 CI 從 Flutter 3.29.2 升至 Flutter 3.44.9，保留直接依賴約束，驗證現有測試與 Android 建置流程，並確認 Xcode 27.2 的 iOS `lipo` 阻礙是否解除。

### Summary

- Pinned GitHub Actions to Flutter 3.44.9 and changed dependency installation to `flutter pub get --enforce-lockfile`.
- Regenerated `pubspec.lock` for the Dart SDK bundled with Flutter 3.44.9. Ten transitive package resolutions changed; `pubspec.yaml` constraints and direct dependencies were not changed.
- Kept the Android compatibility flags added by Flutter's migrator; the debug APK build succeeds with the existing Gradle, Android Gradle Plugin, and Kotlin versions, though Flutter reports upcoming minimum-version requirements.
- Flutter 3.44.9 contains the upstream per-architecture `lipo` verification fix. The iOS Simulator build did not complete, so this fix is not yet verified end to end.
- The default iOS attempt stopped during Swift Package Manager migration because the custom Xcode project has no discoverable Flutter PBXGroup. With SPM migration disabled, the build selected the `m00003` product for the `m00001` flavor and compiled against stale Flutter 3.29.2 artifacts, failing in Flutter's `semantics.dart` with `No named parameter with the name 'elevation'`.
- Reverted the automatic UIScene/AppDelegate/Info.plist and LLDB scheme edits produced by the failed iOS attempt. Kept the CocoaPods lockfile's Flutter podspec checksum update; pod versions did not change.
- Existing iOS flavor and SDK path issues remain outside this phase; no Gradle, Android Gradle Plugin, Kotlin, or app dependency constraints were upgraded.

### Files created and modified

- Modified `.github/workflows/flutter-ci.yml`, `pubspec.lock`, `android/gradle.properties`, and `ios/Podfile.lock`.
- Updated `README.md`, `docs/CHANGELOG.md`, and this development log.
- No files were created or deleted. No commit was created.

### Technical decisions

- Selected Flutter 3.44.9 as the smaller upgrade that contains the upstream Xcode 27 multi-architecture `lipo` fix and remains compatible with the project's existing Gradle version for Android debug builds.
- Allowed SDK-driven updates to `pubspec.lock`, but did not change `pubspec.yaml` or upgrade direct dependencies.
- Deferred iOS flavor mapping, machine-specific SDK root, and Swift Package Manager integration fixes to a separately approved native configuration phase.
- Preserved the existing minimum iOS deployment target of 15.0 and did not alter signing or tracked IPA archives.

### Validation

- `flutter pub get`: passed.
- `flutter pub get --enforce-lockfile`: passed.
- `flutter test`: passed, 45 tests.
- `flutter analyze`: exited with diagnostics; 220 total (80 warnings, 140 infos, 0 errors).
- `flutter build apk --debug --flavor m00001`: passed using JDK 17.
- `flutter build ios --simulator --debug --no-codesign --flavor m00001`: failed during SPM migration with `Unable to find Flutter PBXGroup`.
- Retrying with `FLUTTER_SWIFT_PACKAGE_MANAGER=false` did not produce an iOS build; it exposed the existing `m00001` to `m00003` flavor mismatch and stale Flutter 3.29.2 framework artifacts.
- `git diff --check`: passed.
- GitHub Actions was not executed remotely.

### Known issues and unfinished work

- iOS Simulator build remains unverified; existing Xcode flavor mapping and SDK-path configuration must be reviewed in a separate phase before claiming the Xcode 27 `lipo` issue is resolved.
- Existing analyzer diagnostics remain and were not modified in this upgrade phase.
- Android tooling versions emit upcoming compatibility warnings; upgrading them was intentionally excluded.
- No commit was created.

## 階段 7 — Flutter 工具鏈升級（繁體中文）

### 目標

將專案與 CI 從 Flutter 3.29.2 升至 Flutter 3.44.9，保留直接依賴約束，驗證既有測試及 Android 建置流程，並確認 Xcode 27.2 的 iOS `lipo` 阻礙是否已解除。

### 摘要

- 將 GitHub Actions 固定使用 Flutter 3.44.9，並將依賴安裝改為 `flutter pub get --enforce-lockfile`。
- 依 Flutter 3.44.9 隨附的 Dart SDK 重新產生 `pubspec.lock`；10 個傳遞依賴解析版本變更，未修改 `pubspec.yaml` 約束或直接依賴。
- 保留 Flutter migrator 加入的 Android 相容性旗標；使用現有 Gradle、Android Gradle Plugin 與 Kotlin 版本可成功建置 debug APK，但 Flutter 提示未來的最低版本要求。
- Flutter 3.44.9 已包含上游逐架構 `lipo` 驗證修正；iOS Simulator 建置未完成，因此尚未端對端驗證此修正。
- 預設 iOS 嘗試在 Swift Package Manager 遷移時失敗，因自訂 Xcode project 找不到 Flutter PBXGroup。停用 SPM 遷移後，建置仍將 `m00001` flavor 對應至 `m00003` product，並使用過期的 Flutter 3.29.2 framework artifacts；最後在 Flutter `semantics.dart` 發生 `No named parameter with the name 'elevation'`。
- 已還原失敗 iOS 嘗試自動產生的 UIScene、AppDelegate、Info.plist 及 LLDB scheme 變更；保留 CocoaPods lockfile 中 Flutter podspec checksum 更新，pod 版本未變更。
- 既有 iOS flavor 與 SDK 路徑問題不屬於本階段；未升級 Gradle、Android Gradle Plugin、Kotlin 或 app 依賴約束。

### 建立與修改檔案

- 修改 `.github/workflows/flutter-ci.yml`、`pubspec.lock`、`android/gradle.properties` 與 `ios/Podfile.lock`。
- 更新 `README.md`、`docs/CHANGELOG.md` 與本開發紀錄。
- 未建立或刪除檔案，未建立 commit。

### 技術決策

- 選用 Flutter 3.44.9：它是包含 Xcode 27 多架構 `lipo` 修正的較小升級，且與專案現有 Gradle 版本相容，可建置 Android debug APK。
- 允許 SDK 導致的 `pubspec.lock` 更新，但不修改 `pubspec.yaml` 或升級直接依賴。
- 將 iOS flavor 對應、機器限定 SDK root 及 Swift Package Manager 整合修正延後至另行核准的原生設定階段。
- 保留現有 iOS 最低 deployment target 15.0；未修改簽署設定或已追蹤 IPA 封裝。

### 驗證

- `flutter pub get`：通過。
- `flutter pub get --enforce-lockfile`：通過。
- `flutter test`：通過，45 項測試。
- `flutter analyze`：因診斷以非零狀態結束；共 220 項（80 項警告、140 項提示、0 項錯誤）。
- `flutter build apk --debug --flavor m00001`：使用 JDK 17 建置通過。
- `flutter build ios --simulator --debug --no-codesign --flavor m00001`：在 SPM 遷移階段因 `Unable to find Flutter PBXGroup` 失敗。
- 設定 `FLUTTER_SWIFT_PACKAGE_MANAGER=false` 重試仍未能產生 iOS build；確認存在 `m00001` 對應到 `m00003` 的 flavor 問題及過期 Flutter 3.29.2 framework artifacts。
- `git diff --check`：通過。
- 未遠端執行 GitHub Actions。

### 已知問題與未完成工作

- iOS Simulator build 尚未驗證；在宣稱 Xcode 27 `lipo` 問題已解決前，需另階段檢視既有 Xcode flavor 對應及 SDK 路徑設定。
- 既有 analyzer 診斷仍存在，本升級階段未修改相關程式碼。
- Android 工具鏈版本會發出即將遇到相容性門檻的警告；本次刻意不升級。
- 未建立 commit。

## Stage 9 — iOS flavor and SDK configuration

## 階段 9 — iOS flavor 與 SDK 設定

**Date:** 2026-12-10

### Objective

Correct the `m00001` Debug Xcode configuration, remove machine-specific Flutter paths, and retry the iOS Simulator build without allowing automatic SPM or UIScene migrations.

修正 `m00001` Debug Xcode 設定、移除機器限定 Flutter 路徑，並在停用自動 SPM 與 UIScene 遷移的情況下重試 iOS Simulator 建置。

### Summary

- Corrected the Runner `Debug-m00001` target to use the `m00001` bundle identifier, Info.plist, and app icon, matching its flavor xcconfig.
- Removed hard-coded `FLUTTER_ROOT` and `FLUTTER_APPLICATION_PATH` values from the `Release-m00003` configuration so it can inherit the generated Flutter settings.
- Preserved the previously selected iOS 15 deployment target, CocoaPods integration, AppDelegate, Info.plist, and Xcode scheme. Flutter added LLDB init entries to the scheme during build; those automatic edits were removed.
- `xcodebuild -showBuildSettings` now reports the correct `m00001` bundle identifier, Info.plist, app icon, and Flutter 3.44.9 root for `Debug-m00001`.
- Cleared generated Flutter build caches and reran dependency resolution. The seven tracked IPA archives are outside those generated directories and were not touched.
- The iOS build now identifies the product as `com.loan.test7.m00001`, but the kernel snapshot still compiles against Flutter 3.29.2 `semantics.dart` and fails with `No named parameter with the name 'elevation'`, despite Xcode settings and engine artifacts resolving to Flutter 3.44.9.
- A VS Code Dart language server process using the global Flutter 3.29.2 SDK is active. It is a likely source of the generated package-config mismatch, but the writer was not conclusively identified. The lockfile and package config were restored using Flutter 3.44.9 afterward.
- Kept CocoaPods; disabled automatic Flutter migrations for the validation attempt with `FLUTTER_SWIFT_PACKAGE_MANAGER=false` and `FLUTTER_UISCENE_MIGRATION=false`.

### Files created and modified

- Modified `ios/Runner.xcodeproj/project.pbxproj`; this file retains the earlier iOS 15 target changes.
- Updated `README.md`, `docs/CHANGELOG.md`, and this development log.
- `pubspec.lock` retains the approved Flutter 3.44.9 transitive resolutions. No files were created or deleted; no commit was created.

### Technical decisions

- Set the Debug target metadata to the matching m00001 values already defined by its flavor xcconfig; did not change scheme actions or app lifecycle behavior.
- Removed only machine-specific Flutter SDK/application paths from `Release-m00003`; retained other existing build settings.
- Used Flutter 3.44.9 explicitly and disabled automatic SPM/UIScene migrations to keep the existing CocoaPods project and tracked iOS files unchanged.
- Did not modify the global Flutter installation, workspace-specific VS Code settings, or tracked IPA archives.

### Validation

- `flutter clean`: completed; only generated build/cache directories were cleaned.
- `flutter pub get --enforce-lockfile`: passed after restoring the 3.44.9 lockfile.
- `xcodebuild -project ios/Runner.xcodeproj -scheme m00001 -configuration Debug-m00001 -sdk iphonesimulator -showBuildSettings`: confirmed the corrected m00001 metadata and Flutter 3.44.9 root.
- `FLUTTER_SWIFT_PACKAGE_MANAGER=false FLUTTER_UISCENE_MIGRATION=false flutter build ios --simulator --debug --no-codesign --flavor m00001`: failed at kernel snapshot compilation because it resolved Flutter 3.29.2 `semantics.dart`.
- `flutter test` was not rerun; this phase changed only Xcode configuration and did not modify Dart sources.
- `git diff --check`: passed.
- GitHub Actions was not executed remotely.

### Known issues and unfinished work

- iOS Simulator build remains blocked by mixed generated Flutter SDK/package configuration. The active VS Code Dart language server should be switched to Flutter 3.44.9 and restarted before another build attempt; its contribution to rewriting package configuration is likely but unconfirmed.
- Flutter's build added automatic LLDB scheme settings, which were removed; tracked AppDelegate and Info.plist were not changed.
- No commit was created.

## 階段 9 — iOS flavor 與 SDK 設定（繁體中文）

### 目標

修正 `m00001` Debug Xcode 設定、移除機器限定 Flutter 路徑，並在不允許自動 SPM 或 UIScene 遷移的情況下重試 iOS Simulator 建置。

### 摘要

- 將 Runner 的 `Debug-m00001` target 修正為使用 `m00001` bundle identifier、Info.plist 與 app icon，與 flavor xcconfig 一致。
- 從 `Release-m00003` 設定移除硬編碼的 `FLUTTER_ROOT` 與 `FLUTTER_APPLICATION_PATH`，使其可繼承產生的 Flutter 設定。
- 保留先前選定的 iOS 15 deployment target、CocoaPods 整合、AppDelegate、Info.plist 與 Xcode scheme。Flutter 建置時曾自動加入 scheme 的 LLDB init 設定，已移除這些自動變更。
- `xcodebuild -showBuildSettings` 現在確認 `Debug-m00001` 使用正確的 `m00001` bundle identifier、Info.plist、app icon 與 Flutter 3.44.9 root。
- 清除產生的 Flutter build cache 並重新解析依賴。7 個已追蹤 IPA 都位於產生目錄之外，未受影響。
- iOS build 現在顯示產品為 `com.loan.test7.m00001`，但 kernel snapshot 仍使用 Flutter 3.29.2 的 `semantics.dart`，並以 `No named parameter with the name 'elevation'` 失敗；Xcode 設定與 engine artifacts 則解析至 Flutter 3.44.9。
- 發現 VS Code Dart language server 正使用全域 Flutter 3.29.2 SDK。它可能造成產生的 package config 不一致，但尚未能確定實際寫入者。之後已使用 Flutter 3.44.9 還原 lockfile 與 package config。
- 保留 CocoaPods；驗證時使用 `FLUTTER_SWIFT_PACKAGE_MANAGER=false` 與 `FLUTTER_UISCENE_MIGRATION=false` 停用 Flutter 自動遷移。

### 建立與修改檔案

- 修改 `ios/Runner.xcodeproj/project.pbxproj`；此檔案仍包含先前的 iOS 15 target 變更。
- 更新 `README.md`、`docs/CHANGELOG.md` 與本開發紀錄。
- `pubspec.lock` 保留核准的 Flutter 3.44.9 傳遞依賴解析結果。未建立或刪除檔案，未建立 commit。

### 技術決策

- 將 Debug target metadata 設為其 flavor xcconfig 已定義的 m00001 值；未修改 scheme actions 或 app lifecycle 行為。
- 僅移除 `Release-m00003` 中機器限定的 Flutter SDK／專案路徑，保留其餘既有 build settings。
- 明確使用 Flutter 3.44.9，並停用自動 SPM／UIScene 遷移，以保留既有 CocoaPods 專案及追蹤中的 iOS 檔案。
- 未修改全域 Flutter 安裝、VS Code workspace 專屬設定或已追蹤 IPA。

### 驗證

- `flutter clean`：完成；僅清理產生的 build/cache 目錄。
- `flutter pub get --enforce-lockfile`：還原 3.44.9 lockfile 後通過。
- `xcodebuild -project ios/Runner.xcodeproj -scheme m00001 -configuration Debug-m00001 -sdk iphonesimulator -showBuildSettings`：確認 m00001 metadata 與 Flutter 3.44.9 root 正確。
- `FLUTTER_SWIFT_PACKAGE_MANAGER=false FLUTTER_UISCENE_MIGRATION=false flutter build ios --simulator --debug --no-codesign --flavor m00001`：kernel snapshot 編譯時解析至 Flutter 3.29.2 的 `semantics.dart`，建置失敗。
- 未重跑 `flutter test`；本階段僅修改 Xcode 設定，未修改 Dart 原始碼。
- `git diff --check`：通過。
- 未遠端執行 GitHub Actions。

### 已知問題與未完成工作

- iOS Simulator build 仍受混用的 Flutter SDK/package configuration 阻擋。再次建置前，應將 VS Code Dart language server 切換至 Flutter 3.44.9 並重新啟動；它是否造成 package config 重寫尚未完全證實。
- Flutter 建置曾自動加入 LLDB scheme 設定，已移除；追蹤中的 AppDelegate 與 Info.plist 未變更。
- 未建立 commit。
