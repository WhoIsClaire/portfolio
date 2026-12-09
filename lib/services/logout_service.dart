import 'dart:convert';
import 'dart:developer'; // 新增這一行
import 'package:http/http.dart' as http;

class LogoutService {
  static const String _logoutUrl =
      'https://ctestadm.apgame001.win/Api/page/user/logout.php';
    static const String merchant = String.fromEnvironment('MERCHANT', defaultValue: 'm00001');


  Future<bool> logout(String token) async {
    try {
      final response = await http.post(
        Uri.parse(_logoutUrl),
        body: {'sMerchant':merchant, 'sToken': token},
      );

      // 記錄回傳的響應資料
      log('Response Body: ${response.body}');

      final data = jsonDecode(response.body);
      if (data['sErrCode'] == '0') {
        return true; // 登出成功回傳 true，失敗回傳 false
      } else {
        // 捕獲錯誤並記錄
        print('Error: 登出失敗');
        log('Error: 登出失敗'); // 記錄錯誤訊息
        return false; // 登出成功回傳 true，失敗回傳 false
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('Logout error: $e'); // 記錄錯誤訊息
      return false; // 發生錯誤
    }
  }
}
