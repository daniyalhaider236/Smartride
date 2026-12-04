// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_rides200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListRides200Response extends ListRides200Response {
  @override
  final BuiltList<RideInstance>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListRides200Response(
          [void Function(ListRides200ResponseBuilder)? updates]) =>
      (ListRides200ResponseBuilder()..update(updates))._build();

  _$ListRides200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListRides200Response rebuild(
          void Function(ListRides200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListRides200ResponseBuilder toBuilder() =>
      ListRides200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListRides200Response &&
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
    return (newBuiltValueToStringHelper(r'ListRides200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListRides200ResponseBuilder
    implements
        Builder<ListRides200Response, ListRides200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListRides200Response? _$v;

  ListBuilder<RideInstance>? _data;
  ListBuilder<RideInstance> get data =>
      _$this._data ??= ListBuilder<RideInstance>();
  set data(covariant ListBuilder<RideInstance>? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListRides200ResponseBuilder() {
    ListRides200Response._defaults(this);
  }

  ListRides200ResponseBuilder get _$this {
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
  void replace(covariant ListRides200Response other) {
    _$v = other as _$ListRides200Response;
  }

  @override
  void update(void Function(ListRides200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListRides200Response build() => _build();

  _$ListRides200Response _build() {
    _$ListRides200Response _$result;
    try {
      _$result = _$v ??
          _$ListRides200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListRides200Response', 'success'),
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
            r'ListRides200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
