import 'package:built_collection/built_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Two-way ride ratings (Task-5.9; FR14-01, UC14).
class RatingRepository {
  RatingRepository(this._api);
  final SmartrideApi _api;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  /// Completed rides of the last week still waiting for the caller's rating.
  Future<List<PendingRating>> pending() =>
      _guard(() async => (await _api.getRatingsApi().listPendingRatings()).data!.data!.toList());

  Future<Rating> rate(String rideId, int stars, List<String> tags) => _guard(() async => (await _api
          .getRatingsApi()
          .rateRide(ratingInput: RatingInput((b) => b
            ..rideId = rideId
            ..stars = stars
            ..tags = ListBuilder<String>(tags))))
      .data!
      .data!);
}

final ratingRepositoryProvider = Provider<RatingRepository>((ref) => RatingRepository(ref.watch(apiProvider)));

final pendingRatingsProvider =
    FutureProvider.autoDispose<List<PendingRating>>((ref) => ref.watch(ratingRepositoryProvider).pending());
