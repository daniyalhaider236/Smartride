//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/availability_day.dart';
import 'package:smartride_api/src/model/place.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/time_window.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:smartride_api/src/model/availability_input.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'availability.g.dart';

/// Availability
///
/// Properties:
/// * [origin] 
/// * [destination] 
/// * [weekdays] 
/// * [outboundWindow] 
/// * [returnWindow] 
/// * [schedule] 
/// * [seats] 
/// * [isActive] 
/// * [id] 
/// * [updatedAt] 
@BuiltValue()
abstract class Availability implements AvailabilityInput, Built<Availability, AvailabilityBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  Availability._();

  factory Availability([void updates(AvailabilityBuilder b)]) = _$Availability;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AvailabilityBuilder b) => b
      ..isActive = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<Availability> get serializer => _$AvailabilitySerializer();
}

class _$AvailabilitySerializer implements PrimitiveSerializer<Availability> {
  @override
  final Iterable<Type> types = const [Availability, _$Availability];

  @override
  final String wireName = r'Availability';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Availability object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.schedule != null) {
      yield r'schedule';
      yield serializers.serialize(
        object.schedule,
        specifiedType: const FullType(BuiltList, [FullType(AvailabilityDay)]),
      );
    }
    if (object.weekdays != null) {
      yield r'weekdays';
      yield serializers.serialize(
        object.weekdays,
        specifiedType: const FullType(BuiltSet, [FullType(Weekday)]),
      );
    }
    yield r'origin';
    yield serializers.serialize(
      object.origin,
      specifiedType: const FullType(Place),
    );
    if (object.outboundWindow != null) {
      yield r'outbound_window';
      yield serializers.serialize(
        object.outboundWindow,
        specifiedType: const FullType(TimeWindow),
      );
    }
    yield r'destination';
    yield serializers.serialize(
      object.destination,
      specifiedType: const FullType(Place),
    );
    if (object.returnWindow != null) {
      yield r'return_window';
      yield serializers.serialize(
        object.returnWindow,
        specifiedType: const FullType.nullable(TimeWindow),
      );
    }
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    if (object.isActive != null) {
      yield r'is_active';
      yield serializers.serialize(
        object.isActive,
        specifiedType: const FullType(bool),
      );
    }
    yield r'seats';
    yield serializers.serialize(
      object.seats,
      specifiedType: const FullType(int),
    );
    yield r'updated_at';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Availability object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AvailabilityBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'schedule':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AvailabilityDay)]),
          ) as BuiltList<AvailabilityDay>?;
          if (valueDes == null) continue;
          result.schedule.replace(valueDes);
          break;
        case r'weekdays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltSet, [FullType(Weekday)]),
          ) as BuiltSet<Weekday>?;
          if (valueDes == null) continue;
          result.weekdays.replace(valueDes);
          break;
        case r'origin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.origin.replace(valueDes);
          break;
        case r'outbound_window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TimeWindow),
          ) as TimeWindow?;
          if (valueDes == null) continue;
          result.outboundWindow.replace(valueDes);
          break;
        case r'destination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.destination.replace(valueDes);
          break;
        case r'return_window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TimeWindow),
          ) as TimeWindow?;
          if (valueDes == null) continue;
          result.returnWindow.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'is_active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isActive = valueDes;
          break;
        case r'seats':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.seats = valueDes;
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Availability deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AvailabilityBuilder();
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


