// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

abstract class AvailabilityInputBuilder {
  void replace(AvailabilityInput other);
  void update(void Function(AvailabilityInputBuilder) updates);
  PlaceBuilder get origin;
  set origin(PlaceBuilder? origin);

  PlaceBuilder get destination;
  set destination(PlaceBuilder? destination);

  SetBuilder<Weekday> get weekdays;
  set weekdays(SetBuilder<Weekday>? weekdays);

  TimeWindowBuilder get outboundWindow;
  set outboundWindow(TimeWindowBuilder? outboundWindow);

  TimeWindowBuilder get returnWindow;
  set returnWindow(TimeWindowBuilder? returnWindow);

  ListBuilder<AvailabilityDay> get schedule;
  set schedule(ListBuilder<AvailabilityDay>? schedule);

  int? get seats;
  set seats(int? seats);

  bool? get isActive;
  set isActive(bool? isActive);
}

class _$$AvailabilityInput extends $AvailabilityInput {
  @override
  final Place origin;
  @override
  final Place destination;
  @override
  final BuiltSet<Weekday>? weekdays;
  @override
  final TimeWindow? outboundWindow;
  @override
  final TimeWindow? returnWindow;
  @override
  final BuiltList<AvailabilityDay>? schedule;
  @override
  final int seats;
  @override
  final bool? isActive;

  factory _$$AvailabilityInput(
          [void Function($AvailabilityInputBuilder)? updates]) =>
      ($AvailabilityInputBuilder()..update(updates))._build();

  _$$AvailabilityInput._(
      {required this.origin,
      required this.destination,
      this.weekdays,
      this.outboundWindow,
      this.returnWindow,
      this.schedule,
      required this.seats,
      this.isActive})
      : super._();
  @override
  $AvailabilityInput rebuild(
          void Function($AvailabilityInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $AvailabilityInputBuilder toBuilder() =>
      $AvailabilityInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $AvailabilityInput &&
        origin == other.origin &&
        destination == other.destination &&
        weekdays == other.weekdays &&
        outboundWindow == other.outboundWindow &&
        returnWindow == other.returnWindow &&
        schedule == other.schedule &&
        seats == other.seats &&
        isActive == other.isActive;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, origin.hashCode);
    _$hash = $jc(_$hash, destination.hashCode);
    _$hash = $jc(_$hash, weekdays.hashCode);
    _$hash = $jc(_$hash, outboundWindow.hashCode);
    _$hash = $jc(_$hash, returnWindow.hashCode);
    _$hash = $jc(_$hash, schedule.hashCode);
    _$hash = $jc(_$hash, seats.hashCode);
    _$hash = $jc(_$hash, isActive.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$AvailabilityInput')
          ..add('origin', origin)
          ..add('destination', destination)
          ..add('weekdays', weekdays)
          ..add('outboundWindow', outboundWindow)
          ..add('returnWindow', returnWindow)
          ..add('schedule', schedule)
          ..add('seats', seats)
          ..add('isActive', isActive))
        .toString();
  }
}

class $AvailabilityInputBuilder
    implements
        Builder<$AvailabilityInput, $AvailabilityInputBuilder>,
        AvailabilityInputBuilder {
  _$$AvailabilityInput? _$v;

  PlaceBuilder? _origin;
  PlaceBuilder get origin => _$this._origin ??= PlaceBuilder();
  set origin(covariant PlaceBuilder? origin) => _$this._origin = origin;

  PlaceBuilder? _destination;
  PlaceBuilder get destination => _$this._destination ??= PlaceBuilder();
  set destination(covariant PlaceBuilder? destination) =>
      _$this._destination = destination;

  SetBuilder<Weekday>? _weekdays;
  SetBuilder<Weekday> get weekdays =>
      _$this._weekdays ??= SetBuilder<Weekday>();
  set weekdays(covariant SetBuilder<Weekday>? weekdays) =>
      _$this._weekdays = weekdays;

  TimeWindowBuilder? _outboundWindow;
  TimeWindowBuilder get outboundWindow =>
      _$this._outboundWindow ??= TimeWindowBuilder();
  set outboundWindow(covariant TimeWindowBuilder? outboundWindow) =>
      _$this._outboundWindow = outboundWindow;

  TimeWindowBuilder? _returnWindow;
  TimeWindowBuilder get returnWindow =>
      _$this._returnWindow ??= TimeWindowBuilder();
  set returnWindow(covariant TimeWindowBuilder? returnWindow) =>
      _$this._returnWindow = returnWindow;

  ListBuilder<AvailabilityDay>? _schedule;
  ListBuilder<AvailabilityDay> get schedule =>
      _$this._schedule ??= ListBuilder<AvailabilityDay>();
  set schedule(covariant ListBuilder<AvailabilityDay>? schedule) =>
      _$this._schedule = schedule;

  int? _seats;
  int? get seats => _$this._seats;
  set seats(covariant int? seats) => _$this._seats = seats;

  bool? _isActive;
  bool? get isActive => _$this._isActive;
  set isActive(covariant bool? isActive) => _$this._isActive = isActive;

  $AvailabilityInputBuilder() {
    $AvailabilityInput._defaults(this);
  }

  $AvailabilityInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _origin = $v.origin.toBuilder();
      _destination = $v.destination.toBuilder();
      _weekdays = $v.weekdays?.toBuilder();
      _outboundWindow = $v.outboundWindow?.toBuilder();
      _returnWindow = $v.returnWindow?.toBuilder();
      _schedule = $v.schedule?.toBuilder();
      _seats = $v.seats;
      _isActive = $v.isActive;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $AvailabilityInput other) {
    _$v = other as _$$AvailabilityInput;
  }

  @override
  void update(void Function($AvailabilityInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $AvailabilityInput build() => _build();

  _$$AvailabilityInput _build() {
    _$$AvailabilityInput _$result;
    try {
      _$result = _$v ??
          _$$AvailabilityInput._(
            origin: origin.build(),
            destination: destination.build(),
            weekdays: _weekdays?.build(),
            outboundWindow: _outboundWindow?.build(),
            returnWindow: _returnWindow?.build(),
            schedule: _schedule?.build(),
            seats: BuiltValueNullFieldError.checkNotNull(
                seats, r'$AvailabilityInput', 'seats'),
            isActive: isActive,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'origin';
        origin.build();
        _$failedField = 'destination';
        destination.build();
        _$failedField = 'weekdays';
        _weekdays?.build();
        _$failedField = 'outboundWindow';
        _outboundWindow?.build();
        _$failedField = 'returnWindow';
        _returnWindow?.build();
        _$failedField = 'schedule';
        _schedule?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'$AvailabilityInput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
