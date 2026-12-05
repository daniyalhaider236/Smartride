import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Matched trips (contract 0.1.1: /trips) and the development matching trigger (/dev/matching/run, H-5).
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
}

final tripRepositoryProvider = Provider<TripRepository>((ref) => TripRepository(ref.watch(apiProvider)));

final upcomingTripsProvider =
    FutureProvider.autoDispose<List<Trip>>((ref) => ref.watch(tripRepositoryProvider).upcoming());
