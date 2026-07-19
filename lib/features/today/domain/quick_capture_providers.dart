import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

/// v2 L3 — apply-service'in PROD kablolaması: sink'ler, kullanıcının zaten
/// gördüğü yüzeylerin gerçek notifier'larına bağlanır (Today-Hive finans +
/// sağlık girişleri, mood beyin denetleyicisi, korelasyon köprüsü).
class _RiverpodSinks implements QuickCaptureSinks {
  _RiverpodSinks(this._ref);
  final Ref _ref;

  static DateTime _bucket(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<void> addFinance(
      String type, double amount, String? note, DateTime date) async {
    final day = _bucket(date);
    await _ref.read(financeEntriesProvider(day).notifier).addEntry(
          DailyFinanceEntry(date: day, type: type, amount: amount, note: note),
        );
  }

  @override
  Future<void> addHealthEntry(
      String trackerType, double value, String? unit, DateTime date) async {
    final day = _bucket(date);
    await _ref.read(healthEntriesProvider(day).notifier).addEntry(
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
      _ref.read(moodBrainControllerProvider).submitMoodOnly(mood, date);

  @override
  Future<void> brainIngest(CaptureType type, double amount, DateTime date) =>
      CaptureBrainBridge.fromService(_ref.read(brainServiceProvider))
          .ingest(type, amount, date);
}

final quickCaptureApplyProvider = Provider<QuickCaptureApplyService>(
  (ref) => QuickCaptureApplyService(_RiverpodSinks(ref)),
);
