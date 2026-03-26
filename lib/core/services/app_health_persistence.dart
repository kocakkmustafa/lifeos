import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/app_health_log_persistence_provider.dart';
import 'package:lifeos/core/services/app_health_logger.dart';

class AppHealthLoggerWithPersistence extends AppHealthLogger {
  AppHealthLoggerWithPersistence({
    required Future<void> Function(String) persistLog,
    super.maxEntries,
    super.nowProvider,
  }) : _persistLog = persistLog;

  final Future<void> Function(String) _persistLog;

  @override
  void logInfo(String tag, String message, {Map<String, dynamic>? data}) {
    final entry = createEntry(
      AppHealthLogLevel.info,
      tag,
      message,
      data: data,
    );
    super.logInfo(tag, message, data: data);
    _persist(entry);
  }

  @override
  void logWarn(String tag, String message, {Map<String, dynamic>? data}) {
    final entry = createEntry(
      AppHealthLogLevel.warn,
      tag,
      message,
      data: data,
    );
    super.logWarn(tag, message, data: data);
    _persist(entry);
  }

  @override
  void logError(
    String tag,
    String message,
    Object? error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? data,
  }) {
    final entry = createEntry(
      AppHealthLogLevel.error,
      tag,
      message,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
    super.logError(tag, message, error, stackTrace, data: data);
    _persist(entry);
  }

  void _persist(AppHealthLogEntry entry) {
    final payload = jsonEncode(entry.toMap());
    try {
      unawaited(_persistLog(payload));
    } catch (_) {
      // Swallow persistence errors.
    }
  }
}

final appHealthLoggerProvider = Provider<AppHealthLogger>((ref) {
  final persistLog = ref.read(appHealthLogPersistFnProvider);
  return AppHealthLoggerWithPersistence(persistLog: persistLog);
});
