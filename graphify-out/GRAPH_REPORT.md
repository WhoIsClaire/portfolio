# Graph Report - portfolio  (2026-12-11)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1198 nodes · 1633 edges · 88 communities (77 shown, 11 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `414d8352`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- demo_models.dart
- demo_repository.dart
- auth_provider.dart
- dependencies
- GeneratedPluginRegistrant.swift
- demo_loan_review_provider.dart
- String?
- authorization_api.dart
- personal_page.dart
- my_application.cc
- home_page.dart
- order_page.dart
- demo_loan_review_provider_test.dart
- order_detail_dialog.dart
- flexibled_plan_dialog.dart
- loan_plan.dart
- authorization_recording.dart
- with
- AuthProvider
- demo_session_isolation_test.dart
- plan_page.dart
- extend_payment_dialog.dart
- extend_dialog.dart
- win32_window.cpp
- plan_application_flow_test.dart
- demo_repository_test.dart
- login_page.dart
- login_service.dart
- signature_dialog.dart
- .Create
- Win32Window
- cupertino_slider.dart
- order_ongoing_card.dart
- reset_password_page.dart
- package:flutter/material.dart
- upt_order_deposit_settle_service.dart
- button_style00.dart
- order_progress_card.dart
- manifest.json
- FlutterWindow
- order_page_flow_test.dart
- authorization_exception.dart
- .MessageHandler
- .MessageHandler
- DemoLoanReviewProvider
- windows/flutter/generated_plugin_registrant.cc
- upload_settle_image_widget.dart
- upload_video_widget.dart
- State
- MaterialPageRoute
- StatelessWidget
- custom_bottom_navigation_bar.dart
- flutter_launcher_icons
- flutter_launcher_icons
- flutter_launcher_icons
- flutter_launcher_icons
- extend_payment_detail_dialog.dart
- dart:convert
- do_contract_sign_service.dart
- package:http/http.dart
- package:provider/provider.dart
- qr_header_widget.dart
- summary_card.dart
- dart:developer
- dart:io
- error_codes.dart
- api_error.dart
- cal_order_delay_service.dart
- get_merchant_data_service.dart
- get_order_deposit_service.dart
- get_order_withdraw_service.dart
- get_plan_data_service.dart
- get_user_data_service.dart
- ins_order_deposit_delay_service.dart
- ins_order_withdraw_service.dart
- static const String
- button_style02.dart
- custom_floating_action_button.dart
- analysis_options.yaml
- disable_button.dart
- paid_settle_detail_dialog.dart
- MainActivity.kt
- upload_contract_dialog.dart

## God Nodes (most connected - your core abstractions)
1. `AuthProvider` - 37 edges
2. `Win32Window` - 27 edges
3. `DemoRepository` - 27 edges
4. `dependencies` - 21 edges
5. `DemoLoanReviewProvider` - 20 edges
6. `FlutterWindow` - 12 edges
7. `WindowClassRegistrar` - 8 edges
8. `_MyApplication` - 6 edges
9. `FlutterWindow::OnCreate()` - 6 edges
10. `with` - 6 edges

## Surprising Connections (you probably didn't know these)
- `main` --references--> `DemoRepository`  [EXTRACTED]
  test/widget_test.dart → lib/repositories/demo_repository.dart
- `_PasswordResetDemoRepository` --inherits--> `DemoRepository`  [EXTRACTED]
  test/widgets/demo_session_isolation_test.dart → lib/repositories/demo_repository.dart
- `build` --references--> `DemoLoanReviewProvider`  [EXTRACTED]
  test/providers/demo_loan_review_provider_test.dart → lib/providers/demo_loan_review_provider.dart
- `FlutterWindow::OnCreate()` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.cpp → windows/flutter/generated_plugin_registrant.cc
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp

## Import Cycles
- None detected.

## Communities (88 total, 11 thin omitted)

