// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:test7/models/api_error.dart';

// class ApiService {
//   static const String baseUrl =
//       'https://ctestadm.apgame001.win/Api/page/user/login.php';

//   Future<Map<String, dynamic>?> login({
//     required String sMerchant,
//     required String sAccount,
//     required String sPassword,
//   }) async {
//     try {
//       // 準備請求 body
//       Map<String, String> requestBody = {
//         'sMerchant': sMerchant,
//         'sAccount': sAccount,
//         'sPassword': sPassword,
//       };

//       // 發送 POST 請求
//       final response = await http.post(
//         Uri.parse(baseUrl),
//         headers: {'Content-Type': 'application/x-www-form-urlencoded'},
//         body: requestBody,
//       );

//       // 解析回應
//       if (response.statusCode == 200) {
//         Map<String, dynamic> responseData = json.decode(response.body);

//         if (responseData.containsKey('sErrorCode') &&
//             responseData['sErrorCode'] == '0') {
//           // API 回應成功，返回 token
//           return responseData['aData'];
//         } else {
//           // API 回應錯誤
//           throw Exception('Login failed: ${responseData['sErrorCode']}');
//         }
//       } else {
//         throw Exception('Failed to connect to API: ${response.statusCode}');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('Error: $e');
//       }
//       return null;
//     }
//   }
// }
