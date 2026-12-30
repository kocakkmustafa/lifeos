// A sentence that counts something reads right for one, and keeps the form each
// language asks for at other numbers.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Future<AppLocalizations> _load(String code) =>
    AppLocalizations.delegate.load(Locale(code));

void main() {
  test('every counted sentence reads right for one in English', () async {
    final l = await _load('en');
    final cases = <(String, String)>[
      (
        l.rutinStringsInsightTop('name', 1),
        'Your most completed routine in the last 30 days: name (1 day).',
      ),
      (l.rutinStringsInsightsModuleValue(1, 'pct'), '1 completion · pct'),
      (
        l.rutinStringsHeatmapSummary(1, 1),
        'In the last 12 weeks: 1 day done, 1 skipped.',
      ),
      (
        l.rutinStringsWeeklySummary(1, 1),
        '1 day done in 12 weeks. Best week: 1 day.',
      ),
      (
        l.brainInsightsSummary(1, 1),
        'I caught 1 relationship — 1 strong signal. Which one do you want to look at?',
      ),
      (
        l.brainInsightDetailStats(1, 'r'),
        'Measured over 1 shared day (r = r).',
      ),
      (l.brainInsightConfDays(1), '1 day of data'),
      (
        l.brainInsightConfInsufficient(1),
        'Not enough data (1 day) — no relationship claimed',
      ),
      (
        l.brainInsightSentenceLaterPositive('a', 'b', 1),
        'After a day with higher "a", "b" tends to be higher 1 day later.',
      ),
      (
        l.brainInsightSentenceLaterNegative('a', 'b', 1),
        'After a day with higher "a", "b" tends to be lower 1 day later.',
      ),
      (
        l.brainInsightDetailSplitLater(
          'a',
          'b',
          1,
          'highDays',
          'highMean',
          'lowDays',
          'lowMean',
        ),
        'After higher "a" days (n=highDays): "b" 1 day later averaged highMean · after lower days (n=lowDays): lowMean.',
      ),
      (l.todayCaptureSaved(1), '1 entry saved'),
      (l.captureSheetApply(1), 'Add 1 entry'),
      (l.brainAnswerGroundedCells(1), 'Based on 1 cell — only your data.'),
      (l.brainSettingsCellCount(1), 'Your brain has 1 knowledge cell.'),
      (
        l.brainSetupBuiltSnack(1),
        'Your brain was built with 1 piece of information.',
      ),
      (
        l.brainSetupResultSuccess(1),
        'Your brain was built with 1 piece of information. It\'s now ready to read your days from your data alone.',
      ),
      (
        l.brainZReportResultProcessed(1),
        '1 measurement was processed into the brain. Your day is now part of your cross-domain patterns.',
      ),
      (l.brainCycleStepperDays(1), '1 day'),
      (l.brainCycleLengthDaysValue(1), '1 day'),
      (l.brainStreakRestart(1), 'Start again — your best was 1 day 💪'),
      (l.brainStreakDays(1), '1 day'),
      (
        l.educationPomodoroSessionHeadline('session', 1),
        'Session session · 1 minute left.',
      ),
      (l.educationTrackerDetailBehindByMinutes(1), '1 minute behind goal'),
      (l.saglikStringsSleepAvgLabel(1), 'Last night · average'),
      (l.saglikStringsSleepChartTitle(1), 'Last night'),
      (
        l.saglikStringsSleepInsightMeets(1),
        'The 1 recorded night is at or above your target.',
      ),
      (l.healthStringsSessionsValue(1), '1 session'),
      (l.healthActiveMinutes(1), '1 active minute'),
      (
        l.healthHowDataQuality('active', 1, 'percent'),
        'active of 1 area has enough data · average confidence percent%',
      ),
      (l.homeMetricStreak(1), 'Streak 1 day'),
      (l.homeMetricTasks('completed', 1), 'completed/1 task'),
      (l.miscProgramDurationDays(1), '1 day'),
      (
        l.miscProgramDayDoneWithRoutines('day', 1),
        '✓ Day day completed · 1 new routine added',
      ),
      (l.miscProgramDaysCompleted(1), '1 day completed 🎉'),
      (l.miscZRaporuReportCount(1), '1 report'),
      (l.miscZRaporuDataExtractedCount(1), '1 data point extracted'),
      (
        l.settingsSyncResyncDone(1, 1),
        'Re-sync complete: 1 change sent again, 1 discarded because the record was deleted elsewhere. A backup stays on this device.',
      ),
      (l.syncBackupsRunTitle('when', 1), 'when · 1 record'),
      (
        l.syncBackupsRestored(1, 1),
        '1 record restored, 1 skipped (deleted for good or missing their measurement).',
      ),
      (l.settingsMemoryFactsCount(1), '1 FACT SAVED'),
      (
        l.mentorAnswerMetric('label', 'recent', 1, 'baseline', 1),
        'label: recent on average over the last 7 days (1 day), baseline over the 30 days before (1 day).',
      ),
      (
        l.mentorAnswerMetricRecentOnly('label', 'recent', 1),
        'label: recent on average over the last 7 days (1 day); nothing earlier to compare.',
      ),
      (
        l.mentorAnswerMetricBaselineOnly('label', 'baseline', 1),
        'label: no entries in the last 7 days; baseline on average over the 30 days before (1 day).',
      ),
      (
        l.mentorAnswerSource(1),
        'Source: 1 day of your records. A pattern is not a cause.',
      ),
      (l.todayStreakDays(1), '1 day'),
      (l.discoverAreaCount(1), '1 area'),
      (l.todayWorkoutSetsCompleted('done', 1), 'done/1 set completed'),
      (l.todayWorkoutRepsLabel(1), '1 rep'),
      (l.lifeQpWeeksLeft(1), '1 week left'),
      (l.lifeFreedomYearsSwr(1), 'in 1 year · 4% safe withdrawal rate'),
      (
        l.lifeVisionReadQuote(1),
        '"You wrote it in December 2025 and read it 3 times in the last 4 months. 1 paragraph is still unchanged."',
      ),
      (l.logEditValueUnitRecords('value', 'unit', 1), 'value unit • 1 record'),
      (l.logEditRecordsCount(1), '1 record'),
      (l.onboardingItemsCount(1), '1 item'),
      (l.programsDurationDays(1), '1 day'),
      (
        l.programsGraduationSummary(
          'programName',
          'completed',
          1,
          'consistency',
          'missedSuffix',
        ),
        'Your "programName" journey is complete. You checked off completed/1 day (consistency% consistency)missedSuffix.',
      ),
      (l.programsGraduationMissedSuffix(1), ' · you missed 1 day'),
      (
        l.routinesInsightTopRoutine('name', 1),
        'name · 1 time in the last 30 days',
      ),
      (
        l.routinesHealthSyncCompleted(1),
        '✓ 1 routine completed from health data.',
      ),
      (l.routinesCountRegistered(1), '1 routine saved'),
      (
        l.templatesExpertDesignsTagline(1),
        '1 expert design · pick → customize → use',
      ),
      (l.templatesCount(1), '1 template'),
      (l.templatesStepsCount(1), '1 step'),
      (l.templatesItemsCount(1), '1 item'),
      (l.healthConnectStepsToday(1), '1 step today'),
      (l.healthTrainingSessionsCount(1, 1), '1 session · 1 min'),
      (l.weeklyValueCompletions(1), '1 completion'),
      (l.quickAddAddedEntries(1), 'Added 1 entry'),
      (l.healthNutritionMealsCount(1), '1 meal'),
      (l.healthStressDailySummary(1, 'average'), 'This week: 1 entry, average'),
      (l.healthStressBreathworkSessions(1), '1 session this week'),
      (l.healthStressMoodCount(1), '1 mood entry this period'),
      (l.archiveDeleteManyTitle(1), 'Delete 1 category permanently?'),
      (l.archiveSnackDeletedMany(1), '1 category deleted permanently'),
      (l.archiveDateDaysAgo(1), '1 day ago'),
      (l.exportPreviewWillExport(1), 'Will export: 1 entry'),
      (l.templatesMetaMarkerCount(1), '1 marker'),
      (l.templatesMetaHours(1), '1 hour'),
      (l.templatesMetaWeeks(1), '1 week'),
      (l.templatesMetaDaysPerWeek(1), '1 day / week'),
      (l.financeGoalsActiveAverage(1), '1 active goal · average'),
      (l.financeGoalsEtaMonths(1, 'amount'), '~1 month · amount/month'),
      (l.financeSubsActiveCount(1), '1 active subscription'),
      (l.aiJournalStatusApplied(1), 'Applied 1 action'),
      (l.onboardingRecoAddedWithProgram(1), '✓ 1 routine + 1 program added'),
      (l.onboardingRecoAddedRoutinesOnly(1), '✓ 1 routine added'),
      (l.importPreviewCounts(1, 1), '1 row read · 1 error'),
      (
        l.importResultSummary(1, 1, 1),
        '1 written · 1 duplicate skipped · 1 no-target row skipped',
      ),
      (l.mcpDurationDays(1), '1 day'),
      (l.mcpAccessEntry('tool', 'category', 1), 'tool · category · 1 item'),
      (
        l.aiShareHistoryNote(1),
        'The last message of this chat (your question or the AI reply) is also sent as context. LifeOS does not store that message on its server.',
      ),
      (l.nehirTomorrowRows(1), 'Tomorrow · 1 item'),
      (l.lifeStringsTasksValue(1, 1), '1 / 1 task'),
      (l.lifeStringsAreaCount(1), '1 area'),
      (l.yasamStringsGratitudeNoteCount(1), '1 note'),
      (l.chatPending(1), '1 pending note'),
      (
        l.chatPendingReady(1),
        'AI is on. Shall I turn your 1 pending note into a record?',
      ),
      (
        l.chatCandidates(1),
        'I found 1 record. I will save it once you approve:',
      ),
      (l.chatApplied(1), '1 record saved.'),
      (l.chatHabitFreqWeekly(1), '1 day a week'),
      (l.chronicBloodworkSummary(1, 'date'), '1 recorded panel · last: date'),
    ];
    for (final (actual, expected) in cases) {
      expect(actual, expected);
    }
  });

  test('other numbers keep the plural in English', () async {
    final l = await _load('en');
    expect(l.todayCaptureSaved(0), '0 entries saved');
    expect(l.todayCaptureSaved(2), '2 entries saved');
    expect(
      l.brainInsightsSummary(5, 1),
      contains('5 relationships — 1 strong signal.'),
    );
  });

  test(
    'French, Portuguese and Hindi keep the zero in the form for one',
    () async {
      final fr = await _load('fr');
      final pt = await _load('pt');
      final hi = await _load('hi');
      expect(fr.todayCaptureSaved(0), '0 entrée enregistrée');
      expect(fr.todayCaptureSaved(1), '1 entrée enregistrée');
      expect(fr.todayCaptureSaved(2), '2 entrées enregistrées');
      expect(pt.todayCaptureSaved(0), '0 registro salvo');
      expect(pt.todayCaptureSaved(2), '2 registros salvos');
      expect(hi.todayCaptureSaved(0), '0 प्रविष्टि सहेजी गई');
      expect(hi.todayCaptureSaved(2), '2 प्रविष्टियाँ सहेजी गईं');
    },
  );

  test('Polish and Arabic choose their own forms', () async {
    final pl = await _load('pl');
    expect(pl.brainCycleStepperDays(1), '1 dzień');
    expect(pl.brainCycleStepperDays(2), '2 dni');
    expect(pl.brainCycleStepperDays(5), '5 dni');
    expect(pl.lifeStringsTasksValue(0, 1), '0 / 1 zadania');
    expect(pl.lifeStringsTasksValue(0, 5), '0 / 5 zadań');
    final ar = await _load('ar');
    expect(ar.brainCycleStepperDays(1), 'يوم واحد');
    expect(ar.brainCycleStepperDays(2), 'يومان (2)');
    expect(ar.brainCycleStepperDays(5), '5 أيام');
    expect(ar.brainCycleStepperDays(20), '20 يومًا');
    expect(ar.brainCycleStepperDays(100), '100 يوم');
  });

  test('Hindi, Polish, Turkish and Arabic read as one message', () async {
    final hi = await _load('hi');
    expect(hi.aiShareHistoryNote(1), startsWith('इस चैट का पिछला संदेश '));
    expect(hi.aiShareHistoryNote(3), startsWith('इस चैट के पिछले 3 संदेश '));
    final pl = await _load('pl');
    expect(
      pl.aiShareHistoryNote(1),
      startsWith('Ostatnia wiadomość z tej rozmowy '),
    );
    expect(
      pl.aiShareHistoryNote(3),
      startsWith('Ostatnie wiadomości z tej rozmowy (3: '),
    );
    final tr = await _load('tr');
    expect(tr.aiShareHistoryNote(1), startsWith('Bu sohbetin son mesajı '));
    expect(tr.aiShareHistoryNote(3), startsWith('Bu sohbetin son 3 mesajı '));
    final ar = await _load('ar');
    expect(
      ar.aiShareHistoryNote(1),
      startsWith('تُرسَل أيضًا آخر رسالة في هذه المحادثة '),
    );
    expect(ar.aiShareHistoryNote(3), contains('وعددها 3 '));
  });

  test('Hindi nouns and verbs agree with one', () async {
    final hi = await _load('hi');
    expect(hi.yasamStringsGratitudeNoteCount(1), '1 नोट');
    expect(hi.yasamStringsGratitudeNoteCount(2), '2 नोट्स');
    expect(hi.brainInsightsSummary(1, 1), startsWith('मुझे 1 संबंध मिला '));
    expect(hi.brainInsightsSummary(5, 1), startsWith('मुझे 5 संबंध मिले '));
    expect(hi.brainInsightDetailStats(1, 'r'), startsWith('1 साझा दिन में '));
    expect(hi.brainInsightDetailStats(2, 'r'), startsWith('2 साझा दिनों में '));
    expect(hi.saglikStringsSleepInsightMeets(1), startsWith('1 दर्ज रात आपके '));
    expect(
      hi.saglikStringsSleepInsightMeets(2),
      startsWith('2 दर्ज रातों का औसत '),
    );
    expect(hi.healthHowDataQuality('1', 1, '50'), contains('क्षेत्र में '));
    expect(hi.healthHowDataQuality('2', 3, '50'), contains('क्षेत्रों में '));
    expect(
      hi.programsGraduationSummary('p', '1', 1, '100', ''),
      contains('1/1 दिन पूरा किया '),
    );
    expect(
      hi.programsGraduationSummary('p', '2', 3, '66', ''),
      contains('2/3 दिन पूरे किए '),
    );
  });
}
