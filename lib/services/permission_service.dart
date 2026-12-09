import 'package:permission_handler/permission_handler.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:call_log/call_log.dart';
import 'package:geolocator/geolocator.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

/// PermissionService
/// 負責統一處理 App 權限請求
class PermissionService {
  /// 通用函數：請求單一權限
  /// [permission] : 欲請求的權限 (如 Permission.camera)
  /// 回傳 bool 表示是否授權成功
  Future<bool> requestPermission(Permission permission) async {
    // 🔹 修改：使用 final 而非 var
    final status = await permission.status;

    // 🔹 修改：如果已授權，直接回傳 true
    if (status.isGranted) return true;

    // 🔹 修改：若尚未授權，向系統請求權限
    final newStatus = await permission.request();

    // 🔹 修改：回傳最新授權結果
    return newStatus.isGranted;
  }

  /// 請求聯絡人權限
  Future<bool> requestContactsPermission() async {
    return await requestPermission(Permission.contacts);
  }

  /// 請求相簿權限
  Future<bool> requestPhotosPermission() async {
    return await requestPermission(Permission.photos);
  }

  /// 請求通話權限 (Android 專用)
  Future<bool> requestPhonePermission() async {
    return await requestPermission(Permission.phone);
  }

  // 🔹 新增：請求相機權限
  Future<bool> requestCameraPermission() async {
    return await requestPermission(Permission.camera);
  }

  // 🔹 新增：請求麥克風權限
  Future<bool> requestMicrophonePermission() async {
    return await requestPermission(Permission.microphone);
  }

  /// 請求定位權限
  Future<bool> requestLocationPermission() async {
    return await requestPermission(Permission.location);
  }
}
