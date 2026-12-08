import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Matched trips, trip progress and live position (contract 0.1.2: /trips, ADR-0010 proposal: polling),
/// plus the development triggers: matching (/dev/matching/run, H-5) and the simulated driver (H-8).
class TripRepository {
  TripRepository(this._api);
  final SmartrideApi _api;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  /// Upcoming trips for the caller's active role (driver: trips they drive; rider: trips they ride).
  Future<List<Trip>> upcoming() =>
      _guard(() async => (await _api.getTripsApi().listTrips()).data!.data!.toList());

  /// Runs the matcher for each of the next [days] days; returns riders newly placed.
  Future<int> runMatchingAhead({int days = 7}) => _guard(() async {
        var placed = 0;
        final now = DateTime.now();
        for (var i = 0; i <= days; i++) {
          final d = now.add(Duration(days: i));
          final r = await _api.getDevApi().runMatchingNow(
              matchingRunRequest: MatchingRunRequest((b) => b..serviceDate = Date(d.year, d.month, d.day)));
          placed += r.data!.data!.ridersAssigned;
        }
        return placed;
      });

  Future<Trip> get(String id) => _guard(() async => (await _api.getTripsApi().getTrip(tripId: id)).data!.data!);

  /// Latest vehicle position, or null before the driver has shared one.
  Future<VehiclePosition?> position(String id) =>
      _guard(() async => (await _api.getTripsApi().getTripPosition(tripId: id)).data!.data);

  Future<Trip> start(String id) => _guard(() async => (await _api.getTripsApi().startTrip(tripId: id)).data!.data!);

  /// "I'm on my way": the trip is not handed to a backup driver (FR08-01).
  Future<Trip> onMyWay(String id) =>
      _guard(() async => (await _api.getTripsApi().confirmOnMyWay(tripId: id)).data!.data!);

  /// Open backup and surge requests for this driver (FR08-02/03).
  Future<List<ReassignmentOffer>> offers() =>
      _guard(() async => (await _api.getTripsApi().listReassignmentOffers()).data!.data!.toList());

  Future<ReassignmentOffer> acceptOffer(String id) =>
      _guard(() async => (await _api.getTripsApi().acceptReassignmentOffer(offerId: id)).data!.data!);

  Future<ReassignmentOffer> declineOffer(String id) =>
      _guard(() async => (await _api.getTripsApi().declineReassignmentOffer(offerId: id)).data!.data!);

  Future<Trip> complete(String id) =>
      _guard(() async => (await _api.getTripsApi().completeTrip(tripId: id)).data!.data!);

  /// [action] is one of arrived, onboard, dropped_off.
  Future<Trip> markMember(String tripId, String memberId, String action) => _guard(() async =>
      (await _api.getTripsApi().updateTripMember(tripId: tripId, memberId: memberId, action: action)).data!.data!);

  Future<void> uploadLocations(String tripId, String deviceId, List<LocationSample> samples) => _guard(() async {
        await _api.getTripsApi().uploadLocations(
            tripId: tripId,
            locationBatch: LocationBatch((b) => b
              ..deviceId = deviceId
              ..samples.replace(samples)));
      });

  /// Development only: a simulated driver drives this trip (resets it first if it already ran).
  Future<Trip> simulate(String id, {int seconds = 90}) => _guard(() async => (await _api
          .getDevApi()
          .simulateTrip(tripId: id, simulateRequest: SimulateRequest((b) => b..durationS = seconds)))
      .data!
      .data!);
}

final tripRepositoryProvider = Provider<TripRepository>((ref) => TripRepository(ref.watch(apiProvider)));

final upcomingTripsProvider =
    FutureProvider.autoDispose<List<Trip>>((ref) => ref.watch(tripRepositoryProvider).upcoming());

final reassignmentOffersProvider =
    FutureProvider.autoDispose<List<ReassignmentOffer>>((ref) => ref.watch(tripRepositoryProvider).offers());
