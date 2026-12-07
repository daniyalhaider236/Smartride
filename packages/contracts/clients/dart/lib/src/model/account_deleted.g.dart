// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_deleted.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountDeleted extends AccountDeleted {
  @override
  final bool deleted;

  factory _$AccountDeleted([void Function(AccountDeletedBuilder)? updates]) =>
      (AccountDeletedBuilder()..update(updates))._build();

  _$AccountDeleted._({required this.deleted}) : super._();
  @override
  AccountDeleted rebuild(void Function(AccountDeletedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountDeletedBuilder toBuilder() => AccountDeletedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountDeleted && deleted == other.deleted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deleted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountDeleted')
          ..add('deleted', deleted))
        .toString();
  }
}

class AccountDeletedBuilder
    implements Builder<AccountDeleted, AccountDeletedBuilder> {
  _$AccountDeleted? _$v;

  bool? _deleted;
  bool? get deleted => _$this._deleted;
  set deleted(bool? deleted) => _$this._deleted = deleted;

  AccountDeletedBuilder() {
    AccountDeleted._defaults(this);
  }

  AccountDeletedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deleted = $v.deleted;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountDeleted other) {
    _$v = other as _$AccountDeleted;
  }

  @override
  void update(void Function(AccountDeletedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountDeleted build() => _build();

  _$AccountDeleted _build() {
    final _$result = _$v ??
        _$AccountDeleted._(
          deleted: BuiltValueNullFieldError.checkNotNull(
              deleted, r'AccountDeleted', 'deleted'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
