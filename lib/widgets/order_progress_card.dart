import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:test7/widgets/signature_dialog.dart';

class OrderProgressCard extends StatelessWidget {
  final Map<String, dynamic> order; // 修改為 Map 以符合單一訂單的結構
  final double screenWidth; // 單一訂單的資料
  final bool isDemoReadOnly;

  const OrderProgressCard({
    super.key,
    required this.order,
    required this.screenWidth,
    this.isDemoReadOnly = false,
  });
  @override
  Widget build(BuildContext context) {
    // 直接取得螢幕寬度，用來做自適應大小計算

    // double screenWidth = MediaQuery.of(context).size.width;
    final statusData = _getStatusData(
      order['nChkStatus'],
      isDemoReadOnly: isDemoReadOnly,
    );
    DateTime createTime = DateTime.parse(order['sCreateTime']);
    DateTime createtDate = DateTime(
      createTime.year,
      createTime.month,
      createTime.day,
    );
    String formatCreateDate = DateFormat('yyyy-MM-dd').format(createtDate);
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/03_APP_訂單/way_board.png'),
              fit: BoxFit.contain,
            ),
          ),
          // 自適應間距
          padding: EdgeInsets.symmetric(
            vertical: screenWidth * 0.025, // 上下間距
            horizontal: screenWidth * 0.05, // 左右間距
          ),
          // child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start, // 均分 Row 中的所有空間
            crossAxisAlignment: CrossAxisAlignment.start,
            // mainAxisAlignment: MainAxisAlignment.start, //平均分布
            children: [
              // 主要資料區塊
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          ? '示範申請金額: ${order['nOrderMoney']}'
                          : '訂單金額: ${order['nOrderMoney']}',
                      style: TextStyle(fontSize: screenWidth * 0.03),
                    ),
                    Text(
                      '申請日期: $formatCreateDate',
                      style: TextStyle(fontSize: screenWidth * 0.03),
                    ),
                    SizedBox(height: screenWidth * 0.03),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.05),
              // 狀態與按鈕區塊
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.circle,
                          size: screenWidth * 0.03,
                          color: statusData['color'],
                        ),
                        SizedBox(width: screenWidth * 0.01),
                        Flexible(
                          child: Text(
                            statusData['status'],
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              color: statusData['color'],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isDemoReadOnly) ...[
                      SizedBox(height: screenWidth * 0.02),
                      if (order['nChkStatus'] == '1' &&
                          (order['nContractStatus'] == '0' ||
                              order['nContractStatus'] == '9')) ...[
                        if (order['nContractStatus'] == '9')
                          Text(
                            '(示範資料需重新確認)',
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              color: Colors.grey,
                            ),
                          ),
                        ElevatedButton(
                          onPressed: () => _showSignatureDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            elevation: 1,
                          ),
                          child: const Text(
                            '示範簽署',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        Text(
                          '僅更新本機示範狀態，不代表真實簽約。',
                          style: TextStyle(
                            fontSize: screenWidth * 0.03,
                            color: Colors.grey,
                          ),
                        ),
                      ] else if (order['nChkStatus'] == '1' &&
                          order['nContractStatus'] == '1') ...[
                        Text(
                          '本機示範：簽署狀態已更新；未建立真實合約。',
                          style: TextStyle(
                            fontSize: screenWidth * 0.03,
                            color: Colors.grey,
                          ),
                        ),
                      ] else ...[
                        Text(
                          '本機示範：此訂單狀態不提供簽署操作。',
                          style: TextStyle(
                            fontSize: screenWidth * 0.03,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ] else if (order['nChkStatus'] == '1' &&
                        order['nContractStatus'] == '0') ...[
                      SizedBox(height: screenWidth * 0.02),
                      ElevatedButton(
                        onPressed: () => _showSignatureDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          elevation: 1,
                        ),
                        child: const Text(
                          '回傳合約',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ] else if (order['nChkStatus'] == '1' &&
                        order['nContractStatus'] == '1') ...[
                      SizedBox(height: screenWidth * 0.02),
                      ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          elevation: 1,
                        ),
                        child: const Text(
                          '合約審核中',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ] else if (order['nChkStatus'] == '1' &&
                        order['nContractStatus'] == '9') ...[
                      // SizedBox(width: screenWidth * 0.01),
                      Text(
                        '(資料不齊全)',
                        style: TextStyle(
                          fontSize: screenWidth * 0.03,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: screenWidth * 0.02),
                      ElevatedButton(
                        onPressed: () => _showSignatureDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          elevation: 1,
                        ),
                        child: const Text(
                          '重傳合約',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // ),
        ),
        // 當訂單狀態為 '99' 時覆蓋一層黑色半透明遮罩
        if (order['nChkStatus'] == '99')
          Positioned(
            top: 1,
            left: 1,
            right: 1,
            bottom: 1,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/03_APP_訂單/way_board_mask.png'),
                  fit: BoxFit.fill,
                ),
              ),
              child: Center(
                child: Text(
                  '申請失效，重新申請',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showSignatureDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => SignatureDialog(order['sWithdrawOrder']),
    );
  }

  // 根據狀態取得對應的狀態文字與顏色
  Map<String, dynamic> _getStatusData(
    String statusCode, {
    required bool isDemoReadOnly,
  }) {
    if (isDemoReadOnly) {
      switch (statusCode) {
        case "0":
          return {'status': '示範審查中', 'color': Colors.orange};
        case "1":
          return {'status': '模擬審查通過（非實際核貸）', 'color': Colors.blue};
        case "91":
          return {'status': '模擬審查未通過', 'color': Colors.red};
        default:
          return {'status': '示範狀態', 'color': Colors.grey};
      }
    }

    switch (statusCode) {
      case "0":
        return {'status': '等待審核', 'color': Colors.orange};
      case "1":
        return {'status': '審核通過', 'color': Colors.blue};
      case "2":
        return {'status': '撥款中', 'color': Colors.green};
      case "3":
        return {'status': '確認放款', 'color': Colors.grey};
      case "4":
        return {'status': '確認撥款', 'color': Colors.grey};
      case "91":
        return {'status': '審核拒絕', 'color': Colors.red};
      case "92":
        return {'status': '審核通過', 'color': Colors.blue};
      case "93":
        return {'status': '審核拒絕', 'color': Colors.red};
      case "94":
        return {'status': '審核拒絕', 'color': Colors.red};
      case "99":
        return {'status': '失效訂單', 'color': Colors.grey};
      default:
        return {'status': '未知狀態', 'color': Colors.grey};
    }
  }
}
