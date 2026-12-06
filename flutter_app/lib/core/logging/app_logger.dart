import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppLogger extends ProviderObserver {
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

  // Riverpod overrides
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (kReleaseMode) return;
    final msg = 'Provider ${provider.name ?? provider.runtimeType} updated';
    info(msg);
  }

  @override
  void didAddProvider(
      ProviderBase<Object?> provider, Object? value, ProviderContainer container) {
    if (kReleaseMode) return;
    info('Provider ${provider.name ?? provider.runtimeType} added');
  }
}

final appLogger = AppLogger();
