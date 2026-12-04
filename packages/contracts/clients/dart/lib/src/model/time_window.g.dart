// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_window.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TimeWindow extends TimeWindow {
  @override
  final String start;
  @override
  final String end;

  factory _$TimeWindow([void Function(TimeWindowBuilder)? updates]) =>
      (TimeWindowBuilder()..update(updates))._build();

  _$TimeWindow._({required this.start, required this.end}) : super._();
  @override
  TimeWindow rebuild(void Function(TimeWindowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimeWindowBuilder toBuilder() => TimeWindowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TimeWindow && start == other.start && end == other.end;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TimeWindow')
          ..add('start', start)
          ..add('end', end))
        .toString();
  }
}

class TimeWindowBuilder implements Builder<TimeWindow, TimeWindowBuilder> {
  _$TimeWindow? _$v;

  String? _start;
  String? get start => _$this._start;
  set start(String? start) => _$this._start = start;

  String? _end;
  String? get end => _$this._end;
  set end(String? end) => _$this._end = end;

  TimeWindowBuilder() {
    TimeWindow._defaults(this);
  }

  TimeWindowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _start = $v.start;
      _end = $v.end;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TimeWindow other) {
    _$v = other as _$TimeWindow;
  }

  @override
  void update(void Function(TimeWindowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TimeWindow build() => _build();

  _$TimeWindow _build() {
    final _$result = _$v ??
        _$TimeWindow._(
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'TimeWindow', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(end, r'TimeWindow', 'end'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
