import 'package:call_log/call_log.dart';

enum AuthorizationType { error, contacts, call, camera, microphone, GPS }

extension AuthorizationTypeExtension on AuthorizationType {
  String get id {
    switch (this) {
      case AuthorizationType.contacts:
        // 通訊錄
        return "sContact";
      case AuthorizationType.call:
        // 通話紀錄
        return "sCallLog";
      case AuthorizationType.camera:
        // 相機相冊
        return "sPicture";
      case AuthorizationType.microphone:
        // 錄影-聲音
        return "sRecord";
      case AuthorizationType.GPS:
        // GPS
        return "sGps";
      default:
        return "";
    }
  }
}

extension CallTypeExtension on CallType {
  String get label {
    switch (this) {
      case CallType.incoming:
        return "來電";
      case CallType.outgoing:
        return "去電";
      case CallType.missed:
        return "未接來電";
      case CallType.voiceMail:
        return "語音信箱";
      case CallType.rejected:
        return "拒接來電";
      case CallType.blocked:
        return "封鎖來電";
      case CallType.answeredExternally:
        return "其他裝置已接聽";
      case CallType.unknown:
        return "未知通話類型";
      case CallType.wifiIncoming:
        return "Wi-Fi 來電";
      case CallType.wifiOutgoing:
        return "Wi-Fi 去電";
    }
  }
}
