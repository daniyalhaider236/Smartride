//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'time_window.g.dart';

/// TimeWindow
///
/// Properties:
/// * [start] - Clock time in Asia/Karachi
/// * [end] - Clock time in Asia/Karachi
@BuiltValue()
abstract class TimeWindow implements Built<TimeWindow, TimeWindowBuilder> {
  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'start')
  String get start;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'end')
  String get end;

  TimeWindow._();

  factory TimeWindow([void updates(TimeWindowBuilder b)]) = _$TimeWindow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TimeWindowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TimeWindow> get serializer => _$TimeWindowSerializer();
}

class _$TimeWindowSerializer implements PrimitiveSerializer<TimeWindow> {
  @override
  final Iterable<Type> types = const [TimeWindow, _$TimeWindow];

  @override
  final String wireName = r'TimeWindow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TimeWindow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(String),
    );
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TimeWindow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TimeWindowBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.end = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TimeWindow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TimeWindowBuilder();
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


