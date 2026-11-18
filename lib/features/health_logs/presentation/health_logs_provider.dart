import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';

enum HealthLogLevel { info, warn, error }

enum HealthLogFilter { all, error, warn, info }

class HealthLogItem {
  final HealthLogLevel level;
  final DateTime? timestamp;
  final String tag;
  final String message;
  final Map<String, dynamic>? details;
  final String raw;
  final Map<String, dynamic>? rawMap;

  const HealthLogItem({
    required this.level,
    required this.timestamp,
    required this.tag,
    required this.message,
    required this.details,
    required this.raw,
    required this.rawMap,
  });

  Map<String, dynamic> toExportMap() {
    return {
      'level': level.name,
      'timestamp': timestamp?.toIso8601String(),
      'tag': tag,
      'message': message,
      if (details != null) 'details': details,
      'raw': raw,
    };
  }

  static HealthLogItem parse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        final level = _parseLevel(map['level'] ?? map['severity']);
        final timestamp = _parseTimestamp(
          map['timestamp'] ?? map['time'] ?? map['ts'],
        );
        final tag = _readString(map, const ['tag', 'source']) ?? '';
        final message =
            _readString(map, const ['message', 'msg', 'error']) ?? raw;
        final details = _readMap(map, const ['details', 'data']);
        return HealthLogItem(
          level: level,
          timestamp: timestamp,
          tag: tag,
          message: message,
          details: details,
          raw: raw,
          rawMap: map,
        );
      }
    } catch (_) {
      // fall through to warn
    }
    return HealthLogItem(
      level: HealthLogLevel.warn,
      timestamp: null,
      tag: '',
      message: raw,
      details: null,
      raw: raw,
      rawMap: null,
    );
  }
}

class HealthLogsState {
  final List<HealthLogItem> items;
  final HealthLogFilter filter;
  final int limit;

  const HealthLogsState({
    required this.items,
    required this.filter,
    required this.limit,
  });

  HealthLogsState copyWith({
    List<HealthLogItem>? items,
    HealthLogFilter? filter,
    int? limit,
  }) {
    return HealthLogsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      limit: limit ?? this.limit,
    );
  }
}

final healthLogsProvider =
    AsyncNotifierProvider<HealthLogsNotifier, HealthLogsState>(
      HealthLogsNotifier.new,
    );

class HealthLogsNotifier extends AsyncNotifier<HealthLogsState> {
  static const int _limit = 300;
  HealthLogFilter _filter = HealthLogFilter.all;

  @override
  Future<HealthLogsState> build() async {
    final items = await _load();
    return HealthLogsState(items: items, filter: _filter, limit: _limit);
  }

  Future<List<HealthLogItem>> _load() async {
    final rawLogs = await HiveService.getRecentHealthLogJson(limit: _limit);
    return rawLogs.map(HealthLogItem.parse).toList();
  }

  void setFilter(HealthLogFilter filter) {
    _filter = filter;
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(filter: filter));
    }
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    final items = await _load();
    state = AsyncValue.data(
      HealthLogsState(items: items, filter: _filter, limit: _limit),
    );
  }

  Future<void> clear() async {
    await HiveService.clearHealthLogs();
    await reload();
  }
}

HealthLogLevel _parseLevel(Object? raw) {
  final value = raw?.toString().toLowerCase().trim() ?? '';
  switch (value) {
    case 'error':
      return HealthLogLevel.error;
    case 'warn':
    case 'warning':
      return HealthLogLevel.warn;
    case 'info':
      return HealthLogLevel.info;
    default:
      return HealthLogLevel.warn;
  }
}

DateTime? _parseTimestamp(Object? raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  if (raw is num) {
    final value = raw.toInt();
    if (value < 100000000000) {
      return DateTime.fromMillisecondsSinceEpoch(
        value * 1000,
        isUtc: true,
      ).toLocal();
    }
    return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();
  }
  final text = raw.toString().trim();
  if (text.isEmpty) return null;
  final numValue = num.tryParse(text);
  if (numValue != null) {
    return _parseTimestamp(numValue);
  }
  final parsed = DateTime.tryParse(text);
  return parsed?.toLocal();
}

String? _readString(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return null;
}

Map<String, dynamic>? _readMap(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
  }
  return null;
}
