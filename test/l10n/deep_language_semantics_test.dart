// Candidate only: generated-l10n and test execution UNRUN in this review.
// Root may place this in app/test/l10n after applying critical-corrections.json.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';

Future<AppLocalizations> _load(String language, [String? country]) =>
    AppLocalizations.delegate.load(
      Locale.fromSubtags(languageCode: language, countryCode: country),
    );

void main() {
  test('fr: actual generated strings retain 0', () async {
    final l10n = await _load('fr');
    expect(l10n.homeMetricHabits(0), "0 habitude");
    expect(l10n.todayHydrationRecordCount(0), "0 enregistrement");
    expect(
      l10n.lifeGoalsSummary(0, "50 %", 1),
      "0 objectif · moyenne 50 % · semaine 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(0, 2),
      "0 habitude active · série de 2 jours avec des entrées",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(0),
      "Aucun créneau de concentration terminé en attente d’enregistrement.",
    );
  });

  test('fr: actual generated strings retain 1', () async {
    final l10n = await _load('fr');
    expect(l10n.homeMetricHabits(1), "1 habitude");
    expect(l10n.todayHydrationRecordCount(1), "1 enregistrement");
    expect(
      l10n.lifeGoalsSummary(1, "50 %", 1),
      "1 objectif · moyenne 50 % · semaine 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(1, 2),
      "1 habitude active · série de 2 jours avec des entrées",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(1),
      "1 créneau de concentration terminé n’a pas pu être enregistré.",
    );
  });

  test('fr: actual generated strings retain 2', () async {
    final l10n = await _load('fr');
    expect(l10n.homeMetricHabits(2), "2 habitudes");
    expect(l10n.todayHydrationRecordCount(2), "2 enregistrements");
    expect(
      l10n.lifeGoalsSummary(2, "50 %", 1),
      "2 objectifs · moyenne 50 % · semaine 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(2, 2),
      "2 habitudes actives · série de 2 jours avec des entrées",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(2),
      "2 créneaux de concentration terminés n’ont pas pu être enregistrés.",
    );
  });

  test('pt_BR: actual generated strings retain 0', () async {
    final l10n = await _load('pt', 'BR');
    expect(l10n.homeMetricHabits(0), "0 hábitos");
    expect(l10n.todayHydrationRecordCount(0), "0 registros");
    expect(
      l10n.lifeGoalsSummary(0, "50 %", 1),
      "0 metas · média 50 % · semana 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(0, 2),
      "0 hábitos ativos · sequência de 2 dias com registros",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(0),
      "Nenhum bloco de foco concluído ficou sem salvar.",
    );
  });

  test('pt_BR: actual generated strings retain 1', () async {
    final l10n = await _load('pt', 'BR');
    expect(l10n.homeMetricHabits(1), "1 hábito");
    expect(l10n.todayHydrationRecordCount(1), "1 registro");
    expect(
      l10n.lifeGoalsSummary(1, "50 %", 1),
      "1 meta · média 50 % · semana 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(1, 2),
      "1 hábito ativo · sequência de 2 dias com registros",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(1),
      "Não foi possível salvar 1 bloco de foco concluído.",
    );
  });

  test('pt_BR: actual generated strings retain 2', () async {
    final l10n = await _load('pt', 'BR');
    expect(l10n.homeMetricHabits(2), "2 hábitos");
    expect(l10n.todayHydrationRecordCount(2), "2 registros");
    expect(
      l10n.lifeGoalsSummary(2, "50 %", 1),
      "2 metas · média 50 % · semana 1/12",
    );
    expect(
      l10n.lifeDashboardGoalsStreak(2, 2),
      "2 hábitos ativos · sequência de 2 dias com registros",
    );
    expect(
      l10n.educationPomodoroUnsavedBlocks(2),
      "Não foi possível salvar 2 blocos de foco concluídos.",
    );
  });

  test('es-419: reviewed inclusive targets, exact generated output', () async {
    final l10n = await _load('es', '419');
    expect(
      l10n.onboardingFlowLifeAlignmentProductiveHours,
      "Registrar 3 o más horas productivas",
    );
    expect(
      l10n.onboardingActivityVeryDesc,
      "6 o más sesiones intensas/semana.",
    );
    expect(
      l10n.healthInsightSleepDebtReason("5.0"),
      "Se detectó una deuda de sueño de 5.0 horas en la última semana. AASM recomienda 7 o más horas por noche.",
    );
    expect(
      l10n.healthInsightSystemStrainStep1,
      "Prioriza dormir 8 o más horas esta noche",
    );
    expect(
      l10n.healthInsightFitnessActionStep1,
      "Busca realizar 150 min o más de actividad moderada por semana (WHO)",
    );
    expect(
      l10n.healthInsightStrengthActionStep1,
      "Busca entrenar fuerza 2 o más días por semana (WHO)",
    );
    expect(
      l10n.healthInsightSleepActionStep1,
      "Busca dormir 7 o más horas por noche (AASM)",
    );
    expect(
      l10n.screeningEyeExamRationaleSenior,
      "Se recomiendan exámenes anuales de la vista para adultos de 60 años o más.",
    );
    expect(
      l10n.screeningLipidPanelRationaleSenior,
      "Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.",
    );
    expect(
      l10n.screeningDiabetesRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('es_419: production reminder source age 20', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 20,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), false);
  });

  test('es_419: production reminder source age 34', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 34,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), false);
  });

  test('es_419: production reminder source age 35', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 35,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('es_419: production reminder source age 39', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 39,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('es_419: production reminder source age 40', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 40,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('es_419: production reminder source age 59', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 59,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('es_419: production reminder source age 60', () async {
    final l10n = await _load('es', '419');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 60,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 365);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.eyeExam]!.ageRationale,
      "Se recomiendan exámenes anuales de la vista para adultos de 60 años o más.",
    );
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.",
    );
  });

  test('tr: production reminder source age 20', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 20,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), false);
  });

  test('tr: production reminder source age 34', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 34,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), false);
  });

  test('tr: production reminder source age 35', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 35,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.",
    );
  });

  test('tr: production reminder source age 39', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 39,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 1825);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.",
    );
  });

  test('tr: production reminder source age 40', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 40,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "40 yaş ve üzeri yetişkinler için yıllık lipit testi önerilir.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.",
    );
  });

  test('tr: production reminder source age 59', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 59,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 730);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "40 yaş ve üzeri yetişkinler için yıllık lipit testi önerilir.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.",
    );
  });

  test('tr: production reminder source age 60', () async {
    final l10n = await _load('tr');
    final rows = PreventiveScreeningService.generateReminders(
      l10n: l10n,
      age: 60,
    );
    final byType = {for (final row in rows) row.type: row};
    expect(byType[ScreeningType.eyeExam]!.recommendedInterval.inDays, 365);
    expect(byType[ScreeningType.lipidPanel]!.recommendedInterval.inDays, 365);
    expect(byType.containsKey(ScreeningType.diabetesScreening), true);
    expect(
      byType[ScreeningType.eyeExam]!.ageRationale,
      "60 yaş ve üzeri yetişkinler için yıllık göz muayenesi önerilir.",
    );
    expect(
      byType[ScreeningType.lipidPanel]!.ageRationale,
      "40 yaş ve üzeri yetişkinler için yıllık lipit testi önerilir.",
    );
    expect(
      byType[ScreeningType.diabetesScreening]!.ageRationale,
      "35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.",
    );
  });
}
