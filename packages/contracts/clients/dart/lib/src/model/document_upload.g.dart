// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_upload.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DocumentUpload extends DocumentUpload {
  @override
  final String key;
  @override
  final String uploadUrl;
  @override
  final DateTime expiresAt;
  @override
  final int maxBytes;

  factory _$DocumentUpload([void Function(DocumentUploadBuilder)? updates]) =>
      (DocumentUploadBuilder()..update(updates))._build();

  _$DocumentUpload._(
      {required this.key,
      required this.uploadUrl,
      required this.expiresAt,
      required this.maxBytes})
      : super._();
  @override
  DocumentUpload rebuild(void Function(DocumentUploadBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DocumentUploadBuilder toBuilder() => DocumentUploadBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DocumentUpload &&
        key == other.key &&
        uploadUrl == other.uploadUrl &&
        expiresAt == other.expiresAt &&
        maxBytes == other.maxBytes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, key.hashCode);
    _$hash = $jc(_$hash, uploadUrl.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, maxBytes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DocumentUpload')
          ..add('key', key)
          ..add('uploadUrl', uploadUrl)
          ..add('expiresAt', expiresAt)
          ..add('maxBytes', maxBytes))
        .toString();
  }
}

class DocumentUploadBuilder
    implements Builder<DocumentUpload, DocumentUploadBuilder> {
  _$DocumentUpload? _$v;

  String? _key;
  String? get key => _$this._key;
  set key(String? key) => _$this._key = key;

  String? _uploadUrl;
  String? get uploadUrl => _$this._uploadUrl;
  set uploadUrl(String? uploadUrl) => _$this._uploadUrl = uploadUrl;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  int? _maxBytes;
  int? get maxBytes => _$this._maxBytes;
  set maxBytes(int? maxBytes) => _$this._maxBytes = maxBytes;

  DocumentUploadBuilder() {
    DocumentUpload._defaults(this);
  }

  DocumentUploadBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _key = $v.key;
      _uploadUrl = $v.uploadUrl;
      _expiresAt = $v.expiresAt;
      _maxBytes = $v.maxBytes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DocumentUpload other) {
    _$v = other as _$DocumentUpload;
  }

  @override
  void update(void Function(DocumentUploadBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DocumentUpload build() => _build();

  _$DocumentUpload _build() {
    final _$result = _$v ??
        _$DocumentUpload._(
          key: BuiltValueNullFieldError.checkNotNull(
              key, r'DocumentUpload', 'key'),
          uploadUrl: BuiltValueNullFieldError.checkNotNull(
              uploadUrl, r'DocumentUpload', 'uploadUrl'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'DocumentUpload', 'expiresAt'),
          maxBytes: BuiltValueNullFieldError.checkNotNull(
              maxBytes, r'DocumentUpload', 'maxBytes'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
