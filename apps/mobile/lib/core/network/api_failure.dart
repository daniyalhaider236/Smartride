import 'package:dio/dio.dart';

/// A failed API call, carrying the contract's error code (ADR-0001 envelope).
class ApiFailure implements Exception {
  const ApiFailure(this.code, this.message, {this.status});
  final String code;
  final String message;
  final int? status;

  bool get isOffline => code == 'NETWORK';

  static ApiFailure from(Object error) {
    if (error is ApiFailure) return error;
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['error'] is Map) {
        final e = body['error'] as Map;
        return ApiFailure('${e['code']}', '${e['message']}', status: error.response?.statusCode);
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const ApiFailure('NETWORK', 'No connection to SmartRide. Check your internet and try again.');
      }
      return ApiFailure('HTTP_${error.response?.statusCode ?? 0}', 'Something went wrong. Please try again.',
          status: error.response?.statusCode);
    }
    return const ApiFailure('UNKNOWN', 'Something went wrong. Please try again.');
  }

  @override
  String toString() => 'ApiFailure($code)';
}
