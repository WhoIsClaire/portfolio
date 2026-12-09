# Graph Report - portfolio  (2026-12-10)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1481 nodes · 1959 edges · 176 communities (165 shown, 11 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2291bcd7`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13
- Community 14
- Community 15
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 32
- Community 33
- Community 34
- Community 35
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40
- Community 41
- Community 42
- Community 43
- Community 44
- Community 45
- Community 46
- Community 47
- Community 48
- Community 49
- Community 50
- Community 51
- Community 52
- Community 53
- Community 54
- Community 55
- Community 56
- Community 57
- Community 58
- Community 59
- Community 60
- Community 61
- Community 62
- Community 63
- Community 64
- Community 65
- Community 66
- Community 67
- Community 68
- Community 69
- Community 70
- Community 71
- Community 72
- Community 73
- Community 74
- Community 75
- Community 76
- Community 77
- Community 78
- Community 79
- Community 80
- Community 81
- Community 82
- Community 83
- Community 84
- Community 85
- Community 86
- Community 87
- Community 88
- Community 89
- Community 90
- Community 91
- Community 92
- Community 93
- Community 94
- Community 95
- Community 96
- Community 97
- Community 98
- Community 99
- Community 100
- Community 101
- Community 102
- Community 103
- Community 104
- Community 105
- Community 106
- Community 107
- Community 108
- Community 109
- Community 110
- Community 111
- Community 112
- Community 113
- Community 114
- Community 115
- Community 116
- Community 117
- Community 118
- Community 119
- Community 120
- Community 121
- Community 122
- Community 123
- Community 124
- Community 125
- Community 126
- Community 127
- Community 128
- Community 129
- Community 130
- Community 131
- Community 132
- Community 133
- Community 134
- Community 135
- Community 136
- Community 137
- Community 138
- Community 139
- Community 140
- Community 141
- Community 142
- Community 143
- Community 144
- Community 145
- Community 146
- Community 147
- Community 148
- Community 149
- Community 150
- Community 151
- Community 152
- Community 153
- Community 154
- Community 155
- Community 156
- Community 157
- Community 158
- Community 159
- Community 160
- Community 161
- Community 162
- Community 163
- Community 164
- Community 165
- Community 166
- Community 167
- Community 168
- Community 169
- Community 171

## God Nodes (most connected - your core abstractions)
1. `AuthProvider` - 52 edges
2. `Win32Window` - 27 edges
3. `dependencies` - 21 edges
4. `FlutterWindow` - 12 edges
5. `WindowClassRegistrar` - 8 edges
6. `AuthorizationService` - 7 edges
7. `flutter_launcher_icons` - 6 edges
8. `flutter_launcher_icons` - 6 edges
9. `flutter_launcher_icons` - 6 edges
10. `flutter_launcher_icons` - 6 edges

## Surprising Connections (you probably didn't know these)
- `build` --references--> `AuthProvider`  [EXTRACTED]
  lib/routes/login_page.dart → lib/providers/auth_provider.dart
- `build` --references--> `AuthProvider`  [EXTRACTED]
  lib/routes/reset_password_page.dart → lib/providers/auth_provider.dart
- `initState` --references--> `AuthProvider`  [EXTRACTED]
  lib/widgets/extend_dialog.dart → lib/providers/auth_provider.dart
- `initState` --references--> `AuthProvider`  [EXTRACTED]
  lib/widgets/extend_payment_dialog.dart → lib/providers/auth_provider.dart
- `initState` --references--> `AuthProvider`  [EXTRACTED]
  lib/widgets/fixed_plan_dalog.dart → lib/providers/auth_provider.dart

## Import Cycles
- None detected.

## Communities (176 total, 11 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.05
Nodes (22): _account, _companyName, _hasVideo, _loanReady, _qrImg, _qrLink, _qrName, _serviceLink (+14 more)

### Community 1 - "Community 1"
Cohesion: 0.05
Nodes (41): dependencies, call_log, camera, cupertino_icons, fast_contacts, flutter, flutter_lints, flutter_native_splash (+33 more)

### Community 2 - "Community 2"
Cohesion: 0.06
Nodes (18): Cocoa, file_selector_macos, Flutter, FlutterMacOS, Foundation, geolocator_apple, AppDelegate, RunnerTests (+10 more)

