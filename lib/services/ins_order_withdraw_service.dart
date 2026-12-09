import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class InsOrderWithdrawService {
  static const String _insOrderWithdrawUrl =
      'https://ctestadm.apgame001.win/Api/page/order_withdraw/ins_order_withdraw.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );
  //預設

  Future<bool> insOrderWithdraw(
    String token,
    String planId,
    String orderMoney,
  ) async {
    try {
      // 準備請求資料
      final Map<String, dynamic> requestData = {
        'sMerchant': merchant,
        'sToken': token,
        'nPlan': planId,
        'nOrderMoney': orderMoney,
      };

      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(requestData)}');

      // 發送 POST 請求
      final response = await http.post(
        Uri.parse(_insOrderWithdrawUrl),
        body: requestData,
      );

      // 記錄回傳的響應資料
      print('Response Body: ${response.body}');
      log('Response Body: ${response.body}');

      // 解析響應資料
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        log('JSON decode error: $e');
        return false;
      }

      if (data['sErrCode'] == '0') {
        return true;
      } else {
        print('建立訂單錯誤代碼: ${data['sErrCode']}');
        log('建立訂單錯誤代碼: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('建立訂單失敗 error: $e'); // 記錄錯誤訊息
      return false; // 發生錯誤
    }
  }
}
