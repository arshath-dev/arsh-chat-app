import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    this.error(
      'Provider ${context.provider.name ?? context.provider.runtimeType} failed',
      error,
      stackTrace,
    );
  }
}

final appLogger = AppLogger();
