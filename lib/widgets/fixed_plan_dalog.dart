import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/widgets/button_style01.dart';

// 支票借款
class FixedPlanDialog extends StatefulWidget {
  final String planId; // 方案名稱
  final String planName; // 方案名稱
  final String nAmount; // 額度
  final String nPercent; // 借款利率(%)
  final String nActiveFee; // 開辦費
  final String nFee; // 手續費
  final String nAccMoney; // 到帳金額
  final String nRepayDay; // 還款天數
  const FixedPlanDialog({
    super.key,
    required this.planId,
    required this.planName, // 使用 this. 來將參數與類別變數關聯
    required this.nAmount,
    required this.nPercent,
    required this.nActiveFee,
    required this.nFee,
    required this.nAccMoney,
    required this.nRepayDay,
  });

  @override
  State<FixedPlanDialog> createState() => _FixedPlanDialogState();
}

class _FixedPlanDialogState extends State<FixedPlanDialog> {
  bool _isSubmitting = false;
  int? nActiveFeeAmount; // 定義為類的成員變數
  String? nActiveFeeAmountString; // 定義為類的成員變數
  int? nFeeAmount; // 定義為類的成員變數
  String? nFeeAmountString; // 定義為類的成員變數

  @override
  void initState() {
    super.initState();

    // 將 widget.nActiveFee 和 widget.nAmount 轉換為 double
    double amount = double.tryParse(widget.nAmount) ?? 0; // 若轉換失敗則使用 0.0
    double activeFee = double.tryParse(widget.nActiveFee) ?? 0; // 若轉換失敗則使用 0.0
    double fee = double.tryParse(widget.nActiveFee) ?? 0; // 若轉換失敗則使用 0.0

    int nActiveFeeAmount =
        (activeFee * amount * 0.01).round(); // 開辦費 = 額度 * 開辦費比例

    nActiveFeeAmountString = nActiveFeeAmount.toString(); // 將計算結果轉換為字串

    int nFeeAmount = ((fee * amount * 0.01).round()); // 開辦費 = 額度 * 開辦費比例
    nFeeAmountString = nFeeAmount.toString(); // 將計算結果轉換為字串
  }

  Future<void> _submitApplication() async {
    if (_isSubmitting) return;
    final amount = int.tryParse(widget.nAmount);
    if (amount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('方案金額無效，無法建立示範申請')));
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    try {
      await context.read<DemoLoanReviewProvider>().createLoanOrder(
        planId: widget.planId,
        amount: amount,
      );

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('示範申請已建立；不代表實際核准或撥款。')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('無法建立示範申請：$error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width; // 獲取螢幕寬度
    double dialogSize = screenWidth * 0.7; // 設定 Dialog 的大小為螢幕寬度的 70%

    return Dialog(
      // 對話框背景設為透明，便於點擊外層關閉
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        // 點擊空白處關閉對話框
        onTap: () => Navigator.pop(context),
        child: Container(
          color: Colors.black.withValues(alpha: 0.5), // 添加一個半透明的黑色背景
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: SizedBox(
              width: dialogSize, // 設定寬度
              // height: dialogSize, // 設定高度，確保與寬度相等
              child: Card(
                clipBehavior: Clip.antiAlias, // 控制剪裁行為
                margin: EdgeInsets.zero, // 讓卡片填滿整個 Dialog
                elevation: 4, // 設定卡片的陰影深度
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // 僅佔用子小部件的最小空間
                    children: [
                      Align(
                        alignment: Alignment.center, // 將文本對齊到左邊
                        child: Text(
                          widget.planName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.02), // 增加標題與其他內容之間的空間
                      Container(
                        height: 1, // 線的高度
                        color: Colors.grey[400], // 線的顏色
                      ),
                      SizedBox(height: screenWidth * 0.02), // 增加標題與其他內容之間的空間
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("貸款額度: ${widget.nAmount}元"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("借款利率: ${widget.nPercent}%"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("開辦費: $nActiveFeeAmountString元"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("手續費: $nFeeAmountString元"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("到帳金額: ${widget.nAccMoney}元"),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("貸款期限: ${widget.nRepayDay}天"),
                      ),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("復借客戶可至官方 LINE 詢問"),
                      ),
                      SizedBox(height: screenWidth * 0.02), // 增加標題與其他內容之間的空間
                      const Align(
                        alignment: Alignment.centerLeft, // 將文本對齊到左邊
                        child: Text(
                          "僅慎申請 信用至上",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.05), // 增加標題與其他內容之間的空間
                      Container(
                        height: 1, // 線的高度
                        color: Colors.grey[400], // 線的顏色
                      ),
                      SizedBox(height: screenWidth * 0.05), // 增加標題與其他內容之間的空間
                      const Text(
                        '本機示範流程，不會送出真實申請或進行撥款。',
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: screenWidth * 0.03),
                      ButtonStyle01(
                        title: _isSubmitting ? '處理中...' : '提交',
                        onPressed: _submitApplication,
                      ), // 顯示諮詢按鈕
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
