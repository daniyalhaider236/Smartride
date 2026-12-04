//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/token_pair.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'exchange_firebase_token200_response.g.dart';

/// ExchangeFirebaseToken200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class ExchangeFirebaseToken200Response implements SuccessEnvelope, Built<ExchangeFirebaseToken200Response, ExchangeFirebaseToken200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  TokenPair? get data;

  ExchangeFirebaseToken200Response._();

  factory ExchangeFirebaseToken200Response([void updates(ExchangeFirebaseToken200ResponseBuilder b)]) = _$ExchangeFirebaseToken200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExchangeFirebaseToken200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExchangeFirebaseToken200Response> get serializer => _$ExchangeFirebaseToken200ResponseSerializer();
}

class _$ExchangeFirebaseToken200ResponseSerializer implements PrimitiveSerializer<ExchangeFirebaseToken200Response> {
  @override
  final Iterable<Type> types = const [ExchangeFirebaseToken200Response, _$ExchangeFirebaseToken200Response];

  @override
  final String wireName = r'ExchangeFirebaseToken200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExchangeFirebaseToken200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(TokenPair),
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
    ExchangeFirebaseToken200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExchangeFirebaseToken200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TokenPair),
          ) as TokenPair?;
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
  ExchangeFirebaseToken200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExchangeFirebaseToken200ResponseBuilder();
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


