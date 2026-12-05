import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/rides/presentation/day_choice_card.dart';

RideInstance ride(String status, {String leg = 'outbound'}) => standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-00000000000${leg == 'outbound' ? 1 : 2}',
      'commute_id': '6f1f7c3e-0000-4000-8000-000000000009',
      'service_date': '2026-12-08', 'leg': leg, 'status': status,
      'pickup_time': leg == 'outbound' ? '07:30' : '16:00',
      'confirm_deadline': '2026-12-07T17:00:00Z',
    }, specifiedType: const FullType(RideInstance)) as RideInstance;

Widget host(List<RideInstance> rides, DateTime now) => ProviderScope(
      child: MaterialApp(
        theme: AppTheme.rider(),
        home: Scaffold(body: DayChoiceCard(day: DateTime(2026, 12, 8), rides: rides, now: () => now)),
      ),
    );

void main() {
  final before = DateTime.utc(2026, 12, 7, 12).toLocal();
  final after = DateTime.utc(2026, 12, 7, 17, 1).toLocal();

  testWidgets('before the deadline both choices are offered', (t) async {
    await t.pumpWidget(host([ride('scheduled'), ride('scheduled', leg: 'return')], before));
    expect(find.text('Going unless you skip'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('I\'m going'), findsOneWidget);
    expect(find.textContaining('Pickup 07:30 · Return 16:00'), findsOneWidget);
  });

  testWidgets('a skipped day offers to travel after all', (t) async {
    await t.pumpWidget(host([ride('skipped')], before));
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('I\'ll travel after all'), findsOneWidget);
  });

  testWidgets('after 22:00 the choice is closed and silence reads as going', (t) async {
    await t.pumpWidget(host([ride('scheduled')], after));
    expect(find.text('Going'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.textContaining('closed at 10:00 PM'), findsOneWidget);
  });
}
