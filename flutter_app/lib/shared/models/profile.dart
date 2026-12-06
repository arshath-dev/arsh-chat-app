import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// Mirrors a row of `public.profiles`. Database columns are snake_case.
@freezed
abstract class Profile with _$Profile {
  const Profile._();

  const factory Profile({
    required String id,
    String? username,
    String? displayName,
    String? avatarPath,
    String? bio,
    String? profileShareToken,
    @Default(true) bool profileShareEnabled,
    DateTime? profileCompletedAt,
    DateTime? lastSeenAt,
    @Default(false) bool isSuspended,
    @Default(false) bool isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

  bool get isComplete =>
      (username ?? '').isNotEmpty && profileCompletedAt != null;

  String get nameOrUsername =>
      (displayName ?? '').isNotEmpty ? displayName! : (username ?? 'Unknown');
}
