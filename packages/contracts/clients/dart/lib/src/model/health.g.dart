// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const HealthStatusEnum _$healthStatusEnum_ok = const HealthStatusEnum._('ok');
const HealthStatusEnum _$healthStatusEnum_degraded =
    const HealthStatusEnum._('degraded');

HealthStatusEnum _$healthStatusEnumValueOf(String name) {
  switch (name) {
    case 'ok':
      return _$healthStatusEnum_ok;
    case 'degraded':
      return _$healthStatusEnum_degraded;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<HealthStatusEnum> _$healthStatusEnumValues =
    BuiltSet<HealthStatusEnum>(const <HealthStatusEnum>[
  _$healthStatusEnum_ok,
  _$healthStatusEnum_degraded,
]);

const HealthDatabaseEnum _$healthDatabaseEnum_ok =
    const HealthDatabaseEnum._('ok');
const HealthDatabaseEnum _$healthDatabaseEnum_unavailable =
    const HealthDatabaseEnum._('unavailable');

HealthDatabaseEnum _$healthDatabaseEnumValueOf(String name) {
  switch (name) {
    case 'ok':
      return _$healthDatabaseEnum_ok;
    case 'unavailable':
      return _$healthDatabaseEnum_unavailable;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<HealthDatabaseEnum> _$healthDatabaseEnumValues =
    BuiltSet<HealthDatabaseEnum>(const <HealthDatabaseEnum>[
  _$healthDatabaseEnum_ok,
  _$healthDatabaseEnum_unavailable,
]);

Serializer<HealthStatusEnum> _$healthStatusEnumSerializer =
    _$HealthStatusEnumSerializer();
Serializer<HealthDatabaseEnum> _$healthDatabaseEnumSerializer =
    _$HealthDatabaseEnumSerializer();

class _$HealthStatusEnumSerializer
    implements PrimitiveSerializer<HealthStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ok': 'ok',
    'degraded': 'degraded',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ok': 'ok',
    'degraded': 'degraded',
  };

  @override
  final Iterable<Type> types = const <Type>[HealthStatusEnum];
  @override
  final String wireName = 'HealthStatusEnum';

  @override
  Object serialize(Serializers serializers, HealthStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  HealthStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      HealthStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$HealthDatabaseEnumSerializer
    implements PrimitiveSerializer<HealthDatabaseEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ok': 'ok',
    'unavailable': 'unavailable',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ok': 'ok',
    'unavailable': 'unavailable',
  };

  @override
  final Iterable<Type> types = const <Type>[HealthDatabaseEnum];
  @override
  final String wireName = 'HealthDatabaseEnum';

  @override
  Object serialize(Serializers serializers, HealthDatabaseEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  HealthDatabaseEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      HealthDatabaseEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Health extends Health {
  @override
  final HealthStatusEnum status;
  @override
  final HealthDatabaseEnum database;
  @override
  final String? version;

  factory _$Health([void Function(HealthBuilder)? updates]) =>
      (HealthBuilder()..update(updates))._build();

  _$Health._({required this.status, required this.database, this.version})
      : super._();
  @override
  Health rebuild(void Function(HealthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HealthBuilder toBuilder() => HealthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Health &&
        status == other.status &&
        database == other.database &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, database.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Health')
          ..add('status', status)
          ..add('database', database)
          ..add('version', version))
        .toString();
  }
}

class HealthBuilder implements Builder<Health, HealthBuilder> {
  _$Health? _$v;

  HealthStatusEnum? _status;
  HealthStatusEnum? get status => _$this._status;
  set status(HealthStatusEnum? status) => _$this._status = status;

  HealthDatabaseEnum? _database;
  HealthDatabaseEnum? get database => _$this._database;
  set database(HealthDatabaseEnum? database) => _$this._database = database;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  HealthBuilder() {
    Health._defaults(this);
  }

  HealthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _database = $v.database;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Health other) {
    _$v = other as _$Health;
  }

  @override
  void update(void Function(HealthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Health build() => _build();

  _$Health _build() {
    final _$result = _$v ??
        _$Health._(
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'Health', 'status'),
          database: BuiltValueNullFieldError.checkNotNull(
              database, r'Health', 'database'),
          version: version,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
