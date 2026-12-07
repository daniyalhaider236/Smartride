// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_tracking.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SosTrackingStatusEnum _$sosTrackingStatusEnum_NEW =
    const SosTrackingStatusEnum._('NEW');
const SosTrackingStatusEnum _$sosTrackingStatusEnum_ACKNOWLEDGED =
    const SosTrackingStatusEnum._('ACKNOWLEDGED');
const SosTrackingStatusEnum _$sosTrackingStatusEnum_INVESTIGATING =
    const SosTrackingStatusEnum._('INVESTIGATING');
const SosTrackingStatusEnum _$sosTrackingStatusEnum_RESOLVED =
    const SosTrackingStatusEnum._('RESOLVED');

SosTrackingStatusEnum _$sosTrackingStatusEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$sosTrackingStatusEnum_NEW;
    case 'ACKNOWLEDGED':
      return _$sosTrackingStatusEnum_ACKNOWLEDGED;
    case 'INVESTIGATING':
      return _$sosTrackingStatusEnum_INVESTIGATING;
    case 'RESOLVED':
      return _$sosTrackingStatusEnum_RESOLVED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SosTrackingStatusEnum> _$sosTrackingStatusEnumValues =
    BuiltSet<SosTrackingStatusEnum>(const <SosTrackingStatusEnum>[
  _$sosTrackingStatusEnum_NEW,
  _$sosTrackingStatusEnum_ACKNOWLEDGED,
  _$sosTrackingStatusEnum_INVESTIGATING,
  _$sosTrackingStatusEnum_RESOLVED,
]);

Serializer<SosTrackingStatusEnum> _$sosTrackingStatusEnumSerializer =
    _$SosTrackingStatusEnumSerializer();

class _$SosTrackingStatusEnumSerializer
    implements PrimitiveSerializer<SosTrackingStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEW': 'NEW',
    'ACKNOWLEDGED': 'ACKNOWLEDGED',
    'INVESTIGATING': 'INVESTIGATING',
    'RESOLVED': 'RESOLVED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEW': 'NEW',
    'ACKNOWLEDGED': 'ACKNOWLEDGED',
    'INVESTIGATING': 'INVESTIGATING',
    'RESOLVED': 'RESOLVED',
  };

  @override
  final Iterable<Type> types = const <Type>[SosTrackingStatusEnum];
  @override
  final String wireName = 'SosTrackingStatusEnum';

  @override
  Object serialize(Serializers serializers, SosTrackingStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SosTrackingStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SosTrackingStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SosTracking extends SosTracking {
  @override
  final String name;
  @override
  final SosTrackingStatusEnum status;
  @override
  final bool safe;
  @override
  final bool escalated;
  @override
  final DateTime raisedAt;
  @override
  final GeoPoint? sosLocation;
  @override
  final SosTrackingVehicle? vehicle;

  factory _$SosTracking([void Function(SosTrackingBuilder)? updates]) =>
      (SosTrackingBuilder()..update(updates))._build();

  _$SosTracking._(
      {required this.name,
      required this.status,
      required this.safe,
      required this.escalated,
      required this.raisedAt,
      this.sosLocation,
      this.vehicle})
      : super._();
  @override
  SosTracking rebuild(void Function(SosTrackingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SosTrackingBuilder toBuilder() => SosTrackingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SosTracking &&
        name == other.name &&
        status == other.status &&
        safe == other.safe &&
        escalated == other.escalated &&
        raisedAt == other.raisedAt &&
        sosLocation == other.sosLocation &&
        vehicle == other.vehicle;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, safe.hashCode);
    _$hash = $jc(_$hash, escalated.hashCode);
    _$hash = $jc(_$hash, raisedAt.hashCode);
    _$hash = $jc(_$hash, sosLocation.hashCode);
    _$hash = $jc(_$hash, vehicle.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SosTracking')
          ..add('name', name)
          ..add('status', status)
          ..add('safe', safe)
          ..add('escalated', escalated)
          ..add('raisedAt', raisedAt)
          ..add('sosLocation', sosLocation)
          ..add('vehicle', vehicle))
        .toString();
  }
}

class SosTrackingBuilder implements Builder<SosTracking, SosTrackingBuilder> {
  _$SosTracking? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SosTrackingStatusEnum? _status;
  SosTrackingStatusEnum? get status => _$this._status;
  set status(SosTrackingStatusEnum? status) => _$this._status = status;

  bool? _safe;
  bool? get safe => _$this._safe;
  set safe(bool? safe) => _$this._safe = safe;

  bool? _escalated;
  bool? get escalated => _$this._escalated;
  set escalated(bool? escalated) => _$this._escalated = escalated;

  DateTime? _raisedAt;
  DateTime? get raisedAt => _$this._raisedAt;
  set raisedAt(DateTime? raisedAt) => _$this._raisedAt = raisedAt;

  GeoPointBuilder? _sosLocation;
  GeoPointBuilder get sosLocation => _$this._sosLocation ??= GeoPointBuilder();
  set sosLocation(GeoPointBuilder? sosLocation) =>
      _$this._sosLocation = sosLocation;

  SosTrackingVehicleBuilder? _vehicle;
  SosTrackingVehicleBuilder get vehicle =>
      _$this._vehicle ??= SosTrackingVehicleBuilder();
  set vehicle(SosTrackingVehicleBuilder? vehicle) => _$this._vehicle = vehicle;

  SosTrackingBuilder() {
    SosTracking._defaults(this);
  }

  SosTrackingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _status = $v.status;
      _safe = $v.safe;
      _escalated = $v.escalated;
      _raisedAt = $v.raisedAt;
      _sosLocation = $v.sosLocation?.toBuilder();
      _vehicle = $v.vehicle?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SosTracking other) {
    _$v = other as _$SosTracking;
  }

  @override
  void update(void Function(SosTrackingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SosTracking build() => _build();

  _$SosTracking _build() {
    _$SosTracking _$result;
    try {
      _$result = _$v ??
          _$SosTracking._(
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'SosTracking', 'name'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'SosTracking', 'status'),
            safe: BuiltValueNullFieldError.checkNotNull(
                safe, r'SosTracking', 'safe'),
            escalated: BuiltValueNullFieldError.checkNotNull(
                escalated, r'SosTracking', 'escalated'),
            raisedAt: BuiltValueNullFieldError.checkNotNull(
                raisedAt, r'SosTracking', 'raisedAt'),
            sosLocation: _sosLocation?.build(),
            vehicle: _vehicle?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sosLocation';
        _sosLocation?.build();
        _$failedField = 'vehicle';
        _vehicle?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SosTracking', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
