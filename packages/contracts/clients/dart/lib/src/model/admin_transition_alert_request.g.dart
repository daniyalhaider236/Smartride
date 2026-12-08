// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_transition_alert_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminTransitionAlertRequestToEnum
    _$adminTransitionAlertRequestToEnum_ACKNOWLEDGED =
    const AdminTransitionAlertRequestToEnum._('ACKNOWLEDGED');
const AdminTransitionAlertRequestToEnum
    _$adminTransitionAlertRequestToEnum_INVESTIGATING =
    const AdminTransitionAlertRequestToEnum._('INVESTIGATING');
const AdminTransitionAlertRequestToEnum
    _$adminTransitionAlertRequestToEnum_RESOLVED =
    const AdminTransitionAlertRequestToEnum._('RESOLVED');

AdminTransitionAlertRequestToEnum _$adminTransitionAlertRequestToEnumValueOf(
    String name) {
  switch (name) {
    case 'ACKNOWLEDGED':
      return _$adminTransitionAlertRequestToEnum_ACKNOWLEDGED;
    case 'INVESTIGATING':
      return _$adminTransitionAlertRequestToEnum_INVESTIGATING;
    case 'RESOLVED':
      return _$adminTransitionAlertRequestToEnum_RESOLVED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminTransitionAlertRequestToEnum>
    _$adminTransitionAlertRequestToEnumValues = BuiltSet<
        AdminTransitionAlertRequestToEnum>(const <AdminTransitionAlertRequestToEnum>[
  _$adminTransitionAlertRequestToEnum_ACKNOWLEDGED,
  _$adminTransitionAlertRequestToEnum_INVESTIGATING,
  _$adminTransitionAlertRequestToEnum_RESOLVED,
]);

Serializer<AdminTransitionAlertRequestToEnum>
    _$adminTransitionAlertRequestToEnumSerializer =
    _$AdminTransitionAlertRequestToEnumSerializer();

class _$AdminTransitionAlertRequestToEnumSerializer
    implements PrimitiveSerializer<AdminTransitionAlertRequestToEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ACKNOWLEDGED': 'ACKNOWLEDGED',
    'INVESTIGATING': 'INVESTIGATING',
    'RESOLVED': 'RESOLVED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ACKNOWLEDGED': 'ACKNOWLEDGED',
    'INVESTIGATING': 'INVESTIGATING',
    'RESOLVED': 'RESOLVED',
  };

  @override
  final Iterable<Type> types = const <Type>[AdminTransitionAlertRequestToEnum];
  @override
  final String wireName = 'AdminTransitionAlertRequestToEnum';

  @override
  Object serialize(
          Serializers serializers, AdminTransitionAlertRequestToEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AdminTransitionAlertRequestToEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AdminTransitionAlertRequestToEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AdminTransitionAlertRequest extends AdminTransitionAlertRequest {
  @override
  final AdminTransitionAlertRequestToEnum to;
  @override
  final String? note;

  factory _$AdminTransitionAlertRequest(
          [void Function(AdminTransitionAlertRequestBuilder)? updates]) =>
      (AdminTransitionAlertRequestBuilder()..update(updates))._build();

  _$AdminTransitionAlertRequest._({required this.to, this.note}) : super._();
  @override
  AdminTransitionAlertRequest rebuild(
          void Function(AdminTransitionAlertRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminTransitionAlertRequestBuilder toBuilder() =>
      AdminTransitionAlertRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminTransitionAlertRequest &&
        to == other.to &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminTransitionAlertRequest')
          ..add('to', to)
          ..add('note', note))
        .toString();
  }
}

class AdminTransitionAlertRequestBuilder
    implements
        Builder<AdminTransitionAlertRequest,
            AdminTransitionAlertRequestBuilder> {
  _$AdminTransitionAlertRequest? _$v;

  AdminTransitionAlertRequestToEnum? _to;
  AdminTransitionAlertRequestToEnum? get to => _$this._to;
  set to(AdminTransitionAlertRequestToEnum? to) => _$this._to = to;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  AdminTransitionAlertRequestBuilder() {
    AdminTransitionAlertRequest._defaults(this);
  }

  AdminTransitionAlertRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _to = $v.to;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminTransitionAlertRequest other) {
    _$v = other as _$AdminTransitionAlertRequest;
  }

  @override
  void update(void Function(AdminTransitionAlertRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminTransitionAlertRequest build() => _build();

  _$AdminTransitionAlertRequest _build() {
    final _$result = _$v ??
        _$AdminTransitionAlertRequest._(
          to: BuiltValueNullFieldError.checkNotNull(
              to, r'AdminTransitionAlertRequest', 'to'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
