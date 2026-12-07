//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'push_token_registered.g.dart';

/// PushTokenRegistered
///
/// Properties:
/// * [registered] 
@BuiltValue()
abstract class PushTokenRegistered implements Built<PushTokenRegistered, PushTokenRegisteredBuilder> {
  @BuiltValueField(wireName: r'registered')
  bool get registered;

  PushTokenRegistered._();

  factory PushTokenRegistered([void updates(PushTokenRegisteredBuilder b)]) = _$PushTokenRegistered;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PushTokenRegisteredBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PushTokenRegistered> get serializer => _$PushTokenRegisteredSerializer();
}

class _$PushTokenRegisteredSerializer implements PrimitiveSerializer<PushTokenRegistered> {
  @override
  final Iterable<Type> types = const [PushTokenRegistered, _$PushTokenRegistered];

  @override
  final String wireName = r'PushTokenRegistered';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PushTokenRegistered object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'registered';
    yield serializers.serialize(
      object.registered,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PushTokenRegistered object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PushTokenRegisteredBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'registered':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.registered = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PushTokenRegistered deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PushTokenRegisteredBuilder();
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


