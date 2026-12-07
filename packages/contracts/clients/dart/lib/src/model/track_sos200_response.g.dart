// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_sos200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrackSos200Response extends TrackSos200Response {
  @override
  final SosTracking? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$TrackSos200Response(
          [void Function(TrackSos200ResponseBuilder)? updates]) =>
      (TrackSos200ResponseBuilder()..update(updates))._build();

  _$TrackSos200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  TrackSos200Response rebuild(
          void Function(TrackSos200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrackSos200ResponseBuilder toBuilder() =>
      TrackSos200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrackSos200Response &&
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
    return (newBuiltValueToStringHelper(r'TrackSos200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class TrackSos200ResponseBuilder
    implements
        Builder<TrackSos200Response, TrackSos200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$TrackSos200Response? _$v;

  SosTrackingBuilder? _data;
  SosTrackingBuilder get data => _$this._data ??= SosTrackingBuilder();
  set data(covariant SosTrackingBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  TrackSos200ResponseBuilder() {
    TrackSos200Response._defaults(this);
  }

  TrackSos200ResponseBuilder get _$this {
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
  void replace(covariant TrackSos200Response other) {
    _$v = other as _$TrackSos200Response;
  }

  @override
  void update(void Function(TrackSos200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrackSos200Response build() => _build();

  _$TrackSos200Response _build() {
    _$TrackSos200Response _$result;
    try {
      _$result = _$v ??
          _$TrackSos200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'TrackSos200Response', 'success'),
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
            r'TrackSos200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