### Community 0 - "demo_models.dart"
Cohesion: 0.03
Nodes (72): account, accountNumber, activeFeePercent, address, bankCode, BankDetails, branchName, checkStatusCode (+64 more)

### Community 1 - "demo_repository.dart"
Cohesion: 0.04
Nodes (43): DemoSession, UserProfile, _activeSession, createLoanOrder, demoAccount, demoPassword, _demoUser, _fixtureNow (+35 more)

### Community 2 - "auth_provider.dart"
Cohesion: 0.04
Nodes (39): _account, clearSession, _companyName, _hasVideo, _isDemoSession, _loanReady, _qrImg, _qrLink (+31 more)

### Community 3 - "dependencies"
Cohesion: 0.05
Nodes (41): dependencies, call_log, camera, cupertino_icons, fast_contacts, flutter, flutter_lints, flutter_native_splash (+33 more)

### Community 4 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.06
Nodes (17): Cocoa, file_selector_macos, Flutter, FlutterMacOS, Foundation, geolocator_apple, AppDelegate, RunnerTests (+9 more)

### Community 5 - "demo_loan_review_provider.dart"
Cohesion: 0.05
Nodes (30): cancel, createLoanOrder, dispose, _disposed, loadLoanOrders, loadLoanPlans, _repository, ReviewScheduler (+22 more)

### Community 6 - "String?"
Cohesion: 0.07
Nodes (14): build, _buildMaskedIdField, _buildReadOnlyField, _buildTextField, formKey, loanReady, masked, userBankData (+6 more)

### Community 7 - "authorization_api.dart"
Cohesion: 0.06
Nodes (25): account, authApiUrl, authDataUrl, AuthorizationService, authStatusUrl, authUploadUrl, getCallLogs, getContacts (+17 more)

### Community 8 - "personal_page.dart"
Cohesion: 0.06
Nodes (25): _account, authService, build, _buildDemoProfile, _confirmedVideoFile, createState, _demoProfile, _demoProfileField (+17 more)

