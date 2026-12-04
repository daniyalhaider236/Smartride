// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_driver_profile200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetDriverProfile200Response extends GetDriverProfile200Response {
  @override
  final DriverProfile? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetDriverProfile200Response(
          [void Function(GetDriverProfile200ResponseBuilder)? updates]) =>
      (GetDriverProfile200ResponseBuilder()..update(updates))._build();

  _$GetDriverProfile200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetDriverProfile200Response rebuild(
          void Function(GetDriverProfile200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetDriverProfile200ResponseBuilder toBuilder() =>
      GetDriverProfile200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetDriverProfile200Response &&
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
    return (newBuiltValueToStringHelper(r'GetDriverProfile200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetDriverProfile200ResponseBuilder
    implements
        Builder<GetDriverProfile200Response,
            GetDriverProfile200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetDriverProfile200Response? _$v;

  DriverProfileBuilder? _data;
  DriverProfileBuilder get data => _$this._data ??= DriverProfileBuilder();
  set data(covariant DriverProfileBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetDriverProfile200ResponseBuilder() {
    GetDriverProfile200Response._defaults(this);
  }

  GetDriverProfile200ResponseBuilder get _$this {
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
  void replace(covariant GetDriverProfile200Response other) {
    _$v = other as _$GetDriverProfile200Response;
  }

  @override
  void update(void Function(GetDriverProfile200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetDriverProfile200Response build() => _build();

  _$GetDriverProfile200Response _build() {
    _$GetDriverProfile200Response _$result;
    try {
      _$result = _$v ??
          _$GetDriverProfile200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetDriverProfile200Response', 'success'),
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
            r'GetDriverProfile200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
