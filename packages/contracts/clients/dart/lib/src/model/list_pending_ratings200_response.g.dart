// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_pending_ratings200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListPendingRatings200Response extends ListPendingRatings200Response {
  @override
  final BuiltList<PendingRating>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListPendingRatings200Response(
          [void Function(ListPendingRatings200ResponseBuilder)? updates]) =>
      (ListPendingRatings200ResponseBuilder()..update(updates))._build();

  _$ListPendingRatings200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListPendingRatings200Response rebuild(
          void Function(ListPendingRatings200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListPendingRatings200ResponseBuilder toBuilder() =>
      ListPendingRatings200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListPendingRatings200Response &&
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
    return (newBuiltValueToStringHelper(r'ListPendingRatings200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListPendingRatings200ResponseBuilder
    implements
        Builder<ListPendingRatings200Response,
            ListPendingRatings200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListPendingRatings200Response? _$v;

  ListBuilder<PendingRating>? _data;
  ListBuilder<PendingRating> get data =>
      _$this._data ??= ListBuilder<PendingRating>();
  set data(covariant ListBuilder<PendingRating>? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListPendingRatings200ResponseBuilder() {
    ListPendingRatings200Response._defaults(this);
  }

  ListPendingRatings200ResponseBuilder get _$this {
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
  void replace(covariant ListPendingRatings200Response other) {
    _$v = other as _$ListPendingRatings200Response;
  }

  @override
  void update(void Function(ListPendingRatings200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListPendingRatings200Response build() => _build();

  _$ListPendingRatings200Response _build() {
    _$ListPendingRatings200Response _$result;
    try {
      _$result = _$v ??
          _$ListPendingRatings200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListPendingRatings200Response', 'success'),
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
            r'ListPendingRatings200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
