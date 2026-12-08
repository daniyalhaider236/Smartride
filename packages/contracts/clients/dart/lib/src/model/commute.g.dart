// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commute.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CommuteStatusEnum _$commuteStatusEnum_active =
    const CommuteStatusEnum._('active');
const CommuteStatusEnum _$commuteStatusEnum_paused =
    const CommuteStatusEnum._('paused');
const CommuteStatusEnum _$commuteStatusEnum_cancelled =
    const CommuteStatusEnum._('cancelled');
const CommuteStatusEnum _$commuteStatusEnum_expired =
    const CommuteStatusEnum._('expired');

CommuteStatusEnum _$commuteStatusEnumValueOf(String name) {
  switch (name) {
    case 'active':
      return _$commuteStatusEnum_active;
    case 'paused':
      return _$commuteStatusEnum_paused;
    case 'cancelled':
      return _$commuteStatusEnum_cancelled;
    case 'expired':
      return _$commuteStatusEnum_expired;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CommuteStatusEnum> _$commuteStatusEnumValues =
    BuiltSet<CommuteStatusEnum>(const <CommuteStatusEnum>[
  _$commuteStatusEnum_active,
  _$commuteStatusEnum_paused,
  _$commuteStatusEnum_cancelled,
  _$commuteStatusEnum_expired,
]);

Serializer<CommuteStatusEnum> _$commuteStatusEnumSerializer =
    _$CommuteStatusEnumSerializer();

class _$CommuteStatusEnumSerializer
    implements PrimitiveSerializer<CommuteStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
    'paused': 'paused',
    'cancelled': 'cancelled',
    'expired': 'expired',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
    'paused': 'paused',
    'cancelled': 'cancelled',
    'expired': 'expired',
  };

  @override
  final Iterable<Type> types = const <Type>[CommuteStatusEnum];
  @override
  final String wireName = 'CommuteStatusEnum';

  @override
  Object serialize(Serializers serializers, CommuteStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CommuteStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CommuteStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Commute extends Commute {
  @override
  final DateTime createdAt;
  @override
  final String id;
  @override
  final CommuteStatusEnum status;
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

  factory _$Commute([void Function(CommuteBuilder)? updates]) =>
      (CommuteBuilder()..update(updates))._build();

  _$Commute._(
      {required this.createdAt,
      required this.id,
      required this.status,
      required this.pickup,
      required this.dropoff,
      this.weekdays,
      this.outboundTime,
      this.returnTime,
      this.schedule,
      required this.startDate,
      this.endDate})
      : super._();
  @override
  Commute rebuild(void Function(CommuteBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommuteBuilder toBuilder() => CommuteBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Commute &&
        createdAt == other.createdAt &&
        id == other.id &&
        status == other.status &&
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
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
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
    return (newBuiltValueToStringHelper(r'Commute')
          ..add('createdAt', createdAt)
          ..add('id', id)
          ..add('status', status)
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

class CommuteBuilder
    implements Builder<Commute, CommuteBuilder>, CommuteInputBuilder {
  _$Commute? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(covariant DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _id;
  String? get id => _$this._id;
  set id(covariant String? id) => _$this._id = id;

  CommuteStatusEnum? _status;
  CommuteStatusEnum? get status => _$this._status;
  set status(covariant CommuteStatusEnum? status) => _$this._status = status;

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

  CommuteBuilder() {
    Commute._defaults(this);
  }

  CommuteBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _id = $v.id;
      _status = $v.status;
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
  void replace(covariant Commute other) {
    _$v = other as _$Commute;
  }

  @override
  void update(void Function(CommuteBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Commute build() => _build();

  _$Commute _build() {
    _$Commute _$result;
    try {
      _$result = _$v ??
          _$Commute._(
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Commute', 'createdAt'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'Commute', 'id'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'Commute', 'status'),
            pickup: pickup.build(),
            dropoff: dropoff.build(),
            weekdays: _weekdays?.build(),
            outboundTime: outboundTime,
            returnTime: returnTime,
            schedule: _schedule?.build(),
            startDate: BuiltValueNullFieldError.checkNotNull(
                startDate, r'Commute', 'startDate'),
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
            r'Commute', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
