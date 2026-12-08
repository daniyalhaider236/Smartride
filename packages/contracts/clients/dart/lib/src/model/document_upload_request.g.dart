// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_upload_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DocumentUploadRequestContentTypeEnum
    _$documentUploadRequestContentTypeEnum_imageSlashJpeg =
    const DocumentUploadRequestContentTypeEnum._('imageSlashJpeg');
const DocumentUploadRequestContentTypeEnum
    _$documentUploadRequestContentTypeEnum_imageSlashPng =
    const DocumentUploadRequestContentTypeEnum._('imageSlashPng');
const DocumentUploadRequestContentTypeEnum
    _$documentUploadRequestContentTypeEnum_imageSlashWebp =
    const DocumentUploadRequestContentTypeEnum._('imageSlashWebp');
const DocumentUploadRequestContentTypeEnum
    _$documentUploadRequestContentTypeEnum_applicationSlashPdf =
    const DocumentUploadRequestContentTypeEnum._('applicationSlashPdf');

DocumentUploadRequestContentTypeEnum
    _$documentUploadRequestContentTypeEnumValueOf(String name) {
  switch (name) {
    case 'imageSlashJpeg':
      return _$documentUploadRequestContentTypeEnum_imageSlashJpeg;
    case 'imageSlashPng':
      return _$documentUploadRequestContentTypeEnum_imageSlashPng;
    case 'imageSlashWebp':
      return _$documentUploadRequestContentTypeEnum_imageSlashWebp;
    case 'applicationSlashPdf':
      return _$documentUploadRequestContentTypeEnum_applicationSlashPdf;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DocumentUploadRequestContentTypeEnum>
    _$documentUploadRequestContentTypeEnumValues = BuiltSet<
        DocumentUploadRequestContentTypeEnum>(const <DocumentUploadRequestContentTypeEnum>[
  _$documentUploadRequestContentTypeEnum_imageSlashJpeg,
  _$documentUploadRequestContentTypeEnum_imageSlashPng,
  _$documentUploadRequestContentTypeEnum_imageSlashWebp,
  _$documentUploadRequestContentTypeEnum_applicationSlashPdf,
]);

Serializer<DocumentUploadRequestContentTypeEnum>
    _$documentUploadRequestContentTypeEnumSerializer =
    _$DocumentUploadRequestContentTypeEnumSerializer();

class _$DocumentUploadRequestContentTypeEnumSerializer
    implements PrimitiveSerializer<DocumentUploadRequestContentTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'imageSlashJpeg': 'image/jpeg',
    'imageSlashPng': 'image/png',
    'imageSlashWebp': 'image/webp',
    'applicationSlashPdf': 'application/pdf',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image/jpeg': 'imageSlashJpeg',
    'image/png': 'imageSlashPng',
    'image/webp': 'imageSlashWebp',
    'application/pdf': 'applicationSlashPdf',
  };

  @override
  final Iterable<Type> types = const <Type>[
    DocumentUploadRequestContentTypeEnum
  ];
  @override
  final String wireName = 'DocumentUploadRequestContentTypeEnum';

  @override
  Object serialize(
          Serializers serializers, DocumentUploadRequestContentTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DocumentUploadRequestContentTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DocumentUploadRequestContentTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DocumentUploadRequest extends DocumentUploadRequest {
  @override
  final DocumentKind kind;
  @override
  final DocumentUploadRequestContentTypeEnum contentType;

  factory _$DocumentUploadRequest(
          [void Function(DocumentUploadRequestBuilder)? updates]) =>
      (DocumentUploadRequestBuilder()..update(updates))._build();

  _$DocumentUploadRequest._({required this.kind, required this.contentType})
      : super._();
  @override
  DocumentUploadRequest rebuild(
          void Function(DocumentUploadRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DocumentUploadRequestBuilder toBuilder() =>
      DocumentUploadRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DocumentUploadRequest &&
        kind == other.kind &&
        contentType == other.contentType;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, contentType.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DocumentUploadRequest')
          ..add('kind', kind)
          ..add('contentType', contentType))
        .toString();
  }
}

class DocumentUploadRequestBuilder
    implements Builder<DocumentUploadRequest, DocumentUploadRequestBuilder> {
  _$DocumentUploadRequest? _$v;

  DocumentKind? _kind;
  DocumentKind? get kind => _$this._kind;
  set kind(DocumentKind? kind) => _$this._kind = kind;

  DocumentUploadRequestContentTypeEnum? _contentType;
  DocumentUploadRequestContentTypeEnum? get contentType => _$this._contentType;
  set contentType(DocumentUploadRequestContentTypeEnum? contentType) =>
      _$this._contentType = contentType;

  DocumentUploadRequestBuilder() {
    DocumentUploadRequest._defaults(this);
  }

  DocumentUploadRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _contentType = $v.contentType;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DocumentUploadRequest other) {
    _$v = other as _$DocumentUploadRequest;
  }

  @override
  void update(void Function(DocumentUploadRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DocumentUploadRequest build() => _build();

  _$DocumentUploadRequest _build() {
    final _$result = _$v ??
        _$DocumentUploadRequest._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'DocumentUploadRequest', 'kind'),
          contentType: BuiltValueNullFieldError.checkNotNull(
              contentType, r'DocumentUploadRequest', 'contentType'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
