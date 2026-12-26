import 'dart:convert';
import 'dart:io';

import 'package:lifeos/core/storage/hive_service.dart';

class DiagnosticsBundle {
  final Map<String, dynamic> data;

  const DiagnosticsBundle(this.data);

  String toJson() => jsonEncode(data);
}

Future<DiagnosticsBundle> buildDiagnosticsBundle({
  int maxLogs = 500,
  int maxConflicts = 100,
}) async {
  final now = DateTime.now();
  final appMeta = HiveService.readAppMeta() ?? {};
  final scopedMeta = HiveService.readScopedMeta();
  final schemaVersion = HiveService.readSchemaVersion();
  final logs = HiveService.getRecentLogs(maxLogs);
  final conflicts = HiveService.readConflictAudits(
    limit: maxConflicts,
    older: false,
  );

  final normalizedLogs = logs.map(_normalizeLog).toList();
  final normalizedConflicts = conflicts.map(_normalizeConflict).toList();

  final bundle = {
    'meta': {
      'generatedAt': now.toIso8601String(),
      'appName': 'LifeOS',
      'appVersion': appMeta['appVersion']?.toString(),
      'buildNumber': appMeta['buildNumber']?.toString(),
      'platform': Platform.operatingSystem,
      'locale': Platform.localeName,
      'timezone': now.timeZoneName,
      'schemaVersion': schemaVersion,
    },
    'status': {
      'sync': {
        'enabled': scopedMeta['syncEnabled'] as bool? ?? false,
        'lastSyncAtEpochMs': scopedMeta['lastSyncAtEpochMs'],
        'lastSyncError': scopedMeta['lastSyncError'],
        'conflictsTotal': conflicts.length,
        'conflictsRecent': normalizedConflicts.length,
      },
      'migrations': {
        'lastMigrationAt': appMeta['lastMigrationAt'],
        'lastSelfCheckAt': appMeta['lastSelfCheckAt'],
        'lastSelfCheckSummary': _trimSummary(appMeta['lastSelfCheckSummary']),
      },
    },
    'healthLogs': {'count': normalizedLogs.length, 'items': normalizedLogs},
    'conflictAudits': {
      'count': normalizedConflicts.length,
      'items': normalizedConflicts,
    },
  };

  return DiagnosticsBundle(bundle);
}

String? diagnosticsExportPath() {
  if (!Platform.isMacOS) return null;
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) return null;
  final docs = Directory('$home/Documents');
  final downloads = Directory('$home/Downloads');
  Directory target;
  if (docs.existsSync()) {
    target = docs;
  } else if (downloads.existsSync()) {
    target = downloads;
  } else {
    target = Directory(home);
  }
  final exportDir = Directory('${target.path}/Diagnostics');
  if (!exportDir.existsSync()) {
    exportDir.createSync(recursive: true);
  }
  final ts = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final name =
      'lifeos_diagnostics_'
      '${ts.year}${two(ts.month)}${two(ts.day)}_'
      '${two(ts.hour)}${two(ts.minute)}${two(ts.second)}.json';
  return '${exportDir.path}/$name';
}

Map<String, dynamic> _normalizeLog(Map<String, dynamic> raw) {
  return {
    'level': raw['level']?.toString(),
    'tag': raw['tag']?.toString(),
    'message': _trimString(raw['message']?.toString()),
    'timestamp': raw['timestamp']?.toString(),
    if (raw['data'] is Map)
      'data': _trimMap(Map<String, dynamic>.from(raw['data'] as Map)),
  };
}

Map<String, dynamic> _normalizeConflict(Map<String, dynamic> raw) {
  final fieldDiffs = <String>[];
  if (raw['fieldDiffs'] is List) {
    for (final item in raw['fieldDiffs'] as List) {
      if (item is Map && item['field'] != null) {
        fieldDiffs.add(item['field'].toString());
      }
    }
  }
  return {
    'id': raw['id']?.toString(),
    'entityId': raw['entityId']?.toString(),
    'detectedAt': raw['detectedAt']?.toString(),
    'localUpdatedAt': raw['localUpdatedAt']?.toString(),
    'remoteUpdatedAt': raw['remoteUpdatedAt']?.toString(),
    'strategyUsed': raw['strategyUsed']?.toString(),
    'needsReview': raw['needsReview'] == true,
    'fieldDiffs': fieldDiffs,
  };
}

Object? _trimSummary(Object? summary) {
  if (summary == null) return null;
  if (summary is String) {
    return _trimString(summary, max: 500);
  }
  if (summary is Map) {
    final map = Map<String, dynamic>.from(summary);
    if (map.length > 20) {
      return map.keys.take(20).toList();
    }
    return map;
  }
  return summary.toString();
}

Map<String, dynamic> _trimMap(Map<String, dynamic> map) {
  if (map.length > 20) {
    final trimmed = <String, dynamic>{};
    for (final key in map.keys.take(20)) {
      trimmed[key] = _trimValue(map[key]);
    }
    return trimmed;
  }
  return map.map((key, value) => MapEntry(key, _trimValue(value)));
}

Object? _trimValue(Object? value) {
  if (value == null) return null;
  if (value is String) return _trimString(value);
  return value;
}

String _trimString(String? value, {int max = 300}) {
  if (value == null) return '';
  if (value.length <= max) return value;
  return '${value.substring(0, max)}…';
}
