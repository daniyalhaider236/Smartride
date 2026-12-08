//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fare_action_input.g.dart';

/// FareActionInput
///
/// Properties:
/// * [amountPkr] - Required for offer and counter
@BuiltValue()
abstract class FareActionInput implements Built<FareActionInput, FareActionInputBuilder> {
  /// Required for offer and counter
  @BuiltValueField(wireName: r'amount_pkr')
  int? get amountPkr;

  FareActionInput._();

  factory FareActionInput([void updates(FareActionInputBuilder b)]) = _$FareActionInput;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FareActionInputBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FareActionInput> get serializer => _$FareActionInputSerializer();
}

class _$FareActionInputSerializer implements PrimitiveSerializer<FareActionInput> {
  @override
  final Iterable<Type> types = const [FareActionInput, _$FareActionInput];

  @override
  final String wireName = r'FareActionInput';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FareActionInput object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.amountPkr != null) {
      yield r'amount_pkr';
      yield serializers.serialize(
        object.amountPkr,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FareActionInput object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FareActionInputBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amount_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.amountPkr = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FareActionInput deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FareActionInputBuilder();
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


