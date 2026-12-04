//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/commute.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_commutes200_response.g.dart';

/// ListCommutes200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class ListCommutes200Response implements SuccessEnvelope, Built<ListCommutes200Response, ListCommutes200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<Commute>? get data;

  ListCommutes200Response._();

  factory ListCommutes200Response([void updates(ListCommutes200ResponseBuilder b)]) = _$ListCommutes200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListCommutes200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListCommutes200Response> get serializer => _$ListCommutes200ResponseSerializer();
}

class _$ListCommutes200ResponseSerializer implements PrimitiveSerializer<ListCommutes200Response> {
  @override
  final Iterable<Type> types = const [ListCommutes200Response, _$ListCommutes200Response];

  @override
  final String wireName = r'ListCommutes200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListCommutes200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(BuiltList, [FullType(Commute)]),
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
    ListCommutes200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ListCommutes200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Commute)]),
          ) as BuiltList<Commute>?;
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
  ListCommutes200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListCommutes200ResponseBuilder();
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