### Community 3 - "Community 3"
Cohesion: 0.06
Nodes (23): _account, build, _calOrderDelay, _calOrderDelayData, createState, ExtendDialog, _ExtendDialogState, initState (+15 more)

### Community 4 - "Community 4"
Cohesion: 0.06
Nodes (27): _account, authService, build, _buildAdvantageItem, _buildAdvantageSection, _buildMarquee, _buildPlanItem, _buildPlanSection (+19 more)

### Community 5 - "Community 5"
Cohesion: 0.06
Nodes (23): _account, authService, build, _confirmedVideoFile, createState, _formKey, _hasVideo, _images (+15 more)

### Community 6 - "Community 6"
Cohesion: 0.09
Nodes (13): fl_register_plugins(), main(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 7 - "Community 7"
Cohesion: 0.09
Nodes (12): build, passwordController, passwordFocusNode, phoneController, phoneFocusNode, build, newPasswordConfirmController, newPasswordConfirmFocusNode (+4 more)

### Community 8 - "Community 8"
Cohesion: 0.08
Nodes (18): _account, authService, build, _buildOngoingOrdersSection, _buildToggleButtons, createState, _getOrderDeposit, _getOrderWithdraw (+10 more)

### Community 9 - "Community 9"
Cohesion: 0.08
Nodes (21): account, authApiUrl, authDataUrl, authStatusUrl, authUploadUrl, getCallLogs, getContacts, getImages (+13 more)

### Community 10 - "Community 10"
Cohesion: 0.09
Nodes (21): AuthorizationService, _account, authService, createState, FixedPlanDialog, _FixedPlanDialogState, initState, _insOrderWithdraw (+13 more)

### Community 11 - "Community 11"
Cohesion: 0.09
Nodes (20): _account, authService, _controller, createState, initState, _insOrderWithdraw, _loanAmount, nAccMoney (+12 more)

### Community 12 - "Community 12"
Cohesion: 0.10
Nodes (20): _account, build, _buildInfoText, controller, createState, delayNoteWidgets, _downloadPdf, _getContractSign (+12 more)

### Community 13 - "Community 13"
Cohesion: 0.10
Nodes (16): build, _confirmVideo, _controller, createState, dispose, _initializeCamera, initState, isRecording (+8 more)

### Community 14 - "Community 14"
Cohesion: 0.11
Nodes (12): _account, authService, build, createState, _getPlanData, _loanReady, _planData, _qrImg (+4 more)

### Community 15 - "Community 15"
Cohesion: 0.16
Nodes (7): build, orderDelay, orderLimitTime, remainRepayMoney, withdrawOrder, build, image

### Community 16 - "Community 16"
Cohesion: 0.12
Nodes (15): _account, _buildInfoText, controller, createState, doContractSign, _downloadPdf, _getContractTmp, initState (+7 more)

### Community 17 - "Community 17"
Cohesion: 0.13
Nodes (13): AuthProvider, _getMerchantData, _getUserData, _handleLogout, initState, _recordVideo, initState, _getUserData (+5 more)

### Community 18 - "Community 18"
Cohesion: 0.13
Nodes (6): Win32Window::GetClientArea(), Win32Window::Show(), EnableNonClientDpiScaling, WindowClassRegistrar, class_registered_, instance_

### Community 19 - "Community 19"
Cohesion: 0.15
Nodes (8): build, main, MyApp, build, _buildAdaptiveIcon, currentIndex, CustomBottomNavigationBar, _onItemTapped

### Community 20 - "Community 20"
Cohesion: 0.12
Nodes (16): _account, createState, image, initState, _isUploading, merchantBank, orderLimitTime, PaidSettleDialog (+8 more)

### Community 21 - "Community 21"
Cohesion: 0.17
Nodes (14): VideoPreviewPage, _VideoPreviewPageState, OrderPage, _OrderPageState, PersonalPage, _PersonalPageState, PlanPage, _PlanPageState (+6 more)

### Community 22 - "Community 22"
Cohesion: 0.12
Nodes (15): _account, createState, delayDay, delayFeeText, image, initState, insOrderDepositDelay, _isSubmitting (+7 more)

### Community 23 - "Community 23"
Cohesion: 0.12
Nodes (10): build, _controller, createState, initState, _loanAmount, loanReady, _onTextChanged, planData (+2 more)

### Community 24 - "Community 24"
Cohesion: 0.15
Nodes (10): insOrderDepositDelay, InsOrderDepositDelayService, _insOrderDepositDelayUrl, uptOrderDepositSettle, UptOrderDepositSettleService, _uptOrderDepositSettleUrl, merchant, uptUserDetail (+2 more)

### Community 25 - "Community 25"
Cohesion: 0.14
Nodes (13): fromJson, hasVideo, login, LoginService, _loginUrl, merchant, qrImg, qrLink (+5 more)

### Community 26 - "Community 26"
Cohesion: 0.14
Nodes (8): Scale(), Point, x, y, Size, height, width, Win32Window::Win32Window()

### Community 27 - "Community 27"
Cohesion: 0.19
Nodes (7): FlutterWindow::OnCreate(), Win32Window::Destroy(), Win32Window::OnCreate(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 28 - "Community 28"
Cohesion: 0.15
Nodes (8): PermissionService, requestCameraPermission, requestContactsPermission, requestLocationPermission, requestMicrophonePermission, requestPermission, requestPhonePermission, requestPhotosPermission

### Community 29 - "Community 29"
Cohesion: 0.17
Nodes (11): build, createState, CupertinoSliderWidget, _CupertinoSliderWidgetState, _currentValue, didUpdateWidget, initState, max (+3 more)

### Community 30 - "Community 30"
Cohesion: 0.17
Nodes (10): build, _buildMaskedIdField, _buildReadOnlyField, _buildTextField, formKey, loanReady, masked, userBankData (+2 more)

### Community 31 - "Community 31"
Cohesion: 0.17
Nodes (11): _buildHeader, _navigateIfAuthenticated, uptUserDetail, _navigateIfAuthenticated, build, build, build, _fixedPlanCard (+3 more)

### Community 32 - "Community 32"
Cohesion: 0.17
Nodes (7): build, DisabledButton, title, buildScrollbar, NoScrollBehavior, build, UploadContractDialog

### Community 33 - "Community 33"
Cohesion: 0.18
Nodes (8): build, ButtonStyle00, onPressed, title, build, ButtonStyle01, onPressed, title

### Community 34 - "Community 34"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 35 - "Community 35"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 36 - "Community 36"
Cohesion: 0.22
Nodes (7): AuthorizationException, AuthorizationExceptionCode, AuthorizationExceptionCodeExtension, code, message, recording, toString

### Community 40 - "Community 40"
Cohesion: 0.22
Nodes (7): build, _buildUploadImageBox, image, isUploading, onPickImage, uploadProgress, UploadSettleImageWidget

### Community 41 - "Community 41"
Cohesion: 0.22
Nodes (5): build, confirmedVideoFile, onRecordVideo, UploadVideoWidget, videoController

### Community 42 - "Community 42"
Cohesion: 0.22
Nodes (7): MyHomePage, LoginPage, ResetPasswordPage, build, CustomCloseButton, ExtendPaymentDetailDialog, PaidSettleDetailDialog

### Community 43 - "Community 43"
Cohesion: 0.22
Nodes (6): cameraStatus, contactsStatus, locationStatus, microphoneStatus, photosStatus, printPermissionsStatus

### Community 44 - "Community 44"
Cohesion: 0.25
Nodes (6): build, _buildUploadImageBox, images, isUploading, UploadImageWidget, uploadProgress

### Community 45 - "Community 45"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, app_icon_name, image_path, ios, remove_alpha_ios

### Community 46 - "Community 46"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 47 - "Community 47"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 48 - "Community 48"
Cohesion: 0.29
Nodes (6): flutter_launcher_icons, android, flavor, image_path, ios, remove_alpha_ios

### Community 49 - "Community 49"
Cohesion: 0.40
Nodes (3): AuthorizationType, AuthorizationTypeExtension, CallTypeExtension

### Community 50 - "Community 50"
Cohesion: 0.33
Nodes (4): merchant, uptPassword, UptPasswordService, _uptPasswordUrl

### Community 51 - "Community 51"
Cohesion: 0.33
Nodes (4): calOrderDelay, CalOrderDelayService, _calOrderDelayUrl, merchant

### Community 52 - "Community 52"
Cohesion: 0.33
Nodes (4): doContractSign, DoContractSignService, _doContractSignUrl, merchant

### Community 53 - "Community 53"
Cohesion: 0.33
Nodes (6): devtools_options.yaml, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 54 - "Community 54"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 55 - "Community 55"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/AppIcon-default.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 56 - "Community 56"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/AppIcon-m00001.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 57 - "Community 57"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/AppIcon-m00002.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 58 - "Community 58"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/AppIcon-m00003.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 59 - "Community 59"
Cohesion: 0.33
Nodes (6): ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 60 - "Community 60"
Cohesion: 0.33
Nodes (6): macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 61 - "Community 61"
Cohesion: 0.33
Nodes (6): .vs/ProjectSettings.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 62 - "Community 62"
Cohesion: 0.33
Nodes (6): .vs/test7/v17/DocumentLayout.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 63 - "Community 63"
Cohesion: 0.33
Nodes (6): .vscode/launch.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 64 - "Community 64"
Cohesion: 0.33
Nodes (6): .vscode/settings.json, ast_empty, ast_hash, mtime, seen, semantic_hash

### Community 65 - "Community 65"
Cohesion: 0.33
Nodes (5): build, QrHeaderWidget, qrImg, qrName, screenWidth

### Community 66 - "Community 66"
Cohesion: 0.33
Nodes (5): build, screenWidth, SummaryCard, title, value

### Community 67 - "Community 67"
Cohesion: 0.40
Nodes (5): analysis_options.yaml, ast_hash, mtime, seen, semantic_hash

### Community 68 - "Community 68"
Cohesion: 0.40
Nodes (5): android/app/build.gradle.kts, ast_hash, mtime, seen, semantic_hash

### Community 69 - "Community 69"
Cohesion: 0.40
Nodes (5): android/app/src/main/kotlin/com/example/test7/MainActivity.kt, ast_hash, mtime, seen, semantic_hash

### Community 70 - "Community 70"
Cohesion: 0.40
Nodes (5): android/build.gradle.kts, ast_hash, mtime, seen, semantic_hash

### Community 71 - "Community 71"
Cohesion: 0.40
Nodes (5): android/settings.gradle.kts, ast_hash, mtime, seen, semantic_hash

### Community 72 - "Community 72"
Cohesion: 0.40
Nodes (5): flutter_launcher_icons-default.yaml, ast_hash, mtime, seen, semantic_hash

### Community 73 - "Community 73"
Cohesion: 0.40
Nodes (5): flutter_launcher_icons-m00001.yaml, ast_hash, mtime, seen, semantic_hash

### Community 74 - "Community 74"
Cohesion: 0.40
Nodes (5): flutter_launcher_icons-m00002.yaml, ast_hash, mtime, seen, semantic_hash

### Community 75 - "Community 75"
Cohesion: 0.40
Nodes (5): flutter_launcher_icons-m00003.yaml, ast_hash, mtime, seen, semantic_hash

### Community 76 - "Community 76"
Cohesion: 0.40
Nodes (5): ios/Runner/AppDelegate.swift, ast_hash, mtime, seen, semantic_hash

### Community 77 - "Community 77"
Cohesion: 0.40
Nodes (5): ios/Runner/Runner-Bridging-Header.h, ast_hash, mtime, seen, semantic_hash

### Community 78 - "Community 78"
Cohesion: 0.40
Nodes (5): ios/RunnerTests/RunnerTests.swift, ast_hash, mtime, seen, semantic_hash

### Community 79 - "Community 79"
Cohesion: 0.40
Nodes (5): lib/constants/error_codes.dart, ast_hash, mtime, seen, semantic_hash

### Community 80 - "Community 80"
Cohesion: 0.40
Nodes (5): lib/main.dart, ast_hash, mtime, seen, semantic_hash

### Community 81 - "Community 81"
Cohesion: 0.40
Nodes (5): lib/models/api_error.dart, ast_hash, mtime, seen, semantic_hash

### Community 82 - "Community 82"
Cohesion: 0.40
Nodes (5): lib/providers/auth_provider.dart, ast_hash, mtime, seen, semantic_hash

### Community 83 - "Community 83"
Cohesion: 0.40
Nodes (5): lib/providers/authorization_api.dart, ast_hash, mtime, seen, semantic_hash

### Community 84 - "Community 84"
Cohesion: 0.40
Nodes (5): lib/providers/authorization_exception.dart, ast_hash, mtime, seen, semantic_hash

### Community 85 - "Community 85"
Cohesion: 0.40
Nodes (5): lib/providers/authorization_recording.dart, ast_hash, mtime, seen, semantic_hash

### Community 86 - "Community 86"
Cohesion: 0.40
Nodes (5): lib/providers/authorization_type.dart, ast_hash, mtime, seen, semantic_hash

### Community 87 - "Community 87"
Cohesion: 0.40
Nodes (5): lib/providers/print_permissions_status.dart, ast_hash, mtime, seen, semantic_hash

### Community 88 - "Community 88"
Cohesion: 0.40
Nodes (5): lib/routes/home_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 89 - "Community 89"
Cohesion: 0.40
Nodes (5): lib/routes/login_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 90 - "Community 90"
Cohesion: 0.40
Nodes (5): lib/routes/order_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 91 - "Community 91"
Cohesion: 0.40
Nodes (5): lib/routes/personal_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 92 - "Community 92"
Cohesion: 0.40
Nodes (5): lib/routes/plan_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 93 - "Community 93"
Cohesion: 0.40
Nodes (5): lib/routes/reset_password_page.dart, ast_hash, mtime, seen, semantic_hash

### Community 94 - "Community 94"
Cohesion: 0.40
Nodes (5): lib/services/api_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 95 - "Community 95"
Cohesion: 0.40
Nodes (5): lib/services/cal_order_delay_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 96 - "Community 96"
Cohesion: 0.40
Nodes (5): lib/services/do_contract_sign_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 97 - "Community 97"
Cohesion: 0.40
Nodes (5): lib/services/get_contract_tmp_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 98 - "Community 98"
Cohesion: 0.40
Nodes (5): lib/services/get_finish_contract_tmp_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 99 - "Community 99"
Cohesion: 0.40
Nodes (5): lib/services/get_merchant_data_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 100 - "Community 100"
Cohesion: 0.40
Nodes (5): lib/services/get_order_deposit_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 101 - "Community 101"
Cohesion: 0.40
Nodes (5): lib/services/get_order_withdraw_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 102 - "Community 102"
Cohesion: 0.40
Nodes (5): lib/services/get_plan_data_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 103 - "Community 103"
Cohesion: 0.40
Nodes (5): lib/services/get_user_data_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 104 - "Community 104"
Cohesion: 0.40
Nodes (5): lib/services/ins_order_deposit_delay_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 105 - "Community 105"
Cohesion: 0.40
Nodes (5): lib/services/ins_order_withdraw_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 106 - "Community 106"
Cohesion: 0.40
Nodes (5): lib/services/login_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 107 - "Community 107"
Cohesion: 0.40
Nodes (5): lib/services/logout_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 108 - "Community 108"
Cohesion: 0.40
Nodes (5): lib/services/permission_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 109 - "Community 109"
Cohesion: 0.40
Nodes (5): lib/services/upt_order_deposit_settle_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 110 - "Community 110"
Cohesion: 0.40
Nodes (5): lib/services/upt_password_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 111 - "Community 111"
Cohesion: 0.40
Nodes (5): lib/services/upt_user_detail_service.dart, ast_hash, mtime, seen, semantic_hash

### Community 112 - "Community 112"
Cohesion: 0.40
Nodes (5): lib/widgets/button_style00.dart, ast_hash, mtime, seen, semantic_hash

### Community 113 - "Community 113"
Cohesion: 0.40
Nodes (5): lib/widgets/button_style01.dart, ast_hash, mtime, seen, semantic_hash

### Community 114 - "Community 114"
Cohesion: 0.40
Nodes (5): lib/widgets/button_style02.dart, ast_hash, mtime, seen, semantic_hash

### Community 115 - "Community 115"
Cohesion: 0.40
Nodes (5): lib/widgets/close_button.dart, ast_hash, mtime, seen, semantic_hash

### Community 116 - "Community 116"
Cohesion: 0.40
Nodes (5): lib/widgets/cupertino_slider.dart, ast_hash, mtime, seen, semantic_hash

### Community 117 - "Community 117"
Cohesion: 0.40
Nodes (5): lib/widgets/custom_bottom_navigation_bar.dart, ast_hash, mtime, seen, semantic_hash

### Community 118 - "Community 118"
Cohesion: 0.40
Nodes (5): lib/widgets/custom_floating_action_button.dart, ast_hash, mtime, seen, semantic_hash

### Community 119 - "Community 119"
Cohesion: 0.40
Nodes (5): lib/widgets/disable_button.dart, ast_hash, mtime, seen, semantic_hash

### Community 120 - "Community 120"
Cohesion: 0.40
Nodes (5): lib/widgets/download_file.dart, ast_hash, mtime, seen, semantic_hash

### Community 121 - "Community 121"
Cohesion: 0.40
Nodes (5): lib/widgets/extend_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 122 - "Community 122"
Cohesion: 0.40
Nodes (5): lib/widgets/extend_payment_detail_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 123 - "Community 123"
Cohesion: 0.40
Nodes (5): lib/widgets/extend_payment_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 124 - "Community 124"
Cohesion: 0.40
Nodes (5): lib/widgets/fixed_plan_dalog.dart, ast_hash, mtime, seen, semantic_hash

### Community 125 - "Community 125"
Cohesion: 0.40
Nodes (5): lib/widgets/flexibled_plan_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 126 - "Community 126"
Cohesion: 0.40
Nodes (5): lib/widgets/header_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 127 - "Community 127"
Cohesion: 0.40
Nodes (5): lib/widgets/loan_plan.dart, ast_hash, mtime, seen, semantic_hash

### Community 128 - "Community 128"
Cohesion: 0.40
Nodes (5): lib/widgets/no_scroll_behavior.dart, ast_hash, mtime, seen, semantic_hash

### Community 129 - "Community 129"
Cohesion: 0.40
Nodes (5): lib/widgets/order_detail_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 130 - "Community 130"
Cohesion: 0.40
Nodes (5): lib/widgets/order_ongoing_card.dart, ast_hash, mtime, seen, semantic_hash

### Community 131 - "Community 131"
Cohesion: 0.40
Nodes (5): lib/widgets/order_progress_card.dart, ast_hash, mtime, seen, semantic_hash

### Community 132 - "Community 132"
Cohesion: 0.40
Nodes (5): lib/widgets/order_toggle_buttons.dart, ast_hash, mtime, seen, semantic_hash

### Community 133 - "Community 133"
Cohesion: 0.40
Nodes (5): lib/widgets/paid_settle_detail_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 134 - "Community 134"
Cohesion: 0.40
Nodes (5): lib/widgets/paid_settle_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 135 - "Community 135"
Cohesion: 0.40
Nodes (5): lib/widgets/qr_header_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 136 - "Community 136"
Cohesion: 0.40
Nodes (5): lib/widgets/signature_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 137 - "Community 137"
Cohesion: 0.40
Nodes (5): lib/widgets/summary_card.dart, ast_hash, mtime, seen, semantic_hash

### Community 138 - "Community 138"
Cohesion: 0.40
Nodes (5): lib/widgets/upload_contract_dialog.dart, ast_hash, mtime, seen, semantic_hash

### Community 139 - "Community 139"
Cohesion: 0.40
Nodes (5): lib/widgets/upload_image_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 140 - "Community 140"
Cohesion: 0.40
Nodes (5): lib/widgets/upload_settle_image_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 141 - "Community 141"
Cohesion: 0.40
Nodes (5): lib/widgets/upload_video_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 142 - "Community 142"
Cohesion: 0.40
Nodes (5): lib/widgets/user_data_fields_widget.dart, ast_hash, mtime, seen, semantic_hash

### Community 143 - "Community 143"
Cohesion: 0.40
Nodes (5): linux/flutter/generated_plugin_registrant.cc, ast_hash, mtime, seen, semantic_hash

### Community 144 - "Community 144"
Cohesion: 0.40
Nodes (5): linux/flutter/generated_plugin_registrant.h, ast_hash, mtime, seen, semantic_hash

### Community 145 - "Community 145"
Cohesion: 0.40
Nodes (5): linux/runner/main.cc, ast_hash, mtime, seen, semantic_hash

### Community 146 - "Community 146"
Cohesion: 0.40
Nodes (5): linux/runner/my_application.cc, ast_hash, mtime, seen, semantic_hash

### Community 147 - "Community 147"
Cohesion: 0.40
Nodes (5): linux/runner/my_application.h, ast_hash, mtime, seen, semantic_hash

### Community 148 - "Community 148"
Cohesion: 0.40
Nodes (5): macos/Flutter/GeneratedPluginRegistrant.swift, ast_hash, mtime, seen, semantic_hash

### Community 149 - "Community 149"
Cohesion: 0.40
Nodes (5): macos/Runner/AppDelegate.swift, ast_hash, mtime, seen, semantic_hash

### Community 150 - "Community 150"
Cohesion: 0.40
Nodes (5): macos/Runner/MainFlutterWindow.swift, ast_hash, mtime, seen, semantic_hash

### Community 151 - "Community 151"
Cohesion: 0.40
Nodes (5): macos/RunnerTests/RunnerTests.swift, ast_hash, mtime, seen, semantic_hash

### Community 152 - "Community 152"
Cohesion: 0.40
Nodes (3): ErrorCodes, getMessage, messages

### Community 153 - "Community 153"
Cohesion: 0.40
Nodes (4): ApiError, errorCode, errorMessage, fromJson

### Community 154 - "Community 154"
Cohesion: 0.40
Nodes (4): getContractTmp, GetContractTmpService, _getContractTmpUrl, merchant

### Community 155 - "Community 155"
Cohesion: 0.40
Nodes (3): getContractSign, GetContractSignService, _getContractSignUrl

### Community 156 - "Community 156"
Cohesion: 0.40
Nodes (4): getMerchantData, GetMerchantDataService, _getMerchantDataUrl, merchant

### Community 157 - "Community 157"
Cohesion: 0.40
Nodes (4): _getOrderDataUrl, getOrderDeposit, GetOrderDepositService, merchant

### Community 158 - "Community 158"
Cohesion: 0.40
Nodes (4): getOrderWithdraw, GetOrderWithdrawService, _getOrderWithdrawUrl, merchant

### Community 159 - "Community 159"
Cohesion: 0.40
Nodes (4): getPlanData, GetPlanDataService, _getPlanDataUrl, merchant

### Community 160 - "Community 160"
Cohesion: 0.40
Nodes (4): getUserData, GetUserDataService, _getUserDataUrl, merchant

### Community 161 - "Community 161"
Cohesion: 0.40
Nodes (4): insOrderWithdraw, InsOrderWithdrawService, _insOrderWithdrawUrl, merchant

### Community 162 - "Community 162"
Cohesion: 0.40
Nodes (3): logout, LogoutService, _logoutUrl

### Community 163 - "Community 163"
Cohesion: 0.40
Nodes (4): build, ButtonStyle02, onPressed, title

### Community 164 - "Community 164"
Cohesion: 0.40
Nodes (3): build, CustomFloatingActionButton, qrLink

### Community 165 - "Community 165"
Cohesion: 0.50
Nodes (3): include, linter, rules

### Community 166 - "Community 166"
Cohesion: 0.50
Nodes (3): pubspec.yaml, mtime, seen

### Community 168 - "Community 168"
Cohesion: 0.50
Nodes (3): build, OrderToggleButtonsWidget, selectedIndex

## Knowledge Gaps
- **452 isolated node(s):** `ErrorCodes`, `messages`, `getMessage`, `main`, `build` (+447 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 1036 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Community 27` to `Community 0`, `Community 35`, `Community 38`, `Community 18`, `Community 26`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **What connects `ErrorCodes`, `messages`, `getMessage` to the rest of the system?**
  _452 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.05180388529139685 - nodes in this community are weakly interconnected._
- **Why does `AuthProvider` connect `Community 17` to `Community 0`, `Community 3`, `Community 4`, `Community 5`, `Community 7`, `Community 8`, `Community 42`, `Community 10`, `Community 11`, `Community 12`, `Community 14`, `Community 16`, `Community 19`, `Community 20`, `Community 21`, `Community 22`, `Community 31`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.047619047619047616 - nodes in this community are weakly interconnected._
- **Why does `AuthorizationService` connect `Community 10` to `Community 4`, `Community 5`, `Community 8`, `Community 9`, `Community 11`, `Community 14`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.0620782726045884 - nodes in this community are weakly interconnected._