// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DocumentKind _$cnicFront = const DocumentKind._('cnicFront');
const DocumentKind _$cnicBack = const DocumentKind._('cnicBack');
const DocumentKind _$licence = const DocumentKind._('licence');
const DocumentKind _$vehicleRegistration =
    const DocumentKind._('vehicleRegistration');

DocumentKind _$valueOf(String name) {
  switch (name) {
    case 'cnicFront':
      return _$cnicFront;
    case 'cnicBack':
      return _$cnicBack;
    case 'licence':
      return _$licence;
    case 'vehicleRegistration':
      return _$vehicleRegistration;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DocumentKind> _$values =
    BuiltSet<DocumentKind>(const <DocumentKind>[
  _$cnicFront,
  _$cnicBack,
  _$licence,
  _$vehicleRegistration,
]);

class _$DocumentKindMeta {
  const _$DocumentKindMeta();
  DocumentKind get cnicFront => _$cnicFront;
  DocumentKind get cnicBack => _$cnicBack;
  DocumentKind get licence => _$licence;
  DocumentKind get vehicleRegistration => _$vehicleRegistration;
  DocumentKind valueOf(String name) => _$valueOf(name);
  BuiltSet<DocumentKind> get values => _$values;
}

abstract class _$DocumentKindMixin {
  // ignore: non_constant_identifier_names
  _$DocumentKindMeta get DocumentKind => const _$DocumentKindMeta();
}

Serializer<DocumentKind> _$documentKindSerializer = _$DocumentKindSerializer();

class _$DocumentKindSerializer implements PrimitiveSerializer<DocumentKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'cnicFront': 'cnic_front',
    'cnicBack': 'cnic_back',
    'licence': 'licence',
    'vehicleRegistration': 'vehicle_registration',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'cnic_front': 'cnicFront',
    'cnic_back': 'cnicBack',
    'licence': 'licence',
    'vehicle_registration': 'vehicleRegistration',
  };

  @override
  final Iterable<Type> types = const <Type>[DocumentKind];
  @override
  final String wireName = 'DocumentKind';

  @override
  Object serialize(Serializers serializers, DocumentKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DocumentKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DocumentKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
