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

class PaidSettleDetailDialog extends StatelessWidget {
  final String image; // URL of the image
  const PaidSettleDetailDialog({super.key, required this.image});
  @override
  Widget build(BuildContext context) {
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "結清",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    Container(height: 1, color: Colors.grey[400]),
                    SizedBox(height: screenWidth * 0.02),
                    // 顯示從網絡獲取的圖片
                    Container(
                      height: screenWidth * 0.6,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          image.isNotEmpty
                              ? Image.network(
                                image,
                                fit: BoxFit.contain,
                                loadingBuilder: (
                                  context,
                                  child,
                                  loadingProgress,
                                ) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(child: Text('圖片載入失敗'));
                                },
                              )
                              : const Center(child: Text('無可用圖片')),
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
