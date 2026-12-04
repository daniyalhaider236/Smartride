// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberStatus _$waiting = const MemberStatus._('waiting');
const MemberStatus _$driverArrived = const MemberStatus._('driverArrived');
const MemberStatus _$onboard = const MemberStatus._('onboard');
const MemberStatus _$droppedOff = const MemberStatus._('droppedOff');
const MemberStatus _$noShow = const MemberStatus._('noShow');

MemberStatus _$valueOf(String name) {
  switch (name) {
    case 'waiting':
      return _$waiting;
    case 'driverArrived':
      return _$driverArrived;
    case 'onboard':
      return _$onboard;
    case 'droppedOff':
      return _$droppedOff;
    case 'noShow':
      return _$noShow;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberStatus> _$values =
    BuiltSet<MemberStatus>(const <MemberStatus>[
  _$waiting,
  _$driverArrived,
  _$onboard,
  _$droppedOff,
  _$noShow,
]);

class _$MemberStatusMeta {
  const _$MemberStatusMeta();
  MemberStatus get waiting => _$waiting;
  MemberStatus get driverArrived => _$driverArrived;
  MemberStatus get onboard => _$onboard;
  MemberStatus get droppedOff => _$droppedOff;
  MemberStatus get noShow => _$noShow;
  MemberStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<MemberStatus> get values => _$values;
}

abstract class _$MemberStatusMixin {
  // ignore: non_constant_identifier_names
  _$MemberStatusMeta get MemberStatus => const _$MemberStatusMeta();
}

Serializer<MemberStatus> _$memberStatusSerializer = _$MemberStatusSerializer();

class _$MemberStatusSerializer implements PrimitiveSerializer<MemberStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'waiting': 'waiting',
    'driverArrived': 'driver_arrived',
    'onboard': 'onboard',
    'droppedOff': 'dropped_off',
    'noShow': 'no_show',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'waiting': 'waiting',
    'driver_arrived': 'driverArrived',
    'onboard': 'onboard',
    'dropped_off': 'droppedOff',
    'no_show': 'noShow',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberStatus];
  @override
  final String wireName = 'MemberStatus';

  @override
  Object serialize(Serializers serializers, MemberStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
