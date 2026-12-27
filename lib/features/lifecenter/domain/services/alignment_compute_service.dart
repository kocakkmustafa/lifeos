import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

/// The five areas of the day's alignment.
enum AlignmentArea { education, health, finance, lifeCenter, sleep }

class AlignmentResult {
  /// 0–100 — YA DA `null`: o gün hiçbir alanda kullanıcı sinyali yoksa skor
  /// hesaplanmaz. Eskiden burada `int` vardı ve veri olmayan alanlar sabit
  /// puanla (özellikle finans `dailyNet == 0` → 0.6) toplama giriyordu; yeni
  /// kullanıcı hiçbir şey girmeden "1.3/10" görüyordu. Skorun %89'u var
  /// olmayan finans verisinden geliyordu. Kural artık UHIv2 ile aynı:
  /// **veri üretmeyen alan skora GİRMEZ, ağırlığı paydadan da düşer.**
  final int? score;
  final double educationScore;
  final double healthScore;
  final double financeScore;
  final double lifeCenterScore;
  final double sleepScore;
  final String suggestion;

  /// Skora GERÇEKTEN giren alan sayısı (0–5). Şeffaflık için: skor kaç
  /// alandan türetildiyse o kadarını temsil eder.
  final int countedDomains;

  /// Areas without a record of the day: their 0 is no score and is not shown.
  final Set<AlignmentArea> noData;

  const AlignmentResult({
    required this.score,
    required this.educationScore,
    required this.healthScore,
    required this.financeScore,
    required this.lifeCenterScore,
    required this.sleepScore,
    required this.suggestion,
    required this.countedDomains,
    this.noData = const {},
  });

  /// Skor gösterilebilir mi. `false` ise UI dürüst '—' çizer.
  bool get hasData => score != null;

  /// "x.y" (0–10 ölçeği) ya da veri yoksa '—'. Beş ayrı ekran bu skoru
  /// gösteriyor; biçimlendirme tek yerde durur ki biri '—' yazmayı unutmasın.
  /// '—' dile bağlı değildir, bu yüzden domain katmanında kalabilir.
  String get scoreOutOfTenText =>
      score == null ? '—' : (score! / 10).toStringAsFixed(1);
}

class AlignmentComputeService {
  AlignmentComputeService._();

