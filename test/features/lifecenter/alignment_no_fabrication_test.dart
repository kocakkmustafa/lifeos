import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

/// Hizalama skoru OLMAYAN veriden puan üretmemeli.
///
/// Canlı denetimde (2026-08-13) yepyeni bir kullanıcı hiçbir şey girmeden
/// Today ve Areas ekranlarında "Alignment 1.3/10" görüyordu. Kaynağı:
/// `dailyNet == 0` → finansa 0.6 "disiplin" puanı. Ama `dailyNet == 0` iki
/// AYRI durumdur — (a) hiç işlem yok = VERİ YOK, (b) gelir = gider = gerçek
/// denge. Skorun %89'u var olmayan finans verisinden geliyordu.
void main() {
  final date = DateTime(2026, 8, 13);

  AlignmentResult compute({
    EducationSummary? edu,
    HealthAggregates? health,
    FinanceSummary? finance,
    int lifeCenterEntries = 0,
  }) => AlignmentComputeService.computeAlignment(
    date: date,
    eduSummary: edu ?? const EducationSummary(),
    health: health ?? const HealthAggregates(),
    finSummary: finance ?? const FinanceSummary(),
    lifeCenterEntriesCount: lifeCenterEntries,
  );

  group('veri yokken skor ÜRETİLMEZ', () {
    test('hiçbir alanda sinyal yoksa skor null ve UI "—" gösterir', () {
      final r = compute();

      expect(
        r.score,
        isNull,
        reason: 'Sıfır veriyle sayısal bir hüküm üretilmemeli',
      );
      expect(r.hasData, isFalse);
      expect(r.countedDomains, 0);
      expect(r.scoreOutOfTenText, '—');
    });

    test('veri yokken öneri "kayda başla" olur, sahte eksiklik bildirmez', () {
      // Eskiden educationScore (0.0) < 0.5 olduğu için koşulsuz 'pushTask'
      // dönüyordu: hiç görev girmemiş kullanıcıya "görevini ilerlet" demek.
      expect(compute().suggestion, 'startLogging');
    });

    test('REGRESYON: hiç işlem yokken finans skora GİRMEZ', () {
      // Tam olarak canlıda yakalanan senaryo: yalnız onboarding suyu var.
      // Eski davranış: 0.6*0.20 (finans) + 0.3*0.2*0.25 (su) ≈ 0.135 → "1.3".
      final r = compute(
        health: const HealthAggregates(
          hydrationMl: 750,
          hydrationTargetMl: 2500,
        ),
      );

      // Artık yalnız GERÇEKTEN loglanan tek alan sayılır: hidrasyon 750/2500.
      expect(r.countedDomains, 1);
      expect(
        r.score,
        30,
        reason: 'Skor yalnız kullanıcının gerçekten girdiği sudan gelmeli',
      );
      expect(r.score, isNot(13), reason: 'Eski uydurma değer geri gelmemeli');
    });
  });

  group('finans: "işlem yok" ile "gelir = gider" ayrı şeylerdir', () {
    test('gerçek denge (gelir = gider) 0.6 disiplin puanı ALIR', () {
      final r = compute(
        finance: const FinanceSummary(
          dailyIncome: 100,
          dailyExpense: 100,
          dailyNet: 0,
        ),
      );

      expect(r.countedDomains, 1);
      expect(r.financeScore, 0.6);
      expect(r.score, 60, reason: 'Tek alan sayıldığı için payda da 0.20');
    });

    test('hiç işlem yokken finans puanı 0 ve alan sayılmaz', () {
      final r = compute();
      expect(r.financeScore, 0.0);
      expect(r.countedDomains, 0);
    });
  });

  group('sağlık alt-sinyalleri de yalnız VARSA sayılır', () {
    test(
      'yalnız su girildiyse, girilmeyen diyet/ilaç/antrenman cezalandırmaz',
      () {
        final r = compute(
          health: const HealthAggregates(
            hydrationMl: 2500,
            hydrationTargetMl: 2500,
          ),
        );

        // Hedefi tam tutturmuş: sağlık 1.0 olmalı. Eski formülde diyet(0.3)+
        // ilaç(0.2)+antrenman(0.3) sıfır sayıldığı için 0.2'de kalırdı.
        expect(r.healthScore, 1.0);
        expect(r.score, 100);
      },
    );

    test('birden çok alt-sinyal varsa aralarında yeniden normalize edilir', () {
      final r = compute(
        health: const HealthAggregates(
          hydrationMl: 2500, // 1.0, ağırlık .2
          hydrationTargetMl: 2500,
          dietKcal: 1100, // 0.5, ağırlık .3
          dietTargetKcal: 2200,
        ),
      );

      // (0.3*0.5 + 0.2*1.0) / 0.5 = 0.7
      expect(r.healthScore, closeTo(0.7, 1e-9));
    });
  });

  group('ağırlıklar yalnız sayılan alanlar üzerinden normalize edilir', () {
    test('iki alan varsa payda o iki alanın ağırlığı kadardır', () {
      final r = compute(
        // eğitim: 1.0 (ağırlık .25)
        edu: const EducationSummary(totalTasks: 2, completedTasks: 2),
        // finans: gerçek gider var, net negatif → 0.3 (ağırlık .20)
        finance: const FinanceSummary(dailyExpense: 50, dailyNet: -50),
      );

      expect(r.countedDomains, 2);
      // (0.25*1.0 + 0.20*0.3) / 0.45 = 0.31 / 0.45 ≈ 0.6889 → 69
      expect(r.score, 69);
    });

    test('tüm alanlar doluyken skor 0–100 aralığında kalır', () {
      final r = compute(
        edu: const EducationSummary(totalTasks: 4, completedTasks: 4),
        health: const HealthAggregates(
          hydrationMl: 2500,
          hydrationTargetMl: 2500,
          sleepSePct: 100,
        ),
        finance: const FinanceSummary(
          dailyIncome: 500,
          dailyNet: 300,
          dailySavings: 100,
        ),
        lifeCenterEntries: 3,
      );

      expect(r.countedDomains, 5);
      expect(r.score, 100);
      expect(r.suggestion, 'solidDiscipline');
    });
  });
}
