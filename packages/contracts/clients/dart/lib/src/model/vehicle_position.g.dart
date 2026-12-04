// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_position.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$VehiclePosition extends VehiclePosition {
  @override
  final String tripId;
  @override
  final double lat;
  @override
  final double lng;
  @override
  final num? headingDeg;
  @override
  final num? speedMps;
  @override
  final DateTime eventTime;
  @override
  final DateTime receivedAt;

  factory _$VehiclePosition([void Function(VehiclePositionBuilder)? updates]) =>
      (VehiclePositionBuilder()..update(updates))._build();

  _$VehiclePosition._(
      {required this.tripId,
      required this.lat,
      required this.lng,
      this.headingDeg,
      this.speedMps,
      required this.eventTime,
      required this.receivedAt})
      : super._();
  @override
  VehiclePosition rebuild(void Function(VehiclePositionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VehiclePositionBuilder toBuilder() => VehiclePositionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is VehiclePosition &&
        tripId == other.tripId &&
        lat == other.lat &&
        lng == other.lng &&
        headingDeg == other.headingDeg &&
        speedMps == other.speedMps &&
        eventTime == other.eventTime &&
        receivedAt == other.receivedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lng.hashCode);
    _$hash = $jc(_$hash, headingDeg.hashCode);
    _$hash = $jc(_$hash, speedMps.hashCode);
    _$hash = $jc(_$hash, eventTime.hashCode);
    _$hash = $jc(_$hash, receivedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'VehiclePosition')
          ..add('tripId', tripId)
          ..add('lat', lat)
          ..add('lng', lng)
          ..add('headingDeg', headingDeg)
          ..add('speedMps', speedMps)
          ..add('eventTime', eventTime)
          ..add('receivedAt', receivedAt))
        .toString();
  }
}

class VehiclePositionBuilder
    implements Builder<VehiclePosition, VehiclePositionBuilder> {
  _$VehiclePosition? _$v;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  double? _lat;
  double? get lat => _$this._lat;
  set lat(double? lat) => _$this._lat = lat;

  double? _lng;
  double? get lng => _$this._lng;
  set lng(double? lng) => _$this._lng = lng;

  num? _headingDeg;
  num? get headingDeg => _$this._headingDeg;
  set headingDeg(num? headingDeg) => _$this._headingDeg = headingDeg;

  num? _speedMps;
  num? get speedMps => _$this._speedMps;
  set speedMps(num? speedMps) => _$this._speedMps = speedMps;

  DateTime? _eventTime;
  DateTime? get eventTime => _$this._eventTime;
  set eventTime(DateTime? eventTime) => _$this._eventTime = eventTime;

  DateTime? _receivedAt;
  DateTime? get receivedAt => _$this._receivedAt;
  set receivedAt(DateTime? receivedAt) => _$this._receivedAt = receivedAt;

  VehiclePositionBuilder() {
    VehiclePosition._defaults(this);
  }

  VehiclePositionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tripId = $v.tripId;
      _lat = $v.lat;
      _lng = $v.lng;
      _headingDeg = $v.headingDeg;
      _speedMps = $v.speedMps;
      _eventTime = $v.eventTime;
      _receivedAt = $v.receivedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(VehiclePosition other) {
    _$v = other as _$VehiclePosition;
  }

  @override
  void update(void Function(VehiclePositionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  VehiclePosition build() => _build();

  _$VehiclePosition _build() {
    final _$result = _$v ??
        _$VehiclePosition._(
          tripId: BuiltValueNullFieldError.checkNotNull(
              tripId, r'VehiclePosition', 'tripId'),
          lat: BuiltValueNullFieldError.checkNotNull(
              lat, r'VehiclePosition', 'lat'),
          lng: BuiltValueNullFieldError.checkNotNull(
              lng, r'VehiclePosition', 'lng'),
          headingDeg: headingDeg,
          speedMps: speedMps,
          eventTime: BuiltValueNullFieldError.checkNotNull(
              eventTime, r'VehiclePosition', 'eventTime'),
          receivedAt: BuiltValueNullFieldError.checkNotNull(
              receivedAt, r'VehiclePosition', 'receivedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
