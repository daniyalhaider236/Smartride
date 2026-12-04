// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$User extends User {
  @override
  final String id;
  @override
  final String? displayName;
  @override
  final bool phoneVerified;
  @override
  final BuiltList<Role> roles;
  @override
  final Role activeRole;
  @override
  final bool isNew;
  @override
  final bool? hasDriverProfile;

  factory _$User([void Function(UserBuilder)? updates]) =>
      (UserBuilder()..update(updates))._build();

  _$User._(
      {required this.id,
      this.displayName,
      required this.phoneVerified,
      required this.roles,
      required this.activeRole,
      required this.isNew,
      this.hasDriverProfile})
      : super._();
  @override
  User rebuild(void Function(UserBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserBuilder toBuilder() => UserBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is User &&
        id == other.id &&
        displayName == other.displayName &&
        phoneVerified == other.phoneVerified &&
        roles == other.roles &&
        activeRole == other.activeRole &&
        isNew == other.isNew &&
        hasDriverProfile == other.hasDriverProfile;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, phoneVerified.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jc(_$hash, activeRole.hashCode);
    _$hash = $jc(_$hash, isNew.hashCode);
    _$hash = $jc(_$hash, hasDriverProfile.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'User')
          ..add('id', id)
          ..add('displayName', displayName)
          ..add('phoneVerified', phoneVerified)
          ..add('roles', roles)
          ..add('activeRole', activeRole)
          ..add('isNew', isNew)
          ..add('hasDriverProfile', hasDriverProfile))
        .toString();
  }
}

class UserBuilder implements Builder<User, UserBuilder> {
  _$User? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  bool? _phoneVerified;
  bool? get phoneVerified => _$this._phoneVerified;
  set phoneVerified(bool? phoneVerified) =>
      _$this._phoneVerified = phoneVerified;

  ListBuilder<Role>? _roles;
  ListBuilder<Role> get roles => _$this._roles ??= ListBuilder<Role>();
  set roles(ListBuilder<Role>? roles) => _$this._roles = roles;

  Role? _activeRole;
  Role? get activeRole => _$this._activeRole;
  set activeRole(Role? activeRole) => _$this._activeRole = activeRole;

  bool? _isNew;
  bool? get isNew => _$this._isNew;
  set isNew(bool? isNew) => _$this._isNew = isNew;

  bool? _hasDriverProfile;
  bool? get hasDriverProfile => _$this._hasDriverProfile;
  set hasDriverProfile(bool? hasDriverProfile) =>
      _$this._hasDriverProfile = hasDriverProfile;

  UserBuilder() {
    User._defaults(this);
  }

  UserBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _displayName = $v.displayName;
      _phoneVerified = $v.phoneVerified;
      _roles = $v.roles.toBuilder();
      _activeRole = $v.activeRole;
      _isNew = $v.isNew;
      _hasDriverProfile = $v.hasDriverProfile;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(User other) {
    _$v = other as _$User;
  }

  @override
  void update(void Function(UserBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  User build() => _build();

  _$User _build() {
    _$User _$result;
    try {
      _$result = _$v ??
          _$User._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'User', 'id'),
            displayName: displayName,
            phoneVerified: BuiltValueNullFieldError.checkNotNull(
                phoneVerified, r'User', 'phoneVerified'),
            roles: roles.build(),
            activeRole: BuiltValueNullFieldError.checkNotNull(
                activeRole, r'User', 'activeRole'),
            isNew:
                BuiltValueNullFieldError.checkNotNull(isNew, r'User', 'isNew'),
            hasDriverProfile: hasDriverProfile,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'User', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
