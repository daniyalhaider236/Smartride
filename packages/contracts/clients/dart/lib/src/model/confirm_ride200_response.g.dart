// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_ride200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ConfirmRide200Response extends ConfirmRide200Response {
  @override
  final RideInstance? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ConfirmRide200Response(
          [void Function(ConfirmRide200ResponseBuilder)? updates]) =>
      (ConfirmRide200ResponseBuilder()..update(updates))._build();

  _$ConfirmRide200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ConfirmRide200Response rebuild(
          void Function(ConfirmRide200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ConfirmRide200ResponseBuilder toBuilder() =>
      ConfirmRide200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ConfirmRide200Response &&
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
    return (newBuiltValueToStringHelper(r'ConfirmRide200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ConfirmRide200ResponseBuilder
    implements
        Builder<ConfirmRide200Response, ConfirmRide200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ConfirmRide200Response? _$v;

  RideInstanceBuilder? _data;
  RideInstanceBuilder get data => _$this._data ??= RideInstanceBuilder();
  set data(covariant RideInstanceBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ConfirmRide200ResponseBuilder() {
    ConfirmRide200Response._defaults(this);
  }

  ConfirmRide200ResponseBuilder get _$this {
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
  void replace(covariant ConfirmRide200Response other) {
    _$v = other as _$ConfirmRide200Response;
  }

  @override
  void update(void Function(ConfirmRide200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ConfirmRide200Response build() => _build();

  _$ConfirmRide200Response _build() {
    _$ConfirmRide200Response _$result;
    try {
      _$result = _$v ??
          _$ConfirmRide200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ConfirmRide200Response', 'success'),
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
            r'ConfirmRide200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
