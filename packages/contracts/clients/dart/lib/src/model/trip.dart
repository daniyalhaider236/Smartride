//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:smartride_api/src/model/trip_member.dart';
import 'package:smartride_api/src/model/trip_driver.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/date.dart';
import 'package:smartride_api/src/model/trip_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'trip.g.dart';

/// Trip
///
/// Properties:
/// * [id] 
/// * [serviceDate] 
/// * [leg] 
/// * [status] 
/// * [driver] 
/// * [members] - Riders see only their own entry plus a count of co-riders
/// * [coRiderCount] 
/// * [startedAt] 
/// * [completedAt] 
/// * [routeCheck] - The driver has not initiated the route and is being asked \"On your way?\" (Task-5.8, FR08-01).
@BuiltValue()
abstract class Trip implements Built<Trip, TripBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'service_date')
  Date get serviceDate;

  @BuiltValueField(wireName: r'leg')
  Leg get leg;
  // enum legEnum {  outbound,  return,  };

  @BuiltValueField(wireName: r'status')
  TripStatus get status;
  // enum statusEnum {  planned,  in_progress,  completed,  cancelled,  };

  @BuiltValueField(wireName: r'driver')
  TripDriver get driver;

  /// Riders see only their own entry plus a count of co-riders
  @BuiltValueField(wireName: r'members')
  BuiltList<TripMember> get members;

  @BuiltValueField(wireName: r'co_rider_count')
  int? get coRiderCount;

  @BuiltValueField(wireName: r'started_at')
  DateTime? get startedAt;

  @BuiltValueField(wireName: r'completed_at')
  DateTime? get completedAt;

  /// The driver has not initiated the route and is being asked \"On your way?\" (Task-5.8, FR08-01).
  @BuiltValueField(wireName: r'route_check')
  bool? get routeCheck;

  Trip._();

  factory Trip([void updates(TripBuilder b)]) = _$Trip;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TripBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Trip> get serializer => _$TripSerializer();
}

class _$TripSerializer implements PrimitiveSerializer<Trip> {
  @override
  final Iterable<Type> types = const [Trip, _$Trip];

  @override
  final String wireName = r'Trip';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Trip object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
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
      specifiedType: const FullType(TripStatus),
    );
    yield r'driver';
    yield serializers.serialize(
      object.driver,
      specifiedType: const FullType(TripDriver),
    );
    yield r'members';
    yield serializers.serialize(
      object.members,
      specifiedType: const FullType(BuiltList, [FullType(TripMember)]),
    );
    if (object.coRiderCount != null) {
      yield r'co_rider_count';
      yield serializers.serialize(
        object.coRiderCount,
        specifiedType: const FullType(int),
      );
    }
    if (object.startedAt != null) {
      yield r'started_at';
      yield serializers.serialize(
        object.startedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.completedAt != null) {
      yield r'completed_at';
      yield serializers.serialize(
        object.completedAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    if (object.routeCheck != null) {
      yield r'route_check';
      yield serializers.serialize(
        object.routeCheck,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Trip object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TripBuilder result,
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
            specifiedType: const FullType(TripStatus),
          ) as TripStatus;
          result.status = valueDes;
          break;
        case r'driver':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TripDriver),
          ) as TripDriver;
          result.driver.replace(valueDes);
          break;
        case r'members':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TripMember)]),
          ) as BuiltList<TripMember>;
          result.members.replace(valueDes);
          break;
        case r'co_rider_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.coRiderCount = valueDes;
          break;
        case r'started_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.startedAt = valueDes;
          break;
        case r'completed_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.completedAt = valueDes;
          break;
        case r'route_check':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.routeCheck = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Trip deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TripBuilder();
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


