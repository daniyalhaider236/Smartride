// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_matching_now200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RunMatchingNow200Response extends RunMatchingNow200Response {
  @override
  final MatchingRunResult? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$RunMatchingNow200Response(
          [void Function(RunMatchingNow200ResponseBuilder)? updates]) =>
      (RunMatchingNow200ResponseBuilder()..update(updates))._build();

  _$RunMatchingNow200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  RunMatchingNow200Response rebuild(
          void Function(RunMatchingNow200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RunMatchingNow200ResponseBuilder toBuilder() =>
      RunMatchingNow200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RunMatchingNow200Response &&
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
    return (newBuiltValueToStringHelper(r'RunMatchingNow200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class RunMatchingNow200ResponseBuilder
    implements
        Builder<RunMatchingNow200Response, RunMatchingNow200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$RunMatchingNow200Response? _$v;

  MatchingRunResultBuilder? _data;
  MatchingRunResultBuilder get data =>
      _$this._data ??= MatchingRunResultBuilder();
  set data(covariant MatchingRunResultBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  RunMatchingNow200ResponseBuilder() {
    RunMatchingNow200Response._defaults(this);
  }

  RunMatchingNow200ResponseBuilder get _$this {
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
  void replace(covariant RunMatchingNow200Response other) {
    _$v = other as _$RunMatchingNow200Response;
  }

  @override
  void update(void Function(RunMatchingNow200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RunMatchingNow200Response build() => _build();

  _$RunMatchingNow200Response _build() {
    _$RunMatchingNow200Response _$result;
    try {
      _$result = _$v ??
          _$RunMatchingNow200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'RunMatchingNow200Response', 'success'),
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
            r'RunMatchingNow200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
