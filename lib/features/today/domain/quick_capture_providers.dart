import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

/// v2 L3 — apply-service'in PROD kablolaması: sink'ler, kullanıcının zaten
/// gördüğü yüzeylerin gerçek notifier'larına bağlanır (Today-Hive finans +
/// sağlık girişleri, mood beyin denetleyicisi, korelasyon köprüsü).
class _RiverpodSinks implements QuickCaptureSinks {
  _RiverpodSinks(this._ref, this._brain, this._mood);
  final Ref _ref;
  final BrainService _brain;
  final MoodBrainController _mood;

  static DateTime _bucket(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async {
    // Tek-yazar köprü (L4.0): Hive (Today şeridi) + Drift (hub/bütçe) birlikte.
    await _ref
        .read(financeEntryServiceProvider)
        .record(type: type, amount: amount, note: note, date: date);
  }

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async {
    final day = _bucket(date);
    await _ref
        .read(healthEntriesProvider(day).notifier)
        .addEntry(
          DailyEntry(
            date: day,
            trackerType: trackerType,
            value: value,
            unit: unit,
            source: 'quick_capture',
          ),
        );
  }

  @override
  Future<void> setMood(int mood, DateTime date) =>
      _mood.submitMoodOnly(mood, date);

  @override
  Future<void> brainIngest(CaptureType type, double amount, DateTime date) =>
      CaptureBrainBridge.fromService(_brain).ingest(type, amount, date);

  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    final fanout = FinanceSpendingFanout(
      service: _ref.read(financeEntryServiceProvider),
      journal: FinanceBridgeJournal(),
      brain: (value, day, id) => CaptureBrainBridge.fromService(
        _brain,
      ).ingest(CaptureType.expense, value, day, mutationId: id),
    );
    // Restart repair: finish this owner's interrupted fan-outs first.
    await fanout.repair();
    await fanout.record(amount: amount, note: note, date: date);
  }
}

final quickCaptureApplyProvider = Provider<QuickCaptureApplyService>(
  (ref) => QuickCaptureApplyService(
    _RiverpodSinks(
      ref,
      ref.watch(brainServiceProvider),
      ref.watch(moodBrainControllerProvider),
    ),
  ),
);

/// LIFE-P0-03: aday deposu + mevcut yüzeyler tek onaydan yazılır.
final captureCommitProvider = Provider<CaptureCommitService>(
  (ref) => CaptureCommitService(
    store: ref.watch(captureCandidateStoreProvider),
    legacy: ref.watch(quickCaptureApplyProvider),
  ),
);

/// Aday kayıtların sahibi: oturum kapsamından (misafir ya da hesap) türer;
/// finans A/1 kararıyla aynı değerler (`guest` / `acct:<scope>`).
String currentCaptureOwnerRef() =>
    FinanceOwnerRefs.forScope(ScopeService.currentScope());
