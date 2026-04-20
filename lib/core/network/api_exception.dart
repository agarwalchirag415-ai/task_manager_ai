import 'package:dio/dio.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final Object? details;

  const ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiException.fromDio(DioException err) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return const ApiException(message: 'Network unreachable');
    }

    final data = err.response?.data;
    String msg = 'Request failed';
    Object? details;
    if (data is Map && data['error'] is Map) {
      msg = (data['error']['message'] as String?) ?? msg;
      details = data['error']['details'];
    }
    return ApiException(
      message: msg,
      statusCode: err.response?.statusCode,
      details: details,
    );
  }

  @override
  String toString() =>
      'ApiException($statusCode, $message${details != null ? ', $details' : ''})';
}
