import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:test7/widgets/extend_dialog.dart';
import 'package:test7/widgets/extend_payment_detail_dialog.dart';
import 'package:test7/widgets/extend_payment_dialog.dart';
import 'package:test7/widgets/order_detail_dialog.dart';
import 'package:test7/widgets/paid_settle_detail_dialog.dart';
import 'package:test7/widgets/paid_settle_dialog.dart';
import 'package:test7/widgets/signature_dialog.dart';

class OrderOngoingCard extends StatelessWidget {
  final Map<String, dynamic> order; // 單一訂單的資料
  final double screenWidth; // 單一訂單的資料
  final bool isDemoReadOnly;
  final Future<void> Function()? onDemoRepaymentSubmitted;

  const OrderOngoingCard({
    super.key,
    required this.order,
    required this.screenWidth,
    this.isDemoReadOnly = false,
    this.onDemoRepaymentSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    // 利用 MediaQuery 取得螢幕寬度
    // double screenWidth = MediaQuery.of(context).size.width;
    // 將訂單中 sOrderLimitTime 字串轉換為 DateTime，
    // 並只取年月日部分
    DateTime orderLimitTime = DateTime.parse(order['sOrderLimitTime']);
    DateTime orderLimitDate = DateTime(
      orderLimitTime.year,
      orderLimitTime.month,
      orderLimitTime.day,
    );
    // 減一天
    DateTime realOrderLimitDate = orderLimitDate.subtract(
      const Duration(days: 1),
    );

    String formatOrderLimit = DateFormat(
      'yyyy-MM-dd',
    ).format(realOrderLimitDate);

    // 取得目前日期（僅比較年月日，不包含時間）
    DateTime nowDate = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final canSubmitDemoReceipt =
        order['nChkStatus'] != '2' &&
        order['nChkStatus'] != '11' &&
        !_hasPendingExtension(order['aDetail']);

    // 計算逾期天數，如果已逾期則差值大於0
    int overdueDays = nowDate.difference(realOrderLimitDate).inDays;

    // aDetail: {
    //                   1: {nId: 1, nDelayStatus: 1, nDelayMoney: 1050, nDelayCount: 0, sOldLimitTime: 2025-04-21 12: 00: 00, sOrderLimitTime: 2025-04-22 12: 00: 00
    //                   },
    //                   2: {nId: 2, nDelayStatus: 9, nDelayMoney: 2450, nDelayCount: 1, sOldLimitTime: 2025-04-2212: 00: 00, sOrderLimitTime: 2025-04-29 12: 00: 00
    //                   },
    //                   4: {nId: 4, nDelayStatus: 1, nDelayMoney: 750, nDelayCount: 1, sOldLimitTime: 2025-04-29 12: 00: 00, sOrderLimitTime: 2025-04-30 12: 00: 00
    //                   },
    //                   5: {nId: 5, nDelayStatus: 0, nDelayMoney: 750, nDelayCount: 1, sOldLimitTime: 2025-04-30 12: 00: 00, sOrderLimitTime: 2025-05-01 12: 00: 00
    //                   }
    //             },

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/03_APP_訂單/進行訂單/way_02.png'),
          fit: BoxFit.contain,
        ),
      ),
      padding: EdgeInsets.symmetric(
        vertical: screenWidth * 0.03, // 上下間距
        horizontal: screenWidth * 0.05, // 左右間距
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // 垂直方向置中
        crossAxisAlignment: CrossAxisAlignment.start, // 水平方向靠左
        children: [
          // 第一列：訂單基本資訊與狀態
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly, // 均分 Row 中的所有空間
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 基本訂單資訊
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // 靠左對齊
                  children: [
                    Text(
                      order['sPlanName'], // 訂單方案名稱
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.01),
                    Text(
                      isDemoReadOnly
                          ? '示範金額: NTD${order['nRemainRepayMoney']}'
                          : '待償還金額: NTD${order['nRemainRepayMoney']}',
                      style: TextStyle(fontSize: screenWidth * 0.03),
                    ),
                    Text(
                      isDemoReadOnly
                          ? '示範日期: $formatOrderLimit 23:30'
                          : '到期時間: $formatOrderLimit 23:30',
                      style: TextStyle(fontSize: screenWidth * 0.03),
                    ),
                    // SizedBox(height: screenWidth * 0.03),
                  ],
                ),
              ),
              SizedBox(height: screenWidth * 0.05),
              // 狀態顯示與訂單詳情
              Expanded(
                flex: 4,
                child: Column(
                  // crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // 根據日期狀態來顯示不同顏色與文字
                        if (isDemoReadOnly) ...[
                          Icon(
                            Icons.circle,
                            size: screenWidth * 0.03,
                            color: Colors.blueGrey,
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Flexible(
                            child: Text(
                              '示範資料（非實際撥款）',
                              style: TextStyle(
                                fontSize: screenWidth * 0.03,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),
                        ] else if (realOrderLimitDate.isAfter(nowDate)) ...[
                          Icon(
                            Icons.circle,
                            size: screenWidth * 0.03,
                            color: Colors.blue,
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Text(
                            '撥款完成',
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              color: Colors.blue,
                            ),
                          ),
                        ] else if (realOrderLimitDate.isBefore(nowDate)) ...[
                          Icon(
                            Icons.circle,
                            size: screenWidth * 0.03,
                            color: Colors.red,
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Text(
                            '逾期$overdueDays天',
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              color: Colors.red,
                            ),
                          ),
                        ] else if (realOrderLimitDate == nowDate) ...[
                          Icon(
                            Icons.circle,
                            size: screenWidth * 0.03,
                            color: Colors.orange,
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Text(
                            '到期',
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            // 顯示已上傳的明細
                            return OrderDetailDialog(
                              realName: order['sRealName'],
                              withdrawOrder: order['sWithdrawOrder'],
                              merchantBank: order['sMerchantBank'],
                              orderLimitTime: formatOrderLimit,
                              orderDelay: order['aDetail'],
                            );
                          },
                        );
                      },
                      child: Text(
                        '訂單詳情',
                        style: TextStyle(
                          fontSize: screenWidth * 0.03,
                          color: Colors.grey,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenWidth * 0.01),
          if (isDemoReadOnly)
            Padding(
              padding: EdgeInsets.only(bottom: screenWidth * 0.02),
              child: Text(
                '本機示範：不會進行真實付款或展延；僅可模擬待確認狀態。',
                style: TextStyle(
                  fontSize: screenWidth * 0.03,
                  color: Colors.grey,
                ),
              ),
            ),
          // 第二列：結清與展延按鈕
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly, // 均分 Row 中的所有空間
            crossAxisAlignment: CrossAxisAlignment.center,
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 結清按鈕  11:結清待確認
              if (order['nChkStatus'] == '11') ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed:
                      isDemoReadOnly
                          ? null
                          : () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                // 顯示已上傳的明細
                                return PaidSettleDetailDialog(
                                  image: order['sImg'],
                                );
                              },
                            );
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: const Text(
                    '示範憑證待確認',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ] else ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed:
                      isDemoReadOnly
                          ? canSubmitDemoReceipt
                              ? () => _showDemoReceiptDialog(
                                context,
                                formatOrderLimit,
                              )
                              : null
                          : () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return PaidSettleDialog(
                                  withdrawOrder: order['sWithdrawOrder'],
                                  merchantBank: order['sMerchantBank'],
                                  orderLimitTime: formatOrderLimit,
                                  remainRepayMoney: order['nRemainRepayMoney'],
                                );
                              },
                            );
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: Text(
                    isDemoReadOnly
                        ? canSubmitDemoReceipt
                            ? '模擬提交憑證'
                            : '示範操作待確認'
                        : '結清',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
              SizedBox(width: screenWidth * 0.04),
              // 展延按鈕 2:展延申請中
              if (order['nChkStatus'] == '2') ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed:
                      isDemoReadOnly
                          ? null
                          : () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return ExtendPaymentDetailDialog(
                                  withdrawOrder: order['sWithdrawOrder'],
                                  orderLimitTime: formatOrderLimit,
                                  remainRepayMoney: order['nRemainRepayMoney'],
                                  // delayDay: '',
                                  orderDelay: order['aDetail'],
                                  // image: order['sImg'],
                                );
                              },
                            );
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: const Text(
                    '展延(待確認)',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ] else if (order['nChkStatus'] == '11') ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: const Text(
                    '展延',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ] else if (realOrderLimitDate.isAfter(nowDate) ||
                  realOrderLimitDate.isAtSameMomentAs(nowDate)) ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed:
                      isDemoReadOnly
                          ? null
                          : () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return ExtendDialog(
                                  //展延取金額及等待API
                                  withdrawOrder: order['sWithdrawOrder'],
                                  merchantBank: order['sMerchantBank'],
                                  orderLimitTime: order['sOrderLimitTime'],
                                  remainRepayMoney: order['nRemainRepayMoney'],
                                );
                              },
                            );
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: const Text(
                    '展延',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ] else ...[
                SizedBox(height: screenWidth * 0.02),
                ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    elevation: 1,
                    minimumSize: Size(screenWidth * 0.3, screenWidth * 0.08),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenWidth * 0.015,
                    ),
                    textStyle: TextStyle(fontSize: screenWidth * 0.03),
                  ),
                  child: const Text(
                    '展延',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
              SizedBox(height: screenWidth * 0.1),
            ],
          ),
          SizedBox(height: screenWidth * 0.01),
        ],
      ),
    );
  }

  bool _hasPendingExtension(dynamic orderDetails) {
    if (orderDetails is! Map) return false;

    return orderDetails.values.any(
      (extension) =>
          extension is Map && extension['nDelayStatus'].toString() == '0',
    );
  }

  Future<void> _showDemoReceiptDialog(
    BuildContext context,
    String orderLimitDate,
  ) async {
    final submitted = await showDialog<bool>(
      context: context,
      builder:
          (context) => PaidSettleDialog(
            withdrawOrder: order['sWithdrawOrder'],
            merchantBank: order['sMerchantBank'],
            orderLimitTime: orderLimitDate,
            remainRepayMoney: order['nRemainRepayMoney'],
          ),
    );

    if (submitted == true) {
      await onDemoRepaymentSubmitted?.call();
    }
  }
}
