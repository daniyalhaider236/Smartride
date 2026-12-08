//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'document_upload.g.dart';

/// DocumentUpload
///
/// Properties:
/// * [key] 
/// * [uploadUrl] - Pre-signed PUT URL; relative to the API base in development
/// * [expiresAt] 
/// * [maxBytes] 
@BuiltValue()
abstract class DocumentUpload implements Built<DocumentUpload, DocumentUploadBuilder> {
  @BuiltValueField(wireName: r'key')
  String get key;

  /// Pre-signed PUT URL; relative to the API base in development
  @BuiltValueField(wireName: r'upload_url')
  String get uploadUrl;

  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'max_bytes')
  int get maxBytes;

  DocumentUpload._();

  factory DocumentUpload([void updates(DocumentUploadBuilder b)]) = _$DocumentUpload;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DocumentUploadBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DocumentUpload> get serializer => _$DocumentUploadSerializer();
}

class _$DocumentUploadSerializer implements PrimitiveSerializer<DocumentUpload> {
  @override
  final Iterable<Type> types = const [DocumentUpload, _$DocumentUpload];

  @override
  final String wireName = r'DocumentUpload';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DocumentUpload object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'key';
    yield serializers.serialize(
      object.key,
      specifiedType: const FullType(String),
    );
    yield r'upload_url';
    yield serializers.serialize(
      object.uploadUrl,
      specifiedType: const FullType(String),
    );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'max_bytes';
    yield serializers.serialize(
      object.maxBytes,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DocumentUpload object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DocumentUploadBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.key = valueDes;
          break;
        case r'upload_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uploadUrl = valueDes;
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        case r'max_bytes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxBytes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DocumentUpload deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DocumentUploadBuilder();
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


