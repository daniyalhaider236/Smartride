// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_reassignment_offers200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListReassignmentOffers200Response
    extends ListReassignmentOffers200Response {
  @override
  final BuiltList<ReassignmentOffer>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListReassignmentOffers200Response(
          [void Function(ListReassignmentOffers200ResponseBuilder)? updates]) =>
      (ListReassignmentOffers200ResponseBuilder()..update(updates))._build();

  _$ListReassignmentOffers200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListReassignmentOffers200Response rebuild(
          void Function(ListReassignmentOffers200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListReassignmentOffers200ResponseBuilder toBuilder() =>
      ListReassignmentOffers200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListReassignmentOffers200Response &&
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
    return (newBuiltValueToStringHelper(r'ListReassignmentOffers200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListReassignmentOffers200ResponseBuilder
    implements
        Builder<ListReassignmentOffers200Response,
            ListReassignmentOffers200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListReassignmentOffers200Response? _$v;

  ListBuilder<ReassignmentOffer>? _data;
  ListBuilder<ReassignmentOffer> get data =>
      _$this._data ??= ListBuilder<ReassignmentOffer>();
  set data(covariant ListBuilder<ReassignmentOffer>? data) =>
      _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListReassignmentOffers200ResponseBuilder() {
    ListReassignmentOffers200Response._defaults(this);
  }

  ListReassignmentOffers200ResponseBuilder get _$this {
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
  void replace(covariant ListReassignmentOffers200Response other) {
    _$v = other as _$ListReassignmentOffers200Response;
  }

  @override
  void update(
      void Function(ListReassignmentOffers200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListReassignmentOffers200Response build() => _build();

  _$ListReassignmentOffers200Response _build() {
    _$ListReassignmentOffers200Response _$result;
    try {
      _$result = _$v ??
          _$ListReassignmentOffers200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListReassignmentOffers200Response', 'success'),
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
            r'ListReassignmentOffers200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
