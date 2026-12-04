// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_trip_position200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetTripPosition200Response extends GetTripPosition200Response {
  @override
  final VehiclePosition? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetTripPosition200Response(
          [void Function(GetTripPosition200ResponseBuilder)? updates]) =>
      (GetTripPosition200ResponseBuilder()..update(updates))._build();

  _$GetTripPosition200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetTripPosition200Response rebuild(
          void Function(GetTripPosition200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetTripPosition200ResponseBuilder toBuilder() =>
      GetTripPosition200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetTripPosition200Response &&
        data == other.data &&
        success == other.success &&
        meta == other.meta;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jc(_$hash, success.hashCode);
    _$hash = $jc(_$hash, meta.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GetTripPosition200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetTripPosition200ResponseBuilder
    implements
        Builder<GetTripPosition200Response, GetTripPosition200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetTripPosition200Response? _$v;

  VehiclePositionBuilder? _data;
  VehiclePositionBuilder get data => _$this._data ??= VehiclePositionBuilder();
  set data(covariant VehiclePositionBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetTripPosition200ResponseBuilder() {
    GetTripPosition200Response._defaults(this);
  }

  GetTripPosition200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data?.toBuilder();
      _success = $v.success;
      _meta = $v.meta.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant GetTripPosition200Response other) {
    _$v = other as _$GetTripPosition200Response;
  }

  @override
  void update(void Function(GetTripPosition200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetTripPosition200Response build() => _build();

  _$GetTripPosition200Response _build() {
    _$GetTripPosition200Response _$result;
    try {
      _$result = _$v ??
          _$GetTripPosition200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetTripPosition200Response', 'success'),
            meta: meta.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        _data?.build();

        _$failedField = 'meta';
        meta.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GetTripPosition200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
