//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/sos_tracking.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'track_sos200_response.g.dart';

/// TrackSos200Response
///
/// Properties:
/// * [success] 
/// * [meta] 
/// * [data] 
@BuiltValue()
abstract class TrackSos200Response implements SuccessEnvelope, Built<TrackSos200Response, TrackSos200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  SosTracking? get data;

  TrackSos200Response._();

  factory TrackSos200Response([void updates(TrackSos200ResponseBuilder b)]) = _$TrackSos200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TrackSos200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TrackSos200Response> get serializer => _$TrackSos200ResponseSerializer();
}

class _$TrackSos200ResponseSerializer implements PrimitiveSerializer<TrackSos200Response> {
  @override
  final Iterable<Type> types = const [TrackSos200Response, _$TrackSos200Response];

  @override
  final String wireName = r'TrackSos200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TrackSos200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType(SosTracking),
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
    TrackSos200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TrackSos200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SosTracking),
          ) as SosTracking?;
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
  TrackSos200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TrackSos200ResponseBuilder();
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


