//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/place.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'commute_input.g.dart';

/// CommuteInput
///
/// Properties:
/// * [pickup] 
/// * [dropoff] 
/// * [weekdays] 
/// * [outboundTime] - Clock time in Asia/Karachi
/// * [returnTime] - Clock time in Asia/Karachi
/// * [startDate] 
/// * [endDate] 
@BuiltValue(instantiable: false)
abstract class CommuteInput  {
  @BuiltValueField(wireName: r'pickup')
  Place get pickup;

  @BuiltValueField(wireName: r'dropoff')
  Place get dropoff;

  @BuiltValueField(wireName: r'weekdays')
  BuiltSet<Weekday> get weekdays;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'outbound_time')
  String get outboundTime;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'return_time')
  String? get returnTime;

  @BuiltValueField(wireName: r'start_date')
  Date get startDate;

  @BuiltValueField(wireName: r'end_date')
  Date? get endDate;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommuteInput> get serializer => _$CommuteInputSerializer();
}

class _$CommuteInputSerializer implements PrimitiveSerializer<CommuteInput> {
  @override
  final Iterable<Type> types = const [CommuteInput];

  @override
  final String wireName = r'CommuteInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommuteInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'pickup';
    yield serializers.serialize(
      object.pickup,
      specifiedType: const FullType(Place),
    );
    yield r'dropoff';
    yield serializers.serialize(
      object.dropoff,
      specifiedType: const FullType(Place),
    );
    yield r'weekdays';
    yield serializers.serialize(
      object.weekdays,
      specifiedType: const FullType(BuiltSet, [FullType(Weekday)]),
    );
    yield r'outbound_time';
    yield serializers.serialize(
      object.outboundTime,
      specifiedType: const FullType(String),
    );
    if (object.returnTime != null) {
      yield r'return_time';
      yield serializers.serialize(
        object.returnTime,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'start_date';
    yield serializers.serialize(
      object.startDate,
      specifiedType: const FullType(Date),
    );
    if (object.endDate != null) {
      yield r'end_date';
      yield serializers.serialize(
        object.endDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CommuteInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  @override
  CommuteInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.deserialize(serialized, specifiedType: FullType($CommuteInput)) as $CommuteInput;
  }
}


/// a concrete implementation of [CommuteInput], since [CommuteInput] is not instantiable
@BuiltValue(instantiable: true)
abstract class $CommuteInput implements CommuteInput, Built<$CommuteInput, $CommuteInputBuilder> {
  $CommuteInput._();

  factory $CommuteInput([void Function($CommuteInputBuilder)? updates]) = _$$CommuteInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults($CommuteInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<$CommuteInput> get serializer => _$$CommuteInputSerializer();
}

class _$$CommuteInputSerializer implements PrimitiveSerializer<$CommuteInput> {
  @override
  final Iterable<Type> types = const [$CommuteInput, _$$CommuteInput];

  @override
  final String wireName = r'$CommuteInput';

  @override
  Object serialize(
    Serializers serializers,
    $CommuteInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.serialize(object, specifiedType: FullType(CommuteInput))!;
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommuteInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'pickup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.pickup.replace(valueDes);
          break;
        case r'dropoff':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.dropoff.replace(valueDes);
          break;
        case r'weekdays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltSet, [FullType(Weekday)]),
          ) as BuiltSet<Weekday>;
          result.weekdays.replace(valueDes);
          break;
        case r'outbound_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.outboundTime = valueDes;
          break;
        case r'return_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.returnTime = valueDes;
          break;
        case r'start_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.startDate = valueDes;
          break;
        case r'end_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.endDate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  $CommuteInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = $CommuteInputBuilder();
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

