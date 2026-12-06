import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arsh_chat/core/config/environment.dart';
import 'package:flutter/foundation.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    if (Environment.supabaseUrl == 'https://placeholder.supabase.co' ||
        Environment.supabaseAnonKey == 'placeholder_anon_key') {
      // Log warning in real app
      debugPrint('WARNING: Using placeholder Supabase credentials.');
    }

    await Supabase.initialize(
      url: Environment.supabaseUrl,
      publishableKey: Environment.supabaseAnonKey,
      debug: Environment.isDev,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
