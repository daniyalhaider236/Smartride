//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/document_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'document_upload_request.g.dart';

/// DocumentUploadRequest
///
/// Properties:
/// * [kind] 
/// * [contentType] 
@BuiltValue()
abstract class DocumentUploadRequest implements Built<DocumentUploadRequest, DocumentUploadRequestBuilder> {
  @BuiltValueField(wireName: r'kind')
  DocumentKind get kind;
  // enum kindEnum {  cnic_front,  cnic_back,  licence,  vehicle_registration,  };

  @BuiltValueField(wireName: r'content_type')
  DocumentUploadRequestContentTypeEnum get contentType;
  // enum contentTypeEnum {  image/jpeg,  image/png,  image/webp,  application/pdf,  };

  DocumentUploadRequest._();

  factory DocumentUploadRequest([void updates(DocumentUploadRequestBuilder b)]) = _$DocumentUploadRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DocumentUploadRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DocumentUploadRequest> get serializer => _$DocumentUploadRequestSerializer();
}

class _$DocumentUploadRequestSerializer implements PrimitiveSerializer<DocumentUploadRequest> {
  @override
  final Iterable<Type> types = const [DocumentUploadRequest, _$DocumentUploadRequest];

  @override
  final String wireName = r'DocumentUploadRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DocumentUploadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(DocumentKind),
    );
    yield r'content_type';
    yield serializers.serialize(
      object.contentType,
      specifiedType: const FullType(DocumentUploadRequestContentTypeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DocumentUploadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DocumentUploadRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DocumentKind),
          ) as DocumentKind;
          result.kind = valueDes;
          break;
        case r'content_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DocumentUploadRequestContentTypeEnum),
          ) as DocumentUploadRequestContentTypeEnum;
          result.contentType = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DocumentUploadRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DocumentUploadRequestBuilder();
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


class DocumentUploadRequestContentTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'image/jpeg')
  static const DocumentUploadRequestContentTypeEnum imageSlashJpeg = _$documentUploadRequestContentTypeEnum_imageSlashJpeg;
  @BuiltValueEnumConst(wireName: r'image/png')
  static const DocumentUploadRequestContentTypeEnum imageSlashPng = _$documentUploadRequestContentTypeEnum_imageSlashPng;
  @BuiltValueEnumConst(wireName: r'image/webp')
  static const DocumentUploadRequestContentTypeEnum imageSlashWebp = _$documentUploadRequestContentTypeEnum_imageSlashWebp;
  @BuiltValueEnumConst(wireName: r'application/pdf')
  static const DocumentUploadRequestContentTypeEnum applicationSlashPdf = _$documentUploadRequestContentTypeEnum_applicationSlashPdf;

  static Serializer<DocumentUploadRequestContentTypeEnum> get serializer => _$documentUploadRequestContentTypeEnumSerializer;

  const DocumentUploadRequestContentTypeEnum._(String name): super(name);

  static BuiltSet<DocumentUploadRequestContentTypeEnum> get values => _$documentUploadRequestContentTypeEnumValues;
  static DocumentUploadRequestContentTypeEnum valueOf(String name) => _$documentUploadRequestContentTypeEnumValueOf(name);
}

