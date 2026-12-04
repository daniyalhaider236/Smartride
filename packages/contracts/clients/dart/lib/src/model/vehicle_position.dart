//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'vehicle_position.g.dart';

/// VehiclePosition
///
/// Properties:
/// * [tripId] 
/// * [lat] 
/// * [lng] 
/// * [headingDeg] 
/// * [speedMps] 
/// * [eventTime] 
/// * [receivedAt] 
@BuiltValue()
abstract class VehiclePosition implements Built<VehiclePosition, VehiclePositionBuilder> {
  @BuiltValueField(wireName: r'trip_id')
  String get tripId;

  @BuiltValueField(wireName: r'lat')
  double get lat;

  @BuiltValueField(wireName: r'lng')
  double get lng;

  @BuiltValueField(wireName: r'heading_deg')
  num? get headingDeg;

  @BuiltValueField(wireName: r'speed_mps')
  num? get speedMps;

  @BuiltValueField(wireName: r'event_time')
  DateTime get eventTime;

  @BuiltValueField(wireName: r'received_at')
  DateTime get receivedAt;

  VehiclePosition._();

  factory VehiclePosition([void updates(VehiclePositionBuilder b)]) = _$VehiclePosition;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VehiclePositionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VehiclePosition> get serializer => _$VehiclePositionSerializer();
}

class _$VehiclePositionSerializer implements PrimitiveSerializer<VehiclePosition> {
  @override
  final Iterable<Type> types = const [VehiclePosition, _$VehiclePosition];

  @override
  final String wireName = r'VehiclePosition';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VehiclePosition object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'trip_id';
    yield serializers.serialize(
      object.tripId,
      specifiedType: const FullType(String),
    );
    yield r'lat';
    yield serializers.serialize(
      object.lat,
      specifiedType: const FullType(double),
    );
    yield r'lng';
    yield serializers.serialize(
      object.lng,
      specifiedType: const FullType(double),
    );
    if (object.headingDeg != null) {
      yield r'heading_deg';
      yield serializers.serialize(
        object.headingDeg,
        specifiedType: const FullType(num),
      );
    }
    if (object.speedMps != null) {
      yield r'speed_mps';
      yield serializers.serialize(
        object.speedMps,
        specifiedType: const FullType(num),
      );
    }
    yield r'event_time';
    yield serializers.serialize(
      object.eventTime,
      specifiedType: const FullType(DateTime),
    );
    yield r'received_at';
    yield serializers.serialize(
      object.receivedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    VehiclePosition object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VehiclePositionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'trip_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.tripId = valueDes;
          break;
        case r'lat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.lat = valueDes;
          break;
        case r'lng':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.lng = valueDes;
          break;
        case r'heading_deg':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.headingDeg = valueDes;
          break;
        case r'speed_mps':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(num),
          ) as num?;
          if (valueDes == null) continue;
          result.speedMps = valueDes;
          break;
        case r'event_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.eventTime = valueDes;
          break;
        case r'received_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.receivedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VehiclePosition deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VehiclePositionBuilder();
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


