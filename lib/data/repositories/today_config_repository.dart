import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';

/// Repository for Today card configuration CRUD and seeding.
///
/// Source of truth: `TodayCardConfigs` Drift table.
class TodayConfigRepository {
  final AppDatabase _db;
  static const _uuid = Uuid();

  TodayConfigRepository(this._db);

  // ── Read ────────────────────────────────────────────────────────────

  /// All configs ordered by position.
  Future<List<TodayCardConfigRow>> getAll() async {
    return (_db.select(
      _db.todayCardConfigs,
    )..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
  }

  /// Enabled configs ordered by position.
  Future<List<TodayCardConfigRow>> getEnabled() async {
    return (_db.select(_db.todayCardConfigs)
          ..where((t) => t.isEnabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
  }

  // ── Write ───────────────────────────────────────────────────────────

  Future<void> upsert(TodayCardConfigsCompanion companion) async {
    await _db.into(_db.todayCardConfigs).insertOnConflictUpdate(companion);
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.todayCardConfigs,
    )..where((t) => t.id.equals(id))).write(
      TodayCardConfigsCompanion(
        isEnabled: Value(enabled),
        disableReason: enabled ? const Value(null) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> softDisable(String id, String reason) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.todayCardConfigs,
    )..where((t) => t.id.equals(id))).write(
      TodayCardConfigsCompanion(
        isEnabled: const Value(false),
        disableReason: Value(reason),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> updatePositions(List<String> orderedIds) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      for (int i = 0; i < orderedIds.length; i++) {
        await (_db.update(
          _db.todayCardConfigs,
        )..where((t) => t.id.equals(orderedIds[i]))).write(
          TodayCardConfigsCompanion(position: Value(i), updatedAt: Value(now)),
        );
      }
    });
  }

  // ── Seed ────────────────────────────────────────────────────────────

  /// Seeds default configs based on enabled modules.
  /// Idempotent — only inserts if table is empty.
  Future<void> seedDefaults(
    Map<String, ModuleConfigStatus> moduleStatuses,
  ) async {
    final existing = await getAll();
    if (existing.isNotEmpty) return; // Already seeded

    final now = DateTime.now().toUtc();
    int pos = 0;

    final defaults = <_DefaultCard>[
      const _DefaultCard('healthWorkout', 'health', 'Workout', true),
      const _DefaultCard('healthDiet', 'health', 'Diet', true),
      const _DefaultCard('healthHydration', 'health', 'Hydration', true),
      const _DefaultCard('healthSleep', 'health', 'Sleep', true),
      const _DefaultCard('healthStress', 'health', 'Stress', false),
      const _DefaultCard('healthMeds', 'health', 'Medications', false),
      const _DefaultCard('educationStudy', 'education', 'Study', true),
      const _DefaultCard('financeQuickEntry', 'finance', 'Finance', true),
      const _DefaultCard('lifeAlignment', 'life', 'Alignment', true),
      const _DefaultCard('aiJournal', 'life', 'AI Journal', false),
    ];

    await _db.batch((batch) {
      for (final d in defaults) {
        final moduleStatus = moduleStatuses[d.module];
        final enabled = moduleStatus != ModuleConfigStatus.disabled;

        batch.insert(
          _db.todayCardConfigs,
          TodayCardConfigsCompanion.insert(
            id: _uuid.v4(),
            cardType: d.cardType,
            module: d.module,
            position: pos++,
            isEnabled: Value(enabled),
            isRequired: Value(d.isRequired),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    });
  }

  /// Seed routine cards from existing Routines table.
  Future<void> seedRoutineCards() async {
    final routines = await _db.selectOwn(_db.routines).get();
    final existing = await getAll();
    final existingRoutineIds = existing
        .where((c) => c.cardType == 'routine')
        .map((c) {
          try {
            final payload = jsonDecode(c.payloadJson) as Map<String, dynamic>;
            return payload['routineId'] as String?;
          } catch (_) {
            return null;
          }
        })
        .whereType<String>()
        .toSet();

    final maxPos = existing.isEmpty
        ? 0
        : existing.map((c) => c.position).reduce((a, b) => a > b ? a : b) + 1;
    int pos = maxPos;

    final now = DateTime.now().toUtc();

    await _db.batch((batch) {
      for (final routine in routines) {
        if (existingRoutineIds.contains(routine.id)) continue;

        batch.insert(
          _db.todayCardConfigs,
          TodayCardConfigsCompanion.insert(
            id: _uuid.v4(),
            cardType: 'routine',
            module: routine.moduleType,
            position: pos++,
            isRequired: Value(routine.critical),
            payloadJson: Value(jsonEncode({'routineId': routine.id})),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    });
  }
}

class _DefaultCard {
  final String cardType;
  final String module;
  final String title;
  final bool isRequired;

  const _DefaultCard(this.cardType, this.module, this.title, this.isRequired);
}
