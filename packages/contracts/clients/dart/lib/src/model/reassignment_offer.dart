//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reassignment_offer.g.dart';

/// ReassignmentOffer
///
/// Properties:
/// * [id] 
/// * [tripId] 
/// * [tier] 
/// * [leg] 
/// * [serviceDate] 
/// * [pickupTime] - Clock time in Asia/Karachi
/// * [riders] 
/// * [distanceKm] - From the driver's start to the first pickup
/// * [status] 
/// * [eta] - Estimated pickup; returned on accept
@BuiltValue()
abstract class ReassignmentOffer implements Built<ReassignmentOffer, ReassignmentOfferBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'trip_id')
  String get tripId;

  @BuiltValueField(wireName: r'tier')
  ReassignmentOfferTierEnum get tier;
  // enum tierEnum {  backup,  surge,  };

  @BuiltValueField(wireName: r'leg')
  Leg get leg;
  // enum legEnum {  outbound,  return,  };

  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'pickup_time')
  String get pickupTime;

  @BuiltValueField(wireName: r'riders')
  int get riders;

  /// From the driver's start to the first pickup
  @BuiltValueField(wireName: r'distance_km')
  double get distanceKm;

  @BuiltValueField(wireName: r'status')
  ReassignmentOfferStatusEnum get status;
  // enum statusEnum {  open,  accepted,  declined,  withdrawn,  };

  /// Estimated pickup; returned on accept
  @BuiltValueField(wireName: r'eta')
  DateTime? get eta;

  ReassignmentOffer._();

  factory ReassignmentOffer([void updates(ReassignmentOfferBuilder b)]) = _$ReassignmentOffer;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReassignmentOfferBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReassignmentOffer> get serializer => _$ReassignmentOfferSerializer();
}

class _$ReassignmentOfferSerializer implements PrimitiveSerializer<ReassignmentOffer> {
  @override
  final Iterable<Type> types = const [ReassignmentOffer, _$ReassignmentOffer];

  @override
  final String wireName = r'ReassignmentOffer';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReassignmentOffer object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'trip_id';
    yield serializers.serialize(
      object.tripId,
      specifiedType: const FullType(String),
    );
    yield r'tier';
    yield serializers.serialize(
      object.tier,
      specifiedType: const FullType(ReassignmentOfferTierEnum),
    );
    yield r'leg';
    yield serializers.serialize(
      object.leg,
      specifiedType: const FullType(Leg),
    );
    yield r'service_date';
    yield serializers.serialize(
      object.serviceDate,
      specifiedType: const FullType(Date),
    );
    yield r'pickup_time';
    yield serializers.serialize(
      object.pickupTime,
      specifiedType: const FullType(String),
    );
    yield r'riders';
    yield serializers.serialize(
      object.riders,
      specifiedType: const FullType(int),
    );
    yield r'distance_km';
    yield serializers.serialize(
      object.distanceKm,
      specifiedType: const FullType(double),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(ReassignmentOfferStatusEnum),
    );
    if (object.eta != null) {
      yield r'eta';
      yield serializers.serialize(
        object.eta,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ReassignmentOffer object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReassignmentOfferBuilder result,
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
        case r'trip_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.tripId = valueDes;
          break;
        case r'tier':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReassignmentOfferTierEnum),
          ) as ReassignmentOfferTierEnum;
          result.tier = valueDes;
          break;
        case r'leg':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Leg),
          ) as Leg;
          result.leg = valueDes;
          break;
        case r'service_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.serviceDate = valueDes;
          break;
        case r'pickup_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pickupTime = valueDes;
          break;
        case r'riders':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.riders = valueDes;
          break;
        case r'distance_km':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(double),
          ) as double;
          result.distanceKm = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReassignmentOfferStatusEnum),
          ) as ReassignmentOfferStatusEnum;
          result.status = valueDes;
          break;
        case r'eta':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.eta = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReassignmentOffer deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReassignmentOfferBuilder();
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


class ReassignmentOfferTierEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'backup')
  static const ReassignmentOfferTierEnum backup = _$reassignmentOfferTierEnum_backup;
  @BuiltValueEnumConst(wireName: r'surge')
  static const ReassignmentOfferTierEnum surge = _$reassignmentOfferTierEnum_surge;

  static Serializer<ReassignmentOfferTierEnum> get serializer => _$reassignmentOfferTierEnumSerializer;

  const ReassignmentOfferTierEnum._(String name): super(name);

  static BuiltSet<ReassignmentOfferTierEnum> get values => _$reassignmentOfferTierEnumValues;
  static ReassignmentOfferTierEnum valueOf(String name) => _$reassignmentOfferTierEnumValueOf(name);
}

class ReassignmentOfferStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'open')
  static const ReassignmentOfferStatusEnum open = _$reassignmentOfferStatusEnum_open;
  @BuiltValueEnumConst(wireName: r'accepted')
  static const ReassignmentOfferStatusEnum accepted = _$reassignmentOfferStatusEnum_accepted;
  @BuiltValueEnumConst(wireName: r'declined')
  static const ReassignmentOfferStatusEnum declined = _$reassignmentOfferStatusEnum_declined;
  @BuiltValueEnumConst(wireName: r'withdrawn')
  static const ReassignmentOfferStatusEnum withdrawn = _$reassignmentOfferStatusEnum_withdrawn;

  static Serializer<ReassignmentOfferStatusEnum> get serializer => _$reassignmentOfferStatusEnumSerializer;

  const ReassignmentOfferStatusEnum._(String name): super(name);

  static BuiltSet<ReassignmentOfferStatusEnum> get values => _$reassignmentOfferStatusEnumValues;
  static ReassignmentOfferStatusEnum valueOf(String name) => _$reassignmentOfferStatusEnumValueOf(name);
}

