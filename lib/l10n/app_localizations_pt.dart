// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Aviso de privacidade';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Algumas permissões foram desativadas por segurança.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Não conseguimos concluir a desativação de algumas permissões e paramos de tentar.';

  @override
  String get pendingWithdrawalBannerOk => 'Entendi';

  @override
  String get pendingWithdrawalBannerReopen => 'Reativar as permissões';

  @override
  String get bloodCatalogRangeTitle => 'Sobre estas faixas';

  @override
  String get bloodCatalogRangeBody =>
      'Estas são faixas do catálogo, não do seu laudo laboratorial. Confira as unidades e o intervalo de referência no seu próprio laudo.';

  @override
  String get bloodCatalogReviewTitle => 'Revise seus resultados';

  @override
  String get bloodCatalogReviewBody =>
      'Um valor dentro ou fora destas faixas não permite, por si só, diagnosticar ou descartar uma condição. Converse sobre seus resultados com um profissional de saúde qualificado.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Esta tela não avalia emergências. Se tiver sintomas urgentes, procure atendimento médico de urgência.';

  @override
  String get lifeGratitudeGuidance =>
      'Você pode deixar linhas em branco. Salve quando estiver pronto.';

  @override
  String get lifeBreathingGuidance =>
      'Escolha um ritmo e acompanhe o cronômetro. Você pode pausar a qualquer momento.';

  @override
  String get settingsMentorSampleLabel => 'EXEMPLO DE ESTILO';

  @override
  String get settingsMentorCalmSample1 =>
      'Escolha um pequeno passo que pareça viável hoje.';

  @override
  String get settingsMentorCalmSample2 =>
      'Você pode ajustar seu plano sem abandoná-lo.';

  @override
  String get settingsMentorToughSample1 =>
      'Escolha sua próxima ação e decida quando vai realizá-la.';

  @override
  String get settingsMentorToughSample2 =>
      'Deixe o plano específico: o quê, quando e onde?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concentre-se no que você pode influenciar hoje.';

  @override
  String get settingsMentorStoicSample2 =>
      'Volte ao próximo passo que está ao seu alcance.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Ainda não há notas salvas nesta categoria.';

  @override
  String get settingsMemoryEmpty =>
      'Ainda não há notas salvas. Adicione uma nota acima para lembrar uma preferência ou um detalhe.';

  @override
  String get settingsMemoryExamples =>
      'Exemplo: “Prefiro treinar de manhã” ou “Estudo melhor em um ambiente silencioso”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Adicionado em $date';
  }

  @override
  String todaySleepComputationExplanation(
    String wakeTime,
    String bedTime,
    String tibMinutes,
    String tibHours,
    String solMinutes,
    String wasoMinutes,
    String tstMinutes,
    String tstHours,
    String efficiencyPercent,
  ) {
    return 'MÉTRICAS DO SONO — COMO SÃO CALCULADAS\n\n1) Tempo na cama (TIB)\n   = Horário de despertar − Horário de deitar\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Tempo total de sono (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Eficiência do sono (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinições\n  SOL  = Latência para início do sono (tempo para adormecer)\n  WASO = Vigília após o início do sono (tempo acordado durante a noite)\n\nRef.: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline =>
      '07:00 — experimente o início do dia';

  @override
  String get routinesSuggestMindRationale =>
      'Experimente um horário tranquilo que se encaixe na sua manhã.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — uma hora antes de dormir';

  @override
  String get routinesSuggestSleepRationale =>
      'Escolha um horário constante antes de dormir que funcione para você.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — fim da tarde';

  @override
  String get routinesSuggestMovementRationale =>
      'Experimente este horário e ajuste-o à sua agenda.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — combine com o café da manhã';

  @override
  String get routinesSuggestNutritionRationale =>
      'Use o café da manhã como lembrete da sua rotina.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — um bloco de foco pela manhã';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserve um bloco de foco que funcione para o seu dia.';

  @override
  String get rutinStringsRoutinesTitle => 'My routines';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Today';

  @override
  String get rutinStringsRoutinesTodayCaption => 'routines completed';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'No routines for today';

  @override
  String get rutinStringsRoutineDoneToday => 'Done today';

  @override
  String get rutinStringsRoutineWaitingToday => 'Waiting today';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'last 7 days $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Complete today';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Complete $name today';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Completed';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Routine insights';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'No routines yet';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'You have no saved routines. They will be listed here once they exist.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'routines';

  @override
  String get rutinStringsInsightsTitle => 'Routine insights';

  @override
  String get rutinStringsInsightsConsistency => 'Consistency';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'last 30 days, average per routine';

  @override
  String get rutinStringsInsightsStatActive => 'Active routines';

  @override
  String get rutinStringsInsightsStatLast30 => 'Last 30 days';

  @override
  String get rutinStringsInsightsStatTotal => 'Total';

  @override
  String rutinStringsInsightTop(String name, int n) {
    return 'Your most completed routine in the last 30 days: $name ($n days).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Your strongest weekday: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'By area';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    return '$count completions · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Health data';

  @override
  String get rutinStringsRoutineStreakCaption => 'day streak';

  @override
  String get rutinStringsRoutineLongest => 'Longest';

  @override
  String get rutinStringsRoutineStrength => 'Habit strength';

  @override
  String get rutinStringsRoutineLast30 => 'Last 30 days';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n d';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'A grace day was used; the streak continues.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Today';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Details';

  @override
  String get rutinStringsRoutineKvArea => 'Area';

  @override
  String get rutinStringsRoutineKvFrequency => 'Frequency';

  @override
  String get rutinStringsRoutineKvStreakType => 'Streak type';

  @override
  String get rutinStringsRoutineKvCritical => 'Important';

  @override
  String get rutinStringsRoutineKvReminder => 'Reminder';

  @override
  String get rutinStringsRoutineKvTracking => 'Tracking';

  @override
  String get rutinStringsRoutineKvIdentity => 'Identity statement';

  @override
  String get rutinStringsRoutineKvTemplate => 'Template source';

  @override
  String get rutinStringsRoutineYes => 'Yes';

  @override
  String get rutinStringsHeatmapTitle => 'Last 12 weeks';

  @override
  String get rutinStringsHeatmapLegendDone => 'Done';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Skipped';

  @override
  String get rutinStringsHeatmapLegendNone => 'No record';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    return 'In the last 12 weeks: $done days done, $skipped skipped.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'done';

  @override
  String get rutinStringsHeatmapStateSkipped => 'skipped';

  @override
  String get rutinStringsHeatmapStateNone => 'no record';

  @override
  String get rutinStringsWeeklyTitle => 'Weekly completion';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Days done per week: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    return '$total days done in 12 weeks. Best week: $best days.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'No completed days in this period.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notes';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Domingo às 20:00 — revisão semanal';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Reserve um horário semanal para revisar suas finanças.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Experimente 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Escolha um horário regular que se encaixe no seu dia.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Considere uma revisão semanal';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Experimente uma frequência semanal e ajuste conforme necessário.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — um período de foco pela manhã';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Escolha um horário de estudo que se encaixe na sua agenda.';

  @override
  String get financeMerchantLabel => 'Estabelecimento';

  @override
  String get lifeJournalTemplatesSub =>
      'Gratidão, Estoicismo, Páginas matinais';

  @override
  String get brainInsightsRecordedData => 'DADOS REGISTRADOS';

  @override
  String get nightThemeSystem => 'Sistema';

  @override
  String get nightThemeLight => 'Claro';

  @override
  String get nightThemeDark => 'Escuro';

  @override
  String get nightThemeHelp =>
      'Sistema acompanha a aparência do seu dispositivo.';

  @override
  String get ageGateTitle => 'Antes de começar';

  @override
  String get ageGateIntro =>
      'Conte para nós o ano e o mês do seu nascimento. Guardamos apenas o resultado desta verificação, nunca a sua data de nascimento.';

  @override
  String get ageGateYearLabel => 'Ano de nascimento';

  @override
  String get ageGateMonthLabel => 'Mês de nascimento';

  @override
  String get ageGateContinue => 'Continuar';

  @override
  String get ageGateLockedTitle => 'O LifeOS não está disponível para você';

  @override
  String get ageGateLockedBody =>
      'Obrigado por ser sincero. O LifeOS foi feito para adultos, por isso não podemos abrir o app para você. Nada neste dispositivo foi apagado e você pode exportar seus dados a qualquer momento.';

  @override
  String get ageGateExportData => 'Exportar meus dados';

  @override
  String get health => 'Saúde';

  @override
  String get finance => 'Finanças';

  @override
  String get education => 'Educação';

  @override
  String get life => 'Vida';

  @override
  String get profile => 'Perfil';

  @override
  String get steps => 'Passos';

  @override
  String get sleep => 'Sono';

  @override
  String get heartRate => 'Frequência cardíaca';

  @override
  String get weight => 'Peso';

  @override
  String get budget => 'Orçamento';

  @override
  String get goals => 'Metas';

  @override
  String get journal => 'Diário';

  @override
  String get vehicle => 'Veículo';

  @override
  String get today => 'Hoje';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Adicionar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Carregando...';

  @override
  String get error => 'Erro';

  @override
  String get success => 'Sucesso';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get version => 'Versão';

  @override
  String get calories => 'Calorias';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carboidratos';

  @override
  String get fat => 'Gordura';

  @override
  String get fiber => 'Fibras';

  @override
  String get water => 'Água';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'O LifeOS é uma ferramenta criada para ajudar você a acompanhar métricas pessoais de saúde. Ele não se destina a diagnosticar, tratar ou oferecer orientação médica. Os dados e as análises do app não substituem um profissional de saúde qualificado.\n\nNão tome decisões sobre sua saúde com base apenas nos dados do LifeOS. Consulte um profissional de saúde habilitado antes de alterar qualquer medicamento, tratamento ou iniciar um novo regime.\n\nEm uma emergência, ligue imediatamente para o número de emergência da sua região.\n\nAo usar o LifeOS, você aceita este aviso.';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'Li e aceito este aviso';

  @override
  String get medicalDisclaimerAcceptButton => 'Continuar';

  @override
  String get medicalDisclaimerCloseButton => 'Fechar';

  @override
  String get close => 'Fechar';

  @override
  String get restorePurchases => 'Restaurar';

  @override
  String get restoreCompleted =>
      'Restauração solicitada. O acesso aparece após a verificação da compra. Se nada mudar, confira a conta usada na loja.';

  @override
  String get subscriptionActivated => 'Sua assinatura está ativa.';

  @override
  String get addVehicle => 'Adicionar veículo';

  @override
  String get invalidNumber => 'Insira um número válido';

  @override
  String get biologicalAge => 'Idade biológica';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Cruze padrões.';

  @override
  String get appFailureDetailsLabel => 'Detalhes';

  @override
  String get brainAskSectionLabel => 'PERGUNTE AO BRAIN';

  @override
  String get brainAskHelper =>
      'Faça uma pergunta com base nos dados da sua vida — por exemplo, \"o que faço nos dias em que durmo melhor?\"';

  @override
  String get brainAskThinking => 'O Brain está pensando…';

  @override
  String get brainAskButton => 'Perguntar ao Brain';

  @override
  String get brainDisclaimerShort =>
      'As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainInsightsEmpty =>
      'Ainda não há padrões. A análise precisa de pelo menos 14 dias com dados sobrepostos, como humor e sono nos mesmos dias. Um padrão não é garantido, mesmo quando há dados suficientes.';

  @override
  String get brainInsightsEmptyCta => 'Começar com um modelo';

  @override
  String get brainInsightActionCta => 'Transformar em rotina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Encontrei $total relações — $strong sinais fortes. Qual você quer explorar?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Todos · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fortes · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Nenhum padrão forte neste filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Os padrões são correlações. Força ≥ 0,85: forte · 0,60–0,85: possível · pelo menos 14 dias em comum. Não implicam causalidade — são sinais que variam juntos.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quando \"$a\" aumenta, \"$b\" também tende a aumentar.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quando \"$a\" aumenta, \"$b\" tende a diminuir.';
  }

  @override
  String get brainVerdictStrong => 'forte';

  @override
  String get brainVerdictCandidate => 'possível';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Medido em $n dias em comum (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Período: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlação, não causalidade — um sinal para acompanhar, não um diagnóstico.';

  @override
  String get brainInsightConfHigh => 'Confiança alta';

  @override
  String get brainInsightConfMedium => 'Confiança média';

  @override
  String get brainInsightConfLow => 'Confiança baixa';

  @override
  String get brainInsightConfUncertain => 'Incerto';

  @override
  String get periodSummaryTitle => 'Period summary';

  @override
  String get periodSummaryComputedNote =>
      'Calculated on this device from your records.';

  @override
  String get periodSummaryWeek => 'This week';

  @override
  String get periodSummaryMonth => 'This month';

  @override
  String get periodSummaryWeekSoFar =>
      'This week so far, compared with the same part of last week.';

  @override
  String get periodSummaryMonthSoFar =>
      'This month so far, compared with the same part of last month.';

  @override
  String get periodSummaryEmpty =>
      'No records in this area for this period yet.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on $count days',
      one: 'on 1 day',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Average $mean (lowest $min, highest $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'One value: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries marked as did not happen, counted as 0',
      one: '1 entry marked as did not happen, counted as 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'No records this period';

  @override
  String periodSummaryPrevious(String records) {
    return 'Previous period: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'No records in the previous period, so no comparison.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Average change: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Average unchanged';

  @override
  String get periodSummaryMeanTooLittle =>
      'Too few values to compare averages.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Averages could not be compared.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'Sources: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more records not listed',
      one: '1 more record not listed',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'did not happen';

  @override
  String get periodSummaryHiddenNote =>
      'Areas whose category is turned off in memory settings are not shown here.';

  @override
  String get periodSummaryNearZero => 'almost 0';

  @override
  String brainInsightConfDays(Object n) {
    return '$n dias de dados';
  }

  @override
  String brainInsightConfInsufficient(Object n) {
    return 'Dados insuficientes ($n dias) — nenhuma relação afirmada';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Uma relação, não uma causa';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais alto no dia seguinte.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais baixo no dia seguinte.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Intervalo de 95% para r: $low a $high.';
  }

  @override
  String brainInsightDetailSplit(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Dias com \"$a\" mais alto (n=$highDays): \"$b\" teve média $highMean · dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightDetailSplitLagged(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Depois de dias com \"$a\" mais alto (n=$highDays): \"$b\" no dia seguinte teve média $highMean · depois de dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais alto $days dias depois.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais baixo $days dias depois.';
  }

  @override
  String brainInsightDetailSplitLater(
    Object a,
    Object b,
    int days,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Depois de dias com \"$a\" mais alto (n=$highDays): \"$b\" $days dias depois teve média $highMean · depois de dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": ainda não há dias em comum suficientes — faltam: $days.';
  }

  @override
  String get appLockTitle => 'O LifeOS está bloqueado';

  @override
  String get appLockSubtitle => 'Desbloqueie para continuar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockReason => 'Desbloqueie o LifeOS para ver seus dados';

  @override
  String get appLockUnavailable =>
      'Configure Face ID, Touch ID, digital ou um código do dispositivo para usar o bloqueio do app.';

  @override
  String get appLockSettingTitle => 'Bloqueio do app';

  @override
  String get appLockSettingSub =>
      'Pedir Face ID, digital ou o código do dispositivo ao abrir o LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Pular um dia não desfaz um hábito — pesquisas mostram que uma única pausa não faz você voltar atrás. Retome de onde parou.';

  @override
  String get reengageChannelName => 'Lembretes gentis';

  @override
  String get reengageChannelDesc =>
      'Um convite ocasional e gentil para rever o que seu gêmeo aprendeu — sem insistência.';

  @override
  String get earlyWindowTitle => 'Segunda semana — a curva mais difícil';

  @override
  String get earlyWindowBody =>
      'Os hábitos se consolidam em cerca de 66 dias, em média, e é nas semanas 2–3 que a maioria das pessoas tropeça. Pular um dia não desfaz nada — pequenos passos bastam.';

  @override
  String get reengageTitle => 'Uma semana tranquila — tudo bem';

  @override
  String get reengageBody =>
      'Dois minutos bastam para ver o que seu gêmeo aprendeu sobre você. Não é preciso registrar nada.';

  @override
  String get routinesTodayCompleteAction => 'Concluir';

  @override
  String get routinesSkipToday => 'Pular hoje de propósito';

  @override
  String get routinesSkipTodaySub =>
      'Não prejudica sua sequência nem sua força — é uma escolha, não uma falha.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name foi pulado hoje — sua sequência está preservada.';
  }

  @override
  String get todayFreshStartKicker => 'RECOMEÇO';

  @override
  String get todayFreshStartWeek =>
      'Nova semana — um bom momento para começar algo pequeno.';

  @override
  String get todayFreshStartMonth =>
      'Novo mês — um bom momento para começar algo pequeno.';

  @override
  String get todayFreshStartCta => 'Explorar programas';

  @override
  String get todayFreshStartDismiss => 'Hoje não';

  @override
  String get routinesStrengthLabel => 'FORÇA DO HÁBITO';

  @override
  String get routinesStrengthHint =>
      'Os dias recentes têm mais peso — uma falha reduz a força, mas nunca a zera.';

  @override
  String get settingsRowYourDataTitle => 'Sobre seus dados';

  @override
  String get settingsRowYourDataSub =>
      'Onde ficam, o que a IA vê, o que é sincronizado';

  @override
  String get yourDataTitle => 'Seus dados';

  @override
  String get yourDataHero =>
      'Registros locais. Entradas manuais funcionam offline.';

  @override
  String get yourDataWhereTitle => 'ONDE FICAM';

  @override
  String get yourDataWhereBody =>
      'O LifeOS mantém os registros neste dispositivo. Se você ativar a sincronização na nuvem, os registros das medições compatíveis também serão enviados à sua conta. A proteção do armazenamento depende da plataforma e do tipo de armazenamento.';

  @override
  String get yourDataAiTitle => 'O QUE A IA VÊ';

  @override
  String get yourDataAiBody =>
      'A IA online recebe apenas o texto mostrado em uma aprovação separada para cada solicitação, incluindo uma data de referência local quando necessário. A aprovação informa o provedor e o modelo. Seu histórico salvo, suas fotos e seus áudios não são anexados automaticamente. O registro manual funciona offline sem IA.';

  @override
  String get yourDataSyncTitle =>
      'O QUE É SINCRONIZADO — SOMENTE SE VOCÊ ATIVAR';

  @override
  String get yourDataSyncBody =>
      'A sincronização na nuvem fica desativada até você habilitá-la em uma conta conectada. Ela abrange as medições e registros compatíveis; não é um backup completo de todas as áreas. Revise os detalhes de privacidade antes de ativar a sincronização ou fontes de dados externas.';

  @override
  String get yourDataProofTitle => 'CONFIRA POR CONTA PRÓPRIA';

  @override
  String get yourDataProofBody =>
      'O registro manual e as análises locais disponíveis funcionam offline. A IA online opcional precisa de conexão, serviço disponível e sua aprovação do texto exato de cada solicitação. A sincronização na nuvem é uma escolha separada; o registro manual continua disponível quando a IA está indisponível.';

  @override
  String get yourDataYoursTitle => 'OS DADOS SÃO SEUS PARA LEVAR';

  @override
  String get yourDataBackupCta => 'Faça backup dos seus dados';

  @override
  String get yourDataPolicyCta => 'Política de privacidade';

  @override
  String get todayCaptureHint => 'Digite: \"café 45, água 500, dormi 8 horas\"';

  @override
  String get todayCaptureVoiceStart => 'Conte seu dia';

  @override
  String get todayCaptureVoiceStop => 'Parar e inserir o texto';

  @override
  String get todayCaptureVoiceUnavailable =>
      'A entrada por voz não está disponível neste dispositivo ou idioma. Você pode digitar.';

  @override
  String todayCaptureSaved(Object count) {
    return '$count registros salvos';
  }

  @override
  String get captureSheetTitle => 'VEJA O QUE ENTENDI';

  @override
  String get captureSheetUnknown => 'não entendido — não será salvo';

  @override
  String get captureSheetUnknownLabel => 'Não entendido';

  @override
  String get captureSheetLowConfidence => 'confira isto';

  @override
  String get captureSheetEdit => 'Corrigir valor';

  @override
  String get captureSheetEditInvalid =>
      'Este valor não corresponde a este tipo de registro.';

  @override
  String captureSheetApply(Object count) {
    return 'Adicionar $count registros';
  }

  @override
  String get captureSheetCancel => 'Cancelar';

  @override
  String get captureTypeExpense => 'Despesa';

  @override
  String get captureTypeIncome => 'Receita';

  @override
  String get captureTypeWater => 'Água';

  @override
  String get captureTypeSleep => 'Sono';

  @override
  String get captureTypeCaffeine => 'Cafeína';

  @override
  String get captureTypeWorkout => 'Exercício';

  @override
  String get captureTypeSteps => 'Passos';

  @override
  String get captureTypeMood => 'Humor';

  @override
  String get captureTypeBill => 'Fatura';

  @override
  String get captureTypeAppointment => 'Compromisso';

  @override
  String get captureTypeWarranty => 'Garantia';

  @override
  String get captureTypeReceipt => 'Recibo';

  @override
  String get captureSheetDateNeeded => 'data necessária';

  @override
  String get captureTwinTitle => 'Parece duplicado';

  @override
  String get captureTwinBody =>
      'Você já salvou algo muito parecido. Adicionar mesmo assim?';

  @override
  String get captureTwinAdd => 'Adicionar mesmo assim';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count já salvo(s) — ignorado(s)';
  }

  @override
  String get financeDueTitle => 'VENCE AGORA';

  @override
  String get financeDueConfirm => 'Registrar';

  @override
  String get financeDueSkip => 'Pular';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title registrado';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / ano';
  }

  @override
  String get financeSubsDueBadge => 'vence agora';

  @override
  String get financeSubKindSubscription => 'Assinatura';

  @override
  String get financeSubKindBill => 'Conta';

  @override
  String get financeSubKindRent => 'Aluguel';

  @override
  String get financeSubKindSalary => 'Salário';

  @override
  String get financeSubsFieldNextCharge => 'Próximo vencimento (opcional)';

  @override
  String get financeBudgetMethodFlat => 'Livre';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Base zero';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Não alocado: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Alocado em excesso: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Cada unidade tem uma função.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Nenhuma receita registrada neste mês — não é possível calcular metas, e não vamos inventá-las.';

  @override
  String get financeBudgetApply503020 => 'Aplicar a partir da receita real';

  @override
  String get financeBudget503020Applied =>
      '3 envelopes definidos a partir da receita real deste mês';

  @override
  String get financeBudgetCatNeeds => 'Necessidades';

  @override
  String get financeBudgetCatWants => 'Desejos';

  @override
  String get financeBudgetCatSavings => 'Economia';

  @override
  String get financeReflectTitle => 'REFLEXÃO SEMANAL';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Nesta semana você gastou $amount — $category foi a principal categoria.';
  }

  @override
  String get financeReflectQuestion =>
      'O que fez sentido e o que foi hábito? Sem julgamento — apenas observe.';

  @override
  String get financeReflectCta => 'Anotar';

  @override
  String get financeReflectJournalTitle => 'Reflexão financeira semanal';

  @override
  String get financeReflectSaved => 'Salvo no seu diário';

  @override
  String get financeDueNotifTitle => 'Um item recorrente está vencendo';

  @override
  String get financeDueNotifBody =>
      'Confirme ou pule na tela Finanças — nada é registrado sem você.';

  @override
  String get financeReflectNotifTitle => 'Reflexão financeira de 2 minutos';

  @override
  String get financeReflectNotifBody =>
      'A semana está terminando — veja rapidamente para onde foi seu dinheiro.';

  @override
  String get brainInsightHideWrong => 'Incorreto · ocultar';

  @override
  String get brainMiniChartInsufficient => 'dados insuficientes';

  @override
  String get brainAskFieldHint => 'Faça uma pergunta ao seu Brain…';

  @override
  String get brainAnswerNeedsModel =>
      'A IA está indisponível. Seus dados salvos e padrões locais continuam disponíveis.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Com base em $count células — apenas seus dados.';
  }

  @override
  String get brainSettingsTopBar => 'Configurações do Brain';

  @override
  String get brainSettingsSubtitle =>
      'Gerencie a disponibilidade do Brain, o armazenamento local e as opções de privacidade.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDADE';

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsCycleSection =>
      '🩸 ACOMPANHAMENTO MENSTRUAL / DO CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Fica inteiramente no seu dispositivo. Se você ativar, um cartão do ciclo aparecerá na tela Hoje; as informações da fase serão incluídas nas análises junto com humor e sono.';

  @override
  String get brainSettingsOpenCycleTracking => 'Ativar acompanhamento do ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Cartão do ciclo ativado na tela Hoje.';

  @override
  String get brainSettingsStatsSection => '📊 ESTATÍSTICAS DO BRAIN';

  @override
  String get brainSettingsReportDesc =>
      'Viu algo incorreto ou inadequado na IA? Sinalize — seu relato fica privado neste dispositivo.';

  @override
  String get aiReportTitle => 'Relatar uma resposta da IA';

  @override
  String get aiReportSubtitle =>
      'Sinalize uma resposta de IA incorreta ou inadequada. Sua denúncia fica salva neste dispositivo; você também pode enviá-la ao suporte por e-mail.';

  @override
  String get aiReportReasonInaccurate => 'Incorreto';

  @override
  String get aiReportReasonInappropriate => 'Inadequado';

  @override
  String get aiReportReasonUnhelpful => 'Pouco útil';

  @override
  String get aiReportReasonOther => 'Outro';

  @override
  String get aiReportNoteHint => 'Adicione detalhes (opcional)';

  @override
  String get aiReportSubmit => 'Enviar relato';

  @override
  String get aiReportSaved =>
      'Obrigado — seu relato foi salvo neste dispositivo.';

  @override
  String get brainSettingsResetSection => '🗑 REDEFINIR BRAIN';

  @override
  String get brainSettingsResetDesc =>
      'Exclui permanentemente todas as células de conhecimento do seu Brain. Isso não pode ser desfeito — tenha cuidado.';

  @override
  String get brainSettingsResetting => 'Redefinindo…';

  @override
  String get brainSettingsResetButton => 'Redefinir Brain';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Seu Brain permanece neste dispositivo; a IA online recebe somente o texto que você aprova em cada solicitação. As sugestões são informativas; não são orientação médica nem de investimentos.';

  @override
  String get brainSettingsDisclaimer =>
      'As sugestões do Brain usam as informações disponíveis no app. São apenas informativas, não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainSettingsPrivacyCard =>
      'Os registros do Brain são armazenados neste dispositivo. O status do armazenamento é mostrado aqui, incluindo um aviso se os registros forem temporários. A IA online opcional envia apenas o texto que você aprova para cada solicitação; a sincronização na nuvem e as fontes de dados externas são escolhas separadas.';

  @override
  String get brainStorageFallbackWarning =>
      'Não foi possível abrir o banco de dados criptografado do Brain neste dispositivo, então ele está funcionando na memória temporária: tudo o que for escrito nesta sessão NÃO será salvo e será perdido ao fechar o app. Reiniciar o app geralmente resolve.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nível';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Carregado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Recursos';

  @override
  String get brainTierBasic => 'Básico (somente texto)';

  @override
  String get brainTierStandard => 'Padrão (texto + RAG)';

  @override
  String get brainTierFull => 'Completo (multimodal)';

  @override
  String get brainTierNone => 'Nenhum';

  @override
  String get brainCapabilityGenerate => 'Geração de texto';

  @override
  String get brainCapabilityEmbed => 'Busca semântica';

  @override
  String get brainCapabilityFunctionCall => 'Extração estruturada';

  @override
  String get brainCapabilityTranscribe => 'Fala para texto';

  @override
  String get brainCapabilityVision => 'Compreensão visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Seu Brain ainda não tem células de conhecimento. Alimente-o com a \"Configuração do Brain\" ou processe seu dia com o \"Z-Report\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Seu Brain tem $count células de conhecimento.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Não foi possível carregar o modelo. Verifique a memória disponível no dispositivo. Novos downloads precisam de conexão, consentimento para baixar e uma credencial verificada do Hugging Face. Você pode tentar novamente.';

  @override
  String get brainSettingsResetDone => 'Seu Brain foi redefinido.';

  @override
  String get brainSettingsResetDialogBody =>
      'TODAS as células de conhecimento do seu Brain (perfil de saúde, metas, dias processados, padrões extraídos) serão excluídas permanentemente.';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta ação não pode ser desfeita.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configuração do Brain';

  @override
  String get brainSetupTitle => 'Alimente seu Brain';

  @override
  String get brainSetupSubtitle =>
      'As informações que você fornece ficam NO SEU DISPOSITIVO e formam seu Brain pessoal. Elas não são anexadas automaticamente às solicitações de IA online — a IA opcional envia apenas o texto que você aprova a cada vez. Compartilhe o quanto quiser; tudo é opcional.';

  @override
  String get privacyHook3 =>
      'A IA online opcional precisa de conexão e da sua aprovação do texto exato de cada solicitação. A aprovação informa o provedor e o modelo. Os registros manuais funcionam sem IA.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SAÚDE';

  @override
  String get brainSetupHealthDesc =>
      'Para o Brain manter as sugestões seguras — o que você adiciona não é um diagnóstico, é apenas contexto.';

  @override
  String get brainSetupDiseasesLabel => 'Condições';

  @override
  String get brainSetupDiseasesHint => 'Ex.: diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'Ex.: amendoim, pólen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'Ex.: metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'Ex.: vitamina D, ômega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 QUEM SOU HOJE';

  @override
  String get brainSetupCurrentSelfHint =>
      'Como você se descreveria neste momento?';

  @override
  String get brainSetupDreamSelfSection => '✨ QUEM QUERO SER';

  @override
  String get brainSetupDreamSelfHint => 'Quem você quer se tornar?';

  @override
  String get brainSetupGoalsSection => '🎯 METAS';

  @override
  String get brainSetupGoalsDesc => 'Podem ser concretas ou abstratas.';

  @override
  String get brainSetupGoalsLabel => 'Suas metas';

  @override
  String get brainSetupGoalsHint =>
      'Correr uma maratona / Menos tempo de tela…';

  @override
  String get brainSetupSeeding => 'Construindo o Brain…';

  @override
  String get brainSetupBuildButton => 'Construir meu Brain';

  @override
  String get brainSetupSkipButton => 'Pular por enquanto';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Adicione pelo menos uma informação para construir seu Brain (uma condição, uma meta ou \"quem sou hoje\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Seu Brain foi construído com $count informações.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Seu Brain foi construído com $count informações. Agora está pronto para interpretar seus dias apenas com seus dados.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Não foram encontradas informações para adicionar ao Brain. Preencha os campos e tente novamente, se quiser.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · CONSTRUÍDO';

  @override
  String get brainSetupDisclaimer =>
      'As informações que você fornece ficam no seu dispositivo. As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainSetupAddButton => 'Adicionar';

  @override
  String get brainZReportMicFailed =>
      'Não foi possível iniciar o microfone — a gravação não começou e nada foi capturado. Verifique a permissão do microfone ou apenas digite seu dia abaixo.';

  @override
  String get brainZReportMicDenied =>
      'O acesso ao microfone foi negado, então a gravação não começou. Para permitir, abra os Ajustes, vá nas permissões deste app e ative o microfone — ou escreva seu dia abaixo.';

  @override
  String get brainZReportMicOpenSettings => 'Abrir ajustes';

  @override
  String get brainZReportPhotoPrompt =>
      'Descreva os alimentos e as bebidas que você vê nesta foto, com porções aproximadas. Responda em uma frase curta. Se não tiver certeza, diga isso em vez de adivinhar.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Não foi possível analisar algumas fotos, que foram deixadas de fora. Confira o texto acima antes de processar.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Suas fotos não foram analisadas: a análise de fotos não está disponível no momento. Elas não foram adicionadas ao relatório de hoje.';

  @override
  String get brainZReportAbsentValue => 'não aconteceu';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Processe seu dia no Brain';

  @override
  String get brainZReportSubtitle =>
      'À noite, descreva seu dia em algumas frases — o Brain aprende apenas com os SEUS dados, que ficam no dispositivo. Se você usar a IA online para processá-los, somente o texto que você aprova é enviado.';

  @override
  String get brainZReportVoiceSection => '🎙 RELATO POR VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Inicie a gravação, conte seu dia e pare. Após a transcrição, você pode editar o texto abaixo — ou digitá-lo por conta própria.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DA REFEIÇÃO';

  @override
  String get brainZReportFoodDesc =>
      'Fotografe suas refeições — quando a IA estiver pronta, ela analisará cada foto automaticamente (tipo de alimento + porção).';

  @override
  String get brainZReportTakePhoto => 'Tirar foto';

  @override
  String get brainZReportPickGallery => 'Escolher da galeria';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analisada automaticamente quando a IA estiver pronta.';

  @override
  String get brainZReportProcessSection => '📝 PROCESSAR O DIA';

  @override
  String get brainZReportProcessing => 'O Brain está processando…';

  @override
  String get brainZReportEmptyNote =>
      'Para processar, primeiro descreva seu dia em algumas frases ou adicione uma foto de refeição.';

  @override
  String get brainZReportNoMetrics =>
      'Ainda não foi possível extrair algo mensurável deste relato.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count medições foram processadas no Brain. Seu dia agora faz parte dos padrões entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · PROCESSADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas aguardam confirmação (possível contagem duplicada): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'O que você fez hoje? Ex.: \"Bebi 2 litros de água, dei 8.000 passos, caminhei 30 minutos à noite…\"';

  @override
  String get brainZReportTranscribing => 'Transcrevendo…';

  @override
  String get brainZReportStopRecording => 'Parar gravação';

  @override
  String get brainZReportStartRecording => 'Iniciar gravação';

  @override
  String get brainZReportRecordingPulse => 'Gravando';

  @override
  String get brainZReportDisclaimer =>
      'As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainCycleOptInQuestion =>
      'Quer acompanhar sua menstruação / seu ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Os dados ficam inteiramente no seu dispositivo e nunca saem dele. Você pode desativar e excluir tudo a qualquer momento.';

  @override
  String get brainCycleOptInYes => 'Sim, configurar';

  @override
  String get brainCycleOptInNo => 'Não';

  @override
  String get brainCycleOptInSkip => 'Pular por enquanto';

  @override
  String get brainCycleSetupTitle => 'CONFIGURAÇÃO DO CICLO';

  @override
  String get brainCycleAvgLength => 'Duração média do ciclo';

  @override
  String get brainCycleLastPeriodStart => 'Início da última menstruação';

  @override
  String get brainCycleRegularityLabel => 'Regularidade';

  @override
  String get brainCycleStatusOptional => 'Situação (opcional)';

  @override
  String get brainCycleClear => 'limpar';

  @override
  String get brainCycleSaving => 'Salvando…';

  @override
  String get brainCycleSave => 'Salvar';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value dias';
  }

  @override
  String get brainCycleChange => 'alterar';

  @override
  String get brainCycleTodaysPhase => 'FASE DE HOJE';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Latest test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'values';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'reference $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'This value';

  @override
  String get saglikDetayStringsConsultTag => 'Talk to a doctor';

  @override
  String get saglikDetayStringsRecoveryToday => 'Recovery · today';

  @override
  String get saglikDetayStringsFactors => 'Factors';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Recovery appears here once sleep, HRV or heart-rate data is available.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'No stress entries yet.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analysis · latest';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performance · $def nutrition and metabolic';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'insights';

  @override
  String get saglikDetayStringsSeverityAlert => 'Alert';

  @override
  String get saglikDetayStringsSeverityWarning => 'Attention';

  @override
  String get saglikDetayStringsSeverityNudge => 'Suggestion';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Training';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Nutrition';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Meds';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'This screen shows your saved program. Changing it by chat is coming soon.';

  @override
  String get saglikDetayStringsProgramActive => 'Active';

  @override
  String get saglikDetayStringsProgramPaused => 'Paused';

  @override
  String get brainCycleEdit => 'Editar';

  @override
  String get brainCycleLengthRow => 'Duração do ciclo';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count dias';
  }

  @override
  String get brainCycleStatusRow => 'Status';

  @override
  String get brainCycleRegularityRegular => 'Regular';

  @override
  String get brainCycleRegularityIrregular => 'Irregular';

  @override
  String get brainCycleStatusPregnancy => 'Gravidez';

  @override
  String get brainCycleStatusBreastfeeding => 'Amamentação';

  @override
  String get brainCycleStatusBirthControl => 'Anticoncepcional';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopausa';

  @override
  String get brainCycleSyncAction => 'Atualizar a partir dos dados de saúde';

  @override
  String get brainCycleSyncDialogTitle => 'Atualizar a referência do ciclo?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Seus dados de saúde indicam o início da última menstruação em $date. Atualizar a referência do ciclo para esta data?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Atualizar';

  @override
  String get brainCycleSyncDialogCancel => 'Cancelar';

  @override
  String get brainCycleSyncNoData =>
      'Nenhum registro menstrual encontrado nos seus dados de saúde.';

  @override
  String get brainCycleSyncDenied =>
      'Permissão negada. Ative o acesso nas configurações de Saúde para sincronizar.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Lê diretamente do Apple Health / Health Connect. Nada sai do seu dispositivo.';

  @override
  String get brainMoodErrorRead =>
      'Não foi possível ler agora. Seus dados estão seguros no dispositivo.';

  @override
  String get brainMoodRetry => 'Tentar de novo';

  @override
  String get brainMoodTodayLabel => 'HOJE';

  @override
  String get brainMoodEditLink => 'editar';

  @override
  String get brainMoodRow => 'Seu humor';

  @override
  String get brainEnergyRow => 'Energia';

  @override
  String get brainMoodFormTitle => 'COMO VOCÊ ESTÁ HOJE?';

  @override
  String get brainMoodLabel => 'Humor';

  @override
  String get brainMoodFactorsLabel => 'Fatores contribuintes';

  @override
  String get brainMoodFactorsHide => 'ocultar';

  @override
  String get brainMoodFactorsAdd => 'adicionar';

  @override
  String get brainMoodSaving => 'Salvando…';

  @override
  String get brainMoodSave => 'Salvar';

  @override
  String get brainMoodHistoryDisconnected =>
      'Não foi possível conectar. Seus dados estão seguros no dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Você ainda não tem registros de humor. Faça o primeiro.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 dias';

  @override
  String get brainMoodHistorySubtitle =>
      'Seu humor dia a dia. Quanto maior, melhor.';

  @override
  String get brainMoodHistoryRecentEntries => 'REGISTROS RECENTES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energia $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Sequência atual';

  @override
  String get brainStreakLongest => 'Mais longa';

  @override
  String brainStreakRestart(Object days) {
    return 'Recomece — seu recorde foi de $days dias 💪';
  }

  @override
  String get brainStreakOneDay => '1 dia';

  @override
  String brainStreakDays(Object count) {
    return '$count dias';
  }

  @override
  String get brainStreakFreezeActive =>
      'Proteção ativa — sua sequência está preservada';

  @override
  String get brainStreakHeatmapEmpty =>
      'Ainda não há dados. Conclua seu primeiro dia.';

  @override
  String get brainStreakLegendCompleted => 'concluído';

  @override
  String get brainStreakLegendSkipped => 'pulado';

  @override
  String get brainStreakLegendMissed => 'não realizado';

  @override
  String get brainStreakBadgeDay => 'dias';

  @override
  String get brainDomainAddAction => '+ Adicionar';

  @override
  String get brainDomainTodayLabel => 'HOJE';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Ainda não há resumo de hoje. Ele é preenchido ao longo do dia.';

  @override
  String get educationAreaTitle => 'Áreas · Educação';

  @override
  String get educationPillToday => 'Hoje';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Livros';

  @override
  String get educationCoursesEmpty => 'Você ainda não adicionou cursos.';

  @override
  String get educationBooksEmpty => 'Você ainda não adicionou livros.';

  @override
  String get lifeDailySummaryTitle => 'Resumo diário';

  @override
  String get domainContentEmptyDefault =>
      'Ainda não há dados. Faça seu primeiro registro.';

  @override
  String get healthRoleCoach => 'TREINADOR';

  @override
  String get brainMetricWater => 'Água';

  @override
  String get brainMetricSleep => 'Sono';

  @override
  String get brainMetricSteps => 'Passos';

  @override
  String get brainMetricMood => 'Humor';

  @override
  String get brainMetricWorkout => 'Treino';

  @override
  String get brainMetricWeight => 'Peso';

  @override
  String get brainMetricCaffeine => 'Cafeína';

  @override
  String get brainMetricScreenTime => 'Tempo de tela';

  @override
  String get brainMetricMeditation => 'Meditação';

  @override
  String get brainMetricReading => 'Leitura';

  @override
  String get brainMetricGratitude => 'Gratidão';

  @override
  String get brainMetricEnergy => 'Energia';

  @override
  String get brainMetricCyclePhase => 'Fase do ciclo';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plano';

  @override
  String get educationPillReview => 'Revisão';

  @override
  String get educationAddTaskTemplateChip => 'Adicionar tarefa / modelo';

  @override
  String get educationHubSheetTitle => 'Educação · Adicionar tarefa / modelo';

  @override
  String get educationHubSheetSubtitle =>
      'Tarefa rápida, modelo pronto ou ferramentas avançadas.';

  @override
  String get educationSectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get educationHubNewTaskTitle => 'Nova tarefa';

  @override
  String get educationHubNewTaskSub => 'Adicionar curso, livro ou atividade';

  @override
  String get educationHubNewBookTitle => 'Novo livro';

  @override
  String get educationHubNewBookSub => 'Adicionar à lista de leitura';

  @override
  String get educationSectionStudyTemplates => 'MODELOS DE ESTUDO';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variações do Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Clássico 25/5, 52/17, 90 min · 5 variações';

  @override
  String get educationHubStudyTechniquesTitle => 'Técnicas de estudo';

  @override
  String get educationHubStudyTechniquesSub =>
      'Repetição espaçada, Recordação ativa, Feynman';

  @override
  String get educationSectionAdvancedTools => 'FERRAMENTAS AVANÇADAS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planejamento semanal';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Metas semanais de estudo por curso';

  @override
  String get educationHubWeeklyReviewTitle => 'Revisão semanal';

  @override
  String get educationHubWeeklyReviewSub =>
      'Compare o tempo de estudo registrado com seu plano semanal';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modelos de rotina';

  @override
  String get educationHubRoutineTemplatesSub => 'Blocos de estudo pela manhã';

  @override
  String get educationHubHistoryTitle => 'Histórico';

  @override
  String get educationHubHistorySub => 'Histórico de estudo registrado';

  @override
  String get educationHeroThisWeek => 'NESTA SEMANA';

  @override
  String get educationHeroStudyLabel => 'de estudo';

  @override
  String get educationPomodoroAppBar => 'Educação · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Sessão $session · faltam $minutes minutos.';
  }

  @override
  String get educationPomodoroFocusMode => 'modo foco';

  @override
  String get educationPomodoroShortBreak => 'pausa curta';

  @override
  String get educationPomodoroLongBreak => 'pausa longa';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Retomar';

  @override
  String get educationPomodoroBreak => 'Pausa';

  @override
  String get educationPomodoroReset => 'Redefinir';

  @override
  String get educationPomodoroTodaySessions => 'Registros de estudo de hoje';

  @override
  String get educationPomodoroTodayTotalFocus => 'Tempo de estudo hoje';

  @override
  String get educationHistoryAppBar => 'Educação · Histórico';

  @override
  String get educationHistoryStudyHistory => 'HISTÓRICO DE ESTUDO';

  @override
  String get educationHistorySubtitle => 'Constância e semanas recentes.';

  @override
  String get educationHistoryEmpty =>
      'Ainda não há tempo de estudo registrado. As sessões de Pomodoro concluídas (e os registros de estudo que você inserir) formarão seu histórico aqui.';

  @override
  String get educationHistoryRecentWeeks => 'SEMANAS RECENTES';

  @override
  String get educationHistoryThisWeek => 'Esta semana';

  @override
  String get educationHistoryLastWeek => 'Semana passada';

  @override
  String get educationHistoryTwoWeeksAgo => 'Há 2 semanas';

  @override
  String get educationHistoryThreeWeeksAgo => 'Há 3 semanas';

  @override
  String get educationHistoryConsistencyHeatmap =>
      'Mapa de calor de constância';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 dias';

  @override
  String get educationRoutineEditorAppBar => 'Educação · Editar agenda';

  @override
  String get educationRoutineEditorNoBlocks => 'Nenhum bloco para este dia';

  @override
  String get educationRoutineEditorAddBlock => 'Adicionar bloco';

  @override
  String get educationRoutineEditorNewBlock => 'NOVO BLOCO';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Adicione um bloco de estudo';

  @override
  String get educationRoutineEditorTitleHint => 'Título (ex.: Estudo matinal)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Início: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fim: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Matéria (opcional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tarefa';

  @override
  String get educationTaskDetailNotFound => 'Tarefa não encontrada.';

  @override
  String get educationTaskDetailNoEstimate => 'Sem estimativa';

  @override
  String get educationTaskDetailCompleted => 'Concluído';

  @override
  String get educationTaskDetailInProgress => 'Em andamento';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '$minutes min de estudo hoje';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESSO';

  @override
  String get educationTaskDetailAddSession => 'ADICIONAR SESSÃO DE ESTUDO';

  @override
  String get educationTaskDetailMinutesHint => 'Minutos';

  @override
  String get educationTaskDetailAddSessionButton => 'Adicionar sessão';

  @override
  String get educationTaskDetailMarkCompleted => 'Marcar como concluída';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarefa concluída';

  @override
  String get educationTaskDetailTodayActivity => 'ATIVIDADE DE HOJE';

  @override
  String get saglikStringsSleepDetail => 'Sleep details';

  @override
  String get saglikStringsWeek => 'Week';

  @override
  String get saglikStringsMonth => 'Month';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    return 'Last $days nights · average';
  }

  @override
  String get saglikStringsSleepBest => 'Best';

  @override
  String get saglikStringsSleepShortest => 'Shortest';

  @override
  String saglikStringsSleepChartTitle(int days) {
    return 'Last $days nights';
  }

  @override
  String get saglikStringsSleepTarget7 => 'target 7 h';

  @override
  String get saglikStringsLastNight => 'Last night';

  @override
  String get saglikStringsSleepTotal => 'Time asleep';

  @override
  String get saglikStringsSleepInBed => 'In bed';

  @override
  String get saglikStringsSleepAwake => 'Awake';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Last record · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efficiency';

  @override
  String get saglikStringsSleepEmpty =>
      'No sleep records yet. You can tell the chat.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Your average sleep this period is $pct% below your target.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    return 'The average of $nights recorded nights is at or above your target.';
  }

  @override
  String get saglikStringsHourUnit => 'h';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'No data yet.';

  @override
  String get saglikStringsStressFactors => 'Factors';

  @override
  String get saglikStringsStressNoInputsNote =>
      'The score uses data from your device and records only; missing factors count with a default value.';

  @override
  String get saglikStringsMedsTaken => 'Taken';

  @override
  String get saglikStringsMedsPending => 'Pending';

  @override
  String get saglikStringsMedsEmpty =>
      'No medication or supplement plan for today.';

  @override
  String get saglikStringsMealsEmpty => 'No meal plan for today.';

  @override
  String get saglikStringsWaterToday => 'Water · today';

  @override
  String get saglikStringsWaterEmpty => 'No water records for today yet.';

  @override
  String get saglikStringsWaterLogs => 'Today\'s records';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Goal $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Today is a rest day.';

  @override
  String get saglikStringsProgramToday => 'Today\'s program';

  @override
  String get saglikStringsCardioEmpty => 'No cardio plan for today.';

  @override
  String get saglikStringsStretchEmpty => 'No stretch plan for today.';

  @override
  String get saglikStringsDone => 'Done';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min de estudo';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% salvo';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educação · Medição';

  @override
  String get educationTrackerDetailNotFound => 'Medição não encontrada.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESSO ATUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Nesta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos abaixo da meta';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Dentro do plano';

  @override
  String get educationTrackerDetailGoals => 'METAS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Meta semanal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Meta mensal';

  @override
  String get educationTrackerDetailDeadline => 'Prazo';

  @override
  String get educationTrackerDetailHealthScore =>
      'PONTUAÇÃO DE SAÚDE DA MEDIÇÃO';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Pontuação: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Tudo parece ótimo!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Pontuação: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros consistentes...';

  @override
  String get educationTrackerDetailForecast => 'PREVISÃO DE LONGO PRAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'No ritmo atual (média de 140 min/semana), você atingirá ~78% da meta anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugestão de meta adaptativa';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Você está superando sua meta semanal ($percent%)! Que tal aumentá-la em 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Aplicar';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Adicionar ao plano de amanhã (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Adicionar ao pacote semanal';

  @override
  String get educationWeeklyReviewAppBar => 'Educação · Revisão semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando relatório...';

  @override
  String get educationWeeklyReviewThisWeek => 'NESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Seu desempenho semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'DESEMPENHO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours de estudo';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Você concluiu $score% das metas desta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR MATÉRIA';

  @override
  String get educationWeeklyReviewAiCoachTag => 'COACH DE IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar metas automaticamente';

  @override
  String get educationAnalyticsAppBar => 'Educação · Análises';

  @override
  String get educationAnalyticsSubtitle => 'Mapa dos seus 30 dias.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Total de horas';

  @override
  String get educationAnalyticsKpiActiveDays => 'Dias ativos';

  @override
  String get educationAnalyticsKpiStreak => 'Sequência';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Foco %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DIAS · HORAS DIÁRIAS';

  @override
  String get educationAnalyticsLegendLow => 'baixo';

  @override
  String get educationAnalyticsLegendHigh => 'alto';

  @override
  String get educationAnalyticsLegendToday => 'hoje';

  @override
  String get educationAnalyticsFocusByHour => 'INTENSIDADE DE FOCO POR HORÁRIO';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUIÇÃO POR MATÉRIA';

  @override
  String get educationAnalyticsFootnote =>
      'Foco % considera interrupções durante o Pomodoro e uso do celular. A intensidade por horário usa uma janela móvel de 90 dias.';

  @override
  String get educationWeeklyPlanAppBar => 'Educação · Plano semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'META SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Defina sua meta.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total de horas semanais';

  @override
  String get educationWeeklyPlanAllocate => 'DISTRIBUIR TEMPO';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribua suas horas de meta entre os cursos ativos.';

  @override
  String get educationWeeklyPlanNoCourses => 'Nenhum curso para planejar.';

  @override
  String get educationWeeklyPlanSave => 'Salvar plano semanal';

  @override
  String get educationWeeklyPlanSaved => 'Plano salvo!';

  @override
  String get financePillToday => 'Hoje';

  @override
  String get financePillPortfolio => 'Carteira';

  @override
  String get financePillBudget => 'Orçamento';

  @override
  String get financePillGoals => 'Metas';

  @override
  String get financePillSubscriptions => 'Assinaturas';

  @override
  String get financePillNews => 'Notícias';

  @override
  String get financeTopBarHome => 'Áreas · Finanças';

  @override
  String get financeTopBarPortfolio => 'Finanças · Carteira';

  @override
  String get financeTopBarBudget => 'Finanças · Orçamento';

  @override
  String get financeTopBarGoals => 'Finanças · Metas';

  @override
  String get financeTopBarNews => 'Finanças · Notícias';

  @override
  String get financeTopBarNewEntry => 'Finanças · Nova transação';

  @override
  String get financeRoleTagFinance => 'FINANÇAS';

  @override
  String get financeRoleTagPlanner => 'PLANEJADOR';

  @override
  String get financeRoleTagGuide => 'GUIA';

  @override
  String get financeRoleTagCommentator => 'ANALISTA';

  @override
  String get financeAddTransactionTemplateChip =>
      'Adicionar transação / modelo';

  @override
  String get financeHubSheetTitle => 'Finanças · Adicionar transação / modelo';

  @override
  String get financeHubSheetSubtitle =>
      'Transação rápida, modelo financeiro pronto ou gerenciamento.';

  @override
  String get financeSectionQuickTransaction => 'TRANSAÇÃO RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Registro rápido de transação';

  @override
  String get financeHubQuickEntrySub =>
      'Receita, despesa, transferência · em um formulário';

  @override
  String get financeSectionFinanceTemplates => 'MODELOS FINANCEIROS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de orçamento';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Base zero, Envelopes · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle =>
      'Estratégias de investimento';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planos para quitar dívidas';

  @override
  String get financeHubDebtPlansSub => 'Bola de neve, Avalanche, Consolidação';

  @override
  String get financeSectionManagement => 'GERENCIAMENTO';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gerenciamento da carteira';

  @override
  String get financeHubPortfolioMgmtSub => 'Alocação de ativos';

  @override
  String get financeHubBudgetSub => 'Limites por categoria';

  @override
  String get financeHubGoalsSub => 'Reserva de emergência, casa, férias';

  @override
  String get financeHubSubscriptionsSub => 'Ver ativas + não utilizadas';

  @override
  String get financeHubNewsSub => 'Mercado + carteira';

  @override
  String get financeHubRulesTitle => 'Regras automáticas de categoria';

  @override
  String get financeHubRulesSub => 'Estabelecimento → categoria';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMÔNIO LÍQUIDO';

  @override
  String get financeEntryAddIncomeTitle => 'Adicionar receita';

  @override
  String get financeEntryAddExpenseTitle => 'Adicionar despesa';

  @override
  String get financeEntryAddSavingsTitle => 'Adicionar economia';

  @override
  String get financeEntryDefaultTitle => 'Finanças';

  @override
  String get financeEntryNounIncome => 'Receita';

  @override
  String get financeEntryNounExpense => 'Despesa';

  @override
  String get financeEntryNounSavings => 'Economia';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoje';

  @override
  String get financeEntryAmountLabel => 'VALOR';

  @override
  String get financeEntryCategoryLabel => 'CATEGORIA';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVESTIMENTO DE DESTINO';

  @override
  String get financeEntryNoteHint => 'Nota (opcional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Salvar $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'REGISTROS DE $noun DE HOJE';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Insira um valor válido';

  @override
  String get financeQuickSaveButton => 'Salvar transação';

  @override
  String get financeQuickSegmentExpense => 'Despesa';

  @override
  String get financeQuickSegmentIncome => 'Receita';

  @override
  String get financeQuickSegmentTransfer => 'Transferência';

  @override
  String get financeQuickFieldDescription => 'Descrição';

  @override
  String get financeQuickFieldDate => 'Data';

  @override
  String get financeQuickFieldAccount => 'Conta';

  @override
  String get financeQuickFieldTag => 'Etiqueta';

  @override
  String get financeQuickAddTagPlaceholder => '+ adicionar etiqueta';

  @override
  String get financeQuickCategoryLabel => 'CATEGORIA';

  @override
  String get financeCategoryGroceries => 'Supermercado';

  @override
  String get financeCategoryFood => 'Alimentação';

  @override
  String get financeCategoryTransport => 'Transporte';

  @override
  String get financeCategoryBills => 'Contas';

  @override
  String get financeCategoryHealth => 'Saúde';

  @override
  String get financeCategoryEntertainment => 'Lazer';

  @override
  String get financeCategoryEducation => 'Educação';

  @override
  String get financeCategoryOther => 'Outro';

  @override
  String get financeQuickAiCategorized =>
      'Classifiquei na categoria \"Supermercado\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Local + valor + horário → correspondência com o padrão do supermercado Migros. Se estiver errado, altere abaixo.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORIAS';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'DESPESAS FIXAS (automáticas)';

  @override
  String get financeRulesBackLabel => 'Finanças';

  @override
  String get financeRulesNewRuleLink => '+ Nova regra';

  @override
  String get financeRulesHeroTitle => 'Regras automáticas\nde categoria.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGRAS AUTOMÁTICAS DE CATEGORIA · $count ATIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Quando uma transação chega, estas regras são verificadas na ordem; a primeira categoria correspondente é atribuída.\"';

  @override
  String get financeRulesStatActive => 'regras ativas';

  @override
  String get financeRulesStatTotal => 'total de regras';

  @override
  String get financeRulesStatAccuracy => 'taxa de acerto';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regra \"$name\" excluída';
  }

  @override
  String get financeRulesFooterNote =>
      'As regras são executadas na ordem — a primeira correspondência prevalece. Novas transações são categorizadas automaticamente; você sempre pode alterar a categoria manualmente.';

  @override
  String get financeRulesDismissDelete => 'Excluir';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridade $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Ainda não há regras. Adicione uma para categorizar futuras transações automaticamente.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Criar primeira regra';

  @override
  String get financeRulesEditorTitle => 'Nova regra.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Defina uma condição e escolha a categoria de destino. Vou testá-la na primeira transação.\"';

  @override
  String get financeRulesEditorIfLabel => 'SE';

  @override
  String get financeRulesFieldDescription => 'descrição';

  @override
  String get financeRulesFieldAmount => 'valor';

  @override
  String get financeRulesFieldAccount => 'conta';

  @override
  String get financeRulesContainsLabel => 'CONTÉM';

  @override
  String get financeRulesValueHint => 'starbucks, cafeteria';

  @override
  String get financeRulesAssignCategoryLabel => 'ATRIBUIR CATEGORIA';

  @override
  String get financeRulesCategoryHint => 'cafeterias';

  @override
  String get financeRulesApplyNote =>
      '\"A partir de agora, as transações que corresponderem a esta regra serão categorizadas automaticamente quando você adicioná-las. As transações existentes mantêm a categoria que já têm.\"';

  @override
  String get financeRulesCancelButton => 'Cancelar';

  @override
  String get financeRulesSaveButton => 'Salvar regra';

  @override
  String get financeGoalsSectionActive => 'METAS ATIVAS';

  @override
  String get financeGoalsSectionCompleted => 'CONCLUÍDAS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESSO TOTAL DAS METAS';

  @override
  String get financeNewsSectionMarketSummary => 'RESUMO DO MERCADO';

  @override
  String get financeNewsHeroTitle => 'Manchetes de hoje.';

  @override
  String get financeNewsEmptyState => 'Nenhuma notícia.';

  @override
  String get financeNewsSentimentPositive => 'Em alta';

  @override
  String get financeNewsSentimentNegative => 'Em baixa';

  @override
  String get financeNewsSentimentNeutral => 'Neutro';

  @override
  String get financePortfolioSectionAllocation => 'ALOCAÇÃO';

  @override
  String get financePortfolioSectionHoldings => 'ATIVOS EM CARTEIRA';

  @override
  String get financePortfolioSectionMonthlySummary => 'RESUMO MENSAL';

  @override
  String get financePortfolioNetWorthLabel => 'PATRIMÔNIO LÍQUIDO';

  @override
  String get financePortfolioLast30Days => 'últimos 30 dias';

  @override
  String get financeSubsBackLabel => 'Finanças';

  @override
  String get financeSubsAddButton => '+ Adicionar assinatura';

  @override
  String get financeSubsCancelBothLink => 'Cancelar ambas →';

  @override
  String get financeSubsFooterNote =>
      'Os dados de uso são calculados a partir dos extratos bancários salvos e da frequência com que você abre o app.';

  @override
  String get financeSubsUnusedBadge => 'Não utilizado';

  @override
  String get healthTopBarLabel => 'Áreas · Saúde';

  @override
  String get healthPillToday => 'Hoje';

  @override
  String get healthPillTraining => 'Treinamento';

  @override
  String get healthPillNutrition => 'Nutrição';

  @override
  String get healthPillSleep => 'Sono';

  @override
  String get healthPillStress => 'Estresse';

  @override
  String get healthPillMedication => 'Medicação';

  @override
  String get healthPillMeasurement => 'Medição';

  @override
  String get healthPillBloodwork => 'Exames de sangue';

  @override
  String get healthAddRoutineLog => 'Adicionar rotina / registro';

  @override
  String get healthStressNowLevel => 'NÍVEL ATUAL DE ESTRESSE';

  @override
  String get healthStressCalm => 'Calmo';

  @override
  String get healthStressVeryHigh => 'Muito alto';

  @override
  String get healthStressSaveNow => 'Registrar agora';

  @override
  String get healthLast24Hours => 'ÚLTIMAS 24 HORAS';

  @override
  String get healthStressLevelLabel => 'Nível de estresse';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Estresse $level/10 salvo';
  }

  @override
  String get healthNewMeasurement => 'NOVA MEDIÇÃO';

  @override
  String get healthMeasurementType => 'Tipo de medição';

  @override
  String get healthMeasureWeight => 'Peso (kg)';

  @override
  String get healthMeasureBodyFat => 'Gordura corporal (%)';

  @override
  String get healthMeasureWaist => 'Cintura (cm)';

  @override
  String get healthMeasureHip => 'Quadril (cm)';

  @override
  String get healthMeasureChest => 'Peito (cm)';

  @override
  String get healthMeasureArm => 'Braço (cm)';

  @override
  String get healthValueLabel => 'Valor';

  @override
  String get healthValueHintExample => 'Ex.: 75,5';

  @override
  String get healthSaveButton => 'Salvar';

  @override
  String get healthRecentMeasurements => 'MEDIÇÕES RECENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value salvo';
  }

  @override
  String get healthHubSheetTitle => 'Saúde · Adicionar rotina / registro';

  @override
  String get healthHubSheetSubtitle =>
      'Escolha um registro rápido, um modelo pronto ou a central de gerenciamento.';

  @override
  String get healthQuickLog => 'REGISTRO RÁPIDO';

  @override
  String get healthAddActivity => 'Adicionar atividade';

  @override
  String get healthAddActivitySub =>
      'Treino, refeição, medição — em um formulário';

  @override
  String get healthReadyTemplates => 'MODELOS PRONTOS';

  @override
  String get healthWorkoutPrograms => 'Programas de treino';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planos alimentares';

  @override
  String get healthNutritionPlansSub =>
      'Mediterrânea, Keto, JI, Definição/Ganho · 9 planos';

  @override
  String get healthHubMedsTitle => 'Medicamentos';

  @override
  String get healthHubMedsSub => 'Acompanhe o que você toma e quando';

  @override
  String get healthHubStretchTitle => 'Programa de alongamento';

  @override
  String get healthHubStretchSub => 'Rotina de mobilidade, passo a passo';

  @override
  String get healthSupplementStacks => 'Combinações de suplementos';

  @override
  String get healthSupplementStacksSub =>
      'Manhã, noite, pré-treino · 8 combinações';

  @override
  String get healthManagement => 'GERENCIAMENTO';

  @override
  String get healthTrainingManagementMenu => 'Gerenciamento de treino';

  @override
  String get healthTrainingManagementMenuSub => 'Plano, série, progresso';

  @override
  String get healthNutritionManagementMenu => 'Gerenciamento nutricional';

  @override
  String get healthNutritionManagementMenuSub =>
      'Meta de macros, modelo de refeição';

  @override
  String get healthMedsSupplementMenu => 'Medicamentos e suplementos';

  @override
  String get healthMedsSupplementMenuSub => 'Regime ativo';

  @override
  String get healthRoutinesMenu => 'Rotinas';

  @override
  String get healthRoutinesMenuSub => 'Protocolo da manhã/noite';

  @override
  String get healthTimelineMenu => 'Linha do tempo da saúde';

  @override
  String get healthTimelineMenuSub => 'Eventos, marcos';

  @override
  String get healthRecoveryMenu => 'Análise de recuperação';

  @override
  String get healthRecoveryMenuSub => 'VFC, sono, carga de estresse';

  @override
  String get healthStressAnalyticsMenu => 'Análises de estresse';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frequência';

  @override
  String get healthIntegrationsMenu => 'Integrações de saúde';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlações, desempenho e análises de deficiências';

  @override
  String get healthBiologyMenu => 'Biologia e sinais vitais';

  @override
  String get healthBiologyMenuSub =>
      'Tendências dos sinais vitais e painéis de sangue e nutrientes';

  @override
  String get healthBodyMenu => 'Medidas corporais';

  @override
  String get healthBodyMenuSub => 'Cintura, quadril, peito e braço';

  @override
  String get healthBloodworkMenu => 'Exames de sangue';

  @override
  String get healthBloodworkMenuSub =>
      'Marcadores, intervalos de referência e tendências';

  @override
  String get healthWellnessScoreMenu => 'Pontuação de bem-estar';

  @override
  String get healthWellnessScoreMenuSub =>
      'Prontidão diária e detalhamento por área';

  @override
  String get healthReadinessLabel => 'PRONTIDÃO';

  @override
  String get healthStringsHealthTitle => 'Health';

  @override
  String get healthStringsHealthReadiness => 'Readiness · today';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Confidence $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'No score yet. It is calculated as data builds up.';

  @override
  String get healthStringsAreaTraining => 'Training';

  @override
  String get healthStringsAreaTrainingSub => 'Sessions and body composition';

  @override
  String get healthStringsAreaNutrition => 'Nutrition';

  @override
  String get healthStringsAreaNutritionSub => 'Meals and macros';

  @override
  String get healthStringsAreaHydration => 'Hydration';

  @override
  String get healthStringsAreaHydrationSub => 'Today\'s water and target';

  @override
  String get healthStringsAreaSleep => 'Sleep';

  @override
  String get healthStringsAreaSleepSub => 'Duration and regularity';

  @override
  String get healthStringsAreaMeds => 'Medications';

  @override
  String get healthStringsAreaMedsSub => 'Today\'s schedule';

  @override
  String get healthStringsAreaBiology => 'Biology and vitals';

  @override
  String get healthStringsAreaBiologySub =>
      'Heart rate, blood pressure, oxygen';

  @override
  String get healthStringsAreaBloodwork => 'Bloodwork';

  @override
  String get healthStringsAreaBloodworkSub => 'Markers and panels';

  @override
  String get healthStringsAreaBody => 'Body measurements';

  @override
  String get healthStringsAreaBodySub => 'Weight, fat, circumferences';

  @override
  String get healthStringsAreaStress => 'Stress and mind';

  @override
  String get healthStringsAreaStressSub => 'Stress level and breathing';

  @override
  String get healthStringsAreaChronic => 'Chronic care';

  @override
  String get healthStringsAreaChronicSub =>
      'Meds, measurements and labs in one place';

  @override
  String get healthStringsAreaTimeline => 'Timeline';

  @override
  String get healthStringsAreaTimelineSub => 'Flow of health events';

  @override
  String get healthStringsAreaHealthAnalytics => 'Health analytics';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Trends and detailed analysis';

  @override
  String healthStringsSessionsValue(int n) {
    return '$n sessions';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n active';
  }

  @override
  String get healthStringsLoading => 'Loading';

  @override
  String get healthStringsLoadError => 'Could not load data.';

  @override
  String get healthStringsSeeAll => 'All measurements';

  @override
  String get healthStringsBloodworkLink => 'Bloodwork';

  @override
  String get healthMetricMovement => 'Movimento';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIA E SINAIS VITAIS';

  @override
  String get healthVitalTrendsTitle => 'Tendências dos sinais vitais e painel.';

  @override
  String get healthVitalTrendsHeader => 'TENDÊNCIAS DOS SINAIS VITAIS';

  @override
  String get healthBloodPanelHeader => 'PAINEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Painel sanguíneo mais recente';

  @override
  String get healthNutrientPanelHeader => 'PAINEL DE NUTRIENTES';

  @override
  String get healthRecordsHeader => 'REGISTROS DE SAÚDE';

  @override
  String get healthAllergies => 'Alergias';

  @override
  String get healthNotRecorded => 'Não registrado';

  @override
  String get healthVitalHeartRate => 'Frequência cardíaca';

  @override
  String get healthVitalBloodOxygen => 'Oxigenação do sangue';

  @override
  String get healthVitalBodyTemp => 'Temperatura corporal';

  @override
  String get healthVitalBloodGlucose => 'Glicemia';

  @override
  String get healthBodyTopBarLabel => 'Saúde · Corpo';

  @override
  String get healthBodyTrackingTitle => 'Acompanhamento corporal.';

  @override
  String get healthWeightTrend90d => 'TENDÊNCIA DE PESO · 90 DIAS';

  @override
  String get healthLast5Measurements => 'ÚLTIMAS 5 MEDIÇÕES';

  @override
  String get healthNewMeasurementButton => '+ Nova medição';

  @override
  String get healthFromSmartScale => 'Obter da balança inteligente';

  @override
  String get healthNutritionTopBarLabel => 'Saúde · Nutrição';

  @override
  String get healthDailyNutritionHeader => 'NUTRIÇÃO DIÁRIA';

  @override
  String get healthTodaysBalanceTitle => 'Balanço de hoje.';

  @override
  String get healthMealTimelineHeader => 'LINHA DO TEMPO DAS REFEIÇÕES';

  @override
  String get healthLowProteinWarning =>
      'Baixa ingestão de proteína — você pode considerar um shake de proteína.';

  @override
  String get healthMacroCalories => 'Calorias';

  @override
  String get healthMacroProtein => 'Proteína';

  @override
  String get healthMacroCarbs => 'Carboidratos';

  @override
  String get healthMacroFat => 'Gordura';

  @override
  String get healthTrainingTopBarLabel => 'Saúde · Treinamento';

  @override
  String get healthFitnessBodyHeader => 'CONDICIONAMENTO E CORPO';

  @override
  String get healthTrainingFormTitle => 'Treinamento e condicionamento.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSO SEMANAL';

  @override
  String get healthSparklineSoon => 'Minigráfico (em breve)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMA DE TREINO';

  @override
  String get healthNoPlan => 'Sem plano';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes minutos ativos';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSIÇÃO CORPORAL';

  @override
  String get healthNoDataYet => 'Ainda não há dados.';

  @override
  String get healthStatWeight => 'Peso';

  @override
  String get healthStatFat => 'Gordura';

  @override
  String get healthStatMuscle => 'Músculo';

  @override
  String get healthWellnessTopBarLabel => 'Saúde · Pontuação de bem-estar';

  @override
  String get healthWellnessScoreTitle => 'Pontuação de bem-estar';

  @override
  String get healthDailyReadinessSubtitle => 'Prontidão diária';

  @override
  String get healthTotalWellness => 'Bem-estar total';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Baixa confiança ($percent%). Faltam alguns dados (sono, VFC ou atividade).';
  }

  @override
  String get healthDomainDistribution => 'DETALHAMENTO POR ÁREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Últimos 7 dias · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIANÇA $percent%';
  }

  @override
  String get healthScoreLoadError =>
      'Não é possível calcular a pontuação agora.';

  @override
  String get healthDimFitness => 'Condicionamento';

  @override
  String get healthDimStrength => 'Força';

  @override
  String get healthDimSleep => 'Sono';

  @override
  String get healthDimNutrition => 'Nutrição';

  @override
  String get healthDimStress => 'Estresse';

  @override
  String get healthDimCardio => 'Cardiometabólico';

  @override
  String get healthHowTitle => 'COMO ESTA PONTUAÇÃO É CALCULADA';

  @override
  String get healthHowShrinkage =>
      'Cada área recebe um nível de confiança conforme a quantidade de dados que você registrou. Áreas com baixa confiança são aproximadas do valor neutro 70 e têm menos peso — poucos dados não podem produzir uma pontuação forte artificialmente.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Peso $weight% · confiança $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: não incluída — ainda não há dados suficientes';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Ajuste de sobrecarga do organismo: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Ajuste de equilíbrio de recuperação: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active de $total áreas têm dados suficientes · confiança média $percent%';
  }

  @override
  String get healthFactors => 'Fatores';

  @override
  String get healthSuggestion => 'Sugestão';

  @override
  String get healthMedicalDisclaimer =>
      'Apenas para fins informativos; não é orientação médica.';

  @override
  String get healthMedTopBarLabel => 'Saúde · Medicação';

  @override
  String get healthMedSupplementHeader => 'MEDICAMENTOS E SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'Programação de hoje.';

  @override
  String get healthTodaysScheduleHeader => 'PROGRAMAÇÃO DE HOJE';

  @override
  String get healthNoMedsToday => 'Nenhum medicamento programado para hoje.';

  @override
  String get healthInteractionWarning => 'Aviso de interação';

  @override
  String get healthInteractionWarningBody =>
      'Magnésio e antibióticos podem interagir se tomados em um intervalo de 2 horas.';

  @override
  String get healthSupplementStackHeader => 'COMBINAÇÃO DE SUPLEMENTOS';

  @override
  String get healthVitalsTopBarLabel => 'Saúde · Sinais vitais';

  @override
  String get healthVitalSignalsTitle => 'Sinais vitais.';

  @override
  String get healthBloodworkTopBarLabel =>
      'Saúde · Biologia · Exames de sangue';

  @override
  String get healthAllMarkersTitle => 'Todos os marcadores.';

  @override
  String get healthAddPanelButton => '+ Adicionar painel';

  @override
  String get healthDownloadPdf => 'Baixar como PDF';

  @override
  String get healthShareWithDoctor => 'Compartilhar com o médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arraste e solte PDFs de exames ou tire uma foto — a IA extrai os marcadores automaticamente. Os intervalos de referência são normalizados por laboratório.';

  @override
  String get healthMarkerLabel => 'Marcador';

  @override
  String get healthNoteOptionalHint => 'Nota (opcional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker salvo';
  }

  @override
  String get healthMarkerSearchHint => 'Buscar marcador…';

  @override
  String get healthMarkerNotFound => 'Marcador não encontrado';

  @override
  String get healthEnterNewValue => 'Inserir novo valor';

  @override
  String get healthReferenceRange => 'Intervalo de referência';

  @override
  String get bloodTrendTitle => 'Tendência';

  @override
  String get bloodTrendSingle =>
      'Você precisa de pelo menos dois exames para ver uma tendência — sua curva aparecerá aqui após o próximo exame.';

  @override
  String get bloodTrendLatest => 'Mais recente';

  @override
  String get bloodTrendPrevious => 'Anterior';

  @override
  String get bloodTrendRising => 'Subindo';

  @override
  String get bloodTrendFalling => 'Caindo';

  @override
  String get bloodTrendStable => 'Estável';

  @override
  String get bloodConsultPersistent =>
      'Este valor ficou fora do intervalo de referência nos seus dois últimos exames. Você pode considerar conversar com um profissional de saúde.';

  @override
  String get bloodConsultSevere =>
      'Este valor está bem fora do intervalo de referência. Você pode considerar conversar com um profissional de saúde.';

  @override
  String get bloodConsultDisclaimer =>
      'O LifeOS não faz diagnósticos; este é apenas um resumo dos seus próprios dados. Converse com seu médico sobre decisões.';

  @override
  String get healthTrainingManagementTitle => 'Gerenciamento de treino';

  @override
  String get healthAddProgram => 'Adicionar programa';

  @override
  String get healthMedsManagementTitle => 'Medicamentos e suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratório de nutrição';

  @override
  String get healthRoutinesManagementTitle => 'Rotinas diárias e semanais';

  @override
  String get healthPss10ScreenTitle => 'Questionário PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Linha do tempo da saúde';

  @override
  String get healthConnectScreenTitle => 'Integrações de saúde';

  @override
  String get healthAnalyticsScreenTitle => 'Análises de saúde';

  @override
  String homeTopBarAreas(Object date) {
    return '5 áreas · $date';
  }

  @override
  String get homeDomainHealth => 'Saúde';

  @override
  String get homeDomainFinance => 'Finanças';

  @override
  String get homeDomainEducation => 'Educação';

  @override
  String get homeDomainLife => 'Vida';

  @override
  String get homeDomainVehicle => 'Veículo';

  @override
  String homeVehicleWithName(Object name) {
    return 'Veículo · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'nenhum veículo adicionado';

  @override
  String homeVehicleService(Object date) {
    return 'revisão $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h de sono';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Sequência de $days dias';
  }

  @override
  String get healthStringsTrainingSessions => 'Recent sessions';

  @override
  String get healthStringsTrainingEmpty => 'No training yet.';

  @override
  String get healthStringsBodyComposition => 'Body composition';

  @override
  String get healthStringsBodyEmpty => 'No body data yet.';

  @override
  String get healthStringsNutritionToday => 'Today\'s balance';

  @override
  String get healthStringsNutritionEmpty => 'No meals today.';

  @override
  String get healthStringsMeals => 'Meals';

  @override
  String get healthStringsCalories => 'Calories';

  @override
  String get healthStringsProtein => 'Protein';

  @override
  String get healthStringsCarbs => 'Carbs';

  @override
  String get healthStringsFat => 'Fat';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Target $target kcal';
  }

  @override
  String get healthStringsVitals => 'Vitals';

  @override
  String get healthStringsVitalsEmpty => 'No vitals yet.';

  @override
  String get healthStringsMedsToday => 'Today\'s schedule';

  @override
  String get healthStringsMedsEmpty => 'No medications today.';

  @override
  String get healthStringsTaken => 'Taken';

  @override
  String get healthStringsPending => 'Pending';

  @override
  String get healthStringsSupplementStack => 'Supplement stack';

  @override
  String get healthStringsChronicTitle => 'Chronic care';

  @override
  String get healthStringsChronicIntro =>
      'Your regular medication, measurement and lab tracking in one screen.';

  @override
  String get healthStringsBodyTitle => 'Body measurements';

  @override
  String get healthStringsBodyRecords => 'Records';

  @override
  String get healthStringsBodyNone => 'No measurements yet.';

  @override
  String get healthStringsScoreTitle => 'Health score';

  @override
  String get healthStringsComponents => 'Components';

  @override
  String get healthStringsHowTitle => 'How the score is calculated';

  @override
  String get healthStringsLowConfidence =>
      'Confidence is low; the score rests on partial data.';

  @override
  String get healthStringsPssBody =>
      'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write \"let\'s do PSS-10\" in chat. This is not a diagnosis or medical interpretation.';

  @override
  String get healthStringsPssSafety =>
      'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min hoje';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total tarefas';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alinhamento $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos',
      one: '1 hábito',
      zero: '0 hábitos',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Áreas · Vida';

  @override
  String get lifeTopBarHabits => 'Vida · Hábitos';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vida · Plano trimestral';

  @override
  String get lifeTopBarGoals => 'Vida · Metas';

  @override
  String get lifeTopBarCharacter => 'Vida · Caráter';

  @override
  String get lifeTopBarMeditation => 'Vida · Meditação';

  @override
  String get lifeTopBarBreathing => 'Vida · Respiração';

  @override
  String get lifeTopBarVision => 'Vida · Visão';

  @override
  String get lifeTopBarLifestyle => 'Vida · Estilo de vida';

  @override
  String get lifeTopBarFreedom => 'Vida · Simulador de liberdade';

  @override
  String get lifeTopBarGratitude => 'Vida · Gratidão';

  @override
  String get lifeCenterScreenTitle => 'Central da vida';

  @override
  String get lifePillToday => 'Hoje';

  @override
  String get lifePillGoals => 'Metas';

  @override
  String get lifePillAlignment => 'Alinhamento';

  @override
  String get lifePillCharacter => 'Caráter';

  @override
  String get lifePillVision => 'Visão';

  @override
  String get lifeRoleTagPsychologist => 'PSICÓLOGO';

  @override
  String get lifeAddLife => 'Adicionar à vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINHAMENTO NESTE MÊS';

  @override
  String get lifeTodayAlignmentQuestion =>
      'QUÃO ALINHADO VOCÊ ESTEVE COM SEUS VALORES HOJE?';

  @override
  String get lifeTodayHabits => 'HÁBITOS DE HOJE';

  @override
  String get lifeTodayJournal => 'DIÁRIO DE HOJE';

  @override
  String get lifeHabitsLoading => 'Carregando hábitos…';

  @override
  String get lifeNoHabitsYet => 'Ainda não há hábitos.';

  @override
  String get lifeAddHabit => 'Adicionar hábito';

  @override
  String get lifeGoalsLoading => 'Carregando metas…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Nenhum plano trimestral ativo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Criar plano trimestral';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount metas · média $average · semana $week/12',
      one: '1 meta · média $average · semana $week/12',
      zero: '0 metas · média $average · semana $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Neste trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDÊNCIA MENSAL DE ALINHAMENTO';

  @override
  String get lifeTrendThisWeek => 'Nesta semana';

  @override
  String get lifeTrendAverage => 'Média';

  @override
  String get lifeTrendLastWeek => 'Semana passada';

  @override
  String get lifeTrendTwoWeeksAgo => 'Há 2 semanas';

  @override
  String get lifeTrendThreeWeeksAgo => 'Há 3 semanas';

  @override
  String get lifeTrendMonthly => 'Mensal';

  @override
  String get lifeTrendRising => 'subindo';

  @override
  String get lifeTrendFalling => 'caindo';

  @override
  String get lifeTrendNotEnoughData => 'Ainda não há dados suficientes';

  @override
  String get lifeCharacterEmptyMessage =>
      'Seus traços de caráter aparecerão aqui quando houver dados suficientes de diário e hábitos.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir fazenda do caráter';

  @override
  String get lifeVisionEmptyMessage =>
      'Você ainda não escreveu sua visão de 10 anos. Descreva aqui o futuro que deseja para cada área da vida.';

  @override
  String get lifeOpenVisionNotebook => 'Abrir caderno de visão';

  @override
  String get lifeJournalHint => 'O que está na sua cabeça hoje?';

  @override
  String get lifeSaveArrow => 'Salvar →';

  @override
  String get lifeJournalDefaultTitle => 'Diário';

  @override
  String get lifeJournalSaved => 'Diário salvo';

  @override
  String get lifeHubTitle => 'Vida · Adicionar';

  @override
  String get lifeHubSubtitle =>
      'Metas, modelos e ferramentas — tudo em um menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'METAS E GERENCIAMENTO';

  @override
  String get lifeHubNewGoal => 'Nova meta';

  @override
  String get lifeHubNewGoalSub => 'Criar uma meta SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plano trimestral';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semanas · visão → tarefa';

  @override
  String get lifeHubHabits => 'Hábitos';

  @override
  String get lifeHubHabitsSub => 'Acompanhamento + progresso';

  @override
  String get lifeHubLifeCenter => 'Central da vida';

  @override
  String get lifeHubLifeCenterSub =>
      'Registre o que importou hoje — isso alimenta sua pontuação de alinhamento';

  @override
  String get todayQuickChipLifeCenter => '+ central da vida';

  @override
  String get lifeHubLifestyle => 'Estilo de vida';

  @override
  String get lifeHubLifestyleSub =>
      'Filmes, séries, livros e jogos identificados no seu diário';

  @override
  String get lifeHubTemplates => 'Explorador de modelos';

  @override
  String get lifeHubTemplatesSub => 'Programas prontos para todas as áreas';

  @override
  String get lifeHubSectionTemplates => 'MODELOS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Métodos de hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditação';

  @override
  String get lifeHubBreathingExercises => 'Exercícios de respiração';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratidão e diário';

  @override
  String get lifeHubGoalFrameworks => 'Métodos de metas';

  @override
  String get lifeHubSectionTools => 'FERRAMENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Projetos';

  @override
  String get lifeHubProjectsSub => 'Projetos do trimestre ativo';

  @override
  String get lifeHubCharacterFarm => 'Fazenda do caráter';

  @override
  String get lifeHubCharacterFarmSub => '6 traços · hábitos de longo prazo';

  @override
  String get lifeHubVisionNotebook => 'Caderno de visão';

  @override
  String get lifeHubVisionNotebookSub => 'Sonhos de 1/3/5/10 anos';

  @override
  String get lifeHubFreedomSimulator => 'Simulador de liberdade';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Renda passiva versus cobertura de despesas';

  @override
  String get lifeHubLifeJournal => 'Diário de vida';

  @override
  String get lifeHubLifeJournalSub => 'Sentimento do momento + reflexão diária';

  @override
  String get lifeHubBreathingSub => 'Tela de prática';

  @override
  String get lifeHubGratitudeJournal => 'Diário de gratidão';

  @override
  String get lifeHubGratitudeJournalSub => '3 itens · ritual noturno';

  @override
  String get lifeHubMeditationProgramsSub => '6 programas · 7–30 dias';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Nenhum hábito adicionado ainda';

  @override
  String get lifeHabitsEmptyHint => 'Toque no botão + abaixo para começar';

  @override
  String get lifeHabitsAllDone => 'Ótimo! Todos os hábitos concluídos!';

  @override
  String get lifeHabitsKeepGoing => 'Continue, está quase lá!';

  @override
  String get lifeHabitChained => 'Encadeado';

  @override
  String get lifeNewHabit => 'Novo hábito';

  @override
  String get lifeHabitNameHint => 'Nome do hábito...';

  @override
  String get lifeChooseIcon => 'Escolher ícone';

  @override
  String get lifeFrequency => 'Frequência';

  @override
  String get lifeFreqDaily => 'Todos os dias';

  @override
  String get lifeFreqWeekdays => 'Dias úteis';

  @override
  String get lifeFreqWeekends => 'Fins de semana';

  @override
  String get lifeFreqCustom => 'Personalizado';

  @override
  String get lifeFreqFlexible => 'Flexível';

  @override
  String get lifeWeeklyTargetLabel => 'Dias por semana';

  @override
  String get lifeWeeklyTargetHint =>
      'Pular um dia não desfaz nada — só a semana conta.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target nesta semana';
  }

  @override
  String get lifeAddHabitButton => 'Adicionar hábito';

  @override
  String get lifeQpEmptyTitle => 'Nenhum plano trimestral ativo';

  @override
  String get lifeQpEmptyBody =>
      'Crie um plano de 12 semanas e\ndirecione sua energia ao que importa.';

  @override
  String get lifeQpCreateButton => 'Criar plano trimestral';

  @override
  String get lifeQpNotStarted => 'O plano ainda não começou';

  @override
  String get lifeQpCompleted => 'Plano concluído';

  @override
  String get lifeQpVision => 'Visão';

  @override
  String get lifeQpVisionPlaceholder =>
      'Toque para escrever sua visão trimestral...';

  @override
  String get lifeQpAddFirstGoal =>
      'Toque no botão + para adicionar sua primeira meta (até 4)';

  @override
  String get lifeQpTimelineTitle => 'Linha do tempo de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaração de visão';

  @override
  String get lifeQpVisionHint => 'Qual será o foco deste trimestre?';

  @override
  String get lifeSave => 'Salvar';

  @override
  String get lifeNewGoalTitle => 'Nova meta';

  @override
  String get lifeEditGoalTitle => 'Editar meta';

  @override
  String get lifeGoalName => 'Nome da meta';

  @override
  String get lifeDescriptionOptional => 'Descrição (opcional)';

  @override
  String get lifeModule => 'Módulo';

  @override
  String get lifeTargetValue => 'Valor da meta';

  @override
  String get lifeUnit => 'Unidade';

  @override
  String get lifeCurrentValue => 'Valor atual';

  @override
  String get lifePriorityRange => 'Prioridade (1-4)';

  @override
  String get lifeAdd => 'Adicionar';

  @override
  String get lifeUpdate => 'Atualizar';

  @override
  String get lifeModuleHealth => 'Saúde';

  @override
  String get lifeModuleEducation => 'Educação';

  @override
  String get lifeModuleFinance => 'Finanças';

  @override
  String get lifeModuleLife => 'Vida';

  @override
  String get lifeDeleteGoalTitle => 'Excluir meta';

  @override
  String get lifeCancel => 'Cancelar';

  @override
  String get lifeDelete => 'Excluir';

  @override
  String get lifeDeletePlanTitle => 'Excluir plano';

  @override
  String get lifeDeletePlanConfirm =>
      'Tem certeza de que deseja excluir este plano trimestral?';

  @override
  String get lifeCenterDailyAlignment => 'ALINHAMENTO DIÁRIO';

  @override
  String get lifeCenterScoreEducation => 'Educação';

  @override
  String get lifeCenterScoreHealth => 'Saúde';

  @override
  String get lifeCenterScoreFinance => 'Finanças';

  @override
  String get lifeCenterScoreLifeCenter => 'Central da vida';

  @override
  String get lifeCenterScoreSleep => 'Sono';

  @override
  String get lifeCenterLongTermQuestion =>
      'O QUE VOCÊ FEZ HOJE PELAS SUAS METAS DE LONGO PRAZO?';

  @override
  String get lifeCenterEntryHint =>
      'Ex.: estudei 2 horas para a prova, enviei 3 candidaturas a vagas...';

  @override
  String get lifeCenterCategory => 'CATEGORIA';

  @override
  String get lifeCenterAddEntry => 'Adicionar registro';

  @override
  String get lifeCenterNoEntries =>
      'Ainda não há registros. Reflita sobre seu progresso.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Escreva algo sobre seu progresso';

  @override
  String get lifeGoalCreateTitle => 'Criar meta';

  @override
  String get lifeGoalCreateSubtitle => 'Defina uma meta SMART';

  @override
  String get lifeGoalInfoSection => 'Detalhes da meta';

  @override
  String get lifeGoalFieldTitle => 'Título';

  @override
  String get lifeGoalTitleHint => 'O nome da sua meta';

  @override
  String get lifeGoalFieldDescription => 'Descrição';

  @override
  String get lifeGoalDescriptionHint => 'Descreva sua meta em detalhes';

  @override
  String get lifeGoalCategory => 'Categoria';

  @override
  String get lifeGoalCatHealth => 'Saúde';

  @override
  String get lifeGoalCatFinance => 'Finanças';

  @override
  String get lifeGoalCatEducation => 'Educação';

  @override
  String get lifeGoalCatCareer => 'Carreira';

  @override
  String get lifeGoalCatRelationships => 'Relacionamentos';

  @override
  String get lifeGoalCatPersonalGrowth => 'Crescimento pessoal';

  @override
  String get lifeGoalTermType => 'Tipo de prazo';

  @override
  String get lifeGoalTermShort => 'Curto prazo';

  @override
  String get lifeGoalTermShortRange => '1-3 meses';

  @override
  String get lifeGoalTermMedium => 'Médio prazo';

  @override
  String get lifeGoalTermMediumRange => '3-12 meses';

  @override
  String get lifeGoalTermLong => 'Longo prazo';

  @override
  String get lifeGoalTermLongRange => '1-5 anos';

  @override
  String get lifeGoalMeasurable => 'Meta mensurável';

  @override
  String get lifeGoalTargetValue => 'Valor da meta';

  @override
  String get lifeGoalUnit => 'Unidade';

  @override
  String get lifeGoalUnitHint => 'km, \$, livros...';

  @override
  String get lifeGoalDeadline => 'Prazo';

  @override
  String get lifeGoalPickDate => 'Escolha uma data...';

  @override
  String get lifeGoalMilestones => 'Marcos';

  @override
  String get lifeGoalAddMilestone => 'Adicionar marco';

  @override
  String get lifeGoalPriority => 'Prioridade';

  @override
  String get lifeGoalPriorityLow => 'Baixo';

  @override
  String get lifeGoalPriorityMedium => 'Médio';

  @override
  String get lifeGoalPriorityHigh => 'Alto';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Criar meta';

  @override
  String get lifeGoalActiveGoals => 'Metas ativas';

  @override
  String get lifeMilestoneDialogTitle => 'Marco';

  @override
  String get lifeMilestoneNameHint => 'Nome da submeta';

  @override
  String get lifeMilestoneDateOptional => 'Escolha uma data (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Insira um título para a meta';

  @override
  String get lifeGoalCreated => 'Meta criada';

  @override
  String get lifeLifestyleHubTitle => 'Central de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Assistindo';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteca';

  @override
  String get lifeLifestyleTabPlay => 'Jogos';

  @override
  String get lifeLifestyleAddComingSoon => 'Em breve: adicionar atividade';

  @override
  String get lifeLifestyleEmptyWatch => 'Ainda não há filmes ou séries';

  @override
  String get lifeLifestyleEmptyRead => 'Ainda não há livros';

  @override
  String get lifeLifestyleEmptyPlay => 'Ainda não há jogos ou hobbies';

  @override
  String get lifeMeditationTitle => 'Programas de meditação';

  @override
  String get lifeMeditationSubtitle =>
      'Práticas guiadas do iniciante ao avançado';

  @override
  String get lifeMeditationSessions => 'SESSÕES';

  @override
  String get lifeMeditationStart => 'INICIAR PROGRAMA';

  @override
  String get lifeBreathingTitle => 'Cronômetro de respiração.';

  @override
  String get lifeBreathingPhaseInhale => 'inspire';

  @override
  String get lifeBreathingPhaseHold => 'segure';

  @override
  String get lifeBreathingPhaseExhale => 'expire';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'quadrada';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilíbrio';

  @override
  String get lifeBreathingPatternLong => 'longa';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Retomar';

  @override
  String get lifeCharacterTitle => 'Fazenda do caráter.';

  @override
  String get lifeCharacterAvgLast30d => 'MÉDIA · ÚLTIMOS 30D';

  @override
  String get lifeCharacterFooter =>
      'As pontuações dos traços são calculadas automaticamente pela correlação entre dados de diário, hábitos, finanças e humor. Não podem ser editadas manualmente — mudam com a vida.';

  @override
  String get lifeFreedomTitle => 'Quanto falta para a liberdade?';

  @override
  String get lifeFreedomNetWorth => 'Patrimônio líquido';

  @override
  String get lifeFreedomPassiveIncome => 'Renda passiva';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mês · dividendos + juros';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Quanto você quer gastar por mês';

  @override
  String get lifeFreedomAssumptions => 'PREMISSAS';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Aporte mensal DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Retorno anual esperado';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflação';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retirada segura';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital desejado';

  @override
  String get lifeFreedomDisclaimer =>
      'Esta é uma estimativa, não orientação de investimentos. Você pode ajustar o modelo nas premissas.';

  @override
  String get lifeGratitudeTitle => 'Gratidão de hoje.';

  @override
  String get lifeGratitudePrompt => '\"3 coisas de hoje...\"';

  @override
  String get lifeGratitudeHint1 => 'Primeira coisa...';

  @override
  String get lifeGratitudeHint2 => 'Segunda coisa...';

  @override
  String get lifeGratitudeHint3 => 'Terceira coisa...';

  @override
  String get lifeGratitudeSkip => 'Pular';

  @override
  String get lifeGratitudeSaved => 'Gratidão de hoje salva.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'PADRÃO DOS ÚLTIMOS 7 DIAS';

  @override
  String get lifeVisionYear1 => 'Daqui a 1 ano.';

  @override
  String get lifeVisionYear3 => 'Daqui a 3 anos.';

  @override
  String get lifeVisionYear5 => 'Daqui a 5 anos.';

  @override
  String get lifeVisionYear10 => 'Daqui a 10 anos.';

  @override
  String get lifeVisionEdit => 'Editar';

  @override
  String get lifeVisionChipFamily => '+ família';

  @override
  String get lifeVisionChipPlace => '+ lugar';

  @override
  String get lifeVisionChipWork => '+ trabalho';

  @override
  String get lifeVisionChipHabit => '+ hábito';

  @override
  String get lifeVisionChipRelationship => '+ relacionamento';

  @override
  String get lifeVisionFooter =>
      'Sua visão alimenta suas metas e o painel de alinhamento. Ver alinhamento das metas →';

  @override
  String get lifeProjectDetailHeader => 'DETALHES DO PROJETO';

  @override
  String get lifeProjectStatus => 'STATUS';

  @override
  String get lifeProjectCompleted => 'Concluído';

  @override
  String get lifeProjectInProgress => 'Em andamento';

  @override
  String get lifeProjectMilestones => 'MARCOS';

  @override
  String get lifeProjectRequiredResources => 'RECURSOS NECESSÁRIOS';

  @override
  String get miscVehicleTopBarLabel => 'Áreas · Veículo';

  @override
  String get miscVehicleHubChip => '+ Combustível / Revisão / Modelo';

  @override
  String get miscVehiclePillToday => 'Hoje';

  @override
  String get miscVehiclePillService => 'Revisão';

  @override
  String get miscVehiclePillInsurance => 'Seguro';

  @override
  String get miscVehiclePillFuel => 'Combustível';

  @override
  String get miscVehiclePillCost => 'Custo';

  @override
  String get miscVehiclePillVehicles => 'Veículos';

  @override
  String get miscVehicleHubSheetTitle => 'Veículo · Adicionar';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Adicione abastecimento, revisão, despesa ou um modelo de manutenção.';

  @override
  String get miscVehicleSectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get miscVehicleQuickFuelTitle => 'Abastecimento';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, preço, posto';

  @override
  String get miscVehicleQuickServiceTitle => 'Registro de revisão';

  @override
  String get miscVehicleQuickServiceSub => 'Óleo, filtro, peças';

  @override
  String get miscVehicleQuickExpenseTitle => 'Despesa';

  @override
  String get miscVehicleQuickExpenseSub => 'Estacionamento, pedágio, seguro';

  @override
  String get miscVehicleSectionTemplates => 'MODELOS DE MANUTENÇÃO';

  @override
  String get miscVehicleTplScheduleTitle => 'Agenda de revisões';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · padrão';

  @override
  String get miscVehicleTplByFuelTitle => 'Por tipo de combustível';

  @override
  String get miscVehicleTplByFuelSub =>
      'Específico para gasolina, diesel, híbrido/elétrico';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparação sazonal';

  @override
  String get miscVehicleTplSeasonalSub => 'Inverno (outubro) · Verão (março)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'média dos últimos 30 dias';

  @override
  String get miscVehicleKpiThisMonth => 'NESTE MÊS';

  @override
  String get miscVehicleKpiMonthly => 'MENSAL';

  @override
  String get miscVehicleKpiMonthlySub => 'combustível + revisão';

  @override
  String get miscProgramsTopBarLabel => 'Programas';

  @override
  String get miscProgramsHeroSubtitle =>
      'Uma estrutura de vários dias, com evolução gradual. Uma mudança muito mais profunda que um único hábito.';

  @override
  String get miscSectionActive => 'ATIVO';

  @override
  String get miscProgramUnknown => 'Desconhecido';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTECA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Dia $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days dias';
  }

  @override
  String get miscProgramCtaActive => 'Ativo';

  @override
  String get miscProgramStart => 'Iniciar programa';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Você iniciou o programa \"$name\"';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programa';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Dia $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" retomado';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Dia $day concluído · $count novas rotinas adicionadas';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Dia $day concluído';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" reiniciado';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Você iniciou o programa \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DIAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" pausado — retome quando quiser';
  }

  @override
  String get miscProgramAbandonTitle => 'Sair do programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" será interrompido. Seu progresso fica salvo e você pode reiniciar a qualquer momento.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Sair';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" interrompido';
  }

  @override
  String get miscProgramAbandonFooter => 'Sair do programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Dia $day';
  }

  @override
  String get miscProgramPausedBadge => 'PAUSADO';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" está pausado. Retome quando quiser — você continuará do dia em que parou, sem perder dias.';
  }

  @override
  String get miscProgramResumeButton => 'Retomar';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'HOJE — DIA $day';
  }

  @override
  String get miscProgramTodayDone => 'Concluído hoje ✓';

  @override
  String get miscProgramCompleteToday => 'Concluir hoje';

  @override
  String get miscProgramFinishedBadge => 'CONCLUÍDAS';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days dias concluídos 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crie sua própria rotina no Smart Builder';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · SUA CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparando sua carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Z-Report';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count relatórios';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report diário';

  @override
  String get miscZRaporuSubtitle => 'Resuma seu dia em 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      'Aumente a constância do seu Z-Report diário! Você enviou 4 relatórios nos últimos 7 dias.';

  @override
  String get miscZRaporuRecording => 'Gravando...';

  @override
  String get miscZRaporuTapToSpeak => 'Toque para falar';

  @override
  String get miscZRaporuTextHint => 'Ou digite aqui...';

  @override
  String get miscZRaporuExtractFields => 'Campos para extrair';

  @override
  String get miscZRaporuModuleHealth => 'Saúde';

  @override
  String get miscZRaporuModuleFinance => 'Finanças';

  @override
  String get miscZRaporuModuleEducation => 'Educação';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar meu relatório';

  @override
  String get miscZRaporuExtractedData => 'Dados extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Relatórios anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count dados extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Digite um texto ou grave';

  @override
  String get miscZRaporuProcessing => 'Processando relatório...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMAÇÕES';

  @override
  String get miscPaywallDisclaimerBody =>
      'A assinatura é renovada automaticamente ao final de cada período; você pode cancelar a qualquer momento. O pagamento é cobrado pela App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Direito de arrependimento';

  @override
  String get miscPaywallTermsOfUse => 'Termos de uso';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidade';

  @override
  String get miscPaywallFree => 'Grátis';

  @override
  String get miscPaywallProductUnavailable =>
      'Não foi possível obter o produto selecionado na loja agora. Tente novamente em alguns segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'Sua compra está aguardando aprovação. Você será notificado quando ela for confirmada.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Falha na restauração: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain é um recurso Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Inicie sua assinatura para desbloquear todas as áreas e acessar análises avançadas.';

  @override
  String get miscPaywallUpgrade => 'Fazer upgrade';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexão';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'ESSÊNCIA DESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXÃO · IA';

  @override
  String get miscWeeklySectionRetreat => 'REFLEXÃO SEMANAL';

  @override
  String get miscErrorStateTitle => 'Algo deu errado';

  @override
  String get onboardingConsentDialogTitle => 'Confirmações finais';

  @override
  String get onboardingConsentIntro =>
      'Antes de começar a usar o LifeOS, precisamos das seguintes confirmações:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Li e aceito a política de privacidade';

  @override
  String get onboardingConsentPrivacyLink => 'Ler a política de privacidade';

  @override
  String get onboardingConsentTermsTitle => 'Aceito os termos de uso';

  @override
  String get onboardingConsentTermsLink => 'Ler os termos';

  @override
  String get onboardingConsentAiTitle =>
      'Ativar recursos de IA (suas consultas são processadas por um serviço de IA)';

  @override
  String get onboardingConsentAiHint =>
      'Seus dados anteriores NÃO são usados para treinar a IA. Você pode desativar isso depois em Eu → Privacidade.';

  @override
  String get onboardingConsentSyncTitle => 'Sincronização na nuvem (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Deixe desativada se preferir.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar e começar';

  @override
  String get onboardingRecoTopBar => 'Recomendado para você';

  @override
  String get onboardingRecoTitle => 'Por onde vamos começar?';

  @override
  String get onboardingRecoSubtitle =>
      'Escolha uma área — vou sugerir um conjunto inicial com respaldo científico.';

  @override
  String get onboardingRecoFocusSleep => 'Dormir melhor';

  @override
  String get onboardingRecoFocusFitness => 'Movimento';

  @override
  String get onboardingRecoFocusMind => 'Mente / estresse';

  @override
  String get onboardingRecoFocusLearning => 'Aprendizado / foco';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrição';

  @override
  String get onboardingRecoFocusNewHabit => 'Novo hábito';

  @override
  String get onboardingRecoSeededNote =>
      'Selecionado com base nas suas respostas iniciais — altere se quiser.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPO DIÁRIO';

  @override
  String get onboardingRecoTimeLow => 'Leve · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Médio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Bastante · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quero um programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Adiciona uma jornada de vários dias, passo a passo.';

  @override
  String get onboardingRecoForYouLabel => 'PARA VOCÊ';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Jornada guiada';

  @override
  String get onboardingRecoRoutinesLabel => 'ROTINAS';

  @override
  String get onboardingRecoAddAllButton => 'Adicionar tudo';

  @override
  String get onboardingRecoSkip => 'Pular por enquanto';

  @override
  String get onboardingPersonaHeaderLabel => 'SELEÇÃO DE IDENTIDADE';

  @override
  String get onboardingPersonaTitle => 'Quem é você?';

  @override
  String get onboardingPersonaSubtitle =>
      'Sua escolha molda o LifeOS ao seu redor — painéis, metas padrão e sugestões de IA são definidos de acordo com ela.';

  @override
  String get onboardingPersonaConfirmEmpty => 'SELECIONE UMA IDENTIDADE';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRMAR MINHA IDENTIDADE →';

  @override
  String get onboardingPersonaAthleteTitle => 'Atleta';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Desempenho, recuperação, treinamento';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profissional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produtividade, finanças, equilíbrio';

  @override
  String get onboardingPersonaStudentTitle => 'Estudante';

  @override
  String get onboardingPersonaStudentTagline =>
      'Estudo, cartões de revisão, foco';

  @override
  String get onboardingPersonaParentTitle => 'Mãe ou pai';

  @override
  String get onboardingPersonaParentTagline => 'Família, rotina, planejamento';

  @override
  String get onboardingPersonaRetireeTitle => 'Aposentado';

  @override
  String get onboardingPersonaRetireeTagline =>
      'Saúde, convívio social, hobbies';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Empreendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKRs, métricas, crescimento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizado';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos os painéis ativados, configure do seu jeito';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de saúde';

  @override
  String get onboardingHealthStep1Title => 'Informações básicas';

  @override
  String get onboardingHealthStep1Desc =>
      'Precisamos destes dados para calcular sua TMB e seu gasto energético diário total com precisão.';

  @override
  String get onboardingHealthFillAllError => 'Preencha todos os campos';

  @override
  String get onboardingHealthGenderMale => 'Masculino';

  @override
  String get onboardingHealthGenderFemale => 'Feminino';

  @override
  String get onboardingHealthFieldAge => 'Idade';

  @override
  String get onboardingHealthFieldHeight => 'Altura';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Histórico médico';

  @override
  String get onboardingHealthStep2Desc =>
      'Alguma condição ativa, alergia ou medicamento?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Adicionar item médico (opcional)';

  @override
  String get onboardingHealthStep3Title => 'Objetivo principal';

  @override
  String get onboardingHealthStep3Desc => 'O que você quer alcançar?';

  @override
  String get onboardingHealthGoalCut => 'Perda de gordura';

  @override
  String get onboardingHealthGoalBulk => 'Ganho de massa';

  @override
  String get onboardingHealthGoalMaintain => 'Manutenção';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposição';

  @override
  String get onboardingHealthStep4Title => 'Nível de atividade';

  @override
  String get onboardingHealthStep4Desc =>
      'Qual é seu nível médio de atividade?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentário (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Leve (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderado (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Ativo (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Preferência alimentar';

  @override
  String get onboardingHealthStep5Desc =>
      'Como você prefere distribuir seus macronutrientes?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrado';

  @override
  String get onboardingHealthDietHighProtein => 'Rico em proteína';

  @override
  String get onboardingHealthDietLowCarb => 'Baixo em carboidratos';

  @override
  String get onboardingHealthStep6Title => 'Estrutura do treino';

  @override
  String get onboardingHealthStep6Desc =>
      'Defina sua divisão semanal de treino.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Rascunho da divisão... Toque em Avançar por enquanto.';

  @override
  String get onboardingHealthStep7Title => 'Montador de exercícios';

  @override
  String get onboardingHealthStep7Desc =>
      'Escolha seus exercícios para cada dia.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Monte sua rotina... Toque em Avançar para seguir para o cardio';

  @override
  String get onboardingHealthStep8Title => 'Meta de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Meta semanal em minutos.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutos / semana';

  @override
  String get onboardingHealthStep9Title => 'Meta de água';

  @override
  String get onboardingHealthStep9Desc =>
      'Recomendamos 35 ml por kg de peso corporal.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / dia';

  @override
  String get onboardingHealthStep10Title => 'Meta de sono';

  @override
  String get onboardingHealthStep10Desc => 'Busque dormir 7–9 horas por noite.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar e configurar o sistema';

  @override
  String get onboardingHealthStep11Desc =>
      'Aqui estão seus valores de referência calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Meta';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Meta de calorias';

  @override
  String get onboardingHealthSummaryProtein => 'Proteína';

  @override
  String get onboardingHealthSummaryFat => 'Gordura';

  @override
  String get onboardingHealthSummaryCarbs => 'Carboidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Configurando...';

  @override
  String get onboardingHealthSubmitButton => 'Concluir configuração';

  @override
  String get onboardingWizardBack => 'Voltar';

  @override
  String get onboardingFinanceAppBarTitle => 'Configuração financeira';

  @override
  String get onboardingFinanceSkip => 'Pular';

  @override
  String get onboardingFinanceStep1Title => 'Tipo de renda';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Como você obtém sua principal renda?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salário';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Autônomo';

  @override
  String get onboardingFinanceIncomeMixed => 'Mista';

  @override
  String get onboardingFinancePayFreqLabel => 'FREQUÊNCIA DE RECEBIMENTO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'A cada duas semanas';

  @override
  String get onboardingFinancePayMonthly => 'Mensal';

  @override
  String get onboardingFinanceStep2Title => 'Valores mensais';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Insira seus valores mensais aproximados.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Renda mensal';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Despesas fixas mensais';

  @override
  String get onboardingFinanceDailyNetBudget => 'Orçamento líquido diário';

  @override
  String get onboardingFinanceStep3Title => 'Obrigações';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Você tem dívidas ativas ou obrigações contínuas?';

  @override
  String get onboardingFinanceDebtNo => 'Sem dívidas';

  @override
  String get onboardingFinanceDebtYes => 'Com dívidas';

  @override
  String get onboardingFinanceObligationLabel => 'NÍVEL DE OBRIGAÇÕES';

  @override
  String get onboardingFinanceLevelLow => 'Baixo';

  @override
  String get onboardingFinanceLevelMedium => 'Médio';

  @override
  String get onboardingFinanceLevelHigh => 'Alto';

  @override
  String get onboardingFinanceStep4Title => 'Perfil de risco';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Como você se sente em relação ao risco de investimentos?';

  @override
  String get onboardingFinanceRiskConservative => 'Conservador';

  @override
  String get onboardingFinanceRiskBalanced => 'Equilibrado';

  @override
  String get onboardingFinanceRiskAggressive => 'Agressivo';

  @override
  String get onboardingFinanceHorizonLabel => 'HORIZONTE DE INVESTIMENTO';

  @override
  String get onboardingFinanceHorizonShort => 'Curto (< 2 anos)';

  @override
  String get onboardingFinanceHorizonMedium => 'Médio (2–5 anos)';

  @override
  String get onboardingFinanceHorizonLong => 'Longo (5+ anos)';

  @override
  String get onboardingFinanceStep5Title => 'Carteira';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Adicione seus ativos existentes, se quiser. Você pode pular esta etapa.';

  @override
  String get onboardingFinanceAddAsset => 'Adicionar ativo';

  @override
  String get onboardingFinanceStep6Title => 'Metas de economia';

  @override
  String get onboardingFinanceStep6Subtitle => 'Defina suas metas financeiras.';

  @override
  String get onboardingFinanceSavingsRate => 'Taxa de economia';

  @override
  String get onboardingFinanceEmergencyFund => 'Reserva de emergência';

  @override
  String get onboardingFinanceMonthlySavings => 'Economia mensal';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Meta da reserva de emergência';

  @override
  String get onboardingFinanceStep7Title => 'Revisar e criar';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Seu ambiente financeiro está pronto.';

  @override
  String get onboardingFinanceSubmitButton => 'Finalizar configuração';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de renda';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frequência de recebimento';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Despesas fixas';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Perfil de risco';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizonte';

  @override
  String get onboardingFinanceSummaryAssets => 'Ativos';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Meta de economia';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Adicionar ativo';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nome (opcional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancelar';

  @override
  String get onboardingFinanceDialogAdd => 'Adicionar';

  @override
  String get routinesTopBarTitle => 'Minhas rotinas';

  @override
  String get routinesNewFab => 'Nova rotina';

  @override
  String get routinesModuleAll => 'Todos';

  @override
  String get routinesModuleHealth => 'Saúde';

  @override
  String get routinesModuleLife => 'Vida';

  @override
  String get routinesModuleEducation => 'Educação';

  @override
  String get routinesModuleFinance => 'Finanças';

  @override
  String get routinesActiveHeading => 'Rotinas ativas';

  @override
  String get routinesSearchHint => 'Buscar rotinas…';

  @override
  String get routinesNoFilterMatch => 'Nenhuma rotina corresponde aos filtros';

  @override
  String get routinesEmptyTitle => 'Você ainda não tem rotinas';

  @override
  String get routinesEmptySubtitle =>
      'Escolha uma na biblioteca de modelos ou crie a sua do zero.';

  @override
  String get routinesBrowseTemplates => 'Explorar modelos';

  @override
  String get routinesDeleteDialogTitle => 'Excluir rotina?';

  @override
  String get routinesCancel => 'Cancelar';

  @override
  String get routinesDelete => 'Excluir';

  @override
  String get routinesGentleStreakTooltip =>
      'Sequência flexível: permite pular 1 dia';

  @override
  String get routinesCompleteTodayTooltip => 'Concluir hoje';

  @override
  String get routinesDetailTopBarTitle => 'Rotina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Sequência flexível';

  @override
  String get routinesPillStrictStreak => 'Sequência rigorosa';

  @override
  String get routinesHeatmapSectionLabel => 'ÚLTIMAS 12 SEMANAS';

  @override
  String get routinesConsistencySectionLabel => 'CONSTÂNCIA · MÉDIA DE 7 DIAS';

  @override
  String get routinesEditButton => 'Editar';

  @override
  String get routinesCompleteTodayButton => 'Concluir hoje';

  @override
  String get routinesDeleteRoutineButton => 'Excluir rotina';

  @override
  String get routinesTemplateSourceLabel => 'ORIGEM DO MODELO';

  @override
  String get routinesIdentityLabel => 'IDENTIDADE · MOTIVO';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Sua curva de constância aparecerá aqui após você concluir alguns dias.';

  @override
  String get routinesBuilderEditTopBar => 'Editar';

  @override
  String get routinesBuilderNewTopBar => 'Nova rotina';

  @override
  String get routinesBuilderEditHeading => 'Editar rotina';

  @override
  String get routinesBuilderNewHeading => 'Rotina do zero';

  @override
  String get routinesBuilderEditSubtitle =>
      'Atualize os campos desta rotina. As conclusões anteriores são preservadas.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Adicione sua própria rotina em vez de usar um modelo. Tudo em uma tela.';

  @override
  String get routinesBuilderNameLabel => 'Nome';

  @override
  String get routinesBuilderNameHint => 'Ex.: 10 min de meditação matinal';

  @override
  String get routinesBuilderIdentityLabel => 'Identidade · Motivo (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Quem esta rotina ajuda você a ser? Hábitos baseados em identidade duram mais.';

  @override
  String get routinesBuilderIdentityHint =>
      'Ex.: quero ser uma pessoa saudável e disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => 'Como você acompanha?';

  @override
  String get routinesKindCheckbox => 'Marcação';

  @override
  String get routinesKindQuantity => 'Contagem';

  @override
  String get routinesKindDuration => 'Duração (min)';

  @override
  String get routinesKindTargetByDate => 'Por data';

  @override
  String get routinesKindAvoid => 'Sair';

  @override
  String get routinesHealthSourceSteps => 'Passos';

  @override
  String get routinesHealthSourceSleep => 'Sono';

  @override
  String get routinesHealthSourceWorkout => 'Treino';

  @override
  String get routinesModuleLifeChip => 'Vida';

  @override
  String get routinesWeekdayMon => 'Seg';

  @override
  String get routinesWeekdayTue => 'Ter';

  @override
  String get routinesWeekdayWed => 'Qua';

  @override
  String get routinesWeekdayThu => 'Qui';

  @override
  String get routinesWeekdayFri => 'Sex';

  @override
  String get routinesWeekdaySat => 'Sáb';

  @override
  String get routinesWeekdaySun => 'Dom';

  @override
  String get routinesBuilderNotFoundSnack => 'Rotina não encontrada';

  @override
  String get routinesBuilderNameRequiredSnack => 'A rotina precisa de um nome';

  @override
  String get routinesBuilderPickDaySnack => 'Escolha pelo menos um dia';

  @override
  String get routinesAvoidExplainer =>
      'Rotina de abandono: você evita algo que não quer fazer (álcool, telas, cigarro…). Marque cada dia sem esse comportamento — sua sequência conta esses dias.';

  @override
  String get routinesTargetHint3 => 'Meta (ex.: 3)';

  @override
  String get routinesUnitHintGlass => 'Unidade (ex.: copo)';

  @override
  String get routinesDurationHint20 => 'Duração em minutos (ex.: 20)';

  @override
  String get routinesTargetHint5 => 'Meta (ex.: 5)';

  @override
  String get routinesUnitHintKg => 'Unidade (ex.: kg)';

  @override
  String get routinesPickEndDate => 'Escolher data de término';

  @override
  String get routinesHealthAutoLabel =>
      'Conclusão automática pelos dados de Saúde (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'O Apple Health / Health Connect marca esta rotina automaticamente quando seus passos diários passam de 7.000. A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Esta rotina é concluída automaticamente quando seu sono noturno passa de 6 horas (360 min). A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Esta rotina é concluída automaticamente quando há um treino registrado naquele dia. A permissão é solicitada no dispositivo.';

  @override
  String get routinesAreaLabel => 'Qual área?';

  @override
  String get routinesFrequencyLabel => 'Frequência';

  @override
  String get routinesFreqDailySegment => 'Todos os dias';

  @override
  String get routinesFreqSpecificDaysSegment => 'Dias específicos';

  @override
  String get routinesDescriptionLabel => 'Descrição (opcional)';

  @override
  String get routinesDescriptionHint => 'Ex.: todos os dias logo após acordar';

  @override
  String get routinesReminderLabel => 'Lembrete';

  @override
  String get routinesReminderNone => 'Sem lembrete (adicionar um)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Você costuma registrar por volta de $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Usar';

  @override
  String get routinesCriticalLabel => 'Rotina essencial';

  @override
  String get routinesCriticalSub =>
      'Pular esta rotina dá ao dia uma pontuação de \"parcialmente concluído\"';

  @override
  String get routinesGentleStreakLabel => 'Sequência flexível';

  @override
  String get routinesGentleStreakSub =>
      'Ativado: permite pular 1 dia. Desativado: rigoroso — uma única falha zera a sequência.';

  @override
  String get routinesSaveChangesButton => 'Salvar alterações';

  @override
  String get routinesSaveRoutineButton => 'Salvar rotina';

  @override
  String get routinesInsightsTopBar => 'Análises';

  @override
  String get routinesInsightsEmpty =>
      'Ainda não há rotinas. Suas análises aparecerão aqui quando você adicionar e concluir algumas rotinas.';

  @override
  String get routinesInsightsHeading => 'Análises de rotinas';

  @override
  String get routinesStatActive => 'Rotinas ativas';

  @override
  String get routinesStatTotalCompletions => 'Total de conclusões';

  @override
  String get routinesStatLast30 => 'Últimos 30 dias';

  @override
  String get routinesStatConsistency => 'Constância';

  @override
  String get routinesInsightMostConsistent => 'Mais consistente';

  @override
  String get routinesInsightStrongestWeekday => 'Seu dia mais forte';

  @override
  String get routinesModuleBreakdownLabel => 'DETALHAMENTO POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SAÚDE';

  @override
  String get routinesHealthSyncDescription =>
      'Lê dados de passos, sono e treinos do Apple Health / Health Connect e conclui automaticamente as rotinas correspondentes. A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'Não foi possível ler os dados de saúde — é necessária permissão no dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Nenhum dado de saúde correspondente encontrado para concluir.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizando…';

  @override
  String get routinesHealthSyncButton => 'Sincronizar com dados de saúde';

  @override
  String get routinesValueCheckInEnterValue => 'Insira o valor de hoje';

  @override
  String get routinesValueCheckInValueHint => 'Valor';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (opcional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Insira um número válido';

  @override
  String get routinesValueCheckInCancel => 'Cancelar';

  @override
  String get routinesSaveButton => 'Salvar';

  @override
  String get routinesTodaySectionLabel => 'MINHAS ROTINAS';

  @override
  String get routinesTodaySeeAll => 'Ver tudo';

  @override
  String get routinesTodayEmptyTitle => 'Você ainda não tem rotinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Escolha uma na biblioteca de modelos ou crie sua própria rotina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Sequência flexível';

  @override
  String get routinesTodayCompleteTooltip => 'Concluir';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Fev';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Abr';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Ago';

  @override
  String get routinesMonthSep => 'Set';

  @override
  String get routinesMonthOct => 'Out';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dez';

  @override
  String get settingsTopBarTitle => 'Configurações';

  @override
  String get settingsHeroTitle => 'Eu.';

  @override
  String get settingsSectionProfile => 'PERFIL';

  @override
  String get settingsRowIdentityTitle => 'Sua identidade';

  @override
  String get settingsRowIdentitySub => 'Biometria, metas, janela de sono';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Categorias arquivadas';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Veja e restaure o que você arquivou';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona do mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Escolha o tom do coaching de IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memória da IA';

  @override
  String get settingsRowAiMemorySub => 'Informações que a IA lembra sobre você';

  @override
  String get settingsRowRoutinesTitle => 'Minhas rotinas';

  @override
  String get settingsRowRoutinesSub => 'Veja, conclua e edite rotinas ativas';

  @override
  String get settingsRowInsightsTitle => 'Análises';

  @override
  String get settingsRowInsightsSub =>
      'Constância, rotina mais estável, detalhamento por módulo';

  @override
  String get settingsRowBrainSetupTitle => 'Configuração do Brain';

  @override
  String get settingsRowBrainSetupSub =>
      'Alimente o Brain com seu perfil de saúde + quem é/quer ser + metas';

  @override
  String get settingsRowBrainInsightsTitle => 'Análises do Brain';

  @override
  String get settingsRowBrainInsightsSub =>
      'Padrões entre áreas + perguntas pessoais ao Brain';

  @override
  String get settingsRowZReportTitle => 'Z-Report (diário)';

  @override
  String get settingsRowZReportSub =>
      'Registre seu dia no Brain toda noite por voz ou texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Configurações do Brain';

  @override
  String get settingsRowBrainSettingsSub => 'Privacidade + redefinir Brain';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de vários dias — reinício matinal de 21 dias etc.';

  @override
  String get settingsSectionFinance => 'FINANÇAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Regras automáticas de categoria';

  @override
  String get settingsRowCategoryRulesSub =>
      'Estabelecimento → atribuição de categoria';

  @override
  String get settingsRowSubscriptionsTitle => 'Assinaturas';

  @override
  String get settingsRowSubscriptionsSub =>
      'Acompanhe assinaturas ativas + não utilizadas';

  @override
  String get settingsSectionAccount => 'CONTA';

  @override
  String get settingsRowSignInTitle => 'Entrar / Criar conta';

  @override
  String get settingsRowSignInSub => 'Para sincronizar na nuvem';

  @override
  String get settingsRowSignOutTitle => 'Sair da conta';

  @override
  String get settingsRowSignOutSub =>
      'A sincronização na nuvem para neste dispositivo';

  @override
  String get settingsSignOutDialogTitle => 'Sair da conta?';

  @override
  String get settingsSignOutDialogBody =>
      'Seus dados locais permanecem neste dispositivo. A sincronização na nuvem fica pausada até você entrar novamente.';

  @override
  String get settingsSignedOutSnack => 'Você saiu da conta.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Você saiu da conta neste dispositivo. Não foi possível confirmar a revogação da sessão no servidor.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Não foi possível remover as credenciais do provedor. Tente sair da conta novamente.';

  @override
  String get settingsRowPlansTitle => 'Planos / Upgrade';

  @override
  String get settingsRowPlansSub => 'Grátis / Premium — opções da loja';

  @override
  String get settingsSectionData => 'DADOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorias';

  @override
  String get settingsRowCategoriesSub =>
      'Categorias de acompanhamento ativas + arquivadas';

  @override
  String get settingsRowTrackersTitle => 'Medições personalizadas';

  @override
  String get settingsRowTrackersSub =>
      'Acompanhe qualquer coisa com suas próprias métricas diárias';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteca de modelos';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Mais de 60 planos prontos · treino, nutrição, finanças, hábitos';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizar agora';

  @override
  String get settingsRowSyncNowSub => 'Sincronização manual com a nuvem';

  @override
  String get settingsSyncStartedSnack => 'Sincronização iniciada.';

  @override
  String get settingsSyncDoneSnack =>
      'Sincronização concluída — seus dados estão atualizados.';

  @override
  String get settingsSyncHeldSub =>
      'Alguns registros estão retidos — toque para revisar';

  @override
  String get settingsSyncHeldDialogTitle => 'Registros retidos';

  @override
  String get settingsSyncHeldDialogBody =>
      'Este dispositivo ficou offline por mais de 30 dias, então alguns registros que não existem mais no servidor não foram enviados — outro dispositivo pode tê-los excluído. A ressincronização salva primeiro um backup neste dispositivo, depois carrega o estado completo do servidor (o servidor manda e o que foi excluído continua excluído) e reenvia suas alterações não enviadas. Alterações em registros excluídos em outro lugar são descartadas.';

  @override
  String get settingsSyncResyncAction => 'Ressincronizar';

  @override
  String settingsSyncResyncDone(Object discarded, Object requeued) {
    return 'Ressincronização concluída: $requeued alterações reenviadas, $discarded descartadas porque o registro foi excluído em outro lugar. O backup fica neste dispositivo.';
  }

  @override
  String get syncBackupsTitle => 'Cópias de sincronização';

  @override
  String get syncBackupsIntro =>
      'Antes de cada nova sincronização, as alterações não enviadas e os registos retidos são guardados neste dispositivo. Restaurar volta a escrevê-los e a enviá-los; a cópia permanece.';

  @override
  String get syncBackupsEmpty =>
      'Ainda não há cópias. Uma aparecerá na primeira vez que sincronizar de novo.';

  @override
  String syncBackupsRunTitle(Object count, Object when) {
    return '$when · $count registos';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count mais';
  }

  @override
  String get syncBackupsRestoreAction => 'Restaurar';

  @override
  String syncBackupsRestored(Object restored, Object skipped) {
    return '$restored registos restaurados, $skipped ignorados (eliminados definitivamente ou sem a sua medição).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Restaurar substitui a versão atual destes registos neste dispositivo e, após a sincronização, nos teus outros dispositivos. Continuar?';

  @override
  String get settingsSyncBackupsRowTitle => 'Cópias de sincronização';

  @override
  String get settingsSyncBackupsRowSub =>
      'Registos guardados antes de sincronizar de novo';

  @override
  String get settingsSyncQuotaSnack =>
      'O armazenamento na nuvem está cheio, por isso a sincronização foi pausada. Seus dados estão seguros neste dispositivo. Tente novamente mais tarde.';

  @override
  String get settingsSyncQuotaRowSub => 'Nuvem cheia — sincronização pausada';

  @override
  String get settingsSyncPausedSub =>
      'A sincronização está pausada do nosso lado. Seus dados estão seguros neste aparelho';

  @override
  String get settingsSyncPausedSnack =>
      'A sincronização está pausada do nosso lado por um tempo. Seus dados estão seguros neste aparelho e nada foi perdido. Ela continuará sozinha mais tarde.';

  @override
  String get settingsRowExportTitle => 'Exportar';

  @override
  String get settingsRowExportSub => 'Baixar JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Relatório médico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Compartilhe um resumo claro dos seus dados de saúde';

  @override
  String get doctorReportPeriodTitle => 'Período do relatório';

  @override
  String get doctorReportPeriod7 => 'Últimos 7 dias';

  @override
  String get doctorReportPeriod30 => 'Últimos 30 dias';

  @override
  String get doctorReportPeriod90 => 'Últimos 90 dias';

  @override
  String get doctorReportNote =>
      'O PDF é gerado em inglês para facilitar o compartilhamento com profissionais de saúde. Nada sai do seu dispositivo, a menos que você escolha compartilhar.';

  @override
  String get doctorReportGenerate => 'Gerar e compartilhar';

  @override
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'Backup local parcial';

  @override
  String get settingsRowArchiveTitle => 'Arquivo';

  @override
  String get settingsRowArchiveSub => 'Todos os relatórios mensais';

  @override
  String get settingsSectionDiagnostics => 'DIAGNÓSTICO';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnóstico';

  @override
  String get settingsRowDiagnosticsSub =>
      'Logs de integridade do app, relatórios de falhas';

  @override
  String get settingsRowHealthLogsTitle => 'Logs de integridade';

  @override
  String get settingsRowHealthLogsSub =>
      'Diário detalhado de integridade do app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidade';

  @override
  String get settingsRowPrivacySub =>
      'Controles de dados e relatórios de falhas opcionais';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Política de privacidade';

  @override
  String get settingsRowPrivacyPolicySub => 'Uso de dados, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Termos de uso';

  @override
  String get settingsRowTermsSub => 'Termos de serviço, regras de assinatura';

  @override
  String get settingsSectionAccountActions => 'AÇÕES DA CONTA';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Excluir minha conta permanentemente';

  @override
  String get settingsRowDeleteAccountSub =>
      'Solicita a exclusão online e apaga todos os dados deste dispositivo.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistema operacional pessoal de vida com prioridade offline.';

  @override
  String get settingsDeleteDialogTitle => 'Excluir conta';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Ao excluir sua conta, acontece o seguinte:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• O app pede ao nosso servidor que exclua sua conta online e seus registros sincronizados. Só depois que o servidor confirma a exclusão ele apaga todos os dados deste dispositivo, incluindo a área de convidado e outras contas, e recomeça pela configuração. Se a exclusão falhar ou não puder ser confirmada, nenhum registro é apagado neste dispositivo (as chaves que você mesmo inseriu para serviços de dados externos são removidas primeiro); você verá o que continua aqui e poderá tentar de novo.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Se você tiver uma assinatura ativa, também deverá cancelá-la separadamente na App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta ação não pode ser desfeita.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, digite \"DELETE\" abaixo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Excluir minha conta';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Exclusão da conta online não confirmada';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Os dados neste dispositivo foram apagados. Não foi possível confirmar a exclusão da sua conta online e dos dados na nuvem; eles podem ainda existir. Entre novamente para solicitar a exclusão ou entre em contato com o suporte pelos dados da política de privacidade.';

  @override
  String get settingsAccountDeletedSnack => 'Sua conta foi excluída. Saindo...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Não foi possível excluir a conta: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Dispensar';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Finanças';

  @override
  String get settingsDomainLife => 'Vida';

  @override
  String get settingsDomainHealth => 'Saúde';

  @override
  String get settingsDomainVehicle => 'Veículo';

  @override
  String get settingsDomainCalendar => 'Calendário';

  @override
  String get settingsDomainEducation => 'Educação';

  @override
  String get settingsMemoryHero => 'O que a IA lembra.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count INFORMAÇÕES SALVAS';
  }

  @override
  String get settingsMemoryComposerHint => 'Adicionar uma nova informação...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Não foi possível confirmar o salvamento. Seu texto não foi apagado.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Não foi possível confirmar a exclusão.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Vou salvar como você escreveu, sem categoria.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Todos · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Saúde · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanças · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Educação · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Vida · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Veículo · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Estas são suas notas salvas. Você pode adicionar ou remover notas aqui.';

  @override
  String get settingsMemoryCategoriesTitle => 'O que a memória pode aprender';

  @override
  String get settingsMemoryCategoriesSub =>
      'Aprende com os registros que você confirmou. Desativar uma categoria apaga o que foi aprendido dela.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relacionamentos';

  @override
  String get settingsMemoryLearning => 'Aprender com meus registros';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Ainda sem resposta: nada é aprendido daqui até você ativar.';

  @override
  String get settingsMemoryReset => 'Redefinir memória';

  @override
  String get settingsMemoryResetConfirm =>
      'Esquecer tudo? Os padrões aprendidos não voltarão sozinhos.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Aprendido com seus registros · apagado se esses registros forem apagados';

  @override
  String get mentorNoticeTitle => 'Seu mentor';

  @override
  String get mentorNoticeBody =>
      'Há uma observação a partir dos seus registros. Abra o app e veja em “Percepções”.';

  @override
  String get settingsMentorNoticeTitle => 'Aviso do mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Uma nota curta quando há uma observação a partir dos seus registros confirmados. A observação e a fonte você lê no app. Sem base, nada é enviado. Se você escolher “Diário” e tiver um lembrete de rotina, ela chega dentro dele em vez de separada.';

  @override
  String get settingsMentorNoticeDaily => 'Diário';

  @override
  String get settingsMentorNoticeWeekly => 'Semanal';

  @override
  String get settingsMentorNoticeOff => 'Desligado';

  @override
  String get mentorAskSectionLabel => 'PERGUNTE AOS SEUS REGISTROS';

  @override
  String get mentorAskHelper =>
      'As respostas vêm só de registros que você confirmou, com a fonte embaixo. Funciona offline.';

  @override
  String get mentorAskHint => 'ex.: como está meu sono?';

  @override
  String get mentorAskButton => 'Perguntar';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    return '$label: média de $recent nos últimos 7 dias ($recentDays dias), $baseline nos 30 dias anteriores ($baselineDays dias).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    return '$label: média de $recent nos últimos 7 dias ($recentDays dias); nada anterior para comparar.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    return '$label: sem registros nos últimos 7 dias; média de $baseline nos 30 dias anteriores ($baselineDays dias).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: sem registros nos últimos 37 dias.';
  }

  @override
  String mentorAnswerSource(int days) {
    return 'Fonte: $days dias dos seus registros. Um padrão não é uma causa.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Não consegui ligar a pergunta aos seus registros. Você tem registros de: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Ainda não há registros para responder.';

  @override
  String get peopleSuggestLabel => 'Vincular a um cartão de pessoa (opcional)';

  @override
  String get peopleTitle => 'Pessoas';

  @override
  String get peopleSettingsSub => 'Cartões de pessoas, só neste dispositivo';

  @override
  String get peopleIntro =>
      'Quando você escreve sobre alguém, pode vinculá-lo a um cartão na tela de confirmação. Os cartões ficam neste dispositivo e nunca são enviados.';

  @override
  String get peopleEmpty => 'Ainda não há cartões de pessoas.';

  @override
  String get peopleOff =>
      'Os relacionamentos estão desativados nas configurações de memória, então os cartões ficam ocultos e nenhum nome é sugerido.';

  @override
  String peopleMentionCount(int count) {
    return 'Menções: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Última: $date';
  }

  @override
  String get peopleDeleteTitle => 'Excluir este cartão?';

  @override
  String get peopleDeleteBody =>
      'O cartão e seus vínculos são removidos. Suas notas ficam.';

  @override
  String onThisDayTitle(String date) {
    return 'HÁ UM ANO HOJE · $date';
  }

  @override
  String get onThisDaySource =>
      'Fonte: seus registros confirmados daquele dia.';

  @override
  String get onThisDayShowFeelings => 'Mostrar como eu me sentia naquele dia';

  @override
  String memoryAddedLine(String sentence) {
    return 'Adicionado à memória: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Desfazer';

  @override
  String memoryProposalLine(String sentence) {
    return 'Manter na memória? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Manter';

  @override
  String get memoryProposalNo => 'Não';

  @override
  String get memoryFactPending => 'Sugerido, fora da memória até você manter';

  @override
  String get memoryFactUnsupported =>
      'Os números não sustentam mais isso · não usado';

  @override
  String get memoryFactKept =>
      'Aprendido com seus registros · na memória, pode apagar aqui';

  @override
  String get memoryChatKnowsNothing => 'Ainda não aprendi nada sobre você.';

  @override
  String get memoryChatKnows => 'Isto é o que sei sobre você:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Esquecer isto? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Mudar “$fact” para “$words”?';
  }

  @override
  String get memoryChatChoose =>
      'Várias coisas correspondem. Qual você quer dizer?';

  @override
  String get memoryChatDone => 'Pronto. A mudança aparece na tela de memória.';

  @override
  String get memoryChatNotFound =>
      'Nada do que sei corresponde a essas palavras. Nada mudou.';

  @override
  String get memoryChatFailed => 'Não foi possível salvar. Nada mudou.';

  @override
  String get memoryChatUnchanged => 'Tudo bem, nada mudou.';

  @override
  String get memoryChatForget => 'Esquecer';

  @override
  String get memoryChatChange => 'Mudar';

  @override
  String get settingsMentorSaveButton => 'Selecione um estilo';

  @override
  String get settingsMentorSectionLabel => 'PERSONA DO MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Escolha um tom. Os exemplos abaixo mostram cada estilo.';

  @override
  String get settingsMentorPersonaCalmName => 'Coach tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Coach exigente';

  @override
  String get settingsMentorPersonaStoicName => 'Sábio estoico';

  @override
  String get settingsMentorFooter =>
      'Toque em um estilo para selecioná-lo. Você pode alterar sua seleção aqui.';

  @override
  String get settingsProfileAppBarTitle => 'Perfil';

  @override
  String get settingsProfileSectionPersonal => 'Informações pessoais';

  @override
  String get settingsProfileFieldFullName => 'Nome completo';

  @override
  String get settingsProfileFieldEmail => 'E-mail';

  @override
  String get settingsProfileFieldBirthDate => 'Data de nascimento';

  @override
  String get settingsProfileFieldGender => 'Gênero';

  @override
  String get settingsProfileFieldHeight => 'Altura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Masculino';

  @override
  String get settingsProfileGenderFemale => 'Feminino';

  @override
  String get settingsProfileGenderOther => 'Outro';

  @override
  String get settingsProfileFieldBloodType => 'Tipo sanguíneo';

  @override
  String get settingsProfileFieldChronicDiseases => 'Condições crônicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separe por vírgulas';

  @override
  String get settingsProfileSectionGoals => 'Metas';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorias diárias';

  @override
  String get settingsProfileGoalDailyWater => 'Água diária';

  @override
  String get settingsProfileGoalSleep => 'Meta de sono';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Exercício semanal';

  @override
  String get settingsProfileGoalMonthlySavings => 'Economia mensal';

  @override
  String get settingsProfileGoalYearlyReading => 'Leitura anual';

  @override
  String get settingsProfileUnitHours => 'horas';

  @override
  String get settingsProfileUnitDays => 'dias';

  @override
  String get settingsProfileUnitBooks => 'livros';

  @override
  String get settingsProfileSectionPreferences => 'Preferências';

  @override
  String get settingsProfileFieldLanguage => 'Idioma';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Atualizar perfil';

  @override
  String get settingsProfileUpdatedSnack => 'Perfil atualizado';

  @override
  String get todayDomainFinance => 'Finanças';

  @override
  String get todayDomainEducation => 'Educação';

  @override
  String get todayDomainLife => 'Vida';

  @override
  String get todayDomainVehicle => 'Veículo';

  @override
  String get todayGreetingMorning => 'Bom dia';

  @override
  String get todayGreetingAfternoon => 'Boa tarde';

  @override
  String get todayGreetingEvening => 'Boa noite';

  @override
  String get todayGreetingNight => 'Boa noite';

  @override
  String todayStreakDays(Object days) {
    return '$days dias';
  }

  @override
  String get todaySectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ refeição';

  @override
  String get todayQuickChipTransaction => '+ transação';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ humor';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'DIÁRIO';

  @override
  String get todayJournalHint => 'O que está na sua cabeça hoje?';

  @override
  String get todayJournalSave => 'Salvar →';

  @override
  String get todayJournalDefaultTitle => 'Diário';

  @override
  String get todayMonthJanuary => 'Janeiro';

  @override
  String get todayMonthFebruary => 'Fevereiro';

  @override
  String get todayMonthMarch => 'Março';

  @override
  String get todayMonthApril => 'Abril';

  @override
  String get todayMonthMay => 'Maio';

  @override
  String get todayMonthJune => 'Junho';

  @override
  String get todayMonthJuly => 'Julho';

  @override
  String get todayMonthAugust => 'Agosto';

  @override
  String get todayMonthSeptember => 'Setembro';

  @override
  String get todayMonthOctober => 'Outubro';

  @override
  String get todayMonthNovember => 'Novembro';

  @override
  String get todayMonthDecember => 'Dezembro';

  @override
  String get todayWeekdayMonday => 'Segunda-feira';

  @override
  String get todayWeekdayTuesday => 'Terça-feira';

  @override
  String get todayWeekdayWednesday => 'Quarta-feira';

  @override
  String get todayWeekdayThursday => 'Quinta-feira';

  @override
  String get todayWeekdayFriday => 'Sexta-feira';

  @override
  String get todayWeekdaySaturday => 'Sábado';

  @override
  String get todayWeekdaySunday => 'Domingo';

  @override
  String get todayWeekdayShortMon => 'Seg';

  @override
  String get todayWeekdayShortTue => 'Ter';

  @override
  String get todayWeekdayShortWed => 'Qua';

  @override
  String get todayWeekdayShortThu => 'Qui';

  @override
  String get todayWeekdayShortFri => 'Sex';

  @override
  String get todayWeekdayShortSat => 'Sáb';

  @override
  String get todayWeekdayShortSun => 'Dom';

  @override
  String get todayTabToday => 'Hoje';

  @override
  String get todayTabAreas => 'Explorar';

  @override
  String discoverAreaCount(Object count) {
    return '$count áreas';
  }

  @override
  String get discoverAskInChat => 'Perguntar no chat';

  @override
  String get discoverNotMedical => 'Isto não é orientação médica.';

  @override
  String get discoverNotInvestment => 'Não é recomendação de investimento.';

  @override
  String get discoverLensesTitle => 'Perspectivas para explorar';

  @override
  String get discoverLensEducationWorkTitle => 'Educação e trabalho';

  @override
  String get discoverLensLifeQuestion => 'Metas, rotinas, datas importantes';

  @override
  String get discoverLensFinanceQuestion =>
      'Para onde vai o seu dinheiro nos próximos 30 dias?';

  @override
  String get discoverLensHealthQuestion =>
      'Só os sinais de saúde que você ativa';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Seu plano de foco e aprendizado';

  @override
  String get discoverLensAssetsQuestion => 'Garantias, apólices e manutenção';

  @override
  String get todayTabInsights => 'Análises';

  @override
  String get todayTabMe => 'Eu';

  @override
  String get todayHowComputedHeader => 'COMO É CALCULADO';

  @override
  String get todaySleepTitle => 'Sono';

  @override
  String get todaySleepManualEntryHeader => 'REGISTRO MANUAL DE SONO';

  @override
  String get todaySleepBedtime => 'Horário de deitar';

  @override
  String get todaySleepWaketime => 'Horário de despertar';

  @override
  String get todaySleepSol => 'Tempo para adormecer (SOL)';

  @override
  String get todaySleepWaso => 'Despertares noturnos (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Salvar dados de sono';

  @override
  String get todaySaved => 'Salvo';

  @override
  String get todaySectionLast7Days => 'ÚLTIMOS 7 DIAS';

  @override
  String get todayStressTitle => 'Estresse';

  @override
  String get todayStressFactorBreakdownHeader => 'DETALHAMENTO DOS FATORES';

  @override
  String get todayStressManualInputsHeader => 'DADOS MANUAIS (OPCIONAIS)';

  @override
  String get todayStressInputRmssd => 'VFC RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC em repouso (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Salvar pontuação de estresse';

  @override
  String get todayStressFactorDefaultSuffix => ' (padrão)';

  @override
  String get todayDietTitle => 'Nutrição';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'Faltam $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'ADICIONAR ALIMENTO PERSONALIZADO';

  @override
  String get todayDietFoodNameHint => 'Nome do alimento';

  @override
  String get todayAddButton => 'Adicionar';

  @override
  String get todayHydrationGoalTitle => 'Meta diária de água';

  @override
  String get todayHydrationTitle => 'Hidratação';

  @override
  String get todaySectionQuickAddShort => 'ADIÇÃO RÁPIDA';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizado';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTROS DE HOJE';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: '0 registros',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Ainda não há registros.';

  @override
  String get todayMedsTitle => 'Medicamentos e suplementos';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total tomados';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count restantes';
  }

  @override
  String get todayMedsGroupMeds => 'MEDICAMENTOS';

  @override
  String get todayMedsGroupSupplements => 'SUPLEMENTOS';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'NÃO TOMADOS HOJE ($count)';
  }

  @override
  String get todayMedsTaken => 'Tomado';

  @override
  String get todayMedsTapToTake => 'Toque para tomar';

  @override
  String get todayMoodTitle => 'Acompanhamento de humor';

  @override
  String get todayMoodEnergyLevel => 'Nível de energia';

  @override
  String get todayMoodAnxietyLevel => 'Nível de ansiedade';

  @override
  String get todayMoodEmotionsHeader => 'EMOÇÕES';

  @override
  String get todayMoodStressTriggersHeader => 'GATILHOS DE ESTRESSE';

  @override
  String get todayMoodGratitudeHeader => 'PELO QUE VOCÊ É GRATO HOJE?';

  @override
  String get todayMoodGratitudeHint => 'Sua nota de gratidão...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DO DIÁRIO';

  @override
  String get todayMoodJournalNoteHint => 'Como foi seu dia...';

  @override
  String get todayMoodSelectorHeader => 'COMO VOCÊ ESTÁ SE SENTINDO HOJE?';

  @override
  String get todayMoodLabelVeryBad => 'Muito mal';

  @override
  String get todayMoodLabelBad => 'Mal';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bem';

  @override
  String get todayMoodLabelVeryGood => 'Muito bem';

  @override
  String get todayMoodSavedSnack => 'Seu humor foi salvo';

  @override
  String get todaySaveButton => 'Salvar';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Minutos personalizados';

  @override
  String get todaySaveButtonAlt => 'Salvar';

  @override
  String get todayWorkoutTitle => 'Treino';

  @override
  String get todayWorkoutRestDay => 'Dia de descanso — sem treino.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total séries concluídas';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Série $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count repetições';
  }

  @override
  String get todayStretchTitle => 'Alongamento e mobilidade';

  @override
  String get todayLifestyleTitle => 'Diário de estilo de vida';

  @override
  String get todayLifestyleCaffeine => 'Cafeína';

  @override
  String get todayLifestyleCaffeineSub => 'xícaras hoje';

  @override
  String get todayLifestyleAlcohol => 'Álcool';

  @override
  String get todayLifestyleAlcoholSub => 'doses hoje';

  @override
  String get todayLifestyleScreenTime => 'Tempo de tela';

  @override
  String get todayLifestyleOutdoorTime => 'Tempo ao ar livre';

  @override
  String get todayLifestyleSocial => 'Interação social';

  @override
  String get todayLifestyleSocialSub => 'conexões significativas';

  @override
  String get todayLifestyleStressLevel => 'Nível de estresse';

  @override
  String get todayLifestyleStressCalm => 'Calmo';

  @override
  String get todayLifestyleStressMax => 'Máx.';

  @override
  String get todayLifestyleNotes => 'Notas';

  @override
  String get todayLifestyleNotesHint => 'Algo importante de hoje...';

  @override
  String get todayLifestyleSave => 'Salvar diário';

  @override
  String get todayLifestyleSavedSnack => 'Diário de estilo de vida salvo';

  @override
  String authResetLinkSent(Object email) {
    return 'Se uma conta usar $email, um link de redefinição está a caminho.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valor ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Educação · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · limite excedido';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount hábitos ativos · sequência de $streak dias',
      one: '1 hábito ativo · sequência de $streak dias',
      zero: '0 hábitos ativos · sequência de $streak dias',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total concluídos hoje';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'Faltam $weeks semanas';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Prioridade $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Tem certeza de que deseja excluir a meta \"$title\"?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · ciclo $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Ciclo $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"No ritmo atual — ou seja, DCA trimestral e 38% de economia — você alcança a liberdade aos $age anos.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'em $years anos · taxa de retirada segura de 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programa $title iniciado';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Vida · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '\"Você escreveu em dezembro de 2025 e leu 3 vezes nos últimos 4 meses. $count parágrafos continuam iguais.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'REGISTROS DE HOJE ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count registros';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count registros';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Valor: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count itens';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days dias';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Sua jornada \"$programName\" está concluída. Você marcou $completed/$total dias ($consistency% de constância)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · você não realizou $missedDays dias';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'A semana $week terminou e você marcou quase todos os dias ($days/7). Você está entrando no ritmo de \"$program\" — não esqueça como antes parecia difícil aquilo que deixou para trás nesta semana. Na semana passada podia parecer distante; agora está virando hábito. Esse ritmo é maravilhoso.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Você deu o passo em $days/7 dias da semana $week. Corpo e mente estão se adaptando — você passou da metade e esse é um ritmo sustentável. O que os dias em que você não falhou tiveram em comum? Tente preservar esse ambiente na próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 na semana $week. Não é pouco — é mais que zero. Não se culpe pelos dias perdidos; a razão não é preguiça, mas um gatilho ausente ou dificuldade demais. Reduza um passo: por exemplo, tente 3 minutos em vez de 10. Comece na próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'A semana $week terminou. Ainda não virou hábito, e tudo bem. No começo, a maioria cai, levanta e tenta de novo. O programa não está cobrando você — é possível começar do dia 1 quando quiser. O que faltou nesta semana? Ajuste isso e volte ao programa.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Todos os dias às $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count vezes nos últimos 30 dias';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count rotinas concluídas a partir dos dados de saúde.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" concluída hoje';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total rotinas salvas';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · de um modelo ou do zero';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown exibidos';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" será excluída. Esta ação não pode ser desfeita.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Lembrete $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" atualizada';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rotina \"$name\" criada';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Termina em: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Meta: $target · o que você fez hoje?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count modelos de especialistas · escolha → personalize → use';
  }

  @override
  String templatesCount(Object count) {
    return '$count modelos';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count passos';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Modelo';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count itens';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Personalização de \"$title\" em breve';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Nenhum resultado para \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"E-mail e senha são obrigatórios.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"A senha não atende aos requisitos de segurança.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Confira seu e-mail — confirme sua conta.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"O e-mail ou a senha não conferem. Quer tentar novamente?\"';

  @override
  String get authForgotPasswordTitle => 'Redefinir senha';

  @override
  String get authForgotPasswordBody =>
      'Um link de redefinição será enviado ao seu e-mail.';

  @override
  String get authEmailHint => 'E-mail';

  @override
  String get authCancel => 'Cancelar';

  @override
  String get authSend => 'Enviar';

  @override
  String get authErrorValidEmailRequired =>
      '\"É necessário um e-mail válido.\"';

  @override
  String get authWelcomeTitle => 'Boas-vindas ao\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Seus dados são seus.\"';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'nome@exemplo.com';

  @override
  String get authPasswordLabel => 'SENHA';

  @override
  String get authForgotPasswordLink => 'Esqueci minha senha';

  @override
  String get authPasswordMinHint => 'pelo menos 8 caracteres';

  @override
  String get authPasswordRuleMinLength => 'Pelo menos 8 caracteres';

  @override
  String get authPasswordRuleUppercase => 'Pelo menos 1 letra maiúscula';

  @override
  String get authPasswordRuleLowercase => 'Pelo menos 1 letra minúscula';

  @override
  String get authPasswordRuleDigit => 'Pelo menos 1 dígito';

  @override
  String get authPasswordRuleSpecial =>
      'Pelo menos 1 caractere especial (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Já pode existir uma conta com este e-mail. Tente entrar ou redefinir sua senha.';

  @override
  String get authErrorLabel => 'ERRO';

  @override
  String get authCreateAccount => 'Criar conta';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authLegalPrefix => 'Ao continuar, você aceita os ';

  @override
  String get authTermsOfUse => 'Termos de Uso';

  @override
  String get authLegalAnd => ' e a ';

  @override
  String get authPrivacyPolicy => 'Política de Privacidade';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Entrar';

  @override
  String get authSignUpTab => 'Cadastrar';

  @override
  String get routinesDeleteConfirmTitle => 'Excluir rotina?';

  @override
  String get routinesDeleteCancel => 'Cancelar';

  @override
  String get routinesDeleteConfirmButton => 'Excluir';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" concluída hoje';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" excluída';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" concluída';
  }

  @override
  String get routineReminderChannelName => 'Lembretes de rotina';

  @override
  String get routineReminderChannelDesc =>
      'Lembretes diários para suas rotinas';

  @override
  String get routineReminderTitle => 'Hora de uma rotina';

  @override
  String get routineReminderBodyCalm =>
      'Um toque gentil: sua rotina espera por você — quando estiver pronto.';

  @override
  String get routineReminderBodyTough =>
      'Sem desculpas. Conclua a rotina de hoje — agora.';

  @override
  String get routineReminderBodyStoic =>
      'O que está ao seu alcance: esta rotina. Cuide dela.';

  @override
  String get routineReminderActionDone => 'Concluído';

  @override
  String get logEditTopBarLabel => 'Registrar · Editar';

  @override
  String get logEditTitle => 'Check-in diário';

  @override
  String get logEditSearchHint => 'Buscar categoria';

  @override
  String get logEditNoValueYet => 'Ainda sem valor';

  @override
  String get logEditNoRecordsYet => 'Ainda não há registros';

  @override
  String get logEditSaveButton => 'Salvar';

  @override
  String get logEditCancelButton => 'Cancelar';

  @override
  String get logEditTextLabel => 'Texto';

  @override
  String get lifeMilestoneCancelButton => 'Cancelar';

  @override
  String get lifeMilestoneAddButton => 'Adicionar';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ÚLTIMA MEDIÇÃO · HOJE DE MANHÃ ÀS 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ÚLTIMA ATUALIZAÇÃO · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valor';

  @override
  String get healthBloodworkSaveButton => 'Salvar';

  @override
  String get financeBudgetMonthHeader => 'NESTE MÊS · ABRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANÇAS';

  @override
  String get financeSubsSectionActive => 'ATIVAS · 5';

  @override
  String get financeSubsSectionUnused => 'NÃO UTILIZADAS · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configuração de vida';

  @override
  String get onboardingFlowSkip => 'Pular';

  @override
  String get onboardingFlowNext => 'Avançar';

  @override
  String get onboardingFlowBuilding => 'Configurando...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Quem você quer ser?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Descreva a pessoa que você quer se tornar.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'Ex.: uma pessoa criativa, disciplinada e financeiramente independente, que vive do próprio jeito.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ETIQUETAS DE IDENTIDADE';

  @override
  String get onboardingFlowLifeDomainTitle => 'Prioridades de vida';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Avalie a importância de cada área na sua vida (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Saúde';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanças';

  @override
  String get onboardingFlowLifeDomainEducation => 'Educação';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relacionamentos';

  @override
  String get onboardingFlowLifeDomainMindset => 'Mentalidade';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Liberdade';

  @override
  String get onboardingFlowLifeVisionTitle => 'Visão de longo prazo';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Adicione metas para diferentes horizontes de tempo.';

  @override
  String get onboardingFlowLifeAddGoal => 'Adicionar meta';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Título';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Meta mensurável';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'Ex.: patrimônio líquido de \$100 mil';

  @override
  String get onboardingFlowCancel => 'Cancelar';

  @override
  String get onboardingFlowAdd => 'Adicionar';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Direção estratégica';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'O que orienta suas decisões neste ano?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'FOCO PRINCIPAL DESTE ANO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'Ex.: construir independência financeira com minha startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'O QUE PRECISA MUDAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'Ex.: parar de adiar sessões de trabalho profundo';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regra de alinhamento';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quando um dia deve contar como alinhado às suas metas?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Concluir pelo menos 1 tarefa essencial';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3 ou mais horas produtivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir minha rotina diária';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regra personalizada';

  @override
  String get onboardingFlowLifeFinishButton => 'Finalizar configuração de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuração de educação';

  @override
  String get onboardingFlowEducationFocusTitle => 'Foco atual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Qual é seu principal objetivo educacional ou profissional agora?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSIDADE';

  @override
  String get onboardingFlowEducationFocusExam => 'PROVA';

  @override
  String get onboardingFlowEducationFocusCareerSwitch =>
      'TRANSIÇÃO DE CARREIRA';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'DESENVOLVIMENTO DE HABILIDADES';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Etiquetas de interesse';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Meta semanal';

  @override
  String get onboardingFlowEducationItemsTitle => 'Temas de estudo';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Adicione os cursos, livros ou projetos nos quais está trabalhando.';

  @override
  String get onboardingFlowEducationAddItem => 'Adicionar tema';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Ex.: Cálculo 101, Bootcamp de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidade semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Em quais dias você pode estudar?';

  @override
  String get onboardingFlowDayMonday => 'Segunda-feira';

  @override
  String get onboardingFlowDayTuesday => 'Terça-feira';

  @override
  String get onboardingFlowDayWednesday => 'Quarta-feira';

  @override
  String get onboardingFlowDayThursday => 'Quinta-feira';

  @override
  String get onboardingFlowDayFriday => 'Sexta-feira';

  @override
  String get onboardingFlowDaySaturday => 'Sábado';

  @override
  String get onboardingFlowDaySunday => 'Domingo';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Montador de agenda';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Dividimos seus minutos semanais igualmente. Ajuste se necessário.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Ainda não há agenda criada.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar e criar';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Seu ambiente de aprendizado está pronto.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Foco';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Temas ativos';

  @override
  String get onboardingFlowEducationFinishButton => 'Finalizar configuração';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Valor atual (\$)';

  @override
  String get templatesLibraryTitle => 'Biblioteca de modelos';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Modelos · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Rotina do zero';

  @override
  String get templatesReadyHeading => 'Modelos prontos';

  @override
  String get templatesRecommendCta =>
      'Não sabe por onde começar? Deixe-me sugerir um ponto de partida com respaldo científico.';

  @override
  String get templatesSearchHint => 'Buscar modelos...';

  @override
  String get templatesDomainAll => 'Todos';

  @override
  String get templatesNoMatch => 'Nenhum modelo correspondente';

  @override
  String get templatesNotFoundTitle => 'Modelo não encontrado';

  @override
  String get templatesNotFoundHeading => 'Este modelo não existe';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIÇÃO';

  @override
  String get templatesSectionWhy => 'POR QUE ESTE?';

  @override
  String get templatesSectionContents => 'CONTEÚDO';

  @override
  String get templatesSectionEvidence => 'BASE CIENTÍFICA';

  @override
  String get templatesUseCta => 'Usar este modelo';

  @override
  String get templatesCustomizeFirst => 'Personalizar primeiro';

  @override
  String get templatesStartStepByStep => 'Começar passo a passo';

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" adicionado à sua lista de rotinas';
  }

  @override
  String get templatesPlayerTitle => 'Passo a passo';

  @override
  String get templatesNoSteps => 'Este modelo não tem passos';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'PASSO $number';
  }

  @override
  String get templatesBack => 'Voltar';

  @override
  String get templatesFinishAddRoutine => 'Finalizar e adicionar à rotina';

  @override
  String get templatesNextStep => 'Próximo passo';

  @override
  String get templatesUniversalTitle => 'Biblioteca';

  @override
  String get templatesUniversalSearchHint =>
      'Buscar modelos, painéis, protocolos…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Nenhum conteúdo nesta categoria';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoriesArchive => 'Arquivo';

  @override
  String get categoriesEmptyTitle => 'Ainda não há categorias';

  @override
  String get categoriesEmptyMessage =>
      'Adicione sua primeira categoria para começar.';

  @override
  String get categoriesSearchHint => 'Buscar categorias';

  @override
  String get categoriesNoMatchTitle => 'Nenhuma correspondência';

  @override
  String get categoriesNoMatchMessage => 'Tente uma busca diferente.';

  @override
  String get categoriesInactive => 'Inativo';

  @override
  String get categoriesBuiltIn => 'Integrado';

  @override
  String get categoriesUnarchived => 'Categoria desarquivada';

  @override
  String get categoriesArchived => 'Categoria arquivada';

  @override
  String get categoriesActionFailed => 'Falha na ação';

  @override
  String get categoriesLoadFailedTitle =>
      'Não foi possível carregar as categorias';

  @override
  String get categoriesTryAgain => 'Tente novamente.';

  @override
  String get categoriesNewCategory => 'Nova categoria';

  @override
  String get categoriesFieldTitle => 'Título';

  @override
  String get categoriesFieldType => 'Tipo';

  @override
  String get categoriesTypeBoolean => 'Booleano (feito / não feito)';

  @override
  String get categoriesTypeNumeric => 'Numérico (kg, min, ₺, contagem)';

  @override
  String get categoriesTypeText => 'Texto';

  @override
  String get categoriesTypeScale => 'Escala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unidade';

  @override
  String get categoriesFieldMin => 'Mín.';

  @override
  String get categoriesFieldMax => 'Máx.';

  @override
  String get categoriesFieldColor => 'Cor';

  @override
  String get categoriesFieldIcon => 'Ícone';

  @override
  String get categoriesCancel => 'Cancelar';

  @override
  String get categoriesCreate => 'Criar';

  @override
  String get categoriesNameRequired => 'O nome é obrigatório';

  @override
  String get categoriesNameTaken => 'O nome já está em uso';

  @override
  String get categoriesCreated => 'Categoria criada';

  @override
  String get categoriesCreateFailed => 'Não foi possível criar a categoria';

  @override
  String get categoriesTypeShortBoolean => 'Booleano';

  @override
  String get categoriesTypeShortScale => 'Escala';

  @override
  String get categoriesTypeShortNumeric => 'Numérico';

  @override
  String get categoriesDetailFallback => 'Categoria';

  @override
  String get categoriesNotFound => 'Categoria não encontrada';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoria · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detalhes';

  @override
  String get categoriesActive => 'Ativo';

  @override
  String get categoriesSave => 'Salvar';

  @override
  String get categoriesSectionLogs => 'Registros';

  @override
  String get categoriesNoEntries => 'Ainda não há registros.';

  @override
  String get categoriesSectionPlans => 'Planos';

  @override
  String get categoriesAddPlan => 'Adicionar plano';

  @override
  String get categoriesNoPlans => 'Ainda não há planos.';

  @override
  String get categoriesYes => 'Sim';

  @override
  String get categoriesNo => 'Não';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Origem: $source';
  }

  @override
  String get categoriesFilterAll => 'Todos';

  @override
  String get categoriesCadenceDaily => 'Diário';

  @override
  String get categoriesCadenceWeekly => 'Semanal';

  @override
  String get categoriesCadenceMonthly => 'Mensal';

  @override
  String get categoriesCadenceYearly => 'Anual';

  @override
  String get categoriesFilterWithNotes => 'Com notas';

  @override
  String get categoriesFilterRecent => 'Recentes';

  @override
  String get categoriesFilter7d => '7d';

  @override
  String get categoriesFilter30d => '30d';

  @override
  String get categoriesFilter90d => '90d';

  @override
  String get categoriesSummaryCount => 'Registros';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Méd.';

  @override
  String get categoriesNewEntry => 'Novo registro';

  @override
  String get categoriesEditEntry => 'Editar registro';

  @override
  String get categoriesPickDate => 'Escolher data';

  @override
  String get categoriesCompleted => 'Concluído';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Origem';

  @override
  String get categoriesDeleteConfirmTitle => 'Excluir categoria?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Todos os registros desta categoria serão excluídos.';

  @override
  String get categoriesDelete => 'Excluir';

  @override
  String get categoriesNewPlan => 'Novo plano';

  @override
  String get categoriesEditPlan => 'Editar plano';

  @override
  String get categoriesFieldCadence => 'Frequência';

  @override
  String get categoriesFieldDetailOptional => 'Detalhes (opcional)';

  @override
  String get categoriesDeletePlanTitle => 'Excluir plano?';

  @override
  String get categoriesDeletePlanBody =>
      'Este plano será excluído permanentemente.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'PASSO $step DE $total';
  }

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingInitialize => 'Inicializar LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'O protagonista';

  @override
  String get onboardingStepActorSubtitle =>
      'Sua biometria é a base de todas as métricas calculadas pelo LifeOS.';

  @override
  String get onboardingGenderLabel => 'GÊNERO';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderFemale => 'Feminino';

  @override
  String get onboardingAgeLabel => 'Idade';

  @override
  String get onboardingUnitYears => 'anos';

  @override
  String get onboardingHeightLabel => 'Altura';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'O motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Condições ativas, medicamentos e suplementos — usados para manter as sugestões de IA seguras e personalizadas.';

  @override
  String get onboardingConditionsLabel => 'Condições médicas';

  @override
  String get onboardingConditionsHint => 'Ex.: asma, hipertensão';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos ativos';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nome do medicamento';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (ex.: 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Frequência (ex.: 1×/dia)';

  @override
  String get onboardingSupplementsLabel => 'Suplementos';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nome do suplemento';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Frequência (ex.: diariamente)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'Ex.: amendoim, penicilina';

  @override
  String get onboardingStepMotionTitle => 'O movimento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Defina seu nível de atividade e os dias em que treina regularmente.';

  @override
  String get onboardingActivityLevelLabel => 'NÍVEL DE ATIVIDADE';

  @override
  String get onboardingActivitySedentary => 'Sedentário';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabalho de escritório, maior parte do tempo sentado.';

  @override
  String get onboardingActivityLight => 'Levemente ativo';

  @override
  String get onboardingActivityLightDesc => '1–3 sessões leves/semana.';

  @override
  String get onboardingActivityModerate => 'Moderadamente ativo';

  @override
  String get onboardingActivityModerateDesc => '3–5 sessões moderadas/semana.';

  @override
  String get onboardingActivityVery => 'Muito ativo';

  @override
  String get onboardingActivityVeryDesc => '6 ou mais sessões intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Extremamente ativo';

  @override
  String get onboardingActivitySuperDesc => 'Atleta / trabalho físico.';

  @override
  String get onboardingWorkoutDaysLabel => 'DIAS DE TREINO';

  @override
  String get onboardingDayMon => 'S';

  @override
  String get onboardingDayTue => 'T';

  @override
  String get onboardingDayWed => 'Q';

  @override
  String get onboardingDayThu => 'Q';

  @override
  String get onboardingDayFri => 'S';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'D';

  @override
  String get onboardingStepRechargeTitle => 'A recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Sono de qualidade é a base de todas as outras métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duração desejada de sono';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'AGENDA';

  @override
  String get onboardingBedtimeLabel => 'Horário de deitar';

  @override
  String get onboardingWakeUpLabel => 'Acordar';

  @override
  String get onboardingStepNorthStarTitle => 'A estrela-guia';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Escolha sua direção. Calcularemos o restante.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sustentado, preservando a massa magra.';

  @override
  String get onboardingGoalMaintain => 'Manutenção';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estável, com foco em desempenho e recuperação.';

  @override
  String get onboardingGoalGain => 'Ganhar';

  @override
  String get onboardingGoalGainDesc =>
      'Superávit voltado à hipertrofia muscular.';

  @override
  String get onboardingDailyFuelLabel => 'SEU COMBUSTÍVEL DIÁRIO';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'TMB';

  @override
  String get onboardingTdeeLabel => 'GET';

  @override
  String get onboardingProteinLabel => 'PROTEÍNA';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Definir uma nova senha';

  @override
  String get resetPasswordBody => 'Insira uma nova senha para sua conta.';

  @override
  String get resetPasswordSubmit => 'Atualizar senha';

  @override
  String get resetPasswordSuccess => 'Sua senha foi atualizada.';

  @override
  String get resetPasswordFailed =>
      'Não foi possível atualizar a senha. Tente novamente.';

  @override
  String get authErrorOffline =>
      'Você está offline. Verifique sua conexão e tente novamente.';

  @override
  String get authErrorRateLimited =>
      'Tentativas demais em pouco tempo. Para proteger as contas, pausamos novas tentativas por alguns minutos. Confira o endereço e a senha e tente de novo; um e-mail pedido pode levar até uma hora.';

  @override
  String get authErrorRateLimitedMail =>
      'Foram pedidos e-mails demais em pouco tempo. Para proteger as contas, pausamos novos pedidos por um tempo. Confira a caixa de entrada e o spam; você pode pedir um novo e-mail mais tarde, no máximo em uma hora.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirme seu e-mail antes de entrar.';

  @override
  String get authErrorRecoveryExpired =>
      'Este link de redefinição expirou ou já foi usado. Solicite um novo link.';

  @override
  String get authErrorSessionExpired => 'Sua sessão expirou. Entre novamente.';

  @override
  String get authErrorSessionEnded =>
      'Sua sessão foi encerrada. Seus registros continuam neste telefone. Entre na mesma conta para vê-los.';

  @override
  String get authErrorSessionChanged =>
      'Sua sessão mudou. Abra um novo link de redefinição para continuar.';

  @override
  String get authErrorUnavailable =>
      'Não foi possível concluir esta solicitação. Tente novamente.';

  @override
  String get authErrorCaptchaFailed =>
      'A verificação de segurança falhou. Tente novamente.';

  @override
  String get authCaptchaLabel => 'Verificação de segurança';

  @override
  String get authCheckEmailTitle => 'Confira seu e-mail';

  @override
  String authCheckEmailBody(Object email) {
    return 'Se $email puder ser usado para uma conta nova, um link de confirmação está a caminho. Abra-o para concluir a criação da sua conta. Já tem uma conta com este endereço? Entre ou redefina sua senha.';
  }

  @override
  String get authCheckEmailResend => 'Reenviar e-mail';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Reenviar em $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Se este endereço puder receber um link, ele está a caminho.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Primeiro confirme $email: abra o link do e-mail que enviamos. Se ele não chegou ou expirou, peça um novo abaixo.';
  }

  @override
  String get authCheckEmailChange => 'Usar outro endereço';

  @override
  String get authLinkWorking => 'Abrindo seu link…';

  @override
  String get authLinkSwitchTitle => 'Trocar de conta?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Você está conectado como $email. Este link abre a conta para a qual foi enviado e encerra sua sessão neste celular. Abra-o somente se você pediu este e-mail.';
  }

  @override
  String get authLinkSwitchConfirm => 'Abrir o link';

  @override
  String get authLinkConfirmedTitle => 'E-mail confirmado';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Você está conectado como $email.';
  }

  @override
  String get authLinkFailedTitle => 'Este link não funcionou';

  @override
  String get authLinkExpired =>
      'Ele expirou ou já foi usado. Se seu e-mail já está confirmado, basta entrar. Caso contrário, envie um novo e-mail para você.';

  @override
  String get authLinkDamaged =>
      'Ele está incompleto, danificado ou não é do LifeOS. Abra-o direto do nosso e-mail ou envie um novo para você.';

  @override
  String get authLinkSendConfirmation => 'Enviar novo e-mail de confirmação';

  @override
  String get authLinkSendReset => 'Enviar novo e-mail de redefinição';

  @override
  String authLinkSent(Object email) {
    return 'Se houver uma conta pendente para $email, um novo e-mail está a caminho.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'O login com conta não está disponível nesta versão. Seus dados ficam neste celular.';

  @override
  String get onb2HeroTitle => 'Uma IA que enxerga sua vida inteira.';

  @override
  String get onb2HeroTitleNoAi => 'Sua vida inteira, em um só lugar.';

  @override
  String get onb2HeroQuote =>
      'Registros locais. Entradas manuais funcionam offline.';

  @override
  String get onb2Proof1T => 'Registros locais';

  @override
  String get onb2Proof1D =>
      'Mantenha registros diários no dispositivo. A sincronização na nuvem é opcional.';

  @override
  String get onb2Proof2T => 'Sem conta';

  @override
  String get onb2Proof2D =>
      'Sem e-mail. Uso completo desde o primeiro segundo.';

  @override
  String get onb2Proof3T => 'IA com sua aprovação';

  @override
  String get onb2Proof3D =>
      'Quando a IA online estiver disponível, revise o texto exato e o provedor informado antes de enviar.';

  @override
  String get onb2Disclaimer =>
      'O LifeOS não é um app médico; não diagnostica nem trata. Os padrões mostrados são correlações, não causalidade.';

  @override
  String get onb2DisclaimerAck => 'Entendi';

  @override
  String get onb2Start => 'Começar';

  @override
  String get onboardingPhoneEnough =>
      'Não é necessário um smartwatch — o LifeOS funciona plenamente com os dados do celular e o que você registra manualmente.';

  @override
  String get onboardingAhaExampleTag => 'EXEMPLO DE ANÁLISE';

  @override
  String get onboardingAhaExampleInsight =>
      'Nas semanas em que seu sono fica abaixo de 6 horas, seus gastos aumentam 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'O LifeOS busca relações nos dados que você escolhe registrar. Este é um exemplo ilustrativo, não uma previsão; encontrar um padrão depende de dados sobrepostos suficientes e não é garantido.';

  @override
  String get onb2IntentTitle => 'O que você mais quer melhorar agora?';

  @override
  String get onb2IntentSub =>
      'Escolha uma opção — seu gêmeo começa por aqui. Você pode mudar depois.';

  @override
  String get onb2IntentSleep => 'Dormir melhor';

  @override
  String get onb2IntentSleepD => 'Ritmo + descanso';

  @override
  String get onb2IntentEnergy => 'Mais energia';

  @override
  String get onb2IntentEnergyD => 'Movimento + nutrição';

  @override
  String get onb2IntentMoney => 'Controle financeiro';

  @override
  String get onb2IntentMoneyD => 'Orçamento + economia';

  @override
  String get onb2IntentFocus => 'Foco e aprendizado';

  @override
  String get onb2IntentFocusD => 'Trabalho profundo';

  @override
  String get onb2IntentHabit => 'Constância nos hábitos';

  @override
  String get onb2IntentHabitD => 'Rotina + sequência';

  @override
  String get onb2IntentBalance => 'Equilíbrio geral';

  @override
  String get onb2IntentBalanceD => 'Um pouco de tudo';

  @override
  String get onb2SkipForNow => 'Pular por enquanto';

  @override
  String get onb2Continue => 'Continuar';

  @override
  String get onb2ContextTitle => 'Algumas perguntas leves.';

  @override
  String get onb2ContextSub =>
      'As informações mais detalhadas (medicamentos, biometria) ficam para depois — quando você usar o recurso pela primeira vez.';

  @override
  String get onb2BedtimeQ => 'A que horas você costuma se deitar?';

  @override
  String get onb2BedBefore22 => 'Antes das 22:00';

  @override
  String get onb2BedAfter01 => 'Depois da 01:00';

  @override
  String get onb2WakeQ => 'Meta para acordar?';

  @override
  String get onb2WakeVariable => 'varia';

  @override
  String get onb2SleepTargetLabel => 'Meta de sono';

  @override
  String get onb2SkipStep => 'Pular';

  @override
  String get onb2TwinForming => 'Seu gêmeo está tomando forma.';

  @override
  String get onb2TwinFormingSub =>
      'Criando um começo real a partir das suas escolhas.';

  @override
  String get onb2SeedRoutineSub => '3 passos · diariamente';

  @override
  String get onb2SeedTrackingT => 'Acompanhamento pronto';

  @override
  String get onb2SeedTrackingD => 'Adição rápida e registros manuais';

  @override
  String get onb2SeedInsightT => 'Meta da primeira análise';

  @override
  String get onb2SeedInsightD => 'Seu primeiro padrão com 14 dias de dados';

  @override
  String get onb2Ready => 'Pronto';

  @override
  String get onb2RoutineSleep => 'Desacelerar à noite';

  @override
  String get onb2RoutineEnergy => 'Rotina de energia matinal';

  @override
  String get onb2RoutineMoney => 'Registro noturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloco de foco profundo';

  @override
  String get onb2RoutineHabit => 'Rotina diária de referência';

  @override
  String get onb2RoutineBalance => 'Rotina de equilíbrio noturno';

  @override
  String get onb2FirstTouchTitle => 'Um toque para hoje.';

  @override
  String get onb2FirstTouchSub =>
      'Registre sua água — é aqui que seu gêmeo começa a aprender.';

  @override
  String get onb2WaterCup => 'Um copo de água';

  @override
  String get onb2WaterHint => 'Preencha ao beber · meta de 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'A quantidade selecionada é salva ao tocar em Continuar.';

  @override
  String get onb2WaterRecorded =>
      'Esta quantidade já foi registrada. Continuar não vai adicioná-la novamente.';

  @override
  String get onb2DoLater => 'Vou fazer depois';

  @override
  String get onb2NotifTitle => 'Quer um lembrete para sua rotina noturna?';

  @override
  String get onb2NotifSub =>
      'Na voz do seu mentor, no máximo 1 por dia. Desative quando quiser.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Sem spam. Um lembrete gentil, apenas no horário da sua rotina.';

  @override
  String get privacyHookPermissionMicro =>
      'Os lembretes são agendados no dispositivo — nenhuma informação sobre eles sai dele.';

  @override
  String get onb2NotifDecline => 'Agora não';

  @override
  String get onb2NotifAccept => 'Lembrar-me';

  @override
  String get onb2PaywallTitle => 'Um app para as três áreas?';

  @override
  String get onb2PaywallSub =>
      'Saúde, dinheiro e aprendizado em um só lugar. Comece com o plano Grátis e explore as opções Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · adição rápida · resumo semanal · 5 rotinas ativas';

  @override
  String get onb2ProFeatures =>
      'Mais rotinas · IA online opcional quando disponível, com aprovação do texto a cada solicitação · padrões entre áreas · resumos mensais';

  @override
  String get onb2ProFeaturesNoAi =>
      'Mais rotinas · padrões entre áreas · resumos mensais';

  @override
  String get onb2ContinueFree => 'Continuar com Grátis';

  @override
  String get onb2TryPro => 'Explorar Premium';

  @override
  String get todayNowKickerRoutine => 'AGORA · ROTINA';

  @override
  String get todayNowKickerBreak => 'AGORA · RESPIRE';

  @override
  String get todayNowKickerEvening => 'AGORA · FIM DO DIA';

  @override
  String get todayNowMoodSub => 'check-in do meio-dia · 10 segundos';

  @override
  String get todayNowEveningTitle => 'Conte seu dia em 5 minutos.';

  @override
  String get todayNowEveningSub => 'Z-Report · voz ou texto';

  @override
  String get todayNowStartZ => 'Iniciar Z-Report';

  @override
  String get todayNowTomorrow => 'Amanhã';

  @override
  String get todayNowComplete => 'Concluir';

  @override
  String get todayNowSnooze => 'Depois';

  @override
  String get todayNowAllDone =>
      'Tudo pronto por hoje — apenas acompanhe o pulso.';

  @override
  String get todayNowTodayTag => 'hoje';

  @override
  String get todaySectionPulse => 'Pulso das áreas';

  @override
  String get todayArchiveRow => 'Arquivo — dias anteriores';

  @override
  String get pw2Hero => 'Saúde, dinheiro e aprendizado — um só gêmeo.';

  @override
  String get pw2HeroSub =>
      'O plano gratuito continua disponível. O Premium adiciona recursos de análise e conexão.';

  @override
  String get pw2TableTitle => 'Comparação transparente';

  @override
  String get pw2RowDomains => 'Acompanhamento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Adição rápida';

  @override
  String get pw2RowWeekly => 'Resumo semanal';

  @override
  String get pw2RowRoutines => 'Rotinas ativas';

  @override
  String get pw2RowTrackers => 'Medições personalizadas';

  @override
  String get pw2RowAiJournal =>
      'Análise do diário com IA online opcional, quando disponível';

  @override
  String get pw2RowCross => 'Correlações entre áreas';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Resumo mensal';

  @override
  String get pw2RowVoiceZ => 'Z-Report por voz';

  @override
  String get pw2RowAnalytics => 'Análises avançadas';

  @override
  String get pw2RowExport => 'Exportação de dados';

  @override
  String get pw2TrialTitle => 'Teste de 14 dias · o que acontece e quando';

  @override
  String get pw2TrialNoSurprise => 'Sem surpresas. As datas são claras.';

  @override
  String get pw2TrialN1T => 'Hoje · acesso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · todos os recursos Pro';
  }

  @override
  String get pw2TrialN2T => 'Dia 12 · ainda grátis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · faltam 2 dias — cancele quando quiser na loja';
  }

  @override
  String get pw2TrialN3T => 'Dia 14 · começa a cobrança';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · a loja fará a cobrança se você não cancelar';
  }

  @override
  String get pw2TrialCta => 'Experimente grátis por 14 dias';

  @override
  String get pw2OfferConfirmationNote =>
      'Antes da confirmação, a loja mostra o preço, os termos de cobrança e qualquer oferta disponível para você.';

  @override
  String get pw2GoPro => 'Assinar Premium';

  @override
  String get pw2AlreadyPremium => 'Você já é Premium';

  @override
  String get restoreRefusedOtherAccount =>
      'Esta compra pertence a outra conta do LifeOS. Entre nessa conta para usá-la.';

  @override
  String get restoreRefusedSignIn =>
      'Entre na sua conta do LifeOS e restaure novamente.';

  @override
  String get restoreRefusedNotConfirmed =>
      'A loja não confirmou uma compra ativa para esta conta.';

  @override
  String get restoreRefusedUnreachable =>
      'Não foi possível verificar a compra agora. Nada mudou. Tente novamente mais tarde.';

  @override
  String get onb2PlusActive => 'Seu plano Plus está ativo';

  @override
  String get paywallPlusTitle => 'Você tem o plano Plus. Ele inclui:';

  @override
  String get paywallPlusOther =>
      'As outras funções fazem parte do Premium. Para mudar, cancele o Plus na sua loja. Quando ele terminar, você poderá iniciar o Premium aqui.';

  @override
  String get paywallManageSubscription => 'Gerenciar assinatura';

  @override
  String get pw2GoPlus => 'Assinar Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mês · renovação automática · cancele quando quiser';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/ano · renovação automática · cancele quando quiser';
  }

  @override
  String get pw2PeriodMonthly => 'Mensal';

  @override
  String get pw2PeriodYearly => 'Anual';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Economize $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'O teste grátis se aplica aos planos mensais — o plano anual começa imediatamente.';

  @override
  String get pw2NoTrialNote =>
      'Este produto não tem teste grátis — mas o plano Grátis é sempre completo e ilimitado. Experimente-o primeiro, se quiser.';

  @override
  String get pw2StoreFailMsg =>
      'Não foi possível acessar a loja. Os preços não carregaram — verifique sua conexão.';

  @override
  String get pw2CtaWaitsPrice => 'ativa quando o preço carregar';

  @override
  String get pw2FreeWorks =>
      'O plano Grátis funciona de forma completa, para sempre — mesmo se os preços não carregarem.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Seu plano não ativa a sincronização na nuvem. As conexões opcionais são gerenciadas separadamente nas configurações.';

  @override
  String get paywallFreeTierPromise =>
      'O plano gratuito nunca será retirado de você — o que é grátis hoje continua grátis.';

  @override
  String get twinStateEmpty =>
      'Estamos nos conhecendo. Vou melhorar à medida que você me alimentar.';

  @override
  String get twinStateSparse => 'Estou tomando forma — mais alguns dias.';

  @override
  String get twinStateRich =>
      'Agora conheço você bem. Quer perguntar alguma coisa?';

  @override
  String get twinStateDormant =>
      'Estou aqui, posso esperar. Volte quando estiver pronto.';

  @override
  String get twinLabel => 'SEU GÊMEO';

  @override
  String get healthConnectTitle => 'Conecte seus dados de saúde';

  @override
  String healthConnectBody(String source) {
    return 'Leia os passos, sono e treinos que você permitir de $source. Você controla o acesso nas configurações de saúde do dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Solicitação de acesso concluída';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Gerencie o acesso de leitura no Apple Health. O LifeOS não consegue verificar quais tipos de dados você permitiu.';

  @override
  String get healthConnectSyncNow => 'Sincronizar agora';

  @override
  String get healthConnectSyncing => 'Sincronizando…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps passos hoje';
  }

  @override
  String get healthConnectDenied =>
      'Permissão necessária — ative o acesso à saúde nas Configurações.';

  @override
  String get healthPhoneEnough =>
      'Sem dispositivo vestível? O LifeOS funciona plenamente só com seu celular.';

  @override
  String get privacyHook2 =>
      'Acompanhe saúde, hábitos e rotinas em um só lugar. O acesso à saúde e a sincronização na nuvem são opcionais; os recursos disponíveis dependem do dispositivo e das permissões.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Concluído automaticamente a partir dos seus dados de saúde';

  @override
  String get healthCoachEmpty =>
      'Seu coach começa a falar aqui conforme você registra dados.';

  @override
  String get healthReadinessEmptyHint =>
      'Conecte o Apple Health ou adicione um registro — sua pontuação de prontidão e suas métricas serão construídas aqui com seus dados reais.';

  @override
  String get healthEmptyToday =>
      'Nenhum registro hoje. Os registros do dia aparecerão aqui conforme você os adicionar.';

  @override
  String get healthEmptyWorkout => 'Ainda não há treinos registrados.';

  @override
  String get healthEmptyNutrition => 'Ainda não há refeições registradas.';

  @override
  String get healthEmptySleep => 'Ainda não há sono registrado.';

  @override
  String get healthEmptyMedication =>
      'Ainda não há medicamentos ou suplementos registrados.';

  @override
  String get healthEmptyBloodwork =>
      'Ainda não há exames de sangue registrados.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · G $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}min de sono';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Registrar um treino';

  @override
  String get healthHubWorkoutLogSub =>
      'Sessão de força ou cardio com duração e calorias';

  @override
  String get healthHubNutritionLogTitle => 'Registrar uma refeição';

  @override
  String get healthHubNutritionLogSub =>
      'Refeição com calorias e macros — nada é estimado';

  @override
  String get healthEmptyMeasurementHistory =>
      'Ainda não há medições registradas.';

  @override
  String get healthEmptyLogCta => 'Adicionar registro';

  @override
  String get chronicTitle => 'Acompanhamento de condições crônicas';

  @override
  String get chronicIntro =>
      'Para quem acompanha medicamentos, medições ou exames de sangue regularmente — tudo em um só lugar.';

  @override
  String chronicMedsCount(String count) {
    return 'Medicamentos ativos: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Ainda não há medicamentos ativos. Toque para adicionar um.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Última medição: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Ainda não há medições registradas. Toque para adicionar uma.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count painel(is) registrado(s) · último: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Ainda não há exames de sangue registrados. Toque para adicionar seu primeiro painel.';

  @override
  String get healthChronicRowTitle => 'Acompanhamento de condições crônicas';

  @override
  String get healthChronicRowSub =>
      'Acompanhe medicamentos, medições e exames de sangue em um só lugar';

  @override
  String get educationMentorEmpty =>
      'Seu mentor começa a falar aqui conforme você registra seus estudos.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Seu total semanal e o detalhamento diário serão construídos aqui conforme você registrar tempo de estudo.';

  @override
  String get educationEmptyToday => 'Nenhum estudo registrado hoje.';

  @override
  String get educationEmptyCourses => 'Você ainda não adicionou cursos.';

  @override
  String get educationEmptyBooks => 'Você ainda não adicionou livros.';

  @override
  String get educationEmptyPomodoro => 'Ainda não há sessões de Pomodoro.';

  @override
  String get educationEmptyPlan => 'Ainda não há plano semanal.';

  @override
  String get educationEmptyReview =>
      'Uma revisão precisa de pelo menos alguns dias de dados de estudo.';

  @override
  String get educationEmptyAddCta => 'Adicionar tarefa / modelo';

  @override
  String get miscVehicleEmpty =>
      'Você ainda não adicionou um veículo. Adicione um para acompanhar combustível, revisões e custos em um só lugar.';

  @override
  String get miscVehicleEmptyCta => 'Adicionar veículo';

  @override
  String get healthBloodworkEmpty =>
      'Ainda não há exames de sangue adicionados. Ao inserir resultados de painéis, seus marcadores, intervalos de referência e tendências aparecerão aqui.';

  @override
  String get healthVitalsEmptyMessage =>
      'Seus sinais vitais aparecerão aqui ao conectar o Apple Health ou Health Connect, ou conforme você registrar dados.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Ainda não há medidas corporais. Após a primeira medição, suas tendências de peso, cintura, gordura corporal e músculo aparecerão aqui.';

  @override
  String get weeklyEssenceEmpty =>
      'Ainda não há dados suficientes para seu resumo semanal. Conforme você acompanhar humor, foco e hábitos, a essência desta semana aparecerá aqui.';

  @override
  String get weeklyReflectionEmpty =>
      'Ainda não há reflexão. Quando houver registros suficientes no diário, um resumo semanal aparecerá aqui.';

  @override
  String get mealBreakfast => 'Café da manhã';

  @override
  String get mealLunch => 'Almoço';

  @override
  String get mealDinner => 'Jantar';

  @override
  String get mealSnack => 'Lanche';

  @override
  String get mealPreWorkout => 'Pré-treino';

  @override
  String get mealPostWorkout => 'Pós-treino';

  @override
  String get healthLogWorkoutTitle => 'Registrar treino';

  @override
  String get healthLogCardioTitle => 'Registrar cardio';

  @override
  String get healthLogMealTitle => 'Registrar refeição';

  @override
  String get healthLogVitalTitle => 'Registrar medição';

  @override
  String get healthLogSheetSubtitle =>
      'Só o que você inserir será salvo — nada é estimado.';

  @override
  String get healthFieldName => 'Nome (opcional)';

  @override
  String get healthFieldDurationMin => 'Duração (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calorias (kcal)';

  @override
  String get healthFieldActivityName => 'Atividade';

  @override
  String get healthFieldDistanceKm => 'Distância (km, opcional)';

  @override
  String get healthFieldProteinG => 'Proteína (g)';

  @override
  String get healthFieldCarbsG => 'Carboidratos (g)';

  @override
  String get healthFieldFatG => 'Gordura (g)';

  @override
  String get healthFieldValue => 'Valor';

  @override
  String get healthLogSave => 'Salvar';

  @override
  String get healthLogPositiveNumber => 'Insira um número maior que 0';

  @override
  String get healthLogSavedSnack => 'Salvo';

  @override
  String get healthLogFailedSnack =>
      'Não foi possível salvar — nada foi gravado, tente novamente.';

  @override
  String get commonNotSavedSnack =>
      'Não foi possível aplicar — nada mudou. Tente novamente.';

  @override
  String get healthVitalRestingHr => 'Frequência cardíaca em repouso';

  @override
  String get healthVitalSystolic => 'Sistólica';

  @override
  String get healthVitalDiastolic => 'Diastólica';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilidade';

  @override
  String get healthTrainingTypeOther => 'Outro';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sessões · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Todas as medições';

  @override
  String healthBodyCompLatest(String date) {
    return 'Mais recente: $date';
  }

  @override
  String get healthStatWaist => 'Cintura';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refeições',
      one: '1 refeição',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Semana anterior';

  @override
  String get weeklyNextWeek => 'Próxima semana';

  @override
  String get weeklyMetricSleep => 'Média de sono';

  @override
  String get weeklyMetricWater => 'Água';

  @override
  String get weeklyMetricFocus => 'Tempo de foco';

  @override
  String get monthlySummarySection => 'RESUMO DO MÊS';

  @override
  String get weeklyMetricHabits => 'Hábitos';

  @override
  String weeklyValueCompletions(int count) {
    return '$count conclusões';
  }

  @override
  String get weeklyMetricRoutines => 'Conclusão de rotinas';

  @override
  String get weeklyMetricAlignment => 'Alinhamento';

  @override
  String get weeklyMetricJournal => 'Registros do diário';

  @override
  String weeklyValueHours(String hours) {
    return '$hours h';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters L';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '$pct%';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'Das notas entre $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'O simulador de liberdade usa seus dados reais de patrimônio líquido e economia. Adicione seus ativos e sua economia mensal em Finanças para ver aqui quando atingirá a liberdade financeira.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Ainda não há marcos. Edite este projeto para adicionar suas metas.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Ainda não há recursos. Adicione recursos como orçamento e tempo para este projeto.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Prazo: $date';
  }

  @override
  String get alignSuggestPushTask => 'Avance em uma tarefa essencial.';

  @override
  String get alignSuggestFixPhysical => 'Ajuste sua rotina física.';

  @override
  String get alignSuggestControlSpending => 'Controle seus gastos.';

  @override
  String get alignSuggestLogGoals =>
      'Registre algo pelas suas metas de longo prazo.';

  @override
  String get alignSuggestImproveSleep => 'Melhore a qualidade do seu sono.';

  @override
  String get alignSuggestSolidDiscipline => 'Boa disciplina hoje.';

  @override
  String get alignSuggestStartLogging =>
      'Registre uma coisa hoje — sua pontuação começa com o que você realmente registra.';

  @override
  String get alignNoDataYet => 'ainda não há dados';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — fora do rumo · 10 — totalmente alinhado · hoje $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hipertensão';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Condição cardíaca';

  @override
  String get profileChronicThyroid => 'Tireoide';

  @override
  String get profileChronicOther => 'Outro';

  @override
  String get profileFieldSelectPlaceholder => 'Selecionar...';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupLoadingTitle => 'Carregando';

  @override
  String get backupLoadingMessage => 'Preparando ferramentas de backup...';

  @override
  String get backupToolsUnavailable => 'Ferramentas de backup indisponíveis';

  @override
  String get backupSectionBackup => 'Backup';

  @override
  String get backupPartialScopeNotice =>
      'Inclui apenas categorias, registros e planos de medições, registros do diário e registros de exclusão. Bancos de dados dos módulos e outros dados do app não estão incluídos. Este não é um backup completo do LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'O arquivo JSON exportado não é criptografado. Ele é salvo dentro do LifeOS neste dispositivo; esta tela não compartilha arquivos nem os transfere para o iCloud ou Google Drive. Desinstalar o app ou perder o dispositivo pode remover esta cópia.';

  @override
  String get backupExportToFile => 'Exportar backup para arquivo';

  @override
  String backupExportedTo(String path) {
    return 'Exportado para $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Última exportação: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exportado em: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreMode => 'Modo de restauração';

  @override
  String get backupModeReplace => 'Substituir';

  @override
  String get backupFilePickerUnsupported =>
      'Seletor de arquivos ainda não compatível';

  @override
  String get backupChooseFile => 'Escolher arquivo de backup';

  @override
  String get backupPasteFilePath => 'Colar caminho do arquivo';

  @override
  String get backupLoadPreview => 'Carregar prévia';

  @override
  String get backupReplaceWarning =>
      'Substituir sobrescreverá os dados locais.';

  @override
  String get backupRestoreButton => 'Restaurar backup';

  @override
  String get backupPreviewTitle => 'Prévia';

  @override
  String backupPreviewSchema(String version) {
    return 'Esquema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exportado em: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categorias: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Registros: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planos: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Registros do diário: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Inválidos ignorados: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Restaurar backup?';

  @override
  String get backupRestoreDialogBody =>
      'Isso substituirá os dados locais. Verifique se você tem um backup seguro.';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreConfirm => 'Restaurar';

  @override
  String get backupRestoreCompleted => 'Restauração concluída';

  @override
  String get privacyTitle => 'Privacidade e dados';

  @override
  String get privacyYourDataTitle => 'Seus dados';

  @override
  String get privacyYourDataBody1 =>
      'O LifeOS armazena seus dados principalmente no dispositivo.';

  @override
  String get privacyYourDataBody2 =>
      'Registros, categorias, planos e notas são salvos localmente no armazenamento do app.';

  @override
  String get privacyYourDataBody3 =>
      'A sincronização opcional, a IA online, as fontes externas de dados e os relatórios de falhas podem enviar dados aos respectivos provedores conforme suas próprias configurações ou aprovações.';

  @override
  String get privacySyncTitle => 'Sincronização (opcional)';

  @override
  String get privacySyncBody1 =>
      'Se você ativar a sincronização na nuvem em uma conta conectada, as medições e registros compatíveis serão copiados para essa conta.';

  @override
  String get privacySyncBody2 =>
      'A sincronização não é um backup completo. Atualizações ou exclusões podem substituir registros entre dispositivos.';

  @override
  String get privacySyncBody3 =>
      'Você pode usar o LifeOS sem ativar a sincronização.';

  @override
  String get privacyBackupTitle => 'Backup e exportação';

  @override
  String get privacyBackupBody1 =>
      'As ferramentas de backup exportam os dados compatíveis mostrados na tela de backup.';

  @override
  String get privacyBackupBody2 =>
      'A tela de backup mostra o escopo e o local do arquivo salvo. Os arquivos exportados são separados da sincronização na nuvem.';

  @override
  String get privacyBackupBody3 =>
      'Os arquivos exportados podem conter informações sensíveis.';

  @override
  String get privacyLogsTitle => 'Logs e diagnóstico';

  @override
  String get privacyLogsBody1 =>
      'O LifeOS mantém logs técnicos no dispositivo para ajudar a diagnosticar problemas.';

  @override
  String get privacyLogsBody2 =>
      'O detalhamento dos logs locais e o envio de relatórios de falhas são configurações separadas.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Logs de diagnóstico';

  @override
  String get privacyVerbosityQuiet => 'Discreto';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Detalhado';

  @override
  String get privacyVerbosityHelp =>
      'O modo Discreto registra apenas avisos e erros. O modo Detalhado adiciona mais informações para o suporte.';

  @override
  String get privacyCrashReportsTitle => 'Relatórios de falhas';

  @override
  String get privacyCrashReportsBody =>
      'Os relatórios de falhas ficam desativados até você ativá-los explicitamente. Os campos de usuário e e-mail são removidos antes do envio; o contexto técnico do erro pode permanecer. Você pode desativá-los novamente.';

  @override
  String get privacyCrashReportsToggle =>
      'Enviar relatórios de falhas opcionais';

  @override
  String get privacyControlTitle => 'Seu controle';

  @override
  String get privacyControlBody1 => 'Exclua ou arquive dados quando quiser';

  @override
  String get privacyControlBody2 => 'Exporte ou restaure seus dados';

  @override
  String get privacyControlBody3 => 'Desative a sincronização';

  @override
  String get privacyControlBody4 => 'Limpe os logs';

  @override
  String get privacyPolicyTitle => 'Política de Privacidade';

  @override
  String get privacyPolicyButton => 'Ver política de privacidade';

  @override
  String get healthConnectAppleHealthDescription =>
      'Conecte ao Apple Health para sincronização automática de dados';

  @override
  String get healthConnectHealthConnectDescription =>
      'Conecte ao Google Health Connect para sincronização automática de dados';

  @override
  String healthConnectLastSync(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Permissões de dados';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permissão negada para $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Resolução de conflitos de dados';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Quando existem dados manuais e automáticos para a mesma métrica:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferir automáticos (padrão)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Usa dados de dispositivos vestíveis/APIs. Os registros manuais são mantidos como referência.';

  @override
  String get healthConnectPreferManualLabel => 'Preferir manuais';

  @override
  String get healthConnectPreferManualDescription =>
      'Os registros manuais prevalecem sobre os dados automáticos quando ambos existem.';

  @override
  String get healthConnectMetricSteps => 'Passos';

  @override
  String get healthConnectMetricWorkouts => 'Treinos';

  @override
  String get healthConnectMetricActiveMinutes => 'Minutos ativos';

  @override
  String get healthConnectMetricSleepDuration => 'Duração do sono';

  @override
  String get healthConnectMetricSleepStages => 'Fases do sono';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Frequência cardíaca em repouso';

  @override
  String get healthConnectMetricHrv => 'VFC (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Pressão arterial';

  @override
  String get quickAddTitle => 'Adição rápida';

  @override
  String quickAddDateLabel(String date) {
    return 'Data: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Nenhuma categoria fixada';

  @override
  String get quickAddEmptyMessage =>
      'Fixe categorias para usar a Adição rápida.';

  @override
  String get quickAddAddAllFilled => 'Adicionar todos os preenchidos';

  @override
  String get quickAddNothingToAdd => 'Nada para adicionar';

  @override
  String quickAddAddedEntries(int count) {
    return '$count registros adicionados';
  }

  @override
  String get quickAddInvalidNumber => 'Número inválido';

  @override
  String get quickAddNoteTooltip => 'Nota';

  @override
  String get quickAddDone => 'Concluído';

  @override
  String get quickAddTextLabel => 'Texto';

  @override
  String get quickAddValueLabel => 'Valor';

  @override
  String get quickAddNoteLabel => 'Nota';

  @override
  String quickAddAddedSingle(String title) {
    return 'Adicionado: $title';
  }

  @override
  String get quickAddAddButton => 'Adicionar';

  @override
  String get quickAddUndo => 'DESFAZER';

  @override
  String get quickAddUndone => 'Desfeito';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Conforme você registrar mais estudos, seu mentor começará a oferecer sugestões pessoais com base nesses dados.';

  @override
  String get healthScoreEmptyMessage =>
      'Sua pontuação de prontidão é calculada com seus dados reais de saúde. Conecte o Apple Health ou registre sono/atividade/VFC — sua pontuação aparecerá aqui.';

  @override
  String get healthScoreEmptyCta => 'Conectar dados de saúde';

  @override
  String get financeDeleteConfirmTitle => 'Excluir?';

  @override
  String get financeDeleteConfirmBody =>
      'Tem certeza de que deseja excluir este item? Isso não pode ser desfeito.';

  @override
  String get financeDeleteCancel => 'Cancelar';

  @override
  String get financeDeleteConfirm => 'Excluir';

  @override
  String get healthStressHistoryEmpty => 'Ainda não há registros de estresse';

  @override
  String get healthTrainingEmpty =>
      'Ainda não há programas de treino. Adicione o primeiro para começar.';

  @override
  String get healthTrainingNewProgram => 'Novo programa';

  @override
  String get healthTrainingEditProgram => 'Editar programa';

  @override
  String get healthTrainingProgramName => 'Nome do programa';

  @override
  String get healthTrainingTypeStrength => 'Força';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Alongamento';

  @override
  String get healthTrainingTypeSport => 'Esporte';

  @override
  String get healthTrainingWeeklyFrequency => 'Frequência semanal';

  @override
  String get healthTrainingDurationMin => 'Duração (min)';

  @override
  String get healthTrainingIntensityLow => 'Baixo';

  @override
  String get healthTrainingIntensityModerate => 'Moderado';

  @override
  String get healthTrainingIntensityHigh => 'Alto';

  @override
  String get healthTrainingNotes => 'Notas';

  @override
  String get healthTrainingActive => 'Ativo';

  @override
  String get healthTrainingCancel => 'Cancelar';

  @override
  String get healthTrainingSave => 'Salvar';

  @override
  String get healthTrainingUnnamed => 'Sem nome';

  @override
  String get healthTrainingPerWeekShort => 'x/semana';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Ainda não há planos alimentares. Adicione o primeiro para começar.';

  @override
  String get healthNutritionAddPlan => 'Adicionar plano';

  @override
  String get healthNutritionNewPlan => 'Novo plano';

  @override
  String get healthNutritionEditPlan => 'Editar plano';

  @override
  String get healthNutritionPlanName => 'Nome do plano';

  @override
  String get healthNutritionTypeDaily => 'Diário';

  @override
  String get healthNutritionTypeWeekly => 'Semanal';

  @override
  String get healthNutritionTargetCalories => 'Meta de calorias';

  @override
  String get healthNutritionProteinG => 'Proteína (g)';

  @override
  String get healthNutritionCarbsG => 'Carboidratos (g)';

  @override
  String get healthNutritionFatsG => 'Gorduras (g)';

  @override
  String get healthNutritionMealsPerDay => 'Refeições por dia';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count refeições';
  }

  @override
  String get healthNutritionNotes => 'Notas';

  @override
  String get healthNutritionActive => 'Ativo';

  @override
  String get healthNutritionCancel => 'Cancelar';

  @override
  String get healthNutritionSave => 'Salvar';

  @override
  String get healthNutritionUnnamed => 'Sem nome';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Ainda não há medicamentos ou suplementos. Adicione o primeiro para começar.';

  @override
  String get healthMedsAddItem => 'Adicionar medicamento / suplemento';

  @override
  String get healthMedsNewItem => 'Novo item';

  @override
  String get healthMedsEditItem => 'Editar item';

  @override
  String get healthMedsName => 'Nome';

  @override
  String get healthMedsTypeMedication => 'Medicação';

  @override
  String get healthMedsTypeSupplement => 'Suplemento';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Diário';

  @override
  String get healthMedsFrequencyWeekly => 'Semanal';

  @override
  String get healthMedsNotes => 'Notas';

  @override
  String get healthMedsActive => 'Ativo';

  @override
  String get healthMedsCancel => 'Cancelar';

  @override
  String get healthMedsSave => 'Salvar';

  @override
  String get healthMedsUnnamed => 'Sem nome';

  @override
  String get healthRoutineEmpty =>
      'Ainda não há rotinas. Adicione a primeira para começar.';

  @override
  String get healthRoutineAddRoutine => 'Adicionar rotina';

  @override
  String get healthRoutineNewRoutine => 'Nova rotina';

  @override
  String get healthRoutineEditRoutine => 'Editar rotina';

  @override
  String get healthRoutineName => 'Nome da rotina';

  @override
  String get healthRoutineTypeDaily => 'Diário';

  @override
  String get healthRoutineTypeWeekly => 'Semanal';

  @override
  String get healthRoutineCategoryHealth => 'Saúde';

  @override
  String get healthRoutineCategoryMindset => 'Mentalidade';

  @override
  String get healthRoutineCategoryMobility => 'Mobilidade';

  @override
  String get healthRoutineCategoryRecovery => 'Recuperação';

  @override
  String get healthRoutineNotes => 'Notas';

  @override
  String get healthRoutineReminder => 'Lembrete';

  @override
  String get healthRoutineActive => 'Ativo';

  @override
  String get healthRoutineCancel => 'Cancelar';

  @override
  String get healthRoutineSave => 'Salvar';

  @override
  String get healthRoutineUnnamed => 'Sem nome';

  @override
  String get healthRecoveryScreenTitle => 'Central de recuperação';

  @override
  String get healthRecoveryLogTooltip => 'Registrar dados de sono';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Pontuação de sono baseada nas recomendações da AASM. A VFC e a FC em repouso usam tendências pessoais de referência, não limites universais.';

  @override
  String get healthRecoveryEmpty =>
      'Ainda não há dados de recuperação. Registre sono, VFC ou frequência cardíaca para ver suas análises de recuperação.';

  @override
  String get healthRecoveryEmptyCta => 'Registrar dados de sono';

  @override
  String get healthRecoverySleepError => 'Erro ao carregar dados de sono';

  @override
  String get healthRecoverySleepDurationTitle => 'Duração do sono';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Média de 7 dias: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Atende à AASM';

  @override
  String get healthRecoveryBelowAasm => 'Abaixo da AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Déficit de sono (7 dias)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours horas abaixo da meta AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Referência de VFC (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Referência pessoal de 21 dias. Nenhum limite universal aplicado.';

  @override
  String get healthRecoveryRhrTitle =>
      'Referência de frequência cardíaca em repouso';

  @override
  String get healthRecoveryRhrNote =>
      'FC de repouso acima da referência pessoal pode indicar recuperação incompleta.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Atual: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Referência: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Pontuação de prontidão';

  @override
  String get healthStressScreenTitle => 'Estresse e mente';

  @override
  String get healthStressLogTooltip => 'Registrar dados de estresse';

  @override
  String get healthStressPss10Title =>
      'Questionário de estresse percebido PSS-10';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Pontuação mais recente: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Concluída em: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'O PSS-10 mede o estresse percebido relatado pela própria pessoa. Não fornece diagnóstico nem pontos de corte para a pontuação.';

  @override
  String get healthStressDailyLogTitle => 'Registro diário de estresse';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Nesta semana: $count registros, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Registro diário rápido (0-10). Usado quando o PSS-10 está indisponível.';

  @override
  String get healthStressLogToday => 'Registrar estresse de hoje';

  @override
  String get healthStressBreathworkTitle => 'Respiração e meditação';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sessões nesta semana';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modificador comportamental: adiciona até +5 à pontuação de estresse (limite)';

  @override
  String get healthStressMoodTitle => 'Humor e cognição';

  @override
  String get healthStressMoodEmpty =>
      'Nenhum registro de humor neste período. Registre seu humor na tela Hoje.';

  @override
  String get healthStressMoodSummaryTitle => 'Resumo do humor';

  @override
  String healthStressMoodCount(int count) {
    return '$count registros de humor neste período';
  }

  @override
  String get healthStressCorrelationTitle => 'Análises de correlação';

  @override
  String get healthStressCorrelationEmpty =>
      'Correlações entre estresse, sono e VFC aparecerão aqui quando houver dados suficientes.';

  @override
  String get healthStressCorrelationNote =>
      'Correlação não implica causalidade. Estes são apenas padrões observacionais.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Esta pontuação reflete seu estresse percebido no último mês. Não é um diagnóstico clínico. Se você estiver enfrentando estresse significativo, considere conversar com um profissional de saúde.';

  @override
  String get healthPss10Reference =>
      'Referência: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nunca';

  @override
  String get healthPss10OptionAlmostNever => 'Quase nunca';

  @override
  String get healthPss10OptionSometimes => 'Às vezes';

  @override
  String get healthPss10OptionFairlyOften => 'Com certa frequência';

  @override
  String get healthPss10OptionVeryOften => 'Com muita frequência';

  @override
  String get healthPss10Question1 =>
      'No último mês, com que frequência você ficou chateado por algo que aconteceu inesperadamente?';

  @override
  String get healthPss10Question2 =>
      'No último mês, com que frequência você sentiu que não conseguia controlar as coisas importantes da sua vida?';

  @override
  String get healthPss10Question3 =>
      'No último mês, com que frequência você se sentiu nervoso e estressado?';

  @override
  String get healthPss10Question4 =>
      'No último mês, com que frequência você se sentiu confiante na sua capacidade de lidar com seus problemas pessoais?';

  @override
  String get healthPss10Question5 =>
      'No último mês, com que frequência você sentiu que as coisas estavam dando certo para você?';

  @override
  String get healthPss10Question6 =>
      'No último mês, com que frequência você percebeu que não conseguia dar conta de tudo o que tinha de fazer?';

  @override
  String get healthPss10Question7 =>
      'No último mês, com que frequência você conseguiu controlar as irritações da sua vida?';

  @override
  String get healthPss10Question8 =>
      'No último mês, com que frequência você sentiu que estava no controle das coisas?';

  @override
  String get healthPss10Question9 =>
      'No último mês, com que frequência você ficou irritado por coisas que estavam fora do seu controle?';

  @override
  String get healthPss10Question10 =>
      'No último mês, com que frequência você sentiu que as dificuldades se acumulavam tanto que não conseguia superá-las?';

  @override
  String get healthTimelinePreventiveTitle => 'Exames preventivos';

  @override
  String get healthTimelineDueOverdue => 'No prazo / Atrasados';

  @override
  String get healthTimelineUpcoming => 'Próximos';

  @override
  String get healthTimelineHistory => 'Histórico';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Lembretes gerais de conscientização sobre saúde. Consulte seu profissional de saúde para recomendações personalizadas.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matriz de correlação';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'A análise precisa de pelo menos algumas semanas de dados';

  @override
  String get healthAnalyticsPerformanceTitle => 'Análise de desempenho';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Nenhum problema de desempenho detectado';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Detecção de deficiências';

  @override
  String get healthAnalyticsNoDeficiencies => 'Nenhuma deficiência detectada';

  @override
  String get healthAnalyticsInjuryTitle => 'Previsão de lesões';

  @override
  String get healthAnalyticsLoadError => 'Não foi possível carregar os dados';

  @override
  String get healthFitnessLoadError => 'Não foi possível carregar os dados';

  @override
  String get educationAnalyticsEmpty =>
      'Ainda não há atividade de estudo. Suas análises aparecerão aqui após adicionar matérias e registrar sessões.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Nenhum estudo registrado neste período.';

  @override
  String get educationAnalyticsError =>
      'Não foi possível carregar as análises.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'dias';

  @override
  String get trackersTitle => 'Medições';

  @override
  String get trackersAddTooltip => 'Adicionar medição';

  @override
  String get trackersSegmentActive => 'Ativo';

  @override
  String get trackersSegmentArchived => 'Arquivados';

  @override
  String get trackersEmptyActive => 'Ainda não há medições.';

  @override
  String get trackersEmptyArchived => 'Nenhuma medição arquivada.';

  @override
  String get trackersMenuEdit => 'Editar';

  @override
  String get trackersMenuPin => 'Fixar';

  @override
  String get trackersMenuUnpin => 'Desafixar';

  @override
  String get trackersMenuMoveUp => 'Mover fixado para cima';

  @override
  String get trackersMenuMoveDown => 'Mover fixado para baixo';

  @override
  String get trackersMenuArchive => 'Arquivo';

  @override
  String get trackersMenuUnarchive => 'Desarquivar';

  @override
  String get trackersMaxPinned => 'Máximo de 6 fixados';

  @override
  String get trackersInvalidTarget => 'Valor da meta inválido';

  @override
  String get trackersSheetNewTitle => 'Nova medição';

  @override
  String get trackersSheetEditTitle => 'Editar medição';

  @override
  String get trackersFieldTitle => 'Título';

  @override
  String get trackersFieldValueType => 'Tipo de valor';

  @override
  String get trackersFieldUnit => 'Unidade (opcional)';

  @override
  String get trackersFieldEnableTarget => 'Ativar meta';

  @override
  String get trackersFieldTargetValue => 'Valor da meta';

  @override
  String get trackersFieldTargetDirection => 'Direção da meta';

  @override
  String get trackersFieldAggregation => 'Agregação';

  @override
  String get trackersFieldScaleMin => 'Mínimo da escala';

  @override
  String get trackersFieldScaleMax => 'Máximo da escala';

  @override
  String get trackersFieldIcon => 'Ícone';

  @override
  String get trackersFieldColor => 'Cor';

  @override
  String get trackersDirectionAtLeast => 'Pelo menos';

  @override
  String get trackersDirectionAtMost => 'No máximo';

  @override
  String get trackersDirectionExact => 'Exato';

  @override
  String get trackersAggregationSum => 'Soma';

  @override
  String get trackersAggregationAverage => 'Média';

  @override
  String get trackersAggregationLast => 'Último';

  @override
  String get trackersButtonCancel => 'Cancelar';

  @override
  String get trackersButtonSave => 'Salvar';

  @override
  String get trackersTypeBoolean => 'Booleano';

  @override
  String get trackersTypeText => 'Texto';

  @override
  String get trackersTypeScale => 'Escala';

  @override
  String get trackersTypeNumeric => 'Numérico';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get trackersIconFitness => 'Condicionamento';

  @override
  String get trackersIconFood => 'Alimentação';

  @override
  String get trackersIconMoney => 'Dinheiro';

  @override
  String get trackersIconRead => 'Ler';

  @override
  String get trackersIconMood => 'Humor';

  @override
  String get trackersIconWater => 'Água';

  @override
  String get trackersIconSleep => 'Sono';

  @override
  String get trackersIconCheck => 'Marcação';

  @override
  String get trackersIconStar => 'Estrela';

  @override
  String get trackersColorDefault => 'Padrão';

  @override
  String get trackersColorBlue => 'Azul';

  @override
  String get trackersColorGreen => 'Verde';

  @override
  String get trackersColorOrange => 'Laranja';

  @override
  String get trackersColorPurple => 'Roxo';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Vermelho';

  @override
  String get trackersColorTeal => 'Verde-azulado';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Registros excluídos';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Nenhum registro excluído para restaurar.';

  @override
  String get trackerDetailRestoreEntry => 'Restaurar';

  @override
  String get trackerDetailRestoreExplanation =>
      'A restauração devolve o mesmo valor, data e nota a esta medição.';

  @override
  String get trackerDetailTitle => 'Medição';

  @override
  String get trackerDetailNotFound => 'Medição não encontrada';

  @override
  String get trackerDetailAddEntryTooltip => 'Adicionar registro';

  @override
  String get trackerDetailEmptyEntries => 'Ainda não há registros.';

  @override
  String get trackerDetailMenuEdit => 'Editar';

  @override
  String get trackerDetailMenuDelete => 'Excluir';

  @override
  String get trackerDetailDeleteDialogTitle => 'Excluir registro?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Isso removerá o registro da sua medição.';

  @override
  String get trackerDetailButtonCancel => 'Cancelar';

  @override
  String get trackerDetailButtonDelete => 'Excluir';

  @override
  String get trackerDetailButtonSave => 'Salvar';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Novo registro';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Editar registro';

  @override
  String get trackerDetailPickDate => 'Escolher data';

  @override
  String get trackerDetailPickTime => 'Escolher horário';

  @override
  String get trackerDetailEntryDone => 'Concluído';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Valor ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Texto';

  @override
  String get trackerDetailEntryFieldValue => 'Valor';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Valor ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Nota (opcional)';

  @override
  String get trackerDetailValueDone => 'Concluído';

  @override
  String get trackerDetailValueNotDone => 'Não feito';

  @override
  String get trackerDetailValueText => 'Texto';

  @override
  String get trackerDetailTypeBoolean => 'Booleano';

  @override
  String get trackerDetailTypeText => 'Texto';

  @override
  String get trackerDetailTypeScale => 'Escala';

  @override
  String get trackerDetailTypeNumeric => 'Numérico';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get archiveTitle => 'Central de arquivo';

  @override
  String get archiveActionCancel => 'Cancelar';

  @override
  String get archiveActionSelect => 'Selecionar';

  @override
  String get archiveSearchLabel => 'Buscar categorias arquivadas';

  @override
  String get archiveEmptyTitle => 'Nenhuma categoria arquivada';

  @override
  String get archiveEmptyMessage => 'As categorias arquivadas aparecerão aqui.';

  @override
  String archiveArchivedOn(String date) {
    return 'Arquivada em $date';
  }

  @override
  String get archiveMenuUnarchive => 'Desarquivar';

  @override
  String get archiveMenuDeletePermanently => 'Excluir permanentemente';

  @override
  String archiveSelectedCount(int count) {
    return 'Selecionados: $count';
  }

  @override
  String get archiveBulkDelete => 'Excluir';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Desarquivar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Desarquivar \"$title\"?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Desarquivar categorias selecionadas?';

  @override
  String get archiveDialogCancel => 'Cancelar';

  @override
  String get archiveDialogUnarchive => 'Desarquivar';

  @override
  String get archiveDialogDeletePermanently => 'Excluir permanentemente';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Excluir \"$title\" permanentemente?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Esta ação não pode ser desfeita. Esta medição, seus registros e planos serão excluídos. A exclusão na nuvem exige conexão e permanecerá pendente até ser confirmada.';

  @override
  String archiveDeleteManyTitle(int count) {
    return 'Excluir $count categorias permanentemente?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Esta ação não pode ser desfeita. Estas medições, seus registros e planos serão excluídos. A exclusão na nuvem exige conexão e permanecerá pendente até ser confirmada.';

  @override
  String get archiveRemotePending =>
      'A exclusão na nuvem ainda não foi confirmada. Conecte-se à internet e tente novamente.';

  @override
  String get archiveDeletedLocally =>
      'Excluído deste dispositivo. A exclusão na nuvem está pendente.';

  @override
  String get archiveRemoteConfirmed => 'Exclusão na nuvem confirmada.';

  @override
  String get archiveSelectionChanged =>
      'O arquivo mudou. Revise sua seleção e tente novamente.';

  @override
  String get archiveSnackRestored => 'Restaurado';

  @override
  String get archiveSnackDeleted => 'Excluído permanentemente';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categorias excluídas permanentemente';
  }

  @override
  String get archiveDateToday => 'hoje';

  @override
  String get archiveDateYesterday => 'ontem';

  @override
  String archiveDateDaysAgo(int count) {
    return 'há $count dias';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'em $day/$month/$year';
  }

  @override
  String get exportTitle => 'Exportar';

  @override
  String get exportSectionFormat => 'Formato';

  @override
  String get exportSectionCategory => 'Categoria';

  @override
  String get exportSectionDateRange => 'Intervalo de datas';

  @override
  String get exportSectionPreview => 'Prévia';

  @override
  String get exportAllCategories => 'Todas as categorias';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (arquivada)';
  }

  @override
  String get exportFieldCategory => 'Categoria';

  @override
  String get exportIncludeArchived => 'Incluir categorias arquivadas';

  @override
  String get exportRangeCustom => 'Personalizado';

  @override
  String exportPreviewWillExport(int count) {
    return 'Serão exportados: $count registros';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Inválidos ignorados: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Período: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Categoria: $label';
  }

  @override
  String get exportButtonExport => 'Exportar para arquivo';

  @override
  String get exportButtonExporting => 'Exportando...';

  @override
  String get exportLastPathTitle => 'Caminho da última exportação';

  @override
  String get exportCopyPath => 'Copiar caminho';

  @override
  String get exportSnackPathCopied => 'Caminho copiado';

  @override
  String get exportErrorTitle => 'Falha na exportação';

  @override
  String get exportSnackFailed => 'Falha na exportação';

  @override
  String get exportSnackDone => 'Exportado';

  @override
  String get searchTitle => 'Buscar';

  @override
  String searchTabEntries(int count) {
    return 'Registros ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categorias ($count)';
  }

  @override
  String get searchLoadingTitle => 'Carregando';

  @override
  String get searchLoadingMessage => 'Preparando busca…';

  @override
  String get searchTypeToSearchTitle => 'Digite para buscar';

  @override
  String get searchEntriesHint =>
      'Busque registros por nota, valor ou categoria.';

  @override
  String get searchCategoriesHint => 'Busque categorias pelo título.';

  @override
  String get searchNoResultsTitle => 'Nenhum resultado';

  @override
  String get searchNoResultsMessage => 'Tente outra busca.';

  @override
  String searchShowingLatest(int count) {
    return 'Mostrando os $count mais recentes (refine para ver mais)';
  }

  @override
  String get searchFieldLabel => 'Buscar';

  @override
  String get searchFilterAll => 'Todos';

  @override
  String get searchFilterCustom => 'Personalizado';

  @override
  String get searchIncludeArchived => 'Incluir arquivados';

  @override
  String get searchFieldCategory => 'Categoria';

  @override
  String get searchAllCategories => 'Todas as categorias';

  @override
  String get searchCategoryArchived => 'Arquivados';

  @override
  String get searchCategoryActive => 'Ativo';

  @override
  String get searchErrorTitle => 'Falha ao carregar a busca';

  @override
  String get healthLogsTitle => 'Logs de integridade';

  @override
  String get healthLogsLoadingTitle => 'Carregando logs';

  @override
  String get healthLogsLoadingMessage =>
      'Buscando logs recentes de integridade...';

  @override
  String get healthLogsErrorTitle => 'Falha ao carregar logs';

  @override
  String get healthLogsRetry => 'Tentar novamente';

  @override
  String get healthLogsFilterAll => 'Todos';

  @override
  String get healthLogsFilterError => 'Erro';

  @override
  String get healthLogsFilterWarn => 'Aviso';

  @override
  String get healthLogsFilterInfo => 'Informação';

  @override
  String get healthLogsCopy => 'Copiar';

  @override
  String get healthLogsExport => 'Exportar';

  @override
  String get healthLogsClear => 'Limpar';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Mostrando os $count mais recentes';
  }

  @override
  String get healthLogsEmptyTitle => 'Ainda não há logs';

  @override
  String get healthLogsEmptyMessage =>
      'Os logs de integridade aparecerão aqui.';

  @override
  String get healthLogsEmptyFilterTitle => 'Nenhum log para este filtro';

  @override
  String get healthLogsEmptyFilterMessage => 'Tente outro filtro.';

  @override
  String get healthLogsSnackCopied => 'Copiado';

  @override
  String get healthLogsExportUnsupported => 'Exportação ainda não compatível';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exportado para $path';
  }

  @override
  String get healthLogsExportFailed => 'Falha na exportação';

  @override
  String get healthLogsClearDialogTitle =>
      'Limpar todos os logs de integridade?';

  @override
  String get healthLogsClearDialogBody =>
      'Isso removerá permanentemente todos os logs.';

  @override
  String get healthLogsDialogCancel => 'Cancelar';

  @override
  String get healthLogsDialogClear => 'Limpar';

  @override
  String get healthLogsSnackCleared => 'Logs limpos';

  @override
  String get calendarTitle => 'Arquivo';

  @override
  String get calendarEmptyDay => 'Nenhum registro neste dia.';

  @override
  String get calendarUnknownLabel => 'Desconhecido';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensal • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Anterior';

  @override
  String get monthlyNextTooltip => 'Avançar';

  @override
  String monthlyBestStreak(int count) {
    return 'Melhor sequência: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Seg';

  @override
  String get monthlyWeekdayTue => 'Ter';

  @override
  String get monthlyWeekdayWed => 'Qua';

  @override
  String get monthlyWeekdayThu => 'Qui';

  @override
  String get monthlyWeekdayFri => 'Sex';

  @override
  String get monthlyWeekdaySat => 'Sáb';

  @override
  String get monthlyWeekdaySun => 'Dom';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Concluídos: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count marcadores';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours horas';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks semanas';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days dias / semana';
  }

  @override
  String get templatesMetaFastCycle => 'Ciclo rápido';

  @override
  String get templatesMetaSustainable => 'Sustentável';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g de carboidratos';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Diário';

  @override
  String get templatesDomainBloodwork => 'Sangue';

  @override
  String get templatesDomainBreathing => 'Respiração';

  @override
  String get templatesDomainRoutine => 'Rotina';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Treino';

  @override
  String get templatesDomainSleep => 'Sono';

  @override
  String get templatesBreathingBoxTitle => 'Respiração quadrada';

  @override
  String get templatesBreathingBoxTagline => 'Equilíbrio e foco';

  @override
  String get templatesBreathing478Title => 'Técnica 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calma antes de dormir';

  @override
  String get templatesBreathingCoherentTitle => 'Respiração coerente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilidade da frequência cardíaca';

  @override
  String get templatesBreathingTriangleTitle => 'Respiração triangular';

  @override
  String get templatesBreathingTriangleTagline => 'Um começo simples';

  @override
  String get templatesBreathingExtendedTitle => 'Expiração prolongada';

  @override
  String get templatesBreathingExtendedTagline => 'Ativação parassimpática';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energia e resiliência';

  @override
  String get templatesRoutineMorningTitle => 'Rotina matinal';

  @override
  String get templatesRoutineMorningTagline => 'Início de um dia ideal';

  @override
  String get templatesRoutineEveningTitle => 'Rotina noturna';

  @override
  String get templatesRoutineEveningTagline => 'Descansar e preparar';

  @override
  String get templatesRoutineDeepWorkTitle => 'Bloco de trabalho profundo';

  @override
  String get templatesRoutineDeepWorkTagline => 'Sessão de foco de 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta mediterrânea';

  @override
  String get templatesDietMediterraneanTagline => 'Equilíbrio de longo prazo';

  @override
  String get templatesDietLowCarbTitle => 'Baixo em carboidratos';

  @override
  String get templatesDietLowCarbTagline => 'Controle da glicemia';

  @override
  String get templatesDietFasting168Title => 'Jejum intermitente 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flexibilidade metabólica';

  @override
  String get templatesWorkoutPplTitle => 'Empurrar / Puxar / Pernas';

  @override
  String get templatesWorkoutPplTagline => 'Hipertrofia clássica';

  @override
  String get templatesWorkoutFullBodyTitle => 'Corpo inteiro';

  @override
  String get templatesWorkoutFullBodyTagline => 'Nível iniciante';

  @override
  String get templatesWorkoutZone2Title => 'Cardio na zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacidade mitocondrial';

  @override
  String get templatesSleepHygieneTitle => 'Protocolo de higiene do sono';

  @override
  String get templatesSleepHygieneTagline => 'Reajuste circadiano';

  @override
  String get templatesSleepBlueLightTitle => 'Dieta de luz azul';

  @override
  String get templatesSleepBlueLightTagline => 'Proteção da melatonina';

  @override
  String get todayMoodTrendEmpty =>
      'Ainda não há registros de humor. Comece registrando hoje.';

  @override
  String get todayMoodSaveError => 'Não foi possível salvar. Tente novamente.';

  @override
  String get todayMoodEmotionHappy => 'Feliz';

  @override
  String get todayMoodEmotionPeaceful => 'Em paz';

  @override
  String get todayMoodEmotionMotivated => 'Motivado';

  @override
  String get todayMoodEmotionWorried => 'Preocupado';

  @override
  String get todayMoodEmotionStressed => 'Estressado';

  @override
  String get todayMoodEmotionTired => 'Cansado';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'Com raiva';

  @override
  String get todayMoodEmotionFocused => 'Concentrado';

  @override
  String get todayMoodEmotionJoyful => 'Alegre';

  @override
  String get todayMoodEmotionGrateful => 'Grato';

  @override
  String get todayMoodEmotionAnxious => 'Ansioso';

  @override
  String get todayMoodTriggerWork => 'Trabalho';

  @override
  String get todayMoodTriggerFamily => 'Família';

  @override
  String get todayMoodTriggerHealth => 'Saúde';

  @override
  String get todayMoodTriggerMoney => 'Dinheiro';

  @override
  String get todayMoodTriggerRelationship => 'Relacionamento';

  @override
  String get todayMoodTriggerSleep => 'Sono';

  @override
  String get todayMoodTriggerOther => 'Outro';

  @override
  String get lifeMeditationOutlineNote =>
      'Este é um roteiro de programa — siga os passos acima no seu próprio ritmo.';

  @override
  String get financePortfolioEmptyTitle => 'Você ainda não adicionou ativos.';

  @override
  String get financePortfolioEmptyBody =>
      'Insira o valor atual dos seus ativos; seu patrimônio líquido e sua alocação aparecerão aqui.';

  @override
  String get financePortfolioAddAssetButton => 'Adicionar ativo';

  @override
  String get financePortfolioFormAddTitle => 'Adicionar ativo';

  @override
  String get financePortfolioFormEditTitle => 'Editar ativo';

  @override
  String get financePortfolioFieldName => 'Nome do ativo';

  @override
  String get financePortfolioFieldType => 'Tipo (ex.: dinheiro, ouro, fundo)';

  @override
  String get financePortfolioFieldValue => 'Valor atual';

  @override
  String get financeFormSaveButton => 'Salvar';

  @override
  String get financeFormDeleteButton => 'Excluir';

  @override
  String get financeAssetTypeOther => 'outro';

  @override
  String get financeBudgetEmptyTitle => 'Você ainda não adicionou orçamentos.';

  @override
  String get financeBudgetEmptyBody =>
      'Defina um limite mensal por categoria; seus gastos são calculados automaticamente a partir de transações reais.';

  @override
  String get financeBudgetAddButton => 'Adicionar orçamento';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total de orçamento';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% utilizado';
  }

  @override
  String get financeBudgetFormAddTitle => 'Adicionar orçamento';

  @override
  String get financeBudgetFormEditTitle => 'Editar orçamento';

  @override
  String get financeBudgetFieldCategory => 'Categoria';

  @override
  String get financeBudgetFieldLimit => 'Limite mensal';

  @override
  String get financeGoalsEmptyTitle => 'Você ainda não adicionou metas.';

  @override
  String get financeGoalsEmptyBody =>
      'Defina uma meta de economia; acompanharemos seu progresso e a previsão de conclusão.';

  @override
  String get financeGoalsAddButton => 'Adicionar meta';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count metas ativas · média';
  }

  @override
  String get financeGoalsEtaCompleted => 'concluído';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months meses · $amount/mês';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'sem contribuição mensal definida';

  @override
  String get financeGoalsFormAddTitle => 'Adicionar meta';

  @override
  String get financeGoalsFormEditTitle => 'Editar meta';

  @override
  String get financeGoalsFieldName => 'Nome da meta';

  @override
  String get financeGoalsFieldTarget => 'Valor desejado';

  @override
  String get financeGoalsFieldCurrent => 'Valor atual';

  @override
  String get financeGoalsFieldMonthly => 'Contribuição mensal';

  @override
  String get financeSubsEmptyTitle => 'Você ainda não adicionou assinaturas.';

  @override
  String get financeSubsEmptyBody =>
      'Adicione suas assinaturas ativas; veja seu custo mensal total em um só lugar.';

  @override
  String get financeSubsAddSubscriptionButton => 'Adicionar assinatura';

  @override
  String financeSubsActiveCount(int count) {
    return '$count assinaturas ativas';
  }

  @override
  String get financeSubsPerMonth => '/ mês';

  @override
  String get financeSubsPerYear => '/ ano';

  @override
  String get financeSubsFormAddTitle => 'Adicionar assinatura';

  @override
  String get financeSubsFormEditTitle => 'Editar assinatura';

  @override
  String get financeSubsFieldName => 'Nome';

  @override
  String get financeSubsFieldAmount => 'Valor';

  @override
  String get financeSubsFieldCategory => 'Categoria (ex.: lazer)';

  @override
  String get financeSubsPeriodMonthly => 'Mensal';

  @override
  String get financeSubsPeriodYearly => 'Anual';

  @override
  String get diagnosticsTopBarLabel => 'Configurações · Diagnóstico';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsIntro =>
      'Este arquivo contém informações técnicas e logs recentes; ele é usado para solucionar problemas.';

  @override
  String get diagnosticsGenerating => 'Gerando...';

  @override
  String get diagnosticsGenerateExport => 'Gerar e exportar';

  @override
  String get diagnosticsExportFailed => 'Falha na exportação';

  @override
  String get diagnosticsExportSuccess => 'Diagnóstico exportado';

  @override
  String get diagnosticsLastGenerated => 'Última geração';

  @override
  String get diagnosticsCopyPath => 'Copiar caminho';

  @override
  String get diagnosticsPathCopied => 'Caminho copiado';

  @override
  String get aiJournalTitle => 'Registro rápido';

  @override
  String get aiJournalInstruction =>
      'Conte o que fez hoje e eu registro para você.';

  @override
  String get aiJournalHint =>
      'Ex.: \"Treinei por 45 min, comi salada de frango ~500 cal, bebi 2 L de água, estudei matemática por 30 min\"';

  @override
  String get aiJournalSubmitButton => 'Analisar e registrar';

  @override
  String get aiJournalStatusAnalyzing => 'Analisando…';

  @override
  String get aiJournalStatusApplying => 'Aplicando…';

  @override
  String get aiJournalStatusCancelled => 'Cancelado.';

  @override
  String get aiJournalNothingApplied =>
      'Não foi possível salvar nada — seu texto continua aqui. Tente novamente ou registre manualmente.';

  @override
  String aiJournalStatusApplied(int count) {
    return '$count ações aplicadas';
  }

  @override
  String get aiJournalCloudDisabled =>
      'A IA não está ativada. Seu texto foi mantido; o registro manual continua disponível.';

  @override
  String get healthNoTrainingYet =>
      'Ainda não há treinos registrados. Use o botão de adicionar para registrar sua primeira sessão.';

  @override
  String get healthNoBodyDataYet =>
      'Ainda não há dados de composição corporal.';

  @override
  String get healthNoNutritionYet =>
      'Ainda não há nutrição registrada. Use o botão de adicionar para registrar sua primeira refeição.';

  @override
  String get healthNoMealsLogged => 'Nenhuma refeição registrada hoje.';

  @override
  String get healthBiologyTopBarLabel => 'Saúde · Biologia';

  @override
  String get healthNoVitalsYet =>
      'Ainda não há medições de sinais vitais. Use o botão de adicionar para registrar sua primeira leitura.';

  @override
  String get healthNoBloodPanelYet =>
      'Ainda não há painel sanguíneo registrado.';

  @override
  String get healthNoNutrientPanelYet =>
      'Ainda não há painel de nutrientes registrado.';

  @override
  String get healthSupplementStackTitle => 'Suplementos de hoje';

  @override
  String get archivedCatsTitle => 'Categorias arquivadas';

  @override
  String get archivedCatsEmptyTitle => 'Nenhum título arquivado';

  @override
  String get archivedCatsEmptyMessage =>
      'Arquive uma categoria para vê-la aqui.';

  @override
  String get archivedCatsErrorTitle =>
      'Falha ao carregar categorias arquivadas';

  @override
  String get archivedCatsErrorMessage => 'Tente novamente.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unidade: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Desarquivar';

  @override
  String get archivedCatsUnarchivedSnack => 'Categoria desarquivada';

  @override
  String get archivedCatsActionFailedSnack => 'Falha na ação';

  @override
  String get archivedCatsTypeBoolean => 'Booleano';

  @override
  String get archivedCatsTypeText => 'Texto';

  @override
  String get archivedCatsTypeScale => 'Escala';

  @override
  String get archivedCatsTypeNumeric => 'Numérico';

  @override
  String get sysRecoverySecurityWarning => 'AVISO DE SEGURANÇA';

  @override
  String get sysRecoveryDbFailed => 'Não foi possível abrir o banco de dados.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'O app não consegue acessar a chave de segurança dos seus dados agora. Tente novamente quando o armazenamento seguro estiver disponível ou contate o suporte. Redefinir os dados locais não restaurará o acesso à chave.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Seus dados ainda estão neste celular. Libere espaço ou aguarde um momento e tente de novo. Se o problema continuar, contate o suporte.';

  @override
  String get sysRecoveryResetUnfinished =>
      'A redefinição não terminou. Alguns dados talvez já tenham sido apagados. Se você continuar, o restante será apagado.';

  @override
  String get sysRecoveryFaultPersists =>
      'O app não conseguiu abrir seus dados em várias inicializações. Os dados ainda estão neste celular. Primeiro reinicie o celular, atualize o app e tente de novo. Se não resolver, contate o suporte ou redefina e comece do zero.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Seus dados ainda estão neste celular, mas a chave de segurança deles não veio junto quando o celular foi copiado ou trocado.\n\nNo celular antigo, atualize o app e crie um arquivo de transferência com “$feature” em Configurações. Ou configure este celular novamente a partir de um backup criptografado do computador.\n\nSe você não tem mais o celular antigo, estes dados não podem ser abertos. Você pode redefinir e começar do zero.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Seus dados ainda estão neste celular, mas a chave de segurança deles não veio junto quando o celular foi copiado ou trocado.\n\nNo celular antigo, atualize o app e crie um arquivo de transferência com “$feature” em Configurações.\n\nSe você não tem mais o celular antigo, estes dados não podem ser abertos. Você pode redefinir e começar do zero.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Redefinir apaga permanentemente os dados deste telefone. Não é possível desfazer.';

  @override
  String get sysRecoveryRetry => 'Tentar de novo';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Redefinir dados locais (destrutivo)';

  @override
  String get sysRecoveryResetTitle => 'Redefinir todos os dados locais?';

  @override
  String get sysRecoveryResetWarning =>
      'Isso excluirá PERMANENTEMENTE todos os seus dados locais de saúde, finanças e vida pessoal.';

  @override
  String get sysRecoveryResetIrreversible => 'Esta ação não pode ser desfeita.';

  @override
  String get sysRecoveryCancel => 'Cancelar';

  @override
  String get sysRecoveryResetEverything => 'REDEFINIR TUDO';

  @override
  String get sysRecoveryConfirmTitle => 'Confirmar redefinição';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Digite \"$token\" para confirmar:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirmar';

  @override
  String get safeRecoveryCriticalError => 'ERRO CRÍTICO';

  @override
  String get safeRecoveryHeadline => 'Algo deu errado.';

  @override
  String get safeRecoveryQuote =>
      '\"O LifeOS não pode continuar com segurança. Tente reiniciar o app.\"';

  @override
  String get safeRecoveryRestart => 'Reiniciar o app';

  @override
  String get safeRecoveryResetLocal => 'Redefinir dados locais';

  @override
  String get safeRecoveryResetDialogTitle => 'Redefinir dados?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Todos os dados locais serão excluídos. Esta ação não pode ser desfeita.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancelar';

  @override
  String get safeRecoveryResetDialogConfirm => 'Redefinir';

  @override
  String get backFabLabel => 'Voltar';

  @override
  String get dosedTagAdd => 'Adicionar';

  @override
  String get aiConfirmReviewTitle => 'Revisar resultados da IA';

  @override
  String get aiConfirmActionsTitle => 'Confirmar ações';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confiança: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancelar';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count ações',
      one: 'Aplicar $count ação',
      zero: 'Aplicar ação',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Ainda não há metas ativas. Crie sua primeira meta acima.';

  @override
  String get educationPomodoroFocusTip =>
      'Proteja seu período de foco — enfrente a tarefa mais difícil nesta sessão e deixe as distrações para depois.';

  @override
  String get educationPomodoroFocusLabel => 'Sessão de foco';

  @override
  String get educationPomodoroBreakLabel => 'Pausa';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Nenhum registro de estudo hoje.';

  @override
  String get educationPomodoroCourseLabel => 'MATÉRIA';

  @override
  String get educationPomodoroCoursePick => 'Escolha uma matéria';

  @override
  String get educationPomodoroNoCourses =>
      'Adicione uma matéria primeiro para que seu tempo de foco seja salvo e apareça nas análises.';

  @override
  String get educationPomodoroAddCourse => 'Adicionar matéria';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível salvar $count blocos de foco concluídos.',
      one: 'Não foi possível salvar 1 bloco de foco concluído.',
      zero: 'Nenhum bloco de foco concluído ficou sem salvar.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Salvo hoje';

  @override
  String get educationPomodoroStatusDone => 'concluído';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Ideal – Pronto';

  @override
  String get stressLevelLow => 'Baixo estresse';

  @override
  String get stressLevelModerate => 'Carga moderada';

  @override
  String get stressLevelHigh => 'Alta sobrecarga';

  @override
  String get stressLevelOverreached => 'Sobrecarga excessiva';

  @override
  String get stressFactorHrv => 'VFC (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC em repouso';

  @override
  String get stressFactorSleepDebt => 'Déficit de sono';

  @override
  String get stressFactorTrainingLoad => 'Carga de treino';

  @override
  String get stressFactorNasaTlx => 'Subjetivo (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Pronto';

  @override
  String get recoveryLevelModerate => 'Moderado';

  @override
  String get recoveryLevelFatigued => 'Fatigado';

  @override
  String get recoveryLevelRest => 'Descanso';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'VFC abaixo da referência, considere um dia leve';

  @override
  String get recoveryRecHrvSuppressed =>
      'VFC significativamente reduzida, priorize o descanso';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC em repouso elevada em $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Apenas ${hours}h de sono na última noite';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Déficit acumulado de sono de ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Carga recente de treino alta, monitore a recuperação';

  @override
  String get recoveryRecGood => 'A recuperação parece boa, pronto para treinar';

  @override
  String get financeTodayNoTransactions => 'Nenhuma transação hoje.';

  @override
  String get categoriesHeading => 'Categorias';

  @override
  String get brainMoodSaveFailed => 'Não foi possível salvar. Tente novamente.';

  @override
  String get brainMoodScaleVeryBad => 'muito mal';

  @override
  String get brainMoodScaleBad => 'mal';

  @override
  String get brainMoodScaleOkay => 'razoável';

  @override
  String get brainMoodScaleGood => 'bem';

  @override
  String get brainMoodScaleVeryGood => 'muito bem';

  @override
  String get brainEnergyScaleVeryLow => 'muito baixo';

  @override
  String get brainEnergyScaleLow => 'baixo';

  @override
  String get brainEnergyScaleMedium => 'médio';

  @override
  String get brainEnergyScaleHigh => 'alto';

  @override
  String get brainEnergyScaleVeryHigh => 'muito alto';

  @override
  String get brainCycleSaveFailed =>
      'Não foi possível salvar. Tente novamente.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Início do ciclo. Respeite seu espaço.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'A energia aumenta. Um bom momento para coisas novas.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Período de pico de energia.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Uma fase de desaceleração. Priorize o descanso.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Folicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulação';

  @override
  String get brainCyclePhaseLuteal => 'Lútea';

  @override
  String get onboardingRecoAddFailed =>
      'Não foi possível adicionar. Tente novamente.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count rotinas + 1 programa adicionados';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count rotinas adicionadas';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reajuste de sono de 7 dias';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Reinício matinal de 21 dias';

  @override
  String get onboardingRecoProgramHabit66 => 'Novo hábito de 66 dias';

  @override
  String get todayHydrationAddButton => 'Adicionar';

  @override
  String get healthInsightSleepDebtTitle => 'Déficit acumulado de sono';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Déficit de $hours horas de sono detectado na última semana. A AASM recomenda 7 ou mais horas/noite.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Busque dormir 30-60 minutos a mais nas próximas noites';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Mantenha horários de sono consistentes';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limite as telas 1 hora antes de dormir';

  @override
  String get healthInsightLoadSpikeTitle => 'Pico de carga de treino';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'A carga semanal de treino aumentou $percent% em relação à semana passada. Aumentos rápidos podem elevar o risco de lesão.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Considere uma sessão mais leve ou um dia de recuperação ativa';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Observe fadiga incomum ou desconforto nas articulações';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Aumente a carga de treino gradualmente em 10-15% por semana';

  @override
  String get healthInsightStressHighTitle => 'Estresse elevado detectado';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Sua pontuação de estresse é $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Experimente um exercício de respiração de 5 minutos';

  @override
  String get healthInsightStressHighStep2 =>
      'Faça uma caminhada curta ao ar livre, se possível';

  @override
  String get healthInsightStressHighStep3 =>
      'Considere registrar a causa do estresse para tomar consciência';

  @override
  String get healthInsightNutritionTitle => 'Nutrição fora da meta';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Sua pontuação de adesão nutricional é $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Revise suas metas de calorias e macros';

  @override
  String get healthInsightNutritionStep2 =>
      'Planeje as refeições dos próximos 2-3 dias';

  @override
  String get healthInsightNutritionStep3 =>
      'Priorize a ingestão de proteína se o acompanhamento estiver difícil';

  @override
  String get healthInsightCardioTitle => 'Métricas cardiometabólicas';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Alguns indicadores cardiometabólicos estão fora da faixa normal. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Converse sobre estas tendências com seu profissional de saúde';

  @override
  String get healthInsightCardioStep2 => 'Continue o acompanhamento regular';

  @override
  String get healthInsightCardioDisclaimer =>
      'Isto não é um diagnóstico médico. Consulte um profissional de saúde para interpretação clínica.';

  @override
  String get healthInsightSystemStrainTitleHigh =>
      'Alta sobrecarga do organismo';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Sobrecarga do organismo elevada';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Pontuação composta de sobrecarga: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Vários sinais de estresse detectados.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Priorize 8 ou mais horas de sono nesta noite';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Considere um dia de descanso ou recuperação ativa';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduza a ingestão de cafeína e estimulantes';

  @override
  String get healthInsightAutonomicTitle => 'Atividade simpática elevada';

  @override
  String get healthInsightAutonomicStep1 =>
      'Pratique respiração profunda ou quadrada (padrão 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limite temporariamente treinos de alta intensidade';

  @override
  String get healthInsightAutonomicStep3 =>
      'Foque na ativação parassimpática: caminhadas na natureza, meditação';

  @override
  String get healthInsightCardioRiskTitle => 'Risco cardiometabólico elevado';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Pontuação de risco: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Vários fatores de risco identificados.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Converse sobre seu perfil de risco com seu profissional de saúde';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Foque nos fatores modificáveis: exercício, alimentação, manejo do estresse';

  @override
  String get healthInsightCrpSpikeTitle => 'Pico de inflamação detectado';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Observe sintomas e registre qualquer doença';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Garanta descanso e recuperação adequados';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Considere repetir o exame de PCR em 2-4 semanas';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exames preventivos pendentes',
      one: '1 exame preventivo pendente',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Você tem $count exames preventivos que podem precisar de agendamento.',
      one: 'Você tem 1 exame preventivo que pode precisar de agendamento.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Revise sua agenda de exames na Linha do tempo da saúde';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Agende consultas atrasadas com seu profissional de saúde';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Lembretes gerais de conscientização. Seu profissional de saúde define a agenda real de exames.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Pontuação: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle =>
      'Condicionamento precisa de atenção';

  @override
  String get healthInsightFitnessModerateTitle =>
      'Condicionamento pode melhorar';

  @override
  String get healthInsightStrengthLowTitle => 'Força precisa de atenção';

  @override
  String get healthInsightStrengthModerateTitle => 'Força pode melhorar';

  @override
  String get healthInsightSleepLowTitle => 'Sono precisa de atenção';

  @override
  String get healthInsightSleepModerateTitle => 'Sono pode melhorar';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrição precisa de atenção';

  @override
  String get healthInsightNutritionModerateTitle => 'Nutrição pode melhorar';

  @override
  String get healthInsightStressLowTitle => 'Estresse precisa de atenção';

  @override
  String get healthInsightStressModerateTitle => 'Estresse pode melhorar';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Saúde cardiometabólica precisa de atenção';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Saúde cardiometabólica pode melhorar';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Busque 150 ou mais min de atividade moderada por semana (OMS)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Comece com caminhadas de 10 minutos e aumente gradualmente';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Busque 2 ou mais dias de treino de força por semana (OMS)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Priorize movimentos compostos para os grandes grupos musculares';

  @override
  String get healthInsightSleepActionStep1 =>
      'Busque 7 ou mais horas por noite (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Mantenha horários consistentes de sono';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Registre refeições com constância para acompanhar melhor';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Priorize atingir as metas de proteína';

  @override
  String get healthInsightStressActionStep1 =>
      'Revise seus registros recentes de estresse';

  @override
  String get healthInsightStressActionStep2 =>
      'Experimente respiração ou meditação por 5 min diariamente';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Continue o acompanhamento regular';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consulte um profissional de saúde para interpretação';

  @override
  String get screeningAnnualCheckupTitle => 'Check-up anual de saúde';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recomendado anualmente para todos os adultos.';

  @override
  String get screeningBloodPanelTitle => 'Painel sanguíneo anual';

  @override
  String get screeningBloodPanelRationale =>
      'Exame de sangue completo anual para acompanhar a referência.';

  @override
  String get screeningDentalTitle => 'Consulta odontológica';

  @override
  String get screeningDentalRationale =>
      'Recomendada a cada 6 meses para a saúde bucal.';

  @override
  String get screeningEyeExamTitle => 'Exame oftalmológico';

  @override
  String get screeningEyeExamRationale =>
      'Exames oftalmológicos recomendados a cada 1-2 anos.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Exames oftalmológicos anuais recomendados para adultos a partir de 60 anos.';

  @override
  String get screeningBloodPressureTitle => 'Verificação da pressão arterial';

  @override
  String get screeningBloodPressureRationale =>
      'Acompanhamento regular da pressão recomendado para todos os adultos.';

  @override
  String get screeningLipidPanelTitle => 'Perfil lipídico';

  @override
  String get screeningLipidPanelRationale =>
      'Rastreamento lipídico a cada 4-6 anos para adultos abaixo de 40 anos.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Exame lipídico anual recomendado para adultos a partir de 40 anos.';

  @override
  String get screeningDiabetesTitle =>
      'Rastreamento de diabetes (HbA1c/glicemia em jejum)';

  @override
  String get screeningDiabetesRationale =>
      'Rastreamento de diabetes recomendado a cada 3 anos para adultos a partir de 35 anos.';

  @override
  String get screeningColonTitle => 'Rastreamento de câncer colorretal';

  @override
  String get screeningColonRationale =>
      'Rastreamento colorretal recomendado a partir dos 45 anos.';

  @override
  String get screeningSkinTitle => 'Rastreamento de câncer de pele';

  @override
  String get screeningSkinRationale => 'Exame anual da pele recomendado.';

  @override
  String get healthAnalyticsEmpty =>
      'Ainda não há dados de saúde suficientes para análises. Conforme você registrar atividade, sono e nutrição, análises personalizadas aparecerão aqui.';

  @override
  String get genericError => 'Algo deu errado. Tente novamente.';

  @override
  String get paywallUpgradeCta => 'Fazer upgrade';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Resumo mensal';

  @override
  String get paywallLabelHealthAnalytics => 'Análises de saúde';

  @override
  String get paywallLabelEducationAnalytics => 'Análises de educação';

  @override
  String get appShellOfflineBanner =>
      'Offline — suas alterações estão sendo salvas localmente';

  @override
  String get paywallLabelAiJournal => 'Diário com IA';

  @override
  String get lifeJournalSaveFailed =>
      'Não foi possível salvar — seu texto continua no campo, tente novamente.';

  @override
  String get paywallLabelTrackers => 'Medições';

  @override
  String get paywallLabelCrossDomain => 'Análises entre áreas';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value min';
  }

  @override
  String get unitHourShort => 'h';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target min';
  }

  @override
  String unitDaysShort(String value) {
    return '$value d';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get routineTypeAvoidLabel => 'Sair';

  @override
  String get bloodCategoryHematology => 'Hematologia';

  @override
  String get bloodCategoryMetabolic => 'Metabólico';

  @override
  String get bloodCategoryLipid => 'Lipídios';

  @override
  String get bloodCategoryLiver => 'Fígado';

  @override
  String get bloodCategoryKidney => 'Rins';

  @override
  String get bloodCategoryThyroid => 'Tireoide';

  @override
  String get bloodCategoryHormone => 'Hormônios';

  @override
  String get bloodCategoryVitamin => 'Vitaminas';

  @override
  String get bloodCategoryMineral => 'Minerais';

  @override
  String get bloodCategoryInflammation => 'Inflamação';

  @override
  String get bloodCategoryCardiac => 'Cardíaco';

  @override
  String get meditationLevelBeginner => 'Iniciante';

  @override
  String get meditationLevelIntermediate => 'Intermediário';

  @override
  String get meditationLevelAdvanced => 'Avançado';

  @override
  String get meditationProg1Title => 'Atenção plena de 7 dias';

  @override
  String get meditationProg1Style => 'Atenção plena';

  @override
  String get meditationProg1Duration => '7 dias × 10 min';

  @override
  String get meditationProg1Desc =>
      'Voltar à respiração, varredura corporal, perceber o momento presente.';

  @override
  String get meditationProg1S1 => 'Dia 1 — Apenas respirar (10 min)';

  @override
  String get meditationProg1S2 => 'Dia 2 — Varredura corporal (10 min)';

  @override
  String get meditationProg1S3 => 'Dia 3 — Observar pensamentos (12 min)';

  @override
  String get meditationProg1S4 => 'Dia 4 — Atenção aos sons (10 min)';

  @override
  String get meditationProg1S5 => 'Dia 5 — Meditação caminhando (15 min)';

  @override
  String get meditationProg1S6 => 'Dia 6 — Atenção aberta (15 min)';

  @override
  String get meditationProg1S7 => 'Dia 7 — Gratidão + intenção (12 min)';

  @override
  String get meditationProg2Title => 'Metta (bondade amorosa)';

  @override
  String get meditationProg2Style => 'Bondade amorosa';

  @override
  String get meditationProg2Duration => '14 dias × 12 min';

  @override
  String get meditationProg2Desc =>
      'Enviar compaixão primeiro a si mesmo, depois a pessoas queridas e então a todos.';

  @override
  String get meditationProg2S1 => 'Semana 1 — Amor por si mesmo';

  @override
  String get meditationProg2S2 =>
      'Semana 2 — Para pessoas queridas, desconhecidos e todos';

  @override
  String get meditationProg3Title => 'Programa de respiração';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 dias × 15 min';

  @override
  String get meditationProg3Desc =>
      'Técnicas 4-7-8, respiração quadrada e respiração alternada pelas narinas.';

  @override
  String get meditationProg3S1 => 'Semana 1 — Respiração 4-7-8';

  @override
  String get meditationProg3S2 => 'Semana 2 — Respiração quadrada (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Semana 3 — Nadi Shodhana (narinas alternadas)';

  @override
  String get meditationProg4Title => 'Meditação para dormir';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexível × 20 min';

  @override
  String get meditationProg4Desc =>
      'Relaxamento do corpo inteiro na cama, entrando no sono.';

  @override
  String get meditationProg4S1 => 'Varredura corporal (20 min)';

  @override
  String get meditationProg4S2 => 'Rotação de Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Contagem + respiração (15 min)';

  @override
  String get meditationProg5Title => 'Desenvolvimento de foco';

  @override
  String get meditationProg5Style => 'Concentração';

  @override
  String get meditationProg5Duration => '30 dias × 12 min';

  @override
  String get meditationProg5Desc =>
      'Foco em um único ponto e atenção sustentada.';

  @override
  String get meditationProg5S1 => 'Semana 1 — Observar a chama de uma vela';

  @override
  String get meditationProg5S2 => 'Semana 2 — Repetição de mantra';

  @override
  String get meditationProg5S3 => 'Semana 3 — Contagem (1-10)';

  @override
  String get meditationProg5S4 => 'Semana 4 — Atenção aberta';

  @override
  String get meditationProg6Title => 'Vipassana (discernimento)';

  @override
  String get meditationProg6Style => 'Discernimento';

  @override
  String get meditationProg6Duration => '60 dias × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observar a natureza passageira dos pensamentos e sentimentos.';

  @override
  String get meditationProg6S1 => 'Mês 1 — Anapana (atenção à respiração)';

  @override
  String get meditationProg6S2 => 'Mês 2 — Vipassana (sensações corporais)';

  @override
  String legalLastUpdated(String date) {
    return 'Última atualização: $date';
  }

  @override
  String get legalPrivacyTitle => 'Política de Privacidade';

  @override
  String get legalPrivacyUpdatedDate => '20 de outubro de 2026';

  @override
  String get legalPrivacyContact =>
      'Para solicitações de exclusão, portabilidade ou oposição ao tratamento de dados: support@yulalab.com — respondidas em até 30 dias conforme GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Dados que coletamos';

  @override
  String get legalPrivacyS1P1 =>
      'O LifeOS processa seus dados de saúde, finanças, educação e vida principalmente no dispositivo. Se você criar uma conta, seu e-mail e registro de autenticação serão armazenados no Supabase. O app usa um identificador de dispositivo gerado aleatoriamente para distinguir instalações e conflitos de sincronização.';

  @override
  String get legalPrivacyS1P2 => 'Dados que podem ser coletados:';

  @override
  String get legalPrivacyS1P3 => '• Conta: e-mail, senha com hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Saúde: registros de sono, treino, nutrição, medicamentos e sinais vitais que você mesmo insere. Com sua permissão, o LifeOS lê do Apple Health / Health Connect apenas passos, sono e treinos; os dias de menstruação só são lidos se você permitir isso separadamente no acompanhamento do ciclo. O LifeOS não grava nada nesses apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanças: registros de transações, orçamentos, metas e assinaturas';

  @override
  String get legalPrivacyS1P6 => '• Vida: hábitos, diário, gratidão, visão';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnóstico: relatórios de erros do Sentry são enviados somente se você ativar explicitamente o envio de relatórios de falhas. Os campos de usuário e e-mail são removidos antes do envio; contexto técnico de dispositivo, sistema operacional e erro pode permanecer.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA: o processamento online de texto exige aprovação separada para cada solicitação. A aprovação mostra o texto selecionado, qualquer data de referência local, o provedor e o modelo. O consentimento para sincronização na nuvem não autoriza o compartilhamento com IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identificador técnico: identificador de dispositivo gerado aleatoriamente, versão do app e informações de status da sincronização';

  @override
  String get legalPrivacyS2Heading => '2. Armazenamento de dados';

  @override
  String get legalPrivacyS2P1 =>
      'O LifeOS mantém registros no armazenamento local do app. A proteção depende da plataforma e do tipo de armazenamento; as Configurações do Brain mostram o status atual. A sincronização opcional na nuvem fica desativada até você habilitá-la.';

  @override
  String get legalPrivacyS2P2 =>
      'Se você ativar explicitamente a sincronização na nuvem, o conteúdo dos rastreadores compatíveis, o identificador do dispositivo e os carimbos de data/hora serão enviados ao Supabase. O acesso é limitado pela identidade da conta e pela Row Level Security; não é dada garantia absoluta de acesso ou disponibilidade para um sistema online.';

  @override
  String get legalPrivacyS3Heading => '3. Serviços de terceiros';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (conta + sincronização opcional): processa e-mail e registros de autenticação, além do conteúdo dos rastreadores compatíveis e campos técnicos quando a sincronização está ativada.';

  @override
  String get legalPrivacyS3P2 =>
      '• A IA online é opcional e exige aprovação separada do texto exato de cada solicitação. O registro manual funciona sem IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnóstico opcional): pode enviar eventos de erro e desempenho somente se você ativar explicitamente os relatórios de falhas. O acompanhamento automático de sessões está desativado; os campos de usuário e e-mail são removidos, mas o contexto técnico pode permanecer.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: gerenciamento de assinaturas.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: leitura somente com sua permissão.';

  @override
  String get legalPrivacyS4Heading => '4. Uso de dados pela IA';

  @override
  String get legalPrivacyS4P1 =>
      'Quando a IA online estiver disponível, o texto aprovado passa pelo gateway autenticado do LifeOS até o provedor informado na aprovação. Somente o texto selecionado e a data de referência necessária são enviados; registros salvos, áudio e fotos não são anexados automaticamente. Identificadores de solicitação, de conta/sessão, horários de cota e contadores de tokens/custos são mantidos pelo gateway para controles de acesso e uso; prompts brutos e respostas do modelo não são armazenados no registro de cotas. O processamento pelo provedor está sujeito aos termos aplicáveis desse provedor. O registro manual local não exige IA nem sincronização na nuvem.';

  @override
  String get legalPrivacyS5Heading => '5. Seus direitos conforme GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Conforme o GDPR e a KVKK, você tem os seguintes direitos:';

  @override
  String get legalPrivacyS5P2 =>
      '• Acessar seus dados e solicitar uma cópia (Eu → Exportar)';

  @override
  String get legalPrivacyS5P3 => '• Corrigir seus dados';

  @override
  String get legalPrivacyS5P4 =>
      '• Solicitar a exclusão da sua conta e dos dados (Configurações → Conta → Excluir minha conta permanentemente ou as etapas de exclusão na web). Um resultado local não comprova a exclusão remota; aguarde uma confirmação separada. Comprovantes de exclusão, logs de erros do serviço, registros de segurança ou auditoria e histórico de cobrança das lojas podem ser mantidos quando exigido por razões operacionais ou legais.';

  @override
  String get legalPrivacyS5P5 => '• Opor-se ao tratamento';

  @override
  String get legalPrivacyS5P6 =>
      '• Transferir seus dados para outro serviço (exportação JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privacidade de crianças';

  @override
  String get legalPrivacyS6P1 =>
      'O LifeOS não se destina a usuários menores de 13 anos. O consentimento dos responsáveis é recomendado para uso entre 13 e 18 anos.';

  @override
  String get legalPrivacyS7Heading => '7. Alterações';

  @override
  String get legalPrivacyS7P1 =>
      'Quando esta política mudar, enviaremos uma notificação no app. Para mudanças significativas, solicitaremos seu consentimento novamente.';

  @override
  String get legalTermsTitle => 'Termos de Serviço';

  @override
  String get legalTermsUpdatedDate => '20 de outubro de 2026';

  @override
  String get legalTermsContact =>
      'Para dúvidas jurídicas e reclamações: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Descrição do serviço';

  @override
  String get legalTermsS1P1 =>
      'O LifeOS é um sistema operacional pessoal de vida que ajuda você a acompanhar dados de saúde, finanças, educação, vida e veículos em um único app. É apenas para fins informativos — NÃO é orientação médica, financeira ou jurídica.';

  @override
  String get legalTermsS2Heading => '2. Responsabilidade pela conta';

  @override
  String get legalTermsS2P1 =>
      'A segurança da sua conta é sua responsabilidade. Você deve manter sua senha em sigilo. Avise-nos o mais rápido possível se sua conta for usada sem autorização.';

  @override
  String get legalTermsS3Heading => '3. Assinaturas e tarifas';

  @override
  String get legalTermsS3P1 =>
      'Os recursos principais do LifeOS são gratuitos. Os nomes de planos, períodos de cobrança, preços e disponibilidade de venda são exatamente os exibidos na interface de compra assinada da App Store ou do Google Play no momento da compra. Compras legadas também podem ser reconhecidas para restauração ou migração; este documento não é uma oferta de nenhum plano específico.';

  @override
  String get legalTermsS3P2 =>
      'As assinaturas são renovadas automaticamente conforme o preço, período de cobrança e condições de renovação mostrados pela loja. Gerencie ou cancele a renovação antes da próxima cobrança, conforme os termos da loja. Desinstalar o LifeOS ou excluir sua conta LifeOS não cancela automaticamente uma assinatura da loja.';

  @override
  String get legalTermsS3P3 =>
      'Use a loja onde fez a compra para gerenciar sua assinatura ou solicitar reembolso. Apple: https://support.apple.com/118428 e https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 e https://support.google.com/googleplay/answer/2479637. A elegibilidade ao reembolso e as regras de cancelamento variam por país ou região. Seus direitos legais obrigatórios permanecem inalterados.';

  @override
  String get legalTermsS4Heading => '4. Usos proibidos';

  @override
  String get legalTermsS4P1 => 'É proibido usar o LifeOS para:';

  @override
  String get legalTermsS4P2 => '• Atividades ilegais';

  @override
  String get legalTermsS4P3 =>
      '• Acesso não autorizado aos dados de outros usuários';

  @override
  String get legalTermsS4P4 => '• Engenharia reversa do serviço';

  @override
  String get legalTermsS4P5 =>
      '• Spam, criação de contas falsas, coleta automatizada de dados';

  @override
  String get legalTermsS5Heading => '5. Aviso médico / financeiro';

  @override
  String get legalTermsS5P1 =>
      'As sugestões de saúde e análises de IA do LifeOS são apenas informativas. Consulte seu médico sobre condições médicas e um consultor financeiro para decisões financeiras.';

  @override
  String get legalTermsS6Heading => '6. Limitação de responsabilidade';

  @override
  String get legalTermsS6P1 =>
      'O LifeOS é fornecido \"no estado em que se encontra\". Não há garantia de funcionamento ininterrupto ou sem erros. Não assumimos responsabilidade por perda de dados ou danos diretos ou indiretos — recomendamos backups regulares.';

  @override
  String get legalTermsS7Heading => '7. Encerramento';

  @override
  String get legalTermsS7P1 =>
      'Se você violar estes termos, reservamo-nos o direito de suspender ou encerrar sua conta. Você também pode excluir sua conta quando quiser (Configurações → Conta → Excluir minha conta permanentemente).';

  @override
  String get legalTermsS8Heading => '8. Lei aplicável';

  @override
  String get legalTermsS8P1 =>
      'Estes termos são regidos pelas leis da República da Türkiye. Os litígios estão sujeitos à jurisdição dos tribunais de Istambul.';

  @override
  String get routerMissingDateParam => 'Parâmetro de data ausente';

  @override
  String get routerMissingTrackerId => 'ID da medição ausente';

  @override
  String get routerMissingTaskId => 'ID da tarefa ausente';

  @override
  String get routerNotFoundTitle => 'Página não encontrada';

  @override
  String routerNotFoundMessage(String location) {
    return 'Não encontramos o que você procurava.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ir para o início';

  @override
  String get homeDomainAssets => 'Ativos';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencimentos',
      one: '1 vencimento',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Ativos';

  @override
  String get assetsEmpty =>
      'Ainda não há ativos. Adicione o primeiro — um veículo, eletrodoméstico ou qualquer outra coisa que queira acompanhar.';

  @override
  String get assetsEmptyCta => 'Adicionar ativo';

  @override
  String get assetsKindVehicle => 'Veículo';

  @override
  String get assetsKindAppliance => 'Eletrodoméstico';

  @override
  String get assetsKindElectronics => 'Eletrônicos';

  @override
  String get assetsKindOther => 'Outro';

  @override
  String get assetsFuelGasoline => 'Gasolina';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Híbrido';

  @override
  String get assetsFuelEv => 'Elétrico (EV)';

  @override
  String get assetsFuelLpg => 'GLP';

  @override
  String get assetsFuelOther => 'Outro';

  @override
  String get assetsFieldName => 'Nome';

  @override
  String get assetsFieldPurchaseDate => 'Data de compra (opcional)';

  @override
  String get assetsFieldPurchaseCost => 'Custo de compra (opcional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantia até (opcional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Renovação do seguro (opcional)';

  @override
  String get assetsFieldSerialNo => 'Número de série (opcional)';

  @override
  String get assetsFieldMake => 'Marca';

  @override
  String get assetsFieldModel => 'Modelo';

  @override
  String get assetsFieldModelYear => 'Ano do modelo';

  @override
  String get assetsFieldMileage => 'Quilometragem (km)';

  @override
  String get assetsSectionVehicleDetails => 'Detalhes do veículo';

  @override
  String get assetsSave => 'Salvar';

  @override
  String get assetsFormAddTitle => 'Adicionar ativo';

  @override
  String get assetsFormEditTitle => 'Editar ativo';

  @override
  String get assetsValidationNameRequired => 'O nome é obrigatório';

  @override
  String get assetsEditButton => 'Editar';

  @override
  String get assetsSectionReminders => 'LEMBRETES';

  @override
  String get assetsSectionRecords => 'REGISTROS';

  @override
  String get assetsReminderKindOilChange => 'Troca de óleo';

  @override
  String get assetsReminderKindInspection => 'Inspeção';

  @override
  String get assetsReminderKindTireSeasonal => 'Pneus sazonais';

  @override
  String get assetsReminderKindBattery12v => 'Bateria de 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Fluido de freio';

  @override
  String get assetsReminderKindService => 'Revisão';

  @override
  String get assetsReminderKindCustom => 'Lembrete';

  @override
  String get assetsReminderWarranty => 'Garantia vencendo';

  @override
  String get assetsReminderInsurance => 'Renovação do seguro';

  @override
  String get assetsDueBadge => 'vence agora';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'em $days dias',
      one: 'em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'faltam $km km',
      one: 'falta 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Configurar agenda de manutenção';

  @override
  String get assetsApplyTemplatesSub =>
      'Adiciona lembretes padrão (troca de óleo, pneus, inspeção…) conforme o tipo de combustível deste veículo.';

  @override
  String get assetsApplyTemplatesDone =>
      'Lembretes de manutenção agendados — aparecerão aqui conforme as datas se aproximarem.';

  @override
  String get assetsRemindersEmpty => 'Ainda não há lembretes.';

  @override
  String get assetsRecordsEmpty => 'Ainda não há registros.';

  @override
  String get assetsRecordAdd => 'Adicionar registro';

  @override
  String get assetsRecordTypeService => 'Revisão';

  @override
  String get assetsRecordTypeFuel => 'Combustível';

  @override
  String get assetsRecordTypeCharge => 'Recarga';

  @override
  String get assetsRecordTypeInsurance => 'Seguro';

  @override
  String get assetsRecordTypeTax => 'Imposto';

  @override
  String get assetsRecordTypeRepair => 'Reparo';

  @override
  String get assetsRecordTypeInspection => 'Inspeção';

  @override
  String get assetsRecordTypeOther => 'Outro';

  @override
  String get assetsRecordFieldAmount => 'Valor (opcional)';

  @override
  String get assetsRecordFieldDate => 'Data';

  @override
  String get assetsRecordFieldOdometer => 'Odômetro (km, opcional)';

  @override
  String get assetsRecordFieldEnergy => 'Energia (kWh, opcional)';

  @override
  String get assetsRecordFieldNote => 'Nota (opcional)';

  @override
  String get assetsDeleteConfirmTitle => 'Excluir ativo?';

  @override
  String get assetsDeleteConfirmBody =>
      'Isso também excluirá seus registros e lembretes. Não pode ser desfeito.';

  @override
  String get assetsDeleteConfirmConfirm => 'Excluir';

  @override
  String get assetsDeleteConfirmCancel => 'Cancelar';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Excluir registro?';

  @override
  String get assetsRecordDeleteConfirmBody => 'Isso não pode ser desfeito.';

  @override
  String get assetsMileageUpdate => 'Atualizar quilometragem';

  @override
  String get assetsMileageUpdateField => 'Quilometragem atual (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Registrar também como despesa em Finanças';

  @override
  String get assetsRecordFinanceSnack =>
      'Registro adicionado · Registrado em Finanças';

  @override
  String get assetsRecordBridgedTag => 'Em Finanças';

  @override
  String get assetsDueNotifTitle =>
      'Um dos seus ativos tem uma data se aproximando';

  @override
  String get assetsDueNotifBody =>
      'Confira seus lembretes — nada é registrado sem você.';

  @override
  String get importTitle => 'Importar dados';

  @override
  String get importIntro =>
      'Seus dados são seus. Traga um arquivo exportado de outro app — você verá e aprovará cada linha antes de qualquer dado entrar no LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formatos compatíveis: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV genérico';

  @override
  String get importPickFile => 'Escolher arquivo';

  @override
  String get importDrivvoUnsupported =>
      'Não foi possível verificar a variante deste arquivo do Drivvo — compartilhe conosco e adicionaremos suporte.';

  @override
  String get importGenericPreviewTitle => 'Primeiras 5 linhas';

  @override
  String get importHasHeader => 'A primeira linha é um cabeçalho';

  @override
  String get importColumnDate => 'Data *';

  @override
  String get importColumnAmount => 'Valor *';

  @override
  String get importColumnType => 'Tipo';

  @override
  String get importColumnCategory => 'Categoria';

  @override
  String get importColumnNote => 'Nota';

  @override
  String get importColumnNone => 'Nenhum';

  @override
  String importColumnGeneric(int index) {
    return 'Coluna $index';
  }

  @override
  String get importPreviewButton => 'Prévia';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read linhas lidas · $errors erros';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Linha $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Não foi possível ler a data';

  @override
  String get importReasonBadNumber => 'Não foi possível ler o número';

  @override
  String get importReasonMissingField => 'Falta um campo obrigatório';

  @override
  String get importReasonUnknownMood => 'Rótulo de humor não reconhecido';

  @override
  String get importReasonEmptyRow => 'Linha vazia';

  @override
  String get importReasonTooFewColumns => 'Colunas insuficientes';

  @override
  String get importWarnMultiVehicle =>
      'Este arquivo tem mais de um veículo — somente os registros do primeiro veículo foram lidos.';

  @override
  String importFormatDetected(String format) {
    return 'Formato: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV genérico';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Veículo de destino';

  @override
  String get importTargetVehicleMissing =>
      'Adicione um veículo em Ativos primeiro — linhas de combustível e custo precisam de um destino.';

  @override
  String get importTargetVehicleMissingCta => 'Ir para Ativos';

  @override
  String get importTargetHabitsTitle => 'Mapeamento de hábitos';

  @override
  String get importSkipHabit => 'Pular';

  @override
  String get importIncludeDuplicates => 'Adicionar também duplicados';

  @override
  String get importIncludeDuplicatesWarn =>
      'As linhas duplicadas também serão gravadas — os totais diários podem ficar inflados.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply para gravar · $duplicate duplicadas · $noTarget sem destino';
  }

  @override
  String get importDecisionApply => 'Aplicar';

  @override
  String get importDecisionDuplicate => 'Duplicado';

  @override
  String get importDecisionNoTarget => 'Sem destino';

  @override
  String get importApplyCta => 'Importar';

  @override
  String get importResultTitle => 'Importação concluída';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written gravadas · $duplicates duplicadas ignoradas · $noTarget linhas sem destino ignoradas';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts gravados';
  }

  @override
  String get importKindFinanceExpense => 'despesas';

  @override
  String get importKindFinanceIncome => 'registros de receita';

  @override
  String get importKindMood => 'registros de humor';

  @override
  String get importKindFuelRecord => 'registros de combustível';

  @override
  String get importKindCostRecord => 'registros de despesas';

  @override
  String get importKindHabitCheck => 'marcações de hábitos';

  @override
  String get importDoneCta => 'Concluído';

  @override
  String get importRestartCta => 'Importar outro arquivo';

  @override
  String get settingsRowImportTitle => 'Importar dados';

  @override
  String get settingsRowImportSub =>
      'Importe dados do Fuelio, Daylio, Loop ou de um arquivo CSV';

  @override
  String get yourDataNoLockIn =>
      'Seus dados são seus: exporte quando quiser ou importe de outro app.';

  @override
  String get exportNoLockInIntro =>
      'Sem aprisionamento: tudo o que você exportar aqui é seu para guardar.';

  @override
  String get importMoodMapTitle => 'Associe seus rótulos de humor';

  @override
  String get importMoodMapSub =>
      'Este arquivo usa rótulos personalizados de humor que não reconhecemos por padrão. Associe cada um a um nível ou pule.';

  @override
  String get importMoodMapSkip => 'Pular';

  @override
  String get importMoodLevel1 => '1 Péssimo';

  @override
  String get importMoodLevel2 => '2 Mal';

  @override
  String get importMoodLevel3 => '3 Mais ou menos';

  @override
  String get importMoodLevel4 => '4 Bem';

  @override
  String get importMoodLevel5 => '5 Incrível';

  @override
  String get importMoodMapContinue => 'Continuar';

  @override
  String get importDecimalSep => 'Separador decimal';

  @override
  String get importDecimalSepAuto => 'Automático';

  @override
  String get importDecimalSepDot => 'Ponto (1234.56)';

  @override
  String get importDecimalSepComma => 'Vírgula (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Número ambíguo — escolha um separador decimal';

  @override
  String get importWarnMultiMood =>
      'Alguns dias tinham mais de um registro de humor — apenas o último do arquivo foi mantido.';

  @override
  String get coursesTitle => 'Cursos';

  @override
  String get coursesEmpty =>
      'Ainda não há cursos. Adicione o primeiro — escola, um curso online ou um livro que esteja estudando.';

  @override
  String get coursesEmptyCta => 'Adicionar curso';

  @override
  String get booksAddCta => 'Adicionar livro';

  @override
  String get booksEditTitle => 'Editar livro';

  @override
  String get courseFormAddTitle => 'Adicionar curso';

  @override
  String get courseFormEditTitle => 'Editar curso';

  @override
  String get courseFormFieldName => 'Nome';

  @override
  String get courseFormFieldPlatform => 'Plataforma (opcional)';

  @override
  String get courseFormFieldStartDate => 'Data de início';

  @override
  String get courseFormFieldEndDate => 'Data de término (opcional)';

  @override
  String get courseFormFieldProgress => 'Progresso (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL do certificado (opcional)';

  @override
  String get courseFormSave => 'Salvar';

  @override
  String get courseFormValidationNameRequired => 'O nome é obrigatório';

  @override
  String get courseFormValidationCertificateUrl =>
      'Insira um link válido (começando com http:// ou https://)';

  @override
  String get courseFormValidationEndDate =>
      'A data de término não pode ser anterior à data de início';

  @override
  String get courseTypeSchool => 'Escola';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Estudo autônomo';

  @override
  String get courseTypeBook => 'Livro';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Abrir certificado';

  @override
  String get coursesDeleteConfirmTitle => 'Excluir curso?';

  @override
  String get coursesDeleteConfirmBody => 'Isso não pode ser desfeito.';

  @override
  String get coursesDeleteConfirmConfirm => 'Excluir';

  @override
  String get coursesDeleteConfirmCancel => 'Cancelar';

  @override
  String get daySummaryPrefix => 'Hoje:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aulas',
      one: '1 aula',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '1 rotina',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '1 treino',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Não foi possível confirmar sua assinatura';

  @override
  String get entitlementRepairBody =>
      'Não foi possível verificar esta assinatura para sua conta. Entre na conta LifeOS usada na compra e tente novamente. Se o problema continuar, entre em contato com o suporte.';

  @override
  String get entitlementRepairAction => 'Tentar verificar novamente';

  @override
  String get entitlementRepairBusy => 'Verificando…';

  @override
  String get providerKeysTitle => 'Chaves de provedores';

  @override
  String get providerKeysSubtitle =>
      'Gerencie o acesso a provedores no armazenamento seguro do dispositivo';

  @override
  String get providerStateNotConfigured => 'Não configurado';

  @override
  String get providerStateStoredUnverified => 'Armazenada sem verificação';

  @override
  String get providerStateActiveVerified => 'Ativa e verificada';

  @override
  String get providerStateAccessDisabled => 'Acesso desativado';

  @override
  String get providerStateStorageUnavailable => 'Armazenamento indisponível';

  @override
  String get providerKeyFieldLabel => 'Chave do provedor';

  @override
  String get providerSaveUnverified => 'Salvar sem verificar';

  @override
  String get providerVerify => 'Verificar';

  @override
  String get providerRemoveKey => 'Remover chave';

  @override
  String get providerKeyRemoved => 'Chave removida';

  @override
  String get providerKeyRemovalIncomplete =>
      'Acesso ao provedor desativado; remoção segura incompleta';

  @override
  String get v6AppearanceTitle => 'Aparência';

  @override
  String get v6ReduceGlass => 'Reduzir efeito de vidro';

  @override
  String get v6ReduceGlassHelp =>
      'Use superfícies opacas para facilitar a leitura.';

  @override
  String get v6ReduceMotion => 'Reduzir movimento';

  @override
  String get v6AppearanceSaveFailed =>
      'Não foi possível salvar a preferência. Tente novamente.';

  @override
  String get v6DailyFlow => 'Fluxo diário';

  @override
  String get v6Mood => 'Humor';

  @override
  String v6OpenArea(String area) {
    return 'Ferramentas de $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Adicionar um registro em $area';
  }

  @override
  String get v6RecordsUnavailable => 'Não foi possível carregar os registros';

  @override
  String get v6TodayRecords => 'Registros de hoje';

  @override
  String get v6Pending => 'Lembretes pendentes';

  @override
  String get v6JournalFocus => 'Adicionar uma nota';

  @override
  String get v6Tasks => 'Tarefas';

  @override
  String get v6Inventory => 'Inventário';

  @override
  String get v6Study => 'Estudo';

  @override
  String get v6NoRecords => 'Ainda não há registros';

  @override
  String get nightBootPreparing => 'Preparando seu espaço…';

  @override
  String get nightBootMigrating => 'Atualizando dados locais…';

  @override
  String get nightBootMigrationHint => 'Isso pode levar alguns segundos.';

  @override
  String get nightBootSecurity => 'Preparando armazenamento seguro…';

  @override
  String get nightBootKeepOpen => 'Mantenha o LifeOS aberto.';

  @override
  String get todayCaptureUncertain =>
      'Alguns registros podem ter sido salvos. Confira seus registros antes de inserir uma captura corrigida. Este rascunho não será enviado novamente.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Não foi possível abrir a confirmação. Nada foi salvo; seu rascunho está pronto para tentar de novo.';

  @override
  String get brainZReportPreviewTitle => 'Revise antes de salvar';

  @override
  String get brainZReportPreviewBody =>
      'Nada foi salvo. Confira os valores e selecione as novas medições para salvar. As medições existentes e os registros de Hoje permanecem inalterados.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Já há uma medição registrada para este dia. Ela será preservada e não será adicionada novamente.';

  @override
  String get brainZReportRejected =>
      'Algumas medições têm unidades não compatíveis ou dados conflitantes e foram deixadas de fora. Confira-as no registro original.';

  @override
  String get brainZReportConfirmSelected => 'Salvar medições selecionadas';

  @override
  String get brainZReportDiscardPreview => 'Descartar prévia';

  @override
  String get brainZReportUndoSaved => 'Desfazer este salvamento';

  @override
  String get brainZReportUndoScope =>
      'Você pode desfazer este salvamento enquanto esta tela estiver aberta, desde que os registros não tenham mudado.';

  @override
  String get brainZReportReviewFailed =>
      'Não foi possível concluir o salvamento ou desfazê-lo. Os dados existentes foram preservados. Revise novamente; se os registros mudaram, confira-os no registro original.';

  @override
  String get brainZReportSaveUndone =>
      'Este salvamento foi desfeito. Seus registros anteriores não mudaram.';

  @override
  String get aiGatewayTitle => 'IA ONLINE';

  @override
  String get aiGatewayDescription =>
      'A IA online usa uma aprovação separada para cada texto. Somente o texto que você aprova é enviado ao provedor de IA; se você não usar a IA, nada é compartilhado. O servidor controla os limites diários e a disponibilidade. O registro manual funciona sem IA.';

  @override
  String get aiGatewayStatusAvailable => 'A IA online está disponível.';

  @override
  String get aiGatewayStatusUnavailable =>
      'A IA online está indisponível no momento.';

  @override
  String get aiGatewayUnavailable =>
      'A IA está indisponível ou sua sessão precisa de atenção. Seu texto foi mantido. Você pode usar o registro manual.';

  @override
  String get aiGatewayPaused =>
      'A IA está pausada do nosso lado por um tempo. Seu texto foi mantido e nada foi contado. Você pode usar a entrada manual.';

  @override
  String get aiGatewayLimit =>
      'O limite de uso da IA foi atingido. Seu texto foi mantido. O registro manual continua disponível.';

  @override
  String get aiShareTitle => 'Compartilhar este texto com a IA?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Este texto será enviado pelo servidor do LifeOS para $provider, modelo $model, para transformá-lo em registros que você pode revisar ou para responder à sua pergunta. O texto pode incluir informações de saúde ou outras informações pessoais sensíveis que você escreveu e será transferido para os Estados Unidos e processado lá. Nenhum outro registro, áudio ou foto é adicionado. O LifeOS não armazena o texto nem a resposta da IA em seu servidor; a Anthropic os retém de acordo com seus termos comerciais. De acordo com os termos comerciais da Anthropic, eles não são usados para treinar modelos. Depois de enviado, o texto não pode ser recuperado. Limite diário: $limit solicitações de IA. Revise o texto abaixo.';
  }

  @override
  String get aiShareSend => 'Consinto, enviar';

  @override
  String get aiShareConsentLabel =>
      'Consinto explicitamente que este texto, incluindo eventuais informações de saúde, seja processado pela Anthropic nos EUA para esta solicitação.';

  @override
  String get aiSharePrivacyLink => 'Política de privacidade';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (EUA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Com base apenas na sua pergunta. Seu histórico salvo não foi compartilhado.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Os valores desta resposta não vêm dos seus registros e podem estar errados. Use “Perguntar aos meus registros” para seus próprios dados.';

  @override
  String get aiGatewayReviewRequired =>
      'O resultado anterior da IA é desconhecido. Seu texto foi mantido. Você poderá enviar uma nova solicitação de IA em cerca de dez minutos. Você ainda pode adicionar registros manualmente.';

  @override
  String get aiGatewayNotRetryable =>
      'O resultado anterior para este texto é desconhecido, então ele ainda não pode ser enviado novamente. Seu texto foi mantido. Tente de novo em cerca de dez minutos ou adicione o registro manualmente.';

  @override
  String get aiGatewayModelRefused =>
      'A IA não respondeu a esta solicitação. Seu texto foi mantido.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'A resposta da IA não pôde ser usada. Seu texto foi mantido; você pode tentar de novo mais tarde.';

  @override
  String get supportSummaryTitle => 'Resumo para suporte';

  @override
  String get supportSummaryDescription =>
      'Revise o resumo antes de copiar. Ele inclui as versões do aplicativo e da compilação, o sistema operacional, a data e hora de geração em UTC, a versão do esquema de dados e os códigos salvos de status da sincronização. Valores ausentes permanecem desconhecidos. Logs e conteúdo pessoal não são incluídos. Nada é enviado automaticamente.';

  @override
  String get supportSummaryGenerate => 'Criar resumo';

  @override
  String get supportSummaryRefresh => 'Atualizar resumo';

  @override
  String get supportSummaryCopy => 'Copiar resumo';

  @override
  String get supportSummaryCopied => 'Resumo copiado';

  @override
  String get supportSummaryCopyFailed =>
      'Não foi possível copiar o resumo. Tente novamente.';

  @override
  String get supportSummaryGenerateFailed =>
      'Não foi possível criar o resumo. Tente novamente.';

  @override
  String get legalPrivacyS4P2 =>
      'O diário por voz e o Z-Report podem usar o reconhecimento de fala do sistema. Dependendo do dispositivo, do sistema operacional e das configurações, o provedor do serviço de fala pode processar o áudio pela rede. A disponibilidade e o processamento inteiramente no dispositivo não são garantidos. Você pode optar por digitar.';

  @override
  String get healthPss10CollectionPaused =>
      'Novos questionários PSS-10 estão temporariamente indisponíveis enquanto as permissões de uso e as versões em cada idioma são revisadas. Os registros existentes permanecem inalterados. Outras formas de acompanhar o estresse continuam disponíveis.';

  @override
  String get financeManualPendingNotice =>
      'Um registro anterior pode estar incompleto. Retome-o ou escolha “Finanças · Nova transação” para iniciar um registro separado.';

  @override
  String get financeManualResumeButton => 'Retomar registro';

  @override
  String get settingsReauthTitle => 'Entre novamente para sua segurança';

  @override
  String get settingsReauthBody =>
      'Para excluir sua conta, seu último login precisa ter sido feito nos últimos 10 minutos. Entre novamente com esta conta. Sua conta não foi excluída.';

  @override
  String get settingsReauthButton => 'Entrar novamente';

  @override
  String get settingsReauthButtonSemantics =>
      'Entrar novamente para continuar a exclusão da sua conta';

  @override
  String get settingsReauthCancelled =>
      'O login não foi concluído. Sua conta não foi excluída.';

  @override
  String get settingsReauthOtherAccount =>
      'Você entrou com outra conta, então a exclusão não continuou. Nenhuma conta foi excluída.';

  @override
  String get settingsReauthStillRequired =>
      'Não foi possível confirmar que seu login é recente. Sua conta não foi excluída. Tente novamente.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Não é possível verificar uma exclusão segura específica desta conta no momento. A conta e os registros locais não foram excluídos.';

  @override
  String get todayStressComputationHeader =>
      'ÍNDICE DE ESTRESSE — COMO É CALCULADO\n\nPontuação = Σ (peso × valor normalizado) × 100';

  @override
  String todayStressComputationFactor(
    String name,
    String suffix,
    String raw,
    String formula,
    String normalized,
    String weight,
    String contribution,
  ) {
    return '▸ $name$suffix\n   Valor bruto: $raw\n   $formula\n   Normalizado: $normalized\n   Peso: $weight\n   Contribuição: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nPontuação = $score/100 ($level)\n\nReferências\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Saúde: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g de proteína';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml de água';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h de sono';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min de cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'treino ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investimento';

  @override
  String get aiSummaryTxWithdraw => 'Saque';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Estudo: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alinhamento: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Não entendido: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'méd.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Idade';

  @override
  String get healthCardioFactorSystolic => 'Pressão arterial sistólica';

  @override
  String get healthCardioFactorTotalCholesterol => 'Colesterol total';

  @override
  String get healthCardioFactorMaleSex => 'Sexo masculino';

  @override
  String get healthCardioFactorSmoking => 'Tabagismo atual';

  @override
  String get receiptScanAction => 'Escanear recibo';

  @override
  String get receiptScanRationaleTitle => 'Escanear um recibo';

  @override
  String get receiptScanRationaleBody =>
      'A câmera abre apenas para esta leitura. O recibo é lido no seu dispositivo; a imagem não é salva nem enviada para lugar nenhum. O valor, a data e o estabelecimento encontrados são mostrados para você confirmar.';

  @override
  String get receiptScanContinue => 'Continuar';

  @override
  String get receiptScanCancel => 'Cancelar';

  @override
  String get receiptScanUnavailable =>
      'A leitura de recibos não está disponível agora. Você pode digitar o valor.';

  @override
  String get receiptScanNoTotal =>
      'Nenhum total encontrado neste recibo. Tente de novo com o recibo inteiro visível ou digite o valor.';

  @override
  String get receiptScanFallbackLabel => 'Recibo';

  @override
  String receiptScanSheetDated(String date) {
    return 'Data do recibo: $date. A imagem foi lida no seu dispositivo e não foi guardada.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'O recibo não tem uma data clara; o registro será salvo em $date. A imagem foi lida no seu dispositivo e não foi guardada.';
  }

  @override
  String get mcpSettingsTitle => 'Conecte seu cliente de IA';

  @override
  String get mcpSettingsSub =>
      'Acesso somente leitura para seu próprio app de IA';

  @override
  String get mcpIntro =>
      'Dê ao seu próprio app de IA (Claude, ChatGPT e outros) acesso somente leitura a um resumo das categorias que você escolher.';

  @override
  String get mcpConsent =>
      'Com esta conexão, um resumo das categorias escolhidas fica criptografado no servidor. Quando seu cliente de IA pergunta, o servidor o abre só naquele momento e não o guarda. Qualquer pessoa com o token pode ler este resumo; não compartilhe.';

  @override
  String get mcpLabelField => 'Nome da conexão';

  @override
  String get mcpCategoriesLabel => 'Categorias';

  @override
  String get mcpCategoryOffHint => 'Desativada na memória do mentor';

  @override
  String get mcpDurationLabel => 'Duração';

  @override
  String mcpDurationDays(int days) {
    return '$days dias';
  }

  @override
  String get mcpCreate => 'Criar conexão';

  @override
  String get mcpNoCategory => 'Escolha pelo menos uma categoria.';

  @override
  String get mcpTokenOnceTitle => 'Copie seu token agora';

  @override
  String get mcpTokenOnceBody =>
      'Este token não será mostrado de novo. Qualquer pessoa que o tenha pode ler o resumo; não compartilhe.';

  @override
  String get mcpCopy => 'Copiar';

  @override
  String get mcpCopied => 'Copiado';

  @override
  String get mcpDone => 'Pronto';

  @override
  String get mcpConnections => 'Suas conexões';

  @override
  String mcpExpires(String date) {
    return 'Termina em $date';
  }

  @override
  String get mcpRevoked => 'Revogada';

  @override
  String get mcpRevoke => 'Revogar';

  @override
  String get mcpAccessLog => 'Registro de acesso';

  @override
  String get mcpAccessLogEmpty => 'Nenhum acesso ainda.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    return '$tool · $category · $count itens';
  }

  @override
  String get mcpUnavailable => 'O servidor de conexão ainda não está pronto.';

  @override
  String get aiReportEmailAction => 'Enviar ao suporte por e-mail';

  @override
  String get aiReportIncludeAnswer => 'Incluir o texto da resposta';

  @override
  String get aiReportEmailSubject => 'Denúncia de resposta de IA do LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Nenhum app de e-mail encontrado. Escreva para $email.';
  }

  @override
  String get crisisTitle => 'Você não está sozinho';

  @override
  String get crisisBody =>
      'Obrigado por escrever isso. O LifeOS não pode ajudar em uma emergência, e este texto não foi enviado à IA. Se você estiver em perigo imediato, ligue para o número de emergência local. Abaixo você encontra uma linha de apoio gratuita e confidencial no seu país.';

  @override
  String get crisisFindHelpline => 'Encontrar uma linha de apoio';

  @override
  String get crisisClose => 'Fechar';

  @override
  String get settingsRowCoachingTitle => 'Orientação';

  @override
  String get settingsRowCoachingSub => 'Escolha o tom da orientação';

  @override
  String get settingsRowMemoryTitle => 'Memória';

  @override
  String get settingsRowMemorySub =>
      'O que o LifeOS lembra dos seus registros confirmados';

  @override
  String get settingsMemoryHeroNoAi => 'O que o LifeOS lembra.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Ainda não há uma relação consistente entre $a e $b nos seus registros.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Chat temporário: o servidor do LifeOS não guarda este texto nem uma impressão digital dele. Para o seu limite diário de IA guarda só, desta solicitação, a conta, o identificador, a sessão, o horário, o tipo, o plano, a tabela de preços, o tamanho em tokens, o custo e se ela terminou.';

  @override
  String dataGoesTo(String places) {
    return 'Para onde vai: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'este telefone';

  @override
  String get dataPlaceLifeosServer => 'o servidor do LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, o provedor da IA on-line';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'pelo servidor do LifeOS para a IA on-line, só em um texto que você aprova a cada vez';

  @override
  String get dataPlaceCrashService =>
      'Sentry, o serviço de relatórios de falhas';

  @override
  String get dataPlaceExternalTool =>
      'a ferramenta de IA externa que você conecta';

  @override
  String get aiMadeTag => 'Feito por IA';

  @override
  String get dataPlaceSpeechService =>
      'o serviço de reconhecimento de voz do telefone, que pode processar sua voz on-line';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'o provedor da IA on-line, informado antes de cada envio';

  @override
  String get mcpConsentNeeded =>
      'O acesso de IA externa está desativado, então nada foi enviado. Ative-o primeiro em Permissões.';

  @override
  String aiShareHistoryNote(int count) {
    return 'As últimas $count mensagens desta conversa (suas perguntas e as respostas da IA) também são enviadas como contexto. O LifeOS não as guarda no servidor.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Com base apenas nesta conversa. Seus registros salvos não foram compartilhados.';

  @override
  String get brainChatNew => 'Nova conversa';

  @override
  String get brainChatDeviceOnly =>
      'Esta conversa fica apenas na memória deste dispositivo. Ela não é salva nem sincronizada.';

  @override
  String get xferFeatureName => 'Vou trocar de celular';

  @override
  String get xferNewPhoneEntry => 'Tenho um backup do meu celular antigo';

  @override
  String get xferSettingsSub =>
      'Leve seus dados para um novo celular com um arquivo criptografado';

  @override
  String get xferExportIntro =>
      'Isso cria um arquivo criptografado com seus dados e um código. Passe o arquivo para o novo celular e digite o código lá. Nada sai deste celular, a menos que você compartilhe o arquivo.';

  @override
  String get xferExportCreate => 'Criar arquivo de transferência';

  @override
  String get xferExportWorking => 'Preparando seu arquivo…';

  @override
  String get xferExportCodeTitle => 'Seu código de transferência';

  @override
  String get xferExportCodeNote =>
      'Anote este código ou guarde-o em um lugar seguro. O arquivo não pode ser aberto sem ele, e o app não guarda o código. Não envie o código junto com o arquivo.';

  @override
  String get xferExportShare => 'Compartilhar o arquivo';

  @override
  String xferExportErrKeys(String contact) {
    return 'Não foi possível ler a chave de segurança deste celular, então nada foi empacotado. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Não foi possível abrir seus dados para empacotá-los. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Não foi possível fazer agora uma cópia consistente dos seus dados. Nada foi alterado. Feche outros apps e tente novamente.';

  @override
  String get xferExportErrVerify =>
      'Não foi possível verificar a cópia, então nenhum arquivo foi criado. Nada foi alterado. Tente novamente.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Este celular tem um arquivo de dados que esta versão não consegue empacotar com segurança, por isso o arquivo de transferência não foi criado: um arquivo com dados faltando seria pior do que nenhum. Seus dados neste celular continuam intactos. Entre em contato com $contact e ajudaremos você a transferi-los.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Não foi possível criar o arquivo de transferência. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferContactSupport => 'Falar com o suporte';

  @override
  String get xferRestoreIntro =>
      'Escolha o arquivo de transferência que você criou no celular antigo e digite o código dele. Isso só funciona em um celular que ainda não tenha dados do LifeOS.';

  @override
  String get xferRestorePickFile => 'Escolher arquivo de transferência';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Arquivo: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Código de transferência';

  @override
  String get xferRestoreStart => 'Levar meus dados para este celular';

  @override
  String get xferRestoreWorking =>
      'Verificando o arquivo e movendo seus dados…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Isso não parece um código de transferência. Confira e tente novamente.';

  @override
  String get xferRestoreErrWrong =>
      'O código está errado ou o arquivo está danificado. Nada foi alterado neste celular. Confira o código e o arquivo.';

  @override
  String get xferRestoreErrNotPackage =>
      'Este não é um arquivo de transferência do LifeOS. Nada foi alterado.';

  @override
  String get xferRestoreErrNewer =>
      'Este arquivo foi criado por uma versão mais recente do LifeOS. Atualize o app neste celular e tente novamente. Nada foi alterado.';

  @override
  String get xferRestoreErrDamaged =>
      'O arquivo está incompleto ou danificado. Copie-o novamente do celular antigo. Nada foi alterado.';

  @override
  String get xferRestoreErrHasData =>
      'Este celular já tem dados do LifeOS, então nada foi substituído. A transferência de dados só funciona em um celular sem dados.';

  @override
  String get xferRestoreErrStorage =>
      'Não foi possível ler agora o armazenamento seguro do celular. Nada foi alterado. Tente novamente em instantes.';

  @override
  String get xferRestoreErrPlacement =>
      'A transferência dos seus dados foi interrompida. Seus arquivos estão seguros. Feche o LifeOS completamente e abra-o de novo; ela continuará.';

  @override
  String get xferRestoreErrPending =>
      'Já há uma transferência em andamento. Feche o LifeOS completamente e abra-o de novo para continuá-la.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Não foi possível mover seus dados. Nada foi excluído. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Seus dados estão neste celular';

  @override
  String get xferRestoreDoneBody =>
      'Feche o LifeOS completamente e abra-o de novo para continuar.';

  @override
  String get xferRestoreAsideNote =>
      'Os arquivos deste celular que não puderam ser lidos foram colocados de lado, não excluídos.';

  @override
  String get xferResumeFailedTitle => 'A transferência foi interrompida';

  @override
  String get xferResumeFailedBody =>
      'O LifeOS não conseguiu terminar de mover seus dados. Nada foi excluído. Você pode tentar novamente ou desistir desta transferência e abrir o app normalmente.';

  @override
  String get xferResumeAbandon => 'Desistir desta transferência';

  @override
  String get xferLegacyTitle => 'Backups antigos sem criptografia';

  @override
  String xferLegacyBody(int count) {
    return 'Arquivos de backup antigos de versões anteriores: $count. Eles estão guardados neste celular sem criptografia e contêm registros em texto simples.';
  }

  @override
  String get todayPriorityTitle => 'Precisa de atenção';

  @override
  String get todayPriorityWhyNow => 'Por que agora';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$kind: atrasado há $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: hoje';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: amanhã';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$kind: em $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'A garantia termina hoje';

  @override
  String get todayPriorityWarrantyTomorrow => 'A garantia termina amanhã';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'A garantia termina em $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'O que você escreveu';

  @override
  String get todayPrioritySheetType => 'Tipo';

  @override
  String get todayPrioritySheetDate => 'Data';

  @override
  String get todayPrioritySheetSource => 'Fonte';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmado em';

  @override
  String get todayPrioritySourceUserManual => 'Digitado por você';

  @override
  String get todayPrioritySourceImportCsv => 'Importação de CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Dados de saúde';

  @override
  String get todayPrioritySourceCalendar => 'Calendário';

  @override
  String get todayPrioritySourcePhotoOcr => 'Leitura de foto';

  @override
  String get todayPrioritySourceParsedAi => 'Lido do seu texto';

  @override
  String xferLegacyHint(String feature) {
    return 'Quer guardar uma cópia? Primeiro crie um arquivo criptografado com “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Excluir';

  @override
  String get xferLegacyKeep => 'Manter por enquanto';

  @override
  String get xferLegacyConfirmTitle => 'Excluir os arquivos de backup antigos?';

  @override
  String get xferLegacyConfirmBody =>
      'Eles serão excluídos deste celular e não poderão ser recuperados.';

  @override
  String get xferLegacyDeleted => 'Arquivos de backup antigos excluídos.';

  @override
  String get xferLegacyShared =>
      'Esses arquivos também podem conter registros de outras pessoas que usaram o aplicativo neste celular.';

  @override
  String get xferLegacyOnlyCopy =>
      'Um desses arquivos pode conter registros que não estão no aplicativo. Se você o excluir, esses registros serão perdidos para sempre.';

  @override
  String get xferLegacyReview => 'Ver';

  @override
  String get xferLegacyDeleteFailed =>
      'Não foi possível excluir os arquivos de backup antigos. Tente novamente.';

  @override
  String get xferDeviceBackupNotice =>
      'O backup do seu celular (iCloud ou Google) não inclui seus dados do LifeOS. Antes de trocar de celular, crie aqui um arquivo de transferência. As linhas do diário de gratidão ainda não estão nesse arquivo.';

  @override
  String xferBackupNotice(String feature) {
    return 'Novos backups em texto simples não são mais criados. Para fazer backup ou levar seus dados, use “$feature” em Configurações.';
  }

  @override
  String get memoryAskEntry => 'Perguntar aos meus registros';

  @override
  String get memoryAskHint => 'ex.: Quais contas venciam no mês passado?';

  @override
  String get memoryAskSend => 'Perguntar';

  @override
  String get memoryNotUnderstood =>
      'Não entendi. Você pode perguntar coisas como:';

  @override
  String get memoryExampleBill => 'Quais contas venciam no mês passado?';

  @override
  String get memoryExampleWarranty => 'Tenho alguma garantia perto de acabar?';

  @override
  String get memoryExampleAppointment => 'Tenho compromissos esta semana?';

  @override
  String get memoryUnreadable =>
      'Não consegui ler seus registros agora, então não posso responder. Tente de novo mais tarde.';

  @override
  String get memoryUnsupported =>
      'Ainda não consigo responder isso com seus registros. Gastos, receitas, totais e dados de saúde não estão incluídos.';

  @override
  String get memoryTopicBill => 'conta';

  @override
  String get memoryTopicAppointment => 'compromisso';

  @override
  String get memoryTopicWarranty => 'garantia';

  @override
  String get memoryPeriodAll => 'Todas as datas';

  @override
  String get memoryPeriodToday => 'Hoje';

  @override
  String get memoryPeriodTomorrow => 'Amanhã';

  @override
  String get memoryPeriodThisWeek => 'Esta semana';

  @override
  String get memoryPeriodLastWeek => 'Semana passada';

  @override
  String get memoryPeriodThisMonth => 'Este mês';

  @override
  String get memoryPeriodLastMonth => 'Mês passado';

  @override
  String get memoryPeriodUpcoming => 'Próximos (de hoje até 30 dias depois)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Próximos $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Últimos $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Período: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros ($topic)',
      one: '1 registro ($topic)',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Sim';

  @override
  String memoryNoneInRange(String topic) {
    return 'Você não tem registros confirmados ($topic) neste período.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Você ainda não confirmou registros ($topic), então não sei.';
  }

  @override
  String get memoryLimitsTitle => 'Limites';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Só contam os registros que você confirmou.';

  @override
  String get memoryLimitBillNoPayment =>
      'As contas não guardam o status de pagamento, então não sei dizer quais foram pagas.';

  @override
  String get memoryLimitWarrantyEnd =>
      'A data salva de uma garantia é tratada como a data de término.';

  @override
  String get memorySourcesTitle => 'Registros de origem';

  @override
  String get memoryItemAmount => 'Valor';

  @override
  String get settingsStreakShowTitle => 'Mostrar sequências';

  @override
  String get settingsStreakShowSub =>
      'Desativado por padrão. Um único dia perdido não quebra a sequência.';

  @override
  String get settingsStreakPauseTitle => 'Pausar sequências';

  @override
  String get settingsStreakPauseSub =>
      'Dias pausados não quebram nem contam para sua sequência. Desative para retomar.';

  @override
  String get todayFocusTitle => 'Prioridades de Hoje';

  @override
  String get todayFocusSub => 'Escolha o que vem primeiro em Hoje';

  @override
  String get todayFocusIntro =>
      'Escolha o que você quer ver primeiro em Hoje. Se deixar vazio, Hoje usa a ordem geral.';

  @override
  String get todayFocusAreaBills => 'Faturas';

  @override
  String get todayFocusAreaAppointments => 'Compromissos';

  @override
  String get todayFocusAreaWarranties => 'Garantias';

  @override
  String get todayFocusGeneralHint =>
      'Nenhuma escolha: Hoje usa a ordem geral.';

  @override
  String get todayFocusSave => 'Salvar';

  @override
  String get todayFocusSaved => 'Prioridades salvas';

  @override
  String get todayFocusOnbTitle => 'O que Hoje deve destacar? (opcional)';

  @override
  String get nehirAxisPast => 'Passado';

  @override
  String get nehirAxisNow => 'Agora';

  @override
  String get nehirAxisFuture => 'Em breve';

  @override
  String get nehirAxisDayEnd => 'Fim do dia';

  @override
  String get nehirAxisTimed => 'Com horário';

  @override
  String nehirTomorrowRows(int n) {
    return 'Amanhã · $n itens';
  }

  @override
  String get nehirTomorrowNone => 'Amanhã · nada planejado';

  @override
  String get nehirEmptyPlan => 'Nada planejado para hoje.';

  @override
  String get nehirSaySomething => 'Você pode dizer:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'Algum aparelho com a garantia vencendo em breve?';

  @override
  String get nehirMood => 'Humor';

  @override
  String get nehirJournalHint => 'Diário… o que você tem em mente?';

  @override
  String get nehirJournalSave => 'Salvar';

  @override
  String get nehirJournalSaved => 'Diário salvo';

  @override
  String get nehirJournalReadOnly =>
      'O diário só pode ser escrito hoje; este dia é somente leitura.';

  @override
  String get nehirJournalNone => 'Não há diário para este dia.';

  @override
  String get nehirMore => 'Mais';

  @override
  String get nehirArchive => 'Arquivo — dias passados';

  @override
  String get nehirPrograms => 'Programas';

  @override
  String get nehirAiJournal => 'Diário com IA';

  @override
  String get nehirZReport => 'Relatório Z';

  @override
  String get nehirQuickTooltip => 'Registro rápido';

  @override
  String get nehirQuickTitle => 'Registro rápido';

  @override
  String get nehirQuickNote =>
      'Entrada manual. Caminho principal: conte ou pergunte.';

  @override
  String get nehirSummaryTitle => 'Resumo do dia';

  @override
  String get nehirSummaryNone => 'Nada registrado neste dia.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rotinas: $done de $total concluídas';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Registros confirmados: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Água: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Água';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'A água só pode ser adicionada hoje.';

  @override
  String get nehirJumpTomorrow => 'Amanhã';

  @override
  String get nehirJumpNextWeek => 'Próxima semana';

  @override
  String get nehirJumpNextMonth => 'Próximo mês';

  @override
  String get nehirJumpClose => 'Fechar';

  @override
  String get nehirPrevMonth => 'Mês anterior';

  @override
  String get nehirNextMonth => 'Próximo mês';

  @override
  String get nehirPrevWeek => 'Semana anterior';

  @override
  String get nehirNextWeek => 'Próxima semana';

  @override
  String get nehirWeeklySummary => 'Resumo semanal';

  @override
  String get nehirMonthlyDigest => 'Resumo mensal';

  @override
  String get nehirCellToday => 'hoje';

  @override
  String get nehirAmendKeepsOld =>
      'O valor antigo permanece no histórico de edições.';

  @override
  String get nehirAmendSaved =>
      'Correção salva; o valor antigo está no histórico.';

  @override
  String get nehirAmendFailed =>
      'Não foi possível salvar a correção; o registro não mudou.';

  @override
  String get nehirAmendNotForKind =>
      'Registros de medições e de finanças também são gravados em outras telas, por isso não podem ser corrigidos aqui; edite-os na tela correspondente.';

  @override
  String get nehirAmendFuture =>
      'Um registro concluído (recibo) não pode ser movido para uma data futura.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações hoje',
      one: '1 transação hoje',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros de saúde hoje',
      one: '1 registro de saúde hoje',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas ativas',
      one: '1 rotina ativa',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Abre a tela da área existente; seus registros continuam onde estão.';

  @override
  String get importPdfFormatNote =>
      'Extratos em PDF com texto selecionável também são lidos no seu dispositivo; PDFs digitalizados não são compatíveis.';

  @override
  String get importPdfNoText =>
      'Nenhum texto encontrado neste PDF. Ele pode ser uma digitalização, e o LifeOS não faz OCR.';

  @override
  String get importPdfNoRows =>
      'Nenhuma linha com data e valor foi encontrada neste PDF.';

  @override
  String get importPdfEncrypted =>
      'Este PDF está protegido por senha ou criptografado; remova a proteção e tente novamente.';

  @override
  String get importPdfUnreadable =>
      'Não foi possível ler este PDF; o arquivo pode estar danificado.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Este PDF tem mais de $max páginas; divida-o e tente novamente.';
  }

  @override
  String get nehirChangesTitle => 'Mudanças';

  @override
  String get nehirChangesPeriodLabel => 'Período';

  @override
  String get nehirChangesPeriodWeek => 'Última semana';

  @override
  String get nehirChangesPeriodMonth => 'Este mês';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias com registros neste período',
      one: '1 dia com registros neste período',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Fonte: registros de medições';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fonte: $count dias em comum',
      one: 'Fonte: 1 dia em comum',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Confiança: contada a partir dos registros';

  @override
  String get nehirChangesConfStrong => 'Confiança: alta';

  @override
  String get nehirChangesConfCandidate => 'Confiança: candidata';

  @override
  String get nehirChangesRelationLabel => 'Possível relação (não causal)';

  @override
  String get nehirChangesNoDiff =>
      'A comparação com o período anterior ainda não está disponível; aqui aparece apenas o que pode ser contado a partir dos registros.';

  @override
  String get nehirChangesEmpty =>
      'Não há registros para mostrar neste período. Eles aparecem aqui conforme você adiciona registros.';

  @override
  String get nehirChangesMismatchLabel => 'Inconsistência';

  @override
  String get lifeStringsChatAdd => 'Adicionar no chat';

  @override
  String get lifeStringsChatReply => 'Responder no chat';

  @override
  String get lifeStringsChatFix => 'Corrigir no chat';

  @override
  String get lifeStringsChatAsk => 'Perguntar no chat';

  @override
  String get lifeStringsNotMedical => 'Isto não é aconselhamento médico.';

  @override
  String get lifeStringsNotInvestment =>
      'Isto não é aconselhamento de investimento.';

  @override
  String get lifeStringsCorrelationNote =>
      'Os padrões são correlações, não causas. Não é um diagnóstico nem um conselho, apenas um sinal que vale a pena acompanhar.';

  @override
  String get lifeStringsToday => 'Hoje';

  @override
  String get lifeStringsGoalsLabel => 'Metas de hoje';

  @override
  String get lifeStringsSearch => 'Buscar';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tarefas concluídas: $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Tarefas diárias';

  @override
  String get lifeStringsWaterName => 'Água';

  @override
  String get lifeStringsCaloriesIn => 'Calorias consumidas';

  @override
  String lifeStringsTasksValue(int done, int total) {
    return '$done / $total tarefas';
  }

  @override
  String get lifeStringsRoutines => 'Rotinas';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total concluídas';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Ainda não há rotinas.';

  @override
  String get lifeStringsTasksTitle => 'Tarefas de hoje';

  @override
  String get lifeStringsDiscover => 'Descobrir';

  @override
  String lifeStringsAreaCount(int n) {
    return '$n áreas';
  }

  @override
  String get lifeStringsInsights => 'Percepções';

  @override
  String get lifeStringsPatternsTag => 'Padrão';

  @override
  String get lifeStringsInsightTag => 'Percepção';

  @override
  String get lifeStringsSuggestionTag => 'Sugestão';

  @override
  String get yasamStringsSections => 'Sections';

  @override
  String get yasamStringsAlignmentBarLabel => 'Today\'s alignment';

  @override
  String get yasamStringsGoalIntroTitle => 'Goal setting has left the screen';

  @override
  String get yasamStringsGoalIntroBody =>
      'Setting goals by chat is coming soon. For now this screen shows your saved goals.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Setting a goal is not a medical or psychological assessment. If you are thinking of harming yourself, chat points you to a helpline; in an emergency call your local emergency number.';

  @override
  String get yasamStringsGoalsSaved => 'Saved goals';

  @override
  String get yasamStringsGoalsNoneSaved => 'No saved goals yet.';

  @override
  String get yasamStringsHabitsTitle => 'Your habits';

  @override
  String get yasamStringsHabitsEmpty => 'No habits yet.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n d';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Done today';

  @override
  String get yasamStringsHabitNotYet => 'Not yet today';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Week $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Goals';

  @override
  String get yasamStringsQpEmptyBody => 'There is no plan for this quarter.';

  @override
  String get yasamStringsQpTimeline => 'Milestones';

  @override
  String get yasamStringsQpNoMilestones => 'No milestones yet.';

  @override
  String get benStringsSettingsTitle => 'Me';

  @override
  String get benStringsForget => 'Forget';

  @override
  String get benStringsAddFact => 'Add';

  @override
  String get benStringsSelected => 'Selected';

  @override
  String get benStringsProfileSummaryLabel => 'Profile summary';

  @override
  String get benStringsSaving => 'Saving';

  @override
  String get benStringsPlanSelected => 'selected';

  @override
  String get benStringsPlanNotSelected => 'not selected';

  @override
  String get benStringsLastBackup => 'Last backup';

  @override
  String get benStringsNoBackupYet => 'No backup yet';

  @override
  String get benStringsOnThisDevice => 'On this device';

  @override
  String get benStringsDays7 => '7 days';

  @override
  String get benStringsDays30 => '30 days';

  @override
  String get benStringsArchivedSection => 'Archived';

  @override
  String get benStringsSupportSection => 'Support';

  @override
  String get benStringsExportSection => 'Export';

  @override
  String get benStringsLogsLevelSection => 'Level';

  @override
  String get benStringsLogsActionsSection => 'Actions';

  @override
  String get benStringsLogsEntriesSection => 'Entries';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Gratitude journal';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Last 7 days';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    return '$n notes';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Yesterday';

  @override
  String get yasamStringsGratitudeEmpty => 'No gratitude notes yet.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditation';

  @override
  String get yasamStringsBreathingScreenTitle => 'Breathing';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Lifestyle activities';

  @override
  String get yasamStringsStatusTodo => 'To do';

  @override
  String get yasamStringsStatusInProgress => 'In progress';

  @override
  String get yasamStringsStatusCompleted => 'Done';

  @override
  String get yasamStringsStatusDropped => 'Dropped';

  @override
  String get yasamStringsJournalNoEntry => 'No entry for today.';

  @override
  String get yasamStringsJournalRecent => 'Recent entries';

  @override
  String get yasamStringsJournalCaffeine => 'Caffeine (cups)';

  @override
  String get yasamStringsJournalAlcohol => 'Alcohol (units)';

  @override
  String get yasamStringsJournalScreen => 'Screen time';

  @override
  String get yasamStringsJournalOutdoor => 'Time outdoors';

  @override
  String get yasamStringsJournalSocial => 'Social contacts';

  @override
  String get yasamStringsJournalStress => 'Stress level';

  @override
  String get yasamStringsJournalNotes => 'Note';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m min';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '${h}h $r min';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '${h}h';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Character';

  @override
  String get yasamStringsVisionScreenTitle => 'Vision';

  @override
  String get yasamStringsVisionEmpty => 'No vision written yet.';

  @override
  String get yasamStringsAreaHealth => 'Health';

  @override
  String get yasamStringsAreaWealth => 'Money';

  @override
  String get yasamStringsAreaRelationships => 'Relationships';

  @override
  String get yasamStringsAreaGrowth => 'Growth';

  @override
  String get yasamStringsAreaContribution => 'Contribution';

  @override
  String get yasamStringsAreaLifestyle => 'Lifestyle';

  @override
  String get yasamStringsProjectScreenTitle => 'Project';

  @override
  String get yasamStringsProjectNoSteps => 'No steps yet.';

  @override
  String get yasamStringsProjectSteps => 'Steps';

  @override
  String get yasamStringsFreedomScreenTitle => 'Freedom calculator';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Applying a template by chat is coming soon.';

  @override
  String get financeForecastTitle => 'Próximos 30/90 dias';

  @override
  String get financeForecastRowSub => 'Estimativa a partir dos seus registros';

  @override
  String get financeForecastRange30 => '30 dias';

  @override
  String get financeForecastRange90 => '90 dias';

  @override
  String get financeForecastLoad => 'Assinaturas e contas';

  @override
  String get financeForecastIncome => 'Receitas previstas';

  @override
  String get financeForecastVar => 'Gastos do dia a dia estimados';

  @override
  String get financeForecastNet => 'Líquido';

  @override
  String financeForecastSkipped(int count) {
    return 'Fora da estimativa: $count (sem data ou período utilizável)';
  }

  @override
  String get financeForecastEmptyTitle => 'Ainda não há nada para estimar';

  @override
  String get financeForecastEmptyBody =>
      'Adicione assinaturas ou receitas com data de vencimento e alguns dias de gastos, e uma estimativa aparecerá aqui.';

  @override
  String get financeForecastDisclaimer =>
      'Isto é uma estimativa, não uma certeza. Baseia-se nos seus registros salvos e nos gastos anteriores.';

  @override
  String get financeForecastError => 'Não foi possível carregar a estimativa.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Intervalo provável: de $low a $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Um intervalo com base nos seus gastos do dia a dia nos últimos 90 dias. É uma estimativa, a realidade pode variar.';

  @override
  String get chatClose => 'Fechar chat';

  @override
  String get chatGuide =>
      'Escreva, diga ou fotografe o que você fez hoje; o LifeOS registra. Você também pode perguntar sobre seus registros aqui.';

  @override
  String get chatHint => 'Mensagem';

  @override
  String get chatHintAiOff => 'Escreva agora; processado depois';

  @override
  String get chatAiOffTitle => 'A IA está desativada agora';

  @override
  String get chatAiOffBody =>
      'Salvei o que você escreveu como nota. Quando a IA estiver ativada, vou transformá-la em registro e pedir sua aprovação.';

  @override
  String chatPending(int n) {
    return '$n nota(s) pendente(s)';
  }

  @override
  String chatPendingReady(int n) {
    return 'A IA está ativada. Transformo suas $n nota(s) pendente(s) em registros?';
  }

  @override
  String get chatProcessNow => 'Processar agora';

  @override
  String get chatAdd => 'Adicionar';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Recibo';

  @override
  String get chatGallery => 'Galeria';

  @override
  String get chatPhotoReceived =>
      'Recebi sua foto. A leitura de registros a partir de imagens ainda não está conectada; diga o que ela mostra e eu registro.';

  @override
  String get chatPhotoLost =>
      'Não foi possível guardar uma foto que você escolheu antes de o app fechar. Escolha de novo se ainda precisar.';

  @override
  String get chatTemporaryStart => 'Iniciar um chat temporário';

  @override
  String get chatTemporaryEnd => 'Encerrar o chat temporário';

  @override
  String get chatTemporaryBanner =>
      'Chat temporário: quando você sai, nada dele fica neste telefone. O que você mesmo salva fica, sem estas palavras.';

  @override
  String get chatTemporaryToPhone =>
      'Suas palavras não vão para ninguém: são lidas só neste telefone.';

  @override
  String get chatTemporaryToAi =>
      'Suas palavras vão para a IA on-line só quando você concorda para cada mensagem. O servidor do LifeOS não guarda texto nem uma impressão digital dele; para o seu limite diário guarda só, de cada solicitação, a conta, o identificador, a sessão, o horário, o tipo, o plano, a tabela de preços, o tamanho em tokens, o custo e se ela terminou.';

  @override
  String get chatTemporaryNotKept =>
      'Não guardado: um chat temporário não guarda nada para depois. Diga de novo em um chat normal se quiser salvar.';

  @override
  String get chatVoiceStart => 'Ditar';

  @override
  String get chatVoiceStop => 'Parar de ouvir';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatCandidates(int n) {
    return 'Encontrei $n registro(s). Vou salvá-los quando você aprovar:';
  }

  @override
  String get chatApprove => 'Aprovar';

  @override
  String get chatFix => 'Editar';

  @override
  String chatApplied(int n) {
    return '$n registro(s) salvo(s).';
  }

  @override
  String get chatNothingApplied =>
      'Não foi possível salvar nada. Seu texto foi mantido; tente novamente.';

  @override
  String get chatFixHint => 'Edite a mensagem e envie de novo.';

  @override
  String get chatFixKeptPending =>
      'A caixa já tem texto; sua nota pendente foi mantida.';

  @override
  String get chatDeleteNote => 'Excluir nota';

  @override
  String get chatNoRecords =>
      'Não consegui transformar isso em registro. Pode dar um pouco mais de detalhe?';

  @override
  String get chatThinking => 'Pensando…';

  @override
  String get chatUnknownRow => 'Não entendido';

  @override
  String get chatSaveFailed =>
      'Não consegui salvar a nota. Seu texto foi mantido; tente de novo.';

  @override
  String get chatTwinSkipped =>
      'Já existe um registro semelhante; não foi adicionado de novo.';

  @override
  String get chatFailedBeforeWrite =>
      'Não foi possível processar. Nada foi salvo.';

  @override
  String get chatKindWater => 'água';

  @override
  String get chatKindSleep => 'sono';

  @override
  String get chatKindExpense => 'despesa';

  @override
  String get chatKindIncome => 'receita';

  @override
  String get chatKindMood => 'humor';

  @override
  String get chatKindRecord => 'registro';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => 'R\$ 120 mercado';

  @override
  String get chatExampleIncome => 'R\$ 3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Preciso da quantidade exata para registrar ($names). Nenhum registro foi salvo; pode escrever de novo com a quantidade? Exemplo: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Você escreveu: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'A redação parece incerta (negada, passada ou futura?). Confira o texto original e aprove só se estiver certo.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (unidade não informada; salvo como $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valor de exame: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: valor não informado';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: o número não está claro (separador decimal?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: a unidade não é $unit; não converto unidades';
  }

  @override
  String chatAskLab(String parts) {
    return 'Um registro de exame precisa de valor e unidade claros. Nada foi salvo. $parts. Exemplo: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'manhã';

  @override
  String get chatTimingNoon => 'meio-dia';

  @override
  String get chatTimingEvening => 'noite';

  @override
  String get chatMedKindSupplement => 'Suplemento';

  @override
  String get chatMedKindMedication => 'Medicamento';

  @override
  String get chatFreqWeekly => 'semanal';

  @override
  String get chatFreqDaily => 'diário';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plano de $kind: $name · $dose · $freq$timing · início: hoje';
  }

  @override
  String chatMedExists(String name) {
    return '$name já está no seu plano; não foi adicionado de novo.';
  }

  @override
  String get chatHabitFreqDaily => 'todo dia';

  @override
  String chatHabitFreqWeekly(int n) {
    return '$n dias por semana';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Novo hábito: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'O hábito $name já existe; não foi adicionado de novo.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Hábito feito: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name já está marcado hoje; não escrevi nada.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nova meta: $title · valor-alvo: $target · área: vida';
  }

  @override
  String chatGoalExists(String title) {
    return 'A meta $title já está no plano; não foi adicionada de novo.';
  }

  @override
  String get chatGoalNoPlan =>
      'Não há plano trimestral ativo; crie um primeiro (ex.: create 2026 Q4 plan). Não escrevi nada.';

  @override
  String get chatGoalPlanFull =>
      'O plano ativo já tem 4 metas; não adicionei outra.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plano trimestral: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'jan–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'abr–jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'jul–set $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'out–dez $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Já existe um plano para $title (ou um sobreposto); não foi adicionado de novo.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Diário de gratidão (hoje, linha $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'O diário de gratidão de hoje já tem 3 linhas; não sobrescrevi.';

  @override
  String get chatGratitudeExists =>
      'Essa linha já está no diário de gratidão de hoje; não foi adicionada de novo.';

  @override
  String chatMixedLife(String parts) {
    return 'Há mais de uma entrada em uma só mensagem; não escrevi nenhuma. Envie estas separadamente: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: dose não informada';
  }

  @override
  String get chatAskMedNoName => 'nome não informado';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: frequência não informada (diária / semanal)';
  }

  @override
  String get chatAskHabitNoName => 'nome do hábito não informado';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: quantos dias por semana (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'não encontrei um hábito com esse nome';

  @override
  String get chatAskGoalNoName => 'nome da meta não informado';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: o valor-alvo não está escrito como um único número (ex.: 12 livros)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'qual trimestre? (ex.: create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'texto de gratidão não informado (ex.: gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Faltam alguns detalhes. Nada foi salvo. $parts. Exemplo: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: pense no último mês. Vou fazer 10 perguntas; responda a cada uma com um número de 0 a 4 ou com as palavras ($scale). Escreva \"cancel\" para parar. Isto não é um diagnóstico nem uma interpretação médica.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pergunta $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Não consegui ler isso como resposta; nada foi salvo. Escreva um número de 0 a 4 ou uma das opções. Vou repetir a mesma pergunta.';

  @override
  String get chatPssCancelled => 'PSS-10 cancelado. Nada foi salvo.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 concluído. Total: $total/40. Vou salvar quando você aprovar:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Item $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (os itens 4, 5, 7 e 8 têm pontuação invertida)';
  }

  @override
  String get chatEditKindMed => 'plano de medicamento/suplemento';

  @override
  String get chatEditKindHabit => 'hábito';

  @override
  String get chatEditKindGoal => 'meta';

  @override
  String get chatEditKindGratitude => 'linha de gratidão';

  @override
  String get chatEditKindWater => 'registro de água';

  @override
  String get chatEditKindSleep => 'registro de sono';

  @override
  String get chatEditKindExpense => 'registro de despesa';

  @override
  String get chatEditKindIncome => 'registro de receita';

  @override
  String get chatEditKindMood => 'registro de humor';

  @override
  String get chatEditKindLab => 'registro de exame';

  @override
  String get chatEditKindPlan => 'plano trimestral';

  @override
  String get chatEditAnyKind => 'registro editável';

  @override
  String get chatEditBulk =>
      'Não excluo em massa. Indique um registro (ex.: “delete the last medication”) ou apague todos os dados em Ajustes. Não excluí nada.';

  @override
  String get chatEditLastUntracked =>
      'O último registro que escrevi é de um tipo que não posso excluir pelo chat (água, sono, despesa, humor, exames…); não excluí nenhum outro. Exclua-o na tela correspondente. Não alterei nada.';

  @override
  String get chatEditMulti =>
      'Você citou mais de um tipo; qual? Diga um só tipo. Não alterei nada.';

  @override
  String get chatEditNeedKind =>
      'O que devo corrigir? Diga o tipo (ex.: “make the goal 12”, “make the dose 10 mg”). Não alterei nada.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Não posso excluir $kind pelo chat: ele é gravado em vários lugares e não pode ser revertido com segurança. Exclua-o na tela correspondente. Não alterei nada.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Não posso corrigir $kind pelo chat: ele é gravado em vários lugares e não pode ser revertido com segurança. Corrija-o na tela correspondente. Não alterei nada.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Não encontrei nenhum item ($kind) que eu tenha escrito pelo chat nesta sessão. Não alterei nada.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Há mais de um registro; qual devo excluir? Responda com um número ou nome (ou “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Há mais de um registro; qual devo corrigir? Responda com um número ou nome (ou “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Não entendi a escolha; não alterei nada. Diga de novo se quiser.';

  @override
  String get chatEditCancelled => 'Certo, cancelado; não alterei nada.';

  @override
  String get chatEditChanged =>
      'Esse registro não existe mais ou mudou desde então; não mexi nele.';

  @override
  String get chatEditHabitHasLogs =>
      'Este hábito tem dias marcados; excluí-lo os apagaria de forma irreversível. Exclua-o na tela de Hábitos. Não mexi nele.';

  @override
  String get chatEditGoalProgress =>
      'Esta meta tem progresso; excluí-la o apagaria. Exclua-a na tela de Metas. Não mexi nela.';

  @override
  String get chatEditNeedDose =>
      'Escreva a nova dose com a unidade (ex.: “make the dose 10 mg”). Não alterei nada.';

  @override
  String get chatEditNeedNumber =>
      'Escreva o novo valor como um único número (ex.: “make the goal 12”). Não alterei nada.';

  @override
  String get chatEditDeleteTitle =>
      'Você confirma a exclusão deste registro? Não dá para desfazer:';

  @override
  String get chatEditFixTitle => 'Você confirma esta alteração?';

  @override
  String get chatConfirmDelete => 'Excluir';

  @override
  String get chatConfirmFix => 'Alterar';

  @override
  String get chatCancelEdit => 'Cancelar';

  @override
  String get chatDeletedOk => 'Excluído.';

  @override
  String get chatFixedOk => 'Alterado.';

  @override
  String get chatEditNotDone =>
      'Nada mudou: o registro não existe mais ou mudou desde então.';

  @override
  String chatDelRow(String item) {
    return 'Será excluído: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Dado de saúde: removido permanentemente do seu plano de medicação. Isto não é aconselhamento médico; fale com seu médico antes de parar um medicamento.';

  @override
  String get chatDelTracesRow =>
      'Tudo o que deriva dele (totais do dia, registros associados) é excluído em conjunto. Não dá para desfazer.';

  @override
  String get chatEditBlocked =>
      'Não excluí nada: no mesmo registro há uma nota ou fatores seus. Exclua pela tela dele.';

  @override
  String get chatEraseUnfinished =>
      'A exclusão começou, mas não terminou. O restante continua na próxima vez que o app for aberto.';

  @override
  String get chatEraseNotStarted =>
      'Não consegui iniciar a exclusão; nada foi excluído. Você pode tentar de novo.';

  @override
  String get chatEraseGone =>
      'Este registro não existe mais ou foi alterado depois.';

  @override
  String chatFixRow(String item, String to) {
    return 'Vai mudar: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Filme / série';

  @override
  String get chatLifestyleCatRead => 'Livro';

  @override
  String get chatLifestyleCatPlay => 'Jogo';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'concluído';

  @override
  String get chatLifestyleStatusProgress => 'em andamento';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lista de estilo de vida: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” já está na sua lista de estilo de vida; não adicionei de novo.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Não entendi o título, então não salvei nada. Exemplo: assisti Severance · comecei a ler Dune · hobby: xadrez';

  @override
  String get chatEditKindLifestyle => 'registro de estilo de vida';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Não consigo editar um registro de estilo de vida pelo chat. Exclua e adicione de novo com os dados certos. Não alterei nada.';

  @override
  String get backupFileUnusable =>
      'Não foi possível usar este arquivo de backup. Verifique o arquivo e tente novamente.';

  @override
  String get fullExportRowTitle => 'Baixar todos os meus dados (legíveis)';

  @override
  String get fullExportIntro =>
      'Receba um arquivo ZIP com todos os seus dados em arquivos simples e legíveis. Serve para ler seus dados e levá-los para outro lugar; ele não pode ser restaurado no app.';

  @override
  String get fullExportWarning =>
      'Este arquivo não é criptografado. Ele contém seus dados de saúde e finanças. Tenha cuidado com onde o salva e para quem o envia.';

  @override
  String get fullExportButton => 'Criar e compartilhar o arquivo';

  @override
  String get fullExportWorking => 'Preparando seu arquivo…';

  @override
  String get fullExportError =>
      'Não foi possível criar o arquivo. Nada foi alterado. Tente novamente.';

  @override
  String get fullExportReadme =>
      'LifeOS - exportação legível de todos os seus dados\n==================================================\nEste ZIP é uma cópia simples e SEM CRIPTOGRAFIA dos seus dados, feita para você poder lê-los e levá-los para outro lugar. Ele contém informações de saúde e finanças: guarde-o com cuidado.\n- manifest.json lista cada arquivo, o número de linhas e o que ficou de fora e por quê.\n- db/<tabela>.json: um array JSON por tabela do banco de dados.\n- boxes/<caixa>.json: um array JSON de pares de chave e valor por caixa de armazenamento do app.\n- Segredos, chaves, caches e registros do sistema NÃO estão incluídos (veja o manifesto).\n- Este arquivo não pode ser restaurado no app. Para isso, use o arquivo de transferência criptografado.\n';

  @override
  String get consentTitle => 'Permissões';

  @override
  String get consentRequiredBadge => 'Necessário para esta solicitação';

  @override
  String get consentAiTitle => 'Envio para a IA';

  @override
  String get consentAiBody =>
      'O texto que você escreve é enviado pelo servidor do LifeOS ao provedor de IA para responder a você ou transformá-lo em registros. Ele pode incluir dados de saúde ou outras informações sensíveis que você escreveu e é processado nos Estados Unidos. Depois de enviado, não pode ser recuperado.';

  @override
  String get consentAiGrant => 'Permitir o envio para a IA';

  @override
  String get consentAiWithdraw => 'Retirar a permissão de IA';

  @override
  String get consentAiReconsent => 'Confirmar a permissão de IA novamente';

  @override
  String get consentHealthTitle => 'Dados de saúde';

  @override
  String get consentHealthBody =>
      'Você permite que os dados da sua plataforma de saúde sejam processados no app.';

  @override
  String get consentHealthGrant => 'Permitir dados de saúde';

  @override
  String get consentHealthWithdraw => 'Retirar a permissão de saúde';

  @override
  String get consentHealthReconsent =>
      'Confirmar a permissão de saúde novamente';

  @override
  String get consentCrashTitle => 'Relatórios de falhas';

  @override
  String get consentCrashBody =>
      'Quando o app falha, um relatório técnico sem conteúdo pessoal é enviado.';

  @override
  String get consentCrashGrant => 'Permitir relatórios de falhas';

  @override
  String get consentCrashWithdraw =>
      'Retirar a permissão de relatórios de falhas';

  @override
  String get consentCrashReconsent =>
      'Confirmar a permissão de relatórios de falhas novamente';

  @override
  String get consentExternalTitle => 'Acesso externo de IA';

  @override
  String get consentExternalBody =>
      'Você permite que uma ferramenta de IA externa acesse os resumos que escolher.';

  @override
  String get consentExternalGrant => 'Permitir acesso externo';

  @override
  String get consentExternalWithdraw => 'Retirar a permissão de acesso externo';

  @override
  String get consentExternalReconsent =>
      'Confirmar a permissão de acesso externo novamente';

  @override
  String get consentNotNow => 'Agora não';

  @override
  String get consentStatusNotAsked => 'Desativado';

  @override
  String get consentStatusGranted => 'Ativado';

  @override
  String get consentStatusWithdrawn => 'Retirado';

  @override
  String get consentStatusNeedsReconsent => 'O texto mudou, confirme novamente';

  @override
  String get consentStatusOtherAccount => 'Desativado para esta conta';

  @override
  String get consentScopeFinance => 'Textos de finanças';

  @override
  String get consentScopeRelationships => 'Notas de relacionamentos';

  @override
  String get consentAiTasksTitle => 'Recursos de IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Registros a partir do diário';

  @override
  String get consentTaskMetricsExtract => 'Registros a partir das medições';

  @override
  String get consentTaskOpen => 'Ativado';

  @override
  String get consentTaskClosed => 'Desativado';

  @override
  String get consentExtractionNeedsBoth =>
      'Este recurso precisa das permissões de saúde e de finanças juntas; se faltar uma, ele fica desativado.';

  @override
  String get consentGrantFinance => 'Permitir textos de finanças';

  @override
  String get consentGrantRelationships => 'Permitir notas de relacionamentos';

  @override
  String get consentOutcomeSignedOut =>
      'Entre primeiro para usar esta permissão.';

  @override
  String get consentOutcomeStorageFailed =>
      'Não foi possível salvar a decisão; a permissão não foi ativada.';

  @override
  String get consentOutcomeServerPending =>
      'Salvo, mas não chegou ao servidor; haverá nova tentativa quando o app for reaberto, quando você entrar de novo ou quando esta tela for aberta.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'A permissão foi desativada, mas o registro não pôde ser guardado; confira de novo quando o app for reaberto.';

  @override
  String get privacyConsentCardTitle => 'Permissões';

  @override
  String get privacyConsentCardBody =>
      'Veja e altere o que o LifeOS pode fazer com IA, dados de saúde, relatórios de falhas e acesso externo. Cada permissão é separada e fica desativada até você ativá-la.';

  @override
  String get privacyConsentCardButton => 'Gerenciar permissões';

  @override
  String get appFailureNetworkWhat =>
      'Você está offline, então não foi possível acessar a internet.';

  @override
  String get appFailureNetworkSafe =>
      'Seus dados estão seguros neste dispositivo.';

  @override
  String get appFailureNetworkAction =>
      'Verifique sua conexão e tente de novo.';

  @override
  String get appFailureSessionWhat => 'Sua sessão terminou.';

  @override
  String get appFailureSessionSafe =>
      'Nada do que você salvou aqui foi perdido.';

  @override
  String get appFailureSessionAction => 'Entre de novo para continuar.';

  @override
  String get appFailureRateLimitedWhat => 'Muitas solicitações em pouco tempo.';

  @override
  String get appFailureRateLimitedSafe =>
      'Seus dados estão seguros neste dispositivo.';

  @override
  String get appFailureRateLimitedAction =>
      'Aguarde um instante e tente de novo.';

  @override
  String get appFailureConflictWhat =>
      'Isto foi alterado em outro lugar ao mesmo tempo.';

  @override
  String get appFailureConflictSafe =>
      'As duas versões entraram em conflito; a versão deste dispositivo continua aqui.';

  @override
  String get appFailureConflictAction =>
      'Recarregue para ver a versão mais recente e refaça a alteração, se precisar.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Não conseguimos confirmar se a operação foi concluída.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Seu registro continua neste dispositivo.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Confira sua lista antes de repetir; ela pode já estar salva.';

  @override
  String get appFailureStorageWhat =>
      'Este dispositivo não conseguiu ler nem gravar o armazenamento protegido.';

  @override
  String get appFailureStorageSafe => 'Não apagamos nada.';

  @override
  String get appFailureStorageAction =>
      'Libere espaço ou reinicie o app e tente de novo.';

  @override
  String get appFailureValidationWhat => 'Alguns dados não são válidos.';

  @override
  String get appFailureValidationSafe =>
      'Nada foi salvo ainda e nada foi perdido.';

  @override
  String get appFailureValidationAction => 'Corrija os dados e tente de novo.';

  @override
  String get appFailureUnknownWhat => 'Algo inesperado deu errado.';

  @override
  String get appFailureUnknownSafe =>
      'Nada foi apagado; sua última alteração pode não ter sido salva.';

  @override
  String get appFailureUnknownAction =>
      'Reinicie o app. Se continuar, fale com o suporte.';

  @override
  String get consentCardTitle => 'Permissão necessária';

  @override
  String consentCardBody(String classes) {
    return 'Este pedido inclui dados destas áreas: $classes. Para enviar, é preciso permitir antes.';
  }

  @override
  String get consentCardOpen => 'Abrir permissões';

  @override
  String get consentCardClassNormal => 'geral';

  @override
  String get consentCardClassHealth => 'saúde';

  @override
  String get consentCardClassFinance => 'finanças';

  @override
  String get consentCardClassRelationships => 'relacionamentos';

  @override
  String get settingsGroupAccount => 'Conta';

  @override
  String get settingsGroupMyData => 'Meus dados';

  @override
  String get settingsGroupPrivacyConsent => 'Privacidade e consentimento';

  @override
  String get settingsGroupAppearanceLanguage => 'Aparência e idioma';

  @override
  String get settingsGroupSubscription => 'Assinatura';

  @override
  String get nehirTabToday => 'Hoje';

  @override
  String get nehirTabDiscover => 'Descobrir';

  @override
  String get nehirTabInsights => 'Análises';

  @override
  String get nehirTabMe => 'Eu';

  @override
  String get nehirZoomLabel => 'Visualização';

  @override
  String get nehirZoomDay => 'Dia';

  @override
  String get nehirZoomWeek => 'Semana';

  @override
  String get nehirZoomMonth => 'Mês';

  @override
  String get nehirTodayButton => 'Hoje';

  @override
  String get nehirGoToDate => 'Ir para a data';

  @override
  String get nehirPastInfo =>
      'Dia passado: somente visualização. Concluir/Pular só está disponível para hoje.';

  @override
  String get nehirFutureInfo =>
      'Dia futuro: somente visualização. Concluir/Pular só está disponível para hoje.';

  @override
  String get nehirStatusPlanned => 'Planejado';

  @override
  String get nehirStatusDetected => 'Detectado · aguardando confirmação';

  @override
  String get nehirStatusConfirmed => 'Confirmado';

  @override
  String get nehirStatusDone => 'Feito';

  @override
  String get nehirStatusDevice => 'Do dispositivo';

  @override
  String get nehirStatusSkipped => 'Pulado';

  @override
  String get nehirStatusPrefix => 'Situação';

  @override
  String get nehirComplete => 'Concluir';

  @override
  String get nehirSkip => 'Pular';

  @override
  String get nehirGroupUntimed => 'Qualquer hora';

  @override
  String get nehirEmptyDay => 'Nada registrado neste dia';

  @override
  String get nehirEmptyDayHint =>
      'Aparece aqui quando você adiciona uma rotina ou confirma um registro.';

  @override
  String get nehirEmptyWeek => 'Nada registrado nesta semana';

  @override
  String get nehirLoadError => 'Não foi possível ler os registros';

  @override
  String get nehirSourceManual => 'Inserido por você';

  @override
  String get nehirSourceImport => 'Importado';

  @override
  String get nehirSourceHealth => 'Dados de saúde';

  @override
  String get nehirSourceCalendar => 'Calendário';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Extraído do texto';

  @override
  String get nehirSourcePrefix => 'Origem';

  @override
  String get nehirRoutineSource => 'Rotina';

  @override
  String get nehirAreasTitle => 'Áreas';

  @override
  String get nehirAreaFinance => 'Finanças';

  @override
  String get nehirAreaHealth => 'Saúde';

  @override
  String get nehirAreaEducation => 'Estudos e trabalho';

  @override
  String get nehirAreaLife => 'Vida';

  @override
  String get nehirAreaAssets => 'Bens';

  @override
  String get nehirKindExpense => 'Despesa';

  @override
  String get nehirKindIncome => 'Receita';

  @override
  String get nehirKindWater => 'Água';

  @override
  String get nehirKindSleep => 'Sono';

  @override
  String get nehirKindCaffeine => 'Cafeína';

  @override
  String get nehirKindWorkout => 'Treino';

  @override
  String get nehirKindSteps => 'Passos';

  @override
  String get nehirKindMood => 'Humor';

  @override
  String get nehirKindBill => 'Conta';

  @override
  String get nehirKindAppointment => 'Compromisso';

  @override
  String get nehirKindWarranty => 'Garantia';

  @override
  String get nehirKindReceipt => 'Comprovante';

  @override
  String get nehirKindUnknown => 'Não reconhecido';

  @override
  String get nehirInputHint => 'Conte ou pergunte…';

  @override
  String get nehirSend => 'Enviar';

  @override
  String get nehirNotUnderstood =>
      'Não entendi. Escreva um registro (ex.: \"450 TL at the market today\") ou uma pergunta (ex.: \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Não consigo responder isso com seus registros locais. Você só pode perguntar sobre contas, compromissos e garantias confirmados.';

  @override
  String get nehirClose => 'Fechar';

  @override
  String get nehirAnswerSources => 'Registros de origem';

  @override
  String get nehirAskedLabel => 'Sua pergunta';

  @override
  String get nehirNoWriteNote => 'A pergunta não foi salva.';

  @override
  String nehirPendingTitle(int n) {
    return '$n aguardando confirmação';
  }

  @override
  String get nehirPendingNote =>
      'Rascunhos não são registros: até você confirmar, eles não entram em nenhum resumo. Eles permanecem quando o app é fechado.';

  @override
  String get nehirUnderstood => 'O que entendi';

  @override
  String get nehirFieldKind => 'Tipo';

  @override
  String get nehirFieldAmount => 'Valor';

  @override
  String get nehirFieldDate => 'Data';

  @override
  String get nehirDateMissing => 'Data? (não escolhida)';

  @override
  String get nehirDateAskHint =>
      'Este tipo precisa de uma data; escolha em Corrigir.';

  @override
  String get nehirDateIsSelectedDay => 'dia selecionado';

  @override
  String get nehirTimeNote =>
      'A hora não é guardada separadamente; fica no texto original.';

  @override
  String get nehirConfirm => 'Confirmar';

  @override
  String get nehirFix => 'Corrigir';

  @override
  String get nehirDiscard => 'Descartar';

  @override
  String get nehirCheckedLabel => 'Conferi, está certo';

  @override
  String get nehirLowConfidence => 'Baixa confiança: confira o valor e a data.';

  @override
  String get nehirDetectedNotDone =>
      'Apenas detectado; não é um registro até você confirmar.';

  @override
  String get nehirTwinTitle => 'Já existe um registro parecido.';

  @override
  String get nehirTwinAdd => 'Adicionar mesmo assim';

  @override
  String get nehirSavedDuplicate =>
      'Este registro já existia; não foi gravado de novo.';

  @override
  String get nehirRejectedWrite =>
      'Não foi possível salvar (valor inválido). Nada foi salvo.';

  @override
  String get nehirCurrencyMismatch =>
      'A moeda não corresponde ao seu perfil; nada foi salvo.';

  @override
  String get nehirCurrencyUnclear =>
      'Moeda não reconhecida (compatíveis: TRY, USD, EUR); não será salvo. Use Corrigir para alterar o texto.';

  @override
  String nehirCurrencyMismatchDetail(String textCode, String profileCode) {
    return 'Seu texto diz $textCode e seu perfil usa $profileCode; não é salvo sem trocar a unidade. Use Corrigir para alterar o valor ou o texto.';
  }

  @override
  String get nehirWriteError => 'Ocorreu um erro; o registro foi desfeito.';

  @override
  String get nehirSavedOk => 'Salvo.';

  @override
  String get nehirFutureMeasureNote =>
      'Sem registros em dia futuro, apenas planos: uma despesa ou medição real não é salva em dia futuro. Escolha hoje ou um dia passado.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Será salvo em $target.';
  }

  @override
  String get nehirFixTitle => 'Corrigir o registro';

  @override
  String get nehirAmountField => 'Valor / quantia';

  @override
  String get nehirPickDate => 'Escolher data';

  @override
  String get nehirSave => 'Salvar';

  @override
  String get nehirInvalidAmount => 'Digite um número válido.';

  @override
  String get nehirDetailTitle => 'Detalhes do registro';

  @override
  String get nehirDetailRaw => 'Texto original';

  @override
  String get nehirDetailConfirmedAt => 'Confirmado em';

  @override
  String get nehirDetailConfidence => 'Confiança';

  @override
  String get nehirDetailEdits => 'Histórico de correções';

  @override
  String get nehirDetailNoEdits => 'Sem correções';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'sem registros',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Tente de novo em cerca de $seconds segundos.',
      one: 'Tente de novo em cerca de 1 segundo.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Tente de novo em cerca de $minutes minutos.',
      one: 'Tente de novo em cerca de 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Uma pergunta';

  @override
  String smartQuestionShift(String metric) {
    return 'Hoje \"$metric\" parece diferente do habitual. Dá para adicionar uma nota no chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Hoje ainda não há registro de \"$metric\", mas na maioria dos dias há. Dá para adicionar no chat.';
  }

  @override
  String get smartQuestionAnswer => 'Abrir o chat';

  @override
  String get smartQuestionDismiss => 'Agora não';

  @override
  String get guestMemoryTitle =>
      'Mover a memória da área de convidado para sua conta?';

  @override
  String get guestMemoryWhat =>
      'Enquanto você usava este celular sem entrar em uma conta, o LifeOS criou uma memória na área de convidado: notas dos seus registros, as ligações entre elas e informações e análises sobre você.';

  @override
  String guestMemoryCount(int count) {
    return 'Itens que podem ser movidos: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Itens que ficam na área de convidado porque sua conta já tem o próprio registro da mesma coisa ou a memória dela está cheia: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Destino: esta conta';

  @override
  String guestMemoryToAccount(String account) {
    return 'Destino: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Se você mover, eles pertencerão só a esta conta e sairão da área de convidado. Não é possível desfazer.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Se você mantiver separados, nada muda. Você pode mover depois em Configurações, em “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Os registros de dinheiro ficam na área de convidado nos dois casos. As informações sobre dinheiro que estão na memória vão junto com ela.';

  @override
  String get guestMemoryRecordsHere =>
      'Se havia perfil, diário ou registros de saúde na área de convidado, eles já pertencem a esta conta.';

  @override
  String get guestMemoryRecordsStay =>
      'O perfil, o diário e os registros de saúde da área de convidado continuam lá.';

  @override
  String get guestMemoryKeep => 'Manter separados';

  @override
  String get guestMemoryMove => 'Mover para minha conta';

  @override
  String get guestMemoryMoved =>
      'A memória da área de convidado agora está na sua conta.';

  @override
  String get guestMemoryUnfinished =>
      'A mudança ainda não terminou. O LifeOS vai concluí-la sozinho.';

  @override
  String get guestMemoryNotMoved =>
      'Nada foi movido. Você pode tentar de novo em Configurações.';

  @override
  String get guestMemoryCardTitle => 'Memória na área de convidado';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price por mês';
  }

  @override
  String get pw2TermsRenewal =>
      'Renovação automática todo mês até você cancelar.';

  @override
  String get pw2TermsTrialEnd =>
      'Se a loja oferecer um teste gratuito, ao terminar ele se torna uma assinatura mensal paga, a menos que você cancele a tempo: pelo menos 24 horas antes do fim na App Store ou antes do fim no Google Play.';

  @override
  String get pw2TermsCancel =>
      'Você pode cancelar a qualquer momento em Assinaturas, na App Store ou no Google Play. Remover o app não cancela a assinatura.';

  @override
  String get pw2TermsImmediateStart =>
      'Ao comprar, você pede que o Premium comece imediatamente. Nos casos previstos em lei, talvez você não possa mais exercer o direito de arrependimento depois disso. Ficam ressalvados seus direitos imperativos.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Até $count solicitações de IA por dia.';
  }

  @override
  String get rk1Title => 'Seu código de recuperação';

  @override
  String get rk1Why =>
      'Com este código, você pode abrir seus dados sincronizados em um celular novo, mesmo que não tenha mais o antigo.';

  @override
  String get rk1Keep =>
      'Escreva o código em papel e guarde-o em um lugar separado do seu celular. Um gerenciador de senhas que você também consiga abrir sem este celular também serve.';

  @override
  String get rk1Avoid =>
      'Não faça captura de tela, não guarde o código em uma nota neste celular e não o envie a ninguém. Ninguém da nossa equipe pedirá esse código a você.';

  @override
  String get rk1Lost =>
      'Se você perder o código, mas seus dados ainda abrirem em um dos seus celulares, crie um novo código nele. Se também não tiver um celular assim, ninguém poderá abrir seus dados sincronizados, nem mesmo nós.';

  @override
  String get rk1Seen =>
      'Se outra pessoa pode ter visto o código, crie um novo imediatamente e altere a senha da sua conta. O código antigo ainda pode funcionar por pelo menos uma semana, mas somente junto com o acesso à sua conta. Se alguém já copiou seus dados, não é possível reaver essa cópia.';

  @override
  String get rk1Confirm =>
      'Digite o código mais uma vez para verificarmos se você o anotou corretamente. A sincronização só começa depois disso.';

  @override
  String get rk1Invalid =>
      'Isso não parece um código de recuperação. Confira e tente novamente.';

  @override
  String get rk1Newer =>
      'Este código foi criado em uma versão mais recente do LifeOS. Atualize o app neste celular e tente novamente.';

  @override
  String get syncNeedsPairing =>
      'Sua conta já tem dados criptografados. Para abri-los neste celular, aprove este celular em um celular que já sincroniza ou digite seu código de recuperação. Nada foi alterado nem enviado.';

  @override
  String get syncRootConflict =>
      'Este celular tem uma chave diferente da sua conta. A sincronização parou para que nada seja sobrescrito. Seus dados neste celular continuam aqui.';

  @override
  String get pairingCompareTitle => 'Adicionar um novo celular?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” pede para abrir seus dados sincronizados. Diga sim só se esse celular mostrar o mesmo código: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Este pedido já foi usado. Comece de novo no novo celular.';

  @override
  String get pairingRefusedExpired =>
      'Este pedido expirou. Comece de novo no novo celular.';

  @override
  String get pairingRefusedChanged =>
      'Algo mudou neste pedido, então nada foi compartilhado. Comece de novo no novo celular.';

  @override
  String get pairingRefusedForeign => 'Este pedido pertence a outra conta.';

  @override
  String get pairingRefusedRepeated =>
      'Este celular já tem acesso aos seus dados sincronizados.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Nada foi compartilhado porque os códigos não foram confirmados.';

  @override
  String get aiSourceFieldAmount => 'Valor';

  @override
  String get aiSourceFieldCurrency => 'Moeda';

  @override
  String get aiSourceFieldUnit => 'Unidade';

  @override
  String get aiSourceFieldType => 'Tipo';

  @override
  String get aiSourceFieldPerson => 'Pessoa';

  @override
  String get aiSourceFieldDay => 'Dia';

  @override
  String get aiSourceFieldTime => 'Hora';

  @override
  String aiSourceNotInText(String field) {
    return '$field: não está no seu texto';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirmar $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Não será salvo: esta parte dá ordens ao assistente';

  @override
  String get routePlanNotSaved =>
      'Isso parece um plano, então nada foi salvo. Escreva de novo quando tiver acontecido.';

  @override
  String get routeNegationNotSaved =>
      'Você disse que não aconteceu, então nada foi salvo.';

  @override
  String get routeChangeAsk =>
      'Para alterar um registro anterior, abra-o e corrija ou apague lá. Nada novo foi salvo.';

  @override
  String get routeQuestionOffline =>
      'Não consigo responder perguntas com a IA desligada. Nada da pergunta foi salvo.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Alongamento';

  @override
  String get storyWorkoutStrength => 'Força';

  @override
  String get storyWorkoutOther => 'Outro treino';

  @override
  String get storyMealBreakfast => 'Café da manhã';

  @override
  String get storyMealLunch => 'Almoço';

  @override
  String get storyMealDinner => 'Jantar';

  @override
  String get storyMealSnack => 'Lanche';

  @override
  String get storyBodyWeight => 'Peso';

  @override
  String get storyBodyFat => 'Gordura corporal';

  @override
  String get storyBodyWaist => 'Cintura';

  @override
  String get storyBodyHips => 'Quadril';

  @override
  String get storyBodyChest => 'Peito';

  @override
  String get storyBodyNeck => 'Pescoço';

  @override
  String get storyVitalsPulse => 'Pulso';

  @override
  String get storyVitalsRestingPulse => 'Pulso em repouso';

  @override
  String get storyVitalsPressure => 'Pressão arterial';

  @override
  String get srcStateNotConnected => 'Não conectado';

  @override
  String get srcStateReading => 'Lendo…';

  @override
  String get srcStateOk => 'Lido';

  @override
  String get srcStatePartial =>
      'Lido em parte: alguns tipos não são permitidos';

  @override
  String get srcStateRefused => 'Acesso recusado';

  @override
  String get srcStateRevoked => 'Acesso retirado';

  @override
  String get srcStateCancelled => 'Cancelado';

  @override
  String get srcStateError => 'Não foi possível ler';

  @override
  String get srcStatePaused => 'Pausado';

  @override
  String get srcNeverRead => 'Ainda não lido';

  @override
  String srcLastRead(String time) {
    return 'Última leitura: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Novos $newCount · Já salvos $known · Para conferir $conflicts · Não lidos $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Desfeitos por você: $count';
  }

  @override
  String get srcReadNow => 'Ler agora';

  @override
  String get srcPause => 'Pausar';

  @override
  String get srcForget => 'Esquecer';

  @override
  String get storyTrackerExists =>
      'Você já tem uma medição com este nome. Nada novo é adicionado.';

  @override
  String get storyTrackerUnitDiffers =>
      'Sua medição com este nome usa outra unidade. Confira a unidade.';

  @override
  String get storyTrackerUnchecked =>
      'Não foi possível ler suas medições agora, então esta ainda não pode ser adicionada.';

  @override
  String get storyTrackerLimit =>
      'Você atingiu o número de medições ativas. Arquive uma para adicionar outra.';

  @override
  String storyBubbleExample(String text) {
    return 'Exemplo, nada é salvo: $text';
  }

  @override
  String get storyBubbleClose => 'Fechar sugestão';

  @override
  String get storyOriginTitle => 'Das tuas palavras';

  @override
  String get storyOriginSaid => 'Nas tuas palavras';

  @override
  String get storyOriginFromSource => 'De uma fonte conectada';

  @override
  String get storyOriginInferred => 'O app preencheu alguns valores';

  @override
  String get storyOriginComputed =>
      'Criado pelo app a partir de outros registros';

  @override
  String get storyOriginUnconfirmed => 'Salvo sem perguntar';

  @override
  String get storyRoutineStateDone => 'Feito';

  @override
  String get storyRoutineStateSkipped => 'Ignorado';

  @override
  String get storyRoutineFreqDaily => 'Todos os dias';

  @override
  String get storyRoutineFreqWeekdays => 'Dias úteis';

  @override
  String get storyRoutineFreqDays => 'Certos dias';

  @override
  String get storyRoutineMinutesRange =>
      'Os minutos devem ser um número inteiro de 1 a 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Isso não é uma hora do dia.';

  @override
  String get storyRoutineDaysAsked => 'Que dias?';

  @override
  String get storyRoutineWhich =>
      'Qual rotina? Nenhuma das tuas corresponde a estas palavras.';

  @override
  String get stripSave => 'Salvar';

  @override
  String get stripDrop => 'Descartar';

  @override
  String get stripFix => 'Corrigir';

  @override
  String get stripUndo => 'Desfazer';

  @override
  String get stripSaveAgain => 'Salvar de novo';

  @override
  String get stripSaved => 'Salvo';

  @override
  String get stripSavedWithoutAsking => 'Salvo sem perguntar';

  @override
  String get stripDropped => 'Descartado, nada foi salvo';

  @override
  String get stripUndone => 'Desfeito';

  @override
  String get stripRefused =>
      'Não salvo: estes valores vieram de instruções, não do que você disse.';

  @override
  String get stripFailed =>
      'Ainda não salvo. Tente de novo; não pode ser salvo duas vezes.';

  @override
  String get stripAsked => 'não dito';

  @override
  String stripCheckField(String field) {
    return 'Verifique $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Outra leitura ($n de $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Já salvo: $summary';
  }

  @override
  String get stripKeepExisting => 'Manter o salvo';

  @override
  String get stripKeepBoth => 'Manter os dois';

  @override
  String get stripReplace => 'Substituir';

  @override
  String get stripCurrencyUnclear =>
      'A moeda não está clara, então nada foi salvo.';

  @override
  String stripFromSource(String source) {
    return 'De $source';
  }

  @override
  String get stripNoteDuplicate => 'Já foi salvo uma vez; nada novo foi salvo.';

  @override
  String get stripNoteForeignOwner =>
      'Outra conta está aberta agora; nada foi alterado.';

  @override
  String get stripNoteNoGate =>
      'Salvar aqui ainda não está pronto neste telefone; nada foi salvo.';

  @override
  String get stripNoteInterfered =>
      'Este registro mudou depois de salvo; nada foi desfeito.';

  @override
  String get stripNoteExpired => 'É tarde demais para desfazer aqui.';

  @override
  String get stripNoteRejected => 'Um valor não é válido; nada foi salvo.';

  @override
  String get stripNoteNotUnderstood => 'Não entendido; nada foi salvo disso.';

  @override
  String get stripKindExpense => 'Gasto';

  @override
  String get stripKindMeasure => 'Medição';

  @override
  String get stripFieldAmount => 'Valor';

  @override
  String get stripFieldDay => 'Dia';

  @override
  String get stripFieldTime => 'Hora';

  @override
  String get stripFieldValue => 'Medida';

  @override
  String get stripFieldNote => 'Nota';

  @override
  String get stripCurrency => 'Moeda';

  @override
  String get stripInvalid => 'Esse não é um valor válido.';

  @override
  String get stripFixCancel => 'Cancelar';

  @override
  String get stripFixDone => 'Pronto';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Desfeito: $n registros foram removidos.',
      one: 'Desfeito: 1 registro foi removido.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Enviar de novo';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Esta nota pode já estar salva (o app fechou enquanto salvava): \"$text\". Confira e depois envie de novo ou apague.';
  }

  @override
  String get stripKeepSeparately => 'Manter separado';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regra: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Movimentos salvos com estas palavras: $matching. Já nesta categoria: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'Em outra categoria, deixados como estão para você revisar: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Só os movimentos novos recebem esta categoria; os salvos não mudam.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Ainda não salva: primeiro veja a prévia desta regra.';

  @override
  String get storyFinanceRuleConflict =>
      'Estas palavras já vão para outra categoria. Mantenha primeiro uma só regra.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Diga uma loja ou uma palavra da nota; não se cria regra para todos os movimentos.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Orçamento: $category · $amount por mês';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Só o limite é salvo; seus gastos são contados a partir das suas movimentações.';

  @override
  String get storyBudgetMonthOnly =>
      'Os orçamentos são mensais. Informe o valor do mês; nada é convertido por você.';

  @override
  String storyBudgetExists(String category) {
    return '$category já tem um orçamento. Substitua ou mantenha; um segundo não é criado.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Meta de economia: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Salvo nas suas metas de dinheiro, não nas suas metas de vida.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Esta meta é mantida em $currency. Uma mudança em outra moeda não é feita e nada é convertido.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name já tem uma meta de economia. Substitua ou mantenha; uma segunda não é criada.';
  }

  @override
  String get storyCategoryExists =>
      'Você já tem uma categoria com este nome. Nada novo é adicionado.';

  @override
  String get storyCategoryUnchecked =>
      'Não foi possível ler suas categorias agora, então esta ainda não pode ser adicionada.';

  @override
  String get storyCategoryLimit =>
      'Você atingiu o número de categorias ativas. Arquive uma para adicionar outra.';

  @override
  String get storyPlanCategoryNotFound =>
      'Você não tem nenhuma categoria com este nome. Um plano só é adicionado a uma categoria que você já tem.';

  @override
  String get storyPlanUnchecked =>
      'Não foi possível ler suas categorias e planos agora, então este plano ainda não pode ser adicionado.';

  @override
  String get storyPlanExists =>
      'Você já tem este plano. Nada novo é adicionado.';

  @override
  String get settingsDeleteNotDoneTitle => 'Exclusão da conta não confirmada';

  @override
  String get settingsDeleteNotDoneBody =>
      'A exclusão no nosso servidor falhou ou não pôde ser confirmada. Seus registros neste telefone não foram apagados; só foram removidas as chaves que você mesmo tinha inserido para serviços de dados externos, então adicione-as de novo se as usar. Sua conta e os dados dela no nosso servidor muito provavelmente também continuam lá, a menos que o servidor já os tenha excluído total ou parcialmente antes de a conexão cair ou de a resposta chegar. Tente de novo mais tarde. Se continuar falhando, escreva para o suporte.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Não foi possível confirmar a exclusão. Seus dados neste celular ainda estão aqui por enquanto, mas podem ser apagados na próxima vez que o app abrir. Tente novamente. As chaves que você mesmo inseriu para serviços de dados externos podem já ter sido removidas.';

  @override
  String get ageGateEraseGuestData => 'Apagar meus dados neste celular';

  @override
  String get guestEraseDialogTitle => 'Apagar dados neste celular';

  @override
  String get guestEraseDialogIntro =>
      'Você não entrou em uma conta, então não há conta para excluir. Seus registros estão só neste celular. Se você apagá-los:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Seus registros no app neste celular são apagados, assim como as chaves que você mesmo inseriu para serviços de dados externos.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Os backups do próprio app neste celular também podem ser apagados.';

  @override
  String get guestEraseButton => 'Apagar';

  @override
  String get guestErasedSnack => 'Seus registros neste celular foram apagados.';

  @override
  String get guestEraseFailedSnack =>
      'A exclusão não terminou. Parte dos dados pode já ter sido apagada. Tente novamente.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Agora outra conta está conectada, por isso a exclusão não continuou.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Assinatura: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Uma renovação prevista, não um pagamento: nada é contado como gasto.';

  @override
  String storySubscriptionExists(String name) {
    return '$name já está salva. Substitua o valor e o dia ou mantenha; uma segunda não é criada.';
  }

  @override
  String get storySubscriptionNoDay =>
      'O dia da cobrança não foi dito; fica vazio até você informar.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Investimento: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Este é o valor que você informou. O LifeOS não busca nenhum preço de mercado.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Sua carteira é mantida em $currency. Informe o valor em $currency; nada é convertido.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name já está na sua carteira. Substitua o que você informou ou mantenha; um segundo não é criado.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Novo item: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantia de $name até $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Lembrete para $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Qual dos seus itens é? Nada é salvo até você escolher um.';

  @override
  String get storyAssetNoThing =>
      'Nenhum dos seus itens corresponde. Adicione o item primeiro; nada foi salvo.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name já tem este lembrete. Substitua a data ou mantenha-a; um segundo não é criado.';
  }

  @override
  String get storyStudyTypeCourse => 'Curso';

  @override
  String get storyStudyTypeBook => 'Livro';

  @override
  String get storyStudyNameTooLong =>
      'Este nome é longo demais. Use no máximo 80 caracteres.';

  @override
  String get srcErrSignRule =>
      'Escolha como este extrato mostra o dinheiro que sai: com um menos ou com um mais.';

  @override
  String get srcErrCurrency => 'Escolha a moeda deste extrato.';

  @override
  String get srcErrEncrypted =>
      'Este arquivo está protegido por senha. Nada foi lido.';

  @override
  String get srcErrNotStatement =>
      'Este arquivo não pôde ser lido como extrato. Nada mudou.';

  @override
  String get srcErrNoTextPdf =>
      'Este PDF não tem texto, parece uma digitalização. Nada foi lido.';

  @override
  String get srcErrTooLarge => 'Este arquivo é grande demais. Nada foi lido.';

  @override
  String get srcErrAccount => 'Escolha a conta a que pertence este extrato.';

  @override
  String get srcErrDateOrder =>
      'Escolha como as datas deste extrato estão escritas: primeiro o dia ou primeiro o mês.';

  @override
  String get storyTaskStateOpen => 'A fazer';

  @override
  String get storyTaskStateDone => 'Feito';

  @override
  String get storyTaskDayPast =>
      'Este dia é anterior ao dia em que você escreveu. Escolha esse dia ou um posterior.';

  @override
  String get storyTaskDayWeek =>
      'Este dia não está na semana indicada. Escolha um dia dessa semana.';

  @override
  String get storyTaskCloseOnly =>
      'Só é salvo se concluir uma das suas tarefas em aberto.';

  @override
  String get recordsPdfButton => 'Criar PDF legível';

  @override
  String get recordsPdfHint =>
      'Ou receba todos os seus registros em um único PDF para ler ou imprimir: agrupados por tipo e dia, grátis e sem criptografia.';

  @override
  String get recordsPdfExportRow =>
      'PDF legível de todos os meus registros (grátis)';

  @override
  String get recordsPdfTitle => 'Meus registros';

  @override
  String get recordsPdfFileIntro =>
      'Este arquivo contém seus próprios registros do LifeOS. Ele não é criptografado: guarde-o em um lugar seguro.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Criado em $date';
  }

  @override
  String get recordsPdfContents => 'Sumário';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '$count registro',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Perfil';

  @override
  String get recordsPdfGroupToday => 'Dias, notas e resumos';

  @override
  String get recordsPdfGroupRoutines => 'Rotinas e hábitos';

  @override
  String get recordsPdfGroupGoals => 'Metas';

  @override
  String get recordsPdfGroupHealth => 'Saúde';

  @override
  String get recordsPdfGroupNutrition => 'Nutrição';

  @override
  String get recordsPdfGroupEducation => 'Aprendizado';

  @override
  String get recordsPdfGroupFinance => 'Dinheiro';

  @override
  String get recordsPdfGroupBelongings => 'Bens e veículos';

  @override
  String get recordsPdfGroupMemory => 'Memória';

  @override
  String get recordsPdfGroupRecords => 'Registros';

  @override
  String get recordsPdfGroupSettings => 'Configurações';

  @override
  String get recordsPdfGroupHistory => 'Histórico e cópias guardadas';

  @override
  String get recordsPdfGroupOther => 'Outros registros';

  @override
  String get recordsPdfNoDate => 'Sem data';

  @override
  String get recordsPdfDeleted => 'Excluído';

  @override
  String get recordsPdfNotInFile => 'não está neste arquivo';

  @override
  String get recordsPdfBinary => 'conteúdo de arquivo (na exportação ZIP)';

  @override
  String get recordsPdfUnreadableValue =>
      'não pôde ser lido (na exportação ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Estes tipos ainda não têm lugar; seus registros estão em \"Outros registros\":';

  @override
  String get recordsPdfIncomplete =>
      'Estes tipos não puderam ser lidos e não estão neste arquivo:';

  @override
  String get recordsPdfYes => 'sim';

  @override
  String get recordsPdfNo => 'não';

  @override
  String get recordsPdfScriptNote =>
      'Parte do texto usa uma escrita que este PDF não consegue desenhar. A exportação ZIP legível a contém exatamente.';

  @override
  String searchTabRecords(int count) {
    return 'Histórico ($count)';
  }

  @override
  String get searchRecordGone => 'Este registro não pode mais ser exibido.';

  @override
  String get searchRecordRelated => 'Registros relacionados';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total destes registros: $amount';
  }

  @override
  String get storyHistoryOpen => 'Salvo a partir das suas palavras';

  @override
  String get storyHistoryTitle => 'Salvo a partir das suas palavras';

  @override
  String get storyHistoryEmpty =>
      'Nada foi salvo a partir das suas palavras ainda.';

  @override
  String get storyHistorySaved => 'Salvo';

  @override
  String get storyHistoryChanged => 'Corrigido';

  @override
  String get storyHistoryDeleted => 'Excluído';

  @override
  String get storyHistoryCorrect => 'Corrigir';

  @override
  String get storyHistoryDeleteAsk =>
      'Excluir este registro? Você pode desfazer logo depois.';

  @override
  String get storyHistoryDone => 'Pronto';

  @override
  String get storyHistoryNotDone => 'Não foi possível alterar. Nada foi salvo.';

  @override
  String get storyHistoryUndoLate =>
      'Ele foi alterado de novo desde então. Nada foi desfeito.';

  @override
  String get storyHistoryAmount => 'Valor';

  @override
  String get storyHistoryNote => 'Nota';

  @override
  String get storyHistoryWords => 'Ou escreva a correção';

  @override
  String get storyTasksOpen => 'A fazer';

  @override
  String get storyTasksDone => 'Feito hoje';

  @override
  String get assistantSaveSettingTitle => 'A Siri pode salvar';

  @override
  String get assistantSaveSettingSub =>
      'O que você diz à Siri vai para a caixa do chat. Nada é salvo sem o seu sim.';

  @override
  String get assistantMemorySettingTitle => 'A Siri pode consultar sua memória';

  @override
  String get assistantMemorySettingSub =>
      'Abre o app com a sua pergunta. As respostas vêm só dos seus próprios registros, com as fontes, e nunca com o telefone bloqueado.';

  @override
  String get periodAiAsk => 'Deixar a IA escolher os destaques';

  @override
  String get periodAiLabel =>
      'Escolhido pela IA · cada número calculado a partir dos seus registros';

  @override
  String get periodAiNothing =>
      'Não há nada aqui que possa ser mostrado com prova.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, número de registros: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value no total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value em média';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: mínimo $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: máximo $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return 'Fontes: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Movimentos';

  @override
  String get lifeTextFinUpcomingTitle => 'Próximos pagamentos';

  @override
  String get lifeTextFinTxDetailTitle => 'Movimento';

  @override
  String get lifeTextFinLoadError => 'Não foi possível carregar.';

  @override
  String get lifeTextFinSectionsLabel => 'Secções';

  @override
  String get lifeTextFinRulesRow => 'Regras de categorias';

  @override
  String get lifeTextFinCashflowRow => 'Fluxo de caixa';

  @override
  String get lifeTextFinRemaining => 'Restante';

  @override
  String get lifeTextFinOver => 'Excedido';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · restante';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'No mês passado, no mesmo dia';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount a menos do que no mês passado até agora';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount a mais do que no mês passado até agora';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'Ainda não há atividade este mês.';

  @override
  String get lifeTextFinDueTitle => 'Vence agora';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title foi registado.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Metas de poupança e investimento';

  @override
  String get lifeTextFinNoGoals => 'Ainda não há metas.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Mês passado · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Reflexão do fim de semana';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Esta semana gastaste $total; a maior parte foi em $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Ontem';

  @override
  String get lifeTextFinNoTxToday => 'Ainda não há movimentos hoje.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Próximos pagamentos · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Não há pagamentos próximos este mês.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · pagamentos pendentes';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pagamentos',
      one: '1 pagamento',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Vence';

  @override
  String get lifeTextFinNoPayments => 'Ainda não há pagamentos.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Receitas $income · restam $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Ainda não há movimentos este mês.';

  @override
  String get lifeTextFinBudgetImpact => 'Efeito no orçamento';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Restam $amount este mês';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Excedido em $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Orçamento de $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'de $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct % gasto · dia $day do mês ($dayPct %)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat excede o orçamento em $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Ainda não há orçamentos.';

  @override
  String get lifeTextFinMethodFlat => 'Limites fixos';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Método de orçamento';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Não há receitas registadas este mês; não é possível calcular uma meta.';

  @override
  String get lifeTextFinAllAssigned => 'Todas as receitas estão atribuídas.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Não atribuído: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Atribuído a mais em $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct % · $amount a mais';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct %';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 's$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Mais';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n compras',
      one: '1 compra',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Gráfico de gastos semanais de $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'Não há movimentos nesta categoria este mês.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Progresso total das metas';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Média de $n metas',
      one: 'Média de 1 meta',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Meta atingida.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'Neste ritmo, concluído por volta de $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Sem contribuição mensal; não há estimativa.';

  @override
  String get lifeTextFinEstimatedEnd => 'Conclusão estimada';

  @override
  String get lifeTextFinTargetDate => 'Data-alvo';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Necessário por mês para cumprir a data';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Distribuição';

  @override
  String get lifeTextFinHoldings => 'Posições';

  @override
  String get lifeTextFinNoAssets => 'Ainda não há ativos.';

  @override
  String get lifeTextFinShare => 'Parte da carteira';

  @override
  String get lifeTextFinQuantity => 'Quantidade';

  @override
  String get lifeTextFinAvgCost => 'Custo médio';

  @override
  String get lifeTextFinTotalCost => 'Custo total';

  @override
  String get lifeTextFinVsCost => 'Em relação ao custo';

  @override
  String get lifeTextFinPricesDelayed => 'Os preços podem estar atrasados.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Os valores baseiam-se no que introduziste.';

  @override
  String get lifeTextFinMonthlyTotal => 'Total mensal (aprox.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subscrições · ≈ $yearly por ano',
      one: '1 subscrição · ≈ $yearly por ano',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Ainda não há subscrições.';

  @override
  String get lifeTextFinDueBadge => 'Vence';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'próxima: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mês';

  @override
  String get lifeTextFinPerYear => '/ano';

  @override
  String get lifeTextFinanceRecordTitle => 'Registo financeiro';

  @override
  String get lifeTextFinanceRecordTag => 'Como adicionar';

  @override
  String get lifeTextFinanceRecordHow =>
      'Escreve a tua despesa ou receita no chat, por exemplo «Gastei 640 no supermercado». Podes juntar uma foto do recibo com o botão + do chat.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Registos por concluir';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Um registo anterior pode estar por concluir. Continua para o completar.';

  @override
  String get lifeTextFinanceRecordResume => 'Concluir registo';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Regras de categorias';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Quando um movimento corresponde a uma regra, é colocado automaticamente nessa categoria. As regras são verificadas por ordem; ganha a primeira que corresponder.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active de $total regras estão ativas',
      one: '$active de 1 regra está ativa',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Ainda não há regras.';

  @override
  String get lifeTextFinanceRulesOpContains => 'contém';

  @override
  String get lifeTextFinanceRulesOpEquals => 'é igual a';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'começa por';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'remove a categoria';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'prioridade $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Fluxo de caixa';

  @override
  String get lifeTextCashflowBeta => 'Teste';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Saídas semanais';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'sem. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Gráfico de colunas das saídas semanais previstas. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'A maior saída prevista é na semana $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Os teus ativos';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarefas próximas',
      one: '1 tarefa próxima',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Sem tarefas próximas';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Ainda não há ativos.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Comprado';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Custo de compra';

  @override
  String get lifeTextAssetsKvWarranty => 'Fim da garantia';

  @override
  String get lifeTextAssetsKvSerial => 'N.º de série';

  @override
  String get lifeTextAssetsKvMileage => 'Quilometragem';

  @override
  String get lifeTextAssetsInFinance => 'Registado em Finanças';

  @override
  String get lifeTextAssetsNotFound => 'Ativo não encontrado.';

  @override
  String get lifeTextAssetsGateTitle => 'Adicionar e editar ativos';

  @override
  String get lifeTextAssetsGateBody =>
      'Neste ecrã não se adicionam nem se editam ativos. Aqui só os vês; se tiveres uma dúvida, pergunta no chat.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Alinhamento diário · hoje';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Entradas de hoje';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Sem entradas para hoje.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entradas',
      one: '1 entrada',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Como os teus registos são organizados.';

  @override
  String get lifeTextCatEmpty => 'Ainda não há categorias.';

  @override
  String get lifeTextCatNoMatch => 'Nenhuma categoria correspondente.';

  @override
  String get lifeTextCatLoadFailed =>
      'Não foi possível carregar as categorias.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorias',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Categoria não encontrada.';

  @override
  String get lifeTextCatDelete => 'Eliminar categoria';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d d';
  }

  @override
  String get lifeTextArchivedIntro =>
      'As categorias arquivadas ficam ocultas; os registos anteriores mantêm-se.';

  @override
  String get lifeTextArchivedEmpty => 'Não há categorias arquivadas.';

  @override
  String get lifeTextTrkIntro => 'O que acompanhas e as tuas metas.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Afixados · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Opções';

  @override
  String get lifeTextTrkDeletedTitle => 'Registos eliminados';

  @override
  String get lifeTextTrkDeletedEmpty => 'Não há registos eliminados.';

  @override
  String get lifeTextTrkTarget => 'Meta';

  @override
  String get lifeTextTrkLoadFailed => 'Não foi possível carregar os registos.';

  @override
  String get lifeTextEduWeekLabel => 'Esta semana · estudo';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Últimos 7 dias · minutos de estudo por dia';

  @override
  String get lifeTextEduWeekHint =>
      'O total semanal e a divisão por dias vão-se formando aqui à medida que registas estudo.';

  @override
  String get lifeTextEduTodayTitle => 'Estudo de hoje';

  @override
  String get lifeTextEduTodayEmpty => 'Hoje não há estudo registado.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Total de hoje: $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Ferramentas de estudo';

  @override
  String get lifeTextEduNavPlan => 'Plano semanal';

  @override
  String get lifeTextEduNavAnalytics => 'Análises';

  @override
  String get lifeTextEduLoadError => 'Não foi possível carregar os dados.';

  @override
  String get lifeTextEduCoursesEmpty => 'Ainda não há cursos.';

  @override
  String get lifeTextEduBooksEmpty => 'Ainda não há livros.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Em curso · $n cursos',
      one: 'Em curso · 1 curso',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A ler · $n livros',
      one: 'A ler · 1 livro',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Curso online';

  @override
  String get lifeTextEduTypeSelfStudy => 'Estudo autónomo';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Ainda não há uma disciplina para registar tempo de foco. Adiciona no chat um registo de estudo com o nome de uma disciplina e poderás escolhê-la aqui.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done de $total rondas concluídas';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Plano semanal';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Estudo planeado em $n cursos',
      one: 'Estudo planeado em 1 curso',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'Não há plano semanal guardado.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done estudado de $planned planeado';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done estudado · sem plano para a semana';
  }

  @override
  String get lifeTextEduReviewStudied => 'Estudado';

  @override
  String get lifeTextEduReviewSubjects => 'Por disciplina';

  @override
  String get lifeTextEduReviewEmpty => 'Não há estudo registado esta semana.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Meta atingida';

  @override
  String get lifeTextEduSubjectLow => '↓ Abaixo de metade da meta';

  @override
  String get lifeTextEduSubjectOnTrack => '→ No caminho certo';

  @override
  String get lifeTextEduAnalyticsTitle => 'Análises de estudo';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Últimos 30 dias · estudo';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Média por dia da semana (minutos)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Média de minutos de estudo por dia da semana. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Estudas mais ao $day, cerca de $minutes min por dia.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Divisão por disciplina';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'Não há estudo registado nos últimos 30 dias.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Mapa de consistência';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Estudaste em $days dos últimos 90 dias; dia mais ativo: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Semanas recentes';

  @override
  String get lifeTextEduHistoryRecentDays => 'Dias de estudo recentes';

  @override
  String get lifeTextEduHistoryYesterday => 'Ontem';

  @override
  String get lifeTextEduHistoryEmpty => 'Ainda não há estudo registado.';

  @override
  String get lifeTextEduRoutineTitle => 'Rotina semanal';

  @override
  String get lifeTextEduRoutineNone => 'Não há rotina semanal guardada.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Sem blocos para este dia.';

  @override
  String get lifeTextStudyChatAdd => 'Adicionar um registo de estudo no chat';

  @override
  String get lifeTextProgramDaysSection => 'Dias';

  @override
  String get lifeTextProgramLoadFailed =>
      'Não foi possível carregar o programa.';

  @override
  String get lifeTextProgramNoneTitle => 'Ainda não há programas';

  @override
  String get lifeTextProgramNoneNote => 'Não há programas disponíveis.';

  @override
  String get lifeTextProgramChatNote =>
      'Podes fazer perguntas sobre os programas no chat.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Dia $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total dias concluídos',
      one: '$done/1 dia concluído',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Dia $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Semana $week · A tua carta';
  }

  @override
  String get lifeTextProgramStart => 'Iniciar programa';

  @override
  String get lifeTextProgramStartedTag => 'Iniciado';

  @override
  String get lifeTextProgramAbandon => 'Sair do programa';

  @override
  String get lifeTextProgramTodayDone => 'Hoje está feito';

  @override
  String get lifeTextProgramFinishedTag => 'Concluído';

  @override
  String get lifeTextProgramStatusPending => 'pendente';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '«$name» foi iniciado.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '«$name» foi retomado.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '«$name» está em pausa. Podes retomar quando quiseres.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '«$name» foi reiniciado.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '«$name» foi interrompido.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Dia $day concluído.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dia $day concluído · $count rotinas adicionadas.',
      one: 'Dia $day concluído · 1 rotina adicionada.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Sair do programa?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '«$name» vai parar. O teu progresso é mantido e podes começar de novo.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Sair';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '«$name» está em pausa. Ao retomar, continua de onde ficaste.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'O programa terminou. Podes fazer perguntas no chat.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed dias saltados',
      one: '1 dia saltado',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n metas',
      one: '1 meta',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly por mês';
  }

  @override
  String get lifeTextAssetsNearestToday => 'O mais próximo é hoje';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O mais próximo em $days dias',
      one: 'O mais próximo em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Ver tudo';

  @override
  String get lifeTextFinTypeTransfer => 'Transferência';

  @override
  String get lifeTextFinMethodZero => 'Base zero';

  @override
  String get lifeTextFinanceRecordRetry => 'Tentar novamente';

  @override
  String get lifeTextFinanceRulesOn => 'Ativa';

  @override
  String get lifeTextAssetsDetailInfo => 'Detalhes';

  @override
  String get lifeTextCatStateArchived => 'Arquivado';

  @override
  String get lifeTextCatEntryCount => 'Número de registos';

  @override
  String get lifeTextTrkArchived => 'Arquivado';

  @override
  String get lifeTextTrkEmptyArchived => 'Não há medições arquivadas.';

  @override
  String get lifeTextTrkNoTarget => 'Sem meta';

  @override
  String get lifeTextEduRetry => 'Tentar novamente';

  @override
  String get lifeTextEduOngoing => 'Em curso';

  @override
  String get lifeTextEduFinished => 'Concluídos';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Cursos';

  @override
  String get lifeTextEduReviewPlanned => 'Planeado';

  @override
  String get lifeTextEduAnalyticsStreak => 'Sequência';

  @override
  String get lifeTextProgramActiveSection => 'Em curso';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get pendingWithdrawalBannerLabel => 'Aviso de privacidade';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Algumas permissões foram desativadas por segurança.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Não conseguimos concluir a desativação de algumas permissões e paramos de tentar.';

  @override
  String get pendingWithdrawalBannerOk => 'Entendi';

  @override
  String get pendingWithdrawalBannerReopen => 'Reativar as permissões';

  @override
  String get bloodCatalogRangeTitle => 'Sobre estas faixas';

  @override
  String get bloodCatalogRangeBody =>
      'Estas são faixas do catálogo, não do seu laudo laboratorial. Confira as unidades e o intervalo de referência no seu próprio laudo.';

  @override
  String get bloodCatalogReviewTitle => 'Revise seus resultados';

  @override
  String get bloodCatalogReviewBody =>
      'Um valor dentro ou fora destas faixas não permite, por si só, diagnosticar ou descartar uma condição. Converse sobre seus resultados com um profissional de saúde qualificado.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Esta tela não avalia emergências. Se tiver sintomas urgentes, procure atendimento médico de urgência.';

  @override
  String get lifeGratitudeGuidance =>
      'Você pode deixar linhas em branco. Salve quando estiver pronto.';

  @override
  String get lifeBreathingGuidance =>
      'Escolha um ritmo e acompanhe o cronômetro. Você pode pausar a qualquer momento.';

  @override
  String get settingsMentorSampleLabel => 'EXEMPLO DE ESTILO';

  @override
  String get settingsMentorCalmSample1 =>
      'Escolha um pequeno passo que pareça viável hoje.';

  @override
  String get settingsMentorCalmSample2 =>
      'Você pode ajustar seu plano sem abandoná-lo.';

  @override
  String get settingsMentorToughSample1 =>
      'Escolha sua próxima ação e decida quando vai realizá-la.';

  @override
  String get settingsMentorToughSample2 =>
      'Deixe o plano específico: o quê, quando e onde?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concentre-se no que você pode influenciar hoje.';

  @override
  String get settingsMentorStoicSample2 =>
      'Volte ao próximo passo que está ao seu alcance.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Ainda não há notas salvas nesta categoria.';

  @override
  String get settingsMemoryEmpty =>
      'Ainda não há notas salvas. Adicione uma nota acima para lembrar uma preferência ou um detalhe.';

  @override
  String get settingsMemoryExamples =>
      'Exemplo: “Prefiro treinar de manhã” ou “Estudo melhor em um ambiente silencioso”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Adicionado em $date';
  }

  @override
  String todaySleepComputationExplanation(
    String wakeTime,
    String bedTime,
    String tibMinutes,
    String tibHours,
    String solMinutes,
    String wasoMinutes,
    String tstMinutes,
    String tstHours,
    String efficiencyPercent,
  ) {
    return 'MÉTRICAS DO SONO — COMO SÃO CALCULADAS\n\n1) Tempo na cama (TIB)\n   = Horário de despertar − Horário de deitar\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Tempo total de sono (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Eficiência do sono (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinições\n  SOL  = Latência para início do sono (tempo para adormecer)\n  WASO = Vigília após o início do sono (tempo acordado durante a noite)\n\nRef.: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline =>
      '07:00 — experimente o início do dia';

  @override
  String get routinesSuggestMindRationale =>
      'Experimente um horário tranquilo que se encaixe na sua manhã.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — uma hora antes de dormir';

  @override
  String get routinesSuggestSleepRationale =>
      'Escolha um horário constante antes de dormir que funcione para você.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — fim da tarde';

  @override
  String get routinesSuggestMovementRationale =>
      'Experimente este horário e ajuste-o à sua agenda.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — combine com o café da manhã';

  @override
  String get routinesSuggestNutritionRationale =>
      'Use o café da manhã como lembrete da sua rotina.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — um bloco de foco pela manhã';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserve um bloco de foco que funcione para o seu dia.';

  @override
  String get rutinStringsRoutinesTitle => 'My routines';

  @override
  String get rutinStringsRoutineScreenTitle => 'Routine';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Today';

  @override
  String get rutinStringsRoutinesTodayCaption => 'routines completed';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'No routines for today';

  @override
  String get rutinStringsRoutineDoneToday => 'Done today';

  @override
  String get rutinStringsRoutineWaitingToday => 'Waiting today';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'last 7 days $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Complete today';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Complete $name today';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Completed';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Routine insights';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'No routines yet';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'You have no saved routines. They will be listed here once they exist.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'routines';

  @override
  String get rutinStringsInsightsTitle => 'Routine insights';

  @override
  String get rutinStringsInsightsConsistency => 'Consistency';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'last 30 days, average per routine';

  @override
  String get rutinStringsInsightsStatActive => 'Active routines';

  @override
  String get rutinStringsInsightsStatLast30 => 'Last 30 days';

  @override
  String get rutinStringsInsightsStatTotal => 'Total';

  @override
  String rutinStringsInsightTop(String name, int n) {
    return 'Your most completed routine in the last 30 days: $name ($n days).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Your strongest weekday: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'By area';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    return '$count completions · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Health data';

  @override
  String get rutinStringsRoutineStreakCaption => 'day streak';

  @override
  String get rutinStringsRoutineLongest => 'Longest';

  @override
  String get rutinStringsRoutineStrength => 'Habit strength';

  @override
  String get rutinStringsRoutineLast30 => 'Last 30 days';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n d';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'A grace day was used; the streak continues.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Today';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Details';

  @override
  String get rutinStringsRoutineKvArea => 'Area';

  @override
  String get rutinStringsRoutineKvFrequency => 'Frequency';

  @override
  String get rutinStringsRoutineKvStreakType => 'Streak type';

  @override
  String get rutinStringsRoutineKvCritical => 'Important';

  @override
  String get rutinStringsRoutineKvReminder => 'Reminder';

  @override
  String get rutinStringsRoutineKvTracking => 'Tracking';

  @override
  String get rutinStringsRoutineKvIdentity => 'Identity statement';

  @override
  String get rutinStringsRoutineKvTemplate => 'Template source';

  @override
  String get rutinStringsRoutineYes => 'Yes';

  @override
  String get rutinStringsHeatmapTitle => 'Last 12 weeks';

  @override
  String get rutinStringsHeatmapLegendDone => 'Done';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Skipped';

  @override
  String get rutinStringsHeatmapLegendNone => 'No record';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    return 'In the last 12 weeks: $done days done, $skipped skipped.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'done';

  @override
  String get rutinStringsHeatmapStateSkipped => 'skipped';

  @override
  String get rutinStringsHeatmapStateNone => 'no record';

  @override
  String get rutinStringsWeeklyTitle => 'Weekly completion';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Days done per week: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    return '$total days done in 12 weeks. Best week: $best days.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'No completed days in this period.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notes';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Domingo às 20:00 — revisão semanal';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Reserve um horário semanal para revisar suas finanças.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Experimente 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Escolha um horário regular que se encaixe no seu dia.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Considere uma revisão semanal';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Experimente uma frequência semanal e ajuste conforme necessário.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — um período de foco pela manhã';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Escolha um horário de estudo que se encaixe na sua agenda.';

  @override
  String get financeMerchantLabel => 'Estabelecimento';

  @override
  String get lifeJournalTemplatesSub =>
      'Gratidão, Estoicismo, Páginas matinais';

  @override
  String get brainInsightsRecordedData => 'DADOS REGISTRADOS';

  @override
  String get nightThemeSystem => 'Sistema';

  @override
  String get nightThemeLight => 'Claro';

  @override
  String get nightThemeDark => 'Escuro';

  @override
  String get nightThemeHelp =>
      'Sistema acompanha a aparência do seu dispositivo.';

  @override
  String get ageGateTitle => 'Antes de começar';

  @override
  String get ageGateIntro =>
      'Conte para nós o ano e o mês do seu nascimento. Guardamos apenas o resultado desta verificação, nunca a sua data de nascimento.';

  @override
  String get ageGateYearLabel => 'Ano de nascimento';

  @override
  String get ageGateMonthLabel => 'Mês de nascimento';

  @override
  String get ageGateContinue => 'Continuar';

  @override
  String get ageGateLockedTitle => 'O LifeOS não está disponível para você';

  @override
  String get ageGateLockedBody =>
      'Obrigado por ser sincero. O LifeOS foi feito para adultos, por isso não podemos abrir o app para você. Nada neste dispositivo foi apagado e você pode exportar seus dados a qualquer momento.';

  @override
  String get ageGateExportData => 'Exportar meus dados';

  @override
  String get health => 'Saúde';

  @override
  String get finance => 'Finanças';

  @override
  String get education => 'Educação';

  @override
  String get life => 'Vida';

  @override
  String get profile => 'Perfil';

  @override
  String get steps => 'Passos';

  @override
  String get sleep => 'Sono';

  @override
  String get heartRate => 'Frequência cardíaca';

  @override
  String get weight => 'Peso';

  @override
  String get budget => 'Orçamento';

  @override
  String get goals => 'Metas';

  @override
  String get journal => 'Diário';

  @override
  String get vehicle => 'Veículo';

  @override
  String get today => 'Hoje';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Adicionar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Carregando...';

  @override
  String get error => 'Erro';

  @override
  String get success => 'Sucesso';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get version => 'Versão';

  @override
  String get calories => 'Calorias';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carboidratos';

  @override
  String get fat => 'Gordura';

  @override
  String get fiber => 'Fibras';

  @override
  String get water => 'Água';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'O LifeOS é uma ferramenta criada para ajudar você a acompanhar métricas pessoais de saúde. Ele não se destina a diagnosticar, tratar ou oferecer orientação médica. Os dados e as análises do app não substituem um profissional de saúde qualificado.\n\nNão tome decisões sobre sua saúde com base apenas nos dados do LifeOS. Consulte um profissional de saúde habilitado antes de alterar qualquer medicamento, tratamento ou iniciar um novo regime.\n\nEm uma emergência, ligue imediatamente para o número de emergência da sua região.\n\nAo usar o LifeOS, você aceita este aviso.';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'Li e aceito este aviso';

  @override
  String get medicalDisclaimerAcceptButton => 'Continuar';

  @override
  String get medicalDisclaimerCloseButton => 'Fechar';

  @override
  String get close => 'Fechar';

  @override
  String get restorePurchases => 'Restaurar';

  @override
  String get restoreCompleted =>
      'Restauração solicitada. O acesso aparece após a verificação da compra. Se nada mudar, confira a conta usada na loja.';

  @override
  String get subscriptionActivated => 'Sua assinatura está ativa.';

  @override
  String get addVehicle => 'Adicionar veículo';

  @override
  String get invalidNumber => 'Insira um número válido';

  @override
  String get biologicalAge => 'Idade biológica';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Cruze padrões.';

  @override
  String get appFailureDetailsLabel => 'Detalhes';

  @override
  String get brainAskSectionLabel => 'PERGUNTE AO BRAIN';

  @override
  String get brainAskHelper =>
      'Faça uma pergunta com base nos dados da sua vida — por exemplo, \"o que faço nos dias em que durmo melhor?\"';

  @override
  String get brainAskThinking => 'O Brain está pensando…';

  @override
  String get brainAskButton => 'Perguntar ao Brain';

  @override
  String get brainDisclaimerShort =>
      'As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainInsightsEmpty =>
      'Ainda não há padrões. A análise precisa de pelo menos 14 dias com dados sobrepostos, como humor e sono nos mesmos dias. Um padrão não é garantido, mesmo quando há dados suficientes.';

  @override
  String get brainInsightsEmptyCta => 'Começar com um modelo';

  @override
  String get brainInsightActionCta => 'Transformar em rotina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Encontrei $total relações — $strong sinais fortes. Qual você quer explorar?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Todos · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fortes · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Nenhum padrão forte neste filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Os padrões são correlações. Força ≥ 0,85: forte · 0,60–0,85: possível · pelo menos 14 dias em comum. Não implicam causalidade — são sinais que variam juntos.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Quando \"$a\" aumenta, \"$b\" também tende a aumentar.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Quando \"$a\" aumenta, \"$b\" tende a diminuir.';
  }

  @override
  String get brainVerdictStrong => 'forte';

  @override
  String get brainVerdictCandidate => 'possível';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Medido em $n dias em comum (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Período: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlação, não causalidade — um sinal para acompanhar, não um diagnóstico.';

  @override
  String get brainInsightConfHigh => 'Confiança alta';

  @override
  String get brainInsightConfMedium => 'Confiança média';

  @override
  String get brainInsightConfLow => 'Confiança baixa';

  @override
  String get brainInsightConfUncertain => 'Incerto';

  @override
  String get periodSummaryTitle => 'Period summary';

  @override
  String get periodSummaryComputedNote =>
      'Calculated on this device from your records.';

  @override
  String get periodSummaryWeek => 'This week';

  @override
  String get periodSummaryMonth => 'This month';

  @override
  String get periodSummaryWeekSoFar =>
      'This week so far, compared with the same part of last week.';

  @override
  String get periodSummaryMonthSoFar =>
      'This month so far, compared with the same part of last month.';

  @override
  String get periodSummaryEmpty =>
      'No records in this area for this period yet.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on $count days',
      one: 'on 1 day',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Average $mean (lowest $min, highest $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'One value: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries marked as did not happen, counted as 0',
      one: '1 entry marked as did not happen, counted as 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'No records this period';

  @override
  String periodSummaryPrevious(String records) {
    return 'Previous period: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'No records in the previous period, so no comparison.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Average change: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Average unchanged';

  @override
  String get periodSummaryMeanTooLittle =>
      'Too few values to compare averages.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Averages could not be compared.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'Sources: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more records not listed',
      one: '1 more record not listed',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'did not happen';

  @override
  String get periodSummaryHiddenNote =>
      'Areas whose category is turned off in memory settings are not shown here.';

  @override
  String get periodSummaryNearZero => 'almost 0';

  @override
  String brainInsightConfDays(Object n) {
    return '$n dias de dados';
  }

  @override
  String brainInsightConfInsufficient(Object n) {
    return 'Dados insuficientes ($n dias) — nenhuma relação afirmada';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Uma relação, não uma causa';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais alto no dia seguinte.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais baixo no dia seguinte.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Intervalo de 95% para r: $low a $high.';
  }

  @override
  String brainInsightDetailSplit(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Dias com \"$a\" mais alto (n=$highDays): \"$b\" teve média $highMean · dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightDetailSplitLagged(
    Object a,
    Object b,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Depois de dias com \"$a\" mais alto (n=$highDays): \"$b\" no dia seguinte teve média $highMean · depois de dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais alto $days dias depois.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    return 'Depois de um dia com \"$a\" mais alto, \"$b\" tende a ser mais baixo $days dias depois.';
  }

  @override
  String brainInsightDetailSplitLater(
    Object a,
    Object b,
    int days,
    Object highDays,
    Object highMean,
    Object lowDays,
    Object lowMean,
  ) {
    return 'Depois de dias com \"$a\" mais alto (n=$highDays): \"$b\" $days dias depois teve média $highMean · depois de dias mais baixos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": ainda não há dias em comum suficientes — faltam: $days.';
  }

  @override
  String get appLockTitle => 'O LifeOS está bloqueado';

  @override
  String get appLockSubtitle => 'Desbloqueie para continuar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockReason => 'Desbloqueie o LifeOS para ver seus dados';

  @override
  String get appLockUnavailable =>
      'Configure Face ID, Touch ID, digital ou um código do dispositivo para usar o bloqueio do app.';

  @override
  String get appLockSettingTitle => 'Bloqueio do app';

  @override
  String get appLockSettingSub =>
      'Pedir Face ID, digital ou o código do dispositivo ao abrir o LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Pular um dia não desfaz um hábito — pesquisas mostram que uma única pausa não faz você voltar atrás. Retome de onde parou.';

  @override
  String get reengageChannelName => 'Lembretes gentis';

  @override
  String get reengageChannelDesc =>
      'Um convite ocasional e gentil para rever o que seu gêmeo aprendeu — sem insistência.';

  @override
  String get earlyWindowTitle => 'Segunda semana — a curva mais difícil';

  @override
  String get earlyWindowBody =>
      'Os hábitos se consolidam em cerca de 66 dias, em média, e é nas semanas 2–3 que a maioria das pessoas tropeça. Pular um dia não desfaz nada — pequenos passos bastam.';

  @override
  String get reengageTitle => 'Uma semana tranquila — tudo bem';

  @override
  String get reengageBody =>
      'Dois minutos bastam para ver o que seu gêmeo aprendeu sobre você. Não é preciso registrar nada.';

  @override
  String get routinesTodayCompleteAction => 'Concluir';

  @override
  String get routinesSkipToday => 'Pular hoje de propósito';

  @override
  String get routinesSkipTodaySub =>
      'Não prejudica sua sequência nem sua força — é uma escolha, não uma falha.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name foi pulado hoje — sua sequência está preservada.';
  }

  @override
  String get todayFreshStartKicker => 'RECOMEÇO';

  @override
  String get todayFreshStartWeek =>
      'Nova semana — um bom momento para começar algo pequeno.';

  @override
  String get todayFreshStartMonth =>
      'Novo mês — um bom momento para começar algo pequeno.';

  @override
  String get todayFreshStartCta => 'Explorar programas';

  @override
  String get todayFreshStartDismiss => 'Hoje não';

  @override
  String get routinesStrengthLabel => 'FORÇA DO HÁBITO';

  @override
  String get routinesStrengthHint =>
      'Os dias recentes têm mais peso — uma falha reduz a força, mas nunca a zera.';

  @override
  String get settingsRowYourDataTitle => 'Sobre seus dados';

  @override
  String get settingsRowYourDataSub =>
      'Onde ficam, o que a IA vê, o que é sincronizado';

  @override
  String get yourDataTitle => 'Seus dados';

  @override
  String get yourDataHero =>
      'Registros locais. Entradas manuais funcionam offline.';

  @override
  String get yourDataWhereTitle => 'ONDE FICAM';

  @override
  String get yourDataWhereBody =>
      'O LifeOS mantém os registros neste dispositivo. Se você ativar a sincronização na nuvem, os registros das medições compatíveis também serão enviados à sua conta. A proteção do armazenamento depende da plataforma e do tipo de armazenamento.';

  @override
  String get yourDataAiTitle => 'O QUE A IA VÊ';

  @override
  String get yourDataAiBody =>
      'A IA online recebe apenas o texto mostrado em uma aprovação separada para cada solicitação, incluindo uma data de referência local quando necessário. A aprovação informa o provedor e o modelo. Seu histórico salvo, suas fotos e seus áudios não são anexados automaticamente. O registro manual funciona offline sem IA.';

  @override
  String get yourDataSyncTitle =>
      'O QUE É SINCRONIZADO — SOMENTE SE VOCÊ ATIVAR';

  @override
  String get yourDataSyncBody =>
      'A sincronização na nuvem fica desativada até você habilitá-la em uma conta conectada. Ela abrange as medições e registros compatíveis; não é um backup completo de todas as áreas. Revise os detalhes de privacidade antes de ativar a sincronização ou fontes de dados externas.';

  @override
  String get yourDataProofTitle => 'CONFIRA POR CONTA PRÓPRIA';

  @override
  String get yourDataProofBody =>
      'O registro manual e as análises locais disponíveis funcionam offline. A IA online opcional precisa de conexão, serviço disponível e sua aprovação do texto exato de cada solicitação. A sincronização na nuvem é uma escolha separada; o registro manual continua disponível quando a IA está indisponível.';

  @override
  String get yourDataYoursTitle => 'OS DADOS SÃO SEUS PARA LEVAR';

  @override
  String get yourDataBackupCta => 'Faça backup dos seus dados';

  @override
  String get yourDataPolicyCta => 'Política de privacidade';

  @override
  String get todayCaptureHint => 'Digite: \"café 45, água 500, dormi 8 horas\"';

  @override
  String get todayCaptureVoiceStart => 'Conte seu dia';

  @override
  String get todayCaptureVoiceStop => 'Parar e inserir o texto';

  @override
  String get todayCaptureVoiceUnavailable =>
      'A entrada por voz não está disponível neste dispositivo ou idioma. Você pode digitar.';

  @override
  String todayCaptureSaved(Object count) {
    return '$count registros salvos';
  }

  @override
  String get captureSheetTitle => 'VEJA O QUE ENTENDI';

  @override
  String get captureSheetUnknown => 'não entendido — não será salvo';

  @override
  String get captureSheetUnknownLabel => 'Não entendido';

  @override
  String get captureSheetLowConfidence => 'confira isto';

  @override
  String get captureSheetEdit => 'Corrigir valor';

  @override
  String get captureSheetEditInvalid =>
      'Este valor não corresponde a este tipo de registro.';

  @override
  String captureSheetApply(Object count) {
    return 'Adicionar $count registros';
  }

  @override
  String get captureSheetCancel => 'Cancelar';

  @override
  String get captureTypeExpense => 'Despesa';

  @override
  String get captureTypeIncome => 'Receita';

  @override
  String get captureTypeWater => 'Água';

  @override
  String get captureTypeSleep => 'Sono';

  @override
  String get captureTypeCaffeine => 'Cafeína';

  @override
  String get captureTypeWorkout => 'Exercício';

  @override
  String get captureTypeSteps => 'Passos';

  @override
  String get captureTypeMood => 'Humor';

  @override
  String get captureTypeBill => 'Fatura';

  @override
  String get captureTypeAppointment => 'Compromisso';

  @override
  String get captureTypeWarranty => 'Garantia';

  @override
  String get captureTypeReceipt => 'Recibo';

  @override
  String get captureSheetDateNeeded => 'data necessária';

  @override
  String get captureTwinTitle => 'Parece duplicado';

  @override
  String get captureTwinBody =>
      'Você já salvou algo muito parecido. Adicionar mesmo assim?';

  @override
  String get captureTwinAdd => 'Adicionar mesmo assim';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count já salvo(s) — ignorado(s)';
  }

  @override
  String get financeDueTitle => 'VENCE AGORA';

  @override
  String get financeDueConfirm => 'Registrar';

  @override
  String get financeDueSkip => 'Pular';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title registrado';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / ano';
  }

  @override
  String get financeSubsDueBadge => 'vence agora';

  @override
  String get financeSubKindSubscription => 'Assinatura';

  @override
  String get financeSubKindBill => 'Conta';

  @override
  String get financeSubKindRent => 'Aluguel';

  @override
  String get financeSubKindSalary => 'Salário';

  @override
  String get financeSubsFieldNextCharge => 'Próximo vencimento (opcional)';

  @override
  String get financeBudgetMethodFlat => 'Livre';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Base zero';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Não alocado: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Alocado em excesso: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Cada unidade tem uma função.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Nenhuma receita registrada neste mês — não é possível calcular metas, e não vamos inventá-las.';

  @override
  String get financeBudgetApply503020 => 'Aplicar a partir da receita real';

  @override
  String get financeBudget503020Applied =>
      '3 envelopes definidos a partir da receita real deste mês';

  @override
  String get financeBudgetCatNeeds => 'Necessidades';

  @override
  String get financeBudgetCatWants => 'Desejos';

  @override
  String get financeBudgetCatSavings => 'Economia';

  @override
  String get financeReflectTitle => 'REFLEXÃO SEMANAL';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Nesta semana você gastou $amount — $category foi a principal categoria.';
  }

  @override
  String get financeReflectQuestion =>
      'O que fez sentido e o que foi hábito? Sem julgamento — apenas observe.';

  @override
  String get financeReflectCta => 'Anotar';

  @override
  String get financeReflectJournalTitle => 'Reflexão financeira semanal';

  @override
  String get financeReflectSaved => 'Salvo no seu diário';

  @override
  String get financeDueNotifTitle => 'Um item recorrente está vencendo';

  @override
  String get financeDueNotifBody =>
      'Confirme ou pule na tela Finanças — nada é registrado sem você.';

  @override
  String get financeReflectNotifTitle => 'Reflexão financeira de 2 minutos';

  @override
  String get financeReflectNotifBody =>
      'A semana está terminando — veja rapidamente para onde foi seu dinheiro.';

  @override
  String get brainInsightHideWrong => 'Incorreto · ocultar';

  @override
  String get brainMiniChartInsufficient => 'dados insuficientes';

  @override
  String get brainAskFieldHint => 'Faça uma pergunta ao seu Brain…';

  @override
  String get brainAnswerNeedsModel =>
      'A IA está indisponível. Seus dados salvos e padrões locais continuam disponíveis.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Com base em $count células — apenas seus dados.';
  }

  @override
  String get brainSettingsTopBar => 'Configurações do Brain';

  @override
  String get brainSettingsSubtitle =>
      'Gerencie a disponibilidade do Brain, o armazenamento local e as opções de privacidade.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDADE';

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsCycleSection =>
      '🩸 ACOMPANHAMENTO MENSTRUAL / DO CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Fica inteiramente no seu dispositivo. Se você ativar, um cartão do ciclo aparecerá na tela Hoje; as informações da fase serão incluídas nas análises junto com humor e sono.';

  @override
  String get brainSettingsOpenCycleTracking => 'Ativar acompanhamento do ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Cartão do ciclo ativado na tela Hoje.';

  @override
  String get brainSettingsStatsSection => '📊 ESTATÍSTICAS DO BRAIN';

  @override
  String get brainSettingsReportDesc =>
      'Viu algo incorreto ou inadequado na IA? Sinalize — seu relato fica privado neste dispositivo.';

  @override
  String get aiReportTitle => 'Relatar uma resposta da IA';

  @override
  String get aiReportSubtitle =>
      'Sinalize uma resposta de IA incorreta ou inadequada. Sua denúncia fica salva neste dispositivo; você também pode enviá-la ao suporte por e-mail.';

  @override
  String get aiReportReasonInaccurate => 'Incorreto';

  @override
  String get aiReportReasonInappropriate => 'Inadequado';

  @override
  String get aiReportReasonUnhelpful => 'Pouco útil';

  @override
  String get aiReportReasonOther => 'Outro';

  @override
  String get aiReportNoteHint => 'Adicione detalhes (opcional)';

  @override
  String get aiReportSubmit => 'Enviar relato';

  @override
  String get aiReportSaved =>
      'Obrigado — seu relato foi salvo neste dispositivo.';

  @override
  String get brainSettingsResetSection => '🗑 REDEFINIR BRAIN';

  @override
  String get brainSettingsResetDesc =>
      'Exclui permanentemente todas as células de conhecimento do seu Brain. Isso não pode ser desfeito — tenha cuidado.';

  @override
  String get brainSettingsResetting => 'Redefinindo…';

  @override
  String get brainSettingsResetButton => 'Redefinir Brain';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Seu Brain permanece neste dispositivo; a IA online recebe somente o texto que você aprova em cada solicitação. As sugestões são informativas; não são orientação médica nem de investimentos.';

  @override
  String get brainSettingsDisclaimer =>
      'As sugestões do Brain usam as informações disponíveis no app. São apenas informativas, não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainSettingsPrivacyCard =>
      'Os registros do Brain são armazenados neste dispositivo. O status do armazenamento é mostrado aqui, incluindo um aviso se os registros forem temporários. A IA online opcional envia apenas o texto que você aprova para cada solicitação; a sincronização na nuvem e as fontes de dados externas são escolhas separadas.';

  @override
  String get brainStorageFallbackWarning =>
      'Não foi possível abrir o banco de dados criptografado do Brain neste dispositivo, então ele está funcionando na memória temporária: tudo o que for escrito nesta sessão NÃO será salvo e será perdido ao fechar o app. Reiniciar o app geralmente resolve.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nível';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Carregado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Recursos';

  @override
  String get brainTierBasic => 'Básico (somente texto)';

  @override
  String get brainTierStandard => 'Padrão (texto + RAG)';

  @override
  String get brainTierFull => 'Completo (multimodal)';

  @override
  String get brainTierNone => 'Nenhum';

  @override
  String get brainCapabilityGenerate => 'Geração de texto';

  @override
  String get brainCapabilityEmbed => 'Busca semântica';

  @override
  String get brainCapabilityFunctionCall => 'Extração estruturada';

  @override
  String get brainCapabilityTranscribe => 'Fala para texto';

  @override
  String get brainCapabilityVision => 'Compreensão visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Seu Brain ainda não tem células de conhecimento. Alimente-o com a \"Configuração do Brain\" ou processe seu dia com o \"Z-Report\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Seu Brain tem $count células de conhecimento.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Não foi possível carregar o modelo. Verifique a memória disponível no dispositivo. Novos downloads precisam de conexão, consentimento para baixar e uma credencial verificada do Hugging Face. Você pode tentar novamente.';

  @override
  String get brainSettingsResetDone => 'Seu Brain foi redefinido.';

  @override
  String get brainSettingsResetDialogBody =>
      'TODAS as células de conhecimento do seu Brain (perfil de saúde, metas, dias processados, padrões extraídos) serão excluídas permanentemente.';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta ação não pode ser desfeita.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configuração do Brain';

  @override
  String get brainSetupTitle => 'Alimente seu Brain';

  @override
  String get brainSetupSubtitle =>
      'As informações que você fornece ficam NO SEU DISPOSITIVO e formam seu Brain pessoal. Elas não são anexadas automaticamente às solicitações de IA online — a IA opcional envia apenas o texto que você aprova a cada vez. Compartilhe o quanto quiser; tudo é opcional.';

  @override
  String get privacyHook3 =>
      'A IA online opcional precisa de conexão e da sua aprovação do texto exato de cada solicitação. A aprovação informa o provedor e o modelo. Os registros manuais funcionam sem IA.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SAÚDE';

  @override
  String get brainSetupHealthDesc =>
      'Para o Brain manter as sugestões seguras — o que você adiciona não é um diagnóstico, é apenas contexto.';

  @override
  String get brainSetupDiseasesLabel => 'Condições';

  @override
  String get brainSetupDiseasesHint => 'Ex.: diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'Ex.: amendoim, pólen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'Ex.: metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'Ex.: vitamina D, ômega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 QUEM SOU HOJE';

  @override
  String get brainSetupCurrentSelfHint =>
      'Como você se descreveria neste momento?';

  @override
  String get brainSetupDreamSelfSection => '✨ QUEM QUERO SER';

  @override
  String get brainSetupDreamSelfHint => 'Quem você quer se tornar?';

  @override
  String get brainSetupGoalsSection => '🎯 METAS';

  @override
  String get brainSetupGoalsDesc => 'Podem ser concretas ou abstratas.';

  @override
  String get brainSetupGoalsLabel => 'Suas metas';

  @override
  String get brainSetupGoalsHint =>
      'Correr uma maratona / Menos tempo de tela…';

  @override
  String get brainSetupSeeding => 'Construindo o Brain…';

  @override
  String get brainSetupBuildButton => 'Construir meu Brain';

  @override
  String get brainSetupSkipButton => 'Pular por enquanto';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Adicione pelo menos uma informação para construir seu Brain (uma condição, uma meta ou \"quem sou hoje\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Seu Brain foi construído com $count informações.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Seu Brain foi construído com $count informações. Agora está pronto para interpretar seus dias apenas com seus dados.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Não foram encontradas informações para adicionar ao Brain. Preencha os campos e tente novamente, se quiser.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · CONSTRUÍDO';

  @override
  String get brainSetupDisclaimer =>
      'As informações que você fornece ficam no seu dispositivo. As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainSetupAddButton => 'Adicionar';

  @override
  String get brainZReportMicFailed =>
      'Não foi possível iniciar o microfone — a gravação não começou e nada foi capturado. Verifique a permissão do microfone ou apenas digite seu dia abaixo.';

  @override
  String get brainZReportMicDenied =>
      'O acesso ao microfone foi negado, então a gravação não começou. Para permitir, abra os Ajustes, vá nas permissões deste app e ative o microfone — ou escreva seu dia abaixo.';

  @override
  String get brainZReportMicOpenSettings => 'Abrir ajustes';

  @override
  String get brainZReportPhotoPrompt =>
      'Descreva os alimentos e as bebidas que você vê nesta foto, com porções aproximadas. Responda em uma frase curta. Se não tiver certeza, diga isso em vez de adivinhar.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Não foi possível analisar algumas fotos, que foram deixadas de fora. Confira o texto acima antes de processar.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Suas fotos não foram analisadas: a análise de fotos não está disponível no momento. Elas não foram adicionadas ao relatório de hoje.';

  @override
  String get brainZReportAbsentValue => 'não aconteceu';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Processe seu dia no Brain';

  @override
  String get brainZReportSubtitle =>
      'À noite, descreva seu dia em algumas frases — o Brain aprende apenas com os SEUS dados, que ficam no dispositivo. Se você usar a IA online para processá-los, somente o texto que você aprova é enviado.';

  @override
  String get brainZReportVoiceSection => '🎙 RELATO POR VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Inicie a gravação, conte seu dia e pare. Após a transcrição, você pode editar o texto abaixo — ou digitá-lo por conta própria.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DA REFEIÇÃO';

  @override
  String get brainZReportFoodDesc =>
      'Fotografe suas refeições — quando a IA estiver pronta, ela analisará cada foto automaticamente (tipo de alimento + porção).';

  @override
  String get brainZReportTakePhoto => 'Tirar foto';

  @override
  String get brainZReportPickGallery => 'Escolher da galeria';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analisada automaticamente quando a IA estiver pronta.';

  @override
  String get brainZReportProcessSection => '📝 PROCESSAR O DIA';

  @override
  String get brainZReportProcessing => 'O Brain está processando…';

  @override
  String get brainZReportEmptyNote =>
      'Para processar, primeiro descreva seu dia em algumas frases ou adicione uma foto de refeição.';

  @override
  String get brainZReportNoMetrics =>
      'Ainda não foi possível extrair algo mensurável deste relato.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count medições foram processadas no Brain. Seu dia agora faz parte dos padrões entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · PROCESSADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas aguardam confirmação (possível contagem duplicada): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'O que você fez hoje? Ex.: \"Bebi 2 litros de água, dei 8.000 passos, caminhei 30 minutos à noite…\"';

  @override
  String get brainZReportTranscribing => 'Transcrevendo…';

  @override
  String get brainZReportStopRecording => 'Parar gravação';

  @override
  String get brainZReportStartRecording => 'Iniciar gravação';

  @override
  String get brainZReportRecordingPulse => 'Gravando';

  @override
  String get brainZReportDisclaimer =>
      'As sugestões são apenas informativas; não constituem diagnóstico nem orientação de investimentos.';

  @override
  String get brainCycleOptInQuestion =>
      'Quer acompanhar sua menstruação / seu ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Os dados ficam inteiramente no seu dispositivo e nunca saem dele. Você pode desativar e excluir tudo a qualquer momento.';

  @override
  String get brainCycleOptInYes => 'Sim, configurar';

  @override
  String get brainCycleOptInNo => 'Não';

  @override
  String get brainCycleOptInSkip => 'Pular por enquanto';

  @override
  String get brainCycleSetupTitle => 'CONFIGURAÇÃO DO CICLO';

  @override
  String get brainCycleAvgLength => 'Duração média do ciclo';

  @override
  String get brainCycleLastPeriodStart => 'Início da última menstruação';

  @override
  String get brainCycleRegularityLabel => 'Regularidade';

  @override
  String get brainCycleStatusOptional => 'Situação (opcional)';

  @override
  String get brainCycleClear => 'limpar';

  @override
  String get brainCycleSaving => 'Salvando…';

  @override
  String get brainCycleSave => 'Salvar';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value dias';
  }

  @override
  String get brainCycleChange => 'alterar';

  @override
  String get brainCycleTodaysPhase => 'FASE DE HOJE';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Latest test · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'values';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'reference $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'This value';

  @override
  String get saglikDetayStringsConsultTag => 'Talk to a doctor';

  @override
  String get saglikDetayStringsRecoveryToday => 'Recovery · today';

  @override
  String get saglikDetayStringsFactors => 'Factors';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Recovery appears here once sleep, HRV or heart-rate data is available.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'No stress entries yet.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analysis · latest';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performance · $def nutrition and metabolic';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'insights';

  @override
  String get saglikDetayStringsSeverityAlert => 'Alert';

  @override
  String get saglikDetayStringsSeverityWarning => 'Attention';

  @override
  String get saglikDetayStringsSeverityNudge => 'Suggestion';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Training';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Nutrition';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Meds';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Routine';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'This screen shows your saved program. Changing it by chat is coming soon.';

  @override
  String get saglikDetayStringsProgramActive => 'Active';

  @override
  String get saglikDetayStringsProgramPaused => 'Paused';

  @override
  String get brainCycleEdit => 'Editar';

  @override
  String get brainCycleLengthRow => 'Duração do ciclo';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count dias';
  }

  @override
  String get brainCycleStatusRow => 'Status';

  @override
  String get brainCycleRegularityRegular => 'Regular';

  @override
  String get brainCycleRegularityIrregular => 'Irregular';

  @override
  String get brainCycleStatusPregnancy => 'Gravidez';

  @override
  String get brainCycleStatusBreastfeeding => 'Amamentação';

  @override
  String get brainCycleStatusBirthControl => 'Anticoncepcional';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopausa';

  @override
  String get brainCycleSyncAction => 'Atualizar a partir dos dados de saúde';

  @override
  String get brainCycleSyncDialogTitle => 'Atualizar a referência do ciclo?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Seus dados de saúde indicam o início da última menstruação em $date. Atualizar a referência do ciclo para esta data?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Atualizar';

  @override
  String get brainCycleSyncDialogCancel => 'Cancelar';

  @override
  String get brainCycleSyncNoData =>
      'Nenhum registro menstrual encontrado nos seus dados de saúde.';

  @override
  String get brainCycleSyncDenied =>
      'Permissão negada. Ative o acesso nas configurações de Saúde para sincronizar.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Lê diretamente do Apple Health / Health Connect. Nada sai do seu dispositivo.';

  @override
  String get brainMoodErrorRead =>
      'Não foi possível ler agora. Seus dados estão seguros no dispositivo.';

  @override
  String get brainMoodRetry => 'Tentar de novo';

  @override
  String get brainMoodTodayLabel => 'HOJE';

  @override
  String get brainMoodEditLink => 'editar';

  @override
  String get brainMoodRow => 'Seu humor';

  @override
  String get brainEnergyRow => 'Energia';

  @override
  String get brainMoodFormTitle => 'COMO VOCÊ ESTÁ HOJE?';

  @override
  String get brainMoodLabel => 'Humor';

  @override
  String get brainMoodFactorsLabel => 'Fatores contribuintes';

  @override
  String get brainMoodFactorsHide => 'ocultar';

  @override
  String get brainMoodFactorsAdd => 'adicionar';

  @override
  String get brainMoodSaving => 'Salvando…';

  @override
  String get brainMoodSave => 'Salvar';

  @override
  String get brainMoodHistoryDisconnected =>
      'Não foi possível conectar. Seus dados estão seguros no dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Você ainda não tem registros de humor. Faça o primeiro.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 dias';

  @override
  String get brainMoodHistorySubtitle =>
      'Seu humor dia a dia. Quanto maior, melhor.';

  @override
  String get brainMoodHistoryRecentEntries => 'REGISTROS RECENTES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energia $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Sequência atual';

  @override
  String get brainStreakLongest => 'Mais longa';

  @override
  String brainStreakRestart(Object days) {
    return 'Recomece — seu recorde foi de $days dias 💪';
  }

  @override
  String get brainStreakOneDay => '1 dia';

  @override
  String brainStreakDays(Object count) {
    return '$count dias';
  }

  @override
  String get brainStreakFreezeActive =>
      'Proteção ativa — sua sequência está preservada';

  @override
  String get brainStreakHeatmapEmpty =>
      'Ainda não há dados. Conclua seu primeiro dia.';

  @override
  String get brainStreakLegendCompleted => 'concluído';

  @override
  String get brainStreakLegendSkipped => 'pulado';

  @override
  String get brainStreakLegendMissed => 'não realizado';

  @override
  String get brainStreakBadgeDay => 'dias';

  @override
  String get brainDomainAddAction => '+ Adicionar';

  @override
  String get brainDomainTodayLabel => 'HOJE';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Ainda não há resumo de hoje. Ele é preenchido ao longo do dia.';

  @override
  String get educationAreaTitle => 'Áreas · Educação';

  @override
  String get educationPillToday => 'Hoje';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Livros';

  @override
  String get educationCoursesEmpty => 'Você ainda não adicionou cursos.';

  @override
  String get educationBooksEmpty => 'Você ainda não adicionou livros.';

  @override
  String get lifeDailySummaryTitle => 'Resumo diário';

  @override
  String get domainContentEmptyDefault =>
      'Ainda não há dados. Faça seu primeiro registro.';

  @override
  String get healthRoleCoach => 'TREINADOR';

  @override
  String get brainMetricWater => 'Água';

  @override
  String get brainMetricSleep => 'Sono';

  @override
  String get brainMetricSteps => 'Passos';

  @override
  String get brainMetricMood => 'Humor';

  @override
  String get brainMetricWorkout => 'Treino';

  @override
  String get brainMetricWeight => 'Peso';

  @override
  String get brainMetricCaffeine => 'Cafeína';

  @override
  String get brainMetricScreenTime => 'Tempo de tela';

  @override
  String get brainMetricMeditation => 'Meditação';

  @override
  String get brainMetricReading => 'Leitura';

  @override
  String get brainMetricGratitude => 'Gratidão';

  @override
  String get brainMetricEnergy => 'Energia';

  @override
  String get brainMetricCyclePhase => 'Fase do ciclo';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plano';

  @override
  String get educationPillReview => 'Revisão';

  @override
  String get educationAddTaskTemplateChip => 'Adicionar tarefa / modelo';

  @override
  String get educationHubSheetTitle => 'Educação · Adicionar tarefa / modelo';

  @override
  String get educationHubSheetSubtitle =>
      'Tarefa rápida, modelo pronto ou ferramentas avançadas.';

  @override
  String get educationSectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get educationHubNewTaskTitle => 'Nova tarefa';

  @override
  String get educationHubNewTaskSub => 'Adicionar curso, livro ou atividade';

  @override
  String get educationHubNewBookTitle => 'Novo livro';

  @override
  String get educationHubNewBookSub => 'Adicionar à lista de leitura';

  @override
  String get educationSectionStudyTemplates => 'MODELOS DE ESTUDO';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variações do Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Clássico 25/5, 52/17, 90 min · 5 variações';

  @override
  String get educationHubStudyTechniquesTitle => 'Técnicas de estudo';

  @override
  String get educationHubStudyTechniquesSub =>
      'Repetição espaçada, Recordação ativa, Feynman';

  @override
  String get educationSectionAdvancedTools => 'FERRAMENTAS AVANÇADAS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planejamento semanal';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Metas semanais de estudo por curso';

  @override
  String get educationHubWeeklyReviewTitle => 'Revisão semanal';

  @override
  String get educationHubWeeklyReviewSub =>
      'Compare o tempo de estudo registrado com seu plano semanal';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modelos de rotina';

  @override
  String get educationHubRoutineTemplatesSub => 'Blocos de estudo pela manhã';

  @override
  String get educationHubHistoryTitle => 'Histórico';

  @override
  String get educationHubHistorySub => 'Histórico de estudo registrado';

  @override
  String get educationHeroThisWeek => 'NESTA SEMANA';

  @override
  String get educationHeroStudyLabel => 'de estudo';

  @override
  String get educationPomodoroAppBar => 'Educação · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Sessão $session · faltam $minutes minutos.';
  }

  @override
  String get educationPomodoroFocusMode => 'modo foco';

  @override
  String get educationPomodoroShortBreak => 'pausa curta';

  @override
  String get educationPomodoroLongBreak => 'pausa longa';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Retomar';

  @override
  String get educationPomodoroBreak => 'Pausa';

  @override
  String get educationPomodoroReset => 'Redefinir';

  @override
  String get educationPomodoroTodaySessions => 'Registros de estudo de hoje';

  @override
  String get educationPomodoroTodayTotalFocus => 'Tempo de estudo hoje';

  @override
  String get educationHistoryAppBar => 'Educação · Histórico';

  @override
  String get educationHistoryStudyHistory => 'HISTÓRICO DE ESTUDO';

  @override
  String get educationHistorySubtitle => 'Constância e semanas recentes.';

  @override
  String get educationHistoryEmpty =>
      'Ainda não há tempo de estudo registrado. As sessões de Pomodoro concluídas (e os registros de estudo que você inserir) formarão seu histórico aqui.';

  @override
  String get educationHistoryRecentWeeks => 'SEMANAS RECENTES';

  @override
  String get educationHistoryThisWeek => 'Esta semana';

  @override
  String get educationHistoryLastWeek => 'Semana passada';

  @override
  String get educationHistoryTwoWeeksAgo => 'Há 2 semanas';

  @override
  String get educationHistoryThreeWeeksAgo => 'Há 3 semanas';

  @override
  String get educationHistoryConsistencyHeatmap =>
      'Mapa de calor de constância';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 dias';

  @override
  String get educationRoutineEditorAppBar => 'Educação · Editar agenda';

  @override
  String get educationRoutineEditorNoBlocks => 'Nenhum bloco para este dia';

  @override
  String get educationRoutineEditorAddBlock => 'Adicionar bloco';

  @override
  String get educationRoutineEditorNewBlock => 'NOVO BLOCO';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Adicione um bloco de estudo';

  @override
  String get educationRoutineEditorTitleHint => 'Título (ex.: Estudo matinal)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Início: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fim: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Matéria (opcional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tarefa';

  @override
  String get educationTaskDetailNotFound => 'Tarefa não encontrada.';

  @override
  String get educationTaskDetailNoEstimate => 'Sem estimativa';

  @override
  String get educationTaskDetailCompleted => 'Concluído';

  @override
  String get educationTaskDetailInProgress => 'Em andamento';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '$minutes min de estudo hoje';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESSO';

  @override
  String get educationTaskDetailAddSession => 'ADICIONAR SESSÃO DE ESTUDO';

  @override
  String get educationTaskDetailMinutesHint => 'Minutos';

  @override
  String get educationTaskDetailAddSessionButton => 'Adicionar sessão';

  @override
  String get educationTaskDetailMarkCompleted => 'Marcar como concluída';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarefa concluída';

  @override
  String get educationTaskDetailTodayActivity => 'ATIVIDADE DE HOJE';

  @override
  String get saglikStringsSleepDetail => 'Sleep details';

  @override
  String get saglikStringsWeek => 'Week';

  @override
  String get saglikStringsMonth => 'Month';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    return 'Last $days nights · average';
  }

  @override
  String get saglikStringsSleepBest => 'Best';

  @override
  String get saglikStringsSleepShortest => 'Shortest';

  @override
  String saglikStringsSleepChartTitle(int days) {
    return 'Last $days nights';
  }

  @override
  String get saglikStringsSleepTarget7 => 'target 7 h';

  @override
  String get saglikStringsLastNight => 'Last night';

  @override
  String get saglikStringsSleepTotal => 'Time asleep';

  @override
  String get saglikStringsSleepInBed => 'In bed';

  @override
  String get saglikStringsSleepAwake => 'Awake';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Last record · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efficiency';

  @override
  String get saglikStringsSleepEmpty =>
      'No sleep records yet. You can tell the chat.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Your average sleep this period is $pct% below your target.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    return 'The average of $nights recorded nights is at or above your target.';
  }

  @override
  String get saglikStringsHourUnit => 'h';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'No data yet.';

  @override
  String get saglikStringsStressFactors => 'Factors';

  @override
  String get saglikStringsStressNoInputsNote =>
      'The score uses data from your device and records only; missing factors count with a default value.';

  @override
  String get saglikStringsMedsTaken => 'Taken';

  @override
  String get saglikStringsMedsPending => 'Pending';

  @override
  String get saglikStringsMedsEmpty =>
      'No medication or supplement plan for today.';

  @override
  String get saglikStringsMealsEmpty => 'No meal plan for today.';

  @override
  String get saglikStringsWaterToday => 'Water · today';

  @override
  String get saglikStringsWaterEmpty => 'No water records for today yet.';

  @override
  String get saglikStringsWaterLogs => 'Today\'s records';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Goal $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Today is a rest day.';

  @override
  String get saglikStringsProgramToday => 'Today\'s program';

  @override
  String get saglikStringsCardioEmpty => 'No cardio plan for today.';

  @override
  String get saglikStringsStretchEmpty => 'No stretch plan for today.';

  @override
  String get saglikStringsDone => 'Done';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min de estudo';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% salvo';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educação · Medição';

  @override
  String get educationTrackerDetailNotFound => 'Medição não encontrada.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESSO ATUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Nesta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos abaixo da meta';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Dentro do plano';

  @override
  String get educationTrackerDetailGoals => 'METAS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Meta semanal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Meta mensal';

  @override
  String get educationTrackerDetailDeadline => 'Prazo';

  @override
  String get educationTrackerDetailHealthScore =>
      'PONTUAÇÃO DE SAÚDE DA MEDIÇÃO';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Pontuação: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Tudo parece ótimo!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Pontuação: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros consistentes...';

  @override
  String get educationTrackerDetailForecast => 'PREVISÃO DE LONGO PRAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'No ritmo atual (média de 140 min/semana), você atingirá ~78% da meta anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugestão de meta adaptativa';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Você está superando sua meta semanal ($percent%)! Que tal aumentá-la em 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Aplicar';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Adicionar ao plano de amanhã (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Adicionar ao pacote semanal';

  @override
  String get educationWeeklyReviewAppBar => 'Educação · Revisão semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando relatório...';

  @override
  String get educationWeeklyReviewThisWeek => 'NESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Seu desempenho semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'DESEMPENHO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours de estudo';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Você concluiu $score% das metas desta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR MATÉRIA';

  @override
  String get educationWeeklyReviewAiCoachTag => 'COACH DE IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar metas automaticamente';

  @override
  String get educationAnalyticsAppBar => 'Educação · Análises';

  @override
  String get educationAnalyticsSubtitle => 'Mapa dos seus 30 dias.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Total de horas';

  @override
  String get educationAnalyticsKpiActiveDays => 'Dias ativos';

  @override
  String get educationAnalyticsKpiStreak => 'Sequência';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Foco %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DIAS · HORAS DIÁRIAS';

  @override
  String get educationAnalyticsLegendLow => 'baixo';

  @override
  String get educationAnalyticsLegendHigh => 'alto';

  @override
  String get educationAnalyticsLegendToday => 'hoje';

  @override
  String get educationAnalyticsFocusByHour => 'INTENSIDADE DE FOCO POR HORÁRIO';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUIÇÃO POR MATÉRIA';

  @override
  String get educationAnalyticsFootnote =>
      'Foco % considera interrupções durante o Pomodoro e uso do celular. A intensidade por horário usa uma janela móvel de 90 dias.';

  @override
  String get educationWeeklyPlanAppBar => 'Educação · Plano semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'META SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Defina sua meta.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total de horas semanais';

  @override
  String get educationWeeklyPlanAllocate => 'DISTRIBUIR TEMPO';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribua suas horas de meta entre os cursos ativos.';

  @override
  String get educationWeeklyPlanNoCourses => 'Nenhum curso para planejar.';

  @override
  String get educationWeeklyPlanSave => 'Salvar plano semanal';

  @override
  String get educationWeeklyPlanSaved => 'Plano salvo!';

  @override
  String get financePillToday => 'Hoje';

  @override
  String get financePillPortfolio => 'Carteira';

  @override
  String get financePillBudget => 'Orçamento';

  @override
  String get financePillGoals => 'Metas';

  @override
  String get financePillSubscriptions => 'Assinaturas';

  @override
  String get financePillNews => 'Notícias';

  @override
  String get financeTopBarHome => 'Áreas · Finanças';

  @override
  String get financeTopBarPortfolio => 'Finanças · Carteira';

  @override
  String get financeTopBarBudget => 'Finanças · Orçamento';

  @override
  String get financeTopBarGoals => 'Finanças · Metas';

  @override
  String get financeTopBarNews => 'Finanças · Notícias';

  @override
  String get financeTopBarNewEntry => 'Finanças · Nova transação';

  @override
  String get financeRoleTagFinance => 'FINANÇAS';

  @override
  String get financeRoleTagPlanner => 'PLANEJADOR';

  @override
  String get financeRoleTagGuide => 'GUIA';

  @override
  String get financeRoleTagCommentator => 'ANALISTA';

  @override
  String get financeAddTransactionTemplateChip =>
      'Adicionar transação / modelo';

  @override
  String get financeHubSheetTitle => 'Finanças · Adicionar transação / modelo';

  @override
  String get financeHubSheetSubtitle =>
      'Transação rápida, modelo financeiro pronto ou gerenciamento.';

  @override
  String get financeSectionQuickTransaction => 'TRANSAÇÃO RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Registro rápido de transação';

  @override
  String get financeHubQuickEntrySub =>
      'Receita, despesa, transferência · em um formulário';

  @override
  String get financeSectionFinanceTemplates => 'MODELOS FINANCEIROS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de orçamento';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Base zero, Envelopes · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle =>
      'Estratégias de investimento';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planos para quitar dívidas';

  @override
  String get financeHubDebtPlansSub => 'Bola de neve, Avalanche, Consolidação';

  @override
  String get financeSectionManagement => 'GERENCIAMENTO';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gerenciamento da carteira';

  @override
  String get financeHubPortfolioMgmtSub => 'Alocação de ativos';

  @override
  String get financeHubBudgetSub => 'Limites por categoria';

  @override
  String get financeHubGoalsSub => 'Reserva de emergência, casa, férias';

  @override
  String get financeHubSubscriptionsSub => 'Ver ativas + não utilizadas';

  @override
  String get financeHubNewsSub => 'Mercado + carteira';

  @override
  String get financeHubRulesTitle => 'Regras automáticas de categoria';

  @override
  String get financeHubRulesSub => 'Estabelecimento → categoria';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMÔNIO LÍQUIDO';

  @override
  String get financeEntryAddIncomeTitle => 'Adicionar receita';

  @override
  String get financeEntryAddExpenseTitle => 'Adicionar despesa';

  @override
  String get financeEntryAddSavingsTitle => 'Adicionar economia';

  @override
  String get financeEntryDefaultTitle => 'Finanças';

  @override
  String get financeEntryNounIncome => 'Receita';

  @override
  String get financeEntryNounExpense => 'Despesa';

  @override
  String get financeEntryNounSavings => 'Economia';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoje';

  @override
  String get financeEntryAmountLabel => 'VALOR';

  @override
  String get financeEntryCategoryLabel => 'CATEGORIA';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVESTIMENTO DE DESTINO';

  @override
  String get financeEntryNoteHint => 'Nota (opcional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Salvar $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'REGISTROS DE $noun DE HOJE';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Insira um valor válido';

  @override
  String get financeQuickSaveButton => 'Salvar transação';

  @override
  String get financeQuickSegmentExpense => 'Despesa';

  @override
  String get financeQuickSegmentIncome => 'Receita';

  @override
  String get financeQuickSegmentTransfer => 'Transferência';

  @override
  String get financeQuickFieldDescription => 'Descrição';

  @override
  String get financeQuickFieldDate => 'Data';

  @override
  String get financeQuickFieldAccount => 'Conta';

  @override
  String get financeQuickFieldTag => 'Etiqueta';

  @override
  String get financeQuickAddTagPlaceholder => '+ adicionar etiqueta';

  @override
  String get financeQuickCategoryLabel => 'CATEGORIA';

  @override
  String get financeCategoryGroceries => 'Supermercado';

  @override
  String get financeCategoryFood => 'Alimentação';

  @override
  String get financeCategoryTransport => 'Transporte';

  @override
  String get financeCategoryBills => 'Contas';

  @override
  String get financeCategoryHealth => 'Saúde';

  @override
  String get financeCategoryEntertainment => 'Lazer';

  @override
  String get financeCategoryEducation => 'Educação';

  @override
  String get financeCategoryOther => 'Outro';

  @override
  String get financeQuickAiCategorized =>
      'Classifiquei na categoria \"Supermercado\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Local + valor + horário → correspondência com o padrão do supermercado Migros. Se estiver errado, altere abaixo.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORIAS';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'DESPESAS FIXAS (automáticas)';

  @override
  String get financeRulesBackLabel => 'Finanças';

  @override
  String get financeRulesNewRuleLink => '+ Nova regra';

  @override
  String get financeRulesHeroTitle => 'Regras automáticas\nde categoria.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGRAS AUTOMÁTICAS DE CATEGORIA · $count ATIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Quando uma transação chega, estas regras são verificadas na ordem; a primeira categoria correspondente é atribuída.\"';

  @override
  String get financeRulesStatActive => 'regras ativas';

  @override
  String get financeRulesStatTotal => 'total de regras';

  @override
  String get financeRulesStatAccuracy => 'taxa de acerto';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regra \"$name\" excluída';
  }

  @override
  String get financeRulesFooterNote =>
      'As regras são executadas na ordem — a primeira correspondência prevalece. Novas transações são categorizadas automaticamente; você sempre pode alterar a categoria manualmente.';

  @override
  String get financeRulesDismissDelete => 'Excluir';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridade $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Ainda não há regras. Adicione uma para categorizar futuras transações automaticamente.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Criar primeira regra';

  @override
  String get financeRulesEditorTitle => 'Nova regra.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Defina uma condição e escolha a categoria de destino. Vou testá-la na primeira transação.\"';

  @override
  String get financeRulesEditorIfLabel => 'SE';

  @override
  String get financeRulesFieldDescription => 'descrição';

  @override
  String get financeRulesFieldAmount => 'valor';

  @override
  String get financeRulesFieldAccount => 'conta';

  @override
  String get financeRulesContainsLabel => 'CONTÉM';

  @override
  String get financeRulesValueHint => 'starbucks, cafeteria';

  @override
  String get financeRulesAssignCategoryLabel => 'ATRIBUIR CATEGORIA';

  @override
  String get financeRulesCategoryHint => 'cafeterias';

  @override
  String get financeRulesApplyNote =>
      '\"A partir de agora, as transações que corresponderem a esta regra serão categorizadas automaticamente quando você adicioná-las. As transações existentes mantêm a categoria que já têm.\"';

  @override
  String get financeRulesCancelButton => 'Cancelar';

  @override
  String get financeRulesSaveButton => 'Salvar regra';

  @override
  String get financeGoalsSectionActive => 'METAS ATIVAS';

  @override
  String get financeGoalsSectionCompleted => 'CONCLUÍDAS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESSO TOTAL DAS METAS';

  @override
  String get financeNewsSectionMarketSummary => 'RESUMO DO MERCADO';

  @override
  String get financeNewsHeroTitle => 'Manchetes de hoje.';

  @override
  String get financeNewsEmptyState => 'Nenhuma notícia.';

  @override
  String get financeNewsSentimentPositive => 'Em alta';

  @override
  String get financeNewsSentimentNegative => 'Em baixa';

  @override
  String get financeNewsSentimentNeutral => 'Neutro';

  @override
  String get financePortfolioSectionAllocation => 'ALOCAÇÃO';

  @override
  String get financePortfolioSectionHoldings => 'ATIVOS EM CARTEIRA';

  @override
  String get financePortfolioSectionMonthlySummary => 'RESUMO MENSAL';

  @override
  String get financePortfolioNetWorthLabel => 'PATRIMÔNIO LÍQUIDO';

  @override
  String get financePortfolioLast30Days => 'últimos 30 dias';

  @override
  String get financeSubsBackLabel => 'Finanças';

  @override
  String get financeSubsAddButton => '+ Adicionar assinatura';

  @override
  String get financeSubsCancelBothLink => 'Cancelar ambas →';

  @override
  String get financeSubsFooterNote =>
      'Os dados de uso são calculados a partir dos extratos bancários salvos e da frequência com que você abre o app.';

  @override
  String get financeSubsUnusedBadge => 'Não utilizado';

  @override
  String get healthTopBarLabel => 'Áreas · Saúde';

  @override
  String get healthPillToday => 'Hoje';

  @override
  String get healthPillTraining => 'Treinamento';

  @override
  String get healthPillNutrition => 'Nutrição';

  @override
  String get healthPillSleep => 'Sono';

  @override
  String get healthPillStress => 'Estresse';

  @override
  String get healthPillMedication => 'Medicação';

  @override
  String get healthPillMeasurement => 'Medição';

  @override
  String get healthPillBloodwork => 'Exames de sangue';

  @override
  String get healthAddRoutineLog => 'Adicionar rotina / registro';

  @override
  String get healthStressNowLevel => 'NÍVEL ATUAL DE ESTRESSE';

  @override
  String get healthStressCalm => 'Calmo';

  @override
  String get healthStressVeryHigh => 'Muito alto';

  @override
  String get healthStressSaveNow => 'Registrar agora';

  @override
  String get healthLast24Hours => 'ÚLTIMAS 24 HORAS';

  @override
  String get healthStressLevelLabel => 'Nível de estresse';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Estresse $level/10 salvo';
  }

  @override
  String get healthNewMeasurement => 'NOVA MEDIÇÃO';

  @override
  String get healthMeasurementType => 'Tipo de medição';

  @override
  String get healthMeasureWeight => 'Peso (kg)';

  @override
  String get healthMeasureBodyFat => 'Gordura corporal (%)';

  @override
  String get healthMeasureWaist => 'Cintura (cm)';

  @override
  String get healthMeasureHip => 'Quadril (cm)';

  @override
  String get healthMeasureChest => 'Peito (cm)';

  @override
  String get healthMeasureArm => 'Braço (cm)';

  @override
  String get healthValueLabel => 'Valor';

  @override
  String get healthValueHintExample => 'Ex.: 75,5';

  @override
  String get healthSaveButton => 'Salvar';

  @override
  String get healthRecentMeasurements => 'MEDIÇÕES RECENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value salvo';
  }

  @override
  String get healthHubSheetTitle => 'Saúde · Adicionar rotina / registro';

  @override
  String get healthHubSheetSubtitle =>
      'Escolha um registro rápido, um modelo pronto ou a central de gerenciamento.';

  @override
  String get healthQuickLog => 'REGISTRO RÁPIDO';

  @override
  String get healthAddActivity => 'Adicionar atividade';

  @override
  String get healthAddActivitySub =>
      'Treino, refeição, medição — em um formulário';

  @override
  String get healthReadyTemplates => 'MODELOS PRONTOS';

  @override
  String get healthWorkoutPrograms => 'Programas de treino';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planos alimentares';

  @override
  String get healthNutritionPlansSub =>
      'Mediterrânea, Keto, JI, Definição/Ganho · 9 planos';

  @override
  String get healthHubMedsTitle => 'Medicamentos';

  @override
  String get healthHubMedsSub => 'Acompanhe o que você toma e quando';

  @override
  String get healthHubStretchTitle => 'Programa de alongamento';

  @override
  String get healthHubStretchSub => 'Rotina de mobilidade, passo a passo';

  @override
  String get healthSupplementStacks => 'Combinações de suplementos';

  @override
  String get healthSupplementStacksSub =>
      'Manhã, noite, pré-treino · 8 combinações';

  @override
  String get healthManagement => 'GERENCIAMENTO';

  @override
  String get healthTrainingManagementMenu => 'Gerenciamento de treino';

  @override
  String get healthTrainingManagementMenuSub => 'Plano, série, progresso';

  @override
  String get healthNutritionManagementMenu => 'Gerenciamento nutricional';

  @override
  String get healthNutritionManagementMenuSub =>
      'Meta de macros, modelo de refeição';

  @override
  String get healthMedsSupplementMenu => 'Medicamentos e suplementos';

  @override
  String get healthMedsSupplementMenuSub => 'Regime ativo';

  @override
  String get healthRoutinesMenu => 'Rotinas';

  @override
  String get healthRoutinesMenuSub => 'Protocolo da manhã/noite';

  @override
  String get healthTimelineMenu => 'Linha do tempo da saúde';

  @override
  String get healthTimelineMenuSub => 'Eventos, marcos';

  @override
  String get healthRecoveryMenu => 'Análise de recuperação';

  @override
  String get healthRecoveryMenuSub => 'VFC, sono, carga de estresse';

  @override
  String get healthStressAnalyticsMenu => 'Análises de estresse';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frequência';

  @override
  String get healthIntegrationsMenu => 'Integrações de saúde';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlações, desempenho e análises de deficiências';

  @override
  String get healthBiologyMenu => 'Biologia e sinais vitais';

  @override
  String get healthBiologyMenuSub =>
      'Tendências dos sinais vitais e painéis de sangue e nutrientes';

  @override
  String get healthBodyMenu => 'Medidas corporais';

  @override
  String get healthBodyMenuSub => 'Cintura, quadril, peito e braço';

  @override
  String get healthBloodworkMenu => 'Exames de sangue';

  @override
  String get healthBloodworkMenuSub =>
      'Marcadores, intervalos de referência e tendências';

  @override
  String get healthWellnessScoreMenu => 'Pontuação de bem-estar';

  @override
  String get healthWellnessScoreMenuSub =>
      'Prontidão diária e detalhamento por área';

  @override
  String get healthReadinessLabel => 'PRONTIDÃO';

  @override
  String get healthStringsHealthTitle => 'Health';

  @override
  String get healthStringsHealthReadiness => 'Readiness · today';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Confidence $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'No score yet. It is calculated as data builds up.';

  @override
  String get healthStringsAreaTraining => 'Training';

  @override
  String get healthStringsAreaTrainingSub => 'Sessions and body composition';

  @override
  String get healthStringsAreaNutrition => 'Nutrition';

  @override
  String get healthStringsAreaNutritionSub => 'Meals and macros';

  @override
  String get healthStringsAreaHydration => 'Hydration';

  @override
  String get healthStringsAreaHydrationSub => 'Today\'s water and target';

  @override
  String get healthStringsAreaSleep => 'Sleep';

  @override
  String get healthStringsAreaSleepSub => 'Duration and regularity';

  @override
  String get healthStringsAreaMeds => 'Medications';

  @override
  String get healthStringsAreaMedsSub => 'Today\'s schedule';

  @override
  String get healthStringsAreaBiology => 'Biology and vitals';

  @override
  String get healthStringsAreaBiologySub =>
      'Heart rate, blood pressure, oxygen';

  @override
  String get healthStringsAreaBloodwork => 'Bloodwork';

  @override
  String get healthStringsAreaBloodworkSub => 'Markers and panels';

  @override
  String get healthStringsAreaBody => 'Body measurements';

  @override
  String get healthStringsAreaBodySub => 'Weight, fat, circumferences';

  @override
  String get healthStringsAreaStress => 'Stress and mind';

  @override
  String get healthStringsAreaStressSub => 'Stress level and breathing';

  @override
  String get healthStringsAreaChronic => 'Chronic care';

  @override
  String get healthStringsAreaChronicSub =>
      'Meds, measurements and labs in one place';

  @override
  String get healthStringsAreaTimeline => 'Timeline';

  @override
  String get healthStringsAreaTimelineSub => 'Flow of health events';

  @override
  String get healthStringsAreaHealthAnalytics => 'Health analytics';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Trends and detailed analysis';

  @override
  String healthStringsSessionsValue(int n) {
    return '$n sessions';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n active';
  }

  @override
  String get healthStringsLoading => 'Loading';

  @override
  String get healthStringsLoadError => 'Could not load data.';

  @override
  String get healthStringsSeeAll => 'All measurements';

  @override
  String get healthStringsBloodworkLink => 'Bloodwork';

  @override
  String get healthMetricMovement => 'Movimento';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIA E SINAIS VITAIS';

  @override
  String get healthVitalTrendsTitle => 'Tendências dos sinais vitais e painel.';

  @override
  String get healthVitalTrendsHeader => 'TENDÊNCIAS DOS SINAIS VITAIS';

  @override
  String get healthBloodPanelHeader => 'PAINEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Painel sanguíneo mais recente';

  @override
  String get healthNutrientPanelHeader => 'PAINEL DE NUTRIENTES';

  @override
  String get healthRecordsHeader => 'REGISTROS DE SAÚDE';

  @override
  String get healthAllergies => 'Alergias';

  @override
  String get healthNotRecorded => 'Não registrado';

  @override
  String get healthVitalHeartRate => 'Frequência cardíaca';

  @override
  String get healthVitalBloodOxygen => 'Oxigenação do sangue';

  @override
  String get healthVitalBodyTemp => 'Temperatura corporal';

  @override
  String get healthVitalBloodGlucose => 'Glicemia';

  @override
  String get healthBodyTopBarLabel => 'Saúde · Corpo';

  @override
  String get healthBodyTrackingTitle => 'Acompanhamento corporal.';

  @override
  String get healthWeightTrend90d => 'TENDÊNCIA DE PESO · 90 DIAS';

  @override
  String get healthLast5Measurements => 'ÚLTIMAS 5 MEDIÇÕES';

  @override
  String get healthNewMeasurementButton => '+ Nova medição';

  @override
  String get healthFromSmartScale => 'Obter da balança inteligente';

  @override
  String get healthNutritionTopBarLabel => 'Saúde · Nutrição';

  @override
  String get healthDailyNutritionHeader => 'NUTRIÇÃO DIÁRIA';

  @override
  String get healthTodaysBalanceTitle => 'Balanço de hoje.';

  @override
  String get healthMealTimelineHeader => 'LINHA DO TEMPO DAS REFEIÇÕES';

  @override
  String get healthLowProteinWarning =>
      'Baixa ingestão de proteína — você pode considerar um shake de proteína.';

  @override
  String get healthMacroCalories => 'Calorias';

  @override
  String get healthMacroProtein => 'Proteína';

  @override
  String get healthMacroCarbs => 'Carboidratos';

  @override
  String get healthMacroFat => 'Gordura';

  @override
  String get healthTrainingTopBarLabel => 'Saúde · Treinamento';

  @override
  String get healthFitnessBodyHeader => 'CONDICIONAMENTO E CORPO';

  @override
  String get healthTrainingFormTitle => 'Treinamento e condicionamento.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSO SEMANAL';

  @override
  String get healthSparklineSoon => 'Minigráfico (em breve)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMA DE TREINO';

  @override
  String get healthNoPlan => 'Sem plano';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes minutos ativos';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSIÇÃO CORPORAL';

  @override
  String get healthNoDataYet => 'Ainda não há dados.';

  @override
  String get healthStatWeight => 'Peso';

  @override
  String get healthStatFat => 'Gordura';

  @override
  String get healthStatMuscle => 'Músculo';

  @override
  String get healthWellnessTopBarLabel => 'Saúde · Pontuação de bem-estar';

  @override
  String get healthWellnessScoreTitle => 'Pontuação de bem-estar';

  @override
  String get healthDailyReadinessSubtitle => 'Prontidão diária';

  @override
  String get healthTotalWellness => 'Bem-estar total';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Baixa confiança ($percent%). Faltam alguns dados (sono, VFC ou atividade).';
  }

  @override
  String get healthDomainDistribution => 'DETALHAMENTO POR ÁREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Últimos 7 dias · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIANÇA $percent%';
  }

  @override
  String get healthScoreLoadError =>
      'Não é possível calcular a pontuação agora.';

  @override
  String get healthDimFitness => 'Condicionamento';

  @override
  String get healthDimStrength => 'Força';

  @override
  String get healthDimSleep => 'Sono';

  @override
  String get healthDimNutrition => 'Nutrição';

  @override
  String get healthDimStress => 'Estresse';

  @override
  String get healthDimCardio => 'Cardiometabólico';

  @override
  String get healthHowTitle => 'COMO ESTA PONTUAÇÃO É CALCULADA';

  @override
  String get healthHowShrinkage =>
      'Cada área recebe um nível de confiança conforme a quantidade de dados que você registrou. Áreas com baixa confiança são aproximadas do valor neutro 70 e têm menos peso — poucos dados não podem produzir uma pontuação forte artificialmente.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Peso $weight% · confiança $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: não incluída — ainda não há dados suficientes';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Ajuste de sobrecarga do organismo: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Ajuste de equilíbrio de recuperação: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active de $total áreas têm dados suficientes · confiança média $percent%';
  }

  @override
  String get healthFactors => 'Fatores';

  @override
  String get healthSuggestion => 'Sugestão';

  @override
  String get healthMedicalDisclaimer =>
      'Apenas para fins informativos; não é orientação médica.';

  @override
  String get healthMedTopBarLabel => 'Saúde · Medicação';

  @override
  String get healthMedSupplementHeader => 'MEDICAMENTOS E SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'Programação de hoje.';

  @override
  String get healthTodaysScheduleHeader => 'PROGRAMAÇÃO DE HOJE';

  @override
  String get healthNoMedsToday => 'Nenhum medicamento programado para hoje.';

  @override
  String get healthInteractionWarning => 'Aviso de interação';

  @override
  String get healthInteractionWarningBody =>
      'Magnésio e antibióticos podem interagir se tomados em um intervalo de 2 horas.';

  @override
  String get healthSupplementStackHeader => 'COMBINAÇÃO DE SUPLEMENTOS';

  @override
  String get healthVitalsTopBarLabel => 'Saúde · Sinais vitais';

  @override
  String get healthVitalSignalsTitle => 'Sinais vitais.';

  @override
  String get healthBloodworkTopBarLabel =>
      'Saúde · Biologia · Exames de sangue';

  @override
  String get healthAllMarkersTitle => 'Todos os marcadores.';

  @override
  String get healthAddPanelButton => '+ Adicionar painel';

  @override
  String get healthDownloadPdf => 'Baixar como PDF';

  @override
  String get healthShareWithDoctor => 'Compartilhar com o médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arraste e solte PDFs de exames ou tire uma foto — a IA extrai os marcadores automaticamente. Os intervalos de referência são normalizados por laboratório.';

  @override
  String get healthMarkerLabel => 'Marcador';

  @override
  String get healthNoteOptionalHint => 'Nota (opcional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker salvo';
  }

  @override
  String get healthMarkerSearchHint => 'Buscar marcador…';

  @override
  String get healthMarkerNotFound => 'Marcador não encontrado';

  @override
  String get healthEnterNewValue => 'Inserir novo valor';

  @override
  String get healthReferenceRange => 'Intervalo de referência';

  @override
  String get bloodTrendTitle => 'Tendência';

  @override
  String get bloodTrendSingle =>
      'Você precisa de pelo menos dois exames para ver uma tendência — sua curva aparecerá aqui após o próximo exame.';

  @override
  String get bloodTrendLatest => 'Mais recente';

  @override
  String get bloodTrendPrevious => 'Anterior';

  @override
  String get bloodTrendRising => 'Subindo';

  @override
  String get bloodTrendFalling => 'Caindo';

  @override
  String get bloodTrendStable => 'Estável';

  @override
  String get bloodConsultPersistent =>
      'Este valor ficou fora do intervalo de referência nos seus dois últimos exames. Você pode considerar conversar com um profissional de saúde.';

  @override
  String get bloodConsultSevere =>
      'Este valor está bem fora do intervalo de referência. Você pode considerar conversar com um profissional de saúde.';

  @override
  String get bloodConsultDisclaimer =>
      'O LifeOS não faz diagnósticos; este é apenas um resumo dos seus próprios dados. Converse com seu médico sobre decisões.';

  @override
  String get healthTrainingManagementTitle => 'Gerenciamento de treino';

  @override
  String get healthAddProgram => 'Adicionar programa';

  @override
  String get healthMedsManagementTitle => 'Medicamentos e suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratório de nutrição';

  @override
  String get healthRoutinesManagementTitle => 'Rotinas diárias e semanais';

  @override
  String get healthPss10ScreenTitle => 'Questionário PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Linha do tempo da saúde';

  @override
  String get healthConnectScreenTitle => 'Integrações de saúde';

  @override
  String get healthAnalyticsScreenTitle => 'Análises de saúde';

  @override
  String homeTopBarAreas(Object date) {
    return '5 áreas · $date';
  }

  @override
  String get homeDomainHealth => 'Saúde';

  @override
  String get homeDomainFinance => 'Finanças';

  @override
  String get homeDomainEducation => 'Educação';

  @override
  String get homeDomainLife => 'Vida';

  @override
  String get homeDomainVehicle => 'Veículo';

  @override
  String homeVehicleWithName(Object name) {
    return 'Veículo · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'nenhum veículo adicionado';

  @override
  String homeVehicleService(Object date) {
    return 'revisão $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h de sono';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Sequência de $days dias';
  }

  @override
  String get healthStringsTrainingSessions => 'Recent sessions';

  @override
  String get healthStringsTrainingEmpty => 'No training yet.';

  @override
  String get healthStringsBodyComposition => 'Body composition';

  @override
  String get healthStringsBodyEmpty => 'No body data yet.';

  @override
  String get healthStringsNutritionToday => 'Today\'s balance';

  @override
  String get healthStringsNutritionEmpty => 'No meals today.';

  @override
  String get healthStringsMeals => 'Meals';

  @override
  String get healthStringsCalories => 'Calories';

  @override
  String get healthStringsProtein => 'Protein';

  @override
  String get healthStringsCarbs => 'Carbs';

  @override
  String get healthStringsFat => 'Fat';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Target $target kcal';
  }

  @override
  String get healthStringsVitals => 'Vitals';

  @override
  String get healthStringsVitalsEmpty => 'No vitals yet.';

  @override
  String get healthStringsMedsToday => 'Today\'s schedule';

  @override
  String get healthStringsMedsEmpty => 'No medications today.';

  @override
  String get healthStringsTaken => 'Taken';

  @override
  String get healthStringsPending => 'Pending';

  @override
  String get healthStringsSupplementStack => 'Supplement stack';

  @override
  String get healthStringsChronicTitle => 'Chronic care';

  @override
  String get healthStringsChronicIntro =>
      'Your regular medication, measurement and lab tracking in one screen.';

  @override
  String get healthStringsBodyTitle => 'Body measurements';

  @override
  String get healthStringsBodyRecords => 'Records';

  @override
  String get healthStringsBodyNone => 'No measurements yet.';

  @override
  String get healthStringsScoreTitle => 'Health score';

  @override
  String get healthStringsComponents => 'Components';

  @override
  String get healthStringsHowTitle => 'How the score is calculated';

  @override
  String get healthStringsLowConfidence =>
      'Confidence is low; the score rests on partial data.';

  @override
  String get healthStringsPssBody =>
      'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write \"let\'s do PSS-10\" in chat. This is not a diagnosis or medical interpretation.';

  @override
  String get healthStringsPssSafety =>
      'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min hoje';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total tarefas';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alinhamento $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos',
      one: '1 hábito',
      zero: '0 hábitos',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Áreas · Vida';

  @override
  String get lifeTopBarHabits => 'Vida · Hábitos';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vida · Plano trimestral';

  @override
  String get lifeTopBarGoals => 'Vida · Metas';

  @override
  String get lifeTopBarCharacter => 'Vida · Caráter';

  @override
  String get lifeTopBarMeditation => 'Vida · Meditação';

  @override
  String get lifeTopBarBreathing => 'Vida · Respiração';

  @override
  String get lifeTopBarVision => 'Vida · Visão';

  @override
  String get lifeTopBarLifestyle => 'Vida · Estilo de vida';

  @override
  String get lifeTopBarFreedom => 'Vida · Simulador de liberdade';

  @override
  String get lifeTopBarGratitude => 'Vida · Gratidão';

  @override
  String get lifeCenterScreenTitle => 'Central da vida';

  @override
  String get lifePillToday => 'Hoje';

  @override
  String get lifePillGoals => 'Metas';

  @override
  String get lifePillAlignment => 'Alinhamento';

  @override
  String get lifePillCharacter => 'Caráter';

  @override
  String get lifePillVision => 'Visão';

  @override
  String get lifeRoleTagPsychologist => 'PSICÓLOGO';

  @override
  String get lifeAddLife => 'Adicionar à vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINHAMENTO NESTE MÊS';

  @override
  String get lifeTodayAlignmentQuestion =>
      'QUÃO ALINHADO VOCÊ ESTEVE COM SEUS VALORES HOJE?';

  @override
  String get lifeTodayHabits => 'HÁBITOS DE HOJE';

  @override
  String get lifeTodayJournal => 'DIÁRIO DE HOJE';

  @override
  String get lifeHabitsLoading => 'Carregando hábitos…';

  @override
  String get lifeNoHabitsYet => 'Ainda não há hábitos.';

  @override
  String get lifeAddHabit => 'Adicionar hábito';

  @override
  String get lifeGoalsLoading => 'Carregando metas…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Nenhum plano trimestral ativo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Criar plano trimestral';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount metas · média $average · semana $week/12',
      one: '1 meta · média $average · semana $week/12',
      zero: '0 metas · média $average · semana $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Neste trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDÊNCIA MENSAL DE ALINHAMENTO';

  @override
  String get lifeTrendThisWeek => 'Nesta semana';

  @override
  String get lifeTrendAverage => 'Média';

  @override
  String get lifeTrendLastWeek => 'Semana passada';

  @override
  String get lifeTrendTwoWeeksAgo => 'Há 2 semanas';

  @override
  String get lifeTrendThreeWeeksAgo => 'Há 3 semanas';

  @override
  String get lifeTrendMonthly => 'Mensal';

  @override
  String get lifeTrendRising => 'subindo';

  @override
  String get lifeTrendFalling => 'caindo';

  @override
  String get lifeTrendNotEnoughData => 'Ainda não há dados suficientes';

  @override
  String get lifeCharacterEmptyMessage =>
      'Seus traços de caráter aparecerão aqui quando houver dados suficientes de diário e hábitos.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir fazenda do caráter';

  @override
  String get lifeVisionEmptyMessage =>
      'Você ainda não escreveu sua visão de 10 anos. Descreva aqui o futuro que deseja para cada área da vida.';

  @override
  String get lifeOpenVisionNotebook => 'Abrir caderno de visão';

  @override
  String get lifeJournalHint => 'O que está na sua cabeça hoje?';

  @override
  String get lifeSaveArrow => 'Salvar →';

  @override
  String get lifeJournalDefaultTitle => 'Diário';

  @override
  String get lifeJournalSaved => 'Diário salvo';

  @override
  String get lifeHubTitle => 'Vida · Adicionar';

  @override
  String get lifeHubSubtitle =>
      'Metas, modelos e ferramentas — tudo em um menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'METAS E GERENCIAMENTO';

  @override
  String get lifeHubNewGoal => 'Nova meta';

  @override
  String get lifeHubNewGoalSub => 'Criar uma meta SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plano trimestral';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semanas · visão → tarefa';

  @override
  String get lifeHubHabits => 'Hábitos';

  @override
  String get lifeHubHabitsSub => 'Acompanhamento + progresso';

  @override
  String get lifeHubLifeCenter => 'Central da vida';

  @override
  String get lifeHubLifeCenterSub =>
      'Registre o que importou hoje — isso alimenta sua pontuação de alinhamento';

  @override
  String get todayQuickChipLifeCenter => '+ central da vida';

  @override
  String get lifeHubLifestyle => 'Estilo de vida';

  @override
  String get lifeHubLifestyleSub =>
      'Filmes, séries, livros e jogos identificados no seu diário';

  @override
  String get lifeHubTemplates => 'Explorador de modelos';

  @override
  String get lifeHubTemplatesSub => 'Programas prontos para todas as áreas';

  @override
  String get lifeHubSectionTemplates => 'MODELOS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Métodos de hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditação';

  @override
  String get lifeHubBreathingExercises => 'Exercícios de respiração';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratidão e diário';

  @override
  String get lifeHubGoalFrameworks => 'Métodos de metas';

  @override
  String get lifeHubSectionTools => 'FERRAMENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Projetos';

  @override
  String get lifeHubProjectsSub => 'Projetos do trimestre ativo';

  @override
  String get lifeHubCharacterFarm => 'Fazenda do caráter';

  @override
  String get lifeHubCharacterFarmSub => '6 traços · hábitos de longo prazo';

  @override
  String get lifeHubVisionNotebook => 'Caderno de visão';

  @override
  String get lifeHubVisionNotebookSub => 'Sonhos de 1/3/5/10 anos';

  @override
  String get lifeHubFreedomSimulator => 'Simulador de liberdade';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Renda passiva versus cobertura de despesas';

  @override
  String get lifeHubLifeJournal => 'Diário de vida';

  @override
  String get lifeHubLifeJournalSub => 'Sentimento do momento + reflexão diária';

  @override
  String get lifeHubBreathingSub => 'Tela de prática';

  @override
  String get lifeHubGratitudeJournal => 'Diário de gratidão';

  @override
  String get lifeHubGratitudeJournalSub => '3 itens · ritual noturno';

  @override
  String get lifeHubMeditationProgramsSub => '6 programas · 7–30 dias';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Nenhum hábito adicionado ainda';

  @override
  String get lifeHabitsEmptyHint => 'Toque no botão + abaixo para começar';

  @override
  String get lifeHabitsAllDone => 'Ótimo! Todos os hábitos concluídos!';

  @override
  String get lifeHabitsKeepGoing => 'Continue, está quase lá!';

  @override
  String get lifeHabitChained => 'Encadeado';

  @override
  String get lifeNewHabit => 'Novo hábito';

  @override
  String get lifeHabitNameHint => 'Nome do hábito...';

  @override
  String get lifeChooseIcon => 'Escolher ícone';

  @override
  String get lifeFrequency => 'Frequência';

  @override
  String get lifeFreqDaily => 'Todos os dias';

  @override
  String get lifeFreqWeekdays => 'Dias úteis';

  @override
  String get lifeFreqWeekends => 'Fins de semana';

  @override
  String get lifeFreqCustom => 'Personalizado';

  @override
  String get lifeFreqFlexible => 'Flexível';

  @override
  String get lifeWeeklyTargetLabel => 'Dias por semana';

  @override
  String get lifeWeeklyTargetHint =>
      'Pular um dia não desfaz nada — só a semana conta.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target nesta semana';
  }

  @override
  String get lifeAddHabitButton => 'Adicionar hábito';

  @override
  String get lifeQpEmptyTitle => 'Nenhum plano trimestral ativo';

  @override
  String get lifeQpEmptyBody =>
      'Crie um plano de 12 semanas e\ndirecione sua energia ao que importa.';

  @override
  String get lifeQpCreateButton => 'Criar plano trimestral';

  @override
  String get lifeQpNotStarted => 'O plano ainda não começou';

  @override
  String get lifeQpCompleted => 'Plano concluído';

  @override
  String get lifeQpVision => 'Visão';

  @override
  String get lifeQpVisionPlaceholder =>
      'Toque para escrever sua visão trimestral...';

  @override
  String get lifeQpAddFirstGoal =>
      'Toque no botão + para adicionar sua primeira meta (até 4)';

  @override
  String get lifeQpTimelineTitle => 'Linha do tempo de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaração de visão';

  @override
  String get lifeQpVisionHint => 'Qual será o foco deste trimestre?';

  @override
  String get lifeSave => 'Salvar';

  @override
  String get lifeNewGoalTitle => 'Nova meta';

  @override
  String get lifeEditGoalTitle => 'Editar meta';

  @override
  String get lifeGoalName => 'Nome da meta';

  @override
  String get lifeDescriptionOptional => 'Descrição (opcional)';

  @override
  String get lifeModule => 'Módulo';

  @override
  String get lifeTargetValue => 'Valor da meta';

  @override
  String get lifeUnit => 'Unidade';

  @override
  String get lifeCurrentValue => 'Valor atual';

  @override
  String get lifePriorityRange => 'Prioridade (1-4)';

  @override
  String get lifeAdd => 'Adicionar';

  @override
  String get lifeUpdate => 'Atualizar';

  @override
  String get lifeModuleHealth => 'Saúde';

  @override
  String get lifeModuleEducation => 'Educação';

  @override
  String get lifeModuleFinance => 'Finanças';

  @override
  String get lifeModuleLife => 'Vida';

  @override
  String get lifeDeleteGoalTitle => 'Excluir meta';

  @override
  String get lifeCancel => 'Cancelar';

  @override
  String get lifeDelete => 'Excluir';

  @override
  String get lifeDeletePlanTitle => 'Excluir plano';

  @override
  String get lifeDeletePlanConfirm =>
      'Tem certeza de que deseja excluir este plano trimestral?';

  @override
  String get lifeCenterDailyAlignment => 'ALINHAMENTO DIÁRIO';

  @override
  String get lifeCenterScoreEducation => 'Educação';

  @override
  String get lifeCenterScoreHealth => 'Saúde';

  @override
  String get lifeCenterScoreFinance => 'Finanças';

  @override
  String get lifeCenterScoreLifeCenter => 'Central da vida';

  @override
  String get lifeCenterScoreSleep => 'Sono';

  @override
  String get lifeCenterLongTermQuestion =>
      'O QUE VOCÊ FEZ HOJE PELAS SUAS METAS DE LONGO PRAZO?';

  @override
  String get lifeCenterEntryHint =>
      'Ex.: estudei 2 horas para a prova, enviei 3 candidaturas a vagas...';

  @override
  String get lifeCenterCategory => 'CATEGORIA';

  @override
  String get lifeCenterAddEntry => 'Adicionar registro';

  @override
  String get lifeCenterNoEntries =>
      'Ainda não há registros. Reflita sobre seu progresso.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Escreva algo sobre seu progresso';

  @override
  String get lifeGoalCreateTitle => 'Criar meta';

  @override
  String get lifeGoalCreateSubtitle => 'Defina uma meta SMART';

  @override
  String get lifeGoalInfoSection => 'Detalhes da meta';

  @override
  String get lifeGoalFieldTitle => 'Título';

  @override
  String get lifeGoalTitleHint => 'O nome da sua meta';

  @override
  String get lifeGoalFieldDescription => 'Descrição';

  @override
  String get lifeGoalDescriptionHint => 'Descreva sua meta em detalhes';

  @override
  String get lifeGoalCategory => 'Categoria';

  @override
  String get lifeGoalCatHealth => 'Saúde';

  @override
  String get lifeGoalCatFinance => 'Finanças';

  @override
  String get lifeGoalCatEducation => 'Educação';

  @override
  String get lifeGoalCatCareer => 'Carreira';

  @override
  String get lifeGoalCatRelationships => 'Relacionamentos';

  @override
  String get lifeGoalCatPersonalGrowth => 'Crescimento pessoal';

  @override
  String get lifeGoalTermType => 'Tipo de prazo';

  @override
  String get lifeGoalTermShort => 'Curto prazo';

  @override
  String get lifeGoalTermShortRange => '1-3 meses';

  @override
  String get lifeGoalTermMedium => 'Médio prazo';

  @override
  String get lifeGoalTermMediumRange => '3-12 meses';

  @override
  String get lifeGoalTermLong => 'Longo prazo';

  @override
  String get lifeGoalTermLongRange => '1-5 anos';

  @override
  String get lifeGoalMeasurable => 'Meta mensurável';

  @override
  String get lifeGoalTargetValue => 'Valor da meta';

  @override
  String get lifeGoalUnit => 'Unidade';

  @override
  String get lifeGoalUnitHint => 'km, \$, livros...';

  @override
  String get lifeGoalDeadline => 'Prazo';

  @override
  String get lifeGoalPickDate => 'Escolha uma data...';

  @override
  String get lifeGoalMilestones => 'Marcos';

  @override
  String get lifeGoalAddMilestone => 'Adicionar marco';

  @override
  String get lifeGoalPriority => 'Prioridade';

  @override
  String get lifeGoalPriorityLow => 'Baixo';

  @override
  String get lifeGoalPriorityMedium => 'Médio';

  @override
  String get lifeGoalPriorityHigh => 'Alto';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Criar meta';

  @override
  String get lifeGoalActiveGoals => 'Metas ativas';

  @override
  String get lifeMilestoneDialogTitle => 'Marco';

  @override
  String get lifeMilestoneNameHint => 'Nome da submeta';

  @override
  String get lifeMilestoneDateOptional => 'Escolha uma data (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Insira um título para a meta';

  @override
  String get lifeGoalCreated => 'Meta criada';

  @override
  String get lifeLifestyleHubTitle => 'Central de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Assistindo';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteca';

  @override
  String get lifeLifestyleTabPlay => 'Jogos';

  @override
  String get lifeLifestyleAddComingSoon => 'Em breve: adicionar atividade';

  @override
  String get lifeLifestyleEmptyWatch => 'Ainda não há filmes ou séries';

  @override
  String get lifeLifestyleEmptyRead => 'Ainda não há livros';

  @override
  String get lifeLifestyleEmptyPlay => 'Ainda não há jogos ou hobbies';

  @override
  String get lifeMeditationTitle => 'Programas de meditação';

  @override
  String get lifeMeditationSubtitle =>
      'Práticas guiadas do iniciante ao avançado';

  @override
  String get lifeMeditationSessions => 'SESSÕES';

  @override
  String get lifeMeditationStart => 'INICIAR PROGRAMA';

  @override
  String get lifeBreathingTitle => 'Cronômetro de respiração.';

  @override
  String get lifeBreathingPhaseInhale => 'inspire';

  @override
  String get lifeBreathingPhaseHold => 'segure';

  @override
  String get lifeBreathingPhaseExhale => 'expire';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'quadrada';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilíbrio';

  @override
  String get lifeBreathingPatternLong => 'longa';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Retomar';

  @override
  String get lifeCharacterTitle => 'Fazenda do caráter.';

  @override
  String get lifeCharacterAvgLast30d => 'MÉDIA · ÚLTIMOS 30D';

  @override
  String get lifeCharacterFooter =>
      'As pontuações dos traços são calculadas automaticamente pela correlação entre dados de diário, hábitos, finanças e humor. Não podem ser editadas manualmente — mudam com a vida.';

  @override
  String get lifeFreedomTitle => 'Quanto falta para a liberdade?';

  @override
  String get lifeFreedomNetWorth => 'Patrimônio líquido';

  @override
  String get lifeFreedomPassiveIncome => 'Renda passiva';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mês · dividendos + juros';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Quanto você quer gastar por mês';

  @override
  String get lifeFreedomAssumptions => 'PREMISSAS';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Aporte mensal DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Retorno anual esperado';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflação';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retirada segura';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital desejado';

  @override
  String get lifeFreedomDisclaimer =>
      'Esta é uma estimativa, não orientação de investimentos. Você pode ajustar o modelo nas premissas.';

  @override
  String get lifeGratitudeTitle => 'Gratidão de hoje.';

  @override
  String get lifeGratitudePrompt => '\"3 coisas de hoje...\"';

  @override
  String get lifeGratitudeHint1 => 'Primeira coisa...';

  @override
  String get lifeGratitudeHint2 => 'Segunda coisa...';

  @override
  String get lifeGratitudeHint3 => 'Terceira coisa...';

  @override
  String get lifeGratitudeSkip => 'Pular';

  @override
  String get lifeGratitudeSaved => 'Gratidão de hoje salva.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'PADRÃO DOS ÚLTIMOS 7 DIAS';

  @override
  String get lifeVisionYear1 => 'Daqui a 1 ano.';

  @override
  String get lifeVisionYear3 => 'Daqui a 3 anos.';

  @override
  String get lifeVisionYear5 => 'Daqui a 5 anos.';

  @override
  String get lifeVisionYear10 => 'Daqui a 10 anos.';

  @override
  String get lifeVisionEdit => 'Editar';

  @override
  String get lifeVisionChipFamily => '+ família';

  @override
  String get lifeVisionChipPlace => '+ lugar';

  @override
  String get lifeVisionChipWork => '+ trabalho';

  @override
  String get lifeVisionChipHabit => '+ hábito';

  @override
  String get lifeVisionChipRelationship => '+ relacionamento';

  @override
  String get lifeVisionFooter =>
      'Sua visão alimenta suas metas e o painel de alinhamento. Ver alinhamento das metas →';

  @override
  String get lifeProjectDetailHeader => 'DETALHES DO PROJETO';

  @override
  String get lifeProjectStatus => 'STATUS';

  @override
  String get lifeProjectCompleted => 'Concluído';

  @override
  String get lifeProjectInProgress => 'Em andamento';

  @override
  String get lifeProjectMilestones => 'MARCOS';

  @override
  String get lifeProjectRequiredResources => 'RECURSOS NECESSÁRIOS';

  @override
  String get miscVehicleTopBarLabel => 'Áreas · Veículo';

  @override
  String get miscVehicleHubChip => '+ Combustível / Revisão / Modelo';

  @override
  String get miscVehiclePillToday => 'Hoje';

  @override
  String get miscVehiclePillService => 'Revisão';

  @override
  String get miscVehiclePillInsurance => 'Seguro';

  @override
  String get miscVehiclePillFuel => 'Combustível';

  @override
  String get miscVehiclePillCost => 'Custo';

  @override
  String get miscVehiclePillVehicles => 'Veículos';

  @override
  String get miscVehicleHubSheetTitle => 'Veículo · Adicionar';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Adicione abastecimento, revisão, despesa ou um modelo de manutenção.';

  @override
  String get miscVehicleSectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get miscVehicleQuickFuelTitle => 'Abastecimento';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, preço, posto';

  @override
  String get miscVehicleQuickServiceTitle => 'Registro de revisão';

  @override
  String get miscVehicleQuickServiceSub => 'Óleo, filtro, peças';

  @override
  String get miscVehicleQuickExpenseTitle => 'Despesa';

  @override
  String get miscVehicleQuickExpenseSub => 'Estacionamento, pedágio, seguro';

  @override
  String get miscVehicleSectionTemplates => 'MODELOS DE MANUTENÇÃO';

  @override
  String get miscVehicleTplScheduleTitle => 'Agenda de revisões';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · padrão';

  @override
  String get miscVehicleTplByFuelTitle => 'Por tipo de combustível';

  @override
  String get miscVehicleTplByFuelSub =>
      'Específico para gasolina, diesel, híbrido/elétrico';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparação sazonal';

  @override
  String get miscVehicleTplSeasonalSub => 'Inverno (outubro) · Verão (março)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'média dos últimos 30 dias';

  @override
  String get miscVehicleKpiThisMonth => 'NESTE MÊS';

  @override
  String get miscVehicleKpiMonthly => 'MENSAL';

  @override
  String get miscVehicleKpiMonthlySub => 'combustível + revisão';

  @override
  String get miscProgramsTopBarLabel => 'Programas';

  @override
  String get miscProgramsHeroSubtitle =>
      'Uma estrutura de vários dias, com evolução gradual. Uma mudança muito mais profunda que um único hábito.';

  @override
  String get miscSectionActive => 'ATIVO';

  @override
  String get miscProgramUnknown => 'Desconhecido';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTECA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Dia $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days dias';
  }

  @override
  String get miscProgramCtaActive => 'Ativo';

  @override
  String get miscProgramStart => 'Iniciar programa';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Você iniciou o programa \"$name\"';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programa';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Dia $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" retomado';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Dia $day concluído · $count novas rotinas adicionadas';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Dia $day concluído';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" reiniciado';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Você iniciou o programa \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DIAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" pausado — retome quando quiser';
  }

  @override
  String get miscProgramAbandonTitle => 'Sair do programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" será interrompido. Seu progresso fica salvo e você pode reiniciar a qualquer momento.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Sair';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" interrompido';
  }

  @override
  String get miscProgramAbandonFooter => 'Sair do programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Dia $day';
  }

  @override
  String get miscProgramPausedBadge => 'PAUSADO';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" está pausado. Retome quando quiser — você continuará do dia em que parou, sem perder dias.';
  }

  @override
  String get miscProgramResumeButton => 'Retomar';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'HOJE — DIA $day';
  }

  @override
  String get miscProgramTodayDone => 'Concluído hoje ✓';

  @override
  String get miscProgramCompleteToday => 'Concluir hoje';

  @override
  String get miscProgramFinishedBadge => 'CONCLUÍDAS';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days dias concluídos 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crie sua própria rotina no Smart Builder';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · SUA CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparando sua carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Z-Report';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count relatórios';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report diário';

  @override
  String get miscZRaporuSubtitle => 'Resuma seu dia em 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      'Aumente a constância do seu Z-Report diário! Você enviou 4 relatórios nos últimos 7 dias.';

  @override
  String get miscZRaporuRecording => 'Gravando...';

  @override
  String get miscZRaporuTapToSpeak => 'Toque para falar';

  @override
  String get miscZRaporuTextHint => 'Ou digite aqui...';

  @override
  String get miscZRaporuExtractFields => 'Campos para extrair';

  @override
  String get miscZRaporuModuleHealth => 'Saúde';

  @override
  String get miscZRaporuModuleFinance => 'Finanças';

  @override
  String get miscZRaporuModuleEducation => 'Educação';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar meu relatório';

  @override
  String get miscZRaporuExtractedData => 'Dados extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Relatórios anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count dados extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Digite um texto ou grave';

  @override
  String get miscZRaporuProcessing => 'Processando relatório...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMAÇÕES';

  @override
  String get miscPaywallDisclaimerBody =>
      'A assinatura é renovada automaticamente ao final de cada período; você pode cancelar a qualquer momento. O pagamento é cobrado pela App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Direito de arrependimento';

  @override
  String get miscPaywallTermsOfUse => 'Termos de uso';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidade';

  @override
  String get miscPaywallFree => 'Grátis';

  @override
  String get miscPaywallProductUnavailable =>
      'Não foi possível obter o produto selecionado na loja agora. Tente novamente em alguns segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'Sua compra está aguardando aprovação. Você será notificado quando ela for confirmada.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Falha na restauração: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain é um recurso Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Inicie sua assinatura para desbloquear todas as áreas e acessar análises avançadas.';

  @override
  String get miscPaywallUpgrade => 'Fazer upgrade';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexão';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'ESSÊNCIA DESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXÃO · IA';

  @override
  String get miscWeeklySectionRetreat => 'REFLEXÃO SEMANAL';

  @override
  String get miscErrorStateTitle => 'Algo deu errado';

  @override
  String get onboardingConsentDialogTitle => 'Confirmações finais';

  @override
  String get onboardingConsentIntro =>
      'Antes de começar a usar o LifeOS, precisamos das seguintes confirmações:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Li e aceito a política de privacidade';

  @override
  String get onboardingConsentPrivacyLink => 'Ler a política de privacidade';

  @override
  String get onboardingConsentTermsTitle => 'Aceito os termos de uso';

  @override
  String get onboardingConsentTermsLink => 'Ler os termos';

  @override
  String get onboardingConsentAiTitle =>
      'Ativar recursos de IA (suas consultas são processadas por um serviço de IA)';

  @override
  String get onboardingConsentAiHint =>
      'Seus dados anteriores NÃO são usados para treinar a IA. Você pode desativar isso depois em Eu → Privacidade.';

  @override
  String get onboardingConsentSyncTitle => 'Sincronização na nuvem (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Deixe desativada se preferir.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar e começar';

  @override
  String get onboardingRecoTopBar => 'Recomendado para você';

  @override
  String get onboardingRecoTitle => 'Por onde vamos começar?';

  @override
  String get onboardingRecoSubtitle =>
      'Escolha uma área — vou sugerir um conjunto inicial com respaldo científico.';

  @override
  String get onboardingRecoFocusSleep => 'Dormir melhor';

  @override
  String get onboardingRecoFocusFitness => 'Movimento';

  @override
  String get onboardingRecoFocusMind => 'Mente / estresse';

  @override
  String get onboardingRecoFocusLearning => 'Aprendizado / foco';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrição';

  @override
  String get onboardingRecoFocusNewHabit => 'Novo hábito';

  @override
  String get onboardingRecoSeededNote =>
      'Selecionado com base nas suas respostas iniciais — altere se quiser.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPO DIÁRIO';

  @override
  String get onboardingRecoTimeLow => 'Leve · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Médio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Bastante · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quero um programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Adiciona uma jornada de vários dias, passo a passo.';

  @override
  String get onboardingRecoForYouLabel => 'PARA VOCÊ';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Jornada guiada';

  @override
  String get onboardingRecoRoutinesLabel => 'ROTINAS';

  @override
  String get onboardingRecoAddAllButton => 'Adicionar tudo';

  @override
  String get onboardingRecoSkip => 'Pular por enquanto';

  @override
  String get onboardingPersonaHeaderLabel => 'SELEÇÃO DE IDENTIDADE';

  @override
  String get onboardingPersonaTitle => 'Quem é você?';

  @override
  String get onboardingPersonaSubtitle =>
      'Sua escolha molda o LifeOS ao seu redor — painéis, metas padrão e sugestões de IA são definidos de acordo com ela.';

  @override
  String get onboardingPersonaConfirmEmpty => 'SELECIONE UMA IDENTIDADE';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRMAR MINHA IDENTIDADE →';

  @override
  String get onboardingPersonaAthleteTitle => 'Atleta';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Desempenho, recuperação, treinamento';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profissional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produtividade, finanças, equilíbrio';

  @override
  String get onboardingPersonaStudentTitle => 'Estudante';

  @override
  String get onboardingPersonaStudentTagline =>
      'Estudo, cartões de revisão, foco';

  @override
  String get onboardingPersonaParentTitle => 'Mãe ou pai';

  @override
  String get onboardingPersonaParentTagline => 'Família, rotina, planejamento';

  @override
  String get onboardingPersonaRetireeTitle => 'Aposentado';

  @override
  String get onboardingPersonaRetireeTagline =>
      'Saúde, convívio social, hobbies';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Empreendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKRs, métricas, crescimento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizado';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos os painéis ativados, configure do seu jeito';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de saúde';

  @override
  String get onboardingHealthStep1Title => 'Informações básicas';

  @override
  String get onboardingHealthStep1Desc =>
      'Precisamos destes dados para calcular sua TMB e seu gasto energético diário total com precisão.';

  @override
  String get onboardingHealthFillAllError => 'Preencha todos os campos';

  @override
  String get onboardingHealthGenderMale => 'Masculino';

  @override
  String get onboardingHealthGenderFemale => 'Feminino';

  @override
  String get onboardingHealthFieldAge => 'Idade';

  @override
  String get onboardingHealthFieldHeight => 'Altura';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Histórico médico';

  @override
  String get onboardingHealthStep2Desc =>
      'Alguma condição ativa, alergia ou medicamento?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Adicionar item médico (opcional)';

  @override
  String get onboardingHealthStep3Title => 'Objetivo principal';

  @override
  String get onboardingHealthStep3Desc => 'O que você quer alcançar?';

  @override
  String get onboardingHealthGoalCut => 'Perda de gordura';

  @override
  String get onboardingHealthGoalBulk => 'Ganho de massa';

  @override
  String get onboardingHealthGoalMaintain => 'Manutenção';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposição';

  @override
  String get onboardingHealthStep4Title => 'Nível de atividade';

  @override
  String get onboardingHealthStep4Desc =>
      'Qual é seu nível médio de atividade?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentário (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Leve (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderado (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Ativo (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Preferência alimentar';

  @override
  String get onboardingHealthStep5Desc =>
      'Como você prefere distribuir seus macronutrientes?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrado';

  @override
  String get onboardingHealthDietHighProtein => 'Rico em proteína';

  @override
  String get onboardingHealthDietLowCarb => 'Baixo em carboidratos';

  @override
  String get onboardingHealthStep6Title => 'Estrutura do treino';

  @override
  String get onboardingHealthStep6Desc =>
      'Defina sua divisão semanal de treino.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Rascunho da divisão... Toque em Avançar por enquanto.';

  @override
  String get onboardingHealthStep7Title => 'Montador de exercícios';

  @override
  String get onboardingHealthStep7Desc =>
      'Escolha seus exercícios para cada dia.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Monte sua rotina... Toque em Avançar para seguir para o cardio';

  @override
  String get onboardingHealthStep8Title => 'Meta de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Meta semanal em minutos.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutos / semana';

  @override
  String get onboardingHealthStep9Title => 'Meta de água';

  @override
  String get onboardingHealthStep9Desc =>
      'Recomendamos 35 ml por kg de peso corporal.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / dia';

  @override
  String get onboardingHealthStep10Title => 'Meta de sono';

  @override
  String get onboardingHealthStep10Desc => 'Busque dormir 7–9 horas por noite.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar e configurar o sistema';

  @override
  String get onboardingHealthStep11Desc =>
      'Aqui estão seus valores de referência calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Meta';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Meta de calorias';

  @override
  String get onboardingHealthSummaryProtein => 'Proteína';

  @override
  String get onboardingHealthSummaryFat => 'Gordura';

  @override
  String get onboardingHealthSummaryCarbs => 'Carboidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Configurando...';

  @override
  String get onboardingHealthSubmitButton => 'Concluir configuração';

  @override
  String get onboardingWizardBack => 'Voltar';

  @override
  String get onboardingFinanceAppBarTitle => 'Configuração financeira';

  @override
  String get onboardingFinanceSkip => 'Pular';

  @override
  String get onboardingFinanceStep1Title => 'Tipo de renda';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Como você obtém sua principal renda?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salário';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Autônomo';

  @override
  String get onboardingFinanceIncomeMixed => 'Mista';

  @override
  String get onboardingFinancePayFreqLabel => 'FREQUÊNCIA DE RECEBIMENTO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'A cada duas semanas';

  @override
  String get onboardingFinancePayMonthly => 'Mensal';

  @override
  String get onboardingFinanceStep2Title => 'Valores mensais';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Insira seus valores mensais aproximados.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Renda mensal';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Despesas fixas mensais';

  @override
  String get onboardingFinanceDailyNetBudget => 'Orçamento líquido diário';

  @override
  String get onboardingFinanceStep3Title => 'Obrigações';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Você tem dívidas ativas ou obrigações contínuas?';

  @override
  String get onboardingFinanceDebtNo => 'Sem dívidas';

  @override
  String get onboardingFinanceDebtYes => 'Com dívidas';

  @override
  String get onboardingFinanceObligationLabel => 'NÍVEL DE OBRIGAÇÕES';

  @override
  String get onboardingFinanceLevelLow => 'Baixo';

  @override
  String get onboardingFinanceLevelMedium => 'Médio';

  @override
  String get onboardingFinanceLevelHigh => 'Alto';

  @override
  String get onboardingFinanceStep4Title => 'Perfil de risco';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Como você se sente em relação ao risco de investimentos?';

  @override
  String get onboardingFinanceRiskConservative => 'Conservador';

  @override
  String get onboardingFinanceRiskBalanced => 'Equilibrado';

  @override
  String get onboardingFinanceRiskAggressive => 'Agressivo';

  @override
  String get onboardingFinanceHorizonLabel => 'HORIZONTE DE INVESTIMENTO';

  @override
  String get onboardingFinanceHorizonShort => 'Curto (< 2 anos)';

  @override
  String get onboardingFinanceHorizonMedium => 'Médio (2–5 anos)';

  @override
  String get onboardingFinanceHorizonLong => 'Longo (5+ anos)';

  @override
  String get onboardingFinanceStep5Title => 'Carteira';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Adicione seus ativos existentes, se quiser. Você pode pular esta etapa.';

  @override
  String get onboardingFinanceAddAsset => 'Adicionar ativo';

  @override
  String get onboardingFinanceStep6Title => 'Metas de economia';

  @override
  String get onboardingFinanceStep6Subtitle => 'Defina suas metas financeiras.';

  @override
  String get onboardingFinanceSavingsRate => 'Taxa de economia';

  @override
  String get onboardingFinanceEmergencyFund => 'Reserva de emergência';

  @override
  String get onboardingFinanceMonthlySavings => 'Economia mensal';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Meta da reserva de emergência';

  @override
  String get onboardingFinanceStep7Title => 'Revisar e criar';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Seu ambiente financeiro está pronto.';

  @override
  String get onboardingFinanceSubmitButton => 'Finalizar configuração';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de renda';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frequência de recebimento';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Despesas fixas';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Perfil de risco';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizonte';

  @override
  String get onboardingFinanceSummaryAssets => 'Ativos';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Meta de economia';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Adicionar ativo';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nome (opcional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancelar';

  @override
  String get onboardingFinanceDialogAdd => 'Adicionar';

  @override
  String get routinesTopBarTitle => 'Minhas rotinas';

  @override
  String get routinesNewFab => 'Nova rotina';

  @override
  String get routinesModuleAll => 'Todos';

  @override
  String get routinesModuleHealth => 'Saúde';

  @override
  String get routinesModuleLife => 'Vida';

  @override
  String get routinesModuleEducation => 'Educação';

  @override
  String get routinesModuleFinance => 'Finanças';

  @override
  String get routinesActiveHeading => 'Rotinas ativas';

  @override
  String get routinesSearchHint => 'Buscar rotinas…';

  @override
  String get routinesNoFilterMatch => 'Nenhuma rotina corresponde aos filtros';

  @override
  String get routinesEmptyTitle => 'Você ainda não tem rotinas';

  @override
  String get routinesEmptySubtitle =>
      'Escolha uma na biblioteca de modelos ou crie a sua do zero.';

  @override
  String get routinesBrowseTemplates => 'Explorar modelos';

  @override
  String get routinesDeleteDialogTitle => 'Excluir rotina?';

  @override
  String get routinesCancel => 'Cancelar';

  @override
  String get routinesDelete => 'Excluir';

  @override
  String get routinesGentleStreakTooltip =>
      'Sequência flexível: permite pular 1 dia';

  @override
  String get routinesCompleteTodayTooltip => 'Concluir hoje';

  @override
  String get routinesDetailTopBarTitle => 'Rotina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Sequência flexível';

  @override
  String get routinesPillStrictStreak => 'Sequência rigorosa';

  @override
  String get routinesHeatmapSectionLabel => 'ÚLTIMAS 12 SEMANAS';

  @override
  String get routinesConsistencySectionLabel => 'CONSTÂNCIA · MÉDIA DE 7 DIAS';

  @override
  String get routinesEditButton => 'Editar';

  @override
  String get routinesCompleteTodayButton => 'Concluir hoje';

  @override
  String get routinesDeleteRoutineButton => 'Excluir rotina';

  @override
  String get routinesTemplateSourceLabel => 'ORIGEM DO MODELO';

  @override
  String get routinesIdentityLabel => 'IDENTIDADE · MOTIVO';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Sua curva de constância aparecerá aqui após você concluir alguns dias.';

  @override
  String get routinesBuilderEditTopBar => 'Editar';

  @override
  String get routinesBuilderNewTopBar => 'Nova rotina';

  @override
  String get routinesBuilderEditHeading => 'Editar rotina';

  @override
  String get routinesBuilderNewHeading => 'Rotina do zero';

  @override
  String get routinesBuilderEditSubtitle =>
      'Atualize os campos desta rotina. As conclusões anteriores são preservadas.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Adicione sua própria rotina em vez de usar um modelo. Tudo em uma tela.';

  @override
  String get routinesBuilderNameLabel => 'Nome';

  @override
  String get routinesBuilderNameHint => 'Ex.: 10 min de meditação matinal';

  @override
  String get routinesBuilderIdentityLabel => 'Identidade · Motivo (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Quem esta rotina ajuda você a ser? Hábitos baseados em identidade duram mais.';

  @override
  String get routinesBuilderIdentityHint =>
      'Ex.: quero ser uma pessoa saudável e disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => 'Como você acompanha?';

  @override
  String get routinesKindCheckbox => 'Marcação';

  @override
  String get routinesKindQuantity => 'Contagem';

  @override
  String get routinesKindDuration => 'Duração (min)';

  @override
  String get routinesKindTargetByDate => 'Por data';

  @override
  String get routinesKindAvoid => 'Sair';

  @override
  String get routinesHealthSourceSteps => 'Passos';

  @override
  String get routinesHealthSourceSleep => 'Sono';

  @override
  String get routinesHealthSourceWorkout => 'Treino';

  @override
  String get routinesModuleLifeChip => 'Vida';

  @override
  String get routinesWeekdayMon => 'Seg';

  @override
  String get routinesWeekdayTue => 'Ter';

  @override
  String get routinesWeekdayWed => 'Qua';

  @override
  String get routinesWeekdayThu => 'Qui';

  @override
  String get routinesWeekdayFri => 'Sex';

  @override
  String get routinesWeekdaySat => 'Sáb';

  @override
  String get routinesWeekdaySun => 'Dom';

  @override
  String get routinesBuilderNotFoundSnack => 'Rotina não encontrada';

  @override
  String get routinesBuilderNameRequiredSnack => 'A rotina precisa de um nome';

  @override
  String get routinesBuilderPickDaySnack => 'Escolha pelo menos um dia';

  @override
  String get routinesAvoidExplainer =>
      'Rotina de abandono: você evita algo que não quer fazer (álcool, telas, cigarro…). Marque cada dia sem esse comportamento — sua sequência conta esses dias.';

  @override
  String get routinesTargetHint3 => 'Meta (ex.: 3)';

  @override
  String get routinesUnitHintGlass => 'Unidade (ex.: copo)';

  @override
  String get routinesDurationHint20 => 'Duração em minutos (ex.: 20)';

  @override
  String get routinesTargetHint5 => 'Meta (ex.: 5)';

  @override
  String get routinesUnitHintKg => 'Unidade (ex.: kg)';

  @override
  String get routinesPickEndDate => 'Escolher data de término';

  @override
  String get routinesHealthAutoLabel =>
      'Conclusão automática pelos dados de Saúde (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'O Apple Health / Health Connect marca esta rotina automaticamente quando seus passos diários passam de 7.000. A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Esta rotina é concluída automaticamente quando seu sono noturno passa de 6 horas (360 min). A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Esta rotina é concluída automaticamente quando há um treino registrado naquele dia. A permissão é solicitada no dispositivo.';

  @override
  String get routinesAreaLabel => 'Qual área?';

  @override
  String get routinesFrequencyLabel => 'Frequência';

  @override
  String get routinesFreqDailySegment => 'Todos os dias';

  @override
  String get routinesFreqSpecificDaysSegment => 'Dias específicos';

  @override
  String get routinesDescriptionLabel => 'Descrição (opcional)';

  @override
  String get routinesDescriptionHint => 'Ex.: todos os dias logo após acordar';

  @override
  String get routinesReminderLabel => 'Lembrete';

  @override
  String get routinesReminderNone => 'Sem lembrete (adicionar um)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Você costuma registrar por volta de $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Usar';

  @override
  String get routinesCriticalLabel => 'Rotina essencial';

  @override
  String get routinesCriticalSub =>
      'Pular esta rotina dá ao dia uma pontuação de \"parcialmente concluído\"';

  @override
  String get routinesGentleStreakLabel => 'Sequência flexível';

  @override
  String get routinesGentleStreakSub =>
      'Ativado: permite pular 1 dia. Desativado: rigoroso — uma única falha zera a sequência.';

  @override
  String get routinesSaveChangesButton => 'Salvar alterações';

  @override
  String get routinesSaveRoutineButton => 'Salvar rotina';

  @override
  String get routinesInsightsTopBar => 'Análises';

  @override
  String get routinesInsightsEmpty =>
      'Ainda não há rotinas. Suas análises aparecerão aqui quando você adicionar e concluir algumas rotinas.';

  @override
  String get routinesInsightsHeading => 'Análises de rotinas';

  @override
  String get routinesStatActive => 'Rotinas ativas';

  @override
  String get routinesStatTotalCompletions => 'Total de conclusões';

  @override
  String get routinesStatLast30 => 'Últimos 30 dias';

  @override
  String get routinesStatConsistency => 'Constância';

  @override
  String get routinesInsightMostConsistent => 'Mais consistente';

  @override
  String get routinesInsightStrongestWeekday => 'Seu dia mais forte';

  @override
  String get routinesModuleBreakdownLabel => 'DETALHAMENTO POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SAÚDE';

  @override
  String get routinesHealthSyncDescription =>
      'Lê dados de passos, sono e treinos do Apple Health / Health Connect e conclui automaticamente as rotinas correspondentes. A permissão é solicitada no dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'Não foi possível ler os dados de saúde — é necessária permissão no dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Nenhum dado de saúde correspondente encontrado para concluir.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizando…';

  @override
  String get routinesHealthSyncButton => 'Sincronizar com dados de saúde';

  @override
  String get routinesValueCheckInEnterValue => 'Insira o valor de hoje';

  @override
  String get routinesValueCheckInValueHint => 'Valor';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (opcional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Insira um número válido';

  @override
  String get routinesValueCheckInCancel => 'Cancelar';

  @override
  String get routinesSaveButton => 'Salvar';

  @override
  String get routinesTodaySectionLabel => 'MINHAS ROTINAS';

  @override
  String get routinesTodaySeeAll => 'Ver tudo';

  @override
  String get routinesTodayEmptyTitle => 'Você ainda não tem rotinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Escolha uma na biblioteca de modelos ou crie sua própria rotina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Sequência flexível';

  @override
  String get routinesTodayCompleteTooltip => 'Concluir';

  @override
  String get routinesMonthJan => 'Jan';

  @override
  String get routinesMonthFeb => 'Fev';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Abr';

  @override
  String get routinesMonthMay => 'Mai';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Ago';

  @override
  String get routinesMonthSep => 'Set';

  @override
  String get routinesMonthOct => 'Out';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dez';

  @override
  String get settingsTopBarTitle => 'Configurações';

  @override
  String get settingsHeroTitle => 'Eu.';

  @override
  String get settingsSectionProfile => 'PERFIL';

  @override
  String get settingsRowIdentityTitle => 'Sua identidade';

  @override
  String get settingsRowIdentitySub => 'Biometria, metas, janela de sono';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Categorias arquivadas';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Veja e restaure o que você arquivou';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona do mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Escolha o tom do coaching de IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memória da IA';

  @override
  String get settingsRowAiMemorySub => 'Informações que a IA lembra sobre você';

  @override
  String get settingsRowRoutinesTitle => 'Minhas rotinas';

  @override
  String get settingsRowRoutinesSub => 'Veja, conclua e edite rotinas ativas';

  @override
  String get settingsRowInsightsTitle => 'Análises';

  @override
  String get settingsRowInsightsSub =>
      'Constância, rotina mais estável, detalhamento por módulo';

  @override
  String get settingsRowBrainSetupTitle => 'Configuração do Brain';

  @override
  String get settingsRowBrainSetupSub =>
      'Alimente o Brain com seu perfil de saúde + quem é/quer ser + metas';

  @override
  String get settingsRowBrainInsightsTitle => 'Análises do Brain';

  @override
  String get settingsRowBrainInsightsSub =>
      'Padrões entre áreas + perguntas pessoais ao Brain';

  @override
  String get settingsRowZReportTitle => 'Z-Report (diário)';

  @override
  String get settingsRowZReportSub =>
      'Registre seu dia no Brain toda noite por voz ou texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Configurações do Brain';

  @override
  String get settingsRowBrainSettingsSub => 'Privacidade + redefinir Brain';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de vários dias — reinício matinal de 21 dias etc.';

  @override
  String get settingsSectionFinance => 'FINANÇAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Regras automáticas de categoria';

  @override
  String get settingsRowCategoryRulesSub =>
      'Estabelecimento → atribuição de categoria';

  @override
  String get settingsRowSubscriptionsTitle => 'Assinaturas';

  @override
  String get settingsRowSubscriptionsSub =>
      'Acompanhe assinaturas ativas + não utilizadas';

  @override
  String get settingsSectionAccount => 'CONTA';

  @override
  String get settingsRowSignInTitle => 'Entrar / Criar conta';

  @override
  String get settingsRowSignInSub => 'Para sincronizar na nuvem';

  @override
  String get settingsRowSignOutTitle => 'Sair da conta';

  @override
  String get settingsRowSignOutSub =>
      'A sincronização na nuvem para neste dispositivo';

  @override
  String get settingsSignOutDialogTitle => 'Sair da conta?';

  @override
  String get settingsSignOutDialogBody =>
      'Seus dados locais permanecem neste dispositivo. A sincronização na nuvem fica pausada até você entrar novamente.';

  @override
  String get settingsSignedOutSnack => 'Você saiu da conta.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Você saiu da conta neste dispositivo. Não foi possível confirmar a revogação da sessão no servidor.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Não foi possível remover as credenciais do provedor. Tente sair da conta novamente.';

  @override
  String get settingsRowPlansTitle => 'Planos / Upgrade';

  @override
  String get settingsRowPlansSub => 'Grátis / Premium — opções da loja';

  @override
  String get settingsSectionData => 'DADOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorias';

  @override
  String get settingsRowCategoriesSub =>
      'Categorias de acompanhamento ativas + arquivadas';

  @override
  String get settingsRowTrackersTitle => 'Medições personalizadas';

  @override
  String get settingsRowTrackersSub =>
      'Acompanhe qualquer coisa com suas próprias métricas diárias';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteca de modelos';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Mais de 60 planos prontos · treino, nutrição, finanças, hábitos';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizar agora';

  @override
  String get settingsRowSyncNowSub => 'Sincronização manual com a nuvem';

  @override
  String get settingsSyncStartedSnack => 'Sincronização iniciada.';

  @override
  String get settingsSyncDoneSnack =>
      'Sincronização concluída — seus dados estão atualizados.';

  @override
  String get settingsSyncHeldSub =>
      'Alguns registros estão retidos — toque para revisar';

  @override
  String get settingsSyncHeldDialogTitle => 'Registros retidos';

  @override
  String get settingsSyncHeldDialogBody =>
      'Este dispositivo ficou offline por mais de 30 dias, então alguns registros que não existem mais no servidor não foram enviados — outro dispositivo pode tê-los excluído. A ressincronização salva primeiro um backup neste dispositivo, depois carrega o estado completo do servidor (o servidor manda e o que foi excluído continua excluído) e reenvia suas alterações não enviadas. Alterações em registros excluídos em outro lugar são descartadas.';

  @override
  String get settingsSyncResyncAction => 'Ressincronizar';

  @override
  String settingsSyncResyncDone(Object discarded, Object requeued) {
    return 'Ressincronização concluída: $requeued alterações reenviadas, $discarded descartadas porque o registro foi excluído em outro lugar. O backup fica neste dispositivo.';
  }

  @override
  String get syncBackupsTitle => 'Cópias de sincronização';

  @override
  String get syncBackupsIntro =>
      'Antes de cada nova sincronização, as alterações não enviadas e os registos retidos são guardados neste dispositivo. Restaurar volta a escrevê-los e a enviá-los; a cópia permanece.';

  @override
  String get syncBackupsEmpty =>
      'Ainda não há cópias. Uma aparecerá na primeira vez que sincronizar de novo.';

  @override
  String syncBackupsRunTitle(Object count, Object when) {
    return '$when · $count registos';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count mais';
  }

  @override
  String get syncBackupsRestoreAction => 'Restaurar';

  @override
  String syncBackupsRestored(Object restored, Object skipped) {
    return '$restored registos restaurados, $skipped ignorados (eliminados definitivamente ou sem a sua medição).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Restaurar substitui a versão atual destes registos neste dispositivo e, após a sincronização, nos teus outros dispositivos. Continuar?';

  @override
  String get settingsSyncBackupsRowTitle => 'Cópias de sincronização';

  @override
  String get settingsSyncBackupsRowSub =>
      'Registos guardados antes de sincronizar de novo';

  @override
  String get settingsSyncQuotaSnack =>
      'O armazenamento na nuvem está cheio, por isso a sincronização foi pausada. Seus dados estão seguros neste dispositivo. Tente novamente mais tarde.';

  @override
  String get settingsSyncQuotaRowSub => 'Nuvem cheia — sincronização pausada';

  @override
  String get settingsSyncPausedSub =>
      'A sincronização está pausada do nosso lado. Seus dados estão seguros neste aparelho';

  @override
  String get settingsSyncPausedSnack =>
      'A sincronização está pausada do nosso lado por um tempo. Seus dados estão seguros neste aparelho e nada foi perdido. Ela continuará sozinha mais tarde.';

  @override
  String get settingsRowExportTitle => 'Exportar';

  @override
  String get settingsRowExportSub => 'Baixar JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Relatório médico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Compartilhe um resumo claro dos seus dados de saúde';

  @override
  String get doctorReportPeriodTitle => 'Período do relatório';

  @override
  String get doctorReportPeriod7 => 'Últimos 7 dias';

  @override
  String get doctorReportPeriod30 => 'Últimos 30 dias';

  @override
  String get doctorReportPeriod90 => 'Últimos 90 dias';

  @override
  String get doctorReportNote =>
      'O PDF é gerado em inglês para facilitar o compartilhamento com profissionais de saúde. Nada sai do seu dispositivo, a menos que você escolha compartilhar.';

  @override
  String get doctorReportGenerate => 'Gerar e compartilhar';

  @override
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'Backup local parcial';

  @override
  String get settingsRowArchiveTitle => 'Arquivo';

  @override
  String get settingsRowArchiveSub => 'Todos os relatórios mensais';

  @override
  String get settingsSectionDiagnostics => 'DIAGNÓSTICO';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnóstico';

  @override
  String get settingsRowDiagnosticsSub =>
      'Logs de integridade do app, relatórios de falhas';

  @override
  String get settingsRowHealthLogsTitle => 'Logs de integridade';

  @override
  String get settingsRowHealthLogsSub =>
      'Diário detalhado de integridade do app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidade';

  @override
  String get settingsRowPrivacySub =>
      'Controles de dados e relatórios de falhas opcionais';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Política de privacidade';

  @override
  String get settingsRowPrivacyPolicySub => 'Uso de dados, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Termos de uso';

  @override
  String get settingsRowTermsSub => 'Termos de serviço, regras de assinatura';

  @override
  String get settingsSectionAccountActions => 'AÇÕES DA CONTA';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Excluir minha conta permanentemente';

  @override
  String get settingsRowDeleteAccountSub =>
      'Solicita a exclusão online e apaga todos os dados deste dispositivo.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistema operacional pessoal de vida com prioridade offline.';

  @override
  String get settingsDeleteDialogTitle => 'Excluir conta';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Ao excluir sua conta, acontece o seguinte:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• O app pede ao nosso servidor que exclua sua conta online e seus registros sincronizados. Só depois que o servidor confirma a exclusão ele apaga todos os dados deste dispositivo, incluindo a área de convidado e outras contas, e recomeça pela configuração. Se a exclusão falhar ou não puder ser confirmada, nenhum registro é apagado neste dispositivo (as chaves que você mesmo inseriu para serviços de dados externos são removidas primeiro); você verá o que continua aqui e poderá tentar de novo.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Se você tiver uma assinatura ativa, também deverá cancelá-la separadamente na App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta ação não pode ser desfeita.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, digite \"DELETE\" abaixo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Excluir minha conta';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Exclusão da conta online não confirmada';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Os dados neste dispositivo foram apagados. Não foi possível confirmar a exclusão da sua conta online e dos dados na nuvem; eles podem ainda existir. Entre novamente para solicitar a exclusão ou entre em contato com o suporte pelos dados da política de privacidade.';

  @override
  String get settingsAccountDeletedSnack => 'Sua conta foi excluída. Saindo...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Não foi possível excluir a conta: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Dispensar';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Finanças';

  @override
  String get settingsDomainLife => 'Vida';

  @override
  String get settingsDomainHealth => 'Saúde';

  @override
  String get settingsDomainVehicle => 'Veículo';

  @override
  String get settingsDomainCalendar => 'Calendário';

  @override
  String get settingsDomainEducation => 'Educação';

  @override
  String get settingsMemoryHero => 'O que a IA lembra.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count INFORMAÇÕES SALVAS';
  }

  @override
  String get settingsMemoryComposerHint => 'Adicionar uma nova informação...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Não foi possível confirmar o salvamento. Seu texto não foi apagado.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Não foi possível confirmar a exclusão.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Vou salvar como você escreveu, sem categoria.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Todos · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Saúde · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanças · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Educação · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Vida · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Veículo · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Estas são suas notas salvas. Você pode adicionar ou remover notas aqui.';

  @override
  String get settingsMemoryCategoriesTitle => 'O que a memória pode aprender';

  @override
  String get settingsMemoryCategoriesSub =>
      'Aprende com os registros que você confirmou. Desativar uma categoria apaga o que foi aprendido dela.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relacionamentos';

  @override
  String get settingsMemoryLearning => 'Aprender com meus registros';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Ainda sem resposta: nada é aprendido daqui até você ativar.';

  @override
  String get settingsMemoryReset => 'Redefinir memória';

  @override
  String get settingsMemoryResetConfirm =>
      'Esquecer tudo? Os padrões aprendidos não voltarão sozinhos.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Aprendido com seus registros · apagado se esses registros forem apagados';

  @override
  String get mentorNoticeTitle => 'Seu mentor';

  @override
  String get mentorNoticeBody =>
      'Há uma observação a partir dos seus registros. Abra o app e veja em “Percepções”.';

  @override
  String get settingsMentorNoticeTitle => 'Aviso do mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Uma nota curta quando há uma observação a partir dos seus registros confirmados. A observação e a fonte você lê no app. Sem base, nada é enviado. Se você escolher “Diário” e tiver um lembrete de rotina, ela chega dentro dele em vez de separada.';

  @override
  String get settingsMentorNoticeDaily => 'Diário';

  @override
  String get settingsMentorNoticeWeekly => 'Semanal';

  @override
  String get settingsMentorNoticeOff => 'Desligado';

  @override
  String get mentorAskSectionLabel => 'PERGUNTE AOS SEUS REGISTROS';

  @override
  String get mentorAskHelper =>
      'As respostas vêm só de registros que você confirmou, com a fonte embaixo. Funciona offline.';

  @override
  String get mentorAskHint => 'ex.: como está meu sono?';

  @override
  String get mentorAskButton => 'Perguntar';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    return '$label: média de $recent nos últimos 7 dias ($recentDays dias), $baseline nos 30 dias anteriores ($baselineDays dias).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    return '$label: média de $recent nos últimos 7 dias ($recentDays dias); nada anterior para comparar.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    return '$label: sem registros nos últimos 7 dias; média de $baseline nos 30 dias anteriores ($baselineDays dias).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: sem registros nos últimos 37 dias.';
  }

  @override
  String mentorAnswerSource(int days) {
    return 'Fonte: $days dias dos seus registros. Um padrão não é uma causa.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Não consegui ligar a pergunta aos seus registros. Você tem registros de: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Ainda não há registros para responder.';

  @override
  String get peopleSuggestLabel => 'Vincular a um cartão de pessoa (opcional)';

  @override
  String get peopleTitle => 'Pessoas';

  @override
  String get peopleSettingsSub => 'Cartões de pessoas, só neste dispositivo';

  @override
  String get peopleIntro =>
      'Quando você escreve sobre alguém, pode vinculá-lo a um cartão na tela de confirmação. Os cartões ficam neste dispositivo e nunca são enviados.';

  @override
  String get peopleEmpty => 'Ainda não há cartões de pessoas.';

  @override
  String get peopleOff =>
      'Os relacionamentos estão desativados nas configurações de memória, então os cartões ficam ocultos e nenhum nome é sugerido.';

  @override
  String peopleMentionCount(int count) {
    return 'Menções: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Última: $date';
  }

  @override
  String get peopleDeleteTitle => 'Excluir este cartão?';

  @override
  String get peopleDeleteBody =>
      'O cartão e seus vínculos são removidos. Suas notas ficam.';

  @override
  String onThisDayTitle(String date) {
    return 'HÁ UM ANO HOJE · $date';
  }

  @override
  String get onThisDaySource =>
      'Fonte: seus registros confirmados daquele dia.';

  @override
  String get onThisDayShowFeelings => 'Mostrar como eu me sentia naquele dia';

  @override
  String memoryAddedLine(String sentence) {
    return 'Adicionado à memória: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Desfazer';

  @override
  String memoryProposalLine(String sentence) {
    return 'Manter na memória? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Manter';

  @override
  String get memoryProposalNo => 'Não';

  @override
  String get memoryFactPending => 'Sugerido, fora da memória até você manter';

  @override
  String get memoryFactUnsupported =>
      'Os números não sustentam mais isso · não usado';

  @override
  String get memoryFactKept =>
      'Aprendido com seus registros · na memória, pode apagar aqui';

  @override
  String get memoryChatKnowsNothing => 'Ainda não aprendi nada sobre você.';

  @override
  String get memoryChatKnows => 'Isto é o que sei sobre você:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Esquecer isto? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Mudar “$fact” para “$words”?';
  }

  @override
  String get memoryChatChoose =>
      'Várias coisas correspondem. Qual você quer dizer?';

  @override
  String get memoryChatDone => 'Pronto. A mudança aparece na tela de memória.';

  @override
  String get memoryChatNotFound =>
      'Nada do que sei corresponde a essas palavras. Nada mudou.';

  @override
  String get memoryChatFailed => 'Não foi possível salvar. Nada mudou.';

  @override
  String get memoryChatUnchanged => 'Tudo bem, nada mudou.';

  @override
  String get memoryChatForget => 'Esquecer';

  @override
  String get memoryChatChange => 'Mudar';

  @override
  String get settingsMentorSaveButton => 'Selecione um estilo';

  @override
  String get settingsMentorSectionLabel => 'PERSONA DO MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Escolha um tom. Os exemplos abaixo mostram cada estilo.';

  @override
  String get settingsMentorPersonaCalmName => 'Coach tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Coach exigente';

  @override
  String get settingsMentorPersonaStoicName => 'Sábio estoico';

  @override
  String get settingsMentorFooter =>
      'Toque em um estilo para selecioná-lo. Você pode alterar sua seleção aqui.';

  @override
  String get settingsProfileAppBarTitle => 'Perfil';

  @override
  String get settingsProfileSectionPersonal => 'Informações pessoais';

  @override
  String get settingsProfileFieldFullName => 'Nome completo';

  @override
  String get settingsProfileFieldEmail => 'E-mail';

  @override
  String get settingsProfileFieldBirthDate => 'Data de nascimento';

  @override
  String get settingsProfileFieldGender => 'Gênero';

  @override
  String get settingsProfileFieldHeight => 'Altura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Masculino';

  @override
  String get settingsProfileGenderFemale => 'Feminino';

  @override
  String get settingsProfileGenderOther => 'Outro';

  @override
  String get settingsProfileFieldBloodType => 'Tipo sanguíneo';

  @override
  String get settingsProfileFieldChronicDiseases => 'Condições crônicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separe por vírgulas';

  @override
  String get settingsProfileSectionGoals => 'Metas';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorias diárias';

  @override
  String get settingsProfileGoalDailyWater => 'Água diária';

  @override
  String get settingsProfileGoalSleep => 'Meta de sono';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Exercício semanal';

  @override
  String get settingsProfileGoalMonthlySavings => 'Economia mensal';

  @override
  String get settingsProfileGoalYearlyReading => 'Leitura anual';

  @override
  String get settingsProfileUnitHours => 'horas';

  @override
  String get settingsProfileUnitDays => 'dias';

  @override
  String get settingsProfileUnitBooks => 'livros';

  @override
  String get settingsProfileSectionPreferences => 'Preferências';

  @override
  String get settingsProfileFieldLanguage => 'Idioma';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Atualizar perfil';

  @override
  String get settingsProfileUpdatedSnack => 'Perfil atualizado';

  @override
  String get todayDomainFinance => 'Finanças';

  @override
  String get todayDomainEducation => 'Educação';

  @override
  String get todayDomainLife => 'Vida';

  @override
  String get todayDomainVehicle => 'Veículo';

  @override
  String get todayGreetingMorning => 'Bom dia';

  @override
  String get todayGreetingAfternoon => 'Boa tarde';

  @override
  String get todayGreetingEvening => 'Boa noite';

  @override
  String get todayGreetingNight => 'Boa noite';

  @override
  String todayStreakDays(Object days) {
    return '$days dias';
  }

  @override
  String get todaySectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ refeição';

  @override
  String get todayQuickChipTransaction => '+ transação';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ humor';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'DIÁRIO';

  @override
  String get todayJournalHint => 'O que está na sua cabeça hoje?';

  @override
  String get todayJournalSave => 'Salvar →';

  @override
  String get todayJournalDefaultTitle => 'Diário';

  @override
  String get todayMonthJanuary => 'Janeiro';

  @override
  String get todayMonthFebruary => 'Fevereiro';

  @override
  String get todayMonthMarch => 'Março';

  @override
  String get todayMonthApril => 'Abril';

  @override
  String get todayMonthMay => 'Maio';

  @override
  String get todayMonthJune => 'Junho';

  @override
  String get todayMonthJuly => 'Julho';

  @override
  String get todayMonthAugust => 'Agosto';

  @override
  String get todayMonthSeptember => 'Setembro';

  @override
  String get todayMonthOctober => 'Outubro';

  @override
  String get todayMonthNovember => 'Novembro';

  @override
  String get todayMonthDecember => 'Dezembro';

  @override
  String get todayWeekdayMonday => 'Segunda-feira';

  @override
  String get todayWeekdayTuesday => 'Terça-feira';

  @override
  String get todayWeekdayWednesday => 'Quarta-feira';

  @override
  String get todayWeekdayThursday => 'Quinta-feira';

  @override
  String get todayWeekdayFriday => 'Sexta-feira';

  @override
  String get todayWeekdaySaturday => 'Sábado';

  @override
  String get todayWeekdaySunday => 'Domingo';

  @override
  String get todayWeekdayShortMon => 'Seg';

  @override
  String get todayWeekdayShortTue => 'Ter';

  @override
  String get todayWeekdayShortWed => 'Qua';

  @override
  String get todayWeekdayShortThu => 'Qui';

  @override
  String get todayWeekdayShortFri => 'Sex';

  @override
  String get todayWeekdayShortSat => 'Sáb';

  @override
  String get todayWeekdayShortSun => 'Dom';

  @override
  String get todayTabToday => 'Hoje';

  @override
  String get todayTabAreas => 'Explorar';

  @override
  String discoverAreaCount(Object count) {
    return '$count áreas';
  }

  @override
  String get discoverAskInChat => 'Perguntar no chat';

  @override
  String get discoverNotMedical => 'Isto não é orientação médica.';

  @override
  String get discoverNotInvestment => 'Não é recomendação de investimento.';

  @override
  String get discoverLensesTitle => 'Perspectivas para explorar';

  @override
  String get discoverLensEducationWorkTitle => 'Educação e trabalho';

  @override
  String get discoverLensLifeQuestion => 'Metas, rotinas, datas importantes';

  @override
  String get discoverLensFinanceQuestion =>
      'Para onde vai o seu dinheiro nos próximos 30 dias?';

  @override
  String get discoverLensHealthQuestion =>
      'Só os sinais de saúde que você ativa';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Seu plano de foco e aprendizado';

  @override
  String get discoverLensAssetsQuestion => 'Garantias, apólices e manutenção';

  @override
  String get todayTabInsights => 'Análises';

  @override
  String get todayTabMe => 'Eu';

  @override
  String get todayHowComputedHeader => 'COMO É CALCULADO';

  @override
  String get todaySleepTitle => 'Sono';

  @override
  String get todaySleepManualEntryHeader => 'REGISTRO MANUAL DE SONO';

  @override
  String get todaySleepBedtime => 'Horário de deitar';

  @override
  String get todaySleepWaketime => 'Horário de despertar';

  @override
  String get todaySleepSol => 'Tempo para adormecer (SOL)';

  @override
  String get todaySleepWaso => 'Despertares noturnos (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Salvar dados de sono';

  @override
  String get todaySaved => 'Salvo';

  @override
  String get todaySectionLast7Days => 'ÚLTIMOS 7 DIAS';

  @override
  String get todayStressTitle => 'Estresse';

  @override
  String get todayStressFactorBreakdownHeader => 'DETALHAMENTO DOS FATORES';

  @override
  String get todayStressManualInputsHeader => 'DADOS MANUAIS (OPCIONAIS)';

  @override
  String get todayStressInputRmssd => 'VFC RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC em repouso (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Salvar pontuação de estresse';

  @override
  String get todayStressFactorDefaultSuffix => ' (padrão)';

  @override
  String get todayDietTitle => 'Nutrição';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'Faltam $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'ADICIONAR ALIMENTO PERSONALIZADO';

  @override
  String get todayDietFoodNameHint => 'Nome do alimento';

  @override
  String get todayAddButton => 'Adicionar';

  @override
  String get todayHydrationGoalTitle => 'Meta diária de água';

  @override
  String get todayHydrationTitle => 'Hidratação';

  @override
  String get todaySectionQuickAddShort => 'ADIÇÃO RÁPIDA';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizado';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTROS DE HOJE';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: '0 registros',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Ainda não há registros.';

  @override
  String get todayMedsTitle => 'Medicamentos e suplementos';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total tomados';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count restantes';
  }

  @override
  String get todayMedsGroupMeds => 'MEDICAMENTOS';

  @override
  String get todayMedsGroupSupplements => 'SUPLEMENTOS';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'NÃO TOMADOS HOJE ($count)';
  }

  @override
  String get todayMedsTaken => 'Tomado';

  @override
  String get todayMedsTapToTake => 'Toque para tomar';

  @override
  String get todayMoodTitle => 'Acompanhamento de humor';

  @override
  String get todayMoodEnergyLevel => 'Nível de energia';

  @override
  String get todayMoodAnxietyLevel => 'Nível de ansiedade';

  @override
  String get todayMoodEmotionsHeader => 'EMOÇÕES';

  @override
  String get todayMoodStressTriggersHeader => 'GATILHOS DE ESTRESSE';

  @override
  String get todayMoodGratitudeHeader => 'PELO QUE VOCÊ É GRATO HOJE?';

  @override
  String get todayMoodGratitudeHint => 'Sua nota de gratidão...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DO DIÁRIO';

  @override
  String get todayMoodJournalNoteHint => 'Como foi seu dia...';

  @override
  String get todayMoodSelectorHeader => 'COMO VOCÊ ESTÁ SE SENTINDO HOJE?';

  @override
  String get todayMoodLabelVeryBad => 'Muito mal';

  @override
  String get todayMoodLabelBad => 'Mal';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bem';

  @override
  String get todayMoodLabelVeryGood => 'Muito bem';

  @override
  String get todayMoodSavedSnack => 'Seu humor foi salvo';

  @override
  String get todaySaveButton => 'Salvar';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Minutos personalizados';

  @override
  String get todaySaveButtonAlt => 'Salvar';

  @override
  String get todayWorkoutTitle => 'Treino';

  @override
  String get todayWorkoutRestDay => 'Dia de descanso — sem treino.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total séries concluídas';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Série $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count repetições';
  }

  @override
  String get todayStretchTitle => 'Alongamento e mobilidade';

  @override
  String get todayLifestyleTitle => 'Diário de estilo de vida';

  @override
  String get todayLifestyleCaffeine => 'Cafeína';

  @override
  String get todayLifestyleCaffeineSub => 'xícaras hoje';

  @override
  String get todayLifestyleAlcohol => 'Álcool';

  @override
  String get todayLifestyleAlcoholSub => 'doses hoje';

  @override
  String get todayLifestyleScreenTime => 'Tempo de tela';

  @override
  String get todayLifestyleOutdoorTime => 'Tempo ao ar livre';

  @override
  String get todayLifestyleSocial => 'Interação social';

  @override
  String get todayLifestyleSocialSub => 'conexões significativas';

  @override
  String get todayLifestyleStressLevel => 'Nível de estresse';

  @override
  String get todayLifestyleStressCalm => 'Calmo';

  @override
  String get todayLifestyleStressMax => 'Máx.';

  @override
  String get todayLifestyleNotes => 'Notas';

  @override
  String get todayLifestyleNotesHint => 'Algo importante de hoje...';

  @override
  String get todayLifestyleSave => 'Salvar diário';

  @override
  String get todayLifestyleSavedSnack => 'Diário de estilo de vida salvo';

  @override
  String authResetLinkSent(Object email) {
    return 'Se uma conta usar $email, um link de redefinição está a caminho.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valor ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Educação · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · limite excedido';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount hábitos ativos · sequência de $streak dias',
      one: '1 hábito ativo · sequência de $streak dias',
      zero: '0 hábitos ativos · sequência de $streak dias',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total concluídos hoje';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'Faltam $weeks semanas';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Prioridade $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Tem certeza de que deseja excluir a meta \"$title\"?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · ciclo $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Ciclo $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"No ritmo atual — ou seja, DCA trimestral e 38% de economia — você alcança a liberdade aos $age anos.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'em $years anos · taxa de retirada segura de 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Programa $title iniciado';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Vida · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '\"Você escreveu em dezembro de 2025 e leu 3 vezes nos últimos 4 meses. $count parágrafos continuam iguais.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'REGISTROS DE HOJE ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count registros';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count registros';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Valor: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count itens';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days dias';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Sua jornada \"$programName\" está concluída. Você marcou $completed/$total dias ($consistency% de constância)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · você não realizou $missedDays dias';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'A semana $week terminou e você marcou quase todos os dias ($days/7). Você está entrando no ritmo de \"$program\" — não esqueça como antes parecia difícil aquilo que deixou para trás nesta semana. Na semana passada podia parecer distante; agora está virando hábito. Esse ritmo é maravilhoso.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Você deu o passo em $days/7 dias da semana $week. Corpo e mente estão se adaptando — você passou da metade e esse é um ritmo sustentável. O que os dias em que você não falhou tiveram em comum? Tente preservar esse ambiente na próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 na semana $week. Não é pouco — é mais que zero. Não se culpe pelos dias perdidos; a razão não é preguiça, mas um gatilho ausente ou dificuldade demais. Reduza um passo: por exemplo, tente 3 minutos em vez de 10. Comece na próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'A semana $week terminou. Ainda não virou hábito, e tudo bem. No começo, a maioria cai, levanta e tenta de novo. O programa não está cobrando você — é possível começar do dia 1 quando quiser. O que faltou nesta semana? Ajuste isso e volte ao programa.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Todos os dias às $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count vezes nos últimos 30 dias';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count rotinas concluídas a partir dos dados de saúde.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" concluída hoje';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total rotinas salvas';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · de um modelo ou do zero';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown exibidos';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" será excluída. Esta ação não pode ser desfeita.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Lembrete $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" atualizada';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rotina \"$name\" criada';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Termina em: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Meta: $target · o que você fez hoje?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count modelos de especialistas · escolha → personalize → use';
  }

  @override
  String templatesCount(Object count) {
    return '$count modelos';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count passos';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Modelo';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count itens';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Personalização de \"$title\" em breve';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Nenhum resultado para \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"E-mail e senha são obrigatórios.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"A senha não atende aos requisitos de segurança.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Confira seu e-mail — confirme sua conta.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"O e-mail ou a senha não conferem. Quer tentar novamente?\"';

  @override
  String get authForgotPasswordTitle => 'Redefinir senha';

  @override
  String get authForgotPasswordBody =>
      'Um link de redefinição será enviado ao seu e-mail.';

  @override
  String get authEmailHint => 'E-mail';

  @override
  String get authCancel => 'Cancelar';

  @override
  String get authSend => 'Enviar';

  @override
  String get authErrorValidEmailRequired =>
      '\"É necessário um e-mail válido.\"';

  @override
  String get authWelcomeTitle => 'Boas-vindas ao\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Seus dados são seus.\"';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'nome@exemplo.com';

  @override
  String get authPasswordLabel => 'SENHA';

  @override
  String get authForgotPasswordLink => 'Esqueci minha senha';

  @override
  String get authPasswordMinHint => 'pelo menos 8 caracteres';

  @override
  String get authPasswordRuleMinLength => 'Pelo menos 8 caracteres';

  @override
  String get authPasswordRuleUppercase => 'Pelo menos 1 letra maiúscula';

  @override
  String get authPasswordRuleLowercase => 'Pelo menos 1 letra minúscula';

  @override
  String get authPasswordRuleDigit => 'Pelo menos 1 dígito';

  @override
  String get authPasswordRuleSpecial =>
      'Pelo menos 1 caractere especial (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Já pode existir uma conta com este e-mail. Tente entrar ou redefinir sua senha.';

  @override
  String get authErrorLabel => 'ERRO';

  @override
  String get authCreateAccount => 'Criar conta';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authLegalPrefix => 'Ao continuar, você aceita os ';

  @override
  String get authTermsOfUse => 'Termos de Uso';

  @override
  String get authLegalAnd => ' e a ';

  @override
  String get authPrivacyPolicy => 'Política de Privacidade';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Entrar';

  @override
  String get authSignUpTab => 'Cadastrar';

  @override
  String get routinesDeleteConfirmTitle => 'Excluir rotina?';

  @override
  String get routinesDeleteCancel => 'Cancelar';

  @override
  String get routinesDeleteConfirmButton => 'Excluir';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" concluída hoje';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" excluída';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" concluída';
  }

  @override
  String get routineReminderChannelName => 'Lembretes de rotina';

  @override
  String get routineReminderChannelDesc =>
      'Lembretes diários para suas rotinas';

  @override
  String get routineReminderTitle => 'Hora de uma rotina';

  @override
  String get routineReminderBodyCalm =>
      'Um toque gentil: sua rotina espera por você — quando estiver pronto.';

  @override
  String get routineReminderBodyTough =>
      'Sem desculpas. Conclua a rotina de hoje — agora.';

  @override
  String get routineReminderBodyStoic =>
      'O que está ao seu alcance: esta rotina. Cuide dela.';

  @override
  String get routineReminderActionDone => 'Concluído';

  @override
  String get logEditTopBarLabel => 'Registrar · Editar';

  @override
  String get logEditTitle => 'Check-in diário';

  @override
  String get logEditSearchHint => 'Buscar categoria';

  @override
  String get logEditNoValueYet => 'Ainda sem valor';

  @override
  String get logEditNoRecordsYet => 'Ainda não há registros';

  @override
  String get logEditSaveButton => 'Salvar';

  @override
  String get logEditCancelButton => 'Cancelar';

  @override
  String get logEditTextLabel => 'Texto';

  @override
  String get lifeMilestoneCancelButton => 'Cancelar';

  @override
  String get lifeMilestoneAddButton => 'Adicionar';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ÚLTIMA MEDIÇÃO · HOJE DE MANHÃ ÀS 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ÚLTIMA ATUALIZAÇÃO · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valor';

  @override
  String get healthBloodworkSaveButton => 'Salvar';

  @override
  String get financeBudgetMonthHeader => 'NESTE MÊS · ABRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANÇAS';

  @override
  String get financeSubsSectionActive => 'ATIVAS · 5';

  @override
  String get financeSubsSectionUnused => 'NÃO UTILIZADAS · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configuração de vida';

  @override
  String get onboardingFlowSkip => 'Pular';

  @override
  String get onboardingFlowNext => 'Avançar';

  @override
  String get onboardingFlowBuilding => 'Configurando...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Quem você quer ser?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Descreva a pessoa que você quer se tornar.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'Ex.: uma pessoa criativa, disciplinada e financeiramente independente, que vive do próprio jeito.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ETIQUETAS DE IDENTIDADE';

  @override
  String get onboardingFlowLifeDomainTitle => 'Prioridades de vida';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Avalie a importância de cada área na sua vida (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Saúde';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanças';

  @override
  String get onboardingFlowLifeDomainEducation => 'Educação';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relacionamentos';

  @override
  String get onboardingFlowLifeDomainMindset => 'Mentalidade';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Liberdade';

  @override
  String get onboardingFlowLifeVisionTitle => 'Visão de longo prazo';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Adicione metas para diferentes horizontes de tempo.';

  @override
  String get onboardingFlowLifeAddGoal => 'Adicionar meta';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Título';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Meta mensurável';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'Ex.: patrimônio líquido de \$100 mil';

  @override
  String get onboardingFlowCancel => 'Cancelar';

  @override
  String get onboardingFlowAdd => 'Adicionar';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Direção estratégica';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'O que orienta suas decisões neste ano?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'FOCO PRINCIPAL DESTE ANO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'Ex.: construir independência financeira com minha startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'O QUE PRECISA MUDAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'Ex.: parar de adiar sessões de trabalho profundo';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regra de alinhamento';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quando um dia deve contar como alinhado às suas metas?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Concluir pelo menos 1 tarefa essencial';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3 ou mais horas produtivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir minha rotina diária';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regra personalizada';

  @override
  String get onboardingFlowLifeFinishButton => 'Finalizar configuração de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuração de educação';

  @override
  String get onboardingFlowEducationFocusTitle => 'Foco atual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Qual é seu principal objetivo educacional ou profissional agora?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSIDADE';

  @override
  String get onboardingFlowEducationFocusExam => 'PROVA';

  @override
  String get onboardingFlowEducationFocusCareerSwitch =>
      'TRANSIÇÃO DE CARREIRA';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'DESENVOLVIMENTO DE HABILIDADES';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Etiquetas de interesse';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Meta semanal';

  @override
  String get onboardingFlowEducationItemsTitle => 'Temas de estudo';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Adicione os cursos, livros ou projetos nos quais está trabalhando.';

  @override
  String get onboardingFlowEducationAddItem => 'Adicionar tema';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Ex.: Cálculo 101, Bootcamp de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidade semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Em quais dias você pode estudar?';

  @override
  String get onboardingFlowDayMonday => 'Segunda-feira';

  @override
  String get onboardingFlowDayTuesday => 'Terça-feira';

  @override
  String get onboardingFlowDayWednesday => 'Quarta-feira';

  @override
  String get onboardingFlowDayThursday => 'Quinta-feira';

  @override
  String get onboardingFlowDayFriday => 'Sexta-feira';

  @override
  String get onboardingFlowDaySaturday => 'Sábado';

  @override
  String get onboardingFlowDaySunday => 'Domingo';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Montador de agenda';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Dividimos seus minutos semanais igualmente. Ajuste se necessário.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Ainda não há agenda criada.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar e criar';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Seu ambiente de aprendizado está pronto.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Foco';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Temas ativos';

  @override
  String get onboardingFlowEducationFinishButton => 'Finalizar configuração';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Valor atual (\$)';

  @override
  String get templatesLibraryTitle => 'Biblioteca de modelos';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Modelos · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Rotina do zero';

  @override
  String get templatesReadyHeading => 'Modelos prontos';

  @override
  String get templatesRecommendCta =>
      'Não sabe por onde começar? Deixe-me sugerir um ponto de partida com respaldo científico.';

  @override
  String get templatesSearchHint => 'Buscar modelos...';

  @override
  String get templatesDomainAll => 'Todos';

  @override
  String get templatesNoMatch => 'Nenhum modelo correspondente';

  @override
  String get templatesNotFoundTitle => 'Modelo não encontrado';

  @override
  String get templatesNotFoundHeading => 'Este modelo não existe';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIÇÃO';

  @override
  String get templatesSectionWhy => 'POR QUE ESTE?';

  @override
  String get templatesSectionContents => 'CONTEÚDO';

  @override
  String get templatesSectionEvidence => 'BASE CIENTÍFICA';

  @override
  String get templatesUseCta => 'Usar este modelo';

  @override
  String get templatesCustomizeFirst => 'Personalizar primeiro';

  @override
  String get templatesStartStepByStep => 'Começar passo a passo';

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" adicionado à sua lista de rotinas';
  }

  @override
  String get templatesPlayerTitle => 'Passo a passo';

  @override
  String get templatesNoSteps => 'Este modelo não tem passos';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'PASSO $number';
  }

  @override
  String get templatesBack => 'Voltar';

  @override
  String get templatesFinishAddRoutine => 'Finalizar e adicionar à rotina';

  @override
  String get templatesNextStep => 'Próximo passo';

  @override
  String get templatesUniversalTitle => 'Biblioteca';

  @override
  String get templatesUniversalSearchHint =>
      'Buscar modelos, painéis, protocolos…';

  @override
  String get templatesUniversalEmptyCategory =>
      'Nenhum conteúdo nesta categoria';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoriesArchive => 'Arquivo';

  @override
  String get categoriesEmptyTitle => 'Ainda não há categorias';

  @override
  String get categoriesEmptyMessage =>
      'Adicione sua primeira categoria para começar.';

  @override
  String get categoriesSearchHint => 'Buscar categorias';

  @override
  String get categoriesNoMatchTitle => 'Nenhuma correspondência';

  @override
  String get categoriesNoMatchMessage => 'Tente uma busca diferente.';

  @override
  String get categoriesInactive => 'Inativo';

  @override
  String get categoriesBuiltIn => 'Integrado';

  @override
  String get categoriesUnarchived => 'Categoria desarquivada';

  @override
  String get categoriesArchived => 'Categoria arquivada';

  @override
  String get categoriesActionFailed => 'Falha na ação';

  @override
  String get categoriesLoadFailedTitle =>
      'Não foi possível carregar as categorias';

  @override
  String get categoriesTryAgain => 'Tente novamente.';

  @override
  String get categoriesNewCategory => 'Nova categoria';

  @override
  String get categoriesFieldTitle => 'Título';

  @override
  String get categoriesFieldType => 'Tipo';

  @override
  String get categoriesTypeBoolean => 'Booleano (feito / não feito)';

  @override
  String get categoriesTypeNumeric => 'Numérico (kg, min, ₺, contagem)';

  @override
  String get categoriesTypeText => 'Texto';

  @override
  String get categoriesTypeScale => 'Escala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unidade';

  @override
  String get categoriesFieldMin => 'Mín.';

  @override
  String get categoriesFieldMax => 'Máx.';

  @override
  String get categoriesFieldColor => 'Cor';

  @override
  String get categoriesFieldIcon => 'Ícone';

  @override
  String get categoriesCancel => 'Cancelar';

  @override
  String get categoriesCreate => 'Criar';

  @override
  String get categoriesNameRequired => 'O nome é obrigatório';

  @override
  String get categoriesNameTaken => 'O nome já está em uso';

  @override
  String get categoriesCreated => 'Categoria criada';

  @override
  String get categoriesCreateFailed => 'Não foi possível criar a categoria';

  @override
  String get categoriesTypeShortBoolean => 'Booleano';

  @override
  String get categoriesTypeShortScale => 'Escala';

  @override
  String get categoriesTypeShortNumeric => 'Numérico';

  @override
  String get categoriesDetailFallback => 'Categoria';

  @override
  String get categoriesNotFound => 'Categoria não encontrada';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoria · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detalhes';

  @override
  String get categoriesActive => 'Ativo';

  @override
  String get categoriesSave => 'Salvar';

  @override
  String get categoriesSectionLogs => 'Registros';

  @override
  String get categoriesNoEntries => 'Ainda não há registros.';

  @override
  String get categoriesSectionPlans => 'Planos';

  @override
  String get categoriesAddPlan => 'Adicionar plano';

  @override
  String get categoriesNoPlans => 'Ainda não há planos.';

  @override
  String get categoriesYes => 'Sim';

  @override
  String get categoriesNo => 'Não';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Origem: $source';
  }

  @override
  String get categoriesFilterAll => 'Todos';

  @override
  String get categoriesCadenceDaily => 'Diário';

  @override
  String get categoriesCadenceWeekly => 'Semanal';

  @override
  String get categoriesCadenceMonthly => 'Mensal';

  @override
  String get categoriesCadenceYearly => 'Anual';

  @override
  String get categoriesFilterWithNotes => 'Com notas';

  @override
  String get categoriesFilterRecent => 'Recentes';

  @override
  String get categoriesFilter7d => '7d';

  @override
  String get categoriesFilter30d => '30d';

  @override
  String get categoriesFilter90d => '90d';

  @override
  String get categoriesSummaryCount => 'Registros';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Méd.';

  @override
  String get categoriesNewEntry => 'Novo registro';

  @override
  String get categoriesEditEntry => 'Editar registro';

  @override
  String get categoriesPickDate => 'Escolher data';

  @override
  String get categoriesCompleted => 'Concluído';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Origem';

  @override
  String get categoriesDeleteConfirmTitle => 'Excluir categoria?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Todos os registros desta categoria serão excluídos.';

  @override
  String get categoriesDelete => 'Excluir';

  @override
  String get categoriesNewPlan => 'Novo plano';

  @override
  String get categoriesEditPlan => 'Editar plano';

  @override
  String get categoriesFieldCadence => 'Frequência';

  @override
  String get categoriesFieldDetailOptional => 'Detalhes (opcional)';

  @override
  String get categoriesDeletePlanTitle => 'Excluir plano?';

  @override
  String get categoriesDeletePlanBody =>
      'Este plano será excluído permanentemente.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'PASSO $step DE $total';
  }

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingInitialize => 'Inicializar LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'O protagonista';

  @override
  String get onboardingStepActorSubtitle =>
      'Sua biometria é a base de todas as métricas calculadas pelo LifeOS.';

  @override
  String get onboardingGenderLabel => 'GÊNERO';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderFemale => 'Feminino';

  @override
  String get onboardingAgeLabel => 'Idade';

  @override
  String get onboardingUnitYears => 'anos';

  @override
  String get onboardingHeightLabel => 'Altura';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'O motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Condições ativas, medicamentos e suplementos — usados para manter as sugestões de IA seguras e personalizadas.';

  @override
  String get onboardingConditionsLabel => 'Condições médicas';

  @override
  String get onboardingConditionsHint => 'Ex.: asma, hipertensão';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos ativos';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nome do medicamento';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dose (ex.: 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Frequência (ex.: 1×/dia)';

  @override
  String get onboardingSupplementsLabel => 'Suplementos';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nome do suplemento';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Frequência (ex.: diariamente)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'Ex.: amendoim, penicilina';

  @override
  String get onboardingStepMotionTitle => 'O movimento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Defina seu nível de atividade e os dias em que treina regularmente.';

  @override
  String get onboardingActivityLevelLabel => 'NÍVEL DE ATIVIDADE';

  @override
  String get onboardingActivitySedentary => 'Sedentário';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabalho de escritório, maior parte do tempo sentado.';

  @override
  String get onboardingActivityLight => 'Levemente ativo';

  @override
  String get onboardingActivityLightDesc => '1–3 sessões leves/semana.';

  @override
  String get onboardingActivityModerate => 'Moderadamente ativo';

  @override
  String get onboardingActivityModerateDesc => '3–5 sessões moderadas/semana.';

  @override
  String get onboardingActivityVery => 'Muito ativo';

  @override
  String get onboardingActivityVeryDesc => '6 ou mais sessões intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Extremamente ativo';

  @override
  String get onboardingActivitySuperDesc => 'Atleta / trabalho físico.';

  @override
  String get onboardingWorkoutDaysLabel => 'DIAS DE TREINO';

  @override
  String get onboardingDayMon => 'S';

  @override
  String get onboardingDayTue => 'T';

  @override
  String get onboardingDayWed => 'Q';

  @override
  String get onboardingDayThu => 'Q';

  @override
  String get onboardingDayFri => 'S';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'D';

  @override
  String get onboardingStepRechargeTitle => 'A recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Sono de qualidade é a base de todas as outras métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duração desejada de sono';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'AGENDA';

  @override
  String get onboardingBedtimeLabel => 'Horário de deitar';

  @override
  String get onboardingWakeUpLabel => 'Acordar';

  @override
  String get onboardingStepNorthStarTitle => 'A estrela-guia';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Escolha sua direção. Calcularemos o restante.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sustentado, preservando a massa magra.';

  @override
  String get onboardingGoalMaintain => 'Manutenção';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estável, com foco em desempenho e recuperação.';

  @override
  String get onboardingGoalGain => 'Ganhar';

  @override
  String get onboardingGoalGainDesc =>
      'Superávit voltado à hipertrofia muscular.';

  @override
  String get onboardingDailyFuelLabel => 'SEU COMBUSTÍVEL DIÁRIO';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'TMB';

  @override
  String get onboardingTdeeLabel => 'GET';

  @override
  String get onboardingProteinLabel => 'PROTEÍNA';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Definir uma nova senha';

  @override
  String get resetPasswordBody => 'Insira uma nova senha para sua conta.';

  @override
  String get resetPasswordSubmit => 'Atualizar senha';

  @override
  String get resetPasswordSuccess => 'Sua senha foi atualizada.';

  @override
  String get resetPasswordFailed =>
      'Não foi possível atualizar a senha. Tente novamente.';

  @override
  String get authErrorOffline =>
      'Você está offline. Verifique sua conexão e tente novamente.';

  @override
  String get authErrorRateLimited =>
      'Tentativas demais em pouco tempo. Para proteger as contas, pausamos novas tentativas por alguns minutos. Confira o endereço e a senha e tente de novo; um e-mail pedido pode levar até uma hora.';

  @override
  String get authErrorRateLimitedMail =>
      'Foram pedidos e-mails demais em pouco tempo. Para proteger as contas, pausamos novos pedidos por um tempo. Confira a caixa de entrada e o spam; você pode pedir um novo e-mail mais tarde, no máximo em uma hora.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirme seu e-mail antes de entrar.';

  @override
  String get authErrorRecoveryExpired =>
      'Este link de redefinição expirou ou já foi usado. Solicite um novo link.';

  @override
  String get authErrorSessionExpired => 'Sua sessão expirou. Entre novamente.';

  @override
  String get authErrorSessionEnded =>
      'Sua sessão foi encerrada. Seus registros continuam neste telefone. Entre na mesma conta para vê-los.';

  @override
  String get authErrorSessionChanged =>
      'Sua sessão mudou. Abra um novo link de redefinição para continuar.';

  @override
  String get authErrorUnavailable =>
      'Não foi possível concluir esta solicitação. Tente novamente.';

  @override
  String get authErrorCaptchaFailed =>
      'A verificação de segurança falhou. Tente novamente.';

  @override
  String get authCaptchaLabel => 'Verificação de segurança';

  @override
  String get authCheckEmailTitle => 'Confira seu e-mail';

  @override
  String authCheckEmailBody(Object email) {
    return 'Se $email puder ser usado para uma conta nova, um link de confirmação está a caminho. Abra-o para concluir a criação da sua conta. Já tem uma conta com este endereço? Entre ou redefina sua senha.';
  }

  @override
  String get authCheckEmailResend => 'Reenviar e-mail';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Reenviar em $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Se este endereço puder receber um link, ele está a caminho.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Primeiro confirme $email: abra o link do e-mail que enviamos. Se ele não chegou ou expirou, peça um novo abaixo.';
  }

  @override
  String get authCheckEmailChange => 'Usar outro endereço';

  @override
  String get authLinkWorking => 'Abrindo seu link…';

  @override
  String get authLinkSwitchTitle => 'Trocar de conta?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Você está conectado como $email. Este link abre a conta para a qual foi enviado e encerra sua sessão neste celular. Abra-o somente se você pediu este e-mail.';
  }

  @override
  String get authLinkSwitchConfirm => 'Abrir o link';

  @override
  String get authLinkConfirmedTitle => 'E-mail confirmado';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Você está conectado como $email.';
  }

  @override
  String get authLinkFailedTitle => 'Este link não funcionou';

  @override
  String get authLinkExpired =>
      'Ele expirou ou já foi usado. Se seu e-mail já está confirmado, basta entrar. Caso contrário, envie um novo e-mail para você.';

  @override
  String get authLinkDamaged =>
      'Ele está incompleto, danificado ou não é do LifeOS. Abra-o direto do nosso e-mail ou envie um novo para você.';

  @override
  String get authLinkSendConfirmation => 'Enviar novo e-mail de confirmação';

  @override
  String get authLinkSendReset => 'Enviar novo e-mail de redefinição';

  @override
  String authLinkSent(Object email) {
    return 'Se houver uma conta pendente para $email, um novo e-mail está a caminho.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'O login com conta não está disponível nesta versão. Seus dados ficam neste celular.';

  @override
  String get onb2HeroTitle => 'Uma IA que enxerga sua vida inteira.';

  @override
  String get onb2HeroTitleNoAi => 'Sua vida inteira, em um só lugar.';

  @override
  String get onb2HeroQuote =>
      'Registros locais. Entradas manuais funcionam offline.';

  @override
  String get onb2Proof1T => 'Registros locais';

  @override
  String get onb2Proof1D =>
      'Mantenha registros diários no dispositivo. A sincronização na nuvem é opcional.';

  @override
  String get onb2Proof2T => 'Sem conta';

  @override
  String get onb2Proof2D =>
      'Sem e-mail. Uso completo desde o primeiro segundo.';

  @override
  String get onb2Proof3T => 'IA com sua aprovação';

  @override
  String get onb2Proof3D =>
      'Quando a IA online estiver disponível, revise o texto exato e o provedor informado antes de enviar.';

  @override
  String get onb2Disclaimer =>
      'O LifeOS não é um app médico; não diagnostica nem trata. Os padrões mostrados são correlações, não causalidade.';

  @override
  String get onb2DisclaimerAck => 'Entendi';

  @override
  String get onb2Start => 'Começar';

  @override
  String get onboardingPhoneEnough =>
      'Não é necessário um smartwatch — o LifeOS funciona plenamente com os dados do celular e o que você registra manualmente.';

  @override
  String get onboardingAhaExampleTag => 'EXEMPLO DE ANÁLISE';

  @override
  String get onboardingAhaExampleInsight =>
      'Nas semanas em que seu sono fica abaixo de 6 horas, seus gastos aumentam 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'O LifeOS busca relações nos dados que você escolhe registrar. Este é um exemplo ilustrativo, não uma previsão; encontrar um padrão depende de dados sobrepostos suficientes e não é garantido.';

  @override
  String get onb2IntentTitle => 'O que você mais quer melhorar agora?';

  @override
  String get onb2IntentSub =>
      'Escolha uma opção — seu gêmeo começa por aqui. Você pode mudar depois.';

  @override
  String get onb2IntentSleep => 'Dormir melhor';

  @override
  String get onb2IntentSleepD => 'Ritmo + descanso';

  @override
  String get onb2IntentEnergy => 'Mais energia';

  @override
  String get onb2IntentEnergyD => 'Movimento + nutrição';

  @override
  String get onb2IntentMoney => 'Controle financeiro';

  @override
  String get onb2IntentMoneyD => 'Orçamento + economia';

  @override
  String get onb2IntentFocus => 'Foco e aprendizado';

  @override
  String get onb2IntentFocusD => 'Trabalho profundo';

  @override
  String get onb2IntentHabit => 'Constância nos hábitos';

  @override
  String get onb2IntentHabitD => 'Rotina + sequência';

  @override
  String get onb2IntentBalance => 'Equilíbrio geral';

  @override
  String get onb2IntentBalanceD => 'Um pouco de tudo';

  @override
  String get onb2SkipForNow => 'Pular por enquanto';

  @override
  String get onb2Continue => 'Continuar';

  @override
  String get onb2ContextTitle => 'Algumas perguntas leves.';

  @override
  String get onb2ContextSub =>
      'As informações mais detalhadas (medicamentos, biometria) ficam para depois — quando você usar o recurso pela primeira vez.';

  @override
  String get onb2BedtimeQ => 'A que horas você costuma se deitar?';

  @override
  String get onb2BedBefore22 => 'Antes das 22:00';

  @override
  String get onb2BedAfter01 => 'Depois da 01:00';

  @override
  String get onb2WakeQ => 'Meta para acordar?';

  @override
  String get onb2WakeVariable => 'varia';

  @override
  String get onb2SleepTargetLabel => 'Meta de sono';

  @override
  String get onb2SkipStep => 'Pular';

  @override
  String get onb2TwinForming => 'Seu gêmeo está tomando forma.';

  @override
  String get onb2TwinFormingSub =>
      'Criando um começo real a partir das suas escolhas.';

  @override
  String get onb2SeedRoutineSub => '3 passos · diariamente';

  @override
  String get onb2SeedTrackingT => 'Acompanhamento pronto';

  @override
  String get onb2SeedTrackingD => 'Adição rápida e registros manuais';

  @override
  String get onb2SeedInsightT => 'Meta da primeira análise';

  @override
  String get onb2SeedInsightD => 'Seu primeiro padrão com 14 dias de dados';

  @override
  String get onb2Ready => 'Pronto';

  @override
  String get onb2RoutineSleep => 'Desacelerar à noite';

  @override
  String get onb2RoutineEnergy => 'Rotina de energia matinal';

  @override
  String get onb2RoutineMoney => 'Registro noturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloco de foco profundo';

  @override
  String get onb2RoutineHabit => 'Rotina diária de referência';

  @override
  String get onb2RoutineBalance => 'Rotina de equilíbrio noturno';

  @override
  String get onb2FirstTouchTitle => 'Um toque para hoje.';

  @override
  String get onb2FirstTouchSub =>
      'Registre sua água — é aqui que seu gêmeo começa a aprender.';

  @override
  String get onb2WaterCup => 'Um copo de água';

  @override
  String get onb2WaterHint => 'Preencha ao beber · meta de 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'A quantidade selecionada é salva ao tocar em Continuar.';

  @override
  String get onb2WaterRecorded =>
      'Esta quantidade já foi registrada. Continuar não vai adicioná-la novamente.';

  @override
  String get onb2DoLater => 'Vou fazer depois';

  @override
  String get onb2NotifTitle => 'Quer um lembrete para sua rotina noturna?';

  @override
  String get onb2NotifSub =>
      'Na voz do seu mentor, no máximo 1 por dia. Desative quando quiser.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Sem spam. Um lembrete gentil, apenas no horário da sua rotina.';

  @override
  String get privacyHookPermissionMicro =>
      'Os lembretes são agendados no dispositivo — nenhuma informação sobre eles sai dele.';

  @override
  String get onb2NotifDecline => 'Agora não';

  @override
  String get onb2NotifAccept => 'Lembrar-me';

  @override
  String get onb2PaywallTitle => 'Um app para as três áreas?';

  @override
  String get onb2PaywallSub =>
      'Saúde, dinheiro e aprendizado em um só lugar. Comece com o plano Grátis e explore as opções Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · adição rápida · resumo semanal · 5 rotinas ativas';

  @override
  String get onb2ProFeatures =>
      'Mais rotinas · IA online opcional quando disponível, com aprovação do texto a cada solicitação · padrões entre áreas · resumos mensais';

  @override
  String get onb2ProFeaturesNoAi =>
      'Mais rotinas · padrões entre áreas · resumos mensais';

  @override
  String get onb2ContinueFree => 'Continuar com Grátis';

  @override
  String get onb2TryPro => 'Explorar Premium';

  @override
  String get todayNowKickerRoutine => 'AGORA · ROTINA';

  @override
  String get todayNowKickerBreak => 'AGORA · RESPIRE';

  @override
  String get todayNowKickerEvening => 'AGORA · FIM DO DIA';

  @override
  String get todayNowMoodSub => 'check-in do meio-dia · 10 segundos';

  @override
  String get todayNowEveningTitle => 'Conte seu dia em 5 minutos.';

  @override
  String get todayNowEveningSub => 'Z-Report · voz ou texto';

  @override
  String get todayNowStartZ => 'Iniciar Z-Report';

  @override
  String get todayNowTomorrow => 'Amanhã';

  @override
  String get todayNowComplete => 'Concluir';

  @override
  String get todayNowSnooze => 'Depois';

  @override
  String get todayNowAllDone =>
      'Tudo pronto por hoje — apenas acompanhe o pulso.';

  @override
  String get todayNowTodayTag => 'hoje';

  @override
  String get todaySectionPulse => 'Pulso das áreas';

  @override
  String get todayArchiveRow => 'Arquivo — dias anteriores';

  @override
  String get pw2Hero => 'Saúde, dinheiro e aprendizado — um só gêmeo.';

  @override
  String get pw2HeroSub =>
      'O plano gratuito continua disponível. O Premium adiciona recursos de análise e conexão.';

  @override
  String get pw2TableTitle => 'Comparação transparente';

  @override
  String get pw2RowDomains => 'Acompanhamento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Adição rápida';

  @override
  String get pw2RowWeekly => 'Resumo semanal';

  @override
  String get pw2RowRoutines => 'Rotinas ativas';

  @override
  String get pw2RowTrackers => 'Medições personalizadas';

  @override
  String get pw2RowAiJournal =>
      'Análise do diário com IA online opcional, quando disponível';

  @override
  String get pw2RowCross => 'Correlações entre áreas';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Resumo mensal';

  @override
  String get pw2RowVoiceZ => 'Z-Report por voz';

  @override
  String get pw2RowAnalytics => 'Análises avançadas';

  @override
  String get pw2RowExport => 'Exportação de dados';

  @override
  String get pw2TrialTitle => 'Teste de 14 dias · o que acontece e quando';

  @override
  String get pw2TrialNoSurprise => 'Sem surpresas. As datas são claras.';

  @override
  String get pw2TrialN1T => 'Hoje · acesso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · todos os recursos Pro';
  }

  @override
  String get pw2TrialN2T => 'Dia 12 · ainda grátis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · faltam 2 dias — cancele quando quiser na loja';
  }

  @override
  String get pw2TrialN3T => 'Dia 14 · começa a cobrança';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · a loja fará a cobrança se você não cancelar';
  }

  @override
  String get pw2TrialCta => 'Experimente grátis por 14 dias';

  @override
  String get pw2OfferConfirmationNote =>
      'Antes da confirmação, a loja mostra o preço, os termos de cobrança e qualquer oferta disponível para você.';

  @override
  String get pw2GoPro => 'Assinar Premium';

  @override
  String get pw2AlreadyPremium => 'Você já é Premium';

  @override
  String get restoreRefusedOtherAccount =>
      'Esta compra pertence a outra conta do LifeOS. Entre nessa conta para usá-la.';

  @override
  String get restoreRefusedSignIn =>
      'Entre na sua conta do LifeOS e restaure novamente.';

  @override
  String get restoreRefusedNotConfirmed =>
      'A loja não confirmou uma compra ativa para esta conta.';

  @override
  String get restoreRefusedUnreachable =>
      'Não foi possível verificar a compra agora. Nada mudou. Tente novamente mais tarde.';

  @override
  String get onb2PlusActive => 'Seu plano Plus está ativo';

  @override
  String get paywallPlusTitle => 'Você tem o plano Plus. Ele inclui:';

  @override
  String get paywallPlusOther =>
      'As outras funções fazem parte do Premium. Para mudar, cancele o Plus na sua loja. Quando ele terminar, você poderá iniciar o Premium aqui.';

  @override
  String get paywallManageSubscription => 'Gerenciar assinatura';

  @override
  String get pw2GoPlus => 'Assinar Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mês · renovação automática · cancele quando quiser';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/ano · renovação automática · cancele quando quiser';
  }

  @override
  String get pw2PeriodMonthly => 'Mensal';

  @override
  String get pw2PeriodYearly => 'Anual';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Economize $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'O teste grátis se aplica aos planos mensais — o plano anual começa imediatamente.';

  @override
  String get pw2NoTrialNote =>
      'Este produto não tem teste grátis — mas o plano Grátis é sempre completo e ilimitado. Experimente-o primeiro, se quiser.';

  @override
  String get pw2StoreFailMsg =>
      'Não foi possível acessar a loja. Os preços não carregaram — verifique sua conexão.';

  @override
  String get pw2CtaWaitsPrice => 'ativa quando o preço carregar';

  @override
  String get pw2FreeWorks =>
      'O plano Grátis funciona de forma completa, para sempre — mesmo se os preços não carregarem.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Seu plano não ativa a sincronização na nuvem. As conexões opcionais são gerenciadas separadamente nas configurações.';

  @override
  String get paywallFreeTierPromise =>
      'O plano gratuito nunca será retirado de você — o que é grátis hoje continua grátis.';

  @override
  String get twinStateEmpty =>
      'Estamos nos conhecendo. Vou melhorar à medida que você me alimentar.';

  @override
  String get twinStateSparse => 'Estou tomando forma — mais alguns dias.';

  @override
  String get twinStateRich =>
      'Agora conheço você bem. Quer perguntar alguma coisa?';

  @override
  String get twinStateDormant =>
      'Estou aqui, posso esperar. Volte quando estiver pronto.';

  @override
  String get twinLabel => 'SEU GÊMEO';

  @override
  String get healthConnectTitle => 'Conecte seus dados de saúde';

  @override
  String healthConnectBody(String source) {
    return 'Leia os passos, sono e treinos que você permitir de $source. Você controla o acesso nas configurações de saúde do dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Solicitação de acesso concluída';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Gerencie o acesso de leitura no Apple Health. O LifeOS não consegue verificar quais tipos de dados você permitiu.';

  @override
  String get healthConnectSyncNow => 'Sincronizar agora';

  @override
  String get healthConnectSyncing => 'Sincronizando…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps passos hoje';
  }

  @override
  String get healthConnectDenied =>
      'Permissão necessária — ative o acesso à saúde nas Configurações.';

  @override
  String get healthPhoneEnough =>
      'Sem dispositivo vestível? O LifeOS funciona plenamente só com seu celular.';

  @override
  String get privacyHook2 =>
      'Acompanhe saúde, hábitos e rotinas em um só lugar. O acesso à saúde e a sincronização na nuvem são opcionais; os recursos disponíveis dependem do dispositivo e das permissões.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Concluído automaticamente a partir dos seus dados de saúde';

  @override
  String get healthCoachEmpty =>
      'Seu coach começa a falar aqui conforme você registra dados.';

  @override
  String get healthReadinessEmptyHint =>
      'Conecte o Apple Health ou adicione um registro — sua pontuação de prontidão e suas métricas serão construídas aqui com seus dados reais.';

  @override
  String get healthEmptyToday =>
      'Nenhum registro hoje. Os registros do dia aparecerão aqui conforme você os adicionar.';

  @override
  String get healthEmptyWorkout => 'Ainda não há treinos registrados.';

  @override
  String get healthEmptyNutrition => 'Ainda não há refeições registradas.';

  @override
  String get healthEmptySleep => 'Ainda não há sono registrado.';

  @override
  String get healthEmptyMedication =>
      'Ainda não há medicamentos ou suplementos registrados.';

  @override
  String get healthEmptyBloodwork =>
      'Ainda não há exames de sangue registrados.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · G $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}min de sono';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Registrar um treino';

  @override
  String get healthHubWorkoutLogSub =>
      'Sessão de força ou cardio com duração e calorias';

  @override
  String get healthHubNutritionLogTitle => 'Registrar uma refeição';

  @override
  String get healthHubNutritionLogSub =>
      'Refeição com calorias e macros — nada é estimado';

  @override
  String get healthEmptyMeasurementHistory =>
      'Ainda não há medições registradas.';

  @override
  String get healthEmptyLogCta => 'Adicionar registro';

  @override
  String get chronicTitle => 'Acompanhamento de condições crônicas';

  @override
  String get chronicIntro =>
      'Para quem acompanha medicamentos, medições ou exames de sangue regularmente — tudo em um só lugar.';

  @override
  String chronicMedsCount(String count) {
    return 'Medicamentos ativos: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Ainda não há medicamentos ativos. Toque para adicionar um.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Última medição: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Ainda não há medições registradas. Toque para adicionar uma.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count painel(is) registrado(s) · último: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Ainda não há exames de sangue registrados. Toque para adicionar seu primeiro painel.';

  @override
  String get healthChronicRowTitle => 'Acompanhamento de condições crônicas';

  @override
  String get healthChronicRowSub =>
      'Acompanhe medicamentos, medições e exames de sangue em um só lugar';

  @override
  String get educationMentorEmpty =>
      'Seu mentor começa a falar aqui conforme você registra seus estudos.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Seu total semanal e o detalhamento diário serão construídos aqui conforme você registrar tempo de estudo.';

  @override
  String get educationEmptyToday => 'Nenhum estudo registrado hoje.';

  @override
  String get educationEmptyCourses => 'Você ainda não adicionou cursos.';

  @override
  String get educationEmptyBooks => 'Você ainda não adicionou livros.';

  @override
  String get educationEmptyPomodoro => 'Ainda não há sessões de Pomodoro.';

  @override
  String get educationEmptyPlan => 'Ainda não há plano semanal.';

  @override
  String get educationEmptyReview =>
      'Uma revisão precisa de pelo menos alguns dias de dados de estudo.';

  @override
  String get educationEmptyAddCta => 'Adicionar tarefa / modelo';

  @override
  String get miscVehicleEmpty =>
      'Você ainda não adicionou um veículo. Adicione um para acompanhar combustível, revisões e custos em um só lugar.';

  @override
  String get miscVehicleEmptyCta => 'Adicionar veículo';

  @override
  String get healthBloodworkEmpty =>
      'Ainda não há exames de sangue adicionados. Ao inserir resultados de painéis, seus marcadores, intervalos de referência e tendências aparecerão aqui.';

  @override
  String get healthVitalsEmptyMessage =>
      'Seus sinais vitais aparecerão aqui ao conectar o Apple Health ou Health Connect, ou conforme você registrar dados.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Ainda não há medidas corporais. Após a primeira medição, suas tendências de peso, cintura, gordura corporal e músculo aparecerão aqui.';

  @override
  String get weeklyEssenceEmpty =>
      'Ainda não há dados suficientes para seu resumo semanal. Conforme você acompanhar humor, foco e hábitos, a essência desta semana aparecerá aqui.';

  @override
  String get weeklyReflectionEmpty =>
      'Ainda não há reflexão. Quando houver registros suficientes no diário, um resumo semanal aparecerá aqui.';

  @override
  String get mealBreakfast => 'Café da manhã';

  @override
  String get mealLunch => 'Almoço';

  @override
  String get mealDinner => 'Jantar';

  @override
  String get mealSnack => 'Lanche';

  @override
  String get mealPreWorkout => 'Pré-treino';

  @override
  String get mealPostWorkout => 'Pós-treino';

  @override
  String get healthLogWorkoutTitle => 'Registrar treino';

  @override
  String get healthLogCardioTitle => 'Registrar cardio';

  @override
  String get healthLogMealTitle => 'Registrar refeição';

  @override
  String get healthLogVitalTitle => 'Registrar medição';

  @override
  String get healthLogSheetSubtitle =>
      'Só o que você inserir será salvo — nada é estimado.';

  @override
  String get healthFieldName => 'Nome (opcional)';

  @override
  String get healthFieldDurationMin => 'Duração (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calorias (kcal)';

  @override
  String get healthFieldActivityName => 'Atividade';

  @override
  String get healthFieldDistanceKm => 'Distância (km, opcional)';

  @override
  String get healthFieldProteinG => 'Proteína (g)';

  @override
  String get healthFieldCarbsG => 'Carboidratos (g)';

  @override
  String get healthFieldFatG => 'Gordura (g)';

  @override
  String get healthFieldValue => 'Valor';

  @override
  String get healthLogSave => 'Salvar';

  @override
  String get healthLogPositiveNumber => 'Insira um número maior que 0';

  @override
  String get healthLogSavedSnack => 'Salvo';

  @override
  String get healthLogFailedSnack =>
      'Não foi possível salvar — nada foi gravado, tente novamente.';

  @override
  String get commonNotSavedSnack =>
      'Não foi possível aplicar — nada mudou. Tente novamente.';

  @override
  String get healthVitalRestingHr => 'Frequência cardíaca em repouso';

  @override
  String get healthVitalSystolic => 'Sistólica';

  @override
  String get healthVitalDiastolic => 'Diastólica';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilidade';

  @override
  String get healthTrainingTypeOther => 'Outro';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sessões · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Todas as medições';

  @override
  String healthBodyCompLatest(String date) {
    return 'Mais recente: $date';
  }

  @override
  String get healthStatWaist => 'Cintura';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refeições',
      one: '1 refeição',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Semana anterior';

  @override
  String get weeklyNextWeek => 'Próxima semana';

  @override
  String get weeklyMetricSleep => 'Média de sono';

  @override
  String get weeklyMetricWater => 'Água';

  @override
  String get weeklyMetricFocus => 'Tempo de foco';

  @override
  String get monthlySummarySection => 'RESUMO DO MÊS';

  @override
  String get weeklyMetricHabits => 'Hábitos';

  @override
  String weeklyValueCompletions(int count) {
    return '$count conclusões';
  }

  @override
  String get weeklyMetricRoutines => 'Conclusão de rotinas';

  @override
  String get weeklyMetricAlignment => 'Alinhamento';

  @override
  String get weeklyMetricJournal => 'Registros do diário';

  @override
  String weeklyValueHours(String hours) {
    return '$hours h';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters L';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '$pct%';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'Das notas entre $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'O simulador de liberdade usa seus dados reais de patrimônio líquido e economia. Adicione seus ativos e sua economia mensal em Finanças para ver aqui quando atingirá a liberdade financeira.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Ainda não há marcos. Edite este projeto para adicionar suas metas.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Ainda não há recursos. Adicione recursos como orçamento e tempo para este projeto.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Prazo: $date';
  }

  @override
  String get alignSuggestPushTask => 'Avance em uma tarefa essencial.';

  @override
  String get alignSuggestFixPhysical => 'Ajuste sua rotina física.';

  @override
  String get alignSuggestControlSpending => 'Controle seus gastos.';

  @override
  String get alignSuggestLogGoals =>
      'Registre algo pelas suas metas de longo prazo.';

  @override
  String get alignSuggestImproveSleep => 'Melhore a qualidade do seu sono.';

  @override
  String get alignSuggestSolidDiscipline => 'Boa disciplina hoje.';

  @override
  String get alignSuggestStartLogging =>
      'Registre uma coisa hoje — sua pontuação começa com o que você realmente registra.';

  @override
  String get alignNoDataYet => 'ainda não há dados';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — fora do rumo · 10 — totalmente alinhado · hoje $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hipertensão';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Condição cardíaca';

  @override
  String get profileChronicThyroid => 'Tireoide';

  @override
  String get profileChronicOther => 'Outro';

  @override
  String get profileFieldSelectPlaceholder => 'Selecionar...';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupLoadingTitle => 'Carregando';

  @override
  String get backupLoadingMessage => 'Preparando ferramentas de backup...';

  @override
  String get backupToolsUnavailable => 'Ferramentas de backup indisponíveis';

  @override
  String get backupSectionBackup => 'Backup';

  @override
  String get backupPartialScopeNotice =>
      'Inclui apenas categorias, registros e planos de medições, registros do diário e registros de exclusão. Bancos de dados dos módulos e outros dados do app não estão incluídos. Este não é um backup completo do LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'O arquivo JSON exportado não é criptografado. Ele é salvo dentro do LifeOS neste dispositivo; esta tela não compartilha arquivos nem os transfere para o iCloud ou Google Drive. Desinstalar o app ou perder o dispositivo pode remover esta cópia.';

  @override
  String get backupExportToFile => 'Exportar backup para arquivo';

  @override
  String backupExportedTo(String path) {
    return 'Exportado para $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Última exportação: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exportado em: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreMode => 'Modo de restauração';

  @override
  String get backupModeReplace => 'Substituir';

  @override
  String get backupFilePickerUnsupported =>
      'Seletor de arquivos ainda não compatível';

  @override
  String get backupChooseFile => 'Escolher arquivo de backup';

  @override
  String get backupPasteFilePath => 'Colar caminho do arquivo';

  @override
  String get backupLoadPreview => 'Carregar prévia';

  @override
  String get backupReplaceWarning =>
      'Substituir sobrescreverá os dados locais.';

  @override
  String get backupRestoreButton => 'Restaurar backup';

  @override
  String get backupPreviewTitle => 'Prévia';

  @override
  String backupPreviewSchema(String version) {
    return 'Esquema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exportado em: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categorias: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Registros: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planos: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Registros do diário: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Inválidos ignorados: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Restaurar backup?';

  @override
  String get backupRestoreDialogBody =>
      'Isso substituirá os dados locais. Verifique se você tem um backup seguro.';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreConfirm => 'Restaurar';

  @override
  String get backupRestoreCompleted => 'Restauração concluída';

  @override
  String get privacyTitle => 'Privacidade e dados';

  @override
  String get privacyYourDataTitle => 'Seus dados';

  @override
  String get privacyYourDataBody1 =>
      'O LifeOS armazena seus dados principalmente no dispositivo.';

  @override
  String get privacyYourDataBody2 =>
      'Registros, categorias, planos e notas são salvos localmente no armazenamento do app.';

  @override
  String get privacyYourDataBody3 =>
      'A sincronização opcional, a IA online, as fontes externas de dados e os relatórios de falhas podem enviar dados aos respectivos provedores conforme suas próprias configurações ou aprovações.';

  @override
  String get privacySyncTitle => 'Sincronização (opcional)';

  @override
  String get privacySyncBody1 =>
      'Se você ativar a sincronização na nuvem em uma conta conectada, as medições e registros compatíveis serão copiados para essa conta.';

  @override
  String get privacySyncBody2 =>
      'A sincronização não é um backup completo. Atualizações ou exclusões podem substituir registros entre dispositivos.';

  @override
  String get privacySyncBody3 =>
      'Você pode usar o LifeOS sem ativar a sincronização.';

  @override
  String get privacyBackupTitle => 'Backup e exportação';

  @override
  String get privacyBackupBody1 =>
      'As ferramentas de backup exportam os dados compatíveis mostrados na tela de backup.';

  @override
  String get privacyBackupBody2 =>
      'A tela de backup mostra o escopo e o local do arquivo salvo. Os arquivos exportados são separados da sincronização na nuvem.';

  @override
  String get privacyBackupBody3 =>
      'Os arquivos exportados podem conter informações sensíveis.';

  @override
  String get privacyLogsTitle => 'Logs e diagnóstico';

  @override
  String get privacyLogsBody1 =>
      'O LifeOS mantém logs técnicos no dispositivo para ajudar a diagnosticar problemas.';

  @override
  String get privacyLogsBody2 =>
      'O detalhamento dos logs locais e o envio de relatórios de falhas são configurações separadas.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Logs de diagnóstico';

  @override
  String get privacyVerbosityQuiet => 'Discreto';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Detalhado';

  @override
  String get privacyVerbosityHelp =>
      'O modo Discreto registra apenas avisos e erros. O modo Detalhado adiciona mais informações para o suporte.';

  @override
  String get privacyCrashReportsTitle => 'Relatórios de falhas';

  @override
  String get privacyCrashReportsBody =>
      'Os relatórios de falhas ficam desativados até você ativá-los explicitamente. Os campos de usuário e e-mail são removidos antes do envio; o contexto técnico do erro pode permanecer. Você pode desativá-los novamente.';

  @override
  String get privacyCrashReportsToggle =>
      'Enviar relatórios de falhas opcionais';

  @override
  String get privacyControlTitle => 'Seu controle';

  @override
  String get privacyControlBody1 => 'Exclua ou arquive dados quando quiser';

  @override
  String get privacyControlBody2 => 'Exporte ou restaure seus dados';

  @override
  String get privacyControlBody3 => 'Desative a sincronização';

  @override
  String get privacyControlBody4 => 'Limpe os logs';

  @override
  String get privacyPolicyTitle => 'Política de Privacidade';

  @override
  String get privacyPolicyButton => 'Ver política de privacidade';

  @override
  String get healthConnectAppleHealthDescription =>
      'Conecte ao Apple Health para sincronização automática de dados';

  @override
  String get healthConnectHealthConnectDescription =>
      'Conecte ao Google Health Connect para sincronização automática de dados';

  @override
  String healthConnectLastSync(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Permissões de dados';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permissão negada para $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Resolução de conflitos de dados';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Quando existem dados manuais e automáticos para a mesma métrica:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferir automáticos (padrão)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Usa dados de dispositivos vestíveis/APIs. Os registros manuais são mantidos como referência.';

  @override
  String get healthConnectPreferManualLabel => 'Preferir manuais';

  @override
  String get healthConnectPreferManualDescription =>
      'Os registros manuais prevalecem sobre os dados automáticos quando ambos existem.';

  @override
  String get healthConnectMetricSteps => 'Passos';

  @override
  String get healthConnectMetricWorkouts => 'Treinos';

  @override
  String get healthConnectMetricActiveMinutes => 'Minutos ativos';

  @override
  String get healthConnectMetricSleepDuration => 'Duração do sono';

  @override
  String get healthConnectMetricSleepStages => 'Fases do sono';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Frequência cardíaca em repouso';

  @override
  String get healthConnectMetricHrv => 'VFC (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Pressão arterial';

  @override
  String get quickAddTitle => 'Adição rápida';

  @override
  String quickAddDateLabel(String date) {
    return 'Data: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Nenhuma categoria fixada';

  @override
  String get quickAddEmptyMessage =>
      'Fixe categorias para usar a Adição rápida.';

  @override
  String get quickAddAddAllFilled => 'Adicionar todos os preenchidos';

  @override
  String get quickAddNothingToAdd => 'Nada para adicionar';

  @override
  String quickAddAddedEntries(int count) {
    return '$count registros adicionados';
  }

  @override
  String get quickAddInvalidNumber => 'Número inválido';

  @override
  String get quickAddNoteTooltip => 'Nota';

  @override
  String get quickAddDone => 'Concluído';

  @override
  String get quickAddTextLabel => 'Texto';

  @override
  String get quickAddValueLabel => 'Valor';

  @override
  String get quickAddNoteLabel => 'Nota';

  @override
  String quickAddAddedSingle(String title) {
    return 'Adicionado: $title';
  }

  @override
  String get quickAddAddButton => 'Adicionar';

  @override
  String get quickAddUndo => 'DESFAZER';

  @override
  String get quickAddUndone => 'Desfeito';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Conforme você registrar mais estudos, seu mentor começará a oferecer sugestões pessoais com base nesses dados.';

  @override
  String get healthScoreEmptyMessage =>
      'Sua pontuação de prontidão é calculada com seus dados reais de saúde. Conecte o Apple Health ou registre sono/atividade/VFC — sua pontuação aparecerá aqui.';

  @override
  String get healthScoreEmptyCta => 'Conectar dados de saúde';

  @override
  String get financeDeleteConfirmTitle => 'Excluir?';

  @override
  String get financeDeleteConfirmBody =>
      'Tem certeza de que deseja excluir este item? Isso não pode ser desfeito.';

  @override
  String get financeDeleteCancel => 'Cancelar';

  @override
  String get financeDeleteConfirm => 'Excluir';

  @override
  String get healthStressHistoryEmpty => 'Ainda não há registros de estresse';

  @override
  String get healthTrainingEmpty =>
      'Ainda não há programas de treino. Adicione o primeiro para começar.';

  @override
  String get healthTrainingNewProgram => 'Novo programa';

  @override
  String get healthTrainingEditProgram => 'Editar programa';

  @override
  String get healthTrainingProgramName => 'Nome do programa';

  @override
  String get healthTrainingTypeStrength => 'Força';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Alongamento';

  @override
  String get healthTrainingTypeSport => 'Esporte';

  @override
  String get healthTrainingWeeklyFrequency => 'Frequência semanal';

  @override
  String get healthTrainingDurationMin => 'Duração (min)';

  @override
  String get healthTrainingIntensityLow => 'Baixo';

  @override
  String get healthTrainingIntensityModerate => 'Moderado';

  @override
  String get healthTrainingIntensityHigh => 'Alto';

  @override
  String get healthTrainingNotes => 'Notas';

  @override
  String get healthTrainingActive => 'Ativo';

  @override
  String get healthTrainingCancel => 'Cancelar';

  @override
  String get healthTrainingSave => 'Salvar';

  @override
  String get healthTrainingUnnamed => 'Sem nome';

  @override
  String get healthTrainingPerWeekShort => 'x/semana';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Ainda não há planos alimentares. Adicione o primeiro para começar.';

  @override
  String get healthNutritionAddPlan => 'Adicionar plano';

  @override
  String get healthNutritionNewPlan => 'Novo plano';

  @override
  String get healthNutritionEditPlan => 'Editar plano';

  @override
  String get healthNutritionPlanName => 'Nome do plano';

  @override
  String get healthNutritionTypeDaily => 'Diário';

  @override
  String get healthNutritionTypeWeekly => 'Semanal';

  @override
  String get healthNutritionTargetCalories => 'Meta de calorias';

  @override
  String get healthNutritionProteinG => 'Proteína (g)';

  @override
  String get healthNutritionCarbsG => 'Carboidratos (g)';

  @override
  String get healthNutritionFatsG => 'Gorduras (g)';

  @override
  String get healthNutritionMealsPerDay => 'Refeições por dia';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count refeições';
  }

  @override
  String get healthNutritionNotes => 'Notas';

  @override
  String get healthNutritionActive => 'Ativo';

  @override
  String get healthNutritionCancel => 'Cancelar';

  @override
  String get healthNutritionSave => 'Salvar';

  @override
  String get healthNutritionUnnamed => 'Sem nome';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Ainda não há medicamentos ou suplementos. Adicione o primeiro para começar.';

  @override
  String get healthMedsAddItem => 'Adicionar medicamento / suplemento';

  @override
  String get healthMedsNewItem => 'Novo item';

  @override
  String get healthMedsEditItem => 'Editar item';

  @override
  String get healthMedsName => 'Nome';

  @override
  String get healthMedsTypeMedication => 'Medicação';

  @override
  String get healthMedsTypeSupplement => 'Suplemento';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Diário';

  @override
  String get healthMedsFrequencyWeekly => 'Semanal';

  @override
  String get healthMedsNotes => 'Notas';

  @override
  String get healthMedsActive => 'Ativo';

  @override
  String get healthMedsCancel => 'Cancelar';

  @override
  String get healthMedsSave => 'Salvar';

  @override
  String get healthMedsUnnamed => 'Sem nome';

  @override
  String get healthRoutineEmpty =>
      'Ainda não há rotinas. Adicione a primeira para começar.';

  @override
  String get healthRoutineAddRoutine => 'Adicionar rotina';

  @override
  String get healthRoutineNewRoutine => 'Nova rotina';

  @override
  String get healthRoutineEditRoutine => 'Editar rotina';

  @override
  String get healthRoutineName => 'Nome da rotina';

  @override
  String get healthRoutineTypeDaily => 'Diário';

  @override
  String get healthRoutineTypeWeekly => 'Semanal';

  @override
  String get healthRoutineCategoryHealth => 'Saúde';

  @override
  String get healthRoutineCategoryMindset => 'Mentalidade';

  @override
  String get healthRoutineCategoryMobility => 'Mobilidade';

  @override
  String get healthRoutineCategoryRecovery => 'Recuperação';

  @override
  String get healthRoutineNotes => 'Notas';

  @override
  String get healthRoutineReminder => 'Lembrete';

  @override
  String get healthRoutineActive => 'Ativo';

  @override
  String get healthRoutineCancel => 'Cancelar';

  @override
  String get healthRoutineSave => 'Salvar';

  @override
  String get healthRoutineUnnamed => 'Sem nome';

  @override
  String get healthRecoveryScreenTitle => 'Central de recuperação';

  @override
  String get healthRecoveryLogTooltip => 'Registrar dados de sono';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Pontuação de sono baseada nas recomendações da AASM. A VFC e a FC em repouso usam tendências pessoais de referência, não limites universais.';

  @override
  String get healthRecoveryEmpty =>
      'Ainda não há dados de recuperação. Registre sono, VFC ou frequência cardíaca para ver suas análises de recuperação.';

  @override
  String get healthRecoveryEmptyCta => 'Registrar dados de sono';

  @override
  String get healthRecoverySleepError => 'Erro ao carregar dados de sono';

  @override
  String get healthRecoverySleepDurationTitle => 'Duração do sono';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Média de 7 dias: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Atende à AASM';

  @override
  String get healthRecoveryBelowAasm => 'Abaixo da AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Déficit de sono (7 dias)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours horas abaixo da meta AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Referência de VFC (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Referência pessoal de 21 dias. Nenhum limite universal aplicado.';

  @override
  String get healthRecoveryRhrTitle =>
      'Referência de frequência cardíaca em repouso';

  @override
  String get healthRecoveryRhrNote =>
      'FC de repouso acima da referência pessoal pode indicar recuperação incompleta.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Atual: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Referência: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Pontuação de prontidão';

  @override
  String get healthStressScreenTitle => 'Estresse e mente';

  @override
  String get healthStressLogTooltip => 'Registrar dados de estresse';

  @override
  String get healthStressPss10Title =>
      'Questionário de estresse percebido PSS-10';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Pontuação mais recente: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Concluída em: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'O PSS-10 mede o estresse percebido relatado pela própria pessoa. Não fornece diagnóstico nem pontos de corte para a pontuação.';

  @override
  String get healthStressDailyLogTitle => 'Registro diário de estresse';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Nesta semana: $count registros, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Registro diário rápido (0-10). Usado quando o PSS-10 está indisponível.';

  @override
  String get healthStressLogToday => 'Registrar estresse de hoje';

  @override
  String get healthStressBreathworkTitle => 'Respiração e meditação';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sessões nesta semana';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modificador comportamental: adiciona até +5 à pontuação de estresse (limite)';

  @override
  String get healthStressMoodTitle => 'Humor e cognição';

  @override
  String get healthStressMoodEmpty =>
      'Nenhum registro de humor neste período. Registre seu humor na tela Hoje.';

  @override
  String get healthStressMoodSummaryTitle => 'Resumo do humor';

  @override
  String healthStressMoodCount(int count) {
    return '$count registros de humor neste período';
  }

  @override
  String get healthStressCorrelationTitle => 'Análises de correlação';

  @override
  String get healthStressCorrelationEmpty =>
      'Correlações entre estresse, sono e VFC aparecerão aqui quando houver dados suficientes.';

  @override
  String get healthStressCorrelationNote =>
      'Correlação não implica causalidade. Estes são apenas padrões observacionais.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Esta pontuação reflete seu estresse percebido no último mês. Não é um diagnóstico clínico. Se você estiver enfrentando estresse significativo, considere conversar com um profissional de saúde.';

  @override
  String get healthPss10Reference =>
      'Referência: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nunca';

  @override
  String get healthPss10OptionAlmostNever => 'Quase nunca';

  @override
  String get healthPss10OptionSometimes => 'Às vezes';

  @override
  String get healthPss10OptionFairlyOften => 'Com certa frequência';

  @override
  String get healthPss10OptionVeryOften => 'Com muita frequência';

  @override
  String get healthPss10Question1 =>
      'No último mês, com que frequência você ficou chateado por algo que aconteceu inesperadamente?';

  @override
  String get healthPss10Question2 =>
      'No último mês, com que frequência você sentiu que não conseguia controlar as coisas importantes da sua vida?';

  @override
  String get healthPss10Question3 =>
      'No último mês, com que frequência você se sentiu nervoso e estressado?';

  @override
  String get healthPss10Question4 =>
      'No último mês, com que frequência você se sentiu confiante na sua capacidade de lidar com seus problemas pessoais?';

  @override
  String get healthPss10Question5 =>
      'No último mês, com que frequência você sentiu que as coisas estavam dando certo para você?';

  @override
  String get healthPss10Question6 =>
      'No último mês, com que frequência você percebeu que não conseguia dar conta de tudo o que tinha de fazer?';

  @override
  String get healthPss10Question7 =>
      'No último mês, com que frequência você conseguiu controlar as irritações da sua vida?';

  @override
  String get healthPss10Question8 =>
      'No último mês, com que frequência você sentiu que estava no controle das coisas?';

  @override
  String get healthPss10Question9 =>
      'No último mês, com que frequência você ficou irritado por coisas que estavam fora do seu controle?';

  @override
  String get healthPss10Question10 =>
      'No último mês, com que frequência você sentiu que as dificuldades se acumulavam tanto que não conseguia superá-las?';

  @override
  String get healthTimelinePreventiveTitle => 'Exames preventivos';

  @override
  String get healthTimelineDueOverdue => 'No prazo / Atrasados';

  @override
  String get healthTimelineUpcoming => 'Próximos';

  @override
  String get healthTimelineHistory => 'Histórico';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Lembretes gerais de conscientização sobre saúde. Consulte seu profissional de saúde para recomendações personalizadas.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matriz de correlação';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'A análise precisa de pelo menos algumas semanas de dados';

  @override
  String get healthAnalyticsPerformanceTitle => 'Análise de desempenho';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Nenhum problema de desempenho detectado';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Detecção de deficiências';

  @override
  String get healthAnalyticsNoDeficiencies => 'Nenhuma deficiência detectada';

  @override
  String get healthAnalyticsInjuryTitle => 'Previsão de lesões';

  @override
  String get healthAnalyticsLoadError => 'Não foi possível carregar os dados';

  @override
  String get healthFitnessLoadError => 'Não foi possível carregar os dados';

  @override
  String get educationAnalyticsEmpty =>
      'Ainda não há atividade de estudo. Suas análises aparecerão aqui após adicionar matérias e registrar sessões.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Nenhum estudo registrado neste período.';

  @override
  String get educationAnalyticsError =>
      'Não foi possível carregar as análises.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'dias';

  @override
  String get trackersTitle => 'Medições';

  @override
  String get trackersAddTooltip => 'Adicionar medição';

  @override
  String get trackersSegmentActive => 'Ativo';

  @override
  String get trackersSegmentArchived => 'Arquivados';

  @override
  String get trackersEmptyActive => 'Ainda não há medições.';

  @override
  String get trackersEmptyArchived => 'Nenhuma medição arquivada.';

  @override
  String get trackersMenuEdit => 'Editar';

  @override
  String get trackersMenuPin => 'Fixar';

  @override
  String get trackersMenuUnpin => 'Desafixar';

  @override
  String get trackersMenuMoveUp => 'Mover fixado para cima';

  @override
  String get trackersMenuMoveDown => 'Mover fixado para baixo';

  @override
  String get trackersMenuArchive => 'Arquivo';

  @override
  String get trackersMenuUnarchive => 'Desarquivar';

  @override
  String get trackersMaxPinned => 'Máximo de 6 fixados';

  @override
  String get trackersInvalidTarget => 'Valor da meta inválido';

  @override
  String get trackersSheetNewTitle => 'Nova medição';

  @override
  String get trackersSheetEditTitle => 'Editar medição';

  @override
  String get trackersFieldTitle => 'Título';

  @override
  String get trackersFieldValueType => 'Tipo de valor';

  @override
  String get trackersFieldUnit => 'Unidade (opcional)';

  @override
  String get trackersFieldEnableTarget => 'Ativar meta';

  @override
  String get trackersFieldTargetValue => 'Valor da meta';

  @override
  String get trackersFieldTargetDirection => 'Direção da meta';

  @override
  String get trackersFieldAggregation => 'Agregação';

  @override
  String get trackersFieldScaleMin => 'Mínimo da escala';

  @override
  String get trackersFieldScaleMax => 'Máximo da escala';

  @override
  String get trackersFieldIcon => 'Ícone';

  @override
  String get trackersFieldColor => 'Cor';

  @override
  String get trackersDirectionAtLeast => 'Pelo menos';

  @override
  String get trackersDirectionAtMost => 'No máximo';

  @override
  String get trackersDirectionExact => 'Exato';

  @override
  String get trackersAggregationSum => 'Soma';

  @override
  String get trackersAggregationAverage => 'Média';

  @override
  String get trackersAggregationLast => 'Último';

  @override
  String get trackersButtonCancel => 'Cancelar';

  @override
  String get trackersButtonSave => 'Salvar';

  @override
  String get trackersTypeBoolean => 'Booleano';

  @override
  String get trackersTypeText => 'Texto';

  @override
  String get trackersTypeScale => 'Escala';

  @override
  String get trackersTypeNumeric => 'Numérico';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get trackersIconFitness => 'Condicionamento';

  @override
  String get trackersIconFood => 'Alimentação';

  @override
  String get trackersIconMoney => 'Dinheiro';

  @override
  String get trackersIconRead => 'Ler';

  @override
  String get trackersIconMood => 'Humor';

  @override
  String get trackersIconWater => 'Água';

  @override
  String get trackersIconSleep => 'Sono';

  @override
  String get trackersIconCheck => 'Marcação';

  @override
  String get trackersIconStar => 'Estrela';

  @override
  String get trackersColorDefault => 'Padrão';

  @override
  String get trackersColorBlue => 'Azul';

  @override
  String get trackersColorGreen => 'Verde';

  @override
  String get trackersColorOrange => 'Laranja';

  @override
  String get trackersColorPurple => 'Roxo';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Vermelho';

  @override
  String get trackersColorTeal => 'Verde-azulado';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Registros excluídos';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Nenhum registro excluído para restaurar.';

  @override
  String get trackerDetailRestoreEntry => 'Restaurar';

  @override
  String get trackerDetailRestoreExplanation =>
      'A restauração devolve o mesmo valor, data e nota a esta medição.';

  @override
  String get trackerDetailTitle => 'Medição';

  @override
  String get trackerDetailNotFound => 'Medição não encontrada';

  @override
  String get trackerDetailAddEntryTooltip => 'Adicionar registro';

  @override
  String get trackerDetailEmptyEntries => 'Ainda não há registros.';

  @override
  String get trackerDetailMenuEdit => 'Editar';

  @override
  String get trackerDetailMenuDelete => 'Excluir';

  @override
  String get trackerDetailDeleteDialogTitle => 'Excluir registro?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Isso removerá o registro da sua medição.';

  @override
  String get trackerDetailButtonCancel => 'Cancelar';

  @override
  String get trackerDetailButtonDelete => 'Excluir';

  @override
  String get trackerDetailButtonSave => 'Salvar';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Novo registro';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Editar registro';

  @override
  String get trackerDetailPickDate => 'Escolher data';

  @override
  String get trackerDetailPickTime => 'Escolher horário';

  @override
  String get trackerDetailEntryDone => 'Concluído';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Valor ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Texto';

  @override
  String get trackerDetailEntryFieldValue => 'Valor';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Valor ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Nota (opcional)';

  @override
  String get trackerDetailValueDone => 'Concluído';

  @override
  String get trackerDetailValueNotDone => 'Não feito';

  @override
  String get trackerDetailValueText => 'Texto';

  @override
  String get trackerDetailTypeBoolean => 'Booleano';

  @override
  String get trackerDetailTypeText => 'Texto';

  @override
  String get trackerDetailTypeScale => 'Escala';

  @override
  String get trackerDetailTypeNumeric => 'Numérico';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get archiveTitle => 'Central de arquivo';

  @override
  String get archiveActionCancel => 'Cancelar';

  @override
  String get archiveActionSelect => 'Selecionar';

  @override
  String get archiveSearchLabel => 'Buscar categorias arquivadas';

  @override
  String get archiveEmptyTitle => 'Nenhuma categoria arquivada';

  @override
  String get archiveEmptyMessage => 'As categorias arquivadas aparecerão aqui.';

  @override
  String archiveArchivedOn(String date) {
    return 'Arquivada em $date';
  }

  @override
  String get archiveMenuUnarchive => 'Desarquivar';

  @override
  String get archiveMenuDeletePermanently => 'Excluir permanentemente';

  @override
  String archiveSelectedCount(int count) {
    return 'Selecionados: $count';
  }

  @override
  String get archiveBulkDelete => 'Excluir';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Desarquivar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Desarquivar \"$title\"?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Desarquivar categorias selecionadas?';

  @override
  String get archiveDialogCancel => 'Cancelar';

  @override
  String get archiveDialogUnarchive => 'Desarquivar';

  @override
  String get archiveDialogDeletePermanently => 'Excluir permanentemente';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Excluir \"$title\" permanentemente?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Esta ação não pode ser desfeita. Esta medição, seus registros e planos serão excluídos. A exclusão na nuvem exige conexão e permanecerá pendente até ser confirmada.';

  @override
  String archiveDeleteManyTitle(int count) {
    return 'Excluir $count categorias permanentemente?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Esta ação não pode ser desfeita. Estas medições, seus registros e planos serão excluídos. A exclusão na nuvem exige conexão e permanecerá pendente até ser confirmada.';

  @override
  String get archiveRemotePending =>
      'A exclusão na nuvem ainda não foi confirmada. Conecte-se à internet e tente novamente.';

  @override
  String get archiveDeletedLocally =>
      'Excluído deste dispositivo. A exclusão na nuvem está pendente.';

  @override
  String get archiveRemoteConfirmed => 'Exclusão na nuvem confirmada.';

  @override
  String get archiveSelectionChanged =>
      'O arquivo mudou. Revise sua seleção e tente novamente.';

  @override
  String get archiveSnackRestored => 'Restaurado';

  @override
  String get archiveSnackDeleted => 'Excluído permanentemente';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categorias excluídas permanentemente';
  }

  @override
  String get archiveDateToday => 'hoje';

  @override
  String get archiveDateYesterday => 'ontem';

  @override
  String archiveDateDaysAgo(int count) {
    return 'há $count dias';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'em $day/$month/$year';
  }

  @override
  String get exportTitle => 'Exportar';

  @override
  String get exportSectionFormat => 'Formato';

  @override
  String get exportSectionCategory => 'Categoria';

  @override
  String get exportSectionDateRange => 'Intervalo de datas';

  @override
  String get exportSectionPreview => 'Prévia';

  @override
  String get exportAllCategories => 'Todas as categorias';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (arquivada)';
  }

  @override
  String get exportFieldCategory => 'Categoria';

  @override
  String get exportIncludeArchived => 'Incluir categorias arquivadas';

  @override
  String get exportRangeCustom => 'Personalizado';

  @override
  String exportPreviewWillExport(int count) {
    return 'Serão exportados: $count registros';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Inválidos ignorados: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Período: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Categoria: $label';
  }

  @override
  String get exportButtonExport => 'Exportar para arquivo';

  @override
  String get exportButtonExporting => 'Exportando...';

  @override
  String get exportLastPathTitle => 'Caminho da última exportação';

  @override
  String get exportCopyPath => 'Copiar caminho';

  @override
  String get exportSnackPathCopied => 'Caminho copiado';

  @override
  String get exportErrorTitle => 'Falha na exportação';

  @override
  String get exportSnackFailed => 'Falha na exportação';

  @override
  String get exportSnackDone => 'Exportado';

  @override
  String get searchTitle => 'Buscar';

  @override
  String searchTabEntries(int count) {
    return 'Registros ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categorias ($count)';
  }

  @override
  String get searchLoadingTitle => 'Carregando';

  @override
  String get searchLoadingMessage => 'Preparando busca…';

  @override
  String get searchTypeToSearchTitle => 'Digite para buscar';

  @override
  String get searchEntriesHint =>
      'Busque registros por nota, valor ou categoria.';

  @override
  String get searchCategoriesHint => 'Busque categorias pelo título.';

  @override
  String get searchNoResultsTitle => 'Nenhum resultado';

  @override
  String get searchNoResultsMessage => 'Tente outra busca.';

  @override
  String searchShowingLatest(int count) {
    return 'Mostrando os $count mais recentes (refine para ver mais)';
  }

  @override
  String get searchFieldLabel => 'Buscar';

  @override
  String get searchFilterAll => 'Todos';

  @override
  String get searchFilterCustom => 'Personalizado';

  @override
  String get searchIncludeArchived => 'Incluir arquivados';

  @override
  String get searchFieldCategory => 'Categoria';

  @override
  String get searchAllCategories => 'Todas as categorias';

  @override
  String get searchCategoryArchived => 'Arquivados';

  @override
  String get searchCategoryActive => 'Ativo';

  @override
  String get searchErrorTitle => 'Falha ao carregar a busca';

  @override
  String get healthLogsTitle => 'Logs de integridade';

  @override
  String get healthLogsLoadingTitle => 'Carregando logs';

  @override
  String get healthLogsLoadingMessage =>
      'Buscando logs recentes de integridade...';

  @override
  String get healthLogsErrorTitle => 'Falha ao carregar logs';

  @override
  String get healthLogsRetry => 'Tentar novamente';

  @override
  String get healthLogsFilterAll => 'Todos';

  @override
  String get healthLogsFilterError => 'Erro';

  @override
  String get healthLogsFilterWarn => 'Aviso';

  @override
  String get healthLogsFilterInfo => 'Informação';

  @override
  String get healthLogsCopy => 'Copiar';

  @override
  String get healthLogsExport => 'Exportar';

  @override
  String get healthLogsClear => 'Limpar';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Mostrando os $count mais recentes';
  }

  @override
  String get healthLogsEmptyTitle => 'Ainda não há logs';

  @override
  String get healthLogsEmptyMessage =>
      'Os logs de integridade aparecerão aqui.';

  @override
  String get healthLogsEmptyFilterTitle => 'Nenhum log para este filtro';

  @override
  String get healthLogsEmptyFilterMessage => 'Tente outro filtro.';

  @override
  String get healthLogsSnackCopied => 'Copiado';

  @override
  String get healthLogsExportUnsupported => 'Exportação ainda não compatível';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exportado para $path';
  }

  @override
  String get healthLogsExportFailed => 'Falha na exportação';

  @override
  String get healthLogsClearDialogTitle =>
      'Limpar todos os logs de integridade?';

  @override
  String get healthLogsClearDialogBody =>
      'Isso removerá permanentemente todos os logs.';

  @override
  String get healthLogsDialogCancel => 'Cancelar';

  @override
  String get healthLogsDialogClear => 'Limpar';

  @override
  String get healthLogsSnackCleared => 'Logs limpos';

  @override
  String get calendarTitle => 'Arquivo';

  @override
  String get calendarEmptyDay => 'Nenhum registro neste dia.';

  @override
  String get calendarUnknownLabel => 'Desconhecido';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensal • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Anterior';

  @override
  String get monthlyNextTooltip => 'Avançar';

  @override
  String monthlyBestStreak(int count) {
    return 'Melhor sequência: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Seg';

  @override
  String get monthlyWeekdayTue => 'Ter';

  @override
  String get monthlyWeekdayWed => 'Qua';

  @override
  String get monthlyWeekdayThu => 'Qui';

  @override
  String get monthlyWeekdayFri => 'Sex';

  @override
  String get monthlyWeekdaySat => 'Sáb';

  @override
  String get monthlyWeekdaySun => 'Dom';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Concluídos: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count marcadores';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours horas';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks semanas';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days dias / semana';
  }

  @override
  String get templatesMetaFastCycle => 'Ciclo rápido';

  @override
  String get templatesMetaSustainable => 'Sustentável';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g de carboidratos';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Diário';

  @override
  String get templatesDomainBloodwork => 'Sangue';

  @override
  String get templatesDomainBreathing => 'Respiração';

  @override
  String get templatesDomainRoutine => 'Rotina';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Treino';

  @override
  String get templatesDomainSleep => 'Sono';

  @override
  String get templatesBreathingBoxTitle => 'Respiração quadrada';

  @override
  String get templatesBreathingBoxTagline => 'Equilíbrio e foco';

  @override
  String get templatesBreathing478Title => 'Técnica 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calma antes de dormir';

  @override
  String get templatesBreathingCoherentTitle => 'Respiração coerente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilidade da frequência cardíaca';

  @override
  String get templatesBreathingTriangleTitle => 'Respiração triangular';

  @override
  String get templatesBreathingTriangleTagline => 'Um começo simples';

  @override
  String get templatesBreathingExtendedTitle => 'Expiração prolongada';

  @override
  String get templatesBreathingExtendedTagline => 'Ativação parassimpática';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energia e resiliência';

  @override
  String get templatesRoutineMorningTitle => 'Rotina matinal';

  @override
  String get templatesRoutineMorningTagline => 'Início de um dia ideal';

  @override
  String get templatesRoutineEveningTitle => 'Rotina noturna';

  @override
  String get templatesRoutineEveningTagline => 'Descansar e preparar';

  @override
  String get templatesRoutineDeepWorkTitle => 'Bloco de trabalho profundo';

  @override
  String get templatesRoutineDeepWorkTagline => 'Sessão de foco de 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta mediterrânea';

  @override
  String get templatesDietMediterraneanTagline => 'Equilíbrio de longo prazo';

  @override
  String get templatesDietLowCarbTitle => 'Baixo em carboidratos';

  @override
  String get templatesDietLowCarbTagline => 'Controle da glicemia';

  @override
  String get templatesDietFasting168Title => 'Jejum intermitente 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flexibilidade metabólica';

  @override
  String get templatesWorkoutPplTitle => 'Empurrar / Puxar / Pernas';

  @override
  String get templatesWorkoutPplTagline => 'Hipertrofia clássica';

  @override
  String get templatesWorkoutFullBodyTitle => 'Corpo inteiro';

  @override
  String get templatesWorkoutFullBodyTagline => 'Nível iniciante';

  @override
  String get templatesWorkoutZone2Title => 'Cardio na zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacidade mitocondrial';

  @override
  String get templatesSleepHygieneTitle => 'Protocolo de higiene do sono';

  @override
  String get templatesSleepHygieneTagline => 'Reajuste circadiano';

  @override
  String get templatesSleepBlueLightTitle => 'Dieta de luz azul';

  @override
  String get templatesSleepBlueLightTagline => 'Proteção da melatonina';

  @override
  String get todayMoodTrendEmpty =>
      'Ainda não há registros de humor. Comece registrando hoje.';

  @override
  String get todayMoodSaveError => 'Não foi possível salvar. Tente novamente.';

  @override
  String get todayMoodEmotionHappy => 'Feliz';

  @override
  String get todayMoodEmotionPeaceful => 'Em paz';

  @override
  String get todayMoodEmotionMotivated => 'Motivado';

  @override
  String get todayMoodEmotionWorried => 'Preocupado';

  @override
  String get todayMoodEmotionStressed => 'Estressado';

  @override
  String get todayMoodEmotionTired => 'Cansado';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'Com raiva';

  @override
  String get todayMoodEmotionFocused => 'Concentrado';

  @override
  String get todayMoodEmotionJoyful => 'Alegre';

  @override
  String get todayMoodEmotionGrateful => 'Grato';

  @override
  String get todayMoodEmotionAnxious => 'Ansioso';

  @override
  String get todayMoodTriggerWork => 'Trabalho';

  @override
  String get todayMoodTriggerFamily => 'Família';

  @override
  String get todayMoodTriggerHealth => 'Saúde';

  @override
  String get todayMoodTriggerMoney => 'Dinheiro';

  @override
  String get todayMoodTriggerRelationship => 'Relacionamento';

  @override
  String get todayMoodTriggerSleep => 'Sono';

  @override
  String get todayMoodTriggerOther => 'Outro';

  @override
  String get lifeMeditationOutlineNote =>
      'Este é um roteiro de programa — siga os passos acima no seu próprio ritmo.';

  @override
  String get financePortfolioEmptyTitle => 'Você ainda não adicionou ativos.';

  @override
  String get financePortfolioEmptyBody =>
      'Insira o valor atual dos seus ativos; seu patrimônio líquido e sua alocação aparecerão aqui.';

  @override
  String get financePortfolioAddAssetButton => 'Adicionar ativo';

  @override
  String get financePortfolioFormAddTitle => 'Adicionar ativo';

  @override
  String get financePortfolioFormEditTitle => 'Editar ativo';

  @override
  String get financePortfolioFieldName => 'Nome do ativo';

  @override
  String get financePortfolioFieldType => 'Tipo (ex.: dinheiro, ouro, fundo)';

  @override
  String get financePortfolioFieldValue => 'Valor atual';

  @override
  String get financeFormSaveButton => 'Salvar';

  @override
  String get financeFormDeleteButton => 'Excluir';

  @override
  String get financeAssetTypeOther => 'outro';

  @override
  String get financeBudgetEmptyTitle => 'Você ainda não adicionou orçamentos.';

  @override
  String get financeBudgetEmptyBody =>
      'Defina um limite mensal por categoria; seus gastos são calculados automaticamente a partir de transações reais.';

  @override
  String get financeBudgetAddButton => 'Adicionar orçamento';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total de orçamento';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% utilizado';
  }

  @override
  String get financeBudgetFormAddTitle => 'Adicionar orçamento';

  @override
  String get financeBudgetFormEditTitle => 'Editar orçamento';

  @override
  String get financeBudgetFieldCategory => 'Categoria';

  @override
  String get financeBudgetFieldLimit => 'Limite mensal';

  @override
  String get financeGoalsEmptyTitle => 'Você ainda não adicionou metas.';

  @override
  String get financeGoalsEmptyBody =>
      'Defina uma meta de economia; acompanharemos seu progresso e a previsão de conclusão.';

  @override
  String get financeGoalsAddButton => 'Adicionar meta';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count metas ativas · média';
  }

  @override
  String get financeGoalsEtaCompleted => 'concluído';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months meses · $amount/mês';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'sem contribuição mensal definida';

  @override
  String get financeGoalsFormAddTitle => 'Adicionar meta';

  @override
  String get financeGoalsFormEditTitle => 'Editar meta';

  @override
  String get financeGoalsFieldName => 'Nome da meta';

  @override
  String get financeGoalsFieldTarget => 'Valor desejado';

  @override
  String get financeGoalsFieldCurrent => 'Valor atual';

  @override
  String get financeGoalsFieldMonthly => 'Contribuição mensal';

  @override
  String get financeSubsEmptyTitle => 'Você ainda não adicionou assinaturas.';

  @override
  String get financeSubsEmptyBody =>
      'Adicione suas assinaturas ativas; veja seu custo mensal total em um só lugar.';

  @override
  String get financeSubsAddSubscriptionButton => 'Adicionar assinatura';

  @override
  String financeSubsActiveCount(int count) {
    return '$count assinaturas ativas';
  }

  @override
  String get financeSubsPerMonth => '/ mês';

  @override
  String get financeSubsPerYear => '/ ano';

  @override
  String get financeSubsFormAddTitle => 'Adicionar assinatura';

  @override
  String get financeSubsFormEditTitle => 'Editar assinatura';

  @override
  String get financeSubsFieldName => 'Nome';

  @override
  String get financeSubsFieldAmount => 'Valor';

  @override
  String get financeSubsFieldCategory => 'Categoria (ex.: lazer)';

  @override
  String get financeSubsPeriodMonthly => 'Mensal';

  @override
  String get financeSubsPeriodYearly => 'Anual';

  @override
  String get diagnosticsTopBarLabel => 'Configurações · Diagnóstico';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsIntro =>
      'Este arquivo contém informações técnicas e logs recentes; ele é usado para solucionar problemas.';

  @override
  String get diagnosticsGenerating => 'Gerando...';

  @override
  String get diagnosticsGenerateExport => 'Gerar e exportar';

  @override
  String get diagnosticsExportFailed => 'Falha na exportação';

  @override
  String get diagnosticsExportSuccess => 'Diagnóstico exportado';

  @override
  String get diagnosticsLastGenerated => 'Última geração';

  @override
  String get diagnosticsCopyPath => 'Copiar caminho';

  @override
  String get diagnosticsPathCopied => 'Caminho copiado';

  @override
  String get aiJournalTitle => 'Registro rápido';

  @override
  String get aiJournalInstruction =>
      'Conte o que fez hoje e eu registro para você.';

  @override
  String get aiJournalHint =>
      'Ex.: \"Treinei por 45 min, comi salada de frango ~500 cal, bebi 2 L de água, estudei matemática por 30 min\"';

  @override
  String get aiJournalSubmitButton => 'Analisar e registrar';

  @override
  String get aiJournalStatusAnalyzing => 'Analisando…';

  @override
  String get aiJournalStatusApplying => 'Aplicando…';

  @override
  String get aiJournalStatusCancelled => 'Cancelado.';

  @override
  String get aiJournalNothingApplied =>
      'Não foi possível salvar nada — seu texto continua aqui. Tente novamente ou registre manualmente.';

  @override
  String aiJournalStatusApplied(int count) {
    return '$count ações aplicadas';
  }

  @override
  String get aiJournalCloudDisabled =>
      'A IA não está ativada. Seu texto foi mantido; o registro manual continua disponível.';

  @override
  String get healthNoTrainingYet =>
      'Ainda não há treinos registrados. Use o botão de adicionar para registrar sua primeira sessão.';

  @override
  String get healthNoBodyDataYet =>
      'Ainda não há dados de composição corporal.';

  @override
  String get healthNoNutritionYet =>
      'Ainda não há nutrição registrada. Use o botão de adicionar para registrar sua primeira refeição.';

  @override
  String get healthNoMealsLogged => 'Nenhuma refeição registrada hoje.';

  @override
  String get healthBiologyTopBarLabel => 'Saúde · Biologia';

  @override
  String get healthNoVitalsYet =>
      'Ainda não há medições de sinais vitais. Use o botão de adicionar para registrar sua primeira leitura.';

  @override
  String get healthNoBloodPanelYet =>
      'Ainda não há painel sanguíneo registrado.';

  @override
  String get healthNoNutrientPanelYet =>
      'Ainda não há painel de nutrientes registrado.';

  @override
  String get healthSupplementStackTitle => 'Suplementos de hoje';

  @override
  String get archivedCatsTitle => 'Categorias arquivadas';

  @override
  String get archivedCatsEmptyTitle => 'Nenhum título arquivado';

  @override
  String get archivedCatsEmptyMessage =>
      'Arquive uma categoria para vê-la aqui.';

  @override
  String get archivedCatsErrorTitle =>
      'Falha ao carregar categorias arquivadas';

  @override
  String get archivedCatsErrorMessage => 'Tente novamente.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unidade: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Desarquivar';

  @override
  String get archivedCatsUnarchivedSnack => 'Categoria desarquivada';

  @override
  String get archivedCatsActionFailedSnack => 'Falha na ação';

  @override
  String get archivedCatsTypeBoolean => 'Booleano';

  @override
  String get archivedCatsTypeText => 'Texto';

  @override
  String get archivedCatsTypeScale => 'Escala';

  @override
  String get archivedCatsTypeNumeric => 'Numérico';

  @override
  String get sysRecoverySecurityWarning => 'AVISO DE SEGURANÇA';

  @override
  String get sysRecoveryDbFailed => 'Não foi possível abrir o banco de dados.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'O app não consegue acessar a chave de segurança dos seus dados agora. Tente novamente quando o armazenamento seguro estiver disponível ou contate o suporte. Redefinir os dados locais não restaurará o acesso à chave.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Seus dados ainda estão neste celular. Libere espaço ou aguarde um momento e tente de novo. Se o problema continuar, contate o suporte.';

  @override
  String get sysRecoveryResetUnfinished =>
      'A redefinição não terminou. Alguns dados talvez já tenham sido apagados. Se você continuar, o restante será apagado.';

  @override
  String get sysRecoveryFaultPersists =>
      'O app não conseguiu abrir seus dados em várias inicializações. Os dados ainda estão neste celular. Primeiro reinicie o celular, atualize o app e tente de novo. Se não resolver, contate o suporte ou redefina e comece do zero.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Seus dados ainda estão neste celular, mas a chave de segurança deles não veio junto quando o celular foi copiado ou trocado.\n\nNo celular antigo, atualize o app e crie um arquivo de transferência com “$feature” em Configurações. Ou configure este celular novamente a partir de um backup criptografado do computador.\n\nSe você não tem mais o celular antigo, estes dados não podem ser abertos. Você pode redefinir e começar do zero.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Seus dados ainda estão neste celular, mas a chave de segurança deles não veio junto quando o celular foi copiado ou trocado.\n\nNo celular antigo, atualize o app e crie um arquivo de transferência com “$feature” em Configurações.\n\nSe você não tem mais o celular antigo, estes dados não podem ser abertos. Você pode redefinir e começar do zero.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Redefinir apaga permanentemente os dados deste telefone. Não é possível desfazer.';

  @override
  String get sysRecoveryRetry => 'Tentar de novo';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Redefinir dados locais (destrutivo)';

  @override
  String get sysRecoveryResetTitle => 'Redefinir todos os dados locais?';

  @override
  String get sysRecoveryResetWarning =>
      'Isso excluirá PERMANENTEMENTE todos os seus dados locais de saúde, finanças e vida pessoal.';

  @override
  String get sysRecoveryResetIrreversible => 'Esta ação não pode ser desfeita.';

  @override
  String get sysRecoveryCancel => 'Cancelar';

  @override
  String get sysRecoveryResetEverything => 'REDEFINIR TUDO';

  @override
  String get sysRecoveryConfirmTitle => 'Confirmar redefinição';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Digite \"$token\" para confirmar:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirmar';

  @override
  String get safeRecoveryCriticalError => 'ERRO CRÍTICO';

  @override
  String get safeRecoveryHeadline => 'Algo deu errado.';

  @override
  String get safeRecoveryQuote =>
      '\"O LifeOS não pode continuar com segurança. Tente reiniciar o app.\"';

  @override
  String get safeRecoveryRestart => 'Reiniciar o app';

  @override
  String get safeRecoveryResetLocal => 'Redefinir dados locais';

  @override
  String get safeRecoveryResetDialogTitle => 'Redefinir dados?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Todos os dados locais serão excluídos. Esta ação não pode ser desfeita.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancelar';

  @override
  String get safeRecoveryResetDialogConfirm => 'Redefinir';

  @override
  String get backFabLabel => 'Voltar';

  @override
  String get dosedTagAdd => 'Adicionar';

  @override
  String get aiConfirmReviewTitle => 'Revisar resultados da IA';

  @override
  String get aiConfirmActionsTitle => 'Confirmar ações';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confiança: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancelar';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count ações',
      one: 'Aplicar $count ação',
      zero: 'Aplicar ação',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Ainda não há metas ativas. Crie sua primeira meta acima.';

  @override
  String get educationPomodoroFocusTip =>
      'Proteja seu período de foco — enfrente a tarefa mais difícil nesta sessão e deixe as distrações para depois.';

  @override
  String get educationPomodoroFocusLabel => 'Sessão de foco';

  @override
  String get educationPomodoroBreakLabel => 'Pausa';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Nenhum registro de estudo hoje.';

  @override
  String get educationPomodoroCourseLabel => 'MATÉRIA';

  @override
  String get educationPomodoroCoursePick => 'Escolha uma matéria';

  @override
  String get educationPomodoroNoCourses =>
      'Adicione uma matéria primeiro para que seu tempo de foco seja salvo e apareça nas análises.';

  @override
  String get educationPomodoroAddCourse => 'Adicionar matéria';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível salvar $count blocos de foco concluídos.',
      one: 'Não foi possível salvar 1 bloco de foco concluído.',
      zero: 'Nenhum bloco de foco concluído ficou sem salvar.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Salvo hoje';

  @override
  String get educationPomodoroStatusDone => 'concluído';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Ideal – Pronto';

  @override
  String get stressLevelLow => 'Baixo estresse';

  @override
  String get stressLevelModerate => 'Carga moderada';

  @override
  String get stressLevelHigh => 'Alta sobrecarga';

  @override
  String get stressLevelOverreached => 'Sobrecarga excessiva';

  @override
  String get stressFactorHrv => 'VFC (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC em repouso';

  @override
  String get stressFactorSleepDebt => 'Déficit de sono';

  @override
  String get stressFactorTrainingLoad => 'Carga de treino';

  @override
  String get stressFactorNasaTlx => 'Subjetivo (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Pronto';

  @override
  String get recoveryLevelModerate => 'Moderado';

  @override
  String get recoveryLevelFatigued => 'Fatigado';

  @override
  String get recoveryLevelRest => 'Descanso';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'VFC abaixo da referência, considere um dia leve';

  @override
  String get recoveryRecHrvSuppressed =>
      'VFC significativamente reduzida, priorize o descanso';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC em repouso elevada em $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Apenas ${hours}h de sono na última noite';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Déficit acumulado de sono de ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Carga recente de treino alta, monitore a recuperação';

  @override
  String get recoveryRecGood => 'A recuperação parece boa, pronto para treinar';

  @override
  String get financeTodayNoTransactions => 'Nenhuma transação hoje.';

  @override
  String get categoriesHeading => 'Categorias';

  @override
  String get brainMoodSaveFailed => 'Não foi possível salvar. Tente novamente.';

  @override
  String get brainMoodScaleVeryBad => 'muito mal';

  @override
  String get brainMoodScaleBad => 'mal';

  @override
  String get brainMoodScaleOkay => 'razoável';

  @override
  String get brainMoodScaleGood => 'bem';

  @override
  String get brainMoodScaleVeryGood => 'muito bem';

  @override
  String get brainEnergyScaleVeryLow => 'muito baixo';

  @override
  String get brainEnergyScaleLow => 'baixo';

  @override
  String get brainEnergyScaleMedium => 'médio';

  @override
  String get brainEnergyScaleHigh => 'alto';

  @override
  String get brainEnergyScaleVeryHigh => 'muito alto';

  @override
  String get brainCycleSaveFailed =>
      'Não foi possível salvar. Tente novamente.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Início do ciclo. Respeite seu espaço.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'A energia aumenta. Um bom momento para coisas novas.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Período de pico de energia.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Uma fase de desaceleração. Priorize o descanso.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Folicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulação';

  @override
  String get brainCyclePhaseLuteal => 'Lútea';

  @override
  String get onboardingRecoAddFailed =>
      'Não foi possível adicionar. Tente novamente.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count rotinas + 1 programa adicionados';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count rotinas adicionadas';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reajuste de sono de 7 dias';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Reinício matinal de 21 dias';

  @override
  String get onboardingRecoProgramHabit66 => 'Novo hábito de 66 dias';

  @override
  String get todayHydrationAddButton => 'Adicionar';

  @override
  String get healthInsightSleepDebtTitle => 'Déficit acumulado de sono';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Déficit de $hours horas de sono detectado na última semana. A AASM recomenda 7 ou mais horas/noite.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Busque dormir 30-60 minutos a mais nas próximas noites';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Mantenha horários de sono consistentes';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limite as telas 1 hora antes de dormir';

  @override
  String get healthInsightLoadSpikeTitle => 'Pico de carga de treino';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'A carga semanal de treino aumentou $percent% em relação à semana passada. Aumentos rápidos podem elevar o risco de lesão.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Considere uma sessão mais leve ou um dia de recuperação ativa';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Observe fadiga incomum ou desconforto nas articulações';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Aumente a carga de treino gradualmente em 10-15% por semana';

  @override
  String get healthInsightStressHighTitle => 'Estresse elevado detectado';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Sua pontuação de estresse é $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Experimente um exercício de respiração de 5 minutos';

  @override
  String get healthInsightStressHighStep2 =>
      'Faça uma caminhada curta ao ar livre, se possível';

  @override
  String get healthInsightStressHighStep3 =>
      'Considere registrar a causa do estresse para tomar consciência';

  @override
  String get healthInsightNutritionTitle => 'Nutrição fora da meta';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Sua pontuação de adesão nutricional é $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Revise suas metas de calorias e macros';

  @override
  String get healthInsightNutritionStep2 =>
      'Planeje as refeições dos próximos 2-3 dias';

  @override
  String get healthInsightNutritionStep3 =>
      'Priorize a ingestão de proteína se o acompanhamento estiver difícil';

  @override
  String get healthInsightCardioTitle => 'Métricas cardiometabólicas';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Alguns indicadores cardiometabólicos estão fora da faixa normal. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Converse sobre estas tendências com seu profissional de saúde';

  @override
  String get healthInsightCardioStep2 => 'Continue o acompanhamento regular';

  @override
  String get healthInsightCardioDisclaimer =>
      'Isto não é um diagnóstico médico. Consulte um profissional de saúde para interpretação clínica.';

  @override
  String get healthInsightSystemStrainTitleHigh =>
      'Alta sobrecarga do organismo';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Sobrecarga do organismo elevada';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Pontuação composta de sobrecarga: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Vários sinais de estresse detectados.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Priorize 8 ou mais horas de sono nesta noite';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Considere um dia de descanso ou recuperação ativa';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduza a ingestão de cafeína e estimulantes';

  @override
  String get healthInsightAutonomicTitle => 'Atividade simpática elevada';

  @override
  String get healthInsightAutonomicStep1 =>
      'Pratique respiração profunda ou quadrada (padrão 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limite temporariamente treinos de alta intensidade';

  @override
  String get healthInsightAutonomicStep3 =>
      'Foque na ativação parassimpática: caminhadas na natureza, meditação';

  @override
  String get healthInsightCardioRiskTitle => 'Risco cardiometabólico elevado';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Pontuação de risco: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Vários fatores de risco identificados.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Converse sobre seu perfil de risco com seu profissional de saúde';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Foque nos fatores modificáveis: exercício, alimentação, manejo do estresse';

  @override
  String get healthInsightCrpSpikeTitle => 'Pico de inflamação detectado';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Observe sintomas e registre qualquer doença';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Garanta descanso e recuperação adequados';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Considere repetir o exame de PCR em 2-4 semanas';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exames preventivos pendentes',
      one: '1 exame preventivo pendente',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Você tem $count exames preventivos que podem precisar de agendamento.',
      one: 'Você tem 1 exame preventivo que pode precisar de agendamento.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Revise sua agenda de exames na Linha do tempo da saúde';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Agende consultas atrasadas com seu profissional de saúde';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Lembretes gerais de conscientização. Seu profissional de saúde define a agenda real de exames.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Pontuação: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle =>
      'Condicionamento precisa de atenção';

  @override
  String get healthInsightFitnessModerateTitle =>
      'Condicionamento pode melhorar';

  @override
  String get healthInsightStrengthLowTitle => 'Força precisa de atenção';

  @override
  String get healthInsightStrengthModerateTitle => 'Força pode melhorar';

  @override
  String get healthInsightSleepLowTitle => 'Sono precisa de atenção';

  @override
  String get healthInsightSleepModerateTitle => 'Sono pode melhorar';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrição precisa de atenção';

  @override
  String get healthInsightNutritionModerateTitle => 'Nutrição pode melhorar';

  @override
  String get healthInsightStressLowTitle => 'Estresse precisa de atenção';

  @override
  String get healthInsightStressModerateTitle => 'Estresse pode melhorar';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Saúde cardiometabólica precisa de atenção';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Saúde cardiometabólica pode melhorar';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Busque 150 ou mais min de atividade moderada por semana (OMS)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Comece com caminhadas de 10 minutos e aumente gradualmente';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Busque 2 ou mais dias de treino de força por semana (OMS)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Priorize movimentos compostos para os grandes grupos musculares';

  @override
  String get healthInsightSleepActionStep1 =>
      'Busque 7 ou mais horas por noite (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Mantenha horários consistentes de sono';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Registre refeições com constância para acompanhar melhor';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Priorize atingir as metas de proteína';

  @override
  String get healthInsightStressActionStep1 =>
      'Revise seus registros recentes de estresse';

  @override
  String get healthInsightStressActionStep2 =>
      'Experimente respiração ou meditação por 5 min diariamente';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Continue o acompanhamento regular';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consulte um profissional de saúde para interpretação';

  @override
  String get screeningAnnualCheckupTitle => 'Check-up anual de saúde';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recomendado anualmente para todos os adultos.';

  @override
  String get screeningBloodPanelTitle => 'Painel sanguíneo anual';

  @override
  String get screeningBloodPanelRationale =>
      'Exame de sangue completo anual para acompanhar a referência.';

  @override
  String get screeningDentalTitle => 'Consulta odontológica';

  @override
  String get screeningDentalRationale =>
      'Recomendada a cada 6 meses para a saúde bucal.';

  @override
  String get screeningEyeExamTitle => 'Exame oftalmológico';

  @override
  String get screeningEyeExamRationale =>
      'Exames oftalmológicos recomendados a cada 1-2 anos.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Exames oftalmológicos anuais recomendados para adultos a partir de 60 anos.';

  @override
  String get screeningBloodPressureTitle => 'Verificação da pressão arterial';

  @override
  String get screeningBloodPressureRationale =>
      'Acompanhamento regular da pressão recomendado para todos os adultos.';

  @override
  String get screeningLipidPanelTitle => 'Perfil lipídico';

  @override
  String get screeningLipidPanelRationale =>
      'Rastreamento lipídico a cada 4-6 anos para adultos abaixo de 40 anos.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Exame lipídico anual recomendado para adultos a partir de 40 anos.';

  @override
  String get screeningDiabetesTitle =>
      'Rastreamento de diabetes (HbA1c/glicemia em jejum)';

  @override
  String get screeningDiabetesRationale =>
      'Rastreamento de diabetes recomendado a cada 3 anos para adultos a partir de 35 anos.';

  @override
  String get screeningColonTitle => 'Rastreamento de câncer colorretal';

  @override
  String get screeningColonRationale =>
      'Rastreamento colorretal recomendado a partir dos 45 anos.';

  @override
  String get screeningSkinTitle => 'Rastreamento de câncer de pele';

  @override
  String get screeningSkinRationale => 'Exame anual da pele recomendado.';

  @override
  String get healthAnalyticsEmpty =>
      'Ainda não há dados de saúde suficientes para análises. Conforme você registrar atividade, sono e nutrição, análises personalizadas aparecerão aqui.';

  @override
  String get genericError => 'Algo deu errado. Tente novamente.';

  @override
  String get paywallUpgradeCta => 'Fazer upgrade';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Resumo mensal';

  @override
  String get paywallLabelHealthAnalytics => 'Análises de saúde';

  @override
  String get paywallLabelEducationAnalytics => 'Análises de educação';

  @override
  String get appShellOfflineBanner =>
      'Offline — suas alterações estão sendo salvas localmente';

  @override
  String get paywallLabelAiJournal => 'Diário com IA';

  @override
  String get lifeJournalSaveFailed =>
      'Não foi possível salvar — seu texto continua no campo, tente novamente.';

  @override
  String get paywallLabelTrackers => 'Medições';

  @override
  String get paywallLabelCrossDomain => 'Análises entre áreas';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value min';
  }

  @override
  String get unitHourShort => 'h';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target min';
  }

  @override
  String unitDaysShort(String value) {
    return '$value d';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get routineTypeAvoidLabel => 'Sair';

  @override
  String get bloodCategoryHematology => 'Hematologia';

  @override
  String get bloodCategoryMetabolic => 'Metabólico';

  @override
  String get bloodCategoryLipid => 'Lipídios';

  @override
  String get bloodCategoryLiver => 'Fígado';

  @override
  String get bloodCategoryKidney => 'Rins';

  @override
  String get bloodCategoryThyroid => 'Tireoide';

  @override
  String get bloodCategoryHormone => 'Hormônios';

  @override
  String get bloodCategoryVitamin => 'Vitaminas';

  @override
  String get bloodCategoryMineral => 'Minerais';

  @override
  String get bloodCategoryInflammation => 'Inflamação';

  @override
  String get bloodCategoryCardiac => 'Cardíaco';

  @override
  String get meditationLevelBeginner => 'Iniciante';

  @override
  String get meditationLevelIntermediate => 'Intermediário';

  @override
  String get meditationLevelAdvanced => 'Avançado';

  @override
  String get meditationProg1Title => 'Atenção plena de 7 dias';

  @override
  String get meditationProg1Style => 'Atenção plena';

  @override
  String get meditationProg1Duration => '7 dias × 10 min';

  @override
  String get meditationProg1Desc =>
      'Voltar à respiração, varredura corporal, perceber o momento presente.';

  @override
  String get meditationProg1S1 => 'Dia 1 — Apenas respirar (10 min)';

  @override
  String get meditationProg1S2 => 'Dia 2 — Varredura corporal (10 min)';

  @override
  String get meditationProg1S3 => 'Dia 3 — Observar pensamentos (12 min)';

  @override
  String get meditationProg1S4 => 'Dia 4 — Atenção aos sons (10 min)';

  @override
  String get meditationProg1S5 => 'Dia 5 — Meditação caminhando (15 min)';

  @override
  String get meditationProg1S6 => 'Dia 6 — Atenção aberta (15 min)';

  @override
  String get meditationProg1S7 => 'Dia 7 — Gratidão + intenção (12 min)';

  @override
  String get meditationProg2Title => 'Metta (bondade amorosa)';

  @override
  String get meditationProg2Style => 'Bondade amorosa';

  @override
  String get meditationProg2Duration => '14 dias × 12 min';

  @override
  String get meditationProg2Desc =>
      'Enviar compaixão primeiro a si mesmo, depois a pessoas queridas e então a todos.';

  @override
  String get meditationProg2S1 => 'Semana 1 — Amor por si mesmo';

  @override
  String get meditationProg2S2 =>
      'Semana 2 — Para pessoas queridas, desconhecidos e todos';

  @override
  String get meditationProg3Title => 'Programa de respiração';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 dias × 15 min';

  @override
  String get meditationProg3Desc =>
      'Técnicas 4-7-8, respiração quadrada e respiração alternada pelas narinas.';

  @override
  String get meditationProg3S1 => 'Semana 1 — Respiração 4-7-8';

  @override
  String get meditationProg3S2 => 'Semana 2 — Respiração quadrada (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Semana 3 — Nadi Shodhana (narinas alternadas)';

  @override
  String get meditationProg4Title => 'Meditação para dormir';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexível × 20 min';

  @override
  String get meditationProg4Desc =>
      'Relaxamento do corpo inteiro na cama, entrando no sono.';

  @override
  String get meditationProg4S1 => 'Varredura corporal (20 min)';

  @override
  String get meditationProg4S2 => 'Rotação de Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Contagem + respiração (15 min)';

  @override
  String get meditationProg5Title => 'Desenvolvimento de foco';

  @override
  String get meditationProg5Style => 'Concentração';

  @override
  String get meditationProg5Duration => '30 dias × 12 min';

  @override
  String get meditationProg5Desc =>
      'Foco em um único ponto e atenção sustentada.';

  @override
  String get meditationProg5S1 => 'Semana 1 — Observar a chama de uma vela';

  @override
  String get meditationProg5S2 => 'Semana 2 — Repetição de mantra';

  @override
  String get meditationProg5S3 => 'Semana 3 — Contagem (1-10)';

  @override
  String get meditationProg5S4 => 'Semana 4 — Atenção aberta';

  @override
  String get meditationProg6Title => 'Vipassana (discernimento)';

  @override
  String get meditationProg6Style => 'Discernimento';

  @override
  String get meditationProg6Duration => '60 dias × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observar a natureza passageira dos pensamentos e sentimentos.';

  @override
  String get meditationProg6S1 => 'Mês 1 — Anapana (atenção à respiração)';

  @override
  String get meditationProg6S2 => 'Mês 2 — Vipassana (sensações corporais)';

  @override
  String legalLastUpdated(String date) {
    return 'Última atualização: $date';
  }

  @override
  String get legalPrivacyTitle => 'Política de Privacidade';

  @override
  String get legalPrivacyUpdatedDate => '20 de outubro de 2026';

  @override
  String get legalPrivacyContact =>
      'Para solicitações de exclusão, portabilidade ou oposição ao tratamento de dados: support@yulalab.com — respondidas em até 30 dias conforme GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Dados que coletamos';

  @override
  String get legalPrivacyS1P1 =>
      'O LifeOS processa seus dados de saúde, finanças, educação e vida principalmente no dispositivo. Se você criar uma conta, seu e-mail e registro de autenticação serão armazenados no Supabase. O app usa um identificador de dispositivo gerado aleatoriamente para distinguir instalações e conflitos de sincronização.';

  @override
  String get legalPrivacyS1P2 => 'Dados que podem ser coletados:';

  @override
  String get legalPrivacyS1P3 => '• Conta: e-mail, senha com hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Saúde: registros de sono, treino, nutrição, medicamentos e sinais vitais que você mesmo insere. Com sua permissão, o LifeOS lê do Apple Health / Health Connect apenas passos, sono e treinos; os dias de menstruação só são lidos se você permitir isso separadamente no acompanhamento do ciclo. O LifeOS não grava nada nesses apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanças: registros de transações, orçamentos, metas e assinaturas';

  @override
  String get legalPrivacyS1P6 => '• Vida: hábitos, diário, gratidão, visão';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnóstico: relatórios de erros do Sentry são enviados somente se você ativar explicitamente o envio de relatórios de falhas. Os campos de usuário e e-mail são removidos antes do envio; contexto técnico de dispositivo, sistema operacional e erro pode permanecer.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA: o processamento online de texto exige aprovação separada para cada solicitação. A aprovação mostra o texto selecionado, qualquer data de referência local, o provedor e o modelo. O consentimento para sincronização na nuvem não autoriza o compartilhamento com IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identificador técnico: identificador de dispositivo gerado aleatoriamente, versão do app e informações de status da sincronização';

  @override
  String get legalPrivacyS2Heading => '2. Armazenamento de dados';

  @override
  String get legalPrivacyS2P1 =>
      'O LifeOS mantém registros no armazenamento local do app. A proteção depende da plataforma e do tipo de armazenamento; as Configurações do Brain mostram o status atual. A sincronização opcional na nuvem fica desativada até você habilitá-la.';

  @override
  String get legalPrivacyS2P2 =>
      'Se você ativar explicitamente a sincronização na nuvem, o conteúdo dos rastreadores compatíveis, o identificador do dispositivo e os carimbos de data/hora serão enviados ao Supabase. O acesso é limitado pela identidade da conta e pela Row Level Security; não é dada garantia absoluta de acesso ou disponibilidade para um sistema online.';

  @override
  String get legalPrivacyS3Heading => '3. Serviços de terceiros';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (conta + sincronização opcional): processa e-mail e registros de autenticação, além do conteúdo dos rastreadores compatíveis e campos técnicos quando a sincronização está ativada.';

  @override
  String get legalPrivacyS3P2 =>
      '• A IA online é opcional e exige aprovação separada do texto exato de cada solicitação. O registro manual funciona sem IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnóstico opcional): pode enviar eventos de erro e desempenho somente se você ativar explicitamente os relatórios de falhas. O acompanhamento automático de sessões está desativado; os campos de usuário e e-mail são removidos, mas o contexto técnico pode permanecer.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: gerenciamento de assinaturas.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: leitura somente com sua permissão.';

  @override
  String get legalPrivacyS4Heading => '4. Uso de dados pela IA';

  @override
  String get legalPrivacyS4P1 =>
      'Quando a IA online estiver disponível, o texto aprovado passa pelo gateway autenticado do LifeOS até o provedor informado na aprovação. Somente o texto selecionado e a data de referência necessária são enviados; registros salvos, áudio e fotos não são anexados automaticamente. Identificadores de solicitação, de conta/sessão, horários de cota e contadores de tokens/custos são mantidos pelo gateway para controles de acesso e uso; prompts brutos e respostas do modelo não são armazenados no registro de cotas. O processamento pelo provedor está sujeito aos termos aplicáveis desse provedor. O registro manual local não exige IA nem sincronização na nuvem.';

  @override
  String get legalPrivacyS5Heading => '5. Seus direitos conforme GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Conforme o GDPR e a KVKK, você tem os seguintes direitos:';

  @override
  String get legalPrivacyS5P2 =>
      '• Acessar seus dados e solicitar uma cópia (Eu → Exportar)';

  @override
  String get legalPrivacyS5P3 => '• Corrigir seus dados';

  @override
  String get legalPrivacyS5P4 =>
      '• Solicitar a exclusão da sua conta e dos dados (Configurações → Conta → Excluir minha conta permanentemente ou as etapas de exclusão na web). Um resultado local não comprova a exclusão remota; aguarde uma confirmação separada. Comprovantes de exclusão, logs de erros do serviço, registros de segurança ou auditoria e histórico de cobrança das lojas podem ser mantidos quando exigido por razões operacionais ou legais.';

  @override
  String get legalPrivacyS5P5 => '• Opor-se ao tratamento';

  @override
  String get legalPrivacyS5P6 =>
      '• Transferir seus dados para outro serviço (exportação JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privacidade de crianças';

  @override
  String get legalPrivacyS6P1 =>
      'O LifeOS não se destina a usuários menores de 13 anos. O consentimento dos responsáveis é recomendado para uso entre 13 e 18 anos.';

  @override
  String get legalPrivacyS7Heading => '7. Alterações';

  @override
  String get legalPrivacyS7P1 =>
      'Quando esta política mudar, enviaremos uma notificação no app. Para mudanças significativas, solicitaremos seu consentimento novamente.';

  @override
  String get legalTermsTitle => 'Termos de Serviço';

  @override
  String get legalTermsUpdatedDate => '20 de outubro de 2026';

  @override
  String get legalTermsContact =>
      'Para dúvidas jurídicas e reclamações: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Descrição do serviço';

  @override
  String get legalTermsS1P1 =>
      'O LifeOS é um sistema operacional pessoal de vida que ajuda você a acompanhar dados de saúde, finanças, educação, vida e veículos em um único app. É apenas para fins informativos — NÃO é orientação médica, financeira ou jurídica.';

  @override
  String get legalTermsS2Heading => '2. Responsabilidade pela conta';

  @override
  String get legalTermsS2P1 =>
      'A segurança da sua conta é sua responsabilidade. Você deve manter sua senha em sigilo. Avise-nos o mais rápido possível se sua conta for usada sem autorização.';

  @override
  String get legalTermsS3Heading => '3. Assinaturas e tarifas';

  @override
  String get legalTermsS3P1 =>
      'Os recursos principais do LifeOS são gratuitos. Os nomes de planos, períodos de cobrança, preços e disponibilidade de venda são exatamente os exibidos na interface de compra assinada da App Store ou do Google Play no momento da compra. Compras legadas também podem ser reconhecidas para restauração ou migração; este documento não é uma oferta de nenhum plano específico.';

  @override
  String get legalTermsS3P2 =>
      'As assinaturas são renovadas automaticamente conforme o preço, período de cobrança e condições de renovação mostrados pela loja. Gerencie ou cancele a renovação antes da próxima cobrança, conforme os termos da loja. Desinstalar o LifeOS ou excluir sua conta LifeOS não cancela automaticamente uma assinatura da loja.';

  @override
  String get legalTermsS3P3 =>
      'Use a loja onde fez a compra para gerenciar sua assinatura ou solicitar reembolso. Apple: https://support.apple.com/118428 e https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 e https://support.google.com/googleplay/answer/2479637. A elegibilidade ao reembolso e as regras de cancelamento variam por país ou região. Seus direitos legais obrigatórios permanecem inalterados.';

  @override
  String get legalTermsS4Heading => '4. Usos proibidos';

  @override
  String get legalTermsS4P1 => 'É proibido usar o LifeOS para:';

  @override
  String get legalTermsS4P2 => '• Atividades ilegais';

  @override
  String get legalTermsS4P3 =>
      '• Acesso não autorizado aos dados de outros usuários';

  @override
  String get legalTermsS4P4 => '• Engenharia reversa do serviço';

  @override
  String get legalTermsS4P5 =>
      '• Spam, criação de contas falsas, coleta automatizada de dados';

  @override
  String get legalTermsS5Heading => '5. Aviso médico / financeiro';

  @override
  String get legalTermsS5P1 =>
      'As sugestões de saúde e análises de IA do LifeOS são apenas informativas. Consulte seu médico sobre condições médicas e um consultor financeiro para decisões financeiras.';

  @override
  String get legalTermsS6Heading => '6. Limitação de responsabilidade';

  @override
  String get legalTermsS6P1 =>
      'O LifeOS é fornecido \"no estado em que se encontra\". Não há garantia de funcionamento ininterrupto ou sem erros. Não assumimos responsabilidade por perda de dados ou danos diretos ou indiretos — recomendamos backups regulares.';

  @override
  String get legalTermsS7Heading => '7. Encerramento';

  @override
  String get legalTermsS7P1 =>
      'Se você violar estes termos, reservamo-nos o direito de suspender ou encerrar sua conta. Você também pode excluir sua conta quando quiser (Configurações → Conta → Excluir minha conta permanentemente).';

  @override
  String get legalTermsS8Heading => '8. Lei aplicável';

  @override
  String get legalTermsS8P1 =>
      'Estes termos são regidos pelas leis da República da Türkiye. Os litígios estão sujeitos à jurisdição dos tribunais de Istambul.';

  @override
  String get routerMissingDateParam => 'Parâmetro de data ausente';

  @override
  String get routerMissingTrackerId => 'ID da medição ausente';

  @override
  String get routerMissingTaskId => 'ID da tarefa ausente';

  @override
  String get routerNotFoundTitle => 'Página não encontrada';

  @override
  String routerNotFoundMessage(String location) {
    return 'Não encontramos o que você procurava.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ir para o início';

  @override
  String get homeDomainAssets => 'Ativos';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencimentos',
      one: '1 vencimento',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Ativos';

  @override
  String get assetsEmpty =>
      'Ainda não há ativos. Adicione o primeiro — um veículo, eletrodoméstico ou qualquer outra coisa que queira acompanhar.';

  @override
  String get assetsEmptyCta => 'Adicionar ativo';

  @override
  String get assetsKindVehicle => 'Veículo';

  @override
  String get assetsKindAppliance => 'Eletrodoméstico';

  @override
  String get assetsKindElectronics => 'Eletrônicos';

  @override
  String get assetsKindOther => 'Outro';

  @override
  String get assetsFuelGasoline => 'Gasolina';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Híbrido';

  @override
  String get assetsFuelEv => 'Elétrico (EV)';

  @override
  String get assetsFuelLpg => 'GLP';

  @override
  String get assetsFuelOther => 'Outro';

  @override
  String get assetsFieldName => 'Nome';

  @override
  String get assetsFieldPurchaseDate => 'Data de compra (opcional)';

  @override
  String get assetsFieldPurchaseCost => 'Custo de compra (opcional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantia até (opcional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Renovação do seguro (opcional)';

  @override
  String get assetsFieldSerialNo => 'Número de série (opcional)';

  @override
  String get assetsFieldMake => 'Marca';

  @override
  String get assetsFieldModel => 'Modelo';

  @override
  String get assetsFieldModelYear => 'Ano do modelo';

  @override
  String get assetsFieldMileage => 'Quilometragem (km)';

  @override
  String get assetsSectionVehicleDetails => 'Detalhes do veículo';

  @override
  String get assetsSave => 'Salvar';

  @override
  String get assetsFormAddTitle => 'Adicionar ativo';

  @override
  String get assetsFormEditTitle => 'Editar ativo';

  @override
  String get assetsValidationNameRequired => 'O nome é obrigatório';

  @override
  String get assetsEditButton => 'Editar';

  @override
  String get assetsSectionReminders => 'LEMBRETES';

  @override
  String get assetsSectionRecords => 'REGISTROS';

  @override
  String get assetsReminderKindOilChange => 'Troca de óleo';

  @override
  String get assetsReminderKindInspection => 'Inspeção';

  @override
  String get assetsReminderKindTireSeasonal => 'Pneus sazonais';

  @override
  String get assetsReminderKindBattery12v => 'Bateria de 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Fluido de freio';

  @override
  String get assetsReminderKindService => 'Revisão';

  @override
  String get assetsReminderKindCustom => 'Lembrete';

  @override
  String get assetsReminderWarranty => 'Garantia vencendo';

  @override
  String get assetsReminderInsurance => 'Renovação do seguro';

  @override
  String get assetsDueBadge => 'vence agora';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'em $days dias',
      one: 'em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'faltam $km km',
      one: 'falta 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Configurar agenda de manutenção';

  @override
  String get assetsApplyTemplatesSub =>
      'Adiciona lembretes padrão (troca de óleo, pneus, inspeção…) conforme o tipo de combustível deste veículo.';

  @override
  String get assetsApplyTemplatesDone =>
      'Lembretes de manutenção agendados — aparecerão aqui conforme as datas se aproximarem.';

  @override
  String get assetsRemindersEmpty => 'Ainda não há lembretes.';

  @override
  String get assetsRecordsEmpty => 'Ainda não há registros.';

  @override
  String get assetsRecordAdd => 'Adicionar registro';

  @override
  String get assetsRecordTypeService => 'Revisão';

  @override
  String get assetsRecordTypeFuel => 'Combustível';

  @override
  String get assetsRecordTypeCharge => 'Recarga';

  @override
  String get assetsRecordTypeInsurance => 'Seguro';

  @override
  String get assetsRecordTypeTax => 'Imposto';

  @override
  String get assetsRecordTypeRepair => 'Reparo';

  @override
  String get assetsRecordTypeInspection => 'Inspeção';

  @override
  String get assetsRecordTypeOther => 'Outro';

  @override
  String get assetsRecordFieldAmount => 'Valor (opcional)';

  @override
  String get assetsRecordFieldDate => 'Data';

  @override
  String get assetsRecordFieldOdometer => 'Odômetro (km, opcional)';

  @override
  String get assetsRecordFieldEnergy => 'Energia (kWh, opcional)';

  @override
  String get assetsRecordFieldNote => 'Nota (opcional)';

  @override
  String get assetsDeleteConfirmTitle => 'Excluir ativo?';

  @override
  String get assetsDeleteConfirmBody =>
      'Isso também excluirá seus registros e lembretes. Não pode ser desfeito.';

  @override
  String get assetsDeleteConfirmConfirm => 'Excluir';

  @override
  String get assetsDeleteConfirmCancel => 'Cancelar';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Excluir registro?';

  @override
  String get assetsRecordDeleteConfirmBody => 'Isso não pode ser desfeito.';

  @override
  String get assetsMileageUpdate => 'Atualizar quilometragem';

  @override
  String get assetsMileageUpdateField => 'Quilometragem atual (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Registrar também como despesa em Finanças';

  @override
  String get assetsRecordFinanceSnack =>
      'Registro adicionado · Registrado em Finanças';

  @override
  String get assetsRecordBridgedTag => 'Em Finanças';

  @override
  String get assetsDueNotifTitle =>
      'Um dos seus ativos tem uma data se aproximando';

  @override
  String get assetsDueNotifBody =>
      'Confira seus lembretes — nada é registrado sem você.';

  @override
  String get importTitle => 'Importar dados';

  @override
  String get importIntro =>
      'Seus dados são seus. Traga um arquivo exportado de outro app — você verá e aprovará cada linha antes de qualquer dado entrar no LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formatos compatíveis: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV genérico';

  @override
  String get importPickFile => 'Escolher arquivo';

  @override
  String get importDrivvoUnsupported =>
      'Não foi possível verificar a variante deste arquivo do Drivvo — compartilhe conosco e adicionaremos suporte.';

  @override
  String get importGenericPreviewTitle => 'Primeiras 5 linhas';

  @override
  String get importHasHeader => 'A primeira linha é um cabeçalho';

  @override
  String get importColumnDate => 'Data *';

  @override
  String get importColumnAmount => 'Valor *';

  @override
  String get importColumnType => 'Tipo';

  @override
  String get importColumnCategory => 'Categoria';

  @override
  String get importColumnNote => 'Nota';

  @override
  String get importColumnNone => 'Nenhum';

  @override
  String importColumnGeneric(int index) {
    return 'Coluna $index';
  }

  @override
  String get importPreviewButton => 'Prévia';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read linhas lidas · $errors erros';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Linha $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Não foi possível ler a data';

  @override
  String get importReasonBadNumber => 'Não foi possível ler o número';

  @override
  String get importReasonMissingField => 'Falta um campo obrigatório';

  @override
  String get importReasonUnknownMood => 'Rótulo de humor não reconhecido';

  @override
  String get importReasonEmptyRow => 'Linha vazia';

  @override
  String get importReasonTooFewColumns => 'Colunas insuficientes';

  @override
  String get importWarnMultiVehicle =>
      'Este arquivo tem mais de um veículo — somente os registros do primeiro veículo foram lidos.';

  @override
  String importFormatDetected(String format) {
    return 'Formato: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV genérico';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Veículo de destino';

  @override
  String get importTargetVehicleMissing =>
      'Adicione um veículo em Ativos primeiro — linhas de combustível e custo precisam de um destino.';

  @override
  String get importTargetVehicleMissingCta => 'Ir para Ativos';

  @override
  String get importTargetHabitsTitle => 'Mapeamento de hábitos';

  @override
  String get importSkipHabit => 'Pular';

  @override
  String get importIncludeDuplicates => 'Adicionar também duplicados';

  @override
  String get importIncludeDuplicatesWarn =>
      'As linhas duplicadas também serão gravadas — os totais diários podem ficar inflados.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply para gravar · $duplicate duplicadas · $noTarget sem destino';
  }

  @override
  String get importDecisionApply => 'Aplicar';

  @override
  String get importDecisionDuplicate => 'Duplicado';

  @override
  String get importDecisionNoTarget => 'Sem destino';

  @override
  String get importApplyCta => 'Importar';

  @override
  String get importResultTitle => 'Importação concluída';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written gravadas · $duplicates duplicadas ignoradas · $noTarget linhas sem destino ignoradas';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts gravados';
  }

  @override
  String get importKindFinanceExpense => 'despesas';

  @override
  String get importKindFinanceIncome => 'registros de receita';

  @override
  String get importKindMood => 'registros de humor';

  @override
  String get importKindFuelRecord => 'registros de combustível';

  @override
  String get importKindCostRecord => 'registros de despesas';

  @override
  String get importKindHabitCheck => 'marcações de hábitos';

  @override
  String get importDoneCta => 'Concluído';

  @override
  String get importRestartCta => 'Importar outro arquivo';

  @override
  String get settingsRowImportTitle => 'Importar dados';

  @override
  String get settingsRowImportSub =>
      'Importe dados do Fuelio, Daylio, Loop ou de um arquivo CSV';

  @override
  String get yourDataNoLockIn =>
      'Seus dados são seus: exporte quando quiser ou importe de outro app.';

  @override
  String get exportNoLockInIntro =>
      'Sem aprisionamento: tudo o que você exportar aqui é seu para guardar.';

  @override
  String get importMoodMapTitle => 'Associe seus rótulos de humor';

  @override
  String get importMoodMapSub =>
      'Este arquivo usa rótulos personalizados de humor que não reconhecemos por padrão. Associe cada um a um nível ou pule.';

  @override
  String get importMoodMapSkip => 'Pular';

  @override
  String get importMoodLevel1 => '1 Péssimo';

  @override
  String get importMoodLevel2 => '2 Mal';

  @override
  String get importMoodLevel3 => '3 Mais ou menos';

  @override
  String get importMoodLevel4 => '4 Bem';

  @override
  String get importMoodLevel5 => '5 Incrível';

  @override
  String get importMoodMapContinue => 'Continuar';

  @override
  String get importDecimalSep => 'Separador decimal';

  @override
  String get importDecimalSepAuto => 'Automático';

  @override
  String get importDecimalSepDot => 'Ponto (1234.56)';

  @override
  String get importDecimalSepComma => 'Vírgula (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Número ambíguo — escolha um separador decimal';

  @override
  String get importWarnMultiMood =>
      'Alguns dias tinham mais de um registro de humor — apenas o último do arquivo foi mantido.';

  @override
  String get coursesTitle => 'Cursos';

  @override
  String get coursesEmpty =>
      'Ainda não há cursos. Adicione o primeiro — escola, um curso online ou um livro que esteja estudando.';

  @override
  String get coursesEmptyCta => 'Adicionar curso';

  @override
  String get booksAddCta => 'Adicionar livro';

  @override
  String get booksEditTitle => 'Editar livro';

  @override
  String get courseFormAddTitle => 'Adicionar curso';

  @override
  String get courseFormEditTitle => 'Editar curso';

  @override
  String get courseFormFieldName => 'Nome';

  @override
  String get courseFormFieldPlatform => 'Plataforma (opcional)';

  @override
  String get courseFormFieldStartDate => 'Data de início';

  @override
  String get courseFormFieldEndDate => 'Data de término (opcional)';

  @override
  String get courseFormFieldProgress => 'Progresso (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL do certificado (opcional)';

  @override
  String get courseFormSave => 'Salvar';

  @override
  String get courseFormValidationNameRequired => 'O nome é obrigatório';

  @override
  String get courseFormValidationCertificateUrl =>
      'Insira um link válido (começando com http:// ou https://)';

  @override
  String get courseFormValidationEndDate =>
      'A data de término não pode ser anterior à data de início';

  @override
  String get courseTypeSchool => 'Escola';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Estudo autônomo';

  @override
  String get courseTypeBook => 'Livro';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Abrir certificado';

  @override
  String get coursesDeleteConfirmTitle => 'Excluir curso?';

  @override
  String get coursesDeleteConfirmBody => 'Isso não pode ser desfeito.';

  @override
  String get coursesDeleteConfirmConfirm => 'Excluir';

  @override
  String get coursesDeleteConfirmCancel => 'Cancelar';

  @override
  String get daySummaryPrefix => 'Hoje:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aulas',
      one: '1 aula',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '1 rotina',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '1 treino',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Não foi possível confirmar sua assinatura';

  @override
  String get entitlementRepairBody =>
      'Não foi possível verificar esta assinatura para sua conta. Entre na conta LifeOS usada na compra e tente novamente. Se o problema continuar, entre em contato com o suporte.';

  @override
  String get entitlementRepairAction => 'Tentar verificar novamente';

  @override
  String get entitlementRepairBusy => 'Verificando…';

  @override
  String get providerKeysTitle => 'Chaves de provedores';

  @override
  String get providerKeysSubtitle =>
      'Gerencie o acesso a provedores no armazenamento seguro do dispositivo';

  @override
  String get providerStateNotConfigured => 'Não configurado';

  @override
  String get providerStateStoredUnverified => 'Armazenada sem verificação';

  @override
  String get providerStateActiveVerified => 'Ativa e verificada';

  @override
  String get providerStateAccessDisabled => 'Acesso desativado';

  @override
  String get providerStateStorageUnavailable => 'Armazenamento indisponível';

  @override
  String get providerKeyFieldLabel => 'Chave do provedor';

  @override
  String get providerSaveUnverified => 'Salvar sem verificar';

  @override
  String get providerVerify => 'Verificar';

  @override
  String get providerRemoveKey => 'Remover chave';

  @override
  String get providerKeyRemoved => 'Chave removida';

  @override
  String get providerKeyRemovalIncomplete =>
      'Acesso ao provedor desativado; remoção segura incompleta';

  @override
  String get v6AppearanceTitle => 'Aparência';

  @override
  String get v6ReduceGlass => 'Reduzir efeito de vidro';

  @override
  String get v6ReduceGlassHelp =>
      'Use superfícies opacas para facilitar a leitura.';

  @override
  String get v6ReduceMotion => 'Reduzir movimento';

  @override
  String get v6AppearanceSaveFailed =>
      'Não foi possível salvar a preferência. Tente novamente.';

  @override
  String get v6DailyFlow => 'Fluxo diário';

  @override
  String get v6Mood => 'Humor';

  @override
  String v6OpenArea(String area) {
    return 'Ferramentas de $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Adicionar um registro em $area';
  }

  @override
  String get v6RecordsUnavailable => 'Não foi possível carregar os registros';

  @override
  String get v6TodayRecords => 'Registros de hoje';

  @override
  String get v6Pending => 'Lembretes pendentes';

  @override
  String get v6JournalFocus => 'Adicionar uma nota';

  @override
  String get v6Tasks => 'Tarefas';

  @override
  String get v6Inventory => 'Inventário';

  @override
  String get v6Study => 'Estudo';

  @override
  String get v6NoRecords => 'Ainda não há registros';

  @override
  String get nightBootPreparing => 'Preparando seu espaço…';

  @override
  String get nightBootMigrating => 'Atualizando dados locais…';

  @override
  String get nightBootMigrationHint => 'Isso pode levar alguns segundos.';

  @override
  String get nightBootSecurity => 'Preparando armazenamento seguro…';

  @override
  String get nightBootKeepOpen => 'Mantenha o LifeOS aberto.';

  @override
  String get todayCaptureUncertain =>
      'Alguns registros podem ter sido salvos. Confira seus registros antes de inserir uma captura corrigida. Este rascunho não será enviado novamente.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Não foi possível abrir a confirmação. Nada foi salvo; seu rascunho está pronto para tentar de novo.';

  @override
  String get brainZReportPreviewTitle => 'Revise antes de salvar';

  @override
  String get brainZReportPreviewBody =>
      'Nada foi salvo. Confira os valores e selecione as novas medições para salvar. As medições existentes e os registros de Hoje permanecem inalterados.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Já há uma medição registrada para este dia. Ela será preservada e não será adicionada novamente.';

  @override
  String get brainZReportRejected =>
      'Algumas medições têm unidades não compatíveis ou dados conflitantes e foram deixadas de fora. Confira-as no registro original.';

  @override
  String get brainZReportConfirmSelected => 'Salvar medições selecionadas';

  @override
  String get brainZReportDiscardPreview => 'Descartar prévia';

  @override
  String get brainZReportUndoSaved => 'Desfazer este salvamento';

  @override
  String get brainZReportUndoScope =>
      'Você pode desfazer este salvamento enquanto esta tela estiver aberta, desde que os registros não tenham mudado.';

  @override
  String get brainZReportReviewFailed =>
      'Não foi possível concluir o salvamento ou desfazê-lo. Os dados existentes foram preservados. Revise novamente; se os registros mudaram, confira-os no registro original.';

  @override
  String get brainZReportSaveUndone =>
      'Este salvamento foi desfeito. Seus registros anteriores não mudaram.';

  @override
  String get aiGatewayTitle => 'IA ONLINE';

  @override
  String get aiGatewayDescription =>
      'A IA online usa uma aprovação separada para cada texto. Somente o texto que você aprova é enviado ao provedor de IA; se você não usar a IA, nada é compartilhado. O servidor controla os limites diários e a disponibilidade. O registro manual funciona sem IA.';

  @override
  String get aiGatewayStatusAvailable => 'A IA online está disponível.';

  @override
  String get aiGatewayStatusUnavailable =>
      'A IA online está indisponível no momento.';

  @override
  String get aiGatewayUnavailable =>
      'A IA está indisponível ou sua sessão precisa de atenção. Seu texto foi mantido. Você pode usar o registro manual.';

  @override
  String get aiGatewayPaused =>
      'A IA está pausada do nosso lado por um tempo. Seu texto foi mantido e nada foi contado. Você pode usar a entrada manual.';

  @override
  String get aiGatewayLimit =>
      'O limite de uso da IA foi atingido. Seu texto foi mantido. O registro manual continua disponível.';

  @override
  String get aiShareTitle => 'Compartilhar este texto com a IA?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Este texto será enviado pelo servidor do LifeOS para $provider, modelo $model, para transformá-lo em registros que você pode revisar ou para responder à sua pergunta. O texto pode incluir informações de saúde ou outras informações pessoais sensíveis que você escreveu e será transferido para os Estados Unidos e processado lá. Nenhum outro registro, áudio ou foto é adicionado. O LifeOS não armazena o texto nem a resposta da IA em seu servidor; a Anthropic os retém de acordo com seus termos comerciais. De acordo com os termos comerciais da Anthropic, eles não são usados para treinar modelos. Depois de enviado, o texto não pode ser recuperado. Limite diário: $limit solicitações de IA. Revise o texto abaixo.';
  }

  @override
  String get aiShareSend => 'Consinto, enviar';

  @override
  String get aiShareConsentLabel =>
      'Consinto explicitamente que este texto, incluindo eventuais informações de saúde, seja processado pela Anthropic nos EUA para esta solicitação.';

  @override
  String get aiSharePrivacyLink => 'Política de privacidade';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (EUA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Com base apenas na sua pergunta. Seu histórico salvo não foi compartilhado.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Os valores desta resposta não vêm dos seus registros e podem estar errados. Use “Perguntar aos meus registros” para seus próprios dados.';

  @override
  String get aiGatewayReviewRequired =>
      'O resultado anterior da IA é desconhecido. Seu texto foi mantido. Você poderá enviar uma nova solicitação de IA em cerca de dez minutos. Você ainda pode adicionar registros manualmente.';

  @override
  String get aiGatewayNotRetryable =>
      'O resultado anterior para este texto é desconhecido, então ele ainda não pode ser enviado novamente. Seu texto foi mantido. Tente de novo em cerca de dez minutos ou adicione o registro manualmente.';

  @override
  String get aiGatewayModelRefused =>
      'A IA não respondeu a esta solicitação. Seu texto foi mantido.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'A resposta da IA não pôde ser usada. Seu texto foi mantido; você pode tentar de novo mais tarde.';

  @override
  String get supportSummaryTitle => 'Resumo para suporte';

  @override
  String get supportSummaryDescription =>
      'Revise o resumo antes de copiar. Ele inclui as versões do aplicativo e da compilação, o sistema operacional, a data e hora de geração em UTC, a versão do esquema de dados e os códigos salvos de status da sincronização. Valores ausentes permanecem desconhecidos. Logs e conteúdo pessoal não são incluídos. Nada é enviado automaticamente.';

  @override
  String get supportSummaryGenerate => 'Criar resumo';

  @override
  String get supportSummaryRefresh => 'Atualizar resumo';

  @override
  String get supportSummaryCopy => 'Copiar resumo';

  @override
  String get supportSummaryCopied => 'Resumo copiado';

  @override
  String get supportSummaryCopyFailed =>
      'Não foi possível copiar o resumo. Tente novamente.';

  @override
  String get supportSummaryGenerateFailed =>
      'Não foi possível criar o resumo. Tente novamente.';

  @override
  String get legalPrivacyS4P2 =>
      'O diário por voz e o Z-Report podem usar o reconhecimento de fala do sistema. Dependendo do dispositivo, do sistema operacional e das configurações, o provedor do serviço de fala pode processar o áudio pela rede. A disponibilidade e o processamento inteiramente no dispositivo não são garantidos. Você pode optar por digitar.';

  @override
  String get healthPss10CollectionPaused =>
      'Novos questionários PSS-10 estão temporariamente indisponíveis enquanto as permissões de uso e as versões em cada idioma são revisadas. Os registros existentes permanecem inalterados. Outras formas de acompanhar o estresse continuam disponíveis.';

  @override
  String get financeManualPendingNotice =>
      'Um registro anterior pode estar incompleto. Retome-o ou escolha “Finanças · Nova transação” para iniciar um registro separado.';

  @override
  String get financeManualResumeButton => 'Retomar registro';

  @override
  String get settingsReauthTitle => 'Entre novamente para sua segurança';

  @override
  String get settingsReauthBody =>
      'Para excluir sua conta, seu último login precisa ter sido feito nos últimos 10 minutos. Entre novamente com esta conta. Sua conta não foi excluída.';

  @override
  String get settingsReauthButton => 'Entrar novamente';

  @override
  String get settingsReauthButtonSemantics =>
      'Entrar novamente para continuar a exclusão da sua conta';

  @override
  String get settingsReauthCancelled =>
      'O login não foi concluído. Sua conta não foi excluída.';

  @override
  String get settingsReauthOtherAccount =>
      'Você entrou com outra conta, então a exclusão não continuou. Nenhuma conta foi excluída.';

  @override
  String get settingsReauthStillRequired =>
      'Não foi possível confirmar que seu login é recente. Sua conta não foi excluída. Tente novamente.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Não é possível verificar uma exclusão segura específica desta conta no momento. A conta e os registros locais não foram excluídos.';

  @override
  String get todayStressComputationHeader =>
      'ÍNDICE DE ESTRESSE — COMO É CALCULADO\n\nPontuação = Σ (peso × valor normalizado) × 100';

  @override
  String todayStressComputationFactor(
    String name,
    String suffix,
    String raw,
    String formula,
    String normalized,
    String weight,
    String contribution,
  ) {
    return '▸ $name$suffix\n   Valor bruto: $raw\n   $formula\n   Normalizado: $normalized\n   Peso: $weight\n   Contribuição: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nPontuação = $score/100 ($level)\n\nReferências\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Saúde: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g de proteína';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml de água';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h de sono';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min de cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'treino ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Investimento';

  @override
  String get aiSummaryTxWithdraw => 'Saque';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Estudo: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alinhamento: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Não entendido: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'méd.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Idade';

  @override
  String get healthCardioFactorSystolic => 'Pressão arterial sistólica';

  @override
  String get healthCardioFactorTotalCholesterol => 'Colesterol total';

  @override
  String get healthCardioFactorMaleSex => 'Sexo masculino';

  @override
  String get healthCardioFactorSmoking => 'Tabagismo atual';

  @override
  String get receiptScanAction => 'Escanear recibo';

  @override
  String get receiptScanRationaleTitle => 'Escanear um recibo';

  @override
  String get receiptScanRationaleBody =>
      'A câmera abre apenas para esta leitura. O recibo é lido no seu dispositivo; a imagem não é salva nem enviada para lugar nenhum. O valor, a data e o estabelecimento encontrados são mostrados para você confirmar.';

  @override
  String get receiptScanContinue => 'Continuar';

  @override
  String get receiptScanCancel => 'Cancelar';

  @override
  String get receiptScanUnavailable =>
      'A leitura de recibos não está disponível agora. Você pode digitar o valor.';

  @override
  String get receiptScanNoTotal =>
      'Nenhum total encontrado neste recibo. Tente de novo com o recibo inteiro visível ou digite o valor.';

  @override
  String get receiptScanFallbackLabel => 'Recibo';

  @override
  String receiptScanSheetDated(String date) {
    return 'Data do recibo: $date. A imagem foi lida no seu dispositivo e não foi guardada.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'O recibo não tem uma data clara; o registro será salvo em $date. A imagem foi lida no seu dispositivo e não foi guardada.';
  }

  @override
  String get mcpSettingsTitle => 'Conecte seu cliente de IA';

  @override
  String get mcpSettingsSub =>
      'Acesso somente leitura para seu próprio app de IA';

  @override
  String get mcpIntro =>
      'Dê ao seu próprio app de IA (Claude, ChatGPT e outros) acesso somente leitura a um resumo das categorias que você escolher.';

  @override
  String get mcpConsent =>
      'Com esta conexão, um resumo das categorias escolhidas fica criptografado no servidor. Quando seu cliente de IA pergunta, o servidor o abre só naquele momento e não o guarda. Qualquer pessoa com o token pode ler este resumo; não compartilhe.';

  @override
  String get mcpLabelField => 'Nome da conexão';

  @override
  String get mcpCategoriesLabel => 'Categorias';

  @override
  String get mcpCategoryOffHint => 'Desativada na memória do mentor';

  @override
  String get mcpDurationLabel => 'Duração';

  @override
  String mcpDurationDays(int days) {
    return '$days dias';
  }

  @override
  String get mcpCreate => 'Criar conexão';

  @override
  String get mcpNoCategory => 'Escolha pelo menos uma categoria.';

  @override
  String get mcpTokenOnceTitle => 'Copie seu token agora';

  @override
  String get mcpTokenOnceBody =>
      'Este token não será mostrado de novo. Qualquer pessoa que o tenha pode ler o resumo; não compartilhe.';

  @override
  String get mcpCopy => 'Copiar';

  @override
  String get mcpCopied => 'Copiado';

  @override
  String get mcpDone => 'Pronto';

  @override
  String get mcpConnections => 'Suas conexões';

  @override
  String mcpExpires(String date) {
    return 'Termina em $date';
  }

  @override
  String get mcpRevoked => 'Revogada';

  @override
  String get mcpRevoke => 'Revogar';

  @override
  String get mcpAccessLog => 'Registro de acesso';

  @override
  String get mcpAccessLogEmpty => 'Nenhum acesso ainda.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    return '$tool · $category · $count itens';
  }

  @override
  String get mcpUnavailable => 'O servidor de conexão ainda não está pronto.';

  @override
  String get aiReportEmailAction => 'Enviar ao suporte por e-mail';

  @override
  String get aiReportIncludeAnswer => 'Incluir o texto da resposta';

  @override
  String get aiReportEmailSubject => 'Denúncia de resposta de IA do LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Nenhum app de e-mail encontrado. Escreva para $email.';
  }

  @override
  String get crisisTitle => 'Você não está sozinho';

  @override
  String get crisisBody =>
      'Obrigado por escrever isso. O LifeOS não pode ajudar em uma emergência, e este texto não foi enviado à IA. Se você estiver em perigo imediato, ligue para o número de emergência local. Abaixo você encontra uma linha de apoio gratuita e confidencial no seu país.';

  @override
  String get crisisFindHelpline => 'Encontrar uma linha de apoio';

  @override
  String get crisisClose => 'Fechar';

  @override
  String get settingsRowCoachingTitle => 'Orientação';

  @override
  String get settingsRowCoachingSub => 'Escolha o tom da orientação';

  @override
  String get settingsRowMemoryTitle => 'Memória';

  @override
  String get settingsRowMemorySub =>
      'O que o LifeOS lembra dos seus registros confirmados';

  @override
  String get settingsMemoryHeroNoAi => 'O que o LifeOS lembra.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Ainda não há uma relação consistente entre $a e $b nos seus registros.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Chat temporário: o servidor do LifeOS não guarda este texto nem uma impressão digital dele. Para o seu limite diário de IA guarda só, desta solicitação, a conta, o identificador, a sessão, o horário, o tipo, o plano, a tabela de preços, o tamanho em tokens, o custo e se ela terminou.';

  @override
  String dataGoesTo(String places) {
    return 'Para onde vai: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'este telefone';

  @override
  String get dataPlaceLifeosServer => 'o servidor do LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, o provedor da IA on-line';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'pelo servidor do LifeOS para a IA on-line, só em um texto que você aprova a cada vez';

  @override
  String get dataPlaceCrashService =>
      'Sentry, o serviço de relatórios de falhas';

  @override
  String get dataPlaceExternalTool =>
      'a ferramenta de IA externa que você conecta';

  @override
  String get aiMadeTag => 'Feito por IA';

  @override
  String get dataPlaceSpeechService =>
      'o serviço de reconhecimento de voz do telefone, que pode processar sua voz on-line';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'o provedor da IA on-line, informado antes de cada envio';

  @override
  String get mcpConsentNeeded =>
      'O acesso de IA externa está desativado, então nada foi enviado. Ative-o primeiro em Permissões.';

  @override
  String aiShareHistoryNote(int count) {
    return 'As últimas $count mensagens desta conversa (suas perguntas e as respostas da IA) também são enviadas como contexto. O LifeOS não as guarda no servidor.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Com base apenas nesta conversa. Seus registros salvos não foram compartilhados.';

  @override
  String get brainChatNew => 'Nova conversa';

  @override
  String get brainChatDeviceOnly =>
      'Esta conversa fica apenas na memória deste dispositivo. Ela não é salva nem sincronizada.';

  @override
  String get xferFeatureName => 'Vou trocar de celular';

  @override
  String get xferNewPhoneEntry => 'Tenho um backup do meu celular antigo';

  @override
  String get xferSettingsSub =>
      'Leve seus dados para um novo celular com um arquivo criptografado';

  @override
  String get xferExportIntro =>
      'Isso cria um arquivo criptografado com seus dados e um código. Passe o arquivo para o novo celular e digite o código lá. Nada sai deste celular, a menos que você compartilhe o arquivo.';

  @override
  String get xferExportCreate => 'Criar arquivo de transferência';

  @override
  String get xferExportWorking => 'Preparando seu arquivo…';

  @override
  String get xferExportCodeTitle => 'Seu código de transferência';

  @override
  String get xferExportCodeNote =>
      'Anote este código ou guarde-o em um lugar seguro. O arquivo não pode ser aberto sem ele, e o app não guarda o código. Não envie o código junto com o arquivo.';

  @override
  String get xferExportShare => 'Compartilhar o arquivo';

  @override
  String xferExportErrKeys(String contact) {
    return 'Não foi possível ler a chave de segurança deste celular, então nada foi empacotado. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Não foi possível abrir seus dados para empacotá-los. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Não foi possível fazer agora uma cópia consistente dos seus dados. Nada foi alterado. Feche outros apps e tente novamente.';

  @override
  String get xferExportErrVerify =>
      'Não foi possível verificar a cópia, então nenhum arquivo foi criado. Nada foi alterado. Tente novamente.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Este celular tem um arquivo de dados que esta versão não consegue empacotar com segurança, por isso o arquivo de transferência não foi criado: um arquivo com dados faltando seria pior do que nenhum. Seus dados neste celular continuam intactos. Entre em contato com $contact e ajudaremos você a transferi-los.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Não foi possível criar o arquivo de transferência. Nada foi alterado. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferContactSupport => 'Falar com o suporte';

  @override
  String get xferRestoreIntro =>
      'Escolha o arquivo de transferência que você criou no celular antigo e digite o código dele. Isso só funciona em um celular que ainda não tenha dados do LifeOS.';

  @override
  String get xferRestorePickFile => 'Escolher arquivo de transferência';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Arquivo: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Código de transferência';

  @override
  String get xferRestoreStart => 'Levar meus dados para este celular';

  @override
  String get xferRestoreWorking =>
      'Verificando o arquivo e movendo seus dados…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Isso não parece um código de transferência. Confira e tente novamente.';

  @override
  String get xferRestoreErrWrong =>
      'O código está errado ou o arquivo está danificado. Nada foi alterado neste celular. Confira o código e o arquivo.';

  @override
  String get xferRestoreErrNotPackage =>
      'Este não é um arquivo de transferência do LifeOS. Nada foi alterado.';

  @override
  String get xferRestoreErrNewer =>
      'Este arquivo foi criado por uma versão mais recente do LifeOS. Atualize o app neste celular e tente novamente. Nada foi alterado.';

  @override
  String get xferRestoreErrDamaged =>
      'O arquivo está incompleto ou danificado. Copie-o novamente do celular antigo. Nada foi alterado.';

  @override
  String get xferRestoreErrHasData =>
      'Este celular já tem dados do LifeOS, então nada foi substituído. A transferência de dados só funciona em um celular sem dados.';

  @override
  String get xferRestoreErrStorage =>
      'Não foi possível ler agora o armazenamento seguro do celular. Nada foi alterado. Tente novamente em instantes.';

  @override
  String get xferRestoreErrPlacement =>
      'A transferência dos seus dados foi interrompida. Seus arquivos estão seguros. Feche o LifeOS completamente e abra-o de novo; ela continuará.';

  @override
  String get xferRestoreErrPending =>
      'Já há uma transferência em andamento. Feche o LifeOS completamente e abra-o de novo para continuá-la.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Não foi possível mover seus dados. Nada foi excluído. Tente novamente; se continuar acontecendo, entre em contato com $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Seus dados estão neste celular';

  @override
  String get xferRestoreDoneBody =>
      'Feche o LifeOS completamente e abra-o de novo para continuar.';

  @override
  String get xferRestoreAsideNote =>
      'Os arquivos deste celular que não puderam ser lidos foram colocados de lado, não excluídos.';

  @override
  String get xferResumeFailedTitle => 'A transferência foi interrompida';

  @override
  String get xferResumeFailedBody =>
      'O LifeOS não conseguiu terminar de mover seus dados. Nada foi excluído. Você pode tentar novamente ou desistir desta transferência e abrir o app normalmente.';

  @override
  String get xferResumeAbandon => 'Desistir desta transferência';

  @override
  String get xferLegacyTitle => 'Backups antigos sem criptografia';

  @override
  String xferLegacyBody(int count) {
    return 'Arquivos de backup antigos de versões anteriores: $count. Eles estão guardados neste celular sem criptografia e contêm registros em texto simples.';
  }

  @override
  String get todayPriorityTitle => 'Precisa de atenção';

  @override
  String get todayPriorityWhyNow => 'Por que agora';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$kind: atrasado há $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: hoje';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: amanhã';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$kind: em $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'A garantia termina hoje';

  @override
  String get todayPriorityWarrantyTomorrow => 'A garantia termina amanhã';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'A garantia termina em $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'O que você escreveu';

  @override
  String get todayPrioritySheetType => 'Tipo';

  @override
  String get todayPrioritySheetDate => 'Data';

  @override
  String get todayPrioritySheetSource => 'Fonte';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmado em';

  @override
  String get todayPrioritySourceUserManual => 'Digitado por você';

  @override
  String get todayPrioritySourceImportCsv => 'Importação de CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Dados de saúde';

  @override
  String get todayPrioritySourceCalendar => 'Calendário';

  @override
  String get todayPrioritySourcePhotoOcr => 'Leitura de foto';

  @override
  String get todayPrioritySourceParsedAi => 'Lido do seu texto';

  @override
  String xferLegacyHint(String feature) {
    return 'Quer guardar uma cópia? Primeiro crie um arquivo criptografado com “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Excluir';

  @override
  String get xferLegacyKeep => 'Manter por enquanto';

  @override
  String get xferLegacyConfirmTitle => 'Excluir os arquivos de backup antigos?';

  @override
  String get xferLegacyConfirmBody =>
      'Eles serão excluídos deste celular e não poderão ser recuperados.';

  @override
  String get xferLegacyDeleted => 'Arquivos de backup antigos excluídos.';

  @override
  String get xferLegacyShared =>
      'Esses arquivos também podem conter registros de outras pessoas que usaram o aplicativo neste celular.';

  @override
  String get xferLegacyOnlyCopy =>
      'Um desses arquivos pode conter registros que não estão no aplicativo. Se você o excluir, esses registros serão perdidos para sempre.';

  @override
  String get xferLegacyReview => 'Ver';

  @override
  String get xferLegacyDeleteFailed =>
      'Não foi possível excluir os arquivos de backup antigos. Tente novamente.';

  @override
  String get xferDeviceBackupNotice =>
      'O backup do seu celular (iCloud ou Google) não inclui seus dados do LifeOS. Antes de trocar de celular, crie aqui um arquivo de transferência. As linhas do diário de gratidão ainda não estão nesse arquivo.';

  @override
  String xferBackupNotice(String feature) {
    return 'Novos backups em texto simples não são mais criados. Para fazer backup ou levar seus dados, use “$feature” em Configurações.';
  }

  @override
  String get memoryAskEntry => 'Perguntar aos meus registros';

  @override
  String get memoryAskHint => 'ex.: Quais contas venciam no mês passado?';

  @override
  String get memoryAskSend => 'Perguntar';

  @override
  String get memoryNotUnderstood =>
      'Não entendi. Você pode perguntar coisas como:';

  @override
  String get memoryExampleBill => 'Quais contas venciam no mês passado?';

  @override
  String get memoryExampleWarranty => 'Tenho alguma garantia perto de acabar?';

  @override
  String get memoryExampleAppointment => 'Tenho compromissos esta semana?';

  @override
  String get memoryUnreadable =>
      'Não consegui ler seus registros agora, então não posso responder. Tente de novo mais tarde.';

  @override
  String get memoryUnsupported =>
      'Ainda não consigo responder isso com seus registros. Gastos, receitas, totais e dados de saúde não estão incluídos.';

  @override
  String get memoryTopicBill => 'conta';

  @override
  String get memoryTopicAppointment => 'compromisso';

  @override
  String get memoryTopicWarranty => 'garantia';

  @override
  String get memoryPeriodAll => 'Todas as datas';

  @override
  String get memoryPeriodToday => 'Hoje';

  @override
  String get memoryPeriodTomorrow => 'Amanhã';

  @override
  String get memoryPeriodThisWeek => 'Esta semana';

  @override
  String get memoryPeriodLastWeek => 'Semana passada';

  @override
  String get memoryPeriodThisMonth => 'Este mês';

  @override
  String get memoryPeriodLastMonth => 'Mês passado';

  @override
  String get memoryPeriodUpcoming => 'Próximos (de hoje até 30 dias depois)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Próximos $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Últimos $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Período: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros ($topic)',
      one: '1 registro ($topic)',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Sim';

  @override
  String memoryNoneInRange(String topic) {
    return 'Você não tem registros confirmados ($topic) neste período.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Você ainda não confirmou registros ($topic), então não sei.';
  }

  @override
  String get memoryLimitsTitle => 'Limites';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Só contam os registros que você confirmou.';

  @override
  String get memoryLimitBillNoPayment =>
      'As contas não guardam o status de pagamento, então não sei dizer quais foram pagas.';

  @override
  String get memoryLimitWarrantyEnd =>
      'A data salva de uma garantia é tratada como a data de término.';

  @override
  String get memorySourcesTitle => 'Registros de origem';

  @override
  String get memoryItemAmount => 'Valor';

  @override
  String get settingsStreakShowTitle => 'Mostrar sequências';

  @override
  String get settingsStreakShowSub =>
      'Desativado por padrão. Um único dia perdido não quebra a sequência.';

  @override
  String get settingsStreakPauseTitle => 'Pausar sequências';

  @override
  String get settingsStreakPauseSub =>
      'Dias pausados não quebram nem contam para sua sequência. Desative para retomar.';

  @override
  String get todayFocusTitle => 'Prioridades de Hoje';

  @override
  String get todayFocusSub => 'Escolha o que vem primeiro em Hoje';

  @override
  String get todayFocusIntro =>
      'Escolha o que você quer ver primeiro em Hoje. Se deixar vazio, Hoje usa a ordem geral.';

  @override
  String get todayFocusAreaBills => 'Faturas';

  @override
  String get todayFocusAreaAppointments => 'Compromissos';

  @override
  String get todayFocusAreaWarranties => 'Garantias';

  @override
  String get todayFocusGeneralHint =>
      'Nenhuma escolha: Hoje usa a ordem geral.';

  @override
  String get todayFocusSave => 'Salvar';

  @override
  String get todayFocusSaved => 'Prioridades salvas';

  @override
  String get todayFocusOnbTitle => 'O que Hoje deve destacar? (opcional)';

  @override
  String get nehirAxisPast => 'Passado';

  @override
  String get nehirAxisNow => 'Agora';

  @override
  String get nehirAxisFuture => 'Em breve';

  @override
  String get nehirAxisDayEnd => 'Fim do dia';

  @override
  String get nehirAxisTimed => 'Com horário';

  @override
  String nehirTomorrowRows(int n) {
    return 'Amanhã · $n itens';
  }

  @override
  String get nehirTomorrowNone => 'Amanhã · nada planejado';

  @override
  String get nehirEmptyPlan => 'Nada planejado para hoje.';

  @override
  String get nehirSaySomething => 'Você pode dizer:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'Algum aparelho com a garantia vencendo em breve?';

  @override
  String get nehirMood => 'Humor';

  @override
  String get nehirJournalHint => 'Diário… o que você tem em mente?';

  @override
  String get nehirJournalSave => 'Salvar';

  @override
  String get nehirJournalSaved => 'Diário salvo';

  @override
  String get nehirJournalReadOnly =>
      'O diário só pode ser escrito hoje; este dia é somente leitura.';

  @override
  String get nehirJournalNone => 'Não há diário para este dia.';

  @override
  String get nehirMore => 'Mais';

  @override
  String get nehirArchive => 'Arquivo — dias passados';

  @override
  String get nehirPrograms => 'Programas';

  @override
  String get nehirAiJournal => 'Diário com IA';

  @override
  String get nehirZReport => 'Relatório Z';

  @override
  String get nehirQuickTooltip => 'Registro rápido';

  @override
  String get nehirQuickTitle => 'Registro rápido';

  @override
  String get nehirQuickNote =>
      'Entrada manual. Caminho principal: conte ou pergunte.';

  @override
  String get nehirSummaryTitle => 'Resumo do dia';

  @override
  String get nehirSummaryNone => 'Nada registrado neste dia.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rotinas: $done de $total concluídas';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Registros confirmados: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Água: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Água';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'A água só pode ser adicionada hoje.';

  @override
  String get nehirJumpTomorrow => 'Amanhã';

  @override
  String get nehirJumpNextWeek => 'Próxima semana';

  @override
  String get nehirJumpNextMonth => 'Próximo mês';

  @override
  String get nehirJumpClose => 'Fechar';

  @override
  String get nehirPrevMonth => 'Mês anterior';

  @override
  String get nehirNextMonth => 'Próximo mês';

  @override
  String get nehirPrevWeek => 'Semana anterior';

  @override
  String get nehirNextWeek => 'Próxima semana';

  @override
  String get nehirWeeklySummary => 'Resumo semanal';

  @override
  String get nehirMonthlyDigest => 'Resumo mensal';

  @override
  String get nehirCellToday => 'hoje';

  @override
  String get nehirAmendKeepsOld =>
      'O valor antigo permanece no histórico de edições.';

  @override
  String get nehirAmendSaved =>
      'Correção salva; o valor antigo está no histórico.';

  @override
  String get nehirAmendFailed =>
      'Não foi possível salvar a correção; o registro não mudou.';

  @override
  String get nehirAmendNotForKind =>
      'Registros de medições e de finanças também são gravados em outras telas, por isso não podem ser corrigidos aqui; edite-os na tela correspondente.';

  @override
  String get nehirAmendFuture =>
      'Um registro concluído (recibo) não pode ser movido para uma data futura.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações hoje',
      one: '1 transação hoje',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros de saúde hoje',
      one: '1 registro de saúde hoje',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas ativas',
      one: '1 rotina ativa',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Abre a tela da área existente; seus registros continuam onde estão.';

  @override
  String get importPdfFormatNote =>
      'Extratos em PDF com texto selecionável também são lidos no seu dispositivo; PDFs digitalizados não são compatíveis.';

  @override
  String get importPdfNoText =>
      'Nenhum texto encontrado neste PDF. Ele pode ser uma digitalização, e o LifeOS não faz OCR.';

  @override
  String get importPdfNoRows =>
      'Nenhuma linha com data e valor foi encontrada neste PDF.';

  @override
  String get importPdfEncrypted =>
      'Este PDF está protegido por senha ou criptografado; remova a proteção e tente novamente.';

  @override
  String get importPdfUnreadable =>
      'Não foi possível ler este PDF; o arquivo pode estar danificado.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Este PDF tem mais de $max páginas; divida-o e tente novamente.';
  }

  @override
  String get nehirChangesTitle => 'Mudanças';

  @override
  String get nehirChangesPeriodLabel => 'Período';

  @override
  String get nehirChangesPeriodWeek => 'Última semana';

  @override
  String get nehirChangesPeriodMonth => 'Este mês';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias com registros neste período',
      one: '1 dia com registros neste período',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Fonte: registros de medições';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fonte: $count dias em comum',
      one: 'Fonte: 1 dia em comum',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Confiança: contada a partir dos registros';

  @override
  String get nehirChangesConfStrong => 'Confiança: alta';

  @override
  String get nehirChangesConfCandidate => 'Confiança: candidata';

  @override
  String get nehirChangesRelationLabel => 'Possível relação (não causal)';

  @override
  String get nehirChangesNoDiff =>
      'A comparação com o período anterior ainda não está disponível; aqui aparece apenas o que pode ser contado a partir dos registros.';

  @override
  String get nehirChangesEmpty =>
      'Não há registros para mostrar neste período. Eles aparecem aqui conforme você adiciona registros.';

  @override
  String get nehirChangesMismatchLabel => 'Inconsistência';

  @override
  String get lifeStringsChatAdd => 'Adicionar no chat';

  @override
  String get lifeStringsChatReply => 'Responder no chat';

  @override
  String get lifeStringsChatFix => 'Corrigir no chat';

  @override
  String get lifeStringsChatAsk => 'Perguntar no chat';

  @override
  String get lifeStringsNotMedical => 'Isto não é aconselhamento médico.';

  @override
  String get lifeStringsNotInvestment =>
      'Isto não é aconselhamento de investimento.';

  @override
  String get lifeStringsCorrelationNote =>
      'Os padrões são correlações, não causas. Não é um diagnóstico nem um conselho, apenas um sinal que vale a pena acompanhar.';

  @override
  String get lifeStringsToday => 'Hoje';

  @override
  String get lifeStringsGoalsLabel => 'Metas de hoje';

  @override
  String get lifeStringsSearch => 'Buscar';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tarefas concluídas: $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Tarefas diárias';

  @override
  String get lifeStringsWaterName => 'Água';

  @override
  String get lifeStringsCaloriesIn => 'Calorias consumidas';

  @override
  String lifeStringsTasksValue(int done, int total) {
    return '$done / $total tarefas';
  }

  @override
  String get lifeStringsRoutines => 'Rotinas';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total concluídas';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Ainda não há rotinas.';

  @override
  String get lifeStringsTasksTitle => 'Tarefas de hoje';

  @override
  String get lifeStringsDiscover => 'Descobrir';

  @override
  String lifeStringsAreaCount(int n) {
    return '$n áreas';
  }

  @override
  String get lifeStringsInsights => 'Percepções';

  @override
  String get lifeStringsPatternsTag => 'Padrão';

  @override
  String get lifeStringsInsightTag => 'Percepção';

  @override
  String get lifeStringsSuggestionTag => 'Sugestão';

  @override
  String get yasamStringsSections => 'Sections';

  @override
  String get yasamStringsAlignmentBarLabel => 'Today\'s alignment';

  @override
  String get yasamStringsGoalIntroTitle => 'Goal setting has left the screen';

  @override
  String get yasamStringsGoalIntroBody =>
      'Setting goals by chat is coming soon. For now this screen shows your saved goals.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Setting a goal is not a medical or psychological assessment. If you are thinking of harming yourself, chat points you to a helpline; in an emergency call your local emergency number.';

  @override
  String get yasamStringsGoalsSaved => 'Saved goals';

  @override
  String get yasamStringsGoalsNoneSaved => 'No saved goals yet.';

  @override
  String get yasamStringsHabitsTitle => 'Your habits';

  @override
  String get yasamStringsHabitsEmpty => 'No habits yet.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n d';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Done today';

  @override
  String get yasamStringsHabitNotYet => 'Not yet today';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Week $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Goals';

  @override
  String get yasamStringsQpEmptyBody => 'There is no plan for this quarter.';

  @override
  String get yasamStringsQpTimeline => 'Milestones';

  @override
  String get yasamStringsQpNoMilestones => 'No milestones yet.';

  @override
  String get benStringsSettingsTitle => 'Me';

  @override
  String get benStringsForget => 'Forget';

  @override
  String get benStringsAddFact => 'Add';

  @override
  String get benStringsSelected => 'Selected';

  @override
  String get benStringsProfileSummaryLabel => 'Profile summary';

  @override
  String get benStringsSaving => 'Saving';

  @override
  String get benStringsPlanSelected => 'selected';

  @override
  String get benStringsPlanNotSelected => 'not selected';

  @override
  String get benStringsLastBackup => 'Last backup';

  @override
  String get benStringsNoBackupYet => 'No backup yet';

  @override
  String get benStringsOnThisDevice => 'On this device';

  @override
  String get benStringsDays7 => '7 days';

  @override
  String get benStringsDays30 => '30 days';

  @override
  String get benStringsArchivedSection => 'Archived';

  @override
  String get benStringsSupportSection => 'Support';

  @override
  String get benStringsExportSection => 'Export';

  @override
  String get benStringsLogsLevelSection => 'Level';

  @override
  String get benStringsLogsActionsSection => 'Actions';

  @override
  String get benStringsLogsEntriesSection => 'Entries';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Gratitude journal';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Last 7 days';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    return '$n notes';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Yesterday';

  @override
  String get yasamStringsGratitudeEmpty => 'No gratitude notes yet.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditation';

  @override
  String get yasamStringsBreathingScreenTitle => 'Breathing';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Lifestyle activities';

  @override
  String get yasamStringsStatusTodo => 'To do';

  @override
  String get yasamStringsStatusInProgress => 'In progress';

  @override
  String get yasamStringsStatusCompleted => 'Done';

  @override
  String get yasamStringsStatusDropped => 'Dropped';

  @override
  String get yasamStringsJournalNoEntry => 'No entry for today.';

  @override
  String get yasamStringsJournalRecent => 'Recent entries';

  @override
  String get yasamStringsJournalCaffeine => 'Caffeine (cups)';

  @override
  String get yasamStringsJournalAlcohol => 'Alcohol (units)';

  @override
  String get yasamStringsJournalScreen => 'Screen time';

  @override
  String get yasamStringsJournalOutdoor => 'Time outdoors';

  @override
  String get yasamStringsJournalSocial => 'Social contacts';

  @override
  String get yasamStringsJournalStress => 'Stress level';

  @override
  String get yasamStringsJournalNotes => 'Note';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m min';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '${h}h $r min';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '${h}h';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Character';

  @override
  String get yasamStringsVisionScreenTitle => 'Vision';

  @override
  String get yasamStringsVisionEmpty => 'No vision written yet.';

  @override
  String get yasamStringsAreaHealth => 'Health';

  @override
  String get yasamStringsAreaWealth => 'Money';

  @override
  String get yasamStringsAreaRelationships => 'Relationships';

  @override
  String get yasamStringsAreaGrowth => 'Growth';

  @override
  String get yasamStringsAreaContribution => 'Contribution';

  @override
  String get yasamStringsAreaLifestyle => 'Lifestyle';

  @override
  String get yasamStringsProjectScreenTitle => 'Project';

  @override
  String get yasamStringsProjectNoSteps => 'No steps yet.';

  @override
  String get yasamStringsProjectSteps => 'Steps';

  @override
  String get yasamStringsFreedomScreenTitle => 'Freedom calculator';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Applying a template by chat is coming soon.';

  @override
  String get financeForecastTitle => 'Próximos 30/90 dias';

  @override
  String get financeForecastRowSub => 'Estimativa a partir dos seus registros';

  @override
  String get financeForecastRange30 => '30 dias';

  @override
  String get financeForecastRange90 => '90 dias';

  @override
  String get financeForecastLoad => 'Assinaturas e contas';

  @override
  String get financeForecastIncome => 'Receitas previstas';

  @override
  String get financeForecastVar => 'Gastos do dia a dia estimados';

  @override
  String get financeForecastNet => 'Líquido';

  @override
  String financeForecastSkipped(int count) {
    return 'Fora da estimativa: $count (sem data ou período utilizável)';
  }

  @override
  String get financeForecastEmptyTitle => 'Ainda não há nada para estimar';

  @override
  String get financeForecastEmptyBody =>
      'Adicione assinaturas ou receitas com data de vencimento e alguns dias de gastos, e uma estimativa aparecerá aqui.';

  @override
  String get financeForecastDisclaimer =>
      'Isto é uma estimativa, não uma certeza. Baseia-se nos seus registros salvos e nos gastos anteriores.';

  @override
  String get financeForecastError => 'Não foi possível carregar a estimativa.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Intervalo provável: de $low a $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Um intervalo com base nos seus gastos do dia a dia nos últimos 90 dias. É uma estimativa, a realidade pode variar.';

  @override
  String get chatClose => 'Fechar chat';

  @override
  String get chatGuide =>
      'Escreva, diga ou fotografe o que você fez hoje; o LifeOS registra. Você também pode perguntar sobre seus registros aqui.';

  @override
  String get chatHint => 'Mensagem';

  @override
  String get chatHintAiOff => 'Escreva agora; processado depois';

  @override
  String get chatAiOffTitle => 'A IA está desativada agora';

  @override
  String get chatAiOffBody =>
      'Salvei o que você escreveu como nota. Quando a IA estiver ativada, vou transformá-la em registro e pedir sua aprovação.';

  @override
  String chatPending(int n) {
    return '$n nota(s) pendente(s)';
  }

  @override
  String chatPendingReady(int n) {
    return 'A IA está ativada. Transformo suas $n nota(s) pendente(s) em registros?';
  }

  @override
  String get chatProcessNow => 'Processar agora';

  @override
  String get chatAdd => 'Adicionar';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Recibo';

  @override
  String get chatGallery => 'Galeria';

  @override
  String get chatPhotoReceived =>
      'Recebi sua foto. A leitura de registros a partir de imagens ainda não está conectada; diga o que ela mostra e eu registro.';

  @override
  String get chatPhotoLost =>
      'Não foi possível guardar uma foto que você escolheu antes de o app fechar. Escolha de novo se ainda precisar.';

  @override
  String get chatTemporaryStart => 'Iniciar um chat temporário';

  @override
  String get chatTemporaryEnd => 'Encerrar o chat temporário';

  @override
  String get chatTemporaryBanner =>
      'Chat temporário: quando você sai, nada dele fica neste telefone. O que você mesmo salva fica, sem estas palavras.';

  @override
  String get chatTemporaryToPhone =>
      'Suas palavras não vão para ninguém: são lidas só neste telefone.';

  @override
  String get chatTemporaryToAi =>
      'Suas palavras vão para a IA on-line só quando você concorda para cada mensagem. O servidor do LifeOS não guarda texto nem uma impressão digital dele; para o seu limite diário guarda só, de cada solicitação, a conta, o identificador, a sessão, o horário, o tipo, o plano, a tabela de preços, o tamanho em tokens, o custo e se ela terminou.';

  @override
  String get chatTemporaryNotKept =>
      'Não guardado: um chat temporário não guarda nada para depois. Diga de novo em um chat normal se quiser salvar.';

  @override
  String get chatVoiceStart => 'Ditar';

  @override
  String get chatVoiceStop => 'Parar de ouvir';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatCandidates(int n) {
    return 'Encontrei $n registro(s). Vou salvá-los quando você aprovar:';
  }

  @override
  String get chatApprove => 'Aprovar';

  @override
  String get chatFix => 'Editar';

  @override
  String chatApplied(int n) {
    return '$n registro(s) salvo(s).';
  }

  @override
  String get chatNothingApplied =>
      'Não foi possível salvar nada. Seu texto foi mantido; tente novamente.';

  @override
  String get chatFixHint => 'Edite a mensagem e envie de novo.';

  @override
  String get chatFixKeptPending =>
      'A caixa já tem texto; sua nota pendente foi mantida.';

  @override
  String get chatDeleteNote => 'Excluir nota';

  @override
  String get chatNoRecords =>
      'Não consegui transformar isso em registro. Pode dar um pouco mais de detalhe?';

  @override
  String get chatThinking => 'Pensando…';

  @override
  String get chatUnknownRow => 'Não entendido';

  @override
  String get chatSaveFailed =>
      'Não consegui salvar a nota. Seu texto foi mantido; tente de novo.';

  @override
  String get chatTwinSkipped =>
      'Já existe um registro semelhante; não foi adicionado de novo.';

  @override
  String get chatFailedBeforeWrite =>
      'Não foi possível processar. Nada foi salvo.';

  @override
  String get chatKindWater => 'água';

  @override
  String get chatKindSleep => 'sono';

  @override
  String get chatKindExpense => 'despesa';

  @override
  String get chatKindIncome => 'receita';

  @override
  String get chatKindMood => 'humor';

  @override
  String get chatKindRecord => 'registro';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => 'R\$ 120 mercado';

  @override
  String get chatExampleIncome => 'R\$ 3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Preciso da quantidade exata para registrar ($names). Nenhum registro foi salvo; pode escrever de novo com a quantidade? Exemplo: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Você escreveu: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'A redação parece incerta (negada, passada ou futura?). Confira o texto original e aprove só se estiver certo.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (unidade não informada; salvo como $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valor de exame: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: valor não informado';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: o número não está claro (separador decimal?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: a unidade não é $unit; não converto unidades';
  }

  @override
  String chatAskLab(String parts) {
    return 'Um registro de exame precisa de valor e unidade claros. Nada foi salvo. $parts. Exemplo: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'manhã';

  @override
  String get chatTimingNoon => 'meio-dia';

  @override
  String get chatTimingEvening => 'noite';

  @override
  String get chatMedKindSupplement => 'Suplemento';

  @override
  String get chatMedKindMedication => 'Medicamento';

  @override
  String get chatFreqWeekly => 'semanal';

  @override
  String get chatFreqDaily => 'diário';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plano de $kind: $name · $dose · $freq$timing · início: hoje';
  }

  @override
  String chatMedExists(String name) {
    return '$name já está no seu plano; não foi adicionado de novo.';
  }

  @override
  String get chatHabitFreqDaily => 'todo dia';

  @override
  String chatHabitFreqWeekly(int n) {
    return '$n dias por semana';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Novo hábito: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'O hábito $name já existe; não foi adicionado de novo.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Hábito feito: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name já está marcado hoje; não escrevi nada.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nova meta: $title · valor-alvo: $target · área: vida';
  }

  @override
  String chatGoalExists(String title) {
    return 'A meta $title já está no plano; não foi adicionada de novo.';
  }

  @override
  String get chatGoalNoPlan =>
      'Não há plano trimestral ativo; crie um primeiro (ex.: create 2026 Q4 plan). Não escrevi nada.';

  @override
  String get chatGoalPlanFull =>
      'O plano ativo já tem 4 metas; não adicionei outra.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plano trimestral: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'jan–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'abr–jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'jul–set $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'out–dez $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Já existe um plano para $title (ou um sobreposto); não foi adicionado de novo.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Diário de gratidão (hoje, linha $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'O diário de gratidão de hoje já tem 3 linhas; não sobrescrevi.';

  @override
  String get chatGratitudeExists =>
      'Essa linha já está no diário de gratidão de hoje; não foi adicionada de novo.';

  @override
  String chatMixedLife(String parts) {
    return 'Há mais de uma entrada em uma só mensagem; não escrevi nenhuma. Envie estas separadamente: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: dose não informada';
  }

  @override
  String get chatAskMedNoName => 'nome não informado';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: frequência não informada (diária / semanal)';
  }

  @override
  String get chatAskHabitNoName => 'nome do hábito não informado';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: quantos dias por semana (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'não encontrei um hábito com esse nome';

  @override
  String get chatAskGoalNoName => 'nome da meta não informado';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: o valor-alvo não está escrito como um único número (ex.: 12 livros)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'qual trimestre? (ex.: create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'texto de gratidão não informado (ex.: gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Faltam alguns detalhes. Nada foi salvo. $parts. Exemplo: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: pense no último mês. Vou fazer 10 perguntas; responda a cada uma com um número de 0 a 4 ou com as palavras ($scale). Escreva \"cancel\" para parar. Isto não é um diagnóstico nem uma interpretação médica.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pergunta $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Não consegui ler isso como resposta; nada foi salvo. Escreva um número de 0 a 4 ou uma das opções. Vou repetir a mesma pergunta.';

  @override
  String get chatPssCancelled => 'PSS-10 cancelado. Nada foi salvo.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 concluído. Total: $total/40. Vou salvar quando você aprovar:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Item $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (os itens 4, 5, 7 e 8 têm pontuação invertida)';
  }

  @override
  String get chatEditKindMed => 'plano de medicamento/suplemento';

  @override
  String get chatEditKindHabit => 'hábito';

  @override
  String get chatEditKindGoal => 'meta';

  @override
  String get chatEditKindGratitude => 'linha de gratidão';

  @override
  String get chatEditKindWater => 'registro de água';

  @override
  String get chatEditKindSleep => 'registro de sono';

  @override
  String get chatEditKindExpense => 'registro de despesa';

  @override
  String get chatEditKindIncome => 'registro de receita';

  @override
  String get chatEditKindMood => 'registro de humor';

  @override
  String get chatEditKindLab => 'registro de exame';

  @override
  String get chatEditKindPlan => 'plano trimestral';

  @override
  String get chatEditAnyKind => 'registro editável';

  @override
  String get chatEditBulk =>
      'Não excluo em massa. Indique um registro (ex.: “delete the last medication”) ou apague todos os dados em Ajustes. Não excluí nada.';

  @override
  String get chatEditLastUntracked =>
      'O último registro que escrevi é de um tipo que não posso excluir pelo chat (água, sono, despesa, humor, exames…); não excluí nenhum outro. Exclua-o na tela correspondente. Não alterei nada.';

  @override
  String get chatEditMulti =>
      'Você citou mais de um tipo; qual? Diga um só tipo. Não alterei nada.';

  @override
  String get chatEditNeedKind =>
      'O que devo corrigir? Diga o tipo (ex.: “make the goal 12”, “make the dose 10 mg”). Não alterei nada.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Não posso excluir $kind pelo chat: ele é gravado em vários lugares e não pode ser revertido com segurança. Exclua-o na tela correspondente. Não alterei nada.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Não posso corrigir $kind pelo chat: ele é gravado em vários lugares e não pode ser revertido com segurança. Corrija-o na tela correspondente. Não alterei nada.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Não encontrei nenhum item ($kind) que eu tenha escrito pelo chat nesta sessão. Não alterei nada.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Há mais de um registro; qual devo excluir? Responda com um número ou nome (ou “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Há mais de um registro; qual devo corrigir? Responda com um número ou nome (ou “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Não entendi a escolha; não alterei nada. Diga de novo se quiser.';

  @override
  String get chatEditCancelled => 'Certo, cancelado; não alterei nada.';

  @override
  String get chatEditChanged =>
      'Esse registro não existe mais ou mudou desde então; não mexi nele.';

  @override
  String get chatEditHabitHasLogs =>
      'Este hábito tem dias marcados; excluí-lo os apagaria de forma irreversível. Exclua-o na tela de Hábitos. Não mexi nele.';

  @override
  String get chatEditGoalProgress =>
      'Esta meta tem progresso; excluí-la o apagaria. Exclua-a na tela de Metas. Não mexi nela.';

  @override
  String get chatEditNeedDose =>
      'Escreva a nova dose com a unidade (ex.: “make the dose 10 mg”). Não alterei nada.';

  @override
  String get chatEditNeedNumber =>
      'Escreva o novo valor como um único número (ex.: “make the goal 12”). Não alterei nada.';

  @override
  String get chatEditDeleteTitle =>
      'Você confirma a exclusão deste registro? Não dá para desfazer:';

  @override
  String get chatEditFixTitle => 'Você confirma esta alteração?';

  @override
  String get chatConfirmDelete => 'Excluir';

  @override
  String get chatConfirmFix => 'Alterar';

  @override
  String get chatCancelEdit => 'Cancelar';

  @override
  String get chatDeletedOk => 'Excluído.';

  @override
  String get chatFixedOk => 'Alterado.';

  @override
  String get chatEditNotDone =>
      'Nada mudou: o registro não existe mais ou mudou desde então.';

  @override
  String chatDelRow(String item) {
    return 'Será excluído: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Dado de saúde: removido permanentemente do seu plano de medicação. Isto não é aconselhamento médico; fale com seu médico antes de parar um medicamento.';

  @override
  String get chatDelTracesRow =>
      'Tudo o que deriva dele (totais do dia, registros associados) é excluído em conjunto. Não dá para desfazer.';

  @override
  String get chatEditBlocked =>
      'Não excluí nada: no mesmo registro há uma nota ou fatores seus. Exclua pela tela dele.';

  @override
  String get chatEraseUnfinished =>
      'A exclusão começou, mas não terminou. O restante continua na próxima vez que o app for aberto.';

  @override
  String get chatEraseNotStarted =>
      'Não consegui iniciar a exclusão; nada foi excluído. Você pode tentar de novo.';

  @override
  String get chatEraseGone =>
      'Este registro não existe mais ou foi alterado depois.';

  @override
  String chatFixRow(String item, String to) {
    return 'Vai mudar: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Filme / série';

  @override
  String get chatLifestyleCatRead => 'Livro';

  @override
  String get chatLifestyleCatPlay => 'Jogo';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'concluído';

  @override
  String get chatLifestyleStatusProgress => 'em andamento';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lista de estilo de vida: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” já está na sua lista de estilo de vida; não adicionei de novo.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Não entendi o título, então não salvei nada. Exemplo: assisti Severance · comecei a ler Dune · hobby: xadrez';

  @override
  String get chatEditKindLifestyle => 'registro de estilo de vida';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Não consigo editar um registro de estilo de vida pelo chat. Exclua e adicione de novo com os dados certos. Não alterei nada.';

  @override
  String get backupFileUnusable =>
      'Não foi possível usar este arquivo de backup. Verifique o arquivo e tente novamente.';

  @override
  String get fullExportRowTitle => 'Baixar todos os meus dados (legíveis)';

  @override
  String get fullExportIntro =>
      'Receba um arquivo ZIP com todos os seus dados em arquivos simples e legíveis. Serve para ler seus dados e levá-los para outro lugar; ele não pode ser restaurado no app.';

  @override
  String get fullExportWarning =>
      'Este arquivo não é criptografado. Ele contém seus dados de saúde e finanças. Tenha cuidado com onde o salva e para quem o envia.';

  @override
  String get fullExportButton => 'Criar e compartilhar o arquivo';

  @override
  String get fullExportWorking => 'Preparando seu arquivo…';

  @override
  String get fullExportError =>
      'Não foi possível criar o arquivo. Nada foi alterado. Tente novamente.';

  @override
  String get fullExportReadme =>
      'LifeOS - exportação legível de todos os seus dados\n==================================================\nEste ZIP é uma cópia simples e SEM CRIPTOGRAFIA dos seus dados, feita para você poder lê-los e levá-los para outro lugar. Ele contém informações de saúde e finanças: guarde-o com cuidado.\n- manifest.json lista cada arquivo, o número de linhas e o que ficou de fora e por quê.\n- db/<tabela>.json: um array JSON por tabela do banco de dados.\n- boxes/<caixa>.json: um array JSON de pares de chave e valor por caixa de armazenamento do app.\n- Segredos, chaves, caches e registros do sistema NÃO estão incluídos (veja o manifesto).\n- Este arquivo não pode ser restaurado no app. Para isso, use o arquivo de transferência criptografado.\n';

  @override
  String get consentTitle => 'Permissões';

  @override
  String get consentRequiredBadge => 'Necessário para esta solicitação';

  @override
  String get consentAiTitle => 'Envio para a IA';

  @override
  String get consentAiBody =>
      'O texto que você escreve é enviado pelo servidor do LifeOS ao provedor de IA para responder a você ou transformá-lo em registros. Ele pode incluir dados de saúde ou outras informações sensíveis que você escreveu e é processado nos Estados Unidos. Depois de enviado, não pode ser recuperado.';

  @override
  String get consentAiGrant => 'Permitir o envio para a IA';

  @override
  String get consentAiWithdraw => 'Retirar a permissão de IA';

  @override
  String get consentAiReconsent => 'Confirmar a permissão de IA novamente';

  @override
  String get consentHealthTitle => 'Dados de saúde';

  @override
  String get consentHealthBody =>
      'Você permite que os dados da sua plataforma de saúde sejam processados no app.';

  @override
  String get consentHealthGrant => 'Permitir dados de saúde';

  @override
  String get consentHealthWithdraw => 'Retirar a permissão de saúde';

  @override
  String get consentHealthReconsent =>
      'Confirmar a permissão de saúde novamente';

  @override
  String get consentCrashTitle => 'Relatórios de falhas';

  @override
  String get consentCrashBody =>
      'Quando o app falha, um relatório técnico sem conteúdo pessoal é enviado.';

  @override
  String get consentCrashGrant => 'Permitir relatórios de falhas';

  @override
  String get consentCrashWithdraw =>
      'Retirar a permissão de relatórios de falhas';

  @override
  String get consentCrashReconsent =>
      'Confirmar a permissão de relatórios de falhas novamente';

  @override
  String get consentExternalTitle => 'Acesso externo de IA';

  @override
  String get consentExternalBody =>
      'Você permite que uma ferramenta de IA externa acesse os resumos que escolher.';

  @override
  String get consentExternalGrant => 'Permitir acesso externo';

  @override
  String get consentExternalWithdraw => 'Retirar a permissão de acesso externo';

  @override
  String get consentExternalReconsent =>
      'Confirmar a permissão de acesso externo novamente';

  @override
  String get consentNotNow => 'Agora não';

  @override
  String get consentStatusNotAsked => 'Desativado';

  @override
  String get consentStatusGranted => 'Ativado';

  @override
  String get consentStatusWithdrawn => 'Retirado';

  @override
  String get consentStatusNeedsReconsent => 'O texto mudou, confirme novamente';

  @override
  String get consentStatusOtherAccount => 'Desativado para esta conta';

  @override
  String get consentScopeFinance => 'Textos de finanças';

  @override
  String get consentScopeRelationships => 'Notas de relacionamentos';

  @override
  String get consentAiTasksTitle => 'Recursos de IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Registros a partir do diário';

  @override
  String get consentTaskMetricsExtract => 'Registros a partir das medições';

  @override
  String get consentTaskOpen => 'Ativado';

  @override
  String get consentTaskClosed => 'Desativado';

  @override
  String get consentExtractionNeedsBoth =>
      'Este recurso precisa das permissões de saúde e de finanças juntas; se faltar uma, ele fica desativado.';

  @override
  String get consentGrantFinance => 'Permitir textos de finanças';

  @override
  String get consentGrantRelationships => 'Permitir notas de relacionamentos';

  @override
  String get consentOutcomeSignedOut =>
      'Entre primeiro para usar esta permissão.';

  @override
  String get consentOutcomeStorageFailed =>
      'Não foi possível salvar a decisão; a permissão não foi ativada.';

  @override
  String get consentOutcomeServerPending =>
      'Salvo, mas não chegou ao servidor; haverá nova tentativa quando o app for reaberto, quando você entrar de novo ou quando esta tela for aberta.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'A permissão foi desativada, mas o registro não pôde ser guardado; confira de novo quando o app for reaberto.';

  @override
  String get privacyConsentCardTitle => 'Permissões';

  @override
  String get privacyConsentCardBody =>
      'Veja e altere o que o LifeOS pode fazer com IA, dados de saúde, relatórios de falhas e acesso externo. Cada permissão é separada e fica desativada até você ativá-la.';

  @override
  String get privacyConsentCardButton => 'Gerenciar permissões';

  @override
  String get appFailureNetworkWhat =>
      'Você está offline, então não foi possível acessar a internet.';

  @override
  String get appFailureNetworkSafe =>
      'Seus dados estão seguros neste dispositivo.';

  @override
  String get appFailureNetworkAction =>
      'Verifique sua conexão e tente de novo.';

  @override
  String get appFailureSessionWhat => 'Sua sessão terminou.';

  @override
  String get appFailureSessionSafe =>
      'Nada do que você salvou aqui foi perdido.';

  @override
  String get appFailureSessionAction => 'Entre de novo para continuar.';

  @override
  String get appFailureRateLimitedWhat => 'Muitas solicitações em pouco tempo.';

  @override
  String get appFailureRateLimitedSafe =>
      'Seus dados estão seguros neste dispositivo.';

  @override
  String get appFailureRateLimitedAction =>
      'Aguarde um instante e tente de novo.';

  @override
  String get appFailureConflictWhat =>
      'Isto foi alterado em outro lugar ao mesmo tempo.';

  @override
  String get appFailureConflictSafe =>
      'As duas versões entraram em conflito; a versão deste dispositivo continua aqui.';

  @override
  String get appFailureConflictAction =>
      'Recarregue para ver a versão mais recente e refaça a alteração, se precisar.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Não conseguimos confirmar se a operação foi concluída.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Seu registro continua neste dispositivo.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Confira sua lista antes de repetir; ela pode já estar salva.';

  @override
  String get appFailureStorageWhat =>
      'Este dispositivo não conseguiu ler nem gravar o armazenamento protegido.';

  @override
  String get appFailureStorageSafe => 'Não apagamos nada.';

  @override
  String get appFailureStorageAction =>
      'Libere espaço ou reinicie o app e tente de novo.';

  @override
  String get appFailureValidationWhat => 'Alguns dados não são válidos.';

  @override
  String get appFailureValidationSafe =>
      'Nada foi salvo ainda e nada foi perdido.';

  @override
  String get appFailureValidationAction => 'Corrija os dados e tente de novo.';

  @override
  String get appFailureUnknownWhat => 'Algo inesperado deu errado.';

  @override
  String get appFailureUnknownSafe =>
      'Nada foi apagado; sua última alteração pode não ter sido salva.';

  @override
  String get appFailureUnknownAction =>
      'Reinicie o app. Se continuar, fale com o suporte.';

  @override
  String get consentCardTitle => 'Permissão necessária';

  @override
  String consentCardBody(String classes) {
    return 'Este pedido inclui dados destas áreas: $classes. Para enviar, é preciso permitir antes.';
  }

  @override
  String get consentCardOpen => 'Abrir permissões';

  @override
  String get consentCardClassNormal => 'geral';

  @override
  String get consentCardClassHealth => 'saúde';

  @override
  String get consentCardClassFinance => 'finanças';

  @override
  String get consentCardClassRelationships => 'relacionamentos';

  @override
  String get settingsGroupAccount => 'Conta';

  @override
  String get settingsGroupMyData => 'Meus dados';

  @override
  String get settingsGroupPrivacyConsent => 'Privacidade e consentimento';

  @override
  String get settingsGroupAppearanceLanguage => 'Aparência e idioma';

  @override
  String get settingsGroupSubscription => 'Assinatura';

  @override
  String get nehirTabToday => 'Hoje';

  @override
  String get nehirTabDiscover => 'Descobrir';

  @override
  String get nehirTabInsights => 'Análises';

  @override
  String get nehirTabMe => 'Eu';

  @override
  String get nehirZoomLabel => 'Visualização';

  @override
  String get nehirZoomDay => 'Dia';

  @override
  String get nehirZoomWeek => 'Semana';

  @override
  String get nehirZoomMonth => 'Mês';

  @override
  String get nehirTodayButton => 'Hoje';

  @override
  String get nehirGoToDate => 'Ir para a data';

  @override
  String get nehirPastInfo =>
      'Dia passado: somente visualização. Concluir/Pular só está disponível para hoje.';

  @override
  String get nehirFutureInfo =>
      'Dia futuro: somente visualização. Concluir/Pular só está disponível para hoje.';

  @override
  String get nehirStatusPlanned => 'Planejado';

  @override
  String get nehirStatusDetected => 'Detectado · aguardando confirmação';

  @override
  String get nehirStatusConfirmed => 'Confirmado';

  @override
  String get nehirStatusDone => 'Feito';

  @override
  String get nehirStatusDevice => 'Do dispositivo';

  @override
  String get nehirStatusSkipped => 'Pulado';

  @override
  String get nehirStatusPrefix => 'Situação';

  @override
  String get nehirComplete => 'Concluir';

  @override
  String get nehirSkip => 'Pular';

  @override
  String get nehirGroupUntimed => 'Qualquer hora';

  @override
  String get nehirEmptyDay => 'Nada registrado neste dia';

  @override
  String get nehirEmptyDayHint =>
      'Aparece aqui quando você adiciona uma rotina ou confirma um registro.';

  @override
  String get nehirEmptyWeek => 'Nada registrado nesta semana';

  @override
  String get nehirLoadError => 'Não foi possível ler os registros';

  @override
  String get nehirSourceManual => 'Inserido por você';

  @override
  String get nehirSourceImport => 'Importado';

  @override
  String get nehirSourceHealth => 'Dados de saúde';

  @override
  String get nehirSourceCalendar => 'Calendário';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Extraído do texto';

  @override
  String get nehirSourcePrefix => 'Origem';

  @override
  String get nehirRoutineSource => 'Rotina';

  @override
  String get nehirAreasTitle => 'Áreas';

  @override
  String get nehirAreaFinance => 'Finanças';

  @override
  String get nehirAreaHealth => 'Saúde';

  @override
  String get nehirAreaEducation => 'Estudos e trabalho';

  @override
  String get nehirAreaLife => 'Vida';

  @override
  String get nehirAreaAssets => 'Bens';

  @override
  String get nehirKindExpense => 'Despesa';

  @override
  String get nehirKindIncome => 'Receita';

  @override
  String get nehirKindWater => 'Água';

  @override
  String get nehirKindSleep => 'Sono';

  @override
  String get nehirKindCaffeine => 'Cafeína';

  @override
  String get nehirKindWorkout => 'Treino';

  @override
  String get nehirKindSteps => 'Passos';

  @override
  String get nehirKindMood => 'Humor';

  @override
  String get nehirKindBill => 'Conta';

  @override
  String get nehirKindAppointment => 'Compromisso';

  @override
  String get nehirKindWarranty => 'Garantia';

  @override
  String get nehirKindReceipt => 'Comprovante';

  @override
  String get nehirKindUnknown => 'Não reconhecido';

  @override
  String get nehirInputHint => 'Conte ou pergunte…';

  @override
  String get nehirSend => 'Enviar';

  @override
  String get nehirNotUnderstood =>
      'Não entendi. Escreva um registro (ex.: \"450 TL at the market today\") ou uma pergunta (ex.: \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Não consigo responder isso com seus registros locais. Você só pode perguntar sobre contas, compromissos e garantias confirmados.';

  @override
  String get nehirClose => 'Fechar';

  @override
  String get nehirAnswerSources => 'Registros de origem';

  @override
  String get nehirAskedLabel => 'Sua pergunta';

  @override
  String get nehirNoWriteNote => 'A pergunta não foi salva.';

  @override
  String nehirPendingTitle(int n) {
    return '$n aguardando confirmação';
  }

  @override
  String get nehirPendingNote =>
      'Rascunhos não são registros: até você confirmar, eles não entram em nenhum resumo. Eles permanecem quando o app é fechado.';

  @override
  String get nehirUnderstood => 'O que entendi';

  @override
  String get nehirFieldKind => 'Tipo';

  @override
  String get nehirFieldAmount => 'Valor';

  @override
  String get nehirFieldDate => 'Data';

  @override
  String get nehirDateMissing => 'Data? (não escolhida)';

  @override
  String get nehirDateAskHint =>
      'Este tipo precisa de uma data; escolha em Corrigir.';

  @override
  String get nehirDateIsSelectedDay => 'dia selecionado';

  @override
  String get nehirTimeNote =>
      'A hora não é guardada separadamente; fica no texto original.';

  @override
  String get nehirConfirm => 'Confirmar';

  @override
  String get nehirFix => 'Corrigir';

  @override
  String get nehirDiscard => 'Descartar';

  @override
  String get nehirCheckedLabel => 'Conferi, está certo';

  @override
  String get nehirLowConfidence => 'Baixa confiança: confira o valor e a data.';

  @override
  String get nehirDetectedNotDone =>
      'Apenas detectado; não é um registro até você confirmar.';

  @override
  String get nehirTwinTitle => 'Já existe um registro parecido.';

  @override
  String get nehirTwinAdd => 'Adicionar mesmo assim';

  @override
  String get nehirSavedDuplicate =>
      'Este registro já existia; não foi gravado de novo.';

  @override
  String get nehirRejectedWrite =>
      'Não foi possível salvar (valor inválido). Nada foi salvo.';

  @override
  String get nehirCurrencyMismatch =>
      'A moeda não corresponde ao seu perfil; nada foi salvo.';

  @override
  String get nehirCurrencyUnclear =>
      'Moeda não reconhecida (compatíveis: TRY, USD, EUR); não será salvo. Use Corrigir para alterar o texto.';

  @override
  String nehirCurrencyMismatchDetail(String textCode, String profileCode) {
    return 'Seu texto diz $textCode e seu perfil usa $profileCode; não é salvo sem trocar a unidade. Use Corrigir para alterar o valor ou o texto.';
  }

  @override
  String get nehirWriteError => 'Ocorreu um erro; o registro foi desfeito.';

  @override
  String get nehirSavedOk => 'Salvo.';

  @override
  String get nehirFutureMeasureNote =>
      'Sem registros em dia futuro, apenas planos: uma despesa ou medição real não é salva em dia futuro. Escolha hoje ou um dia passado.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Será salvo em $target.';
  }

  @override
  String get nehirFixTitle => 'Corrigir o registro';

  @override
  String get nehirAmountField => 'Valor / quantia';

  @override
  String get nehirPickDate => 'Escolher data';

  @override
  String get nehirSave => 'Salvar';

  @override
  String get nehirInvalidAmount => 'Digite um número válido.';

  @override
  String get nehirDetailTitle => 'Detalhes do registro';

  @override
  String get nehirDetailRaw => 'Texto original';

  @override
  String get nehirDetailConfirmedAt => 'Confirmado em';

  @override
  String get nehirDetailConfidence => 'Confiança';

  @override
  String get nehirDetailEdits => 'Histórico de correções';

  @override
  String get nehirDetailNoEdits => 'Sem correções';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'sem registros',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Tente de novo em cerca de $seconds segundos.',
      one: 'Tente de novo em cerca de 1 segundo.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Tente de novo em cerca de $minutes minutos.',
      one: 'Tente de novo em cerca de 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Uma pergunta';

  @override
  String smartQuestionShift(String metric) {
    return 'Hoje \"$metric\" parece diferente do habitual. Dá para adicionar uma nota no chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Hoje ainda não há registro de \"$metric\", mas na maioria dos dias há. Dá para adicionar no chat.';
  }

  @override
  String get smartQuestionAnswer => 'Abrir o chat';

  @override
  String get smartQuestionDismiss => 'Agora não';

  @override
  String get guestMemoryTitle =>
      'Mover a memória da área de convidado para sua conta?';

  @override
  String get guestMemoryWhat =>
      'Enquanto você usava este celular sem entrar em uma conta, o LifeOS criou uma memória na área de convidado: notas dos seus registros, as ligações entre elas e informações e análises sobre você.';

  @override
  String guestMemoryCount(int count) {
    return 'Itens que podem ser movidos: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Itens que ficam na área de convidado porque sua conta já tem o próprio registro da mesma coisa ou a memória dela está cheia: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Destino: esta conta';

  @override
  String guestMemoryToAccount(String account) {
    return 'Destino: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Se você mover, eles pertencerão só a esta conta e sairão da área de convidado. Não é possível desfazer.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Se você mantiver separados, nada muda. Você pode mover depois em Configurações, em “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Os registros de dinheiro ficam na área de convidado nos dois casos. As informações sobre dinheiro que estão na memória vão junto com ela.';

  @override
  String get guestMemoryRecordsHere =>
      'Se havia perfil, diário ou registros de saúde na área de convidado, eles já pertencem a esta conta.';

  @override
  String get guestMemoryRecordsStay =>
      'O perfil, o diário e os registros de saúde da área de convidado continuam lá.';

  @override
  String get guestMemoryKeep => 'Manter separados';

  @override
  String get guestMemoryMove => 'Mover para minha conta';

  @override
  String get guestMemoryMoved =>
      'A memória da área de convidado agora está na sua conta.';

  @override
  String get guestMemoryUnfinished =>
      'A mudança ainda não terminou. O LifeOS vai concluí-la sozinho.';

  @override
  String get guestMemoryNotMoved =>
      'Nada foi movido. Você pode tentar de novo em Configurações.';

  @override
  String get guestMemoryCardTitle => 'Memória na área de convidado';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price por mês';
  }

  @override
  String get pw2TermsRenewal =>
      'Renovação automática todo mês até você cancelar.';

  @override
  String get pw2TermsTrialEnd =>
      'Se a loja oferecer um teste gratuito, ao terminar ele se torna uma assinatura mensal paga, a menos que você cancele a tempo: pelo menos 24 horas antes do fim na App Store ou antes do fim no Google Play.';

  @override
  String get pw2TermsCancel =>
      'Você pode cancelar a qualquer momento em Assinaturas, na App Store ou no Google Play. Remover o app não cancela a assinatura.';

  @override
  String get pw2TermsImmediateStart =>
      'Ao comprar, você pede que o Premium comece imediatamente. Nos casos previstos em lei, talvez você não possa mais exercer o direito de arrependimento depois disso. Ficam ressalvados seus direitos imperativos.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Até $count solicitações de IA por dia.';
  }

  @override
  String get rk1Title => 'Seu código de recuperação';

  @override
  String get rk1Why =>
      'Com este código, você pode abrir seus dados sincronizados em um celular novo, mesmo que não tenha mais o antigo.';

  @override
  String get rk1Keep =>
      'Escreva o código em papel e guarde-o em um lugar separado do seu celular. Um gerenciador de senhas que você também consiga abrir sem este celular também serve.';

  @override
  String get rk1Avoid =>
      'Não faça captura de tela, não guarde o código em uma nota neste celular e não o envie a ninguém. Ninguém da nossa equipe pedirá esse código a você.';

  @override
  String get rk1Lost =>
      'Se você perder o código, mas seus dados ainda abrirem em um dos seus celulares, crie um novo código nele. Se também não tiver um celular assim, ninguém poderá abrir seus dados sincronizados, nem mesmo nós.';

  @override
  String get rk1Seen =>
      'Se outra pessoa pode ter visto o código, crie um novo imediatamente e altere a senha da sua conta. O código antigo ainda pode funcionar por pelo menos uma semana, mas somente junto com o acesso à sua conta. Se alguém já copiou seus dados, não é possível reaver essa cópia.';

  @override
  String get rk1Confirm =>
      'Digite o código mais uma vez para verificarmos se você o anotou corretamente. A sincronização só começa depois disso.';

  @override
  String get rk1Invalid =>
      'Isso não parece um código de recuperação. Confira e tente novamente.';

  @override
  String get rk1Newer =>
      'Este código foi criado em uma versão mais recente do LifeOS. Atualize o app neste celular e tente novamente.';

  @override
  String get syncNeedsPairing =>
      'Sua conta já tem dados criptografados. Para abri-los neste celular, aprove este celular em um celular que já sincroniza ou digite seu código de recuperação. Nada foi alterado nem enviado.';

  @override
  String get syncRootConflict =>
      'Este celular tem uma chave diferente da sua conta. A sincronização parou para que nada seja sobrescrito. Seus dados neste celular continuam aqui.';

  @override
  String get pairingCompareTitle => 'Adicionar um novo celular?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” pede para abrir seus dados sincronizados. Diga sim só se esse celular mostrar o mesmo código: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Este pedido já foi usado. Comece de novo no novo celular.';

  @override
  String get pairingRefusedExpired =>
      'Este pedido expirou. Comece de novo no novo celular.';

  @override
  String get pairingRefusedChanged =>
      'Algo mudou neste pedido, então nada foi compartilhado. Comece de novo no novo celular.';

  @override
  String get pairingRefusedForeign => 'Este pedido pertence a outra conta.';

  @override
  String get pairingRefusedRepeated =>
      'Este celular já tem acesso aos seus dados sincronizados.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Nada foi compartilhado porque os códigos não foram confirmados.';

  @override
  String get aiSourceFieldAmount => 'Valor';

  @override
  String get aiSourceFieldCurrency => 'Moeda';

  @override
  String get aiSourceFieldUnit => 'Unidade';

  @override
  String get aiSourceFieldType => 'Tipo';

  @override
  String get aiSourceFieldPerson => 'Pessoa';

  @override
  String get aiSourceFieldDay => 'Dia';

  @override
  String get aiSourceFieldTime => 'Hora';

  @override
  String aiSourceNotInText(String field) {
    return '$field: não está no seu texto';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirmar $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Não será salvo: esta parte dá ordens ao assistente';

  @override
  String get routePlanNotSaved =>
      'Isso parece um plano, então nada foi salvo. Escreva de novo quando tiver acontecido.';

  @override
  String get routeNegationNotSaved =>
      'Você disse que não aconteceu, então nada foi salvo.';

  @override
  String get routeChangeAsk =>
      'Para alterar um registro anterior, abra-o e corrija ou apague lá. Nada novo foi salvo.';

  @override
  String get routeQuestionOffline =>
      'Não consigo responder perguntas com a IA desligada. Nada da pergunta foi salvo.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Alongamento';

  @override
  String get storyWorkoutStrength => 'Força';

  @override
  String get storyWorkoutOther => 'Outro treino';

  @override
  String get storyMealBreakfast => 'Café da manhã';

  @override
  String get storyMealLunch => 'Almoço';

  @override
  String get storyMealDinner => 'Jantar';

  @override
  String get storyMealSnack => 'Lanche';

  @override
  String get storyBodyWeight => 'Peso';

  @override
  String get storyBodyFat => 'Gordura corporal';

  @override
  String get storyBodyWaist => 'Cintura';

  @override
  String get storyBodyHips => 'Quadril';

  @override
  String get storyBodyChest => 'Peito';

  @override
  String get storyBodyNeck => 'Pescoço';

  @override
  String get storyVitalsPulse => 'Pulso';

  @override
  String get storyVitalsRestingPulse => 'Pulso em repouso';

  @override
  String get storyVitalsPressure => 'Pressão arterial';

  @override
  String get srcStateNotConnected => 'Não conectado';

  @override
  String get srcStateReading => 'Lendo…';

  @override
  String get srcStateOk => 'Lido';

  @override
  String get srcStatePartial =>
      'Lido em parte: alguns tipos não são permitidos';

  @override
  String get srcStateRefused => 'Acesso recusado';

  @override
  String get srcStateRevoked => 'Acesso retirado';

  @override
  String get srcStateCancelled => 'Cancelado';

  @override
  String get srcStateError => 'Não foi possível ler';

  @override
  String get srcStatePaused => 'Pausado';

  @override
  String get srcNeverRead => 'Ainda não lido';

  @override
  String srcLastRead(String time) {
    return 'Última leitura: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Novos $newCount · Já salvos $known · Para conferir $conflicts · Não lidos $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Desfeitos por você: $count';
  }

  @override
  String get srcReadNow => 'Ler agora';

  @override
  String get srcPause => 'Pausar';

  @override
  String get srcForget => 'Esquecer';

  @override
  String get storyTrackerExists =>
      'Você já tem uma medição com este nome. Nada novo é adicionado.';

  @override
  String get storyTrackerUnitDiffers =>
      'Sua medição com este nome usa outra unidade. Confira a unidade.';

  @override
  String get storyTrackerUnchecked =>
      'Não foi possível ler suas medições agora, então esta ainda não pode ser adicionada.';

  @override
  String get storyTrackerLimit =>
      'Você atingiu o número de medições ativas. Arquive uma para adicionar outra.';

  @override
  String storyBubbleExample(String text) {
    return 'Exemplo, nada é salvo: $text';
  }

  @override
  String get storyBubbleClose => 'Fechar sugestão';

  @override
  String get storyOriginTitle => 'Das tuas palavras';

  @override
  String get storyOriginSaid => 'Nas tuas palavras';

  @override
  String get storyOriginFromSource => 'De uma fonte conectada';

  @override
  String get storyOriginInferred => 'O app preencheu alguns valores';

  @override
  String get storyOriginComputed =>
      'Criado pelo app a partir de outros registros';

  @override
  String get storyOriginUnconfirmed => 'Salvo sem perguntar';

  @override
  String get storyRoutineStateDone => 'Feito';

  @override
  String get storyRoutineStateSkipped => 'Ignorado';

  @override
  String get storyRoutineFreqDaily => 'Todos os dias';

  @override
  String get storyRoutineFreqWeekdays => 'Dias úteis';

  @override
  String get storyRoutineFreqDays => 'Certos dias';

  @override
  String get storyRoutineMinutesRange =>
      'Os minutos devem ser um número inteiro de 1 a 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Isso não é uma hora do dia.';

  @override
  String get storyRoutineDaysAsked => 'Que dias?';

  @override
  String get storyRoutineWhich =>
      'Qual rotina? Nenhuma das tuas corresponde a estas palavras.';

  @override
  String get stripSave => 'Salvar';

  @override
  String get stripDrop => 'Descartar';

  @override
  String get stripFix => 'Corrigir';

  @override
  String get stripUndo => 'Desfazer';

  @override
  String get stripSaveAgain => 'Salvar de novo';

  @override
  String get stripSaved => 'Salvo';

  @override
  String get stripSavedWithoutAsking => 'Salvo sem perguntar';

  @override
  String get stripDropped => 'Descartado, nada foi salvo';

  @override
  String get stripUndone => 'Desfeito';

  @override
  String get stripRefused =>
      'Não salvo: estes valores vieram de instruções, não do que você disse.';

  @override
  String get stripFailed =>
      'Ainda não salvo. Tente de novo; não pode ser salvo duas vezes.';

  @override
  String get stripAsked => 'não dito';

  @override
  String stripCheckField(String field) {
    return 'Verifique $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Outra leitura ($n de $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Já salvo: $summary';
  }

  @override
  String get stripKeepExisting => 'Manter o salvo';

  @override
  String get stripKeepBoth => 'Manter os dois';

  @override
  String get stripReplace => 'Substituir';

  @override
  String get stripCurrencyUnclear =>
      'A moeda não está clara, então nada foi salvo.';

  @override
  String stripFromSource(String source) {
    return 'De $source';
  }

  @override
  String get stripNoteDuplicate => 'Já foi salvo uma vez; nada novo foi salvo.';

  @override
  String get stripNoteForeignOwner =>
      'Outra conta está aberta agora; nada foi alterado.';

  @override
  String get stripNoteNoGate =>
      'Salvar aqui ainda não está pronto neste telefone; nada foi salvo.';

  @override
  String get stripNoteInterfered =>
      'Este registro mudou depois de salvo; nada foi desfeito.';

  @override
  String get stripNoteExpired => 'É tarde demais para desfazer aqui.';

  @override
  String get stripNoteRejected => 'Um valor não é válido; nada foi salvo.';

  @override
  String get stripNoteNotUnderstood => 'Não entendido; nada foi salvo disso.';

  @override
  String get stripKindExpense => 'Gasto';

  @override
  String get stripKindMeasure => 'Medição';

  @override
  String get stripFieldAmount => 'Valor';

  @override
  String get stripFieldDay => 'Dia';

  @override
  String get stripFieldTime => 'Hora';

  @override
  String get stripFieldValue => 'Medida';

  @override
  String get stripFieldNote => 'Nota';

  @override
  String get stripCurrency => 'Moeda';

  @override
  String get stripInvalid => 'Esse não é um valor válido.';

  @override
  String get stripFixCancel => 'Cancelar';

  @override
  String get stripFixDone => 'Pronto';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Desfeito: $n registros foram removidos.',
      one: 'Desfeito: 1 registro foi removido.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Enviar de novo';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Esta nota pode já estar salva (o app fechou enquanto salvava): \"$text\". Confira e depois envie de novo ou apague.';
  }

  @override
  String get stripKeepSeparately => 'Manter separado';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regra: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Movimentos salvos com estas palavras: $matching. Já nesta categoria: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'Em outra categoria, deixados como estão para você revisar: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Só os movimentos novos recebem esta categoria; os salvos não mudam.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Ainda não salva: primeiro veja a prévia desta regra.';

  @override
  String get storyFinanceRuleConflict =>
      'Estas palavras já vão para outra categoria. Mantenha primeiro uma só regra.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Diga uma loja ou uma palavra da nota; não se cria regra para todos os movimentos.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Orçamento: $category · $amount por mês';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Só o limite é salvo; seus gastos são contados a partir das suas movimentações.';

  @override
  String get storyBudgetMonthOnly =>
      'Os orçamentos são mensais. Informe o valor do mês; nada é convertido por você.';

  @override
  String storyBudgetExists(String category) {
    return '$category já tem um orçamento. Substitua ou mantenha; um segundo não é criado.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Meta de economia: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Salvo nas suas metas de dinheiro, não nas suas metas de vida.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Esta meta é mantida em $currency. Uma mudança em outra moeda não é feita e nada é convertido.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name já tem uma meta de economia. Substitua ou mantenha; uma segunda não é criada.';
  }

  @override
  String get storyCategoryExists =>
      'Você já tem uma categoria com este nome. Nada novo é adicionado.';

  @override
  String get storyCategoryUnchecked =>
      'Não foi possível ler suas categorias agora, então esta ainda não pode ser adicionada.';

  @override
  String get storyCategoryLimit =>
      'Você atingiu o número de categorias ativas. Arquive uma para adicionar outra.';

  @override
  String get storyPlanCategoryNotFound =>
      'Você não tem nenhuma categoria com este nome. Um plano só é adicionado a uma categoria que você já tem.';

  @override
  String get storyPlanUnchecked =>
      'Não foi possível ler suas categorias e planos agora, então este plano ainda não pode ser adicionado.';

  @override
  String get storyPlanExists =>
      'Você já tem este plano. Nada novo é adicionado.';

  @override
  String get settingsDeleteNotDoneTitle => 'Exclusão da conta não confirmada';

  @override
  String get settingsDeleteNotDoneBody =>
      'A exclusão no nosso servidor falhou ou não pôde ser confirmada. Seus registros neste telefone não foram apagados; só foram removidas as chaves que você mesmo tinha inserido para serviços de dados externos, então adicione-as de novo se as usar. Sua conta e os dados dela no nosso servidor muito provavelmente também continuam lá, a menos que o servidor já os tenha excluído total ou parcialmente antes de a conexão cair ou de a resposta chegar. Tente de novo mais tarde. Se continuar falhando, escreva para o suporte.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Não foi possível confirmar a exclusão. Seus dados neste celular ainda estão aqui por enquanto, mas podem ser apagados na próxima vez que o app abrir. Tente novamente. As chaves que você mesmo inseriu para serviços de dados externos podem já ter sido removidas.';

  @override
  String get ageGateEraseGuestData => 'Apagar meus dados neste celular';

  @override
  String get guestEraseDialogTitle => 'Apagar dados neste celular';

  @override
  String get guestEraseDialogIntro =>
      'Você não entrou em uma conta, então não há conta para excluir. Seus registros estão só neste celular. Se você apagá-los:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Seus registros no app neste celular são apagados, assim como as chaves que você mesmo inseriu para serviços de dados externos.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Os backups do próprio app neste celular também podem ser apagados.';

  @override
  String get guestEraseButton => 'Apagar';

  @override
  String get guestErasedSnack => 'Seus registros neste celular foram apagados.';

  @override
  String get guestEraseFailedSnack =>
      'A exclusão não terminou. Parte dos dados pode já ter sido apagada. Tente novamente.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Agora outra conta está conectada, por isso a exclusão não continuou.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Assinatura: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Uma renovação prevista, não um pagamento: nada é contado como gasto.';

  @override
  String storySubscriptionExists(String name) {
    return '$name já está salva. Substitua o valor e o dia ou mantenha; uma segunda não é criada.';
  }

  @override
  String get storySubscriptionNoDay =>
      'O dia da cobrança não foi dito; fica vazio até você informar.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Investimento: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Este é o valor que você informou. O LifeOS não busca nenhum preço de mercado.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Sua carteira é mantida em $currency. Informe o valor em $currency; nada é convertido.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name já está na sua carteira. Substitua o que você informou ou mantenha; um segundo não é criado.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Novo item: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantia de $name até $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Lembrete para $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Qual dos seus itens é? Nada é salvo até você escolher um.';

  @override
  String get storyAssetNoThing =>
      'Nenhum dos seus itens corresponde. Adicione o item primeiro; nada foi salvo.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name já tem este lembrete. Substitua a data ou mantenha-a; um segundo não é criado.';
  }

  @override
  String get storyStudyTypeCourse => 'Curso';

  @override
  String get storyStudyTypeBook => 'Livro';

  @override
  String get storyStudyNameTooLong =>
      'Este nome é longo demais. Use no máximo 80 caracteres.';

  @override
  String get srcErrSignRule =>
      'Escolha como este extrato mostra o dinheiro que sai: com um menos ou com um mais.';

  @override
  String get srcErrCurrency => 'Escolha a moeda deste extrato.';

  @override
  String get srcErrEncrypted =>
      'Este arquivo está protegido por senha. Nada foi lido.';

  @override
  String get srcErrNotStatement =>
      'Este arquivo não pôde ser lido como extrato. Nada mudou.';

  @override
  String get srcErrNoTextPdf =>
      'Este PDF não tem texto, parece uma digitalização. Nada foi lido.';

  @override
  String get srcErrTooLarge => 'Este arquivo é grande demais. Nada foi lido.';

  @override
  String get srcErrAccount => 'Escolha a conta a que pertence este extrato.';

  @override
  String get srcErrDateOrder =>
      'Escolha como as datas deste extrato estão escritas: primeiro o dia ou primeiro o mês.';

  @override
  String get storyTaskStateOpen => 'A fazer';

  @override
  String get storyTaskStateDone => 'Feito';

  @override
  String get storyTaskDayPast =>
      'Este dia é anterior ao dia em que você escreveu. Escolha esse dia ou um posterior.';

  @override
  String get storyTaskDayWeek =>
      'Este dia não está na semana indicada. Escolha um dia dessa semana.';

  @override
  String get storyTaskCloseOnly =>
      'Só é salvo se concluir uma das suas tarefas em aberto.';

  @override
  String get recordsPdfButton => 'Criar PDF legível';

  @override
  String get recordsPdfHint =>
      'Ou receba todos os seus registros em um único PDF para ler ou imprimir: agrupados por tipo e dia, grátis e sem criptografia.';

  @override
  String get recordsPdfExportRow =>
      'PDF legível de todos os meus registros (grátis)';

  @override
  String get recordsPdfTitle => 'Meus registros';

  @override
  String get recordsPdfFileIntro =>
      'Este arquivo contém seus próprios registros do LifeOS. Ele não é criptografado: guarde-o em um lugar seguro.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Criado em $date';
  }

  @override
  String get recordsPdfContents => 'Sumário';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '$count registro',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Perfil';

  @override
  String get recordsPdfGroupToday => 'Dias, notas e resumos';

  @override
  String get recordsPdfGroupRoutines => 'Rotinas e hábitos';

  @override
  String get recordsPdfGroupGoals => 'Metas';

  @override
  String get recordsPdfGroupHealth => 'Saúde';

  @override
  String get recordsPdfGroupNutrition => 'Nutrição';

  @override
  String get recordsPdfGroupEducation => 'Aprendizado';

  @override
  String get recordsPdfGroupFinance => 'Dinheiro';

  @override
  String get recordsPdfGroupBelongings => 'Bens e veículos';

  @override
  String get recordsPdfGroupMemory => 'Memória';

  @override
  String get recordsPdfGroupRecords => 'Registros';

  @override
  String get recordsPdfGroupSettings => 'Configurações';

  @override
  String get recordsPdfGroupHistory => 'Histórico e cópias guardadas';

  @override
  String get recordsPdfGroupOther => 'Outros registros';

  @override
  String get recordsPdfNoDate => 'Sem data';

  @override
  String get recordsPdfDeleted => 'Excluído';

  @override
  String get recordsPdfNotInFile => 'não está neste arquivo';

  @override
  String get recordsPdfBinary => 'conteúdo de arquivo (na exportação ZIP)';

  @override
  String get recordsPdfUnreadableValue =>
      'não pôde ser lido (na exportação ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Estes tipos ainda não têm lugar; seus registros estão em \"Outros registros\":';

  @override
  String get recordsPdfIncomplete =>
      'Estes tipos não puderam ser lidos e não estão neste arquivo:';

  @override
  String get recordsPdfYes => 'sim';

  @override
  String get recordsPdfNo => 'não';

  @override
  String get recordsPdfScriptNote =>
      'Parte do texto usa uma escrita que este PDF não consegue desenhar. A exportação ZIP legível a contém exatamente.';

  @override
  String searchTabRecords(int count) {
    return 'Histórico ($count)';
  }

  @override
  String get searchRecordGone => 'Este registro não pode mais ser exibido.';

  @override
  String get searchRecordRelated => 'Registros relacionados';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total destes registros: $amount';
  }

  @override
  String get storyHistoryOpen => 'Salvo a partir das suas palavras';

  @override
  String get storyHistoryTitle => 'Salvo a partir das suas palavras';

  @override
  String get storyHistoryEmpty =>
      'Nada foi salvo a partir das suas palavras ainda.';

  @override
  String get storyHistorySaved => 'Salvo';

  @override
  String get storyHistoryChanged => 'Corrigido';

  @override
  String get storyHistoryDeleted => 'Excluído';

  @override
  String get storyHistoryCorrect => 'Corrigir';

  @override
  String get storyHistoryDeleteAsk =>
      'Excluir este registro? Você pode desfazer logo depois.';

  @override
  String get storyHistoryDone => 'Pronto';

  @override
  String get storyHistoryNotDone => 'Não foi possível alterar. Nada foi salvo.';

  @override
  String get storyHistoryUndoLate =>
      'Ele foi alterado de novo desde então. Nada foi desfeito.';

  @override
  String get storyHistoryAmount => 'Valor';

  @override
  String get storyHistoryNote => 'Nota';

  @override
  String get storyHistoryWords => 'Ou escreva a correção';

  @override
  String get storyTasksOpen => 'A fazer';

  @override
  String get storyTasksDone => 'Feito hoje';

  @override
  String get assistantSaveSettingTitle => 'A Siri pode salvar';

  @override
  String get assistantSaveSettingSub =>
      'O que você diz à Siri vai para a caixa do chat. Nada é salvo sem o seu sim.';

  @override
  String get assistantMemorySettingTitle => 'A Siri pode consultar sua memória';

  @override
  String get assistantMemorySettingSub =>
      'Abre o app com a sua pergunta. As respostas vêm só dos seus próprios registros, com as fontes, e nunca com o telefone bloqueado.';

  @override
  String get periodAiAsk => 'Deixar a IA escolher os destaques';

  @override
  String get periodAiLabel =>
      'Escolhido pela IA · cada número calculado a partir dos seus registros';

  @override
  String get periodAiNothing =>
      'Não há nada aqui que possa ser mostrado com prova.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, número de registros: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value no total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value em média';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: mínimo $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: máximo $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return 'Fontes: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Movimentos';

  @override
  String get lifeTextFinUpcomingTitle => 'Próximos pagamentos';

  @override
  String get lifeTextFinTxDetailTitle => 'Movimento';

  @override
  String get lifeTextFinLoadError => 'Não foi possível carregar.';

  @override
  String get lifeTextFinSectionsLabel => 'Secções';

  @override
  String get lifeTextFinRulesRow => 'Regras de categorias';

  @override
  String get lifeTextFinCashflowRow => 'Fluxo de caixa';

  @override
  String get lifeTextFinRemaining => 'Restante';

  @override
  String get lifeTextFinOver => 'Excedido';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · restante';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'No mês passado, no mesmo dia';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ $amount a menos do que no mês passado até agora';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ $amount a mais do que no mês passado até agora';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'Ainda não há atividade este mês.';

  @override
  String get lifeTextFinDueTitle => 'Vence agora';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title foi registado.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Metas de poupança e investimento';

  @override
  String get lifeTextFinNoGoals => 'Ainda não há metas.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Mês passado · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Reflexão do fim de semana';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Esta semana gastaste $total; a maior parte foi em $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Ontem';

  @override
  String get lifeTextFinNoTxToday => 'Ainda não há movimentos hoje.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Próximos pagamentos · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Não há pagamentos próximos este mês.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · pagamentos pendentes';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pagamentos',
      one: '1 pagamento',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Vence';

  @override
  String get lifeTextFinNoPayments => 'Ainda não há pagamentos.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Receitas $income · restam $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Ainda não há movimentos este mês.';

  @override
  String get lifeTextFinBudgetImpact => 'Efeito no orçamento';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Restam $amount este mês';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Excedido em $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Orçamento de $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'de $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct % gasto · dia $day do mês ($dayPct %)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat excede o orçamento em $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Ainda não há orçamentos.';

  @override
  String get lifeTextFinMethodFlat => 'Limites fixos';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Método de orçamento';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Não há receitas registadas este mês; não é possível calcular uma meta.';

  @override
  String get lifeTextFinAllAssigned => 'Todas as receitas estão atribuídas.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Não atribuído: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Atribuído a mais em $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct % · $amount a mais';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct %';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 's$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Mais';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n compras',
      one: '1 compra',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Gráfico de gastos semanais de $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'Não há movimentos nesta categoria este mês.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Progresso total das metas';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Média de $n metas',
      one: 'Média de 1 meta',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Meta atingida.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'Neste ritmo, concluído por volta de $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Sem contribuição mensal; não há estimativa.';

  @override
  String get lifeTextFinEstimatedEnd => 'Conclusão estimada';

  @override
  String get lifeTextFinTargetDate => 'Data-alvo';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Necessário por mês para cumprir a data';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Distribuição';

  @override
  String get lifeTextFinHoldings => 'Posições';

  @override
  String get lifeTextFinNoAssets => 'Ainda não há ativos.';

  @override
  String get lifeTextFinShare => 'Parte da carteira';

  @override
  String get lifeTextFinQuantity => 'Quantidade';

  @override
  String get lifeTextFinAvgCost => 'Custo médio';

  @override
  String get lifeTextFinTotalCost => 'Custo total';

  @override
  String get lifeTextFinVsCost => 'Em relação ao custo';

  @override
  String get lifeTextFinPricesDelayed => 'Os preços podem estar atrasados.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Os valores baseiam-se no que introduziste.';

  @override
  String get lifeTextFinMonthlyTotal => 'Total mensal (aprox.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subscrições · ≈ $yearly por ano',
      one: '1 subscrição · ≈ $yearly por ano',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Ainda não há subscrições.';

  @override
  String get lifeTextFinDueBadge => 'Vence';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'próxima: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mês';

  @override
  String get lifeTextFinPerYear => '/ano';

  @override
  String get lifeTextFinanceRecordTitle => 'Registo financeiro';

  @override
  String get lifeTextFinanceRecordTag => 'Como adicionar';

  @override
  String get lifeTextFinanceRecordHow =>
      'Escreve a tua despesa ou receita no chat, por exemplo «Gastei 640 no supermercado». Podes juntar uma foto do recibo com o botão + do chat.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Registos por concluir';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Um registo anterior pode estar por concluir. Continua para o completar.';

  @override
  String get lifeTextFinanceRecordResume => 'Concluir registo';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Regras de categorias';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Quando um movimento corresponde a uma regra, é colocado automaticamente nessa categoria. As regras são verificadas por ordem; ganha a primeira que corresponder.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active de $total regras estão ativas',
      one: '$active de 1 regra está ativa',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Ainda não há regras.';

  @override
  String get lifeTextFinanceRulesOpContains => 'contém';

  @override
  String get lifeTextFinanceRulesOpEquals => 'é igual a';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'começa por';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'remove a categoria';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'prioridade $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Fluxo de caixa';

  @override
  String get lifeTextCashflowBeta => 'Teste';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Saídas semanais';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'sem. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Gráfico de colunas das saídas semanais previstas. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'A maior saída prevista é na semana $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Os teus ativos';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarefas próximas',
      one: '1 tarefa próxima',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Sem tarefas próximas';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Ainda não há ativos.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Comprado';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Custo de compra';

  @override
  String get lifeTextAssetsKvWarranty => 'Fim da garantia';

  @override
  String get lifeTextAssetsKvSerial => 'N.º de série';

  @override
  String get lifeTextAssetsKvMileage => 'Quilometragem';

  @override
  String get lifeTextAssetsInFinance => 'Registado em Finanças';

  @override
  String get lifeTextAssetsNotFound => 'Ativo não encontrado.';

  @override
  String get lifeTextAssetsGateTitle => 'Adicionar e editar ativos';

  @override
  String get lifeTextAssetsGateBody =>
      'Neste ecrã não se adicionam nem se editam ativos. Aqui só os vês; se tiveres uma dúvida, pergunta no chat.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Alinhamento diário · hoje';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Entradas de hoje';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Sem entradas para hoje.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entradas',
      one: '1 entrada',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Como os teus registos são organizados.';

  @override
  String get lifeTextCatEmpty => 'Ainda não há categorias.';

  @override
  String get lifeTextCatNoMatch => 'Nenhuma categoria correspondente.';

  @override
  String get lifeTextCatLoadFailed =>
      'Não foi possível carregar as categorias.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n categorias',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Categoria não encontrada.';

  @override
  String get lifeTextCatDelete => 'Eliminar categoria';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d d';
  }

  @override
  String get lifeTextArchivedIntro =>
      'As categorias arquivadas ficam ocultas; os registos anteriores mantêm-se.';

  @override
  String get lifeTextArchivedEmpty => 'Não há categorias arquivadas.';

  @override
  String get lifeTextTrkIntro => 'O que acompanhas e as tuas metas.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Afixados · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Opções';

  @override
  String get lifeTextTrkDeletedTitle => 'Registos eliminados';

  @override
  String get lifeTextTrkDeletedEmpty => 'Não há registos eliminados.';

  @override
  String get lifeTextTrkTarget => 'Meta';

  @override
  String get lifeTextTrkLoadFailed => 'Não foi possível carregar os registos.';

  @override
  String get lifeTextEduWeekLabel => 'Esta semana · estudo';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Últimos 7 dias · minutos de estudo por dia';

  @override
  String get lifeTextEduWeekHint =>
      'O total semanal e a divisão por dias vão-se formando aqui à medida que registas estudo.';

  @override
  String get lifeTextEduTodayTitle => 'Estudo de hoje';

  @override
  String get lifeTextEduTodayEmpty => 'Hoje não há estudo registado.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Total de hoje: $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Ferramentas de estudo';

  @override
  String get lifeTextEduNavPlan => 'Plano semanal';

  @override
  String get lifeTextEduNavAnalytics => 'Análises';

  @override
  String get lifeTextEduLoadError => 'Não foi possível carregar os dados.';

  @override
  String get lifeTextEduCoursesEmpty => 'Ainda não há cursos.';

  @override
  String get lifeTextEduBooksEmpty => 'Ainda não há livros.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Em curso · $n cursos',
      one: 'Em curso · 1 curso',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A ler · $n livros',
      one: 'A ler · 1 livro',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Curso online';

  @override
  String get lifeTextEduTypeSelfStudy => 'Estudo autónomo';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Ainda não há uma disciplina para registar tempo de foco. Adiciona no chat um registo de estudo com o nome de uma disciplina e poderás escolhê-la aqui.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done de $total rondas concluídas';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Plano semanal';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Estudo planeado em $n cursos',
      one: 'Estudo planeado em 1 curso',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'Não há plano semanal guardado.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done estudado de $planned planeado';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done estudado · sem plano para a semana';
  }

  @override
  String get lifeTextEduReviewStudied => 'Estudado';

  @override
  String get lifeTextEduReviewSubjects => 'Por disciplina';

  @override
  String get lifeTextEduReviewEmpty => 'Não há estudo registado esta semana.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Meta atingida';

  @override
  String get lifeTextEduSubjectLow => '↓ Abaixo de metade da meta';

  @override
  String get lifeTextEduSubjectOnTrack => '→ No caminho certo';

  @override
  String get lifeTextEduAnalyticsTitle => 'Análises de estudo';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Últimos 30 dias · estudo';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Média por dia da semana (minutos)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Média de minutos de estudo por dia da semana. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Estudas mais ao $day, cerca de $minutes min por dia.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Divisão por disciplina';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'Não há estudo registado nos últimos 30 dias.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Mapa de consistência';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Estudaste em $days dos últimos 90 dias; dia mais ativo: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Semanas recentes';

  @override
  String get lifeTextEduHistoryRecentDays => 'Dias de estudo recentes';

  @override
  String get lifeTextEduHistoryYesterday => 'Ontem';

  @override
  String get lifeTextEduHistoryEmpty => 'Ainda não há estudo registado.';

  @override
  String get lifeTextEduRoutineTitle => 'Rotina semanal';

  @override
  String get lifeTextEduRoutineNone => 'Não há rotina semanal guardada.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Sem blocos para este dia.';

  @override
  String get lifeTextStudyChatAdd => 'Adicionar um registo de estudo no chat';

  @override
  String get lifeTextProgramDaysSection => 'Dias';

  @override
  String get lifeTextProgramLoadFailed =>
      'Não foi possível carregar o programa.';

  @override
  String get lifeTextProgramNoneTitle => 'Ainda não há programas';

  @override
  String get lifeTextProgramNoneNote => 'Não há programas disponíveis.';

  @override
  String get lifeTextProgramChatNote =>
      'Podes fazer perguntas sobre os programas no chat.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Dia $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total dias concluídos',
      one: '$done/1 dia concluído',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Dia $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Semana $week · A tua carta';
  }

  @override
  String get lifeTextProgramStart => 'Iniciar programa';

  @override
  String get lifeTextProgramStartedTag => 'Iniciado';

  @override
  String get lifeTextProgramAbandon => 'Sair do programa';

  @override
  String get lifeTextProgramTodayDone => 'Hoje está feito';

  @override
  String get lifeTextProgramFinishedTag => 'Concluído';

  @override
  String get lifeTextProgramStatusPending => 'pendente';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '«$name» foi iniciado.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '«$name» foi retomado.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '«$name» está em pausa. Podes retomar quando quiseres.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '«$name» foi reiniciado.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '«$name» foi interrompido.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Dia $day concluído.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dia $day concluído · $count rotinas adicionadas.',
      one: 'Dia $day concluído · 1 rotina adicionada.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Sair do programa?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '«$name» vai parar. O teu progresso é mantido e podes começar de novo.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Sair';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '«$name» está em pausa. Ao retomar, continua de onde ficaste.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'O programa terminou. Podes fazer perguntas no chat.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed dias saltados',
      one: '1 dia saltado',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n metas',
      one: '1 meta',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly por mês';
  }

  @override
  String get lifeTextAssetsNearestToday => 'O mais próximo é hoje';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O mais próximo em $days dias',
      one: 'O mais próximo em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Ver tudo';

  @override
  String get lifeTextFinTypeTransfer => 'Transferência';

  @override
  String get lifeTextFinMethodZero => 'Base zero';

  @override
  String get lifeTextFinanceRecordRetry => 'Tentar novamente';

  @override
  String get lifeTextFinanceRulesOn => 'Ativa';

  @override
  String get lifeTextAssetsDetailInfo => 'Detalhes';

  @override
  String get lifeTextCatStateArchived => 'Arquivado';

  @override
  String get lifeTextCatEntryCount => 'Número de registos';

  @override
  String get lifeTextTrkArchived => 'Arquivado';

  @override
  String get lifeTextTrkEmptyArchived => 'Não há medições arquivadas.';

  @override
  String get lifeTextTrkNoTarget => 'Sem meta';

  @override
  String get lifeTextEduRetry => 'Tentar novamente';

  @override
  String get lifeTextEduOngoing => 'Em curso';

  @override
  String get lifeTextEduFinished => 'Concluídos';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Cursos';

  @override
  String get lifeTextEduReviewPlanned => 'Planeado';

  @override
  String get lifeTextEduAnalyticsStreak => 'Sequência';

  @override
  String get lifeTextProgramActiveSection => 'Em curso';
}
