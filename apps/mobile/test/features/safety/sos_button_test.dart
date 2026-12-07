import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/network/api_failure.dart';
import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/safety/data/emergency_contacts_repository.dart';
import 'package:smartride/features/safety/data/sos_repository.dart';
import 'package:smartride/features/safety/presentation/sos_button.dart';

class _FakeSos implements SosRepository {
  _FakeSos({this.offline = false});
  final bool offline;
  final calls = <({String alertId, String? tripId, double? lat})>[];
  final safeCalls = <String>[];

  @override
  Future<SosAlert> raise({required String alertId, String? tripId, double? lat, double? lng}) async {
    calls.add((alertId: alertId, tripId: tripId, lat: lat));
    if (offline) throw const ApiFailure('NETWORK', 'No connection.');
    return standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000001', 'type': 'SOS', 'status': 'NEW',
      'created_at': '2026-12-07T03:00:00Z', 'notified': true,
    }, specifiedType: const FullType(SosAlert)) as SosAlert;
  }

  @override
  Future<void> safe(String alertId) async => safeCalls.add(alertId);
}

class _FakeContacts implements EmergencyContactsRepository {
  @override
  Future<List<Contact>> cached() async => const [(name: 'Ammi', phone: '+923001112223'), (name: 'Sara', phone: '+923004445556')];

  @override
  Future<List<Contact>> load() => cached();

  @override
  Future<List<Contact>> save(List<Contact> contacts) async => contacts;
}

Widget _host(_FakeSos fake, List<Uri> launched) => ProviderScope(
      overrides: [
        sosRepositoryProvider.overrideWithValue(fake),
        emergencyContactsRepositoryProvider.overrideWithValue(_FakeContacts()),
        launcherProvider.overrideWithValue((uri) async {
          launched.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: SosHoldButton(tripId: 't1', locate: () => (lat: 31.5, lng: 74.3)))),
      ),
    );

Future<void> _hold(WidgetTester t, Duration d) async {
  final g = await t.startGesture(t.getCenter(find.byType(SosHoldButton)));
  await t.pump();
  for (var ms = 0; ms < d.inMilliseconds; ms += 100) {
    await t.pump(const Duration(milliseconds: 100));
  }
  await g.up();
  await t.pump(const Duration(milliseconds: 400));
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('two seconds is not enough: SOS needs a 3-second hold', (t) async {
    final fake = _FakeSos();
    final launched = <Uri>[];
    await t.pumpWidget(_host(fake, launched));
    await _hold(t, const Duration(seconds: 2));
    await t.pumpAndSettle(); // the fill runs back down after letting go
    expect(fake.calls, isEmpty);
    expect(launched, isEmpty);
    expect(find.text('Hold 3 s for SOS'), findsOneWidget);
  });

  testWidgets('3 s hold: server alert, SMS to contacts with the live link, then "I\'m safe"', (t) async {
    final fake = _FakeSos();
    final launched = <Uri>[];
    await t.pumpWidget(_host(fake, launched));
    await _hold(t, const Duration(milliseconds: 3200));

    expect(fake.calls.length, 1);
    expect(fake.calls.single.tripId, 't1');
    expect(fake.calls.single.lat, 31.5);
    final sms = launched.single;
    expect(sms.scheme, 'sms');
    expect(sms.path, '+923001112223,+923004445556');
    expect(Uri.decodeComponent(sms.query), contains('/t/${fake.calls.single.alertId}'));
    expect(find.text('SOS sent'), findsOneWidget);
    expect(find.textContaining('contacts are being told'), findsOneWidget);
    expect(find.text("I'm safe (30)"), findsOneWidget);

    await t.tap(find.text('Call police 15'));
    expect(launched.last.toString(), 'tel:15');

    await t.pump(const Duration(seconds: 5));
    await t.tap(find.textContaining("I'm safe"));
    await t.pump();
    await t.pump();
    expect(fake.safeCalls, [fake.calls.single.alertId]);
    expect(find.text('Glad you are safe'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(find.byType(SosScreen), findsNothing);
  });

  testWidgets('no "I\'m safe" for 30 s: the safety team is alerted', (t) async {
    final fake = _FakeSos();
    await t.pumpWidget(_host(fake, []));
    await _hold(t, const Duration(milliseconds: 3200));
    for (var i = 0; i < 31; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.text("SmartRide's safety team has been alerted."), findsOneWidget);
    expect(fake.safeCalls, isEmpty);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
  });

  testWidgets('offline: the text still goes out and the server alert keeps retrying', (t) async {
    final fake = _FakeSos(offline: true);
    final launched = <Uri>[];
    await t.pumpWidget(_host(fake, launched));
    await _hold(t, const Duration(milliseconds: 3200));
    expect(launched.single.scheme, 'sms');
    expect(find.textContaining('your text message works without data'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    await t.pump();
    expect(fake.calls.length, greaterThanOrEqualTo(2));
    expect(fake.calls.map((c) => c.alertId).toSet().length, 1); // same alert id on every retry
    await t.tap(find.textContaining("I'm safe"));
    await t.pump();
    await t.pump(const Duration(seconds: 4));
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
  });

  test('phone numbers are normalised to +92', () {
    expect(normalisePhone('0300 1234567'), '+923001234567');
    expect(normalisePhone('3001234567'), '+923001234567');
    expect(normalisePhone('+92 300-1234567'), '+923001234567');
    expect(normalisePhone('12345'), isNull);
  });
}
