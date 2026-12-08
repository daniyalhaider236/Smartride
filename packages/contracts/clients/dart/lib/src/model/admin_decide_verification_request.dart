//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_decide_verification_request.g.dart';

/// AdminDecideVerificationRequest
///
/// Properties:
/// * [rejectionCode] 
@BuiltValue()
abstract class AdminDecideVerificationRequest implements Built<AdminDecideVerificationRequest, AdminDecideVerificationRequestBuilder> {
  @BuiltValueField(wireName: r'rejection_code')
  String? get rejectionCode;

  AdminDecideVerificationRequest._();

  factory AdminDecideVerificationRequest([void updates(AdminDecideVerificationRequestBuilder b)]) = _$AdminDecideVerificationRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminDecideVerificationRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminDecideVerificationRequest> get serializer => _$AdminDecideVerificationRequestSerializer();
}

class _$AdminDecideVerificationRequestSerializer implements PrimitiveSerializer<AdminDecideVerificationRequest> {
  @override
  final Iterable<Type> types = const [AdminDecideVerificationRequest, _$AdminDecideVerificationRequest];

  @override
  final String wireName = r'AdminDecideVerificationRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminDecideVerificationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.rejectionCode != null) {
      yield r'rejection_code';
      yield serializers.serialize(
        object.rejectionCode,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminDecideVerificationRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminDecideVerificationRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rejection_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.rejectionCode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminDecideVerificationRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminDecideVerificationRequestBuilder();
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


