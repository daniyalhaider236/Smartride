// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RideStatus _$scheduled = const RideStatus._('scheduled');
const RideStatus _$confirmed = const RideStatus._('confirmed');
const RideStatus _$skipped = const RideStatus._('skipped');
const RideStatus _$assigned = const RideStatus._('assigned');
const RideStatus _$unassigned = const RideStatus._('unassigned');
const RideStatus _$inProgress = const RideStatus._('inProgress');
const RideStatus _$completed = const RideStatus._('completed');
const RideStatus _$cancelled = const RideStatus._('cancelled');

RideStatus _$valueOf(String name) {
  switch (name) {
    case 'scheduled':
      return _$scheduled;
    case 'confirmed':
      return _$confirmed;
    case 'skipped':
      return _$skipped;
    case 'assigned':
      return _$assigned;
    case 'unassigned':
      return _$unassigned;
    case 'inProgress':
      return _$inProgress;
    case 'completed':
      return _$completed;
    case 'cancelled':
      return _$cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RideStatus> _$values = BuiltSet<RideStatus>(const <RideStatus>[
  _$scheduled,
  _$confirmed,
  _$skipped,
  _$assigned,
  _$unassigned,
  _$inProgress,
  _$completed,
  _$cancelled,
]);

class _$RideStatusMeta {
  const _$RideStatusMeta();
  RideStatus get scheduled => _$scheduled;
  RideStatus get confirmed => _$confirmed;
  RideStatus get skipped => _$skipped;
  RideStatus get assigned => _$assigned;
  RideStatus get unassigned => _$unassigned;
  RideStatus get inProgress => _$inProgress;
  RideStatus get completed => _$completed;
  RideStatus get cancelled => _$cancelled;
  RideStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<RideStatus> get values => _$values;
}

abstract class _$RideStatusMixin {
  // ignore: non_constant_identifier_names
  _$RideStatusMeta get RideStatus => const _$RideStatusMeta();
}

Serializer<RideStatus> _$rideStatusSerializer = _$RideStatusSerializer();

class _$RideStatusSerializer implements PrimitiveSerializer<RideStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'scheduled': 'scheduled',
    'confirmed': 'confirmed',
    'skipped': 'skipped',
    'assigned': 'assigned',
    'unassigned': 'unassigned',
    'inProgress': 'in_progress',
    'completed': 'completed',
    'cancelled': 'cancelled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'scheduled': 'scheduled',
    'confirmed': 'confirmed',
    'skipped': 'skipped',
    'assigned': 'assigned',
    'unassigned': 'unassigned',
    'in_progress': 'inProgress',
    'completed': 'completed',
    'cancelled': 'cancelled',
  };

  @override
  final Iterable<Type> types = const <Type>[RideStatus];
  @override
  final String wireName = 'RideStatus';

  @override
  Object serialize(Serializers serializers, RideStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RideStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RideStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
