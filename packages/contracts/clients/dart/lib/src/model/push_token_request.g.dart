// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_token_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PushTokenRequestPlatformEnum _$pushTokenRequestPlatformEnum_android =
    const PushTokenRequestPlatformEnum._('android');
const PushTokenRequestPlatformEnum _$pushTokenRequestPlatformEnum_ios =
    const PushTokenRequestPlatformEnum._('ios');

PushTokenRequestPlatformEnum _$pushTokenRequestPlatformEnumValueOf(
    String name) {
  switch (name) {
    case 'android':
      return _$pushTokenRequestPlatformEnum_android;
    case 'ios':
      return _$pushTokenRequestPlatformEnum_ios;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PushTokenRequestPlatformEnum>
    _$pushTokenRequestPlatformEnumValues =
    BuiltSet<PushTokenRequestPlatformEnum>(const <PushTokenRequestPlatformEnum>[
  _$pushTokenRequestPlatformEnum_android,
  _$pushTokenRequestPlatformEnum_ios,
]);

Serializer<PushTokenRequestPlatformEnum>
    _$pushTokenRequestPlatformEnumSerializer =
    _$PushTokenRequestPlatformEnumSerializer();

class _$PushTokenRequestPlatformEnumSerializer
    implements PrimitiveSerializer<PushTokenRequestPlatformEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'android': 'android',
    'ios': 'ios',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'android': 'android',
    'ios': 'ios',
  };

  @override
  final Iterable<Type> types = const <Type>[PushTokenRequestPlatformEnum];
  @override
  final String wireName = 'PushTokenRequestPlatformEnum';

  @override
  Object serialize(Serializers serializers, PushTokenRequestPlatformEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PushTokenRequestPlatformEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PushTokenRequestPlatformEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PushTokenRequest extends PushTokenRequest {
  @override
  final String deviceId;
  @override
  final String token;
  @override
  final PushTokenRequestPlatformEnum? platform;

  factory _$PushTokenRequest(
          [void Function(PushTokenRequestBuilder)? updates]) =>
      (PushTokenRequestBuilder()..update(updates))._build();

  _$PushTokenRequest._(
      {required this.deviceId, required this.token, this.platform})
      : super._();
  @override
  PushTokenRequest rebuild(void Function(PushTokenRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushTokenRequestBuilder toBuilder() =>
      PushTokenRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushTokenRequest &&
        deviceId == other.deviceId &&
        token == other.token &&
        platform == other.platform;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, platform.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushTokenRequest')
          ..add('deviceId', deviceId)
          ..add('token', token)
          ..add('platform', platform))
        .toString();
  }
}

class PushTokenRequestBuilder
    implements Builder<PushTokenRequest, PushTokenRequestBuilder> {
  _$PushTokenRequest? _$v;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  PushTokenRequestPlatformEnum? _platform;
  PushTokenRequestPlatformEnum? get platform => _$this._platform;
  set platform(PushTokenRequestPlatformEnum? platform) =>
      _$this._platform = platform;

  PushTokenRequestBuilder() {
    PushTokenRequest._defaults(this);
  }

  PushTokenRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deviceId = $v.deviceId;
      _token = $v.token;
      _platform = $v.platform;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushTokenRequest other) {
    _$v = other as _$PushTokenRequest;
  }

  @override
  void update(void Function(PushTokenRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushTokenRequest build() => _build();

  _$PushTokenRequest _build() {
    final _$result = _$v ??
        _$PushTokenRequest._(
          deviceId: BuiltValueNullFieldError.checkNotNull(
              deviceId, r'PushTokenRequest', 'deviceId'),
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'PushTokenRequest', 'token'),
          platform: platform,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
