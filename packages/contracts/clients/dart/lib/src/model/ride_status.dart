//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ride_status.g.dart';

class RideStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'scheduled')
  static const RideStatus scheduled = _$scheduled;
  @BuiltValueEnumConst(wireName: r'confirmed')
  static const RideStatus confirmed = _$confirmed;
  @BuiltValueEnumConst(wireName: r'skipped')
  static const RideStatus skipped = _$skipped;
  @BuiltValueEnumConst(wireName: r'assigned')
  static const RideStatus assigned = _$assigned;
  @BuiltValueEnumConst(wireName: r'unassigned')
  static const RideStatus unassigned = _$unassigned;
  @BuiltValueEnumConst(wireName: r'in_progress')
  static const RideStatus inProgress = _$inProgress;
  @BuiltValueEnumConst(wireName: r'completed')
  static const RideStatus completed = _$completed;
  @BuiltValueEnumConst(wireName: r'cancelled')
  static const RideStatus cancelled = _$cancelled;

  static Serializer<RideStatus> get serializer => _$rideStatusSerializer;

  const RideStatus._(String name): super(name);

  static BuiltSet<RideStatus> get values => _$values;
  static RideStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class RideStatusMixin = Object with _$RideStatusMixin;

