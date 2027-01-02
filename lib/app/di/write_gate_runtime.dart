/// LIFE-099c2b1 — tek yazma kapısının çalışma zamanı tutucusu ve açılış
/// bağlaması. Üretim nesneleri (günlük deposu, yürütücü bileşimi, plan arama)
/// burada örneklenir; sonraki dilim (c2b2) buradan okur. Örnekleme yalnız
/// kompozisyon kökündedir (domain data'yı import etmez).
library;

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/sync/record_sync_hook.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/app/di/body_story_port_binding.dart';
import 'package:lifeos/app/di/habit_check_port_binding.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/app/di/journal_entry_port_binding.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/memory_chat_control_binding.dart';
import 'package:lifeos/app/di/mood_entry_port_binding.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/tracker_undo_versions.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/data/write_families/families_083.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/app/di/daily_health_binding.dart';
import 'package:lifeos/app/di/health_source_connect_binding.dart';
import 'package:lifeos/app/di/import_undo_resume.dart';
import 'package:lifeos/app/di/source_file_import_binding.dart';
import 'package:lifeos/app/di/asset_story_binding.dart';
import 'package:lifeos/app/di/expense_port_binding.dart';
import 'package:lifeos/app/di/finance_budget_binding.dart';
import 'package:lifeos/app/di/correction_learning_binding.dart';
import 'package:lifeos/app/di/finance_goal_binding.dart';
import 'package:lifeos/app/di/life_plan_binding.dart';
import 'package:lifeos/app/di/finance_portfolio_binding.dart';
import 'package:lifeos/app/di/finance_rule_binding.dart';
import 'package:lifeos/app/di/finance_subscription_binding.dart';
import 'package:lifeos/app/di/measure_port_binding.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/routine_story_port_binding.dart';
import 'package:lifeos/app/di/story_brain_binding.dart';
import 'package:lifeos/app/di/story_history_binding.dart';
import 'package:lifeos/app/di/study_story_binding.dart';
import 'package:lifeos/app/di/task_story_binding.dart';
import 'package:lifeos/app/di/tracker_story_binding.dart';
import 'package:lifeos/app/di/person_story_binding.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart'
    show PersonStoryPorts;
import 'package:lifeos/application/story/kinds/task_kind.dart'
    show TaskStoryPorts;
import 'package:lifeos/app/di/story_origin_binding.dart';
import 'package:lifeos/app/di/story_strip_binding.dart';
import 'package:lifeos/app/di/vitals_story_port_binding.dart';
import 'package:lifeos/app/di/story_suggestions_binding.dart';
import 'package:lifeos/features/story/story_origin_line.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/write_gate/item_list_undo.dart';
import 'package:lifeos/domain/write_gate/undo_versions.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

class WriteGateRuntime {
  WriteGateRuntime({
    required this.journal,
    required this.executor,
    required this.planFor,
  });

  final DriftWriteJournalStore journal;
  final StoreExecutor executor;

  /// Kalıcı yeniden-deneme kuyruğu henüz yok: plan bulunamaz → Recovery
  /// yarım satırı günlükteki ters bilgiyle geri alır.
  final PendingPlanLookup planFor;

  /// Açılışta bağlanır; null = henüz açılmadı (test/erken açılış).
  static WriteGateRuntime? current;

  /// Tutucunun bağlı olduğu veritabanı örneği. Hesap silme/yerel sıfırlama/
  /// taşıma geri yüklemesi örneği kapatıp yenisini açar; başlatma örneğe bağlıdır.
  static AppDatabase? _db;

