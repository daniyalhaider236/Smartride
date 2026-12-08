//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_transition_alert_request.g.dart';

/// AdminTransitionAlertRequest
///
/// Properties:
/// * [to] 
/// * [note] 
@BuiltValue()
abstract class AdminTransitionAlertRequest implements Built<AdminTransitionAlertRequest, AdminTransitionAlertRequestBuilder> {
  @BuiltValueField(wireName: r'to')
  AdminTransitionAlertRequestToEnum get to;
  // enum toEnum {  ACKNOWLEDGED,  INVESTIGATING,  RESOLVED,  };

  @BuiltValueField(wireName: r'note')
  String? get note;

  AdminTransitionAlertRequest._();

  factory AdminTransitionAlertRequest([void updates(AdminTransitionAlertRequestBuilder b)]) = _$AdminTransitionAlertRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdminTransitionAlertRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdminTransitionAlertRequest> get serializer => _$AdminTransitionAlertRequestSerializer();
}

class _$AdminTransitionAlertRequestSerializer implements PrimitiveSerializer<AdminTransitionAlertRequest> {
  @override
  final Iterable<Type> types = const [AdminTransitionAlertRequest, _$AdminTransitionAlertRequest];

  @override
  final String wireName = r'AdminTransitionAlertRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdminTransitionAlertRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'to';
    yield serializers.serialize(
      object.to,
      specifiedType: const FullType(AdminTransitionAlertRequestToEnum),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AdminTransitionAlertRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdminTransitionAlertRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AdminTransitionAlertRequestToEnum),
          ) as AdminTransitionAlertRequestToEnum;
          result.to = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdminTransitionAlertRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdminTransitionAlertRequestBuilder();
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


class AdminTransitionAlertRequestToEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'ACKNOWLEDGED')
  static const AdminTransitionAlertRequestToEnum ACKNOWLEDGED = _$adminTransitionAlertRequestToEnum_ACKNOWLEDGED;
  @BuiltValueEnumConst(wireName: r'INVESTIGATING')
  static const AdminTransitionAlertRequestToEnum INVESTIGATING = _$adminTransitionAlertRequestToEnum_INVESTIGATING;
  @BuiltValueEnumConst(wireName: r'RESOLVED')
  static const AdminTransitionAlertRequestToEnum RESOLVED = _$adminTransitionAlertRequestToEnum_RESOLVED;

  static Serializer<AdminTransitionAlertRequestToEnum> get serializer => _$adminTransitionAlertRequestToEnumSerializer;

  const AdminTransitionAlertRequestToEnum._(String name): super(name);

  static BuiltSet<AdminTransitionAlertRequestToEnum> get values => _$adminTransitionAlertRequestToEnumValues;
  static AdminTransitionAlertRequestToEnum valueOf(String name) => _$adminTransitionAlertRequestToEnumValueOf(name);
}

