// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fare_bid.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FareBidByEnum _$fareBidByEnum_rider = const FareBidByEnum._('rider');
const FareBidByEnum _$fareBidByEnum_driver = const FareBidByEnum._('driver');

FareBidByEnum _$fareBidByEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$fareBidByEnum_rider;
    case 'driver':
      return _$fareBidByEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FareBidByEnum> _$fareBidByEnumValues =
    BuiltSet<FareBidByEnum>(const <FareBidByEnum>[
  _$fareBidByEnum_rider,
  _$fareBidByEnum_driver,
]);

const FareBidActionEnum _$fareBidActionEnum_offer =
    const FareBidActionEnum._('offer');
const FareBidActionEnum _$fareBidActionEnum_counter =
    const FareBidActionEnum._('counter');
const FareBidActionEnum _$fareBidActionEnum_accept =
    const FareBidActionEnum._('accept');
const FareBidActionEnum _$fareBidActionEnum_reject =
    const FareBidActionEnum._('reject');
const FareBidActionEnum _$fareBidActionEnum_baseline =
    const FareBidActionEnum._('baseline');

FareBidActionEnum _$fareBidActionEnumValueOf(String name) {
  switch (name) {
    case 'offer':
      return _$fareBidActionEnum_offer;
    case 'counter':
      return _$fareBidActionEnum_counter;
    case 'accept':
      return _$fareBidActionEnum_accept;
    case 'reject':
      return _$fareBidActionEnum_reject;
    case 'baseline':
      return _$fareBidActionEnum_baseline;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FareBidActionEnum> _$fareBidActionEnumValues =
    BuiltSet<FareBidActionEnum>(const <FareBidActionEnum>[
  _$fareBidActionEnum_offer,
  _$fareBidActionEnum_counter,
  _$fareBidActionEnum_accept,
  _$fareBidActionEnum_reject,
  _$fareBidActionEnum_baseline,
]);

Serializer<FareBidByEnum> _$fareBidByEnumSerializer =
    _$FareBidByEnumSerializer();
Serializer<FareBidActionEnum> _$fareBidActionEnumSerializer =
    _$FareBidActionEnumSerializer();

class _$FareBidByEnumSerializer implements PrimitiveSerializer<FareBidByEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[FareBidByEnum];
  @override
  final String wireName = 'FareBidByEnum';

  @override
  Object serialize(Serializers serializers, FareBidByEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FareBidByEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FareBidByEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FareBidActionEnumSerializer
    implements PrimitiveSerializer<FareBidActionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'offer': 'offer',
    'counter': 'counter',
    'accept': 'accept',
    'reject': 'reject',
    'baseline': 'baseline',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'offer': 'offer',
    'counter': 'counter',
    'accept': 'accept',
    'reject': 'reject',
    'baseline': 'baseline',
  };

  @override
  final Iterable<Type> types = const <Type>[FareBidActionEnum];
  @override
  final String wireName = 'FareBidActionEnum';

  @override
  Object serialize(Serializers serializers, FareBidActionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FareBidActionEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FareBidActionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FareBid extends FareBid {
  @override
  final FareBidByEnum by;
  @override
  final FareBidActionEnum action;
  @override
  final int? amountPkr;
  @override
  final double? deviationPct;
  @override
  final bool flagged;
  @override
  final DateTime at;

  factory _$FareBid([void Function(FareBidBuilder)? updates]) =>
      (FareBidBuilder()..update(updates))._build();

  _$FareBid._(
      {required this.by,
      required this.action,
      this.amountPkr,
      this.deviationPct,
      required this.flagged,
      required this.at})
      : super._();
  @override
  FareBid rebuild(void Function(FareBidBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FareBidBuilder toBuilder() => FareBidBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FareBid &&
        by == other.by &&
        action == other.action &&
        amountPkr == other.amountPkr &&
        deviationPct == other.deviationPct &&
        flagged == other.flagged &&
        at == other.at;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, by.hashCode);
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, amountPkr.hashCode);
    _$hash = $jc(_$hash, deviationPct.hashCode);
    _$hash = $jc(_$hash, flagged.hashCode);
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FareBid')
          ..add('by', by)
          ..add('action', action)
          ..add('amountPkr', amountPkr)
          ..add('deviationPct', deviationPct)
          ..add('flagged', flagged)
          ..add('at', at))
        .toString();
  }
}

class FareBidBuilder implements Builder<FareBid, FareBidBuilder> {
  _$FareBid? _$v;

  FareBidByEnum? _by;
  FareBidByEnum? get by => _$this._by;
  set by(FareBidByEnum? by) => _$this._by = by;

  FareBidActionEnum? _action;
  FareBidActionEnum? get action => _$this._action;
  set action(FareBidActionEnum? action) => _$this._action = action;

  int? _amountPkr;
  int? get amountPkr => _$this._amountPkr;
  set amountPkr(int? amountPkr) => _$this._amountPkr = amountPkr;

  double? _deviationPct;
  double? get deviationPct => _$this._deviationPct;
  set deviationPct(double? deviationPct) => _$this._deviationPct = deviationPct;

  bool? _flagged;
  bool? get flagged => _$this._flagged;
  set flagged(bool? flagged) => _$this._flagged = flagged;

  DateTime? _at;
  DateTime? get at => _$this._at;
  set at(DateTime? at) => _$this._at = at;

  FareBidBuilder() {
    FareBid._defaults(this);
  }

  FareBidBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _by = $v.by;
      _action = $v.action;
      _amountPkr = $v.amountPkr;
      _deviationPct = $v.deviationPct;
      _flagged = $v.flagged;
      _at = $v.at;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FareBid other) {
    _$v = other as _$FareBid;
  }

  @override
  void update(void Function(FareBidBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FareBid build() => _build();

  _$FareBid _build() {
    final _$result = _$v ??
        _$FareBid._(
          by: BuiltValueNullFieldError.checkNotNull(by, r'FareBid', 'by'),
          action: BuiltValueNullFieldError.checkNotNull(
              action, r'FareBid', 'action'),
          amountPkr: amountPkr,
          deviationPct: deviationPct,
          flagged: BuiltValueNullFieldError.checkNotNull(
              flagged, r'FareBid', 'flagged'),
          at: BuiltValueNullFieldError.checkNotNull(at, r'FareBid', 'at'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
