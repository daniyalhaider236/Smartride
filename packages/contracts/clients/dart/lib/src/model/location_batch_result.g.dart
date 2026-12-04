// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_batch_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LocationBatchResult extends LocationBatchResult {
  @override
  final int accepted;
  @override
  final int duplicates;
  @override
  final int rejected;

  factory _$LocationBatchResult(
          [void Function(LocationBatchResultBuilder)? updates]) =>
      (LocationBatchResultBuilder()..update(updates))._build();

  _$LocationBatchResult._(
      {required this.accepted,
      required this.duplicates,
      required this.rejected})
      : super._();
  @override
  LocationBatchResult rebuild(
          void Function(LocationBatchResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LocationBatchResultBuilder toBuilder() =>
      LocationBatchResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LocationBatchResult &&
        accepted == other.accepted &&
        duplicates == other.duplicates &&
        rejected == other.rejected;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accepted.hashCode);
    _$hash = $jc(_$hash, duplicates.hashCode);
    _$hash = $jc(_$hash, rejected.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LocationBatchResult')
          ..add('accepted', accepted)
          ..add('duplicates', duplicates)
          ..add('rejected', rejected))
        .toString();
  }
}

class LocationBatchResultBuilder
    implements Builder<LocationBatchResult, LocationBatchResultBuilder> {
  _$LocationBatchResult? _$v;

  int? _accepted;
  int? get accepted => _$this._accepted;
  set accepted(int? accepted) => _$this._accepted = accepted;

  int? _duplicates;
  int? get duplicates => _$this._duplicates;
  set duplicates(int? duplicates) => _$this._duplicates = duplicates;

  int? _rejected;
  int? get rejected => _$this._rejected;
  set rejected(int? rejected) => _$this._rejected = rejected;

  LocationBatchResultBuilder() {
    LocationBatchResult._defaults(this);
  }

  LocationBatchResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accepted = $v.accepted;
      _duplicates = $v.duplicates;
      _rejected = $v.rejected;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LocationBatchResult other) {
    _$v = other as _$LocationBatchResult;
  }

  @override
  void update(void Function(LocationBatchResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LocationBatchResult build() => _build();

  _$LocationBatchResult _build() {
    final _$result = _$v ??
        _$LocationBatchResult._(
          accepted: BuiltValueNullFieldError.checkNotNull(
              accepted, r'LocationBatchResult', 'accepted'),
          duplicates: BuiltValueNullFieldError.checkNotNull(
              duplicates, r'LocationBatchResult', 'duplicates'),
          rejected: BuiltValueNullFieldError.checkNotNull(
              rejected, r'LocationBatchResult', 'rejected'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
