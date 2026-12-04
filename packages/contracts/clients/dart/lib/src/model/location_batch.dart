//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/location_sample.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'location_batch.g.dart';

/// LocationBatch
///
/// Properties:
/// * [deviceId] 
/// * [samples] 
@BuiltValue()
abstract class LocationBatch implements Built<LocationBatch, LocationBatchBuilder> {
  @BuiltValueField(wireName: r'device_id')
  String get deviceId;

  @BuiltValueField(wireName: r'samples')
  BuiltList<LocationSample> get samples;

  LocationBatch._();

  factory LocationBatch([void updates(LocationBatchBuilder b)]) = _$LocationBatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LocationBatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LocationBatch> get serializer => _$LocationBatchSerializer();
}

class _$LocationBatchSerializer implements PrimitiveSerializer<LocationBatch> {
  @override
  final Iterable<Type> types = const [LocationBatch, _$LocationBatch];

  @override
  final String wireName = r'LocationBatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LocationBatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'device_id';
    yield serializers.serialize(
      object.deviceId,
      specifiedType: const FullType(String),
    );
    yield r'samples';
    yield serializers.serialize(
      object.samples,
      specifiedType: const FullType(BuiltList, [FullType(LocationSample)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LocationBatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LocationBatchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'device_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.deviceId = valueDes;
          break;
        case r'samples':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(LocationSample)]),
          ) as BuiltList<LocationSample>;
          result.samples.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LocationBatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LocationBatchBuilder();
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


