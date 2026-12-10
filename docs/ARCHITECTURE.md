# Architecture

This document describes the architecture supported by the current source code, including local demo login, Plan data and applications, local signature demonstration, and Order data. Other feature flows still depend on the original backend.

本文件描述目前原始碼所支援的架構，包括本機示範登入、方案資料與申請、本機簽名示範，以及訂單資料；其他功能流程仍依賴原始後端。

## Current application

## 目前應用程式

### Startup

### 啟動

`lib/main.dart` runs the Flutter app inside a `MultiProvider` that creates `AuthProvider`, one app-scoped `DemoRepository`, and one `DemoLoanReviewProvider` that receives that repository instance. `MyApp` builds a `MaterialApp` whose initial page is `HomePage`.

`lib/main.dart` 透過 `MultiProvider` 執行 Flutter 應用程式，建立 `AuthProvider`、一個應用程式層級的 `DemoRepository`，以及接收該 repository 執行個體的 `DemoLoanReviewProvider`。`MyApp` 建立初始頁面為 `HomePage` 的 `MaterialApp`。

### Main code areas

### 主要程式區域

- `lib/routes/` contains the home, login, plan, order, personal, and password-reset pages.
- `lib/widgets/` contains reusable interface elements, order cards, dialogs, and upload widgets.
- `lib/providers/` contains `AuthProvider`, the app-scoped `DemoLoanReviewProvider`, and authorization-related device-data handling.
- `lib/services/` contains feature-specific services, most of which currently make HTTP requests to the original backend.
- `lib/models/` contains a small number of models; many service and page data flows use `Map<String, dynamic>`.

繁體中文：
- `lib/routes/` 包含首頁、登入、方案、訂單、個人資料與密碼重設頁面。
- `lib/widgets/` 包含可重用介面元素、訂單卡片、對話框與上傳元件。
- `lib/providers/` 包含 `AuthProvider`、應用程式層級的 `DemoLoanReviewProvider`，以及與授權相關的裝置資料處理。
- `lib/services/` 包含各功能專用服務，其中大部分目前仍會向原始後端發出 HTTP 請求。
- `lib/models/` 只包含少量模型；許多服務與頁面資料流程使用 `Map<String, dynamic>`。

### Current data flow

### 目前資料流程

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

登入流程使用應用程式層級的 repository 驗證本機示範帳密，並將產生的 `AuthProvider` 工作階段標記為僅限示範；工作階段來源是明確標示，頁面不會從示範 token 推斷。訪客與示範工作階段的 `HomePage` 都會在本機載入商家資料；示範工作階段也會透過 `DemoRepository` 載入個人資料就緒狀態，不會呼叫後端使用者資料或授權服務。示範登出會清除本機 repository 工作階段與 `AuthProvider` 欄位。

`PersonalPage` displays the synthetic profile from the shared repository in a read-only demo view. Its demo branch does not fetch backend profile data, request permission, collect media, or expose the personal-data upload action. The existing remote profile and upload paths remain for non-demo sessions. `PlanPage` loads local plans and profile readiness through the app-scoped demo provider/repository. The existing `LoanPlan` widget adapts the typed plan data to its legacy map inputs. Fixed and flexible dialogs submit through the shared `DemoLoanReviewProvider`; successful local submission closes the dialog and updates the plan card's active-order indicator rather than navigating to `OrderPage`.

`PersonalPage` 會在唯讀示範畫面中顯示共用 repository 的合成個人資料；示範分支不會取得後端個人資料、要求權限、收集媒體，也不會公開個人資料上傳操作。非示範工作階段仍保留既有的遠端個人資料與上傳流程。`PlanPage` 透過應用程式層級的示範 provider/repository 載入本機方案與個人資料就緒狀態；既有的 `LoanPlan` 元件會將具型別方案資料轉換為舊版 map 輸入。固定與彈性方案對話框透過共用的 `DemoLoanReviewProvider` 提交；成功建立本機申請後會關閉對話框並更新方案卡片的有效訂單指示，不會導向 `OrderPage`。

The local application flow preserves existing fee calculations and amount selection/validation. Repository validation remains authoritative. The dialogs identify the flow as a local demonstration and explain that no real application or disbursement occurs. Creating a local order does not sign a contract or create a repayment order.

本機申請流程保留既有的費用計算以及金額選擇與驗證；repository 驗證仍是最終依據。對話框會明確指出流程是本機示範，並說明不會建立真實申請或撥款。建立本機訂單不會簽署合約，也不會建立還款訂單。

