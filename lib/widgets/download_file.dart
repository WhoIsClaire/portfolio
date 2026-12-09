import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

Future<String> downloadFile(String url) async {
  final response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/downloaded.pdf');
    await file.writeAsBytes(response.bodyBytes);
    return file.path; // 返回本地文件路徑
  } else {
    throw Exception('Failed to download file');
  }
}
