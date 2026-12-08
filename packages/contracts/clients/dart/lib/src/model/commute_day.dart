//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/weekday.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'commute_day.g.dart';

/// One commute day with its own pickup times (Task-3.12). Days not in a schedule are off.
///
/// Properties:
/// * [day] 
/// * [outboundTime] - Clock time in Asia/Karachi
/// * [returnTime] - Clock time in Asia/Karachi
@BuiltValue()
abstract class CommuteDay implements Built<CommuteDay, CommuteDayBuilder> {
  @BuiltValueField(wireName: r'day')
  Weekday get day;
  // enum dayEnum {  mon,  tue,  wed,  thu,  fri,  sat,  sun,  };

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'outbound_time')
  String get outboundTime;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'return_time')
  String? get returnTime;

  CommuteDay._();

  factory CommuteDay([void updates(CommuteDayBuilder b)]) = _$CommuteDay;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommuteDayBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommuteDay> get serializer => _$CommuteDaySerializer();
}

class _$CommuteDaySerializer implements PrimitiveSerializer<CommuteDay> {
  @override
  final Iterable<Type> types = const [CommuteDay, _$CommuteDay];

  @override
  final String wireName = r'CommuteDay';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommuteDay object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'day';
    yield serializers.serialize(
      object.day,
      specifiedType: const FullType(Weekday),
    );
    yield r'outbound_time';
    yield serializers.serialize(
      object.outboundTime,
      specifiedType: const FullType(String),
    );
    if (object.returnTime != null) {
      yield r'return_time';
      yield serializers.serialize(
        object.returnTime,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CommuteDay object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommuteDayBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'day':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Weekday),
          ) as Weekday;
          result.day = valueDes;
          break;
        case r'outbound_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.outboundTime = valueDes;
          break;
        case r'return_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.returnTime = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommuteDay deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommuteDayBuilder();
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


