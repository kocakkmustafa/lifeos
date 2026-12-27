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
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/services/notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_story_writes.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/routines/routine_insights_screen.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart'
    show surfaceKey;
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';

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

/// A delete of one record; it calls its argument once it is begun and written
/// down, and answers null when the record has to be read again to know.
typedef _Delete =
    Future<FoundDeleteResult?> Function(void Function() onUnfinished);

class FoundRecordDelete {
  FoundRecordDelete(this._ref);
  final Ref _ref;

  /// The deletes the app can take back (a study session, L2-094), by the
  /// record: the journal row, the session, and whether its course went along.
  final _undo = <String, ({String journalId, String log, bool course})>{};

  /// Whether the delete of [hit] just now can be taken back.
  bool undoable(SearchHit hit) => _undo.containsKey(hit.ref);

  /// Takes back the delete of [hit] by [owner]: the session, its words and
  /// the course that went with it stand again. False when it is no longer
  /// that owner's turn, it was changed since, or its course is gone.
  Future<bool> undo(SearchHit hit, {required String owner}) =>
      AccountSwitchBarrier.hold(() async {
        final was = _undo.remove(hit.ref);
        final gate = JournaledWriters.current;
        if (was == null ||
            gate == null ||
            RecordErasureHook.currentOwnerRef() != owner) {
          return false;
        }
        try {
          // A session does not come back under a course deleted since.
          if (!was.course &&
              !await StudyStoryWrites(
                _ref.read(appDatabaseProvider),
              ).courseStandsOf(OwnerAtWrite.now(), was.log)) {
            return false;
          }
          return (await gate.undo(was.journalId, ownerRef: owner)).ok;
        } catch (e) {
          debugPrint('found_record_undo: ${e.runtimeType}');
          return false;
        } finally {
          _refreshLists();
        }
      });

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
        // The eraser has written down what is left to do.
        var begun = false;
        _undo.remove(hit.ref);
        try {
          if (!ownerNow() || !await there()) return FoundDeleteResult.gone;
          final run = await _deleter(hit);
          // The account may have changed while it was read.
          if (run == null || !ownerNow()) return FoundDeleteResult.notDone;
          FoundDeleteResult? out;
          try {
            out = await run(() => begun = true);
          } catch (e) {
            debugPrint('found_record_delete: ${e.runtimeType}');
            if (begun) out = FoundDeleteResult.unfinished;
          }
          if (out != null) return out;
          // Read again: the store's word alone is not enough, and a delete
          // that threw may have taken the record all the same.
          return ownerNow() && !await there()
              ? FoundDeleteResult.deleted
              : FoundDeleteResult.notDone;
        } catch (e) {
          debugPrint('found_record_delete: ${e.runtimeType}');
          return FoundDeleteResult.notDone;
        } finally {
          _refreshLists();
        }
      });

  /// The lists of the screens that keep what they read: each is read again.
  /// One nobody has opened costs nothing.
  void _refreshLists() {
    invalidateFinanceProviders(_ref.invalidate);
    for (final ProviderOrFamily list in [
      moodTodayProvider,
      moodHistoryProvider,
      moodRecordsProvider,
      sleepEntriesProvider,
      brainCrossMetricInsightsProvider,
      todayPriorityCardsProvider,
      bloodworkEntriesProvider,
      workoutsProvider,
      cardioSessionsProvider,
      nutritionRecordsForDateProvider,
      bloodTestsProvider,
      medicalDocumentsProvider,
      medicationsV2Provider,
      medsManagementProvider,
      trainingManagementProvider,
      nutritionManagementProvider,
      routineManagementProvider,
      lifeCenterEntriesProvider,
      activeRoutinesProvider,
      routineAnalyticsProvider,
      coursesListProvider,
      todayStudyLogsProvider,
      educationRangeStatsProvider,
      studyHeatmapProvider,
      assetsListProvider,
      assetDueItemsProvider,
      subscriptionsProvider,
    ]) {
      _ref.invalidate(list);
    }
    _ref.read(appRefreshProvider.notifier).bump();
  }

  /// The delete of [hit]'s store; null when there is none for it alone. It
  /// answers the outcome when it knows it itself, else null: read again.
  Future<_Delete?> _deleter(SearchHit hit) async {
    final colon = hit.ref.indexOf(':');
    if (colon <= 0) return null;
    final rest = hit.ref.substring(colon + 1);
    if (rest.isEmpty) return null;
    final day = _date(hit.day);

    _Delete erase(Future<CaptureRecordSpec> Function() spec) =>
        (onUnfinished) async => switch (await _ref
            .read(captureRecordEraserProvider)
            .erase(await spec(), onUnfinished: onUnfinished)) {
          CaptureEraseOutcome.erased => FoundDeleteResult.deleted,
          CaptureEraseOutcome.interrupted => FoundDeleteResult.unfinished,
          CaptureEraseOutcome.blocked => FoundDeleteResult.notDone,
          CaptureEraseOutcome.notFound => null,
        };
    _Delete plain(Future<void> Function() body) => (_) async {
      await body();
      return null;
    };

    switch (hit.ref.substring(0, colon)) {
      case 'money' || 'moneyday':
        return erase(() async {
          final counted = await CaptureRecordEraser.countsAsSpending(
            _ref.read(captureEraseStoresProvider),
            rest,
            day,
          );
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
        // An older form of the entry the day's list does not read has no
        // delete that would find it.
        final entry =
            (await _ref.read(captureEraseStoresProvider).healthEntries(day))
                .where((e) => e.id == rest)
                .firstOrNull;
        if (entry == null) return null;
        return erase(() async {
          return CaptureRecordSpec(
            kind: switch (entry.trackerType) {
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
        final once = erase(
          () async => CaptureRecordSpec(
            kind: EraseKind.mood,
            day: day,
            amount: value.toDouble(),
            ownerRef: hit.ownerNow,
            candidateId: await _moodCaptureOf(cell),
          ),
        );
        // The day has one mood, and an earlier one may stand again under the
        // same id: the telling (its time) says whether the found one is gone.
        // The first call may have finished an older erasure of the day.
        return (onUnfinished) async {
          for (var i = 0; i < 2; i++) {
            final out = await once(onUnfinished);
            if (out != null && out != FoundDeleteResult.deleted) return out;
            final now = await _ref
                .read(brainServiceProvider)
                .repo
                .cellById(rest);
            if (now?.recordedAt != cell.recordedAt) {
              return FoundDeleteResult.deleted;
            }
          }
          return FoundDeleteResult.notDone;
        };
      case 'journal':
        return plain(
          () => _ref.read(journalProvider.notifier).deleteEntry(rest),
        );
      case 'tracker':
        return plain(() => TrackerEntryWriter.deleteEntry(rest));
      case 'plan':
        return plain(() => TrackerPlanWriter.deletePlan(rest));
      case 'gratitude':
        return plain(() async {
          const lines = GratitudeJournalStore();
          // Reading moves lines of an older form in; else they come back.
          await lines.readDay(rest);
          await lines.writeDay(rest, const ['', '', '']);
        });
      case 'reminder':
        return plain(() => NotificationService.removeReminder(rest));
      case 'box':
        final at = _split(rest);
        return at == null ? null : _box(at.$1, at.$2, hit, erase, plain);
      case 'table':
        final at = _split(rest);
        final body = at == null
            ? null
            : _table(at.$1, at.$2) ?? await _storyRow(at.$1, at.$2);
        return body == null ? null : plain(body);
      default:
        return null;
    }
  }

  Future<_Delete?> _box(
    String part,
    String id,
    SearchHit hit,
    _Delete Function(Future<CaptureRecordSpec> Function()) erase,
    _Delete Function(Future<void> Function()) plain,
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
        // Its days would go with it (the chat does not offer it either), also
        // one this version cannot read.
        Future<bool> hasDays() async {
          final days = OwnedRecordStores.habitLogs.view(
            ScopeService.currentScope(),
          );
          await days.open();
          return days.keys.any((k) => k.startsWith('${id}_'));
        }
        return await hasDays()
            ? null
            : plain(() async {
                if (await hasDays()) return;
                await _ref.read(habitProvider.notifier).deleteHabit(id);
              });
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

  /// A row of the tables the story also writes (a plan, a step to it, a study
  /// session, a day of a routine), taken with the story's own delete; null
  /// when it does not stand or the gate is not bound.
  Future<Future<void> Function()?> _storyRow(String table, String id) async {
    final gate = JournaledWriters.current;
    if (gate == null) return null;
    final db = _ref.read(appDatabaseProvider);
    final owner = OwnerAtWrite.now();
    final now = DateTime.now().toUtc();
    final key = 'found-delete-${const Uuid().v4()}';
    switch (table) {
      case 'long_term_goals' || 'goal_progress_logs':
        final writes = LifePlanStoryWrites(db);
        final w = LifePlanStoryWrite(
          gate: gate,
          owner: owner,
          key: key,
          storyRecordId: id,
          source: WriteSource.ui,
          occurredAt: now,
        );
        if (table == 'long_term_goals') {
          return (await writes.activePlans(owner)).any((p) => p.id == id)
              ? () => writes.removePlan(w, now: now)
              : null;
        }
        return await writes.standingStep(owner, id) == null
            ? null
            : () => writes.removeProgress(w, now: now);
      case 'study_daily_logs':
        final writes = StudyStoryWrites(db);
        StudyStoryWrite w(String replaces) => StudyStoryWrite(
          gate: gate,
          owner: owner,
          key: key,
          storyRecordId: id,
          source: WriteSource.ui,
          occurredAt: now,
          op: WriteOp.delete,
          replaces: replaces,
        );
        return () async {
          // A course the app made goes with its first or last session, unless
          // the person keeps something else on it (L2-094).
          final made = await writes.courseMadeBy(owner, id);
          final r = await (made == null
              ? writes.removeSession(w(id), now: now)
              : writes.removeStart(w(made), session: id, now: now));
          if (r.journalId case final String journalId when r.ok) {
            _undo['table:$table:$id'] = (
              journalId: journalId,
              log: id,
              course: made != null,
            );
          }
        };
      case 'routine_logs':
        final log =
            await (db.selectOwn(db.routineLogs)
                  ..where((t) => t.id.equals(id))
                  ..where((t) => t.deletedAt.isNull()))
                .getSingleOrNull();
        if (log == null) return null;
        return () async {
          // What the brain keeps of that day goes first: cut in between, the
          // log still stands and is deleted again.
          await _ref
              .read(brainServiceProvider)
              .repo
              .removeCell('rt:${log.routineId}:${log.date}');
          await RoutineStoryWrites(db).removeLog(
            RoutineStoryWrite(
              gate: gate,
              owner: owner,
              key: key,
              storyRecordId: id,
              source: WriteSource.ui,
              occurredAt: now,
            ),
            logId: id,
            now: now,
          );
        };
      default:
        return null;
    }
  }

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

  /// The capture the mood [cell] was told in: the cell names its key.
  Future<String?> _moodCaptureOf(Cell cell) async {
    final owner = RecordErasureHook.currentOwnerRef();
    for (final c in await _captures(owner)) {
      final ref = c.sourceRef?.trim();
      if (ref == null || ref.isEmpty) continue;
      if (cell.data[kMoodCaptureKey] == surfaceKey(owner, ref)) return c.id;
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
