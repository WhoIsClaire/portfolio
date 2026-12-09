import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class CalOrderDelayService {
  static const String _calOrderDelayUrl =
      'https://ctestadm.apgame001.win/Api/page/order_deposit/cal_order_deposit_delay.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  // Future<List<Map<String, dynamic>>?> calOrderDelay(
  Future<Map<String, dynamic>?> calOrderDelay(
    String token,
    String withdrawOrder,
  ) async {
    try {
      // 準備請求資料
      final Map<String, dynamic> requestData = {
        'sMerchant': merchant,
        'sToken': token,
        'sWithdrawOrder': withdrawOrder,
      };

      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(requestData)}');

      // 發送 POST 請求
      final response = await http.post(
        Uri.parse(_calOrderDelayUrl),
        body: requestData,
      );

      // 記錄回傳的響應資料
      log('Response Body: ${response.body}');

      // 解析響應資料
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        log('JSON decode error: $e');
        return null;
      }

      if (data['sErrCode'] == '0') {
        print('展延方案:$data');
        log('展延方案:$data');

        // 將 aData 轉換為 List<Map<String, dynamic>> 以便於使用
        // List<Map<String, dynamic>> calDelayList = [];
        // data['aData'].forEach((key, value) {
        //   calDelayList.add(value); // 將每個計畫資料添加到列表中
        // });

        // return calDelayList; // 登入成功，返回展延方案列表
        return data['aData']; // 登入成功，返回展延方案列表
      } else {
        print('Error: 取展延方案失敗: ${data['sErrCode']}');
        log('Error: 取展延方案失敗: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('取展延方案 error: $e'); // 記錄錯誤訊息
      return null; // 發生錯誤
    }
  }
}
