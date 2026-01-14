// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DeviceModel _$DeviceModelFromJson(Map<String, dynamic> json) {
  return _DeviceModel.fromJson(json);
}

/// @nodoc
mixin _$DeviceModel {
  @JsonKey(name: '_id')
  String get id => throw _privateConstructorUsedError;
  String get houseId => throw _privateConstructorUsedError;
  String get roomId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get serialNo => throw _privateConstructorUsedError;
  String? get bleMac => throw _privateConstructorUsedError;
  bool? get isOnline => throw _privateConstructorUsedError;
  DateTime? get lastSeenAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  List<DeviceEndpointModel>? get endpoints =>
      throw _privateConstructorUsedError;

  /// Serializes this DeviceModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceModelCopyWith<DeviceModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceModelCopyWith<$Res> {
  factory $DeviceModelCopyWith(
          DeviceModel value, $Res Function(DeviceModel) then) =
      _$DeviceModelCopyWithImpl<$Res, DeviceModel>;
  @useResult
  $Res call(
      {@JsonKey(name: '_id') String id,
      String houseId,
      String roomId,
      String name,
      String? serialNo,
      String? bleMac,
      bool? isOnline,
      DateTime? lastSeenAt,
      DateTime? createdAt,
      List<DeviceEndpointModel>? endpoints});
}

/// @nodoc
class _$DeviceModelCopyWithImpl<$Res, $Val extends DeviceModel>
    implements $DeviceModelCopyWith<$Res> {
  _$DeviceModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? houseId = null,
    Object? roomId = null,
    Object? name = null,
    Object? serialNo = freezed,
    Object? bleMac = freezed,
    Object? isOnline = freezed,
    Object? lastSeenAt = freezed,
    Object? createdAt = freezed,
    Object? endpoints = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      houseId: null == houseId
          ? _value.houseId
          : houseId // ignore: cast_nullable_to_non_nullable
              as String,
      roomId: null == roomId
          ? _value.roomId
          : roomId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      serialNo: freezed == serialNo
          ? _value.serialNo
          : serialNo // ignore: cast_nullable_to_non_nullable
              as String?,
      bleMac: freezed == bleMac
          ? _value.bleMac
          : bleMac // ignore: cast_nullable_to_non_nullable
              as String?,
      isOnline: freezed == isOnline
          ? _value.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool?,
      lastSeenAt: freezed == lastSeenAt
          ? _value.lastSeenAt
          : lastSeenAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endpoints: freezed == endpoints
          ? _value.endpoints
          : endpoints // ignore: cast_nullable_to_non_nullable
              as List<DeviceEndpointModel>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeviceModelImplCopyWith<$Res>
    implements $DeviceModelCopyWith<$Res> {
  factory _$$DeviceModelImplCopyWith(
          _$DeviceModelImpl value, $Res Function(_$DeviceModelImpl) then) =
      __$$DeviceModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: '_id') String id,
      String houseId,
      String roomId,
      String name,
      String? serialNo,
      String? bleMac,
      bool? isOnline,
      DateTime? lastSeenAt,
      DateTime? createdAt,
      List<DeviceEndpointModel>? endpoints});
}

