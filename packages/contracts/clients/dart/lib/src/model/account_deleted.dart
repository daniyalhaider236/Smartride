//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_deleted.g.dart';

/// AccountDeleted
///
/// Properties:
/// * [deleted] 
@BuiltValue()
abstract class AccountDeleted implements Built<AccountDeleted, AccountDeletedBuilder> {
  @BuiltValueField(wireName: r'deleted')
  bool get deleted;

  AccountDeleted._();

  factory AccountDeleted([void updates(AccountDeletedBuilder b)]) = _$AccountDeleted;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountDeletedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountDeleted> get serializer => _$AccountDeletedSerializer();
}

class _$AccountDeletedSerializer implements PrimitiveSerializer<AccountDeleted> {
  @override
  final Iterable<Type> types = const [AccountDeleted, _$AccountDeleted];

  @override
  final String wireName = r'AccountDeleted';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountDeleted object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'deleted';
    yield serializers.serialize(
      object.deleted,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountDeleted object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountDeletedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'deleted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.deleted = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountDeleted deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountDeletedBuilder();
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


