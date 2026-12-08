//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/time_window.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'availability_day.g.dart';

/// One driving day with its own windows (Task-3.12). Days not in a schedule are off.
///
/// Properties:
/// * [day] 
/// * [outboundWindow] 
/// * [returnWindow] 
@BuiltValue()
abstract class AvailabilityDay implements Built<AvailabilityDay, AvailabilityDayBuilder> {
  @BuiltValueField(wireName: r'day')
  Weekday get day;
  // enum dayEnum {  mon,  tue,  wed,  thu,  fri,  sat,  sun,  };

  @BuiltValueField(wireName: r'outbound_window')
  TimeWindow get outboundWindow;

  @BuiltValueField(wireName: r'return_window')
  TimeWindow? get returnWindow;

  AvailabilityDay._();

  factory AvailabilityDay([void updates(AvailabilityDayBuilder b)]) = _$AvailabilityDay;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AvailabilityDayBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AvailabilityDay> get serializer => _$AvailabilityDaySerializer();
}

class _$AvailabilityDaySerializer implements PrimitiveSerializer<AvailabilityDay> {
  @override
  final Iterable<Type> types = const [AvailabilityDay, _$AvailabilityDay];

  @override
  final String wireName = r'AvailabilityDay';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AvailabilityDay object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'day';
    yield serializers.serialize(
      object.day,
      specifiedType: const FullType(Weekday),
    );
    yield r'outbound_window';
    yield serializers.serialize(
      object.outboundWindow,
      specifiedType: const FullType(TimeWindow),
    );
    if (object.returnWindow != null) {
      yield r'return_window';
      yield serializers.serialize(
        object.returnWindow,
        specifiedType: const FullType.nullable(TimeWindow),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AvailabilityDay object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AvailabilityDayBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'day':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Weekday),
          ) as Weekday;
          result.day = valueDes;
          break;
        case r'outbound_window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TimeWindow),
          ) as TimeWindow;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AvailabilityDay deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AvailabilityDayBuilder();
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


