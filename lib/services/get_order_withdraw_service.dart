import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class GetOrderWithdrawService {
  static const String _getOrderWithdrawUrl =
      'https://ctestadm.apgame001.win/Api/page/order_withdraw/get_order_withdraw.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<List<Map<String, dynamic>>?> getOrderWithdraw(String token) async {
    try {
      // 準備請求資料
      final Map<String, dynamic> requestData = {
        'sMerchant': merchant,
        'sToken': token,
      };

      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(requestData)}');

      // 發送 POST 請求
      final response = await http.post(
        Uri.parse(_getOrderWithdrawUrl),
        body: requestData,
      );

      // 記錄回傳的響應資料
      // log('Response Body: ${response.body}');

      // 解析響應資料
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        log('JSON decode error: $e');
        return null;
      }

      if (data['sErrCode'] == '0') {
        List<Map<String, dynamic>> orderList = [];
        final aData = data['aData'];
        if (aData is List) {
          for (var item in aData) {
            orderList.add(Map<String, dynamic>.from(item));
          }
        } else if (aData is Map) {
          aData.forEach((key, value) {
            orderList.add(Map<String, dynamic>.from(value));
          });
        }
        // 如果是空或其他型別，orderList 就是空的
        return orderList;
      } else {
        print('Error: 取借款訂單錯誤碼: ${data['sErrCode']}');
        log('Error: 取借款訂單錯誤碼: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('Get order error: $e'); // 記錄錯誤訊息
      return null; // 發生錯誤
    }
  }
}
