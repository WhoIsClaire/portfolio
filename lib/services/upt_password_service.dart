import 'dart:convert';
import 'dart:developer'; // 新增這一行
import 'package:http/http.dart' as http;

/// UptPasswordService 用於處理修改密碼的服務
///
class UptPasswordService {
  static const String _uptPasswordUrl =
      'https://ctestadm.apgame001.win/Api/page/user/upt_password.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<bool> uptPassword(
    String token,
    String newPassword,
    String newPasswordConfirm,
  ) async {
    try {
      // 準備請求資料
      final Map<String, dynamic> requestData = {
        'sMerchant': merchant,
        'sToken': token,
        'sNewPassword': newPassword,
        'sNewPasswordConfirm': newPasswordConfirm,
      };
      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(requestData)}');
      // 發送 POST 請求
      final response = await http.post(
        Uri.parse(_uptPasswordUrl),
        body: requestData,
      );
      // 檢查響應狀態碼
      if (response.statusCode != 200) {
        log('HTTP error: ${response.statusCode}');
        // return false; // 或者可以拋出自定義的錯誤
        return Future.error('HTTP error: ${response.statusCode}');
      }
      // 記錄回傳的響應資料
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
          return true; // 修改密碼成功，返回 true
      } else {
        print('Error: 修改密碼錯誤，錯誤碼: ${data['sErrCode']}');
        log('Error: 修改密碼錯誤，錯誤碼: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');//UI 層可以用 catch 取得錯誤碼。
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      log('修改密碼失敗: $e'); // 記錄錯誤訊息
      return false; // 發生錯誤
    }
  }
}
