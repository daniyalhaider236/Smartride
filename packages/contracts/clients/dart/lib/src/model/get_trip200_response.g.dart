// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_trip200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetTrip200Response extends GetTrip200Response {
  @override
  final Trip? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetTrip200Response(
          [void Function(GetTrip200ResponseBuilder)? updates]) =>
      (GetTrip200ResponseBuilder()..update(updates))._build();

  _$GetTrip200Response._({this.data, required this.success, required this.meta})
      : super._();
  @override
  GetTrip200Response rebuild(
          void Function(GetTrip200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetTrip200ResponseBuilder toBuilder() =>
      GetTrip200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetTrip200Response &&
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
    return (newBuiltValueToStringHelper(r'GetTrip200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetTrip200ResponseBuilder
    implements
        Builder<GetTrip200Response, GetTrip200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetTrip200Response? _$v;

  TripBuilder? _data;
  TripBuilder get data => _$this._data ??= TripBuilder();
  set data(covariant TripBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetTrip200ResponseBuilder() {
    GetTrip200Response._defaults(this);
  }

  GetTrip200ResponseBuilder get _$this {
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
  void replace(covariant GetTrip200Response other) {
    _$v = other as _$GetTrip200Response;
  }

  @override
  void update(void Function(GetTrip200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetTrip200Response build() => _build();

  _$GetTrip200Response _build() {
    _$GetTrip200Response _$result;
    try {
      _$result = _$v ??
          _$GetTrip200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetTrip200Response', 'success'),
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
            r'GetTrip200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
