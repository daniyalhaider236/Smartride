// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_trips200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ListTrips200Response extends ListTrips200Response {
  @override
  final BuiltList<Trip>? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$ListTrips200Response(
          [void Function(ListTrips200ResponseBuilder)? updates]) =>
      (ListTrips200ResponseBuilder()..update(updates))._build();

  _$ListTrips200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  ListTrips200Response rebuild(
          void Function(ListTrips200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListTrips200ResponseBuilder toBuilder() =>
      ListTrips200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListTrips200Response &&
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
    return (newBuiltValueToStringHelper(r'ListTrips200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class ListTrips200ResponseBuilder
    implements
        Builder<ListTrips200Response, ListTrips200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListTrips200Response? _$v;

  ListBuilder<Trip>? _data;
  ListBuilder<Trip> get data => _$this._data ??= ListBuilder<Trip>();
  set data(covariant ListBuilder<Trip>? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  ListTrips200ResponseBuilder() {
    ListTrips200Response._defaults(this);
  }

  ListTrips200ResponseBuilder get _$this {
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
  void replace(covariant ListTrips200Response other) {
    _$v = other as _$ListTrips200Response;
  }

  @override
  void update(void Function(ListTrips200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListTrips200Response build() => _build();

  _$ListTrips200Response _build() {
    _$ListTrips200Response _$result;
    try {
      _$result = _$v ??
          _$ListTrips200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'ListTrips200Response', 'success'),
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
            r'ListTrips200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
