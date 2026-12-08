// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_rating.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PendingRatingRaterRoleEnum _$pendingRatingRaterRoleEnum_rider =
    const PendingRatingRaterRoleEnum._('rider');
const PendingRatingRaterRoleEnum _$pendingRatingRaterRoleEnum_driver =
    const PendingRatingRaterRoleEnum._('driver');

PendingRatingRaterRoleEnum _$pendingRatingRaterRoleEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$pendingRatingRaterRoleEnum_rider;
    case 'driver':
      return _$pendingRatingRaterRoleEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PendingRatingRaterRoleEnum> _$pendingRatingRaterRoleEnumValues =
    BuiltSet<PendingRatingRaterRoleEnum>(const <PendingRatingRaterRoleEnum>[
  _$pendingRatingRaterRoleEnum_rider,
  _$pendingRatingRaterRoleEnum_driver,
]);

Serializer<PendingRatingRaterRoleEnum> _$pendingRatingRaterRoleEnumSerializer =
    _$PendingRatingRaterRoleEnumSerializer();

class _$PendingRatingRaterRoleEnumSerializer
    implements PrimitiveSerializer<PendingRatingRaterRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[PendingRatingRaterRoleEnum];
  @override
  final String wireName = 'PendingRatingRaterRoleEnum';

  @override
  Object serialize(Serializers serializers, PendingRatingRaterRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PendingRatingRaterRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PendingRatingRaterRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PendingRating extends PendingRating {
  @override
  final String rideId;
  @override
  final String tripId;
  @override
  final PendingRatingRaterRoleEnum raterRole;
  @override
  final String with_;
  @override
  final Date serviceDate;
  @override
  final Leg leg;
  @override
  final String? pickupTime;
  @override
  final BuiltList<RatingTag> tags;

  factory _$PendingRating([void Function(PendingRatingBuilder)? updates]) =>
      (PendingRatingBuilder()..update(updates))._build();

  _$PendingRating._(
      {required this.rideId,
      required this.tripId,
      required this.raterRole,
      required this.with_,
      required this.serviceDate,
      required this.leg,
      this.pickupTime,
      required this.tags})
      : super._();
  @override
  PendingRating rebuild(void Function(PendingRatingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PendingRatingBuilder toBuilder() => PendingRatingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PendingRating &&
        rideId == other.rideId &&
        tripId == other.tripId &&
        raterRole == other.raterRole &&
        with_ == other.with_ &&
        serviceDate == other.serviceDate &&
        leg == other.leg &&
        pickupTime == other.pickupTime &&
        tags == other.tags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rideId.hashCode);
    _$hash = $jc(_$hash, tripId.hashCode);
    _$hash = $jc(_$hash, raterRole.hashCode);
    _$hash = $jc(_$hash, with_.hashCode);
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jc(_$hash, pickupTime.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PendingRating')
          ..add('rideId', rideId)
          ..add('tripId', tripId)
          ..add('raterRole', raterRole)
          ..add('with_', with_)
          ..add('serviceDate', serviceDate)
          ..add('leg', leg)
          ..add('pickupTime', pickupTime)
          ..add('tags', tags))
        .toString();
  }
}

class PendingRatingBuilder
    implements Builder<PendingRating, PendingRatingBuilder> {
  _$PendingRating? _$v;

  String? _rideId;
  String? get rideId => _$this._rideId;
  set rideId(String? rideId) => _$this._rideId = rideId;

  String? _tripId;
  String? get tripId => _$this._tripId;
  set tripId(String? tripId) => _$this._tripId = tripId;

  PendingRatingRaterRoleEnum? _raterRole;
  PendingRatingRaterRoleEnum? get raterRole => _$this._raterRole;
  set raterRole(PendingRatingRaterRoleEnum? raterRole) =>
      _$this._raterRole = raterRole;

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

  ListBuilder<RatingTag>? _tags;
  ListBuilder<RatingTag> get tags => _$this._tags ??= ListBuilder<RatingTag>();
  set tags(ListBuilder<RatingTag>? tags) => _$this._tags = tags;

  PendingRatingBuilder() {
    PendingRating._defaults(this);
  }

  PendingRatingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rideId = $v.rideId;
      _tripId = $v.tripId;
      _raterRole = $v.raterRole;
      _with_ = $v.with_;
      _serviceDate = $v.serviceDate;
      _leg = $v.leg;
      _pickupTime = $v.pickupTime;
      _tags = $v.tags.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PendingRating other) {
    _$v = other as _$PendingRating;
  }

  @override
  void update(void Function(PendingRatingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PendingRating build() => _build();

  _$PendingRating _build() {
    _$PendingRating _$result;
    try {
      _$result = _$v ??
          _$PendingRating._(
            rideId: BuiltValueNullFieldError.checkNotNull(
                rideId, r'PendingRating', 'rideId'),
            tripId: BuiltValueNullFieldError.checkNotNull(
                tripId, r'PendingRating', 'tripId'),
            raterRole: BuiltValueNullFieldError.checkNotNull(
                raterRole, r'PendingRating', 'raterRole'),
            with_: BuiltValueNullFieldError.checkNotNull(
                with_, r'PendingRating', 'with_'),
            serviceDate: BuiltValueNullFieldError.checkNotNull(
                serviceDate, r'PendingRating', 'serviceDate'),
            leg: BuiltValueNullFieldError.checkNotNull(
                leg, r'PendingRating', 'leg'),
            pickupTime: pickupTime,
            tags: tags.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tags';
        tags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PendingRating', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
