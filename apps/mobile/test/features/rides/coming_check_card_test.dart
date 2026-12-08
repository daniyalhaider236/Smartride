import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/commute/data/commute_repository.dart';
import 'package:smartride/features/rides/presentation/coming_check_card.dart';

RideInstance _ride() => standardSerializers.deserialize({
      'id': 'r1', 'commute_id': 'c1', 'service_date': '2026-12-13', 'leg': 'outbound', 'status': 'assigned',
      'pickup_time': '07:45', 'confirm_deadline': '2026-12-12T17:00:00Z', 'coming_check': true,
    }, specifiedType: const FullType(RideInstance)) as RideInstance;

class _FakeRepo implements CommuteRepository {
  final coming = <String>[];

  @override
  Future<RideInstance> imComing(String rideId) async {
    coming.add(rideId);
    return _ride();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  testWidgets('"I\'m coming" answers the no-show reminder (FR07)', (t) async {
    final repo = _FakeRepo();
    await t.pumpWidget(ProviderScope(
      overrides: [commuteRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: AppTheme.light(), home: Scaffold(body: ComingCheckCard(ride: _ride()))),
    ));
    expect(find.text('Pickup at 07:45: are you coming?'), findsOneWidget);
    await t.tap(find.text("I'm coming"));
    await t.pump();
    expect(repo.coming, ['r1']);
  });
}
