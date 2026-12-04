// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_sample.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LocationSample extends LocationSample {
  @override
  final int seq;
  @override
  final DateTime eventTime;
  @override
  final double lat;
  @override
  final double lng;
  @override
  final num? accuracyM;
  @override
  final num? speedMps;
  @override
  final num? headingDeg;

  factory _$LocationSample([void Function(LocationSampleBuilder)? updates]) =>
      (LocationSampleBuilder()..update(updates))._build();

  _$LocationSample._(
      {required this.seq,
      required this.eventTime,
      required this.lat,
      required this.lng,
      this.accuracyM,
      this.speedMps,
      this.headingDeg})
      : super._();
  @override
  LocationSample rebuild(void Function(LocationSampleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LocationSampleBuilder toBuilder() => LocationSampleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LocationSample &&
        seq == other.seq &&
        eventTime == other.eventTime &&
        lat == other.lat &&
        lng == other.lng &&
        accuracyM == other.accuracyM &&
        speedMps == other.speedMps &&
        headingDeg == other.headingDeg;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, seq.hashCode);
    _$hash = $jc(_$hash, eventTime.hashCode);
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lng.hashCode);
    _$hash = $jc(_$hash, accuracyM.hashCode);
    _$hash = $jc(_$hash, speedMps.hashCode);
    _$hash = $jc(_$hash, headingDeg.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LocationSample')
          ..add('seq', seq)
          ..add('eventTime', eventTime)
          ..add('lat', lat)
          ..add('lng', lng)
          ..add('accuracyM', accuracyM)
          ..add('speedMps', speedMps)
          ..add('headingDeg', headingDeg))
        .toString();
  }
}

class LocationSampleBuilder
    implements Builder<LocationSample, LocationSampleBuilder> {
  _$LocationSample? _$v;

  int? _seq;
  int? get seq => _$this._seq;
  set seq(int? seq) => _$this._seq = seq;

  DateTime? _eventTime;
  DateTime? get eventTime => _$this._eventTime;
  set eventTime(DateTime? eventTime) => _$this._eventTime = eventTime;

  double? _lat;
  double? get lat => _$this._lat;
  set lat(double? lat) => _$this._lat = lat;

  double? _lng;
  double? get lng => _$this._lng;
  set lng(double? lng) => _$this._lng = lng;

  num? _accuracyM;
  num? get accuracyM => _$this._accuracyM;
  set accuracyM(num? accuracyM) => _$this._accuracyM = accuracyM;

  num? _speedMps;
  num? get speedMps => _$this._speedMps;
  set speedMps(num? speedMps) => _$this._speedMps = speedMps;

  num? _headingDeg;
  num? get headingDeg => _$this._headingDeg;
  set headingDeg(num? headingDeg) => _$this._headingDeg = headingDeg;

  LocationSampleBuilder() {
    LocationSample._defaults(this);
  }

  LocationSampleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _seq = $v.seq;
      _eventTime = $v.eventTime;
      _lat = $v.lat;
      _lng = $v.lng;
      _accuracyM = $v.accuracyM;
      _speedMps = $v.speedMps;
      _headingDeg = $v.headingDeg;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LocationSample other) {
    _$v = other as _$LocationSample;
  }

  @override
  void update(void Function(LocationSampleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LocationSample build() => _build();

  _$LocationSample _build() {
    final _$result = _$v ??
        _$LocationSample._(
          seq: BuiltValueNullFieldError.checkNotNull(
              seq, r'LocationSample', 'seq'),
          eventTime: BuiltValueNullFieldError.checkNotNull(
              eventTime, r'LocationSample', 'eventTime'),
          lat: BuiltValueNullFieldError.checkNotNull(
              lat, r'LocationSample', 'lat'),
          lng: BuiltValueNullFieldError.checkNotNull(
              lng, r'LocationSample', 'lng'),
          accuracyM: accuracyM,
          speedMps: speedMps,
          headingDeg: headingDeg,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
