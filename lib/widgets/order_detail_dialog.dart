import 'package:flutter/material.dart';

class OrderDetailDialog extends StatefulWidget {
  final String realName;
  final String withdrawOrder;
  final String merchantBank;
  final String orderLimitTime;
  final dynamic orderDelay;

  const OrderDetailDialog({
    super.key,
    required this.realName,
    required this.withdrawOrder,
    required this.merchantBank,
    required this.orderLimitTime,
    required this.orderDelay,
  });

  @override
  State<OrderDetailDialog> createState() => _OrderDetailDialogState();
}

class _OrderDetailDialogState extends State<OrderDetailDialog> {
  late final List<Widget> delayNoteWidgets;

  @override
  void initState() {
    super.initState();
    delayNoteWidgets = _buildDelayNotes();
  }

  List<Widget> _buildDelayNotes() {
    final notes = <Widget>[];
    final details = widget.orderDelay;
    if (details is Map) {
      for (final value in details.values) {
        if (value is! Map ||
            value['nDelayStatus'].toString() != '1' ||
            value['sOldLimitTime'] == null ||
            value['sOrderLimitTime'] == null) {
          continue;
        }

        final oldLimitTime = DateTime.tryParse(
          value['sOldLimitTime'].toString(),
        );
        final newLimitTime = DateTime.tryParse(
          value['sOrderLimitTime'].toString(),
        );
        if (oldLimitTime == null || newLimitTime == null) continue;

        final oldDate =
            oldLimitTime
                .subtract(const Duration(days: 1))
                .toIso8601String()
                .split('T')
                .first;
        final newDate =
            newLimitTime
                .subtract(const Duration(days: 1))
                .toIso8601String()
                .split('T')
                .first;
        notes.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('$oldDate 申請展延至 $newDate'),
          ),
        );
      }
    }

    if (notes.isEmpty) return [const Text('無展延備註資料')];
    return notes;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.pop(context), // 點擊空白處關閉對話框
        child: Container(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {}, // 防止點擊對話框內容時關閉
            child: ConstrainedBox(
              // 使用 ConstrainedBox 設定最小高度
              constraints: BoxConstraints(
                minHeight: screenHeight * 0.85, // 設定最小高度
              ),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "訂單詳情",
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: screenWidth * 0.02),
                        const Text(
                          '本機示範訂單資料，不代表真實借款或已簽署合約。',
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: screenWidth * 0.02),
                        Divider(),
                        SizedBox(height: screenWidth * 0.02),
                        _buildInfoText(
                          "示範訂單編號：${widget.withdrawOrder}",
                          screenWidth,
                        ),
                        _buildInfoText("貸款人：${widget.realName}", screenWidth),
                        _buildInfoText(
                          "到期日期：${widget.orderLimitTime} 23:30",
                          screenWidth,
                        ),
                        _buildInfoText(
                          "收款帳號：${widget.merchantBank}",
                          screenWidth,
                        ),
                        _buildInfoText("展延備註：", screenWidth),
                        SizedBox(height: screenWidth * 0.02),
                        ...delayNoteWidgets.map(
                          (w) => Padding(
                            padding: EdgeInsets.only(
                              bottom: screenWidth * 0.01,
                            ),
                            child: w,
                          ),
                        ),
                        SizedBox(height: screenWidth * 0.02),
                        _buildInfoText("合約文件（示範資料）：", screenWidth),
                        SizedBox(height: screenWidth * 0.02),
                        Container(
                          // 使用 Flexible 來自動調整 PDF 的高度
                          constraints: BoxConstraints(
                            minHeight: screenHeight * 0.15,
                            maxHeight: screenHeight * 0.2,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                '此示範訂單未提供合約 PDF；不代表已簽約。',
                                textAlign: TextAlign.center,
                              ),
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
        ),
      ),
    );
  }

  Widget _buildInfoText(String text, double screenWidth) {
    return Padding(
      padding: EdgeInsets.only(bottom: screenWidth * 0.02),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: TextStyle(fontSize: screenWidth * 0.04)),
      ),
    );
  }
}
