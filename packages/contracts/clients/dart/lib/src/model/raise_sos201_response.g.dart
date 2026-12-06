// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'raise_sos201_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RaiseSos201Response extends RaiseSos201Response {
  @override
  final SosAlert? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$RaiseSos201Response(
          [void Function(RaiseSos201ResponseBuilder)? updates]) =>
      (RaiseSos201ResponseBuilder()..update(updates))._build();

  _$RaiseSos201Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  RaiseSos201Response rebuild(
          void Function(RaiseSos201ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RaiseSos201ResponseBuilder toBuilder() =>
      RaiseSos201ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RaiseSos201Response &&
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
    return (newBuiltValueToStringHelper(r'RaiseSos201Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class RaiseSos201ResponseBuilder
    implements
        Builder<RaiseSos201Response, RaiseSos201ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$RaiseSos201Response? _$v;

  SosAlertBuilder? _data;
  SosAlertBuilder get data => _$this._data ??= SosAlertBuilder();
  set data(covariant SosAlertBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  RaiseSos201ResponseBuilder() {
    RaiseSos201Response._defaults(this);
  }

  RaiseSos201ResponseBuilder get _$this {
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
  void replace(covariant RaiseSos201Response other) {
    _$v = other as _$RaiseSos201Response;
  }

  @override
  void update(void Function(RaiseSos201ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RaiseSos201Response build() => _build();

  _$RaiseSos201Response _build() {
    _$RaiseSos201Response _$result;
    try {
      _$result = _$v ??
          _$RaiseSos201Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'RaiseSos201Response', 'success'),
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
            r'RaiseSos201Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
