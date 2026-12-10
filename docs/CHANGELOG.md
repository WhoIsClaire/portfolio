# Changelog

# 變更紀錄

This changelog records notable project changes. Entries are grouped under the unreleased section until a release is made.

本變更紀錄記載專案的重要變更；在正式發佈前，條目會集中列於未發佈區段。

## Unreleased

## 未發佈

### Added

### 新增

- Added Traditional Chinese translations below English descriptions in `docs/ARCHITECTURE.md`, `docs/CHANGELOG.md`, and `docs/DEVELOPMENT_LOG.md`.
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
- Replaced the stale counter-template test with an app-startup smoke test and added a Flutter 3.29.2 GitHub Actions workflow for tests and Android debug builds using JDK 17.
- Removed the machine-specific Windows JDK path from Android Gradle properties and documented the JDK 17 requirement for Android builds.
- Replaced the starter README with portfolio demo setup instructions, local credentials, and demo limitations.

繁體中文：
- 在 `docs/ARCHITECTURE.md`、`docs/CHANGELOG.md` 與 `docs/DEVELOPMENT_LOG.md` 的英文描述下方新增繁體中文譯文。
- 新增具型別的示範資料模型，以及包含本機 fixture 與基本操作的記憶體內 `DemoRepository`。
- 新增貸款申請、合約狀態、收據與展期請求的驗證及受保護本機狀態更新。
- 新增應用程式層級的 `DemoLoanReviewProvider`，沿用既有狀態模擬審核結果：60% 核准（`1`）、25% 維持待審（`0`，重試）及 15%拒絕（`91`）；每次嘗試隨機等待 5–20 秒。
- 新增 6 項 repository 初始測試；透過驗證與模擬器工作將 repository 與 provider 的重點測試擴充至 31 項通過測試。
- 將固定與彈性方案申請提交連接至共用的本機示範 repository 與審核模擬器；畫面清楚標示僅限示範，且不導向仍依賴後端的訂單頁面。
- 新增固定與彈性方案申請元件流程測試；repository、模擬器與申請流程重點套件合計通過 33 項測試。
- 將 `OrderPage` 連接至本機貸款與還款訂單資料，同時保留既有卡片；示範合約、結清與展期操作皆為唯讀，不會呼叫後端服務。
- 將訂單詳情的合約取得操作替換為本機示範提示，並新增本機資料、模擬器重新整理與停用後端操作的 `OrderPage` 流程測試。
- 新增核准示範貸款訂單的僅限本機簽名示範；簽名板只確認是否已繪製，不會儲存或上傳簽名資料、建立合約 PDF 或呼叫後端服務。
- 新增僅限本機的示範還款收據提交；它會以示範預留值記錄既有待確認狀態，不會上傳檔案、處理付款或啟用展期。
- 新增明確的示範工作階段標記，並隔離訪客／示範 `HomePage` 與 `PersonalPage` 流程，使其不呼叫後端個人資料、授權、媒體收集與上傳服務；示範登出現在會清除本機工作階段。
- 將過時的計數器樣板測試替換為應用程式啟動 smoke test，並新增使用 Flutter 3.29.2 的 GitHub Actions 測試工作流程。
- 將 GitHub Actions 工作流程改為使用 JDK 17，除完整測試外也建置 Android debug APK；並從 Android Gradle properties 移除機器限定的 Windows JDK 路徑。
- 將 starter README 替換為作品集示範的設定說明、本機帳密與示範限制。

### Notes

### 備註

- The review simulator serves the Plan application flow, and OrderPage displays local orders. Eligible approved demo orders can update their local contract status through an explicitly labeled signature demonstration; real contract, settlement, and extension operations remain unavailable.
- Demo data and review state are in memory only and do not survive app process termination.
- The signature demonstration updates only the in-memory contract status; it has no legal effect and does not retain signature strokes.
- The Stage 2D-1 focused Order page and Repository suites passed 29 tests. `flutter analyze` reported 217 project issues; existing unused-import diagnostics remain in legacy Order page/card files.
- The Demo-session isolation suite and related Plan, Order, provider, and repository suites passed 44 tests together. `flutter analyze` reported 216 project issues and exited non-zero; diagnostics remain in legacy HomePage and PersonalPage code.
- The complete `flutter test` suite now passes 45 tests. `flutter analyze` still reports 216 diagnostics (80 warnings and 136 infos); analyzer diagnostics are not part of the CI gate.
- Local Android debug APK builds succeed with Flutter configured to use JDK 17. iOS Simulator builds remain blocked because the installed Xcode 27.2 requires deployment targets of at least iOS 15 while project and plugin targets are lower; no deployment target was changed without a confirmed support policy.
- A demo repayment receipt remains pending confirmation and does not mean payment or repayment completion. The state and placeholder are in memory only.
- The Stage 2C-2 focused Order, Plan, provider, and repository suites passed 36 tests; `flutter analyze` reported 233 project issues with no diagnostics in the modified Dart files.
- If an order is created while the provider is being disposed, it remains pending without a review timer.
- The repository, provider, Plan application, and read-only Order page focused suites passed 36 tests together.
- `flutter analyze` reported 241 project findings in the Stage 2C-1 validation run; existing unused-import diagnostics remain in legacy Order page/card files.
- A simulated review approval does not mean a real loan is approved, signed, or disbursed.

繁體中文：
- 審核模擬器服務方案申請流程，`OrderPage` 顯示本機訂單；符合條件的核准示範訂單可透過明確標示的簽名示範更新本機合約狀態；真實合約、結清與展期操作仍不可用。
- 示範資料與審核狀態只保存在記憶體中，不會在應用程式處理程序結束後保留。
- 簽名示範只更新記憶體內的合約狀態；它不具有法律效力，也不保留簽名筆畫。
- 階段 2D-1 的訂單頁面與 repository 重點套件通過 29 項測試。`flutter analyze` 回報 217 項專案問題；既有未使用匯入診斷仍存在於舊版訂單頁面／卡片檔案。
- 示範工作階段隔離套件及相關方案、訂單、provider 與 repository 套件合計通過 44 項測試。`flutter analyze` 回報 216 項專案問題並以非零狀態結束；診斷仍存在於舊版 `HomePage` 與 `PersonalPage` 程式碼。
- 完整的 `flutter test` 套件現在通過 45 項測試。`flutter analyze` 仍回報 216 項診斷（80 項警告、136 項提示）；CI 尚未將 analyzer 診斷列為門檻。
- 本機將 Flutter 指向 JDK 17 後可成功建置 Android debug APK。iOS Simulator 建置仍受阻：目前 Xcode 27.2 要求最低 iOS 15，但專案與外掛的 deployment target 較低；在支援政策未確認前未調整最低版本。
- 示範還款收據只會維持待確認，不代表付款或還款完成；狀態與預留值只保存在記憶體中。
- 階段 2C-2 的訂單、方案、provider 與 repository 重點套件通過 36 項測試；`flutter analyze` 回報 233 項專案問題，但修改過的 Dart 檔案沒有診斷。
- 若訂單在 provider 正被釋放時建立，訂單會維持待審且不會有審核計時器。
- repository、provider、方案申請與唯讀訂單頁面的重點套件合計通過 36 項測試。
- 階段 2C-1 驗證執行的 `flutter analyze` 回報 241 項專案發現；既有未使用匯入診斷仍存在於舊版訂單頁面／卡片檔案。
- 模擬審核核准不代表真實貸款已核准、簽約或撥款。
