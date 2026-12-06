import 'package:flutter/foundation.dart';
import 'environment.dart';

class FirebaseConfig {
  static Future<void> initialize() async {
    // Placeholder for push notifications (Firebase Cloud Messaging).
    // Will rely on flavor-specific google-services.json / GoogleService-Info.plist.
    debugPrint('Firebase not configured yet (env: ${AppEnvironment.appEnv}).');
  }
}
