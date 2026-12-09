import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart'; // 用於獲取本地文件路徑
import 'package:test7/constants/error_codes.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/routes/order_page.dart';
import 'package:test7/services/do_contract_sign_service.dart';
import 'package:test7/services/get_contract_tmp_service.dart';

class SignatureDialog extends StatefulWidget {
  final String withdrawOrder;
  const SignatureDialog(this.withdrawOrder, {super.key});
  @override
  State<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<SignatureDialog> {
  late SignatureController controller;
  String? _token;
  String? _account;
  String? _pdfPath;
  final bool _showNoPdfMessage = false; // 新增狀態變數
  bool _showPdfLoadErrorMessage = false; // 新增狀態變數

  @override
  void initState() {
    super.initState();
    controller = SignatureController(penStrokeWidth: 3, penColor: Colors.black);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      if (_token != null && _account != null) {
        _getContractTmp();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Token or Account is null, cannot proceed."),
          ),
        );
      }
    });
  }

  // 獲取合約 PDF 並下載
  Future<void> _getContractTmp() async {
    try {
      final getContractTmpService = GetContractTmpService();
      final pdfUrl = await getContractTmpService.getContractTmp(
        _token!,
        widget.withdrawOrder,
      );
      if (pdfUrl != null) {
        _pdfPath = await _downloadPdf(pdfUrl); // 下載 PDF 文件
        if (mounted) setState(() {});
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取合約PDF錯誤')));
      }
    } catch (e) {
      String errorMsg = '獲取合約PDF失敗';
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

      print('獲取合約PDF失敗: $errorMsg');
    }
  }

  // 上傳合約簽名檔
  void doContractSign(Uint8List signatureBytes) async {
    if (_token == null) return;
    try {
      final doContractSignService = DoContractSignService();
      final success = await doContractSignService.doContractSign(
        _token!,
        widget.withdrawOrder,
        signatureBytes,
      );

      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('上傳簽名檔成功')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('上傳簽名檔錯誤')));
      }
    } catch (e) {
      String errorMsg = '上傳簽名檔失敗';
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
      print('上傳簽名檔 failed: $errorMsg');
    }
  }

  // 下載 PDF 文件
  Future<String> _downloadPdf(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      // 獲取本地路徑
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/contract.pdf'; // 定義文件路徑
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes); // 將下載的數據寫入文件
      return filePath; // 返回文件路徑
    } else {
      if (mounted) {
        setState(() {
          _showPdfLoadErrorMessage = true; // 顯示無 PDF 消息
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('獲取PDF錯誤')));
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
                          "合約簽名",
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      Divider(),
                      SizedBox(height: screenWidth * 0.02),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                // 使用 Flexible 來自動調整 PDF 的高度
                                constraints: BoxConstraints(
                                  minHeight: screenHeight * 0.4,
                                  maxHeight: screenHeight * 0.5, // 設定最大高度
                                ),
                                width: double.infinity,
                                child:
                                    _pdfPath == null
                                        ? Center(
                                          child: CircularProgressIndicator(),
                                        ) // 加載指示器
                                        : PDFView(
                                          filePath: _pdfPath, // 使用獲取的 PDF 路徑
                                          onError: (error) {
                                            setState(() {
                                              _showPdfLoadErrorMessage =
                                                  true; // 顯示錯誤消息
                                            });

                                            
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'PDF 加載失敗: $error',
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                              ),
                              if (_showNoPdfMessage) // 根據狀態顯示無 PDF 消息
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: screenWidth * 0.02,
                                  ),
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
                                  padding: EdgeInsets.only(
                                    top: screenWidth * 0.02,
                                  ),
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
                              // SizedBox(height: screenWidth * 0.02),
                              _buildInfoText("請於下方簽名", screenWidth),
                              // SizedBox(height: screenWidth * 0.02),
                              Signature(
                                controller: controller,
                                height: 200,
                                width: double.infinity,
                                backgroundColor: Colors.grey[200]!,
                              ),
                              SizedBox(height: screenWidth * 0.02),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              controller.clear(); // 清除簽名
                            },
                            child: Text(
                              '清除',
                              style: TextStyle(fontSize: screenWidth * 0.04),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              Uint8List? signatureBytes =
                                  await controller.toPngBytes();
                              if (signatureBytes != null) {
                                // 上傳簽名檔
                                doContractSign(signatureBytes);
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderPage(),
                                ),
                              );
                            },
                            child: Text(
                              '提交',
                              style: TextStyle(fontSize: screenWidth * 0.04),
                            ),
                          ),
                        ],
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
