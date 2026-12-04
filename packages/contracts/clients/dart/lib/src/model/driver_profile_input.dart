//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/vehicle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'driver_profile_input.g.dart';

/// DriverProfileInput
///
/// Properties:
/// * [vehicle] 
@BuiltValue()
abstract class DriverProfileInput implements Built<DriverProfileInput, DriverProfileInputBuilder> {
  @BuiltValueField(wireName: r'vehicle')
  Vehicle get vehicle;

  DriverProfileInput._();

  factory DriverProfileInput([void updates(DriverProfileInputBuilder b)]) = _$DriverProfileInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DriverProfileInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DriverProfileInput> get serializer => _$DriverProfileInputSerializer();
}

class _$DriverProfileInputSerializer implements PrimitiveSerializer<DriverProfileInput> {
  @override
  final Iterable<Type> types = const [DriverProfileInput, _$DriverProfileInput];

  @override
  final String wireName = r'DriverProfileInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DriverProfileInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'vehicle';
    yield serializers.serialize(
      object.vehicle,
      specifiedType: const FullType(Vehicle),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DriverProfileInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DriverProfileInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'vehicle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Vehicle),
          ) as Vehicle;
          result.vehicle.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DriverProfileInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DriverProfileInputBuilder();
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


