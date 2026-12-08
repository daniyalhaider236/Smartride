// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_instance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RideInstance extends RideInstance {
  @override
  final String id;
  @override
  final String commuteId;
  @override
  final Date serviceDate;
  @override
  final Leg leg;
  @override
  final RideStatus status;
  @override
  final String pickupTime;
  @override
  final DateTime confirmDeadline;
  @override
  final String? tripId;
  @override
  final bool? comingCheck;
  @override
  final int? fareAgreedPkr;

  factory _$RideInstance([void Function(RideInstanceBuilder)? updates]) =>
      (RideInstanceBuilder()..update(updates))._build();

  _$RideInstance._(
      {required this.id,
      required this.commuteId,
      required this.serviceDate,
      required this.leg,
      required this.status,
      required this.pickupTime,
      required this.confirmDeadline,
      this.tripId,
      this.comingCheck,
      this.fareAgreedPkr})
      : super._();
  @override
  RideInstance rebuild(void Function(RideInstanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RideInstanceBuilder toBuilder() => RideInstanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RideInstance &&
        id == other.id &&
        commuteId == other.commuteId &&
        serviceDate == other.serviceDate &&
        leg == other.leg &&
        status == other.status &&
        pickupTime == other.pickupTime &&
        confirmDeadline == other.confirmDeadline &&
        tripId == other.tripId &&
        comingCheck == other.comingCheck &&
        fareAgreedPkr == other.fareAgreedPkr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, commuteId.hashCode);
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, pickupTime.hashCode);
    _$hash = $jc(_$hash, confirmDeadline.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, comingCheck.hashCode);
    _$hash = $jc(_$hash, fareAgreedPkr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RideInstance')
          ..add('id', id)
          ..add('commuteId', commuteId)
          ..add('serviceDate', serviceDate)
          ..add('leg', leg)
          ..add('status', status)
          ..add('pickupTime', pickupTime)
          ..add('confirmDeadline', confirmDeadline)
          ..add('tripId', tripId)
          ..add('comingCheck', comingCheck)
          ..add('fareAgreedPkr', fareAgreedPkr))
        .toString();
  }
}

class RideInstanceBuilder
    implements Builder<RideInstance, RideInstanceBuilder> {
  _$RideInstance? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _commuteId;
  String? get commuteId => _$this._commuteId;
  set commuteId(String? commuteId) => _$this._commuteId = commuteId;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  Leg? _leg;
  Leg? get leg => _$this._leg;
  set leg(Leg? leg) => _$this._leg = leg;

  RideStatus? _status;
  RideStatus? get status => _$this._status;
  set status(RideStatus? status) => _$this._status = status;

  String? _pickupTime;
  String? get pickupTime => _$this._pickupTime;
  set pickupTime(String? pickupTime) => _$this._pickupTime = pickupTime;

  DateTime? _confirmDeadline;
  DateTime? get confirmDeadline => _$this._confirmDeadline;
  set confirmDeadline(DateTime? confirmDeadline) =>
      _$this._confirmDeadline = confirmDeadline;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  bool? _comingCheck;
  bool? get comingCheck => _$this._comingCheck;
  set comingCheck(bool? comingCheck) => _$this._comingCheck = comingCheck;

  int? _fareAgreedPkr;
  int? get fareAgreedPkr => _$this._fareAgreedPkr;
  set fareAgreedPkr(int? fareAgreedPkr) =>
      _$this._fareAgreedPkr = fareAgreedPkr;

  RideInstanceBuilder() {
    RideInstance._defaults(this);
  }

  RideInstanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _commuteId = $v.commuteId;
      _serviceDate = $v.serviceDate;
      _leg = $v.leg;
      _status = $v.status;
      _pickupTime = $v.pickupTime;
      _confirmDeadline = $v.confirmDeadline;
      _tripId = $v.tripId;
      _comingCheck = $v.comingCheck;
      _fareAgreedPkr = $v.fareAgreedPkr;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RideInstance other) {
    _$v = other as _$RideInstance;
  }

  @override
  void update(void Function(RideInstanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RideInstance build() => _build();

  _$RideInstance _build() {
    final _$result = _$v ??
        _$RideInstance._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'RideInstance', 'id'),
          commuteId: BuiltValueNullFieldError.checkNotNull(
              commuteId, r'RideInstance', 'commuteId'),
          serviceDate: BuiltValueNullFieldError.checkNotNull(
              serviceDate, r'RideInstance', 'serviceDate'),
          leg: BuiltValueNullFieldError.checkNotNull(
              leg, r'RideInstance', 'leg'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'RideInstance', 'status'),
          pickupTime: BuiltValueNullFieldError.checkNotNull(
              pickupTime, r'RideInstance', 'pickupTime'),
          confirmDeadline: BuiltValueNullFieldError.checkNotNull(
              confirmDeadline, r'RideInstance', 'confirmDeadline'),
          tripId: tripId,
          comingCheck: comingCheck,
          fareAgreedPkr: fareAgreedPkr,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
