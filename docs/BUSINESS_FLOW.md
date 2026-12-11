# Business & Feature Flow (Demo Mode)

# 商業與功能操作流程（本機示範版）

This document visualizes the end-to-end user journey, business rules, and state transitions of the modernized portfolio demo app. All demo flows run locally in memory without calling backend APIs, collecting device data, disbursing funds, or creating real contracts.

本文件以流程圖與狀態圖說明作品集示範版 App 的完整操作路徑、商業規則與狀態轉換。所有示範流程皆在本機記憶體中執行，不會呼叫後端 API、收集裝置資料、實際撥款或產生具法律效力的合約。

---

## 1. End-to-End User Journey / 整體使用者操作流程

```mermaid
flowchart TD
    Start(["啟動 App (lib/main.dart)"]) --> Init["建立共用實例:<br/>AuthProvider + DemoRepository + DemoLoanReviewProvider"]
    Init --> HomeGuest["首頁 HomePage (訪客模式)<br/>僅從 DemoRepository 載入商家名稱<br/>略過權限收集與遠端 API"]

    HomeGuest -->|"點擊底部導覽: 方案 / 訂單 / 個人資料<br/>(token 為空)"| Login["登入頁 LoginPage"]
    HomeGuest -->|"訪客點擊首頁功能"| HomeGuest

    Login -->|"輸入帳號密碼<br/>demo / demo1234"| AuthCheck{"DemoRepository.login 驗證"}
    AuthCheck -->|"帳密不符"| LoginFail["提示: 帳號或密碼錯誤"] --> Login
    AuthCheck -->|"驗證成功"| DemoSession["標記 AuthProvider.isDemoSession = true<br/>寫入 demo-session-token"]
    DemoSession --> HomeDemo["首頁 HomePage (示範登入態)<br/>載入本機商家與個人資料就緒狀態"]

    HomeDemo -->|"切換頁籤: 方案"| Plan["方案頁 PlanPage<br/>顯示 Fixed / Flexible Demo Plan"]
    HomeDemo -->|"切換頁籤: 訂單"| Order["訂單頁 OrderPage<br/>借款訂單 / 還款訂單"]
    HomeDemo -->|"切換頁籤: 個人資料"| Personal["個人資料頁 PersonalPage<br/>唯讀顯示合成資料 Alex Demo<br/>隱藏媒體收集與上傳按鈕"]

    Personal -->|"點擊登出"| Logout["DemoRepository.logout<br/>清除 AuthProvider 工作階段"] --> HomeGuest
```

---

## 2. Loan Application & Review Simulation Flow / 借款申請與審核模擬流程

```mermaid
flowchart TD
    PlanPage["PlanPage 載入方案<br/>1. Fixed Demo Plan (10,000, 初始已有 DEMO-W-0001)<br/>2. Flexible Demo Plan (5,000 ~ 50,000)"] --> SelectPlan["點擊方案開啟對話框<br/>FixedPlanDialog / FlexiblePlanDialog"]

    SelectPlan --> Validate{"DemoRepository.createLoanOrder 驗證<br/>- plan.eligible == true<br/>- plan.hasActiveOrder == false<br/>- 金額符合 min ~ max 與上限"}
    Validate -->|"不通過 (例如已有有效訂單或金額越界)"| RejectInput["拋出錯誤並顯示提示，不建立訂單"]
    Validate -->|"通過"| CreateOrder["建立本機借款訂單<br/>編號: DEMO-W-XXXX<br/>checkStatusCode = '0' (示範審查中)<br/>contractStatusCode = '0' (未簽署)<br/>標記該方案 hasActiveOrder = true"]

    CreateOrder --> CloseDialog["關閉對話框並更新方案卡狀態<br/>(不自動跳轉 OrderPage)"]
    CreateOrder --> Schedule["DemoLoanReviewProvider 啟動計時器<br/>隨機等待 5 ~ 20 秒"]

    Schedule --> Roll{"模擬審核擲骰 (0 ~ 99)"}
    Roll -->|"0 ~ 59 (60%)"| Approved["更新 checkStatusCode = '1'<br/>模擬審查通過（非實際核貸）<br/>通知 OrderPage 重新載入"]
    Roll -->|"60 ~ 84 (25%)"| StillPending["維持 checkStatusCode = '0'<br/>重新排程 5 ~ 20 秒後再試"]
    Roll -->|"85 ~ 99 (15%)"| Rejected["更新 checkStatusCode = '91'<br/>模擬審查未通過<br/>通知 OrderPage 重新載入"]

    StillPending --> Schedule
```

> **注意事項**：
> - `DemoLoanReviewProvider` 僅更新借款訂單的 `checkStatusCode`，**不會**自動簽署合約、撥款或產生新的還款訂單。
> - 若在 Provider `dispose` 期間建立訂單，訂單會停留在 `'0'` 且不會建立計時器。

---

## 3. Loan Contract & Signature Demonstration / 借款訂單與本機簽名示範

```mermaid
stateDiagram-v2
    [*] --> PendingReview : 送出申請 (checkStatus = '0', contractStatus = '0')

    PendingReview --> PendingReview : 25% 機率 (等待 5~20 秒)
    PendingReview --> Rejected : 15% 機率 (checkStatus = '91' 模擬審查未通過)
    PendingReview --> ApprovedUnsigned : 60% 機率 (checkStatus = '1' 模擬審查通過)

    state ApprovedUnsigned {
        [*] --> CanSign : contractStatus = '0' 或 '9'
    }

    ApprovedUnsigned --> SignedDemo : 點擊「示範簽署」並於 SignatureDialog 繪製筆畫確認\n(contractStatus = '1')

    SignedDemo --> [*] : 僅更新記憶體狀態，不產生合約 PDF
    Rejected --> [*]
```

