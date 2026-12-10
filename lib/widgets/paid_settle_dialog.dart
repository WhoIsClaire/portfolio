import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/demo_repository.dart';

class PaidSettleDialog extends StatefulWidget {
  final String withdrawOrder;
  final String merchantBank;
  final String orderLimitTime;
  final String remainRepayMoney;

  const PaidSettleDialog({
    super.key,
    required this.withdrawOrder,
    required this.merchantBank,
    required this.remainRepayMoney,
    required this.orderLimitTime,
  });

  @override
  State<PaidSettleDialog> createState() => _PaidSettleDialogState();
}

class _PaidSettleDialogState extends State<PaidSettleDialog> {
  static const _demoReceiptPath = 'demo://receipt';

  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _submitDemoReceipt() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await context.read<DemoRepository>().submitRepaymentReceipt(
        withdrawOrder: widget.withdrawOrder,
        receiptPath: _demoReceiptPath,
      );
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('示範提交已記錄為待確認；這不代表已付款或完成還款。')),
      );
      Navigator.of(context).pop(true);
    } on ArgumentError catch (error) {
      _showSubmissionError(error);
    } on StateError catch (error) {
      _showSubmissionError(error);
    }
  }

  void _showSubmissionError(Object error) {
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _errorMessage = '無法更新本機示範狀態：$error';
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: screenHeight * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.center,
                child: Text(
                  '本機示範還款',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: screenWidth * 0.02),
              Divider(color: Colors.grey[400]),
              SizedBox(height: screenWidth * 0.02),
              Text(
                '示範金額：${widget.remainRepayMoney} 元',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              SizedBox(height: screenWidth * 0.02),
              Text(
                '示範到期日期：${widget.orderLimitTime} 23:30',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              SizedBox(height: screenWidth * 0.02),
              Text(
                '示範收款帳號：${widget.merchantBank}',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              SizedBox(height: screenWidth * 0.03),
              const Text(
                '這只是本機示範，不會付款或上傳憑證。'
                '確認後只會記錄為待確認，不代表實際付款或完成還款。',
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: screenWidth * 0.02),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: screenWidth * 0.04),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: screenWidth * 0.02,
                runSpacing: screenWidth * 0.02,
                children: [
                  TextButton(
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitDemoReceipt,
                    child:
                        _isSubmitting
                            ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Text('確認示範提交'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
