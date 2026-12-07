// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_safe200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SosSafe200Response extends SosSafe200Response {
  @override
  final SosAlert? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$SosSafe200Response(
          [void Function(SosSafe200ResponseBuilder)? updates]) =>
      (SosSafe200ResponseBuilder()..update(updates))._build();

  _$SosSafe200Response._({this.data, required this.success, required this.meta})
      : super._();
  @override
  SosSafe200Response rebuild(
          void Function(SosSafe200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SosSafe200ResponseBuilder toBuilder() =>
      SosSafe200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SosSafe200Response &&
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
    return (newBuiltValueToStringHelper(r'SosSafe200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class SosSafe200ResponseBuilder
    implements
        Builder<SosSafe200Response, SosSafe200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$SosSafe200Response? _$v;

  SosAlertBuilder? _data;
  SosAlertBuilder get data => _$this._data ??= SosAlertBuilder();
  set data(covariant SosAlertBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  SosSafe200ResponseBuilder() {
    SosSafe200Response._defaults(this);
  }

  SosSafe200ResponseBuilder get _$this {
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
  void replace(covariant SosSafe200Response other) {
    _$v = other as _$SosSafe200Response;
  }

  @override
  void update(void Function(SosSafe200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SosSafe200Response build() => _build();

  _$SosSafe200Response _build() {
    _$SosSafe200Response _$result;
    try {
      _$result = _$v ??
          _$SosSafe200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'SosSafe200Response', 'success'),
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
            r'SosSafe200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
