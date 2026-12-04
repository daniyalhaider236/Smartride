//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'firebase_exchange_request.g.dart';

/// FirebaseExchangeRequest
///
/// Properties:
/// * [firebaseIdToken] 
/// * [deviceId] 
@BuiltValue()
abstract class FirebaseExchangeRequest implements Built<FirebaseExchangeRequest, FirebaseExchangeRequestBuilder> {
  @BuiltValueField(wireName: r'firebase_id_token')
  String get firebaseIdToken;

  @BuiltValueField(wireName: r'device_id')
  String? get deviceId;

  FirebaseExchangeRequest._();

  factory FirebaseExchangeRequest([void updates(FirebaseExchangeRequestBuilder b)]) = _$FirebaseExchangeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FirebaseExchangeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FirebaseExchangeRequest> get serializer => _$FirebaseExchangeRequestSerializer();
}

class _$FirebaseExchangeRequestSerializer implements PrimitiveSerializer<FirebaseExchangeRequest> {
  @override
  final Iterable<Type> types = const [FirebaseExchangeRequest, _$FirebaseExchangeRequest];

  @override
  final String wireName = r'FirebaseExchangeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FirebaseExchangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'firebase_id_token';
    yield serializers.serialize(
      object.firebaseIdToken,
      specifiedType: const FullType(String),
    );
    if (object.deviceId != null) {
      yield r'device_id';
      yield serializers.serialize(
        object.deviceId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FirebaseExchangeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FirebaseExchangeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'firebase_id_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firebaseIdToken = valueDes;
          break;
        case r'device_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.deviceId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FirebaseExchangeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FirebaseExchangeRequestBuilder();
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


