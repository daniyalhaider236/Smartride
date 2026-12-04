import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/core/network/api_client.dart';
import 'package:smartride/core/session/session_store.dart';

class MemoryStore extends SessionStore {
  MemoryStore(this.t) : super();
  SessionTokens? t;
  @override
  Future<SessionTokens?> read() async => t;
  @override
  Future<void> save(SessionTokens v) async => t = v;
  @override
  Future<void> clear() async => t = null;
}

/// Fake server: protected path needs the "fresh" token; refresh hands it out once.
class FakeAdapter implements HttpClientAdapter {
  int refreshCalls = 0;
  bool refreshFails = false;

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(jsonEncode(body), status,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    if (o.path == '/api/v1/auth/refresh') {
      refreshCalls++;
      if (refreshFails) return _json(401, {'success': false, 'error': {'code': 'UNAUTHENTICATED', 'message': 'x'}});
      return _json(200, {'success': true, 'data': {'access_token': 'fresh', 'refresh_token': 'r2'}});
    }
    if (o.headers['Authorization'] == 'Bearer fresh') return _json(200, {'success': true, 'data': 'ok'});
    return _json(401, {'success': false, 'error': {'code': 'TOKEN_EXPIRED', 'message': 'x'}});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeAdapter server;
  late MemoryStore store;
  late Dio dio;
  var expired = 0;

  setUp(() {
    server = FakeAdapter();
    store = MemoryStore(const SessionTokens(accessToken: 'stale', refreshToken: 'r1'));
    final refreshDio = Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = server;
    dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..httpClientAdapter = server
      ..interceptors.add(AuthInterceptor(store, refreshDio, () => expired++));
  });

  test('expired token is refreshed once for concurrent calls and requests are retried', () async {
    final results = await Future.wait([dio.get('/api/v1/me'), dio.get('/api/v1/me'), dio.get('/api/v1/me')]);
    expect(results.every((r) => r.statusCode == 200), isTrue);
    expect(server.refreshCalls, 1);
    expect(store.t!.refreshToken, 'r2');
  });

  test('failed refresh clears the session and reports expiry', () async {
    server.refreshFails = true;
    await expectLater(dio.get('/api/v1/me'), throwsA(isA<DioException>()));
    expect(store.t, isNull);
    expect(expired, 1);
  });
}
