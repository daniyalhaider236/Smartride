import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';

/// Fare negotiation and the simulated wallet (Task-2.6; FR09-01..03). No real money moves.
class FareRepository {
  FareRepository(this._api);
  final SmartrideApi _api;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      throw ApiFailure.from(e);
    }
  }

  /// Opens (or returns) the fare session for an assigned ride, with the baseline shown before any bid.
  Future<FareSession> forRide(String rideId) =>
      _guard(() async => (await _api.getFaresApi().getRideFare(rideId: rideId)).data!.data!);

  Future<FareSession> get(String fareId) =>
      _guard(() async => (await _api.getFaresApi().getFare(fareId: fareId)).data!.data!);

  Future<List<FareSession>> open() => _guard(
      () async => (await _api.getFaresApi().listFares(status: 'open')).data!.data!.toList());

  /// [action] is one of offer, counter, accept, reject, baseline; [amount] is required for offer and counter.
  Future<FareSession> act(String fareId, String action, {int? amount}) =>
      _guard(() async => (await _api.getFaresApi().fareAction(
              fareId: fareId, action: action, fareActionInput: FareActionInput((b) => b..amountPkr = amount)))
          .data!
          .data!);

  Future<Wallet> wallet() => _guard(() async => (await _api.getFaresApi().getWallet()).data!.data!);

  Future<Wallet> settle(String settlementId) =>
      _guard(() async => (await _api.getFaresApi().settleWeek(settlementId: settlementId)).data!.data!);
}

final fareRepositoryProvider = Provider<FareRepository>((ref) => FareRepository(ref.watch(apiProvider)));

/// Open fare sessions for the active role (a driver sees their riders' offers).
final openFaresProvider =
    FutureProvider.autoDispose<List<FareSession>>((ref) => ref.watch(fareRepositoryProvider).open());

final walletProvider = FutureProvider.autoDispose<Wallet>((ref) => ref.watch(fareRepositoryProvider).wallet());
