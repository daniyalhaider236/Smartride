import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/network/api_failure.dart';
import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/tracking/background_service.dart';
import 'package:smartride/features/tracking/battery_setup_screen.dart';
import 'package:smartride/features/tracking/driver_tracker.dart';

class FakeGps implements FixSource {
  FakeGps({this.problem});
  final String? problem;
  final ctl = StreamController<Fix>.broadcast();

  @override
  Future<String?> prepare() async => problem;

  @override
  Stream<Fix> fixes() => ctl.stream;

  void fix(double lat, double lng) =>
      ctl.add((lat: lat, lng: lng, time: DateTime.utc(2026, 12, 9, 3), accuracy: 5, speed: -1, heading: 400));
}

class FakeKeepAlive implements TripKeepAlive {
  bool running = false;

  @override
  Future<bool> start() async => running = true;

  @override
  Future<void> stop() async => running = false;
}

class FakeDevice implements DeviceSettings {
  bool exempt = false;
  bool notes = true;
  int autostartOpened = 0;

  @override
  Future<bool> get ignoringBatteryOptimizations async => exempt;

  @override
  Future<bool> requestBatteryExemption() async => exempt = true;

  @override
  Future<bool> get notificationsAllowed async => notes;

  @override
  Future<bool> requestNotifications() async => notes = true;

  @override
  Future<String> manufacturer() async => 'xiaomi';

  @override
  Future<void> openAutostartSettings() async => autostartOpened++;
}

void main() {
  group('DriverTracker', () {
    late FakeGps gps;
    late FakeKeepAlive keep;
    late List<List<LocationSample>> sent;
    ApiFailure? failWith;

    DriverTracker make() => DriverTracker(
          source: gps,
          keepAlive: keep,
          flushEvery: const Duration(hours: 1), // tests flush by hand
          uploader: (trip, device, samples) async {
            if (failWith != null) throw failWith!;
            sent.add(samples);
          },
        );

    setUp(() {
      gps = FakeGps();
      keep = FakeKeepAlive();
      sent = [];
      failWith = null;
    });

    test('starts the background service and uploads fixes in order', () async {
      final t = make();
      await t.start('trip-1');
      expect(t.active, isTrue);
      expect(keep.running, isTrue);
      gps.fix(31.45, 74.35);
      gps.fix(31.46, 74.36);
      await Future<void>.delayed(Duration.zero);
      expect(t.lastFix, (lat: 31.46, lng: 74.36));
      await t.flush();
      expect(sent.single.map((s) => s.seq), [0, 1]);
      expect(sent.single.first.speedMps, isNull); // negative speed dropped
      expect(sent.single.first.headingDeg, isNull); // out-of-range heading dropped
      expect(t.queued, 0);
      await t.stop();
      expect(keep.running, isFalse);
    });

    test('keeps fixes queued while offline and sends them later', () async {
      final t = make();
      await t.start('trip-1');
      gps.fix(31.45, 74.35);
      await Future<void>.delayed(Duration.zero);
      failWith = const ApiFailure('NETWORK', 'offline');
      await t.flush();
      expect(t.queued, 1);
      expect(t.active, isTrue);
      failWith = null;
      gps.fix(31.46, 74.36);
      await Future<void>.delayed(Duration.zero);
      await t.flush();
      expect(sent.single.map((s) => s.seq), [0, 1]);
    });

    test('stops when the server says the trip is over', () async {
      final t = make();
      await t.start('trip-1');
      gps.fix(31.45, 74.35);
      await Future<void>.delayed(Duration.zero);
      failWith = const ApiFailure('INVALID_STATE_TRANSITION', 'trip completed');
      await t.flush();
      expect(t.active, isFalse);
      expect(keep.running, isFalse);
    });

    test('reports why GPS could not start and starts no service', () async {
      gps = FakeGps(problem: 'Allow location so riders can see your car.');
      final t = make();
      await t.start('trip-1');
      expect(t.active, isFalse);
      expect(t.problem, contains('Allow location'));
      expect(keep.running, isFalse);
    });
  });

  testWidgets('battery screen asks for the exemption and links to the maker settings', (t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    final device = FakeDevice();
    await t.pumpWidget(ProviderScope(
      overrides: [deviceSettingsProvider.overrideWithValue(device)],
      child: MaterialApp(theme: AppTheme.light(), home: const BatterySetupScreen()),
    ));
    await t.pumpAndSettle();
    expect(find.text('Battery optimisation'), findsOneWidget);
    expect(find.text('Auto-start and background activity'), findsOneWidget);
    await t.tap(find.text('Allow'));
    await t.pumpAndSettle();
    expect(device.exempt, isTrue);
    expect(find.text('SmartRide may run in the background.'), findsOneWidget);
    await t.tap(find.text('Open phone settings'));
    await t.pumpAndSettle();
    expect(device.autostartOpened, 1);
  });
}
