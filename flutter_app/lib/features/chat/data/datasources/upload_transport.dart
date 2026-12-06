import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tusc/tusc.dart';
import 'package:path/path.dart' as p;
import 'package:cross_file/cross_file.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/config/environment.dart';

class UploadResult {
  final bool isSuccess;
  final String? error;
  UploadResult({required this.isSuccess, this.error});
}

class UploadRequest {
  final String bucket;
  final String path;
  final File file;
  final String mimeType;
  UploadRequest({required this.bucket, required this.path, required this.file, required this.mimeType});
}

abstract class UploadTransport {
  Future<UploadResult> upload({
    required UploadRequest request,
  });
}

class StandardUploadTransport implements UploadTransport {
  final SupabaseClient _client;
  StandardUploadTransport(this._client);

  @override
  Future<UploadResult> upload({required UploadRequest request}) async {
    try {
      await _client.storage.from(request.bucket).upload(
        request.path, 
        request.file, 
        fileOptions: FileOptions(contentType: request.mimeType, upsert: false)
      );
      return UploadResult(isSuccess: true);
    } catch (e) {
      return UploadResult(isSuccess: false, error: e.toString());
    }
  }
}

class TusUploadTransport implements UploadTransport {
  final SupabaseClient _client;
  TusUploadTransport(this._client);

  @override
  Future<UploadResult> upload({required UploadRequest request}) async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) throw Exception("Not authenticated");

      // We use the project's direct TUS endpoint
      // Supabase format: https://[project_ref].supabase.co/storage/v1/upload/resumable
      final tusUrl = '${_client.storage.url}/upload/resumable';
      
      final tempDir = await getTemporaryDirectory();
      final cache = TusPersistentCache(tempDir.path);
      
      final tusClient = TusClient(
        file: XFile(request.file.path),
        url: tusUrl,
        cache: cache,
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'apikey': AppEnvironment.supabaseAnonKey,
        },
        metadata: {
          'bucketName': request.bucket,
          'objectName': request.path,
          'contentType': request.mimeType,
        },
      );

      bool completed = false;
      
      await tusClient.startUpload(
        onComplete: (response) {
          completed = true;
        },
      );

      if (completed) {
        return UploadResult(isSuccess: true);
      } else {
        return UploadResult(isSuccess: false, error: "Upload did not complete");
      }
    } catch (e) {
      return UploadResult(isSuccess: false, error: e.toString());
    }
  }
}
