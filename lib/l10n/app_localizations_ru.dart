// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get health => 'Здоровье';

  @override
  String get finance => 'Финансы';

  @override
  String get education => 'Образование';

  @override
  String get life => 'Жизнь';

  @override
  String get profile => 'Профиль';

  @override
  String get steps => 'Шаги';

  @override
  String get sleep => 'Сон';

  @override
  String get heartRate => 'Пульс';

  @override
  String get weight => 'Вес';

  @override
  String get budget => 'Бюджет';

  @override
  String get goals => 'Цели';

  @override
  String get journal => 'Дневник';

  @override
  String get vehicle => 'Транспорт';

  @override
  String get today => 'Сегодня';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get add => 'Добавить';

  @override
  String get search => 'Поиск';

  @override
  String get loading => 'Загрузка...';

  @override
  String get error => 'Ошибка';

  @override
  String get success => 'Успех';

  @override
  String get retry => 'Повторить';

  @override
  String get version => 'Версия';

  @override
  String get calories => 'Калории';

  @override
  String get protein => 'Белки';

  @override
  String get carbs => 'Углеводы';

  @override
  String get fat => 'Жиры';

  @override
  String get fiber => 'Клетчатка';

  @override
  String get water => 'Вода';

  @override
  String get medicalDisclaimerTitle => 'Медицинский отказ от ответственности';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS — это инструмент для отслеживания персональных показателей здоровья. Приложение не предназначено для диагностики, лечения заболеваний или предоставления медицинских рекомендаций. Данные и выводы в приложении не заменяют квалифицированного медицинского специалиста.\n\nНе принимайте решения о здоровье, опираясь только на данные LifeOS. Перед изменением приёма лекарств, лечения или началом новой программы обязательно проконсультируйтесь с лицензированным врачом.\n\nВ экстренной ситуации немедленно позвоните по местному номеру экстренной помощи.\n\nИспользование LifeOS означает, что вы принимаете эти условия.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Я прочитал(а) и принимаю условия';

  @override
  String get medicalDisclaimerAcceptButton => 'Продолжить';

  @override
  String get medicalDisclaimerCloseButton => 'Закрыть';

  @override
  String get close => 'Закрыть';

  @override
  String get restorePurchases => 'Восстановить';

  @override
  String get restoreCompleted => 'Восстановление завершено.';

  @override
  String get subscriptionActivated => 'Ваша подписка активирована.';

  @override
  String get addVehicle => 'Добавить транспортное средство';

  @override
  String get invalidNumber => 'Введите корректное число';

  @override
  String get biologicalAge => 'Биологический возраст';

  @override
  String get brainTopBarLabel => 'Мозг';

  @override
  String get brainCrossPatternsHero => 'Перекрёстные закономерности.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'Не удалось загрузить аналитику: $error';
  }

  @override
  String get brainAskSectionLabel => 'СПРОСИТЬ МОЗГ';

  @override
  String get brainAskHelper =>
      'Задай вопрос на основе своих жизненных данных — например: «что я делаю в дни, когда лучше всего сплю?»';

  @override
  String get brainAskThinking => 'Мозг думает…';

  @override
  String get brainAskButton => 'Спросить мозг';

  @override
  String get brainDisclaimerShort =>
      'Рекомендации носят информационный характер; это не диагноз и не инвестиционный совет.';

  @override
  String get brainInsightsEmpty =>
      'Паттернов пока нет — мозгу нужно минимум 5 дней пересекающихся данных.\nОтмечайте одни и те же два показателя (например, настроение + сон) 5 дней подряд — и здесь появится ваша первая связь между сферами.';

  @override
  String get brainInsightsEmptyCta => 'Начать с шаблона';

  @override
  String get brainInsightActionCta => 'Превратить в рутину';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'Я обнаружил $total связей — из них $strong сильных сигналов. На какую хотите взглянуть?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Все · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Сильные · $count';
  }

  @override
  String get brainInsightsLast90Days => 'ПОСЛЕДНИЕ 90 ДНЕЙ';

  @override
  String get brainNoStrongInFilter =>
      'В этом фильтре нет сильных закономерностей.';

  @override
  String get brainCorrelationFootnote =>
      'Закономерности — это корреляции. Сила ≥ 0.85 надёжна · 0.60–0.85 возможна. Они не означают причинно-следственной связи — это сигналы, меняющиеся вместе.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Когда «$a» растёт, «$b» тоже склонен расти.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Когда «$a» растёт, «$b» склонен падать.';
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
  String get brainInsightHideWrong => 'Неверно · скрыть';

  @override
  String get brainMiniChartInsufficient => 'недостаточно данных';

  @override
  String get brainAskFieldHint => 'Задайте мозгу вопрос…';

  @override
  String get brainAnswerNeedsModel =>
      'Для чата нужна ИИ-модель на устройстве (Настройки → «Загрузить ИИ мозга»). А пока закономерности выше показывают связи, выявленные из ваших данных по мере того, как вы отмечаете привычки.';

  @override
  String get brainAnswerRoleTag => 'МОЗГ';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'На основе $count ячеек — только ваши данные.';
  }

  @override
  String get brainSettingsTopBar => 'Настройки мозга';

  @override
  String get brainSettingsSubtitle =>
      'Состояние, конфиденциальность и управление вашим мозгом на устройстве — всё под вашим контролем.';

  @override
  String get brainSettingsPrivacySection => '🔒 КОНФИДЕНЦИАЛЬНОСТЬ';

  @override
  String get brainSettingsAiModelSection => '🧩 СТАТУС ИИ-МОДЕЛИ';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'Не удалось прочитать статус модели: $error';
  }

  @override
  String get brainSettingsPreparing => 'Подготовка…';

  @override
  String get brainSettingsDownloadAi => 'Загрузить ИИ мозга';

  @override
  String get brainModelDownloadConfirmTitle => 'Скачать ИИ-модель?';

  @override
  String get brainModelDownloadConfirmBody =>
      'ИИ-модель на устройстве — это большая загрузка (~2,4 ГБ). Рекомендуется Wi-Fi — в мобильной сети возможны расходы. Это необязательно: всё остальное в LifeOS работает без неё, и ваши данные не покидают устройство.';

  @override
  String get brainModelDownloadConfirmCta => 'Скачать';

  @override
  String get brainSettingsCycleSection => '🩸 ОТСЛЕЖИВАНИЕ МЕНСТРУАЦИИ / ЦИКЛА';

  @override
  String get brainSettingsCycleDesc =>
      'Всё остаётся только на вашем устройстве. Если включить, на экране «Сегодня» появится карточка цикла; данные о фазе войдут в аналитику вместе с настроением и сном.';

  @override
  String get brainSettingsOpenCycleTracking => 'Включить отслеживание цикла';

  @override
  String get brainSettingsCycleCardOpened =>
      'Карточка цикла включена на экране «Сегодня».';

  @override
  String get brainSettingsStatsSection => '📊 СТАТИСТИКА МОЗГА';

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
    return 'Не удалось прочитать количество ячеек: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 СБРОСИТЬ МОЗГ';

  @override
  String get brainSettingsResetDesc =>
      'Безвозвратно удаляет все ячейки знаний в вашем мозге. Отменить нельзя — будьте осторожны.';

  @override
  String get brainSettingsResetting => 'Сброс…';

  @override
  String get brainSettingsResetButton => 'Сбросить мозг';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'Ваш мозг остаётся на устройстве в зашифрованном виде. Рекомендации носят информационный характер; это не диагноз и не инвестиционный совет.';

  @override
  String get brainSettingsPrivacyCard =>
      'Ваш мозг на 100% находится на устройстве и зашифрован (sqlite3mc). Никакие личные данные его не покидают. Наружу уходят только анонимные запросы для цен/новостей/погоды.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'ИИ-мозг ещё не загружен. После загрузки он автоматически структурирует ваши дни, и вы сможете задавать мозгу личные вопросы. А пока мозг находит закономерности только из информации, введённой вручную.';

  @override
  String get brainSettingsModelLabel => 'Модель';

  @override
  String get brainSettingsTierLabel => 'Уровень';

  @override
  String get brainSettingsStatusLabel => 'Статус';

  @override
  String get brainSettingsStatusLoaded => 'Загружено';

  @override
  String get brainSettingsStatusDownloaded => 'Загружено';

  @override
  String get brainSettingsStatusNotDownloaded => 'Не загружено';

  @override
  String get brainSettingsCapabilitiesLabel => 'Возможности';

  @override
  String get brainTierBasic => 'Базовый (только текст)';

  @override
  String get brainTierStandard => 'Стандартный (текст + RAG)';

  @override
  String get brainTierFull => 'Полный (мультимодальный)';

  @override
  String get brainTierNone => 'Нет';

  @override
  String get brainCapabilityGenerate => 'Генерация текста';

  @override
  String get brainCapabilityEmbed => 'Семантический поиск';

  @override
  String get brainCapabilityFunctionCall => 'Структурированное извлечение';

  @override
  String get brainCapabilityTranscribe => 'Речь в текст';

  @override
  String get brainCapabilityVision => 'Распознавание изображений';

  @override
  String get brainSettingsCellCountEmpty =>
      'В вашем мозге пока нет ячеек знаний. Засейте его через «Настройку мозга» или обработайте день через «Z-отчёт».';

  @override
  String brainSettingsCellCount(Object count) {
    return 'В вашем мозге $count ячеек знаний.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'Загрузка ИИ-модели… Первая модель большая (~2,4 ГБ) — рекомендуется Wi-Fi. Статус обновится по завершении.';

  @override
  String get brainSettingsDownloadSuccess =>
      'ИИ-мозг готов ✅ — рекомендации теперь будут создаваться на устройстве.';

  @override
  String get brainSettingsDownloadFailed =>
      'Не удалось загрузить модель. Требуется: сеть + достаточно памяти устройства (токен HuggingFace для embedder/1B). Можно попробовать снова.';

  @override
  String get brainSettingsResetDone => 'Ваш мозг сброшен.';

  @override
  String get brainSettingsResetDialogBody =>
      'ВСЕ ячейки знаний в вашем мозге (профиль здоровья, цели, обработанные дни, выявленные закономерности) будут безвозвратно удалены.';

  @override
  String get brainSettingsResetIrreversible => 'Это действие нельзя отменить.';

  @override
  String get brainSettingsCancel => 'Отмена';

  @override
  String get brainSetupTopBar => 'Настройка мозга';

  @override
  String get brainSetupTitle => 'Засейте свой мозг';

  @override
  String get brainSetupSubtitle =>
      'Информация, которую вы вводите, остаётся НА ВАШЕМ УСТРОЙСТВЕ и формирует ваш персональный мозг. Ничего не отправляется в облако — делитесь сколько хотите, всё по желанию.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 ПРОФИЛЬ ЗДОРОВЬЯ';

  @override
  String get brainSetupHealthDesc =>
      'Чтобы мозг сохранял безопасность рекомендаций — то, что вы добавляете, не диагноз, а лишь контекст.';

  @override
  String get brainSetupDiseasesLabel => 'Заболевания';

  @override
  String get brainSetupDiseasesHint => 'напр. диабет 2 типа';

  @override
  String get brainSetupAllergiesLabel => 'Аллергии';

  @override
  String get brainSetupAllergiesHint => 'напр. арахис, пыльца';

  @override
  String get brainSetupMedicationsLabel => 'Лекарства';

  @override
  String get brainSetupMedicationsHint => 'напр. метформин';

  @override
  String get brainSetupSupplementsLabel => 'Добавки';

  @override
  String get brainSetupSupplementsHint => 'напр. витамин D, омега-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 Я СЕЙЧАС';

  @override
  String get brainSetupCurrentSelfHint =>
      'Как бы вы описали себя прямо сейчас?';

  @override
  String get brainSetupDreamSelfSection => '✨ Я В МЕЧТАХ';

  @override
  String get brainSetupDreamSelfHint => 'Кем вы хотите стать?';

  @override
  String get brainSetupGoalsSection => '🎯 ЦЕЛИ';

  @override
  String get brainSetupGoalsDesc => 'Могут быть конкретными или абстрактными.';

  @override
  String get brainSetupGoalsLabel => 'Ваши цели';

  @override
  String get brainSetupGoalsHint => 'Пробежать марафон / Меньше экрана…';

  @override
  String get brainSetupSeeding => 'Создание мозга…';

  @override
  String get brainSetupBuildButton => 'Создать мой мозг';

  @override
  String get brainSetupSkipButton => 'Пока пропустить';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Добавьте хотя бы одну информацию, чтобы создать мозг (заболевание, цель или «я сейчас»).';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'Ваш мозг создан на основе $count единиц информации.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'Ваш мозг создан на основе $count единиц информации. Теперь он готов читать ваши дни только из ваших данных.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Не найдено информации для добавления в мозг. При желании заполните поля и попробуйте снова.';

  @override
  String get brainSetupResultRoleTag => 'МОЗГ · СОЗДАН';

  @override
  String get brainSetupDisclaimer =>
      'Информация, которую вы вводите, остаётся на вашем устройстве. Рекомендации носят информационный характер; это не диагноз и не инвестиционный совет.';

  @override
  String get brainSetupAddButton => 'Добавить';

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
  String get brainZReportTopBar => 'Z-отчёт';

  @override
  String get brainZReportTitle => 'Обработать день в мозг';

  @override
  String get brainZReportSubtitle =>
      'Вечером опишите свой день в нескольких предложениях — мозг учится только на ВАШИХ данных и остаётся приватным на устройстве.';

  @override
  String get brainZReportVoiceSection => '🎙 ГОЛОСОВОЙ ОТЧЁТ';

  @override
  String get brainZReportVoiceDesc =>
      'Начните запись, расскажите о дне, остановите. После расшифровки можно отредактировать текст ниже — или ввести его вручную.';

  @override
  String get brainZReportFoodSection => '🍽 ФОТО ЕДЫ';

  @override
  String get brainZReportFoodDesc =>
      'Фотографируйте свои блюда — когда ИИ будет готов, он автоматически анализирует каждый снимок (вид еды + порция).';

  @override
  String get brainZReportTakePhoto => 'Сделать фото';

  @override
  String get brainZReportPickGallery => 'Выбрать из галереи';

  @override
  String get brainZReportAutoAnalyzed =>
      'Анализируется автоматически, когда ИИ будет готов.';

  @override
  String get brainZReportProcessSection => '📝 ОБРАБОТАТЬ ДЕНЬ';

  @override
  String get brainZReportProcessing => 'Мозг обрабатывает…';

  @override
  String get brainZReportEmptyNote =>
      'Чтобы обработать, сначала опишите день в нескольких предложениях или добавьте фото еды.';

  @override
  String get brainZReportNoMetrics =>
      'Из этого отчёта пока не удалось извлечь ничего измеримого. Когда ИИ-мозг будет загружен, он автоматически структурирует ваш день.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count измерений обработано в мозг. Ваш день стал частью ваших межсферных закономерностей.';
  }

  @override
  String get brainZReportResultRoleTag => 'МОЗГ · ОБРАБОТАНО';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Эти метрики ожидают подтверждения (возможен двойной учёт): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Что вы сегодня делали? Напр.: «Выпил 2 литра воды, прошёл 8 тысяч шагов, вечером гулял 30 минут…»';

  @override
  String get brainZReportTranscribing => 'Расшифровка…';

  @override
  String get brainZReportStopRecording => 'Остановить запись';

  @override
  String get brainZReportStartRecording => 'Начать запись';

  @override
  String get brainZReportRecordingPulse => 'Запись';

  @override
  String get brainZReportDisclaimer =>
      'Захваченные данные остаются на вашем устройстве. Рекомендации носят информационный характер; это не диагноз и не инвестиционный совет.';

  @override
  String get brainCycleOptInQuestion =>
      'Хотите отслеживать менструацию / цикл?';

  @override
  String get brainCycleOptInPrivacy =>
      'Всё остаётся только на вашем устройстве и никогда его не покидает. Вы можете отключить и удалить все данные в любой момент.';

  @override
  String get brainCycleOptInYes => 'Да, настроить';

  @override
  String get brainCycleOptInNo => 'Нет';

  @override
  String get brainCycleOptInSkip => 'Пока пропустить';

  @override
  String get brainCycleSetupTitle => 'НАСТРОЙКА ЦИКЛА';

  @override
  String get brainCycleAvgLength => 'Средняя длина цикла';

  @override
  String get brainCycleLastPeriodStart => 'Начало последней менструации';

  @override
  String get brainCycleRegularityLabel => 'Регулярность';

  @override
  String get brainCycleStatusOptional => 'Статус (необязательно)';

  @override
  String get brainCycleClear => 'очистить';

  @override
  String get brainCycleSaving => 'Сохранение…';

  @override
  String get brainCycleSave => 'Сохранить';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value дн.';
  }

  @override
  String get brainCycleChange => 'изменить';

  @override
  String get brainCycleTodaysPhase => 'СЕГОДНЯШНЯЯ ФАЗА';

  @override
  String get brainCycleEdit => 'Изменить';

  @override
  String get brainCycleLengthRow => 'Длина цикла';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count дн.';
  }

  @override
  String get brainCycleStatusRow => 'Статус';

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
      'Сейчас не удалось прочитать. Ваши данные в безопасности на устройстве.';

  @override
  String get brainMoodRetry => 'Повторить';

  @override
  String get brainMoodTodayLabel => 'СЕГОДНЯ';

  @override
  String get brainMoodEditLink => 'изменить';

  @override
  String get brainMoodRow => 'Ваше настроение';

  @override
  String get brainEnergyRow => 'Энергия';

  @override
  String get brainMoodFormTitle => 'КАК ВЫ СЕГОДНЯ?';

  @override
  String get brainMoodLabel => 'Настроение';

  @override
  String get brainMoodFactorsLabel => 'Влияющие факторы';

  @override
  String get brainMoodFactorsHide => 'скрыть';

  @override
  String get brainMoodFactorsAdd => 'добавить';

  @override
  String get brainMoodSaving => 'Сохранение…';

  @override
  String get brainMoodSave => 'Сохранить';

  @override
  String get brainMoodHistoryDisconnected =>
      'Не удалось подключиться. Ваши данные в безопасности на устройстве.';

  @override
  String get brainMoodHistoryEmpty =>
      'У вас пока нет записей о настроении. Сделайте первую.';

  @override
  String get brainMoodHistoryLast30 => 'Последние 30 дней';

  @override
  String get brainMoodHistorySubtitle =>
      'Ваше настроение по дням. Выше = лучше.';

  @override
  String get brainMoodHistoryRecentEntries => 'ПОСЛЕДНИЕ ЗАПИСИ';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · энергия $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Текущая серия';

  @override
  String get brainStreakLongest => 'Самая длинная';

  @override
  String brainStreakRestart(Object days) {
    return 'Начни снова — твой рекорд был $days дней 💪';
  }

  @override
  String get brainStreakOneDay => '1 день';

  @override
  String brainStreakDays(Object count) {
    return '$count дн.';
  }

  @override
  String get brainStreakFreezeActive =>
      'Заморозка активна — ваша серия защищена';

  @override
  String get brainStreakHeatmapEmpty =>
      'Данных пока нет. Завершите свой первый день.';

  @override
  String get brainStreakLegendCompleted => 'выполнено';

  @override
  String get brainStreakLegendSkipped => 'пропущено';

  @override
  String get brainStreakLegendMissed => 'пропущено без зачёта';

  @override
  String get brainStreakBadgeDay => 'дн.';

  @override
  String get brainDomainAddAction => '+ Добавить';

  @override
  String get brainDomainTodayLabel => 'СЕГОДНЯ';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Сводки за сегодня пока нет. Она заполнится по ходу дня.';

  @override
  String get educationAreaTitle => 'Области · Образование';

  @override
  String get educationPillToday => 'Сегодня';

  @override
  String get educationPillCourses => 'Курсы';

  @override
  String get educationPillBooks => 'Книги';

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
  String get educationPillPomodoro => 'Помодоро';

  @override
  String get educationPillPlan => 'План';

  @override
  String get educationPillReview => 'Обзор';

  @override
  String get educationAddTaskTemplateChip => '+ Добавить задачу / шаблон';

  @override
  String get educationHubSheetTitle => 'Образование · Добавить задачу / шаблон';

  @override
  String get educationHubSheetSubtitle =>
      'Быстрая задача, готовый шаблон или расширенные инструменты.';

  @override
  String get educationSectionQuickAdd => 'БЫСТРОЕ ДОБАВЛЕНИЕ';

  @override
  String get educationHubNewTaskTitle => 'Новая задача';

  @override
  String get educationHubNewTaskSub => 'Добавить курс, книгу, задание';

  @override
  String get educationHubNewBookTitle => 'Новая книга';

  @override
  String get educationHubNewBookSub => 'Добавить в список чтения';

  @override
  String get educationSectionStudyTemplates => 'ШАБЛОНЫ УЧЁБЫ';

  @override
  String get educationHubPomodoroVariantsTitle => 'Варианты Помодоро';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Классика 25/5, 52/17, 90 мин · 5 вариантов';

  @override
  String get educationHubStudyTechniquesTitle => 'Техники обучения';

  @override
  String get educationHubStudyTechniquesSub =>
      'Интервальное повторение, Активное припоминание, Фейнман';

  @override
  String get educationSectionAdvancedTools => 'РАСШИРЕННЫЕ ИНСТРУМЕНТЫ';

  @override
  String get educationHubWeeklyPlanningTitle => 'Планирование недели';

  @override
  String get educationHubWeeklyPlanningSub => 'Распределение 12 часов';

  @override
  String get educationHubWeeklyReviewTitle => 'Недельный обзор';

  @override
  String get educationHubWeeklyReviewSub => 'Сводки по часам, сессиям и ROI';

  @override
  String get educationHubRoutineTemplatesTitle => 'Шаблоны рутины';

  @override
  String get educationHubRoutineTemplatesSub => 'Утренние блоки учёбы';

  @override
  String get educationHubHistoryTitle => 'История';

  @override
  String get educationHubHistorySub => 'Все выполненные задачи';

  @override
  String get educationHeroThisWeek => 'ЭТА НЕДЕЛЯ';

  @override
  String get educationHeroStudyLabel => 'учёбы';

  @override
  String get educationPomodoroAppBar => 'Образование · Помодоро';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'Сессия $session · осталось $minutes мин.';
  }

  @override
  String get educationPomodoroFocusMode => 'режим фокуса';

  @override
  String get educationPomodoroShortBreak => 'короткий перерыв';

  @override
  String get educationPomodoroLongBreak => 'длинный перерыв';

  @override
  String get educationPomodoroPause => 'Пауза';

  @override
  String get educationPomodoroResume => 'Продолжить';

  @override
  String get educationPomodoroBreak => 'Перерыв';

  @override
  String get educationPomodoroReset => 'Сброс';

  @override
  String get educationPomodoroTodaySessions => 'СЕГОДНЯШНИЕ СЕССИИ';

  @override
  String get educationPomodoroTodayTotalFocus => 'Всего фокуса сегодня';

  @override
  String get educationHistoryAppBar => 'Образование · История';

  @override
  String get educationHistoryStudyHistory => 'ИСТОРИЯ УЧЁБЫ';

  @override
  String get educationHistorySubtitle => 'Постоянство и последние недели.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

  @override
  String get educationHistoryRecentWeeks => 'ПОСЛЕДНИЕ НЕДЕЛИ';

  @override
  String get educationHistoryThisWeek => 'Эта неделя';

  @override
  String get educationHistoryLastWeek => 'Прошлая неделя';

  @override
  String get educationHistoryTwoWeeksAgo => '2 недели назад';

  @override
  String get educationHistoryThreeWeeksAgo => '3 недели назад';

  @override
  String get educationHistoryConsistencyHeatmap => 'Тепловая карта постоянства';

  @override
  String get educationHistoryLast90Days => 'Последние 90 дней';

  @override
  String get educationRoutineEditorAppBar =>
      'Образование · Изменить расписание';

  @override
  String get educationRoutineEditorNoBlocks => 'На этот день нет блоков';

  @override
  String get educationRoutineEditorAddBlock => 'Добавить блок';

  @override
  String get educationRoutineEditorNewBlock => 'НОВЫЙ БЛОК';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Добавьте учебный блок';

  @override
  String get educationRoutineEditorTitleHint =>
      'Название (напр. Утренняя учёба)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Начало: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Конец: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Предмет (необязательно)';

  @override
  String get educationTaskDetailTitleFallback => 'Задача';

  @override
  String get educationTaskDetailNotFound => 'Задача не найдена.';

  @override
  String get educationTaskDetailNoEstimate => 'Нет оценки';

  @override
  String get educationTaskDetailCompleted => 'Завершено';

  @override
  String get educationTaskDetailInProgress => 'В процессе';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Сегодня отработано $minutes мин';
  }

  @override
  String get educationTaskDetailProgress => 'ПРОГРЕСС';

  @override
  String get educationTaskDetailAddSession => 'ДОБАВИТЬ УЧЕБНУЮ СЕССИЮ';

  @override
  String get educationTaskDetailMinutesHint => 'Минуты';

  @override
  String get educationTaskDetailAddSessionButton => 'Добавить сессию';

  @override
  String get educationTaskDetailMarkCompleted => 'Отметить как завершённое';

  @override
  String get educationTaskDetailTaskCompleted => 'Задача завершена';

  @override
  String get educationTaskDetailTodayActivity => 'СЕГОДНЯШНЯЯ АКТИВНОСТЬ';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · отработано $minutes мин';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes мин · $percent% сохранено';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Образование · Трекер';

  @override
  String get educationTrackerDetailNotFound => 'Трекер не найден.';

  @override
  String get educationTrackerDetailCurrentProgress => 'ТЕКУЩИЙ ПРОГРЕСС';

  @override
  String get educationTrackerDetailThisWeek => 'Эта неделя';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return 'Отставание от цели на $minutes мин';
  }

  @override
  String get educationTrackerDetailOnPlan => 'По плану';

  @override
  String get educationTrackerDetailGoals => 'ЦЕЛИ';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Недельная цель';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Месячная цель';

  @override
  String get educationTrackerDetailDeadline => 'Срок';

  @override
  String get educationTrackerDetailHealthScore => 'ОЦЕНКА СОСТОЯНИЯ ТРЕКЕРА';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Балл: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• Всё выглядит отлично!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Балл: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Постоянные записи...';

  @override
  String get educationTrackerDetailForecast => 'ДОЛГОСРОЧНЫЙ ПРОГНОЗ';

  @override
  String get educationTrackerDetailForecastLocked =>
      'При текущем темпе (в среднем 140 мин/неделю) вы достигнете ~78% годовой цели.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Адаптивное предложение цели';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Вы превышаете недельную цель ($percent%)! Поднять её на 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Применить';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Добавить в план на завтра (+30 мин)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Добавить в недельный пакет';

  @override
  String get educationWeeklyReviewAppBar => 'Образование · Недельный обзор';

  @override
  String get educationWeeklyReviewExporting => 'Экспорт отчёта...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'ЭТА НЕДЕЛЯ';

  @override
  String get educationWeeklyReviewSubtitle =>
      'Ваша недельная производительность.';

  @override
  String get educationWeeklyReviewWeeklyPerformance =>
      'НЕДЕЛЬНАЯ ПРОДУКТИВНОСТЬ';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours учёбы';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'На этой неделе вы выполнили $score% своих целей.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'ПО ПРЕДМЕТАМ';

  @override
  String get educationWeeklyReviewAiCoachTag => 'ИИ-ТРЕНЕР · СЛЕДУЮЩАЯ НЕДЕЛЯ';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => 'Автонастройка целей';

  @override
  String get educationAnalyticsAppBar => 'Образование · Аналитика';

  @override
  String get educationAnalyticsSubtitle => 'Карта ваших 30 дней.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Всего часов';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => 'Серия';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Фокус %';

  @override
  String get educationAnalyticsDailyHours => 'ПОСЛЕДНИЕ 30 ДНЕЙ · ЧАСОВ В ДЕНЬ';

  @override
  String get educationAnalyticsLegendLow => 'мало';

  @override
  String get educationAnalyticsLegendHigh => 'много';

  @override
  String get educationAnalyticsLegendToday => 'сегодня';

  @override
  String get educationAnalyticsFocusByHour => 'ИНТЕНСИВНОСТЬ ФОКУСА ПО ЧАСАМ';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'РАСПРЕДЕЛЕНИЕ ПО ПРЕДМЕТАМ';

  @override
  String get educationAnalyticsFootnote =>
      'Процент фокуса учитывает прерывания во время помодоро и использование телефона. Почасовая интенсивность — скользящая за 90 дней.';

  @override
  String get educationWeeklyPlanAppBar => 'Образование · Недельный план';

  @override
  String get educationWeeklyPlanGoalLabel => 'НЕДЕЛЬНАЯ ЦЕЛЬ';

  @override
  String get educationWeeklyPlanSetGoal => 'Установите свою цель.';

  @override
  String get educationWeeklyPlanTotalHours => 'Всего часов в неделю';

  @override
  String get educationWeeklyPlanAllocate => 'РАСПРЕДЕЛИТЬ ВРЕМЯ';

  @override
  String get educationWeeklyPlanDistribute =>
      'Распределите целевые часы по активным курсам.';

  @override
  String get educationWeeklyPlanNoCourses => 'Нет курсов для планирования.';

  @override
  String get educationWeeklyPlanSave => 'Сохранить недельный план';

  @override
  String get educationWeeklyPlanSaved => 'План сохранён!';

  @override
  String get financePillToday => 'Сегодня';

  @override
  String get financePillPortfolio => 'Портфель';

  @override
  String get financePillBudget => 'Бюджет';

  @override
  String get financePillGoals => 'Цели';

  @override
  String get financePillSubscriptions => 'Подписки';

  @override
  String get financePillNews => 'Новости';

  @override
  String get financeTopBarHome => 'Области · Финансы';

  @override
  String get financeTopBarPortfolio => 'Финансы · Портфель';

  @override
  String get financeTopBarBudget => 'Финансы · Бюджет';

  @override
  String get financeTopBarGoals => 'Финансы · Цели';

  @override
  String get financeTopBarNews => 'Финансы · Новости';

  @override
  String get financeTopBarNewEntry => 'Финансы · Новая операция';

  @override
  String get financeRoleTagFinance => 'ФИНАНСЫ';

  @override
  String get financeRoleTagPlanner => 'ПЛАНИРОВЩИК';

  @override
  String get financeRoleTagGuide => 'ГИД';

  @override
  String get financeRoleTagCommentator => 'АНАЛИТИК';

  @override
  String get financeAddTransactionTemplateChip =>
      '+ Добавить операцию / шаблон';

  @override
  String get financeHubSheetTitle => 'Финансы · Добавить операцию / шаблон';

  @override
  String get financeHubSheetSubtitle =>
      'Быстрая операция, готовый финансовый шаблон или управление.';

  @override
  String get financeSectionQuickTransaction => 'БЫСТРАЯ ОПЕРАЦИЯ';

  @override
  String get financeHubQuickEntryTitle => 'Быстрый ввод операции';

  @override
  String get financeHubQuickEntrySub =>
      'Доход, расход, перевод · в одной форме';

  @override
  String get financeSectionFinanceTemplates => 'ФИНАНСОВЫЕ ШАБЛОНЫ';

  @override
  String get financeHubBudgetSystemsTitle => 'Бюджетные системы';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, с нуля, конвертный · 4 системы';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Инвестиционные стратегии';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Планы погашения долгов';

  @override
  String get financeHubDebtPlansSub => 'Снежный ком, Лавина, Консолидация';

  @override
  String get financeSectionManagement => 'УПРАВЛЕНИЕ';

  @override
  String get financeHubPortfolioMgmtTitle => 'Управление портфелем';

  @override
  String get financeHubPortfolioMgmtSub => 'Распределение активов';

  @override
  String get financeHubBudgetSub => 'Лимиты по категориям';

  @override
  String get financeHubGoalsSub => 'Резервный фонд, жильё, отпуск';

  @override
  String get financeHubSubscriptionsSub => 'Показать активные + неиспользуемые';

  @override
  String get financeHubNewsSub => 'Рынок + портфель';

  @override
  String get financeHubRulesTitle => 'Автоматические правила категорий';

  @override
  String get financeHubRulesSub => 'Продавец → категория';

  @override
  String get financeHeroNetWorthLabel => 'ЧИСТЫЙ КАПИТАЛ';

  @override
  String get financeEntryAddIncomeTitle => 'Добавить доход';

  @override
  String get financeEntryAddExpenseTitle => 'Добавить расход';

  @override
  String get financeEntryAddSavingsTitle => 'Добавить сбережения';

  @override
  String get financeEntryDefaultTitle => 'Финансы';

  @override
  String get financeEntryNounIncome => 'Доход';

  @override
  String get financeEntryNounExpense => 'Расход';

  @override
  String get financeEntryNounSavings => 'Сбережения';

  @override
  String get financeEntryNounRecord => 'Запись';

  @override
  String get financeEntryTodaysTotal => 'Итого за сегодня';

  @override
  String get financeEntryAmountLabel => 'СУММА';

  @override
  String get financeEntryCategoryLabel => 'КАТЕГОРИЯ';

  @override
  String get financeEntryTargetInvestmentLabel => 'ЦЕЛЕВАЯ ИНВЕСТИЦИЯ';

  @override
  String get financeEntryNoteHint => 'Заметка (необязательно)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Сохранить $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'СЕГОДНЯШНИЕ ЗАПИСИ: $noun';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Введите корректную сумму';

  @override
  String get financeQuickSaveButton => 'Сохранить операцию';

  @override
  String get financeQuickSegmentExpense => 'Расход';

  @override
  String get financeQuickSegmentIncome => 'Доход';

  @override
  String get financeQuickSegmentTransfer => 'Перевод';

  @override
  String get financeQuickFieldDescription => 'Описание';

  @override
  String get financeQuickFieldDate => 'Дата';

  @override
  String get financeQuickFieldAccount => 'Счёт';

  @override
  String get financeQuickFieldTag => 'Метка';

  @override
  String get financeQuickAddTagPlaceholder => '+ добавить метку';

  @override
  String get financeQuickCategoryLabel => 'КАТЕГОРИЯ';

  @override
  String get financeCategoryGroceries => 'Продукты';

  @override
  String get financeCategoryFood => 'Еда';

  @override
  String get financeCategoryTransport => 'Транспорт';

  @override
  String get financeCategoryBills => 'Счета';

  @override
  String get financeCategoryHealth => 'Здоровье';

  @override
  String get financeCategoryEntertainment => 'Развлечения';

  @override
  String get financeCategoryEducation => 'Образование';

  @override
  String get financeCategoryOther => 'Другое';

  @override
  String get financeQuickAiCategorized => 'Я отнёс это к категории «Продукты».';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Местоположение + сумма + время → совпало с шаблоном магазина Migros. Если неверно, измените ниже.';

  @override
  String get financeBudgetSectionCategories => 'КАТЕГОРИИ';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'ПОСТОЯННЫЕ РАСХОДЫ (автоматически)';

  @override
  String get financeRulesBackLabel => 'Финансы';

  @override
  String get financeRulesNewRuleLink => '+ Новое правило';

  @override
  String get financeRulesHeroTitle => 'Автоматические\nправила категорий.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'ПРАВИЛА АВТОКАТЕГОРИЙ · $count АКТИВНО';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '«Когда поступает операция, эти правила проверяются по порядку; назначается первая подходящая категория.»';

  @override
  String get financeRulesStatActive => 'активных правил';

  @override
  String get financeRulesStatTotal => 'всего правил';

  @override
  String get financeRulesStatAccuracy => 'точность';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Правило «$name» удалено';
  }

  @override
  String get financeRulesFooterNote =>
      'Правила выполняются по порядку. Если совпадений нет, ИИ предложит категорию — подтвердите или исправьте её, и в следующий раз он научится.';

  @override
  String get financeRulesDismissDelete => 'Удалить';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'приоритет $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '«Правил пока нет. Добавьте одно, чтобы будущие операции категоризировались автоматически.»';

  @override
  String get financeRulesCreateFirstButton => '+ Создать первое правило';

  @override
  String get financeRulesEditorTitle => 'Новое правило.';

  @override
  String get financeRulesEditorSubtitle =>
      '«Напишите условие, выберите целевую категорию. Я проверю его на первой операции.»';

  @override
  String get financeRulesEditorIfLabel => 'ЕСЛИ';

  @override
  String get financeRulesFieldDescription => 'описание';

  @override
  String get financeRulesFieldAmount => 'сумма';

  @override
  String get financeRulesFieldAccount => 'счёт';

  @override
  String get financeRulesContainsLabel => 'СОДЕРЖИТ';

  @override
  String get financeRulesValueHint => 'starbucks, кофейня';

  @override
  String get financeRulesAssignCategoryLabel => 'НАЗНАЧИТЬ КАТЕГОРИЮ';

  @override
  String get financeRulesCategoryHint => 'кафе';

  @override
  String get financeRulesApplyNote =>
      '«Я применю это правило к операциям за последние 30 дней — совпадения категоризируются автоматически.»';

  @override
  String get financeRulesCancelButton => 'Отмена';

  @override
  String get financeRulesSaveButton => 'Сохранить правило';

  @override
  String get financeGoalsSectionActive => 'АКТИВНЫЕ ЦЕЛИ';

  @override
  String get financeGoalsSectionCompleted => 'ЗАВЕРШЕНО';

  @override
  String get financeGoalsHeaderLabel => 'ОБЩИЙ ПРОГРЕСС ПО ЦЕЛЯМ';

  @override
  String get financeNewsSectionMarketSummary => 'СВОДКА ПО РЫНКУ';

  @override
  String get financeNewsHeroTitle => 'Заголовки дня.';

  @override
  String get financeNewsEmptyState => 'Новостей нет.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'Рост';

  @override
  String get financeNewsSentimentNegative => 'Падение';

  @override
  String get financeNewsSentimentNeutral => 'Нейтрально';

  @override
  String get financePortfolioSectionAllocation => 'РАСПРЕДЕЛЕНИЕ';

  @override
  String get financePortfolioSectionHoldings => 'АКТИВЫ';

  @override
  String get financePortfolioSectionMonthlySummary => 'СВОДКА ЗА МЕСЯЦ';

  @override
  String get financePortfolioNetWorthLabel => 'ЧИСТЫЙ КАПИТАЛ';

  @override
  String get financePortfolioLast30Days => 'последние 30 дней';

  @override
  String get financeSubsBackLabel => 'Финансы';

  @override
  String get financeSubsAddButton => '+ Добавить подписку';

  @override
  String get financeSubsCancelBothLink => 'Отменить обе →';

  @override
  String get financeSubsFooterNote =>
      'Данные об использовании рассчитываются на основе сохранённых банковских выписок и частоты открытия приложения.';

  @override
  String get financeSubsUnusedBadge => 'Не используется';

  @override
  String get healthTopBarLabel => 'Области · Здоровье';

  @override
  String get healthPillToday => 'Сегодня';

  @override
  String get healthPillTraining => 'Тренировка';

  @override
  String get healthPillNutrition => 'Питание';

  @override
  String get healthPillSleep => 'Сон';

  @override
  String get healthPillStress => 'Стресс';

  @override
  String get healthPillMedication => 'Лекарство';

  @override
  String get healthPillMeasurement => 'Измерение';

  @override
  String get healthPillBloodwork => 'Анализ крови';

  @override
  String get healthAddRoutineLog => '+ Добавить рутину / запись';

  @override
  String get healthStressNowLevel => 'ТЕКУЩИЙ УРОВЕНЬ СТРЕССА';

  @override
  String get healthStressCalm => 'Спокойно';

  @override
  String get healthStressVeryHigh => 'Очень высокий';

  @override
  String get healthStressSaveNow => 'Записать сейчас';

  @override
  String get healthLast24Hours => 'ПОСЛЕДНИЕ 24 ЧАСА';

  @override
  String get healthStressLevelLabel => 'Уровень стресса';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Стресс $level/10 сохранён';
  }

  @override
  String get healthNewMeasurement => 'НОВОЕ ИЗМЕРЕНИЕ';

  @override
  String get healthMeasurementType => 'Тип измерения';

  @override
  String get healthMeasureWeight => 'Вес (кг)';

  @override
  String get healthMeasureBodyFat => 'Процент жира (%)';

  @override
  String get healthMeasureWaist => 'Талия (см)';

  @override
  String get healthMeasureHip => 'Бёдра (см)';

  @override
  String get healthMeasureChest => 'Грудь (см)';

  @override
  String get healthMeasureArm => 'Рука (см)';

  @override
  String get healthValueLabel => 'Значение';

  @override
  String get healthValueHintExample => 'напр. 75.5';

  @override
  String get healthSaveButton => 'Сохранить';

  @override
  String get healthRecentMeasurements => 'ПОСЛЕДНИЕ ИЗМЕРЕНИЯ';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value сохранено';
  }

  @override
  String get healthHubSheetTitle => 'Здоровье · Добавить рутину / запись';

  @override
  String get healthHubSheetSubtitle =>
      'Выберите быструю запись, готовый шаблон или центр управления.';

  @override
  String get healthQuickLog => 'БЫСТРАЯ ЗАПИСЬ';

  @override
  String get healthAddActivity => 'Добавить активность';

  @override
  String get healthAddActivitySub =>
      'Тренировка, еда, измерение — в одной форме';

  @override
  String get healthReadyTemplates => 'ГОТОВЫЕ ШАБЛОНЫ';

  @override
  String get healthWorkoutPrograms => 'Программы тренировок';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 программ';

  @override
  String get healthNutritionPlans => 'Планы питания';

  @override
  String get healthNutritionPlansSub =>
      'Средиземноморская, кето, ИГ, сушка/масса · 9 планов';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => 'Наборы добавок';

  @override
  String get healthSupplementStacksSub =>
      'Утро, вечер, пред-тренировка · 8 наборов';

  @override
  String get healthManagement => 'УПРАВЛЕНИЕ';

  @override
  String get healthTrainingManagementMenu => 'Управление тренировками';

  @override
  String get healthTrainingManagementMenuSub => 'План, подход, прогресс';

  @override
  String get healthNutritionManagementMenu => 'Управление питанием';

  @override
  String get healthNutritionManagementMenuSub =>
      'Цель по макросам, шаблон питания';

  @override
  String get healthMedsSupplementMenu => 'Лекарства и добавки';

  @override
  String get healthMedsSupplementMenuSub => 'Активный режим';

  @override
  String get healthRoutinesMenu => 'Рутины';

  @override
  String get healthRoutinesMenuSub => 'Утренний/вечерний протокол';

  @override
  String get healthTimelineMenu => 'Хронология здоровья';

  @override
  String get healthTimelineMenuSub => 'События, вехи';

  @override
  String get healthRecoveryMenu => 'Анализ восстановления';

  @override
  String get healthRecoveryMenuSub => 'ВСР, сон, стрессовая нагрузка';

  @override
  String get healthStressAnalyticsMenu => 'Аналитика стресса';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, частота';

  @override
  String get healthPss10Menu => 'Шкала PSS-10';

  @override
  String get healthPss10MenuSub => '10 вопросов · воспринимаемый стресс';

  @override
  String get healthIntegrationsMenu => 'Интеграции здоровья';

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
  String get healthReadinessLabel => 'ГОТОВНОСТЬ';

  @override
  String get healthMetricMovement => 'Движение';

  @override
  String healthErrorWithDetail(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'БИОЛОГИЯ И ПОКАЗАТЕЛИ';

  @override
  String get healthVitalTrendsTitle => 'Тренды показателей и панель.';

  @override
  String get healthVitalTrendsHeader => 'ТРЕНДЫ ПОКАЗАТЕЛЕЙ';

  @override
  String get healthBloodPanelHeader => 'ПАНЕЛЬ КРОВИ';

  @override
  String get healthLastBloodPanel => 'Последняя панель крови';

  @override
  String get healthStatusNormal => 'Норма';

  @override
  String get healthNutrientPanelHeader => 'ПАНЕЛЬ НУТРИЕНТОВ';

  @override
  String get healthStatusLow => 'Низкий';

  @override
  String get healthRecordsHeader => 'МЕДИЦИНСКИЕ ЗАПИСИ';

  @override
  String get healthAllergies => 'Аллергии';

  @override
  String get healthNotRecorded => 'Не записано';

  @override
  String get healthVitalHeartRate => 'Пульс';

  @override
  String get healthVitalBloodOxygen => 'Кислород в крови';

  @override
  String get healthVitalBodyTemp => 'Температура тела';

  @override
  String get healthVitalBloodGlucose => 'Глюкоза крови';

  @override
  String get healthBodyTopBarLabel => 'Здоровье · Тело';

  @override
  String get healthBodyTrackingTitle => 'Отслеживание тела.';

  @override
  String get healthWeightTrend90d => 'ТРЕНД ВЕСА · 90 ДНЕЙ';

  @override
  String get healthLast5Measurements => 'ПОСЛЕДНИЕ 5 ИЗМЕРЕНИЙ';

  @override
  String get healthNewMeasurementButton => '+ Новое измерение';

  @override
  String get healthFromSmartScale => 'Получить с умных весов';

  @override
  String get healthNutritionTopBarLabel => 'Здоровье · Питание';

  @override
  String get healthDailyNutritionHeader => 'ПИТАНИЕ ЗА ДЕНЬ';

  @override
  String get healthTodaysBalanceTitle => 'Баланс на сегодня.';

  @override
  String get healthMealTimelineHeader => 'ХРОНОЛОГИЯ ПРИЁМОВ ПИЩИ';

  @override
  String get healthLowProteinWarning =>
      'Низкое потребление белка — можно подумать о протеиновом коктейле.';

  @override
  String get healthMacroCalories => 'Калории';

  @override
  String get healthMacroProtein => 'Белок';

  @override
  String get healthMacroCarbs => 'Углеводы';

  @override
  String get healthMacroFat => 'Жиры';

  @override
  String get healthTrainingTopBarLabel => 'Здоровье · Тренировка';

  @override
  String get healthFitnessBodyHeader => 'ФИТНЕС И ТЕЛО';

  @override
  String get healthTrainingFormTitle => 'Тренировки и форма.';

  @override
  String get healthWeeklyProgressHeader => 'ПРОГРЕСС ЗА НЕДЕЛЮ';

  @override
  String get healthSparklineSoon => 'Спарклайн (скоро)';

  @override
  String get healthTrainingProgramHeader => 'ПРОГРАММА ТРЕНИРОВОК';

  @override
  String get healthNoPlan => 'Нет плана';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes активных минут';
  }

  @override
  String get healthBodyCompositionHeader => 'СОСТАВ ТЕЛА';

  @override
  String get healthNoDataYet => 'Данных пока нет.';

  @override
  String get healthStatWeight => 'Вес';

  @override
  String get healthStatFat => 'Жир';

  @override
  String get healthStatMuscle => 'Мышцы';

  @override
  String get healthWellnessTopBarLabel => 'Здоровье · Оценка благополучия';

  @override
  String get healthWellnessScoreTitle => 'Оценка благополучия';

  @override
  String get healthDailyReadinessSubtitle => 'Дневная готовность';

  @override
  String get healthTotalWellness => 'Общее благополучие';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Низкая достоверность ($percent%). Часть данных отсутствует (сон, ВСР или активность).';
  }

  @override
  String get healthDomainDistribution => 'РАСПРЕДЕЛЕНИЕ ПО ОБЛАСТЯМ';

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
  String get healthFactors => 'Факторы';

  @override
  String get healthSuggestion => 'Рекомендация';

  @override
  String get healthMedicalDisclaimer =>
      'В информационных целях; не является медицинской рекомендацией.';

  @override
  String get healthMedTopBarLabel => 'Здоровье · Лекарство';

  @override
  String get healthMedSupplementHeader => 'ЛЕКАРСТВА И ДОБАВКИ';

  @override
  String get healthTodaysScheduleTitle => 'Расписание на сегодня.';

  @override
  String get healthTodaysScheduleHeader => 'РАСПИСАНИЕ НА СЕГОДНЯ';

  @override
  String get healthNoMedsToday => 'На сегодня лекарства не запланированы.';

  @override
  String get healthInteractionWarning => 'Предупреждение о взаимодействии';

  @override
  String get healthInteractionWarningBody =>
      'Магний и антибиотики могут взаимодействовать при приёме в течение 2 часов.';

  @override
  String get healthSupplementStackHeader => 'НАБОР ДОБАВОК';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'Не удалось сохранить лекарство: $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'Здоровье · Показатели';

  @override
  String get healthVitalSignalsTitle => 'Жизненные показатели.';

  @override
  String get healthBloodworkTopBarLabel => 'Здоровье · Биология · Анализ крови';

  @override
  String get healthAllMarkersTitle => 'Все маркеры.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count МАРКЕРОВ · 3 ВНЕ НОРМЫ';
  }

  @override
  String get healthAddPanelButton => '+ Добавить панель';

  @override
  String get healthDownloadPdf => 'Скачать как PDF';

  @override
  String get healthShareWithDoctor => 'Поделиться с врачом';

  @override
  String get healthBloodworkFooterHelp =>
      'Перетащите PDF-файлы панелей или сделайте фото — ИИ автоматически извлечёт маркеры. Референсные диапазоны нормализуются по лаборатории.';

  @override
  String get healthBloodworkEntryTitle => 'Новая запись';

  @override
  String get healthMarkerLabel => 'Маркер';

  @override
  String get healthNoteOptionalHint => 'Заметка (необязательно)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker сохранён';
  }

  @override
  String get healthMarkerSearchHint => 'Поиск маркера…';

  @override
  String get healthStatusOutOfOptimal => 'Вне оптимума';

  @override
  String get healthMarkerNotFound => 'Маркер не найден';

  @override
  String get healthEnterNewValue => 'Ввести новое значение';

  @override
  String get healthReferenceRange => 'Референсный диапазон';

  @override
  String get healthStatusOptimal => 'Оптимально';

  @override
  String get healthStatusBorderlineLong => 'Пограничный';

  @override
  String get healthStatusHigh => 'Высокий';

  @override
  String get healthWhenLow => 'Когда низкий';

  @override
  String get healthWhenHigh => 'Когда высокий';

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
  String get healthTrainingManagementTitle => 'Управление тренировками';

  @override
  String get healthAddProgram => 'Добавить программу';

  @override
  String get healthMedsManagementTitle => 'Лекарства и добавки';

  @override
  String get healthNutritionLabTitle => 'Лаборатория питания';

  @override
  String get healthRoutinesManagementTitle =>
      'Ежедневные и еженедельные рутины';

  @override
  String get healthPss10ScreenTitle => 'Оценка PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Хронология здоровья';

  @override
  String get healthConnectScreenTitle => 'Интеграции здоровья';

  @override
  String get healthAnalyticsScreenTitle => 'Аналитика здоровья';

  @override
  String homeTopBarAreas(Object date) {
    return '5 сфер · $date';
  }

  @override
  String get homeDomainHealth => 'Здоровье';

  @override
  String get homeDomainFinance => 'Финансы';

  @override
  String get homeDomainEducation => 'Образование';

  @override
  String get homeDomainLife => 'Жизнь';

  @override
  String get homeDomainVehicle => 'Транспорт';

  @override
  String homeVehicleWithName(Object name) {
    return 'Транспорт · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'транспорт не добавлен';

  @override
  String homeVehicleService(Object date) {
    return 'ТО $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours ч сна';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'Серия $days дн.';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes мин сегодня';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total задач';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Согласованность $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count привычек';
  }

  @override
  String get lifeTopBarHome => 'Сферы · Жизнь';

  @override
  String get lifeTopBarHabits => 'Жизнь · Привычки';

  @override
  String get lifeTopBarQuarterlyPlan => 'Жизнь · Квартальный план';

  @override
  String get lifeTopBarGoals => 'Жизнь · Цели';

  @override
  String get lifeTopBarCharacter => 'Жизнь · Характер';

  @override
  String get lifeTopBarMeditation => 'Жизнь · Медитация';

  @override
  String get lifeTopBarBreathing => 'Жизнь · Дыхание';

  @override
  String get lifeTopBarVision => 'Жизнь · Видение';

  @override
  String get lifeTopBarLifestyle => 'Жизнь · Образ жизни';

  @override
  String get lifeTopBarFreedom => 'Жизнь · Симулятор свободы';

  @override
  String get lifeTopBarGratitude => 'Жизнь · Благодарность';

  @override
  String get lifeCenterScreenTitle => 'Центр жизни';

  @override
  String get lifePillToday => 'Сегодня';

  @override
  String get lifePillGoals => 'Цели';

  @override
  String get lifePillAlignment => 'Согласованность';

  @override
  String get lifePillCharacter => 'Характер';

  @override
  String get lifePillVision => 'Видение';

  @override
  String get lifeRoleTagPsychologist => 'ПСИХОЛОГ';

  @override
  String get lifeAddLife => '+ Добавить в жизнь';

  @override
  String get lifeHeroAlignmentThisMonth => 'СОГЛАСОВАННОСТЬ ЗА МЕСЯЦ';

  @override
  String get lifeTodayAlignmentQuestion =>
      'НАСКОЛЬКО ВЫ СЕГОДНЯ СООТВЕТСТВОВАЛИ СВОИМ ЦЕННОСТЯМ?';

  @override
  String get lifeTodayHabits => 'ПРИВЫЧКИ НА СЕГОДНЯ';

  @override
  String get lifeTodayJournal => 'ДНЕВНИК НА СЕГОДНЯ';

  @override
  String get lifeHabitsLoading => 'Загрузка привычек…';

  @override
  String get lifeNoHabitsYet => 'Пока нет привычек.';

  @override
  String get lifeAddHabit => 'Добавить привычку';

  @override
  String get lifeGoalsLoading => 'Загрузка целей…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Нет активного квартального плана.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Создать квартальный план';

  @override
  String get lifeGoalTotal => 'ВСЕГО';

  @override
  String get lifeThisQuarter => 'Этот квартал';

  @override
  String get lifeMonthlyAlignmentTrend => 'МЕСЯЧНЫЙ ТРЕНД СОГЛАСОВАННОСТИ';

  @override
  String get lifeTrendThisWeek => 'Эта неделя';

  @override
  String get lifeTrendAverage => 'Среднее';

  @override
  String get lifeTrendLastWeek => 'Прошлая неделя';

  @override
  String get lifeTrendTwoWeeksAgo => '2 недели назад';

  @override
  String get lifeTrendThreeWeeksAgo => '3 недели назад';

  @override
  String get lifeTrendMonthly => 'За месяц';

  @override
  String get lifeTrendRising => 'рост';

  @override
  String get lifeTrendFalling => 'спад';

  @override
  String get lifeTrendNotEnoughData => 'Пока недостаточно данных';

  @override
  String get lifeCharacterEmptyMessage =>
      'Управляйте чертами характера на отдельном экране фермы.';

  @override
  String get lifeOpenCharacterFarm => 'Открыть ферму характера';

  @override
  String get lifeVisionEmptyMessage =>
      'Запишите видения на 1/3/5/10 лет в отдельном блокноте.';

  @override
  String get lifeOpenVisionNotebook => 'Открыть блокнот видения';

  @override
  String get lifeJournalHint => 'О чём вы думаете сегодня?';

  @override
  String get lifeSaveArrow => 'Сохранить →';

  @override
  String get lifeJournalDefaultTitle => 'Дневник';

  @override
  String get lifeJournalSaved => 'Дневник сохранён';

  @override
  String get lifeHubTitle => 'Жизнь · Добавить';

  @override
  String get lifeHubSubtitle =>
      'Цели, шаблоны, инструменты — всё в одном меню.';

  @override
  String get lifeHubSectionGoalMgmt => 'ЦЕЛИ И УПРАВЛЕНИЕ';

  @override
  String get lifeHubNewGoal => 'Новая цель';

  @override
  String get lifeHubNewGoalSub => 'Создать SMART-цель';

  @override
  String get lifeHubQuarterlyPlan => 'Квартальный план';

  @override
  String get lifeHubQuarterlyPlanSub => '12 недель · видение → задача';

  @override
  String get lifeHubHabits => 'Привычки';

  @override
  String get lifeHubHabitsSub => 'Отслеживание + прогресс';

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
  String get lifeHubSectionTemplates => 'ШАБЛОНЫ ЖИЗНИ';

  @override
  String get lifeHubHabitFrameworks => 'Системы привычек';

  @override
  String get lifeHubMeditationPrograms => 'Программы медитации';

  @override
  String get lifeHubBreathingExercises => 'Дыхательные упражнения';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Благодарность и дневник';

  @override
  String get lifeHubGoalFrameworks => 'Системы целей';

  @override
  String get lifeHubSectionTools => 'ИНСТРУМЕНТЫ ЖИЗНИ';

  @override
  String get lifeHubProjects => 'Проекты';

  @override
  String get lifeHubProjectsSub => 'Активные проекты квартала';

  @override
  String get lifeHubCharacterFarm => 'Ферма характера';

  @override
  String get lifeHubCharacterFarmSub => '6 черт · долгосрочные привычки';

  @override
  String get lifeHubVisionNotebook => 'Блокнот видения';

  @override
  String get lifeHubVisionNotebookSub => 'Мечты на 1/3/5/10 лет';

  @override
  String get lifeHubFreedomSimulator => 'Симулятор свободы';

  @override
  String get lifeHubFreedomSimulatorSub => 'Пассивный доход и запас на расходы';

  @override
  String get lifeHubLifeJournal => 'Дневник жизни';

  @override
  String get lifeHubLifeJournalSub => 'Чувство момента + ежедневная рефлексия';

  @override
  String get lifeHubBreathingSub => 'Экран практики';

  @override
  String get lifeHubGratitudeJournal => 'Дневник благодарности';

  @override
  String get lifeHubGratitudeJournalSub => '3 пункта · вечерний ритуал';

  @override
  String get lifeHubMeditationProgramsSub => '6 программ · 7–30 дней';

  @override
  String get lifeHabitsTitle => 'Привычки';

  @override
  String get lifeHabitsEmptyTitle => 'Привычки ещё не добавлены';

  @override
  String get lifeHabitsEmptyHint => 'Нажмите кнопку + ниже, чтобы начать';

  @override
  String get lifeHabitsAllDone => 'Отлично! Все привычки выполнены!';

  @override
  String get lifeHabitsKeepGoing => 'Продолжайте, вы почти у цели!';

  @override
  String get lifeHabitChained => 'Связано';

  @override
  String get lifeNewHabit => 'Новая привычка';

  @override
  String get lifeHabitNameHint => 'Название привычки...';

  @override
  String get lifeChooseIcon => 'Выберите значок';

  @override
  String get lifeFrequency => 'Частота';

  @override
  String get lifeFreqDaily => 'Каждый день';

  @override
  String get lifeFreqWeekdays => 'Будни';

  @override
  String get lifeFreqWeekends => 'Выходные';

  @override
  String get lifeFreqCustom => 'Свой вариант';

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
  String get lifeAddHabitButton => 'Добавить привычку';

  @override
  String get lifeQpEmptyTitle => 'Нет активного квартального плана';

  @override
  String get lifeQpEmptyBody =>
      'Создайте план на 12 недель и\nнаправьте энергию на главное.';

  @override
  String get lifeQpCreateButton => 'Создать квартальный план';

  @override
  String get lifeQpNotStarted => 'План ещё не начался';

  @override
  String get lifeQpCompleted => 'План завершён';

  @override
  String get lifeQpVision => 'Видение';

  @override
  String get lifeQpVisionPlaceholder =>
      'Нажмите, чтобы записать видение на квартал...';

  @override
  String get lifeQpAddFirstGoal =>
      'Нажмите +, чтобы добавить первую цель (до 4)';

  @override
  String get lifeQpTimelineTitle => 'График на 12 недель';

  @override
  String get lifeQpVisionStatementTitle => 'Формулировка видения';

  @override
  String get lifeQpVisionHint => 'Чему вы хотите посвятить этот квартал?';

  @override
  String get lifeSave => 'Сохранить';

  @override
  String get lifeNewGoalTitle => 'Новая цель';

  @override
  String get lifeEditGoalTitle => 'Изменить цель';

  @override
  String get lifeGoalName => 'Название цели';

  @override
  String get lifeDescriptionOptional => 'Описание (необязательно)';

  @override
  String get lifeModule => 'Модуль';

  @override
  String get lifeTargetValue => 'Целевое значение';

  @override
  String get lifeUnit => 'Единица';

  @override
  String get lifeCurrentValue => 'Текущее значение';

  @override
  String get lifePriorityRange => 'Приоритет (1-4)';

  @override
  String get lifeAdd => 'Добавить';

  @override
  String get lifeUpdate => 'Обновить';

  @override
  String get lifeModuleHealth => 'Здоровье';

  @override
  String get lifeModuleEducation => 'Образование';

  @override
  String get lifeModuleFinance => 'Финансы';

  @override
  String get lifeModuleLife => 'Жизнь';

  @override
  String get lifeDeleteGoalTitle => 'Удалить цель';

  @override
  String get lifeCancel => 'Отмена';

  @override
  String get lifeDelete => 'Удалить';

  @override
  String get lifeDeletePlanTitle => 'Удалить план';

  @override
  String get lifeDeletePlanConfirm => 'Удалить этот квартальный план?';

  @override
  String get lifeCenterDailyAlignment => 'ЕЖЕДНЕВНАЯ СОГЛАСОВАННОСТЬ';

  @override
  String get lifeCenterScoreEducation => 'Образование';

  @override
  String get lifeCenterScoreHealth => 'Здоровье';

  @override
  String get lifeCenterScoreFinance => 'Финансы';

  @override
  String get lifeCenterScoreLifeCenter => 'Центр жизни';

  @override
  String get lifeCenterScoreSleep => 'Сон';

  @override
  String get lifeCenterLongTermQuestion =>
      'ЧТО ВЫ СЕГОДНЯ СДЕЛАЛИ ДЛЯ ДОЛГОСРОЧНЫХ ЦЕЛЕЙ?';

  @override
  String get lifeCenterEntryHint =>
      'Напр.: 2 часа готовился к экзамену, отправил 3 заявки на работу...';

  @override
  String get lifeCenterCategory => 'КАТЕГОРИЯ';

  @override
  String get lifeCenterAddEntry => 'Добавить запись';

  @override
  String get lifeCenterNoEntries =>
      'Записей пока нет. Подумайте о своём прогрессе.';

  @override
  String get lifeCenterEmptyEntryWarning =>
      'Напишите что-нибудь о своём прогрессе';

  @override
  String get lifeGoalCreateTitle => 'Создать цель';

  @override
  String get lifeGoalCreateSubtitle => 'Определите SMART-цель';

  @override
  String get lifeGoalInfoSection => 'Сведения о цели';

  @override
  String get lifeGoalFieldTitle => 'Название';

  @override
  String get lifeGoalTitleHint => 'Название вашей цели';

  @override
  String get lifeGoalFieldDescription => 'Описание';

  @override
  String get lifeGoalDescriptionHint => 'Опишите цель подробно';

  @override
  String get lifeGoalCategory => 'Категория';

  @override
  String get lifeGoalCatHealth => 'Здоровье';

  @override
  String get lifeGoalCatFinance => 'Финансы';

  @override
  String get lifeGoalCatEducation => 'Образование';

  @override
  String get lifeGoalCatCareer => 'Карьера';

  @override
  String get lifeGoalCatRelationships => 'Отношения';

  @override
  String get lifeGoalCatPersonalGrowth => 'Личностный рост';

  @override
  String get lifeGoalTermType => 'Тип срока';

  @override
  String get lifeGoalTermShort => 'Краткосрочная';

  @override
  String get lifeGoalTermShortRange => '1–3 месяца';

  @override
  String get lifeGoalTermMedium => 'Среднесрочная';

  @override
  String get lifeGoalTermMediumRange => '3–12 месяцев';

  @override
  String get lifeGoalTermLong => 'Долгосрочная';

  @override
  String get lifeGoalTermLongRange => '1–5 лет';

  @override
  String get lifeGoalMeasurable => 'Измеримая цель';

  @override
  String get lifeGoalTargetValue => 'Целевое значение';

  @override
  String get lifeGoalUnit => 'Единица';

  @override
  String get lifeGoalUnitHint => 'км, ₽, книги...';

  @override
  String get lifeGoalDeadline => 'Срок';

  @override
  String get lifeGoalPickDate => 'Выберите дату...';

  @override
  String get lifeGoalMilestones => 'Этапы';

  @override
  String get lifeGoalAddMilestone => 'Добавить этап';

  @override
  String get lifeGoalPriority => 'Приоритет';

  @override
  String get lifeGoalPriorityLow => 'Низкий';

  @override
  String get lifeGoalPriorityMedium => 'Средний';

  @override
  String get lifeGoalPriorityHigh => 'Высокий';

  @override
  String get lifeGoalPriorityCritical => 'Критический';

  @override
  String get lifeGoalCreateButton => 'Создать цель';

  @override
  String get lifeGoalActiveGoals => 'Активные цели';

  @override
  String get lifeMilestoneDialogTitle => 'Этап';

  @override
  String get lifeMilestoneNameHint => 'Название подцели';

  @override
  String get lifeMilestoneDateOptional => 'Выберите дату (необязательно)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Введите название цели';

  @override
  String get lifeGoalCreated => 'Цель создана';

  @override
  String get lifeLifestyleHubTitle => 'Хаб образа жизни';

  @override
  String get lifeLifestyleTabWatch => 'Просмотр';

  @override
  String get lifeLifestyleTabLibrary => 'Библиотека';

  @override
  String get lifeLifestyleTabPlay => 'Игры';

  @override
  String get lifeLifestyleAddComingSoon => 'Скоро: добавление активности';

  @override
  String get lifeLifestyleEmptyWatch => 'Пока нет фильмов или сериалов';

  @override
  String get lifeLifestyleEmptyRead => 'Пока нет книг';

  @override
  String get lifeLifestyleEmptyPlay => 'Пока нет игр или хобби';

  @override
  String get lifeMeditationTitle => 'Программы медитации';

  @override
  String get lifeMeditationSubtitle =>
      'Практики с гидом от новичка до продвинутого';

  @override
  String get lifeMeditationSessions => 'СЕССИИ';

  @override
  String get lifeMeditationStart => 'НАЧАТЬ ПРОГРАММУ';

  @override
  String get lifeBreathingTitle => '4 минуты дыхания.';

  @override
  String get lifeBreathingPhaseInhale => 'вдох';

  @override
  String get lifeBreathingPhaseHold => 'задержка';

  @override
  String get lifeBreathingPhaseExhale => 'выдох';

  @override
  String get lifeBreathingRhythm => 'РИТМ';

  @override
  String get lifeBreathingPatternBox => 'бокс';

  @override
  String get lifeBreathingPatternCalm => 'спокойствие';

  @override
  String get lifeBreathingPatternBalance => 'баланс';

  @override
  String get lifeBreathingPatternLong => 'длинный';

  @override
  String get lifeBreathingPause => 'Пауза';

  @override
  String get lifeBreathingResume => 'Продолжить';

  @override
  String get lifeCharacterTitle => 'Ферма характера.';

  @override
  String get lifeCharacterAvgLast30d => 'СРЕДНЕЕ · 30 ДН.';

  @override
  String get lifeCharacterFooter =>
      'Оценки черт вычисляются автоматически на основе корреляции данных дневника, привычек, финансов и настроения. Их нельзя изменить вручную — они меняются по мере жизни.';

  @override
  String get lifeFreedomTitle => 'Сколько до свободы?';

  @override
  String get lifeFreedomNetWorth => 'Чистый капитал';

  @override
  String get lifeFreedomPassiveIncome => 'Пассивный доход';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ мес · дивиденды + проценты';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Сколько хотите тратить в месяц';

  @override
  String get lifeFreedomAssumptions => 'ДОПУЩЕНИЯ';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Ежемесячный DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn =>
      'Ожидаемая годовая доходность';

  @override
  String get lifeFreedomAssumptionInflation => 'Инфляция';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Безопасное изъятие';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Целевой капитал';

  @override
  String get lifeFreedomDisclaimer =>
      'Это оценка, а не инвестиционный совет. Модель можно настроить через допущения.';

  @override
  String get lifeGratitudeTitle => 'Благодарность за сегодня.';

  @override
  String get lifeGratitudePrompt => '«3 вещи на сегодня...»';

  @override
  String get lifeGratitudeHint1 => 'Первое...';

  @override
  String get lifeGratitudeHint2 => 'Второе...';

  @override
  String get lifeGratitudeHint3 => 'Третье...';

  @override
  String get lifeGratitudeSkip => 'Пропустить';

  @override
  String get lifeGratitudeSaved => 'Благодарность за сегодня сохранена.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'ПАТТЕРН ЗА 7 ДНЕЙ';

  @override
  String get lifeVisionYear1 => 'Через 1 год.';

  @override
  String get lifeVisionYear3 => 'Через 3 года.';

  @override
  String get lifeVisionYear5 => 'Через 5 лет.';

  @override
  String get lifeVisionYear10 => 'Через 10 лет.';

  @override
  String get lifeVisionEdit => 'Изменить';

  @override
  String get lifeVisionChipFamily => '+ семья';

  @override
  String get lifeVisionChipPlace => '+ место';

  @override
  String get lifeVisionChipWork => '+ работа';

  @override
  String get lifeVisionChipHabit => '+ привычка';

  @override
  String get lifeVisionChipRelationship => '+ отношения';

  @override
  String get lifeVisionFooter =>
      'Видение питает ваши цели и панель согласованности. Смотреть согласованность целей →';

  @override
  String get lifeProjectDetailHeader => 'ДЕТАЛИ ПРОЕКТА';

  @override
  String get lifeProjectStatus => 'СТАТУС';

  @override
  String get lifeProjectCompleted => 'Завершён';

  @override
  String get lifeProjectInProgress => 'В процессе';

  @override
  String get lifeProjectMilestones => 'ЭТАПЫ';

  @override
  String get lifeProjectRequiredResources => 'НЕОБХОДИМЫЕ РЕСУРСЫ';

  @override
  String get miscVehicleTopBarLabel => 'Разделы · Автомобиль';

  @override
  String get miscVehicleHubChip => '+ Топливо / Сервис / Шаблон';

  @override
  String get miscVehiclePillToday => 'Сегодня';

  @override
  String get miscVehiclePillService => 'Сервис';

  @override
  String get miscVehiclePillInsurance => 'Страховка';

  @override
  String get miscVehiclePillFuel => 'Топливо';

  @override
  String get miscVehiclePillCost => 'Стоимость';

  @override
  String get miscVehiclePillVehicles => 'Автомобили';

  @override
  String get miscVehicleHubSheetTitle => 'Автомобиль · Добавить';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Добавьте топливо, сервис, расход или шаблон обслуживания.';

  @override
  String get miscVehicleSectionQuickAdd => 'БЫСТРОЕ ДОБАВЛЕНИЕ';

  @override
  String get miscVehicleQuickFuelTitle => 'Заправка';

  @override
  String get miscVehicleQuickFuelSub => 'Литры, цена, заправка';

  @override
  String get miscVehicleQuickServiceTitle => 'Запись о сервисе';

  @override
  String get miscVehicleQuickServiceSub => 'Масло, фильтр, детали';

  @override
  String get miscVehicleQuickExpenseTitle => 'Расход';

  @override
  String get miscVehicleQuickExpenseSub => 'Парковка, проезд, страховка';

  @override
  String get miscVehicleSectionTemplates => 'ШАБЛОНЫ ОБСЛУЖИВАНИЯ';

  @override
  String get miscVehicleTplScheduleTitle => 'График обслуживания';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K км · стандарт';

  @override
  String get miscVehicleTplByFuelTitle => 'По типу топлива';

  @override
  String get miscVehicleTplByFuelSub => 'Бензин, дизель, гибрид/электро';

  @override
  String get miscVehicleTplSeasonalTitle => 'Сезонная подготовка';

  @override
  String get miscVehicleTplSeasonalSub => 'Зима (октябрь) · Лето (март)';

  @override
  String get miscVehicleKpiConsumption => 'РАСХОД';

  @override
  String get miscVehicleKpiConsumptionSub => 'ср. за 30 дней';

  @override
  String get miscVehicleKpiThisMonth => 'ЭТОТ МЕСЯЦ';

  @override
  String get miscVehicleKpiMonthly => 'ЗА МЕСЯЦ';

  @override
  String get miscVehicleKpiMonthlySub => 'топливо + сервис';

  @override
  String get miscProgramsTopBarLabel => 'Программы';

  @override
  String get miscProgramsHeroSubtitle =>
      'Многодневная структура, постепенная эволюция. Перемены гораздо глубже, чем одна привычка.';

  @override
  String get miscSectionActive => 'АКТИВНО';

  @override
  String get miscProgramUnknown => 'Неизвестно';

  @override
  String get miscProgramsSectionLibrary => 'БИБЛИОТЕКА';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'День $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days дн.';
  }

  @override
  String get miscProgramCtaActive => 'Активно';

  @override
  String get miscProgramStart => 'Начать программу';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Вы начали программу «$name»';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Программа';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'День $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '«$name» возобновлена';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ День $day завершён · добавлено новых рутин: $count';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ День $day завершён';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '«$name» начата заново';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Вы начали программу «$name»';
  }

  @override
  String get miscProgramStartButton => 'Начать программу';

  @override
  String get miscProgramSectionDays => 'ДНИ';

  @override
  String get miscProgramPauseButton => 'Приостановить программу';

  @override
  String miscProgramPausedSnack(Object name) {
    return '«$name» приостановлена — продолжите когда захотите';
  }

  @override
  String get miscProgramAbandonTitle => 'Бросить программу?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '«$name» будет остановлена. Прогресс сохранится, можно начать заново в любой момент.';
  }

  @override
  String get miscCancel => 'Отмена';

  @override
  String get miscProgramAbandonConfirm => 'Бросить';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '«$name» остановлена';
  }

  @override
  String get miscProgramAbandonFooter => 'Бросить программу';

  @override
  String miscProgramDayLabel(Object day) {
    return 'День $day';
  }

  @override
  String get miscProgramPausedBadge => 'ПРИОСТАНОВЛЕНО';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '«$name» сейчас приостановлена. Продолжите когда захотите — начнёте с того дня, на котором остановились, без потери дней.';
  }

  @override
  String get miscProgramResumeButton => 'Продолжить';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'СЕГОДНЯ — ДЕНЬ $day';
  }

  @override
  String get miscProgramTodayDone => 'Сегодня выполнено ✓';

  @override
  String get miscProgramCompleteToday => 'Завершить сегодня';

  @override
  String get miscProgramFinishedBadge => 'ЗАВЕРШЕНО';

  @override
  String miscProgramDaysCompleted(Object days) {
    return 'Завершено дней: $days 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Создайте свою рутину в Smart Builder';

  @override
  String get miscProgramRestartButton => 'Начать программу заново';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'НЕДЕЛЯ $week · ТВОЁ ПИСЬМО';
  }

  @override
  String get miscProgramLetterPreparing => 'Готовим ваше письмо…';

  @override
  String get miscZRaporuTopBarLabel => 'Жизнь · Z-отчёт';

  @override
  String miscZRaporuReportCount(Object count) {
    return 'Отчётов: $count';
  }

  @override
  String get miscZRaporuTitle => 'Ежедневный Z-отчёт';

  @override
  String get miscZRaporuSubtitle => 'Подведите итоги дня за 5 минут';

  @override
  String get miscZRaporuMicroTip =>
      'Повысьте регулярность ежедневного Z-отчёта! За последние 7 дней вы отправили 4 отчёта.';

  @override
  String get miscZRaporuRecording => 'Идёт запись...';

  @override
  String get miscZRaporuTapToSpeak => 'Нажмите, чтобы говорить';

  @override
  String get miscZRaporuTextHint => 'Или введите здесь...';

  @override
  String get miscZRaporuExtractFields => 'Разделы для извлечения';

  @override
  String get miscZRaporuModuleHealth => 'Здоровье';

  @override
  String get miscZRaporuModuleFinance => 'Финансы';

  @override
  String get miscZRaporuModuleEducation => 'Образование';

  @override
  String get miscZRaporuModuleLife => 'Жизнь';

  @override
  String get miscZRaporuSubmit => 'Отправить отчёт';

  @override
  String get miscZRaporuExtractedData => 'Извлечённые данные';

  @override
  String get miscZRaporuPreviousReports => 'Прошлые отчёты';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return 'Извлечено данных: $count';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Введите текст или запишите';

  @override
  String get miscZRaporuProcessing => 'Обработка отчёта...';

  @override
  String get miscPaywallDisclaimerHeader => 'ИНФОРМАЦИЯ';

  @override
  String get miscPaywallDisclaimerBody =>
      'Подписка автоматически продлевается в конце каждого периода; отменить можно в любой момент. Оплата списывается через App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Право на отказ';

  @override
  String get miscPaywallTermsOfUse => 'Условия использования';

  @override
  String get miscPaywallPrivacyNotice => 'Уведомление о конфиденциальности';

  @override
  String get miscPaywallFree => 'Бесплатно';

  @override
  String get miscPaywallProductUnavailable =>
      'Выбранный продукт сейчас не удаётся получить из магазина. Повторите попытку через несколько секунд.';

  @override
  String get miscPaywallPurchasePending =>
      'Покупка ожидает подтверждения. Мы сообщим, когда она подтвердится.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Не удалось восстановить: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'Не удалось совершить покупку: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain — функция Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Оформите подписку, чтобы разблокировать все разделы и получить расширенную аналитику.';

  @override
  String get miscPaywallUpgrade => 'Улучшить';

  @override
  String get miscWeeklyTopBarLabel => 'Жизнь · Рефлексия';

  @override
  String get miscWeeklyTitle => 'Z-отчёт';

  @override
  String get miscWeeklySectionEssence => 'СУТЬ ЭТОЙ НЕДЕЛИ';

  @override
  String get miscWeeklyAiRoleTag => 'РЕФЛЕКСИЯ · ИИ';

  @override
  String get miscWeeklySectionRetreat => 'РЕТРИТ ИЗ 3 ВОПРОСОВ';

  @override
  String get miscErrorStateTitle => 'Что-то пошло не так';

  @override
  String get onboardingConsentDialogTitle => 'Финальные подтверждения';

  @override
  String get onboardingConsentIntro =>
      'Прежде чем начать пользоваться LifeOS, нам нужны следующие подтверждения:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Я прочитал(а) и принимаю политику конфиденциальности';

  @override
  String get onboardingConsentPrivacyLink =>
      'Читать политику конфиденциальности';

  @override
  String get onboardingConsentTermsTitle => 'Я принимаю условия использования';

  @override
  String get onboardingConsentTermsLink => 'Читать условия';

  @override
  String get onboardingConsentAiTitle =>
      'Включить функции ИИ (запросы отправляются в Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'Ваши прошлые данные НЕ используются для обучения ИИ. Позже это можно отключить в разделе Я → Конфиденциальность.';

  @override
  String get onboardingConsentSyncTitle =>
      'Облачная синхронизация (необязательно)';

  @override
  String get onboardingConsentSyncHint =>
      'Для синхронизации между устройствами. Оставьте выключенным, если не хотите.';

  @override
  String get onboardingConsentCancelButton => 'Отмена';

  @override
  String get onboardingConsentConfirmButton => 'Подтвердить и начать';

  @override
  String get onboardingRecoTopBar => 'Рекомендуем вам';

  @override
  String get onboardingRecoTitle => 'С чего начнём?';

  @override
  String get onboardingRecoSubtitle =>
      'Выберите область — я предложу научно обоснованный стартовый набор.';

  @override
  String get onboardingRecoFocusSleep => 'Лучший сон';

  @override
  String get onboardingRecoFocusFitness => 'Движение';

  @override
  String get onboardingRecoFocusMind => 'Разум / стресс';

  @override
  String get onboardingRecoFocusLearning => 'Обучение / фокус';

  @override
  String get onboardingRecoFocusNutrition => 'Питание';

  @override
  String get onboardingRecoFocusNewHabit => 'Новая привычка';

  @override
  String get onboardingRecoSeededNote =>
      'Выбрано на основе ваших ответов при настройке — измените при желании.';

  @override
  String get onboardingRecoDailyTimeLabel => 'ВРЕМЯ В ДЕНЬ';

  @override
  String get onboardingRecoTimeLow => 'Мало · 5 мин';

  @override
  String get onboardingRecoTimeMedium => 'Средне · 15 мин';

  @override
  String get onboardingRecoTimeHigh => 'Много · 45 мин';

  @override
  String get onboardingRecoStructureTitle => 'Хочу программу с сопровождением';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Добавляет многодневный пошаговый путь.';

  @override
  String get onboardingRecoForYouLabel => 'ДЛЯ ВАС';

  @override
  String get onboardingRecoProgramLabel => 'ПРОГРАММА';

  @override
  String get onboardingRecoProgramSubtitle => 'Сопровождаемый путь';

  @override
  String get onboardingRecoRoutinesLabel => 'РУТИНЫ';

  @override
  String get onboardingRecoAddAllButton => 'Добавить всё';

  @override
  String get onboardingRecoSkip => 'Пропустить пока';

  @override
  String get onboardingPersonaHeaderLabel => 'ВЫБОР ЛИЧНОСТИ';

  @override
  String get onboardingPersonaTitle => 'Кто вы?';

  @override
  String get onboardingPersonaSubtitle =>
      'Ваш выбор выстраивает LifeOS вокруг вас — панели, цели по умолчанию и предложения ИИ формируются соответственно.';

  @override
  String get onboardingPersonaConfirmEmpty => 'ВЫБЕРИТЕ ЛИЧНОСТЬ';

  @override
  String get onboardingPersonaConfirmSelected => 'ПОДТВЕРДИТЬ ЛИЧНОСТЬ →';

  @override
  String get onboardingPersonaAthleteTitle => 'Спортсмен';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Результаты, восстановление, тренировки';

  @override
  String get onboardingPersonaProfessionalTitle => 'Профессионал';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Продуктивность, финансы, баланс';

  @override
  String get onboardingPersonaStudentTitle => 'Студент';

  @override
  String get onboardingPersonaStudentTagline => 'Учёба, карточки, фокус';

  @override
  String get onboardingPersonaParentTitle => 'Родитель';

  @override
  String get onboardingPersonaParentTagline => 'Семья, рутина, планирование';

  @override
  String get onboardingPersonaRetireeTitle => 'Пенсионер';

  @override
  String get onboardingPersonaRetireeTagline => 'Здоровье, общение, хобби';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Предприниматель';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, метрики, рост';

  @override
  String get onboardingPersonaCustomTitle => 'Свой';

  @override
  String get onboardingPersonaCustomTagline =>
      'Все панели включены, настройте сами';

  @override
  String get onboardingHealthAppBarTitle => 'Профиль здоровья';

  @override
  String get onboardingHealthStep1Title => 'Основные данные';

  @override
  String get onboardingHealthStep1Desc =>
      'Это нужно для точного расчёта вашего базового обмена и суточного расхода энергии.';

  @override
  String get onboardingHealthFillAllError => 'Пожалуйста, заполните все поля';

  @override
  String get onboardingHealthGenderMale => 'Мужской';

  @override
  String get onboardingHealthGenderFemale => 'Женский';

  @override
  String get onboardingHealthFieldAge => 'Возраст';

  @override
  String get onboardingHealthFieldHeight => 'Рост';

  @override
  String get onboardingHealthFieldWeight => 'Вес';

  @override
  String get onboardingHealthStep2Title => 'История болезни';

  @override
  String get onboardingHealthStep2Desc =>
      'Есть ли активные заболевания, аллергии или лекарства?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Добавить медицинскую запись (необязательно)';

  @override
  String get onboardingHealthStep3Title => 'Основная цель';

  @override
  String get onboardingHealthStep3Desc => 'Чего вы хотите достичь?';

  @override
  String get onboardingHealthGoalCut => 'Сжигание жира';

  @override
  String get onboardingHealthGoalBulk => 'Набор массы';

  @override
  String get onboardingHealthGoalMaintain => 'Поддержание';

  @override
  String get onboardingHealthGoalRecomp => 'Рекомпозиция';

  @override
  String get onboardingHealthStep4Title => 'Уровень активности';

  @override
  String get onboardingHealthStep4Desc => 'Насколько вы активны в среднем?';

  @override
  String get onboardingHealthActivitySedentary => 'Малоподвижный (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Лёгкий (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Умеренный (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Активный (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Предпочтения в питании';

  @override
  String get onboardingHealthStep5Desc =>
      'Как вы предпочитаете распределять макронутриенты?';

  @override
  String get onboardingHealthDietBalanced => 'Сбалансированный';

  @override
  String get onboardingHealthDietHighProtein => 'Высокобелковый';

  @override
  String get onboardingHealthDietLowCarb => 'Низкоуглеводный';

  @override
  String get onboardingHealthStep6Title => 'Структура тренировок';

  @override
  String get onboardingHealthStep6Desc => 'Задайте недельный сплит тренировок.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Черновик структуры сплита... Пока нажмите «Далее».';

  @override
  String get onboardingHealthStep7Title => 'Конструктор упражнений';

  @override
  String get onboardingHealthStep7Desc => 'Выберите упражнения на каждый день.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Создайте программу... Нажмите «Далее», чтобы перейти к кардио';

  @override
  String get onboardingHealthStep8Title => 'Цель по кардио';

  @override
  String get onboardingHealthStep8Desc => 'Целевые минуты в неделю.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Минут / неделю';

  @override
  String get onboardingHealthStep9Title => 'Цель по воде';

  @override
  String get onboardingHealthStep9Desc => 'Рекомендуем 35 мл на кг массы тела.';

  @override
  String get onboardingHealthFieldMlPerDay => 'мл / день';

  @override
  String get onboardingHealthStep10Title => 'Цель по сну';

  @override
  String get onboardingHealthStep10Desc => 'Стремитесь к 7–9 часам за ночь.';

  @override
  String get onboardingHealthFieldHours => 'Часы';

  @override
  String get onboardingHealthStep11Title => 'Проверить и собрать движок';

  @override
  String get onboardingHealthStep11Desc =>
      'Вот ваши рассчитанные базовые значения.';

  @override
  String get onboardingHealthSummaryGoal => 'Цель';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Целевые калории';

  @override
  String get onboardingHealthSummaryProtein => 'Белок';

  @override
  String get onboardingHealthSummaryFat => 'Жиры';

  @override
  String get onboardingHealthSummaryCarbs => 'Углеводы';

  @override
  String get onboardingHealthSubmitBuilding => 'Создание...';

  @override
  String get onboardingHealthSubmitButton => 'Завершить настройку';

  @override
  String get onboardingWizardBack => 'Назад';

  @override
  String get onboardingFinanceAppBarTitle => 'Настройка финансов';

  @override
  String get onboardingFinanceSkip => 'Пропустить';

  @override
  String get onboardingFinanceStep1Title => 'Тип дохода';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Как вы получаете основной доход?';

  @override
  String get onboardingFinanceIncomeSalary => 'Зарплата';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Самозанятый';

  @override
  String get onboardingFinanceIncomeMixed => 'Смешанный';

  @override
  String get onboardingFinancePayFreqLabel => 'ЧАСТОТА ВЫПЛАТ';

  @override
  String get onboardingFinancePayWeekly => 'Еженедельно';

  @override
  String get onboardingFinancePayBiweekly => 'Раз в две недели';

  @override
  String get onboardingFinancePayMonthly => 'Ежемесячно';

  @override
  String get onboardingFinanceStep2Title => 'Ежемесячные показатели';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Введите примерные ежемесячные суммы.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Ежемесячный доход';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Ежемесячные постоянные расходы';

  @override
  String get onboardingFinanceDailyNetBudget => 'Дневной чистый бюджет';

  @override
  String get onboardingFinanceStep3Title => 'Обязательства';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Есть ли у вас активные долги или текущие обязательства?';

  @override
  String get onboardingFinanceDebtNo => 'Нет долгов';

  @override
  String get onboardingFinanceDebtYes => 'Есть долги';

  @override
  String get onboardingFinanceObligationLabel => 'УРОВЕНЬ ОБЯЗАТЕЛЬСТВ';

  @override
  String get onboardingFinanceLevelLow => 'Низкий';

  @override
  String get onboardingFinanceLevelMedium => 'Средний';

  @override
  String get onboardingFinanceLevelHigh => 'Высокий';

  @override
  String get onboardingFinanceStep4Title => 'Профиль риска';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Насколько вы комфортно относитесь к инвестиционному риску?';

  @override
  String get onboardingFinanceRiskConservative => 'Консервативный';

  @override
  String get onboardingFinanceRiskBalanced => 'Сбалансированный';

  @override
  String get onboardingFinanceRiskAggressive => 'Агрессивный';

  @override
  String get onboardingFinanceHorizonLabel => 'ГОРИЗОНТ ИНВЕСТИРОВАНИЯ';

  @override
  String get onboardingFinanceHorizonShort => 'Короткий (< 2 лет)';

  @override
  String get onboardingFinanceHorizonMedium => 'Средний (2–5 лет)';

  @override
  String get onboardingFinanceHorizonLong => 'Длинный (5+ лет)';

  @override
  String get onboardingFinanceStep5Title => 'Портфель';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'При желании добавьте имеющиеся активы. Этот шаг можно пропустить.';

  @override
  String get onboardingFinanceAddAsset => 'Добавить актив';

  @override
  String get onboardingFinanceStep6Title => 'Цели по сбережениям';

  @override
  String get onboardingFinanceStep6Subtitle => 'Задайте свои финансовые цели.';

  @override
  String get onboardingFinanceSavingsRate => 'Норма сбережений';

  @override
  String get onboardingFinanceEmergencyFund => 'Резервный фонд';

  @override
  String get onboardingFinanceMonthlySavings => 'Ежемесячные сбережения';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Цель резервного фонда';

  @override
  String get onboardingFinanceStep7Title => 'Проверить и создать';

  @override
  String get onboardingFinanceStep7Subtitle => 'Ваша финансовая среда готова.';

  @override
  String get onboardingFinanceSubmitButton => 'Завершить настройку';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Тип дохода';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Частота выплат';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Постоянные расходы';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Профиль риска';

  @override
  String get onboardingFinanceSummaryHorizon => 'Горизонт';

  @override
  String get onboardingFinanceSummaryAssets => 'Активы';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Целевые сбережения';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Добавить актив';

  @override
  String get onboardingFinanceAssetFieldType => 'Тип';

  @override
  String get onboardingFinanceAssetFieldName => 'Название (необязательно)';

  @override
  String get onboardingFinanceDialogCancel => 'Отмена';

  @override
  String get onboardingFinanceDialogAdd => 'Добавить';

  @override
  String get routinesTopBarTitle => 'Мои привычки';

  @override
  String get routinesNewFab => 'Новая привычка';

  @override
  String get routinesModuleAll => 'Все';

  @override
  String get routinesModuleHealth => 'Здоровье';

  @override
  String get routinesModuleLife => 'Жизнь';

  @override
  String get routinesModuleEducation => 'Обучение';

  @override
  String get routinesModuleFinance => 'Финансы';

  @override
  String get routinesActiveHeading => 'Активные привычки';

  @override
  String get routinesSearchHint => 'Поиск привычек…';

  @override
  String get routinesNoFilterMatch => 'Нет привычек, соответствующих фильтрам';

  @override
  String get routinesEmptyTitle => 'У вас пока нет привычек';

  @override
  String get routinesEmptySubtitle =>
      'Выберите из библиотеки шаблонов или создайте свою привычку с нуля.';

  @override
  String get routinesBrowseTemplates => 'Просмотр шаблонов';

  @override
  String get routinesDeleteDialogTitle => 'Удалить привычку?';

  @override
  String get routinesCancel => 'Отмена';

  @override
  String get routinesDelete => 'Удалить';

  @override
  String get routinesGentleStreakTooltip => 'Мягкая серия: 1 пропуск разрешён';

  @override
  String get routinesCompleteTodayTooltip => 'Выполнить сегодня';

  @override
  String get routinesDetailTopBarTitle => 'Привычка';

  @override
  String get routinesPillCritical => 'Ключевая';

  @override
  String get routinesPillGentleStreak => 'Мягкая серия';

  @override
  String get routinesPillStrictStreak => 'Строгая серия';

  @override
  String get routinesHeatmapSectionLabel => 'ПОСЛЕДНИЕ 12 НЕДЕЛЬ';

  @override
  String get routinesConsistencySectionLabel =>
      'ПОСТОЯНСТВО · СРЕДНЕЕ ЗА 7 ДНЕЙ';

  @override
  String get routinesEditButton => 'Изменить';

  @override
  String get routinesCompleteTodayButton => 'Выполнить сегодня';

  @override
  String get routinesDeleteRoutineButton => 'Удалить привычку';

  @override
  String get routinesTemplateSourceLabel => 'ИСТОЧНИК ШАБЛОНА';

  @override
  String get routinesIdentityLabel => 'ИДЕНТИЧНОСТЬ · ПОЧЕМУ';

  @override
  String get routinesNotesLabel => 'ЗАМЕТКИ';

  @override
  String get routinesConsistencyChartEmpty =>
      'Кривая постоянства появится здесь, когда вы выполните привычку несколько дней.';

  @override
  String get routinesBuilderEditTopBar => 'Изменить';

  @override
  String get routinesBuilderNewTopBar => 'Новая привычка';

  @override
  String get routinesBuilderEditHeading => 'Изменить привычку';

  @override
  String get routinesBuilderNewHeading => 'Привычка с нуля';

  @override
  String get routinesBuilderEditSubtitle =>
      'Обновите поля этой привычки. Прошлые отметки сохранятся.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Добавьте свою привычку вместо шаблона. Всё на одном экране.';

  @override
  String get routinesBuilderNameLabel => 'Название';

  @override
  String get routinesBuilderNameHint => 'напр. 10 мин утренней медитации';

  @override
  String get routinesBuilderIdentityLabel =>
      'Идентичность · Почему (необязательно)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Кем делает вас эта привычка? Привычки, основанные на идентичности, держатся дольше.';

  @override
  String get routinesBuilderIdentityHint =>
      'напр. Я хочу быть здоровым и дисциплинированным человеком';

  @override
  String get routinesBuilderTrackTypeLabel => 'Как отслеживать?';

  @override
  String get routinesKindCheckbox => 'Галочка';

  @override
  String get routinesKindQuantity => 'Число';

  @override
  String get routinesKindDuration => 'Время (мин)';

  @override
  String get routinesKindTargetByDate => 'К дате';

  @override
  String get routinesKindAvoid => 'Отказ';

  @override
  String get routinesHealthSourceSteps => 'Шаги';

  @override
  String get routinesHealthSourceSleep => 'Сон';

  @override
  String get routinesHealthSourceWorkout => 'Тренировка';

  @override
  String get routinesModuleLifeChip => 'Жизнь';

  @override
  String get routinesWeekdayMon => 'Пн';

  @override
  String get routinesWeekdayTue => 'Вт';

  @override
  String get routinesWeekdayWed => 'Ср';

  @override
  String get routinesWeekdayThu => 'Чт';

  @override
  String get routinesWeekdayFri => 'Пт';

  @override
  String get routinesWeekdaySat => 'Сб';

  @override
  String get routinesWeekdaySun => 'Вс';

  @override
  String get routinesBuilderNotFoundSnack => 'Привычка не найдена';

  @override
  String get routinesBuilderNameRequiredSnack =>
      'У привычки должно быть название';

  @override
  String get routinesBuilderPickDaySnack => 'Выберите хотя бы один день';

  @override
  String get routinesAvoidExplainer =>
      'Привычка отказа: вы избегаете того, чего не хотите делать (алкоголь, экран, курение…). Отмечайте каждый чистый день — серия считает «чистые дни».';

  @override
  String get routinesTargetHint3 => 'Цель (напр. 3)';

  @override
  String get routinesUnitHintGlass => 'Единица (напр. стакан)';

  @override
  String get routinesDurationHint20 => 'Время в минутах (напр. 20)';

  @override
  String get routinesTargetHint5 => 'Цель (напр. 5)';

  @override
  String get routinesUnitHintKg => 'Единица (напр. кг)';

  @override
  String get routinesPickEndDate => 'Выберите дату окончания';

  @override
  String get routinesHealthAutoLabel =>
      'Автозавершение из «Здоровья» (необязательно)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect автоматически отмечает эту привычку, когда дневные шаги превысят 7000. Разрешение запрашивается на устройстве.';

  @override
  String get routinesHealthSleepExplainer =>
      'Эта привычка завершается автоматически, когда ночной сон превысит 6 часов (360 мин). Разрешение запрашивается на устройстве.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Эта привычка завершается автоматически, когда в этот день записана тренировка. Разрешение запрашивается на устройстве.';

  @override
  String get routinesAreaLabel => 'Какая сфера?';

  @override
  String get routinesFrequencyLabel => 'Частота';

  @override
  String get routinesFreqDailySegment => 'Каждый день';

  @override
  String get routinesFreqSpecificDaysSegment => 'Определённые дни';

  @override
  String get routinesDescriptionLabel => 'Описание (необязательно)';

  @override
  String get routinesDescriptionHint =>
      'напр. Каждый день сразу после пробуждения';

  @override
  String get routinesReminderLabel => 'Напоминание';

  @override
  String get routinesReminderNone => 'Без напоминания (добавить)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      'Система уведомлений появится в будущем обновлении; пока что просто сохраняется.';

  @override
  String get routinesCriticalLabel => 'Ключевая привычка';

  @override
  String get routinesCriticalSub =>
      'Пропуск этой привычки даёт дню оценку «наполовину»';

  @override
  String get routinesGentleStreakLabel => 'Мягкая серия';

  @override
  String get routinesGentleStreakSub =>
      'Вкл.: 1 пропуск разрешён. Выкл.: строго — один пропуск обнуляет серию.';

  @override
  String get routinesSaveChangesButton => 'Сохранить изменения';

  @override
  String get routinesSaveRoutineButton => 'Сохранить привычку';

  @override
  String get routinesNotifTrackerComingSoon =>
      'Уведомления и привязка трекеров появятся в будущем обновлении.';

  @override
  String get routinesInsightsTopBar => 'Аналитика';

  @override
  String get routinesInsightsEmpty =>
      'Привычек пока нет. Аналитика появится здесь, когда вы добавите и выполните несколько привычек.';

  @override
  String get routinesInsightsHeading => 'Аналитика привычек';

  @override
  String get routinesStatActive => 'Активные привычки';

  @override
  String get routinesStatTotalCompletions => 'Всего выполнений';

  @override
  String get routinesStatLast30 => 'Последние 30 дней';

  @override
  String get routinesStatConsistency => 'Постоянство';

  @override
  String get routinesInsightMostConsistent => 'Самая стабильная';

  @override
  String get routinesInsightStrongestWeekday => 'Ваш самый сильный день';

  @override
  String get routinesModuleBreakdownLabel => 'РАЗБИВКА ПО МОДУЛЯМ';

  @override
  String get routinesHealthSectionLabel => 'ЗДОРОВЬЕ';

  @override
  String get routinesHealthSyncDescription =>
      'Читает данные о шагах, сне и тренировках из Apple Health / Health Connect и автоматически завершает совпадающие привычки. Разрешение запрашивается на устройстве.';

  @override
  String get routinesHealthSyncFailed =>
      'Не удалось прочитать данные о здоровье — требуется разрешение на устройстве.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Подходящих данных о здоровье для выполнения не найдено.';

  @override
  String get routinesHealthSyncBusy => 'Синхронизация…';

  @override
  String get routinesHealthSyncButton =>
      'Синхронизировать с данными о здоровье';

  @override
  String get routinesValueCheckInEnterValue => 'Введите сегодняшнее значение';

  @override
  String get routinesValueCheckInValueHint => 'Значение';

  @override
  String get routinesValueCheckInNoteHint => 'Заметка (необязательно)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Введите корректное число';

  @override
  String get routinesValueCheckInCancel => 'Отмена';

  @override
  String get routinesSaveButton => 'Сохранить';

  @override
  String get routinesTodaySectionLabel => 'МОИ ПРИВЫЧКИ';

  @override
  String get routinesTodaySeeAll => 'Показать все';

  @override
  String get routinesTodayEmptyTitle => 'У вас пока нет привычек';

  @override
  String get routinesTodayEmptySubtitle =>
      'Выберите из библиотеки шаблонов или создайте свою привычку';

  @override
  String get routinesTodayGentleStreakTooltip => 'Мягкая серия';

  @override
  String get routinesTodayCompleteTooltip => 'Выполнить';

  @override
  String get routinesMonthJan => 'Янв';

  @override
  String get routinesMonthFeb => 'Фев';

  @override
  String get routinesMonthMar => 'Мар';

  @override
  String get routinesMonthApr => 'Апр';

  @override
  String get routinesMonthMay => 'Май';

  @override
  String get routinesMonthJun => 'Июн';

  @override
  String get routinesMonthJul => 'Июл';

  @override
  String get routinesMonthAug => 'Авг';

  @override
  String get routinesMonthSep => 'Сен';

  @override
  String get routinesMonthOct => 'Окт';

  @override
  String get routinesMonthNov => 'Ноя';

  @override
  String get routinesMonthDec => 'Дек';

  @override
  String get settingsTopBarTitle => 'Настройки';

  @override
  String get settingsHeroTitle => 'Я.';

  @override
  String get settingsSectionProfile => 'ПРОФИЛЬ';

  @override
  String get settingsRowIdentityTitle => 'Твоя личность';

  @override
  String get settingsRowIdentitySub => 'Биометрия, цели, окно сна';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'Образ наставника';

  @override
  String get settingsRowMentorPersonaSub => 'Выбери тон AI-коучинга';

  @override
  String get settingsRowAiMemoryTitle => 'Память ИИ';

  @override
  String get settingsRowAiMemorySub => 'Факты, которые ИИ помнит о тебе';

  @override
  String get settingsRowRoutinesTitle => 'Мои привычки';

  @override
  String get settingsRowRoutinesSub =>
      'Просматривай, выполняй и редактируй активные привычки';

  @override
  String get settingsRowInsightsTitle => 'Аналитика';

  @override
  String get settingsRowInsightsSub =>
      'Постоянство, самая стабильная привычка, распределение модулей';

  @override
  String get settingsRowBrainSetupTitle => 'Настройка мозга';

  @override
  String get settingsRowBrainSetupSub =>
      'Наполни мозг профилем здоровья + текущее/идеальное «я» + цели';

  @override
  String get settingsRowBrainInsightsTitle => 'Аналитика мозга';

  @override
  String get settingsRowBrainInsightsSub =>
      'Межсферные закономерности + задавай мозгу личные вопросы';

  @override
  String get settingsRowZReportTitle => 'Z-отчёт (Ежедневно)';

  @override
  String get settingsRowZReportSub =>
      'Каждый вечер записывай день в мозг голосом или текстом';

  @override
  String get settingsRowBrainSettingsTitle => 'Настройки мозга';

  @override
  String get settingsRowBrainSettingsSub =>
      'Статус модели + загрузка + приватность + сброс мозга';

  @override
  String get settingsRowProgramsTitle => 'Программы';

  @override
  String get settingsRowProgramsSub =>
      'Многодневные программы — 21-дневный утренний ресет и др.';

  @override
  String get settingsRowHouseholdTitle => 'Семья';

  @override
  String get settingsRowHouseholdSub => 'Делись данными с семьёй / партнёром';

  @override
  String get settingsSectionFinance => 'ФИНАНСЫ';

  @override
  String get settingsRowCategoryRulesTitle =>
      'Автоматические правила категорий';

  @override
  String get settingsRowCategoryRulesSub => 'Продавец → назначение категории';

  @override
  String get settingsRowSubscriptionsTitle => 'Подписки';

  @override
  String get settingsRowSubscriptionsSub =>
      'Отслеживай активные и неиспользуемые подписки';

  @override
  String get settingsSectionAccount => 'АККАУНТ';

  @override
  String get settingsRowSignInTitle => 'Войти / Зарегистрироваться';

  @override
  String get settingsRowSignInSub => 'Для облачной синхронизации';

  @override
  String get settingsRowSignOutTitle => 'Выйти';

  @override
  String get settingsRowSignOutSub =>
      'Облачная синхронизация на этом устройстве остановится';

  @override
  String get settingsSignOutDialogTitle => 'Выйти из аккаунта?';

  @override
  String get settingsSignOutDialogBody =>
      'Локальные данные останутся на этом устройстве. Облачная синхронизация приостановится до следующего входа.';

  @override
  String get settingsSignedOutSnack => 'Вы вышли из аккаунта.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'Не удалось выйти: $error';
  }

  @override
  String get settingsRowPlansTitle => 'Тарифы / Улучшить';

  @override
  String get settingsRowPlansSub =>
      'Free / Средний / Полный — 1 месяц бесплатно';

  @override
  String get settingsSectionData => 'ДАННЫЕ';

  @override
  String get settingsRowCategoriesTitle => 'Категории';

  @override
  String get settingsRowCategoriesSub =>
      'Активные и архивные категории отслеживания';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => 'Библиотека шаблонов';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ готовых планов · тренировки, питание, финансы, привычки';

  @override
  String get settingsRowSyncNowTitle => 'Синхронизировать сейчас';

  @override
  String get settingsRowSyncNowSub => 'Ручная синхронизация с облаком';

  @override
  String get settingsSyncStartedSnack => 'Синхронизация запущена.';

  @override
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsRowExportTitle => 'Экспорт';

  @override
  String get settingsRowExportSub => 'Скачать JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Отчёт для врача (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Поделитесь сводкой данных о здоровье';

  @override
  String get doctorReportPeriodTitle => 'Период отчёта';

  @override
  String get doctorReportPeriod7 => 'Последние 7 дней';

  @override
  String get doctorReportPeriod30 => 'Последние 30 дней';

  @override
  String get doctorReportPeriod90 => 'Последние 90 дней';

  @override
  String get doctorReportNote =>
      'PDF создаётся на английском для удобной передачи врачу. Ничего не покидает устройство, пока вы сами не поделитесь.';

  @override
  String get doctorReportGenerate => 'Создать и поделиться';

  @override
  String doctorReportFailed(Object error) {
    return 'Не удалось создать отчёт: $error';
  }

  @override
  String get settingsRowBackupTitle => 'Резервная копия';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'Архив';

  @override
  String get settingsRowArchiveSub => 'Все ежемесячные отчёты';

  @override
  String get settingsSectionDiagnostics => 'ДИАГНОСТИКА';

  @override
  String get settingsRowDiagnosticsTitle => 'Диагностика';

  @override
  String get settingsRowDiagnosticsSub =>
      'Логи состояния приложения, отчёты о сбоях';

  @override
  String get settingsRowHealthLogsTitle => 'Логи состояния';

  @override
  String get settingsRowHealthLogsSub =>
      'Подробный журнал состояния приложения';

  @override
  String get settingsRowPrivacyTitle => 'Конфиденциальность';

  @override
  String get settingsRowPrivacySub => 'GDPR и отказ от Sentry';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get settingsRowPrivacyPolicySub => 'Использование данных, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Условия использования';

  @override
  String get settingsRowTermsSub => 'Условия обслуживания, правила подписки';

  @override
  String get settingsSectionAccountActions => 'ДЕЙСТВИЯ С АККАУНТОМ';

  @override
  String get settingsRowDeleteAccountTitle => 'Удалить мой аккаунт навсегда';

  @override
  String get settingsRowDeleteAccountSub =>
      'Все твои данные будут удалены. Отменить нельзя.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · Офлайн-ориентированная личная ОС для жизни.';

  @override
  String get settingsDeleteDialogTitle => 'Удалить аккаунт';

  @override
  String get settingsDeleteConfirmWord => 'УДАЛИТЬ';

  @override
  String get settingsDeleteDialogIntro =>
      'Если ты удалишь аккаунт, произойдёт следующее:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Все твои данные (привычки, цели, логи) будут удалены.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Если у тебя есть активная подписка, её нужно отдельно отменить в App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Это действие нельзя отменить.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Чтобы подтвердить, введите «УДАЛИТЬ» ниже:';

  @override
  String get settingsCancelButton => 'Отмена';

  @override
  String get settingsDeleteAccountButton => 'Удалить мой аккаунт';

  @override
  String get settingsAccountDeletedSnack => 'Твой аккаунт удалён. Выходим...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Не удалось удалить аккаунт: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'Создать семью';

  @override
  String get settingsHouseholdCreateDialogHint => 'Дом';

  @override
  String get settingsHouseholdJoinDialogTitle => 'Присоединиться по коду';

  @override
  String get settingsHouseholdJoinedSnack => 'Ты присоединился к семье.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'Чтобы делиться семьёй, сначала создай аккаунт — Настройки → Аккаунт.';

  @override
  String get settingsDialogDismissButton => 'Отменить';

  @override
  String get settingsDialogConfirmButton => 'ОК';

  @override
  String get settingsHouseholdEmptyHero => 'Семья.';

  @override
  String get settingsHouseholdEmptyLabel => 'ПОКА НЕТ СЕМЬИ';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"Создай семью — партнёр, ребёнок или гость сможет делиться с тобой выбранными сферами.\"';

  @override
  String get settingsHouseholdCreateButton => 'Создать семью';

  @override
  String get settingsHouseholdJoinButton => 'Присоединиться по коду';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'Семья: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count УЧАСТНИКОВ · 5 ОБЩИХ';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      'Обмен происходит в реальном времени; запись одного участника мгновенно появляется у всех. Владелец всегда имеет доступ ко всем данным.';

  @override
  String get settingsHouseholdSelf => 'Ты';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '«владелец»';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'участник\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '«$role»';
  }

  @override
  String get settingsHouseholdRoleOwner => 'владелец';

  @override
  String get settingsHouseholdRolePartner => 'партнёр';

  @override
  String get settingsHouseholdRoleGuest => 'гость';

  @override
  String get settingsHouseholdShareLevelFull => 'полный доступ';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'только чтение';

  @override
  String get settingsHouseholdShareNotShared => 'не общий';

  @override
  String get settingsDomainFinance => 'Финансы';

  @override
  String get settingsDomainLife => 'Жизнь';

  @override
  String get settingsDomainHealth => 'Здоровье';

  @override
  String get settingsDomainVehicle => 'Транспорт';

  @override
  String get settingsDomainCalendar => 'Календарь';

  @override
  String get settingsDomainEducation => 'Образование';

  @override
  String get settingsHouseholdGenerateInviteLoading =>
      'Генерация кода приглашения…';

  @override
  String get settingsHouseholdGenerateInvite => 'Создать код приглашения';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"Код действует 72 часа. Новый участник видит только те разрешения, которые ты дал.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"Поделись этим кодом — действует, пока не присоединится один человек.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'Действует 72 часа';

  @override
  String get settingsHouseholdCopyButton => 'Копировать';

  @override
  String get settingsHouseholdShareButton => 'Поделиться';

  @override
  String get settingsMemoryHero => 'Что помнит ИИ.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count ФАКТОВ СОХРАНЕНО';
  }

  @override
  String get settingsMemoryComposerHint => 'Добавь новый факт...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Все · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Здоровье · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Финансы · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Образование · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Жизнь · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Транспорт · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'ИИ читает эти факты перед каждым ответом и персонализирует его для тебя.';

  @override
  String get settingsMentorSaveButton => 'Сохранить';

  @override
  String get settingsMentorSectionLabel => 'ОБРАЗ НАСТАВНИКА';

  @override
  String get settingsMentorIntroQuote =>
      '\"Выбери тон. ИИ будет давать все ответы этим голосом.\"';

  @override
  String get settingsMentorPersonaCalmName => 'Спокойный тренер';

  @override
  String get settingsMentorPersonaToughName => 'Жёсткий тренер';

  @override
  String get settingsMentorPersonaStoicName => 'Стоик-мудрец';

  @override
  String get settingsMentorFooter =>
      'Образ определяет ежедневные формулировки ИИ, вопросы для рефлексии и сводки Z-отчёта. Ты можешь изменить его в любой момент во время разговора.';

  @override
  String get settingsProfileAppBarTitle => 'Профиль';

  @override
  String get settingsProfileSectionPersonal => 'Личная информация';

  @override
  String get settingsProfileFieldFullName => 'Имя и фамилия';

  @override
  String get settingsProfileFieldEmail => 'Эл. почта';

  @override
  String get settingsProfileFieldBirthDate => 'Дата рождения';

  @override
  String get settingsProfileFieldGender => 'Пол';

  @override
  String get settingsProfileFieldHeight => 'Рост (см)';

  @override
  String get settingsProfileFieldWeight => 'Вес (кг)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'Группа крови';

  @override
  String get settingsProfileFieldChronicDiseases => 'Хронические заболевания';

  @override
  String get settingsProfileFieldAllergies => 'Аллергии';

  @override
  String get settingsProfileAllergiesHint => 'Разделяй запятыми';

  @override
  String get settingsProfileSectionGoals => 'Цели';

  @override
  String get settingsProfileGoalDailyCalories => 'Калории в день';

  @override
  String get settingsProfileGoalDailyWater => 'Вода в день';

  @override
  String get settingsProfileGoalSleep => 'Цель по сну';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Тренировки в неделю';

  @override
  String get settingsProfileGoalMonthlySavings => 'Сбережения в месяц';

  @override
  String get settingsProfileGoalYearlyReading => 'Чтение за год';

  @override
  String get settingsProfileUnitHours => 'ч';

  @override
  String get settingsProfileUnitDays => 'дн';

  @override
  String get settingsProfileUnitBooks => 'кн';

  @override
  String get settingsProfileSectionPreferences => 'Настройки';

  @override
  String get settingsProfileFieldLanguage => 'Язык';

  @override
  String get settingsProfileFieldTheme => 'Тема';

  @override
  String get settingsProfileUpdateButton => 'Обновить профиль';

  @override
  String get settingsProfileUpdatedSnack => 'Профиль обновлён';

  @override
  String get todayDomainFinance => 'Финансы';

  @override
  String get todayDomainEducation => 'Образование';

  @override
  String get todayDomainLife => 'Жизнь';

  @override
  String get todayDomainVehicle => 'Автомобиль';

  @override
  String get todayGreetingMorning => 'Доброе утро';

  @override
  String get todayGreetingAfternoon => 'Добрый день';

  @override
  String get todayGreetingEvening => 'Добрый вечер';

  @override
  String get todayGreetingNight => 'Спокойной ночи';

  @override
  String todayStreakDays(Object days) {
    return '$days дн.';
  }

  @override
  String get todaySectionQuickAdd => 'БЫСТРЫЙ ВВОД';

  @override
  String get todayQuickChipWeight => '+ вес';

  @override
  String get todayQuickChipMeal => '+ приём пищи';

  @override
  String get todayQuickChipTransaction => '+ операция';

  @override
  String get todayQuickChipPomodoro => '+ помодоро';

  @override
  String get todayQuickChipMood => '+ настроение';

  @override
  String get todayQuickChipKm => '+ км';

  @override
  String get todaySectionJournal => 'ДНЕВНИК';

  @override
  String get todayJournalHint => 'О чём вы думаете сегодня?';

  @override
  String get todayJournalSave => 'Сохранить →';

  @override
  String get todayJournalDefaultTitle => 'Дневник';

  @override
  String get todayMonthJanuary => 'Январь';

  @override
  String get todayMonthFebruary => 'Февраль';

  @override
  String get todayMonthMarch => 'Март';

  @override
  String get todayMonthApril => 'Апрель';

  @override
  String get todayMonthMay => 'Май';

  @override
  String get todayMonthJune => 'Июнь';

  @override
  String get todayMonthJuly => 'Июль';

  @override
  String get todayMonthAugust => 'Август';

  @override
  String get todayMonthSeptember => 'Сентябрь';

  @override
  String get todayMonthOctober => 'Октябрь';

  @override
  String get todayMonthNovember => 'Ноябрь';

  @override
  String get todayMonthDecember => 'Декабрь';

  @override
  String get todayWeekdayMonday => 'Понедельник';

  @override
  String get todayWeekdayTuesday => 'Вторник';

  @override
  String get todayWeekdayWednesday => 'Среда';

  @override
  String get todayWeekdayThursday => 'Четверг';

  @override
  String get todayWeekdayFriday => 'Пятница';

  @override
  String get todayWeekdaySaturday => 'Суббота';

  @override
  String get todayWeekdaySunday => 'Воскресенье';

  @override
  String get todayWeekdayShortMon => 'Пн';

  @override
  String get todayWeekdayShortTue => 'Вт';

  @override
  String get todayWeekdayShortWed => 'Ср';

  @override
  String get todayWeekdayShortThu => 'Чт';

  @override
  String get todayWeekdayShortFri => 'Пт';

  @override
  String get todayWeekdayShortSat => 'Сб';

  @override
  String get todayWeekdayShortSun => 'Вс';

  @override
  String get todayTabToday => 'Сегодня';

  @override
  String get todayTabAreas => 'Области';

  @override
  String get todayTabInsights => 'Аналитика';

  @override
  String get todayTabMe => 'Я';

  @override
  String get todayHowComputedHeader => 'КАК ЭТО СЧИТАЕТСЯ';

  @override
  String get todaySleepTitle => 'Сон';

  @override
  String get todaySleepManualEntryHeader => 'РУЧНОЙ ВВОД СНА';

  @override
  String get todaySleepBedtime => 'Время отхода ко сну';

  @override
  String get todaySleepWaketime => 'Время пробуждения';

  @override
  String get todaySleepSol => 'Засыпание (SOL)';

  @override
  String get todaySleepWaso => 'Ночные пробуждения (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count мин';
  }

  @override
  String get todaySleepSave => 'Сохранить данные сна';

  @override
  String get todaySaved => 'Сохранено';

  @override
  String get todaySectionLast7Days => 'ПОСЛЕДНИЕ 7 ДНЕЙ';

  @override
  String get todayStressTitle => 'Стресс';

  @override
  String get todayStressFactorBreakdownHeader => 'РАЗБИВКА ПО ФАКТОРАМ';

  @override
  String get todayStressManualInputsHeader => 'РУЧНОЙ ВВОД (НЕОБЯЗАТЕЛЬНО)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (мс)';

  @override
  String get todayStressInputRestingHr => 'ЧСС покоя (уд/мин)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Сохранить уровень стресса';

  @override
  String get todayStressFactorDefaultSuffix => ' (по умолчанию)';

  @override
  String get todayDietTitle => 'Питание';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'осталось $kcal ккал';
  }

  @override
  String get todayDietCustomFoodHeader => 'ДОБАВИТЬ СВОЁ БЛЮДО';

  @override
  String get todayDietFoodNameHint => 'Название блюда';

  @override
  String get todayAddButton => 'Добавить';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'Гидратация';

  @override
  String get todaySectionQuickAddShort => 'БЫСТРО ДОБАВИТЬ';

  @override
  String get todayHydrationCustomMlHint => 'Свой объём, мл';

  @override
  String get todayHydrationTodaysLogHeader => 'ЗАПИСИ ЗА СЕГОДНЯ';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count записей';
  }

  @override
  String get todayHydrationEmpty => 'Записей пока нет.';

  @override
  String get todayMedsTitle => 'Лекарства и добавки';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total принято';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'осталось $count';
  }

  @override
  String get todayMedsGroupMeds => 'ЛЕКАРСТВА';

  @override
  String get todayMedsGroupSupplements => 'ДОБАВКИ';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'ПРОПУЩЕНО СЕГОДНЯ ($count)';
  }

  @override
  String get todayMedsTaken => 'Принято';

  @override
  String get todayMedsTapToTake => 'Нажмите, чтобы принять';

  @override
  String get todayMoodTitle => 'Отслеживание настроения';

  @override
  String get todayMoodEnergyLevel => 'Уровень энергии';

  @override
  String get todayMoodAnxietyLevel => 'Уровень тревоги';

  @override
  String get todayMoodEmotionsHeader => 'ЭМОЦИИ';

  @override
  String get todayMoodStressTriggersHeader => 'ИСТОЧНИКИ СТРЕССА';

  @override
  String get todayMoodGratitudeHeader => 'ЗА ЧТО ВЫ БЛАГОДАРНЫ СЕГОДНЯ?';

  @override
  String get todayMoodGratitudeHint => 'Ваша заметка благодарности...';

  @override
  String get todayMoodJournalNoteHeader => 'ЗАМЕТКА В ДНЕВНИКЕ';

  @override
  String get todayMoodJournalNoteHint => 'Как прошёл ваш день...';

  @override
  String get todayMoodSelectorHeader => 'КАК ВЫ СЕБЯ ЧУВСТВУЕТЕ СЕГОДНЯ?';

  @override
  String get todayMoodLabelVeryBad => 'Очень плохо';

  @override
  String get todayMoodLabelBad => 'Плохо';

  @override
  String get todayMoodLabelNormal => 'Нормально';

  @override
  String get todayMoodLabelGood => 'Хорошо';

  @override
  String get todayMoodLabelVeryGood => 'Очень хорошо';

  @override
  String get todayMoodSavedSnack => 'Ваше настроение сохранено';

  @override
  String get todaySaveButton => 'Сохранить';

  @override
  String get todayCardioTitle => 'Кардио';

  @override
  String get todayCardioCustomMinutesHint => 'Своё число минут';

  @override
  String get todaySaveButtonAlt => 'Сохранить';

  @override
  String get todayWorkoutTitle => 'Тренировка';

  @override
  String get todayWorkoutRestDay => 'День отдыха — тренировки нет.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total подходов выполнено';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Подход $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count повторений';
  }

  @override
  String get todayStretchTitle => 'Растяжка и мобильность';

  @override
  String get todayLifestyleTitle => 'Дневник образа жизни';

  @override
  String get todayLifestyleCaffeine => 'Кофеин';

  @override
  String get todayLifestyleCaffeineSub => 'чашек сегодня';

  @override
  String get todayLifestyleAlcohol => 'Алкоголь';

  @override
  String get todayLifestyleAlcoholSub => 'единиц сегодня';

  @override
  String get todayLifestyleScreenTime => 'Экранное время';

  @override
  String get todayLifestyleOutdoorTime => 'Время на улице';

  @override
  String get todayLifestyleSocial => 'Социальное взаимодействие';

  @override
  String get todayLifestyleSocialSub => 'значимые контакты';

  @override
  String get todayLifestyleStressLevel => 'Уровень стресса';

  @override
  String get todayLifestyleStressCalm => 'Спокойно';

  @override
  String get todayLifestyleStressMax => 'Макс';

  @override
  String get todayLifestyleNotes => 'Заметки';

  @override
  String get todayLifestyleNotesHint => 'Что-то примечательное сегодня...';

  @override
  String get todayLifestyleSave => 'Сохранить дневник';

  @override
  String get todayLifestyleSavedSnack => 'Дневник образа жизни сохранён';

  @override
  String authResetLinkSent(Object email) {
    return 'Ссылка для сброса отправлена на $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'Не удалось отправить сброс: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Значение ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Обучение · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · лимит превышен';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount целей активно · серия $streak дн.';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'Сегодня выполнено $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'Осталось $weeks нед.';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Приоритет $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Вы уверены, что хотите удалить цель «$title»?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · цикл $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total циклов · пульс 64 → 58 уд/мин';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '«При нынешнем темпе — то есть квартальный DCA, 38 % сбережений — вы свободны в $age лет.»';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'через $years лет · безопасная ставка изъятия 4 %';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Программа $title запущена';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Жизнь · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '«Вы написали это в декабре 2025 года и перечитали 3 раза за последние 4 месяца. $count абзацев всё ещё не изменились.»';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'СЕГОДНЯШНИЕ ЗАПИСИ ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count записей';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count записей';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Значение: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count элем.';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'Сбой настройки: $error. Попробуйте снова.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'Сбой настройки: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days дн.';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'Ваш путь «$programName» завершён. Вы отметили $completed/$total дней (постоянство $consistency%)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · пропущено $missedDays дн.';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Неделя $week завершена, и вы отмечали почти каждый день ($days/7). Вы входите в ритм «$program» — не забывайте, каким трудным когда-то казалось то, что вы пропустили на этой неделе. На прошлой неделе это могло казаться далёким; теперь это входит в привычку. Этот темп прекрасен.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'На неделе $week вы сделали шаг в $days/7 дней. Тело и разум адаптируются — вы прошли больше половины, и это устойчивый темп. Что общего было у дней, когда вы не сбивались? Постарайтесь сохранить эту обстановку на следующей неделе.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 за неделю $week. Это немало — лучше, чем ноль. Не корите себя за пропущенные дни; причина не в лени, а в отсутствии триггера или избыточной сложности. Уменьшите шаг: например, попробуйте 3 минуты вместо 10. Начните на следующей неделе.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Неделя $week завершилась. Пока не закрепилось, и это нормально. Большинство людей в начале падают, встают и пробуют снова. Программа вас не ждёт — вы можете начать с 1-го дня в любой момент. Чего не хватило на этой неделе? Решите это и вернитесь к программе.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Каждый день в $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count раз за последние 30 дней';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ $count рутин выполнено по данным здоровья.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ «$name» выполнено на сегодня';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total рутин сохранено';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · из шаблона или с нуля';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · показано $shown';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '«$name» будет удалено. Это действие нельзя отменить.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Напоминание $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ «$name» обновлено';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Рутина «$name» создана';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Окончание: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Цель: $target · что вы сделали сегодня?';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count экспертных шаблонов · выбрать → настроить → использовать';
  }

  @override
  String templatesCount(Object count) {
    return '$count шаблонов';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count шагов';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Шаблон';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count элем.';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Настройка «$title» скоро';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Нет результатов по запросу «$query»';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"Требуются адрес электронной почты и пароль.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"Пароль не соответствует требованиям безопасности.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"Проверьте почту — подтвердите свой аккаунт.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"Адрес электронной почты или пароль не совпадают. Хотите попробовать ещё раз?\"';

  @override
  String get authForgotPasswordTitle => 'Сброс пароля';

  @override
  String get authForgotPasswordBody =>
      'Ссылка для сброса будет отправлена на ваш адрес электронной почты.';

  @override
  String get authEmailHint => 'Эл. почта';

  @override
  String get authCancel => 'Отмена';

  @override
  String get authSend => 'Отправить';

  @override
  String get authErrorValidEmailRequired =>
      '\"Требуется действующий адрес электронной почты.\"';

  @override
  String get authWelcomeTitle => 'Добро пожаловать\nв LifeOS.';

  @override
  String get authWelcomeSubtitle => '\"Ваши данные принадлежат вам.\"';

  @override
  String get authEmailLabel => 'ЭЛ. ПОЧТА';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'ПАРОЛЬ';

  @override
  String get authForgotPasswordLink => 'Забыли пароль';

  @override
  String get authPasswordMinHint => 'не менее 8 символов';

  @override
  String get authErrorLabel => 'ОШИБКА';

  @override
  String get authCreateAccount => 'Создать аккаунт';

  @override
  String get authSignIn => 'Войти';

  @override
  String get authLegalPrefix => 'Продолжая, вы принимаете ';

  @override
  String get authTermsOfUse => 'Условия использования';

  @override
  String get authLegalAnd => ' и ';

  @override
  String get authPrivacyPolicy => 'Политику конфиденциальности';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Войти';

  @override
  String get authSignUpTab => 'Регистрация';

  @override
  String get routinesDeleteConfirmTitle => 'Удалить рутину?';

  @override
  String get routinesDeleteCancel => 'Отмена';

  @override
  String get routinesDeleteConfirmButton => 'Удалить';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" выполнено сегодня';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" удалено';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" выполнено';
  }

  @override
  String get routineReminderChannelName => 'Напоминания о рутинах';

  @override
  String get routineReminderChannelDesc =>
      'Ежедневные напоминания о ваших рутинах';

  @override
  String get routineReminderBodyCalm =>
      'Мягкое напоминание: рутина ждёт — когда будете готовы.';

  @override
  String get routineReminderBodyTough =>
      'Без отговорок. Закрой сегодняшнюю рутину — сейчас.';

  @override
  String get routineReminderBodyStoic =>
      'Что в твоей власти: эта рутина. Позаботься о ней.';

  @override
  String get routineReminderActionDone => 'Готово';

  @override
  String get logEditTopBarLabel => 'Журнал · Изменить';

  @override
  String get logEditTitle => 'Ежедневная отметка';

  @override
  String get logEditSearchHint => 'Поиск категории';

  @override
  String get logEditNoValueYet => 'Значения пока нет';

  @override
  String get logEditNoRecordsYet => 'Записей пока нет';

  @override
  String get logEditSaveButton => 'Сохранить';

  @override
  String get logEditCancelButton => 'Отмена';

  @override
  String get logEditTextLabel => 'Текст';

  @override
  String get lifeMilestoneCancelButton => 'Отмена';

  @override
  String get lifeMilestoneAddButton => 'Добавить';

  @override
  String get healthBodyLastMeasurementMeta =>
      'ПОСЛЕДНЕЕ ИЗМЕРЕНИЕ · СЕГОДНЯ УТРОМ 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'ПОСЛЕДНЕЕ ОБНОВЛЕНИЕ · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Значение';

  @override
  String get healthBloodworkSaveButton => 'Сохранить';

  @override
  String get financeBudgetMonthHeader => 'ЭТОТ МЕСЯЦ · АПРЕЛЬ';

  @override
  String get financeSubsRoleTagFinance => 'ФИНАНСЫ';

  @override
  String get financeSubsSectionActive => 'АКТИВНЫЕ · 5';

  @override
  String get financeSubsSectionUnused => 'НЕ ИСПОЛЬЗУЮТСЯ · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Настройка жизни';

  @override
  String get onboardingFlowSkip => 'Пропустить';

  @override
  String get onboardingFlowNext => 'Далее';

  @override
  String get onboardingFlowBuilding => 'Создание...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Кем вы хотите стать?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Опишите человека, которым вы стремитесь стать.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'напр. Дисциплинированный, финансово независимый созидатель, живущий по своим правилам.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'ТЕГИ ИДЕНТИЧНОСТИ';

  @override
  String get onboardingFlowLifeDomainTitle => 'Жизненные приоритеты';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Оцените, насколько важна каждая сфера в вашей жизни (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Здоровье';

  @override
  String get onboardingFlowLifeDomainFinance => 'Финансы';

  @override
  String get onboardingFlowLifeDomainEducation => 'Образование';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Отношения';

  @override
  String get onboardingFlowLifeDomainMindset => 'Мышление';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Свобода';

  @override
  String get onboardingFlowLifeVisionTitle => 'Долгосрочное видение';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Добавьте цели на разные временные горизонты.';

  @override
  String get onboardingFlowLifeAddGoal => 'Добавить цель';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Горизонт';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Название';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Измеримая цель';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'напр. чистый капитал 100 тыс.';

  @override
  String get onboardingFlowCancel => 'Отмена';

  @override
  String get onboardingFlowAdd => 'Добавить';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Стратегическое направление';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Что направляет ваши решения в этом году?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'ГЛАВНЫЙ ФОКУС В ЭТОМ ГОДУ';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'напр. Построить финансовую независимость через свой стартап';

  @override
  String get onboardingFlowLifeChangeLabel => 'ЧТО ДОЛЖНО ИЗМЕНИТЬСЯ';

  @override
  String get onboardingFlowLifeChangeHint =>
      'напр. Перестать откладывать сессии глубокой работы';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Правило согласованности';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Когда день следует считать согласованным с вашими целями?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Выполнить хотя бы 1 важную задачу';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Записать 3+ продуктивных часа';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Следовать своему ежедневному распорядку';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Своё правило';

  @override
  String get onboardingFlowLifeFinishButton => 'Завершить настройку жизни';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Настройка обучения';

  @override
  String get onboardingFlowEducationFocusTitle => 'Текущий фокус';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Какова ваша главная образовательная или карьерная цель сейчас?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'УНИВЕРСИТЕТ';

  @override
  String get onboardingFlowEducationFocusExam => 'ЭКЗАМЕН';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'СМЕНА КАРЬЕРЫ';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'РАЗВИТИЕ НАВЫКОВ';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Теги интересов';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Недельная цель';

  @override
  String get onboardingFlowEducationItemsTitle => 'Темы изучения';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Добавьте курсы, книги или проекты, над которыми вы сейчас работаете.';

  @override
  String get onboardingFlowEducationAddItem => 'Добавить тему';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'напр. Матанализ 101, Python-буткемп';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Доступность по неделям';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'В какие дни вы можете заниматься?';

  @override
  String get onboardingFlowDayMonday => 'Понедельник';

  @override
  String get onboardingFlowDayTuesday => 'Вторник';

  @override
  String get onboardingFlowDayWednesday => 'Среда';

  @override
  String get onboardingFlowDayThursday => 'Четверг';

  @override
  String get onboardingFlowDayFriday => 'Пятница';

  @override
  String get onboardingFlowDaySaturday => 'Суббота';

  @override
  String get onboardingFlowDaySunday => 'Воскресенье';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Конструктор расписания';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Мы равномерно распределили ваши недельные минуты. При необходимости измените.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Расписание ещё не создано.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Проверить и создать';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Ваша учебная среда готова.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Фокус';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Активные темы';

  @override
  String get onboardingFlowEducationFinishButton => 'Завершить настройку';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Текущая стоимость (\$)';

  @override
  String get templatesLibraryTitle => 'Библиотека шаблонов';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Шаблоны · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Рутина с нуля';

  @override
  String get templatesReadyHeading => 'Готовые шаблоны';

  @override
  String get templatesRecommendCta =>
      'Не знаете, с чего начать? Предложу вам научно обоснованную отправную точку.';

  @override
  String get templatesSearchHint => 'Поиск шаблонов...';

  @override
  String get templatesDomainAll => 'Все';

  @override
  String get templatesNoMatch => 'Нет подходящих шаблонов';

  @override
  String get templatesNotFoundTitle => 'Шаблон не найден';

  @override
  String get templatesNotFoundHeading => 'Этот шаблон не существует';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'ОПИСАНИЕ';

  @override
  String get templatesSectionWhy => 'ПОЧЕМУ ЭТО?';

  @override
  String get templatesSectionContents => 'СОДЕРЖАНИЕ';

  @override
  String get templatesSectionEvidence => 'НАУЧНАЯ ОСНОВА';

  @override
  String get templatesUseCta => 'Использовать этот шаблон';

  @override
  String get templatesCustomizeFirst => 'Сначала настроить';

  @override
  String get templatesStartStepByStep => 'Начать пошагово';

  @override
  String templatesSaveFailed(Object error) {
    return 'Не удалось сохранить рутину: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ «$title» добавлен в ваш список рутин';
  }

  @override
  String get templatesPlayerTitle => 'Пошагово';

  @override
  String get templatesNoSteps => 'В этом шаблоне нет шагов';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ШАГ $number';
  }

  @override
  String get templatesBack => 'Назад';

  @override
  String get templatesFinishAddRoutine => 'Завершить и добавить в рутину';

  @override
  String get templatesNextStep => 'Следующий шаг';

  @override
  String templatesAddFailed(Object error) {
    return 'Не удалось добавить: $error';
  }

  @override
  String get templatesUniversalTitle => 'Библиотека';

  @override
  String get templatesUniversalSearchHint =>
      'Поиск шаблонов, панелей, протоколов…';

  @override
  String get templatesUniversalEmptyCategory =>
      'В этой категории нет содержимого';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get categoriesArchive => 'Архив';

  @override
  String get categoriesEmptyTitle => 'Пока нет категорий';

  @override
  String get categoriesEmptyMessage =>
      'Добавьте первую категорию, чтобы начать.';

  @override
  String get categoriesSearchHint => 'Поиск категорий';

  @override
  String get categoriesNoMatchTitle => 'Совпадений нет';

  @override
  String get categoriesNoMatchMessage => 'Попробуйте другой запрос.';

  @override
  String get categoriesInactive => 'Неактивно';

  @override
  String get categoriesBuiltIn => 'Встроенная';

  @override
  String get categoriesUnarchived => 'Категория извлечена из архива';

  @override
  String get categoriesArchived => 'Категория архивирована';

  @override
  String get categoriesActionFailed => 'Не удалось выполнить действие';

  @override
  String get categoriesLoadFailedTitle => 'Не удалось загрузить категории';

  @override
  String get categoriesTryAgain => 'Пожалуйста, попробуйте снова.';

  @override
  String get categoriesNewCategory => 'Новая категория';

  @override
  String get categoriesFieldTitle => 'Название';

  @override
  String get categoriesFieldType => 'Тип';

  @override
  String get categoriesTypeBoolean => 'Логический (выполнено / не выполнено)';

  @override
  String get categoriesTypeNumeric => 'Числовой (кг, мин, ₺, количество)';

  @override
  String get categoriesTypeText => 'Текст';

  @override
  String get categoriesTypeScale => 'Шкала (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Единица';

  @override
  String get categoriesFieldMin => 'Мин';

  @override
  String get categoriesFieldMax => 'Макс';

  @override
  String get categoriesFieldColor => 'Цвет';

  @override
  String get categoriesFieldIcon => 'Значок';

  @override
  String get categoriesCancel => 'Отмена';

  @override
  String get categoriesCreate => 'Создать';

  @override
  String get categoriesNameRequired => 'Требуется имя';

  @override
  String get categoriesNameTaken => 'Имя уже используется';

  @override
  String get categoriesCreated => 'Категория создана';

  @override
  String get categoriesCreateFailed => 'Не удалось создать категорию';

  @override
  String get categoriesTypeShortBoolean => 'Логический';

  @override
  String get categoriesTypeShortScale => 'Шкала';

  @override
  String get categoriesTypeShortNumeric => 'Числовой';

  @override
  String get categoriesDetailFallback => 'Категория';

  @override
  String get categoriesNotFound => 'Категория не найдена';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Категория · $title';
  }

  @override
  String get categoriesSectionDetails => 'Подробности';

  @override
  String get categoriesActive => 'Активно';

  @override
  String get categoriesSave => 'Сохранить';

  @override
  String get categoriesSectionLogs => 'Записи журнала';

  @override
  String get categoriesNoEntries => 'Пока нет записей.';

  @override
  String get categoriesSectionPlans => 'Планы';

  @override
  String get categoriesAddPlan => 'Добавить план';

  @override
  String get categoriesNoPlans => 'Пока нет планов.';

  @override
  String get categoriesYes => 'Да';

  @override
  String get categoriesNo => 'Нет';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Источник: $source';
  }

  @override
  String get categoriesFilterAll => 'Все';

  @override
  String get categoriesCadenceDaily => 'Ежедневно';

  @override
  String get categoriesCadenceWeekly => 'Еженедельно';

  @override
  String get categoriesCadenceMonthly => 'Ежемесячно';

  @override
  String get categoriesCadenceYearly => 'Ежегодно';

  @override
  String get categoriesFilterWithNotes => 'С заметками';

  @override
  String get categoriesFilterRecent => 'Недавние';

  @override
  String get categoriesFilter7d => '7д';

  @override
  String get categoriesFilter30d => '30д';

  @override
  String get categoriesFilter90d => '90д';

  @override
  String get categoriesSummaryCount => 'Записи';

  @override
  String get categoriesSummaryTotal => 'Всего';

  @override
  String get categoriesSummaryAvg => 'Сред.';

  @override
  String get categoriesNewEntry => 'Новая запись';

  @override
  String get categoriesEditEntry => 'Изменить запись';

  @override
  String get categoriesPickDate => 'Выбрать дату';

  @override
  String get categoriesCompleted => 'Завершено';

  @override
  String get categoriesFieldNote => 'Заметка';

  @override
  String get categoriesFieldSource => 'Источник';

  @override
  String get categoriesDeleteConfirmTitle => 'Удалить категорию?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Все записи в этой категории будут удалены.';

  @override
  String get categoriesDelete => 'Удалить';

  @override
  String get categoriesNewPlan => 'Новый план';

  @override
  String get categoriesEditPlan => 'Изменить план';

  @override
  String get categoriesFieldCadence => 'Частота';

  @override
  String get categoriesFieldDetailOptional => 'Подробности (необязательно)';

  @override
  String get categoriesDeletePlanTitle => 'Удалить план?';

  @override
  String get categoriesDeletePlanBody => 'Этот план будет удалён безвозвратно.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'ШАГ $step ИЗ $total';
  }

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingContinue => 'Далее';

  @override
  String get onboardingInitialize => 'Запустить LifeOS';

  @override
  String get onboardingOptionalSuffix => '(необязательно)';

  @override
  String get onboardingStepActorTitle => 'Актёр';

  @override
  String get onboardingStepActorSubtitle =>
      'Ваши биометрические данные — основа всех метрик, которые рассчитывает LifeOS.';

  @override
  String get onboardingGenderLabel => 'ПОЛ';

  @override
  String get onboardingGenderMale => 'Мужской';

  @override
  String get onboardingGenderFemale => 'Женский';

  @override
  String get onboardingAgeLabel => 'Возраст';

  @override
  String get onboardingUnitYears => 'лет';

  @override
  String get onboardingHeightLabel => 'Рост';

  @override
  String get onboardingUnitCm => 'см';

  @override
  String get onboardingUnitFt => 'фут';

  @override
  String get onboardingWeightLabel => 'Вес';

  @override
  String get onboardingUnitKg => 'кг';

  @override
  String get onboardingUnitLb => 'фунт';

  @override
  String get onboardingStepEngineTitle => 'Двигатель';

  @override
  String get onboardingStepEngineSubtitle =>
      'Текущие заболевания, лекарства и добавки — чтобы советы ИИ были безопасными и персональными.';

  @override
  String get onboardingConditionsLabel => 'Заболевания';

  @override
  String get onboardingConditionsHint => 'напр., астма, гипертония';

  @override
  String get onboardingMedicationsLabel => 'Принимаемые лекарства';

  @override
  String get onboardingMedicationNamePlaceholder => 'Название лекарства';

  @override
  String get onboardingMedicationDosePlaceholder => 'Доза (напр., 10 мг)';

  @override
  String get onboardingMedicationFreqPlaceholder =>
      'Частота (напр., 1 раз в день)';

  @override
  String get onboardingSupplementsLabel => 'Добавки';

  @override
  String get onboardingSupplementNamePlaceholder => 'Название добавки';

  @override
  String get onboardingSupplementDosePlaceholder => 'Доза (напр., 1000 МЕ)';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Частота (напр., ежедневно)';

  @override
  String get onboardingAllergiesLabel => 'Аллергии';

  @override
  String get onboardingAllergiesHint => 'напр., арахис, пенициллин';

  @override
  String get onboardingStepMotionTitle => 'Движение';

  @override
  String get onboardingStepMotionSubtitle =>
      'Укажите свой уровень активности и дни регулярных тренировок.';

  @override
  String get onboardingActivityLevelLabel => 'УРОВЕНЬ АКТИВНОСТИ';

  @override
  String get onboardingActivitySedentary => 'Малоподвижный';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Офисная работа, преимущественно сидя.';

  @override
  String get onboardingActivityLight => 'Слегка активный';

  @override
  String get onboardingActivityLightDesc => '1–3 лёгкие тренировки в неделю.';

  @override
  String get onboardingActivityModerate => 'Умеренно активный';

  @override
  String get onboardingActivityModerateDesc =>
      '3–5 умеренных тренировок в неделю.';

  @override
  String get onboardingActivityVery => 'Очень активный';

  @override
  String get onboardingActivityVeryDesc =>
      '6+ интенсивных тренировок в неделю.';

  @override
  String get onboardingActivitySuper => 'Сверхактивный';

  @override
  String get onboardingActivitySuperDesc => 'Спортсмен / физическая работа.';

  @override
  String get onboardingWorkoutDaysLabel => 'ДНИ ТРЕНИРОВОК';

  @override
  String get onboardingDayMon => 'Пн';

  @override
  String get onboardingDayTue => 'Вт';

  @override
  String get onboardingDayWed => 'Ср';

  @override
  String get onboardingDayThu => 'Чт';

  @override
  String get onboardingDayFri => 'Пт';

  @override
  String get onboardingDaySat => 'Сб';

  @override
  String get onboardingDaySun => 'Вс';

  @override
  String get onboardingStepRechargeTitle => 'Перезарядка';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Качественный сон — основа всех остальных метрик.';

  @override
  String get onboardingSleepTargetLabel => 'Целевая длительность сна';

  @override
  String get onboardingUnitHours => 'ч';

  @override
  String get onboardingScheduleLabel => 'РЕЖИМ';

  @override
  String get onboardingBedtimeLabel => 'Отбой';

  @override
  String get onboardingWakeUpLabel => 'Подъём';

  @override
  String get onboardingStepNorthStarTitle => 'Полярная звезда';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Выберите направление. Остальное мы рассчитаем.';

  @override
  String get onboardingGoalLose => 'Снижение';

  @override
  String get onboardingGoalLoseDesc =>
      'Устойчивый дефицит калорий с сохранением мышечной массы.';

  @override
  String get onboardingGoalMaintain => 'Поддержание';

  @override
  String get onboardingGoalMaintainDesc =>
      'Стабильный вес, упор на результаты и восстановление.';

  @override
  String get onboardingGoalGain => 'Набор';

  @override
  String get onboardingGoalGainDesc => 'Профицит калорий для роста мышц.';

  @override
  String get onboardingDailyFuelLabel => 'ВАШЕ ДНЕВНОЕ ТОПЛИВО';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories ккал';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'БЕЛОК';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams г';
  }

  @override
  String get resetPasswordTitle => 'Задайте новый пароль';

  @override
  String get resetPasswordBody =>
      'Введите новый пароль для вашей учётной записи.';

  @override
  String get resetPasswordSubmit => 'Обновить пароль';

  @override
  String get resetPasswordSuccess => 'Пароль обновлён.';

  @override
  String get resetPasswordFailed =>
      'Не удалось обновить пароль. Попробуйте ещё раз.';

  @override
  String get onb2HeroTitle => 'ИИ, который видит всю твою жизнь.';

  @override
  String get onb2HeroQuote =>
      'Ничего не покидает твоё устройство, если ты не включишь синхронизацию.';

  @override
  String get onb2Proof1T => 'Зашифровано';

  @override
  String get onb2Proof1D =>
      'Заперто на устройстве с SQLCipher. Облако опционально.';

  @override
  String get onb2Proof2T => 'Без аккаунта';

  @override
  String get onb2Proof2D => 'Без почты. Полный доступ с первой секунды.';

  @override
  String get onb2Proof3T => 'ИИ на устройстве';

  @override
  String get onb2Proof3D => 'Gemma работает на твоём телефоне — без сервера.';

  @override
  String get onb2Disclaimer =>
      'LifeOS — не медицинское приложение; оно не диагностирует и не лечит. Показанные паттерны — корреляции, а не причинность.';

  @override
  String get onb2DisclaimerAck => 'Понятно';

  @override
  String get onb2Start => 'Начать';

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
  String get onb2IntentTitle => 'Что ты больше всего хочешь улучшить сейчас?';

  @override
  String get onb2IntentSub =>
      'Выбери одно — твой twin начнётся здесь. Потом можно изменить.';

  @override
  String get onb2IntentSleep => 'Лучший сон';

  @override
  String get onb2IntentSleepD => 'Режим + отдых';

  @override
  String get onb2IntentEnergy => 'Больше энергии';

  @override
  String get onb2IntentEnergyD => 'Движение + питание';

  @override
  String get onb2IntentMoney => 'Контроль денег';

  @override
  String get onb2IntentMoneyD => 'Бюджет + накопления';

  @override
  String get onb2IntentFocus => 'Фокус и учёба';

  @override
  String get onb2IntentFocusD => 'Глубокая работа';

  @override
  String get onb2IntentHabit => 'Стабильность привычек';

  @override
  String get onb2IntentHabitD => 'Рутина + серия';

  @override
  String get onb2IntentBalance => 'Общий баланс';

  @override
  String get onb2IntentBalanceD => 'Всего понемногу';

  @override
  String get onb2SkipForNow => 'Пока пропустить';

  @override
  String get onb2Continue => 'Далее';

  @override
  String get onb2ContextTitle => 'Несколько лёгких вопросов.';

  @override
  String get onb2ContextSub =>
      'Тяжёлое (лекарства, биометрия) — позже, при первом использовании функции.';

  @override
  String get onb2BedtimeQ => 'Во сколько ты обычно ложишься?';

  @override
  String get onb2BedBefore22 => 'До 22:00';

  @override
  String get onb2BedAfter01 => 'После 01:00';

  @override
  String get onb2WakeQ => 'Цель подъёма?';

  @override
  String get onb2WakeVariable => 'по-разному';

  @override
  String get onb2SleepTargetLabel => 'Цель сна';

  @override
  String get onb2SkipStep => 'Пропустить';

  @override
  String get onb2TwinForming => 'Твой twin формируется.';

  @override
  String get onb2TwinFormingSub =>
      'Из твоих ответов складывается настоящий старт.';

  @override
  String get onb2SeedRoutineSub => '3 шага · ежедневно';

  @override
  String get onb2SeedTrackingT => 'Трекинг готов';

  @override
  String get onb2SeedTrackingD => 'Быстрое добавление + вручную или HealthKit';

  @override
  String get onb2SeedInsightT => 'Первая цель инсайта';

  @override
  String get onb2SeedInsightD => 'Первый паттерн после 5 дней данных';

  @override
  String get onb2Ready => 'Готово';

  @override
  String get onb2RoutineSleep => 'Вечернее замедление';

  @override
  String get onb2RoutineEnergy => 'Утренняя энергия';

  @override
  String get onb2RoutineMoney => 'Вечерний учёт трат';

  @override
  String get onb2RoutineFocus => 'Блок глубокого фокуса';

  @override
  String get onb2RoutineHabit => 'Ежедневный якорь';

  @override
  String get onb2RoutineBalance => 'Вечерний баланс';

  @override
  String get onb2FirstTouchTitle => 'Одно касание на сегодня.';

  @override
  String get onb2FirstTouchSub => 'Отметь воду — отсюда twin начинает учиться.';

  @override
  String get onb2WaterCup => 'Стакан воды';

  @override
  String get onb2WaterHint => 'Заполняй по мере питья · цель 2,5 л';

  @override
  String get onb2FirstLogCelebrate =>
      'Первая запись готова. Twin начал учиться — первый паттерн появится после 5 дней данных.';

  @override
  String get onb2DoLater => 'Сделаю позже';

  @override
  String get onb2NotifTitle => 'Напоминать о вечерней рутине?';

  @override
  String get onb2NotifSub =>
      'Голосом твоего ментора, максимум 1 в день. Отключается в любой момент.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Ментор';

  @override
  String get onb2NotifPreviewBody =>
      '«Вечернее замедление скоро. Готов закрыть день?»';

  @override
  String get onb2NotifFootnote =>
      'Без спама. Одно мягкое напоминание — только в час рутины.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'Не сейчас';

  @override
  String get onb2NotifAccept => 'Напоминать';

  @override
  String get onb2PaywallTitle => 'Хочешь, чтобы twin стал глубже?';

  @override
  String get onb2PaywallSub =>
      'Начни свободно с Free. Pro открывает более глубокий анализ.';

  @override
  String get onb2FreeFeatures =>
      '5 сфер · быстрый ввод · недельный дайджест · 5 рутин';

  @override
  String get onb2ProFeatures =>
      'Безлимит рутин · ИИ на устройстве · корреляции сфер · HealthKit · месячный дайджест · шифрованная синхронизация';

  @override
  String get onb2ContinueFree => 'Продолжить с Free';

  @override
  String get onb2TryPro => 'Попробовать Pro';

  @override
  String get todayNowKickerRoutine => 'СЕЙЧАС · РУТИНА';

  @override
  String get todayNowKickerBreak => 'СЕЙЧАС · ПЕРЕДЫШКА';

  @override
  String get todayNowKickerEvening => 'СЕЙЧАС · ИТОГ ДНЯ';

  @override
  String get todayNowMoodSub => 'дневной чек-ин · 10 секунд';

  @override
  String get todayNowEveningTitle => 'Расскажи о дне за 5 минут.';

  @override
  String get todayNowEveningSub => 'Z-отчёт · голосом или текстом';

  @override
  String get todayNowStartZ => 'Начать Z-отчёт';

  @override
  String get todayNowTomorrow => 'Завтра';

  @override
  String get todayNowComplete => 'Выполнить';

  @override
  String get todayNowSnooze => 'Позже';

  @override
  String get todayNowAllDone => 'На сегодня всё — просто следи за пульсом.';

  @override
  String get todayNowTodayTag => 'сегодня';

  @override
  String get todaySectionPulse => 'Пульс сфер';

  @override
  String get todayArchiveRow => 'Архив — прошлые дни';

  @override
  String get pw2Hero => 'Пусть твой twin станет глубже.';

  @override
  String get pw2HeroSub =>
      'Начни свободно с Free. Pro открывает корреляции сфер и ежедневный анализ на устройстве.';

  @override
  String get pw2TableTitle => 'Честное сравнение';

  @override
  String get pw2RowDomains => 'Базовый трекинг 5 сфер';

  @override
  String get pw2RowQuickAdd => 'Быстрое добавление';

  @override
  String get pw2RowWeekly => 'Недельный дайджест';

  @override
  String get pw2RowRoutines => 'Активные рутины';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'ИИ-анализ дневника на устройстве';

  @override
  String get pw2RowCross => 'Корреляции между сферами';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Месячный дайджест';

  @override
  String get pw2RowVoiceZ => 'Голосовой Z-отчёт';

  @override
  String get pw2RowAnalytics => 'Расширенная аналитика';

  @override
  String get pw2RowSync => 'Синхронизация трекинга между устройствами';

  @override
  String get pw2RowExport => 'Экспорт данных';

  @override
  String get pw2TrialTitle => '14 дней пробного · что и когда';

  @override
  String get pw2TrialNoSurprise => 'Без сюрпризов. Даты ясны.';

  @override
  String get pw2TrialN1T => 'Сегодня · полный доступ';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · все функции Pro';
  }

  @override
  String get pw2TrialN2T => 'День 12 · всё ещё бесплатно';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · осталось 2 дня — отменить можно в магазине';
  }

  @override
  String get pw2TrialN3T => 'День 14 · начало списаний';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · магазин спишет, если не отменишь';
  }

  @override
  String get pw2TrialCta => '14 дней бесплатно';

  @override
  String get pw2GoPro => 'Перейти на Pro';

  @override
  String get pw2GoPlus => 'Перейти на Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/мес · автопродление · отмена в любой момент';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/год · автопродление · отмена в любой момент';
  }

  @override
  String get pw2PeriodMonthly => 'Ежемесячно';

  @override
  String get pw2PeriodYearly => 'Ежегодно';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Экономия $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Бесплатный пробный период действует для месячных планов — годовой план начинается сразу.';

  @override
  String get pw2NoTrialNote =>
      'У этого продукта нет пробного — но Free всегда полный и бессрочный. Попробуй сначала его.';

  @override
  String get pw2StoreFailMsg =>
      'Магазин недоступен. Цены не загрузились — проверь соединение.';

  @override
  String get pw2CtaWaitsPrice => 'станет активной после загрузки цены';

  @override
  String get pw2FreeWorks =>
      'Free всегда работает полностью — даже если цены не загрузились.';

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
      'Мы только знакомимся. Я буду чётче, чем больше ты меня наполняешь.';

  @override
  String get twinStateSparse => 'Я обретаю форму — ещё несколько дней.';

  @override
  String get twinStateRich => 'Я уже хорошо тебя знаю. Хочешь что-то спросить?';

  @override
  String get twinStateDormant =>
      'Я здесь, я подожду. Возвращайся, когда будешь готов.';

  @override
  String get twinLabel => 'ТВОЙ TWIN';

  @override
  String get healthConnectTitle => 'Подключите данные о здоровье';

  @override
  String healthConnectBody(String source) {
    return 'Автоматически получайте шаги, сон, пульс и тренировки из $source. Данные остаются зашифрованными на устройстве.';
  }

  @override
  String get healthConnectCta => 'Подключить';

  @override
  String get healthConnectConnected => 'Подключено';

  @override
  String get healthConnectSyncNow => 'Синхронизировать';

  @override
  String get healthConnectSyncing => 'Синхронизация…';

  @override
  String healthConnectStepsToday(String steps) {
    return 'сегодня $steps шагов';
  }

  @override
  String get healthConnectDenied =>
      'Нужно разрешение — включите доступ к здоровью в Настройках.';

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
      'Автоматически выполняется по данным о здоровье';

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
  String get entitlementRepairTitle => 'Не удалось подтвердить вашу подписку';

  @override
  String get entitlementRepairBody =>
      'Покупка активна на этом устройстве, но наш сервер не смог связать её с вашим аккаунтом. При переустановке или смене телефона доступ может быть потерян. Восстановление занимает несколько секунд.';

  @override
  String get entitlementRepairAction => 'Восстановить покупки';

  @override
  String get entitlementRepairBusy => 'Восстановление…';
}
