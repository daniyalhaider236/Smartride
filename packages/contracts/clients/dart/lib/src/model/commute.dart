//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/commute_input.dart';
import 'package:smartride_api/src/model/place.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:smartride_api/src/model/commute_day.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'commute.g.dart';

/// Commute
///
/// Properties:
/// * [pickup] 
/// * [dropoff] 
/// * [weekdays] 
/// * [outboundTime] - Clock time in Asia/Karachi
/// * [returnTime] - Clock time in Asia/Karachi
/// * [schedule] 
/// * [startDate] 
/// * [endDate] 
/// * [id] 
/// * [status] 
/// * [createdAt] 
@BuiltValue()
abstract class Commute implements CommuteInput, Built<Commute, CommuteBuilder> {
  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'status')
  CommuteStatusEnum get status;
  // enum statusEnum {  active,  paused,  cancelled,  expired,  };

  Commute._();

  factory Commute([void updates(CommuteBuilder b)]) = _$Commute;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommuteBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Commute> get serializer => _$CommuteSerializer();
}

class _$CommuteSerializer implements PrimitiveSerializer<Commute> {
  @override
  final Iterable<Type> types = const [Commute, _$Commute];

  @override
  final String wireName = r'Commute';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Commute object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.schedule != null) {
      yield r'schedule';
      yield serializers.serialize(
        object.schedule,
        specifiedType: const FullType(BuiltList, [FullType(CommuteDay)]),
      );
    }
    if (object.outboundTime != null) {
      yield r'outbound_time';
      yield serializers.serialize(
        object.outboundTime,
        specifiedType: const FullType(String),
      );
    }
    if (object.endDate != null) {
      yield r'end_date';
      yield serializers.serialize(
        object.endDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.weekdays != null) {
      yield r'weekdays';
      yield serializers.serialize(
        object.weekdays,
        specifiedType: const FullType(BuiltSet, [FullType(Weekday)]),
      );
    }
    yield r'dropoff';
    yield serializers.serialize(
      object.dropoff,
      specifiedType: const FullType(Place),
    );
    yield r'pickup';
    yield serializers.serialize(
      object.pickup,
      specifiedType: const FullType(Place),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CommuteStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Commute object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommuteBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'schedule':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(CommuteDay)]),
          ) as BuiltList<CommuteDay>?;
          if (valueDes == null) continue;
          result.schedule.replace(valueDes);
          break;
        case r'outbound_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outboundTime = valueDes;
          break;
        case r'end_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.endDate = valueDes;
          break;
        case r'weekdays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltSet, [FullType(Weekday)]),
          ) as BuiltSet<Weekday>?;
          if (valueDes == null) continue;
          result.weekdays.replace(valueDes);
          break;
        case r'dropoff':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.dropoff.replace(valueDes);
          break;
        case r'pickup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.pickup.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CommuteStatusEnum),
          ) as CommuteStatusEnum;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Commute deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommuteBuilder();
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


class CommuteStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'active')
  static const CommuteStatusEnum active = _$commuteStatusEnum_active;
  @BuiltValueEnumConst(wireName: r'paused')
  static const CommuteStatusEnum paused = _$commuteStatusEnum_paused;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const CommuteStatusEnum cancelled = _$commuteStatusEnum_cancelled;
  @BuiltValueEnumConst(wireName: r'expired')
  static const CommuteStatusEnum expired = _$commuteStatusEnum_expired;

  static Serializer<CommuteStatusEnum> get serializer => _$commuteStatusEnumSerializer;

  const CommuteStatusEnum._(String name): super(name);

  static BuiltSet<CommuteStatusEnum> get values => _$commuteStatusEnumValues;
  static CommuteStatusEnum valueOf(String name) => _$commuteStatusEnumValueOf(name);
}

