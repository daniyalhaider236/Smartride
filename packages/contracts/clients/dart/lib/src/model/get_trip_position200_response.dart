//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/vehicle_position.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'get_trip_position200_response.g.dart';

/// GetTripPosition200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class GetTripPosition200Response implements SuccessEnvelope, Built<GetTripPosition200Response, GetTripPosition200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  VehiclePosition? get data;

  GetTripPosition200Response._();

  factory GetTripPosition200Response([void updates(GetTripPosition200ResponseBuilder b)]) = _$GetTripPosition200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GetTripPosition200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GetTripPosition200Response> get serializer => _$GetTripPosition200ResponseSerializer();
}

class _$GetTripPosition200ResponseSerializer implements PrimitiveSerializer<GetTripPosition200Response> {
  @override
  final Iterable<Type> types = const [GetTripPosition200Response, _$GetTripPosition200Response];

  @override
  final String wireName = r'GetTripPosition200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GetTripPosition200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType.nullable(VehiclePosition),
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
    GetTripPosition200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GetTripPosition200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(VehiclePosition),
          ) as VehiclePosition?;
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
  GetTripPosition200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GetTripPosition200ResponseBuilder();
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


