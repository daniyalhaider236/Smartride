// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fare_session.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FareSessionRoleEnum _$fareSessionRoleEnum_rider =
    const FareSessionRoleEnum._('rider');
const FareSessionRoleEnum _$fareSessionRoleEnum_driver =
    const FareSessionRoleEnum._('driver');

FareSessionRoleEnum _$fareSessionRoleEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$fareSessionRoleEnum_rider;
    case 'driver':
      return _$fareSessionRoleEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FareSessionRoleEnum> _$fareSessionRoleEnumValues =
    BuiltSet<FareSessionRoleEnum>(const <FareSessionRoleEnum>[
  _$fareSessionRoleEnum_rider,
  _$fareSessionRoleEnum_driver,
]);

const FareSessionStatusEnum _$fareSessionStatusEnum_open =
    const FareSessionStatusEnum._('open');
const FareSessionStatusEnum _$fareSessionStatusEnum_agreed =
    const FareSessionStatusEnum._('agreed');
const FareSessionStatusEnum _$fareSessionStatusEnum_rejected =
    const FareSessionStatusEnum._('rejected');

FareSessionStatusEnum _$fareSessionStatusEnumValueOf(String name) {
  switch (name) {
    case 'open':
      return _$fareSessionStatusEnum_open;
    case 'agreed':
      return _$fareSessionStatusEnum_agreed;
    case 'rejected':
      return _$fareSessionStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FareSessionStatusEnum> _$fareSessionStatusEnumValues =
    BuiltSet<FareSessionStatusEnum>(const <FareSessionStatusEnum>[
  _$fareSessionStatusEnum_open,
  _$fareSessionStatusEnum_agreed,
  _$fareSessionStatusEnum_rejected,
]);

const FareSessionTurnEnum _$fareSessionTurnEnum_rider =
    const FareSessionTurnEnum._('rider');
const FareSessionTurnEnum _$fareSessionTurnEnum_driver =
    const FareSessionTurnEnum._('driver');

FareSessionTurnEnum _$fareSessionTurnEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$fareSessionTurnEnum_rider;
    case 'driver':
      return _$fareSessionTurnEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FareSessionTurnEnum> _$fareSessionTurnEnumValues =
    BuiltSet<FareSessionTurnEnum>(const <FareSessionTurnEnum>[
  _$fareSessionTurnEnum_rider,
  _$fareSessionTurnEnum_driver,
]);

Serializer<FareSessionRoleEnum> _$fareSessionRoleEnumSerializer =
    _$FareSessionRoleEnumSerializer();
Serializer<FareSessionStatusEnum> _$fareSessionStatusEnumSerializer =
    _$FareSessionStatusEnumSerializer();
Serializer<FareSessionTurnEnum> _$fareSessionTurnEnumSerializer =
    _$FareSessionTurnEnumSerializer();

class _$FareSessionRoleEnumSerializer
    implements PrimitiveSerializer<FareSessionRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[FareSessionRoleEnum];
  @override
  final String wireName = 'FareSessionRoleEnum';

  @override
  Object serialize(Serializers serializers, FareSessionRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FareSessionRoleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FareSessionRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FareSessionStatusEnumSerializer
    implements PrimitiveSerializer<FareSessionStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'open': 'open',
    'agreed': 'agreed',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'open': 'open',
    'agreed': 'agreed',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[FareSessionStatusEnum];
  @override
  final String wireName = 'FareSessionStatusEnum';

  @override
  Object serialize(Serializers serializers, FareSessionStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FareSessionStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FareSessionStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FareSessionTurnEnumSerializer
    implements PrimitiveSerializer<FareSessionTurnEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[FareSessionTurnEnum];
  @override
  final String wireName = 'FareSessionTurnEnum';

  @override
  Object serialize(Serializers serializers, FareSessionTurnEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FareSessionTurnEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FareSessionTurnEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FareSession extends FareSession {
  @override
  final String id;
  @override
  final String rideId;
  @override
  final String tripId;
  @override
  final FareSessionRoleEnum role;
  @override
  final String with_;
  @override
  final Date serviceDate;
  @override
  final Leg leg;
  @override
  final String pickupTime;
  @override
  final double distanceKm;
  @override
  final double fuelPrice;
  @override
  final int fuelCostPkr;
  @override
  final int fairLowPkr;
  @override
  final int fairHighPkr;
  @override
  final int marketFairPkr;
  @override
  final FareSessionStatusEnum status;
  @override
  final int? agreedPkr;
  @override
  final FareSessionTurnEnum? turn;
  @override
  final BuiltList<FareBid> bids;

  factory _$FareSession([void Function(FareSessionBuilder)? updates]) =>
      (FareSessionBuilder()..update(updates))._build();

  _$FareSession._(
      {required this.id,
      required this.rideId,
      required this.tripId,
      required this.role,
      required this.with_,
      required this.serviceDate,
      required this.leg,
      required this.pickupTime,
      required this.distanceKm,
      required this.fuelPrice,
      required this.fuelCostPkr,
      required this.fairLowPkr,
      required this.fairHighPkr,
      required this.marketFairPkr,
      required this.status,
      this.agreedPkr,
      this.turn,
      required this.bids})
      : super._();
  @override
  FareSession rebuild(void Function(FareSessionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FareSessionBuilder toBuilder() => FareSessionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FareSession &&
        id == other.id &&
        rideId == other.rideId &&
        tripId == other.tripId &&
        role == other.role &&
        with_ == other.with_ &&
        serviceDate == other.serviceDate &&
        leg == other.leg &&
        pickupTime == other.pickupTime &&
        distanceKm == other.distanceKm &&
        fuelPrice == other.fuelPrice &&
        fuelCostPkr == other.fuelCostPkr &&
        fairLowPkr == other.fairLowPkr &&
        fairHighPkr == other.fairHighPkr &&
        marketFairPkr == other.marketFairPkr &&
        status == other.status &&
        agreedPkr == other.agreedPkr &&
        turn == other.turn &&
        bids == other.bids;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, rideId.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, with_.hashCode);
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jc(_$hash, pickupTime.hashCode);
    _$hash = $jc(_$hash, distanceKm.hashCode);
    _$hash = $jc(_$hash, fuelPrice.hashCode);
    _$hash = $jc(_$hash, fuelCostPkr.hashCode);
    _$hash = $jc(_$hash, fairLowPkr.hashCode);
    _$hash = $jc(_$hash, fairHighPkr.hashCode);
    _$hash = $jc(_$hash, marketFairPkr.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, agreedPkr.hashCode);
    _$hash = $jc(_$hash, turn.hashCode);
    _$hash = $jc(_$hash, bids.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FareSession')
          ..add('id', id)
          ..add('rideId', rideId)
          ..add('tripId', tripId)
          ..add('role', role)
          ..add('with_', with_)
          ..add('serviceDate', serviceDate)
          ..add('leg', leg)
          ..add('pickupTime', pickupTime)
          ..add('distanceKm', distanceKm)
          ..add('fuelPrice', fuelPrice)
          ..add('fuelCostPkr', fuelCostPkr)
          ..add('fairLowPkr', fairLowPkr)
          ..add('fairHighPkr', fairHighPkr)
          ..add('marketFairPkr', marketFairPkr)
          ..add('status', status)
          ..add('agreedPkr', agreedPkr)
          ..add('turn', turn)
          ..add('bids', bids))
        .toString();
  }
}

class FareSessionBuilder implements Builder<FareSession, FareSessionBuilder> {
  _$FareSession? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _rideId;
  String? get rideId => _$this._rideId;
  set rideId(String? rideId) => _$this._rideId = rideId;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  FareSessionRoleEnum? _role;
  FareSessionRoleEnum? get role => _$this._role;
  set role(FareSessionRoleEnum? role) => _$this._role = role;

  String? _with_;
  String? get with_ => _$this._with_;
  set with_(String? with_) => _$this._with_ = with_;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  Leg? _leg;
  Leg? get leg => _$this._leg;
  set leg(Leg? leg) => _$this._leg = leg;

  String? _pickupTime;
  String? get pickupTime => _$this._pickupTime;
  set pickupTime(String? pickupTime) => _$this._pickupTime = pickupTime;

  double? _distanceKm;
  double? get distanceKm => _$this._distanceKm;
  set distanceKm(double? distanceKm) => _$this._distanceKm = distanceKm;

  double? _fuelPrice;
  double? get fuelPrice => _$this._fuelPrice;
  set fuelPrice(double? fuelPrice) => _$this._fuelPrice = fuelPrice;

  int? _fuelCostPkr;
  int? get fuelCostPkr => _$this._fuelCostPkr;
  set fuelCostPkr(int? fuelCostPkr) => _$this._fuelCostPkr = fuelCostPkr;

  int? _fairLowPkr;
  int? get fairLowPkr => _$this._fairLowPkr;
  set fairLowPkr(int? fairLowPkr) => _$this._fairLowPkr = fairLowPkr;

  int? _fairHighPkr;
  int? get fairHighPkr => _$this._fairHighPkr;
  set fairHighPkr(int? fairHighPkr) => _$this._fairHighPkr = fairHighPkr;

  int? _marketFairPkr;
  int? get marketFairPkr => _$this._marketFairPkr;
  set marketFairPkr(int? marketFairPkr) =>
      _$this._marketFairPkr = marketFairPkr;

  FareSessionStatusEnum? _status;
  FareSessionStatusEnum? get status => _$this._status;
  set status(FareSessionStatusEnum? status) => _$this._status = status;

  int? _agreedPkr;
  int? get agreedPkr => _$this._agreedPkr;
  set agreedPkr(int? agreedPkr) => _$this._agreedPkr = agreedPkr;

  FareSessionTurnEnum? _turn;
  FareSessionTurnEnum? get turn => _$this._turn;
  set turn(FareSessionTurnEnum? turn) => _$this._turn = turn;

  ListBuilder<FareBid>? _bids;
  ListBuilder<FareBid> get bids => _$this._bids ??= ListBuilder<FareBid>();
  set bids(ListBuilder<FareBid>? bids) => _$this._bids = bids;

  FareSessionBuilder() {
    FareSession._defaults(this);
  }

  FareSessionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _rideId = $v.rideId;
      _tripId = $v.tripId;
      _role = $v.role;
      _with_ = $v.with_;
      _serviceDate = $v.serviceDate;
      _leg = $v.leg;
      _pickupTime = $v.pickupTime;
      _distanceKm = $v.distanceKm;
      _fuelPrice = $v.fuelPrice;
      _fuelCostPkr = $v.fuelCostPkr;
      _fairLowPkr = $v.fairLowPkr;
      _fairHighPkr = $v.fairHighPkr;
      _marketFairPkr = $v.marketFairPkr;
      _status = $v.status;
      _agreedPkr = $v.agreedPkr;
      _turn = $v.turn;
      _bids = $v.bids.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FareSession other) {
    _$v = other as _$FareSession;
  }

  @override
  void update(void Function(FareSessionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FareSession build() => _build();

  _$FareSession _build() {
    _$FareSession _$result;
    try {
      _$result = _$v ??
          _$FareSession._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'FareSession', 'id'),
            rideId: BuiltValueNullFieldError.checkNotNull(
                rideId, r'FareSession', 'rideId'),
            tripId: BuiltValueNullFieldError.checkNotNull(
                tripId, r'FareSession', 'tripId'),
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'FareSession', 'role'),
            with_: BuiltValueNullFieldError.checkNotNull(
                with_, r'FareSession', 'with_'),
            serviceDate: BuiltValueNullFieldError.checkNotNull(
                serviceDate, r'FareSession', 'serviceDate'),
            leg: BuiltValueNullFieldError.checkNotNull(
                leg, r'FareSession', 'leg'),
            pickupTime: BuiltValueNullFieldError.checkNotNull(
                pickupTime, r'FareSession', 'pickupTime'),
            distanceKm: BuiltValueNullFieldError.checkNotNull(
                distanceKm, r'FareSession', 'distanceKm'),
            fuelPrice: BuiltValueNullFieldError.checkNotNull(
                fuelPrice, r'FareSession', 'fuelPrice'),
            fuelCostPkr: BuiltValueNullFieldError.checkNotNull(
                fuelCostPkr, r'FareSession', 'fuelCostPkr'),
            fairLowPkr: BuiltValueNullFieldError.checkNotNull(
                fairLowPkr, r'FareSession', 'fairLowPkr'),
            fairHighPkr: BuiltValueNullFieldError.checkNotNull(
                fairHighPkr, r'FareSession', 'fairHighPkr'),
            marketFairPkr: BuiltValueNullFieldError.checkNotNull(
                marketFairPkr, r'FareSession', 'marketFairPkr'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'FareSession', 'status'),
            agreedPkr: agreedPkr,
            turn: turn,
            bids: bids.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'bids';
        bids.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FareSession', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
