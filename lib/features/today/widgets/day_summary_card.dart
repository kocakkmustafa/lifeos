import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// v2 L8.3 — Today > çapraz-özet kartı: "Bugün: N ders · M rutin · K
/// antrenman". Yalnız GERÇEK sayılar; üçü de 0 ise kart hiç görünmez
/// (dırdır/boş kart yok), kısmî durumda yalnız >0 olan parçalar listelenir.
///
/// Sayı kaynakları (hepsi zaten Today ekranında ayrı ayrı kanıtlı gerçek
/// yazım yolları — bkz. rapor):
///  - ders: `educationSummaryProvider(date).completedTasks` — Today'in
///    "Alan nabzı" şeridinde de kullanılan aynı gerçek görev-tamamlama
///    sayacı (`EducationTaskRepository` + `DailyTaskProgressRepository`).
///  - rutin: `RoutineRepository.countCompletedOn` — `RoutineLogs`
///    (Drift) üzerinde bugünün `completed=true` satır sayısı; rutin
///    tamamlama Today > TodayRoutinesSection'daki gerçek yazım yoludur.
///  - antrenman: `HealthRepositoryV2.getWorkouts` — Health modülünün
///    gerçek antrenman kayıt deposu.
class DaySummaryCard extends ConsumerWidget {
  const DaySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);

    final education = ref.watch(educationSummaryProvider(date));
    final lessonsCount = education.completedTasks;
    final routinesCount =
        ref.watch(daySummaryRoutinesProvider(date)).value ?? 0;
    final workoutsCount =
        ref.watch(daySummaryWorkoutsProvider(date)).value ?? 0;

    final parts = <String>[
      if (lessonsCount > 0) l10n.daySummaryLessons(lessonsCount),
      if (routinesCount > 0) l10n.daySummaryRoutines(routinesCount),
      if (workoutsCount > 0) l10n.daySummaryWorkouts(workoutsCount),
    ];

    if (parts.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: LifePalette.of(context).line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Text(
        '${l10n.daySummaryPrefix} ${parts.join(' · ')}',
        style: LifeType.caption(context).copyWith(fontSize: 13),
      ),
    );
  }
}

/// Bugün tamamlanan (distinct) rutin sayısı (Drift `RoutineLogs`). PUBLIC —
/// yazma yolları (rutin tamamlama/atlama ekranları) bu provider'ı
/// `ref.invalidate` ile tazeler; aksi halde kart yazımdan sonra donar.
final daySummaryRoutinesProvider = FutureProvider.family<int, DateTime>((
  ref,
  date,
) {
  return ref.watch(routineRepositoryProvider).countCompletedOn(date);
});

/// Bugüne düşen antrenman kaydı sayısı (Health modülü). PUBLIC — antrenman
/// kaydı yazan ekranlar bu provider'ı invalidate eder.
final daySummaryWorkoutsProvider = FutureProvider.family<int, DateTime>((
  ref,
  date,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  final day = DateTime(date.year, date.month, date.day);
  final workouts = await repo.getWorkouts(day, day);
  return workouts.length;
});
