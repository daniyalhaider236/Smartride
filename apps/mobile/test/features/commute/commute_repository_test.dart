import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/core/widgets/location_picker.dart';
import 'package:smartride/core/widgets/schedule_fields.dart';

void main() {
  test('commute input serialises to the contract shape', () {
    final input = $CommuteInput((b) => b
      ..pickup.point.lat = 31.51
      ..pickup.point.lng = 74.34
      ..pickup.label = 'Home'
      ..dropoff.point.lat = 31.40
      ..dropoff.point.lng = 74.21
      ..weekdays.replace([Weekday.mon, Weekday.fri])
      ..outboundTime = '07:30'
      ..startDate = Date(2026, 12, 7));
    final json = standardSerializers.serialize(input, specifiedType: const FullType(CommuteInput)) as Map;
    expect(json['pickup'], {'point': {'lat': 31.51, 'lng': 74.34}, 'label': 'Home'});
    expect(json['weekdays'], ['mon', 'fri']);
    expect(json['start_date'], '2026-12-07');
    expect(json.containsKey('return_time'), isFalse);
  });

  test('service area and schedule helpers', () {
    expect(inLahore(31.52, 74.35), isTrue);
    expect(inLahore(33.68, 73.04), isFalse);
    expect(weekdaySummary(['mon', 'tue', 'wed', 'thu', 'fri']), 'Mon to Fri');
    expect(weekdaySummary(['sat', 'mon']), 'Mon, Sat');
    expect(hhmm(parseHhmm('07:05')!), '07:05');
  });
}
