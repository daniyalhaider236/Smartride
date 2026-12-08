//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_reveal_phone_request.g.dart';

/// AdminRevealPhoneRequest
///
/// Properties:
/// * [reason] 
@BuiltValue()
abstract class AdminRevealPhoneRequest implements Built<AdminRevealPhoneRequest, AdminRevealPhoneRequestBuilder> {
  @BuiltValueField(wireName: r'reason')
  String get reason;

  AdminRevealPhoneRequest._();

  factory AdminRevealPhoneRequest([void updates(AdminRevealPhoneRequestBuilder b)]) = _$AdminRevealPhoneRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminRevealPhoneRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminRevealPhoneRequest> get serializer => _$AdminRevealPhoneRequestSerializer();
}

class _$AdminRevealPhoneRequestSerializer implements PrimitiveSerializer<AdminRevealPhoneRequest> {
  @override
  final Iterable<Type> types = const [AdminRevealPhoneRequest, _$AdminRevealPhoneRequest];

  @override
  final String wireName = r'AdminRevealPhoneRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminRevealPhoneRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminRevealPhoneRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminRevealPhoneRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminRevealPhoneRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminRevealPhoneRequestBuilder();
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


