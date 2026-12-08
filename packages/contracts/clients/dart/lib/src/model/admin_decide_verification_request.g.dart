// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_decide_verification_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminDecideVerificationRequest extends AdminDecideVerificationRequest {
  @override
  final String? rejectionCode;

  factory _$AdminDecideVerificationRequest(
          [void Function(AdminDecideVerificationRequestBuilder)? updates]) =>
      (AdminDecideVerificationRequestBuilder()..update(updates))._build();

  _$AdminDecideVerificationRequest._({this.rejectionCode}) : super._();
  @override
  AdminDecideVerificationRequest rebuild(
          void Function(AdminDecideVerificationRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminDecideVerificationRequestBuilder toBuilder() =>
      AdminDecideVerificationRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminDecideVerificationRequest &&
        rejectionCode == other.rejectionCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rejectionCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminDecideVerificationRequest')
          ..add('rejectionCode', rejectionCode))
        .toString();
  }
}

class AdminDecideVerificationRequestBuilder
    implements
        Builder<AdminDecideVerificationRequest,
            AdminDecideVerificationRequestBuilder> {
  _$AdminDecideVerificationRequest? _$v;

  String? _rejectionCode;
  String? get rejectionCode => _$this._rejectionCode;
  set rejectionCode(String? rejectionCode) =>
      _$this._rejectionCode = rejectionCode;

  AdminDecideVerificationRequestBuilder() {
    AdminDecideVerificationRequest._defaults(this);
  }

  AdminDecideVerificationRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rejectionCode = $v.rejectionCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminDecideVerificationRequest other) {
    _$v = other as _$AdminDecideVerificationRequest;
  }

  @override
  void update(void Function(AdminDecideVerificationRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminDecideVerificationRequest build() => _build();

  _$AdminDecideVerificationRequest _build() {
    final _$result = _$v ??
        _$AdminDecideVerificationRequest._(
          rejectionCode: rejectionCode,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
