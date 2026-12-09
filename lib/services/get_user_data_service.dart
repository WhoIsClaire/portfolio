import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class GetUserDataService {
  static const String _getUserDataUrl =
      'https://ctestadm.apgame001.win/Api/page/user/get_user_data.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<Map<String, dynamic>?> getUserData(String token) async {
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
        Uri.parse(_getUserDataUrl),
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
        print('會員資料:$data');
        log('會員資料:$data');
        return data['aData']; // 登入成功，返回會員資料列表
      } else {
        print('Error: 取會員資料失敗');
        log('Error: 取會員資料失敗');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('Get plan error: $e'); // 記錄錯誤訊息
      return null; // 發生錯誤
    }
  }
}
