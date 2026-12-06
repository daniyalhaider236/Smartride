// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SosRequest extends SosRequest {
  @override
  final String clientEventId;
  @override
  final String? tripId;
  @override
  final double? lat;
  @override
  final double? lng;
  @override
  final DateTime? eventTime;

  factory _$SosRequest([void Function(SosRequestBuilder)? updates]) =>
      (SosRequestBuilder()..update(updates))._build();

  _$SosRequest._(
      {required this.clientEventId,
      this.tripId,
      this.lat,
      this.lng,
      this.eventTime})
      : super._();
  @override
  SosRequest rebuild(void Function(SosRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SosRequestBuilder toBuilder() => SosRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SosRequest &&
        clientEventId == other.clientEventId &&
        tripId == other.tripId &&
        lat == other.lat &&
        lng == other.lng &&
        eventTime == other.eventTime;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientEventId.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lng.hashCode);
    _$hash = $jc(_$hash, eventTime.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SosRequest')
          ..add('clientEventId', clientEventId)
          ..add('tripId', tripId)
          ..add('lat', lat)
          ..add('lng', lng)
          ..add('eventTime', eventTime))
        .toString();
  }
}

class SosRequestBuilder implements Builder<SosRequest, SosRequestBuilder> {
  _$SosRequest? _$v;

  String? _clientEventId;
  String? get clientEventId => _$this._clientEventId;
  set clientEventId(String? clientEventId) =>
      _$this._clientEventId = clientEventId;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  double? _lat;
  double? get lat => _$this._lat;
  set lat(double? lat) => _$this._lat = lat;

  double? _lng;
  double? get lng => _$this._lng;
  set lng(double? lng) => _$this._lng = lng;

  DateTime? _eventTime;
  DateTime? get eventTime => _$this._eventTime;
  set eventTime(DateTime? eventTime) => _$this._eventTime = eventTime;

  SosRequestBuilder() {
    SosRequest._defaults(this);
  }

  SosRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientEventId = $v.clientEventId;
      _tripId = $v.tripId;
      _lat = $v.lat;
      _lng = $v.lng;
      _eventTime = $v.eventTime;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SosRequest other) {
    _$v = other as _$SosRequest;
  }

  @override
  void update(void Function(SosRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SosRequest build() => _build();

  _$SosRequest _build() {
    final _$result = _$v ??
        _$SosRequest._(
          clientEventId: BuiltValueNullFieldError.checkNotNull(
              clientEventId, r'SosRequest', 'clientEventId'),
          tripId: tripId,
          lat: lat,
          lng: lng,
          eventTime: eventTime,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
