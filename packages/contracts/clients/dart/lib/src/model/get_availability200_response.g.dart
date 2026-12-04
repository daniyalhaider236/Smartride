// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_availability200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetAvailability200Response extends GetAvailability200Response {
  @override
  final Availability? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetAvailability200Response(
          [void Function(GetAvailability200ResponseBuilder)? updates]) =>
      (GetAvailability200ResponseBuilder()..update(updates))._build();

  _$GetAvailability200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetAvailability200Response rebuild(
          void Function(GetAvailability200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetAvailability200ResponseBuilder toBuilder() =>
      GetAvailability200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetAvailability200Response &&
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
    return (newBuiltValueToStringHelper(r'GetAvailability200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetAvailability200ResponseBuilder
    implements
        Builder<GetAvailability200Response, GetAvailability200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetAvailability200Response? _$v;

  AvailabilityBuilder? _data;
  AvailabilityBuilder get data => _$this._data ??= AvailabilityBuilder();
  set data(covariant AvailabilityBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetAvailability200ResponseBuilder() {
    GetAvailability200Response._defaults(this);
  }

  GetAvailability200ResponseBuilder get _$this {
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
  void replace(covariant GetAvailability200Response other) {
    _$v = other as _$GetAvailability200Response;
  }

  @override
  void update(void Function(GetAvailability200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetAvailability200Response build() => _build();

  _$GetAvailability200Response _build() {
    _$GetAvailability200Response _$result;
    try {
      _$result = _$v ??
          _$GetAvailability200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetAvailability200Response', 'success'),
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
            r'GetAvailability200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
