//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/rating_tag.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pending_rating.g.dart';

/// PendingRating
///
/// Properties:
/// * [rideId] 
/// * [tripId] 
/// * [raterRole] - The caller's side
/// * [with_] - First name of the person to rate
/// * [serviceDate] 
/// * [leg] 
/// * [pickupTime] 
/// * [tags] - Tags allowed for this direction
@BuiltValue()
abstract class PendingRating implements Built<PendingRating, PendingRatingBuilder> {
  @BuiltValueField(wireName: r'ride_id')
  String get rideId;

  @BuiltValueField(wireName: r'trip_id')
  String get tripId;

  /// The caller's side
  @BuiltValueField(wireName: r'rater_role')
  PendingRatingRaterRoleEnum get raterRole;
  // enum raterRoleEnum {  rider,  driver,  };

  /// First name of the person to rate
  @BuiltValueField(wireName: r'with')
  String get with_;

  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'leg')
  Leg get leg;
  // enum legEnum {  outbound,  return,  };

  @BuiltValueField(wireName: r'pickup_time')
  String? get pickupTime;

  /// Tags allowed for this direction
  @BuiltValueField(wireName: r'tags')
  BuiltList<RatingTag> get tags;

  PendingRating._();

  factory PendingRating([void updates(PendingRatingBuilder b)]) = _$PendingRating;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PendingRatingBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PendingRating> get serializer => _$PendingRatingSerializer();
}

class _$PendingRatingSerializer implements PrimitiveSerializer<PendingRating> {
  @override
  final Iterable<Type> types = const [PendingRating, _$PendingRating];

  @override
  final String wireName = r'PendingRating';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PendingRating object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'rater_role';
    yield serializers.serialize(
      object.raterRole,
      specifiedType: const FullType(PendingRatingRaterRoleEnum),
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
    if (object.pickupTime != null) {
      yield r'pickup_time';
      yield serializers.serialize(
        object.pickupTime,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'tags';
    yield serializers.serialize(
      object.tags,
      specifiedType: const FullType(BuiltList, [FullType(RatingTag)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PendingRating object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PendingRatingBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'rater_role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PendingRatingRaterRoleEnum),
          ) as PendingRatingRaterRoleEnum;
          result.raterRole = valueDes;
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
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.pickupTime = valueDes;
          break;
        case r'tags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RatingTag)]),
          ) as BuiltList<RatingTag>;
          result.tags.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PendingRating deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PendingRatingBuilder();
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
class PendingRatingRaterRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'rider')
  static const PendingRatingRaterRoleEnum rider = _$pendingRatingRaterRoleEnum_rider;
  @BuiltValueEnumConst(wireName: r'driver')
  static const PendingRatingRaterRoleEnum driver = _$pendingRatingRaterRoleEnum_driver;

  static Serializer<PendingRatingRaterRoleEnum> get serializer => _$pendingRatingRaterRoleEnumSerializer;

  const PendingRatingRaterRoleEnum._(String name): super(name);

  static BuiltSet<PendingRatingRaterRoleEnum> get values => _$pendingRatingRaterRoleEnumValues;
  static PendingRatingRaterRoleEnum valueOf(String name) => _$pendingRatingRaterRoleEnumValueOf(name);
}

