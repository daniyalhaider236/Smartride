import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:location/location.dart' as gps;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:smartride_api/smartride_api.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/data/commute_repository.dart';
import '../../ratings/data/rating_repository.dart';
import '../../safety/presentation/sos_button.dart';
import '../application/trip_progress.dart';
import '../data/trip_repository.dart';
import 'trip_cards.dart';

const _poll = Duration(seconds: 3); // ADR-0010 proposal: clients poll every 3 s

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// Live trip (Task-4.6) with the driver's progress controls and the completion summary (Task-4.14).
/// The driver's phone shares GPS while this screen is open (Task-4.5, foreground only in the prototype).
class LiveTripScreen extends ConsumerStatefulWidget {
  const LiveTripScreen({super.key, required this.trip, required this.asDriver});
  final Trip trip;
  final bool asDriver;

  static Future<void> open(BuildContext context, Trip trip, {required bool asDriver}) {
    final theme = Theme.of(context);
    return Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => Theme(data: theme, child: LiveTripScreen(trip: trip, asDriver: asDriver))));
  }

  @override
  ConsumerState<LiveTripScreen> createState() => _LiveTripScreenState();
}

class _LiveTripScreenState extends ConsumerState<LiveTripScreen> {
  late Trip _trip = widget.trip;
  VehiclePosition? _pos;
  Timer? _timer;
  MapLibreMapController? _map;
  Circle? _car;
  bool _busy = false;
  bool _simulating = false;
  String? _error;

  // Driver GPS sharing.
  final _gps = gps.Location();
  StreamSubscription<gps.LocationData>? _gpsSub;
  final _deviceId = 'phone-${const Uuid().v4().substring(0, 8)}';
  final _queue = <LocationSample>[];
  int _seq = 0;
  ({double lat, double lng})? _lastFix;
  String? _gpsProblem;

  TripRepository get _repo => ref.read(tripRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(_poll, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final trip = await _repo.get(_trip.id);
      final pos = trip.status == TripStatus.planned ? null : await _repo.position(_trip.id);
      if (!mounted) return;
      setState(() {
        _trip = trip;
        _pos = pos;
        _error = null;
        if (trip.status != TripStatus.inProgress) _simulating = false;
      });
      _syncGps();
      await _flush();
      await _drawCar();
      if (trip.status == TripStatus.completed || trip.status == TripStatus.cancelled) _timer?.cancel();
      if (trip.status == TripStatus.completed) ref.invalidate(pendingRatingsProvider); // FR14: rate it
    } on ApiFailure catch (f) {
      if (mounted) setState(() => _error = f.message);
    }
  }

  // ---- Driver GPS -----------------------------------------------------------------------------------------

  void _syncGps() {
    final want = widget.asDriver && !_simulating && _trip.status == TripStatus.inProgress;
    if (want && _gpsSub == null) {
      _startGps();
    } else if (!want && _gpsSub != null) {
      _gpsSub!.cancel();
      _gpsSub = null;
    }
  }

  Future<void> _startGps() async {
    _gpsSub = const Stream<gps.LocationData>.empty().listen((_) {}); // placeholder so we start only once
    try {
      if (!await _gps.serviceEnabled() && !await _gps.requestService()) {
        return _gpsOff('Location is turned off, so riders cannot see your car.');
      }
      var perm = await _gps.hasPermission();
      if (perm == gps.PermissionStatus.denied) perm = await _gps.requestPermission();
      if (perm != gps.PermissionStatus.granted && perm != gps.PermissionStatus.grantedLimited) {
        return _gpsOff('Allow location so riders can see your car.');
      }
      await _gps.changeSettings(accuracy: gps.LocationAccuracy.high, interval: 3000, distanceFilter: 5);
      await _gpsSub?.cancel();
      _gpsSub = _gps.onLocationChanged.listen(_onFix);
      if (mounted) setState(() => _gpsProblem = null);
    } catch (_) {
      _gpsOff('Could not start location sharing.');
    }
  }

  void _gpsOff(String why) {
    if (mounted) setState(() => _gpsProblem = why);
  }

  void _onFix(gps.LocationData d) {
    _lastFix = (lat: d.latitude, lng: d.longitude);
    final t = d.time == null ? DateTime.now() : DateTime.fromMillisecondsSinceEpoch(d.time!.toInt());
    _queue.add(LocationSample((b) => b
      ..seq = _seq++
      ..eventTime = t.toUtc()
      ..lat = d.latitude
      ..lng = d.longitude
      ..accuracyM = d.accuracy == null ? null : math.max(0, d.accuracy!)
      ..speedMps = d.speed == null || d.speed! < 0 ? null : d.speed
      ..headingDeg = d.heading == null || d.heading! < 0 || d.heading! > 360 ? null : d.heading));
    if (_queue.length > 500) _queue.removeRange(0, _queue.length - 500);
  }

  /// Sends queued samples; on failure they stay queued and go with the next poll (offline flush).
  Future<void> _flush() async {
    if (_queue.isEmpty || _trip.status != TripStatus.inProgress) return;
    final batch = List<LocationSample>.of(_queue);
    try {
      await _repo.uploadLocations(_trip.id, _deviceId, batch);
      _queue.removeRange(0, batch.length);
    } on ApiFailure catch (_) {/* retried next poll */}
  }

