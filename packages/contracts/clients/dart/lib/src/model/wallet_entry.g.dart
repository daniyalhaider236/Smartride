// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WalletEntryEntryEnum _$walletEntryEntryEnum_escrowHold =
    const WalletEntryEntryEnum._('escrowHold');
const WalletEntryEntryEnum _$walletEntryEntryEnum_escrowCredit =
    const WalletEntryEntryEnum._('escrowCredit');
const WalletEntryEntryEnum _$walletEntryEntryEnum_cashSettled =
    const WalletEntryEntryEnum._('cashSettled');

WalletEntryEntryEnum _$walletEntryEntryEnumValueOf(String name) {
  switch (name) {
    case 'escrowHold':
      return _$walletEntryEntryEnum_escrowHold;
    case 'escrowCredit':
      return _$walletEntryEntryEnum_escrowCredit;
    case 'cashSettled':
      return _$walletEntryEntryEnum_cashSettled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WalletEntryEntryEnum> _$walletEntryEntryEnumValues =
    BuiltSet<WalletEntryEntryEnum>(const <WalletEntryEntryEnum>[
  _$walletEntryEntryEnum_escrowHold,
  _$walletEntryEntryEnum_escrowCredit,
  _$walletEntryEntryEnum_cashSettled,
]);

Serializer<WalletEntryEntryEnum> _$walletEntryEntryEnumSerializer =
    _$WalletEntryEntryEnumSerializer();

class _$WalletEntryEntryEnumSerializer
    implements PrimitiveSerializer<WalletEntryEntryEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'escrowHold': 'escrow_hold',
    'escrowCredit': 'escrow_credit',
    'cashSettled': 'cash_settled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'escrow_hold': 'escrowHold',
    'escrow_credit': 'escrowCredit',
    'cash_settled': 'cashSettled',
  };

  @override
  final Iterable<Type> types = const <Type>[WalletEntryEntryEnum];
  @override
  final String wireName = 'WalletEntryEntryEnum';

  @override
  Object serialize(Serializers serializers, WalletEntryEntryEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WalletEntryEntryEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WalletEntryEntryEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WalletEntry extends WalletEntry {
  @override
  final WalletEntryEntryEnum entry;
  @override
  final int amountPkr;
  @override
  final Date weekStart;
  @override
  final DateTime at;

  factory _$WalletEntry([void Function(WalletEntryBuilder)? updates]) =>
      (WalletEntryBuilder()..update(updates))._build();

  _$WalletEntry._(
      {required this.entry,
      required this.amountPkr,
      required this.weekStart,
      required this.at})
      : super._();
  @override
  WalletEntry rebuild(void Function(WalletEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WalletEntryBuilder toBuilder() => WalletEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WalletEntry &&
        entry == other.entry &&
        amountPkr == other.amountPkr &&
        weekStart == other.weekStart &&
        at == other.at;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, entry.hashCode);
    _$hash = $jc(_$hash, amountPkr.hashCode);
    _$hash = $jc(_$hash, weekStart.hashCode);
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WalletEntry')
          ..add('entry', entry)
          ..add('amountPkr', amountPkr)
          ..add('weekStart', weekStart)
          ..add('at', at))
        .toString();
  }
}

class WalletEntryBuilder implements Builder<WalletEntry, WalletEntryBuilder> {
  _$WalletEntry? _$v;

  WalletEntryEntryEnum? _entry;
  WalletEntryEntryEnum? get entry => _$this._entry;
  set entry(WalletEntryEntryEnum? entry) => _$this._entry = entry;

  int? _amountPkr;
  int? get amountPkr => _$this._amountPkr;
  set amountPkr(int? amountPkr) => _$this._amountPkr = amountPkr;

  Date? _weekStart;
  Date? get weekStart => _$this._weekStart;
  set weekStart(Date? weekStart) => _$this._weekStart = weekStart;

  DateTime? _at;
  DateTime? get at => _$this._at;
  set at(DateTime? at) => _$this._at = at;

  WalletEntryBuilder() {
    WalletEntry._defaults(this);
  }

  WalletEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _entry = $v.entry;
      _amountPkr = $v.amountPkr;
      _weekStart = $v.weekStart;
      _at = $v.at;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WalletEntry other) {
    _$v = other as _$WalletEntry;
  }

  @override
  void update(void Function(WalletEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WalletEntry build() => _build();

  _$WalletEntry _build() {
    final _$result = _$v ??
        _$WalletEntry._(
          entry: BuiltValueNullFieldError.checkNotNull(
              entry, r'WalletEntry', 'entry'),
          amountPkr: BuiltValueNullFieldError.checkNotNull(
              amountPkr, r'WalletEntry', 'amountPkr'),
          weekStart: BuiltValueNullFieldError.checkNotNull(
              weekStart, r'WalletEntry', 'weekStart'),
          at: BuiltValueNullFieldError.checkNotNull(at, r'WalletEntry', 'at'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
