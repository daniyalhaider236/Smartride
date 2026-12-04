import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Tokens held in Android Keystore-backed storage (ADR-0003). Nothing else stores them.
class SessionTokens {
  const SessionTokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;
}

class SessionStore {
  SessionStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static const _access = 'sr_access_token';
  static const _refresh = 'sr_refresh_token';
  static const _device = 'sr_device_id';

  Future<SessionTokens?> read() async {
    final a = await _s.read(key: _access);
    final r = await _s.read(key: _refresh);
    return (a == null || r == null) ? null : SessionTokens(accessToken: a, refreshToken: r);
  }

  Future<void> save(SessionTokens t) async {
    await _s.write(key: _access, value: t.accessToken);
    await _s.write(key: _refresh, value: t.refreshToken);
  }

  Future<void> clear() async {
    await _s.delete(key: _access);
    await _s.delete(key: _refresh);
  }

  /// Stable per-install ID, used to scope refresh tokens and GPS samples.
  Future<String> deviceId() async {
    final existing = await _s.read(key: _device);
    if (existing != null) return existing;
    final id = const Uuid().v4();
    await _s.write(key: _device, value: id);
    return id;
  }
}

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());
