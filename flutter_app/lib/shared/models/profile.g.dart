// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  username: json['username'] as String?,
  displayName: json['display_name'] as String?,
  avatarPath: json['avatar_path'] as String?,
  bio: json['bio'] as String?,
  profileShareToken: json['profile_share_token'] as String?,
  profileShareEnabled: json['profile_share_enabled'] as bool? ?? true,
  profileCompletedAt: json['profile_completed_at'] == null
      ? null
      : DateTime.parse(json['profile_completed_at'] as String),
  lastSeenAt: json['last_seen_at'] == null
      ? null
      : DateTime.parse(json['last_seen_at'] as String),
  isSuspended: json['is_suspended'] as bool? ?? false,
  isDeleted: json['is_deleted'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'display_name': instance.displayName,
  'avatar_path': instance.avatarPath,
  'bio': instance.bio,
  'profile_share_token': instance.profileShareToken,
  'profile_share_enabled': instance.profileShareEnabled,
  'profile_completed_at': instance.profileCompletedAt?.toIso8601String(),
  'last_seen_at': instance.lastSeenAt?.toIso8601String(),
  'is_suspended': instance.isSuspended,
  'is_deleted': instance.isDeleted,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
