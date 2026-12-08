//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fare_bid.g.dart';

/// FareBid
///
/// Properties:
/// * [by] 
/// * [action] 
/// * [amountPkr] 
/// * [deviationPct] - Percent above (+) or below (-) the baseline
/// * [flagged] - More than 30% off the baseline
/// * [at] 
@BuiltValue()
abstract class FareBid implements Built<FareBid, FareBidBuilder> {
  @BuiltValueField(wireName: r'by')
  FareBidByEnum get by;
  // enum byEnum {  rider,  driver,  };

  @BuiltValueField(wireName: r'action')
  FareBidActionEnum get action;
  // enum actionEnum {  offer,  counter,  accept,  reject,  baseline,  };

  @BuiltValueField(wireName: r'amount_pkr')
  int? get amountPkr;

  /// Percent above (+) or below (-) the baseline
  @BuiltValueField(wireName: r'deviation_pct')
  double? get deviationPct;

  /// More than 30% off the baseline
  @BuiltValueField(wireName: r'flagged')
  bool get flagged;

  @BuiltValueField(wireName: r'at')
  DateTime get at;

  FareBid._();

  factory FareBid([void updates(FareBidBuilder b)]) = _$FareBid;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FareBidBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FareBid> get serializer => _$FareBidSerializer();
}

class _$FareBidSerializer implements PrimitiveSerializer<FareBid> {
  @override
  final Iterable<Type> types = const [FareBid, _$FareBid];

  @override
  final String wireName = r'FareBid';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FareBid object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'by';
    yield serializers.serialize(
      object.by,
      specifiedType: const FullType(FareBidByEnum),
    );
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(FareBidActionEnum),
    );
    if (object.amountPkr != null) {
      yield r'amount_pkr';
      yield serializers.serialize(
        object.amountPkr,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.deviationPct != null) {
      yield r'deviation_pct';
      yield serializers.serialize(
        object.deviationPct,
        specifiedType: const FullType.nullable(double),
      );
    }
    yield r'flagged';
    yield serializers.serialize(
      object.flagged,
      specifiedType: const FullType(bool),
    );
    yield r'at';
    yield serializers.serialize(
      object.at,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FareBid object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FareBidBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FareBidByEnum),
          ) as FareBidByEnum;
          result.by = valueDes;
          break;
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FareBidActionEnum),
          ) as FareBidActionEnum;
          result.action = valueDes;
          break;
        case r'amount_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.amountPkr = valueDes;
          break;
        case r'deviation_pct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(double),
          ) as double?;
          if (valueDes == null) continue;
          result.deviationPct = valueDes;
          break;
        case r'flagged':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.flagged = valueDes;
          break;
        case r'at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.at = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FareBid deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FareBidBuilder();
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


class FareBidByEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'rider')
  static const FareBidByEnum rider = _$fareBidByEnum_rider;
  @BuiltValueEnumConst(wireName: r'driver')
  static const FareBidByEnum driver = _$fareBidByEnum_driver;

  static Serializer<FareBidByEnum> get serializer => _$fareBidByEnumSerializer;

  const FareBidByEnum._(String name): super(name);

  static BuiltSet<FareBidByEnum> get values => _$fareBidByEnumValues;
  static FareBidByEnum valueOf(String name) => _$fareBidByEnumValueOf(name);
}

class FareBidActionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'offer')
  static const FareBidActionEnum offer = _$fareBidActionEnum_offer;
  @BuiltValueEnumConst(wireName: r'counter')
  static const FareBidActionEnum counter = _$fareBidActionEnum_counter;
  @BuiltValueEnumConst(wireName: r'accept')
  static const FareBidActionEnum accept = _$fareBidActionEnum_accept;
  @BuiltValueEnumConst(wireName: r'reject')
  static const FareBidActionEnum reject = _$fareBidActionEnum_reject;
  @BuiltValueEnumConst(wireName: r'baseline')
  static const FareBidActionEnum baseline = _$fareBidActionEnum_baseline;

  static Serializer<FareBidActionEnum> get serializer => _$fareBidActionEnumSerializer;

  const FareBidActionEnum._(String name): super(name);

  static BuiltSet<FareBidActionEnum> get values => _$fareBidActionEnumValues;
  static FareBidActionEnum valueOf(String name) => _$fareBidActionEnumValueOf(name);
}

