import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/core/network/api_failure.dart';

void main() {
  final req = RequestOptions(path: '/x');

  test('reads code and message from the error envelope', () {
    final e = DioException(
      requestOptions: req,
      response: Response(requestOptions: req, statusCode: 409, data: {
        'success': false,
        'error': {'code': 'CONFIRMATION_LOCKED', 'message': 'Locked.'},
        'meta': {'request_id': 'r', 'timestamp': 't'},
      }),
    );
    final f = ApiFailure.from(e);
    expect(f.code, 'CONFIRMATION_LOCKED');
    expect(f.status, 409);
  });

  test('connection errors become a friendly offline failure', () {
    final f = ApiFailure.from(DioException(requestOptions: req, type: DioExceptionType.connectionError));
    expect(f.isOffline, isTrue);
  });
}
