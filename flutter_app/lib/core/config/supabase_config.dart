import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'environment.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    if (!AppEnvironment.isConfigured) {
      debugPrint(
        'WARNING: Supabase is not configured. Run with '
        '--dart-define-from-file=env/dev.json (see env/dev.example.json).',
      );
    }

    await Supabase.initialize(
      url: AppEnvironment.supabaseUrl,
      publishableKey: AppEnvironment.supabaseAnonKey,
      debug: AppEnvironment.isDev && kDebugMode,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
