//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/ride_status.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ride_instance.g.dart';

/// RideInstance
///
/// Properties:
/// * [id] 
/// * [commuteId] 
/// * [serviceDate] 
/// * [leg] 
/// * [status] 
/// * [pickupTime] - Clock time in Asia/Karachi
/// * [confirmDeadline] - 22:00 PKT the previous day
/// * [tripId] 
/// * [comingCheck] - A no-show reminder is open (Task-5.7, FR07-02); the app asks \"Are you coming?\".
/// * [fareAgreedPkr] - Final once agreed (FR09-02)
@BuiltValue()
abstract class RideInstance implements Built<RideInstance, RideInstanceBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'commute_id')
  String get commuteId;

  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'leg')
  Leg get leg;
  // enum legEnum {  outbound,  return,  };

  @BuiltValueField(wireName: r'status')
  RideStatus get status;
  // enum statusEnum {  scheduled,  confirmed,  skipped,  assigned,  unassigned,  in_progress,  completed,  cancelled,  };

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'pickup_time')
  String get pickupTime;

  /// 22:00 PKT the previous day
  @BuiltValueField(wireName: r'confirm_deadline')
  DateTime get confirmDeadline;

  @BuiltValueField(wireName: r'trip_id')
  String? get tripId;

  /// A no-show reminder is open (Task-5.7, FR07-02); the app asks \"Are you coming?\".
  @BuiltValueField(wireName: r'coming_check')
  bool? get comingCheck;

  /// Final once agreed (FR09-02)
  @BuiltValueField(wireName: r'fare_agreed_pkr')
  int? get fareAgreedPkr;

  RideInstance._();

  factory RideInstance([void updates(RideInstanceBuilder b)]) = _$RideInstance;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RideInstanceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RideInstance> get serializer => _$RideInstanceSerializer();
}

class _$RideInstanceSerializer implements PrimitiveSerializer<RideInstance> {
  @override
  final Iterable<Type> types = const [RideInstance, _$RideInstance];

  @override
  final String wireName = r'RideInstance';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RideInstance object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'commute_id';
    yield serializers.serialize(
      object.commuteId,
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
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(RideStatus),
    );
    yield r'pickup_time';
    yield serializers.serialize(
      object.pickupTime,
      specifiedType: const FullType(String),
    );
    yield r'confirm_deadline';
    yield serializers.serialize(
      object.confirmDeadline,
      specifiedType: const FullType(DateTime),
    );
    if (object.tripId != null) {
      yield r'trip_id';
      yield serializers.serialize(
        object.tripId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.comingCheck != null) {
      yield r'coming_check';
      yield serializers.serialize(
        object.comingCheck,
        specifiedType: const FullType(bool),
      );
    }
    if (object.fareAgreedPkr != null) {
      yield r'fare_agreed_pkr';
      yield serializers.serialize(
        object.fareAgreedPkr,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RideInstance object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RideInstanceBuilder result,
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
        case r'commute_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.commuteId = valueDes;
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
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RideStatus),
          ) as RideStatus;
          result.status = valueDes;
          break;
        case r'pickup_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pickupTime = valueDes;
          break;
        case r'confirm_deadline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.confirmDeadline = valueDes;
          break;
        case r'trip_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.tripId = valueDes;
          break;
        case r'coming_check':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.comingCheck = valueDes;
          break;
        case r'fare_agreed_pkr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.fareAgreedPkr = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RideInstance deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RideInstanceBuilder();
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


