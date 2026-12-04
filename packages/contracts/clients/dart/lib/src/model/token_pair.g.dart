// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_pair.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TokenPairTokenTypeEnum _$tokenPairTokenTypeEnum_bearer =
    const TokenPairTokenTypeEnum._('bearer');

TokenPairTokenTypeEnum _$tokenPairTokenTypeEnumValueOf(String name) {
  switch (name) {
    case 'bearer':
      return _$tokenPairTokenTypeEnum_bearer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TokenPairTokenTypeEnum> _$tokenPairTokenTypeEnumValues =
    BuiltSet<TokenPairTokenTypeEnum>(const <TokenPairTokenTypeEnum>[
  _$tokenPairTokenTypeEnum_bearer,
]);

Serializer<TokenPairTokenTypeEnum> _$tokenPairTokenTypeEnumSerializer =
    _$TokenPairTokenTypeEnumSerializer();

class _$TokenPairTokenTypeEnumSerializer
    implements PrimitiveSerializer<TokenPairTokenTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'bearer': 'bearer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'bearer': 'bearer',
  };

  @override
  final Iterable<Type> types = const <Type>[TokenPairTokenTypeEnum];
  @override
  final String wireName = 'TokenPairTokenTypeEnum';

  @override
  Object serialize(Serializers serializers, TokenPairTokenTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TokenPairTokenTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TokenPairTokenTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TokenPair extends TokenPair {
  @override
  final String accessToken;
  @override
  final String refreshToken;
  @override
  final TokenPairTokenTypeEnum? tokenType;
  @override
  final int accessExpiresIn;
  @override
  final User user;

  factory _$TokenPair([void Function(TokenPairBuilder)? updates]) =>
      (TokenPairBuilder()..update(updates))._build();

  _$TokenPair._(
      {required this.accessToken,
      required this.refreshToken,
      this.tokenType,
      required this.accessExpiresIn,
      required this.user})
      : super._();
  @override
  TokenPair rebuild(void Function(TokenPairBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenPairBuilder toBuilder() => TokenPairBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenPair &&
        accessToken == other.accessToken &&
        refreshToken == other.refreshToken &&
        tokenType == other.tokenType &&
        accessExpiresIn == other.accessExpiresIn &&
        user == other.user;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accessToken.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jc(_$hash, tokenType.hashCode);
    _$hash = $jc(_$hash, accessExpiresIn.hashCode);
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenPair')
          ..add('accessToken', accessToken)
          ..add('refreshToken', refreshToken)
          ..add('tokenType', tokenType)
          ..add('accessExpiresIn', accessExpiresIn)
          ..add('user', user))
        .toString();
  }
}

class TokenPairBuilder implements Builder<TokenPair, TokenPairBuilder> {
  _$TokenPair? _$v;

  String? _accessToken;
  String? get accessToken => _$this._accessToken;
  set accessToken(String? accessToken) => _$this._accessToken = accessToken;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  TokenPairTokenTypeEnum? _tokenType;
  TokenPairTokenTypeEnum? get tokenType => _$this._tokenType;
  set tokenType(TokenPairTokenTypeEnum? tokenType) =>
      _$this._tokenType = tokenType;

  int? _accessExpiresIn;
  int? get accessExpiresIn => _$this._accessExpiresIn;
  set accessExpiresIn(int? accessExpiresIn) =>
      _$this._accessExpiresIn = accessExpiresIn;

  UserBuilder? _user;
  UserBuilder get user => _$this._user ??= UserBuilder();
  set user(UserBuilder? user) => _$this._user = user;

  TokenPairBuilder() {
    TokenPair._defaults(this);
  }

  TokenPairBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accessToken = $v.accessToken;
      _refreshToken = $v.refreshToken;
      _tokenType = $v.tokenType;
      _accessExpiresIn = $v.accessExpiresIn;
      _user = $v.user.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenPair other) {
    _$v = other as _$TokenPair;
  }

  @override
  void update(void Function(TokenPairBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenPair build() => _build();

  _$TokenPair _build() {
    _$TokenPair _$result;
    try {
      _$result = _$v ??
          _$TokenPair._(
            accessToken: BuiltValueNullFieldError.checkNotNull(
                accessToken, r'TokenPair', 'accessToken'),
            refreshToken: BuiltValueNullFieldError.checkNotNull(
                refreshToken, r'TokenPair', 'refreshToken'),
            tokenType: tokenType,
            accessExpiresIn: BuiltValueNullFieldError.checkNotNull(
                accessExpiresIn, r'TokenPair', 'accessExpiresIn'),
            user: user.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TokenPair', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
