// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_contact.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EmergencyContact extends EmergencyContact {
  @override
  final String name;
  @override
  final String phoneE164;

  factory _$EmergencyContact(
          [void Function(EmergencyContactBuilder)? updates]) =>
      (EmergencyContactBuilder()..update(updates))._build();

  _$EmergencyContact._({required this.name, required this.phoneE164})
      : super._();
  @override
  EmergencyContact rebuild(void Function(EmergencyContactBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EmergencyContactBuilder toBuilder() =>
      EmergencyContactBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EmergencyContact &&
        name == other.name &&
        phoneE164 == other.phoneE164;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, phoneE164.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EmergencyContact')
          ..add('name', name)
          ..add('phoneE164', phoneE164))
        .toString();
  }
}

class EmergencyContactBuilder
    implements Builder<EmergencyContact, EmergencyContactBuilder> {
  _$EmergencyContact? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _phoneE164;
  String? get phoneE164 => _$this._phoneE164;
  set phoneE164(String? phoneE164) => _$this._phoneE164 = phoneE164;

  EmergencyContactBuilder() {
    EmergencyContact._defaults(this);
  }

  EmergencyContactBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _phoneE164 = $v.phoneE164;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EmergencyContact other) {
    _$v = other as _$EmergencyContact;
  }

  @override
  void update(void Function(EmergencyContactBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EmergencyContact build() => _build();

  _$EmergencyContact _build() {
    final _$result = _$v ??
        _$EmergencyContact._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'EmergencyContact', 'name'),
          phoneE164: BuiltValueNullFieldError.checkNotNull(
              phoneE164, r'EmergencyContact', 'phoneE164'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
