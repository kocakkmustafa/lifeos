import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/app_health_log_persistence_provider.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

class AppHealthLoggerWithPersistence extends AppHealthLogger {
  AppHealthLoggerWithPersistence({
    required Future<void> Function(String) persistLog,
    super.maxEntries,
    super.nowProvider,
  }) : _persistLog = persistLog;

  final Future<void> Function(String) _persistLog;
  final _lifetime = PrivateDataLifetime();

  void dispose() {
    _lifetime.dispose();
    clear();
  }

  @override
  void logInfo(String tag, String message, {Map<String, dynamic>? data}) {
    if (!_lifetime.isCurrent) return;
    final entry = createEntry(AppHealthLogLevel.info, tag, message, data: data);
    super.logInfo(tag, message, data: data);
    unawaited(_persist(entry));
  }

  @override
  void logWarn(String tag, String message, {Map<String, dynamic>? data}) {
    if (!_lifetime.isCurrent) return;
    final entry = createEntry(AppHealthLogLevel.warn, tag, message, data: data);
    super.logWarn(tag, message, data: data);
    unawaited(_persist(entry));
  }

  @override
  void logError(
    String tag,
    String message,
    Object? error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? data,
  }) {
    if (!_lifetime.isCurrent) return;
    final entry = createEntry(
      AppHealthLogLevel.error,
      tag,
      message,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
    super.logError(tag, message, error, stackTrace, data: data);
    unawaited(_persist(entry));
  }

  Future<void> _persist(AppHealthLogEntry entry) async {
    try {
      final payload = jsonEncode(entry.toMap());
      await _lifetime.run(() => _persistLog(payload));
    } catch (_) {
      // Best-effort diagnostics cannot revive old data or escape asynchronously.
    }
  }
}

final appHealthLoggerProvider = Provider<AppHealthLogger>((ref) {
  final persistLog = ref.read(appHealthLogPersistFnProvider);
  final logger = AppHealthLoggerWithPersistence(persistLog: persistLog);
  ref.onDispose(logger.dispose);
  return logger;
});