- **初始預設借款訂單**：`DEMO-W-0001`（`Fixed Demo Plan`、金額 `10,000`、初始即為 `checkStatusCode = '1'` 與 `contractStatusCode = '0'`），可直接進入 `OrderPage` 體驗「示範簽署」。
- **簽名示範限制**：`SignatureDialog` 僅驗證使用者有在畫布繪製筆畫，不會匯出、保存或上傳簽名圖檔，不具法律效力。

---

## 4. Repayment Order & Demo Receipt Flow / 還款訂單與示範憑證提交流程

```mermaid
flowchart TD
    RepayTab["OrderPage 切換至還款訂單分頁<br/>預設訂單: DEMO-W-0001 (應還 NTD 10,500)<br/>含 1 筆既有展期紀錄 extension-001"] --> DetailCheck["點擊訂單詳情<br/>OrderDetailDialog 顯示本機資料<br/>與「不提供合約 PDF」說明"]

    RepayTab --> Guard{"檢查可操作條件<br/>nChkStatus != '2' (非展延中)<br/>nChkStatus != '11' (非憑證待確認)<br/>且無 statusCode == '0' 的待審展期"}

    Guard -->|"符合條件"| SubmitBtn["顯示「模擬提交憑證」按鈕"]
    SubmitBtn --> PaidDialog["開啟示範確認對話框<br/>不挑選圖片、不執行金流付款"]
    PaidDialog -->|"確認提交"| UpdateReceipt["DemoRepository.submitRepaymentReceipt<br/>寫入 receiptPath = 'demo://receipt'<br/>更新 checkStatusCode = '11'"]
    UpdateReceipt --> PendingState["按鈕更新為「示範憑證待確認」(停用)<br/>不自動核准或結清"]

    Guard -->|"已有待處理狀態"| DisabledBtn["按鈕停用 / 顯示「示範憑證待確認」"]
    RepayTab --> ExtDisabled["展期申請與報價控制項<br/>於示範模式維持停用／唯讀"]
```

---

## 5. Module Interaction Sequence / 模組互動時序圖

```mermaid
sequenceDiagram
    actor User as 使用者
    participant UI as PlanPage / Dialog
    participant Provider as DemoLoanReviewProvider
    participant Repo as DemoRepository (記憶體)
    participant OrderUI as OrderPage

    User->>UI: 選擇方案並確認送出申請
    UI->>Provider: createLoanOrder(planId, amount)
    Provider->>Repo: createLoanOrder(...) 驗證並寫入訂單 ('0')
    Repo-->>Provider: 回傳 LoanOrder (DEMO-W-XXXX)
    Provider->>Provider: _scheduleReview (Timer 5~20s)
    Provider-->>UI: notifyListeners()
    UI-->>User: 關閉對話框，更新方案為已有有效訂單

    Note over Provider,Repo: 5 ~ 20 秒後觸發模擬審核
    Provider->>Repo: updateLoanReviewStatus(orderId, '1' or '91')
    Repo-->>Provider: 回傳更新後 LoanOrder
    Provider-->>OrderUI: notifyListeners() 觸發重新載入
    OrderUI->>Repo: loadLoanOrders()
    Repo-->>OrderUI: 回傳最新貸款訂單列表

    User->>OrderUI: 點擊「示範簽署」並繪製筆畫確認
    OrderUI->>Provider: submitContractSignature(withdrawOrder)
    Provider->>Repo: submitContractSignature(...) 更新 contractStatus = '1'
    Repo-->>Provider: 回傳更新後 LoanOrder
    Provider-->>OrderUI: notifyListeners() 刷新卡片狀態
```

---

## 6. Demo Boundaries Summary / 示範模式行為對照

| 功能模組 | 修改後示範行為 | 備註／邊界 |
| :--- | :--- | :--- |
| 首頁 (`HomePage`) | 本機載入商家與帳號就緒狀態 | 略過通訊錄、通話紀錄、照片、定位、錄影等授權與收集 |
| 登入 (`LoginPage`) | 使用 `demo` / `demo1234` 登入本機工作階段 | 不支援密碼重設；登出即清除 `DemoSession` |
| 個人資料 (`PersonalPage`) | 唯讀顯示合成資料 `Alex Demo` | 隱藏並停用遠端資料更新、權限要求與媒體上傳 |
| 方案申請 (`PlanPage`) | 保留費率計算與上下限驗證，寫入記憶體訂單 | 禁止重複申請已有有效訂單的方案；不自動跳轉 `OrderPage` |
| 審核模擬 (`DemoLoanReviewProvider`) | 每 5–20 秒依 60% / 25% / 15% 模擬結果 | 不會實際撥款、簽約或自動產生還款單 |
| 訂單簽署 (`OrderPage` / `SignatureDialog`) | 驗證筆畫後將合約狀態更新為 `'1'` | 不匯出、保留或上傳簽名，不提供合約 PDF |
| 還款與展期 (`OrderOngoingCard`) | 提交 `demo://receipt` 預留值並設狀態 `'11'` | 不選取／上傳圖片、不付款；展期功能維持停用 |
