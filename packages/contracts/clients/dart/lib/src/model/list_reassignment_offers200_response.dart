//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/reassignment_offer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'list_reassignment_offers200_response.g.dart';

/// ListReassignmentOffers200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class ListReassignmentOffers200Response implements SuccessEnvelope, Built<ListReassignmentOffers200Response, ListReassignmentOffers200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<ReassignmentOffer>? get data;

  ListReassignmentOffers200Response._();

  factory ListReassignmentOffers200Response([void updates(ListReassignmentOffers200ResponseBuilder b)]) = _$ListReassignmentOffers200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ListReassignmentOffers200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ListReassignmentOffers200Response> get serializer => _$ListReassignmentOffers200ResponseSerializer();
}

class _$ListReassignmentOffers200ResponseSerializer implements PrimitiveSerializer<ListReassignmentOffers200Response> {
  @override
  final Iterable<Type> types = const [ListReassignmentOffers200Response, _$ListReassignmentOffers200Response];

  @override
  final String wireName = r'ListReassignmentOffers200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ListReassignmentOffers200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(BuiltList, [FullType(ReassignmentOffer)]),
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
    ListReassignmentOffers200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ListReassignmentOffers200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ReassignmentOffer)]),
          ) as BuiltList<ReassignmentOffer>?;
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
  ListReassignmentOffers200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ListReassignmentOffers200ResponseBuilder();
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


