// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_batch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LocationBatch extends LocationBatch {
  @override
  final String deviceId;
  @override
  final BuiltList<LocationSample> samples;

  factory _$LocationBatch([void Function(LocationBatchBuilder)? updates]) =>
      (LocationBatchBuilder()..update(updates))._build();

  _$LocationBatch._({required this.deviceId, required this.samples})
      : super._();
  @override
  LocationBatch rebuild(void Function(LocationBatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LocationBatchBuilder toBuilder() => LocationBatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LocationBatch &&
        deviceId == other.deviceId &&
        samples == other.samples;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, samples.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LocationBatch')
          ..add('deviceId', deviceId)
          ..add('samples', samples))
        .toString();
  }
}

class LocationBatchBuilder
    implements Builder<LocationBatch, LocationBatchBuilder> {
  _$LocationBatch? _$v;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  ListBuilder<LocationSample>? _samples;
  ListBuilder<LocationSample> get samples =>
      _$this._samples ??= ListBuilder<LocationSample>();
  set samples(ListBuilder<LocationSample>? samples) =>
      _$this._samples = samples;

  LocationBatchBuilder() {
    LocationBatch._defaults(this);
  }

  LocationBatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deviceId = $v.deviceId;
      _samples = $v.samples.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LocationBatch other) {
    _$v = other as _$LocationBatch;
  }

  @override
  void update(void Function(LocationBatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LocationBatch build() => _build();

  _$LocationBatch _build() {
    _$LocationBatch _$result;
    try {
      _$result = _$v ??
          _$LocationBatch._(
            deviceId: BuiltValueNullFieldError.checkNotNull(
                deviceId, r'LocationBatch', 'deviceId'),
            samples: samples.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'samples';
        samples.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'LocationBatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
