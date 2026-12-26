/// L2-093 — the delete of a record opened from the search: the ref of its hit
/// names the store it was read from, and the store's own delete (the one the
/// chat or the screens use) takes exactly this record with what was made of
/// it (day cells, the capture it came from, the journal's undo data).
///
/// Offered only where the app can take the one record alone. A record of
/// another kind is shown without it ([FoundRecordDelete.offered]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart'
    show surfaceKey;
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

enum FoundDeleteResult {
  /// The record is gone, read again to be sure.
  deleted,

  /// It was already gone, or it is not the active owner's.
  gone,

  /// Begun and not finished: the next start of the app finishes it.
  unfinished,

  /// Nothing was deleted.
  notDone,
}

/// Lists of the health store, by the part name of their refs.
const _healthLists = {
  'workouts': 'workouts_list',
  'cardio': 'cardio_list',
  'nutrition': 'nutrition_list',
  'bloodTests': 'bloodTests_list',
  'medDocs': 'medDocs_list',
  'medications': 'medications_list',
  'mood': 'mood_list',
  'medsPlan': 'health_meds_management',
  'trainingPlan': 'health_training_programs',
  'eatingPlan': 'health_nutrition_plans',
  'healthRoutine': 'health_routines',
};

/// `part:id` of [rest], or null.
(String, String)? _split(String rest) {
  final sep = rest.indexOf(':');
  return sep <= 0 || sep == rest.length - 1
      ? null
      : (rest.substring(0, sep), rest.substring(sep + 1));
}

class FoundRecordDelete {
  FoundRecordDelete(this._ref);
  final Ref _ref;

