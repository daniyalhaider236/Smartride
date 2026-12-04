// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_exchange_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FirebaseExchangeRequest extends FirebaseExchangeRequest {
  @override
  final String firebaseIdToken;
  @override
  final String? deviceId;

  factory _$FirebaseExchangeRequest(
          [void Function(FirebaseExchangeRequestBuilder)? updates]) =>
      (FirebaseExchangeRequestBuilder()..update(updates))._build();

  _$FirebaseExchangeRequest._({required this.firebaseIdToken, this.deviceId})
      : super._();
  @override
  FirebaseExchangeRequest rebuild(
          void Function(FirebaseExchangeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FirebaseExchangeRequestBuilder toBuilder() =>
      FirebaseExchangeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FirebaseExchangeRequest &&
        firebaseIdToken == other.firebaseIdToken &&
        deviceId == other.deviceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, firebaseIdToken.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FirebaseExchangeRequest')
          ..add('firebaseIdToken', firebaseIdToken)
          ..add('deviceId', deviceId))
        .toString();
  }
}

class FirebaseExchangeRequestBuilder
    implements
        Builder<FirebaseExchangeRequest, FirebaseExchangeRequestBuilder> {
  _$FirebaseExchangeRequest? _$v;

  String? _firebaseIdToken;
  String? get firebaseIdToken => _$this._firebaseIdToken;
  set firebaseIdToken(String? firebaseIdToken) =>
      _$this._firebaseIdToken = firebaseIdToken;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  FirebaseExchangeRequestBuilder() {
    FirebaseExchangeRequest._defaults(this);
  }

  FirebaseExchangeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _firebaseIdToken = $v.firebaseIdToken;
      _deviceId = $v.deviceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FirebaseExchangeRequest other) {
    _$v = other as _$FirebaseExchangeRequest;
  }

  @override
  void update(void Function(FirebaseExchangeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FirebaseExchangeRequest build() => _build();

  _$FirebaseExchangeRequest _build() {
    final _$result = _$v ??
        _$FirebaseExchangeRequest._(
          firebaseIdToken: BuiltValueNullFieldError.checkNotNull(
              firebaseIdToken, r'FirebaseExchangeRequest', 'firebaseIdToken'),
          deviceId: deviceId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
