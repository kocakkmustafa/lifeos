import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';

// ─── Repository singleton ────────────────────────────────────────

final lifeCenterRepoProvider = Provider<LifeCenterRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return LifeCenterRepository();
});

// ─── Selected date (shares with Today) ───────────────────────────

final lifeCenterDateProvider = Provider<DateTime>(
  (ref) => ref.watch(appDayProvider),
);

// ─── Entries Notifier ────────────────────────────────────────────

class LifeCenterEntriesNotifier extends StateNotifier<List<LifeCenterEntry>> {
  final LifeCenterRepository _repo;
  final DateTime _date;

  LifeCenterEntriesNotifier(this._repo, this._date)
    : super(_repo.listEntriesByDate(_date)) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      state = _repo.listEntriesByDate(_date);
    } catch (e) {
      debugPrint('LifeCenterEntriesNotifier: init error');
    }
  }

  void refresh() => state = _repo.listEntriesByDate(_date);

  Future<LifeCenterEntry> addEntry(LifeCenterEntry entry) async {
    final saved = await _repo.addEntry(entry);
    state = _repo.listEntriesByDate(_date);
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.deleteEntry(id);
    state = _repo.listEntriesByDate(_date);
  }
}

final lifeCenterEntriesProvider =
    StateNotifierProvider.family<
      LifeCenterEntriesNotifier,
      List<LifeCenterEntry>,
      DateTime
    >((ref, date) {
      final repo = ref.watch(lifeCenterRepoProvider);
      return LifeCenterEntriesNotifier(repo, date);
    });

// ─── Alignment Score Engine (0–100) ──────────────────────────────

final alignmentScoreProvider = Provider.family<AlignmentResult, DateTime>((
  ref,
  date,
) {
  final eduSummary = ref.watch(educationSummaryProvider(date));
  final health = ref.watch(healthAggregatesProvider(date));
  final finSummary = ref.watch(financeSummaryProvider(date));
  final lcEntries = ref.watch(lifeCenterEntriesProvider(date));

  final result = AlignmentComputeService.computeAlignment(
    date: date,
    eduSummary: eduSummary,
    health: health,
    finSummary: finSummary,
    lifeCenterEntriesCount: lcEntries.length,
  );

  // Save snapshot — YALNIZ gerçek veriden hesaplanmışsa. Skor yokken snapshot
  // yazmak, geçmişe "o gün 0 puandın" diye uydurma bir kayıt bırakırdı.
  final score = result.score;
  if (score != null) {
    final repo = ref.read(lifeCenterRepoProvider);
    repo.saveSnapshot(DailyAlignmentSnapshot(date: date, score: score));
  }

  return result;
});
