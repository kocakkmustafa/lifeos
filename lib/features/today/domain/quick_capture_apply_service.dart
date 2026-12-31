import 'package:lifeos/core/privacy/health_value_consent.dart';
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

/// L2-040 — sinks that write one capture ONCE per [key]: a repeated call with
/// the same key (a retry after a cut, the same draft confirmed twice) leaves
/// the stores as one call did. Each step is repeatable on its own, so a cut
/// between two steps is finished by the next call with the same key; nothing
/// is taken back.
abstract class KeyedQuickCaptureSinks implements QuickCaptureSinks {
  /// Income: the finance entry gets an id derived from [key]. False when the
  /// entry of [key] was refused (cancelled or erased since): nothing stands.
  Future<bool> addFinanceOnce(
    String type,
    double amount,
    String? note,
    DateTime date,
    String key,
  );

  /// Expense: entry, movement, AD-06 journal row and the brain contribution
  /// all carry the id derived from [key]. False when refused (see
  /// [addFinanceOnce]).
  Future<bool> addExpenseOnce(
    double amount,
    String? note,
    DateTime date,
    String key,
  );

  /// True only when this call wrote the entry; false when an entry with the
  /// id derived from [key] was already there (it is not overwritten).
  Future<bool> addHealthEntryOnce(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
    String key,
  );

  /// Additive brain series of kinds without a Today entry (caffeine,
  /// workout, steps): the contribution is keyed by [key].
  Future<void> brainIngestOnce(
    CaptureType type,
    double amount,
    DateTime date,
    String key,
  );

  /// The day's mood set by the capture [key] once: when [key] already set
  /// it (also under a later mood of that day), nothing is written again, so
  /// a retry does not stack the same value over itself.
  Future<void> setMoodOnce(int mood, DateTime date, String key);

  /// The water day cell after the capture's entry stands: recomputed from
  /// the day's quick-capture water entries (the sum the eraser keeps), so a
  /// cut between the entry and the cell is finished by the retry and never
  /// counted twice. [fresh]: this call wrote the entry ([amount] is added
  /// when the cell is not a quick-capture sum).
  Future<void> waterCellOnce(
    double amount,
    DateTime date, {
    required bool fresh,
  });

  /// The sleep day cell after the capture's entry stands: set by a newly
  /// written entry ([fresh]); on a retry recomputed from the newest
  /// quick-capture sleep entry (the eraser's rule).
  Future<void> sleepCellOnce(
    double hours,
    DateTime date, {
    required bool fresh,
  });
}

class QuickCaptureApplyService {
  const QuickCaptureApplyService(this._sinks);
  final QuickCaptureSinks _sinks;

  /// A measure of the body or the mind; money is none.
  static bool isHealth(CaptureType type) => switch (type) {
    CaptureType.water ||
    CaptureType.sleep ||
    CaptureType.caffeine ||
    CaptureType.workout ||
    CaptureType.steps ||
    CaptureType.mood => true,
    CaptureType.expense || CaptureType.income || CaptureType.unknown => false,
  };

  /// The same checks [apply] makes before any sink call: true when [e]
  /// would be written. Pure; callers decide before writing anything.
  static bool accepts(CapturedEntry e, String? currencyCode) {
    final amount = e.amount;
    if (e.type == CaptureType.unknown ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      return false;
    }
    if ((e.type == CaptureType.sleep && amount > 24) ||
        (e.type == CaptureType.workout && amount > 24 * 60)) {
      return false;
    }
    // Also guard direct callers and a profile change after confirmation.
    if (!captureCurrencyMatches(e, currencyCode)) return false;
    // Entries can also arrive from callers other than the text parser.
    // Validate before any sink call/count; toInt below is now lossless.
    if (e.type == CaptureType.mood && !isValidMoodCaptureAmount(amount)) {
      return false;
    }
    return true;
  }

