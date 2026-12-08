// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_input.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RatingInput extends RatingInput {
  @override
  final String rideId;
  @override
  final int stars;
  @override
  final BuiltList<String>? tags;

  factory _$RatingInput([void Function(RatingInputBuilder)? updates]) =>
      (RatingInputBuilder()..update(updates))._build();

  _$RatingInput._({required this.rideId, required this.stars, this.tags})
      : super._();
  @override
  RatingInput rebuild(void Function(RatingInputBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingInputBuilder toBuilder() => RatingInputBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RatingInput &&
        rideId == other.rideId &&
        stars == other.stars &&
        tags == other.tags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rideId.hashCode);
    _$hash = $jc(_$hash, stars.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RatingInput')
          ..add('rideId', rideId)
          ..add('stars', stars)
          ..add('tags', tags))
        .toString();
  }
}

class RatingInputBuilder implements Builder<RatingInput, RatingInputBuilder> {
  _$RatingInput? _$v;

  String? _rideId;
  String? get rideId => _$this._rideId;
  set rideId(String? rideId) => _$this._rideId = rideId;

  int? _stars;
  int? get stars => _$this._stars;
  set stars(int? stars) => _$this._stars = stars;

  ListBuilder<String>? _tags;
  ListBuilder<String> get tags => _$this._tags ??= ListBuilder<String>();
  set tags(ListBuilder<String>? tags) => _$this._tags = tags;

  RatingInputBuilder() {
    RatingInput._defaults(this);
  }

  RatingInputBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rideId = $v.rideId;
      _stars = $v.stars;
      _tags = $v.tags?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RatingInput other) {
    _$v = other as _$RatingInput;
  }

  @override
  void update(void Function(RatingInputBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RatingInput build() => _build();

  _$RatingInput _build() {
    _$RatingInput _$result;
    try {
      _$result = _$v ??
          _$RatingInput._(
            rideId: BuiltValueNullFieldError.checkNotNull(
                rideId, r'RatingInput', 'rideId'),
            stars: BuiltValueNullFieldError.checkNotNull(
                stars, r'RatingInput', 'stars'),
            tags: _tags?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tags';
        _tags?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RatingInput', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
