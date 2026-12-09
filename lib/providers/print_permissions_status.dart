import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> printPermissionsStatus() async {
  // 相機
  var cameraStatus = await Permission.camera.status;
  debugPrint("📷 相機權限: $cameraStatus");

  // 麥克風
  var microphoneStatus = await Permission.microphone.status;
  debugPrint("🎤 麥克風權限: $microphoneStatus");

  // 聯絡人
  var contactsStatus = await Permission.contacts.status;
  debugPrint("👥 聯絡人權限: $contactsStatus");

  // 定位
  var locationStatus = await Permission.location.status;
  debugPrint("📍 定位權限: $locationStatus");

  // 照片（相簿）
  var photosStatus = await Permission.photos.status;
  debugPrint("🖼️ 相簿權限: $photosStatus");
}
