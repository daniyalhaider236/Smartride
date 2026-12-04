//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:smartride_api/src/model/place.dart';
import 'package:smartride_api/src/model/member_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'trip_member.g.dart';

/// What a driver may see about a rider
///
/// Properties:
/// * [id] 
/// * [firstName] 
/// * [pickup] 
/// * [dropoff] 
/// * [order] - Pickup sequence
/// * [plannedPickupTime] - Clock time in Asia/Karachi
/// * [status] 
@BuiltValue()
abstract class TripMember implements Built<TripMember, TripMemberBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'first_name')
  String get firstName;

  @BuiltValueField(wireName: r'pickup')
  Place get pickup;

  @BuiltValueField(wireName: r'dropoff')
  Place get dropoff;

  /// Pickup sequence
  @BuiltValueField(wireName: r'order')
  int get order;

  /// Clock time in Asia/Karachi
  @BuiltValueField(wireName: r'planned_pickup_time')
  String? get plannedPickupTime;

  @BuiltValueField(wireName: r'status')
  MemberStatus get status;
  // enum statusEnum {  waiting,  driver_arrived,  onboard,  dropped_off,  no_show,  };

  TripMember._();

  factory TripMember([void updates(TripMemberBuilder b)]) = _$TripMember;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TripMemberBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TripMember> get serializer => _$TripMemberSerializer();
}

class _$TripMemberSerializer implements PrimitiveSerializer<TripMember> {
  @override
  final Iterable<Type> types = const [TripMember, _$TripMember];

  @override
  final String wireName = r'TripMember';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TripMember object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'first_name';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'pickup';
    yield serializers.serialize(
      object.pickup,
      specifiedType: const FullType(Place),
    );
    yield r'dropoff';
    yield serializers.serialize(
      object.dropoff,
      specifiedType: const FullType(Place),
    );
    yield r'order';
    yield serializers.serialize(
      object.order,
      specifiedType: const FullType(int),
    );
    if (object.plannedPickupTime != null) {
      yield r'planned_pickup_time';
      yield serializers.serialize(
        object.plannedPickupTime,
        specifiedType: const FullType(String),
      );
    }
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MemberStatus),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TripMember object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TripMemberBuilder result,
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
        case r'first_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'pickup':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.pickup.replace(valueDes);
          break;
        case r'dropoff':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Place),
          ) as Place;
          result.dropoff.replace(valueDes);
          break;
        case r'order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.order = valueDes;
          break;
        case r'planned_pickup_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.plannedPickupTime = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemberStatus),
          ) as MemberStatus;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TripMember deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TripMemberBuilder();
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


