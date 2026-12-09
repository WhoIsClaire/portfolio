import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:test7/constants/error_codes.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/services/cal_order_delay_service.dart';
import 'package:test7/widgets/extend_payment_dialog.dart';

/// ExtendDialog 為展延對話框頁面，用於展示展延方案與繳款相關資訊。
/// 此對話框會根據 API 資料顯示展延選項、展延費用、展延後還款期限等資訊，
/// 並可點擊繳款按鈕彈出 ExtendPaymentDialog 進行後續作業。
class ExtendDialog extends StatefulWidget {
  final String withdrawOrder; // 訂單編號
  final String merchantBank;
  final String orderLimitTime; // 原訂單到期時間
  final String remainRepayMoney; // 原訂單金額 (也作為預設展延費用)

  const ExtendDialog({
    Key? key,
    required this.withdrawOrder,
    required this.merchantBank,
    required this.orderLimitTime,
    required this.remainRepayMoney,
  }) : super(key: key);
  @override
  State<ExtendDialog> createState() => _ExtendDialogState();
}

class _ExtendDialogState extends State<ExtendDialog> {
  int _selectedOption = 7; // 預設選擇「展延一週期」 (7天)
  // 儲存從 Provider 取得的驗證資訊：Token 與 Account
  String? _token;
  String? _account;
  // 儲存 API 回傳的展延方案資料
  // 假設 API 回傳資料格式為 Map，其中 key "7" 與 "1" 分別對應一個子 Map，
  // 子 Map 包含 nOptionText（選項文字）、nDelayMoney（展延費用）與 sOrderLimitTime（展延後還款日期）
  Map<String, dynamic>? _calOrderDelayData;
  @override
  void initState() {
    super.initState();
    // 畫面初始化後，透過 Provider 取得驗證資訊，再呼叫 API 取得展延方案資料
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      print('Token: $_token');
      print('Account: $_account');
      if (_token != null && _account != null) {
        // 可根據需要建立授權服務物件，此處僅用來打印資訊
        AuthorizationService(account: _account!, token: _token!);
        // 呼叫 API 取得展延方案資料
        _calOrderDelay();
      } else {
        print("Token 或 Account 為 null，無法進行後續作業。");
      }
    });
  }

  /// 使用 CalOrderDelayService 取得展延方案 API 資料。
  Future<void> _calOrderDelay() async {
    try {
      final calOrderDelayService = CalOrderDelayService();
      // 利用 token 與訂單編號呼叫 API
      final calOrderDelayData = await calOrderDelayService.calOrderDelay(
        _token!,
        widget.withdrawOrder,
      );
      if (calOrderDelayData != null) {
        // 假設 API 回傳格式範例：
        // {
        //   "7": { "nOptionText": "展延一週期", "nDelayMoney": "200", "sOrderLimitTime": "2024/12/31" },
        //   "1": { "nOptionText": "展延一天",  "nDelayMoney": "50",  "sOrderLimitTime": "2024/12/30" }
        // }
        setState(() {
          _calOrderDelayData = Map<String, dynamic>.from(calOrderDelayData);
          print("_calOrderDelayData = $_calOrderDelayData");
        });
      } else {
        // 若資料取得失敗，使用 SnackBar 提示用戶
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取展延方案錯誤')));
      }
    } catch (e) {
      String errorMsg = '獲取展延方案失敗';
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
      print('獲取展延方案失敗: $errorMsg');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 取得螢幕寬度，便於作自適應佈局
    double screenWidth = MediaQuery.of(context).size.width;
    // 根據 API 回傳資料以及當前選擇的展延天數決定展延費用與展延後還款日期
    // 若 API 尚未回傳資料，則使用 widget 傳入的預設值
    String? delayFeeText; // 預設展延費用為傳入的訂單金額
    String? delayOrderLimitTimeText; // 預設展延後還款日期為原訂單到期日時間

    if (_calOrderDelayData != null &&
        _calOrderDelayData!.containsKey(_selectedOption.toString())) {
      final optionData = _calOrderDelayData![_selectedOption.toString()];
      delayFeeText = optionData['nDelayMoney'].toString();
      // delayOrderLimitTimeText = optionData['sOrderLimitTime'].toString();

      String optionDateStr =
          optionData["sOrderLimitTime"].toString().split(" ")[0]; // 轉成 DateTime
      DateTime optionDate = DateTime.parse(optionDateStr);
      DateTime optionPreviousDay = optionDate.subtract(
        const Duration(days: 1),
      ); // 減一天
      delayOrderLimitTimeText = DateFormat(
        'yyyy-MM-dd',
      ).format(optionPreviousDay);
    }
    return Dialog(
      backgroundColor: Colors.transparent, // 對話框背景設為透明
      // 外層 GestureDetector：點擊空白區域關閉對話框
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          color: Colors.transparent,
          // 內層 GestureDetector：避免點擊對話框內容時也關閉對話框
          child: GestureDetector(
            onTap: () {},
            child: Card(
              clipBehavior: Clip.antiAlias,
              margin: EdgeInsets.zero,
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 對話框標題
                    const Text(
                      '展延',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 分隔線
                    Container(height: 1, color: Colors.grey[400]),
                    SizedBox(height: screenWidth * 0.02),
                    // 展延選項：展延一週期 (7天)
                    RadioListTile<int>(
                      value: 7,
                      groupValue: _selectedOption,
                      title: Text(
                        _calOrderDelayData != null &&
                                _calOrderDelayData!.containsKey('7')
                            ? _calOrderDelayData!['7']['nOptionText'] ?? '展延一週期'
                            : '展延一週期',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _selectedOption = value!;
                        });
                      },
                    ),
                    // 展延選項：展延一天 (1天)
                    RadioListTile<int>(
                      value: 1,
                      groupValue: _selectedOption,
                      title: Text(
                        _calOrderDelayData != null &&
                                _calOrderDelayData!.containsKey('1')
                            ? _calOrderDelayData!['1']['nOptionText'] ?? '展延一天'
                            : '展延一天',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _selectedOption = value!;
                        });
                      },
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示展延後還款期限 (固定時間 23:30)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '展延後還款期限：$delayOrderLimitTimeText 23:30',
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示展延費用
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "展延費用：$delayFeeText 元",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示展延費用繳款期限 (採用 widget 傳入的 orderLimitTime，加上固定時間)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "展延費用繳款期限：$delayOrderLimitTimeText 23:30",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示繳款轉帳帳號資訊 (示意用)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "繳款轉帳帳號：${widget.merchantBank}",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示其他還款方式，例如客服按鈕
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "其他還款方式：",
                            style: TextStyle(fontSize: screenWidth * 0.04),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        ElevatedButton.icon(
                          icon: const Icon(
                            Icons.headset_mic_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            // 點擊此按鈕可進行客服相關處理
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            minimumSize: Size(
                              screenWidth * 0.1,
                              screenWidth * 0.07,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.03,
                              vertical: screenWidth * 0.01,
                            ),
                            textStyle: TextStyle(fontSize: screenWidth * 0.03),
                          ),
                          label: const Text(
                            '詢問客服',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 繳款按鈕：點擊後彈出 ExtendPaymentDialog 進行繳款作業
                    SizedBox(
                      width: screenWidth * 0.6,
                      child: ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return ExtendPaymentDialog(
                                withdrawOrder: widget.withdrawOrder,
                                merchantBank: widget.merchantBank,
                                delayFeeText: delayFeeText,
                                delayDay: _selectedOption.toString(),
                              );
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: const Text(
                          '繳款',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
