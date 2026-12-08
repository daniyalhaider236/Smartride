// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_wallet200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetWallet200Response extends GetWallet200Response {
  @override
  final Wallet? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetWallet200Response(
          [void Function(GetWallet200ResponseBuilder)? updates]) =>
      (GetWallet200ResponseBuilder()..update(updates))._build();

  _$GetWallet200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetWallet200Response rebuild(
          void Function(GetWallet200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetWallet200ResponseBuilder toBuilder() =>
      GetWallet200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetWallet200Response &&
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
    return (newBuiltValueToStringHelper(r'GetWallet200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetWallet200ResponseBuilder
    implements
        Builder<GetWallet200Response, GetWallet200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetWallet200Response? _$v;

  WalletBuilder? _data;
  WalletBuilder get data => _$this._data ??= WalletBuilder();
  set data(covariant WalletBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetWallet200ResponseBuilder() {
    GetWallet200Response._defaults(this);
  }

  GetWallet200ResponseBuilder get _$this {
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
  void replace(covariant GetWallet200Response other) {
    _$v = other as _$GetWallet200Response;
  }

  @override
  void update(void Function(GetWallet200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetWallet200Response build() => _build();

  _$GetWallet200Response _build() {
    _$GetWallet200Response _$result;
    try {
      _$result = _$v ??
          _$GetWallet200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetWallet200Response', 'success'),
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
            r'GetWallet200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
