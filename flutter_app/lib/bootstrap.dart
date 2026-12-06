import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arsh_chat/core/config/supabase_config.dart';
import 'package:arsh_chat/core/config/firebase_config.dart';
import 'package:arsh_chat/app/app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize backend services
  await SupabaseConfig.initialize();
  await FirebaseConfig.initialize();

  // Setup local Drift database, secure storage etc. here later

  runApp(
    const ProviderScope(
      child: ArshApp(),
    ),
  );
}
