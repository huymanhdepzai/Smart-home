// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'house_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

HouseModel _$HouseModelFromJson(Map<String, dynamic> json) {
  return _HouseModel.fromJson(json);
}

/// @nodoc
mixin _$HouseModel {
  @JsonKey(name: '_id')
  String get id => throw _privateConstructorUsedError;
  String? get ownerId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get address => throw _privateConstructorUsedError;
  String get mapId => throw _privateConstructorUsedError;
  String? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this HouseModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HouseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HouseModelCopyWith<HouseModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HouseModelCopyWith<$Res> {
  factory $HouseModelCopyWith(
          HouseModel value, $Res Function(HouseModel) then) =
      _$HouseModelCopyWithImpl<$Res, HouseModel>;
  @useResult
  $Res call(
      {@JsonKey(name: '_id') String id,
      String? ownerId,
      String name,
      String address,
      String mapId,
      String? createdAt});
}

/// @nodoc
class _$HouseModelCopyWithImpl<$Res, $Val extends HouseModel>
    implements $HouseModelCopyWith<$Res> {
  _$HouseModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HouseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = freezed,
    Object? name = null,
    Object? address = null,
    Object? mapId = null,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: freezed == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      mapId: null == mapId
          ? _value.mapId
          : mapId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HouseModelImplCopyWith<$Res>
    implements $HouseModelCopyWith<$Res> {
  factory _$$HouseModelImplCopyWith(
          _$HouseModelImpl value, $Res Function(_$HouseModelImpl) then) =
      __$$HouseModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: '_id') String id,
      String? ownerId,
      String name,
      String address,
      String mapId,
      String? createdAt});
}

/// @nodoc
class __$$HouseModelImplCopyWithImpl<$Res>
    extends _$HouseModelCopyWithImpl<$Res, _$HouseModelImpl>
    implements _$$HouseModelImplCopyWith<$Res> {
  __$$HouseModelImplCopyWithImpl(
      _$HouseModelImpl _value, $Res Function(_$HouseModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of HouseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = freezed,
    Object? name = null,
    Object? address = null,
    Object? mapId = null,
    Object? createdAt = freezed,
  }) {
    return _then(_$HouseModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      ownerId: freezed == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      mapId: null == mapId
          ? _value.mapId
          : mapId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$HouseModelImpl implements _HouseModel {
  const _$HouseModelImpl(
      {@JsonKey(name: '_id') required this.id,
      this.ownerId,
      required this.name,
      required this.address,
      required this.mapId,
      this.createdAt});

  factory _$HouseModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$HouseModelImplFromJson(json);

  @override
  @JsonKey(name: '_id')
  final String id;
  @override
  final String? ownerId;
  @override
  final String name;
  @override
  final String address;
  @override
  final String mapId;
  @override
  final String? createdAt;

  @override
  String toString() {
    return 'HouseModel(id: $id, ownerId: $ownerId, name: $name, address: $address, mapId: $mapId, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HouseModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.mapId, mapId) || other.mapId == mapId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, ownerId, name, address, mapId, createdAt);

  /// Create a copy of HouseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HouseModelImplCopyWith<_$HouseModelImpl> get copyWith =>
      __$$HouseModelImplCopyWithImpl<_$HouseModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HouseModelImplToJson(
      this,
    );
  }
}

abstract class _HouseModel implements HouseModel {
  const factory _HouseModel(
      {@JsonKey(name: '_id') required final String id,
      final String? ownerId,
      required final String name,
      required final String address,
      required final String mapId,
      final String? createdAt}) = _$HouseModelImpl;

  factory _HouseModel.fromJson(Map<String, dynamic> json) =
      _$HouseModelImpl.fromJson;

  @override
  @JsonKey(name: '_id')
  String get id;
  @override
  String? get ownerId;
  @override
  String get name;
  @override
  String get address;
  @override
  String get mapId;
  @override
  String? get createdAt;

  /// Create a copy of HouseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HouseModelImplCopyWith<_$HouseModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
