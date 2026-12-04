// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matching_run_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MatchingRunResultEngineEnum _$matchingRunResultEngineEnum_proximityV0 =
    const MatchingRunResultEngineEnum._('proximityV0');

MatchingRunResultEngineEnum _$matchingRunResultEngineEnumValueOf(String name) {
  switch (name) {
    case 'proximityV0':
      return _$matchingRunResultEngineEnum_proximityV0;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MatchingRunResultEngineEnum>
    _$matchingRunResultEngineEnumValues =
    BuiltSet<MatchingRunResultEngineEnum>(const <MatchingRunResultEngineEnum>[
  _$matchingRunResultEngineEnum_proximityV0,
]);

Serializer<MatchingRunResultEngineEnum>
    _$matchingRunResultEngineEnumSerializer =
    _$MatchingRunResultEngineEnumSerializer();

class _$MatchingRunResultEngineEnumSerializer
    implements PrimitiveSerializer<MatchingRunResultEngineEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'proximityV0': 'proximity_v0',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'proximity_v0': 'proximityV0',
  };

  @override
  final Iterable<Type> types = const <Type>[MatchingRunResultEngineEnum];
  @override
  final String wireName = 'MatchingRunResultEngineEnum';

  @override
  Object serialize(Serializers serializers, MatchingRunResultEngineEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MatchingRunResultEngineEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MatchingRunResultEngineEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MatchingRunResult extends MatchingRunResult {
  @override
  final Date serviceDate;
  @override
  final int tripsCreated;
  @override
  final int ridersAssigned;
  @override
  final int ridersUnassigned;
  @override
  final MatchingRunResultEngineEnum engine;

  factory _$MatchingRunResult(
          [void Function(MatchingRunResultBuilder)? updates]) =>
      (MatchingRunResultBuilder()..update(updates))._build();

  _$MatchingRunResult._(
      {required this.serviceDate,
      required this.tripsCreated,
      required this.ridersAssigned,
      required this.ridersUnassigned,
      required this.engine})
      : super._();
  @override
  MatchingRunResult rebuild(void Function(MatchingRunResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MatchingRunResultBuilder toBuilder() =>
      MatchingRunResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MatchingRunResult &&
        serviceDate == other.serviceDate &&
        tripsCreated == other.tripsCreated &&
        ridersAssigned == other.ridersAssigned &&
        ridersUnassigned == other.ridersUnassigned &&
        engine == other.engine;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, serviceDate.hashCode);
    _$hash = $jc(_$hash, tripsCreated.hashCode);
    _$hash = $jc(_$hash, ridersAssigned.hashCode);
    _$hash = $jc(_$hash, ridersUnassigned.hashCode);
    _$hash = $jc(_$hash, engine.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MatchingRunResult')
          ..add('serviceDate', serviceDate)
          ..add('tripsCreated', tripsCreated)
          ..add('ridersAssigned', ridersAssigned)
          ..add('ridersUnassigned', ridersUnassigned)
          ..add('engine', engine))
        .toString();
  }
}

class MatchingRunResultBuilder
    implements Builder<MatchingRunResult, MatchingRunResultBuilder> {
  _$MatchingRunResult? _$v;

  Date? _serviceDate;
  Date? get serviceDate => _$this._serviceDate;
  set serviceDate(Date? serviceDate) => _$this._serviceDate = serviceDate;

  int? _tripsCreated;
  int? get tripsCreated => _$this._tripsCreated;
  set tripsCreated(int? tripsCreated) => _$this._tripsCreated = tripsCreated;

  int? _ridersAssigned;
  int? get ridersAssigned => _$this._ridersAssigned;
  set ridersAssigned(int? ridersAssigned) =>
      _$this._ridersAssigned = ridersAssigned;

  int? _ridersUnassigned;
  int? get ridersUnassigned => _$this._ridersUnassigned;
  set ridersUnassigned(int? ridersUnassigned) =>
      _$this._ridersUnassigned = ridersUnassigned;

  MatchingRunResultEngineEnum? _engine;
  MatchingRunResultEngineEnum? get engine => _$this._engine;
  set engine(MatchingRunResultEngineEnum? engine) => _$this._engine = engine;

  MatchingRunResultBuilder() {
    MatchingRunResult._defaults(this);
  }

  MatchingRunResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _serviceDate = $v.serviceDate;
      _tripsCreated = $v.tripsCreated;
      _ridersAssigned = $v.ridersAssigned;
      _ridersUnassigned = $v.ridersUnassigned;
      _engine = $v.engine;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MatchingRunResult other) {
    _$v = other as _$MatchingRunResult;
  }

  @override
  void update(void Function(MatchingRunResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MatchingRunResult build() => _build();

  _$MatchingRunResult _build() {
    final _$result = _$v ??
        _$MatchingRunResult._(
          serviceDate: BuiltValueNullFieldError.checkNotNull(
              serviceDate, r'MatchingRunResult', 'serviceDate'),
          tripsCreated: BuiltValueNullFieldError.checkNotNull(
              tripsCreated, r'MatchingRunResult', 'tripsCreated'),
          ridersAssigned: BuiltValueNullFieldError.checkNotNull(
              ridersAssigned, r'MatchingRunResult', 'ridersAssigned'),
          ridersUnassigned: BuiltValueNullFieldError.checkNotNull(
              ridersUnassigned, r'MatchingRunResult', 'ridersUnassigned'),
          engine: BuiltValueNullFieldError.checkNotNull(
              engine, r'MatchingRunResult', 'engine'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
