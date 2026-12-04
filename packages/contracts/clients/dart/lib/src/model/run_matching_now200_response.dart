//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/matching_run_result.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'run_matching_now200_response.g.dart';

/// RunMatchingNow200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class RunMatchingNow200Response implements SuccessEnvelope, Built<RunMatchingNow200Response, RunMatchingNow200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  MatchingRunResult? get data;

  RunMatchingNow200Response._();

  factory RunMatchingNow200Response([void updates(RunMatchingNow200ResponseBuilder b)]) = _$RunMatchingNow200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RunMatchingNow200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RunMatchingNow200Response> get serializer => _$RunMatchingNow200ResponseSerializer();
}

class _$RunMatchingNow200ResponseSerializer implements PrimitiveSerializer<RunMatchingNow200Response> {
  @override
  final Iterable<Type> types = const [RunMatchingNow200Response, _$RunMatchingNow200Response];

  @override
  final String wireName = r'RunMatchingNow200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RunMatchingNow200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(MatchingRunResult),
      );
    }
    yield r'success';
    yield serializers.serialize(
      object.success,
      specifiedType: const FullType(bool),
    );
    yield r'meta';
    yield serializers.serialize(
      object.meta,
      specifiedType: const FullType(Meta),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RunMatchingNow200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RunMatchingNow200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MatchingRunResult),
          ) as MatchingRunResult?;
          if (valueDes == null) continue;
          result.data.replace(valueDes);
          break;
        case r'success':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.success = valueDes;
          break;
        case r'meta':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Meta),
          ) as Meta;
          result.meta.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RunMatchingNow200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RunMatchingNow200ResponseBuilder();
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


