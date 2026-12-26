import 'package:lifeos/app/di/expense_port_binding.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/write/core_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/education_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/data/repositories/read/cross_module_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/health_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/finance_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/education_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/domain/repositories/write/core_write_repository.dart';
import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/domain/repositories/write/education_write_repository.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/repositories/write/life_write_repository.dart';
import 'package:lifeos/domain/repositories/write/cross_module_write_repository.dart';
import 'package:lifeos/domain/repositories/read/cross_module_read_repository.dart';
import 'package:lifeos/domain/repositories/read/health_read_repository.dart';
import 'package:lifeos/domain/repositories/read/finance_read_repository.dart';
import 'package:lifeos/domain/repositories/read/education_read_repository.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/domain/alignment/repositories/alignment_repository.dart';
import 'package:lifeos/data/alignment/alignment_repository_impl.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/data/repositories/drift_pending_draft_store.dart';
import 'package:lifeos/domain/capture/pending_draft_store.dart';
import 'package:lifeos/application/providers/event_bus_providers.dart';

/// Composition root: write repositories (domain interfaces) wired to impls.
final coreWriteRepositoryProvider = Provider<CoreWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CoreWriteRepositoryImpl(db);
});

// v2 L-056 — OLAY VERİ YOLU BAĞLANDI.
//
// Üç write-repo da `LogChangedEvent` yayınlayacak şekilde YAZILMIŞTI, ama
// yayın satırları `if (domainEventBus != null)` korumalıydı ve
// `domainEventBus:` parametresi burada, kompozisyon kökünde, hiçbirine
// VERİLMİYORDU. Sonuç: `SummaryEventListener` abone oluyor ama dinlediği
// yola kimse yayın yapmıyordu — "fiş prizde, prizde elektrik yok".
// (Adversarial tur, 2026-07-27.)
//
// ⚠️ SINIR — dürüstçe kayda geçsin: günlük logların BİR KISMI hâlâ bu
// repo'lardan geçmiyor (`routine_repository`, `study_log_service`,
// `ai_entry_apply_service` doğrudan Drift'e yazıyor). Bu bağlantı olay
// üreten yolları kapsar; kapsamayanlar için `/weekly` zaten her
// görüntülemede yeniden hesaplıyor (`weeklySummaryProvider`).
final healthWriteRepositoryProvider = Provider<HealthWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return HealthWriteRepositoryImpl(
    db,
    domainEventBus: ref.watch(domainEventBusProvider),
  );
});

final educationWriteRepositoryProvider = Provider<EducationWriteRepository>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return EducationWriteRepositoryImpl(
    db,
    domainEventBus: ref.watch(domainEventBusProvider),
  );
});

final financeWriteRepositoryProvider = Provider<FinanceWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  // A retained writer must never look up a replacement repository mid-attempt.
  final repository = ref.watch(financeRepoProvider);
  return FinanceWriteRepositoryImpl(
    db,
    domainEventBus: ref.watch(domainEventBusProvider),
    beforeTransactionDelete: repository.cancelManualBeforeDelete,
    beforeTransactionWrite: repository.guardManualTransaction,
  );
});

final lifeWriteRepositoryProvider = Provider<LifeWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return LifeWriteRepositoryImpl(
    db,
    domainEventBus: ref.watch(domainEventBusProvider),
  );
});

final crossModuleWriteRepositoryProvider = Provider<CrossModuleWriteRepository>(
  (ref) {
    final db = ref.watch(appDatabaseProvider);
    return CrossModuleWriteRepositoryImpl(
      db,
      domainEventBus: ref.watch(domainEventBusProvider),
    );
  },
);

/// Composition root: read repositories for dashboard / cross-module queries.
final crossModuleReadRepositoryProvider = Provider<CrossModuleReadRepository>((
  ref,
) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return CrossModuleReadRepositoryImpl(db);
});

final healthReadRepositoryProvider = Provider<HealthReadRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return HealthReadRepositoryImpl(db);
});

final financeReadRepositoryProvider = Provider<FinanceReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FinanceReadRepositoryImpl(db);
});

final educationReadRepositoryProvider = Provider<EducationReadRepository>((
  ref,
) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return EducationReadRepositoryImpl(db);
});

final lifeReadRepositoryProvider = Provider<LifeReadRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return LifeReadRepositoryImpl(db);
});

final alignmentRepositoryProvider = Provider<AlignmentRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return AlignmentRepositoryImpl(db);
});

/// LIFE-P0-03: onaylı aday kayıtların kalıcı deposu (yazım anında çift-yazma
/// denetimi; kaynak sahibi `owner_ref` ile ayrılır).
final captureCandidateStoreProvider = Provider<CaptureCandidateStore>((ref) {
  return DriftCaptureCandidateStore(ref.watch(appDatabaseProvider));
});

/// LIFE-UX-05d (ADR-D02): onaylanmamış taslakların kalıcı deposu. Onaylı kayıt
/// deposundan ayrıdır; burada hiçbir şey gerçekleşen kayıt sayılmaz.
final pendingDraftStoreProvider = Provider<PendingDraftStore>((ref) {
  return DriftPendingDraftStore(ref.watch(appDatabaseProvider));
});

/// LIFE-UX-05c: onaylı belge adaylarının sonradan düzeltilmesi. Aday deposu
/// düzeltmeyi desteklemiyorsa yazım yapmayan dürüst gerçekleme döner.
final captureCandidateAmenderProvider = Provider<CaptureCandidateAmender>((
  ref,
) {
  final store = ref.watch(captureCandidateStoreProvider);
  if (store is CaptureCandidateAmender) return store as CaptureCandidateAmender;
  return const UnsupportedCandidateAmender();
});

/// LIFE-P0-04b: Bugün odak alanı tercihi deposu (sahip kapsamlı Hive dilimi).
/// Testler bu sağlayıcıyı adıyla geçersiz kılar.
final todayFocusStoreProvider = Provider<TodayFocusStore>(
  (ref) => const HiveTodayFocusStore(),
);

/// L2-043: the finance method of the story slice (`requests/L2-062.md`
/// section 11 P1): one journaled movement, derived strip row and brain cell.
final financeStoryExpenseProvider = Provider<FinanceStoryExpense>((ref) {
  final bridge = CaptureBrainBridge.fromService(
    ref.watch(brainServiceProvider),
  );
  return FinanceStoryExpense(
    FinanceStoryExpenseStore(ref.watch(appDatabaseProvider)),
    ref.watch(financeRepoProvider),
    BridgeSpendingBrainCell(bridge.ingest, bridge.withdraw),
    FinanceBridgeJournal(),
    categoryOf: financeRuleCategory,
  );
});

/// L2-043: the import run keyed by the content of its file
/// (`requests/L2-151.md` section 10 point 6): one journaled write of the rows
/// the owner does not hold yet, and the lookup of held row ids.
final financeImportRunWriterProvider = Provider<FinanceImportRunWriter>(
  (ref) => FinanceImportRunStore(ref.watch(appDatabaseProvider), () {
    final o = FinanceOwner.capture();
    return (ref: o.ref, check: o.check);
  }),
);
