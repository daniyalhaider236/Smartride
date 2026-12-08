import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:location/location.dart' as gps;
import 'package:smartride_api/smartride_api.dart';
import 'package:uuid/uuid.dart';

import '../../core/network/api_failure.dart';
import '../trips/data/trip_repository.dart';
import 'background_service.dart';

/// One GPS reading.
typedef Fix = ({double lat, double lng, DateTime time, double? accuracy, double? speed, double? heading});

/// Where fixes come from; returns null with a reason the driver can act on when GPS cannot start.
abstract class FixSource {
  Future<String?> prepare();
  Stream<Fix> fixes();
}

/// The phone's GPS at high accuracy, every 3 s or 5 m.
class DeviceGps implements FixSource {
  final _gps = gps.Location();

  @override
  Future<String?> prepare() async {
    if (!await _gps.serviceEnabled() && !await _gps.requestService()) {
      return 'Location is turned off, so riders cannot see your car.';
    }
    var perm = await _gps.hasPermission();
    if (perm == gps.PermissionStatus.denied) perm = await _gps.requestPermission();
    if (perm != gps.PermissionStatus.granted && perm != gps.PermissionStatus.grantedLimited) {
      return 'Allow location so riders can see your car.';
    }
    await _gps.changeSettings(accuracy: gps.LocationAccuracy.high, interval: 3000, distanceFilter: 5);
    return null;
  }

  @override
  Stream<Fix> fixes() => _gps.onLocationChanged.map((d) => (
        lat: d.latitude,
        lng: d.longitude,
        time: d.time == null ? DateTime.now() : DateTime.fromMillisecondsSinceEpoch(d.time!.toInt()),
        accuracy: d.accuracy,
        speed: d.speed,
        heading: d.heading,
      ));
}

/// Shares the driver's GPS for one trip, whether or not the trip screen is open (ADR-0003 §2.2, Task-4.5).
///
/// Fixes are queued with a rising sequence number and uploaded every 3 s; a failed upload keeps them queued
/// (at most [maxQueue], oldest dropped). The foreground service keeps the app alive in the background. An
/// upload the server refuses because the trip is over or not ours ends tracking.
class DriverTracker extends ChangeNotifier {
  DriverTracker({required this.uploader, FixSource? source, TripKeepAlive? keepAlive, this.flushEvery = _flush})
      : _source = source ?? DeviceGps(),
        _keepAlive = keepAlive ?? ForegroundKeepAlive();

  static const _flush = Duration(seconds: 3);
  static const maxQueue = 500;
  static const _finalCodes = {'INVALID_STATE_TRANSITION', 'FORBIDDEN', 'NOT_FOUND'};

  final Future<void> Function(String tripId, String deviceId, List<LocationSample> samples) uploader;
  final FixSource _source;
  final TripKeepAlive _keepAlive;
  final Duration flushEvery;
  final deviceId = 'phone-${const Uuid().v4().substring(0, 8)}';

  String? _tripId;
  StreamSubscription<Fix>? _sub;
  Timer? _timer;
  bool _uploading = false;
  int _seq = 0;
  final _queue = <LocationSample>[];
  ({double lat, double lng})? _lastFix;
  String? _problem;
  bool _background = false;

  String? get tripId => _tripId;
  bool get active => _tripId != null;
  ({double lat, double lng})? get lastFix => _lastFix;
  String? get problem => _problem;
  int get queued => _queue.length;

  /// True when the foreground service is running, so sharing continues with the app in the background.
  bool get inBackgroundMode => _background;

  Future<void> start(String tripId) async {
    if (_tripId == tripId) return;
    await stop();
    _tripId = tripId;
    _problem = await _source.prepare();
    if (_tripId != tripId) return; // stopped meanwhile
    if (_problem != null) {
      _tripId = null;
      notifyListeners();
      return;
    }
    _background = await _keepAlive.start().catchError((_) => false);
    _sub = _source.fixes().listen(_onFix, onError: (_) {});
    _timer = Timer.periodic(flushEvery, (_) => flush());
    notifyListeners();
  }

  Future<void> stop() async {
    final was = _tripId != null || _sub != null;
    _tripId = null;
    await _sub?.cancel();
    _sub = null;
    _timer?.cancel();
    _timer = null;
    _queue.clear();
    if (_background) {
      _background = false;
      await _keepAlive.stop().catchError((_) {});
    }
    if (was) notifyListeners();
  }

  void _onFix(Fix f) {
    _lastFix = (lat: f.lat, lng: f.lng);
    _queue.add(LocationSample((b) => b
      ..seq = _seq++
      ..eventTime = f.time.toUtc()
      ..lat = f.lat
      ..lng = f.lng
      ..accuracyM = f.accuracy == null ? null : math.max(0, f.accuracy!)
      ..speedMps = f.speed == null || f.speed! < 0 ? null : f.speed
      ..headingDeg = f.heading == null || f.heading! < 0 || f.heading! > 360 ? null : f.heading));
    if (_queue.length > maxQueue) _queue.removeRange(0, _queue.length - maxQueue);
  }

  /// Sends what is queued. Called on the timer; tests call it directly.
  Future<void> flush() async {
    final trip = _tripId;
    if (trip == null || _queue.isEmpty || _uploading) return;
    _uploading = true;
    final batch = List<LocationSample>.of(_queue);
    try {
      await uploader(trip, deviceId, batch);
      if (_tripId == trip) _queue.removeRange(0, math.min(batch.length, _queue.length));
    } on ApiFailure catch (f) {
      if (_finalCodes.contains(f.code) && _tripId == trip) await stop(); // trip over or not ours
    } finally {
      _uploading = false;
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}

/// The app's one tracker; it outlives the trip screen.
final driverTrackerProvider = ChangeNotifierProvider<DriverTracker>(
    (ref) => DriverTracker(uploader: (t, d, s) => ref.read(tripRepositoryProvider).uploadLocations(t, d, s)));
