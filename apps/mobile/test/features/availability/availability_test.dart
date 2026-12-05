import 'package:built_value/serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartride_api/smartride_api.dart';

import 'package:smartride/features/availability/data/availability_repository.dart';

void main() {
  test('availability round-trips through the draft without losing the return window', () {
    final json = {
      'id': '6f1f7c3e-0000-4000-8000-000000000001', 'updated_at': '2026-12-07T05:00:00Z',
      'origin': {'point': {'lat': 31.47, 'lng': 74.41}, 'label': 'DHA'},
      'destination': {'point': {'lat': 31.40, 'lng': 74.21}, 'label': 'COMSATS'},
      'weekdays': ['mon', 'wed'], 'outbound_window': {'start': '07:00', 'end': '08:30'},
      'return_window': {'start': '16:00', 'end': '17:30'}, 'seats': 3, 'is_active': true,
    };
    final a = standardSerializers.deserialize(json, specifiedType: const FullType(Availability)) as Availability;
    final d = AvailabilityDraft.of(a, isActive: false);
    expect(d.origin.label, 'DHA');
    expect(d.weekdays, {'mon', 'wed'});
    expect(d.ret, ('16:00', '17:30'));
    expect(d.isActive, isFalse);
  });
}
