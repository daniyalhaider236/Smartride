// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_me200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetMe200Response extends GetMe200Response {
  @override
  final User? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetMe200Response(
          [void Function(GetMe200ResponseBuilder)? updates]) =>
      (GetMe200ResponseBuilder()..update(updates))._build();

  _$GetMe200Response._({this.data, required this.success, required this.meta})
      : super._();
  @override
  GetMe200Response rebuild(void Function(GetMe200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetMe200ResponseBuilder toBuilder() =>
      GetMe200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetMe200Response &&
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
    return (newBuiltValueToStringHelper(r'GetMe200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetMe200ResponseBuilder
    implements
        Builder<GetMe200Response, GetMe200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetMe200Response? _$v;

  UserBuilder? _data;
  UserBuilder get data => _$this._data ??= UserBuilder();
  set data(covariant UserBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetMe200ResponseBuilder() {
    GetMe200Response._defaults(this);
  }

  GetMe200ResponseBuilder get _$this {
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
  void replace(covariant GetMe200Response other) {
    _$v = other as _$GetMe200Response;
  }

  @override
  void update(void Function(GetMe200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetMe200Response build() => _build();

  _$GetMe200Response _build() {
    _$GetMe200Response _$result;
    try {
      _$result = _$v ??
          _$GetMe200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetMe200Response', 'success'),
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
            r'GetMe200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
