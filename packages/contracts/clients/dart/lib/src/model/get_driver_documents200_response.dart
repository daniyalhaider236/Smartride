//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/driver_verification.dart';
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'get_driver_documents200_response.g.dart';

/// GetDriverDocuments200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class GetDriverDocuments200Response implements SuccessEnvelope, Built<GetDriverDocuments200Response, GetDriverDocuments200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  DriverVerification? get data;

  GetDriverDocuments200Response._();

  factory GetDriverDocuments200Response([void updates(GetDriverDocuments200ResponseBuilder b)]) = _$GetDriverDocuments200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GetDriverDocuments200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GetDriverDocuments200Response> get serializer => _$GetDriverDocuments200ResponseSerializer();
}

class _$GetDriverDocuments200ResponseSerializer implements PrimitiveSerializer<GetDriverDocuments200Response> {
  @override
  final Iterable<Type> types = const [GetDriverDocuments200Response, _$GetDriverDocuments200Response];

  @override
  final String wireName = r'GetDriverDocuments200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GetDriverDocuments200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(DriverVerification),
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
    GetDriverDocuments200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GetDriverDocuments200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DriverVerification),
          ) as DriverVerification?;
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
  GetDriverDocuments200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GetDriverDocuments200ResponseBuilder();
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


