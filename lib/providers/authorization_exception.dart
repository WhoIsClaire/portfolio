enum AuthorizationExceptionCode {
  error, // 其他錯誤
  nonAuth, // 未取得授權
  api, // api 異常
  recording // 錄影異常
}

extension AuthorizationExceptionCodeExtension on AuthorizationExceptionCode {
  String get msg {
    switch(this) {
      case AuthorizationExceptionCode.nonAuth:
        // 未取得授權
        return "未取得授權";
      case AuthorizationExceptionCode.api:
        // api 異常
        return "api 異常";
      case AuthorizationExceptionCode.recording:
        // 錄影異常
        return "錄影異常";
      default:
        return "";
    }
  }
}

class AuthorizationException implements Exception {

  final AuthorizationExceptionCode code;
  final String message;

  AuthorizationException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => "AuthorizationException [$code]: $message";
}
