import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/routes/login_page.dart';
import 'package:test7/routes/plan_page.dart';
import 'package:test7/services/get_order_deposit_service.dart';
import 'package:test7/services/get_order_withdraw_service.dart';
import 'package:test7/widgets/qr_header_widget.dart';
import 'package:test7/widgets/button_style02.dart';
import 'package:test7/widgets/custom_floating_action_button.dart';
import 'package:test7/widgets/order_ongoing_card.dart';
import 'package:test7/widgets/order_progress_card.dart';
import 'package:test7/widgets/summary_card.dart';
import 'package:test7/widgets/order_toggle_buttons.dart';
import 'package:test7/widgets/custom_bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});
  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  int _selectedIndex = 0;
  String? _token;
  String? _account;
  String? _qrName;
  String? _qrLink;
  String? _serviceLink;
  String? _qrImg;
  List<Map<String, dynamic>>? _orderProgressData;
  List<Map<String, dynamic>>? _orderOngoingData;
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
        _getOrderWithdraw();
        // _getOrderDeposit();
      } else {
        print("連線異常，請重新登入");
      }
    });
  }

  // 獲取借款訂單
  Future<void> _getOrderWithdraw() async {
    try {
      final getOrderWithdrawService = GetOrderWithdrawService();
      final orderProgressData = await getOrderWithdrawService.getOrderWithdraw(
        _token!,
      );
      if (orderProgressData != null) {
        setState(() {
          _orderProgressData = List<Map<String, dynamic>>.from(
            orderProgressData,
          );
        });
      } else {
        print('orderProgressData == null');
      }
    } catch (e) {
      String errorMsg = '獲取借款訂單失敗';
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
      print('獲取借款訂單失敗: $errorMsg');
    }
  }

  // 獲取還款訂單
  Future<void> _getOrderDeposit() async {
    try {
      final getOrderDepositService = GetOrderDepositService();
      final orderOngoingData = await getOrderDepositService.getOrderDeposit(
        _token!,
      );
      if (orderOngoingData != null) {
        setState(() {
          _orderOngoingData = List<Map<String, dynamic>>.from(orderOngoingData);
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取還款訂單失敗')));
      }
    } catch (e) {
      String errorMsg = '獲取還款訂單失敗';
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
      print('獲取還款訂單失敗: $errorMsg');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        _token = authProvider.token;
        _account = authProvider.account;
        _qrName = authProvider.qrName;
        _qrLink = authProvider.qrLink; // 獲取最新的 QR 連結
        _serviceLink = authProvider.serviceLink;
        _qrImg = authProvider.qrImg;
        // 這裡可以根據需要再呼叫 _getPlanData() 或 setState

        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/00_APP_註冊登入/top_bg.png'),
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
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
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromARGB(25, 0, 0, 0),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(screenWidth * 0.01),
                        child: Column(
                          children: [
                            _buildToggleButtons(screenWidth),
                            SizedBox(
                              width: screenWidth * 0.8,
                              child: Divider(color: Colors.grey, thickness: 1),
                            ),
                            SizedBox(
                              height: screenHeight * 0.75,
                              child:
                                  _selectedIndex == 0
                                      ? _orderProgressList(
                                        _orderProgressData,
                                        screenWidth,
                                      )
                                      : _orderOngoingList(
                                        _orderOngoingData,
                                        screenWidth,
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: CustomFloatingActionButton(
            qrLink: _qrLink,
          ), // 使用自定義的浮動按鈕

          bottomNavigationBar: CustomBottomNavigationBar(currentIndex: 2),
        );
      },
    );
  }

  Widget _buildToggleButtons(double screenWidth) {
    return OrderToggleButtonsWidget(
      selectedIndex: _selectedIndex,
      onPressed: (int index) {
        setState(() {
          _selectedIndex = index;
          if (index == 0) {
            _getOrderWithdraw();
          } else {
            _getOrderDeposit();
          }
        });
      },
    );
  }

  Widget _orderProgressList(
    List<Map<String, dynamic>>? withdrawOrders,
    double screenWidth,
  ) {
    // 如果 withdrawOrders 為 null，顯示加載指示器
    if (withdrawOrders == null) {
      return Center(
        child: CircularProgressIndicator(), // 顯示加載指示器
      );
    }
    // 如果 withdrawOrders 為空，設定延遲後顯示 "沒有進度訂單"
    if (withdrawOrders.isEmpty) {
      return FutureBuilder(
        future: Future.delayed(Duration(seconds: 1)), // 設定 2 秒的延遲
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator()); // 顯示加載指示器
          } else {
            return Center(child: Text("暫無資料")); // 顯示暫無資料
          }
        },
      );
    }
    // 如果 withdrawOrders 不為 null 且不為空，顯示訂單列表
    return SingleChildScrollView(
      child: Column(
        children: [
          ...withdrawOrders.map(
            (order) =>
                OrderProgressCard(order: order, screenWidth: screenWidth),
          ),
          ButtonStyle02(
            title: '免費諮詢',
            onPressed: () {
              _serviceLink != null && _serviceLink!.isNotEmpty
                  ? launchUrl(Uri.parse(_serviceLink!))
                  : ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('服務連結無效或未設定')));
            },
          ),
          SizedBox(height: screenWidth * 0.1),
        ],
      ),
    );
  }

  Widget _orderOngoingList(
    List<Map<String, dynamic>>? depositOrders,
    double screenWidth,
  ) {
    // 如果 depositOrders 為 null，顯示加載指示器
    if (depositOrders == null) {
      return Center(
        child: CircularProgressIndicator(), // 顯示加載指示器
      );
    }
    // 如果 depositOrders 為空，設定延遲後顯示 "暫無資料"
    if (depositOrders.isEmpty) {
      return FutureBuilder(
        future: Future.delayed(Duration(seconds: 1)), // 設定 2 秒的延遲
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator()); // 顯示加載指示器
          } else {
            return Center(child: Text("暫無資料")); // 顯示暫無資料
          }
        },
      );
    }
    // 如果 depositOrders 不為 null 且不為空，顯示訂單列表
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildOngoingOrdersSection(
            depositOrders,
            screenWidth,
          ), // 將這個方法的返回值放在 children 中
          ...depositOrders.map(
            (depositOrders) => OrderOngoingCard(
              order: depositOrders,
              screenWidth: screenWidth,
            ),
          ),
          ButtonStyle02(
            title: '免費諮詢',
            onPressed: () {
              _serviceLink != null && _serviceLink!.isNotEmpty
                  ? launchUrl(Uri.parse(_serviceLink!))
                  : ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('服務連結無效或未設定')));
            },
          ),
          SizedBox(height: screenWidth * 0.1),
          // SizedBox(height: screenWidth * 0.1),
        ],
      ),
    );
  }

  Widget _buildOngoingOrdersSection(
    List<Map<String, dynamic>> orders,
    double screenWidth,
  ) {
    int totalPendingOrders = orders.length;
    double totalAmount = orders.fold(0, (sum, order) {
      String amountStr = order['nRemainRepayMoney'].toString().replaceAll(
        RegExp(r'[^\d.]'),
        '',
      );
      double amount = double.tryParse(amountStr) ?? 0.0;
      return sum + amount;
    });
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SummaryCard(
              title: "待償還訂單數量",
              value: totalPendingOrders.toString(),
              screenWidth: screenWidth,
            ),
            SummaryCard(
              title: "待償還總金額",
              value: "NTD${totalAmount.toString()}",
              screenWidth: screenWidth,
            ),
          ],
        ),
        SizedBox(height: screenWidth * 0.01),
      ],
    );
  }
}
