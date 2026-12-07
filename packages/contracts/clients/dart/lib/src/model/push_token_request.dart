//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_token_request.g.dart';

/// PushTokenRequest
///
/// Properties:
/// * [deviceId] 
/// * [token] 
/// * [platform] 
@BuiltValue()
abstract class PushTokenRequest implements Built<PushTokenRequest, PushTokenRequestBuilder> {
  @BuiltValueField(wireName: r'device_id')
  String get deviceId;

  @BuiltValueField(wireName: r'token')
  String get token;

  @BuiltValueField(wireName: r'platform')
  PushTokenRequestPlatformEnum? get platform;
  // enum platformEnum {  android,  ios,  };

  PushTokenRequest._();

  factory PushTokenRequest([void updates(PushTokenRequestBuilder b)]) = _$PushTokenRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushTokenRequestBuilder b) => b
      ..platform = PushTokenRequestPlatformEnum.valueOf('android');

  @BuiltValueSerializer(custom: true)
  static Serializer<PushTokenRequest> get serializer => _$PushTokenRequestSerializer();
}

class _$PushTokenRequestSerializer implements PrimitiveSerializer<PushTokenRequest> {
  @override
  final Iterable<Type> types = const [PushTokenRequest, _$PushTokenRequest];

  @override
  final String wireName = r'PushTokenRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'device_id';
    yield serializers.serialize(
      object.deviceId,
      specifiedType: const FullType(String),
    );
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
    if (object.platform != null) {
      yield r'platform';
      yield serializers.serialize(
        object.platform,
        specifiedType: const FullType(PushTokenRequestPlatformEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PushTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushTokenRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'device_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.deviceId = valueDes;
          break;
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        case r'platform':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PushTokenRequestPlatformEnum),
          ) as PushTokenRequestPlatformEnum?;
          if (valueDes == null) continue;
          result.platform = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushTokenRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushTokenRequestBuilder();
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


class PushTokenRequestPlatformEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'android')
  static const PushTokenRequestPlatformEnum android = _$pushTokenRequestPlatformEnum_android;
  @BuiltValueEnumConst(wireName: r'ios')
  static const PushTokenRequestPlatformEnum ios = _$pushTokenRequestPlatformEnum_ios;

  static Serializer<PushTokenRequestPlatformEnum> get serializer => _$pushTokenRequestPlatformEnumSerializer;

  const PushTokenRequestPlatformEnum._(String name): super(name);

  static BuiltSet<PushTokenRequestPlatformEnum> get values => _$pushTokenRequestPlatformEnumValues;
  static PushTokenRequestPlatformEnum valueOf(String name) => _$pushTokenRequestPlatformEnumValueOf(name);
}

