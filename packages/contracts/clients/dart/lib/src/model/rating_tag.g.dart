// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_tag.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingTag extends RatingTag {
  @override
  final String key;
  @override
  final String label;

  factory _$RatingTag([void Function(RatingTagBuilder)? updates]) =>
      (RatingTagBuilder()..update(updates))._build();

  _$RatingTag._({required this.key, required this.label}) : super._();
  @override
  RatingTag rebuild(void Function(RatingTagBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingTagBuilder toBuilder() => RatingTagBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingTag && key == other.key && label == other.label;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, key.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingTag')
          ..add('key', key)
          ..add('label', label))
        .toString();
  }
}

class RatingTagBuilder implements Builder<RatingTag, RatingTagBuilder> {
  _$RatingTag? _$v;

  String? _key;
  String? get key => _$this._key;
  set key(String? key) => _$this._key = key;

  String? _label;
  String? get label => _$this._label;
  set label(String? label) => _$this._label = label;

  RatingTagBuilder() {
    RatingTag._defaults(this);
  }

  RatingTagBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _key = $v.key;
      _label = $v.label;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingTag other) {
    _$v = other as _$RatingTag;
  }

  @override
  void update(void Function(RatingTagBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingTag build() => _build();

  _$RatingTag _build() {
    final _$result = _$v ??
        _$RatingTag._(
          key: BuiltValueNullFieldError.checkNotNull(key, r'RatingTag', 'key'),
          label: BuiltValueNullFieldError.checkNotNull(
              label, r'RatingTag', 'label'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
