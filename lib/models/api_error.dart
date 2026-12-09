// lib/models/api_error.dart
class ApiError {
  final String errorCode;
  final String errorMessage;
  ApiError({required this.errorCode, required this.errorMessage});
  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      errorCode: json['error_code'] ?? 'UNKNOWN_ERROR',
      errorMessage: json['error_message'] ?? '未知錯誤',
    );
  }
}