  /// Onaydan geçmiş [entries] listesini uygular; yazılan kayıt sayısını
  /// döndürür. `unknown`/sayısız parçalar YAZILMAZ (dürüstlük — sheet
  /// zaten göstermiştir).
  Future<int> apply(
    List<CapturedEntry> entries,
    DateTime date, {
    String? currencyCode,
  }) async {
    final revision = BackupLifecycle.revision;
    var written = 0;
    _checkOwner(revision);
    // Asked once; without the consent only the health values are left out.
    final healthOk =
        !entries.any((e) => isHealth(e.type) && accepts(e, currencyCode)) ||
        await HealthValueConsent.given();
    _checkOwner(revision);
    for (final e in entries) {
      if (!accepts(e, currencyCode)) continue;
      if (!healthOk && isHealth(e.type)) continue;
      await _write(e, date, revision, null);
      written++;
    }
    return written;
  }

  /// L2-040 — writes one accepted [e] once per [key] (see
  /// [KeyedQuickCaptureSinks]); false (nothing written) when [accepts] is
  /// false. With sinks that are not keyed it writes the old way.
  /// Also false when a keyed finance entry of [key] was refused (cancelled
  /// or erased since): no record of the capture stands.
  Future<bool> applyOnce(
    CapturedEntry e,
    DateTime date, {
    required String key,
    String? currencyCode,
  }) async {
    final revision = BackupLifecycle.revision;
    _checkOwner(revision);
    if (!accepts(e, currencyCode)) return false;
    if (isHealth(e.type) && !await HealthValueConsent.given()) return false;
    _checkOwner(revision);
    return _write(e, date, revision, key);
  }

  static void _checkOwner(int revision) {
    if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
      throw const BackupOperationCancelled();
    }
  }

  /// False only when a keyed finance sink refused the entry.
  Future<bool> _write(
    CapturedEntry e,
    DateTime date,
    int revision,
    String? key,
  ) async {
    final amount = e.amount!;
    final keyed = key != null && _sinks is KeyedQuickCaptureSinks
        ? _sinks
        : null;
    Future<T> write<T>(Future<T> Function() action) async {
      _checkOwner(revision);
      final out = await action();
      _checkOwner(revision);
      return out;
    }

    switch (e.type) {
      case CaptureType.expense:
        if (keyed == null) {
          await write(() => _sinks.addExpense(amount, e.raw, date));
        } else {
          return write(() => keyed.addExpenseOnce(amount, e.raw, date, key!));
        }
      case CaptureType.income:
        if (keyed == null) {
          await write(() => _sinks.addFinance('income', amount, e.raw, date));
        } else {
          return write(
            () => keyed.addFinanceOnce('income', amount, e.raw, date, key!),
          );
        }
      case CaptureType.water:
        final fresh = await write(
          () => keyed == null
              ? _sinks
                    .addHealthEntry(
                      TrackerTypes.hydrationMl,
                      amount,
                      'ml',
                      date,
                    )
                    .then((_) => true)
              : keyed.addHealthEntryOnce(
                  TrackerTypes.hydrationMl,
                  amount,
                  'ml',
                  date,
                  key!,
                ),
        );
        // The water day cell is the sum the eraser recomputes from the
        // entries: a keyed write recomputes it (also after a cut before it);
        // the old way only a newly written entry adds to it.
        if (keyed != null) {
          await write(() => keyed.waterCellOnce(amount, date, fresh: fresh));
        } else if (fresh) {
          await write(
            () => _sinks.brainIngest(CaptureType.water, amount, date),
          );
        }
      case CaptureType.sleep:
        // Hive tracker dakika cinsinden (sleep_tst_min); köprü saat tutar.
        if (keyed == null) {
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
        } else {
          final fresh = await write(
            () => keyed.addHealthEntryOnce(
              TrackerTypes.sleepTstMin,
              amount * 60,
              'dk',
              date,
              key!,
            ),
          );
          await write(() => keyed.sleepCellOnce(amount, date, fresh: fresh));
        }
      case CaptureType.caffeine:
      case CaptureType.workout:
      case CaptureType.steps:
        await write(
          () => keyed == null
              ? _sinks.brainIngest(e.type, amount, date)
              : keyed.brainIngestOnce(e.type, amount, date, key!),
        );
      case CaptureType.mood:
        // Sets the day's mood; keyed, a retry does not stack it twice.
        await write(
          () => keyed == null
              ? _sinks.setMood(amount.toInt(), date)
              : keyed.setMoodOnce(amount.toInt(), date, key!),
        );
      case CaptureType.unknown:
        break;
    }
    return true;
  }
}
