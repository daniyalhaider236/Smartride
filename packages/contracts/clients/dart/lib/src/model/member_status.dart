//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_status.g.dart';

class MemberStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'waiting')
  static const MemberStatus waiting = _$waiting;
  @BuiltValueEnumConst(wireName: r'driver_arrived')
  static const MemberStatus driverArrived = _$driverArrived;
  @BuiltValueEnumConst(wireName: r'onboard')
  static const MemberStatus onboard = _$onboard;
  @BuiltValueEnumConst(wireName: r'dropped_off')
  static const MemberStatus droppedOff = _$droppedOff;
  @BuiltValueEnumConst(wireName: r'no_show')
  static const MemberStatus noShow = _$noShow;

  static Serializer<MemberStatus> get serializer => _$memberStatusSerializer;

  const MemberStatus._(String name): super(name);

  static BuiltSet<MemberStatus> get values => _$values;
  static MemberStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MemberStatusMixin = Object with _$MemberStatusMixin;

