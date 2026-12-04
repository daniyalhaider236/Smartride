// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_code.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ErrorCode _$VALIDATION_ERROR = const ErrorCode._('VALIDATION_ERROR');
const ErrorCode _$UNAUTHENTICATED = const ErrorCode._('UNAUTHENTICATED');
const ErrorCode _$TOKEN_EXPIRED = const ErrorCode._('TOKEN_EXPIRED');
const ErrorCode _$INVALID_FIREBASE_TOKEN =
    const ErrorCode._('INVALID_FIREBASE_TOKEN');
const ErrorCode _$FORBIDDEN = const ErrorCode._('FORBIDDEN');
const ErrorCode _$ROLE_REQUIRED = const ErrorCode._('ROLE_REQUIRED');
const ErrorCode _$DRIVER_PROFILE_REQUIRED =
    const ErrorCode._('DRIVER_PROFILE_REQUIRED');
const ErrorCode _$NOT_FOUND = const ErrorCode._('NOT_FOUND');
const ErrorCode _$CONFLICT = const ErrorCode._('CONFLICT');
const ErrorCode _$CONFIRMATION_LOCKED =
    const ErrorCode._('CONFIRMATION_LOCKED');
const ErrorCode _$INVALID_STATE_TRANSITION =
    const ErrorCode._('INVALID_STATE_TRANSITION');
const ErrorCode _$SEAT_CAPACITY_EXCEEDED =
    const ErrorCode._('SEAT_CAPACITY_EXCEEDED');
const ErrorCode _$OUTSIDE_SERVICE_AREA =
    const ErrorCode._('OUTSIDE_SERVICE_AREA');
const ErrorCode _$RATE_LIMITED = const ErrorCode._('RATE_LIMITED');
const ErrorCode _$INTERNAL_ERROR = const ErrorCode._('INTERNAL_ERROR');

