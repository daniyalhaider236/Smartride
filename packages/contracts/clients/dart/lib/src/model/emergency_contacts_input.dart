//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/emergency_contact.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'emergency_contacts_input.g.dart';

/// EmergencyContactsInput
///
/// Properties:
/// * [contacts] 
@BuiltValue()
abstract class EmergencyContactsInput implements Built<EmergencyContactsInput, EmergencyContactsInputBuilder> {
  @BuiltValueField(wireName: r'contacts')
  BuiltList<EmergencyContact> get contacts;

  EmergencyContactsInput._();

  factory EmergencyContactsInput([void updates(EmergencyContactsInputBuilder b)]) = _$EmergencyContactsInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EmergencyContactsInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EmergencyContactsInput> get serializer => _$EmergencyContactsInputSerializer();
}

class _$EmergencyContactsInputSerializer implements PrimitiveSerializer<EmergencyContactsInput> {
  @override
  final Iterable<Type> types = const [EmergencyContactsInput, _$EmergencyContactsInput];

  @override
  final String wireName = r'EmergencyContactsInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EmergencyContactsInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'contacts';
    yield serializers.serialize(
      object.contacts,
      specifiedType: const FullType(BuiltList, [FullType(EmergencyContact)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EmergencyContactsInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EmergencyContactsInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'contacts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EmergencyContact)]),
          ) as BuiltList<EmergencyContact>;
          result.contacts.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EmergencyContactsInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EmergencyContactsInputBuilder();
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


