// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commute_day.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CommuteDay extends CommuteDay {
  @override
  final Weekday day;
  @override
  final String outboundTime;
  @override
  final String? returnTime;

  factory _$CommuteDay([void Function(CommuteDayBuilder)? updates]) =>
      (CommuteDayBuilder()..update(updates))._build();

  _$CommuteDay._(
      {required this.day, required this.outboundTime, this.returnTime})
      : super._();
  @override
  CommuteDay rebuild(void Function(CommuteDayBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommuteDayBuilder toBuilder() => CommuteDayBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CommuteDay &&
        day == other.day &&
        outboundTime == other.outboundTime &&
        returnTime == other.returnTime;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, day.hashCode);
    _$hash = $jc(_$hash, outboundTime.hashCode);
    _$hash = $jc(_$hash, returnTime.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CommuteDay')
          ..add('day', day)
          ..add('outboundTime', outboundTime)
          ..add('returnTime', returnTime))
        .toString();
  }
}

class CommuteDayBuilder implements Builder<CommuteDay, CommuteDayBuilder> {
  _$CommuteDay? _$v;

  Weekday? _day;
  Weekday? get day => _$this._day;
  set day(Weekday? day) => _$this._day = day;

  String? _outboundTime;
  String? get outboundTime => _$this._outboundTime;
  set outboundTime(String? outboundTime) => _$this._outboundTime = outboundTime;

  String? _returnTime;
  String? get returnTime => _$this._returnTime;
  set returnTime(String? returnTime) => _$this._returnTime = returnTime;

  CommuteDayBuilder() {
    CommuteDay._defaults(this);
  }

  CommuteDayBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _day = $v.day;
      _outboundTime = $v.outboundTime;
      _returnTime = $v.returnTime;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CommuteDay other) {
    _$v = other as _$CommuteDay;
  }

  @override
  void update(void Function(CommuteDayBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CommuteDay build() => _build();

  _$CommuteDay _build() {
    final _$result = _$v ??
        _$CommuteDay._(
          day: BuiltValueNullFieldError.checkNotNull(day, r'CommuteDay', 'day'),
          outboundTime: BuiltValueNullFieldError.checkNotNull(
              outboundTime, r'CommuteDay', 'outboundTime'),
          returnTime: returnTime,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
