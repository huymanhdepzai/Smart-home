// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DeviceModelImpl _$$DeviceModelImplFromJson(Map<String, dynamic> json) =>
    _$DeviceModelImpl(
      id: json['_id'] as String,
      houseId: json['houseId'] as String,
      roomId: json['roomId'] as String,
      name: json['name'] as String,
      serialNo: json['serialNo'] as String?,
      bleMac: json['bleMac'] as String?,
      isOnline: json['isOnline'] as bool?,
      lastSeenAt: json['lastSeenAt'] == null
          ? null
          : DateTime.parse(json['lastSeenAt'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      endpoints: (json['endpoints'] as List<dynamic>?)
          ?.map((e) => DeviceEndpointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$DeviceModelImplToJson(_$DeviceModelImpl instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'houseId': instance.houseId,
      'roomId': instance.roomId,
      'name': instance.name,
      'serialNo': instance.serialNo,
      'bleMac': instance.bleMac,
      'isOnline': instance.isOnline,
      'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
      'endpoints': instance.endpoints,
    };

_$DeviceEndpointModelImpl _$$DeviceEndpointModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DeviceEndpointModelImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      type: json['type'] as String,
      value: const DeviceEndpointValueConverter().fromJson(json['value']),
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$$DeviceEndpointModelImplToJson(
        _$DeviceEndpointModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
      'value': const DeviceEndpointValueConverter().toJson(instance.value),
      'lastUpdated': instance.lastUpdated?.toIso8601String(),
    };
