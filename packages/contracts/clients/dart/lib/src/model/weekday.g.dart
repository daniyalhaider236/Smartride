// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekday.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Weekday _$mon = const Weekday._('mon');
const Weekday _$tue = const Weekday._('tue');
const Weekday _$wed = const Weekday._('wed');
const Weekday _$thu = const Weekday._('thu');
const Weekday _$fri = const Weekday._('fri');
const Weekday _$sat = const Weekday._('sat');
const Weekday _$sun = const Weekday._('sun');

Weekday _$valueOf(String name) {
  switch (name) {
    case 'mon':
      return _$mon;
    case 'tue':
      return _$tue;
    case 'wed':
      return _$wed;
    case 'thu':
      return _$thu;
    case 'fri':
      return _$fri;
    case 'sat':
      return _$sat;
    case 'sun':
      return _$sun;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Weekday> _$values = BuiltSet<Weekday>(const <Weekday>[
  _$mon,
  _$tue,
  _$wed,
  _$thu,
  _$fri,
  _$sat,
  _$sun,
]);

class _$WeekdayMeta {
  const _$WeekdayMeta();
  Weekday get mon => _$mon;
  Weekday get tue => _$tue;
  Weekday get wed => _$wed;
  Weekday get thu => _$thu;
  Weekday get fri => _$fri;
  Weekday get sat => _$sat;
  Weekday get sun => _$sun;
  Weekday valueOf(String name) => _$valueOf(name);
  BuiltSet<Weekday> get values => _$values;
}

abstract class _$WeekdayMixin {
  // ignore: non_constant_identifier_names
  _$WeekdayMeta get Weekday => const _$WeekdayMeta();
}

Serializer<Weekday> _$weekdaySerializer = _$WeekdaySerializer();

class _$WeekdaySerializer implements PrimitiveSerializer<Weekday> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'mon': 'mon',
    'tue': 'tue',
    'wed': 'wed',
    'thu': 'thu',
    'fri': 'fri',
    'sat': 'sat',
    'sun': 'sun',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'mon': 'mon',
    'tue': 'tue',
    'wed': 'wed',
    'thu': 'thu',
    'fri': 'fri',
    'sat': 'sat',
    'sun': 'sun',
  };

  @override
  final Iterable<Type> types = const <Type>[Weekday];
  @override
  final String wireName = 'Weekday';

  @override
  Object serialize(Serializers serializers, Weekday object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Weekday deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Weekday.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
