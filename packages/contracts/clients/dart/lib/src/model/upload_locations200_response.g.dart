// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_locations200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UploadLocations200Response extends UploadLocations200Response {
  @override
  final LocationBatchResult? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$UploadLocations200Response(
          [void Function(UploadLocations200ResponseBuilder)? updates]) =>
      (UploadLocations200ResponseBuilder()..update(updates))._build();

  _$UploadLocations200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  UploadLocations200Response rebuild(
          void Function(UploadLocations200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UploadLocations200ResponseBuilder toBuilder() =>
      UploadLocations200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UploadLocations200Response &&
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
    return (newBuiltValueToStringHelper(r'UploadLocations200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class UploadLocations200ResponseBuilder
    implements
        Builder<UploadLocations200Response, UploadLocations200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$UploadLocations200Response? _$v;

  LocationBatchResultBuilder? _data;
  LocationBatchResultBuilder get data =>
      _$this._data ??= LocationBatchResultBuilder();
  set data(covariant LocationBatchResultBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  UploadLocations200ResponseBuilder() {
    UploadLocations200Response._defaults(this);
  }

  UploadLocations200ResponseBuilder get _$this {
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
  void replace(covariant UploadLocations200Response other) {
    _$v = other as _$UploadLocations200Response;
  }

  @override
  void update(void Function(UploadLocations200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UploadLocations200Response build() => _build();

  _$UploadLocations200Response _build() {
    _$UploadLocations200Response _$result;
    try {
      _$result = _$v ??
          _$UploadLocations200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'UploadLocations200Response', 'success'),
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
            r'UploadLocations200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
