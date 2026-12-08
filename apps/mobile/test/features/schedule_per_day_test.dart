import 'package:built_value/serializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/theme/app_theme.dart';
import 'package:smartride/core/widgets/schedule_fields.dart';
import 'package:smartride/features/availability/data/availability_repository.dart';
import 'package:smartride/features/commute/data/commute_repository.dart';

/// Per-day commute and driver schedules (Task-3.12).
void main() {
  final place = {'point': {'lat': 31.47, 'lng': 74.41}, 'label': 'DHA'};

  test('a commute with different times per day is read day by day', () {
    final c = standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000002', 'status': 'active', 'created_at': '2026-12-07T05:00:00Z',
      'pickup': place, 'dropoff': place, 'start_date': '2026-12-07',
      'weekdays': ['mon', 'tue'], 'outbound_time': '08:00', 'return_time': '14:00',
      'schedule': [
        {'day': 'mon', 'outbound_time': '08:00', 'return_time': '14:00'},
        {'day': 'tue', 'outbound_time': '11:00', 'return_time': null},
      ],
    }, specifiedType: const FullType(Commute)) as Commute;
    expect(commuteDays(c), [('mon', '08:00', '14:00'), ('tue', '11:00', null)]);
    expect(hasPerDayTimes(c), isTrue);
    final differ = scheduleSummary([('mon', 'Pickup 08:00'), ('tue', 'Pickup 11:00')]);
    expect(differ.$1, 'Different times each day');
    expect(differ.$2, ['Mon  Pickup 08:00', 'Tue  Pickup 11:00']);
    final same = scheduleSummary([('mon', 'Pickup 08:00'), ('tue', 'Pickup 08:00')]);
    expect(same.$1, 'Mon, Tue');
    expect(same.$2, ['Pickup 08:00']);
  });

  test('a per-day commute input sends schedule and no weekdays', () {
    final input = $CommuteInput((b) => b
      ..pickup.point.lat = 31.51
      ..pickup.point.lng = 74.34
      ..dropoff.point.lat = 31.40
      ..dropoff.point.lng = 74.21
      ..startDate = Date(2026, 12, 7)
      ..schedule.replace([
        CommuteDay((d) => d
          ..day = Weekday.thu
          ..outboundTime = '09:30'),
      ]));
    final json = standardSerializers.serialize(input, specifiedType: const FullType(CommuteInput)) as Map;
    expect(json['schedule'], [{'day': 'thu', 'outbound_time': '09:30'}]);
    expect(json.containsKey('weekdays'), isFalse);
  });

  test('driver availability with per-day windows keeps them in the draft', () {
    final a = standardSerializers.deserialize({
      'id': '6f1f7c3e-0000-4000-8000-000000000003', 'updated_at': '2026-12-07T05:00:00Z',
      'origin': place, 'destination': place, 'seats': 2, 'is_active': true,
      'weekdays': ['mon', 'sat'], 'outbound_window': {'start': '07:00', 'end': '08:00'},
      'schedule': [
        {'day': 'mon', 'outbound_window': {'start': '07:00', 'end': '08:00'}, 'return_window': null},
        {'day': 'sat', 'outbound_window': {'start': '10:00', 'end': '11:00'},
         'return_window': {'start': '15:00', 'end': '16:00'}},
      ],
    }, specifiedType: const FullType(Availability)) as Availability;
    final d = AvailabilityDraft.of(a, isActive: false);
    expect(d.schedule, {
      'mon': (('07:00', '08:00'), null),
      'sat': (('10:00', '11:00'), ('15:00', '16:00')),
    });
    expect(d.isActive, isFalse);
  });

  testWidgets('the per-day editor turns days on and off', (t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    var days = <String, List<TimeOfDay?>>{'mon': [const TimeOfDay(hour: 8, minute: 0), null]};
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: PerDayScheduleEditor(
              days: days,
              slots: const [TimeSlot('Pickup'), TimeSlot('Return pickup', optional: true, placeholder: 'No return ride')],
              defaults: const [TimeOfDay(hour: 7, minute: 30), null],
              onChanged: (d) => setState(() => days = d),
            ),
          ),
        ),
      ),
    ));
    expect(find.text('Off'), findsNWidgets(6));
    await t.tap(find.text('Saturday'));
    await t.pumpAndSettle();
    expect(days.keys.toSet(), {'mon', 'sat'});
    expect(days['sat'], [const TimeOfDay(hour: 7, minute: 30), null]);
    expect(find.text('Off'), findsNWidgets(5));
    await t.tap(find.text('Monday'));
    await t.pumpAndSettle();
    expect(days.keys, ['sat']);
  });
}
