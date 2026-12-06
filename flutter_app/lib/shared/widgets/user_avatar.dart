import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/utils/storage_urls.dart';

/// Circle avatar from an `avatars` bucket path, falling back to an initial.
class UserAvatar extends StatelessWidget {
  final String? avatarPath;
  final String name;
  final double radius;

  const UserAvatar({super.key, required this.avatarPath, required this.name, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl(avatarPath);
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundImage: url == null ? null : CachedNetworkImageProvider(url),
      child: Text(
        initial,
        style: TextStyle(fontSize: radius * 0.8, color: scheme.onPrimaryContainer, fontWeight: FontWeight.w600),
      ),
    );
  }
}
