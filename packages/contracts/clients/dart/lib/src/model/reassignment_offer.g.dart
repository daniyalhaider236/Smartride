// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reassignment_offer.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReassignmentOfferTierEnum _$reassignmentOfferTierEnum_backup =
    const ReassignmentOfferTierEnum._('backup');
const ReassignmentOfferTierEnum _$reassignmentOfferTierEnum_surge =
    const ReassignmentOfferTierEnum._('surge');

ReassignmentOfferTierEnum _$reassignmentOfferTierEnumValueOf(String name) {
  switch (name) {
    case 'backup':
      return _$reassignmentOfferTierEnum_backup;
    case 'surge':
      return _$reassignmentOfferTierEnum_surge;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReassignmentOfferTierEnum> _$reassignmentOfferTierEnumValues =
    BuiltSet<ReassignmentOfferTierEnum>(const <ReassignmentOfferTierEnum>[
  _$reassignmentOfferTierEnum_backup,
  _$reassignmentOfferTierEnum_surge,
]);

const ReassignmentOfferStatusEnum _$reassignmentOfferStatusEnum_open =
    const ReassignmentOfferStatusEnum._('open');
const ReassignmentOfferStatusEnum _$reassignmentOfferStatusEnum_accepted =
    const ReassignmentOfferStatusEnum._('accepted');
const ReassignmentOfferStatusEnum _$reassignmentOfferStatusEnum_declined =
    const ReassignmentOfferStatusEnum._('declined');
const ReassignmentOfferStatusEnum _$reassignmentOfferStatusEnum_withdrawn =
    const ReassignmentOfferStatusEnum._('withdrawn');

ReassignmentOfferStatusEnum _$reassignmentOfferStatusEnumValueOf(String name) {
  switch (name) {
    case 'open':
      return _$reassignmentOfferStatusEnum_open;
    case 'accepted':
      return _$reassignmentOfferStatusEnum_accepted;
    case 'declined':
      return _$reassignmentOfferStatusEnum_declined;
    case 'withdrawn':
      return _$reassignmentOfferStatusEnum_withdrawn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReassignmentOfferStatusEnum>
    _$reassignmentOfferStatusEnumValues =
    BuiltSet<ReassignmentOfferStatusEnum>(const <ReassignmentOfferStatusEnum>[
  _$reassignmentOfferStatusEnum_open,
  _$reassignmentOfferStatusEnum_accepted,
  _$reassignmentOfferStatusEnum_declined,
  _$reassignmentOfferStatusEnum_withdrawn,
]);

Serializer<ReassignmentOfferTierEnum> _$reassignmentOfferTierEnumSerializer =
    _$ReassignmentOfferTierEnumSerializer();
Serializer<ReassignmentOfferStatusEnum>
    _$reassignmentOfferStatusEnumSerializer =
    _$ReassignmentOfferStatusEnumSerializer();

class _$ReassignmentOfferTierEnumSerializer
    implements PrimitiveSerializer<ReassignmentOfferTierEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'backup': 'backup',
    'surge': 'surge',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'backup': 'backup',
    'surge': 'surge',
  };

  @override
  final Iterable<Type> types = const <Type>[ReassignmentOfferTierEnum];
  @override
  final String wireName = 'ReassignmentOfferTierEnum';

  @override
  Object serialize(Serializers serializers, ReassignmentOfferTierEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReassignmentOfferTierEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReassignmentOfferTierEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ReassignmentOfferStatusEnumSerializer
    implements PrimitiveSerializer<ReassignmentOfferStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'open': 'open',
    'accepted': 'accepted',
    'declined': 'declined',
    'withdrawn': 'withdrawn',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'open': 'open',
    'accepted': 'accepted',
    'declined': 'declined',
    'withdrawn': 'withdrawn',
  };

  @override
  final Iterable<Type> types = const <Type>[ReassignmentOfferStatusEnum];
  @override
  final String wireName = 'ReassignmentOfferStatusEnum';

  @override
  Object serialize(Serializers serializers, ReassignmentOfferStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReassignmentOfferStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReassignmentOfferStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ReassignmentOffer extends ReassignmentOffer {
  @override
  final String id;
  @override
  final String tripId;
  @override
  final ReassignmentOfferTierEnum tier;
  @override
  final Leg leg;
  @override
  final Date serviceDate;
  @override
  final String pickupTime;
  @override
  final int riders;
  @override
  final double distanceKm;
  @override
  final ReassignmentOfferStatusEnum status;
  @override
  final DateTime? eta;

  factory _$ReassignmentOffer(
          [void Function(ReassignmentOfferBuilder)? updates]) =>
      (ReassignmentOfferBuilder()..update(updates))._build();

  _$ReassignmentOffer._(
      {required this.id,
      required this.tripId,
      required this.tier,
      required this.leg,
      required this.serviceDate,
      required this.pickupTime,
      required this.riders,
      required this.distanceKm,
      required this.status,
      this.eta})
      : super._();
  @override
  ReassignmentOffer rebuild(void Function(ReassignmentOfferBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReassignmentOfferBuilder toBuilder() =>
      ReassignmentOfferBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReassignmentOffer &&
        id == other.id &&
        tripId == other.tripId &&
        tier == other.tier &&
        leg == other.leg &&
        serviceDate == other.serviceDate &&
        pickupTime == other.pickupTime &&
        riders == other.riders &&
        distanceKm == other.distanceKm &&
        status == other.status &&
        eta == other.eta;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, tier.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, pickupTime.hashCode);
    _$hash = $jc(_$hash, riders.hashCode);
    _$hash = $jc(_$hash, distanceKm.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, eta.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReassignmentOffer')
          ..add('id', id)
          ..add('tripId', tripId)
          ..add('tier', tier)
          ..add('leg', leg)
          ..add('serviceDate', serviceDate)
          ..add('pickupTime', pickupTime)
          ..add('riders', riders)
          ..add('distanceKm', distanceKm)
          ..add('status', status)
          ..add('eta', eta))
        .toString();
  }
}

class ReassignmentOfferBuilder
    implements Builder<ReassignmentOffer, ReassignmentOfferBuilder> {
  _$ReassignmentOffer? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  ReassignmentOfferTierEnum? _tier;
  ReassignmentOfferTierEnum? get tier => _$this._tier;
  set tier(ReassignmentOfferTierEnum? tier) => _$this._tier = tier;

  Leg? _leg;
  Leg? get leg => _$this._leg;
  set leg(Leg? leg) => _$this._leg = leg;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  String? _pickupTime;
  String? get pickupTime => _$this._pickupTime;
  set pickupTime(String? pickupTime) => _$this._pickupTime = pickupTime;

  int? _riders;
  int? get riders => _$this._riders;
  set riders(int? riders) => _$this._riders = riders;

  double? _distanceKm;
  double? get distanceKm => _$this._distanceKm;
  set distanceKm(double? distanceKm) => _$this._distanceKm = distanceKm;

  ReassignmentOfferStatusEnum? _status;
  ReassignmentOfferStatusEnum? get status => _$this._status;
  set status(ReassignmentOfferStatusEnum? status) => _$this._status = status;

  DateTime? _eta;
  DateTime? get eta => _$this._eta;
  set eta(DateTime? eta) => _$this._eta = eta;

  ReassignmentOfferBuilder() {
    ReassignmentOffer._defaults(this);
  }

  ReassignmentOfferBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _tripId = $v.tripId;
      _tier = $v.tier;
      _leg = $v.leg;
      _serviceDate = $v.serviceDate;
      _pickupTime = $v.pickupTime;
      _riders = $v.riders;
      _distanceKm = $v.distanceKm;
      _status = $v.status;
      _eta = $v.eta;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReassignmentOffer other) {
    _$v = other as _$ReassignmentOffer;
  }

  @override
  void update(void Function(ReassignmentOfferBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReassignmentOffer build() => _build();

  _$ReassignmentOffer _build() {
    final _$result = _$v ??
        _$ReassignmentOffer._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ReassignmentOffer', 'id'),
          tripId: BuiltValueNullFieldError.checkNotNull(
              tripId, r'ReassignmentOffer', 'tripId'),
          tier: BuiltValueNullFieldError.checkNotNull(
              tier, r'ReassignmentOffer', 'tier'),
          leg: BuiltValueNullFieldError.checkNotNull(
              leg, r'ReassignmentOffer', 'leg'),
          serviceDate: BuiltValueNullFieldError.checkNotNull(
              serviceDate, r'ReassignmentOffer', 'serviceDate'),
          pickupTime: BuiltValueNullFieldError.checkNotNull(
              pickupTime, r'ReassignmentOffer', 'pickupTime'),
          riders: BuiltValueNullFieldError.checkNotNull(
              riders, r'ReassignmentOffer', 'riders'),
          distanceKm: BuiltValueNullFieldError.checkNotNull(
              distanceKm, r'ReassignmentOffer', 'distanceKm'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'ReassignmentOffer', 'status'),
          eta: eta,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
