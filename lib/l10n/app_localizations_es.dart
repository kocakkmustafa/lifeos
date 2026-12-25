// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Aviso de privacidad';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Algunos permisos se desactivaron por tu seguridad.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'No pudimos terminar de desactivar algunos permisos, así que dejamos de reintentar.';

  @override
  String get pendingWithdrawalBannerOk => 'Entendido';

  @override
  String get pendingWithdrawalBannerReopen => 'Volver a activar los permisos';

  @override
  String get bloodCatalogRangeTitle => 'Acerca de estos rangos';

  @override
  String get bloodCatalogRangeBody =>
      'Estos son rangos del catálogo, no los de tu informe de laboratorio. Verifica las unidades y el intervalo de referencia de tu propio informe.';

  @override
  String get bloodCatalogReviewTitle => 'Revisa tus resultados';

  @override
  String get bloodCatalogReviewBody =>
      'Un valor dentro o fuera de estos rangos no permite, por sí solo, diagnosticar ni descartar una enfermedad. Consulta tus resultados con un profesional de la salud calificado.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Esta pantalla no evalúa emergencias. Si tienes síntomas urgentes, busca atención médica de urgencia.';

  @override
  String get lifeGratitudeGuidance =>
      'Puedes dejar líneas vacías. Guarda cuando estés listo.';

  @override
  String get lifeBreathingGuidance =>
      'Elige un ritmo y sigue el temporizador. Puedes pausar cuando quieras.';

  @override
  String get settingsMentorSampleLabel => 'ESTILO DE EJEMPLO';

  @override
  String get settingsMentorCalmSample1 =>
      'Elige un pequeño paso que puedas dar hoy.';

  @override
  String get settingsMentorCalmSample2 =>
      'Puedes ajustar tu plan sin abandonarlo.';

  @override
  String get settingsMentorToughSample1 =>
      'Elige tu próxima acción y decide cuándo la harás.';

  @override
  String get settingsMentorToughSample2 =>
      'Concreta el plan: ¿qué, cuándo y dónde?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concéntrate en lo que puedes influir hoy.';

  @override
  String get settingsMentorStoicSample2 =>
      'Vuelve al siguiente paso que esté bajo tu control.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Aún no hay notas guardadas en esta categoría.';

  @override
  String get settingsMemoryEmpty =>
      'Aún no hay notas guardadas. Agrega una arriba para recordar una preferencia o un detalle.';

  @override
  String get settingsMemoryExamples =>
      'Ejemplo: “Prefiero entrenar por la mañana” o “Estudio mejor en un lugar tranquilo”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Agregado el $date';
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
    return 'MÉTRICAS DEL SUEÑO — CÓMO SE CALCULAN\n\n1) Tiempo en cama (TIB)\n   = Hora de despertar − Hora de acostarse\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Tiempo total de sueño (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Eficiencia del sueño (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefiniciones\n  SOL  = Latencia de inicio del sueño (tiempo para dormirse)\n  WASO = Vigilia después del inicio del sueño (tiempo despierto durante la noche)\n\nRef.: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — prueba al comenzar el día';

  @override
  String get routinesSuggestMindRationale =>
      'Prueba un momento tranquilo que encaje con tu mañana.';

  @override
  String get routinesSuggestSleepHeadline =>
      '22:00 — una hora antes de acostarte';

  @override
  String get routinesSuggestSleepRationale =>
      'Elige un horario constante antes de dormir que te resulte cómodo.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — al final de la tarde';

  @override
  String get routinesSuggestMovementRationale =>
      'Prueba este horario y ajústalo a tu rutina.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — junto con el desayuno';

  @override
  String get routinesSuggestNutritionRationale =>
      'Usa el desayuno como recordatorio de tu rutina.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — un bloque de concentración por la mañana';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserva un bloque de concentración que encaje con tu día.';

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
      'Domingo 20:00 — revisión semanal';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Reserva un momento cada semana para revisar tus finanzas.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Prueba a las 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Elige un horario habitual que encaje con tu día.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Considera una revisión semanal';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Prueba un horario semanal y ajústalo según lo necesites.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — un momento de concentración por la mañana';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Elige un horario de estudio que se ajuste a tus actividades.';

  @override
  String get financeMerchantLabel => 'Comercio';

  @override
  String get lifeJournalTemplatesSub =>
      'Gratitud, estoicismo, páginas matutinas';

  @override
  String get brainInsightsRecordedData => 'DATOS REGISTRADOS';

  @override
  String get nightThemeSystem => 'Sistema';

  @override
  String get nightThemeLight => 'Claro';

  @override
  String get nightThemeDark => 'Oscuro';

  @override
  String get nightThemeHelp =>
      'La opción Sistema sigue la apariencia de tu dispositivo.';

  @override
  String get ageGateTitle => 'Antes de empezar';

  @override
  String get ageGateIntro =>
      'Indícanos tu año y mes de nacimiento. Solo guardamos el resultado de esta comprobación, nunca tu fecha de nacimiento.';

  @override
  String get ageGateYearLabel => 'Año de nacimiento';

  @override
  String get ageGateMonthLabel => 'Mes de nacimiento';

  @override
  String get ageGateContinue => 'Continuar';

  @override
  String get ageGateLockedTitle => 'LifeOS no está disponible para ti';

  @override
  String get ageGateLockedBody =>
      'Gracias por tu sinceridad. LifeOS está hecho para personas adultas, así que no podemos abrir la app para ti. No se borró nada de este dispositivo y puedes exportar tus datos en cualquier momento.';

  @override
  String get ageGateExportData => 'Exportar mis datos';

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
  String get goals => 'Metas';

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
  String get add => 'Agregar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Listo';

  @override
  String get retry => 'Reintentar';

  @override
  String get version => 'Versión';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteínas';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasas';

  @override
  String get fiber => 'Fibra';

  @override
  String get water => 'Agua';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS es una herramienta diseñada para ayudarte a registrar métricas de salud personales. No está destinada a diagnosticar, tratar ni brindar asesoramiento médico. Los datos y análisis de la app no sustituyen a un profesional de la salud calificado.\n\nNo tomes decisiones de salud basándote únicamente en los datos de LifeOS. Consulta a un profesional de la salud autorizado antes de cambiar medicamentos o tratamientos, o de iniciar un nuevo régimen.\n\nEn una emergencia, llama inmediatamente al número local de emergencias.\n\nAl usar LifeOS, aceptas este aviso.';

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
  String get restoreCompleted =>
      'Restauración solicitada. El acceso aparecerá después de verificar la compra. Si nada cambia, revisa la cuenta que usaste en la tienda.';

  @override
  String get subscriptionActivated => 'Tu suscripción ya está activa.';

  @override
  String get addVehicle => 'Agregar vehículo';

  @override
  String get invalidNumber => 'Ingresa un número válido';

  @override
  String get biologicalAge => 'Edad biológica';

  @override
  String get brainTopBarLabel => 'Cerebro';

  @override
  String get brainCrossPatternsHero => 'Patrones cruzados.';

  @override
  String get appFailureDetailsLabel => 'Detalles';

  @override
  String get brainAskSectionLabel => 'PREGÚNTALE AL CEREBRO';

  @override
  String get brainAskHelper =>
      'Haz una pregunta basada en tus propios datos, por ejemplo: “¿Qué hago los días en que duermo mejor?”.';

  @override
  String get brainAskThinking => 'El Cerebro está pensando…';

  @override
  String get brainAskButton => 'Pregúntale al Cerebro';

  @override
  String get brainDisclaimerShort =>
      'Las sugerencias son solo informativas; no constituyen un diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainInsightsEmpty =>
      'Aún no hay patrones. El análisis necesita al menos 14 días con datos coincidentes, por ejemplo, ánimo y sueño en los mismos días. Tener suficientes datos tampoco garantiza encontrar un patrón.';

  @override
  String get brainInsightsEmptyCta => 'Comenzar con una plantilla';

  @override
  String get brainInsightActionCta => 'Convertir esto en una rutina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Encontré $total relaciones: $strong señales fuertes. ¿Cuál quieres explorar?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Todas · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fuertes · $count';
  }

  @override
  String get brainNoStrongInFilter =>
      'No hay patrones fuertes con este filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Los patrones son correlaciones. Fuerza ≥ 0.85: fuerte · 0.60–0.85: posible · al menos 14 días compartidos. No implican causalidad: son señales que varían juntas.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Cuando “$a” aumenta, “$b” también tiende a aumentar.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Cuando “$a” aumenta, “$b” tiende a disminuir.';
  }

  @override
  String get brainVerdictStrong => 'fuerte';

  @override
  String get brainVerdictCandidate => 'posible';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Medido en $n días compartidos (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Período: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlación, no causalidad: una señal que vale la pena observar, no un diagnóstico.';

  @override
  String get brainInsightConfHigh => 'Confianza alta';

  @override
  String get brainInsightConfMedium => 'Confianza media';

  @override
  String get brainInsightConfLow => 'Confianza baja';

  @override
  String get brainInsightConfUncertain => 'Incierto';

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
    return '$n días de datos';
  }

  @override
  String brainInsightConfInsufficient(Object n) {
    return 'Datos insuficientes ($n días): no se afirma ninguna relación';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Una relación, no una causa';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más alto al día siguiente.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más bajo al día siguiente.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Rango del 95 % para r: de $low a $high.';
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
    return 'Días con \"$a\" más alto (n=$highDays): \"$b\" promedió $highMean · días más bajos (n=$lowDays): $lowMean.';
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
    return 'Tras días con \"$a\" más alto (n=$highDays): \"$b\" al día siguiente promedió $highMean · tras días más bajos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más alto $days días después.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más bajo $days días después.';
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
    return 'Tras días con \"$a\" más alto (n=$highDays): \"$b\" $days días después promedió $highMean · tras días más bajos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": aún no hay suficientes días en común — faltan: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS está bloqueada';

  @override
  String get appLockSubtitle => 'Desbloquea para continuar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockReason => 'Desbloquea LifeOS para ver tus datos';

  @override
  String get appLockUnavailable =>
      'Configura Face ID, Touch ID, huella o un código del dispositivo para usar el bloqueo de la app.';

  @override
  String get appLockSettingTitle => 'Bloqueo de la app';

  @override
  String get appLockSettingSub =>
      'Pedir Face ID, huella o el código del dispositivo al abrir LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Omitir un día no rompe un hábito: la investigación indica que saltarse una sola vez no anula el avance. Retoma donde te quedaste.';

  @override
  String get reengageChannelName => 'Recordatorios amables';

  @override
  String get reengageChannelDesc =>
      'Una invitación ocasional y amable a revisar lo que aprendió tu gemelo, sin insistencias.';

  @override
  String get earlyWindowTitle => 'Segunda semana: el tramo más difícil';

  @override
  String get earlyWindowBody =>
      'Los hábitos se afianzan en unos 66 días en promedio, y las semanas 2–3 suelen ser las más difíciles. Omitir un día no deshace nada: basta con seguir dando pequeños pasos.';

  @override
  String get reengageTitle => 'Una semana tranquila, y está bien';

  @override
  String get reengageBody =>
      'Dos minutos bastan para ver lo que tu gemelo aprendió sobre ti. No necesitas registrar nada.';

  @override
  String get routinesTodayCompleteAction => 'Completar';

  @override
  String get routinesSkipToday => 'Omitir hoy por decisión propia';

  @override
  String get routinesSkipTodaySub =>
      'No afecta tu racha ni tu constancia: es una decisión, no un olvido.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return 'Hoy omitiste $name; tu racha está a salvo.';
  }

  @override
  String get todayFreshStartKicker => 'NUEVO COMIENZO';

  @override
  String get todayFreshStartWeek =>
      'Nueva semana: un buen momento para empezar algo pequeño.';

  @override
  String get todayFreshStartMonth =>
      'Nuevo mes: un buen momento para empezar algo pequeño.';

  @override
  String get todayFreshStartCta => 'Explorar programas';

  @override
  String get todayFreshStartDismiss => 'Hoy no';

  @override
  String get routinesStrengthLabel => 'FUERZA DEL HÁBITO';

  @override
  String get routinesStrengthHint =>
      'Los días recientes pesan más: una falta la reduce, pero nunca la reinicia.';

  @override
  String get settingsRowYourDataTitle => 'Acerca de tus datos';

  @override
  String get settingsRowYourDataSub =>
      'Dónde se guardan, qué ve la IA y qué se sincroniza';

  @override
  String get yourDataTitle => 'Tus datos';

  @override
  String get yourDataHero =>
      'Registro local. Las entradas manuales funcionan sin conexión.';

  @override
  String get yourDataWhereTitle => 'DÓNDE SE GUARDAN';

  @override
  String get yourDataWhereBody =>
      'LifeOS guarda los registros en este dispositivo. Si activas la sincronización en la nube, también se envían a tu cuenta los registros de medición compatibles. La protección depende de la plataforma y del tipo de almacenamiento.';

  @override
  String get yourDataAiTitle => 'QUÉ VE LA IA';

  @override
  String get yourDataAiBody =>
      'La IA en línea recibe únicamente el texto que se muestra en una autorización separada para cada solicitud, incluida una fecha de referencia local cuando sea necesaria. La autorización indica el proveedor y el modelo. Tu historial, fotos y audios guardados no se adjuntan automáticamente. El registro manual funciona sin conexión y sin IA.';

  @override
  String get yourDataSyncTitle => 'QUÉ SE SINCRONIZA, SOLO SI LO ACTIVAS';

  @override
  String get yourDataSyncBody =>
      'La sincronización en la nube está desactivada hasta que la habilitas con una cuenta iniciada. Incluye las mediciones y registros compatibles; no es una copia de seguridad completa de todas las áreas. Revisa los detalles de privacidad antes de activar la sincronización o las fuentes de datos externas.';

  @override
  String get yourDataProofTitle => 'COMPRUÉBALO';

  @override
  String get yourDataProofBody =>
      'El registro manual y los análisis locales disponibles funcionan sin conexión. La IA en línea opcional necesita conexión, un servicio disponible y tu autorización del texto exacto en cada solicitud. La sincronización en la nube es una decisión aparte; el registro manual sigue disponible cuando no hay IA.';

  @override
  String get yourDataYoursTitle => 'TUS DATOS TE PERTENECEN';

  @override
  String get yourDataBackupCta => 'Crea una copia de seguridad';

  @override
  String get yourDataPolicyCta => 'Política de privacidad';

  @override
  String get todayCaptureHint => 'Escribe: “café 45, agua 500, dormí 8 horas”';

  @override
  String get todayCaptureVoiceStart => 'Cuenta tu día';

  @override
  String get todayCaptureVoiceStop => 'Detener e insertar el texto';

  @override
  String get todayCaptureVoiceUnavailable =>
      'La entrada de voz no está disponible en este dispositivo o idioma. Puedes escribir en su lugar.';

  @override
  String todayCaptureSaved(Object count) {
    return '$count registros guardados';
  }

  @override
  String get captureSheetTitle => 'ESTO ES LO QUE ENTENDÍ';

  @override
  String get captureSheetUnknown => 'no se entendió; no se guardará';

  @override
  String get captureSheetUnknownLabel => 'No se entendió';

  @override
  String get captureSheetLowConfidence => 'revisa esto';

  @override
  String get captureSheetEdit => 'Corregir valor';

  @override
  String get captureSheetEditInvalid =>
      'Este valor no corresponde a este tipo de registro.';

  @override
  String captureSheetApply(Object count) {
    return 'Agregar $count registros';
  }

  @override
  String get captureSheetCancel => 'Cancelar';

  @override
  String get captureTypeExpense => 'Gasto';

  @override
  String get captureTypeIncome => 'Ingreso';

  @override
  String get captureTypeWater => 'Agua';

  @override
  String get captureTypeSleep => 'Sueño';

  @override
  String get captureTypeCaffeine => 'Cafeína';

  @override
  String get captureTypeWorkout => 'Ejercicio';

  @override
  String get captureTypeSteps => 'Pasos';

  @override
  String get captureTypeMood => 'Ánimo';

  @override
  String get captureTypeBill => 'Factura';

  @override
  String get captureTypeAppointment => 'Cita';

  @override
  String get captureTypeWarranty => 'Garantía';

  @override
  String get captureTypeReceipt => 'Recibo';

  @override
  String get captureSheetDateNeeded => 'falta la fecha';

  @override
  String get captureTwinTitle => 'Parece un duplicado';

  @override
  String get captureTwinBody =>
      'Ya guardaste algo muy parecido. ¿Agregarlo de todos modos?';

  @override
  String get captureTwinAdd => 'Agregar de todos modos';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count ya guardado(s): omitido(s)';
  }

  @override
  String get financeDueTitle => 'VENCE AHORA';

  @override
  String get financeDueConfirm => 'Registrar';

  @override
  String get financeDueSkip => 'Omitir';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title registrado';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / año';
  }

  @override
  String get financeSubsDueBadge => 'vence ahora';

  @override
  String get financeSubKindSubscription => 'Suscripción';

  @override
  String get financeSubKindBill => 'Factura';

  @override
  String get financeSubKindRent => 'Renta';

  @override
  String get financeSubKindSalary => 'Sueldo';

  @override
  String get financeSubsFieldNextCharge =>
      'Próxima fecha de vencimiento (opcional)';

  @override
  String get financeBudgetMethodFlat => 'Libre';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Base cero';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Sin asignar: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Asignado de más: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Cada unidad tiene una tarea.';

  @override
  String get financeBudgetNoIncomeNote =>
      'No hay ingresos registrados este mes: no se pueden calcular objetivos y no los inventamos.';

  @override
  String get financeBudgetApply503020 =>
      'Aplicar a partir de los ingresos reales';

  @override
  String get financeBudget503020Applied =>
      'Se definieron 3 sobres con los ingresos reales de este mes';

  @override
  String get financeBudgetCatNeeds => 'Necesidades';

  @override
  String get financeBudgetCatWants => 'Deseos';

  @override
  String get financeBudgetCatSavings => 'Ahorros';

  @override
  String get financeReflectTitle => 'REFLEXIÓN SEMANAL';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Esta semana gastaste $amount; $category fue la categoría principal.';
  }

  @override
  String get financeReflectQuestion =>
      '¿Qué gastos te hicieron sentir bien y cuáles fueron por costumbre? Sin juzgar, solo para observar.';

  @override
  String get financeReflectCta => 'Escribe una nota';

  @override
  String get financeReflectJournalTitle => 'Reflexión semanal sobre el dinero';

  @override
  String get financeReflectSaved => 'Guardado en tu diario';

  @override
  String get financeDueNotifTitle => 'Hay un concepto recurrente por vencer';

  @override
  String get financeDueNotifBody =>
      'Confírmalo u omítelo en Finanzas: no se registra nada sin tu intervención.';

  @override
  String get financeReflectNotifTitle =>
      'Reflexión de 2 minutos sobre el dinero';

  @override
  String get financeReflectNotifBody =>
      'La semana termina: un vistazo rápido a dónde se fue el dinero.';

  @override
  String get brainInsightHideWrong => 'Incorrecto · ocultar';

  @override
  String get brainMiniChartInsufficient => 'datos insuficientes';

  @override
  String get brainAskFieldHint => 'Hazle una pregunta a tu Cerebro…';

  @override
  String get brainAnswerNeedsModel =>
      'La IA no está disponible. Tus datos guardados y los patrones locales siguen disponibles.';

  @override
  String get brainAnswerRoleTag => 'CEREBRO';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Basado en $count celdas: solo tus datos.';
  }

  @override
  String get brainSettingsTopBar => 'Configuración del Cerebro';

  @override
  String get brainSettingsSubtitle =>
      'Administra la disponibilidad del Cerebro, el almacenamiento local y las opciones de privacidad.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDAD';

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsCycleSection => '🩸 SEGUIMIENTO DEL PERÍODO / CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Se guarda por completo en tu dispositivo. Si lo activas, aparecerá una tarjeta del ciclo en Hoy; la información de las fases se incorporará a tus análisis junto con el ánimo y el sueño.';

  @override
  String get brainSettingsOpenCycleTracking => 'Activar seguimiento del ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Tarjeta del ciclo activada en Hoy.';

  @override
  String get brainSettingsStatsSection => '📊 ESTADÍSTICAS DEL CEREBRO';

  @override
  String get brainSettingsReportDesc =>
      '¿La IA mostró algo incorrecto o inapropiado? Repórtalo: el reporte permanece privado en este dispositivo.';

  @override
  String get aiReportTitle => 'Reportar una respuesta de IA';

  @override
  String get aiReportSubtitle =>
      'Marca una respuesta de IA incorrecta o inapropiada. Tu reporte se guarda en este dispositivo; también puedes enviarlo tú mismo al soporte por correo.';

  @override
  String get aiReportReasonInaccurate => 'Incorrecta';

  @override
  String get aiReportReasonInappropriate => 'Inapropiada';

  @override
  String get aiReportReasonUnhelpful => 'Poco útil';

  @override
  String get aiReportReasonOther => 'Otra';

  @override
  String get aiReportNoteHint => 'Agrega detalles (opcional)';

  @override
  String get aiReportSubmit => 'Enviar reporte';

  @override
  String get aiReportSaved =>
      'Gracias: tu reporte se guardó en este dispositivo.';

  @override
  String get brainSettingsResetSection => '🗑 REINICIAR CEREBRO';

  @override
  String get brainSettingsResetDesc =>
      'Elimina permanentemente todas las celdas de conocimiento de tu Cerebro. No se puede deshacer: ten cuidado.';

  @override
  String get brainSettingsResetting => 'Reiniciando…';

  @override
  String get brainSettingsResetButton => 'Reiniciar Cerebro';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Tu Cerebro permanece en este dispositivo; la IA en línea solo recibe el texto que autorizas en cada solicitud. Las sugerencias son informativas; no son consejos médicos ni de inversión.';

  @override
  String get brainSettingsDisclaimer =>
      'Las sugerencias del Cerebro usan la información disponible en la app. Son solo informativas, no diagnósticos ni consejos de inversión.';

  @override
  String get brainSettingsPrivacyCard =>
      'Los registros del Cerebro se guardan en este dispositivo. Aquí se muestra el estado del almacenamiento, incluida una advertencia si los registros son temporales. La IA en línea opcional envía solo el texto que autorizas en cada solicitud; la sincronización en la nube y las fuentes externas son decisiones aparte.';

  @override
  String get brainStorageFallbackWarning =>
      'No se pudo abrir la base de datos cifrada del Cerebro en este dispositivo, por lo que funciona en memoria temporal: lo que escribas en esta sesión NO se guardará y se perderá al cerrar la app. Reiniciar la app suele resolverlo.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nivel';

  @override
  String get brainSettingsStatusLabel => 'Estado';

  @override
  String get brainSettingsStatusLoaded => 'Cargado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Funciones';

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
  String get brainCapabilityTranscribe => 'Transcripción de voz';

  @override
  String get brainCapabilityVision => 'Comprensión visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Tu Cerebro aún no tiene celdas de conocimiento. Agrega información con “Configurar Cerebro” o procesa tu día con “Z-Report”.';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Tu Cerebro tiene $count celdas de conocimiento.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'No se pudo cargar el modelo. Revisa la memoria disponible del dispositivo. Las descargas nuevas requieren conexión, autorización de descarga y una credencial verificada de Hugging Face. Puedes reintentarlo.';

  @override
  String get brainSettingsResetDone => 'Tu Cerebro se reinició.';

  @override
  String get brainSettingsResetDialogBody =>
      'Se eliminarán permanentemente TODAS las celdas de conocimiento de tu Cerebro: perfil de salud, metas, días procesados y patrones extraídos.';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta acción no se puede deshacer.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configurar Cerebro';

  @override
  String get brainSetupTitle => 'Dale información a tu Cerebro';

  @override
  String get brainSetupSubtitle =>
      'La información que proporcionas permanece EN TU DISPOSITIVO y forma tu Cerebro personal. No se adjunta automáticamente a las solicitudes de IA en línea: la IA opcional envía solo el texto que autorizas cada vez. Comparte lo que quieras; todo es opcional.';

  @override
  String get privacyHook3 =>
      'La IA en línea opcional necesita conexión y tu autorización del texto exacto en cada solicitud. La autorización indica el proveedor y el modelo. Los registros manuales funcionan sin IA.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SALUD';

  @override
  String get brainSetupHealthDesc =>
      'Ayuda al Cerebro a ofrecer sugerencias seguras: lo que agregues es contexto, no un diagnóstico.';

  @override
  String get brainSetupDiseasesLabel => 'Enfermedades';

  @override
  String get brainSetupDiseasesHint => 'p. ej., diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'p. ej., cacahuates, polen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'p. ej., metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'p. ej., vitamina D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MI YO ACTUAL';

  @override
  String get brainSetupCurrentSelfHint =>
      '¿Cómo te describirías en este momento?';

  @override
  String get brainSetupDreamSelfSection => '✨ MI YO IDEAL';

  @override
  String get brainSetupDreamSelfHint => '¿En quién quieres convertirte?';

  @override
  String get brainSetupGoalsSection => '🎯 METAS';

  @override
  String get brainSetupGoalsDesc => 'Pueden ser concretas o abstractas.';

  @override
  String get brainSetupGoalsLabel => 'Tus metas';

  @override
  String get brainSetupGoalsHint =>
      'Correr un maratón / Menos tiempo de pantalla…';

  @override
  String get brainSetupSeeding => 'Creando Cerebro…';

  @override
  String get brainSetupBuildButton => 'Crear mi Cerebro';

  @override
  String get brainSetupSkipButton => 'Omitir por ahora';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Agrega al menos un dato para crear tu Cerebro: una enfermedad, una meta o “mi yo actual”.';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Tu Cerebro se creó con $count datos.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Tu Cerebro se creó con $count datos. Ya puede interpretar tus días usando solo tu información.';
  }

  @override
  String get brainSetupResultEmpty =>
      'No se encontró información para agregar al Cerebro. Si quieres, completa los campos e inténtalo de nuevo.';

  @override
  String get brainSetupResultRoleTag => 'CEREBRO · CREADO';

  @override
  String get brainSetupDisclaimer =>
      'La información que proporcionas permanece en tu dispositivo. Las sugerencias son solo informativas; no son diagnósticos ni consejos de inversión.';

  @override
  String get brainSetupAddButton => 'Agregar';

  @override
  String get brainZReportMicFailed =>
      'No se pudo iniciar el micrófono: la grabación no comenzó y no se capturó nada. Revisa el permiso del micrófono o escribe tu día abajo.';

  @override
  String get brainZReportMicDenied =>
      'Se denegó el acceso al micrófono, así que la grabación no empezó. Para permitirlo, abre Ajustes, entra en los permisos de esta app y activa el micrófono — o escribe tu día abajo.';

  @override
  String get brainZReportMicOpenSettings => 'Abrir ajustes';

  @override
  String get brainZReportPhotoPrompt =>
      'Describe los alimentos y bebidas que ves en esta foto e indica aproximadamente las porciones. Responde con una frase breve. Si no estás seguro, dilo en lugar de adivinar.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Algunas fotos no se pudieron analizar y se omitieron. Revisa el texto de arriba antes de procesarlo.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'No se analizaron tus fotos: el análisis de fotos no está disponible en este momento. No se agregaron al reporte de hoy.';

  @override
  String get brainZReportAbsentValue => 'no ocurrió';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Procesa tu día en el Cerebro';

  @override
  String get brainZReportSubtitle =>
      'Por la noche, describe tu día en unas frases: el Cerebro aprende solo de TUS datos, que se quedan en tu dispositivo. Si usas la IA en línea para procesarlos, solo se envía el texto que autorizas.';

  @override
  String get brainZReportVoiceSection => '🎙 REPORTE DE VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Inicia la grabación, cuenta cómo fue tu día y detenla. Después de la transcripción podrás editar el texto abajo o escribirlo tú mismo.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DE COMIDA';

  @override
  String get brainZReportFoodDesc =>
      'Fotografía tus comidas: cuando la IA esté lista, analizará automáticamente cada imagen (tipo de alimento y porción).';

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
  String get brainZReportProcessing => 'El Cerebro está procesando…';

  @override
  String get brainZReportEmptyNote =>
      'Para procesar, primero describe tu día en unas frases o agrega una foto de comida.';

  @override
  String get brainZReportNoMetrics =>
      'Aún no se pudo extraer nada medible de este reporte.';

  @override
  String brainZReportResultProcessed(Object count) {
    return 'Se procesaron $count mediciones en el Cerebro. Tu día ya forma parte de los patrones entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'CEREBRO · PROCESADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas esperan confirmación por un posible registro duplicado: $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      '¿Qué hiciste hoy? Por ejemplo: “Tomé 2 litros de agua, di 8,000 pasos y caminé 30 minutos por la tarde…”.';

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
      'Las sugerencias son solo informativas; no son diagnósticos ni consejos de inversión.';

  @override
  String get brainCycleOptInQuestion =>
      '¿Quieres llevar un seguimiento de tu período / ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Todo permanece en tu dispositivo y nunca sale de él. Puedes desactivarlo y eliminar todos los datos cuando quieras.';

  @override
  String get brainCycleOptInYes => 'Sí, configurarlo';

  @override
  String get brainCycleOptInNo => 'No';

  @override
  String get brainCycleOptInSkip => 'Omitir por ahora';

  @override
  String get brainCycleSetupTitle => 'CONFIGURACIÓN DEL CICLO';

  @override
  String get brainCycleAvgLength => 'Duración promedio del ciclo';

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
  String get brainCycleStatusPregnancy => 'Embarazo';

  @override
  String get brainCycleStatusBreastfeeding => 'Lactancia';

  @override
  String get brainCycleStatusBirthControl => 'Anticonceptivos';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopausia';

  @override
  String get brainCycleSyncAction => 'Actualizar con datos de salud';

  @override
  String get brainCycleSyncDialogTitle =>
      '¿Actualizar la fecha de referencia del ciclo?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Tus datos de salud indican que el último período comenzó el $date. ¿Quieres usar esta fecha como referencia del ciclo?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Actualizar';

  @override
  String get brainCycleSyncDialogCancel => 'Cancelar';

  @override
  String get brainCycleSyncNoData =>
      'No se encontró ningún período en tus datos de salud.';

  @override
  String get brainCycleSyncDenied =>
      'Permiso denegado. Activa el acceso en la configuración de Salud para sincronizar.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Lee directamente de Apple Health / Health Connect. Nada sale de tu dispositivo.';

  @override
  String get brainMoodErrorRead =>
      'No se pudo leer en este momento. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodRetry => 'Intentar de nuevo';

  @override
  String get brainMoodTodayLabel => 'HOY';

  @override
  String get brainMoodEditLink => 'editar';

  @override
  String get brainMoodRow => 'Tu ánimo';

  @override
  String get brainEnergyRow => 'Energía';

  @override
  String get brainMoodFormTitle => '¿CÓMO ESTÁS HOY?';

  @override
  String get brainMoodLabel => 'Ánimo';

  @override
  String get brainMoodFactorsLabel => 'Factores que influyen';

  @override
  String get brainMoodFactorsHide => 'ocultar';

  @override
  String get brainMoodFactorsAdd => 'agregar';

  @override
  String get brainMoodSaving => 'Guardando…';

  @override
  String get brainMoodSave => 'Guardar';

  @override
  String get brainMoodHistoryDisconnected =>
      'No se pudo conectar. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Aún no tienes registros de ánimo. Agrega el primero.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 días';

  @override
  String get brainMoodHistorySubtitle =>
      'Tu ánimo día a día. Más alto = mejor.';

  @override
  String get brainMoodHistoryRecentEntries => 'REGISTROS RECIENTES';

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
    return 'Vuelve a empezar: tu mejor racha fue de $days días 💪';
  }

  @override
  String get brainStreakOneDay => '1 día';

  @override
  String brainStreakDays(Object count) {
    return '$count días';
  }

  @override
  String get brainStreakFreezeActive =>
      'Protección activa: tu racha está a salvo';

  @override
  String get brainStreakHeatmapEmpty =>
      'Aún no hay datos. Completa tu primer día.';

  @override
  String get brainStreakLegendCompleted => 'completado';

  @override
  String get brainStreakLegendSkipped => 'omitido';

  @override
  String get brainStreakLegendMissed => 'sin completar';

  @override
  String get brainStreakBadgeDay => 'días';

  @override
  String get brainDomainAddAction => '+ Agregar';

  @override
  String get brainDomainTodayLabel => 'HOY';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Aún no hay resumen de hoy. Se irá completando a lo largo del día.';

  @override
  String get educationAreaTitle => 'Áreas · Educación';

  @override
  String get educationPillToday => 'Hoy';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Libros';

  @override
  String get educationCoursesEmpty => 'Aún no agregaste ningún curso.';

  @override
  String get educationBooksEmpty => 'Aún no agregaste ningún libro.';

  @override
  String get lifeDailySummaryTitle => 'Resumen diario';

  @override
  String get domainContentEmptyDefault =>
      'Aún no hay datos. Agrega tu primer registro.';

  @override
  String get healthRoleCoach => 'ENTRENADOR';

  @override
  String get brainMetricWater => 'Agua';

  @override
  String get brainMetricSleep => 'Sueño';

  @override
  String get brainMetricSteps => 'Pasos';

  @override
  String get brainMetricMood => 'Ánimo';

  @override
  String get brainMetricWorkout => 'Entrenamiento';

  @override
  String get brainMetricWeight => 'Peso';

  @override
  String get brainMetricCaffeine => 'Cafeína';

  @override
  String get brainMetricScreenTime => 'Tiempo de pantalla';

  @override
  String get brainMetricMeditation => 'Meditación';

  @override
  String get brainMetricReading => 'Lectura';

  @override
  String get brainMetricGratitude => 'Gratitud';

  @override
  String get brainMetricEnergy => 'Energía';

  @override
  String get brainMetricCyclePhase => 'Fase del ciclo';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Revisar';

  @override
  String get educationAddTaskTemplateChip => 'Agregar tarea / plantilla';

  @override
  String get educationHubSheetTitle => 'Educación · Agregar tarea / plantilla';

  @override
  String get educationHubSheetSubtitle =>
      'Tarea rápida, plantilla lista para usar o herramientas avanzadas.';

  @override
  String get educationSectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get educationHubNewTaskTitle => 'Nueva tarea';

  @override
  String get educationHubNewTaskSub => 'Agregar curso, libro o trabajo';

  @override
  String get educationHubNewBookTitle => 'Nuevo libro';

  @override
  String get educationHubNewBookSub => 'Agregar a la lista de lectura';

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
      'Repetición espaciada, recuerdo activo, Feynman';

  @override
  String get educationSectionAdvancedTools => 'HERRAMIENTAS AVANZADAS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planificación semanal';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Objetivos semanales de estudio por curso';

  @override
  String get educationHubWeeklyReviewTitle => 'Revisión semanal';

  @override
  String get educationHubWeeklyReviewSub =>
      'Compara el tiempo de estudio registrado con tu plan semanal';

  @override
  String get educationHubRoutineTemplatesTitle => 'Plantillas de rutinas';

  @override
  String get educationHubRoutineTemplatesSub => 'Bloques de estudio matutino';

  @override
  String get educationHubHistoryTitle => 'Historial';

  @override
  String get educationHubHistorySub => 'Historial de estudio registrado';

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
  String get educationPomodoroFocusMode => 'modo de concentración';

  @override
  String get educationPomodoroShortBreak => 'descanso corto';

  @override
  String get educationPomodoroLongBreak => 'descanso largo';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Reanudar';

  @override
  String get educationPomodoroBreak => 'Descanso';

  @override
  String get educationPomodoroReset => 'Reiniciar';

  @override
  String get educationPomodoroTodaySessions => 'Registros de estudio de hoy';

  @override
  String get educationPomodoroTodayTotalFocus => 'Tiempo de estudio de hoy';

  @override
  String get educationHistoryAppBar => 'Educación · Historial';

  @override
  String get educationHistoryStudyHistory => 'HISTORIAL DE ESTUDIO';

  @override
  String get educationHistorySubtitle => 'Constancia y semanas recientes.';

  @override
  String get educationHistoryEmpty =>
      'Aún no hay tiempo de estudio registrado. Las sesiones Pomodoro finalizadas y los registros de estudio que ingreses crearán tu historial aquí.';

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
  String get educationHistoryConsistencyHeatmap => 'Mapa de constancia';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 días';

  @override
  String get educationRoutineEditorAppBar => 'Educación · Editar horario';

  @override
  String get educationRoutineEditorNoBlocks => 'No hay bloques para este día';

  @override
  String get educationRoutineEditorAddBlock => 'Agregar bloque';

  @override
  String get educationRoutineEditorNewBlock => 'NUEVO BLOQUE';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Agrega un bloque de estudio';

  @override
  String get educationRoutineEditorTitleHint =>
      'Título (p. ej., estudio matutino)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Inicio: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fin: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Materia (opcional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tarea';

  @override
  String get educationTaskDetailNotFound => 'No se encontró la tarea.';

  @override
  String get educationTaskDetailNoEstimate => 'Sin estimación';

  @override
  String get educationTaskDetailCompleted => 'Completada';

  @override
  String get educationTaskDetailInProgress => 'En curso';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Trabajaste $minutes min hoy';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESO';

  @override
  String get educationTaskDetailAddSession => 'AGREGAR SESIÓN DE ESTUDIO';

  @override
  String get educationTaskDetailMinutesHint => 'Minutos';

  @override
  String get educationTaskDetailAddSessionButton => 'Agregar sesión';

  @override
  String get educationTaskDetailMarkCompleted => 'Marcar como completada';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarea completada';

  @override
  String get educationTaskDetailTodayActivity => 'ACTIVIDAD DE HOY';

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
    return '$percent% · $minutes min trabajados';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% guardado';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educación · Medición';

  @override
  String get educationTrackerDetailNotFound => 'No se encontró la medición.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESO ACTUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Esta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos por debajo del objetivo';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Según lo planeado';

  @override
  String get educationTrackerDetailGoals => 'METAS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Meta semanal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Meta mensual';

  @override
  String get educationTrackerDetailDeadline => 'Fecha límite';

  @override
  String get educationTrackerDetailHealthScore =>
      'PUNTUACIÓN DE SALUD DE LA MEDICIÓN';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Puntuación: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• ¡Todo va muy bien!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Puntuación: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros constantes...';

  @override
  String get educationTrackerDetailForecast => 'PRONÓSTICO A LARGO PLAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'A tu ritmo actual (promedio de 140 min/semana), alcanzarás ~78% de tu meta anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugerencia de meta adaptable';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '¡Superaste tu meta semanal ($percent%)! ¿La aumentamos un 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Aplicar';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Agregar al plan de mañana (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Agregar al paquete semanal';

  @override
  String get educationWeeklyReviewAppBar => 'Educación · Revisión semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando reporte...';

  @override
  String get educationWeeklyReviewThisWeek => 'ESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Tu rendimiento semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'RENDIMIENTO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours de estudio';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Completaste el $score% de tus metas esta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR MATERIA';

  @override
  String get educationWeeklyReviewAiCoachTag =>
      'ENTRENADOR DE IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar metas automáticamente';

  @override
  String get educationAnalyticsAppBar => 'Educación · Análisis';

  @override
  String get educationAnalyticsSubtitle => 'Mapa de tus 30 días.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Horas totales';

  @override
  String get educationAnalyticsKpiActiveDays => 'Días activos';

  @override
  String get educationAnalyticsKpiStreak => 'Racha';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Concentración %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DÍAS · HORAS DIARIAS';

  @override
  String get educationAnalyticsLegendLow => 'bajo';

  @override
  String get educationAnalyticsLegendHigh => 'alto';

  @override
  String get educationAnalyticsLegendToday => 'hoy';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSIDAD DE CONCENTRACIÓN POR HORA';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUCIÓN POR MATERIA';

  @override
  String get educationAnalyticsFootnote =>
      'El porcentaje de concentración considera las interrupciones y el uso del teléfono durante Pomodoro. La intensidad por hora abarca los últimos 90 días.';

  @override
  String get educationWeeklyPlanAppBar => 'Educación · Plan semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'META SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Define tu meta.';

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
  String get financePillPortfolio => 'Portafolio';

  @override
  String get financePillBudget => 'Presupuesto';

  @override
  String get financePillGoals => 'Metas';

  @override
  String get financePillSubscriptions => 'Suscripciones';

  @override
  String get financePillNews => 'Noticias';

  @override
  String get financeTopBarHome => 'Áreas · Finanzas';

  @override
  String get financeTopBarPortfolio => 'Finanzas · Portafolio';

  @override
  String get financeTopBarBudget => 'Finanzas · Presupuesto';

  @override
  String get financeTopBarGoals => 'Finanzas · Metas';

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
      'Agregar transacción / plantilla';

  @override
  String get financeHubSheetTitle =>
      'Finanzas · Agregar transacción / plantilla';

  @override
  String get financeHubSheetSubtitle =>
      'Transacción rápida, plantilla financiera lista para usar o administración.';

  @override
  String get financeSectionQuickTransaction => 'TRANSACCIÓN RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Registro rápido de transacciones';

  @override
  String get financeHubQuickEntrySub =>
      'Ingreso, gasto, transferencia · en un formulario';

  @override
  String get financeSectionFinanceTemplates => 'PLANTILLAS FINANCIERAS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de presupuesto';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, base cero, sobres · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Estrategias de inversión';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3 fondos, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planes para pagar deudas';

  @override
  String get financeHubDebtPlansSub =>
      'Bola de nieve, avalancha, consolidación';

  @override
  String get financeSectionManagement => 'ADMINISTRACIÓN';

  @override
  String get financeHubPortfolioMgmtTitle => 'Administración del portafolio';

  @override
  String get financeHubPortfolioMgmtSub => 'Distribución de activos';

  @override
  String get financeHubBudgetSub => 'Límites por categoría';

  @override
  String get financeHubGoalsSub => 'Fondo de emergencia, vivienda, vacaciones';

  @override
  String get financeHubSubscriptionsSub => 'Ver activas y sin usar';

  @override
  String get financeHubNewsSub => 'Mercado y portafolio';

  @override
  String get financeHubRulesTitle => 'Reglas automáticas de categoría';

  @override
  String get financeHubRulesSub => 'Comercio → categoría';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMONIO NETO';

  @override
  String get financeEntryAddIncomeTitle => 'Agregar ingreso';

  @override
  String get financeEntryAddExpenseTitle => 'Agregar gasto';

  @override
  String get financeEntryAddSavingsTitle => 'Agregar ahorro';

  @override
  String get financeEntryDefaultTitle => 'Finanzas';

  @override
  String get financeEntryNounIncome => 'Ingreso';

  @override
  String get financeEntryNounExpense => 'Gasto';

  @override
  String get financeEntryNounSavings => 'Ahorros';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoy';

  @override
  String get financeEntryAmountLabel => 'MONTO';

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
  String get financeEntryInvalidAmountSnack => 'Ingresa un monto válido';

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
  String get financeQuickAddTagPlaceholder => '+ agregar etiqueta';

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
  String get financeCategoryOther => 'Otra';

  @override
  String get financeQuickAiCategorized =>
      'Lo marqué en la categoría “Supermercado”.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Ubicación + monto + hora → coincide con el patrón de compras de Migros. Si es incorrecto, cámbialo abajo.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORÍAS';

  @override
  String get financeBudgetSectionFixedExpenses => 'GASTOS FIJOS (automáticos)';

  @override
  String get financeRulesBackLabel => 'Finanzas';

  @override
  String get financeRulesNewRuleLink => '+ Nueva regla';

  @override
  String get financeRulesHeroTitle => 'Reglas automáticas\nde categoría.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGLAS AUTOMÁTICAS DE CATEGORÍA · $count ACTIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '“Cuando llega una transacción, se revisan estas reglas en orden y se asigna la primera categoría que coincida”.';

  @override
  String get financeRulesStatActive => 'reglas activas';

  @override
  String get financeRulesStatTotal => 'reglas totales';

  @override
  String get financeRulesStatAccuracy => 'tasa de aciertos';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Se eliminó la regla “$name”';
  }

  @override
  String get financeRulesFooterNote =>
      'Las reglas se aplican en orden: gana la primera coincidencia. Las transacciones nuevas se clasifican automáticamente; siempre puedes cambiar la categoría manualmente.';

  @override
  String get financeRulesDismissDelete => 'Eliminar';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridad $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '“Aún no hay reglas. Agrega una para clasificar automáticamente las próximas transacciones”.';

  @override
  String get financeRulesCreateFirstButton => '+ Crear primera regla';

  @override
  String get financeRulesEditorTitle => 'Nueva regla.';

  @override
  String get financeRulesEditorSubtitle =>
      '“Escribe una condición y elige la categoría de destino. La probaré en la primera transacción”.';

  @override
  String get financeRulesEditorIfLabel => 'SI';

  @override
  String get financeRulesFieldDescription => 'descripción';

  @override
  String get financeRulesFieldAmount => 'monto';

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
      '“A partir de ahora, las transacciones que coincidan con esta regla se clasificarán automáticamente al agregarlas. Las existentes conservarán su categoría”.';

  @override
  String get financeRulesCancelButton => 'Cancelar';

  @override
  String get financeRulesSaveButton => 'Guardar regla';

  @override
  String get financeGoalsSectionActive => 'METAS ACTIVAS';

  @override
  String get financeGoalsSectionCompleted => 'COMPLETADAS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESO TOTAL DE LAS METAS';

  @override
  String get financeNewsSectionMarketSummary => 'RESUMEN DEL MERCADO';

  @override
  String get financeNewsHeroTitle => 'Titulares de hoy.';

  @override
  String get financeNewsEmptyState => 'No hay noticias.';

  @override
  String get financeNewsSentimentPositive => 'Alcista';

  @override
  String get financeNewsSentimentNegative => 'Bajista';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'DISTRIBUCIÓN';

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
  String get financeSubsAddButton => '+ Agregar suscripción';

  @override
  String get financeSubsCancelBothLink => 'Cancelar ambas →';

  @override
  String get financeSubsFooterNote =>
      'Los datos de uso se calculan a partir de tus estados de cuenta guardados y de la frecuencia con que abres la app.';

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
  String get healthAddRoutineLog => 'Agregar rutina / registro';

  @override
  String get healthStressNowLevel => 'NIVEL ACTUAL DE ESTRÉS';

  @override
  String get healthStressCalm => 'Calma';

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
  String get healthValueHintExample => 'p. ej., 75.5';

  @override
  String get healthSaveButton => 'Guardar';

  @override
  String get healthRecentMeasurements => 'MEDICIONES RECIENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value guardado';
  }

  @override
  String get healthHubSheetTitle => 'Salud · Agregar rutina / registro';

  @override
  String get healthHubSheetSubtitle =>
      'Elige un registro rápido, una plantilla lista o el centro de administración.';

  @override
  String get healthQuickLog => 'REGISTRO RÁPIDO';

  @override
  String get healthAddActivity => 'Agregar actividad';

  @override
  String get healthAddActivitySub =>
      'Entrenamiento, comida, medición: en un formulario';

  @override
  String get healthReadyTemplates => 'PLANTILLAS LISTAS';

  @override
  String get healthWorkoutPrograms => 'Programas de entrenamiento';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planes de alimentación';

  @override
  String get healthNutritionPlansSub =>
      'Mediterránea, keto, ayuno intermitente, definición/volumen · 9 planes';

  @override
  String get healthHubMedsTitle => 'Medicamentos';

  @override
  String get healthHubMedsSub => 'Registra qué tomas y cuándo';

  @override
  String get healthHubStretchTitle => 'Programa de estiramiento';

  @override
  String get healthHubStretchSub => 'Rutina de movilidad paso a paso';

  @override
  String get healthSupplementStacks => 'Combinaciones de suplementos';

  @override
  String get healthSupplementStacksSub =>
      'Mañana, noche, antes de entrenar · 8 combinaciones';

  @override
  String get healthManagement => 'ADMINISTRACIÓN';

  @override
  String get healthTrainingManagementMenu => 'Administración del entrenamiento';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, series, progreso';

  @override
  String get healthNutritionManagementMenu =>
      'Administración de la alimentación';

  @override
  String get healthNutritionManagementMenuSub =>
      'Objetivo de macros, plantilla de comidas';

  @override
  String get healthMedsSupplementMenu => 'Medicamentos y suplementos';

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
  String get healthStressAnalyticsMenu => 'Análisis de estrés';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frecuencia';

  @override
  String get healthIntegrationsMenu => 'Integraciones de salud';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlaciones y análisis de rendimiento y deficiencias';

  @override
  String get healthBiologyMenu => 'Biología y signos vitales';

  @override
  String get healthBiologyMenuSub =>
      'Tendencias de signos vitales, paneles sanguíneos y de nutrientes';

  @override
  String get healthBodyMenu => 'Medidas corporales';

  @override
  String get healthBodyMenuSub => 'Cintura, cadera, pecho y brazo';

  @override
  String get healthBloodworkMenu => 'Análisis de sangre';

  @override
  String get healthBloodworkMenuSub =>
      'Marcadores, rangos de referencia y tendencias';

  @override
  String get healthWellnessScoreMenu => 'Puntuación de bienestar';

  @override
  String get healthWellnessScoreMenuSub =>
      'Preparación diaria y desglose por área';

  @override
  String get healthReadinessLabel => 'PREPARACIÓN';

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
  String get healthMetricMovement => 'Movimiento';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGÍA Y SIGNOS VITALES';

  @override
  String get healthVitalTrendsTitle => 'Tendencias y panel de signos vitales.';

  @override
  String get healthVitalTrendsHeader => 'TENDENCIAS DE SIGNOS VITALES';

  @override
  String get healthBloodPanelHeader => 'PANEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Último panel sanguíneo';

  @override
  String get healthNutrientPanelHeader => 'PANEL DE NUTRIENTES';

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
  String get healthDailyNutritionHeader => 'ALIMENTACIÓN DIARIA';

  @override
  String get healthTodaysBalanceTitle => 'Balance de hoy.';

  @override
  String get healthMealTimelineHeader => 'CRONOLOGÍA DE COMIDAS';

  @override
  String get healthLowProteinWarning =>
      'Consumo bajo de proteínas: podrías considerar un batido de proteínas.';

  @override
  String get healthMacroCalories => 'Calorías';

  @override
  String get healthMacroProtein => 'Proteínas';

  @override
  String get healthMacroCarbs => 'Carbohidratos';

  @override
  String get healthMacroFat => 'Grasas';

  @override
  String get healthTrainingTopBarLabel => 'Salud · Entrenamiento';

  @override
  String get healthFitnessBodyHeader => 'CONDICIÓN FÍSICA Y CUERPO';

  @override
  String get healthTrainingFormTitle => 'Entrenamiento y condición física.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESO SEMANAL';

  @override
  String get healthSparklineSoon => 'Minigráfica (próximamente)';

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
  String get healthStatFat => 'Grasas';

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
    return 'Confianza baja ($percent%). Faltan algunos datos (sueño, VFC o actividad).';
  }

  @override
  String get healthDomainDistribution => 'DESGLOSE POR ÁREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Últimos 7 días · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIANZA $percent%';
  }

  @override
  String get healthScoreLoadError =>
      'No se puede calcular la puntuación en este momento.';

  @override
  String get healthDimFitness => 'Condición física';

  @override
  String get healthDimStrength => 'Fuerza';

  @override
  String get healthDimSleep => 'Sueño';

  @override
  String get healthDimNutrition => 'Nutrición';

  @override
  String get healthDimStress => 'Estrés';

  @override
  String get healthDimCardio => 'Cardiometabólico';

  @override
  String get healthHowTitle => 'CÓMO SE CALCULA ESTA PUNTUACIÓN';

  @override
  String get healthHowShrinkage =>
      'Cada área recibe un nivel de confianza según la cantidad de datos registrados. Las áreas con baja confianza se acercan al valor neutro de 70 y pesan menos: pocos datos no pueden generar una puntuación sólida engañosa.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Peso $weight% · confianza $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: no se incluye; aún faltan datos';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Ajuste por carga del organismo: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Ajuste por equilibrio de recuperación: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active de $total áreas tienen datos suficientes · confianza promedio $percent%';
  }

  @override
  String get healthFactors => 'Factores';

  @override
  String get healthSuggestion => 'Sugerencia';

  @override
  String get healthMedicalDisclaimer =>
      'Solo con fines informativos; no es asesoramiento médico.';

  @override
  String get healthMedTopBarLabel => 'Salud · Medicación';

  @override
  String get healthMedSupplementHeader => 'MEDICAMENTOS Y SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'Horario de hoy.';

  @override
  String get healthTodaysScheduleHeader => 'HORARIO DE HOY';

  @override
  String get healthNoMedsToday => 'No hay medicamentos programados para hoy.';

  @override
  String get healthInteractionWarning => 'Advertencia de interacción';

  @override
  String get healthInteractionWarningBody =>
      'El magnesio y los antibióticos pueden interactuar si se toman con menos de 2 horas de diferencia.';

  @override
  String get healthSupplementStackHeader => 'COMBINACIÓN DE SUPLEMENTOS';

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
  String get healthAddPanelButton => '+ Agregar panel';

  @override
  String get healthDownloadPdf => 'Descargar en PDF';

  @override
  String get healthShareWithDoctor => 'Compartir con tu médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arrastra los PDF de tus análisis o toma una foto: la IA extrae los marcadores automáticamente. Los rangos de referencia se normalizan por laboratorio.';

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
  String get healthMarkerNotFound => 'No se encontró el marcador';

  @override
  String get healthEnterNewValue => 'Ingresar nuevo valor';

  @override
  String get healthReferenceRange => 'Rango de referencia';

  @override
  String get bloodTrendTitle => 'Tendencia';

  @override
  String get bloodTrendSingle =>
      'Necesitas al menos dos análisis para ver una tendencia: la curva aparecerá aquí después del próximo.';

  @override
  String get bloodTrendLatest => 'Más reciente';

  @override
  String get bloodTrendPrevious => 'Anterior';

  @override
  String get bloodTrendRising => 'En aumento';

  @override
  String get bloodTrendFalling => 'En descenso';

  @override
  String get bloodTrendStable => 'Estable';

  @override
  String get bloodConsultPersistent =>
      'Este valor estuvo fuera del rango de referencia en tus últimos dos análisis. Podrías considerar consultarlo con un profesional de la salud.';

  @override
  String get bloodConsultSevere =>
      'Este valor está muy alejado del rango de referencia. Podrías considerar consultarlo con un profesional de la salud.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS no diagnostica; esto es solo un resumen de tus datos. Habla con tu médico antes de tomar decisiones.';

  @override
  String get healthTrainingManagementTitle =>
      'Administración del entrenamiento';

  @override
  String get healthAddProgram => 'Agregar programa';

  @override
  String get healthMedsManagementTitle => 'Medicamentos y suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratorio de nutrición';

  @override
  String get healthRoutinesManagementTitle => 'Rutinas diarias y semanales';

  @override
  String get healthPss10ScreenTitle => 'Cuestionario PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Cronología de salud';

  @override
  String get healthConnectScreenTitle => 'Integraciones de salud';

  @override
  String get healthAnalyticsScreenTitle => 'Análisis de salud';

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
  String get homeVehicleNoneAdded => 'sin vehículo agregado';

  @override
  String homeVehicleService(Object date) {
    return 'servicio $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h de sueño';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Racha de $days días';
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
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos',
      one: '1 hábito',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Áreas · Vida';

  @override
  String get lifeTopBarHabits => 'Vida · Hábitos';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vida · Plan trimestral';

  @override
  String get lifeTopBarGoals => 'Vida · Metas';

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
  String get lifePillGoals => 'Metas';

  @override
  String get lifePillAlignment => 'Alineación';

  @override
  String get lifePillCharacter => 'Carácter';

  @override
  String get lifePillVision => 'Visión';

  @override
  String get lifeRoleTagPsychologist => 'PSICÓLOGO';

  @override
  String get lifeAddLife => 'Agregar a tu vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINEACIÓN DE ESTE MES';

  @override
  String get lifeTodayAlignmentQuestion =>
      '¿QUÉ TAN EN LÍNEA CON TUS VALORES ESTUVISTE HOY?';

  @override
  String get lifeTodayHabits => 'HÁBITOS DE HOY';

  @override
  String get lifeTodayJournal => 'DIARIO DE HOY';

  @override
  String get lifeHabitsLoading => 'Cargando hábitos…';

  @override
  String get lifeNoHabitsYet => 'Aún no hay hábitos.';

  @override
  String get lifeAddHabit => 'Agregar hábito';

  @override
  String get lifeGoalsLoading => 'Cargando metas…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'No hay un plan trimestral activo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Crear plan trimestral';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount metas · promedio $average · semana $week/12',
      one: '1 meta · promedio $average · semana $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Este trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDENCIA MENSUAL DE ALINEACIÓN';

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
  String get lifeTrendRising => 'en aumento';

  @override
  String get lifeTrendFalling => 'en descenso';

  @override
  String get lifeTrendNotEnoughData => 'Aún no hay suficientes datos';

  @override
  String get lifeCharacterEmptyMessage =>
      'Tus rasgos de carácter aparecerán aquí cuando haya suficientes datos del diario y de tus hábitos.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir jardín del carácter';

  @override
  String get lifeVisionEmptyMessage =>
      'Aún no escribiste tu visión a 10 años. Describe aquí el futuro que deseas para cada área de tu vida.';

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
  String get lifeHubTitle => 'Vida · Agregar';

  @override
  String get lifeHubSubtitle =>
      'Metas, plantillas y herramientas: todo en un menú.';

  @override
  String get lifeHubSectionGoalMgmt => 'METAS Y ADMINISTRACIÓN';

  @override
  String get lifeHubNewGoal => 'Nueva meta';

  @override
  String get lifeHubNewGoalSub => 'Crear una meta SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan trimestral';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semanas · visión → tarea';

  @override
  String get lifeHubHabits => 'Hábitos';

  @override
  String get lifeHubHabitsSub => 'Seguimiento y progreso';

  @override
  String get lifeHubLifeCenter => 'Centro de vida';

  @override
  String get lifeHubLifeCenterSub =>
      'Registra lo importante de hoy: contribuye a tu puntuación de alineación';

  @override
  String get todayQuickChipLifeCenter => '+ centro de vida';

  @override
  String get lifeHubLifestyle => 'Estilo de vida';

  @override
  String get lifeHubLifestyleSub =>
      'Películas, series, libros y juegos extraídos de tu diario';

  @override
  String get lifeHubTemplates => 'Explorador de plantillas';

  @override
  String get lifeHubTemplatesSub =>
      'Programas listos para usar en todas las áreas';

  @override
  String get lifeHubSectionTemplates => 'PLANTILLAS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Métodos para hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditación';

  @override
  String get lifeHubBreathingExercises => 'Ejercicios de respiración';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitud y diario';

  @override
  String get lifeHubGoalFrameworks => 'Métodos para metas';

  @override
  String get lifeHubSectionTools => 'HERRAMIENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Proyectos';

  @override
  String get lifeHubProjectsSub => 'Proyectos del trimestre activo';

  @override
  String get lifeHubCharacterFarm => 'Jardín del carácter';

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
      'Ingresos pasivos frente al tiempo que cubren tus gastos';

  @override
  String get lifeHubLifeJournal => 'Diario de vida';

  @override
  String get lifeHubLifeJournalSub => 'Emoción del momento y reflexión diaria';

  @override
  String get lifeHubBreathingSub => 'Pantalla de práctica';

  @override
  String get lifeHubGratitudeJournal => 'Diario de gratitud';

  @override
  String get lifeHubGratitudeJournalSub => '3 cosas · ritual nocturno';

  @override
  String get lifeHubMeditationProgramsSub => '6 programas · 7–30 días';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Aún no agregaste hábitos';

  @override
  String get lifeHabitsEmptyHint => 'Toca el botón + de abajo para empezar';

  @override
  String get lifeHabitsAllDone => '¡Excelente! ¡Completaste todos los hábitos!';

  @override
  String get lifeHabitsKeepGoing => '¡Sigue así, ya casi terminas!';

  @override
  String get lifeHabitChained => 'Encadenado';

  @override
  String get lifeNewHabit => 'Nuevo hábito';

  @override
  String get lifeHabitNameHint => 'Nombre del hábito...';

  @override
  String get lifeChooseIcon => 'Elegir ícono';

  @override
  String get lifeFrequency => 'Frecuencia';

  @override
  String get lifeFreqDaily => 'Todos los días';

  @override
  String get lifeFreqWeekdays => 'Días entre semana';

  @override
  String get lifeFreqWeekends => 'Fines de semana';

  @override
  String get lifeFreqCustom => 'Personalizada';

  @override
  String get lifeFreqFlexible => 'Flexible';

  @override
  String get lifeWeeklyTargetLabel => 'Días por semana';

  @override
  String get lifeWeeklyTargetHint =>
      'Omitir un día no rompe nada: solo cuenta la semana.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target esta semana';
  }

  @override
  String get lifeAddHabitButton => 'Agregar hábito';

  @override
  String get lifeQpEmptyTitle => 'Sin plan trimestral activo';

  @override
  String get lifeQpEmptyBody =>
      'Crea un plan de 12 semanas y\ndirige tu energía a lo que importa.';

  @override
  String get lifeQpCreateButton => 'Crear plan trimestral';

  @override
  String get lifeQpNotStarted => 'El plan aún no comienza';

  @override
  String get lifeQpCompleted => 'Plan completado';

  @override
  String get lifeQpVision => 'Visión';

  @override
  String get lifeQpVisionPlaceholder =>
      'Toca para escribir tu visión del trimestre...';

  @override
  String get lifeQpAddFirstGoal =>
      'Toca el botón + para agregar tu primera meta (hasta 4)';

  @override
  String get lifeQpTimelineTitle => 'Cronología de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaración de visión';

  @override
  String get lifeQpVisionHint => '¿En qué quieres centrar este trimestre?';

  @override
  String get lifeSave => 'Guardar';

  @override
  String get lifeNewGoalTitle => 'Nueva meta';

  @override
  String get lifeEditGoalTitle => 'Editar meta';

  @override
  String get lifeGoalName => 'Nombre de la meta';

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
  String get lifeAdd => 'Agregar';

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
  String get lifeDeleteGoalTitle => 'Eliminar meta';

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
      '¿QUÉ HICISTE HOY POR TUS METAS A LARGO PLAZO?';

  @override
  String get lifeCenterEntryHint =>
      'P. ej., estudié 2 horas para el examen, envié 3 solicitudes de empleo...';

  @override
  String get lifeCenterCategory => 'CATEGORÍA';

  @override
  String get lifeCenterAddEntry => 'Agregar registro';

  @override
  String get lifeCenterNoEntries =>
      'Aún no hay registros. Reflexiona sobre tu progreso.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Escribe algo sobre tu progreso';

  @override
  String get lifeGoalCreateTitle => 'Crear meta';

  @override
  String get lifeGoalCreateSubtitle => 'Define una meta SMART';

  @override
  String get lifeGoalInfoSection => 'Detalles de la meta';

  @override
  String get lifeGoalFieldTitle => 'Título';

  @override
  String get lifeGoalTitleHint => 'Nombre de tu meta';

  @override
  String get lifeGoalFieldDescription => 'Descripción';

  @override
  String get lifeGoalDescriptionHint => 'Describe tu meta en detalle';

  @override
  String get lifeGoalCategory => 'Categoría';

  @override
  String get lifeGoalCatHealth => 'Salud';

  @override
  String get lifeGoalCatFinance => 'Finanzas';

  @override
  String get lifeGoalCatEducation => 'Educación';

  @override
  String get lifeGoalCatCareer => 'Carrera profesional';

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
  String get lifeGoalMeasurable => 'Meta medible';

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
  String get lifeGoalAddMilestone => 'Agregar hito';

  @override
  String get lifeGoalPriority => 'Prioridad';

  @override
  String get lifeGoalPriorityLow => 'Bajo';

  @override
  String get lifeGoalPriorityMedium => 'Media';

  @override
  String get lifeGoalPriorityHigh => 'Alto';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Crear meta';

  @override
  String get lifeGoalActiveGoals => 'Metas activas';

  @override
  String get lifeMilestoneDialogTitle => 'Hito';

  @override
  String get lifeMilestoneNameHint => 'Nombre de la submeta';

  @override
  String get lifeMilestoneDateOptional => 'Elegir fecha (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Ingresa un título para la meta';

  @override
  String get lifeGoalCreated => 'Meta creada';

  @override
  String get lifeLifestyleHubTitle => 'Centro de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Viendo';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteca';

  @override
  String get lifeLifestyleTabPlay => 'Juegos';

  @override
  String get lifeLifestyleAddComingSoon => 'Próximamente: agregar actividad';

  @override
  String get lifeLifestyleEmptyWatch => 'Aún no hay películas ni series';

  @override
  String get lifeLifestyleEmptyRead => 'Aún no hay libros';

  @override
  String get lifeLifestyleEmptyPlay => 'Aún no hay juegos ni pasatiempos';

  @override
  String get lifeMeditationTitle => 'Programas de meditación';

  @override
  String get lifeMeditationSubtitle =>
      'Prácticas guiadas de nivel principiante a avanzado';

  @override
  String get lifeMeditationSessions => 'SESIONES';

  @override
  String get lifeMeditationStart => 'INICIAR PROGRAMA';

  @override
  String get lifeBreathingTitle => 'Temporizador de respiración.';

  @override
  String get lifeBreathingPhaseInhale => 'inhala';

  @override
  String get lifeBreathingPhaseHold => 'mantén';

  @override
  String get lifeBreathingPhaseExhale => 'exhala';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'cuadrada';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilibrio';

  @override
  String get lifeBreathingPatternLong => 'larga';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Reanudar';

  @override
  String get lifeCharacterTitle => 'Jardín del carácter.';

  @override
  String get lifeCharacterAvgLast30d => 'PROMEDIO · ÚLTIMOS 30 DÍAS';

  @override
  String get lifeCharacterFooter =>
      'Las puntuaciones de rasgos se calculan automáticamente correlacionando los datos de tu diario, hábitos, finanzas y ánimo. No se pueden editar manualmente: cambian al vivir.';

  @override
  String get lifeFreedomTitle => '¿Cuánto falta para tu libertad?';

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
      'Rendimiento anual esperado';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflación';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retiro seguro';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital objetivo';

  @override
  String get lifeFreedomDisclaimer =>
      'Esto es una estimación, no asesoramiento de inversión. Puedes ajustar el modelo en los supuestos.';

  @override
  String get lifeGratitudeTitle => 'Gratitud de hoy.';

  @override
  String get lifeGratitudePrompt => '“3 cosas para hoy...”';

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
      'Tu visión alimenta tus metas y el panel de alineación. Ver alineación de metas →';

  @override
  String get lifeProjectDetailHeader => 'DETALLES DEL PROYECTO';

  @override
  String get lifeProjectStatus => 'ESTADO';

  @override
  String get lifeProjectCompleted => 'Completada';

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
  String get miscVehiclePillCost => 'Costo';

  @override
  String get miscVehiclePillVehicles => 'Vehículos';

  @override
  String get miscVehicleHubSheetTitle => 'Vehículo · Agregar';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Agrega combustible, servicio, un gasto o una plantilla de mantenimiento.';

  @override
  String get miscVehicleSectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get miscVehicleQuickFuelTitle => 'Carga de combustible';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, precio, estación';

  @override
  String get miscVehicleQuickServiceTitle => 'Registro de servicio';

  @override
  String get miscVehicleQuickServiceSub => 'Aceite, filtro, piezas';

  @override
  String get miscVehicleQuickExpenseTitle => 'Gasto';

  @override
  String get miscVehicleQuickExpenseSub => 'Estacionamiento, peajes, seguro';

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
      'Específicas para gasolina, diésel, híbridos/eléctricos';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparación estacional';

  @override
  String get miscVehicleTplSeasonalSub => 'Invierno (octubre) · Verano (marzo)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'promedio de los últimos 30 días';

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
      'Una estructura de varios días que evoluciona gradualmente. Un cambio mucho más profundo que un solo hábito.';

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
    return '✓ Iniciaste el programa “$name”';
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
    return 'Se reanudó “$name”';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Día $day completado · $count rutinas nuevas agregadas';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Día $day completado';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return 'Se reinició “$name”';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Iniciaste el programa “$name”';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DÍAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '“$name” en pausa: reanúdalo cuando quieras';
  }

  @override
  String get miscProgramAbandonTitle => '¿Salir del programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return 'Se detendrá “$name”. Tu progreso queda guardado y puedes reiniciarlo cuando quieras.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Salir';

  @override
  String miscProgramStoppedSnack(Object name) {
    return 'Se detuvo “$name”';
  }

  @override
  String get miscProgramAbandonFooter => 'Salir del programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Día $day';
  }

  @override
  String get miscProgramPausedBadge => 'EN PAUSA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '“$name” está en pausa. Reanúdalo cuando quieras: seguirás desde el día en que te quedaste, sin perder días.';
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
  String get miscProgramFinishedBadge => 'COMPLETADAS';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days días completados 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crea tu propia rutina en el creador inteligente';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · TU CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparando tu carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Z-Report';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count reportes';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report diario';

  @override
  String get miscZRaporuSubtitle => 'Resume tu día en 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      '¡Mejora la constancia de tu Z-Report diario! Enviaste 4 reportes en los últimos 7 días.';

  @override
  String get miscZRaporuRecording => 'Grabando...';

  @override
  String get miscZRaporuTapToSpeak => 'Toca para hablar';

  @override
  String get miscZRaporuTextHint => 'O escribe aquí...';

  @override
  String get miscZRaporuExtractFields => 'Campos para extraer';

  @override
  String get miscZRaporuModuleHealth => 'Salud';

  @override
  String get miscZRaporuModuleFinance => 'Finanzas';

  @override
  String get miscZRaporuModuleEducation => 'Educación';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar mi reporte';

  @override
  String get miscZRaporuExtractedData => 'Datos extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Reportes anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count datos extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Escribe un texto o graba';

  @override
  String get miscZRaporuProcessing => 'Procesando reporte...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMACIÓN';

  @override
  String get miscPaywallDisclaimerBody =>
      'La suscripción se renueva automáticamente al final de cada período; puedes cancelarla cuando quieras. El pago se cobra a través de App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Derecho de desistimiento';

  @override
  String get miscPaywallTermsOfUse => 'Términos de uso';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidad';

  @override
  String get miscPaywallFree => 'Gratis';

  @override
  String get miscPaywallProductUnavailable =>
      'No se puede obtener el producto seleccionado de la tienda en este momento. Vuelve a intentarlo en unos segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'Tu compra está pendiente de aprobación. Te avisaremos cuando se confirme.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Falló la restauración: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain es una función Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Activa tu suscripción para desbloquear todas las áreas y acceder a análisis avanzados.';

  @override
  String get miscPaywallUpgrade => 'Mejorar plan';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexión';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'ESENCIA DE ESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXIÓN · IA';

  @override
  String get miscWeeklySectionRetreat => 'REFLEXIÓN SEMANAL';

  @override
  String get miscErrorStateTitle => 'Algo salió mal';

  @override
  String get onboardingConsentDialogTitle => 'Confirmaciones finales';

  @override
  String get onboardingConsentIntro =>
      'Antes de comenzar a usar LifeOS, necesitamos estas confirmaciones:';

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
      'Activar funciones de IA (tus consultas las procesa un servicio de IA)';

  @override
  String get onboardingConsentAiHint =>
      'Tus datos anteriores NO se usan para entrenar la IA. Puedes desactivarlo después en Yo → Privacidad.';

  @override
  String get onboardingConsentSyncTitle =>
      'Sincronización en la nube (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Déjala desactivada si prefieres.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar y comenzar';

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
  String get onboardingRecoFocusLearning => 'Aprendizaje / concentración';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrición';

  @override
  String get onboardingRecoFocusNewHabit => 'Nuevo hábito';

  @override
  String get onboardingRecoSeededNote =>
      'Seleccionado según tus respuestas iniciales; cámbialo si quieres.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TIEMPO DIARIO';

  @override
  String get onboardingRecoTimeLow => 'Ligero · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Medio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Amplio · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quiero un programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Agrega un recorrido paso a paso de varios días.';

  @override
  String get onboardingRecoForYouLabel => 'PARA TI';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Recorrido guiado';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTINAS';

  @override
  String get onboardingRecoAddAllButton => 'Agregar todo';

  @override
  String get onboardingRecoSkip => 'Omitir por ahora';

  @override
  String get onboardingPersonaHeaderLabel => 'SELECCIÓN DE IDENTIDAD';

  @override
  String get onboardingPersonaTitle => '¿Quién eres?';

  @override
  String get onboardingPersonaSubtitle =>
      'Tu elección adapta LifeOS a ti: los paneles, las metas predeterminadas y las sugerencias de IA se ajustan a ella.';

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
  String get onboardingPersonaParentTitle => 'Madre o padre';

  @override
  String get onboardingPersonaParentTagline => 'Familia, rutina, planificación';

  @override
  String get onboardingPersonaRetireeTitle => 'Persona jubilada';

  @override
  String get onboardingPersonaRetireeTagline =>
      'Salud, vida social, pasatiempos';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Emprendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKR, métricas, crecimiento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizada';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos los paneles activos; configúralo por tu cuenta';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de salud';

  @override
  String get onboardingHealthStep1Title => 'Información básica';

  @override
  String get onboardingHealthStep1Desc =>
      'Necesitamos estos datos para calcular con precisión tu metabolismo basal y gasto energético diario total.';

  @override
  String get onboardingHealthFillAllError => 'Completa todos los campos';

  @override
  String get onboardingHealthGenderMale => 'Masculino';

  @override
  String get onboardingHealthGenderFemale => 'Femenino';

  @override
  String get onboardingHealthFieldAge => 'Edad';

  @override
  String get onboardingHealthFieldHeight => 'Estatura';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Antecedentes médicos';

  @override
  String get onboardingHealthStep2Desc =>
      '¿Tienes alguna enfermedad activa, alergia o tomas medicamentos?';

  @override
  String get onboardingHealthAddMedicalItem => 'Agregar dato médico (opcional)';

  @override
  String get onboardingHealthStep3Title => 'Meta principal';

  @override
  String get onboardingHealthStep3Desc => '¿Qué quieres lograr?';

  @override
  String get onboardingHealthGoalCut => 'Perder grasa';

  @override
  String get onboardingHealthGoalBulk => 'Ganar masa';

  @override
  String get onboardingHealthGoalMaintain => 'Mantener';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposición corporal';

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
  String get onboardingHealthStep5Title => 'Preferencia alimentaria';

  @override
  String get onboardingHealthStep5Desc =>
      '¿Cómo prefieres distribuir tus macronutrientes?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrada';

  @override
  String get onboardingHealthDietHighProtein => 'Alta en proteínas';

  @override
  String get onboardingHealthDietLowCarb => 'Baja en carbohidratos';

  @override
  String get onboardingHealthStep6Title => 'Estructura de entrenamiento';

  @override
  String get onboardingHealthStep6Desc =>
      'Define la distribución semanal de tus entrenamientos.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Borrador de distribución... Por ahora, toca Siguiente.';

  @override
  String get onboardingHealthStep7Title => 'Creador de ejercicios';

  @override
  String get onboardingHealthStep7Desc => 'Elige los ejercicios de cada día.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crea tu rutina... Toca Siguiente para continuar con cardio';

  @override
  String get onboardingHealthStep8Title => 'Meta de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minutos objetivo por semana.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutos / semana';

  @override
  String get onboardingHealthStep9Title => 'Meta de agua';

  @override
  String get onboardingHealthStep9Desc =>
      'Recomendamos 35 ml por kg de peso corporal.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / día';

  @override
  String get onboardingHealthStep10Title => 'Meta de sueño';

  @override
  String get onboardingHealthStep10Desc =>
      'Busca dormir entre 7 y 9 horas cada noche.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar y crear motor';

  @override
  String get onboardingHealthStep11Desc =>
      'Estos son tus valores base calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Meta';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calorías objetivo';

  @override
  String get onboardingHealthSummaryProtein => 'Proteínas';

  @override
  String get onboardingHealthSummaryFat => 'Grasas';

  @override
  String get onboardingHealthSummaryCarbs => 'Carbohidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Creando...';

  @override
  String get onboardingHealthSubmitButton => 'Completar configuración';

  @override
  String get onboardingWizardBack => 'Atrás';

  @override
  String get onboardingFinanceAppBarTitle => 'Configurar finanzas';

  @override
  String get onboardingFinanceSkip => 'Omitir';

  @override
  String get onboardingFinanceStep1Title => 'Tipo de ingreso';

  @override
  String get onboardingFinanceStep1Subtitle =>
      '¿Cómo obtienes tu ingreso principal?';

  @override
  String get onboardingFinanceIncomeSalary => 'Sueldo';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Por cuenta propia';

  @override
  String get onboardingFinanceIncomeMixed => 'Mixto';

  @override
  String get onboardingFinancePayFreqLabel => 'FRECUENCIA DE PAGO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'Cada dos semanas';

  @override
  String get onboardingFinancePayMonthly => 'Mensual';

  @override
  String get onboardingFinanceStep2Title => 'Cifras mensuales';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Ingresa tus montos mensuales aproximados.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Ingreso mensual';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Gastos fijos mensuales';

  @override
  String get onboardingFinanceDailyNetBudget => 'Presupuesto neto diario';

  @override
  String get onboardingFinanceStep3Title => 'Obligaciones';

  @override
  String get onboardingFinanceStep3Subtitle =>
      '¿Tienes deudas activas u obligaciones recurrentes?';

  @override
  String get onboardingFinanceDebtNo => 'Sin deudas';

  @override
  String get onboardingFinanceDebtYes => 'Con deudas';

  @override
  String get onboardingFinanceObligationLabel => 'NIVEL DE OBLIGACIONES';

  @override
  String get onboardingFinanceLevelLow => 'Bajo';

  @override
  String get onboardingFinanceLevelMedium => 'Media';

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
  String get onboardingFinanceRiskBalanced => 'Equilibrada';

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
  String get onboardingFinanceStep5Title => 'Portafolio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Agrega tus activos actuales si quieres. Puedes omitir este paso.';

  @override
  String get onboardingFinanceAddAsset => 'Agregar activo';

  @override
  String get onboardingFinanceStep6Title => 'Metas de ahorro';

  @override
  String get onboardingFinanceStep6Subtitle => 'Define tus metas financieras.';

  @override
  String get onboardingFinanceSavingsRate => 'Tasa de ahorro';

  @override
  String get onboardingFinanceEmergencyFund => 'Fondo de emergencia';

  @override
  String get onboardingFinanceMonthlySavings => 'Ahorro mensual';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Objetivo del fondo de emergencia';

  @override
  String get onboardingFinanceStep7Title => 'Revisar y crear';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Tu entorno financiero está listo.';

  @override
  String get onboardingFinanceSubmitButton => 'Finalizar configuración';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de ingreso';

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
  String get onboardingFinanceAddAssetDialogTitle => 'Agregar activo';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nombre (opcional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancelar';

  @override
  String get onboardingFinanceDialogAdd => 'Agregar';

  @override
  String get routinesTopBarTitle => 'Mis rutinas';

  @override
  String get routinesNewFab => 'Nueva rutina';

  @override
  String get routinesModuleAll => 'Todo';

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
  String get routinesGentleStreakTooltip => 'Racha flexible: permite 1 omisión';

  @override
  String get routinesCompleteTodayTooltip => 'Completar hoy';

  @override
  String get routinesDetailTopBarTitle => 'Rutina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Racha flexible';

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
  String get routinesTemplateSourceLabel => 'PLANTILLA DE ORIGEN';

  @override
  String get routinesIdentityLabel => 'IDENTIDAD · POR QUÉ';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Tu curva de constancia aparecerá aquí al completar algunos días.';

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
      'Actualiza los campos de esta rutina. Las veces que la completaste se conservan.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Crea la tuya en lugar de usar una plantilla. Todo en una pantalla.';

  @override
  String get routinesBuilderNameLabel => 'Nombre';

  @override
  String get routinesBuilderNameHint => 'p. ej., meditación matutina de 10 min';

  @override
  String get routinesBuilderIdentityLabel => 'Identidad · Por qué (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      '¿En quién te convierte esta rutina? Los hábitos basados en la identidad duran más.';

  @override
  String get routinesBuilderIdentityHint =>
      'p. ej., quiero ser una persona sana y disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => '¿Cómo la registras?';

  @override
  String get routinesKindCheckbox => 'Marcar';

  @override
  String get routinesKindQuantity => 'Cantidad';

  @override
  String get routinesKindDuration => 'Duración (min)';

  @override
  String get routinesKindTargetByDate => 'Por fecha';

  @override
  String get routinesKindAvoid => 'Salir';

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
  String get routinesBuilderNotFoundSnack => 'No se encontró la rutina';

  @override
  String get routinesBuilderNameRequiredSnack => 'La rutina necesita un nombre';

  @override
  String get routinesBuilderPickDaySnack => 'Elige al menos un día';

  @override
  String get routinesAvoidExplainer =>
      'Rutina para dejar algo: evitas algo que no quieres hacer (alcohol, pantalla, fumar…). Marca cada día sin hacerlo: tu racha cuenta esos días.';

  @override
  String get routinesTargetHint3 => 'Objetivo (p. ej., 3)';

  @override
  String get routinesUnitHintGlass => 'Unidad (p. ej., vaso)';

  @override
  String get routinesDurationHint20 => 'Duración en minutos (p. ej., 20)';

  @override
  String get routinesTargetHint5 => 'Objetivo (p. ej., 5)';

  @override
  String get routinesUnitHintKg => 'Unidad (p. ej., kg)';

  @override
  String get routinesPickEndDate => 'Elegir fecha de fin';

  @override
  String get routinesHealthAutoLabel =>
      'Completar automáticamente con Salud (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect marca automáticamente esta rutina cuando superas 7,000 pasos diarios. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Esta rutina se completa automáticamente cuando tu sueño nocturno supera 6 horas (360 min). El permiso se solicita en el dispositivo.';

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
  String get routinesDescriptionHint =>
      'p. ej., todos los días justo al despertar';

  @override
  String get routinesReminderLabel => 'Recordatorio';

  @override
  String get routinesReminderNone => 'Sin recordatorio (agregar uno)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Sueles registrar alrededor de las $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Usar';

  @override
  String get routinesCriticalLabel => 'Rutina crítica';

  @override
  String get routinesCriticalSub =>
      'Omitir esta rutina hace que el día se puntúe como “a medio completar”';

  @override
  String get routinesGentleStreakLabel => 'Racha flexible';

  @override
  String get routinesGentleStreakSub =>
      'Activado: permite 1 omisión. Desactivado: estricto; una sola falta reinicia la racha.';

  @override
  String get routinesSaveChangesButton => 'Guardar cambios';

  @override
  String get routinesSaveRoutineButton => 'Guardar rutina';

  @override
  String get routinesInsightsTopBar => 'Análisis';

  @override
  String get routinesInsightsEmpty =>
      'Aún no hay rutinas. Tus análisis aparecerán aquí cuando agregues y completes algunas.';

  @override
  String get routinesInsightsHeading => 'Análisis de rutinas';

  @override
  String get routinesStatActive => 'Rutinas activas';

  @override
  String get routinesStatTotalCompletions => 'Total de veces completadas';

  @override
  String get routinesStatLast30 => 'Últimos 30 días';

  @override
  String get routinesStatConsistency => 'Constancia';

  @override
  String get routinesInsightMostConsistent => 'La más constante';

  @override
  String get routinesInsightStrongestWeekday => 'Tu día más fuerte';

  @override
  String get routinesModuleBreakdownLabel => 'DESGLOSE POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SALUD';

  @override
  String get routinesHealthSyncDescription =>
      'Lee datos de pasos, sueño y entrenamientos de Apple Health / Health Connect y completa automáticamente las rutinas correspondientes. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'No se pudieron leer los datos de salud: se requiere permiso en el dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'No se encontraron datos de salud coincidentes para completar rutinas.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizando…';

  @override
  String get routinesHealthSyncButton => 'Sincronizar con datos de salud';

  @override
  String get routinesValueCheckInEnterValue => 'Ingresa el valor de hoy';

  @override
  String get routinesValueCheckInValueHint => 'Valor';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (opcional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Ingresa un número válido';

  @override
  String get routinesValueCheckInCancel => 'Cancelar';

  @override
  String get routinesSaveButton => 'Guardar';

  @override
  String get routinesTodaySectionLabel => 'MIS RUTINAS';

  @override
  String get routinesTodaySeeAll => 'Ver todo';

  @override
  String get routinesTodayEmptyTitle => 'Aún no tienes rutinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Elige una de la biblioteca de plantillas o crea tu propia rutina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Racha flexible';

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
  String get settingsTopBarTitle => 'Configuración';

  @override
  String get settingsHeroTitle => 'Yo.';

  @override
  String get settingsSectionProfile => 'PERFIL';

  @override
  String get settingsRowIdentityTitle => 'Tu identidad';

  @override
  String get settingsRowIdentitySub =>
      'Datos biométricos, metas, horario de sueño';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Categorías archivadas';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Ve y restaura lo que archivaste';

  @override
  String get settingsRowMentorPersonaTitle => 'Personalidad del mentor';

  @override
  String get settingsRowMentorPersonaSub =>
      'Elige el tono de orientación de la IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memoria de IA';

  @override
  String get settingsRowAiMemorySub => 'Datos que la IA recuerda sobre ti';

  @override
  String get settingsRowRoutinesTitle => 'Mis rutinas';

  @override
  String get settingsRowRoutinesSub =>
      'Ver, completar y editar rutinas activas';

  @override
  String get settingsRowInsightsTitle => 'Análisis';

  @override
  String get settingsRowInsightsSub =>
      'Constancia, rutina más estable, desglose por módulo';

  @override
  String get settingsRowBrainSetupTitle => 'Configurar Cerebro';

  @override
  String get settingsRowBrainSetupSub =>
      'Dale al Cerebro tu perfil de salud, tu yo actual/ideal y tus metas';

  @override
  String get settingsRowBrainInsightsTitle => 'Análisis del Cerebro';

  @override
  String get settingsRowBrainInsightsSub =>
      'Patrones entre áreas y preguntas personales al Cerebro';

  @override
  String get settingsRowZReportTitle => 'Z-Report (diario)';

  @override
  String get settingsRowZReportSub =>
      'Registra tu día en el Cerebro cada noche por voz o texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Configuración del Cerebro';

  @override
  String get settingsRowBrainSettingsSub => 'Privacidad y reinicio del Cerebro';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de varios días, como reinicio matutino de 21 días';

  @override
  String get settingsSectionFinance => 'FINANZAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Reglas automáticas de categoría';

  @override
  String get settingsRowCategoryRulesSub =>
      'Asignación de comercio → categoría';

  @override
  String get settingsRowSubscriptionsTitle => 'Suscripciones';

  @override
  String get settingsRowSubscriptionsSub =>
      'Controla las suscripciones activas y sin usar';

  @override
  String get settingsSectionAccount => 'CUENTA';

  @override
  String get settingsRowSignInTitle => 'Iniciar sesión / Registrarse';

  @override
  String get settingsRowSignInSub => 'Para sincronizar en la nube';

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
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Sesión cerrada en este dispositivo. No pudimos confirmar la revocación de la sesión en el servidor.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'No se pudieron eliminar las credenciales del proveedor. Intenta cerrar sesión de nuevo.';

  @override
  String get settingsRowPlansTitle => 'Planes / Mejorar plan';

  @override
  String get settingsRowPlansSub => 'Gratis / Premium: opciones de la tienda';

  @override
  String get settingsSectionData => 'DATOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorías';

  @override
  String get settingsRowCategoriesSub =>
      'Categorías de seguimiento activas y archivadas';

  @override
  String get settingsRowTrackersTitle => 'Mediciones personalizadas';

  @override
  String get settingsRowTrackersSub =>
      'Registra lo que quieras con tus propias métricas diarias';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteca de plantillas';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Más de 60 planes listos: entrenamiento, nutrición, finanzas y hábitos';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizar ahora';

  @override
  String get settingsRowSyncNowSub => 'Sincronización manual con la nube';

  @override
  String get settingsSyncStartedSnack => 'Sincronización iniciada.';

  @override
  String get settingsSyncDoneSnack =>
      'Sincronización completada: tus datos están actualizados.';

  @override
  String get settingsSyncHeldSub =>
      'Algunos registros están retenidos — toca para revisar';

  @override
  String get settingsSyncHeldDialogTitle => 'Registros retenidos';

  @override
  String get settingsSyncHeldDialogBody =>
      'Este dispositivo estuvo sin conexión más de 30 días, así que algunos registros que ya no están en el servidor no se subieron — otro dispositivo pudo haberlos eliminado. Al volver a sincronizar se guarda primero una copia de seguridad en este dispositivo, luego se carga el estado completo del servidor (el servidor manda y lo eliminado sigue eliminado) y se reenvían tus cambios sin enviar. Los cambios en registros eliminados en otro lugar se descartan.';

  @override
  String get settingsSyncResyncAction => 'Volver a sincronizar';

  @override
  String settingsSyncResyncDone(Object discarded, Object requeued) {
    return 'Sincronización lista: $requeued cambios reenviados, $discarded descartados porque el registro se eliminó en otro lugar. La copia de seguridad queda en este dispositivo.';
  }

  @override
  String get syncBackupsTitle => 'Copias de sincronización';

  @override
  String get syncBackupsIntro =>
      'Antes de cada nueva sincronización, los cambios sin enviar y los registros retenidos se guardan en este dispositivo. Al restaurar se vuelven a escribir y se envían de nuevo; la copia permanece.';

  @override
  String get syncBackupsEmpty =>
      'Aún no hay copias. Aparecerá una la primera vez que vuelvas a sincronizar.';

  @override
  String syncBackupsRunTitle(Object count, Object when) {
    return '$when · $count registros';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count más';
  }

  @override
  String get syncBackupsRestoreAction => 'Restaurar';

  @override
  String syncBackupsRestored(Object restored, Object skipped) {
    return '$restored registros restaurados, $skipped omitidos (eliminados definitivamente o sin su medición).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Al restaurar se sobrescribe la versión actual de estos registros en este dispositivo y, tras sincronizar, en tus otros dispositivos. ¿Continuar?';

  @override
  String get settingsSyncBackupsRowTitle => 'Copias de sincronización';

  @override
  String get settingsSyncBackupsRowSub =>
      'Registros guardados antes de volver a sincronizar';

  @override
  String get settingsSyncQuotaSnack =>
      'El almacenamiento en la nube está lleno, por eso la sincronización está en pausa. Tus datos están seguros en este dispositivo. Vuelve a intentarlo más tarde.';

  @override
  String get settingsSyncQuotaRowSub => 'Nube llena: sincronización en pausa';

  @override
  String get settingsSyncPausedSub =>
      'La sincronización está en pausa por nuestra parte. Tus datos están seguros en este dispositivo';

  @override
  String get settingsSyncPausedSnack =>
      'La sincronización está en pausa por nuestra parte durante un tiempo. Tus datos están seguros en este dispositivo y no se perdió nada. Continuará sola más tarde.';

  @override
  String get settingsRowExportTitle => 'Exportar';

  @override
  String get settingsRowExportSub => 'Descargar JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Reporte médico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Comparte un resumen claro de tus datos de salud';

  @override
  String get doctorReportPeriodTitle => 'Período del reporte';

  @override
  String get doctorReportPeriod7 => 'Últimos 7 días';

  @override
  String get doctorReportPeriod30 => 'Últimos 30 días';

  @override
  String get doctorReportPeriod90 => 'Últimos 90 días';

  @override
  String get doctorReportNote =>
      'El PDF se genera en inglés para facilitar que lo compartas con profesionales de la salud. Nada sale de tu dispositivo a menos que decidas compartirlo.';

  @override
  String get doctorReportGenerate => 'Generar y compartir';

  @override
  String get settingsRowBackupTitle => 'Copia de seguridad';

  @override
  String get settingsRowBackupSub => 'Copia de seguridad local parcial';

  @override
  String get settingsRowArchiveTitle => 'Archivo';

  @override
  String get settingsRowArchiveSub => 'Todos los reportes mensuales';

  @override
  String get settingsSectionDiagnostics => 'DIAGNÓSTICO';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnóstico';

  @override
  String get settingsRowDiagnosticsSub =>
      'Registros de la app, reportes de fallos';

  @override
  String get settingsRowHealthLogsTitle => 'Registros de estado';

  @override
  String get settingsRowHealthLogsSub =>
      'Diario detallado del estado de la app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidad';

  @override
  String get settingsRowPrivacySub =>
      'Controles de datos y reportes opcionales de fallos';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get settingsRowPrivacyPolicySub => 'Uso de datos, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Términos de uso';

  @override
  String get settingsRowTermsSub =>
      'Términos del servicio y reglas de suscripción';

  @override
  String get settingsSectionAccountActions => 'ACCIONES DE LA CUENTA';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Eliminar mi cuenta permanentemente';

  @override
  String get settingsRowDeleteAccountSub =>
      'Solicita la eliminación en línea y borra los datos de esta cuenta en este dispositivo.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistema operativo personal para tu vida, con prioridad sin conexión.';

  @override
  String get settingsDeleteDialogTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Si eliminas tu cuenta, ocurre lo siguiente:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• La app pide a nuestro servidor que elimine tu cuenta en línea y tus registros sincronizados. Solo después de que el servidor confirme la eliminación borra los datos de esta cuenta en este dispositivo; el área de invitado y las demás cuentas de este teléfono se quedan. Si nadie más tiene datos en el teléfono, se borra todo lo que contiene y la app vuelve a empezar desde la configuración. Si la app no puede comprobarlo, borra solo los datos de esta cuenta. Los archivos de versiones anteriores de la app que no pertenecen a ninguna cuenta se quedan mientras otra persona use el teléfono. Si la eliminación falla o no se puede confirmar, no se borra ningún registro de este dispositivo (las claves que introdujiste tú para servicios de datos externos se quitan primero); verás qué sigue ahí y podrás intentarlo de nuevo.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Si tienes una suscripción activa, también debes cancelarla por separado en App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta acción no se puede deshacer.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, escribe “DELETE” abajo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Eliminar mi cuenta';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'No se confirmó la eliminación de la cuenta en línea';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Se borraron los datos de este dispositivo. No pudimos confirmar la eliminación de tu cuenta en línea ni de los datos en la nube; es posible que sigan existiendo. Vuelve a iniciar sesión para solicitar su eliminación o contacta a soporte mediante los datos de la política de privacidad.';

  @override
  String get settingsAccountDeletedSnack =>
      'Tu cuenta fue eliminada. Cerrando sesión...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'No se pudo eliminar la cuenta: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Descartar';

  @override
  String get settingsDialogConfirmButton => 'Aceptar';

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
  String get settingsMemoryHero => 'Lo que la IA recuerda.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count DATOS GUARDADOS';
  }

  @override
  String get settingsMemoryComposerHint => 'Agregar un nuevo dato...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'No pudimos confirmar que se guardara. No borramos lo que escribiste.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'No pudimos confirmar la eliminación.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Guardaré esto como lo escribiste, sin categoría.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Todas · $count';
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
      'Estas son tus notas guardadas. Puedes agregarlas o eliminarlas aquí.';

  @override
  String get settingsMemoryCategoriesTitle =>
      'Lo que la memoria puede aprender';

  @override
  String get settingsMemoryCategoriesSub =>
      'Se aprende de tus registros confirmados. Al desactivar una categoría se borra lo aprendido de ella.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relaciones';

  @override
  String get settingsMemoryLearning => 'Aprender de mis registros';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Aún sin responder: no se aprende nada de aquí hasta que lo actives.';

  @override
  String get settingsMemoryReset => 'Restablecer memoria';

  @override
  String get settingsMemoryResetConfirm =>
      '¿Olvidar todo lo guardado? Los patrones aprendidos no volverán por sí solos.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Aprendido de tus registros · se borra si se borran esos registros';

  @override
  String get mentorNoticeTitle => 'Tu mentor';

  @override
  String get mentorNoticeBody =>
      'Hay una observación a partir de tus registros. Abre la app y mira en «Perspectivas».';

  @override
  String get settingsMentorNoticeTitle => 'Aviso del mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Una nota breve cuando hay una observación a partir de tus registros confirmados. La observación y su fuente se leen en la app. Si no hay en qué basarla, no se envía. Si eliges «Diario» y tienes un recordatorio de rutina, llega dentro de él y no por separado.';

  @override
  String get settingsMentorNoticeDaily => 'Diario';

  @override
  String get settingsMentorNoticeWeekly => 'Semanal';

  @override
  String get settingsMentorNoticeOff => 'Desactivado';

  @override
  String get mentorAskSectionLabel => 'PREGUNTA A TUS REGISTROS';

  @override
  String get mentorAskHelper =>
      'Las respuestas salen solo de registros que confirmaste, con la fuente debajo. Funciona sin conexión.';

  @override
  String get mentorAskHint => 'p. ej., ¿cómo va mi sueño?';

  @override
  String get mentorAskButton => 'Preguntar';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    return '$label: media de $recent en los últimos 7 días ($recentDays días), $baseline en los 30 días anteriores ($baselineDays días).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    return '$label: media de $recent en los últimos 7 días ($recentDays días); no hay datos anteriores para comparar.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    return '$label: sin registros en los últimos 7 días; media de $baseline en los 30 días anteriores ($baselineDays días).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: sin registros en los últimos 37 días.';
  }

  @override
  String mentorAnswerSource(int days) {
    return 'Fuente: $days días de tus registros. Un patrón no es una causa.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'No pude vincular esta pregunta con tus registros. Tienes registros de: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Aún no hay registros para responder.';

  @override
  String get peopleSuggestLabel =>
      'Vincular a una tarjeta de persona (opcional)';

  @override
  String get peopleTitle => 'Personas';

  @override
  String get peopleSettingsSub =>
      'Tarjetas de personas, solo en este dispositivo';

  @override
  String get peopleIntro =>
      'Cuando escribes sobre alguien, puedes vincularlo a una tarjeta en la pantalla de confirmación. Las tarjetas se quedan en este dispositivo y nunca se envían.';

  @override
  String get peopleEmpty => 'Aún no hay tarjetas de personas.';

  @override
  String get peopleOff =>
      'Las relaciones están desactivadas en los ajustes de memoria, así que las tarjetas están ocultas y no se sugieren nombres.';

  @override
  String peopleMentionCount(int count) {
    return 'Menciones: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Última: $date';
  }

  @override
  String get peopleDeleteTitle => '¿Eliminar esta tarjeta?';

  @override
  String get peopleDeleteBody =>
      'Se eliminan la tarjeta y sus vínculos. Tus notas se quedan.';

  @override
  String onThisDayTitle(String date) {
    return 'HACE UN AÑO HOY · $date';
  }

  @override
  String get onThisDaySource => 'Fuente: tus registros confirmados de ese día.';

  @override
  String get onThisDayShowFeelings => 'Mostrar cómo me sentía ese día';

  @override
  String memoryAddedLine(String sentence) {
    return 'Añadido a la memoria: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Deshacer';

  @override
  String memoryProposalLine(String sentence) {
    return '¿Guardar en la memoria? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Guardar';

  @override
  String get memoryProposalNo => 'No';

  @override
  String get memoryFactPending =>
      'Propuesto, no está en la memoria hasta que lo guardes';

  @override
  String get memoryFactUnsupported =>
      'Los números ya no lo respaldan · no se usa';

  @override
  String get memoryFactKept =>
      'Aprendido de tus registros · en la memoria, puedes borrarlo aquí';

  @override
  String get memoryChatKnowsNothing => 'Todavía no he aprendido nada sobre ti.';

  @override
  String get memoryChatKnows => 'Esto es lo que sé de ti:';

  @override
  String memoryChatForgetAsk(String fact) {
    return '¿Olvido esto? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '¿Cambiar “$fact” por “$words”?';
  }

  @override
  String get memoryChatChoose => 'Encajan varias cosas. ¿Cuál quieres decir?';

  @override
  String get memoryChatDone =>
      'Hecho. El cambio aparece en la pantalla de memoria.';

  @override
  String get memoryChatNotFound =>
      'Nada de lo que sé encaja con estas palabras. No cambió nada.';

  @override
  String get memoryChatFailed => 'No se pudo guardar. No cambió nada.';

  @override
  String get memoryChatUnchanged => 'De acuerdo, no cambió nada.';

  @override
  String get memoryChatForget => 'Olvidar';

  @override
  String get memoryChatChange => 'Cambiar';

  @override
  String get settingsMentorSaveButton => 'Selecciona un estilo';

  @override
  String get settingsMentorSectionLabel => 'PERSONALIDAD DEL MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Elige un tono. Los ejemplos de abajo muestran cada estilo.';

  @override
  String get settingsMentorPersonaCalmName => 'Entrenador tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Entrenador exigente';

  @override
  String get settingsMentorPersonaStoicName => 'Sabio estoico';

  @override
  String get settingsMentorFooter =>
      'Toca un estilo para seleccionarlo. Puedes cambiar tu elección aquí.';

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
  String get settingsProfileFieldGender => 'Género';

  @override
  String get settingsProfileFieldHeight => 'Estatura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Masculino';

  @override
  String get settingsProfileGenderFemale => 'Femenino';

  @override
  String get settingsProfileGenderOther => 'Otra';

  @override
  String get settingsProfileFieldBloodType => 'Tipo de sangre';

  @override
  String get settingsProfileFieldChronicDiseases => 'Enfermedades crónicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separa con comas';

  @override
  String get settingsProfileSectionGoals => 'Metas';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorías diarias';

  @override
  String get settingsProfileGoalDailyWater => 'Agua diaria';

  @override
  String get settingsProfileGoalSleep => 'Meta de sueño';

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
  String get todayGreetingNight => 'Que descanses';

  @override
  String todayStreakDays(Object days) {
    return '$days días';
  }

  @override
  String get todaySectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ comida';

  @override
  String get todayQuickChipTransaction => '+ transacción';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ ánimo';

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
  String get todayTabAreas => 'Explorar';

  @override
  String discoverAreaCount(Object count) {
    return '$count áreas';
  }

  @override
  String get discoverAskInChat => 'Preguntar en el chat';

  @override
  String get discoverNotMedical => 'Esto no es consejo médico.';

  @override
  String get discoverNotInvestment => 'No es asesoría de inversión.';

  @override
  String get discoverLensesTitle => 'Perspectivas para explorar';

  @override
  String get discoverLensEducationWorkTitle => 'Educación y trabajo';

  @override
  String get discoverLensLifeQuestion => 'Metas, rutinas, fechas importantes';

  @override
  String get discoverLensFinanceQuestion =>
      '¿A dónde va tu dinero en los próximos 30 días?';

  @override
  String get discoverLensHealthQuestion =>
      'Solo las señales de salud que activas';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Tu enfoque y plan de aprendizaje';

  @override
  String get discoverLensAssetsQuestion => 'Garantías, pólizas y mantenimiento';

  @override
  String get todayTabInsights => 'Análisis';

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
  String get todayStressManualInputsHeader => 'DATOS MANUALES (OPCIONALES)';

  @override
  String get todayStressInputRmssd => 'VFC RMSSD (ms)';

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
    return 'Quedan $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'AGREGAR ALIMENTO PERSONALIZADO';

  @override
  String get todayDietFoodNameHint => 'Nombre del alimento';

  @override
  String get todayAddButton => 'Agregar';

  @override
  String get todayHydrationGoalTitle => 'Meta diaria de agua';

  @override
  String get todayHydrationTitle => 'Hidratación';

  @override
  String get todaySectionQuickAddShort => 'AGREGAR RÁPIDO';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizados';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTRO DE HOY';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Aún no hay registros.';

  @override
  String get todayMedsTitle => 'Medicamentos y suplementos';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total tomados';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'Faltan $count';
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
  String get todayMoodTitle => 'Seguimiento del ánimo';

  @override
  String get todayMoodEnergyLevel => 'Nivel de energía';

  @override
  String get todayMoodAnxietyLevel => 'Nivel de ansiedad';

  @override
  String get todayMoodEmotionsHeader => 'EMOCIONES';

  @override
  String get todayMoodStressTriggersHeader => 'DESENCADENANTES DE ESTRÉS';

  @override
  String get todayMoodGratitudeHeader => '¿POR QUÉ ESTÁS AGRADECIDO HOY?';

  @override
  String get todayMoodGratitudeHint => 'Tu nota de gratitud...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DEL DIARIO';

  @override
  String get todayMoodJournalNoteHint => '¿Cómo estuvo tu día?...';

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
  String get todayMoodSavedSnack => 'Tu ánimo se guardó';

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
  String get todayLifestyleSocialSub => 'conexiones significativas';

  @override
  String get todayLifestyleStressLevel => 'Nivel de estrés';

  @override
  String get todayLifestyleStressCalm => 'Calma';

  @override
  String get todayLifestyleStressMax => 'Máx.';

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
    return 'Si una cuenta usa $email, te llegará un enlace de restablecimiento.';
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
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount hábitos activos · racha de $streak días',
      one: '1 hábito activo · racha de $streak días',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completadas hoy';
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
    return '¿Seguro que quieres eliminar la meta “$title”?';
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
    return '“A tu ritmo actual, es decir, DCA trimestral y ahorro del 38%, alcanzas la libertad a los $age años”.';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'en $years años · tasa de retiro seguro del 4%';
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
    return '“Lo escribiste en diciembre de 2025 y lo leíste 3 veces en los últimos 4 meses. $count párrafos siguen sin cambios”.';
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
    return 'Tu recorrido “$programName” terminó. Completaste $completed/$total días ($consistency% de constancia)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · omitiste $missedDays días';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Terminó la semana $week y completaste casi todos los días ($days/7). Estás encontrando el ritmo de “$program”; recuerda lo difícil que antes parecía lo que esta semana ya te resultó fácil. La semana pasada quizá parecía lejano; ahora se está volviendo un hábito. Este ritmo es excelente.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Diste el paso $days/7 días de la semana $week. El cuerpo y la mente se están adaptando: superaste la mitad y es un ritmo sostenible. ¿Qué tuvieron en común los días en que sí lo hiciste? Intenta conservar ese entorno la próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 en la semana $week. No es poco: es más que cero. No te castigues por los días omitidos; no es pereza, puede faltar un desencadenante o haber demasiada dificultad. Reduce un paso: por ejemplo, prueba 3 minutos en lugar de 10. Empieza la próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Terminó la semana $week. El hábito aún no se afianzó, y está bien. Al principio, la mayoría tropieza, se levanta y vuelve a intentarlo. El programa no te está presionando: puedes empezar desde el día 1 cuando quieras. ¿Qué faltó esta semana? Ajústalo y vuelve al programa.';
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
    return '✓ Se completaron $count rutinas con datos de salud.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ “$name” completada para hoy';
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
    return '$base · $shown visibles';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'Se eliminará “$name”. Esta acción no se puede deshacer.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Recordatorio $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ “$name” actualizada';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rutina “$name” creada';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Termina: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Meta: $target · ¿qué hiciste hoy?';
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
    return 'La personalización de “$title” estará disponible pronto';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Sin resultados para “$query”';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '“Se requieren correo y contraseña”.';

  @override
  String get authErrorPasswordPolicy =>
      '“La contraseña no cumple los requisitos de seguridad”.';

  @override
  String get authConfirmEmailNotice =>
      '“Revisa tu correo y confirma tu cuenta”.';

  @override
  String get authErrorCredentialsMismatch =>
      '“El correo o la contraseña no coinciden. ¿Quieres intentarlo de nuevo?”.';

  @override
  String get authForgotPasswordTitle => 'Restablecer contraseña';

  @override
  String get authForgotPasswordBody =>
      'Se enviará un enlace de restablecimiento a tu correo.';

  @override
  String get authEmailHint => 'Correo electrónico';

  @override
  String get authCancel => 'Cancelar';

  @override
  String get authSend => 'Enviar';

  @override
  String get authErrorValidEmailRequired => '“Se requiere un correo válido”.';

  @override
  String get authWelcomeTitle => 'Te damos la bienvenida a\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '“Tus datos te pertenecen”.';

  @override
  String get authEmailLabel => 'CORREO ELECTRÓNICO';

  @override
  String get authEmailSampleHint => 'nombre@example.com';

  @override
  String get authPasswordLabel => 'CONTRASEÑA';

  @override
  String get authForgotPasswordLink => 'Olvidé mi contraseña';

  @override
  String get authPasswordMinHint => 'al menos 8 caracteres';

  @override
  String get authPasswordRuleMinLength => 'Al menos 8 caracteres';

  @override
  String get authPasswordRuleUppercase => 'Al menos 1 letra mayúscula';

  @override
  String get authPasswordRuleLowercase => 'Al menos 1 letra minúscula';

  @override
  String get authPasswordRuleDigit => 'Al menos 1 dígito';

  @override
  String get authPasswordRuleSpecial =>
      'Al menos 1 carácter especial (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Puede que ya exista una cuenta con este correo. Prueba a iniciar sesión o a restablecer tu contraseña.';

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
  String get authLegalAnd => ' y la ';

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
    return '✓ “$name” completada hoy';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '“$name” eliminada';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ “$name” completada';
  }

  @override
  String get routineReminderChannelName => 'Recordatorios de rutinas';

  @override
  String get routineReminderChannelDesc =>
      'Recordatorios diarios para tus rutinas';

  @override
  String get routineReminderTitle => 'Es hora de una rutina';

  @override
  String get routineReminderBodyCalm =>
      'Un recordatorio amable: tu rutina te espera cuando estés listo.';

  @override
  String get routineReminderBodyTough =>
      'Sin excusas. Completa la rutina de hoy, ahora.';

  @override
  String get routineReminderBodyStoic =>
      'Esto está bajo tu control: esta rutina. Dedícale atención.';

  @override
  String get routineReminderActionDone => 'Listo';

  @override
  String get logEditTopBarLabel => 'Registro · Editar';

  @override
  String get logEditTitle => 'Revisión diaria';

  @override
  String get logEditSearchHint => 'Buscar categoría';

  @override
  String get logEditNoValueYet => 'Aún no hay valor';

  @override
  String get logEditNoRecordsYet => 'Aún no hay registros';

  @override
  String get logEditSaveButton => 'Guardar';

  @override
  String get logEditCancelButton => 'Cancelar';

  @override
  String get logEditTextLabel => 'Texto';

  @override
  String get lifeMilestoneCancelButton => 'Cancelar';

  @override
  String get lifeMilestoneAddButton => 'Agregar';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ÚLTIMA MEDICIÓN · HOY A LAS 07:14';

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
  String get onboardingFlowLifeAppBarTitle => 'Configurar vida';

  @override
  String get onboardingFlowSkip => 'Omitir';

  @override
  String get onboardingFlowNext => 'Siguiente';

  @override
  String get onboardingFlowBuilding => 'Creando...';

  @override
  String get onboardingFlowLifeIdentityTitle =>
      '¿En quién quieres convertirte?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Describe la persona que quieres llegar a ser.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'p. ej., alguien creativo y disciplinado, con independencia financiera y que vive a su manera.';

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
      'Agrega metas con distintos horizontes de tiempo.';

  @override
  String get onboardingFlowLifeAddGoal => 'Agregar meta';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Título';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Objetivo medible';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'p. ej., un patrimonio neto de \$100k';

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
      'ENFOQUE PRINCIPAL DE ESTE AÑO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'p. ej., construir independencia financiera con mi empresa emergente';

  @override
  String get onboardingFlowLifeChangeLabel => 'QUÉ DEBE CAMBIAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'p. ej., dejar de posponer las sesiones de trabajo profundo';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regla de alineación';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      '¿Cuándo debe considerarse que un día estuvo alineado con tus metas?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Completar al menos 1 tarea crítica';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3 o más horas productivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir mi rutina diaria';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regla personalizada';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Finalizar configuración de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configurar educación';

  @override
  String get onboardingFlowEducationFocusTitle => 'Enfoque actual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '¿Cuál es tu principal meta educativa o profesional ahora?';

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
      'p. ej., Cálculo 101, curso intensivo de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidad semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      '¿Qué días puedes estudiar?';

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
      'Distribuimos tus minutos semanales de manera uniforme. Ajústalos si hace falta.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Aún no se creó un horario.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar y crear';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Tu entorno de aprendizaje está listo.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Concentración';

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
  String get templatesReadyHeading => 'Plantillas listas para usar';

  @override
  String get templatesRecommendCta =>
      '¿No sabes por dónde empezar? Déjame sugerirte un punto de partida respaldado por la ciencia.';

  @override
  String get templatesSearchHint => 'Buscar plantillas...';

  @override
  String get templatesDomainAll => 'Todo';

  @override
  String get templatesNoMatch => 'No hay plantillas coincidentes';

  @override
  String get templatesNotFoundTitle => 'No se encontró la plantilla';

  @override
  String get templatesNotFoundHeading => 'Esta plantilla no existe';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPCIÓN';

  @override
  String get templatesSectionWhy => '¿POR QUÉ ESTO?';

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
  String templatesAddedToList(Object title) {
    return '✓ “$title” se agregó a tu lista de rutinas';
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
  String get templatesFinishAddRoutine => 'Finalizar y agregar a rutina';

  @override
  String get templatesNextStep => 'Siguiente paso';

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
      'Agrega tu primera categoría para empezar.';

  @override
  String get categoriesSearchHint => 'Buscar categorías';

  @override
  String get categoriesNoMatchTitle => 'Sin coincidencias';

  @override
  String get categoriesNoMatchMessage => 'Prueba otra búsqueda.';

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
  String get categoriesTypeBoolean => 'Booleana (hecho / sin hacer)';

  @override
  String get categoriesTypeNumeric => 'Numérica (kg, min, ₺, cantidad)';

  @override
  String get categoriesTypeText => 'Texto';

  @override
  String get categoriesTypeScale => 'Escala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unidad';

  @override
  String get categoriesFieldMin => 'Mín.';

  @override
  String get categoriesFieldMax => 'Máx.';

  @override
  String get categoriesFieldColor => 'Color';

  @override
  String get categoriesFieldIcon => 'Ícono';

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
  String get categoriesTypeShortBoolean => 'Booleana';

  @override
  String get categoriesTypeShortScale => 'Escala';

  @override
  String get categoriesTypeShortNumeric => 'Numérica';

  @override
  String get categoriesDetailFallback => 'Categoría';

  @override
  String get categoriesNotFound => 'No se encontró la categoría';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoría · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detalles';

  @override
  String get categoriesActive => 'Activo';

  @override
  String get categoriesSave => 'Guardar';

  @override
  String get categoriesSectionLogs => 'Registrar entradas';

  @override
  String get categoriesNoEntries => 'Aún no hay entradas.';

  @override
  String get categoriesSectionPlans => 'Planes';

  @override
  String get categoriesAddPlan => 'Agregar plan';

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
  String get categoriesFilterAll => 'Todo';

  @override
  String get categoriesCadenceDaily => 'Diaria';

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
  String get categoriesSummaryCount => 'Entradas';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Prom.';

  @override
  String get categoriesNewEntry => 'Nueva entrada';

  @override
  String get categoriesEditEntry => 'Editar entrada';

  @override
  String get categoriesPickDate => 'Elegir fecha';

  @override
  String get categoriesCompleted => 'Completada';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Fuente';

  @override
  String get categoriesDeleteConfirmTitle => '¿Eliminar categoría?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Se eliminarán todas las entradas de esta categoría.';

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
  String get onboardingInitialize => 'Inicializar LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'El protagonista';

  @override
  String get onboardingStepActorSubtitle =>
      'Tus datos biométricos son la base de cada métrica que calcula LifeOS.';

  @override
  String get onboardingGenderLabel => 'GÉNERO';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderFemale => 'Femenino';

  @override
  String get onboardingAgeLabel => 'Edad';

  @override
  String get onboardingUnitYears => 'años';

  @override
  String get onboardingHeightLabel => 'Estatura';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'pies';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'El motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Enfermedades activas, medicamentos y suplementos: se usan para que los consejos de IA sean seguros y personalizados.';

  @override
  String get onboardingConditionsLabel => 'Enfermedades';

  @override
  String get onboardingConditionsHint => 'p. ej., asma, hipertensión';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos activos';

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
  String get onboardingSupplementFreqPlaceholder =>
      'Frecuencia (p. ej., diaria)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'p. ej., cacahuates, penicilina';

  @override
  String get onboardingStepMotionTitle => 'El movimiento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Define tu nivel de actividad base y los días en que entrenas habitualmente.';

  @override
  String get onboardingActivityLevelLabel => 'NIVEL DE ACTIVIDAD';

  @override
  String get onboardingActivitySedentary => 'Sedentario';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabajo de escritorio, mayormente sentado.';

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
  String get onboardingActivityVeryDesc => '6 o más sesiones intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Sumamente activo';

  @override
  String get onboardingActivitySuperDesc => 'Deportista / trabajo físico.';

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
  String get onboardingStepRechargeTitle => 'La recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Dormir bien es la base de todas las demás métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duración de sueño objetivo';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORARIO';

  @override
  String get onboardingBedtimeLabel => 'Hora de acostarse';

  @override
  String get onboardingWakeUpLabel => 'Despertar';

  @override
  String get onboardingStepNorthStarTitle => 'La estrella guía';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Elige tu rumbo. Calcularemos el resto.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sostenido que conserva la masa magra.';

  @override
  String get onboardingGoalMaintain => 'Mantener';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estable, con enfoque en el rendimiento y la recuperación.';

  @override
  String get onboardingGoalGain => 'Ganar';

  @override
  String get onboardingGoalGainDesc =>
      'Superávit orientado a la hipertrofia muscular.';

  @override
  String get onboardingDailyFuelLabel => 'TU ENERGÍA DIARIA';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'TMB';

  @override
  String get onboardingTdeeLabel => 'GETD';

  @override
  String get onboardingProteinLabel => 'PROTEÍNAS';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Establece una nueva contraseña';

  @override
  String get resetPasswordBody =>
      'Ingresa una nueva contraseña para tu cuenta.';

  @override
  String get resetPasswordSubmit => 'Actualizar contraseña';

  @override
  String get resetPasswordSuccess => 'Tu contraseña se actualizó.';

  @override
  String get resetPasswordFailed =>
      'No se pudo actualizar la contraseña. Inténtalo de nuevo.';

  @override
  String get authErrorOffline =>
      'Estás sin conexión. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get authErrorRateLimited =>
      'Demasiados intentos en poco tiempo. Para proteger las cuentas pausamos los nuevos intentos unos minutos. Revisa la dirección y la contraseña y vuelve a intentarlo; un correo solicitado puede tardar hasta una hora.';

  @override
  String get authErrorRateLimitedMail =>
      'Se pidieron demasiados correos en poco tiempo. Para proteger las cuentas pausamos las nuevas solicitudes un rato. Revisa tu bandeja de entrada y la carpeta de spam; podrás pedir un correo nuevo más tarde, como mucho en una hora.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirma tu correo antes de iniciar sesión.';

  @override
  String get authErrorRecoveryExpired =>
      'Este enlace de restablecimiento venció o ya se usó. Solicita uno nuevo.';

  @override
  String get authErrorSessionExpired =>
      'Tu sesión venció. Inicia sesión de nuevo.';

  @override
  String get authErrorSessionEnded =>
      'Se cerró tu sesión. Tus registros siguen en este teléfono. Inicia sesión en la misma cuenta para verlos.';

  @override
  String get authErrorSessionChanged =>
      'Tu sesión cambió. Abre un nuevo enlace de restablecimiento para continuar.';

  @override
  String get authErrorUnavailable =>
      'No pudimos completar esta solicitud. Inténtalo de nuevo.';

  @override
  String get authErrorCaptchaFailed =>
      'No se superó la verificación de seguridad. Inténtalo de nuevo.';

  @override
  String get authCaptchaLabel => 'Verificación de seguridad';

  @override
  String get authCheckEmailTitle => 'Revisa tu correo';

  @override
  String authCheckEmailBody(Object email) {
    return 'Si $email puede usarse para una cuenta nueva, te llegará un enlace de confirmación. Ábrelo para terminar de configurar tu cuenta. ¿Ya tienes una cuenta con esta dirección? Inicia sesión o restablece tu contraseña.';
  }

  @override
  String get authCheckEmailResend => 'Reenviar correo';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Si esta dirección puede recibir un enlace, ya va en camino.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Primero confirma $email: abre el enlace del correo que te enviamos. Si no llegó o ya caducó, pide uno nuevo abajo.';
  }

  @override
  String get authCheckEmailChange => 'Usar otra dirección';

  @override
  String get authLinkWorking => 'Abriendo tu enlace…';

  @override
  String get authLinkSwitchTitle => '¿Cambiar de cuenta?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Tu sesión está abierta con $email. Este enlace abre la cuenta a la que se envió y cierra tu sesión en este teléfono. Ábrelo solo si pediste este correo.';
  }

  @override
  String get authLinkSwitchConfirm => 'Abrir el enlace';

  @override
  String get authLinkConfirmedTitle => 'Correo confirmado';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Iniciaste sesión con $email.';
  }

  @override
  String get authLinkFailedTitle => 'Este enlace no funcionó';

  @override
  String get authLinkExpired =>
      'Venció o ya se usó. Si tu correo ya está confirmado, solo inicia sesión. Si no, envíate un correo nuevo.';

  @override
  String get authLinkDamaged =>
      'Está incompleto, dañado o no es de LifeOS. Ábrelo directamente desde nuestro correo o envíate uno nuevo.';

  @override
  String get authLinkSendConfirmation =>
      'Enviar un nuevo correo de confirmación';

  @override
  String get authLinkSendReset => 'Enviar un nuevo correo de restablecimiento';

  @override
  String authLinkSent(Object email) {
    return 'Si hay una cuenta pendiente para $email, un correo nuevo va en camino.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'El inicio de sesión con cuenta no está disponible en esta versión. Tus datos permanecen en este teléfono.';

  @override
  String get onb2HeroTitle => 'Una IA que ve toda tu vida.';

  @override
  String get onb2HeroTitleNoAi => 'Toda tu vida, en un solo lugar.';

  @override
  String get onb2HeroQuote =>
      'Registro local. Las entradas manuales funcionan sin conexión.';

  @override
  String get onb2Proof1T => 'Registros locales';

  @override
  String get onb2Proof1D =>
      'Guarda tus registros diarios en el dispositivo. La sincronización en la nube es opcional.';

  @override
  String get onb2Proof2T => 'Sin cuenta';

  @override
  String get onb2Proof2D => 'Sin correo. Uso completo desde el primer momento.';

  @override
  String get onb2Proof3T => 'IA con tu autorización';

  @override
  String get onb2Proof3D =>
      'Cuando haya IA en línea disponible, revisa el texto exacto y el proveedor indicado antes de enviarlo.';

  @override
  String get onb2Disclaimer =>
      'LifeOS no es una app médica: no diagnostica ni trata. Los patrones mostrados son correlaciones, no causalidad.';

  @override
  String get onb2DisclaimerAck => 'Entendido';

  @override
  String get onb2Start => 'Comenzar';

  @override
  String get onboardingPhoneEnough =>
      'No necesitas reloj inteligente: LifeOS funciona por completo con los datos de tu teléfono y lo que registres manualmente.';

  @override
  String get onboardingAhaExampleTag => 'ANÁLISIS DE EJEMPLO';

  @override
  String get onboardingAhaExampleInsight =>
      'En las semanas en que duermes menos de 6 horas, tus gastos aumentan un 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS busca relaciones en los datos que eliges registrar. Este es un ejemplo ilustrativo, no una predicción; encontrar un patrón requiere suficientes datos coincidentes y no está garantizado.';

  @override
  String get onb2IntentTitle => '¿Qué es lo que más quieres mejorar ahora?';

  @override
  String get onb2IntentSub =>
      'Elige una opción: tu gemelo comienza aquí. Siempre puedes cambiarla después.';

  @override
  String get onb2IntentSleep => 'Dormir mejor';

  @override
  String get onb2IntentSleepD => 'Ritmo y descanso';

  @override
  String get onb2IntentEnergy => 'Más energía';

  @override
  String get onb2IntentEnergyD => 'Movimiento y nutrición';

  @override
  String get onb2IntentMoney => 'Control del dinero';

  @override
  String get onb2IntentMoneyD => 'Presupuesto y ahorro';

  @override
  String get onb2IntentFocus => 'Concentración y aprendizaje';

  @override
  String get onb2IntentFocusD => 'Trabajo profundo';

  @override
  String get onb2IntentHabit => 'Constancia en los hábitos';

  @override
  String get onb2IntentHabitD => 'Rutina y racha';

  @override
  String get onb2IntentBalance => 'Equilibrio general';

  @override
  String get onb2IntentBalanceD => 'Un poco de todo';

  @override
  String get onb2SkipForNow => 'Omitir por ahora';

  @override
  String get onb2Continue => 'Continuar';

  @override
  String get onb2ContextTitle => 'Unas preguntas sencillas.';

  @override
  String get onb2ContextSub =>
      'Los temas más delicados (medicamentos, datos biométricos) vendrán después, cuando uses esa función por primera vez.';

  @override
  String get onb2BedtimeQ => '¿A qué hora sueles acostarte?';

  @override
  String get onb2BedBefore22 => 'Antes de las 22:00';

  @override
  String get onb2BedAfter01 => 'Después de la 01:00';

  @override
  String get onb2WakeQ => '¿A qué hora quieres despertar?';

  @override
  String get onb2WakeVariable => 'varía';

  @override
  String get onb2SleepTargetLabel => 'Sueño objetivo';

  @override
  String get onb2SkipStep => 'Omitir';

  @override
  String get onb2TwinForming => 'Tu gemelo se está formando.';

  @override
  String get onb2TwinFormingSub =>
      'Creando un comienzo real a partir de tus elecciones.';

  @override
  String get onb2SeedRoutineSub => '3 pasos · diario';

  @override
  String get onb2SeedTrackingT => 'El seguimiento está listo';

  @override
  String get onb2SeedTrackingD => 'Ingreso rápido y registros manuales';

  @override
  String get onb2SeedInsightT => 'Meta del primer análisis';

  @override
  String get onb2SeedInsightD => 'Tu primer patrón con 14 días de datos';

  @override
  String get onb2Ready => 'Listo';

  @override
  String get onb2RoutineSleep => 'Desaceleración nocturna';

  @override
  String get onb2RoutineEnergy => 'Rutina de energía matutina';

  @override
  String get onb2RoutineMoney => 'Registro nocturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloque de concentración profunda';

  @override
  String get onb2RoutineHabit => 'Rutina de anclaje diario';

  @override
  String get onb2RoutineBalance => 'Rutina nocturna de equilibrio';

  @override
  String get onb2FirstTouchTitle => 'Un toque para hoy.';

  @override
  String get onb2FirstTouchSub =>
      'Registra tu agua: aquí empieza a aprender tu gemelo.';

  @override
  String get onb2WaterCup => 'Un vaso de agua';

  @override
  String get onb2WaterHint => 'Completa a medida que bebas · meta de 2.5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'La cantidad seleccionada se guarda cuando tocas Continuar.';

  @override
  String get onb2WaterRecorded =>
      'Esta cantidad ya se registró. Continuar no la agregará de nuevo.';

  @override
  String get onb2DoLater => 'Lo haré después';

  @override
  String get onb2NotifTitle =>
      '¿Quieres un recordatorio para tu rutina de la noche?';

  @override
  String get onb2NotifSub =>
      'Con la voz de tu mentor, como máximo 1 al día. Desactívalo cuando quieras.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Sin mensajes de más. Un recordatorio amable, solo a la hora de tu rutina.';

  @override
  String get privacyHookPermissionMicro =>
      'Los recordatorios se programan en tu dispositivo: ningún dato relacionado sale de él.';

  @override
  String get onb2NotifDecline => 'Ahora no';

  @override
  String get onb2NotifAccept => 'Recordármelo';

  @override
  String get onb2PaywallTitle => '¿Una app para las tres áreas?';

  @override
  String get onb2PaywallSub =>
      'Salud, dinero y aprendizaje en un solo lugar. Empieza con Gratis y explora las opciones Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · ingreso rápido · resumen semanal · 5 rutinas activas';

  @override
  String get onb2ProFeatures =>
      'Más rutinas · IA en línea opcional cuando esté disponible, con autorización del texto por solicitud · patrones entre áreas · resúmenes mensuales';

  @override
  String get onb2ProFeaturesNoAi =>
      'Más rutinas · patrones entre áreas · resúmenes mensuales';

  @override
  String get onb2ContinueFree => 'Continuar con Gratis';

  @override
  String get onb2TryPro => 'Explorar Premium';

  @override
  String get todayNowKickerRoutine => 'AHORA · RUTINA';

  @override
  String get todayNowKickerBreak => 'AHORA · RESPIRA';

  @override
  String get todayNowKickerEvening => 'AHORA · FIN DEL DÍA';

  @override
  String get todayNowMoodSub => 'revisión de mediodía · 10 segundos';

  @override
  String get todayNowEveningTitle => 'Cuenta tu día en 5 minutos.';

  @override
  String get todayNowEveningSub => 'Z-Report · voz o texto';

  @override
  String get todayNowStartZ => 'Iniciar Z-Report';

  @override
  String get todayNowTomorrow => 'Mañana';

  @override
  String get todayNowComplete => 'Completar';

  @override
  String get todayNowSnooze => 'Después';

  @override
  String get todayNowAllDone => 'Por hoy ya terminaste: solo observa el pulso.';

  @override
  String get todayNowTodayTag => 'hoy';

  @override
  String get todaySectionPulse => 'Pulso por área';

  @override
  String get todayArchiveRow => 'Archivo: días anteriores';

  @override
  String get pw2Hero => 'Salud, dinero y aprendizaje: un gemelo.';

  @override
  String get pw2HeroSub =>
      'El nivel gratuito sigue disponible. Premium agrega funciones de análisis y conexión.';

  @override
  String get pw2TableTitle => 'Comparación transparente';

  @override
  String get pw2RowDomains => 'Seguimiento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Ingreso rápido';

  @override
  String get pw2RowWeekly => 'Resumen semanal';

  @override
  String get pw2RowRoutines => 'Rutinas activas';

  @override
  String get pw2RowTrackers => 'Mediciones personalizadas';

  @override
  String get pw2RowAiJournal =>
      'Análisis opcional del diario con IA en línea, cuando esté disponible';

  @override
  String get pw2RowCross => 'Correlaciones entre áreas';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Resumen mensual';

  @override
  String get pw2RowVoiceZ => 'Z-Report por voz';

  @override
  String get pw2RowAnalytics => 'Análisis avanzados';

  @override
  String get pw2RowExport => 'Exportación de datos';

  @override
  String get pw2TrialTitle => 'Prueba de 14 días: qué ocurre y cuándo';

  @override
  String get pw2TrialNoSurprise => 'Sin sorpresas. Fechas claras.';

  @override
  String get pw2TrialN1T => 'Hoy · acceso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · todas las funciones Pro';
  }

  @override
  String get pw2TrialN2T => 'Día 12 · aún gratis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · quedan 2 días: cancela cuando quieras en la tienda';
  }

  @override
  String get pw2TrialN3T => 'Día 14 · comienza el cobro';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · la tienda cobra a menos que canceles';
  }

  @override
  String get pw2TrialCta => 'Probar 14 días gratis';

  @override
  String get pw2OfferConfirmationNote =>
      'Antes de confirmar, la tienda muestra el precio, las condiciones de cobro y cualquier oferta disponible para ti.';

  @override
  String get pw2GoPro => 'Obtener Premium';

  @override
  String get pw2AlreadyPremium => 'Ya tienes Premium';

  @override
  String get pw2CheckingAccount => 'Comprobando las compras de esta cuenta…';

  @override
  String get pw2CheckFailed =>
      'No se pudieron comprobar las compras de esta cuenta, así que un derecho que tengas puede no aparecer aquí todavía. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get restoreRefusedOtherAccount =>
      'Esta compra pertenece a otra cuenta de LifeOS. Inicia sesión en esa cuenta para usarla.';

  @override
  String get restoreRefusedSignIn =>
      'Inicia sesión en tu cuenta de LifeOS y vuelve a restaurar.';

  @override
  String get restoreRefusedNotConfirmed =>
      'La tienda no confirmó una compra activa para esta cuenta.';

  @override
  String get restoreRefusedUnreachable =>
      'No pudimos verificar la compra en este momento. Nada cambió. Inténtalo más tarde.';

  @override
  String get onb2PlusActive => 'Tu plan Plus está activo';

  @override
  String get paywallPlusTitle => 'Tienes el plan Plus. Incluye:';

  @override
  String get paywallPlusOther =>
      'Las demás funciones son parte de Premium. Para cambiar, cancela Plus en tu tienda. Cuando termine, podrás iniciar Premium aquí.';

  @override
  String get paywallManageSubscription => 'Administrar suscripción';

  @override
  String get pw2GoPlus => 'Obtener Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mes · renovación automática · cancela cuando quieras';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/año · renovación automática · cancela cuando quieras';
  }

  @override
  String get pw2PeriodMonthly => 'Mensual';

  @override
  String get pw2PeriodYearly => 'Anual';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Ahorra $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'La prueba gratuita se aplica a los planes mensuales: el plan anual comienza de inmediato.';

  @override
  String get pw2NoTrialNote =>
      'Este producto no tiene prueba, pero Gratis siempre es completo y sin límites. Pruébalo primero si quieres.';

  @override
  String get pw2StoreFailMsg =>
      'No se pudo acceder a la tienda. Los precios no se cargaron: revisa tu conexión.';

  @override
  String get pw2CtaWaitsPrice => 'se activa cuando se carga el precio';

  @override
  String get pw2FreeWorks =>
      'Gratis siempre funciona por completo, para siempre, incluso si no cargan los precios.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Tu plan no activa la sincronización en la nube. Las conexiones opcionales se administran por separado en la configuración.';

  @override
  String get paywallFreeTierPromise =>
      'El nivel gratuito nunca desaparecerá de repente: lo que hoy es gratis seguirá siéndolo.';

  @override
  String get twinStateEmpty =>
      'Apenas nos estamos conociendo. Mejoraré a medida que me des información.';

  @override
  String get twinStateSparse => 'Estoy tomando forma: unos días más.';

  @override
  String get twinStateRich => 'Ya te conozco bien. ¿Quieres preguntarme algo?';

  @override
  String get twinStateDormant =>
      'Estoy aquí, te espero. Vuelve cuando estés listo.';

  @override
  String get twinLabel => 'TU GEMELO';

  @override
  String get healthConnectTitle => 'Conecta tus datos de salud';

  @override
  String healthConnectBody(String source) {
    return 'Lee de $source los datos de pasos, sueño y entrenamientos que autorices. Tú controlas el acceso en la configuración de salud del dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Solicitud de acceso completada';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Administra el acceso de lectura en Apple Health. LifeOS no puede comprobar qué tipos de datos autorizaste.';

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
      'Se necesita permiso: activa el acceso a salud en Configuración.';

  @override
  String get healthPhoneEnough =>
      '¿No tienes un reloj u otro dispositivo de seguimiento? LifeOS funciona por completo con tu teléfono.';

  @override
  String get privacyHook2 =>
      'Lleva un seguimiento de salud, hábitos y rutinas en un solo lugar. El acceso a salud y la sincronización en la nube son opcionales; las funciones disponibles dependen del dispositivo y los permisos.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Completado automáticamente con tus datos de salud';

  @override
  String get healthCoachEmpty =>
      'Tu entrenador comenzará a hablar aquí a medida que registres datos.';

  @override
  String get healthReadinessEmptyHint =>
      'Conecta Apple Health o agrega un registro: tu puntuación de preparación y las métricas se forman aquí con tus datos reales.';

  @override
  String get healthEmptyToday =>
      'No hay registros de hoy. Aparecerán aquí a medida que los agregues.';

  @override
  String get healthEmptyWorkout => 'Aún no hay entrenamientos registrados.';

  @override
  String get healthEmptyNutrition => 'Aún no hay comidas registradas.';

  @override
  String get healthEmptySleep => 'Aún no hay sueño registrado.';

  @override
  String get healthEmptyMedication =>
      'Aún no hay medicamentos ni suplementos registrados.';

  @override
  String get healthEmptyBloodwork =>
      'Aún no hay análisis de sangre registrados.';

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
    return '${hours}h ${minutes}m de sueño';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Registrar un entrenamiento';

  @override
  String get healthHubWorkoutLogSub =>
      'Sesión de fuerza o cardio con duración y calorías';

  @override
  String get healthHubNutritionLogTitle => 'Registrar una comida';

  @override
  String get healthHubNutritionLogSub =>
      'Comida con calorías y macros: no se estima nada';

  @override
  String get healthEmptyMeasurementHistory =>
      'Aún no hay mediciones registradas.';

  @override
  String get healthEmptyLogCta => 'Agregar registro';

  @override
  String get chronicTitle => 'Seguimiento crónico';

  @override
  String get chronicIntro =>
      'Para quienes registran medicamentos, mediciones o análisis de sangre con frecuencia: todo en un lugar.';

  @override
  String chronicMedsCount(String count) {
    return 'Medicamentos activos: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Aún no hay medicamentos activos. Toca para agregar uno.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Última medición: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Aún no hay mediciones registradas. Toca para agregar una.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count paneles registrados · último: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Aún no hay análisis de sangre registrados. Toca para agregar tu primer panel.';

  @override
  String get healthChronicRowTitle => 'Seguimiento crónico';

  @override
  String get healthChronicRowSub =>
      'Registra tus medicamentos, mediciones y análisis de sangre en un solo lugar';

  @override
  String get educationMentorEmpty =>
      'Tu mentor comenzará a hablar aquí a medida que registres tus estudios.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Tu total semanal y el desglose diario se forman aquí a medida que registras tiempo de estudio.';

  @override
  String get educationEmptyToday => 'No hay estudio registrado hoy.';

  @override
  String get educationEmptyCourses => 'Aún no agregaste ningún curso.';

  @override
  String get educationEmptyBooks => 'Aún no agregaste ningún libro.';

  @override
  String get educationEmptyPomodoro => 'Aún no hay sesiones Pomodoro.';

  @override
  String get educationEmptyPlan => 'Aún no hay plan semanal.';

  @override
  String get educationEmptyReview =>
      'La revisión necesita al menos unos días de datos de estudio.';

  @override
  String get educationEmptyAddCta => 'Agregar tarea / plantilla';

  @override
  String get miscVehicleEmpty =>
      'Aún no agregaste un vehículo. Agrega uno para registrar combustible, servicios y costos en un lugar.';

  @override
  String get miscVehicleEmptyCta => 'Agregar vehículo';

  @override
  String get healthBloodworkEmpty =>
      'Aún no agregaste análisis de sangre. Al ingresar resultados de paneles, aparecerán aquí tus marcadores, rangos de referencia y tendencias.';

  @override
  String get healthVitalsEmptyMessage =>
      'Tus signos vitales aparecerán aquí al conectar Apple Health o Health Connect, o a medida que registres datos.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Aún no hay medidas corporales. Cuando registres la primera, aparecerán aquí las tendencias de peso, cintura, grasa corporal y músculo.';

  @override
  String get weeklyEssenceEmpty =>
      'Aún no hay suficientes datos para el resumen semanal. Al registrar ánimo, concentración y hábitos, aparecerá aquí la esencia de la semana.';

  @override
  String get weeklyReflectionEmpty =>
      'Aún no hay reflexión. Cuando acumules suficientes entradas del diario, aparecerá aquí un resumen semanal.';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Colación';

  @override
  String get mealPreWorkout => 'Antes de entrenar';

  @override
  String get mealPostWorkout => 'Después de entrenar';

  @override
  String get healthLogWorkoutTitle => 'Registrar entrenamiento';

  @override
  String get healthLogCardioTitle => 'Registrar cardio';

  @override
  String get healthLogMealTitle => 'Registrar comida';

  @override
  String get healthLogVitalTitle => 'Registrar medición';

  @override
  String get healthLogSheetSubtitle =>
      'Solo se guarda lo que ingresas: no se estima nada.';

  @override
  String get healthFieldName => 'Nombre (opcional)';

  @override
  String get healthFieldDurationMin => 'Duración (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calorías (kcal)';

  @override
  String get healthFieldActivityName => 'Actividad';

  @override
  String get healthFieldDistanceKm => 'Distancia (km, opcional)';

  @override
  String get healthFieldProteinG => 'Proteínas (g)';

  @override
  String get healthFieldCarbsG => 'Carbohidratos (g)';

  @override
  String get healthFieldFatG => 'Grasas (g)';

  @override
  String get healthFieldValue => 'Valor';

  @override
  String get healthLogSave => 'Guardar';

  @override
  String get healthLogPositiveNumber => 'Ingresa un número mayor que 0';

  @override
  String get healthLogSavedSnack => 'Guardado';

  @override
  String get healthLogFailedSnack =>
      'No se pudo guardar: no se escribió nada. Inténtalo de nuevo.';

  @override
  String get commonNotSavedSnack =>
      'No se pudo aplicar: nada cambió. Inténtalo de nuevo.';

  @override
  String get healthVitalRestingHr => 'Frecuencia cardíaca en reposo';

  @override
  String get healthVitalSystolic => 'Sistólica';

  @override
  String get healthVitalDiastolic => 'Diastólica';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Movilidad';

  @override
  String get healthTrainingTypeOther => 'Otra';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sesiones · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Todas las mediciones';

  @override
  String healthBodyCompLatest(String date) {
    return 'Más reciente: $date';
  }

  @override
  String get healthStatWaist => 'Cintura';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas',
      one: '1 comida',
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
  String get weeklyNextWeek => 'Semana siguiente';

  @override
  String get weeklyMetricSleep => 'Sueño promedio';

  @override
  String get weeklyMetricWater => 'Agua';

  @override
  String get weeklyMetricFocus => 'Tiempo de concentración';

  @override
  String get monthlySummarySection => 'RESUMEN DEL MES';

  @override
  String get weeklyMetricHabits => 'Hábitos';

  @override
  String weeklyValueCompletions(int count) {
    return '$count veces completadas';
  }

  @override
  String get weeklyMetricRoutines => 'Cumplimiento de rutinas';

  @override
  String get weeklyMetricAlignment => 'Alineación';

  @override
  String get weeklyMetricJournal => 'Entradas del diario';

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
    return 'De las notas entre $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'El simulador de libertad usa tus datos reales de patrimonio neto y ahorro. Agrega tus activos y ahorros mensuales en Finanzas para ver aquí cuándo alcanzarías la libertad financiera.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Aún no hay hitos. Edita este proyecto para agregar tus metas.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Aún no hay recursos. Agrega presupuesto, tiempo u otros recursos para este proyecto.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Fecha límite: $date';
  }

  @override
  String get alignSuggestPushTask => 'Avanza una tarea crítica.';

  @override
  String get alignSuggestFixPhysical => 'Ajusta tu rutina física.';

  @override
  String get alignSuggestControlSpending => 'Controla tus gastos.';

  @override
  String get alignSuggestLogGoals =>
      'Registra algo para tus metas a largo plazo.';

  @override
  String get alignSuggestImproveSleep => 'Mejora la calidad de tu sueño.';

  @override
  String get alignSuggestSolidDiscipline => 'Buena disciplina hoy.';

  @override
  String get alignSuggestStartLogging =>
      'Registra algo hoy: tu puntuación parte de lo que realmente registras.';

  @override
  String get alignNoDataYet => 'aún no hay datos';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1: fuera de rumbo · 10: totalmente alineado · hoy $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hipertensión';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Enfermedad cardíaca';

  @override
  String get profileChronicThyroid => 'Tiroides';

  @override
  String get profileChronicOther => 'Otra';

  @override
  String get profileFieldSelectPlaceholder => 'Seleccionar...';

  @override
  String get backupTitle => 'Copia de seguridad y restauración';

  @override
  String get backupLoadingTitle => 'Cargando';

  @override
  String get backupLoadingMessage => 'Preparando herramientas de respaldo...';

  @override
  String get backupToolsUnavailable =>
      'Herramientas de respaldo no disponibles';

  @override
  String get backupSectionBackup => 'Copia de seguridad';

  @override
  String get backupPartialScopeNotice =>
      'Solo incluye categorías, entradas y planes de medición, entradas del diario y registros de eliminación. No incluye las bases de datos de los módulos ni otros datos de la app. No es una copia de seguridad completa de LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'El archivo JSON exportado no está cifrado. Se guarda dentro de LifeOS en este dispositivo; esta pantalla no comparte archivos ni los transfiere a iCloud o Google Drive. Desinstalar la app o perder el dispositivo puede eliminar esta copia.';

  @override
  String get backupExportToFile => 'Exportar copia de seguridad a archivo';

  @override
  String backupExportedTo(String path) {
    return 'Exportado a $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Última exportación: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exportado el: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreMode => 'Modo de restauración';

  @override
  String get backupModeReplace => 'Reemplazar';

  @override
  String get backupFilePickerUnsupported =>
      'La selección de archivos aún no es compatible';

  @override
  String get backupChooseFile => 'Elegir archivo de respaldo';

  @override
  String get backupPasteFilePath => 'Pegar ruta del archivo';

  @override
  String get backupLoadPreview => 'Cargar vista previa';

  @override
  String get backupReplaceWarning =>
      'Reemplazar sobrescribirá los datos locales.';

  @override
  String get backupRestoreButton => 'Restaurar copia de seguridad';

  @override
  String get backupPreviewTitle => 'Vista previa';

  @override
  String backupPreviewSchema(String version) {
    return 'Esquema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exportado el: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categorías: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entradas: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planes: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Entradas del diario: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Elementos inválidos omitidos: $count';
  }

  @override
  String get backupRestoreDialogTitle => '¿Restaurar copia de seguridad?';

  @override
  String get backupRestoreDialogBody =>
      'Esto reemplazará los datos locales. Asegúrate de tener una copia de seguridad segura.';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreConfirm => 'Restaurar';

  @override
  String get backupRestoreCompleted => 'Restauración completada';

  @override
  String get privacyTitle => 'Privacidad y datos';

  @override
  String get privacyYourDataTitle => 'Tus datos';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS guarda tus datos principalmente en tu dispositivo.';

  @override
  String get privacyYourDataBody2 =>
      'Las entradas, categorías, planes y notas se guardan localmente en el almacenamiento de la app.';

  @override
  String get privacyYourDataBody3 =>
      'La sincronización opcional, la IA en línea, las fuentes externas y los reportes de fallos pueden enviar datos a sus proveedores según sus propias opciones o autorizaciones.';

  @override
  String get privacySyncTitle => 'Sincronización (opcional)';

  @override
  String get privacySyncBody1 =>
      'Si activas la sincronización en la nube con una cuenta iniciada, las mediciones y entradas compatibles se copian a esa cuenta.';

  @override
  String get privacySyncBody2 =>
      'La sincronización no es una copia de seguridad completa. Las actualizaciones o eliminaciones pueden reemplazar registros entre dispositivos.';

  @override
  String get privacySyncBody3 =>
      'Puedes usar LifeOS sin activar la sincronización.';

  @override
  String get privacyBackupTitle => 'Copia de seguridad y exportación';

  @override
  String get privacyBackupBody1 =>
      'Las herramientas de respaldo exportan los datos compatibles que se muestran en la pantalla de respaldo.';

  @override
  String get privacyBackupBody2 =>
      'La pantalla de respaldo muestra su alcance y la ubicación del archivo guardado. Los archivos exportados son independientes de la sincronización en la nube.';

  @override
  String get privacyBackupBody3 =>
      'Los archivos exportados pueden contener información sensible.';

  @override
  String get privacyLogsTitle => 'Registros y diagnóstico';

  @override
  String get privacyLogsBody1 =>
      'LifeOS conserva registros técnicos en tu dispositivo para ayudar a diagnosticar problemas.';

  @override
  String get privacyLogsBody2 =>
      'El detalle de los registros locales y el envío de reportes de fallos son opciones independientes.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Registros de diagnóstico';

  @override
  String get privacyVerbosityQuiet => 'Reducidos';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Detallados';

  @override
  String get privacyVerbosityHelp =>
      'Los registros reducidos solo incluyen advertencias y errores. Los detallados agregan información para soporte.';

  @override
  String get privacyCrashReportsTitle => 'Reportes de fallos';

  @override
  String get privacyCrashReportsBody =>
      'Los reportes de fallos están desactivados hasta que los habilites expresamente. Los campos de usuario y correo se eliminan antes del envío; puede permanecer contexto técnico del error. Puedes volver a desactivarlos.';

  @override
  String get privacyCrashReportsToggle =>
      'Enviar reportes opcionales de fallos';

  @override
  String get privacyControlTitle => 'Tu control';

  @override
  String get privacyControlBody1 => 'Elimina o archiva datos cuando quieras';

  @override
  String get privacyControlBody2 => 'Exporta o restaura tus datos';

  @override
  String get privacyControlBody3 => 'Desactiva la sincronización';

  @override
  String get privacyControlBody4 => 'Borra los registros';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get privacyPolicyButton => 'Ver política de privacidad';

  @override
  String get healthConnectAppleHealthDescription =>
      'Conecta Apple Health para sincronizar datos automáticamente';

  @override
  String get healthConnectHealthConnectDescription =>
      'Conecta Google Health Connect para sincronizar datos automáticamente';

  @override
  String healthConnectLastSync(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Permisos de datos';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permiso denegado para $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Resolución de conflictos de datos';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Cuando existen datos manuales y automáticos para una misma métrica:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferir automáticos (predeterminado)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Usa datos del dispositivo de seguimiento/API. Conserva los registros manuales como referencia.';

  @override
  String get healthConnectPreferManualLabel => 'Preferir manuales';

  @override
  String get healthConnectPreferManualDescription =>
      'Los registros manuales tienen prioridad sobre los automáticos cuando existen ambos.';

  @override
  String get healthConnectMetricSteps => 'Pasos';

  @override
  String get healthConnectMetricWorkouts => 'Entrenamientos';

  @override
  String get healthConnectMetricActiveMinutes => 'Minutos activos';

  @override
  String get healthConnectMetricSleepDuration => 'Duración del sueño';

  @override
  String get healthConnectMetricSleepStages => 'Etapas del sueño';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Frecuencia cardíaca en reposo';

  @override
  String get healthConnectMetricHrv => 'VFC (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Presión arterial';

  @override
  String get quickAddTitle => 'Ingreso rápido';

  @override
  String quickAddDateLabel(String date) {
    return 'Fecha: $date';
  }

  @override
  String get quickAddEmptyTitle => 'No hay categorías fijadas';

  @override
  String get quickAddEmptyMessage =>
      'Fija categorías para usar el ingreso rápido.';

  @override
  String get quickAddAddAllFilled => 'Agregar todos los campos completados';

  @override
  String get quickAddNothingToAdd => 'No hay nada que agregar';

  @override
  String quickAddAddedEntries(int count) {
    return 'Se agregaron $count entradas';
  }

  @override
  String get quickAddInvalidNumber => 'Número inválido';

  @override
  String get quickAddNoteTooltip => 'Nota';

  @override
  String get quickAddDone => 'Listo';

  @override
  String get quickAddTextLabel => 'Texto';

  @override
  String get quickAddValueLabel => 'Valor';

  @override
  String get quickAddNoteLabel => 'Nota';

  @override
  String quickAddAddedSingle(String title) {
    return 'Agregado: $title';
  }

  @override
  String get quickAddAddButton => 'Agregar';

  @override
  String get quickAddUndo => 'DESHACER';

  @override
  String get quickAddUndone => 'Se deshizo';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Al registrar más estudio, tu mentor comenzará a ofrecer sugerencias personales basadas en estos datos.';

  @override
  String get healthScoreEmptyMessage =>
      'Tu puntuación de preparación se calcula con tus datos reales de salud. Conecta Apple Health o registra sueño, actividad o VFC para verla aquí.';

  @override
  String get healthScoreEmptyCta => 'Conectar datos de salud';

  @override
  String get financeDeleteConfirmTitle => '¿Eliminar?';

  @override
  String get financeDeleteConfirmBody =>
      '¿Seguro que quieres eliminar este elemento? No se puede deshacer.';

  @override
  String get financeDeleteCancel => 'Cancelar';

  @override
  String get financeDeleteConfirm => 'Eliminar';

  @override
  String get healthStressHistoryEmpty => 'Aún no hay registros de estrés';

  @override
  String get healthTrainingEmpty =>
      'Aún no hay programas de entrenamiento. Agrega el primero para empezar.';

  @override
  String get healthTrainingNewProgram => 'Nuevo programa';

  @override
  String get healthTrainingEditProgram => 'Editar programa';

  @override
  String get healthTrainingProgramName => 'Nombre del programa';

  @override
  String get healthTrainingTypeStrength => 'Fuerza';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Estiramiento';

  @override
  String get healthTrainingTypeSport => 'Deporte';

  @override
  String get healthTrainingWeeklyFrequency => 'Frecuencia semanal';

  @override
  String get healthTrainingDurationMin => 'Duración (min)';

  @override
  String get healthTrainingIntensityLow => 'Bajo';

  @override
  String get healthTrainingIntensityModerate => 'Moderado';

  @override
  String get healthTrainingIntensityHigh => 'Alto';

  @override
  String get healthTrainingNotes => 'Notas';

  @override
  String get healthTrainingActive => 'Activo';

  @override
  String get healthTrainingCancel => 'Cancelar';

  @override
  String get healthTrainingSave => 'Guardar';

  @override
  String get healthTrainingUnnamed => 'Sin nombre';

  @override
  String get healthTrainingPerWeekShort => 'veces/semana';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Aún no hay planes de alimentación. Agrega el primero para empezar.';

  @override
  String get healthNutritionAddPlan => 'Agregar plan';

  @override
  String get healthNutritionNewPlan => 'Nuevo plan';

  @override
  String get healthNutritionEditPlan => 'Editar plan';

  @override
  String get healthNutritionPlanName => 'Nombre del plan';

  @override
  String get healthNutritionTypeDaily => 'Diaria';

  @override
  String get healthNutritionTypeWeekly => 'Semanal';

  @override
  String get healthNutritionTargetCalories => 'Calorías objetivo';

  @override
  String get healthNutritionProteinG => 'Proteínas (g)';

  @override
  String get healthNutritionCarbsG => 'Carbohidratos (g)';

  @override
  String get healthNutritionFatsG => 'Grasas (g)';

  @override
  String get healthNutritionMealsPerDay => 'Comidas al día';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count comidas';
  }

  @override
  String get healthNutritionNotes => 'Notas';

  @override
  String get healthNutritionActive => 'Activo';

  @override
  String get healthNutritionCancel => 'Cancelar';

  @override
  String get healthNutritionSave => 'Guardar';

  @override
  String get healthNutritionUnnamed => 'Sin nombre';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Aún no hay medicamentos ni suplementos. Agrega el primero para empezar.';

  @override
  String get healthMedsAddItem => 'Agregar medicamento / suplemento';

  @override
  String get healthMedsNewItem => 'Nuevo elemento';

  @override
  String get healthMedsEditItem => 'Editar elemento';

  @override
  String get healthMedsName => 'Nombre';

  @override
  String get healthMedsTypeMedication => 'Medicación';

  @override
  String get healthMedsTypeSupplement => 'Suplemento';

  @override
  String get healthMedsDose => 'Dosis';

  @override
  String get healthMedsFrequencyDaily => 'Diaria';

  @override
  String get healthMedsFrequencyWeekly => 'Semanal';

  @override
  String get healthMedsNotes => 'Notas';

  @override
  String get healthMedsActive => 'Activo';

  @override
  String get healthMedsCancel => 'Cancelar';

  @override
  String get healthMedsSave => 'Guardar';

  @override
  String get healthMedsUnnamed => 'Sin nombre';

  @override
  String get healthRoutineEmpty =>
      'Aún no hay rutinas. Agrega la primera para empezar.';

  @override
  String get healthRoutineAddRoutine => 'Agregar rutina';

  @override
  String get healthRoutineNewRoutine => 'Nueva rutina';

  @override
  String get healthRoutineEditRoutine => 'Editar rutina';

  @override
  String get healthRoutineName => 'Nombre de la rutina';

  @override
  String get healthRoutineTypeDaily => 'Diaria';

  @override
  String get healthRoutineTypeWeekly => 'Semanal';

  @override
  String get healthRoutineCategoryHealth => 'Salud';

  @override
  String get healthRoutineCategoryMindset => 'Mentalidad';

  @override
  String get healthRoutineCategoryMobility => 'Movilidad';

  @override
  String get healthRoutineCategoryRecovery => 'Recuperación';

  @override
  String get healthRoutineNotes => 'Notas';

  @override
  String get healthRoutineReminder => 'Recordatorio';

  @override
  String get healthRoutineActive => 'Activo';

  @override
  String get healthRoutineCancel => 'Cancelar';

  @override
  String get healthRoutineSave => 'Guardar';

  @override
  String get healthRoutineUnnamed => 'Sin nombre';

  @override
  String get healthRecoveryScreenTitle => 'Centro de recuperación';

  @override
  String get healthRecoveryLogTooltip => 'Registrar datos de sueño';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Puntuación de sueño basada en recomendaciones de AASM. La VFC y la FC en reposo usan tendencias de tu nivel base personal, no umbrales universales.';

  @override
  String get healthRecoveryEmpty =>
      'Aún no hay datos de recuperación. Registra sueño, VFC o frecuencia cardíaca para ver tus análisis de recuperación.';

  @override
  String get healthRecoveryEmptyCta => 'Registrar datos de sueño';

  @override
  String get healthRecoverySleepError => 'Error al cargar los datos de sueño';

  @override
  String get healthRecoverySleepDurationTitle => 'Duración del sueño';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Promedio de 7 días: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Cumple con AASM';

  @override
  String get healthRecoveryBelowAasm => 'Por debajo de AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Deuda de sueño (7 días)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours horas por debajo del objetivo de AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Nivel base de VFC (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Nivel base personal de 21 días. No se aplican umbrales universales.';

  @override
  String get healthRecoveryRhrTitle =>
      'Nivel base de frecuencia cardíaca en reposo';

  @override
  String get healthRecoveryRhrNote =>
      'Una FC en reposo superior a tu nivel base personal puede indicar recuperación incompleta.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'lpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Actual: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Nivel base: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Puntuación de preparación';

  @override
  String get healthStressScreenTitle => 'Estrés y mente';

  @override
  String get healthStressLogTooltip => 'Registrar datos de estrés';

  @override
  String get healthStressPss10Title =>
      'Cuestionario PSS-10 de estrés percibido';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Última puntuación: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Completada: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'El PSS-10 mide el estrés percibido que la persona reporta. No proporciona un diagnóstico ni puntos de corte para las puntuaciones.';

  @override
  String get healthStressDailyLogTitle => 'Registro diario de estrés';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Esta semana: $count registros, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Registro diario rápido (0-10). Se usa cuando PSS-10 no está disponible.';

  @override
  String get healthStressLogToday => 'Registrar el estrés de hoy';

  @override
  String get healthStressBreathworkTitle => 'Respiración y meditación';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sesiones esta semana';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modificador conductual: agrega hasta +5 a la puntuación de estrés (límite)';

  @override
  String get healthStressMoodTitle => 'Ánimo y cognición';

  @override
  String get healthStressMoodEmpty =>
      'No hay registros de ánimo en este período. Registra tu ánimo desde Hoy.';

  @override
  String get healthStressMoodSummaryTitle => 'Resumen del ánimo';

  @override
  String healthStressMoodCount(int count) {
    return '$count registros de ánimo en este período';
  }

  @override
  String get healthStressCorrelationTitle => 'Análisis de correlaciones';

  @override
  String get healthStressCorrelationEmpty =>
      'Las correlaciones entre estrés, sueño y VFC aparecerán aquí cuando haya datos suficientes.';

  @override
  String get healthStressCorrelationNote =>
      'La correlación no implica causalidad. Son únicamente patrones de observación.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Esta puntuación refleja tu estrés percibido durante el último mes. No es un diagnóstico clínico. Si sufres un estrés importante, considera hablar con un profesional de la salud.';

  @override
  String get healthPss10Reference =>
      'Referencia: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nunca';

  @override
  String get healthPss10OptionAlmostNever => 'Casi nunca';

  @override
  String get healthPss10OptionSometimes => 'A veces';

  @override
  String get healthPss10OptionFairlyOften => 'Con bastante frecuencia';

  @override
  String get healthPss10OptionVeryOften => 'Muy a menudo';

  @override
  String get healthPss10Question1 =>
      'En el último mes, ¿con qué frecuencia te has sentido molesto por algo que ocurrió inesperadamente?';

  @override
  String get healthPss10Question2 =>
      'En el último mes, ¿con qué frecuencia has sentido que no podías controlar las cosas importantes de tu vida?';

  @override
  String get healthPss10Question3 =>
      'En el último mes, ¿con qué frecuencia te has sentido nervioso y estresado?';

  @override
  String get healthPss10Question4 =>
      'En el último mes, ¿con qué frecuencia has confiado en tu capacidad para manejar tus problemas personales?';

  @override
  String get healthPss10Question5 =>
      'En el último mes, ¿con qué frecuencia has sentido que las cosas iban como querías?';

  @override
  String get healthPss10Question6 =>
      'En el último mes, ¿con qué frecuencia has sentido que no podías afrontar todo lo que tenías que hacer?';

  @override
  String get healthPss10Question7 =>
      'En el último mes, ¿con qué frecuencia has podido controlar las molestias de tu vida?';

  @override
  String get healthPss10Question8 =>
      'En el último mes, ¿con qué frecuencia has sentido que tenías las cosas bajo control?';

  @override
  String get healthPss10Question9 =>
      'En el último mes, ¿con qué frecuencia te has enojado por cosas que estaban fuera de tu control?';

  @override
  String get healthPss10Question10 =>
      'En el último mes, ¿con qué frecuencia has sentido que las dificultades se acumulaban tanto que no podías superarlas?';

  @override
  String get healthTimelinePreventiveTitle => 'Pruebas preventivas';

  @override
  String get healthTimelineDueOverdue => 'Pendientes / Vencidas';

  @override
  String get healthTimelineUpcoming => 'Próximas';

  @override
  String get healthTimelineHistory => 'Historial';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Recordatorios generales de cuidado de la salud. Consulta a tu profesional de la salud para recibir recomendaciones personalizadas.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matriz de correlaciones';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'El análisis necesita al menos unas semanas de datos';

  @override
  String get healthAnalyticsPerformanceTitle => 'Análisis de rendimiento';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'No se detectaron problemas de rendimiento';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Detección de deficiencias';

  @override
  String get healthAnalyticsNoDeficiencies => 'No se detectaron deficiencias';

  @override
  String get healthAnalyticsInjuryTitle => 'Predicción de lesiones';

  @override
  String get healthAnalyticsLoadError => 'No se pudieron cargar los datos';

  @override
  String get healthFitnessLoadError => 'No se pudieron cargar los datos';

  @override
  String get educationAnalyticsEmpty =>
      'Aún no hay actividad de estudio. Tus análisis aparecerán aquí cuando agregues materias y registres sesiones.';

  @override
  String get educationAnalyticsNoSubjects =>
      'No hay estudio registrado en este rango.';

  @override
  String get educationAnalyticsError => 'No se pudieron cargar los análisis.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'días';

  @override
  String get trackersTitle => 'Mediciones';

  @override
  String get trackersAddTooltip => 'Agregar medición';

  @override
  String get trackersSegmentActive => 'Activo';

  @override
  String get trackersSegmentArchived => 'Archivados';

  @override
  String get trackersEmptyActive => 'Aún no hay mediciones.';

  @override
  String get trackersEmptyArchived => 'No hay mediciones archivadas.';

  @override
  String get trackersMenuEdit => 'Editar';

  @override
  String get trackersMenuPin => 'Fijar';

  @override
  String get trackersMenuUnpin => 'Desfijar';

  @override
  String get trackersMenuMoveUp => 'Subir elemento fijado';

  @override
  String get trackersMenuMoveDown => 'Bajar elemento fijado';

  @override
  String get trackersMenuArchive => 'Archivo';

  @override
  String get trackersMenuUnarchive => 'Desarchivar';

  @override
  String get trackersMaxPinned => 'Máximo 6 elementos fijados';

  @override
  String get trackersInvalidTarget => 'Valor objetivo inválido';

  @override
  String get trackersSheetNewTitle => 'Nueva medición';

  @override
  String get trackersSheetEditTitle => 'Editar medición';

  @override
  String get trackersFieldTitle => 'Título';

  @override
  String get trackersFieldValueType => 'Tipo de valor';

  @override
  String get trackersFieldUnit => 'Unidad (opcional)';

  @override
  String get trackersFieldEnableTarget => 'Activar objetivo';

  @override
  String get trackersFieldTargetValue => 'Valor objetivo';

  @override
  String get trackersFieldTargetDirection => 'Dirección del objetivo';

  @override
  String get trackersFieldAggregation => 'Agregación';

  @override
  String get trackersFieldScaleMin => 'Mínimo de escala';

  @override
  String get trackersFieldScaleMax => 'Máximo de escala';

  @override
  String get trackersFieldIcon => 'Ícono';

  @override
  String get trackersFieldColor => 'Color';

  @override
  String get trackersDirectionAtLeast => 'Al menos';

  @override
  String get trackersDirectionAtMost => 'Como máximo';

  @override
  String get trackersDirectionExact => 'Exacto';

  @override
  String get trackersAggregationSum => 'Suma';

  @override
  String get trackersAggregationAverage => 'Promedio';

  @override
  String get trackersAggregationLast => 'Último';

  @override
  String get trackersButtonCancel => 'Cancelar';

  @override
  String get trackersButtonSave => 'Guardar';

  @override
  String get trackersTypeBoolean => 'Booleana';

  @override
  String get trackersTypeText => 'Texto';

  @override
  String get trackersTypeScale => 'Escala';

  @override
  String get trackersTypeNumeric => 'Numérica';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get trackersIconFitness => 'Condición física';

  @override
  String get trackersIconFood => 'Comida';

  @override
  String get trackersIconMoney => 'Dinero';

  @override
  String get trackersIconRead => 'Leer';

  @override
  String get trackersIconMood => 'Ánimo';

  @override
  String get trackersIconWater => 'Agua';

  @override
  String get trackersIconSleep => 'Sueño';

  @override
  String get trackersIconCheck => 'Marcar';

  @override
  String get trackersIconStar => 'Estrella';

  @override
  String get trackersColorDefault => 'Predeterminado';

  @override
  String get trackersColorBlue => 'Azul';

  @override
  String get trackersColorGreen => 'Verde';

  @override
  String get trackersColorOrange => 'Naranja';

  @override
  String get trackersColorPurple => 'Morado';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Rojo';

  @override
  String get trackersColorTeal => 'Verde azulado';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Entradas eliminadas';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'No hay entradas eliminadas para restaurar.';

  @override
  String get trackerDetailRestoreEntry => 'Restaurar';

  @override
  String get trackerDetailRestoreExplanation =>
      'Restaurar vuelve a agregar el mismo valor, fecha y nota a esta medición.';

  @override
  String get trackerDetailTitle => 'Medición';

  @override
  String get trackerDetailNotFound => 'No se encontró la medición';

  @override
  String get trackerDetailAddEntryTooltip => 'Agregar registro';

  @override
  String get trackerDetailEmptyEntries => 'Aún no hay entradas.';

  @override
  String get trackerDetailMenuEdit => 'Editar';

  @override
  String get trackerDetailMenuDelete => 'Eliminar';

  @override
  String get trackerDetailDeleteDialogTitle => '¿Eliminar entrada?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Esto quitará la entrada de tu medición.';

  @override
  String get trackerDetailButtonCancel => 'Cancelar';

  @override
  String get trackerDetailButtonDelete => 'Eliminar';

  @override
  String get trackerDetailButtonSave => 'Guardar';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Nueva entrada';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Editar entrada';

  @override
  String get trackerDetailPickDate => 'Elegir fecha';

  @override
  String get trackerDetailPickTime => 'Elegir hora';

  @override
  String get trackerDetailEntryDone => 'Listo';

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
  String get trackerDetailValueDone => 'Listo';

  @override
  String get trackerDetailValueNotDone => 'Sin hacer';

  @override
  String get trackerDetailValueText => 'Texto';

  @override
  String get trackerDetailTypeBoolean => 'Booleana';

  @override
  String get trackerDetailTypeText => 'Texto';

  @override
  String get trackerDetailTypeScale => 'Escala';

  @override
  String get trackerDetailTypeNumeric => 'Numérica';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get archiveTitle => 'Centro de archivo';

  @override
  String get archiveActionCancel => 'Cancelar';

  @override
  String get archiveActionSelect => 'Seleccionar';

  @override
  String get archiveSearchLabel => 'Buscar categorías archivadas';

  @override
  String get archiveEmptyTitle => 'No hay categorías archivadas';

  @override
  String get archiveEmptyMessage =>
      'Las categorías archivadas aparecerán aquí.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archivada el $date';
  }

  @override
  String get archiveMenuUnarchive => 'Desarchivar';

  @override
  String get archiveMenuDeletePermanently => 'Eliminar permanentemente';

  @override
  String archiveSelectedCount(int count) {
    return 'Seleccionadas: $count';
  }

  @override
  String get archiveBulkDelete => 'Eliminar';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Desarchivar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '¿Desarchivar “$title”?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      '¿Desarchivar las categorías seleccionadas?';

  @override
  String get archiveDialogCancel => 'Cancelar';

  @override
  String get archiveDialogUnarchive => 'Desarchivar';

  @override
  String get archiveDialogDeletePermanently => 'Eliminar permanentemente';

  @override
  String archiveDeleteOneTitle(String title) {
    return '¿Eliminar “$title” permanentemente?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Esta acción no se puede deshacer. Se eliminarán esta medición, sus entradas y sus planes. La eliminación en la nube requiere conexión y quedará pendiente hasta que se confirme.';

  @override
  String archiveDeleteManyTitle(int count) {
    return '¿Eliminar $count categorías permanentemente?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Esta acción no se puede deshacer. Se eliminarán estas mediciones, sus entradas y sus planes. La eliminación en la nube requiere conexión y quedará pendiente hasta que se confirme.';

  @override
  String get archiveRemotePending =>
      'La eliminación en la nube aún no está confirmada. Conéctate a internet y reinténtalo.';

  @override
  String get archiveDeletedLocally =>
      'Eliminado de este dispositivo. La eliminación en la nube está pendiente.';

  @override
  String get archiveRemoteConfirmed => 'Eliminación en la nube confirmada.';

  @override
  String get archiveSelectionChanged =>
      'El archivo cambió. Revisa tu selección e inténtalo de nuevo.';

  @override
  String get archiveSnackRestored => 'Restaurado';

  @override
  String get archiveSnackDeleted => 'Eliminado permanentemente';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categorías eliminadas permanentemente';
  }

  @override
  String get archiveDateToday => 'hoy';

  @override
  String get archiveDateYesterday => 'ayer';

  @override
  String archiveDateDaysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'el $month/$day/$year';
  }

  @override
  String get exportTitle => 'Exportar';

  @override
  String get exportSectionFormat => 'Formato';

  @override
  String get exportSectionCategory => 'Categoría';

  @override
  String get exportSectionDateRange => 'Rango de fechas';

  @override
  String get exportSectionPreview => 'Vista previa';

  @override
  String get exportAllCategories => 'Todas las categorías';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archivada)';
  }

  @override
  String get exportFieldCategory => 'Categoría';

  @override
  String get exportIncludeArchived => 'Incluir categorías archivadas';

  @override
  String get exportRangeCustom => 'Personalizada';

  @override
  String exportPreviewWillExport(int count) {
    return 'Se exportarán $count entradas';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Elementos inválidos omitidos: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Rango: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Categoría: $label';
  }

  @override
  String get exportButtonExport => 'Exportar a archivo';

  @override
  String get exportButtonExporting => 'Exportando...';

  @override
  String get exportLastPathTitle => 'Ruta de la última exportación';

  @override
  String get exportCopyPath => 'Copiar ruta';

  @override
  String get exportSnackPathCopied => 'Ruta copiada';

  @override
  String get exportErrorTitle => 'Falló la exportación';

  @override
  String get exportSnackFailed => 'Falló la exportación';

  @override
  String get exportSnackDone => 'Exportado';

  @override
  String get searchTitle => 'Buscar';

  @override
  String searchTabEntries(int count) {
    return 'Entradas ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categorías ($count)';
  }

  @override
  String get searchLoadingTitle => 'Cargando';

  @override
  String get searchLoadingMessage => 'Preparando búsqueda…';

  @override
  String get searchTypeToSearchTitle => 'Escribe para buscar';

  @override
  String get searchEntriesHint => 'Busca entradas por nota, valor o categoría.';

  @override
  String get searchCategoriesHint => 'Busca categorías por título.';

  @override
  String get searchNoResultsTitle => 'Sin resultados';

  @override
  String get searchNoResultsMessage => 'Prueba otra búsqueda.';

  @override
  String searchShowingLatest(int count) {
    return 'Se muestran las $count más recientes (afina la búsqueda para ver más)';
  }

  @override
  String get searchFieldLabel => 'Buscar';

  @override
  String get searchFilterAll => 'Todo';

  @override
  String get searchFilterCustom => 'Personalizada';

  @override
  String get searchIncludeArchived => 'Incluir archivadas';

  @override
  String get searchFieldCategory => 'Categoría';

  @override
  String get searchAllCategories => 'Todas las categorías';

  @override
  String get searchCategoryArchived => 'Archivados';

  @override
  String get searchCategoryActive => 'Activo';

  @override
  String get searchErrorTitle => 'No se pudo cargar la búsqueda';

  @override
  String get healthLogsTitle => 'Registros de estado';

  @override
  String get healthLogsLoadingTitle => 'Cargando registros';

  @override
  String get healthLogsLoadingMessage =>
      'Obteniendo registros recientes de estado...';

  @override
  String get healthLogsErrorTitle => 'No se pudieron cargar los registros';

  @override
  String get healthLogsRetry => 'Reintentar';

  @override
  String get healthLogsFilterAll => 'Todo';

  @override
  String get healthLogsFilterError => 'Error';

  @override
  String get healthLogsFilterWarn => 'Advertencia';

  @override
  String get healthLogsFilterInfo => 'Información';

  @override
  String get healthLogsCopy => 'Copiar';

  @override
  String get healthLogsExport => 'Exportar';

  @override
  String get healthLogsClear => 'Borrar';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Se muestran los $count más recientes';
  }

  @override
  String get healthLogsEmptyTitle => 'Aún no hay registros';

  @override
  String get healthLogsEmptyMessage =>
      'Los registros de estado aparecerán aquí.';

  @override
  String get healthLogsEmptyFilterTitle => 'No hay registros con este filtro';

  @override
  String get healthLogsEmptyFilterMessage => 'Prueba otro filtro.';

  @override
  String get healthLogsSnackCopied => 'Copiado';

  @override
  String get healthLogsExportUnsupported =>
      'La exportación aún no es compatible';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exportado a $path';
  }

  @override
  String get healthLogsExportFailed => 'Falló la exportación';

  @override
  String get healthLogsClearDialogTitle =>
      '¿Borrar todos los registros de estado?';

  @override
  String get healthLogsClearDialogBody =>
      'Esto eliminará permanentemente todos los registros.';

  @override
  String get healthLogsDialogCancel => 'Cancelar';

  @override
  String get healthLogsDialogClear => 'Borrar';

  @override
  String get healthLogsSnackCleared => 'Registros borrados';

  @override
  String get calendarTitle => 'Archivo';

  @override
  String get calendarEmptyDay => 'No hay entradas para este día.';

  @override
  String get calendarUnknownLabel => 'Desconocido';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensual • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Anterior';

  @override
  String get monthlyNextTooltip => 'Siguiente';

  @override
  String monthlyBestStreak(int count) {
    return 'Mejor racha: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Lun';

  @override
  String get monthlyWeekdayTue => 'Mar';

  @override
  String get monthlyWeekdayWed => 'Mié';

  @override
  String get monthlyWeekdayThu => 'Jue';

  @override
  String get monthlyWeekdayFri => 'Vie';

  @override
  String get monthlyWeekdaySat => 'Sáb';

  @override
  String get monthlyWeekdaySun => 'Dom';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Completadas: $done/$total';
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
    return '$days días / semana';
  }

  @override
  String get templatesMetaFastCycle => 'Ciclo rápido';

  @override
  String get templatesMetaSustainable => 'Sostenible';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g de carbohidratos';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Diaria';

  @override
  String get templatesDomainBloodwork => 'Sangre';

  @override
  String get templatesDomainBreathing => 'Respiración';

  @override
  String get templatesDomainRoutine => 'Rutina';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Entrenamiento';

  @override
  String get templatesDomainSleep => 'Sueño';

  @override
  String get templatesBreathingBoxTitle => 'Respiración cuadrada';

  @override
  String get templatesBreathingBoxTagline => 'Equilibrio y concentración';

  @override
  String get templatesBreathing478Title => 'Técnica 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calma antes de dormir';

  @override
  String get templatesBreathingCoherentTitle => 'Respiración coherente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilidad de la frecuencia cardíaca';

  @override
  String get templatesBreathingTriangleTitle => 'Respiración triangular';

  @override
  String get templatesBreathingTriangleTagline => 'Un comienzo sencillo';

  @override
  String get templatesBreathingExtendedTitle => 'Exhalación prolongada';

  @override
  String get templatesBreathingExtendedTagline => 'Activación parasimpática';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energía y resiliencia';

  @override
  String get templatesRoutineMorningTitle => 'Rutina matutina';

  @override
  String get templatesRoutineMorningTagline => 'Comienzo de un día ideal';

  @override
  String get templatesRoutineEveningTitle => 'Rutina nocturna';

  @override
  String get templatesRoutineEveningTagline => 'Descansa y prepárate';

  @override
  String get templatesRoutineDeepWorkTitle => 'Bloque de trabajo profundo';

  @override
  String get templatesRoutineDeepWorkTagline =>
      'Sesión de concentración de 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta mediterránea';

  @override
  String get templatesDietMediterraneanTagline => 'Equilibrio a largo plazo';

  @override
  String get templatesDietLowCarbTitle => 'Baja en carbohidratos';

  @override
  String get templatesDietLowCarbTagline => 'Control de glucosa en sangre';

  @override
  String get templatesDietFasting168Title => 'Ayuno intermitente 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flexibilidad metabólica';

  @override
  String get templatesWorkoutPplTitle => 'Empuje / Tracción / Piernas';

  @override
  String get templatesWorkoutPplTagline => 'Hipertrofia clásica';

  @override
  String get templatesWorkoutFullBodyTitle => 'Cuerpo completo';

  @override
  String get templatesWorkoutFullBodyTagline => 'Nivel principiante';

  @override
  String get templatesWorkoutZone2Title => 'Cardio en zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacidad mitocondrial';

  @override
  String get templatesSleepHygieneTitle => 'Protocolo de higiene del sueño';

  @override
  String get templatesSleepHygieneTagline => 'Reajuste circadiano';

  @override
  String get templatesSleepBlueLightTitle => 'Reducción de luz azul';

  @override
  String get templatesSleepBlueLightTagline => 'Protección de la melatonina';

  @override
  String get todayMoodTrendEmpty =>
      'Aún no hay registros de ánimo. Empieza registrando el de hoy.';

  @override
  String get todayMoodSaveError => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get todayMoodEmotionHappy => 'Feliz';

  @override
  String get todayMoodEmotionPeaceful => 'En paz';

  @override
  String get todayMoodEmotionMotivated => 'Motivado';

  @override
  String get todayMoodEmotionWorried => 'Preocupado';

  @override
  String get todayMoodEmotionStressed => 'Estresado';

  @override
  String get todayMoodEmotionTired => 'Cansado';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'Enojado';

  @override
  String get todayMoodEmotionFocused => 'Concentrado';

  @override
  String get todayMoodEmotionJoyful => 'Alegre';

  @override
  String get todayMoodEmotionGrateful => 'Agradecido';

  @override
  String get todayMoodEmotionAnxious => 'Ansioso';

  @override
  String get todayMoodTriggerWork => 'Trabajo';

  @override
  String get todayMoodTriggerFamily => 'Familia';

  @override
  String get todayMoodTriggerHealth => 'Salud';

  @override
  String get todayMoodTriggerMoney => 'Dinero';

  @override
  String get todayMoodTriggerRelationship => 'Relación';

  @override
  String get todayMoodTriggerSleep => 'Sueño';

  @override
  String get todayMoodTriggerOther => 'Otra';

  @override
  String get lifeMeditationOutlineNote =>
      'Este es un esquema de programa: sigue los pasos de arriba a tu ritmo.';

  @override
  String get financePortfolioEmptyTitle => 'Aún no agregaste activos.';

  @override
  String get financePortfolioEmptyBody =>
      'Ingresa el valor actual de tus activos; tu patrimonio neto y distribución aparecerán aquí.';

  @override
  String get financePortfolioAddAssetButton => 'Agregar activo';

  @override
  String get financePortfolioFormAddTitle => 'Agregar activo';

  @override
  String get financePortfolioFormEditTitle => 'Editar activo';

  @override
  String get financePortfolioFieldName => 'Nombre del activo';

  @override
  String get financePortfolioFieldType => 'Tipo (p. ej., efectivo, oro, fondo)';

  @override
  String get financePortfolioFieldValue => 'Valor actual';

  @override
  String get financeFormSaveButton => 'Guardar';

  @override
  String get financeFormDeleteButton => 'Eliminar';

  @override
  String get financeAssetTypeOther => 'otro';

  @override
  String get financeBudgetEmptyTitle => 'Aún no agregaste presupuestos.';

  @override
  String get financeBudgetEmptyBody =>
      'Define un límite mensual por categoría; tus gastos se calculan automáticamente a partir de transacciones reales.';

  @override
  String get financeBudgetAddButton => 'Agregar presupuesto';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total de presupuesto';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% usado';
  }

  @override
  String get financeBudgetFormAddTitle => 'Agregar presupuesto';

  @override
  String get financeBudgetFormEditTitle => 'Editar presupuesto';

  @override
  String get financeBudgetFieldCategory => 'Categoría';

  @override
  String get financeBudgetFieldLimit => 'Límite mensual';

  @override
  String get financeGoalsEmptyTitle => 'Aún no agregaste metas.';

  @override
  String get financeGoalsEmptyBody =>
      'Define una meta de ahorro; registraremos tu progreso y el plazo estimado para alcanzarla.';

  @override
  String get financeGoalsAddButton => 'Agregar meta';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count metas activas · promedio';
  }

  @override
  String get financeGoalsEtaCompleted => 'completado';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months meses · $amount/mes';
  }

  @override
  String get financeGoalsEtaNoContribution => 'sin aporte mensual definido';

  @override
  String get financeGoalsFormAddTitle => 'Agregar meta';

  @override
  String get financeGoalsFormEditTitle => 'Editar meta';

  @override
  String get financeGoalsFieldName => 'Nombre de la meta';

  @override
  String get financeGoalsFieldTarget => 'Monto objetivo';

  @override
  String get financeGoalsFieldCurrent => 'Monto actual';

  @override
  String get financeGoalsFieldMonthly => 'Aporte mensual';

  @override
  String get financeSubsEmptyTitle => 'Aún no agregaste suscripciones.';

  @override
  String get financeSubsEmptyBody =>
      'Agrega tus suscripciones activas y consulta su costo mensual total en un lugar.';

  @override
  String get financeSubsAddSubscriptionButton => 'Agregar suscripción';

  @override
  String financeSubsActiveCount(int count) {
    return '$count suscripciones activas';
  }

  @override
  String get financeSubsPerMonth => '/ mes';

  @override
  String get financeSubsPerYear => '/ año';

  @override
  String get financeSubsFormAddTitle => 'Agregar suscripción';

  @override
  String get financeSubsFormEditTitle => 'Editar suscripción';

  @override
  String get financeSubsFieldName => 'Nombre';

  @override
  String get financeSubsFieldAmount => 'Monto';

  @override
  String get financeSubsFieldCategory => 'Categoría (p. ej., entretenimiento)';

  @override
  String get financeSubsPeriodMonthly => 'Mensual';

  @override
  String get financeSubsPeriodYearly => 'Anual';

  @override
  String get diagnosticsTopBarLabel => 'Configuración · Diagnóstico';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsIntro =>
      'Este archivo contiene información técnica y registros recientes; se usa para resolver problemas.';

  @override
  String get diagnosticsGenerating => 'Generando...';

  @override
  String get diagnosticsGenerateExport => 'Generar y exportar';

  @override
  String get diagnosticsExportFailed => 'Falló la exportación';

  @override
  String get diagnosticsExportSuccess => 'Diagnóstico exportado';

  @override
  String get diagnosticsLastGenerated => 'Última generación';

  @override
  String get diagnosticsCopyPath => 'Copiar ruta';

  @override
  String get diagnosticsPathCopied => 'Ruta copiada';

  @override
  String get aiJournalTitle => 'Registro rápido';

  @override
  String get aiJournalInstruction =>
      'Cuéntame qué hiciste hoy y lo registraré por ti.';

  @override
  String get aiJournalHint =>
      'p. ej., “Entrené 45 min, comí ensalada de pollo de unas 500 cal, tomé 2 L de agua y estudié matemáticas 30 min”';

  @override
  String get aiJournalSubmitButton => 'Analizar y registrar';

  @override
  String get aiJournalStatusAnalyzing => 'Analizando…';

  @override
  String get aiJournalStatusApplying => 'Aplicando…';

  @override
  String get aiJournalStatusCancelled => 'Cancelado.';

  @override
  String get aiJournalNothingApplied =>
      'No se pudo guardar nada: tu texto sigue aquí. Inténtalo de nuevo o regístralo manualmente.';

  @override
  String aiJournalStatusApplied(int count) {
    return 'Se aplicaron $count acciones';
  }

  @override
  String get aiJournalCloudDisabled =>
      'La IA no está activada. Tu texto se conserva; el registro manual sigue disponible.';

  @override
  String get healthNoTrainingYet =>
      'Aún no hay entrenamientos registrados. Usa el botón de agregar para registrar tu primera sesión.';

  @override
  String get healthNoBodyDataYet => 'Aún no hay datos de composición corporal.';

  @override
  String get healthNoNutritionYet =>
      'Aún no hay alimentación registrada. Usa el botón de agregar para registrar tu primera comida.';

  @override
  String get healthNoMealsLogged => 'No hay comidas registradas hoy.';

  @override
  String get healthBiologyTopBarLabel => 'Salud · Biología';

  @override
  String get healthNoVitalsYet =>
      'Aún no hay mediciones de signos vitales. Usa el botón de agregar para registrar la primera.';

  @override
  String get healthNoBloodPanelYet =>
      'Aún no hay un panel sanguíneo registrado.';

  @override
  String get healthNoNutrientPanelYet =>
      'Aún no hay un panel de nutrientes registrado.';

  @override
  String get healthSupplementStackTitle => 'Suplementos de hoy';

  @override
  String get archivedCatsTitle => 'Categorías archivadas';

  @override
  String get archivedCatsEmptyTitle => 'No hay títulos archivados';

  @override
  String get archivedCatsEmptyMessage =>
      'Archiva una categoría para verla aquí.';

  @override
  String get archivedCatsErrorTitle =>
      'No se pudieron cargar las categorías archivadas';

  @override
  String get archivedCatsErrorMessage => 'Inténtalo de nuevo.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unidad: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Desarchivar';

  @override
  String get archivedCatsUnarchivedSnack => 'Categoría desarchivada';

  @override
  String get archivedCatsActionFailedSnack => 'La acción falló';

  @override
  String get archivedCatsTypeBoolean => 'Booleana';

  @override
  String get archivedCatsTypeText => 'Texto';

  @override
  String get archivedCatsTypeScale => 'Escala';

  @override
  String get archivedCatsTypeNumeric => 'Numérica';

  @override
  String get sysRecoverySecurityWarning => 'ADVERTENCIA DE SEGURIDAD';

  @override
  String get sysRecoveryDbFailed => 'No se pudo abrir la base de datos.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'La app no puede acceder ahora a la clave de seguridad de tus datos. Reinténtalo cuando esté disponible el almacenamiento seguro o contacta a soporte. Restablecer los datos locales no recuperará el acceso a la clave.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Sus datos siguen en este teléfono. Libere espacio o espere un momento y vuelva a intentarlo. Si el problema continúa, contacte a soporte.';

  @override
  String get sysRecoveryResetUnfinished =>
      'El restablecimiento no ha terminado. Es posible que algunos datos ya se hayan eliminado. Si continúa, se eliminará el resto.';

  @override
  String get sysRecoveryFaultPersists =>
      'La app no pudo abrir sus datos en varios inicios. Los datos siguen en este teléfono. Primero reinicie el teléfono, actualice la app y vuelva a intentarlo. Si no funciona, contacte a soporte o restablezca y empiece de nuevo.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Sus datos siguen en este teléfono, pero su clave de seguridad no se transfirió junto con ellos cuando se hizo la copia de seguridad o se cambió el teléfono.\n\nEn su teléfono anterior, actualice la app y cree un archivo de traslado con “$feature” en Configuración. O configure este teléfono de nuevo desde una copia de seguridad cifrada de la computadora.\n\nSi ya no tiene el teléfono anterior, estos datos no se pueden abrir. Puede restablecer y empezar de nuevo.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Sus datos siguen en este teléfono, pero su clave de seguridad no se transfirió junto con ellos cuando se hizo la copia de seguridad o se cambió el teléfono.\n\nEn su teléfono anterior, actualice la app y cree un archivo de traslado con “$feature” en Configuración.\n\nSi ya no tiene el teléfono anterior, estos datos no se pueden abrir. Puede restablecer y empezar de nuevo.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Restablecer elimina de forma permanente los datos de este teléfono. No se puede deshacer.';

  @override
  String get sysRecoveryRetry => 'Intentar de nuevo';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Restablecer datos locales (destructivo)';

  @override
  String get sysRecoveryResetTitle => '¿Restablecer todos los datos locales?';

  @override
  String get sysRecoveryResetWarning =>
      'Esto eliminará PERMANENTEMENTE todos tus datos locales de salud, finanzas y personales.';

  @override
  String get sysRecoveryResetIrreversible =>
      'Esta acción no se puede deshacer.';

  @override
  String get sysRecoveryCancel => 'Cancelar';

  @override
  String get sysRecoveryResetEverything => 'RESTABLECER TODO';

  @override
  String get sysRecoveryConfirmTitle => 'Confirmar restablecimiento';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Escribe “$token” para confirmar:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirmar';

  @override
  String get safeRecoveryCriticalError => 'ERROR CRÍTICO';

  @override
  String get safeRecoveryHeadline => 'Algo salió mal.';

  @override
  String get safeRecoveryQuote =>
      '“LifeOS no puede continuar de forma segura. Intenta reiniciar la app”.';

  @override
  String get safeRecoveryRestart => 'Reinicia la app';

  @override
  String get safeRecoveryResetLocal => 'Restablecer datos locales';

  @override
  String get safeRecoveryResetDialogTitle => '¿Restablecer datos?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Se eliminarán todos los datos locales. Esta acción no se puede deshacer.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancelar';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reiniciar';

  @override
  String get backFabLabel => 'Atrás';

  @override
  String get dosedTagAdd => 'Agregar';

  @override
  String get aiConfirmReviewTitle => 'Revisar resultados de IA';

  @override
  String get aiConfirmActionsTitle => 'Confirmar acciones';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confianza: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancelar';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count acciones',
      one: 'Aplicar $count acción',
      zero: 'Aplicar acción',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Aún no hay metas activas. Crea tu primera meta arriba.';

  @override
  String get educationPomodoroFocusTip =>
      'Protege tu tiempo de concentración: realiza tu tarea más difícil en esta sesión y deja las distracciones para después.';

  @override
  String get educationPomodoroFocusLabel => 'Sesión de concentración';

  @override
  String get educationPomodoroBreakLabel => 'Descanso';

  @override
  String get educationPomodoroSessionsEmpty =>
      'No hay registros de estudio hoy.';

  @override
  String get educationPomodoroCourseLabel => 'MATERIA';

  @override
  String get educationPomodoroCoursePick => 'Elige una materia';

  @override
  String get educationPomodoroNoCourses =>
      'Primero agrega una materia para guardar tu tiempo de concentración y verlo en tus análisis.';

  @override
  String get educationPomodoroAddCourse => 'Agregar materia';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron guardar $count bloques de concentración completados.',
      one: 'No se pudo guardar 1 bloque de concentración completado.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Guardado hoy';

  @override
  String get educationPomodoroStatusDone => 'listo';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Óptimo: listo';

  @override
  String get stressLevelLow => 'Estrés bajo';

  @override
  String get stressLevelModerate => 'Carga moderada';

  @override
  String get stressLevelHigh => 'Tensión alta';

  @override
  String get stressLevelOverreached => 'Sobrecarga';

  @override
  String get stressFactorHrv => 'VFC (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC en reposo';

  @override
  String get stressFactorSleepDebt => 'Deuda de sueño';

  @override
  String get stressFactorTrainingLoad => 'Carga de entrenamiento';

  @override
  String get stressFactorNasaTlx => 'Subjetivo (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Listo';

  @override
  String get recoveryLevelModerate => 'Moderado';

  @override
  String get recoveryLevelFatigued => 'Fatigado';

  @override
  String get recoveryLevelRest => 'Descansar';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'VFC por debajo del nivel base; considera un día ligero';

  @override
  String get recoveryRecHrvSuppressed =>
      'VFC muy reducida; prioriza el descanso';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC en reposo elevada en $bpm lpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Solo ${hours}h de sueño anoche';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Deuda de sueño acumulada de ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Carga de entrenamiento alta recientemente; vigila tu recuperación';

  @override
  String get recoveryRecGood =>
      'La recuperación se ve bien; listo para entrenar';

  @override
  String get financeTodayNoTransactions => 'No hay transacciones hoy.';

  @override
  String get categoriesHeading => 'Categorías';

  @override
  String get brainMoodSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get brainMoodScaleVeryBad => 'muy mal';

  @override
  String get brainMoodScaleBad => 'mal';

  @override
  String get brainMoodScaleOkay => 'regular';

  @override
  String get brainMoodScaleGood => 'bien';

  @override
  String get brainMoodScaleVeryGood => 'muy bien';

  @override
  String get brainEnergyScaleVeryLow => 'muy bajo';

  @override
  String get brainEnergyScaleLow => 'bajo';

  @override
  String get brainEnergyScaleMedium => 'medio';

  @override
  String get brainEnergyScaleHigh => 'alto';

  @override
  String get brainEnergyScaleVeryHigh => 'muy alto';

  @override
  String get brainCycleSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Comienzo del ciclo. Date espacio.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'La energía aumenta. Un buen momento para cosas nuevas.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Período de máxima energía.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Una fase de desaceleración. Prioriza el descanso.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Folicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulación';

  @override
  String get brainCyclePhaseLuteal => 'Lútea';

  @override
  String get onboardingRecoAddFailed =>
      'No se pudo agregar. Inténtalo de nuevo.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ Se agregaron $count rutinas y 1 programa';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ Se agregaron $count rutinas';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reajuste del sueño de 7 días';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Reinicio matutino de 21 días';

  @override
  String get onboardingRecoProgramHabit66 => 'Nuevo hábito de 66 días';

  @override
  String get todayHydrationAddButton => 'Agregar';

  @override
  String get healthInsightSleepDebtTitle => 'Deuda de sueño acumulada';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Se detectó una deuda de sueño de $hours horas en la última semana. AASM recomienda 7 o más horas por noche.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Intenta dormir de 30 a 60 minutos más durante las próximas noches';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Mantén un horario de sueño constante';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limita las pantallas 1 hora antes de acostarte';

  @override
  String get healthInsightLoadSpikeTitle =>
      'Aumento brusco de carga de entrenamiento';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'La carga semanal de entrenamiento aumentó un $percent% respecto a la semana pasada. Los aumentos rápidos pueden incrementar el riesgo de lesión.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Considera una sesión más ligera o un día de recuperación activa';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Observa si hay fatiga inusual o molestias articulares';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Aumenta gradualmente la carga de entrenamiento un 10-15% por semana';

  @override
  String get healthInsightStressHighTitle => 'Se detectó estrés elevado';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Tu puntuación de estrés es $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Prueba un ejercicio de respiración de 5 minutos';

  @override
  String get healthInsightStressHighStep2 =>
      'Da un paseo corto al aire libre si es posible';

  @override
  String get healthInsightStressHighStep3 =>
      'Considera registrar qué te genera estrés para tomar conciencia';

  @override
  String get healthInsightNutritionTitle => 'Alimentación fuera del objetivo';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Tu puntuación de cumplimiento nutricional es $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Revisa tus objetivos de calorías y macronutrientes';

  @override
  String get healthInsightNutritionStep2 =>
      'Planifica las comidas de los próximos 2-3 días';

  @override
  String get healthInsightNutritionStep3 =>
      'Prioriza el consumo de proteínas si te cuesta registrar todo';

  @override
  String get healthInsightCardioTitle => 'Métricas cardiometabólicas';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Algunos indicadores cardiometabólicos están fuera del rango normal. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Consulta estas tendencias con tu profesional de la salud';

  @override
  String get healthInsightCardioStep2 => 'Mantén el seguimiento periódico';

  @override
  String get healthInsightCardioDisclaimer =>
      'Esto no es un diagnóstico médico. Consulta a un profesional de la salud para la interpretación clínica.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Carga del organismo alta';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Carga del organismo elevada';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Puntuación de carga combinada: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Se detectaron varias señales de estrés.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Prioriza dormir 8 o más horas esta noche';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Considera un día de descanso o recuperación activa';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduce el consumo de cafeína y estimulantes';

  @override
  String get healthInsightAutonomicTitle => 'Actividad simpática elevada';

  @override
  String get healthInsightAutonomicStep1 =>
      'Practica respiración profunda o cuadrada (patrón 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limita temporalmente el entrenamiento de alta intensidad';

  @override
  String get healthInsightAutonomicStep3 =>
      'Enfócate en la activación parasimpática: paseos en la naturaleza, meditación';

  @override
  String get healthInsightCardioRiskTitle => 'Riesgo cardiometabólico elevado';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Puntuación de riesgo: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Se identificaron varios factores de riesgo.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Consulta tu perfil de riesgo con un profesional de la salud';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Enfócate en los factores modificables: ejercicio, alimentación y manejo del estrés';

  @override
  String get healthInsightCrpSpikeTitle =>
      'Se detectó un aumento brusco de inflamación';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Observa síntomas y registra cualquier enfermedad';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Asegura suficiente descanso y recuperación';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Considera un análisis de PCR de seguimiento en 2-4 semanas';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pruebas preventivas pendientes',
      one: '1 prueba preventiva pendiente',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tienes $count pruebas preventivas que podrían requerir programación.',
      one: 'Tienes 1 prueba preventiva que podría requerir programación.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Revisa tu calendario de pruebas en la cronología de salud';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Programa las revisiones vencidas con tu profesional de la salud';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Recordatorios generales de cuidado. Tu profesional determina el calendario real de pruebas.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Puntuación: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle =>
      'La condición física requiere atención';

  @override
  String get healthInsightFitnessModerateTitle =>
      'La condición física puede mejorar';

  @override
  String get healthInsightStrengthLowTitle => 'La fuerza requiere atención';

  @override
  String get healthInsightStrengthModerateTitle => 'La fuerza puede mejorar';

  @override
  String get healthInsightSleepLowTitle => 'El sueño requiere atención';

  @override
  String get healthInsightSleepModerateTitle => 'El sueño puede mejorar';

  @override
  String get healthInsightNutritionLowTitle => 'La nutrición requiere atención';

  @override
  String get healthInsightNutritionModerateTitle =>
      'La nutrición puede mejorar';

  @override
  String get healthInsightStressLowTitle => 'El estrés requiere atención';

  @override
  String get healthInsightStressModerateTitle => 'El estrés puede mejorar';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'La salud cardiometabólica requiere atención';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'La salud cardiometabólica puede mejorar';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Busca realizar 150 min o más de actividad moderada por semana (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Empieza con caminatas de 10 minutos y aumenta gradualmente';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Busca entrenar fuerza 2 o más días por semana (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Prioriza movimientos compuestos para los principales grupos musculares';

  @override
  String get healthInsightSleepActionStep1 =>
      'Busca dormir 7 o más horas por noche (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Mantén un horario de sueño constante';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Registra tus comidas con constancia para un mejor seguimiento';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Prioriza cumplir los objetivos de proteínas';

  @override
  String get healthInsightStressActionStep1 =>
      'Revisa tus registros recientes de estrés';

  @override
  String get healthInsightStressActionStep2 =>
      'Prueba ejercicios de respiración o meditación 5 min al día';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Mantén el seguimiento periódico';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consulta a un profesional de la salud para la interpretación';

  @override
  String get screeningAnnualCheckupTitle => 'Revisión anual de salud';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recomendada cada año para todos los adultos.';

  @override
  String get screeningBloodPanelTitle => 'Panel sanguíneo anual';

  @override
  String get screeningBloodPanelRationale =>
      'Análisis de sangre completo anual para seguir los valores base.';

  @override
  String get screeningDentalTitle => 'Revisión dental';

  @override
  String get screeningDentalRationale =>
      'Recomendada cada 6 meses para la salud bucal.';

  @override
  String get screeningEyeExamTitle => 'Examen de la vista';

  @override
  String get screeningEyeExamRationale =>
      'Se recomiendan exámenes de la vista cada 1-2 años.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Se recomiendan exámenes anuales de la vista para adultos de 60 años o más.';

  @override
  String get screeningBloodPressureTitle => 'Control de presión arterial';

  @override
  String get screeningBloodPressureRationale =>
      'Se recomienda controlar la presión periódicamente en todos los adultos.';

  @override
  String get screeningLipidPanelTitle => 'Perfil de lípidos';

  @override
  String get screeningLipidPanelRationale =>
      'Prueba de lípidos cada 4-6 años para adultos menores de 40.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.';

  @override
  String get screeningDiabetesTitle =>
      'Detección de diabetes (HbA1c/glucosa en ayunas)';

  @override
  String get screeningDiabetesRationale =>
      'Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.';

  @override
  String get screeningColonTitle => 'Detección de cáncer colorrectal';

  @override
  String get screeningColonRationale =>
      'Se recomienda comenzar la detección colorrectal a los 45 años.';

  @override
  String get screeningSkinTitle => 'Detección de cáncer de piel';

  @override
  String get screeningSkinRationale =>
      'Se recomienda un examen anual de la piel.';

  @override
  String get healthAnalyticsEmpty =>
      'Aún no hay suficientes datos de salud para los análisis. Al registrar actividad, sueño y alimentación, aparecerán aquí análisis personalizados.';

  @override
  String get genericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get paywallUpgradeCta => 'Mejorar plan';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Resumen mensual';

  @override
  String get paywallLabelHealthAnalytics => 'Análisis de salud';

  @override
  String get paywallLabelEducationAnalytics => 'Análisis educativos';

  @override
  String get appShellOfflineBanner =>
      'Sin conexión: tus cambios se guardan localmente';

  @override
  String get paywallLabelAiJournal => 'Diario con IA';

  @override
  String get lifeJournalSaveFailed =>
      'No se pudo guardar: tu texto sigue en el cuadro. Inténtalo de nuevo.';

  @override
  String get paywallLabelTrackers => 'Mediciones';

  @override
  String get paywallLabelCrossDomain => 'Análisis entre áreas';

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
  String get routineTypeAvoidLabel => 'Salir';

  @override
  String get bloodCategoryHematology => 'Hematología';

  @override
  String get bloodCategoryMetabolic => 'Metabolismo';

  @override
  String get bloodCategoryLipid => 'Lípidos';

  @override
  String get bloodCategoryLiver => 'Hígado';

  @override
  String get bloodCategoryKidney => 'Riñón';

  @override
  String get bloodCategoryThyroid => 'Tiroides';

  @override
  String get bloodCategoryHormone => 'Hormonas';

  @override
  String get bloodCategoryVitamin => 'Vitaminas';

  @override
  String get bloodCategoryMineral => 'Minerales';

  @override
  String get bloodCategoryInflammation => 'Inflamación';

  @override
  String get bloodCategoryCardiac => 'Corazón';

  @override
  String get meditationLevelBeginner => 'Principiante';

  @override
  String get meditationLevelIntermediate => 'Intermedio';

  @override
  String get meditationLevelAdvanced => 'Avanzado';

  @override
  String get meditationProg1Title => 'Atención plena de 7 días';

  @override
  String get meditationProg1Style => 'Atención plena';

  @override
  String get meditationProg1Duration => '7 días × 10 min';

  @override
  String get meditationProg1Desc =>
      'Volver a la respiración, recorrer el cuerpo y notar el momento presente.';

  @override
  String get meditationProg1S1 => 'Día 1 — Solo respirar (10 min)';

  @override
  String get meditationProg1S2 => 'Día 2 — Recorrido corporal (10 min)';

  @override
  String get meditationProg1S3 => 'Día 3 — Observar pensamientos (12 min)';

  @override
  String get meditationProg1S4 => 'Día 4 — Conciencia de los sonidos (10 min)';

  @override
  String get meditationProg1S5 => 'Día 5 — Meditación caminando (15 min)';

  @override
  String get meditationProg1S6 => 'Día 6 — Conciencia abierta (15 min)';

  @override
  String get meditationProg1S7 => 'Día 7 — Gratitud e intención (12 min)';

  @override
  String get meditationProg2Title => 'Metta (bondad amorosa)';

  @override
  String get meditationProg2Style => 'Bondad amorosa';

  @override
  String get meditationProg2Duration => '14 días × 12 min';

  @override
  String get meditationProg2Desc =>
      'Enviar compasión primero a ti, después a tus seres queridos y luego a todos.';

  @override
  String get meditationProg2S1 => 'Semana 1 — Amor hacia ti';

  @override
  String get meditationProg2S2 =>
      'Semana 2 — A seres queridos, desconocidos y todos';

  @override
  String get meditationProg3Title => 'Programa de respiración';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 días × 15 min';

  @override
  String get meditationProg3Desc =>
      'Técnicas 4-7-8, respiración cuadrada y por fosas nasales alternadas.';

  @override
  String get meditationProg3S1 => 'Semana 1 — Respiración 4-7-8';

  @override
  String get meditationProg3S2 => 'Semana 2 — Respiración cuadrada (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Semana 3 — Nadi Shodhana (fosas nasales alternadas)';

  @override
  String get meditationProg4Title => 'Meditación para dormir';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexible × 20 min';

  @override
  String get meditationProg4Desc =>
      'Relajación de todo el cuerpo en la cama para conciliar el sueño.';

  @override
  String get meditationProg4S1 => 'Recorrido corporal (20 min)';

  @override
  String get meditationProg4S2 => 'Rotación de Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Conteo y respiración (15 min)';

  @override
  String get meditationProg5Title => 'Desarrollo de la concentración';

  @override
  String get meditationProg5Style => 'Concentración';

  @override
  String get meditationProg5Duration => '30 días × 12 min';

  @override
  String get meditationProg5Desc =>
      'Concentración en un solo punto y atención sostenida.';

  @override
  String get meditationProg5S1 => 'Semana 1 — Observar la llama de una vela';

  @override
  String get meditationProg5S2 => 'Semana 2 — Repetición de mantras';

  @override
  String get meditationProg5S3 => 'Semana 3 — Conteo (1-10)';

  @override
  String get meditationProg5S4 => 'Semana 4 — Atención abierta';

  @override
  String get meditationProg6Title => 'Vipassana (comprensión)';

  @override
  String get meditationProg6Style => 'Comprensión';

  @override
  String get meditationProg6Duration => '60 días × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observar la naturaleza transitoria de pensamientos y emociones.';

  @override
  String get meditationProg6S1 =>
      'Mes 1 — Anapana (conciencia de la respiración)';

  @override
  String get meditationProg6S2 => 'Mes 2 — Vipassana (sensaciones corporales)';

  @override
  String legalLastUpdated(String date) {
    return 'Última actualización: $date';
  }

  @override
  String get legalPrivacyTitle => 'Política de privacidad';

  @override
  String get legalPrivacyUpdatedDate => '20 de octubre de 2026';

  @override
  String get legalPrivacyContact =>
      'Solicitudes de eliminación, portabilidad u oposición: support@yulalab.com; se responden en un plazo de 30 días conforme a GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Datos que recopilamos';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS procesa tus datos de salud, finanzas, educación y vida principalmente en tu dispositivo. Si creas una cuenta, tu correo y el registro de autenticación se guardan en Supabase. La app usa un identificador aleatorio del dispositivo para distinguir instalaciones y conflictos de sincronización.';

  @override
  String get legalPrivacyS1P2 => 'Datos que pueden recopilarse:';

  @override
  String get legalPrivacyS1P3 => '• Cuenta: correo, contraseña con hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Salud: registros de sueño, entrenamiento, alimentación, medicamentos y signos vitales que anotas tú. Con tu permiso, LifeOS lee de Apple Health / Health Connect solo pasos, sueño y entrenamientos; los días de menstruación solo los lee si lo permites por separado en el seguimiento del ciclo. LifeOS no escribe nada en esas apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanzas: transacciones, presupuestos, metas y suscripciones';

  @override
  String get legalPrivacyS1P6 => '• Vida: hábitos, diario, gratitud, visión';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnóstico: los reportes de errores de Sentry solo se envían si activas expresamente los reportes de fallos. Los campos de usuario y correo se eliminan antes de transmitirlos; puede permanecer contexto técnico del dispositivo, sistema operativo y error.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA: el procesamiento de texto en línea requiere autorización separada para cada solicitud. La autorización muestra el texto elegido, cualquier fecha de referencia local, el proveedor y el modelo. El consentimiento de sincronización en la nube no autoriza compartir con IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identificador técnico: identificador aleatorio del dispositivo, versión de la app e información del estado de sincronización';

  @override
  String get legalPrivacyS2Heading => '2. Almacenamiento de datos';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS guarda los registros en el almacenamiento local de la app. La protección depende de la plataforma y del tipo de almacenamiento; Configuración del Cerebro muestra el estado actual. La sincronización en la nube opcional está desactivada hasta que la habilites.';

  @override
  String get legalPrivacyS2P2 =>
      'Si activas expresamente la sincronización en la nube, se envían a Supabase el contenido de seguimiento compatible, el identificador del dispositivo y las marcas de tiempo. El acceso está limitado por la identidad de la cuenta y Row Level Security; no se garantiza el acceso ni la disponibilidad absolutos de un sistema en línea.';

  @override
  String get legalPrivacyS3Heading => '3. Servicios de terceros';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (cuenta y sincronización opcional): procesa el correo y los registros de autenticación, además del contenido de seguimiento compatible y los campos técnicos cuando activas la sincronización.';

  @override
  String get legalPrivacyS3P2 =>
      '• La IA en línea es opcional y requiere autorización separada del texto exacto para cada solicitud. El registro manual funciona sin IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnóstico opcional): puede enviar eventos de errores y rendimiento solo si activas expresamente los reportes de fallos. El seguimiento automático de sesiones está desactivado; se eliminan los campos de usuario y correo, aunque puede permanecer contexto técnico.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: administración de suscripciones.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: lectura solo con tu permiso.';

  @override
  String get legalPrivacyS4Heading => '4. Uso de datos por la IA';

  @override
  String get legalPrivacyS4P1 =>
      'Cuando la IA en línea está disponible, el texto autorizado pasa por la pasarela autenticada de LifeOS al proveedor indicado en la autorización. Solo se envían el texto elegido y la fecha de referencia necesaria; no se adjuntan automáticamente registros guardados, audios ni fotos. La pasarela conserva identificadores de solicitudes, cuentas y sesiones, marcas de tiempo de cuotas y contadores de tokens/costos para controlar el acceso y el uso; su registro de cuotas no guarda los textos originales ni las respuestas del modelo. El procesamiento del proveedor se rige por sus condiciones aplicables. El registro manual local no requiere IA ni sincronización en la nube.';

  @override
  String get legalPrivacyS5Heading => '5. Tus derechos conforme a GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Conforme a GDPR y KVKK, tienes los siguientes derechos:';

  @override
  String get legalPrivacyS5P2 =>
      '• Acceder a tus datos y solicitar una copia (Yo → Exportar)';

  @override
  String get legalPrivacyS5P3 => '• Corregir tus datos';

  @override
  String get legalPrivacyS5P4 =>
      '• Solicitar la eliminación de tu cuenta y datos (Configuración → Cuenta → Eliminar mi cuenta permanentemente, o los pasos de eliminación en la web). Un resultado local no demuestra la eliminación remota; espera una confirmación separada. Los comprobantes de eliminación, registros de errores del servicio, registros de seguridad o auditoría y el historial de cobros de la tienda pueden conservarse cuando sea necesario por razones operativas o legales.';

  @override
  String get legalPrivacyS5P5 => '• Oponerte al procesamiento';

  @override
  String get legalPrivacyS5P6 =>
      '• Transferir tus datos a otro servicio (exportación JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privacidad de menores';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS no está destinado a menores de 13 años. Se recomienda consentimiento parental para su uso entre los 13 y los 18 años.';

  @override
  String get legalPrivacyS7Heading => '7. Cambios';

  @override
  String get legalPrivacyS7P1 =>
      'Cuando esta política cambie, enviaremos una notificación en la app. Si los cambios son importantes, volveremos a solicitar tu consentimiento.';

  @override
  String get legalTermsTitle => 'Términos del servicio';

  @override
  String get legalTermsUpdatedDate => '20 de octubre de 2026';

  @override
  String get legalTermsContact =>
      'Consultas legales y quejas: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Descripción del servicio';

  @override
  String get legalTermsS1P1 =>
      'LifeOS es un sistema operativo personal que te ayuda a registrar datos de salud, finanzas, educación, vida y vehículos en una sola app. Es únicamente informativo: NO constituye asesoramiento médico, financiero ni legal.';

  @override
  String get legalTermsS2Heading => '2. Responsabilidad de la cuenta';

  @override
  String get legalTermsS2P1 =>
      'La seguridad de tu cuenta es tu responsabilidad. Debes mantener tu contraseña confidencial. Avísanos lo antes posible si se usa tu cuenta sin autorización.';

  @override
  String get legalTermsS3Heading => '3. Suscripciones y tarifas';

  @override
  String get legalTermsS3P1 =>
      'Las funciones principales de LifeOS son gratuitas. Los nombres de planes, períodos de cobro, precios y disponibilidad de venta son exactamente los que muestra la pantalla de compra firmada de App Store o Google Play en el momento de la compra. También se pueden reconocer compras anteriores para restauración o migración; este documento no ofrece un plan específico.';

  @override
  String get legalTermsS3P2 =>
      'Las suscripciones se renuevan automáticamente según el precio, el período de cobro y las condiciones de renovación que muestra tu tienda. Administra o cancela la renovación antes de la próxima fecha de cobro conforme a las condiciones de esa tienda. Desinstalar LifeOS o eliminar tu cuenta de LifeOS no cancela automáticamente una suscripción de la tienda.';

  @override
  String get legalTermsS3P3 =>
      'Usa la tienda donde compraste para administrar tu suscripción o solicitar un reembolso. Apple: https://support.apple.com/118428 y https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 y https://support.google.com/googleplay/answer/2479637. Los requisitos de reembolso y las reglas de cancelación varían según el país o la región. Tus derechos legales obligatorios no se ven afectados.';

  @override
  String get legalTermsS4Heading => '4. Usos prohibidos';

  @override
  String get legalTermsS4P1 => 'Está prohibido usar LifeOS para:';

  @override
  String get legalTermsS4P2 => '• Actividades ilegales';

  @override
  String get legalTermsS4P3 =>
      '• Acceso no autorizado a datos de otros usuarios';

  @override
  String get legalTermsS4P4 => '• Ingeniería inversa del servicio';

  @override
  String get legalTermsS4P5 =>
      '• Spam, creación de cuentas falsas, extracción automatizada de datos';

  @override
  String get legalTermsS5Heading => '5. Aviso médico / financiero';

  @override
  String get legalTermsS5P1 =>
      'Las sugerencias de salud y los análisis de IA de LifeOS son solo informativos. Consulta a tu médico por problemas de salud y a un asesor financiero para decisiones financieras.';

  @override
  String get legalTermsS6Heading => '6. Limitación de responsabilidad';

  @override
  String get legalTermsS6P1 =>
      'LifeOS se ofrece “tal cual”. No se garantiza un funcionamiento ininterrumpido ni sin errores. No asumimos responsabilidad por pérdida de datos ni daños directos o indirectos; se recomienda realizar copias de seguridad periódicas.';

  @override
  String get legalTermsS7Heading => '7. Terminación';

  @override
  String get legalTermsS7P1 =>
      'Si incumples estos términos, nos reservamos el derecho de suspender o cerrar tu cuenta. También puedes eliminar tu cuenta cuando quieras (Configuración → Cuenta → Eliminar mi cuenta permanentemente).';

  @override
  String get legalTermsS8Heading => '8. Ley aplicable';

  @override
  String get legalTermsS8P1 =>
      'Estos términos se rigen por las leyes de la República de Türkiye. Las controversias están sujetas a la jurisdicción de los tribunales de Estambul.';

  @override
  String get routerMissingDateParam => 'Falta el parámetro de fecha';

  @override
  String get routerMissingTrackerId => 'Falta el ID de la medición';

  @override
  String get routerMissingTaskId => 'Falta el ID de la tarea';

  @override
  String get routerNotFoundTitle => 'Página no encontrada';

  @override
  String routerNotFoundMessage(String location) {
    return 'No encontramos lo que buscabas.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ir al inicio';

  @override
  String get homeDomainAssets => 'Activos';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '1 activo',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencimientos',
      one: '1 vencimiento',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Activos';

  @override
  String get assetsEmpty =>
      'Aún no hay activos. Agrega el primero: un vehículo, un electrodoméstico o cualquier otra cosa que quieras registrar.';

  @override
  String get assetsEmptyCta => 'Agregar activo';

  @override
  String get assetsKindVehicle => 'Vehículo';

  @override
  String get assetsKindAppliance => 'Electrodoméstico';

  @override
  String get assetsKindElectronics => 'Electrónica';

  @override
  String get assetsKindOther => 'Otra';

  @override
  String get assetsFuelGasoline => 'Gasolina';

  @override
  String get assetsFuelDiesel => 'Diésel';

  @override
  String get assetsFuelHybrid => 'Híbrido';

  @override
  String get assetsFuelEv => 'Eléctrico (EV)';

  @override
  String get assetsFuelLpg => 'GLP';

  @override
  String get assetsFuelOther => 'Otra';

  @override
  String get assetsFieldName => 'Nombre';

  @override
  String get assetsFieldPurchaseDate => 'Fecha de compra (opcional)';

  @override
  String get assetsFieldPurchaseCost => 'Costo de compra (opcional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantía hasta (opcional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Renovación del seguro (opcional)';

  @override
  String get assetsFieldSerialNo => 'Número de serie (opcional)';

  @override
  String get assetsFieldMake => 'Marca';

  @override
  String get assetsFieldModel => 'Modelo';

  @override
  String get assetsFieldModelYear => 'Año del modelo';

  @override
  String get assetsFieldMileage => 'Kilometraje (km)';

  @override
  String get assetsSectionVehicleDetails => 'Detalles del vehículo';

  @override
  String get assetsSave => 'Guardar';

  @override
  String get assetsFormAddTitle => 'Agregar activo';

  @override
  String get assetsFormEditTitle => 'Editar activo';

  @override
  String get assetsValidationNameRequired => 'El nombre es obligatorio';

  @override
  String get assetsEditButton => 'Editar';

  @override
  String get assetsSectionReminders => 'RECORDATORIOS';

  @override
  String get assetsSectionRecords => 'REGISTROS';

  @override
  String get assetsReminderKindOilChange => 'Cambio de aceite';

  @override
  String get assetsReminderKindInspection => 'Inspección';

  @override
  String get assetsReminderKindTireSeasonal => 'Llantas de temporada';

  @override
  String get assetsReminderKindBattery12v => 'Batería de 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Líquido de frenos';

  @override
  String get assetsReminderKindService => 'Servicio';

  @override
  String get assetsReminderKindCustom => 'Recordatorio';

  @override
  String get assetsReminderWarranty => 'Garantía por vencer';

  @override
  String get assetsReminderInsurance => 'Renovación del seguro';

  @override
  String get assetsDueBadge => 'vence ahora';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'quedan $km km',
      one: 'queda 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Configurar calendario de mantenimiento';

  @override
  String get assetsApplyTemplatesSub =>
      'Agrega recordatorios estándar (cambio de aceite, llantas, inspección…) según el combustible de este vehículo.';

  @override
  String get assetsApplyTemplatesDone =>
      'Recordatorios de mantenimiento programados: aparecerán aquí al acercarse sus fechas.';

  @override
  String get assetsRemindersEmpty => 'Aún no hay recordatorios.';

  @override
  String get assetsRecordsEmpty => 'Aún no hay registros.';

  @override
  String get assetsRecordAdd => 'Agregar registro';

  @override
  String get assetsRecordTypeService => 'Servicio';

  @override
  String get assetsRecordTypeFuel => 'Combustible';

  @override
  String get assetsRecordTypeCharge => 'Carga';

  @override
  String get assetsRecordTypeInsurance => 'Seguro';

  @override
  String get assetsRecordTypeTax => 'Impuesto';

  @override
  String get assetsRecordTypeRepair => 'Reparación';

  @override
  String get assetsRecordTypeInspection => 'Inspección';

  @override
  String get assetsRecordTypeOther => 'Otra';

  @override
  String get assetsRecordFieldAmount => 'Monto (opcional)';

  @override
  String get assetsRecordFieldDate => 'Fecha';

  @override
  String get assetsRecordFieldOdometer => 'Odómetro (km, opcional)';

  @override
  String get assetsRecordFieldEnergy => 'Energía (kWh, opcional)';

  @override
  String get assetsRecordFieldNote => 'Nota (opcional)';

  @override
  String get assetsDeleteConfirmTitle => '¿Eliminar activo?';

  @override
  String get assetsDeleteConfirmBody =>
      'También se eliminarán sus registros y recordatorios. No se puede deshacer.';

  @override
  String get assetsDeleteConfirmConfirm => 'Eliminar';

  @override
  String get assetsDeleteConfirmCancel => 'Cancelar';

  @override
  String get assetsRecordDeleteConfirmTitle => '¿Eliminar registro?';

  @override
  String get assetsRecordDeleteConfirmBody => 'No se puede deshacer.';

  @override
  String get assetsMileageUpdate => 'Actualizar kilometraje';

  @override
  String get assetsMileageUpdateField => 'Kilometraje actual (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Registrar también como gasto en Finanzas';

  @override
  String get assetsRecordFinanceSnack =>
      'Registro agregado · Registrado en Finanzas';

  @override
  String get assetsRecordBridgedTag => 'En Finanzas';

  @override
  String get assetsDueNotifTitle =>
      'Se aproxima una fecha de uno de tus activos';

  @override
  String get assetsDueNotifBody =>
      'Revisa sus recordatorios: no se registra nada sin tu intervención.';

  @override
  String get importTitle => 'Importar datos';

  @override
  String get importIntro =>
      'Tus datos te pertenecen. Trae un archivo exportado de otra app: verás y aprobarás cada fila antes de que algo llegue a LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formatos compatibles: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV genérico';

  @override
  String get importPickFile => 'Elegir archivo';

  @override
  String get importDrivvoUnsupported =>
      'No pudimos verificar la variante de este archivo de Drivvo. Compártelo con nosotros para que agreguemos compatibilidad.';

  @override
  String get importGenericPreviewTitle => 'Primeras 5 filas';

  @override
  String get importHasHeader => 'La primera fila es un encabezado';

  @override
  String get importColumnDate => 'Fecha *';

  @override
  String get importColumnAmount => 'Monto *';

  @override
  String get importColumnType => 'Tipo';

  @override
  String get importColumnCategory => 'Categoría';

  @override
  String get importColumnNote => 'Nota';

  @override
  String get importColumnNone => 'Ninguno';

  @override
  String importColumnGeneric(int index) {
    return 'Columna $index';
  }

  @override
  String get importPreviewButton => 'Vista previa';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read filas leídas · $errors errores';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Línea $line: $reason';
  }

  @override
  String get importReasonBadDate => 'No se pudo interpretar la fecha';

  @override
  String get importReasonBadNumber => 'No se pudo interpretar el número';

  @override
  String get importReasonMissingField => 'Falta un campo obligatorio';

  @override
  String get importReasonUnknownMood => 'Etiqueta de ánimo no reconocida';

  @override
  String get importReasonEmptyRow => 'Fila vacía';

  @override
  String get importReasonTooFewColumns => 'No hay suficientes columnas';

  @override
  String get importWarnMultiVehicle =>
      'Este archivo tiene más de un vehículo: solo se leyeron los registros del primero.';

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
  String get importTargetVehicleLabel => 'Vehículo de destino';

  @override
  String get importTargetVehicleMissing =>
      'Primero agrega un vehículo en Activos: las filas de combustible y costos necesitan un destino.';

  @override
  String get importTargetVehicleMissingCta => 'Ir a Activos';

  @override
  String get importTargetHabitsTitle => 'Correspondencia de hábitos';

  @override
  String get importSkipHabit => 'Omitir';

  @override
  String get importIncludeDuplicates => 'Agregar también duplicados';

  @override
  String get importIncludeDuplicatesWarn =>
      'También se escribirán las filas duplicadas: los totales diarios podrían aumentar de forma incorrecta.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply por escribir · $duplicate duplicadas · $noTarget sin destino';
  }

  @override
  String get importDecisionApply => 'Aplicar';

  @override
  String get importDecisionDuplicate => 'Duplicado';

  @override
  String get importDecisionNoTarget => 'Sin destino';

  @override
  String get importApplyCta => 'Importar';

  @override
  String get importResultTitle => 'Importación completada';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written escritas · $duplicates duplicadas omitidas · $noTarget filas sin destino omitidas';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts escritas';
  }

  @override
  String get importKindFinanceExpense => 'gastos';

  @override
  String get importKindFinanceIncome => 'registros de ingresos';

  @override
  String get importKindMood => 'registros de ánimo';

  @override
  String get importKindFuelRecord => 'registros de combustible';

  @override
  String get importKindCostRecord => 'registros de gastos';

  @override
  String get importKindHabitCheck => 'marcas de hábitos';

  @override
  String get importDoneCta => 'Listo';

  @override
  String get importRestartCta => 'Importar otro archivo';

  @override
  String get settingsRowImportTitle => 'Importar datos';

  @override
  String get settingsRowImportSub =>
      'Trae datos de Fuelio, Daylio, Loop o un archivo CSV';

  @override
  String get yourDataNoLockIn =>
      'Tus datos te pertenecen: expórtalos cuando quieras o tráelos de otra app.';

  @override
  String get exportNoLockInIntro =>
      'Sin ataduras: todo lo que exportes aquí es tuyo para conservarlo.';

  @override
  String get importMoodMapTitle => 'Asocia tus etiquetas de ánimo';

  @override
  String get importMoodMapSub =>
      'Este archivo usa etiquetas de ánimo personalizadas que no reconocemos de forma predeterminada. Asocia cada una con un nivel u omítela.';

  @override
  String get importMoodMapSkip => 'Omitir';

  @override
  String get importMoodLevel1 => '1 Terrible';

  @override
  String get importMoodLevel2 => '2 Mal';

  @override
  String get importMoodLevel3 => '3 Regular';

  @override
  String get importMoodLevel4 => '4 Bien';

  @override
  String get importMoodLevel5 => '5 Genial';

  @override
  String get importMoodMapContinue => 'Continuar';

  @override
  String get importDecimalSep => 'Separador decimal';

  @override
  String get importDecimalSepAuto => 'Automático';

  @override
  String get importDecimalSepDot => 'Punto (1234.56)';

  @override
  String get importDecimalSepComma => 'Coma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Número ambiguo: elige un separador decimal';

  @override
  String get importWarnMultiMood =>
      'Algunos días tenían más de un registro de ánimo: solo se conservó el último del archivo.';

  @override
  String get coursesTitle => 'Cursos';

  @override
  String get coursesEmpty =>
      'Aún no hay cursos. Agrega el primero: una materia escolar, un curso en línea o un libro que estudias.';

  @override
  String get coursesEmptyCta => 'Agregar curso';

  @override
  String get booksAddCta => 'Agregar libro';

  @override
  String get booksEditTitle => 'Editar libro';

  @override
  String get courseFormAddTitle => 'Agregar curso';

  @override
  String get courseFormEditTitle => 'Editar curso';

  @override
  String get courseFormFieldName => 'Nombre';

  @override
  String get courseFormFieldPlatform => 'Plataforma (opcional)';

  @override
  String get courseFormFieldStartDate => 'Fecha de inicio';

  @override
  String get courseFormFieldEndDate => 'Fecha de fin (opcional)';

  @override
  String get courseFormFieldProgress => 'Progreso (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL del certificado (opcional)';

  @override
  String get courseFormSave => 'Guardar';

  @override
  String get courseFormValidationNameRequired => 'El nombre es obligatorio';

  @override
  String get courseFormValidationCertificateUrl =>
      'Ingresa un enlace válido que comience con http:// o https://';

  @override
  String get courseFormValidationEndDate =>
      'La fecha de fin no puede ser anterior a la de inicio';

  @override
  String get courseTypeSchool => 'Escuela';

  @override
  String get courseTypeOnline => 'En línea';

  @override
  String get courseTypeSelfStudy => 'Autoestudio';

  @override
  String get courseTypeBook => 'Libro';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Abrir certificado';

  @override
  String get coursesDeleteConfirmTitle => '¿Eliminar curso?';

  @override
  String get coursesDeleteConfirmBody => 'No se puede deshacer.';

  @override
  String get coursesDeleteConfirmConfirm => 'Eliminar';

  @override
  String get coursesDeleteConfirmCancel => 'Cancelar';

  @override
  String get daySummaryPrefix => 'Hoy:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lecciones',
      one: '1 lección',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos',
      one: '1 entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'No pudimos confirmar tu suscripción';

  @override
  String get entitlementRepairBody =>
      'No pudimos verificar esta suscripción para tu cuenta. Inicia sesión en la cuenta de LifeOS que usaste para comprar y vuelve a intentarlo. Si el problema continúa, contacta a soporte.';

  @override
  String get entitlementRepairAction => 'Reintentar verificación';

  @override
  String get entitlementRepairBusy => 'Verificando…';

  @override
  String get providerKeysTitle => 'Claves de proveedores';

  @override
  String get providerKeysSubtitle =>
      'Administra el acceso a proveedores protegido en el dispositivo';

  @override
  String get providerStateNotConfigured => 'Sin configurar';

  @override
  String get providerStateStoredUnverified => 'Guardada sin verificar';

  @override
  String get providerStateActiveVerified => 'Activa y verificada';

  @override
  String get providerStateAccessDisabled => 'Acceso desactivado';

  @override
  String get providerStateStorageUnavailable => 'Almacenamiento no disponible';

  @override
  String get providerKeyFieldLabel => 'Clave del proveedor';

  @override
  String get providerSaveUnverified => 'Guardar sin verificar';

  @override
  String get providerVerify => 'Verificar';

  @override
  String get providerRemoveKey => 'Eliminar clave';

  @override
  String get providerKeyRemoved => 'Clave eliminada';

  @override
  String get providerKeyRemovalIncomplete =>
      'Acceso al proveedor desactivado; eliminación segura incompleta';

  @override
  String get v6AppearanceTitle => 'Apariencia';

  @override
  String get v6ReduceGlass => 'Reducir efecto de cristal';

  @override
  String get v6ReduceGlassHelp =>
      'Usa superficies opacas para facilitar la lectura.';

  @override
  String get v6ReduceMotion => 'Reducir movimiento';

  @override
  String get v6AppearanceSaveFailed =>
      'No se pudo guardar la preferencia. Inténtalo de nuevo.';

  @override
  String get v6DailyFlow => 'Flujo diario';

  @override
  String get v6Mood => 'Ánimo';

  @override
  String v6OpenArea(String area) {
    return 'Herramientas de $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Agregar un registro en $area';
  }

  @override
  String get v6RecordsUnavailable => 'No se pudieron cargar los registros';

  @override
  String get v6TodayRecords => 'Registros de hoy';

  @override
  String get v6Pending => 'Recordatorios pendientes';

  @override
  String get v6JournalFocus => 'Agregar una nota';

  @override
  String get v6Tasks => 'Tareas';

  @override
  String get v6Inventory => 'Inventario';

  @override
  String get v6Study => 'Estudio';

  @override
  String get v6NoRecords => 'Aún no hay registros';

  @override
  String get nightBootPreparing => 'Preparando tu espacio de trabajo…';

  @override
  String get nightBootMigrating => 'Actualizando datos locales…';

  @override
  String get nightBootMigrationHint => 'Esto puede tardar unos segundos.';

  @override
  String get nightBootSecurity => 'Preparando almacenamiento seguro…';

  @override
  String get nightBootKeepOpen => 'Mantén LifeOS abierto.';

  @override
  String get todayCaptureUncertain =>
      'Es posible que se hayan guardado algunas entradas. Revisa tus registros antes de ingresar una captura corregida. Este borrador no se enviará de nuevo.';

  @override
  String get todayCaptureBeforeWriteError =>
      'No se pudo abrir la confirmación. No se guardó nada; tu borrador está listo para reintentar.';

  @override
  String get brainZReportPreviewTitle => 'Revisar antes de guardar';

  @override
  String get brainZReportPreviewBody =>
      'No se guardó nada. Revisa las cantidades y selecciona las nuevas mediciones que quieras guardar. Las mediciones existentes y las entradas de Hoy no cambiarán.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Ya hay una medición registrada para este día. Se conserva y no se agregará de nuevo.';

  @override
  String get brainZReportRejected =>
      'Algunas mediciones tienen unidades no compatibles o datos contradictorios y se omitieron. Revísalas en la entrada original.';

  @override
  String get brainZReportConfirmSelected => 'Guardar mediciones seleccionadas';

  @override
  String get brainZReportDiscardPreview => 'Descartar vista previa';

  @override
  String get brainZReportUndoSaved => 'Deshacer este guardado';

  @override
  String get brainZReportUndoScope =>
      'Puedes deshacer este guardado mientras esta pantalla siga abierta y los registros no hayan cambiado.';

  @override
  String get brainZReportReviewFailed =>
      'No se pudo completar el guardado o deshacerlo. Los datos existentes se conservaron. Revisa de nuevo; si cambiaron los registros, consúltalos en su entrada original.';

  @override
  String get brainZReportSaveUndone =>
      'Se deshizo este guardado. Tus registros anteriores no cambiaron.';

  @override
  String get aiGatewayTitle => 'IA EN LÍNEA';

  @override
  String get aiGatewayDescription =>
      'La IA en línea requiere autorización separada para cada texto. Solo se envía al proveedor de IA el texto que autorizas; si no usas la IA, no se comparte nada. El servidor controla los límites diarios y la disponibilidad. El registro manual funciona sin IA.';

  @override
  String get aiGatewayStatusAvailable => 'La IA en línea está disponible.';

  @override
  String get aiGatewayStatusUnavailable =>
      'La IA en línea no está disponible actualmente.';

  @override
  String get aiGatewayUnavailable =>
      'La IA no está disponible o tu sesión necesita atención. Tu texto se conservó. Puedes usar el registro manual.';

  @override
  String get aiGatewayPaused =>
      'La IA está en pausa por nuestra parte durante un tiempo. Tu texto se conservó y no se contó nada. Puedes usar la entrada manual.';

  @override
  String get aiGatewayLimit =>
      'Se alcanzó el límite de uso de IA. Tu texto se conservó. El registro manual sigue disponible.';

  @override
  String get aiShareTitle => '¿Compartir este texto con la IA?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'LifeOS enviará este texto, a través de su servidor, a $provider, modelo $model, para convertirlo en registros que puedas revisar o para responder tu pregunta. El texto puede incluir información de salud u otra información personal sensible que escribiste, y se transferirá a Estados Unidos y se procesará allí. No se agregan otros registros, audios ni fotos. LifeOS no guarda el texto ni la respuesta de la IA en su servidor; Anthropic los conserva según sus términos comerciales. Según los términos comerciales de Anthropic, no se usan para entrenar modelos. Una vez enviado, el texto no se puede recuperar. Límite diario: $limit solicitudes de IA. Revisa el texto de abajo.';
  }

  @override
  String get aiShareSend => 'Acepto, enviar';

  @override
  String get aiShareConsentLabel =>
      'Doy mi consentimiento explícito para que Anthropic procese este texto en EE. UU. para esta solicitud, incluida cualquier información de salud.';

  @override
  String get aiSharePrivacyLink => 'Política de privacidad';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (EE. UU.)';

  @override
  String get aiAnswerQuestionOnly =>
      'Basado solo en tu pregunta. Tu historial guardado no se compartió.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Los montos de esta respuesta no provienen de tus registros y pueden ser incorrectos. Usa “Preguntar a mis registros” para tus propios datos.';

  @override
  String get aiGatewayReviewRequired =>
      'Se desconoce el resultado anterior de la IA. Tu texto se conserva. Podrás enviar una nueva solicitud de IA en unos diez minutos. Puedes seguir agregando registros manualmente.';

  @override
  String get aiGatewayNotRetryable =>
      'Se desconoce el resultado anterior de este texto, por lo que todavía no se puede reenviar. Tu texto se conserva. Inténtalo de nuevo en unos diez minutos o agrega el registro manualmente.';

  @override
  String get aiGatewayModelRefused =>
      'La IA no respondió a esta solicitud. Tu texto se conservó.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'No se pudo usar la respuesta de la IA. Tu texto se conservó; puedes intentarlo de nuevo más tarde.';

  @override
  String get supportSummaryTitle => 'Resumen para soporte';

  @override
  String get supportSummaryDescription =>
      'Revisa el resumen antes de copiarlo. Incluye la versión de la aplicación y de la compilación, el sistema operativo, la fecha y hora de generación en UTC, la versión del esquema de datos y los códigos de estado de sincronización guardados. Los valores faltantes quedan como desconocidos. Se excluyen los registros y el contenido personal. No se envía nada automáticamente.';

  @override
  String get supportSummaryGenerate => 'Crear resumen';

  @override
  String get supportSummaryRefresh => 'Actualizar resumen';

  @override
  String get supportSummaryCopy => 'Copiar resumen';

  @override
  String get supportSummaryCopied => 'Resumen copiado';

  @override
  String get supportSummaryCopyFailed =>
      'No se pudo copiar el resumen. Inténtalo de nuevo.';

  @override
  String get supportSummaryGenerateFailed =>
      'No se pudo crear el resumen. Inténtalo de nuevo.';

  @override
  String get legalPrivacyS4P2 =>
      'El diario por voz y Z-Report pueden usar el reconocimiento de voz del sistema. Según tu dispositivo, sistema operativo y configuración, el proveedor del servicio de voz puede procesar el audio a través de una red. No se garantizan la disponibilidad ni el procesamiento exclusivo en tu dispositivo. Puedes elegir escribir en su lugar.';

  @override
  String get healthPss10CollectionPaused =>
      'Los nuevos cuestionarios PSS-10 no están disponibles temporalmente mientras se revisan los permisos de uso del cuestionario y las versiones en cada idioma. Los registros existentes no han cambiado. El resto del seguimiento del estrés sigue disponible.';

  @override
  String get financeManualPendingNotice =>
      'Es posible que un registro anterior esté incompleto. Reanúdalo o elige “Finanzas · Nueva transacción” para iniciar un registro por separado.';

  @override
  String get financeManualResumeButton => 'Reanudar registro';

  @override
  String get settingsReauthTitle => 'Vuelve a iniciar sesión por tu seguridad';

  @override
  String get settingsReauthBody =>
      'Para eliminar tu cuenta, tu último inicio de sesión debe ser de los últimos 10 minutos. Vuelve a iniciar sesión con esta cuenta. Tu cuenta no se eliminó.';

  @override
  String get settingsReauthButton => 'Volver a iniciar sesión';

  @override
  String get settingsReauthButtonSemantics =>
      'Volver a iniciar sesión para continuar con la eliminación de tu cuenta';

  @override
  String get settingsReauthCancelled =>
      'No se completó el inicio de sesión. Tu cuenta no se eliminó.';

  @override
  String get settingsReauthOtherAccount =>
      'Iniciaste sesión con otra cuenta, así que la eliminación no continuó. No se eliminó ninguna cuenta.';

  @override
  String get settingsReauthStillRequired =>
      'No se pudo confirmar que tu inicio de sesión sea reciente. Tu cuenta no se eliminó. Vuelve a intentarlo.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'En este momento no se puede verificar una eliminación segura y específica de esta cuenta. No se han eliminado la cuenta ni los registros locales.';

  @override
  String get todayStressComputationHeader =>
      'ÍNDICE DE ESTRÉS — CÓMO SE CALCULA\n\nPuntaje = Σ (peso × valor normalizado) × 100';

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
    return '▸ $name$suffix\n   Valor bruto: $raw\n   $formula\n   Normalizado: $normalized\n   Peso: $weight\n   Contribución: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nPuntaje = $score/100 ($level)\n\nReferencias\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Salud: $details';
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
    return '$value ml de agua';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h de sueño';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min de cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'entrenamiento ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Inversión';

  @override
  String get aiSummaryTxWithdraw => 'Retiro';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Estudio: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alineación: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ No se entendió: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'prom.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Edad';

  @override
  String get healthCardioFactorSystolic => 'Presión arterial sistólica';

  @override
  String get healthCardioFactorTotalCholesterol => 'Colesterol total';

  @override
  String get healthCardioFactorMaleSex => 'Sexo masculino';

  @override
  String get healthCardioFactorSmoking => 'Tabaquismo actual';

  @override
  String get receiptScanAction => 'Escanear recibo';

  @override
  String get receiptScanRationaleTitle => 'Escanear un recibo';

  @override
  String get receiptScanRationaleBody =>
      'La cámara se abre solo para este escaneo. El recibo se lee en tu dispositivo; la imagen no se guarda ni se envía a ningún lugar. El importe, la fecha y el comercio que encuentre se muestran para que los confirmes.';

  @override
  String get receiptScanContinue => 'Continuar';

  @override
  String get receiptScanCancel => 'Cancelar';

  @override
  String get receiptScanUnavailable =>
      'El escaneo de recibos no está disponible ahora. Puedes escribir el importe.';

  @override
  String get receiptScanNoTotal =>
      'No se encontró un total en este recibo. Inténtalo de nuevo con el recibo completo a la vista o escribe el importe.';

  @override
  String get receiptScanFallbackLabel => 'Recibo';

  @override
  String receiptScanSheetDated(String date) {
    return 'Fecha del recibo: $date. La imagen se leyó en tu dispositivo y no se guardó.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'El recibo no tiene una fecha clara; se guardará el $date. La imagen se leyó en tu dispositivo y no se guardó.';
  }

  @override
  String get mcpSettingsTitle => 'Conecta tu cliente de IA';

  @override
  String get mcpSettingsSub =>
      'Acceso de solo lectura para tu propia app de IA';

  @override
  String get mcpIntro =>
      'Da a tu propia app de IA (Claude, ChatGPT y otras) acceso de solo lectura a un resumen de las categorías que elijas.';

  @override
  String get mcpConsent =>
      'Con esta conexión, un resumen de las categorías que elijas se guarda cifrado en el servidor. Cuando tu cliente de IA pregunta, el servidor lo abre solo en ese momento y no lo guarda. Cualquiera con el token puede leer este resumen; no lo compartas.';

  @override
  String get mcpLabelField => 'Nombre de la conexión';

  @override
  String get mcpCategoriesLabel => 'Categorías';

  @override
  String get mcpCategoryOffHint => 'Desactivada en la memoria del mentor';

  @override
  String get mcpDurationLabel => 'Duración';

  @override
  String mcpDurationDays(int days) {
    return '$days días';
  }

  @override
  String get mcpCreate => 'Crear conexión';

  @override
  String get mcpNoCategory => 'Elige al menos una categoría.';

  @override
  String get mcpTokenOnceTitle => 'Copia tu token ahora';

  @override
  String get mcpTokenOnceBody =>
      'Este token no se volverá a mostrar. Cualquiera que lo tenga puede leer el resumen; no lo compartas.';

  @override
  String get mcpCopy => 'Copiar';

  @override
  String get mcpCopied => 'Copiado';

  @override
  String get mcpDone => 'Listo';

  @override
  String get mcpConnections => 'Tus conexiones';

  @override
  String mcpExpires(String date) {
    return 'Termina el $date';
  }

  @override
  String get mcpRevoked => 'Revocada';

  @override
  String get mcpRevoke => 'Revocar';

  @override
  String get mcpAccessLog => 'Registro de acceso';

  @override
  String get mcpAccessLogEmpty => 'Aún no hay accesos.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    return '$tool · $category · $count elementos';
  }

  @override
  String get mcpUnavailable => 'El servidor de conexión aún no está listo.';

  @override
  String get mcpApproveTitle => 'Solicitud de acceso';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client pide leer un resumen de tus registros. La respuesta va a $host.';
  }

  @override
  String get mcpPeriodLabel => 'Datos de los últimos';

  @override
  String get mcpApproveSample => 'Muestra de lo que recibe';

  @override
  String get mcpApproveSampleEmpty =>
      'No hay nada en estas áreas para este período.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Lo que se comparte, día a día: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'También los patrones encontrados entre ellos en este período.';

  @override
  String get mcpApproveSampleFailed =>
      'No se pudo preparar el resumen, así que ahora no se puede compartir nada.';

  @override
  String mcpApproveEnds(String client) {
    return 'El acceso termina 15 minutos después de que $client lo recoja, y de inmediato si lo revocas.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Los datos de Apple Health o Health Connect nunca se comparten.';

  @override
  String get mcpApproveIrreversible =>
      'Lo que la app ya leyó no se puede deshacer.';

  @override
  String get mcpApproveAllow => 'Permitir';

  @override
  String get mcpApproveDeny => 'Rechazar';

  @override
  String mcpApproveDone(String client) {
    return 'Acceso concedido. Puedes volver a $client.';
  }

  @override
  String get mcpApproveRefused =>
      'No se puede responder a esta solicitud: la app que la envió no es conocida o el enlace está incompleto.';

  @override
  String get mcpApproveConsent =>
      'Primero permite el acceso de apps externas en tu configuración de privacidad.';

  @override
  String get mcpServerAddress => 'Dirección para tu app de IA';

  @override
  String get mcpServerAddressHint =>
      'Agrega esta dirección en tu app de IA. Luego pedirá aquí tu aprobación cada vez.';

  @override
  String get aiReportEmailAction => 'Enviar al soporte por correo';

  @override
  String get aiReportIncludeAnswer => 'Incluir el texto de la respuesta';

  @override
  String get aiReportEmailSubject => 'Reporte de respuesta de IA de LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'No se encontró una app de correo. Escribe a $email.';
  }

  @override
  String get crisisTitle => 'No estás solo';

  @override
  String get crisisBody =>
      'Gracias por escribir esto. LifeOS no puede ayudar en una emergencia y este texto no se envió a la IA. Si estás en peligro inmediato, llama a tu número de emergencias local. Abajo puedes encontrar una línea de ayuda gratuita y confidencial en tu país.';

  @override
  String get crisisFindHelpline => 'Buscar una línea de ayuda';

  @override
  String get crisisClose => 'Cerrar';

  @override
  String get settingsRowCoachingTitle => 'Acompañamiento';

  @override
  String get settingsRowCoachingSub => 'Elige el tono del acompañamiento';

  @override
  String get settingsRowMemoryTitle => 'Memoria';

  @override
  String get settingsRowMemorySub =>
      'Lo que LifeOS recuerda de tus registros confirmados';

  @override
  String get settingsMemoryHeroNoAi => 'Lo que LifeOS recuerda.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Todavía no hay una relación constante entre $a y $b en tus registros.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Chat temporal: el servidor de LifeOS no guarda este texto ni una huella de él. Para tu límite diario de IA guarda solo, de esta solicitud, la cuenta, el identificador, la sesión, la hora, el tipo, el plan, la lista de precios, la longitud en tokens, el costo y si terminó.';

  @override
  String dataGoesTo(String places) {
    return 'Adónde va: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'este teléfono';

  @override
  String get dataPlaceLifeosServer => 'el servidor de LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, el proveedor de la IA en línea';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'a través del servidor de LifeOS a la IA en línea, solo en un texto que apruebas cada vez';

  @override
  String get dataPlaceCrashService =>
      'Sentry, el servicio de informes de fallos';

  @override
  String get dataPlaceExternalTool =>
      'la herramienta de IA externa que conectas';

  @override
  String get aiMadeTag => 'Hecho por IA';

  @override
  String get dataPlaceSpeechService =>
      'el servicio de reconocimiento de voz del teléfono, que puede procesar tu voz en línea';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'el proveedor de la IA en línea, nombrado antes de cada envío';

  @override
  String get mcpConsentNeeded =>
      'El acceso de IA externa está desactivado, así que no se envió nada. Actívalo primero en Permisos.';

  @override
  String aiShareHistoryNote(int count) {
    return 'También se envían como contexto los últimos $count mensajes de este chat (tus preguntas y las respuestas de la IA). LifeOS no los guarda en su servidor.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Basado solo en este chat. Tus registros guardados no se compartieron.';

  @override
  String get brainChatNew => 'Nuevo chat';

  @override
  String get brainChatDeviceOnly =>
      'Este chat solo se mantiene en la memoria de este dispositivo. No se guarda ni se sincroniza.';

  @override
  String get xferFeatureName => 'Estoy cambiando de teléfono';

  @override
  String get xferNewPhoneEntry =>
      'Tengo una copia de seguridad de mi teléfono anterior';

  @override
  String get xferSettingsSub =>
      'Traslade sus datos a un teléfono nuevo con un archivo cifrado';

  @override
  String get xferExportIntro =>
      'Se crea un archivo cifrado con sus datos y un código. Pase el archivo a su teléfono nuevo e ingrese allí el código. Nada sale de este teléfono a menos que usted comparta el archivo.';

  @override
  String get xferExportCreate => 'Crear archivo de traslado';

  @override
  String get xferExportWorking => 'Preparando su archivo…';

  @override
  String get xferExportCodeTitle => 'Su código de traslado';

  @override
  String get xferExportCodeNote =>
      'Anote este código o guárdelo en un lugar seguro. El archivo no se puede abrir sin él, y la app no lo guarda. No envíe el código junto con el archivo.';

  @override
  String get xferExportShare => 'Compartir el archivo';

  @override
  String xferExportErrKeys(String contact) {
    return 'No se pudo leer la clave de seguridad de este teléfono, por lo que no se empaquetó nada. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'No se pudieron abrir sus datos para empaquetarlos. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'En este momento no se pudo hacer una copia coherente de sus datos. No se cambió nada. Cierre las demás apps e inténtelo de nuevo.';

  @override
  String get xferExportErrVerify =>
      'No se pudo verificar la copia, por lo que no se creó ningún archivo. No se cambió nada. Inténtelo de nuevo.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Este teléfono tiene un archivo de datos que esta versión no puede empaquetar de forma segura, por lo que no se creó el archivo de traslado: un archivo con datos faltantes sería peor que ninguno. Sus datos en este teléfono no se tocaron. Comuníquese con $contact y le ayudaremos a trasladarlos.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'No se pudo crear el archivo de traslado. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferContactSupport => 'Comunicarse con soporte';

  @override
  String get xferRestoreIntro =>
      'Elija el archivo de traslado que creó en su teléfono anterior e ingrese su código. Esto solo funciona en un teléfono que aún no tiene datos de LifeOS.';

  @override
  String get xferRestorePickFile => 'Elegir archivo de traslado';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Archivo: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Código de traslado';

  @override
  String get xferRestoreStart => 'Trasladar mis datos a este teléfono';

  @override
  String get xferRestoreWorking =>
      'Revisando el archivo y trasladando sus datos…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Eso no parece un código de traslado. Revíselo e inténtelo de nuevo.';

  @override
  String get xferRestoreErrWrong =>
      'El código es incorrecto o el archivo está dañado. No se cambió nada en este teléfono. Revise el código y el archivo.';

  @override
  String get xferRestoreErrNotPackage =>
      'Este no es un archivo de traslado de LifeOS. No se cambió nada.';

  @override
  String get xferRestoreErrNewer =>
      'Este archivo fue creado con una versión más reciente de LifeOS. Actualice la app en este teléfono e inténtelo de nuevo. No se cambió nada.';

  @override
  String get xferRestoreErrDamaged =>
      'El archivo está incompleto o dañado. Cópielo de nuevo desde el teléfono anterior. No se cambió nada.';

  @override
  String get xferRestoreErrHasData =>
      'Este teléfono ya tiene datos de LifeOS, por lo que no se reemplazó nada. El traslado de datos solo funciona hacia un teléfono sin datos.';

  @override
  String get xferRestoreErrStorage =>
      'No se pudo leer el almacenamiento seguro del teléfono en este momento. No se cambió nada. Inténtelo de nuevo en un momento.';

  @override
  String get xferRestoreErrPlacement =>
      'El traslado de sus datos se interrumpió. Sus archivos están a salvo. Cierre LifeOS por completo y vuelva a abrirlo; continuará.';

  @override
  String get xferRestoreErrPending =>
      'Ya hay un traslado en curso. Cierre LifeOS por completo y vuelva a abrirlo para continuarlo.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'No se pudieron trasladar sus datos. No se eliminó nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Sus datos están en este teléfono';

  @override
  String get xferRestoreDoneBody =>
      'Cierre LifeOS por completo y vuelva a abrirlo para continuar.';

  @override
  String get xferRestoreAsideNote =>
      'Los archivos de este teléfono que no se pudieron leer se guardaron aparte, no se eliminaron.';

  @override
  String get xferResumeFailedTitle => 'El traslado se interrumpió';

  @override
  String get xferResumeFailedBody =>
      'LifeOS no pudo terminar de trasladar sus datos. No se eliminó nada. Puede intentarlo de nuevo, o abandonar este traslado y abrir la app normalmente.';

  @override
  String get xferResumeAbandon => 'Abandonar este traslado';

  @override
  String get xferLegacyTitle => 'Copias de seguridad antiguas sin cifrar';

  @override
  String xferLegacyBody(int count) {
    return 'Archivos de copia de seguridad antiguos de versiones anteriores: $count. Están guardados en este teléfono sin cifrado y contienen registros como texto sin formato.';
  }

  @override
  String get todayPriorityTitle => 'Requiere atención';

  @override
  String get todayPriorityWhyNow => 'Por qué ahora';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$kind: atrasado hace $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: hoy';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: mañana';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$kind: en $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'La garantía termina hoy';

  @override
  String get todayPriorityWarrantyTomorrow => 'La garantía termina mañana';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'La garantía termina en $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Lo que escribiste';

  @override
  String get todayPrioritySheetType => 'Tipo';

  @override
  String get todayPrioritySheetDate => 'Fecha';

  @override
  String get todayPrioritySheetSource => 'Fuente';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmado el';

  @override
  String get todayPrioritySourceUserManual => 'Escrito por ti';

  @override
  String get todayPrioritySourceImportCsv => 'Importación CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Datos de salud';

  @override
  String get todayPrioritySourceCalendar => 'Calendario';

  @override
  String get todayPrioritySourcePhotoOcr => 'Escaneo de foto';

  @override
  String get todayPrioritySourceParsedAi => 'Leído de tu texto';

  @override
  String xferLegacyHint(String feature) {
    return '¿Quiere conservar una copia? Primero cree un archivo cifrado con “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Eliminarlos';

  @override
  String get xferLegacyKeep => 'Conservar por ahora';

  @override
  String get xferLegacyConfirmTitle =>
      '¿Eliminar los archivos de copia de seguridad antiguos?';

  @override
  String get xferLegacyConfirmBody =>
      'Se eliminarán de este teléfono y no se podrán recuperar.';

  @override
  String get xferLegacyDeleted =>
      'Archivos de copia de seguridad antiguos eliminados.';

  @override
  String get xferLegacyShared =>
      'Estos archivos también pueden contener registros de otras personas que hayan usado la aplicación en este teléfono.';

  @override
  String get xferLegacyOnlyCopy =>
      'Uno de estos archivos puede contener registros que no están en la aplicación. Si lo eliminas, esos registros se perderán para siempre.';

  @override
  String get xferLegacyReview => 'Revisar';

  @override
  String get xferLegacyDeleteFailed =>
      'No se pudieron eliminar los archivos de copia de seguridad antiguos. Inténtelo de nuevo.';

  @override
  String get xferDeviceBackupNotice =>
      'La copia de seguridad de su teléfono (iCloud o Google) no incluye sus datos de LifeOS. Antes de cambiar de teléfono, cree aquí un archivo de traslado. Las líneas del diario de gratitud aún no están en ese archivo.';

  @override
  String xferBackupNotice(String feature) {
    return 'Ya no se crean copias de seguridad nuevas en texto sin formato. Para respaldar o trasladar sus datos, use “$feature” en Configuración.';
  }

  @override
  String get memoryAskEntry => 'Preguntar a mis registros';

  @override
  String get memoryAskHint => 'p. ej. ¿Qué facturas vencían el mes pasado?';

  @override
  String get memoryAskSend => 'Preguntar';

  @override
  String get memoryNotUnderstood =>
      'No lo he entendido. Puedes preguntar cosas como:';

  @override
  String get memoryExampleBill => '¿Qué facturas vencían el mes pasado?';

  @override
  String get memoryExampleWarranty =>
      '¿Tengo alguna garantía a punto de vencer?';

  @override
  String get memoryExampleAppointment => '¿Tengo citas esta semana?';

  @override
  String get memoryUnreadable =>
      'Ahora mismo no he podido leer tus registros, así que no puedo responder. Inténtalo más tarde.';

  @override
  String get memoryUnsupported =>
      'Todavía no puedo responder eso con tus registros. Los gastos, ingresos, totales y datos de salud no están incluidos.';

  @override
  String get memoryTopicBill => 'factura';

  @override
  String get memoryTopicAppointment => 'cita';

  @override
  String get memoryTopicWarranty => 'garantía';

  @override
  String get memoryPeriodAll => 'Todas las fechas';

  @override
  String get memoryPeriodToday => 'Hoy';

  @override
  String get memoryPeriodTomorrow => 'Mañana';

  @override
  String get memoryPeriodThisWeek => 'Esta semana';

  @override
  String get memoryPeriodLastWeek => 'La semana pasada';

  @override
  String get memoryPeriodThisMonth => 'Este mes';

  @override
  String get memoryPeriodLastMonth => 'El mes pasado';

  @override
  String get memoryPeriodUpcoming => 'Próximamente (de hoy a 30 días después)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Próximos $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Últimos $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Periodo: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros de $topic',
      one: '1 registro de $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Sí';

  @override
  String memoryNoneInRange(String topic) {
    return 'No tienes registros de $topic confirmados en este periodo.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Aún no has confirmado ningún registro de $topic, así que no lo sé.';
  }

  @override
  String get memoryLimitsTitle => 'Límites';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Solo se cuentan los registros que confirmaste.';

  @override
  String get memoryLimitBillNoPayment =>
      'Las facturas no guardan el estado de pago, así que no puedo decir cuáles se pagaron.';

  @override
  String get memoryLimitWarrantyEnd =>
      'La fecha guardada de una garantía se trata como su fecha de fin.';

  @override
  String get memorySourcesTitle => 'Registros de origen';

  @override
  String get memoryItemAmount => 'Importe';

  @override
  String get settingsStreakShowTitle => 'Mostrar rachas';

  @override
  String get settingsStreakShowSub =>
      'Desactivado por defecto. Un solo día perdido no rompe una racha.';

  @override
  String get settingsStreakPauseTitle => 'Pausar rachas';

  @override
  String get settingsStreakPauseSub =>
      'Los días en pausa ni rompen ni cuentan para tu racha. Desactiva para reanudar.';

  @override
  String get todayFocusTitle => 'Prioridades de Hoy';

  @override
  String get todayFocusSub => 'Elige qué va primero en Hoy';

  @override
  String get todayFocusIntro =>
      'Elige qué quieres ver primero en Hoy. Si lo dejas vacío, Hoy usa el orden general.';

  @override
  String get todayFocusAreaBills => 'Facturas';

  @override
  String get todayFocusAreaAppointments => 'Citas';

  @override
  String get todayFocusAreaWarranties => 'Garantías';

  @override
  String get todayFocusGeneralHint =>
      'Sin selección: Hoy usa el orden general.';

  @override
  String get todayFocusSave => 'Guardar';

  @override
  String get todayFocusSaved => 'Prioridades guardadas';

  @override
  String get todayFocusOnbTitle => '¿Qué debe destacar Hoy? (opcional)';

  @override
  String get nehirAxisPast => 'Pasado';

  @override
  String get nehirAxisNow => 'Ahora';

  @override
  String get nehirAxisFuture => 'Próximamente';

  @override
  String get nehirAxisDayEnd => 'Fin del día';

  @override
  String get nehirAxisTimed => 'Con hora';

  @override
  String nehirTomorrowRows(int n) {
    return 'Mañana · $n elementos';
  }

  @override
  String get nehirTomorrowNone => 'Mañana · nada planificado';

  @override
  String get nehirEmptyPlan => 'Nada planificado para hoy.';

  @override
  String get nehirSaySomething => 'Puedes decir:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => '¿Algún dispositivo cuya garantía vence pronto?';

  @override
  String get nehirMood => 'Estado de ánimo';

  @override
  String get nehirJournalHint => 'Diario… ¿qué tienes en mente?';

  @override
  String get nehirJournalSave => 'Guardar';

  @override
  String get nehirJournalSaved => 'Diario guardado';

  @override
  String get nehirJournalReadOnly =>
      'El diario solo se escribe hoy; este día es de solo lectura.';

  @override
  String get nehirJournalNone => 'No hay diario para este día.';

  @override
  String get nehirMore => 'Más';

  @override
  String get nehirArchive => 'Archivo — días pasados';

  @override
  String get nehirPrograms => 'Programas';

  @override
  String get nehirAiJournal => 'Diario con IA';

  @override
  String get nehirZReport => 'Informe Z';

  @override
  String get nehirQuickTooltip => 'Registro rápido';

  @override
  String get nehirQuickTitle => 'Registro rápido';

  @override
  String get nehirQuickNote =>
      'Entrada manual. Vía principal: cuenta o pregunta.';

  @override
  String get nehirSummaryTitle => 'Resumen del día';

  @override
  String get nehirSummaryNone => 'No hay nada registrado este día.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rutinas: $done de $total completadas';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Registros confirmados: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Agua: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Agua';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'El agua solo se puede añadir hoy.';

  @override
  String get nehirJumpTomorrow => 'Mañana';

  @override
  String get nehirJumpNextWeek => 'Próxima semana';

  @override
  String get nehirJumpNextMonth => 'Próximo mes';

  @override
  String get nehirJumpClose => 'Cerrar';

  @override
  String get nehirPrevMonth => 'Mes anterior';

  @override
  String get nehirNextMonth => 'Mes siguiente';

  @override
  String get nehirPrevWeek => 'Semana anterior';

  @override
  String get nehirNextWeek => 'Semana siguiente';

  @override
  String get nehirWeeklySummary => 'Resumen semanal';

  @override
  String get nehirMonthlyDigest => 'Resumen mensual';

  @override
  String get nehirCellToday => 'hoy';

  @override
  String get nehirAmendKeepsOld =>
      'El valor anterior queda en el historial de ediciones.';

  @override
  String get nehirAmendSaved =>
      'Corrección guardada; el valor anterior está en el historial.';

  @override
  String get nehirAmendFailed =>
      'No se pudo guardar la corrección; el registro no cambió.';

  @override
  String get nehirAmendNotForKind =>
      'Los registros de mediciones y finanzas también se escriben en otras pantallas, por eso no se pueden corregir aquí; edítalos en la pantalla correspondiente.';

  @override
  String get nehirAmendFuture =>
      'Un registro completado (recibo) no se puede mover a una fecha futura.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones hoy',
      one: '1 transacción hoy',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros de salud hoy',
      one: '1 registro de salud hoy',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas activas',
      one: '1 rutina activa',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Abre la pantalla del área existente; tus registros se quedan donde están.';

  @override
  String get importPdfFormatNote =>
      'Los estados de cuenta en PDF con texto seleccionable también se leen en tu dispositivo; los PDF escaneados no son compatibles.';

  @override
  String get importPdfNoText =>
      'No se encontró texto en este PDF. Puede ser un escaneo, y LifeOS no hace OCR.';

  @override
  String get importPdfNoRows =>
      'No se encontraron líneas con fecha y monto en este PDF.';

  @override
  String get importPdfEncrypted =>
      'Este PDF está protegido con contraseña o cifrado; quita la protección e inténtalo de nuevo.';

  @override
  String get importPdfUnreadable =>
      'No se pudo leer este PDF; el archivo podría estar dañado.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Este PDF tiene más de $max páginas; divídelo e inténtalo de nuevo.';
  }

  @override
  String get nehirChangesTitle => 'Cambios';

  @override
  String get nehirChangesPeriodLabel => 'Rango de tiempo';

  @override
  String get nehirChangesPeriodWeek => 'Última semana';

  @override
  String get nehirChangesPeriodMonth => 'Este mes';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días con registros en este rango',
      one: '1 día con registros en este rango',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Fuente: registros de mediciones';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fuente: $count días compartidos',
      one: 'Fuente: 1 día compartido',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Confianza: contada a partir de registros';

  @override
  String get nehirChangesConfStrong => 'Confianza: alta';

  @override
  String get nehirChangesConfCandidate => 'Confianza: candidata';

  @override
  String get nehirChangesRelationLabel => 'Posible relación (no causal)';

  @override
  String get nehirChangesNoDiff =>
      'Aún no hay comparación con el rango anterior; aquí solo se muestra lo que se puede contar a partir de los registros.';

  @override
  String get nehirChangesEmpty =>
      'No hay registros para mostrar en este rango. Aparecen aquí a medida que añades registros.';

  @override
  String get nehirChangesMismatchLabel => 'Inconsistencia';

  @override
  String get lifeStringsChatAdd => 'Añadir en el chat';

  @override
  String get lifeStringsChatReply => 'Responder en el chat';

  @override
  String get lifeStringsChatFix => 'Corregir en el chat';

  @override
  String get lifeStringsChatAsk => 'Preguntar en el chat';

  @override
  String get lifeStringsNotMedical => 'Esto no es un consejo médico.';

  @override
  String get lifeStringsNotInvestment => 'Esto no es un consejo de inversión.';

  @override
  String get lifeStringsCorrelationNote =>
      'Los patrones son correlaciones, no causas. No es un diagnóstico ni un consejo, solo una señal que vale la pena observar.';

  @override
  String get lifeStringsToday => 'Hoy';

  @override
  String get lifeStringsGoalsLabel => 'Metas de hoy';

  @override
  String get lifeStringsSearch => 'Buscar';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tareas completadas: $pct %';
  }

  @override
  String get lifeStringsTasksName => 'Tareas diarias';

  @override
  String get lifeStringsWaterName => 'Agua';

  @override
  String get lifeStringsCaloriesIn => 'Calorías consumidas';

  @override
  String lifeStringsTasksValue(int done, int total) {
    return '$done / $total tareas';
  }

  @override
  String get lifeStringsRoutines => 'Rutinas';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total completadas';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Aún no hay rutinas.';

  @override
  String get lifeStringsTasksTitle => 'Tareas de hoy';

  @override
  String get lifeStringsDiscover => 'Descubrir';

  @override
  String lifeStringsAreaCount(int n) {
    return '$n áreas';
  }

  @override
  String get lifeStringsInsights => 'Perspectivas';

  @override
  String get lifeStringsPatternsTag => 'Patrón';

  @override
  String get lifeStringsInsightTag => 'Perspectiva';

  @override
  String get lifeStringsSuggestionTag => 'Sugerencia';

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
  String get financeForecastTitle => 'Próximos 30/90 días';

  @override
  String get financeForecastRowSub => 'Estimación a partir de tus registros';

  @override
  String get financeForecastRange30 => '30 días';

  @override
  String get financeForecastRange90 => '90 días';

  @override
  String get financeForecastLoad => 'Suscripciones y facturas';

  @override
  String get financeForecastIncome => 'Ingresos previstos';

  @override
  String get financeForecastVar => 'Gasto cotidiano estimado';

  @override
  String get financeForecastNet => 'Neto';

  @override
  String financeForecastSkipped(int count) {
    return 'Sin incluir en la estimación: $count (sin fecha o periodo utilizable)';
  }

  @override
  String get financeForecastEmptyTitle => 'Aún no hay nada que estimar';

  @override
  String get financeForecastEmptyBody =>
      'Añade suscripciones o ingresos con fecha de cobro y unos días de gastos, y aquí aparecerá una estimación.';

  @override
  String get financeForecastDisclaimer =>
      'Es una estimación, no una certeza. Se basa en tus registros guardados y en tus gastos pasados.';

  @override
  String get financeForecastError => 'No se pudo cargar la estimación.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Rango probable: de $low a $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Un rango basado en tus gastos cotidianos de los últimos 90 días. Es una estimación, la realidad puede variar.';

  @override
  String get chatClose => 'Cerrar chat';

  @override
  String get chatGuide =>
      'Escribe, di o fotografía lo que hiciste hoy; LifeOS lo registra. Aquí también puedes preguntar sobre tus registros.';

  @override
  String get chatHint => 'Mensaje';

  @override
  String get chatHintAiOff => 'Escribe ahora; se procesa después';

  @override
  String get chatAiOffTitle => 'La IA está desactivada ahora';

  @override
  String get chatAiOffBody =>
      'Guardé lo que escribiste como nota. Cuando la IA esté activada, la convertiré en un registro y te pediré tu aprobación.';

  @override
  String chatPending(int n) {
    return '$n nota(s) pendiente(s)';
  }

  @override
  String chatPendingReady(int n) {
    return 'La IA está activada. ¿Convierto tus $n nota(s) pendiente(s) en registros?';
  }

  @override
  String get chatProcessNow => 'Procesar ahora';

  @override
  String get chatAdd => 'Añadir';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Recibo';

  @override
  String get chatGallery => 'Galería';

  @override
  String get chatPhotoReceived =>
      'Recibí tu foto. Leer registros desde imágenes aún no está conectado; dime qué muestra y lo registro.';

  @override
  String get chatPhotoLost =>
      'No se pudo conservar una foto que elegiste antes de que se cerrara la app. Vuelve a elegirla si aún la necesitas.';

  @override
  String get chatTemporaryStart => 'Iniciar un chat temporal';

  @override
  String get chatTemporaryEnd => 'Terminar el chat temporal';

  @override
  String get chatTemporaryBanner =>
      'Chat temporal: cuando sales, no queda nada de él en este teléfono. Lo que guardas tú queda, sin estas palabras.';

  @override
  String get chatTemporaryToPhone =>
      'Tus palabras no van a nadie: solo se leen en este teléfono.';

  @override
  String get chatTemporaryToAi =>
      'Tus palabras van a la IA en línea solo cuando lo aceptas para cada mensaje. El servidor de LifeOS no guarda texto ni una huella de él; para tu límite diario guarda solo, de cada solicitud, la cuenta, el identificador, la sesión, la hora, el tipo, el plan, la lista de precios, la longitud en tokens, el costo y si terminó.';

  @override
  String get chatTemporaryNotKept =>
      'No se guardó: un chat temporal no guarda nada para después. Dilo de nuevo en un chat normal si quieres guardarlo.';

  @override
  String get chatVoiceStart => 'Dictar';

  @override
  String get chatVoiceStop => 'Dejar de escuchar';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatCandidates(int n) {
    return 'Encontré $n registro(s). Los guardaré cuando lo apruebes:';
  }

  @override
  String get chatApprove => 'Aprobar';

  @override
  String get chatFix => 'Editar';

  @override
  String chatApplied(int n) {
    return '$n registro(s) guardado(s).';
  }

  @override
  String get chatNothingApplied =>
      'No se pudo guardar nada. Tu texto sigue ahí; puedes intentarlo de nuevo.';

  @override
  String get chatFixHint => 'Edita el mensaje y envíalo de nuevo.';

  @override
  String get chatFixKeptPending =>
      'El cuadro tiene texto; tu nota pendiente se conservó.';

  @override
  String get chatDeleteNote => 'Eliminar nota';

  @override
  String get chatNoRecords =>
      'No pude convertirlo en un registro. ¿Puedes añadir un poco más de detalle?';

  @override
  String get chatThinking => 'Pensando…';

  @override
  String get chatUnknownRow => 'No se entendió';

  @override
  String get chatSaveFailed =>
      'No pude guardar la nota. Tu texto sigue ahí; inténtalo de nuevo.';

  @override
  String get chatTwinSkipped =>
      'Ya existe un registro similar; no se añadió de nuevo.';

  @override
  String get chatFailedBeforeWrite => 'No se pudo procesar. No se guardó nada.';

  @override
  String get chatKindWater => 'agua';

  @override
  String get chatKindSleep => 'sueño';

  @override
  String get chatKindExpense => 'gasto';

  @override
  String get chatKindIncome => 'ingreso';

  @override
  String get chatKindMood => 'ánimo';

  @override
  String get chatKindRecord => 'registro';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '\$120 supermercado';

  @override
  String get chatExampleIncome => '\$3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Necesito la cantidad exacta para registrarlo ($names). No se guardó ningún registro; ¿puedes escribirlo de nuevo con la cantidad? Ejemplo: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Escribiste: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'La redacción parece incierta (¿negada, pasada o futura?). Revisa el texto original y aprueba solo si es correcto.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (no se escribió unidad; se guarda como $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valor de laboratorio: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: no se escribió valor';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: el número no es claro (¿separador decimal?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: la unidad no es $unit; no convierto unidades';
  }

  @override
  String chatAskLab(String parts) {
    return 'Un registro de laboratorio necesita un valor y una unidad claros. No se guardó nada. $parts. Ejemplo: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'mañana';

  @override
  String get chatTimingNoon => 'mediodía';

  @override
  String get chatTimingEvening => 'noche';

  @override
  String get chatMedKindSupplement => 'Suplemento';

  @override
  String get chatMedKindMedication => 'Medicamento';

  @override
  String get chatFreqWeekly => 'semanal';

  @override
  String get chatFreqDaily => 'diario';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plan de $kind: $name · $dose · $freq$timing · inicio: hoy';
  }

  @override
  String chatMedExists(String name) {
    return '$name ya está en tu plan; no se añadió de nuevo.';
  }

  @override
  String get chatHabitFreqDaily => 'a diario';

  @override
  String chatHabitFreqWeekly(int n) {
    return '$n días a la semana';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Nuevo hábito: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'El hábito $name ya existe; no se añadió de nuevo.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Hábito cumplido: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name ya está marcado hoy; no escribí nada.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nueva meta: $title · valor objetivo: $target · área: vida';
  }

  @override
  String chatGoalExists(String title) {
    return 'La meta $title ya está en el plan; no se añadió de nuevo.';
  }

  @override
  String get chatGoalNoPlan =>
      'No hay un plan trimestral activo; crea uno primero (p. ej., create 2026 Q4 plan). No escribí nada.';

  @override
  String get chatGoalPlanFull =>
      'El plan activo ya tiene 4 metas; no añadí otra.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plan trimestral: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'ene–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'abr–jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'jul–sep $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'oct–dic $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Ya existe un plan para $title (o uno que se solapa); no se añadió de nuevo.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Diario de gratitud (hoy, línea $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'El diario de gratitud de hoy ya tiene 3 líneas; no sobrescribí.';

  @override
  String get chatGratitudeExists =>
      'Esa línea ya está en el diario de gratitud de hoy; no se añadió de nuevo.';

  @override
  String chatMixedLife(String parts) {
    return 'Hay más de una entrada en un solo mensaje; no escribí ninguna. Envíalas por separado: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: no se escribió la dosis';
  }

  @override
  String get chatAskMedNoName => 'no se escribió el nombre';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: no se escribió la frecuencia (a diario / semanal)';
  }

  @override
  String get chatAskHabitNoName => 'no se escribió el nombre del hábito';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: ¿cuántos días a la semana (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'no encontré un hábito con ese nombre';

  @override
  String get chatAskGoalNoName => 'no se escribió el nombre de la meta';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: el valor objetivo no está escrito como un solo número (p. ej., 12 libros)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      '¿qué trimestre? (p. ej., create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'no se escribió el texto de gratitud (p. ej., gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Faltan algunos datos. No se guardó nada. $parts. Ejemplo: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: piensa en el último mes. Haré 10 preguntas; responde a cada una con un número del 0 al 4 o con las palabras ($scale). Escribe \"cancel\" para parar. Esto no es un diagnóstico ni una interpretación médica.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pregunta $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'No pude leer eso como una respuesta; no se guardó nada. Escribe un número del 0 al 4 o una de las opciones. Repito la misma pregunta.';

  @override
  String get chatPssCancelled => 'PSS-10 cancelado. No se guardó nada.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 completado. Total: $total/40. Lo guardaré cuando lo apruebes:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Ítem $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (los ítems 4, 5, 7 y 8 se puntúan al revés)';
  }

  @override
  String get chatEditKindMed => 'plan de medicamento/suplemento';

  @override
  String get chatEditKindHabit => 'hábito';

  @override
  String get chatEditKindGoal => 'meta';

  @override
  String get chatEditKindGratitude => 'línea de gratitud';

  @override
  String get chatEditKindWater => 'registro de agua';

  @override
  String get chatEditKindSleep => 'registro de sueño';

  @override
  String get chatEditKindExpense => 'registro de gasto';

  @override
  String get chatEditKindIncome => 'registro de ingreso';

  @override
  String get chatEditKindMood => 'registro de ánimo';

  @override
  String get chatEditKindLab => 'registro de laboratorio';

  @override
  String get chatEditKindPlan => 'plan trimestral';

  @override
  String get chatEditAnyKind => 'registro editable';

  @override
  String get chatEditBulk =>
      'No elimino en bloque. Nombra un registro (p. ej., “delete the last medication”) o borra todos los datos en Ajustes. No eliminé nada.';

  @override
  String get chatEditLastUntracked =>
      'El último registro que escribí es de un tipo que no puedo eliminar desde el chat (agua, sueño, gasto, ánimo, laboratorio…); no eliminé ningún otro. Elimínalo en su pantalla. No cambié nada.';

  @override
  String get chatEditMulti =>
      'Mencionaste más de un tipo; ¿cuál? Indica un solo tipo. No cambié nada.';

  @override
  String get chatEditNeedKind =>
      '¿Qué debo corregir? Indica el tipo (p. ej., “make the goal 12”, “make the dose 10 mg”). No cambié nada.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'No puedo eliminar $kind desde el chat: se escribe en varios lugares y no se puede revertir con seguridad. Elimínalo en su pantalla. No cambié nada.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'No puedo corregir $kind desde el chat: se escribe en varios lugares y no se puede revertir con seguridad. Corrígelo en su pantalla. No cambié nada.';
  }

  @override
  String chatEditNone(String kind) {
    return 'No encontré ningún elemento ($kind) que haya escrito desde el chat en esta sesión. No cambié nada.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Hay más de un registro; ¿cuál elimino? Responde con un número o nombre (o “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Hay más de un registro; ¿cuál corrijo? Responde con un número o nombre (o “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'No entendí la elección; no cambié nada. Dímelo de nuevo si quieres.';

  @override
  String get chatEditCancelled => 'De acuerdo, cancelado; no cambié nada.';

  @override
  String get chatEditChanged =>
      'Ese registro ya no existe o cambió desde entonces; no lo toqué.';

  @override
  String get chatEditHabitHasLogs =>
      'Este hábito tiene días marcados; eliminarlo los borraría de forma irreversible. Elimínalo desde la pantalla de Hábitos. No lo toqué.';

  @override
  String get chatEditGoalProgress =>
      'Esta meta tiene progreso; eliminarla lo borraría. Elimínala desde la pantalla de Metas. No la toqué.';

  @override
  String get chatEditNeedDose =>
      'Escribe la nueva dosis con su unidad (p. ej., “make the dose 10 mg”). No cambié nada.';

  @override
  String get chatEditNeedNumber =>
      'Escribe el nuevo valor como un solo número (p. ej., “make the goal 12”). No cambié nada.';

  @override
  String get chatEditDeleteTitle =>
      '¿Confirmas que elimine este registro? No se puede deshacer:';

  @override
  String get chatEditFixTitle => '¿Confirmas este cambio?';

  @override
  String get chatConfirmDelete => 'Eliminar';

  @override
  String get chatConfirmFix => 'Cambiar';

  @override
  String get chatCancelEdit => 'Cancelar';

  @override
  String get chatDeletedOk => 'Eliminado.';

  @override
  String get chatFixedOk => 'Cambiado.';

  @override
  String get chatEditNotDone =>
      'No cambió nada: el registro ya no existe o cambió desde entonces.';

  @override
  String chatDelRow(String item) {
    return 'Se eliminará: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Datos de salud: se eliminan de forma permanente de tu plan de medicación. Esto no es consejo médico; habla con tu médico antes de dejar un medicamento.';

  @override
  String get chatDelTracesRow =>
      'Todo lo derivado de él (totales del día, registros vinculados) se elimina junto. No se puede deshacer.';

  @override
  String get chatEditBlocked =>
      'No eliminé nada: en el mismo registro hay una nota o factores tuyos. Elimínalo desde su pantalla.';

  @override
  String get chatEraseUnfinished =>
      'La eliminación empezó, pero no terminó. El resto continuará la próxima vez que se abra la app.';

  @override
  String get chatEraseNotStarted =>
      'No pude empezar a eliminar; no se eliminó nada. Puedes intentarlo de nuevo.';

  @override
  String get chatEraseGone =>
      'Este registro ya no existe o ha cambiado desde entonces.';

  @override
  String chatFixRow(String item, String to) {
    return 'Cambiará: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Película / serie';

  @override
  String get chatLifestyleCatRead => 'Libro';

  @override
  String get chatLifestyleCatPlay => 'Juego';

  @override
  String get chatLifestyleCatHobby => 'Pasatiempo';

  @override
  String get chatLifestyleStatusDone => 'terminado';

  @override
  String get chatLifestyleStatusProgress => 'en curso';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lista de estilo de vida: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '«$title» ya está en tu lista de estilo de vida; no la añadí de nuevo.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'No entendí el título, así que no guardé nada. Ejemplo: vi Severance · empecé a leer Dune · pasatiempo: ajedrez';

  @override
  String get chatEditKindLifestyle => 'registro de estilo de vida';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'No puedo editar un registro de estilo de vida desde el chat. Elimínalo y vuelve a añadirlo con los datos correctos. No cambié nada.';

  @override
  String get backupFileUnusable =>
      'No se pudo usar este archivo de copia de seguridad. Revise el archivo e inténtelo de nuevo.';

  @override
  String get fullExportRowTitle => 'Descargar todos mis datos (legibles)';

  @override
  String get fullExportIntro =>
      'Obtenga un archivo ZIP con todos sus datos en archivos simples y legibles. Sirve para leer sus datos y llevarlos a otro lugar; no se puede restaurar en la app.';

  @override
  String get fullExportWarning =>
      'Este archivo no está cifrado. Contiene sus datos de salud y finanzas. Tenga cuidado con dónde lo guarda y a quién se lo envía.';

  @override
  String get fullExportButton => 'Crear y compartir el archivo';

  @override
  String get fullExportWorking => 'Preparando su archivo…';

  @override
  String get fullExportError =>
      'No se pudo crear el archivo. No se cambió nada. Inténtelo de nuevo.';

  @override
  String get fullExportReadme =>
      'LifeOS - exportación legible de todos sus datos\n===============================================\nEste ZIP es una copia simple y SIN CIFRAR de sus datos, hecha para que pueda leerlos y llevarlos a otro lugar. Contiene información de salud y finanzas: guárdelo con cuidado.\n- manifest.json enumera cada archivo, su cantidad de filas y lo que se dejó fuera y por qué.\n- db/<tabla>.json: un arreglo JSON por cada tabla de la base de datos.\n- boxes/<caja>.json: un arreglo JSON de pares de clave y valor por cada caja de almacenamiento de la app.\n- Los secretos, las claves, las cachés y los registros del sistema NO están incluidos (vea el manifiesto).\n- Este archivo no se puede restaurar en la app. Para eso use el archivo de traslado cifrado.\n';

  @override
  String get consentTitle => 'Permisos';

  @override
  String get consentRequiredBadge => 'Necesario para esta solicitud';

  @override
  String get consentAiTitle => 'Envío a la IA';

  @override
  String get consentAiBody =>
      'El texto que escribes se envía a través del servidor de LifeOS al proveedor de IA para responderte o convertirlo en registros. Puede incluir datos de salud u otra información sensible que escribiste, y se procesa en Estados Unidos. Una vez enviado, no se puede recuperar.';

  @override
  String get consentAiGrant => 'Permitir el envío a la IA';

  @override
  String get consentAiWithdraw => 'Retirar el permiso de IA';

  @override
  String get consentAiReconsent => 'Confirmar de nuevo el permiso de IA';

  @override
  String get consentHealthTitle => 'Datos de salud';

  @override
  String get consentHealthBody =>
      'Permites que los datos de tu plataforma de salud se procesen en la app.';

  @override
  String get consentHealthGrant => 'Permitir datos de salud';

  @override
  String get consentHealthWithdraw => 'Retirar el permiso de salud';

  @override
  String get consentHealthReconsent => 'Confirmar de nuevo el permiso de salud';

  @override
  String get consentCrashTitle => 'Informes de fallos';

  @override
  String get consentCrashBody =>
      'Cuando la app falla, se envía un informe técnico sin contenido personal.';

  @override
  String get consentCrashGrant => 'Permitir informes de fallos';

  @override
  String get consentCrashWithdraw => 'Retirar el permiso de informes de fallos';

  @override
  String get consentCrashReconsent =>
      'Confirmar de nuevo el permiso de informes de fallos';

  @override
  String get consentExternalTitle => 'Acceso externo de IA';

  @override
  String get consentExternalBody =>
      'Permites que una herramienta de IA externa acceda a los resúmenes que elijas.';

  @override
  String get consentExternalGrant => 'Permitir el acceso externo';

  @override
  String get consentExternalWithdraw => 'Retirar el permiso de acceso externo';

  @override
  String get consentExternalReconsent =>
      'Confirmar de nuevo el permiso de acceso externo';

  @override
  String get consentNotNow => 'Ahora no';

  @override
  String get consentStatusNotAsked => 'Desactivado';

  @override
  String get consentStatusGranted => 'Activado';

  @override
  String get consentStatusWithdrawn => 'Retirado';

  @override
  String get consentStatusNeedsReconsent =>
      'El texto cambió, confirma de nuevo';

  @override
  String get consentStatusOtherAccount => 'Desactivado para esta cuenta';

  @override
  String get consentScopeFinance => 'Textos de finanzas';

  @override
  String get consentScopeRelationships => 'Notas de relaciones';

  @override
  String get consentAiTasksTitle => 'Funciones de IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Registros desde el diario';

  @override
  String get consentTaskMetricsExtract => 'Registros desde las mediciones';

  @override
  String get consentTaskOpen => 'Activado';

  @override
  String get consentTaskClosed => 'Desactivado';

  @override
  String get consentExtractionNeedsBoth =>
      'Esta función necesita juntos el permiso de salud y el de finanzas; si falta uno, queda desactivada.';

  @override
  String get consentGrantFinance => 'Permitir textos de finanzas';

  @override
  String get consentGrantRelationships => 'Permitir notas de relaciones';

  @override
  String get consentOutcomeSignedOut =>
      'Primero inicia sesión para usar este permiso.';

  @override
  String get consentOutcomeStorageFailed =>
      'No se pudo guardar la decisión; el permiso no se activó.';

  @override
  String get consentOutcomeServerPending =>
      'Guardado, pero no llegó al servidor; se reintentará al reabrir la app, al volver a iniciar sesión o al abrir esta pantalla.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'El permiso se desactivó pero no se pudo guardar el registro; vuelve a comprobarlo al reabrir la app.';

  @override
  String get privacyConsentCardTitle => 'Permisos';

  @override
  String get privacyConsentCardBody =>
      'Mira y cambia lo que LifeOS puede hacer con la IA, los datos de salud, los informes de fallos y el acceso externo. Cada permiso es independiente y sigue desactivado hasta que lo actives.';

  @override
  String get privacyConsentCardButton => 'Administrar permisos';

  @override
  String get appFailureNetworkWhat =>
      'No tienes conexión, así que no se pudo llegar a internet.';

  @override
  String get appFailureNetworkSafe =>
      'Tus datos están seguros en este dispositivo.';

  @override
  String get appFailureNetworkAction =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get appFailureSessionWhat => 'Tu sesión ha terminado.';

  @override
  String get appFailureSessionSafe =>
      'No se perdió nada de lo que guardaste aquí.';

  @override
  String get appFailureSessionAction =>
      'Inicia sesión de nuevo para continuar.';

  @override
  String get appFailureRateLimitedWhat =>
      'Demasiadas solicitudes en poco tiempo.';

  @override
  String get appFailureRateLimitedSafe =>
      'Tus datos están seguros en este dispositivo.';

  @override
  String get appFailureRateLimitedAction =>
      'Espera un momento e inténtalo de nuevo.';

  @override
  String get appFailureConflictWhat =>
      'Esto cambió en otro lugar al mismo tiempo.';

  @override
  String get appFailureConflictSafe =>
      'Las dos versiones chocaron; la versión de este dispositivo sigue ahí.';

  @override
  String get appFailureConflictAction =>
      'Recarga para ver la última versión y vuelve a hacer tu cambio si hace falta.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'No pudimos confirmar si la operación se completó.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Tu registro sigue en este dispositivo.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Revisa tu lista antes de repetirlo; puede que ya esté guardado.';

  @override
  String get appFailureStorageWhat =>
      'Este dispositivo no pudo leer ni escribir su almacenamiento protegido.';

  @override
  String get appFailureStorageSafe => 'No borramos nada.';

  @override
  String get appFailureStorageAction =>
      'Libera espacio o reinicia la app e inténtalo de nuevo.';

  @override
  String get appFailureValidationWhat => 'Algunos datos no son válidos.';

  @override
  String get appFailureValidationSafe =>
      'Todavía no se guardó nada y no se perdió nada.';

  @override
  String get appFailureValidationAction =>
      'Corrige los datos e inténtalo de nuevo.';

  @override
  String get appFailureUnknownWhat => 'Algo inesperado salió mal.';

  @override
  String get appFailureUnknownSafe =>
      'No se borró nada; puede que tu último cambio no se haya guardado.';

  @override
  String get appFailureUnknownAction =>
      'Reinicia la app. Si sigue pasando, contacta a soporte.';

  @override
  String get consentCardTitle => 'Se necesita permiso';

  @override
  String consentCardBody(String classes) {
    return 'Esta solicitud incluye datos de estas áreas: $classes. Para enviarla hace falta tu permiso.';
  }

  @override
  String get consentCardOpen => 'Abrir permisos';

  @override
  String get consentCardClassNormal => 'general';

  @override
  String get consentCardClassHealth => 'salud';

  @override
  String get consentCardClassFinance => 'finanzas';

  @override
  String get consentCardClassRelationships => 'relaciones';

  @override
  String get settingsGroupAccount => 'Cuenta';

  @override
  String get settingsGroupMyData => 'Mis datos';

  @override
  String get settingsGroupPrivacyConsent => 'Privacidad y consentimiento';

  @override
  String get settingsGroupAppearanceLanguage => 'Apariencia e idioma';

  @override
  String get settingsGroupSubscription => 'Suscripción';

  @override
  String get nehirTabToday => 'Hoy';

  @override
  String get nehirTabDiscover => 'Descubrir';

  @override
  String get nehirTabInsights => 'Análisis';

  @override
  String get nehirTabMe => 'Yo';

  @override
  String get nehirZoomLabel => 'Vista';

  @override
  String get nehirZoomDay => 'Día';

  @override
  String get nehirZoomWeek => 'Semana';

  @override
  String get nehirZoomMonth => 'Mes';

  @override
  String get nehirTodayButton => 'Hoy';

  @override
  String get nehirGoToDate => 'Ir a la fecha';

  @override
  String get nehirPastInfo =>
      'Día pasado: solo lectura. Completar/Omitir solo está disponible para hoy.';

  @override
  String get nehirFutureInfo =>
      'Día futuro: solo lectura. Completar/Omitir solo está disponible para hoy.';

  @override
  String get nehirStatusPlanned => 'Planificado';

  @override
  String get nehirStatusDetected => 'Detectado · pendiente de confirmación';

  @override
  String get nehirStatusConfirmed => 'Confirmado';

  @override
  String get nehirStatusDone => 'Hecho';

  @override
  String get nehirStatusDevice => 'Del dispositivo';

  @override
  String get nehirStatusSkipped => 'Omitido';

  @override
  String get nehirStatusPrefix => 'Estado';

  @override
  String get nehirComplete => 'Completar';

  @override
  String get nehirSkip => 'Omitir';

  @override
  String get nehirGroupUntimed => 'Cualquier hora';

  @override
  String get nehirEmptyDay => 'No hay nada registrado para este día';

  @override
  String get nehirEmptyDayHint =>
      'Aparece aquí cuando añades una rutina o confirmas un registro.';

  @override
  String get nehirEmptyWeek => 'No hay nada registrado esta semana';

  @override
  String get nehirLoadError => 'No se pudieron leer los registros';

  @override
  String get nehirSourceManual => 'Introducido por ti';

  @override
  String get nehirSourceImport => 'Importado';

  @override
  String get nehirSourceHealth => 'Datos de salud';

  @override
  String get nehirSourceCalendar => 'Calendario';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Extraído del texto';

  @override
  String get nehirSourcePrefix => 'Origen';

  @override
  String get nehirRoutineSource => 'Rutina';

  @override
  String get nehirAreasTitle => 'Áreas';

  @override
  String get nehirAreaFinance => 'Finanzas';

  @override
  String get nehirAreaHealth => 'Salud';

  @override
  String get nehirAreaEducation => 'Estudios y trabajo';

  @override
  String get nehirAreaLife => 'Vida';

  @override
  String get nehirAreaAssets => 'Bienes';

  @override
  String get nehirKindExpense => 'Gasto';

  @override
  String get nehirKindIncome => 'Ingreso';

  @override
  String get nehirKindWater => 'Agua';

  @override
  String get nehirKindSleep => 'Sueño';

  @override
  String get nehirKindCaffeine => 'Cafeína';

  @override
  String get nehirKindWorkout => 'Entrenamiento';

  @override
  String get nehirKindSteps => 'Pasos';

  @override
  String get nehirKindMood => 'Ánimo';

  @override
  String get nehirKindBill => 'Factura';

  @override
  String get nehirKindAppointment => 'Cita';

  @override
  String get nehirKindWarranty => 'Garantía';

  @override
  String get nehirKindReceipt => 'Recibo';

  @override
  String get nehirKindUnknown => 'No reconocido';

  @override
  String get nehirInputHint => 'Cuenta o pregunta…';

  @override
  String get nehirSend => 'Enviar';

  @override
  String get nehirNotUnderstood =>
      'No lo he entendido. Escribe un registro (p. ej. \"450 TL at the market today\") o una pregunta (p. ej. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'No puedo responder eso con tus registros locales. Solo puedes preguntar por facturas, citas y garantías confirmadas.';

  @override
  String get nehirClose => 'Cerrar';

  @override
  String get nehirAnswerSources => 'Registros de origen';

  @override
  String get nehirAskedLabel => 'Tu pregunta';

  @override
  String get nehirNoWriteNote => 'La pregunta no se guardó.';

  @override
  String nehirPendingTitle(int n) {
    return '$n pendientes de confirmación';
  }

  @override
  String get nehirPendingNote =>
      'Los borradores no son registros: hasta que los confirmes, no entran en ningún resumen. Se conservan al cerrar la app.';

  @override
  String get nehirUnderstood => 'Lo que entendí';

  @override
  String get nehirFieldKind => 'Tipo';

  @override
  String get nehirFieldAmount => 'Importe';

  @override
  String get nehirFieldDate => 'Fecha';

  @override
  String get nehirDateMissing => '¿Fecha? (sin elegir)';

  @override
  String get nehirDateAskHint =>
      'Este tipo necesita una fecha; elígela con Corregir.';

  @override
  String get nehirDateIsSelectedDay => 'día seleccionado';

  @override
  String get nehirTimeNote =>
      'La hora no se guarda por separado; queda en el texto original.';

  @override
  String get nehirConfirm => 'Confirmar';

  @override
  String get nehirFix => 'Corregir';

  @override
  String get nehirDiscard => 'Descartar';

  @override
  String get nehirCheckedLabel => 'Lo revisé, es correcto';

  @override
  String get nehirLowConfidence =>
      'Confianza baja: revisa el importe y la fecha.';

  @override
  String get nehirDetectedNotDone =>
      'Solo detectado; no es un registro hasta que lo confirmes.';

  @override
  String get nehirTwinTitle => 'Ya existe un registro similar.';

  @override
  String get nehirTwinAdd => 'Añadir de todos modos';

  @override
  String get nehirSavedDuplicate =>
      'Este registro ya existía; no se volvió a escribir.';

  @override
  String get nehirRejectedWrite =>
      'No se pudo guardar (valor no válido). No se guardó nada.';

  @override
  String get nehirCurrencyMismatch =>
      'La moneda no coincide con tu perfil; no se guardó nada.';

  @override
  String get nehirCurrencyUnclear =>
      'Moneda no reconocida (admitidas: TRY, USD, EUR); no se guardará. Usa Corregir para cambiar el texto.';

  @override
  String nehirCurrencyMismatchDetail(String textCode, String profileCode) {
    return 'Tu texto dice $textCode y tu perfil usa $profileCode; no se guarda sin cambiar la unidad. Usa Corregir para cambiar el importe o el texto.';
  }

  @override
  String get nehirWriteError => 'Ocurrió un error; el registro se revirtió.';

  @override
  String get nehirSavedOk => 'Guardado.';

  @override
  String get nehirFutureMeasureNote =>
      'No hay registros en un día futuro, solo planes: un gasto o una medición real no se guarda en un día futuro. Elige hoy o un día pasado.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Se guardará el $target.';
  }

  @override
  String get nehirFixTitle => 'Corregir el registro';

  @override
  String get nehirAmountField => 'Importe / valor';

  @override
  String get nehirPickDate => 'Elegir fecha';

  @override
  String get nehirSave => 'Guardar';

  @override
  String get nehirInvalidAmount => 'Introduce un número válido.';

  @override
  String get nehirDetailTitle => 'Detalles del registro';

  @override
  String get nehirDetailRaw => 'Texto original';

  @override
  String get nehirDetailConfirmedAt => 'Confirmado el';

  @override
  String get nehirDetailConfidence => 'Confianza';

  @override
  String get nehirDetailEdits => 'Historial de correcciones';

  @override
  String get nehirDetailNoEdits => 'Sin correcciones';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'sin registros',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Inténtalo de nuevo en unos $seconds segundos.',
      one: 'Inténtalo de nuevo en 1 segundo aproximadamente.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Inténtalo de nuevo en unos $minutes minutos.',
      one: 'Inténtalo de nuevo en 1 minuto aproximadamente.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Una pregunta';

  @override
  String smartQuestionShift(String metric) {
    return 'Hoy “$metric” se ve distinto de lo habitual. Se puede añadir una nota en el chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Hoy todavía no hay ningún registro de “$metric”, aunque casi todos los días lo hay. Se puede añadir en el chat.';
  }

  @override
  String get smartQuestionAnswer => 'Abrir el chat';

  @override
  String get smartQuestionDismiss => 'Ahora no';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric hoy';
  }

  @override
  String get guestMemoryTitle =>
      '¿Mover la memoria del espacio de invitado a tu cuenta?';

  @override
  String get guestMemoryWhat =>
      'Mientras usabas este teléfono sin iniciar sesión, LifeOS creó una memoria en el espacio de invitado: notas de tus registros, los vínculos entre ellas, y datos y análisis sobre ti.';

  @override
  String guestMemoryCount(int count) {
    return 'Elementos que se pueden mover: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Elementos que se quedan en el espacio de invitado porque tu cuenta ya tiene su propio registro de lo mismo o su memoria está llena: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Destino: esta cuenta';

  @override
  String guestMemoryToAccount(String account) {
    return 'Destino: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Si los mueves, pertenecerán solo a esta cuenta y saldrán del espacio de invitado. Esto no se puede deshacer.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Si los mantienes separados, nada cambia. Puedes moverlos más tarde en Configuración, en “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Los registros de dinero se quedan en el espacio de invitado en ambos casos. Los datos sobre dinero que están en la memoria se mueven con ella.';

  @override
  String get guestMemoryRecordsHere =>
      'Si en el espacio de invitado había un perfil, un diario o registros de salud, ya pertenecen a esta cuenta.';

  @override
  String get guestMemoryRecordsStay =>
      'El perfil, el diario y los registros de salud del espacio de invitado se quedan ahí.';

  @override
  String get guestMemoryKeep => 'Mantener separados';

  @override
  String get guestMemoryMove => 'Mover a mi cuenta';

  @override
  String get guestMemoryMoved =>
      'La memoria del espacio de invitado ya está en tu cuenta.';

  @override
  String get guestMemoryUnfinished =>
      'El traslado aún no termina. LifeOS lo completará por sí solo.';

  @override
  String get guestMemoryNotMoved =>
      'No se movió nada. Puedes intentarlo de nuevo en Configuración.';

  @override
  String get guestMemoryCardTitle => 'Memoria en el espacio de invitado';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price al mes';
  }

  @override
  String get pw2TermsRenewal =>
      'Se renueva automáticamente cada mes hasta que canceles.';

  @override
  String get pw2TermsTrialEnd =>
      'Si la tienda te ofrece una prueba gratuita, al terminar pasa a ser una suscripción mensual de pago, salvo que canceles a tiempo: al menos 24 horas antes del final en App Store, o antes del final en Google Play.';

  @override
  String get pw2TermsCancel =>
      'Puedes cancelar en cualquier momento en Suscripciones, en App Store o Google Play. Desinstalar la app no cancela la suscripción.';

  @override
  String get pw2TermsImmediateStart =>
      'Al comprar, pides que Premium comience de inmediato. En los casos previstos por la ley, es posible que después ya no puedas ejercer el derecho de desistimiento. Quedan a salvo tus derechos imperativos.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Hasta $count solicitudes de IA por día.';
  }

  @override
  String get rk1Title => 'Su código de recuperación';

  @override
  String get rk1Why =>
      'Con este código puede abrir sus datos sincronizados en un teléfono nuevo, aunque ya no tenga el anterior.';

  @override
  String get rk1Keep =>
      'Escriba el código en papel y guárdelo en un lugar que no sea su teléfono. También sirve un gestor de contraseñas que pueda abrir sin este teléfono.';

  @override
  String get rk1Avoid =>
      'No haga una captura de pantalla, no guarde el código en una nota de este teléfono y no se lo envíe a nadie. Nadie de nuestro equipo se lo pedirá nunca.';

  @override
  String get rk1Lost =>
      'Si pierde el código, pero sus datos todavía se abren en uno de sus teléfonos, cree allí un código nuevo. Si tampoco tiene un teléfono así, nadie podrá abrir sus datos sincronizados, ni siquiera nosotros.';

  @override
  String get rk1Seen =>
      'Si otra persona pudo haber visto el código, cree uno nuevo de inmediato y cambie la contraseña de su cuenta. El código anterior puede seguir funcionando durante al menos una semana, pero solo junto con el acceso a su cuenta. Si alguien ya copió sus datos, ya no es posible retirar esa copia.';

  @override
  String get rk1Confirm =>
      'Ingrese el código una vez más para que podamos comprobar que lo anotó bien. La sincronización comienza solo después de eso.';

  @override
  String get rk1Invalid =>
      'Eso no parece un código de recuperación. Revíselo e inténtelo de nuevo.';

  @override
  String get rk1Newer =>
      'Este código se creó con una versión más reciente de LifeOS. Actualice la app en este teléfono e inténtelo de nuevo.';

  @override
  String get syncNeedsPairing =>
      'Tu cuenta ya tiene datos cifrados. Para abrirlos en este teléfono, apruébalo desde un teléfono que ya se sincroniza o ingresa tu código de recuperación. No se cambió ni se envió nada.';

  @override
  String get syncRootConflict =>
      'Este teléfono tiene una clave distinta de la de tu cuenta. La sincronización se detuvo para que no se sobrescriba nada. Tus datos en este teléfono se conservan.';

  @override
  String get pairingCompareTitle => '¿Agregar un teléfono nuevo?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” quiere abrir tus datos sincronizados. Di que sí solo si ese teléfono muestra el mismo código: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Esta solicitud ya se usó. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedExpired =>
      'Esta solicitud venció. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedChanged =>
      'Algo cambió en esta solicitud, así que no se compartió nada. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedForeign => 'Esta solicitud pertenece a otra cuenta.';

  @override
  String get pairingRefusedRepeated =>
      'Este teléfono ya tiene acceso a tus datos sincronizados.';

  @override
  String get pairingRefusedNotConfirmed =>
      'No se compartió nada porque no se confirmaron los códigos.';

  @override
  String get aiSourceFieldAmount => 'Monto';

  @override
  String get aiSourceFieldCurrency => 'Moneda';

  @override
  String get aiSourceFieldUnit => 'Unidad';

  @override
  String get aiSourceFieldType => 'Tipo';

  @override
  String get aiSourceFieldPerson => 'Persona';

  @override
  String get aiSourceFieldDay => 'Día';

  @override
  String get aiSourceFieldTime => 'Hora';

  @override
  String aiSourceNotInText(String field) {
    return '$field: no está en tu texto';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirmar $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'No se guarda: esta parte le da órdenes al asistente';

  @override
  String get routePlanNotSaved =>
      'Parece un plan, así que no se guardó nada. Escríbelo de nuevo cuando haya pasado.';

  @override
  String get routeNegationNotSaved =>
      'Dijiste que no pasó, así que no se guardó nada.';

  @override
  String get routeChangeAsk =>
      'Para cambiar un registro anterior, ábrelo y corrígelo o bórralo allí. No se guardó nada nuevo.';

  @override
  String get routeQuestionOffline =>
      'No puedo responder preguntas mientras la IA está desactivada. No se guardó nada de la pregunta.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Estiramientos';

  @override
  String get storyWorkoutStrength => 'Fuerza';

  @override
  String get storyWorkoutOther => 'Otro entrenamiento';

  @override
  String get storyMealBreakfast => 'Desayuno';

  @override
  String get storyMealLunch => 'Almuerzo';

  @override
  String get storyMealDinner => 'Cena';

  @override
  String get storyMealSnack => 'Refrigerio';

  @override
  String get storyBodyWeight => 'Peso';

  @override
  String get storyBodyFat => 'Grasa corporal';

  @override
  String get storyBodyWaist => 'Cintura';

  @override
  String get storyBodyHips => 'Cadera';

  @override
  String get storyBodyChest => 'Pecho';

  @override
  String get storyBodyNeck => 'Cuello';

  @override
  String get storyVitalsPulse => 'Pulso';

  @override
  String get storyVitalsRestingPulse => 'Pulso en reposo';

  @override
  String get storyVitalsPressure => 'Presión arterial';

  @override
  String get srcStateNotConnected => 'No conectado';

  @override
  String get srcStateReading => 'Leyendo…';

  @override
  String get srcStateOk => 'Leído';

  @override
  String get srcStatePartial =>
      'Leído en parte: algunos tipos no están permitidos';

  @override
  String get srcStateRefused => 'Acceso rechazado';

  @override
  String get srcStateRevoked => 'Acceso retirado';

  @override
  String get srcStateCancelled => 'Cancelado';

  @override
  String get srcStateError => 'No se pudo leer';

  @override
  String get srcStatePaused => 'En pausa';

  @override
  String get srcNeverRead => 'Aún no leído';

  @override
  String srcLastRead(String time) {
    return 'Última lectura: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Nuevos $newCount · Ya guardados $known · Por revisar $conflicts · No leídos $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Deshechos por ti: $count';
  }

  @override
  String get srcReadNow => 'Leer ahora';

  @override
  String get srcPause => 'Pausar';

  @override
  String get srcForget => 'Olvidar';

  @override
  String get storyTrackerExists =>
      'Ya tienes una medición con este nombre. No se agrega nada nuevo.';

  @override
  String get storyTrackerUnitDiffers =>
      'Tu medición con este nombre usa otra unidad. Revisa la unidad.';

  @override
  String get storyTrackerUnchecked =>
      'No se pudieron leer tus mediciones ahora, así que esta aún no se puede agregar.';

  @override
  String get storyTrackerLimit =>
      'Llegaste al número de mediciones activas. Archiva una para agregar otra.';

  @override
  String storyBubbleExample(String text) {
    return 'Ejemplo, no se guarda nada: $text';
  }

  @override
  String get storyBubbleClose => 'Cerrar sugerencia';

  @override
  String get storyOriginTitle => 'De tus palabras';

  @override
  String get storyOriginSaid => 'En tus palabras';

  @override
  String get storyOriginFromSource => 'De una fuente conectada';

  @override
  String get storyOriginInferred => 'La app completó algunos valores';

  @override
  String get storyOriginComputed =>
      'Creado por la app a partir de otros registros';

  @override
  String get storyOriginUnconfirmed => 'Guardado sin preguntar';

  @override
  String get storyRoutineStateDone => 'Hecho';

  @override
  String get storyRoutineStateSkipped => 'Omitido';

  @override
  String get storyRoutineFreqDaily => 'Todos los días';

  @override
  String get storyRoutineFreqWeekdays => 'Entre semana';

  @override
  String get storyRoutineFreqDays => 'Ciertos días';

  @override
  String get storyRoutineMinutesRange =>
      'Los minutos deben ser un número entero de 1 a 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Eso no es una hora del día.';

  @override
  String get storyRoutineDaysAsked => '¿Qué días?';

  @override
  String get storyRoutineWhich =>
      '¿Qué rutina? Ninguna de las tuyas coincide con estas palabras.';

  @override
  String get stripSave => 'Guardar';

  @override
  String get stripDrop => 'Descartar';

  @override
  String get stripFix => 'Corregir';

  @override
  String get stripUndo => 'Deshacer';

  @override
  String get stripSaveAgain => 'Guardar de nuevo';

  @override
  String get stripSaved => 'Guardado';

  @override
  String get stripSavedWithoutAsking => 'Guardado sin preguntar';

  @override
  String get stripDropped => 'Descartado, no se guardó nada';

  @override
  String get stripUndone => 'Deshecho';

  @override
  String get stripRefused =>
      'No se guardó: estos valores vienen de instrucciones, no de lo que dijiste.';

  @override
  String get stripFailed =>
      'Aún no se guardó. Inténtalo de nuevo; no se puede guardar dos veces.';

  @override
  String get stripAsked => 'no dicho';

  @override
  String stripCheckField(String field) {
    return 'Revisa $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Otra lectura ($n de $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Ya guardado: $summary';
  }

  @override
  String get stripKeepExisting => 'Conservar el guardado';

  @override
  String get stripKeepBoth => 'Conservar ambos';

  @override
  String get stripReplace => 'Reemplazar';

  @override
  String get stripCurrencyUnclear =>
      'La moneda no está clara, así que no se guardó.';

  @override
  String stripFromSource(String source) {
    return 'De $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Ya se guardó una vez; no se guardó nada nuevo.';

  @override
  String get stripNoteForeignOwner =>
      'Ahora hay otra cuenta abierta; no se cambió nada.';

  @override
  String get stripNoteNoGate =>
      'Guardar aquí aún no está listo en este teléfono; no se guardó nada.';

  @override
  String get stripNoteInterfered =>
      'Este registro cambió después de guardarse; no se deshizo nada.';

  @override
  String get stripNoteExpired => 'Es demasiado tarde para deshacerlo aquí.';

  @override
  String get stripNoteRejected => 'Un valor no es válido; no se guardó nada.';

  @override
  String get stripNoteNotUnderstood =>
      'No se entendió; no se guardó nada de eso.';

  @override
  String get stripKindExpense => 'Gasto';

  @override
  String get stripKindMeasure => 'Medición';

  @override
  String get stripFieldAmount => 'Importe';

  @override
  String get stripFieldDay => 'Día';

  @override
  String get stripFieldTime => 'Hora';

  @override
  String get stripFieldValue => 'Valor';

  @override
  String get stripFieldNote => 'Nota';

  @override
  String get stripCurrency => 'Moneda';

  @override
  String get stripInvalid => 'Ese no es un valor válido.';

  @override
  String get stripFixCancel => 'Cancelar';

  @override
  String get stripFixDone => 'Listo';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deshecho: se quitaron $n registros.',
      one: 'Deshecho: se quitó 1 registro.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Enviar de nuevo';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Puede que esta nota ya esté guardada (la app se cerró mientras se guardaba): «$text». Revísala y luego envíala de nuevo o bórrala.';
  }

  @override
  String get stripKeepSeparately => 'Mantener por separado';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regla: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Movimientos guardados con estas palabras: $matching. Ya en esta categoría: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'En otra categoría, sin cambios para que los revises: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Solo los movimientos nuevos reciben esta categoría; los guardados no cambian.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Aún no se guarda: primero mira la vista previa de esta regla.';

  @override
  String get storyFinanceRuleConflict =>
      'Estas palabras ya van a otra categoría. Deja primero una sola regla.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Indica una tienda o una palabra de la nota; no se crea una regla para todos los movimientos.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Presupuesto: $category · $amount al mes';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Solo se guarda el límite; tus gastos se cuentan a partir de tus movimientos.';

  @override
  String get storyBudgetMonthOnly =>
      'Los presupuestos son mensuales. Indica el monto del mes; no se convierte nada por ti.';

  @override
  String storyBudgetExists(String category) {
    return '$category ya tiene un presupuesto. Reemplázalo o consérvalo; no se crea un segundo.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Meta de ahorro: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Se guarda en tus metas de dinero, no en tus metas de vida.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Esta meta se lleva en $currency. Un cambio en otra moneda no se hace y no se convierte nada.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name ya tiene una meta de ahorro. Reemplázala o consérvala; no se crea una segunda.';
  }

  @override
  String get storyCategoryExists =>
      'Ya tienes una categoría con este nombre. No se agrega nada nuevo.';

  @override
  String get storyCategoryUnchecked =>
      'No se pudieron leer tus categorías ahora, así que esta aún no se puede agregar.';

  @override
  String get storyCategoryLimit =>
      'Llegaste al número de categorías activas. Archiva una para agregar otra.';

  @override
  String get storyPlanCategoryNotFound =>
      'No tienes ninguna categoría con este nombre. Un plan solo se agrega a una categoría que ya tienes.';

  @override
  String get storyPlanUnchecked =>
      'No se pudieron leer tus categorías y planes ahora, así que este plan aún no se puede agregar.';

  @override
  String get storyPlanExists => 'Ya tienes este plan. No se agrega nada nuevo.';

  @override
  String get settingsDeleteNotDoneTitle =>
      'Eliminación de la cuenta no confirmada';

  @override
  String get settingsDeleteNotDoneBody =>
      'La eliminación en nuestro servidor falló o no se pudo confirmar. Tus registros de este teléfono no se borraron; solo se quitaron las claves que habías introducido tú para servicios de datos externos, así que vuelve a añadirlas si las usas. Lo más probable es que tu cuenta y sus datos en nuestro servidor también sigan ahí, salvo que el servidor ya los hubiera eliminado total o parcialmente antes de que se cortara la conexión o llegara su respuesta. Inténtalo de nuevo más tarde. Si sigue fallando, escribe a soporte.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'No se pudo confirmar la eliminación. Tus datos en este teléfono se quedan: no se borra nada hasta que nuestro servidor confirme la eliminación, y la app vuelve a preguntarlo la próxima vez que se abra, mientras sigas con la sesión iniciada en esta cuenta. Inténtalo de nuevo. Es posible que ya se hayan quitado las claves que ingresaste tú para servicios de datos externos.';

  @override
  String get ageGateEraseGuestData => 'Borrar mis datos de este teléfono';

  @override
  String get guestEraseDialogTitle => 'Borrar datos de este teléfono';

  @override
  String get guestEraseDialogIntro =>
      'No iniciaste sesión, así que no hay ninguna cuenta que eliminar. Tus registros solo están en este teléfono. Si los borras:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Se borran tus registros de la app en este teléfono y también las claves que ingresaste tú para servicios de datos externos.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• También pueden borrarse las copias de seguridad propias de la app en este teléfono.';

  @override
  String get guestEraseButton => 'Borrar';

  @override
  String get guestErasedSnack => 'Se borraron tus registros de este teléfono.';

  @override
  String get guestEraseFailedSnack =>
      'El borrado no terminó. Es posible que parte de los datos ya no esté. Inténtalo de nuevo.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Ahora hay otra cuenta con la sesión iniciada, así que la eliminación no continuó.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Suscripción: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Una renovación prevista, no un pago: no se cuenta como gasto.';

  @override
  String storySubscriptionExists(String name) {
    return '$name ya está guardada. Reemplaza su importe y su día o consérvala; no se crea una segunda.';
  }

  @override
  String get storySubscriptionNoDay =>
      'No se dijo el día de cobro; queda vacío hasta que lo indiques.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Inversión: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Es el importe que dijiste. LifeOS no busca ningún precio de mercado.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Tu cartera se lleva en $currency. Indica el importe en $currency; no se convierte nada.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name ya está en tu cartera. Reemplaza lo que dijiste o consérvalo; no se crea otra.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Cosa nueva: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantía de $name hasta $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Recordatorio para $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      '¿Cuál de tus cosas es? No se guarda nada hasta que elijas una.';

  @override
  String get storyAssetNoThing =>
      'Ninguna de tus cosas encaja. Añade primero la cosa; no se guardó nada.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name ya tiene este recordatorio. Cambia su fecha o consérvalo; no se crea un segundo.';
  }

  @override
  String get storyStudyTypeCourse => 'Curso';

  @override
  String get storyStudyTypeBook => 'Libro';

  @override
  String get storyStudyNameTooLong =>
      'Este nombre es demasiado largo. Usa como máximo 80 caracteres.';

  @override
  String get srcErrSignRule =>
      'Elige cómo muestra este extracto el dinero que sale: con un menos o con un más.';

  @override
  String get srcErrCurrency => 'Elige la moneda de este extracto.';

  @override
  String get srcErrEncrypted =>
      'Este archivo está protegido con contraseña. No se leyó nada.';

  @override
  String get srcErrNotStatement =>
      'Este archivo no se pudo leer como extracto. No cambió nada.';

  @override
  String get srcErrNoTextPdf =>
      'Este PDF no tiene texto, parece un escaneo. No se leyó nada.';

  @override
  String get srcErrTooLarge =>
      'Este archivo es demasiado grande. No se leyó nada.';

  @override
  String get srcErrAccount =>
      'Elige la cuenta a la que pertenece este extracto.';

  @override
  String get srcErrDateOrder =>
      'Elige cómo están escritas las fechas de este extracto: primero el día o primero el mes.';

  @override
  String get storyTaskStateOpen => 'Por hacer';

  @override
  String get storyTaskStateDone => 'Hecho';

  @override
  String get storyTaskDayPast =>
      'Este día es anterior al día en que lo escribiste. Elige ese día o uno posterior.';

  @override
  String get storyTaskDayWeek =>
      'Este día no está en la semana que indicaste. Elige un día de esa semana.';

  @override
  String get storyTaskCloseOnly =>
      'Solo se guarda si completa una de tus tareas pendientes.';

  @override
  String get recordsPdfButton => 'Crear PDF legible';

  @override
  String get recordsPdfHint =>
      'O descarga todos tus registros en un solo PDF para leer o imprimir: agrupados por tipo y día, gratis y sin cifrar.';

  @override
  String get recordsPdfExportRow =>
      'PDF legible de todos mis registros (gratis)';

  @override
  String get recordsPdfTitle => 'Mis registros';

  @override
  String get recordsPdfFileIntro =>
      'Este archivo contiene tus propios registros de LifeOS. No está cifrado: guárdalo en un sitio seguro.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Creado el $date';
  }

  @override
  String get recordsPdfContents => 'Contenido';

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
  String get recordsPdfGroupToday => 'Días, notas y resúmenes';

  @override
  String get recordsPdfGroupRoutines => 'Rutinas y hábitos';

  @override
  String get recordsPdfGroupGoals => 'Metas';

  @override
  String get recordsPdfGroupHealth => 'Salud';

  @override
  String get recordsPdfGroupNutrition => 'Nutrición';

  @override
  String get recordsPdfGroupEducation => 'Aprendizaje';

  @override
  String get recordsPdfGroupFinance => 'Dinero';

  @override
  String get recordsPdfGroupBelongings => 'Pertenencias y vehículos';

  @override
  String get recordsPdfGroupMemory => 'Memoria';

  @override
  String get recordsPdfGroupRecords => 'Registros';

  @override
  String get recordsPdfGroupSettings => 'Ajustes';

  @override
  String get recordsPdfGroupHistory => 'Historial y copias guardadas';

  @override
  String get recordsPdfGroupOther => 'Otros registros';

  @override
  String get recordsPdfNoDate => 'Sin fecha';

  @override
  String get recordsPdfDeleted => 'Eliminado';

  @override
  String get recordsPdfNotInFile => 'no está en este archivo';

  @override
  String get recordsPdfBinary => 'contenido de archivo (en la exportación ZIP)';

  @override
  String get recordsPdfUnreadableValue =>
      'no se pudo leer (en la exportación ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Estos tipos aún no tienen lugar; sus registros están en \"Otros registros\":';

  @override
  String get recordsPdfIncomplete =>
      'Estos tipos no se pudieron leer y no están en este archivo:';

  @override
  String get recordsPdfYes => 'sí';

  @override
  String get recordsPdfNo => 'no';

  @override
  String get recordsPdfScriptNote =>
      'Parte del texto usa una escritura que este PDF no puede dibujar. La exportación ZIP legible la contiene tal cual.';

  @override
  String searchTabRecords(int count) {
    return 'Historial ($count)';
  }

  @override
  String get searchRecordGone => 'Este registro ya no se puede mostrar.';

  @override
  String get searchRecordRelated => 'Registros relacionados';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total de estos registros: $amount';
  }

  @override
  String get storyHistoryOpen => 'Guardado a partir de tus palabras';

  @override
  String get storyHistoryTitle => 'Guardado a partir de tus palabras';

  @override
  String get storyHistoryEmpty =>
      'Aún no se ha guardado nada a partir de tus palabras.';

  @override
  String get storyHistorySaved => 'Guardado';

  @override
  String get storyHistoryChanged => 'Corregido';

  @override
  String get storyHistoryDeleted => 'Eliminado';

  @override
  String get storyHistoryCorrect => 'Corregir';

  @override
  String get storyHistoryDeleteAsk =>
      '¿Eliminar este registro? Puedes deshacerlo justo después.';

  @override
  String get storyHistoryDone => 'Listo';

  @override
  String get storyHistoryNotDone => 'No se pudo cambiar. No se guardó nada.';

  @override
  String get storyHistoryUndoLate =>
      'Cambió de nuevo desde entonces. No se deshizo nada.';

  @override
  String get storyHistoryAmount => 'Importe';

  @override
  String get storyHistoryNote => 'Nota';

  @override
  String get storyHistoryWords => 'O escribe la corrección';

  @override
  String get storyHistoryValueOther => 'Hay un dato más guardado';

  @override
  String get storyTasksOpen => 'Por hacer';

  @override
  String get storyTasksDone => 'Hecho hoy';

  @override
  String get assistantSaveSettingTitle => 'Siri puede guardar';

  @override
  String get assistantSaveSettingSub =>
      'Lo que le dices a Siri va al cuadro del chat. Nada se guarda sin tu sí.';

  @override
  String get assistantMemorySettingTitle => 'Siri puede consultar tu memoria';

  @override
  String get assistantMemorySettingSub =>
      'Abre la app con tu pregunta. Las respuestas salen solo de tus propios registros, con sus fuentes, y nunca con el teléfono bloqueado.';

  @override
  String get periodAiAsk => 'Que la IA elija lo destacado';

  @override
  String get periodAiLabel =>
      'Elegido por IA · cada número calculado de tus registros';

  @override
  String get periodAiNothing => 'No hay nada que mostrar con su prueba.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, número de registros: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value en total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value en promedio';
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
    return 'Fuentes: $_temp0';
  }

  @override
  String get crisisBodyOfficial =>
      'Gracias por escribir esto. LifeOS no puede ayudar en una emergencia y este texto no se envió a la IA. Si estás en peligro inmediato, llama al número de emergencias local.';

  @override
  String get crisisNoCheckedLine =>
      'Aquí no tenemos una línea de ayuda verificada para tu país. El número de emergencias local ayuda en cualquier momento.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Llamar a $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Fuente: $host, leída el $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Número de emergencias: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Promedio: $value · registros: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Mínimo: $low · máximo: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Total: $value';
  }

  @override
  String get searchHealthNote =>
      'Solo tus propios registros, sumados. Esto no es una evaluación médica.';

  @override
  String crisisLinesCountry(String country) {
    return 'Estos números son para el país donde parece estar este teléfono ($country), según su red móvil o su zona horaria. Si estás en otro lugar, llama al número de emergencias de allí.';
  }

  @override
  String get imageTextEntry => 'Leer texto de una foto';

  @override
  String get imageTextTitle => 'Texto de una foto';

  @override
  String get imageTextIntro =>
      'La foto se lee en este teléfono. No se envía a ningún lado y se borra cuando sales de esta pantalla. No se guarda nada hasta que tú envíes el texto.';

  @override
  String get imageTextUnavailable =>
      'Este teléfono todavía no puede leer el texto de una foto. Puedes escribir el texto.';

  @override
  String get imageTextFromGallery => 'Elegir una foto';

  @override
  String get imageTextFromCamera => 'Tomar una foto';

  @override
  String get imageTextCropHint =>
      'Arrastra sobre la foto para leer solo una parte.';

  @override
  String get imageTextReadPart => 'Leer esta parte';

  @override
  String get imageTextWholePhoto => 'Foto completa';

  @override
  String get imageTextNothingFound =>
      'No se encontró texto aquí. Prueba otra parte u otra foto.';

  @override
  String get imageTextFailed => 'No se pudo leer esta foto. Prueba con otra.';

  @override
  String get imageTextCheckFigures =>
      'Revisa las líneas marcadas: los errores de lectura suelen estar en los números. Puedes corregir cada línea.';

  @override
  String get imageTextUse => 'Usar este texto';

  @override
  String get affordTitle => '¿Me lo puedo permitir?';

  @override
  String get affordIntro =>
      'Tus propios registros de dinero de los últimos tres meses completos, junto al precio que escribas. No es asesoría financiera; tú decides.';

  @override
  String get affordPriceLabel => 'Precio';

  @override
  String affordPriceLine(String price) {
    return 'El precio que escribiste: $price';
  }

  @override
  String get affordPriceInvalid => 'Escribe un monto, como 120 o 120.50.';

  @override
  String get affordMoneyIn => 'Ingresos';

  @override
  String get affordMoneyOut => 'Gastos';

  @override
  String get affordNoRecords => 'sin registros';

  @override
  String get affordNothing =>
      'Tus registros no tienen movimientos de dinero de los últimos tres meses completos que se puedan mostrar, o el área de finanzas está desactivada.';

  @override
  String get weeklySupportTitle => 'Lo que sigues, semana a semana';

  @override
  String get weeklySupportIntro =>
      'Para cada cosa que elegiste, tus propios registros de las últimas dos semanas completas, uno al lado del otro. Sin metas ni consejos; tú decides qué hacer.';

  @override
  String get weeklySupportNoneChosen =>
      'Elige lo que quieres seguir cada semana.';

  @override
  String get weeklySupportNothing =>
      'No hay registros para mostrar en esta semana.';

  @override
  String get weeklySupportChoose => 'Elegir qué seguir';

  @override
  String get experimentTitle => 'Tu experimento personal';

  @override
  String get experimentIntro =>
      'Elige algo que registras y algo que mides. La app pone los días con lo primero junto a los demás días, solo con tus registros y en este teléfono.';

  @override
  String get experimentStart => 'Empezar un experimento';

  @override
  String get experimentConditionLabel => 'Días con';

  @override
  String get experimentOutcomeLabel => 'Mirar';

  @override
  String get experimentConsent =>
      'Desde hoy la app lee tus registros de salud en este teléfono para poner estos dos lado a lado. Nada sale del teléfono. Esto no muestra una causa y no es consejo médico. Puedes detenerlo cuando quieras; entonces no se guarda nada del experimento.';

  @override
  String get experimentAgree => 'Estoy de acuerdo';

  @override
  String experimentDaysWith(String thing) {
    return 'Días con $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Días sin $thing';
  }

  @override
  String get experimentNoCause =>
      'Esto no muestra una causa: son solo tus registros lado a lado.';

  @override
  String get experimentStop => 'Detener el experimento';

  @override
  String get experimentTooEarly =>
      'Todavía no pasó un día completo desde el inicio.';

  @override
  String get experimentNothing =>
      'No hay registros para mostrar en estos días.';

  @override
  String get decisionNotWhole =>
      'No se muestra aquí: estos registros están desactivados o no se pueden leer completos.';

  @override
  String get stripKindAsset => 'Tus cosas';

  @override
  String get stripKindTracker => 'Nueva medición';

  @override
  String get stripKindCategory => 'Nueva categoría';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Regla de categoría';

  @override
  String get stripKindBudget => 'Presupuesto';

  @override
  String get stripKindFinanceGoal => 'Meta de ahorro';

  @override
  String get stripKindSubscription => 'Suscripción';

  @override
  String get stripKindPortfolio => 'Inversión';

  @override
  String get stripKindStudy => 'Estudio';

  @override
  String get stripKindWorkout => 'Entrenamiento';

  @override
  String get stripKindMeal => 'Comida';

  @override
  String get stripKindBody => 'Medida corporal';

  @override
  String get stripKindVitals => 'Pulso y presión arterial';

  @override
  String get stripKindTask => 'Tarea';

  @override
  String get stripKindRoutine => 'Rutina';

  @override
  String get stripKindLifePlan => 'Plan de vida';

  @override
  String get stripKindLifePlanProgress => 'Avance del plan';

  @override
  String get stripKindHabitCheck => 'Hábito';

  @override
  String get stripKindJournal => 'Diario';

  @override
  String get stripKindOther => 'Registro';

  @override
  String get stripFieldEntity => 'Vinculado a';

  @override
  String get stripFieldName => 'Nombre';

  @override
  String get stripFieldTitle => 'Título';

  @override
  String get stripFieldCategory => 'Categoría';

  @override
  String get stripFieldPeriod => 'Periodo';

  @override
  String get stripFieldNextCharge => 'Próximo cobro';

  @override
  String get stripFieldPattern => 'Palabras de la nota';

  @override
  String get stripFieldType => 'Tipo';

  @override
  String get stripFieldQuantity => 'Cantidad';

  @override
  String get stripFieldAmountTold => 'Monto que dijiste';

  @override
  String get stripFieldRole => 'El monto es';

  @override
  String get stripFieldThing => 'Cosa';

  @override
  String get stripFieldThingKind => 'Tipo de cosa';

  @override
  String get stripFieldBoughtOn => 'Comprado el';

  @override
  String get stripFieldWarranty => 'Garantía hasta';

  @override
  String get stripFieldReminder => 'Recordatorio';

  @override
  String get stripFieldDue => 'Vence';

  @override
  String get stripFieldKm => 'A los kilómetros';

  @override
  String get stripFieldCadence => 'Con qué frecuencia';

  @override
  String get stripFieldTarget => 'Meta';

  @override
  String get stripFieldUnit => 'Unidad';

  @override
  String get stripFieldMinutes => 'Minutos';

  @override
  String get stripFieldFoods => 'Alimentos';

  @override
  String get stripFieldCalories => 'Calorías';

  @override
  String get stripFieldGrams => 'Gramos';

  @override
  String get stripFieldMeal => 'Comida';

  @override
  String get stripFieldMetric => 'Medición';

  @override
  String get stripFieldLower => 'Valor inferior';

  @override
  String get stripFieldUpper => 'Valor superior';

  @override
  String get stripFieldActivity => 'Actividad';

  @override
  String get stripFieldState => 'Estado';

  @override
  String get stripFieldCloses => 'Termina la tarea';

  @override
  String get stripFieldRoutine => 'Rutina';

  @override
  String get stripFieldDays => 'Días';

  @override
  String get stripFieldHorizon => 'Horizonte';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Avance';

  @override
  String get stripFieldText => 'Texto';

  @override
  String get stripFieldPreview => 'Vista previa';

  @override
  String get stripFieldCourse => 'Curso o libro';

  @override
  String get stripFieldOther => 'Dato';

  @override
  String get stripEntityNone => 'Ninguno de estos';

  @override
  String get stripEntityChoose =>
      'Varios de tus registros tienen este nombre. Elige uno, o ninguno.';

  @override
  String get stripValueUnreadable => 'no está claro';

  @override
  String get stripPeriodQuarterly => 'Cada tres meses';

  @override
  String get stripPortfolioTypeStock => 'Acción';

  @override
  String get stripPortfolioTypeCrypto => 'Cripto';

  @override
  String get stripPortfolioTypeGold => 'Oro';

  @override
  String get stripPortfolioRoleUnit => 'Precio de uno';

  @override
  String get stripPortfolioRoleTotal => 'Total pagado';

  @override
  String get stripPortfolioRoleValue => 'Valor actual que dijiste';

  @override
  String stripProblemAsked(String field) {
    return 'Aún no dijiste $field. Tócalo para darlo.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field no es un día. Elige un día.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field es posterior a hoy. Elige hoy o un día anterior.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field debe ser posterior a hoy.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field es demasiado largo. Acórtalo.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field debe ser mayor que cero.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field está fuera de los valores que se pueden guardar. Revísalo.';
  }

  @override
  String get stripProblemMoodRange =>
      'El ánimo es un número entero del 1 al 5.';

  @override
  String stripProblemUnit(String field) {
    return 'La unidad de $field no corresponde. Revísala.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Elige $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field no aparece en tus palabras. Revísalo.';
  }

  @override
  String get stripProblemPressureOrder =>
      'El valor inferior debe ser menor que el superior.';

  @override
  String get stripAlreadySavedThatDay => 'Ya guardaste uno así ese día.';

  @override
  String get storyFinanceRuleExists =>
      'Ya tienes esta regla. No se agrega nada nuevo.';

  @override
  String storyAssetThingExists(String name) {
    return '$name ya está entre tus cosas. Se queda como está; no se crea otro.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value min';
  }

  @override
  String stripUnitHours(String value) {
    return '$value h';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String stripUnitCups(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tazas',
      one: '1 taza',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value de 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value lpm';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value %';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unidades',
      one: '1 unidad',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Persona';

  @override
  String get stripEntityKindAccount => 'Cuenta';

  @override
  String get stripEntityKindPlace => 'Lugar';

  @override
  String get stripEntityKindThing => 'Cosa';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Esta suscripción se lleva en $currency. Un cambio en otra moneda no se hace y no se convierte nada.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name está guardado como otro tipo de inversión. No se cambia el tipo; no se guardó nada.';
  }

  @override
  String get stripCurrencyKept =>
      'Esto se lleva en otra moneda. Un cambio en otra moneda no se hace y no se convierte nada.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Tus movimientos no se pueden leer aquí, así que esta regla no tiene vista previa. No se guarda nada.';

  @override
  String get stripSourceBank => 'tu estado de cuenta';

  @override
  String get stripSourceFile => 'un archivo que importaste';

  @override
  String get searchWordOther => 'Otro';

  @override
  String get searchWordAssetStock => 'Acciones';

  @override
  String get searchWordAssetCrypto => 'Cripto';

  @override
  String get searchWordAssetGold => 'Oro';

  @override
  String get searchWordAssetCash => 'Efectivo';

  @override
  String get searchWordBiweekly => 'Cada dos semanas';

  @override
  String get searchWordQuarterly => 'Cada tres meses';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'En pausa';

  @override
  String get searchWordStopped => 'Abandonado';

  @override
  String get searchWordCompleted => 'Completado';

  @override
  String get searchWordStudy => 'Estudio';

  @override
  String get meaningConsentTitle =>
      'Búsqueda por significado con un servicio externo';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Para encontrar tus registros por lo que significan y no solo por sus palabras, LifeOS envía a $recipient, en $country: el texto de los registros y de los recuerdos guardados que la búsqueda puede leer (solo las áreas que activaste), las palabras que buscas y un código de tu cuenta (no tu nombre ni tu correo). El servicio convierte los textos en números y los devuelve. No se envía nada antes de que aceptes aquí.';
  }

  @override
  String get meaningConsentHealth =>
      'Estos textos pueden contener datos de salud. Al aceptar, das tu consentimiento explícito para esta transferencia. Es independiente de todos los demás permisos, y decir que no no cambia nada más.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient usa los textos solo para crear estos números, para nada más. No los guarda más tiempo del necesario para responder y borra todo lo que tiene de tu cuenta a más tardar 30 días después de que retires el permiso. En este teléfono, los números solo se guardan mientras la app está abierta.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Puedes retirar el permiso cuando quieras. La búsqueda vuelve a usar solo palabras, los números de este teléfono se borran y se pide a $recipient que borre lo que tiene de tu cuenta.';
  }

  @override
  String get meaningConsentOn => 'Permitido';

  @override
  String get meaningConsentOff => 'No permitido';

  @override
  String get meaningConsentGrant => 'Acepto';

  @override
  String get meaningConsentWithdraw => 'Retirar';

  @override
  String get meaningConsentFailed =>
      'No se pudo guardar. Tu elección sigue como estaba.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Permiso retirado. $recipient aún no confirmó el borrado; LifeOS vuelve a pedirlo cada vez que abres esta página.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '¿Dar $value también a otros registros con las palabras «$words»?';
  }

  @override
  String get correctionLearnOnce => 'Solo esta vez';

  @override
  String get correctionLearnAlways => 'Siempre';

  @override
  String get correctionLearnPreviewTitle => 'Antes de que cambie algo';

  @override
  String get correctionLearnPreviewSub =>
      'Estos registros guardados tienen las mismas palabras. Desmarca los que deben quedar como están. Cada cambio se puede deshacer por separado en el historial.';

  @override
  String get correctionLearnPreviewNone =>
      'Ningún otro registro guardado cambiaría. La regla vale para lo que cuentes a partir de ahora.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Ahora: $from · nuevo: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Una regla para las mismas palabras ya da $value. Retírala primero.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Retirar esa regla';

  @override
  String get correctionLearnApply => 'Guardar la regla';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Regla guardada. Cambiados: $changed · dejados como estaban: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'La regla no se guardó. No se cambió nada.';

  @override
  String get correctionRulesTitle => 'Aprendido de tus correcciones';

  @override
  String get correctionRulesEmpty =>
      'Aún no hay reglas. Después de una corrección puedes elegir «Siempre».';

  @override
  String correctionRulesRule(String words, String value) {
    return '«$words»: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Retirada';

  @override
  String get correctionRulesWithdraw => 'Retirar';

  @override
  String get correctionRulesWithdrawAsk =>
      '¿Retirar esta regla? A partir de ahora no cambiará nada.';

  @override
  String get correctionRulesWithdrawUndo => 'Retirar y deshacer sus cambios';

  @override
  String get correctionRulesWithdrawKeep => 'Retirar y conservar sus cambios';

  @override
  String get correctionRulesErase => 'Borrar';

  @override
  String get correctionRulesEraseAsk =>
      '¿Borrar esta regla del teléfono? Lo que cambió queda como está.';

  @override
  String correctionRulesLeft(int count) {
    return 'Cambiados de nuevo desde entonces, dejados como están: $count';
  }

  @override
  String get correctionLearnWords =>
      'La regla vale para registros con todas estas palabras (toca una para dejarla fuera):';

  @override
  String chatEntryFrom(String area) {
    return 'Desde $area';
  }

  @override
  String get chatEntryHide => 'Ocultar';

  @override
  String get chatEntryExampleHealth =>
      'Por ejemplo: dormí 7 horas, tomé 2 litros de agua';

  @override
  String get chatEntryExampleFinance => 'Por ejemplo: gasté 40 en el almuerzo';

  @override
  String get chatEntryExampleEducation =>
      'Por ejemplo: estudié inglés 30 minutos';

  @override
  String get chatEntryExampleLife =>
      'Por ejemplo: salí a correr temprano, llamar a mamá el viernes';

  @override
  String get chatEntryExampleVehicle =>
      'Por ejemplo: servicio del auto hoy a los 45.000 km';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');

  @override
  String get pendingWithdrawalBannerLabel => 'Aviso de privacidad';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Algunos permisos se desactivaron por tu seguridad.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'No pudimos terminar de desactivar algunos permisos, así que dejamos de reintentar.';

  @override
  String get pendingWithdrawalBannerOk => 'Entendido';

  @override
  String get pendingWithdrawalBannerReopen => 'Volver a activar los permisos';

  @override
  String get bloodCatalogRangeTitle => 'Acerca de estos rangos';

  @override
  String get bloodCatalogRangeBody =>
      'Estos son rangos del catálogo, no los de tu informe de laboratorio. Verifica las unidades y el intervalo de referencia de tu propio informe.';

  @override
  String get bloodCatalogReviewTitle => 'Revisa tus resultados';

  @override
  String get bloodCatalogReviewBody =>
      'Un valor dentro o fuera de estos rangos no permite, por sí solo, diagnosticar ni descartar una enfermedad. Consulta tus resultados con un profesional de la salud calificado.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Esta pantalla no evalúa emergencias. Si tienes síntomas urgentes, busca atención médica de urgencia.';

  @override
  String get lifeGratitudeGuidance =>
      'Puedes dejar líneas vacías. Guarda cuando estés listo.';

  @override
  String get lifeBreathingGuidance =>
      'Elige un ritmo y sigue el temporizador. Puedes pausar cuando quieras.';

  @override
  String get settingsMentorSampleLabel => 'ESTILO DE EJEMPLO';

  @override
  String get settingsMentorCalmSample1 =>
      'Elige un pequeño paso que puedas dar hoy.';

  @override
  String get settingsMentorCalmSample2 =>
      'Puedes ajustar tu plan sin abandonarlo.';

  @override
  String get settingsMentorToughSample1 =>
      'Elige tu próxima acción y decide cuándo la harás.';

  @override
  String get settingsMentorToughSample2 =>
      'Concreta el plan: ¿qué, cuándo y dónde?';

  @override
  String get settingsMentorStoicSample1 =>
      'Concéntrate en lo que puedes influir hoy.';

  @override
  String get settingsMentorStoicSample2 =>
      'Vuelve al siguiente paso que esté bajo tu control.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Aún no hay notas guardadas en esta categoría.';

  @override
  String get settingsMemoryEmpty =>
      'Aún no hay notas guardadas. Agrega una arriba para recordar una preferencia o un detalle.';

  @override
  String get settingsMemoryExamples =>
      'Ejemplo: “Prefiero entrenar por la mañana” o “Estudio mejor en un lugar tranquilo”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Agregado el $date';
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
    return 'MÉTRICAS DEL SUEÑO — CÓMO SE CALCULAN\n\n1) Tiempo en cama (TIB)\n   = Hora de despertar − Hora de acostarse\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) Tiempo total de sueño (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) Eficiencia del sueño (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefiniciones\n  SOL  = Latencia de inicio del sueño (tiempo para dormirse)\n  WASO = Vigilia después del inicio del sueño (tiempo despierto durante la noche)\n\nRef.: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — prueba al comenzar el día';

  @override
  String get routinesSuggestMindRationale =>
      'Prueba un momento tranquilo que encaje con tu mañana.';

  @override
  String get routinesSuggestSleepHeadline =>
      '22:00 — una hora antes de acostarte';

  @override
  String get routinesSuggestSleepRationale =>
      'Elige un horario constante antes de dormir que te resulte cómodo.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — al final de la tarde';

  @override
  String get routinesSuggestMovementRationale =>
      'Prueba este horario y ajústalo a tu rutina.';

  @override
  String get routinesSuggestNutritionHeadline =>
      '08:00 — junto con el desayuno';

  @override
  String get routinesSuggestNutritionRationale =>
      'Usa el desayuno como recordatorio de tu rutina.';

  @override
  String get routinesSuggestFocusHeadline =>
      '09:30 — un bloque de concentración por la mañana';

  @override
  String get routinesSuggestFocusRationale =>
      'Reserva un bloque de concentración que encaje con tu día.';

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
      'Domingo 20:00 — revisión semanal';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Reserva un momento cada semana para revisar tus finanzas.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Prueba a las 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Elige un horario habitual que encaje con tu día.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Considera una revisión semanal';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Prueba un horario semanal y ajústalo según lo necesites.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — un momento de concentración por la mañana';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Elige un horario de estudio que se ajuste a tus actividades.';

  @override
  String get financeMerchantLabel => 'Comercio';

  @override
  String get lifeJournalTemplatesSub =>
      'Gratitud, estoicismo, páginas matutinas';

  @override
  String get brainInsightsRecordedData => 'DATOS REGISTRADOS';

  @override
  String get nightThemeSystem => 'Sistema';

  @override
  String get nightThemeLight => 'Claro';

  @override
  String get nightThemeDark => 'Oscuro';

  @override
  String get nightThemeHelp =>
      'La opción Sistema sigue la apariencia de tu dispositivo.';

  @override
  String get ageGateTitle => 'Antes de empezar';

  @override
  String get ageGateIntro =>
      'Indícanos tu año y mes de nacimiento. Solo guardamos el resultado de esta comprobación, nunca tu fecha de nacimiento.';

  @override
  String get ageGateYearLabel => 'Año de nacimiento';

  @override
  String get ageGateMonthLabel => 'Mes de nacimiento';

  @override
  String get ageGateContinue => 'Continuar';

  @override
  String get ageGateLockedTitle => 'LifeOS no está disponible para ti';

  @override
  String get ageGateLockedBody =>
      'Gracias por tu sinceridad. LifeOS está hecho para personas adultas, así que no podemos abrir la app para ti. No se borró nada de este dispositivo y puedes exportar tus datos en cualquier momento.';

  @override
  String get ageGateExportData => 'Exportar mis datos';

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
  String get goals => 'Metas';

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
  String get add => 'Agregar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Listo';

  @override
  String get retry => 'Reintentar';

  @override
  String get version => 'Versión';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteínas';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasas';

  @override
  String get fiber => 'Fibra';

  @override
  String get water => 'Agua';

  @override
  String get medicalDisclaimerTitle => 'Aviso médico';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS es una herramienta diseñada para ayudarte a registrar métricas de salud personales. No está destinada a diagnosticar, tratar ni brindar asesoramiento médico. Los datos y análisis de la app no sustituyen a un profesional de la salud calificado.\n\nNo tomes decisiones de salud basándote únicamente en los datos de LifeOS. Consulta a un profesional de la salud autorizado antes de cambiar medicamentos o tratamientos, o de iniciar un nuevo régimen.\n\nEn una emergencia, llama inmediatamente al número local de emergencias.\n\nAl usar LifeOS, aceptas este aviso.';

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
  String get restoreCompleted =>
      'Restauración solicitada. El acceso aparecerá después de verificar la compra. Si nada cambia, revisa la cuenta que usaste en la tienda.';

  @override
  String get subscriptionActivated => 'Tu suscripción ya está activa.';

  @override
  String get addVehicle => 'Agregar vehículo';

  @override
  String get invalidNumber => 'Ingresa un número válido';

  @override
  String get biologicalAge => 'Edad biológica';

  @override
  String get brainTopBarLabel => 'Cerebro';

  @override
  String get brainCrossPatternsHero => 'Patrones cruzados.';

  @override
  String get appFailureDetailsLabel => 'Detalles';

  @override
  String get brainAskSectionLabel => 'PREGÚNTALE AL CEREBRO';

  @override
  String get brainAskHelper =>
      'Haz una pregunta basada en tus propios datos, por ejemplo: “¿Qué hago los días en que duermo mejor?”.';

  @override
  String get brainAskThinking => 'El Cerebro está pensando…';

  @override
  String get brainAskButton => 'Pregúntale al Cerebro';

  @override
  String get brainDisclaimerShort =>
      'Las sugerencias son solo informativas; no constituyen un diagnóstico ni asesoramiento de inversión.';

  @override
  String get brainInsightsEmpty =>
      'Aún no hay patrones. El análisis necesita al menos 14 días con datos coincidentes, por ejemplo, ánimo y sueño en los mismos días. Tener suficientes datos tampoco garantiza encontrar un patrón.';

  @override
  String get brainInsightsEmptyCta => 'Comenzar con una plantilla';

  @override
  String get brainInsightActionCta => 'Convertir esto en una rutina';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Encontré $total relaciones: $strong señales fuertes. ¿Cuál quieres explorar?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Todas · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Fuertes · $count';
  }

  @override
  String get brainNoStrongInFilter =>
      'No hay patrones fuertes con este filtro.';

  @override
  String get brainCorrelationFootnote =>
      'Los patrones son correlaciones. Fuerza ≥ 0.85: fuerte · 0.60–0.85: posible · al menos 14 días compartidos. No implican causalidad: son señales que varían juntas.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Cuando “$a” aumenta, “$b” también tiende a aumentar.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Cuando “$a” aumenta, “$b” tiende a disminuir.';
  }

  @override
  String get brainVerdictStrong => 'fuerte';

  @override
  String get brainVerdictCandidate => 'posible';

  @override
  String brainInsightDetailStats(Object n, Object r) {
    return 'Medido en $n días compartidos (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Período: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Correlación, no causalidad: una señal que vale la pena observar, no un diagnóstico.';

  @override
  String get brainInsightConfHigh => 'Confianza alta';

  @override
  String get brainInsightConfMedium => 'Confianza media';

  @override
  String get brainInsightConfLow => 'Confianza baja';

  @override
  String get brainInsightConfUncertain => 'Incierto';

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
    return '$n días de datos';
  }

  @override
  String brainInsightConfInsufficient(Object n) {
    return 'Datos insuficientes ($n días): no se afirma ninguna relación';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Una relación, no una causa';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más alto al día siguiente.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más bajo al día siguiente.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'Rango del 95 % para r: de $low a $high.';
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
    return 'Días con \"$a\" más alto (n=$highDays): \"$b\" promedió $highMean · días más bajos (n=$lowDays): $lowMean.';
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
    return 'Tras días con \"$a\" más alto (n=$highDays): \"$b\" al día siguiente promedió $highMean · tras días más bajos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más alto $days días después.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    return 'Tras un día con \"$a\" más alto, \"$b\" tiende a ser más bajo $days días después.';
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
    return 'Tras días con \"$a\" más alto (n=$highDays): \"$b\" $days días después promedió $highMean · tras días más bajos (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": aún no hay suficientes días en común — faltan: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS está bloqueada';

  @override
  String get appLockSubtitle => 'Desbloquea para continuar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockReason => 'Desbloquea LifeOS para ver tus datos';

  @override
  String get appLockUnavailable =>
      'Configura Face ID, Touch ID, huella o un código del dispositivo para usar el bloqueo de la app.';

  @override
  String get appLockSettingTitle => 'Bloqueo de la app';

  @override
  String get appLockSettingSub =>
      'Pedir Face ID, huella o el código del dispositivo al abrir LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Omitir un día no rompe un hábito: la investigación indica que saltarse una sola vez no anula el avance. Retoma donde te quedaste.';

  @override
  String get reengageChannelName => 'Recordatorios amables';

  @override
  String get reengageChannelDesc =>
      'Una invitación ocasional y amable a revisar lo que aprendió tu gemelo, sin insistencias.';

  @override
  String get earlyWindowTitle => 'Segunda semana: el tramo más difícil';

  @override
  String get earlyWindowBody =>
      'Los hábitos se afianzan en unos 66 días en promedio, y las semanas 2–3 suelen ser las más difíciles. Omitir un día no deshace nada: basta con seguir dando pequeños pasos.';

  @override
  String get reengageTitle => 'Una semana tranquila, y está bien';

  @override
  String get reengageBody =>
      'Dos minutos bastan para ver lo que tu gemelo aprendió sobre ti. No necesitas registrar nada.';

  @override
  String get routinesTodayCompleteAction => 'Completar';

  @override
  String get routinesSkipToday => 'Omitir hoy por decisión propia';

  @override
  String get routinesSkipTodaySub =>
      'No afecta tu racha ni tu constancia: es una decisión, no un olvido.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return 'Hoy omitiste $name; tu racha está a salvo.';
  }

  @override
  String get todayFreshStartKicker => 'NUEVO COMIENZO';

  @override
  String get todayFreshStartWeek =>
      'Nueva semana: un buen momento para empezar algo pequeño.';

  @override
  String get todayFreshStartMonth =>
      'Nuevo mes: un buen momento para empezar algo pequeño.';

  @override
  String get todayFreshStartCta => 'Explorar programas';

  @override
  String get todayFreshStartDismiss => 'Hoy no';

  @override
  String get routinesStrengthLabel => 'FUERZA DEL HÁBITO';

  @override
  String get routinesStrengthHint =>
      'Los días recientes pesan más: una falta la reduce, pero nunca la reinicia.';

  @override
  String get settingsRowYourDataTitle => 'Acerca de tus datos';

  @override
  String get settingsRowYourDataSub =>
      'Dónde se guardan, qué ve la IA y qué se sincroniza';

  @override
  String get yourDataTitle => 'Tus datos';

  @override
  String get yourDataHero =>
      'Registro local. Las entradas manuales funcionan sin conexión.';

  @override
  String get yourDataWhereTitle => 'DÓNDE SE GUARDAN';

  @override
  String get yourDataWhereBody =>
      'LifeOS guarda los registros en este dispositivo. Si activas la sincronización en la nube, también se envían a tu cuenta los registros de medición compatibles. La protección depende de la plataforma y del tipo de almacenamiento.';

  @override
  String get yourDataAiTitle => 'QUÉ VE LA IA';

  @override
  String get yourDataAiBody =>
      'La IA en línea recibe únicamente el texto que se muestra en una autorización separada para cada solicitud, incluida una fecha de referencia local cuando sea necesaria. La autorización indica el proveedor y el modelo. Tu historial, fotos y audios guardados no se adjuntan automáticamente. El registro manual funciona sin conexión y sin IA.';

  @override
  String get yourDataSyncTitle => 'QUÉ SE SINCRONIZA, SOLO SI LO ACTIVAS';

  @override
  String get yourDataSyncBody =>
      'La sincronización en la nube está desactivada hasta que la habilitas con una cuenta iniciada. Incluye las mediciones y registros compatibles; no es una copia de seguridad completa de todas las áreas. Revisa los detalles de privacidad antes de activar la sincronización o las fuentes de datos externas.';

  @override
  String get yourDataProofTitle => 'COMPRUÉBALO';

  @override
  String get yourDataProofBody =>
      'El registro manual y los análisis locales disponibles funcionan sin conexión. La IA en línea opcional necesita conexión, un servicio disponible y tu autorización del texto exacto en cada solicitud. La sincronización en la nube es una decisión aparte; el registro manual sigue disponible cuando no hay IA.';

  @override
  String get yourDataYoursTitle => 'TUS DATOS TE PERTENECEN';

  @override
  String get yourDataBackupCta => 'Crea una copia de seguridad';

  @override
  String get yourDataPolicyCta => 'Política de privacidad';

  @override
  String get todayCaptureHint => 'Escribe: “café 45, agua 500, dormí 8 horas”';

  @override
  String get todayCaptureVoiceStart => 'Cuenta tu día';

  @override
  String get todayCaptureVoiceStop => 'Detener e insertar el texto';

  @override
  String get todayCaptureVoiceUnavailable =>
      'La entrada de voz no está disponible en este dispositivo o idioma. Puedes escribir en su lugar.';

  @override
  String todayCaptureSaved(Object count) {
    return '$count registros guardados';
  }

  @override
  String get captureSheetTitle => 'ESTO ES LO QUE ENTENDÍ';

  @override
  String get captureSheetUnknown => 'no se entendió; no se guardará';

  @override
  String get captureSheetUnknownLabel => 'No se entendió';

  @override
  String get captureSheetLowConfidence => 'revisa esto';

  @override
  String get captureSheetEdit => 'Corregir valor';

  @override
  String get captureSheetEditInvalid =>
      'Este valor no corresponde a este tipo de registro.';

  @override
  String captureSheetApply(Object count) {
    return 'Agregar $count registros';
  }

  @override
  String get captureSheetCancel => 'Cancelar';

  @override
  String get captureTypeExpense => 'Gasto';

  @override
  String get captureTypeIncome => 'Ingreso';

  @override
  String get captureTypeWater => 'Agua';

  @override
  String get captureTypeSleep => 'Sueño';

  @override
  String get captureTypeCaffeine => 'Cafeína';

  @override
  String get captureTypeWorkout => 'Ejercicio';

  @override
  String get captureTypeSteps => 'Pasos';

  @override
  String get captureTypeMood => 'Ánimo';

  @override
  String get captureTypeBill => 'Factura';

  @override
  String get captureTypeAppointment => 'Cita';

  @override
  String get captureTypeWarranty => 'Garantía';

  @override
  String get captureTypeReceipt => 'Recibo';

  @override
  String get captureSheetDateNeeded => 'falta la fecha';

  @override
  String get captureTwinTitle => 'Parece un duplicado';

  @override
  String get captureTwinBody =>
      'Ya guardaste algo muy parecido. ¿Agregarlo de todos modos?';

  @override
  String get captureTwinAdd => 'Agregar de todos modos';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count ya guardado(s): omitido(s)';
  }

  @override
  String get financeDueTitle => 'VENCE AHORA';

  @override
  String get financeDueConfirm => 'Registrar';

  @override
  String get financeDueSkip => 'Omitir';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title registrado';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / año';
  }

  @override
  String get financeSubsDueBadge => 'vence ahora';

  @override
  String get financeSubKindSubscription => 'Suscripción';

  @override
  String get financeSubKindBill => 'Factura';

  @override
  String get financeSubKindRent => 'Renta';

  @override
  String get financeSubKindSalary => 'Sueldo';

  @override
  String get financeSubsFieldNextCharge =>
      'Próxima fecha de vencimiento (opcional)';

  @override
  String get financeBudgetMethodFlat => 'Libre';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Base cero';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Sin asignar: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Asignado de más: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Cada unidad tiene una tarea.';

  @override
  String get financeBudgetNoIncomeNote =>
      'No hay ingresos registrados este mes: no se pueden calcular objetivos y no los inventamos.';

  @override
  String get financeBudgetApply503020 =>
      'Aplicar a partir de los ingresos reales';

  @override
  String get financeBudget503020Applied =>
      'Se definieron 3 sobres con los ingresos reales de este mes';

  @override
  String get financeBudgetCatNeeds => 'Necesidades';

  @override
  String get financeBudgetCatWants => 'Deseos';

  @override
  String get financeBudgetCatSavings => 'Ahorros';

  @override
  String get financeReflectTitle => 'REFLEXIÓN SEMANAL';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Esta semana gastaste $amount; $category fue la categoría principal.';
  }

  @override
  String get financeReflectQuestion =>
      '¿Qué gastos te hicieron sentir bien y cuáles fueron por costumbre? Sin juzgar, solo para observar.';

  @override
  String get financeReflectCta => 'Escribe una nota';

  @override
  String get financeReflectJournalTitle => 'Reflexión semanal sobre el dinero';

  @override
  String get financeReflectSaved => 'Guardado en tu diario';

  @override
  String get financeDueNotifTitle => 'Hay un concepto recurrente por vencer';

  @override
  String get financeDueNotifBody =>
      'Confírmalo u omítelo en Finanzas: no se registra nada sin tu intervención.';

  @override
  String get financeReflectNotifTitle =>
      'Reflexión de 2 minutos sobre el dinero';

  @override
  String get financeReflectNotifBody =>
      'La semana termina: un vistazo rápido a dónde se fue el dinero.';

  @override
  String get brainInsightHideWrong => 'Incorrecto · ocultar';

  @override
  String get brainMiniChartInsufficient => 'datos insuficientes';

  @override
  String get brainAskFieldHint => 'Hazle una pregunta a tu Cerebro…';

  @override
  String get brainAnswerNeedsModel =>
      'La IA no está disponible. Tus datos guardados y los patrones locales siguen disponibles.';

  @override
  String get brainAnswerRoleTag => 'CEREBRO';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'Basado en $count celdas: solo tus datos.';
  }

  @override
  String get brainSettingsTopBar => 'Configuración del Cerebro';

  @override
  String get brainSettingsSubtitle =>
      'Administra la disponibilidad del Cerebro, el almacenamiento local y las opciones de privacidad.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRIVACIDAD';

  @override
  String get brainSettingsPreparing => 'Preparando…';

  @override
  String get brainSettingsCycleSection => '🩸 SEGUIMIENTO DEL PERÍODO / CICLO';

  @override
  String get brainSettingsCycleDesc =>
      'Se guarda por completo en tu dispositivo. Si lo activas, aparecerá una tarjeta del ciclo en Hoy; la información de las fases se incorporará a tus análisis junto con el ánimo y el sueño.';

  @override
  String get brainSettingsOpenCycleTracking => 'Activar seguimiento del ciclo';

  @override
  String get brainSettingsCycleCardOpened =>
      'Tarjeta del ciclo activada en Hoy.';

  @override
  String get brainSettingsStatsSection => '📊 ESTADÍSTICAS DEL CEREBRO';

  @override
  String get brainSettingsReportDesc =>
      '¿La IA mostró algo incorrecto o inapropiado? Repórtalo: el reporte permanece privado en este dispositivo.';

  @override
  String get aiReportTitle => 'Reportar una respuesta de IA';

  @override
  String get aiReportSubtitle =>
      'Marca una respuesta de IA incorrecta o inapropiada. Tu reporte se guarda en este dispositivo; también puedes enviarlo tú mismo al soporte por correo.';

  @override
  String get aiReportReasonInaccurate => 'Incorrecta';

  @override
  String get aiReportReasonInappropriate => 'Inapropiada';

  @override
  String get aiReportReasonUnhelpful => 'Poco útil';

  @override
  String get aiReportReasonOther => 'Otra';

  @override
  String get aiReportNoteHint => 'Agrega detalles (opcional)';

  @override
  String get aiReportSubmit => 'Enviar reporte';

  @override
  String get aiReportSaved =>
      'Gracias: tu reporte se guardó en este dispositivo.';

  @override
  String get brainSettingsResetSection => '🗑 REINICIAR CEREBRO';

  @override
  String get brainSettingsResetDesc =>
      'Elimina permanentemente todas las celdas de conocimiento de tu Cerebro. No se puede deshacer: ten cuidado.';

  @override
  String get brainSettingsResetting => 'Reiniciando…';

  @override
  String get brainSettingsResetButton => 'Reiniciar Cerebro';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Tu Cerebro permanece en este dispositivo; la IA en línea solo recibe el texto que autorizas en cada solicitud. Las sugerencias son informativas; no son consejos médicos ni de inversión.';

  @override
  String get brainSettingsDisclaimer =>
      'Las sugerencias del Cerebro usan la información disponible en la app. Son solo informativas, no diagnósticos ni consejos de inversión.';

  @override
  String get brainSettingsPrivacyCard =>
      'Los registros del Cerebro se guardan en este dispositivo. Aquí se muestra el estado del almacenamiento, incluida una advertencia si los registros son temporales. La IA en línea opcional envía solo el texto que autorizas en cada solicitud; la sincronización en la nube y las fuentes externas son decisiones aparte.';

  @override
  String get brainStorageFallbackWarning =>
      'No se pudo abrir la base de datos cifrada del Cerebro en este dispositivo, por lo que funciona en memoria temporal: lo que escribas en esta sesión NO se guardará y se perderá al cerrar la app. Reiniciar la app suele resolverlo.';

  @override
  String get brainSettingsModelLabel => 'Modelo';

  @override
  String get brainSettingsTierLabel => 'Nivel';

  @override
  String get brainSettingsStatusLabel => 'Estado';

  @override
  String get brainSettingsStatusLoaded => 'Cargado';

  @override
  String get brainSettingsCapabilitiesLabel => 'Funciones';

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
  String get brainCapabilityTranscribe => 'Transcripción de voz';

  @override
  String get brainCapabilityVision => 'Comprensión visual';

  @override
  String get brainSettingsCellCountEmpty =>
      'Tu Cerebro aún no tiene celdas de conocimiento. Agrega información con “Configurar Cerebro” o procesa tu día con “Z-Report”.';

  @override
  String brainSettingsCellCount(Object count) {
    return 'Tu Cerebro tiene $count celdas de conocimiento.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'No se pudo cargar el modelo. Revisa la memoria disponible del dispositivo. Las descargas nuevas requieren conexión, autorización de descarga y una credencial verificada de Hugging Face. Puedes reintentarlo.';

  @override
  String get brainSettingsResetDone => 'Tu Cerebro se reinició.';

  @override
  String get brainSettingsResetDialogBody =>
      'Se eliminarán permanentemente TODAS las celdas de conocimiento de tu Cerebro: perfil de salud, metas, días procesados y patrones extraídos.';

  @override
  String get brainSettingsResetIrreversible =>
      'Esta acción no se puede deshacer.';

  @override
  String get brainSettingsCancel => 'Cancelar';

  @override
  String get brainSetupTopBar => 'Configurar Cerebro';

  @override
  String get brainSetupTitle => 'Dale información a tu Cerebro';

  @override
  String get brainSetupSubtitle =>
      'La información que proporcionas permanece EN TU DISPOSITIVO y forma tu Cerebro personal. No se adjunta automáticamente a las solicitudes de IA en línea: la IA opcional envía solo el texto que autorizas cada vez. Comparte lo que quieras; todo es opcional.';

  @override
  String get privacyHook3 =>
      'La IA en línea opcional necesita conexión y tu autorización del texto exacto en cada solicitud. La autorización indica el proveedor y el modelo. Los registros manuales funcionan sin IA.';

  @override
  String get brainSetupHealthSection => '🩺 PERFIL DE SALUD';

  @override
  String get brainSetupHealthDesc =>
      'Ayuda al Cerebro a ofrecer sugerencias seguras: lo que agregues es contexto, no un diagnóstico.';

  @override
  String get brainSetupDiseasesLabel => 'Enfermedades';

  @override
  String get brainSetupDiseasesHint => 'p. ej., diabetes tipo 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergias';

  @override
  String get brainSetupAllergiesHint => 'p. ej., cacahuates, polen';

  @override
  String get brainSetupMedicationsLabel => 'Medicamentos';

  @override
  String get brainSetupMedicationsHint => 'p. ej., metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementos';

  @override
  String get brainSetupSupplementsHint => 'p. ej., vitamina D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 MI YO ACTUAL';

  @override
  String get brainSetupCurrentSelfHint =>
      '¿Cómo te describirías en este momento?';

  @override
  String get brainSetupDreamSelfSection => '✨ MI YO IDEAL';

  @override
  String get brainSetupDreamSelfHint => '¿En quién quieres convertirte?';

  @override
  String get brainSetupGoalsSection => '🎯 METAS';

  @override
  String get brainSetupGoalsDesc => 'Pueden ser concretas o abstractas.';

  @override
  String get brainSetupGoalsLabel => 'Tus metas';

  @override
  String get brainSetupGoalsHint =>
      'Correr un maratón / Menos tiempo de pantalla…';

  @override
  String get brainSetupSeeding => 'Creando Cerebro…';

  @override
  String get brainSetupBuildButton => 'Crear mi Cerebro';

  @override
  String get brainSetupSkipButton => 'Omitir por ahora';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Agrega al menos un dato para crear tu Cerebro: una enfermedad, una meta o “mi yo actual”.';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Tu Cerebro se creó con $count datos.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Tu Cerebro se creó con $count datos. Ya puede interpretar tus días usando solo tu información.';
  }

  @override
  String get brainSetupResultEmpty =>
      'No se encontró información para agregar al Cerebro. Si quieres, completa los campos e inténtalo de nuevo.';

  @override
  String get brainSetupResultRoleTag => 'CEREBRO · CREADO';

  @override
  String get brainSetupDisclaimer =>
      'La información que proporcionas permanece en tu dispositivo. Las sugerencias son solo informativas; no son diagnósticos ni consejos de inversión.';

  @override
  String get brainSetupAddButton => 'Agregar';

  @override
  String get brainZReportMicFailed =>
      'No se pudo iniciar el micrófono: la grabación no comenzó y no se capturó nada. Revisa el permiso del micrófono o escribe tu día abajo.';

  @override
  String get brainZReportMicDenied =>
      'Se denegó el acceso al micrófono, así que la grabación no empezó. Para permitirlo, abre Ajustes, entra en los permisos de esta app y activa el micrófono — o escribe tu día abajo.';

  @override
  String get brainZReportMicOpenSettings => 'Abrir ajustes';

  @override
  String get brainZReportPhotoPrompt =>
      'Describe los alimentos y bebidas que ves en esta foto e indica aproximadamente las porciones. Responde con una frase breve. Si no estás seguro, dilo en lugar de adivinar.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Algunas fotos no se pudieron analizar y se omitieron. Revisa el texto de arriba antes de procesarlo.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'No se analizaron tus fotos: el análisis de fotos no está disponible en este momento. No se agregaron al reporte de hoy.';

  @override
  String get brainZReportAbsentValue => 'no ocurrió';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Procesa tu día en el Cerebro';

  @override
  String get brainZReportSubtitle =>
      'Por la noche, describe tu día en unas frases: el Cerebro aprende solo de TUS datos, que se quedan en tu dispositivo. Si usas la IA en línea para procesarlos, solo se envía el texto que autorizas.';

  @override
  String get brainZReportVoiceSection => '🎙 REPORTE DE VOZ';

  @override
  String get brainZReportVoiceDesc =>
      'Inicia la grabación, cuenta cómo fue tu día y detenla. Después de la transcripción podrás editar el texto abajo o escribirlo tú mismo.';

  @override
  String get brainZReportFoodSection => '🍽 FOTO DE COMIDA';

  @override
  String get brainZReportFoodDesc =>
      'Fotografía tus comidas: cuando la IA esté lista, analizará automáticamente cada imagen (tipo de alimento y porción).';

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
  String get brainZReportProcessing => 'El Cerebro está procesando…';

  @override
  String get brainZReportEmptyNote =>
      'Para procesar, primero describe tu día en unas frases o agrega una foto de comida.';

  @override
  String get brainZReportNoMetrics =>
      'Aún no se pudo extraer nada medible de este reporte.';

  @override
  String brainZReportResultProcessed(Object count) {
    return 'Se procesaron $count mediciones en el Cerebro. Tu día ya forma parte de los patrones entre áreas.';
  }

  @override
  String get brainZReportResultRoleTag => 'CEREBRO · PROCESADO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Estas métricas esperan confirmación por un posible registro duplicado: $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      '¿Qué hiciste hoy? Por ejemplo: “Tomé 2 litros de agua, di 8,000 pasos y caminé 30 minutos por la tarde…”.';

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
      'Las sugerencias son solo informativas; no son diagnósticos ni consejos de inversión.';

  @override
  String get brainCycleOptInQuestion =>
      '¿Quieres llevar un seguimiento de tu período / ciclo?';

  @override
  String get brainCycleOptInPrivacy =>
      'Todo permanece en tu dispositivo y nunca sale de él. Puedes desactivarlo y eliminar todos los datos cuando quieras.';

  @override
  String get brainCycleOptInYes => 'Sí, configurarlo';

  @override
  String get brainCycleOptInNo => 'No';

  @override
  String get brainCycleOptInSkip => 'Omitir por ahora';

  @override
  String get brainCycleSetupTitle => 'CONFIGURACIÓN DEL CICLO';

  @override
  String get brainCycleAvgLength => 'Duración promedio del ciclo';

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
  String get brainCycleStatusPregnancy => 'Embarazo';

  @override
  String get brainCycleStatusBreastfeeding => 'Lactancia';

  @override
  String get brainCycleStatusBirthControl => 'Anticonceptivos';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopausia';

  @override
  String get brainCycleSyncAction => 'Actualizar con datos de salud';

  @override
  String get brainCycleSyncDialogTitle =>
      '¿Actualizar la fecha de referencia del ciclo?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Tus datos de salud indican que el último período comenzó el $date. ¿Quieres usar esta fecha como referencia del ciclo?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Actualizar';

  @override
  String get brainCycleSyncDialogCancel => 'Cancelar';

  @override
  String get brainCycleSyncNoData =>
      'No se encontró ningún período en tus datos de salud.';

  @override
  String get brainCycleSyncDenied =>
      'Permiso denegado. Activa el acceso en la configuración de Salud para sincronizar.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Lee directamente de Apple Health / Health Connect. Nada sale de tu dispositivo.';

  @override
  String get brainMoodErrorRead =>
      'No se pudo leer en este momento. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodRetry => 'Intentar de nuevo';

  @override
  String get brainMoodTodayLabel => 'HOY';

  @override
  String get brainMoodEditLink => 'editar';

  @override
  String get brainMoodRow => 'Tu ánimo';

  @override
  String get brainEnergyRow => 'Energía';

  @override
  String get brainMoodFormTitle => '¿CÓMO ESTÁS HOY?';

  @override
  String get brainMoodLabel => 'Ánimo';

  @override
  String get brainMoodFactorsLabel => 'Factores que influyen';

  @override
  String get brainMoodFactorsHide => 'ocultar';

  @override
  String get brainMoodFactorsAdd => 'agregar';

  @override
  String get brainMoodSaving => 'Guardando…';

  @override
  String get brainMoodSave => 'Guardar';

  @override
  String get brainMoodHistoryDisconnected =>
      'No se pudo conectar. Tus datos están seguros en tu dispositivo.';

  @override
  String get brainMoodHistoryEmpty =>
      'Aún no tienes registros de ánimo. Agrega el primero.';

  @override
  String get brainMoodHistoryLast30 => 'Últimos 30 días';

  @override
  String get brainMoodHistorySubtitle =>
      'Tu ánimo día a día. Más alto = mejor.';

  @override
  String get brainMoodHistoryRecentEntries => 'REGISTROS RECIENTES';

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
    return 'Vuelve a empezar: tu mejor racha fue de $days días 💪';
  }

  @override
  String get brainStreakOneDay => '1 día';

  @override
  String brainStreakDays(Object count) {
    return '$count días';
  }

  @override
  String get brainStreakFreezeActive =>
      'Protección activa: tu racha está a salvo';

  @override
  String get brainStreakHeatmapEmpty =>
      'Aún no hay datos. Completa tu primer día.';

  @override
  String get brainStreakLegendCompleted => 'completado';

  @override
  String get brainStreakLegendSkipped => 'omitido';

  @override
  String get brainStreakLegendMissed => 'sin completar';

  @override
  String get brainStreakBadgeDay => 'días';

  @override
  String get brainDomainAddAction => '+ Agregar';

  @override
  String get brainDomainTodayLabel => 'HOY';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Aún no hay resumen de hoy. Se irá completando a lo largo del día.';

  @override
  String get educationAreaTitle => 'Áreas · Educación';

  @override
  String get educationPillToday => 'Hoy';

  @override
  String get educationPillCourses => 'Cursos';

  @override
  String get educationPillBooks => 'Libros';

  @override
  String get educationCoursesEmpty => 'Aún no agregaste ningún curso.';

  @override
  String get educationBooksEmpty => 'Aún no agregaste ningún libro.';

  @override
  String get lifeDailySummaryTitle => 'Resumen diario';

  @override
  String get domainContentEmptyDefault =>
      'Aún no hay datos. Agrega tu primer registro.';

  @override
  String get healthRoleCoach => 'ENTRENADOR';

  @override
  String get brainMetricWater => 'Agua';

  @override
  String get brainMetricSleep => 'Sueño';

  @override
  String get brainMetricSteps => 'Pasos';

  @override
  String get brainMetricMood => 'Ánimo';

  @override
  String get brainMetricWorkout => 'Entrenamiento';

  @override
  String get brainMetricWeight => 'Peso';

  @override
  String get brainMetricCaffeine => 'Cafeína';

  @override
  String get brainMetricScreenTime => 'Tiempo de pantalla';

  @override
  String get brainMetricMeditation => 'Meditación';

  @override
  String get brainMetricReading => 'Lectura';

  @override
  String get brainMetricGratitude => 'Gratitud';

  @override
  String get brainMetricEnergy => 'Energía';

  @override
  String get brainMetricCyclePhase => 'Fase del ciclo';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Revisar';

  @override
  String get educationAddTaskTemplateChip => 'Agregar tarea / plantilla';

  @override
  String get educationHubSheetTitle => 'Educación · Agregar tarea / plantilla';

  @override
  String get educationHubSheetSubtitle =>
      'Tarea rápida, plantilla lista para usar o herramientas avanzadas.';

  @override
  String get educationSectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get educationHubNewTaskTitle => 'Nueva tarea';

  @override
  String get educationHubNewTaskSub => 'Agregar curso, libro o trabajo';

  @override
  String get educationHubNewBookTitle => 'Nuevo libro';

  @override
  String get educationHubNewBookSub => 'Agregar a la lista de lectura';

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
      'Repetición espaciada, recuerdo activo, Feynman';

  @override
  String get educationSectionAdvancedTools => 'HERRAMIENTAS AVANZADAS';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planificación semanal';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Objetivos semanales de estudio por curso';

  @override
  String get educationHubWeeklyReviewTitle => 'Revisión semanal';

  @override
  String get educationHubWeeklyReviewSub =>
      'Compara el tiempo de estudio registrado con tu plan semanal';

  @override
  String get educationHubRoutineTemplatesTitle => 'Plantillas de rutinas';

  @override
  String get educationHubRoutineTemplatesSub => 'Bloques de estudio matutino';

  @override
  String get educationHubHistoryTitle => 'Historial';

  @override
  String get educationHubHistorySub => 'Historial de estudio registrado';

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
  String get educationPomodoroFocusMode => 'modo de concentración';

  @override
  String get educationPomodoroShortBreak => 'descanso corto';

  @override
  String get educationPomodoroLongBreak => 'descanso largo';

  @override
  String get educationPomodoroPause => 'Pausar';

  @override
  String get educationPomodoroResume => 'Reanudar';

  @override
  String get educationPomodoroBreak => 'Descanso';

  @override
  String get educationPomodoroReset => 'Reiniciar';

  @override
  String get educationPomodoroTodaySessions => 'Registros de estudio de hoy';

  @override
  String get educationPomodoroTodayTotalFocus => 'Tiempo de estudio de hoy';

  @override
  String get educationHistoryAppBar => 'Educación · Historial';

  @override
  String get educationHistoryStudyHistory => 'HISTORIAL DE ESTUDIO';

  @override
  String get educationHistorySubtitle => 'Constancia y semanas recientes.';

  @override
  String get educationHistoryEmpty =>
      'Aún no hay tiempo de estudio registrado. Las sesiones Pomodoro finalizadas y los registros de estudio que ingreses crearán tu historial aquí.';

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
  String get educationHistoryConsistencyHeatmap => 'Mapa de constancia';

  @override
  String get educationHistoryLast90Days => 'Últimos 90 días';

  @override
  String get educationRoutineEditorAppBar => 'Educación · Editar horario';

  @override
  String get educationRoutineEditorNoBlocks => 'No hay bloques para este día';

  @override
  String get educationRoutineEditorAddBlock => 'Agregar bloque';

  @override
  String get educationRoutineEditorNewBlock => 'NUEVO BLOQUE';

  @override
  String get educationRoutineEditorAddStudyBlock =>
      'Agrega un bloque de estudio';

  @override
  String get educationRoutineEditorTitleHint =>
      'Título (p. ej., estudio matutino)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Inicio: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Fin: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Materia (opcional)';

  @override
  String get educationTaskDetailTitleFallback => 'Tarea';

  @override
  String get educationTaskDetailNotFound => 'No se encontró la tarea.';

  @override
  String get educationTaskDetailNoEstimate => 'Sin estimación';

  @override
  String get educationTaskDetailCompleted => 'Completada';

  @override
  String get educationTaskDetailInProgress => 'En curso';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Trabajaste $minutes min hoy';
  }

  @override
  String get educationTaskDetailProgress => 'PROGRESO';

  @override
  String get educationTaskDetailAddSession => 'AGREGAR SESIÓN DE ESTUDIO';

  @override
  String get educationTaskDetailMinutesHint => 'Minutos';

  @override
  String get educationTaskDetailAddSessionButton => 'Agregar sesión';

  @override
  String get educationTaskDetailMarkCompleted => 'Marcar como completada';

  @override
  String get educationTaskDetailTaskCompleted => 'Tarea completada';

  @override
  String get educationTaskDetailTodayActivity => 'ACTIVIDAD DE HOY';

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
    return '$percent% · $minutes min trabajados';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes min · $percent% guardado';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Educación · Medición';

  @override
  String get educationTrackerDetailNotFound => 'No se encontró la medición.';

  @override
  String get educationTrackerDetailCurrentProgress => 'PROGRESO ACTUAL';

  @override
  String get educationTrackerDetailThisWeek => 'Esta semana';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '$minutes minutos por debajo del objetivo';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Según lo planeado';

  @override
  String get educationTrackerDetailGoals => 'METAS';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Meta semanal';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Meta mensual';

  @override
  String get educationTrackerDetailDeadline => 'Fecha límite';

  @override
  String get educationTrackerDetailHealthScore =>
      'PUNTUACIÓN DE SALUD DE LA MEDICIÓN';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Puntuación: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• ¡Todo va muy bien!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Puntuación: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Registros constantes...';

  @override
  String get educationTrackerDetailForecast => 'PRONÓSTICO A LARGO PLAZO';

  @override
  String get educationTrackerDetailForecastLocked =>
      'A tu ritmo actual (promedio de 140 min/semana), alcanzarás ~78% de tu meta anual.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugerencia de meta adaptable';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '¡Superaste tu meta semanal ($percent%)! ¿La aumentamos un 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Aplicar';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Agregar al plan de mañana (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Agregar al paquete semanal';

  @override
  String get educationWeeklyReviewAppBar => 'Educación · Revisión semanal';

  @override
  String get educationWeeklyReviewExporting => 'Exportando reporte...';

  @override
  String get educationWeeklyReviewThisWeek => 'ESTA SEMANA';

  @override
  String get educationWeeklyReviewSubtitle => 'Tu rendimiento semanal.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'RENDIMIENTO SEMANAL';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours de estudio';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Completaste el $score% de tus metas esta semana.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'POR MATERIA';

  @override
  String get educationWeeklyReviewAiCoachTag =>
      'ENTRENADOR DE IA · PRÓXIMA SEMANA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Ajustar metas automáticamente';

  @override
  String get educationAnalyticsAppBar => 'Educación · Análisis';

  @override
  String get educationAnalyticsSubtitle => 'Mapa de tus 30 días.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Horas totales';

  @override
  String get educationAnalyticsKpiActiveDays => 'Días activos';

  @override
  String get educationAnalyticsKpiStreak => 'Racha';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Concentración %';

  @override
  String get educationAnalyticsDailyHours => 'ÚLTIMOS 30 DÍAS · HORAS DIARIAS';

  @override
  String get educationAnalyticsLegendLow => 'bajo';

  @override
  String get educationAnalyticsLegendHigh => 'alto';

  @override
  String get educationAnalyticsLegendToday => 'hoy';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSIDAD DE CONCENTRACIÓN POR HORA';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'DISTRIBUCIÓN POR MATERIA';

  @override
  String get educationAnalyticsFootnote =>
      'El porcentaje de concentración considera las interrupciones y el uso del teléfono durante Pomodoro. La intensidad por hora abarca los últimos 90 días.';

  @override
  String get educationWeeklyPlanAppBar => 'Educación · Plan semanal';

  @override
  String get educationWeeklyPlanGoalLabel => 'META SEMANAL';

  @override
  String get educationWeeklyPlanSetGoal => 'Define tu meta.';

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
  String get financePillPortfolio => 'Portafolio';

  @override
  String get financePillBudget => 'Presupuesto';

  @override
  String get financePillGoals => 'Metas';

  @override
  String get financePillSubscriptions => 'Suscripciones';

  @override
  String get financePillNews => 'Noticias';

  @override
  String get financeTopBarHome => 'Áreas · Finanzas';

  @override
  String get financeTopBarPortfolio => 'Finanzas · Portafolio';

  @override
  String get financeTopBarBudget => 'Finanzas · Presupuesto';

  @override
  String get financeTopBarGoals => 'Finanzas · Metas';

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
      'Agregar transacción / plantilla';

  @override
  String get financeHubSheetTitle =>
      'Finanzas · Agregar transacción / plantilla';

  @override
  String get financeHubSheetSubtitle =>
      'Transacción rápida, plantilla financiera lista para usar o administración.';

  @override
  String get financeSectionQuickTransaction => 'TRANSACCIÓN RÁPIDA';

  @override
  String get financeHubQuickEntryTitle => 'Registro rápido de transacciones';

  @override
  String get financeHubQuickEntrySub =>
      'Ingreso, gasto, transferencia · en un formulario';

  @override
  String get financeSectionFinanceTemplates => 'PLANTILLAS FINANCIERAS';

  @override
  String get financeHubBudgetSystemsTitle => 'Sistemas de presupuesto';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, base cero, sobres · 4 sistemas';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Estrategias de inversión';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3 fondos, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Planes para pagar deudas';

  @override
  String get financeHubDebtPlansSub =>
      'Bola de nieve, avalancha, consolidación';

  @override
  String get financeSectionManagement => 'ADMINISTRACIÓN';

  @override
  String get financeHubPortfolioMgmtTitle => 'Administración del portafolio';

  @override
  String get financeHubPortfolioMgmtSub => 'Distribución de activos';

  @override
  String get financeHubBudgetSub => 'Límites por categoría';

  @override
  String get financeHubGoalsSub => 'Fondo de emergencia, vivienda, vacaciones';

  @override
  String get financeHubSubscriptionsSub => 'Ver activas y sin usar';

  @override
  String get financeHubNewsSub => 'Mercado y portafolio';

  @override
  String get financeHubRulesTitle => 'Reglas automáticas de categoría';

  @override
  String get financeHubRulesSub => 'Comercio → categoría';

  @override
  String get financeHeroNetWorthLabel => 'PATRIMONIO NETO';

  @override
  String get financeEntryAddIncomeTitle => 'Agregar ingreso';

  @override
  String get financeEntryAddExpenseTitle => 'Agregar gasto';

  @override
  String get financeEntryAddSavingsTitle => 'Agregar ahorro';

  @override
  String get financeEntryDefaultTitle => 'Finanzas';

  @override
  String get financeEntryNounIncome => 'Ingreso';

  @override
  String get financeEntryNounExpense => 'Gasto';

  @override
  String get financeEntryNounSavings => 'Ahorros';

  @override
  String get financeEntryNounRecord => 'Registro';

  @override
  String get financeEntryTodaysTotal => 'Total de hoy';

  @override
  String get financeEntryAmountLabel => 'MONTO';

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
  String get financeEntryInvalidAmountSnack => 'Ingresa un monto válido';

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
  String get financeQuickAddTagPlaceholder => '+ agregar etiqueta';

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
  String get financeCategoryOther => 'Otra';

  @override
  String get financeQuickAiCategorized =>
      'Lo marqué en la categoría “Supermercado”.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Ubicación + monto + hora → coincide con el patrón de compras de Migros. Si es incorrecto, cámbialo abajo.';

  @override
  String get financeBudgetSectionCategories => 'CATEGORÍAS';

  @override
  String get financeBudgetSectionFixedExpenses => 'GASTOS FIJOS (automáticos)';

  @override
  String get financeRulesBackLabel => 'Finanzas';

  @override
  String get financeRulesNewRuleLink => '+ Nueva regla';

  @override
  String get financeRulesHeroTitle => 'Reglas automáticas\nde categoría.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGLAS AUTOMÁTICAS DE CATEGORÍA · $count ACTIVAS';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '“Cuando llega una transacción, se revisan estas reglas en orden y se asigna la primera categoría que coincida”.';

  @override
  String get financeRulesStatActive => 'reglas activas';

  @override
  String get financeRulesStatTotal => 'reglas totales';

  @override
  String get financeRulesStatAccuracy => 'tasa de aciertos';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Se eliminó la regla “$name”';
  }

  @override
  String get financeRulesFooterNote =>
      'Las reglas se aplican en orden: gana la primera coincidencia. Las transacciones nuevas se clasifican automáticamente; siempre puedes cambiar la categoría manualmente.';

  @override
  String get financeRulesDismissDelete => 'Eliminar';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'prioridad $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '“Aún no hay reglas. Agrega una para clasificar automáticamente las próximas transacciones”.';

  @override
  String get financeRulesCreateFirstButton => '+ Crear primera regla';

  @override
  String get financeRulesEditorTitle => 'Nueva regla.';

  @override
  String get financeRulesEditorSubtitle =>
      '“Escribe una condición y elige la categoría de destino. La probaré en la primera transacción”.';

  @override
  String get financeRulesEditorIfLabel => 'SI';

  @override
  String get financeRulesFieldDescription => 'descripción';

  @override
  String get financeRulesFieldAmount => 'monto';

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
      '“A partir de ahora, las transacciones que coincidan con esta regla se clasificarán automáticamente al agregarlas. Las existentes conservarán su categoría”.';

  @override
  String get financeRulesCancelButton => 'Cancelar';

  @override
  String get financeRulesSaveButton => 'Guardar regla';

  @override
  String get financeGoalsSectionActive => 'METAS ACTIVAS';

  @override
  String get financeGoalsSectionCompleted => 'COMPLETADAS';

  @override
  String get financeGoalsHeaderLabel => 'PROGRESO TOTAL DE LAS METAS';

  @override
  String get financeNewsSectionMarketSummary => 'RESUMEN DEL MERCADO';

  @override
  String get financeNewsHeroTitle => 'Titulares de hoy.';

  @override
  String get financeNewsEmptyState => 'No hay noticias.';

  @override
  String get financeNewsSentimentPositive => 'Alcista';

  @override
  String get financeNewsSentimentNegative => 'Bajista';

  @override
  String get financeNewsSentimentNeutral => 'Neutral';

  @override
  String get financePortfolioSectionAllocation => 'DISTRIBUCIÓN';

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
  String get financeSubsAddButton => '+ Agregar suscripción';

  @override
  String get financeSubsCancelBothLink => 'Cancelar ambas →';

  @override
  String get financeSubsFooterNote =>
      'Los datos de uso se calculan a partir de tus estados de cuenta guardados y de la frecuencia con que abres la app.';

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
  String get healthAddRoutineLog => 'Agregar rutina / registro';

  @override
  String get healthStressNowLevel => 'NIVEL ACTUAL DE ESTRÉS';

  @override
  String get healthStressCalm => 'Calma';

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
  String get healthValueHintExample => 'p. ej., 75.5';

  @override
  String get healthSaveButton => 'Guardar';

  @override
  String get healthRecentMeasurements => 'MEDICIONES RECIENTES';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value guardado';
  }

  @override
  String get healthHubSheetTitle => 'Salud · Agregar rutina / registro';

  @override
  String get healthHubSheetSubtitle =>
      'Elige un registro rápido, una plantilla lista o el centro de administración.';

  @override
  String get healthQuickLog => 'REGISTRO RÁPIDO';

  @override
  String get healthAddActivity => 'Agregar actividad';

  @override
  String get healthAddActivitySub =>
      'Entrenamiento, comida, medición: en un formulario';

  @override
  String get healthReadyTemplates => 'PLANTILLAS LISTAS';

  @override
  String get healthWorkoutPrograms => 'Programas de entrenamiento';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programas';

  @override
  String get healthNutritionPlans => 'Planes de alimentación';

  @override
  String get healthNutritionPlansSub =>
      'Mediterránea, keto, ayuno intermitente, definición/volumen · 9 planes';

  @override
  String get healthHubMedsTitle => 'Medicamentos';

  @override
  String get healthHubMedsSub => 'Registra qué tomas y cuándo';

  @override
  String get healthHubStretchTitle => 'Programa de estiramiento';

  @override
  String get healthHubStretchSub => 'Rutina de movilidad paso a paso';

  @override
  String get healthSupplementStacks => 'Combinaciones de suplementos';

  @override
  String get healthSupplementStacksSub =>
      'Mañana, noche, antes de entrenar · 8 combinaciones';

  @override
  String get healthManagement => 'ADMINISTRACIÓN';

  @override
  String get healthTrainingManagementMenu => 'Administración del entrenamiento';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, series, progreso';

  @override
  String get healthNutritionManagementMenu =>
      'Administración de la alimentación';

  @override
  String get healthNutritionManagementMenuSub =>
      'Objetivo de macros, plantilla de comidas';

  @override
  String get healthMedsSupplementMenu => 'Medicamentos y suplementos';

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
  String get healthStressAnalyticsMenu => 'Análisis de estrés';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frecuencia';

  @override
  String get healthIntegrationsMenu => 'Integraciones de salud';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Correlaciones y análisis de rendimiento y deficiencias';

  @override
  String get healthBiologyMenu => 'Biología y signos vitales';

  @override
  String get healthBiologyMenuSub =>
      'Tendencias de signos vitales, paneles sanguíneos y de nutrientes';

  @override
  String get healthBodyMenu => 'Medidas corporales';

  @override
  String get healthBodyMenuSub => 'Cintura, cadera, pecho y brazo';

  @override
  String get healthBloodworkMenu => 'Análisis de sangre';

  @override
  String get healthBloodworkMenuSub =>
      'Marcadores, rangos de referencia y tendencias';

  @override
  String get healthWellnessScoreMenu => 'Puntuación de bienestar';

  @override
  String get healthWellnessScoreMenuSub =>
      'Preparación diaria y desglose por área';

  @override
  String get healthReadinessLabel => 'PREPARACIÓN';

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
  String get healthMetricMovement => 'Movimiento';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGÍA Y SIGNOS VITALES';

  @override
  String get healthVitalTrendsTitle => 'Tendencias y panel de signos vitales.';

  @override
  String get healthVitalTrendsHeader => 'TENDENCIAS DE SIGNOS VITALES';

  @override
  String get healthBloodPanelHeader => 'PANEL SANGUÍNEO';

  @override
  String get healthLastBloodPanel => 'Último panel sanguíneo';

  @override
  String get healthNutrientPanelHeader => 'PANEL DE NUTRIENTES';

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
  String get healthDailyNutritionHeader => 'ALIMENTACIÓN DIARIA';

  @override
  String get healthTodaysBalanceTitle => 'Balance de hoy.';

  @override
  String get healthMealTimelineHeader => 'CRONOLOGÍA DE COMIDAS';

  @override
  String get healthLowProteinWarning =>
      'Consumo bajo de proteínas: podrías considerar un batido de proteínas.';

  @override
  String get healthMacroCalories => 'Calorías';

  @override
  String get healthMacroProtein => 'Proteínas';

  @override
  String get healthMacroCarbs => 'Carbohidratos';

  @override
  String get healthMacroFat => 'Grasas';

  @override
  String get healthTrainingTopBarLabel => 'Salud · Entrenamiento';

  @override
  String get healthFitnessBodyHeader => 'CONDICIÓN FÍSICA Y CUERPO';

  @override
  String get healthTrainingFormTitle => 'Entrenamiento y condición física.';

  @override
  String get healthWeeklyProgressHeader => 'PROGRESO SEMANAL';

  @override
  String get healthSparklineSoon => 'Minigráfica (próximamente)';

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
  String get healthStatFat => 'Grasas';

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
    return 'Confianza baja ($percent%). Faltan algunos datos (sueño, VFC o actividad).';
  }

  @override
  String get healthDomainDistribution => 'DESGLOSE POR ÁREA';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Últimos 7 días · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'CONFIANZA $percent%';
  }

  @override
  String get healthScoreLoadError =>
      'No se puede calcular la puntuación en este momento.';

  @override
  String get healthDimFitness => 'Condición física';

  @override
  String get healthDimStrength => 'Fuerza';

  @override
  String get healthDimSleep => 'Sueño';

  @override
  String get healthDimNutrition => 'Nutrición';

  @override
  String get healthDimStress => 'Estrés';

  @override
  String get healthDimCardio => 'Cardiometabólico';

  @override
  String get healthHowTitle => 'CÓMO SE CALCULA ESTA PUNTUACIÓN';

  @override
  String get healthHowShrinkage =>
      'Cada área recibe un nivel de confianza según la cantidad de datos registrados. Las áreas con baja confianza se acercan al valor neutro de 70 y pesan menos: pocos datos no pueden generar una puntuación sólida engañosa.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Peso $weight% · confianza $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: no se incluye; aún faltan datos';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Ajuste por carga del organismo: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Ajuste por equilibrio de recuperación: $delta';
  }

  @override
  String healthHowDataQuality(Object active, Object total, Object percent) {
    return '$active de $total áreas tienen datos suficientes · confianza promedio $percent%';
  }

  @override
  String get healthFactors => 'Factores';

  @override
  String get healthSuggestion => 'Sugerencia';

  @override
  String get healthMedicalDisclaimer =>
      'Solo con fines informativos; no es asesoramiento médico.';

  @override
  String get healthMedTopBarLabel => 'Salud · Medicación';

  @override
  String get healthMedSupplementHeader => 'MEDICAMENTOS Y SUPLEMENTOS';

  @override
  String get healthTodaysScheduleTitle => 'Horario de hoy.';

  @override
  String get healthTodaysScheduleHeader => 'HORARIO DE HOY';

  @override
  String get healthNoMedsToday => 'No hay medicamentos programados para hoy.';

  @override
  String get healthInteractionWarning => 'Advertencia de interacción';

  @override
  String get healthInteractionWarningBody =>
      'El magnesio y los antibióticos pueden interactuar si se toman con menos de 2 horas de diferencia.';

  @override
  String get healthSupplementStackHeader => 'COMBINACIÓN DE SUPLEMENTOS';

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
  String get healthAddPanelButton => '+ Agregar panel';

  @override
  String get healthDownloadPdf => 'Descargar en PDF';

  @override
  String get healthShareWithDoctor => 'Compartir con tu médico';

  @override
  String get healthBloodworkFooterHelp =>
      'Arrastra los PDF de tus análisis o toma una foto: la IA extrae los marcadores automáticamente. Los rangos de referencia se normalizan por laboratorio.';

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
  String get healthMarkerNotFound => 'No se encontró el marcador';

  @override
  String get healthEnterNewValue => 'Ingresar nuevo valor';

  @override
  String get healthReferenceRange => 'Rango de referencia';

  @override
  String get bloodTrendTitle => 'Tendencia';

  @override
  String get bloodTrendSingle =>
      'Necesitas al menos dos análisis para ver una tendencia: la curva aparecerá aquí después del próximo.';

  @override
  String get bloodTrendLatest => 'Más reciente';

  @override
  String get bloodTrendPrevious => 'Anterior';

  @override
  String get bloodTrendRising => 'En aumento';

  @override
  String get bloodTrendFalling => 'En descenso';

  @override
  String get bloodTrendStable => 'Estable';

  @override
  String get bloodConsultPersistent =>
      'Este valor estuvo fuera del rango de referencia en tus últimos dos análisis. Podrías considerar consultarlo con un profesional de la salud.';

  @override
  String get bloodConsultSevere =>
      'Este valor está muy alejado del rango de referencia. Podrías considerar consultarlo con un profesional de la salud.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS no diagnostica; esto es solo un resumen de tus datos. Habla con tu médico antes de tomar decisiones.';

  @override
  String get healthTrainingManagementTitle =>
      'Administración del entrenamiento';

  @override
  String get healthAddProgram => 'Agregar programa';

  @override
  String get healthMedsManagementTitle => 'Medicamentos y suplementos';

  @override
  String get healthNutritionLabTitle => 'Laboratorio de nutrición';

  @override
  String get healthRoutinesManagementTitle => 'Rutinas diarias y semanales';

  @override
  String get healthPss10ScreenTitle => 'Cuestionario PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Cronología de salud';

  @override
  String get healthConnectScreenTitle => 'Integraciones de salud';

  @override
  String get healthAnalyticsScreenTitle => 'Análisis de salud';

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
  String get homeVehicleNoneAdded => 'sin vehículo agregado';

  @override
  String homeVehicleService(Object date) {
    return 'servicio $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '${hours}h de sueño';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Racha de $days días';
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
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos',
      one: '1 hábito',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Áreas · Vida';

  @override
  String get lifeTopBarHabits => 'Vida · Hábitos';

  @override
  String get lifeTopBarQuarterlyPlan => 'Vida · Plan trimestral';

  @override
  String get lifeTopBarGoals => 'Vida · Metas';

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
  String get lifePillGoals => 'Metas';

  @override
  String get lifePillAlignment => 'Alineación';

  @override
  String get lifePillCharacter => 'Carácter';

  @override
  String get lifePillVision => 'Visión';

  @override
  String get lifeRoleTagPsychologist => 'PSICÓLOGO';

  @override
  String get lifeAddLife => 'Agregar a tu vida';

  @override
  String get lifeHeroAlignmentThisMonth => 'ALINEACIÓN DE ESTE MES';

  @override
  String get lifeTodayAlignmentQuestion =>
      '¿QUÉ TAN EN LÍNEA CON TUS VALORES ESTUVISTE HOY?';

  @override
  String get lifeTodayHabits => 'HÁBITOS DE HOY';

  @override
  String get lifeTodayJournal => 'DIARIO DE HOY';

  @override
  String get lifeHabitsLoading => 'Cargando hábitos…';

  @override
  String get lifeNoHabitsYet => 'Aún no hay hábitos.';

  @override
  String get lifeAddHabit => 'Agregar hábito';

  @override
  String get lifeGoalsLoading => 'Cargando metas…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'No hay un plan trimestral activo.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Crear plan trimestral';

  @override
  String get lifeGoalTotal => 'TOTAL';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount metas · promedio $average · semana $week/12',
      one: '1 meta · promedio $average · semana $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Este trimestre';

  @override
  String get lifeMonthlyAlignmentTrend => 'TENDENCIA MENSUAL DE ALINEACIÓN';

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
  String get lifeTrendRising => 'en aumento';

  @override
  String get lifeTrendFalling => 'en descenso';

  @override
  String get lifeTrendNotEnoughData => 'Aún no hay suficientes datos';

  @override
  String get lifeCharacterEmptyMessage =>
      'Tus rasgos de carácter aparecerán aquí cuando haya suficientes datos del diario y de tus hábitos.';

  @override
  String get lifeOpenCharacterFarm => 'Abrir jardín del carácter';

  @override
  String get lifeVisionEmptyMessage =>
      'Aún no escribiste tu visión a 10 años. Describe aquí el futuro que deseas para cada área de tu vida.';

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
  String get lifeHubTitle => 'Vida · Agregar';

  @override
  String get lifeHubSubtitle =>
      'Metas, plantillas y herramientas: todo en un menú.';

  @override
  String get lifeHubSectionGoalMgmt => 'METAS Y ADMINISTRACIÓN';

  @override
  String get lifeHubNewGoal => 'Nueva meta';

  @override
  String get lifeHubNewGoalSub => 'Crear una meta SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan trimestral';

  @override
  String get lifeHubQuarterlyPlanSub => '12 semanas · visión → tarea';

  @override
  String get lifeHubHabits => 'Hábitos';

  @override
  String get lifeHubHabitsSub => 'Seguimiento y progreso';

  @override
  String get lifeHubLifeCenter => 'Centro de vida';

  @override
  String get lifeHubLifeCenterSub =>
      'Registra lo importante de hoy: contribuye a tu puntuación de alineación';

  @override
  String get todayQuickChipLifeCenter => '+ centro de vida';

  @override
  String get lifeHubLifestyle => 'Estilo de vida';

  @override
  String get lifeHubLifestyleSub =>
      'Películas, series, libros y juegos extraídos de tu diario';

  @override
  String get lifeHubTemplates => 'Explorador de plantillas';

  @override
  String get lifeHubTemplatesSub =>
      'Programas listos para usar en todas las áreas';

  @override
  String get lifeHubSectionTemplates => 'PLANTILLAS DE VIDA';

  @override
  String get lifeHubHabitFrameworks => 'Métodos para hábitos';

  @override
  String get lifeHubMeditationPrograms => 'Programas de meditación';

  @override
  String get lifeHubBreathingExercises => 'Ejercicios de respiración';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Gratitud y diario';

  @override
  String get lifeHubGoalFrameworks => 'Métodos para metas';

  @override
  String get lifeHubSectionTools => 'HERRAMIENTAS DE VIDA';

  @override
  String get lifeHubProjects => 'Proyectos';

  @override
  String get lifeHubProjectsSub => 'Proyectos del trimestre activo';

  @override
  String get lifeHubCharacterFarm => 'Jardín del carácter';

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
      'Ingresos pasivos frente al tiempo que cubren tus gastos';

  @override
  String get lifeHubLifeJournal => 'Diario de vida';

  @override
  String get lifeHubLifeJournalSub => 'Emoción del momento y reflexión diaria';

  @override
  String get lifeHubBreathingSub => 'Pantalla de práctica';

  @override
  String get lifeHubGratitudeJournal => 'Diario de gratitud';

  @override
  String get lifeHubGratitudeJournalSub => '3 cosas · ritual nocturno';

  @override
  String get lifeHubMeditationProgramsSub => '6 programas · 7–30 días';

  @override
  String get lifeHabitsTitle => 'Hábitos';

  @override
  String get lifeHabitsEmptyTitle => 'Aún no agregaste hábitos';

  @override
  String get lifeHabitsEmptyHint => 'Toca el botón + de abajo para empezar';

  @override
  String get lifeHabitsAllDone => '¡Excelente! ¡Completaste todos los hábitos!';

  @override
  String get lifeHabitsKeepGoing => '¡Sigue así, ya casi terminas!';

  @override
  String get lifeHabitChained => 'Encadenado';

  @override
  String get lifeNewHabit => 'Nuevo hábito';

  @override
  String get lifeHabitNameHint => 'Nombre del hábito...';

  @override
  String get lifeChooseIcon => 'Elegir ícono';

  @override
  String get lifeFrequency => 'Frecuencia';

  @override
  String get lifeFreqDaily => 'Todos los días';

  @override
  String get lifeFreqWeekdays => 'Días entre semana';

  @override
  String get lifeFreqWeekends => 'Fines de semana';

  @override
  String get lifeFreqCustom => 'Personalizada';

  @override
  String get lifeFreqFlexible => 'Flexible';

  @override
  String get lifeWeeklyTargetLabel => 'Días por semana';

  @override
  String get lifeWeeklyTargetHint =>
      'Omitir un día no rompe nada: solo cuenta la semana.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target esta semana';
  }

  @override
  String get lifeAddHabitButton => 'Agregar hábito';

  @override
  String get lifeQpEmptyTitle => 'Sin plan trimestral activo';

  @override
  String get lifeQpEmptyBody =>
      'Crea un plan de 12 semanas y\ndirige tu energía a lo que importa.';

  @override
  String get lifeQpCreateButton => 'Crear plan trimestral';

  @override
  String get lifeQpNotStarted => 'El plan aún no comienza';

  @override
  String get lifeQpCompleted => 'Plan completado';

  @override
  String get lifeQpVision => 'Visión';

  @override
  String get lifeQpVisionPlaceholder =>
      'Toca para escribir tu visión del trimestre...';

  @override
  String get lifeQpAddFirstGoal =>
      'Toca el botón + para agregar tu primera meta (hasta 4)';

  @override
  String get lifeQpTimelineTitle => 'Cronología de 12 semanas';

  @override
  String get lifeQpVisionStatementTitle => 'Declaración de visión';

  @override
  String get lifeQpVisionHint => '¿En qué quieres centrar este trimestre?';

  @override
  String get lifeSave => 'Guardar';

  @override
  String get lifeNewGoalTitle => 'Nueva meta';

  @override
  String get lifeEditGoalTitle => 'Editar meta';

  @override
  String get lifeGoalName => 'Nombre de la meta';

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
  String get lifeAdd => 'Agregar';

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
  String get lifeDeleteGoalTitle => 'Eliminar meta';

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
      '¿QUÉ HICISTE HOY POR TUS METAS A LARGO PLAZO?';

  @override
  String get lifeCenterEntryHint =>
      'P. ej., estudié 2 horas para el examen, envié 3 solicitudes de empleo...';

  @override
  String get lifeCenterCategory => 'CATEGORÍA';

  @override
  String get lifeCenterAddEntry => 'Agregar registro';

  @override
  String get lifeCenterNoEntries =>
      'Aún no hay registros. Reflexiona sobre tu progreso.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Escribe algo sobre tu progreso';

  @override
  String get lifeGoalCreateTitle => 'Crear meta';

  @override
  String get lifeGoalCreateSubtitle => 'Define una meta SMART';

  @override
  String get lifeGoalInfoSection => 'Detalles de la meta';

  @override
  String get lifeGoalFieldTitle => 'Título';

  @override
  String get lifeGoalTitleHint => 'Nombre de tu meta';

  @override
  String get lifeGoalFieldDescription => 'Descripción';

  @override
  String get lifeGoalDescriptionHint => 'Describe tu meta en detalle';

  @override
  String get lifeGoalCategory => 'Categoría';

  @override
  String get lifeGoalCatHealth => 'Salud';

  @override
  String get lifeGoalCatFinance => 'Finanzas';

  @override
  String get lifeGoalCatEducation => 'Educación';

  @override
  String get lifeGoalCatCareer => 'Carrera profesional';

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
  String get lifeGoalMeasurable => 'Meta medible';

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
  String get lifeGoalAddMilestone => 'Agregar hito';

  @override
  String get lifeGoalPriority => 'Prioridad';

  @override
  String get lifeGoalPriorityLow => 'Bajo';

  @override
  String get lifeGoalPriorityMedium => 'Media';

  @override
  String get lifeGoalPriorityHigh => 'Alto';

  @override
  String get lifeGoalPriorityCritical => 'Crítica';

  @override
  String get lifeGoalCreateButton => 'Crear meta';

  @override
  String get lifeGoalActiveGoals => 'Metas activas';

  @override
  String get lifeMilestoneDialogTitle => 'Hito';

  @override
  String get lifeMilestoneNameHint => 'Nombre de la submeta';

  @override
  String get lifeMilestoneDateOptional => 'Elegir fecha (opcional)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Ingresa un título para la meta';

  @override
  String get lifeGoalCreated => 'Meta creada';

  @override
  String get lifeLifestyleHubTitle => 'Centro de estilo de vida';

  @override
  String get lifeLifestyleTabWatch => 'Viendo';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteca';

  @override
  String get lifeLifestyleTabPlay => 'Juegos';

  @override
  String get lifeLifestyleAddComingSoon => 'Próximamente: agregar actividad';

  @override
  String get lifeLifestyleEmptyWatch => 'Aún no hay películas ni series';

  @override
  String get lifeLifestyleEmptyRead => 'Aún no hay libros';

  @override
  String get lifeLifestyleEmptyPlay => 'Aún no hay juegos ni pasatiempos';

  @override
  String get lifeMeditationTitle => 'Programas de meditación';

  @override
  String get lifeMeditationSubtitle =>
      'Prácticas guiadas de nivel principiante a avanzado';

  @override
  String get lifeMeditationSessions => 'SESIONES';

  @override
  String get lifeMeditationStart => 'INICIAR PROGRAMA';

  @override
  String get lifeBreathingTitle => 'Temporizador de respiración.';

  @override
  String get lifeBreathingPhaseInhale => 'inhala';

  @override
  String get lifeBreathingPhaseHold => 'mantén';

  @override
  String get lifeBreathingPhaseExhale => 'exhala';

  @override
  String get lifeBreathingRhythm => 'RITMO';

  @override
  String get lifeBreathingPatternBox => 'cuadrada';

  @override
  String get lifeBreathingPatternCalm => 'calma';

  @override
  String get lifeBreathingPatternBalance => 'equilibrio';

  @override
  String get lifeBreathingPatternLong => 'larga';

  @override
  String get lifeBreathingPause => 'Pausar';

  @override
  String get lifeBreathingResume => 'Reanudar';

  @override
  String get lifeCharacterTitle => 'Jardín del carácter.';

  @override
  String get lifeCharacterAvgLast30d => 'PROMEDIO · ÚLTIMOS 30 DÍAS';

  @override
  String get lifeCharacterFooter =>
      'Las puntuaciones de rasgos se calculan automáticamente correlacionando los datos de tu diario, hábitos, finanzas y ánimo. No se pueden editar manualmente: cambian al vivir.';

  @override
  String get lifeFreedomTitle => '¿Cuánto falta para tu libertad?';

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
      'Rendimiento anual esperado';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflación';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Retiro seguro';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Capital objetivo';

  @override
  String get lifeFreedomDisclaimer =>
      'Esto es una estimación, no asesoramiento de inversión. Puedes ajustar el modelo en los supuestos.';

  @override
  String get lifeGratitudeTitle => 'Gratitud de hoy.';

  @override
  String get lifeGratitudePrompt => '“3 cosas para hoy...”';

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
      'Tu visión alimenta tus metas y el panel de alineación. Ver alineación de metas →';

  @override
  String get lifeProjectDetailHeader => 'DETALLES DEL PROYECTO';

  @override
  String get lifeProjectStatus => 'ESTADO';

  @override
  String get lifeProjectCompleted => 'Completada';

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
  String get miscVehiclePillCost => 'Costo';

  @override
  String get miscVehiclePillVehicles => 'Vehículos';

  @override
  String get miscVehicleHubSheetTitle => 'Vehículo · Agregar';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Agrega combustible, servicio, un gasto o una plantilla de mantenimiento.';

  @override
  String get miscVehicleSectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get miscVehicleQuickFuelTitle => 'Carga de combustible';

  @override
  String get miscVehicleQuickFuelSub => 'Litros, precio, estación';

  @override
  String get miscVehicleQuickServiceTitle => 'Registro de servicio';

  @override
  String get miscVehicleQuickServiceSub => 'Aceite, filtro, piezas';

  @override
  String get miscVehicleQuickExpenseTitle => 'Gasto';

  @override
  String get miscVehicleQuickExpenseSub => 'Estacionamiento, peajes, seguro';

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
      'Específicas para gasolina, diésel, híbridos/eléctricos';

  @override
  String get miscVehicleTplSeasonalTitle => 'Preparación estacional';

  @override
  String get miscVehicleTplSeasonalSub => 'Invierno (octubre) · Verano (marzo)';

  @override
  String get miscVehicleKpiConsumption => 'CONSUMO';

  @override
  String get miscVehicleKpiConsumptionSub => 'promedio de los últimos 30 días';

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
      'Una estructura de varios días que evoluciona gradualmente. Un cambio mucho más profundo que un solo hábito.';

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
    return '✓ Iniciaste el programa “$name”';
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
    return 'Se reanudó “$name”';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ Día $day completado · $count rutinas nuevas agregadas';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Día $day completado';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return 'Se reinició “$name”';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Iniciaste el programa “$name”';
  }

  @override
  String get miscProgramStartButton => 'Iniciar programa';

  @override
  String get miscProgramSectionDays => 'DÍAS';

  @override
  String get miscProgramPauseButton => 'Pausar programa';

  @override
  String miscProgramPausedSnack(Object name) {
    return '“$name” en pausa: reanúdalo cuando quieras';
  }

  @override
  String get miscProgramAbandonTitle => '¿Salir del programa?';

  @override
  String miscProgramAbandonBody(Object name) {
    return 'Se detendrá “$name”. Tu progreso queda guardado y puedes reiniciarlo cuando quieras.';
  }

  @override
  String get miscCancel => 'Cancelar';

  @override
  String get miscProgramAbandonConfirm => 'Salir';

  @override
  String miscProgramStoppedSnack(Object name) {
    return 'Se detuvo “$name”';
  }

  @override
  String get miscProgramAbandonFooter => 'Salir del programa';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Día $day';
  }

  @override
  String get miscProgramPausedBadge => 'EN PAUSA';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '“$name” está en pausa. Reanúdalo cuando quieras: seguirás desde el día en que te quedaste, sin perder días.';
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
  String get miscProgramFinishedBadge => 'COMPLETADAS';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days días completados 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Crea tu propia rutina en el creador inteligente';

  @override
  String get miscProgramRestartButton => 'Reiniciar programa';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'SEMANA $week · TU CARTA';
  }

  @override
  String get miscProgramLetterPreparing => 'Preparando tu carta…';

  @override
  String get miscZRaporuTopBarLabel => 'Vida · Z-Report';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count reportes';
  }

  @override
  String get miscZRaporuTitle => 'Z-Report diario';

  @override
  String get miscZRaporuSubtitle => 'Resume tu día en 5 minutos';

  @override
  String get miscZRaporuMicroTip =>
      '¡Mejora la constancia de tu Z-Report diario! Enviaste 4 reportes en los últimos 7 días.';

  @override
  String get miscZRaporuRecording => 'Grabando...';

  @override
  String get miscZRaporuTapToSpeak => 'Toca para hablar';

  @override
  String get miscZRaporuTextHint => 'O escribe aquí...';

  @override
  String get miscZRaporuExtractFields => 'Campos para extraer';

  @override
  String get miscZRaporuModuleHealth => 'Salud';

  @override
  String get miscZRaporuModuleFinance => 'Finanzas';

  @override
  String get miscZRaporuModuleEducation => 'Educación';

  @override
  String get miscZRaporuModuleLife => 'Vida';

  @override
  String get miscZRaporuSubmit => 'Enviar mi reporte';

  @override
  String get miscZRaporuExtractedData => 'Datos extraídos';

  @override
  String get miscZRaporuPreviousReports => 'Reportes anteriores';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count datos extraídos';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Escribe un texto o graba';

  @override
  String get miscZRaporuProcessing => 'Procesando reporte...';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMACIÓN';

  @override
  String get miscPaywallDisclaimerBody =>
      'La suscripción se renueva automáticamente al final de cada período; puedes cancelarla cuando quieras. El pago se cobra a través de App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Derecho de desistimiento';

  @override
  String get miscPaywallTermsOfUse => 'Términos de uso';

  @override
  String get miscPaywallPrivacyNotice => 'Aviso de privacidad';

  @override
  String get miscPaywallFree => 'Gratis';

  @override
  String get miscPaywallProductUnavailable =>
      'No se puede obtener el producto seleccionado de la tienda en este momento. Vuelve a intentarlo en unos segundos.';

  @override
  String get miscPaywallPurchasePending =>
      'Tu compra está pendiente de aprobación. Te avisaremos cuando se confirme.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Falló la restauración: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain es una función Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Activa tu suscripción para desbloquear todas las áreas y acceder a análisis avanzados.';

  @override
  String get miscPaywallUpgrade => 'Mejorar plan';

  @override
  String get miscWeeklyTopBarLabel => 'Vida · Reflexión';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'ESENCIA DE ESTA SEMANA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEXIÓN · IA';

  @override
  String get miscWeeklySectionRetreat => 'REFLEXIÓN SEMANAL';

  @override
  String get miscErrorStateTitle => 'Algo salió mal';

  @override
  String get onboardingConsentDialogTitle => 'Confirmaciones finales';

  @override
  String get onboardingConsentIntro =>
      'Antes de comenzar a usar LifeOS, necesitamos estas confirmaciones:';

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
      'Activar funciones de IA (tus consultas las procesa un servicio de IA)';

  @override
  String get onboardingConsentAiHint =>
      'Tus datos anteriores NO se usan para entrenar la IA. Puedes desactivarlo después en Yo → Privacidad.';

  @override
  String get onboardingConsentSyncTitle =>
      'Sincronización en la nube (opcional)';

  @override
  String get onboardingConsentSyncHint =>
      'Para sincronizar entre dispositivos. Déjala desactivada si prefieres.';

  @override
  String get onboardingConsentCancelButton => 'Cancelar';

  @override
  String get onboardingConsentConfirmButton => 'Confirmar y comenzar';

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
  String get onboardingRecoFocusLearning => 'Aprendizaje / concentración';

  @override
  String get onboardingRecoFocusNutrition => 'Nutrición';

  @override
  String get onboardingRecoFocusNewHabit => 'Nuevo hábito';

  @override
  String get onboardingRecoSeededNote =>
      'Seleccionado según tus respuestas iniciales; cámbialo si quieres.';

  @override
  String get onboardingRecoDailyTimeLabel => 'TIEMPO DIARIO';

  @override
  String get onboardingRecoTimeLow => 'Ligero · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Medio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Amplio · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Quiero un programa guiado';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Agrega un recorrido paso a paso de varios días.';

  @override
  String get onboardingRecoForYouLabel => 'PARA TI';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAMA';

  @override
  String get onboardingRecoProgramSubtitle => 'Recorrido guiado';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTINAS';

  @override
  String get onboardingRecoAddAllButton => 'Agregar todo';

  @override
  String get onboardingRecoSkip => 'Omitir por ahora';

  @override
  String get onboardingPersonaHeaderLabel => 'SELECCIÓN DE IDENTIDAD';

  @override
  String get onboardingPersonaTitle => '¿Quién eres?';

  @override
  String get onboardingPersonaSubtitle =>
      'Tu elección adapta LifeOS a ti: los paneles, las metas predeterminadas y las sugerencias de IA se ajustan a ella.';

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
  String get onboardingPersonaParentTitle => 'Madre o padre';

  @override
  String get onboardingPersonaParentTagline => 'Familia, rutina, planificación';

  @override
  String get onboardingPersonaRetireeTitle => 'Persona jubilada';

  @override
  String get onboardingPersonaRetireeTagline =>
      'Salud, vida social, pasatiempos';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Emprendedor';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'OKR, métricas, crecimiento';

  @override
  String get onboardingPersonaCustomTitle => 'Personalizada';

  @override
  String get onboardingPersonaCustomTagline =>
      'Todos los paneles activos; configúralo por tu cuenta';

  @override
  String get onboardingHealthAppBarTitle => 'Perfil de salud';

  @override
  String get onboardingHealthStep1Title => 'Información básica';

  @override
  String get onboardingHealthStep1Desc =>
      'Necesitamos estos datos para calcular con precisión tu metabolismo basal y gasto energético diario total.';

  @override
  String get onboardingHealthFillAllError => 'Completa todos los campos';

  @override
  String get onboardingHealthGenderMale => 'Masculino';

  @override
  String get onboardingHealthGenderFemale => 'Femenino';

  @override
  String get onboardingHealthFieldAge => 'Edad';

  @override
  String get onboardingHealthFieldHeight => 'Estatura';

  @override
  String get onboardingHealthFieldWeight => 'Peso';

  @override
  String get onboardingHealthStep2Title => 'Antecedentes médicos';

  @override
  String get onboardingHealthStep2Desc =>
      '¿Tienes alguna enfermedad activa, alergia o tomas medicamentos?';

  @override
  String get onboardingHealthAddMedicalItem => 'Agregar dato médico (opcional)';

  @override
  String get onboardingHealthStep3Title => 'Meta principal';

  @override
  String get onboardingHealthStep3Desc => '¿Qué quieres lograr?';

  @override
  String get onboardingHealthGoalCut => 'Perder grasa';

  @override
  String get onboardingHealthGoalBulk => 'Ganar masa';

  @override
  String get onboardingHealthGoalMaintain => 'Mantener';

  @override
  String get onboardingHealthGoalRecomp => 'Recomposición corporal';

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
  String get onboardingHealthStep5Title => 'Preferencia alimentaria';

  @override
  String get onboardingHealthStep5Desc =>
      '¿Cómo prefieres distribuir tus macronutrientes?';

  @override
  String get onboardingHealthDietBalanced => 'Equilibrada';

  @override
  String get onboardingHealthDietHighProtein => 'Alta en proteínas';

  @override
  String get onboardingHealthDietLowCarb => 'Baja en carbohidratos';

  @override
  String get onboardingHealthStep6Title => 'Estructura de entrenamiento';

  @override
  String get onboardingHealthStep6Desc =>
      'Define la distribución semanal de tus entrenamientos.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Borrador de distribución... Por ahora, toca Siguiente.';

  @override
  String get onboardingHealthStep7Title => 'Creador de ejercicios';

  @override
  String get onboardingHealthStep7Desc => 'Elige los ejercicios de cada día.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Crea tu rutina... Toca Siguiente para continuar con cardio';

  @override
  String get onboardingHealthStep8Title => 'Meta de cardio';

  @override
  String get onboardingHealthStep8Desc => 'Minutos objetivo por semana.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minutos / semana';

  @override
  String get onboardingHealthStep9Title => 'Meta de agua';

  @override
  String get onboardingHealthStep9Desc =>
      'Recomendamos 35 ml por kg de peso corporal.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / día';

  @override
  String get onboardingHealthStep10Title => 'Meta de sueño';

  @override
  String get onboardingHealthStep10Desc =>
      'Busca dormir entre 7 y 9 horas cada noche.';

  @override
  String get onboardingHealthFieldHours => 'Horas';

  @override
  String get onboardingHealthStep11Title => 'Revisar y crear motor';

  @override
  String get onboardingHealthStep11Desc =>
      'Estos son tus valores base calculados.';

  @override
  String get onboardingHealthSummaryGoal => 'Meta';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Calorías objetivo';

  @override
  String get onboardingHealthSummaryProtein => 'Proteínas';

  @override
  String get onboardingHealthSummaryFat => 'Grasas';

  @override
  String get onboardingHealthSummaryCarbs => 'Carbohidratos';

  @override
  String get onboardingHealthSubmitBuilding => 'Creando...';

  @override
  String get onboardingHealthSubmitButton => 'Completar configuración';

  @override
  String get onboardingWizardBack => 'Atrás';

  @override
  String get onboardingFinanceAppBarTitle => 'Configurar finanzas';

  @override
  String get onboardingFinanceSkip => 'Omitir';

  @override
  String get onboardingFinanceStep1Title => 'Tipo de ingreso';

  @override
  String get onboardingFinanceStep1Subtitle =>
      '¿Cómo obtienes tu ingreso principal?';

  @override
  String get onboardingFinanceIncomeSalary => 'Sueldo';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Por cuenta propia';

  @override
  String get onboardingFinanceIncomeMixed => 'Mixto';

  @override
  String get onboardingFinancePayFreqLabel => 'FRECUENCIA DE PAGO';

  @override
  String get onboardingFinancePayWeekly => 'Semanal';

  @override
  String get onboardingFinancePayBiweekly => 'Cada dos semanas';

  @override
  String get onboardingFinancePayMonthly => 'Mensual';

  @override
  String get onboardingFinanceStep2Title => 'Cifras mensuales';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Ingresa tus montos mensuales aproximados.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Ingreso mensual';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Gastos fijos mensuales';

  @override
  String get onboardingFinanceDailyNetBudget => 'Presupuesto neto diario';

  @override
  String get onboardingFinanceStep3Title => 'Obligaciones';

  @override
  String get onboardingFinanceStep3Subtitle =>
      '¿Tienes deudas activas u obligaciones recurrentes?';

  @override
  String get onboardingFinanceDebtNo => 'Sin deudas';

  @override
  String get onboardingFinanceDebtYes => 'Con deudas';

  @override
  String get onboardingFinanceObligationLabel => 'NIVEL DE OBLIGACIONES';

  @override
  String get onboardingFinanceLevelLow => 'Bajo';

  @override
  String get onboardingFinanceLevelMedium => 'Media';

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
  String get onboardingFinanceRiskBalanced => 'Equilibrada';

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
  String get onboardingFinanceStep5Title => 'Portafolio';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Agrega tus activos actuales si quieres. Puedes omitir este paso.';

  @override
  String get onboardingFinanceAddAsset => 'Agregar activo';

  @override
  String get onboardingFinanceStep6Title => 'Metas de ahorro';

  @override
  String get onboardingFinanceStep6Subtitle => 'Define tus metas financieras.';

  @override
  String get onboardingFinanceSavingsRate => 'Tasa de ahorro';

  @override
  String get onboardingFinanceEmergencyFund => 'Fondo de emergencia';

  @override
  String get onboardingFinanceMonthlySavings => 'Ahorro mensual';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Objetivo del fondo de emergencia';

  @override
  String get onboardingFinanceStep7Title => 'Revisar y crear';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Tu entorno financiero está listo.';

  @override
  String get onboardingFinanceSubmitButton => 'Finalizar configuración';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Tipo de ingreso';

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
  String get onboardingFinanceAddAssetDialogTitle => 'Agregar activo';

  @override
  String get onboardingFinanceAssetFieldType => 'Tipo';

  @override
  String get onboardingFinanceAssetFieldName => 'Nombre (opcional)';

  @override
  String get onboardingFinanceDialogCancel => 'Cancelar';

  @override
  String get onboardingFinanceDialogAdd => 'Agregar';

  @override
  String get routinesTopBarTitle => 'Mis rutinas';

  @override
  String get routinesNewFab => 'Nueva rutina';

  @override
  String get routinesModuleAll => 'Todo';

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
  String get routinesGentleStreakTooltip => 'Racha flexible: permite 1 omisión';

  @override
  String get routinesCompleteTodayTooltip => 'Completar hoy';

  @override
  String get routinesDetailTopBarTitle => 'Rutina';

  @override
  String get routinesPillCritical => 'Crítica';

  @override
  String get routinesPillGentleStreak => 'Racha flexible';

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
  String get routinesTemplateSourceLabel => 'PLANTILLA DE ORIGEN';

  @override
  String get routinesIdentityLabel => 'IDENTIDAD · POR QUÉ';

  @override
  String get routinesNotesLabel => 'NOTAS';

  @override
  String get routinesConsistencyChartEmpty =>
      'Tu curva de constancia aparecerá aquí al completar algunos días.';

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
      'Actualiza los campos de esta rutina. Las veces que la completaste se conservan.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Crea la tuya en lugar de usar una plantilla. Todo en una pantalla.';

  @override
  String get routinesBuilderNameLabel => 'Nombre';

  @override
  String get routinesBuilderNameHint => 'p. ej., meditación matutina de 10 min';

  @override
  String get routinesBuilderIdentityLabel => 'Identidad · Por qué (opcional)';

  @override
  String get routinesBuilderIdentityHelp =>
      '¿En quién te convierte esta rutina? Los hábitos basados en la identidad duran más.';

  @override
  String get routinesBuilderIdentityHint =>
      'p. ej., quiero ser una persona sana y disciplinada';

  @override
  String get routinesBuilderTrackTypeLabel => '¿Cómo la registras?';

  @override
  String get routinesKindCheckbox => 'Marcar';

  @override
  String get routinesKindQuantity => 'Cantidad';

  @override
  String get routinesKindDuration => 'Duración (min)';

  @override
  String get routinesKindTargetByDate => 'Por fecha';

  @override
  String get routinesKindAvoid => 'Salir';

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
  String get routinesBuilderNotFoundSnack => 'No se encontró la rutina';

  @override
  String get routinesBuilderNameRequiredSnack => 'La rutina necesita un nombre';

  @override
  String get routinesBuilderPickDaySnack => 'Elige al menos un día';

  @override
  String get routinesAvoidExplainer =>
      'Rutina para dejar algo: evitas algo que no quieres hacer (alcohol, pantalla, fumar…). Marca cada día sin hacerlo: tu racha cuenta esos días.';

  @override
  String get routinesTargetHint3 => 'Objetivo (p. ej., 3)';

  @override
  String get routinesUnitHintGlass => 'Unidad (p. ej., vaso)';

  @override
  String get routinesDurationHint20 => 'Duración en minutos (p. ej., 20)';

  @override
  String get routinesTargetHint5 => 'Objetivo (p. ej., 5)';

  @override
  String get routinesUnitHintKg => 'Unidad (p. ej., kg)';

  @override
  String get routinesPickEndDate => 'Elegir fecha de fin';

  @override
  String get routinesHealthAutoLabel =>
      'Completar automáticamente con Salud (opcional)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect marca automáticamente esta rutina cuando superas 7,000 pasos diarios. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSleepExplainer =>
      'Esta rutina se completa automáticamente cuando tu sueño nocturno supera 6 horas (360 min). El permiso se solicita en el dispositivo.';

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
  String get routinesDescriptionHint =>
      'p. ej., todos los días justo al despertar';

  @override
  String get routinesReminderLabel => 'Recordatorio';

  @override
  String get routinesReminderNone => 'Sin recordatorio (agregar uno)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Sueles registrar alrededor de las $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Usar';

  @override
  String get routinesCriticalLabel => 'Rutina crítica';

  @override
  String get routinesCriticalSub =>
      'Omitir esta rutina hace que el día se puntúe como “a medio completar”';

  @override
  String get routinesGentleStreakLabel => 'Racha flexible';

  @override
  String get routinesGentleStreakSub =>
      'Activado: permite 1 omisión. Desactivado: estricto; una sola falta reinicia la racha.';

  @override
  String get routinesSaveChangesButton => 'Guardar cambios';

  @override
  String get routinesSaveRoutineButton => 'Guardar rutina';

  @override
  String get routinesInsightsTopBar => 'Análisis';

  @override
  String get routinesInsightsEmpty =>
      'Aún no hay rutinas. Tus análisis aparecerán aquí cuando agregues y completes algunas.';

  @override
  String get routinesInsightsHeading => 'Análisis de rutinas';

  @override
  String get routinesStatActive => 'Rutinas activas';

  @override
  String get routinesStatTotalCompletions => 'Total de veces completadas';

  @override
  String get routinesStatLast30 => 'Últimos 30 días';

  @override
  String get routinesStatConsistency => 'Constancia';

  @override
  String get routinesInsightMostConsistent => 'La más constante';

  @override
  String get routinesInsightStrongestWeekday => 'Tu día más fuerte';

  @override
  String get routinesModuleBreakdownLabel => 'DESGLOSE POR MÓDULO';

  @override
  String get routinesHealthSectionLabel => 'SALUD';

  @override
  String get routinesHealthSyncDescription =>
      'Lee datos de pasos, sueño y entrenamientos de Apple Health / Health Connect y completa automáticamente las rutinas correspondientes. El permiso se solicita en el dispositivo.';

  @override
  String get routinesHealthSyncFailed =>
      'No se pudieron leer los datos de salud: se requiere permiso en el dispositivo.';

  @override
  String get routinesHealthSyncNoMatch =>
      'No se encontraron datos de salud coincidentes para completar rutinas.';

  @override
  String get routinesHealthSyncBusy => 'Sincronizando…';

  @override
  String get routinesHealthSyncButton => 'Sincronizar con datos de salud';

  @override
  String get routinesValueCheckInEnterValue => 'Ingresa el valor de hoy';

  @override
  String get routinesValueCheckInValueHint => 'Valor';

  @override
  String get routinesValueCheckInNoteHint => 'Nota (opcional)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Ingresa un número válido';

  @override
  String get routinesValueCheckInCancel => 'Cancelar';

  @override
  String get routinesSaveButton => 'Guardar';

  @override
  String get routinesTodaySectionLabel => 'MIS RUTINAS';

  @override
  String get routinesTodaySeeAll => 'Ver todo';

  @override
  String get routinesTodayEmptyTitle => 'Aún no tienes rutinas';

  @override
  String get routinesTodayEmptySubtitle =>
      'Elige una de la biblioteca de plantillas o crea tu propia rutina';

  @override
  String get routinesTodayGentleStreakTooltip => 'Racha flexible';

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
  String get settingsTopBarTitle => 'Configuración';

  @override
  String get settingsHeroTitle => 'Yo.';

  @override
  String get settingsSectionProfile => 'PERFIL';

  @override
  String get settingsRowIdentityTitle => 'Tu identidad';

  @override
  String get settingsRowIdentitySub =>
      'Datos biométricos, metas, horario de sueño';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Categorías archivadas';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Ve y restaura lo que archivaste';

  @override
  String get settingsRowMentorPersonaTitle => 'Personalidad del mentor';

  @override
  String get settingsRowMentorPersonaSub =>
      'Elige el tono de orientación de la IA';

  @override
  String get settingsRowAiMemoryTitle => 'Memoria de IA';

  @override
  String get settingsRowAiMemorySub => 'Datos que la IA recuerda sobre ti';

  @override
  String get settingsRowRoutinesTitle => 'Mis rutinas';

  @override
  String get settingsRowRoutinesSub =>
      'Ver, completar y editar rutinas activas';

  @override
  String get settingsRowInsightsTitle => 'Análisis';

  @override
  String get settingsRowInsightsSub =>
      'Constancia, rutina más estable, desglose por módulo';

  @override
  String get settingsRowBrainSetupTitle => 'Configurar Cerebro';

  @override
  String get settingsRowBrainSetupSub =>
      'Dale al Cerebro tu perfil de salud, tu yo actual/ideal y tus metas';

  @override
  String get settingsRowBrainInsightsTitle => 'Análisis del Cerebro';

  @override
  String get settingsRowBrainInsightsSub =>
      'Patrones entre áreas y preguntas personales al Cerebro';

  @override
  String get settingsRowZReportTitle => 'Z-Report (diario)';

  @override
  String get settingsRowZReportSub =>
      'Registra tu día en el Cerebro cada noche por voz o texto';

  @override
  String get settingsRowBrainSettingsTitle => 'Configuración del Cerebro';

  @override
  String get settingsRowBrainSettingsSub => 'Privacidad y reinicio del Cerebro';

  @override
  String get settingsRowProgramsTitle => 'Programas';

  @override
  String get settingsRowProgramsSub =>
      'Programas de varios días, como reinicio matutino de 21 días';

  @override
  String get settingsSectionFinance => 'FINANZAS';

  @override
  String get settingsRowCategoryRulesTitle => 'Reglas automáticas de categoría';

  @override
  String get settingsRowCategoryRulesSub =>
      'Asignación de comercio → categoría';

  @override
  String get settingsRowSubscriptionsTitle => 'Suscripciones';

  @override
  String get settingsRowSubscriptionsSub =>
      'Controla las suscripciones activas y sin usar';

  @override
  String get settingsSectionAccount => 'CUENTA';

  @override
  String get settingsRowSignInTitle => 'Iniciar sesión / Registrarse';

  @override
  String get settingsRowSignInSub => 'Para sincronizar en la nube';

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
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Sesión cerrada en este dispositivo. No pudimos confirmar la revocación de la sesión en el servidor.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'No se pudieron eliminar las credenciales del proveedor. Intenta cerrar sesión de nuevo.';

  @override
  String get settingsRowPlansTitle => 'Planes / Mejorar plan';

  @override
  String get settingsRowPlansSub => 'Gratis / Premium: opciones de la tienda';

  @override
  String get settingsSectionData => 'DATOS';

  @override
  String get settingsRowCategoriesTitle => 'Categorías';

  @override
  String get settingsRowCategoriesSub =>
      'Categorías de seguimiento activas y archivadas';

  @override
  String get settingsRowTrackersTitle => 'Mediciones personalizadas';

  @override
  String get settingsRowTrackersSub =>
      'Registra lo que quieras con tus propias métricas diarias';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteca de plantillas';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Más de 60 planes listos: entrenamiento, nutrición, finanzas y hábitos';

  @override
  String get settingsRowSyncNowTitle => 'Sincronizar ahora';

  @override
  String get settingsRowSyncNowSub => 'Sincronización manual con la nube';

  @override
  String get settingsSyncStartedSnack => 'Sincronización iniciada.';

  @override
  String get settingsSyncDoneSnack =>
      'Sincronización completada: tus datos están actualizados.';

  @override
  String get settingsSyncHeldSub =>
      'Algunos registros están retenidos — toca para revisar';

  @override
  String get settingsSyncHeldDialogTitle => 'Registros retenidos';

  @override
  String get settingsSyncHeldDialogBody =>
      'Este dispositivo estuvo sin conexión más de 30 días, así que algunos registros que ya no están en el servidor no se subieron — otro dispositivo pudo haberlos eliminado. Al volver a sincronizar se guarda primero una copia de seguridad en este dispositivo, luego se carga el estado completo del servidor (el servidor manda y lo eliminado sigue eliminado) y se reenvían tus cambios sin enviar. Los cambios en registros eliminados en otro lugar se descartan.';

  @override
  String get settingsSyncResyncAction => 'Volver a sincronizar';

  @override
  String settingsSyncResyncDone(Object discarded, Object requeued) {
    return 'Sincronización lista: $requeued cambios reenviados, $discarded descartados porque el registro se eliminó en otro lugar. La copia de seguridad queda en este dispositivo.';
  }

  @override
  String get syncBackupsTitle => 'Copias de sincronización';

  @override
  String get syncBackupsIntro =>
      'Antes de cada nueva sincronización, los cambios sin enviar y los registros retenidos se guardan en este dispositivo. Al restaurar se vuelven a escribir y se envían de nuevo; la copia permanece.';

  @override
  String get syncBackupsEmpty =>
      'Aún no hay copias. Aparecerá una la primera vez que vuelvas a sincronizar.';

  @override
  String syncBackupsRunTitle(Object count, Object when) {
    return '$when · $count registros';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count más';
  }

  @override
  String get syncBackupsRestoreAction => 'Restaurar';

  @override
  String syncBackupsRestored(Object restored, Object skipped) {
    return '$restored registros restaurados, $skipped omitidos (eliminados definitivamente o sin su medición).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Al restaurar se sobrescribe la versión actual de estos registros en este dispositivo y, tras sincronizar, en tus otros dispositivos. ¿Continuar?';

  @override
  String get settingsSyncBackupsRowTitle => 'Copias de sincronización';

  @override
  String get settingsSyncBackupsRowSub =>
      'Registros guardados antes de volver a sincronizar';

  @override
  String get settingsSyncQuotaSnack =>
      'El almacenamiento en la nube está lleno, por eso la sincronización está en pausa. Tus datos están seguros en este dispositivo. Vuelve a intentarlo más tarde.';

  @override
  String get settingsSyncQuotaRowSub => 'Nube llena: sincronización en pausa';

  @override
  String get settingsSyncPausedSub =>
      'La sincronización está en pausa por nuestra parte. Tus datos están seguros en este dispositivo';

  @override
  String get settingsSyncPausedSnack =>
      'La sincronización está en pausa por nuestra parte durante un tiempo. Tus datos están seguros en este dispositivo y no se perdió nada. Continuará sola más tarde.';

  @override
  String get settingsRowExportTitle => 'Exportar';

  @override
  String get settingsRowExportSub => 'Descargar JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Reporte médico (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Comparte un resumen claro de tus datos de salud';

  @override
  String get doctorReportPeriodTitle => 'Período del reporte';

  @override
  String get doctorReportPeriod7 => 'Últimos 7 días';

  @override
  String get doctorReportPeriod30 => 'Últimos 30 días';

  @override
  String get doctorReportPeriod90 => 'Últimos 90 días';

  @override
  String get doctorReportNote =>
      'El PDF se genera en inglés para facilitar que lo compartas con profesionales de la salud. Nada sale de tu dispositivo a menos que decidas compartirlo.';

  @override
  String get doctorReportGenerate => 'Generar y compartir';

  @override
  String get settingsRowBackupTitle => 'Copia de seguridad';

  @override
  String get settingsRowBackupSub => 'Copia de seguridad local parcial';

  @override
  String get settingsRowArchiveTitle => 'Archivo';

  @override
  String get settingsRowArchiveSub => 'Todos los reportes mensuales';

  @override
  String get settingsSectionDiagnostics => 'DIAGNÓSTICO';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnóstico';

  @override
  String get settingsRowDiagnosticsSub =>
      'Registros de la app, reportes de fallos';

  @override
  String get settingsRowHealthLogsTitle => 'Registros de estado';

  @override
  String get settingsRowHealthLogsSub =>
      'Diario detallado del estado de la app';

  @override
  String get settingsRowPrivacyTitle => 'Privacidad';

  @override
  String get settingsRowPrivacySub =>
      'Controles de datos y reportes opcionales de fallos';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Política de privacidad';

  @override
  String get settingsRowPrivacyPolicySub => 'Uso de datos, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Términos de uso';

  @override
  String get settingsRowTermsSub =>
      'Términos del servicio y reglas de suscripción';

  @override
  String get settingsSectionAccountActions => 'ACCIONES DE LA CUENTA';

  @override
  String get settingsRowDeleteAccountTitle =>
      'Eliminar mi cuenta permanentemente';

  @override
  String get settingsRowDeleteAccountSub =>
      'Solicita la eliminación en línea y borra los datos de esta cuenta en este dispositivo.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Sistema operativo personal para tu vida, con prioridad sin conexión.';

  @override
  String get settingsDeleteDialogTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro =>
      'Si eliminas tu cuenta, ocurre lo siguiente:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• La app pide a nuestro servidor que elimine tu cuenta en línea y tus registros sincronizados. Solo después de que el servidor confirme la eliminación borra los datos de esta cuenta en este dispositivo; el área de invitado y las demás cuentas de este teléfono se quedan. Si nadie más tiene datos en el teléfono, se borra todo lo que contiene y la app vuelve a empezar desde la configuración. Si la app no puede comprobarlo, borra solo los datos de esta cuenta. Los archivos de versiones anteriores de la app que no pertenecen a ninguna cuenta se quedan mientras otra persona use el teléfono. Si la eliminación falla o no se puede confirmar, no se borra ningún registro de este dispositivo (las claves que introdujiste tú para servicios de datos externos se quitan primero); verás qué sigue ahí y podrás intentarlo de nuevo.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Si tienes una suscripción activa, también debes cancelarla por separado en App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Esta acción no se puede deshacer.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Para confirmar, escribe “DELETE” abajo:';

  @override
  String get settingsCancelButton => 'Cancelar';

  @override
  String get settingsDeleteAccountButton => 'Eliminar mi cuenta';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'No se confirmó la eliminación de la cuenta en línea';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Se borraron los datos de este dispositivo. No pudimos confirmar la eliminación de tu cuenta en línea ni de los datos en la nube; es posible que sigan existiendo. Vuelve a iniciar sesión para solicitar su eliminación o contacta a soporte mediante los datos de la política de privacidad.';

  @override
  String get settingsAccountDeletedSnack =>
      'Tu cuenta fue eliminada. Cerrando sesión...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'No se pudo eliminar la cuenta: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Descartar';

  @override
  String get settingsDialogConfirmButton => 'Aceptar';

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
  String get settingsMemoryHero => 'Lo que la IA recuerda.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count DATOS GUARDADOS';
  }

  @override
  String get settingsMemoryComposerHint => 'Agregar un nuevo dato...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'No pudimos confirmar que se guardara. No borramos lo que escribiste.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'No pudimos confirmar la eliminación.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Guardaré esto como lo escribiste, sin categoría.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Todas · $count';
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
      'Estas son tus notas guardadas. Puedes agregarlas o eliminarlas aquí.';

  @override
  String get settingsMemoryCategoriesTitle =>
      'Lo que la memoria puede aprender';

  @override
  String get settingsMemoryCategoriesSub =>
      'Se aprende de tus registros confirmados. Al desactivar una categoría se borra lo aprendido de ella.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relaciones';

  @override
  String get settingsMemoryLearning => 'Aprender de mis registros';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Aún sin responder: no se aprende nada de aquí hasta que lo actives.';

  @override
  String get settingsMemoryReset => 'Restablecer memoria';

  @override
  String get settingsMemoryResetConfirm =>
      '¿Olvidar todo lo guardado? Los patrones aprendidos no volverán por sí solos.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Aprendido de tus registros · se borra si se borran esos registros';

  @override
  String get mentorNoticeTitle => 'Tu mentor';

  @override
  String get mentorNoticeBody =>
      'Hay una observación a partir de tus registros. Abre la app y mira en «Perspectivas».';

  @override
  String get settingsMentorNoticeTitle => 'Aviso del mentor';

  @override
  String get settingsMentorNoticeSub =>
      'Una nota breve cuando hay una observación a partir de tus registros confirmados. La observación y su fuente se leen en la app. Si no hay en qué basarla, no se envía. Si eliges «Diario» y tienes un recordatorio de rutina, llega dentro de él y no por separado.';

  @override
  String get settingsMentorNoticeDaily => 'Diario';

  @override
  String get settingsMentorNoticeWeekly => 'Semanal';

  @override
  String get settingsMentorNoticeOff => 'Desactivado';

  @override
  String get mentorAskSectionLabel => 'PREGUNTA A TUS REGISTROS';

  @override
  String get mentorAskHelper =>
      'Las respuestas salen solo de registros que confirmaste, con la fuente debajo. Funciona sin conexión.';

  @override
  String get mentorAskHint => 'p. ej., ¿cómo va mi sueño?';

  @override
  String get mentorAskButton => 'Preguntar';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    return '$label: media de $recent en los últimos 7 días ($recentDays días), $baseline en los 30 días anteriores ($baselineDays días).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    return '$label: media de $recent en los últimos 7 días ($recentDays días); no hay datos anteriores para comparar.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    return '$label: sin registros en los últimos 7 días; media de $baseline en los 30 días anteriores ($baselineDays días).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: sin registros en los últimos 37 días.';
  }

  @override
  String mentorAnswerSource(int days) {
    return 'Fuente: $days días de tus registros. Un patrón no es una causa.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'No pude vincular esta pregunta con tus registros. Tienes registros de: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Aún no hay registros para responder.';

  @override
  String get peopleSuggestLabel =>
      'Vincular a una tarjeta de persona (opcional)';

  @override
  String get peopleTitle => 'Personas';

  @override
  String get peopleSettingsSub =>
      'Tarjetas de personas, solo en este dispositivo';

  @override
  String get peopleIntro =>
      'Cuando escribes sobre alguien, puedes vincularlo a una tarjeta en la pantalla de confirmación. Las tarjetas se quedan en este dispositivo y nunca se envían.';

  @override
  String get peopleEmpty => 'Aún no hay tarjetas de personas.';

  @override
  String get peopleOff =>
      'Las relaciones están desactivadas en los ajustes de memoria, así que las tarjetas están ocultas y no se sugieren nombres.';

  @override
  String peopleMentionCount(int count) {
    return 'Menciones: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Última: $date';
  }

  @override
  String get peopleDeleteTitle => '¿Eliminar esta tarjeta?';

  @override
  String get peopleDeleteBody =>
      'Se eliminan la tarjeta y sus vínculos. Tus notas se quedan.';

  @override
  String onThisDayTitle(String date) {
    return 'HACE UN AÑO HOY · $date';
  }

  @override
  String get onThisDaySource => 'Fuente: tus registros confirmados de ese día.';

  @override
  String get onThisDayShowFeelings => 'Mostrar cómo me sentía ese día';

  @override
  String memoryAddedLine(String sentence) {
    return 'Añadido a la memoria: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Deshacer';

  @override
  String memoryProposalLine(String sentence) {
    return '¿Guardar en la memoria? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Guardar';

  @override
  String get memoryProposalNo => 'No';

  @override
  String get memoryFactPending =>
      'Propuesto, no está en la memoria hasta que lo guardes';

  @override
  String get memoryFactUnsupported =>
      'Los números ya no lo respaldan · no se usa';

  @override
  String get memoryFactKept =>
      'Aprendido de tus registros · en la memoria, puedes borrarlo aquí';

  @override
  String get memoryChatKnowsNothing => 'Todavía no he aprendido nada sobre ti.';

  @override
  String get memoryChatKnows => 'Esto es lo que sé de ti:';

  @override
  String memoryChatForgetAsk(String fact) {
    return '¿Olvido esto? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '¿Cambiar “$fact” por “$words”?';
  }

  @override
  String get memoryChatChoose => 'Encajan varias cosas. ¿Cuál quieres decir?';

  @override
  String get memoryChatDone =>
      'Hecho. El cambio aparece en la pantalla de memoria.';

  @override
  String get memoryChatNotFound =>
      'Nada de lo que sé encaja con estas palabras. No cambió nada.';

  @override
  String get memoryChatFailed => 'No se pudo guardar. No cambió nada.';

  @override
  String get memoryChatUnchanged => 'De acuerdo, no cambió nada.';

  @override
  String get memoryChatForget => 'Olvidar';

  @override
  String get memoryChatChange => 'Cambiar';

  @override
  String get settingsMentorSaveButton => 'Selecciona un estilo';

  @override
  String get settingsMentorSectionLabel => 'PERSONALIDAD DEL MENTOR';

  @override
  String get settingsMentorIntroQuote =>
      'Elige un tono. Los ejemplos de abajo muestran cada estilo.';

  @override
  String get settingsMentorPersonaCalmName => 'Entrenador tranquilo';

  @override
  String get settingsMentorPersonaToughName => 'Entrenador exigente';

  @override
  String get settingsMentorPersonaStoicName => 'Sabio estoico';

  @override
  String get settingsMentorFooter =>
      'Toca un estilo para seleccionarlo. Puedes cambiar tu elección aquí.';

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
  String get settingsProfileFieldGender => 'Género';

  @override
  String get settingsProfileFieldHeight => 'Estatura (cm)';

  @override
  String get settingsProfileFieldWeight => 'Peso (kg)';

  @override
  String get settingsProfileGenderMale => 'Masculino';

  @override
  String get settingsProfileGenderFemale => 'Femenino';

  @override
  String get settingsProfileGenderOther => 'Otra';

  @override
  String get settingsProfileFieldBloodType => 'Tipo de sangre';

  @override
  String get settingsProfileFieldChronicDiseases => 'Enfermedades crónicas';

  @override
  String get settingsProfileFieldAllergies => 'Alergias';

  @override
  String get settingsProfileAllergiesHint => 'Separa con comas';

  @override
  String get settingsProfileSectionGoals => 'Metas';

  @override
  String get settingsProfileGoalDailyCalories => 'Calorías diarias';

  @override
  String get settingsProfileGoalDailyWater => 'Agua diaria';

  @override
  String get settingsProfileGoalSleep => 'Meta de sueño';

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
  String get todayGreetingNight => 'Que descanses';

  @override
  String todayStreakDays(Object days) {
    return '$days días';
  }

  @override
  String get todaySectionQuickAdd => 'AGREGAR RÁPIDO';

  @override
  String get todayQuickChipWeight => '+ peso';

  @override
  String get todayQuickChipMeal => '+ comida';

  @override
  String get todayQuickChipTransaction => '+ transacción';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ ánimo';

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
  String get todayTabAreas => 'Explorar';

  @override
  String discoverAreaCount(Object count) {
    return '$count áreas';
  }

  @override
  String get discoverAskInChat => 'Preguntar en el chat';

  @override
  String get discoverNotMedical => 'Esto no es consejo médico.';

  @override
  String get discoverNotInvestment => 'No es asesoría de inversión.';

  @override
  String get discoverLensesTitle => 'Perspectivas para explorar';

  @override
  String get discoverLensEducationWorkTitle => 'Educación y trabajo';

  @override
  String get discoverLensLifeQuestion => 'Metas, rutinas, fechas importantes';

  @override
  String get discoverLensFinanceQuestion =>
      '¿A dónde va tu dinero en los próximos 30 días?';

  @override
  String get discoverLensHealthQuestion =>
      'Solo las señales de salud que activas';

  @override
  String get discoverLensEducationWorkQuestion =>
      'Tu enfoque y plan de aprendizaje';

  @override
  String get discoverLensAssetsQuestion => 'Garantías, pólizas y mantenimiento';

  @override
  String get todayTabInsights => 'Análisis';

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
  String get todayStressManualInputsHeader => 'DATOS MANUALES (OPCIONALES)';

  @override
  String get todayStressInputRmssd => 'VFC RMSSD (ms)';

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
    return 'Quedan $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'AGREGAR ALIMENTO PERSONALIZADO';

  @override
  String get todayDietFoodNameHint => 'Nombre del alimento';

  @override
  String get todayAddButton => 'Agregar';

  @override
  String get todayHydrationGoalTitle => 'Meta diaria de agua';

  @override
  String get todayHydrationTitle => 'Hidratación';

  @override
  String get todaySectionQuickAddShort => 'AGREGAR RÁPIDO';

  @override
  String get todayHydrationCustomMlHint => 'ml personalizados';

  @override
  String get todayHydrationTodaysLogHeader => 'REGISTRO DE HOY';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Aún no hay registros.';

  @override
  String get todayMedsTitle => 'Medicamentos y suplementos';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total tomados';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'Faltan $count';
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
  String get todayMoodTitle => 'Seguimiento del ánimo';

  @override
  String get todayMoodEnergyLevel => 'Nivel de energía';

  @override
  String get todayMoodAnxietyLevel => 'Nivel de ansiedad';

  @override
  String get todayMoodEmotionsHeader => 'EMOCIONES';

  @override
  String get todayMoodStressTriggersHeader => 'DESENCADENANTES DE ESTRÉS';

  @override
  String get todayMoodGratitudeHeader => '¿POR QUÉ ESTÁS AGRADECIDO HOY?';

  @override
  String get todayMoodGratitudeHint => 'Tu nota de gratitud...';

  @override
  String get todayMoodJournalNoteHeader => 'NOTA DEL DIARIO';

  @override
  String get todayMoodJournalNoteHint => '¿Cómo estuvo tu día?...';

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
  String get todayMoodSavedSnack => 'Tu ánimo se guardó';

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
  String get todayLifestyleSocialSub => 'conexiones significativas';

  @override
  String get todayLifestyleStressLevel => 'Nivel de estrés';

  @override
  String get todayLifestyleStressCalm => 'Calma';

  @override
  String get todayLifestyleStressMax => 'Máx.';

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
    return 'Si una cuenta usa $email, te llegará un enlace de restablecimiento.';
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
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount hábitos activos · racha de $streak días',
      one: '1 hábito activo · racha de $streak días',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '$completed/$total completadas hoy';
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
    return '¿Seguro que quieres eliminar la meta “$title”?';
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
    return '“A tu ritmo actual, es decir, DCA trimestral y ahorro del 38%, alcanzas la libertad a los $age años”.';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'en $years años · tasa de retiro seguro del 4%';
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
    return '“Lo escribiste en diciembre de 2025 y lo leíste 3 veces en los últimos 4 meses. $count párrafos siguen sin cambios”.';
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
    return 'Tu recorrido “$programName” terminó. Completaste $completed/$total días ($consistency% de constancia)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · omitiste $missedDays días';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Terminó la semana $week y completaste casi todos los días ($days/7). Estás encontrando el ritmo de “$program”; recuerda lo difícil que antes parecía lo que esta semana ya te resultó fácil. La semana pasada quizá parecía lejano; ahora se está volviendo un hábito. Este ritmo es excelente.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'Diste el paso $days/7 días de la semana $week. El cuerpo y la mente se están adaptando: superaste la mitad y es un ritmo sostenible. ¿Qué tuvieron en común los días en que sí lo hiciste? Intenta conservar ese entorno la próxima semana.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 en la semana $week. No es poco: es más que cero. No te castigues por los días omitidos; no es pereza, puede faltar un desencadenante o haber demasiada dificultad. Reduce un paso: por ejemplo, prueba 3 minutos en lugar de 10. Empieza la próxima semana.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Terminó la semana $week. El hábito aún no se afianzó, y está bien. Al principio, la mayoría tropieza, se levanta y vuelve a intentarlo. El programa no te está presionando: puedes empezar desde el día 1 cuando quieras. ¿Qué faltó esta semana? Ajústalo y vuelve al programa.';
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
    return '✓ Se completaron $count rutinas con datos de salud.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ “$name” completada para hoy';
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
    return '$base · $shown visibles';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'Se eliminará “$name”. Esta acción no se puede deshacer.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Recordatorio $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ “$name” actualizada';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Rutina “$name” creada';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Termina: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Meta: $target · ¿qué hiciste hoy?';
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
    return 'La personalización de “$title” estará disponible pronto';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Sin resultados para “$query”';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '“Se requieren correo y contraseña”.';

  @override
  String get authErrorPasswordPolicy =>
      '“La contraseña no cumple los requisitos de seguridad”.';

  @override
  String get authConfirmEmailNotice =>
      '“Revisa tu correo y confirma tu cuenta”.';

  @override
  String get authErrorCredentialsMismatch =>
      '“El correo o la contraseña no coinciden. ¿Quieres intentarlo de nuevo?”.';

  @override
  String get authForgotPasswordTitle => 'Restablecer contraseña';

  @override
  String get authForgotPasswordBody =>
      'Se enviará un enlace de restablecimiento a tu correo.';

  @override
  String get authEmailHint => 'Correo electrónico';

  @override
  String get authCancel => 'Cancelar';

  @override
  String get authSend => 'Enviar';

  @override
  String get authErrorValidEmailRequired => '“Se requiere un correo válido”.';

  @override
  String get authWelcomeTitle => 'Te damos la bienvenida a\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '“Tus datos te pertenecen”.';

  @override
  String get authEmailLabel => 'CORREO ELECTRÓNICO';

  @override
  String get authEmailSampleHint => 'nombre@example.com';

  @override
  String get authPasswordLabel => 'CONTRASEÑA';

  @override
  String get authForgotPasswordLink => 'Olvidé mi contraseña';

  @override
  String get authPasswordMinHint => 'al menos 8 caracteres';

  @override
  String get authPasswordRuleMinLength => 'Al menos 8 caracteres';

  @override
  String get authPasswordRuleUppercase => 'Al menos 1 letra mayúscula';

  @override
  String get authPasswordRuleLowercase => 'Al menos 1 letra minúscula';

  @override
  String get authPasswordRuleDigit => 'Al menos 1 dígito';

  @override
  String get authPasswordRuleSpecial =>
      'Al menos 1 carácter especial (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Puede que ya exista una cuenta con este correo. Prueba a iniciar sesión o a restablecer tu contraseña.';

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
  String get authLegalAnd => ' y la ';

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
    return '✓ “$name” completada hoy';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '“$name” eliminada';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ “$name” completada';
  }

  @override
  String get routineReminderChannelName => 'Recordatorios de rutinas';

  @override
  String get routineReminderChannelDesc =>
      'Recordatorios diarios para tus rutinas';

  @override
  String get routineReminderTitle => 'Es hora de una rutina';

  @override
  String get routineReminderBodyCalm =>
      'Un recordatorio amable: tu rutina te espera cuando estés listo.';

  @override
  String get routineReminderBodyTough =>
      'Sin excusas. Completa la rutina de hoy, ahora.';

  @override
  String get routineReminderBodyStoic =>
      'Esto está bajo tu control: esta rutina. Dedícale atención.';

  @override
  String get routineReminderActionDone => 'Listo';

  @override
  String get logEditTopBarLabel => 'Registro · Editar';

  @override
  String get logEditTitle => 'Revisión diaria';

  @override
  String get logEditSearchHint => 'Buscar categoría';

  @override
  String get logEditNoValueYet => 'Aún no hay valor';

  @override
  String get logEditNoRecordsYet => 'Aún no hay registros';

  @override
  String get logEditSaveButton => 'Guardar';

  @override
  String get logEditCancelButton => 'Cancelar';

  @override
  String get logEditTextLabel => 'Texto';

  @override
  String get lifeMilestoneCancelButton => 'Cancelar';

  @override
  String get lifeMilestoneAddButton => 'Agregar';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ÚLTIMA MEDICIÓN · HOY A LAS 07:14';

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
  String get onboardingFlowLifeAppBarTitle => 'Configurar vida';

  @override
  String get onboardingFlowSkip => 'Omitir';

  @override
  String get onboardingFlowNext => 'Siguiente';

  @override
  String get onboardingFlowBuilding => 'Creando...';

  @override
  String get onboardingFlowLifeIdentityTitle =>
      '¿En quién quieres convertirte?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Describe la persona que quieres llegar a ser.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'p. ej., alguien creativo y disciplinado, con independencia financiera y que vive a su manera.';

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
      'Agrega metas con distintos horizontes de tiempo.';

  @override
  String get onboardingFlowLifeAddGoal => 'Agregar meta';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horizonte';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Título';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Objetivo medible';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'p. ej., un patrimonio neto de \$100k';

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
      'ENFOQUE PRINCIPAL DE ESTE AÑO';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'p. ej., construir independencia financiera con mi empresa emergente';

  @override
  String get onboardingFlowLifeChangeLabel => 'QUÉ DEBE CAMBIAR';

  @override
  String get onboardingFlowLifeChangeHint =>
      'p. ej., dejar de posponer las sesiones de trabajo profundo';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Regla de alineación';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      '¿Cuándo debe considerarse que un día estuvo alineado con tus metas?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Completar al menos 1 tarea crítica';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Registrar 3 o más horas productivas';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Seguir mi rutina diaria';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Regla personalizada';

  @override
  String get onboardingFlowLifeFinishButton =>
      'Finalizar configuración de vida';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Configurar educación';

  @override
  String get onboardingFlowEducationFocusTitle => 'Enfoque actual';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '¿Cuál es tu principal meta educativa o profesional ahora?';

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
      'p. ej., Cálculo 101, curso intensivo de Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Disponibilidad semanal';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      '¿Qué días puedes estudiar?';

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
      'Distribuimos tus minutos semanales de manera uniforme. Ajústalos si hace falta.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Aún no se creó un horario.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Revisar y crear';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Tu entorno de aprendizaje está listo.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Concentración';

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
  String get templatesReadyHeading => 'Plantillas listas para usar';

  @override
  String get templatesRecommendCta =>
      '¿No sabes por dónde empezar? Déjame sugerirte un punto de partida respaldado por la ciencia.';

  @override
  String get templatesSearchHint => 'Buscar plantillas...';

  @override
  String get templatesDomainAll => 'Todo';

  @override
  String get templatesNoMatch => 'No hay plantillas coincidentes';

  @override
  String get templatesNotFoundTitle => 'No se encontró la plantilla';

  @override
  String get templatesNotFoundHeading => 'Esta plantilla no existe';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'DESCRIPCIÓN';

  @override
  String get templatesSectionWhy => '¿POR QUÉ ESTO?';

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
  String templatesAddedToList(Object title) {
    return '✓ “$title” se agregó a tu lista de rutinas';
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
  String get templatesFinishAddRoutine => 'Finalizar y agregar a rutina';

  @override
  String get templatesNextStep => 'Siguiente paso';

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
      'Agrega tu primera categoría para empezar.';

  @override
  String get categoriesSearchHint => 'Buscar categorías';

  @override
  String get categoriesNoMatchTitle => 'Sin coincidencias';

  @override
  String get categoriesNoMatchMessage => 'Prueba otra búsqueda.';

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
  String get categoriesTypeBoolean => 'Booleana (hecho / sin hacer)';

  @override
  String get categoriesTypeNumeric => 'Numérica (kg, min, ₺, cantidad)';

  @override
  String get categoriesTypeText => 'Texto';

  @override
  String get categoriesTypeScale => 'Escala (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Unidad';

  @override
  String get categoriesFieldMin => 'Mín.';

  @override
  String get categoriesFieldMax => 'Máx.';

  @override
  String get categoriesFieldColor => 'Color';

  @override
  String get categoriesFieldIcon => 'Ícono';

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
  String get categoriesTypeShortBoolean => 'Booleana';

  @override
  String get categoriesTypeShortScale => 'Escala';

  @override
  String get categoriesTypeShortNumeric => 'Numérica';

  @override
  String get categoriesDetailFallback => 'Categoría';

  @override
  String get categoriesNotFound => 'No se encontró la categoría';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Categoría · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detalles';

  @override
  String get categoriesActive => 'Activo';

  @override
  String get categoriesSave => 'Guardar';

  @override
  String get categoriesSectionLogs => 'Registrar entradas';

  @override
  String get categoriesNoEntries => 'Aún no hay entradas.';

  @override
  String get categoriesSectionPlans => 'Planes';

  @override
  String get categoriesAddPlan => 'Agregar plan';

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
  String get categoriesFilterAll => 'Todo';

  @override
  String get categoriesCadenceDaily => 'Diaria';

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
  String get categoriesSummaryCount => 'Entradas';

  @override
  String get categoriesSummaryTotal => 'Total';

  @override
  String get categoriesSummaryAvg => 'Prom.';

  @override
  String get categoriesNewEntry => 'Nueva entrada';

  @override
  String get categoriesEditEntry => 'Editar entrada';

  @override
  String get categoriesPickDate => 'Elegir fecha';

  @override
  String get categoriesCompleted => 'Completada';

  @override
  String get categoriesFieldNote => 'Nota';

  @override
  String get categoriesFieldSource => 'Fuente';

  @override
  String get categoriesDeleteConfirmTitle => '¿Eliminar categoría?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Se eliminarán todas las entradas de esta categoría.';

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
  String get onboardingInitialize => 'Inicializar LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcional)';

  @override
  String get onboardingStepActorTitle => 'El protagonista';

  @override
  String get onboardingStepActorSubtitle =>
      'Tus datos biométricos son la base de cada métrica que calcula LifeOS.';

  @override
  String get onboardingGenderLabel => 'GÉNERO';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderFemale => 'Femenino';

  @override
  String get onboardingAgeLabel => 'Edad';

  @override
  String get onboardingUnitYears => 'años';

  @override
  String get onboardingHeightLabel => 'Estatura';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'pies';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'El motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Enfermedades activas, medicamentos y suplementos: se usan para que los consejos de IA sean seguros y personalizados.';

  @override
  String get onboardingConditionsLabel => 'Enfermedades';

  @override
  String get onboardingConditionsHint => 'p. ej., asma, hipertensión';

  @override
  String get onboardingMedicationsLabel => 'Medicamentos activos';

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
  String get onboardingSupplementFreqPlaceholder =>
      'Frecuencia (p. ej., diaria)';

  @override
  String get onboardingAllergiesLabel => 'Alergias';

  @override
  String get onboardingAllergiesHint => 'p. ej., cacahuates, penicilina';

  @override
  String get onboardingStepMotionTitle => 'El movimiento';

  @override
  String get onboardingStepMotionSubtitle =>
      'Define tu nivel de actividad base y los días en que entrenas habitualmente.';

  @override
  String get onboardingActivityLevelLabel => 'NIVEL DE ACTIVIDAD';

  @override
  String get onboardingActivitySedentary => 'Sedentario';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Trabajo de escritorio, mayormente sentado.';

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
  String get onboardingActivityVeryDesc => '6 o más sesiones intensas/semana.';

  @override
  String get onboardingActivitySuper => 'Sumamente activo';

  @override
  String get onboardingActivitySuperDesc => 'Deportista / trabajo físico.';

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
  String get onboardingStepRechargeTitle => 'La recarga';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Dormir bien es la base de todas las demás métricas.';

  @override
  String get onboardingSleepTargetLabel => 'Duración de sueño objetivo';

  @override
  String get onboardingUnitHours => 'h';

  @override
  String get onboardingScheduleLabel => 'HORARIO';

  @override
  String get onboardingBedtimeLabel => 'Hora de acostarse';

  @override
  String get onboardingWakeUpLabel => 'Despertar';

  @override
  String get onboardingStepNorthStarTitle => 'La estrella guía';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Elige tu rumbo. Calcularemos el resto.';

  @override
  String get onboardingGoalLose => 'Perder';

  @override
  String get onboardingGoalLoseDesc =>
      'Déficit calórico sostenido que conserva la masa magra.';

  @override
  String get onboardingGoalMaintain => 'Mantener';

  @override
  String get onboardingGoalMaintainDesc =>
      'Peso estable, con enfoque en el rendimiento y la recuperación.';

  @override
  String get onboardingGoalGain => 'Ganar';

  @override
  String get onboardingGoalGainDesc =>
      'Superávit orientado a la hipertrofia muscular.';

  @override
  String get onboardingDailyFuelLabel => 'TU ENERGÍA DIARIA';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'TMB';

  @override
  String get onboardingTdeeLabel => 'GETD';

  @override
  String get onboardingProteinLabel => 'PROTEÍNAS';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Establece una nueva contraseña';

  @override
  String get resetPasswordBody =>
      'Ingresa una nueva contraseña para tu cuenta.';

  @override
  String get resetPasswordSubmit => 'Actualizar contraseña';

  @override
  String get resetPasswordSuccess => 'Tu contraseña se actualizó.';

  @override
  String get resetPasswordFailed =>
      'No se pudo actualizar la contraseña. Inténtalo de nuevo.';

  @override
  String get authErrorOffline =>
      'Estás sin conexión. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get authErrorRateLimited =>
      'Demasiados intentos en poco tiempo. Para proteger las cuentas pausamos los nuevos intentos unos minutos. Revisa la dirección y la contraseña y vuelve a intentarlo; un correo solicitado puede tardar hasta una hora.';

  @override
  String get authErrorRateLimitedMail =>
      'Se pidieron demasiados correos en poco tiempo. Para proteger las cuentas pausamos las nuevas solicitudes un rato. Revisa tu bandeja de entrada y la carpeta de spam; podrás pedir un correo nuevo más tarde, como mucho en una hora.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Confirma tu correo antes de iniciar sesión.';

  @override
  String get authErrorRecoveryExpired =>
      'Este enlace de restablecimiento venció o ya se usó. Solicita uno nuevo.';

  @override
  String get authErrorSessionExpired =>
      'Tu sesión venció. Inicia sesión de nuevo.';

  @override
  String get authErrorSessionEnded =>
      'Se cerró tu sesión. Tus registros siguen en este teléfono. Inicia sesión en la misma cuenta para verlos.';

  @override
  String get authErrorSessionChanged =>
      'Tu sesión cambió. Abre un nuevo enlace de restablecimiento para continuar.';

  @override
  String get authErrorUnavailable =>
      'No pudimos completar esta solicitud. Inténtalo de nuevo.';

  @override
  String get authErrorCaptchaFailed =>
      'No se superó la verificación de seguridad. Inténtalo de nuevo.';

  @override
  String get authCaptchaLabel => 'Verificación de seguridad';

  @override
  String get authCheckEmailTitle => 'Revisa tu correo';

  @override
  String authCheckEmailBody(Object email) {
    return 'Si $email puede usarse para una cuenta nueva, te llegará un enlace de confirmación. Ábrelo para terminar de configurar tu cuenta. ¿Ya tienes una cuenta con esta dirección? Inicia sesión o restablece tu contraseña.';
  }

  @override
  String get authCheckEmailResend => 'Reenviar correo';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Si esta dirección puede recibir un enlace, ya va en camino.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Primero confirma $email: abre el enlace del correo que te enviamos. Si no llegó o ya caducó, pide uno nuevo abajo.';
  }

  @override
  String get authCheckEmailChange => 'Usar otra dirección';

  @override
  String get authLinkWorking => 'Abriendo tu enlace…';

  @override
  String get authLinkSwitchTitle => '¿Cambiar de cuenta?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Tu sesión está abierta con $email. Este enlace abre la cuenta a la que se envió y cierra tu sesión en este teléfono. Ábrelo solo si pediste este correo.';
  }

  @override
  String get authLinkSwitchConfirm => 'Abrir el enlace';

  @override
  String get authLinkConfirmedTitle => 'Correo confirmado';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Iniciaste sesión con $email.';
  }

  @override
  String get authLinkFailedTitle => 'Este enlace no funcionó';

  @override
  String get authLinkExpired =>
      'Venció o ya se usó. Si tu correo ya está confirmado, solo inicia sesión. Si no, envíate un correo nuevo.';

  @override
  String get authLinkDamaged =>
      'Está incompleto, dañado o no es de LifeOS. Ábrelo directamente desde nuestro correo o envíate uno nuevo.';

  @override
  String get authLinkSendConfirmation =>
      'Enviar un nuevo correo de confirmación';

  @override
  String get authLinkSendReset => 'Enviar un nuevo correo de restablecimiento';

  @override
  String authLinkSent(Object email) {
    return 'Si hay una cuenta pendiente para $email, un correo nuevo va en camino.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'El inicio de sesión con cuenta no está disponible en esta versión. Tus datos permanecen en este teléfono.';

  @override
  String get onb2HeroTitle => 'Una IA que ve toda tu vida.';

  @override
  String get onb2HeroTitleNoAi => 'Toda tu vida, en un solo lugar.';

  @override
  String get onb2HeroQuote =>
      'Registro local. Las entradas manuales funcionan sin conexión.';

  @override
  String get onb2Proof1T => 'Registros locales';

  @override
  String get onb2Proof1D =>
      'Guarda tus registros diarios en el dispositivo. La sincronización en la nube es opcional.';

  @override
  String get onb2Proof2T => 'Sin cuenta';

  @override
  String get onb2Proof2D => 'Sin correo. Uso completo desde el primer momento.';

  @override
  String get onb2Proof3T => 'IA con tu autorización';

  @override
  String get onb2Proof3D =>
      'Cuando haya IA en línea disponible, revisa el texto exacto y el proveedor indicado antes de enviarlo.';

  @override
  String get onb2Disclaimer =>
      'LifeOS no es una app médica: no diagnostica ni trata. Los patrones mostrados son correlaciones, no causalidad.';

  @override
  String get onb2DisclaimerAck => 'Entendido';

  @override
  String get onb2Start => 'Comenzar';

  @override
  String get onboardingPhoneEnough =>
      'No necesitas reloj inteligente: LifeOS funciona por completo con los datos de tu teléfono y lo que registres manualmente.';

  @override
  String get onboardingAhaExampleTag => 'ANÁLISIS DE EJEMPLO';

  @override
  String get onboardingAhaExampleInsight =>
      'En las semanas en que duermes menos de 6 horas, tus gastos aumentan un 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS busca relaciones en los datos que eliges registrar. Este es un ejemplo ilustrativo, no una predicción; encontrar un patrón requiere suficientes datos coincidentes y no está garantizado.';

  @override
  String get onb2IntentTitle => '¿Qué es lo que más quieres mejorar ahora?';

  @override
  String get onb2IntentSub =>
      'Elige una opción: tu gemelo comienza aquí. Siempre puedes cambiarla después.';

  @override
  String get onb2IntentSleep => 'Dormir mejor';

  @override
  String get onb2IntentSleepD => 'Ritmo y descanso';

  @override
  String get onb2IntentEnergy => 'Más energía';

  @override
  String get onb2IntentEnergyD => 'Movimiento y nutrición';

  @override
  String get onb2IntentMoney => 'Control del dinero';

  @override
  String get onb2IntentMoneyD => 'Presupuesto y ahorro';

  @override
  String get onb2IntentFocus => 'Concentración y aprendizaje';

  @override
  String get onb2IntentFocusD => 'Trabajo profundo';

  @override
  String get onb2IntentHabit => 'Constancia en los hábitos';

  @override
  String get onb2IntentHabitD => 'Rutina y racha';

  @override
  String get onb2IntentBalance => 'Equilibrio general';

  @override
  String get onb2IntentBalanceD => 'Un poco de todo';

  @override
  String get onb2SkipForNow => 'Omitir por ahora';

  @override
  String get onb2Continue => 'Continuar';

  @override
  String get onb2ContextTitle => 'Unas preguntas sencillas.';

  @override
  String get onb2ContextSub =>
      'Los temas más delicados (medicamentos, datos biométricos) vendrán después, cuando uses esa función por primera vez.';

  @override
  String get onb2BedtimeQ => '¿A qué hora sueles acostarte?';

  @override
  String get onb2BedBefore22 => 'Antes de las 22:00';

  @override
  String get onb2BedAfter01 => 'Después de la 01:00';

  @override
  String get onb2WakeQ => '¿A qué hora quieres despertar?';

  @override
  String get onb2WakeVariable => 'varía';

  @override
  String get onb2SleepTargetLabel => 'Sueño objetivo';

  @override
  String get onb2SkipStep => 'Omitir';

  @override
  String get onb2TwinForming => 'Tu gemelo se está formando.';

  @override
  String get onb2TwinFormingSub =>
      'Creando un comienzo real a partir de tus elecciones.';

  @override
  String get onb2SeedRoutineSub => '3 pasos · diario';

  @override
  String get onb2SeedTrackingT => 'El seguimiento está listo';

  @override
  String get onb2SeedTrackingD => 'Ingreso rápido y registros manuales';

  @override
  String get onb2SeedInsightT => 'Meta del primer análisis';

  @override
  String get onb2SeedInsightD => 'Tu primer patrón con 14 días de datos';

  @override
  String get onb2Ready => 'Listo';

  @override
  String get onb2RoutineSleep => 'Desaceleración nocturna';

  @override
  String get onb2RoutineEnergy => 'Rutina de energía matutina';

  @override
  String get onb2RoutineMoney => 'Registro nocturno de gastos';

  @override
  String get onb2RoutineFocus => 'Bloque de concentración profunda';

  @override
  String get onb2RoutineHabit => 'Rutina de anclaje diario';

  @override
  String get onb2RoutineBalance => 'Rutina nocturna de equilibrio';

  @override
  String get onb2FirstTouchTitle => 'Un toque para hoy.';

  @override
  String get onb2FirstTouchSub =>
      'Registra tu agua: aquí empieza a aprender tu gemelo.';

  @override
  String get onb2WaterCup => 'Un vaso de agua';

  @override
  String get onb2WaterHint => 'Completa a medida que bebas · meta de 2.5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'La cantidad seleccionada se guarda cuando tocas Continuar.';

  @override
  String get onb2WaterRecorded =>
      'Esta cantidad ya se registró. Continuar no la agregará de nuevo.';

  @override
  String get onb2DoLater => 'Lo haré después';

  @override
  String get onb2NotifTitle =>
      '¿Quieres un recordatorio para tu rutina de la noche?';

  @override
  String get onb2NotifSub =>
      'Con la voz de tu mentor, como máximo 1 al día. Desactívalo cuando quieras.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Sin mensajes de más. Un recordatorio amable, solo a la hora de tu rutina.';

  @override
  String get privacyHookPermissionMicro =>
      'Los recordatorios se programan en tu dispositivo: ningún dato relacionado sale de él.';

  @override
  String get onb2NotifDecline => 'Ahora no';

  @override
  String get onb2NotifAccept => 'Recordármelo';

  @override
  String get onb2PaywallTitle => '¿Una app para las tres áreas?';

  @override
  String get onb2PaywallSub =>
      'Salud, dinero y aprendizaje en un solo lugar. Empieza con Gratis y explora las opciones Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 áreas · ingreso rápido · resumen semanal · 5 rutinas activas';

  @override
  String get onb2ProFeatures =>
      'Más rutinas · IA en línea opcional cuando esté disponible, con autorización del texto por solicitud · patrones entre áreas · resúmenes mensuales';

  @override
  String get onb2ProFeaturesNoAi =>
      'Más rutinas · patrones entre áreas · resúmenes mensuales';

  @override
  String get onb2ContinueFree => 'Continuar con Gratis';

  @override
  String get onb2TryPro => 'Explorar Premium';

  @override
  String get todayNowKickerRoutine => 'AHORA · RUTINA';

  @override
  String get todayNowKickerBreak => 'AHORA · RESPIRA';

  @override
  String get todayNowKickerEvening => 'AHORA · FIN DEL DÍA';

  @override
  String get todayNowMoodSub => 'revisión de mediodía · 10 segundos';

  @override
  String get todayNowEveningTitle => 'Cuenta tu día en 5 minutos.';

  @override
  String get todayNowEveningSub => 'Z-Report · voz o texto';

  @override
  String get todayNowStartZ => 'Iniciar Z-Report';

  @override
  String get todayNowTomorrow => 'Mañana';

  @override
  String get todayNowComplete => 'Completar';

  @override
  String get todayNowSnooze => 'Después';

  @override
  String get todayNowAllDone => 'Por hoy ya terminaste: solo observa el pulso.';

  @override
  String get todayNowTodayTag => 'hoy';

  @override
  String get todaySectionPulse => 'Pulso por área';

  @override
  String get todayArchiveRow => 'Archivo: días anteriores';

  @override
  String get pw2Hero => 'Salud, dinero y aprendizaje: un gemelo.';

  @override
  String get pw2HeroSub =>
      'El nivel gratuito sigue disponible. Premium agrega funciones de análisis y conexión.';

  @override
  String get pw2TableTitle => 'Comparación transparente';

  @override
  String get pw2RowDomains => 'Seguimiento básico de 5 áreas';

  @override
  String get pw2RowQuickAdd => 'Ingreso rápido';

  @override
  String get pw2RowWeekly => 'Resumen semanal';

  @override
  String get pw2RowRoutines => 'Rutinas activas';

  @override
  String get pw2RowTrackers => 'Mediciones personalizadas';

  @override
  String get pw2RowAiJournal =>
      'Análisis opcional del diario con IA en línea, cuando esté disponible';

  @override
  String get pw2RowCross => 'Correlaciones entre áreas';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Resumen mensual';

  @override
  String get pw2RowVoiceZ => 'Z-Report por voz';

  @override
  String get pw2RowAnalytics => 'Análisis avanzados';

  @override
  String get pw2RowExport => 'Exportación de datos';

  @override
  String get pw2TrialTitle => 'Prueba de 14 días: qué ocurre y cuándo';

  @override
  String get pw2TrialNoSurprise => 'Sin sorpresas. Fechas claras.';

  @override
  String get pw2TrialN1T => 'Hoy · acceso completo';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · todas las funciones Pro';
  }

  @override
  String get pw2TrialN2T => 'Día 12 · aún gratis';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · quedan 2 días: cancela cuando quieras en la tienda';
  }

  @override
  String get pw2TrialN3T => 'Día 14 · comienza el cobro';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · la tienda cobra a menos que canceles';
  }

  @override
  String get pw2TrialCta => 'Probar 14 días gratis';

  @override
  String get pw2OfferConfirmationNote =>
      'Antes de confirmar, la tienda muestra el precio, las condiciones de cobro y cualquier oferta disponible para ti.';

  @override
  String get pw2GoPro => 'Obtener Premium';

  @override
  String get pw2AlreadyPremium => 'Ya tienes Premium';

  @override
  String get pw2CheckingAccount => 'Comprobando las compras de esta cuenta…';

  @override
  String get pw2CheckFailed =>
      'No se pudieron comprobar las compras de esta cuenta, así que un derecho que tengas puede no aparecer aquí todavía. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get restoreRefusedOtherAccount =>
      'Esta compra pertenece a otra cuenta de LifeOS. Inicia sesión en esa cuenta para usarla.';

  @override
  String get restoreRefusedSignIn =>
      'Inicia sesión en tu cuenta de LifeOS y vuelve a restaurar.';

  @override
  String get restoreRefusedNotConfirmed =>
      'La tienda no confirmó una compra activa para esta cuenta.';

  @override
  String get restoreRefusedUnreachable =>
      'No pudimos verificar la compra en este momento. Nada cambió. Inténtalo más tarde.';

  @override
  String get onb2PlusActive => 'Tu plan Plus está activo';

  @override
  String get paywallPlusTitle => 'Tienes el plan Plus. Incluye:';

  @override
  String get paywallPlusOther =>
      'Las demás funciones son parte de Premium. Para cambiar, cancela Plus en tu tienda. Cuando termine, podrás iniciar Premium aquí.';

  @override
  String get paywallManageSubscription => 'Administrar suscripción';

  @override
  String get pw2GoPlus => 'Obtener Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mes · renovación automática · cancela cuando quieras';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/año · renovación automática · cancela cuando quieras';
  }

  @override
  String get pw2PeriodMonthly => 'Mensual';

  @override
  String get pw2PeriodYearly => 'Anual';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Ahorra $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'La prueba gratuita se aplica a los planes mensuales: el plan anual comienza de inmediato.';

  @override
  String get pw2NoTrialNote =>
      'Este producto no tiene prueba, pero Gratis siempre es completo y sin límites. Pruébalo primero si quieres.';

  @override
  String get pw2StoreFailMsg =>
      'No se pudo acceder a la tienda. Los precios no se cargaron: revisa tu conexión.';

  @override
  String get pw2CtaWaitsPrice => 'se activa cuando se carga el precio';

  @override
  String get pw2FreeWorks =>
      'Gratis siempre funciona por completo, para siempre, incluso si no cargan los precios.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Tu plan no activa la sincronización en la nube. Las conexiones opcionales se administran por separado en la configuración.';

  @override
  String get paywallFreeTierPromise =>
      'El nivel gratuito nunca desaparecerá de repente: lo que hoy es gratis seguirá siéndolo.';

  @override
  String get twinStateEmpty =>
      'Apenas nos estamos conociendo. Mejoraré a medida que me des información.';

  @override
  String get twinStateSparse => 'Estoy tomando forma: unos días más.';

  @override
  String get twinStateRich => 'Ya te conozco bien. ¿Quieres preguntarme algo?';

  @override
  String get twinStateDormant =>
      'Estoy aquí, te espero. Vuelve cuando estés listo.';

  @override
  String get twinLabel => 'TU GEMELO';

  @override
  String get healthConnectTitle => 'Conecta tus datos de salud';

  @override
  String healthConnectBody(String source) {
    return 'Lee de $source los datos de pasos, sueño y entrenamientos que autorices. Tú controlas el acceso en la configuración de salud del dispositivo.';
  }

  @override
  String get healthConnectCta => 'Conectar';

  @override
  String get healthConnectConnected => 'Conectado';

  @override
  String get healthConnectAppleRequestCompleted =>
      'Solicitud de acceso completada';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Administra el acceso de lectura en Apple Health. LifeOS no puede comprobar qué tipos de datos autorizaste.';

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
      'Se necesita permiso: activa el acceso a salud en Configuración.';

  @override
  String get healthPhoneEnough =>
      '¿No tienes un reloj u otro dispositivo de seguimiento? LifeOS funciona por completo con tu teléfono.';

  @override
  String get privacyHook2 =>
      'Lleva un seguimiento de salud, hábitos y rutinas en un solo lugar. El acceso a salud y la sincronización en la nube son opcionales; las funciones disponibles dependen del dispositivo y los permisos.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Completado automáticamente con tus datos de salud';

  @override
  String get healthCoachEmpty =>
      'Tu entrenador comenzará a hablar aquí a medida que registres datos.';

  @override
  String get healthReadinessEmptyHint =>
      'Conecta Apple Health o agrega un registro: tu puntuación de preparación y las métricas se forman aquí con tus datos reales.';

  @override
  String get healthEmptyToday =>
      'No hay registros de hoy. Aparecerán aquí a medida que los agregues.';

  @override
  String get healthEmptyWorkout => 'Aún no hay entrenamientos registrados.';

  @override
  String get healthEmptyNutrition => 'Aún no hay comidas registradas.';

  @override
  String get healthEmptySleep => 'Aún no hay sueño registrado.';

  @override
  String get healthEmptyMedication =>
      'Aún no hay medicamentos ni suplementos registrados.';

  @override
  String get healthEmptyBloodwork =>
      'Aún no hay análisis de sangre registrados.';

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
    return '${hours}h ${minutes}m de sueño';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Registrar un entrenamiento';

  @override
  String get healthHubWorkoutLogSub =>
      'Sesión de fuerza o cardio con duración y calorías';

  @override
  String get healthHubNutritionLogTitle => 'Registrar una comida';

  @override
  String get healthHubNutritionLogSub =>
      'Comida con calorías y macros: no se estima nada';

  @override
  String get healthEmptyMeasurementHistory =>
      'Aún no hay mediciones registradas.';

  @override
  String get healthEmptyLogCta => 'Agregar registro';

  @override
  String get chronicTitle => 'Seguimiento crónico';

  @override
  String get chronicIntro =>
      'Para quienes registran medicamentos, mediciones o análisis de sangre con frecuencia: todo en un lugar.';

  @override
  String chronicMedsCount(String count) {
    return 'Medicamentos activos: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Aún no hay medicamentos activos. Toca para agregar uno.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Última medición: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Aún no hay mediciones registradas. Toca para agregar una.';

  @override
  String chronicBloodworkSummary(String count, String date) {
    return '$count paneles registrados · último: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Aún no hay análisis de sangre registrados. Toca para agregar tu primer panel.';

  @override
  String get healthChronicRowTitle => 'Seguimiento crónico';

  @override
  String get healthChronicRowSub =>
      'Registra tus medicamentos, mediciones y análisis de sangre en un solo lugar';

  @override
  String get educationMentorEmpty =>
      'Tu mentor comenzará a hablar aquí a medida que registres tus estudios.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Tu total semanal y el desglose diario se forman aquí a medida que registras tiempo de estudio.';

  @override
  String get educationEmptyToday => 'No hay estudio registrado hoy.';

  @override
  String get educationEmptyCourses => 'Aún no agregaste ningún curso.';

  @override
  String get educationEmptyBooks => 'Aún no agregaste ningún libro.';

  @override
  String get educationEmptyPomodoro => 'Aún no hay sesiones Pomodoro.';

  @override
  String get educationEmptyPlan => 'Aún no hay plan semanal.';

  @override
  String get educationEmptyReview =>
      'La revisión necesita al menos unos días de datos de estudio.';

  @override
  String get educationEmptyAddCta => 'Agregar tarea / plantilla';

  @override
  String get miscVehicleEmpty =>
      'Aún no agregaste un vehículo. Agrega uno para registrar combustible, servicios y costos en un lugar.';

  @override
  String get miscVehicleEmptyCta => 'Agregar vehículo';

  @override
  String get healthBloodworkEmpty =>
      'Aún no agregaste análisis de sangre. Al ingresar resultados de paneles, aparecerán aquí tus marcadores, rangos de referencia y tendencias.';

  @override
  String get healthVitalsEmptyMessage =>
      'Tus signos vitales aparecerán aquí al conectar Apple Health o Health Connect, o a medida que registres datos.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Aún no hay medidas corporales. Cuando registres la primera, aparecerán aquí las tendencias de peso, cintura, grasa corporal y músculo.';

  @override
  String get weeklyEssenceEmpty =>
      'Aún no hay suficientes datos para el resumen semanal. Al registrar ánimo, concentración y hábitos, aparecerá aquí la esencia de la semana.';

  @override
  String get weeklyReflectionEmpty =>
      'Aún no hay reflexión. Cuando acumules suficientes entradas del diario, aparecerá aquí un resumen semanal.';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Colación';

  @override
  String get mealPreWorkout => 'Antes de entrenar';

  @override
  String get mealPostWorkout => 'Después de entrenar';

  @override
  String get healthLogWorkoutTitle => 'Registrar entrenamiento';

  @override
  String get healthLogCardioTitle => 'Registrar cardio';

  @override
  String get healthLogMealTitle => 'Registrar comida';

  @override
  String get healthLogVitalTitle => 'Registrar medición';

  @override
  String get healthLogSheetSubtitle =>
      'Solo se guarda lo que ingresas: no se estima nada.';

  @override
  String get healthFieldName => 'Nombre (opcional)';

  @override
  String get healthFieldDurationMin => 'Duración (min)';

  @override
  String get healthFieldCaloriesKcal => 'Calorías (kcal)';

  @override
  String get healthFieldActivityName => 'Actividad';

  @override
  String get healthFieldDistanceKm => 'Distancia (km, opcional)';

  @override
  String get healthFieldProteinG => 'Proteínas (g)';

  @override
  String get healthFieldCarbsG => 'Carbohidratos (g)';

  @override
  String get healthFieldFatG => 'Grasas (g)';

  @override
  String get healthFieldValue => 'Valor';

  @override
  String get healthLogSave => 'Guardar';

  @override
  String get healthLogPositiveNumber => 'Ingresa un número mayor que 0';

  @override
  String get healthLogSavedSnack => 'Guardado';

  @override
  String get healthLogFailedSnack =>
      'No se pudo guardar: no se escribió nada. Inténtalo de nuevo.';

  @override
  String get commonNotSavedSnack =>
      'No se pudo aplicar: nada cambió. Inténtalo de nuevo.';

  @override
  String get healthVitalRestingHr => 'Frecuencia cardíaca en reposo';

  @override
  String get healthVitalSystolic => 'Sistólica';

  @override
  String get healthVitalDiastolic => 'Diastólica';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Movilidad';

  @override
  String get healthTrainingTypeOther => 'Otra';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    return '$count sesiones · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Todas las mediciones';

  @override
  String healthBodyCompLatest(String date) {
    return 'Más reciente: $date';
  }

  @override
  String get healthStatWaist => 'Cintura';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas',
      one: '1 comida',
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
  String get weeklyNextWeek => 'Semana siguiente';

  @override
  String get weeklyMetricSleep => 'Sueño promedio';

  @override
  String get weeklyMetricWater => 'Agua';

  @override
  String get weeklyMetricFocus => 'Tiempo de concentración';

  @override
  String get monthlySummarySection => 'RESUMEN DEL MES';

  @override
  String get weeklyMetricHabits => 'Hábitos';

  @override
  String weeklyValueCompletions(int count) {
    return '$count veces completadas';
  }

  @override
  String get weeklyMetricRoutines => 'Cumplimiento de rutinas';

  @override
  String get weeklyMetricAlignment => 'Alineación';

  @override
  String get weeklyMetricJournal => 'Entradas del diario';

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
    return 'De las notas entre $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'El simulador de libertad usa tus datos reales de patrimonio neto y ahorro. Agrega tus activos y ahorros mensuales en Finanzas para ver aquí cuándo alcanzarías la libertad financiera.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Aún no hay hitos. Edita este proyecto para agregar tus metas.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Aún no hay recursos. Agrega presupuesto, tiempo u otros recursos para este proyecto.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Fecha límite: $date';
  }

  @override
  String get alignSuggestPushTask => 'Avanza una tarea crítica.';

  @override
  String get alignSuggestFixPhysical => 'Ajusta tu rutina física.';

  @override
  String get alignSuggestControlSpending => 'Controla tus gastos.';

  @override
  String get alignSuggestLogGoals =>
      'Registra algo para tus metas a largo plazo.';

  @override
  String get alignSuggestImproveSleep => 'Mejora la calidad de tu sueño.';

  @override
  String get alignSuggestSolidDiscipline => 'Buena disciplina hoy.';

  @override
  String get alignSuggestStartLogging =>
      'Registra algo hoy: tu puntuación parte de lo que realmente registras.';

  @override
  String get alignNoDataYet => 'aún no hay datos';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1: fuera de rumbo · 10: totalmente alineado · hoy $score';
  }

  @override
  String get profileChronicDiabetes => 'Diabetes';

  @override
  String get profileChronicHypertension => 'Hipertensión';

  @override
  String get profileChronicAsthma => 'Asma';

  @override
  String get profileChronicHeart => 'Enfermedad cardíaca';

  @override
  String get profileChronicThyroid => 'Tiroides';

  @override
  String get profileChronicOther => 'Otra';

  @override
  String get profileFieldSelectPlaceholder => 'Seleccionar...';

  @override
  String get backupTitle => 'Copia de seguridad y restauración';

  @override
  String get backupLoadingTitle => 'Cargando';

  @override
  String get backupLoadingMessage => 'Preparando herramientas de respaldo...';

  @override
  String get backupToolsUnavailable =>
      'Herramientas de respaldo no disponibles';

  @override
  String get backupSectionBackup => 'Copia de seguridad';

  @override
  String get backupPartialScopeNotice =>
      'Solo incluye categorías, entradas y planes de medición, entradas del diario y registros de eliminación. No incluye las bases de datos de los módulos ni otros datos de la app. No es una copia de seguridad completa de LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'El archivo JSON exportado no está cifrado. Se guarda dentro de LifeOS en este dispositivo; esta pantalla no comparte archivos ni los transfiere a iCloud o Google Drive. Desinstalar la app o perder el dispositivo puede eliminar esta copia.';

  @override
  String get backupExportToFile => 'Exportar copia de seguridad a archivo';

  @override
  String backupExportedTo(String path) {
    return 'Exportado a $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Última exportación: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Exportado el: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Restaurar';

  @override
  String get backupRestoreMode => 'Modo de restauración';

  @override
  String get backupModeReplace => 'Reemplazar';

  @override
  String get backupFilePickerUnsupported =>
      'La selección de archivos aún no es compatible';

  @override
  String get backupChooseFile => 'Elegir archivo de respaldo';

  @override
  String get backupPasteFilePath => 'Pegar ruta del archivo';

  @override
  String get backupLoadPreview => 'Cargar vista previa';

  @override
  String get backupReplaceWarning =>
      'Reemplazar sobrescribirá los datos locales.';

  @override
  String get backupRestoreButton => 'Restaurar copia de seguridad';

  @override
  String get backupPreviewTitle => 'Vista previa';

  @override
  String backupPreviewSchema(String version) {
    return 'Esquema: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Exportado el: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Categorías: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Entradas: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Planes: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Entradas del diario: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Elementos inválidos omitidos: $count';
  }

  @override
  String get backupRestoreDialogTitle => '¿Restaurar copia de seguridad?';

  @override
  String get backupRestoreDialogBody =>
      'Esto reemplazará los datos locales. Asegúrate de tener una copia de seguridad segura.';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreConfirm => 'Restaurar';

  @override
  String get backupRestoreCompleted => 'Restauración completada';

  @override
  String get privacyTitle => 'Privacidad y datos';

  @override
  String get privacyYourDataTitle => 'Tus datos';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS guarda tus datos principalmente en tu dispositivo.';

  @override
  String get privacyYourDataBody2 =>
      'Las entradas, categorías, planes y notas se guardan localmente en el almacenamiento de la app.';

  @override
  String get privacyYourDataBody3 =>
      'La sincronización opcional, la IA en línea, las fuentes externas y los reportes de fallos pueden enviar datos a sus proveedores según sus propias opciones o autorizaciones.';

  @override
  String get privacySyncTitle => 'Sincronización (opcional)';

  @override
  String get privacySyncBody1 =>
      'Si activas la sincronización en la nube con una cuenta iniciada, las mediciones y entradas compatibles se copian a esa cuenta.';

  @override
  String get privacySyncBody2 =>
      'La sincronización no es una copia de seguridad completa. Las actualizaciones o eliminaciones pueden reemplazar registros entre dispositivos.';

  @override
  String get privacySyncBody3 =>
      'Puedes usar LifeOS sin activar la sincronización.';

  @override
  String get privacyBackupTitle => 'Copia de seguridad y exportación';

  @override
  String get privacyBackupBody1 =>
      'Las herramientas de respaldo exportan los datos compatibles que se muestran en la pantalla de respaldo.';

  @override
  String get privacyBackupBody2 =>
      'La pantalla de respaldo muestra su alcance y la ubicación del archivo guardado. Los archivos exportados son independientes de la sincronización en la nube.';

  @override
  String get privacyBackupBody3 =>
      'Los archivos exportados pueden contener información sensible.';

  @override
  String get privacyLogsTitle => 'Registros y diagnóstico';

  @override
  String get privacyLogsBody1 =>
      'LifeOS conserva registros técnicos en tu dispositivo para ayudar a diagnosticar problemas.';

  @override
  String get privacyLogsBody2 =>
      'El detalle de los registros locales y el envío de reportes de fallos son opciones independientes.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Registros de diagnóstico';

  @override
  String get privacyVerbosityQuiet => 'Reducidos';

  @override
  String get privacyVerbosityNormal => 'Normal';

  @override
  String get privacyVerbosityVerbose => 'Detallados';

  @override
  String get privacyVerbosityHelp =>
      'Los registros reducidos solo incluyen advertencias y errores. Los detallados agregan información para soporte.';

  @override
  String get privacyCrashReportsTitle => 'Reportes de fallos';

  @override
  String get privacyCrashReportsBody =>
      'Los reportes de fallos están desactivados hasta que los habilites expresamente. Los campos de usuario y correo se eliminan antes del envío; puede permanecer contexto técnico del error. Puedes volver a desactivarlos.';

  @override
  String get privacyCrashReportsToggle =>
      'Enviar reportes opcionales de fallos';

  @override
  String get privacyControlTitle => 'Tu control';

  @override
  String get privacyControlBody1 => 'Elimina o archiva datos cuando quieras';

  @override
  String get privacyControlBody2 => 'Exporta o restaura tus datos';

  @override
  String get privacyControlBody3 => 'Desactiva la sincronización';

  @override
  String get privacyControlBody4 => 'Borra los registros';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get privacyPolicyButton => 'Ver política de privacidad';

  @override
  String get healthConnectAppleHealthDescription =>
      'Conecta Apple Health para sincronizar datos automáticamente';

  @override
  String get healthConnectHealthConnectDescription =>
      'Conecta Google Health Connect para sincronizar datos automáticamente';

  @override
  String healthConnectLastSync(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Permisos de datos';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Permiso denegado para $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Resolución de conflictos de datos';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Cuando existen datos manuales y automáticos para una misma métrica:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferir automáticos (predeterminado)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Usa datos del dispositivo de seguimiento/API. Conserva los registros manuales como referencia.';

  @override
  String get healthConnectPreferManualLabel => 'Preferir manuales';

  @override
  String get healthConnectPreferManualDescription =>
      'Los registros manuales tienen prioridad sobre los automáticos cuando existen ambos.';

  @override
  String get healthConnectMetricSteps => 'Pasos';

  @override
  String get healthConnectMetricWorkouts => 'Entrenamientos';

  @override
  String get healthConnectMetricActiveMinutes => 'Minutos activos';

  @override
  String get healthConnectMetricSleepDuration => 'Duración del sueño';

  @override
  String get healthConnectMetricSleepStages => 'Etapas del sueño';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'Frecuencia cardíaca en reposo';

  @override
  String get healthConnectMetricHrv => 'VFC (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Presión arterial';

  @override
  String get quickAddTitle => 'Ingreso rápido';

  @override
  String quickAddDateLabel(String date) {
    return 'Fecha: $date';
  }

  @override
  String get quickAddEmptyTitle => 'No hay categorías fijadas';

  @override
  String get quickAddEmptyMessage =>
      'Fija categorías para usar el ingreso rápido.';

  @override
  String get quickAddAddAllFilled => 'Agregar todos los campos completados';

  @override
  String get quickAddNothingToAdd => 'No hay nada que agregar';

  @override
  String quickAddAddedEntries(int count) {
    return 'Se agregaron $count entradas';
  }

  @override
  String get quickAddInvalidNumber => 'Número inválido';

  @override
  String get quickAddNoteTooltip => 'Nota';

  @override
  String get quickAddDone => 'Listo';

  @override
  String get quickAddTextLabel => 'Texto';

  @override
  String get quickAddValueLabel => 'Valor';

  @override
  String get quickAddNoteLabel => 'Nota';

  @override
  String quickAddAddedSingle(String title) {
    return 'Agregado: $title';
  }

  @override
  String get quickAddAddButton => 'Agregar';

  @override
  String get quickAddUndo => 'DESHACER';

  @override
  String get quickAddUndone => 'Se deshizo';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Al registrar más estudio, tu mentor comenzará a ofrecer sugerencias personales basadas en estos datos.';

  @override
  String get healthScoreEmptyMessage =>
      'Tu puntuación de preparación se calcula con tus datos reales de salud. Conecta Apple Health o registra sueño, actividad o VFC para verla aquí.';

  @override
  String get healthScoreEmptyCta => 'Conectar datos de salud';

  @override
  String get financeDeleteConfirmTitle => '¿Eliminar?';

  @override
  String get financeDeleteConfirmBody =>
      '¿Seguro que quieres eliminar este elemento? No se puede deshacer.';

  @override
  String get financeDeleteCancel => 'Cancelar';

  @override
  String get financeDeleteConfirm => 'Eliminar';

  @override
  String get healthStressHistoryEmpty => 'Aún no hay registros de estrés';

  @override
  String get healthTrainingEmpty =>
      'Aún no hay programas de entrenamiento. Agrega el primero para empezar.';

  @override
  String get healthTrainingNewProgram => 'Nuevo programa';

  @override
  String get healthTrainingEditProgram => 'Editar programa';

  @override
  String get healthTrainingProgramName => 'Nombre del programa';

  @override
  String get healthTrainingTypeStrength => 'Fuerza';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Estiramiento';

  @override
  String get healthTrainingTypeSport => 'Deporte';

  @override
  String get healthTrainingWeeklyFrequency => 'Frecuencia semanal';

  @override
  String get healthTrainingDurationMin => 'Duración (min)';

  @override
  String get healthTrainingIntensityLow => 'Bajo';

  @override
  String get healthTrainingIntensityModerate => 'Moderado';

  @override
  String get healthTrainingIntensityHigh => 'Alto';

  @override
  String get healthTrainingNotes => 'Notas';

  @override
  String get healthTrainingActive => 'Activo';

  @override
  String get healthTrainingCancel => 'Cancelar';

  @override
  String get healthTrainingSave => 'Guardar';

  @override
  String get healthTrainingUnnamed => 'Sin nombre';

  @override
  String get healthTrainingPerWeekShort => 'veces/semana';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Aún no hay planes de alimentación. Agrega el primero para empezar.';

  @override
  String get healthNutritionAddPlan => 'Agregar plan';

  @override
  String get healthNutritionNewPlan => 'Nuevo plan';

  @override
  String get healthNutritionEditPlan => 'Editar plan';

  @override
  String get healthNutritionPlanName => 'Nombre del plan';

  @override
  String get healthNutritionTypeDaily => 'Diaria';

  @override
  String get healthNutritionTypeWeekly => 'Semanal';

  @override
  String get healthNutritionTargetCalories => 'Calorías objetivo';

  @override
  String get healthNutritionProteinG => 'Proteínas (g)';

  @override
  String get healthNutritionCarbsG => 'Carbohidratos (g)';

  @override
  String get healthNutritionFatsG => 'Grasas (g)';

  @override
  String get healthNutritionMealsPerDay => 'Comidas al día';

  @override
  String healthNutritionMealsCount(int count) {
    return '$count comidas';
  }

  @override
  String get healthNutritionNotes => 'Notas';

  @override
  String get healthNutritionActive => 'Activo';

  @override
  String get healthNutritionCancel => 'Cancelar';

  @override
  String get healthNutritionSave => 'Guardar';

  @override
  String get healthNutritionUnnamed => 'Sin nombre';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Aún no hay medicamentos ni suplementos. Agrega el primero para empezar.';

  @override
  String get healthMedsAddItem => 'Agregar medicamento / suplemento';

  @override
  String get healthMedsNewItem => 'Nuevo elemento';

  @override
  String get healthMedsEditItem => 'Editar elemento';

  @override
  String get healthMedsName => 'Nombre';

  @override
  String get healthMedsTypeMedication => 'Medicación';

  @override
  String get healthMedsTypeSupplement => 'Suplemento';

  @override
  String get healthMedsDose => 'Dosis';

  @override
  String get healthMedsFrequencyDaily => 'Diaria';

  @override
  String get healthMedsFrequencyWeekly => 'Semanal';

  @override
  String get healthMedsNotes => 'Notas';

  @override
  String get healthMedsActive => 'Activo';

  @override
  String get healthMedsCancel => 'Cancelar';

  @override
  String get healthMedsSave => 'Guardar';

  @override
  String get healthMedsUnnamed => 'Sin nombre';

  @override
  String get healthRoutineEmpty =>
      'Aún no hay rutinas. Agrega la primera para empezar.';

  @override
  String get healthRoutineAddRoutine => 'Agregar rutina';

  @override
  String get healthRoutineNewRoutine => 'Nueva rutina';

  @override
  String get healthRoutineEditRoutine => 'Editar rutina';

  @override
  String get healthRoutineName => 'Nombre de la rutina';

  @override
  String get healthRoutineTypeDaily => 'Diaria';

  @override
  String get healthRoutineTypeWeekly => 'Semanal';

  @override
  String get healthRoutineCategoryHealth => 'Salud';

  @override
  String get healthRoutineCategoryMindset => 'Mentalidad';

  @override
  String get healthRoutineCategoryMobility => 'Movilidad';

  @override
  String get healthRoutineCategoryRecovery => 'Recuperación';

  @override
  String get healthRoutineNotes => 'Notas';

  @override
  String get healthRoutineReminder => 'Recordatorio';

  @override
  String get healthRoutineActive => 'Activo';

  @override
  String get healthRoutineCancel => 'Cancelar';

  @override
  String get healthRoutineSave => 'Guardar';

  @override
  String get healthRoutineUnnamed => 'Sin nombre';

  @override
  String get healthRecoveryScreenTitle => 'Centro de recuperación';

  @override
  String get healthRecoveryLogTooltip => 'Registrar datos de sueño';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Puntuación de sueño basada en recomendaciones de AASM. La VFC y la FC en reposo usan tendencias de tu nivel base personal, no umbrales universales.';

  @override
  String get healthRecoveryEmpty =>
      'Aún no hay datos de recuperación. Registra sueño, VFC o frecuencia cardíaca para ver tus análisis de recuperación.';

  @override
  String get healthRecoveryEmptyCta => 'Registrar datos de sueño';

  @override
  String get healthRecoverySleepError => 'Error al cargar los datos de sueño';

  @override
  String get healthRecoverySleepDurationTitle => 'Duración del sueño';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Promedio de 7 días: ${hours}h';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Cumple con AASM';

  @override
  String get healthRecoveryBelowAasm => 'Por debajo de AASM (7h+)';

  @override
  String get healthRecoverySleepDebtTitle => 'Deuda de sueño (7 días)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '$hours horas por debajo del objetivo de AASM';
  }

  @override
  String get healthRecoveryHrvTitle => 'Nivel base de VFC (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Nivel base personal de 21 días. No se aplican umbrales universales.';

  @override
  String get healthRecoveryRhrTitle =>
      'Nivel base de frecuencia cardíaca en reposo';

  @override
  String get healthRecoveryRhrNote =>
      'Una FC en reposo superior a tu nivel base personal puede indicar recuperación incompleta.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'lpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Actual: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Nivel base: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Puntuación de preparación';

  @override
  String get healthStressScreenTitle => 'Estrés y mente';

  @override
  String get healthStressLogTooltip => 'Registrar datos de estrés';

  @override
  String get healthStressPss10Title =>
      'Cuestionario PSS-10 de estrés percibido';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Última puntuación: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Completada: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'El PSS-10 mide el estrés percibido que la persona reporta. No proporciona un diagnóstico ni puntos de corte para las puntuaciones.';

  @override
  String get healthStressDailyLogTitle => 'Registro diario de estrés';

  @override
  String healthStressDailySummary(int count, String average) {
    return 'Esta semana: $count registros, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Registro diario rápido (0-10). Se usa cuando PSS-10 no está disponible.';

  @override
  String get healthStressLogToday => 'Registrar el estrés de hoy';

  @override
  String get healthStressBreathworkTitle => 'Respiración y meditación';

  @override
  String healthStressBreathworkSessions(int count) {
    return '$count sesiones esta semana';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modificador conductual: agrega hasta +5 a la puntuación de estrés (límite)';

  @override
  String get healthStressMoodTitle => 'Ánimo y cognición';

  @override
  String get healthStressMoodEmpty =>
      'No hay registros de ánimo en este período. Registra tu ánimo desde Hoy.';

  @override
  String get healthStressMoodSummaryTitle => 'Resumen del ánimo';

  @override
  String healthStressMoodCount(int count) {
    return '$count registros de ánimo en este período';
  }

  @override
  String get healthStressCorrelationTitle => 'Análisis de correlaciones';

  @override
  String get healthStressCorrelationEmpty =>
      'Las correlaciones entre estrés, sueño y VFC aparecerán aquí cuando haya datos suficientes.';

  @override
  String get healthStressCorrelationNote =>
      'La correlación no implica causalidad. Son únicamente patrones de observación.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Esta puntuación refleja tu estrés percibido durante el último mes. No es un diagnóstico clínico. Si sufres un estrés importante, considera hablar con un profesional de la salud.';

  @override
  String get healthPss10Reference =>
      'Referencia: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nunca';

  @override
  String get healthPss10OptionAlmostNever => 'Casi nunca';

  @override
  String get healthPss10OptionSometimes => 'A veces';

  @override
  String get healthPss10OptionFairlyOften => 'Con bastante frecuencia';

  @override
  String get healthPss10OptionVeryOften => 'Muy a menudo';

  @override
  String get healthPss10Question1 =>
      'En el último mes, ¿con qué frecuencia te has sentido molesto por algo que ocurrió inesperadamente?';

  @override
  String get healthPss10Question2 =>
      'En el último mes, ¿con qué frecuencia has sentido que no podías controlar las cosas importantes de tu vida?';

  @override
  String get healthPss10Question3 =>
      'En el último mes, ¿con qué frecuencia te has sentido nervioso y estresado?';

  @override
  String get healthPss10Question4 =>
      'En el último mes, ¿con qué frecuencia has confiado en tu capacidad para manejar tus problemas personales?';

  @override
  String get healthPss10Question5 =>
      'En el último mes, ¿con qué frecuencia has sentido que las cosas iban como querías?';

  @override
  String get healthPss10Question6 =>
      'En el último mes, ¿con qué frecuencia has sentido que no podías afrontar todo lo que tenías que hacer?';

  @override
  String get healthPss10Question7 =>
      'En el último mes, ¿con qué frecuencia has podido controlar las molestias de tu vida?';

  @override
  String get healthPss10Question8 =>
      'En el último mes, ¿con qué frecuencia has sentido que tenías las cosas bajo control?';

  @override
  String get healthPss10Question9 =>
      'En el último mes, ¿con qué frecuencia te has enojado por cosas que estaban fuera de tu control?';

  @override
  String get healthPss10Question10 =>
      'En el último mes, ¿con qué frecuencia has sentido que las dificultades se acumulaban tanto que no podías superarlas?';

  @override
  String get healthTimelinePreventiveTitle => 'Pruebas preventivas';

  @override
  String get healthTimelineDueOverdue => 'Pendientes / Vencidas';

  @override
  String get healthTimelineUpcoming => 'Próximas';

  @override
  String get healthTimelineHistory => 'Historial';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Recordatorios generales de cuidado de la salud. Consulta a tu profesional de la salud para recibir recomendaciones personalizadas.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Matriz de correlaciones';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'El análisis necesita al menos unas semanas de datos';

  @override
  String get healthAnalyticsPerformanceTitle => 'Análisis de rendimiento';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'No se detectaron problemas de rendimiento';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Detección de deficiencias';

  @override
  String get healthAnalyticsNoDeficiencies => 'No se detectaron deficiencias';

  @override
  String get healthAnalyticsInjuryTitle => 'Predicción de lesiones';

  @override
  String get healthAnalyticsLoadError => 'No se pudieron cargar los datos';

  @override
  String get healthFitnessLoadError => 'No se pudieron cargar los datos';

  @override
  String get educationAnalyticsEmpty =>
      'Aún no hay actividad de estudio. Tus análisis aparecerán aquí cuando agregues materias y registres sesiones.';

  @override
  String get educationAnalyticsNoSubjects =>
      'No hay estudio registrado en este rango.';

  @override
  String get educationAnalyticsError => 'No se pudieron cargar los análisis.';

  @override
  String get educationAnalyticsUnitHours => 'h';

  @override
  String get educationAnalyticsUnitDays => 'días';

  @override
  String get trackersTitle => 'Mediciones';

  @override
  String get trackersAddTooltip => 'Agregar medición';

  @override
  String get trackersSegmentActive => 'Activo';

  @override
  String get trackersSegmentArchived => 'Archivados';

  @override
  String get trackersEmptyActive => 'Aún no hay mediciones.';

  @override
  String get trackersEmptyArchived => 'No hay mediciones archivadas.';

  @override
  String get trackersMenuEdit => 'Editar';

  @override
  String get trackersMenuPin => 'Fijar';

  @override
  String get trackersMenuUnpin => 'Desfijar';

  @override
  String get trackersMenuMoveUp => 'Subir elemento fijado';

  @override
  String get trackersMenuMoveDown => 'Bajar elemento fijado';

  @override
  String get trackersMenuArchive => 'Archivo';

  @override
  String get trackersMenuUnarchive => 'Desarchivar';

  @override
  String get trackersMaxPinned => 'Máximo 6 elementos fijados';

  @override
  String get trackersInvalidTarget => 'Valor objetivo inválido';

  @override
  String get trackersSheetNewTitle => 'Nueva medición';

  @override
  String get trackersSheetEditTitle => 'Editar medición';

  @override
  String get trackersFieldTitle => 'Título';

  @override
  String get trackersFieldValueType => 'Tipo de valor';

  @override
  String get trackersFieldUnit => 'Unidad (opcional)';

  @override
  String get trackersFieldEnableTarget => 'Activar objetivo';

  @override
  String get trackersFieldTargetValue => 'Valor objetivo';

  @override
  String get trackersFieldTargetDirection => 'Dirección del objetivo';

  @override
  String get trackersFieldAggregation => 'Agregación';

  @override
  String get trackersFieldScaleMin => 'Mínimo de escala';

  @override
  String get trackersFieldScaleMax => 'Máximo de escala';

  @override
  String get trackersFieldIcon => 'Ícono';

  @override
  String get trackersFieldColor => 'Color';

  @override
  String get trackersDirectionAtLeast => 'Al menos';

  @override
  String get trackersDirectionAtMost => 'Como máximo';

  @override
  String get trackersDirectionExact => 'Exacto';

  @override
  String get trackersAggregationSum => 'Suma';

  @override
  String get trackersAggregationAverage => 'Promedio';

  @override
  String get trackersAggregationLast => 'Último';

  @override
  String get trackersButtonCancel => 'Cancelar';

  @override
  String get trackersButtonSave => 'Guardar';

  @override
  String get trackersTypeBoolean => 'Booleana';

  @override
  String get trackersTypeText => 'Texto';

  @override
  String get trackersTypeScale => 'Escala';

  @override
  String get trackersTypeNumeric => 'Numérica';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get trackersIconFitness => 'Condición física';

  @override
  String get trackersIconFood => 'Comida';

  @override
  String get trackersIconMoney => 'Dinero';

  @override
  String get trackersIconRead => 'Leer';

  @override
  String get trackersIconMood => 'Ánimo';

  @override
  String get trackersIconWater => 'Agua';

  @override
  String get trackersIconSleep => 'Sueño';

  @override
  String get trackersIconCheck => 'Marcar';

  @override
  String get trackersIconStar => 'Estrella';

  @override
  String get trackersColorDefault => 'Predeterminado';

  @override
  String get trackersColorBlue => 'Azul';

  @override
  String get trackersColorGreen => 'Verde';

  @override
  String get trackersColorOrange => 'Naranja';

  @override
  String get trackersColorPurple => 'Morado';

  @override
  String get trackersColorPink => 'Rosa';

  @override
  String get trackersColorRed => 'Rojo';

  @override
  String get trackersColorTeal => 'Verde azulado';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Entradas eliminadas';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'No hay entradas eliminadas para restaurar.';

  @override
  String get trackerDetailRestoreEntry => 'Restaurar';

  @override
  String get trackerDetailRestoreExplanation =>
      'Restaurar vuelve a agregar el mismo valor, fecha y nota a esta medición.';

  @override
  String get trackerDetailTitle => 'Medición';

  @override
  String get trackerDetailNotFound => 'No se encontró la medición';

  @override
  String get trackerDetailAddEntryTooltip => 'Agregar registro';

  @override
  String get trackerDetailEmptyEntries => 'Aún no hay entradas.';

  @override
  String get trackerDetailMenuEdit => 'Editar';

  @override
  String get trackerDetailMenuDelete => 'Eliminar';

  @override
  String get trackerDetailDeleteDialogTitle => '¿Eliminar entrada?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'Esto quitará la entrada de tu medición.';

  @override
  String get trackerDetailButtonCancel => 'Cancelar';

  @override
  String get trackerDetailButtonDelete => 'Eliminar';

  @override
  String get trackerDetailButtonSave => 'Guardar';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Nueva entrada';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Editar entrada';

  @override
  String get trackerDetailPickDate => 'Elegir fecha';

  @override
  String get trackerDetailPickTime => 'Elegir hora';

  @override
  String get trackerDetailEntryDone => 'Listo';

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
  String get trackerDetailValueDone => 'Listo';

  @override
  String get trackerDetailValueNotDone => 'Sin hacer';

  @override
  String get trackerDetailValueText => 'Texto';

  @override
  String get trackerDetailTypeBoolean => 'Booleana';

  @override
  String get trackerDetailTypeText => 'Texto';

  @override
  String get trackerDetailTypeScale => 'Escala';

  @override
  String get trackerDetailTypeNumeric => 'Numérica';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Numérico ($unit)';
  }

  @override
  String get archiveTitle => 'Centro de archivo';

  @override
  String get archiveActionCancel => 'Cancelar';

  @override
  String get archiveActionSelect => 'Seleccionar';

  @override
  String get archiveSearchLabel => 'Buscar categorías archivadas';

  @override
  String get archiveEmptyTitle => 'No hay categorías archivadas';

  @override
  String get archiveEmptyMessage =>
      'Las categorías archivadas aparecerán aquí.';

  @override
  String archiveArchivedOn(String date) {
    return 'Archivada el $date';
  }

  @override
  String get archiveMenuUnarchive => 'Desarchivar';

  @override
  String get archiveMenuDeletePermanently => 'Eliminar permanentemente';

  @override
  String archiveSelectedCount(int count) {
    return 'Seleccionadas: $count';
  }

  @override
  String get archiveBulkDelete => 'Eliminar';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Desarchivar ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '¿Desarchivar “$title”?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      '¿Desarchivar las categorías seleccionadas?';

  @override
  String get archiveDialogCancel => 'Cancelar';

  @override
  String get archiveDialogUnarchive => 'Desarchivar';

  @override
  String get archiveDialogDeletePermanently => 'Eliminar permanentemente';

  @override
  String archiveDeleteOneTitle(String title) {
    return '¿Eliminar “$title” permanentemente?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Esta acción no se puede deshacer. Se eliminarán esta medición, sus entradas y sus planes. La eliminación en la nube requiere conexión y quedará pendiente hasta que se confirme.';

  @override
  String archiveDeleteManyTitle(int count) {
    return '¿Eliminar $count categorías permanentemente?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Esta acción no se puede deshacer. Se eliminarán estas mediciones, sus entradas y sus planes. La eliminación en la nube requiere conexión y quedará pendiente hasta que se confirme.';

  @override
  String get archiveRemotePending =>
      'La eliminación en la nube aún no está confirmada. Conéctate a internet y reinténtalo.';

  @override
  String get archiveDeletedLocally =>
      'Eliminado de este dispositivo. La eliminación en la nube está pendiente.';

  @override
  String get archiveRemoteConfirmed => 'Eliminación en la nube confirmada.';

  @override
  String get archiveSelectionChanged =>
      'El archivo cambió. Revisa tu selección e inténtalo de nuevo.';

  @override
  String get archiveSnackRestored => 'Restaurado';

  @override
  String get archiveSnackDeleted => 'Eliminado permanentemente';

  @override
  String archiveSnackDeletedMany(int count) {
    return '$count categorías eliminadas permanentemente';
  }

  @override
  String get archiveDateToday => 'hoy';

  @override
  String get archiveDateYesterday => 'ayer';

  @override
  String archiveDateDaysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'el $month/$day/$year';
  }

  @override
  String get exportTitle => 'Exportar';

  @override
  String get exportSectionFormat => 'Formato';

  @override
  String get exportSectionCategory => 'Categoría';

  @override
  String get exportSectionDateRange => 'Rango de fechas';

  @override
  String get exportSectionPreview => 'Vista previa';

  @override
  String get exportAllCategories => 'Todas las categorías';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (archivada)';
  }

  @override
  String get exportFieldCategory => 'Categoría';

  @override
  String get exportIncludeArchived => 'Incluir categorías archivadas';

  @override
  String get exportRangeCustom => 'Personalizada';

  @override
  String exportPreviewWillExport(int count) {
    return 'Se exportarán $count entradas';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Elementos inválidos omitidos: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Rango: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Categoría: $label';
  }

  @override
  String get exportButtonExport => 'Exportar a archivo';

  @override
  String get exportButtonExporting => 'Exportando...';

  @override
  String get exportLastPathTitle => 'Ruta de la última exportación';

  @override
  String get exportCopyPath => 'Copiar ruta';

  @override
  String get exportSnackPathCopied => 'Ruta copiada';

  @override
  String get exportErrorTitle => 'Falló la exportación';

  @override
  String get exportSnackFailed => 'Falló la exportación';

  @override
  String get exportSnackDone => 'Exportado';

  @override
  String get searchTitle => 'Buscar';

  @override
  String searchTabEntries(int count) {
    return 'Entradas ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Categorías ($count)';
  }

  @override
  String get searchLoadingTitle => 'Cargando';

  @override
  String get searchLoadingMessage => 'Preparando búsqueda…';

  @override
  String get searchTypeToSearchTitle => 'Escribe para buscar';

  @override
  String get searchEntriesHint => 'Busca entradas por nota, valor o categoría.';

  @override
  String get searchCategoriesHint => 'Busca categorías por título.';

  @override
  String get searchNoResultsTitle => 'Sin resultados';

  @override
  String get searchNoResultsMessage => 'Prueba otra búsqueda.';

  @override
  String searchShowingLatest(int count) {
    return 'Se muestran las $count más recientes (afina la búsqueda para ver más)';
  }

  @override
  String get searchFieldLabel => 'Buscar';

  @override
  String get searchFilterAll => 'Todo';

  @override
  String get searchFilterCustom => 'Personalizada';

  @override
  String get searchIncludeArchived => 'Incluir archivadas';

  @override
  String get searchFieldCategory => 'Categoría';

  @override
  String get searchAllCategories => 'Todas las categorías';

  @override
  String get searchCategoryArchived => 'Archivados';

  @override
  String get searchCategoryActive => 'Activo';

  @override
  String get searchErrorTitle => 'No se pudo cargar la búsqueda';

  @override
  String get healthLogsTitle => 'Registros de estado';

  @override
  String get healthLogsLoadingTitle => 'Cargando registros';

  @override
  String get healthLogsLoadingMessage =>
      'Obteniendo registros recientes de estado...';

  @override
  String get healthLogsErrorTitle => 'No se pudieron cargar los registros';

  @override
  String get healthLogsRetry => 'Reintentar';

  @override
  String get healthLogsFilterAll => 'Todo';

  @override
  String get healthLogsFilterError => 'Error';

  @override
  String get healthLogsFilterWarn => 'Advertencia';

  @override
  String get healthLogsFilterInfo => 'Información';

  @override
  String get healthLogsCopy => 'Copiar';

  @override
  String get healthLogsExport => 'Exportar';

  @override
  String get healthLogsClear => 'Borrar';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Se muestran los $count más recientes';
  }

  @override
  String get healthLogsEmptyTitle => 'Aún no hay registros';

  @override
  String get healthLogsEmptyMessage =>
      'Los registros de estado aparecerán aquí.';

  @override
  String get healthLogsEmptyFilterTitle => 'No hay registros con este filtro';

  @override
  String get healthLogsEmptyFilterMessage => 'Prueba otro filtro.';

  @override
  String get healthLogsSnackCopied => 'Copiado';

  @override
  String get healthLogsExportUnsupported =>
      'La exportación aún no es compatible';

  @override
  String healthLogsExportedTo(String path) {
    return 'Exportado a $path';
  }

  @override
  String get healthLogsExportFailed => 'Falló la exportación';

  @override
  String get healthLogsClearDialogTitle =>
      '¿Borrar todos los registros de estado?';

  @override
  String get healthLogsClearDialogBody =>
      'Esto eliminará permanentemente todos los registros.';

  @override
  String get healthLogsDialogCancel => 'Cancelar';

  @override
  String get healthLogsDialogClear => 'Borrar';

  @override
  String get healthLogsSnackCleared => 'Registros borrados';

  @override
  String get calendarTitle => 'Archivo';

  @override
  String get calendarEmptyDay => 'No hay entradas para este día.';

  @override
  String get calendarUnknownLabel => 'Desconocido';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Mensual • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Anterior';

  @override
  String get monthlyNextTooltip => 'Siguiente';

  @override
  String monthlyBestStreak(int count) {
    return 'Mejor racha: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Lun';

  @override
  String get monthlyWeekdayTue => 'Mar';

  @override
  String get monthlyWeekdayWed => 'Mié';

  @override
  String get monthlyWeekdayThu => 'Jue';

  @override
  String get monthlyWeekdayFri => 'Vie';

  @override
  String get monthlyWeekdaySat => 'Sáb';

  @override
  String get monthlyWeekdaySun => 'Dom';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Completadas: $done/$total';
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
    return '$days días / semana';
  }

  @override
  String get templatesMetaFastCycle => 'Ciclo rápido';

  @override
  String get templatesMetaSustainable => 'Sostenible';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g de carbohidratos';

  @override
  String get templatesMetaMinuteRange => '45-60 min';

  @override
  String get templatesMetaDaily => 'Diaria';

  @override
  String get templatesDomainBloodwork => 'Sangre';

  @override
  String get templatesDomainBreathing => 'Respiración';

  @override
  String get templatesDomainRoutine => 'Rutina';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Entrenamiento';

  @override
  String get templatesDomainSleep => 'Sueño';

  @override
  String get templatesBreathingBoxTitle => 'Respiración cuadrada';

  @override
  String get templatesBreathingBoxTagline => 'Equilibrio y concentración';

  @override
  String get templatesBreathing478Title => 'Técnica 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Calma antes de dormir';

  @override
  String get templatesBreathingCoherentTitle => 'Respiración coherente';

  @override
  String get templatesBreathingCoherentTagline =>
      'Variabilidad de la frecuencia cardíaca';

  @override
  String get templatesBreathingTriangleTitle => 'Respiración triangular';

  @override
  String get templatesBreathingTriangleTagline => 'Un comienzo sencillo';

  @override
  String get templatesBreathingExtendedTitle => 'Exhalación prolongada';

  @override
  String get templatesBreathingExtendedTagline => 'Activación parasimpática';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energía y resiliencia';

  @override
  String get templatesRoutineMorningTitle => 'Rutina matutina';

  @override
  String get templatesRoutineMorningTagline => 'Comienzo de un día ideal';

  @override
  String get templatesRoutineEveningTitle => 'Rutina nocturna';

  @override
  String get templatesRoutineEveningTagline => 'Descansa y prepárate';

  @override
  String get templatesRoutineDeepWorkTitle => 'Bloque de trabajo profundo';

  @override
  String get templatesRoutineDeepWorkTagline =>
      'Sesión de concentración de 90 min';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta mediterránea';

  @override
  String get templatesDietMediterraneanTagline => 'Equilibrio a largo plazo';

  @override
  String get templatesDietLowCarbTitle => 'Baja en carbohidratos';

  @override
  String get templatesDietLowCarbTagline => 'Control de glucosa en sangre';

  @override
  String get templatesDietFasting168Title => 'Ayuno intermitente 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Flexibilidad metabólica';

  @override
  String get templatesWorkoutPplTitle => 'Empuje / Tracción / Piernas';

  @override
  String get templatesWorkoutPplTagline => 'Hipertrofia clásica';

  @override
  String get templatesWorkoutFullBodyTitle => 'Cuerpo completo';

  @override
  String get templatesWorkoutFullBodyTagline => 'Nivel principiante';

  @override
  String get templatesWorkoutZone2Title => 'Cardio en zona 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Capacidad mitocondrial';

  @override
  String get templatesSleepHygieneTitle => 'Protocolo de higiene del sueño';

  @override
  String get templatesSleepHygieneTagline => 'Reajuste circadiano';

  @override
  String get templatesSleepBlueLightTitle => 'Reducción de luz azul';

  @override
  String get templatesSleepBlueLightTagline => 'Protección de la melatonina';

  @override
  String get todayMoodTrendEmpty =>
      'Aún no hay registros de ánimo. Empieza registrando el de hoy.';

  @override
  String get todayMoodSaveError => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get todayMoodEmotionHappy => 'Feliz';

  @override
  String get todayMoodEmotionPeaceful => 'En paz';

  @override
  String get todayMoodEmotionMotivated => 'Motivado';

  @override
  String get todayMoodEmotionWorried => 'Preocupado';

  @override
  String get todayMoodEmotionStressed => 'Estresado';

  @override
  String get todayMoodEmotionTired => 'Cansado';

  @override
  String get todayMoodEmotionSad => 'Triste';

  @override
  String get todayMoodEmotionAngry => 'Enojado';

  @override
  String get todayMoodEmotionFocused => 'Concentrado';

  @override
  String get todayMoodEmotionJoyful => 'Alegre';

  @override
  String get todayMoodEmotionGrateful => 'Agradecido';

  @override
  String get todayMoodEmotionAnxious => 'Ansioso';

  @override
  String get todayMoodTriggerWork => 'Trabajo';

  @override
  String get todayMoodTriggerFamily => 'Familia';

  @override
  String get todayMoodTriggerHealth => 'Salud';

  @override
  String get todayMoodTriggerMoney => 'Dinero';

  @override
  String get todayMoodTriggerRelationship => 'Relación';

  @override
  String get todayMoodTriggerSleep => 'Sueño';

  @override
  String get todayMoodTriggerOther => 'Otra';

  @override
  String get lifeMeditationOutlineNote =>
      'Este es un esquema de programa: sigue los pasos de arriba a tu ritmo.';

  @override
  String get financePortfolioEmptyTitle => 'Aún no agregaste activos.';

  @override
  String get financePortfolioEmptyBody =>
      'Ingresa el valor actual de tus activos; tu patrimonio neto y distribución aparecerán aquí.';

  @override
  String get financePortfolioAddAssetButton => 'Agregar activo';

  @override
  String get financePortfolioFormAddTitle => 'Agregar activo';

  @override
  String get financePortfolioFormEditTitle => 'Editar activo';

  @override
  String get financePortfolioFieldName => 'Nombre del activo';

  @override
  String get financePortfolioFieldType => 'Tipo (p. ej., efectivo, oro, fondo)';

  @override
  String get financePortfolioFieldValue => 'Valor actual';

  @override
  String get financeFormSaveButton => 'Guardar';

  @override
  String get financeFormDeleteButton => 'Eliminar';

  @override
  String get financeAssetTypeOther => 'otro';

  @override
  String get financeBudgetEmptyTitle => 'Aún no agregaste presupuestos.';

  @override
  String get financeBudgetEmptyBody =>
      'Define un límite mensual por categoría; tus gastos se calculan automáticamente a partir de transacciones reales.';

  @override
  String get financeBudgetAddButton => 'Agregar presupuesto';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total de presupuesto';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% usado';
  }

  @override
  String get financeBudgetFormAddTitle => 'Agregar presupuesto';

  @override
  String get financeBudgetFormEditTitle => 'Editar presupuesto';

  @override
  String get financeBudgetFieldCategory => 'Categoría';

  @override
  String get financeBudgetFieldLimit => 'Límite mensual';

  @override
  String get financeGoalsEmptyTitle => 'Aún no agregaste metas.';

  @override
  String get financeGoalsEmptyBody =>
      'Define una meta de ahorro; registraremos tu progreso y el plazo estimado para alcanzarla.';

  @override
  String get financeGoalsAddButton => 'Agregar meta';

  @override
  String financeGoalsActiveAverage(int count) {
    return '$count metas activas · promedio';
  }

  @override
  String get financeGoalsEtaCompleted => 'completado';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    return '~$months meses · $amount/mes';
  }

  @override
  String get financeGoalsEtaNoContribution => 'sin aporte mensual definido';

  @override
  String get financeGoalsFormAddTitle => 'Agregar meta';

  @override
  String get financeGoalsFormEditTitle => 'Editar meta';

  @override
  String get financeGoalsFieldName => 'Nombre de la meta';

  @override
  String get financeGoalsFieldTarget => 'Monto objetivo';

  @override
  String get financeGoalsFieldCurrent => 'Monto actual';

  @override
  String get financeGoalsFieldMonthly => 'Aporte mensual';

  @override
  String get financeSubsEmptyTitle => 'Aún no agregaste suscripciones.';

  @override
  String get financeSubsEmptyBody =>
      'Agrega tus suscripciones activas y consulta su costo mensual total en un lugar.';

  @override
  String get financeSubsAddSubscriptionButton => 'Agregar suscripción';

  @override
  String financeSubsActiveCount(int count) {
    return '$count suscripciones activas';
  }

  @override
  String get financeSubsPerMonth => '/ mes';

  @override
  String get financeSubsPerYear => '/ año';

  @override
  String get financeSubsFormAddTitle => 'Agregar suscripción';

  @override
  String get financeSubsFormEditTitle => 'Editar suscripción';

  @override
  String get financeSubsFieldName => 'Nombre';

  @override
  String get financeSubsFieldAmount => 'Monto';

  @override
  String get financeSubsFieldCategory => 'Categoría (p. ej., entretenimiento)';

  @override
  String get financeSubsPeriodMonthly => 'Mensual';

  @override
  String get financeSubsPeriodYearly => 'Anual';

  @override
  String get diagnosticsTopBarLabel => 'Configuración · Diagnóstico';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsIntro =>
      'Este archivo contiene información técnica y registros recientes; se usa para resolver problemas.';

  @override
  String get diagnosticsGenerating => 'Generando...';

  @override
  String get diagnosticsGenerateExport => 'Generar y exportar';

  @override
  String get diagnosticsExportFailed => 'Falló la exportación';

  @override
  String get diagnosticsExportSuccess => 'Diagnóstico exportado';

  @override
  String get diagnosticsLastGenerated => 'Última generación';

  @override
  String get diagnosticsCopyPath => 'Copiar ruta';

  @override
  String get diagnosticsPathCopied => 'Ruta copiada';

  @override
  String get aiJournalTitle => 'Registro rápido';

  @override
  String get aiJournalInstruction =>
      'Cuéntame qué hiciste hoy y lo registraré por ti.';

  @override
  String get aiJournalHint =>
      'p. ej., “Entrené 45 min, comí ensalada de pollo de unas 500 cal, tomé 2 L de agua y estudié matemáticas 30 min”';

  @override
  String get aiJournalSubmitButton => 'Analizar y registrar';

  @override
  String get aiJournalStatusAnalyzing => 'Analizando…';

  @override
  String get aiJournalStatusApplying => 'Aplicando…';

  @override
  String get aiJournalStatusCancelled => 'Cancelado.';

  @override
  String get aiJournalNothingApplied =>
      'No se pudo guardar nada: tu texto sigue aquí. Inténtalo de nuevo o regístralo manualmente.';

  @override
  String aiJournalStatusApplied(int count) {
    return 'Se aplicaron $count acciones';
  }

  @override
  String get aiJournalCloudDisabled =>
      'La IA no está activada. Tu texto se conserva; el registro manual sigue disponible.';

  @override
  String get healthNoTrainingYet =>
      'Aún no hay entrenamientos registrados. Usa el botón de agregar para registrar tu primera sesión.';

  @override
  String get healthNoBodyDataYet => 'Aún no hay datos de composición corporal.';

  @override
  String get healthNoNutritionYet =>
      'Aún no hay alimentación registrada. Usa el botón de agregar para registrar tu primera comida.';

  @override
  String get healthNoMealsLogged => 'No hay comidas registradas hoy.';

  @override
  String get healthBiologyTopBarLabel => 'Salud · Biología';

  @override
  String get healthNoVitalsYet =>
      'Aún no hay mediciones de signos vitales. Usa el botón de agregar para registrar la primera.';

  @override
  String get healthNoBloodPanelYet =>
      'Aún no hay un panel sanguíneo registrado.';

  @override
  String get healthNoNutrientPanelYet =>
      'Aún no hay un panel de nutrientes registrado.';

  @override
  String get healthSupplementStackTitle => 'Suplementos de hoy';

  @override
  String get archivedCatsTitle => 'Categorías archivadas';

  @override
  String get archivedCatsEmptyTitle => 'No hay títulos archivados';

  @override
  String get archivedCatsEmptyMessage =>
      'Archiva una categoría para verla aquí.';

  @override
  String get archivedCatsErrorTitle =>
      'No se pudieron cargar las categorías archivadas';

  @override
  String get archivedCatsErrorMessage => 'Inténtalo de nuevo.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Unidad: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Desarchivar';

  @override
  String get archivedCatsUnarchivedSnack => 'Categoría desarchivada';

  @override
  String get archivedCatsActionFailedSnack => 'La acción falló';

  @override
  String get archivedCatsTypeBoolean => 'Booleana';

  @override
  String get archivedCatsTypeText => 'Texto';

  @override
  String get archivedCatsTypeScale => 'Escala';

  @override
  String get archivedCatsTypeNumeric => 'Numérica';

  @override
  String get sysRecoverySecurityWarning => 'ADVERTENCIA DE SEGURIDAD';

  @override
  String get sysRecoveryDbFailed => 'No se pudo abrir la base de datos.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'La app no puede acceder ahora a la clave de seguridad de tus datos. Reinténtalo cuando esté disponible el almacenamiento seguro o contacta a soporte. Restablecer los datos locales no recuperará el acceso a la clave.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Sus datos siguen en este teléfono. Libere espacio o espere un momento y vuelva a intentarlo. Si el problema continúa, contacte a soporte.';

  @override
  String get sysRecoveryResetUnfinished =>
      'El restablecimiento no ha terminado. Es posible que algunos datos ya se hayan eliminado. Si continúa, se eliminará el resto.';

  @override
  String get sysRecoveryFaultPersists =>
      'La app no pudo abrir sus datos en varios inicios. Los datos siguen en este teléfono. Primero reinicie el teléfono, actualice la app y vuelva a intentarlo. Si no funciona, contacte a soporte o restablezca y empiece de nuevo.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Sus datos siguen en este teléfono, pero su clave de seguridad no se transfirió junto con ellos cuando se hizo la copia de seguridad o se cambió el teléfono.\n\nEn su teléfono anterior, actualice la app y cree un archivo de traslado con “$feature” en Configuración. O configure este teléfono de nuevo desde una copia de seguridad cifrada de la computadora.\n\nSi ya no tiene el teléfono anterior, estos datos no se pueden abrir. Puede restablecer y empezar de nuevo.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Sus datos siguen en este teléfono, pero su clave de seguridad no se transfirió junto con ellos cuando se hizo la copia de seguridad o se cambió el teléfono.\n\nEn su teléfono anterior, actualice la app y cree un archivo de traslado con “$feature” en Configuración.\n\nSi ya no tiene el teléfono anterior, estos datos no se pueden abrir. Puede restablecer y empezar de nuevo.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Restablecer elimina de forma permanente los datos de este teléfono. No se puede deshacer.';

  @override
  String get sysRecoveryRetry => 'Intentar de nuevo';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Restablecer datos locales (destructivo)';

  @override
  String get sysRecoveryResetTitle => '¿Restablecer todos los datos locales?';

  @override
  String get sysRecoveryResetWarning =>
      'Esto eliminará PERMANENTEMENTE todos tus datos locales de salud, finanzas y personales.';

  @override
  String get sysRecoveryResetIrreversible =>
      'Esta acción no se puede deshacer.';

  @override
  String get sysRecoveryCancel => 'Cancelar';

  @override
  String get sysRecoveryResetEverything => 'RESTABLECER TODO';

  @override
  String get sysRecoveryConfirmTitle => 'Confirmar restablecimiento';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Escribe “$token” para confirmar:';
  }

  @override
  String get sysRecoveryConfirm => 'Confirmar';

  @override
  String get safeRecoveryCriticalError => 'ERROR CRÍTICO';

  @override
  String get safeRecoveryHeadline => 'Algo salió mal.';

  @override
  String get safeRecoveryQuote =>
      '“LifeOS no puede continuar de forma segura. Intenta reiniciar la app”.';

  @override
  String get safeRecoveryRestart => 'Reinicia la app';

  @override
  String get safeRecoveryResetLocal => 'Restablecer datos locales';

  @override
  String get safeRecoveryResetDialogTitle => '¿Restablecer datos?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Se eliminarán todos los datos locales. Esta acción no se puede deshacer.';

  @override
  String get safeRecoveryResetDialogCancel => 'Cancelar';

  @override
  String get safeRecoveryResetDialogConfirm => 'Reiniciar';

  @override
  String get backFabLabel => 'Atrás';

  @override
  String get dosedTagAdd => 'Agregar';

  @override
  String get aiConfirmReviewTitle => 'Revisar resultados de IA';

  @override
  String get aiConfirmActionsTitle => 'Confirmar acciones';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Confianza: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Cancelar';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aplicar $count acciones',
      one: 'Aplicar $count acción',
      zero: 'Aplicar acción',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Aún no hay metas activas. Crea tu primera meta arriba.';

  @override
  String get educationPomodoroFocusTip =>
      'Protege tu tiempo de concentración: realiza tu tarea más difícil en esta sesión y deja las distracciones para después.';

  @override
  String get educationPomodoroFocusLabel => 'Sesión de concentración';

  @override
  String get educationPomodoroBreakLabel => 'Descanso';

  @override
  String get educationPomodoroSessionsEmpty =>
      'No hay registros de estudio hoy.';

  @override
  String get educationPomodoroCourseLabel => 'MATERIA';

  @override
  String get educationPomodoroCoursePick => 'Elige una materia';

  @override
  String get educationPomodoroNoCourses =>
      'Primero agrega una materia para guardar tu tiempo de concentración y verlo en tus análisis.';

  @override
  String get educationPomodoroAddCourse => 'Agregar materia';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron guardar $count bloques de concentración completados.',
      one: 'No se pudo guardar 1 bloque de concentración completado.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Guardado hoy';

  @override
  String get educationPomodoroStatusDone => 'listo';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get stressLevelOptimal => 'Óptimo: listo';

  @override
  String get stressLevelLow => 'Estrés bajo';

  @override
  String get stressLevelModerate => 'Carga moderada';

  @override
  String get stressLevelHigh => 'Tensión alta';

  @override
  String get stressLevelOverreached => 'Sobrecarga';

  @override
  String get stressFactorHrv => 'VFC (RMSSD)';

  @override
  String get stressFactorRestingHr => 'FC en reposo';

  @override
  String get stressFactorSleepDebt => 'Deuda de sueño';

  @override
  String get stressFactorTrainingLoad => 'Carga de entrenamiento';

  @override
  String get stressFactorNasaTlx => 'Subjetivo (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Listo';

  @override
  String get recoveryLevelModerate => 'Moderado';

  @override
  String get recoveryLevelFatigued => 'Fatigado';

  @override
  String get recoveryLevelRest => 'Descansar';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'VFC por debajo del nivel base; considera un día ligero';

  @override
  String get recoveryRecHrvSuppressed =>
      'VFC muy reducida; prioriza el descanso';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'FC en reposo elevada en $bpm lpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Solo ${hours}h de sueño anoche';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Deuda de sueño acumulada de ${hours}h';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Carga de entrenamiento alta recientemente; vigila tu recuperación';

  @override
  String get recoveryRecGood =>
      'La recuperación se ve bien; listo para entrenar';

  @override
  String get financeTodayNoTransactions => 'No hay transacciones hoy.';

  @override
  String get categoriesHeading => 'Categorías';

  @override
  String get brainMoodSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get brainMoodScaleVeryBad => 'muy mal';

  @override
  String get brainMoodScaleBad => 'mal';

  @override
  String get brainMoodScaleOkay => 'regular';

  @override
  String get brainMoodScaleGood => 'bien';

  @override
  String get brainMoodScaleVeryGood => 'muy bien';

  @override
  String get brainEnergyScaleVeryLow => 'muy bajo';

  @override
  String get brainEnergyScaleLow => 'bajo';

  @override
  String get brainEnergyScaleMedium => 'medio';

  @override
  String get brainEnergyScaleHigh => 'alto';

  @override
  String get brainEnergyScaleVeryHigh => 'muy alto';

  @override
  String get brainCycleSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Comienzo del ciclo. Date espacio.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'La energía aumenta. Un buen momento para cosas nuevas.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Período de máxima energía.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Una fase de desaceleración. Prioriza el descanso.';

  @override
  String get brainCyclePhaseMenstrual => 'Menstrual';

  @override
  String get brainCyclePhaseFollicular => 'Folicular';

  @override
  String get brainCyclePhaseOvulation => 'Ovulación';

  @override
  String get brainCyclePhaseLuteal => 'Lútea';

  @override
  String get onboardingRecoAddFailed =>
      'No se pudo agregar. Inténtalo de nuevo.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    return '✓ Se agregaron $count rutinas y 1 programa';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    return '✓ Se agregaron $count rutinas';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reajuste del sueño de 7 días';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'Reinicio matutino de 21 días';

  @override
  String get onboardingRecoProgramHabit66 => 'Nuevo hábito de 66 días';

  @override
  String get todayHydrationAddButton => 'Agregar';

  @override
  String get healthInsightSleepDebtTitle => 'Deuda de sueño acumulada';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'Se detectó una deuda de sueño de $hours horas en la última semana. AASM recomienda 7 o más horas por noche.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Intenta dormir de 30 a 60 minutos más durante las próximas noches';

  @override
  String get healthInsightSleepDebtStep2 =>
      'Mantén un horario de sueño constante';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Limita las pantallas 1 hora antes de acostarte';

  @override
  String get healthInsightLoadSpikeTitle =>
      'Aumento brusco de carga de entrenamiento';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'La carga semanal de entrenamiento aumentó un $percent% respecto a la semana pasada. Los aumentos rápidos pueden incrementar el riesgo de lesión.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Considera una sesión más ligera o un día de recuperación activa';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Observa si hay fatiga inusual o molestias articulares';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Aumenta gradualmente la carga de entrenamiento un 10-15% por semana';

  @override
  String get healthInsightStressHighTitle => 'Se detectó estrés elevado';

  @override
  String healthInsightStressHighReason(int score, String detail) {
    return 'Tu puntuación de estrés es $score/100. $detail';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Prueba un ejercicio de respiración de 5 minutos';

  @override
  String get healthInsightStressHighStep2 =>
      'Da un paseo corto al aire libre si es posible';

  @override
  String get healthInsightStressHighStep3 =>
      'Considera registrar qué te genera estrés para tomar conciencia';

  @override
  String get healthInsightNutritionTitle => 'Alimentación fuera del objetivo';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Tu puntuación de cumplimiento nutricional es $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Revisa tus objetivos de calorías y macronutrientes';

  @override
  String get healthInsightNutritionStep2 =>
      'Planifica las comidas de los próximos 2-3 días';

  @override
  String get healthInsightNutritionStep3 =>
      'Prioriza el consumo de proteínas si te cuesta registrar todo';

  @override
  String get healthInsightCardioTitle => 'Métricas cardiometabólicas';

  @override
  String healthInsightCardioReason(String detail) {
    return 'Algunos indicadores cardiometabólicos están fuera del rango normal. $detail';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Consulta estas tendencias con tu profesional de la salud';

  @override
  String get healthInsightCardioStep2 => 'Mantén el seguimiento periódico';

  @override
  String get healthInsightCardioDisclaimer =>
      'Esto no es un diagnóstico médico. Consulta a un profesional de la salud para la interpretación clínica.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'Carga del organismo alta';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Carga del organismo elevada';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Puntuación de carga combinada: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Se detectaron varias señales de estrés.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Prioriza dormir 8 o más horas esta noche';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Considera un día de descanso o recuperación activa';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Reduce el consumo de cafeína y estimulantes';

  @override
  String get healthInsightAutonomicTitle => 'Actividad simpática elevada';

  @override
  String get healthInsightAutonomicStep1 =>
      'Practica respiración profunda o cuadrada (patrón 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Limita temporalmente el entrenamiento de alta intensidad';

  @override
  String get healthInsightAutonomicStep3 =>
      'Enfócate en la activación parasimpática: paseos en la naturaleza, meditación';

  @override
  String get healthInsightCardioRiskTitle => 'Riesgo cardiometabólico elevado';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Puntuación de riesgo: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Se identificaron varios factores de riesgo.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Consulta tu perfil de riesgo con un profesional de la salud';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Enfócate en los factores modificables: ejercicio, alimentación y manejo del estrés';

  @override
  String get healthInsightCrpSpikeTitle =>
      'Se detectó un aumento brusco de inflamación';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Observa síntomas y registra cualquier enfermedad';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Asegura suficiente descanso y recuperación';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Considera un análisis de PCR de seguimiento en 2-4 semanas';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pruebas preventivas pendientes',
      one: '1 prueba preventiva pendiente',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tienes $count pruebas preventivas que podrían requerir programación.',
      one: 'Tienes 1 prueba preventiva que podría requerir programación.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Revisa tu calendario de pruebas en la cronología de salud';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Programa las revisiones vencidas con tu profesional de la salud';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Recordatorios generales de cuidado. Tu profesional determina el calendario real de pruebas.';

  @override
  String healthInsightDimensionScoreReason(int score, String detail) {
    return 'Puntuación: $score/100. $detail';
  }

  @override
  String get healthInsightFitnessLowTitle =>
      'La condición física requiere atención';

  @override
  String get healthInsightFitnessModerateTitle =>
      'La condición física puede mejorar';

  @override
  String get healthInsightStrengthLowTitle => 'La fuerza requiere atención';

  @override
  String get healthInsightStrengthModerateTitle => 'La fuerza puede mejorar';

  @override
  String get healthInsightSleepLowTitle => 'El sueño requiere atención';

  @override
  String get healthInsightSleepModerateTitle => 'El sueño puede mejorar';

  @override
  String get healthInsightNutritionLowTitle => 'La nutrición requiere atención';

  @override
  String get healthInsightNutritionModerateTitle =>
      'La nutrición puede mejorar';

  @override
  String get healthInsightStressLowTitle => 'El estrés requiere atención';

  @override
  String get healthInsightStressModerateTitle => 'El estrés puede mejorar';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'La salud cardiometabólica requiere atención';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'La salud cardiometabólica puede mejorar';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Busca realizar 150 min o más de actividad moderada por semana (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Empieza con caminatas de 10 minutos y aumenta gradualmente';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Busca entrenar fuerza 2 o más días por semana (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Prioriza movimientos compuestos para los principales grupos musculares';

  @override
  String get healthInsightSleepActionStep1 =>
      'Busca dormir 7 o más horas por noche (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Mantén un horario de sueño constante';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Registra tus comidas con constancia para un mejor seguimiento';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Prioriza cumplir los objetivos de proteínas';

  @override
  String get healthInsightStressActionStep1 =>
      'Revisa tus registros recientes de estrés';

  @override
  String get healthInsightStressActionStep2 =>
      'Prueba ejercicios de respiración o meditación 5 min al día';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Mantén el seguimiento periódico';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Consulta a un profesional de la salud para la interpretación';

  @override
  String get screeningAnnualCheckupTitle => 'Revisión anual de salud';

  @override
  String get screeningAnnualCheckupRationale =>
      'Recomendada cada año para todos los adultos.';

  @override
  String get screeningBloodPanelTitle => 'Panel sanguíneo anual';

  @override
  String get screeningBloodPanelRationale =>
      'Análisis de sangre completo anual para seguir los valores base.';

  @override
  String get screeningDentalTitle => 'Revisión dental';

  @override
  String get screeningDentalRationale =>
      'Recomendada cada 6 meses para la salud bucal.';

  @override
  String get screeningEyeExamTitle => 'Examen de la vista';

  @override
  String get screeningEyeExamRationale =>
      'Se recomiendan exámenes de la vista cada 1-2 años.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Se recomiendan exámenes anuales de la vista para adultos de 60 años o más.';

  @override
  String get screeningBloodPressureTitle => 'Control de presión arterial';

  @override
  String get screeningBloodPressureRationale =>
      'Se recomienda controlar la presión periódicamente en todos los adultos.';

  @override
  String get screeningLipidPanelTitle => 'Perfil de lípidos';

  @override
  String get screeningLipidPanelRationale =>
      'Prueba de lípidos cada 4-6 años para adultos menores de 40.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Se recomiendan análisis anuales de lípidos para adultos de 40 años o más.';

  @override
  String get screeningDiabetesTitle =>
      'Detección de diabetes (HbA1c/glucosa en ayunas)';

  @override
  String get screeningDiabetesRationale =>
      'Se recomienda la detección de diabetes cada 3 años para adultos de 35 años o más.';

  @override
  String get screeningColonTitle => 'Detección de cáncer colorrectal';

  @override
  String get screeningColonRationale =>
      'Se recomienda comenzar la detección colorrectal a los 45 años.';

  @override
  String get screeningSkinTitle => 'Detección de cáncer de piel';

  @override
  String get screeningSkinRationale =>
      'Se recomienda un examen anual de la piel.';

  @override
  String get healthAnalyticsEmpty =>
      'Aún no hay suficientes datos de salud para los análisis. Al registrar actividad, sueño y alimentación, aparecerán aquí análisis personalizados.';

  @override
  String get genericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get paywallUpgradeCta => 'Mejorar plan';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Resumen mensual';

  @override
  String get paywallLabelHealthAnalytics => 'Análisis de salud';

  @override
  String get paywallLabelEducationAnalytics => 'Análisis educativos';

  @override
  String get appShellOfflineBanner =>
      'Sin conexión: tus cambios se guardan localmente';

  @override
  String get paywallLabelAiJournal => 'Diario con IA';

  @override
  String get lifeJournalSaveFailed =>
      'No se pudo guardar: tu texto sigue en el cuadro. Inténtalo de nuevo.';

  @override
  String get paywallLabelTrackers => 'Mediciones';

  @override
  String get paywallLabelCrossDomain => 'Análisis entre áreas';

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
  String get routineTypeAvoidLabel => 'Salir';

  @override
  String get bloodCategoryHematology => 'Hematología';

  @override
  String get bloodCategoryMetabolic => 'Metabolismo';

  @override
  String get bloodCategoryLipid => 'Lípidos';

  @override
  String get bloodCategoryLiver => 'Hígado';

  @override
  String get bloodCategoryKidney => 'Riñón';

  @override
  String get bloodCategoryThyroid => 'Tiroides';

  @override
  String get bloodCategoryHormone => 'Hormonas';

  @override
  String get bloodCategoryVitamin => 'Vitaminas';

  @override
  String get bloodCategoryMineral => 'Minerales';

  @override
  String get bloodCategoryInflammation => 'Inflamación';

  @override
  String get bloodCategoryCardiac => 'Corazón';

  @override
  String get meditationLevelBeginner => 'Principiante';

  @override
  String get meditationLevelIntermediate => 'Intermedio';

  @override
  String get meditationLevelAdvanced => 'Avanzado';

  @override
  String get meditationProg1Title => 'Atención plena de 7 días';

  @override
  String get meditationProg1Style => 'Atención plena';

  @override
  String get meditationProg1Duration => '7 días × 10 min';

  @override
  String get meditationProg1Desc =>
      'Volver a la respiración, recorrer el cuerpo y notar el momento presente.';

  @override
  String get meditationProg1S1 => 'Día 1 — Solo respirar (10 min)';

  @override
  String get meditationProg1S2 => 'Día 2 — Recorrido corporal (10 min)';

  @override
  String get meditationProg1S3 => 'Día 3 — Observar pensamientos (12 min)';

  @override
  String get meditationProg1S4 => 'Día 4 — Conciencia de los sonidos (10 min)';

  @override
  String get meditationProg1S5 => 'Día 5 — Meditación caminando (15 min)';

  @override
  String get meditationProg1S6 => 'Día 6 — Conciencia abierta (15 min)';

  @override
  String get meditationProg1S7 => 'Día 7 — Gratitud e intención (12 min)';

  @override
  String get meditationProg2Title => 'Metta (bondad amorosa)';

  @override
  String get meditationProg2Style => 'Bondad amorosa';

  @override
  String get meditationProg2Duration => '14 días × 12 min';

  @override
  String get meditationProg2Desc =>
      'Enviar compasión primero a ti, después a tus seres queridos y luego a todos.';

  @override
  String get meditationProg2S1 => 'Semana 1 — Amor hacia ti';

  @override
  String get meditationProg2S2 =>
      'Semana 2 — A seres queridos, desconocidos y todos';

  @override
  String get meditationProg3Title => 'Programa de respiración';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 días × 15 min';

  @override
  String get meditationProg3Desc =>
      'Técnicas 4-7-8, respiración cuadrada y por fosas nasales alternadas.';

  @override
  String get meditationProg3S1 => 'Semana 1 — Respiración 4-7-8';

  @override
  String get meditationProg3S2 => 'Semana 2 — Respiración cuadrada (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Semana 3 — Nadi Shodhana (fosas nasales alternadas)';

  @override
  String get meditationProg4Title => 'Meditación para dormir';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Flexible × 20 min';

  @override
  String get meditationProg4Desc =>
      'Relajación de todo el cuerpo en la cama para conciliar el sueño.';

  @override
  String get meditationProg4S1 => 'Recorrido corporal (20 min)';

  @override
  String get meditationProg4S2 => 'Rotación de Yoga Nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Conteo y respiración (15 min)';

  @override
  String get meditationProg5Title => 'Desarrollo de la concentración';

  @override
  String get meditationProg5Style => 'Concentración';

  @override
  String get meditationProg5Duration => '30 días × 12 min';

  @override
  String get meditationProg5Desc =>
      'Concentración en un solo punto y atención sostenida.';

  @override
  String get meditationProg5S1 => 'Semana 1 — Observar la llama de una vela';

  @override
  String get meditationProg5S2 => 'Semana 2 — Repetición de mantras';

  @override
  String get meditationProg5S3 => 'Semana 3 — Conteo (1-10)';

  @override
  String get meditationProg5S4 => 'Semana 4 — Atención abierta';

  @override
  String get meditationProg6Title => 'Vipassana (comprensión)';

  @override
  String get meditationProg6Style => 'Comprensión';

  @override
  String get meditationProg6Duration => '60 días × 30 min';

  @override
  String get meditationProg6Desc =>
      'Observar la naturaleza transitoria de pensamientos y emociones.';

  @override
  String get meditationProg6S1 =>
      'Mes 1 — Anapana (conciencia de la respiración)';

  @override
  String get meditationProg6S2 => 'Mes 2 — Vipassana (sensaciones corporales)';

  @override
  String legalLastUpdated(String date) {
    return 'Última actualización: $date';
  }

  @override
  String get legalPrivacyTitle => 'Política de privacidad';

  @override
  String get legalPrivacyUpdatedDate => '20 de octubre de 2026';

  @override
  String get legalPrivacyContact =>
      'Solicitudes de eliminación, portabilidad u oposición: support@yulalab.com; se responden en un plazo de 30 días conforme a GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Datos que recopilamos';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS procesa tus datos de salud, finanzas, educación y vida principalmente en tu dispositivo. Si creas una cuenta, tu correo y el registro de autenticación se guardan en Supabase. La app usa un identificador aleatorio del dispositivo para distinguir instalaciones y conflictos de sincronización.';

  @override
  String get legalPrivacyS1P2 => 'Datos que pueden recopilarse:';

  @override
  String get legalPrivacyS1P3 => '• Cuenta: correo, contraseña con hash';

  @override
  String get legalPrivacyS1P4 =>
      '• Salud: registros de sueño, entrenamiento, alimentación, medicamentos y signos vitales que anotas tú. Con tu permiso, LifeOS lee de Apple Health / Health Connect solo pasos, sueño y entrenamientos; los días de menstruación solo los lee si lo permites por separado en el seguimiento del ciclo. LifeOS no escribe nada en esas apps.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanzas: transacciones, presupuestos, metas y suscripciones';

  @override
  String get legalPrivacyS1P6 => '• Vida: hábitos, diario, gratitud, visión';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnóstico: los reportes de errores de Sentry solo se envían si activas expresamente los reportes de fallos. Los campos de usuario y correo se eliminan antes de transmitirlos; puede permanecer contexto técnico del dispositivo, sistema operativo y error.';

  @override
  String get legalPrivacyS1P8 =>
      '• IA: el procesamiento de texto en línea requiere autorización separada para cada solicitud. La autorización muestra el texto elegido, cualquier fecha de referencia local, el proveedor y el modelo. El consentimiento de sincronización en la nube no autoriza compartir con IA.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identificador técnico: identificador aleatorio del dispositivo, versión de la app e información del estado de sincronización';

  @override
  String get legalPrivacyS2Heading => '2. Almacenamiento de datos';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS guarda los registros en el almacenamiento local de la app. La protección depende de la plataforma y del tipo de almacenamiento; Configuración del Cerebro muestra el estado actual. La sincronización en la nube opcional está desactivada hasta que la habilites.';

  @override
  String get legalPrivacyS2P2 =>
      'Si activas expresamente la sincronización en la nube, se envían a Supabase el contenido de seguimiento compatible, el identificador del dispositivo y las marcas de tiempo. El acceso está limitado por la identidad de la cuenta y Row Level Security; no se garantiza el acceso ni la disponibilidad absolutos de un sistema en línea.';

  @override
  String get legalPrivacyS3Heading => '3. Servicios de terceros';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (cuenta y sincronización opcional): procesa el correo y los registros de autenticación, además del contenido de seguimiento compatible y los campos técnicos cuando activas la sincronización.';

  @override
  String get legalPrivacyS3P2 =>
      '• La IA en línea es opcional y requiere autorización separada del texto exacto para cada solicitud. El registro manual funciona sin IA.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (diagnóstico opcional): puede enviar eventos de errores y rendimiento solo si activas expresamente los reportes de fallos. El seguimiento automático de sesiones está desactivado; se eliminan los campos de usuario y correo, aunque puede permanecer contexto técnico.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: administración de suscripciones.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: lectura solo con tu permiso.';

  @override
  String get legalPrivacyS4Heading => '4. Uso de datos por la IA';

  @override
  String get legalPrivacyS4P1 =>
      'Cuando la IA en línea está disponible, el texto autorizado pasa por la pasarela autenticada de LifeOS al proveedor indicado en la autorización. Solo se envían el texto elegido y la fecha de referencia necesaria; no se adjuntan automáticamente registros guardados, audios ni fotos. La pasarela conserva identificadores de solicitudes, cuentas y sesiones, marcas de tiempo de cuotas y contadores de tokens/costos para controlar el acceso y el uso; su registro de cuotas no guarda los textos originales ni las respuestas del modelo. El procesamiento del proveedor se rige por sus condiciones aplicables. El registro manual local no requiere IA ni sincronización en la nube.';

  @override
  String get legalPrivacyS5Heading => '5. Tus derechos conforme a GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 =>
      'Conforme a GDPR y KVKK, tienes los siguientes derechos:';

  @override
  String get legalPrivacyS5P2 =>
      '• Acceder a tus datos y solicitar una copia (Yo → Exportar)';

  @override
  String get legalPrivacyS5P3 => '• Corregir tus datos';

  @override
  String get legalPrivacyS5P4 =>
      '• Solicitar la eliminación de tu cuenta y datos (Configuración → Cuenta → Eliminar mi cuenta permanentemente, o los pasos de eliminación en la web). Un resultado local no demuestra la eliminación remota; espera una confirmación separada. Los comprobantes de eliminación, registros de errores del servicio, registros de seguridad o auditoría y el historial de cobros de la tienda pueden conservarse cuando sea necesario por razones operativas o legales.';

  @override
  String get legalPrivacyS5P5 => '• Oponerte al procesamiento';

  @override
  String get legalPrivacyS5P6 =>
      '• Transferir tus datos a otro servicio (exportación JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Privacidad de menores';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS no está destinado a menores de 13 años. Se recomienda consentimiento parental para su uso entre los 13 y los 18 años.';

  @override
  String get legalPrivacyS7Heading => '7. Cambios';

  @override
  String get legalPrivacyS7P1 =>
      'Cuando esta política cambie, enviaremos una notificación en la app. Si los cambios son importantes, volveremos a solicitar tu consentimiento.';

  @override
  String get legalTermsTitle => 'Términos del servicio';

  @override
  String get legalTermsUpdatedDate => '20 de octubre de 2026';

  @override
  String get legalTermsContact =>
      'Consultas legales y quejas: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Descripción del servicio';

  @override
  String get legalTermsS1P1 =>
      'LifeOS es un sistema operativo personal que te ayuda a registrar datos de salud, finanzas, educación, vida y vehículos en una sola app. Es únicamente informativo: NO constituye asesoramiento médico, financiero ni legal.';

  @override
  String get legalTermsS2Heading => '2. Responsabilidad de la cuenta';

  @override
  String get legalTermsS2P1 =>
      'La seguridad de tu cuenta es tu responsabilidad. Debes mantener tu contraseña confidencial. Avísanos lo antes posible si se usa tu cuenta sin autorización.';

  @override
  String get legalTermsS3Heading => '3. Suscripciones y tarifas';

  @override
  String get legalTermsS3P1 =>
      'Las funciones principales de LifeOS son gratuitas. Los nombres de planes, períodos de cobro, precios y disponibilidad de venta son exactamente los que muestra la pantalla de compra firmada de App Store o Google Play en el momento de la compra. También se pueden reconocer compras anteriores para restauración o migración; este documento no ofrece un plan específico.';

  @override
  String get legalTermsS3P2 =>
      'Las suscripciones se renuevan automáticamente según el precio, el período de cobro y las condiciones de renovación que muestra tu tienda. Administra o cancela la renovación antes de la próxima fecha de cobro conforme a las condiciones de esa tienda. Desinstalar LifeOS o eliminar tu cuenta de LifeOS no cancela automáticamente una suscripción de la tienda.';

  @override
  String get legalTermsS3P3 =>
      'Usa la tienda donde compraste para administrar tu suscripción o solicitar un reembolso. Apple: https://support.apple.com/118428 y https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 y https://support.google.com/googleplay/answer/2479637. Los requisitos de reembolso y las reglas de cancelación varían según el país o la región. Tus derechos legales obligatorios no se ven afectados.';

  @override
  String get legalTermsS4Heading => '4. Usos prohibidos';

  @override
  String get legalTermsS4P1 => 'Está prohibido usar LifeOS para:';

  @override
  String get legalTermsS4P2 => '• Actividades ilegales';

  @override
  String get legalTermsS4P3 =>
      '• Acceso no autorizado a datos de otros usuarios';

  @override
  String get legalTermsS4P4 => '• Ingeniería inversa del servicio';

  @override
  String get legalTermsS4P5 =>
      '• Spam, creación de cuentas falsas, extracción automatizada de datos';

  @override
  String get legalTermsS5Heading => '5. Aviso médico / financiero';

  @override
  String get legalTermsS5P1 =>
      'Las sugerencias de salud y los análisis de IA de LifeOS son solo informativos. Consulta a tu médico por problemas de salud y a un asesor financiero para decisiones financieras.';

  @override
  String get legalTermsS6Heading => '6. Limitación de responsabilidad';

  @override
  String get legalTermsS6P1 =>
      'LifeOS se ofrece “tal cual”. No se garantiza un funcionamiento ininterrumpido ni sin errores. No asumimos responsabilidad por pérdida de datos ni daños directos o indirectos; se recomienda realizar copias de seguridad periódicas.';

  @override
  String get legalTermsS7Heading => '7. Terminación';

  @override
  String get legalTermsS7P1 =>
      'Si incumples estos términos, nos reservamos el derecho de suspender o cerrar tu cuenta. También puedes eliminar tu cuenta cuando quieras (Configuración → Cuenta → Eliminar mi cuenta permanentemente).';

  @override
  String get legalTermsS8Heading => '8. Ley aplicable';

  @override
  String get legalTermsS8P1 =>
      'Estos términos se rigen por las leyes de la República de Türkiye. Las controversias están sujetas a la jurisdicción de los tribunales de Estambul.';

  @override
  String get routerMissingDateParam => 'Falta el parámetro de fecha';

  @override
  String get routerMissingTrackerId => 'Falta el ID de la medición';

  @override
  String get routerMissingTaskId => 'Falta el ID de la tarea';

  @override
  String get routerNotFoundTitle => 'Página no encontrada';

  @override
  String routerNotFoundMessage(String location) {
    return 'No encontramos lo que buscabas.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ir al inicio';

  @override
  String get homeDomainAssets => 'Activos';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '1 activo',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencimientos',
      one: '1 vencimiento',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Activos';

  @override
  String get assetsEmpty =>
      'Aún no hay activos. Agrega el primero: un vehículo, un electrodoméstico o cualquier otra cosa que quieras registrar.';

  @override
  String get assetsEmptyCta => 'Agregar activo';

  @override
  String get assetsKindVehicle => 'Vehículo';

  @override
  String get assetsKindAppliance => 'Electrodoméstico';

  @override
  String get assetsKindElectronics => 'Electrónica';

  @override
  String get assetsKindOther => 'Otra';

  @override
  String get assetsFuelGasoline => 'Gasolina';

  @override
  String get assetsFuelDiesel => 'Diésel';

  @override
  String get assetsFuelHybrid => 'Híbrido';

  @override
  String get assetsFuelEv => 'Eléctrico (EV)';

  @override
  String get assetsFuelLpg => 'GLP';

  @override
  String get assetsFuelOther => 'Otra';

  @override
  String get assetsFieldName => 'Nombre';

  @override
  String get assetsFieldPurchaseDate => 'Fecha de compra (opcional)';

  @override
  String get assetsFieldPurchaseCost => 'Costo de compra (opcional)';

  @override
  String get assetsFieldWarrantyUntil => 'Garantía hasta (opcional)';

  @override
  String get assetsFieldInsuranceRenewal => 'Renovación del seguro (opcional)';

  @override
  String get assetsFieldSerialNo => 'Número de serie (opcional)';

  @override
  String get assetsFieldMake => 'Marca';

  @override
  String get assetsFieldModel => 'Modelo';

  @override
  String get assetsFieldModelYear => 'Año del modelo';

  @override
  String get assetsFieldMileage => 'Kilometraje (km)';

  @override
  String get assetsSectionVehicleDetails => 'Detalles del vehículo';

  @override
  String get assetsSave => 'Guardar';

  @override
  String get assetsFormAddTitle => 'Agregar activo';

  @override
  String get assetsFormEditTitle => 'Editar activo';

  @override
  String get assetsValidationNameRequired => 'El nombre es obligatorio';

  @override
  String get assetsEditButton => 'Editar';

  @override
  String get assetsSectionReminders => 'RECORDATORIOS';

  @override
  String get assetsSectionRecords => 'REGISTROS';

  @override
  String get assetsReminderKindOilChange => 'Cambio de aceite';

  @override
  String get assetsReminderKindInspection => 'Inspección';

  @override
  String get assetsReminderKindTireSeasonal => 'Llantas de temporada';

  @override
  String get assetsReminderKindBattery12v => 'Batería de 12V';

  @override
  String get assetsReminderKindBrakeFluid => 'Líquido de frenos';

  @override
  String get assetsReminderKindService => 'Servicio';

  @override
  String get assetsReminderKindCustom => 'Recordatorio';

  @override
  String get assetsReminderWarranty => 'Garantía por vencer';

  @override
  String get assetsReminderInsurance => 'Renovación del seguro';

  @override
  String get assetsDueBadge => 'vence ahora';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'quedan $km km',
      one: 'queda 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Configurar calendario de mantenimiento';

  @override
  String get assetsApplyTemplatesSub =>
      'Agrega recordatorios estándar (cambio de aceite, llantas, inspección…) según el combustible de este vehículo.';

  @override
  String get assetsApplyTemplatesDone =>
      'Recordatorios de mantenimiento programados: aparecerán aquí al acercarse sus fechas.';

  @override
  String get assetsRemindersEmpty => 'Aún no hay recordatorios.';

  @override
  String get assetsRecordsEmpty => 'Aún no hay registros.';

  @override
  String get assetsRecordAdd => 'Agregar registro';

  @override
  String get assetsRecordTypeService => 'Servicio';

  @override
  String get assetsRecordTypeFuel => 'Combustible';

  @override
  String get assetsRecordTypeCharge => 'Carga';

  @override
  String get assetsRecordTypeInsurance => 'Seguro';

  @override
  String get assetsRecordTypeTax => 'Impuesto';

  @override
  String get assetsRecordTypeRepair => 'Reparación';

  @override
  String get assetsRecordTypeInspection => 'Inspección';

  @override
  String get assetsRecordTypeOther => 'Otra';

  @override
  String get assetsRecordFieldAmount => 'Monto (opcional)';

  @override
  String get assetsRecordFieldDate => 'Fecha';

  @override
  String get assetsRecordFieldOdometer => 'Odómetro (km, opcional)';

  @override
  String get assetsRecordFieldEnergy => 'Energía (kWh, opcional)';

  @override
  String get assetsRecordFieldNote => 'Nota (opcional)';

  @override
  String get assetsDeleteConfirmTitle => '¿Eliminar activo?';

  @override
  String get assetsDeleteConfirmBody =>
      'También se eliminarán sus registros y recordatorios. No se puede deshacer.';

  @override
  String get assetsDeleteConfirmConfirm => 'Eliminar';

  @override
  String get assetsDeleteConfirmCancel => 'Cancelar';

  @override
  String get assetsRecordDeleteConfirmTitle => '¿Eliminar registro?';

  @override
  String get assetsRecordDeleteConfirmBody => 'No se puede deshacer.';

  @override
  String get assetsMileageUpdate => 'Actualizar kilometraje';

  @override
  String get assetsMileageUpdateField => 'Kilometraje actual (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'Registrar también como gasto en Finanzas';

  @override
  String get assetsRecordFinanceSnack =>
      'Registro agregado · Registrado en Finanzas';

  @override
  String get assetsRecordBridgedTag => 'En Finanzas';

  @override
  String get assetsDueNotifTitle =>
      'Se aproxima una fecha de uno de tus activos';

  @override
  String get assetsDueNotifBody =>
      'Revisa sus recordatorios: no se registra nada sin tu intervención.';

  @override
  String get importTitle => 'Importar datos';

  @override
  String get importIntro =>
      'Tus datos te pertenecen. Trae un archivo exportado de otra app: verás y aprobarás cada fila antes de que algo llegue a LifeOS.';

  @override
  String get importSupportedFormats =>
      'Formatos compatibles: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV genérico';

  @override
  String get importPickFile => 'Elegir archivo';

  @override
  String get importDrivvoUnsupported =>
      'No pudimos verificar la variante de este archivo de Drivvo. Compártelo con nosotros para que agreguemos compatibilidad.';

  @override
  String get importGenericPreviewTitle => 'Primeras 5 filas';

  @override
  String get importHasHeader => 'La primera fila es un encabezado';

  @override
  String get importColumnDate => 'Fecha *';

  @override
  String get importColumnAmount => 'Monto *';

  @override
  String get importColumnType => 'Tipo';

  @override
  String get importColumnCategory => 'Categoría';

  @override
  String get importColumnNote => 'Nota';

  @override
  String get importColumnNone => 'Ninguno';

  @override
  String importColumnGeneric(int index) {
    return 'Columna $index';
  }

  @override
  String get importPreviewButton => 'Vista previa';

  @override
  String importPreviewCounts(int read, int errors) {
    return '$read filas leídas · $errors errores';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Línea $line: $reason';
  }

  @override
  String get importReasonBadDate => 'No se pudo interpretar la fecha';

  @override
  String get importReasonBadNumber => 'No se pudo interpretar el número';

  @override
  String get importReasonMissingField => 'Falta un campo obligatorio';

  @override
  String get importReasonUnknownMood => 'Etiqueta de ánimo no reconocida';

  @override
  String get importReasonEmptyRow => 'Fila vacía';

  @override
  String get importReasonTooFewColumns => 'No hay suficientes columnas';

  @override
  String get importWarnMultiVehicle =>
      'Este archivo tiene más de un vehículo: solo se leyeron los registros del primero.';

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
  String get importTargetVehicleLabel => 'Vehículo de destino';

  @override
  String get importTargetVehicleMissing =>
      'Primero agrega un vehículo en Activos: las filas de combustible y costos necesitan un destino.';

  @override
  String get importTargetVehicleMissingCta => 'Ir a Activos';

  @override
  String get importTargetHabitsTitle => 'Correspondencia de hábitos';

  @override
  String get importSkipHabit => 'Omitir';

  @override
  String get importIncludeDuplicates => 'Agregar también duplicados';

  @override
  String get importIncludeDuplicatesWarn =>
      'También se escribirán las filas duplicadas: los totales diarios podrían aumentar de forma incorrecta.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply por escribir · $duplicate duplicadas · $noTarget sin destino';
  }

  @override
  String get importDecisionApply => 'Aplicar';

  @override
  String get importDecisionDuplicate => 'Duplicado';

  @override
  String get importDecisionNoTarget => 'Sin destino';

  @override
  String get importApplyCta => 'Importar';

  @override
  String get importResultTitle => 'Importación completada';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    return '$written escritas · $duplicates duplicadas omitidas · $noTarget filas sin destino omitidas';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts escritas';
  }

  @override
  String get importKindFinanceExpense => 'gastos';

  @override
  String get importKindFinanceIncome => 'registros de ingresos';

  @override
  String get importKindMood => 'registros de ánimo';

  @override
  String get importKindFuelRecord => 'registros de combustible';

  @override
  String get importKindCostRecord => 'registros de gastos';

  @override
  String get importKindHabitCheck => 'marcas de hábitos';

  @override
  String get importDoneCta => 'Listo';

  @override
  String get importRestartCta => 'Importar otro archivo';

  @override
  String get settingsRowImportTitle => 'Importar datos';

  @override
  String get settingsRowImportSub =>
      'Trae datos de Fuelio, Daylio, Loop o un archivo CSV';

  @override
  String get yourDataNoLockIn =>
      'Tus datos te pertenecen: expórtalos cuando quieras o tráelos de otra app.';

  @override
  String get exportNoLockInIntro =>
      'Sin ataduras: todo lo que exportes aquí es tuyo para conservarlo.';

  @override
  String get importMoodMapTitle => 'Asocia tus etiquetas de ánimo';

  @override
  String get importMoodMapSub =>
      'Este archivo usa etiquetas de ánimo personalizadas que no reconocemos de forma predeterminada. Asocia cada una con un nivel u omítela.';

  @override
  String get importMoodMapSkip => 'Omitir';

  @override
  String get importMoodLevel1 => '1 Terrible';

  @override
  String get importMoodLevel2 => '2 Mal';

  @override
  String get importMoodLevel3 => '3 Regular';

  @override
  String get importMoodLevel4 => '4 Bien';

  @override
  String get importMoodLevel5 => '5 Genial';

  @override
  String get importMoodMapContinue => 'Continuar';

  @override
  String get importDecimalSep => 'Separador decimal';

  @override
  String get importDecimalSepAuto => 'Automático';

  @override
  String get importDecimalSepDot => 'Punto (1234.56)';

  @override
  String get importDecimalSepComma => 'Coma (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Número ambiguo: elige un separador decimal';

  @override
  String get importWarnMultiMood =>
      'Algunos días tenían más de un registro de ánimo: solo se conservó el último del archivo.';

  @override
  String get coursesTitle => 'Cursos';

  @override
  String get coursesEmpty =>
      'Aún no hay cursos. Agrega el primero: una materia escolar, un curso en línea o un libro que estudias.';

  @override
  String get coursesEmptyCta => 'Agregar curso';

  @override
  String get booksAddCta => 'Agregar libro';

  @override
  String get booksEditTitle => 'Editar libro';

  @override
  String get courseFormAddTitle => 'Agregar curso';

  @override
  String get courseFormEditTitle => 'Editar curso';

  @override
  String get courseFormFieldName => 'Nombre';

  @override
  String get courseFormFieldPlatform => 'Plataforma (opcional)';

  @override
  String get courseFormFieldStartDate => 'Fecha de inicio';

  @override
  String get courseFormFieldEndDate => 'Fecha de fin (opcional)';

  @override
  String get courseFormFieldProgress => 'Progreso (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL del certificado (opcional)';

  @override
  String get courseFormSave => 'Guardar';

  @override
  String get courseFormValidationNameRequired => 'El nombre es obligatorio';

  @override
  String get courseFormValidationCertificateUrl =>
      'Ingresa un enlace válido que comience con http:// o https://';

  @override
  String get courseFormValidationEndDate =>
      'La fecha de fin no puede ser anterior a la de inicio';

  @override
  String get courseTypeSchool => 'Escuela';

  @override
  String get courseTypeOnline => 'En línea';

  @override
  String get courseTypeSelfStudy => 'Autoestudio';

  @override
  String get courseTypeBook => 'Libro';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Abrir certificado';

  @override
  String get coursesDeleteConfirmTitle => '¿Eliminar curso?';

  @override
  String get coursesDeleteConfirmBody => 'No se puede deshacer.';

  @override
  String get coursesDeleteConfirmConfirm => 'Eliminar';

  @override
  String get coursesDeleteConfirmCancel => 'Cancelar';

  @override
  String get daySummaryPrefix => 'Hoy:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lecciones',
      one: '1 lección',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos',
      one: '1 entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'No pudimos confirmar tu suscripción';

  @override
  String get entitlementRepairBody =>
      'No pudimos verificar esta suscripción para tu cuenta. Inicia sesión en la cuenta de LifeOS que usaste para comprar y vuelve a intentarlo. Si el problema continúa, contacta a soporte.';

  @override
  String get entitlementRepairAction => 'Reintentar verificación';

  @override
  String get entitlementRepairBusy => 'Verificando…';

  @override
  String get providerKeysTitle => 'Claves de proveedores';

  @override
  String get providerKeysSubtitle =>
      'Administra el acceso a proveedores protegido en el dispositivo';

  @override
  String get providerStateNotConfigured => 'Sin configurar';

  @override
  String get providerStateStoredUnverified => 'Guardada sin verificar';

  @override
  String get providerStateActiveVerified => 'Activa y verificada';

  @override
  String get providerStateAccessDisabled => 'Acceso desactivado';

  @override
  String get providerStateStorageUnavailable => 'Almacenamiento no disponible';

  @override
  String get providerKeyFieldLabel => 'Clave del proveedor';

  @override
  String get providerSaveUnverified => 'Guardar sin verificar';

  @override
  String get providerVerify => 'Verificar';

  @override
  String get providerRemoveKey => 'Eliminar clave';

  @override
  String get providerKeyRemoved => 'Clave eliminada';

  @override
  String get providerKeyRemovalIncomplete =>
      'Acceso al proveedor desactivado; eliminación segura incompleta';

  @override
  String get v6AppearanceTitle => 'Apariencia';

  @override
  String get v6ReduceGlass => 'Reducir efecto de cristal';

  @override
  String get v6ReduceGlassHelp =>
      'Usa superficies opacas para facilitar la lectura.';

  @override
  String get v6ReduceMotion => 'Reducir movimiento';

  @override
  String get v6AppearanceSaveFailed =>
      'No se pudo guardar la preferencia. Inténtalo de nuevo.';

  @override
  String get v6DailyFlow => 'Flujo diario';

  @override
  String get v6Mood => 'Ánimo';

  @override
  String v6OpenArea(String area) {
    return 'Herramientas de $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Agregar un registro en $area';
  }

  @override
  String get v6RecordsUnavailable => 'No se pudieron cargar los registros';

  @override
  String get v6TodayRecords => 'Registros de hoy';

  @override
  String get v6Pending => 'Recordatorios pendientes';

  @override
  String get v6JournalFocus => 'Agregar una nota';

  @override
  String get v6Tasks => 'Tareas';

  @override
  String get v6Inventory => 'Inventario';

  @override
  String get v6Study => 'Estudio';

  @override
  String get v6NoRecords => 'Aún no hay registros';

  @override
  String get nightBootPreparing => 'Preparando tu espacio de trabajo…';

  @override
  String get nightBootMigrating => 'Actualizando datos locales…';

  @override
  String get nightBootMigrationHint => 'Esto puede tardar unos segundos.';

  @override
  String get nightBootSecurity => 'Preparando almacenamiento seguro…';

  @override
  String get nightBootKeepOpen => 'Mantén LifeOS abierto.';

  @override
  String get todayCaptureUncertain =>
      'Es posible que se hayan guardado algunas entradas. Revisa tus registros antes de ingresar una captura corregida. Este borrador no se enviará de nuevo.';

  @override
  String get todayCaptureBeforeWriteError =>
      'No se pudo abrir la confirmación. No se guardó nada; tu borrador está listo para reintentar.';

  @override
  String get brainZReportPreviewTitle => 'Revisar antes de guardar';

  @override
  String get brainZReportPreviewBody =>
      'No se guardó nada. Revisa las cantidades y selecciona las nuevas mediciones que quieras guardar. Las mediciones existentes y las entradas de Hoy no cambiarán.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Ya hay una medición registrada para este día. Se conserva y no se agregará de nuevo.';

  @override
  String get brainZReportRejected =>
      'Algunas mediciones tienen unidades no compatibles o datos contradictorios y se omitieron. Revísalas en la entrada original.';

  @override
  String get brainZReportConfirmSelected => 'Guardar mediciones seleccionadas';

  @override
  String get brainZReportDiscardPreview => 'Descartar vista previa';

  @override
  String get brainZReportUndoSaved => 'Deshacer este guardado';

  @override
  String get brainZReportUndoScope =>
      'Puedes deshacer este guardado mientras esta pantalla siga abierta y los registros no hayan cambiado.';

  @override
  String get brainZReportReviewFailed =>
      'No se pudo completar el guardado o deshacerlo. Los datos existentes se conservaron. Revisa de nuevo; si cambiaron los registros, consúltalos en su entrada original.';

  @override
  String get brainZReportSaveUndone =>
      'Se deshizo este guardado. Tus registros anteriores no cambiaron.';

  @override
  String get aiGatewayTitle => 'IA EN LÍNEA';

  @override
  String get aiGatewayDescription =>
      'La IA en línea requiere autorización separada para cada texto. Solo se envía al proveedor de IA el texto que autorizas; si no usas la IA, no se comparte nada. El servidor controla los límites diarios y la disponibilidad. El registro manual funciona sin IA.';

  @override
  String get aiGatewayStatusAvailable => 'La IA en línea está disponible.';

  @override
  String get aiGatewayStatusUnavailable =>
      'La IA en línea no está disponible actualmente.';

  @override
  String get aiGatewayUnavailable =>
      'La IA no está disponible o tu sesión necesita atención. Tu texto se conservó. Puedes usar el registro manual.';

  @override
  String get aiGatewayPaused =>
      'La IA está en pausa por nuestra parte durante un tiempo. Tu texto se conservó y no se contó nada. Puedes usar la entrada manual.';

  @override
  String get aiGatewayLimit =>
      'Se alcanzó el límite de uso de IA. Tu texto se conservó. El registro manual sigue disponible.';

  @override
  String get aiShareTitle => '¿Compartir este texto con la IA?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'LifeOS enviará este texto, a través de su servidor, a $provider, modelo $model, para convertirlo en registros que puedas revisar o para responder tu pregunta. El texto puede incluir información de salud u otra información personal sensible que escribiste, y se transferirá a Estados Unidos y se procesará allí. No se agregan otros registros, audios ni fotos. LifeOS no guarda el texto ni la respuesta de la IA en su servidor; Anthropic los conserva según sus términos comerciales. Según los términos comerciales de Anthropic, no se usan para entrenar modelos. Una vez enviado, el texto no se puede recuperar. Límite diario: $limit solicitudes de IA. Revisa el texto de abajo.';
  }

  @override
  String get aiShareSend => 'Acepto, enviar';

  @override
  String get aiShareConsentLabel =>
      'Doy mi consentimiento explícito para que Anthropic procese este texto en EE. UU. para esta solicitud, incluida cualquier información de salud.';

  @override
  String get aiSharePrivacyLink => 'Política de privacidad';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (EE. UU.)';

  @override
  String get aiAnswerQuestionOnly =>
      'Basado solo en tu pregunta. Tu historial guardado no se compartió.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Los montos de esta respuesta no provienen de tus registros y pueden ser incorrectos. Usa “Preguntar a mis registros” para tus propios datos.';

  @override
  String get aiGatewayReviewRequired =>
      'Se desconoce el resultado anterior de la IA. Tu texto se conserva. Podrás enviar una nueva solicitud de IA en unos diez minutos. Puedes seguir agregando registros manualmente.';

  @override
  String get aiGatewayNotRetryable =>
      'Se desconoce el resultado anterior de este texto, por lo que todavía no se puede reenviar. Tu texto se conserva. Inténtalo de nuevo en unos diez minutos o agrega el registro manualmente.';

  @override
  String get aiGatewayModelRefused =>
      'La IA no respondió a esta solicitud. Tu texto se conservó.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'No se pudo usar la respuesta de la IA. Tu texto se conservó; puedes intentarlo de nuevo más tarde.';

  @override
  String get supportSummaryTitle => 'Resumen para soporte';

  @override
  String get supportSummaryDescription =>
      'Revisa el resumen antes de copiarlo. Incluye la versión de la aplicación y de la compilación, el sistema operativo, la fecha y hora de generación en UTC, la versión del esquema de datos y los códigos de estado de sincronización guardados. Los valores faltantes quedan como desconocidos. Se excluyen los registros y el contenido personal. No se envía nada automáticamente.';

  @override
  String get supportSummaryGenerate => 'Crear resumen';

  @override
  String get supportSummaryRefresh => 'Actualizar resumen';

  @override
  String get supportSummaryCopy => 'Copiar resumen';

  @override
  String get supportSummaryCopied => 'Resumen copiado';

  @override
  String get supportSummaryCopyFailed =>
      'No se pudo copiar el resumen. Inténtalo de nuevo.';

  @override
  String get supportSummaryGenerateFailed =>
      'No se pudo crear el resumen. Inténtalo de nuevo.';

  @override
  String get legalPrivacyS4P2 =>
      'El diario por voz y Z-Report pueden usar el reconocimiento de voz del sistema. Según tu dispositivo, sistema operativo y configuración, el proveedor del servicio de voz puede procesar el audio a través de una red. No se garantizan la disponibilidad ni el procesamiento exclusivo en tu dispositivo. Puedes elegir escribir en su lugar.';

  @override
  String get healthPss10CollectionPaused =>
      'Los nuevos cuestionarios PSS-10 no están disponibles temporalmente mientras se revisan los permisos de uso del cuestionario y las versiones en cada idioma. Los registros existentes no han cambiado. El resto del seguimiento del estrés sigue disponible.';

  @override
  String get financeManualPendingNotice =>
      'Es posible que un registro anterior esté incompleto. Reanúdalo o elige “Finanzas · Nueva transacción” para iniciar un registro por separado.';

  @override
  String get financeManualResumeButton => 'Reanudar registro';

  @override
  String get settingsReauthTitle => 'Vuelve a iniciar sesión por tu seguridad';

  @override
  String get settingsReauthBody =>
      'Para eliminar tu cuenta, tu último inicio de sesión debe ser de los últimos 10 minutos. Vuelve a iniciar sesión con esta cuenta. Tu cuenta no se eliminó.';

  @override
  String get settingsReauthButton => 'Volver a iniciar sesión';

  @override
  String get settingsReauthButtonSemantics =>
      'Volver a iniciar sesión para continuar con la eliminación de tu cuenta';

  @override
  String get settingsReauthCancelled =>
      'No se completó el inicio de sesión. Tu cuenta no se eliminó.';

  @override
  String get settingsReauthOtherAccount =>
      'Iniciaste sesión con otra cuenta, así que la eliminación no continuó. No se eliminó ninguna cuenta.';

  @override
  String get settingsReauthStillRequired =>
      'No se pudo confirmar que tu inicio de sesión sea reciente. Tu cuenta no se eliminó. Vuelve a intentarlo.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'En este momento no se puede verificar una eliminación segura y específica de esta cuenta. No se han eliminado la cuenta ni los registros locales.';

  @override
  String get todayStressComputationHeader =>
      'ÍNDICE DE ESTRÉS — CÓMO SE CALCULA\n\nPuntaje = Σ (peso × valor normalizado) × 100';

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
    return '▸ $name$suffix\n   Valor bruto: $raw\n   $formula\n   Normalizado: $normalized\n   Peso: $weight\n   Contribución: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Total = $total\nPuntaje = $score/100 ($level)\n\nReferencias\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Salud: $details';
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
    return '$value ml de agua';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h de sueño';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min de cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'entrenamiento ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Inversión';

  @override
  String get aiSummaryTxWithdraw => 'Retiro';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Estudio: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Alineación: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ No se entendió: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'prom.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Edad';

  @override
  String get healthCardioFactorSystolic => 'Presión arterial sistólica';

  @override
  String get healthCardioFactorTotalCholesterol => 'Colesterol total';

  @override
  String get healthCardioFactorMaleSex => 'Sexo masculino';

  @override
  String get healthCardioFactorSmoking => 'Tabaquismo actual';

  @override
  String get receiptScanAction => 'Escanear recibo';

  @override
  String get receiptScanRationaleTitle => 'Escanear un recibo';

  @override
  String get receiptScanRationaleBody =>
      'La cámara se abre solo para este escaneo. El recibo se lee en tu dispositivo; la imagen no se guarda ni se envía a ningún lugar. El importe, la fecha y el comercio que encuentre se muestran para que los confirmes.';

  @override
  String get receiptScanContinue => 'Continuar';

  @override
  String get receiptScanCancel => 'Cancelar';

  @override
  String get receiptScanUnavailable =>
      'El escaneo de recibos no está disponible ahora. Puedes escribir el importe.';

  @override
  String get receiptScanNoTotal =>
      'No se encontró un total en este recibo. Inténtalo de nuevo con el recibo completo a la vista o escribe el importe.';

  @override
  String get receiptScanFallbackLabel => 'Recibo';

  @override
  String receiptScanSheetDated(String date) {
    return 'Fecha del recibo: $date. La imagen se leyó en tu dispositivo y no se guardó.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'El recibo no tiene una fecha clara; se guardará el $date. La imagen se leyó en tu dispositivo y no se guardó.';
  }

  @override
  String get mcpSettingsTitle => 'Conecta tu cliente de IA';

  @override
  String get mcpSettingsSub =>
      'Acceso de solo lectura para tu propia app de IA';

  @override
  String get mcpIntro =>
      'Da a tu propia app de IA (Claude, ChatGPT y otras) acceso de solo lectura a un resumen de las categorías que elijas.';

  @override
  String get mcpConsent =>
      'Con esta conexión, un resumen de las categorías que elijas se guarda cifrado en el servidor. Cuando tu cliente de IA pregunta, el servidor lo abre solo en ese momento y no lo guarda. Cualquiera con el token puede leer este resumen; no lo compartas.';

  @override
  String get mcpLabelField => 'Nombre de la conexión';

  @override
  String get mcpCategoriesLabel => 'Categorías';

  @override
  String get mcpCategoryOffHint => 'Desactivada en la memoria del mentor';

  @override
  String get mcpDurationLabel => 'Duración';

  @override
  String mcpDurationDays(int days) {
    return '$days días';
  }

  @override
  String get mcpCreate => 'Crear conexión';

  @override
  String get mcpNoCategory => 'Elige al menos una categoría.';

  @override
  String get mcpTokenOnceTitle => 'Copia tu token ahora';

  @override
  String get mcpTokenOnceBody =>
      'Este token no se volverá a mostrar. Cualquiera que lo tenga puede leer el resumen; no lo compartas.';

  @override
  String get mcpCopy => 'Copiar';

  @override
  String get mcpCopied => 'Copiado';

  @override
  String get mcpDone => 'Listo';

  @override
  String get mcpConnections => 'Tus conexiones';

  @override
  String mcpExpires(String date) {
    return 'Termina el $date';
  }

  @override
  String get mcpRevoked => 'Revocada';

  @override
  String get mcpRevoke => 'Revocar';

  @override
  String get mcpAccessLog => 'Registro de acceso';

  @override
  String get mcpAccessLogEmpty => 'Aún no hay accesos.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    return '$tool · $category · $count elementos';
  }

  @override
  String get mcpUnavailable => 'El servidor de conexión aún no está listo.';

  @override
  String get mcpApproveTitle => 'Solicitud de acceso';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client pide leer un resumen de tus registros. La respuesta va a $host.';
  }

  @override
  String get mcpPeriodLabel => 'Datos de los últimos';

  @override
  String get mcpApproveSample => 'Muestra de lo que recibe';

  @override
  String get mcpApproveSampleEmpty =>
      'No hay nada en estas áreas para este período.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Lo que se comparte, día a día: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'También los patrones encontrados entre ellos en este período.';

  @override
  String get mcpApproveSampleFailed =>
      'No se pudo preparar el resumen, así que ahora no se puede compartir nada.';

  @override
  String mcpApproveEnds(String client) {
    return 'El acceso termina 15 minutos después de que $client lo recoja, y de inmediato si lo revocas.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Los datos de Apple Health o Health Connect nunca se comparten.';

  @override
  String get mcpApproveIrreversible =>
      'Lo que la app ya leyó no se puede deshacer.';

  @override
  String get mcpApproveAllow => 'Permitir';

  @override
  String get mcpApproveDeny => 'Rechazar';

  @override
  String mcpApproveDone(String client) {
    return 'Acceso concedido. Puedes volver a $client.';
  }

  @override
  String get mcpApproveRefused =>
      'No se puede responder a esta solicitud: la app que la envió no es conocida o el enlace está incompleto.';

  @override
  String get mcpApproveConsent =>
      'Primero permite el acceso de apps externas en tu configuración de privacidad.';

  @override
  String get mcpServerAddress => 'Dirección para tu app de IA';

  @override
  String get mcpServerAddressHint =>
      'Agrega esta dirección en tu app de IA. Luego pedirá aquí tu aprobación cada vez.';

  @override
  String get aiReportEmailAction => 'Enviar al soporte por correo';

  @override
  String get aiReportIncludeAnswer => 'Incluir el texto de la respuesta';

  @override
  String get aiReportEmailSubject => 'Reporte de respuesta de IA de LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'No se encontró una app de correo. Escribe a $email.';
  }

  @override
  String get crisisTitle => 'No estás solo';

  @override
  String get crisisBody =>
      'Gracias por escribir esto. LifeOS no puede ayudar en una emergencia y este texto no se envió a la IA. Si estás en peligro inmediato, llama a tu número de emergencias local. Abajo puedes encontrar una línea de ayuda gratuita y confidencial en tu país.';

  @override
  String get crisisFindHelpline => 'Buscar una línea de ayuda';

  @override
  String get crisisClose => 'Cerrar';

  @override
  String get settingsRowCoachingTitle => 'Acompañamiento';

  @override
  String get settingsRowCoachingSub => 'Elige el tono del acompañamiento';

  @override
  String get settingsRowMemoryTitle => 'Memoria';

  @override
  String get settingsRowMemorySub =>
      'Lo que LifeOS recuerda de tus registros confirmados';

  @override
  String get settingsMemoryHeroNoAi => 'Lo que LifeOS recuerda.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Todavía no hay una relación constante entre $a y $b en tus registros.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Chat temporal: el servidor de LifeOS no guarda este texto ni una huella de él. Para tu límite diario de IA guarda solo, de esta solicitud, la cuenta, el identificador, la sesión, la hora, el tipo, el plan, la lista de precios, la longitud en tokens, el costo y si terminó.';

  @override
  String dataGoesTo(String places) {
    return 'Adónde va: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'este teléfono';

  @override
  String get dataPlaceLifeosServer => 'el servidor de LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, el proveedor de la IA en línea';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'a través del servidor de LifeOS a la IA en línea, solo en un texto que apruebas cada vez';

  @override
  String get dataPlaceCrashService =>
      'Sentry, el servicio de informes de fallos';

  @override
  String get dataPlaceExternalTool =>
      'la herramienta de IA externa que conectas';

  @override
  String get aiMadeTag => 'Hecho por IA';

  @override
  String get dataPlaceSpeechService =>
      'el servicio de reconocimiento de voz del teléfono, que puede procesar tu voz en línea';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'el proveedor de la IA en línea, nombrado antes de cada envío';

  @override
  String get mcpConsentNeeded =>
      'El acceso de IA externa está desactivado, así que no se envió nada. Actívalo primero en Permisos.';

  @override
  String aiShareHistoryNote(int count) {
    return 'También se envían como contexto los últimos $count mensajes de este chat (tus preguntas y las respuestas de la IA). LifeOS no los guarda en su servidor.';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Basado solo en este chat. Tus registros guardados no se compartieron.';

  @override
  String get brainChatNew => 'Nuevo chat';

  @override
  String get brainChatDeviceOnly =>
      'Este chat solo se mantiene en la memoria de este dispositivo. No se guarda ni se sincroniza.';

  @override
  String get xferFeatureName => 'Estoy cambiando de teléfono';

  @override
  String get xferNewPhoneEntry =>
      'Tengo una copia de seguridad de mi teléfono anterior';

  @override
  String get xferSettingsSub =>
      'Traslade sus datos a un teléfono nuevo con un archivo cifrado';

  @override
  String get xferExportIntro =>
      'Se crea un archivo cifrado con sus datos y un código. Pase el archivo a su teléfono nuevo e ingrese allí el código. Nada sale de este teléfono a menos que usted comparta el archivo.';

  @override
  String get xferExportCreate => 'Crear archivo de traslado';

  @override
  String get xferExportWorking => 'Preparando su archivo…';

  @override
  String get xferExportCodeTitle => 'Su código de traslado';

  @override
  String get xferExportCodeNote =>
      'Anote este código o guárdelo en un lugar seguro. El archivo no se puede abrir sin él, y la app no lo guarda. No envíe el código junto con el archivo.';

  @override
  String get xferExportShare => 'Compartir el archivo';

  @override
  String xferExportErrKeys(String contact) {
    return 'No se pudo leer la clave de seguridad de este teléfono, por lo que no se empaquetó nada. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'No se pudieron abrir sus datos para empaquetarlos. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'En este momento no se pudo hacer una copia coherente de sus datos. No se cambió nada. Cierre las demás apps e inténtelo de nuevo.';

  @override
  String get xferExportErrVerify =>
      'No se pudo verificar la copia, por lo que no se creó ningún archivo. No se cambió nada. Inténtelo de nuevo.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Este teléfono tiene un archivo de datos que esta versión no puede empaquetar de forma segura, por lo que no se creó el archivo de traslado: un archivo con datos faltantes sería peor que ninguno. Sus datos en este teléfono no se tocaron. Comuníquese con $contact y le ayudaremos a trasladarlos.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'No se pudo crear el archivo de traslado. No se cambió nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferContactSupport => 'Comunicarse con soporte';

  @override
  String get xferRestoreIntro =>
      'Elija el archivo de traslado que creó en su teléfono anterior e ingrese su código. Esto solo funciona en un teléfono que aún no tiene datos de LifeOS.';

  @override
  String get xferRestorePickFile => 'Elegir archivo de traslado';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Archivo: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Código de traslado';

  @override
  String get xferRestoreStart => 'Trasladar mis datos a este teléfono';

  @override
  String get xferRestoreWorking =>
      'Revisando el archivo y trasladando sus datos…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Eso no parece un código de traslado. Revíselo e inténtelo de nuevo.';

  @override
  String get xferRestoreErrWrong =>
      'El código es incorrecto o el archivo está dañado. No se cambió nada en este teléfono. Revise el código y el archivo.';

  @override
  String get xferRestoreErrNotPackage =>
      'Este no es un archivo de traslado de LifeOS. No se cambió nada.';

  @override
  String get xferRestoreErrNewer =>
      'Este archivo fue creado con una versión más reciente de LifeOS. Actualice la app en este teléfono e inténtelo de nuevo. No se cambió nada.';

  @override
  String get xferRestoreErrDamaged =>
      'El archivo está incompleto o dañado. Cópielo de nuevo desde el teléfono anterior. No se cambió nada.';

  @override
  String get xferRestoreErrHasData =>
      'Este teléfono ya tiene datos de LifeOS, por lo que no se reemplazó nada. El traslado de datos solo funciona hacia un teléfono sin datos.';

  @override
  String get xferRestoreErrStorage =>
      'No se pudo leer el almacenamiento seguro del teléfono en este momento. No se cambió nada. Inténtelo de nuevo en un momento.';

  @override
  String get xferRestoreErrPlacement =>
      'El traslado de sus datos se interrumpió. Sus archivos están a salvo. Cierre LifeOS por completo y vuelva a abrirlo; continuará.';

  @override
  String get xferRestoreErrPending =>
      'Ya hay un traslado en curso. Cierre LifeOS por completo y vuelva a abrirlo para continuarlo.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'No se pudieron trasladar sus datos. No se eliminó nada. Inténtelo de nuevo; si sigue ocurriendo, comuníquese con $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Sus datos están en este teléfono';

  @override
  String get xferRestoreDoneBody =>
      'Cierre LifeOS por completo y vuelva a abrirlo para continuar.';

  @override
  String get xferRestoreAsideNote =>
      'Los archivos de este teléfono que no se pudieron leer se guardaron aparte, no se eliminaron.';

  @override
  String get xferResumeFailedTitle => 'El traslado se interrumpió';

  @override
  String get xferResumeFailedBody =>
      'LifeOS no pudo terminar de trasladar sus datos. No se eliminó nada. Puede intentarlo de nuevo, o abandonar este traslado y abrir la app normalmente.';

  @override
  String get xferResumeAbandon => 'Abandonar este traslado';

  @override
  String get xferLegacyTitle => 'Copias de seguridad antiguas sin cifrar';

  @override
  String xferLegacyBody(int count) {
    return 'Archivos de copia de seguridad antiguos de versiones anteriores: $count. Están guardados en este teléfono sin cifrado y contienen registros como texto sin formato.';
  }

  @override
  String get todayPriorityTitle => 'Requiere atención';

  @override
  String get todayPriorityWhyNow => 'Por qué ahora';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$kind: atrasado hace $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: hoy';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: mañana';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$kind: en $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'La garantía termina hoy';

  @override
  String get todayPriorityWarrantyTomorrow => 'La garantía termina mañana';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'La garantía termina en $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Lo que escribiste';

  @override
  String get todayPrioritySheetType => 'Tipo';

  @override
  String get todayPrioritySheetDate => 'Fecha';

  @override
  String get todayPrioritySheetSource => 'Fuente';

  @override
  String get todayPrioritySheetConfirmed => 'Confirmado el';

  @override
  String get todayPrioritySourceUserManual => 'Escrito por ti';

  @override
  String get todayPrioritySourceImportCsv => 'Importación CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Datos de salud';

  @override
  String get todayPrioritySourceCalendar => 'Calendario';

  @override
  String get todayPrioritySourcePhotoOcr => 'Escaneo de foto';

  @override
  String get todayPrioritySourceParsedAi => 'Leído de tu texto';

  @override
  String xferLegacyHint(String feature) {
    return '¿Quiere conservar una copia? Primero cree un archivo cifrado con “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Eliminarlos';

  @override
  String get xferLegacyKeep => 'Conservar por ahora';

  @override
  String get xferLegacyConfirmTitle =>
      '¿Eliminar los archivos de copia de seguridad antiguos?';

  @override
  String get xferLegacyConfirmBody =>
      'Se eliminarán de este teléfono y no se podrán recuperar.';

  @override
  String get xferLegacyDeleted =>
      'Archivos de copia de seguridad antiguos eliminados.';

  @override
  String get xferLegacyShared =>
      'Estos archivos también pueden contener registros de otras personas que hayan usado la aplicación en este teléfono.';

  @override
  String get xferLegacyOnlyCopy =>
      'Uno de estos archivos puede contener registros que no están en la aplicación. Si lo eliminas, esos registros se perderán para siempre.';

  @override
  String get xferLegacyReview => 'Revisar';

  @override
  String get xferLegacyDeleteFailed =>
      'No se pudieron eliminar los archivos de copia de seguridad antiguos. Inténtelo de nuevo.';

  @override
  String get xferDeviceBackupNotice =>
      'La copia de seguridad de su teléfono (iCloud o Google) no incluye sus datos de LifeOS. Antes de cambiar de teléfono, cree aquí un archivo de traslado. Las líneas del diario de gratitud aún no están en ese archivo.';

  @override
  String xferBackupNotice(String feature) {
    return 'Ya no se crean copias de seguridad nuevas en texto sin formato. Para respaldar o trasladar sus datos, use “$feature” en Configuración.';
  }

  @override
  String get memoryAskEntry => 'Preguntar a mis registros';

  @override
  String get memoryAskHint => 'p. ej. ¿Qué facturas vencían el mes pasado?';

  @override
  String get memoryAskSend => 'Preguntar';

  @override
  String get memoryNotUnderstood =>
      'No lo he entendido. Puedes preguntar cosas como:';

  @override
  String get memoryExampleBill => '¿Qué facturas vencían el mes pasado?';

  @override
  String get memoryExampleWarranty =>
      '¿Tengo alguna garantía a punto de vencer?';

  @override
  String get memoryExampleAppointment => '¿Tengo citas esta semana?';

  @override
  String get memoryUnreadable =>
      'Ahora mismo no he podido leer tus registros, así que no puedo responder. Inténtalo más tarde.';

  @override
  String get memoryUnsupported =>
      'Todavía no puedo responder eso con tus registros. Los gastos, ingresos, totales y datos de salud no están incluidos.';

  @override
  String get memoryTopicBill => 'factura';

  @override
  String get memoryTopicAppointment => 'cita';

  @override
  String get memoryTopicWarranty => 'garantía';

  @override
  String get memoryPeriodAll => 'Todas las fechas';

  @override
  String get memoryPeriodToday => 'Hoy';

  @override
  String get memoryPeriodTomorrow => 'Mañana';

  @override
  String get memoryPeriodThisWeek => 'Esta semana';

  @override
  String get memoryPeriodLastWeek => 'La semana pasada';

  @override
  String get memoryPeriodThisMonth => 'Este mes';

  @override
  String get memoryPeriodLastMonth => 'El mes pasado';

  @override
  String get memoryPeriodUpcoming => 'Próximamente (de hoy a 30 días después)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Próximos $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Últimos $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Periodo: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n registros de $topic',
      one: '1 registro de $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Sí';

  @override
  String memoryNoneInRange(String topic) {
    return 'No tienes registros de $topic confirmados en este periodo.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Aún no has confirmado ningún registro de $topic, así que no lo sé.';
  }

  @override
  String get memoryLimitsTitle => 'Límites';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Solo se cuentan los registros que confirmaste.';

  @override
  String get memoryLimitBillNoPayment =>
      'Las facturas no guardan el estado de pago, así que no puedo decir cuáles se pagaron.';

  @override
  String get memoryLimitWarrantyEnd =>
      'La fecha guardada de una garantía se trata como su fecha de fin.';

  @override
  String get memorySourcesTitle => 'Registros de origen';

  @override
  String get memoryItemAmount => 'Importe';

  @override
  String get settingsStreakShowTitle => 'Mostrar rachas';

  @override
  String get settingsStreakShowSub =>
      'Desactivado por defecto. Un solo día perdido no rompe una racha.';

  @override
  String get settingsStreakPauseTitle => 'Pausar rachas';

  @override
  String get settingsStreakPauseSub =>
      'Los días en pausa ni rompen ni cuentan para tu racha. Desactiva para reanudar.';

  @override
  String get todayFocusTitle => 'Prioridades de Hoy';

  @override
  String get todayFocusSub => 'Elige qué va primero en Hoy';

  @override
  String get todayFocusIntro =>
      'Elige qué quieres ver primero en Hoy. Si lo dejas vacío, Hoy usa el orden general.';

  @override
  String get todayFocusAreaBills => 'Facturas';

  @override
  String get todayFocusAreaAppointments => 'Citas';

  @override
  String get todayFocusAreaWarranties => 'Garantías';

  @override
  String get todayFocusGeneralHint =>
      'Sin selección: Hoy usa el orden general.';

  @override
  String get todayFocusSave => 'Guardar';

  @override
  String get todayFocusSaved => 'Prioridades guardadas';

  @override
  String get todayFocusOnbTitle => '¿Qué debe destacar Hoy? (opcional)';

  @override
  String get nehirAxisPast => 'Pasado';

  @override
  String get nehirAxisNow => 'Ahora';

  @override
  String get nehirAxisFuture => 'Próximamente';

  @override
  String get nehirAxisDayEnd => 'Fin del día';

  @override
  String get nehirAxisTimed => 'Con hora';

  @override
  String nehirTomorrowRows(int n) {
    return 'Mañana · $n elementos';
  }

  @override
  String get nehirTomorrowNone => 'Mañana · nada planificado';

  @override
  String get nehirEmptyPlan => 'Nada planificado para hoy.';

  @override
  String get nehirSaySomething => 'Puedes decir:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => '¿Algún dispositivo cuya garantía vence pronto?';

  @override
  String get nehirMood => 'Estado de ánimo';

  @override
  String get nehirJournalHint => 'Diario… ¿qué tienes en mente?';

  @override
  String get nehirJournalSave => 'Guardar';

  @override
  String get nehirJournalSaved => 'Diario guardado';

  @override
  String get nehirJournalReadOnly =>
      'El diario solo se escribe hoy; este día es de solo lectura.';

  @override
  String get nehirJournalNone => 'No hay diario para este día.';

  @override
  String get nehirMore => 'Más';

  @override
  String get nehirArchive => 'Archivo — días pasados';

  @override
  String get nehirPrograms => 'Programas';

  @override
  String get nehirAiJournal => 'Diario con IA';

  @override
  String get nehirZReport => 'Informe Z';

  @override
  String get nehirQuickTooltip => 'Registro rápido';

  @override
  String get nehirQuickTitle => 'Registro rápido';

  @override
  String get nehirQuickNote =>
      'Entrada manual. Vía principal: cuenta o pregunta.';

  @override
  String get nehirSummaryTitle => 'Resumen del día';

  @override
  String get nehirSummaryNone => 'No hay nada registrado este día.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rutinas: $done de $total completadas';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Registros confirmados: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Agua: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Agua';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'El agua solo se puede añadir hoy.';

  @override
  String get nehirJumpTomorrow => 'Mañana';

  @override
  String get nehirJumpNextWeek => 'Próxima semana';

  @override
  String get nehirJumpNextMonth => 'Próximo mes';

  @override
  String get nehirJumpClose => 'Cerrar';

  @override
  String get nehirPrevMonth => 'Mes anterior';

  @override
  String get nehirNextMonth => 'Mes siguiente';

  @override
  String get nehirPrevWeek => 'Semana anterior';

  @override
  String get nehirNextWeek => 'Semana siguiente';

  @override
  String get nehirWeeklySummary => 'Resumen semanal';

  @override
  String get nehirMonthlyDigest => 'Resumen mensual';

  @override
  String get nehirCellToday => 'hoy';

  @override
  String get nehirAmendKeepsOld =>
      'El valor anterior queda en el historial de ediciones.';

  @override
  String get nehirAmendSaved =>
      'Corrección guardada; el valor anterior está en el historial.';

  @override
  String get nehirAmendFailed =>
      'No se pudo guardar la corrección; el registro no cambió.';

  @override
  String get nehirAmendNotForKind =>
      'Los registros de mediciones y finanzas también se escriben en otras pantallas, por eso no se pueden corregir aquí; edítalos en la pantalla correspondiente.';

  @override
  String get nehirAmendFuture =>
      'Un registro completado (recibo) no se puede mover a una fecha futura.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones hoy',
      one: '1 transacción hoy',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros de salud hoy',
      one: '1 registro de salud hoy',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas activas',
      one: '1 rutina activa',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Abre la pantalla del área existente; tus registros se quedan donde están.';

  @override
  String get importPdfFormatNote =>
      'Los estados de cuenta en PDF con texto seleccionable también se leen en tu dispositivo; los PDF escaneados no son compatibles.';

  @override
  String get importPdfNoText =>
      'No se encontró texto en este PDF. Puede ser un escaneo, y LifeOS no hace OCR.';

  @override
  String get importPdfNoRows =>
      'No se encontraron líneas con fecha y monto en este PDF.';

  @override
  String get importPdfEncrypted =>
      'Este PDF está protegido con contraseña o cifrado; quita la protección e inténtalo de nuevo.';

  @override
  String get importPdfUnreadable =>
      'No se pudo leer este PDF; el archivo podría estar dañado.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Este PDF tiene más de $max páginas; divídelo e inténtalo de nuevo.';
  }

  @override
  String get nehirChangesTitle => 'Cambios';

  @override
  String get nehirChangesPeriodLabel => 'Rango de tiempo';

  @override
  String get nehirChangesPeriodWeek => 'Última semana';

  @override
  String get nehirChangesPeriodMonth => 'Este mes';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días con registros en este rango',
      one: '1 día con registros en este rango',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Fuente: registros de mediciones';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fuente: $count días compartidos',
      one: 'Fuente: 1 día compartido',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted =>
      'Confianza: contada a partir de registros';

  @override
  String get nehirChangesConfStrong => 'Confianza: alta';

  @override
  String get nehirChangesConfCandidate => 'Confianza: candidata';

  @override
  String get nehirChangesRelationLabel => 'Posible relación (no causal)';

  @override
  String get nehirChangesNoDiff =>
      'Aún no hay comparación con el rango anterior; aquí solo se muestra lo que se puede contar a partir de los registros.';

  @override
  String get nehirChangesEmpty =>
      'No hay registros para mostrar en este rango. Aparecen aquí a medida que añades registros.';

  @override
  String get nehirChangesMismatchLabel => 'Inconsistencia';

  @override
  String get lifeStringsChatAdd => 'Añadir en el chat';

  @override
  String get lifeStringsChatReply => 'Responder en el chat';

  @override
  String get lifeStringsChatFix => 'Corregir en el chat';

  @override
  String get lifeStringsChatAsk => 'Preguntar en el chat';

  @override
  String get lifeStringsNotMedical => 'Esto no es un consejo médico.';

  @override
  String get lifeStringsNotInvestment => 'Esto no es un consejo de inversión.';

  @override
  String get lifeStringsCorrelationNote =>
      'Los patrones son correlaciones, no causas. No es un diagnóstico ni un consejo, solo una señal que vale la pena observar.';

  @override
  String get lifeStringsToday => 'Hoy';

  @override
  String get lifeStringsGoalsLabel => 'Metas de hoy';

  @override
  String get lifeStringsSearch => 'Buscar';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Tareas completadas: $pct %';
  }

  @override
  String get lifeStringsTasksName => 'Tareas diarias';

  @override
  String get lifeStringsWaterName => 'Agua';

  @override
  String get lifeStringsCaloriesIn => 'Calorías consumidas';

  @override
  String lifeStringsTasksValue(int done, int total) {
    return '$done / $total tareas';
  }

  @override
  String get lifeStringsRoutines => 'Rutinas';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total completadas';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Aún no hay rutinas.';

  @override
  String get lifeStringsTasksTitle => 'Tareas de hoy';

  @override
  String get lifeStringsDiscover => 'Descubrir';

  @override
  String lifeStringsAreaCount(int n) {
    return '$n áreas';
  }

  @override
  String get lifeStringsInsights => 'Perspectivas';

  @override
  String get lifeStringsPatternsTag => 'Patrón';

  @override
  String get lifeStringsInsightTag => 'Perspectiva';

  @override
  String get lifeStringsSuggestionTag => 'Sugerencia';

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
  String get financeForecastTitle => 'Próximos 30/90 días';

  @override
  String get financeForecastRowSub => 'Estimación a partir de tus registros';

  @override
  String get financeForecastRange30 => '30 días';

  @override
  String get financeForecastRange90 => '90 días';

  @override
  String get financeForecastLoad => 'Suscripciones y facturas';

  @override
  String get financeForecastIncome => 'Ingresos previstos';

  @override
  String get financeForecastVar => 'Gasto cotidiano estimado';

  @override
  String get financeForecastNet => 'Neto';

  @override
  String financeForecastSkipped(int count) {
    return 'Sin incluir en la estimación: $count (sin fecha o periodo utilizable)';
  }

  @override
  String get financeForecastEmptyTitle => 'Aún no hay nada que estimar';

  @override
  String get financeForecastEmptyBody =>
      'Añade suscripciones o ingresos con fecha de cobro y unos días de gastos, y aquí aparecerá una estimación.';

  @override
  String get financeForecastDisclaimer =>
      'Es una estimación, no una certeza. Se basa en tus registros guardados y en tus gastos pasados.';

  @override
  String get financeForecastError => 'No se pudo cargar la estimación.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Rango probable: de $low a $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Un rango basado en tus gastos cotidianos de los últimos 90 días. Es una estimación, la realidad puede variar.';

  @override
  String get chatClose => 'Cerrar chat';

  @override
  String get chatGuide =>
      'Escribe, di o fotografía lo que hiciste hoy; LifeOS lo registra. Aquí también puedes preguntar sobre tus registros.';

  @override
  String get chatHint => 'Mensaje';

  @override
  String get chatHintAiOff => 'Escribe ahora; se procesa después';

  @override
  String get chatAiOffTitle => 'La IA está desactivada ahora';

  @override
  String get chatAiOffBody =>
      'Guardé lo que escribiste como nota. Cuando la IA esté activada, la convertiré en un registro y te pediré tu aprobación.';

  @override
  String chatPending(int n) {
    return '$n nota(s) pendiente(s)';
  }

  @override
  String chatPendingReady(int n) {
    return 'La IA está activada. ¿Convierto tus $n nota(s) pendiente(s) en registros?';
  }

  @override
  String get chatProcessNow => 'Procesar ahora';

  @override
  String get chatAdd => 'Añadir';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatReceipt => 'Recibo';

  @override
  String get chatGallery => 'Galería';

  @override
  String get chatPhotoReceived =>
      'Recibí tu foto. Leer registros desde imágenes aún no está conectado; dime qué muestra y lo registro.';

  @override
  String get chatPhotoLost =>
      'No se pudo conservar una foto que elegiste antes de que se cerrara la app. Vuelve a elegirla si aún la necesitas.';

  @override
  String get chatTemporaryStart => 'Iniciar un chat temporal';

  @override
  String get chatTemporaryEnd => 'Terminar el chat temporal';

  @override
  String get chatTemporaryBanner =>
      'Chat temporal: cuando sales, no queda nada de él en este teléfono. Lo que guardas tú queda, sin estas palabras.';

  @override
  String get chatTemporaryToPhone =>
      'Tus palabras no van a nadie: solo se leen en este teléfono.';

  @override
  String get chatTemporaryToAi =>
      'Tus palabras van a la IA en línea solo cuando lo aceptas para cada mensaje. El servidor de LifeOS no guarda texto ni una huella de él; para tu límite diario guarda solo, de cada solicitud, la cuenta, el identificador, la sesión, la hora, el tipo, el plan, la lista de precios, la longitud en tokens, el costo y si terminó.';

  @override
  String get chatTemporaryNotKept =>
      'No se guardó: un chat temporal no guarda nada para después. Dilo de nuevo en un chat normal si quieres guardarlo.';

  @override
  String get chatVoiceStart => 'Dictar';

  @override
  String get chatVoiceStop => 'Dejar de escuchar';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatCandidates(int n) {
    return 'Encontré $n registro(s). Los guardaré cuando lo apruebes:';
  }

  @override
  String get chatApprove => 'Aprobar';

  @override
  String get chatFix => 'Editar';

  @override
  String chatApplied(int n) {
    return '$n registro(s) guardado(s).';
  }

  @override
  String get chatNothingApplied =>
      'No se pudo guardar nada. Tu texto sigue ahí; puedes intentarlo de nuevo.';

  @override
  String get chatFixHint => 'Edita el mensaje y envíalo de nuevo.';

  @override
  String get chatFixKeptPending =>
      'El cuadro tiene texto; tu nota pendiente se conservó.';

  @override
  String get chatDeleteNote => 'Eliminar nota';

  @override
  String get chatNoRecords =>
      'No pude convertirlo en un registro. ¿Puedes añadir un poco más de detalle?';

  @override
  String get chatThinking => 'Pensando…';

  @override
  String get chatUnknownRow => 'No se entendió';

  @override
  String get chatSaveFailed =>
      'No pude guardar la nota. Tu texto sigue ahí; inténtalo de nuevo.';

  @override
  String get chatTwinSkipped =>
      'Ya existe un registro similar; no se añadió de nuevo.';

  @override
  String get chatFailedBeforeWrite => 'No se pudo procesar. No se guardó nada.';

  @override
  String get chatKindWater => 'agua';

  @override
  String get chatKindSleep => 'sueño';

  @override
  String get chatKindExpense => 'gasto';

  @override
  String get chatKindIncome => 'ingreso';

  @override
  String get chatKindMood => 'ánimo';

  @override
  String get chatKindRecord => 'registro';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '\$120 supermercado';

  @override
  String get chatExampleIncome => '\$3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Necesito la cantidad exacta para registrarlo ($names). No se guardó ningún registro; ¿puedes escribirlo de nuevo con la cantidad? Ejemplo: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Escribiste: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'La redacción parece incierta (¿negada, pasada o futura?). Revisa el texto original y aprueba solo si es correcto.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (no se escribió unidad; se guarda como $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Valor de laboratorio: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: no se escribió valor';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: el número no es claro (¿separador decimal?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: la unidad no es $unit; no convierto unidades';
  }

  @override
  String chatAskLab(String parts) {
    return 'Un registro de laboratorio necesita un valor y una unidad claros. No se guardó nada. $parts. Ejemplo: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'mañana';

  @override
  String get chatTimingNoon => 'mediodía';

  @override
  String get chatTimingEvening => 'noche';

  @override
  String get chatMedKindSupplement => 'Suplemento';

  @override
  String get chatMedKindMedication => 'Medicamento';

  @override
  String get chatFreqWeekly => 'semanal';

  @override
  String get chatFreqDaily => 'diario';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plan de $kind: $name · $dose · $freq$timing · inicio: hoy';
  }

  @override
  String chatMedExists(String name) {
    return '$name ya está en tu plan; no se añadió de nuevo.';
  }

  @override
  String get chatHabitFreqDaily => 'a diario';

  @override
  String chatHabitFreqWeekly(int n) {
    return '$n días a la semana';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Nuevo hábito: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'El hábito $name ya existe; no se añadió de nuevo.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Hábito cumplido: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name ya está marcado hoy; no escribí nada.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nueva meta: $title · valor objetivo: $target · área: vida';
  }

  @override
  String chatGoalExists(String title) {
    return 'La meta $title ya está en el plan; no se añadió de nuevo.';
  }

  @override
  String get chatGoalNoPlan =>
      'No hay un plan trimestral activo; crea uno primero (p. ej., create 2026 Q4 plan). No escribí nada.';

  @override
  String get chatGoalPlanFull =>
      'El plan activo ya tiene 4 metas; no añadí otra.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plan trimestral: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'ene–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'abr–jun $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'jul–sep $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'oct–dic $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Ya existe un plan para $title (o uno que se solapa); no se añadió de nuevo.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Diario de gratitud (hoy, línea $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'El diario de gratitud de hoy ya tiene 3 líneas; no sobrescribí.';

  @override
  String get chatGratitudeExists =>
      'Esa línea ya está en el diario de gratitud de hoy; no se añadió de nuevo.';

  @override
  String chatMixedLife(String parts) {
    return 'Hay más de una entrada en un solo mensaje; no escribí ninguna. Envíalas por separado: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: no se escribió la dosis';
  }

  @override
  String get chatAskMedNoName => 'no se escribió el nombre';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: no se escribió la frecuencia (a diario / semanal)';
  }

  @override
  String get chatAskHabitNoName => 'no se escribió el nombre del hábito';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: ¿cuántos días a la semana (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'no encontré un hábito con ese nombre';

  @override
  String get chatAskGoalNoName => 'no se escribió el nombre de la meta';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: el valor objetivo no está escrito como un solo número (p. ej., 12 libros)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      '¿qué trimestre? (p. ej., create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'no se escribió el texto de gratitud (p. ej., gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Faltan algunos datos. No se guardó nada. $parts. Ejemplo: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: piensa en el último mes. Haré 10 preguntas; responde a cada una con un número del 0 al 4 o con las palabras ($scale). Escribe \"cancel\" para parar. Esto no es un diagnóstico ni una interpretación médica.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pregunta $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'No pude leer eso como una respuesta; no se guardó nada. Escribe un número del 0 al 4 o una de las opciones. Repito la misma pregunta.';

  @override
  String get chatPssCancelled => 'PSS-10 cancelado. No se guardó nada.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 completado. Total: $total/40. Lo guardaré cuando lo apruebes:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Ítem $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Total: $total/40 (los ítems 4, 5, 7 y 8 se puntúan al revés)';
  }

  @override
  String get chatEditKindMed => 'plan de medicamento/suplemento';

  @override
  String get chatEditKindHabit => 'hábito';

  @override
  String get chatEditKindGoal => 'meta';

  @override
  String get chatEditKindGratitude => 'línea de gratitud';

  @override
  String get chatEditKindWater => 'registro de agua';

  @override
  String get chatEditKindSleep => 'registro de sueño';

  @override
  String get chatEditKindExpense => 'registro de gasto';

  @override
  String get chatEditKindIncome => 'registro de ingreso';

  @override
  String get chatEditKindMood => 'registro de ánimo';

  @override
  String get chatEditKindLab => 'registro de laboratorio';

  @override
  String get chatEditKindPlan => 'plan trimestral';

  @override
  String get chatEditAnyKind => 'registro editable';

  @override
  String get chatEditBulk =>
      'No elimino en bloque. Nombra un registro (p. ej., “delete the last medication”) o borra todos los datos en Ajustes. No eliminé nada.';

  @override
  String get chatEditLastUntracked =>
      'El último registro que escribí es de un tipo que no puedo eliminar desde el chat (agua, sueño, gasto, ánimo, laboratorio…); no eliminé ningún otro. Elimínalo en su pantalla. No cambié nada.';

  @override
  String get chatEditMulti =>
      'Mencionaste más de un tipo; ¿cuál? Indica un solo tipo. No cambié nada.';

  @override
  String get chatEditNeedKind =>
      '¿Qué debo corregir? Indica el tipo (p. ej., “make the goal 12”, “make the dose 10 mg”). No cambié nada.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'No puedo eliminar $kind desde el chat: se escribe en varios lugares y no se puede revertir con seguridad. Elimínalo en su pantalla. No cambié nada.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'No puedo corregir $kind desde el chat: se escribe en varios lugares y no se puede revertir con seguridad. Corrígelo en su pantalla. No cambié nada.';
  }

  @override
  String chatEditNone(String kind) {
    return 'No encontré ningún elemento ($kind) que haya escrito desde el chat en esta sesión. No cambié nada.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Hay más de un registro; ¿cuál elimino? Responde con un número o nombre (o “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Hay más de un registro; ¿cuál corrijo? Responde con un número o nombre (o “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'No entendí la elección; no cambié nada. Dímelo de nuevo si quieres.';

  @override
  String get chatEditCancelled => 'De acuerdo, cancelado; no cambié nada.';

  @override
  String get chatEditChanged =>
      'Ese registro ya no existe o cambió desde entonces; no lo toqué.';

  @override
  String get chatEditHabitHasLogs =>
      'Este hábito tiene días marcados; eliminarlo los borraría de forma irreversible. Elimínalo desde la pantalla de Hábitos. No lo toqué.';

  @override
  String get chatEditGoalProgress =>
      'Esta meta tiene progreso; eliminarla lo borraría. Elimínala desde la pantalla de Metas. No la toqué.';

  @override
  String get chatEditNeedDose =>
      'Escribe la nueva dosis con su unidad (p. ej., “make the dose 10 mg”). No cambié nada.';

  @override
  String get chatEditNeedNumber =>
      'Escribe el nuevo valor como un solo número (p. ej., “make the goal 12”). No cambié nada.';

  @override
  String get chatEditDeleteTitle =>
      '¿Confirmas que elimine este registro? No se puede deshacer:';

  @override
  String get chatEditFixTitle => '¿Confirmas este cambio?';

  @override
  String get chatConfirmDelete => 'Eliminar';

  @override
  String get chatConfirmFix => 'Cambiar';

  @override
  String get chatCancelEdit => 'Cancelar';

  @override
  String get chatDeletedOk => 'Eliminado.';

  @override
  String get chatFixedOk => 'Cambiado.';

  @override
  String get chatEditNotDone =>
      'No cambió nada: el registro ya no existe o cambió desde entonces.';

  @override
  String chatDelRow(String item) {
    return 'Se eliminará: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Datos de salud: se eliminan de forma permanente de tu plan de medicación. Esto no es consejo médico; habla con tu médico antes de dejar un medicamento.';

  @override
  String get chatDelTracesRow =>
      'Todo lo derivado de él (totales del día, registros vinculados) se elimina junto. No se puede deshacer.';

  @override
  String get chatEditBlocked =>
      'No eliminé nada: en el mismo registro hay una nota o factores tuyos. Elimínalo desde su pantalla.';

  @override
  String get chatEraseUnfinished =>
      'La eliminación empezó, pero no terminó. El resto continuará la próxima vez que se abra la app.';

  @override
  String get chatEraseNotStarted =>
      'No pude empezar a eliminar; no se eliminó nada. Puedes intentarlo de nuevo.';

  @override
  String get chatEraseGone =>
      'Este registro ya no existe o ha cambiado desde entonces.';

  @override
  String chatFixRow(String item, String to) {
    return 'Cambiará: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Película / serie';

  @override
  String get chatLifestyleCatRead => 'Libro';

  @override
  String get chatLifestyleCatPlay => 'Juego';

  @override
  String get chatLifestyleCatHobby => 'Pasatiempo';

  @override
  String get chatLifestyleStatusDone => 'terminado';

  @override
  String get chatLifestyleStatusProgress => 'en curso';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lista de estilo de vida: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '«$title» ya está en tu lista de estilo de vida; no la añadí de nuevo.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'No entendí el título, así que no guardé nada. Ejemplo: vi Severance · empecé a leer Dune · pasatiempo: ajedrez';

  @override
  String get chatEditKindLifestyle => 'registro de estilo de vida';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'No puedo editar un registro de estilo de vida desde el chat. Elimínalo y vuelve a añadirlo con los datos correctos. No cambié nada.';

  @override
  String get backupFileUnusable =>
      'No se pudo usar este archivo de copia de seguridad. Revise el archivo e inténtelo de nuevo.';

  @override
  String get fullExportRowTitle => 'Descargar todos mis datos (legibles)';

  @override
  String get fullExportIntro =>
      'Obtenga un archivo ZIP con todos sus datos en archivos simples y legibles. Sirve para leer sus datos y llevarlos a otro lugar; no se puede restaurar en la app.';

  @override
  String get fullExportWarning =>
      'Este archivo no está cifrado. Contiene sus datos de salud y finanzas. Tenga cuidado con dónde lo guarda y a quién se lo envía.';

  @override
  String get fullExportButton => 'Crear y compartir el archivo';

  @override
  String get fullExportWorking => 'Preparando su archivo…';

  @override
  String get fullExportError =>
      'No se pudo crear el archivo. No se cambió nada. Inténtelo de nuevo.';

  @override
  String get fullExportReadme =>
      'LifeOS - exportación legible de todos sus datos\n===============================================\nEste ZIP es una copia simple y SIN CIFRAR de sus datos, hecha para que pueda leerlos y llevarlos a otro lugar. Contiene información de salud y finanzas: guárdelo con cuidado.\n- manifest.json enumera cada archivo, su cantidad de filas y lo que se dejó fuera y por qué.\n- db/<tabla>.json: un arreglo JSON por cada tabla de la base de datos.\n- boxes/<caja>.json: un arreglo JSON de pares de clave y valor por cada caja de almacenamiento de la app.\n- Los secretos, las claves, las cachés y los registros del sistema NO están incluidos (vea el manifiesto).\n- Este archivo no se puede restaurar en la app. Para eso use el archivo de traslado cifrado.\n';

  @override
  String get consentTitle => 'Permisos';

  @override
  String get consentRequiredBadge => 'Necesario para esta solicitud';

  @override
  String get consentAiTitle => 'Envío a la IA';

  @override
  String get consentAiBody =>
      'El texto que escribes se envía a través del servidor de LifeOS al proveedor de IA para responderte o convertirlo en registros. Puede incluir datos de salud u otra información sensible que escribiste, y se procesa en Estados Unidos. Una vez enviado, no se puede recuperar.';

  @override
  String get consentAiGrant => 'Permitir el envío a la IA';

  @override
  String get consentAiWithdraw => 'Retirar el permiso de IA';

  @override
  String get consentAiReconsent => 'Confirmar de nuevo el permiso de IA';

  @override
  String get consentHealthTitle => 'Datos de salud';

  @override
  String get consentHealthBody =>
      'Permites que los datos de tu plataforma de salud se procesen en la app.';

  @override
  String get consentHealthGrant => 'Permitir datos de salud';

  @override
  String get consentHealthWithdraw => 'Retirar el permiso de salud';

  @override
  String get consentHealthReconsent => 'Confirmar de nuevo el permiso de salud';

  @override
  String get consentCrashTitle => 'Informes de fallos';

  @override
  String get consentCrashBody =>
      'Cuando la app falla, se envía un informe técnico sin contenido personal.';

  @override
  String get consentCrashGrant => 'Permitir informes de fallos';

  @override
  String get consentCrashWithdraw => 'Retirar el permiso de informes de fallos';

  @override
  String get consentCrashReconsent =>
      'Confirmar de nuevo el permiso de informes de fallos';

  @override
  String get consentExternalTitle => 'Acceso externo de IA';

  @override
  String get consentExternalBody =>
      'Permites que una herramienta de IA externa acceda a los resúmenes que elijas.';

  @override
  String get consentExternalGrant => 'Permitir el acceso externo';

  @override
  String get consentExternalWithdraw => 'Retirar el permiso de acceso externo';

  @override
  String get consentExternalReconsent =>
      'Confirmar de nuevo el permiso de acceso externo';

  @override
  String get consentNotNow => 'Ahora no';

  @override
  String get consentStatusNotAsked => 'Desactivado';

  @override
  String get consentStatusGranted => 'Activado';

  @override
  String get consentStatusWithdrawn => 'Retirado';

  @override
  String get consentStatusNeedsReconsent =>
      'El texto cambió, confirma de nuevo';

  @override
  String get consentStatusOtherAccount => 'Desactivado para esta cuenta';

  @override
  String get consentScopeFinance => 'Textos de finanzas';

  @override
  String get consentScopeRelationships => 'Notas de relaciones';

  @override
  String get consentAiTasksTitle => 'Funciones de IA';

  @override
  String get consentTaskAsk => 'Chat';

  @override
  String get consentTaskJournalExtract => 'Registros desde el diario';

  @override
  String get consentTaskMetricsExtract => 'Registros desde las mediciones';

  @override
  String get consentTaskOpen => 'Activado';

  @override
  String get consentTaskClosed => 'Desactivado';

  @override
  String get consentExtractionNeedsBoth =>
      'Esta función necesita juntos el permiso de salud y el de finanzas; si falta uno, queda desactivada.';

  @override
  String get consentGrantFinance => 'Permitir textos de finanzas';

  @override
  String get consentGrantRelationships => 'Permitir notas de relaciones';

  @override
  String get consentOutcomeSignedOut =>
      'Primero inicia sesión para usar este permiso.';

  @override
  String get consentOutcomeStorageFailed =>
      'No se pudo guardar la decisión; el permiso no se activó.';

  @override
  String get consentOutcomeServerPending =>
      'Guardado, pero no llegó al servidor; se reintentará al reabrir la app, al volver a iniciar sesión o al abrir esta pantalla.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'El permiso se desactivó pero no se pudo guardar el registro; vuelve a comprobarlo al reabrir la app.';

  @override
  String get privacyConsentCardTitle => 'Permisos';

  @override
  String get privacyConsentCardBody =>
      'Mira y cambia lo que LifeOS puede hacer con la IA, los datos de salud, los informes de fallos y el acceso externo. Cada permiso es independiente y sigue desactivado hasta que lo actives.';

  @override
  String get privacyConsentCardButton => 'Administrar permisos';

  @override
  String get appFailureNetworkWhat =>
      'No tienes conexión, así que no se pudo llegar a internet.';

  @override
  String get appFailureNetworkSafe =>
      'Tus datos están seguros en este dispositivo.';

  @override
  String get appFailureNetworkAction =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get appFailureSessionWhat => 'Tu sesión ha terminado.';

  @override
  String get appFailureSessionSafe =>
      'No se perdió nada de lo que guardaste aquí.';

  @override
  String get appFailureSessionAction =>
      'Inicia sesión de nuevo para continuar.';

  @override
  String get appFailureRateLimitedWhat =>
      'Demasiadas solicitudes en poco tiempo.';

  @override
  String get appFailureRateLimitedSafe =>
      'Tus datos están seguros en este dispositivo.';

  @override
  String get appFailureRateLimitedAction =>
      'Espera un momento e inténtalo de nuevo.';

  @override
  String get appFailureConflictWhat =>
      'Esto cambió en otro lugar al mismo tiempo.';

  @override
  String get appFailureConflictSafe =>
      'Las dos versiones chocaron; la versión de este dispositivo sigue ahí.';

  @override
  String get appFailureConflictAction =>
      'Recarga para ver la última versión y vuelve a hacer tu cambio si hace falta.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'No pudimos confirmar si la operación se completó.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Tu registro sigue en este dispositivo.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Revisa tu lista antes de repetirlo; puede que ya esté guardado.';

  @override
  String get appFailureStorageWhat =>
      'Este dispositivo no pudo leer ni escribir su almacenamiento protegido.';

  @override
  String get appFailureStorageSafe => 'No borramos nada.';

  @override
  String get appFailureStorageAction =>
      'Libera espacio o reinicia la app e inténtalo de nuevo.';

  @override
  String get appFailureValidationWhat => 'Algunos datos no son válidos.';

  @override
  String get appFailureValidationSafe =>
      'Todavía no se guardó nada y no se perdió nada.';

  @override
  String get appFailureValidationAction =>
      'Corrige los datos e inténtalo de nuevo.';

  @override
  String get appFailureUnknownWhat => 'Algo inesperado salió mal.';

  @override
  String get appFailureUnknownSafe =>
      'No se borró nada; puede que tu último cambio no se haya guardado.';

  @override
  String get appFailureUnknownAction =>
      'Reinicia la app. Si sigue pasando, contacta a soporte.';

  @override
  String get consentCardTitle => 'Se necesita permiso';

  @override
  String consentCardBody(String classes) {
    return 'Esta solicitud incluye datos de estas áreas: $classes. Para enviarla hace falta tu permiso.';
  }

  @override
  String get consentCardOpen => 'Abrir permisos';

  @override
  String get consentCardClassNormal => 'general';

  @override
  String get consentCardClassHealth => 'salud';

  @override
  String get consentCardClassFinance => 'finanzas';

  @override
  String get consentCardClassRelationships => 'relaciones';

  @override
  String get settingsGroupAccount => 'Cuenta';

  @override
  String get settingsGroupMyData => 'Mis datos';

  @override
  String get settingsGroupPrivacyConsent => 'Privacidad y consentimiento';

  @override
  String get settingsGroupAppearanceLanguage => 'Apariencia e idioma';

  @override
  String get settingsGroupSubscription => 'Suscripción';

  @override
  String get nehirTabToday => 'Hoy';

  @override
  String get nehirTabDiscover => 'Descubrir';

  @override
  String get nehirTabInsights => 'Análisis';

  @override
  String get nehirTabMe => 'Yo';

  @override
  String get nehirZoomLabel => 'Vista';

  @override
  String get nehirZoomDay => 'Día';

  @override
  String get nehirZoomWeek => 'Semana';

  @override
  String get nehirZoomMonth => 'Mes';

  @override
  String get nehirTodayButton => 'Hoy';

  @override
  String get nehirGoToDate => 'Ir a la fecha';

  @override
  String get nehirPastInfo =>
      'Día pasado: solo lectura. Completar/Omitir solo está disponible para hoy.';

  @override
  String get nehirFutureInfo =>
      'Día futuro: solo lectura. Completar/Omitir solo está disponible para hoy.';

  @override
  String get nehirStatusPlanned => 'Planificado';

  @override
  String get nehirStatusDetected => 'Detectado · pendiente de confirmación';

  @override
  String get nehirStatusConfirmed => 'Confirmado';

  @override
  String get nehirStatusDone => 'Hecho';

  @override
  String get nehirStatusDevice => 'Del dispositivo';

  @override
  String get nehirStatusSkipped => 'Omitido';

  @override
  String get nehirStatusPrefix => 'Estado';

  @override
  String get nehirComplete => 'Completar';

  @override
  String get nehirSkip => 'Omitir';

  @override
  String get nehirGroupUntimed => 'Cualquier hora';

  @override
  String get nehirEmptyDay => 'No hay nada registrado para este día';

  @override
  String get nehirEmptyDayHint =>
      'Aparece aquí cuando añades una rutina o confirmas un registro.';

  @override
  String get nehirEmptyWeek => 'No hay nada registrado esta semana';

  @override
  String get nehirLoadError => 'No se pudieron leer los registros';

  @override
  String get nehirSourceManual => 'Introducido por ti';

  @override
  String get nehirSourceImport => 'Importado';

  @override
  String get nehirSourceHealth => 'Datos de salud';

  @override
  String get nehirSourceCalendar => 'Calendario';

  @override
  String get nehirSourcePhoto => 'Foto';

  @override
  String get nehirSourceAi => 'Extraído del texto';

  @override
  String get nehirSourcePrefix => 'Origen';

  @override
  String get nehirRoutineSource => 'Rutina';

  @override
  String get nehirAreasTitle => 'Áreas';

  @override
  String get nehirAreaFinance => 'Finanzas';

  @override
  String get nehirAreaHealth => 'Salud';

  @override
  String get nehirAreaEducation => 'Estudios y trabajo';

  @override
  String get nehirAreaLife => 'Vida';

  @override
  String get nehirAreaAssets => 'Bienes';

  @override
  String get nehirKindExpense => 'Gasto';

  @override
  String get nehirKindIncome => 'Ingreso';

  @override
  String get nehirKindWater => 'Agua';

  @override
  String get nehirKindSleep => 'Sueño';

  @override
  String get nehirKindCaffeine => 'Cafeína';

  @override
  String get nehirKindWorkout => 'Entrenamiento';

  @override
  String get nehirKindSteps => 'Pasos';

  @override
  String get nehirKindMood => 'Ánimo';

  @override
  String get nehirKindBill => 'Factura';

  @override
  String get nehirKindAppointment => 'Cita';

  @override
  String get nehirKindWarranty => 'Garantía';

  @override
  String get nehirKindReceipt => 'Recibo';

  @override
  String get nehirKindUnknown => 'No reconocido';

  @override
  String get nehirInputHint => 'Cuenta o pregunta…';

  @override
  String get nehirSend => 'Enviar';

  @override
  String get nehirNotUnderstood =>
      'No lo he entendido. Escribe un registro (p. ej. \"450 TL at the market today\") o una pregunta (p. ej. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'No puedo responder eso con tus registros locales. Solo puedes preguntar por facturas, citas y garantías confirmadas.';

  @override
  String get nehirClose => 'Cerrar';

  @override
  String get nehirAnswerSources => 'Registros de origen';

  @override
  String get nehirAskedLabel => 'Tu pregunta';

  @override
  String get nehirNoWriteNote => 'La pregunta no se guardó.';

  @override
  String nehirPendingTitle(int n) {
    return '$n pendientes de confirmación';
  }

  @override
  String get nehirPendingNote =>
      'Los borradores no son registros: hasta que los confirmes, no entran en ningún resumen. Se conservan al cerrar la app.';

  @override
  String get nehirUnderstood => 'Lo que entendí';

  @override
  String get nehirFieldKind => 'Tipo';

  @override
  String get nehirFieldAmount => 'Importe';

  @override
  String get nehirFieldDate => 'Fecha';

  @override
  String get nehirDateMissing => '¿Fecha? (sin elegir)';

  @override
  String get nehirDateAskHint =>
      'Este tipo necesita una fecha; elígela con Corregir.';

  @override
  String get nehirDateIsSelectedDay => 'día seleccionado';

  @override
  String get nehirTimeNote =>
      'La hora no se guarda por separado; queda en el texto original.';

  @override
  String get nehirConfirm => 'Confirmar';

  @override
  String get nehirFix => 'Corregir';

  @override
  String get nehirDiscard => 'Descartar';

  @override
  String get nehirCheckedLabel => 'Lo revisé, es correcto';

  @override
  String get nehirLowConfidence =>
      'Confianza baja: revisa el importe y la fecha.';

  @override
  String get nehirDetectedNotDone =>
      'Solo detectado; no es un registro hasta que lo confirmes.';

  @override
  String get nehirTwinTitle => 'Ya existe un registro similar.';

  @override
  String get nehirTwinAdd => 'Añadir de todos modos';

  @override
  String get nehirSavedDuplicate =>
      'Este registro ya existía; no se volvió a escribir.';

  @override
  String get nehirRejectedWrite =>
      'No se pudo guardar (valor no válido). No se guardó nada.';

  @override
  String get nehirCurrencyMismatch =>
      'La moneda no coincide con tu perfil; no se guardó nada.';

  @override
  String get nehirCurrencyUnclear =>
      'Moneda no reconocida (admitidas: TRY, USD, EUR); no se guardará. Usa Corregir para cambiar el texto.';

  @override
  String nehirCurrencyMismatchDetail(String textCode, String profileCode) {
    return 'Tu texto dice $textCode y tu perfil usa $profileCode; no se guarda sin cambiar la unidad. Usa Corregir para cambiar el importe o el texto.';
  }

  @override
  String get nehirWriteError => 'Ocurrió un error; el registro se revirtió.';

  @override
  String get nehirSavedOk => 'Guardado.';

  @override
  String get nehirFutureMeasureNote =>
      'No hay registros en un día futuro, solo planes: un gasto o una medición real no se guarda en un día futuro. Elige hoy o un día pasado.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Se guardará el $target.';
  }

  @override
  String get nehirFixTitle => 'Corregir el registro';

  @override
  String get nehirAmountField => 'Importe / valor';

  @override
  String get nehirPickDate => 'Elegir fecha';

  @override
  String get nehirSave => 'Guardar';

  @override
  String get nehirInvalidAmount => 'Introduce un número válido.';

  @override
  String get nehirDetailTitle => 'Detalles del registro';

  @override
  String get nehirDetailRaw => 'Texto original';

  @override
  String get nehirDetailConfirmedAt => 'Confirmado el';

  @override
  String get nehirDetailConfidence => 'Confianza';

  @override
  String get nehirDetailEdits => 'Historial de correcciones';

  @override
  String get nehirDetailNoEdits => 'Sin correcciones';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'sin registros',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Inténtalo de nuevo en unos $seconds segundos.',
      one: 'Inténtalo de nuevo en 1 segundo aproximadamente.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Inténtalo de nuevo en unos $minutes minutos.',
      one: 'Inténtalo de nuevo en 1 minuto aproximadamente.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Una pregunta';

  @override
  String smartQuestionShift(String metric) {
    return 'Hoy “$metric” se ve distinto de lo habitual. Se puede añadir una nota en el chat.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Hoy todavía no hay ningún registro de “$metric”, aunque casi todos los días lo hay. Se puede añadir en el chat.';
  }

  @override
  String get smartQuestionAnswer => 'Abrir el chat';

  @override
  String get smartQuestionDismiss => 'Ahora no';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric hoy';
  }

  @override
  String get guestMemoryTitle =>
      '¿Mover la memoria del espacio de invitado a tu cuenta?';

  @override
  String get guestMemoryWhat =>
      'Mientras usabas este teléfono sin iniciar sesión, LifeOS creó una memoria en el espacio de invitado: notas de tus registros, los vínculos entre ellas, y datos y análisis sobre ti.';

  @override
  String guestMemoryCount(int count) {
    return 'Elementos que se pueden mover: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Elementos que se quedan en el espacio de invitado porque tu cuenta ya tiene su propio registro de lo mismo o su memoria está llena: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Destino: esta cuenta';

  @override
  String guestMemoryToAccount(String account) {
    return 'Destino: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Si los mueves, pertenecerán solo a esta cuenta y saldrán del espacio de invitado. Esto no se puede deshacer.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Si los mantienes separados, nada cambia. Puedes moverlos más tarde en Configuración, en “$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Los registros de dinero se quedan en el espacio de invitado en ambos casos. Los datos sobre dinero que están en la memoria se mueven con ella.';

  @override
  String get guestMemoryRecordsHere =>
      'Si en el espacio de invitado había un perfil, un diario o registros de salud, ya pertenecen a esta cuenta.';

  @override
  String get guestMemoryRecordsStay =>
      'El perfil, el diario y los registros de salud del espacio de invitado se quedan ahí.';

  @override
  String get guestMemoryKeep => 'Mantener separados';

  @override
  String get guestMemoryMove => 'Mover a mi cuenta';

  @override
  String get guestMemoryMoved =>
      'La memoria del espacio de invitado ya está en tu cuenta.';

  @override
  String get guestMemoryUnfinished =>
      'El traslado aún no termina. LifeOS lo completará por sí solo.';

  @override
  String get guestMemoryNotMoved =>
      'No se movió nada. Puedes intentarlo de nuevo en Configuración.';

  @override
  String get guestMemoryCardTitle => 'Memoria en el espacio de invitado';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price al mes';
  }

  @override
  String get pw2TermsRenewal =>
      'Se renueva automáticamente cada mes hasta que canceles.';

  @override
  String get pw2TermsTrialEnd =>
      'Si la tienda te ofrece una prueba gratuita, al terminar pasa a ser una suscripción mensual de pago, salvo que canceles a tiempo: al menos 24 horas antes del final en App Store, o antes del final en Google Play.';

  @override
  String get pw2TermsCancel =>
      'Puedes cancelar en cualquier momento en Suscripciones, en App Store o Google Play. Desinstalar la app no cancela la suscripción.';

  @override
  String get pw2TermsImmediateStart =>
      'Al comprar, pides que Premium comience de inmediato. En los casos previstos por la ley, es posible que después ya no puedas ejercer el derecho de desistimiento. Quedan a salvo tus derechos imperativos.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Hasta $count solicitudes de IA por día.';
  }

  @override
  String get rk1Title => 'Su código de recuperación';

  @override
  String get rk1Why =>
      'Con este código puede abrir sus datos sincronizados en un teléfono nuevo, aunque ya no tenga el anterior.';

  @override
  String get rk1Keep =>
      'Escriba el código en papel y guárdelo en un lugar que no sea su teléfono. También sirve un gestor de contraseñas que pueda abrir sin este teléfono.';

  @override
  String get rk1Avoid =>
      'No haga una captura de pantalla, no guarde el código en una nota de este teléfono y no se lo envíe a nadie. Nadie de nuestro equipo se lo pedirá nunca.';

  @override
  String get rk1Lost =>
      'Si pierde el código, pero sus datos todavía se abren en uno de sus teléfonos, cree allí un código nuevo. Si tampoco tiene un teléfono así, nadie podrá abrir sus datos sincronizados, ni siquiera nosotros.';

  @override
  String get rk1Seen =>
      'Si otra persona pudo haber visto el código, cree uno nuevo de inmediato y cambie la contraseña de su cuenta. El código anterior puede seguir funcionando durante al menos una semana, pero solo junto con el acceso a su cuenta. Si alguien ya copió sus datos, ya no es posible retirar esa copia.';

  @override
  String get rk1Confirm =>
      'Ingrese el código una vez más para que podamos comprobar que lo anotó bien. La sincronización comienza solo después de eso.';

  @override
  String get rk1Invalid =>
      'Eso no parece un código de recuperación. Revíselo e inténtelo de nuevo.';

  @override
  String get rk1Newer =>
      'Este código se creó con una versión más reciente de LifeOS. Actualice la app en este teléfono e inténtelo de nuevo.';

  @override
  String get syncNeedsPairing =>
      'Tu cuenta ya tiene datos cifrados. Para abrirlos en este teléfono, apruébalo desde un teléfono que ya se sincroniza o ingresa tu código de recuperación. No se cambió ni se envió nada.';

  @override
  String get syncRootConflict =>
      'Este teléfono tiene una clave distinta de la de tu cuenta. La sincronización se detuvo para que no se sobrescriba nada. Tus datos en este teléfono se conservan.';

  @override
  String get pairingCompareTitle => '¿Agregar un teléfono nuevo?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” quiere abrir tus datos sincronizados. Di que sí solo si ese teléfono muestra el mismo código: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Esta solicitud ya se usó. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedExpired =>
      'Esta solicitud venció. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedChanged =>
      'Algo cambió en esta solicitud, así que no se compartió nada. Empieza de nuevo en el teléfono nuevo.';

  @override
  String get pairingRefusedForeign => 'Esta solicitud pertenece a otra cuenta.';

  @override
  String get pairingRefusedRepeated =>
      'Este teléfono ya tiene acceso a tus datos sincronizados.';

  @override
  String get pairingRefusedNotConfirmed =>
      'No se compartió nada porque no se confirmaron los códigos.';

  @override
  String get aiSourceFieldAmount => 'Monto';

  @override
  String get aiSourceFieldCurrency => 'Moneda';

  @override
  String get aiSourceFieldUnit => 'Unidad';

  @override
  String get aiSourceFieldType => 'Tipo';

  @override
  String get aiSourceFieldPerson => 'Persona';

  @override
  String get aiSourceFieldDay => 'Día';

  @override
  String get aiSourceFieldTime => 'Hora';

  @override
  String aiSourceNotInText(String field) {
    return '$field: no está en tu texto';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Confirmar $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'No se guarda: esta parte le da órdenes al asistente';

  @override
  String get routePlanNotSaved =>
      'Parece un plan, así que no se guardó nada. Escríbelo de nuevo cuando haya pasado.';

  @override
  String get routeNegationNotSaved =>
      'Dijiste que no pasó, así que no se guardó nada.';

  @override
  String get routeChangeAsk =>
      'Para cambiar un registro anterior, ábrelo y corrígelo o bórralo allí. No se guardó nada nuevo.';

  @override
  String get routeQuestionOffline =>
      'No puedo responder preguntas mientras la IA está desactivada. No se guardó nada de la pregunta.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Estiramientos';

  @override
  String get storyWorkoutStrength => 'Fuerza';

  @override
  String get storyWorkoutOther => 'Otro entrenamiento';

  @override
  String get storyMealBreakfast => 'Desayuno';

  @override
  String get storyMealLunch => 'Almuerzo';

  @override
  String get storyMealDinner => 'Cena';

  @override
  String get storyMealSnack => 'Refrigerio';

  @override
  String get storyBodyWeight => 'Peso';

  @override
  String get storyBodyFat => 'Grasa corporal';

  @override
  String get storyBodyWaist => 'Cintura';

  @override
  String get storyBodyHips => 'Cadera';

  @override
  String get storyBodyChest => 'Pecho';

  @override
  String get storyBodyNeck => 'Cuello';

  @override
  String get storyVitalsPulse => 'Pulso';

  @override
  String get storyVitalsRestingPulse => 'Pulso en reposo';

  @override
  String get storyVitalsPressure => 'Presión arterial';

  @override
  String get srcStateNotConnected => 'No conectado';

  @override
  String get srcStateReading => 'Leyendo…';

  @override
  String get srcStateOk => 'Leído';

  @override
  String get srcStatePartial =>
      'Leído en parte: algunos tipos no están permitidos';

  @override
  String get srcStateRefused => 'Acceso rechazado';

  @override
  String get srcStateRevoked => 'Acceso retirado';

  @override
  String get srcStateCancelled => 'Cancelado';

  @override
  String get srcStateError => 'No se pudo leer';

  @override
  String get srcStatePaused => 'En pausa';

  @override
  String get srcNeverRead => 'Aún no leído';

  @override
  String srcLastRead(String time) {
    return 'Última lectura: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Nuevos $newCount · Ya guardados $known · Por revisar $conflicts · No leídos $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Deshechos por ti: $count';
  }

  @override
  String get srcReadNow => 'Leer ahora';

  @override
  String get srcPause => 'Pausar';

  @override
  String get srcForget => 'Olvidar';

  @override
  String get storyTrackerExists =>
      'Ya tienes una medición con este nombre. No se agrega nada nuevo.';

  @override
  String get storyTrackerUnitDiffers =>
      'Tu medición con este nombre usa otra unidad. Revisa la unidad.';

  @override
  String get storyTrackerUnchecked =>
      'No se pudieron leer tus mediciones ahora, así que esta aún no se puede agregar.';

  @override
  String get storyTrackerLimit =>
      'Llegaste al número de mediciones activas. Archiva una para agregar otra.';

  @override
  String storyBubbleExample(String text) {
    return 'Ejemplo, no se guarda nada: $text';
  }

  @override
  String get storyBubbleClose => 'Cerrar sugerencia';

  @override
  String get storyOriginTitle => 'De tus palabras';

  @override
  String get storyOriginSaid => 'En tus palabras';

  @override
  String get storyOriginFromSource => 'De una fuente conectada';

  @override
  String get storyOriginInferred => 'La app completó algunos valores';

  @override
  String get storyOriginComputed =>
      'Creado por la app a partir de otros registros';

  @override
  String get storyOriginUnconfirmed => 'Guardado sin preguntar';

  @override
  String get storyRoutineStateDone => 'Hecho';

  @override
  String get storyRoutineStateSkipped => 'Omitido';

  @override
  String get storyRoutineFreqDaily => 'Todos los días';

  @override
  String get storyRoutineFreqWeekdays => 'Entre semana';

  @override
  String get storyRoutineFreqDays => 'Ciertos días';

  @override
  String get storyRoutineMinutesRange =>
      'Los minutos deben ser un número entero de 1 a 1440.';

  @override
  String get storyRoutineTimeNotATime => 'Eso no es una hora del día.';

  @override
  String get storyRoutineDaysAsked => '¿Qué días?';

  @override
  String get storyRoutineWhich =>
      '¿Qué rutina? Ninguna de las tuyas coincide con estas palabras.';

  @override
  String get stripSave => 'Guardar';

  @override
  String get stripDrop => 'Descartar';

  @override
  String get stripFix => 'Corregir';

  @override
  String get stripUndo => 'Deshacer';

  @override
  String get stripSaveAgain => 'Guardar de nuevo';

  @override
  String get stripSaved => 'Guardado';

  @override
  String get stripSavedWithoutAsking => 'Guardado sin preguntar';

  @override
  String get stripDropped => 'Descartado, no se guardó nada';

  @override
  String get stripUndone => 'Deshecho';

  @override
  String get stripRefused =>
      'No se guardó: estos valores vienen de instrucciones, no de lo que dijiste.';

  @override
  String get stripFailed =>
      'Aún no se guardó. Inténtalo de nuevo; no se puede guardar dos veces.';

  @override
  String get stripAsked => 'no dicho';

  @override
  String stripCheckField(String field) {
    return 'Revisa $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Otra lectura ($n de $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Ya guardado: $summary';
  }

  @override
  String get stripKeepExisting => 'Conservar el guardado';

  @override
  String get stripKeepBoth => 'Conservar ambos';

  @override
  String get stripReplace => 'Reemplazar';

  @override
  String get stripCurrencyUnclear =>
      'La moneda no está clara, así que no se guardó.';

  @override
  String stripFromSource(String source) {
    return 'De $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Ya se guardó una vez; no se guardó nada nuevo.';

  @override
  String get stripNoteForeignOwner =>
      'Ahora hay otra cuenta abierta; no se cambió nada.';

  @override
  String get stripNoteNoGate =>
      'Guardar aquí aún no está listo en este teléfono; no se guardó nada.';

  @override
  String get stripNoteInterfered =>
      'Este registro cambió después de guardarse; no se deshizo nada.';

  @override
  String get stripNoteExpired => 'Es demasiado tarde para deshacerlo aquí.';

  @override
  String get stripNoteRejected => 'Un valor no es válido; no se guardó nada.';

  @override
  String get stripNoteNotUnderstood =>
      'No se entendió; no se guardó nada de eso.';

  @override
  String get stripKindExpense => 'Gasto';

  @override
  String get stripKindMeasure => 'Medición';

  @override
  String get stripFieldAmount => 'Importe';

  @override
  String get stripFieldDay => 'Día';

  @override
  String get stripFieldTime => 'Hora';

  @override
  String get stripFieldValue => 'Valor';

  @override
  String get stripFieldNote => 'Nota';

  @override
  String get stripCurrency => 'Moneda';

  @override
  String get stripInvalid => 'Ese no es un valor válido.';

  @override
  String get stripFixCancel => 'Cancelar';

  @override
  String get stripFixDone => 'Listo';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deshecho: se quitaron $n registros.',
      one: 'Deshecho: se quitó 1 registro.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Enviar de nuevo';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Puede que esta nota ya esté guardada (la app se cerró mientras se guardaba): «$text». Revísala y luego envíala de nuevo o bórrala.';
  }

  @override
  String get stripKeepSeparately => 'Mantener por separado';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Regla: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Movimientos guardados con estas palabras: $matching. Ya en esta categoría: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'En otra categoría, sin cambios para que los revises: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Solo los movimientos nuevos reciben esta categoría; los guardados no cambian.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Aún no se guarda: primero mira la vista previa de esta regla.';

  @override
  String get storyFinanceRuleConflict =>
      'Estas palabras ya van a otra categoría. Deja primero una sola regla.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Indica una tienda o una palabra de la nota; no se crea una regla para todos los movimientos.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Presupuesto: $category · $amount al mes';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Solo se guarda el límite; tus gastos se cuentan a partir de tus movimientos.';

  @override
  String get storyBudgetMonthOnly =>
      'Los presupuestos son mensuales. Indica el monto del mes; no se convierte nada por ti.';

  @override
  String storyBudgetExists(String category) {
    return '$category ya tiene un presupuesto. Reemplázalo o consérvalo; no se crea un segundo.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Meta de ahorro: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Se guarda en tus metas de dinero, no en tus metas de vida.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Esta meta se lleva en $currency. Un cambio en otra moneda no se hace y no se convierte nada.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name ya tiene una meta de ahorro. Reemplázala o consérvala; no se crea una segunda.';
  }

  @override
  String get storyCategoryExists =>
      'Ya tienes una categoría con este nombre. No se agrega nada nuevo.';

  @override
  String get storyCategoryUnchecked =>
      'No se pudieron leer tus categorías ahora, así que esta aún no se puede agregar.';

  @override
  String get storyCategoryLimit =>
      'Llegaste al número de categorías activas. Archiva una para agregar otra.';

  @override
  String get storyPlanCategoryNotFound =>
      'No tienes ninguna categoría con este nombre. Un plan solo se agrega a una categoría que ya tienes.';

  @override
  String get storyPlanUnchecked =>
      'No se pudieron leer tus categorías y planes ahora, así que este plan aún no se puede agregar.';

  @override
  String get storyPlanExists => 'Ya tienes este plan. No se agrega nada nuevo.';

  @override
  String get settingsDeleteNotDoneTitle =>
      'Eliminación de la cuenta no confirmada';

  @override
  String get settingsDeleteNotDoneBody =>
      'La eliminación en nuestro servidor falló o no se pudo confirmar. Tus registros de este teléfono no se borraron; solo se quitaron las claves que habías introducido tú para servicios de datos externos, así que vuelve a añadirlas si las usas. Lo más probable es que tu cuenta y sus datos en nuestro servidor también sigan ahí, salvo que el servidor ya los hubiera eliminado total o parcialmente antes de que se cortara la conexión o llegara su respuesta. Inténtalo de nuevo más tarde. Si sigue fallando, escribe a soporte.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'No se pudo confirmar la eliminación. Tus datos en este teléfono se quedan: no se borra nada hasta que nuestro servidor confirme la eliminación, y la app vuelve a preguntarlo la próxima vez que se abra, mientras sigas con la sesión iniciada en esta cuenta. Inténtalo de nuevo. Es posible que ya se hayan quitado las claves que ingresaste tú para servicios de datos externos.';

  @override
  String get ageGateEraseGuestData => 'Borrar mis datos de este teléfono';

  @override
  String get guestEraseDialogTitle => 'Borrar datos de este teléfono';

  @override
  String get guestEraseDialogIntro =>
      'No iniciaste sesión, así que no hay ninguna cuenta que eliminar. Tus registros solo están en este teléfono. Si los borras:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Se borran tus registros de la app en este teléfono y también las claves que ingresaste tú para servicios de datos externos.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• También pueden borrarse las copias de seguridad propias de la app en este teléfono.';

  @override
  String get guestEraseButton => 'Borrar';

  @override
  String get guestErasedSnack => 'Se borraron tus registros de este teléfono.';

  @override
  String get guestEraseFailedSnack =>
      'El borrado no terminó. Es posible que parte de los datos ya no esté. Inténtalo de nuevo.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Ahora hay otra cuenta con la sesión iniciada, así que la eliminación no continuó.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Suscripción: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Una renovación prevista, no un pago: no se cuenta como gasto.';

  @override
  String storySubscriptionExists(String name) {
    return '$name ya está guardada. Reemplaza su importe y su día o consérvala; no se crea una segunda.';
  }

  @override
  String get storySubscriptionNoDay =>
      'No se dijo el día de cobro; queda vacío hasta que lo indiques.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Inversión: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Es el importe que dijiste. LifeOS no busca ningún precio de mercado.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Tu cartera se lleva en $currency. Indica el importe en $currency; no se convierte nada.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name ya está en tu cartera. Reemplaza lo que dijiste o consérvalo; no se crea otra.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Cosa nueva: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Garantía de $name hasta $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Recordatorio para $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      '¿Cuál de tus cosas es? No se guarda nada hasta que elijas una.';

  @override
  String get storyAssetNoThing =>
      'Ninguna de tus cosas encaja. Añade primero la cosa; no se guardó nada.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name ya tiene este recordatorio. Cambia su fecha o consérvalo; no se crea un segundo.';
  }

  @override
  String get storyStudyTypeCourse => 'Curso';

  @override
  String get storyStudyTypeBook => 'Libro';

  @override
  String get storyStudyNameTooLong =>
      'Este nombre es demasiado largo. Usa como máximo 80 caracteres.';

  @override
  String get srcErrSignRule =>
      'Elige cómo muestra este extracto el dinero que sale: con un menos o con un más.';

  @override
  String get srcErrCurrency => 'Elige la moneda de este extracto.';

  @override
  String get srcErrEncrypted =>
      'Este archivo está protegido con contraseña. No se leyó nada.';

  @override
  String get srcErrNotStatement =>
      'Este archivo no se pudo leer como extracto. No cambió nada.';

  @override
  String get srcErrNoTextPdf =>
      'Este PDF no tiene texto, parece un escaneo. No se leyó nada.';

  @override
  String get srcErrTooLarge =>
      'Este archivo es demasiado grande. No se leyó nada.';

  @override
  String get srcErrAccount =>
      'Elige la cuenta a la que pertenece este extracto.';

  @override
  String get srcErrDateOrder =>
      'Elige cómo están escritas las fechas de este extracto: primero el día o primero el mes.';

  @override
  String get storyTaskStateOpen => 'Por hacer';

  @override
  String get storyTaskStateDone => 'Hecho';

  @override
  String get storyTaskDayPast =>
      'Este día es anterior al día en que lo escribiste. Elige ese día o uno posterior.';

  @override
  String get storyTaskDayWeek =>
      'Este día no está en la semana que indicaste. Elige un día de esa semana.';

  @override
  String get storyTaskCloseOnly =>
      'Solo se guarda si completa una de tus tareas pendientes.';

  @override
  String get recordsPdfButton => 'Crear PDF legible';

  @override
  String get recordsPdfHint =>
      'O descarga todos tus registros en un solo PDF para leer o imprimir: agrupados por tipo y día, gratis y sin cifrar.';

  @override
  String get recordsPdfExportRow =>
      'PDF legible de todos mis registros (gratis)';

  @override
  String get recordsPdfTitle => 'Mis registros';

  @override
  String get recordsPdfFileIntro =>
      'Este archivo contiene tus propios registros de LifeOS. No está cifrado: guárdalo en un sitio seguro.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Creado el $date';
  }

  @override
  String get recordsPdfContents => 'Contenido';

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
  String get recordsPdfGroupToday => 'Días, notas y resúmenes';

  @override
  String get recordsPdfGroupRoutines => 'Rutinas y hábitos';

  @override
  String get recordsPdfGroupGoals => 'Metas';

  @override
  String get recordsPdfGroupHealth => 'Salud';

  @override
  String get recordsPdfGroupNutrition => 'Nutrición';

  @override
  String get recordsPdfGroupEducation => 'Aprendizaje';

  @override
  String get recordsPdfGroupFinance => 'Dinero';

  @override
  String get recordsPdfGroupBelongings => 'Pertenencias y vehículos';

  @override
  String get recordsPdfGroupMemory => 'Memoria';

  @override
  String get recordsPdfGroupRecords => 'Registros';

  @override
  String get recordsPdfGroupSettings => 'Ajustes';

  @override
  String get recordsPdfGroupHistory => 'Historial y copias guardadas';

  @override
  String get recordsPdfGroupOther => 'Otros registros';

  @override
  String get recordsPdfNoDate => 'Sin fecha';

  @override
  String get recordsPdfDeleted => 'Eliminado';

  @override
  String get recordsPdfNotInFile => 'no está en este archivo';

  @override
  String get recordsPdfBinary => 'contenido de archivo (en la exportación ZIP)';

  @override
  String get recordsPdfUnreadableValue =>
      'no se pudo leer (en la exportación ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Estos tipos aún no tienen lugar; sus registros están en \"Otros registros\":';

  @override
  String get recordsPdfIncomplete =>
      'Estos tipos no se pudieron leer y no están en este archivo:';

  @override
  String get recordsPdfYes => 'sí';

  @override
  String get recordsPdfNo => 'no';

  @override
  String get recordsPdfScriptNote =>
      'Parte del texto usa una escritura que este PDF no puede dibujar. La exportación ZIP legible la contiene tal cual.';

  @override
  String searchTabRecords(int count) {
    return 'Historial ($count)';
  }

  @override
  String get searchRecordGone => 'Este registro ya no se puede mostrar.';

  @override
  String get searchRecordRelated => 'Registros relacionados';

  @override
  String searchAnswerTotal(String amount) {
    return 'Total de estos registros: $amount';
  }

  @override
  String get storyHistoryOpen => 'Guardado a partir de tus palabras';

  @override
  String get storyHistoryTitle => 'Guardado a partir de tus palabras';

  @override
  String get storyHistoryEmpty =>
      'Aún no se ha guardado nada a partir de tus palabras.';

  @override
  String get storyHistorySaved => 'Guardado';

  @override
  String get storyHistoryChanged => 'Corregido';

  @override
  String get storyHistoryDeleted => 'Eliminado';

  @override
  String get storyHistoryCorrect => 'Corregir';

  @override
  String get storyHistoryDeleteAsk =>
      '¿Eliminar este registro? Puedes deshacerlo justo después.';

  @override
  String get storyHistoryDone => 'Listo';

  @override
  String get storyHistoryNotDone => 'No se pudo cambiar. No se guardó nada.';

  @override
  String get storyHistoryUndoLate =>
      'Cambió de nuevo desde entonces. No se deshizo nada.';

  @override
  String get storyHistoryAmount => 'Importe';

  @override
  String get storyHistoryNote => 'Nota';

  @override
  String get storyHistoryWords => 'O escribe la corrección';

  @override
  String get storyHistoryValueOther => 'Hay un dato más guardado';

  @override
  String get storyTasksOpen => 'Por hacer';

  @override
  String get storyTasksDone => 'Hecho hoy';

  @override
  String get assistantSaveSettingTitle => 'Siri puede guardar';

  @override
  String get assistantSaveSettingSub =>
      'Lo que le dices a Siri va al cuadro del chat. Nada se guarda sin tu sí.';

  @override
  String get assistantMemorySettingTitle => 'Siri puede consultar tu memoria';

  @override
  String get assistantMemorySettingSub =>
      'Abre la app con tu pregunta. Las respuestas salen solo de tus propios registros, con sus fuentes, y nunca con el teléfono bloqueado.';

  @override
  String get periodAiAsk => 'Que la IA elija lo destacado';

  @override
  String get periodAiLabel =>
      'Elegido por IA · cada número calculado de tus registros';

  @override
  String get periodAiNothing => 'No hay nada que mostrar con su prueba.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, número de registros: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: $value en total';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: $value en promedio';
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
    return 'Fuentes: $_temp0';
  }

  @override
  String get crisisBodyOfficial =>
      'Gracias por escribir esto. LifeOS no puede ayudar en una emergencia y este texto no se envió a la IA. Si estás en peligro inmediato, llama al número de emergencias local.';

  @override
  String get crisisNoCheckedLine =>
      'Aquí no tenemos una línea de ayuda verificada para tu país. El número de emergencias local ayuda en cualquier momento.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Llamar a $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Fuente: $host, leída el $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Número de emergencias: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Promedio: $value · registros: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Mínimo: $low · máximo: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Total: $value';
  }

  @override
  String get searchHealthNote =>
      'Solo tus propios registros, sumados. Esto no es una evaluación médica.';

  @override
  String crisisLinesCountry(String country) {
    return 'Estos números son para el país donde parece estar este teléfono ($country), según su red móvil o su zona horaria. Si estás en otro lugar, llama al número de emergencias de allí.';
  }

  @override
  String get imageTextEntry => 'Leer texto de una foto';

  @override
  String get imageTextTitle => 'Texto de una foto';

  @override
  String get imageTextIntro =>
      'La foto se lee en este teléfono. No se envía a ningún lado y se borra cuando sales de esta pantalla. No se guarda nada hasta que tú envíes el texto.';

  @override
  String get imageTextUnavailable =>
      'Este teléfono todavía no puede leer el texto de una foto. Puedes escribir el texto.';

  @override
  String get imageTextFromGallery => 'Elegir una foto';

  @override
  String get imageTextFromCamera => 'Tomar una foto';

  @override
  String get imageTextCropHint =>
      'Arrastra sobre la foto para leer solo una parte.';

  @override
  String get imageTextReadPart => 'Leer esta parte';

  @override
  String get imageTextWholePhoto => 'Foto completa';

  @override
  String get imageTextNothingFound =>
      'No se encontró texto aquí. Prueba otra parte u otra foto.';

  @override
  String get imageTextFailed => 'No se pudo leer esta foto. Prueba con otra.';

  @override
  String get imageTextCheckFigures =>
      'Revisa las líneas marcadas: los errores de lectura suelen estar en los números. Puedes corregir cada línea.';

  @override
  String get imageTextUse => 'Usar este texto';

  @override
  String get affordTitle => '¿Me lo puedo permitir?';

  @override
  String get affordIntro =>
      'Tus propios registros de dinero de los últimos tres meses completos, junto al precio que escribas. No es asesoría financiera; tú decides.';

  @override
  String get affordPriceLabel => 'Precio';

  @override
  String affordPriceLine(String price) {
    return 'El precio que escribiste: $price';
  }

  @override
  String get affordPriceInvalid => 'Escribe un monto, como 120 o 120.50.';

  @override
  String get affordMoneyIn => 'Ingresos';

  @override
  String get affordMoneyOut => 'Gastos';

  @override
  String get affordNoRecords => 'sin registros';

  @override
  String get affordNothing =>
      'Tus registros no tienen movimientos de dinero de los últimos tres meses completos que se puedan mostrar, o el área de finanzas está desactivada.';

  @override
  String get weeklySupportTitle => 'Lo que sigues, semana a semana';

  @override
  String get weeklySupportIntro =>
      'Para cada cosa que elegiste, tus propios registros de las últimas dos semanas completas, uno al lado del otro. Sin metas ni consejos; tú decides qué hacer.';

  @override
  String get weeklySupportNoneChosen =>
      'Elige lo que quieres seguir cada semana.';

  @override
  String get weeklySupportNothing =>
      'No hay registros para mostrar en esta semana.';

  @override
  String get weeklySupportChoose => 'Elegir qué seguir';

  @override
  String get experimentTitle => 'Tu experimento personal';

  @override
  String get experimentIntro =>
      'Elige algo que registras y algo que mides. La app pone los días con lo primero junto a los demás días, solo con tus registros y en este teléfono.';

  @override
  String get experimentStart => 'Empezar un experimento';

  @override
  String get experimentConditionLabel => 'Días con';

  @override
  String get experimentOutcomeLabel => 'Mirar';

  @override
  String get experimentConsent =>
      'Desde hoy la app lee tus registros de salud en este teléfono para poner estos dos lado a lado. Nada sale del teléfono. Esto no muestra una causa y no es consejo médico. Puedes detenerlo cuando quieras; entonces no se guarda nada del experimento.';

  @override
  String get experimentAgree => 'Estoy de acuerdo';

  @override
  String experimentDaysWith(String thing) {
    return 'Días con $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Días sin $thing';
  }

  @override
  String get experimentNoCause =>
      'Esto no muestra una causa: son solo tus registros lado a lado.';

  @override
  String get experimentStop => 'Detener el experimento';

  @override
  String get experimentTooEarly =>
      'Todavía no pasó un día completo desde el inicio.';

  @override
  String get experimentNothing =>
      'No hay registros para mostrar en estos días.';

  @override
  String get decisionNotWhole =>
      'No se muestra aquí: estos registros están desactivados o no se pueden leer completos.';

  @override
  String get stripKindAsset => 'Tus cosas';

  @override
  String get stripKindTracker => 'Nueva medición';

  @override
  String get stripKindCategory => 'Nueva categoría';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Regla de categoría';

  @override
  String get stripKindBudget => 'Presupuesto';

  @override
  String get stripKindFinanceGoal => 'Meta de ahorro';

  @override
  String get stripKindSubscription => 'Suscripción';

  @override
  String get stripKindPortfolio => 'Inversión';

  @override
  String get stripKindStudy => 'Estudio';

  @override
  String get stripKindWorkout => 'Entrenamiento';

  @override
  String get stripKindMeal => 'Comida';

  @override
  String get stripKindBody => 'Medida corporal';

  @override
  String get stripKindVitals => 'Pulso y presión arterial';

  @override
  String get stripKindTask => 'Tarea';

  @override
  String get stripKindRoutine => 'Rutina';

  @override
  String get stripKindLifePlan => 'Plan de vida';

  @override
  String get stripKindLifePlanProgress => 'Avance del plan';

  @override
  String get stripKindHabitCheck => 'Hábito';

  @override
  String get stripKindJournal => 'Diario';

  @override
  String get stripKindOther => 'Registro';

  @override
  String get stripFieldEntity => 'Vinculado a';

  @override
  String get stripFieldName => 'Nombre';

  @override
  String get stripFieldTitle => 'Título';

  @override
  String get stripFieldCategory => 'Categoría';

  @override
  String get stripFieldPeriod => 'Periodo';

  @override
  String get stripFieldNextCharge => 'Próximo cobro';

  @override
  String get stripFieldPattern => 'Palabras de la nota';

  @override
  String get stripFieldType => 'Tipo';

  @override
  String get stripFieldQuantity => 'Cantidad';

  @override
  String get stripFieldAmountTold => 'Monto que dijiste';

  @override
  String get stripFieldRole => 'El monto es';

  @override
  String get stripFieldThing => 'Cosa';

  @override
  String get stripFieldThingKind => 'Tipo de cosa';

  @override
  String get stripFieldBoughtOn => 'Comprado el';

  @override
  String get stripFieldWarranty => 'Garantía hasta';

  @override
  String get stripFieldReminder => 'Recordatorio';

  @override
  String get stripFieldDue => 'Vence';

  @override
  String get stripFieldKm => 'A los kilómetros';

  @override
  String get stripFieldCadence => 'Con qué frecuencia';

  @override
  String get stripFieldTarget => 'Meta';

  @override
  String get stripFieldUnit => 'Unidad';

  @override
  String get stripFieldMinutes => 'Minutos';

  @override
  String get stripFieldFoods => 'Alimentos';

  @override
  String get stripFieldCalories => 'Calorías';

  @override
  String get stripFieldGrams => 'Gramos';

  @override
  String get stripFieldMeal => 'Comida';

  @override
  String get stripFieldMetric => 'Medición';

  @override
  String get stripFieldLower => 'Valor inferior';

  @override
  String get stripFieldUpper => 'Valor superior';

  @override
  String get stripFieldActivity => 'Actividad';

  @override
  String get stripFieldState => 'Estado';

  @override
  String get stripFieldCloses => 'Termina la tarea';

  @override
  String get stripFieldRoutine => 'Rutina';

  @override
  String get stripFieldDays => 'Días';

  @override
  String get stripFieldHorizon => 'Horizonte';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Avance';

  @override
  String get stripFieldText => 'Texto';

  @override
  String get stripFieldPreview => 'Vista previa';

  @override
  String get stripFieldCourse => 'Curso o libro';

  @override
  String get stripFieldOther => 'Dato';

  @override
  String get stripEntityNone => 'Ninguno de estos';

  @override
  String get stripEntityChoose =>
      'Varios de tus registros tienen este nombre. Elige uno, o ninguno.';

  @override
  String get stripValueUnreadable => 'no está claro';

  @override
  String get stripPeriodQuarterly => 'Cada tres meses';

  @override
  String get stripPortfolioTypeStock => 'Acción';

  @override
  String get stripPortfolioTypeCrypto => 'Cripto';

  @override
  String get stripPortfolioTypeGold => 'Oro';

  @override
  String get stripPortfolioRoleUnit => 'Precio de uno';

  @override
  String get stripPortfolioRoleTotal => 'Total pagado';

  @override
  String get stripPortfolioRoleValue => 'Valor actual que dijiste';

  @override
  String stripProblemAsked(String field) {
    return 'Aún no dijiste $field. Tócalo para darlo.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field no es un día. Elige un día.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field es posterior a hoy. Elige hoy o un día anterior.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field debe ser posterior a hoy.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field es demasiado largo. Acórtalo.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field debe ser mayor que cero.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field está fuera de los valores que se pueden guardar. Revísalo.';
  }

  @override
  String get stripProblemMoodRange =>
      'El ánimo es un número entero del 1 al 5.';

  @override
  String stripProblemUnit(String field) {
    return 'La unidad de $field no corresponde. Revísala.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Elige $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field no aparece en tus palabras. Revísalo.';
  }

  @override
  String get stripProblemPressureOrder =>
      'El valor inferior debe ser menor que el superior.';

  @override
  String get stripAlreadySavedThatDay => 'Ya guardaste uno así ese día.';

  @override
  String get storyFinanceRuleExists =>
      'Ya tienes esta regla. No se agrega nada nuevo.';

  @override
  String storyAssetThingExists(String name) {
    return '$name ya está entre tus cosas. Se queda como está; no se crea otro.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value min';
  }

  @override
  String stripUnitHours(String value) {
    return '$value h';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String stripUnitCups(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tazas',
      one: '1 taza',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value de 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value lpm';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value %';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unidades',
      one: '1 unidad',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Persona';

  @override
  String get stripEntityKindAccount => 'Cuenta';

  @override
  String get stripEntityKindPlace => 'Lugar';

  @override
  String get stripEntityKindThing => 'Cosa';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Esta suscripción se lleva en $currency. Un cambio en otra moneda no se hace y no se convierte nada.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name está guardado como otro tipo de inversión. No se cambia el tipo; no se guardó nada.';
  }

  @override
  String get stripCurrencyKept =>
      'Esto se lleva en otra moneda. Un cambio en otra moneda no se hace y no se convierte nada.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Tus movimientos no se pueden leer aquí, así que esta regla no tiene vista previa. No se guarda nada.';

  @override
  String get stripSourceBank => 'tu estado de cuenta';

  @override
  String get stripSourceFile => 'un archivo que importaste';

  @override
  String get searchWordOther => 'Otro';

  @override
  String get searchWordAssetStock => 'Acciones';

  @override
  String get searchWordAssetCrypto => 'Cripto';

  @override
  String get searchWordAssetGold => 'Oro';

  @override
  String get searchWordAssetCash => 'Efectivo';

  @override
  String get searchWordBiweekly => 'Cada dos semanas';

  @override
  String get searchWordQuarterly => 'Cada tres meses';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'En pausa';

  @override
  String get searchWordStopped => 'Abandonado';

  @override
  String get searchWordCompleted => 'Completado';

  @override
  String get searchWordStudy => 'Estudio';

  @override
  String get meaningConsentTitle =>
      'Búsqueda por significado con un servicio externo';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Para encontrar tus registros por lo que significan y no solo por sus palabras, LifeOS envía a $recipient, en $country: el texto de los registros y de los recuerdos guardados que la búsqueda puede leer (solo las áreas que activaste), las palabras que buscas y un código de tu cuenta (no tu nombre ni tu correo). El servicio convierte los textos en números y los devuelve. No se envía nada antes de que aceptes aquí.';
  }

  @override
  String get meaningConsentHealth =>
      'Estos textos pueden contener datos de salud. Al aceptar, das tu consentimiento explícito para esta transferencia. Es independiente de todos los demás permisos, y decir que no no cambia nada más.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient usa los textos solo para crear estos números, para nada más. No los guarda más tiempo del necesario para responder y borra todo lo que tiene de tu cuenta a más tardar 30 días después de que retires el permiso. En este teléfono, los números solo se guardan mientras la app está abierta.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Puedes retirar el permiso cuando quieras. La búsqueda vuelve a usar solo palabras, los números de este teléfono se borran y se pide a $recipient que borre lo que tiene de tu cuenta.';
  }

  @override
  String get meaningConsentOn => 'Permitido';

  @override
  String get meaningConsentOff => 'No permitido';

  @override
  String get meaningConsentGrant => 'Acepto';

  @override
  String get meaningConsentWithdraw => 'Retirar';

  @override
  String get meaningConsentFailed =>
      'No se pudo guardar. Tu elección sigue como estaba.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Permiso retirado. $recipient aún no confirmó el borrado; LifeOS vuelve a pedirlo cada vez que abres esta página.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '¿Dar $value también a otros registros con las palabras «$words»?';
  }

  @override
  String get correctionLearnOnce => 'Solo esta vez';

  @override
  String get correctionLearnAlways => 'Siempre';

  @override
  String get correctionLearnPreviewTitle => 'Antes de que cambie algo';

  @override
  String get correctionLearnPreviewSub =>
      'Estos registros guardados tienen las mismas palabras. Desmarca los que deben quedar como están. Cada cambio se puede deshacer por separado en el historial.';

  @override
  String get correctionLearnPreviewNone =>
      'Ningún otro registro guardado cambiaría. La regla vale para lo que cuentes a partir de ahora.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Ahora: $from · nuevo: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Una regla para las mismas palabras ya da $value. Retírala primero.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Retirar esa regla';

  @override
  String get correctionLearnApply => 'Guardar la regla';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Regla guardada. Cambiados: $changed · dejados como estaban: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'La regla no se guardó. No se cambió nada.';

  @override
  String get correctionRulesTitle => 'Aprendido de tus correcciones';

  @override
  String get correctionRulesEmpty =>
      'Aún no hay reglas. Después de una corrección puedes elegir «Siempre».';

  @override
  String correctionRulesRule(String words, String value) {
    return '«$words»: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Retirada';

  @override
  String get correctionRulesWithdraw => 'Retirar';

  @override
  String get correctionRulesWithdrawAsk =>
      '¿Retirar esta regla? A partir de ahora no cambiará nada.';

  @override
  String get correctionRulesWithdrawUndo => 'Retirar y deshacer sus cambios';

  @override
  String get correctionRulesWithdrawKeep => 'Retirar y conservar sus cambios';

  @override
  String get correctionRulesErase => 'Borrar';

  @override
  String get correctionRulesEraseAsk =>
      '¿Borrar esta regla del teléfono? Lo que cambió queda como está.';

  @override
  String correctionRulesLeft(int count) {
    return 'Cambiados de nuevo desde entonces, dejados como están: $count';
  }

  @override
  String get correctionLearnWords =>
      'La regla vale para registros con todas estas palabras (toca una para dejarla fuera):';

  @override
  String chatEntryFrom(String area) {
    return 'Desde $area';
  }

  @override
  String get chatEntryHide => 'Ocultar';

  @override
  String get chatEntryExampleHealth =>
      'Por ejemplo: dormí 7 horas, tomé 2 litros de agua';

  @override
  String get chatEntryExampleFinance => 'Por ejemplo: gasté 40 en el almuerzo';

  @override
  String get chatEntryExampleEducation =>
      'Por ejemplo: estudié inglés 30 minutos';

  @override
  String get chatEntryExampleLife =>
      'Por ejemplo: salí a correr temprano, llamar a mamá el viernes';

  @override
  String get chatEntryExampleVehicle =>
      'Por ejemplo: servicio del auto hoy a los 45.000 km';
}
