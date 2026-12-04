// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'success_envelope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

abstract class SuccessEnvelopeBuilder {
  void replace(SuccessEnvelope other);
  void update(void Function(SuccessEnvelopeBuilder) updates);
  bool? get success;
  set success(bool? success);

  MetaBuilder get meta;
  set meta(MetaBuilder? meta);
}

class _$$SuccessEnvelope extends $SuccessEnvelope {
  @override
  final bool success;
  @override
  final Meta meta;

  factory _$$SuccessEnvelope(
          [void Function($SuccessEnvelopeBuilder)? updates]) =>
      ($SuccessEnvelopeBuilder()..update(updates))._build();

  _$$SuccessEnvelope._({required this.success, required this.meta}) : super._();
  @override
  $SuccessEnvelope rebuild(void Function($SuccessEnvelopeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $SuccessEnvelopeBuilder toBuilder() =>
      $SuccessEnvelopeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $SuccessEnvelope &&
        success == other.success &&
        meta == other.meta;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, success.hashCode);
    _$hash = $jc(_$hash, meta.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$SuccessEnvelope')
          ..add('success', success)
          ..add('meta', meta))
        .toString();
  }
}

class $SuccessEnvelopeBuilder
    implements
        Builder<$SuccessEnvelope, $SuccessEnvelopeBuilder>,
        SuccessEnvelopeBuilder {
  _$$SuccessEnvelope? _$v;

  bool? _success;
  bool? get success => _$this._success;
  set success(covariant bool? success) => _$this._success = success;

  MetaBuilder? _meta;
  MetaBuilder get meta => _$this._meta ??= MetaBuilder();
  set meta(covariant MetaBuilder? meta) => _$this._meta = meta;

  $SuccessEnvelopeBuilder() {
    $SuccessEnvelope._defaults(this);
  }

  $SuccessEnvelopeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _success = $v.success;
      _meta = $v.meta.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $SuccessEnvelope other) {
    _$v = other as _$$SuccessEnvelope;
  }

  @override
  void update(void Function($SuccessEnvelopeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $SuccessEnvelope build() => _build();

  _$$SuccessEnvelope _build() {
    _$$SuccessEnvelope _$result;
    try {
      _$result = _$v ??
          _$$SuccessEnvelope._(
            success: BuiltValueNullFieldError.checkNotNull(
                success, r'$SuccessEnvelope', 'success'),
            meta: meta.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'meta';
        meta.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'$SuccessEnvelope', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
