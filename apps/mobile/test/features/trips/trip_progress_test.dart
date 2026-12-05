import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/features/trips/application/trip_progress.dart';

Trip trip(String status, List<String> memberStatuses, {String? started, String? completed}) =>
    standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000001', 'service_date': '2026-12-07', 'leg': 'outbound',
      'status': status,
      'driver': {'first_name': 'Bilal', 'vehicle': {'make_model': 'Cultus', 'colour': 'White', 'plate': 'LEA-1',
          'seats': 3}},
      'members': [
        for (var i = 0; i < memberStatuses.length; i++)
          {'id': '6f1f7c3e-0000-4000-8000-00000000001$i', 'first_name': 'R$i', 'order': i + 1,
           'pickup': {'point': {'lat': 31.5, 'lng': 74.3}}, 'dropoff': {'point': {'lat': 31.4, 'lng': 74.2}},
           'status': memberStatuses[i]},
      ],
      'started_at': started, 'completed_at': completed,
    }, specifiedType: const FullType(Trip)) as Trip;

void main() {
  test('driver steps go arrived, on board, dropped off, then nothing', () {
    final steps = ['waiting', 'driver_arrived', 'onboard', 'dropped_off', 'no_show']
        .map((s) => nextStep(trip('in_progress', [s]).members.first)?.action)
        .toList();
    expect(steps, ['arrived', 'onboard', 'dropped_off', null, null]);
  });

  test('rider headline follows their own status', () {
    expect(riderHeadline(trip('planned', ['waiting'])), "Your driver hasn't set off yet");
    expect(riderHeadline(trip('in_progress', ['waiting'])), 'Your driver is on the way');
    expect(riderHeadline(trip('in_progress', ['driver_arrived'])), 'Your driver is here');
    expect(riderHeadline(trip('in_progress', ['onboard'])), 'On your way');
    expect(riderHeadline(trip('in_progress', ['dropped_off'])), "You've arrived");
    expect(riderHeadline(trip('completed', ['no_show'])), 'You were marked as missed');
  });

  test('complete is blocked while anyone is on board', () {
    expect(canComplete(trip('in_progress', ['dropped_off', 'onboard'])), isFalse);
    expect(canComplete(trip('in_progress', ['dropped_off', 'waiting'])), isTrue);
    expect(canComplete(trip('planned', ['waiting'])), isFalse);
  });

  test('completion summary and duration', () {
    final t = trip('completed', ['dropped_off', 'dropped_off', 'no_show'],
        started: '2026-12-07T02:30:00Z', completed: '2026-12-07T02:48:00Z');
    expect(completionSummary(t), '2 dropped off · 1 missed');
    expect(tripDuration(t), '18 min');
    expect(driverHeadline(t), 'Trip complete');
  });

  test('positions older than a minute are stale', () {
    final p = VehiclePosition((b) => b
      ..tripId = 'x'
      ..lat = 31.5
      ..lng = 74.3
      ..eventTime = DateTime.utc(2026, 12, 7, 3)
      ..receivedAt = DateTime.utc(2026, 12, 7, 3));
    expect(isStale(p, DateTime.utc(2026, 12, 7, 3, 0, 50)), isFalse);
    expect(isStale(p, DateTime.utc(2026, 12, 7, 3, 1, 5)), isTrue);
  });
}
