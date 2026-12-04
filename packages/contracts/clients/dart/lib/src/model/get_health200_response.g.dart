// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_health200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetHealth200Response extends GetHealth200Response {
  @override
  final Health? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetHealth200Response(
          [void Function(GetHealth200ResponseBuilder)? updates]) =>
      (GetHealth200ResponseBuilder()..update(updates))._build();

  _$GetHealth200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetHealth200Response rebuild(
          void Function(GetHealth200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetHealth200ResponseBuilder toBuilder() =>
      GetHealth200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetHealth200Response &&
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
    return (newBuiltValueToStringHelper(r'GetHealth200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetHealth200ResponseBuilder
    implements
        Builder<GetHealth200Response, GetHealth200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetHealth200Response? _$v;

  HealthBuilder? _data;
  HealthBuilder get data => _$this._data ??= HealthBuilder();
  set data(covariant HealthBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetHealth200ResponseBuilder() {
    GetHealth200Response._defaults(this);
  }

  GetHealth200ResponseBuilder get _$this {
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
  void replace(covariant GetHealth200Response other) {
    _$v = other as _$GetHealth200Response;
  }

  @override
  void update(void Function(GetHealth200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetHealth200Response build() => _build();

  _$GetHealth200Response _build() {
    _$GetHealth200Response _$result;
    try {
      _$result = _$v ??
          _$GetHealth200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetHealth200Response', 'success'),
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
            r'GetHealth200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
