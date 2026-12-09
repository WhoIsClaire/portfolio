import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class DoContractSignService {
  static const String _doContractSignUrl =
      'https://ctestadm.apgame001.win/Api/page/order_withdraw/do_contract_sign.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );
  Future<bool> doContractSign(
    String token,
    String withdrawOrder,
    Uint8List sign, // 修改為 Uint8List
  ) async {
    try {
      // 準備請求資料
      var request =
          http.MultipartRequest('POST', Uri.parse(_doContractSignUrl))
            ..fields['sMerchant'] = merchant
            ..fields['sToken'] = token
            ..fields['sWithdrawOrder'] = withdrawOrder
            ..files.add(
              http.MultipartFile.fromBytes(
                'sSign', // 參數名稱
                sign,
                filename: '${withdrawOrder}signature.png', // 可以根據需要更改檔名
              ),
            );
      // 記錄傳送的請求資料
      log('Request Data: ${jsonEncode(request.fields)}');
      // 發送請求
      final response = await request.send();
      final responseBody = await http.Response.fromStream(response);
      // 記錄回傳的響應資料
      log('Response Body: ${responseBody.body}');
      // 解析響應資料
      Map<String, dynamic> data;
      try {
        data = jsonDecode(responseBody.body);
      } catch (e) {
        log('JSON decode error: $e');
        return false;
      }
      if (data['sErrCode'] == '0') {
        return true;
      } else {
        print('上傳簽名檔錯誤代碼: ${data['sErrorCode']}');
        log('上傳簽名檔錯誤代碼: ${data['sErrorCode']}');
        return Future.error('${data['sErrCode']}');
      }
    } catch (e) {
      // 捕獲錯誤並記錄
      print('Error: $e');
      log('上傳簽名檔失敗 error: $e'); // 記錄錯誤訊息
      return false; // 發生錯誤
    }
  }
}