`OrderPage` loads loan and repayment orders from the shared in-memory repository and adapts typed models to the existing order-card map fields. The app-scoped review provider notifies the page when loan review state changes, allowing it to reload the local loan list. Demo statuses are labeled as simulated. For an approved demo loan in a contract state accepted by the repository, the user can open a local signature demonstration. The signature pad verifies that the user drew a stroke, but the application does not export, retain, or transmit the signature. On explicit confirmation, the provider delegates to the repository's guarded contract-status update and notifies the page to reload. This changes only in-memory demo state; it does not create or sign a real contract and has no legal effect.

`OrderPage` 會從共用的記憶體內 repository 載入貸款與還款訂單，並將具型別模型轉換為既有訂單卡片所需的 map 欄位。應用程式層級的審核 provider 在貸款審核狀態變更時通知頁面，以便重新載入本機貸款清單；示範狀態皆標示為模擬。若示範貸款已核准且合約狀態符合 repository 的允許條件，使用者可開啟本機簽名示範。簽名板只驗證使用者是否有繪製筆畫，應用程式不會匯出、保留或傳送簽名。使用者明確確認後，provider 會委派 repository 執行受保護的合約狀態更新，並通知頁面重新載入。此操作只會變更記憶體內的示範狀態，不會建立或簽署真實合約，也不具有法律效力。

For an eligible local repayment order with no pending receipt or extension action, the user can explicitly record a demo receipt submission. The app passes a `demo://receipt` placeholder to `DemoRepository.submitRepaymentReceipt`, which sets status `11`; no image is selected or uploaded, and no payment is made. `OrderPage` reloads the repayment list after submission. The pending status is not automatically approved or cleared. Extension controls remain disabled. The order-detail dialog displays local details and an explicit no-contract-PDF notice instead of fetching a PDF.

對於沒有待處理收據或展期操作的合格本機還款訂單，使用者可明確記錄示範收據提交。應用程式會將 `demo://receipt` 預留值傳給 `DemoRepository.submitRepaymentReceipt`，並將狀態設為 `11`；不會選取或上傳圖片，也不會進行付款。提交後 `OrderPage` 會重新載入還款清單，待處理狀態不會自動核准或清除；展期控制項仍維持停用。訂單詳情對話框會顯示本機詳情與明確的「不提供合約 PDF」提示，不會取得 PDF。

Existing non-demo feature paths still contain API calls and parse backend responses. Real contract retrieval/signing, actual settlement/receipt upload, extension quotes and submissions, and other features remain backend-dependent or unavailable through the demo Order page. Guest and demo HomePage startup no longer fetches merchant data remotely, and demo HomePage/PersonalPage flows do not invoke automatic device-data collection or the remote profile/upload services. The local receipt demonstration and signature demonstration also remain local-only.

現有非示範功能路徑仍包含 API 呼叫並解析後端回應；真實合約取得／簽署、實際結清／收據上傳、展期報價與提交，以及其他功能仍依賴後端，或無法透過示範 `OrderPage` 使用。訪客與示範 `HomePage` 啟動時不再遠端取得商家資料，示範 `HomePage`／`PersonalPage` 流程也不會自動呼叫裝置資料收集或遠端個人資料／上傳服務。本機收據示範與簽名示範同樣僅限本機運作。

### External and device integrations

### 外部與裝置整合

The source still includes HTTP API calls, URL launching, document downloads, file uploads, and device-related features involving permissions, contacts, call logs, location, photos, camera, and video. The demo and guest HomePage paths skip automatic permission collection; the demo PersonalPage hides the real media collection and upload controls. Other non-demo paths may still use the existing integrations.

原始碼仍包含 HTTP API 呼叫、開啟 URL、文件下載、檔案上傳，以及涉及權限、通訊錄、通話紀錄、定位、照片、相機與影片的裝置功能。示範與訪客 `HomePage` 流程會略過自動權限收集；示範 `PersonalPage` 會隱藏真實媒體收集與上傳控制項。其他非示範流程可能仍會使用既有整合。
## Phase 1 local demo foundation and review simulator

## 階段 1：本機示範基礎與審核模擬器

The local demo foundation includes:

本機示範基礎包括：

- Typed demo models in `lib/models/demo_models.dart`.
- A concrete in-memory `DemoRepository` in `lib/repositories/demo_repository.dart`.
- Repository tests in `test/repositories/demo_repository_test.dart`.

