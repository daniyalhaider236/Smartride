// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_push_token200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RegisterPushToken200Response extends RegisterPushToken200Response {
  @override
  final PushTokenRegistered? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$RegisterPushToken200Response(
          [void Function(RegisterPushToken200ResponseBuilder)? updates]) =>
      (RegisterPushToken200ResponseBuilder()..update(updates))._build();

  _$RegisterPushToken200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  RegisterPushToken200Response rebuild(
          void Function(RegisterPushToken200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RegisterPushToken200ResponseBuilder toBuilder() =>
      RegisterPushToken200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RegisterPushToken200Response &&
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
    return (newBuiltValueToStringHelper(r'RegisterPushToken200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class RegisterPushToken200ResponseBuilder
    implements
        Builder<RegisterPushToken200Response,
            RegisterPushToken200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$RegisterPushToken200Response? _$v;

  PushTokenRegisteredBuilder? _data;
  PushTokenRegisteredBuilder get data =>
      _$this._data ??= PushTokenRegisteredBuilder();
  set data(covariant PushTokenRegisteredBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  RegisterPushToken200ResponseBuilder() {
    RegisterPushToken200Response._defaults(this);
  }

  RegisterPushToken200ResponseBuilder get _$this {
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
  void replace(covariant RegisterPushToken200Response other) {
    _$v = other as _$RegisterPushToken200Response;
  }

  @override
  void update(void Function(RegisterPushToken200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RegisterPushToken200Response build() => _build();

  _$RegisterPushToken200Response _build() {
    _$RegisterPushToken200Response _$result;
    try {
      _$result = _$v ??
          _$RegisterPushToken200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'RegisterPushToken200Response', 'success'),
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
            r'RegisterPushToken200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
