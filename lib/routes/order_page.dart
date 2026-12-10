import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/routes/plan_page.dart';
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
  List<Map<String, dynamic>>? _orderProgressData;
  List<Map<String, dynamic>>? _orderOngoingData;
  bool _isLoading = true;
  Object? _loadError;
  int _loadGeneration = 0;
  late final DemoLoanReviewProvider _reviewProvider;

  @override
  void initState() {
    super.initState();
    _reviewProvider = context.read<DemoLoanReviewProvider>();
    _reviewProvider.addListener(_handleLoanOrdersChanged);
    _loadOrderData();
  }

  @override
  void dispose() {
    _reviewProvider.removeListener(_handleLoanOrdersChanged);
    super.dispose();
  }

  void _handleLoanOrdersChanged() {
    if (_selectedIndex == 0) _loadOrderData();
  }

  Future<void> _loadOrderData() async {
    final generation = ++_loadGeneration;
    final selectedIndex = _selectedIndex;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final repository = context.read<DemoRepository>();
      if (selectedIndex == 0) {
        final orders = await repository.loadLoanOrders();
        if (!mounted || generation != _loadGeneration) return;
        setState(() {
          _orderProgressData = _mapLoanOrders(orders);
        });
      } else {
        final orders = await repository.loadRepaymentOrders();
        if (!mounted || generation != _loadGeneration) return;
        setState(() {
          _orderOngoingData = _mapRepaymentOrders(orders);
        });
      }
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadError = error;
      });
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> _mapLoanOrders(List<LoanOrder> orders) => orders
      .map(
        (order) => {
          'sPlanName': order.planName,
          'nOrderMoney': order.orderMoney.toString(),
          'sCreateTime': order.createdAt.toIso8601String(),
          'nChkStatus': order.checkStatusCode,
          'nContractStatus': order.contractStatusCode,
          'sWithdrawOrder': order.withdrawOrder,
        },
      )
      .toList(growable: false);

  List<Map<String, dynamic>> _mapRepaymentOrders(List<RepaymentOrder> orders) =>
      orders
          .map(
            (order) => {
              'sPlanName': order.planName,
              'nRemainRepayMoney': order.remainRepayMoney.toString(),
              'sOrderLimitTime': order.orderLimitTime.toIso8601String(),
              'nChkStatus': order.checkStatusCode,
              'sRealName': order.realName,
              'sWithdrawOrder': order.withdrawOrder,
              'sMerchantBank': order.merchantBank,
              'sImg': order.receiptPath ?? '',
              'aDetail': {
                for (final extension in order.extensions)
                  extension.id: {
                    'nId': extension.id,
                    'nDelayStatus': extension.statusCode,
                    'nDelayMoney': extension.delayMoney,
                    'nDelayCount': extension.delayCount,
                    'sOldLimitTime': extension.oldLimitTime.toIso8601String(),
                    'sOrderLimitTime':
                        extension.orderLimitTime.toIso8601String(),
                  },
              },
            },
          )
          .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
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
                        qrName: authProvider.qrName,
                        qrImg: authProvider.qrImg,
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
                              child: _buildOrderList(
                                screenWidth,
                                authProvider.serviceLink,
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
            qrLink: authProvider.qrLink,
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
        if (index == _selectedIndex) return;
        setState(() {
          _selectedIndex = index;
        });
        _loadOrderData();
      },
    );
  }

  Widget _buildOrderList(double screenWidth, String? serviceLink) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('無法載入本機示範訂單'),
            TextButton(onPressed: _loadOrderData, child: const Text('重試')),
          ],
        ),
      );
    }

    return _selectedIndex == 0
        ? _orderProgressList(_orderProgressData ?? [], screenWidth, serviceLink)
        : _orderOngoingList(_orderOngoingData ?? [], screenWidth, serviceLink);
  }

  Widget _orderProgressList(
    List<Map<String, dynamic>> withdrawOrders,
    double screenWidth,
    String? serviceLink,
  ) {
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
            (order) => OrderProgressCard(
              order: order,
              screenWidth: screenWidth,
              isDemoReadOnly: true,
            ),
          ),
          ButtonStyle02(
            title: '免費諮詢',
            onPressed: () {
              serviceLink != null && serviceLink.isNotEmpty
                  ? launchUrl(Uri.parse(serviceLink))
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
    List<Map<String, dynamic>> depositOrders,
    double screenWidth,
    String? serviceLink,
  ) {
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
            (order) => OrderOngoingCard(
              order: order,
              screenWidth: screenWidth,
              isDemoReadOnly: true,
              onDemoRepaymentSubmitted: _loadOrderData,
            ),
          ),
          ButtonStyle02(
            title: '免費諮詢',
            onPressed: () {
              serviceLink != null && serviceLink.isNotEmpty
                  ? launchUrl(Uri.parse(serviceLink))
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
              title: "示範還款訂單數量",
              value: totalPendingOrders.toString(),
              screenWidth: screenWidth,
            ),
            SummaryCard(
              title: "示範還款總金額",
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
