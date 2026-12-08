import 'package:dio/dio.dart';

/// An error answer from the API: `{ code, message, details? }` (slice 1 spec §7).
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message, [this.details = const {}]);

  final int status;
  final String code;
  final String message;
  final Map<String, dynamic> details;

  /// Seconds from `details.retryAfter` (rate limits), if any.
  int? get retryAfter => details['retryAfter'] as int?;

  @override
  String toString() => 'ApiException($status $code: $message)';
}

/// The request never got an answer: no connection, DNS, timeout.
class NetworkException implements Exception {
  const NetworkException();

  @override
  String toString() => 'NetworkException';
}

/// Turns a Dio failure into [ApiException] or [NetworkException].
Exception mapDioError(DioException e) {
  final response = e.response;
  if (response == null) return const NetworkException();
  final data = response.data;
  if (data is Map<String, dynamic> && data['code'] is String) {
    return ApiException(
      response.statusCode ?? 0,
      data['code'] as String,
      (data['message'] as String?) ?? '',
      (data['details'] as Map<String, dynamic>?) ?? const {},
    );
  }
  return ApiException(response.statusCode ?? 0, 'unknown', response.statusMessage ?? '');
}
