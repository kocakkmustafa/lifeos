import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/hive_service.dart';

typedef LogEntry = Map<String, dynamic>;

abstract class AppHealthLogger {
  void logInfo(String tag, String message, {Map<String, dynamic>? data});
  void logWarn(String tag, String message, {Map<String, dynamic>? data});
  void logError(
    String tag,
    String message,
    Object error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? data,
  });

  List<LogEntry> get entries;
}

final appHealthLoggerProvider = Provider<AppHealthLogger>((ref) {
  final initialEntries = HiveService.getRecentLogs(200);
  return InMemoryAppHealthLogger(
    maxEntries: 200,
    initialEntries: initialEntries,
    onLogAppended: (entry) => unawaited(HiveService.appendLog(entry)),
  );
});

class InMemoryAppHealthLogger implements AppHealthLogger {
  InMemoryAppHealthLogger({
    int maxEntries = 200,
    List<LogEntry> initialEntries = const [],
    void Function(LogEntry entry)? onLogAppended,
  })  : _maxEntries = maxEntries,
        _onLogAppended = onLogAppended {
    if (initialEntries.isNotEmpty) {
      _entries.addAll(initialEntries.take(_maxEntries));
    }
  }

  final int _maxEntries;
  final List<LogEntry> _entries = [];
  final void Function(LogEntry entry)? _onLogAppended;

  @override
  List<LogEntry> get entries => List.unmodifiable(_entries);

  @override
  void logInfo(String tag, String message, {Map<String, dynamic>? data}) {
    _append(
      level: 'info',
      tag: tag,
      message: message,
      data: data,
    );
  }

  @override
  void logWarn(String tag, String message, {Map<String, dynamic>? data}) {
    _append(
      level: 'warn',
      tag: tag,
      message: message,
      data: data,
    );
  }

  @override
  void logError(
    String tag,
    String message,
    Object error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? data,
  }) {
    _append(
      level: 'error',
      tag: tag,
      message: message,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );
  }

  void _append({
    required String level,
    required String tag,
    required String message,
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    final entry = <String, dynamic>{
      'level': level,
      'tag': tag,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      if (data != null && data.isNotEmpty) 'data': Map<String, dynamic>.from(data),
      if (error != null) 'error': error.toString(),
      if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    };

    _entries.insert(0, entry);
    if (_entries.length > _maxEntries) {
      _entries.removeRange(_maxEntries, _entries.length);
    }
    _onLogAppended?.call(entry);
  }
}
