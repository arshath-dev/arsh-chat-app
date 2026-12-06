import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'secure_storage_service.dart';
import '../logging/app_logger.dart';

class DataCleanupService {
  final SecureStorageService _secureStorage;

  DataCleanupService(this._secureStorage);

  Future<void> executeFullLogoutCleanup(String userId) async {
    appLogger.info('Starting full data cleanup for user ID hash: ${userId.hashCode}');
    
    // 1. Close Realtime subscriptions and background work (handled at app layer)
    // 2. Close Drift streams and DB connections (handled at app layer via Riverpod dispose)
    
    // 3. Delete user-specific Drift database and WAL/SHM files
    await _deleteDriftDatabase(userId);

    // 4. Clear media caches
    await _clearMediaCache();

    // 5. Clear temporary uploads and drafts
    await _clearTemporaryFiles();

    // 6. Clear secure storage (retaining only explicitly approved non-user preferences if needed)
    await _secureStorage.clearAll();

    appLogger.info('Cleanup complete.');
  }

  Future<void> _deleteDriftDatabase(String userId) async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      // Using a namespace/prefix based on user ID to isolate databases
      final dbName = 'arsh_db_$userId.sqlite'; 
      final file = File(p.join(dbFolder.path, dbName));
      
      if (await file.exists()) {
        await file.delete();
      }
      
      // Delete WAL and SHM files
      final walFile = File(p.join(dbFolder.path, '$dbName-wal'));
      if (await walFile.exists()) {
        await walFile.delete();
      }
      
      final shmFile = File(p.join(dbFolder.path, '$dbName-shm'));
      if (await shmFile.exists()) {
        await shmFile.delete();
      }
    } catch (e, st) {
      appLogger.error('Failed to delete Drift database', e, st);
    }
  }

  Future<void> _clearMediaCache() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final mediaDir = Directory(p.join(cacheDir.path, 'media_cache'));
      if (await mediaDir.exists()) {
        await mediaDir.delete(recursive: true);
      }
    } catch (e, st) {
      appLogger.error('Failed to clear media cache', e, st);
    }
  }

  Future<void> _clearTemporaryFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final uploadsDir = Directory(p.join(tempDir.path, 'uploads'));
      if (await uploadsDir.exists()) {
        await uploadsDir.delete(recursive: true);
      }
    } catch (e, st) {
      appLogger.error('Failed to clear temp uploads', e, st);
    }
  }
}
