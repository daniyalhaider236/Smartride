// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Availability extends Availability {
  @override
  final String id;
  @override
  final DateTime updatedAt;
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

  factory _$Availability([void Function(AvailabilityBuilder)? updates]) =>
      (AvailabilityBuilder()..update(updates))._build();

  _$Availability._(
      {required this.id,
      required this.updatedAt,
      required this.origin,
      required this.destination,
      this.weekdays,
      this.outboundWindow,
      this.returnWindow,
      this.schedule,
      required this.seats,
      this.isActive})
      : super._();
  @override
  Availability rebuild(void Function(AvailabilityBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AvailabilityBuilder toBuilder() => AvailabilityBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Availability &&
        id == other.id &&
        updatedAt == other.updatedAt &&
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
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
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
    return (newBuiltValueToStringHelper(r'Availability')
          ..add('id', id)
          ..add('updatedAt', updatedAt)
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

class AvailabilityBuilder
    implements
        Builder<Availability, AvailabilityBuilder>,
        AvailabilityInputBuilder {
  _$Availability? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(covariant String? id) => _$this._id = id;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(covariant DateTime? updatedAt) => _$this._updatedAt = updatedAt;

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

  AvailabilityBuilder() {
    Availability._defaults(this);
  }

  AvailabilityBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _updatedAt = $v.updatedAt;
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
  void replace(covariant Availability other) {
    _$v = other as _$Availability;
  }

  @override
  void update(void Function(AvailabilityBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Availability build() => _build();

  _$Availability _build() {
    _$Availability _$result;
    try {
      _$result = _$v ??
          _$Availability._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'Availability', 'id'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'Availability', 'updatedAt'),
            origin: origin.build(),
            destination: destination.build(),
            weekdays: _weekdays?.build(),
            outboundWindow: _outboundWindow?.build(),
            returnWindow: _returnWindow?.build(),
            schedule: _schedule?.build(),
            seats: BuiltValueNullFieldError.checkNotNull(
                seats, r'Availability', 'seats'),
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
            r'Availability', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
