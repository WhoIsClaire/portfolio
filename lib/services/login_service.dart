import 'dart:convert';
import 'dart:developer'; // 新增這一行
import 'package:http/http.dart' as http;

class UserData {
  final String token;
  final String qrName;
  final String qrLink;
  final String serviceLink;
  final String qrImg;
  final int hasVideo;
  final int resetPw;
  UserData({
    required this.token,
    required this.qrName,
    required this.qrLink,
    required this.serviceLink,
    required this.qrImg,
    required this.hasVideo,
    required this.resetPw,
  });
  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      token: json['sToken'] ?? '', // 使用空字串作為預設值
      qrName: json['sQrName'] ?? '',
      qrLink: json['sQrLink'] ?? '',
      serviceLink: json['sServiceLink'] ?? '',
      qrImg: json['sQrImg'] ?? '',
      hasVideo: json['nHasVideo'] ?? '',
      resetPw: json['nResetPw'] ?? '',
    );
  }
}

class LoginService {
  static const String _loginUrl =
      'https://ctestadm.apgame001.win/Api/page/user/login.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<UserData?> login(String account, String password) async {
    try {
      // 準備請求資料
      final Map<String, dynamic> requestData = {
        'sMerchant': merchant,
        'sAccount': account,
        'sPassword': password,
      };
      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(requestData)}');
      // 發送 POST 請求
      final response = await http.post(Uri.parse(_loginUrl), body: requestData);
      // 檢查響應狀態碼
      if (response.statusCode != 200) {
        log('HTTP error: ${response.statusCode}');
        // return null; // 或者可以拋出自定義的錯誤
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
        return null;
      }
      if (data['sErrCode'] == '0') {
        return UserData.fromJson(data['aData']); // 返回 UserData 對象
      } else {
        log('Error: 登入失敗，錯誤碼: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      log('Login error: $e'); // 記錄錯誤訊息
      return null; // 發生錯誤
    }
  }
}
