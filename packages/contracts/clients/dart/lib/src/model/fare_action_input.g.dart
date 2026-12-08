// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fare_action_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FareActionInput extends FareActionInput {
  @override
  final int? amountPkr;

  factory _$FareActionInput([void Function(FareActionInputBuilder)? updates]) =>
      (FareActionInputBuilder()..update(updates))._build();

  _$FareActionInput._({this.amountPkr}) : super._();
  @override
  FareActionInput rebuild(void Function(FareActionInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FareActionInputBuilder toBuilder() => FareActionInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FareActionInput && amountPkr == other.amountPkr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountPkr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FareActionInput')
          ..add('amountPkr', amountPkr))
        .toString();
  }
}

class FareActionInputBuilder
    implements Builder<FareActionInput, FareActionInputBuilder> {
  _$FareActionInput? _$v;

  int? _amountPkr;
  int? get amountPkr => _$this._amountPkr;
  set amountPkr(int? amountPkr) => _$this._amountPkr = amountPkr;

  FareActionInputBuilder() {
    FareActionInput._defaults(this);
  }

  FareActionInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountPkr = $v.amountPkr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FareActionInput other) {
    _$v = other as _$FareActionInput;
  }

  @override
  void update(void Function(FareActionInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FareActionInput build() => _build();

  _$FareActionInput _build() {
    final _$result = _$v ??
        _$FareActionInput._(
          amountPkr: amountPkr,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
