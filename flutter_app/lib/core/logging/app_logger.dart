import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class AppLogger extends ProviderObserver {
  // Redact potentially sensitive patterns
  final _emailRegex = RegExp(r'[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+');
  final _phoneRegex = RegExp(r'\+?[0-9]{10,15}');
  final _tokenRegex = RegExp(r'(eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+)');

  String _redact(String message) {
    String redacted = message;
    redacted = redacted.replaceAll(_emailRegex, '[REDACTED_EMAIL]');
    redacted = redacted.replaceAll(_phoneRegex, '[REDACTED_PHONE]');
    redacted = redacted.replaceAll(_tokenRegex, '[REDACTED_TOKEN]');
    return redacted;
  }

  void info(String message, [Object? error, StackTrace? stackTrace]) {
    if (kReleaseMode) return; // Disable verbose info logs in production
    debugPrint('INFO: ${_redact(message)}');
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    debugPrint('ERROR: ${_redact(message)}');
    if (error != null) debugPrint('Exception: ${_redact(error.toString())}');
  }

  void warning(String message) {
    debugPrint('WARNING: ${_redact(message)}');
  }

  // Riverpod: only report provider failures; logging every update is noise.
  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    this.error('Provider ${context.provider.name ?? context.provider.runtimeType} failed', error, stackTrace);
  }
}

final appLogger = AppLogger();

/// A short sentence for the user, never raw exception text. Server functions
/// raise readable messages, so those are shown as they are.
String friendlyError(Object error) {
  // Network failures surface as SocketException, or as the http package's
  // ClientException (not a direct dependency, so matched by name).
  final text = error.toString();
  if (error is SocketException ||
      error is TimeoutException ||
      error is AuthRetryableFetchException ||
      text.startsWith('ClientException') ||
      text.contains('SocketException') ||
      text.contains('Failed host lookup')) {
    return 'No internet connection. Please try again.';
  }
  if (error is PostgrestException) {
    if (error.message.contains('incoming_request_exists')) return 'They already sent you a request.';
    return error.message;
  }
  if (error is StorageException) return error.message;
  if (error is AuthException) return error.message;
  return 'Something went wrong. Please try again.';
}
