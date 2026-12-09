import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/routes/personal_page.dart';
import 'package:test7/widgets/qr_header_widget.dart';
import 'package:test7/widgets/custom_floating_action_button.dart';
import 'package:test7/widgets/fixed_plan_dalog.dart';
import 'package:test7/widgets/loan_plan.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/routes/login_page.dart';
import 'package:test7/services/get_plan_data_service.dart';
import 'package:test7/widgets/button_style01.dart';
import 'package:test7/widgets/button_style02.dart';
import 'package:test7/widgets/custom_bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});
  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  String? _token;
  String? _account;
  String? _qrName;
  String? _serviceLink;
  String? _qrImg;
  String? _qrLink;
  String? _loanReady;
  List<Map<String, dynamic>>? _planData; // 使用 List 來儲存方案資料
  late AuthorizationService authService;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      // print('Token: $_token');
      // print('Account: $_account');
      if (_token != null && _account != null) {
        authService = AuthorizationService(account: _account!, token: _token!);
        _getPlanData();
      } else {
        print("連線異常，請重新登入");
      }
    });
  }

  Future<void> _getPlanData() async {
    try {
      final getplanDataService = GetPlanDataService();
      final planData = await getplanDataService.getPlanData(_token!);
      if (planData != null) {
        setState(() {
          _planData = List<Map<String, dynamic>>.from(planData);
        });
      } else {
        print('planData != null');
      }
    } catch (e) {
      String errorMsg = '獲取方案資料失敗';
      // 直接將 e 轉成 int
      int? code = int.tryParse(e.toString());
      if (code != null) {
        errorMsg = ErrorCodes.getMessage(code);
      } else {
        errorMsg = e.toString();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(' $errorMsg')));
      print('獲取方案資料失敗: $errorMsg');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // 獲取螢幕寬度
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        _token = authProvider.token;
        _account = authProvider.account;
        _serviceLink = authProvider.serviceLink;
        _qrName = authProvider.qrName;
        _qrLink = authProvider.qrLink; // 獲取最新的 QR 連結
        _qrImg = authProvider.qrImg;
        _loanReady = authProvider.loanReady;

        return Scaffold(
          resizeToAvoidBottomInset: true, // 確保頁面會自動調整避免被鍵盤遮擋
          body: SingleChildScrollView(
            // 使用 SingleChildScrollView 使整個頁面可滾動
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/00_APP_註冊登入/top_bg.png'), // 背景圖片路徑
                  fit: BoxFit.contain, // 背景圖片填充方式
                  alignment: Alignment.topCenter, // 背景圖片對齊方式
                ),
              ),
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Column(
                children: [
                  // _buildHeader(screenWidth),
                  QrHeaderWidget(
                    screenWidth: screenWidth,
                    qrName: _qrName,
                    qrImg: _qrImg,
                  ),
                  // 方案選項區塊
                  _planData !=
                          null // 確保 _planData 不為 null
                      ? Column(
                        // 使用 Column 來包裝 ListView
                        children: List.generate(_planData!.length, (index) {
                          return LoanPlan(
                            screenWidth,
                            _planData![index], // 傳遞整個計畫資料
                            _loanReady!,
                          );
                        }),
                      )
                      : const CircularProgressIndicator(), // 如果 _planData 為 null，顯示加載指示器
                  ButtonStyle02(
                    title: '免費諮詢',
                    onPressed: () {
                      _serviceLink != null && _serviceLink!.isNotEmpty
                          ? launchUrl(Uri.parse(_serviceLink!))
                          : ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('服務連結無效或未設定')),
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: CustomFloatingActionButton(
            qrLink: _qrLink,
          ), // 使用自定義的浮動按鈕

          bottomNavigationBar: CustomBottomNavigationBar(currentIndex: 1),
        );
      },
    );
  }
}
