// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WalletRoleEnum _$walletRoleEnum_rider = const WalletRoleEnum._('rider');
const WalletRoleEnum _$walletRoleEnum_driver = const WalletRoleEnum._('driver');

WalletRoleEnum _$walletRoleEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$walletRoleEnum_rider;
    case 'driver':
      return _$walletRoleEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WalletRoleEnum> _$walletRoleEnumValues =
    BuiltSet<WalletRoleEnum>(const <WalletRoleEnum>[
  _$walletRoleEnum_rider,
  _$walletRoleEnum_driver,
]);

Serializer<WalletRoleEnum> _$walletRoleEnumSerializer =
    _$WalletRoleEnumSerializer();

class _$WalletRoleEnumSerializer
    implements PrimitiveSerializer<WalletRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[WalletRoleEnum];
  @override
  final String wireName = 'WalletRoleEnum';

  @override
  Object serialize(Serializers serializers, WalletRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WalletRoleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WalletRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Wallet extends Wallet {
  @override
  final WalletRoleEnum role;
  @override
  final int escrowBalancePkr;
  @override
  final BuiltList<WalletEntry> entries;
  @override
  final BuiltList<WeeklySettlement> settlements;

  factory _$Wallet([void Function(WalletBuilder)? updates]) =>
      (WalletBuilder()..update(updates))._build();

  _$Wallet._(
      {required this.role,
      required this.escrowBalancePkr,
      required this.entries,
      required this.settlements})
      : super._();
  @override
  Wallet rebuild(void Function(WalletBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WalletBuilder toBuilder() => WalletBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Wallet &&
        role == other.role &&
        escrowBalancePkr == other.escrowBalancePkr &&
        entries == other.entries &&
        settlements == other.settlements;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, escrowBalancePkr.hashCode);
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jc(_$hash, settlements.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Wallet')
          ..add('role', role)
          ..add('escrowBalancePkr', escrowBalancePkr)
          ..add('entries', entries)
          ..add('settlements', settlements))
        .toString();
  }
}

class WalletBuilder implements Builder<Wallet, WalletBuilder> {
  _$Wallet? _$v;

  WalletRoleEnum? _role;
  WalletRoleEnum? get role => _$this._role;
  set role(WalletRoleEnum? role) => _$this._role = role;

  int? _escrowBalancePkr;
  int? get escrowBalancePkr => _$this._escrowBalancePkr;
  set escrowBalancePkr(int? escrowBalancePkr) =>
      _$this._escrowBalancePkr = escrowBalancePkr;

  ListBuilder<WalletEntry>? _entries;
  ListBuilder<WalletEntry> get entries =>
      _$this._entries ??= ListBuilder<WalletEntry>();
  set entries(ListBuilder<WalletEntry>? entries) => _$this._entries = entries;

  ListBuilder<WeeklySettlement>? _settlements;
  ListBuilder<WeeklySettlement> get settlements =>
      _$this._settlements ??= ListBuilder<WeeklySettlement>();
  set settlements(ListBuilder<WeeklySettlement>? settlements) =>
      _$this._settlements = settlements;

  WalletBuilder() {
    Wallet._defaults(this);
  }

  WalletBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _escrowBalancePkr = $v.escrowBalancePkr;
      _entries = $v.entries.toBuilder();
      _settlements = $v.settlements.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Wallet other) {
    _$v = other as _$Wallet;
  }

  @override
  void update(void Function(WalletBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Wallet build() => _build();

  _$Wallet _build() {
    _$Wallet _$result;
    try {
      _$result = _$v ??
          _$Wallet._(
            role:
                BuiltValueNullFieldError.checkNotNull(role, r'Wallet', 'role'),
            escrowBalancePkr: BuiltValueNullFieldError.checkNotNull(
                escrowBalancePkr, r'Wallet', 'escrowBalancePkr'),
            entries: entries.build(),
            settlements: settlements.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
        _$failedField = 'settlements';
        settlements.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Wallet', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
