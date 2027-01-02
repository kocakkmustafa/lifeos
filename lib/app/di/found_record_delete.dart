/// L2-093 — the delete of a record opened from the search: the ref of its hit
/// names the store it was read from, and the store's own delete (the one the
/// chat or the screens use) takes exactly this record with what was made of
/// it (day cells, the capture it came from, the journal's undo data).
///
/// Every kind a person made has a delete here or the screen that lists it
/// (`searchHitPlace`); a test goes over all of them. Without one stay the
/// monthly sums of `portfolio_snapshots`, which the app made and nobody
/// writes any more, and the copies of old rows in the record table (their
/// switch is off): deleting the copy would leave the row it was made of.
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/app/di/found_day_total.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart'
    show studyNameKey;
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/providers/identity_provider.dart';
import 'package:lifeos/core/search/old_row_words.dart' show archiveWords;
import 'package:lifeos/core/search/search_fold.dart';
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
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/program_writes.dart';
import 'package:lifeos/data/repositories/write/routine_story_writes.dart';
import 'package:lifeos/data/repositories/write/study_story_writes.dart';
import 'package:lifeos/data/sources/personal_words_search_source.dart'
    show stockRef;
import 'package:lifeos/domain/migration/legacy_record_convert.dart'
    show rowIdOfSource;
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart'
    show kBrainHealthKinds;
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_invalidate.dart';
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
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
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

/// What the undo of a delete needs: the journal row and its owner, the
/// session of a session's delete and whether its course stood, the name of the
/// course that went and the courses of that name that stood beside it.
typedef _Undo = ({
  String journalId,
  String owner,
  String? log,
  String? course,
  Set<String> twins,
  bool stood,
});

class FoundRecordDelete {
  FoundRecordDelete(this._ref);
  final Ref _ref;

  /// The deletes the app can take back (a study session, a course, L2-094),
  /// by the record.
  final _undo = <String, _Undo>{};
  late final _totals = FoundDayTotals(_ref);

  /// Whether the delete of [hit] just now can be taken back, as far as it is
  /// known: not in front of another account than the one it was made under.
  bool undoable(SearchHit hit) =>
      _undo[hit.ref]?.owner == RecordErasureHook.currentOwnerRef() ||
      _totals.undoable(_cellId(hit));

  static String _cellId(SearchHit hit) =>
      hit.ref.startsWith('brain:') ? hit.ref.substring('brain:'.length) : '';

  /// Takes back the delete of [hit] by [owner]: the session, its words and
  /// the course that went with it (a course: all its sessions) stand again.
  /// False when it is no longer that owner's turn, it was changed since, its
  /// course is gone, or a course of that name was made since. A refused undo
  /// stays and can be asked again while it may still run ([undoable]); one
  /// that ran, whose record was changed or whose course is gone, cannot.
  Future<bool> undo(SearchHit hit, {required String owner}) =>
      AccountSwitchBarrier.hold(() async {
        if (_totals.has(_cellId(hit))) {
          try {
            return await _totals.undo(_cellId(hit), owner: owner);
          } catch (e) {
            debugPrint('found_record_undo: ${e.runtimeType}');
            return false;
          } finally {
            _refreshLists();
          }
        }
        // Taken before the first wait, so that it never runs twice.
        final was = _undo.remove(hit.ref);
        final gate = JournaledWriters.current;
        if (was == null) return false;
        var again = true;
        try {
          if (gate == null || RecordErasureHook.currentOwnerRef() != owner) {
            return false;
          }
          final study = StudyStoryWrites(_ref.read(appDatabaseProvider));
          final now = OwnerAtWrite.now();
          if (was.course case final String name) {
            // No second course of one name, but the ones that stood already.
            final key = studyNameKey(name);
            if ((await study.activeCourses(now)).any(
              (c) => studyNameKey(c.name) == key && !was.twins.contains(c.id),
            )) {
              return false;
            }
          } else if (was.log case final String log
              when was.stood && !await study.courseStandsOf(now, log)) {
            // A session does not come back under a course deleted since.
            again = false;
            return false;
          }
          final r = await gate.undo(was.journalId, ownerRef: owner);
          // Only a storage error may pass; every other answer stays.
          again = r.status == UndoStatus.failed;
          return r.ok;
        } catch (e) {
          debugPrint('found_record_undo: ${e.runtimeType}');
          return false;
        } finally {
          if (again) _undo.putIfAbsent(hit.ref, () => was);
          _refreshLists();
        }
      });

