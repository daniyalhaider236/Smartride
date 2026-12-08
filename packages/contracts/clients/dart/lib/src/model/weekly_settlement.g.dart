// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_settlement.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const WeeklySettlementStatusEnum _$weeklySettlementStatusEnum_open =
    const WeeklySettlementStatusEnum._('open');
const WeeklySettlementStatusEnum _$weeklySettlementStatusEnum_settled =
    const WeeklySettlementStatusEnum._('settled');

WeeklySettlementStatusEnum _$weeklySettlementStatusEnumValueOf(String name) {
  switch (name) {
    case 'open':
      return _$weeklySettlementStatusEnum_open;
    case 'settled':
      return _$weeklySettlementStatusEnum_settled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<WeeklySettlementStatusEnum> _$weeklySettlementStatusEnumValues =
    BuiltSet<WeeklySettlementStatusEnum>(const <WeeklySettlementStatusEnum>[
  _$weeklySettlementStatusEnum_open,
  _$weeklySettlementStatusEnum_settled,
]);

Serializer<WeeklySettlementStatusEnum> _$weeklySettlementStatusEnumSerializer =
    _$WeeklySettlementStatusEnumSerializer();

class _$WeeklySettlementStatusEnumSerializer
    implements PrimitiveSerializer<WeeklySettlementStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'open': 'open',
    'settled': 'settled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'open': 'open',
    'settled': 'settled',
  };

  @override
  final Iterable<Type> types = const <Type>[WeeklySettlementStatusEnum];
  @override
  final String wireName = 'WeeklySettlementStatusEnum';

  @override
  Object serialize(Serializers serializers, WeeklySettlementStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  WeeklySettlementStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      WeeklySettlementStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$WeeklySettlement extends WeeklySettlement {
  @override
  final String id;
  @override
  final Date weekStart;
  @override
  final String with_;
  @override
  final int amountPkr;
  @override
  final int rides;
  @override
  final WeeklySettlementStatusEnum status;
  @override
  final DateTime? settledAt;

  factory _$WeeklySettlement(
          [void Function(WeeklySettlementBuilder)? updates]) =>
      (WeeklySettlementBuilder()..update(updates))._build();

  _$WeeklySettlement._(
      {required this.id,
      required this.weekStart,
      required this.with_,
      required this.amountPkr,
      required this.rides,
      required this.status,
      this.settledAt})
      : super._();
  @override
  WeeklySettlement rebuild(void Function(WeeklySettlementBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WeeklySettlementBuilder toBuilder() =>
      WeeklySettlementBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WeeklySettlement &&
        id == other.id &&
        weekStart == other.weekStart &&
        with_ == other.with_ &&
        amountPkr == other.amountPkr &&
        rides == other.rides &&
        status == other.status &&
        settledAt == other.settledAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, weekStart.hashCode);
    _$hash = $jc(_$hash, with_.hashCode);
    _$hash = $jc(_$hash, amountPkr.hashCode);
    _$hash = $jc(_$hash, rides.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, settledAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WeeklySettlement')
          ..add('id', id)
          ..add('weekStart', weekStart)
          ..add('with_', with_)
          ..add('amountPkr', amountPkr)
          ..add('rides', rides)
          ..add('status', status)
          ..add('settledAt', settledAt))
        .toString();
  }
}

class WeeklySettlementBuilder
    implements Builder<WeeklySettlement, WeeklySettlementBuilder> {
  _$WeeklySettlement? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  Date? _weekStart;
  Date? get weekStart => _$this._weekStart;
  set weekStart(Date? weekStart) => _$this._weekStart = weekStart;

  String? _with_;
  String? get with_ => _$this._with_;
  set with_(String? with_) => _$this._with_ = with_;

  int? _amountPkr;
  int? get amountPkr => _$this._amountPkr;
  set amountPkr(int? amountPkr) => _$this._amountPkr = amountPkr;

  int? _rides;
  int? get rides => _$this._rides;
  set rides(int? rides) => _$this._rides = rides;

  WeeklySettlementStatusEnum? _status;
  WeeklySettlementStatusEnum? get status => _$this._status;
  set status(WeeklySettlementStatusEnum? status) => _$this._status = status;

  DateTime? _settledAt;
  DateTime? get settledAt => _$this._settledAt;
  set settledAt(DateTime? settledAt) => _$this._settledAt = settledAt;

  WeeklySettlementBuilder() {
    WeeklySettlement._defaults(this);
  }

  WeeklySettlementBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _weekStart = $v.weekStart;
      _with_ = $v.with_;
      _amountPkr = $v.amountPkr;
      _rides = $v.rides;
      _status = $v.status;
      _settledAt = $v.settledAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WeeklySettlement other) {
    _$v = other as _$WeeklySettlement;
  }

  @override
  void update(void Function(WeeklySettlementBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WeeklySettlement build() => _build();

  _$WeeklySettlement _build() {
    final _$result = _$v ??
        _$WeeklySettlement._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'WeeklySettlement', 'id'),
          weekStart: BuiltValueNullFieldError.checkNotNull(
              weekStart, r'WeeklySettlement', 'weekStart'),
          with_: BuiltValueNullFieldError.checkNotNull(
              with_, r'WeeklySettlement', 'with_'),
          amountPkr: BuiltValueNullFieldError.checkNotNull(
              amountPkr, r'WeeklySettlement', 'amountPkr'),
          rides: BuiltValueNullFieldError.checkNotNull(
              rides, r'WeeklySettlement', 'rides'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'WeeklySettlement', 'status'),
          settledAt: settledAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
