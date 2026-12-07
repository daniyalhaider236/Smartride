// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_emergency_contacts200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GetEmergencyContacts200Response
    extends GetEmergencyContacts200Response {
  @override
  final BuiltList<EmergencyContact>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$GetEmergencyContacts200Response(
          [void Function(GetEmergencyContacts200ResponseBuilder)? updates]) =>
      (GetEmergencyContacts200ResponseBuilder()..update(updates))._build();

  _$GetEmergencyContacts200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  GetEmergencyContacts200Response rebuild(
          void Function(GetEmergencyContacts200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetEmergencyContacts200ResponseBuilder toBuilder() =>
      GetEmergencyContacts200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetEmergencyContacts200Response &&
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
    return (newBuiltValueToStringHelper(r'GetEmergencyContacts200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class GetEmergencyContacts200ResponseBuilder
    implements
        Builder<GetEmergencyContacts200Response,
            GetEmergencyContacts200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetEmergencyContacts200Response? _$v;

  ListBuilder<EmergencyContact>? _data;
  ListBuilder<EmergencyContact> get data =>
      _$this._data ??= ListBuilder<EmergencyContact>();
  set data(covariant ListBuilder<EmergencyContact>? data) =>
      _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  GetEmergencyContacts200ResponseBuilder() {
    GetEmergencyContacts200Response._defaults(this);
  }

  GetEmergencyContacts200ResponseBuilder get _$this {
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
  void replace(covariant GetEmergencyContacts200Response other) {
    _$v = other as _$GetEmergencyContacts200Response;
  }

  @override
  void update(void Function(GetEmergencyContacts200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetEmergencyContacts200Response build() => _build();

  _$GetEmergencyContacts200Response _build() {
    _$GetEmergencyContacts200Response _$result;
    try {
      _$result = _$v ??
          _$GetEmergencyContacts200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'GetEmergencyContacts200Response', 'success'),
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
            r'GetEmergencyContacts200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
