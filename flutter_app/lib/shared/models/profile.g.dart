// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  username: json['username'] as String,
  displayName: json['displayName'] as String,
  avatarPath: json['avatarPath'] as String?,
  bio: json['bio'] as String?,
  profileCompletedAt: json['profileCompletedAt'] == null
      ? null
      : DateTime.parse(json['profileCompletedAt'] as String),
  isSuspended: json['isSuspended'] as bool? ?? false,
  isDeleted: json['isDeleted'] as bool? ?? false,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'displayName': instance.displayName,
  'avatarPath': instance.avatarPath,
  'bio': instance.bio,
  'profileCompletedAt': instance.profileCompletedAt?.toIso8601String(),
  'isSuspended': instance.isSuspended,
  'isDeleted': instance.isDeleted,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};
