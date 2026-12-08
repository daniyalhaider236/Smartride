// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_verification.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DriverVerificationStatusEnum _$driverVerificationStatusEnum_unverified =
    const DriverVerificationStatusEnum._('unverified');
const DriverVerificationStatusEnum _$driverVerificationStatusEnum_pending =
    const DriverVerificationStatusEnum._('pending');
const DriverVerificationStatusEnum _$driverVerificationStatusEnum_approved =
    const DriverVerificationStatusEnum._('approved');
const DriverVerificationStatusEnum _$driverVerificationStatusEnum_rejected =
    const DriverVerificationStatusEnum._('rejected');

DriverVerificationStatusEnum _$driverVerificationStatusEnumValueOf(
    String name) {
  switch (name) {
    case 'unverified':
      return _$driverVerificationStatusEnum_unverified;
    case 'pending':
      return _$driverVerificationStatusEnum_pending;
    case 'approved':
      return _$driverVerificationStatusEnum_approved;
    case 'rejected':
      return _$driverVerificationStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DriverVerificationStatusEnum>
    _$driverVerificationStatusEnumValues =
    BuiltSet<DriverVerificationStatusEnum>(const <DriverVerificationStatusEnum>[
  _$driverVerificationStatusEnum_unverified,
  _$driverVerificationStatusEnum_pending,
  _$driverVerificationStatusEnum_approved,
  _$driverVerificationStatusEnum_rejected,
]);

Serializer<DriverVerificationStatusEnum>
    _$driverVerificationStatusEnumSerializer =
    _$DriverVerificationStatusEnumSerializer();

class _$DriverVerificationStatusEnumSerializer
    implements PrimitiveSerializer<DriverVerificationStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'unverified': 'unverified',
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'unverified': 'unverified',
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[DriverVerificationStatusEnum];
  @override
  final String wireName = 'DriverVerificationStatusEnum';

  @override
  Object serialize(Serializers serializers, DriverVerificationStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DriverVerificationStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DriverVerificationStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DriverVerification extends DriverVerification {
  @override
  final DriverVerificationStatusEnum status;
  @override
  final DateTime? submittedAt;
  @override
  final String? rejectionCode;
  @override
  final String? rejectionReason;
  @override
  final BuiltList<DocumentKind> documents;
  @override
  final BuiltList<DocumentKind> required_;

  factory _$DriverVerification(
          [void Function(DriverVerificationBuilder)? updates]) =>
      (DriverVerificationBuilder()..update(updates))._build();

  _$DriverVerification._(
      {required this.status,
      this.submittedAt,
      this.rejectionCode,
      this.rejectionReason,
      required this.documents,
      required this.required_})
      : super._();
  @override
  DriverVerification rebuild(
          void Function(DriverVerificationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DriverVerificationBuilder toBuilder() =>
      DriverVerificationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DriverVerification &&
        status == other.status &&
        submittedAt == other.submittedAt &&
        rejectionCode == other.rejectionCode &&
        rejectionReason == other.rejectionReason &&
        documents == other.documents &&
        required_ == other.required_;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, submittedAt.hashCode);
    _$hash = $jc(_$hash, rejectionCode.hashCode);
    _$hash = $jc(_$hash, rejectionReason.hashCode);
    _$hash = $jc(_$hash, documents.hashCode);
    _$hash = $jc(_$hash, required_.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DriverVerification')
          ..add('status', status)
          ..add('submittedAt', submittedAt)
          ..add('rejectionCode', rejectionCode)
          ..add('rejectionReason', rejectionReason)
          ..add('documents', documents)
          ..add('required_', required_))
        .toString();
  }
}

class DriverVerificationBuilder
    implements Builder<DriverVerification, DriverVerificationBuilder> {
  _$DriverVerification? _$v;

  DriverVerificationStatusEnum? _status;
  DriverVerificationStatusEnum? get status => _$this._status;
  set status(DriverVerificationStatusEnum? status) => _$this._status = status;

  DateTime? _submittedAt;
  DateTime? get submittedAt => _$this._submittedAt;
  set submittedAt(DateTime? submittedAt) => _$this._submittedAt = submittedAt;

  String? _rejectionCode;
  String? get rejectionCode => _$this._rejectionCode;
  set rejectionCode(String? rejectionCode) =>
      _$this._rejectionCode = rejectionCode;

  String? _rejectionReason;
  String? get rejectionReason => _$this._rejectionReason;
  set rejectionReason(String? rejectionReason) =>
      _$this._rejectionReason = rejectionReason;

  ListBuilder<DocumentKind>? _documents;
  ListBuilder<DocumentKind> get documents =>
      _$this._documents ??= ListBuilder<DocumentKind>();
  set documents(ListBuilder<DocumentKind>? documents) =>
      _$this._documents = documents;

  ListBuilder<DocumentKind>? _required_;
  ListBuilder<DocumentKind> get required_ =>
      _$this._required_ ??= ListBuilder<DocumentKind>();
  set required_(ListBuilder<DocumentKind>? required_) =>
      _$this._required_ = required_;

  DriverVerificationBuilder() {
    DriverVerification._defaults(this);
  }

  DriverVerificationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _submittedAt = $v.submittedAt;
      _rejectionCode = $v.rejectionCode;
      _rejectionReason = $v.rejectionReason;
      _documents = $v.documents.toBuilder();
      _required_ = $v.required_.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DriverVerification other) {
    _$v = other as _$DriverVerification;
  }

  @override
  void update(void Function(DriverVerificationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DriverVerification build() => _build();

  _$DriverVerification _build() {
    _$DriverVerification _$result;
    try {
      _$result = _$v ??
          _$DriverVerification._(
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'DriverVerification', 'status'),
            submittedAt: submittedAt,
            rejectionCode: rejectionCode,
            rejectionReason: rejectionReason,
            documents: documents.build(),
            required_: required_.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'documents';
        documents.build();
        _$failedField = 'required_';
        required_.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DriverVerification', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
