class AppEnvironment {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://10.0.2.2:54321', // Default to local supabase for Android emulator
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'placeholder_anon_key',
  );

  static Future<void> load() async {
    // Optionally load from flutter_dotenv if needed later, 
    // for now we rely on --dart-define which is synchronous.
  }
}
