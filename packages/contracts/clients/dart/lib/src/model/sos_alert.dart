//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/geo_point.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sos_alert.g.dart';

/// SosAlert
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [status] 
/// * [tripId] 
/// * [location] 
/// * [eventTime] 
/// * [createdAt] 
/// * [notified] - True when at least one emergency contact was queued
/// * [escalated] - Not reported safe within 30 s (FR12-03)
/// * [trackingUrl] - Public live-tracking link for this alert (24 h)
@BuiltValue()
abstract class SosAlert implements Built<SosAlert, SosAlertBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  SosAlertTypeEnum get type;
  // enum typeEnum {  SOS,  };

  @BuiltValueField(wireName: r'status')
  SosAlertStatusEnum get status;
  // enum statusEnum {  NEW,  ACKNOWLEDGED,  INVESTIGATING,  RESOLVED,  };

  @BuiltValueField(wireName: r'trip_id')
  String? get tripId;

  @BuiltValueField(wireName: r'location')
  GeoPoint? get location;

  @BuiltValueField(wireName: r'event_time')
  DateTime? get eventTime;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  /// True when at least one emergency contact was queued
  @BuiltValueField(wireName: r'notified')
  bool get notified;

  /// Not reported safe within 30 s (FR12-03)
  @BuiltValueField(wireName: r'escalated')
  bool? get escalated;

  /// Public live-tracking link for this alert (24 h)
  @BuiltValueField(wireName: r'tracking_url')
  String? get trackingUrl;

  SosAlert._();

  factory SosAlert([void updates(SosAlertBuilder b)]) = _$SosAlert;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SosAlertBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SosAlert> get serializer => _$SosAlertSerializer();
}

class _$SosAlertSerializer implements PrimitiveSerializer<SosAlert> {
  @override
  final Iterable<Type> types = const [SosAlert, _$SosAlert];

  @override
  final String wireName = r'SosAlert';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SosAlert object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(SosAlertTypeEnum),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(SosAlertStatusEnum),
    );
    if (object.tripId != null) {
      yield r'trip_id';
      yield serializers.serialize(
        object.tripId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.location != null) {
      yield r'location';
      yield serializers.serialize(
        object.location,
        specifiedType: const FullType(GeoPoint),
      );
    }
    if (object.eventTime != null) {
      yield r'event_time';
      yield serializers.serialize(
        object.eventTime,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'notified';
    yield serializers.serialize(
      object.notified,
      specifiedType: const FullType(bool),
    );
    if (object.escalated != null) {
      yield r'escalated';
      yield serializers.serialize(
        object.escalated,
        specifiedType: const FullType(bool),
      );
    }
    if (object.trackingUrl != null) {
      yield r'tracking_url';
      yield serializers.serialize(
        object.trackingUrl,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SosAlert object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SosAlertBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SosAlertTypeEnum),
          ) as SosAlertTypeEnum;
          result.type = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SosAlertStatusEnum),
          ) as SosAlertStatusEnum;
          result.status = valueDes;
          break;
        case r'trip_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.tripId = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(GeoPoint),
          ) as GeoPoint?;
          if (valueDes == null) continue;
          result.location.replace(valueDes);
          break;
        case r'event_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.eventTime = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'notified':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.notified = valueDes;
          break;
        case r'escalated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.escalated = valueDes;
          break;
        case r'tracking_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.trackingUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SosAlert deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SosAlertBuilder();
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


class SosAlertTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SOS')
  static const SosAlertTypeEnum SOS = _$sosAlertTypeEnum_SOS;

  static Serializer<SosAlertTypeEnum> get serializer => _$sosAlertTypeEnumSerializer;

  const SosAlertTypeEnum._(String name): super(name);

  static BuiltSet<SosAlertTypeEnum> get values => _$sosAlertTypeEnumValues;
  static SosAlertTypeEnum valueOf(String name) => _$sosAlertTypeEnumValueOf(name);
}

class SosAlertStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEW')
  static const SosAlertStatusEnum NEW = _$sosAlertStatusEnum_NEW;
  @BuiltValueEnumConst(wireName: r'ACKNOWLEDGED')
  static const SosAlertStatusEnum ACKNOWLEDGED = _$sosAlertStatusEnum_ACKNOWLEDGED;
  @BuiltValueEnumConst(wireName: r'INVESTIGATING')
  static const SosAlertStatusEnum INVESTIGATING = _$sosAlertStatusEnum_INVESTIGATING;
  @BuiltValueEnumConst(wireName: r'RESOLVED')
  static const SosAlertStatusEnum RESOLVED = _$sosAlertStatusEnum_RESOLVED;

  static Serializer<SosAlertStatusEnum> get serializer => _$sosAlertStatusEnumSerializer;

  const SosAlertStatusEnum._(String name): super(name);

  static BuiltSet<SosAlertStatusEnum> get values => _$sosAlertStatusEnumValues;
  static SosAlertStatusEnum valueOf(String name) => _$sosAlertStatusEnumValueOf(name);
}

