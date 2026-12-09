import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/routes/order_page.dart';
import 'package:test7/routes/plan_page.dart';
import 'package:test7/services/ins_order_withdraw_service.dart';
import 'package:test7/widgets/button_style01.dart';
import 'package:test7/widgets/cupertino_slider.dart';

class FlexiblePlanDialog extends StatefulWidget {
  final String planId; // 方案名稱
  final String planName; // 方案名稱
  final double value; // 額度
  final double nAmountMin; // 額度下限
  final double nAmountMaxLimit; // 實際可選額度上限
  final String nPercent; // 借款利率(%)
  final String nActiveFee; // 開辦費
  final String nFee; // 手續費
  final String nAccMoney; // 到帳金額
  final String nRepayDay; // 還款天數
  const FlexiblePlanDialog({
    super.key,
    required this.planId,
    required this.planName,
    required this.value,
    required this.nAmountMin,
    required this.nAmountMaxLimit,
    required this.nPercent,
    required this.nActiveFee,
    required this.nFee,
    required this.nAccMoney,
    required this.nRepayDay,
  });
  @override
  State<FlexiblePlanDialog> createState() => _FlexiblePlanDialogState();
}

class _FlexiblePlanDialogState extends State<FlexiblePlanDialog> {
  String? _token;
  String? _account;
  late AuthorizationService authService; // 使用 late 關鍵字來延遲初始化
  late int _loanAmount; // 預設貸款金額
  final TextEditingController _controller = TextEditingController();
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token; // 獲取 token
      _account = authProvider.account; // 獲取帳號

      print('Token: $_token'); // 驗證 token 是否成功存取
      print('Account: $_account'); // 驗證帳號是否成功存取

      // 確保在 token 和 account 都不為 null 時初始化 authService
      if (_token != null && _account != null) {
        authService = AuthorizationService(
          // merchant: merchant,
          account: _account!,
          token: _token!,
        );
      } else {
        // 處理錯誤或提供預設行為
        print("未取得授權，請重新登入");
      }
    });
    _loanAmount =
        widget.value > widget.nAmountMaxLimit
            ? widget.nAmountMaxLimit.toInt()
            : widget.value.toInt();
    _controller.text = NumberFormat('#,###').format(_loanAmount);
    // _controller.text = NumberFormat(
    //   '#,###',
    // ).format(_loanAmount.toInt()); // 初始化輸入框數值
  }

  // 更新貸款金額漢文本框的顯示
  void _updateLoanAmount(double value) {
    setState(() {
      _loanAmount = value.toInt(); // 直接使用整數
      _controller.text = NumberFormat('#,###').format(value.toInt()); // 更新顯示的文本
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      ); // 將光標移到文本末尾
    });
  }

  void _onTextChanged(String value) {
    // 移除所有逗號進行轉換
    final parsedValue = int.tryParse(value.replaceAll(',', ''));

    if (parsedValue != null) {
      // 檢查 parsedValue 是否在有效範圍內
      if (parsedValue < widget.nAmountMin) {
        // 如果小於最小值，設置為最小值
        setState(() {
          _loanAmount = widget.nAmountMin.toInt();
          _controller.text = NumberFormat('#,###').format(_loanAmount);
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length), // 將光標移到文本末尾
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('金額不能小於最小貸款額度：${widget.nAmountMin.toInt()}元')),
        );
      } else if (parsedValue > widget.nAmountMaxLimit) {
        // 如果大於最大值，設置為最大值
        setState(() {
          _loanAmount = widget.nAmountMaxLimit.toInt();
          _controller.text = NumberFormat('#,###').format(_loanAmount);
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length), // 將光標移到文本末尾
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('金額不能大於最大貸款額度：${widget.nAmountMaxLimit.toInt()}元'),
          ),
        );
      } else {
        // 如果在範圍內，正常更新
        setState(() {
          _loanAmount = parsedValue; // 更新貸款金額
          _controller.text = NumberFormat(
            '#,###',
          ).format(_loanAmount); // 更新顯示文本
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length), // 將光標移到文本末尾
          );
        });
      }
    }
  }

  void _insOrderWithdraw() async {
    if (_token == null) return;
    try {
      final insOrderWithdrawService = InsOrderWithdrawService();
      final success = await insOrderWithdrawService.insOrderWithdraw(
        _token!,
        widget.planId,
        _loanAmount.toString(),
      );

      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('建立訂單成功')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('建立訂單錯誤')));
      }
    } catch (e) {
      String errorMsg = '建立訂單錯誤';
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
      print('建立訂單錯誤: $errorMsg');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // 獲取螢幕寬度
    return Dialog(
      // 對話框背景設為透明，便於點擊外層關閉
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        // 點擊空白處關閉對話框
        onTap: () => Navigator.pop(context),
        child: Container(
          color: Colors.black.withOpacity(0.5), // 添加一個半透明的黑色背景
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: SizedBox(
              child: Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // 使用最小化大小
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: Text(
                          widget.planName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      Container(height: 1, color: Colors.grey[400]),
                      SizedBox(height: screenWidth * 0.02),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("最小貸款額度: ${widget.nAmountMin.toInt()}元"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "最大貸款額度: ${widget.nAmountMaxLimit.toInt()}元",
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("貸款期限: 6日"),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("復借客戶可至官方LINE諮詢 最高額度"),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("僅慎申請 信用至上"),
                      ),
                      SizedBox(height: screenWidth * 0.05),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("借款額度:"),
                      ),
                      SizedBox(height: screenWidth * 0.05),
                      Container(
                        height: screenWidth * 0.07,
                        width: screenWidth * 0.4,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey,
                              spreadRadius: 1,
                              blurRadius: 2,
                              offset: const Offset(-1, 0),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _controller,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: false,
                          ),
                          textAlign: TextAlign.center,
                          textAlignVertical: TextAlignVertical.center,
                          onSubmitted: _onTextChanged,
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            color: Colors.black,
                          ),
                          decoration: InputDecoration(
                            hintText: '輸入貸款金額',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 20,
                            ),
                          ),
                        ),
                      ),
                      CupertinoSliderWidget(
                        value: _loanAmount.toDouble(),
                        min: widget.nAmountMin.toDouble(),
                        max: widget.nAmountMaxLimit.toDouble(),
                        onChanged: (value) {
                          _updateLoanAmount(value); // 將值四捨五入為整數
                        },
                      ),
                      SizedBox(height: screenWidth * 0.001),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "註:輸入貸款金額不能小於最小貸款額度， 不能大於最大貸款額度",
                          style: TextStyle(color: Colors.blue[200]),
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.05),
                      ButtonStyle01(
                        title: '提交',
                        onPressed: () {
                          // 檢查貸款金額是否在有效範圍內
                          if (_loanAmount < widget.nAmountMin ||
                              _loanAmount > widget.nAmountMaxLimit) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('請輸入有效的貸款金額')),
                            );
                          } else {
                            // 建立訂單api
                            _insOrderWithdraw();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OrderPage(),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