  // ---- Map ------------------------------------------------------------------------------------------------

  Future<void> _onStyle() async {
    final m = _map;
    if (m == null) return;
    final c = AppColors.of(context);
    final pts = <LatLng>[];
    for (final x in _trip.members) {
      final p = LatLng(x.pickup.point.lat.toDouble(), x.pickup.point.lng.toDouble());
      final d = LatLng(x.dropoff.point.lat.toDouble(), x.dropoff.point.lng.toDouble());
      pts.addAll([p, d]);
      await m.addCircle(CircleOptions(geometry: p, circleRadius: 8, circleColor: _hex(c.primary),
          circleStrokeWidth: 2, circleStrokeColor: '#ffffff'));
      await m.addCircle(CircleOptions(geometry: d, circleRadius: 8, circleColor: _hex(c.successText),
          circleStrokeWidth: 2, circleStrokeColor: '#ffffff'));
    }
    if (pts.isNotEmpty) {
      final lats = pts.map((p) => p.latitude), lngs = pts.map((p) => p.longitude);
      final sw = LatLng(lats.reduce(math.min) - 0.004, lngs.reduce(math.min) - 0.004);
      final ne = LatLng(lats.reduce(math.max) + 0.004, lngs.reduce(math.max) + 0.004);
      await m.moveCamera(CameraUpdate.newLatLngBounds(LatLngBounds(southwest: sw, northeast: ne),
          left: 40, top: 40, right: 40, bottom: 40));
    }
    await _drawCar();
  }

  Future<void> _drawCar() async {
    final m = _map, p = _pos;
    if (m == null || p == null) return;
    final at = LatLng(p.lat, p.lng);
    if (_car == null) {
      final c = AppColors.of(context);
      _car = await m.addCircle(CircleOptions(geometry: at, circleRadius: 11, circleColor: _hex(c.text),
          circleStrokeWidth: 4, circleStrokeColor: '#ffffff'));
    } else {
      await m.updateCircle(_car!, CircleOptions(geometry: at));
    }
  }

  // ---- Actions --------------------------------------------------------------------------------------------

