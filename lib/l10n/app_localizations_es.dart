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
      'Los patrones son correlaciones. Fuerza ≥ 0,7 sólida · 0,5–0,7 posible. No implican causalidad: son señales que cambian juntas.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'A medida que sube \"$a\", \"$b\" tiende a subir también.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'A medida que sube \"$a\", \"$b\" tiende a bajar.';
  }

  @override
  String get brainInsightStrengthLabel => 'fuerza';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nMedido en $n días comunes (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      'Tu cerebro permanece en tu dispositivo, cifrado. Las sugerencias son solo informativas; no constituyen diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainSettingsPrivacyCard =>
      'Tu cerebro está 100% en tu dispositivo, cifrado (sqlite3mc). Ningún dato personal sale de él. Solo se envían consultas anónimas para precios/noticias/clima.';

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
  String get healthLastBloodworkMeta =>
      'ÚLTIMO ANÁLISIS · 14 DE FEBRERO · PANEL 3';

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
  String get miscWeeklyCardMood => 'Estado de ánimo medio';

  @override
  String get miscWeeklyCardFocus => 'Horas de concentración';

  @override
  String get miscWeeklyCardHabit => 'Hábitos';

  @override
  String get miscWeeklyCardAlignment => 'Alineación';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXIÓN · IA';

  @override
  String get miscWeeklySectionRetreat => 'RETIRO DE 3 PREGUNTAS';

  @override
  String get miscWeeklyQuestion1Label => 'pregunta 1';

  @override
  String get miscWeeklyQuestion2Label => 'pregunta 2';

  @override
  String get miscWeeklyQuestion3Label => 'pregunta 3';

  @override
  String get miscWeeklySectionThemes => 'NUBES DE TEMAS (ÚLTIMOS 30 D)';

  @override
  String get miscWeeklySaveReport => 'Guardar informe semanal';

  @override
  String get miscWeeklyPastReports => 'Informes anteriores (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"Guardaré esto en la categoría vida con un 72 % de confianza. Lo tendré en cuenta en el próximo chat.\"';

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
  String get onb2HeroTitle => 'La única IA que ve toda tu vida.';

  @override
  String get onb2HeroQuote => 'Nada sale de tu dispositivo.';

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
  String get pw2RowSync => 'Sincronización y copia cifradas';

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
  String get pw2TrialN2T => 'Día 12 · recordatorio';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · aviso \'cobro en 2 días\'';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Se completa automáticamente con tus datos de salud';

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
