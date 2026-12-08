//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'weekly_settlement.g.dart';

/// WeeklySettlement
///
/// Properties:
/// * [id] 
/// * [weekStart] - Monday of the week
/// * [with_] 
/// * [amountPkr] 
/// * [rides] 
/// * [status] 
/// * [settledAt] 
@BuiltValue()
abstract class WeeklySettlement implements Built<WeeklySettlement, WeeklySettlementBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Monday of the week
  @BuiltValueField(wireName: r'week_start')
  Date get weekStart;

  @BuiltValueField(wireName: r'with')
  String get with_;

  @BuiltValueField(wireName: r'amount_pkr')
  int get amountPkr;

  @BuiltValueField(wireName: r'rides')
  int get rides;

  @BuiltValueField(wireName: r'status')
  WeeklySettlementStatusEnum get status;
  // enum statusEnum {  open,  settled,  };

  @BuiltValueField(wireName: r'settled_at')
  DateTime? get settledAt;

  WeeklySettlement._();

  factory WeeklySettlement([void updates(WeeklySettlementBuilder b)]) = _$WeeklySettlement;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WeeklySettlementBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WeeklySettlement> get serializer => _$WeeklySettlementSerializer();
}

class _$WeeklySettlementSerializer implements PrimitiveSerializer<WeeklySettlement> {
  @override
  final Iterable<Type> types = const [WeeklySettlement, _$WeeklySettlement];

  @override
  final String wireName = r'WeeklySettlement';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WeeklySettlement object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'week_start';
    yield serializers.serialize(
      object.weekStart,
      specifiedType: const FullType(Date),
    );
    yield r'with';
    yield serializers.serialize(
      object.with_,
      specifiedType: const FullType(String),
    );
    yield r'amount_pkr';
    yield serializers.serialize(
      object.amountPkr,
      specifiedType: const FullType(int),
    );
    yield r'rides';
    yield serializers.serialize(
      object.rides,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(WeeklySettlementStatusEnum),
    );
    if (object.settledAt != null) {
      yield r'settled_at';
      yield serializers.serialize(
        object.settledAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    WeeklySettlement object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WeeklySettlementBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'week_start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.weekStart = valueDes;
          break;
        case r'with':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.with_ = valueDes;
          break;
        case r'amount_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountPkr = valueDes;
          break;
        case r'rides':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.rides = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WeeklySettlementStatusEnum),
          ) as WeeklySettlementStatusEnum;
          result.status = valueDes;
          break;
        case r'settled_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.settledAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WeeklySettlement deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WeeklySettlementBuilder();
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


class WeeklySettlementStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'open')
  static const WeeklySettlementStatusEnum open = _$weeklySettlementStatusEnum_open;
  @BuiltValueEnumConst(wireName: r'settled')
  static const WeeklySettlementStatusEnum settled = _$weeklySettlementStatusEnum_settled;

  static Serializer<WeeklySettlementStatusEnum> get serializer => _$weeklySettlementStatusEnumSerializer;

  const WeeklySettlementStatusEnum._(String name): super(name);

  static BuiltSet<WeeklySettlementStatusEnum> get values => _$weeklySettlementStatusEnumValues;
  static WeeklySettlementStatusEnum valueOf(String name) => _$weeklySettlementStatusEnumValueOf(name);
}

