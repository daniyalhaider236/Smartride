import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/safety/data/sos_repository.dart';
import 'package:smartride/features/safety/presentation/sos_button.dart';

class _FakeSos implements SosRepository {
  final calls = <({String alertId, String? tripId, double? lat})>[];

  @override
  Future<SosAlert> raise({required String alertId, String? tripId, double? lat, double? lng}) async {
    calls.add((alertId: alertId, tripId: tripId, lat: lat));
    return standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000001', 'type': 'SOS', 'status': 'NEW',
      'created_at': '2026-12-07T03:00:00Z', 'notified': false,
      if (lat != null) 'location': {'lat': lat, 'lng': lng},
    }, specifiedType: const FullType(SosAlert)) as SosAlert;
  }
}

Widget _host(_FakeSos fake) => ProviderScope(
      overrides: [sosRepositoryProvider.overrideWithValue(fake)],
      child: MaterialApp(
        theme: AppTheme.rider(),
        home: Scaffold(body: Center(child: SosHoldButton(tripId: 't1', locate: () => (lat: 31.5, lng: 74.3)))),
      ),
    );

void main() {
  testWidgets('a short press does not raise an alert', (t) async {
    final fake = _FakeSos();
    await t.pumpWidget(_host(fake));
    final g = await t.startGesture(t.getCenter(find.byType(SosHoldButton)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('Keep holding…'), findsOneWidget);
    await g.up();
    await t.pumpAndSettle();
    expect(fake.calls, isEmpty);
  });

  testWidgets('holding for two seconds saves one alert with trip and location', (t) async {
    final fake = _FakeSos();
    await t.pumpWidget(_host(fake));
    final g = await t.startGesture(t.getCenter(find.byType(SosHoldButton)));
    await t.pump();
    for (var i = 0; i < 25; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await g.up();
    await t.pump(const Duration(milliseconds: 300)); // dialog opens; the button's spinner keeps running behind it
    await t.pump(const Duration(milliseconds: 300));
    expect(fake.calls.length, 1);
    expect(fake.calls.single.tripId, 't1');
    expect(fake.calls.single.lat, 31.5);
    expect(find.text('SOS alert saved'), findsOneWidget);
    expect(find.textContaining('nobody is notified automatically'), findsOneWidget);
  });
}
