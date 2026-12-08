// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Trip extends Trip {
  @override
  final String id;
  @override
  final Date serviceDate;
  @override
  final Leg leg;
  @override
  final TripStatus status;
  @override
  final TripDriver driver;
  @override
  final BuiltList<TripMember> members;
  @override
  final int? coRiderCount;
  @override
  final DateTime? startedAt;
  @override
  final DateTime? completedAt;
  @override
  final bool? routeCheck;

  factory _$Trip([void Function(TripBuilder)? updates]) =>
      (TripBuilder()..update(updates))._build();

  _$Trip._(
      {required this.id,
      required this.serviceDate,
      required this.leg,
      required this.status,
      required this.driver,
      required this.members,
      this.coRiderCount,
      this.startedAt,
      this.completedAt,
      this.routeCheck})
      : super._();
  @override
  Trip rebuild(void Function(TripBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TripBuilder toBuilder() => TripBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Trip &&
        id == other.id &&
        serviceDate == other.serviceDate &&
        leg == other.leg &&
        status == other.status &&
        driver == other.driver &&
        members == other.members &&
        coRiderCount == other.coRiderCount &&
        startedAt == other.startedAt &&
        completedAt == other.completedAt &&
        routeCheck == other.routeCheck;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, driver.hashCode);
    _$hash = $jc(_$hash, members.hashCode);
    _$hash = $jc(_$hash, coRiderCount.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, completedAt.hashCode);
    _$hash = $jc(_$hash, routeCheck.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Trip')
          ..add('id', id)
          ..add('serviceDate', serviceDate)
          ..add('leg', leg)
          ..add('status', status)
          ..add('driver', driver)
          ..add('members', members)
          ..add('coRiderCount', coRiderCount)
          ..add('startedAt', startedAt)
          ..add('completedAt', completedAt)
          ..add('routeCheck', routeCheck))
        .toString();
  }
}

class TripBuilder implements Builder<Trip, TripBuilder> {
  _$Trip? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  Leg? _leg;
  Leg? get leg => _$this._leg;
  set leg(Leg? leg) => _$this._leg = leg;

  TripStatus? _status;
  TripStatus? get status => _$this._status;
  set status(TripStatus? status) => _$this._status = status;

  TripDriverBuilder? _driver;
  TripDriverBuilder get driver => _$this._driver ??= TripDriverBuilder();
  set driver(TripDriverBuilder? driver) => _$this._driver = driver;

  ListBuilder<TripMember>? _members;
  ListBuilder<TripMember> get members =>
      _$this._members ??= ListBuilder<TripMember>();
  set members(ListBuilder<TripMember>? members) => _$this._members = members;

  int? _coRiderCount;
  int? get coRiderCount => _$this._coRiderCount;
  set coRiderCount(int? coRiderCount) => _$this._coRiderCount = coRiderCount;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  DateTime? _completedAt;
  DateTime? get completedAt => _$this._completedAt;
  set completedAt(DateTime? completedAt) => _$this._completedAt = completedAt;

  bool? _routeCheck;
  bool? get routeCheck => _$this._routeCheck;
  set routeCheck(bool? routeCheck) => _$this._routeCheck = routeCheck;

  TripBuilder() {
    Trip._defaults(this);
  }

  TripBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _serviceDate = $v.serviceDate;
      _leg = $v.leg;
      _status = $v.status;
      _driver = $v.driver.toBuilder();
      _members = $v.members.toBuilder();
      _coRiderCount = $v.coRiderCount;
      _startedAt = $v.startedAt;
      _completedAt = $v.completedAt;
      _routeCheck = $v.routeCheck;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Trip other) {
    _$v = other as _$Trip;
  }

  @override
  void update(void Function(TripBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Trip build() => _build();

  _$Trip _build() {
    _$Trip _$result;
    try {
      _$result = _$v ??
          _$Trip._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Trip', 'id'),
            serviceDate: BuiltValueNullFieldError.checkNotNull(
                serviceDate, r'Trip', 'serviceDate'),
            leg: BuiltValueNullFieldError.checkNotNull(leg, r'Trip', 'leg'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'Trip', 'status'),
            driver: driver.build(),
            members: members.build(),
            coRiderCount: coRiderCount,
            startedAt: startedAt,
            completedAt: completedAt,
            routeCheck: routeCheck,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'driver';
        driver.build();
        _$failedField = 'members';
        members.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Trip', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
