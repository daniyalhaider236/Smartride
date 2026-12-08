// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documents_submit.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DocumentsSubmit extends DocumentsSubmit {
  @override
  final String cnicNumber;
  @override
  final String licenceNumber;
  @override
  final BuiltMap<String, String> documents;

  factory _$DocumentsSubmit([void Function(DocumentsSubmitBuilder)? updates]) =>
      (DocumentsSubmitBuilder()..update(updates))._build();

  _$DocumentsSubmit._(
      {required this.cnicNumber,
      required this.licenceNumber,
      required this.documents})
      : super._();
  @override
  DocumentsSubmit rebuild(void Function(DocumentsSubmitBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DocumentsSubmitBuilder toBuilder() => DocumentsSubmitBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DocumentsSubmit &&
        cnicNumber == other.cnicNumber &&
        licenceNumber == other.licenceNumber &&
        documents == other.documents;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cnicNumber.hashCode);
    _$hash = $jc(_$hash, licenceNumber.hashCode);
    _$hash = $jc(_$hash, documents.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DocumentsSubmit')
          ..add('cnicNumber', cnicNumber)
          ..add('licenceNumber', licenceNumber)
          ..add('documents', documents))
        .toString();
  }
}

class DocumentsSubmitBuilder
    implements Builder<DocumentsSubmit, DocumentsSubmitBuilder> {
  _$DocumentsSubmit? _$v;

  String? _cnicNumber;
  String? get cnicNumber => _$this._cnicNumber;
  set cnicNumber(String? cnicNumber) => _$this._cnicNumber = cnicNumber;

  String? _licenceNumber;
  String? get licenceNumber => _$this._licenceNumber;
  set licenceNumber(String? licenceNumber) =>
      _$this._licenceNumber = licenceNumber;

  MapBuilder<String, String>? _documents;
  MapBuilder<String, String> get documents =>
      _$this._documents ??= MapBuilder<String, String>();
  set documents(MapBuilder<String, String>? documents) =>
      _$this._documents = documents;

  DocumentsSubmitBuilder() {
    DocumentsSubmit._defaults(this);
  }

  DocumentsSubmitBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cnicNumber = $v.cnicNumber;
      _licenceNumber = $v.licenceNumber;
      _documents = $v.documents.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DocumentsSubmit other) {
    _$v = other as _$DocumentsSubmit;
  }

  @override
  void update(void Function(DocumentsSubmitBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DocumentsSubmit build() => _build();

  _$DocumentsSubmit _build() {
    _$DocumentsSubmit _$result;
    try {
      _$result = _$v ??
          _$DocumentsSubmit._(
            cnicNumber: BuiltValueNullFieldError.checkNotNull(
                cnicNumber, r'DocumentsSubmit', 'cnicNumber'),
            licenceNumber: BuiltValueNullFieldError.checkNotNull(
                licenceNumber, r'DocumentsSubmit', 'licenceNumber'),
            documents: documents.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'documents';
        documents.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DocumentsSubmit', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
