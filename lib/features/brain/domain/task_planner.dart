/// Dinamik görev planlayıcı — "ileri-tarihli görev → günlük ayrılacak süre;
/// ilerleme yoksa süreyi/sonraki günleri GÜNCELLE" (kullanıcı vizyonu).
///
/// SAF Dart, deterministik. Her gün YENİDEN çağrılır: kalan iş / kalan gün her
/// seferinde tazelenir → ilerleme kaydedilmediyse günlük çaba kendiliğinden
/// artar (statik plan yok, sistem dinamik). LLM yalnız bunu doğal dile çevirir.
library;

enum TaskStatus {
  /// Hedef tamamlandı.
  done,

  /// Beklenen tempoda veya önünde.
  onTrack,

  /// Beklenenin gerisinde (günlük çaba arttı).
  behind,

  /// Son gün / çok az süre — sıkışık.
  atRisk,

  /// Süre doldu, iş bitmedi.
  overdue,
}

class TaskPlan {
  /// Bugün + kalan günler için önerilen günlük çaba (kalan ÷ kalan gün).
  final double dailyEffort;

  final int daysLeft;
  final double remaining;
  final TaskStatus status;

  /// İnsan-okur Türkçe gerekçe.
  final String note;

  const TaskPlan({
    required this.dailyEffort,
    required this.daysLeft,
    required this.remaining,
    required this.status,
    required this.note,
  });
}

int _dayDiff(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

/// [totalEffort]/[doneEffort]: işin toplam/yapılan birimi (dk, sayfa, set...).
/// [start]/[today]/[deadline]: planın başı, bugün, son tarih.
/// [minDailyEffort]: önerilen günlük çabanın alt sınırı.
TaskPlan planTask({
  required double totalEffort,
  required double doneEffort,
  required DateTime start,
  required DateTime today,
  required DateTime deadline,
  double minDailyEffort = 0,
}) {
  final remaining = (totalEffort - doneEffort) < 0
      ? 0.0
      : totalEffort - doneEffort;

  if (remaining == 0) {
    return TaskPlan(
      dailyEffort: 0,
      daysLeft: _dayDiff(today, deadline).clamp(0, 1 << 30),
      remaining: 0,
      status: TaskStatus.done,
      note: 'Hedef tamamlandı. 🎉',
    );
  }

  final daysLeft = _dayDiff(today, deadline); // bugün=0 → son gün

  if (daysLeft < 0) {
    return TaskPlan(
      dailyEffort: remaining,
      daysLeft: 0,
      remaining: remaining,
      status: TaskStatus.overdue,
      note:
          'Süre doldu ve $remaining birim kaldı. Bugün bitir ya da yeni bir '
          'son tarih belirle.',
    );
  }

  // Bugün dahil kalan gün (son gün = 1 gün).
  final effectiveDays = daysLeft + 1;
  final needed = remaining / effectiveDays;
  final dailyEffort = needed < minDailyEffort ? minDailyEffort : needed;

  // Beklenen ilerleme (tempo): geçen süre oranınca.
  final totalDays = _dayDiff(start, deadline) + 1;
  final elapsed = _dayDiff(start, today) + 1;
  final expectedDone = totalDays <= 0
      ? totalEffort
      : totalEffort * (elapsed / totalDays);

  TaskStatus status;
  String note;
  if (daysLeft <= 1) {
    status = TaskStatus.atRisk;
    note =
        'Son ${daysLeft + 1} gün — günde ${dailyEffort.toStringAsFixed(1)} '
        'birim gerekiyor. Sıkışık, önceliklendir.';
  } else if (doneEffort + 1e-9 < expectedDone) {
    status = TaskStatus.behind;
    note =
        'Plandan gerisindesin; tempo güncellendi → günde '
        '${dailyEffort.toStringAsFixed(1)} birim ($daysLeft gün kaldı).';
  } else {
    status = TaskStatus.onTrack;
    note =
        'Yolundasın — günde ${dailyEffort.toStringAsFixed(1)} birim ile '
        'zamanında biter.';
  }

  return TaskPlan(
    dailyEffort: dailyEffort,
    daysLeft: daysLeft,
    remaining: remaining,
    status: status,
    note: note,
  );
}
