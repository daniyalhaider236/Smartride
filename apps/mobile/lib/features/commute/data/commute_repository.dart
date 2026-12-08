import 'package:built_collection/built_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../core/widgets/schedule_fields.dart';

/// What the rider fills in on the commute form.
/// Either the same times every day ([weekdays], [outboundTime], [returnTime]) or a per-day [schedule]
/// (Task-3.12): weekday key -> (pickup, return pickup or null); days not in it are off.
class CommuteDraft {
  CommuteDraft({required this.pickup, required this.dropoff, this.weekdays = const {}, this.outboundTime,
      this.returnTime, this.schedule, required this.startDate});
  final PickedPlace pickup;
  final PickedPlace dropoff;
  final Set<String> weekdays;
  final String? outboundTime;
  final String? returnTime;
  final Map<String, (String, String?)>? schedule;
  final DateTime startDate;
}

/// The commute's times per day, in weekday order. The server always sends `schedule`; older payloads fall back
/// to the same times on every listed weekday.
List<(String, String, String?)> commuteDays(Commute c) => c.schedule != null
    ? [for (final d in c.schedule!) (d.day.name, d.outboundTime, d.returnTime)]
    : [
        for (final k in weekdayKeys)
          if ((c.weekdays ?? BuiltSet<Weekday>()).any((w) => w.name == k) && c.outboundTime != null)
            (k, c.outboundTime!, c.returnTime)
      ];

/// True when the commute's days do not all share the same times.
bool hasPerDayTimes(Commute c) => commuteDays(c).map((d) => '${d.$2}|${d.$3}').toSet().length > 1;

PickedPlace placeOf(Place p) => PickedPlace(p.point.lat, p.point.lng, p.label ?? '');

Place _place(PickedPlace p) => Place((b) => b
  ..point.lat = p.lat
  ..point.lng = p.lng
  ..label = p.label);

/// Rider commutes and daily rides (contract 0.1.1: /commutes, /rides).
class CommuteRepository {
  CommuteRepository(this._api);
  final SmartrideApi _api;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  Future<List<Commute>> list() =>
      _guard(() async => (await _api.getCommutesApi().listCommutes()).data!.data!.toList());

  Future<Commute> save(CommuteDraft d, {String? id}) => _guard(() async {
        final input = $CommuteInput((b) {
          b
            ..pickup.replace(_place(d.pickup))
            ..dropoff.replace(_place(d.dropoff))
            ..startDate = Date(d.startDate.year, d.startDate.month, d.startDate.day);
          final s = d.schedule;
          if (s != null) {
            b.schedule.replace([
              for (final e in s.entries)
                CommuteDay((c) => c
                  ..day = Weekday.valueOf(e.key)
                  ..outboundTime = e.value.$1
                  ..returnTime = e.value.$2)
            ]);
          } else {
            b
              ..weekdays.replace(d.weekdays.map(Weekday.valueOf))
              ..outboundTime = d.outboundTime
              ..returnTime = d.returnTime;
          }
        });
        final api = _api.getCommutesApi();
        final r = id == null
            ? await api.createCommute(commuteInput: input)
            : await api.replaceCommute(commuteId: id, commuteInput: input);
        return r.data!.data!;
      });

  Future<Commute> cancel(String id) =>
      _guard(() async => (await _api.getCommutesApi().cancelCommute(commuteId: id)).data!.data!);

  /// Rides from today through the next [days] days, so a weekday commute shows Monday's ride at the weekend.
  Future<List<RideInstance>> rides({int days = 7}) => _guard(() async {
        final now = DateTime.now();
        final to = now.add(Duration(days: days));
        final r = await _api.getRidesApi().listRides(
            from: Date(now.year, now.month, now.day), to: Date(to.year, to.month, to.day));
        return r.data!.data!.toList();
      });

  Future<RideInstance> choose(String rideId, {required bool travel}) => _guard(() async {
        final api = _api.getRidesApi();
        final r = travel ? await api.confirmRide(rideId: rideId) : await api.skipRide(rideId: rideId);
        return r.data!.data!;
      });

  /// Answer the no-show reminder: "I'm coming" (Task-5.7, FR07).
  Future<RideInstance> imComing(String rideId) => _guard(() async {
        final r = await _api.getRidesApi().confirmComing(rideId: rideId);
        return r.data!.data!;
      });
}

final commuteRepositoryProvider = Provider<CommuteRepository>((ref) => CommuteRepository(ref.watch(apiProvider)));

/// Active commute of the rider, or null. Prototype riders keep one active commute.
final activeCommuteProvider = FutureProvider.autoDispose<Commute?>((ref) async {
  final all = await ref.watch(commuteRepositoryProvider).list();
  final active = all.where((c) => c.status == CommuteStatusEnum.active).toList();
  return active.isEmpty ? null : active.last;
});

/// Rides for today and the next 7 days.
final ridesProvider = FutureProvider.autoDispose<List<RideInstance>>(
    (ref) => ref.watch(commuteRepositoryProvider).rides());
