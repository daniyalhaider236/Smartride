import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../core/network/api_client.dart';
import '../../core/session/session_store.dart';

/// Shows foreground pushes as an in-app banner (Android shows background ones itself).
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Registers this phone for SmartRide notifications after sign-in (Task-3.8, FR14-02): the 20:00 "travelling
/// tomorrow?" reminder, the 22:30 assignment notice and safety alerts. Asking for permission is a system dialog the
/// person answers; declining just means no pushes, the app works the same.
class PushRegistration {
  PushRegistration(this._ref);
  final Ref _ref;
  StreamSubscription<String>? _refresh;
  StreamSubscription<RemoteMessage>? _foreground;

  Future<void> start() async {
    try {
      final fm = FirebaseMessaging.instance;
      await fm.requestPermission();
      // getToken/onTokenRefresh give the classic registration token that the server's Admin SDK `token=` send
      // expects; their replacement register()/onRegistered returns an installation id for a newer send mode.
      // ignore: deprecated_member_use
      final token = await fm.getToken();
      if (token != null) await _send(token);
      // ignore: deprecated_member_use
      _refresh ??= fm.onTokenRefresh.listen(_send);
      _foreground ??= FirebaseMessaging.onMessage.listen(_show);
    } catch (_) {
      // No Play services, no network or permission denied: notifications are a convenience, never a blocker.
    }
  }

  Future<void> _send(String token) async {
    final device = await _ref.read(sessionStoreProvider).deviceId();
    await _ref.read(apiProvider).getProfileApi().registerPushToken(
          pushTokenRequest: PushTokenRequest((b) => b
            ..deviceId = device
            ..token = token
            ..platform = PushTokenRequestPlatformEnum.android),
        );
  }

  void _show(RemoteMessage m) {
    final n = m.notification;
    if (n == null) return;
    final safety = m.data['kind'] == 'safety_alert';
    scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
      duration: Duration(seconds: safety ? 10 : 6),
      backgroundColor: safety ? const Color(0xFFD92D20) : null, // FDR-0002 SOS red for safety alerts
      // Normal notices use the theme's snack bar colours (readable in light and dark); safety alerts are red/white.
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (n.title != null)
          Text(n.title!, style: TextStyle(fontWeight: FontWeight.w800, color: safety ? Colors.white : null)),
        if (n.body != null) Text(n.body!, style: TextStyle(color: safety ? Colors.white : null)),
      ]),
    ));
  }

  Future<void> stop() async {
    await _refresh?.cancel();
    await _foreground?.cancel();
    _refresh = null;
    _foreground = null;
  }
}

final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  final p = PushRegistration(ref);
  ref.onDispose(p.stop);
  return p;
});
