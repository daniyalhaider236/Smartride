//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/fare_bid.dart';
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fare_session.g.dart';

/// FareSession
///
/// Properties:
/// * [id] 
/// * [rideId] 
/// * [tripId] 
/// * [role] - The caller's side
/// * [with_] - First name of the other side
/// * [serviceDate] 
/// * [leg] 
/// * [pickupTime] - Clock time in Asia/Karachi
/// * [distanceKm] 
/// * [fuelPrice] - PKR per litre used for the baseline
/// * [fuelCostPkr] - Base fuel cost of the rider's stretch
/// * [fairLowPkr] 
/// * [fairHighPkr] 
/// * [marketFairPkr] - Baseline; the midpoint of the fair range
/// * [status] 
/// * [agreedPkr] 
/// * [turn] - Who acts next; null once closed
/// * [bids] 
@BuiltValue()
abstract class FareSession implements Built<FareSession, FareSessionBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'ride_id')
  String get rideId;

  @BuiltValueField(wireName: r'trip_id')
  String get tripId;

  /// The caller's side
  @BuiltValueField(wireName: r'role')
  FareSessionRoleEnum get role;
  // enum roleEnum {  rider,  driver,  };

  /// First name of the other side
  @BuiltValueField(wireName: r'with')
  String get with_;

  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'leg')
  Leg get leg;
  // enum legEnum {  outbound,  return,  };

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'pickup_time')
  String get pickupTime;

  @BuiltValueField(wireName: r'distance_km')
  double get distanceKm;

  /// PKR per litre used for the baseline
  @BuiltValueField(wireName: r'fuel_price')
  double get fuelPrice;

  /// Base fuel cost of the rider's stretch
  @BuiltValueField(wireName: r'fuel_cost_pkr')
  int get fuelCostPkr;

  @BuiltValueField(wireName: r'fair_low_pkr')
  int get fairLowPkr;

  @BuiltValueField(wireName: r'fair_high_pkr')
  int get fairHighPkr;

  /// Baseline; the midpoint of the fair range
  @BuiltValueField(wireName: r'market_fair_pkr')
  int get marketFairPkr;

  @BuiltValueField(wireName: r'status')
  FareSessionStatusEnum get status;
  // enum statusEnum {  open,  agreed,  rejected,  };

  @BuiltValueField(wireName: r'agreed_pkr')
  int? get agreedPkr;

  /// Who acts next; null once closed
  @BuiltValueField(wireName: r'turn')
  FareSessionTurnEnum? get turn;
  // enum turnEnum {  rider,  driver,  };

  @BuiltValueField(wireName: r'bids')
  BuiltList<FareBid> get bids;

  FareSession._();

  factory FareSession([void updates(FareSessionBuilder b)]) = _$FareSession;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FareSessionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FareSession> get serializer => _$FareSessionSerializer();
}

class _$FareSessionSerializer implements PrimitiveSerializer<FareSession> {
  @override
  final Iterable<Type> types = const [FareSession, _$FareSession];

