//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/availability_day.dart';
import 'package:smartride_api/src/model/place.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/time_window.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'availability_input.g.dart';

/// Either the same windows every day (weekdays and outbound_window, optional return_window) or a per-day schedule (Task-3.12), never both.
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
@BuiltValue(instantiable: false)
abstract class AvailabilityInput  {
  @BuiltValueField(wireName: r'origin')
  Place get origin;

  @BuiltValueField(wireName: r'destination')
  Place get destination;

  @BuiltValueField(wireName: r'weekdays')
  BuiltSet<Weekday>? get weekdays;

  @BuiltValueField(wireName: r'outbound_window')
  TimeWindow? get outboundWindow;

  @BuiltValueField(wireName: r'return_window')
  TimeWindow? get returnWindow;

  @BuiltValueField(wireName: r'schedule')
  BuiltList<AvailabilityDay>? get schedule;

  @BuiltValueField(wireName: r'seats')
  int get seats;

  @BuiltValueField(wireName: r'is_active')
  bool? get isActive;

  @BuiltValueSerializer(custom: true)
  static Serializer<AvailabilityInput> get serializer => _$AvailabilityInputSerializer();
}

class _$AvailabilityInputSerializer implements PrimitiveSerializer<AvailabilityInput> {
  @override
  final Iterable<Type> types = const [AvailabilityInput];

  @override
  final String wireName = r'AvailabilityInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AvailabilityInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'origin';
    yield serializers.serialize(
      object.origin,
      specifiedType: const FullType(Place),
    );
    yield r'destination';
    yield serializers.serialize(
      object.destination,
      specifiedType: const FullType(Place),
    );
    if (object.weekdays != null) {
      yield r'weekdays';
      yield serializers.serialize(
        object.weekdays,
        specifiedType: const FullType(BuiltSet, [FullType(Weekday)]),
      );
    }
    if (object.outboundWindow != null) {
      yield r'outbound_window';
      yield serializers.serialize(
        object.outboundWindow,
        specifiedType: const FullType(TimeWindow),
      );
    }
    if (object.returnWindow != null) {
      yield r'return_window';
      yield serializers.serialize(
        object.returnWindow,
        specifiedType: const FullType.nullable(TimeWindow),
      );
    }
    if (object.schedule != null) {
      yield r'schedule';
      yield serializers.serialize(
        object.schedule,
        specifiedType: const FullType(BuiltList, [FullType(AvailabilityDay)]),
      );
    }
    yield r'seats';
    yield serializers.serialize(
      object.seats,
      specifiedType: const FullType(int),
    );
    if (object.isActive != null) {
      yield r'is_active';
      yield serializers.serialize(
        object.isActive,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AvailabilityInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  @override
  AvailabilityInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.deserialize(serialized, specifiedType: FullType($AvailabilityInput)) as $AvailabilityInput;
  }
}


/// a concrete implementation of [AvailabilityInput], since [AvailabilityInput] is not instantiable
@BuiltValue(instantiable: true)
abstract class $AvailabilityInput implements AvailabilityInput, Built<$AvailabilityInput, $AvailabilityInputBuilder> {
  $AvailabilityInput._();

  factory $AvailabilityInput([void Function($AvailabilityInputBuilder)? updates]) = _$$AvailabilityInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults($AvailabilityInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<$AvailabilityInput> get serializer => _$$AvailabilityInputSerializer();
}

class _$$AvailabilityInputSerializer implements PrimitiveSerializer<$AvailabilityInput> {
  @override
  final Iterable<Type> types = const [$AvailabilityInput, _$$AvailabilityInput];

  @override
  final String wireName = r'$AvailabilityInput';

  @override
  Object serialize(
    Serializers serializers,
    $AvailabilityInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.serialize(object, specifiedType: FullType(AvailabilityInput))!;
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AvailabilityInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'origin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.origin.replace(valueDes);
          break;
        case r'destination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.destination.replace(valueDes);
          break;
        case r'weekdays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltSet, [FullType(Weekday)]),
          ) as BuiltSet<Weekday>?;
          if (valueDes == null) continue;
          result.weekdays.replace(valueDes);
          break;
        case r'outbound_window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TimeWindow),
          ) as TimeWindow?;
          if (valueDes == null) continue;
          result.outboundWindow.replace(valueDes);
          break;
        case r'return_window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TimeWindow),
          ) as TimeWindow?;
          if (valueDes == null) continue;
          result.returnWindow.replace(valueDes);
          break;
        case r'schedule':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AvailabilityDay)]),
          ) as BuiltList<AvailabilityDay>?;
          if (valueDes == null) continue;
          result.schedule.replace(valueDes);
          break;
        case r'seats':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.seats = valueDes;
          break;
        case r'is_active':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isActive = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  $AvailabilityInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = $AvailabilityInputBuilder();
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

