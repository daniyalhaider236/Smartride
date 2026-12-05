import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/location_picker.dart';

/// What the driver fills in on the availability form.
class AvailabilityDraft {
  AvailabilityDraft({required this.origin, required this.destination, required this.weekdays,
      required this.outbound, this.ret, required this.seats, this.isActive = true});
  final PickedPlace origin;
  final PickedPlace destination;
  final Set<String> weekdays;
  final (String, String) outbound;
  final (String, String)? ret;
  final int seats;
  final bool isActive;

  factory AvailabilityDraft.of(Availability a, {bool? isActive}) => AvailabilityDraft(
        origin: PickedPlace(a.origin.point.lat, a.origin.point.lng, a.origin.label ?? ''),
        destination: PickedPlace(a.destination.point.lat, a.destination.point.lng, a.destination.label ?? ''),
        weekdays: a.weekdays.map((d) => d.name).toSet(),
        outbound: (a.outboundWindow.start, a.outboundWindow.end),
        ret: a.returnWindow == null ? null : (a.returnWindow!.start, a.returnWindow!.end),
        seats: a.seats,
        isActive: isActive ?? a.isActive ?? true,
      );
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
        ..weekdays.replace(d.weekdays.map(Weekday.valueOf))
        ..outboundWindow.start = d.outbound.$1
        ..outboundWindow.end = d.outbound.$2
        ..seats = d.seats
        ..isActive = d.isActive;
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
