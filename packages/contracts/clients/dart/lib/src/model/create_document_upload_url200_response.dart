//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/document_upload.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_document_upload_url200_response.g.dart';

/// CreateDocumentUploadUrl200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class CreateDocumentUploadUrl200Response implements SuccessEnvelope, Built<CreateDocumentUploadUrl200Response, CreateDocumentUploadUrl200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  DocumentUpload? get data;

  CreateDocumentUploadUrl200Response._();

  factory CreateDocumentUploadUrl200Response([void updates(CreateDocumentUploadUrl200ResponseBuilder b)]) = _$CreateDocumentUploadUrl200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateDocumentUploadUrl200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateDocumentUploadUrl200Response> get serializer => _$CreateDocumentUploadUrl200ResponseSerializer();
}

class _$CreateDocumentUploadUrl200ResponseSerializer implements PrimitiveSerializer<CreateDocumentUploadUrl200Response> {
  @override
  final Iterable<Type> types = const [CreateDocumentUploadUrl200Response, _$CreateDocumentUploadUrl200Response];

  @override
  final String wireName = r'CreateDocumentUploadUrl200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateDocumentUploadUrl200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(DocumentUpload),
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
    CreateDocumentUploadUrl200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CreateDocumentUploadUrl200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DocumentUpload),
          ) as DocumentUpload?;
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
  CreateDocumentUploadUrl200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateDocumentUploadUrl200ResponseBuilder();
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


