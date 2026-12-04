import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';
import 'package:uuid/uuid.dart';

import '../config/env.dart';
import '../session/session_store.dart';

/// Called when the session can no longer be refreshed; the app returns to login.
typedef SessionExpiredCallback = void Function();

/// Adds request IDs and bearer tokens; on TOKEN_EXPIRED refreshes once
/// (shared by concurrent requests) and retries the original call.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._store, this._refreshDio, this._onExpired);
  final SessionStore _store;
  final Dio _refreshDio;
  final SessionExpiredCallback _onExpired;
  Future<bool>? _refreshing;

  static const _skipAuth = ['/api/v1/auth/exchange-firebase-token', '/api/v1/auth/refresh'];

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['X-Request-ID'] = 'req_${const Uuid().v4().replaceAll('-', '')}';
    if (!_skipAuth.contains(options.path)) {
      final t = await _store.read();
      if (t != null) options.headers['Authorization'] = 'Bearer ${t.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final code = (err.response?.data is Map) ? (err.response!.data['error']?['code']) : null;
    final retried = err.requestOptions.extra['retried'] == true;
    if (err.response?.statusCode == 401 && code == 'TOKEN_EXPIRED' && !retried) {
      // Another request may already have refreshed while this one waited in the queue.
      final used = err.requestOptions.headers['Authorization'];
      final current = await _store.read();
      final alreadyRefreshed = current != null && used != 'Bearer ${current.accessToken}';
      final ok = alreadyRefreshed || await (_refreshing ??= _refresh().whenComplete(() => _refreshing = null));
      if (ok) {
        final t = await _store.read();
        final retry = err.requestOptions
          ..extra['retried'] = true
          ..headers['Authorization'] = 'Bearer ${t!.accessToken}';
        try {
          return handler.resolve(await _refreshDio.fetch(retry));
        } on DioException catch (e) {
          return handler.next(e);
        }
      }
    }
    handler.next(err);
  }

  Future<bool> _refresh() async {
    final t = await _store.read();
    if (t == null) return false;
    try {
      final r = await _refreshDio.post('/api/v1/auth/refresh', data: {'refresh_token': t.refreshToken});
      final d = r.data['data'] as Map;
      await _store.save(SessionTokens(accessToken: d['access_token'], refreshToken: d['refresh_token']));
      return true;
    } on DioException {
      await _store.clear();
      _onExpired();
      return false;
    }
  }
}

/// Notifies listeners (the router) when the session dies.
final sessionExpiredProvider = StateProvider<int>((ref) => 0);

final apiProvider = Provider<SmartrideApi>((ref) {
  final options = BaseOptions(
    baseUrl: Env.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
  );
  final refreshDio = Dio(options);
  final dio = Dio(options)
    ..interceptors.add(AuthInterceptor(ref.read(sessionStoreProvider), refreshDio,
        () => ref.read(sessionExpiredProvider.notifier).state++));
  return SmartrideApi(dio: dio);
});