  Future<void> _act(Future<Trip> Function() f) async {
    setState(() => _busy = true);
    try {
      final trip = await f();
      if (!mounted) return;
      setState(() => _trip = trip);
      _syncGps();
      if (trip.status == TripStatus.completed) {
        ref.invalidate(upcomingTripsProvider);
        ref.invalidate(ridesProvider);
        ref.invalidate(pendingRatingsProvider);
      }
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _simulate() async {
    setState(() => _simulating = true);
    _gpsSub?.cancel();
    _gpsSub = null;
    _car = null;
    await _map?.clearCircles();
    await _act(() => _repo.simulate(_trip.id));
    await _onStyle();
    _timer?.cancel();
    _timer = Timer.periodic(_poll, (_) => _refresh());
  }

  // ---- UI -------------------------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final done = _trip.status == TripStatus.completed;
    return Scaffold(
      appBar: AppBar(title: Text(legLabel(_trip.leg))),
      body: Column(children: [
        Expanded(
          child: Stack(children: [
            MapLibreMap(
              styleString: Env.mapStyleUrl,
              initialCameraPosition: const CameraPosition(target: LatLng(31.5204, 74.3587), zoom: 11.5),
              compassEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              onMapCreated: (m) => _map = m,
              onStyleLoadedCallback: _onStyle,
            ),
            Positioned(
              left: Tokens.spaceLg,
              right: Tokens.spaceLg,
              top: Tokens.spaceLg,
              child: _Banner(
                text: widget.asDriver ? driverHeadline(_trip) : riderHeadline(_trip),
                note: _error ?? _gpsProblem ?? _signalNote(),
                warn: _error != null || _gpsProblem != null,
              ),
            ),
          ]),
        ),
        Material(
          color: c.card,
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Tokens.spaceXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: done
                      ? _summary(t)
                      : _trip.status == TripStatus.inProgress
                          ? [..._sos(), ...(widget.asDriver ? _driverPanel(t, c) : _riderPanel(t))]
                          : widget.asDriver
                              ? _driverPanel(t, c)
                              : _riderPanel(t),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  /// SOS while the trip is under way; location is this phone's last fix (driver) or the car's position (rider).
  List<Widget> _sos() => [
        SosHoldButton(
          tripId: _trip.id,
          locate: () => _lastFix ?? (_pos == null ? null : (lat: _pos!.lat, lng: _pos!.lng)),
        ),
        const SizedBox(height: Tokens.spaceLg),
      ];

  String? _signalNote() {
    final p = _pos;
    if (_trip.status != TripStatus.inProgress) return null;
    if (p == null) return 'Waiting for the car\'s location…';
    if (isStale(p, DateTime.now())) return 'Location signal is weak; last seen over a minute ago.';
    return _simulating ? 'Simulated driver (development)' : null;
  }

  List<Widget> _riderPanel(TextTheme t) {
    final me = _trip.members.isEmpty ? null : _trip.members.first;
    return [
      Text('${_trip.driver.firstName} · ${vehicleLine(_trip.driver.vehicle)}', style: t.titleMedium),
      Text(_trip.driver.vehicle.plate, style: t.bodySmall),
      if (me != null) ...[
        const SizedBox(height: Tokens.spaceMd),
        Text('Pickup ${me.plannedPickupTime ?? ''} at ${me.pickup.label ?? 'your pickup point'}', style: t.bodyMedium),
        Text('Drop-off at ${me.dropoff.label ?? 'your destination'}', style: t.bodySmall),
      ],
      ..._devSimulate(),
    ];
  }

  List<Widget> _driverPanel(TextTheme t, TokenColors c) {
    final planned = _trip.status == TripStatus.planned;
    return [
      if (planned) ...[
        Text('${_trip.members.length} rider${_trip.members.length == 1 ? '' : 's'} to pick up', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(label: 'Start trip', icon: Icons.play_arrow, height: Tokens.sizeButtonDriverPrimary,
            loading: _busy, onPressed: _busy ? null : () => _act(() => _repo.start(_trip.id))),
      ],
      for (final m in _trip.members) ...[
        Row(children: [
          CircleAvatar(radius: Tokens.sizeIcon * 0.6, backgroundColor: c.primary,
              child: Text('${m.order}', style: t.labelLarge!.copyWith(color: c.onPrimary))),
          const SizedBox(width: Tokens.spaceMd),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.firstName, style: t.titleMedium),
              Text('${memberStatusLabel(m.status)} · ${m.pickup.label ?? 'Pickup'} → ${m.dropoff.label ?? 'Drop-off'}',
                  style: t.bodySmall),
            ]),
          ),
        ]),
        if (!planned && !_simulating && nextStep(m) != null) ...[
          const SizedBox(height: Tokens.spaceSm),
          AppButton(
              label: nextStep(m)!.label,
              variant: AppButtonVariant.secondary,
              height: Tokens.sizeButtonSecondary,
              onPressed: _busy ? null : () => _act(() => _repo.markMember(_trip.id, m.id, nextStep(m)!.action))),
        ],
        const SizedBox(height: Tokens.spaceLg),
      ],
      if (!planned && !_simulating)
        AppButton(label: 'Complete trip', icon: Icons.flag, height: Tokens.sizeButtonDriverPrimary,
            loading: _busy, onPressed: _busy || !canComplete(_trip) ? null : _confirmComplete),
      if (!planned && !_simulating && !canComplete(_trip))
        Padding(
          padding: const EdgeInsets.only(top: Tokens.spaceSm),
          child: Text('Drop off everyone on board before completing.', style: t.bodySmall),
        ),
      ..._devSimulate(),
    ];
  }

  Future<void> _confirmComplete() async {
    final waiting = _trip.members.where((m) => m.status == MemberStatus.waiting ||
        m.status == MemberStatus.driverArrived).length;
    if (waiting > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: const Text('Complete the trip?'),
          content: Text('$waiting rider${waiting == 1 ? ' has' : 's have'} not been picked up and will be marked missed.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Go back')),
            TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Complete')),
          ],
        ),
      );
      if (ok != true) return;
    }
    await _act(() => _repo.complete(_trip.id));
  }

  List<Widget> _devSimulate() {
    if (!kDebugMode || _trip.status == TripStatus.cancelled) return const [];
    return [
      const SizedBox(height: Tokens.spaceLg),
      AppButton(
          label: _simulating ? 'Simulated driver is driving…' : 'Simulate driver (dev)',
          icon: Icons.smart_toy_outlined,
          variant: AppButtonVariant.secondary,
          height: Tokens.sizeButtonSecondary,
          onPressed: _busy || _simulating ? null : _simulate),
    ];
  }

  List<Widget> _summary(TextTheme t) {
    final at = _trip.completedAt?.toLocal();
    final time = at == null ? '' : TimeOfDay.fromDateTime(at).format(context);
    final took = tripDuration(_trip);
    return [
      Text(widget.asDriver ? 'Trip complete' : "You've arrived", style: t.headlineSmall),
      const SizedBox(height: Tokens.spaceSm),
      Text([if (time.isNotEmpty) 'Finished at $time', if (took.isNotEmpty) 'took $took'].join(', '),
          style: t.bodyMedium),
      if (widget.asDriver) Text(completionSummary(_trip), style: t.bodyMedium)
      else Text('Rode with ${_trip.driver.firstName} · ${_trip.driver.vehicle.plate}', style: t.bodyMedium),
      const SizedBox(height: Tokens.spaceLg),
      AppButton(label: 'Done', icon: Icons.check, onPressed: () => Navigator.of(context).pop()),
      ..._devSimulate(),
    ];
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.note, this.warn = false});
  final String text;
  final String? note;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(text, style: t.titleMedium),
          if (note != null)
            Text(note!, style: t.bodySmall!.copyWith(color: warn ? c.warningText : c.textMuted)),
        ]),
      ),
    );
  }
}