ErrorCode _$valueOf(String name) {
  switch (name) {
    case 'VALIDATION_ERROR':
      return _$VALIDATION_ERROR;
    case 'UNAUTHENTICATED':
      return _$UNAUTHENTICATED;
    case 'TOKEN_EXPIRED':
      return _$TOKEN_EXPIRED;
    case 'INVALID_FIREBASE_TOKEN':
      return _$INVALID_FIREBASE_TOKEN;
    case 'FORBIDDEN':
      return _$FORBIDDEN;
    case 'ROLE_REQUIRED':
      return _$ROLE_REQUIRED;
    case 'DRIVER_PROFILE_REQUIRED':
      return _$DRIVER_PROFILE_REQUIRED;
    case 'NOT_FOUND':
      return _$NOT_FOUND;
    case 'CONFLICT':
      return _$CONFLICT;
    case 'CONFIRMATION_LOCKED':
      return _$CONFIRMATION_LOCKED;
    case 'INVALID_STATE_TRANSITION':
      return _$INVALID_STATE_TRANSITION;
    case 'SEAT_CAPACITY_EXCEEDED':
      return _$SEAT_CAPACITY_EXCEEDED;
    case 'OUTSIDE_SERVICE_AREA':
      return _$OUTSIDE_SERVICE_AREA;
    case 'RATE_LIMITED':
      return _$RATE_LIMITED;
    case 'INTERNAL_ERROR':
      return _$INTERNAL_ERROR;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ErrorCode> _$values = BuiltSet<ErrorCode>(const <ErrorCode>[
  _$VALIDATION_ERROR,
  _$UNAUTHENTICATED,
  _$TOKEN_EXPIRED,
  _$INVALID_FIREBASE_TOKEN,
  _$FORBIDDEN,
  _$ROLE_REQUIRED,
  _$DRIVER_PROFILE_REQUIRED,
  _$NOT_FOUND,
  _$CONFLICT,
  _$CONFIRMATION_LOCKED,
  _$INVALID_STATE_TRANSITION,
  _$SEAT_CAPACITY_EXCEEDED,
  _$OUTSIDE_SERVICE_AREA,
  _$RATE_LIMITED,
  _$INTERNAL_ERROR,
]);

class _$ErrorCodeMeta {
  const _$ErrorCodeMeta();
  ErrorCode get VALIDATION_ERROR => _$VALIDATION_ERROR;
  ErrorCode get UNAUTHENTICATED => _$UNAUTHENTICATED;
  ErrorCode get TOKEN_EXPIRED => _$TOKEN_EXPIRED;
  ErrorCode get INVALID_FIREBASE_TOKEN => _$INVALID_FIREBASE_TOKEN;
  ErrorCode get FORBIDDEN => _$FORBIDDEN;
  ErrorCode get ROLE_REQUIRED => _$ROLE_REQUIRED;
  ErrorCode get DRIVER_PROFILE_REQUIRED => _$DRIVER_PROFILE_REQUIRED;
  ErrorCode get NOT_FOUND => _$NOT_FOUND;
  ErrorCode get CONFLICT => _$CONFLICT;
  ErrorCode get CONFIRMATION_LOCKED => _$CONFIRMATION_LOCKED;
  ErrorCode get INVALID_STATE_TRANSITION => _$INVALID_STATE_TRANSITION;
  ErrorCode get SEAT_CAPACITY_EXCEEDED => _$SEAT_CAPACITY_EXCEEDED;
  ErrorCode get OUTSIDE_SERVICE_AREA => _$OUTSIDE_SERVICE_AREA;
  ErrorCode get RATE_LIMITED => _$RATE_LIMITED;
  ErrorCode get INTERNAL_ERROR => _$INTERNAL_ERROR;
  ErrorCode valueOf(String name) => _$valueOf(name);
  BuiltSet<ErrorCode> get values => _$values;
}

abstract class _$ErrorCodeMixin {
  // ignore: non_constant_identifier_names
  _$ErrorCodeMeta get ErrorCode => const _$ErrorCodeMeta();
}

Serializer<ErrorCode> _$errorCodeSerializer = _$ErrorCodeSerializer();

class _$ErrorCodeSerializer implements PrimitiveSerializer<ErrorCode> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'VALIDATION_ERROR': 'VALIDATION_ERROR',
    'UNAUTHENTICATED': 'UNAUTHENTICATED',
    'TOKEN_EXPIRED': 'TOKEN_EXPIRED',
    'INVALID_FIREBASE_TOKEN': 'INVALID_FIREBASE_TOKEN',
    'FORBIDDEN': 'FORBIDDEN',
    'ROLE_REQUIRED': 'ROLE_REQUIRED',
    'DRIVER_PROFILE_REQUIRED': 'DRIVER_PROFILE_REQUIRED',
    'NOT_FOUND': 'NOT_FOUND',
    'CONFLICT': 'CONFLICT',
    'CONFIRMATION_LOCKED': 'CONFIRMATION_LOCKED',
    'INVALID_STATE_TRANSITION': 'INVALID_STATE_TRANSITION',
    'SEAT_CAPACITY_EXCEEDED': 'SEAT_CAPACITY_EXCEEDED',
    'OUTSIDE_SERVICE_AREA': 'OUTSIDE_SERVICE_AREA',
    'RATE_LIMITED': 'RATE_LIMITED',
    'INTERNAL_ERROR': 'INTERNAL_ERROR',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'VALIDATION_ERROR': 'VALIDATION_ERROR',
    'UNAUTHENTICATED': 'UNAUTHENTICATED',
    'TOKEN_EXPIRED': 'TOKEN_EXPIRED',
    'INVALID_FIREBASE_TOKEN': 'INVALID_FIREBASE_TOKEN',
    'FORBIDDEN': 'FORBIDDEN',
    'ROLE_REQUIRED': 'ROLE_REQUIRED',
    'DRIVER_PROFILE_REQUIRED': 'DRIVER_PROFILE_REQUIRED',
    'NOT_FOUND': 'NOT_FOUND',
    'CONFLICT': 'CONFLICT',
    'CONFIRMATION_LOCKED': 'CONFIRMATION_LOCKED',
    'INVALID_STATE_TRANSITION': 'INVALID_STATE_TRANSITION',
    'SEAT_CAPACITY_EXCEEDED': 'SEAT_CAPACITY_EXCEEDED',
    'OUTSIDE_SERVICE_AREA': 'OUTSIDE_SERVICE_AREA',
    'RATE_LIMITED': 'RATE_LIMITED',
    'INTERNAL_ERROR': 'INTERNAL_ERROR',
  };

  @override
  final Iterable<Type> types = const <Type>[ErrorCode];
  @override
  final String wireName = 'ErrorCode';

  @override
  Object serialize(Serializers serializers, ErrorCode object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ErrorCode deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ErrorCode.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
