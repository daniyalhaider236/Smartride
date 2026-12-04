// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leg.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Leg _$outbound = const Leg._('outbound');
const Leg _$return_ = const Leg._('return_');

Leg _$valueOf(String name) {
  switch (name) {
    case 'outbound':
      return _$outbound;
    case 'return_':
      return _$return_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Leg> _$values = BuiltSet<Leg>(const <Leg>[
  _$outbound,
  _$return_,
]);

class _$LegMeta {
  const _$LegMeta();
  Leg get outbound => _$outbound;
  Leg get return_ => _$return_;
  Leg valueOf(String name) => _$valueOf(name);
  BuiltSet<Leg> get values => _$values;
}

abstract class _$LegMixin {
  // ignore: non_constant_identifier_names
  _$LegMeta get Leg => const _$LegMeta();
}

Serializer<Leg> _$legSerializer = _$LegSerializer();

class _$LegSerializer implements PrimitiveSerializer<Leg> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'outbound': 'outbound',
    'return_': 'return',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'outbound': 'outbound',
    'return': 'return_',
  };

  @override
  final Iterable<Type> types = const <Type>[Leg];
  @override
  final String wireName = 'Leg';

  @override
  Object serialize(Serializers serializers, Leg object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Leg deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Leg.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
