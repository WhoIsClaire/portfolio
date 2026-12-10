import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/models/demo_models.dart' as demo_models;
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/widgets/qr_header_widget.dart';
import 'package:test7/widgets/custom_floating_action_button.dart';
import 'package:test7/widgets/loan_plan.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/widgets/button_style02.dart';
import 'package:test7/widgets/custom_bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});
  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  String? _qrName;
  String? _serviceLink;
  String? _qrImg;
  String? _qrLink;
  String _loanReady = 'unReady';
  List<Map<String, dynamic>> _planData = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPlanData();
  }

  Future<void> _loadPlanData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final demoLoanReviewProvider = context.read<DemoLoanReviewProvider>();
      final demoRepository = context.read<DemoRepository>();
      final plans = await demoLoanReviewProvider.loadLoanPlans();
      final profile = await demoRepository.loadUserProfile();
      final planData = plans.map(_toLegacyPlanData).toList(growable: false);

      if (!mounted) return;
      setState(() {
        _planData = planData;
        _loanReady = profile.isReadyForLoan ? 'ready' : 'unReady';
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = '載入方案資料失敗：$error';
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _toLegacyPlanData(demo_models.LoanPlan plan) {
    if (plan.type == demo_models.LoanPlanType.fixed &&
        plan.fixedAmount == null) {
      throw StateError('Fixed demo plan ${plan.id} has no fixed amount.');
    }

    return {
      'nPlanType': plan.type == demo_models.LoanPlanType.fixed ? '1' : '2',
      'nId': plan.id,
      'sPlanName': plan.name,
      'sPlanContent': plan.content,
      'nAmount': plan.fixedAmount?.toString(),
      'nAmountMin': plan.minimumAmount.toString(),
      'nAmountMax': plan.maximumAmount.toString(),
      'nAmountMaxLimit': plan.maximumApplicationAmount.toString(),
      'nPercent': plan.percent.toString(),
      'nActiveFee': plan.activeFeePercent.toString(),
      'nFee': plan.feePercent.toString(),
      'nAccMoney': plan.creditedAmount?.toString() ?? '',
      'nRepayDay': plan.repaymentDays.toString(),
      'nClick': plan.eligible ? '1' : '0',
      'nHasOrder': plan.hasActiveOrder ? 1 : 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // 獲取螢幕寬度
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        _serviceLink = authProvider.serviceLink;
        _qrName = authProvider.qrName;
        _qrLink = authProvider.qrLink; // 獲取最新的 QR 連結
        _qrImg = authProvider.qrImg;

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
                  if (_isLoading)
                    const CircularProgressIndicator()
                  else if (_loadError != null)
                    Column(
                      children: [
                        Text(_loadError!),
                        TextButton(
                          onPressed: _loadPlanData,
                          child: const Text('重新載入'),
                        ),
                      ],
                    )
                  else if (_planData.isEmpty)
                    const Text('暫無方案')
                  else
                    Column(
                      children: List.generate(_planData.length, (index) {
                        return LoanPlan(
                          screenWidth,
                          _planData[index],
                          _loanReady,
                        );
                      }),
                    ),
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
