//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/vehicle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'trip_driver.g.dart';

/// What a rider may see about the driver
///
/// Properties:
/// * [firstName] 
/// * [vehicle] 
@BuiltValue()
abstract class TripDriver implements Built<TripDriver, TripDriverBuilder> {
  @BuiltValueField(wireName: r'first_name')
  String get firstName;

  @BuiltValueField(wireName: r'vehicle')
  Vehicle get vehicle;

  TripDriver._();

  factory TripDriver([void updates(TripDriverBuilder b)]) = _$TripDriver;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TripDriverBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TripDriver> get serializer => _$TripDriverSerializer();
}

class _$TripDriverSerializer implements PrimitiveSerializer<TripDriver> {
  @override
  final Iterable<Type> types = const [TripDriver, _$TripDriver];

  @override
  final String wireName = r'TripDriver';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TripDriver object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'first_name';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'vehicle';
    yield serializers.serialize(
      object.vehicle,
      specifiedType: const FullType(Vehicle),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TripDriver object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TripDriverBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'first_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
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
  TripDriver deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TripDriverBuilder();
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


