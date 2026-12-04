// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matching_run_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MatchingRunRequest extends MatchingRunRequest {
  @override
  final Date serviceDate;
  @override
  final Leg? leg;

  factory _$MatchingRunRequest(
          [void Function(MatchingRunRequestBuilder)? updates]) =>
      (MatchingRunRequestBuilder()..update(updates))._build();

  _$MatchingRunRequest._({required this.serviceDate, this.leg}) : super._();
  @override
  MatchingRunRequest rebuild(
          void Function(MatchingRunRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MatchingRunRequestBuilder toBuilder() =>
      MatchingRunRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MatchingRunRequest &&
        serviceDate == other.serviceDate &&
        leg == other.leg;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, leg.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MatchingRunRequest')
          ..add('serviceDate', serviceDate)
          ..add('leg', leg))
        .toString();
  }
}

class MatchingRunRequestBuilder
    implements Builder<MatchingRunRequest, MatchingRunRequestBuilder> {
  _$MatchingRunRequest? _$v;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  Leg? _leg;
  Leg? get leg => _$this._leg;
  set leg(Leg? leg) => _$this._leg = leg;

  MatchingRunRequestBuilder() {
    MatchingRunRequest._defaults(this);
  }

  MatchingRunRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _serviceDate = $v.serviceDate;
      _leg = $v.leg;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MatchingRunRequest other) {
    _$v = other as _$MatchingRunRequest;
  }

  @override
  void update(void Function(MatchingRunRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MatchingRunRequest build() => _build();

  _$MatchingRunRequest _build() {
    final _$result = _$v ??
        _$MatchingRunRequest._(
          serviceDate: BuiltValueNullFieldError.checkNotNull(
              serviceDate, r'MatchingRunRequest', 'serviceDate'),
          leg: leg,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
