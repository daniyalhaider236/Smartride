// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RatingRaterRoleEnum _$ratingRaterRoleEnum_rider =
    const RatingRaterRoleEnum._('rider');
const RatingRaterRoleEnum _$ratingRaterRoleEnum_driver =
    const RatingRaterRoleEnum._('driver');

RatingRaterRoleEnum _$ratingRaterRoleEnumValueOf(String name) {
  switch (name) {
    case 'rider':
      return _$ratingRaterRoleEnum_rider;
    case 'driver':
      return _$ratingRaterRoleEnum_driver;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RatingRaterRoleEnum> _$ratingRaterRoleEnumValues =
    BuiltSet<RatingRaterRoleEnum>(const <RatingRaterRoleEnum>[
  _$ratingRaterRoleEnum_rider,
  _$ratingRaterRoleEnum_driver,
]);

Serializer<RatingRaterRoleEnum> _$ratingRaterRoleEnumSerializer =
    _$RatingRaterRoleEnumSerializer();

class _$RatingRaterRoleEnumSerializer
    implements PrimitiveSerializer<RatingRaterRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'rider': 'rider',
    'driver': 'driver',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'rider': 'rider',
    'driver': 'driver',
  };

  @override
  final Iterable<Type> types = const <Type>[RatingRaterRoleEnum];
  @override
  final String wireName = 'RatingRaterRoleEnum';

  @override
  Object serialize(Serializers serializers, RatingRaterRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RatingRaterRoleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RatingRaterRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Rating extends Rating {
  @override
  final String id;
  @override
  final String rideId;
  @override
  final RatingRaterRoleEnum raterRole;
  @override
  final int stars;
  @override
  final BuiltList<String> tags;
  @override
  final DateTime createdAt;

  factory _$Rating([void Function(RatingBuilder)? updates]) =>
      (RatingBuilder()..update(updates))._build();

  _$Rating._(
      {required this.id,
      required this.rideId,
      required this.raterRole,
      required this.stars,
      required this.tags,
      required this.createdAt})
      : super._();
  @override
  Rating rebuild(void Function(RatingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatingBuilder toBuilder() => RatingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Rating &&
        id == other.id &&
        rideId == other.rideId &&
        raterRole == other.raterRole &&
        stars == other.stars &&
        tags == other.tags &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, rideId.hashCode);
    _$hash = $jc(_$hash, raterRole.hashCode);
    _$hash = $jc(_$hash, stars.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Rating')
          ..add('id', id)
          ..add('rideId', rideId)
          ..add('raterRole', raterRole)
          ..add('stars', stars)
          ..add('tags', tags)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class RatingBuilder implements Builder<Rating, RatingBuilder> {
  _$Rating? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _rideId;
  String? get rideId => _$this._rideId;
  set rideId(String? rideId) => _$this._rideId = rideId;

  RatingRaterRoleEnum? _raterRole;
  RatingRaterRoleEnum? get raterRole => _$this._raterRole;
  set raterRole(RatingRaterRoleEnum? raterRole) =>
      _$this._raterRole = raterRole;

  int? _stars;
  int? get stars => _$this._stars;
  set stars(int? stars) => _$this._stars = stars;

  ListBuilder<String>? _tags;
  ListBuilder<String> get tags => _$this._tags ??= ListBuilder<String>();
  set tags(ListBuilder<String>? tags) => _$this._tags = tags;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  RatingBuilder() {
    Rating._defaults(this);
  }

  RatingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _rideId = $v.rideId;
      _raterRole = $v.raterRole;
      _stars = $v.stars;
      _tags = $v.tags.toBuilder();
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Rating other) {
    _$v = other as _$Rating;
  }

  @override
  void update(void Function(RatingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Rating build() => _build();

  _$Rating _build() {
    _$Rating _$result;
    try {
      _$result = _$v ??
          _$Rating._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Rating', 'id'),
            rideId: BuiltValueNullFieldError.checkNotNull(
                rideId, r'Rating', 'rideId'),
            raterRole: BuiltValueNullFieldError.checkNotNull(
                raterRole, r'Rating', 'raterRole'),
            stars: BuiltValueNullFieldError.checkNotNull(
                stars, r'Rating', 'stars'),
            tags: tags.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Rating', 'createdAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tags';
        tags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Rating', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
