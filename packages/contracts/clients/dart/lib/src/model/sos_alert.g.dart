// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_alert.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SosAlertTypeEnum _$sosAlertTypeEnum_SOS = const SosAlertTypeEnum._('SOS');

SosAlertTypeEnum _$sosAlertTypeEnumValueOf(String name) {
  switch (name) {
    case 'SOS':
      return _$sosAlertTypeEnum_SOS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SosAlertTypeEnum> _$sosAlertTypeEnumValues =
    BuiltSet<SosAlertTypeEnum>(const <SosAlertTypeEnum>[
  _$sosAlertTypeEnum_SOS,
]);

const SosAlertStatusEnum _$sosAlertStatusEnum_NEW =
    const SosAlertStatusEnum._('NEW');
const SosAlertStatusEnum _$sosAlertStatusEnum_ACKNOWLEDGED =
    const SosAlertStatusEnum._('ACKNOWLEDGED');
const SosAlertStatusEnum _$sosAlertStatusEnum_INVESTIGATING =
    const SosAlertStatusEnum._('INVESTIGATING');
const SosAlertStatusEnum _$sosAlertStatusEnum_RESOLVED =
    const SosAlertStatusEnum._('RESOLVED');

SosAlertStatusEnum _$sosAlertStatusEnumValueOf(String name) {
  switch (name) {
    case 'NEW':
      return _$sosAlertStatusEnum_NEW;
    case 'ACKNOWLEDGED':
      return _$sosAlertStatusEnum_ACKNOWLEDGED;
    case 'INVESTIGATING':
      return _$sosAlertStatusEnum_INVESTIGATING;
    case 'RESOLVED':
      return _$sosAlertStatusEnum_RESOLVED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SosAlertStatusEnum> _$sosAlertStatusEnumValues =
    BuiltSet<SosAlertStatusEnum>(const <SosAlertStatusEnum>[
  _$sosAlertStatusEnum_NEW,
  _$sosAlertStatusEnum_ACKNOWLEDGED,
  _$sosAlertStatusEnum_INVESTIGATING,
  _$sosAlertStatusEnum_RESOLVED,
]);

Serializer<SosAlertTypeEnum> _$sosAlertTypeEnumSerializer =
    _$SosAlertTypeEnumSerializer();
Serializer<SosAlertStatusEnum> _$sosAlertStatusEnumSerializer =
    _$SosAlertStatusEnumSerializer();

class _$SosAlertTypeEnumSerializer
    implements PrimitiveSerializer<SosAlertTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SOS': 'SOS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SOS': 'SOS',
  };

  @override
  final Iterable<Type> types = const <Type>[SosAlertTypeEnum];
  @override
  final String wireName = 'SosAlertTypeEnum';

  @override
  Object serialize(Serializers serializers, SosAlertTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SosAlertTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SosAlertTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SosAlertStatusEnumSerializer
    implements PrimitiveSerializer<SosAlertStatusEnum> {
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
  final Iterable<Type> types = const <Type>[SosAlertStatusEnum];
  @override
  final String wireName = 'SosAlertStatusEnum';

  @override
  Object serialize(Serializers serializers, SosAlertStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SosAlertStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SosAlertStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SosAlert extends SosAlert {
  @override
  final String id;
  @override
  final SosAlertTypeEnum type;
  @override
  final SosAlertStatusEnum status;
  @override
  final String? tripId;
  @override
  final GeoPoint? location;
  @override
  final DateTime? eventTime;
  @override
  final DateTime createdAt;
  @override
  final bool notified;
  @override
  final bool? escalated;
  @override
  final String? trackingUrl;

  factory _$SosAlert([void Function(SosAlertBuilder)? updates]) =>
      (SosAlertBuilder()..update(updates))._build();

  _$SosAlert._(
      {required this.id,
      required this.type,
      required this.status,
      this.tripId,
      this.location,
      this.eventTime,
      required this.createdAt,
      required this.notified,
      this.escalated,
      this.trackingUrl})
      : super._();
  @override
  SosAlert rebuild(void Function(SosAlertBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SosAlertBuilder toBuilder() => SosAlertBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SosAlert &&
        id == other.id &&
        type == other.type &&
        status == other.status &&
        tripId == other.tripId &&
        location == other.location &&
        eventTime == other.eventTime &&
        createdAt == other.createdAt &&
        notified == other.notified &&
        escalated == other.escalated &&
        trackingUrl == other.trackingUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, eventTime.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, notified.hashCode);
    _$hash = $jc(_$hash, escalated.hashCode);
    _$hash = $jc(_$hash, trackingUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SosAlert')
          ..add('id', id)
          ..add('type', type)
          ..add('status', status)
          ..add('tripId', tripId)
          ..add('location', location)
          ..add('eventTime', eventTime)
          ..add('createdAt', createdAt)
          ..add('notified', notified)
          ..add('escalated', escalated)
          ..add('trackingUrl', trackingUrl))
        .toString();
  }
}

class SosAlertBuilder implements Builder<SosAlert, SosAlertBuilder> {
  _$SosAlert? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  SosAlertTypeEnum? _type;
  SosAlertTypeEnum? get type => _$this._type;
  set type(SosAlertTypeEnum? type) => _$this._type = type;

  SosAlertStatusEnum? _status;
  SosAlertStatusEnum? get status => _$this._status;
  set status(SosAlertStatusEnum? status) => _$this._status = status;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  GeoPointBuilder? _location;
  GeoPointBuilder get location => _$this._location ??= GeoPointBuilder();
  set location(GeoPointBuilder? location) => _$this._location = location;

  DateTime? _eventTime;
  DateTime? get eventTime => _$this._eventTime;
  set eventTime(DateTime? eventTime) => _$this._eventTime = eventTime;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  bool? _notified;
  bool? get notified => _$this._notified;
  set notified(bool? notified) => _$this._notified = notified;

  bool? _escalated;
  bool? get escalated => _$this._escalated;
  set escalated(bool? escalated) => _$this._escalated = escalated;

  String? _trackingUrl;
  String? get trackingUrl => _$this._trackingUrl;
  set trackingUrl(String? trackingUrl) => _$this._trackingUrl = trackingUrl;

  SosAlertBuilder() {
    SosAlert._defaults(this);
  }

  SosAlertBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _status = $v.status;
      _tripId = $v.tripId;
      _location = $v.location?.toBuilder();
      _eventTime = $v.eventTime;
      _createdAt = $v.createdAt;
      _notified = $v.notified;
      _escalated = $v.escalated;
      _trackingUrl = $v.trackingUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SosAlert other) {
    _$v = other as _$SosAlert;
  }

  @override
  void update(void Function(SosAlertBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SosAlert build() => _build();

  _$SosAlert _build() {
    _$SosAlert _$result;
    try {
      _$result = _$v ??
          _$SosAlert._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'SosAlert', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'SosAlert', 'type'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'SosAlert', 'status'),
            tripId: tripId,
            location: _location?.build(),
            eventTime: eventTime,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'SosAlert', 'createdAt'),
            notified: BuiltValueNullFieldError.checkNotNull(
                notified, r'SosAlert', 'notified'),
            escalated: escalated,
            trackingUrl: trackingUrl,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'location';
        _location?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SosAlert', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
