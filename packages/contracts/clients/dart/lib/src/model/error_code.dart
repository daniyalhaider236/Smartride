//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'error_code.g.dart';

class ErrorCode extends EnumClass {

  @BuiltValueEnumConst(wireName: r'VALIDATION_ERROR')
  static const ErrorCode VALIDATION_ERROR = _$VALIDATION_ERROR;
  @BuiltValueEnumConst(wireName: r'UNAUTHENTICATED')
  static const ErrorCode UNAUTHENTICATED = _$UNAUTHENTICATED;
  @BuiltValueEnumConst(wireName: r'TOKEN_EXPIRED')
  static const ErrorCode TOKEN_EXPIRED = _$TOKEN_EXPIRED;
  @BuiltValueEnumConst(wireName: r'INVALID_FIREBASE_TOKEN')
  static const ErrorCode INVALID_FIREBASE_TOKEN = _$INVALID_FIREBASE_TOKEN;
  @BuiltValueEnumConst(wireName: r'FORBIDDEN')
  static const ErrorCode FORBIDDEN = _$FORBIDDEN;
  @BuiltValueEnumConst(wireName: r'ROLE_REQUIRED')
  static const ErrorCode ROLE_REQUIRED = _$ROLE_REQUIRED;
  @BuiltValueEnumConst(wireName: r'DRIVER_PROFILE_REQUIRED')
  static const ErrorCode DRIVER_PROFILE_REQUIRED = _$DRIVER_PROFILE_REQUIRED;
  @BuiltValueEnumConst(wireName: r'NOT_FOUND')
  static const ErrorCode NOT_FOUND = _$NOT_FOUND;
  @BuiltValueEnumConst(wireName: r'CONFLICT')
  static const ErrorCode CONFLICT = _$CONFLICT;
  @BuiltValueEnumConst(wireName: r'CONFIRMATION_LOCKED')
  static const ErrorCode CONFIRMATION_LOCKED = _$CONFIRMATION_LOCKED;
  @BuiltValueEnumConst(wireName: r'INVALID_STATE_TRANSITION')
  static const ErrorCode INVALID_STATE_TRANSITION = _$INVALID_STATE_TRANSITION;
  @BuiltValueEnumConst(wireName: r'SEAT_CAPACITY_EXCEEDED')
  static const ErrorCode SEAT_CAPACITY_EXCEEDED = _$SEAT_CAPACITY_EXCEEDED;
  @BuiltValueEnumConst(wireName: r'OUTSIDE_SERVICE_AREA')
  static const ErrorCode OUTSIDE_SERVICE_AREA = _$OUTSIDE_SERVICE_AREA;
  @BuiltValueEnumConst(wireName: r'RATE_LIMITED')
  static const ErrorCode RATE_LIMITED = _$RATE_LIMITED;
  @BuiltValueEnumConst(wireName: r'INTERNAL_ERROR')
  static const ErrorCode INTERNAL_ERROR = _$INTERNAL_ERROR;

  static Serializer<ErrorCode> get serializer => _$errorCodeSerializer;

  const ErrorCode._(String name): super(name);

  static BuiltSet<ErrorCode> get values => _$values;
  static ErrorCode valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ErrorCodeMixin = Object with _$ErrorCodeMixin;