  /// The words of the capture that the entry [entryId] of [owner] came from
  /// go now. For a delete made elsewhere, once its undo is over: after this
  /// the entry can only come back without them. True when they are gone or
  /// there were none; false when it is not [owner]'s turn or they could not
  /// be removed, so that the caller asks again. Not for a mood: its id is its
  /// day, and its cell alone names the capture.
  Future<bool> forgetCapture(String entryId, {required String owner}) =>
      AccountSwitchBarrier.hold(() async {
        if (RecordErasureHook.currentOwnerRef() != owner) return false;
        try {
          await _ref
              .read(captureSentencesProvider)
              .take(owner, entryId, forGood: true);
          return true;
        } catch (e) {
          debugPrint('found_record_capture: ${e.runtimeType}');
          return false;
        }
      });

  static DateTime _date(int day) =>
      DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);

  /// Whether the delete of [hit] also takes other records (an asset with its
  /// records and reminders, a habit with its days, a course with its
  /// sessions): the question says so.
  static bool takesMore(SearchHit hit) =>
      hit.ref.startsWith('table:physical_assets:') ||
      hit.ref.startsWith('table:courses:') ||
      hit.ref.startsWith('box:habit:');

  /// [takesMore] for a hit that can be a record of the record store (L2-229):
  /// its id does not say what it is.
  Future<bool> takesOthers(SearchHit hit) async {
    if (takesMore(hit)) return true;
    if (hit.ref.contains(':')) return false;
    final db = _ref.read(appDatabaseProvider);
    final row =
        await (db.select(db.records)
              ..where((r) => r.ownerRef.equals(OwnerAtWrite.now().ownerRef))
              ..where((r) => r.id.equals(hit.ref)))
            .getSingleOrNull();
    return row?.form == recordFormOfTable('physical_assets')!.form;
  }

  /// Whether the app can take this one record alone.
  Future<bool> offered(SearchHit hit) async => await _deleter(hit) != null;

  /// Deletes [hit] of [owner], the owner it was opened under.
  Future<FoundDeleteResult> delete(SearchHit hit, {required String owner}) =>
      AccountSwitchBarrier.hold(() async {
        final index = _ref.read(searchIndexProvider);
        Future<SearchHit?> read() =>
            index.open(hit.ref, owner: owner, enabledMask: SearchSensitive.all);
        bool ownerNow() => RecordErasureHook.currentOwnerRef() == owner;
        // The eraser has written down what is left to do.
        var begun = false;
        _undo.remove(hit.ref);
        _totals.forget(_cellId(hit));
        try {
          final now = ownerNow() ? await read() : null;
          if (now == null) return FoundDeleteResult.gone;
          // Written anew while the question stood: not what the person saw.
          if (now.body != hit.body) return FoundDeleteResult.notDone;
          final run = await _deleter(hit);
          final moved = await _movedMoneyId(hit.ref);
          // The account may have changed while it was read.
          if (run == null || !ownerNow()) return FoundDeleteResult.notDone;
          FoundDeleteResult? out;
          try {
            out = await run(() => begun = true);
          } catch (e) {
            debugPrint('found_record_delete: ${e.runtimeType}');
            if (begun) out = FoundDeleteResult.unfinished;
          }
          // Read again: the store's word alone is not enough, and a delete
          // that threw may have taken the record all the same.
          out ??= ownerNow() && await read() == null
              ? FoundDeleteResult.deleted
              : FoundDeleteResult.notDone;
          // Words told as a guest, before the record moved to the account.
          // An unfinished delete is finished later, by the entry alone.
          if (out != FoundDeleteResult.notDone && ownerNow()) {
            final at = _split(hit.ref);
            final entry = at == null
                ? moved
                : const {'health', 'money', 'moneyday'}.contains(at.$1)
                ? at.$2
                : null;
            if (entry != null) {
              await _ref
                  .read(captureSentencesProvider)
                  .takeAfterDelete(owner, entry, forGood: true);
            }
          }
          return out;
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
      ...educationProvidersToRefresh,
      weeklyStudyPlanProvider,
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
    _Delete money(String id) => erase(() async {
      final counted = await CaptureRecordEraser.countsAsSpending(
        _ref.read(captureEraseStoresProvider),
        id,
        day,
      );
      return CaptureRecordSpec(
        kind: counted ? EraseKind.expense : EraseKind.income,
        day: day,
        entryId: id,
        ownerRef: hit.ownerNow,
        candidateId: await _captureOf(id),
      );
    });

    if (colon <= 0) return _movedRow(hit.ref, money);

    switch (hit.ref.substring(0, colon)) {
      case 'money' || 'moneyday':
        return money(rest);
      case 'health':
        if (rest.startsWith('log:')) {
          return _dayNumber(rest.substring('log:'.length), plain);
        }
        final entry =
            (await _ref.read(captureEraseStoresProvider).healthEntries(day))
                .where((e) => e.id == rest)
                .firstOrNull;
        // An older form the day's list does not read; the sums of a day are
        // counted when they are read.
        if (entry == null) {
          return plain(
            () => _ref.read(dailyEntryRepositoryProvider).deleteEntry(rest),
          );
        }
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
        if (FoundDayTotals.holds(rest)) {
          return plain(() => _totals.delete(rest));
        }
        if (!rest.startsWith('mood:')) return _brainWords(rest);
        // The day has one mood, whatever is shown of it: one told since is
        // not the one the person saw.
        if (!await _asShown(hit)) return null;
        final cell = await _ref.read(brainServiceProvider).repo.cellById(rest);
        if (cell == null) return null;
        final value = cell.data['value'];
        // A mood of the day form, or one with the person's own words, is not
        // the eraser's to take.
        final own = undoMood(
          cell,
          (c) => identical(c, cell) && c.data['source'] == 'quick_capture',
        );
        if (value is! num || own.state != MoodUndo.done) {
          return _moodWithWords(cell);
        }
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
            if (out != null && out != FoundDeleteResult.deleted) {
              if (out == FoundDeleteResult.unfinished) {
                await _takeMoodWords(cell);
              }
              return out;
            }
            final now = await _ref
                .read(brainServiceProvider)
                .repo
                .cellById(rest);
            if (now?.recordedAt != cell.recordedAt) {
              await _takeMoodWords(cell);
              return FoundDeleteResult.deleted;
            }
          }
          return FoundDeleteResult.notDone;
        };
      case 'brainevent':
        return _brainCells([rest]);
      case 'archive':
        final at = _split(rest);
        return at == null ? null : _archive(at.$1, at.$2, hit, plain);
      case 'stock':
        // Two items may have the same name: the ref names the one that was
        // found.
        return _taken(() async {
          final scope = ScopeService.currentScope();
          bool isIt(String id, Object? name) =>
              name is String && stockRef(name, id: id) == hit.ref;
          for (final MapEntry(key: id, value: item)
              in readSupplementInventoryInScope(scope).entries) {
            if (!isIt(id, item['name'])) continue;
            return removeSupplementInScope(
              scope,
              id,
              (now) => isIt(id, now['name']),
            );
          }
          return 0;
        });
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
        // Its days go with it; the question says so ([takesMore]).
        return plain(() => _ref.read(habitProvider.notifier).deleteHabit(id));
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

  /// Whether [hit] still says what the person was shown.
  Future<bool> _asShown(SearchHit hit) async =>
      (await _ref
              .read(searchIndexProvider)
              .open(
                hit.ref,
                owner: hit.ownerNow,
                enabledMask: SearchSensitive.all,
              ))
          ?.body ==
      hit.body;

  /// A delete that counts what it took.
  static _Delete _taken(Future<int> Function() body) =>
      (_) async => await BackupLifecycle.run((_) => body()) > 0
      ? FoundDeleteResult.deleted
      : null;

  /// A record of a store that has no screen any more.
  Future<_Delete?> _archive(
    String part,
    String id,
    SearchHit hit,
    _Delete Function(Future<void> Function()) plain,
  ) async {
    final scope = ScopeService.currentScope();
    _Delete of(OwnedBox<dynamic> store) =>
        plain(() => BackupLifecycle.run((_) => store.view(scope).delete(id)));
    switch (part) {
      case 'meal':
        return of(OwnedArchiveStores.meals);
      case 'vehicle':
        return of(OwnedArchiveStores.vehicles);
      case 'day':
        return of(OwnedArchiveStores.legacyDaily);
      case 'event':
        return of(OwnedArchiveStores.events);
      case 'snapshot':
        return of(OwnedArchiveStores.snapshots);
      case 'routineDay' || 'fitnessDay':
        return of(HealthRecordsStore.store);
      case 'dayLog':
        // Two lines of one moment share a ref: only the shown one.
        final words = await _asShown(hit) ? _dayLogWords(scope, id) : null;
        return words == null
            ? null
            : _taken(
                () => removeDayLogInScope(
                  scope,
                  (x) =>
                      (x['id'] ?? x['timestamp']) == id &&
                      archiveWords(x).join('\n') == words,
                ),
              );
      case 'okr':
        final at = _split(id);
        // An item without an id is known by its place in the list, which
        // moves when one before it goes.
        return at == null || !await _asShown(hit)
            ? null
            : _taken(() => _removeOkr(scope, at.$1, at.$2));
      default:
        return null;
    }
  }

  static String? _dayLogWords(String scope, String id) {
    for (final x in readDayLogInScope(scope)) {
      if ((x['id'] ?? x['timestamp']) != id) continue;
      final words = archiveWords(x);
      if (words.isNotEmpty) return words.join('\n');
    }
    return null;
  }

  static Future<int> _removeOkr(String scope, String key, String id) async {
    final stored = PersonalMetaBox.read(scope: scope)[key];
    bool isIt(Object? item, int n) {
      final own = item is Map ? item['id'] : null;
      return (own is String ? own : '$n') == id;
    }

    final Object left;
    final int before;
    final int after;
    if (stored is List) {
      final at = [
        for (final (n, x) in stored.indexed)
          if (isIt(x, n)) n,
      ].firstOrNull;
      left = [
        for (final (n, x) in stored.indexed)
          if (n != at) x,
      ];
      (before, after) = (stored.length, (left as List).length);
    } else if (stored is Map) {
      final at = [
        for (final (n, e) in stored.entries.indexed)
          if (isIt(e.value, n)) n,
      ].firstOrNull;
      left = {
        for (final (n, e) in stored.entries.indexed)
          if (n != at) e.key: e.value,
      };
      (before, after) = (stored.length, (left as Map).length);
    } else {
      return 0;
    }
    if (after < before) {
      await PersonalMetaBox.write({key: left}, scope: scope);
    }
    return before - after;
  }

  /// One number of a day's row ([at] is `id:metric`): it is set back to
  /// "not recorded", the other numbers of the day stay.
  Future<_Delete?> _dayNumber(
    String at,
    _Delete Function(Future<void> Function()) plain,
  ) async {
    final sep = at.lastIndexOf(':');
    if (sep <= 0) return null;
    final id = at.substring(0, sep);
    final cleared = switch (at.substring(sep + 1)) {
      'water_ml' => const HealthDailyLogsCompanion(waterMl: Value(0)),
      'sleep_hours' => const HealthDailyLogsCompanion(sleepHours: Value(0)),
      'calories' => const HealthDailyLogsCompanion(caloriesConsumed: Value(0)),
      'protein_g' => const HealthDailyLogsCompanion(protein: Value(0)),
      'carbs_g' => const HealthDailyLogsCompanion(carbs: Value(0)),
      'fats_g' => const HealthDailyLogsCompanion(fats: Value(0)),
      'cardio_minutes' => const HealthDailyLogsCompanion(
        cardioMinutes: Value(0),
      ),
      _ => null,
    };
    if (cleared == null) return null;
    final db = _ref.read(appDatabaseProvider);
    final owner = OwnerAtWrite.now();
    final row =
        await (selectOf(db, owner, db.healthDailyLogs)
              ..where((t) => t.id.equals(id))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) return null;
    return plain(
      () => DayWrites(db).upsertHealthDay(owner, row.date, (saved) {
        if (saved == null || saved.id != id) throw const NotOwnedRecord();
        return saved
            .copyWithCompanion(cleared)
            .toCompanion(true)
            .copyWith(updatedAt: Value(DateTime.now().toUtc()));
      }),
    );
  }

  /// Cells of the brain, each with its vector and relations.
  _Delete _brainCells(Iterable<String> ids) => (_) async {
    for (final id in ids) {
      await _ref.read(captureEraseStoresProvider).removeBrainCell(id);
    }
    return null;
  };

  /// Words of the setup: an illness, an allergy, a medicine, a supplement,
  /// a sentence about oneself or a goal. The same health word kept twice is
  /// found once, so it goes everywhere, also out of the saved profile, from
  /// which the setup would write it again.
  Future<_Delete?> _brainWords(String id) async {
    final repo = _ref.read(brainServiceProvider).repo;
    final cell = await repo.cellById(id);
    if (cell == null) return null;
    if (cell.family != CellFamily.entity) return _brainCells([id]);
    if (!kBrainHealthKinds.contains(cell.kind)) return null;
    final word = searchFold(cell.label.trim());
    bool same(String x) => searchFold(x.trim()) == word;
    final cells = await repo.queryCells(
      family: CellFamily.entity,
      kind: cell.kind,
    );
    final remove = _brainCells([
      for (final c in cells)
        if (same(c.label)) c.id,
    ]);
    return (onUnfinished) async {
      if (HiveService.readUserIdentity()
          case final Map<String, dynamic> saved) {
        final field = switch (cell.kind) {
          'disease' => 'conditions',
          'allergy' => 'allergies',
          'medication' => 'medications',
          _ => 'supplements',
        };
        final health = saved['health'];
        final words = health is Map ? health[field] : null;
        if (words is List && words.any((x) => x is String && same(x))) {
          await HiveService.saveUserIdentity({
            ...saved,
            'health': {
              ...health as Map,
              field: [
                for (final x in words)
                  if (!(x is String && same(x))) x,
              ],
            },
          });
          _ref.invalidate(identityProvider);
        }
      }
      return remove(onUnfinished);
    };
  }

  /// A mood of the day form, or one with the person's own words: they were
  /// shown with it and go with it, and so do the words it was told in. The
  /// mood it took the place of stands again, as when the eraser takes one.
  Future<_Delete?> _moodWithWords(Cell shown) async =>
      (_) => RecordErasureHook.guard([shown.id], () async {
        final stores = _ref.read(captureEraseStoresProvider);
        final cell = await stores.brainCell(shown.id);
        if (cell == null) return FoundDeleteResult.gone;
        if (cell.recordedAt != shown.recordedAt) {
          return FoundDeleteResult.notDone;
        }
        final owner = RecordErasureHook.currentOwnerRef();
        // First: cut in between, the mood still stands and is deleted again.
        if (await _moodCaptureOf(cell) case final String told) {
          await stores.removeCandidate(told, owner);
        }
        await _takeMoodWords(cell);
        final before = replacedMood(cell);
        if (before == null) {
          await stores.removeBrainCellLocked(cell.id);
          return null;
        }
        await RecordErasureHook.duringErasure(
          [cell.id],
          () => stores.putBrainCell(before),
          ownerRef: owner,
        );
        await RecordErasureHook.erased(cell.id, ownerRef: owner);
        final now = await stores.brainCell(cell.id);
        return now?.recordedAt == cell.recordedAt
            ? FoundDeleteResult.notDone
            : FoundDeleteResult.deleted;
      });

  /// The delete of a record whose rows the screens read from the record
  /// store (L2-229): the same delete as of the row it stands for.
  Future<_Delete?> _movedRow(
    String recordId,
    _Delete Function(String id) money,
  ) async {
    final db = _ref.read(appDatabaseProvider);
    final owner = OwnerAtWrite.now();
    final row = await _record(recordId);
    final table = recordFormNamed(row?.form ?? '')?.table;
    final family = table == null ? null : SingleStoreFamily.ofTable(table);
    if (row == null ||
        family == null ||
        !await SingleStoreMarks.isOn(db, owner.ownerRef, family)) {
      return null;
    }
    final rowId = rowIdOfSource(table!, row.sourceRef);
    if (table == 'finance_transactions') {
      return rowId == null ? null : money(rowId);
    }
    final delete = rowId == null
        ? null
        : _table(table, rowId) ?? await _storyRow(table, rowId);
    return delete == null
        ? null
        : (_) async {
            await delete();
            return null;
          };
  }

  /// The standing record [id] of the current owner.
  Future<RecordRow?> _record(String id) {
    final db = _ref.read(appDatabaseProvider);
    return (db.select(db.records)
          ..where((r) => r.ownerRef.equals(OwnerAtWrite.now().ownerRef))
          ..where((r) => r.id.equals(id))
          ..where((r) => r.deleted.equals(false)))
        .getSingleOrNull();
  }

  /// The id the screens know of the money entry whose record is [ref]; null
  /// for every other record and for a hit of another store.
  Future<String?> _movedMoneyId(String ref) async {
    const table = 'finance_transactions';
    final row = ref.contains(':') ? null : await _record(ref);
    return row == null || row.form != recordFormOfTable(table)!.form
        ? null
        : rowIdOfSource(table, row.sourceRef);
  }

  Future<void> Function()? _table(String table, String id) => switch (table) {
    'routines' => () => _ref.read(routineRepositoryProvider).softDelete(id),
    'courses' => () async {
      final courses = _ref.read(coursesRepositoryProvider);
      final name = (await courses.getCourse(id))?.name;
      final twins = _twinsOf(id, name, await courses.getCourses());
      final owner = RecordErasureHook.currentOwnerRef();
      await courses.softDeleteCourse(
        id,
        onJournal: (journalId) => _undo['table:$table:$id'] = (
          journalId: journalId,
          owner: owner,
          log: null,
          course: name,
          twins: twins,
          stood: true,
        ),
      );
    },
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
    'program_enrollments' => () async {
      final now = DateTime.now().toUtc();
      await ProgramWrites(_ref.read(appDatabaseProvider)).changeRun(
        OwnerAtWrite.now(),
        id,
        (run) => run.deletedAt != null
            ? null
            : ProgramEnrollmentsCompanion(
                deletedAt: Value(now),
                updatedAt: Value(now),
              ),
      );
    },
    _ => null,
  };

  /// The other [courses] named as the course [id] ([name]) that goes: they
  /// stood already, so its undo restores just that.
  static Set<String> _twinsOf(
    String? id,
    String? name,
    List<CourseData> courses,
  ) => {
    if (name != null)
      for (final c in courses)
        if (c.id != id && studyNameKey(c.name) == studyNameKey(name)) c.id,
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
          final made = await writes.courseGoingWith(owner, id);
          final twins = _twinsOf(
            made?.id,
            made?.name,
            made == null ? const [] : await writes.activeCourses(owner),
          );
          final stood = await writes.courseStandsOf(owner, id);
          final r = await (made == null
              ? writes.removeSession(w(id), now: now)
              : writes.removeStart(w(made.id), session: id, now: now));
          if (r.journalId case final String journalId when r.ok) {
            _undo['table:$table:$id'] = (
              journalId: journalId,
              owner: owner.ownerRef,
              log: id,
              course: made?.name,
              twins: twins,
              stood: stood,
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
    return (await _ref.read(captureSentencesProvider).of(owner, entryId))
        .where((c) => c.ownerRef == owner)
        .firstOrNull
        ?.id;
  }

  /// The words of the mood [cell], also when it was told as a guest and moved
  /// into the account since: its key names one telling.
  Future<void> _takeMoodWords(Cell cell) async {
    if (cell.data[kMoodCaptureKey] case final String key) {
      await _ref
          .read(captureSentencesProvider)
          .takeKey(RecordErasureHook.currentOwnerRef(), key, forGood: true);
    }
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
