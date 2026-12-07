//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/emergency_contact.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'get_emergency_contacts200_response.g.dart';

/// GetEmergencyContacts200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class GetEmergencyContacts200Response implements SuccessEnvelope, Built<GetEmergencyContacts200Response, GetEmergencyContacts200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<EmergencyContact>? get data;

  GetEmergencyContacts200Response._();

  factory GetEmergencyContacts200Response([void updates(GetEmergencyContacts200ResponseBuilder b)]) = _$GetEmergencyContacts200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GetEmergencyContacts200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GetEmergencyContacts200Response> get serializer => _$GetEmergencyContacts200ResponseSerializer();
}

class _$GetEmergencyContacts200ResponseSerializer implements PrimitiveSerializer<GetEmergencyContacts200Response> {
  @override
  final Iterable<Type> types = const [GetEmergencyContacts200Response, _$GetEmergencyContacts200Response];

  @override
  final String wireName = r'GetEmergencyContacts200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GetEmergencyContacts200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(BuiltList, [FullType(EmergencyContact)]),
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
    GetEmergencyContacts200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GetEmergencyContacts200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(EmergencyContact)]),
          ) as BuiltList<EmergencyContact>?;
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
  GetEmergencyContacts200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GetEmergencyContacts200ResponseBuilder();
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


