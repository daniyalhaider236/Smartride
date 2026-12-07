//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/geo_point.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/sos_tracking_vehicle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sos_tracking.g.dart';

/// SosTracking
///
/// Properties:
/// * [name] 
/// * [status] 
/// * [safe] 
/// * [escalated] 
/// * [raisedAt] 
/// * [sosLocation] 
/// * [vehicle] 
@BuiltValue()
abstract class SosTracking implements Built<SosTracking, SosTrackingBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'status')
  SosTrackingStatusEnum get status;
  // enum statusEnum {  NEW,  ACKNOWLEDGED,  INVESTIGATING,  RESOLVED,  };

  @BuiltValueField(wireName: r'safe')
  bool get safe;

  @BuiltValueField(wireName: r'escalated')
  bool get escalated;

  @BuiltValueField(wireName: r'raised_at')
  DateTime get raisedAt;

  @BuiltValueField(wireName: r'sos_location')
  GeoPoint? get sosLocation;

  @BuiltValueField(wireName: r'vehicle')
  SosTrackingVehicle? get vehicle;

  SosTracking._();

  factory SosTracking([void updates(SosTrackingBuilder b)]) = _$SosTracking;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SosTrackingBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SosTracking> get serializer => _$SosTrackingSerializer();
}

class _$SosTrackingSerializer implements PrimitiveSerializer<SosTracking> {
  @override
  final Iterable<Type> types = const [SosTracking, _$SosTracking];

  @override
  final String wireName = r'SosTracking';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SosTracking object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SosTrackingStatusEnum),
    );
    yield r'safe';
    yield serializers.serialize(
      object.safe,
      specifiedType: const FullType(bool),
    );
    yield r'escalated';
    yield serializers.serialize(
      object.escalated,
      specifiedType: const FullType(bool),
    );
    yield r'raised_at';
    yield serializers.serialize(
      object.raisedAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.sosLocation != null) {
      yield r'sos_location';
      yield serializers.serialize(
        object.sosLocation,
        specifiedType: const FullType(GeoPoint),
      );
    }
    if (object.vehicle != null) {
      yield r'vehicle';
      yield serializers.serialize(
        object.vehicle,
        specifiedType: const FullType.nullable(SosTrackingVehicle),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SosTracking object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SosTrackingBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SosTrackingStatusEnum),
          ) as SosTrackingStatusEnum;
          result.status = valueDes;
          break;
        case r'safe':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.safe = valueDes;
          break;
        case r'escalated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.escalated = valueDes;
          break;
        case r'raised_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.raisedAt = valueDes;
          break;
        case r'sos_location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(GeoPoint),
          ) as GeoPoint?;
          if (valueDes == null) continue;
          result.sosLocation.replace(valueDes);
          break;
        case r'vehicle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SosTrackingVehicle),
          ) as SosTrackingVehicle?;
          if (valueDes == null) continue;
          result.vehicle.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SosTracking deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SosTrackingBuilder();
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


class SosTrackingStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const SosTrackingStatusEnum NEW = _$sosTrackingStatusEnum_NEW;
  @BuiltValueEnumConst(wireName: r'ACKNOWLEDGED')
  static const SosTrackingStatusEnum ACKNOWLEDGED = _$sosTrackingStatusEnum_ACKNOWLEDGED;
  @BuiltValueEnumConst(wireName: r'INVESTIGATING')
  static const SosTrackingStatusEnum INVESTIGATING = _$sosTrackingStatusEnum_INVESTIGATING;
  @BuiltValueEnumConst(wireName: r'RESOLVED')
  static const SosTrackingStatusEnum RESOLVED = _$sosTrackingStatusEnum_RESOLVED;

  static Serializer<SosTrackingStatusEnum> get serializer => _$sosTrackingStatusEnumSerializer;

  const SosTrackingStatusEnum._(String name): super(name);

  static BuiltSet<SosTrackingStatusEnum> get values => _$sosTrackingStatusEnumValues;
  static SosTrackingStatusEnum valueOf(String name) => _$sosTrackingStatusEnumValueOf(name);
}

