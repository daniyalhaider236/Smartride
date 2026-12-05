//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'simulate_request.g.dart';

/// SimulateRequest
///
/// Properties:
/// * [durationS] 
@BuiltValue()
abstract class SimulateRequest implements Built<SimulateRequest, SimulateRequestBuilder> {
  @BuiltValueField(wireName: r'duration_s')
  int? get durationS;

  SimulateRequest._();

  factory SimulateRequest([void updates(SimulateRequestBuilder b)]) = _$SimulateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SimulateRequestBuilder b) => b
      ..durationS = 90;

  @BuiltValueSerializer(custom: true)
  static Serializer<SimulateRequest> get serializer => _$SimulateRequestSerializer();
}

class _$SimulateRequestSerializer implements PrimitiveSerializer<SimulateRequest> {
  @override
  final Iterable<Type> types = const [SimulateRequest, _$SimulateRequest];

  @override
  final String wireName = r'SimulateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SimulateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.durationS != null) {
      yield r'duration_s';
      yield serializers.serialize(
        object.durationS,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SimulateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SimulateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'duration_s':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.durationS = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SimulateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SimulateRequestBuilder();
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


