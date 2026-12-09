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
import 'package:test7/services/ins_order_deposit_delay_service.dart';
import 'package:test7/services/upt_order_deposit_settle_service.dart';
import 'package:test7/widgets/upload_image_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:test7/widgets/upload_settle_image_widget.dart';

/// 展延訂單詳情對話框
/// 此對話框供使用者選擇並上傳一張展延繳款憑證到後端伺服器。
class ExtendPaymentDetailDialog extends StatelessWidget {
  final String withdrawOrder;
  final String orderLimitTime;
  final String remainRepayMoney; // 訂單金額
  // final String delayDay;
  final dynamic orderDelay;
  // final String image; // 合約圖片的網路 URL

  const ExtendPaymentDetailDialog({
    super.key,
    required this.withdrawOrder, // 訂單編號
    required this.remainRepayMoney, // 訂單金額
    // required this.delayDay,
    required this.orderLimitTime, // 訂單到期時間
    required this.orderDelay,
    // required this.image,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    // 定義一個 List 用以儲存所有展延備註資料的 Widget
    List<Widget> delayNoteWidgets = [];
    // var validOrderDelay = orderDelay ?? {};
    // 先判斷 orderDelay 是否為 null，再進行遍歷
    // if (validOrderDelay != null) {
    if (orderDelay?.isNotEmpty ?? false) {
      // 將 orderDelay (假設為 Map) 內的每個 entry 遍歷處理
      orderDelay.forEach((key, value) {
        // 確認 value 為 Map 且包含 sOldLimitTime 與 sOrderLimitTime
        if (value is Map<String, dynamic> && value.containsKey("sDelayImg")) {
          // 根據需求，若 nDelayStatus 為 1 則顯示該筆延展備註
          if (value["nDelayStatus"].toString() == "0") {
            String image = value["sDelayImg"].toString();
            delayNoteWidgets.add(
              Container(
                height: screenWidth * 0.6, // 根據螢幕寬度設定圖片高度
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                // 判斷 image (網路 URL) 是否有內容
                child:
                    image.isNotEmpty
                        ? Image.network(
                          image,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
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
            );
          }
        }
      });
    } else {
      delayNoteWidgets.add(
        const Text("無展延備註圖片", style: TextStyle(fontSize: 16)),
      );
    }

    // 若無任何符合條件的展延備註資料或 orderDelay 為 null，則顯示提示文字
    if (delayNoteWidgets.isEmpty) {
      delayNoteWidgets.add(
        const Text("無展延備註圖片", style: TextStyle(fontSize: 16)),
      );
    }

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
              // // clipBehavior: Clip.antiAlias,
              // // margin: EdgeInsets.zero,
              // elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 對話框標題
                    const Text(
                      "展延繳款憑證",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.02),
                    Container(height: 1, color: Colors.grey[400]),
                    SizedBox(height: screenWidth * 0.02),

                    // Align(
                    //   alignment: Alignment.centerLeft,
                    //   child: Text(
                    //     '展延天數：$delayDay',
                    //     style: TextStyle(fontSize: screenWidth * 0.04),
                    //   ),
                    // ),
                    // SizedBox(height: screenWidth * 0.02),
                    // Align(
                    //   alignment: Alignment.centerLeft,
                    //   child: Text(
                    //     '展延金額：NTD $remainRepayMoney',
                    //     style: TextStyle(fontSize: screenWidth * 0.04),
                    //   ),
                    // ),
                    // SizedBox(height: screenWidth * 0.02),

                    // // 上傳憑證區塊 (使用自適應螢幕尺寸的
                    // UploadSettleImageWidget(
                    //   image: image,
                    //   isUploading: _isUploading,
                    //   uploadProgress: _uploadProgress,
                    //   onPickImage: _pickImage,
                    // ),
                    // SizedBox(height: screenWidth * 0.02),
                    // 底部確認上傳按鈕
                    // Container(
                    //   height: screenWidth * 0.6, // 根據螢幕寬度設定圖片高度
                    //   width: double.infinity,
                    //   decoration: BoxDecoration(
                    //     border: Border.all(color: Colors.grey),
                    //     borderRadius: BorderRadius.circular(8),
                    //   ),
                    //   // 判斷 image (網路 URL) 是否有內容
                    //   child:
                    //       image.isNotEmpty
                    //           ? Image.network(
                    //             image,
                    //             fit: BoxFit.contain,
                    //             loadingBuilder: (
                    //               context,
                    //               child,
                    //               loadingProgress,
                    //             ) {
                    //               if (loadingProgress == null) return child;
                    //               return Center(
                    //                 child: CircularProgressIndicator(
                    //                   value:
                    //                       loadingProgress.expectedTotalBytes !=
                    //                               null
                    //                           ? loadingProgress
                    //                                   .cumulativeBytesLoaded /
                    //                               loadingProgress
                    //                                   .expectedTotalBytes!
                    //                           : null,
                    //                 ),
                    //               );
                    //             },
                    //             errorBuilder: (context, error, stackTrace) {
                    //               return const Center(child: Text('圖片載入失敗'));
                    //             },
                    //           )
                    //           : const Center(child: Text('無可用圖片')),
                    // ),
                    SizedBox(height: screenWidth * 0.02),
                    // 將所有展延備註資料的 Widget 列出
                    ...delayNoteWidgets,
                    SizedBox(height: screenWidth * 0.02),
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
