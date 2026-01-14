// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: json['_id'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String?,
      fullName: json['fullName'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'email': instance.email,
      'passwordHash': instance.passwordHash,
      'fullName': instance.fullName,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'phone': instance.phone,
    };
