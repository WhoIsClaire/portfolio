import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';

import '../providers/demo_loan_review_provider.dart';

class SignatureDialog extends StatefulWidget {
  final String withdrawOrder;

  const SignatureDialog(this.withdrawOrder, {super.key});

  @override
  State<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<SignatureDialog> {
  late final SignatureController _controller;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitDemoSignature() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_controller.isEmpty) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = '請先在簽名區留下筆跡。';
        });
        return;
      }

      await context.read<DemoLoanReviewProvider>().submitContractSignature(
        withdrawOrder: widget.withdrawOrder,
      );
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('本機示範狀態已更新；沒有建立真實合約或保存簽名。')));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = '無法更新本機示範狀態：$error';
      });
    }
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
                  '本機示範簽署',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '這只是本機示範互動，不提供真實合約，也不具法律效力。'
                '簽名筆跡不會保存或上傳；確認後只更新本機示範狀態。',
              ),
              const SizedBox(height: 16),
              Text(
                '請在下方留下示範筆跡',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              const SizedBox(height: 8),
              Signature(
                controller: _controller,
                height: 180,
                width: double.infinity,
                backgroundColor: Colors.grey.shade200,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed:
                        _isSubmitting
                            ? null
                            : () {
                              _controller.clear();
                              setState(() {
                                _errorMessage = null;
                              });
                            },
                    child: const Text('清除'),
                  ),
                  TextButton(
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitDemoSignature,
                    child:
                        _isSubmitting
                            ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Text('提交示範'),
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
