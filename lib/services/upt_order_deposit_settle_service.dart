import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class UptOrderDepositSettleService {
  // 上傳訂單憑證的 API URL
  static const String _uptOrderDepositSettleUrl =
      'https://ctestadm.apgame001.win/Api/page/order_deposit/upt_order_deposit_settle.php';
  // 商家代碼，預設為 m00001
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  /// 上傳訂單憑證 (DepositSettle)
  ///
  /// [token] 為使用者的認證令牌，
  /// [depositOrder] 為訂單的編號，
  /// [file] 為要上傳的檔案 (例如圖片檔)。
  ///
  /// 回傳值：上傳成功則回傳 true，失敗則回傳 false。
  Future<bool> uptOrderDepositSettle(
    String token,
    String depositOrder,
    File file,
  ) async {
    try {
      // 檢查檔案是否存在
      if (!file.existsSync()) {
        log('請確認已選擇圖片');
        throw Exception('請選擇上傳圖片');
      }
      // 建立 HTTP Multipart 請求 (POST)
      var request =
          http.MultipartRequest('POST', Uri.parse(_uptOrderDepositSettleUrl))
            ..fields['sMerchant'] = merchant
            ..fields['sToken'] = token
            ..fields['sWithdrawOrder'] = depositOrder;
      // 加入圖片檔案，注意從方法回傳為 Future 所以使用 await
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile',
          file.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      // 印出所有欄位資料 (方便除錯)
      log('Request Fields:');
      request.fields.forEach((key, value) {
        log('$key: $value');
      });
      // 統一印出所有檔案資訊
      List<Map<String, dynamic>> fileLogs = [];
      for (var f in request.files) {
        fileLogs.add({
          'field': f.field,
          'filename': f.filename,
          'contentType': f.contentType.toString(),
          'length_estimate': f.length, // 取得檔案長度
        });
      }
      String fileLogString = const JsonEncoder.withIndent(
        '  ',
      ).convert(fileLogs);
      log('📦 傳送前檔案資訊：\n$fileLogString');
      // 傳送請求並取得回應
      final response = await request.send();
      // 若 HTTP 狀態碼不是 200 表示失敗
      if (response.statusCode != 200) {
        log('HTTP error: ${response.statusCode}');
        return false;
        // return Future.error('HTTP error: ${response.statusCode}');
      }
      // 取得回應的字串內容
      final responseBody = await http.Response.fromStream(response);
      log('Response Body: ${responseBody.body}');
      // 嘗試解析回傳的 JSON
      Map<String, dynamic> data = jsonDecode(responseBody.body);
      // 檢查後端回傳的錯誤代碼，若 sErrCode 為 '0' 則表示成功
      if (data['sErrCode'] == '0') {
        return true;
      } else {
        log('上傳憑證錯誤代碼: ${data['sErrorCode']}');
        return false;
      }
    } catch (e) {
      log('上傳憑證失敗 error: $e');
      return false;
    }
  }
}