/// @nodoc
class __$$DeviceModelImplCopyWithImpl<$Res>
    extends _$DeviceModelCopyWithImpl<$Res, _$DeviceModelImpl>
    implements _$$DeviceModelImplCopyWith<$Res> {
  __$$DeviceModelImplCopyWithImpl(
      _$DeviceModelImpl _value, $Res Function(_$DeviceModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? houseId = null,
    Object? roomId = null,
    Object? name = null,
    Object? serialNo = freezed,
    Object? bleMac = freezed,
    Object? isOnline = freezed,
    Object? lastSeenAt = freezed,
    Object? createdAt = freezed,
    Object? endpoints = freezed,
  }) {
    return _then(_$DeviceModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      houseId: null == houseId
          ? _value.houseId
          : houseId // ignore: cast_nullable_to_non_nullable
              as String,
      roomId: null == roomId
          ? _value.roomId
          : roomId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      serialNo: freezed == serialNo
          ? _value.serialNo
          : serialNo // ignore: cast_nullable_to_non_nullable
              as String?,
      bleMac: freezed == bleMac
          ? _value.bleMac
          : bleMac // ignore: cast_nullable_to_non_nullable
              as String?,
      isOnline: freezed == isOnline
          ? _value.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool?,
      lastSeenAt: freezed == lastSeenAt
          ? _value.lastSeenAt
          : lastSeenAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endpoints: freezed == endpoints
          ? _value._endpoints
          : endpoints // ignore: cast_nullable_to_non_nullable
              as List<DeviceEndpointModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DeviceModelImpl implements _DeviceModel {
  const _$DeviceModelImpl(
      {@JsonKey(name: '_id') required this.id,
      required this.houseId,
      required this.roomId,
      required this.name,
      this.serialNo,
      this.bleMac,
      this.isOnline,
      this.lastSeenAt,
      this.createdAt,
      final List<DeviceEndpointModel>? endpoints})
      : _endpoints = endpoints;

  factory _$DeviceModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DeviceModelImplFromJson(json);

  @override
  @JsonKey(name: '_id')
  final String id;
  @override
  final String houseId;
  @override
  final String roomId;
  @override
  final String name;
  @override
  final String? serialNo;
  @override
  final String? bleMac;
  @override
  final bool? isOnline;
  @override
  final DateTime? lastSeenAt;
  @override
  final DateTime? createdAt;
  final List<DeviceEndpointModel>? _endpoints;
  @override
  List<DeviceEndpointModel>? get endpoints {
    final value = _endpoints;
    if (value == null) return null;
    if (_endpoints is EqualUnmodifiableListView) return _endpoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'DeviceModel(id: $id, houseId: $houseId, roomId: $roomId, name: $name, serialNo: $serialNo, bleMac: $bleMac, isOnline: $isOnline, lastSeenAt: $lastSeenAt, createdAt: $createdAt, endpoints: $endpoints)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.houseId, houseId) || other.houseId == houseId) &&
            (identical(other.roomId, roomId) || other.roomId == roomId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.serialNo, serialNo) ||
                other.serialNo == serialNo) &&
            (identical(other.bleMac, bleMac) || other.bleMac == bleMac) &&
            (identical(other.isOnline, isOnline) ||
                other.isOnline == isOnline) &&
            (identical(other.lastSeenAt, lastSeenAt) ||
                other.lastSeenAt == lastSeenAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality()
                .equals(other._endpoints, _endpoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      houseId,
      roomId,
      name,
      serialNo,
      bleMac,
      isOnline,
      lastSeenAt,
      createdAt,
      const DeepCollectionEquality().hash(_endpoints));

  /// Create a copy of DeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceModelImplCopyWith<_$DeviceModelImpl> get copyWith =>
      __$$DeviceModelImplCopyWithImpl<_$DeviceModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DeviceModelImplToJson(
      this,
    );
  }
}

abstract class _DeviceModel implements DeviceModel {
  const factory _DeviceModel(
      {@JsonKey(name: '_id') required final String id,
      required final String houseId,
      required final String roomId,
      required final String name,
      final String? serialNo,
      final String? bleMac,
      final bool? isOnline,
      final DateTime? lastSeenAt,
      final DateTime? createdAt,
      final List<DeviceEndpointModel>? endpoints}) = _$DeviceModelImpl;

  factory _DeviceModel.fromJson(Map<String, dynamic> json) =
      _$DeviceModelImpl.fromJson;

  @override
  @JsonKey(name: '_id')
  String get id;
  @override
  String get houseId;
  @override
  String get roomId;
  @override
  String get name;
  @override
  String? get serialNo;
  @override
  String? get bleMac;
  @override
  bool? get isOnline;
  @override
  DateTime? get lastSeenAt;
  @override
  DateTime? get createdAt;
  @override
  List<DeviceEndpointModel>? get endpoints;

  /// Create a copy of DeviceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceModelImplCopyWith<_$DeviceModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DeviceEndpointModel _$DeviceEndpointModelFromJson(Map<String, dynamic> json) {
  return _DeviceEndpointModel.fromJson(json);
}

/// @nodoc
mixin _$DeviceEndpointModel {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;

  /// value có thể là int hoặc object {temperature, humidity}
  @DeviceEndpointValueConverter()
  DeviceEndpointValue get value => throw _privateConstructorUsedError;
  @JsonKey(name: 'lastUpdated')
  DateTime? get lastUpdated => throw _privateConstructorUsedError;

  /// Serializes this DeviceEndpointModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DeviceEndpointModelCopyWith<DeviceEndpointModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceEndpointModelCopyWith<$Res> {
  factory $DeviceEndpointModelCopyWith(
          DeviceEndpointModel value, $Res Function(DeviceEndpointModel) then) =
      _$DeviceEndpointModelCopyWithImpl<$Res, DeviceEndpointModel>;
  @useResult
  $Res call(
      {int id,
      String name,
      String type,
      @DeviceEndpointValueConverter() DeviceEndpointValue value,
      @JsonKey(name: 'lastUpdated') DateTime? lastUpdated});

  $DeviceEndpointValueCopyWith<$Res> get value;
}

/// @nodoc
class _$DeviceEndpointModelCopyWithImpl<$Res, $Val extends DeviceEndpointModel>
    implements $DeviceEndpointModelCopyWith<$Res> {
  _$DeviceEndpointModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? value = null,
    Object? lastUpdated = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as DeviceEndpointValue,
      lastUpdated: freezed == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DeviceEndpointValueCopyWith<$Res> get value {
    return $DeviceEndpointValueCopyWith<$Res>(_value.value, (value) {
      return _then(_value.copyWith(value: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DeviceEndpointModelImplCopyWith<$Res>
    implements $DeviceEndpointModelCopyWith<$Res> {
  factory _$$DeviceEndpointModelImplCopyWith(_$DeviceEndpointModelImpl value,
          $Res Function(_$DeviceEndpointModelImpl) then) =
      __$$DeviceEndpointModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String type,
      @DeviceEndpointValueConverter() DeviceEndpointValue value,
      @JsonKey(name: 'lastUpdated') DateTime? lastUpdated});

  @override
  $DeviceEndpointValueCopyWith<$Res> get value;
}

/// @nodoc
class __$$DeviceEndpointModelImplCopyWithImpl<$Res>
    extends _$DeviceEndpointModelCopyWithImpl<$Res, _$DeviceEndpointModelImpl>
    implements _$$DeviceEndpointModelImplCopyWith<$Res> {
  __$$DeviceEndpointModelImplCopyWithImpl(_$DeviceEndpointModelImpl _value,
      $Res Function(_$DeviceEndpointModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? value = null,
    Object? lastUpdated = freezed,
  }) {
    return _then(_$DeviceEndpointModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as DeviceEndpointValue,
      lastUpdated: freezed == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DeviceEndpointModelImpl implements _DeviceEndpointModel {
  const _$DeviceEndpointModelImpl(
      {required this.id,
      required this.name,
      required this.type,
      @DeviceEndpointValueConverter() required this.value,
      @JsonKey(name: 'lastUpdated') this.lastUpdated});

  factory _$DeviceEndpointModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DeviceEndpointModelImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String type;

  /// value có thể là int hoặc object {temperature, humidity}
  @override
  @DeviceEndpointValueConverter()
  final DeviceEndpointValue value;
  @override
  @JsonKey(name: 'lastUpdated')
  final DateTime? lastUpdated;

  @override
  String toString() {
    return 'DeviceEndpointModel(id: $id, name: $name, type: $type, value: $value, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeviceEndpointModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, type, value, lastUpdated);

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DeviceEndpointModelImplCopyWith<_$DeviceEndpointModelImpl> get copyWith =>
      __$$DeviceEndpointModelImplCopyWithImpl<_$DeviceEndpointModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DeviceEndpointModelImplToJson(
      this,
    );
  }
}

abstract class _DeviceEndpointModel implements DeviceEndpointModel {
  const factory _DeviceEndpointModel(
      {required final int id,
      required final String name,
      required final String type,
      @DeviceEndpointValueConverter() required final DeviceEndpointValue value,
      @JsonKey(name: 'lastUpdated')
      final DateTime? lastUpdated}) = _$DeviceEndpointModelImpl;

  factory _DeviceEndpointModel.fromJson(Map<String, dynamic> json) =
      _$DeviceEndpointModelImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get type;

  /// value có thể là int hoặc object {temperature, humidity}
  @override
  @DeviceEndpointValueConverter()
  DeviceEndpointValue get value;
  @override
  @JsonKey(name: 'lastUpdated')
  DateTime? get lastUpdated;

  /// Create a copy of DeviceEndpointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DeviceEndpointModelImplCopyWith<_$DeviceEndpointModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DeviceEndpointValue {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int v) switchValue,
    required TResult Function(double temperature, double humidity) dht11Value,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int v)? switchValue,
    TResult? Function(double temperature, double humidity)? dht11Value,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int v)? switchValue,
    TResult Function(double temperature, double humidity)? dht11Value,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SwitchValue value) switchValue,
    required TResult Function(Dht11Value value) dht11Value,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SwitchValue value)? switchValue,
    TResult? Function(Dht11Value value)? dht11Value,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SwitchValue value)? switchValue,
    TResult Function(Dht11Value value)? dht11Value,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeviceEndpointValueCopyWith<$Res> {
  factory $DeviceEndpointValueCopyWith(
          DeviceEndpointValue value, $Res Function(DeviceEndpointValue) then) =
      _$DeviceEndpointValueCopyWithImpl<$Res, DeviceEndpointValue>;
}

/// @nodoc
class _$DeviceEndpointValueCopyWithImpl<$Res, $Val extends DeviceEndpointValue>
    implements $DeviceEndpointValueCopyWith<$Res> {
  _$DeviceEndpointValueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$SwitchValueImplCopyWith<$Res> {
  factory _$$SwitchValueImplCopyWith(
          _$SwitchValueImpl value, $Res Function(_$SwitchValueImpl) then) =
      __$$SwitchValueImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int v});
}

/// @nodoc
class __$$SwitchValueImplCopyWithImpl<$Res>
    extends _$DeviceEndpointValueCopyWithImpl<$Res, _$SwitchValueImpl>
    implements _$$SwitchValueImplCopyWith<$Res> {
  __$$SwitchValueImplCopyWithImpl(
      _$SwitchValueImpl _value, $Res Function(_$SwitchValueImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? v = null,
  }) {
    return _then(_$SwitchValueImpl(
      null == v
          ? _value.v
          : v // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$SwitchValueImpl implements SwitchValue {
  const _$SwitchValueImpl(this.v);

  @override
  final int v;

  @override
  String toString() {
    return 'DeviceEndpointValue.switchValue(v: $v)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SwitchValueImpl &&
            (identical(other.v, v) || other.v == v));
  }

  @override
  int get hashCode => Object.hash(runtimeType, v);

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SwitchValueImplCopyWith<_$SwitchValueImpl> get copyWith =>
      __$$SwitchValueImplCopyWithImpl<_$SwitchValueImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int v) switchValue,
    required TResult Function(double temperature, double humidity) dht11Value,
  }) {
    return switchValue(v);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int v)? switchValue,
    TResult? Function(double temperature, double humidity)? dht11Value,
  }) {
    return switchValue?.call(v);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int v)? switchValue,
    TResult Function(double temperature, double humidity)? dht11Value,
    required TResult orElse(),
  }) {
    if (switchValue != null) {
      return switchValue(v);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SwitchValue value) switchValue,
    required TResult Function(Dht11Value value) dht11Value,
  }) {
    return switchValue(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SwitchValue value)? switchValue,
    TResult? Function(Dht11Value value)? dht11Value,
  }) {
    return switchValue?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SwitchValue value)? switchValue,
    TResult Function(Dht11Value value)? dht11Value,
    required TResult orElse(),
  }) {
    if (switchValue != null) {
      return switchValue(this);
    }
    return orElse();
  }
}

