import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Writes user-facing routines into the canonical `Routines` Drift table
/// and their daily check-ins into `RoutineLogs`.
///
/// This is the single entry point for both:
///   - `createFromTemplate` — used by the preset library "Bu Şablonu Kullan"
///     button to turn a [PresetTemplate] into a persisted routine
///   - `createCustom` — used by the Smart Routine Builder (Faz 1.1) for
///     hand-rolled routines
///
/// The canonical schema (see `cross_module_tables.dart`) already supports
/// the fields needed for a v1 release of the unified routine system. The
/// richer sealed `RoutineType` union (Checkbox / Quantity / Duration /
/// TargetByDate) and reminder/stacking metadata will arrive in a later
/// migration (schemaVersion 11 → 12) without touching this repository's
/// public surface — they will extend the optional parameters here.
class RoutineRepository {
  RoutineRepository(this._db, {Uuid? uuid, this.onMutated})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  /// v2 L9.2 mühür fix (P1) — merkezî mutasyon kancası. Her rutin/rutin-log
  /// mutasyonundan (create/complete/skip/update/soft-delete) SONRA çağrılır.
  /// Composition root (`lib/app/di/home_widget_providers.dart`) bunu ana
  /// ekran widget'ını güncellemeye bağlar — bu dosya widget'ı hiç
  /// İMPORT ETMEZ, yalnız bu callback'i tetikler, katman ayrımı böyle
  /// korunur. Yeni bir tamamlama/mutasyon yüzeyi eklendiğinde widget
  /// kablosu unutulamaz — merkezî tetik hepsini kapsar.
  final void Function()? onMutated;

  /// Create a routine from a preset template. The template's domain is
  /// mapped to one of the canonical module strings (`health`, `life`,
  /// `education`, `finance`) so downstream Today/Insights surfaces can
  /// group routines correctly.
  ///
  /// Template metadata (framework, author, totalMinutes, trackerSuggestion,
  /// rationale) is copied into the routine's `metadataJson` under a
  /// `templateSource` namespace so downstream surfaces (detail, list)
  /// can display "Şablon kaynağı: Atomic Habits / James Clear" etc.
  /// without re-fetching the preset.
  ///
  /// Returns the id of the newly inserted routine.
  Future<String> createFromTemplate(PresetTemplate t) async {
    final id = await _insertFromTemplate(t);
    onMutated?.call();
    return id;
  }

  /// Automatic/retried suggestions reuse an active template-backed routine,
  /// preserving its user edits. Explicit library copies may still be created.
  Future<bool> ensureFromTemplate(PresetTemplate t) async {
    final created = await _db.transaction(() async {
      final active = await (_db.selectOwn(
        _db.routines,
      )..where((r) => r.deletedAt.isNull())).get();
      for (final row in active) {
        try {
          final metadata = jsonDecode(row.metadataJson);
          if (metadata is Map &&
              metadata['templateSource'] is Map &&
              metadata['templateSource']['templateId'] == t.id) {
            return false;
          }
        } on FormatException {
          // Malformed older metadata cannot identify a matching template.
        }
      }
      await _insertFromTemplate(t);
      return true;
    });
    if (created) onMutated?.call();
    return created;
  }

  Future<String> _insertFromTemplate(PresetTemplate t) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();

    final templateMetadata = <String, dynamic>{
      'templateId': t.id,
      'templateRationale': t.rationale,
      // Copy every known preset metadata key. The Map shape stays free-form
      // so future preset additions (e.g. `evidenceLevel`) flow through.
      if (t.metadata.isNotEmpty) ...t.metadata,
    };

