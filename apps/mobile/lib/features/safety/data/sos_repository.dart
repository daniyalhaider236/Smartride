import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Saves an SOS alert (Phase F3). One id per alert, reused on every retry, so a retry never creates a second alert.
class SosRepository {
  SosRepository(this._api);
  final SmartrideApi _api;

  static String newAlertId() => 'sos-${const Uuid().v4()}';

  Future<SosAlert> raise({required String alertId, String? tripId, double? lat, double? lng}) async {
    try {
      final r = await _api.getSafetyApi().raiseSos(
          sosRequest: SosRequest((b) => b
            ..clientEventId = alertId
            ..tripId = tripId
            ..lat = lat
            ..lng = lng
            ..eventTime = DateTime.now().toUtc()));
      return r.data!.data!;
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }
}

final sosRepositoryProvider = Provider<SosRepository>((ref) => SosRepository(ref.watch(apiProvider)));
