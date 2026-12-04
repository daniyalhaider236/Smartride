// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_driver.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TripDriver extends TripDriver {
  @override
  final String firstName;
  @override
  final Vehicle vehicle;

  factory _$TripDriver([void Function(TripDriverBuilder)? updates]) =>
      (TripDriverBuilder()..update(updates))._build();

  _$TripDriver._({required this.firstName, required this.vehicle}) : super._();
  @override
  TripDriver rebuild(void Function(TripDriverBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TripDriverBuilder toBuilder() => TripDriverBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TripDriver &&
        firstName == other.firstName &&
        vehicle == other.vehicle;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, vehicle.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TripDriver')
          ..add('firstName', firstName)
          ..add('vehicle', vehicle))
        .toString();
  }
}

class TripDriverBuilder implements Builder<TripDriver, TripDriverBuilder> {
  _$TripDriver? _$v;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  VehicleBuilder? _vehicle;
  VehicleBuilder get vehicle => _$this._vehicle ??= VehicleBuilder();
  set vehicle(VehicleBuilder? vehicle) => _$this._vehicle = vehicle;

  TripDriverBuilder() {
    TripDriver._defaults(this);
  }

  TripDriverBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _firstName = $v.firstName;
      _vehicle = $v.vehicle.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TripDriver other) {
    _$v = other as _$TripDriver;
  }

  @override
  void update(void Function(TripDriverBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TripDriver build() => _build();

  _$TripDriver _build() {
    _$TripDriver _$result;
    try {
      _$result = _$v ??
          _$TripDriver._(
            firstName: BuiltValueNullFieldError.checkNotNull(
                firstName, r'TripDriver', 'firstName'),
            vehicle: vehicle.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'vehicle';
        vehicle.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TripDriver', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
