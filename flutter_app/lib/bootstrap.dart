import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/config/firebase_config.dart';
import 'core/config/supabase_config.dart';
import 'core/logging/app_logger.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize backend services
  await SupabaseConfig.initialize();
  await FirebaseConfig.initialize();

  runApp(
    ProviderScope(
      observers: [appLogger],
      child: const ArshChatApp(),
    ),
  );
}
