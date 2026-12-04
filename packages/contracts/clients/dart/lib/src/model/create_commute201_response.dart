//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/commute.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_commute201_response.g.dart';

/// CreateCommute201Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class CreateCommute201Response implements SuccessEnvelope, Built<CreateCommute201Response, CreateCommute201ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  Commute? get data;

  CreateCommute201Response._();

  factory CreateCommute201Response([void updates(CreateCommute201ResponseBuilder b)]) = _$CreateCommute201Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateCommute201ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateCommute201Response> get serializer => _$CreateCommute201ResponseSerializer();
}

class _$CreateCommute201ResponseSerializer implements PrimitiveSerializer<CreateCommute201Response> {
  @override
  final Iterable<Type> types = const [CreateCommute201Response, _$CreateCommute201Response];

  @override
  final String wireName = r'CreateCommute201Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateCommute201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(Commute),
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
    CreateCommute201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CreateCommute201ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Commute),
          ) as Commute?;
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
  CreateCommute201Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateCommute201ResponseBuilder();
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


