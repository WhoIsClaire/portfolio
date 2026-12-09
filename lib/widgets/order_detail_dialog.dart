import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/services/get_contract_tmp_service.dart';
import 'package:test7/services/get_finish_contract_tmp_service.dart';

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
  late SignatureController controller;
  String? _token;
  String? _account;
  String? _pdfPath;
  late List<Widget> delayNoteWidgets;
  final bool _showNoPdfMessage = false; // 新增狀態變數
  bool _showPdfLoadErrorMessage = false; // 新增狀態變數
  @override
  void initState() {
    super.initState();
    delayNoteWidgets = [];
    controller = SignatureController(penStrokeWidth: 5, penColor: Colors.black);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      if (_token != null && _account != null) {
        _getContractSign();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Token or Account is null, cannot proceed."),
          ),
        );
      }
      if (widget.orderDelay?.isNotEmpty ?? false) {
        widget.orderDelay.forEach((key, value) {
          if (value is Map<String, dynamic> &&
              value.containsKey("sOldLimitTime") &&
              value.containsKey("sOrderLimitTime")) {
            if (value["nDelayStatus"].toString() == "1") {
              String oldDateStr =   value["sOldLimitTime"].toString().split(" ")[0];  // 轉成 DateTime
              DateTime oldDateTime = DateTime.parse(oldDateStr);              // 減一天
              DateTime oldPreviousDay = oldDateTime.subtract(const Duration(days: 1),);
              String oldDate = oldPreviousDay.toIso8601String().split("T")[0];              // 轉回字串

              String newDateStr =value["sOrderLimitTime"].toString().split(" ")[0];
              DateTime newDateTime = DateTime.parse(newDateStr);              // 減一天
              DateTime newPreviousDay = newDateTime.subtract(const Duration(days: 1),);
              String newDate = newPreviousDay.toIso8601String().split("T")[0];              // 轉回字串

              delayNoteWidgets.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text("$oldDate 申請展延至 $newDate"),
                ),
              );
            }
          }
        });
      } else {
        delayNoteWidgets.add(const Text("無展延備註資料"));
      }
    });
  }

  Future<void> _getContractSign() async {
    try {
      final getContractSignService = GetContractSignService();
      final pdfUrl = await getContractSignService.getContractSign(
        _token!,
        widget.withdrawOrder,
      );
      if (pdfUrl != null) {
        _pdfPath = await _downloadPdf(pdfUrl);
        if (mounted) setState(() {});
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取已簽PDF錯誤')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('獲取已簽PDF失敗: $e')));
      }
    }
  }

  Future<String> _downloadPdf(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/contract.pdf';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      return filePath;
    } else {
      if (mounted) {
        setState(() {
          _showPdfLoadErrorMessage = true; // 顯示無 PDF 消息
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取已簽PDF錯誤')));
      }
      throw Exception('Failed to download PDF');
    }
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
                      Divider(),
                      SizedBox(height: screenWidth * 0.02),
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
                          padding: EdgeInsets.only(bottom: screenWidth * 0.01),
                          child: w,
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      _buildInfoText("已回簽的合約：", screenWidth),
                      SizedBox(height: screenWidth * 0.02),
                      Container(
                        // 使用 Flexible 來自動調整 PDF 的高度
                        constraints: BoxConstraints(
                          minHeight: screenHeight * 0.4,
                          maxHeight: screenHeight * 0.5, // 設定最大高度
                        ),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child:
                            _pdfPath == null
                                ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                                : PDFView(
                                  filePath: _pdfPath,
                                  onError: (error) {
                                    setState(() {
                                      _showPdfLoadErrorMessage = true; // 顯示錯誤消息
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('PDF 加載失敗: $error'),
                                      ),
                                    );
                                  },
                                ),
                      ),
                      if (_showNoPdfMessage) // 根據狀態顯示無 PDF 消息
                        Padding(
                          padding: EdgeInsets.only(top: screenWidth * 0.02),
                          child: Center(
                            child: Text(
                              "無 PDF 檔案可顯示",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: screenWidth * 0.04,
                              ),
                            ),
                          ),
                        ),
                      if (_showPdfLoadErrorMessage) // 根據狀態顯示錯誤消息
                        Padding(
                          padding: EdgeInsets.only(top: screenWidth * 0.02),
                          child: Center(
                            child: Text(
                              "PDF 加載失敗，請稍後再試。",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: screenWidth * 0.04,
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
