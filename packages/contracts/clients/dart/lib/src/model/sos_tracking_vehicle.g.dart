// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_tracking_vehicle.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SosTrackingVehicle extends SosTrackingVehicle {
  @override
  final num? lat;
  @override
  final num? lng;
  @override
  final DateTime? at;
  @override
  final String? tripStatus;

  factory _$SosTrackingVehicle(
          [void Function(SosTrackingVehicleBuilder)? updates]) =>
      (SosTrackingVehicleBuilder()..update(updates))._build();

  _$SosTrackingVehicle._({this.lat, this.lng, this.at, this.tripStatus})
      : super._();
  @override
  SosTrackingVehicle rebuild(
          void Function(SosTrackingVehicleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SosTrackingVehicleBuilder toBuilder() =>
      SosTrackingVehicleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SosTrackingVehicle &&
        lat == other.lat &&
        lng == other.lng &&
        at == other.at &&
        tripStatus == other.tripStatus;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lng.hashCode);
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jc(_$hash, tripStatus.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SosTrackingVehicle')
          ..add('lat', lat)
          ..add('lng', lng)
          ..add('at', at)
          ..add('tripStatus', tripStatus))
        .toString();
  }
}

class SosTrackingVehicleBuilder
    implements Builder<SosTrackingVehicle, SosTrackingVehicleBuilder> {
  _$SosTrackingVehicle? _$v;

  num? _lat;
  num? get lat => _$this._lat;
  set lat(num? lat) => _$this._lat = lat;

  num? _lng;
  num? get lng => _$this._lng;
  set lng(num? lng) => _$this._lng = lng;

  DateTime? _at;
  DateTime? get at => _$this._at;
  set at(DateTime? at) => _$this._at = at;

  String? _tripStatus;
  String? get tripStatus => _$this._tripStatus;
  set tripStatus(String? tripStatus) => _$this._tripStatus = tripStatus;

  SosTrackingVehicleBuilder() {
    SosTrackingVehicle._defaults(this);
  }

  SosTrackingVehicleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _lat = $v.lat;
      _lng = $v.lng;
      _at = $v.at;
      _tripStatus = $v.tripStatus;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SosTrackingVehicle other) {
    _$v = other as _$SosTrackingVehicle;
  }

  @override
  void update(void Function(SosTrackingVehicleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SosTrackingVehicle build() => _build();

  _$SosTrackingVehicle _build() {
    final _$result = _$v ??
        _$SosTrackingVehicle._(
          lat: lat,
          lng: lng,
          at: at,
          tripStatus: tripStatus,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
