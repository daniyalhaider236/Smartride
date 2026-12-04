// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_profile_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DriverProfileInput extends DriverProfileInput {
  @override
  final Vehicle vehicle;

  factory _$DriverProfileInput(
          [void Function(DriverProfileInputBuilder)? updates]) =>
      (DriverProfileInputBuilder()..update(updates))._build();

  _$DriverProfileInput._({required this.vehicle}) : super._();
  @override
  DriverProfileInput rebuild(
          void Function(DriverProfileInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DriverProfileInputBuilder toBuilder() =>
      DriverProfileInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DriverProfileInput && vehicle == other.vehicle;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, vehicle.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DriverProfileInput')
          ..add('vehicle', vehicle))
        .toString();
  }
}

class DriverProfileInputBuilder
    implements Builder<DriverProfileInput, DriverProfileInputBuilder> {
  _$DriverProfileInput? _$v;

  VehicleBuilder? _vehicle;
  VehicleBuilder get vehicle => _$this._vehicle ??= VehicleBuilder();
  set vehicle(VehicleBuilder? vehicle) => _$this._vehicle = vehicle;

  DriverProfileInputBuilder() {
    DriverProfileInput._defaults(this);
  }

  DriverProfileInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _vehicle = $v.vehicle.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DriverProfileInput other) {
    _$v = other as _$DriverProfileInput;
  }

  @override
  void update(void Function(DriverProfileInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DriverProfileInput build() => _build();

  _$DriverProfileInput _build() {
    _$DriverProfileInput _$result;
    try {
      _$result = _$v ??
          _$DriverProfileInput._(
            vehicle: vehicle.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'vehicle';
        vehicle.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DriverProfileInput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
