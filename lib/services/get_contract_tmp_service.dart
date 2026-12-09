import 'dart:convert';
import 'dart:developer'; // 新增這一行
import 'package:http/http.dart' as http;

class GetContractTmpService {
  static const String _getContractTmpUrl =
      'https://ctestadm.apgame001.win/Api/page/order_withdraw/get_contract_tmp.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<String?> getContractTmp(String token, String withdrawOrder) async {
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
        Uri.parse(_getContractTmpUrl),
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
        print('空白合約PDF: ${data['aData']}');
        log('空白合約PDF: ${data['aData']}');

        // 將 aData 轉換為 List<Map<String, dynamic>> 以便於使用
        // List<Map<String, dynamic>> planList = List<Map<String, dynamic>>.from(
        //   data['aData'],
        // );

        return data['aData']['sContractTmpPdf']; // 登入成功，返回合約PDF合約PDF列表
      } else {
        print('Error: 取空白合約PDF錯誤碼: ${data['sErrCode']}');
        log('Error: 取空白合約PDF錯誤碼: ${data['sErrCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('Get PDF error: $e'); // 記錄錯誤訊息
      return null; // 發生錯誤
    }
  }
}
