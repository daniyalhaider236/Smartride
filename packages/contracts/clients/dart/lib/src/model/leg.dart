//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'leg.g.dart';

class Leg extends EnumClass {

  @BuiltValueEnumConst(wireName: r'outbound')
  static const Leg outbound = _$outbound;
  @BuiltValueEnumConst(wireName: r'return')
  static const Leg return_ = _$return_;

  static Serializer<Leg> get serializer => _$legSerializer;

  const Leg._(String name): super(name);

  static BuiltSet<Leg> get values => _$values;
  static Leg valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class LegMixin = Object with _$LegMixin;

