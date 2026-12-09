import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class UptUserDetailService {
  static const String _uptUserDetailUrl =
      'https://ctestadm.apgame001.win/Api/page/user/upt_user_detail.php';
  static const String merchant = String.fromEnvironment(
    'MERCHANT',
    defaultValue: 'm00001',
  );

  Future<bool> uptUserDetail(
    String token,
    String homePhone,
    String address,
    String liveAddress,
    String contactName,
    String contactPhone,
    String workInfo,
    String companyName,
    String companyPhone,
    String companyAddress,
    String moneyYear,
    String jobTitle,
    String education,
    String marriage,
    String expectLoan,
    String bankCode,
    String bankNumber,
    String bankBranches,
    File file_0,
    File file_1,
    File file_2,
    File file_3,
    File file_4,
    File file_5,
    File videoFile,
  ) async {
    try {
      // 檢查所有檔案是否存在
      if (![
        file_0,
        file_1,
        file_2,
        file_3,
        file_4,
        file_5,
        videoFile,
      ].every((file) => file.existsSync())) {
        log('請確認所有圖片與影片都已選擇');
        throw Exception('所有圖片與影片都必須上傳');
      }
      var request = http.MultipartRequest('POST', Uri.parse(_uptUserDetailUrl));
      request.fields['sMerchant'] = merchant;
      request.fields['sToken'] = token;
      request.fields['sHomePhone'] = homePhone;
      request.fields['sAddress'] = address;
      request.fields['sLiveAddress'] = liveAddress;
      request.fields['sContactName'] = contactName;
      request.fields['sContactPhone'] = contactPhone;
      request.fields['sWorkInfo'] = workInfo;
      request.fields['sCompanyName'] = companyName;
      request.fields['sCompanyPhone'] = companyPhone;
      request.fields['sCompanyAddress'] = companyAddress;
      request.fields['sMoneyYear'] = moneyYear;
      request.fields['sJobTitle'] = jobTitle;
      request.fields['sEducation'] = education;
      request.fields['sMarriage'] = marriage;
      request.fields['nExpectLoan'] = expectLoan;
      request.fields['sBankCode'] = bankCode;
      request.fields['sBankNumber'] = bankNumber;
      request.fields['sBankBranches'] = bankBranches;
      // 添加圖片
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_0',
          file_0.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_1',
          file_1.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_2',
          file_2.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_3',
          file_3.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_4',
          file_4.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_bank',
          file_5.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      // 加入影片
      request.files.add(
        await http.MultipartFile.fromPath(
          'sFile_6',
          videoFile.path,
          contentType: MediaType('video', 'mp4'),
        ), // 假設是 MP4 檔案),
      );
      print('Request Data');
      request.fields.forEach((key, value) {
        print('$key: $value');
      });

      // 🔽 在這裡統一記錄所有檔案資訊
      List<http.MultipartFile> allFiles = request.files;
      List<Map<String, dynamic>> fileLogs = [];

      for (var file in allFiles) {
        fileLogs.add({
          'field': file.field,
          'filename': file.filename,
          'contentType': file.contentType.toString(),
          'length_estimate': await file.length, // 可能會花一點時間
        });
      }

      // Log 成 JSON-like 格式
      print(
        '📦 傳送前檔案資訊：\n${const JsonEncoder.withIndent('  ').convert(fileLogs)}',
      );

      final response = await request.send();
      // 檢查 HTTP 響應狀態碼
      if (response.statusCode != 200) {
        print('HTTP error: ${response.statusCode}');
        return false; // 根據需要處理錯誤
        // return Future.error('HTTP error: ${response.statusCode}');
      }
      final responseBody = await http.Response.fromStream(response);
      // log('Response Body: ${responseBody.body}');
      // 嘗試解析 JSON
      Map<String, dynamic> data;
      try {
        data = jsonDecode(responseBody.body);
        if (data['sErrCode'] == '0') {
          return true; // 更新成功
        } else {
          print('更新會員資料錯誤訊息: $data');
          return false; // 更新失敗
        }
      } catch (e) {
        print('JSON decode error');
        return false; // JSON 解析失敗
      }
    } catch (e) {
      print('更新會員資料失敗訊息');
      log('更新會員資料失敗訊息');
      return false; // 發生錯誤
    }
  }
}
