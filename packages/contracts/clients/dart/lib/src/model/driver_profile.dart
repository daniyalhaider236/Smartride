//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/vehicle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'driver_profile.g.dart';

/// DriverProfile
///
/// Properties:
/// * [userId] 
/// * [vehicle] 
/// * [verificationStatus] - Document review (Task-2.2, FR02). Outside development only approved drivers are matched.
@BuiltValue()
abstract class DriverProfile implements Built<DriverProfile, DriverProfileBuilder> {
  @BuiltValueField(wireName: r'user_id')
  String get userId;

  @BuiltValueField(wireName: r'vehicle')
  Vehicle get vehicle;

  /// Document review (Task-2.2, FR02). Outside development only approved drivers are matched.
  @BuiltValueField(wireName: r'verification_status')
  DriverProfileVerificationStatusEnum get verificationStatus;
  // enum verificationStatusEnum {  unverified,  pending,  approved,  rejected,  };

  DriverProfile._();

  factory DriverProfile([void updates(DriverProfileBuilder b)]) = _$DriverProfile;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DriverProfileBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DriverProfile> get serializer => _$DriverProfileSerializer();
}

class _$DriverProfileSerializer implements PrimitiveSerializer<DriverProfile> {
  @override
  final Iterable<Type> types = const [DriverProfile, _$DriverProfile];

  @override
  final String wireName = r'DriverProfile';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DriverProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'vehicle';
    yield serializers.serialize(
      object.vehicle,
      specifiedType: const FullType(Vehicle),
    );
    yield r'verification_status';
    yield serializers.serialize(
      object.verificationStatus,
      specifiedType: const FullType(DriverProfileVerificationStatusEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DriverProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DriverProfileBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'vehicle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Vehicle),
          ) as Vehicle;
          result.vehicle.replace(valueDes);
          break;
        case r'verification_status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DriverProfileVerificationStatusEnum),
          ) as DriverProfileVerificationStatusEnum;
          result.verificationStatus = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DriverProfile deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DriverProfileBuilder();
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


/// Document review (Task-2.2, FR02). Outside development only approved drivers are matched.
class DriverProfileVerificationStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'unverified')
  static const DriverProfileVerificationStatusEnum unverified = _$driverProfileVerificationStatusEnum_unverified;
  @BuiltValueEnumConst(wireName: r'pending')
  static const DriverProfileVerificationStatusEnum pending = _$driverProfileVerificationStatusEnum_pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const DriverProfileVerificationStatusEnum approved = _$driverProfileVerificationStatusEnum_approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const DriverProfileVerificationStatusEnum rejected = _$driverProfileVerificationStatusEnum_rejected;

  static Serializer<DriverProfileVerificationStatusEnum> get serializer => _$driverProfileVerificationStatusEnumSerializer;

  const DriverProfileVerificationStatusEnum._(String name): super(name);

  static BuiltSet<DriverProfileVerificationStatusEnum> get values => _$driverProfileVerificationStatusEnumValues;
  static DriverProfileVerificationStatusEnum valueOf(String name) => _$driverProfileVerificationStatusEnumValueOf(name);
}