  static DateTime _date(int day) =>
      DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);

  /// Whether the delete of [hit] also takes other records (an asset with its
  /// records and reminders): the question says so.
  static bool takesMore(SearchHit hit) =>
      hit.ref.startsWith('table:physical_assets:');

  /// Whether the app can take this one record alone.
  Future<bool> offered(SearchHit hit) async => await _deleter(hit) != null;

  /// Deletes [hit] of [owner], the owner it was opened under.
  Future<FoundDeleteResult> delete(SearchHit hit, {required String owner}) =>
      AccountSwitchBarrier.hold(() async {
        final index = _ref.read(searchIndexProvider);
        Future<bool> there() async =>
            await index.open(
              hit.ref,
              owner: owner,
              enabledMask: SearchSensitive.all,
            ) !=
            null;
        bool ownerNow() => RecordErasureHook.currentOwnerRef() == owner;
        var unfinished = false;
        try {
          if (!ownerNow() || !await there()) return FoundDeleteResult.gone;
          final run = await _deleter(hit);
          // The account may have changed while it was read.
          if (run == null || !ownerNow()) return FoundDeleteResult.notDone;
          final done = await run(() => unfinished = true);
          if (!ownerNow()) return FoundDeleteResult.unfinished;
          // An earlier mood may stand again under the same day: the eraser's
          // word counts there; everywhere else the record is read again.
          if (done ?? !await there()) return FoundDeleteResult.deleted;
          return FoundDeleteResult.notDone;
        } catch (e) {
          debugPrint('found_record_delete: ${e.runtimeType}');
          return unfinished
              ? FoundDeleteResult.unfinished
              : FoundDeleteResult.notDone;
        } finally {
          _ref.read(appRefreshProvider.notifier).bump();
        }
      });

  /// The delete of [hit]'s store; null when there is none for it alone. It
  /// answers true/false when it knows the outcome itself, else null.
  Future<Future<bool?> Function(void Function() onUnfinished)?> _deleter(
    SearchHit hit,
  ) async {
    final colon = hit.ref.indexOf(':');
    if (colon <= 0) return null;
    final rest = hit.ref.substring(colon + 1);
    if (rest.isEmpty) return null;
    final day = _date(hit.day);

    Future<bool?> Function(void Function()) erase(
      Future<CaptureRecordSpec> Function() spec,
    ) => (onUnfinished) async {
      final out = await _ref
          .read(captureRecordEraserProvider)
          .erase(await spec(), onUnfinished: onUnfinished);
      if (out == CaptureEraseOutcome.interrupted) onUnfinished();
      return out == CaptureEraseOutcome.erased;
    };
    Future<bool?> Function(void Function()) plain(
      Future<void> Function() body,
    ) => (_) async {
      await body();
      return null;
    };

    switch (hit.ref.substring(0, colon)) {
      case 'money' || 'moneyday':
        return erase(() async {
          // Only an expense with a journal row counts in the day's spending.
          final counted = await _ref
              .read(captureEraseStoresProvider)
              .journalHas(rest);
          return CaptureRecordSpec(
            kind: counted ? EraseKind.expense : EraseKind.income,
            day: day,
            entryId: rest,
            ownerRef: hit.ownerNow,
            candidateId: await _captureOf(rest),
          );
        });
      case 'health':
        // One number of a whole day's row: not a record of its own.
        if (rest.startsWith('log:')) return null;
        return erase(() async {
          final entries = await _ref
              .read(captureEraseStoresProvider)
              .healthEntries(day);
          final type = entries
              .where((e) => e.id == rest)
              .firstOrNull
              ?.trackerType;
          return CaptureRecordSpec(
            kind: switch (type) {
              TrackerTypes.hydrationMl => EraseKind.water,
              TrackerTypes.sleepTstMin => EraseKind.sleep,
              _ => EraseKind.entry,
            },
            day: day,
            entryId: rest,
            ownerRef: hit.ownerNow,
            candidateId: await _captureOf(rest),
          );
        });
      case 'brain':
        if (!rest.startsWith('mood:')) return null;
        final cell = await _ref.read(brainServiceProvider).repo.cellById(rest);
        final value = cell?.data['value'];
        if (cell == null || value is! num) return null;
        // A mood of the day form, or one with the person's own words, is not
        // the eraser's to take.
        final own = undoMood(
          cell,
          (c) => identical(c, cell) && c.data['source'] == 'quick_capture',
        );
        if (own.state != MoodUndo.done) return null;
        return erase(
          () async => CaptureRecordSpec(
            kind: EraseKind.mood,
            day: day,
            amount: value.toDouble(),
            ownerRef: hit.ownerNow,
            candidateId: await _moodCaptureOf(day, value.toDouble()),
          ),
        );
      case 'journal':
        return plain(
          () => _ref.read(journalProvider.notifier).deleteEntry(rest),
        );
      case 'tracker':
        return plain(() => TrackerEntryWriter.deleteEntry(rest));
      case 'plan':
        return plain(() => TrackerPlanWriter.deletePlan(rest));
      case 'gratitude':
        return plain(
          () =>
              const GratitudeJournalStore().writeDay(rest, const ['', '', '']),
        );
      case 'box':
        final at = _split(rest);
        return at == null ? null : _box(at.$1, at.$2, hit, erase, plain);
      case 'table':
        final at = _split(rest);
        final body = at == null ? null : _table(at.$1, at.$2);
        return body == null ? null : plain(body);
      default:
        return null;
    }
  }

  Future<Future<bool?> Function(void Function())?> _box(
    String part,
    String id,
    SearchHit hit,
    Future<bool?> Function(void Function()) Function(
      Future<CaptureRecordSpec> Function(),
    )
    erase,
    Future<bool?> Function(void Function()) Function(Future<void> Function())
    plain,
  ) async {
    if (_healthLists[part] case final String key) {
      return plain(() => _removeFromHealthList(key, id));
    }
    switch (part) {
      case 'medsDay':
        final at = _split(id);
        return at == null
            ? null
            : plain(() => _removeFromHealthList(at.$1, at.$2));
      case 'bloodwork':
        return erase(
          () async => CaptureRecordSpec(
            kind: EraseKind.lab,
            day: _date(hit.day),
            labId: id,
            ownerRef: hit.ownerNow,
          ),
        );
      case 'habit':
        final habits = _ref.read(habitRepositoryProvider);
        // Its days would go with it (the chat does not offer it either).
        return habits.getLogsForHabit(id).isEmpty
            ? plain(() async {
                if (habits.getLogsForHabit(id).isNotEmpty) return;
                await _ref.read(habitProvider.notifier).deleteHabit(id);
              })
            : null;
      case 'habitLog':
        return plain(
          () => BackupLifecycle.run((_) async {
            await OwnedRecordStores.habitLogs
                .view(ScopeService.currentScope())
                .delete(id);
            _ref.invalidate(habitProvider);
          }),
        );
      case 'quarterlyPlan':
        return plain(
          () => _ref.read(quarterlyPlanProvider.notifier).deletePlan(id),
        );
      case 'lifestyle':
        return plain(() => LifestyleWriter.deleteActivity(id));
      case 'lifecenter':
        return plain(() => _ref.read(lifeCenterRepoProvider).deleteEntry(id));
      case 'eduTask':
        return plain(
          () => _ref.read(educationTaskRepositoryProvider).deleteTask(id),
        );
      case 'eduTracker':
        return plain(
          () => _ref.read(educationTrackerRepositoryProvider).delete(id),
        );
      case 'eduAssignment':
        return plain(
          () => _ref.read(educationTaskEntityRepositoryProvider).delete(id),
        );
      case 'eduTemplate':
        return plain(
          () => _ref.read(routineTemplateRepositoryProvider).delete(id),
        );
      case 'eduPlan':
        return plain(
          () => _ref
              .read(educationPlanRepositoryProvider)
              .deleteByDate(_date(hit.day)),
        );
      default:
        return null;
    }
  }

  Future<void> Function()? _table(String table, String id) => switch (table) {
    'routines' => () => _ref.read(routineRepositoryProvider).softDelete(id),
    'courses' =>
      () => _ref.read(coursesRepositoryProvider).softDeleteCourse(id),
    'physical_assets' =>
      () => _ref.read(assetsRepositoryProvider).softDeleteAsset(id),
    'asset_maintenance_records' => () async {
      await _ref.read(assetsRepositoryProvider).softDeleteRecord(id);
    },
    'asset_reminders' =>
      () => _ref.read(assetsRepositoryProvider).softDeleteReminder(id),
    'subscriptions' =>
      () => _ref.read(financePlanningRepoProvider).deleteSubscription(id),
    'finance_budgets' =>
      () => _ref.read(financePlanningRepoProvider).deleteBudget(id),
    'finance_goals' =>
      () => _ref.read(financePlanningRepoProvider).deleteGoal(id),
    'assets' => () => _ref.read(financePlanningRepoProvider).deleteAsset(id),
    _ => null,
  };

  /// Takes the row [id] out of the health list [key]; every other row, also
  /// one this version cannot read, stays as it is stored.
  Future<void> _removeFromHealthList(String key, String id) =>
      BackupLifecycle.run((_) async {
        final view = HealthRecordsStore.store.view(ScopeService.currentScope());
        final raw = view.get(key);
        final list = raw?['list'];
        if (raw == null || list is! List) return;
        await view.put(key, {
          ...raw,
          'list': [
            for (final e in list)
              if (!(e is Map && e['id'] == id)) e,
          ],
        });
        _ref
          ..invalidate(medsManagementProvider)
          ..invalidate(trainingManagementProvider)
          ..invalidate(nutritionManagementProvider)
          ..invalidate(routineManagementProvider);
      });

  /// The capture the entry [entryId] came from: its id is made of the
  /// capture's key, so its words go with the entry.
  Future<String?> _captureOf(String entryId) async {
    final owner = RecordErasureHook.currentOwnerRef();
    for (final c in await _captures(owner)) {
      final ref = c.sourceRef?.trim();
      if (ref == null || ref.isEmpty) continue;
      final key = surfaceKey(owner, ref);
      if (entryId == key || entryId.startsWith('$key-')) return c.id;
    }
    return null;
  }

  Future<String?> _moodCaptureOf(DateTime day, double value) async {
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${day.year}-${two(day.month)}-${two(day.day)}';
    for (final c in await _captures(RecordErasureHook.currentOwnerRef())) {
      if (c.kind == CandidateKind.mood.name &&
          c.amount == value &&
          c.date == date) {
        return c.id;
      }
    }
    return null;
  }

  Future<List<CaptureCandidateRow>> _captures(String owner) {
    final db = _ref.read(appDatabaseProvider);
    return (db.select(
      db.captureCandidates,
    )..where((t) => t.ownerRef.equals(owner))).get();
  }
}

extension on SearchHit {
  /// The active owner; the caller holds the account switch and has checked
  /// that it is the one the record was opened under.
  String get ownerNow => RecordErasureHook.currentOwnerRef();
}

final foundRecordDeleteProvider = Provider<FoundRecordDelete>(
  FoundRecordDelete.new,
);
