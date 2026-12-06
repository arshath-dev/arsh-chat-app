import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Keys
  static const String _keyInstallationId = 'installation_id';
  static const String _keyAppLockConfig = 'app_lock_config';
  static const String _keyLastUserId = 'last_user_id';

  Future<void> saveInstallationId(String id) async {
    await _secureStorage.write(key: _keyInstallationId, value: id);
  }

  Future<String?> getInstallationId() async {
    return await _secureStorage.read(key: _keyInstallationId);
  }

  Future<void> saveLastUserId(String userId) async {
    await _secureStorage.write(key: _keyLastUserId, value: userId);
  }

  Future<String?> getLastUserId() async {
    return await _secureStorage.read(key: _keyLastUserId);
  }

  /// Note: Do not manually persist Supabase Auth tokens here. 
  /// Supabase Auth handles its own persistence via its native/shared preferences adapter.
  /// This service is strictly for non-auth sensitive device values.

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
  }
}
