import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/session/session_store.dart';

/// Result of asking Firebase to send an OTP.
sealed class PhoneVerification {}

class CodeSent extends PhoneVerification {
  CodeSent(this.verificationId, this.resendToken);
  final String verificationId;
  final int? resendToken;
}

class AutoVerified extends PhoneVerification {
  AutoVerified(this.credential);
  final fb.PhoneAuthCredential credential;
}

/// Phone sign-in with Firebase, then exchange for SmartRide tokens (ADR-0001 §2.3).
class AuthRepository {
  AuthRepository(this._api, this._store, [fb.FirebaseAuth? auth]) : _authOverride = auth;
  final SmartrideApi _api;
  final SessionStore _store;
  final fb.FirebaseAuth? _authOverride;
  fb.FirebaseAuth get _auth => _authOverride ?? fb.FirebaseAuth.instance;

  Future<PhoneVerification> requestCode(String e164, {int? resendToken}) {
    final done = Completer<PhoneVerification>();
    _auth.verifyPhoneNumber(
      phoneNumber: e164,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (c) {
        if (!done.isCompleted) done.complete(AutoVerified(c));
      },
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(ApiFailure('OTP_FAILED', _firebaseMessage(e)));
      },
      codeSent: (id, token) {
        if (!done.isCompleted) done.complete(CodeSent(id, token));
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return done.future;
  }

  Future<User> signInWithCode(String verificationId, String code) =>
      signInWithCredential(fb.PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code));

  Future<User> signInWithCredential(fb.PhoneAuthCredential credential) async {
    try {
      final result = await _auth.signInWithCredential(credential);
      final idToken = await result.user!.getIdToken();
      final r = await _api.getAuthApi().exchangeFirebaseToken(
        firebaseExchangeRequest: FirebaseExchangeRequest((b) => b
          ..firebaseIdToken = idToken
          ..deviceId = null),
      );
      final pair = r.data!.data!;
      await _store.save(SessionTokens(accessToken: pair.accessToken, refreshToken: pair.refreshToken));
      return pair.user;
    } on fb.FirebaseAuthException catch (e) {
      throw ApiFailure('OTP_FAILED', _firebaseMessage(e));
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<User?> restore() async {
    if (await _store.read() == null) return null;
    try {
      return (await _api.getProfileApi().getMe()).data!.data;
    } catch (e) {
      final f = ApiFailure.from(e);
      if (f.status == 401) {
        await _store.clear();
        return null;
      }
      throw f;
    }
  }

  Future<User> updateMe({String? displayName, Role? activeRole}) => _guard(() async {
        final r = await _api.getProfileApi().updateMe(
          updateMeRequest: UpdateMeRequest((b) => b
            ..displayName = displayName
            ..activeRole = activeRole),
        );
        return r.data!.data!;
      });

  /// Deletes (anonymises) the account on the server, then forgets it on this phone. The server has already
  /// ended every session, so there is nothing to log out from.
  Future<void> deleteAccount() async {
    await _guard(() => _api.getProfileApi().deleteMe());
    await _store.clear();
    try {
      await _auth.signOut();
    } catch (_) {
      // The Firebase login was removed on the server; a local sign-out failure changes nothing.
    }
  }

  Future<void> saveVehicle({required String makeModel, String? colour, required String plate, required int seats}) =>
      _guard(() => _api.getProfileApi().upsertDriverProfile(
            driverProfileInput: DriverProfileInput((b) => b
              ..vehicle.makeModel = makeModel
              ..vehicle.colour = colour
              ..vehicle.plate = plate
              ..vehicle.seats = seats),
          ));

  Future<void> signOut() async {
    final t = await _store.read();
    if (t != null) {
      try {
        await _api.getAuthApi().logout(refreshRequest: RefreshRequest((b) => b..refreshToken = t.refreshToken));
      } catch (_) {
        // Local sign-out must succeed even when the server cannot be reached.
      }
    }
    await _store.clear();
    await _auth.signOut();
  }

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  static String _firebaseMessage(fb.FirebaseAuthException e) => switch (e.code) {
        'invalid-phone-number' => 'That phone number is not valid.',
        'invalid-verification-code' => 'That code is not correct. Check the SMS and try again.',
        'session-expired' => 'The code has expired. Request a new one.',
        'too-many-requests' => 'Too many attempts. Please wait a while and try again.',
        'network-request-failed' => 'No internet connection.',
        'operation-not-allowed' => 'Phone sign-in is not enabled for this region yet. Please try again later.',
        _ => 'Phone verification failed. Please try again.',
      };
}

/// Helper used by screens: roles as a plain set.
extension UserRoles on User {
  bool get isDriverCapable => roles.contains(Role.driver);
  BuiltList<Role> get roleList => roles;
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiProvider), ref.watch(sessionStoreProvider)));
