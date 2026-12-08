// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_driver_documents200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetDriverDocuments200Response extends GetDriverDocuments200Response {
  @override
  final DriverVerification? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetDriverDocuments200Response(
          [void Function(GetDriverDocuments200ResponseBuilder)? updates]) =>
      (GetDriverDocuments200ResponseBuilder()..update(updates))._build();

  _$GetDriverDocuments200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetDriverDocuments200Response rebuild(
          void Function(GetDriverDocuments200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetDriverDocuments200ResponseBuilder toBuilder() =>
      GetDriverDocuments200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetDriverDocuments200Response &&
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
    return (newBuiltValueToStringHelper(r'GetDriverDocuments200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetDriverDocuments200ResponseBuilder
    implements
        Builder<GetDriverDocuments200Response,
            GetDriverDocuments200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetDriverDocuments200Response? _$v;

  DriverVerificationBuilder? _data;
  DriverVerificationBuilder get data =>
      _$this._data ??= DriverVerificationBuilder();
  set data(covariant DriverVerificationBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetDriverDocuments200ResponseBuilder() {
    GetDriverDocuments200Response._defaults(this);
  }

  GetDriverDocuments200ResponseBuilder get _$this {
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
  void replace(covariant GetDriverDocuments200Response other) {
    _$v = other as _$GetDriverDocuments200Response;
  }

  @override
  void update(void Function(GetDriverDocuments200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetDriverDocuments200Response build() => _build();

  _$GetDriverDocuments200Response _build() {
    _$GetDriverDocuments200Response _$result;
    try {
      _$result = _$v ??
          _$GetDriverDocuments200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetDriverDocuments200Response', 'success'),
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
            r'GetDriverDocuments200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