  @visibleForTesting
  static void resetForTest() {
    current = null;
    _db = null;
    TrackerEntryGateWriter.executor = null;
    JournaledWriters.current = null;
    RecordErasureHook.handler = null;
    RecordErasureHook.ownedHandler = null;
    RecordErasureHook.copyHandler = null;
    RecordErasureHook.copyNote = null;
    RecordErasureHook.takenNote = null;
    RecordErasureHook.standsNote = null;
    RecordErasureHook.leftNote = null;
    RecordErasureHook.backNote = null;
    guestCellsWent = null;
    OwnerTraces.earlierCopies = null;
    OwnerTraces.copiesOfErase = null;
    RecordErasureHook.pendingFilter = null;
    RecordErasureHook.locker = null;
    RecordWriteLock.locker = null;
    WriteGateBarrier.hold = null;
    StoryOriginStores.current = null;
    ExpenseMovementPorts.current = null;
    MeasureEntryPorts.current = null;
    RoutineStoryPorts.current = null;
    StoryStripSources.clear();
    StorySurface.suggestions = null;
    StoryHistoryIndexes.current = null;
    unbindStoryHistory();
    unbindOldRecordSearch();
    TaskStoryPorts.current = null;
    unbindStudyStoryPort();
    unbindHealthStoryPort();
    unbindBodyStoryPort();
    unbindVitalsStoryPort();
    unbindTrackerStoryPorts();
    PersonStoryPorts.current = null;
    MoodEntryPorts.current = null;
    HabitCheckPorts.current = null;
    JournalEntryPorts.current = null;
    ItemListUndo.reset();
    UndoVersions.reset();
    // The open brain store is bound by the brain's own opening (before the
    // gate in the app): only a test clears it.
    BrainStore.bound = null;
    BrainStore.opener = null;
    unbindStoryBrain();
    unbindAssetStory();
    unbindFinanceRules();
    unbindFinanceBudget();
    unbindFinanceGoal();
    unbindLifePlan();
    unbindCorrectionLearning();
    unbindFinanceSubscription();
    unbindFinancePortfolio();
    unbindSourceFileImport();
    unbindHealthSourceConnect();
    unbindImportUndoResume();
  }

  /// Üretim bileşimi: Hive veri yürütücüsü (şifreli kutu açıcı) + Drift günlüğü
  /// + AES-GCM ters bilgi şifresi. Drift/brain veri yürütücüleri sonraki dilim.
  static WriteGateRuntime forDatabase(AppDatabase db) {
    final journal = DriftWriteJournalStore(db);
    final executor = DriftJournalExecutor(
      journal: journal,
      // LIFE-099c2b4: izci kutuları (kapsamlı hedef) TrackerHiveExecutor'da;
      // geri kalan hive hedefleri HiveDataExecutor'a devredilir.
      data: wrapExecutor083(
        wrapExecutor077(
          wrapExecutor044(
            TrackerHiveExecutor(
              others: HiveDataExecutor(
                openBox: EncryptedBoxOpener.open<String>,
              ),
            ),
          ),
        ),
      ),
      inverseCipher: AesGcmInverseCipher.fromLocalDataKey(),
    );
    return WriteGateRuntime(
      journal: journal,
      executor: executor,
      planFor: (_) async => null,
    );
  }
}

/// Silme kancasının kilitleyicisi: kayıt kimliklerinin `recordEraseLockKey`
/// anahtarlarını `writeGateLock` ile tutar. DI ve testler aynı işlevi kullanır.
Future<T> recordEraseLocker<T>(
  Iterable<String> ids,
  Future<T> Function() body,
) => writeGateLock.synchronized(ids.map(recordEraseLockKey), body);

