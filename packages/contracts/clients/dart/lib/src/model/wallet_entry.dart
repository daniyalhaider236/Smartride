//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wallet_entry.g.dart';

/// WalletEntry
///
/// Properties:
/// * [entry] 
/// * [amountPkr] - Signed; a rider's hold is negative
/// * [weekStart] 
/// * [at] 
@BuiltValue()
abstract class WalletEntry implements Built<WalletEntry, WalletEntryBuilder> {
  @BuiltValueField(wireName: r'entry')
  WalletEntryEntryEnum get entry;
  // enum entryEnum {  escrow_hold,  escrow_credit,  cash_settled,  };

  /// Signed; a rider's hold is negative
  @BuiltValueField(wireName: r'amount_pkr')
  int get amountPkr;

  @BuiltValueField(wireName: r'week_start')
  Date get weekStart;

  @BuiltValueField(wireName: r'at')
  DateTime get at;

  WalletEntry._();

  factory WalletEntry([void updates(WalletEntryBuilder b)]) = _$WalletEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WalletEntryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WalletEntry> get serializer => _$WalletEntrySerializer();
}

class _$WalletEntrySerializer implements PrimitiveSerializer<WalletEntry> {
  @override
  final Iterable<Type> types = const [WalletEntry, _$WalletEntry];

  @override
  final String wireName = r'WalletEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WalletEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'entry';
    yield serializers.serialize(
      object.entry,
      specifiedType: const FullType(WalletEntryEntryEnum),
    );
    yield r'amount_pkr';
    yield serializers.serialize(
      object.amountPkr,
      specifiedType: const FullType(int),
    );
    yield r'week_start';
    yield serializers.serialize(
      object.weekStart,
      specifiedType: const FullType(Date),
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
    WalletEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WalletEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'entry':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WalletEntryEntryEnum),
          ) as WalletEntryEntryEnum;
          result.entry = valueDes;
          break;
        case r'amount_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountPkr = valueDes;
          break;
        case r'week_start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.weekStart = valueDes;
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
  WalletEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WalletEntryBuilder();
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


class WalletEntryEntryEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'escrow_hold')
  static const WalletEntryEntryEnum escrowHold = _$walletEntryEntryEnum_escrowHold;
  @BuiltValueEnumConst(wireName: r'escrow_credit')
  static const WalletEntryEntryEnum escrowCredit = _$walletEntryEntryEnum_escrowCredit;
  @BuiltValueEnumConst(wireName: r'cash_settled')
  static const WalletEntryEntryEnum cashSettled = _$walletEntryEntryEnum_cashSettled;

  static Serializer<WalletEntryEntryEnum> get serializer => _$walletEntryEntryEnumSerializer;

  const WalletEntryEntryEnum._(String name): super(name);

  static BuiltSet<WalletEntryEntryEnum> get values => _$walletEntryEntryEnumValues;
  static WalletEntryEntryEnum valueOf(String name) => _$walletEntryEntryEnumValueOf(name);
}

