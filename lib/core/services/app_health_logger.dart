import 'dart:collection';

import 'package:flutter/foundation.dart';

export 'app_health_persistence.dart'
    show appHealthLoggerProvider, AppHealthLoggerWithPersistence;

enum AppHealthLogLevel { info, warn, error }

@immutable
class AppHealthLogEntry {
  const AppHealthLogEntry({
    required this.level,
    required this.tag,
    required this.message,
    required this.timestamp,
    this.data,
    this.error,
    this.stackTrace,
  });

  final AppHealthLogLevel level;
  final String tag;
  final String message;
  final DateTime timestamp;
  final Map<String, dynamic>? data;
  final Object? error;
  final StackTrace? stackTrace;

  Map<String, dynamic> toMap() {
    return {
      'level': level.name,
      'tag': tag,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      if (data != null) 'data': data,
      if (error != null) 'error': error.toString(),
      if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    };
  }
}

class AppHealthLogger {
  AppHealthLogger({
    this.maxEntries = 500,
    DateTime Function()? nowProvider,
  })  : assert(maxEntries > 0),
        _nowProvider = nowProvider ?? DateTime.now;

  final int maxEntries;
  final DateTime Function() _nowProvider;
  final List<AppHealthLogEntry> _entries = [];

  List<AppHealthLogEntry> get entries => UnmodifiableListView(_entries);

  void logInfo(String tag, String message, {Map<String, dynamic>? data}) {
    _addEntry(
      createEntry(
        AppHealthLogLevel.info,
        tag,
        message,
        data: data,
      ),
    );
  }

  void logWarn(String tag, String message, {Map<String, dynamic>? data}) {
    _addEntry(
      createEntry(
        AppHealthLogLevel.warn,
        tag,
        message,
        data: data,
      ),
    );
  }

  void logError(
    String tag,
    String message,
    Object? error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? data,
  }) {
    _addEntry(
      createEntry(
        AppHealthLogLevel.error,
        tag,
        message,
        data: data,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  List<Map<String, dynamic>> toMaps({int? limit}) {
    if (limit != null && limit <= 0) return const [];
    final items = limit == null || limit >= _entries.length
        ? _entries
        : _entries.sublist(_entries.length - limit);
    return items.map((e) => e.toMap()).toList();
  }

  @protected
  AppHealthLogEntry createEntry(
    AppHealthLogLevel level,
    String tag,
    String message, {
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final normalizedTag = tag.trim().isEmpty ? 'app' : tag.trim();
    return AppHealthLogEntry(
      level: level,
      tag: normalizedTag,
      message: message.trim(),
      timestamp: _nowProvider(),
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _addEntry(AppHealthLogEntry entry) {
    _entries.add(entry);
    final overflow = _entries.length - maxEntries;
    if (overflow > 0) {
      _entries.removeRange(0, overflow);
    }
  }
}
