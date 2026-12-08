//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/rating.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rate_ride201_response.g.dart';

/// RateRide201Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class RateRide201Response implements SuccessEnvelope, Built<RateRide201Response, RateRide201ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  Rating? get data;

  RateRide201Response._();

  factory RateRide201Response([void updates(RateRide201ResponseBuilder b)]) = _$RateRide201Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RateRide201ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RateRide201Response> get serializer => _$RateRide201ResponseSerializer();
}

class _$RateRide201ResponseSerializer implements PrimitiveSerializer<RateRide201Response> {
  @override
  final Iterable<Type> types = const [RateRide201Response, _$RateRide201Response];

  @override
  final String wireName = r'RateRide201Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RateRide201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(Rating),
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
    RateRide201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RateRide201ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Rating),
          ) as Rating?;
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
  RateRide201Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RateRide201ResponseBuilder();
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


