//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/push_token_registered.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'register_push_token200_response.g.dart';

/// RegisterPushToken200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class RegisterPushToken200Response implements SuccessEnvelope, Built<RegisterPushToken200Response, RegisterPushToken200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  PushTokenRegistered? get data;

  RegisterPushToken200Response._();

  factory RegisterPushToken200Response([void updates(RegisterPushToken200ResponseBuilder b)]) = _$RegisterPushToken200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RegisterPushToken200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RegisterPushToken200Response> get serializer => _$RegisterPushToken200ResponseSerializer();
}

class _$RegisterPushToken200ResponseSerializer implements PrimitiveSerializer<RegisterPushToken200Response> {
  @override
  final Iterable<Type> types = const [RegisterPushToken200Response, _$RegisterPushToken200Response];

  @override
  final String wireName = r'RegisterPushToken200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RegisterPushToken200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(PushTokenRegistered),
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
    RegisterPushToken200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RegisterPushToken200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PushTokenRegistered),
          ) as PushTokenRegistered?;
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
  RegisterPushToken200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RegisterPushToken200ResponseBuilder();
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


