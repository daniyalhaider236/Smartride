// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_reassignment_offer200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AcceptReassignmentOffer200Response
    extends AcceptReassignmentOffer200Response {
  @override
  final ReassignmentOffer? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$AcceptReassignmentOffer200Response(
          [void Function(AcceptReassignmentOffer200ResponseBuilder)?
              updates]) =>
      (AcceptReassignmentOffer200ResponseBuilder()..update(updates))._build();

  _$AcceptReassignmentOffer200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  AcceptReassignmentOffer200Response rebuild(
          void Function(AcceptReassignmentOffer200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AcceptReassignmentOffer200ResponseBuilder toBuilder() =>
      AcceptReassignmentOffer200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AcceptReassignmentOffer200Response &&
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
    return (newBuiltValueToStringHelper(r'AcceptReassignmentOffer200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class AcceptReassignmentOffer200ResponseBuilder
    implements
        Builder<AcceptReassignmentOffer200Response,
            AcceptReassignmentOffer200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$AcceptReassignmentOffer200Response? _$v;

  ReassignmentOfferBuilder? _data;
  ReassignmentOfferBuilder get data =>
      _$this._data ??= ReassignmentOfferBuilder();
  set data(covariant ReassignmentOfferBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  AcceptReassignmentOffer200ResponseBuilder() {
    AcceptReassignmentOffer200Response._defaults(this);
  }

  AcceptReassignmentOffer200ResponseBuilder get _$this {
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
  void replace(covariant AcceptReassignmentOffer200Response other) {
    _$v = other as _$AcceptReassignmentOffer200Response;
  }

  @override
  void update(
      void Function(AcceptReassignmentOffer200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AcceptReassignmentOffer200Response build() => _build();

  _$AcceptReassignmentOffer200Response _build() {
    _$AcceptReassignmentOffer200Response _$result;
    try {
      _$result = _$v ??
          _$AcceptReassignmentOffer200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'AcceptReassignmentOffer200Response', 'success'),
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
            r'AcceptReassignmentOffer200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
