// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_firebase_token200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExchangeFirebaseToken200Response
    extends ExchangeFirebaseToken200Response {
  @override
  final TokenPair? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ExchangeFirebaseToken200Response(
          [void Function(ExchangeFirebaseToken200ResponseBuilder)? updates]) =>
      (ExchangeFirebaseToken200ResponseBuilder()..update(updates))._build();

  _$ExchangeFirebaseToken200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ExchangeFirebaseToken200Response rebuild(
          void Function(ExchangeFirebaseToken200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExchangeFirebaseToken200ResponseBuilder toBuilder() =>
      ExchangeFirebaseToken200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExchangeFirebaseToken200Response &&
        data == other.data &&
        success == other.success &&
        meta == other.meta;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jc(_$hash, success.hashCode);
    _$hash = $jc(_$hash, meta.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExchangeFirebaseToken200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ExchangeFirebaseToken200ResponseBuilder
    implements
        Builder<ExchangeFirebaseToken200Response,
            ExchangeFirebaseToken200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ExchangeFirebaseToken200Response? _$v;

  TokenPairBuilder? _data;
  TokenPairBuilder get data => _$this._data ??= TokenPairBuilder();
  set data(covariant TokenPairBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ExchangeFirebaseToken200ResponseBuilder() {
    ExchangeFirebaseToken200Response._defaults(this);
  }

  ExchangeFirebaseToken200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data?.toBuilder();
      _success = $v.success;
      _meta = $v.meta.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant ExchangeFirebaseToken200Response other) {
    _$v = other as _$ExchangeFirebaseToken200Response;
  }

  @override
  void update(void Function(ExchangeFirebaseToken200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExchangeFirebaseToken200Response build() => _build();

  _$ExchangeFirebaseToken200Response _build() {
    _$ExchangeFirebaseToken200Response _$result;
    try {
      _$result = _$v ??
          _$ExchangeFirebaseToken200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ExchangeFirebaseToken200Response', 'success'),
            meta: meta.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        _data?.build();

        _$failedField = 'meta';
        meta.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ExchangeFirebaseToken200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
