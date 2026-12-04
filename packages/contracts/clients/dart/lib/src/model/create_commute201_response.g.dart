// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_commute201_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateCommute201Response extends CreateCommute201Response {
  @override
  final Commute? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$CreateCommute201Response(
          [void Function(CreateCommute201ResponseBuilder)? updates]) =>
      (CreateCommute201ResponseBuilder()..update(updates))._build();

  _$CreateCommute201Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  CreateCommute201Response rebuild(
          void Function(CreateCommute201ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateCommute201ResponseBuilder toBuilder() =>
      CreateCommute201ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateCommute201Response &&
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
    return (newBuiltValueToStringHelper(r'CreateCommute201Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class CreateCommute201ResponseBuilder
    implements
        Builder<CreateCommute201Response, CreateCommute201ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$CreateCommute201Response? _$v;

  CommuteBuilder? _data;
  CommuteBuilder get data => _$this._data ??= CommuteBuilder();
  set data(covariant CommuteBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  CreateCommute201ResponseBuilder() {
    CreateCommute201Response._defaults(this);
  }

  CreateCommute201ResponseBuilder get _$this {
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
  void replace(covariant CreateCommute201Response other) {
    _$v = other as _$CreateCommute201Response;
  }

  @override
  void update(void Function(CreateCommute201ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateCommute201Response build() => _build();

  _$CreateCommute201Response _build() {
    _$CreateCommute201Response _$result;
    try {
      _$result = _$v ??
          _$CreateCommute201Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'CreateCommute201Response', 'success'),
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
            r'CreateCommute201Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
