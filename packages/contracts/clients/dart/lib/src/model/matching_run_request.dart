//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'matching_run_request.g.dart';

/// MatchingRunRequest
///
/// Properties:
/// * [serviceDate] 
/// * [leg] 
@BuiltValue()
abstract class MatchingRunRequest implements Built<MatchingRunRequest, MatchingRunRequestBuilder> {
  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'leg')
  Leg? get leg;
  // enum legEnum {  outbound,  return,  };

  MatchingRunRequest._();

  factory MatchingRunRequest([void updates(MatchingRunRequestBuilder b)]) = _$MatchingRunRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MatchingRunRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MatchingRunRequest> get serializer => _$MatchingRunRequestSerializer();
}

class _$MatchingRunRequestSerializer implements PrimitiveSerializer<MatchingRunRequest> {
  @override
  final Iterable<Type> types = const [MatchingRunRequest, _$MatchingRunRequest];

  @override
  final String wireName = r'MatchingRunRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MatchingRunRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'service_date';
    yield serializers.serialize(
      object.serviceDate,
      specifiedType: const FullType(Date),
    );
    if (object.leg != null) {
      yield r'leg';
      yield serializers.serialize(
        object.leg,
        specifiedType: const FullType(Leg),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MatchingRunRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MatchingRunRequestBuilder result,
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
        case r'leg':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Leg),
          ) as Leg?;
          if (valueDes == null) continue;
          result.leg = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MatchingRunRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MatchingRunRequestBuilder();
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


