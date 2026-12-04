//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'health.g.dart';

/// Health
///
/// Properties:
/// * [status] 
/// * [database] 
/// * [version] 
@BuiltValue()
abstract class Health implements Built<Health, HealthBuilder> {
  @BuiltValueField(wireName: r'status')
  HealthStatusEnum get status;
  // enum statusEnum {  ok,  degraded,  };

  @BuiltValueField(wireName: r'database')
  HealthDatabaseEnum get database;
  // enum databaseEnum {  ok,  unavailable,  };

  @BuiltValueField(wireName: r'version')
  String? get version;

  Health._();

  factory Health([void updates(HealthBuilder b)]) = _$Health;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HealthBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Health> get serializer => _$HealthSerializer();
}

class _$HealthSerializer implements PrimitiveSerializer<Health> {
  @override
  final Iterable<Type> types = const [Health, _$Health];

  @override
  final String wireName = r'Health';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Health object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(HealthStatusEnum),
    );
    yield r'database';
    yield serializers.serialize(
      object.database,
      specifiedType: const FullType(HealthDatabaseEnum),
    );
    if (object.version != null) {
      yield r'version';
      yield serializers.serialize(
        object.version,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Health object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HealthBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(HealthStatusEnum),
          ) as HealthStatusEnum;
          result.status = valueDes;
          break;
        case r'database':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(HealthDatabaseEnum),
          ) as HealthDatabaseEnum;
          result.database = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Health deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HealthBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class HealthStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ok')
  static const HealthStatusEnum ok = _$healthStatusEnum_ok;
  @BuiltValueEnumConst(wireName: r'degraded')
  static const HealthStatusEnum degraded = _$healthStatusEnum_degraded;

  static Serializer<HealthStatusEnum> get serializer => _$healthStatusEnumSerializer;

  const HealthStatusEnum._(String name): super(name);

  static BuiltSet<HealthStatusEnum> get values => _$healthStatusEnumValues;
  static HealthStatusEnum valueOf(String name) => _$healthStatusEnumValueOf(name);
}

class HealthDatabaseEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ok')
  static const HealthDatabaseEnum ok = _$healthDatabaseEnum_ok;
  @BuiltValueEnumConst(wireName: r'unavailable')
  static const HealthDatabaseEnum unavailable = _$healthDatabaseEnum_unavailable;

  static Serializer<HealthDatabaseEnum> get serializer => _$healthDatabaseEnumSerializer;

  const HealthDatabaseEnum._(String name): super(name);

  static BuiltSet<HealthDatabaseEnum> get values => _$healthDatabaseEnumValues;
  static HealthDatabaseEnum valueOf(String name) => _$healthDatabaseEnumValueOf(name);
}

