//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/reassignment_offer.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'accept_reassignment_offer200_response.g.dart';

/// AcceptReassignmentOffer200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class AcceptReassignmentOffer200Response implements SuccessEnvelope, Built<AcceptReassignmentOffer200Response, AcceptReassignmentOffer200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  ReassignmentOffer? get data;

  AcceptReassignmentOffer200Response._();

  factory AcceptReassignmentOffer200Response([void updates(AcceptReassignmentOffer200ResponseBuilder b)]) = _$AcceptReassignmentOffer200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AcceptReassignmentOffer200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AcceptReassignmentOffer200Response> get serializer => _$AcceptReassignmentOffer200ResponseSerializer();
}

class _$AcceptReassignmentOffer200ResponseSerializer implements PrimitiveSerializer<AcceptReassignmentOffer200Response> {
  @override
  final Iterable<Type> types = const [AcceptReassignmentOffer200Response, _$AcceptReassignmentOffer200Response];

  @override
  final String wireName = r'AcceptReassignmentOffer200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AcceptReassignmentOffer200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(ReassignmentOffer),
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
    AcceptReassignmentOffer200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AcceptReassignmentOffer200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ReassignmentOffer),
          ) as ReassignmentOffer?;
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
  AcceptReassignmentOffer200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AcceptReassignmentOffer200ResponseBuilder();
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