繁體中文：
- `lib/models/demo_models.dart` 中的具型別示範模型。
- `lib/repositories/demo_repository.dart` 中的具體記憶體內 `DemoRepository`。
- `test/repositories/demo_repository_test.dart` 中的 repository 測試。

The repository provides local fixtures and operations for demo sessions, merchant and plan data, profile data, loan orders, and repayment orders. Loan application amounts are checked against both maximum fields, duplicate applications are blocked while a plan is marked active, and receipt/extension operations validate their inputs and pending states. Receipt submission sets status `11` and stores only an in-memory demo placeholder; it rejects a second pending receipt and blocks while an extension status `2` or a pending extension record exists. Extension submission still requires caller-supplied fee and dates; no local quote calculation or approval/completion transition is provided. Review updates only accept an existing pending loan order and the approved status `1` or rejected status `91`.

repository 提供示範工作階段、商家與方案資料、個人資料、貸款訂單及還款訂單的本機 fixture 與操作。貸款申請金額會同時對照兩個上限欄位驗證；方案標記為有效時會阻止重複申請；收據／展期操作則會驗證輸入與待處理狀態。收據提交會設為狀態 `11`，並只儲存記憶體內的示範預留值；第二筆待處理收據會被拒絕，展期狀態為 `2` 或存在待處理展期紀錄時也會被阻止。展期提交仍要求呼叫端提供費用與日期；不提供本機報價計算或核准／完成狀態轉換。審核更新只接受既有的待審貸款訂單，以及核准狀態 `1` 或拒絕狀態 `91`。

`DemoLoanReviewProvider` owns the review timers and uses the shared repository. After each random 5–20 second delay, it selects among 60% approved (`1`), 25% still pending (`0`, which schedules another attempt), and 15% rejected (`91`). It does not simulate disbursement, sign a contract, create repayment orders, or call backend services. Timers are keyed per order, guarded against duplicate callbacks, and cancelled when the provider is disposed.

`DemoLoanReviewProvider` 負責審核計時器並使用共用 repository。每次隨機等待 5–20 秒後，會以 60% 核准（`1`）、25% 維持待審（`0`，並安排下一次嘗試）及 15%拒絕（`91`）的機率選擇結果。它不模擬撥款、不簽署合約、不建立還款訂單，也不呼叫後端服務。計時器以訂單為鍵，並防止重複回呼；provider 被釋放時會取消計時器。

The review simulator remains app-scoped and serves the Plan application flow. OrderPage reads the resulting local loan-order state; its signature and repayment demonstrations are separate, explicit local status transitions and do not cause the review simulator to sign contracts, process payments, or create repayment orders.

審核模擬器維持為應用程式層級，並服務方案申請流程。`OrderPage` 讀取產生的本機貸款訂單狀態；簽名與還款示範是另外的明確本機狀態轉換，不會讓審核模擬器簽署合約、處理付款或建立還款訂單。

Demo repository records, review state, contract status, and repayment receipt status are in memory only; they do not survive app process termination. Signature strokes are used only to validate the local demonstration interaction and are not retained. The demo receipt placeholder is not a real image or payment record. If an order is created while the provider is being disposed, it remains at status `0` with its plan marked active and no review timer. The repository does not delete or roll back that order. The active-plan flag is not cleared automatically because no terminal-state release rule has been established.

示範 repository 紀錄、審核狀態、合約狀態與還款收據狀態只保存在記憶體中，不會在應用程式處理程序結束後保留。簽名筆畫只用於驗證本機示範互動，不會被保留。示範收據預留值不是真實圖片或付款紀錄。若在 provider 釋放期間建立訂單，訂單會維持狀態 `0`、方案保持有效且不會建立審核計時器；repository 不會刪除或回復該訂單。有效方案旗標不會自動清除，因為尚未建立終止狀態釋放規則。

The focused repository, provider, Plan application, and Order page suites passed 36 tests together in Stage 2C-2, including the local signature flow. The Stage 2D-1 Order page and Repository suites passed 29 tests. `flutter analyze` reported 217 project issues in Stage 2D-1; the Stage 2C-2 and Stage 2C-1 validation runs reported 233 and 241 findings respectively.

階段 2C-2 的 repository、provider、方案申請與訂單頁面重點測試套件合計通過 36 項測試，包括本機簽名流程。階段 2D-1 的訂單頁面與 repository 測試套件通過 29 項測試。階段 2D-1 執行 `flutter analyze` 回報 217 項專案問題；階段 2C-2 與 2C-1 的驗證則分別回報 233 與 241 項發現。
