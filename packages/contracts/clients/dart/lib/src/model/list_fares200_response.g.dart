// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_fares200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListFares200Response extends ListFares200Response {
  @override
  final BuiltList<FareSession>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListFares200Response(
          [void Function(ListFares200ResponseBuilder)? updates]) =>
      (ListFares200ResponseBuilder()..update(updates))._build();

  _$ListFares200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListFares200Response rebuild(
          void Function(ListFares200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListFares200ResponseBuilder toBuilder() =>
      ListFares200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListFares200Response &&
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
    return (newBuiltValueToStringHelper(r'ListFares200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListFares200ResponseBuilder
    implements
        Builder<ListFares200Response, ListFares200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListFares200Response? _$v;

  ListBuilder<FareSession>? _data;
  ListBuilder<FareSession> get data =>
      _$this._data ??= ListBuilder<FareSession>();
  set data(covariant ListBuilder<FareSession>? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListFares200ResponseBuilder() {
    ListFares200Response._defaults(this);
  }

  ListFares200ResponseBuilder get _$this {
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
  void replace(covariant ListFares200Response other) {
    _$v = other as _$ListFares200Response;
  }

  @override
  void update(void Function(ListFares200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListFares200Response build() => _build();

  _$ListFares200Response _build() {
    _$ListFares200Response _$result;
    try {
      _$result = _$v ??
          _$ListFares200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListFares200Response', 'success'),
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
            r'ListFares200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
