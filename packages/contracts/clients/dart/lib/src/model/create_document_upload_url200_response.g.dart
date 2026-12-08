// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_document_upload_url200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateDocumentUploadUrl200Response
    extends CreateDocumentUploadUrl200Response {
  @override
  final DocumentUpload? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$CreateDocumentUploadUrl200Response(
          [void Function(CreateDocumentUploadUrl200ResponseBuilder)?
              updates]) =>
      (CreateDocumentUploadUrl200ResponseBuilder()..update(updates))._build();

  _$CreateDocumentUploadUrl200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  CreateDocumentUploadUrl200Response rebuild(
          void Function(CreateDocumentUploadUrl200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateDocumentUploadUrl200ResponseBuilder toBuilder() =>
      CreateDocumentUploadUrl200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateDocumentUploadUrl200Response &&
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
    return (newBuiltValueToStringHelper(r'CreateDocumentUploadUrl200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class CreateDocumentUploadUrl200ResponseBuilder
    implements
        Builder<CreateDocumentUploadUrl200Response,
            CreateDocumentUploadUrl200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$CreateDocumentUploadUrl200Response? _$v;

  DocumentUploadBuilder? _data;
  DocumentUploadBuilder get data => _$this._data ??= DocumentUploadBuilder();
  set data(covariant DocumentUploadBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  CreateDocumentUploadUrl200ResponseBuilder() {
    CreateDocumentUploadUrl200Response._defaults(this);
  }

  CreateDocumentUploadUrl200ResponseBuilder get _$this {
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
  void replace(covariant CreateDocumentUploadUrl200Response other) {
    _$v = other as _$CreateDocumentUploadUrl200Response;
  }

  @override
  void update(
      void Function(CreateDocumentUploadUrl200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateDocumentUploadUrl200Response build() => _build();

  _$CreateDocumentUploadUrl200Response _build() {
    _$CreateDocumentUploadUrl200Response _$result;
    try {
      _$result = _$v ??
          _$CreateDocumentUploadUrl200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'CreateDocumentUploadUrl200Response', 'success'),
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
            r'CreateDocumentUploadUrl200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