### Community 9 - "my_application.cc"
Cohesion: 0.09
Nodes (13): fl_register_plugins(), main(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 10 - "home_page.dart"
Cohesion: 0.07
Nodes (21): _account, authService, build, _buildAdvantageItem, _buildAdvantageSection, _buildMarquee, _buildPlanItem, _buildPlanSection (+13 more)

### Community 11 - "order_page.dart"
Cohesion: 0.08
Nodes (20): build, _buildOngoingOrdersSection, _buildOrderList, _buildToggleButtons, createState, dispose, _handleLoanOrdersChanged, _isLoading (+12 more)

### Community 12 - "demo_loan_review_provider_test.dart"
Cohesion: 0.09
Nodes (20): delay, _emptyRepository, fireNext, fireTask, hasFired, isCancelled, main, _ManualScheduler (+12 more)

### Community 13 - "order_detail_dialog.dart"
Cohesion: 0.10
Nodes (19): build, _buildDelayNotes, _buildInfoText, createState, delayNoteWidgets, initState, merchantBank, orderDelay (+11 more)

### Community 14 - "flexibled_plan_dialog.dart"
Cohesion: 0.10
Nodes (20): build, _controller, createState, FlexiblePlanDialog, _FlexiblePlanDialogState, initState, _isSubmitting, _loanAmount (+12 more)

### Community 15 - "loan_plan.dart"
Cohesion: 0.10
Nodes (15): build, _controller, createState, didUpdateWidget, _hasActiveOrder, initState, _loanAmount, _LoanPlanState (+7 more)

### Community 16 - "authorization_recording.dart"
Cohesion: 0.10
Nodes (16): build, _confirmVideo, _controller, createState, dispose, _initializeCamera, initState, isRecording (+8 more)

### Community 17 - "with"
Cohesion: 0.10
Nodes (19): jobs, test, name, on, pull_request, push, permissions, contents (+11 more)

### Community 18 - "AuthProvider"
Cohesion: 0.13
Nodes (20): main, AuthProvider, DemoRepository, _getDemoUserData, _getMerchantData, _getUserData, _handleLogout, HomePage (+12 more)

### Community 19 - "demo_session_isolation_test.dart"
Cohesion: 0.11
Nodes (15): createHttpClient, login, main, messenger, _NetworkBlocker, permissionCalls, permissionChannel, previousHttpOverrides (+7 more)

### Community 20 - "plan_page.dart"
Cohesion: 0.11
Nodes (14): build, createState, initState, _isLoading, _loadError, _loanReady, _planData, PlanPage (+6 more)

### Community 21 - "extend_payment_dialog.dart"
Cohesion: 0.11
Nodes (15): _account, createState, delayDay, delayFeeText, image, initState, insOrderDepositDelay, _isSubmitting (+7 more)

### Community 22 - "extend_dialog.dart"
Cohesion: 0.12
Nodes (14): _account, build, _calOrderDelay, _calOrderDelayData, createState, ExtendDialog, _ExtendDialogState, initState (+6 more)

### Community 23 - "win32_window.cpp"
Cohesion: 0.13
Nodes (6): Win32Window::GetClientArea(), Win32Window::Show(), EnableNonClientDpiScaling, WindowClassRegistrar, class_registered_, instance_

### Community 24 - "plan_application_flow_test.dart"
Cohesion: 0.13
Nodes (9): main, _createPlan, main, provider, _pumpPlan, pumpWidget, repository, scheduledDelays (+1 more)

### Community 25 - "demo_repository_test.dart"
Cohesion: 0.14
Nodes (9): checkStatusCode, dueDate, _fixedPlan, _flexiblePlan, id, _loanOrder, main, _repaymentOrder (+1 more)

### Community 26 - "login_page.dart"
Cohesion: 0.15
Nodes (10): build, createState, dispose, _isLoading, LoginPage, _LoginPageState, passwordController, passwordFocusNode (+2 more)

### Community 27 - "login_service.dart"
Cohesion: 0.14
Nodes (13): fromJson, hasVideo, login, LoginService, _loginUrl, merchant, qrImg, qrLink (+5 more)

### Community 28 - "signature_dialog.dart"
Cohesion: 0.15
Nodes (10): build, _controller, createState, dispose, _errorMessage, initState, _isSubmitting, SignatureDialog (+2 more)

### Community 29 - ".Create"
Cohesion: 0.14
Nodes (8): Scale(), Point, x, y, Size, height, width, Win32Window::Win32Window()

### Community 30 - "Win32Window"
Cohesion: 0.19
Nodes (7): FlutterWindow::OnCreate(), Win32Window::Destroy(), Win32Window::OnCreate(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 31 - "cupertino_slider.dart"
Cohesion: 0.17
Nodes (11): build, createState, CupertinoSliderWidget, _CupertinoSliderWidgetState, _currentValue, didUpdateWidget, initState, max (+3 more)

### Community 32 - "order_ongoing_card.dart"
Cohesion: 0.15
Nodes (7): build, _hasPendingExtension, isDemoReadOnly, order, OrderOngoingCard, screenWidth, _showDemoReceiptDialog

### Community 33 - "reset_password_page.dart"
Cohesion: 0.17
Nodes (6): build, newPasswordConfirmController, newPasswordConfirmFocusNode, newPasswordController, newPasswordFocusNode, token

### Community 34 - "package:flutter/material.dart"
Cohesion: 0.17
Nodes (7): build, CustomCloseButton, buildScrollbar, NoScrollBehavior, build, OrderToggleButtonsWidget, selectedIndex

### Community 35 - "upt_order_deposit_settle_service.dart"
Cohesion: 0.18
Nodes (8): merchant, uptOrderDepositSettle, UptOrderDepositSettleService, _uptOrderDepositSettleUrl, merchant, uptUserDetail, UptUserDetailService, _uptUserDetailUrl

### Community 36 - "button_style00.dart"
Cohesion: 0.18
Nodes (8): build, ButtonStyle00, onPressed, title, build, ButtonStyle01, onPressed, title

### Community 37 - "order_progress_card.dart"
Cohesion: 0.18
Nodes (7): build, _getStatusData, isDemoReadOnly, order, OrderProgressCard, screenWidth, _showSignatureDialog

### Community 38 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 39 - "FlutterWindow"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 40 - "order_page_flow_test.dart"
Cohesion: 0.20
Nodes (5): main, pumpAndSettle, _pumpOrderPage, pumpWidget, _setPhoneViewport

### Community 41 - "authorization_exception.dart"
Cohesion: 0.22
Nodes (7): AuthorizationException, AuthorizationExceptionCode, AuthorizationExceptionCodeExtension, code, message, recording, toString

### Community 44 - "DemoLoanReviewProvider"
Cohesion: 0.22
Nodes (8): DemoLoanReviewProvider, initState, _loadPlanData, _submitApplication, _submitApplication, _submitDemoSignature, build, _ProviderRoute

### Community 46 - "upload_settle_image_widget.dart"
Cohesion: 0.22
Nodes (7): build, _buildUploadImageBox, image, isUploading, onPickImage, uploadProgress, UploadSettleImageWidget

### Community 47 - "upload_video_widget.dart"
Cohesion: 0.22
Nodes (5): build, confirmedVideoFile, onRecordVideo, UploadVideoWidget, videoController

### Community 48 - "State"
Cohesion: 0.28
Nodes (7): RecordScreen, _RecordScreenState, VideoPreviewPage, _VideoPreviewPageState, ExtendPaymentDialog, _ExtendPaymentDialogState, LoanPlan

### Community 49 - "MaterialPageRoute"
Cohesion: 0.22
Nodes (8): _buildHeader, _navigateIfAuthenticated, uptUserDetail, _navigateIfAuthenticated, build, _fixedPlanCard, _flexiblePlanCard, pumpWidget

### Community 50 - "StatelessWidget"
Cohesion: 0.29
Nodes (4): build, MyApp, MyHomePage, ResetPasswordPage

### Community 51 - "custom_bottom_navigation_bar.dart"
Cohesion: 0.25
Nodes (4): build, currentIndex, CustomBottomNavigationBar, _onItemTapped

### Community 52 - "flutter_launcher_icons"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, app_icon_name, image_path, ios, remove_alpha_ios

### Community 53 - "flutter_launcher_icons"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 54 - "flutter_launcher_icons"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 55 - "flutter_launcher_icons"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 56 - "extend_payment_detail_dialog.dart"
Cohesion: 0.29
Nodes (6): build, ExtendPaymentDetailDialog, orderDelay, orderLimitTime, remainRepayMoney, withdrawOrder

### Community 57 - "dart:convert"
Cohesion: 0.33
Nodes (4): merchant, uptPassword, UptPasswordService, _uptPasswordUrl

### Community 58 - "do_contract_sign_service.dart"
Cohesion: 0.33
Nodes (4): doContractSign, DoContractSignService, _doContractSignUrl, merchant

### Community 59 - "package:http/http.dart"
Cohesion: 0.33
Nodes (4): getContractTmp, GetContractTmpService, _getContractTmpUrl, merchant

### Community 60 - "package:provider/provider.dart"
Cohesion: 0.33
Nodes (3): build, HeaderWidget, screenWidth

### Community 61 - "qr_header_widget.dart"
Cohesion: 0.33
Nodes (5): build, QrHeaderWidget, qrImg, qrName, screenWidth

### Community 62 - "summary_card.dart"
Cohesion: 0.33
Nodes (5): build, screenWidth, SummaryCard, title, value

### Community 63 - "dart:developer"
Cohesion: 0.40
Nodes (3): getContractSign, GetContractSignService, _getContractSignUrl

### Community 65 - "error_codes.dart"
Cohesion: 0.40
Nodes (3): ErrorCodes, getMessage, messages

### Community 66 - "api_error.dart"
Cohesion: 0.40
Nodes (4): ApiError, errorCode, errorMessage, fromJson

### Community 67 - "cal_order_delay_service.dart"
Cohesion: 0.40
Nodes (4): calOrderDelay, CalOrderDelayService, _calOrderDelayUrl, merchant

### Community 68 - "get_merchant_data_service.dart"
Cohesion: 0.40
Nodes (4): getMerchantData, GetMerchantDataService, _getMerchantDataUrl, merchant

### Community 69 - "get_order_deposit_service.dart"
Cohesion: 0.40
Nodes (4): _getOrderDataUrl, getOrderDeposit, GetOrderDepositService, merchant

### Community 70 - "get_order_withdraw_service.dart"
Cohesion: 0.40
Nodes (4): getOrderWithdraw, GetOrderWithdrawService, _getOrderWithdrawUrl, merchant

### Community 71 - "get_plan_data_service.dart"
Cohesion: 0.40
Nodes (4): getPlanData, GetPlanDataService, _getPlanDataUrl, merchant

### Community 72 - "get_user_data_service.dart"
Cohesion: 0.40
Nodes (4): getUserData, GetUserDataService, _getUserDataUrl, merchant

### Community 73 - "ins_order_deposit_delay_service.dart"
Cohesion: 0.40
Nodes (4): insOrderDepositDelay, InsOrderDepositDelayService, _insOrderDepositDelayUrl, merchant

### Community 74 - "ins_order_withdraw_service.dart"
Cohesion: 0.40
Nodes (4): insOrderWithdraw, InsOrderWithdrawService, _insOrderWithdrawUrl, merchant

### Community 75 - "static const String"
Cohesion: 0.40
Nodes (3): logout, LogoutService, _logoutUrl

### Community 76 - "button_style02.dart"
Cohesion: 0.40
Nodes (4): build, ButtonStyle02, onPressed, title

### Community 77 - "custom_floating_action_button.dart"
Cohesion: 0.40
Nodes (3): build, CustomFloatingActionButton, qrLink

### Community 78 - "analysis_options.yaml"
Cohesion: 0.50
Nodes (3): include, linter, rules

### Community 79 - "disable_button.dart"
Cohesion: 0.50
Nodes (3): build, DisabledButton, title

### Community 80 - "paid_settle_detail_dialog.dart"
Cohesion: 0.50
Nodes (3): build, image, PaidSettleDetailDialog

## Knowledge Gaps
- **621 isolated node(s):** `account`, `accountNumber`, `activeFeePercent`, `address`, `bankCode` (+616 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 835 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DemoRepository` connect `AuthProvider` to `demo_repository.dart`, `demo_loan_review_provider.dart`, `personal_page.dart`, `home_page.dart`, `order_page.dart`, `DemoLoanReviewProvider`, `StatelessWidget`, `plan_page.dart`, `plan_application_flow_test.dart`, `login_page.dart`?**
  _High betweenness centrality (0.052) - this node is a cross-community bridge._
- **What connects `account`, `accountNumber`, `activeFeePercent` to the rest of the system?**
  _621 weakly-connected nodes found - possible missing edges._
- **Should `demo_models.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02702702702702703 - nodes in this community are weakly interconnected._
- **Why does `Win32Window` connect `Win32Window` to `String?`, `FlutterWindow`, `.MessageHandler`, `win32_window.cpp`, `.Create`?**
  _High betweenness centrality (0.040) - this node is a cross-community bridge._
- **Should `demo_repository.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.041666666666666664 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `FlutterWindow` to `.MessageHandler`, `Win32Window`, `String?`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **Should `auth_provider.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.044444444444444446 - nodes in this community are weakly interconnected._