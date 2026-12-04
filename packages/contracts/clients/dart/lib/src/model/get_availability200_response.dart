//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/availability.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'get_availability200_response.g.dart';

/// GetAvailability200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class GetAvailability200Response implements SuccessEnvelope, Built<GetAvailability200Response, GetAvailability200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  Availability? get data;

  GetAvailability200Response._();

  factory GetAvailability200Response([void updates(GetAvailability200ResponseBuilder b)]) = _$GetAvailability200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GetAvailability200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GetAvailability200Response> get serializer => _$GetAvailability200ResponseSerializer();
}

class _$GetAvailability200ResponseSerializer implements PrimitiveSerializer<GetAvailability200Response> {
  @override
  final Iterable<Type> types = const [GetAvailability200Response, _$GetAvailability200Response];

  @override
  final String wireName = r'GetAvailability200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GetAvailability200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(Availability),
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
    GetAvailability200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GetAvailability200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Availability),
          ) as Availability?;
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
  GetAvailability200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GetAvailability200ResponseBuilder();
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


