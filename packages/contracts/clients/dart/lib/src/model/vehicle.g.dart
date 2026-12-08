// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Vehicle extends Vehicle {
  @override
  final String makeModel;
  @override
  final String? colour;
  @override
  final String plate;
  @override
  final int seats;
  @override
  final int? engineCc;

  factory _$Vehicle([void Function(VehicleBuilder)? updates]) =>
      (VehicleBuilder()..update(updates))._build();

  _$Vehicle._(
      {required this.makeModel,
      this.colour,
      required this.plate,
      required this.seats,
      this.engineCc})
      : super._();
  @override
  Vehicle rebuild(void Function(VehicleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VehicleBuilder toBuilder() => VehicleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Vehicle &&
        makeModel == other.makeModel &&
        colour == other.colour &&
        plate == other.plate &&
        seats == other.seats &&
        engineCc == other.engineCc;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, makeModel.hashCode);
    _$hash = $jc(_$hash, colour.hashCode);
    _$hash = $jc(_$hash, plate.hashCode);
    _$hash = $jc(_$hash, seats.hashCode);
    _$hash = $jc(_$hash, engineCc.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Vehicle')
          ..add('makeModel', makeModel)
          ..add('colour', colour)
          ..add('plate', plate)
          ..add('seats', seats)
          ..add('engineCc', engineCc))
        .toString();
  }
}

class VehicleBuilder implements Builder<Vehicle, VehicleBuilder> {
  _$Vehicle? _$v;

  String? _makeModel;
  String? get makeModel => _$this._makeModel;
  set makeModel(String? makeModel) => _$this._makeModel = makeModel;

  String? _colour;
  String? get colour => _$this._colour;
  set colour(String? colour) => _$this._colour = colour;

  String? _plate;
  String? get plate => _$this._plate;
  set plate(String? plate) => _$this._plate = plate;

  int? _seats;
  int? get seats => _$this._seats;
  set seats(int? seats) => _$this._seats = seats;

  int? _engineCc;
  int? get engineCc => _$this._engineCc;
  set engineCc(int? engineCc) => _$this._engineCc = engineCc;

  VehicleBuilder() {
    Vehicle._defaults(this);
  }

  VehicleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _makeModel = $v.makeModel;
      _colour = $v.colour;
      _plate = $v.plate;
      _seats = $v.seats;
      _engineCc = $v.engineCc;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Vehicle other) {
    _$v = other as _$Vehicle;
  }

  @override
  void update(void Function(VehicleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Vehicle build() => _build();

  _$Vehicle _build() {
    final _$result = _$v ??
        _$Vehicle._(
          makeModel: BuiltValueNullFieldError.checkNotNull(
              makeModel, r'Vehicle', 'makeModel'),
          colour: colour,
          plate:
              BuiltValueNullFieldError.checkNotNull(plate, r'Vehicle', 'plate'),
          seats:
              BuiltValueNullFieldError.checkNotNull(seats, r'Vehicle', 'seats'),
          engineCc: engineCc,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
