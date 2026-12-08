import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/trips/data/trip_repository.dart';
import 'package:smartride/features/trips/presentation/reassignment_cards.dart';

Trip _trip() => standardSerializers.deserialize({
      'id': 't1', 'service_date': '2026-12-13', 'leg': 'outbound', 'status': 'planned', 'route_check': true,
      'driver': {'first_name': 'Bilal', 'vehicle': {'make_model': 'Suzuki Cultus', 'plate': 'LEA-1', 'seats': 4}},
      'members': [
        {'id': 'm2', 'first_name': 'Sara', 'order': 2, 'planned_pickup_time': '07:50', 'status': 'waiting',
         'pickup': {'point': {'lat': 31.4, 'lng': 74.3}}, 'dropoff': {'point': {'lat': 31.4, 'lng': 74.2}}},
        {'id': 'm1', 'first_name': 'Ayesha', 'order': 1, 'planned_pickup_time': '07:45', 'status': 'waiting',
         'pickup': {'point': {'lat': 31.4, 'lng': 74.3}}, 'dropoff': {'point': {'lat': 31.4, 'lng': 74.2}}},
      ],
    }, specifiedType: const FullType(Trip)) as Trip;

ReassignmentOffer _offer(String tier) => standardSerializers.deserialize({
      'id': 'o1', 'trip_id': 't1', 'tier': tier, 'leg': 'outbound', 'service_date': '2026-12-13',
      'pickup_time': '07:45', 'riders': 2, 'distance_km': 3.4, 'status': 'open',
    }, specifiedType: const FullType(ReassignmentOffer)) as ReassignmentOffer;

class _FakeRepo implements TripRepository {
  final calls = <String>[];

  @override
  Future<Trip> onMyWay(String id) async {
    calls.add('way:$id');
    return _trip();
  }

  @override
  Future<ReassignmentOffer> acceptOffer(String id) async {
    calls.add('accept:$id');
    return _offer('backup');
  }

  @override
  Future<ReassignmentOffer> declineOffer(String id) async {
    calls.add('decline:$id');
    return _offer('backup');
  }

  @override
  Future<List<ReassignmentOffer>> offers() async => const [];

  @override
  Future<List<Trip>> upcoming() async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<_FakeRepo> _pump(WidgetTester t, Widget child) async {
  final repo = _FakeRepo();
  await t.pumpWidget(ProviderScope(
    overrides: [tripRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: AppTheme.light(), home: Scaffold(body: SingleChildScrollView(child: child))),
  ));
  return repo;
}

void main() {
  testWidgets('"I\'m on my way" keeps the trip (FR08-01), earliest pickup shown', (t) async {
    final repo = await _pump(t, RouteCheckCard(trip: _trip()));
    expect(find.text('Pickup at 07:45: are you on your way?'), findsOneWidget);
    await t.tap(find.text("I'm on my way"));
    await t.pump();
    expect(repo.calls, ['way:t1']);
  });

  testWidgets('a backup request can be accepted (FR08-02)', (t) async {
    final repo = await _pump(t, BackupOfferCard(offer: _offer('backup')));
    expect(find.text('Backup request: pickup at 07:45'), findsOneWidget);
    expect(find.textContaining('2 riders, about 3.4 km'), findsOneWidget);
    await t.tap(find.text('Accept'));
    await t.pump();
    expect(repo.calls, ['accept:o1']);
  });

  testWidgets('a surge request is labelled as priority and can be declined (FR08-03)', (t) async {
    final repo = await _pump(t, BackupOfferCard(offer: _offer('surge')));
    expect(find.text('Priority ride: pickup at 07:45'), findsOneWidget);
    await t.tap(find.text('Not this time'));
    await t.pump();
    expect(repo.calls, ['decline:o1']);
  });
}
