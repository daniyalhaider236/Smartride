//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/ride_instance.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_rides200_response.g.dart';

/// ListRides200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class ListRides200Response implements SuccessEnvelope, Built<ListRides200Response, ListRides200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<RideInstance>? get data;

  ListRides200Response._();

  factory ListRides200Response([void updates(ListRides200ResponseBuilder b)]) = _$ListRides200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListRides200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListRides200Response> get serializer => _$ListRides200ResponseSerializer();
}

class _$ListRides200ResponseSerializer implements PrimitiveSerializer<ListRides200Response> {
  @override
  final Iterable<Type> types = const [ListRides200Response, _$ListRides200Response];

  @override
  final String wireName = r'ListRides200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListRides200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(BuiltList, [FullType(RideInstance)]),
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
    ListRides200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ListRides200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(RideInstance)]),
          ) as BuiltList<RideInstance>?;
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
  ListRides200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListRides200ResponseBuilder();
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


