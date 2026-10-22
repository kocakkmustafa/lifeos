import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

/// v2 L3 — onaylanmış hızlı-kayıt parçalarını GERÇEK log'lara yönlendirir.
///
/// Sink'ler soyut: prod'da Today-Hive provider'ları + MoodBrainController +
/// CaptureBrainBridge'e bağlanır; testte sahte sink'lerle yönlendirme saf
/// olarak doğrulanır. Yüzey kararı (keşif §sentez): kullanıcı neyi GÖRÜYORSA
/// oraya yazılır (finans/su/uyku → Today-Hive), korelasyon görünürlüğü için
/// köprü cell'i ayrıca yazılır (kafein/egzersiz/adım yalnız köprüye —
/// Today'de yüzeyleri yok, uydurma yüzey açılmaz).
abstract class QuickCaptureSinks {
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  );
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  );
  Future<void> setMood(int mood, DateTime date);

  /// AD-06: an expense fans out to Hive + Drift + the Brain spending series
  /// under one durable mutation ID (production: FinanceSpendingFanout).
  Future<void> addExpense(double amount, String? note, DateTime date);
  Future<void> brainIngest(CaptureType type, double amount, DateTime date);
}

class QuickCaptureApplyService {
  const QuickCaptureApplyService(this._sinks);
  final QuickCaptureSinks _sinks;

  /// Onaydan geçmiş [entries] listesini uygular; yazılan kayıt sayısını
  /// döndürür. `unknown`/sayısız parçalar YAZILMAZ (dürüstlük — sheet
  /// zaten göstermiştir).
  Future<int> apply(
    List<CapturedEntry> entries,
    DateTime date, {
    String? currencyCode,
  }) async {
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    Future<void> write(Future<void> Function() action) async {
      checkOwner();
      await action();
      checkOwner();
    }

    checkOwner();
    var written = 0;
    for (final e in entries) {
      final amount = e.amount;
      if (e.type == CaptureType.unknown ||
          amount == null ||
          !amount.isFinite ||
          amount <= 0) {
        continue;
      }
      if ((e.type == CaptureType.sleep && amount > 24) ||
          (e.type == CaptureType.workout && amount > 24 * 60)) {
        continue;
      }
      // Also guard direct callers and a profile change after confirmation.
      if (!captureCurrencyMatches(e, currencyCode)) continue;
      // Entries can also arrive from callers other than the text parser.
      // Validate before any sink call/count; toInt below is now lossless.
      if (e.type == CaptureType.mood && !isValidMoodCaptureAmount(amount)) {
        continue;
      }

      switch (e.type) {
        case CaptureType.expense:
          await write(() => _sinks.addExpense(amount, e.raw, date));
        case CaptureType.income:
          await write(() => _sinks.addFinance('income', amount, e.raw, date));
        case CaptureType.water:
          await write(
            () => _sinks.addHealthEntry(
              TrackerTypes.hydrationMl,
              amount,
              'ml',
              date,
            ),
          );
          await write(
            () => _sinks.brainIngest(CaptureType.water, amount, date),
          );
        case CaptureType.sleep:
          // Hive tracker dakika cinsinden (sleep_tst_min); köprü saat tutar.
          await write(
            () => _sinks.addHealthEntry(
              TrackerTypes.sleepTstMin,
              amount * 60,
              'dk',
              date,
            ),
          );
          await write(
            () => _sinks.brainIngest(CaptureType.sleep, amount, date),
          );
        case CaptureType.caffeine:
          await write(
            () => _sinks.brainIngest(CaptureType.caffeine, amount, date),
          );
        case CaptureType.workout:
          await write(
            () => _sinks.brainIngest(CaptureType.workout, amount, date),
          );
        case CaptureType.steps:
          await write(
            () => _sinks.brainIngest(CaptureType.steps, amount, date),
          );
        case CaptureType.mood:
          await write(() => _sinks.setMood(amount.toInt(), date));
        case CaptureType.unknown:
          continue;
      }
      written++;
    }
    return written;
  }
}