  static AlignmentResult computeAlignment({
    required DateTime date,
    required EducationSummary eduSummary,
    required HealthAggregates health,
    required FinanceSummary finSummary,
    required int lifeCenterEntriesCount,
  }) {
    // Bir alan skora ancak KULLANICI o gün gerçekten sinyal ürettiyse girer.
    // "Hedef tanımlı" olmak sinyal DEĞİLDİR (hidrasyon hedefi herkeste 2500
    // olarak gelir); sinyal = kullanıcının kaydı, planı ya da taahhüdü.

    // ── Education score (0–1)
    final educationHasData = eduSummary.totalTasks > 0;
    final educationScore = educationHasData
        ? (eduSummary.completedTasks / eduSummary.totalTasks).clamp(0.0, 1.0)
        : 0.0;

    // ── Health adherence (0–1) — alt sinyaller de yalnız VARSA sayılır ve
    // ağırlıkları kendi içinde yeniden normalize edilir. Aksi hâlde sadece su
    // içen kullanıcı, hiç girmediği diyet/ilaç/antrenman yüzünden cezalanırdı.
    final dietHasData = health.dietTargetKcal > 0 && health.dietKcal > 0;
    final hydrationHasData =
        health.hydrationTargetMl > 0 && health.hydrationMl > 0;
    final medsHasData = health.totalMedsDosesScheduled > 0;
    final workoutHasData = health.workoutProgress.total > 0;

    final healthParts = <_Part>[
      if (dietHasData)
        _Part(0.3, (health.dietKcal / health.dietTargetKcal).clamp(0.0, 1.0)),
      if (hydrationHasData)
        _Part(
          0.2,
          (health.hydrationMl / health.hydrationTargetMl).clamp(0.0, 1.0),
        ),
      if (medsHasData)
        _Part(
          0.2,
          (health.totalMedsDosesTaken / health.totalMedsDosesScheduled).clamp(
            0.0,
            1.0,
          ),
        ),
      if (workoutHasData)
        _Part(
          0.3,
          (health.workoutProgress.completed / health.workoutProgress.total)
              .clamp(0.0, 1.0),
        ),
    ];
    final healthHasData = healthParts.isNotEmpty;
    final healthScore = healthHasData ? _weightedMean(healthParts) : 0.0;

    // ── Finance discipline (0–1)
    // KRİTİK: `dailyNet == 0` İKİ ayrı durumdur — (a) hiç işlem yok = VERİ YOK,
    // (b) gelir = gider = gerçek denge. Eskiden ikisi de 0.6 sayılıyordu, yani
    // hiç işlem girmemiş kullanıcı "disiplinli" puanı alıyordu.
    final financeHasData =
        finSummary.dailyIncome != 0 ||
        finSummary.dailyExpense != 0 ||
        finSummary.dailySavings != 0;
    double financeScore = 0.0;
    if (financeHasData) {
      if (finSummary.dailyNet > 0) {
        financeScore = 1.0;
      } else if (finSummary.dailyNet == 0) {
        financeScore = 0.6;
      } else {
        financeScore = 0.3;
      }
      if (finSummary.dailySavings > 0) {
        financeScore = (financeScore + 0.1).clamp(0.0, 1.0);
      }
    }

    // ── LifeCenter entries (0–1)
    final lifeCenterHasData = lifeCenterEntriesCount > 0;
    final lifeCenterScore = lifeCenterEntriesCount == 0
        ? 0.0
        : lifeCenterEntriesCount == 1
        ? 0.6
        : 1.0;

    // ── Sleep score (0–1)
    final sleepHasData = health.sleepSePct > 0;
    final sleepScore = (health.sleepSePct / 100).clamp(0.0, 1.0);

    // ── Weighted sum — YALNIZ veri üreten alanlar üzerinden, ağırlıklar
    // paydada yeniden normalize edilerek.
    final parts = <_Part>[
      if (educationHasData) _Part(0.25, educationScore),
      if (healthHasData) _Part(0.25, healthScore),
      if (financeHasData) _Part(0.20, financeScore),
      if (lifeCenterHasData) _Part(0.20, lifeCenterScore),
      if (sleepHasData) _Part(0.10, sleepScore),
    ];

    final noData = {
      if (!educationHasData) AlignmentArea.education,
      if (!healthHasData) AlignmentArea.health,
      if (!financeHasData) AlignmentArea.finance,
      if (!lifeCenterHasData) AlignmentArea.lifeCenter,
      if (!sleepHasData) AlignmentArea.sleep,
    };

    // Hiçbir alanda sinyal yoksa skor UYDURULMAZ.
    if (parts.isEmpty) {
      return AlignmentResult(
        score: null,
        educationScore: educationScore,
        healthScore: healthScore,
        financeScore: financeScore,
        lifeCenterScore: lifeCenterScore,
        sleepScore: sleepScore,
        suggestion: 'startLogging',
        countedDomains: 0,
        noData: noData,
      );
    }

    final score = (_weightedMean(parts) * 100).round().clamp(0, 100);

    // ── Suggestions — stable key; localized at the display site via
    // alignmentSuggestionText() (domain layer stays context-free).
    // Yalnız VERİSİ OLAN alan için öneri üretilir; veri olmayan alan hakkında
    // "şunu düzelt" demek, olmayan bir eksikliği varmış gibi göstermektir.
    String suggestion;
    if (educationHasData && educationScore < 0.5) {
      suggestion = 'pushTask';
    } else if (healthHasData && healthScore < 0.5) {
      suggestion = 'fixPhysical';
    } else if (financeHasData && financeScore < 0.5) {
      suggestion = 'controlSpending';
    } else if (lifeCenterHasData && lifeCenterScore < 0.5) {
      suggestion = 'logGoals';
    } else if (sleepHasData && sleepScore < 0.5) {
      suggestion = 'improveSleep';
    } else {
      suggestion = 'solidDiscipline';
    }

    return AlignmentResult(
      score: score,
      educationScore: educationScore,
      healthScore: healthScore,
      financeScore: financeScore,
      lifeCenterScore: lifeCenterScore,
      sleepScore: sleepScore,
      suggestion: suggestion,
      countedDomains: parts.length,
      noData: noData,
    );
  }

  static double _weightedMean(List<_Part> parts) {
    final totalWeight = parts.fold<double>(0, (a, p) => a + p.weight);
    if (totalWeight <= 0) return 0.0;
    final sum = parts.fold<double>(0, (a, p) => a + p.weight * p.value);
    return (sum / totalWeight).clamp(0.0, 1.0);
  }
}

/// Ağırlıklı ortalamanın tek bir terimi (ağırlık, 0–1 değer).
class _Part {
  final double weight;
  final double value;
  const _Part(this.weight, this.value);
}