/// Hive ve Drift açıldıktan SONRA bir kez çağrılır: tutucuyu kurar, silme
/// kancasını bağlar, saklama + Recovery'yi ARKA PLANDA koşturur. Açılışı asla
/// düşürmez ya da beklemez; hata yakalanır, değer içermeyen tanı satırı yazılır.
/// Dönen Future yalnız testin beklemesi içindir; üretimde `unawaited`.
Future<WriteGateStartupResult?> startWriteGateRuntime(
  AppDatabase db, {
  WriteGateRuntime? runtimeOverride,
  @visibleForTesting WriteGateRuntime Function(AppDatabase db)? build,
  DateTime Function()? clock,
  void Function(String line)? diag,
}) async {
  // Aynı örnek için bir kez; yeni örnekte yeniden kurulur ve Recovery koşar.
  if (identical(db, WriteGateRuntime._db) && WriteGateRuntime.current != null) {
    return null;
  }
  final log = diag ?? (String l) => debugPrint(l);
  // Yeni örnek: eski (kapanmış olabilecek) DB'ye bağlı tutucu ve kanca düşer;
  // kurulum fırlatırsa kanca kapalı DB'ye gitmez.
  WriteGateRuntime.current = null;
  WriteGateRuntime._db = null;
  TrackerEntryGateWriter.executor = null;
  JournaledWriters.current = null;
  RecordErasureHook.handler = null;
  RecordErasureHook.ownedHandler = null;
  RecordErasureHook.copyHandler = null;
  RecordErasureHook.copyNote = null;
  RecordErasureHook.takenNote = null;
  RecordErasureHook.standsNote = null;
  RecordErasureHook.leftNote = null;
  RecordErasureHook.backNote = null;
  guestCellsWent = null;
  OwnerTraces.earlierCopies = null;
  OwnerTraces.copiesOfErase = null;
  RecordErasureHook.pendingFilter = null;
  RecordErasureHook.locker = null;
  RecordWriteLock.locker = null;
  StoryOriginStores.current = null;
  StoryHistoryIndexes.current = null;
  ExpenseMovementPorts.current = null;
  MeasureEntryPorts.current = null;
  RoutineStoryPorts.current = null;
  TaskStoryPorts.current = null;
  RecordSyncHook.storeOf = null;
  unbindStudyStoryPort();
  unbindHealthStoryPort();
  unbindBodyStoryPort();
  unbindVitalsStoryPort();
  unbindTrackerStoryPorts();
  PersonStoryPorts.current = null;
  // L2-156: the source ports of the old instance (bound again below).
  MoodEntryPorts.current = null;
  HabitCheckPorts.current = null;
  JournalEntryPorts.current = null;
  ItemListUndo.reset();
  UndoVersions.reset();
  unbindAssetStory();
  unbindFinanceRules();
  unbindFinanceBudget();
  unbindFinanceGoal();
  unbindLifePlan();
  unbindCorrectionLearning();
  unbindFinanceSubscription();
  unbindFinancePortfolio();
  unbindSourceFileImport();
  unbindHealthSourceConnect();
  unbindImportUndoResume();
  unbindStoryBrain();
  // YENİ-66b: kapı commit'i hesap değişimi bariyerini tutar. DB'ye bağlı
  // değildir (süreç içi sayaç); kurulum düşse de bağlı kalır.
  WriteGateBarrier.hold = AccountSwitchBarrier.hold;
  bindMemoryChatCommands(); // L2-096: memory commands of the chat
  bindCorrectionLearning(); // L2-085: rules learned from corrections
  bindStoryHistory(db); // L2-080: history readers over this database
  bindOldRecordSearch(); // L2-093: search finds saved money and health
  bindMoodEntryPort(); // L2-156: a source's mood is the day's mood
  bindHabitCheckPort(db); // L2-156: a source's habit check, a routine log
  bindJournalEntryPort(); // L2-156: a source's journal entry
  // L2-132: its records may be synced.
  RecordSyncHook.storeOf = (owner) => RecordSyncStore(db, owner);
  try {
    // Bağlama başarıdan ÖNCE kalıcı olmaz: forDatabase fırlatırsa sonraki
    // çağrı yeniden dener.
    final rt = runtimeOverride ?? (build ?? WriteGateRuntime.forDatabase)(db);
    WriteGateRuntime._db = db;
    WriteGateRuntime.current = rt;
    // İzci kaydı yazımı bu andan itibaren kapıdan (Recovery ile eşzamanlı
    // olabilir: aynı kilit kümesi `writeGateLock` sıralar).
    TrackerEntryGateWriter.executor = rt.executor;
    TrackerUndoVersions.bind();
    // L2-039: writers of the main database go through one transaction with
    // their journal row. A kind registered twice throws here: no gate.
    JournaledWriters.current = DriftJournaledWriter(
      db,
      families: writeFamilies(
        db,
        extra: [...financeRuleFamilies(), ...lifePlanFamilies(db)],
      ),
      cipher: inverseCipherOf(rt.executor),
      planned: rt.executor,
      clock: clock,
    );
    // L2-039: an erasure empties only the erasing owner's journal rows.
    RecordErasureHook.ownedHandler = (id, owner) async {
      await rt.journal.eraseRecordTrace(id, ownerRef: owner);
    };
    RecordErasureHook.handler = (id) async {
      await rt.journal.eraseRecordTrace(
        id,
        ownerRef: RecordErasureHook.currentOwnerRef(),
      );
    };
    // L2-083: a story names the owner's people (own cards only).
    EntityDirectories.current = const PeopleEntityDirectory();
    bindAssetStory(db); // L2-067: things and their costs, after the people
    bindFinanceRules(db); // L2-070: rules told in chat, with their preview
    bindFinanceBudget(db); // L2-071: budgets told in chat
    bindFinanceGoal(db); // L2-072: finance goals told in chat
    bindLifePlan(db); // L2-084: plans told in chat, with their progress
    bindFinanceSubscription(db); // L2-073: subscriptions told in chat
    bindFinancePortfolio(db); // L2-079: holdings told in chat
    RecordErasureHook.pendingFilter = rt.journal.recordIdsInJournal;
    RecordErasureHook.locker = recordEraseLocker;
    RecordWriteLock.locker = recordEraseLocker;
    // L2-063: where a saved story record came from; after the erasure
    // handlers and locks above (it wraps the owned one).
    bindStoryOrigins();
    // L2-045: an erased record leaves the copy of the old store too; it
    // widens the pending filter set above.
    bindLegacyHoldErasure(db);
    // L2-062: the expense and measure kinds meet their families.
    bindExpensePort(db);
    bindMeasurePort();
    bindHealthStoryPort(); // L2-075, L2-076: workouts and meals of a story
    bindBodyStoryPort(); // L2-077: body measures of a story
    bindVitalsStoryPort(); // L2-078: pulse and pressure of a story
    bindTrackerStoryPorts(); // L2-068, L2-069: trackers, categories, plans
    bindStoryBrain(); // L2-100: a story's water and sleep in the insights
    // L2-082: the routine kind meets the routines family.
    bindRoutineStoryPort(db);
    bindTaskStoryPort(db); // L2-081: tasks told in a story
    bindStudyStoryPort(db); // L2-074: study told in a story
    bindPersonStoryPort(); // L2-083: people told in a story
    // L2-151: the strip of a surface reads this journal and the stored switch.
    bindStoryStrip();
    // L2-154: the daily health suggestion of the strip (no read while off).
    bindDailyHealth(db);
    bindSourceFileImport(db); // L2-156: a picked file of another app
    bindHealthSourceConnect(db); // L2-152: connect the phone's health source
    final importUndos = bindImportUndoResume(log); // L2-161: begun below
    // L2-066: the suggestion bubbles of the story surfaces.
    bindStorySuggestions();
    final r = await runWriteGateStartup(
      journal: rt.journal,
      executor: rt.executor,
      planFor: rt.planFor,
      now: (clock ?? DateTime.now)(),
    );
    // L2-100: a cell write rolled back above is made again.
    HealthEntryStore.changed();
    log(
      'write_gate_startup: ok purged=${r.purgedRows} '
      'processed=${r.processedRows} skipped=${r.skippedRows}'
      '${r.skipTypes.isEmpty ? '' : ' (${r.skipTypes.join(',')})'} '
      'purgeFailed=${r.purgeFailed}',
    );
    // L2-045: what was noted for the copy of the old store (never throws).
    await finishLegacyHoldErasures(now: (clock ?? DateTime.now)());
    // L2-080: the sentences of records deleted without them (never throws).
    await CaptureSentences(db).sweep();
    // L2-161: an import undo that was cut goes on (never throws).
    await importUndos.start();
    return r;
  } catch (e) {
    // Yalnız tür adı: değer, kimlik ya da ileti yok.
    log('write_gate_startup: hata ${e.runtimeType}');
    return null;
  }
}