    await _db
        .into(_db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            moduleType: _moduleTypeForDomain(t.domain),
            name: t.title,
            // v2 L-031(b) — kanonik anahtar; etiket çeviriden gelir.
            frequency: t.duration ?? RoutineFrequency.daily,
            // Kind-streak by default — Gentler Streak / 2026 trend. Strict
            // streak is opt-in via Settings later.
            streakType: const Value('flexible'),
            metadataJson: Value(
              jsonEncode({'templateSource': templateMetadata}),
            ),
            createdAt: now,
            updatedAt: now,
          ),
        );

    return id;
  }

  /// Create a custom routine — no template backing.
  ///
  /// [specificDays] is a list of weekday integers (Mon=1 .. Sun=7) that
  /// will be JSON-encoded into the `specificDays` column. Pass an empty
  /// list when [frequencyType] is `daily`.
  ///
  /// [metadata] is an optional free-form JSON payload merged into the
  /// `metadataJson` column. Used to carry forward `RoutineType` (sealed
  /// union — faz 1.2.1), reminder rules (faz 1.1), tracker link ids
  /// (faz 1.3). Defaults to an empty object so callers can safely
  /// `jsonDecode` the column without null-check ceremony.
  Future<String> createCustom({
    required String name,
    required String moduleType,
    required String frequency,
    String frequencyType = 'daily',
    List<int> specificDays = const [],
    bool critical = false,
    String streakType = 'flexible',
    Map<String, dynamic>? metadata,
  }) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();

    await _db
        .into(_db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            moduleType: moduleType,
            name: name,
            frequency: frequency,
            frequencyType: Value(frequencyType),
            specificDays: Value(jsonEncode(specificDays)),
            critical: Value(critical),
            streakType: Value(streakType),
            metadataJson: Value(jsonEncode(metadata ?? const {})),
            createdAt: now,
            updatedAt: now,
          ),
        );

    onMutated?.call();
    return id;
  }

  /// Active (non-deleted) routines, optionally filtered by module.
  Future<List<Routine>> listActive({String? moduleType}) async {
    final query = _db.selectOwn(_db.routines)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]);
    if (moduleType != null) {
      query.where((r) => r.moduleType.equals(moduleType));
    }
    final rows = await query.get();
    return rows.map(RoutineMapper.fromData).toList();
  }

  /// v2 L9.2 — bugün (veya [day]) tamamlanan DISTINCT rutin sayısı. Ana
  /// ekran widget'ının "X/Y rutin" özetini beslemek için eklendi.
  ///
  /// `markCompleted` her çağrıda yeni bir log satırı ekler (id her seferinde
  /// taze bir UUID — `insertOrReplace` id üzerinden eşleşmediği için aynı
  /// rutin+gün için birden fazla `completed=true` satırı birikebilir), bu
  /// yüzden ham satır sayısı yerine DISTINCT `routineId` sayılır.
  Future<int> countCompletedOn(DateTime day) async {
    final dateStr =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final rows =
        await (_db.selectOwn(_db.routineLogs)..where(
              (l) =>
                  l.date.equals(dateStr) &
                  l.completed.equals(true) &
                  l.deletedAt.isNull(),
            ))
            .get();
    return rows.map((r) => r.routineId).toSet().length;
  }

  /// A log belongs to the owner of its routine: none is written for a routine
  /// that is not one of the person using the app now.
  Future<bool> _isOwn(String routineId) async =>
      await (_db.selectOwn(_db.routines)
            ..where((r) => r.id.equals(routineId))
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// Mark a routine as completed for a specific date.
  ///
  /// NOT idempotent at the row level: [id] is a fresh UUID on every call, so
  /// `InsertMode.insertOrReplace` never actually collides/replaces anything
  /// (replace matches on primary key) — calling this twice for the same
  /// routine+day inserts a SECOND `completed=true` row rather than
  /// overwriting the first. Callers that need a per-day distinct count
  /// (e.g. the home-screen widget summary) must use [countCompletedOn],
  /// which de-duplicates by `routineId`.
  ///
  /// [value] is the per-day numeric record for Quantity / Duration /
  /// TargetByDate routine types (faz 1.2.3). Pass null for Checkbox
  /// routines where only completion matters.
  /// [note] is an optional free-text annotation ("yoğun gün, yarım yaptım").
  Future<void> markCompleted(
    String routineId,
    DateTime date, {
    double? value,
    String? note,
  }) async {
    if (!await _isOwn(routineId)) return;
    final now = DateTime.now().toUtc();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    await _db
        .into(_db.routineLogs)
        .insert(
          RoutineLogsCompanion.insert(
            id: _uuid.v4(),
            routineId: routineId,
            date: dateStr,
            completed: true,
            value: Value(value),
            note: Value(note),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );

    onMutated?.call();
  }

  /// v2 L2.2 — bugünü BİLİNÇLİ ATLA: `completed=false, skipped=true` satırı
  /// düşer. Seri/güç hesabında gün eksen dışı olur (ceza yok) ve gün-sonu
  /// "missed" tespitinden ayrışır. Aynı güne daha sonra markCompleted
  /// çağrılırsa okuma tarafı kuralı gereği completion kazanır.
  Future<void> markSkipped(
    String routineId,
    DateTime date, {
    String? note,
  }) async {
    if (!await _isOwn(routineId)) return;
    final now = DateTime.now().toUtc();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    await _db
        .into(_db.routineLogs)
        .insert(
          RoutineLogsCompanion.insert(
            id: _uuid.v4(),
            routineId: routineId,
            date: dateStr,
            completed: false,
            skipped: const Value(true),
            // v2 L-035 — Loop export'undaki gün notu atlanan günlerde de
            // korunur (markCompleted'le simetrik).
            note: Value(note),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );

    onMutated?.call();
  }

  // NOT (toplu merge 2026-07-24): L8 ve L9 dalları countCompletedOn'u
  // bağımsız eklemişti (birebir aynı semantik) — L8 kopyası burada silindi,
  // kanonik tanım yukarıda (markCompleted'in yanında).

  /// Fetch a single routine by id (or null if soft-deleted / missing).
  Future<Routine?> byId(String id) async {
    final row =
        await (_db.selectOwn(_db.routines)
              ..where((r) => r.id.equals(id) & r.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return RoutineMapper.fromData(row);
  }

  /// Completion logs for a single routine, optionally limited to the last
  /// [days] days (default 365 for the yearly heatmap). Ordered by date ASC
  /// so heatmap rendering can walk forward in time.
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final sinceStr =
        '${since.year}-${since.month.toString().padLeft(2, '0')}-${since.day.toString().padLeft(2, '0')}';
    final query = _db.selectOwn(_db.routineLogs)
      ..where(
        (l) =>
            l.routineId.equals(routineId) &
            l.deletedAt.isNull() &
            l.date.isBiggerOrEqualValue(sinceStr),
      )
      ..orderBy([(l) => OrderingTerm.asc(l.date)]);
    final rows = await query.get();
    return rows.map(RoutineLogMapper.fromData).toList();
  }

  /// Update an existing routine's mutable fields. Only the provided
  /// non-null parameters are written; the rest stay untouched. `updatedAt`
  /// is bumped to now in every call.
  ///
  /// [metadata] performs a FULL REPLACE of the JSON payload — pass the
  /// already-merged map; partial updates should read-modify-write via
  /// [byIdRaw] + [update] in the caller.
  Future<void> update(
    String routineId, {
    String? name,
    String? moduleType,
    String? frequency,
    String? frequencyType,
    List<int>? specificDays,
    bool? critical,
    String? streakType,
    Map<String, dynamic>? metadata,
  }) async {
    final now = DateTime.now().toUtc();
    await (_db.updateOwn(
      _db.routines,
    )..where((r) => r.id.equals(routineId))).write(
      RoutinesCompanion(
        name: name == null ? const Value.absent() : Value(name),
        moduleType: moduleType == null
            ? const Value.absent()
            : Value(moduleType),
        frequency: frequency == null ? const Value.absent() : Value(frequency),
        frequencyType: frequencyType == null
            ? const Value.absent()
            : Value(frequencyType),
        specificDays: specificDays == null
            ? const Value.absent()
            : Value(jsonEncode(specificDays)),
        critical: critical == null ? const Value.absent() : Value(critical),
        streakType: streakType == null
            ? const Value.absent()
            : Value(streakType),
        metadataJson: metadata == null
            ? const Value.absent()
            : Value(jsonEncode(metadata)),
        updatedAt: Value(now),
      ),
    );

    onMutated?.call();
  }

  /// Read the raw `metadataJson` for a routine, decoded into a map.
  /// Returns an empty map if missing/malformed so callers can index safely.
  Future<Map<String, dynamic>> metadataFor(String routineId) async {
    final row =
        await (_db.selectOwn(_db.routines)
              ..where((r) => r.id.equals(routineId))
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return {};
    try {
      final decoded = jsonDecode(row.metadataJson);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  /// Soft-delete a routine. The row stays in the DB for sync/audit; queries
  /// hide it via the `deletedAt IS NULL` filter.
  Future<void> softDelete(String routineId) async {
    final now = DateTime.now().toUtc();
    await (_db.updateOwn(_db.routines)..where((r) => r.id.equals(routineId)))
        .write(RoutinesCompanion(deletedAt: Value(now), updatedAt: Value(now)));

    onMutated?.call();
  }

  /// Map a preset template's [TemplateDomain] to the canonical module
  /// type string used across the app (health / life / education / finance).
  ///
  /// Centralised here so the mapping has a single source of truth — every
  /// new TemplateDomain value must extend this switch to remain exhaustive.
  static String _moduleTypeForDomain(TemplateDomain d) {
    switch (d) {
      case TemplateDomain.workout:
      case TemplateDomain.cardio:
      case TemplateDomain.nutrition:
      case TemplateDomain.supplement:
      case TemplateDomain.breathing:
        return 'health';
      case TemplateDomain.habit:
      case TemplateDomain.meditation:
      case TemplateDomain.gratitude:
        return 'life';
      case TemplateDomain.study:
      case TemplateDomain.pomodoro:
      case TemplateDomain.goal:
        return 'education';
      case TemplateDomain.budget:
      case TemplateDomain.investment:
      case TemplateDomain.debt:
        return 'finance';
      case TemplateDomain.vehicle:
        return 'life';
    }
  }
}

final routineRepositoryProvider = Provider<RoutineRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return RoutineRepository(db);
});
