// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_ride_fare200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetRideFare200Response extends GetRideFare200Response {
  @override
  final FareSession? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetRideFare200Response(
          [void Function(GetRideFare200ResponseBuilder)? updates]) =>
      (GetRideFare200ResponseBuilder()..update(updates))._build();

  _$GetRideFare200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetRideFare200Response rebuild(
          void Function(GetRideFare200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetRideFare200ResponseBuilder toBuilder() =>
      GetRideFare200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetRideFare200Response &&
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
    return (newBuiltValueToStringHelper(r'GetRideFare200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetRideFare200ResponseBuilder
    implements
        Builder<GetRideFare200Response, GetRideFare200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetRideFare200Response? _$v;

  FareSessionBuilder? _data;
  FareSessionBuilder get data => _$this._data ??= FareSessionBuilder();
  set data(covariant FareSessionBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetRideFare200ResponseBuilder() {
    GetRideFare200Response._defaults(this);
  }

  GetRideFare200ResponseBuilder get _$this {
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
  void replace(covariant GetRideFare200Response other) {
    _$v = other as _$GetRideFare200Response;
  }

  @override
  void update(void Function(GetRideFare200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetRideFare200Response build() => _build();

  _$GetRideFare200Response _build() {
    _$GetRideFare200Response _$result;
    try {
      _$result = _$v ??
          _$GetRideFare200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetRideFare200Response', 'success'),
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
            r'GetRideFare200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
