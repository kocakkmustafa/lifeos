// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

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
  String get search => 'Pesquisar';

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
  String get fiber => 'Fibra';

  @override
  String get water => 'Água';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'O LifeOS é uma ferramenta criada para ajudar você a registrar métricas pessoais de saúde. O aplicativo não tem como objetivo diagnosticar, tratar ou oferecer aconselhamento médico. Os dados e análises dentro do app não substituem um profissional de saúde qualificado.\n\nNão tome decisões de saúde apenas com base nos dados do LifeOS. Consulte um profissional de saúde licenciado antes de alterar medicações, tratamentos ou iniciar novas rotinas.\n\nEm caso de emergência, ligue imediatamente para o número de emergência local.\n\nAo usar o LifeOS, você concorda com este aviso.';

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
  String get restoreCompleted => 'Restauração concluída.';

  @override
  String get subscriptionActivated => 'Sua assinatura está ativa.';

  @override
  String get addVehicle => 'Adicionar veículo';

  @override
  String get invalidNumber => 'Digite um número válido';

  @override
  String get biologicalAge => 'Idade biológica';

  @override
  String get brainTopBarLabel => 'Cérebro';

  @override
  String get brainCrossPatternsHero => 'Padrões cruzados.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'Não foi possível carregar os insights: $error';
  }

  @override
  String get brainAskSectionLabel => 'PERGUNTE AO CÉREBRO';

  @override
  String get brainAskHelper =>
      'Faça uma pergunta com base nos seus próprios dados de vida — ex.: \"o que faço nos dias em que durmo melhor?\"';

  @override
  String get brainAskThinking => 'O cérebro está pensando…';

  @override
  String get brainAskButton => 'Perguntar ao cérebro';

  @override
  String get brainDisclaimerShort =>
      'As sugestões são apenas informativas; não constituem diagnóstico nem aconselhamento de investimento.';

  @override
  String get brainInsightsEmpty =>
      'Ainda não há padrões — o cérebro precisa de pelo menos 5 dias de dados sobrepostos.\nRegistre as mesmas duas coisas (ex.: humor + sono) por 5 dias e sua primeira conexão entre áreas aparecerá aqui.';

  @override
  String get brainInsightsEmptyCta => 'Começar com um modelo';

  @override
  String get brainInsightActionCta => 'Transformar em rotina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Detectei $total relações — $strong sinais fortes. Qual você quer analisar?';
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
  String get brainInsightsLast90Days => 'ÚLTIMOS 90 DIAS';

  @override
  String get brainNoStrongInFilter => 'Nenhum padrão forte neste filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Os padrões são correlações. Força ≥ 0,85 sólida · 0,60–0,85 possível. Não implicam causalidade — são sinais que variam juntos.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'À medida que \"$a\" sobe, \"$b\" tende a subir também.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'À medida que \"$a\" sobe, \"$b\" tende a cair.';
  }

  @override
  String get brainVerdictStrong => 'strong';

  @override
  String get brainVerdictCandidate => 'possible';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Measured over $n shared days (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Window: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlation, not causation — a signal worth watching, not a diagnosis.';

  @override
  String get brainStreakForgivenessNote =>
      'Missing a day doesn\'t break a habit — research shows a single skip doesn\'t set you back. Pick up where you left off.';

  @override
  String get reengageChannelName => 'Gentle check-ins';

  @override
  String get reengageChannelDesc =>
      'A rare, kind invitation to look back at what your twin learned — never a nag.';

  @override
  String get earlyWindowTitle => 'Week two — the trickiest bend';

  @override
  String get earlyWindowBody =>
      'Habits settle in about 66 days on average, and weeks 2–3 are where most people slip. Missing a day doesn\'t undo anything — small continues are enough.';

  @override
  String get reengageTitle => 'A quiet week — that\'s okay';

  @override
  String get reengageBody =>
      'Two minutes is enough to look at what your twin learned about you. No logging required.';

  @override
  String get routinesTodayCompleteAction => 'Complete';

  @override
  String get routinesSkipToday => 'Skip today on purpose';

  @override
  String get routinesSkipTodaySub =>
      'Doesn\'t hurt your streak or strength — it\'s a choice, not a miss.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name skipped today — your streak is safe.';
  }

  @override
  String get todayFreshStartKicker => 'FRESH START';

  @override
  String get todayFreshStartWeek =>
      'New week — a good moment to start something small.';

  @override
  String get todayFreshStartMonth =>
      'New month — a good moment to start something small.';

  @override
  String get todayFreshStartCta => 'Browse programs';

  @override
  String get todayFreshStartDismiss => 'Not today';

  @override
  String get routinesStrengthLabel => 'HABIT STRENGTH';

  @override
  String get routinesStrengthHint =>
      'Recent days weigh more — a miss dents it, never resets it.';

  @override
  String get settingsRowYourDataTitle => 'About your data';

  @override
  String get settingsRowYourDataSub =>
      'Where it lives, what the AI sees, what syncs';

  @override
  String get yourDataTitle => 'Your Data';

  @override
  String get yourDataHero =>
      'Nothing leaves your device unless you turn on sync.';

  @override
  String get yourDataWhereTitle => 'WHERE IT LIVES';

  @override
  String get yourDataWhereBody =>
      'Everything you log is stored on this device, in an encrypted database (SQLCipher). There is no LifeOS server keeping a copy of your life.';

  @override
  String get yourDataAiTitle => 'WHAT THE AI SEES';

  @override
  String get yourDataAiBody =>
      'The AI runs entirely on your phone as a local model. Your questions and your data are processed on-device and are never sent to a cloud AI — the cloud path is switched off at build time.';

  @override
  String get yourDataSyncTitle => 'WHAT SYNCS — ONLY IF YOU TURN IT ON';

  @override
  String get yourDataSyncBody =>
      'If you create an account and enable sync, only your trackers and their entries travel between your devices. Health, finance, journal and AI data never leave this device. Anonymous crash reports help us fix bugs — you can turn them off in Settings → Privacy.';

  @override
  String get yourDataProofTitle => 'SEE IT FOR YOURSELF';

  @override
  String get yourDataProofBody =>
      'Turn on airplane mode and keep using LifeOS — logging, insights and the on-device AI keep working. An app that needed your data somewhere else couldn\'t do that.';

  @override
  String get yourDataYoursTitle => 'IT\'S YOURS TO TAKE';

  @override
  String get yourDataBackupCta => 'Back up your data';

  @override
  String get yourDataPolicyCta => 'Privacy policy';

  @override
  String get todayCaptureHint =>
      'Type it: \"coffee 45, water 500, slept 8 hours\"';

  @override
  String todayCaptureSaved(Object count) {
    return '$count entries saved';
  }

  @override
  String get captureSheetTitle => 'HERE\'S WHAT I UNDERSTOOD';

  @override
  String get captureSheetUnknown => 'not understood — won\'t be saved';

  @override
  String get captureSheetUnknownLabel => 'Not understood';

  @override
  String get captureSheetLowConfidence => 'check this';

  @override
  String captureSheetApply(Object count) {
    return 'Add $count entries';
  }

  @override
  String get captureSheetCancel => 'Cancel';

  @override
  String get captureTypeExpense => 'Expense';

  @override
  String get captureTypeIncome => 'Income';

  @override
  String get captureTypeWater => 'Water';

  @override
  String get captureTypeSleep => 'Sleep';

  @override
  String get captureTypeCaffeine => 'Caffeine';

  @override
  String get captureTypeWorkout => 'Exercise';

  @override
  String get captureTypeSteps => 'Steps';

  @override
  String get captureTypeMood => 'Mood';

  @override
  String get financeDueTitle => 'DUE NOW';

  @override
  String get financeDueConfirm => 'Log it';

  @override
  String get financeDueSkip => 'Skip';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title logged';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / year';
  }

  @override
  String get financeSubsDueBadge => 'due now';

  @override
  String get financeSubKindSubscription => 'Subscription';

  @override
  String get financeSubKindBill => 'Bill';

  @override
  String get financeSubKindRent => 'Rent';

  @override
  String get financeSubKindSalary => 'Salary';

  @override
  String get financeSubsFieldNextCharge => 'Next due date (optional)';

  @override
  String get financeBudgetMethodFlat => 'Free-form';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Zero-based';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Unassigned: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Over-assigned: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Every unit has a job.';

  @override
  String get financeBudgetNoIncomeNote =>
      'No income logged this month — targets can\'t be derived, and we don\'t invent them.';

  @override
  String get financeBudgetApply503020 => 'Apply from real income';

  @override
  String get financeBudget503020Applied =>
      '3 envelopes set from this month\'s real income';

  @override
  String get financeBudgetCatNeeds => 'Needs';

  @override
  String get financeBudgetCatWants => 'Wants';

  @override
  String get financeBudgetCatSavings => 'Savings';

  @override
  String get financeReflectTitle => 'WEEKLY REFLECTION';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'This week you spent $amount — $category led.';
  }

  @override
  String get financeReflectQuestion =>
      'Which of it felt right, which was habit? No judgment — just noticing.';

  @override
  String get financeReflectCta => 'Jot a note';

  @override
  String get financeReflectJournalTitle => 'Weekly money reflection';

  @override
  String get financeReflectSaved => 'Saved to your journal';

  @override
  String get financeDueNotifTitle => 'A recurring item is due';

  @override
  String get financeDueNotifBody =>
      'Confirm or skip it on the Finance screen — nothing is logged without you.';

  @override
  String get financeReflectNotifTitle => '2-minute money reflection';

  @override
  String get financeReflectNotifBody =>
      'The week is closing — a quick look at where it went.';

  @override
  String get brainInsightHideWrong => 'Errado · ocultar';

  @override
  String get brainMiniChartInsufficient => 'dados insuficientes';

  @override
  String get brainAskFieldHint => 'Faça uma pergunta ao seu cérebro…';

  @override
  String get brainAnswerNeedsModel =>
      'O chat requer um modelo de IA no dispositivo (Configurações → \"Baixar IA do cérebro\"). Até lá, os padrões acima mostram as conexões extraídas dos seus dados conforme você registra suas rotinas.';

  @override
  String get brainAnswerRoleTag => 'CÉREBRO';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Baseado em $count células — apenas seus dados.';
  }

  @override
  String get brainSettingsTopBar => 'Configurações do cérebro';

  @override
  String get brainSettingsSubtitle =>
      'O status, a privacidade e o gerenciamento do seu cérebro no dispositivo — tudo sob o seu controle.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDADE';

  @override
  String get brainSettingsAiModelSection => '🧩 STATUS DO MODELO DE IA';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'Não foi possível ler o status do modelo: $error';
  }

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsDownloadAi => 'Baixar IA do cérebro';

  @override
  String get brainModelDownloadConfirmTitle => 'Baixar o modelo de IA?';

  @override
  String get brainModelDownloadConfirmBody =>
      'O modelo de IA no dispositivo é um download grande (~2,4 GB). Wi-Fi é recomendado — dados móveis podem gerar custos. É opcional: todo o resto do LifeOS funciona sem ele e seus dados nunca saem do dispositivo.';

  @override
  String get brainModelDownloadConfirmCta => 'Baixar';

  @override
  String get brainSettingsCycleSection =>
      '🩸 ACOMPANHAMENTO DE MENSTRUAÇÃO / CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Permanece totalmente no seu dispositivo. Se você ativar, um cartão de ciclo aparece na tela Hoje; a informação de fase entra nos seus insights junto com humor/sono.';

  @override
  String get brainSettingsOpenCycleTracking => 'Ativar acompanhamento do ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Cartão de ciclo ativado na tela Hoje.';

  @override
  String get brainSettingsStatsSection => '📊 ESTATÍSTICAS DO CÉREBRO';

  @override
  String get brainSettingsReportDesc =>
      'See something the on-device AI got wrong or inappropriate? Flag it — your report stays private on this device.';

  @override
  String get aiReportTitle => 'Report an AI response';

  @override
  String get aiReportSubtitle =>
      'Flag an inaccurate or inappropriate AI output. Your report is kept on this device only.';

  @override
  String get aiReportReasonInaccurate => 'Inaccurate';

  @override
  String get aiReportReasonInappropriate => 'Inappropriate';

  @override
  String get aiReportReasonUnhelpful => 'Unhelpful';

  @override
  String get aiReportReasonOther => 'Other';

  @override
  String get aiReportNoteHint => 'Add details (optional)';

  @override
  String get aiReportSubmit => 'Submit report';

  @override
  String get aiReportSaved => 'Thanks — your report is saved on this device.';

  @override
  String brainSettingsCellCountReadError(Object error) {
    return 'Não foi possível ler a contagem de células: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 REDEFINIR CÉREBRO';

  @override
  String get brainSettingsResetDesc =>
      'Exclui permanentemente todas as células de conhecimento do seu cérebro. Não pode ser desfeito — tenha cuidado.';

  @override
  String get brainSettingsResetting => 'Redefinindo…';

  @override
  String get brainSettingsResetButton => 'Redefinir cérebro';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Seu cérebro permanece no seu dispositivo, criptografado. As sugestões são apenas informativas; não constituem diagnóstico nem aconselhamento de investimento.';

  @override
  String get brainSettingsPrivacyCard =>
      'Seu cérebro está 100% no seu dispositivo, criptografado (sqlite3mc). Nenhum dado pessoal sai dele. Apenas consultas anônimas são enviadas para preços/notícias/clima.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'A IA do cérebro ainda não foi baixada. Depois de baixá-la, ela estrutura seus dias automaticamente e você pode fazer perguntas pessoais ao cérebro. Até lá, o cérebro só encontra padrões a partir das informações que você insere manualmente.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nível';

  @override
  String get brainSettingsStatusLabel => 'Status';

  @override
  String get brainSettingsStatusLoaded => 'Carregado';

  @override
  String get brainSettingsStatusDownloaded => 'Baixado';

  @override
  String get brainSettingsStatusNotDownloaded => 'Não baixado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Recursos';

  @override
  String get brainTierBasic => 'Básico (apenas texto)';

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
  String get brainCapabilityTranscribe => 'Voz para texto';

  @override
  String get brainCapabilityVision => 'Compreensão visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Seu cérebro ainda não tem células de conhecimento. Inicie-o com \"Configuração do cérebro\" ou processe seu dia com \"Relatório Z\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Seu cérebro tem $count células de conhecimento.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'Baixando/carregando o modelo de IA… O primeiro modelo é grande (~2,4 GB) — recomenda-se Wi-Fi. O status é atualizado ao concluir.';

  @override
  String get brainSettingsDownloadSuccess =>
      'IA do cérebro pronta ✅ — as sugestões agora serão geradas no dispositivo.';

  @override
  String get brainSettingsDownloadFailed =>
      'Não foi possível carregar o modelo. Necessário: rede + memória suficiente do dispositivo (um token HuggingFace para embedder/1B). Você pode tentar novamente.';

  @override
  String get brainSettingsResetDone => 'Seu cérebro foi redefinido.';

  @override
  String get brainSettingsResetDialogBody =>
      'TODAS as células de conhecimento do seu cérebro (perfil de saúde, metas, dias processados, padrões extraídos) serão excluídas permanentemente.';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta ação não pode ser desfeita.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configuração do cérebro';

  @override
  String get brainSetupTitle => 'Inicie seu cérebro';

  @override
  String get brainSetupSubtitle =>
      'As informações que você fornece permanecem NO SEU DISPOSITIVO e criam seu cérebro pessoal. Nada é enviado para a nuvem — compartilhe o quanto quiser, tudo é opcional.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SAÚDE';

  @override
  String get brainSetupHealthDesc =>
      'Para que o cérebro mantenha as sugestões seguras — o que você adiciona não é um diagnóstico, apenas contexto.';

  @override
  String get brainSetupDiseasesLabel => 'Doenças';

  @override
  String get brainSetupDiseasesHint => 'ex.: diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'ex.: amendoim, pólen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'ex.: metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'ex.: vitamina D, ômega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MEU EU ATUAL';

  @override
  String get brainSetupCurrentSelfHint => 'Como você se descreveria agora?';

  @override
  String get brainSetupDreamSelfSection => '✨ MEU EU IDEAL';

  @override
  String get brainSetupDreamSelfHint => 'Quem você quer se tornar?';

  @override
  String get brainSetupGoalsSection => '🎯 METAS';

  @override
  String get brainSetupGoalsDesc => 'Podem ser concretas ou abstratas.';

  @override
  String get brainSetupGoalsLabel => 'Suas metas';

  @override
  String get brainSetupGoalsHint => 'Correr uma maratona / Menos tela…';

  @override
  String get brainSetupSeeding => 'Criando cérebro…';

  @override
  String get brainSetupBuildButton => 'Criar meu cérebro';

  @override
  String get brainSetupSkipButton => 'Pular por enquanto';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Adicione pelo menos uma informação para criar seu cérebro (uma doença, uma meta ou \"meu eu atual\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Seu cérebro foi criado com $count informações.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Seu cérebro foi criado com $count informações. Agora está pronto para ler seus dias apenas a partir dos seus dados.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Nenhuma informação foi encontrada para adicionar ao cérebro. Se quiser, preencha os campos e tente novamente.';

  @override
  String get brainSetupResultRoleTag => 'CÉREBRO · CRIADO';

  @override
  String get brainSetupDisclaimer =>
      'As informações que você fornece permanecem no seu dispositivo. As sugestões são apenas informativas; não constituem diagnóstico nem aconselhamento de investimento.';

  @override
  String get brainSetupAddButton => 'Adicionar';

  @override
  String get brainZReportMicFailed =>
      'The microphone couldn\'t be started — recording did not begin and nothing was captured. Check the mic permission, or just type your day below.';

  @override
  String get brainZReportPhotoPrompt =>
      'Describe what food and drink you see in this photo, with rough portion sizes. Answer in one short sentence. If you are not sure, say so instead of guessing.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Some photos could not be analysed and were left out. Check the text above before processing.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Your photos could not be analysed: the on-device AI isn\'t ready (or this model can\'t read images). They were not added to today\'s report.';

  @override
  String get brainZReportTopBar => 'Relatório Z';

  @override
  String get brainZReportTitle => 'Processe seu dia no cérebro';

  @override
  String get brainZReportSubtitle =>
      'À noite, descreva seu dia em algumas frases — o cérebro aprende apenas com os SEUS dados, mantendo-se privado no seu dispositivo.';

  @override
  String get brainZReportVoiceSection => '🎙 RELATÓRIO DE VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Inicie a gravação, conte seu dia e pare. Depois de transcrito, você pode editar o texto abaixo — ou digitá-lo você mesmo.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DE COMIDA';

  @override
  String get brainZReportFoodDesc =>
      'Fotografe suas refeições — quando a IA estiver pronta, ela analisa cada foto automaticamente (tipo de comida + porção).';

  @override
  String get brainZReportTakePhoto => 'Tirar foto';

  @override
  String get brainZReportPickGallery => 'Escolher da galeria';

  @override
  String get brainZReportAutoAnalyzed =>
      'Analisado automaticamente quando a IA estiver pronta.';

  @override
  String get brainZReportProcessSection => '📝 PROCESSAR O DIA';

  @override
  String get brainZReportProcessing => 'O cérebro está processando…';

  @override
  String get brainZReportEmptyNote =>
      'Para processar, primeiro descreva seu dia em algumas frases ou adicione uma foto de comida.';

  @override
  String get brainZReportNoMetrics =>
      'Ainda não foi possível extrair nada mensurável deste relatório. Quando sua IA do cérebro for baixada, ela estrutura seu dia automaticamente.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count medições foram processadas no cérebro. Seu dia agora faz parte dos seus padrões entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'CÉREBRO · PROCESSADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas aguardam confirmação (possível contagem dupla): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'O que você fez hoje? ex.: \"Bebi 2 litros de água, dei 8.000 passos, caminhei 30 minutos à noite…\"';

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
      'Os dados capturados permanecem no seu dispositivo. As sugestões são apenas informativas; não constituem diagnóstico nem aconselhamento de investimento.';

  @override
  String get brainCycleOptInQuestion =>
      'Quer acompanhar sua menstruação / ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Permanece totalmente no seu dispositivo e nunca sai. Você pode desativar e apagar todos os dados quando quiser.';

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
  String get brainCycleStatusOptional => 'Status (opcional)';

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
  String get brainCycleStatusPregnancy => 'Pregnancy';

  @override
  String get brainCycleStatusBreastfeeding => 'Breastfeeding';

  @override
  String get brainCycleStatusBirthControl => 'Birth control';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopause';

  @override
  String get brainCycleSyncAction => 'Update from health data';

  @override
  String get brainCycleSyncDialogTitle => 'Update cycle anchor?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Your health data shows the last period start as $date. Update the cycle anchor to this date?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Update';

  @override
  String get brainCycleSyncDialogCancel => 'Cancel';

  @override
  String get brainCycleSyncNoData =>
      'No period record found in your health data.';

  @override
  String get brainCycleSyncDenied =>
      'Permission denied. Enable access in Health settings to sync.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Reads directly from Apple Health / Health Connect. Nothing leaves your device.';

  @override
  String get brainMoodErrorRead =>
      'Não foi possível ler agora. Seus dados estão seguros no seu dispositivo.';

  @override
  String get brainMoodRetry => 'Tentar novamente';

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
  String get brainMoodFactorsLabel => 'Fatores que influenciam';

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
      'Não foi possível conectar. Seus dados estão seguros no seu dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Você ainda não tem registros de humor. Faça o primeiro.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 dias';

  @override
  String get brainMoodHistorySubtitle =>
      'Seu humor dia a dia. Mais alto = melhor.';

  @override
  String get brainMoodHistoryRecentEntries => 'ENTRADAS RECENTES';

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
    return 'Comece de novo — seu recorde foi de $days dias 💪';
  }

  @override
  String get brainStreakOneDay => '1 dia';

  @override
  String brainStreakDays(Object count) {
    return '$count dias';
  }

  @override
  String get brainStreakFreezeActive =>
      'Congelamento ativo — sua sequência está protegida';

  @override
  String get brainStreakHeatmapEmpty =>
      'Ainda não há dados. Conclua seu primeiro dia.';

  @override
  String get brainStreakLegendCompleted => 'concluído';

  @override
  String get brainStreakLegendSkipped => 'pulado';

  @override
  String get brainStreakLegendMissed => 'perdido';

  @override
  String get brainStreakBadgeDay => 'dias';

  @override
  String get brainDomainAddAction => '+ Adicionar';

  @override
  String get brainDomainTodayLabel => 'HOJE';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Ainda não há resumo para hoje. Ele será preenchido ao longo do dia.';

  @override
  String get educationAreaTitle => 'Áreas · Educação';

  @override
  String get educationPillToday => 'Hoje';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Livros';

  @override
  String get educationCoursesEmpty => 'You haven\'t added any courses yet.';

  @override
  String get educationBooksEmpty => 'You haven\'t added any books yet.';

  @override
  String get lifeDailySummaryTitle => 'Daily Summary';

  @override
  String get domainContentEmptyDefault => 'No data yet. Make your first entry.';

  @override
  String get healthRoleCoach => 'COACH';

  @override
  String get brainMetricWater => 'Water';

  @override
  String get brainMetricSleep => 'Sleep';

  @override
  String get brainMetricSteps => 'Steps';

  @override
  String get brainMetricMood => 'Mood';

  @override
  String get brainMetricWorkout => 'Workout';

  @override
  String get brainMetricWeight => 'Weight';

  @override
  String get brainMetricCaffeine => 'Caffeine';

  @override
  String get brainMetricScreenTime => 'Screen time';

  @override
  String get brainMetricMeditation => 'Meditation';

  @override
  String get brainMetricReading => 'Reading';

  @override
  String get brainMetricGratitude => 'Gratitude';

  @override
  String get brainMetricEnergy => 'Energy';

  @override
  String get brainMetricCyclePhase => 'Cycle phase';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plano';

  @override
  String get educationPillReview => 'Avaliação';

  @override
  String get educationAddTaskTemplateChip => '+ Adicionar tarefa / modelo';

  @override
  String get educationHubSheetTitle => 'Educação · Adicionar tarefa / modelo';

  @override
  String get educationHubSheetSubtitle =>
      'Tarefa rápida, modelo pronto ou ferramentas avançadas.';

  @override
  String get educationSectionQuickAdd => 'ADICIONAR RÁPIDO';

  @override
  String get educationHubNewTaskTitle => 'Nova tarefa';

  @override
  String get educationHubNewTaskSub => 'Adicionar curso, livro, trabalho';

  @override
  String get educationHubNewBookTitle => 'Novo livro';

  @override
  String get educationHubNewBookSub => 'Adicionar à lista de leitura';

  @override
  String get educationSectionStudyTemplates => 'MODELOS DE ESTUDO';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variantes de Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Clássico 25/5, 52/17, 90 min · 5 variantes';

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
  String get educationHubWeeklyPlanningSub => 'Distribuição de 12 horas';

  @override
  String get educationHubWeeklyReviewTitle => 'Avaliação semanal';

  @override
  String get educationHubWeeklyReviewSub => 'Resumos de horas, sessões e ROI';

  @override
  String get educationHubRoutineTemplatesTitle => 'Modelos de rotina';

  @override
  String get educationHubRoutineTemplatesSub => 'Blocos de estudo matinais';

  @override
  String get educationHubHistoryTitle => 'Histórico';

  @override
  String get educationHubHistorySub => 'Todas as tarefas concluídas';

  @override
  String get educationHeroThisWeek => 'ESTA SEMANA';

  @override
  String get educationHeroStudyLabel => 'estudado';

  @override
  String get educationPomodoroAppBar => 'Educação · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Sessão $session · $minutes minutos restantes.';
  }

  @override
  String get educationPomodoroFocusMode => 'modo de foco';

  @override
  String get educationPomodoroShortBreak => 'pausa curta';

  @override
  String get educationPomodoroLongBreak => 'pausa longa';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Continuar';

  @override
  String get educationPomodoroBreak => 'Pausa';

  @override
  String get educationPomodoroReset => 'Redefinir';

  @override
  String get educationPomodoroTodaySessions => 'SESSÕES DE HOJE';

  @override
  String get educationPomodoroTodayTotalFocus => 'Foco total de hoje';

  @override
  String get educationHistoryAppBar => 'Educação · Histórico';

  @override
  String get educationHistoryStudyHistory => 'HISTÓRICO DE ESTUDO';

  @override
  String get educationHistorySubtitle => 'Consistência e semanas recentes.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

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
      'Mapa de calor de consistência';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 dias';

  @override
  String get educationRoutineEditorAppBar => 'Educação · Editar programação';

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
  String get educationRoutineEditorSubjectOptional => 'Assunto (opcional)';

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
    return 'Hoje trabalhado $minutes min';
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
  String get educationTaskDetailMarkCompleted => 'Marcar como concluído';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarefa concluída';

  @override
  String get educationTaskDetailTodayActivity => 'ATIVIDADE DE HOJE';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min trabalhados';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% salvo';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educação · Rastreador';

  @override
  String get educationTrackerDetailNotFound => 'Rastreador não encontrado.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESSO ATUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Esta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos atrás da meta';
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
      'PONTUAÇÃO DE SAÚDE DO RASTREADOR';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Pontuação: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Está tudo ótimo!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Pontuação: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros consistentes...';

  @override
  String get educationTrackerDetailForecast => 'PREVISÃO DE LONGO PRAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'No seu ritmo atual (méd. 140 min/semana), você alcançará ~78% da sua meta anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugestão de meta adaptável';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Você está superando sua meta semanal ($percent%)! Aumentamos em 10%?';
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
  String get educationWeeklyReviewAppBar => 'Educação · Avaliação semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando relatório...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Erro: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'ESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Seu desempenho semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'DESEMPENHO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours estudado';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Você concluiu $score% das suas metas esta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR ASSUNTO';

  @override
  String get educationWeeklyReviewAiCoachTag => 'TREINADOR IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar metas automaticamente';

  @override
  String get educationAnalyticsAppBar => 'Educação · Análises';

  @override
  String get educationAnalyticsSubtitle => 'Mapa dos seus 30 dias.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Horas totais';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => 'Sequência';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Foco %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DIAS · HORAS DIÁRIAS';

  @override
  String get educationAnalyticsLegendLow => 'pouco';

  @override
  String get educationAnalyticsLegendHigh => 'muito';

  @override
  String get educationAnalyticsLegendToday => 'hoje';

  @override
  String get educationAnalyticsFocusByHour => 'INTENSIDADE DE FOCO POR HORA';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUIÇÃO POR ASSUNTO';

  @override
  String get educationAnalyticsFootnote =>
      'O % de foco considera interrupções durante o pomodoro e uso do telefone. A intensidade por hora é móvel de 90 dias.';

  @override
  String get educationWeeklyPlanAppBar => 'Educação · Plano semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'META SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Defina sua meta.';

  @override
  String get educationWeeklyPlanTotalHours => 'Total de horas semanais';

  @override
  String get educationWeeklyPlanAllocate => 'ALOCAR TEMPO';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribua suas horas-meta entre os cursos ativos.';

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
      '+ Adicionar transação / modelo';

  @override
  String get financeHubSheetTitle => 'Finanças · Adicionar transação / modelo';

  @override
  String get financeHubSheetSubtitle =>
      'Transação rápida, modelo financeiro pronto ou gestão.';

  @override
  String get financeSectionQuickTransaction => 'TRANSAÇÃO RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Entrada rápida de transação';

  @override
  String get financeHubQuickEntrySub =>
      'Receita, despesa, transferência · em um único formulário';

  @override
  String get financeSectionFinanceTemplates => 'MODELOS FINANCEIROS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de orçamento';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Base zero, Envelope · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle =>
      'Estratégias de investimento';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planos de pagamento de dívidas';

  @override
  String get financeHubDebtPlansSub => 'Bola de neve, Avalanche, Consolidação';

  @override
  String get financeSectionManagement => 'GESTÃO';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gestão de carteira';

  @override
  String get financeHubPortfolioMgmtSub => 'Distribuição de ativos';

  @override
  String get financeHubBudgetSub => 'Limites de categoria';

  @override
  String get financeHubGoalsSub => 'Fundo de emergência, casa, férias';

  @override
  String get financeHubSubscriptionsSub => 'Ver ativas + não utilizadas';

  @override
  String get financeHubNewsSub => 'Mercado + carteira';

  @override
  String get financeHubRulesTitle => 'Regras de categoria automáticas';

  @override
  String get financeHubRulesSub => 'Estabelecimento → categoria';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMÔNIO LÍQUIDO';

  @override
  String get financeEntryAddIncomeTitle => 'Adicionar receita';

  @override
  String get financeEntryAddExpenseTitle => 'Adicionar despesa';

  @override
  String get financeEntryAddSavingsTitle => 'Adicionar poupança';

  @override
  String get financeEntryDefaultTitle => 'Finanças';

  @override
  String get financeEntryNounIncome => 'Receita';

  @override
  String get financeEntryNounExpense => 'Despesa';

  @override
  String get financeEntryNounSavings => 'Poupança';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoje';

  @override
  String get financeEntryAmountLabel => 'VALOR';

  @override
  String get financeEntryCategoryLabel => 'CATEGORIA';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVESTIMENTO ALVO';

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
  String get financeCategoryGroceries => 'Mercado';

  @override
  String get financeCategoryFood => 'Alimentação';

  @override
  String get financeCategoryTransport => 'Transporte';

  @override
  String get financeCategoryBills => 'Contas';

  @override
  String get financeCategoryHealth => 'Saúde';

  @override
  String get financeCategoryEntertainment => 'Entretenimento';

  @override
  String get financeCategoryEducation => 'Educação';

  @override
  String get financeCategoryOther => 'Outros';

  @override
  String get financeQuickAiCategorized =>
      'Marquei como a categoria \"Mercado\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Localização + valor + hora → corresponde ao padrão do supermercado Migros. Se estiver errado, altere abaixo.';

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
  String get financeRulesHeroTitle => 'Regras de categoria\nautomáticas.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGRAS DE AUTOCATEGORIA · $count ATIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Quando uma transação chega, estas regras são verificadas em ordem; a primeira categoria correspondente é atribuída.\"';

  @override
  String get financeRulesStatActive => 'regras ativas';

  @override
  String get financeRulesStatTotal => 'regras no total';

  @override
  String get financeRulesStatAccuracy => 'taxa de precisão';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regra \"$name\" excluída';
  }

  @override
  String get financeRulesFooterNote =>
      'As regras são executadas em ordem. Se não houver correspondência, a IA sugere uma categoria — aprove ou corrija, e ela aprende para a próxima vez.';

  @override
  String get financeRulesDismissDelete => 'Excluir';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridade $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Ainda não há regras. Adicione uma para que as transações futuras sejam categorizadas automaticamente.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Criar primeira regra';

  @override
  String get financeRulesEditorTitle => 'Nova regra.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Escreva uma condição, escolha a categoria de destino. Vou testá-la na primeira transação.\"';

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
  String get financeRulesCategoryHint => 'cafés';

  @override
  String get financeRulesApplyNote =>
      '\"Vou aplicar esta regra às transações dos últimos 30 dias — as correspondências são categorizadas automaticamente.\"';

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
  String get financeNewsHeroTitle => 'As manchetes de hoje.';

  @override
  String get financeNewsEmptyState => 'Sem notícias.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Erro: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Alta';

  @override
  String get financeNewsSentimentNegative => 'Baixa';

  @override
  String get financeNewsSentimentNeutral => 'Neutro';

  @override
  String get financePortfolioSectionAllocation => 'ALOCAÇÃO';

  @override
  String get financePortfolioSectionHoldings => 'POSIÇÕES';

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
      'Os dados de uso são calculados a partir dos seus extratos bancários salvos + a frequência com que você abre o app.';

  @override
  String get financeSubsUnusedBadge => 'Não utilizada';

  @override
  String get healthTopBarLabel => 'Áreas · Saúde';

  @override
  String get healthPillToday => 'Hoje';

  @override
  String get healthPillTraining => 'Treino';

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
  String get healthAddRoutineLog => '+ Adicionar rotina / registo';

  @override
  String get healthStressNowLevel => 'NÍVEL DE ESTRESSE ATUAL';

  @override
  String get healthStressCalm => 'Calmo';

  @override
  String get healthStressVeryHigh => 'Muito alto';

  @override
  String get healthStressSaveNow => 'Registar agora';

  @override
  String get healthLast24Hours => 'ÚLTIMAS 24 HORAS';

  @override
  String get healthStressLevelLabel => 'Nível de estresse';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Estresse $level/10 guardado';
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
  String get healthMeasureHip => 'Anca (cm)';

  @override
  String get healthMeasureChest => 'Peito (cm)';

  @override
  String get healthMeasureArm => 'Braço (cm)';

  @override
  String get healthValueLabel => 'Valor';

  @override
  String get healthValueHintExample => 'ex. 75.5';

  @override
  String get healthSaveButton => 'Guardar';

  @override
  String get healthRecentMeasurements => 'MEDIÇÕES RECENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value guardado';
  }

  @override
  String get healthHubSheetTitle => 'Saúde · Adicionar rotina / registo';

  @override
  String get healthHubSheetSubtitle =>
      'Escolhe um registo rápido, um modelo pronto ou o centro de gestão.';

  @override
  String get healthQuickLog => 'REGISTO RÁPIDO';

  @override
  String get healthAddActivity => 'Adicionar atividade';

  @override
  String get healthAddActivitySub =>
      'Treino, refeição, medição — num só formulário';

  @override
  String get healthReadyTemplates => 'MODELOS PRONTOS';

  @override
  String get healthWorkoutPrograms => 'Programas de treino';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planos de nutrição';

  @override
  String get healthNutritionPlansSub =>
      'Mediterrânica, Keto, JI, Definição/Volume · 9 planos';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => 'Stacks de suplementos';

  @override
  String get healthSupplementStacksSub => 'Manhã, noite, pré-treino · 8 stacks';

  @override
  String get healthManagement => 'GESTÃO';

  @override
  String get healthTrainingManagementMenu => 'Gestão de treino';

  @override
  String get healthTrainingManagementMenuSub => 'Plano, série, progresso';

  @override
  String get healthNutritionManagementMenu => 'Gestão de nutrição';

  @override
  String get healthNutritionManagementMenuSub =>
      'Meta de macros, modelo de refeições';

  @override
  String get healthMedsSupplementMenu => 'Medicação e suplementos';

  @override
  String get healthMedsSupplementMenuSub => 'Regime ativo';

  @override
  String get healthRoutinesMenu => 'Rotinas';

  @override
  String get healthRoutinesMenuSub => 'Protocolo de manhã/noite';

  @override
  String get healthTimelineMenu => 'Cronologia de saúde';

  @override
  String get healthTimelineMenuSub => 'Eventos, marcos';

  @override
  String get healthRecoveryMenu => 'Análise de recuperação';

  @override
  String get healthRecoveryMenuSub => 'VFC, sono, carga de estresse';

  @override
  String get healthStressAnalyticsMenu => 'Análise de estresse';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frequência';

  @override
  String get healthPss10Menu => 'Escala PSS-10';

  @override
  String get healthPss10MenuSub => '10 perguntas · estresse percebido';

  @override
  String get healthIntegrationsMenu => 'Integrações de saúde';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlations, performance & deficiency insights';

  @override
  String get healthBiologyMenu => 'Biology & vitals';

  @override
  String get healthBiologyMenuSub => 'Vital trends, blood & nutrient panels';

  @override
  String get healthBodyMenu => 'Body measurements';

  @override
  String get healthBodyMenuSub => 'Waist, hips, chest & arm';

  @override
  String get healthBloodworkMenu => 'Bloodwork';

  @override
  String get healthBloodworkMenuSub => 'Markers, reference ranges & trends';

  @override
  String get healthWellnessScoreMenu => 'Wellness score';

  @override
  String get healthWellnessScoreMenuSub => 'Daily readiness & domain breakdown';

  @override
  String get healthReadinessLabel => 'PRONTIDÃO';

  @override
  String get healthMetricMovement => 'Movimento';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Erro: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIA E SINAIS VITAIS';

  @override
  String get healthVitalTrendsTitle => 'Tendências vitais e painel.';

  @override
  String get healthVitalTrendsHeader => 'TENDÊNCIAS VITAIS';

  @override
  String get healthBloodPanelHeader => 'PAINEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Último painel sanguíneo';

  @override
  String get healthStatusNormal => 'Normal';

  @override
  String get healthNutrientPanelHeader => 'PAINEL DE NUTRIENTES';

  @override
  String get healthStatusLow => 'Baixo';

  @override
  String get healthRecordsHeader => 'REGISTOS DE SAÚDE';

  @override
  String get healthAllergies => 'Alergias';

  @override
  String get healthNotRecorded => 'Não registado';

  @override
  String get healthVitalHeartRate => 'Frequência cardíaca';

  @override
  String get healthVitalBloodOxygen => 'Oxigénio no sangue';

  @override
  String get healthVitalBodyTemp => 'Temperatura corporal';

  @override
  String get healthVitalBloodGlucose => 'Glicose no sangue';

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
  String get healthTodaysBalanceTitle => 'O equilíbrio de hoje.';

  @override
  String get healthMealTimelineHeader => 'CRONOLOGIA DE REFEIÇÕES';

  @override
  String get healthLowProteinWarning =>
      'Baixa ingestão de proteína — podes considerar um batido de proteína.';

  @override
  String get healthMacroCalories => 'Calorias';

  @override
  String get healthMacroProtein => 'Proteína';

  @override
  String get healthMacroCarbs => 'Carboidratos';

  @override
  String get healthMacroFat => 'Gordura';

  @override
  String get healthTrainingTopBarLabel => 'Saúde · Treino';

  @override
  String get healthFitnessBodyHeader => 'FITNESS E CORPO';

  @override
  String get healthTrainingFormTitle => 'Treino e forma.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESSO SEMANAL';

  @override
  String get healthSparklineSoon => 'Sparkline (em breve)';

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
  String get healthNoDataYet => 'Ainda sem dados.';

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
    return 'Confiança baixa ($percent%). Faltam alguns dados (Sono, VFC ou Atividade).';
  }

  @override
  String get healthDomainDistribution => 'REPARTIÇÃO POR ÁREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Last 7 days · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIDENCE $percent%';
  }

  @override
  String get healthScoreLoadError => 'The score can\'t be computed right now.';

  @override
  String get healthDimFitness => 'Fitness';

  @override
  String get healthDimStrength => 'Strength';

  @override
  String get healthDimSleep => 'Sleep';

  @override
  String get healthDimNutrition => 'Nutrition';

  @override
  String get healthDimStress => 'Stress';

  @override
  String get healthDimCardio => 'Cardiometabolic';

  @override
  String get healthHowTitle => 'HOW THIS SCORE IS CALCULATED';

  @override
  String get healthHowShrinkage =>
      'Each area gets a confidence level based on how much data you\'ve logged. Low-confidence areas are pulled toward the neutral 70 and carry less weight — sparse data can\'t fake a strong score.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Weight $weight% · confidence $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: not included — not enough data yet';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'System-strain adjustment: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Recovery-balance adjustment: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active of $total areas have enough data · average confidence $percent%';
  }

  @override
  String get healthFactors => 'Fatores';

  @override
  String get healthSuggestion => 'Sugestão';

  @override
  String get healthMedicalDisclaimer =>
      'Para fins informativos; não é aconselhamento médico.';

  @override
  String get healthMedTopBarLabel => 'Saúde · Medicação';

  @override
  String get healthMedSupplementHeader => 'MEDICAÇÃO E SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'O plano de hoje.';

  @override
  String get healthTodaysScheduleHeader => 'PLANO DE HOJE';

  @override
  String get healthNoMedsToday => 'Sem medicação agendada para hoje.';

  @override
  String get healthInteractionWarning => 'Aviso de interação';

  @override
  String get healthInteractionWarningBody =>
      'O magnésio e os antibióticos podem interagir se tomados num intervalo de 2 horas.';

  @override
  String get healthSupplementStackHeader => 'STACK DE SUPLEMENTOS';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'Não foi possível guardar a medicação: $error';
  }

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
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count MARCADORES · 3 FORA DO INTERVALO';
  }

  @override
  String get healthAddPanelButton => '+ Adicionar painel';

  @override
  String get healthDownloadPdf => 'Transferir como PDF';

  @override
  String get healthShareWithDoctor => 'Partilhar com o médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arrasta e larga os PDFs dos painéis ou tira uma foto — a IA extrai os marcadores automaticamente. Os intervalos de referência são normalizados por laboratório.';

  @override
  String get healthBloodworkEntryTitle => 'Novo registo';

  @override
  String get healthMarkerLabel => 'Marcador';

  @override
  String get healthNoteOptionalHint => 'Nota (opcional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker guardado';
  }

  @override
  String get healthMarkerSearchHint => 'Pesquisar marcador…';

  @override
  String get healthStatusOutOfOptimal => 'Fora do ideal';

  @override
  String get healthMarkerNotFound => 'Marcador não encontrado';

  @override
  String get healthEnterNewValue => 'Introduzir novo valor';

  @override
  String get healthReferenceRange => 'Intervalo de referência';

  @override
  String get healthStatusOptimal => 'Ideal';

  @override
  String get healthStatusBorderlineLong => 'Limítrofe';

  @override
  String get healthStatusHigh => 'Alto';

  @override
  String get healthWhenLow => 'Quando está baixo';

  @override
  String get healthWhenHigh => 'Quando está alto';

  @override
  String get healthImpactDisclaimer =>
      'Possible associations, not a diagnosis — discuss any result with a clinician.';

  @override
  String get bloodTrendTitle => 'Trend';

  @override
  String get bloodTrendSingle =>
      'You need at least two tests to see a trend — your curve will appear here after your next test.';

  @override
  String get bloodTrendLatest => 'Latest';

  @override
  String get bloodTrendPrevious => 'Previous';

  @override
  String get bloodTrendRising => 'Rising';

  @override
  String get bloodTrendFalling => 'Falling';

  @override
  String get bloodTrendStable => 'Stable';

  @override
  String get bloodConsultPersistent =>
      'This value has shown up outside the reference range in your last two tests. You might consider talking to a healthcare professional.';

  @override
  String get bloodConsultSevere =>
      'This value is well outside the reference range. You might consider talking to a healthcare professional.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS doesn\'t diagnose; this is only a summary of your own data. Talk to your doctor about decisions.';

  @override
  String get healthTrainingManagementTitle => 'Gestão de treino';

  @override
  String get healthAddProgram => 'Adicionar programa';

  @override
  String get healthMedsManagementTitle => 'Medicação e suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratório de nutrição';

  @override
  String get healthRoutinesManagementTitle => 'Rotinas diárias e semanais';

  @override
  String get healthPss10ScreenTitle => 'Avaliação PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Cronologia de saúde';

  @override
  String get healthConnectScreenTitle => 'Integrações de saúde';

  @override
  String get healthAnalyticsScreenTitle => 'Análise de saúde';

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
    return '$hours h de sono';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Sequência $days dias';
  }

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
  String homeMetricHabits(Object count) {
    return '$count hábitos';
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
  String get lifeCenterScreenTitle => 'Centro de vida';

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
  String get lifeAddLife => '+ Adicionar vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINHAMENTO ESTE MÊS';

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
  String get lifeThisQuarter => 'Este trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDÊNCIA DE ALINHAMENTO MENSAL';

  @override
  String get lifeTrendThisWeek => 'Esta semana';

  @override
  String get lifeTrendAverage => 'Média';

  @override
  String get lifeTrendLastWeek => 'Semana passada';

  @override
  String get lifeTrendTwoWeeksAgo => '2 semanas atrás';

  @override
  String get lifeTrendThreeWeeksAgo => '3 semanas atrás';

  @override
  String get lifeTrendMonthly => 'Mensal';

  @override
  String get lifeTrendRising => 'em alta';

  @override
  String get lifeTrendFalling => 'em queda';

  @override
  String get lifeTrendNotEnoughData => 'Ainda não há dados suficientes';

  @override
  String get lifeCharacterEmptyMessage =>
      'Gerencie seus traços de caráter na tela dedicada da fazenda.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir fazenda de caráter';

  @override
  String get lifeVisionEmptyMessage =>
      'Escreva suas visões de 1/3/5/10 anos no caderno dedicado.';

  @override
  String get lifeOpenVisionNotebook => 'Abrir caderno de visão';

  @override
  String get lifeJournalHint => 'O que está em sua mente hoje?';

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
      'Metas, modelos, ferramentas — tudo em um menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'METAS E GESTÃO';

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
  String get lifeHubLifeCenter => 'Life center';

  @override
  String get lifeHubLifeCenterSub =>
      'Log what mattered today — it feeds your alignment score';

  @override
  String get todayQuickChipLifeCenter => '+ life center';

  @override
  String get lifeHubLifestyle => 'Lifestyle';

  @override
  String get lifeHubLifestyleSub =>
      'Films, series, books and games captured from your journal';

  @override
  String get lifeHubTemplates => 'Template browser';

  @override
  String get lifeHubTemplatesSub => 'Ready-made programs across every domain';

  @override
  String get lifeHubSectionTemplates => 'MODELOS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Estruturas de hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditação';

  @override
  String get lifeHubBreathingExercises => 'Exercícios de respiração';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratidão e diário';

  @override
  String get lifeHubGoalFrameworks => 'Estruturas de metas';

  @override
  String get lifeHubSectionTools => 'FERRAMENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Projetos';

  @override
  String get lifeHubProjectsSub => 'Projetos do trimestre ativo';

  @override
  String get lifeHubCharacterFarm => 'Fazenda de caráter';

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
      'Renda passiva vs. fôlego de despesas';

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
  String get lifeHubMeditationProgramsSub => '6 programas · 7-30 dias';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Nenhum hábito adicionado ainda';

  @override
  String get lifeHabitsEmptyHint => 'Toque no botão + abaixo para começar';

  @override
  String get lifeHabitsAllDone => 'Ótimo! Todos os hábitos concluídos!';

  @override
  String get lifeHabitsKeepGoing => 'Continue, você está quase lá!';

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
  String get lifeFreqWeekdays => 'Dias de semana';

  @override
  String get lifeFreqWeekends => 'Fins de semana';

  @override
  String get lifeFreqCustom => 'Personalizado';

  @override
  String get lifeFreqFlexible => 'Flexible';

  @override
  String get lifeWeeklyTargetLabel => 'Days per week';

  @override
  String get lifeWeeklyTargetHint =>
      'Missing a day won\'t break anything — only the week counts.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target this week';
  }

  @override
  String get lifeAddHabitButton => 'Adicionar hábito';

  @override
  String get lifeQpEmptyTitle => 'Nenhum plano trimestral ativo';

  @override
  String get lifeQpEmptyBody =>
      'Crie um plano de 12 semanas e\ndirecione sua energia para o que importa.';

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
  String get lifeQpTimelineTitle => 'Cronograma de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaração de visão';

  @override
  String get lifeQpVisionHint =>
      'Sobre o que você quer que seja este trimestre?';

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
  String get lifeTargetValue => 'Valor-alvo';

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
  String get lifeCenterScoreLifeCenter => 'Centro de vida';

  @override
  String get lifeCenterScoreSleep => 'Sono';

  @override
  String get lifeCenterLongTermQuestion =>
      'O QUE VOCÊ FEZ HOJE PELAS SUAS METAS DE LONGO PRAZO?';

  @override
  String get lifeCenterEntryHint =>
      'Ex.: estudei 2 horas para a prova, enviei 3 candidaturas...';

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
  String get lifeGoalTargetValue => 'Valor-alvo';

  @override
  String get lifeGoalUnit => 'Unidade';

  @override
  String get lifeGoalUnitHint => 'km, R\$, livros...';

  @override
  String get lifeGoalDeadline => 'Prazo final';

  @override
  String get lifeGoalPickDate => 'Escolher data...';

  @override
  String get lifeGoalMilestones => 'Marcos';

  @override
  String get lifeGoalAddMilestone => 'Adicionar marco';

  @override
  String get lifeGoalPriority => 'Prioridade';

  @override
  String get lifeGoalPriorityLow => 'Baixa';

  @override
  String get lifeGoalPriorityMedium => 'Média';

  @override
  String get lifeGoalPriorityHigh => 'Alta';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Criar meta';

  @override
  String get lifeGoalActiveGoals => 'Metas ativas';

  @override
  String get lifeMilestoneDialogTitle => 'Marco';

  @override
  String get lifeMilestoneNameHint => 'Nome do submeta';

  @override
  String get lifeMilestoneDateOptional => 'Escolher data (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Insira um título para a meta';

  @override
  String get lifeGoalCreated => 'Meta criada';

  @override
  String get lifeLifestyleHubTitle => 'Hub de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Assistir';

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
  String get lifeBreathingTitle => '4 minutos de respiração.';

  @override
  String get lifeBreathingPhaseInhale => 'inspire';

  @override
  String get lifeBreathingPhaseHold => 'segure';

  @override
  String get lifeBreathingPhaseExhale => 'expire';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'box';

  @override
  String get lifeBreathingPatternCalm => 'calmo';

  @override
  String get lifeBreathingPatternBalance => 'equilíbrio';

  @override
  String get lifeBreathingPatternLong => 'longo';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Retomar';

  @override
  String get lifeCharacterTitle => 'Fazenda de caráter.';

  @override
  String get lifeCharacterAvgLast30d => 'MÉDIA · ÚLTIMOS 30 D';

  @override
  String get lifeCharacterFooter =>
      'As pontuações dos traços são calculadas automaticamente a partir da correlação de dados de diário, hábitos, finanças e humor. Não podem ser editadas manualmente — mudam com o viver.';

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
  String get lifeFreedomAssumptionMonthlyDca => 'DCA mensal';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Retorno anual esperado';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflação';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retirada segura';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital-alvo';

  @override
  String get lifeFreedomDisclaimer =>
      'Isto é uma estimativa, não um conselho de investimento. Você pode ajustar o modelo pelas premissas.';

  @override
  String get lifeGratitudeTitle => 'A gratidão de hoje.';

  @override
  String get lifeGratitudePrompt => '\"3 coisas para hoje...\"';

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
      'Sua visão alimenta suas metas e o painel de alinhamento. Ver alinhamento de metas →';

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
  String get miscVehicleHubChip => '+ Combustível / Serviço / Modelo';

  @override
  String get miscVehiclePillToday => 'Hoje';

  @override
  String get miscVehiclePillService => 'Serviço';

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
      'Adicione combustível, serviço, uma despesa ou um modelo de manutenção.';

  @override
  String get miscVehicleSectionQuickAdd => 'ADIÇÃO RÁPIDA';

  @override
  String get miscVehicleQuickFuelTitle => 'Abastecimento';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, preço, posto';

  @override
  String get miscVehicleQuickServiceTitle => 'Registo de serviço';

  @override
  String get miscVehicleQuickServiceSub => 'Óleo, filtro, peças';

  @override
  String get miscVehicleQuickExpenseTitle => 'Despesa';

  @override
  String get miscVehicleQuickExpenseSub => 'Estacionamento, portagem, seguro';

  @override
  String get miscVehicleSectionTemplates => 'MODELOS DE MANUTENÇÃO';

  @override
  String get miscVehicleTplScheduleTitle => 'Calendário de serviço';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · padrão';

  @override
  String get miscVehicleTplByFuelTitle => 'Por tipo de combustível';

  @override
  String get miscVehicleTplByFuelSub =>
      'Gasolina, diesel, específico para híbrido/EV';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparação sazonal';

  @override
  String get miscVehicleTplSeasonalSub => 'Inverno (outubro) · Verão (março)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'média últimos 30 dias';

  @override
  String get miscVehicleKpiThisMonth => 'ESTE MÊS';

  @override
  String get miscVehicleKpiMonthly => 'MENSAL';

  @override
  String get miscVehicleKpiMonthlySub => 'combustível + serviço';

  @override
  String get miscProgramsTopBarLabel => 'Programas';

  @override
  String get miscProgramsHeroSubtitle =>
      'Uma estrutura de vários dias, evolução gradual. Uma mudança muito mais profunda do que um único hábito.';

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
    return '✓ Iniciou o programa \"$name\"';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Falha ao carregar: $error';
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
    return '✓ Iniciou o programa \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DIAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" em pausa — retome quando quiser';
  }

  @override
  String get miscProgramAbandonTitle => 'Abandonar o programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" será interrompido. O teu progresso fica guardado e podes recomeçar a qualquer momento.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Abandonar';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" interrompido';
  }

  @override
  String get miscProgramAbandonFooter => 'Abandonar programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Dia $day';
  }

  @override
  String get miscProgramPausedBadge => 'EM PAUSA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" está em pausa. Retoma quando quiseres — continuarás a partir do dia em que paraste, sem perder dias.';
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
  String get miscProgramFinishedBadge => 'CONCLUÍDO';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days dias concluídos 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Cria a tua própria rotina no Smart Builder';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · A TUA CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'A preparar a tua carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Relatório Z';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count relatórios';
  }

  @override
  String get miscZRaporuTitle => 'Relatório Z diário';

  @override
  String get miscZRaporuSubtitle => 'Resume o teu dia em 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      'Aumenta a consistência do teu Relatório Z diário! Enviaste 4 relatórios nos últimos 7 dias.';

  @override
  String get miscZRaporuRecording => 'A gravar...';

  @override
  String get miscZRaporuTapToSpeak => 'Toca para falar';

  @override
  String get miscZRaporuTextHint => 'Ou escreve aqui...';

  @override
  String get miscZRaporuExtractFields => 'Áreas a extrair';

  @override
  String get miscZRaporuModuleHealth => 'Saúde';

  @override
  String get miscZRaporuModuleFinance => 'Finanças';

  @override
  String get miscZRaporuModuleEducation => 'Educação';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar o meu relatório';

  @override
  String get miscZRaporuExtractedData => 'Dados extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Relatórios anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count dados extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Introduz texto ou grava';

  @override
  String get miscZRaporuProcessing => 'A processar relatório...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMAÇÃO';

  @override
  String get miscPaywallDisclaimerBody =>
      'A subscrição renova-se automaticamente no fim de cada período; podes cancelar quando quiseres. O pagamento é cobrado através da App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Direito de rescisão';

  @override
  String get miscPaywallTermsOfUse => 'Termos de utilização';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidade';

  @override
  String get miscPaywallFree => 'Grátis';

  @override
  String get miscPaywallProductUnavailable =>
      'O produto selecionado não pode ser obtido da loja neste momento. Tenta novamente dentro de alguns segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'A tua compra está a aguardar aprovação. Serás notificado quando for confirmada.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Falha na restauração: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Falha na compra: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain é uma funcionalidade Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Inicia a tua subscrição para desbloquear todas as áreas e aceder a análises avançadas.';

  @override
  String get miscPaywallUpgrade => 'Atualizar';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexão';

  @override
  String get miscWeeklyTitle => 'Relatório Z';

  @override
  String get miscWeeklySectionEssence => 'A ESSÊNCIA DESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXÃO · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETIRO DE 3 PERGUNTAS';

  @override
  String get miscErrorStateTitle => 'Algo correu mal';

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
      'Ativar recursos de IA (as consultas são enviadas ao Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'Seus dados anteriores NÃO são usados para treinar a IA. Você pode desativar depois em Eu → Privacidade.';

  @override
  String get onboardingConsentSyncTitle => 'Sincronização na nuvem (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Deixe desativado se preferir.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar e iniciar';

  @override
  String get onboardingRecoTopBar => 'Recomendado para você';

  @override
  String get onboardingRecoTitle => 'Por onde começamos?';

  @override
  String get onboardingRecoSubtitle =>
      'Escolha uma área — vou sugerir um conjunto inicial com base científica.';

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
      'Selecionado a partir das suas respostas de integração — altere se quiser.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TEMPO DIÁRIO';

  @override
  String get onboardingRecoTimeLow => 'Pouco · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Médio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Bastante · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quero um programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Adiciona uma jornada gradual de vários dias.';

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
      'Sua escolha constrói o LifeOS ao seu redor — painéis, metas padrão e sugestões de IA se moldam de acordo.';

  @override
  String get onboardingPersonaConfirmEmpty => 'ESCOLHA UMA IDENTIDADE';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRMAR MINHA IDENTIDADE →';

  @override
  String get onboardingPersonaAthleteTitle => 'Atleta';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Desempenho, recuperação, treino';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profissional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produtividade, finanças, equilíbrio';

  @override
  String get onboardingPersonaStudentTitle => 'Estudante';

  @override
  String get onboardingPersonaStudentTagline => 'Estudo, flashcards, foco';

  @override
  String get onboardingPersonaParentTitle => 'Mãe/Pai';

  @override
  String get onboardingPersonaParentTagline => 'Família, rotina, planejamento';

  @override
  String get onboardingPersonaRetireeTitle => 'Aposentado';

  @override
  String get onboardingPersonaRetireeTagline => 'Saúde, social, hobbies';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Empreendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKRs, métricas, crescimento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizado';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos os painéis ativados, configure você mesmo';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de saúde';

  @override
  String get onboardingHealthStep1Title => 'Informações básicas';

  @override
  String get onboardingHealthStep1Desc =>
      'Precisamos disso para calcular com precisão sua TMB e seu GET.';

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
      'Alguma condição, alergia ou medicação ativa?';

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
  String get onboardingHealthGoalMaintain => 'Manter';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposição';

  @override
  String get onboardingHealthStep4Title => 'Nível de atividade';

  @override
  String get onboardingHealthStep4Desc => 'Quão ativo você é em média?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentário (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Leve (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderado (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Ativo (1.725)';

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
  String get onboardingHealthDietLowCarb => 'Baixo carboidrato';

  @override
  String get onboardingHealthStep6Title => 'Estrutura de treino';

  @override
  String get onboardingHealthStep6Desc =>
      'Defina sua divisão de treino semanal.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Rascunho da estrutura de divisão... Toque em Avançar por enquanto.';

  @override
  String get onboardingHealthStep7Title => 'Construtor de exercícios';

  @override
  String get onboardingHealthStep7Desc =>
      'Escolha seus exercícios para cada dia.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crie sua rotina... Toque em Avançar para ir ao cardio';

  @override
  String get onboardingHealthStep8Title => 'Meta de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minutos-alvo semanais.';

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
  String get onboardingHealthStep10Desc => 'Mire em 7–9 horas por noite.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar e criar o motor';

  @override
  String get onboardingHealthStep11Desc =>
      'Aqui estão seus valores de referência calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Objetivo';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calorias-alvo';

  @override
  String get onboardingHealthSummaryProtein => 'Proteína';

  @override
  String get onboardingHealthSummaryFat => 'Gordura';

  @override
  String get onboardingHealthSummaryCarbs => 'Carboidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Criando...';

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
      'Como você obtém sua renda principal?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salário';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Autônomo';

  @override
  String get onboardingFinanceIncomeMixed => 'Misto';

  @override
  String get onboardingFinancePayFreqLabel => 'FREQUÊNCIA DE PAGAMENTO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'Quinzenal';

  @override
  String get onboardingFinancePayMonthly => 'Mensal';

  @override
  String get onboardingFinanceStep2Title => 'Números mensais';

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
      'Você tem dívidas ativas ou obrigações em curso?';

  @override
  String get onboardingFinanceDebtNo => 'Sem dívidas';

  @override
  String get onboardingFinanceDebtYes => 'Com dívidas';

  @override
  String get onboardingFinanceObligationLabel => 'NÍVEL DE OBRIGAÇÃO';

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
      'Quão confortável você está com o risco de investimento?';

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
  String get onboardingFinanceStep5Title => 'Portfólio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Adicione seus ativos atuais se quiser. Você pode pular esta etapa.';

  @override
  String get onboardingFinanceAddAsset => 'Adicionar ativo';

  @override
  String get onboardingFinanceStep6Title => 'Metas de poupança';

  @override
  String get onboardingFinanceStep6Subtitle => 'Defina suas metas financeiras.';

  @override
  String get onboardingFinanceSavingsRate => 'Taxa de poupança';

  @override
  String get onboardingFinanceEmergencyFund => 'Fundo de emergência';

  @override
  String get onboardingFinanceMonthlySavings => 'Poupança mensal';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Meta do fundo de emergência';

  @override
  String get onboardingFinanceStep7Title => 'Revisar e criar';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Seu ambiente financeiro está pronto.';

  @override
  String get onboardingFinanceSubmitButton => 'Concluir configuração';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de renda';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frequência de pagamento';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Despesas fixas';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Perfil de risco';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizonte';

  @override
  String get onboardingFinanceSummaryAssets => 'Ativos';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Poupança-alvo';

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
  String get routinesModuleAll => 'Todas';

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
      'Escolha uma da biblioteca de modelos ou crie a sua do zero.';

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
      'Sequência gentil: 1 falha permitida';

  @override
  String get routinesCompleteTodayTooltip => 'Concluir hoje';

  @override
  String get routinesDetailTopBarTitle => 'Rotina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Sequência gentil';

  @override
  String get routinesPillStrictStreak => 'Sequência rígida';

  @override
  String get routinesHeatmapSectionLabel => 'ÚLTIMAS 12 SEMANAS';

  @override
  String get routinesConsistencySectionLabel =>
      'CONSISTÊNCIA · MÉDIA DE 7 DIAS';

  @override
  String get routinesEditButton => 'Editar';

  @override
  String get routinesCompleteTodayButton => 'Concluir hoje';

  @override
  String get routinesDeleteRoutineButton => 'Excluir rotina';

  @override
  String get routinesTemplateSourceLabel => 'FONTE DO MODELO';

  @override
  String get routinesIdentityLabel => 'IDENTIDADE · POR QUÊ';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Sua curva de consistência aparecerá aqui à medida que você concluir alguns dias.';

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
      'Adicione a sua em vez de um modelo. Tudo em uma só tela.';

  @override
  String get routinesBuilderNameLabel => 'Nome';

  @override
  String get routinesBuilderNameHint => 'ex.: 10 min de meditação matinal';

  @override
  String get routinesBuilderIdentityLabel => 'Identidade · Por quê (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Quem esta rotina faz de você? Hábitos baseados na identidade duram mais.';

  @override
  String get routinesBuilderIdentityHint =>
      'ex.: Quero ser uma pessoa saudável e disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => 'Como você acompanha?';

  @override
  String get routinesKindCheckbox => 'Marcar';

  @override
  String get routinesKindQuantity => 'Quantidade';

  @override
  String get routinesKindDuration => 'Duração (min)';

  @override
  String get routinesKindTargetByDate => 'Com prazo';

  @override
  String get routinesKindAvoid => 'Largar';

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
      'Rotina para largar: você evita algo que não quer fazer (álcool, telas, cigarro…). Marque cada dia limpo — sua sequência conta os \"dias limpos\".';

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
  String get routinesPickEndDate => 'Escolher data final';

  @override
  String get routinesHealthAutoLabel =>
      'Concluir automaticamente pela Saúde (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'O Apple Health / Health Connect marca esta rotina automaticamente quando seus passos diários ultrapassam 7.000. A permissão é solicitada no dispositivo.';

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
  String get routinesDescriptionHint => 'ex.: Todos os dias logo ao acordar';

  @override
  String get routinesReminderLabel => 'Lembrete';

  @override
  String get routinesReminderNone => 'Sem lembrete (adicionar)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      'O sistema de notificações chegará em uma atualização futura; por enquanto, fica apenas salvo.';

  @override
  String get routinesCriticalLabel => 'Rotina crítica';

  @override
  String get routinesCriticalSub =>
      'Pular esta rotina dá ao dia uma pontuação de \"pela metade\"';

  @override
  String get routinesGentleStreakLabel => 'Sequência gentil';

  @override
  String get routinesGentleStreakSub =>
      'Ligado: 1 falha permitida. Desligado: rígido — uma única falha zera a sequência.';

  @override
  String get routinesSaveChangesButton => 'Salvar alterações';

  @override
  String get routinesSaveRoutineButton => 'Salvar rotina';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Notificações e vínculo com rastreadores chegarão em uma atualização futura.';

  @override
  String get routinesInsightsTopBar => 'Insights';

  @override
  String get routinesInsightsEmpty =>
      'Ainda não há rotinas. Seus insights aparecerão aqui à medida que você adicionar e concluir algumas rotinas.';

  @override
  String get routinesInsightsHeading => 'Insights de rotinas';

  @override
  String get routinesStatActive => 'Rotinas ativas';

  @override
  String get routinesStatTotalCompletions => 'Conclusões totais';

  @override
  String get routinesStatLast30 => 'Últimos 30 dias';

  @override
  String get routinesStatConsistency => 'Consistência';

  @override
  String get routinesInsightMostConsistent => 'Mais consistente';

  @override
  String get routinesInsightStrongestWeekday => 'Seu dia mais forte';

  @override
  String get routinesModuleBreakdownLabel => 'DISTRIBUIÇÃO POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SAÚDE';

  @override
  String get routinesHealthSyncDescription =>
      'Lê dados de passos, sono e treino do Apple Health / Health Connect e conclui automaticamente as rotinas correspondentes. A permissão é solicitada no dispositivo.';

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
  String get routinesTodaySeeAll => 'Ver todas';

  @override
  String get routinesTodayEmptyTitle => 'Você ainda não tem rotinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Escolha uma da biblioteca de modelos ou crie sua própria rotina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Sequência gentil';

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
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona do mentor';

  @override
  String get settingsRowMentorPersonaSub => 'Escolha o tom de coaching da IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memória da IA';

  @override
  String get settingsRowAiMemorySub => 'Fatos que a IA lembra sobre você';

  @override
  String get settingsRowRoutinesTitle => 'Minhas rotinas';

  @override
  String get settingsRowRoutinesSub => 'Veja, conclua e edite rotinas ativas';

  @override
  String get settingsRowInsightsTitle => 'Insights';

  @override
  String get settingsRowInsightsSub =>
      'Consistência, rotina mais estável, distribuição de módulos';

  @override
  String get settingsRowBrainSetupTitle => 'Configuração do cérebro';

  @override
  String get settingsRowBrainSetupSub =>
      'Alimente o cérebro com seu perfil de saúde + eu atual/ideal + metas';

  @override
  String get settingsRowBrainInsightsTitle => 'Insights do cérebro';

  @override
  String get settingsRowBrainInsightsSub =>
      'Padrões entre áreas + faça perguntas pessoais ao cérebro';

  @override
  String get settingsRowZReportTitle => 'Relatório Z (Diário)';

  @override
  String get settingsRowZReportSub =>
      'Registre seu dia no cérebro toda noite por voz ou texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Configurações do cérebro';

  @override
  String get settingsRowBrainSettingsSub =>
      'Status do modelo + download + privacidade + redefinir o cérebro';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de vários dias — reset matinal de 21 dias, etc.';

  @override
  String get settingsRowHouseholdTitle => 'Casa';

  @override
  String get settingsRowHouseholdSub =>
      'Compartilhe dados com família / parceiro';

  @override
  String get settingsSectionFinance => 'FINANÇAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Regras de categoria automáticas';

  @override
  String get settingsRowCategoryRulesSub =>
      'Comerciante → atribuição de categoria';

  @override
  String get settingsRowSubscriptionsTitle => 'Assinaturas';

  @override
  String get settingsRowSubscriptionsSub =>
      'Acompanhe assinaturas ativas e não usadas';

  @override
  String get settingsSectionAccount => 'CONTA';

  @override
  String get settingsRowSignInTitle => 'Entrar / Cadastrar-se';

  @override
  String get settingsRowSignInSub => 'Para sincronização na nuvem';

  @override
  String get settingsRowSignOutTitle => 'Sair';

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
  String settingsSignOutFailedSnack(Object error) {
    return 'Falha ao sair: $error';
  }

  @override
  String get settingsRowPlansTitle => 'Planos / Atualizar';

  @override
  String get settingsRowPlansSub =>
      'Grátis / Médio / Completo — 1 mês de teste grátis';

  @override
  String get settingsSectionData => 'DADOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorias';

  @override
  String get settingsRowCategoriesSub =>
      'Categorias de acompanhamento ativas e arquivadas';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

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
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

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
      'O PDF é gerado em inglês para facilitar o compartilhamento com profissionais. Nada sai do seu dispositivo a menos que você compartilhe.';

  @override
  String get doctorReportGenerate => 'Gerar e compartilhar';

  @override
  String doctorReportFailed(Object error) {
    return 'Não foi possível gerar o relatório: $error';
  }

  @override
  String get settingsRowBackupTitle => 'Backup';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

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
      'Logs de saúde do app, relatórios de falhas';

  @override
  String get settingsRowHealthLogsTitle => 'Logs de saúde';

  @override
  String get settingsRowHealthLogsSub => 'Diário detalhado de saúde do app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidade';

  @override
  String get settingsRowPrivacySub => 'LGPD e exclusão do Sentry';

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
      'Todos os seus dados são excluídos. Não pode ser desfeito.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Sistema operacional de vida pessoal offline-first.';

  @override
  String get settingsDeleteDialogTitle => 'Excluir conta';

  @override
  String get settingsDeleteConfirmWord => 'EXCLUIR';

  @override
  String get settingsDeleteDialogIntro =>
      'Se você excluir sua conta, isto acontece:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Todos os seus dados (hábitos, metas, logs) são excluídos.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Se você tiver uma assinatura ativa, deve cancelá-la separadamente na App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta ação não pode ser desfeita.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, digite \"EXCLUIR\" abaixo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Excluir minha conta';

  @override
  String get settingsAccountDeletedSnack => 'Sua conta foi excluída. Saindo...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Não foi possível excluir a conta: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'Criar casa';

  @override
  String get settingsHouseholdCreateDialogHint => 'Casa';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Entrar com código';

  @override
  String get settingsHouseholdJoinedSnack => 'Você entrou na casa.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'Para compartilhar uma casa, primeiro crie uma conta — Configurações → Conta.';

  @override
  String get settingsDialogDismissButton => 'Descartar';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsHouseholdEmptyHero => 'Casa.';

  @override
  String get settingsHouseholdEmptyLabel => 'AINDA SEM CASA';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Crie uma casa — seu parceiro, filho ou convidado pode compartilhar com você as áreas que você escolher.\"';

  @override
  String get settingsHouseholdCreateButton => 'Criar casa';

  @override
  String get settingsHouseholdJoinButton => 'Entrar com código';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Casa: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count MEMBROS · 5 COMPARTILHAMENTOS';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      'O compartilhamento é em tempo real; um registro feito por um membro aparece instantaneamente para todos. O proprietário sempre pode acessar todos os dados.';

  @override
  String get settingsHouseholdSelf => 'Você';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"proprietário\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'membro\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => 'proprietário';

  @override
  String get settingsHouseholdRolePartner => 'parceiro';

  @override
  String get settingsHouseholdRoleGuest => 'convidado';

  @override
  String get settingsHouseholdShareLevelFull => 'acesso total';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'somente leitura';

  @override
  String get settingsHouseholdShareNotShared => 'não compartilhado';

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
  String get settingsHouseholdGenerateInviteLoading =>
      'Gerando código de convite…';

  @override
  String get settingsHouseholdGenerateInvite => 'Gerar código de convite';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"O código é válido por 72 horas. Um novo membro só vê as permissões que você concede.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Compartilhe este código — válido até que uma pessoa entre.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'Válido por 72 horas';

  @override
  String get settingsHouseholdCopyButton => 'Copiar';

  @override
  String get settingsHouseholdShareButton => 'Compartilhar';

  @override
  String get settingsMemoryHero => 'O que a IA lembra.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count FATOS SALVOS';
  }

  @override
  String get settingsMemoryComposerHint => 'Adicione um novo fato...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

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
      'A IA lê estes fatos antes de cada resposta e a personaliza para você.';

  @override
  String get settingsMentorSaveButton => 'Salvar';

  @override
  String get settingsMentorSectionLabel => 'PERSONA DO MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      '\"Escolha um tom. A IA dará todas as respostas com esta voz.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Treinador tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Treinador rígido';

  @override
  String get settingsMentorPersonaStoicName => 'Sábio estoico';

  @override
  String get settingsMentorFooter =>
      'A persona molda as frases diárias da IA, as perguntas de reflexão e os resumos do relatório Z. Você pode alterá-la a qualquer momento durante uma conversa.';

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
  String get settingsProfileFieldGender => 'Sexo';

  @override
  String get settingsProfileFieldHeight => 'Altura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'Tipo sanguíneo';

  @override
  String get settingsProfileFieldChronicDiseases => 'Doenças crônicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separe com vírgulas';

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
  String get settingsProfileGoalMonthlySavings => 'Poupança mensal';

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
  String get todayJournalHint => 'O que está na sua mente hoje?';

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
  String get todayTabAreas => 'Áreas';

  @override
  String get todayTabInsights => 'Insights';

  @override
  String get todayTabMe => 'Eu';

  @override
  String get todayHowComputedHeader => 'COMO É CALCULADO';

  @override
  String get todaySleepTitle => 'Sono';

  @override
  String get todaySleepManualEntryHeader => 'REGISTRO MANUAL DE SONO';

  @override
  String get todaySleepBedtime => 'Hora de dormir';

  @override
  String get todaySleepWaketime => 'Hora de acordar';

  @override
  String get todaySleepSol => 'Latência do sono (SOL)';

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
  String get todayStressManualInputsHeader => 'ENTRADAS MANUAIS (OPCIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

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
    return '$kcal kcal restantes';
  }

  @override
  String get todayDietCustomFoodHeader => 'ADICIONAR ALIMENTO PERSONALIZADO';

  @override
  String get todayDietFoodNameHint => 'Nome do alimento';

  @override
  String get todayAddButton => 'Adicionar';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'Hidratação';

  @override
  String get todaySectionQuickAddShort => 'ADIÇÃO RÁPIDA';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizado';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTRO DE HOJE';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count registros';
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
    return 'PERDIDOS HOJE ($count)';
  }

  @override
  String get todayMedsTaken => 'Tomado';

  @override
  String get todayMedsTapToTake => 'Toque para tomar';

  @override
  String get todayMoodTitle => 'Acompanhamento do humor';

  @override
  String get todayMoodEnergyLevel => 'Nível de energia';

  @override
  String get todayMoodAnxietyLevel => 'Nível de ansiedade';

  @override
  String get todayMoodEmotionsHeader => 'EMOÇÕES';

  @override
  String get todayMoodStressTriggersHeader => 'FONTES DE ESTRESSE';

  @override
  String get todayMoodGratitudeHeader => 'PELO QUE VOCÊ É GRATO HOJE?';

  @override
  String get todayMoodGratitudeHint => 'Sua nota de gratidão...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DO DIÁRIO';

  @override
  String get todayMoodJournalNoteHint => 'Como foi o seu dia...';

  @override
  String get todayMoodSelectorHeader => 'COMO VOCÊ ESTÁ SE SENTINDO HOJE?';

  @override
  String get todayMoodLabelVeryBad => 'Muito ruim';

  @override
  String get todayMoodLabelBad => 'Ruim';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bom';

  @override
  String get todayMoodLabelVeryGood => 'Muito bom';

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
  String get todayLifestyleAlcoholSub => 'unidades hoje';

  @override
  String get todayLifestyleScreenTime => 'Tempo de tela';

  @override
  String get todayLifestyleOutdoorTime => 'Tempo ao ar livre';

  @override
  String get todayLifestyleSocial => 'Interação social';

  @override
  String get todayLifestyleSocialSub => 'contatos significativos';

  @override
  String get todayLifestyleStressLevel => 'Nível de estresse';

  @override
  String get todayLifestyleStressCalm => 'Calmo';

  @override
  String get todayLifestyleStressMax => 'Máx';

  @override
  String get todayLifestyleNotes => 'Notas';

  @override
  String get todayLifestyleNotesHint => 'Algo notável hoje...';

  @override
  String get todayLifestyleSave => 'Salvar diário';

  @override
  String get todayLifestyleSavedSnack => 'Diário de estilo de vida salvo';

  @override
  String authResetLinkSent(Object email) {
    return 'Link de redefinição enviado para $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'Não foi possível enviar a redefinição: $error';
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
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount metas ativas · sequência de $streak dias';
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
    return '$cycle/$total ciclos · batimento 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"No seu ritmo atual — ou seja, DCA trimestral, 38% de poupança — você fica livre aos $age.\"';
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
    return '\"Você escreveu em dezembro de 2025 e leu 3 vezes nos últimos 4 meses. $count parágrafos continuam sem mudança.\"';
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
  String onboardingSetupFailedRetry(Object error) {
    return 'Falha na configuração: $error. Tente novamente.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'Falha na configuração: $error';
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
    return 'Sua jornada \"$programName\" terminou. Você marcou $completed/$total dias ($consistency% de consistência)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · você pulou $missedDays dias';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'A semana $week terminou e você marcou quase todos os dias ($days/7). Você está entrando no ritmo de \"$program\" — não esqueça o quão difícil parecia aquilo que você pulou esta semana. Na semana passada talvez parecesse distante; agora está virando hábito. Esse ritmo é maravilhoso.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Você deu o passo em $days/7 dias na semana $week. Corpo e mente estão se adaptando — você passou da metade e esse é um ritmo sustentável. O que os dias em que você não falhou tinham em comum? Tente preservar esse ambiente na próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 para a semana $week. Não é pouco — é melhor que zero. Não se culpe pelos dias perdidos; o motivo não é preguiça, é um gatilho ausente ou dificuldade demais. Encolha um passo: por exemplo, tente 3 minutos em vez de 10. Comece na próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'A semana $week foi encerrada. Ainda não pegou, e tudo bem. A maioria das pessoas cai, levanta e tenta de novo no início. O programa não está esperando por você — você pode começar do dia 1 quando quiser. O que faltou esta semana? Resolva isso e volte ao programa.';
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
    return '✓ $count rotinas concluídas a partir de dados de saúde.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" concluída para hoje';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total rotinas salvas';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · a partir de um modelo ou do zero';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown exibidas';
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
    return 'Fim: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Meta: $target · o que você fez hoje?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count designs de especialistas · escolha → personalize → use';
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
      '\"Verifique seu e-mail — confirme sua conta.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"O e-mail ou a senha não conferem. Quer tentar de novo?\"';

  @override
  String get authForgotPasswordTitle => 'Redefinir senha';

  @override
  String get authForgotPasswordBody =>
      'Um link de redefinição será enviado para o seu e-mail.';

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
  String get authLegalAnd => ' e ';

  @override
  String get authPrivacyPolicy => 'Política de Privacidade';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Entrar';

  @override
  String get authSignUpTab => 'Cadastrar-se';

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
  String get routineReminderBodyCalm =>
      'Um lembrete gentil: sua rotina está esperando — quando você estiver pronto.';

  @override
  String get routineReminderBodyTough =>
      'Sem desculpas. Conclua a rotina de hoje — agora.';

  @override
  String get routineReminderBodyStoic =>
      'O que está sob seu controle: esta rotina. Cuide dela.';

  @override
  String get routineReminderActionDone => 'Concluído';

  @override
  String get logEditTopBarLabel => 'Registro · Editar';

  @override
  String get logEditTitle => 'Check-in diário';

  @override
  String get logEditSearchHint => 'Buscar categoria';

  @override
  String get logEditNoValueYet => 'Ainda sem valor';

  @override
  String get logEditNoRecordsYet => 'Ainda sem registros';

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
      'ÚLTIMA MEDIÇÃO · HOJE DE MANHÃ 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ÚLTIMA ATUALIZAÇÃO · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valor';

  @override
  String get healthBloodworkSaveButton => 'Salvar';

  @override
  String get financeBudgetMonthHeader => 'ESTE MÊS · ABRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANÇAS';

  @override
  String get financeSubsSectionActive => 'ATIVAS · 5';

  @override
  String get financeSubsSectionUnused => 'NÃO USADAS · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configuração de vida';

  @override
  String get onboardingFlowSkip => 'Pular';

  @override
  String get onboardingFlowNext => 'Próximo';

  @override
  String get onboardingFlowBuilding => 'Criando...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Quem você quer ser?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Descreva a pessoa que você busca se tornar.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'ex.: Um criador disciplinado e financeiramente independente que vive conforme suas próprias regras.';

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
      'Adicione metas em diferentes horizontes de tempo.';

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
      'ex.: 100 mil de patrimônio líquido';

  @override
  String get onboardingFlowCancel => 'Cancelar';

  @override
  String get onboardingFlowAdd => 'Adicionar';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Direção estratégica';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'O que está guiando suas decisões este ano?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'FOCO PRINCIPAL ESTE ANO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'ex.: Construir independência financeira com minha startup';

  @override
  String get onboardingFlowLifeChangeLabel => 'O QUE DEVE MUDAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'ex.: Parar de adiar as sessões de trabalho focado';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regra de alinhamento';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Quando um dia deve contar como alinhado com suas metas?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Concluir pelo menos 1 tarefa crítica';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3+ horas produtivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir minha rotina diária';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regra personalizada';

  @override
  String get onboardingFlowLifeFinishButton => 'Concluir configuração de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuração educacional';

  @override
  String get onboardingFlowEducationFocusTitle => 'Foco atual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Qual é o seu principal objetivo educacional ou de carreira agora?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSIDADE';

  @override
  String get onboardingFlowEducationFocusExam => 'EXAME';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'MUDANÇA DE CARREIRA';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'DESENVOLVIMENTO DE HABILIDADES';

  @override
  String get onboardingFlowEducationInterestTagsLabel =>
      'Etiquetas de interesse';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Meta semanal';

  @override
  String get onboardingFlowEducationItemsTitle => 'Tópicos de estudo';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Adicione os cursos, livros ou projetos em que você está trabalhando.';

  @override
  String get onboardingFlowEducationAddItem => 'Adicionar tópico';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'ex.: Cálculo 101, Bootcamp de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidade semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Em quais dias você está disponível para estudar?';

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
  String get onboardingFlowEducationScheduleTitle => 'Criador de cronograma';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Distribuímos seus minutos semanais de forma uniforme. Ajuste se necessário.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Nenhum cronograma criado ainda.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar e criar';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Seu ambiente de aprendizado está pronto.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Foco';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Tópicos ativos';

  @override
  String get onboardingFlowEducationFinishButton => 'Concluir configuração';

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
      'Não sabe por onde começar? Deixe-me sugerir um ponto de partida baseado na ciência.';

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
  String templatesSaveFailed(Object error) {
    return 'Não foi possível salvar a rotina: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" adicionado à sua lista de rotinas';
  }

  @override
  String get templatesPlayerTitle => 'Passo a passo';

  @override
  String get templatesNoSteps => 'Este modelo não tem etapas';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ETAPA $number';
  }

  @override
  String get templatesBack => 'Voltar';

  @override
  String get templatesFinishAddRoutine => 'Concluir e adicionar à rotina';

  @override
  String get templatesNextStep => 'Próxima etapa';

  @override
  String templatesAddFailed(Object error) {
    return 'Não foi possível adicionar: $error';
  }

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
  String get categoriesInactive => 'Inativa';

  @override
  String get categoriesBuiltIn => 'Integrada';

  @override
  String get categoriesUnarchived => 'Categoria desarquivada';

  @override
  String get categoriesArchived => 'Categoria arquivada';

  @override
  String get categoriesActionFailed => 'A ação falhou';

  @override
  String get categoriesLoadFailedTitle =>
      'Não foi possível carregar as categorias';

  @override
  String get categoriesTryAgain => 'Por favor, tente novamente.';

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
  String get categoriesFieldMin => 'Mín';

  @override
  String get categoriesFieldMax => 'Máx';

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
  String get categoriesActive => 'Ativa';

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
    return 'Fonte: $source';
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
  String get categoriesFieldSource => 'Fonte';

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
  String get onboardingInitialize => 'Iniciar o LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'O Ator';

  @override
  String get onboardingStepActorSubtitle =>
      'Seus dados biométricos são a base de cada métrica que o LifeOS calcula.';

  @override
  String get onboardingGenderLabel => 'SEXO';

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
  String get onboardingStepEngineTitle => 'O Motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Condições ativas, medicamentos e suplementos — usados para manter os conselhos da IA seguros e personalizados.';

  @override
  String get onboardingConditionsLabel => 'Condições médicas';

  @override
  String get onboardingConditionsHint => 'ex.: asma, hipertensão';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos em uso';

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
  String get onboardingSupplementDosePlaceholder => 'Dose (ex.: 1000 UI)';

  @override
  String get onboardingSupplementFreqPlaceholder => 'Frequência (ex.: diária)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'ex.: amendoim, penicilina';

  @override
  String get onboardingStepMotionTitle => 'O Movimento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Defina seu nível de atividade e os dias em que treina com regularidade.';

  @override
  String get onboardingActivityLevelLabel => 'NÍVEL DE ATIVIDADE';

  @override
  String get onboardingActivitySedentary => 'Sedentário';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabalho de escritório, principalmente sentado.';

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
  String get onboardingActivityVeryDesc => '6+ sessões intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Super ativo';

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
  String get onboardingStepRechargeTitle => 'A Recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Um sono de qualidade é a base de todas as outras métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duração de sono desejada';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORÁRIO';

  @override
  String get onboardingBedtimeLabel => 'Hora de dormir';

  @override
  String get onboardingWakeUpLabel => 'Despertar';

  @override
  String get onboardingStepNorthStarTitle => 'A Estrela-Guia';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Escolha sua direção. Nós calculamos o resto.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sustentado preservando a massa magra.';

  @override
  String get onboardingGoalMaintain => 'Manter';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estável, foco em desempenho e recuperação.';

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
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTEÍNA';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Definir nova senha';

  @override
  String get resetPasswordBody => 'Digite uma nova senha para sua conta.';

  @override
  String get resetPasswordSubmit => 'Atualizar senha';

  @override
  String get resetPasswordSuccess => 'Sua senha foi atualizada.';

  @override
  String get resetPasswordFailed =>
      'Não foi possível atualizar a senha. Tente novamente.';

  @override
  String get onb2HeroTitle => 'Uma IA que vê toda a sua vida.';

  @override
  String get onb2HeroQuote =>
      'Nada sai do seu dispositivo, a menos que você ative a sincronização.';

  @override
  String get onb2Proof1T => 'Criptografado';

  @override
  String get onb2Proof1D =>
      'Protegido no dispositivo com SQLCipher. Nuvem opcional.';

  @override
  String get onb2Proof2T => 'Sem conta';

  @override
  String get onb2Proof2D =>
      'Sem e-mail. Uso completo desde o primeiro segundo.';

  @override
  String get onb2Proof3T => 'IA no dispositivo';

  @override
  String get onb2Proof3D => 'Gemma roda no seu telefone — sem servidor.';

  @override
  String get onb2Disclaimer =>
      'O LifeOS não é um app médico; não diagnostica nem trata. Os padrões mostrados são correlações, não causalidade.';

  @override
  String get onb2DisclaimerAck => 'Entendi';

  @override
  String get onb2Start => 'Começar';

  @override
  String get onboardingPhoneEnough =>
      'A smartwatch isn\'t required — LifeOS works fully with your phone\'s data and what you log by hand.';

  @override
  String get onboardingAhaExampleTag => 'EXAMPLE INSIGHT';

  @override
  String get onboardingAhaExampleInsight =>
      'In weeks your sleep drops below 6 hours, your spending rises by 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'After 2 weeks of data, LifeOS calculates this from YOUR own data — it doesn\'t make it up, it shows you the evidence.';

  @override
  String get onb2IntentTitle => 'O que você mais quer melhorar agora?';

  @override
  String get onb2IntentSub =>
      'Escolha um — seu twin começa aqui. Você pode mudar depois.';

  @override
  String get onb2IntentSleep => 'Dormir melhor';

  @override
  String get onb2IntentSleepD => 'Ritmo + descanso';

  @override
  String get onb2IntentEnergy => 'Mais energia';

  @override
  String get onb2IntentEnergyD => 'Movimento + nutrição';

  @override
  String get onb2IntentMoney => 'Controle do dinheiro';

  @override
  String get onb2IntentMoneyD => 'Orçamento + poupança';

  @override
  String get onb2IntentFocus => 'Foco e aprendizado';

  @override
  String get onb2IntentFocusD => 'Trabalho profundo';

  @override
  String get onb2IntentHabit => 'Constância de hábitos';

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
      'O mais pesado (remédios, biometria) vem depois — no primeiro uso da função.';

  @override
  String get onb2BedtimeQ => 'A que horas você costuma dormir?';

  @override
  String get onb2BedBefore22 => 'Antes das 22:00';

  @override
  String get onb2BedAfter01 => 'Depois da 01:00';

  @override
  String get onb2WakeQ => 'Meta para acordar?';

  @override
  String get onb2WakeVariable => 'variável';

  @override
  String get onb2SleepTargetLabel => 'Sono alvo';

  @override
  String get onb2SkipStep => 'Pular';

  @override
  String get onb2TwinForming => 'Seu twin está se formando.';

  @override
  String get onb2TwinFormingSub =>
      'Tecendo um começo real a partir das suas escolhas.';

  @override
  String get onb2SeedRoutineSub => '3 passos · diário';

  @override
  String get onb2SeedTrackingT => 'Acompanhamento pronto';

  @override
  String get onb2SeedTrackingD => 'Adição rápida + manual ou HealthKit';

  @override
  String get onb2SeedInsightT => 'Primeira meta de insight';

  @override
  String get onb2SeedInsightD => 'Seu primeiro padrão com 5 dias de dados';

  @override
  String get onb2Ready => 'Pronto';

  @override
  String get onb2RoutineSleep => 'Rotina noturna de desaceleração';

  @override
  String get onb2RoutineEnergy => 'Rotina de energia matinal';

  @override
  String get onb2RoutineMoney => 'Registro noturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloco de foco profundo';

  @override
  String get onb2RoutineHabit => 'Rotina âncora diária';

  @override
  String get onb2RoutineBalance => 'Rotina de equilíbrio noturna';

  @override
  String get onb2FirstTouchTitle => 'Um toque por hoje.';

  @override
  String get onb2FirstTouchSub =>
      'Registre sua água — é aqui que seu twin começa a aprender.';

  @override
  String get onb2WaterCup => 'Um copo de água';

  @override
  String get onb2WaterHint => 'Preencha ao beber · meta 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Seu primeiro registro chegou. Seu twin começou a aprender — mostrará seu primeiro padrão com 5 dias de dados.';

  @override
  String get onb2DoLater => 'Faço depois';

  @override
  String get onb2NotifTitle => 'Quer um lembrete da rotina noturna?';

  @override
  String get onb2NotifSub =>
      'Na voz do seu mentor, no máximo 1 por dia. Desligue quando quiser.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifPreviewBody =>
      '\"A rotina noturna está chegando. Pronto para fechar o dia?\"';

  @override
  String get onb2NotifFootnote =>
      'Sem spam. Um toque gentil, só na hora da sua rotina.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'Agora não';

  @override
  String get onb2NotifAccept => 'Lembrar-me';

  @override
  String get onb2PaywallTitle => 'Quer que seu twin vá mais fundo?';

  @override
  String get onb2PaywallSub =>
      'Comece sem limites com o Free. O Pro libera análises mais profundas.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · adição rápida · resumo semanal · 5 rotinas ativas';

  @override
  String get onb2ProFeatures =>
      'Rotinas ilimitadas · IA no dispositivo · correlações entre áreas · HealthKit · resumo mensal · sync criptografado';

  @override
  String get onb2ContinueFree => 'Continuar com o Free';

  @override
  String get onb2TryPro => 'Experimentar o Pro';

  @override
  String get todayNowKickerRoutine => 'AGORA · ROTINA';

  @override
  String get todayNowKickerBreak => 'AGORA · UMA PAUSA';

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
  String get todayNowSnooze => 'Mais tarde';

  @override
  String get todayNowAllDone => 'Tudo feito por hoje — só observe o pulso.';

  @override
  String get todayNowTodayTag => 'hoje';

  @override
  String get todaySectionPulse => 'Pulso das áreas';

  @override
  String get todayArchiveRow => 'Arquivo — dias passados';

  @override
  String get pw2Hero => 'Deixe seu twin ir mais fundo.';

  @override
  String get pw2HeroSub =>
      'Comece sem limites com o Free. O Pro libera correlações entre áreas e análise diária no dispositivo.';

  @override
  String get pw2TableTitle => 'Comparação honesta';

  @override
  String get pw2RowDomains => 'Acompanhamento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Adição rápida';

  @override
  String get pw2RowWeekly => 'Resumo semanal';

  @override
  String get pw2RowRoutines => 'Rotinas ativas';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'Análise de diário com IA no dispositivo';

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
  String get pw2RowSync => 'Sincronização de acompanhamento entre dispositivos';

  @override
  String get pw2RowExport => 'Exportação de dados';

  @override
  String get pw2TrialTitle => 'Teste de 14 dias · o que acontece quando';

  @override
  String get pw2TrialNoSurprise => 'Sem surpresas. Datas claras.';

  @override
  String get pw2TrialN1T => 'Hoje · acesso total';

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
  String get pw2TrialN3T => 'Dia 14 · cobrança começa';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · a loja cobra salvo cancelamento';
  }

  @override
  String get pw2TrialCta => 'Teste 14 dias grátis';

  @override
  String get pw2GoPro => 'Mudar para Pro';

  @override
  String get pw2GoPlus => 'Mudar para Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mês · renova automaticamente · cancele quando quiser';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/ano · renova automaticamente · cancele quando quiser';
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
      'O teste grátis vale para os planos mensais — o plano anual começa imediatamente.';

  @override
  String get pw2NoTrialNote =>
      'Este produto não tem teste — mas o Free é sempre completo e ilimitado. Experimente primeiro.';

  @override
  String get pw2StoreFailMsg =>
      'Não foi possível acessar a loja. Os preços não carregaram — verifique a conexão.';

  @override
  String get pw2CtaWaitsPrice => 'ativa quando o preço carregar';

  @override
  String get pw2FreeWorks =>
      'O Free sempre funciona por completo — mesmo se os preços falharem.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'The one thing that doesn\'t change when you upgrade: your data still stays on your phone — nothing leaves unless you turn on sync.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

  @override
  String get twinStateEmpty =>
      'Estamos nos conhecendo. Vou ficar mais nítido conforme você me alimenta.';

  @override
  String get twinStateSparse => 'Estou tomando forma — mais alguns dias.';

  @override
  String get twinStateRich => 'Já te conheço bem. Quer perguntar algo?';

  @override
  String get twinStateDormant =>
      'Estou aqui, vou esperar. Volte quando estiver pronto.';

  @override
  String get twinLabel => 'SEU TWIN';

  @override
  String get healthConnectTitle => 'Conecte seus dados de saúde';

  @override
  String healthConnectBody(String source) {
    return 'Importe passos, sono, frequência cardíaca e treinos do $source automaticamente. Seus dados ficam criptografados no dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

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
      'No wearable? LifeOS works fully with just your phone.';

  @override
  String get privacyHook2 =>
      'LifeOS isn\'t a cloud service — it\'s a private mind in your pocket. Your health, habits, and routines live encrypted, only on your device.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Concluído automaticamente pelos seus dados de saúde';

  @override
  String get healthCoachEmpty =>
      'Your coach starts speaking here as you log data.';

  @override
  String get healthReadinessEmptyHint =>
      'Connect Apple Health or add a log — your readiness score and metrics build here from your real data.';

  @override
  String get healthEmptyToday =>
      'No entries today. Your day\'s logs will appear here as you add them.';

  @override
  String get healthEmptyWorkout => 'No workouts logged yet.';

  @override
  String get healthEmptyNutrition => 'No meals logged yet.';

  @override
  String get healthEmptySleep => 'No sleep logged yet.';

  @override
  String get healthEmptyMedication =>
      'No medication or supplements logged yet.';

  @override
  String get healthEmptyBloodwork => 'No bloodwork logged yet.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · F $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '${hours}h ${minutes}m sleep';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Log a workout';

  @override
  String get healthHubWorkoutLogSub =>
      'Strength or cardio session with duration and calories';

  @override
  String get healthHubNutritionLogTitle => 'Log a meal';

  @override
  String get healthHubNutritionLogSub =>
      'Meal with calories and macros — nothing is estimated';

  @override
  String get healthEmptyMeasurementHistory => 'No measurements logged yet.';

  @override
  String get healthEmptyLogCta => 'Add log';

  @override
  String get chronicTitle => 'Chronic tracking';

  @override
  String get chronicIntro =>
      'For anyone who tracks medication, measurements or bloodwork regularly — everything in one place.';

  @override
  String chronicMedsCount(String count) {
    return 'Active medications: $count';
  }

  @override
  String get chronicEmptyMeds => 'No active medications yet. Tap to add one.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Last measurement: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'No measurements logged yet. Tap to add one.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count recorded panel(s) · last: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'No bloodwork logged yet. Tap to add your first panel.';

  @override
  String get healthChronicRowTitle => 'Chronic tracking';

  @override
  String get healthChronicRowSub =>
      'Track your medication, measurements and bloodwork in one place';

  @override
  String get educationMentorEmpty =>
      'Your mentor starts speaking here as you log your study.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Your weekly total and daily breakdown build here as you log study time.';

  @override
  String get educationEmptyToday => 'No study logged for today.';

  @override
  String get educationEmptyCourses => 'You haven\'t added any courses yet.';

  @override
  String get educationEmptyBooks => 'You haven\'t added any books yet.';

  @override
  String get educationEmptyPomodoro => 'No pomodoro sessions yet.';

  @override
  String get educationEmptyPlan => 'No weekly plan yet.';

  @override
  String get educationEmptyReview =>
      'A review needs at least a few days of study data.';

  @override
  String get educationEmptyAddCta => 'Add task / template';

  @override
  String get miscVehicleEmpty =>
      'You haven\'t added a vehicle yet. Add one to track fuel, service and costs in one place.';

  @override
  String get miscVehicleEmptyCta => 'Add vehicle';

  @override
  String get healthBloodworkEmpty =>
      'No bloodwork added yet. When you enter panel results, your markers, reference ranges and trends appear here.';

  @override
  String get healthVitalsEmptyMessage =>
      'Your vital signs will appear here once Apple Health or Health Connect is connected, or as you log data.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'No body measurements yet. Once you record your first measurement, your weight, waist, body-fat and muscle trends will appear here.';

  @override
  String get weeklyEssenceEmpty =>
      'Not enough data yet for your weekly summary. As you track mood, focus and habits, this week\'s essence will appear here.';

  @override
  String get weeklyReflectionEmpty =>
      'No reflection yet. Once enough journal entries pile up, a weekly summary appears here.';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get mealPreWorkout => 'Pre-workout';

  @override
  String get mealPostWorkout => 'Post-workout';

  @override
  String get healthLogWorkoutTitle => 'Log workout';

  @override
  String get healthLogCardioTitle => 'Log cardio';

  @override
  String get healthLogMealTitle => 'Log meal';

  @override
  String get healthLogVitalTitle => 'Log measurement';

  @override
  String get healthLogSheetSubtitle =>
      'Only what you enter is saved — nothing is estimated.';

  @override
  String get healthFieldName => 'Name (optional)';

  @override
  String get healthFieldDurationMin => 'Duration (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calories (kcal)';

  @override
  String get healthFieldActivityName => 'Activity';

  @override
  String get healthFieldDistanceKm => 'Distance (km, optional)';

  @override
  String get healthFieldProteinG => 'Protein (g)';

  @override
  String get healthFieldCarbsG => 'Carbs (g)';

  @override
  String get healthFieldFatG => 'Fat (g)';

  @override
  String get healthFieldValue => 'Value';

  @override
  String get healthLogSave => 'Save';

  @override
  String get healthLogPositiveNumber => 'Enter a number greater than 0';

  @override
  String get healthLogSavedSnack => 'Saved';

  @override
  String get healthLogFailedSnack =>
      'Couldn\'t save — nothing was written, try again.';

  @override
  String get commonNotSavedSnack =>
      'Couldn\'t apply — nothing changed. Try again.';

  @override
  String get healthVitalRestingHr => 'Resting heart rate';

  @override
  String get healthVitalSystolic => 'Systolic';

  @override
  String get healthVitalDiastolic => 'Diastolic';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobility';

  @override
  String get healthTrainingTypeOther => 'Other';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sessions · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'All measurements';

  @override
  String healthBodyCompLatest(String date) {
    return 'Latest: $date';
  }

  @override
  String get healthStatWaist => 'Waist';

  @override
  String healthMealsCount(int count) {
    return '$count meals';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Previous week';

  @override
  String get weeklyNextWeek => 'Next week';

  @override
  String get weeklyMetricSleep => 'Avg sleep';

  @override
  String get weeklyMetricWater => 'Water';

  @override
  String get weeklyMetricFocus => 'Focus time';

  @override
  String get monthlySummarySection => 'MONTH SUMMARY';

  @override
  String get weeklyMetricHabits => 'Habits';

  @override
  String weeklyValueCompletions(int count) {
    return '$count completions';
  }

  @override
  String get weeklyMetricRoutines => 'Routine completion';

  @override
  String get weeklyMetricAlignment => 'Alignment';

  @override
  String get weeklyMetricJournal => 'Journal entries';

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
    return 'From notes between $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'The freedom simulator runs on your real net-worth and savings data. Add your assets and monthly savings in Finance, and you\'ll see when you reach financial freedom here.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'No milestones yet. Edit this project to add your goals.';

  @override
  String get lifeProjectResourcesEmpty =>
      'No resources yet. Add resources like budget and time for this project.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Deadline: $date';
  }

  @override
  String get alignSuggestPushTask => 'Push one critical task.';

  @override
  String get alignSuggestFixPhysical => 'Fix your physical routine.';

  @override
  String get alignSuggestControlSpending => 'Control your spending.';

  @override
  String get alignSuggestLogGoals => 'Log something for your long-term goals.';

  @override
  String get alignSuggestImproveSleep => 'Improve your sleep quality.';

  @override
  String get alignSuggestSolidDiscipline => 'Solid discipline today.';

  @override
  String get alignSuggestStartLogging =>
      'Log one thing today — your score starts from what you actually record.';

  @override
  String get alignNoDataYet => 'no data yet';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — off track · 10 — fully aligned · today $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hypertension';

  @override
  String get profileChronicAsthma => 'Asthma';

  @override
  String get profileChronicHeart => 'Heart condition';

  @override
  String get profileChronicThyroid => 'Thyroid';

  @override
  String get profileChronicOther => 'Other';

  @override
  String get profileFieldSelectPlaceholder => 'Select...';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupLoadingTitle => 'Loading';

  @override
  String get backupLoadingMessage => 'Preparing backup tools...';

  @override
  String get backupToolsUnavailable => 'Backup tools unavailable';

  @override
  String get backupSectionBackup => 'Backup';

  @override
  String get backupExportToFile => 'Export backup to file';

  @override
  String backupExportedTo(String path) {
    return 'Exported to $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Last export: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exported at: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restore';

  @override
  String get backupRestoreMode => 'Restore mode';

  @override
  String get backupModeReplace => 'Replace';

  @override
  String get backupModeMerge => 'Merge';

  @override
  String get backupMergeComingSoon => 'Merge is coming soon.';

  @override
  String get backupFilePickerUnsupported => 'File picker not supported yet';

  @override
  String get backupChooseFile => 'Choose backup file';

  @override
  String get backupPasteFilePath => 'Paste file path';

  @override
  String get backupLoadPreview => 'Load preview';

  @override
  String get backupReplaceWarning => 'Replace will overwrite local data.';

  @override
  String get backupRestoreButton => 'Restore backup';

  @override
  String get backupPreviewTitle => 'Preview';

  @override
  String backupPreviewSchema(String version) {
    return 'Schema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exported at: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categories: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entries: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Plans: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Journal entries: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Skipped invalid: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Restore backup?';

  @override
  String get backupRestoreDialogBody =>
      'This will replace local data. Make sure you have a safe backup.';

  @override
  String get backupCancel => 'Cancel';

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupRestoreCompleted => 'Restore completed';

  @override
  String get privacyTitle => 'Privacy & Data';

  @override
  String get privacyYourDataTitle => 'Your Data';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS stores your data primarily on your device.';

  @override
  String get privacyYourDataBody2 =>
      'Entries, categories, plans, and notes are saved locally using app storage.';

  @override
  String get privacyYourDataBody3 =>
      'No data is sold or shared with third parties.';

  @override
  String get privacySyncTitle => 'Sync (Optional)';

  @override
  String get privacySyncBody1 =>
      'If you enable sync, your data is copied to your cloud account to keep devices in sync.';

  @override
  String get privacySyncBody2 =>
      'Sync conflicts are resolved safely to avoid data loss.';

  @override
  String get privacySyncBody3 => 'You can use LifeOS without enabling sync.';

  @override
  String get privacyBackupTitle => 'Backup & Export';

  @override
  String get privacyBackupBody1 => 'You can export your data at any time.';

  @override
  String get privacyBackupBody2 =>
      'Backup files are saved locally and fully controlled by you.';

  @override
  String get privacyBackupBody3 =>
      'Exported files may contain sensitive information.';

  @override
  String get privacyLogsTitle => 'Logs & Diagnostics';

  @override
  String get privacyLogsBody1 =>
      'LifeOS keeps technical logs on your device to help diagnose issues.';

  @override
  String get privacyLogsBody2 =>
      'Logs do not include personal content unless required for debugging.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Diagnostics logs';

  @override
  String get privacyVerbosityQuiet => 'Quiet';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Verbose';

  @override
  String get privacyVerbosityHelp =>
      'Quiet logs only warnings and errors. Verbose adds more detail for support.';

  @override
  String get privacyCrashReportsTitle => 'Crash reports';

  @override
  String get privacyCrashReportsBody =>
      'Anonymous crash reports help us fix bugs. They never include your personal data. Turn this off to opt out.';

  @override
  String get privacyCrashReportsToggle => 'Send anonymous crash reports';

  @override
  String get privacyControlTitle => 'Your Control';

  @override
  String get privacyControlBody1 => 'Delete or archive data anytime';

  @override
  String get privacyControlBody2 => 'Export or restore your data';

  @override
  String get privacyControlBody3 => 'Disable sync';

  @override
  String get privacyControlBody4 => 'Clear logs';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicyButton => 'View Privacy Policy';

  @override
  String get healthConnectAppleHealthDescription =>
      'Connect to Apple Health for automatic data syncing';

  @override
  String get healthConnectHealthConnectDescription =>
      'Connect to Google Health Connect for automatic data syncing';

  @override
  String healthConnectLastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Data Permissions';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permission denied for $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'Data Conflict Resolution';

  @override
  String get healthConnectConflictResolutionDescription =>
      'When both manual and automatic data exist for the same metric:';

  @override
  String get healthConnectPreferAutomaticLabel => 'Prefer automatic (default)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Uses wearable/API data. Manual entries kept as reference.';

  @override
  String get healthConnectPreferManualLabel => 'Prefer manual';

  @override
  String get healthConnectPreferManualDescription =>
      'Manual entries override automatic data when both exist.';

  @override
  String get healthConnectPrivacyNote =>
      'Your health data is stored locally on your device and encrypted before any cloud sync. We never share your health data with third parties.';

  @override
  String get healthConnectMetricSteps => 'Steps';

  @override
  String get healthConnectMetricWorkouts => 'Workouts';

  @override
  String get healthConnectMetricActiveMinutes => 'Active Minutes';

  @override
  String get healthConnectMetricSleepDuration => 'Sleep Duration';

  @override
  String get healthConnectMetricSleepStages => 'Sleep Stages';

  @override
  String get healthConnectMetricRestingHeartRate => 'Resting Heart Rate';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Blood Pressure';

  @override
  String get quickAddTitle => 'Quick Add';

  @override
  String quickAddDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get quickAddEmptyTitle => 'No pinned categories';

  @override
  String get quickAddEmptyMessage => 'Pin categories to use Quick Add.';

  @override
  String get quickAddAddAllFilled => 'Add All Filled';

  @override
  String get quickAddNothingToAdd => 'Nothing to add';

  @override
  String quickAddAddedEntries(int count) {
    return 'Added $count entries';
  }

  @override
  String get quickAddInvalidNumber => 'Invalid number';

  @override
  String get quickAddNoteTooltip => 'Note';

  @override
  String get quickAddDone => 'Done';

  @override
  String get quickAddTextLabel => 'Text';

  @override
  String get quickAddValueLabel => 'Value';

  @override
  String get quickAddNoteLabel => 'Note';

  @override
  String quickAddAddedSingle(String title) {
    return 'Added: $title';
  }

  @override
  String get quickAddAddButton => 'Add';

  @override
  String get quickAddUndo => 'UNDO';

  @override
  String get quickAddUndone => 'Undone';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'As you log more study, your mentor will start offering personal suggestions based on this data.';

  @override
  String get healthScoreEmptyMessage =>
      'Your readiness score is computed from your real health data. Connect Apple Health or log sleep/activity/HRV — your score will appear here.';

  @override
  String get healthScoreEmptyCta => 'Connect health data';

  @override
  String get financeDeleteConfirmTitle => 'Delete?';

  @override
  String get financeDeleteConfirmBody =>
      'Are you sure you want to delete this item? This cannot be undone.';

  @override
  String get financeDeleteCancel => 'Cancel';

  @override
  String get financeDeleteConfirm => 'Delete';

  @override
  String get healthStressHistoryEmpty => 'No stress entries yet';

  @override
  String get healthTrainingEmpty =>
      'No training programs yet. Add your first to get started.';

  @override
  String get healthTrainingNewProgram => 'New program';

  @override
  String get healthTrainingEditProgram => 'Edit program';

  @override
  String get healthTrainingProgramName => 'Program name';

  @override
  String get healthTrainingTypeStrength => 'Strength';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Stretch';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Weekly frequency';

  @override
  String get healthTrainingDurationMin => 'Duration (min)';

  @override
  String get healthTrainingIntensityLow => 'Low';

  @override
  String get healthTrainingIntensityModerate => 'Moderate';

  @override
  String get healthTrainingIntensityHigh => 'High';

  @override
  String get healthTrainingNotes => 'Notes';

  @override
  String get healthTrainingActive => 'Active';

  @override
  String get healthTrainingCancel => 'Cancel';

  @override
  String get healthTrainingSave => 'Save';

  @override
  String get healthTrainingUnnamed => 'Unnamed';

  @override
  String get healthTrainingPerWeekShort => 'x/week';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'No nutrition plans yet. Add your first to get started.';

  @override
  String get healthNutritionAddPlan => 'Add plan';

  @override
  String get healthNutritionNewPlan => 'New plan';

  @override
  String get healthNutritionEditPlan => 'Edit plan';

  @override
  String get healthNutritionPlanName => 'Plan name';

  @override
  String get healthNutritionTypeDaily => 'Daily';

  @override
  String get healthNutritionTypeWeekly => 'Weekly';

  @override
  String get healthNutritionTargetCalories => 'Target calories';

  @override
  String get healthNutritionProteinG => 'Protein (g)';

  @override
  String get healthNutritionCarbsG => 'Carbs (g)';

  @override
  String get healthNutritionFatsG => 'Fats (g)';

  @override
  String get healthNutritionMealsPerDay => 'Meals per day';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count meals';
  }

  @override
  String get healthNutritionNotes => 'Notes';

  @override
  String get healthNutritionActive => 'Active';

  @override
  String get healthNutritionCancel => 'Cancel';

  @override
  String get healthNutritionSave => 'Save';

  @override
  String get healthNutritionUnnamed => 'Unnamed';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'No medications or supplements yet. Add your first to get started.';

  @override
  String get healthMedsAddItem => 'Add medication / supplement';

  @override
  String get healthMedsNewItem => 'New item';

  @override
  String get healthMedsEditItem => 'Edit item';

  @override
  String get healthMedsName => 'Name';

  @override
  String get healthMedsTypeMedication => 'Medication';

  @override
  String get healthMedsTypeSupplement => 'Supplement';

  @override
  String get healthMedsDose => 'Dose';

  @override
  String get healthMedsFrequencyDaily => 'Daily';

  @override
  String get healthMedsFrequencyWeekly => 'Weekly';

  @override
  String get healthMedsNotes => 'Notes';

  @override
  String get healthMedsActive => 'Active';

  @override
  String get healthMedsCancel => 'Cancel';

  @override
  String get healthMedsSave => 'Save';

  @override
  String get healthMedsUnnamed => 'Unnamed';

  @override
  String get healthRoutineEmpty =>
      'No routines yet. Add your first to get started.';

  @override
  String get healthRoutineAddRoutine => 'Add routine';

  @override
  String get healthRoutineNewRoutine => 'New routine';

  @override
  String get healthRoutineEditRoutine => 'Edit routine';

  @override
  String get healthRoutineName => 'Routine name';

  @override
  String get healthRoutineTypeDaily => 'Daily';

  @override
  String get healthRoutineTypeWeekly => 'Weekly';

  @override
  String get healthRoutineCategoryHealth => 'Health';

  @override
  String get healthRoutineCategoryMindset => 'Mindset';

  @override
  String get healthRoutineCategoryMobility => 'Mobility';

  @override
  String get healthRoutineCategoryRecovery => 'Recovery';

  @override
  String get healthRoutineNotes => 'Notes';

  @override
  String get healthRoutineReminder => 'Reminder';

  @override
  String get healthRoutineActive => 'Active';

  @override
  String get healthRoutineCancel => 'Cancel';

  @override
  String get healthRoutineSave => 'Save';

  @override
  String get healthRoutineUnnamed => 'Unnamed';

  @override
  String get healthRecoveryScreenTitle => 'Recovery Center';

  @override
  String get healthRecoveryLogTooltip => 'Log sleep data';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Sleep scoring based on AASM recommendations. HRV and Resting HR use personal baseline trends, not universal thresholds.';

  @override
  String get healthRecoveryEmpty =>
      'No recovery data yet. Log sleep, HRV, or heart-rate data to see your recovery insights.';

  @override
  String get healthRecoveryEmptyCta => 'Log sleep data';

  @override
  String get healthRecoverySleepError => 'Error loading sleep data';

  @override
  String get healthRecoverySleepDurationTitle => 'Sleep Duration';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7-day avg: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Meets AASM';

  @override
  String get healthRecoveryBelowAasm => 'Below AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Sleep Debt (7-day)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours hours below AASM target';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) Baseline';

  @override
  String get healthRecoveryHrvNote =>
      'Personal 21-day baseline. No universal thresholds applied.';

  @override
  String get healthRecoveryRhrTitle => 'Resting Heart Rate Baseline';

  @override
  String get healthRecoveryRhrNote =>
      'Elevated RHR above personal baseline may indicate incomplete recovery.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Current: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Baseline: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Readiness Score';

  @override
  String get healthStressScreenTitle => 'Stress & Mind';

  @override
  String get healthStressLogTooltip => 'Log stress data';

  @override
  String get healthStressPss10Title => 'PSS-10 Stress Assessment';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Latest Score: $score/40';
  }

  @override
  String get healthStressPss10InterpretLow => 'Low perceived stress';

  @override
  String get healthStressPss10InterpretModerate => 'Moderate perceived stress';

  @override
  String get healthStressPss10InterpretHigh => 'High perceived stress';

  @override
  String healthStressPss10Completed(String date) {
    return 'Completed: $date';
  }

  @override
  String get healthStressPss10NotTaken =>
      'No PSS-10 assessment completed yet. Complete it for accurate stress scoring.';

  @override
  String get healthStressPss10Retake => 'Retake PSS-10';

  @override
  String get healthStressPss10Take => 'Take PSS-10';

  @override
  String get healthStressPss10Citation =>
      'PSS-10: Validated 10-item perceived stress scale (Cohen et al., 1983)';

  @override
  String get healthStressDailyLogTitle => 'Daily Stress Log';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'This week: $count entries, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Quick daily input (0-10). Used when PSS-10 is unavailable.';

  @override
  String get healthStressLogToday => 'Log Today\'s Stress';

  @override
  String get healthStressBreathworkTitle => 'Breathwork & Meditation';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sessions this week';
  }

  @override
  String get healthStressBreathworkNote =>
      'Behavioral modifier: adds up to +5 to stress score (cap)';

  @override
  String get healthStressMoodTitle => 'Mood & Cognitive';

  @override
  String get healthStressMoodEmpty =>
      'No mood entries this period. Log your mood from the Today screen.';

  @override
  String get healthStressMoodSummaryTitle => 'Mood Summary';

  @override
  String healthStressMoodCount(int count) {
    return '$count mood entries this period';
  }

  @override
  String get healthStressCorrelationTitle => 'Correlation Insights';

  @override
  String get healthStressCorrelationEmpty =>
      'Stress vs Sleep vs HRV correlations will appear here when sufficient data is available.';

  @override
  String get healthStressCorrelationNote =>
      'Correlation does not imply causation. These are observational patterns only.';

  @override
  String get healthPss10ResultTitle => 'Your PSS-10 Score';

  @override
  String get healthPss10InterpretLow => 'Low perceived stress';

  @override
  String get healthPss10InterpretModerate => 'Moderate perceived stress';

  @override
  String get healthPss10InterpretHigh => 'High perceived stress';

  @override
  String get healthPss10ResultDisclaimer =>
      'This score reflects your perceived stress over the past month. It is not a clinical diagnosis. If you are experiencing significant stress, consider speaking with a healthcare professional.';

  @override
  String get healthPss10Done => 'Done';

  @override
  String get healthPss10Reference =>
      'Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10Heading => 'Perceived Stress Scale (PSS-10)';

  @override
  String get healthPss10Instructions =>
      'For each question, select how often you have felt or thought a certain way during the last month.';

  @override
  String get healthPss10ReverseScored => '(reverse scored)';

  @override
  String get healthPss10Submit => 'Submit';

  @override
  String healthPss10AnsweredCount(int count) {
    return '$count/10 Answered';
  }

  @override
  String get healthPss10OptionNever => 'Never';

  @override
  String get healthPss10OptionAlmostNever => 'Almost Never';

  @override
  String get healthPss10OptionSometimes => 'Sometimes';

  @override
  String get healthPss10OptionFairlyOften => 'Fairly Often';

  @override
  String get healthPss10OptionVeryOften => 'Very Often';

  @override
  String get healthPss10Question1 =>
      'In the last month, how often have you been upset because of something that happened unexpectedly?';

  @override
  String get healthPss10Question2 =>
      'In the last month, how often have you felt that you were unable to control the important things in your life?';

  @override
  String get healthPss10Question3 =>
      'In the last month, how often have you felt nervous and stressed?';

  @override
  String get healthPss10Question4 =>
      'In the last month, how often have you felt confident about your ability to handle your personal problems?';

  @override
  String get healthPss10Question5 =>
      'In the last month, how often have you felt that things were going your way?';

  @override
  String get healthPss10Question6 =>
      'In the last month, how often have you found that you could not cope with all the things that you had to do?';

  @override
  String get healthPss10Question7 =>
      'In the last month, how often have you been able to control irritations in your life?';

  @override
  String get healthPss10Question8 =>
      'In the last month, how often have you felt that you were on top of things?';

  @override
  String get healthPss10Question9 =>
      'In the last month, how often have you been angered because of things that were outside of your control?';

  @override
  String get healthPss10Question10 =>
      'In the last month, how often have you felt difficulties were piling up so high that you could not overcome them?';

  @override
  String get healthTimelineMilestonesHeading => 'Health Milestones';

  @override
  String get healthTimelineEmpty =>
      'No milestones yet. Continue tracking to build your health timeline.';

  @override
  String get healthTimelineLoadError => 'Error loading timeline';

  @override
  String get healthTimelinePreventiveTitle => 'Preventive Screenings';

  @override
  String get healthTimelineDueOverdue => 'Due / Overdue';

  @override
  String get healthTimelineUpcoming => 'Upcoming';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'General health awareness reminders. Consult your healthcare provider for personalized recommendations.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Correlation Matrix';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analysis needs at least a few weeks of data';

  @override
  String get healthAnalyticsPerformanceTitle => 'Performance Analysis';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'No performance issues detected';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Deficiency Detection';

  @override
  String get healthAnalyticsNoDeficiencies => 'No deficiencies detected';

  @override
  String get healthAnalyticsInjuryTitle => 'Injury Prediction';

  @override
  String get healthAnalyticsLoadError => 'Couldn\'t load data';

  @override
  String get healthFitnessLoadError => 'Couldn\'t load data';

  @override
  String get educationAnalyticsEmpty =>
      'No study activity yet. Your analytics appear here once you add subjects and log sessions.';

  @override
  String get educationAnalyticsNoSubjects => 'No logged study in this range.';

  @override
  String get educationAnalyticsError => 'Couldn\'t load analytics.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'days';

  @override
  String get trackersTitle => 'Trackers';

  @override
  String get trackersAddTooltip => 'Add tracker';

  @override
  String get trackersSegmentActive => 'Active';

  @override
  String get trackersSegmentArchived => 'Archived';

  @override
  String get trackersEmptyActive => 'No trackers yet.';

  @override
  String get trackersEmptyArchived => 'No archived trackers.';

  @override
  String get trackersMenuEdit => 'Edit';

  @override
  String get trackersMenuPin => 'Pin';

  @override
  String get trackersMenuUnpin => 'Unpin';

  @override
  String get trackersMenuMoveUp => 'Move pinned up';

  @override
  String get trackersMenuMoveDown => 'Move pinned down';

  @override
  String get trackersMenuArchive => 'Archive';

  @override
  String get trackersMenuUnarchive => 'Unarchive';

  @override
  String get trackersMaxPinned => 'Max 6 pinned';

  @override
  String get trackersInvalidTarget => 'Invalid target value';

  @override
  String get trackersSheetNewTitle => 'New Tracker';

  @override
  String get trackersSheetEditTitle => 'Edit Tracker';

  @override
  String get trackersFieldTitle => 'Title';

  @override
  String get trackersFieldValueType => 'Value type';

  @override
  String get trackersFieldUnit => 'Unit (optional)';

  @override
  String get trackersFieldEnableTarget => 'Enable target';

  @override
  String get trackersFieldTargetValue => 'Target value';

  @override
  String get trackersFieldTargetDirection => 'Target direction';

  @override
  String get trackersFieldAggregation => 'Aggregation';

  @override
  String get trackersFieldScaleMin => 'Scale min';

  @override
  String get trackersFieldScaleMax => 'Scale max';

  @override
  String get trackersFieldIcon => 'Icon';

  @override
  String get trackersFieldColor => 'Color';

  @override
  String get trackersDirectionAtLeast => 'At least';

  @override
  String get trackersDirectionAtMost => 'At most';

  @override
  String get trackersDirectionExact => 'Exact';

  @override
  String get trackersAggregationSum => 'Sum';

  @override
  String get trackersAggregationAverage => 'Average';

  @override
  String get trackersAggregationLast => 'Last';

  @override
  String get trackersButtonCancel => 'Cancel';

  @override
  String get trackersButtonSave => 'Save';

  @override
  String get trackersTypeBoolean => 'Boolean';

  @override
  String get trackersTypeText => 'Text';

  @override
  String get trackersTypeScale => 'Scale';

  @override
  String get trackersTypeNumeric => 'Numeric';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numeric ($unit)';
  }

  @override
  String get trackersIconFitness => 'Fitness';

  @override
  String get trackersIconFood => 'Food';

  @override
  String get trackersIconMoney => 'Money';

  @override
  String get trackersIconRead => 'Read';

  @override
  String get trackersIconMood => 'Mood';

  @override
  String get trackersIconWater => 'Water';

  @override
  String get trackersIconSleep => 'Sleep';

  @override
  String get trackersIconCheck => 'Check';

  @override
  String get trackersColorDefault => 'Default';

  @override
  String get trackersColorBlue => 'Blue';

  @override
  String get trackersColorGreen => 'Green';

  @override
  String get trackersColorOrange => 'Orange';

  @override
  String get trackersColorPurple => 'Purple';

  @override
  String get trackersColorPink => 'Pink';

  @override
  String get trackerDetailTitle => 'Tracker';

  @override
  String get trackerDetailNotFound => 'Tracker not found';

  @override
  String get trackerDetailAddEntryTooltip => 'Add entry';

  @override
  String get trackerDetailEmptyEntries => 'No entries yet.';

  @override
  String get trackerDetailMenuEdit => 'Edit';

  @override
  String get trackerDetailMenuDelete => 'Delete';

  @override
  String get trackerDetailDeleteDialogTitle => 'Delete entry?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'This will remove the entry from your tracker.';

  @override
  String get trackerDetailButtonCancel => 'Cancel';

  @override
  String get trackerDetailButtonDelete => 'Delete';

  @override
  String get trackerDetailButtonSave => 'Save';

  @override
  String get trackerDetailEntrySheetNewTitle => 'New Entry';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Edit Entry';

  @override
  String get trackerDetailPickDate => 'Pick date';

  @override
  String get trackerDetailPickTime => 'Pick time';

  @override
  String get trackerDetailEntryDone => 'Done';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Value ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Text';

  @override
  String get trackerDetailEntryFieldValue => 'Value';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Value ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Note (optional)';

  @override
  String get trackerDetailValueDone => 'Done';

  @override
  String get trackerDetailValueNotDone => 'Not done';

  @override
  String get trackerDetailValueText => 'Text';

  @override
  String get trackerDetailTypeBoolean => 'Boolean';

  @override
  String get trackerDetailTypeText => 'Text';

  @override
  String get trackerDetailTypeScale => 'Scale';

  @override
  String get trackerDetailTypeNumeric => 'Numeric';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numeric ($unit)';
  }

  @override
  String get archiveTitle => 'Archive Center';

  @override
  String get archiveActionCancel => 'Cancel';

  @override
  String get archiveActionSelect => 'Select';

  @override
  String get archiveSearchLabel => 'Search archived categories';

  @override
  String get archiveEmptyTitle => 'No archived categories';

  @override
  String get archiveEmptyMessage => 'Archived categories will show up here.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archived $date';
  }

  @override
  String get archiveMenuUnarchive => 'Unarchive';

  @override
  String get archiveMenuDeletePermanently => 'Delete Permanently';

  @override
  String archiveSelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get archiveBulkDelete => 'Delete';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Unarchive ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Unarchive \"$title\"?';
  }

  @override
  String get archiveUnarchiveManyTitle => 'Unarchive selected categories?';

  @override
  String get archiveDialogCancel => 'Cancel';

  @override
  String get archiveDialogUnarchive => 'Unarchive';

  @override
  String get archiveDialogDeletePermanently => 'Delete Permanently';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Delete \"$title\" permanently?';
  }

  @override
  String get archiveDeleteOneBody =>
      'This action cannot be undone. All entries for this tracker will be permanently deleted.';

  @override
  String archiveDeleteManyTitle(int count) {
    return 'Delete $count categories permanently?';
  }

  @override
  String get archiveDeleteManyBody =>
      'This action cannot be undone. All entries for these trackers will be permanently deleted.';

  @override
  String get archiveSnackRestored => 'Restored';

  @override
  String get archiveSnackDeleted => 'Deleted permanently';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categories deleted permanently';
  }

  @override
  String get archiveDateToday => 'today';

  @override
  String get archiveDateYesterday => 'yesterday';

  @override
  String archiveDateDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'on $month/$day/$year';
  }

  @override
  String get exportTitle => 'Export';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Category';

  @override
  String get exportSectionDateRange => 'Date range';

  @override
  String get exportSectionPreview => 'Preview';

  @override
  String get exportAllCategories => 'All categories';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archived)';
  }

  @override
  String get exportFieldCategory => 'Category';

  @override
  String get exportIncludeArchived => 'Include archived categories';

  @override
  String get exportRangeCustom => 'Custom';

  @override
  String exportPreviewWillExport(int count) {
    return 'Will export: $count entries';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Skipped invalid: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Range: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Category: $label';
  }

  @override
  String get exportButtonExport => 'Export to file';

  @override
  String get exportButtonExporting => 'Exporting...';

  @override
  String get exportLastPathTitle => 'Last export path';

  @override
  String get exportCopyPath => 'Copy path';

  @override
  String get exportSnackPathCopied => 'Path copied';

  @override
  String get exportErrorTitle => 'Export failed';

  @override
  String get exportSnackFailed => 'Export failed';

  @override
  String get exportSnackDone => 'Exported';

  @override
  String get searchTitle => 'Search';

  @override
  String searchTabEntries(int count) {
    return 'Entries ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categories ($count)';
  }

  @override
  String get searchLoadingTitle => 'Loading';

  @override
  String get searchLoadingMessage => 'Preparing search…';

  @override
  String get searchTypeToSearchTitle => 'Type to search';

  @override
  String get searchEntriesHint => 'Search entries by note, value, or category.';

  @override
  String get searchCategoriesHint => 'Search categories by title.';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String get searchNoResultsMessage => 'Try another search.';

  @override
  String searchShowingLatest(int count) {
    return 'Showing latest $count (refine to see more)';
  }

  @override
  String get searchFieldLabel => 'Search';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterCustom => 'Custom';

  @override
  String get searchIncludeArchived => 'Include archived';

  @override
  String get searchFieldCategory => 'Category';

  @override
  String get searchAllCategories => 'All categories';

  @override
  String get searchCategoryArchived => 'Archived';

  @override
  String get searchCategoryActive => 'Active';

  @override
  String get searchErrorTitle => 'Failed to load search';

  @override
  String get healthLogsTitle => 'Health Logs';

  @override
  String get healthLogsLoadingTitle => 'Loading logs';

  @override
  String get healthLogsLoadingMessage => 'Fetching recent health logs...';

  @override
  String get healthLogsErrorTitle => 'Failed to load logs';

  @override
  String get healthLogsRetry => 'Retry';

  @override
  String get healthLogsFilterAll => 'All';

  @override
  String get healthLogsFilterError => 'Error';

  @override
  String get healthLogsFilterWarn => 'Warn';

  @override
  String get healthLogsFilterInfo => 'Info';

  @override
  String get healthLogsCopy => 'Copy';

  @override
  String get healthLogsExport => 'Export';

  @override
  String get healthLogsClear => 'Clear';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Showing latest $count';
  }

  @override
  String get healthLogsEmptyTitle => 'No logs yet';

  @override
  String get healthLogsEmptyMessage => 'Health logs will appear here.';

  @override
  String get healthLogsEmptyFilterTitle => 'No logs for this filter';

  @override
  String get healthLogsEmptyFilterMessage => 'Try another filter.';

  @override
  String get healthLogsSnackCopied => 'Copied';

  @override
  String get healthLogsExportUnsupported => 'Export not supported yet';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exported to $path';
  }

  @override
  String get healthLogsExportFailed => 'Export failed';

  @override
  String get healthLogsClearDialogTitle => 'Clear all health logs?';

  @override
  String get healthLogsClearDialogBody =>
      'This will permanently remove all logs.';

  @override
  String get healthLogsDialogCancel => 'Cancel';

  @override
  String get healthLogsDialogClear => 'Clear';

  @override
  String get healthLogsSnackCleared => 'Logs cleared';

  @override
  String get calendarTitle => 'Archive';

  @override
  String get calendarEmptyDay => 'No entries for this day.';

  @override
  String get calendarUnknownLabel => 'Unknown';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Monthly • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Prev';

  @override
  String get monthlyNextTooltip => 'Next';

  @override
  String monthlyBestStreak(int count) {
    return 'Best streak: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Mon';

  @override
  String get monthlyWeekdayTue => 'Tue';

  @override
  String get monthlyWeekdayWed => 'Wed';

  @override
  String get monthlyWeekdayThu => 'Thu';

  @override
  String get monthlyWeekdayFri => 'Fri';

  @override
  String get monthlyWeekdaySat => 'Sat';

  @override
  String get monthlyWeekdaySun => 'Sun';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Done: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count markers';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours hours';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks weeks';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days days / week';
  }

  @override
  String get templatesMetaFastCycle => 'Fast cycle';

  @override
  String get templatesMetaSustainable => 'Sustainable';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g carbs';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Daily';

  @override
  String get templatesDomainBloodwork => 'Blood';

  @override
  String get templatesDomainBreathing => 'Breathing';

  @override
  String get templatesDomainRoutine => 'Routine';

  @override
  String get templatesDomainDiet => 'Diet';

  @override
  String get templatesDomainWorkout => 'Workout';

  @override
  String get templatesDomainSleep => 'Sleep';

  @override
  String get templatesBreathingBoxTitle => 'Box breathing';

  @override
  String get templatesBreathingBoxTagline => 'Balance and focus';

  @override
  String get templatesBreathing478Title => '4-7-8 technique';

  @override
  String get templatesBreathing478Tagline => 'Calm before sleep';

  @override
  String get templatesBreathingCoherentTitle => 'Coherent breathing';

  @override
  String get templatesBreathingCoherentTagline => 'Heart rate variability';

  @override
  String get templatesBreathingTriangleTitle => 'Triangle breathing';

  @override
  String get templatesBreathingTriangleTagline => 'A simple start';

  @override
  String get templatesBreathingExtendedTitle => 'Extended exhale';

  @override
  String get templatesBreathingExtendedTagline => 'Parasympathetic activation';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energy and resilience';

  @override
  String get templatesRoutineMorningTitle => 'Morning routine';

  @override
  String get templatesRoutineMorningTagline => 'Start to an ideal day';

  @override
  String get templatesRoutineEveningTitle => 'Evening routine';

  @override
  String get templatesRoutineEveningTagline => 'Rest and prepare';

  @override
  String get templatesRoutineDeepWorkTitle => 'Deep work block';

  @override
  String get templatesRoutineDeepWorkTagline => '90 min focus session';

  @override
  String get templatesDietMediterraneanTitle => 'Mediterranean diet';

  @override
  String get templatesDietMediterraneanTagline => 'Balanced long term';

  @override
  String get templatesDietLowCarbTitle => 'Low carb';

  @override
  String get templatesDietLowCarbTagline => 'Blood sugar control';

  @override
  String get templatesDietFasting168Title => 'Intermittent fasting 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Metabolic flexibility';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Classic hypertrophy';

  @override
  String get templatesWorkoutFullBodyTitle => 'Full body';

  @override
  String get templatesWorkoutFullBodyTagline => 'Beginner level';

  @override
  String get templatesWorkoutZone2Title => 'Zone 2 cardio';

  @override
  String get templatesWorkoutZone2Tagline => 'Mitochondrial capacity';

  @override
  String get templatesSleepHygieneTitle => 'Sleep hygiene protocol';

  @override
  String get templatesSleepHygieneTagline => 'Circadian reset';

  @override
  String get templatesSleepBlueLightTitle => 'Blue light diet';

  @override
  String get templatesSleepBlueLightTagline => 'Melatonin protection';

  @override
  String get todayMoodTrendEmpty =>
      'No mood entries yet. Start by logging today.';

  @override
  String get todayMoodSaveError => 'Couldn\'t save. Please try again.';

  @override
  String get todayMoodEmotionHappy => 'Happy';

  @override
  String get todayMoodEmotionPeaceful => 'Peaceful';

  @override
  String get todayMoodEmotionMotivated => 'Motivated';

  @override
  String get todayMoodEmotionWorried => 'Worried';

  @override
  String get todayMoodEmotionStressed => 'Stressed';

  @override
  String get todayMoodEmotionTired => 'Tired';

  @override
  String get todayMoodEmotionSad => 'Sad';

  @override
  String get todayMoodEmotionAngry => 'Angry';

  @override
  String get todayMoodEmotionFocused => 'Focused';

  @override
  String get todayMoodEmotionJoyful => 'Joyful';

  @override
  String get todayMoodEmotionGrateful => 'Grateful';

  @override
  String get todayMoodEmotionAnxious => 'Anxious';

  @override
  String get todayMoodTriggerWork => 'Work';

  @override
  String get todayMoodTriggerFamily => 'Family';

  @override
  String get todayMoodTriggerHealth => 'Health';

  @override
  String get todayMoodTriggerMoney => 'Money';

  @override
  String get todayMoodTriggerRelationship => 'Relationship';

  @override
  String get todayMoodTriggerSleep => 'Sleep';

  @override
  String get todayMoodTriggerOther => 'Other';

  @override
  String get lifeMeditationOutlineNote =>
      'This is a program outline — work through the steps above at your own pace.';

  @override
  String get financePortfolioEmptyTitle => 'You haven\'t added any assets yet.';

  @override
  String get financePortfolioEmptyBody =>
      'Enter the current value of the assets you own; your net worth and allocation appear here.';

  @override
  String get financePortfolioAddAssetButton => 'Add asset';

  @override
  String get financePortfolioFormAddTitle => 'Add asset';

  @override
  String get financePortfolioFormEditTitle => 'Edit asset';

  @override
  String get financePortfolioFieldName => 'Asset name';

  @override
  String get financePortfolioFieldType => 'Type (e.g. cash, gold, fund)';

  @override
  String get financePortfolioFieldValue => 'Current value';

  @override
  String get financeFormSaveButton => 'Save';

  @override
  String get financeFormDeleteButton => 'Delete';

  @override
  String get financeAssetTypeOther => 'other';

  @override
  String get financeBudgetEmptyTitle => 'You haven\'t added any budgets yet.';

  @override
  String get financeBudgetEmptyBody =>
      'Set a monthly limit per category; your spending is calculated automatically from real transactions.';

  @override
  String get financeBudgetAddButton => 'Add budget';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total budget';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% used';
  }

  @override
  String get financeBudgetFormAddTitle => 'Add budget';

  @override
  String get financeBudgetFormEditTitle => 'Edit budget';

  @override
  String get financeBudgetFieldCategory => 'Category';

  @override
  String get financeBudgetFieldLimit => 'Monthly limit';

  @override
  String get financeGoalsEmptyTitle => 'You haven\'t added any goals yet.';

  @override
  String get financeGoalsEmptyBody =>
      'Set a savings goal; we\'ll track your progress and estimated finish.';

  @override
  String get financeGoalsAddButton => 'Add goal';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count active goals · average';
  }

  @override
  String get financeGoalsEtaCompleted => 'completed';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months months · $amount/month';
  }

  @override
  String get financeGoalsEtaNoContribution => 'no monthly contribution set';

  @override
  String get financeGoalsFormAddTitle => 'Add goal';

  @override
  String get financeGoalsFormEditTitle => 'Edit goal';

  @override
  String get financeGoalsFieldName => 'Goal name';

  @override
  String get financeGoalsFieldTarget => 'Target amount';

  @override
  String get financeGoalsFieldCurrent => 'Current amount';

  @override
  String get financeGoalsFieldMonthly => 'Monthly contribution';

  @override
  String get financeSubsEmptyTitle =>
      'You haven\'t added any subscriptions yet.';

  @override
  String get financeSubsEmptyBody =>
      'Add your active subscriptions; see your total monthly cost in one place.';

  @override
  String get financeSubsAddSubscriptionButton => 'Add subscription';

  @override
  String financeSubsActiveCount(int count) {
    return '$count active subscriptions';
  }

  @override
  String get financeSubsPerMonth => '/ mo';

  @override
  String get financeSubsPerYear => '/ yr';

  @override
  String get financeSubsFormAddTitle => 'Add subscription';

  @override
  String get financeSubsFormEditTitle => 'Edit subscription';

  @override
  String get financeSubsFieldName => 'Name';

  @override
  String get financeSubsFieldAmount => 'Amount';

  @override
  String get financeSubsFieldCategory => 'Category (e.g. entertainment)';

  @override
  String get financeSubsPeriodMonthly => 'Monthly';

  @override
  String get financeSubsPeriodYearly => 'Yearly';

  @override
  String get diagnosticsTopBarLabel => 'Settings · Diagnostics';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsIntro =>
      'This file contains technical info and recent logs; it\'s used for troubleshooting.';

  @override
  String get diagnosticsGenerating => 'Generating...';

  @override
  String get diagnosticsGenerateExport => 'Generate & Export';

  @override
  String get diagnosticsExportFailed => 'Export failed';

  @override
  String get diagnosticsExportSuccess => 'Diagnostics exported';

  @override
  String get diagnosticsLastGenerated => 'Last generated';

  @override
  String get diagnosticsCopyPath => 'Copy path';

  @override
  String get diagnosticsPathCopied => 'Path copied';

  @override
  String get settingsHouseholdBackToSettings => 'Settings';

  @override
  String get settingsHouseholdCodeCopiedSnack => 'Code copied to clipboard';

  @override
  String get aiJournalTitle => 'Quick Entry';

  @override
  String get aiJournalInstruction =>
      'Tell me what you did today and I\'ll log it for you.';

  @override
  String get aiJournalHint =>
      'e.g. \"Worked out for 45min, ate chicken salad ~500cal, drank 2L water, studied math for 30min\"';

  @override
  String get aiJournalSubmitButton => 'Analyze & Log';

  @override
  String get aiJournalStatusAnalyzing => 'Analyzing…';

  @override
  String get aiJournalStatusApplying => 'Applying…';

  @override
  String get aiJournalStatusCancelled => 'Cancelled.';

  @override
  String get aiJournalNothingApplied =>
      'Nothing could be saved — your text is still here. Try again or log it manually.';

  @override
  String aiJournalStatusApplied(int count) {
    return 'Applied $count actions';
  }

  @override
  String get aiJournalCloudDisabled =>
      'On-device AI isn\'t set up yet — download the model in Brain Setup and this works fully offline. Nothing is ever sent anywhere.';

  @override
  String aiJournalStatusError(String error) {
    return 'Error: $error';
  }

  @override
  String routinesBuilderSaveFailedSnack(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String get healthNoTrainingYet =>
      'No training logged yet. Use the add button to log your first session.';

  @override
  String get healthNoBodyDataYet => 'No body composition data yet.';

  @override
  String get healthNoNutritionYet =>
      'No nutrition logged yet. Use the add button to log your first meal.';

  @override
  String get healthNoMealsLogged => 'No meals logged for today.';

  @override
  String get healthBiologyTopBarLabel => 'Health · Biology';

  @override
  String get healthNoVitalsYet =>
      'No vital measurements yet. Use the add button to log your first reading.';

  @override
  String get healthNoBloodPanelYet => 'No blood panel recorded yet.';

  @override
  String get healthNoNutrientPanelYet => 'No nutrient panel recorded yet.';

  @override
  String get healthSupplementStackTitle => 'Today\'s supplements';

  @override
  String get archivedCatsTitle => 'Archived Categories';

  @override
  String get archivedCatsEmptyTitle => 'No archived titles';

  @override
  String get archivedCatsEmptyMessage => 'Archive a category to see it here.';

  @override
  String get archivedCatsErrorTitle => 'Failed to load archived categories';

  @override
  String get archivedCatsErrorMessage => 'Please try again.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unit: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Unarchive';

  @override
  String get archivedCatsUnarchivedSnack => 'Category unarchived';

  @override
  String get archivedCatsActionFailedSnack => 'Action failed';

  @override
  String get archivedCatsTypeBoolean => 'Boolean';

  @override
  String get archivedCatsTypeText => 'Text';

  @override
  String get archivedCatsTypeScale => 'Scale';

  @override
  String get archivedCatsTypeNumeric => 'Numeric';

  @override
  String get sysRecoverySecurityWarning => 'SECURITY WARNING';

  @override
  String get sysRecoveryDbFailed => 'The database could not be opened.';

  @override
  String get sysRecoveryRetry => 'Try again';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Reset local data (destructive)';

  @override
  String get sysRecoveryResetTitle => 'Reset All Local Data?';

  @override
  String get sysRecoveryResetWarning =>
      'This will PERMANENTLY delete all your local health, finance, and personal data.';

  @override
  String get sysRecoveryResetIrreversible => 'This action cannot be undone.';

  @override
  String get sysRecoveryCancel => 'Cancel';

  @override
  String get sysRecoveryResetEverything => 'RESET EVERYTHING';

  @override
  String get sysRecoveryConfirmTitle => 'Confirm Reset';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Please type \"$token\" to confirm:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirm';

  @override
  String sysRecoveryResetFailed(String error) {
    return 'Failed to reset: $error';
  }

  @override
  String get safeRecoveryCriticalError => 'CRITICAL ERROR';

  @override
  String get safeRecoveryHeadline => 'Something went wrong.';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS cannot continue safely. Try restarting the app.\"';

  @override
  String get safeRecoveryRestart => 'Restart the app';

  @override
  String get safeRecoveryResetLocal => 'Reset local data';

  @override
  String get safeRecoveryResetDialogTitle => 'Reset data?';

  @override
  String get safeRecoveryResetDialogBody =>
      'All local data will be deleted. This action cannot be undone.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancel';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reset';

  @override
  String get backFabLabel => 'Back';

  @override
  String get dosedTagAdd => 'Add';

  @override
  String get aiConfirmReviewTitle => 'Review AI Results';

  @override
  String get aiConfirmActionsTitle => 'Confirm Actions';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancel';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count actions',
      one: 'Apply $count action',
      zero: 'Apply action',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'No active goals yet. Create your first goal above.';

  @override
  String get educationPomodoroFocusTip =>
      'Protect your focus window — take on your hardest task this session and save distractions for later.';

  @override
  String get educationPomodoroFocusLabel => 'Focus session';

  @override
  String get educationPomodoroBreakLabel => 'Break';

  @override
  String get educationPomodoroSessionsEmpty =>
      'No completed sessions yet today. Your first finished focus session will appear here.';

  @override
  String get educationPomodoroCourseLabel => 'SUBJECT';

  @override
  String get educationPomodoroCoursePick => 'Pick a subject';

  @override
  String get educationPomodoroNoCourses =>
      'Add a subject first so your focus time is saved and shows up in your analytics.';

  @override
  String get educationPomodoroAddCourse => 'Add subject';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    return '$count finished focus block(s) were NOT saved because no subject was selected.';
  }

  @override
  String get educationPomodoroSavedToday => 'Saved today';

  @override
  String get educationPomodoroStatusDone => 'done';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Optimal – Ready';

  @override
  String get stressLevelLow => 'Low Stress';

  @override
  String get stressLevelModerate => 'Moderate Load';

  @override
  String get stressLevelHigh => 'High Strain';

  @override
  String get stressLevelOverreached => 'Overreached';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'Resting HR';

  @override
  String get stressFactorSleepDebt => 'Sleep Debt';

  @override
  String get stressFactorTrainingLoad => 'Training Load';

  @override
  String get stressFactorNasaTlx => 'Subjective (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Ready';

  @override
  String get recoveryLevelModerate => 'Moderate';

  @override
  String get recoveryLevelFatigued => 'Fatigued';

  @override
  String get recoveryLevelRest => 'Rest';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV below baseline, consider a light day';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV significantly suppressed, prioritize rest';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'Resting HR elevated by $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Only ${hours}h sleep last night';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Accumulated sleep debt of ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'High training load recently, monitor recovery';

  @override
  String get recoveryRecGood => 'Recovery looks good, ready to train';

  @override
  String get financeTodayNoTransactions => 'No transactions today.';

  @override
  String get categoriesHeading => 'Categories';

  @override
  String get brainMoodSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get brainMoodScaleVeryBad => 'very bad';

  @override
  String get brainMoodScaleBad => 'bad';

  @override
  String get brainMoodScaleOkay => 'okay';

  @override
  String get brainMoodScaleGood => 'good';

  @override
  String get brainMoodScaleVeryGood => 'very good';

  @override
  String get brainEnergyScaleVeryLow => 'very low';

  @override
  String get brainEnergyScaleLow => 'low';

  @override
  String get brainEnergyScaleMedium => 'medium';

  @override
  String get brainEnergyScaleHigh => 'high';

  @override
  String get brainEnergyScaleVeryHigh => 'very high';

  @override
  String get brainCycleSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Start of the cycle. Give yourself space.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Energy rises. A good time for new things.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Peak energy window.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'A slowing-down phase. Prioritize rest.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Follicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulation';

  @override
  String get brainCyclePhaseLuteal => 'Luteal';

  @override
  String get onboardingRecoAddFailed => 'Couldn\'t add. Please try again.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count routines + 1 program added';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count routines added';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7-Day Sleep Reset';

  @override
  String get onboardingRecoProgramMorningReset21 => '21-Day Morning Reset';

  @override
  String get onboardingRecoProgramHabit66 => '66-Day New Habit';

  @override
  String get todayHydrationAddButton => 'Add';

  @override
  String get healthInsightSleepDebtTitle => 'Accumulated Sleep Debt';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Sleep debt of $hours hours detected over the past week. AASM recommends 7+ hours/night.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Aim for 30-60 minutes of extra sleep over the next few nights';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Maintain a consistent sleep schedule';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limit screen time 1 hour before bed';

  @override
  String get healthInsightLoadSpikeTitle => 'Training Load Spike';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Weekly training load increased by $percent% vs last week. Rapid load increases may increase injury risk.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Consider a lighter session or active recovery day';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Monitor for unusual fatigue or joint discomfort';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Gradually increase training load by 10-15% per week';

  @override
  String get healthInsightStressHighTitle => 'Elevated Stress Detected';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Your stress score is $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Try a 5-minute breathing exercise';

  @override
  String get healthInsightStressHighStep2 =>
      'Take a short walk outdoors if possible';

  @override
  String get healthInsightStressHighStep3 =>
      'Consider logging what is causing stress for awareness';

  @override
  String get healthInsightNutritionTitle => 'Nutrition Off Target';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Your nutrition compliance score is $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Review your calorie and macro targets';

  @override
  String get healthInsightNutritionStep2 =>
      'Plan meals ahead for the next 2-3 days';

  @override
  String get healthInsightNutritionStep3 =>
      'Focus on protein intake first if tracking is difficult';

  @override
  String get healthInsightCardioTitle => 'Cardiometabolic Metrics';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Some cardiometabolic indicators are outside the normal range. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Discuss these trends with your healthcare provider';

  @override
  String get healthInsightCardioStep2 => 'Continue regular monitoring';

  @override
  String get healthInsightCardioDisclaimer =>
      'This is not a medical diagnosis. Please consult a healthcare professional for clinical interpretation.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'System Strain High';

  @override
  String get healthInsightSystemStrainTitleElevated => 'System Strain Elevated';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Composite strain score: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Multiple stress signals detected.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Prioritize 8+ hours of sleep tonight';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Consider a rest or active recovery day';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduce caffeine and stimulant intake';

  @override
  String get healthInsightAutonomicTitle => 'Sympathetic Activity Elevated';

  @override
  String get healthInsightAutonomicStep1 =>
      'Practice deep breathing or box breathing (4-7-8 pattern)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limit high-intensity training temporarily';

  @override
  String get healthInsightAutonomicStep3 =>
      'Focus on parasympathetic activation: nature walks, meditation';

  @override
  String get healthInsightCardioRiskTitle => 'Cardiometabolic Risk Elevated';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Risk score: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Multiple risk factors identified.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Discuss risk profile with your healthcare provider';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Focus on modifiable factors: exercise, diet, stress management';

  @override
  String get healthInsightCrpSpikeTitle => 'Inflammation Spike Detected';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Monitor for symptoms and log any illness';

  @override
  String get healthInsightCrpSpikeStep2 => 'Ensure adequate rest and recovery';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Consider follow-up CRP test in 2-4 weeks';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Screenings Due',
      one: '1 Screening Due',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $count preventive screenings that may be due for scheduling.',
      one: 'You have 1 preventive screening that may be due for scheduling.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Review your screening schedule in Health Timeline';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Schedule overdue checkups with your provider';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'General awareness reminders. Your provider determines actual screening schedule.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Score: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Fitness Needs Attention';

  @override
  String get healthInsightFitnessModerateTitle => 'Fitness Can Improve';

  @override
  String get healthInsightStrengthLowTitle => 'Strength Needs Attention';

  @override
  String get healthInsightStrengthModerateTitle => 'Strength Can Improve';

  @override
  String get healthInsightSleepLowTitle => 'Sleep Needs Attention';

  @override
  String get healthInsightSleepModerateTitle => 'Sleep Can Improve';

  @override
  String get healthInsightNutritionLowTitle => 'Nutrition Needs Attention';

  @override
  String get healthInsightNutritionModerateTitle => 'Nutrition Can Improve';

  @override
  String get healthInsightStressLowTitle => 'Stress Needs Attention';

  @override
  String get healthInsightStressModerateTitle => 'Stress Can Improve';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Cardiometabolic Needs Attention';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Cardiometabolic Can Improve';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Aim for 150+ min moderate activity per week (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Start with 10-minute walking sessions and build up';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Target 2+ strength training days per week (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Focus on compound movements for major muscle groups';

  @override
  String get healthInsightSleepActionStep1 =>
      'Aim for 7+ hours per night (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Keep a consistent sleep schedule';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Log meals consistently for better tracking';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Focus on hitting protein targets first';

  @override
  String get healthInsightStressActionStep1 =>
      'Consider completing PSS-10 for accurate assessment';

  @override
  String get healthInsightStressActionStep2 =>
      'Try breathwork or meditation for 5 min daily';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Continue regular monitoring';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consult healthcare provider for interpretation';

  @override
  String get screeningAnnualCheckupTitle => 'Annual Health Checkup';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recommended annually for all adults.';

  @override
  String get screeningBloodPanelTitle => 'Annual Blood Panel';

  @override
  String get screeningBloodPanelRationale =>
      'Annual comprehensive blood work for baseline tracking.';

  @override
  String get screeningDentalTitle => 'Dental Checkup';

  @override
  String get screeningDentalRationale =>
      'Recommended every 6 months for oral health.';

  @override
  String get screeningEyeExamTitle => 'Eye Examination';

  @override
  String get screeningEyeExamRationale =>
      'Eye exams recommended every 1-2 years.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Annual eye exams recommended for adults 60+.';

  @override
  String get screeningBloodPressureTitle => 'Blood Pressure Check';

  @override
  String get screeningBloodPressureRationale =>
      'Regular BP monitoring recommended for all adults.';

  @override
  String get screeningLipidPanelTitle => 'Lipid Panel';

  @override
  String get screeningLipidPanelRationale =>
      'Lipid screening every 4-6 years for adults under 40.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Annual lipid testing recommended for adults 40+.';

  @override
  String get screeningDiabetesTitle =>
      'Diabetes Screening (HbA1c/Fasting Glucose)';

  @override
  String get screeningDiabetesRationale =>
      'Diabetes screening recommended every 3 years for adults 35+.';

  @override
  String get screeningColonTitle => 'Colorectal Cancer Screening';

  @override
  String get screeningColonRationale =>
      'Colorectal screening recommended starting at age 45.';

  @override
  String get screeningSkinTitle => 'Skin Cancer Screening';

  @override
  String get screeningSkinRationale => 'Annual skin examination recommended.';

  @override
  String get healthAnalyticsEmpty =>
      'Not enough health data yet for analytics. As you start logging your activity, sleep, and nutrition, personalized insights will appear here.';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get paywallUpgradeCta => 'Upgrade';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Monthly Summary';

  @override
  String get paywallLabelHealthAnalytics => 'Health Analytics';

  @override
  String get paywallLabelEducationAnalytics => 'Education Analytics';

  @override
  String get appShellOfflineBanner =>
      'Offline — your changes are being saved locally';

  @override
  String get paywallLabelAiJournal => 'AI Journal';

  @override
  String get lifeJournalSaveFailed =>
      'Couldn\'t save — your text is still in the box, try again.';

  @override
  String get paywallLabelTrackers => 'Trackers';

  @override
  String get paywallLabelCrossDomain => 'Cross-Domain Insights';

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
    return '${hours}h ${minutes}m';
  }

  @override
  String get routineTypeAvoidLabel => 'Quit';

  @override
  String get bloodCategoryHematology => 'Hematology';

  @override
  String get bloodCategoryMetabolic => 'Metabolic';

  @override
  String get bloodCategoryLipid => 'Lipid';

  @override
  String get bloodCategoryLiver => 'Liver';

  @override
  String get bloodCategoryKidney => 'Kidney';

  @override
  String get bloodCategoryThyroid => 'Thyroid';

  @override
  String get bloodCategoryHormone => 'Hormone';

  @override
  String get bloodCategoryVitamin => 'Vitamin';

  @override
  String get bloodCategoryMineral => 'Mineral';

  @override
  String get bloodCategoryInflammation => 'Inflammation';

  @override
  String get bloodCategoryCardiac => 'Cardiac';

  @override
  String get meditationLevelBeginner => 'Beginner';

  @override
  String get meditationLevelIntermediate => 'Intermediate';

  @override
  String get meditationLevelAdvanced => 'Advanced';

  @override
  String get meditationProg1Title => '7-Day Mindfulness';

  @override
  String get meditationProg1Style => 'Mindfulness';

  @override
  String get meditationProg1Duration => '7 days × 10 min';

  @override
  String get meditationProg1Desc =>
      'Returning to the breath, body scan, noticing the present moment.';

  @override
  String get meditationProg1S1 => 'Day 1 — Just breathing (10 min)';

  @override
  String get meditationProg1S2 => 'Day 2 — Body scan (10 min)';

  @override
  String get meditationProg1S3 => 'Day 3 — Observing thoughts (12 min)';

  @override
  String get meditationProg1S4 => 'Day 4 — Sound awareness (10 min)';

  @override
  String get meditationProg1S5 => 'Day 5 — Walking meditation (15 min)';

  @override
  String get meditationProg1S6 => 'Day 6 — Open awareness (15 min)';

  @override
  String get meditationProg1S7 => 'Day 7 — Gratitude + intention (12 min)';

  @override
  String get meditationProg2Title => 'Metta (Loving-Kindness)';

  @override
  String get meditationProg2Style => 'Loving-Kindness';

  @override
  String get meditationProg2Duration => '14 days × 12 min';

  @override
  String get meditationProg2Desc =>
      'Sending compassion first to yourself, then to loved ones, then to everyone.';

  @override
  String get meditationProg2S1 => 'Week 1 — Love for yourself';

  @override
  String get meditationProg2S2 =>
      'Week 2 — To loved ones, strangers, and everyone';

  @override
  String get meditationProg3Title => 'Breathwork Program';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 days × 15 min';

  @override
  String get meditationProg3Desc =>
      '4-7-8, box breathing, and alternate-nostril techniques.';

  @override
  String get meditationProg3S1 => 'Week 1 — 4-7-8 breathing';

  @override
  String get meditationProg3S2 => 'Week 2 — Box breathing (4-4-4-4)';

  @override
  String get meditationProg3S3 => 'Week 3 — Nadi Shodhana (alternate nostril)';

  @override
  String get meditationProg4Title => 'Sleep Meditation';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexible × 20 min';

  @override
  String get meditationProg4Desc =>
      'Full-body relaxation in bed, drifting into sleep.';

  @override
  String get meditationProg4S1 => 'Body scan (20 min)';

  @override
  String get meditationProg4S2 => 'Yoga Nidra rotation (20 min)';

  @override
  String get meditationProg4S3 => 'Counting + breath (15 min)';

  @override
  String get meditationProg5Title => 'Focus Building';

  @override
  String get meditationProg5Style => 'Concentration';

  @override
  String get meditationProg5Duration => '30 days × 12 min';

  @override
  String get meditationProg5Desc =>
      'Single-pointed focus and sustained attention.';

  @override
  String get meditationProg5S1 => 'Week 1 — Candle-flame gazing';

  @override
  String get meditationProg5S2 => 'Week 2 — Mantra repetition';

  @override
  String get meditationProg5S3 => 'Week 3 — Counting (1-10)';

  @override
  String get meditationProg5S4 => 'Week 4 — Open attention';

  @override
  String get meditationProg6Title => 'Vipassana (Insight)';

  @override
  String get meditationProg6Style => 'Insight';

  @override
  String get meditationProg6Duration => '60 days × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observing the impermanent nature of thoughts and feelings.';

  @override
  String get meditationProg6S1 => 'Month 1 — Anapana (breath awareness)';

  @override
  String get meditationProg6S2 => 'Month 2 — Vipassana (body sensation)';

  @override
  String legalLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalPrivacyUpdatedDate => '14 May 2026';

  @override
  String get legalPrivacyContact =>
      'For data deletion, portability, or objection requests: privacy@yulalab.com — answered within 30 days under GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Data we collect';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS processes your health, finance, education, and life data on your device. If you create an account, your email and a hash of your password are stored in Supabase.';

  @override
  String get legalPrivacyS1P2 => 'Data that may be collected:';

  @override
  String get legalPrivacyS1P3 => '• Account: email, hashed password';

  @override
  String get legalPrivacyS1P4 =>
      '• Health: sleep, workout, nutrition, medication, and vital records (including data read from Apple Health / Google Fit)';

  @override
  String get legalPrivacyS1P5 =>
      '• Finance: transaction, budget, goal, and subscription records';

  @override
  String get legalPrivacyS1P6 => '• Life: habits, journal, gratitude, vision';

  @override
  String get legalPrivacyS1P7 =>
      '• Usage: session durations, crash reports (Sentry, opt-out available)';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: all AI analysis runs on-device — cloud AI is disabled in this version, and your questions and journals never leave the device';

  @override
  String get legalPrivacyS2Heading => '2. Data storage';

  @override
  String get legalPrivacyS2P1 =>
      'All your health and finance data is stored encrypted with AES-256 on the device (SQLCipher + Hive). Cloud synchronization is optional.';

  @override
  String get legalPrivacyS2P2 =>
      'When you enable cloud sync, data is protected on Supabase (EU servers) with Row Level Security policies — no other user can access your data.';

  @override
  String get legalPrivacyS3Heading => '3. Third-party services';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (auth + sync): EU/Germany region, GDPR compliant.';

  @override
  String get legalPrivacyS3P2 =>
      '• Cloud AI: disabled at build level in this version — the AI assistant and mentor run on an on-device model (Gemma).';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry: crash tracking (contains no personal data, can be opted out).';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: subscription management.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Google Fit: read only with your permission.';

  @override
  String get legalPrivacyS4Heading => '4. AI data usage';

  @override
  String get legalPrivacyS4P1 =>
      'AI analysis runs on an on-device model (Gemma); your journals and questions never leave the device. Cloud AI is disabled in this version — if enabled in the future, your separate and explicit consent will be requested before any data is sent. Your data is NEVER used for AI training. To turn AI off completely: Me → Privacy → Disable AI.';

  @override
  String get legalPrivacyS5Heading => '5. Your GDPR / KVKK rights';

  @override
  String get legalPrivacyS5P1 =>
      'Under GDPR and KVKK you have the following rights:';

  @override
  String get legalPrivacyS5P2 =>
      '• Access your data and request a copy (Me → Export)';

  @override
  String get legalPrivacyS5P3 => '• Correct your data';

  @override
  String get legalPrivacyS5P4 =>
      '• Delete your account and all your data (Me → Delete account)';

  @override
  String get legalPrivacyS5P5 => '• Object to processing';

  @override
  String get legalPrivacyS5P6 =>
      '• Port your data to another service (JSON export)';

  @override
  String get legalPrivacyS6Heading => '6. Children\'s privacy';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS is not intended for users under 13. Parental consent is recommended for use between ages 13 and 18.';

  @override
  String get legalPrivacyS7Heading => '7. Changes';

  @override
  String get legalPrivacyS7P1 =>
      'When this policy changes, we will send an in-app notification. For significant changes, we will request your consent again.';

  @override
  String get legalTermsTitle => 'Terms of Service';

  @override
  String get legalTermsUpdatedDate => '14 May 2026';

  @override
  String get legalTermsContact =>
      'For legal questions and complaints: legal@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Service description';

  @override
  String get legalTermsS1P1 =>
      'LifeOS is a personal life operating system that helps you track your health, finance, education, life, and vehicle data in a single app. It is for informational purposes only — it is NOT medical, financial, or legal advice.';

  @override
  String get legalTermsS2Heading => '2. Account responsibility';

  @override
  String get legalTermsS2P1 =>
      'Your account security is your responsibility. You keep your password confidential. Notify us as soon as possible if your account is used without authorization.';

  @override
  String get legalTermsS3Heading => '3. Subscriptions and fees';

  @override
  String get legalTermsS3P1 =>
      'LifeOS core features are free. Plus / Pro subscriptions are charged monthly or annually.';

  @override
  String get legalTermsS3P2 =>
      'Subscriptions renew automatically through your App Store / Google Play account. Unless you cancel at least 24 hours before renewal, you will be charged for the next period.';

  @override
  String get legalTermsS3P3 =>
      'Cancellation: you can cancel anytime via App Store → Settings → Subscriptions or Google Play → Subscriptions.';

  @override
  String get legalTermsS4Heading => '4. Prohibited uses';

  @override
  String get legalTermsS4P1 => 'Using LifeOS for the following is prohibited:';

  @override
  String get legalTermsS4P2 => '• Illegal activities';

  @override
  String get legalTermsS4P3 => '• Unauthorized access to other users\' data';

  @override
  String get legalTermsS4P4 => '• Reverse engineering of the service';

  @override
  String get legalTermsS4P5 =>
      '• Spam, fake account creation, automated data scraping';

  @override
  String get legalTermsS5Heading => '5. Medical / financial disclaimer';

  @override
  String get legalTermsS5P1 =>
      'LifeOS health suggestions and AI insights are for informational purposes only. Consult your doctor for medical conditions and a financial advisor for financial decisions.';

  @override
  String get legalTermsS6Heading => '6. Limitation of liability';

  @override
  String get legalTermsS6P1 =>
      'LifeOS is provided \"as is\". It is not guaranteed to operate uninterrupted or error-free. We accept no liability for data loss or direct or indirect damages — regular backups are recommended.';

  @override
  String get legalTermsS7Heading => '7. Termination';

  @override
  String get legalTermsS7P1 =>
      'If you violate these terms, we reserve the right to suspend or close your account. You may also delete your account anytime (Me → Delete account).';

  @override
  String get legalTermsS8Heading => '8. Governing law';

  @override
  String get legalTermsS8P1 =>
      'These terms are governed by the laws of the Republic of Türkiye. Disputes are subject to the jurisdiction of the Istanbul courts.';

  @override
  String get routerMissingDateParam => 'Missing date parameter';

  @override
  String get routerMissingTrackerId => 'Missing tracker id';

  @override
  String get routerMissingTaskId => 'Missing task id';

  @override
  String get routerNotFoundTitle => 'Page not found';

  @override
  String routerNotFoundMessage(String location) {
    return 'We couldn\'t find what you were looking for.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Go home';

  @override
  String get homeDomainAssets => 'Assets';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due',
      one: '1 due',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Assets';

  @override
  String get assetsEmpty =>
      'No assets yet. Add your first one — a vehicle, appliance, or anything else you want to track.';

  @override
  String get assetsEmptyCta => 'Add asset';

  @override
  String get assetsKindVehicle => 'Vehicle';

  @override
  String get assetsKindAppliance => 'Appliance';

  @override
  String get assetsKindElectronics => 'Electronics';

  @override
  String get assetsKindOther => 'Other';

  @override
  String get assetsFuelGasoline => 'Gasoline';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hybrid';

  @override
  String get assetsFuelEv => 'Electric (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Other';

  @override
  String get assetsFieldName => 'Name';

  @override
  String get assetsFieldPurchaseDate => 'Purchase date (optional)';

  @override
  String get assetsFieldPurchaseCost => 'Purchase cost (optional)';

  @override
  String get assetsFieldWarrantyUntil => 'Warranty until (optional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Insurance renewal (optional)';

  @override
  String get assetsFieldSerialNo => 'Serial number (optional)';

  @override
  String get assetsFieldMake => 'Make';

  @override
  String get assetsFieldModel => 'Model';

  @override
  String get assetsFieldModelYear => 'Model year';

  @override
  String get assetsFieldMileage => 'Mileage (km)';

  @override
  String get assetsSectionVehicleDetails => 'Vehicle details';

  @override
  String get assetsSave => 'Save';

  @override
  String get assetsFormAddTitle => 'Add asset';

  @override
  String get assetsFormEditTitle => 'Edit asset';

  @override
  String get assetsValidationNameRequired => 'Name is required';

  @override
  String get assetsEditButton => 'Edit';

  @override
  String get assetsSectionReminders => 'REMINDERS';

  @override
  String get assetsSectionRecords => 'RECORDS';

  @override
  String get assetsReminderKindOilChange => 'Oil change';

  @override
  String get assetsReminderKindInspection => 'Inspection';

  @override
  String get assetsReminderKindTireSeasonal => 'Seasonal tires';

  @override
  String get assetsReminderKindBattery12v => '12V battery';

  @override
  String get assetsReminderKindBrakeFluid => 'Brake fluid';

  @override
  String get assetsReminderKindService => 'Service';

  @override
  String get assetsReminderKindCustom => 'Reminder';

  @override
  String get assetsReminderWarranty => 'Warranty expiring';

  @override
  String get assetsReminderInsurance => 'Insurance renewal';

  @override
  String get assetsDueBadge => 'due now';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km remaining',
      one: '1 km remaining',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Set up maintenance schedule';

  @override
  String get assetsApplyTemplatesSub =>
      'Adds standard reminders (oil change, tires, inspection…) based on this vehicle\'s fuel type.';

  @override
  String get assetsApplyTemplatesDone =>
      'Maintenance reminders scheduled — they\'ll appear here as their dates approach.';

  @override
  String get assetsRemindersEmpty => 'No reminders yet.';

  @override
  String get assetsRecordsEmpty => 'No records yet.';

  @override
  String get assetsRecordAdd => 'Add record';

  @override
  String get assetsRecordTypeService => 'Service';

  @override
  String get assetsRecordTypeFuel => 'Fuel';

  @override
  String get assetsRecordTypeCharge => 'Charge';

  @override
  String get assetsRecordTypeInsurance => 'Insurance';

  @override
  String get assetsRecordTypeTax => 'Tax';

  @override
  String get assetsRecordTypeRepair => 'Repair';

  @override
  String get assetsRecordTypeInspection => 'Inspection';

  @override
  String get assetsRecordTypeOther => 'Other';

  @override
  String get assetsRecordFieldAmount => 'Amount (optional)';

  @override
  String get assetsRecordFieldDate => 'Date';

  @override
  String get assetsRecordFieldOdometer => 'Odometer (km, optional)';

  @override
  String get assetsRecordFieldEnergy => 'Energy (kWh, optional)';

  @override
  String get assetsRecordFieldNote => 'Note (optional)';

  @override
  String get assetsDeleteConfirmTitle => 'Delete asset?';

  @override
  String get assetsDeleteConfirmBody =>
      'This will also delete its records and reminders. This cannot be undone.';

  @override
  String get assetsDeleteConfirmConfirm => 'Delete';

  @override
  String get assetsDeleteConfirmCancel => 'Cancel';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Delete record?';

  @override
  String get assetsRecordDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get assetsMileageUpdate => 'Update mileage';

  @override
  String get assetsMileageUpdateField => 'Current mileage (km)';

  @override
  String get assetsRecordFinanceToggle => 'Also record as expense in Finance';

  @override
  String get assetsRecordFinanceSnack => 'Record added · Logged in Finance';

  @override
  String get assetsRecordBridgedTag => 'In Finance';

  @override
  String get assetsDueNotifTitle => 'One of your assets has an upcoming date';

  @override
  String get assetsDueNotifBody =>
      'Check its reminders — nothing is logged without you.';

  @override
  String get importTitle => 'Import data';

  @override
  String get importIntro =>
      'Your data is yours. Bring a file you exported from another app — you\'ll see and approve every row before anything lands in LifeOS.';

  @override
  String get importSupportedFormats =>
      'Supported formats: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Generic CSV';

  @override
  String get importPickFile => 'Choose file';

  @override
  String get importDrivvoUnsupported =>
      'We couldn\'t verify this Drivvo file\'s variant — share it with us and we\'ll add support for it.';

  @override
  String get importGenericPreviewTitle => 'First 5 rows';

  @override
  String get importHasHeader => 'First row is a header';

  @override
  String get importColumnDate => 'Date *';

  @override
  String get importColumnAmount => 'Amount *';

  @override
  String get importColumnType => 'Type';

  @override
  String get importColumnCategory => 'Category';

  @override
  String get importColumnNote => 'Note';

  @override
  String get importColumnNone => 'None';

  @override
  String importColumnGeneric(int index) {
    return 'Column $index';
  }

  @override
  String get importPreviewButton => 'Preview';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read rows read · $errors errors';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Line $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Could not read the date';

  @override
  String get importReasonBadNumber => 'Could not read the number';

  @override
  String get importReasonMissingField => 'A required field is missing';

  @override
  String get importReasonUnknownMood => 'Unrecognized mood label';

  @override
  String get importReasonEmptyRow => 'Empty row';

  @override
  String get importReasonTooFewColumns => 'Not enough columns';

  @override
  String get importWarnMultiVehicle =>
      'This file has more than one vehicle — only the first vehicle\'s records were read.';

  @override
  String importFormatDetected(String format) {
    return 'Format: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'Generic CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Target vehicle';

  @override
  String get importTargetVehicleMissing =>
      'Add a vehicle in Assets first — fuel and cost rows need a target.';

  @override
  String get importTargetVehicleMissingCta => 'Go to Assets';

  @override
  String get importTargetHabitsTitle => 'Habit mapping';

  @override
  String get importSkipHabit => 'Skip';

  @override
  String get importIncludeDuplicates => 'Also add duplicates';

  @override
  String get importIncludeDuplicatesWarn =>
      'Duplicate rows will also be written — daily totals may be inflated.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply to write · $duplicate duplicate · $noTarget no target';
  }

  @override
  String get importDecisionApply => 'Apply';

  @override
  String get importDecisionDuplicate => 'Duplicate';

  @override
  String get importDecisionNoTarget => 'No target';

  @override
  String get importApplyCta => 'Import';

  @override
  String get importResultTitle => 'Import complete';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written written · $duplicates duplicates skipped · $noTarget no-target rows skipped';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts written';
  }

  @override
  String get importKindFinanceExpense => 'expenses';

  @override
  String get importKindFinanceIncome => 'income entries';

  @override
  String get importKindMood => 'mood entries';

  @override
  String get importKindFuelRecord => 'fuel records';

  @override
  String get importKindCostRecord => 'expense records';

  @override
  String get importKindHabitCheck => 'habit checks';

  @override
  String get importDoneCta => 'Done';

  @override
  String get importRestartCta => 'Import another file';

  @override
  String get settingsRowImportTitle => 'Import data';

  @override
  String get settingsRowImportSub =>
      'Bring in data from Fuelio, Daylio, Loop, or a CSV file';

  @override
  String get yourDataNoLockIn =>
      'Your data is yours: export it any time, or bring it in from another app.';

  @override
  String get exportNoLockInIntro =>
      'No lock-in: everything you export here is yours to keep.';

  @override
  String get importMoodMapTitle => 'Match your mood labels';

  @override
  String get importMoodMapSub =>
      'This file uses custom mood labels we don\'t recognize by default. Match each one to a level, or skip it.';

  @override
  String get importMoodMapSkip => 'Skip';

  @override
  String get importMoodLevel1 => '1 Awful';

  @override
  String get importMoodLevel2 => '2 Bad';

  @override
  String get importMoodLevel3 => '3 Meh';

  @override
  String get importMoodLevel4 => '4 Good';

  @override
  String get importMoodLevel5 => '5 Rad';

  @override
  String get importMoodMapContinue => 'Continue';

  @override
  String get importDecimalSep => 'Decimal separator';

  @override
  String get importDecimalSepAuto => 'Automatic';

  @override
  String get importDecimalSepDot => 'Dot (1234.56)';

  @override
  String get importDecimalSepComma => 'Comma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Ambiguous number — choose a decimal separator';

  @override
  String get importWarnMultiMood =>
      'Some days had more than one mood entry — only the last one in the file was kept.';

  @override
  String importErrorRead(String error) {
    return 'Could not read the file: $error';
  }

  @override
  String get coursesTitle => 'Courses';

  @override
  String get coursesEmpty =>
      'No courses yet. Add your first one — school, an online course, or a book you\'re studying.';

  @override
  String get coursesEmptyCta => 'Add course';

  @override
  String get booksAddCta => 'Add book';

  @override
  String get courseFormAddTitle => 'Add course';

  @override
  String get courseFormEditTitle => 'Edit course';

  @override
  String get courseFormFieldName => 'Name';

  @override
  String get courseFormFieldPlatform => 'Platform (optional)';

  @override
  String get courseFormFieldStartDate => 'Start date';

  @override
  String get courseFormFieldEndDate => 'End date (optional)';

  @override
  String get courseFormFieldProgress => 'Progress (%)';

  @override
  String get courseFormFieldCertificateUrl => 'Certificate URL (optional)';

  @override
  String get courseFormSave => 'Save';

  @override
  String get courseFormValidationNameRequired => 'Name is required';

  @override
  String get courseFormValidationCertificateUrl =>
      'Enter a valid link (starting with http:// or https://)';

  @override
  String get courseFormValidationEndDate =>
      'End date can\'t be before the start date';

  @override
  String get courseTypeSchool => 'School';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Self-study';

  @override
  String get courseTypeBook => 'Book';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Open certificate';

  @override
  String get coursesDeleteConfirmTitle => 'Delete course?';

  @override
  String get coursesDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get coursesDeleteConfirmConfirm => 'Delete';

  @override
  String get coursesDeleteConfirmCancel => 'Cancel';

  @override
  String get daySummaryPrefix => 'Today:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Não conseguimos confirmar a tua subscrição';

  @override
  String get entitlementRepairBody =>
      'A tua compra está ativa neste dispositivo, mas o nosso servidor não conseguiu associá-la à tua conta. Se reinstalares ou mudares de telemóvel podes perder o acesso. Restaurar demora alguns segundos e resolve isto.';

  @override
  String get entitlementRepairAction => 'Restaurar compras';

  @override
  String get entitlementRepairBusy => 'A restaurar…';
}