abstract class SwitchValue implements DeviceEndpointValue {
  const factory SwitchValue(final int v) = _$SwitchValueImpl;

  int get v;

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SwitchValueImplCopyWith<_$SwitchValueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$Dht11ValueImplCopyWith<$Res> {
  factory _$$Dht11ValueImplCopyWith(
          _$Dht11ValueImpl value, $Res Function(_$Dht11ValueImpl) then) =
      __$$Dht11ValueImplCopyWithImpl<$Res>;
  @useResult
  $Res call({double temperature, double humidity});
}

/// @nodoc
class __$$Dht11ValueImplCopyWithImpl<$Res>
    extends _$DeviceEndpointValueCopyWithImpl<$Res, _$Dht11ValueImpl>
    implements _$$Dht11ValueImplCopyWith<$Res> {
  __$$Dht11ValueImplCopyWithImpl(
      _$Dht11ValueImpl _value, $Res Function(_$Dht11ValueImpl) _then)
      : super(_value, _then);

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? temperature = null,
    Object? humidity = null,
  }) {
    return _then(_$Dht11ValueImpl(
      temperature: null == temperature
          ? _value.temperature
          : temperature // ignore: cast_nullable_to_non_nullable
              as double,
      humidity: null == humidity
          ? _value.humidity
          : humidity // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$Dht11ValueImpl implements Dht11Value {
  const _$Dht11ValueImpl({required this.temperature, required this.humidity});

  @override
  final double temperature;
  @override
  final double humidity;

  @override
  String toString() {
    return 'DeviceEndpointValue.dht11Value(temperature: $temperature, humidity: $humidity)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$Dht11ValueImpl &&
            (identical(other.temperature, temperature) ||
                other.temperature == temperature) &&
            (identical(other.humidity, humidity) ||
                other.humidity == humidity));
  }

  @override
  int get hashCode => Object.hash(runtimeType, temperature, humidity);

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$Dht11ValueImplCopyWith<_$Dht11ValueImpl> get copyWith =>
      __$$Dht11ValueImplCopyWithImpl<_$Dht11ValueImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int v) switchValue,
    required TResult Function(double temperature, double humidity) dht11Value,
  }) {
    return dht11Value(temperature, humidity);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int v)? switchValue,
    TResult? Function(double temperature, double humidity)? dht11Value,
  }) {
    return dht11Value?.call(temperature, humidity);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int v)? switchValue,
    TResult Function(double temperature, double humidity)? dht11Value,
    required TResult orElse(),
  }) {
    if (dht11Value != null) {
      return dht11Value(temperature, humidity);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(SwitchValue value) switchValue,
    required TResult Function(Dht11Value value) dht11Value,
  }) {
    return dht11Value(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(SwitchValue value)? switchValue,
    TResult? Function(Dht11Value value)? dht11Value,
  }) {
    return dht11Value?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(SwitchValue value)? switchValue,
    TResult Function(Dht11Value value)? dht11Value,
    required TResult orElse(),
  }) {
    if (dht11Value != null) {
      return dht11Value(this);
    }
    return orElse();
  }
}

abstract class Dht11Value implements DeviceEndpointValue {
  const factory Dht11Value(
      {required final double temperature,
      required final double humidity}) = _$Dht11ValueImpl;

  double get temperature;
  double get humidity;

  /// Create a copy of DeviceEndpointValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$Dht11ValueImplCopyWith<_$Dht11ValueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
