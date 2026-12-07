// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_contacts_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EmergencyContactsInput extends EmergencyContactsInput {
  @override
  final BuiltList<EmergencyContact> contacts;

  factory _$EmergencyContactsInput(
          [void Function(EmergencyContactsInputBuilder)? updates]) =>
      (EmergencyContactsInputBuilder()..update(updates))._build();

  _$EmergencyContactsInput._({required this.contacts}) : super._();
  @override
  EmergencyContactsInput rebuild(
          void Function(EmergencyContactsInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EmergencyContactsInputBuilder toBuilder() =>
      EmergencyContactsInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EmergencyContactsInput && contacts == other.contacts;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, contacts.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EmergencyContactsInput')
          ..add('contacts', contacts))
        .toString();
  }
}

class EmergencyContactsInputBuilder
    implements Builder<EmergencyContactsInput, EmergencyContactsInputBuilder> {
  _$EmergencyContactsInput? _$v;

  ListBuilder<EmergencyContact>? _contacts;
  ListBuilder<EmergencyContact> get contacts =>
      _$this._contacts ??= ListBuilder<EmergencyContact>();
  set contacts(ListBuilder<EmergencyContact>? contacts) =>
      _$this._contacts = contacts;

  EmergencyContactsInputBuilder() {
    EmergencyContactsInput._defaults(this);
  }

  EmergencyContactsInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _contacts = $v.contacts.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EmergencyContactsInput other) {
    _$v = other as _$EmergencyContactsInput;
  }

  @override
  void update(void Function(EmergencyContactsInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EmergencyContactsInput build() => _build();

  _$EmergencyContactsInput _build() {
    _$EmergencyContactsInput _$result;
    try {
      _$result = _$v ??
          _$EmergencyContactsInput._(
            contacts: contacts.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'contacts';
        contacts.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EmergencyContactsInput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
