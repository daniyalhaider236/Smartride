// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_profile.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DriverProfileVerificationStatusEnum
    _$driverProfileVerificationStatusEnum_unverified =
    const DriverProfileVerificationStatusEnum._('unverified');
const DriverProfileVerificationStatusEnum
    _$driverProfileVerificationStatusEnum_pending =
    const DriverProfileVerificationStatusEnum._('pending');
const DriverProfileVerificationStatusEnum
    _$driverProfileVerificationStatusEnum_approved =
    const DriverProfileVerificationStatusEnum._('approved');
const DriverProfileVerificationStatusEnum
    _$driverProfileVerificationStatusEnum_rejected =
    const DriverProfileVerificationStatusEnum._('rejected');

DriverProfileVerificationStatusEnum
    _$driverProfileVerificationStatusEnumValueOf(String name) {
  switch (name) {
    case 'unverified':
      return _$driverProfileVerificationStatusEnum_unverified;
    case 'pending':
      return _$driverProfileVerificationStatusEnum_pending;
    case 'approved':
      return _$driverProfileVerificationStatusEnum_approved;
    case 'rejected':
      return _$driverProfileVerificationStatusEnum_rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DriverProfileVerificationStatusEnum>
    _$driverProfileVerificationStatusEnumValues = BuiltSet<
        DriverProfileVerificationStatusEnum>(const <DriverProfileVerificationStatusEnum>[
  _$driverProfileVerificationStatusEnum_unverified,
  _$driverProfileVerificationStatusEnum_pending,
  _$driverProfileVerificationStatusEnum_approved,
  _$driverProfileVerificationStatusEnum_rejected,
]);

Serializer<DriverProfileVerificationStatusEnum>
    _$driverProfileVerificationStatusEnumSerializer =
    _$DriverProfileVerificationStatusEnumSerializer();

class _$DriverProfileVerificationStatusEnumSerializer
    implements PrimitiveSerializer<DriverProfileVerificationStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'unverified': 'unverified',
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'unverified': 'unverified',
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[
    DriverProfileVerificationStatusEnum
  ];
  @override
  final String wireName = 'DriverProfileVerificationStatusEnum';

  @override
  Object serialize(
          Serializers serializers, DriverProfileVerificationStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DriverProfileVerificationStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DriverProfileVerificationStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DriverProfile extends DriverProfile {
  @override
  final String userId;
  @override
  final Vehicle vehicle;
  @override
  final DriverProfileVerificationStatusEnum verificationStatus;

  factory _$DriverProfile([void Function(DriverProfileBuilder)? updates]) =>
      (DriverProfileBuilder()..update(updates))._build();

  _$DriverProfile._(
      {required this.userId,
      required this.vehicle,
      required this.verificationStatus})
      : super._();
  @override
  DriverProfile rebuild(void Function(DriverProfileBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DriverProfileBuilder toBuilder() => DriverProfileBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DriverProfile &&
        userId == other.userId &&
        vehicle == other.vehicle &&
        verificationStatus == other.verificationStatus;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, vehicle.hashCode);
    _$hash = $jc(_$hash, verificationStatus.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DriverProfile')
          ..add('userId', userId)
          ..add('vehicle', vehicle)
          ..add('verificationStatus', verificationStatus))
        .toString();
  }
}

class DriverProfileBuilder
    implements Builder<DriverProfile, DriverProfileBuilder> {
  _$DriverProfile? _$v;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  VehicleBuilder? _vehicle;
  VehicleBuilder get vehicle => _$this._vehicle ??= VehicleBuilder();
  set vehicle(VehicleBuilder? vehicle) => _$this._vehicle = vehicle;

  DriverProfileVerificationStatusEnum? _verificationStatus;
  DriverProfileVerificationStatusEnum? get verificationStatus =>
      _$this._verificationStatus;
  set verificationStatus(
          DriverProfileVerificationStatusEnum? verificationStatus) =>
      _$this._verificationStatus = verificationStatus;

  DriverProfileBuilder() {
    DriverProfile._defaults(this);
  }

  DriverProfileBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _vehicle = $v.vehicle.toBuilder();
      _verificationStatus = $v.verificationStatus;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DriverProfile other) {
    _$v = other as _$DriverProfile;
  }

  @override
  void update(void Function(DriverProfileBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DriverProfile build() => _build();

  _$DriverProfile _build() {
    _$DriverProfile _$result;
    try {
      _$result = _$v ??
          _$DriverProfile._(
            userId: BuiltValueNullFieldError.checkNotNull(
                userId, r'DriverProfile', 'userId'),
            vehicle: vehicle.build(),
            verificationStatus: BuiltValueNullFieldError.checkNotNull(
                verificationStatus, r'DriverProfile', 'verificationStatus'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'vehicle';
        vehicle.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DriverProfile', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
