//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/wallet_entry.dart';
import 'package:smartride_api/src/model/weekly_settlement.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wallet.g.dart';

/// Wallet
///
/// Properties:
/// * [role] 
/// * [escrowBalancePkr] - Rider negative = still owes; driver positive = still due
/// * [entries] 
/// * [settlements] 
@BuiltValue()
abstract class Wallet implements Built<Wallet, WalletBuilder> {
  @BuiltValueField(wireName: r'role')
  WalletRoleEnum get role;
  // enum roleEnum {  rider,  driver,  };

  /// Rider negative = still owes; driver positive = still due
  @BuiltValueField(wireName: r'escrow_balance_pkr')
  int get escrowBalancePkr;

  @BuiltValueField(wireName: r'entries')
  BuiltList<WalletEntry> get entries;

  @BuiltValueField(wireName: r'settlements')
  BuiltList<WeeklySettlement> get settlements;

  Wallet._();

  factory Wallet([void updates(WalletBuilder b)]) = _$Wallet;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WalletBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Wallet> get serializer => _$WalletSerializer();
}

class _$WalletSerializer implements PrimitiveSerializer<Wallet> {
  @override
  final Iterable<Type> types = const [Wallet, _$Wallet];

  @override
  final String wireName = r'Wallet';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Wallet object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(WalletRoleEnum),
    );
    yield r'escrow_balance_pkr';
    yield serializers.serialize(
      object.escrowBalancePkr,
      specifiedType: const FullType(int),
    );
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(WalletEntry)]),
    );
    yield r'settlements';
    yield serializers.serialize(
      object.settlements,
      specifiedType: const FullType(BuiltList, [FullType(WeeklySettlement)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Wallet object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WalletBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(WalletRoleEnum),
          ) as WalletRoleEnum;
          result.role = valueDes;
          break;
        case r'escrow_balance_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.escrowBalancePkr = valueDes;
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(WalletEntry)]),
          ) as BuiltList<WalletEntry>;
          result.entries.replace(valueDes);
          break;
        case r'settlements':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(WeeklySettlement)]),
          ) as BuiltList<WeeklySettlement>;
          result.settlements.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Wallet deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WalletBuilder();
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


class WalletRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'rider')
  static const WalletRoleEnum rider = _$walletRoleEnum_rider;
  @BuiltValueEnumConst(wireName: r'driver')
  static const WalletRoleEnum driver = _$walletRoleEnum_driver;

  static Serializer<WalletRoleEnum> get serializer => _$walletRoleEnumSerializer;

  const WalletRoleEnum._(String name): super(name);

  static BuiltSet<WalletRoleEnum> get values => _$walletRoleEnumValues;
  static WalletRoleEnum valueOf(String name) => _$walletRoleEnumValueOf(name);
}

