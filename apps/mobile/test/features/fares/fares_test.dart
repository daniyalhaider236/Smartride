import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/fares/data/fare_repository.dart';
import 'package:smartride/features/fares/domain/fare_rules.dart';
import 'package:smartride/features/fares/presentation/fare_cards.dart';
import 'package:smartride/features/fares/presentation/fare_sheet.dart';
import 'package:smartride/features/fares/presentation/wallet_screen.dart';

FareSession _fare({String role = 'rider', String status = 'open', String? turn = 'rider', List<Map> bids = const [],
        int? agreed}) =>
    standardSerializers.deserialize({
      'id': 'f1', 'ride_id': 'r1', 'trip_id': 't1', 'role': role, 'with': role == 'rider' ? 'Bilal' : 'Ayesha',
      'service_date': '2026-12-13', 'leg': 'outbound', 'pickup_time': '07:45', 'distance_km': 14.2,
      'fuel_price': 270.0, 'fuel_cost_pkr': 250, 'fair_low_pkr': 290, 'fair_high_pkr': 370, 'market_fair_pkr': 330,
      'status': status, 'agreed_pkr': agreed, 'turn': turn, 'bids': bids,
    }, specifiedType: const FullType(FareSession)) as FareSession;

Map _bid(String by, String action, int amount, {bool flagged = false}) => {
      'by': by, 'action': action, 'amount_pkr': amount, 'deviation_pct': (amount - 330) / 3.3,
      'flagged': flagged, 'at': '2026-12-12T17:00:00Z',
    };

Wallet _wallet(String role, {String status = 'open'}) => standardSerializers.deserialize({
      'role': role, 'escrow_balance_pkr': status == 'open' ? (role == 'driver' ? 350 : -350) : 0,
      'entries': [
        {'entry': role == 'driver' ? 'escrow_credit' : 'escrow_hold', 'amount_pkr': role == 'driver' ? 350 : -350,
         'week_start': '2026-12-07', 'at': '2026-12-12T17:00:00Z'},
      ],
      'settlements': [
        {'id': 's1', 'week_start': '2026-12-07', 'with': role == 'driver' ? 'Ayesha' : 'Bilal', 'amount_pkr': 350,
         'rides': 1, 'status': status},
      ],
    }, specifiedType: const FullType(Wallet)) as Wallet;

class _FakeRepo implements FareRepository {
  _FakeRepo(this.fare, {this.after});
  FareSession fare;
  final FareSession? after;
  final calls = <String>[];

  @override
  Future<FareSession> forRide(String rideId) async => fare;

  @override
  Future<FareSession> get(String fareId) async => fare;

  @override
  Future<FareSession> act(String fareId, String action, {int? amount}) async {
    calls.add(amount == null ? action : '$action:$amount');
    return after ?? fare;
  }

  @override
  Future<List<FareSession>> open() async => [fare];

  @override
  Future<Wallet> wallet() async => _wallet('driver');

  @override
  Future<Wallet> settle(String settlementId) async {
    calls.add('settle:$settlementId');
    return _wallet('driver', status: 'settled');
  }
}

Future<void> _pump(WidgetTester t, _FakeRepo repo, Widget child) async {
  t.view.physicalSize = const Size(1200, 3000);
  t.view.devicePixelRatio = 1.5;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [fareRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)),
  ));
  await t.pumpAndSettle();
}

void main() {
  test('rules match the backend: >30% is flagged, accept targets the other side\'s last amount', () {
    expect(isFlagged(430, 330), isTrue); // +30.3 %
    expect(isFlagged(420, 330), isFalse);
    expect(deviationLabel(462, 330), '+40% vs fair price');
    expect(sliderRange(_fare()), (50, 590));
    final countered = _fare(bids: [_bid('rider', 'offer', 462, flagged: true), _bid('driver', 'counter', 350)]);
    expect(acceptable(countered), 350);
    expect(myTurn(countered), isTrue);
    expect(acceptable(_fare(turn: 'driver', bids: [_bid('rider', 'offer', 400)])), isNull);
    expect(bidLine(countered.bids.last, countered), 'Bilal countered with PKR 350');
  });

  testWidgets('TC-09 step 1-2: baseline and range shown before any bid; a 40% offer warns and is sent',
      (t) async {
    final repo = _FakeRepo(_fare());
    await _pump(t, repo, const FareSheet(rideId: 'r1'));
    expect(find.text('Base fuel cost'), findsOneWidget);
    expect(find.text('PKR 290-370'), findsOneWidget);
    expect(find.text('PKR 330'), findsWidgets);
    expect(find.text('Offer PKR 330'), findsOneWidget);
    expect(find.textContaining('flag this bid'), findsNothing);

    await t.tap(find.text('+150'));
    await t.pump();
    expect(find.text('Offer PKR 480'), findsOneWidget);
    expect(find.textContaining('flag this bid'), findsOneWidget); // +45 %
    await t.tap(find.text('Offer PKR 480'));
    await t.pumpAndSettle();
    expect(repo.calls, ['offer:480']);
  });

  testWidgets('TC-09 step 3: rider accepts the driver counter; agreed fare shown', (t) async {
    final bids = [_bid('rider', 'offer', 462, flagged: true), _bid('driver', 'counter', 350)];
    final repo = _FakeRepo(_fare(bids: bids),
        after: _fare(status: 'agreed', turn: null, agreed: 350, bids: [...bids, _bid('rider', 'accept', 350)]));
    await _pump(t, repo, const FareSheet(rideId: 'r1'));
    expect(find.text('Bilal countered with PKR 350'), findsOneWidget);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    await t.tap(find.text('Accept PKR 350'));
    await t.pumpAndSettle();
    expect(repo.calls, ['accept']);
    expect(find.textContaining('Agreed: PKR 350'), findsOneWidget);
  });

  testWidgets('driver sees the offer card and can counter or decline in the sheet', (t) async {
    final fare = _fare(role: 'driver', turn: 'driver', bids: [_bid('rider', 'offer', 300)]);
    final repo = _FakeRepo(fare);
    await _pump(t, repo, FareOfferCard(fare: fare));
    expect(find.text('Ayesha offers PKR 300'), findsOneWidget);
    await _pump(t, repo, const FareSheet(fareId: 'f1'));
    expect(find.text('Accept PKR 300'), findsOneWidget);
    expect(find.text('Counter with PKR 300'), findsOneWidget);
    await t.tap(find.text('Decline this rider'));
    await t.pumpAndSettle();
    expect(repo.calls, ['reject']);
  });

  testWidgets('waiting side sees no bid controls, only the fair-price option', (t) async {
    final repo = _FakeRepo(_fare(turn: 'driver', bids: [_bid('rider', 'offer', 340)]));
    await _pump(t, repo, const FareSheet(rideId: 'r1'));
    expect(find.text('Waiting for Bilal to answer. We will notify you.'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    await t.tap(find.text('Agree at the fair price (PKR 330)'));
    await t.pumpAndSettle();
    expect(repo.calls, ['baseline']);
  });

  testWidgets('TC-09 step 4: wallet shows the weekly settlement; driver marks cash received', (t) async {
    final repo = _FakeRepo(_fare());
    await _pump(t, repo, const WalletScreen());
    expect(find.text('Due to you'), findsOneWidget);
    expect(find.text('Week of 07/12 · Ayesha'), findsOneWidget);
    expect(find.text('Due for an agreed ride'), findsOneWidget);
    await t.tap(find.text('Cash received'));
    await t.pumpAndSettle();
    expect(repo.calls, ['settle:s1']);
  });
}
