import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/features/trips/presentation/trip_cards.dart';

Trip trip(List<Map<String, Object?>> members, {int coRiders = 0, String leg = 'outbound'}) =>
    standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000001', 'service_date': '2026-12-07', 'leg': leg, 'status': 'planned',
      'driver': {'first_name': 'Bilal', 'vehicle': {'make_model': 'Suzuki Cultus', 'colour': 'White',
          'plate': 'LEA-2231', 'seats': 3}},
      'members': members, 'co_rider_count': coRiders,
    }, specifiedType: const FullType(Trip)) as Trip;

Map<String, Object?> member(String name, int order, String pickup) => {
      'id': '6f1f7c3e-0000-4000-8000-00000000001$order', 'first_name': name, 'order': order,
      'pickup': {'point': {'lat': 31.5, 'lng': 74.3}, 'label': pickup},
      'dropoff': {'point': {'lat': 31.4, 'lng': 74.2}, 'label': 'Campus'},
      'planned_pickup_time': '07:3$order', 'status': 'waiting',
    };

Widget host(Widget child) => MaterialApp(theme: AppTheme.light(), home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  testWidgets('rider sees driver, car, plate, own pickup and co-rider count', (t) async {
    await t.pumpWidget(host(RiderTripCard(trip: trip([member('Daniyal', 1, 'Lahore Cant')], coRiders: 2))));
    expect(find.text('Morning ride: driver found'), findsOneWidget);
    expect(find.text('Bilal'), findsOneWidget);
    expect(find.text('White Suzuki Cultus'), findsOneWidget);
    expect(find.text('LEA-2231'), findsOneWidget);
    expect(find.text('Pickup 07:31 at Lahore Cant'), findsOneWidget);
    expect(find.text('Sharing with 2 other riders'), findsOneWidget);
  });

  testWidgets('driver sees riders in pickup order', (t) async {
    await t.pumpWidget(host(DriverTripCard(trip: trip([member('Ayesha', 1, 'Stop A'), member('Sara', 2, 'Stop B')],
        leg: 'return'))));
    expect(find.text('Return ride'), findsOneWidget);
    expect(find.text('2 riders · pick up in this order'), findsOneWidget);
    final a = t.getTopLeft(find.text('Ayesha')).dy;
    final s = t.getTopLeft(find.text('Sara')).dy;
    expect(a < s, isTrue);
    expect(find.text('07:32 · Stop B → Campus'), findsOneWidget);
  });
}
