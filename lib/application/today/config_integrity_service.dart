import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:lifeos/core/database/owned_rows.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/today_integrity_report.dart';

/// Validates Today card configs and normalizes integrity issues.
/// Lives in application so it can use AppDatabase.
class ConfigIntegrityService {
  final AppDatabase _db;

  ConfigIntegrityService(this._db);

  Future<TodayIntegrityReport> normalize() async {
    final configs = await (_db.select(_db.todayCardConfigs)
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();

    final issues = <String>[];
    final routineIds = <String>{};

    try {
      final routines = await _db.selectOwn(_db.routines).get();
      routineIds.addAll(routines.map((r) => r.id));
    } catch (_) {}

    int disabledCount = 0;

    for (final config in configs) {
      final parsed = tryParseTodayCardType(config.cardType);
      if (parsed == null) {
        await _softDisable(config.id, 'unknown_type: ${config.cardType}');
        issues.add('Config ${config.id}: unknown type "${config.cardType}"');
        disabledCount++;
        continue;
      }

      Map<String, dynamic> payload;
      try {
        payload = jsonDecode(config.payloadJson) as Map<String, dynamic>;
      } catch (_) {
        await _softDisable(config.id, 'invalid_payload');
        issues.add('Config ${config.id}: invalid JSON payload');
        disabledCount++;
        continue;
      }

      if (parsed == TodayCardType.routine) {
        final routineId = payload['routineId'] as String?;
        if (routineId == null || !routineIds.contains(routineId)) {
          await _softDisable(config.id, 'missing_routine: $routineId');
          issues.add('Config ${config.id}: routine "$routineId" not found');
          disabledCount++;
          continue;
        }
      }

      if (config.disableReason != null && !config.isEnabled) {
        await _reEnable(config.id);
      }
    }

    await _fixPositions(configs);

    final report = TodayIntegrityReport(
      totalConfigs: configs.length,
      validConfigs: configs.length - disabledCount,
      disabledConfigs: disabledCount,
      issues: issues,
    );

    if (kDebugMode && issues.isNotEmpty) {
      debugPrint('[TodayIntegrity] ${issues.length} issues found: $issues');
    }

    return report;
  }

  Future<void> _softDisable(String id, String reason) async {
    await (_db.update(_db.todayCardConfigs)..where((t) => t.id.equals(id)))
        .write(TodayCardConfigsCompanion(
      isEnabled: const Value(false),
      disableReason: Value(reason),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _reEnable(String id) async {
    await (_db.update(_db.todayCardConfigs)..where((t) => t.id.equals(id)))
        .write(TodayCardConfigsCompanion(
      isEnabled: const Value(true),
      disableReason: const Value(null),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _fixPositions(List<TodayCardConfigRow> configs) async {
    bool needsFix = false;
    final seen = <int>{};
    for (final c in configs) {
      if (seen.contains(c.position)) {
        needsFix = true;
        break;
      }
      seen.add(c.position);
    }

    if (!needsFix) return;

    await _db.transaction(() async {
      for (int i = 0; i < configs.length; i++) {
        if (configs[i].position != i) {
          await (_db.update(_db.todayCardConfigs)
                ..where((t) => t.id.equals(configs[i].id)))
              .write(TodayCardConfigsCompanion(position: Value(i)));
        }
      }
    });
  }
}
