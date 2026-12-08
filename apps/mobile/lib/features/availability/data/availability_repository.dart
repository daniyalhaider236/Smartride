import 'package:built_collection/built_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../core/widgets/schedule_fields.dart';

/// A day's windows: (leave earliest, leave latest), and the return window or null.
typedef DayWindows = ((String, String), (String, String)?);

DayWindows _windows(TimeWindow o, TimeWindow? r) => ((o.start, o.end), r == null ? null : (r.start, r.end));

/// The driver's windows per day, in weekday order. The server always sends `schedule`; older payloads fall back
/// to the same windows on every listed weekday.
List<(String, DayWindows)> availabilityDays(Availability a) => a.schedule != null
    ? [for (final d in a.schedule!) (d.day.name, _windows(d.outboundWindow, d.returnWindow))]
    : [
        for (final k in weekdayKeys)
          if ((a.weekdays ?? BuiltSet<Weekday>()).any((w) => w.name == k) && a.outboundWindow != null)
            (k, _windows(a.outboundWindow!, a.returnWindow))
      ];

/// True when the driver's days do not all share the same windows.
bool hasPerDayWindows(Availability a) => availabilityDays(a).map((d) => '${d.$2}').toSet().length > 1;

/// What the driver fills in on the availability form: the same windows every day ([weekdays], [outbound],
/// [ret]) or a per-day [schedule] (Task-3.12); days not in the schedule are off.
class AvailabilityDraft {
  AvailabilityDraft({required this.origin, required this.destination, this.weekdays = const {},
      this.outbound, this.ret, this.schedule, required this.seats, this.isActive = true});
  final PickedPlace origin;
  final PickedPlace destination;
  final Set<String> weekdays;
  final (String, String)? outbound;
  final (String, String)? ret;
  final Map<String, DayWindows>? schedule;
  final int seats;
  final bool isActive;

  /// The saved availability as a draft, keeping per-day windows when it has them.
  factory AvailabilityDraft.of(Availability a, {bool? isActive}) {
    final days = availabilityDays(a);
    final perDay = hasPerDayWindows(a);
    return AvailabilityDraft(
      origin: PickedPlace(a.origin.point.lat, a.origin.point.lng, a.origin.label ?? ''),
      destination: PickedPlace(a.destination.point.lat, a.destination.point.lng, a.destination.label ?? ''),
      weekdays: days.map((d) => d.$1).toSet(),
      outbound: days.isEmpty ? null : days.first.$2.$1,
      ret: days.isEmpty ? null : days.first.$2.$2,
      schedule: perDay ? {for (final d in days) d.$1: d.$2} : null,
      seats: a.seats,
      isActive: isActive ?? a.isActive ?? true,
    );
  }
}

/// Driver weekly availability (contract 0.1.1: /driver/availability).
class AvailabilityRepository {
  AvailabilityRepository(this._api);
  final SmartrideApi _api;

  /// Null when the driver has not set availability yet.
  Future<Availability?> get() async {
    try {
      return (await _api.getAvailabilityApi().getAvailability()).data!.data;
    } catch (e) {
      final f = ApiFailure.from(e);
      if (f.code == 'NOT_FOUND') return null;
      throw f;
    }
  }

  Future<Availability> save(AvailabilityDraft d) async {
    Place place(PickedPlace p) => Place((b) => b
      ..point.lat = p.lat
      ..point.lng = p.lng
      ..label = p.label);
    final input = $AvailabilityInput((b) {
      b
        ..origin.replace(place(d.origin))
        ..destination.replace(place(d.destination))
        ..seats = d.seats
        ..isActive = d.isActive;
      final s = d.schedule;
      if (s != null) {
        b.schedule.replace([
          for (final e in s.entries)
            AvailabilityDay((x) {
              x
                ..day = Weekday.valueOf(e.key)
                ..outboundWindow.start = e.value.$1.$1
                ..outboundWindow.end = e.value.$1.$2;
              if (e.value.$2 case final r?) {
                x.returnWindow
                  ..start = r.$1
                  ..end = r.$2;
              }
            })
        ]);
        return;
      }
      b
        ..weekdays.replace(d.weekdays.map(Weekday.valueOf))
        ..outboundWindow.start = d.outbound!.$1
        ..outboundWindow.end = d.outbound!.$2;
      if (d.ret != null) {
        b.returnWindow
          ..start = d.ret!.$1
          ..end = d.ret!.$2;
      }
    });
    try {
      return (await _api.getAvailabilityApi().setAvailability(availabilityInput: input)).data!.data!;
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}

final availabilityRepositoryProvider =
    Provider<AvailabilityRepository>((ref) => AvailabilityRepository(ref.watch(apiProvider)));

final availabilityProvider =
    FutureProvider.autoDispose<Availability?>((ref) => ref.watch(availabilityRepositoryProvider).get());
