import 'package:built_collection/built_collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride/app/router.dart';
import 'package:smartride/features/auth/application/session_controller.dart';
import 'package:smartride/features/auth/presentation/phone_screen.dart';
import 'package:smartride_api/smartride_api.dart';

User _user({bool isNew = false, Role role = Role.rider}) => User((b) => b
  ..id = 'u1'
  ..displayName = isNew ? null : 'Ayesha'
  ..phoneVerified = true
  ..roles = ListBuilder<Role>([Role.rider, if (role == Role.driver) Role.driver])
  ..activeRole = role
  ..isNew = isNew
  ..hasDriverProfile = role == Role.driver);

void main() {
  test('everyone stays on the opening screen until it has finished', () {
    expect(sessionRedirect(SignedIn(_user()), '/', introDone: false), isNull);
    expect(sessionRedirect(const SignedOut(), '/welcome', introDone: false), '/');
    expect(sessionRedirect(SignedIn(_user()), '/', introDone: true), '/rider');
  });
  test('loading stays on splash', () => expect(sessionRedirect(const SessionLoading(), '/rider'), '/'));
  test('signed out goes to welcome but may use phone and otp', () {
    expect(sessionRedirect(const SignedOut(), '/rider'), '/welcome');
    expect(sessionRedirect(const SignedOut(), '/phone'), isNull);
  });
  test('new user must finish setup', () => expect(sessionRedirect(SignedIn(_user(isNew: true)), '/rider'), '/setup'));
  test('riders and drivers land on their own home', () {
    expect(sessionRedirect(SignedIn(_user()), '/'), '/rider');
    expect(sessionRedirect(SignedIn(_user(role: Role.driver)), '/rider'), '/driver');
  });
  test('phone numbers normalise to E.164', () {
    expect(toE164('0300 1234567'), '+923001234567');
    expect(toE164('3001234567'), '+923001234567');
    expect(toE164('+923001234567'), '+923001234567');
    expect(toE164('12345'), isNull);
  });
}
