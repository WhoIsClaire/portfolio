import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart'; // 用於獲取本地文件路徑
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/authorization_api.dart';
import 'package:test7/routes/order_page.dart';
import 'package:test7/services/do_contract_sign_service.dart';
import 'package:test7/services/get_contract_tmp_service.dart';
import 'package:test7/services/upt_order_deposit_settle_service.dart';
import 'package:test7/widgets/upload_image_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:test7/widgets/upload_settle_image_widget.dart';

/// 結清訂單詳情對話框
/// 此對話框供使用者選擇並上傳一張繳款憑證到後端伺服器。
class PaidSettleDialog extends StatefulWidget {
  final String withdrawOrder;
  final String merchantBank;
  final String orderLimitTime;
  final String remainRepayMoney; // 訂單金額
  const PaidSettleDialog({
    super.key,
    required this.withdrawOrder, // 訂單編號
    required this.merchantBank,
    required this.remainRepayMoney, // 訂單金額
    required this.orderLimitTime, // 訂單到期時間
  });
  @override
  State<PaidSettleDialog> createState() => _PaidSettleDialogState();
}

class _PaidSettleDialogState extends State<PaidSettleDialog> {
  // 驗證相關資訊（Token 與 Account）
  String? _token;
  String? _account;
  // 存放使用者選擇的繳款憑證 (僅上傳一張圖片)
  File? image;
  bool _isUploading = false; // 上傳狀態
  double _uploadProgress = 0.0; // 上傳進度
  @override
  void initState() {
    super.initState();
    // 畫面建構完成後從 Provider 取得驗證資訊
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _token = authProvider.token;
      _account = authProvider.account;
      print('Token: $_token');
      print('Account: $_account');
      if (_token != null && _account != null) {
        // 如果需要，可建立授權服務物件；目前僅印出資訊
        var authService = AuthorizationService(
          account: _account!,
          token: _token!,
        );
      } else {
        print("未取得授權，請重新登入");
      }
    });
  }

  /// 從相冊或相機中挑選圖片，作為繳款憑證
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // 使用 showDialog 顯示來源選擇對話框
    final XFile? pickedXFile = await showDialog<XFile?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('選擇圖片來源', textAlign: TextAlign.center),
          actions: [
            TextButton(
              onPressed: () async {
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                Navigator.of(context).pop(image);
              },
              child: const Text('從相簿選擇'),
            ),
            TextButton(
              onPressed: () async {
                final XFile? image = await picker.pickImage(
                  source: ImageSource.camera,
                );
                Navigator.of(context).pop(image);
              },
              child: const Text('拍照'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null);
              },
              child: const Text('取消'),
            ),
          ],
        );
      },
    );
    if (pickedXFile != null) {
      // 轉換 XFile 為 File
      File pickedFile = File(pickedXFile.path);
      setState(() {
        image = pickedFile;
      });
      await _uploadImage(image!);
    }
  }

  Future<void> _uploadImage(File imageFile) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });
    // 模擬上傳過程（可替換為實際上傳邏輯）
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      setState(() {
        _uploadProgress = i / 100;
      });
    }
    setState(() {
      _isUploading = false;
    });
  }

  /// 上傳繳款憑證
  Future<void> uptOrderDepositSettle() async {
    if (_token == null || image == null) return;
    try {
      final uptOrderDepositSettleService = UptOrderDepositSettleService();
      final success = await uptOrderDepositSettleService.uptOrderDepositSettle(
        _token!,
        widget.withdrawOrder,
        image!,
      );
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('上傳繳款憑證成功')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('上傳繳款憑證錯誤')));
      }
    } catch (e) {
      print('上傳繳款憑證 failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 取得螢幕寬度，進行自適應設計
    double screenWidth = MediaQuery.of(context).size.width;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.pop(context), // 點擊空白處關閉對話框
        child: Container(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {}, // 防止點擊對話框內容時關閉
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
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        "結清",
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
                      child: Text(
                        "繳款金額：${widget.remainRepayMoney}元",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "訂單到期日期：${widget.orderLimitTime} 23:30",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "還款轉帳帳號：${widget.merchantBank}",
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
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
                        SizedBox(height: screenWidth * 0.02),
                        ElevatedButton.icon(
                          icon: Icon(
                            Icons.headset_mic_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            // 實作詢問客服的相關邏輯，例如呼叫客服對話視窗等
                            // 你可以在這裡加入跳轉到客服頁面的程式碼
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            minimumSize: Size(
                              screenWidth * 0.1,
                              screenWidth * 0.08,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.03,
                              vertical: screenWidth * 0.01,
                            ),
                            textStyle: TextStyle(fontSize: screenWidth * 0.03),
                          ),
                          label: Text(
                            '詢問客服',
                            style: TextStyle(color: Colors.white),
                          ),
                          // child: const Text(
                          //   '詢問客服',
                          //   style: TextStyle(color: Colors.white),
                          // ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    // 上傳憑證區塊 (使用自適應螢幕尺寸的 UploadSettleWidget)
                    UploadSettleImageWidget(
                      image: image,
                      isUploading: _isUploading,
                      uploadProgress: _uploadProgress,
                      onPickImage: _pickImage,
                    ),
                    const SizedBox(height: 12),
                    // 底部確認上傳按鈕
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed:
                              image != null
                                  ? () async {
                                    await uptOrderDepositSettle();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const OrderPage(),
                                      ),
                                    );
                                  }
                                  : null, // 如果 image 為 null，則禁用按鈕
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                image != null
                                    ? Colors.blue
                                    : Colors.grey, // 根據是否有圖片改變顏色
                            minimumSize: Size(
                              screenWidth * 0.3,
                              screenWidth * 0.08,
                            ),
                          ),
                          child: const Text(
                            '確認上傳',
                            style: TextStyle(color: Colors.white),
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
    );
  }
}
