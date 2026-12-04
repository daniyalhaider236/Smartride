//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'weekday.g.dart';

class Weekday extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mon')
  static const Weekday mon = _$mon;
  @BuiltValueEnumConst(wireName: r'tue')
  static const Weekday tue = _$tue;
  @BuiltValueEnumConst(wireName: r'wed')
  static const Weekday wed = _$wed;
  @BuiltValueEnumConst(wireName: r'thu')
  static const Weekday thu = _$thu;
  @BuiltValueEnumConst(wireName: r'fri')
  static const Weekday fri = _$fri;
  @BuiltValueEnumConst(wireName: r'sat')
  static const Weekday sat = _$sat;
  @BuiltValueEnumConst(wireName: r'sun')
  static const Weekday sun = _$sun;

  static Serializer<Weekday> get serializer => _$weekdaySerializer;

  const Weekday._(String name): super(name);

  static BuiltSet<Weekday> get values => _$values;
  static Weekday valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class WeekdayMixin = Object with _$WeekdayMixin;

