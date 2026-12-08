//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'documents_submit.g.dart';

/// DocumentsSubmit
///
/// Properties:
/// * [cnicNumber] - 13 digits, dashes allowed
/// * [licenceNumber] 
/// * [documents] - Storage key per document kind, from createDocumentUploadUrl
@BuiltValue()
abstract class DocumentsSubmit implements Built<DocumentsSubmit, DocumentsSubmitBuilder> {
  /// 13 digits, dashes allowed
  @BuiltValueField(wireName: r'cnic_number')
  String get cnicNumber;

  @BuiltValueField(wireName: r'licence_number')
  String get licenceNumber;

  /// Storage key per document kind, from createDocumentUploadUrl
  @BuiltValueField(wireName: r'documents')
  BuiltMap<String, String> get documents;

  DocumentsSubmit._();

  factory DocumentsSubmit([void updates(DocumentsSubmitBuilder b)]) = _$DocumentsSubmit;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DocumentsSubmitBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DocumentsSubmit> get serializer => _$DocumentsSubmitSerializer();
}

class _$DocumentsSubmitSerializer implements PrimitiveSerializer<DocumentsSubmit> {
  @override
  final Iterable<Type> types = const [DocumentsSubmit, _$DocumentsSubmit];

  @override
  final String wireName = r'DocumentsSubmit';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DocumentsSubmit object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cnic_number';
    yield serializers.serialize(
      object.cnicNumber,
      specifiedType: const FullType(String),
    );
    yield r'licence_number';
    yield serializers.serialize(
      object.licenceNumber,
      specifiedType: const FullType(String),
    );
    yield r'documents';
    yield serializers.serialize(
      object.documents,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DocumentsSubmit object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DocumentsSubmitBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cnic_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cnicNumber = valueDes;
          break;
        case r'licence_number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.licenceNumber = valueDes;
          break;
        case r'documents':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.documents.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DocumentsSubmit deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DocumentsSubmitBuilder();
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


