//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/document_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'driver_verification.g.dart';

/// DriverVerification
///
/// Properties:
/// * [status] 
/// * [submittedAt] 
/// * [rejectionCode] 
/// * [rejectionReason] 
/// * [documents] 
/// * [required_] 
@BuiltValue()
abstract class DriverVerification implements Built<DriverVerification, DriverVerificationBuilder> {
  @BuiltValueField(wireName: r'status')
  DriverVerificationStatusEnum get status;
  // enum statusEnum {  unverified,  pending,  approved,  rejected,  };

  @BuiltValueField(wireName: r'submitted_at')
  DateTime? get submittedAt;

  @BuiltValueField(wireName: r'rejection_code')
  String? get rejectionCode;

  @BuiltValueField(wireName: r'rejection_reason')
  String? get rejectionReason;

  @BuiltValueField(wireName: r'documents')
  BuiltList<DocumentKind> get documents;

  @BuiltValueField(wireName: r'required')
  BuiltList<DocumentKind> get required_;

  DriverVerification._();

  factory DriverVerification([void updates(DriverVerificationBuilder b)]) = _$DriverVerification;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DriverVerificationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DriverVerification> get serializer => _$DriverVerificationSerializer();
}

class _$DriverVerificationSerializer implements PrimitiveSerializer<DriverVerification> {
  @override
  final Iterable<Type> types = const [DriverVerification, _$DriverVerification];

  @override
  final String wireName = r'DriverVerification';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DriverVerification object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(DriverVerificationStatusEnum),
    );
    if (object.submittedAt != null) {
      yield r'submitted_at';
      yield serializers.serialize(
        object.submittedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.rejectionCode != null) {
      yield r'rejection_code';
      yield serializers.serialize(
        object.rejectionCode,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.rejectionReason != null) {
      yield r'rejection_reason';
      yield serializers.serialize(
        object.rejectionReason,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'documents';
    yield serializers.serialize(
      object.documents,
      specifiedType: const FullType(BuiltList, [FullType(DocumentKind)]),
    );
    yield r'required';
    yield serializers.serialize(
      object.required_,
      specifiedType: const FullType(BuiltList, [FullType(DocumentKind)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DriverVerification object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DriverVerificationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DriverVerificationStatusEnum),
          ) as DriverVerificationStatusEnum;
          result.status = valueDes;
          break;
        case r'submitted_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.submittedAt = valueDes;
          break;
        case r'rejection_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.rejectionCode = valueDes;
          break;
        case r'rejection_reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.rejectionReason = valueDes;
          break;
        case r'documents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(DocumentKind)]),
          ) as BuiltList<DocumentKind>;
          result.documents.replace(valueDes);
          break;
        case r'required':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(DocumentKind)]),
          ) as BuiltList<DocumentKind>;
          result.required_.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DriverVerification deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DriverVerificationBuilder();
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


class DriverVerificationStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'unverified')
  static const DriverVerificationStatusEnum unverified = _$driverVerificationStatusEnum_unverified;
  @BuiltValueEnumConst(wireName: r'pending')
  static const DriverVerificationStatusEnum pending = _$driverVerificationStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const DriverVerificationStatusEnum approved = _$driverVerificationStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const DriverVerificationStatusEnum rejected = _$driverVerificationStatusEnum_rejected;

  static Serializer<DriverVerificationStatusEnum> get serializer => _$driverVerificationStatusEnumSerializer;

  const DriverVerificationStatusEnum._(String name): super(name);

  static BuiltSet<DriverVerificationStatusEnum> get values => _$driverVerificationStatusEnumValues;
  static DriverVerificationStatusEnum valueOf(String name) => _$driverVerificationStatusEnumValueOf(name);
}

