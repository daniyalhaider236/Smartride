// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_member.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TripMember extends TripMember {
  @override
  final String id;
  @override
  final String firstName;
  @override
  final Place pickup;
  @override
  final Place dropoff;
  @override
  final int order;
  @override
  final String? plannedPickupTime;
  @override
  final MemberStatus status;

  factory _$TripMember([void Function(TripMemberBuilder)? updates]) =>
      (TripMemberBuilder()..update(updates))._build();

  _$TripMember._(
      {required this.id,
      required this.firstName,
      required this.pickup,
      required this.dropoff,
      required this.order,
      this.plannedPickupTime,
      required this.status})
      : super._();
  @override
  TripMember rebuild(void Function(TripMemberBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TripMemberBuilder toBuilder() => TripMemberBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TripMember &&
        id == other.id &&
        firstName == other.firstName &&
        pickup == other.pickup &&
        dropoff == other.dropoff &&
        order == other.order &&
        plannedPickupTime == other.plannedPickupTime &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, pickup.hashCode);
    _$hash = $jc(_$hash, dropoff.hashCode);
    _$hash = $jc(_$hash, order.hashCode);
    _$hash = $jc(_$hash, plannedPickupTime.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TripMember')
          ..add('id', id)
          ..add('firstName', firstName)
          ..add('pickup', pickup)
          ..add('dropoff', dropoff)
          ..add('order', order)
          ..add('plannedPickupTime', plannedPickupTime)
          ..add('status', status))
        .toString();
  }
}

class TripMemberBuilder implements Builder<TripMember, TripMemberBuilder> {
  _$TripMember? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  PlaceBuilder? _pickup;
  PlaceBuilder get pickup => _$this._pickup ??= PlaceBuilder();
  set pickup(PlaceBuilder? pickup) => _$this._pickup = pickup;

  PlaceBuilder? _dropoff;
  PlaceBuilder get dropoff => _$this._dropoff ??= PlaceBuilder();
  set dropoff(PlaceBuilder? dropoff) => _$this._dropoff = dropoff;

  int? _order;
  int? get order => _$this._order;
  set order(int? order) => _$this._order = order;

  String? _plannedPickupTime;
  String? get plannedPickupTime => _$this._plannedPickupTime;
  set plannedPickupTime(String? plannedPickupTime) =>
      _$this._plannedPickupTime = plannedPickupTime;

  MemberStatus? _status;
  MemberStatus? get status => _$this._status;
  set status(MemberStatus? status) => _$this._status = status;

  TripMemberBuilder() {
    TripMember._defaults(this);
  }

  TripMemberBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _firstName = $v.firstName;
      _pickup = $v.pickup.toBuilder();
      _dropoff = $v.dropoff.toBuilder();
      _order = $v.order;
      _plannedPickupTime = $v.plannedPickupTime;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TripMember other) {
    _$v = other as _$TripMember;
  }

  @override
  void update(void Function(TripMemberBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TripMember build() => _build();

  _$TripMember _build() {
    _$TripMember _$result;
    try {
      _$result = _$v ??
          _$TripMember._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'TripMember', 'id'),
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'TripMember', 'firstName'),
            pickup: pickup.build(),
            dropoff: dropoff.build(),
            order: BuiltValueNullFieldError.checkNotNull(
                order, r'TripMember', 'order'),
            plannedPickupTime: plannedPickupTime,
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'TripMember', 'status'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'pickup';
        pickup.build();
        _$failedField = 'dropoff';
        dropoff.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TripMember', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
