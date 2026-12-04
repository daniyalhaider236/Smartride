//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'matching_run_result.g.dart';

/// MatchingRunResult
///
/// Properties:
/// * [serviceDate] 
/// * [tripsCreated] 
/// * [ridersAssigned] 
/// * [ridersUnassigned] 
/// * [engine] 
@BuiltValue()
abstract class MatchingRunResult implements Built<MatchingRunResult, MatchingRunResultBuilder> {
  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'trips_created')
  int get tripsCreated;

  @BuiltValueField(wireName: r'riders_assigned')
  int get ridersAssigned;

  @BuiltValueField(wireName: r'riders_unassigned')
  int get ridersUnassigned;

  @BuiltValueField(wireName: r'engine')
  MatchingRunResultEngineEnum get engine;
  // enum engineEnum {  proximity_v0,  };

  MatchingRunResult._();

  factory MatchingRunResult([void updates(MatchingRunResultBuilder b)]) = _$MatchingRunResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MatchingRunResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MatchingRunResult> get serializer => _$MatchingRunResultSerializer();
}

class _$MatchingRunResultSerializer implements PrimitiveSerializer<MatchingRunResult> {
  @override
  final Iterable<Type> types = const [MatchingRunResult, _$MatchingRunResult];

  @override
  final String wireName = r'MatchingRunResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MatchingRunResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'service_date';
    yield serializers.serialize(
      object.serviceDate,
      specifiedType: const FullType(Date),
    );
    yield r'trips_created';
    yield serializers.serialize(
      object.tripsCreated,
      specifiedType: const FullType(int),
    );
    yield r'riders_assigned';
    yield serializers.serialize(
      object.ridersAssigned,
      specifiedType: const FullType(int),
    );
    yield r'riders_unassigned';
    yield serializers.serialize(
      object.ridersUnassigned,
      specifiedType: const FullType(int),
    );
    yield r'engine';
    yield serializers.serialize(
      object.engine,
      specifiedType: const FullType(MatchingRunResultEngineEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MatchingRunResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MatchingRunResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'service_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.serviceDate = valueDes;
          break;
        case r'trips_created':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.tripsCreated = valueDes;
          break;
        case r'riders_assigned':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ridersAssigned = valueDes;
          break;
        case r'riders_unassigned':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ridersUnassigned = valueDes;
          break;
        case r'engine':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MatchingRunResultEngineEnum),
          ) as MatchingRunResultEngineEnum;
          result.engine = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MatchingRunResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MatchingRunResultBuilder();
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


class MatchingRunResultEngineEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'proximity_v0')
  static const MatchingRunResultEngineEnum proximityV0 = _$matchingRunResultEngineEnum_proximityV0;

  static Serializer<MatchingRunResultEngineEnum> get serializer => _$matchingRunResultEngineEnumSerializer;

  const MatchingRunResultEngineEnum._(String name): super(name);

  static BuiltSet<MatchingRunResultEngineEnum> get values => _$matchingRunResultEngineEnumValues;
  static MatchingRunResultEngineEnum valueOf(String name) => _$matchingRunResultEngineEnumValueOf(name);
}

