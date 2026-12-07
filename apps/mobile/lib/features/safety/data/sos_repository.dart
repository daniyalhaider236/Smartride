import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// SOS on the server (Vector 1, FR12-02). One id per alert, made on the phone and reused on every retry, so a retry
/// never creates a second alert; the same id is in the live-tracking link the phone texts itself (Vector 2).
class SosRepository {
  SosRepository(this._api);
  final SmartrideApi _api;

  static String newAlertId() => 'sos-${const Uuid().v4()}';

  /// Public live-tracking link for an alert (served by the backend at /t/{id} for 24 hours).
  static String trackingLink(String alertId) => '${Env.trackingBaseUrl.replaceAll(RegExp(r'/$'), '')}/t/$alertId';

  /// The reporter is safe: resolve the alert and stop texts not yet sent (FR12-03 countdown).
  Future<void> safe(String alertId) async {
    try {
      await _api.getSafetyApi().sosSafe(alertId: alertId);
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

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