  @override
  final String wireName = r'FareSession';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FareSession object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'ride_id';
    yield serializers.serialize(
      object.rideId,
      specifiedType: const FullType(String),
    );
    yield r'trip_id';
    yield serializers.serialize(
      object.tripId,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(FareSessionRoleEnum),
    );
    yield r'with';
    yield serializers.serialize(
      object.with_,
      specifiedType: const FullType(String),
    );
    yield r'service_date';
    yield serializers.serialize(
      object.serviceDate,
      specifiedType: const FullType(Date),
    );
    yield r'leg';
    yield serializers.serialize(
      object.leg,
      specifiedType: const FullType(Leg),
    );
    yield r'pickup_time';
    yield serializers.serialize(
      object.pickupTime,
      specifiedType: const FullType(String),
    );
    yield r'distance_km';
    yield serializers.serialize(
      object.distanceKm,
      specifiedType: const FullType(double),
    );
    yield r'fuel_price';
    yield serializers.serialize(
      object.fuelPrice,
      specifiedType: const FullType(double),
    );
    yield r'fuel_cost_pkr';
    yield serializers.serialize(
      object.fuelCostPkr,
      specifiedType: const FullType(int),
    );
    yield r'fair_low_pkr';
    yield serializers.serialize(
      object.fairLowPkr,
      specifiedType: const FullType(int),
    );
    yield r'fair_high_pkr';
    yield serializers.serialize(
      object.fairHighPkr,
      specifiedType: const FullType(int),
    );
    yield r'market_fair_pkr';
    yield serializers.serialize(
      object.marketFairPkr,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(FareSessionStatusEnum),
    );
    if (object.agreedPkr != null) {
      yield r'agreed_pkr';
      yield serializers.serialize(
        object.agreedPkr,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.turn != null) {
      yield r'turn';
      yield serializers.serialize(
        object.turn,
        specifiedType: const FullType.nullable(FareSessionTurnEnum),
      );
    }
    yield r'bids';
    yield serializers.serialize(
      object.bids,
      specifiedType: const FullType(BuiltList, [FullType(FareBid)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FareSession object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FareSessionBuilder result,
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
        case r'ride_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.rideId = valueDes;
          break;
        case r'trip_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.tripId = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FareSessionRoleEnum),
          ) as FareSessionRoleEnum;
          result.role = valueDes;
          break;
        case r'with':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.with_ = valueDes;
          break;
        case r'service_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.serviceDate = valueDes;
          break;
        case r'leg':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Leg),
          ) as Leg;
          result.leg = valueDes;
          break;
        case r'pickup_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pickupTime = valueDes;
          break;
        case r'distance_km':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.distanceKm = valueDes;
          break;
        case r'fuel_price':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.fuelPrice = valueDes;
          break;
        case r'fuel_cost_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fuelCostPkr = valueDes;
          break;
        case r'fair_low_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fairLowPkr = valueDes;
          break;
        case r'fair_high_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fairHighPkr = valueDes;
          break;
        case r'market_fair_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.marketFairPkr = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FareSessionStatusEnum),
          ) as FareSessionStatusEnum;
          result.status = valueDes;
          break;
        case r'agreed_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.agreedPkr = valueDes;
          break;
        case r'turn':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FareSessionTurnEnum),
          ) as FareSessionTurnEnum?;
          if (valueDes == null) continue;
          result.turn = valueDes;
          break;
        case r'bids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(FareBid)]),
          ) as BuiltList<FareBid>;
          result.bids.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FareSession deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FareSessionBuilder();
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


/// The caller's side
class FareSessionRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'rider')
  static const FareSessionRoleEnum rider = _$fareSessionRoleEnum_rider;
  @BuiltValueEnumConst(wireName: r'driver')
  static const FareSessionRoleEnum driver = _$fareSessionRoleEnum_driver;

  static Serializer<FareSessionRoleEnum> get serializer => _$fareSessionRoleEnumSerializer;

  const FareSessionRoleEnum._(String name): super(name);

  static BuiltSet<FareSessionRoleEnum> get values => _$fareSessionRoleEnumValues;
  static FareSessionRoleEnum valueOf(String name) => _$fareSessionRoleEnumValueOf(name);
}

class FareSessionStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'open')
  static const FareSessionStatusEnum open = _$fareSessionStatusEnum_open;
  @BuiltValueEnumConst(wireName: r'agreed')
  static const FareSessionStatusEnum agreed = _$fareSessionStatusEnum_agreed;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const FareSessionStatusEnum rejected = _$fareSessionStatusEnum_rejected;

  static Serializer<FareSessionStatusEnum> get serializer => _$fareSessionStatusEnumSerializer;

  const FareSessionStatusEnum._(String name): super(name);

  static BuiltSet<FareSessionStatusEnum> get values => _$fareSessionStatusEnumValues;
  static FareSessionStatusEnum valueOf(String name) => _$fareSessionStatusEnumValueOf(name);
}

/// Who acts next; null once closed
class FareSessionTurnEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'rider')
  static const FareSessionTurnEnum rider = _$fareSessionTurnEnum_rider;
  @BuiltValueEnumConst(wireName: r'driver')
  static const FareSessionTurnEnum driver = _$fareSessionTurnEnum_driver;

  static Serializer<FareSessionTurnEnum> get serializer => _$fareSessionTurnEnumSerializer;

  const FareSessionTurnEnum._(String name): super(name);

  static BuiltSet<FareSessionTurnEnum> get values => _$fareSessionTurnEnumValues;
  static FareSessionTurnEnum valueOf(String name) => _$fareSessionTurnEnumValueOf(name);
}

