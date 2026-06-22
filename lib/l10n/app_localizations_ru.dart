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
      'Закономерности — это корреляции. Сила ≥ 0.7 надёжна · 0.5–0.7 возможна. Они не означают причинно-следственной связи — это сигналы, меняющиеся вместе.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Когда «$a» растёт, «$b» тоже склонен расти.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Когда «$a» растёт, «$b» склонен падать.';
  }

  @override
  String get brainInsightStrengthLabel => 'сила';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nИзмерено за $n общих дней (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      'Ваш мозг остаётся на устройстве в зашифрованном виде. Рекомендации носят информационный характер; это не диагноз и не инвестиционный совет.';

  @override
  String get brainSettingsPrivacyCard =>
      'Ваш мозг на 100% находится на устройстве и зашифрован (sqlite3mc). Никакие личные данные его не покидают. Наружу уходят только анонимные запросы для цен/новостей/погоды.';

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
  String get healthLastBloodworkMeta =>
      'ПОСЛЕДНИЙ АНАЛИЗ · 14 ФЕВРАЛЯ · ПАНЕЛЬ 3';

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
  String get miscWeeklyCardMood => 'Среднее настроение';

  @override
  String get miscWeeklyCardFocus => 'Часы фокуса';

  @override
  String get miscWeeklyCardHabit => 'Привычки';

  @override
  String get miscWeeklyCardAlignment => 'Согласованность';

  @override
  String get miscWeeklyAiRoleTag => 'РЕФЛЕКСИЯ · ИИ';

  @override
  String get miscWeeklySectionRetreat => 'РЕТРИТ ИЗ 3 ВОПРОСОВ';

  @override
  String get miscWeeklyQuestion1Label => 'вопрос 1';

  @override
  String get miscWeeklyQuestion2Label => 'вопрос 2';

  @override
  String get miscWeeklyQuestion3Label => 'вопрос 3';

  @override
  String get miscWeeklySectionThemes => 'ОБЛАКА ТЕМ (ПОСЛЕДНИЕ 30 ДН)';

  @override
  String get miscWeeklySaveReport => 'Сохранить недельный отчёт';

  @override
  String get miscWeeklyPastReports => 'Прошлые отчёты (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"Я сохраню это в категории «жизнь» с уверенностью 72%. Учту это в следующем разговоре.\"';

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
  String get onb2HeroTitle => 'Единственный ИИ, который видит всю твою жизнь.';

  @override
  String get onb2HeroQuote => 'Ничего не покидает твоё устройство.';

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
  String get pw2RowSync => 'Шифрованная синхронизация + бэкап';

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
  String get pw2TrialN2T => 'День 12 · напоминание';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · уведомление «списание через 2 дня»';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Автоматически выполняется по данным о здоровье';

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
