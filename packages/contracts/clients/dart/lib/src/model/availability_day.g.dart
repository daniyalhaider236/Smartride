// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_day.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AvailabilityDay extends AvailabilityDay {
  @override
  final Weekday day;
  @override
  final TimeWindow outboundWindow;
  @override
  final TimeWindow? returnWindow;

  factory _$AvailabilityDay([void Function(AvailabilityDayBuilder)? updates]) =>
      (AvailabilityDayBuilder()..update(updates))._build();

  _$AvailabilityDay._(
      {required this.day, required this.outboundWindow, this.returnWindow})
      : super._();
  @override
  AvailabilityDay rebuild(void Function(AvailabilityDayBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AvailabilityDayBuilder toBuilder() => AvailabilityDayBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AvailabilityDay &&
        day == other.day &&
        outboundWindow == other.outboundWindow &&
        returnWindow == other.returnWindow;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, day.hashCode);
    _$hash = $jc(_$hash, outboundWindow.hashCode);
    _$hash = $jc(_$hash, returnWindow.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AvailabilityDay')
          ..add('day', day)
          ..add('outboundWindow', outboundWindow)
          ..add('returnWindow', returnWindow))
        .toString();
  }
}

class AvailabilityDayBuilder
    implements Builder<AvailabilityDay, AvailabilityDayBuilder> {
  _$AvailabilityDay? _$v;

  Weekday? _day;
  Weekday? get day => _$this._day;
  set day(Weekday? day) => _$this._day = day;

  TimeWindowBuilder? _outboundWindow;
  TimeWindowBuilder get outboundWindow =>
      _$this._outboundWindow ??= TimeWindowBuilder();
  set outboundWindow(TimeWindowBuilder? outboundWindow) =>
      _$this._outboundWindow = outboundWindow;

  TimeWindowBuilder? _returnWindow;
  TimeWindowBuilder get returnWindow =>
      _$this._returnWindow ??= TimeWindowBuilder();
  set returnWindow(TimeWindowBuilder? returnWindow) =>
      _$this._returnWindow = returnWindow;

  AvailabilityDayBuilder() {
    AvailabilityDay._defaults(this);
  }

  AvailabilityDayBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _day = $v.day;
      _outboundWindow = $v.outboundWindow.toBuilder();
      _returnWindow = $v.returnWindow?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AvailabilityDay other) {
    _$v = other as _$AvailabilityDay;
  }

  @override
  void update(void Function(AvailabilityDayBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AvailabilityDay build() => _build();

  _$AvailabilityDay _build() {
    _$AvailabilityDay _$result;
    try {
      _$result = _$v ??
          _$AvailabilityDay._(
            day: BuiltValueNullFieldError.checkNotNull(
                day, r'AvailabilityDay', 'day'),
            outboundWindow: outboundWindow.build(),
            returnWindow: _returnWindow?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'outboundWindow';
        outboundWindow.build();
        _$failedField = 'returnWindow';
        _returnWindow?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AvailabilityDay', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
