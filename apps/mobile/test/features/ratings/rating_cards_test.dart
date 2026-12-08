import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/ratings/data/rating_repository.dart';
import 'package:smartride/features/ratings/presentation/rating_cards.dart';

PendingRating _pending({String role = 'rider'}) => standardSerializers.deserialize({
      'ride_id': 'r1', 'trip_id': 't1', 'rater_role': role, 'with': role == 'rider' ? 'Bilal' : 'Ayesha',
      'service_date': '2026-12-13', 'leg': 'outbound', 'pickup_time': '07:45',
      'tags': role == 'rider'
          ? [{'key': 'always_on_time', 'label': 'Always on time'}, {'key': 'clean_vehicle', 'label': 'Clean vehicle'}]
          : [{'key': 'late_to_pickup', 'label': 'Late to pickup'}],
    }, specifiedType: const FullType(PendingRating)) as PendingRating;

class _FakeRepo implements RatingRepository {
  _FakeRepo(this.items);
  List<PendingRating> items;
  final sent = <String>[];

  @override
  Future<List<PendingRating>> pending() async => items;

  @override
  Future<Rating> rate(String rideId, int stars, List<String> tags) async {
    sent.add('$rideId:$stars:${tags.join(',')}');
    items = [];
    return standardSerializers.deserialize({
      'id': 'x', 'ride_id': rideId, 'rater_role': 'rider', 'stars': stars, 'tags': tags,
      'created_at': '2026-12-13T05:00:00Z',
    }, specifiedType: const FullType(Rating)) as Rating;
  }
}

Future<_FakeRepo> _pump(WidgetTester t, List<PendingRating> items) async {
  t.view.physicalSize = const Size(1200, 3000);
  t.view.devicePixelRatio = 1.5;
  addTearDown(t.view.reset);
  final repo = _FakeRepo(items);
  await t.pumpWidget(ProviderScope(
    overrides: [ratingRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: SingleChildScrollView(child: PendingRatingsSection()))),
  ));
  await t.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('TC-14 step 1: rider rates the driver with stars and tags; the prompt goes away', (t) async {
    final repo = await _pump(t, [_pending()]);
    expect(find.text('How was your ride with Bilal?'), findsOneWidget);
    await t.tap(find.text('Rate'));
    await t.pumpAndSettle();
    expect(find.text('Choose stars'), findsOneWidget); // nothing sent without stars
    await t.tap(find.byTooltip('4 stars'));
    await t.tap(find.text('Clean vehicle'));
    await t.pump();
    await t.tap(find.text('Send rating'));
    await t.pumpAndSettle();
    expect(repo.sent, ['r1:4:clean_vehicle']);
    expect(find.text('How was your ride with Bilal?'), findsNothing);
  });

  testWidgets('driver sees rider tags; skipping hides the prompt without sending (UC14 alternative)', (t) async {
    final repo = await _pump(t, [_pending(role: 'driver')]);
    expect(find.text('Rate Ayesha'), findsOneWidget);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text('Rate Ayesha'), findsNothing);
    expect(repo.sent, isEmpty);
  });

  testWidgets('no pending ratings shows nothing', (t) async {
    await _pump(t, []);
    expect(find.byType(RatePromptCard), findsNothing);
  });
}
