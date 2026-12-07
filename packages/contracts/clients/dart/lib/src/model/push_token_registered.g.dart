// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_token_registered.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PushTokenRegistered extends PushTokenRegistered {
  @override
  final bool registered;

  factory _$PushTokenRegistered(
          [void Function(PushTokenRegisteredBuilder)? updates]) =>
      (PushTokenRegisteredBuilder()..update(updates))._build();

  _$PushTokenRegistered._({required this.registered}) : super._();
  @override
  PushTokenRegistered rebuild(
          void Function(PushTokenRegisteredBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PushTokenRegisteredBuilder toBuilder() =>
      PushTokenRegisteredBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PushTokenRegistered && registered == other.registered;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, registered.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PushTokenRegistered')
          ..add('registered', registered))
        .toString();
  }
}

class PushTokenRegisteredBuilder
    implements Builder<PushTokenRegistered, PushTokenRegisteredBuilder> {
  _$PushTokenRegistered? _$v;

  bool? _registered;
  bool? get registered => _$this._registered;
  set registered(bool? registered) => _$this._registered = registered;

  PushTokenRegisteredBuilder() {
    PushTokenRegistered._defaults(this);
  }

  PushTokenRegisteredBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _registered = $v.registered;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PushTokenRegistered other) {
    _$v = other as _$PushTokenRegistered;
  }

  @override
  void update(void Function(PushTokenRegisteredBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PushTokenRegistered build() => _build();

  _$PushTokenRegistered _build() {
    final _$result = _$v ??
        _$PushTokenRegistered._(
          registered: BuiltValueNullFieldError.checkNotNull(
              registered, r'PushTokenRegistered', 'registered'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
