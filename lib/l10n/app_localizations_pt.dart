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
      'Os padrões são correlações. Força ≥ 0,7 sólida · 0,5–0,7 possível. Não implicam causalidade — são sinais que variam juntos.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'À medida que \"$a\" sobe, \"$b\" tende a subir também.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'À medida que \"$a\" sobe, \"$b\" tende a cair.';
  }

  @override
  String get brainInsightStrengthLabel => 'força';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nMedido em $n dias em comum (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      'Seu cérebro permanece no seu dispositivo, criptografado. As sugestões são apenas informativas; não constituem diagnóstico nem aconselhamento de investimento.';

  @override
  String get brainSettingsPrivacyCard =>
      'Seu cérebro está 100% no seu dispositivo, criptografado (sqlite3mc). Nenhum dado pessoal sai dele. Apenas consultas anônimas são enviadas para preços/notícias/clima.';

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
  String get healthLastBloodworkMeta =>
      'ÚLTIMO EXAME · 14 DE FEVEREIRO · PAINEL 3';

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
  String get miscWeeklyCardMood => 'Humor médio';

  @override
  String get miscWeeklyCardFocus => 'Horas de foco';

  @override
  String get miscWeeklyCardHabit => 'Hábitos';

  @override
  String get miscWeeklyCardAlignment => 'Alinhamento';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXÃO · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETIRO DE 3 PERGUNTAS';

  @override
  String get miscWeeklyQuestion1Label => 'pergunta 1';

  @override
  String get miscWeeklyQuestion2Label => 'pergunta 2';

  @override
  String get miscWeeklyQuestion3Label => 'pergunta 3';

  @override
  String get miscWeeklySectionThemes => 'NUVENS DE TEMAS (ÚLTIMOS 30 D)';

  @override
  String get miscWeeklySaveReport => 'Guardar relatório semanal';

  @override
  String get miscWeeklyPastReports => 'Relatórios anteriores (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"Vou salvar isto na categoria vida com 72% de confiança. Levarei em conta na próxima conversa.\"';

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
  String get onb2HeroTitle => 'A única IA que vê toda a sua vida.';

  @override
  String get onb2HeroQuote => 'Nada sai do seu dispositivo.';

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
  String get pw2RowSync => 'Sync e backup criptografados';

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
  String get pw2TrialN2T => 'Dia 12 · lembrete';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · aviso \'cobrança em 2 dias\'';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Concluído automaticamente pelos seus dados de saúde';

  @override
  String get healthCoachEmpty =>
      'Verilerini logladıkça koçun burada konuşmaya başlar.';

  @override
  String get healthReadinessEmptyHint =>
      'Apple Health bağla ya da gün içi log ekle — hazırlık skorun ve metriklerin gerçek verinle burada oluşur.';

  @override
  String get healthEmptyToday =>
      'Bugün için kayıt yok. Gün içi loglarını ekledikçe burada görünür.';

  @override
  String get healthEmptyWorkout => 'Henüz antrenman kaydı yok.';

  @override
  String get healthEmptyNutrition => 'Henüz öğün kaydı yok.';

  @override
  String get healthEmptySleep => 'Henüz uyku kaydı yok.';

  @override
  String get healthEmptyMedication => 'Henüz ilaç veya supplement kaydı yok.';

  @override
  String get healthEmptyBloodwork => 'Henüz tahlil kaydı yok.';

  @override
  String get healthEmptyMeasurementHistory => 'Henüz ölçüm kaydı yok.';

  @override
  String get healthEmptyLogCta => 'Log ekle';

  @override
  String get educationMentorEmpty =>
      'Çalışmalarını logladıkça mentorun burada konuşmaya başlar.';

  @override
  String get educationHeroEmptyHint =>
      'Çalışma logladıkça haftalık toplamın ve günlük dağılımın burada oluşur.';

  @override
  String get educationEmptyToday => 'Bugün için çalışma kaydı yok.';

  @override
  String get educationEmptyCourses => 'Henüz kurs eklemedin.';

  @override
  String get educationEmptyBooks => 'Henüz kitap eklemedin.';

  @override
  String get educationEmptyPomodoro => 'Henüz pomodoro seansı yok.';

  @override
  String get educationEmptyPlan => 'Henüz haftalık plan yok.';

  @override
  String get educationEmptyReview =>
      'Değerlendirme için en az birkaç günlük çalışma verisi gerekir.';

  @override
  String get educationEmptyAddCta => 'Görev / şablon ekle';

  @override
  String get miscVehicleEmpty =>
      'Henüz araç eklemedin. Yakıt, servis ve maliyetlerini tek yerde takip etmek için aracını ekle.';

  @override
  String get miscVehicleEmptyCta => 'Araç ekle';

  @override
  String get healthBloodworkEmpty =>
      'Henüz tahlil eklemedin. Panel sonuçlarını girdiğinde marker\'ların, referans aralıkların ve trendlerin burada görünür.';

  @override
  String get healthVitalsEmptyMessage =>
      'Yaşamsal sinyaller, Apple Health veya Health Connect bağlandığında ya da veri girdikçe burada görünür.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Henüz vücut ölçümü yok. İlk ölçümünü kaydettiğinde kilo, bel, yağ ve kas trendlerin burada görünecek.';

  @override
  String get weeklyEssenceEmpty =>
      'Haftalık özetin için henüz yeterli veri yok. Ruh hâli, odak ve alışkanlıklarını takip ettikçe bu haftanın özü burada belirir.';

  @override
  String get weeklyReflectionEmpty =>
      'Henüz refleksiyon yok. Hafta boyunca notlar ve girdiler biriktikçe rehberli sorular ve içgörüler burada görünür.';

  @override
  String get weeklyThemesEmpty =>
      'Tema bulutu için henüz yeterli kayıt yok. Daha fazla girdi ekledikçe son 30 gününün öne çıkan temaları burada belirir.';

  @override
  String get lifeFreedomEmptyMessage =>
      'Özgürlük simülatörü gerçek net değer ve birikim verilerinle çalışır. Finans bölümüne varlıklarını ve aylık birikimini ekledikçe ne zaman finansal özgürlüğe ulaşacağını burada görürsün.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Henüz kilometre taşı eklenmedi. Bu projeyi düzenleyerek hedeflerini ekle.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Henüz kaynak eklenmedi. Bu proje için bütçe ve zaman gibi kaynakları ekle.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Son tarih: $date';
  }

  @override
  String get alignSuggestPushTask => 'Bugün bir kritik görevi tamamla.';

  @override
  String get alignSuggestFixPhysical => 'Fiziksel rutinini toparla.';

  @override
  String get alignSuggestControlSpending => 'Harcamanı kontrol et.';

  @override
  String get alignSuggestLogGoals =>
      'Uzun vadeli hedeflerin için bir şey kaydet.';

  @override
  String get alignSuggestImproveSleep => 'Uyku kaliteni yükselt.';

  @override
  String get alignSuggestSolidDiscipline => 'Bugün disiplinin sağlam.';

  @override
  String get backupTitle => 'Yedekle ve Geri Yükle';

  @override
  String get backupLoadingTitle => 'Yükleniyor';

  @override
  String get backupLoadingMessage => 'Yedekleme araçları hazırlanıyor...';

  @override
  String get backupToolsUnavailable => 'Yedekleme araçları kullanılamıyor';

  @override
  String get backupSectionBackup => 'Yedekle';

  @override
  String get backupExportToFile => 'Yedeği dosyaya aktar';

  @override
  String backupExportedTo(String path) {
    return 'Şuraya aktarıldı: $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Son aktarım: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Aktarım zamanı: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Geri Yükle';

  @override
  String get backupRestoreMode => 'Geri yükleme modu';

  @override
  String get backupModeReplace => 'Değiştir';

  @override
  String get backupModeMerge => 'Birleştir';

  @override
  String get backupMergeComingSoon => 'Birleştirme yakında geliyor.';

  @override
  String get backupFilePickerUnsupported => 'Dosya seçici henüz desteklenmiyor';

  @override
  String get backupChooseFile => 'Yedek dosyası seç';

  @override
  String get backupPasteFilePath => 'Dosya yolunu yapıştır';

  @override
  String get backupLoadPreview => 'Önizlemeyi yükle';

  @override
  String get backupReplaceWarning =>
      'Değiştirme yerel verilerin üzerine yazar.';

  @override
  String get backupRestoreButton => 'Yedeği geri yükle';

  @override
  String get backupPreviewTitle => 'Önizleme';

  @override
  String backupPreviewSchema(String version) {
    return 'Şema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Aktarım zamanı: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Kategoriler: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Kayıtlar: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planlar: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Notlar: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Atlanan geçersiz: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Yedek geri yüklensin mi?';

  @override
  String get backupRestoreDialogBody =>
      'Bu işlem yerel verileri değiştirir. Güvenli bir yedeğinizin olduğundan emin olun.';

  @override
  String get backupCancel => 'İptal';

  @override
  String get backupRestoreConfirm => 'Geri Yükle';

  @override
  String get backupRestoreCompleted => 'Geri yükleme tamamlandı';

  @override
  String get privacyTitle => 'Gizlilik ve Veriler';

  @override
  String get privacyYourDataTitle => 'Verileriniz';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS verilerinizi öncelikli olarak cihazınızda saklar.';

  @override
  String get privacyYourDataBody2 =>
      'Kayıtlar, kategoriler, planlar ve notlar uygulama deposu kullanılarak yerel olarak saklanır.';

  @override
  String get privacyYourDataBody3 =>
      'Hiçbir veri satılmaz veya üçüncü taraflarla paylaşılmaz.';

  @override
  String get privacySyncTitle => 'Senkronizasyon (İsteğe Bağlı)';

  @override
  String get privacySyncBody1 =>
      'Senkronizasyonu etkinleştirirseniz, cihazlarınızı eşitli tutmak için verileriniz bulut hesabınıza kopyalanır.';

  @override
  String get privacySyncBody2 =>
      'Senkronizasyon çakışmaları, veri kaybını önlemek için güvenli bir şekilde çözülür.';

  @override
  String get privacySyncBody3 =>
      'LifeOS\'u senkronizasyonu etkinleştirmeden de kullanabilirsiniz.';

  @override
  String get privacyBackupTitle => 'Yedekleme ve Dışa Aktarma';

  @override
  String get privacyBackupBody1 =>
      'Verilerinizi istediğiniz zaman dışa aktarabilirsiniz.';

  @override
  String get privacyBackupBody2 =>
      'Yedek dosyaları yerel olarak saklanır ve tamamen sizin kontrolünüzdedir.';

  @override
  String get privacyBackupBody3 =>
      'Dışa aktarılan dosyalar hassas bilgiler içerebilir.';

  @override
  String get privacyLogsTitle => 'Günlükler ve Tanılama';

  @override
  String get privacyLogsBody1 =>
      'LifeOS, sorunları tanılamaya yardımcı olmak için cihazınızda teknik günlükler tutar.';

  @override
  String get privacyLogsBody2 =>
      'Günlükler, hata ayıklama için gerekmedikçe kişisel içerik içermez.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Tanılama günlükleri';

  @override
  String get privacyVerbosityQuiet => 'Sessiz';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Ayrıntılı';

  @override
  String get privacyVerbosityHelp =>
      'Sessiz yalnızca uyarıları ve hataları günlüğe kaydeder. Ayrıntılı, destek için daha fazla ayrıntı ekler.';

  @override
  String get privacyControlTitle => 'Kontrol Sizde';

  @override
  String get privacyControlBody1 =>
      'Verileri istediğiniz zaman silin veya arşivleyin';

  @override
  String get privacyControlBody2 =>
      'Verilerinizi dışa aktarın veya geri yükleyin';

  @override
  String get privacyControlBody3 => 'Senkronizasyonu devre dışı bırakın';

  @override
  String get privacyControlBody4 => 'Günlükleri temizleyin';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get privacyPolicyButton => 'Gizlilik Politikasını Görüntüle';

  @override
  String get healthConnectAppleHealthDescription =>
      'Otomatik veri senkronizasyonu için Apple Health\'e bağlanın';

  @override
  String get healthConnectHealthConnectDescription =>
      'Otomatik veri senkronizasyonu için Google Health Connect\'e bağlanın';

  @override
  String healthConnectLastSync(String time) {
    return 'Son senkronizasyon: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Veri İzinleri';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '$metric için izin reddedildi';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'Veri Çakışması Çözümü';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Aynı metrik için hem manuel hem otomatik veri bulunduğunda:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Otomatiği tercih et (varsayılan)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Giyilebilir cihaz/API verisini kullanır. Manuel girişler referans olarak saklanır.';

  @override
  String get healthConnectPreferManualLabel => 'Manueli tercih et';

  @override
  String get healthConnectPreferManualDescription =>
      'İkisi de varken manuel girişler otomatik veriyi geçersiz kılar.';

  @override
  String get healthConnectPrivacyNote =>
      'Sağlık verileriniz cihazınızda yerel olarak saklanır ve herhangi bir bulut senkronizasyonundan önce şifrelenir. Sağlık verilerinizi asla üçüncü taraflarla paylaşmayız.';

  @override
  String get healthConnectMetricSteps => 'Adımlar';

  @override
  String get healthConnectMetricWorkouts => 'Antrenmanlar';

  @override
  String get healthConnectMetricActiveMinutes => 'Aktif Dakikalar';

  @override
  String get healthConnectMetricSleepDuration => 'Uyku Süresi';

  @override
  String get healthConnectMetricSleepStages => 'Uyku Evreleri';

  @override
  String get healthConnectMetricRestingHeartRate => 'Dinlenme Kalp Atışı';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Kan Basıncı';

  @override
  String get quickAddTitle => 'Hızlı Ekle';

  @override
  String quickAddDateLabel(String date) {
    return 'Tarih: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Sabitlenmiş kategori yok';

  @override
  String get quickAddEmptyMessage =>
      'Hızlı Ekle\'yi kullanmak için kategori sabitleyin.';

  @override
  String get quickAddAddAllFilled => 'Doldurulanları Ekle';

  @override
  String get quickAddNothingToAdd => 'Eklenecek bir şey yok';

  @override
  String quickAddAddedEntries(int count) {
    return '$count kayıt eklendi';
  }

  @override
  String get quickAddInvalidNumber => 'Geçersiz sayı';

  @override
  String get quickAddNoteTooltip => 'Not';

  @override
  String get quickAddDone => 'Tamamlandı';

  @override
  String get quickAddTextLabel => 'Metin';

  @override
  String get quickAddValueLabel => 'Değer';

  @override
  String get quickAddNoteLabel => 'Not';

  @override
  String quickAddAddedSingle(String title) {
    return 'Eklendi: $title';
  }

  @override
  String get quickAddAddButton => 'Ekle';

  @override
  String get quickAddUndo => 'GERİ AL';

  @override
  String get quickAddUndone => 'Geri alındı';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Daha fazla çalışma logladıkça mentorun bu verilere dayalı kişisel öneriler sunmaya başlar.';

  @override
  String get healthScoreEmptyMessage =>
      'Hazırlık skorun gerçek sağlık verinle hesaplanır. Apple Health bağla ya da uyku/aktivite/HRV logla — skorun burada oluşur.';

  @override
  String get healthScoreEmptyCta => 'Sağlık verisi bağla';

  @override
  String get financeDeleteConfirmTitle => 'Sil?';

  @override
  String get financeDeleteConfirmBody =>
      'Bu kalemi silmek istediğine emin misin? Geri alınamaz.';

  @override
  String get financeDeleteCancel => 'Vazgeç';

  @override
  String get financeDeleteConfirm => 'Sil';

  @override
  String get healthStressHistoryEmpty => 'Henüz stres kaydı yok';

  @override
  String get healthTrainingEmpty =>
      'Henüz antrenman programı yok. İlkini ekleyerek başla.';

  @override
  String get healthTrainingNewProgram => 'Yeni program';

  @override
  String get healthTrainingEditProgram => 'Programı düzenle';

  @override
  String get healthTrainingProgramName => 'Program adı';

  @override
  String get healthTrainingTypeStrength => 'Kuvvet';

  @override
  String get healthTrainingTypeCardio => 'Kardiyo';

  @override
  String get healthTrainingTypeStretch => 'Esneme';

  @override
  String get healthTrainingTypeSport => 'Spor';

  @override
  String get healthTrainingWeeklyFrequency => 'Haftalık sıklık';

  @override
  String get healthTrainingDurationMin => 'Süre (dk)';

  @override
  String get healthTrainingIntensityLow => 'Düşük';

  @override
  String get healthTrainingIntensityModerate => 'Orta';

  @override
  String get healthTrainingIntensityHigh => 'Yüksek';

  @override
  String get healthTrainingNotes => 'Notlar';

  @override
  String get healthTrainingActive => 'Aktif';

  @override
  String get healthTrainingCancel => 'İptal';

  @override
  String get healthTrainingSave => 'Kaydet';

  @override
  String get healthTrainingUnnamed => 'İsimsiz';

  @override
  String get healthTrainingPerWeekShort => 'x/hafta';

  @override
  String get healthTrainingMinutesShort => 'dk';

  @override
  String get healthNutritionEmpty =>
      'Henüz beslenme planı yok. İlkini ekleyerek başla.';

  @override
  String get healthNutritionAddPlan => 'Plan ekle';

  @override
  String get healthNutritionNewPlan => 'Yeni plan';

  @override
  String get healthNutritionEditPlan => 'Planı düzenle';

  @override
  String get healthNutritionPlanName => 'Plan adı';

  @override
  String get healthNutritionTypeDaily => 'Günlük';

  @override
  String get healthNutritionTypeWeekly => 'Haftalık';

  @override
  String get healthNutritionTargetCalories => 'Hedef kalori';

  @override
  String get healthNutritionProteinG => 'Protein (g)';

  @override
  String get healthNutritionCarbsG => 'Karbonhidrat (g)';

  @override
  String get healthNutritionFatsG => 'Yağ (g)';

  @override
  String get healthNutritionMealsPerDay => 'Günlük öğün';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count öğün';
  }

  @override
  String get healthNutritionNotes => 'Notlar';

  @override
  String get healthNutritionActive => 'Aktif';

  @override
  String get healthNutritionCancel => 'İptal';

  @override
  String get healthNutritionSave => 'Kaydet';

  @override
  String get healthNutritionUnnamed => 'İsimsiz';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Henüz ilaç veya takviye yok. İlkini ekleyerek başla.';

  @override
  String get healthMedsAddItem => 'İlaç / takviye ekle';

  @override
  String get healthMedsNewItem => 'Yeni öğe';

  @override
  String get healthMedsEditItem => 'Öğeyi düzenle';

  @override
  String get healthMedsName => 'Ad';

  @override
  String get healthMedsTypeMedication => 'İlaç';

  @override
  String get healthMedsTypeSupplement => 'Takviye';

  @override
  String get healthMedsDose => 'Doz';

  @override
  String get healthMedsFrequencyDaily => 'Günlük';

  @override
  String get healthMedsFrequencyWeekly => 'Haftalık';

  @override
  String get healthMedsNotes => 'Notlar';

  @override
  String get healthMedsActive => 'Aktif';

  @override
  String get healthMedsCancel => 'İptal';

  @override
  String get healthMedsSave => 'Kaydet';

  @override
  String get healthMedsUnnamed => 'İsimsiz';

  @override
  String get healthRoutineEmpty => 'Henüz rutin yok. İlkini ekleyerek başla.';

  @override
  String get healthRoutineAddRoutine => 'Rutin ekle';

  @override
  String get healthRoutineNewRoutine => 'Yeni rutin';

  @override
  String get healthRoutineEditRoutine => 'Rutini düzenle';

  @override
  String get healthRoutineName => 'Rutin adı';

  @override
  String get healthRoutineTypeDaily => 'Günlük';

  @override
  String get healthRoutineTypeWeekly => 'Haftalık';

  @override
  String get healthRoutineCategoryHealth => 'Sağlık';

  @override
  String get healthRoutineCategoryMindset => 'Zihniyet';

  @override
  String get healthRoutineCategoryMobility => 'Mobilite';

  @override
  String get healthRoutineCategoryRecovery => 'Toparlanma';

  @override
  String get healthRoutineNotes => 'Notlar';

  @override
  String get healthRoutineReminder => 'Hatırlatıcı';

  @override
  String get healthRoutineActive => 'Aktif';

  @override
  String get healthRoutineCancel => 'İptal';

  @override
  String get healthRoutineSave => 'Kaydet';

  @override
  String get healthRoutineUnnamed => 'İsimsiz';

  @override
  String get healthRecoveryScreenTitle => 'Toparlanma Merkezi';

  @override
  String get healthRecoveryLogTooltip => 'Uyku verisi gir';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Uyku puanlaması AASM önerilerine dayanır. HRV ve Dinlenme Kalp Atışı evrensel eşikler yerine kişisel referans eğilimlerini kullanır.';

  @override
  String get healthRecoveryEmpty =>
      'Henüz toparlanma verisi yok. Toparlanma içgörülerini görmek için uyku, HRV veya kalp atışı verisi kaydet.';

  @override
  String get healthRecoveryEmptyCta => 'Uyku verisi gir';

  @override
  String get healthRecoverySleepError => 'Uyku verisi yüklenemedi';

  @override
  String get healthRecoverySleepDurationTitle => 'Uyku Süresi';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7 günlük ort.: ${hours}sa';
  }

  @override
  String get healthRecoveryMeetsAasm => 'AASM\'yi karşılıyor';

  @override
  String get healthRecoveryBelowAasm => 'AASM altında (7sa+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Uyku Borcu (7 gün)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'AASM hedefinin $hours saat altında';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) Referansı';

  @override
  String get healthRecoveryHrvNote =>
      'Kişisel 21 günlük referans. Evrensel eşik uygulanmaz.';

  @override
  String get healthRecoveryRhrTitle => 'Dinlenme Kalp Atışı Referansı';

  @override
  String get healthRecoveryRhrNote =>
      'Kişisel referansın üzerindeki yüksek dinlenme kalp atışı eksik toparlanmaya işaret edebilir.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Şu an: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Referans: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Hazırlık Puanı';

  @override
  String get healthStressScreenTitle => 'Stres & Zihin';

  @override
  String get healthStressLogTooltip => 'Stres verisi gir';

  @override
  String get healthStressPss10Title => 'PSS-10 Stres Değerlendirmesi';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Son Puan: $score/40';
  }

  @override
  String get healthStressPss10InterpretLow => 'Düşük algılanan stres';

  @override
  String get healthStressPss10InterpretModerate => 'Orta algılanan stres';

  @override
  String get healthStressPss10InterpretHigh => 'Yüksek algılanan stres';

  @override
  String healthStressPss10Completed(String date) {
    return 'Tamamlandı: $date';
  }

  @override
  String get healthStressPss10NotTaken =>
      'Henüz PSS-10 değerlendirmesi yapılmadı. Doğru stres puanlaması için tamamlayın.';

  @override
  String get healthStressPss10Retake => 'PSS-10\'u Tekrar Yap';

  @override
  String get healthStressPss10Take => 'PSS-10\'u Yap';

  @override
  String get healthStressPss10Citation =>
      'PSS-10: Doğrulanmış 10 maddelik algılanan stres ölçeği (Cohen ve diğ., 1983)';

  @override
  String get healthStressDailyLogTitle => 'Günlük Stres Kaydı';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Bu hafta: $count kayıt, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Hızlı günlük giriş (0-10). PSS-10 yoksa kullanılır.';

  @override
  String get healthStressLogToday => 'Bugünkü Stresi Kaydet';

  @override
  String get healthStressBreathworkTitle => 'Nefes Çalışması & Meditasyon';

  @override
  String healthStressBreathworkSessions(int count) {
    return 'Bu hafta $count seans';
  }

  @override
  String get healthStressBreathworkNote =>
      'Davranışsal değiştirici: stres puanına en fazla +5 ekler (üst sınır)';

  @override
  String get healthStressMoodTitle => 'Ruh Hali & Bilişsel';

  @override
  String get healthStressMoodEmpty =>
      'Bu dönemde ruh hali kaydı yok. Ruh halini Bugün ekranından kaydet.';

  @override
  String get healthStressMoodSummaryTitle => 'Ruh Hali Özeti';

  @override
  String healthStressMoodCount(int count) {
    return 'Bu dönemde $count ruh hali kaydı';
  }

  @override
  String get healthStressCorrelationTitle => 'Korelasyon İçgörüleri';

  @override
  String get healthStressCorrelationEmpty =>
      'Yeterli veri olduğunda Stres / Uyku / HRV korelasyonları burada görünecek.';

  @override
  String get healthStressCorrelationNote =>
      'Korelasyon nedensellik anlamına gelmez. Bunlar yalnızca gözlemsel örüntülerdir.';

  @override
  String get healthPss10ResultTitle => 'PSS-10 Puanın';

  @override
  String get healthPss10InterpretLow => 'Düşük algılanan stres';

  @override
  String get healthPss10InterpretModerate => 'Orta algılanan stres';

  @override
  String get healthPss10InterpretHigh => 'Yüksek algılanan stres';

  @override
  String get healthPss10ResultDisclaimer =>
      'Bu puan geçen aydaki algılanan stresini yansıtır. Klinik bir tanı değildir. Belirgin stres yaşıyorsan bir sağlık uzmanına başvurmayı düşün.';

  @override
  String get healthPss10Done => 'Tamam';

  @override
  String get healthPss10Reference =>
      'Kaynak: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10Heading => 'Algılanan Stres Ölçeği (PSS-10)';

  @override
  String get healthPss10Instructions =>
      'Her soru için, son bir ayda ne sıklıkla belirli bir şekilde hissettiğini veya düşündüğünü seç.';

  @override
  String get healthPss10ReverseScored => '(ters puanlanır)';

  @override
  String get healthPss10Submit => 'Gönder';

  @override
  String healthPss10AnsweredCount(int count) {
    return '$count/10 Yanıtlandı';
  }

  @override
  String get healthPss10OptionNever => 'Hiçbir zaman';

  @override
  String get healthPss10OptionAlmostNever => 'Neredeyse hiç';

  @override
  String get healthPss10OptionSometimes => 'Bazen';

  @override
  String get healthPss10OptionFairlyOften => 'Oldukça sık';

  @override
  String get healthPss10OptionVeryOften => 'Çok sık';

  @override
  String get healthPss10Question1 =>
      'Son bir ayda, beklenmedik bir olay yüzünden ne sıklıkla üzüldün?';

  @override
  String get healthPss10Question2 =>
      'Son bir ayda, hayatındaki önemli şeyleri kontrol edemediğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question3 =>
      'Son bir ayda, ne sıklıkla gergin ve stresli hissettin?';

  @override
  String get healthPss10Question4 =>
      'Son bir ayda, kişisel sorunlarınla başa çıkma yeteneğine ne sıklıkla güvendin?';

  @override
  String get healthPss10Question5 =>
      'Son bir ayda, işlerin yolunda gittiğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question6 =>
      'Son bir ayda, yapman gereken her şeyle başa çıkamadığını ne sıklıkla fark ettin?';

  @override
  String get healthPss10Question7 =>
      'Son bir ayda, hayatındaki sinirlilikleri ne sıklıkla kontrol edebildin?';

  @override
  String get healthPss10Question8 =>
      'Son bir ayda, işlerin üstesinden geldiğini ne sıklıkla hissettin?';

  @override
  String get healthPss10Question9 =>
      'Son bir ayda, kontrolün dışındaki şeyler yüzünden ne sıklıkla öfkelendin?';

  @override
  String get healthPss10Question10 =>
      'Son bir ayda, zorlukların üstesinden gelemeyeceğin kadar biriktiğini ne sıklıkla hissettin?';

  @override
  String get healthTimelineMilestonesHeading => 'Sağlık Kilometre Taşları';

  @override
  String get healthTimelineEmpty =>
      'Henüz kilometre taşı yok. Sağlık zaman çizelgeni oluşturmak için takibe devam et.';

  @override
  String get healthTimelineLoadError => 'Zaman çizelgesi yüklenemedi';

  @override
  String get healthTimelinePreventiveTitle => 'Önleyici Taramalar';

  @override
  String get healthTimelineDueOverdue => 'Zamanı Gelen / Gecikmiş';

  @override
  String get healthTimelineUpcoming => 'Yaklaşan';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Genel sağlık farkındalığı hatırlatmaları. Kişiselleştirilmiş öneriler için sağlık uzmanına danış.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Korelasyon Matrisi';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analiz için en az birkaç hafta veri gerekir';

  @override
  String get healthAnalyticsPerformanceTitle => 'Performans Analizi';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Performans sorunu tespit edilmedi';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Eksiklik Tespiti';

  @override
  String get healthAnalyticsNoDeficiencies => 'Eksiklik tespit edilmedi';

  @override
  String get healthAnalyticsInjuryTitle => 'Sakatlanma Tahmini';

  @override
  String get healthAnalyticsLoadError => 'Veriler yüklenemedi';

  @override
  String get healthFitnessLoadError => 'Veriler yüklenemedi';

  @override
  String get educationAnalyticsEmpty =>
      'Henüz çalışma kaydın yok. Ders ve oturum ekledikçe analizlerin burada belirir.';

  @override
  String get educationAnalyticsNoSubjects => 'Bu aralıkta kayıtlı çalışma yok.';

  @override
  String get educationAnalyticsError => 'Analizler yüklenemedi.';

  @override
  String get educationAnalyticsUnitHours => 'sa';

  @override
  String get educationAnalyticsUnitDays => 'gün';

  @override
  String get trackersTitle => 'İzleyiciler';

  @override
  String get trackersAddTooltip => 'İzleyici ekle';

  @override
  String get trackersSegmentActive => 'Etkin';

  @override
  String get trackersSegmentArchived => 'Arşivlenmiş';

  @override
  String get trackersEmptyActive => 'Henüz izleyici yok.';

  @override
  String get trackersEmptyArchived => 'Arşivlenmiş izleyici yok.';

  @override
  String get trackersMenuEdit => 'Düzenle';

  @override
  String get trackersMenuPin => 'Sabitle';

  @override
  String get trackersMenuUnpin => 'Sabitlemeyi kaldır';

  @override
  String get trackersMenuMoveUp => 'Sabitleneni yukarı taşı';

  @override
  String get trackersMenuMoveDown => 'Sabitleneni aşağı taşı';

  @override
  String get trackersMenuArchive => 'Arşivle';

  @override
  String get trackersMenuUnarchive => 'Arşivden çıkar';

  @override
  String get trackersMaxPinned => 'En fazla 6 sabitlenebilir';

  @override
  String get trackersInvalidTarget => 'Geçersiz hedef değeri';

  @override
  String get trackersSheetNewTitle => 'Yeni İzleyici';

  @override
  String get trackersSheetEditTitle => 'İzleyiciyi Düzenle';

  @override
  String get trackersFieldTitle => 'Başlık';

  @override
  String get trackersFieldValueType => 'Değer türü';

  @override
  String get trackersFieldUnit => 'Birim (isteğe bağlı)';

  @override
  String get trackersFieldEnableTarget => 'Hedefi etkinleştir';

  @override
  String get trackersFieldTargetValue => 'Hedef değeri';

  @override
  String get trackersFieldTargetDirection => 'Hedef yönü';

  @override
  String get trackersFieldAggregation => 'Toplama';

  @override
  String get trackersFieldScaleMin => 'Ölçek min';

  @override
  String get trackersFieldScaleMax => 'Ölçek maks';

  @override
  String get trackersFieldIcon => 'Simge';

  @override
  String get trackersFieldColor => 'Renk';

  @override
  String get trackersDirectionAtLeast => 'En az';

  @override
  String get trackersDirectionAtMost => 'En fazla';

  @override
  String get trackersDirectionExact => 'Tam olarak';

  @override
  String get trackersAggregationSum => 'Toplam';

  @override
  String get trackersAggregationAverage => 'Ortalama';

  @override
  String get trackersAggregationLast => 'Son';

  @override
  String get trackersButtonCancel => 'İptal';

  @override
  String get trackersButtonSave => 'Kaydet';

  @override
  String get trackersTypeBoolean => 'Evet/Hayır';

  @override
  String get trackersTypeText => 'Metin';

  @override
  String get trackersTypeScale => 'Ölçek';

  @override
  String get trackersTypeNumeric => 'Sayısal';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Sayısal ($unit)';
  }

  @override
  String get trackersIconFitness => 'Fitness';

  @override
  String get trackersIconFood => 'Yemek';

  @override
  String get trackersIconMoney => 'Para';

  @override
  String get trackersIconRead => 'Okuma';

  @override
  String get trackersIconMood => 'Ruh hâli';

  @override
  String get trackersIconWater => 'Su';

  @override
  String get trackersIconSleep => 'Uyku';

  @override
  String get trackersIconCheck => 'Onay';

  @override
  String get trackersColorDefault => 'Varsayılan';

  @override
  String get trackersColorBlue => 'Mavi';

  @override
  String get trackersColorGreen => 'Yeşil';

  @override
  String get trackersColorOrange => 'Turuncu';

  @override
  String get trackersColorPurple => 'Mor';

  @override
  String get trackersColorPink => 'Pembe';

  @override
  String get trackerDetailTitle => 'İzleyici';

  @override
  String get trackerDetailNotFound => 'İzleyici bulunamadı';

  @override
  String get trackerDetailAddEntryTooltip => 'Kayıt ekle';

  @override
  String get trackerDetailEmptyEntries => 'Henüz kayıt yok.';

  @override
  String get trackerDetailMenuEdit => 'Düzenle';

  @override
  String get trackerDetailMenuDelete => 'Sil';

  @override
  String get trackerDetailDeleteDialogTitle => 'Kayıt silinsin mi?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Bu, kaydı izleyicinizden kaldıracak.';

  @override
  String get trackerDetailButtonCancel => 'İptal';

  @override
  String get trackerDetailButtonDelete => 'Sil';

  @override
  String get trackerDetailButtonSave => 'Kaydet';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Yeni Kayıt';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Kaydı Düzenle';

  @override
  String get trackerDetailPickDate => 'Tarih seç';

  @override
  String get trackerDetailPickTime => 'Saat seç';

  @override
  String get trackerDetailEntryDone => 'Tamamlandı';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Değer ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Metin';

  @override
  String get trackerDetailEntryFieldValue => 'Değer';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Değer ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Not (isteğe bağlı)';

  @override
  String get trackerDetailValueDone => 'Tamamlandı';

  @override
  String get trackerDetailValueNotDone => 'Tamamlanmadı';

  @override
  String get trackerDetailValueText => 'Metin';

  @override
  String get trackerDetailTypeBoolean => 'Evet/Hayır';

  @override
  String get trackerDetailTypeText => 'Metin';

  @override
  String get trackerDetailTypeScale => 'Ölçek';

  @override
  String get trackerDetailTypeNumeric => 'Sayısal';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Sayısal ($unit)';
  }

  @override
  String get archiveTitle => 'Arşiv Merkezi';

  @override
  String get archiveActionCancel => 'İptal';

  @override
  String get archiveActionSelect => 'Seç';

  @override
  String get archiveSearchLabel => 'Arşivlenmiş kategorilerde ara';

  @override
  String get archiveEmptyTitle => 'Arşivlenmiş kategori yok';

  @override
  String get archiveEmptyMessage => 'Arşivlenmiş kategoriler burada görünecek.';

  @override
  String archiveArchivedOn(String date) {
    return 'Arşivlenme: $date';
  }

  @override
  String get archiveMenuUnarchive => 'Arşivden çıkar';

  @override
  String get archiveMenuDeletePermanently => 'Kalıcı Olarak Sil';

  @override
  String archiveSelectedCount(int count) {
    return 'Seçili: $count';
  }

  @override
  String get archiveBulkDelete => 'Sil';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Arşivden çıkar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '\"$title\" arşivden çıkarılsın mı?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Seçili kategoriler arşivden çıkarılsın mı?';

  @override
  String get archiveDialogCancel => 'İptal';

  @override
  String get archiveDialogUnarchive => 'Arşivden çıkar';

  @override
  String get archiveDialogDeletePermanently => 'Kalıcı Olarak Sil';

  @override
  String archiveDeleteOneTitle(String title) {
    return '\"$title\" kalıcı olarak silinsin mi?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Bu işlem geri alınamaz. Bu izleyiciye ait tüm kayıtlar kalıcı olarak silinecek.';

  @override
  String archiveDeleteManyTitle(int count) {
    return '$count kategori kalıcı olarak silinsin mi?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Bu işlem geri alınamaz. Bu izleyicilere ait tüm kayıtlar kalıcı olarak silinecek.';

  @override
  String get archiveSnackRestored => 'Geri yüklendi';

  @override
  String get archiveSnackDeleted => 'Kalıcı olarak silindi';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count kategori kalıcı olarak silindi';
  }

  @override
  String get archiveDateToday => 'bugün';

  @override
  String get archiveDateYesterday => 'dün';

  @override
  String archiveDateDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$day.$month.$year';
  }

  @override
  String get exportTitle => 'Dışa Aktar';

  @override
  String get exportSectionFormat => 'Biçim';

  @override
  String get exportSectionCategory => 'Kategori';

  @override
  String get exportSectionDateRange => 'Tarih aralığı';

  @override
  String get exportSectionPreview => 'Önizleme';

  @override
  String get exportAllCategories => 'Tüm kategoriler';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (arşivlenmiş)';
  }

  @override
  String get exportFieldCategory => 'Kategori';

  @override
  String get exportIncludeArchived => 'Arşivlenmiş kategorileri dahil et';

  @override
  String get exportRangeCustom => 'Özel';

  @override
  String exportPreviewWillExport(int count) {
    return 'Dışa aktarılacak: $count kayıt';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Atlanan geçersiz: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Aralık: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Kategori: $label';
  }

  @override
  String get exportButtonExport => 'Dosyaya aktar';

  @override
  String get exportButtonExporting => 'Dışa aktarılıyor...';

  @override
  String get exportLastPathTitle => 'Son dışa aktarma yolu';

  @override
  String get exportCopyPath => 'Yolu kopyala';

  @override
  String get exportSnackPathCopied => 'Yol kopyalandı';

  @override
  String get exportErrorTitle => 'Dışa aktarma başarısız';

  @override
  String get exportSnackFailed => 'Dışa aktarma başarısız';

  @override
  String get exportSnackDone => 'Dışa aktarıldı';

  @override
  String get searchTitle => 'Ara';

  @override
  String searchTabEntries(int count) {
    return 'Kayıtlar ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Kategoriler ($count)';
  }

  @override
  String get searchLoadingTitle => 'Yükleniyor';

  @override
  String get searchLoadingMessage => 'Arama hazırlanıyor…';

  @override
  String get searchTypeToSearchTitle => 'Aramak için yazın';

  @override
  String get searchEntriesHint =>
      'Kayıtları not, değer veya kategoriye göre arayın.';

  @override
  String get searchCategoriesHint => 'Kategorileri başlığa göre arayın.';

  @override
  String get searchNoResultsTitle => 'Sonuç yok';

  @override
  String get searchNoResultsMessage => 'Başka bir arama deneyin.';

  @override
  String searchShowingLatest(int count) {
    return 'En son $count gösteriliyor (daha fazlası için daraltın)';
  }

  @override
  String get searchFieldLabel => 'Ara';

  @override
  String get searchFilterAll => 'Tümü';

  @override
  String get searchFilterCustom => 'Özel';

  @override
  String get searchIncludeArchived => 'Arşivlenenleri dahil et';

  @override
  String get searchFieldCategory => 'Kategori';

  @override
  String get searchAllCategories => 'Tüm kategoriler';

  @override
  String get searchCategoryArchived => 'Arşivlenmiş';

  @override
  String get searchCategoryActive => 'Etkin';

  @override
  String get searchErrorTitle => 'Arama yüklenemedi';

  @override
  String get healthLogsTitle => 'Sağlık Günlükleri';

  @override
  String get healthLogsLoadingTitle => 'Günlükler yükleniyor';

  @override
  String get healthLogsLoadingMessage => 'Son sağlık günlükleri getiriliyor...';

  @override
  String get healthLogsErrorTitle => 'Günlükler yüklenemedi';

  @override
  String get healthLogsRetry => 'Yeniden dene';

  @override
  String get healthLogsFilterAll => 'Tümü';

  @override
  String get healthLogsFilterError => 'Hata';

  @override
  String get healthLogsFilterWarn => 'Uyarı';

  @override
  String get healthLogsFilterInfo => 'Bilgi';

  @override
  String get healthLogsCopy => 'Kopyala';

  @override
  String get healthLogsExport => 'Dışa aktar';

  @override
  String get healthLogsClear => 'Temizle';

  @override
  String healthLogsShowingLatest(int count) {
    return 'En son $count gösteriliyor';
  }

  @override
  String get healthLogsEmptyTitle => 'Henüz günlük yok';

  @override
  String get healthLogsEmptyMessage => 'Sağlık günlükleri burada görünecek.';

  @override
  String get healthLogsEmptyFilterTitle => 'Bu filtre için günlük yok';

  @override
  String get healthLogsEmptyFilterMessage => 'Başka bir filtre deneyin.';

  @override
  String get healthLogsSnackCopied => 'Kopyalandı';

  @override
  String get healthLogsExportUnsupported => 'Dışa aktarma henüz desteklenmiyor';

  @override
  String healthLogsExportedTo(String path) {
    return 'Şuraya aktarıldı: $path';
  }

  @override
  String get healthLogsExportFailed => 'Dışa aktarma başarısız';

  @override
  String get healthLogsClearDialogTitle =>
      'Tüm sağlık günlükleri temizlensin mi?';

  @override
  String get healthLogsClearDialogBody =>
      'Bu, tüm günlükleri kalıcı olarak kaldıracak.';

  @override
  String get healthLogsDialogCancel => 'İptal';

  @override
  String get healthLogsDialogClear => 'Temizle';

  @override
  String get healthLogsSnackCleared => 'Günlükler temizlendi';

  @override
  String get calendarTitle => 'Arşiv';

  @override
  String get calendarEmptyDay => 'Bu gün için kayıt yok.';

  @override
  String get calendarUnknownLabel => 'Bilinmeyen';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Aylık • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Önceki';

  @override
  String get monthlyNextTooltip => 'Sonraki';

  @override
  String monthlyBestStreak(int count) {
    return 'En iyi seri: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Pzt';

  @override
  String get monthlyWeekdayTue => 'Sal';

  @override
  String get monthlyWeekdayWed => 'Çar';

  @override
  String get monthlyWeekdayThu => 'Per';

  @override
  String get monthlyWeekdayFri => 'Cum';

  @override
  String get monthlyWeekdaySat => 'Cmt';

  @override
  String get monthlyWeekdaySun => 'Paz';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Yapıldı: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    return '$count belirteç';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String templatesMetaHours(int hours) {
    return '$hours saat';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    return '$weeks hafta';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    return '$days gün / hafta';
  }

  @override
  String get templatesMetaFastCycle => 'Hızlı döngü';

  @override
  String get templatesMetaSustainable => 'Sürdürülebilir';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g karb';

  @override
  String get templatesMetaMinuteRange => '45-60 dk';

  @override
  String get templatesMetaDaily => 'Günlük';

  @override
  String get templatesDomainBloodwork => 'Kan';

  @override
  String get templatesDomainBreathing => 'Nefes';

  @override
  String get templatesDomainRoutine => 'Rutin';

  @override
  String get templatesDomainDiet => 'Beslenme';

  @override
  String get templatesDomainWorkout => 'Antrenman';

  @override
  String get templatesDomainSleep => 'Uyku';

  @override
  String get templatesBreathingBoxTitle => 'Kutu nefes';

  @override
  String get templatesBreathingBoxTagline => 'Denge ve odaklanma';

  @override
  String get templatesBreathing478Title => '4-7-8 tekniği';

  @override
  String get templatesBreathing478Tagline => 'Uyku öncesi sakinleşme';

  @override
  String get templatesBreathingCoherentTitle => 'Tutarlı solunum';

  @override
  String get templatesBreathingCoherentTagline => 'Kalp atış hızı değişkenliği';

  @override
  String get templatesBreathingTriangleTitle => 'Üçgen nefes';

  @override
  String get templatesBreathingTriangleTagline => 'Basit başlangıç';

  @override
  String get templatesBreathingExtendedTitle => 'Uzatılmış nefes';

  @override
  String get templatesBreathingExtendedTagline => 'Parasempatik aktivasyon';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Enerji ve dayanıklılık';

  @override
  String get templatesRoutineMorningTitle => 'Sabah rutini';

  @override
  String get templatesRoutineMorningTagline => 'İdeal bir güne başlangıç';

  @override
  String get templatesRoutineEveningTitle => 'Akşam rutini';

  @override
  String get templatesRoutineEveningTagline => 'Dinlenme ve hazırlık';

  @override
  String get templatesRoutineDeepWorkTitle => 'Derin iş bloğu';

  @override
  String get templatesRoutineDeepWorkTagline => '90 dk odak seansı';

  @override
  String get templatesDietMediterraneanTitle => 'Akdeniz diyeti';

  @override
  String get templatesDietMediterraneanTagline => 'Dengeli uzun vade';

  @override
  String get templatesDietLowCarbTitle => 'Düşük karbonhidrat';

  @override
  String get templatesDietLowCarbTagline => 'Kan şekeri kontrolü';

  @override
  String get templatesDietFasting168Title => 'Aralıklı oruç 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Metabolik fleksibilite';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Klasik hipertrofi';

  @override
  String get templatesWorkoutFullBodyTitle => 'Tüm vücut';

  @override
  String get templatesWorkoutFullBodyTagline => 'Başlangıç düzeyi';

  @override
  String get templatesWorkoutZone2Title => 'Zone 2 kardiyo';

  @override
  String get templatesWorkoutZone2Tagline => 'Mitokondriyal kapasite';

  @override
  String get templatesSleepHygieneTitle => 'Uyku hijyeni protokolü';

  @override
  String get templatesSleepHygieneTagline => 'Sirkadiyen sıfırlama';

  @override
  String get templatesSleepBlueLightTitle => 'Mavi ışık diyeti';

  @override
  String get templatesSleepBlueLightTagline => 'Melatonin koruması';

  @override
  String get todayMoodTrendEmpty =>
      'Henüz ruh hali kaydın yok. Bugünü kaydederek başla.';

  @override
  String get todayMoodSaveError => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get todayMoodEmotionHappy => 'Mutlu';

  @override
  String get todayMoodEmotionPeaceful => 'Huzurlu';

  @override
  String get todayMoodEmotionMotivated => 'Motive';

  @override
  String get todayMoodEmotionWorried => 'Endişeli';

  @override
  String get todayMoodEmotionStressed => 'Stresli';

  @override
  String get todayMoodEmotionTired => 'Yorgun';

  @override
  String get todayMoodEmotionSad => 'Üzgün';

  @override
  String get todayMoodEmotionAngry => 'Sinirli';

  @override
  String get todayMoodEmotionFocused => 'Odaklı';

  @override
  String get todayMoodEmotionJoyful => 'Neşeli';

  @override
  String get todayMoodEmotionGrateful => 'Minnettar';

  @override
  String get todayMoodEmotionAnxious => 'Kaygılı';

  @override
  String get todayMoodTriggerWork => 'İş';

  @override
  String get todayMoodTriggerFamily => 'Aile';

  @override
  String get todayMoodTriggerHealth => 'Sağlık';

  @override
  String get todayMoodTriggerMoney => 'Para';

  @override
  String get todayMoodTriggerRelationship => 'İlişki';

  @override
  String get todayMoodTriggerSleep => 'Uyku';

  @override
  String get todayMoodTriggerOther => 'Diğer';

  @override
  String get lifeMeditationOutlineNote =>
      'Bu bir program taslağıdır — seanslar için yukarıdaki adımları kendi temponda uygula.';

  @override
  String get financePortfolioEmptyTitle => 'Henüz varlık eklemedin.';

  @override
  String get financePortfolioEmptyBody =>
      'Sahip olduğun varlıkların güncel değerini gir; net değerin ve dağılımın burada görünür.';

  @override
  String get financePortfolioAddAssetButton => 'Varlık ekle';

  @override
  String get financePortfolioFormAddTitle => 'Varlık ekle';

  @override
  String get financePortfolioFormEditTitle => 'Varlığı düzenle';

  @override
  String get financePortfolioFieldName => 'Varlık adı';

  @override
  String get financePortfolioFieldType => 'Tür (örn. nakit, altın, fon)';

  @override
  String get financePortfolioFieldValue => 'Güncel değer';

  @override
  String get financeFormSaveButton => 'Kaydet';

  @override
  String get financeFormDeleteButton => 'Sil';

  @override
  String get financeAssetTypeOther => 'diğer';

  @override
  String get financeBudgetEmptyTitle => 'Henüz bütçe eklemedin.';

  @override
  String get financeBudgetEmptyBody =>
      'Kategori başına aylık limit belirle; harcaman gerçek işlemlerden otomatik hesaplanır.';

  @override
  String get financeBudgetAddButton => 'Bütçe ekle';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total bütçe';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '%$percent tüketildi';
  }

  @override
  String get financeBudgetFormAddTitle => 'Bütçe ekle';

  @override
  String get financeBudgetFormEditTitle => 'Bütçeyi düzenle';

  @override
  String get financeBudgetFieldCategory => 'Kategori';

  @override
  String get financeBudgetFieldLimit => 'Aylık limit';

  @override
  String get financeGoalsEmptyTitle => 'Henüz hedef eklemedin.';

  @override
  String get financeGoalsEmptyBody =>
      'Bir tasarruf hedefi belirle; ilerlemeni ve tahmini bitişini takip edelim.';

  @override
  String get financeGoalsAddButton => 'Hedef ekle';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count aktif hedef · ortalama';
  }

  @override
  String get financeGoalsEtaCompleted => 'tamamlandı';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months ay · ayda $amount';
  }

  @override
  String get financeGoalsEtaNoContribution => 'aylık katkı belirlenmedi';

  @override
  String get financeGoalsFormAddTitle => 'Hedef ekle';

  @override
  String get financeGoalsFormEditTitle => 'Hedefi düzenle';

  @override
  String get financeGoalsFieldName => 'Hedef adı';

  @override
  String get financeGoalsFieldTarget => 'Hedef tutar';

  @override
  String get financeGoalsFieldCurrent => 'Mevcut tutar';

  @override
  String get financeGoalsFieldMonthly => 'Aylık katkı';

  @override
  String get financeSubsEmptyTitle => 'Henüz abonelik eklemedin.';

  @override
  String get financeSubsEmptyBody =>
      'Aktif aboneliklerini ekle; aylık toplam maliyetini tek yerde gör.';

  @override
  String get financeSubsAddSubscriptionButton => 'Abonelik ekle';

  @override
  String financeSubsActiveCount(int count) {
    return '$count aktif abonelik';
  }

  @override
  String get financeSubsPerMonth => '/ ay';

  @override
  String get financeSubsPerYear => '/ yıl';

  @override
  String get financeSubsFormAddTitle => 'Abonelik ekle';

  @override
  String get financeSubsFormEditTitle => 'Aboneliği düzenle';

  @override
  String get financeSubsFieldName => 'Ad';

  @override
  String get financeSubsFieldAmount => 'Tutar';

  @override
  String get financeSubsFieldCategory => 'Kategori (örn. eğlence)';

  @override
  String get financeSubsPeriodMonthly => 'Aylık';

  @override
  String get financeSubsPeriodYearly => 'Yıllık';

  @override
  String get diagnosticsTopBarLabel => 'Ayar · Tanılama';

  @override
  String get diagnosticsTitle => 'Tanılama';

  @override
  String get diagnosticsIntro =>
      'Bu dosya teknik bilgiyi ve son log\'ları içerir; sorun giderme için kullanılır.';

  @override
  String get diagnosticsGenerating => 'Üretiliyor...';

  @override
  String get diagnosticsGenerateExport => 'Oluştur ve Dışa Aktar';

  @override
  String get diagnosticsExportFailed => 'Dışa aktarma başarısız';

  @override
  String get diagnosticsExportSuccess => 'Tanılama dışa aktarıldı';

  @override
  String get diagnosticsLastGenerated => 'Son üretilen';

  @override
  String get diagnosticsCopyPath => 'Yolu kopyala';

  @override
  String get diagnosticsPathCopied => 'Yol kopyalandı';

  @override
  String get settingsHouseholdBackToSettings => 'Ayarlar';

  @override
  String get settingsHouseholdCodeCopiedSnack => 'Kod panoya kopyalandı';

  @override
  String get aiJournalTitle => 'Hızlı Giriş';

  @override
  String get aiJournalInstruction =>
      'Bugün ne yaptığını anlat, senin için kaydedeyim.';

  @override
  String get aiJournalHint =>
      'örn. \"45 dk antrenman yaptım, ~500 kalori tavuklu salata yedim, 2 L su içtim, 30 dk matematik çalıştım\"';

  @override
  String get aiJournalSubmitButton => 'Analiz Et ve Kaydet';

  @override
  String get aiJournalStatusAnalyzing => 'Analiz ediliyor…';

  @override
  String get aiJournalStatusApplying => 'Uygulanıyor…';

  @override
  String get aiJournalStatusCancelled => 'İptal edildi.';

  @override
  String aiJournalStatusApplied(int count) {
    return '$count işlem uygulandı';
  }

  @override
  String aiJournalStatusError(String error) {
    return 'Hata: $error';
  }

  @override
  String routinesBuilderSaveFailedSnack(String error) {
    return 'Kaydedilemedi: $error';
  }

  @override
  String get healthNoTrainingYet =>
      'Henüz antrenman kaydı yok. Egzersizini ekleyince burada görünecek.';

  @override
  String get healthNoBodyDataYet => 'Henüz vücut kompozisyonu verisi yok.';

  @override
  String get healthNoNutritionYet =>
      'Henüz beslenme kaydı yok. Öğünlerini ekleyince burada görünecek.';

  @override
  String get healthNoMealsLogged => 'Bugün için kayıtlı öğün yok.';

  @override
  String get healthBiologyTopBarLabel => 'Sağlık · Biyoloji';

  @override
  String get healthNoVitalsYet => 'Henüz vital ölçümü yok.';

  @override
  String get healthNoBloodPanelYet => 'Henüz kan paneli kaydı yok.';

  @override
  String get healthNoNutrientPanelYet => 'Henüz besin paneli kaydı yok.';

  @override
  String get healthSupplementStackTitle => 'Bugünün takviyeleri';

  @override
  String get archivedCatsTitle => 'Arşivlenmiş Kategoriler';

  @override
  String get archivedCatsEmptyTitle => 'Arşivlenmiş başlık yok';

  @override
  String get archivedCatsEmptyMessage =>
      'Burada görmek için bir kategoriyi arşivle.';

  @override
  String get archivedCatsErrorTitle => 'Arşivlenmiş kategoriler yüklenemedi';

  @override
  String get archivedCatsErrorMessage => 'Lütfen tekrar dene.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Birim: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Arşivden çıkar';

  @override
  String get archivedCatsUnarchivedSnack => 'Kategori arşivden çıkarıldı';

  @override
  String get archivedCatsActionFailedSnack => 'İşlem başarısız';

  @override
  String get archivedCatsTypeBoolean => 'Evet/Hayır';

  @override
  String get archivedCatsTypeText => 'Metin';

  @override
  String get archivedCatsTypeScale => 'Ölçek';

  @override
  String get archivedCatsTypeNumeric => 'Sayısal';

  @override
  String get sysRecoverySecurityWarning => 'GÜVENLİK UYARISI';

  @override
  String get sysRecoveryDbFailed => 'Veritabanı açılamadı.';

  @override
  String get sysRecoveryRetry => 'Tekrar dene';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Yerel veriyi sıfırla (yıkıcı)';

  @override
  String get sysRecoveryResetTitle => 'Tüm Yerel Veriler Sıfırlansın mı?';

  @override
  String get sysRecoveryResetWarning =>
      'Bu işlem tüm yerel sağlık, finans ve kişisel verilerini KALICI olarak silecek.';

  @override
  String get sysRecoveryResetIrreversible => 'Bu işlem geri alınamaz.';

  @override
  String get sysRecoveryCancel => 'Vazgeç';

  @override
  String get sysRecoveryResetEverything => 'HER ŞEYİ SIFIRLA';

  @override
  String get sysRecoveryConfirmTitle => 'Sıfırlamayı Onayla';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Onaylamak için \"$token\" yaz:';
  }

  @override
  String get sysRecoveryConfirm => 'Onayla';

  @override
  String sysRecoveryResetFailed(String error) {
    return 'Sıfırlama başarısız: $error';
  }

  @override
  String get safeRecoveryCriticalError => 'KRİTİK HATA';

  @override
  String get safeRecoveryHeadline => 'Bir şey ters gitti.';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS güvenle devam edemiyor. Uygulamayı yeniden başlatmayı dene.\"';

  @override
  String get safeRecoveryRestart => 'Uygulamayı yeniden başlat';

  @override
  String get safeRecoveryResetLocal => 'Yerel veriyi sıfırla';

  @override
  String get safeRecoveryResetDialogTitle => 'Veriyi sıfırla?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Tüm yerel veriler silinecek. Bu işlem geri alınamaz.';

  @override
  String get safeRecoveryResetDialogCancel => 'Vazgeç';

  @override
  String get safeRecoveryResetDialogConfirm => 'Sıfırla';

  @override
  String get backFabLabel => 'Geri';

  @override
  String get dosedTagAdd => 'Ekle';

  @override
  String get aiConfirmReviewTitle => 'Yapay Zeka Sonuçlarını İncele';

  @override
  String get aiConfirmActionsTitle => 'Eylemleri Onayla';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Güven: %$percent';
  }

  @override
  String get aiConfirmCancel => 'İptal';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eylemi uygula',
      zero: 'Eylemi uygula',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Henüz aktif hedef yok. Yukarıdan ilk hedefini oluştur.';

  @override
  String get educationPomodoroFocusTip =>
      'Odak penceresini koru — en zorlu işi bu seansa al, dikkat dağıtanları sonraya bırak.';

  @override
  String get educationPomodoroFocusLabel => 'Odak seansı';

  @override
  String get educationPomodoroBreakLabel => 'Mola';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Bugün henüz tamamlanan seans yok. İlk odak seansını bitirince burada görünecek.';

  @override
  String get educationPomodoroStatusDone => 'tamam';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}sa ${minutes}dk';
  }

  @override
  String get stressLevelOptimal => 'İyi durumda – Hazır';

  @override
  String get stressLevelLow => 'Düşük Stres';

  @override
  String get stressLevelModerate => 'Orta Düzey Yük';

  @override
  String get stressLevelHigh => 'Yüksek Zorlanma';

  @override
  String get stressLevelOverreached => 'Aşırı Yüklenme';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'İstirahat Nabzı';

  @override
  String get stressFactorSleepDebt => 'Uyku Borcu';

  @override
  String get stressFactorTrainingLoad => 'Antrenman Yükü';

  @override
  String get stressFactorNasaTlx => 'Öznel (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Hazır';

  @override
  String get recoveryLevelModerate => 'Orta';

  @override
  String get recoveryLevelFatigued => 'Yorgun';

  @override
  String get recoveryLevelRest => 'Dinlenme';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV temel seviyenin altında, hafif bir gün düşünün';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV belirgin şekilde baskılanmış, dinlenmeye öncelik verin';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'İstirahat nabzı $bpm bpm yükselmiş';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Dün gece yalnızca $hours saat uyku';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '$hours saatlik birikmiş uyku borcu';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Son zamanlarda yüksek antrenman yükü, toparlanmayı izleyin';

  @override
  String get recoveryRecGood =>
      'Toparlanma iyi görünüyor, antrenmana hazırsınız';

  @override
  String get financeTodayNoTransactions => 'Bugün için işlem yok.';

  @override
  String get categoriesHeading => 'Kategoriler';

  @override
  String get brainMoodSaveFailed => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get brainMoodScaleVeryBad => 'çok kötü';

  @override
  String get brainMoodScaleBad => 'kötü';

  @override
  String get brainMoodScaleOkay => 'orta';

  @override
  String get brainMoodScaleGood => 'iyi';

  @override
  String get brainMoodScaleVeryGood => 'çok iyi';

  @override
  String get brainEnergyScaleVeryLow => 'çok düşük';

  @override
  String get brainEnergyScaleLow => 'düşük';

  @override
  String get brainEnergyScaleMedium => 'orta';

  @override
  String get brainEnergyScaleHigh => 'yüksek';

  @override
  String get brainEnergyScaleVeryHigh => 'çok yüksek';

  @override
  String get brainCycleSaveFailed => 'Kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Döngünün başı. Kendine alan tanı.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Enerji yükselir. Yeni şeylere iyi zaman.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Tepe enerji penceresi.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Yavaşlama dönemi. Dinlenmeye öncelik.';

  @override
  String get onboardingRecoAddFailed => 'Eklenemedi. Lütfen tekrar dene.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ $count rutin + 1 program eklendi';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ $count rutin eklendi';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7 Günlük Uyku Reset';

  @override
  String get onboardingRecoProgramMorningReset21 => '21 Günlük Sabah Reset';

  @override
  String get onboardingRecoProgramHabit66 => '66 Günlük Yeni Habit';

  @override
  String get todayHydrationAddButton => 'Ekle';

  @override
  String get healthInsightSleepDebtTitle => 'Birikmiş Uyku Borcu';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Geçtiğimiz haftada $hours saatlik uyku borcu tespit edildi. AASM gecede 7+ saat önerir.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Önümüzdeki birkaç gece 30-60 dakika ekstra uyumayı hedefleyin';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Tutarlı bir uyku programı sürdürün';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Yatmadan 1 saat önce ekran süresini sınırlayın';

  @override
  String get healthInsightLoadSpikeTitle => 'Antrenman Yükü Sıçraması';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Haftalık antrenman yükü geçen haftaya göre %$percent arttı. Hızlı yük artışları yaralanma riskini yükseltebilir.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Daha hafif bir seans veya aktif toparlanma günü düşünün';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Olağandışı yorgunluk veya eklem rahatsızlığı için kendinizi izleyin';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Antrenman yükünü haftada %10-15 oranında kademeli artırın';

  @override
  String get healthInsightStressHighTitle => 'Yüksek Stres Tespit Edildi';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Stres puanınız $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      '5 dakikalık bir nefes egzersizi deneyin';

  @override
  String get healthInsightStressHighStep2 =>
      'Mümkünse dışarıda kısa bir yürüyüş yapın';

  @override
  String get healthInsightStressHighStep3 =>
      'Farkındalık için stresinize neyin yol açtığını not etmeyi düşünün';

  @override
  String get healthInsightNutritionTitle => 'Beslenme Hedef Dışı';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Beslenme uyum puanınız $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Kalori ve makro hedeflerinizi gözden geçirin';

  @override
  String get healthInsightNutritionStep2 =>
      'Önümüzdeki 2-3 gün için öğünlerinizi önceden planlayın';

  @override
  String get healthInsightNutritionStep3 =>
      'Takip zorsa önce protein alımına odaklanın';

  @override
  String get healthInsightCardioTitle => 'Kardiyometabolik Metrikler';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Bazı kardiyometabolik göstergeler normal aralığın dışında. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Bu eğilimleri sağlık uzmanınızla görüşün';

  @override
  String get healthInsightCardioStep2 => 'Düzenli takibi sürdürün';

  @override
  String get healthInsightCardioDisclaimer =>
      'Bu bir tıbbi teşhis değildir. Klinik yorum için lütfen bir sağlık uzmanına danışın.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Sistem Yükü Yüksek';

  @override
  String get healthInsightSystemStrainTitleElevated => 'Sistem Yükü Artmış';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Bileşik yük puanı: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Birden fazla stres sinyali tespit edildi.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Bu gece 8+ saat uykuya öncelik verin';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Bir dinlenme veya aktif toparlanma günü düşünün';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Kafein ve uyarıcı alımını azaltın';

  @override
  String get healthInsightAutonomicTitle => 'Sempatik Aktivite Artmış';

  @override
  String get healthInsightAutonomicStep1 =>
      'Derin nefes veya kutu nefesi (4-7-8 düzeni) uygulayın';

  @override
  String get healthInsightAutonomicStep2 =>
      'Yüksek yoğunluklu antrenmanı geçici olarak sınırlayın';

  @override
  String get healthInsightAutonomicStep3 =>
      'Parasempatik aktivasyona odaklanın: doğa yürüyüşleri, meditasyon';

  @override
  String get healthInsightCardioRiskTitle => 'Kardiyometabolik Risk Artmış';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Risk puanı: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Birden fazla risk faktörü belirlendi.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Risk profilinizi sağlık uzmanınızla görüşün';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Değiştirilebilir faktörlere odaklanın: egzersiz, beslenme, stres yönetimi';

  @override
  String get healthInsightCrpSpikeTitle =>
      'İltihaplanma Sıçraması Tespit Edildi';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Belirtileri izleyin ve herhangi bir hastalığı kaydedin';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Yeterli dinlenme ve toparlanma sağlayın';

  @override
  String get healthInsightCrpSpikeStep3 =>
      '2-4 hafta içinde takip CRP testi düşünün';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    return '$count Tarama Zamanı Geldi';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Planlanması gerekebilecek $count koruyucu taramanız var.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Sağlık Zaman Tüneli\'nde tarama programınızı gözden geçirin';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Zamanı geçmiş kontrolleri sağlık uzmanınızla planlayın';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Genel farkındalık hatırlatıcıları. Gerçek tarama programınızı sağlık uzmanınız belirler.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Puan: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Fitness Dikkat Gerektiriyor';

  @override
  String get healthInsightFitnessModerateTitle => 'Fitness Geliştirilebilir';

  @override
  String get healthInsightStrengthLowTitle => 'Kuvvet Dikkat Gerektiriyor';

  @override
  String get healthInsightStrengthModerateTitle => 'Kuvvet Geliştirilebilir';

  @override
  String get healthInsightSleepLowTitle => 'Uyku Dikkat Gerektiriyor';

  @override
  String get healthInsightSleepModerateTitle => 'Uyku Geliştirilebilir';

  @override
  String get healthInsightNutritionLowTitle => 'Beslenme Dikkat Gerektiriyor';

  @override
  String get healthInsightNutritionModerateTitle => 'Beslenme Geliştirilebilir';

  @override
  String get healthInsightStressLowTitle => 'Stres Dikkat Gerektiriyor';

  @override
  String get healthInsightStressModerateTitle => 'Stres Geliştirilebilir';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Kardiyometabolik Dikkat Gerektiriyor';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Kardiyometabolik Geliştirilebilir';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Haftada 150+ dakika orta yoğunlukta aktivite hedefleyin (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      '10 dakikalık yürüyüş seanslarıyla başlayıp kademeli artırın';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Haftada 2+ kuvvet antrenmanı gününü hedefleyin (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Büyük kas grupları için bileşik hareketlere odaklanın';

  @override
  String get healthInsightSleepActionStep1 =>
      'Gecede 7+ saat uykuyu hedefleyin (AASM)';

  @override
  String get healthInsightSleepActionStep2 => 'Tutarlı bir uyku programı tutun';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Daha iyi takip için öğünleri tutarlı şekilde kaydedin';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Önce protein hedeflerine ulaşmaya odaklanın';

  @override
  String get healthInsightStressActionStep1 =>
      'Doğru değerlendirme için PSS-10\'u tamamlamayı düşünün';

  @override
  String get healthInsightStressActionStep2 =>
      'Her gün 5 dakika nefes çalışması veya meditasyon deneyin';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Düzenli takibi sürdürün';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Yorum için sağlık uzmanınıza danışın';

  @override
  String get screeningAnnualCheckupTitle => 'Yıllık Sağlık Kontrolü';

  @override
  String get screeningAnnualCheckupRationale =>
      'Tüm yetişkinler için yılda bir önerilir.';

  @override
  String get screeningBloodPanelTitle => 'Yıllık Kan Paneli';

  @override
  String get screeningBloodPanelRationale =>
      'Temel değerlerin takibi için yıllık kapsamlı kan tahlili.';

  @override
  String get screeningDentalTitle => 'Diş Kontrolü';

  @override
  String get screeningDentalRationale =>
      'Ağız sağlığı için 6 ayda bir önerilir.';

  @override
  String get screeningEyeExamTitle => 'Göz Muayenesi';

  @override
  String get screeningEyeExamRationale =>
      'Göz muayeneleri 1-2 yılda bir önerilir.';

  @override
  String get screeningEyeExamRationaleSenior =>
      '60 yaş üstü yetişkinler için yıllık göz muayenesi önerilir.';

  @override
  String get screeningBloodPressureTitle => 'Tansiyon Ölçümü';

  @override
  String get screeningBloodPressureRationale =>
      'Tüm yetişkinler için düzenli tansiyon takibi önerilir.';

  @override
  String get screeningLipidPanelTitle => 'Lipit Paneli';

  @override
  String get screeningLipidPanelRationale =>
      '40 yaş altı yetişkinler için 4-6 yılda bir lipit taraması.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      '40 yaş üstü yetişkinler için yıllık lipit testi önerilir.';

  @override
  String get screeningDiabetesTitle => 'Diyabet Taraması (HbA1c/Açlık Glukozu)';

  @override
  String get screeningDiabetesRationale =>
      '35 yaş üstü yetişkinler için 3 yılda bir diyabet taraması önerilir.';

  @override
  String get screeningColonTitle => 'Kolorektal Kanser Taraması';

  @override
  String get screeningColonRationale =>
      'Kolorektal tarama 45 yaşından itibaren önerilir.';

  @override
  String get screeningSkinTitle => 'Cilt Kanseri Taraması';

  @override
  String get screeningSkinRationale => 'Yıllık cilt muayenesi önerilir.';

  @override
  String get healthAnalyticsEmpty =>
      'Sağlık analitiği için henüz yeterli veri yok. Egzersiz, uyku ve beslenme verilerinizi kaydetmeye başladıkça kişisel içgörüler burada görünecek.';
}
