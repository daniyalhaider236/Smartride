// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_reveal_phone_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminRevealPhoneRequest extends AdminRevealPhoneRequest {
  @override
  final String reason;

  factory _$AdminRevealPhoneRequest(
          [void Function(AdminRevealPhoneRequestBuilder)? updates]) =>
      (AdminRevealPhoneRequestBuilder()..update(updates))._build();

  _$AdminRevealPhoneRequest._({required this.reason}) : super._();
  @override
  AdminRevealPhoneRequest rebuild(
          void Function(AdminRevealPhoneRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminRevealPhoneRequestBuilder toBuilder() =>
      AdminRevealPhoneRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminRevealPhoneRequest && reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminRevealPhoneRequest')
          ..add('reason', reason))
        .toString();
  }
}

class AdminRevealPhoneRequestBuilder
    implements
        Builder<AdminRevealPhoneRequest, AdminRevealPhoneRequestBuilder> {
  _$AdminRevealPhoneRequest? _$v;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  AdminRevealPhoneRequestBuilder() {
    AdminRevealPhoneRequest._defaults(this);
  }

  AdminRevealPhoneRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminRevealPhoneRequest other) {
    _$v = other as _$AdminRevealPhoneRequest;
  }

  @override
  void update(void Function(AdminRevealPhoneRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminRevealPhoneRequest build() => _build();

  _$AdminRevealPhoneRequest _build() {
    final _$result = _$v ??
        _$AdminRevealPhoneRequest._(
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'AdminRevealPhoneRequest', 'reason'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
