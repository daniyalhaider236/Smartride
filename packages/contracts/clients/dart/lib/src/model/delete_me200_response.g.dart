// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_me200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DeleteMe200Response extends DeleteMe200Response {
  @override
  final AccountDeleted? data;
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$DeleteMe200Response(
          [void Function(DeleteMe200ResponseBuilder)? updates]) =>
      (DeleteMe200ResponseBuilder()..update(updates))._build();

  _$DeleteMe200Response._(
      {this.data, required this.success, required this.meta})
      : super._();
  @override
  DeleteMe200Response rebuild(
          void Function(DeleteMe200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeleteMe200ResponseBuilder toBuilder() =>
      DeleteMe200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeleteMe200Response &&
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
    return (newBuiltValueToStringHelper(r'DeleteMe200Response')
          ..add('data', data)
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class DeleteMe200ResponseBuilder
    implements
        Builder<DeleteMe200Response, DeleteMe200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$DeleteMe200Response? _$v;

  AccountDeletedBuilder? _data;
  AccountDeletedBuilder get data => _$this._data ??= AccountDeletedBuilder();
  set data(covariant AccountDeletedBuilder? data) => _$this._data = data;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  DeleteMe200ResponseBuilder() {
    DeleteMe200Response._defaults(this);
  }

  DeleteMe200ResponseBuilder get _$this {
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
  void replace(covariant DeleteMe200Response other) {
    _$v = other as _$DeleteMe200Response;
  }

  @override
  void update(void Function(DeleteMe200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeleteMe200Response build() => _build();

  _$DeleteMe200Response _build() {
    _$DeleteMe200Response _$result;
    try {
      _$result = _$v ??
          _$DeleteMe200Response._(
            data: _data?.build(),
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'DeleteMe200Response', 'success'),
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
            r'DeleteMe200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
