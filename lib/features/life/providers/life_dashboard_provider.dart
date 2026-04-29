import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/domain/services/life_compute_service.dart';
import 'package:lifeos/features/life/providers/life_provider.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';

class LifeDashboardVM {
  final double lifeScore;
  final String formattedLifeScore;
  final double weeklyDelta;
  final String formattedWeeklyDelta;
  final String deltaSign;
  final Map<String, double> radarAxes;
  final String strategicMessage;
  final String motivationalSubtitle;
  final List<double> alignmentHistory;

  LifeDashboardVM({
    required this.lifeScore,
    required this.formattedLifeScore,
    required this.weeklyDelta,
    required this.formattedWeeklyDelta,
    required this.deltaSign,
    required this.radarAxes,
    required this.strategicMessage,
    required this.motivationalSubtitle,
    required this.alignmentHistory,
  });
}

final lifeDashboardVMProvider = Provider<LifeDashboardVM>((ref) {
  final lifeState = ref.watch(lifeProvider);
  final portfolio = ref.watch(portfolioProvider).valueOrNull;
  final netWorth = portfolio?.netWorth ?? 0.0;

  final result = LifeComputeService.computeDashboard(
    satisfaction: lifeState.lifeSatisfaction,
    discipline: lifeState.disciplineIndex,
    growth: lifeState.growthIndex,
    energy: lifeState.energyBalance,
    alignment: lifeState.alignmentScore,
    netWorth: netWorth,
  );

  String getMotivationalSubtitle(double score) {
    if (score >= 80) return 'Operating at peak. Stay relentless.';
    if (score >= 60) return 'Strong foundation. Push for mastery.';
    if (score >= 40) return 'Building momentum. Stay consistent.';
    return 'Plant the seeds. Every day counts.';
  }

  // Generate 14-day history (Mock for now, moved from UI)
  final alignmentHistory = List.generate(
      14, (i) => (50 + (i * 5) % 30 + (i.isEven ? 20 : 0)).toDouble());

  return LifeDashboardVM(
    lifeScore: result.lifeScore,
    formattedLifeScore: result.lifeScore.clamp(0, 100).toStringAsFixed(1),
    weeklyDelta: lifeState.lifeSatisfaction.trend,
    formattedWeeklyDelta:
        lifeState.lifeSatisfaction.trend.abs().toStringAsFixed(1),
    deltaSign: lifeState.lifeSatisfaction.trend >= 0 ? '+' : '-',
    radarAxes: result.radarAxes,
    strategicMessage: result.strategicMessage,
    motivationalSubtitle: getMotivationalSubtitle(result.lifeScore),
    alignmentHistory: alignmentHistory,
  );
});
