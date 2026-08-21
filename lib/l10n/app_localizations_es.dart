// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get health => 'Salud';

  @override
  String get finance => 'Finanzas';

  @override
  String get education => 'Educación';

  @override
  String get life => 'Vida';

  @override
  String get profile => 'Perfil';

  @override
  String get steps => 'Pasos';

  @override
  String get sleep => 'Sueño';

  @override
  String get heartRate => 'Frecuencia cardíaca';

  @override
  String get weight => 'Peso';

  @override
  String get budget => 'Presupuesto';

  @override
  String get goals => 'Objetivos';

  @override
  String get journal => 'Diario';

  @override
  String get vehicle => 'Vehículo';

  @override
  String get today => 'Hoy';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Añadir';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';

  @override
  String get retry => 'Reintentar';

  @override
  String get version => 'Versión';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasa';

  @override
  String get fiber => 'Fibra';

  @override
  String get water => 'Agua';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS es una herramienta diseñada para ayudarte a registrar métricas personales de salud. No está pensada para diagnosticar, tratar ni ofrecer consejo médico. Los datos y los análisis dentro de la app no sustituyen a un profesional sanitario cualificado.\n\nNo tomes decisiones de salud basándote únicamente en los datos de LifeOS. Consulta siempre a un profesional sanitario autorizado antes de modificar medicación, tratamientos o iniciar nuevas rutinas.\n\nEn caso de emergencia, llama de inmediato al número de emergencias local.\n\nAl utilizar LifeOS aceptas este aviso.';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'He leído y acepto este aviso';

  @override
  String get medicalDisclaimerAcceptButton => 'Continuar';

  @override
  String get medicalDisclaimerCloseButton => 'Cerrar';

  @override
  String get close => 'Cerrar';

  @override
  String get restorePurchases => 'Restaurar';

  @override
  String get restoreCompleted => 'Restauración completada.';

  @override
  String get subscriptionActivated => 'Tu suscripción está activa.';

  @override
  String get addVehicle => 'Añadir vehículo';

  @override
  String get invalidNumber => 'Introduce un número válido';

  @override
  String get biologicalAge => 'Edad biológica';

  @override
  String get brainTopBarLabel => 'Cerebro';

  @override
  String get brainCrossPatternsHero => 'Patrones cruzados.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'No se pudieron cargar los análisis: $error';
  }

  @override
  String get brainAskSectionLabel => 'PREGUNTA AL CEREBRO';

  @override
  String get brainAskHelper =>
      'Haz una pregunta basada en tus propios datos de vida — p. ej. \"¿qué hago los días que mejor duermo?\"';

  @override
  String get brainAskThinking => 'El cerebro está pensando…';

  @override
  String get brainAskButton => 'Preguntar al cerebro';

  @override
  String get brainDisclaimerShort =>
      'Las sugerencias son solo informativas; no constituyen diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainInsightsEmpty =>
      'Aún no hay patrones — el cerebro necesita al menos 5 días de datos superpuestos.\nRegistra las mismas dos cosas (p. ej., ánimo + sueño) durante 5 días y tu primera conexión entre áreas aparecerá aquí.';

  @override
  String get brainInsightsEmptyCta => 'Empezar con una plantilla';

  @override
  String get brainInsightActionCta => 'Convertir en una rutina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Detecté $total relaciones — $strong señales fuertes. ¿Cuál quieres revisar?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Todos · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fuertes · $count';
  }

  @override
  String get brainInsightsLast90Days => 'ÚLTIMOS 90 DÍAS';

  @override
  String get brainNoStrongInFilter => 'No hay patrones fuertes en este filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Los patrones son correlaciones. Fuerza ≥ 0,85 sólida · 0,60–0,85 posible. No implican causalidad: son señales que cambian juntas.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'A medida que sube \"$a\", \"$b\" tiende a subir también.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'A medida que sube \"$a\", \"$b\" tiende a bajar.';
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
  String get brainInsightHideWrong => 'Incorrecto · ocultar';

  @override
  String get brainMiniChartInsufficient => 'datos insuficientes';

  @override
  String get brainAskFieldHint => 'Hazle una pregunta a tu cerebro…';

  @override
  String get brainAnswerNeedsModel =>
      'El chat requiere un modelo de IA en el dispositivo (Ajustes → \"Descargar IA del cerebro\"). Hasta entonces, los patrones de arriba muestran las conexiones de tus datos a medida que registras tus rutinas.';

  @override
  String get brainAnswerRoleTag => 'CEREBRO';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Basado en $count celdas — solo tus datos.';
  }

  @override
  String get brainSettingsTopBar => 'Ajustes del cerebro';

  @override
  String get brainSettingsSubtitle =>
      'El estado, la privacidad y la gestión de tu cerebro en el dispositivo, todo bajo tu control.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDAD';

  @override
  String get brainSettingsAiModelSection => '🧩 ESTADO DEL MODELO DE IA';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'No se pudo leer el estado del modelo: $error';
  }

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsDownloadAi => 'Descargar IA del cerebro';

  @override
  String get brainModelDownloadConfirmTitle => '¿Descargar el modelo de IA?';

  @override
  String get brainModelDownloadConfirmBody =>
      'El modelo de IA en el dispositivo es una descarga grande (~2,4 GB). Se recomienda Wi-Fi — con datos móviles puede haber cargos. Es opcional: todo lo demás en LifeOS funciona sin él y tus datos nunca salen del dispositivo.';

  @override
  String get brainModelDownloadConfirmCta => 'Descargar';

  @override
  String get brainSettingsCycleSection =>
      '🩸 SEGUIMIENTO DE MENSTRUACIÓN / CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Permanece totalmente en tu dispositivo. Si lo activas, aparece una tarjeta de ciclo en la pantalla Hoy; la información de fase se suma a tus análisis junto con el ánimo y el sueño.';

  @override
  String get brainSettingsOpenCycleTracking => 'Activar seguimiento del ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Tarjeta de ciclo activada en la pantalla Hoy.';

  @override
  String get brainSettingsStatsSection => '📊 ESTADÍSTICAS DEL CEREBRO';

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
    return 'No se pudo leer el número de celdas: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 RESTABLECER CEREBRO';

  @override
  String get brainSettingsResetDesc =>
      'Elimina permanentemente todas las celdas de conocimiento de tu cerebro. No se puede deshacer: ten cuidado.';

  @override
  String get brainSettingsResetting => 'Restableciendo…';

  @override
  String get brainSettingsResetButton => 'Restablecer cerebro';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Tu cerebro permanece en tu dispositivo, cifrado. Las sugerencias son solo informativas; no constituyen diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainSettingsPrivacyCard =>
      'Tu cerebro está 100% en tu dispositivo, cifrado (sqlite3mc). Ningún dato personal sale de él. Solo se envían consultas anónimas para precios/noticias/clima.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'La IA del cerebro aún no está descargada. Cuando la descargues, organizará tus días automáticamente y podrás hacerle preguntas personales. Hasta entonces, el cerebro solo encuentra patrones a partir de la información que introduces manualmente.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nivel';

  @override
  String get brainSettingsStatusLabel => 'Estado';

  @override
  String get brainSettingsStatusLoaded => 'Cargado';

  @override
  String get brainSettingsStatusDownloaded => 'Descargado';

  @override
  String get brainSettingsStatusNotDownloaded => 'No descargado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Capacidades';

  @override
  String get brainTierBasic => 'Básico (solo texto)';

  @override
  String get brainTierStandard => 'Estándar (texto + RAG)';

  @override
  String get brainTierFull => 'Completo (multimodal)';

  @override
  String get brainTierNone => 'Ninguno';

  @override
  String get brainCapabilityGenerate => 'Generación de texto';

  @override
  String get brainCapabilityEmbed => 'Búsqueda semántica';

  @override
  String get brainCapabilityFunctionCall => 'Extracción estructurada';

  @override
  String get brainCapabilityTranscribe => 'Voz a texto';

  @override
  String get brainCapabilityVision => 'Comprensión visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Tu cerebro aún no tiene celdas de conocimiento. Iníciezalo con \"Configuración del cerebro\" o procesa tu día con \"Informe Z\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Tu cerebro tiene $count celdas de conocimiento.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'Descargando/cargando el modelo de IA… El primer modelo es grande (~2.4 GB); se recomienda Wi-Fi. El estado se actualiza al terminar.';

  @override
  String get brainSettingsDownloadSuccess =>
      'IA del cerebro lista ✅ — las sugerencias ahora se generarán en el dispositivo.';

  @override
  String get brainSettingsDownloadFailed =>
      'No se pudo cargar el modelo. Se requiere: red + suficiente memoria del dispositivo (un token de HuggingFace para embedder/1B). Puedes volver a intentarlo.';

  @override
  String get brainSettingsResetDone => 'Tu cerebro se ha restablecido.';

  @override
  String get brainSettingsResetDialogBody =>
      'Se eliminarán permanentemente TODAS las celdas de conocimiento de tu cerebro (perfil de salud, objetivos, días procesados, patrones extraídos).';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta acción no se puede deshacer.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configuración del cerebro';

  @override
  String get brainSetupTitle => 'Inicia tu cerebro';

  @override
  String get brainSetupSubtitle =>
      'La información que proporciones permanece EN TU DISPOSITIVO y crea tu cerebro personal. Nada se envía a la nube; comparte lo que quieras, todo es opcional.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SALUD';

  @override
  String get brainSetupHealthDesc =>
      'Para que el cerebro mantenga seguras sus sugerencias: lo que añades no es un diagnóstico, solo contexto.';

  @override
  String get brainSetupDiseasesLabel => 'Enfermedades';

  @override
  String get brainSetupDiseasesHint => 'p. ej. diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'p. ej. cacahuetes, polen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'p. ej. metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'p. ej. vitamina D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MI YO ACTUAL';

  @override
  String get brainSetupCurrentSelfHint => '¿Cómo te describirías ahora mismo?';

  @override
  String get brainSetupDreamSelfSection => '✨ MI YO IDEAL';

  @override
  String get brainSetupDreamSelfHint => '¿Quién quieres llegar a ser?';

  @override
  String get brainSetupGoalsSection => '🎯 OBJETIVOS';

  @override
  String get brainSetupGoalsDesc => 'Pueden ser concretos o abstractos.';

  @override
  String get brainSetupGoalsLabel => 'Tus objetivos';

  @override
  String get brainSetupGoalsHint => 'Correr un maratón / Menos pantalla…';

  @override
  String get brainSetupSeeding => 'Creando cerebro…';

  @override
  String get brainSetupBuildButton => 'Crear mi cerebro';

  @override
  String get brainSetupSkipButton => 'Omitir por ahora';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Añade al menos un dato para crear tu cerebro (una enfermedad, un objetivo o \"mi yo actual\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Tu cerebro se creó con $count datos.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Tu cerebro se creó con $count datos. Ahora está listo para leer tus días únicamente a partir de tus datos.';
  }

  @override
  String get brainSetupResultEmpty =>
      'No se encontró información para añadir al cerebro. Si quieres, rellena los campos e inténtalo de nuevo.';

  @override
  String get brainSetupResultRoleTag => 'CEREBRO · CREADO';

  @override
  String get brainSetupDisclaimer =>
      'La información que proporcionas permanece en tu dispositivo. Las sugerencias son solo informativas; no constituyen diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainSetupAddButton => 'Añadir';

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
  String get brainZReportTopBar => 'Informe Z';

  @override
  String get brainZReportTitle => 'Procesa tu día en el cerebro';

  @override
  String get brainZReportSubtitle =>
      'Por la noche, describe tu día en unas pocas frases: el cerebro aprende solo de TUS datos y permanece privado en tu dispositivo.';

  @override
  String get brainZReportVoiceSection => '🎙 INFORME DE VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Empieza a grabar, cuenta tu día y detente. Una vez transcrito, puedes editar el texto de abajo, o escribirlo tú mismo.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DE COMIDA';

  @override
  String get brainZReportFoodDesc =>
      'Fotografía tus comidas: cuando la IA esté lista, analiza cada toma automáticamente (tipo de comida + porción).';

  @override
  String get brainZReportTakePhoto => 'Tomar foto';

  @override
  String get brainZReportPickGallery => 'Elegir de la galería';

  @override
  String get brainZReportAutoAnalyzed =>
      'Se analiza automáticamente cuando la IA está lista.';

  @override
  String get brainZReportProcessSection => '📝 PROCESAR EL DÍA';

  @override
  String get brainZReportProcessing => 'El cerebro está procesando…';

  @override
  String get brainZReportEmptyNote =>
      'Para procesar, primero describe tu día en unas frases o añade una foto de comida.';

  @override
  String get brainZReportNoMetrics =>
      'Aún no se pudo extraer nada medible de este informe. Cuando se descargue tu IA del cerebro, organizará tu día automáticamente.';

  @override
  String brainZReportResultProcessed(Object count) {
    return 'Se procesaron $count mediciones en el cerebro. Tu día ahora forma parte de tus patrones entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'CEREBRO · PROCESADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas esperan confirmación (posible doble conteo): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      '¿Qué hiciste hoy? p. ej. \"Bebí 2 litros de agua, di 8.000 pasos, caminé 30 minutos por la tarde…\"';

  @override
  String get brainZReportTranscribing => 'Transcribiendo…';

  @override
  String get brainZReportStopRecording => 'Detener grabación';

  @override
  String get brainZReportStartRecording => 'Iniciar grabación';

  @override
  String get brainZReportRecordingPulse => 'Grabando';

  @override
  String get brainZReportDisclaimer =>
      'Los datos capturados permanecen en tu dispositivo. Las sugerencias son solo informativas; no constituyen diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainCycleOptInQuestion =>
      '¿Quieres hacer seguimiento de tu menstruación / ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Permanece totalmente en tu dispositivo y nunca sale. Puedes desactivarlo y borrar todos los datos cuando quieras.';

  @override
  String get brainCycleOptInYes => 'Sí, configurar';

  @override
  String get brainCycleOptInNo => 'No';

  @override
  String get brainCycleOptInSkip => 'Omitir por ahora';

  @override
  String get brainCycleSetupTitle => 'CONFIGURACIÓN DEL CICLO';

  @override
  String get brainCycleAvgLength => 'Duración media del ciclo';

  @override
  String get brainCycleLastPeriodStart => 'Inicio del último período';

  @override
  String get brainCycleRegularityLabel => 'Regularidad';

  @override
  String get brainCycleStatusOptional => 'Estado (opcional)';

  @override
  String get brainCycleClear => 'borrar';

  @override
  String get brainCycleSaving => 'Guardando…';

  @override
  String get brainCycleSave => 'Guardar';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value días';
  }

  @override
  String get brainCycleChange => 'cambiar';

  @override
  String get brainCycleTodaysPhase => 'FASE DE HOY';

  @override
  String get brainCycleEdit => 'Editar';

  @override
  String get brainCycleLengthRow => 'Duración del ciclo';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count días';
  }

  @override
  String get brainCycleStatusRow => 'Estado';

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
      'No se pudo leer ahora mismo. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodRetry => 'Reintentar';

  @override
  String get brainMoodTodayLabel => 'HOY';

  @override
  String get brainMoodEditLink => 'editar';

  @override
  String get brainMoodRow => 'Tu estado de ánimo';

  @override
  String get brainEnergyRow => 'Energía';

  @override
  String get brainMoodFormTitle => '¿CÓMO ESTÁS HOY?';

  @override
  String get brainMoodLabel => 'Estado de ánimo';

  @override
  String get brainMoodFactorsLabel => 'Factores influyentes';

  @override
  String get brainMoodFactorsHide => 'ocultar';

  @override
  String get brainMoodFactorsAdd => 'añadir';

  @override
  String get brainMoodSaving => 'Guardando…';

  @override
  String get brainMoodSave => 'Guardar';

  @override
  String get brainMoodHistoryDisconnected =>
      'No se pudo conectar. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Aún no tienes registros de ánimo. Crea el primero.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 días';

  @override
  String get brainMoodHistorySubtitle =>
      'Tu estado de ánimo día a día. Más alto = mejor.';

  @override
  String get brainMoodHistoryRecentEntries => 'ENTRADAS RECIENTES';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energía $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Racha actual';

  @override
  String get brainStreakLongest => 'Más larga';

  @override
  String brainStreakRestart(Object days) {
    return 'Empieza de nuevo: tu mejor marca fue de $days días 💪';
  }

  @override
  String get brainStreakOneDay => '1 día';

  @override
  String brainStreakDays(Object count) {
    return '$count días';
  }

  @override
  String get brainStreakFreezeActive =>
      'Congelación activa: tu racha está protegida';

  @override
  String get brainStreakHeatmapEmpty =>
      'Aún no hay datos. Completa tu primer día.';

  @override
  String get brainStreakLegendCompleted => 'completado';

  @override
  String get brainStreakLegendSkipped => 'omitido';

  @override
  String get brainStreakLegendMissed => 'perdido';

  @override
  String get brainStreakBadgeDay => 'días';

  @override
  String get brainDomainAddAction => '+ Añadir';

  @override
  String get brainDomainTodayLabel => 'HOY';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Aún no hay resumen para hoy. Se irá completando a medida que avance el día.';

  @override
  String get educationAreaTitle => 'Áreas · Educación';

  @override
  String get educationPillToday => 'Hoy';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Libros';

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
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Evaluación';

  @override
  String get educationAddTaskTemplateChip => '+ Añadir tarea / plantilla';

  @override
  String get educationHubSheetTitle => 'Educación · Añadir tarea / plantilla';

  @override
  String get educationHubSheetSubtitle =>
      'Tarea rápida, plantilla lista o herramientas avanzadas.';

  @override
  String get educationSectionQuickAdd => 'AÑADIR RÁPIDO';

  @override
  String get educationHubNewTaskTitle => 'Nueva tarea';

  @override
  String get educationHubNewTaskSub => 'Añadir curso, libro, tarea';

  @override
  String get educationHubNewBookTitle => 'Nuevo libro';

  @override
  String get educationHubNewBookSub => 'Añadir a la lista de lectura';

  @override
  String get educationSectionStudyTemplates => 'PLANTILLAS DE ESTUDIO';

  @override
  String get educationHubPomodoroVariantsTitle => 'Variantes de Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Clásico 25/5, 52/17, 90 min · 5 variantes';

  @override
  String get educationHubStudyTechniquesTitle => 'Técnicas de estudio';

  @override
  String get educationHubStudyTechniquesSub =>
      'Repaso espaciado, Recuerdo activo, Feynman';

  @override
  String get educationSectionAdvancedTools => 'HERRAMIENTAS AVANZADAS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planificación semanal';

  @override
  String get educationHubWeeklyPlanningSub => 'Distribución de 12 horas';

  @override
  String get educationHubWeeklyReviewTitle => 'Evaluación semanal';

  @override
  String get educationHubWeeklyReviewSub =>
      'Resúmenes de horas, sesiones y ROI';

  @override
  String get educationHubRoutineTemplatesTitle => 'Plantillas de rutina';

  @override
  String get educationHubRoutineTemplatesSub => 'Bloques de estudio matinales';

  @override
  String get educationHubHistoryTitle => 'Historial';

  @override
  String get educationHubHistorySub => 'Todas las tareas completadas';

  @override
  String get educationHeroThisWeek => 'ESTA SEMANA';

  @override
  String get educationHeroStudyLabel => 'estudiado';

  @override
  String get educationPomodoroAppBar => 'Educación · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Sesión $session · quedan $minutes minutos.';
  }

  @override
  String get educationPomodoroFocusMode => 'modo concentración';

  @override
  String get educationPomodoroShortBreak => 'descanso corto';

  @override
  String get educationPomodoroLongBreak => 'descanso largo';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Continuar';

  @override
  String get educationPomodoroBreak => 'Descanso';

  @override
  String get educationPomodoroReset => 'Reiniciar';

  @override
  String get educationPomodoroTodaySessions => 'SESIONES DE HOY';

  @override
  String get educationPomodoroTodayTotalFocus => 'Concentración total de hoy';

  @override
  String get educationHistoryAppBar => 'Educación · Historial';

  @override
  String get educationHistoryStudyHistory => 'HISTORIAL DE ESTUDIO';

  @override
  String get educationHistorySubtitle => 'Constancia y semanas recientes.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

  @override
  String get educationHistoryRecentWeeks => 'SEMANAS RECIENTES';

  @override
  String get educationHistoryThisWeek => 'Esta semana';

  @override
  String get educationHistoryLastWeek => 'Semana pasada';

  @override
  String get educationHistoryTwoWeeksAgo => 'Hace 2 semanas';

  @override
  String get educationHistoryThreeWeeksAgo => 'Hace 3 semanas';

  @override
  String get educationHistoryConsistencyHeatmap =>
      'Mapa de calor de constancia';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 días';

  @override
  String get educationRoutineEditorAppBar => 'Educación · Editar horario';

  @override
  String get educationRoutineEditorNoBlocks => 'No hay bloques para este día';

  @override
  String get educationRoutineEditorAddBlock => 'Añadir bloque';

  @override
  String get educationRoutineEditorNewBlock => 'NUEVO BLOQUE';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Añade un bloque de estudio';

  @override
  String get educationRoutineEditorTitleHint =>
      'Título (p. ej. Estudio matinal)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Inicio: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fin: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Asignatura (opcional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tarea';

  @override
  String get educationTaskDetailNotFound => 'Tarea no encontrada.';

  @override
  String get educationTaskDetailNoEstimate => 'Sin estimación';

  @override
  String get educationTaskDetailCompleted => 'Completado';

  @override
  String get educationTaskDetailInProgress => 'En curso';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Hoy trabajado $minutes min';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESO';

  @override
  String get educationTaskDetailAddSession => 'AÑADIR SESIÓN DE ESTUDIO';

  @override
  String get educationTaskDetailMinutesHint => 'Minutos';

  @override
  String get educationTaskDetailAddSessionButton => 'Añadir sesión';

  @override
  String get educationTaskDetailMarkCompleted => 'Marcar como completado';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarea completada';

  @override
  String get educationTaskDetailTodayActivity => 'ACTIVIDAD DE HOY';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes min trabajados';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% guardado';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educación · Seguimiento';

  @override
  String get educationTrackerDetailNotFound => 'Seguimiento no encontrado.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESO ACTUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Esta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos por detrás del objetivo';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Según lo previsto';

  @override
  String get educationTrackerDetailGoals => 'OBJETIVOS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Objetivo semanal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Objetivo mensual';

  @override
  String get educationTrackerDetailDeadline => 'Fecha límite';

  @override
  String get educationTrackerDetailHealthScore =>
      'PUNTUACIÓN DE SALUD DEL SEGUIMIENTO';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Puntuación: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• ¡Todo se ve genial!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Puntuación: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros constantes...';

  @override
  String get educationTrackerDetailForecast => 'PRONÓSTICO A LARGO PLAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'A tu ritmo actual (prom. 140 min/semana), alcanzarás ~78 % de tu objetivo anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugerencia de objetivo adaptable';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '¡Estás superando tu objetivo semanal ($percent%)! ¿Lo subimos un 10 %?';
  }

  @override
  String get educationTrackerDetailApply => 'Aplicar';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Añadir al plan de mañana (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Añadir al paquete semanal';

  @override
  String get educationWeeklyReviewAppBar => 'Educación · Evaluación semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando informe...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Error: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'ESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Tu rendimiento semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'RENDIMIENTO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours estudiado';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Completaste el $score % de tus objetivos esta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR ASIGNATURA';

  @override
  String get educationWeeklyReviewAiCoachTag =>
      'ENTRENADOR IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar objetivos automáticamente';

  @override
  String get educationAnalyticsAppBar => 'Educación · Analíticas';

  @override
  String get educationAnalyticsSubtitle => 'Mapa de tus 30 días.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Horas totales';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => 'Racha';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Concentración %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DÍAS · HORAS DIARIAS';

  @override
  String get educationAnalyticsLegendLow => 'poco';

  @override
  String get educationAnalyticsLegendHigh => 'mucho';

  @override
  String get educationAnalyticsLegendToday => 'hoy';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSIDAD DE CONCENTRACIÓN POR HORA';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUCIÓN POR ASIGNATURA';

  @override
  String get educationAnalyticsFootnote =>
      'El % de concentración tiene en cuenta las interrupciones durante el pomodoro y el uso del teléfono. La intensidad por hora es móvil de 90 días.';

  @override
  String get educationWeeklyPlanAppBar => 'Educación · Plan semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'OBJETIVO SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Define tu objetivo.';

  @override
  String get educationWeeklyPlanTotalHours => 'Horas semanales totales';

  @override
  String get educationWeeklyPlanAllocate => 'ASIGNAR TIEMPO';

  @override
  String get educationWeeklyPlanDistribute =>
      'Distribuye tus horas objetivo entre los cursos activos.';

  @override
  String get educationWeeklyPlanNoCourses => 'No hay cursos para planificar.';

  @override
  String get educationWeeklyPlanSave => 'Guardar plan semanal';

  @override
  String get educationWeeklyPlanSaved => '¡Plan guardado!';

  @override
  String get financePillToday => 'Hoy';

  @override
  String get financePillPortfolio => 'Cartera';

  @override
  String get financePillBudget => 'Presupuesto';

  @override
  String get financePillGoals => 'Objetivos';

  @override
  String get financePillSubscriptions => 'Suscripciones';

  @override
  String get financePillNews => 'Noticias';

  @override
  String get financeTopBarHome => 'Áreas · Finanzas';

  @override
  String get financeTopBarPortfolio => 'Finanzas · Cartera';

  @override
  String get financeTopBarBudget => 'Finanzas · Presupuesto';

  @override
  String get financeTopBarGoals => 'Finanzas · Objetivos';

  @override
  String get financeTopBarNews => 'Finanzas · Noticias';

  @override
  String get financeTopBarNewEntry => 'Finanzas · Nueva transacción';

  @override
  String get financeRoleTagFinance => 'FINANZAS';

  @override
  String get financeRoleTagPlanner => 'PLANIFICADOR';

  @override
  String get financeRoleTagGuide => 'GUÍA';

  @override
  String get financeRoleTagCommentator => 'ANALISTA';

  @override
  String get financeAddTransactionTemplateChip =>
      '+ Añadir transacción / plantilla';

  @override
  String get financeHubSheetTitle =>
      'Finanzas · Añadir transacción / plantilla';

  @override
  String get financeHubSheetSubtitle =>
      'Transacción rápida, plantilla financiera lista o gestión.';

  @override
  String get financeSectionQuickTransaction => 'TRANSACCIÓN RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Entrada rápida de transacción';

  @override
  String get financeHubQuickEntrySub =>
      'Ingresos, gastos, transferencia · en un solo formulario';

  @override
  String get financeSectionFinanceTemplates => 'PLANTILLAS FINANCIERAS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de presupuesto';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Base cero, Sobres · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Estrategias de inversión';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planes de pago de deudas';

  @override
  String get financeHubDebtPlansSub =>
      'Bola de nieve, Avalancha, Consolidación';

  @override
  String get financeSectionManagement => 'GESTIÓN';

  @override
  String get financeHubPortfolioMgmtTitle => 'Gestión de cartera';

  @override
  String get financeHubPortfolioMgmtSub => 'Distribución de activos';

  @override
  String get financeHubBudgetSub => 'Límites de categoría';

  @override
  String get financeHubGoalsSub => 'Fondo de emergencia, casa, vacaciones';

  @override
  String get financeHubSubscriptionsSub => 'Ver activas + sin usar';

  @override
  String get financeHubNewsSub => 'Mercado + cartera';

  @override
  String get financeHubRulesTitle => 'Reglas de categoría automáticas';

  @override
  String get financeHubRulesSub => 'Comercio → categoría';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMONIO NETO';

  @override
  String get financeEntryAddIncomeTitle => 'Añadir ingreso';

  @override
  String get financeEntryAddExpenseTitle => 'Añadir gasto';

  @override
  String get financeEntryAddSavingsTitle => 'Añadir ahorro';

  @override
  String get financeEntryDefaultTitle => 'Finanzas';

  @override
  String get financeEntryNounIncome => 'Ingreso';

  @override
  String get financeEntryNounExpense => 'Gasto';

  @override
  String get financeEntryNounSavings => 'Ahorro';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoy';

  @override
  String get financeEntryAmountLabel => 'IMPORTE';

  @override
  String get financeEntryCategoryLabel => 'CATEGORÍA';

  @override
  String get financeEntryTargetInvestmentLabel => 'INVERSIÓN OBJETIVO';

  @override
  String get financeEntryNoteHint => 'Nota (opcional)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Guardar $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'REGISTROS DE $noun DE HOY';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Introduce un importe válido';

  @override
  String get financeQuickSaveButton => 'Guardar transacción';

  @override
  String get financeQuickSegmentExpense => 'Gasto';

  @override
  String get financeQuickSegmentIncome => 'Ingreso';

  @override
  String get financeQuickSegmentTransfer => 'Transferencia';

  @override
  String get financeQuickFieldDescription => 'Descripción';

  @override
  String get financeQuickFieldDate => 'Fecha';

  @override
  String get financeQuickFieldAccount => 'Cuenta';

  @override
  String get financeQuickFieldTag => 'Etiqueta';

  @override
  String get financeQuickAddTagPlaceholder => '+ añadir etiqueta';

  @override
  String get financeQuickCategoryLabel => 'CATEGORÍA';

  @override
  String get financeCategoryGroceries => 'Supermercado';

  @override
  String get financeCategoryFood => 'Comida';

  @override
  String get financeCategoryTransport => 'Transporte';

  @override
  String get financeCategoryBills => 'Facturas';

  @override
  String get financeCategoryHealth => 'Salud';

  @override
  String get financeCategoryEntertainment => 'Entretenimiento';

  @override
  String get financeCategoryEducation => 'Educación';

  @override
  String get financeCategoryOther => 'Otros';

  @override
  String get financeQuickAiCategorized =>
      'Lo marqué como la categoría \"Supermercado\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Ubicación + importe + hora → coincidió con el patrón del supermercado Migros. Si es incorrecto, cámbialo abajo.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORÍAS';

  @override
  String get financeBudgetSectionFixedExpenses => 'GASTOS FIJOS (automáticos)';

  @override
  String get financeRulesBackLabel => 'Finanzas';

  @override
  String get financeRulesNewRuleLink => '+ Nueva regla';

  @override
  String get financeRulesHeroTitle => 'Reglas de categoría\nautomáticas.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGLAS DE AUTOCATEGORÍA · $count ACTIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"Cuando llega una transacción, revisa estas reglas en orden; se asigna la primera categoría que coincida.\"';

  @override
  String get financeRulesStatActive => 'reglas activas';

  @override
  String get financeRulesStatTotal => 'reglas en total';

  @override
  String get financeRulesStatAccuracy => 'tasa de precisión';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Regla \"$name\" eliminada';
  }

  @override
  String get financeRulesFooterNote =>
      'Las reglas se ejecutan en orden. Si no hay coincidencia, la IA sugiere una categoría: apruébala o corrígela, y aprenderá para la próxima vez.';

  @override
  String get financeRulesDismissDelete => 'Eliminar';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridad $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Aún no hay reglas. Añade una para que las transacciones futuras se categoricen automáticamente.\"';

  @override
  String get financeRulesCreateFirstButton => '+ Crear primera regla';

  @override
  String get financeRulesEditorTitle => 'Nueva regla.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Escribe una condición, elige la categoría objetivo. La probaré en la primera transacción.\"';

  @override
  String get financeRulesEditorIfLabel => 'SI';

  @override
  String get financeRulesFieldDescription => 'descripción';

  @override
  String get financeRulesFieldAmount => 'importe';

  @override
  String get financeRulesFieldAccount => 'cuenta';

  @override
  String get financeRulesContainsLabel => 'CONTIENE';

  @override
  String get financeRulesValueHint => 'starbucks, cafetería';

  @override
  String get financeRulesAssignCategoryLabel => 'ASIGNAR CATEGORÍA';

  @override
  String get financeRulesCategoryHint => 'cafeterías';

  @override
  String get financeRulesApplyNote =>
      '\"Aplicaré esta regla a las transacciones de los últimos 30 días: las coincidencias se categorizan automáticamente.\"';

  @override
  String get financeRulesCancelButton => 'Cancelar';

  @override
  String get financeRulesSaveButton => 'Guardar regla';

  @override
  String get financeGoalsSectionActive => 'OBJETIVOS ACTIVOS';

  @override
  String get financeGoalsSectionCompleted => 'COMPLETADOS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESO TOTAL DE OBJETIVOS';

  @override
  String get financeNewsSectionMarketSummary => 'RESUMEN DEL MERCADO';

  @override
  String get financeNewsHeroTitle => 'Los titulares de hoy.';

  @override
  String get financeNewsEmptyState => 'No hay noticias.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Error: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Alcista';

  @override
  String get financeNewsSentimentNegative => 'Bajista';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'ASIGNACIÓN';

  @override
  String get financePortfolioSectionHoldings => 'POSICIONES';

  @override
  String get financePortfolioSectionMonthlySummary => 'RESUMEN MENSUAL';

  @override
  String get financePortfolioNetWorthLabel => 'PATRIMONIO NETO';

  @override
  String get financePortfolioLast30Days => 'últimos 30 días';

  @override
  String get financeSubsBackLabel => 'Finanzas';

  @override
  String get financeSubsAddButton => '+ Añadir suscripción';

  @override
  String get financeSubsCancelBothLink => 'Cancelar ambas →';

  @override
  String get financeSubsFooterNote =>
      'Los datos de uso se calculan a partir de tus extractos bancarios guardados + la frecuencia con la que abres la app.';

  @override
  String get financeSubsUnusedBadge => 'Sin usar';

  @override
  String get healthTopBarLabel => 'Áreas · Salud';

  @override
  String get healthPillToday => 'Hoy';

  @override
  String get healthPillTraining => 'Entrenamiento';

  @override
  String get healthPillNutrition => 'Nutrición';

  @override
  String get healthPillSleep => 'Sueño';

  @override
  String get healthPillStress => 'Estrés';

  @override
  String get healthPillMedication => 'Medicación';

  @override
  String get healthPillMeasurement => 'Medición';

  @override
  String get healthPillBloodwork => 'Análisis de sangre';

  @override
  String get healthAddRoutineLog => '+ Añadir rutina / registro';

  @override
  String get healthStressNowLevel => 'NIVEL DE ESTRÉS ACTUAL';

  @override
  String get healthStressCalm => 'Tranquilo';

  @override
  String get healthStressVeryHigh => 'Muy alto';

  @override
  String get healthStressSaveNow => 'Registrar ahora';

  @override
  String get healthLast24Hours => 'ÚLTIMAS 24 HORAS';

  @override
  String get healthStressLevelLabel => 'Nivel de estrés';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Estrés $level/10 guardado';
  }

  @override
  String get healthNewMeasurement => 'NUEVA MEDICIÓN';

  @override
  String get healthMeasurementType => 'Tipo de medición';

  @override
  String get healthMeasureWeight => 'Peso (kg)';

  @override
  String get healthMeasureBodyFat => 'Grasa corporal (%)';

  @override
  String get healthMeasureWaist => 'Cintura (cm)';

  @override
  String get healthMeasureHip => 'Cadera (cm)';

  @override
  String get healthMeasureChest => 'Pecho (cm)';

  @override
  String get healthMeasureArm => 'Brazo (cm)';

  @override
  String get healthValueLabel => 'Valor';

  @override
  String get healthValueHintExample => 'p. ej. 75.5';

  @override
  String get healthSaveButton => 'Guardar';

  @override
  String get healthRecentMeasurements => 'MEDICIONES RECIENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value guardado';
  }

  @override
  String get healthHubSheetTitle => 'Salud · Añadir rutina / registro';

  @override
  String get healthHubSheetSubtitle =>
      'Elige un registro rápido, una plantilla lista o el centro de gestión.';

  @override
  String get healthQuickLog => 'REGISTRO RÁPIDO';

  @override
  String get healthAddActivity => 'Añadir actividad';

  @override
  String get healthAddActivitySub =>
      'Entrenamiento, comida, medición — en un solo formulario';

  @override
  String get healthReadyTemplates => 'PLANTILLAS LISTAS';

  @override
  String get healthWorkoutPrograms => 'Programas de entrenamiento';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planes de nutrición';

  @override
  String get healthNutritionPlansSub =>
      'Mediterránea, Keto, AI, Definición/Volumen · 9 planes';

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
  String get healthSupplementStacksSub =>
      'Mañana, noche, pre-entreno · 8 stacks';

  @override
  String get healthManagement => 'GESTIÓN';

  @override
  String get healthTrainingManagementMenu => 'Gestión de entrenamiento';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, serie, progreso';

  @override
  String get healthNutritionManagementMenu => 'Gestión de nutrición';

  @override
  String get healthNutritionManagementMenuSub =>
      'Objetivo de macros, plantilla de comidas';

  @override
  String get healthMedsSupplementMenu => 'Medicación y suplementos';

  @override
  String get healthMedsSupplementMenuSub => 'Régimen activo';

  @override
  String get healthRoutinesMenu => 'Rutinas';

  @override
  String get healthRoutinesMenuSub => 'Protocolo de mañana/noche';

  @override
  String get healthTimelineMenu => 'Cronología de salud';

  @override
  String get healthTimelineMenuSub => 'Eventos, hitos';

  @override
  String get healthRecoveryMenu => 'Análisis de recuperación';

  @override
  String get healthRecoveryMenuSub => 'VFC, sueño, carga de estrés';

  @override
  String get healthStressAnalyticsMenu => 'Analítica de estrés';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frecuencia';

  @override
  String get healthPss10Menu => 'Escala PSS-10';

  @override
  String get healthPss10MenuSub => '10 preguntas · estrés percibido';

  @override
  String get healthIntegrationsMenu => 'Integraciones de salud';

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
  String get healthReadinessLabel => 'PREPARACIÓN';

  @override
  String get healthMetricMovement => 'Movimiento';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Error: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGÍA Y SIGNOS VITALES';

  @override
  String get healthVitalTrendsTitle => 'Tendencias vitales y panel.';

  @override
  String get healthVitalTrendsHeader => 'TENDENCIAS VITALES';

  @override
  String get healthBloodPanelHeader => 'PANEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Último panel sanguíneo';

  @override
  String get healthStatusNormal => 'Normal';

  @override
  String get healthNutrientPanelHeader => 'PANEL DE NUTRIENTES';

  @override
  String get healthStatusLow => 'Bajo';

  @override
  String get healthRecordsHeader => 'REGISTROS DE SALUD';

  @override
  String get healthAllergies => 'Alergias';

  @override
  String get healthNotRecorded => 'Sin registrar';

  @override
  String get healthVitalHeartRate => 'Frecuencia cardíaca';

  @override
  String get healthVitalBloodOxygen => 'Oxígeno en sangre';

  @override
  String get healthVitalBodyTemp => 'Temperatura corporal';

  @override
  String get healthVitalBloodGlucose => 'Glucosa en sangre';

  @override
  String get healthBodyTopBarLabel => 'Salud · Cuerpo';

  @override
  String get healthBodyTrackingTitle => 'Seguimiento corporal.';

  @override
  String get healthWeightTrend90d => 'TENDENCIA DE PESO · 90 DÍAS';

  @override
  String get healthLast5Measurements => 'ÚLTIMAS 5 MEDICIONES';

  @override
  String get healthNewMeasurementButton => '+ Nueva medición';

  @override
  String get healthFromSmartScale => 'Obtener de báscula inteligente';

  @override
  String get healthNutritionTopBarLabel => 'Salud · Nutrición';

  @override
  String get healthDailyNutritionHeader => 'NUTRICIÓN DIARIA';

  @override
  String get healthTodaysBalanceTitle => 'El balance de hoy.';

  @override
  String get healthMealTimelineHeader => 'CRONOLOGÍA DE COMIDAS';

  @override
  String get healthLowProteinWarning =>
      'Baja ingesta de proteína: podrías considerar un batido de proteínas.';

  @override
  String get healthMacroCalories => 'Calorías';

  @override
  String get healthMacroProtein => 'Proteína';

  @override
  String get healthMacroCarbs => 'Carbohidratos';

  @override
  String get healthMacroFat => 'Grasa';

  @override
  String get healthTrainingTopBarLabel => 'Salud · Entrenamiento';

  @override
  String get healthFitnessBodyHeader => 'FITNESS Y CUERPO';

  @override
  String get healthTrainingFormTitle => 'Entrenamiento y forma.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESO SEMANAL';

  @override
  String get healthSparklineSoon => 'Minigráfico (próximamente)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAMA DE ENTRENAMIENTO';

  @override
  String get healthNoPlan => 'Sin plan';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes minutos activos';
  }

  @override
  String get healthBodyCompositionHeader => 'COMPOSICIÓN CORPORAL';

  @override
  String get healthNoDataYet => 'Aún no hay datos.';

  @override
  String get healthStatWeight => 'Peso';

  @override
  String get healthStatFat => 'Grasa';

  @override
  String get healthStatMuscle => 'Músculo';

  @override
  String get healthWellnessTopBarLabel => 'Salud · Puntuación de bienestar';

  @override
  String get healthWellnessScoreTitle => 'Puntuación de bienestar';

  @override
  String get healthDailyReadinessSubtitle => 'Preparación diaria';

  @override
  String get healthTotalWellness => 'Bienestar total';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Confianza baja ($percent%). Faltan algunos datos (Sueño, VFC o Actividad).';
  }

  @override
  String get healthDomainDistribution => 'DESGLOSE POR ÁREAS';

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
  String get healthFactors => 'Factores';

  @override
  String get healthSuggestion => 'Sugerencia';

  @override
  String get healthMedicalDisclaimer =>
      'Con fines informativos; no es consejo médico.';

  @override
  String get healthMedTopBarLabel => 'Salud · Medicación';

  @override
  String get healthMedSupplementHeader => 'MEDICACIÓN Y SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'El plan de hoy.';

  @override
  String get healthTodaysScheduleHeader => 'PLAN DE HOY';

  @override
  String get healthNoMedsToday => 'No hay medicación programada para hoy.';

  @override
  String get healthInteractionWarning => 'Aviso de interacción';

  @override
  String get healthInteractionWarningBody =>
      'El magnesio y los antibióticos pueden interactuar si se toman en menos de 2 horas.';

  @override
  String get healthSupplementStackHeader => 'STACK DE SUPLEMENTOS';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'No se pudo guardar la medicación: $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'Salud · Signos vitales';

  @override
  String get healthVitalSignalsTitle => 'Señales vitales.';

  @override
  String get healthBloodworkTopBarLabel =>
      'Salud · Biología · Análisis de sangre';

  @override
  String get healthAllMarkersTitle => 'Todos los marcadores.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count MARCADORES · 3 FUERA DE RANGO';
  }

  @override
  String get healthAddPanelButton => '+ Añadir panel';

  @override
  String get healthDownloadPdf => 'Descargar como PDF';

  @override
  String get healthShareWithDoctor => 'Compartir con el médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arrastra y suelta los PDF de paneles o haz una foto: la IA extrae los marcadores automáticamente. Los rangos de referencia se normalizan según el laboratorio.';

  @override
  String get healthBloodworkEntryTitle => 'Nuevo registro';

  @override
  String get healthMarkerLabel => 'Marcador';

  @override
  String get healthNoteOptionalHint => 'Nota (opcional)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker guardado';
  }

  @override
  String get healthMarkerSearchHint => 'Buscar marcador…';

  @override
  String get healthStatusOutOfOptimal => 'Fuera de lo óptimo';

  @override
  String get healthMarkerNotFound => 'Marcador no encontrado';

  @override
  String get healthEnterNewValue => 'Introducir nuevo valor';

  @override
  String get healthReferenceRange => 'Rango de referencia';

  @override
  String get healthStatusOptimal => 'Óptimo';

  @override
  String get healthStatusBorderlineLong => 'Límite';

  @override
  String get healthStatusHigh => 'Alto';

  @override
  String get healthWhenLow => 'Cuando está bajo';

  @override
  String get healthWhenHigh => 'Cuando está alto';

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
  String get healthTrainingManagementTitle => 'Gestión de entrenamiento';

  @override
  String get healthAddProgram => 'Añadir programa';

  @override
  String get healthMedsManagementTitle => 'Medicación y suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratorio de nutrición';

  @override
  String get healthRoutinesManagementTitle => 'Rutinas diarias y semanales';

  @override
  String get healthPss10ScreenTitle => 'Evaluación PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Cronología de salud';

  @override
  String get healthConnectScreenTitle => 'Integraciones de salud';

  @override
  String get healthAnalyticsScreenTitle => 'Analítica de salud';

  @override
  String homeTopBarAreas(Object date) {
    return '5 áreas · $date';
  }

  @override
  String get homeDomainHealth => 'Salud';

  @override
  String get homeDomainFinance => 'Finanzas';

  @override
  String get homeDomainEducation => 'Educación';

  @override
  String get homeDomainLife => 'Vida';

  @override
  String get homeDomainVehicle => 'Vehículo';

  @override
  String homeVehicleWithName(Object name) {
    return 'Vehículo · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'ningún vehículo añadido';

  @override
  String homeVehicleService(Object date) {
    return 'servicio $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours h de sueño';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Racha $days días';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes min hoy';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total tareas';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Alineación $score/10';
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
  String get lifeTopBarQuarterlyPlan => 'Vida · Plan trimestral';

  @override
  String get lifeTopBarGoals => 'Vida · Objetivos';

  @override
  String get lifeTopBarCharacter => 'Vida · Carácter';

  @override
  String get lifeTopBarMeditation => 'Vida · Meditación';

  @override
  String get lifeTopBarBreathing => 'Vida · Respiración';

  @override
  String get lifeTopBarVision => 'Vida · Visión';

  @override
  String get lifeTopBarLifestyle => 'Vida · Estilo de vida';

  @override
  String get lifeTopBarFreedom => 'Vida · Simulador de libertad';

  @override
  String get lifeTopBarGratitude => 'Vida · Gratitud';

  @override
  String get lifeCenterScreenTitle => 'Centro de vida';

  @override
  String get lifePillToday => 'Hoy';

  @override
  String get lifePillGoals => 'Objetivos';

  @override
  String get lifePillAlignment => 'Alineación';

  @override
  String get lifePillCharacter => 'Carácter';

  @override
  String get lifePillVision => 'Visión';

  @override
  String get lifeRoleTagPsychologist => 'PSICÓLOGO';

  @override
  String get lifeAddLife => '+ Añadir vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINEACIÓN ESTE MES';

  @override
  String get lifeTodayAlignmentQuestion =>
      '¿QUÉ TAN ALINEADO ESTUVISTE HOY CON TUS VALORES?';

  @override
  String get lifeTodayHabits => 'HÁBITOS DE HOY';

  @override
  String get lifeTodayJournal => 'DIARIO DE HOY';

  @override
  String get lifeHabitsLoading => 'Cargando hábitos…';

  @override
  String get lifeNoHabitsYet => 'Aún no hay hábitos.';

  @override
  String get lifeAddHabit => 'Añadir hábito';

  @override
  String get lifeGoalsLoading => 'Cargando objetivos…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'No hay plan trimestral activo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Crear plan trimestral';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String get lifeThisQuarter => 'Este trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDENCIA DE ALINEACIÓN MENSUAL';

  @override
  String get lifeTrendThisWeek => 'Esta semana';

  @override
  String get lifeTrendAverage => 'Promedio';

  @override
  String get lifeTrendLastWeek => 'Semana pasada';

  @override
  String get lifeTrendTwoWeeksAgo => 'Hace 2 semanas';

  @override
  String get lifeTrendThreeWeeksAgo => 'Hace 3 semanas';

  @override
  String get lifeTrendMonthly => 'Mensual';

  @override
  String get lifeTrendRising => 'al alza';

  @override
  String get lifeTrendFalling => 'a la baja';

  @override
  String get lifeTrendNotEnoughData => 'Aún no hay datos suficientes';

  @override
  String get lifeCharacterEmptyMessage =>
      'Gestiona tus rasgos de carácter en la pantalla de la granja dedicada.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir granja de carácter';

  @override
  String get lifeVisionEmptyMessage =>
      'Escribe tus visiones a 1/3/5/10 años en el cuaderno dedicado.';

  @override
  String get lifeOpenVisionNotebook => 'Abrir cuaderno de visión';

  @override
  String get lifeJournalHint => '¿Qué tienes en mente hoy?';

  @override
  String get lifeSaveArrow => 'Guardar →';

  @override
  String get lifeJournalDefaultTitle => 'Diario';

  @override
  String get lifeJournalSaved => 'Diario guardado';

  @override
  String get lifeHubTitle => 'Vida · Añadir';

  @override
  String get lifeHubSubtitle =>
      'Objetivos, plantillas, herramientas: todo en un menú.';

  @override
  String get lifeHubSectionGoalMgmt => 'OBJETIVOS Y GESTIÓN';

  @override
  String get lifeHubNewGoal => 'Nuevo objetivo';

  @override
  String get lifeHubNewGoalSub => 'Crear un objetivo SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan trimestral';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semanas · visión → tarea';

  @override
  String get lifeHubHabits => 'Hábitos';

  @override
  String get lifeHubHabitsSub => 'Seguimiento + progreso';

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
  String get lifeHubSectionTemplates => 'PLANTILLAS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Marcos de hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditación';

  @override
  String get lifeHubBreathingExercises => 'Ejercicios de respiración';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitud y diario';

  @override
  String get lifeHubGoalFrameworks => 'Marcos de objetivos';

  @override
  String get lifeHubSectionTools => 'HERRAMIENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Proyectos';

  @override
  String get lifeHubProjectsSub => 'Proyectos del trimestre activo';

  @override
  String get lifeHubCharacterFarm => 'Granja de carácter';

  @override
  String get lifeHubCharacterFarmSub => '6 rasgos · hábitos a largo plazo';

  @override
  String get lifeHubVisionNotebook => 'Cuaderno de visión';

  @override
  String get lifeHubVisionNotebookSub => 'Sueños a 1/3/5/10 años';

  @override
  String get lifeHubFreedomSimulator => 'Simulador de libertad';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Ingresos pasivos vs. autonomía de gastos';

  @override
  String get lifeHubLifeJournal => 'Diario de vida';

  @override
  String get lifeHubLifeJournalSub => 'Sentir del momento + reflexión diaria';

  @override
  String get lifeHubBreathingSub => 'Pantalla de práctica';

  @override
  String get lifeHubGratitudeJournal => 'Diario de gratitud';

  @override
  String get lifeHubGratitudeJournalSub => '3 elementos · ritual nocturno';

  @override
  String get lifeHubMeditationProgramsSub => '6 programas · 7-30 días';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Aún no se han añadido hábitos';

  @override
  String get lifeHabitsEmptyHint => 'Toca el botón + de abajo para empezar';

  @override
  String get lifeHabitsAllDone => '¡Genial! ¡Todos los hábitos completados!';

  @override
  String get lifeHabitsKeepGoing => '¡Sigue así, ya casi llegas!';

  @override
  String get lifeHabitChained => 'Encadenado';

  @override
  String get lifeNewHabit => 'Nuevo hábito';

  @override
  String get lifeHabitNameHint => 'Nombre del hábito...';

  @override
  String get lifeChooseIcon => 'Elegir icono';

  @override
  String get lifeFrequency => 'Frecuencia';

  @override
  String get lifeFreqDaily => 'Cada día';

  @override
  String get lifeFreqWeekdays => 'Días laborables';

  @override
  String get lifeFreqWeekends => 'Fines de semana';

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
  String get lifeAddHabitButton => 'Añadir hábito';

  @override
  String get lifeQpEmptyTitle => 'No hay plan trimestral activo';

  @override
  String get lifeQpEmptyBody =>
      'Crea un plan de 12 semanas y\ndirige tu energía a lo importante.';

  @override
  String get lifeQpCreateButton => 'Crear plan trimestral';

  @override
  String get lifeQpNotStarted => 'El plan aún no ha comenzado';

  @override
  String get lifeQpCompleted => 'Plan completado';

  @override
  String get lifeQpVision => 'Visión';

  @override
  String get lifeQpVisionPlaceholder =>
      'Toca para escribir tu visión trimestral...';

  @override
  String get lifeQpAddFirstGoal =>
      'Toca el botón + para añadir tu primer objetivo (máx. 4)';

  @override
  String get lifeQpTimelineTitle => 'Cronograma de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaración de visión';

  @override
  String get lifeQpVisionHint => '¿De qué quieres que trate este trimestre?';

  @override
  String get lifeSave => 'Guardar';

  @override
  String get lifeNewGoalTitle => 'Nuevo objetivo';

  @override
  String get lifeEditGoalTitle => 'Editar objetivo';

  @override
  String get lifeGoalName => 'Nombre del objetivo';

  @override
  String get lifeDescriptionOptional => 'Descripción (opcional)';

  @override
  String get lifeModule => 'Módulo';

  @override
  String get lifeTargetValue => 'Valor objetivo';

  @override
  String get lifeUnit => 'Unidad';

  @override
  String get lifeCurrentValue => 'Valor actual';

  @override
  String get lifePriorityRange => 'Prioridad (1-4)';

  @override
  String get lifeAdd => 'Añadir';

  @override
  String get lifeUpdate => 'Actualizar';

  @override
  String get lifeModuleHealth => 'Salud';

  @override
  String get lifeModuleEducation => 'Educación';

  @override
  String get lifeModuleFinance => 'Finanzas';

  @override
  String get lifeModuleLife => 'Vida';

  @override
  String get lifeDeleteGoalTitle => 'Eliminar objetivo';

  @override
  String get lifeCancel => 'Cancelar';

  @override
  String get lifeDelete => 'Eliminar';

  @override
  String get lifeDeletePlanTitle => 'Eliminar plan';

  @override
  String get lifeDeletePlanConfirm =>
      '¿Seguro que quieres eliminar este plan trimestral?';

  @override
  String get lifeCenterDailyAlignment => 'ALINEACIÓN DIARIA';

  @override
  String get lifeCenterScoreEducation => 'Educación';

  @override
  String get lifeCenterScoreHealth => 'Salud';

  @override
  String get lifeCenterScoreFinance => 'Finanzas';

  @override
  String get lifeCenterScoreLifeCenter => 'Centro de vida';

  @override
  String get lifeCenterScoreSleep => 'Sueño';

  @override
  String get lifeCenterLongTermQuestion =>
      '¿QUÉ HICISTE HOY POR TUS OBJETIVOS A LARGO PLAZO?';

  @override
  String get lifeCenterEntryHint =>
      'P. ej., estudié 2 horas para el examen, envié 3 solicitudes de empleo...';

  @override
  String get lifeCenterCategory => 'CATEGORÍA';

  @override
  String get lifeCenterAddEntry => 'Añadir registro';

  @override
  String get lifeCenterNoEntries =>
      'Aún no hay registros. Reflexiona sobre tu progreso.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Escribe algo sobre tu progreso';

  @override
  String get lifeGoalCreateTitle => 'Crear objetivo';

  @override
  String get lifeGoalCreateSubtitle => 'Define un objetivo SMART';

  @override
  String get lifeGoalInfoSection => 'Detalles del objetivo';

  @override
  String get lifeGoalFieldTitle => 'Título';

  @override
  String get lifeGoalTitleHint => 'El nombre de tu objetivo';

  @override
  String get lifeGoalFieldDescription => 'Descripción';

  @override
  String get lifeGoalDescriptionHint => 'Describe tu objetivo en detalle';

  @override
  String get lifeGoalCategory => 'Categoría';

  @override
  String get lifeGoalCatHealth => 'Salud';

  @override
  String get lifeGoalCatFinance => 'Finanzas';

  @override
  String get lifeGoalCatEducation => 'Educación';

  @override
  String get lifeGoalCatCareer => 'Carrera';

  @override
  String get lifeGoalCatRelationships => 'Relaciones';

  @override
  String get lifeGoalCatPersonalGrowth => 'Crecimiento personal';

  @override
  String get lifeGoalTermType => 'Tipo de plazo';

  @override
  String get lifeGoalTermShort => 'Corto plazo';

  @override
  String get lifeGoalTermShortRange => '1-3 meses';

  @override
  String get lifeGoalTermMedium => 'Mediano plazo';

  @override
  String get lifeGoalTermMediumRange => '3-12 meses';

  @override
  String get lifeGoalTermLong => 'Largo plazo';

  @override
  String get lifeGoalTermLongRange => '1-5 años';

  @override
  String get lifeGoalMeasurable => 'Objetivo medible';

  @override
  String get lifeGoalTargetValue => 'Valor objetivo';

  @override
  String get lifeGoalUnit => 'Unidad';

  @override
  String get lifeGoalUnitHint => 'km, \$, libros...';

  @override
  String get lifeGoalDeadline => 'Fecha límite';

  @override
  String get lifeGoalPickDate => 'Elegir fecha...';

  @override
  String get lifeGoalMilestones => 'Hitos';

  @override
  String get lifeGoalAddMilestone => 'Añadir hito';

  @override
  String get lifeGoalPriority => 'Prioridad';

  @override
  String get lifeGoalPriorityLow => 'Baja';

  @override
  String get lifeGoalPriorityMedium => 'Media';

  @override
  String get lifeGoalPriorityHigh => 'Alta';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Crear objetivo';

  @override
  String get lifeGoalActiveGoals => 'Objetivos activos';

  @override
  String get lifeMilestoneDialogTitle => 'Hito';

  @override
  String get lifeMilestoneNameHint => 'Nombre del subobjetivo';

  @override
  String get lifeMilestoneDateOptional => 'Elegir fecha (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning =>
      'Introduce un título para el objetivo';

  @override
  String get lifeGoalCreated => 'Objetivo creado';

  @override
  String get lifeLifestyleHubTitle => 'Centro de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Ver';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteca';

  @override
  String get lifeLifestyleTabPlay => 'Juegos';

  @override
  String get lifeLifestyleAddComingSoon => 'Próximamente: añadir actividad';

  @override
  String get lifeLifestyleEmptyWatch => 'Aún no hay películas ni series';

  @override
  String get lifeLifestyleEmptyRead => 'Aún no hay libros';

  @override
  String get lifeLifestyleEmptyPlay => 'Aún no hay juegos ni aficiones';

  @override
  String get lifeMeditationTitle => 'Programas de meditación';

  @override
  String get lifeMeditationSubtitle =>
      'Prácticas guiadas de principiante a avanzado';

  @override
  String get lifeMeditationSessions => 'SESIONES';

  @override
  String get lifeMeditationStart => 'INICIAR PROGRAMA';

  @override
  String get lifeBreathingTitle => '4 minutos de respiración.';

  @override
  String get lifeBreathingPhaseInhale => 'inhala';

  @override
  String get lifeBreathingPhaseHold => 'mantén';

  @override
  String get lifeBreathingPhaseExhale => 'exhala';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'box';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilibrio';

  @override
  String get lifeBreathingPatternLong => 'largo';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Reanudar';

  @override
  String get lifeCharacterTitle => 'Granja de carácter.';

  @override
  String get lifeCharacterAvgLast30d => 'PROMEDIO · ÚLTIMOS 30 D';

  @override
  String get lifeCharacterFooter =>
      'Las puntuaciones de los rasgos se calculan automáticamente a partir de la correlación de datos de diario, hábitos, finanzas y estado de ánimo. No se pueden editar manualmente: cambian al vivir.';

  @override
  String get lifeFreedomTitle => '¿Cuánto falta para la libertad?';

  @override
  String get lifeFreedomNetWorth => 'Patrimonio neto';

  @override
  String get lifeFreedomPassiveIncome => 'Ingresos pasivos';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mes · dividendos + intereses';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Lo que quieres gastar al mes';

  @override
  String get lifeFreedomAssumptions => 'SUPUESTOS';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'DCA mensual';

  @override
  String get lifeFreedomAssumptionExpectedReturn =>
      'Rentabilidad anual esperada';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflación';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retiro seguro';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital objetivo';

  @override
  String get lifeFreedomDisclaimer =>
      'Esto es una estimación, no asesoramiento de inversión. Puedes ajustar el modelo desde los supuestos.';

  @override
  String get lifeGratitudeTitle => 'La gratitud de hoy.';

  @override
  String get lifeGratitudePrompt => '\"3 cosas para hoy...\"';

  @override
  String get lifeGratitudeHint1 => 'Primera cosa...';

  @override
  String get lifeGratitudeHint2 => 'Segunda cosa...';

  @override
  String get lifeGratitudeHint3 => 'Tercera cosa...';

  @override
  String get lifeGratitudeSkip => 'Omitir';

  @override
  String get lifeGratitudeSaved => 'Gratitud de hoy guardada.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'PATRÓN DE LOS ÚLTIMOS 7 DÍAS';

  @override
  String get lifeVisionYear1 => 'Dentro de 1 año.';

  @override
  String get lifeVisionYear3 => 'Dentro de 3 años.';

  @override
  String get lifeVisionYear5 => 'Dentro de 5 años.';

  @override
  String get lifeVisionYear10 => 'Dentro de 10 años.';

  @override
  String get lifeVisionEdit => 'Editar';

  @override
  String get lifeVisionChipFamily => '+ familia';

  @override
  String get lifeVisionChipPlace => '+ lugar';

  @override
  String get lifeVisionChipWork => '+ trabajo';

  @override
  String get lifeVisionChipHabit => '+ hábito';

  @override
  String get lifeVisionChipRelationship => '+ relación';

  @override
  String get lifeVisionFooter =>
      'Tu visión alimenta tus objetivos y el panel de alineación. Ver alineación de objetivos →';

  @override
  String get lifeProjectDetailHeader => 'DETALLES DEL PROYECTO';

  @override
  String get lifeProjectStatus => 'ESTADO';

  @override
  String get lifeProjectCompleted => 'Completado';

  @override
  String get lifeProjectInProgress => 'En curso';

  @override
  String get lifeProjectMilestones => 'HITOS';

  @override
  String get lifeProjectRequiredResources => 'RECURSOS NECESARIOS';

  @override
  String get miscVehicleTopBarLabel => 'Áreas · Vehículo';

  @override
  String get miscVehicleHubChip => '+ Combustible / Servicio / Plantilla';

  @override
  String get miscVehiclePillToday => 'Hoy';

  @override
  String get miscVehiclePillService => 'Servicio';

  @override
  String get miscVehiclePillInsurance => 'Seguro';

  @override
  String get miscVehiclePillFuel => 'Combustible';

  @override
  String get miscVehiclePillCost => 'Coste';

  @override
  String get miscVehiclePillVehicles => 'Vehículos';

  @override
  String get miscVehicleHubSheetTitle => 'Vehículo · Añadir';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Añade combustible, servicio, un gasto o una plantilla de mantenimiento.';

  @override
  String get miscVehicleSectionQuickAdd => 'AÑADIR RÁPIDO';

  @override
  String get miscVehicleQuickFuelTitle => 'Repostaje';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, precio, estación';

  @override
  String get miscVehicleQuickServiceTitle => 'Registro de servicio';

  @override
  String get miscVehicleQuickServiceSub => 'Aceite, filtro, piezas';

  @override
  String get miscVehicleQuickExpenseTitle => 'Gasto';

  @override
  String get miscVehicleQuickExpenseSub => 'Aparcamiento, peaje, seguro';

  @override
  String get miscVehicleSectionTemplates => 'PLANTILLAS DE MANTENIMIENTO';

  @override
  String get miscVehicleTplScheduleTitle => 'Calendario de servicio';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · estándar';

  @override
  String get miscVehicleTplByFuelTitle => 'Por tipo de combustible';

  @override
  String get miscVehicleTplByFuelSub =>
      'Gasolina, diésel, específico para híbrido/EV';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparación estacional';

  @override
  String get miscVehicleTplSeasonalSub => 'Invierno (octubre) · Verano (marzo)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'media últimos 30 días';

  @override
  String get miscVehicleKpiThisMonth => 'ESTE MES';

  @override
  String get miscVehicleKpiMonthly => 'MENSUAL';

  @override
  String get miscVehicleKpiMonthlySub => 'combustible + servicio';

  @override
  String get miscProgramsTopBarLabel => 'Programas';

  @override
  String get miscProgramsHeroSubtitle =>
      'Una estructura de varios días, evolución gradual. Un cambio mucho más profundo que un solo hábito.';

  @override
  String get miscSectionActive => 'ACTIVO';

  @override
  String get miscProgramUnknown => 'Desconocido';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTECA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Día $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days días';
  }

  @override
  String get miscProgramCtaActive => 'Activo';

  @override
  String get miscProgramStart => 'Iniciar programa';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Has iniciado el programa \"$name\"';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Error al cargar: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Programa';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Día $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" reanudado';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Día $day completado · $count nuevas rutinas añadidas';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Día $day completado';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" reiniciado';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Has iniciado el programa \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DÍAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" en pausa: reanúdalo cuando quieras';
  }

  @override
  String get miscProgramAbandonTitle => '¿Abandonar el programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" se detendrá. Tu progreso se guarda y puedes reiniciar cuando quieras.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Abandonar';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" detenido';
  }

  @override
  String get miscProgramAbandonFooter => 'Abandonar programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Día $day';
  }

  @override
  String get miscProgramPausedBadge => 'EN PAUSA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" está en pausa. Reanúdalo cuando quieras: continuarás desde el día en que lo dejaste, sin perder ningún día.';
  }

  @override
  String get miscProgramResumeButton => 'Reanudar';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'HOY — DÍA $day';
  }

  @override
  String get miscProgramTodayDone => 'Completado hoy ✓';

  @override
  String get miscProgramCompleteToday => 'Completar hoy';

  @override
  String get miscProgramFinishedBadge => 'COMPLETADO';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days días completados 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crea tu propia rutina en Smart Builder';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · TU CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparando tu carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Informe Z';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count informes';
  }

  @override
  String get miscZRaporuTitle => 'Informe Z diario';

  @override
  String get miscZRaporuSubtitle => 'Resume tu día en 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      '¡Mejora la constancia de tu informe Z diario! Has enviado 4 informes en los últimos 7 días.';

  @override
  String get miscZRaporuRecording => 'Grabando...';

  @override
  String get miscZRaporuTapToSpeak => 'Toca para hablar';

  @override
  String get miscZRaporuTextHint => 'O escribe aquí...';

  @override
  String get miscZRaporuExtractFields => 'Áreas a extraer';

  @override
  String get miscZRaporuModuleHealth => 'Salud';

  @override
  String get miscZRaporuModuleFinance => 'Finanzas';

  @override
  String get miscZRaporuModuleEducation => 'Educación';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar mi informe';

  @override
  String get miscZRaporuExtractedData => 'Datos extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Informes anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count datos extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Introduce texto o graba';

  @override
  String get miscZRaporuProcessing => 'Procesando informe...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMACIÓN';

  @override
  String get miscPaywallDisclaimerBody =>
      'La suscripción se renueva automáticamente al final de cada periodo; puedes cancelarla cuando quieras. El pago se realiza a través de App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Derecho de desistimiento';

  @override
  String get miscPaywallTermsOfUse => 'Condiciones de uso';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidad';

  @override
  String get miscPaywallFree => 'Gratis';

  @override
  String get miscPaywallProductUnavailable =>
      'El producto seleccionado no se puede obtener de la tienda en este momento. Inténtalo de nuevo en unos segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'Tu compra está pendiente de aprobación. Te avisaremos cuando se confirme.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Error al restaurar: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Error en la compra: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain es una función Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Inicia tu suscripción para desbloquear todas las áreas y acceder a analíticas avanzadas.';

  @override
  String get miscPaywallUpgrade => 'Mejorar';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexión';

  @override
  String get miscWeeklyTitle => 'Informe Z';

  @override
  String get miscWeeklySectionEssence => 'LA ESENCIA DE ESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXIÓN · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETIRO DE 3 PREGUNTAS';

  @override
  String get miscErrorStateTitle => 'Algo salió mal';

  @override
  String get onboardingConsentDialogTitle => 'Confirmaciones finales';

  @override
  String get onboardingConsentIntro =>
      'Antes de empezar a usar LifeOS, necesitamos las siguientes confirmaciones:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'He leído y acepto la política de privacidad';

  @override
  String get onboardingConsentPrivacyLink => 'Leer la política de privacidad';

  @override
  String get onboardingConsentTermsTitle => 'Acepto los términos de uso';

  @override
  String get onboardingConsentTermsLink => 'Leer los términos';

  @override
  String get onboardingConsentAiTitle =>
      'Activar las funciones de IA (las consultas se envían a Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'Tus datos anteriores NO se usan para entrenar la IA. Puedes desactivarlo luego en Yo → Privacidad.';

  @override
  String get onboardingConsentSyncTitle =>
      'Sincronización en la nube (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Déjalo desactivado si lo prefieres.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar y empezar';

  @override
  String get onboardingRecoTopBar => 'Recomendado para ti';

  @override
  String get onboardingRecoTitle => '¿Por dónde empezamos?';

  @override
  String get onboardingRecoSubtitle =>
      'Elige un área: te sugeriré un conjunto inicial respaldado por la ciencia.';

  @override
  String get onboardingRecoFocusSleep => 'Dormir mejor';

  @override
  String get onboardingRecoFocusFitness => 'Movimiento';

  @override
  String get onboardingRecoFocusMind => 'Mente / estrés';

  @override
  String get onboardingRecoFocusLearning => 'Aprendizaje / enfoque';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrición';

  @override
  String get onboardingRecoFocusNewHabit => 'Nuevo hábito';

  @override
  String get onboardingRecoSeededNote =>
      'Seleccionado a partir de tus respuestas de incorporación: cámbialo si quieres.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TIEMPO DIARIO';

  @override
  String get onboardingRecoTimeLow => 'Poco · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Medio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Mucho · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quiero un programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Añade un recorrido gradual de varios días.';

  @override
  String get onboardingRecoForYouLabel => 'PARA TI';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Recorrido guiado';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTINAS';

  @override
  String get onboardingRecoAddAllButton => 'Añadir todo';

  @override
  String get onboardingRecoSkip => 'Omitir por ahora';

  @override
  String get onboardingPersonaHeaderLabel => 'SELECCIÓN DE IDENTIDAD';

  @override
  String get onboardingPersonaTitle => '¿Quién eres?';

  @override
  String get onboardingPersonaSubtitle =>
      'Tu elección construye LifeOS a tu alrededor: los paneles, los objetivos predeterminados y las sugerencias de IA se adaptan en consecuencia.';

  @override
  String get onboardingPersonaConfirmEmpty => 'ELIGE UNA IDENTIDAD';

  @override
  String get onboardingPersonaConfirmSelected => 'CONFIRMAR MI IDENTIDAD →';

  @override
  String get onboardingPersonaAthleteTitle => 'Deportista';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Rendimiento, recuperación, entrenamiento';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profesional';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Productividad, finanzas, equilibrio';

  @override
  String get onboardingPersonaStudentTitle => 'Estudiante';

  @override
  String get onboardingPersonaStudentTagline =>
      'Estudio, tarjetas, concentración';

  @override
  String get onboardingPersonaParentTitle => 'Madre/Padre';

  @override
  String get onboardingPersonaParentTagline => 'Familia, rutina, planificación';

  @override
  String get onboardingPersonaRetireeTitle => 'Jubilado';

  @override
  String get onboardingPersonaRetireeTagline =>
      'Salud, vida social, pasatiempos';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Emprendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKR, métricas, crecimiento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizado';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos los paneles activados, configúralo tú';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de salud';

  @override
  String get onboardingHealthStep1Title => 'Información básica';

  @override
  String get onboardingHealthStep1Desc =>
      'Los necesitamos para calcular con precisión tu TMB y tu GET.';

  @override
  String get onboardingHealthFillAllError => 'Completa todos los campos';

  @override
  String get onboardingHealthGenderMale => 'Hombre';

  @override
  String get onboardingHealthGenderFemale => 'Mujer';

  @override
  String get onboardingHealthFieldAge => 'Edad';

  @override
  String get onboardingHealthFieldHeight => 'Altura';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Historial médico';

  @override
  String get onboardingHealthStep2Desc =>
      '¿Tienes alguna afección, alergia o medicación activa?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Añadir elemento médico (opcional)';

  @override
  String get onboardingHealthStep3Title => 'Objetivo principal';

  @override
  String get onboardingHealthStep3Desc => '¿Qué quieres lograr?';

  @override
  String get onboardingHealthGoalCut => 'Pérdida de grasa';

  @override
  String get onboardingHealthGoalBulk => 'Aumento de masa';

  @override
  String get onboardingHealthGoalMaintain => 'Mantener';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposición';

  @override
  String get onboardingHealthStep4Title => 'Nivel de actividad';

  @override
  String get onboardingHealthStep4Desc => '¿Qué tan activo eres en promedio?';

  @override
  String get onboardingHealthActivitySedentary => 'Sedentario (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Ligero (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Moderado (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Activo (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Preferencia dietética';

  @override
  String get onboardingHealthStep5Desc =>
      '¿Cómo prefieres distribuir tus macronutrientes?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrado';

  @override
  String get onboardingHealthDietHighProtein => 'Alto en proteínas';

  @override
  String get onboardingHealthDietLowCarb => 'Bajo en carbohidratos';

  @override
  String get onboardingHealthStep6Title => 'Estructura de entrenamiento';

  @override
  String get onboardingHealthStep6Desc =>
      'Define tu división de entrenamiento semanal.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Borrador de la estructura de división... Toca Siguiente por ahora.';

  @override
  String get onboardingHealthStep7Title => 'Creador de ejercicios';

  @override
  String get onboardingHealthStep7Desc => 'Elige tus ejercicios para cada día.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crea tu rutina... Toca Siguiente para pasar al cardio';

  @override
  String get onboardingHealthStep8Title => 'Objetivo de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minutos objetivo semanales.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutos / semana';

  @override
  String get onboardingHealthStep9Title => 'Objetivo de agua';

  @override
  String get onboardingHealthStep9Desc =>
      'Recomendamos 35 ml por kg de peso corporal.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / día';

  @override
  String get onboardingHealthStep10Title => 'Objetivo de sueño';

  @override
  String get onboardingHealthStep10Desc => 'Apunta a 7–9 horas por noche.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar y crear el motor';

  @override
  String get onboardingHealthStep11Desc =>
      'Aquí están tus valores de referencia calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Objetivo';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calorías objetivo';

  @override
  String get onboardingHealthSummaryProtein => 'Proteína';

  @override
  String get onboardingHealthSummaryFat => 'Grasa';

  @override
  String get onboardingHealthSummaryCarbs => 'Carbohidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Creando...';

  @override
  String get onboardingHealthSubmitButton => 'Completar configuración';

  @override
  String get onboardingWizardBack => 'Atrás';

  @override
  String get onboardingFinanceAppBarTitle => 'Configuración de finanzas';

  @override
  String get onboardingFinanceSkip => 'Omitir';

  @override
  String get onboardingFinanceStep1Title => 'Tipo de ingresos';

  @override
  String get onboardingFinanceStep1Subtitle =>
      '¿Cómo obtienes tus ingresos principales?';

  @override
  String get onboardingFinanceIncomeSalary => 'Salario';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Autónomo';

  @override
  String get onboardingFinanceIncomeMixed => 'Mixto';

  @override
  String get onboardingFinancePayFreqLabel => 'FRECUENCIA DE PAGO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'Quincenal';

  @override
  String get onboardingFinancePayMonthly => 'Mensual';

  @override
  String get onboardingFinanceStep2Title => 'Cifras mensuales';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Introduce tus importes mensuales aproximados.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Ingresos mensuales';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Gastos fijos mensuales';

  @override
  String get onboardingFinanceDailyNetBudget => 'Presupuesto neto diario';

  @override
  String get onboardingFinanceStep3Title => 'Obligaciones';

  @override
  String get onboardingFinanceStep3Subtitle =>
      '¿Tienes deudas activas u obligaciones en curso?';

  @override
  String get onboardingFinanceDebtNo => 'Sin deudas';

  @override
  String get onboardingFinanceDebtYes => 'Con deudas';

  @override
  String get onboardingFinanceObligationLabel => 'NIVEL DE OBLIGACIÓN';

  @override
  String get onboardingFinanceLevelLow => 'Bajo';

  @override
  String get onboardingFinanceLevelMedium => 'Medio';

  @override
  String get onboardingFinanceLevelHigh => 'Alto';

  @override
  String get onboardingFinanceStep4Title => 'Perfil de riesgo';

  @override
  String get onboardingFinanceStep4Subtitle =>
      '¿Qué tan cómodo te sientes con el riesgo de inversión?';

  @override
  String get onboardingFinanceRiskConservative => 'Conservador';

  @override
  String get onboardingFinanceRiskBalanced => 'Equilibrado';

  @override
  String get onboardingFinanceRiskAggressive => 'Agresivo';

  @override
  String get onboardingFinanceHorizonLabel => 'HORIZONTE DE INVERSIÓN';

  @override
  String get onboardingFinanceHorizonShort => 'Corto (< 2 años)';

  @override
  String get onboardingFinanceHorizonMedium => 'Medio (2–5 años)';

  @override
  String get onboardingFinanceHorizonLong => 'Largo (5+ años)';

  @override
  String get onboardingFinanceStep5Title => 'Cartera';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Añade tus activos actuales si quieres. Puedes omitir este paso.';

  @override
  String get onboardingFinanceAddAsset => 'Añadir activo';

  @override
  String get onboardingFinanceStep6Title => 'Objetivos de ahorro';

  @override
  String get onboardingFinanceStep6Subtitle =>
      'Establece tus objetivos financieros.';

  @override
  String get onboardingFinanceSavingsRate => 'Tasa de ahorro';

  @override
  String get onboardingFinanceEmergencyFund => 'Fondo de emergencia';

  @override
  String get onboardingFinanceMonthlySavings => 'Ahorro mensual';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Objetivo de fondo de emergencia';

  @override
  String get onboardingFinanceStep7Title => 'Revisar y crear';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Tu entorno financiero está listo.';

  @override
  String get onboardingFinanceSubmitButton => 'Finalizar configuración';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de ingresos';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Frecuencia de pago';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Gastos fijos';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Perfil de riesgo';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horizonte';

  @override
  String get onboardingFinanceSummaryAssets => 'Activos';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Ahorro objetivo';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Añadir activo';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nombre (opcional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancelar';

  @override
  String get onboardingFinanceDialogAdd => 'Añadir';

  @override
  String get routinesTopBarTitle => 'Mis rutinas';

  @override
  String get routinesNewFab => 'Nueva rutina';

  @override
  String get routinesModuleAll => 'Todas';

  @override
  String get routinesModuleHealth => 'Salud';

  @override
  String get routinesModuleLife => 'Vida';

  @override
  String get routinesModuleEducation => 'Educación';

  @override
  String get routinesModuleFinance => 'Finanzas';

  @override
  String get routinesActiveHeading => 'Rutinas activas';

  @override
  String get routinesSearchHint => 'Buscar rutinas…';

  @override
  String get routinesNoFilterMatch => 'Ninguna rutina coincide con los filtros';

  @override
  String get routinesEmptyTitle => 'Aún no tienes rutinas';

  @override
  String get routinesEmptySubtitle =>
      'Elige una de la biblioteca de plantillas o crea la tuya desde cero.';

  @override
  String get routinesBrowseTemplates => 'Explorar plantillas';

  @override
  String get routinesDeleteDialogTitle => '¿Eliminar rutina?';

  @override
  String get routinesCancel => 'Cancelar';

  @override
  String get routinesDelete => 'Eliminar';

  @override
  String get routinesGentleStreakTooltip => 'Racha amable: 1 salto permitido';

  @override
  String get routinesCompleteTodayTooltip => 'Completar hoy';

  @override
  String get routinesDetailTopBarTitle => 'Rutina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Racha amable';

  @override
  String get routinesPillStrictStreak => 'Racha estricta';

  @override
  String get routinesHeatmapSectionLabel => 'ÚLTIMAS 12 SEMANAS';

  @override
  String get routinesConsistencySectionLabel =>
      'CONSTANCIA · PROMEDIO DE 7 DÍAS';

  @override
  String get routinesEditButton => 'Editar';

  @override
  String get routinesCompleteTodayButton => 'Completar hoy';

  @override
  String get routinesDeleteRoutineButton => 'Eliminar rutina';

  @override
  String get routinesTemplateSourceLabel => 'FUENTE DE LA PLANTILLA';

  @override
  String get routinesIdentityLabel => 'IDENTIDAD · POR QUÉ';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Tu curva de constancia aparecerá aquí a medida que completes algunos días.';

  @override
  String get routinesBuilderEditTopBar => 'Editar';

  @override
  String get routinesBuilderNewTopBar => 'Nueva rutina';

  @override
  String get routinesBuilderEditHeading => 'Editar rutina';

  @override
  String get routinesBuilderNewHeading => 'Rutina desde cero';

  @override
  String get routinesBuilderEditSubtitle =>
      'Actualiza los campos de esta rutina. Se conservan las finalizaciones anteriores.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Añade la tuya en lugar de una plantilla. Todo en una sola pantalla.';

  @override
  String get routinesBuilderNameLabel => 'Nombre';

  @override
  String get routinesBuilderNameHint => 'p. ej. 10 min de meditación matinal';

  @override
  String get routinesBuilderIdentityLabel => 'Identidad · Por qué (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      '¿En quién te convierte esta rutina? Los hábitos basados en la identidad duran más.';

  @override
  String get routinesBuilderIdentityHint =>
      'p. ej. Quiero ser una persona sana y disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => '¿Cómo lo registras?';

  @override
  String get routinesKindCheckbox => 'Marca';

  @override
  String get routinesKindQuantity => 'Cantidad';

  @override
  String get routinesKindDuration => 'Duración (min)';

  @override
  String get routinesKindTargetByDate => 'Con fecha';

  @override
  String get routinesKindAvoid => 'Dejar';

  @override
  String get routinesHealthSourceSteps => 'Pasos';

  @override
  String get routinesHealthSourceSleep => 'Sueño';

  @override
  String get routinesHealthSourceWorkout => 'Entrenamiento';

  @override
  String get routinesModuleLifeChip => 'Vida';

  @override
  String get routinesWeekdayMon => 'Lun';

  @override
  String get routinesWeekdayTue => 'Mar';

  @override
  String get routinesWeekdayWed => 'Mié';

  @override
  String get routinesWeekdayThu => 'Jue';

  @override
  String get routinesWeekdayFri => 'Vie';

  @override
  String get routinesWeekdaySat => 'Sáb';

  @override
  String get routinesWeekdaySun => 'Dom';

  @override
  String get routinesBuilderNotFoundSnack => 'Rutina no encontrada';

  @override
  String get routinesBuilderNameRequiredSnack => 'La rutina necesita un nombre';

  @override
  String get routinesBuilderPickDaySnack => 'Elige al menos un día';

  @override
  String get routinesAvoidExplainer =>
      'Rutina para dejar algo: evitas algo que no quieres hacer (alcohol, pantallas, tabaco…). Marca cada día limpio — tu racha cuenta los \"días limpios\".';

  @override
  String get routinesTargetHint3 => 'Objetivo (p. ej. 3)';

  @override
  String get routinesUnitHintGlass => 'Unidad (p. ej. vaso)';

  @override
  String get routinesDurationHint20 => 'Duración en minutos (p. ej. 20)';

  @override
  String get routinesTargetHint5 => 'Objetivo (p. ej. 5)';

  @override
  String get routinesUnitHintKg => 'Unidad (p. ej. kg)';

  @override
  String get routinesPickEndDate => 'Elegir fecha de fin';

  @override
  String get routinesHealthAutoLabel =>
      'Completar automáticamente desde Salud (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect marca esta rutina automáticamente cuando tus pasos diarios superan los 7.000. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Esta rutina se completa automáticamente cuando tu sueño nocturno supera las 6 horas (360 min). El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Esta rutina se completa automáticamente cuando hay un entrenamiento registrado ese día. El permiso se solicita en el dispositivo.';

  @override
  String get routinesAreaLabel => '¿Qué área?';

  @override
  String get routinesFrequencyLabel => 'Frecuencia';

  @override
  String get routinesFreqDailySegment => 'Todos los días';

  @override
  String get routinesFreqSpecificDaysSegment => 'Días específicos';

  @override
  String get routinesDescriptionLabel => 'Descripción (opcional)';

  @override
  String get routinesDescriptionHint => 'p. ej. Todos los días al despertar';

  @override
  String get routinesReminderLabel => 'Recordatorio';

  @override
  String get routinesReminderNone => 'Sin recordatorio (añadir)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      'El sistema de notificaciones llegará en una próxima actualización; por ahora solo se guarda.';

  @override
  String get routinesCriticalLabel => 'Rutina crítica';

  @override
  String get routinesCriticalSub =>
      'Saltarte esta rutina le da al día una puntuación de \"a medias\"';

  @override
  String get routinesGentleStreakLabel => 'Racha amable';

  @override
  String get routinesGentleStreakSub =>
      'Activado: 1 salto permitido. Desactivado: estricto — un solo fallo reinicia la racha.';

  @override
  String get routinesSaveChangesButton => 'Guardar cambios';

  @override
  String get routinesSaveRoutineButton => 'Guardar rutina';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Las notificaciones y la vinculación con rastreadores llegarán en una próxima actualización.';

  @override
  String get routinesInsightsTopBar => 'Estadísticas';

  @override
  String get routinesInsightsEmpty =>
      'Aún no hay rutinas. Tus estadísticas aparecerán aquí a medida que añadas y completes algunas rutinas.';

  @override
  String get routinesInsightsHeading => 'Estadísticas de rutinas';

  @override
  String get routinesStatActive => 'Rutinas activas';

  @override
  String get routinesStatTotalCompletions => 'Finalizaciones totales';

  @override
  String get routinesStatLast30 => 'Últimos 30 días';

  @override
  String get routinesStatConsistency => 'Constancia';

  @override
  String get routinesInsightMostConsistent => 'Más constante';

  @override
  String get routinesInsightStrongestWeekday => 'Tu día más fuerte';

  @override
  String get routinesModuleBreakdownLabel => 'DESGLOSE POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SALUD';

  @override
  String get routinesHealthSyncDescription =>
      'Lee los datos de pasos, sueño y entrenamiento de Apple Health / Health Connect y completa automáticamente las rutinas coincidentes. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'No se pudieron leer los datos de salud — se requiere permiso en el dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'No se encontraron datos de salud coincidentes para completar.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizando…';

  @override
  String get routinesHealthSyncButton => 'Sincronizar con datos de salud';

  @override
  String get routinesValueCheckInEnterValue => 'Introduce el valor de hoy';

  @override
  String get routinesValueCheckInValueHint => 'Valor';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (opcional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Introduce un número válido';

  @override
  String get routinesValueCheckInCancel => 'Cancelar';

  @override
  String get routinesSaveButton => 'Guardar';

  @override
  String get routinesTodaySectionLabel => 'MIS RUTINAS';

  @override
  String get routinesTodaySeeAll => 'Ver todas';

  @override
  String get routinesTodayEmptyTitle => 'Aún no tienes rutinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Elige una de la biblioteca de plantillas o crea tu propia rutina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Racha amable';

  @override
  String get routinesTodayCompleteTooltip => 'Completar';

  @override
  String get routinesMonthJan => 'Ene';

  @override
  String get routinesMonthFeb => 'Feb';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Abr';

  @override
  String get routinesMonthMay => 'May';

  @override
  String get routinesMonthJun => 'Jun';

  @override
  String get routinesMonthJul => 'Jul';

  @override
  String get routinesMonthAug => 'Ago';

  @override
  String get routinesMonthSep => 'Sep';

  @override
  String get routinesMonthOct => 'Oct';

  @override
  String get routinesMonthNov => 'Nov';

  @override
  String get routinesMonthDec => 'Dic';

  @override
  String get settingsTopBarTitle => 'Ajustes';

  @override
  String get settingsHeroTitle => 'Yo.';

  @override
  String get settingsSectionProfile => 'PERFIL';

  @override
  String get settingsRowIdentityTitle => 'Tu identidad';

  @override
  String get settingsRowIdentitySub =>
      'Biométricas, objetivos, ventana de sueño';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'Persona del mentor';

  @override
  String get settingsRowMentorPersonaSub =>
      'Elige el tono de coaching de la IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memoria de la IA';

  @override
  String get settingsRowAiMemorySub => 'Datos que la IA recuerda sobre ti';

  @override
  String get settingsRowRoutinesTitle => 'Mis rutinas';

  @override
  String get settingsRowRoutinesSub =>
      'Ver, completar y editar rutinas activas';

  @override
  String get settingsRowInsightsTitle => 'Perspectivas';

  @override
  String get settingsRowInsightsSub =>
      'Constancia, rutina más estable, distribución de módulos';

  @override
  String get settingsRowBrainSetupTitle => 'Configuración del cerebro';

  @override
  String get settingsRowBrainSetupSub =>
      'Alimenta el cerebro con tu perfil de salud + yo actual/ideal + objetivos';

  @override
  String get settingsRowBrainInsightsTitle => 'Perspectivas del cerebro';

  @override
  String get settingsRowBrainInsightsSub =>
      'Patrones entre áreas + haz preguntas personales al cerebro';

  @override
  String get settingsRowZReportTitle => 'Informe Z (Diario)';

  @override
  String get settingsRowZReportSub =>
      'Registra tu día en el cerebro cada noche por voz o texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Ajustes del cerebro';

  @override
  String get settingsRowBrainSettingsSub =>
      'Estado del modelo + descarga + privacidad + reiniciar el cerebro';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de varios días: reinicio matutino de 21 días, etc.';

  @override
  String get settingsRowHouseholdTitle => 'Hogar';

  @override
  String get settingsRowHouseholdSub => 'Comparte datos con familia / pareja';

  @override
  String get settingsSectionFinance => 'FINANZAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Reglas de categoría automáticas';

  @override
  String get settingsRowCategoryRulesSub =>
      'Comercio → asignación de categoría';

  @override
  String get settingsRowSubscriptionsTitle => 'Suscripciones';

  @override
  String get settingsRowSubscriptionsSub =>
      'Seguimiento de suscripciones activas y sin usar';

  @override
  String get settingsSectionAccount => 'CUENTA';

  @override
  String get settingsRowSignInTitle => 'Iniciar sesión / Registrarse';

  @override
  String get settingsRowSignInSub => 'Para la sincronización en la nube';

  @override
  String get settingsRowSignOutTitle => 'Cerrar sesión';

  @override
  String get settingsRowSignOutSub =>
      'La sincronización en la nube se detiene en este dispositivo';

  @override
  String get settingsSignOutDialogTitle => '¿Cerrar sesión?';

  @override
  String get settingsSignOutDialogBody =>
      'Tus datos locales permanecen en este dispositivo. La sincronización en la nube se pausa hasta que vuelvas a iniciar sesión.';

  @override
  String get settingsSignedOutSnack => 'Sesión cerrada.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'No se pudo cerrar sesión: $error';
  }

  @override
  String get settingsRowPlansTitle => 'Planes / Mejorar';

  @override
  String get settingsRowPlansSub =>
      'Gratis / Medio / Completo: 1 mes de prueba gratis';

  @override
  String get settingsSectionData => 'DATOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorías';

  @override
  String get settingsRowCategoriesSub =>
      'Categorías de seguimiento activas y archivadas';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteca de plantillas';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Más de 60 planes listos · entrenamiento, nutrición, finanzas, hábitos';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizar ahora';

  @override
  String get settingsRowSyncNowSub => 'Sincronización manual con la nube';

  @override
  String get settingsSyncStartedSnack => 'Sincronización iniciada.';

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
  String get settingsRowExportSub => 'Descargar JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Informe médico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Comparte un resumen claro de tus datos de salud';

  @override
  String get doctorReportPeriodTitle => 'Período del informe';

  @override
  String get doctorReportPeriod7 => 'Últimos 7 días';

  @override
  String get doctorReportPeriod30 => 'Últimos 30 días';

  @override
  String get doctorReportPeriod90 => 'Últimos 90 días';

  @override
  String get doctorReportNote =>
      'El PDF se genera en inglés para compartirlo fácilmente con profesionales. Nada sale de tu dispositivo a menos que lo compartas.';

  @override
  String get doctorReportGenerate => 'Generar y compartir';

  @override
  String doctorReportFailed(Object error) {
    return 'No se pudo generar el informe: $error';
  }

  @override
  String get settingsRowBackupTitle => 'Copia de seguridad';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'Archivo';

  @override
  String get settingsRowArchiveSub => 'Todos los informes mensuales';

  @override
  String get settingsSectionDiagnostics => 'DIAGNÓSTICO';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnóstico';

  @override
  String get settingsRowDiagnosticsSub =>
      'Registros de estado de la app, informes de fallos';

  @override
  String get settingsRowHealthLogsTitle => 'Registros de estado';

  @override
  String get settingsRowHealthLogsSub =>
      'Diario detallado del estado de la app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidad';

  @override
  String get settingsRowPrivacySub => 'RGPD y exclusión de Sentry';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get settingsRowPrivacyPolicySub => 'Uso de datos, RGPD, KVKK';

  @override
  String get settingsRowTermsTitle => 'Condiciones de uso';

  @override
  String get settingsRowTermsSub =>
      'Términos del servicio, reglas de suscripción';

  @override
  String get settingsSectionAccountActions => 'ACCIONES DE CUENTA';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Eliminar mi cuenta permanentemente';

  @override
  String get settingsRowDeleteAccountSub =>
      'Se eliminan todos tus datos. No se puede deshacer.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Sistema operativo de vida personal offline-first.';

  @override
  String get settingsDeleteDialogTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteConfirmWord => 'ELIMINAR';

  @override
  String get settingsDeleteDialogIntro =>
      'Si eliminas tu cuenta, ocurre lo siguiente:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Se eliminan todos tus datos (hábitos, objetivos, registros).';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Si tienes una suscripción activa, debes cancelarla por separado en App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta acción no se puede deshacer.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, escribe \"ELIMINAR\" abajo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Eliminar mi cuenta';

  @override
  String get settingsAccountDeletedSnack =>
      'Tu cuenta ha sido eliminada. Cerrando sesión...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'No se pudo eliminar la cuenta: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'Crear hogar';

  @override
  String get settingsHouseholdCreateDialogHint => 'Casa';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Unirse con código';

  @override
  String get settingsHouseholdJoinedSnack => 'Te uniste al hogar.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'Para compartir un hogar, crea primero una cuenta — Ajustes → Cuenta.';

  @override
  String get settingsDialogDismissButton => 'Descartar';

  @override
  String get settingsDialogConfirmButton => 'Aceptar';

  @override
  String get settingsHouseholdEmptyHero => 'Hogar.';

  @override
  String get settingsHouseholdEmptyLabel => 'AÚN SIN HOGAR';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Crea un hogar: tu pareja, hijo o invitado puede compartir contigo las áreas que elijas.\"';

  @override
  String get settingsHouseholdCreateButton => 'Crear hogar';

  @override
  String get settingsHouseholdJoinButton => 'Unirse con código';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Hogar: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count MIEMBROS · 5 COMPARTIDOS';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      'El uso compartido es en tiempo real; un registro de un miembro aparece al instante para todos. El propietario siempre puede acceder a todos los datos.';

  @override
  String get settingsHouseholdSelf => 'Tú';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"propietario\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'miembro\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => 'propietario';

  @override
  String get settingsHouseholdRolePartner => 'pareja';

  @override
  String get settingsHouseholdRoleGuest => 'invitado';

  @override
  String get settingsHouseholdShareLevelFull => 'acceso total';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'solo lectura';

  @override
  String get settingsHouseholdShareNotShared => 'no compartido';

  @override
  String get settingsDomainFinance => 'Finanzas';

  @override
  String get settingsDomainLife => 'Vida';

  @override
  String get settingsDomainHealth => 'Salud';

  @override
  String get settingsDomainVehicle => 'Vehículo';

  @override
  String get settingsDomainCalendar => 'Calendario';

  @override
  String get settingsDomainEducation => 'Educación';

  @override
  String get settingsHouseholdGenerateInviteLoading =>
      'Generando código de invitación…';

  @override
  String get settingsHouseholdGenerateInvite => 'Generar código de invitación';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"El código es válido por 72 horas. Un nuevo miembro solo ve los permisos que le concedes.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Comparte este código: válido hasta que se una una persona.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'Válido por 72 horas';

  @override
  String get settingsHouseholdCopyButton => 'Copiar';

  @override
  String get settingsHouseholdShareButton => 'Compartir';

  @override
  String get settingsMemoryHero => 'Lo que la IA recuerda.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count DATOS GUARDADOS';
  }

  @override
  String get settingsMemoryComposerHint => 'Añade un dato nuevo...';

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
    return 'Salud · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanzas · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Educación · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Vida · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Vehículo · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'La IA lee estos datos antes de cada respuesta y la personaliza para ti.';

  @override
  String get settingsMentorSaveButton => 'Guardar';

  @override
  String get settingsMentorSectionLabel => 'PERSONA DEL MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      '\"Elige un tono. La IA dará todas sus respuestas con esta voz.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Entrenador tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Entrenador exigente';

  @override
  String get settingsMentorPersonaStoicName => 'Sabio estoico';

  @override
  String get settingsMentorFooter =>
      'La persona determina las frases diarias de la IA, las preguntas de reflexión y los resúmenes del informe Z. Puedes cambiarla en cualquier momento durante un chat.';

  @override
  String get settingsProfileAppBarTitle => 'Perfil';

  @override
  String get settingsProfileSectionPersonal => 'Información personal';

  @override
  String get settingsProfileFieldFullName => 'Nombre completo';

  @override
  String get settingsProfileFieldEmail => 'Correo electrónico';

  @override
  String get settingsProfileFieldBirthDate => 'Fecha de nacimiento';

  @override
  String get settingsProfileFieldGender => 'Sexo';

  @override
  String get settingsProfileFieldHeight => 'Estatura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'Grupo sanguíneo';

  @override
  String get settingsProfileFieldChronicDiseases => 'Enfermedades crónicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separar con comas';

  @override
  String get settingsProfileSectionGoals => 'Objetivos';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorías diarias';

  @override
  String get settingsProfileGoalDailyWater => 'Agua diaria';

  @override
  String get settingsProfileGoalSleep => 'Objetivo de sueño';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Ejercicio semanal';

  @override
  String get settingsProfileGoalMonthlySavings => 'Ahorro mensual';

  @override
  String get settingsProfileGoalYearlyReading => 'Lectura anual';

  @override
  String get settingsProfileUnitHours => 'horas';

  @override
  String get settingsProfileUnitDays => 'días';

  @override
  String get settingsProfileUnitBooks => 'libros';

  @override
  String get settingsProfileSectionPreferences => 'Preferencias';

  @override
  String get settingsProfileFieldLanguage => 'Idioma';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Actualizar perfil';

  @override
  String get settingsProfileUpdatedSnack => 'Perfil actualizado';

  @override
  String get todayDomainFinance => 'Finanzas';

  @override
  String get todayDomainEducation => 'Educación';

  @override
  String get todayDomainLife => 'Vida';

  @override
  String get todayDomainVehicle => 'Vehículo';

  @override
  String get todayGreetingMorning => 'Buenos días';

  @override
  String get todayGreetingAfternoon => 'Buenas tardes';

  @override
  String get todayGreetingEvening => 'Buenas noches';

  @override
  String get todayGreetingNight => 'Buenas noches';

  @override
  String todayStreakDays(Object days) {
    return '$days días';
  }

  @override
  String get todaySectionQuickAdd => 'AÑADIR RÁPIDO';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ comida';

  @override
  String get todayQuickChipTransaction => '+ transacción';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ estado de ánimo';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'DIARIO';

  @override
  String get todayJournalHint => '¿Qué tienes en mente hoy?';

  @override
  String get todayJournalSave => 'Guardar →';

  @override
  String get todayJournalDefaultTitle => 'Diario';

  @override
  String get todayMonthJanuary => 'Enero';

  @override
  String get todayMonthFebruary => 'Febrero';

  @override
  String get todayMonthMarch => 'Marzo';

  @override
  String get todayMonthApril => 'Abril';

  @override
  String get todayMonthMay => 'Mayo';

  @override
  String get todayMonthJune => 'Junio';

  @override
  String get todayMonthJuly => 'Julio';

  @override
  String get todayMonthAugust => 'Agosto';

  @override
  String get todayMonthSeptember => 'Septiembre';

  @override
  String get todayMonthOctober => 'Octubre';

  @override
  String get todayMonthNovember => 'Noviembre';

  @override
  String get todayMonthDecember => 'Diciembre';

  @override
  String get todayWeekdayMonday => 'Lunes';

  @override
  String get todayWeekdayTuesday => 'Martes';

  @override
  String get todayWeekdayWednesday => 'Miércoles';

  @override
  String get todayWeekdayThursday => 'Jueves';

  @override
  String get todayWeekdayFriday => 'Viernes';

  @override
  String get todayWeekdaySaturday => 'Sábado';

  @override
  String get todayWeekdaySunday => 'Domingo';

  @override
  String get todayWeekdayShortMon => 'Lun';

  @override
  String get todayWeekdayShortTue => 'Mar';

  @override
  String get todayWeekdayShortWed => 'Mié';

  @override
  String get todayWeekdayShortThu => 'Jue';

  @override
  String get todayWeekdayShortFri => 'Vie';

  @override
  String get todayWeekdayShortSat => 'Sáb';

  @override
  String get todayWeekdayShortSun => 'Dom';

  @override
  String get todayTabToday => 'Hoy';

  @override
  String get todayTabAreas => 'Áreas';

  @override
  String get todayTabInsights => 'Perspectivas';

  @override
  String get todayTabMe => 'Yo';

  @override
  String get todayHowComputedHeader => 'CÓMO SE CALCULA';

  @override
  String get todaySleepTitle => 'Sueño';

  @override
  String get todaySleepManualEntryHeader => 'REGISTRO MANUAL DE SUEÑO';

  @override
  String get todaySleepBedtime => 'Hora de acostarse';

  @override
  String get todaySleepWaketime => 'Hora de despertar';

  @override
  String get todaySleepSol => 'Latencia del sueño (SOL)';

  @override
  String get todaySleepWaso => 'Despertares nocturnos (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Guardar datos de sueño';

  @override
  String get todaySaved => 'Guardado';

  @override
  String get todaySectionLast7Days => 'ÚLTIMOS 7 DÍAS';

  @override
  String get todayStressTitle => 'Estrés';

  @override
  String get todayStressFactorBreakdownHeader => 'DESGLOSE DE FACTORES';

  @override
  String get todayStressManualInputsHeader => 'ENTRADAS MANUALES (OPCIONAL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'FC en reposo (lpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Guardar puntuación de estrés';

  @override
  String get todayStressFactorDefaultSuffix => ' (predeterminado)';

  @override
  String get todayDietTitle => 'Nutrición';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal restantes';
  }

  @override
  String get todayDietCustomFoodHeader => 'AÑADIR COMIDA PERSONALIZADA';

  @override
  String get todayDietFoodNameHint => 'Nombre del alimento';

  @override
  String get todayAddButton => 'Añadir';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'Hidratación';

  @override
  String get todaySectionQuickAddShort => 'AÑADIR RÁPIDO';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizados';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTRO DE HOY';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count registros';
  }

  @override
  String get todayHydrationEmpty => 'Aún no hay registros.';

  @override
  String get todayMedsTitle => 'Medicación y suplementos';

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
    return 'OMITIDOS HOY ($count)';
  }

  @override
  String get todayMedsTaken => 'Tomado';

  @override
  String get todayMedsTapToTake => 'Toca para tomar';

  @override
  String get todayMoodTitle => 'Seguimiento del estado de ánimo';

  @override
  String get todayMoodEnergyLevel => 'Nivel de energía';

  @override
  String get todayMoodAnxietyLevel => 'Nivel de ansiedad';

  @override
  String get todayMoodEmotionsHeader => 'EMOCIONES';

  @override
  String get todayMoodStressTriggersHeader => 'FUENTES DE ESTRÉS';

  @override
  String get todayMoodGratitudeHeader => '¿POR QUÉ ESTÁS AGRADECIDO HOY?';

  @override
  String get todayMoodGratitudeHint => 'Tu nota de gratitud...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DEL DIARIO';

  @override
  String get todayMoodJournalNoteHint => 'Cómo fue tu día...';

  @override
  String get todayMoodSelectorHeader => '¿CÓMO TE SIENTES HOY?';

  @override
  String get todayMoodLabelVeryBad => 'Muy mal';

  @override
  String get todayMoodLabelBad => 'Mal';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'Bien';

  @override
  String get todayMoodLabelVeryGood => 'Muy bien';

  @override
  String get todayMoodSavedSnack => 'Tu estado de ánimo se ha guardado';

  @override
  String get todaySaveButton => 'Guardar';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Minutos personalizados';

  @override
  String get todaySaveButtonAlt => 'Guardar';

  @override
  String get todayWorkoutTitle => 'Entrenamiento';

  @override
  String get todayWorkoutRestDay => 'Día de descanso: sin entrenamiento.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total series completadas';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Serie $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count repeticiones';
  }

  @override
  String get todayStretchTitle => 'Estiramiento y movilidad';

  @override
  String get todayLifestyleTitle => 'Diario de estilo de vida';

  @override
  String get todayLifestyleCaffeine => 'Cafeína';

  @override
  String get todayLifestyleCaffeineSub => 'tazas hoy';

  @override
  String get todayLifestyleAlcohol => 'Alcohol';

  @override
  String get todayLifestyleAlcoholSub => 'unidades hoy';

  @override
  String get todayLifestyleScreenTime => 'Tiempo de pantalla';

  @override
  String get todayLifestyleOutdoorTime => 'Tiempo al aire libre';

  @override
  String get todayLifestyleSocial => 'Interacción social';

  @override
  String get todayLifestyleSocialSub => 'contactos significativos';

  @override
  String get todayLifestyleStressLevel => 'Nivel de estrés';

  @override
  String get todayLifestyleStressCalm => 'Tranquilo';

  @override
  String get todayLifestyleStressMax => 'Máx';

  @override
  String get todayLifestyleNotes => 'Notas';

  @override
  String get todayLifestyleNotesHint => 'Algo destacable de hoy...';

  @override
  String get todayLifestyleSave => 'Guardar diario';

  @override
  String get todayLifestyleSavedSnack => 'Diario de estilo de vida guardado';

  @override
  String authResetLinkSent(Object email) {
    return 'Enlace de restablecimiento enviado a $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'No se pudo enviar el restablecimiento: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Valor ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Educación · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · límite superado';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount objetivos activos · racha de $streak días';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completados hoy';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'Quedan $weeks semanas';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Prioridad $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '¿Seguro que quieres eliminar el objetivo \"$title\"?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · ciclo $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total ciclos · pulso 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"A tu ritmo actual — es decir, DCA trimestral, 38 % de ahorro — eres libre a los $age.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'dentro de $years años · tasa de retiro segura del 4%';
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
    return '\"Lo escribiste en diciembre de 2025 y lo leíste 3 veces en los últimos 4 meses. $count párrafos siguen sin cambios.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'REGISTROS DE HOY ($count)';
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
    return '$count elementos';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'La configuración falló: $error. Inténtalo de nuevo.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'La configuración falló: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days días';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Tu viaje \"$programName\" ha terminado. Marcaste $completed/$total días ($consistency% de constancia)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · te saltaste $missedDays días';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'La semana $week terminó y marcaste casi todos los días ($days/7). Te estás metiendo en el ritmo de \"$program\": no olvides lo difícil que solía sentirse lo que te saltaste esta semana. La semana pasada quizá parecía lejano; ahora se está volviendo un hábito. Este ritmo es maravilloso.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Diste el paso en $days/7 días en la semana $week. El cuerpo y la mente se están adaptando: estás por encima de la mitad y ese es un ritmo sostenible. ¿Qué tenían en común los días en que no fallaste? Intenta conservar ese entorno la próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 para la semana $week. No es poco: es mejor que cero. No te castigues por los días perdidos; la razón no es la pereza, sino un detonante ausente o demasiada dificultad. Reduce un paso: por ejemplo, prueba 3 minutos en vez de 10. Empieza la próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'La semana $week se ha cerrado. Aún no cuajó, y no pasa nada. La mayoría de la gente cae, se levanta y vuelve a intentarlo al principio. El programa no te está esperando: puedes empezar desde el día 1 cuando quieras. ¿Qué faltó esta semana? Resuélvelo y vuelve al programa.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Todos los días a las $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count veces en los últimos 30 días';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count rutinas completadas a partir de datos de salud.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" completada para hoy';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total rutinas guardadas';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · desde una plantilla o desde cero';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown mostradas';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'Se eliminará \"$name\". Esta acción no se puede deshacer.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Recordatorio $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" actualizada';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rutina \"$name\" creada';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Fin: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Objetivo: $target · ¿qué hiciste hoy?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count diseños de expertos · elige → personaliza → usa';
  }

  @override
  String templatesCount(Object count) {
    return '$count plantillas';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count pasos';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Plantilla';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count elementos';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Personalización de \"$title\" próximamente';
  }

  @override
  String templatesNoResults(Object query) {
    return 'No hay resultados para \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"El correo electrónico y la contraseña son obligatorios.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"La contraseña no cumple los requisitos de seguridad.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Revisa tu correo electrónico: confirma tu cuenta.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"El correo o la contraseña no coinciden. ¿Quieres intentarlo de nuevo?\"';

  @override
  String get authForgotPasswordTitle => 'Restablecer contraseña';

  @override
  String get authForgotPasswordBody =>
      'Se enviará un enlace de restablecimiento a tu correo electrónico.';

  @override
  String get authEmailHint => 'Correo electrónico';

  @override
  String get authCancel => 'Cancelar';

  @override
  String get authSend => 'Enviar';

  @override
  String get authErrorValidEmailRequired =>
      '\"Se requiere un correo electrónico válido.\"';

  @override
  String get authWelcomeTitle => 'Te damos la bienvenida\na LifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Tus datos son tuyos.\"';

  @override
  String get authEmailLabel => 'CORREO ELECTRÓNICO';

  @override
  String get authEmailSampleHint => 'nombre@ejemplo.com';

  @override
  String get authPasswordLabel => 'CONTRASEÑA';

  @override
  String get authForgotPasswordLink => 'Olvidé mi contraseña';

  @override
  String get authPasswordMinHint => 'al menos 8 caracteres';

  @override
  String get authErrorLabel => 'ERROR';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authLegalPrefix => 'Al continuar, aceptas los ';

  @override
  String get authTermsOfUse => 'Términos de uso';

  @override
  String get authLegalAnd => ' y ';

  @override
  String get authPrivacyPolicy => 'Política de privacidad';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Iniciar sesión';

  @override
  String get authSignUpTab => 'Registrarse';

  @override
  String get routinesDeleteConfirmTitle => '¿Eliminar rutina?';

  @override
  String get routinesDeleteCancel => 'Cancelar';

  @override
  String get routinesDeleteConfirmButton => 'Eliminar';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" completada hoy';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" eliminada';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" completada';
  }

  @override
  String get routineReminderChannelName => 'Recordatorios de rutinas';

  @override
  String get routineReminderChannelDesc =>
      'Recordatorios diarios para tus rutinas';

  @override
  String get routineReminderBodyCalm =>
      'Un empujoncito suave: tu rutina te espera — cuando estés listo.';

  @override
  String get routineReminderBodyTough =>
      'Sin excusas. Completa la rutina de hoy — ahora.';

  @override
  String get routineReminderBodyStoic =>
      'Lo que está bajo tu control: esta rutina. Ocúpate de ella.';

  @override
  String get routineReminderActionDone => 'Hecho';

  @override
  String get logEditTopBarLabel => 'Registro · Editar';

  @override
  String get logEditTitle => 'Check-in diario';

  @override
  String get logEditSearchHint => 'Buscar categoría';

  @override
  String get logEditNoValueYet => 'Aún sin valor';

  @override
  String get logEditNoRecordsYet => 'Aún sin registros';

  @override
  String get logEditSaveButton => 'Guardar';

  @override
  String get logEditCancelButton => 'Cancelar';

  @override
  String get logEditTextLabel => 'Texto';

  @override
  String get lifeMilestoneCancelButton => 'Cancelar';

  @override
  String get lifeMilestoneAddButton => 'Añadir';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ÚLTIMA MEDICIÓN · ESTA MAÑANA 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ÚLTIMA ACTUALIZACIÓN · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Valor';

  @override
  String get healthBloodworkSaveButton => 'Guardar';

  @override
  String get financeBudgetMonthHeader => 'ESTE MES · ABRIL';

  @override
  String get financeSubsRoleTagFinance => 'FINANZAS';

  @override
  String get financeSubsSectionActive => 'ACTIVAS · 5';

  @override
  String get financeSubsSectionUnused => 'SIN USAR · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Configuración de vida';

  @override
  String get onboardingFlowSkip => 'Omitir';

  @override
  String get onboardingFlowNext => 'Siguiente';

  @override
  String get onboardingFlowBuilding => 'Creando...';

  @override
  String get onboardingFlowLifeIdentityTitle => '¿Quién quieres ser?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Describe a la persona que te esfuerzas por ser.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'p. ej. Un creador disciplinado e independiente financieramente que vive según sus propios términos.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ETIQUETAS DE IDENTIDAD';

  @override
  String get onboardingFlowLifeDomainTitle => 'Prioridades de vida';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Califica la importancia de cada área en tu vida (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Salud';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanzas';

  @override
  String get onboardingFlowLifeDomainEducation => 'Educación';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relaciones';

  @override
  String get onboardingFlowLifeDomainMindset => 'Mentalidad';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Libertad';

  @override
  String get onboardingFlowLifeVisionTitle => 'Visión a largo plazo';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Agrega objetivos en distintos horizontes temporales.';

  @override
  String get onboardingFlowLifeAddGoal => 'Agregar objetivo';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Título';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Objetivo medible';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'p. ej. 100 mil de patrimonio neto';

  @override
  String get onboardingFlowCancel => 'Cancelar';

  @override
  String get onboardingFlowAdd => 'Agregar';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Dirección estratégica';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      '¿Qué guía tus decisiones este año?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel =>
      'ENFOQUE PRINCIPAL ESTE AÑO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'p. ej. Construir independencia financiera con mi emprendimiento';

  @override
  String get onboardingFlowLifeChangeLabel => 'QUÉ DEBE CAMBIAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'p. ej. Dejar de posponer las sesiones de trabajo profundo';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regla de alineación';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      '¿Cuándo debe considerarse alineado un día con tus objetivos?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Completar al menos 1 tarea crítica';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3+ horas productivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir mi rutina diaria';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regla personalizada';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Finalizar configuración de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configuración educativa';

  @override
  String get onboardingFlowEducationFocusTitle => 'Enfoque actual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '¿Cuál es tu principal objetivo educativo o profesional ahora mismo?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'UNIVERSIDAD';

  @override
  String get onboardingFlowEducationFocusExam => 'EXAMEN';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'CAMBIO DE CARRERA';

  @override
  String get onboardingFlowEducationFocusSkillBuilding =>
      'DESARROLLO DE HABILIDADES';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Etiquetas de interés';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Objetivo semanal';

  @override
  String get onboardingFlowEducationItemsTitle => 'Temas de estudio';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Agrega los cursos, libros o proyectos en los que estás trabajando.';

  @override
  String get onboardingFlowEducationAddItem => 'Agregar tema';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'p. ej. Cálculo 101, Bootcamp de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidad semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      '¿Qué días estás disponible para estudiar?';

  @override
  String get onboardingFlowDayMonday => 'Lunes';

  @override
  String get onboardingFlowDayTuesday => 'Martes';

  @override
  String get onboardingFlowDayWednesday => 'Miércoles';

  @override
  String get onboardingFlowDayThursday => 'Jueves';

  @override
  String get onboardingFlowDayFriday => 'Viernes';

  @override
  String get onboardingFlowDaySaturday => 'Sábado';

  @override
  String get onboardingFlowDaySunday => 'Domingo';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Creador de horarios';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Repartimos tus minutos semanales de forma equitativa. Ajusta si es necesario.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Aún no se ha creado ningún horario.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar y crear';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Tu entorno de aprendizaje está listo.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Enfoque';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Temas activos';

  @override
  String get onboardingFlowEducationFinishButton => 'Finalizar configuración';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Valor actual (\$)';

  @override
  String get templatesLibraryTitle => 'Biblioteca de plantillas';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Plantillas · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Rutina desde cero';

  @override
  String get templatesReadyHeading => 'Plantillas listas';

  @override
  String get templatesRecommendCta =>
      '¿No sabes por dónde empezar? Déjame sugerirte un punto de partida basado en la ciencia.';

  @override
  String get templatesSearchHint => 'Buscar plantillas...';

  @override
  String get templatesDomainAll => 'Todos';

  @override
  String get templatesNoMatch => 'No hay plantillas coincidentes';

  @override
  String get templatesNotFoundTitle => 'Plantilla no encontrada';

  @override
  String get templatesNotFoundHeading => 'Esta plantilla no existe';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPCIÓN';

  @override
  String get templatesSectionWhy => '¿POR QUÉ ESTA?';

  @override
  String get templatesSectionContents => 'CONTENIDO';

  @override
  String get templatesSectionEvidence => 'BASE CIENTÍFICA';

  @override
  String get templatesUseCta => 'Usar esta plantilla';

  @override
  String get templatesCustomizeFirst => 'Personalizar primero';

  @override
  String get templatesStartStepByStep => 'Empezar paso a paso';

  @override
  String templatesSaveFailed(Object error) {
    return 'No se pudo guardar la rutina: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" añadido a tu lista de rutinas';
  }

  @override
  String get templatesPlayerTitle => 'Paso a paso';

  @override
  String get templatesNoSteps => 'Esta plantilla no tiene pasos';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'PASO $number';
  }

  @override
  String get templatesBack => 'Atrás';

  @override
  String get templatesFinishAddRoutine => 'Finalizar y añadir a la rutina';

  @override
  String get templatesNextStep => 'Siguiente paso';

  @override
  String templatesAddFailed(Object error) {
    return 'No se pudo añadir: $error';
  }

  @override
  String get templatesUniversalTitle => 'Biblioteca';

  @override
  String get templatesUniversalSearchHint =>
      'Buscar plantillas, paneles, protocolos…';

  @override
  String get templatesUniversalEmptyCategory =>
      'No hay contenido en esta categoría';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoriesArchive => 'Archivo';

  @override
  String get categoriesEmptyTitle => 'Aún no hay categorías';

  @override
  String get categoriesEmptyMessage =>
      'Añade tu primera categoría para empezar.';

  @override
  String get categoriesSearchHint => 'Buscar categorías';

  @override
  String get categoriesNoMatchTitle => 'Sin coincidencias';

  @override
  String get categoriesNoMatchMessage => 'Prueba una búsqueda diferente.';

  @override
  String get categoriesInactive => 'Inactiva';

  @override
  String get categoriesBuiltIn => 'Integrada';

  @override
  String get categoriesUnarchived => 'Categoría desarchivada';

  @override
  String get categoriesArchived => 'Categoría archivada';

  @override
  String get categoriesActionFailed => 'La acción falló';

  @override
  String get categoriesLoadFailedTitle =>
      'No se pudieron cargar las categorías';

  @override
  String get categoriesTryAgain => 'Inténtalo de nuevo.';

  @override
  String get categoriesNewCategory => 'Nueva categoría';

  @override
  String get categoriesFieldTitle => 'Título';

  @override
  String get categoriesFieldType => 'Tipo';

  @override
  String get categoriesTypeBoolean => 'Booleano (hecho / no hecho)';

  @override
  String get categoriesTypeNumeric => 'Numérico (kg, min, ₺, unidades)';

  @override
  String get categoriesTypeText => 'Texto';

  @override
  String get categoriesTypeScale => 'Escala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unidad';

  @override
  String get categoriesFieldMin => 'Mín';

  @override
  String get categoriesFieldMax => 'Máx';

  @override
  String get categoriesFieldColor => 'Color';

  @override
  String get categoriesFieldIcon => 'Icono';

  @override
  String get categoriesCancel => 'Cancelar';

  @override
  String get categoriesCreate => 'Crear';

  @override
  String get categoriesNameRequired => 'El nombre es obligatorio';

  @override
  String get categoriesNameTaken => 'El nombre ya está en uso';

  @override
  String get categoriesCreated => 'Categoría creada';

  @override
  String get categoriesCreateFailed => 'No se pudo crear la categoría';

  @override
  String get categoriesTypeShortBoolean => 'Booleano';

  @override
  String get categoriesTypeShortScale => 'Escala';

  @override
  String get categoriesTypeShortNumeric => 'Numérico';

  @override
  String get categoriesDetailFallback => 'Categoría';

  @override
  String get categoriesNotFound => 'Categoría no encontrada';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoría · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detalles';

  @override
  String get categoriesActive => 'Activa';

  @override
  String get categoriesSave => 'Guardar';

  @override
  String get categoriesSectionLogs => 'Registros';

  @override
  String get categoriesNoEntries => 'Aún no hay registros.';

  @override
  String get categoriesSectionPlans => 'Planes';

  @override
  String get categoriesAddPlan => 'Añadir plan';

  @override
  String get categoriesNoPlans => 'Aún no hay planes.';

  @override
  String get categoriesYes => 'Sí';

  @override
  String get categoriesNo => 'No';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Fuente: $source';
  }

  @override
  String get categoriesFilterAll => 'Todos';

  @override
  String get categoriesCadenceDaily => 'Diario';

  @override
  String get categoriesCadenceWeekly => 'Semanal';

  @override
  String get categoriesCadenceMonthly => 'Mensual';

  @override
  String get categoriesCadenceYearly => 'Anual';

  @override
  String get categoriesFilterWithNotes => 'Con notas';

  @override
  String get categoriesFilterRecent => 'Recientes';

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
  String get categoriesSummaryAvg => 'Prom.';

  @override
  String get categoriesNewEntry => 'Nuevo registro';

  @override
  String get categoriesEditEntry => 'Editar registro';

  @override
  String get categoriesPickDate => 'Elegir fecha';

  @override
  String get categoriesCompleted => 'Completado';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Fuente';

  @override
  String get categoriesDeleteConfirmTitle => '¿Eliminar categoría?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Se eliminarán todos los registros de esta categoría.';

  @override
  String get categoriesDelete => 'Eliminar';

  @override
  String get categoriesNewPlan => 'Nuevo plan';

  @override
  String get categoriesEditPlan => 'Editar plan';

  @override
  String get categoriesFieldCadence => 'Frecuencia';

  @override
  String get categoriesFieldDetailOptional => 'Detalles (opcional)';

  @override
  String get categoriesDeletePlanTitle => '¿Eliminar plan?';

  @override
  String get categoriesDeletePlanBody =>
      'Este plan se eliminará permanentemente.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'PASO $step DE $total';
  }

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingInitialize => 'Iniciar LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'El Actor';

  @override
  String get onboardingStepActorSubtitle =>
      'Tus datos biométricos son la base de cada métrica que calcula LifeOS.';

  @override
  String get onboardingGenderLabel => 'SEXO';

  @override
  String get onboardingGenderMale => 'Hombre';

  @override
  String get onboardingGenderFemale => 'Mujer';

  @override
  String get onboardingAgeLabel => 'Edad';

  @override
  String get onboardingUnitYears => 'años';

  @override
  String get onboardingHeightLabel => 'Estatura';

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
  String get onboardingStepEngineTitle => 'El Motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Afecciones activas, medicamentos y suplementos: se usan para que los consejos de la IA sean seguros y personalizados.';

  @override
  String get onboardingConditionsLabel => 'Afecciones médicas';

  @override
  String get onboardingConditionsHint => 'p. ej., asma, hipertensión';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos actuales';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nombre del medicamento';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dosis (p. ej., 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder =>
      'Frecuencia (p. ej., 1×/día)';

  @override
  String get onboardingSupplementsLabel => 'Suplementos';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nombre del suplemento';

  @override
  String get onboardingSupplementDosePlaceholder => 'Dosis (p. ej., 1000 UI)';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Frecuencia (p. ej., a diario)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'p. ej., cacahuetes, penicilina';

  @override
  String get onboardingStepMotionTitle => 'El Movimiento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Define tu nivel de actividad y los días en que entrenas con regularidad.';

  @override
  String get onboardingActivityLevelLabel => 'NIVEL DE ACTIVIDAD';

  @override
  String get onboardingActivitySedentary => 'Sedentario';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabajo de oficina, mayormente sentado.';

  @override
  String get onboardingActivityLight => 'Ligeramente activo';

  @override
  String get onboardingActivityLightDesc => '1–3 sesiones ligeras/semana.';

  @override
  String get onboardingActivityModerate => 'Moderadamente activo';

  @override
  String get onboardingActivityModerateDesc => '3–5 sesiones moderadas/semana.';

  @override
  String get onboardingActivityVery => 'Muy activo';

  @override
  String get onboardingActivityVeryDesc => 'Más de 6 sesiones intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Súper activo';

  @override
  String get onboardingActivitySuperDesc => 'Atleta / trabajo físico.';

  @override
  String get onboardingWorkoutDaysLabel => 'DÍAS DE ENTRENAMIENTO';

  @override
  String get onboardingDayMon => 'L';

  @override
  String get onboardingDayTue => 'M';

  @override
  String get onboardingDayWed => 'X';

  @override
  String get onboardingDayThu => 'J';

  @override
  String get onboardingDayFri => 'V';

  @override
  String get onboardingDaySat => 'S';

  @override
  String get onboardingDaySun => 'D';

  @override
  String get onboardingStepRechargeTitle => 'La Recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Un sueño de calidad es la base de todas las demás métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duración de sueño objetivo';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORARIO';

  @override
  String get onboardingBedtimeLabel => 'Hora de dormir';

  @override
  String get onboardingWakeUpLabel => 'Despertar';

  @override
  String get onboardingStepNorthStarTitle => 'La Estrella Polar';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Elige tu dirección. Nosotros calculamos el resto.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sostenido preservando la masa magra.';

  @override
  String get onboardingGoalMaintain => 'Mantener';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estable, enfoque en rendimiento y recuperación.';

  @override
  String get onboardingGoalGain => 'Ganar';

  @override
  String get onboardingGoalGainDesc =>
      'Superávit orientado a la hipertrofia muscular.';

  @override
  String get onboardingDailyFuelLabel => 'TU COMBUSTIBLE DIARIO';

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
  String get resetPasswordTitle => 'Establecer nueva contraseña';

  @override
  String get resetPasswordBody =>
      'Introduce una nueva contraseña para tu cuenta.';

  @override
  String get resetPasswordSubmit => 'Actualizar contraseña';

  @override
  String get resetPasswordSuccess => 'Tu contraseña se ha actualizado.';

  @override
  String get resetPasswordFailed =>
      'No se pudo actualizar la contraseña. Inténtalo de nuevo.';

  @override
  String get onb2HeroTitle => 'Una IA que ve toda tu vida.';

  @override
  String get onb2HeroQuote =>
      'Nada sale de tu dispositivo a menos que actives la sincronización.';

  @override
  String get onb2Proof1T => 'Cifrado';

  @override
  String get onb2Proof1D =>
      'Bloqueado en el dispositivo con SQLCipher. La nube es opcional.';

  @override
  String get onb2Proof2T => 'Sin cuenta';

  @override
  String get onb2Proof2D => 'Sin correo. Uso completo desde el primer segundo.';

  @override
  String get onb2Proof3T => 'IA en el dispositivo';

  @override
  String get onb2Proof3D => 'Gemma se ejecuta en tu teléfono — sin servidor.';

  @override
  String get onb2Disclaimer =>
      'LifeOS no es una app médica; no diagnostica ni trata. Los patrones mostrados son correlaciones, no causalidad.';

  @override
  String get onb2DisclaimerAck => 'Entendido';

  @override
  String get onb2Start => 'Empezar';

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
  String get onb2IntentTitle => '¿Qué es lo que más quieres mejorar ahora?';

  @override
  String get onb2IntentSub =>
      'Elige uno — tu twin empieza aquí. Puedes cambiarlo cuando quieras.';

  @override
  String get onb2IntentSleep => 'Dormir mejor';

  @override
  String get onb2IntentSleepD => 'Ritmo + descanso';

  @override
  String get onb2IntentEnergy => 'Más energía';

  @override
  String get onb2IntentEnergyD => 'Movimiento + nutrición';

  @override
  String get onb2IntentMoney => 'Control del dinero';

  @override
  String get onb2IntentMoneyD => 'Presupuesto + ahorro';

  @override
  String get onb2IntentFocus => 'Enfoque y aprendizaje';

  @override
  String get onb2IntentFocusD => 'Trabajo profundo';

  @override
  String get onb2IntentHabit => 'Constancia de hábitos';

  @override
  String get onb2IntentHabitD => 'Rutina + racha';

  @override
  String get onb2IntentBalance => 'Equilibrio general';

  @override
  String get onb2IntentBalanceD => 'Un poco de todo';

  @override
  String get onb2SkipForNow => 'Omitir por ahora';

  @override
  String get onb2Continue => 'Continuar';

  @override
  String get onb2ContextTitle => 'Unas preguntas ligeras.';

  @override
  String get onb2ContextSub =>
      'Lo pesado (medicación, biometría) viene después — al usar esa función por primera vez.';

  @override
  String get onb2BedtimeQ => '¿A qué hora sueles acostarte?';

  @override
  String get onb2BedBefore22 => 'Antes de las 22:00';

  @override
  String get onb2BedAfter01 => 'Después de la 01:00';

  @override
  String get onb2WakeQ => '¿Meta para despertar?';

  @override
  String get onb2WakeVariable => 'variable';

  @override
  String get onb2SleepTargetLabel => 'Sueño objetivo';

  @override
  String get onb2SkipStep => 'Omitir';

  @override
  String get onb2TwinForming => 'Tu twin está tomando forma.';

  @override
  String get onb2TwinFormingSub =>
      'Tejiendo un comienzo real con tus elecciones.';

  @override
  String get onb2SeedRoutineSub => '3 pasos · diario';

  @override
  String get onb2SeedTrackingT => 'Seguimiento listo';

  @override
  String get onb2SeedTrackingD => 'Adición rápida + manual o HealthKit';

  @override
  String get onb2SeedInsightT => 'Primera meta de insight';

  @override
  String get onb2SeedInsightD => 'Tu primer patrón con 5 días de datos';

  @override
  String get onb2Ready => 'Listo';

  @override
  String get onb2RoutineSleep => 'Rutina nocturna de cierre';

  @override
  String get onb2RoutineEnergy => 'Rutina de energía matinal';

  @override
  String get onb2RoutineMoney => 'Registro nocturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloque de enfoque profundo';

  @override
  String get onb2RoutineHabit => 'Rutina ancla diaria';

  @override
  String get onb2RoutineBalance => 'Rutina de equilibrio nocturna';

  @override
  String get onb2FirstTouchTitle => 'Un toque por hoy.';

  @override
  String get onb2FirstTouchSub =>
      'Registra tu agua — aquí empieza a aprender tu twin.';

  @override
  String get onb2WaterCup => 'Un vaso de agua';

  @override
  String get onb2WaterHint => 'Llena al beber · meta 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Tu primer registro llegó. Tu twin empezó a aprender — con 5 días de datos mostrará tu primer patrón.';

  @override
  String get onb2DoLater => 'Lo haré después';

  @override
  String get onb2NotifTitle => '¿Te recordamos tu rutina nocturna?';

  @override
  String get onb2NotifSub =>
      'Con la voz de tu mentor, máximo 1 al día. Desactívalo cuando quieras.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifPreviewBody =>
      '\"Se acerca tu rutina de cierre. ¿Listo para cerrar el día?\"';

  @override
  String get onb2NotifFootnote =>
      'Sin spam. Un toque suave, solo a la hora de tu rutina.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'Ahora no';

  @override
  String get onb2NotifAccept => 'Recuérdame';

  @override
  String get onb2PaywallTitle => '¿Quieres que tu twin profundice?';

  @override
  String get onb2PaywallSub =>
      'Empieza sin límites con Free. Pro desbloquea análisis más profundos.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · adición rápida · resumen semanal · 5 rutinas activas';

  @override
  String get onb2ProFeatures =>
      'Rutinas ilimitadas · IA en el dispositivo · correlaciones entre áreas · HealthKit · resumen mensual · sincronización cifrada';

  @override
  String get onb2ContinueFree => 'Continuar con Free';

  @override
  String get onb2TryPro => 'Probar Pro';

  @override
  String get todayNowKickerRoutine => 'AHORA · RUTINA';

  @override
  String get todayNowKickerBreak => 'AHORA · UNA PAUSA';

  @override
  String get todayNowKickerEvening => 'AHORA · FIN DEL DÍA';

  @override
  String get todayNowMoodSub => 'check-in de mediodía · 10 segundos';

  @override
  String get todayNowEveningTitle => 'Cuenta tu día en 5 minutos.';

  @override
  String get todayNowEveningSub => 'Z-Report · voz o texto';

  @override
  String get todayNowStartZ => 'Empezar Z-Report';

  @override
  String get todayNowTomorrow => 'Mañana';

  @override
  String get todayNowComplete => 'Completar';

  @override
  String get todayNowSnooze => 'Más tarde';

  @override
  String get todayNowAllDone => 'Todo listo por hoy — solo mira el pulso.';

  @override
  String get todayNowTodayTag => 'hoy';

  @override
  String get todaySectionPulse => 'Pulso de áreas';

  @override
  String get todayArchiveRow => 'Archivo — días pasados';

  @override
  String get pw2Hero => 'Deja que tu twin profundice.';

  @override
  String get pw2HeroSub =>
      'Empiezas sin límites con Free. Pro desbloquea correlaciones entre áreas y análisis diario en el dispositivo.';

  @override
  String get pw2TableTitle => 'Comparación honesta';

  @override
  String get pw2RowDomains => 'Seguimiento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Adición rápida';

  @override
  String get pw2RowWeekly => 'Resumen semanal';

  @override
  String get pw2RowRoutines => 'Rutinas activas';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'Análisis de diario con IA en el dispositivo';

  @override
  String get pw2RowCross => 'Correlaciones entre áreas';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Resumen mensual';

  @override
  String get pw2RowVoiceZ => 'Z-Report por voz';

  @override
  String get pw2RowAnalytics => 'Analítica avanzada';

  @override
  String get pw2RowSync => 'Sincronización de seguimiento entre dispositivos';

  @override
  String get pw2RowExport => 'Exportación de datos';

  @override
  String get pw2TrialTitle => 'Prueba de 14 días · qué pasa y cuándo';

  @override
  String get pw2TrialNoSurprise => 'Sin sorpresas. Fechas claras.';

  @override
  String get pw2TrialN1T => 'Hoy · acceso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · todas las funciones Pro';
  }

  @override
  String get pw2TrialN2T => 'Día 12 · sigue gratis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · quedan 2 días — cancela cuando quieras en la tienda';
  }

  @override
  String get pw2TrialN3T => 'Día 14 · empieza el cobro';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · la tienda cobra salvo que canceles';
  }

  @override
  String get pw2TrialCta => 'Prueba 14 días gratis';

  @override
  String get pw2GoPro => 'Pasar a Pro';

  @override
  String get pw2GoPlus => 'Pasar a Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mes · se renueva automáticamente · cancela cuando quieras';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/año · se renueva automáticamente · cancela cuando quieras';
  }

  @override
  String get pw2PeriodMonthly => 'Mensual';

  @override
  String get pw2PeriodYearly => 'Anual';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Ahorra $percent %';
  }

  @override
  String get pw2YearlyTrialNote =>
      'La prueba gratuita aplica a los planes mensuales — el plan anual empieza de inmediato.';

  @override
  String get pw2NoTrialNote =>
      'Este producto no tiene prueba — pero Free siempre es completo e ilimitado. Pruébalo primero.';

  @override
  String get pw2StoreFailMsg =>
      'No se pudo conectar con la tienda. Los precios no cargaron — revisa tu conexión.';

  @override
  String get pw2CtaWaitsPrice => 'se activa al cargar el precio';

  @override
  String get pw2FreeWorks =>
      'Free siempre funciona completo — aunque los precios no carguen.';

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
      'Apenas nos conocemos. Me afinaré a medida que me alimentes.';

  @override
  String get twinStateSparse => 'Estoy tomando forma — unos días más.';

  @override
  String get twinStateRich => 'Ya te conozco bien. ¿Quieres preguntarme algo?';

  @override
  String get twinStateDormant =>
      'Aquí estoy, esperaré. Vuelve cuando estés listo.';

  @override
  String get twinLabel => 'TU TWIN';

  @override
  String get healthConnectTitle => 'Conecta tus datos de salud';

  @override
  String healthConnectBody(String source) {
    return 'Importa pasos, sueño, frecuencia cardíaca y entrenamientos de $source automáticamente. Tus datos quedan cifrados en tu dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

  @override
  String get healthConnectSyncNow => 'Sincronizar ahora';

  @override
  String get healthConnectSyncing => 'Sincronizando…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps pasos hoy';
  }

  @override
  String get healthConnectDenied =>
      'Permiso necesario — activa el acceso a salud en Ajustes.';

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
      'Se completa automáticamente con tus datos de salud';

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
  String get entitlementRepairTitle => 'No pudimos confirmar tu suscripción';

  @override
  String get entitlementRepairBody =>
      'Tu compra está activa en este dispositivo, pero nuestro servidor no pudo asociarla a tu cuenta. Si reinstalas o cambias de teléfono podrías perder el acceso. Restaurar tarda unos segundos y lo soluciona.';

  @override
  String get entitlementRepairAction => 'Restaurar compras';

  @override
  String get entitlementRepairBusy => 'Restaurando…';
}
