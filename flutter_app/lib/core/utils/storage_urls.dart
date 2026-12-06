import 'package:supabase_flutter/supabase_flutter.dart';

/// Public URL for an object in the public `avatars` bucket, or null.
String? avatarUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return Supabase.instance.client.storage.from('avatars').getPublicUrl(path);
}
