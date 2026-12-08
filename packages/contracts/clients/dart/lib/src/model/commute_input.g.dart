// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commute_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

abstract class CommuteInputBuilder {
  void replace(CommuteInput other);
  void update(void Function(CommuteInputBuilder) updates);
  PlaceBuilder get pickup;
  set pickup(PlaceBuilder? pickup);

  PlaceBuilder get dropoff;
  set dropoff(PlaceBuilder? dropoff);

  SetBuilder<Weekday> get weekdays;
  set weekdays(SetBuilder<Weekday>? weekdays);

  String? get outboundTime;
  set outboundTime(String? outboundTime);

  String? get returnTime;
  set returnTime(String? returnTime);

  ListBuilder<CommuteDay> get schedule;
  set schedule(ListBuilder<CommuteDay>? schedule);

  Date? get startDate;
  set startDate(Date? startDate);

  Date? get endDate;
  set endDate(Date? endDate);
}

class _$$CommuteInput extends $CommuteInput {
  @override
  final Place pickup;
  @override
  final Place dropoff;
  @override
  final BuiltSet<Weekday>? weekdays;
  @override
  final String? outboundTime;
  @override
  final String? returnTime;
  @override
  final BuiltList<CommuteDay>? schedule;
  @override
  final Date startDate;
  @override
  final Date? endDate;

  factory _$$CommuteInput([void Function($CommuteInputBuilder)? updates]) =>
      ($CommuteInputBuilder()..update(updates))._build();

  _$$CommuteInput._(
      {required this.pickup,
      required this.dropoff,
      this.weekdays,
      this.outboundTime,
      this.returnTime,
      this.schedule,
      required this.startDate,
      this.endDate})
      : super._();
  @override
  $CommuteInput rebuild(void Function($CommuteInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $CommuteInputBuilder toBuilder() => $CommuteInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $CommuteInput &&
        pickup == other.pickup &&
        dropoff == other.dropoff &&
        weekdays == other.weekdays &&
        outboundTime == other.outboundTime &&
        returnTime == other.returnTime &&
        schedule == other.schedule &&
        startDate == other.startDate &&
        endDate == other.endDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, pickup.hashCode);
    _$hash = $jc(_$hash, dropoff.hashCode);
    _$hash = $jc(_$hash, weekdays.hashCode);
    _$hash = $jc(_$hash, outboundTime.hashCode);
    _$hash = $jc(_$hash, returnTime.hashCode);
    _$hash = $jc(_$hash, schedule.hashCode);
    _$hash = $jc(_$hash, startDate.hashCode);
    _$hash = $jc(_$hash, endDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$CommuteInput')
          ..add('pickup', pickup)
          ..add('dropoff', dropoff)
          ..add('weekdays', weekdays)
          ..add('outboundTime', outboundTime)
          ..add('returnTime', returnTime)
          ..add('schedule', schedule)
          ..add('startDate', startDate)
          ..add('endDate', endDate))
        .toString();
  }
}

class $CommuteInputBuilder
    implements
        Builder<$CommuteInput, $CommuteInputBuilder>,
        CommuteInputBuilder {
  _$$CommuteInput? _$v;

  PlaceBuilder? _pickup;
  PlaceBuilder get pickup => _$this._pickup ??= PlaceBuilder();
  set pickup(covariant PlaceBuilder? pickup) => _$this._pickup = pickup;

  PlaceBuilder? _dropoff;
  PlaceBuilder get dropoff => _$this._dropoff ??= PlaceBuilder();
  set dropoff(covariant PlaceBuilder? dropoff) => _$this._dropoff = dropoff;

  SetBuilder<Weekday>? _weekdays;
  SetBuilder<Weekday> get weekdays =>
      _$this._weekdays ??= SetBuilder<Weekday>();
  set weekdays(covariant SetBuilder<Weekday>? weekdays) =>
      _$this._weekdays = weekdays;

  String? _outboundTime;
  String? get outboundTime => _$this._outboundTime;
  set outboundTime(covariant String? outboundTime) =>
      _$this._outboundTime = outboundTime;

  String? _returnTime;
  String? get returnTime => _$this._returnTime;
  set returnTime(covariant String? returnTime) =>
      _$this._returnTime = returnTime;

  ListBuilder<CommuteDay>? _schedule;
  ListBuilder<CommuteDay> get schedule =>
      _$this._schedule ??= ListBuilder<CommuteDay>();
  set schedule(covariant ListBuilder<CommuteDay>? schedule) =>
      _$this._schedule = schedule;

  Date? _startDate;
  Date? get startDate => _$this._startDate;
  set startDate(covariant Date? startDate) => _$this._startDate = startDate;

  Date? _endDate;
  Date? get endDate => _$this._endDate;
  set endDate(covariant Date? endDate) => _$this._endDate = endDate;

  $CommuteInputBuilder() {
    $CommuteInput._defaults(this);
  }

  $CommuteInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _pickup = $v.pickup.toBuilder();
      _dropoff = $v.dropoff.toBuilder();
      _weekdays = $v.weekdays?.toBuilder();
      _outboundTime = $v.outboundTime;
      _returnTime = $v.returnTime;
      _schedule = $v.schedule?.toBuilder();
      _startDate = $v.startDate;
      _endDate = $v.endDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $CommuteInput other) {
    _$v = other as _$$CommuteInput;
  }

  @override
  void update(void Function($CommuteInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $CommuteInput build() => _build();

  _$$CommuteInput _build() {
    _$$CommuteInput _$result;
    try {
      _$result = _$v ??
          _$$CommuteInput._(
            pickup: pickup.build(),
            dropoff: dropoff.build(),
            weekdays: _weekdays?.build(),
            outboundTime: outboundTime,
            returnTime: returnTime,
            schedule: _schedule?.build(),
            startDate: BuiltValueNullFieldError.checkNotNull(
                startDate, r'$CommuteInput', 'startDate'),
            endDate: endDate,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'pickup';
        pickup.build();
        _$failedField = 'dropoff';
        dropoff.build();
        _$failedField = 'weekdays';
        _weekdays?.build();

        _$failedField = 'schedule';
        _schedule?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'$CommuteInput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
