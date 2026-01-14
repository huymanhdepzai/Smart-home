// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'house_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HouseModelImpl _$$HouseModelImplFromJson(Map<String, dynamic> json) =>
    _$HouseModelImpl(
      id: json['_id'] as String,
      ownerId: json['ownerId'] as String?,
      name: json['name'] as String,
      address: json['address'] as String,
      mapId: json['mapId'] as String,
      createdAt: json['createdAt'] as String?,
    );

Map<String, dynamic> _$$HouseModelImplToJson(_$HouseModelImpl instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'ownerId': instance.ownerId,
      'name': instance.name,
      'address': instance.address,
      'mapId': instance.mapId,
      'createdAt': instance.createdAt,
    };
