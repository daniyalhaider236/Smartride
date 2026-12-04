// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_commutes200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListCommutes200Response extends ListCommutes200Response {
  @override
  final BuiltList<Commute>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListCommutes200Response(
          [void Function(ListCommutes200ResponseBuilder)? updates]) =>
      (ListCommutes200ResponseBuilder()..update(updates))._build();

  _$ListCommutes200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListCommutes200Response rebuild(
          void Function(ListCommutes200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListCommutes200ResponseBuilder toBuilder() =>
      ListCommutes200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListCommutes200Response &&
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
    return (newBuiltValueToStringHelper(r'ListCommutes200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListCommutes200ResponseBuilder
    implements
        Builder<ListCommutes200Response, ListCommutes200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListCommutes200Response? _$v;

  ListBuilder<Commute>? _data;
  ListBuilder<Commute> get data => _$this._data ??= ListBuilder<Commute>();
  set data(covariant ListBuilder<Commute>? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListCommutes200ResponseBuilder() {
    ListCommutes200Response._defaults(this);
  }

  ListCommutes200ResponseBuilder get _$this {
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
  void replace(covariant ListCommutes200Response other) {
    _$v = other as _$ListCommutes200Response;
  }

  @override
  void update(void Function(ListCommutes200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListCommutes200Response build() => _build();

  _$ListCommutes200Response _build() {
    _$ListCommutes200Response _$result;
    try {
      _$result = _$v ??
          _$ListCommutes200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListCommutes200Response', 'success'),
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
            r'ListCommutes200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
