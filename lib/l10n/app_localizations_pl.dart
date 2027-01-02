// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Informacja o prywatności';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Niektóre zgody zostały wyłączone dla Twojego bezpieczeństwa.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Nie udało się dokończyć wyłączania niektórych zgód, więc przerwaliśmy ponawianie.';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen => 'Włącz zgody ponownie';

  @override
  String get bloodCatalogRangeTitle => 'O tych zakresach';

  @override
  String get bloodCatalogRangeBody =>
      'To zakresy z katalogu, a nie z Twojego wyniku laboratoryjnego. Sprawdź jednostki i przedział referencyjny na własnym wyniku.';

  @override
  String get bloodCatalogReviewTitle => 'Sprawdź swoje wyniki';

  @override
  String get bloodCatalogReviewBody =>
      'Sam wynik mieszczący się w tych zakresach lub poza nimi nie pozwala rozpoznać ani wykluczyć choroby. Omów wyniki z wykwalifikowanym specjalistą medycznym.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Ten ekran nie ocenia stanów nagłych. Jeśli objawy wymagają pilnej pomocy, pilnie skorzystaj z opieki medycznej.';

  @override
  String get lifeGratitudeGuidance =>
      'Możesz pozostawić wiersze puste. Zapisz, gdy zechcesz.';

  @override
  String get lifeBreathingGuidance =>
      'Wybierz rytm i podążaj za minutnikiem. W każdej chwili możesz wstrzymać ćwiczenie.';

  @override
  String get settingsMentorSampleLabel => 'PRZYKŁADOWY STYL';

  @override
  String get settingsMentorCalmSample1 =>
      'Wybierz jeden mały krok, który wydaje Ci się dziś wykonalny.';

  @override
  String get settingsMentorCalmSample2 =>
      'Możesz dostosować plan, nie rezygnując z niego.';

  @override
  String get settingsMentorToughSample1 =>
      'Wybierz następne działanie i zdecyduj, kiedy je wykonasz.';

  @override
  String get settingsMentorToughSample2 => 'Sprecyzuj plan: co, kiedy i gdzie?';

  @override
  String get settingsMentorStoicSample1 =>
      'Skup się na tym, na co masz dziś wpływ.';

  @override
  String get settingsMentorStoicSample2 =>
      'Wróć do kolejnego kroku, nad którym masz kontrolę.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'W tej kategorii nie ma jeszcze zapisanych notatek.';

  @override
  String get settingsMemoryEmpty =>
      'Nie ma jeszcze zapisanych notatek. Dodaj powyżej notatkę, aby zapamiętać preferencję lub szczegół.';

  @override
  String get settingsMemoryExamples =>
      'Przykład: „Wolę ćwiczyć rano” lub „Najlepiej uczę się w cichym pokoju”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Dodano $date';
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
    return 'PARAMETRY SNU — SPOSÓB OBLICZANIA\n\n1) Czas w łóżku (TIB)\n   = Godzina pobudki − Godzina położenia się\n   = $wakeTime − $bedTime\n   = $tibMinutes min  ($tibHours godz.)\n\n2) Całkowity czas snu (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  ($tstHours godz.)\n\n3) Efektywność snu (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nDefinicje\n  SOL  = Latencja snu (czas zasypiania)\n  WASO = Czuwanie po zaśnięciu (czas czuwania w nocy)\n\nŹródło: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — spróbuj na początku dnia';

  @override
  String get routinesSuggestMindRationale =>
      'Spróbuj znaleźć spokojną porę pasującą do Twojego poranka.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — godzinę przed snem';

  @override
  String get routinesSuggestSleepRationale =>
      'Wybierz dogodną, stałą porę przed snem.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — późne popołudnie';

  @override
  String get routinesSuggestMovementRationale =>
      'Wypróbuj tę porę i dostosuj ją do swojego planu dnia.';

  @override
  String get routinesSuggestNutritionHeadline => '08:00 — połącz ze śniadaniem';

  @override
  String get routinesSuggestNutritionRationale =>
      'Niech śniadanie przypomina Ci o Twojej rutynie.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — poranny blok skupienia';

  @override
  String get routinesSuggestFocusRationale =>
      'Zarezerwuj blok skupienia pasujący do Twojego dnia.';

  @override
  String get rutinStringsRoutinesTitle => 'Moje rutyny';

  @override
  String get rutinStringsRoutineScreenTitle => 'Rutyna';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Dziś';

  @override
  String get rutinStringsRoutinesTodayCaption => 'ukończonych rutyn';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'Brak rutyn na dziś';

  @override
  String get rutinStringsRoutineDoneToday => 'Zrobione dziś';

  @override
  String get rutinStringsRoutineWaitingToday => 'Czeka dziś';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'ostatnie 7 dni $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Ukończ dziś';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'Ukończ dziś: $name';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Ukończono';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Spostrzeżenia o rutynach';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Brak rutyn';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Nie masz zapisanych rutyn. Pojawią się tutaj, gdy je utworzysz.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'rutyn';

  @override
  String get rutinStringsInsightsTitle => 'Spostrzeżenia o rutynach';

  @override
  String get rutinStringsInsightsConsistency => 'Regularność';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'ostatnie 30 dni, średnia na rutynę';

  @override
  String get rutinStringsInsightsStatActive => 'Aktywne rutyny';

  @override
  String get rutinStringsInsightsStatLast30 => 'Ostatnie 30 dni';

  @override
  String get rutinStringsInsightsStatTotal => 'Razem';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Najczęściej ukończona rutyna w ostatnich 30 dniach: $name (liczba dni: $_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'Twój najlepszy dzień tygodnia: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Według obszaru';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Ukończenia: $_temp0 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Dane zdrowotne';

  @override
  String get rutinStringsRoutineStreakCaption => 'seria (dni)';

  @override
  String get rutinStringsRoutineLongest => 'Najdłuższa';

  @override
  String get rutinStringsRoutineStrength => 'Siła nawyku';

  @override
  String get rutinStringsRoutineLast30 => 'Ostatnie 30 dni';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n d.';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'Wykorzystano dzień wyrozumiałości; seria trwa dalej.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Dziś';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Szczegóły';

  @override
  String get rutinStringsRoutineKvArea => 'Obszar';

  @override
  String get rutinStringsRoutineKvFrequency => 'Częstotliwość';

  @override
  String get rutinStringsRoutineKvStreakType => 'Rodzaj serii';

  @override
  String get rutinStringsRoutineKvCritical => 'Ważna';

  @override
  String get rutinStringsRoutineKvReminder => 'Przypomnienie';

  @override
  String get rutinStringsRoutineKvTracking => 'Śledzenie';

  @override
  String get rutinStringsRoutineKvIdentity => 'Zdanie o tożsamości';

  @override
  String get rutinStringsRoutineKvTemplate => 'Źródło szablonu';

  @override
  String get rutinStringsRoutineYes => 'Tak';

  @override
  String get rutinStringsHeatmapTitle => 'Ostatnie 12 tygodni';

  @override
  String get rutinStringsHeatmapLegendDone => 'Zrobione';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Pominięte';

  @override
  String get rutinStringsHeatmapLegendNone => 'Brak wpisu';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done',
      many: '$done',
      few: '$done',
      one: '$done',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      many: '$skipped',
      few: '$skipped',
      one: '$skipped',
    );
    return 'W ostatnich 12 tygodniach — dni zrobione: $_temp0, pominięte: $_temp1.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'zrobione';

  @override
  String get rutinStringsHeatmapStateSkipped => 'pominięte';

  @override
  String get rutinStringsHeatmapStateNone => 'brak wpisu';

  @override
  String get rutinStringsWeeklyTitle => 'Ukończenia w tygodniach';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Dni zrobione w tygodniu: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best',
      many: '$best',
      few: '$best',
      one: '$best',
    );
    return 'Dni zrobione w 12 tygodniach: $_temp0. Dni w najlepszym tygodniu: $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'Brak ukończonych dni w tym okresie.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notatki';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Niedziela 20:00 — przegląd tygodnia';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Raz w tygodniu zarezerwuj czas na przegląd finansów.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Wypróbuj 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Wybierz stałą porę pasującą do Twojego dnia.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Rozważ cotygodniowy przegląd';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Wypróbuj plan tygodniowy i dostosuj go w razie potrzeby.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — poranny czas na skupienie';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Wybierz porę nauki pasującą do Twojego harmonogramu.';

  @override
  String get financeMerchantLabel => 'Sprzedawca';

  @override
  String get lifeJournalTemplatesSub => 'Wdzięczność, stoicyzm, poranne strony';

  @override
  String get brainInsightsRecordedData => 'ZAPISANE DANE';

  @override
  String get nightThemeSystem => 'Systemowy';

  @override
  String get nightThemeLight => 'Jasny';

  @override
  String get nightThemeDark => 'Ciemny';

  @override
  String get nightThemeHelp =>
      'Tryb systemowy korzysta z ustawień wyglądu urządzenia.';

  @override
  String get ageGateTitle => 'Zanim zaczniemy';

  @override
  String get ageGateIntro =>
      'Podaj rok i miesiąc urodzenia. Zachowujemy tylko wynik tego sprawdzenia, nigdy daty urodzenia.';

  @override
  String get ageGateYearLabel => 'Rok urodzenia';

  @override
  String get ageGateMonthLabel => 'Miesiąc urodzenia';

  @override
  String get ageGateContinue => 'Dalej';

  @override
  String get ageGateLockedTitle => 'LifeOS nie jest dla Ciebie dostępny';

  @override
  String get ageGateLockedBody =>
      'Dziękujemy za szczerość. LifeOS jest stworzony dla dorosłych, więc nie możemy otworzyć dla Ciebie aplikacji. Nic na tym urządzeniu nie zostało usunięte, a dane możesz wyeksportować w dowolnej chwili.';

  @override
  String get ageGateExportData => 'Eksportuj moje dane';

  @override
  String get health => 'Zdrowie';

  @override
  String get finance => 'Finanse';

  @override
  String get education => 'Edukacja';

  @override
  String get life => 'Życie';

  @override
  String get profile => 'Profil';

  @override
  String get steps => 'Kroki';

  @override
  String get sleep => 'Sen';

  @override
  String get heartRate => 'Tętno';

  @override
  String get weight => 'Masa ciała';

  @override
  String get budget => 'Budżet';

  @override
  String get goals => 'Cele';

  @override
  String get journal => 'Dziennik';

  @override
  String get vehicle => 'Pojazd';

  @override
  String get today => 'Dzisiaj';

  @override
  String get save => 'Zapisz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get edit => 'Edytuj';

  @override
  String get add => 'Dodaj';

  @override
  String get search => 'Szukaj';

  @override
  String get loading => 'Wczytywanie…';

  @override
  String get error => 'Błąd';

  @override
  String get success => 'Powodzenie';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get version => 'Wersja';

  @override
  String get calories => 'Kalorie';

  @override
  String get protein => 'Białko';

  @override
  String get carbs => 'Węglowodany';

  @override
  String get fat => 'Tłuszcz';

  @override
  String get fiber => 'Błonnik';

  @override
  String get water => 'Woda';

  @override
  String get medicalDisclaimerTitle => 'Zastrzeżenie medyczne';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS to narzędzie pomagające śledzić osobiste parametry zdrowotne. Nie służy do diagnozowania, leczenia ani udzielania porad medycznych. Dane i spostrzeżenia w aplikacji nie zastępują wykwalifikowanego specjalisty medycznego.\n\nNie podejmuj decyzji zdrowotnych wyłącznie na podstawie danych LifeOS. Przed zmianą leków lub leczenia albo rozpoczęciem nowego planu postępowania skonsultuj się z uprawnionym specjalistą medycznym.\n\nW nagłym przypadku natychmiast zadzwoń pod lokalny numer alarmowy.\n\nKorzystając z LifeOS, akceptujesz to zastrzeżenie.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'Potwierdzam przeczytanie i akceptuję to zastrzeżenie';

  @override
  String get medicalDisclaimerAcceptButton => 'Kontynuuj';

  @override
  String get medicalDisclaimerCloseButton => 'Zamknij';

  @override
  String get close => 'Zamknij';

  @override
  String get restorePurchases => 'Przywróć';

  @override
  String get restoreCompleted =>
      'Zlecono przywrócenie zakupów. Dostęp pojawi się po weryfikacji zakupu. Jeśli nic się nie zmieni, sprawdź konto używane w sklepie.';

  @override
  String get subscriptionActivated => 'Twoja subskrypcja jest już aktywna.';

  @override
  String get addVehicle => 'Dodaj pojazd';

  @override
  String get invalidNumber => 'Wpisz prawidłową liczbę';

  @override
  String get biologicalAge => 'Wiek biologiczny';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => 'Powiązania między obszarami.';

  @override
  String get appFailureDetailsLabel => 'Szczegóły';

  @override
  String get brainAskSectionLabel => 'ZAPYTAJ BRAIN';

  @override
  String get brainAskHelper =>
      'Zadaj pytanie o własne dane — np. „co robię w dni, gdy śpię najlepiej?”';

  @override
  String get brainAskThinking => 'Brain myśli…';

  @override
  String get brainAskButton => 'Zapytaj Brain';

  @override
  String get brainDisclaimerShort =>
      'Sugestie mają wyłącznie charakter informacyjny; nie są diagnozą ani poradą inwestycyjną.';

  @override
  String get brainInsightsEmpty =>
      'Nie ma jeszcze wzorców. Analiza wymaga danych z co najmniej 14 wspólnych dni, np. nastroju i snu z tych samych dni. Wykrycie wzorca nie jest gwarantowane nawet przy wystarczającej ilości danych.';

  @override
  String get brainInsightsEmptyCta => 'Zacznij od szablonu';

  @override
  String get brainInsightActionCta => 'Zamień to w rutynę';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong',
      many: '$strong',
      few: '$strong',
      one: '$strong',
    );
    return 'Znalezione powiązania: $_temp0, w tym silne sygnały: $_temp1. Któremu chcesz się przyjrzeć?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Wszystkie · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Silne · $count';
  }

  @override
  String get brainNoStrongInFilter => 'W tym filtrze nie ma silnych wzorców.';

  @override
  String get brainCorrelationFootnote =>
      'Wzorce to korelacje. Siła ≥ 0,85: silna · 0,60–0,85: możliwa · co najmniej 14 wspólnych dni. Nie wskazują przyczynowości — to sygnały zmieniające się razem.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'Gdy „$a” rośnie, „$b” też zwykle rośnie.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'Gdy „$a” rośnie, „$b” zwykle spada.';
  }

  @override
  String get brainVerdictStrong => 'Silne';

  @override
  String get brainVerdictCandidate => 'Możliwe';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wspólnych dni',
      many: '$n wspólnych dni',
      few: '$n wspólnych dni',
      one: '$n wspólnego dnia',
    );
    return 'Pomiar z $_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Okres: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Korelacja, nie przyczynowość — sygnał wart obserwacji, a nie diagnoza.';

  @override
  String get brainInsightConfHigh => 'Wysoka pewność';

  @override
  String get brainInsightConfMedium => 'Średnia pewność';

  @override
  String get brainInsightConfLow => 'Niska pewność';

  @override
  String get brainInsightConfUncertain => 'Niepewne';

  @override
  String get periodSummaryTitle => 'Podsumowanie okresu';

  @override
  String get periodSummaryComputedNote =>
      'Obliczone na tym urządzeniu na podstawie Twoich wpisów.';

  @override
  String get periodSummaryWeek => 'Ten tydzień';

  @override
  String get periodSummaryMonth => 'Ten miesiąc';

  @override
  String get periodSummaryWeekSoFar =>
      'Ten tydzień do tej pory, w porównaniu z tą samą częścią zeszłego tygodnia.';

  @override
  String get periodSummaryMonthSoFar =>
      'Ten miesiąc do tej pory, w porównaniu z tą samą częścią zeszłego miesiąca.';

  @override
  String get periodSummaryEmpty => 'Brak wpisów w tym obszarze za ten okres.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'w ciągu $count dnia',
      many: 'w ciągu $count dni',
      few: 'w ciągu $count dni',
      one: 'w ciągu $count dnia',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Średnia $mean (najniższa $min, najwyższa $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Jedna wartość: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count wpisu oznaczonego jako niezrealizowane, policzonego jako 0',
      many:
          '$count wpisów oznaczonych jako niezrealizowane, policzonych jako 0',
      few: '$count wpisy oznaczone jako niezrealizowane, policzone jako 0',
      one: '$count wpis oznaczony jako niezrealizowany, policzony jako 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'Brak wpisów w tym okresie';

  @override
  String periodSummaryPrevious(String records) {
    return 'Poprzedni okres: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Brak wpisów w poprzednim okresie, więc nie ma porównania.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Zmiana średniej: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Średnia bez zmian';

  @override
  String get periodSummaryMeanTooLittle =>
      'Za mało wartości, by porównać średnie.';

  @override
  String get periodSummaryMeanNotComparable =>
      'Nie udało się porównać średnich.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return 'Źródła: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kolejnego wpisu nie jest wymienione',
      many: '$count kolejnych wpisów nie jest wymienionych',
      few: '$count kolejne wpisy nie są wymienione',
      one: '$count kolejny wpis nie jest wymieniony',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'nie wydarzyło się';

  @override
  String get periodSummaryHiddenNote =>
      'Obszary, których kategoria jest wyłączona w ustawieniach pamięci, nie są tu pokazywane.';

  @override
  String get periodSummaryNearZero => 'prawie 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia',
      many: '$n dni',
      few: '$n dni',
      one: '$n dzień',
    );
    return '$_temp0 danych';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Za mało danych (liczba dni: $_temp0) — nie twierdzimy, że istnieje związek';
  }

  @override
  String get brainInsightConfNotCausationShort => 'Związek, nie przyczyna';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'Po dniu z wyższym „$a” „$b” następnego dnia bywa zwykle wyższe.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'Po dniu z wyższym „$a” „$b” następnego dnia bywa zwykle niższe.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return '95% przedział dla r: od $low do $high.';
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
    return 'Dni z wyższym „$a” (n=$highDays): średnio „$b” $highMean · dni z niższym (n=$lowDays): $lowMean.';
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
    return 'Po dniach z wyższym „$a” (n=$highDays): „$b” następnego dnia średnio $highMean · po dniach z niższym (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'Po dniu z wyższym „$a” „$b” $_temp0 później bywa zwykle wyższe.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'Po dniu z wyższym „$a” „$b” $_temp0 później bywa zwykle niższe.';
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'Po dniach z wyższym „$a” (n=$highDays): „$b” $_temp0 później średnio $highMean · po dniach z niższym (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '„$a” × „$b”: za mało wspólnych dni — potrzeba jeszcze: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS jest zablokowany';

  @override
  String get appLockSubtitle => 'Odblokuj, aby kontynuować.';

  @override
  String get appLockUnlock => 'Odblokuj';

  @override
  String get appLockReason => 'Odblokuj LifeOS, aby zobaczyć swoje dane';

  @override
  String get appLockUnavailable =>
      'Skonfiguruj Face ID, Touch ID, odcisk palca lub kod urządzenia, aby używać blokady aplikacji.';

  @override
  String get appLockSettingTitle => 'Blokada aplikacji';

  @override
  String get appLockSettingSub =>
      'Pytaj o Face ID, odcisk palca lub kod urządzenia przy otwieraniu LifeOS.';

  @override
  String get brainStreakForgivenessNote =>
      'Pominięcie jednego dnia nie przekreśla nawyku — badania pokazują, że pojedyncza przerwa nie cofa postępów. Wróć do miejsca, w którym przerwano.';

  @override
  String get reengageChannelName => 'Łagodne przypomnienia';

  @override
  String get reengageChannelDesc =>
      'Sporadyczne, życzliwe zaproszenie do sprawdzenia, czego nauczył się Twój cyfrowy bliźniak — bez ponaglania.';

  @override
  String get earlyWindowTitle => 'Drugi tydzień — najtrudniejszy zakręt';

  @override
  String get earlyWindowBody =>
      'Wykształcenie nawyku zajmuje średnio około 66 dni, a w tygodniach 2–3 wiele osób traci rytm. Jeden pominięty dzień niczego nie przekreśla — wystarczą małe kroki.';

  @override
  String get reengageTitle => 'Spokojny tydzień — to w porządku';

  @override
  String get reengageBody =>
      'Dwie minuty wystarczą, aby zobaczyć, czego nauczył się o Tobie Twój cyfrowy bliźniak. Nie musisz nic zapisywać.';

  @override
  String get routinesTodayCompleteAction => 'Ukończ';

  @override
  String get routinesSkipToday => 'Świadomie pomiń dzisiaj';

  @override
  String get routinesSkipTodaySub =>
      'Nie obniża serii ani siły nawyku — to wybór, nie przeoczenie.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return 'Dzisiaj pominięto $name — Twoja seria jest bezpieczna.';
  }

  @override
  String get todayFreshStartKicker => 'NOWY POCZĄTEK';

  @override
  String get todayFreshStartWeek =>
      'Nowy tydzień — dobry moment na mały początek.';

  @override
  String get todayFreshStartMonth =>
      'Nowy miesiąc — dobry moment na mały początek.';

  @override
  String get todayFreshStartCta => 'Przeglądaj programy';

  @override
  String get todayFreshStartDismiss => 'Nie dzisiaj';

  @override
  String get routinesStrengthLabel => 'SIŁA NAWYKU';

  @override
  String get routinesStrengthHint =>
      'Ostatnie dni mają większą wagę — pominięcie ją osłabia, ale nigdy nie zeruje.';

  @override
  String get settingsRowYourDataTitle => 'O Twoich danych';

  @override
  String get settingsRowYourDataSub =>
      'Gdzie są przechowywane, co widzi AI i co się synchronizuje';

  @override
  String get yourDataTitle => 'Twoje dane';

  @override
  String get yourDataHero => 'Zapisy lokalne. Ręczne wpisy działają offline.';

  @override
  String get yourDataWhereTitle => 'GDZIE SĄ PRZECHOWYWANE';

  @override
  String get yourDataWhereBody =>
      'LifeOS przechowuje zapisy na tym urządzeniu. Jeśli włączysz synchronizację w chmurze, obsługiwane zapisy pomiarów trafią również na Twoje konto. Ochrona danych zależy od platformy i rodzaju pamięci.';

  @override
  String get yourDataAiTitle => 'CO WIDZI AI';

  @override
  String get yourDataAiBody =>
      'AI online otrzymuje wyłącznie tekst pokazany do osobnego zatwierdzenia przy każdym żądaniu, a w razie potrzeby także lokalną datę odniesienia. Ekran zatwierdzenia podaje dostawcę i model. Zapisana historia, zdjęcia i dźwięk nie są dołączane automatycznie. Ręczne zapisywanie działa offline bez AI.';

  @override
  String get yourDataSyncTitle => 'CO SIĘ SYNCHRONIZUJE — TYLKO PO WŁĄCZENIU';

  @override
  String get yourDataSyncBody =>
      'Synchronizacja w chmurze jest wyłączona, dopóki nie włączysz jej dla zalogowanego konta. Obejmuje obsługiwane pomiary i wpisy; nie jest pełną kopią zapasową wszystkich obszarów. Przed włączeniem synchronizacji lub zewnętrznych źródeł danych przeczytaj szczegóły dotyczące prywatności.';

  @override
  String get yourDataProofTitle => 'SPRAWDŹ SAMODZIELNIE';

  @override
  String get yourDataProofBody =>
      'Ręczne zapisy i dostępne lokalne spostrzeżenia działają offline. Opcjonalne AI online wymaga połączenia, dostępnej usługi oraz zatwierdzenia dokładnego tekstu każdego żądania. Synchronizacja w chmurze to osobny wybór; ręczne wpisy pozostają dostępne, gdy AI nie działa.';

  @override
  String get yourDataYoursTitle => 'MOŻESZ JE ZABRAĆ ZE SOBĄ';

  @override
  String get yourDataBackupCta => 'Utwórz kopię zapasową danych';

  @override
  String get yourDataPolicyCta => 'Polityka prywatności';

  @override
  String get todayCaptureHint => 'Wpisz: „kawa 45, woda 500, sen 8 godzin”';

  @override
  String get todayCaptureVoiceStart => 'Opowiedz swój dzień';

  @override
  String get todayCaptureVoiceStop => 'Zatrzymaj i wstaw tekst';

  @override
  String get todayCaptureVoiceUnavailable =>
      'Wprowadzanie głosowe nie jest dostępne na tym urządzeniu lub w tym języku. Możesz pisać.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Zapisane wpisy: $_temp0';
  }

  @override
  String get captureSheetTitle => 'TAK TO ZROZUMIAŁEM';

  @override
  String get captureSheetUnknown => 'Nierozpoznane — nie zostanie zapisane';

  @override
  String get captureSheetUnknownLabel => 'Nie rozpoznano';

  @override
  String get captureSheetLowConfidence => 'Sprawdź to';

  @override
  String get captureSheetEdit => 'Popraw wartość';

  @override
  String get captureSheetEditInvalid =>
      'Ta wartość nie pasuje do tego typu wpisu.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Dodaj wpisy: $_temp0';
  }

  @override
  String get captureSheetCancel => 'Anuluj';

  @override
  String get captureTypeExpense => 'Wydatek';

  @override
  String get captureTypeIncome => 'Przychód';

  @override
  String get captureTypeWater => 'Woda';

  @override
  String get captureTypeSleep => 'Sen';

  @override
  String get captureTypeCaffeine => 'Kofeina';

  @override
  String get captureTypeWorkout => 'Ćwiczenia';

  @override
  String get captureTypeSteps => 'Kroki';

  @override
  String get captureTypeMood => 'Nastrój';

  @override
  String get captureTypeBill => 'Rachunek';

  @override
  String get captureTypeAppointment => 'Wizyta';

  @override
  String get captureTypeWarranty => 'Gwarancja';

  @override
  String get captureTypeReceipt => 'Paragon';

  @override
  String get captureSheetDateNeeded => 'potrzebna data';

  @override
  String get captureTwinTitle => 'To wygląda na duplikat';

  @override
  String get captureTwinBody =>
      'Zapisano już coś bardzo podobnego. Dodać mimo to?';

  @override
  String get captureTwinAdd => 'Dodaj mimo to';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count już zapisano — pominięto';
  }

  @override
  String get financeDueTitle => 'NADSZEDŁ TERMIN';

  @override
  String get financeDueConfirm => 'Zapisz';

  @override
  String get financeDueSkip => 'Pomiń';

  @override
  String financeDueLoggedSnack(Object title) {
    return 'Zapisano $title';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / rok';
  }

  @override
  String get financeSubsDueBadge => 'Termin teraz';

  @override
  String get financeSubKindSubscription => 'Subskrypcja';

  @override
  String get financeSubKindBill => 'Rachunek';

  @override
  String get financeSubKindRent => 'Czynsz';

  @override
  String get financeSubKindSalary => 'Wynagrodzenie';

  @override
  String get financeSubsFieldNextCharge =>
      'Następny termin płatności (opcjonalnie)';

  @override
  String get financeBudgetMethodFlat => 'Dowolny';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Budżet od zera';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Nieprzydzielone: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Przydzielono za dużo: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Każda jednostka ma swoje zadanie.';

  @override
  String get financeBudgetNoIncomeNote =>
      'W tym miesiącu nie zapisano przychodów — nie można wyznaczyć celów i nie wymyślamy ich.';

  @override
  String get financeBudgetApply503020 => 'Oblicz z rzeczywistych przychodów';

  @override
  String get financeBudget503020Applied =>
      'Ustawiono 3 koperty na podstawie rzeczywistych przychodów z tego miesiąca';

  @override
  String get financeBudgetCatNeeds => 'Potrzeby';

  @override
  String get financeBudgetCatWants => 'Zachcianki';

  @override
  String get financeBudgetCatSavings => 'Oszczędności';

  @override
  String get financeReflectTitle => 'PODSUMOWANIE TYGODNIA';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'W tym tygodniu wydatki wyniosły $amount — najwięcej w kategorii $category.';
  }

  @override
  String get financeReflectQuestion =>
      'Które wydatki wydawały się właściwe, a które były nawykiem? Bez oceniania — po prostu zauważ.';

  @override
  String get financeReflectCta => 'Zapisz myśl';

  @override
  String get financeReflectJournalTitle => 'Tygodniowa refleksja o finansach';

  @override
  String get financeReflectSaved => 'Zapisano w dzienniku';

  @override
  String get financeDueNotifTitle => 'Nadszedł termin pozycji cyklicznej';

  @override
  String get financeDueNotifBody =>
      'Potwierdź lub pomiń na ekranie Finansów — nic nie zostanie zapisane bez Ciebie.';

  @override
  String get financeReflectNotifTitle => '2 minuty refleksji o finansach';

  @override
  String get financeReflectNotifBody =>
      'Tydzień dobiega końca — spójrz, na co przeznaczono pieniądze.';

  @override
  String get brainInsightHideWrong => 'Niepoprawne · ukryj';

  @override
  String get brainMiniChartInsufficient => 'Za mało danych';

  @override
  String get brainAskFieldHint => 'Zadaj pytanie Brain…';

  @override
  String get brainAnswerNeedsModel =>
      'AI jest niedostępne. Zapisane dane i lokalne wzorce pozostają dostępne.';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Na podstawie komórek wiedzy: $_temp0 — wyłącznie Twoje dane.';
  }

  @override
  String get brainSettingsTopBar => 'Ustawienia Brain';

  @override
  String get brainSettingsSubtitle =>
      'Zarządzaj dostępnością Brain, pamięcią lokalną i opcjami prywatności.';

  @override
  String get brainSettingsPrivacySection => '🔒 PRYWATNOŚĆ';

  @override
  String get brainSettingsPreparing => 'Przygotowywanie…';

  @override
  String get brainSettingsCycleSection => '🩸 ŚLEDZENIE MIESIĄCZKI / CYKLU';

  @override
  String get brainSettingsCycleDesc =>
      'Dane pozostają wyłącznie na urządzeniu. Po włączeniu karta cyklu pojawi się na ekranie Dzisiaj, a informacje o fazie dołączą do spostrzeżeń obok nastroju i snu.';

  @override
  String get brainSettingsOpenCycleTracking => 'Włącz śledzenie cyklu';

  @override
  String get brainSettingsCycleCardOpened =>
      'Karta cyklu jest włączona na ekranie Dzisiaj.';

  @override
  String get brainSettingsStatsSection => '📊 STATYSTYKI BRAIN';

  @override
  String get brainSettingsReportDesc =>
      'Widzisz błędną lub niestosowną odpowiedź AI? Oznacz ją — zgłoszenie pozostanie prywatne na tym urządzeniu.';

  @override
  String get aiReportTitle => 'Zgłoś odpowiedź AI';

  @override
  String get aiReportSubtitle =>
      'Oznacz niedokładną lub niestosowną odpowiedź AI. Zgłoszenie zostaje na tym urządzeniu; możesz też samodzielnie wysłać je e-mailem do pomocy.';

  @override
  String get aiReportReasonInaccurate => 'Niepoprawna';

  @override
  String get aiReportReasonInappropriate => 'Niestosowna';

  @override
  String get aiReportReasonUnhelpful => 'Nieprzydatna';

  @override
  String get aiReportReasonOther => 'Inny powód';

  @override
  String get aiReportNoteHint => 'Dodaj szczegóły (opcjonalnie)';

  @override
  String get aiReportSubmit => 'Zapisz zgłoszenie';

  @override
  String get aiReportSaved =>
      'Dziękujemy — zgłoszenie zapisano na tym urządzeniu.';

  @override
  String get brainSettingsResetSection => '🗑 RESETOWANIE BRAIN';

  @override
  String get brainSettingsResetDesc =>
      'Trwale usuwa wszystkie komórki wiedzy w Brain. Tej operacji nie można cofnąć — zachowaj ostrożność.';

  @override
  String get brainSettingsResetting => 'Resetowanie…';

  @override
  String get brainSettingsResetButton => 'Zresetuj Brain';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Brain pozostaje na tym urządzeniu; AI online otrzymuje tylko tekst zatwierdzony przez Ciebie przy każdym żądaniu. Sugestie mają charakter informacyjny; nie są poradami medycznymi ani inwestycyjnymi.';

  @override
  String get brainSettingsDisclaimer =>
      'Sugestie Brain korzystają z informacji dostępnych w aplikacji. Mają wyłącznie charakter informacyjny; nie są diagnozą ani poradą inwestycyjną.';

  @override
  String get brainSettingsPrivacyCard =>
      'Zapisy Brain są przechowywane na tym urządzeniu. Tutaj pokazujemy stan pamięci, w tym ostrzeżenie, jeśli zapisy są tymczasowe. Opcjonalne AI online wysyła tylko tekst zatwierdzony osobno dla każdego żądania; synchronizacja w chmurze i zewnętrzne źródła danych są osobnymi wyborami.';

  @override
  String get brainStorageFallbackWarning =>
      'Nie udało się otworzyć zaszyfrowanej bazy Brain na tym urządzeniu, więc Brain działa w pamięci tymczasowej: dane zapisane w tej sesji NIE są utrwalane i zostaną utracone po zamknięciu aplikacji. Ponowne uruchomienie aplikacji zwykle rozwiązuje problem.';

  @override
  String get brainSettingsModelLabel => 'Model';

  @override
  String get brainSettingsTierLabel => 'Poziom';

  @override
  String get brainSettingsStatusLabel => 'Stan';

  @override
  String get brainSettingsStatusLoaded => 'Załadowany';

  @override
  String get brainSettingsCapabilitiesLabel => 'Możliwości';

  @override
  String get brainTierBasic => 'Podstawowy (tylko tekst)';

  @override
  String get brainTierStandard => 'Standardowy (tekst + RAG)';

  @override
  String get brainTierFull => 'Pełny (multimodalny)';

  @override
  String get brainTierNone => 'Brak';

  @override
  String get brainCapabilityGenerate => 'Generowanie tekstu';

  @override
  String get brainCapabilityEmbed => 'Wyszukiwanie semantyczne';

  @override
  String get brainCapabilityFunctionCall =>
      'Wyodrębnianie danych strukturalnych';

  @override
  String get brainCapabilityTranscribe => 'Zamiana mowy na tekst';

  @override
  String get brainCapabilityVision => 'Rozumienie obrazów';

  @override
  String get brainSettingsCellCountEmpty =>
      'Brain nie ma jeszcze komórek wiedzy. Dodaj dane w „Konfiguracji Brain” lub przetwórz dzień w „Z-Report”.';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba komórek wiedzy w Brain: $_temp0.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Nie udało się załadować modelu. Sprawdź dostępną pamięć urządzenia. Nowe pobrania wymagają połączenia sieciowego, zgody na pobranie i zweryfikowanych danych uwierzytelniających Hugging Face. Możesz spróbować ponownie.';

  @override
  String get brainSettingsResetDone => 'Brain został zresetowany.';

  @override
  String get brainSettingsResetDialogBody =>
      'WSZYSTKIE komórki wiedzy w Brain (profil zdrowia, cele, przetworzone dni, wyodrębnione wzorce) zostaną trwale usunięte.';

  @override
  String get brainSettingsResetIrreversible => 'Tej operacji nie można cofnąć.';

  @override
  String get brainSettingsCancel => 'Anuluj';

  @override
  String get brainSetupTopBar => 'Konfiguracja Brain';

  @override
  String get brainSetupTitle => 'Zasil Brain informacjami';

  @override
  String get brainSetupSubtitle =>
      'Podane informacje pozostają NA TWOIM URZĄDZENIU i tworzą Twój osobisty Brain. Nie są automatycznie dołączane do żądań AI online — opcjonalne AI wysyła tylko tekst, który za każdym razem zatwierdzisz. Możesz podać tyle, ile chcesz, wszystko jest opcjonalne.';

  @override
  String get privacyHook3 =>
      'Opcjonalne AI online wymaga połączenia i zatwierdzenia dokładnego tekstu dla każdego żądania. Zatwierdzenie wskazuje dostawcę i model. Ręczne wpisy działają bez AI.';

  @override
  String get brainSetupHealthSection => '🩺 PROFIL ZDROWIA';

  @override
  String get brainSetupHealthDesc =>
      'Aby Brain formułował bezpieczne sugestie — dodane informacje nie są diagnozą, tylko kontekstem.';

  @override
  String get brainSetupDiseasesLabel => 'Choroby';

  @override
  String get brainSetupDiseasesHint => 'Np. cukrzyca typu 2';

  @override
  String get brainSetupAllergiesLabel => 'Alergie';

  @override
  String get brainSetupAllergiesHint => 'Np. orzeszki ziemne, pyłki';

  @override
  String get brainSetupMedicationsLabel => 'Leki';

  @override
  String get brainSetupMedicationsHint => 'Np. metformina';

  @override
  String get brainSetupSupplementsLabel => 'Suplementy';

  @override
  String get brainSetupSupplementsHint => 'Np. witamina D, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 JA TERAZ';

  @override
  String get brainSetupCurrentSelfHint => 'Jak opiszesz siebie w tej chwili?';

  @override
  String get brainSetupDreamSelfSection => '✨ JA W PRZYSZŁOŚCI';

  @override
  String get brainSetupDreamSelfHint => 'Kim chcesz się stać?';

  @override
  String get brainSetupGoalsSection => '🎯 CELE';

  @override
  String get brainSetupGoalsDesc => 'Mogą być konkretne lub ogólne.';

  @override
  String get brainSetupGoalsLabel => 'Twoje cele';

  @override
  String get brainSetupGoalsHint =>
      'Przebiec maraton / Mniej czasu przed ekranem…';

  @override
  String get brainSetupSeeding => 'Tworzenie Brain…';

  @override
  String get brainSetupBuildButton => 'Utwórz mój Brain';

  @override
  String get brainSetupSkipButton => 'Na razie pomiń';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Dodaj co najmniej jedną informację, aby utworzyć Brain (chorobę, cel lub opis „ja teraz”).';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Brain został utworzony. Dodane informacje: $_temp0.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Brain został utworzony na podstawie informacji w liczbie $_temp0. Może teraz odczytywać Twoje dni wyłącznie na podstawie Twoich danych.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Nie znaleziono informacji do dodania do Brain. Jeśli chcesz, uzupełnij pola i spróbuj ponownie.';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · UTWORZONY';

  @override
  String get brainSetupDisclaimer =>
      'Podane informacje pozostają na urządzeniu. Sugestie mają wyłącznie charakter informacyjny; nie są diagnozą ani poradą inwestycyjną.';

  @override
  String get brainSetupAddButton => 'Dodaj';

  @override
  String get brainZReportMicFailed =>
      'Nie udało się uruchomić mikrofonu — nagrywanie nie rozpoczęło się i niczego nie zarejestrowano. Sprawdź uprawnienie do mikrofonu lub opisz swój dzień poniżej.';

  @override
  String get brainZReportMicDenied =>
      'Odmówiono dostępu do mikrofonu, więc nagrywanie nie ruszyło. Aby zezwolić, otwórz Ustawienia, wejdź w uprawnienia tej aplikacji i włącz mikrofon — albo po prostu wpisz swój dzień poniżej.';

  @override
  String get brainZReportMicOpenSettings => 'Otwórz ustawienia';

  @override
  String get brainZReportPhotoPrompt =>
      'Opisz jedzenie i napoje widoczne na zdjęciu, podając przybliżoną wielkość porcji. Odpowiedz jednym krótkim zdaniem. Jeśli nie masz pewności, powiedz to zamiast zgadywać.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Niektórych zdjęć nie udało się przeanalizować i zostały pominięte. Przed przetwarzaniem sprawdź tekst powyżej.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Zdjęcia nie zostały przeanalizowane: analiza zdjęć jest obecnie niedostępna. Nie dodano ich do dzisiejszego raportu.';

  @override
  String get brainZReportAbsentValue => 'nie wydarzyło się';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => 'Przetwórz swój dzień w Brain';

  @override
  String get brainZReportSubtitle =>
      'Wieczorem opisz swój dzień w kilku zdaniach — Brain uczy się wyłącznie z TWOICH danych, które pozostają na urządzeniu. Jeśli użyjesz AI online do ich przetworzenia, wysyłany jest tylko zatwierdzony przez Ciebie tekst.';

  @override
  String get brainZReportVoiceSection => '🎙 RAPORT GŁOSOWY';

  @override
  String get brainZReportVoiceDesc =>
      'Rozpocznij nagrywanie, opowiedz o dniu i zatrzymaj. Po transkrypcji możesz edytować tekst poniżej lub wpisać go samodzielnie.';

  @override
  String get brainZReportFoodSection => '🍽 ZDJĘCIE POSIŁKU';

  @override
  String get brainZReportFoodDesc =>
      'Fotografuj posiłki — gdy AI będzie gotowe, automatycznie przeanalizuje każde zdjęcie (rodzaj jedzenia + porcja).';

  @override
  String get brainZReportTakePhoto => 'Zrób zdjęcie';

  @override
  String get brainZReportPickGallery => 'Wybierz z galerii';

  @override
  String get brainZReportAutoAnalyzed =>
      'Automatyczna analiza, gdy AI będzie gotowe.';

  @override
  String get brainZReportProcessSection => '📝 PRZETWÓRZ DZIEŃ';

  @override
  String get brainZReportProcessing => 'Brain przetwarza dane…';

  @override
  String get brainZReportEmptyNote =>
      'Najpierw opisz swój dzień w kilku zdaniach lub dodaj zdjęcie posiłku.';

  @override
  String get brainZReportNoMetrics =>
      'Z tego raportu nie udało się jeszcze wyodrębnić mierzalnych danych.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba pomiarów przetworzonych w Brain: $_temp0. Twój dzień jest teraz częścią wzorców między obszarami.';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · PRZETWORZONO';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Te parametry czekają na potwierdzenie (możliwe podwójne zliczenie): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Co się dziś u Ciebie działo? Np. „2 litry wody, 8000 kroków, wieczorem 30 minut spaceru…”';

  @override
  String get brainZReportTranscribing => 'Transkrypcja…';

  @override
  String get brainZReportStopRecording => 'Zatrzymaj nagrywanie';

  @override
  String get brainZReportStartRecording => 'Rozpocznij nagrywanie';

  @override
  String get brainZReportRecordingPulse => 'Nagrywanie';

  @override
  String get brainZReportDisclaimer =>
      'Sugestie mają wyłącznie charakter informacyjny; nie są diagnozą ani poradą inwestycyjną.';

  @override
  String get brainCycleOptInQuestion => 'Chcesz śledzić miesiączkę / cykl?';

  @override
  String get brainCycleOptInPrivacy =>
      'Dane pozostają w całości na urządzeniu i nigdy go nie opuszczają. W każdej chwili możesz wyłączyć funkcję i usunąć wszystkie dane.';

  @override
  String get brainCycleOptInYes => 'Tak, skonfiguruj';

  @override
  String get brainCycleOptInNo => 'Nie';

  @override
  String get brainCycleOptInSkip => 'Na razie pomiń';

  @override
  String get brainCycleSetupTitle => 'KONFIGURACJA CYKLU';

  @override
  String get brainCycleAvgLength => 'Średnia długość cyklu';

  @override
  String get brainCycleLastPeriodStart => 'Początek ostatniej miesiączki';

  @override
  String get brainCycleRegularityLabel => 'Regularność';

  @override
  String get brainCycleStatusOptional => 'Stan (opcjonalnie)';

  @override
  String get brainCycleClear => 'Wyczyść';

  @override
  String get brainCycleSaving => 'Zapisywanie…';

  @override
  String get brainCycleSave => 'Zapisz';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dnia',
      many: '$value dni',
      few: '$value dni',
      one: '$value dzień',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'Zmień';

  @override
  String get brainCycleTodaysPhase => 'DZISIEJSZA FAZA';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Ostatnie badanie · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'wartości';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'norma $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Ta wartość';

  @override
  String get saglikDetayStringsConsultTag => 'Porozmawiaj z lekarzem';

  @override
  String get saglikDetayStringsRecoveryToday => 'Regeneracja · dziś';

  @override
  String get saglikDetayStringsFactors => 'Czynniki';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Regeneracja pojawi się tutaj, gdy będą dostępne dane o śnie, HRV lub tętnie.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'Brak wpisów o stresie.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analiza · najnowsza';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf dot. wydajności · $def dot. odżywiania i metabolizmu';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'spostrzeżeń';

  @override
  String get saglikDetayStringsSeverityAlert => 'Alarm';

  @override
  String get saglikDetayStringsSeverityWarning => 'Uwaga';

  @override
  String get saglikDetayStringsSeverityNudge => 'Sugestia';

  @override
  String get saglikDetayStringsSeverityInfo => 'Info';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Trening';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Odżywianie';

  @override
  String get saglikDetayStringsProgramMedsTab => 'Leki';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Rutyna';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Ten ekran pokazuje Twój zapisany program. Zmiana go przez czat będzie dostępna wkrótce.';

  @override
  String get saglikDetayStringsProgramActive => 'Aktywny';

  @override
  String get saglikDetayStringsProgramPaused => 'Wstrzymany';

  @override
  String get brainCycleEdit => 'Edytuj';

  @override
  String get brainCycleLengthRow => 'Długość cyklu';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba dni: $_temp0';
  }

  @override
  String get brainCycleStatusRow => 'Stan';

  @override
  String get brainCycleRegularityRegular => 'Regularny';

  @override
  String get brainCycleRegularityIrregular => 'Nieregularny';

  @override
  String get brainCycleStatusPregnancy => 'Ciąża';

  @override
  String get brainCycleStatusBreastfeeding => 'Karmienie piersią';

  @override
  String get brainCycleStatusBirthControl => 'Antykoncepcja';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopauza';

  @override
  String get brainCycleSyncAction => 'Aktualizuj z danych zdrowotnych';

  @override
  String get brainCycleSyncDialogTitle =>
      'Zaktualizować datę odniesienia cyklu?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Dane zdrowotne wskazują początek ostatniej miesiączki na $date. Zmienić datę odniesienia cyklu na ten dzień?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Aktualizuj';

  @override
  String get brainCycleSyncDialogCancel => 'Anuluj';

  @override
  String get brainCycleSyncNoData =>
      'W danych zdrowotnych nie znaleziono zapisu miesiączki.';

  @override
  String get brainCycleSyncDenied =>
      'Odmówiono uprawnienia. Aby synchronizować, włącz dostęp w ustawieniach Zdrowia.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Odczyt bezpośrednio z Apple Health / Health Connect. Nic nie opuszcza urządzenia.';

  @override
  String get brainMoodErrorRead =>
      'Nie udało się teraz odczytać. Twoje dane są bezpieczne na urządzeniu.';

  @override
  String get brainMoodRetry => 'Spróbuj ponownie';

  @override
  String get brainMoodTodayLabel => 'DZISIAJ';

  @override
  String get brainMoodEditLink => 'Edytuj';

  @override
  String get brainMoodRow => 'Twój nastrój';

  @override
  String get brainEnergyRow => 'Energia';

  @override
  String get brainMoodFormTitle => 'JAK SIĘ DZISIAJ CZUJESZ?';

  @override
  String get brainMoodLabel => 'Nastrój';

  @override
  String get brainMoodFactorsLabel => 'Czynniki wpływające';

  @override
  String get brainMoodFactorsHide => 'Ukryj';

  @override
  String get brainMoodFactorsAdd => 'Dodaj';

  @override
  String get brainMoodSaving => 'Zapisywanie…';

  @override
  String get brainMoodSave => 'Zapisz';

  @override
  String get brainMoodHistoryDisconnected =>
      'Nie udało się połączyć. Twoje dane są bezpieczne na urządzeniu.';

  @override
  String get brainMoodHistoryEmpty =>
      'Nie ma jeszcze wpisów nastroju. Dodaj pierwszy.';

  @override
  String get brainMoodHistoryLast30 => 'Ostatnie 30 dni';

  @override
  String get brainMoodHistorySubtitle =>
      'Twój nastrój dzień po dniu. Wyżej = lepiej.';

  @override
  String get brainMoodHistoryRecentEntries => 'OSTATNIE WPISY';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · energia $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Bieżąca seria';

  @override
  String get brainStreakLongest => 'Najdłuższa seria';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Zacznij ponownie — Twój rekord w dniach: $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => '1 dzień';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba dni: $_temp0';
  }

  @override
  String get brainStreakFreezeActive =>
      'Ochrona aktywna — Twoja seria jest zabezpieczona';

  @override
  String get brainStreakHeatmapEmpty =>
      'Nie ma jeszcze danych. Ukończ pierwszy dzień.';

  @override
  String get brainStreakLegendCompleted => 'Ukończono';

  @override
  String get brainStreakLegendSkipped => 'Pominięto';

  @override
  String get brainStreakLegendMissed => 'Przeoczono';

  @override
  String get brainStreakBadgeDay => 'Dni';

  @override
  String get brainDomainAddAction => '+ Dodaj';

  @override
  String get brainDomainTodayLabel => 'DZISIAJ';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Nie ma jeszcze dzisiejszego podsumowania. Uzupełnia się w ciągu dnia.';

  @override
  String get educationAreaTitle => 'Obszary · Edukacja';

  @override
  String get educationPillToday => 'Dzisiaj';

  @override
  String get educationPillCourses => 'Kursy';

  @override
  String get educationPillBooks => 'Książki';

  @override
  String get educationCoursesEmpty => 'Nie dodano jeszcze kursów.';

  @override
  String get educationBooksEmpty => 'Nie dodano jeszcze książek.';

  @override
  String get lifeDailySummaryTitle => 'Podsumowanie dnia';

  @override
  String get domainContentEmptyDefault =>
      'Nie ma jeszcze danych. Dodaj pierwszy wpis.';

  @override
  String get healthRoleCoach => 'TRENER';

  @override
  String get brainMetricWater => 'Woda';

  @override
  String get brainMetricSleep => 'Sen';

  @override
  String get brainMetricSteps => 'Kroki';

  @override
  String get brainMetricMood => 'Nastrój';

  @override
  String get brainMetricWorkout => 'Trening';

  @override
  String get brainMetricWeight => 'Masa ciała';

  @override
  String get brainMetricCaffeine => 'Kofeina';

  @override
  String get brainMetricScreenTime => 'Czas przed ekranem';

  @override
  String get brainMetricMeditation => 'Medytacja';

  @override
  String get brainMetricReading => 'Czytanie';

  @override
  String get brainMetricGratitude => 'Wdzięczność';

  @override
  String get brainMetricEnergy => 'Energia';

  @override
  String get brainMetricCyclePhase => 'Faza cyklu';

  @override
  String get brainMetricCalories => 'Kalorie';

  @override
  String get brainMetricAnxiety => 'Lęk';

  @override
  String get brainMetricHeight => 'Wzrost';

  @override
  String get brainMetricSpending => 'Wydatki';

  @override
  String get mcpApproveUnnamed =>
      'Niektóre wpisy nie są udostępniane: nie ma pewności, że pochodzą od Ciebie, albo aplikacja nie ma dla nich nazwy w Twoim języku.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Podsumowanie';

  @override
  String get educationAddTaskTemplateChip => 'Dodaj zadanie / szablon';

  @override
  String get educationHubSheetTitle => 'Edukacja · Dodaj zadanie / szablon';

  @override
  String get educationHubSheetSubtitle =>
      'Szybkie zadanie, gotowy szablon lub zaawansowane narzędzia.';

  @override
  String get educationSectionQuickAdd => 'SZYBKIE DODAWANIE';

  @override
  String get educationHubNewTaskTitle => 'Nowe zadanie';

  @override
  String get educationHubNewTaskSub => 'Dodaj kurs, książkę lub pracę';

  @override
  String get educationHubNewBookTitle => 'Nowa książka';

  @override
  String get educationHubNewBookSub => 'Dodaj do listy lektur';

  @override
  String get educationSectionStudyTemplates => 'SZABLONY NAUKI';

  @override
  String get educationHubPomodoroVariantsTitle => 'Warianty Pomodoro';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Klasyczne 25/5, 52/17, 90 min · 5 wariantów';

  @override
  String get educationHubStudyTechniquesTitle => 'Techniki nauki';

  @override
  String get educationHubStudyTechniquesSub =>
      'Powtórki rozłożone w czasie, aktywne przypominanie, Feynman';

  @override
  String get educationSectionAdvancedTools => 'ZAAWANSOWANE NARZĘDZIA';

  @override
  String get educationHubWeeklyPlanningTitle => 'Planowanie tygodnia';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Tygodniowe cele nauki według kursów';

  @override
  String get educationHubWeeklyReviewTitle => 'Podsumowanie tygodnia';

  @override
  String get educationHubWeeklyReviewSub =>
      'Porównaj zapisany czas nauki z planem tygodniowym';

  @override
  String get educationHubRoutineTemplatesTitle => 'Szablony rutyn';

  @override
  String get educationHubRoutineTemplatesSub => 'Poranne bloki nauki';

  @override
  String get educationHubHistoryTitle => 'Historia';

  @override
  String get educationHubHistorySub => 'Historia zapisanej nauki';

  @override
  String get educationHeroThisWeek => 'W TYM TYGODNIU';

  @override
  String get educationHeroStudyLabel => 'Nauka';

  @override
  String get educationPomodoroAppBar => 'Edukacja · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      one: '$minutes',
    );
    return 'Sesja $session · pozostało minut: $_temp0.';
  }

  @override
  String get educationPomodoroFocusMode => 'Tryb skupienia';

  @override
  String get educationPomodoroShortBreak => 'Krótka przerwa';

  @override
  String get educationPomodoroLongBreak => 'Długa przerwa';

  @override
  String get educationPomodoroPause => 'Wstrzymaj';

  @override
  String get educationPomodoroResume => 'Wznów';

  @override
  String get educationPomodoroBreak => 'Przerwa';

  @override
  String get educationPomodoroReset => 'Zresetuj';

  @override
  String get educationPomodoroTodaySessions => 'Dzisiejsze zapisy nauki';

  @override
  String get educationPomodoroTodayTotalFocus => 'Dzisiejszy czas nauki';

  @override
  String get educationHistoryAppBar => 'Edukacja · Historia';

  @override
  String get educationHistoryStudyHistory => 'HISTORIA NAUKI';

  @override
  String get educationHistorySubtitle => 'Regularność i ostatnie tygodnie.';

  @override
  String get educationHistoryEmpty =>
      'Nie zapisano jeszcze czasu nauki. Ukończone sesje Pomodoro i ręczne zapisy nauki utworzą tutaj historię.';

  @override
  String get educationHistoryRecentWeeks => 'OSTATNIE TYGODNIE';

  @override
  String get educationHistoryThisWeek => 'Ten tydzień';

  @override
  String get educationHistoryLastWeek => 'Poprzedni tydzień';

  @override
  String get educationHistoryTwoWeeksAgo => '2 tygodnie temu';

  @override
  String get educationHistoryThreeWeeksAgo => '3 tygodnie temu';

  @override
  String get educationHistoryConsistencyHeatmap => 'Mapa regularności';

  @override
  String get educationHistoryLast90Days => 'Ostatnie 90 dni';

  @override
  String get educationRoutineEditorAppBar => 'Edukacja · Edytuj harmonogram';

  @override
  String get educationRoutineEditorNoBlocks => 'Brak bloków na ten dzień';

  @override
  String get educationRoutineEditorAddBlock => 'Dodaj blok';

  @override
  String get educationRoutineEditorNewBlock => 'NOWY BLOK';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Dodaj blok nauki';

  @override
  String get educationRoutineEditorTitleHint => 'Tytuł (np. Poranna nauka)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Początek: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Koniec: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Przedmiot (opcjonalnie)';

  @override
  String get educationTaskDetailTitleFallback => 'Zadanie';

  @override
  String get educationTaskDetailNotFound => 'Nie znaleziono zadania.';

  @override
  String get educationTaskDetailNoEstimate => 'Brak oszacowania';

  @override
  String get educationTaskDetailCompleted => 'Ukończone';

  @override
  String get educationTaskDetailInProgress => 'W trakcie';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Dzisiejsza praca: $minutes min';
  }

  @override
  String get educationTaskDetailProgress => 'POSTĘP';

  @override
  String get educationTaskDetailAddSession => 'DODAJ SESJĘ NAUKI';

  @override
  String get educationTaskDetailMinutesHint => 'Minuty';

  @override
  String get educationTaskDetailAddSessionButton => 'Dodaj sesję';

  @override
  String get educationTaskDetailMarkCompleted => 'Oznacz jako ukończone';

  @override
  String get educationTaskDetailTaskCompleted => 'Zadanie ukończone';

  @override
  String get educationTaskDetailTodayActivity => 'DZISIEJSZA AKTYWNOŚĆ';

  @override
  String get saglikStringsSleepDetail => 'Szczegóły snu';

  @override
  String get saglikStringsWeek => 'Tydzień';

  @override
  String get saglikStringsMonth => 'Miesiąc';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Ostatnie noce: $_temp0 · średnia';
  }

  @override
  String get saglikStringsSleepBest => 'Najlepsza';

  @override
  String get saglikStringsSleepShortest => 'Najkrótsza';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Ostatnie noce: $_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'cel 7 godz.';

  @override
  String get saglikStringsLastNight => 'Ostatnia noc';

  @override
  String get saglikStringsSleepTotal => 'Czas snu';

  @override
  String get saglikStringsSleepInBed => 'W łóżku';

  @override
  String get saglikStringsSleepScore => 'Ocena snu';

  @override
  String get saglikStringsSleepScoreHow =>
      'Jak długo trwał sen i, jeśli to wiadomo, jaką część czasu w łóżku zajął. Każda noc liczy się osobno.';

  @override
  String get saglikStringsSleepAwake => 'Czuwanie';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Ostatni wpis · $day.$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Efektywność';

  @override
  String get saglikStringsSleepEmpty =>
      'Brak zapisów snu. Możesz powiedzieć o tym na czacie.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Twój średni sen w tym okresie jest o $pct% poniżej celu.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      many: '$nights',
      few: '$nights',
      one: '$nights',
    );
    return 'Średnia z zapisanych nocy ($_temp0) jest równa celowi lub go przekracza.';
  }

  @override
  String get saglikStringsHourUnit => 'godz.';

  @override
  String get saglikStringsMinUnit => 'min';

  @override
  String get saglikStringsNoData => 'Brak danych.';

  @override
  String get saglikStringsStressFactors => 'Czynniki';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Wynik korzysta tylko z danych z urządzenia i wpisów; brakujące czynniki są liczone z wartością domyślną.';

  @override
  String get saglikStringsMedsTaken => 'Przyjęte';

  @override
  String get saglikStringsMedsPending => 'Oczekuje';

  @override
  String get saglikStringsMedsEmpty =>
      'Brak planu leków lub suplementów na dziś.';

  @override
  String get saglikStringsMealsEmpty => 'Brak planu posiłków na dziś.';

  @override
  String get saglikStringsWaterToday => 'Woda · dziś';

  @override
  String get saglikStringsWaterEmpty => 'Brak wpisów o wodzie na dziś.';

  @override
  String get saglikStringsWaterLogs => 'Dzisiejsze wpisy';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Cel $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Dziś jest dzień odpoczynku.';

  @override
  String get saglikStringsProgramToday => 'Dzisiejszy program';

  @override
  String get saglikStringsCardioEmpty => 'Brak planu cardio na dziś.';

  @override
  String get saglikStringsStretchEmpty => 'Brak planu rozciągania na dziś.';

  @override
  String get saglikStringsDone => 'Gotowe';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · przepracowano $minutes min';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return 'Zapisano $minutes min · $percent%';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Edukacja · Pomiar';

  @override
  String get educationTrackerDetailNotFound => 'Nie znaleziono pomiaru.';

  @override
  String get educationTrackerDetailCurrentProgress => 'BIEŻĄCY POSTĘP';

  @override
  String get educationTrackerDetailThisWeek => 'W tym tygodniu';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      one: '$minutes',
    );
    return 'Do celu brakuje $_temp0 min';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Zgodnie z planem';

  @override
  String get educationTrackerDetailGoals => 'CELE';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Cel tygodniowy';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Cel miesięczny';

  @override
  String get educationTrackerDetailDeadline => 'Termin';

  @override
  String get educationTrackerDetailHealthScore => 'OCENA KONDYCJI POMIARU';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Wynik: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Wszystko wygląda świetnie!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Wynik: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• Regularne zapisy…';

  @override
  String get educationTrackerDetailForecast => 'PROGNOZA DŁUGOTERMINOWA';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Przy obecnym tempie (średnio 140 min/tydzień) osiągniesz około 78% rocznego celu.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Sugestia dostosowania celu';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Znakomicie realizujesz cel tygodniowy ($percent%)! Zwiększyć go o 10%?';
  }

  @override
  String get educationTrackerDetailApply => 'Zastosuj';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Dodaj do jutrzejszego planu (+30 min)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'Dodaj do pakietu tygodniowego';

  @override
  String get educationWeeklyReviewAppBar => 'Edukacja · Podsumowanie tygodnia';

  @override
  String get educationWeeklyReviewExporting => 'Eksportowanie raportu…';

  @override
  String get educationWeeklyReviewThisWeek => 'W TYM TYGODNIU';

  @override
  String get educationWeeklyReviewSubtitle => 'Twoje tygodniowe wyniki.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'WYNIKI TYGODNIA';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return 'Czas nauki: $hours';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'W tym tygodniu zrealizowano $score% Twoich celów.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'WEDŁUG PRZEDMIOTU';

  @override
  String get educationWeeklyReviewAiCoachTag => 'TRENER AI · NASTĘPNY TYDZIEŃ';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Automatycznie dostosuj cele';

  @override
  String get educationAnalyticsAppBar => 'Edukacja · Analizy';

  @override
  String get educationAnalyticsSubtitle => 'Mapa Twoich 30 dni.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Łączna liczba godzin';

  @override
  String get educationAnalyticsKpiActiveDays => 'Aktywne dni';

  @override
  String get educationAnalyticsKpiStreak => 'Seria';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Skupienie %';

  @override
  String get educationAnalyticsDailyHours =>
      'OSTATNIE 30 DNI · GODZINY DZIENNIE';

  @override
  String get educationAnalyticsLegendLow => 'Nisko';

  @override
  String get educationAnalyticsLegendHigh => 'Wysoko';

  @override
  String get educationAnalyticsLegendToday => 'Dzisiaj';

  @override
  String get educationAnalyticsFocusByHour =>
      'INTENSYWNOŚĆ SKUPIENIA WEDŁUG GODZIN';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'PODZIAŁ WEDŁUG PRZEDMIOTÓW';

  @override
  String get educationAnalyticsFootnote =>
      'Skupienie % uwzględnia przerwy podczas Pomodoro i używanie telefonu. Intensywność godzinowa obejmuje ruchome okno 90 dni.';

  @override
  String get educationWeeklyPlanAppBar => 'Edukacja · Plan tygodnia';

  @override
  String get educationWeeklyPlanGoalLabel => 'CEL TYGODNIOWY';

  @override
  String get educationWeeklyPlanSetGoal => 'Ustaw swój cel.';

  @override
  String get educationWeeklyPlanTotalHours => 'Łączna liczba godzin tygodniowo';

  @override
  String get educationWeeklyPlanAllocate => 'PRZYDZIEL CZAS';

  @override
  String get educationWeeklyPlanDistribute =>
      'Rozdziel docelowy czas między aktywne kursy.';

  @override
  String get educationWeeklyPlanNoCourses => 'Nie ma kursów do zaplanowania.';

  @override
  String get educationWeeklyPlanSave => 'Zapisz plan tygodnia';

  @override
  String get educationWeeklyPlanSaved => 'Plan zapisany!';

  @override
  String get financePillToday => 'Dzisiaj';

  @override
  String get financePillPortfolio => 'Portfel';

  @override
  String get financePillBudget => 'Budżet';

  @override
  String get financePillGoals => 'Cele';

  @override
  String get financePillSubscriptions => 'Subskrypcje';

  @override
  String get financePillNews => 'Wiadomości';

  @override
  String get financeTopBarHome => 'Obszary · Finanse';

  @override
  String get financeTopBarPortfolio => 'Finanse · Portfel';

  @override
  String get financeTopBarBudget => 'Finanse · Budżet';

  @override
  String get financeTopBarGoals => 'Finanse · Cele';

  @override
  String get financeTopBarNews => 'Finanse · Wiadomości';

  @override
  String get financeTopBarNewEntry => 'Finanse · Nowa transakcja';

  @override
  String get financeRoleTagFinance => 'FINANSE';

  @override
  String get financeRoleTagPlanner => 'PLANISTA';

  @override
  String get financeRoleTagGuide => 'PRZEWODNIK';

  @override
  String get financeRoleTagCommentator => 'ANALITYK';

  @override
  String get financeAddTransactionTemplateChip => 'Dodaj transakcję / szablon';

  @override
  String get financeHubSheetTitle => 'Finanse · Dodaj transakcję / szablon';

  @override
  String get financeHubSheetSubtitle =>
      'Szybka transakcja, gotowy szablon finansowy lub zarządzanie.';

  @override
  String get financeSectionQuickTransaction => 'SZYBKA TRANSAKCJA';

  @override
  String get financeHubQuickEntryTitle => 'Szybki zapis transakcji';

  @override
  String get financeHubQuickEntrySub =>
      'Przychód, wydatek, przelew · w jednym formularzu';

  @override
  String get financeSectionFinanceTemplates => 'SZABLONY FINANSOWE';

  @override
  String get financeHubBudgetSystemsTitle => 'Systemy budżetowe';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, budżet od zera, kopertowy · 4 systemy';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Strategie inwestycyjne';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3 fundusze, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Plany spłaty zadłużenia';

  @override
  String get financeHubDebtPlansSub => 'Kula śnieżna, lawina, konsolidacja';

  @override
  String get financeSectionManagement => 'ZARZĄDZANIE';

  @override
  String get financeHubPortfolioMgmtTitle => 'Zarządzanie portfelem';

  @override
  String get financeHubPortfolioMgmtSub => 'Alokacja aktywów';

  @override
  String get financeHubBudgetSub => 'Limity kategorii';

  @override
  String get financeHubGoalsSub => 'Fundusz awaryjny, dom, wakacje';

  @override
  String get financeHubSubscriptionsSub => 'Zobacz aktywne i nieużywane';

  @override
  String get financeHubNewsSub => 'Rynek i portfel';

  @override
  String get financeHubRulesTitle => 'Automatyczne reguły kategorii';

  @override
  String get financeHubRulesSub => 'Sprzedawca → kategoria';

  @override
  String get financeHeroNetWorthLabel => 'WARTOŚĆ NETTO';

  @override
  String get financeEntryAddIncomeTitle => 'Dodaj przychód';

  @override
  String get financeEntryAddExpenseTitle => 'Dodaj wydatek';

  @override
  String get financeEntryAddSavingsTitle => 'Dodaj oszczędności';

  @override
  String get financeEntryDefaultTitle => 'Finanse';

  @override
  String get financeEntryNounIncome => 'Przychód';

  @override
  String get financeEntryNounExpense => 'Wydatek';

  @override
  String get financeEntryNounSavings => 'Oszczędności';

  @override
  String get financeEntryNounRecord => 'Zapis';

  @override
  String get financeEntryTodaysTotal => 'Dzisiejsza suma';

  @override
  String get financeEntryAmountLabel => 'KWOTA';

  @override
  String get financeEntryCategoryLabel => 'KATEGORIA';

  @override
  String get financeEntryTargetInvestmentLabel => 'DOCELOWA INWESTYCJA';

  @override
  String get financeEntryNoteHint => 'Notatka (opcjonalnie)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Zapisz: $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'DZISIEJSZE ZAPISY: $noun';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Wpisz prawidłową kwotę';

  @override
  String get financeQuickSaveButton => 'Zapisz transakcję';

  @override
  String get financeQuickSegmentExpense => 'Wydatek';

  @override
  String get financeQuickSegmentIncome => 'Przychód';

  @override
  String get financeQuickSegmentTransfer => 'Przelew';

  @override
  String get financeQuickFieldDescription => 'Opis';

  @override
  String get financeQuickFieldDate => 'Data';

  @override
  String get financeQuickFieldAccount => 'Konto';

  @override
  String get financeQuickFieldTag => 'Tag';

  @override
  String get financeQuickAddTagPlaceholder => '+ Dodaj tag';

  @override
  String get financeQuickCategoryLabel => 'KATEGORIA';

  @override
  String get financeCategoryGroceries => 'Artykuły spożywcze';

  @override
  String get financeCategoryFood => 'Jedzenie';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Rachunki';

  @override
  String get financeCategoryHealth => 'Zdrowie';

  @override
  String get financeCategoryEntertainment => 'Rozrywka';

  @override
  String get financeCategoryEducation => 'Edukacja';

  @override
  String get financeCategoryOther => 'Inne';

  @override
  String get financeQuickAiCategorized =>
      'Przypisałem kategorię „Artykuły spożywcze”.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Lokalizacja + kwota + czas → dopasowanie do wzorca zakupów spożywczych w Migros. Jeśli to błąd, zmień kategorię poniżej.';

  @override
  String get financeBudgetSectionCategories => 'KATEGORIE';

  @override
  String get financeBudgetSectionFixedExpenses =>
      'STAŁE WYDATKI (automatyczne)';

  @override
  String get financeRulesBackLabel => 'Finanse';

  @override
  String get financeRulesNewRuleLink => '+ Nowa reguła';

  @override
  String get financeRulesHeroTitle => 'Automatyczne reguły\nkategorii.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'REGUŁY AUTOMATYCZNYCH KATEGORII · AKTYWNE: $count';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '„Gdy pojawia się transakcja, reguły są sprawdzane kolejno; przypisywana jest pierwsza pasująca kategoria”.';

  @override
  String get financeRulesStatActive => 'Aktywne reguły';

  @override
  String get financeRulesStatTotal => 'Wszystkie reguły';

  @override
  String get financeRulesStatAccuracy => 'Trafność';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'Usunięto regułę „$name”';
  }

  @override
  String get financeRulesFooterNote =>
      'Reguły działają kolejno — wygrywa pierwsze dopasowanie. Nowe transakcje otrzymują kategorię automatycznie; zawsze możesz zmienić ją ręcznie.';

  @override
  String get financeRulesDismissDelete => 'Usuń';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'Priorytet $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '„Nie ma jeszcze reguł. Dodaj regułę, aby przyszłe transakcje automatycznie otrzymywały kategorię”.';

  @override
  String get financeRulesCreateFirstButton => '+ Utwórz pierwszą regułę';

  @override
  String get financeRulesEditorTitle => 'Nowa reguła.';

  @override
  String get financeRulesEditorSubtitle =>
      '„Zapisz warunek i wybierz kategorię docelową. Sprawdzę go przy pierwszej transakcji”.';

  @override
  String get financeRulesEditorIfLabel => 'JEŚLI';

  @override
  String get financeRulesFieldDescription => 'Opis';

  @override
  String get financeRulesFieldAmount => 'Kwota';

  @override
  String get financeRulesFieldAccount => 'Konto';

  @override
  String get financeRulesContainsLabel => 'ZAWIERA';

  @override
  String get financeRulesValueHint => 'Starbucks, kawiarnia';

  @override
  String get financeRulesAssignCategoryLabel => 'PRZYPISZ KATEGORIĘ';

  @override
  String get financeRulesCategoryHint => 'Kawiarnie';

  @override
  String get financeRulesApplyNote =>
      '„Od teraz pasujące transakcje będą automatycznie otrzymywać kategorię przy dodawaniu. Istniejące transakcje zachowają dotychczasowe kategorie”.';

  @override
  String get financeRulesCancelButton => 'Anuluj';

  @override
  String get financeRulesSaveButton => 'Zapisz regułę';

  @override
  String get financeGoalsSectionActive => 'AKTYWNE CELE';

  @override
  String get financeGoalsSectionCompleted => 'UKOŃCZONE';

  @override
  String get financeGoalsHeaderLabel => 'ŁĄCZNY POSTĘP CELÓW';

  @override
  String get financeNewsSectionMarketSummary => 'PODSUMOWANIE RYNKU';

  @override
  String get financeNewsHeroTitle => 'Dzisiejsze nagłówki.';

  @override
  String get financeNewsEmptyState => 'Brak wiadomości.';

  @override
  String get financeNewsSentimentPositive => 'Wzrostowy';

  @override
  String get financeNewsSentimentNegative => 'Spadkowy';

  @override
  String get financeNewsSentimentNeutral => 'Neutralny';

  @override
  String get financePortfolioSectionAllocation => 'ALOKACJA';

  @override
  String get financePortfolioSectionHoldings => 'POSIADANE AKTYWA';

  @override
  String get financePortfolioSectionMonthlySummary => 'PODSUMOWANIE MIESIĄCA';

  @override
  String get financePortfolioNetWorthLabel => 'WARTOŚĆ NETTO';

  @override
  String get financePortfolioLast30Days => 'Ostatnie 30 dni';

  @override
  String get financeSubsBackLabel => 'Finanse';

  @override
  String get financeSubsAddButton => '+ Dodaj subskrypcję';

  @override
  String get financeSubsCancelBothLink => 'Anuluj obie →';

  @override
  String get financeSubsFooterNote =>
      'Dane o wykorzystaniu są obliczane z zapisanych wyciągów bankowych i częstotliwości otwierania aplikacji.';

  @override
  String get financeSubsUnusedBadge => 'Nieużywana';

  @override
  String get healthTopBarLabel => 'Obszary · Zdrowie';

  @override
  String get healthPillToday => 'Dzisiaj';

  @override
  String get healthPillTraining => 'Trening';

  @override
  String get healthPillNutrition => 'Odżywianie';

  @override
  String get healthPillSleep => 'Sen';

  @override
  String get healthPillStress => 'Stres';

  @override
  String get healthPillMedication => 'Leki';

  @override
  String get healthPillMeasurement => 'Pomiar';

  @override
  String get healthPillBloodwork => 'Badania krwi';

  @override
  String get healthAddRoutineLog => 'Dodaj rutynę / zapis';

  @override
  String get healthStressNowLevel => 'BIEŻĄCY POZIOM STRESU';

  @override
  String get healthStressCalm => 'Spokój';

  @override
  String get healthStressVeryHigh => 'Bardzo wysoki';

  @override
  String get healthStressSaveNow => 'Zapisz teraz';

  @override
  String get healthLast24Hours => 'OSTATNIE 24 GODZINY';

  @override
  String get healthStressLevelLabel => 'Poziom stresu';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Zapisano stres $level/10';
  }

  @override
  String get healthNewMeasurement => 'NOWY POMIAR';

  @override
  String get healthMeasurementType => 'Rodzaj pomiaru';

  @override
  String get healthMeasureWeight => 'Masa ciała (kg)';

  @override
  String get healthMeasureBodyFat => 'Tkanka tłuszczowa (%)';

  @override
  String get healthMeasureWaist => 'Talia (cm)';

  @override
  String get healthMeasureHip => 'Biodra (cm)';

  @override
  String get healthMeasureChest => 'Klatka piersiowa (cm)';

  @override
  String get healthMeasureArm => 'Ramię (cm)';

  @override
  String get healthValueLabel => 'Wartość';

  @override
  String get healthValueHintExample => 'Np. 75,5';

  @override
  String get healthSaveButton => 'Zapisz';

  @override
  String get healthRecentMeasurements => 'OSTATNIE POMIARY';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return 'Zapisano $type: $value';
  }

  @override
  String get healthHubSheetTitle => 'Zdrowie · Dodaj rutynę / zapis';

  @override
  String get healthHubSheetSubtitle =>
      'Wybierz szybki zapis, gotowy szablon lub centrum zarządzania.';

  @override
  String get healthQuickLog => 'SZYBKI ZAPIS';

  @override
  String get healthAddActivity => 'Dodaj aktywność';

  @override
  String get healthAddActivitySub =>
      'Trening, posiłek, pomiar — w jednym formularzu';

  @override
  String get healthReadyTemplates => 'GOTOWE SZABLONY';

  @override
  String get healthWorkoutPrograms => 'Programy treningowe';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 programów';

  @override
  String get healthNutritionPlans => 'Plany żywieniowe';

  @override
  String get healthNutritionPlansSub =>
      'Śródziemnomorski, keto, IF, redukcja/masa · 9 planów';

  @override
  String get healthHubMedsTitle => 'Leki';

  @override
  String get healthHubMedsSub => 'Śledź, co i kiedy przyjmujesz';

  @override
  String get healthHubStretchTitle => 'Program rozciągania';

  @override
  String get healthHubStretchSub => 'Rutyna mobilności krok po kroku';

  @override
  String get healthSupplementStacks => 'Zestawy suplementów';

  @override
  String get healthSupplementStacksSub =>
      'Rano, wieczorem, przed treningiem · 8 zestawów';

  @override
  String get healthManagement => 'ZARZĄDZANIE';

  @override
  String get healthTrainingManagementMenu => 'Zarządzanie treningiem';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, serie, postęp';

  @override
  String get healthNutritionManagementMenu => 'Zarządzanie odżywianiem';

  @override
  String get healthNutritionManagementMenuSub => 'Cel makro, szablon posiłku';

  @override
  String get healthMedsSupplementMenu => 'Leki i suplementy';

  @override
  String get healthMedsSupplementMenuSub => 'Bieżący schemat przyjmowania';

  @override
  String get healthRoutinesMenu => 'Rutyny';

  @override
  String get healthRoutinesMenuSub => 'Schemat poranny/wieczorny';

  @override
  String get healthTimelineMenu => 'Oś czasu zdrowia';

  @override
  String get healthTimelineMenuSub => 'Wydarzenia, kamienie milowe';

  @override
  String get healthRecoveryMenu => 'Analiza regeneracji';

  @override
  String get healthRecoveryMenuSub => 'HRV, sen, obciążenie stresem';

  @override
  String get healthStressAnalyticsMenu => 'Analiza stresu';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, częstotliwość';

  @override
  String get healthIntegrationsMenu => 'Integracje zdrowotne';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Korelacje, sprawność i informacje o niedoborach';

  @override
  String get healthBiologyMenu => 'Biologia i parametry życiowe';

  @override
  String get healthBiologyMenuSub =>
      'Trendy parametrów, panele krwi i składników odżywczych';

  @override
  String get healthBodyMenu => 'Pomiary ciała';

  @override
  String get healthBodyMenuSub => 'Talia, biodra, klatka piersiowa i ramię';

  @override
  String get healthBloodworkMenu => 'Badania krwi';

  @override
  String get healthBloodworkMenuSub =>
      'Wskaźniki, zakresy referencyjne i trendy';

  @override
  String get healthWellnessScoreMenu => 'Wskaźnik dobrostanu';

  @override
  String get healthWellnessScoreMenuSub =>
      'Dzisiejsza gotowość i podział według obszarów';

  @override
  String get healthReadinessLabel => 'GOTOWOŚĆ';

  @override
  String get healthStringsHealthTitle => 'Zdrowie';

  @override
  String get healthStringsHealthReadiness => 'Gotowość · dziś';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Pewność $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Brak wyniku. Jest obliczany w miarę gromadzenia danych.';

  @override
  String get healthStringsAreaTraining => 'Trening';

  @override
  String get healthStringsAreaTrainingSub => 'Sesje i skład ciała';

  @override
  String get healthStringsAreaNutrition => 'Odżywianie';

  @override
  String get healthStringsAreaNutritionSub => 'Posiłki i makroskładniki';

  @override
  String get healthStringsAreaHydration => 'Nawodnienie';

  @override
  String get healthStringsAreaHydrationSub => 'Dzisiejsza woda i cel';

  @override
  String get healthStringsAreaSleep => 'Sen';

  @override
  String get healthStringsAreaSleepSub => 'Czas trwania i regularność';

  @override
  String get healthStringsAreaMeds => 'Leki';

  @override
  String get healthStringsAreaMedsSub => 'Dzisiejszy harmonogram';

  @override
  String get healthStringsAreaBiology => 'Biologia i parametry życiowe';

  @override
  String get healthStringsAreaBiologySub => 'Tętno, ciśnienie, tlen';

  @override
  String get healthStringsAreaBloodwork => 'Badania krwi';

  @override
  String get healthStringsAreaBloodworkSub => 'Markery i panele';

  @override
  String get healthStringsAreaBody => 'Pomiary ciała';

  @override
  String get healthStringsAreaBodySub => 'Waga, tkanka tłuszczowa, obwody';

  @override
  String get healthStringsAreaStress => 'Stres i umysł';

  @override
  String get healthStringsAreaStressSub => 'Poziom stresu i oddech';

  @override
  String get healthStringsAreaChronic => 'Opieka przewlekła';

  @override
  String get healthStringsAreaChronicSub =>
      'Leki, pomiary i badania w jednym miejscu';

  @override
  String get healthStringsAreaTimeline => 'Oś czasu';

  @override
  String get healthStringsAreaTimelineSub => 'Przebieg zdarzeń zdrowotnych';

  @override
  String get healthStringsAreaHealthAnalytics => 'Analityka zdrowia';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Trendy i szczegółowa analiza';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Sesje: $_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return 'Aktywne: $n';
  }

  @override
  String get healthStringsLoading => 'Ładowanie';

  @override
  String get healthStringsLoadError => 'Nie udało się wczytać danych.';

  @override
  String get healthStringsSeeAll => 'Wszystkie pomiary';

  @override
  String get healthStringsBloodworkLink => 'Badania krwi';

  @override
  String get healthMetricMovement => 'Ruch';

  @override
  String get healthBiologyVitalsHeader => 'BIOLOGIA I PARAMETRY ŻYCIOWE';

  @override
  String get healthVitalTrendsTitle => 'Trendy parametrów i panel.';

  @override
  String get healthVitalTrendsHeader => 'TRENDY PARAMETRÓW ŻYCIOWYCH';

  @override
  String get healthBloodPanelHeader => 'PANEL BADAŃ KRWI';

  @override
  String get healthLastBloodPanel => 'Ostatni panel badań krwi';

  @override
  String get healthNutrientPanelHeader => 'PANEL SKŁADNIKÓW ODŻYWCZYCH';

  @override
  String get healthRecordsHeader => 'DOKUMENTACJA ZDROWOTNA';

  @override
  String get healthAllergies => 'Alergie';

  @override
  String get healthNotRecorded => 'Nie zapisano';

  @override
  String get healthVitalHeartRate => 'Tętno';

  @override
  String get healthVitalBloodOxygen => 'Tlen we krwi';

  @override
  String get healthVitalBodyTemp => 'Temperatura ciała';

  @override
  String get healthVitalBloodGlucose => 'Glukoza we krwi';

  @override
  String get healthBodyTopBarLabel => 'Zdrowie · Ciało';

  @override
  String get healthBodyTrackingTitle => 'Śledzenie pomiarów ciała.';

  @override
  String get healthWeightTrend90d => 'TREND MASY CIAŁA · 90 DNI';

  @override
  String get healthLast5Measurements => 'OSTATNIE 5 POMIARÓW';

  @override
  String get healthNewMeasurementButton => '+ Nowy pomiar';

  @override
  String get healthFromSmartScale => 'Pobierz z inteligentnej wagi';

  @override
  String get healthNutritionTopBarLabel => 'Zdrowie · Odżywianie';

  @override
  String get healthDailyNutritionHeader => 'DZIENNE ODŻYWIANIE';

  @override
  String get healthTodaysBalanceTitle => 'Dzisiejszy bilans.';

  @override
  String get healthMealTimelineHeader => 'OŚ CZASU POSIŁKÓW';

  @override
  String get healthLowProteinWarning =>
      'Niskie spożycie białka — możesz rozważyć koktajl białkowy.';

  @override
  String get healthMacroCalories => 'Kalorie';

  @override
  String get healthMacroProtein => 'Białko';

  @override
  String get healthMacroCarbs => 'Węglowodany';

  @override
  String get healthMacroFat => 'Tłuszcz';

  @override
  String get healthTrainingTopBarLabel => 'Zdrowie · Trening';

  @override
  String get healthFitnessBodyHeader => 'SPRAWNOŚĆ I CIAŁO';

  @override
  String get healthTrainingFormTitle => 'Trening i sprawność.';

  @override
  String get healthWeeklyProgressHeader => 'POSTĘP TYGODNIOWY';

  @override
  String get healthSparklineSoon => 'Wykres miniaturowy (wkrótce)';

  @override
  String get healthTrainingProgramHeader => 'PROGRAM TRENINGOWY';

  @override
  String get healthNoPlan => 'Brak planu';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      one: '$minutes',
    );
    return 'Czas aktywności: $_temp0 min';
  }

  @override
  String get healthBodyCompositionHeader => 'SKŁAD CIAŁA';

  @override
  String get healthNoDataYet => 'Nie ma jeszcze danych.';

  @override
  String get healthStatWeight => 'Masa ciała';

  @override
  String get healthStatFat => 'Tłuszcz';

  @override
  String get healthStatMuscle => 'Mięśnie';

  @override
  String get healthWellnessTopBarLabel => 'Zdrowie · Wskaźnik dobrostanu';

  @override
  String get healthWellnessScoreTitle => 'Wskaźnik dobrostanu';

  @override
  String get healthDailyReadinessSubtitle => 'Codzienna gotowość';

  @override
  String get healthTotalWellness => 'Ogólny dobrostan';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Niska pewność ($percent%). Brakuje niektórych danych (sen, HRV lub aktywność).';
  }

  @override
  String get healthDomainDistribution => 'PODZIAŁ WEDŁUG OBSZARÓW';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Ostatnie 7 dni · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'PEWNOŚĆ $percent%';
  }

  @override
  String get healthScoreLoadError => 'Nie można teraz obliczyć wyniku.';

  @override
  String get healthDimFitness => 'Sprawność';

  @override
  String get healthDimStrength => 'Siła';

  @override
  String get healthDimSleep => 'Sen';

  @override
  String get healthDimNutrition => 'Odżywianie';

  @override
  String get healthDimStress => 'Stres';

  @override
  String get healthDimCardio => 'Zdrowie kardiometaboliczne';

  @override
  String get healthHowTitle => 'JAK OBLICZAMY TEN WYNIK';

  @override
  String get healthHowShrinkage =>
      'Każdy obszar otrzymuje poziom pewności zależny od ilości zapisanych danych. Obszary o niskiej pewności są zbliżane do neutralnego wyniku 70 i mają mniejszą wagę — skąpe dane nie mogą pozorować wysokiego wyniku.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Waga $weight% · pewność $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: pominięto — za mało danych';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Korekta obciążenia organizmu: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Korekta równowagi regeneracji: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    return 'Obszary z wystarczającymi danymi: $active z $_temp0 · średnia pewność $percent%';
  }

  @override
  String get healthFactors => 'Czynniki';

  @override
  String get healthSuggestion => 'Sugestia';

  @override
  String get healthMedicalDisclaimer =>
      'Wyłącznie informacyjnie; to nie jest porada medyczna.';

  @override
  String get healthMedTopBarLabel => 'Zdrowie · Leki';

  @override
  String get healthMedSupplementHeader => 'LEKI I SUPLEMENTY';

  @override
  String get healthTodaysScheduleTitle => 'Dzisiejszy harmonogram.';

  @override
  String get healthTodaysScheduleHeader => 'DZISIEJSZY HARMONOGRAM';

  @override
  String get healthNoMedsToday => 'Na dzisiaj nie zaplanowano leków.';

  @override
  String get healthInteractionWarning => 'Ostrzeżenie o interakcji';

  @override
  String get healthInteractionWarningBody =>
      'Magnez i antybiotyki mogą wchodzić w interakcję, jeśli są przyjmowane w odstępie do 2 godzin.';

  @override
  String get healthSupplementStackHeader => 'ZESTAW SUPLEMENTÓW';

  @override
  String get healthVitalsTopBarLabel => 'Zdrowie · Parametry życiowe';

  @override
  String get healthVitalSignalsTitle => 'Sygnały życiowe.';

  @override
  String get healthBloodworkTopBarLabel => 'Zdrowie · Biologia · Badania krwi';

  @override
  String get healthAllMarkersTitle => 'Wszystkie wskaźniki.';

  @override
  String get healthAddPanelButton => '+ Dodaj panel';

  @override
  String get healthDownloadPdf => 'Pobierz jako PDF';

  @override
  String get healthShareWithDoctor => 'Udostępnij lekarzowi';

  @override
  String get healthBloodworkFooterHelp =>
      'Przeciągnij pliki PDF z wynikami panelu lub zrób zdjęcie — AI automatycznie wyodrębni wskaźniki. Zakresy referencyjne są normalizowane dla danego laboratorium.';

  @override
  String get healthMarkerLabel => 'Wskaźnik';

  @override
  String get healthNoteOptionalHint => 'Notatka (opcjonalnie)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return 'Zapisano $marker';
  }

  @override
  String get healthMarkerSearchHint => 'Szukaj wskaźnika…';

  @override
  String get healthMarkerNotFound => 'Nie znaleziono wskaźnika';

  @override
  String get healthEnterNewValue => 'Wpisz nową wartość';

  @override
  String get healthReferenceRange => 'Zakres referencyjny';

  @override
  String get bloodTrendTitle => 'Trend';

  @override
  String get bloodTrendSingle =>
      'Aby zobaczyć trend, potrzebujesz co najmniej dwóch badań — wykres pojawi się tutaj po następnym badaniu.';

  @override
  String get bloodTrendLatest => 'Ostatni';

  @override
  String get bloodTrendPrevious => 'Poprzedni';

  @override
  String get bloodTrendRising => 'Rośnie';

  @override
  String get bloodTrendFalling => 'Spada';

  @override
  String get bloodTrendStable => 'Stabilny';

  @override
  String get bloodConsultPersistent =>
      'W dwóch ostatnich badaniach ta wartość znajdowała się poza zakresem referencyjnym. Możesz rozważyć rozmowę ze specjalistą medycznym.';

  @override
  String get bloodConsultSevere =>
      'Ta wartość znacznie wykracza poza zakres referencyjny. Możesz rozważyć rozmowę ze specjalistą medycznym.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS nie stawia diagnoz; to tylko podsumowanie Twoich danych. W sprawie decyzji porozmawiaj z lekarzem.';

  @override
  String get healthTrainingManagementTitle => 'Zarządzanie treningiem';

  @override
  String get healthAddProgram => 'Dodaj program';

  @override
  String get healthMedsManagementTitle => 'Leki i suplementy';

  @override
  String get healthNutritionLabTitle => 'Laboratorium odżywiania';

  @override
  String get healthRoutinesManagementTitle => 'Rutyny dzienne i tygodniowe';

  @override
  String get healthPss10ScreenTitle => 'Kwestionariusz PSS-10';

  @override
  String get healthTimelineScreenTitle => 'Oś czasu zdrowia';

  @override
  String get healthConnectScreenTitle => 'Integracje zdrowotne';

  @override
  String get healthAnalyticsScreenTitle => 'Analizy zdrowia';

  @override
  String homeTopBarAreas(Object date) {
    return '5 obszarów · $date';
  }

  @override
  String get homeDomainHealth => 'Zdrowie';

  @override
  String get homeDomainFinance => 'Finanse';

  @override
  String get homeDomainEducation => 'Edukacja';

  @override
  String get homeDomainLife => 'Życie';

  @override
  String get homeDomainVehicle => 'Pojazd';

  @override
  String homeVehicleWithName(Object name) {
    return 'Pojazd · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'Nie dodano pojazdu';

  @override
  String homeVehicleService(Object date) {
    return 'Serwis $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return 'Sen: $hours godz.';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Seria (dni): $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'Ostatnie sesje';

  @override
  String get healthStringsTrainingEmpty => 'Brak treningów.';

  @override
  String get healthStringsBodyComposition => 'Skład ciała';

  @override
  String get healthStringsBodyEmpty => 'Brak danych o ciele.';

  @override
  String get healthStringsNutritionToday => 'Dzisiejszy bilans';

  @override
  String get healthStringsNutritionEmpty => 'Brak posiłków dziś.';

  @override
  String get healthStringsMeals => 'Posiłki';

  @override
  String get healthStringsCalories => 'Kalorie';

  @override
  String get healthStringsProtein => 'Białko';

  @override
  String get healthStringsCarbs => 'Węglowodany';

  @override
  String get healthStringsFat => 'Tłuszcze';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Cel $target kcal';
  }

  @override
  String get healthStringsVitals => 'Parametry życiowe';

  @override
  String get healthStringsVitalsEmpty => 'Brak parametrów życiowych.';

  @override
  String get healthStringsMedsToday => 'Dzisiejszy harmonogram';

  @override
  String get healthStringsMedsEmpty => 'Brak leków na dziś.';

  @override
  String get healthStringsTaken => 'Przyjęte';

  @override
  String get healthStringsPending => 'Oczekuje';

  @override
  String get healthStringsSupplementStack => 'Zestaw suplementów';

  @override
  String get healthStringsChronicTitle => 'Opieka przewlekła';

  @override
  String get healthStringsChronicIntro =>
      'Regularne śledzenie leków, pomiarów i badań na jednym ekranie.';

  @override
  String get healthStringsBodyTitle => 'Pomiary ciała';

  @override
  String get healthStringsBodyRecords => 'Wpisy';

  @override
  String get healthStringsBodyNone => 'Brak pomiarów.';

  @override
  String get healthStringsScoreTitle => 'Wynik zdrowia';

  @override
  String get healthStringsComponents => 'Składniki';

  @override
  String get healthStringsHowTitle => 'Jak obliczany jest wynik';

  @override
  String get healthStringsLowConfidence =>
      'Pewność jest niska; wynik opiera się na niepełnych danych.';

  @override
  String get healthStringsPssBody =>
      'Na PSS-10 odpowiadasz na czacie: zadaję 10 pytań po kolei, a na końcu pokazuję sumę do Twojej akceptacji. Aby zacząć, napisz na czacie „zróbmy PSS-10”. To nie jest diagnoza ani interpretacja medyczna.';

  @override
  String get healthStringsPssSafety =>
      'Jeśli czujesz się przytłoczony lub zagrożony, napisz na czacie, a pokażemy możliwości wsparcia. W nagłym wypadku zadzwoń pod lokalny numer alarmowy.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return 'Dzisiaj $minutes min';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    return 'Zadania: $completed/$_temp0';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Zgodność $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nawyku',
      many: '$count nawyków',
      few: '$count nawyki',
      one: '1 nawyk',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'Obszary · Życie';

  @override
  String get lifeTopBarHabits => 'Życie · Nawyki';

  @override
  String get lifeTopBarQuarterlyPlan => 'Życie · Plan kwartalny';

  @override
  String get lifeTopBarGoals => 'Życie · Cele';

  @override
  String get lifeTopBarCharacter => 'Życie · Charakter';

  @override
  String get lifeTopBarMeditation => 'Życie · Medytacja';

  @override
  String get lifeTopBarBreathing => 'Życie · Oddychanie';

  @override
  String get lifeTopBarVision => 'Życie · Wizja';

  @override
  String get lifeTopBarLifestyle => 'Życie · Styl życia';

  @override
  String get lifeTopBarFreedom => 'Życie · Symulator wolności';

  @override
  String get lifeTopBarGratitude => 'Życie · Wdzięczność';

  @override
  String get lifeCenterScreenTitle => 'Centrum życia';

  @override
  String get lifePillToday => 'Dzisiaj';

  @override
  String get lifePillGoals => 'Cele';

  @override
  String get lifePillAlignment => 'Zgodność';

  @override
  String get lifePillCharacter => 'Charakter';

  @override
  String get lifePillVision => 'Wizja';

  @override
  String get lifeRoleTagPsychologist => 'PSYCHOLOG';

  @override
  String get lifeAddLife => 'Dodaj do życia';

  @override
  String get lifeHeroAlignmentThisMonth => 'ZGODNOŚĆ W TYM MIESIĄCU';

  @override
  String get lifeTodayAlignmentQuestion =>
      'NA ILE DZISIEJSZY DZIEŃ BYŁ ZGODNY Z TWOIMI WARTOŚCIAMI?';

  @override
  String get lifeTodayHabits => 'DZISIEJSZE NAWYKI';

  @override
  String get lifeTodayJournal => 'DZISIEJSZY DZIENNIK';

  @override
  String get lifeHabitsLoading => 'Wczytywanie nawyków…';

  @override
  String get lifeNoHabitsYet => 'Nie ma jeszcze nawyków.';

  @override
  String get lifeAddHabit => 'Dodaj nawyk';

  @override
  String get lifeGoalsLoading => 'Wczytywanie celów…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Brak aktywnego planu kwartalnego.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Utwórz plan kwartalny';

  @override
  String get lifeGoalTotal => 'RAZEM';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount celu · średnio $average · tydzień $week/12',
      many: '$goalCount celów · średnio $average · tydzień $week/12',
      few: '$goalCount cele · średnio $average · tydzień $week/12',
      one: '1 cel · średnio $average · tydzień $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Ten kwartał';

  @override
  String get lifeMonthlyAlignmentTrend => 'MIESIĘCZNY TREND ZGODNOŚCI';

  @override
  String get lifeTrendThisWeek => 'W tym tygodniu';

  @override
  String get lifeTrendAverage => 'Średnia';

  @override
  String get lifeTrendLastWeek => 'Poprzedni tydzień';

  @override
  String get lifeTrendTwoWeeksAgo => '2 tygodnie temu';

  @override
  String get lifeTrendThreeWeeksAgo => '3 tygodnie temu';

  @override
  String get lifeTrendMonthly => 'Miesięcznie';

  @override
  String get lifeTrendRising => 'Rośnie';

  @override
  String get lifeTrendFalling => 'Spada';

  @override
  String get lifeTrendNotEnoughData => 'Za mało danych';

  @override
  String get lifeCharacterEmptyMessage =>
      'Cechy charakteru pojawią się tutaj, gdy zbierzesz wystarczającą ilość danych z dziennika i nawyków.';

  @override
  String get lifeOpenCharacterFarm => 'Otwórz rozwój charakteru';

  @override
  String get lifeVisionEmptyMessage =>
      'Nie zapisano jeszcze Twojej wizji na 10 lat. Opisz tutaj upragnioną przyszłość w każdym obszarze życia.';

  @override
  String get lifeOpenVisionNotebook => 'Otwórz notatnik wizji';

  @override
  String get lifeJournalHint => 'Co dzisiaj chodzi Ci po głowie?';

  @override
  String get lifeSaveArrow => 'Zapisz →';

  @override
  String get lifeJournalDefaultTitle => 'Dziennik';

  @override
  String get lifeJournalSaved => 'Dziennik zapisany';

  @override
  String get lifeHubTitle => 'Życie · Dodaj';

  @override
  String get lifeHubSubtitle =>
      'Cele, szablony, narzędzia — wszystko w jednym menu.';

  @override
  String get lifeHubSectionGoalMgmt => 'CELE I ZARZĄDZANIE';

  @override
  String get lifeHubNewGoal => 'Nowy cel';

  @override
  String get lifeHubNewGoalSub => 'Utwórz cel SMART';

  @override
  String get lifeHubQuarterlyPlan => 'Plan kwartalny';

  @override
  String get lifeHubQuarterlyPlanSub => '12 tygodni · wizja → zadanie';

  @override
  String get lifeHubHabits => 'Nawyki';

  @override
  String get lifeHubHabitsSub => 'Śledzenie i postęp';

  @override
  String get lifeHubLifeCenter => 'Centrum życia';

  @override
  String get lifeHubLifeCenterSub =>
      'Zapisz to, co miało dziś znaczenie — wpłynie na wynik zgodności';

  @override
  String get todayQuickChipLifeCenter => '+ Centrum życia';

  @override
  String get lifeHubLifestyle => 'Styl życia';

  @override
  String get lifeHubLifestyleSub =>
      'Filmy, seriale, książki i gry wychwycone z Twojego dziennika';

  @override
  String get lifeHubTemplates => 'Przeglądarka szablonów';

  @override
  String get lifeHubTemplatesSub => 'Gotowe programy we wszystkich obszarach';

  @override
  String get lifeHubSectionTemplates => 'SZABLONY ŻYCIA';

  @override
  String get lifeHubHabitFrameworks => 'Metody budowania nawyków';

  @override
  String get lifeHubMeditationPrograms => 'Programy medytacji';

  @override
  String get lifeHubBreathingExercises => 'Ćwiczenia oddechowe';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Wdzięczność i dziennik';

  @override
  String get lifeHubGoalFrameworks => 'Metody wyznaczania celów';

  @override
  String get lifeHubSectionTools => 'NARZĘDZIA ŻYCIA';

  @override
  String get lifeHubProjects => 'Projekty';

  @override
  String get lifeHubProjectsSub => 'Projekty aktywnego kwartału';

  @override
  String get lifeHubCharacterFarm => 'Rozwój charakteru';

  @override
  String get lifeHubCharacterFarmSub => '6 cech · długotrwałe nawyki';

  @override
  String get lifeHubVisionNotebook => 'Notatnik wizji';

  @override
  String get lifeHubVisionNotebookSub => 'Marzenia na 1/3/5/10 lat';

  @override
  String get lifeHubFreedomSimulator => 'Symulator wolności';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Przychód pasywny a czas pokrywania wydatków';

  @override
  String get lifeHubLifeJournal => 'Dziennik życia';

  @override
  String get lifeHubLifeJournalSub => 'Bieżące odczucia i codzienna refleksja';

  @override
  String get lifeHubBreathingSub => 'Ekran ćwiczeń';

  @override
  String get lifeHubGratitudeJournal => 'Dziennik wdzięczności';

  @override
  String get lifeHubGratitudeJournalSub => '3 punkty · wieczorny rytuał';

  @override
  String get lifeHubMeditationProgramsSub => '6 programów · 7–30 dni';

  @override
  String get lifeHabitsTitle => 'Nawyki';

  @override
  String get lifeHabitsEmptyTitle => 'Nie dodano jeszcze nawyków';

  @override
  String get lifeHabitsEmptyHint => 'Naciśnij przycisk + poniżej, aby zacząć';

  @override
  String get lifeHabitsAllDone => 'Świetnie! Wszystkie nawyki wykonane!';

  @override
  String get lifeHabitsKeepGoing => 'Tak trzymaj, już prawie koniec!';

  @override
  String get lifeHabitChained => 'Połączony';

  @override
  String get lifeNewHabit => 'Nowy nawyk';

  @override
  String get lifeHabitNameHint => 'Nazwa nawyku…';

  @override
  String get lifeChooseIcon => 'Wybierz ikonę';

  @override
  String get lifeFrequency => 'Częstotliwość';

  @override
  String get lifeFreqDaily => 'Codziennie';

  @override
  String get lifeFreqWeekdays => 'Dni robocze';

  @override
  String get lifeFreqWeekends => 'Weekendy';

  @override
  String get lifeFreqCustom => 'Własna';

  @override
  String get lifeFreqFlexible => 'Elastyczna';

  @override
  String get lifeWeeklyTargetLabel => 'Dni w tygodniu';

  @override
  String get lifeWeeklyTargetHint =>
      'Pominięcie dnia niczego nie przerwie — liczy się cały tydzień.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target w tym tygodniu';
  }

  @override
  String get lifeAddHabitButton => 'Dodaj nawyk';

  @override
  String get lifeQpEmptyTitle => 'Brak aktywnego planu kwartalnego';

  @override
  String get lifeQpEmptyBody =>
      'Utwórz plan na 12 tygodni i\nskieruj energię na to, co ważne.';

  @override
  String get lifeQpCreateButton => 'Utwórz plan kwartalny';

  @override
  String get lifeQpNotStarted => 'Plan jeszcze się nie rozpoczął';

  @override
  String get lifeQpCompleted => 'Plan ukończony';

  @override
  String get lifeQpVision => 'Wizja';

  @override
  String get lifeQpVisionPlaceholder => 'Naciśnij, aby opisać wizję kwartału…';

  @override
  String get lifeQpAddFirstGoal =>
      'Naciśnij +, aby dodać pierwszy cel (maksymalnie 4)';

  @override
  String get lifeQpTimelineTitle => 'Oś czasu na 12 tygodni';

  @override
  String get lifeQpVisionStatementTitle => 'Opis wizji';

  @override
  String get lifeQpVisionHint => 'Co chcesz osiągnąć w tym kwartale?';

  @override
  String get lifeSave => 'Zapisz';

  @override
  String get lifeNewGoalTitle => 'Nowy cel';

  @override
  String get lifeEditGoalTitle => 'Edytuj cel';

  @override
  String get lifeGoalName => 'Nazwa celu';

  @override
  String get lifeDescriptionOptional => 'Opis (opcjonalnie)';

  @override
  String get lifeModule => 'Moduł';

  @override
  String get lifeTargetValue => 'Wartość docelowa';

  @override
  String get lifeUnit => 'Jednostka';

  @override
  String get lifeCurrentValue => 'Bieżąca wartość';

  @override
  String get lifePriorityRange => 'Priorytet (1–4)';

  @override
  String get lifeAdd => 'Dodaj';

  @override
  String get lifeUpdate => 'Aktualizuj';

  @override
  String get lifeModuleHealth => 'Zdrowie';

  @override
  String get lifeModuleEducation => 'Edukacja';

  @override
  String get lifeModuleFinance => 'Finanse';

  @override
  String get lifeModuleLife => 'Życie';

  @override
  String get lifeDeleteGoalTitle => 'Usuń cel';

  @override
  String get lifeCancel => 'Anuluj';

  @override
  String get lifeDelete => 'Usuń';

  @override
  String get lifeDeletePlanTitle => 'Usuń plan';

  @override
  String get lifeDeletePlanConfirm =>
      'Czy na pewno chcesz usunąć ten plan kwartalny?';

  @override
  String get lifeCenterDailyAlignment => 'ZGODNOŚĆ DNIA';

  @override
  String get lifeCenterScoreEducation => 'Edukacja';

  @override
  String get lifeCenterScoreHealth => 'Zdrowie';

  @override
  String get lifeCenterScoreFinance => 'Finanse';

  @override
  String get lifeCenterScoreLifeCenter => 'Centrum życia';

  @override
  String get lifeCenterScoreSleep => 'Sen';

  @override
  String get lifeCenterLongTermQuestion =>
      'CO DZIŚ PRZYBLIŻYŁO CIĘ DO DŁUGOTERMINOWYCH CELÓW?';

  @override
  String get lifeCenterEntryHint =>
      'Np. 2 godziny nauki do egzaminu, wysłanie 3 aplikacji o pracę…';

  @override
  String get lifeCenterCategory => 'KATEGORIA';

  @override
  String get lifeCenterAddEntry => 'Dodaj wpis';

  @override
  String get lifeCenterNoEntries =>
      'Nie ma jeszcze wpisów. Zastanów się nad swoim postępem.';

  @override
  String get lifeCenterEmptyEntryWarning => 'Napisz coś o swoim postępie';

  @override
  String get lifeGoalCreateTitle => 'Utwórz cel';

  @override
  String get lifeGoalCreateSubtitle => 'Zdefiniuj cel SMART';

  @override
  String get lifeGoalInfoSection => 'Szczegóły celu';

  @override
  String get lifeGoalFieldTitle => 'Tytuł';

  @override
  String get lifeGoalTitleHint => 'Nazwa Twojego celu';

  @override
  String get lifeGoalFieldDescription => 'Opis';

  @override
  String get lifeGoalDescriptionHint => 'Opisz szczegółowo swój cel';

  @override
  String get lifeGoalCategory => 'Kategoria';

  @override
  String get lifeGoalCatHealth => 'Zdrowie';

  @override
  String get lifeGoalCatFinance => 'Finanse';

  @override
  String get lifeGoalCatEducation => 'Edukacja';

  @override
  String get lifeGoalCatCareer => 'Kariera';

  @override
  String get lifeGoalCatRelationships => 'Relacje';

  @override
  String get lifeGoalCatPersonalGrowth => 'Rozwój osobisty';

  @override
  String get lifeGoalTermType => 'Horyzont czasowy';

  @override
  String get lifeGoalTermShort => 'Krótkoterminowy';

  @override
  String get lifeGoalTermShortRange => '1–3 miesiące';

  @override
  String get lifeGoalTermMedium => 'Średnioterminowy';

  @override
  String get lifeGoalTermMediumRange => '3–12 miesięcy';

  @override
  String get lifeGoalTermLong => 'Długoterminowy';

  @override
  String get lifeGoalTermLongRange => '1–5 lat';

  @override
  String get lifeGoalMeasurable => 'Mierzalny cel';

  @override
  String get lifeGoalTargetValue => 'Wartość docelowa';

  @override
  String get lifeGoalUnit => 'Jednostka';

  @override
  String get lifeGoalUnitHint => 'km, \$, książki…';

  @override
  String get lifeGoalDeadline => 'Termin';

  @override
  String get lifeGoalPickDate => 'Wybierz datę…';

  @override
  String get lifeGoalMilestones => 'Kamienie milowe';

  @override
  String get lifeGoalAddMilestone => 'Dodaj kamień milowy';

  @override
  String get lifeGoalPriority => 'Priorytet';

  @override
  String get lifeGoalPriorityLow => 'Niski';

  @override
  String get lifeGoalPriorityMedium => 'Średni';

  @override
  String get lifeGoalPriorityHigh => 'Wysoki';

  @override
  String get lifeGoalPriorityCritical => 'Krytyczny';

  @override
  String get lifeGoalCreateButton => 'Utwórz cel';

  @override
  String get lifeGoalActiveGoals => 'Aktywne cele';

  @override
  String get lifeMilestoneDialogTitle => 'Kamień milowy';

  @override
  String get lifeMilestoneNameHint => 'Nazwa celu pośredniego';

  @override
  String get lifeMilestoneDateOptional => 'Wybierz datę (opcjonalnie)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Wpisz tytuł celu';

  @override
  String get lifeGoalCreated => 'Cel utworzony';

  @override
  String get lifeLifestyleHubTitle => 'Centrum stylu życia';

  @override
  String get lifeLifestyleTabWatch => 'Oglądanie';

  @override
  String get lifeLifestyleTabLibrary => 'Biblioteka';

  @override
  String get lifeLifestyleTabPlay => 'Gry';

  @override
  String get lifeLifestyleAddComingSoon => 'Wkrótce: dodawanie aktywności';

  @override
  String get lifeLifestyleEmptyWatch => 'Nie ma jeszcze filmów ani seriali';

  @override
  String get lifeLifestyleEmptyRead => 'Nie ma jeszcze książek';

  @override
  String get lifeLifestyleEmptyPlay => 'Nie ma jeszcze gier ani hobby';

  @override
  String get lifeMeditationTitle => 'Programy medytacji';

  @override
  String get lifeMeditationSubtitle =>
      'Praktyki z przewodnikiem od poziomu początkującego do zaawansowanego';

  @override
  String get lifeMeditationSessions => 'SESJE';

  @override
  String get lifeMeditationStart => 'ROZPOCZNIJ PROGRAM';

  @override
  String get lifeBreathingTitle => 'Minutnik oddechu.';

  @override
  String get lifeBreathingPhaseInhale => 'Wdech';

  @override
  String get lifeBreathingPhaseHold => 'Wstrzymaj';

  @override
  String get lifeBreathingPhaseExhale => 'Wydech';

  @override
  String get lifeBreathingRhythm => 'RYTM';

  @override
  String get lifeBreathingPatternBox => 'Kwadratowy';

  @override
  String get lifeBreathingPatternCalm => 'Spokojny';

  @override
  String get lifeBreathingPatternBalance => 'Równowaga';

  @override
  String get lifeBreathingPatternLong => 'Długi';

  @override
  String get lifeBreathingPause => 'Wstrzymaj';

  @override
  String get lifeBreathingResume => 'Wznów';

  @override
  String get lifeCharacterTitle => 'Rozwój charakteru.';

  @override
  String get lifeCharacterAvgLast30d => 'ŚREDNIA · OSTATNIE 30 DNI';

  @override
  String get lifeCharacterFooter =>
      'Wyniki cech są obliczane automatycznie z korelacji danych z dziennika, nawyków, finansów i nastroju. Nie można ich edytować ręcznie — zmieniają się wraz z Twoim życiem.';

  @override
  String get lifeFreedomTitle => 'Jak daleko do wolności?';

  @override
  String get lifeFreedomNetWorth => 'Wartość netto';

  @override
  String get lifeFreedomPassiveIncome => 'Przychód pasywny';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ mies. · dywidendy + odsetki';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Ile chcesz wydawać miesięcznie';

  @override
  String get lifeFreedomAssumptions => 'ZAŁOŻENIA';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Miesięczne DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn =>
      'Oczekiwana roczna stopa zwrotu';

  @override
  String get lifeFreedomAssumptionInflation => 'Inflacja';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Bezpieczna wypłata';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Kapitał docelowy';

  @override
  String get lifeFreedomDisclaimer =>
      'To oszacowanie, nie porada inwestycyjna. Możesz dostosować model, zmieniając założenia.';

  @override
  String get lifeGratitudeTitle => 'Dzisiejsza wdzięczność.';

  @override
  String get lifeGratitudePrompt => '„3 rzeczy na dzisiaj…”';

  @override
  String get lifeGratitudeHint1 => 'Pierwsza rzecz…';

  @override
  String get lifeGratitudeHint2 => 'Druga rzecz…';

  @override
  String get lifeGratitudeHint3 => 'Trzecia rzecz…';

  @override
  String get lifeGratitudeSkip => 'Pomiń';

  @override
  String get lifeGratitudeSaved => 'Dzisiejsza wdzięczność zapisana.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'WZORZEC Z OSTATNICH 7 DNI';

  @override
  String get lifeVisionYear1 => 'Za 1 rok.';

  @override
  String get lifeVisionYear3 => 'Za 3 lata.';

  @override
  String get lifeVisionYear5 => 'Za 5 lat.';

  @override
  String get lifeVisionYear10 => 'Za 10 lat.';

  @override
  String get lifeVisionEdit => 'Edytuj';

  @override
  String get lifeVisionChipFamily => '+ Rodzina';

  @override
  String get lifeVisionChipPlace => '+ Miejsce';

  @override
  String get lifeVisionChipWork => '+ Praca';

  @override
  String get lifeVisionChipHabit => '+ Nawyk';

  @override
  String get lifeVisionChipRelationship => '+ Relacja';

  @override
  String get lifeVisionFooter =>
      'Twoja wizja zasila cele i panel zgodności. Zobacz zgodność celów →';

  @override
  String get lifeProjectDetailHeader => 'SZCZEGÓŁY PROJEKTU';

  @override
  String get lifeProjectStatus => 'STAN';

  @override
  String get lifeProjectCompleted => 'Ukończony';

  @override
  String get lifeProjectInProgress => 'W trakcie';

  @override
  String get lifeProjectMilestones => 'KAMIENIE MILOWE';

  @override
  String get lifeProjectRequiredResources => 'POTRZEBNE ZASOBY';

  @override
  String get miscVehicleTopBarLabel => 'Obszary · Pojazd';

  @override
  String get miscVehicleHubChip => '+ Paliwo / Serwis / Szablon';

  @override
  String get miscVehiclePillToday => 'Dzisiaj';

  @override
  String get miscVehiclePillService => 'Serwis';

  @override
  String get miscVehiclePillInsurance => 'Ubezpieczenie';

  @override
  String get miscVehiclePillFuel => 'Paliwo';

  @override
  String get miscVehiclePillCost => 'Koszt';

  @override
  String get miscVehiclePillVehicles => 'Pojazdy';

  @override
  String get miscVehicleHubSheetTitle => 'Pojazd · Dodaj';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Dodaj tankowanie, serwis, wydatek lub szablon konserwacji.';

  @override
  String get miscVehicleSectionQuickAdd => 'SZYBKIE DODAWANIE';

  @override
  String get miscVehicleQuickFuelTitle => 'Tankowanie';

  @override
  String get miscVehicleQuickFuelSub => 'Litry, cena, stacja';

  @override
  String get miscVehicleQuickServiceTitle => 'Zapis serwisu';

  @override
  String get miscVehicleQuickServiceSub => 'Olej, filtr, części';

  @override
  String get miscVehicleQuickExpenseTitle => 'Wydatek';

  @override
  String get miscVehicleQuickExpenseSub =>
      'Parking, opłata drogowa, ubezpieczenie';

  @override
  String get miscVehicleSectionTemplates => 'SZABLONY KONSERWACJI';

  @override
  String get miscVehicleTplScheduleTitle => 'Harmonogram serwisowy';

  @override
  String get miscVehicleTplScheduleSub => '10/20/40/60 tys. km · standardowy';

  @override
  String get miscVehicleTplByFuelTitle => 'Według rodzaju paliwa';

  @override
  String get miscVehicleTplByFuelSub => 'Benzyna, diesel, hybryda/EV';

  @override
  String get miscVehicleTplSeasonalTitle => 'Przygotowanie sezonowe';

  @override
  String get miscVehicleTplSeasonalSub => 'Zima (październik) · Lato (marzec)';

  @override
  String get miscVehicleKpiConsumption => 'ZUŻYCIE';

  @override
  String get miscVehicleKpiConsumptionSub => 'Średnia z ostatnich 30 dni';

  @override
  String get miscVehicleKpiThisMonth => 'W TYM MIESIĄCU';

  @override
  String get miscVehicleKpiMonthly => 'MIESIĘCZNIE';

  @override
  String get miscVehicleKpiMonthlySub => 'Paliwo + serwis';

  @override
  String get miscProgramsTopBarLabel => 'Programy';

  @override
  String get miscProgramsHeroSubtitle =>
      'Wielodniowa struktura i stopniowy rozwój. Znacznie głębsza zmiana niż pojedynczy nawyk.';

  @override
  String get miscSectionActive => 'AKTYWNE';

  @override
  String get miscProgramUnknown => 'Nieznany';

  @override
  String get miscProgramsSectionLibrary => 'BIBLIOTEKA';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Dzień $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Liczba dni: $_temp0';
  }

  @override
  String get miscProgramCtaActive => 'Aktywny';

  @override
  String get miscProgramStart => 'Rozpocznij program';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ Rozpoczęto program „$name”';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Program';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Dzień $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return 'Wznowiono „$name”';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '✓ Ukończono dzień $day · dodane nowe rutyny: $_temp0';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Ukończono dzień $day';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return 'Rozpoczęto ponownie „$name”';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ Rozpoczęto program „$name”';
  }

  @override
  String get miscProgramStartButton => 'Rozpocznij program';

  @override
  String get miscProgramSectionDays => 'DNI';

  @override
  String get miscProgramPauseButton => 'Wstrzymaj program';

  @override
  String miscProgramPausedSnack(Object name) {
    return 'Wstrzymano „$name” — wznów, kiedy chcesz';
  }

  @override
  String get miscProgramAbandonTitle => 'Zrezygnować z programu?';

  @override
  String miscProgramAbandonBody(Object name) {
    return 'Program „$name” zostanie zatrzymany. Twój postęp jest zapisany i możesz zacząć ponownie w każdej chwili.';
  }

  @override
  String get miscCancel => 'Anuluj';

  @override
  String get miscProgramAbandonConfirm => 'Zrezygnuj';

  @override
  String miscProgramStoppedSnack(Object name) {
    return 'Zatrzymano „$name”';
  }

  @override
  String get miscProgramAbandonFooter => 'Zrezygnuj z programu';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Dzień $day';
  }

  @override
  String get miscProgramPausedBadge => 'WSTRZYMANY';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return 'Program „$name” jest obecnie wstrzymany. Wznów, kiedy chcesz — wrócisz do dnia, na którym przerwano, bez utraty dni.';
  }

  @override
  String get miscProgramResumeButton => 'Wznów';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'DZISIAJ — DZIEŃ $day';
  }

  @override
  String get miscProgramTodayDone => 'Dzisiaj ukończono ✓';

  @override
  String get miscProgramCompleteToday => 'Ukończ dzisiejszy dzień';

  @override
  String get miscProgramFinishedBadge => 'UKOŃCZONY';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Ukończone dni: $_temp0 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Utwórz własną rutynę w inteligentnym kreatorze';

  @override
  String get miscProgramRestartButton => 'Rozpocznij program ponownie';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'TYDZIEŃ $week · TWÓJ LIST';
  }

  @override
  String get miscProgramLetterPreparing => 'Przygotowywanie Twojego listu…';

  @override
  String get miscZRaporuTopBarLabel => 'Życie · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba raportów: $_temp0';
  }

  @override
  String get miscZRaporuTitle => 'Dzienny Z-Report';

  @override
  String get miscZRaporuSubtitle => 'Podsumuj swój dzień w 5 minut';

  @override
  String get miscZRaporuMicroTip =>
      'Zadbaj o regularność codziennego Z-Report! W ostatnich 7 dniach wysłano 4 raporty.';

  @override
  String get miscZRaporuRecording => 'Nagrywanie…';

  @override
  String get miscZRaporuTapToSpeak => 'Naciśnij, aby mówić';

  @override
  String get miscZRaporuTextHint => 'Lub wpisz tutaj…';

  @override
  String get miscZRaporuExtractFields => 'Pola do wyodrębnienia';

  @override
  String get miscZRaporuModuleHealth => 'Zdrowie';

  @override
  String get miscZRaporuModuleFinance => 'Finanse';

  @override
  String get miscZRaporuModuleEducation => 'Edukacja';

  @override
  String get miscZRaporuModuleLife => 'Życie';

  @override
  String get miscZRaporuSubmit => 'Złóż mój raport';

  @override
  String get miscZRaporuExtractedData => 'Wyodrębnione dane';

  @override
  String get miscZRaporuPreviousReports => 'Poprzednie raporty';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Wyodrębnione punkty danych: $_temp0';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Wpisz tekst lub nagraj wypowiedź';

  @override
  String get miscZRaporuProcessing => 'Przetwarzanie raportu…';

  @override
  String get miscPaywallDisclaimerHeader => 'INFORMACJA';

  @override
  String get miscPaywallDisclaimerBody =>
      'Subskrypcja odnawia się automatycznie na koniec każdego okresu; możesz anulować ją w dowolnej chwili. Płatności pobierane są przez App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Prawo odstąpienia od umowy';

  @override
  String get miscPaywallTermsOfUse => 'Warunki korzystania';

  @override
  String get miscPaywallPrivacyNotice => 'Informacja o prywatności';

  @override
  String get miscPaywallFree => 'Bezpłatny';

  @override
  String get miscPaywallProductUnavailable =>
      'Nie można teraz pobrać wybranego produktu ze sklepu. Spróbuj ponownie za kilka sekund.';

  @override
  String get miscPaywallPurchasePending =>
      'Twój zakup oczekuje na zatwierdzenie. Otrzymasz informację po potwierdzeniu.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Przywracanie nie powiodło się: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain to funkcja Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'Rozpocznij subskrypcję, aby odblokować wszystkie obszary i uzyskać dostęp do zaawansowanych analiz.';

  @override
  String get miscPaywallUpgrade => 'Zmień plan';

  @override
  String get miscWeeklyTopBarLabel => 'Życie · Refleksja';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => 'SEDNO TEGO TYGODNIA';

  @override
  String get miscWeeklyAiRoleTag => 'REFLEKSJA · AI';

  @override
  String get miscWeeklySectionRetreat => 'REFLEKSJA TYGODNIOWA';

  @override
  String get miscErrorStateTitle => 'Coś poszło nie tak';

  @override
  String get onboardingConsentDialogTitle => 'Końcowe potwierdzenia';

  @override
  String get onboardingConsentIntro =>
      'Zanim zaczniesz korzystać z LifeOS, potrzebujemy następujących potwierdzeń:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Potwierdzam przeczytanie i akceptuję politykę prywatności';

  @override
  String get onboardingConsentPrivacyLink => 'Przeczytaj politykę prywatności';

  @override
  String get onboardingConsentTermsTitle => 'Akceptuję warunki korzystania';

  @override
  String get onboardingConsentTermsLink => 'Przeczytaj warunki';

  @override
  String get onboardingConsentAiTitle =>
      'Włącz funkcje AI (Twoje zapytania są przetwarzane przez usługę AI)';

  @override
  String get onboardingConsentAiHint =>
      'Twoje wcześniejsze dane NIE są używane do trenowania AI. Możesz później wyłączyć tę opcję w Ja → Prywatność.';

  @override
  String get onboardingConsentSyncTitle =>
      'Synchronizacja w chmurze (opcjonalna)';

  @override
  String get onboardingConsentSyncHint =>
      'Do synchronizacji między urządzeniami. Jeśli wolisz, pozostaw ją wyłączoną.';

  @override
  String get onboardingConsentCancelButton => 'Anuluj';

  @override
  String get onboardingConsentConfirmButton => 'Potwierdź i rozpocznij';

  @override
  String get onboardingRecoTopBar => 'Polecane dla Ciebie';

  @override
  String get onboardingRecoTitle => 'Od czego zaczniemy?';

  @override
  String get onboardingRecoSubtitle =>
      'Wybierz obszar — zaproponuję zestaw startowy oparty na badaniach naukowych.';

  @override
  String get onboardingRecoFocusSleep => 'Lepszy sen';

  @override
  String get onboardingRecoFocusFitness => 'Ruch';

  @override
  String get onboardingRecoFocusMind => 'Umysł / stres';

  @override
  String get onboardingRecoFocusLearning => 'Nauka / skupienie';

  @override
  String get onboardingRecoFocusNutrition => 'Odżywianie';

  @override
  String get onboardingRecoFocusNewHabit => 'Nowy nawyk';

  @override
  String get onboardingRecoSeededNote =>
      'Wybrano na podstawie Twoich odpowiedzi wstępnych — możesz to zmienić.';

  @override
  String get onboardingRecoDailyTimeLabel => 'CZAS DZIENNIE';

  @override
  String get onboardingRecoTimeLow => 'Mało · 5 min';

  @override
  String get onboardingRecoTimeMedium => 'Średnio · 15 min';

  @override
  String get onboardingRecoTimeHigh => 'Dużo · 45 min';

  @override
  String get onboardingRecoStructureTitle => 'Chcę program z przewodnikiem';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Dodaje wielodniową ścieżkę krok po kroku.';

  @override
  String get onboardingRecoForYouLabel => 'DLA CIEBIE';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAM';

  @override
  String get onboardingRecoProgramSubtitle => 'Ścieżka z przewodnikiem';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTYNY';

  @override
  String get onboardingRecoAddAllButton => 'Dodaj wszystkie';

  @override
  String get onboardingRecoSkip => 'Na razie pomiń';

  @override
  String get onboardingPersonaHeaderLabel => 'WYBÓR TOŻSAMOŚCI';

  @override
  String get onboardingPersonaTitle => 'Kim jesteś?';

  @override
  String get onboardingPersonaSubtitle =>
      'Twój wybór dostosuje LifeOS do Ciebie — wpłynie na panele, domyślne cele i sugestie AI.';

  @override
  String get onboardingPersonaConfirmEmpty => 'WYBIERZ TOŻSAMOŚĆ';

  @override
  String get onboardingPersonaConfirmSelected =>
      'POTWIERDZAM SWOJĄ TOŻSAMOŚĆ →';

  @override
  String get onboardingPersonaAthleteTitle => 'Sportowiec';

  @override
  String get onboardingPersonaAthleteTagline => 'Wyniki, regeneracja, trening';

  @override
  String get onboardingPersonaProfessionalTitle => 'Pracownik';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Produktywność, finanse, równowaga';

  @override
  String get onboardingPersonaStudentTitle => 'Osoba ucząca się';

  @override
  String get onboardingPersonaStudentTagline => 'Nauka, fiszki, skupienie';

  @override
  String get onboardingPersonaParentTitle => 'Rodzic';

  @override
  String get onboardingPersonaParentTagline => 'Rodzina, rutyna, planowanie';

  @override
  String get onboardingPersonaRetireeTitle => 'Osoba na emeryturze';

  @override
  String get onboardingPersonaRetireeTagline => 'Zdrowie, kontakty, hobby';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Przedsiębiorca';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, wskaźniki, rozwój';

  @override
  String get onboardingPersonaCustomTitle => 'Własna';

  @override
  String get onboardingPersonaCustomTagline =>
      'Wszystkie panele włączone, konfigurujesz samodzielnie';

  @override
  String get onboardingHealthAppBarTitle => 'Profil zdrowia';

  @override
  String get onboardingHealthStep1Title => 'Podstawowe informacje';

  @override
  String get onboardingHealthStep1Desc =>
      'Potrzebujemy ich do dokładnego obliczenia BMR i TDEE.';

  @override
  String get onboardingHealthFillAllError => 'Uzupełnij wszystkie pola';

  @override
  String get onboardingHealthGenderMale => 'Mężczyzna';

  @override
  String get onboardingHealthGenderFemale => 'Kobieta';

  @override
  String get onboardingHealthFieldAge => 'Wiek';

  @override
  String get onboardingHealthFieldHeight => 'Wzrost';

  @override
  String get onboardingHealthFieldWeight => 'Masa ciała';

  @override
  String get onboardingHealthStep2Title => 'Historia medyczna';

  @override
  String get onboardingHealthStep2Desc =>
      'Czy masz obecnie choroby, alergie lub przyjmujesz leki?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'Dodaj informację medyczną (opcjonalnie)';

  @override
  String get onboardingHealthStep3Title => 'Główny cel';

  @override
  String get onboardingHealthStep3Desc => 'Co chcesz osiągnąć?';

  @override
  String get onboardingHealthGoalCut => 'Redukcja tkanki tłuszczowej';

  @override
  String get onboardingHealthGoalBulk => 'Zwiększenie masy';

  @override
  String get onboardingHealthGoalMaintain => 'Utrzymanie';

  @override
  String get onboardingHealthGoalRecomp => 'Rekompozycja';

  @override
  String get onboardingHealthStep4Title => 'Poziom aktywności';

  @override
  String get onboardingHealthStep4Desc =>
      'Jaki jest Twój przeciętny poziom aktywności?';

  @override
  String get onboardingHealthActivitySedentary => 'Siedzący (1,2)';

  @override
  String get onboardingHealthActivityLight => 'Lekki (1,375)';

  @override
  String get onboardingHealthActivityModerate => 'Umiarkowany (1,55)';

  @override
  String get onboardingHealthActivityActive => 'Aktywny (1,725)';

  @override
  String get onboardingHealthStep5Title => 'Preferowana dieta';

  @override
  String get onboardingHealthStep5Desc => 'Jak wolisz rozłożyć makroskładniki?';

  @override
  String get onboardingHealthDietBalanced => 'Zbilansowana';

  @override
  String get onboardingHealthDietHighProtein => 'Wysokobiałkowa';

  @override
  String get onboardingHealthDietLowCarb => 'Niskowęglowodanowa';

  @override
  String get onboardingHealthStep6Title => 'Podział treningów';

  @override
  String get onboardingHealthStep6Desc =>
      'Określ tygodniowy podział treningów.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Szkic podziału… Na razie naciśnij Dalej.';

  @override
  String get onboardingHealthStep7Title => 'Kreator ćwiczeń';

  @override
  String get onboardingHealthStep7Desc => 'Wybierz ćwiczenia na każdy dzień.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Utwórz rutynę… Naciśnij Dalej, aby przejść do cardio';

  @override
  String get onboardingHealthStep8Title => 'Cel cardio';

  @override
  String get onboardingHealthStep8Desc => 'Docelowa liczba minut tygodniowo.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Minuty / tydzień';

  @override
  String get onboardingHealthStep9Title => 'Cel nawodnienia';

  @override
  String get onboardingHealthStep9Desc => 'Zalecamy 35 ml na kg masy ciała.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / dzień';

  @override
  String get onboardingHealthStep10Title => 'Cel snu';

  @override
  String get onboardingHealthStep10Desc => 'Celuj w 7–9 godzin na noc.';

  @override
  String get onboardingHealthFieldHours => 'Godziny';

  @override
  String get onboardingHealthStep11Title => 'Sprawdź i utwórz profil';

  @override
  String get onboardingHealthStep11Desc => 'Oto obliczone wartości wyjściowe.';

  @override
  String get onboardingHealthSummaryGoal => 'Cel';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Docelowe kalorie';

  @override
  String get onboardingHealthSummaryProtein => 'Białko';

  @override
  String get onboardingHealthSummaryFat => 'Tłuszcz';

  @override
  String get onboardingHealthSummaryCarbs => 'Węglowodany';

  @override
  String get onboardingHealthSubmitBuilding => 'Tworzenie…';

  @override
  String get onboardingHealthSubmitButton => 'Zakończ konfigurację';

  @override
  String get onboardingWizardBack => 'Wstecz';

  @override
  String get onboardingFinanceAppBarTitle => 'Konfiguracja finansów';

  @override
  String get onboardingFinanceSkip => 'Pomiń';

  @override
  String get onboardingFinanceStep1Title => 'Rodzaj przychodu';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Skąd pochodzi Twój główny przychód?';

  @override
  String get onboardingFinanceIncomeSalary => 'Wynagrodzenie';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Samozatrudnienie';

  @override
  String get onboardingFinanceIncomeMixed => 'Mieszany';

  @override
  String get onboardingFinancePayFreqLabel => 'CZĘSTOTLIWOŚĆ WYPŁAT';

  @override
  String get onboardingFinancePayWeekly => 'Co tydzień';

  @override
  String get onboardingFinancePayBiweekly => 'Co dwa tygodnie';

  @override
  String get onboardingFinancePayMonthly => 'Co miesiąc';

  @override
  String get onboardingFinanceStep2Title => 'Kwoty miesięczne';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Wpisz przybliżone kwoty miesięczne.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Miesięczny przychód';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Miesięczne stałe wydatki';

  @override
  String get onboardingFinanceDailyNetBudget => 'Dzienny budżet netto';

  @override
  String get onboardingFinanceStep3Title => 'Zobowiązania';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Czy masz aktualne zadłużenie lub stałe zobowiązania?';

  @override
  String get onboardingFinanceDebtNo => 'Brak zadłużenia';

  @override
  String get onboardingFinanceDebtYes => 'Mam zadłużenie';

  @override
  String get onboardingFinanceObligationLabel => 'POZIOM ZOBOWIĄZAŃ';

  @override
  String get onboardingFinanceLevelLow => 'Niski';

  @override
  String get onboardingFinanceLevelMedium => 'Średni';

  @override
  String get onboardingFinanceLevelHigh => 'Wysoki';

  @override
  String get onboardingFinanceStep4Title => 'Profil ryzyka';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Jak dobrze tolerujesz ryzyko inwestycyjne?';

  @override
  String get onboardingFinanceRiskConservative => 'Ostrożny';

  @override
  String get onboardingFinanceRiskBalanced => 'Zrównoważony';

  @override
  String get onboardingFinanceRiskAggressive => 'Agresywny';

  @override
  String get onboardingFinanceHorizonLabel => 'HORYZONT INWESTYCYJNY';

  @override
  String get onboardingFinanceHorizonShort => 'Krótki (poniżej 2 lat)';

  @override
  String get onboardingFinanceHorizonMedium => 'Średni (2–5 lat)';

  @override
  String get onboardingFinanceHorizonLong => 'Długi (5 lat lub więcej)';

  @override
  String get onboardingFinanceStep5Title => 'Portfel';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'Jeśli chcesz, dodaj posiadane aktywa. Możesz pominąć ten krok.';

  @override
  String get onboardingFinanceAddAsset => 'Dodaj aktywo';

  @override
  String get onboardingFinanceStep6Title => 'Cele oszczędnościowe';

  @override
  String get onboardingFinanceStep6Subtitle => 'Ustal swoje cele finansowe.';

  @override
  String get onboardingFinanceSavingsRate => 'Stopa oszczędzania';

  @override
  String get onboardingFinanceEmergencyFund => 'Fundusz awaryjny';

  @override
  String get onboardingFinanceMonthlySavings => 'Miesięczne oszczędności';

  @override
  String get onboardingFinanceEmergencyFundTarget =>
      'Docelowy fundusz awaryjny';

  @override
  String get onboardingFinanceStep7Title => 'Sprawdź i utwórz';

  @override
  String get onboardingFinanceStep7Subtitle =>
      'Twoje środowisko finansowe jest gotowe.';

  @override
  String get onboardingFinanceSubmitButton => 'Zakończ konfigurację';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Rodzaj przychodu';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Częstotliwość wypłat';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Stałe wydatki';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Profil ryzyka';

  @override
  String get onboardingFinanceSummaryHorizon => 'Horyzont';

  @override
  String get onboardingFinanceSummaryAssets => 'Aktywa';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Docelowe oszczędności';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Dodaj aktywo';

  @override
  String get onboardingFinanceAssetFieldType => 'Rodzaj';

  @override
  String get onboardingFinanceAssetFieldName => 'Nazwa (opcjonalnie)';

  @override
  String get onboardingFinanceDialogCancel => 'Anuluj';

  @override
  String get onboardingFinanceDialogAdd => 'Dodaj';

  @override
  String get routinesTopBarTitle => 'Moje rutyny';

  @override
  String get routinesNewFab => 'Nowa rutyna';

  @override
  String get routinesModuleAll => 'Wszystkie';

  @override
  String get routinesModuleHealth => 'Zdrowie';

  @override
  String get routinesModuleLife => 'Życie';

  @override
  String get routinesModuleEducation => 'Edukacja';

  @override
  String get routinesModuleFinance => 'Finanse';

  @override
  String get routinesActiveHeading => 'Aktywne rutyny';

  @override
  String get routinesSearchHint => 'Szukaj rutyn…';

  @override
  String get routinesNoFilterMatch => 'Żadna rutyna nie pasuje do filtrów';

  @override
  String get routinesEmptyTitle => 'Nie masz jeszcze rutyn';

  @override
  String get routinesEmptySubtitle =>
      'Wybierz rutynę z biblioteki szablonów lub utwórz własną od podstaw.';

  @override
  String get routinesBrowseTemplates => 'Przeglądaj szablony';

  @override
  String get routinesDeleteDialogTitle => 'Usunąć rutynę?';

  @override
  String get routinesCancel => 'Anuluj';

  @override
  String get routinesDelete => 'Usuń';

  @override
  String get routinesGentleStreakTooltip =>
      'Łagodna seria: dozwolone 1 pominięcie';

  @override
  String get routinesCompleteTodayTooltip => 'Ukończ dzisiejszy dzień';

  @override
  String get routinesDetailTopBarTitle => 'Rutyna';

  @override
  String get routinesPillCritical => 'Krytyczna';

  @override
  String get routinesPillGentleStreak => 'Łagodna seria';

  @override
  String get routinesPillStrictStreak => 'Ścisła seria';

  @override
  String get routinesHeatmapSectionLabel => 'OSTATNIE 12 TYGODNI';

  @override
  String get routinesConsistencySectionLabel => 'REGULARNOŚĆ · ŚREDNIA Z 7 DNI';

  @override
  String get routinesEditButton => 'Edytuj';

  @override
  String get routinesCompleteTodayButton => 'Ukończ dzisiejszy dzień';

  @override
  String get routinesDeleteRoutineButton => 'Usuń rutynę';

  @override
  String get routinesTemplateSourceLabel => 'ŹRÓDŁO SZABLONU';

  @override
  String get routinesIdentityLabel => 'TOŻSAMOŚĆ · DLACZEGO';

  @override
  String get routinesNotesLabel => 'NOTATKI';

  @override
  String get routinesConsistencyChartEmpty =>
      'Wykres regularności pojawi się tutaj po kilku ukończonych dniach.';

  @override
  String get routinesBuilderEditTopBar => 'Edytuj';

  @override
  String get routinesBuilderNewTopBar => 'Nowa rutyna';

  @override
  String get routinesBuilderEditHeading => 'Edytuj rutynę';

  @override
  String get routinesBuilderNewHeading => 'Rutyna od podstaw';

  @override
  String get routinesBuilderEditSubtitle =>
      'Zaktualizuj pola tej rutyny. Dotychczasowe wykonania zostaną zachowane.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Dodaj własną rutynę zamiast szablonu. Wszystko na jednym ekranie.';

  @override
  String get routinesBuilderNameLabel => 'Nazwa';

  @override
  String get routinesBuilderNameHint => 'Np. 10 min porannej medytacji';

  @override
  String get routinesBuilderIdentityLabel =>
      'Tożsamość · Dlaczego (opcjonalnie)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Kim stajesz się dzięki tej rutynie? Nawyki oparte na tożsamości utrzymują się dłużej.';

  @override
  String get routinesBuilderIdentityHint =>
      'Np. chcę być zdrową i zdyscyplinowaną osobą';

  @override
  String get routinesBuilderTrackTypeLabel => 'Jak chcesz to śledzić?';

  @override
  String get routinesKindCheckbox => 'Zaznaczenie';

  @override
  String get routinesKindQuantity => 'Liczba';

  @override
  String get routinesKindDuration => 'Czas trwania (min)';

  @override
  String get routinesKindTargetByDate => 'Do daty';

  @override
  String get routinesKindAvoid => 'Rezygnacja';

  @override
  String get routinesHealthSourceSteps => 'Kroki';

  @override
  String get routinesHealthSourceSleep => 'Sen';

  @override
  String get routinesHealthSourceWorkout => 'Trening';

  @override
  String get routinesModuleLifeChip => 'Życie';

  @override
  String get routinesWeekdayMon => 'Pon.';

  @override
  String get routinesWeekdayTue => 'Wt.';

  @override
  String get routinesWeekdayWed => 'Śr.';

  @override
  String get routinesWeekdayThu => 'Czw.';

  @override
  String get routinesWeekdayFri => 'Pt.';

  @override
  String get routinesWeekdaySat => 'Sob.';

  @override
  String get routinesWeekdaySun => 'Niedz.';

  @override
  String get routinesBuilderNotFoundSnack => 'Nie znaleziono rutyny';

  @override
  String get routinesBuilderNameRequiredSnack => 'Rutyna musi mieć nazwę';

  @override
  String get routinesBuilderPickDaySnack => 'Wybierz co najmniej jeden dzień';

  @override
  String get routinesAvoidExplainer =>
      'Rutyna rezygnacji: unikasz czegoś, czego nie chcesz robić (alkoholu, ekranów, palenia…). Oznaczaj każdy dzień bez tego — Twoja seria liczy „dni wolne od nawyku”.';

  @override
  String get routinesTargetHint3 => 'Cel (np. 3)';

  @override
  String get routinesUnitHintGlass => 'Jednostka (np. szklanka)';

  @override
  String get routinesDurationHint20 => 'Czas w minutach (np. 20)';

  @override
  String get routinesTargetHint5 => 'Cel (np. 5)';

  @override
  String get routinesUnitHintKg => 'Jednostka (np. kg)';

  @override
  String get routinesPickEndDate => 'Wybierz datę końcową';

  @override
  String get routinesHealthAutoLabel =>
      'Automatyczne wykonanie z danych Zdrowia (opcjonalnie)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect automatycznie oznacza tę rutynę po przekroczeniu 7000 kroków dziennie. Prośba o uprawnienie pojawi się na urządzeniu.';

  @override
  String get routinesHealthSleepExplainer =>
      'Ta rutyna jest wykonywana automatycznie, gdy nocny sen przekroczy 6 godzin (360 min). Prośba o uprawnienie pojawi się na urządzeniu.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'Ta rutyna jest wykonywana automatycznie, gdy danego dnia zapisano trening. Prośba o uprawnienie pojawi się na urządzeniu.';

  @override
  String get routinesAreaLabel => 'Który obszar?';

  @override
  String get routinesFrequencyLabel => 'Częstotliwość';

  @override
  String get routinesFreqDailySegment => 'Codziennie';

  @override
  String get routinesFreqSpecificDaysSegment => 'Wybrane dni';

  @override
  String get routinesDescriptionLabel => 'Opis (opcjonalnie)';

  @override
  String get routinesDescriptionHint => 'Np. codziennie zaraz po przebudzeniu';

  @override
  String get routinesReminderLabel => 'Przypomnienie';

  @override
  String get routinesReminderNone => 'Brak przypomnienia (dodaj)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Zwykle zapisujesz około $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Użyj';

  @override
  String get routinesCriticalLabel => 'Krytyczna rutyna';

  @override
  String get routinesCriticalSub =>
      'Pominięcie tej rutyny daje dniowi ocenę „częściowo wykonany”';

  @override
  String get routinesGentleStreakLabel => 'Łagodna seria';

  @override
  String get routinesGentleStreakSub =>
      'Włączona: 1 pominięcie dozwolone. Wyłączona: ścisła — jedno opuszczenie zeruje serię.';

  @override
  String get routinesSaveChangesButton => 'Zapisz zmiany';

  @override
  String get routinesSaveRoutineButton => 'Zapisz rutynę';

  @override
  String get routinesInsightsTopBar => 'Spostrzeżenia';

  @override
  String get routinesInsightsEmpty =>
      'Nie ma jeszcze rutyn. Spostrzeżenia pojawią się po dodaniu i wykonaniu kilku rutyn.';

  @override
  String get routinesInsightsHeading => 'Spostrzeżenia o rutynach';

  @override
  String get routinesStatActive => 'Aktywne rutyny';

  @override
  String get routinesStatTotalCompletions => 'Łączna liczba wykonań';

  @override
  String get routinesStatLast30 => 'Ostatnie 30 dni';

  @override
  String get routinesStatConsistency => 'Regularność';

  @override
  String get routinesInsightMostConsistent => 'Najbardziej regularna rutyna';

  @override
  String get routinesInsightStrongestWeekday => 'Twój najmocniejszy dzień';

  @override
  String get routinesModuleBreakdownLabel => 'PODZIAŁ WEDŁUG MODUŁÓW';

  @override
  String get routinesHealthSectionLabel => 'ZDROWIE';

  @override
  String get routinesHealthSyncDescription =>
      'Odczytuje kroki, sen i treningi z Apple Health / Health Connect i automatycznie wykonuje pasujące rutyny. Prośba o uprawnienie pojawi się na urządzeniu.';

  @override
  String get routinesHealthSyncFailed =>
      'Nie udało się odczytać danych zdrowotnych — potrzebne jest uprawnienie na urządzeniu.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Nie znaleziono pasujących danych zdrowotnych do wykonania rutyn.';

  @override
  String get routinesHealthSyncBusy => 'Synchronizowanie…';

  @override
  String get routinesHealthSyncButton => 'Synchronizuj z danymi zdrowotnymi';

  @override
  String get routinesValueCheckInEnterValue => 'Wpisz dzisiejszą wartość';

  @override
  String get routinesValueCheckInValueHint => 'Wartość';

  @override
  String get routinesValueCheckInNoteHint => 'Notatka (opcjonalnie)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Wpisz prawidłową liczbę';

  @override
  String get routinesValueCheckInCancel => 'Anuluj';

  @override
  String get routinesSaveButton => 'Zapisz';

  @override
  String get routinesTodaySectionLabel => 'MOJE RUTYNY';

  @override
  String get routinesTodaySeeAll => 'Zobacz wszystkie';

  @override
  String get routinesTodayEmptyTitle => 'Nie masz jeszcze rutyn';

  @override
  String get routinesTodayEmptySubtitle =>
      'Wybierz rutynę z biblioteki szablonów lub utwórz własną';

  @override
  String get routinesTodayGentleStreakTooltip => 'Łagodna seria';

  @override
  String get routinesTodayCompleteTooltip => 'Ukończ';

  @override
  String get routinesMonthJan => 'Sty';

  @override
  String get routinesMonthFeb => 'Lut';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Kwi';

  @override
  String get routinesMonthMay => 'Maj';

  @override
  String get routinesMonthJun => 'Cze';

  @override
  String get routinesMonthJul => 'Lip';

  @override
  String get routinesMonthAug => 'Sie';

  @override
  String get routinesMonthSep => 'Wrz';

  @override
  String get routinesMonthOct => 'Paź';

  @override
  String get routinesMonthNov => 'Lis';

  @override
  String get routinesMonthDec => 'Gru';

  @override
  String get settingsTopBarTitle => 'Ustawienia';

  @override
  String get settingsHeroTitle => 'Ja.';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsRowIdentityTitle => 'Twoja tożsamość';

  @override
  String get settingsRowIdentitySub => 'Dane biometryczne, cele, godziny snu';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Zarchiwizowane kategorie';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Zobacz i przywróć zarchiwizowane elementy';

  @override
  String get settingsRowMentorPersonaTitle => 'Osobowość mentora';

  @override
  String get settingsRowMentorPersonaSub => 'Wybierz ton wskazówek AI';

  @override
  String get settingsRowAiMemoryTitle => 'Pamięć AI';

  @override
  String get settingsRowAiMemorySub => 'Informacje, które AI pamięta o Tobie';

  @override
  String get settingsRowRoutinesTitle => 'Moje rutyny';

  @override
  String get settingsRowRoutinesSub =>
      'Przeglądaj, wykonuj i edytuj aktywne rutyny';

  @override
  String get settingsRowInsightsTitle => 'Spostrzeżenia';

  @override
  String get settingsRowInsightsSub =>
      'Regularność, najbardziej stabilna rutyna, podział według modułów';

  @override
  String get settingsRowBrainSetupTitle => 'Konfiguracja Brain';

  @override
  String get settingsRowBrainSetupSub =>
      'Dodaj do Brain profil zdrowia, obecny/docelowy obraz siebie i cele';

  @override
  String get settingsRowBrainInsightsTitle => 'Spostrzeżenia Brain';

  @override
  String get settingsRowBrainInsightsSub =>
      'Wzorce między obszarami i osobiste pytania do Brain';

  @override
  String get settingsRowZReportTitle => 'Z-Report (codzienny)';

  @override
  String get settingsRowZReportSub =>
      'Każdego wieczoru zapisuj dzień w Brain głosem lub tekstem';

  @override
  String get settingsRowBrainSettingsTitle => 'Ustawienia Brain';

  @override
  String get settingsRowBrainSettingsSub => 'Prywatność i reset Brain';

  @override
  String get settingsRowProgramsTitle => 'Programy';

  @override
  String get settingsRowProgramsSub =>
      'Programy wielodniowe — np. poranny reset w 21 dni';

  @override
  String get settingsSectionFinance => 'FINANSE';

  @override
  String get settingsRowCategoryRulesTitle => 'Automatyczne reguły kategorii';

  @override
  String get settingsRowCategoryRulesSub =>
      'Sprzedawca → przypisanie kategorii';

  @override
  String get settingsRowSubscriptionsTitle => 'Subskrypcje';

  @override
  String get settingsRowSubscriptionsSub =>
      'Śledź aktywne i nieużywane subskrypcje';

  @override
  String get settingsSectionAccount => 'KONTO';

  @override
  String get settingsRowSignInTitle => 'Zaloguj się / Zarejestruj się';

  @override
  String get settingsRowSignInSub => 'Do synchronizacji w chmurze';

  @override
  String get settingsRowSignOutTitle => 'Wyloguj się';

  @override
  String get settingsRowSignOutSub =>
      'Synchronizacja w chmurze zatrzyma się na tym urządzeniu';

  @override
  String get settingsSignOutDialogTitle => 'Wylogować się?';

  @override
  String get settingsSignOutDialogBody =>
      'Dane lokalne pozostaną na tym urządzeniu. Synchronizacja w chmurze zostanie wstrzymana do ponownego zalogowania.';

  @override
  String get settingsSignedOutSnack => 'Wylogowano.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Wylogowano na tym urządzeniu. Nie udało się potwierdzić unieważnienia sesji na serwerze.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Nie udało się usunąć danych uwierzytelniających dostawcy. Spróbuj wylogować się ponownie.';

  @override
  String get settingsRowPlansTitle => 'Plany / Zmiana planu';

  @override
  String get settingsRowPlansSub => 'Bezpłatny / Premium — opcje sklepu';

  @override
  String get settingsSectionData => 'DANE';

  @override
  String get settingsRowCategoriesTitle => 'Kategorie';

  @override
  String get settingsRowCategoriesSub =>
      'Aktywne i zarchiwizowane kategorie śledzenia';

  @override
  String get settingsRowTrackersTitle => 'Własne pomiary';

  @override
  String get settingsRowTrackersSub =>
      'Śledź dowolne rzeczy przy użyciu własnych codziennych wskaźników';

  @override
  String get settingsRowTemplateLibraryTitle => 'Biblioteka szablonów';

  @override
  String get settingsRowTemplateLibrarySub =>
      'Co najmniej 60 gotowych planów · trening, odżywianie, finanse, nawyki';

  @override
  String get settingsRowSyncNowTitle => 'Synchronizuj teraz';

  @override
  String get settingsRowSyncNowSub => 'Ręczna synchronizacja z chmurą';

  @override
  String get settingsSyncStartedSnack => 'Synchronizacja rozpoczęta.';

  @override
  String get settingsSyncDoneSnack =>
      'Synchronizacja zakończona — dane są aktualne.';

  @override
  String get settingsSyncHeldSub =>
      'Niektóre wpisy są wstrzymane — dotknij, aby sprawdzić';

  @override
  String get settingsSyncHeldDialogTitle => 'Wstrzymane wpisy';

  @override
  String get settingsSyncHeldDialogBody =>
      'To urządzenie było offline ponad 30 dni, więc część wpisów, których nie ma już na serwerze, nie została wysłana — inne urządzenie mogło je usunąć. Ponowna synchronizacja najpierw zapisuje kopię zapasową na tym urządzeniu, potem wczytuje pełny stan z serwera (serwer ma pierwszeństwo, usunięte wpisy pozostają usunięte) i ponownie wysyła niewysłane zmiany. Zmiany wpisów usuniętych gdzie indziej są odrzucane.';

  @override
  String get settingsSyncResyncAction => 'Synchronizuj ponownie';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued',
      many: '$requeued',
      few: '$requeued',
      one: '$requeued',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded',
      many: '$discarded',
      few: '$discarded',
      one: '$discarded',
    );
    return 'Ponowna synchronizacja zakończona. Ponownie wysłane zmiany: $_temp0, odrzucone, bo wpis usunięto gdzie indziej: $_temp1. Kopia zapasowa zostaje na tym urządzeniu.';
  }

  @override
  String get syncBackupsTitle => 'Kopie synchronizacji';

  @override
  String get syncBackupsIntro =>
      'Przed każdą ponowną synchronizacją niewysłane zmiany i wstrzymane wpisy są zapisywane na tym urządzeniu. Przywracanie zapisuje je z powrotem i wysyła ponownie; kopia zostaje.';

  @override
  String get syncBackupsEmpty =>
      'Brak kopii. Pierwsza pojawi się tutaj przy pierwszej ponownej synchronizacji.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '$when · wpisy: $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count więcej';
  }

  @override
  String get syncBackupsRestoreAction => 'Przywróć';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored',
      many: '$restored',
      few: '$restored',
      one: '$restored',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      many: '$skipped',
      few: '$skipped',
      one: '$skipped',
    );
    return 'Przywrócone wpisy: $_temp0, pominięte: $_temp1 (usunięte na stałe lub bez pomiaru).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Przywrócenie nadpisze bieżącą wersję tych wpisów na tym urządzeniu, a po synchronizacji także na Twoich innych urządzeniach. Kontynuować?';

  @override
  String get settingsSyncBackupsRowTitle => 'Kopie synchronizacji';

  @override
  String get settingsSyncBackupsRowSub =>
      'Wpisy zapisane przed ponowną synchronizacją';

  @override
  String get settingsSyncQuotaSnack =>
      'Pamięć w chmurze jest pełna. Nowe wpisy i dłuższe zmiany zostają tylko na tym urządzeniu. Aby zwolnić miejsce, trwale usuń kategorie w sekcji Centrum archiwum. Zmiany z innych urządzeń nadal docierają.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Jeden wpis jest za duży, aby go zsynchronizować. Zostaje na tym urządzeniu i nie wstrzymuje pozostałych.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Chmura pełna: nowe wpisy zostają na tym urządzeniu';

  @override
  String get settingsSyncPausedSub =>
      'Synchronizacja jest u nas wstrzymana. Twoje dane są bezpieczne na tym urządzeniu';

  @override
  String get settingsSyncPausedSnack =>
      'Synchronizacja jest u nas na jakiś czas wstrzymana. Twoje dane są bezpieczne na tym urządzeniu i nic nie zginęło. Później wznowi się sama.';

  @override
  String get syncReviewTitle => 'Zmienione na dwóch urządzeniach';

  @override
  String syncReviewRowSub(int count) {
    return 'Do obejrzenia: $count';
  }

  @override
  String get syncReviewIntro =>
      'Dwa Twoje urządzenia zmieniły ten sam wpis albo to urządzenie nie mogło odczytać własnej wersji. Wersja, która się liczy, jest pierwsza. Druga zostaje tutaj i znika 30 dni po tym, jak ją zobaczysz.';

  @override
  String get syncReviewClock =>
      'O tym, co jest późniejsze, decydują zegary urządzeń. Jeśli jeden się myli, może liczyć się niewłaściwa wersja.';

  @override
  String get syncReviewSeenBefore => 'Już obejrzane';

  @override
  String get syncReviewMore =>
      'Obie wersje różnią się też czymś, czego tu nie widać, na przykład ikoną, kolorem lub częstotliwością.';

  @override
  String get syncReviewEmpty => 'Nie ma nic do obejrzenia.';

  @override
  String get syncReviewCounts => 'Ta wersja się liczy';

  @override
  String get syncReviewOther => 'Ta wersja się nie liczy';

  @override
  String get syncReviewThisDevice => 'To urządzenie';

  @override
  String get syncReviewOtherDevice => 'Drugie urządzenie';

  @override
  String get syncReviewDeleted => 'Usunięto';

  @override
  String get syncReviewSeen => 'Widzę, zamknij';

  @override
  String syncReviewDropped(int count) {
    return 'Starsze wersje, których już nie ma, bo lista była pełna: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'Zapisane w nowszej wersji LifeOS: $count. Zaktualizuj aplikację, aby je zobaczyć.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Nie udało się odczytać: $count. Pozostają na serwerze; spróbujemy ponownie.';
  }

  @override
  String get syncRefusedNotYours =>
      'Wpisy z innego konta nie zostały pokazane.';

  @override
  String get syncUpdateAppSnack =>
      'Synchronizacja zakończona. Niektóre wpisy wymagają nowszej wersji LifeOS: zaktualizuj aplikację.';

  @override
  String get settingsRowExportTitle => 'Eksport';

  @override
  String get settingsRowExportSub => 'Pobierz JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'Raport dla lekarza (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Udostępnij przejrzyste podsumowanie danych zdrowotnych';

  @override
  String get doctorReportPeriodTitle => 'Okres raportu';

  @override
  String get doctorReportPeriod7 => 'Ostatnie 7 dni';

  @override
  String get doctorReportPeriod30 => 'Ostatnie 30 dni';

  @override
  String get doctorReportPeriod90 => 'Ostatnie 90 dni';

  @override
  String get doctorReportNote =>
      'PDF jest generowany po angielsku, aby ułatwić udostępnianie specjalistom medycznym. Nic nie opuszcza urządzenia, chyba że samodzielnie wybierzesz udostępnienie.';

  @override
  String get doctorReportGenerate => 'Wygeneruj i udostępnij';

  @override
  String get settingsRowBackupTitle => 'Kopia zapasowa';

  @override
  String get settingsRowBackupSub => 'Lokalna częściowa kopia zapasowa';

  @override
  String get settingsRowArchiveTitle => 'Archiwum';

  @override
  String get settingsRowArchiveSub => 'Wszystkie raporty miesięczne';

  @override
  String get settingsSectionDiagnostics => 'DIAGNOSTYKA';

  @override
  String get settingsRowDiagnosticsTitle => 'Diagnostyka';

  @override
  String get settingsRowDiagnosticsSub =>
      'Logi stanu aplikacji, raporty awarii';

  @override
  String get settingsRowHealthLogsTitle => 'Logi działania';

  @override
  String get settingsRowHealthLogsSub => 'Szczegółowy dziennik stanu aplikacji';

  @override
  String get settingsRowPrivacyTitle => 'Prywatność';

  @override
  String get settingsRowPrivacySub =>
      'Kontrola danych i opcjonalne raporty awarii';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Polityka prywatności';

  @override
  String get settingsRowPrivacyPolicySub => 'Wykorzystanie danych, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'Warunki korzystania';

  @override
  String get settingsRowTermsSub => 'Warunki usługi, zasady subskrypcji';

  @override
  String get settingsSectionAccountActions => 'DZIAŁANIA NA KONCIE';

  @override
  String get settingsRowDeleteAccountTitle => 'Trwale usuń moje konto';

  @override
  String get settingsRowDeleteAccountSub =>
      'Zleca usunięcie online i usuwa dane tego konta na tym urządzeniu.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Osobisty system zarządzania życiem z priorytetem pracy offline.';

  @override
  String get settingsDeleteDialogTitle => 'Usuń konto';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => 'Usunięcie konta spowoduje:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Aplikacja prosi nasz serwer o usunięcie Twojego konta online i zsynchronizowanych wpisów. Dopiero gdy serwer potwierdzi usunięcie, aplikacja usuwa dane tego konta na tym urządzeniu; obszar gościa i inne konta na tym telefonie zostają. Jeśli nikt inny nie ma danych na telefonie, wszystko na nim zostaje usunięte, a aplikacja zaczyna od konfiguracji. Jeśli aplikacja nie może tego sprawdzić, usuwa tylko dane tego konta. Pliki ze starszych wersji aplikacji, które nie należą do żadnego konta, zostają, dopóki ktoś inny korzysta z telefonu. Jeśli usuwanie się nie powiedzie lub nie da się go potwierdzić, na tym urządzeniu nie zostanie usunięty żaden zapis (klucze, które sam(a) wpisałeś(-aś) dla zewnętrznych usług danych, są usuwane najpierw); zobaczysz, co nadal jest, i możesz spróbować ponownie.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Jeśli masz aktywną subskrypcję, musisz ją osobno anulować w App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Tej operacji nie można cofnąć.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Aby potwierdzić, wpisz poniżej „DELETE”:';

  @override
  String get settingsCancelButton => 'Anuluj';

  @override
  String get settingsDeleteAccountButton => 'Usuń moje konto';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Nie potwierdzono usunięcia konta online';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Dane na tym urządzeniu zostały wyczyszczone. Nie udało się potwierdzić usunięcia konta online i danych w chmurze; mogą nadal istnieć. Zaloguj się ponownie, aby zlecić usunięcie, lub skontaktuj się z pomocą, korzystając z danych w polityce prywatności.';

  @override
  String get settingsAccountDeletedSnack =>
      'Twoje konto zostało usunięte. Wylogowywanie…';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Nie udało się usunąć konta: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Zamknij';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => 'Finanse';

  @override
  String get settingsDomainLife => 'Życie';

  @override
  String get settingsDomainHealth => 'Zdrowie';

  @override
  String get settingsDomainVehicle => 'Pojazd';

  @override
  String get settingsDomainCalendar => 'Kalendarz';

  @override
  String get settingsDomainEducation => 'Edukacja';

  @override
  String get settingsMemoryHero => 'Co pamięta AI.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'ZAPISANE INFORMACJE: $_temp0';
  }

  @override
  String get settingsMemoryComposerHint => 'Dodaj nową informację…';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Nie udało się potwierdzić zapisu. Wpisany tekst nie został wyczyszczony.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Nie udało się potwierdzić usunięcia.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Zapiszę tekst bez zmian, bez kategorii.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Wszystkie · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Zdrowie · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finanse · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Edukacja · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Życie · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Pojazd · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'To Twoje zapisane notatki. Możesz je tutaj dodawać i usuwać.';

  @override
  String get settingsMemoryCategoriesTitle => 'Czego może się uczyć pamięć';

  @override
  String get settingsMemoryCategoriesSub =>
      'Uczy się z potwierdzonych wpisów. Wyłączenie kategorii usuwa to, czego się z niej nauczyła.';

  @override
  String get settingsMemoryCategoryRelationships => 'Relacje';

  @override
  String get settingsMemoryLearning => 'Ucz się z moich wpisów';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Bez odpowiedzi: pamięć niczego się z tej kategorii nie uczy, dopóki jej nie włączysz.';

  @override
  String get settingsMemoryReset => 'Resetuj pamięć';

  @override
  String get settingsMemoryResetConfirm =>
      'Zapomnieć wszystko, co zapisała pamięć? Wyuczone wzorce nie wrócą same.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Wyuczone z Twoich wpisów · usuwane, gdy te wpisy zostaną usunięte';

  @override
  String get mentorNoticeTitle => 'Twój mentor';

  @override
  String get mentorNoticeBody =>
      'Jest obserwacja na podstawie Twoich wpisów. Otwórz aplikację i zajrzyj do sekcji „Spostrzeżenia”.';

  @override
  String get settingsMentorNoticeTitle => 'Powiadomienie mentora';

  @override
  String get settingsMentorNoticeSub =>
      'Krótka notatka, gdy jest obserwacja na podstawie potwierdzonych wpisów. Obserwację i jej źródło przeczytasz w aplikacji. Bez podstawy nic nie jest wysyłane. Jeśli wybierzesz „Codziennie” i masz przypomnienie o rutynie, przychodzi w nim, a nie osobno.';

  @override
  String get settingsMentorNoticeDaily => 'Codziennie';

  @override
  String get settingsMentorNoticeWeekly => 'Co tydzień';

  @override
  String get settingsMentorNoticeOff => 'Wyłączone';

  @override
  String get mentorAskSectionLabel => 'ZAPYTAJ SWOJE WPISY';

  @override
  String get mentorAskHelper =>
      'Odpowiedzi pochodzą tylko z potwierdzonych wpisów, ze źródłem poniżej. Działa offline.';

  @override
  String get mentorAskHint => 'np. jak idzie mój sen?';

  @override
  String get mentorAskButton => 'Zapytaj';

  @override
  String mentorAnswerMetric(
    String label,
    String recent,
    int recentDays,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays',
      many: '$recentDays',
      few: '$recentDays',
      one: '$recentDays',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      many: '$baselineDays',
      few: '$baselineDays',
      one: '$baselineDays',
    );
    return '$label: średnio $recent w ostatnich 7 dniach (dni z wpisami: $_temp0), $baseline w poprzednich 30 dniach (dni z wpisami: $_temp1).';
  }

  @override
  String mentorAnswerMetricRecentOnly(
    String label,
    String recent,
    int recentDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      recentDays,
      locale: localeName,
      other: '$recentDays',
      many: '$recentDays',
      few: '$recentDays',
      one: '$recentDays',
    );
    return '$label: średnio $recent w ostatnich 7 dniach (dni z wpisami: $_temp0); brak wcześniejszych danych do porównania.';
  }

  @override
  String mentorAnswerMetricBaselineOnly(
    String label,
    String baseline,
    int baselineDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      many: '$baselineDays',
      few: '$baselineDays',
      one: '$baselineDays',
    );
    return '$label: brak wpisów w ostatnich 7 dniach; średnio $baseline w poprzednich 30 dniach (dni z wpisami: $_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: brak wpisów w ostatnich 37 dniach.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Źródło: Twoje wpisy (liczba dni: $_temp0). Wzorzec to nie przyczyna.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Nie powiązałem pytania z Twoimi wpisami. Masz wpisy dla: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Nie ma jeszcze wpisów, by odpowiedzieć.';

  @override
  String get peopleSuggestLabel => 'Połącz z kartą osoby (opcjonalnie)';

  @override
  String get peopleTitle => 'Osoby';

  @override
  String get peopleSettingsSub => 'Karty osób, tylko na tym urządzeniu';

  @override
  String get peopleIntro =>
      'Gdy piszesz o kimś, możesz połączyć tę osobę z kartą na ekranie potwierdzenia. Karty zostają na tym urządzeniu i nigdy nie są wysyłane.';

  @override
  String get peopleEmpty => 'Brak kart osób.';

  @override
  String get peopleOff =>
      'Relacje są wyłączone w ustawieniach pamięci, więc karty osób są ukryte i nie są proponowane imiona.';

  @override
  String peopleMentionCount(int count) {
    return 'Wzmianki: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Ostatnio: $date';
  }

  @override
  String get peopleDeleteTitle => 'Usunąć tę kartę?';

  @override
  String get peopleDeleteBody =>
      'Karta i jej powiązania zostaną usunięte. Twoje notatki zostają.';

  @override
  String get relatedRecordsTitle => 'Powiązane wpisy';

  @override
  String onThisDayTitle(String date) {
    return 'ROK TEMU DZIŚ · $date';
  }

  @override
  String get onThisDaySource => 'Źródło: Twoje potwierdzone wpisy z tego dnia.';

  @override
  String get onThisDayShowFeelings => 'Pokaż moje samopoczucie z tego dnia';

  @override
  String memoryAddedLine(String sentence) {
    return 'Dodano do pamięci: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Cofnij';

  @override
  String memoryProposalLine(String sentence) {
    return 'Zachować w pamięci? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Zachowaj';

  @override
  String get memoryProposalNo => 'Nie';

  @override
  String get memoryFactPending =>
      'Zaproponowane, nie w pamięci, dopóki tego nie zachowasz';

  @override
  String get memoryFactUnsupported =>
      'Liczby już tego nie potwierdzają · nieużywane';

  @override
  String get memoryFactKept =>
      'Wyuczone z Twoich wpisów · w pamięci, możesz to tu usunąć';

  @override
  String get memoryChatKnowsNothing =>
      'Nie dowiedziałem się jeszcze niczego o Tobie.';

  @override
  String get memoryChatKnows => 'Oto, co o Tobie wiem:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Zapomnieć to? „$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'Zmienić „$fact” na „$words”?';
  }

  @override
  String get memoryChatChoose => 'Pasuje kilka rzeczy. Którą masz na myśli?';

  @override
  String get memoryChatDone =>
      'Gotowe. Zmiana jest widoczna na ekranie pamięci.';

  @override
  String get memoryChatNotFound =>
      'Nic, co wiem, nie pasuje do tych słów. Nic się nie zmieniło.';

  @override
  String get memoryChatFailed => 'Nie udało się zapisać. Nic się nie zmieniło.';

  @override
  String get memoryChatUnchanged => 'Dobrze, nic się nie zmieniło.';

  @override
  String get memoryChatForget => 'Zapomnij';

  @override
  String get memoryChatChange => 'Zmień';

  @override
  String get settingsMentorSaveButton => 'Wybierz styl';

  @override
  String get settingsMentorSectionLabel => 'OSOBOWOŚĆ MENTORA';

  @override
  String get settingsMentorIntroQuote =>
      'Wybierz ton. Poniższe przykłady pokazują poszczególne style.';

  @override
  String get settingsMentorPersonaCalmName => 'Spokojny trener';

  @override
  String get settingsMentorPersonaToughName => 'Wymagający trener';

  @override
  String get settingsMentorPersonaStoicName => 'Stoicki mędrzec';

  @override
  String get settingsMentorFooter =>
      'Naciśnij styl, aby go wybrać. Możesz zmienić wybór w tym miejscu.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Dane osobowe';

  @override
  String get settingsProfileFieldFullName => 'Imię i nazwisko';

  @override
  String get settingsProfileFieldEmail => 'E-mail';

  @override
  String get settingsProfileFieldBirthDate => 'Data urodzenia';

  @override
  String get settingsProfileFieldGender => 'Płeć';

  @override
  String get settingsProfileFieldHeight => 'Wzrost (cm)';

  @override
  String get settingsProfileFieldWeight => 'Masa ciała (kg)';

  @override
  String get settingsProfileGenderMale => 'Mężczyzna';

  @override
  String get settingsProfileGenderFemale => 'Kobieta';

  @override
  String get settingsProfileGenderOther => 'Inna';

  @override
  String get settingsProfileFieldBloodType => 'Grupa krwi';

  @override
  String get settingsProfileFieldChronicDiseases => 'Choroby przewlekłe';

  @override
  String get settingsProfileFieldAllergies => 'Alergie';

  @override
  String get settingsProfileAllergiesHint => 'Oddziel przecinkami';

  @override
  String get settingsProfileSectionGoals => 'Cele';

  @override
  String get settingsProfileGoalDailyCalories => 'Dzienne kalorie';

  @override
  String get settingsProfileGoalDailyWater => 'Dzienne nawodnienie';

  @override
  String get settingsProfileGoalSleep => 'Cel snu';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Ćwiczenia tygodniowo';

  @override
  String get settingsProfileGoalMonthlySavings => 'Miesięczne oszczędności';

  @override
  String get settingsProfileGoalYearlyReading => 'Czytanie rocznie';

  @override
  String get settingsProfileUnitHours => 'Godziny';

  @override
  String get settingsProfileUnitDays => 'Dni';

  @override
  String get settingsProfileUnitBooks => 'Książki';

  @override
  String get settingsProfileSectionPreferences => 'Preferencje';

  @override
  String get settingsProfileFieldLanguage => 'Język';

  @override
  String get settingsProfileFieldTheme => 'Motyw';

  @override
  String get settingsProfileUpdateButton => 'Zaktualizuj profil';

  @override
  String get settingsProfileUpdatedSnack => 'Profil zaktualizowany';

  @override
  String get todayDomainFinance => 'Finanse';

  @override
  String get todayDomainEducation => 'Edukacja';

  @override
  String get todayDomainLife => 'Życie';

  @override
  String get todayDomainVehicle => 'Pojazd';

  @override
  String get todayGreetingMorning => 'Dzień dobry';

  @override
  String get todayGreetingAfternoon => 'Dzień dobry';

  @override
  String get todayGreetingEvening => 'Dobry wieczór';

  @override
  String get todayGreetingNight => 'Dobranoc';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Liczba dni: $_temp0';
  }

  @override
  String get todaySectionQuickAdd => 'SZYBKIE DODAWANIE';

  @override
  String get todayQuickChipWeight => '+ Masa ciała';

  @override
  String get todayQuickChipMeal => '+ Posiłek';

  @override
  String get todayQuickChipTransaction => '+ Transakcja';

  @override
  String get todayQuickChipPomodoro => '+ Pomodoro';

  @override
  String get todayQuickChipMood => '+ Nastrój';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'DZIENNIK';

  @override
  String get todayJournalHint => 'Co dzisiaj chodzi Ci po głowie?';

  @override
  String get todayJournalSave => 'Zapisz →';

  @override
  String get todayJournalDefaultTitle => 'Dziennik';

  @override
  String get todayMonthJanuary => 'Styczeń';

  @override
  String get todayMonthFebruary => 'Luty';

  @override
  String get todayMonthMarch => 'Marzec';

  @override
  String get todayMonthApril => 'Kwiecień';

  @override
  String get todayMonthMay => 'Maj';

  @override
  String get todayMonthJune => 'Czerwiec';

  @override
  String get todayMonthJuly => 'Lipiec';

  @override
  String get todayMonthAugust => 'Sierpień';

  @override
  String get todayMonthSeptember => 'Wrzesień';

  @override
  String get todayMonthOctober => 'Październik';

  @override
  String get todayMonthNovember => 'Listopad';

  @override
  String get todayMonthDecember => 'Grudzień';

  @override
  String get todayWeekdayMonday => 'Poniedziałek';

  @override
  String get todayWeekdayTuesday => 'Wtorek';

  @override
  String get todayWeekdayWednesday => 'Środa';

  @override
  String get todayWeekdayThursday => 'Czwartek';

  @override
  String get todayWeekdayFriday => 'Piątek';

  @override
  String get todayWeekdaySaturday => 'Sobota';

  @override
  String get todayWeekdaySunday => 'Niedziela';

  @override
  String get todayWeekdayShortMon => 'Pon.';

  @override
  String get todayWeekdayShortTue => 'Wt.';

  @override
  String get todayWeekdayShortWed => 'Śr.';

  @override
  String get todayWeekdayShortThu => 'Czw.';

  @override
  String get todayWeekdayShortFri => 'Pt.';

  @override
  String get todayWeekdayShortSat => 'Sob.';

  @override
  String get todayWeekdayShortSun => 'Niedz.';

  @override
  String get todayTabToday => 'Dzisiaj';

  @override
  String get todayTabAreas => 'Odkrywaj';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Obszary: $_temp0';
  }

  @override
  String get discoverAskInChat => 'Zapytaj na czacie';

  @override
  String get discoverNotMedical => 'To nie jest porada medyczna.';

  @override
  String get discoverNotInvestment => 'To nie jest porada inwestycyjna.';

  @override
  String get discoverLensesTitle => 'Soczewki odkrywania';

  @override
  String get discoverLensEducationWorkTitle => 'Edukacja i praca';

  @override
  String get discoverLensLifeQuestion => 'Cele, rutyny, ważne daty';

  @override
  String get discoverLensFinanceQuestion =>
      'Gdzie trafią Twoje pieniądze w ciągu 30 dni?';

  @override
  String get discoverLensHealthQuestion =>
      'Tylko sygnały zdrowia, które włączysz';

  @override
  String get discoverLensEducationWorkQuestion => 'Twój plan skupienia i nauki';

  @override
  String get discoverLensAssetsQuestion => 'Gwarancje, polisy i konserwacja';

  @override
  String get todayTabInsights => 'Spostrzeżenia';

  @override
  String get todayTabMe => 'Ja';

  @override
  String get todayHowComputedHeader => 'SPOSÓB OBLICZANIA';

  @override
  String get todaySleepTitle => 'Sen';

  @override
  String get todaySleepManualEntryHeader => 'RĘCZNY ZAPIS SNU';

  @override
  String get todaySleepBedtime => 'Godzina położenia się';

  @override
  String get todaySleepWaketime => 'Godzina pobudki';

  @override
  String get todaySleepSol => 'Zasypianie (SOL)';

  @override
  String get todaySleepWaso => 'Czuwanie w nocy (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count min';
  }

  @override
  String get todaySleepSave => 'Zapisz dane snu';

  @override
  String get todaySaved => 'Zapisano';

  @override
  String get todaySectionLast7Days => 'OSTATNIE 7 DNI';

  @override
  String get todayStressTitle => 'Stres';

  @override
  String get todayStressFactorBreakdownHeader => 'PODZIAŁ WEDŁUG CZYNNIKÓW';

  @override
  String get todayStressManualInputsHeader => 'DANE RĘCZNE (OPCJONALNE)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'Tętno spoczynkowe (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0–100)';

  @override
  String get todayStressSave => 'Zapisz wynik stresu';

  @override
  String get todayStressFactorDefaultSuffix => ' (domyślnie)';

  @override
  String get todayDietTitle => 'Odżywianie';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'Pozostało $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'DODAJ WŁASNY PRODUKT';

  @override
  String get todayDietFoodNameHint => 'Nazwa produktu';

  @override
  String get todayAddButton => 'Dodaj';

  @override
  String get todayHydrationGoalTitle => 'Dzienny cel nawodnienia';

  @override
  String get todayHydrationTitle => 'Nawodnienie';

  @override
  String get todaySectionQuickAddShort => 'SZYBKIE DODAWANIE';

  @override
  String get todayHydrationCustomMlHint => 'Własna ilość w ml';

  @override
  String get todayHydrationTodaysLogHeader => 'DZISIEJSZE ZAPISY';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '1 wpis',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'Nie ma jeszcze zapisów.';

  @override
  String get todayMedsTitle => 'Leki i suplementy';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return 'Przyjęto $taken / $total';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'Pozostało: $count';
  }

  @override
  String get todayMedsGroupMeds => 'LEKI';

  @override
  String get todayMedsGroupSupplements => 'SUPLEMENTY';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'POMINIĘTE DZISIAJ ($count)';
  }

  @override
  String get todayMedsTaken => 'Przyjęto';

  @override
  String get todayMedsTapToTake => 'Naciśnij, aby oznaczyć przyjęcie';

  @override
  String get todayMoodTitle => 'Śledzenie nastroju';

  @override
  String get todayMoodEnergyLevel => 'Poziom energii';

  @override
  String get todayMoodAnxietyLevel => 'Poziom lęku';

  @override
  String get todayMoodEmotionsHeader => 'EMOCJE';

  @override
  String get todayMoodStressTriggersHeader => 'CZYNNIKI WYWOŁUJĄCE STRES';

  @override
  String get todayMoodGratitudeHeader => 'ZA CO CZUJESZ DZIŚ WDZIĘCZNOŚĆ?';

  @override
  String get todayMoodGratitudeHint => 'Twoja notatka wdzięczności…';

  @override
  String get todayMoodJournalNoteHeader => 'NOTATKA W DZIENNIKU';

  @override
  String get todayMoodJournalNoteHint => 'Jak minął Twój dzień…';

  @override
  String get todayMoodSelectorHeader => 'JAK SIĘ DZISIAJ CZUJESZ?';

  @override
  String get todayMoodLabelVeryBad => 'Bardzo źle';

  @override
  String get todayMoodLabelBad => 'Źle';

  @override
  String get todayMoodLabelNormal => 'Normalnie';

  @override
  String get todayMoodLabelGood => 'Dobrze';

  @override
  String get todayMoodLabelVeryGood => 'Bardzo dobrze';

  @override
  String get todayMoodSavedSnack => 'Twój nastrój został zapisany';

  @override
  String get todaySaveButton => 'Zapisz';

  @override
  String get todayCardioTitle => 'Cardio';

  @override
  String get todayCardioCustomMinutesHint => 'Własna liczba minut';

  @override
  String get todaySaveButtonAlt => 'Zapisz';

  @override
  String get todayWorkoutTitle => 'Trening';

  @override
  String get todayWorkoutRestDay => 'Dzień odpoczynku — bez treningu.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    return 'Ukończone serie: $done/$_temp0';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Seria $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Powtórzenia: $_temp0';
  }

  @override
  String get todayStretchTitle => 'Rozciąganie i mobilność';

  @override
  String get todayLifestyleTitle => 'Dziennik stylu życia';

  @override
  String get todayLifestyleCaffeine => 'Kofeina';

  @override
  String get todayLifestyleCaffeineSub => 'Filiżanki dzisiaj';

  @override
  String get todayLifestyleAlcohol => 'Alkohol';

  @override
  String get todayLifestyleAlcoholSub => 'Jednostki dzisiaj';

  @override
  String get todayLifestyleScreenTime => 'Czas przed ekranem';

  @override
  String get todayLifestyleOutdoorTime => 'Czas na świeżym powietrzu';

  @override
  String get todayLifestyleSocial => 'Kontakty społeczne';

  @override
  String get todayLifestyleSocialSub => 'Ważne relacje';

  @override
  String get todayLifestyleStressLevel => 'Poziom stresu';

  @override
  String get todayLifestyleStressCalm => 'Spokój';

  @override
  String get todayLifestyleStressMax => 'Maks.';

  @override
  String get todayLifestyleNotes => 'Notatki';

  @override
  String get todayLifestyleNotesHint => 'Coś wartego uwagi dzisiaj…';

  @override
  String get todayLifestyleSave => 'Zapisz dziennik';

  @override
  String get todayLifestyleSavedSnack => 'Dziennik stylu życia zapisany';

  @override
  String authResetLinkSent(Object email) {
    return 'Jeśli jakieś konto używa adresu $email, link resetujący jest w drodze.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Wartość ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Edukacja · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · przekroczony limit';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount aktywnego nawyku · seria dni z wpisami: $streak',
      many: '$habitCount aktywnych nawyków · seria dni z wpisami: $streak',
      few: '$habitCount aktywne nawyki · seria dni z wpisami: $streak',
      one: '1 aktywny nawyk · seria dni z wpisami: $streak',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'Dzisiaj ukończono $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      many: '$weeks',
      few: '$weeks',
      one: '$weeks',
    );
    return 'Pozostałe tygodnie: $_temp0';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Priorytet $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'Czy na pewno chcesz usunąć cel „$title”?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · cykl $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Cykl $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '„Przy obecnym tempie — czyli kwartalnym DCA i 38% oszczędności — osiągniesz wolność w wieku $age lat”.';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      many: '$years',
      few: '$years',
      one: '$years',
    );
    return 'Pozostałe lata: $_temp0 · bezpieczna stopa wypłat 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'Rozpoczęto program $title';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Życie · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '„Zapisano to w grudniu 2025 i przeczytano 3 razy w ostatnich 4 miesiącach. Liczba akapitów bez zmian: $_temp0”.';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'DZISIEJSZE WPISY ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '$value $unit • liczba zapisów: $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba zapisów: $_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Wartość: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba elementów: $_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Liczba dni: $_temp0';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    int total,
    Object consistency,
    Object missedSuffix,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    return 'Twoja ścieżka „$programName” została ukończona. Oznaczone dni: $completed/$_temp0 (regularność $consistency%)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      many: '$missedDays',
      few: '$missedDays',
      one: '$missedDays',
    );
    return ' · pominięte dni: $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Tydzień $week zakończony — oznaczono prawie każdy dzień ($days/7). Wchodzisz w rytm programu „$program” — pamiętaj, jak trudne kiedyś się to wydawało. W zeszłym tygodniu mogło się to wydawać odległe; teraz staje się nawykiem. To wspaniałe tempo.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'W tygodniu $week wykonano krok w $days/7 dni. Ciało i umysł się dostosowują — to ponad połowa i tempo możliwe do utrzymania. Co miały wspólnego dni bez potknięć? Spróbuj zachować te warunki w przyszłym tygodniu.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 w tygodniu $week. To niemało — więcej niż zero. Nie obwiniaj się za pominięte dni; powodem nie jest lenistwo, lecz brak bodźca lub zbyt duża trudność. Zmniejsz jeden krok: spróbuj np. 3 minut zamiast 10. Zacznij w przyszłym tygodniu.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Tydzień $week się zakończył. Jeszcze nie weszło w nawyk i to w porządku. Na początku wiele osób upada, wstaje i próbuje ponownie. Program Cię nie pogania — możesz zacząć od dnia 1, kiedy chcesz. Czego brakowało w tym tygodniu? Popraw to i wróć do programu.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Codziennie o $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '$name · liczba wykonań w ostatnich 30 dniach: $_temp0';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '✓ Rutyny wykonane na podstawie danych zdrowotnych: $_temp0.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ Dzisiaj wykonano „$name”';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      one: '$total',
    );
    return 'Zapisane rutyny: $_temp0';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · z szablonu lub od podstaw';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · wyświetlane: $shown';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'Rutyna „$name” zostanie usunięta. Tej operacji nie można cofnąć.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Przypomnienie $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ Zaktualizowano „$name”';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ Utworzono rutynę „$name”';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Koniec: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Cel: $target · co dziś udało Ci się zrobić?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Projekty eksperckie: $_temp0 · wybierz → dostosuj → używaj';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba szablonów: $_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba kroków: $_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Szablon';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba elementów: $_temp0';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'Dostosowywanie „$title” wkrótce';
  }

  @override
  String templatesNoResults(Object query) {
    return 'Brak wyników dla „$query”';
  }

  @override
  String get authErrorEmailPasswordRequired => '„E-mail i hasło są wymagane”.';

  @override
  String get authErrorPasswordPolicy =>
      '„Hasło nie spełnia wymagań bezpieczeństwa”.';

  @override
  String get authConfirmEmailNotice => '„Sprawdź e-mail — potwierdź konto”.';

  @override
  String get authErrorCredentialsMismatch =>
      '„E-mail lub hasło nie pasują. Chcesz spróbować ponownie?”';

  @override
  String get authForgotPasswordTitle => 'Zresetuj hasło';

  @override
  String get authForgotPasswordBody =>
      'Link resetujący zostanie wysłany na Twój adres e-mail.';

  @override
  String get authEmailHint => 'E-mail';

  @override
  String get authCancel => 'Anuluj';

  @override
  String get authSend => 'Wyślij';

  @override
  String get authErrorValidEmailRequired =>
      '„Prawidłowy adres e-mail jest wymagany”.';

  @override
  String get authWelcomeTitle => 'Witaj w\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '„Twoje dane należą do Ciebie”.';

  @override
  String get authEmailLabel => 'E-MAIL';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'HASŁO';

  @override
  String get authForgotPasswordLink => 'Nie pamiętam hasła';

  @override
  String get authPasswordMinHint => 'Co najmniej 8 znaków';

  @override
  String get authPasswordRuleMinLength => 'Co najmniej 8 znaków';

  @override
  String get authPasswordRuleUppercase => 'Co najmniej 1 wielka litera';

  @override
  String get authPasswordRuleLowercase => 'Co najmniej 1 mała litera';

  @override
  String get authPasswordRuleDigit => 'Co najmniej 1 cyfra';

  @override
  String get authPasswordRuleSpecial =>
      'Co najmniej 1 znak specjalny (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Konto z tym adresem e-mail może już istnieć. Spróbuj się zalogować lub zresetować hasło.';

  @override
  String get authErrorLabel => 'BŁĄD';

  @override
  String get authCreateAccount => 'Utwórz konto';

  @override
  String get authSignIn => 'Zaloguj się';

  @override
  String get authLegalPrefix => 'Kontynuując, akceptujesz ';

  @override
  String get authTermsOfUse => 'Warunki korzystania';

  @override
  String get authLegalAnd => ' i ';

  @override
  String get authPrivacyPolicy => 'Politykę prywatności';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'Zaloguj się';

  @override
  String get authSignUpTab => 'Zarejestruj się';

  @override
  String get routinesDeleteConfirmTitle => 'Usunąć rutynę?';

  @override
  String get routinesDeleteCancel => 'Anuluj';

  @override
  String get routinesDeleteConfirmButton => 'Usuń';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ Dzisiaj wykonano „$name”';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return 'Usunięto „$name”';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ Wykonano „$name”';
  }

  @override
  String get routineReminderChannelName => 'Przypomnienia o rutynach';

  @override
  String get routineReminderChannelDesc =>
      'Codzienne przypomnienia o Twoich rutynach';

  @override
  String get routineReminderTitle => 'Czas na rutynę';

  @override
  String get routineReminderBodyCalm =>
      'Łagodne przypomnienie: Twoja rutyna czeka — zacznij, gdy zechcesz.';

  @override
  String get routineReminderBodyTough =>
      'Bez wymówek. Wykonaj dzisiejszą rutynę — teraz.';

  @override
  String get routineReminderBodyStoic =>
      'Ta rutyna jest pod Twoją kontrolą. Zadbaj o nią.';

  @override
  String get routineReminderActionDone => 'Gotowe';

  @override
  String get logEditTopBarLabel => 'Zapis · Edytuj';

  @override
  String get logEditTitle => 'Codzienny zapis';

  @override
  String get logEditSearchHint => 'Szukaj kategorii';

  @override
  String get logEditNoValueYet => 'Nie ma jeszcze wartości';

  @override
  String get logEditNoRecordsYet => 'Nie ma jeszcze zapisów';

  @override
  String get logEditSaveButton => 'Zapisz';

  @override
  String get logEditCancelButton => 'Anuluj';

  @override
  String get logEditTextLabel => 'Tekst';

  @override
  String get lifeMilestoneCancelButton => 'Anuluj';

  @override
  String get lifeMilestoneAddButton => 'Dodaj';

  @override
  String get healthBodyLastMeasurementMeta =>
      'OSTATNI POMIAR · DZIŚ RANO 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'OSTATNIA AKTUALIZACJA · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Wartość';

  @override
  String get healthBloodworkSaveButton => 'Zapisz';

  @override
  String get financeBudgetMonthHeader => 'TEN MIESIĄC · KWIECIEŃ';

  @override
  String get financeSubsRoleTagFinance => 'FINANSE';

  @override
  String get financeSubsSectionActive => 'AKTYWNE · 5';

  @override
  String get financeSubsSectionUnused => 'NIEUŻYWANE · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Konfiguracja życia';

  @override
  String get onboardingFlowSkip => 'Pomiń';

  @override
  String get onboardingFlowNext => 'Dalej';

  @override
  String get onboardingFlowBuilding => 'Tworzenie…';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Kim chcesz być?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Opisz osobę, którą chcesz się stać.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'Np. zdyscyplinowana, niezależna finansowo osoba twórcza, która żyje na własnych warunkach.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'TAGI TOŻSAMOŚCI';

  @override
  String get onboardingFlowLifeDomainTitle => 'Priorytety życiowe';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Oceń, jak ważny jest każdy obszar Twojego życia (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Zdrowie';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finanse';

  @override
  String get onboardingFlowLifeDomainEducation => 'Edukacja';

  @override
  String get onboardingFlowLifeDomainRelationships => 'Relacje';

  @override
  String get onboardingFlowLifeDomainMindset => 'Nastawienie';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Wolność';

  @override
  String get onboardingFlowLifeVisionTitle => 'Długoterminowa wizja';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Dodaj cele w różnych horyzontach czasowych.';

  @override
  String get onboardingFlowLifeAddGoal => 'Dodaj cel';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Horyzont';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Tytuł';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Mierzalny cel';

  @override
  String get onboardingFlowLifeGoalTargetHint =>
      'Np. wartość netto 100 tys. \$';

  @override
  String get onboardingFlowCancel => 'Anuluj';

  @override
  String get onboardingFlowAdd => 'Dodaj';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Kierunek strategiczny';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Co kieruje Twoimi decyzjami w tym roku?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'GŁÓWNY CEL NA TEN ROK';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'Np. budowanie niezależności finansowej dzięki własnemu startupowi';

  @override
  String get onboardingFlowLifeChangeLabel => 'CO MUSI SIĘ ZMIENIĆ';

  @override
  String get onboardingFlowLifeChangeHint =>
      'Np. koniec odkładania sesji pracy głębokiej';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Reguła zgodności';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Kiedy dzień powinien liczyć się jako zgodny z Twoimi celami?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'Wykonaj co najmniej 1 krytyczne zadanie';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'Zapisz co najmniej 3 produktywne godziny';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'Wykonaj moją codzienną rutynę';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Własna reguła';

  @override
  String get onboardingFlowLifeFinishButton => 'Zakończ konfigurację życia';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Konfiguracja edukacji';

  @override
  String get onboardingFlowEducationFocusTitle => 'Obecny priorytet';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Jaki jest teraz Twój główny cel edukacyjny lub zawodowy?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'STUDIA';

  @override
  String get onboardingFlowEducationFocusExam => 'EGZAMIN';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'ZMIANA KARIERY';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'ROZWÓJ UMIEJĘTNOŚCI';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'Tagi zainteresowań';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Cel tygodniowy';

  @override
  String get onboardingFlowEducationItemsTitle => 'Tematy nauki';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Dodaj kursy, książki lub projekty, nad którymi obecnie pracujesz.';

  @override
  String get onboardingFlowEducationAddItem => 'Dodaj temat';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Np. podstawy analizy matematycznej, intensywny kurs Pythona';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'Dostępność tygodniowa';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'W które dni możesz się uczyć?';

  @override
  String get onboardingFlowDayMonday => 'Poniedziałek';

  @override
  String get onboardingFlowDayTuesday => 'Wtorek';

  @override
  String get onboardingFlowDayWednesday => 'Środa';

  @override
  String get onboardingFlowDayThursday => 'Czwartek';

  @override
  String get onboardingFlowDayFriday => 'Piątek';

  @override
  String get onboardingFlowDaySaturday => 'Sobota';

  @override
  String get onboardingFlowDaySunday => 'Niedziela';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Kreator harmonogramu';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Równomiernie rozdzieliliśmy tygodniową liczbę minut. W razie potrzeby dostosuj podział.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Nie utworzono jeszcze harmonogramu.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Sprawdź i utwórz';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'Twoje środowisko nauki jest gotowe.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Priorytet';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Aktywne tematy';

  @override
  String get onboardingFlowEducationFinishButton => 'Zakończ konfigurację';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Bieżąca wartość (\$)';

  @override
  String get templatesLibraryTitle => 'Biblioteka szablonów';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Szablony · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Rutyna od podstaw';

  @override
  String get templatesReadyHeading => 'Gotowe szablony';

  @override
  String get templatesRecommendCta =>
      'Nie wiesz, od czego zacząć? Zaproponuję punkt wyjścia oparty na badaniach naukowych.';

  @override
  String get templatesSearchHint => 'Szukaj szablonów…';

  @override
  String get templatesDomainAll => 'Wszystkie';

  @override
  String get templatesNoMatch => 'Brak pasujących szablonów';

  @override
  String get templatesNotFoundTitle => 'Nie znaleziono szablonu';

  @override
  String get templatesNotFoundHeading => 'Ten szablon nie istnieje';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'OPIS';

  @override
  String get templatesSectionWhy => 'DLACZEGO TEN?';

  @override
  String get templatesSectionContents => 'ZAWARTOŚĆ';

  @override
  String get templatesSectionEvidence => 'PODSTAWA NAUKOWA';

  @override
  String get templatesUseCta => 'Użyj tego szablonu';

  @override
  String get templatesCustomizeFirst => 'Najpierw dostosuj';

  @override
  String get templatesStartStepByStep => 'Zacznij krok po kroku';

  @override
  String templatesAddedToList(Object title) {
    return '✓ Dodano „$title” do Twojej listy rutyn';
  }

  @override
  String get templatesPlayerTitle => 'Krok po kroku';

  @override
  String get templatesNoSteps => 'Ten szablon nie ma kroków';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'KROK $number';
  }

  @override
  String get templatesBack => 'Wstecz';

  @override
  String get templatesFinishAddRoutine => 'Zakończ i dodaj do rutyn';

  @override
  String get templatesNextStep => 'Następny krok';

  @override
  String get templatesUniversalTitle => 'Biblioteka';

  @override
  String get templatesUniversalSearchHint =>
      'Szukaj szablonów, paneli, schematów…';

  @override
  String get templatesUniversalEmptyCategory => 'Brak treści w tej kategorii';

  @override
  String get categoriesTitle => 'Kategorie';

  @override
  String get categoriesArchive => 'Archiwum';

  @override
  String get categoriesEmptyTitle => 'Nie ma jeszcze kategorii';

  @override
  String get categoriesEmptyMessage => 'Dodaj pierwszą kategorię, aby zacząć.';

  @override
  String get categoriesSearchHint => 'Szukaj kategorii';

  @override
  String get categoriesNoMatchTitle => 'Brak dopasowań';

  @override
  String get categoriesNoMatchMessage => 'Spróbuj innego wyszukiwania.';

  @override
  String get categoriesInactive => 'Nieaktywna';

  @override
  String get categoriesBuiltIn => 'Wbudowana';

  @override
  String get categoriesUnarchived => 'Przywrócono kategorię z archiwum';

  @override
  String get categoriesArchived => 'Zarchiwizowano kategorię';

  @override
  String get categoriesActionFailed => 'Operacja nie powiodła się';

  @override
  String get categoriesLoadFailedTitle => 'Nie udało się wczytać kategorii';

  @override
  String get categoriesTryAgain => 'Spróbuj ponownie.';

  @override
  String get categoriesNewCategory => 'Nowa kategoria';

  @override
  String get categoriesFieldTitle => 'Tytuł';

  @override
  String get categoriesFieldType => 'Rodzaj';

  @override
  String get categoriesTypeBoolean => 'Tak/Nie (wykonano / nie wykonano)';

  @override
  String get categoriesTypeNumeric => 'Liczbowa (kg, min, ₺, liczba)';

  @override
  String get categoriesTypeText => 'Tekst';

  @override
  String get categoriesTypeScale => 'Skala (1–10, 0–5)';

  @override
  String get categoriesFieldUnit => 'Jednostka';

  @override
  String get categoriesFieldMin => 'Min.';

  @override
  String get categoriesFieldMax => 'Maks.';

  @override
  String get categoriesFieldColor => 'Kolor';

  @override
  String get categoriesFieldIcon => 'Ikona';

  @override
  String get categoriesCancel => 'Anuluj';

  @override
  String get categoriesCreate => 'Utwórz';

  @override
  String get categoriesNameRequired => 'Nazwa jest wymagana';

  @override
  String get categoriesNameTaken => 'Ta nazwa jest już używana';

  @override
  String get categoriesCreated => 'Kategoria utworzona';

  @override
  String get categoriesCreateFailed => 'Nie udało się utworzyć kategorii';

  @override
  String get categoriesTypeShortBoolean => 'Tak/Nie';

  @override
  String get categoriesTypeShortScale => 'Skala';

  @override
  String get categoriesTypeShortNumeric => 'Liczbowa';

  @override
  String get categoriesDetailFallback => 'Kategoria';

  @override
  String get categoriesNotFound => 'Nie znaleziono kategorii';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Kategoria · $title';
  }

  @override
  String get categoriesSectionDetails => 'Szczegóły';

  @override
  String get categoriesActive => 'Aktywna';

  @override
  String get categoriesSave => 'Zapisz';

  @override
  String get categoriesSectionLogs => 'Wpisy w dzienniku';

  @override
  String get categoriesNoEntries => 'Nie ma jeszcze wpisów.';

  @override
  String get categoriesSectionPlans => 'Plany';

  @override
  String get categoriesAddPlan => 'Dodaj plan';

  @override
  String get categoriesNoPlans => 'Nie ma jeszcze planów.';

  @override
  String get categoriesYes => 'Tak';

  @override
  String get categoriesNo => 'Nie';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Źródło: $source';
  }

  @override
  String get categoriesFilterAll => 'Wszystkie';

  @override
  String get categoriesCadenceDaily => 'Codziennie';

  @override
  String get categoriesCadenceWeekly => 'Co tydzień';

  @override
  String get categoriesCadenceMonthly => 'Co miesiąc';

  @override
  String get categoriesCadenceYearly => 'Co rok';

  @override
  String get categoriesFilterWithNotes => 'Z notatkami';

  @override
  String get categoriesFilterRecent => 'Ostatnie';

  @override
  String get categoriesFilter7d => '7 dni';

  @override
  String get categoriesFilter30d => '30 dni';

  @override
  String get categoriesFilter90d => '90 dni';

  @override
  String get categoriesSummaryCount => 'Wpisy';

  @override
  String get categoriesSummaryTotal => 'Suma';

  @override
  String get categoriesSummaryAvg => 'Śr.';

  @override
  String get categoriesNewEntry => 'Nowy wpis';

  @override
  String get categoriesEditEntry => 'Edytuj wpis';

  @override
  String get categoriesPickDate => 'Wybierz datę';

  @override
  String get categoriesCompleted => 'Ukończone';

  @override
  String get categoriesFieldNote => 'Notatka';

  @override
  String get categoriesFieldSource => 'Źródło';

  @override
  String get categoriesDeleteConfirmTitle => 'Usunąć kategorię?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Wszystkie wpisy w tej kategorii zostaną usunięte.';

  @override
  String get categoriesDelete => 'Usuń';

  @override
  String get categoriesNewPlan => 'Nowy plan';

  @override
  String get categoriesEditPlan => 'Edytuj plan';

  @override
  String get categoriesFieldCadence => 'Częstotliwość';

  @override
  String get categoriesFieldDetailOptional => 'Szczegóły (opcjonalnie)';

  @override
  String get categoriesDeletePlanTitle => 'Usunąć plan?';

  @override
  String get categoriesDeletePlanBody => 'Ten plan zostanie trwale usunięty.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'KROK $step Z $total';
  }

  @override
  String get onboardingBack => 'Wstecz';

  @override
  String get onboardingContinue => 'Kontynuuj';

  @override
  String get onboardingInitialize => 'Uruchom LifeOS';

  @override
  String get onboardingOptionalSuffix => '(opcjonalnie)';

  @override
  String get onboardingStepActorTitle => 'Ty w roli głównej';

  @override
  String get onboardingStepActorSubtitle =>
      'Twoje dane biometryczne stanowią podstawę każdego wskaźnika obliczanego przez LifeOS.';

  @override
  String get onboardingGenderLabel => 'PŁEĆ';

  @override
  String get onboardingGenderMale => 'Mężczyzna';

  @override
  String get onboardingGenderFemale => 'Kobieta';

  @override
  String get onboardingAgeLabel => 'Wiek';

  @override
  String get onboardingUnitYears => 'Lata';

  @override
  String get onboardingHeightLabel => 'Wzrost';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Masa ciała';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Twój silnik';

  @override
  String get onboardingStepEngineSubtitle =>
      'Bieżące choroby, leki i suplementy — używane, aby porady AI były bezpieczne i dopasowane do Ciebie.';

  @override
  String get onboardingConditionsLabel => 'Choroby';

  @override
  String get onboardingConditionsHint => 'Np. astma, nadciśnienie';

  @override
  String get onboardingMedicationsLabel => 'Obecnie przyjmowane leki';

  @override
  String get onboardingMedicationNamePlaceholder => 'Nazwa leku';

  @override
  String get onboardingMedicationDosePlaceholder => 'Dawka (np. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder =>
      'Częstotliwość (np. 1×/dzień)';

  @override
  String get onboardingSupplementsLabel => 'Suplementy';

  @override
  String get onboardingSupplementNamePlaceholder => 'Nazwa suplementu';

  @override
  String get onboardingSupplementFreqPlaceholder =>
      'Częstotliwość (np. codziennie)';

  @override
  String get onboardingAllergiesLabel => 'Alergie';

  @override
  String get onboardingAllergiesHint => 'Np. orzeszki ziemne, penicylina';

  @override
  String get onboardingStepMotionTitle => 'Ruch';

  @override
  String get onboardingStepMotionSubtitle =>
      'Ustaw wyjściowy poziom aktywności i dni, w których regularnie trenujesz.';

  @override
  String get onboardingActivityLevelLabel => 'POZIOM AKTYWNOŚCI';

  @override
  String get onboardingActivitySedentary => 'Siedzący';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Praca biurowa, głównie na siedząco.';

  @override
  String get onboardingActivityLight => 'Lekko aktywny';

  @override
  String get onboardingActivityLightDesc => '1–3 lekkie sesje/tydzień.';

  @override
  String get onboardingActivityModerate => 'Umiarkowanie aktywny';

  @override
  String get onboardingActivityModerateDesc =>
      '3–5 umiarkowanych sesji/tydzień.';

  @override
  String get onboardingActivityVery => 'Bardzo aktywny';

  @override
  String get onboardingActivityVeryDesc =>
      'Co najmniej 6 intensywnych sesji/tydzień.';

  @override
  String get onboardingActivitySuper => 'Wyjątkowo aktywny';

  @override
  String get onboardingActivitySuperDesc => 'Sportowiec / praca fizyczna.';

  @override
  String get onboardingWorkoutDaysLabel => 'DNI TRENINGÓW';

  @override
  String get onboardingDayMon => 'Pn';

  @override
  String get onboardingDayTue => 'Wt';

  @override
  String get onboardingDayWed => 'Śr';

  @override
  String get onboardingDayThu => 'Cz';

  @override
  String get onboardingDayFri => 'Pt';

  @override
  String get onboardingDaySat => 'So';

  @override
  String get onboardingDaySun => 'Nd';

  @override
  String get onboardingStepRechargeTitle => 'Regeneracja';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Dobry sen jest podstawą wszystkich pozostałych wskaźników.';

  @override
  String get onboardingSleepTargetLabel => 'Docelowy czas snu';

  @override
  String get onboardingUnitHours => 'godz.';

  @override
  String get onboardingScheduleLabel => 'HARMONOGRAM';

  @override
  String get onboardingBedtimeLabel => 'Godzina położenia się';

  @override
  String get onboardingWakeUpLabel => 'Pobudka';

  @override
  String get onboardingStepNorthStarTitle => 'Gwiazda przewodnia';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Wybierz kierunek. Resztę obliczymy.';

  @override
  String get onboardingGoalLose => 'Redukcja';

  @override
  String get onboardingGoalLoseDesc =>
      'Stały deficyt kalorii z zachowaniem beztłuszczowej masy ciała.';

  @override
  String get onboardingGoalMaintain => 'Utrzymanie';

  @override
  String get onboardingGoalMaintainDesc =>
      'Stała masa ciała, nacisk na sprawność i regenerację.';

  @override
  String get onboardingGoalGain => 'Zwiększenie masy';

  @override
  String get onboardingGoalGainDesc =>
      'Nadwyżka ukierunkowana na rozrost mięśni.';

  @override
  String get onboardingDailyFuelLabel => 'TWOJE CODZIENNE PALIWO';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'BIAŁKO';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Ustaw nowe hasło';

  @override
  String get resetPasswordBody => 'Wpisz nowe hasło do swojego konta.';

  @override
  String get resetPasswordSubmit => 'Zaktualizuj hasło';

  @override
  String get resetPasswordSuccess => 'Twoje hasło zostało zaktualizowane.';

  @override
  String get resetPasswordFailed =>
      'Nie udało się zmienić hasła. Spróbuj ponownie.';

  @override
  String get authErrorOffline =>
      'Jesteś offline. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get authErrorRateLimited =>
      'Za dużo prób w krótkim czasie. Aby chronić konta, wstrzymujemy nowe próby na kilka minut. Sprawdź adres i hasło, a potem spróbuj ponownie; zamówiony e-mail może dotrzeć nawet po godzinie.';

  @override
  String get authErrorRateLimitedMail =>
      'W krótkim czasie zamówiono za dużo e-maili. Aby chronić konta, na jakiś czas wstrzymujemy nowe prośby. Sprawdź skrzynkę odbiorczą i folder spam; o nowy e-mail możesz poprosić później, najpóźniej za godzinę.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Potwierdź e-mail przed zalogowaniem.';

  @override
  String get authErrorRecoveryExpired =>
      'Ten link resetujący wygasł lub został już użyty. Poproś o nowy link.';

  @override
  String get authErrorSessionExpired =>
      'Twoja sesja wygasła. Zaloguj się ponownie.';

  @override
  String get authErrorSessionEnded =>
      'Wylogowano Cię. Twoje wpisy nadal są na tym telefonie. Zaloguj się na to samo konto, aby je zobaczyć.';

  @override
  String get authErrorSessionChanged =>
      'Twoja sesja się zmieniła. Aby kontynuować, otwórz nowy link resetujący.';

  @override
  String get authErrorUnavailable =>
      'Nie udało się zrealizować żądania. Spróbuj ponownie.';

  @override
  String get authErrorCaptchaFailed =>
      'Weryfikacja bezpieczeństwa nie powiodła się. Spróbuj ponownie.';

  @override
  String get authCaptchaLabel => 'Weryfikacja bezpieczeństwa';

  @override
  String get authCheckEmailTitle => 'Sprawdź e-mail';

  @override
  String authCheckEmailBody(Object email) {
    return 'Jeśli adres $email może służyć do nowego konta, link potwierdzający jest w drodze. Otwórz go, aby dokończyć zakładanie konta. Masz już konto z tym adresem? Zaloguj się lub zresetuj hasło.';
  }

  @override
  String get authCheckEmailResend => 'Wyślij e-mail ponownie';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'Wyślij ponownie za $seconds s';
  }

  @override
  String get authCheckEmailResent =>
      'Jeśli ten adres może odebrać link, jest on w drodze.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Najpierw potwierdź $email: otwórz link z wysłanego przez nas e-maila. Jeśli nie dotarł albo wygasł, poproś poniżej o nowy.';
  }

  @override
  String get authCheckEmailChange => 'Użyj innego adresu';

  @override
  String get authLinkWorking => 'Otwieranie linku…';

  @override
  String get authLinkSwitchTitle => 'Zmienić konto?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'Korzystasz z konta $email. Ten link otwiera konto, na które został wysłany, i wylogowuje Cię na tym telefonie. Otwórz go tylko wtedy, gdy ta wiadomość została wysłana na Twoją prośbę.';
  }

  @override
  String get authLinkSwitchConfirm => 'Otwórz link';

  @override
  String get authLinkConfirmedTitle => 'E-mail potwierdzony';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'Korzystasz teraz z konta $email.';
  }

  @override
  String get authLinkFailedTitle => 'Ten link nie zadziałał';

  @override
  String get authLinkExpired =>
      'Wygasł lub został już użyty. Jeśli Twój e-mail jest już potwierdzony, po prostu się zaloguj. W przeciwnym razie wyślij sobie nową wiadomość.';

  @override
  String get authLinkDamaged =>
      'Jest niepełny, uszkodzony lub nie pochodzi z LifeOS. Otwórz go bezpośrednio z naszej wiadomości albo wyślij sobie nową.';

  @override
  String get authLinkSendConfirmation =>
      'Wyślij nową wiadomość z potwierdzeniem';

  @override
  String get authLinkSendReset => 'Wyślij nową wiadomość resetującą';

  @override
  String authLinkSent(Object email) {
    return 'Jeśli dla adresu $email jest oczekujące konto, nowa wiadomość jest już w drodze.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'Logowanie na konto jest niedostępne w tej wersji. Twoje dane zostają na tym telefonie.';

  @override
  String get onb2HeroTitle => 'AI, które widzi całe Twoje życie.';

  @override
  String get onb2HeroTitleNoAi => 'Całe Twoje życie w jednym miejscu.';

  @override
  String get onb2HeroQuote => 'Zapisy lokalne. Ręczne wpisy działają offline.';

  @override
  String get onb2Proof1T => 'Zapisy lokalne';

  @override
  String get onb2Proof1D =>
      'Przechowuj codzienne zapisy na urządzeniu. Synchronizacja w chmurze jest opcjonalna.';

  @override
  String get onb2Proof2T => 'Bez konta';

  @override
  String get onb2Proof2D =>
      'Bez e-maila. Pełne korzystanie od pierwszej sekundy.';

  @override
  String get onb2Proof3T => 'AI za Twoją zgodą';

  @override
  String get onb2Proof3D =>
      'Gdy AI online jest dostępne, przed wysłaniem sprawdź dokładny tekst i wskazanego dostawcę.';

  @override
  String get onb2Disclaimer =>
      'LifeOS nie jest aplikacją medyczną; nie diagnozuje ani nie leczy. Pokazane wzorce są korelacjami, a nie związkami przyczynowymi.';

  @override
  String get onb2DisclaimerAck => 'Rozumiem';

  @override
  String get onb2Start => 'Rozpocznij';

  @override
  String get onboardingPhoneEnough =>
      'Smartwatch nie jest wymagany — LifeOS działa w pełni z danymi z telefonu i tym, co zapiszesz ręcznie.';

  @override
  String get onboardingAhaExampleTag => 'PRZYKŁADOWE SPOSTRZEŻENIE';

  @override
  String get onboardingAhaExampleInsight =>
      'W tygodniach, gdy Twój sen spada poniżej 6 godzin, wydatki rosną o 23%.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS szuka powiązań w danych, które wybierasz do zapisania. To przykład poglądowy, nie prognoza; wykrycie wzorca wymaga wystarczających wspólnych danych i nie jest gwarantowane.';

  @override
  String get onb2IntentTitle => 'Co najbardziej chcesz teraz poprawić?';

  @override
  String get onb2IntentSub =>
      'Wybierz jedno — od tego zacznie Twój cyfrowy bliźniak. Możesz to później zmienić.';

  @override
  String get onb2IntentSleep => 'Lepszy sen';

  @override
  String get onb2IntentSleepD => 'Rytm i odpoczynek';

  @override
  String get onb2IntentEnergy => 'Więcej energii';

  @override
  String get onb2IntentEnergyD => 'Ruch i odżywianie';

  @override
  String get onb2IntentMoney => 'Kontrola finansów';

  @override
  String get onb2IntentMoneyD => 'Budżet i oszczędności';

  @override
  String get onb2IntentFocus => 'Skupienie i nauka';

  @override
  String get onb2IntentFocusD => 'Praca głęboka';

  @override
  String get onb2IntentHabit => 'Regularność nawyków';

  @override
  String get onb2IntentHabitD => 'Rutyna i seria';

  @override
  String get onb2IntentBalance => 'Ogólna równowaga';

  @override
  String get onb2IntentBalanceD => 'Po trochu wszystkiego';

  @override
  String get onb2SkipForNow => 'Na razie pomiń';

  @override
  String get onb2Continue => 'Kontynuuj';

  @override
  String get onb2ContextTitle => 'Kilka prostych pytań.';

  @override
  String get onb2ContextSub =>
      'Szczegóły, takie jak leki i dane biometryczne, pojawią się później — przy pierwszym użyciu danej funkcji.';

  @override
  String get onb2BedtimeQ => 'O której zwykle kładziesz się spać?';

  @override
  String get onb2BedBefore22 => 'Przed 22:00';

  @override
  String get onb2BedAfter01 => 'Po 01:00';

  @override
  String get onb2WakeQ => 'Docelowa godzina pobudki?';

  @override
  String get onb2WakeVariable => 'Różnie';

  @override
  String get onb2SleepTargetLabel => 'Docelowy sen';

  @override
  String get onb2SkipStep => 'Pomiń';

  @override
  String get onb2TwinForming => 'Twój cyfrowy bliźniak nabiera kształtu.';

  @override
  String get onb2TwinFormingSub =>
      'Tworzymy konkretny początek z Twoich wyborów.';

  @override
  String get onb2SeedRoutineSub => '3 kroki · codziennie';

  @override
  String get onb2SeedTrackingT => 'Śledzenie jest gotowe';

  @override
  String get onb2SeedTrackingD => 'Szybkie dodawanie i ręczne wpisy';

  @override
  String get onb2SeedInsightT => 'Cel: pierwsze spostrzeżenie';

  @override
  String get onb2SeedInsightD => 'Pierwszy wzorzec po zebraniu danych z 14 dni';

  @override
  String get onb2Ready => 'Gotowe';

  @override
  String get onb2RoutineSleep => 'Wieczorne wyciszenie';

  @override
  String get onb2RoutineEnergy => 'Poranna rutyna energii';

  @override
  String get onb2RoutineMoney => 'Wieczorny zapis wydatków';

  @override
  String get onb2RoutineFocus => 'Blok głębokiego skupienia';

  @override
  String get onb2RoutineHabit => 'Codzienna rutyna kotwicząca';

  @override
  String get onb2RoutineBalance => 'Wieczorna rutyna równowagi';

  @override
  String get onb2FirstTouchTitle => 'Jedno naciśnięcie na dzisiaj.';

  @override
  String get onb2FirstTouchSub =>
      'Zapisz wypitą wodę — tutaj Twój cyfrowy bliźniak zaczyna się uczyć.';

  @override
  String get onb2WaterCup => 'Szklanka wody';

  @override
  String get onb2WaterHint => 'Uzupełniaj po wypiciu · cel 2,5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Wybrana ilość zostanie zapisana po naciśnięciu Kontynuuj.';

  @override
  String get onb2WaterRecorded =>
      'Ta ilość została już zapisana. Kontynuowanie nie doda jej ponownie.';

  @override
  String get onb2DoLater => 'Zrobię to później';

  @override
  String get onb2NotifTitle => 'Chcesz przypomnienie o wieczornej rutynie?';

  @override
  String get onb2NotifSub =>
      'W stylu Twojego mentora, najwyżej raz dziennie. Możesz wyłączyć w każdej chwili.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Bez spamu. Jedno łagodne przypomnienie, tylko o porze Twojej rutyny.';

  @override
  String get privacyHookPermissionMicro =>
      'Przypomnienia są planowane na urządzeniu — żadne informacje o nich go nie opuszczają.';

  @override
  String get onb2NotifDecline => 'Nie teraz';

  @override
  String get onb2NotifAccept => 'Przypomnij mi';

  @override
  String get onb2PaywallTitle =>
      'Jedna aplikacja dla wszystkich trzech obszarów?';

  @override
  String get onb2PaywallSub =>
      'Zdrowie, finanse i nauka w jednym miejscu. Zacznij bezpłatnie i poznaj opcje Premium.';

  @override
  String get onb2FreeFeatures =>
      '5 obszarów · szybkie dodawanie · podsumowanie tygodnia · 5 aktywnych rutyn';

  @override
  String get onb2ProFeatures =>
      'Więcej rutyn · opcjonalne AI online, gdy dostępne, z zatwierdzeniem tekstu każdego żądania · wzorce między obszarami · podsumowania miesięczne';

  @override
  String get onb2ProFeaturesNoAi =>
      'Więcej rutyn · wzorce między obszarami · podsumowania miesięczne';

  @override
  String get onb2ContinueFree => 'Kontynuuj bezpłatnie';

  @override
  String get onb2TryPro => 'Poznaj Premium';

  @override
  String get todayNowKickerRoutine => 'TERAZ · RUTYNA';

  @override
  String get todayNowKickerBreak => 'TERAZ · WEŹ ODDECH';

  @override
  String get todayNowKickerEvening => 'TERAZ · KONIEC DNIA';

  @override
  String get todayNowMoodSub => 'Krótki zapis w południe · 10 sekund';

  @override
  String get todayNowEveningTitle => 'Opowiedz o dniu w 5 minut.';

  @override
  String get todayNowEveningSub => 'Z-Report · głos lub tekst';

  @override
  String get todayNowStartZ => 'Rozpocznij Z-Report';

  @override
  String get todayNowTomorrow => 'Jutro';

  @override
  String get todayNowComplete => 'Ukończ';

  @override
  String get todayNowSnooze => 'Później';

  @override
  String get todayNowAllDone => 'Na dzisiaj wszystko gotowe — obserwuj puls.';

  @override
  String get todayNowTodayTag => 'Dzisiaj';

  @override
  String get todaySectionPulse => 'Puls obszarów';

  @override
  String get todayArchiveRow => 'Archiwum — minione dni';

  @override
  String get pw2Hero => 'Zdrowie, finanse i nauka — jeden cyfrowy bliźniak.';

  @override
  String get pw2HeroSub =>
      'Plan bezpłatny pozostaje dostępny. Premium dodaje analizy i funkcje połączeń.';

  @override
  String get pw2TableTitle => 'Uczciwe porównanie';

  @override
  String get pw2RowDomains => 'Podstawowe śledzenie 5 obszarów';

  @override
  String get pw2RowQuickAdd => 'Szybkie dodawanie';

  @override
  String get pw2RowWeekly => 'Podsumowanie tygodnia';

  @override
  String get pw2RowRoutines => 'Aktywne rutyny';

  @override
  String get pw2RowTrackers => 'Własne pomiary';

  @override
  String get pw2RowAiJournal =>
      'Opcjonalna analiza dziennika przez AI online, gdy dostępna';

  @override
  String get pw2RowCross => 'Korelacje między obszarami';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Podsumowanie miesiąca';

  @override
  String get pw2RowVoiceZ => 'Głosowy Z-Report';

  @override
  String get pw2RowAnalytics => 'Zaawansowane analizy';

  @override
  String get pw2RowExport => 'Eksport danych';

  @override
  String get pw2TrialTitle => '14 dni próbnych · co i kiedy się dzieje';

  @override
  String get pw2TrialNoSurprise => 'Bez niespodzianek. Daty są jasne.';

  @override
  String get pw2TrialN1T => 'Dzisiaj · pełny dostęp';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · wszystkie funkcje Pro';
  }

  @override
  String get pw2TrialN2T => 'Dzień 12 · nadal bezpłatnie';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · zostały 2 dni — anuluj w sklepie w dowolnej chwili';
  }

  @override
  String get pw2TrialN3T => 'Dzień 14 · początek opłat';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · sklep pobierze opłatę, jeśli nie anulujesz';
  }

  @override
  String get pw2TrialCta => 'Wypróbuj bezpłatnie przez 14 dni';

  @override
  String get pw2OfferConfirmationNote =>
      'Przed potwierdzeniem sklep pokazuje cenę, warunki rozliczeń i dostępne dla Ciebie oferty.';

  @override
  String get pw2GoPro => 'Przejdź na Premium';

  @override
  String get pw2AlreadyPremium => 'Masz już Premium';

  @override
  String get pw2CheckingAccount => 'Sprawdzamy zakupy tego konta…';

  @override
  String get pw2CheckFailed =>
      'Nie udało się sprawdzić zakupów tego konta, więc posiadane uprawnienie może się tu jeszcze nie pojawiać. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get restoreRefusedOtherAccount =>
      'Ten zakup należy do innego konta LifeOS. Zaloguj się na to konto, aby korzystać z zakupu.';

  @override
  String get restoreRefusedSignIn =>
      'Zaloguj się na swoje konto LifeOS, a potem przywróć zakup ponownie.';

  @override
  String get restoreRefusedNotConfirmed =>
      'Sklep nie potwierdził aktywnego zakupu dla tego konta.';

  @override
  String get restoreRefusedUnreachable =>
      'Nie udało się teraz sprawdzić zakupu. Nic się nie zmieniło. Spróbuj ponownie później.';

  @override
  String get onb2PlusActive => 'Twój plan Plus jest aktywny';

  @override
  String get paywallPlusTitle => 'Masz plan Plus. Obejmuje:';

  @override
  String get paywallPlusOther =>
      'Pozostałe funkcje należą do Premium. Aby zmienić plan, anuluj Plus w swoim sklepie. Gdy Plus wygaśnie, możesz tu rozpocząć Premium.';

  @override
  String get paywallManageSubscription => 'Zarządzaj subskrypcją';

  @override
  String get pw2GoPlus => 'Przejdź na Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/mies. · automatyczne odnawianie · anuluj w każdej chwili';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/rok · automatyczne odnawianie · anuluj w każdej chwili';
  }

  @override
  String get pw2PeriodMonthly => 'Miesięcznie';

  @override
  String get pw2PeriodYearly => 'Rocznie';

  @override
  String pw2YearlySavings(Object percent) {
    return 'Oszczędź $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Bezpłatny okres próbny dotyczy planów miesięcznych — plan roczny zaczyna się od razu.';

  @override
  String get pw2NoTrialNote =>
      'Ten produkt nie ma okresu próbnego — ale plan bezpłatny jest zawsze pełny i bez limitów. Jeśli chcesz, najpierw go wypróbuj.';

  @override
  String get pw2StoreFailMsg =>
      'Nie udało się połączyć ze sklepem. Ceny nie zostały wczytane — sprawdź połączenie.';

  @override
  String get pw2CtaWaitsPrice => 'Uaktywni się po wczytaniu ceny';

  @override
  String get pw2FreeWorks =>
      'Plan bezpłatny zawsze działa w pełni i bezterminowo — nawet gdy nie uda się wczytać cen.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Twój plan nie włącza synchronizacji w chmurze. Opcjonalnymi połączeniami zarządzasz osobno w ustawieniach.';

  @override
  String get paywallFreeTierPromise =>
      'Plan bezpłatny nigdy nie zostanie Ci odebrany — to, co dziś jest bezpłatne, pozostanie bezpłatne.';

  @override
  String get twinStateEmpty =>
      'Dopiero się poznajemy. Będę coraz lepiej rozumieć dzięki Twoim danym.';

  @override
  String get twinStateSparse => 'Nabieram kształtu — jeszcze kilka dni.';

  @override
  String get twinStateRich => 'Dobrze Cię już znam. O co chcesz zapytać?';

  @override
  String get twinStateDormant => 'Jestem tutaj, poczekam. Wróć, gdy zechcesz.';

  @override
  String get twinLabel => 'TWÓJ CYFROWY BLIŹNIAK';

  @override
  String get healthConnectTitle => 'Połącz dane zdrowotne';

  @override
  String healthConnectBody(String source) {
    return 'Odczytuj dozwolone przez Ciebie kroki, sen i treningi z $source. Kontrolujesz dostęp w ustawieniach zdrowia na urządzeniu.';
  }

  @override
  String get healthConnectCta => 'Połącz';

  @override
  String get healthConnectConnected => 'Połączono';

  @override
  String get healthConnectAppleRequestCompleted => 'Żądanie dostępu zakończone';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Zarządzaj odczytem w Apple Health. LifeOS nie może sprawdzić, na które typy danych wyrażono zgodę.';

  @override
  String get healthConnectSyncNow => 'Synchronizuj teraz';

  @override
  String get healthConnectSyncing => 'Synchronizowanie…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      many: '$steps',
      few: '$steps',
      one: '$steps',
    );
    return 'Dzisiejsze kroki: $_temp0';
  }

  @override
  String get healthConnectDenied =>
      'Potrzebne uprawnienie — włącz dostęp do danych zdrowotnych w Ustawieniach.';

  @override
  String get healthPhoneEnough =>
      'Bez urządzenia do noszenia? LifeOS działa w pełni z samym telefonem.';

  @override
  String get privacyHook2 =>
      'Śledź zdrowie, nawyki i rutyny w jednym miejscu. Dostęp do danych zdrowotnych i synchronizacja w chmurze są opcjonalne; dostępność funkcji zależy od urządzenia i uprawnień.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Wykonano automatycznie z danych zdrowotnych';

  @override
  String get healthCoachEmpty =>
      'Twój trener zacznie tu udzielać wskazówek, gdy zaczniesz zapisywać dane.';

  @override
  String get healthReadinessEmptyHint =>
      'Połącz Apple Health lub dodaj zapis — tutaj powstaną wynik gotowości i wskaźniki z Twoich rzeczywistych danych.';

  @override
  String get healthEmptyToday =>
      'Brak dzisiejszych wpisów. Zapisy będą się tu pojawiać w miarę dodawania.';

  @override
  String get healthEmptyWorkout => 'Nie zapisano jeszcze treningów.';

  @override
  String get healthEmptyNutrition => 'Nie zapisano jeszcze posiłków.';

  @override
  String get healthEmptySleep => 'Nie zapisano jeszcze snu.';

  @override
  String get healthEmptyMedication =>
      'Nie zapisano jeszcze leków ani suplementów.';

  @override
  String get healthEmptyBloodwork => 'Nie zapisano jeszcze badań krwi.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'B $p · W $c · T $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return 'Sen: $hours godz. $minutes min';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Zapisz trening';

  @override
  String get healthHubWorkoutLogSub =>
      'Sesja siłowa lub cardio z czasem trwania i kaloriami';

  @override
  String get healthHubNutritionLogTitle => 'Zapisz posiłek';

  @override
  String get healthHubNutritionLogSub =>
      'Posiłek z kaloriami i makroskładnikami — nic nie jest szacowane';

  @override
  String get healthEmptyMeasurementHistory => 'Nie zapisano jeszcze pomiarów.';

  @override
  String get healthEmptyLogCta => 'Dodaj zapis';

  @override
  String get chronicTitle => 'Regularne monitorowanie zdrowia';

  @override
  String get chronicIntro =>
      'Dla osób regularnie zapisujących leki, pomiary lub badania krwi — wszystko w jednym miejscu.';

  @override
  String chronicMedsCount(String count) {
    return 'Aktywne leki: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'Nie ma jeszcze aktywnych leków. Naciśnij, aby dodać.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Ostatni pomiar: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Nie zapisano jeszcze pomiarów. Naciśnij, aby dodać.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Zapisane panele: $_temp0 · ostatni: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Nie zapisano jeszcze badań krwi. Naciśnij, aby dodać pierwszy panel.';

  @override
  String get healthChronicRowTitle => 'Regularne monitorowanie zdrowia';

  @override
  String get healthChronicRowSub =>
      'Śledź leki, pomiary i badania krwi w jednym miejscu';

  @override
  String get educationMentorEmpty =>
      'Twój mentor zacznie tu udzielać wskazówek, gdy zaczniesz zapisywać naukę.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Tygodniowa suma i podział dzienny pojawią się, gdy zaczniesz zapisywać czas nauki.';

  @override
  String get educationEmptyToday => 'Nie zapisano dzisiaj nauki.';

  @override
  String get educationEmptyCourses => 'Nie dodano jeszcze kursów.';

  @override
  String get educationEmptyBooks => 'Nie dodano jeszcze książek.';

  @override
  String get educationEmptyPomodoro => 'Nie ma jeszcze sesji Pomodoro.';

  @override
  String get educationEmptyPlan => 'Nie ma jeszcze planu tygodnia.';

  @override
  String get educationEmptyReview =>
      'Podsumowanie wymaga co najmniej kilku dni danych o nauce.';

  @override
  String get educationEmptyAddCta => 'Dodaj zadanie / szablon';

  @override
  String get miscVehicleEmpty =>
      'Nie dodano jeszcze pojazdu. Dodaj go, aby śledzić paliwo, serwis i koszty w jednym miejscu.';

  @override
  String get miscVehicleEmptyCta => 'Dodaj pojazd';

  @override
  String get healthBloodworkEmpty =>
      'Nie dodano jeszcze badań krwi. Po wpisaniu wyników panelu pojawią się tutaj wskaźniki, zakresy referencyjne i trendy.';

  @override
  String get healthVitalsEmptyMessage =>
      'Parametry życiowe pojawią się tutaj po połączeniu Apple Health lub Health Connect albo w miarę ręcznego zapisywania danych.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'Nie ma jeszcze pomiarów ciała. Po pierwszym zapisie pojawią się trendy masy ciała, talii, tkanki tłuszczowej i mięśni.';

  @override
  String get weeklyEssenceEmpty =>
      'Za mało danych na podsumowanie tygodnia. Gdy zaczniesz śledzić nastrój, skupienie i nawyki, pojawi się tutaj sedno tygodnia.';

  @override
  String get weeklyReflectionEmpty =>
      'Nie ma jeszcze refleksji. Podsumowanie tygodnia pojawi się po zebraniu wystarczającej liczby wpisów w dzienniku.';

  @override
  String get mealBreakfast => 'Śniadanie';

  @override
  String get mealLunch => 'Obiad';

  @override
  String get mealDinner => 'Kolacja';

  @override
  String get mealSnack => 'Przekąska';

  @override
  String get mealPreWorkout => 'Przed treningiem';

  @override
  String get mealPostWorkout => 'Po treningu';

  @override
  String get healthLogWorkoutTitle => 'Zapisz trening';

  @override
  String get healthLogCardioTitle => 'Zapisz cardio';

  @override
  String get healthLogMealTitle => 'Zapisz posiłek';

  @override
  String get healthLogVitalTitle => 'Zapisz pomiar';

  @override
  String get healthLogSheetSubtitle =>
      'Zapisujemy tylko to, co wpiszesz — nic nie jest szacowane.';

  @override
  String get healthFieldName => 'Nazwa (opcjonalnie)';

  @override
  String get healthFieldDurationMin => 'Czas trwania (min)';

  @override
  String get healthFieldCaloriesKcal => 'Kalorie (kcal)';

  @override
  String get healthFieldActivityName => 'Aktywność';

  @override
  String get healthFieldDistanceKm => 'Dystans (km, opcjonalnie)';

  @override
  String get healthFieldProteinG => 'Białko (g)';

  @override
  String get healthFieldCarbsG => 'Węglowodany (g)';

  @override
  String get healthFieldFatG => 'Tłuszcz (g)';

  @override
  String get healthFieldValue => 'Wartość';

  @override
  String get healthLogSave => 'Zapisz';

  @override
  String get healthLogPositiveNumber => 'Wpisz liczbę większą od 0';

  @override
  String get healthLogSavedSnack => 'Zapisano';

  @override
  String get healthLogFailedSnack =>
      'Nie udało się zapisać — nic nie zapisano, spróbuj ponownie.';

  @override
  String get commonNotSavedSnack =>
      'Nie udało się zastosować — nic się nie zmieniło. Spróbuj ponownie.';

  @override
  String get healthVitalRestingHr => 'Tętno spoczynkowe';

  @override
  String get healthVitalSystolic => 'Skurczowe';

  @override
  String get healthVitalDiastolic => 'Rozkurczowe';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilność';

  @override
  String get healthTrainingTypeOther => 'Inne';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba sesji: $_temp0 · $minutes min';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Wszystkie pomiary';

  @override
  String healthBodyCompLatest(String date) {
    return 'Ostatni: $date';
  }

  @override
  String get healthStatWaist => 'Talia';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posiłku',
      many: '$count posiłków',
      few: '$count posiłki',
      one: '$count posiłek',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Poprzedni tydzień';

  @override
  String get weeklyNextWeek => 'Następny tydzień';

  @override
  String get weeklyMetricSleep => 'Średni sen';

  @override
  String get weeklyMetricWater => 'Woda';

  @override
  String get weeklyMetricFocus => 'Czas skupienia';

  @override
  String get monthlySummarySection => 'PODSUMOWANIE MIESIĄCA';

  @override
  String get weeklyMetricHabits => 'Nawyki';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wykonań: $_temp0';
  }

  @override
  String get weeklyMetricRoutines => 'Wykonanie rutyn';

  @override
  String get weeklyMetricAlignment => 'Zgodność';

  @override
  String get weeklyMetricJournal => 'Wpisy w dzienniku';

  @override
  String weeklyValueHours(String hours) {
    return '$hours godz.';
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
    return 'Z notatek z okresu $start – $end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'Symulator wolności korzysta z rzeczywistych danych o wartości netto i oszczędnościach. Dodaj aktywa i miesięczne oszczędności w Finansach, aby zobaczyć tutaj, kiedy osiągniesz wolność finansową.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'Nie ma jeszcze kamieni milowych. Edytuj projekt, aby dodać cele.';

  @override
  String get lifeProjectResourcesEmpty =>
      'Nie ma jeszcze zasobów. Dodaj zasoby dla tego projektu, np. budżet i czas.';

  @override
  String lifeProjectDeadline(String date) {
    return 'Termin: $date';
  }

  @override
  String get alignSuggestPushTask => 'Zrób postęp w jednym krytycznym zadaniu.';

  @override
  String get alignSuggestFixPhysical => 'Popraw rutynę aktywności fizycznej.';

  @override
  String get alignSuggestControlSpending => 'Kontroluj wydatki.';

  @override
  String get alignSuggestLogGoals =>
      'Zapisz coś dla swoich długoterminowych celów.';

  @override
  String get alignSuggestImproveSleep => 'Popraw jakość snu.';

  @override
  String get alignSuggestSolidDiscipline => 'Dzisiaj dobra dyscyplina.';

  @override
  String get alignSuggestStartLogging =>
      'Zapisz dziś jedną rzecz — wynik zaczyna się od tego, co rzeczywiście rejestrujesz.';

  @override
  String get alignNoDataYet => 'Nie ma jeszcze danych';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — poza kursem · 10 — pełna zgodność · dzisiaj $score';
  }

  @override
  String get profileChronicDiabetes => 'Cukrzyca';

  @override
  String get profileChronicHypertension => 'Nadciśnienie';

  @override
  String get profileChronicAsthma => 'Astma';

  @override
  String get profileChronicHeart => 'Choroba serca';

  @override
  String get profileChronicThyroid => 'Tarczyca';

  @override
  String get profileChronicOther => 'Inne';

  @override
  String get profileFieldSelectPlaceholder => 'Wybierz…';

  @override
  String get backupTitle => 'Kopia zapasowa i przywracanie';

  @override
  String get backupLoadingTitle => 'Wczytywanie';

  @override
  String get backupLoadingMessage =>
      'Przygotowywanie narzędzi kopii zapasowej…';

  @override
  String get backupToolsUnavailable => 'Narzędzia kopii zapasowej niedostępne';

  @override
  String get backupSectionBackup => 'Kopia zapasowa';

  @override
  String get backupPartialScopeNotice =>
      'Zawiera wyłącznie kategorie, wpisy i plany pomiarów, wpisy dziennika oraz zapisy usunięć. Bazy modułów i pozostałe dane aplikacji nie są uwzględniane. Nie jest to pełna kopia zapasowa LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'Wyeksportowany plik JSON nie jest zaszyfrowany. Jest zapisywany w LifeOS na tym urządzeniu; ten ekran nie udostępnia plików ani nie przenosi ich do iCloud lub Google Drive. Odinstalowanie aplikacji lub utrata urządzenia może usunąć tę kopię.';

  @override
  String get backupExportToFile => 'Eksportuj kopię zapasową do pliku';

  @override
  String backupExportedTo(String path) {
    return 'Wyeksportowano do $path';
  }

  @override
  String backupLastExport(String path) {
    return 'Ostatni eksport: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'Czas eksportu: $dateTime';
  }

  @override
  String get backupSectionRestore => 'Przywracanie';

  @override
  String get backupRestoreMode => 'Tryb przywracania';

  @override
  String get backupModeReplace => 'Zastąp';

  @override
  String get backupFilePickerUnsupported =>
      'Wybór pliku nie jest jeszcze obsługiwany';

  @override
  String get backupChooseFile => 'Wybierz plik kopii zapasowej';

  @override
  String get backupPasteFilePath => 'Wklej ścieżkę pliku';

  @override
  String get backupLoadPreview => 'Wczytaj podgląd';

  @override
  String get backupReplaceWarning => 'Zastąpienie nadpisze dane lokalne.';

  @override
  String get backupRestoreButton => 'Przywróć kopię zapasową';

  @override
  String get backupPreviewTitle => 'Podgląd';

  @override
  String backupPreviewSchema(String version) {
    return 'Schemat: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'Czas eksportu: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'Kategorie: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'Wpisy: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'Plany: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'Wpisy dziennika: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Pominięte nieprawidłowe elementy: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Przywrócić kopię zapasową?';

  @override
  String get backupRestoreDialogBody =>
      'To zastąpi dane lokalne. Upewnij się, że masz bezpieczną kopię zapasową.';

  @override
  String get backupCancel => 'Anuluj';

  @override
  String get backupRestoreConfirm => 'Przywróć';

  @override
  String get backupRestoreCompleted => 'Przywracanie zakończone';

  @override
  String get privacyTitle => 'Prywatność i dane';

  @override
  String get privacyYourDataTitle => 'Twoje dane';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS przechowuje dane przede wszystkim na Twoim urządzeniu.';

  @override
  String get privacyYourDataBody2 =>
      'Wpisy, kategorie, plany i notatki są zapisywane lokalnie w pamięci aplikacji.';

  @override
  String get privacyYourDataBody3 =>
      'Opcjonalna synchronizacja, AI online, zewnętrzne źródła danych i raporty awarii mogą wysyłać dane do dostawców zgodnie z własnymi ustawieniami lub zatwierdzeniami.';

  @override
  String get privacySyncTitle => 'Synchronizacja (opcjonalna)';

  @override
  String get privacySyncBody1 =>
      'Jeśli włączysz synchronizację w chmurze dla zalogowanego konta, obsługiwane pomiary i wpisy zostaną skopiowane na to konto.';

  @override
  String get privacySyncBody2 =>
      'Synchronizacja nie jest pełną kopią zapasową. Aktualizacje lub usunięcia mogą zastąpić zapisy na różnych urządzeniach.';

  @override
  String get privacySyncBody3 =>
      'Możesz korzystać z LifeOS bez włączania synchronizacji.';

  @override
  String get privacyBackupTitle => 'Kopia zapasowa i eksport';

  @override
  String get privacyBackupBody1 =>
      'Narzędzia kopii zapasowej eksportują obsługiwane dane wskazane na ekranie kopii zapasowej.';

  @override
  String get privacyBackupBody2 =>
      'Ekran kopii zapasowej pokazuje zakres i lokalizację zapisanego pliku. Wyeksportowane pliki są niezależne od synchronizacji w chmurze.';

  @override
  String get privacyBackupBody3 =>
      'Wyeksportowane pliki mogą zawierać wrażliwe informacje.';

  @override
  String get privacyLogsTitle => 'Logi i diagnostyka';

  @override
  String get privacyLogsBody1 =>
      'LifeOS przechowuje na urządzeniu logi techniczne pomagające diagnozować problemy.';

  @override
  String get privacyLogsBody2 =>
      'Szczegółowość logów lokalnych i wysyłanie raportów awarii to osobne ustawienia.';

  @override
  String get privacyDiagnosticsLogsLabel => 'Logi diagnostyczne';

  @override
  String get privacyVerbosityQuiet => 'Ograniczone';

  @override
  String get privacyVerbosityNormal => 'Zwykłe';

  @override
  String get privacyVerbosityVerbose => 'Szczegółowe';

  @override
  String get privacyVerbosityHelp =>
      'Tryb Ograniczone zapisuje tylko ostrzeżenia i błędy. Tryb Szczegółowe dodaje więcej informacji przydatnych pomocy technicznej.';

  @override
  String get privacyCrashReportsTitle => 'Raporty awarii';

  @override
  String get privacyCrashReportsBody =>
      'Raportowanie awarii pozostaje wyłączone, dopóki nie włączysz go wyraźnie. Pola użytkownika i e-mail są usuwane przed wysłaniem; techniczny kontekst błędu może pozostać. Możesz ponownie wyłączyć tę funkcję.';

  @override
  String get privacyCrashReportsToggle => 'Wysyłaj opcjonalne raporty awarii';

  @override
  String get privacyControlTitle => 'Twoja kontrola';

  @override
  String get privacyControlBody1 =>
      'Usuwaj lub archiwizuj dane w dowolnej chwili';

  @override
  String get privacyControlBody2 => 'Eksportuj lub przywracaj dane';

  @override
  String get privacyControlBody3 => 'Wyłącz synchronizację';

  @override
  String get privacyControlBody4 => 'Wyczyść logi';

  @override
  String get privacyPolicyTitle => 'Polityka prywatności';

  @override
  String get privacyPolicyButton => 'Zobacz politykę prywatności';

  @override
  String get healthConnectAppleHealthDescription =>
      'Połącz z Apple Health, aby automatycznie synchronizować dane';

  @override
  String get healthConnectHealthConnectDescription =>
      'Połącz z Google Health Connect, aby automatycznie synchronizować dane';

  @override
  String healthConnectLastSync(String time) {
    return 'Ostatnia synchronizacja: $time';
  }

  @override
  String get healthConnectDataPermissions => 'Uprawnienia do danych';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'Odmówiono uprawnienia: $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle =>
      'Rozstrzyganie konfliktów danych';

  @override
  String get healthConnectConflictResolutionDescription =>
      'Gdy dla tego samego parametru istnieją dane ręczne i automatyczne:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'Preferuj automatyczne (domyślnie)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'Używa danych z urządzeń do noszenia/API. Wpisy ręczne pozostają jako odniesienie.';

  @override
  String get healthConnectPreferManualLabel => 'Preferuj ręczne';

  @override
  String get healthConnectPreferManualDescription =>
      'Gdy istnieją oba rodzaje danych, wpisy ręczne zastępują automatyczne.';

  @override
  String get healthConnectMetricSteps => 'Kroki';

  @override
  String get healthConnectMetricWorkouts => 'Treningi';

  @override
  String get healthConnectMetricActiveMinutes => 'Minuty aktywności';

  @override
  String get healthConnectMetricSleepDuration => 'Czas snu';

  @override
  String get healthConnectMetricSleepStages => 'Fazy snu';

  @override
  String get healthConnectMetricRestingHeartRate => 'Tętno spoczynkowe';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'Ciśnienie krwi';

  @override
  String get quickAddTitle => 'Szybkie dodawanie';

  @override
  String quickAddDateLabel(String date) {
    return 'Data: $date';
  }

  @override
  String get quickAddEmptyTitle => 'Brak przypiętych kategorii';

  @override
  String get quickAddEmptyMessage =>
      'Przypnij kategorie, aby korzystać z szybkiego dodawania.';

  @override
  String get quickAddAddAllFilled => 'Dodaj wszystkie uzupełnione';

  @override
  String get quickAddNothingToAdd => 'Nie ma nic do dodania';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Dodane wpisy: $_temp0';
  }

  @override
  String get quickAddInvalidNumber => 'Nieprawidłowa liczba';

  @override
  String get quickAddNoteTooltip => 'Notatka';

  @override
  String get quickAddDone => 'Gotowe';

  @override
  String get quickAddTextLabel => 'Tekst';

  @override
  String get quickAddValueLabel => 'Wartość';

  @override
  String get quickAddNoteLabel => 'Notatka';

  @override
  String quickAddAddedSingle(String title) {
    return 'Dodano: $title';
  }

  @override
  String get quickAddAddButton => 'Dodaj';

  @override
  String get quickAddUndo => 'COFNIJ';

  @override
  String get quickAddUndone => 'Cofnięto';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'Gdy zapiszesz więcej nauki, mentor zacznie udzielać osobistych sugestii na podstawie tych danych.';

  @override
  String get healthScoreEmptyMessage =>
      'Wynik gotowości jest obliczany z Twoich rzeczywistych danych zdrowotnych. Połącz Apple Health lub zapisuj sen, aktywność i HRV — wynik pojawi się tutaj.';

  @override
  String get healthScoreEmptyCta => 'Połącz dane zdrowotne';

  @override
  String get financeDeleteConfirmTitle => 'Usunąć?';

  @override
  String get financeDeleteConfirmBody =>
      'Czy na pewno chcesz usunąć ten element? Tej operacji nie można cofnąć.';

  @override
  String get financeDeleteCancel => 'Anuluj';

  @override
  String get financeDeleteConfirm => 'Usuń';

  @override
  String get healthStressHistoryEmpty => 'Nie ma jeszcze zapisów stresu';

  @override
  String get healthTrainingEmpty =>
      'Nie ma jeszcze programów treningowych. Dodaj pierwszy, aby zacząć.';

  @override
  String get healthTrainingNewProgram => 'Nowy program';

  @override
  String get healthTrainingEditProgram => 'Edytuj program';

  @override
  String get healthTrainingProgramName => 'Nazwa programu';

  @override
  String get healthTrainingTypeStrength => 'Siłowy';

  @override
  String get healthTrainingTypeCardio => 'Cardio';

  @override
  String get healthTrainingTypeStretch => 'Rozciąganie';

  @override
  String get healthTrainingTypeSport => 'Sport';

  @override
  String get healthTrainingWeeklyFrequency => 'Częstotliwość tygodniowa';

  @override
  String get healthTrainingDurationMin => 'Czas trwania (min)';

  @override
  String get healthTrainingIntensityLow => 'Niska';

  @override
  String get healthTrainingIntensityModerate => 'Umiarkowana';

  @override
  String get healthTrainingIntensityHigh => 'Wysoka';

  @override
  String get healthTrainingNotes => 'Notatki';

  @override
  String get healthTrainingActive => 'Aktywny';

  @override
  String get healthTrainingCancel => 'Anuluj';

  @override
  String get healthTrainingSave => 'Zapisz';

  @override
  String get healthTrainingUnnamed => 'Bez nazwy';

  @override
  String get healthTrainingPerWeekShort => '×/tydzień';

  @override
  String get healthTrainingMinutesShort => 'min';

  @override
  String get healthNutritionEmpty =>
      'Nie ma jeszcze planów żywieniowych. Dodaj pierwszy, aby zacząć.';

  @override
  String get healthNutritionAddPlan => 'Dodaj plan';

  @override
  String get healthNutritionNewPlan => 'Nowy plan';

  @override
  String get healthNutritionEditPlan => 'Edytuj plan';

  @override
  String get healthNutritionPlanName => 'Nazwa planu';

  @override
  String get healthNutritionTypeDaily => 'Dzienny';

  @override
  String get healthNutritionTypeWeekly => 'Tygodniowy';

  @override
  String get healthNutritionTargetCalories => 'Docelowe kalorie';

  @override
  String get healthNutritionProteinG => 'Białko (g)';

  @override
  String get healthNutritionCarbsG => 'Węglowodany (g)';

  @override
  String get healthNutritionFatsG => 'Tłuszcze (g)';

  @override
  String get healthNutritionMealsPerDay => 'Posiłki dziennie';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba posiłków: $_temp0';
  }

  @override
  String get healthNutritionNotes => 'Notatki';

  @override
  String get healthNutritionActive => 'Aktywny';

  @override
  String get healthNutritionCancel => 'Anuluj';

  @override
  String get healthNutritionSave => 'Zapisz';

  @override
  String get healthNutritionUnnamed => 'Bez nazwy';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'Nie ma jeszcze leków ani suplementów. Dodaj pierwszy element, aby zacząć.';

  @override
  String get healthMedsAddItem => 'Dodaj lek / suplement';

  @override
  String get healthMedsNewItem => 'Nowy element';

  @override
  String get healthMedsEditItem => 'Edytuj element';

  @override
  String get healthMedsName => 'Nazwa';

  @override
  String get healthMedsTypeMedication => 'Lek';

  @override
  String get healthMedsTypeSupplement => 'Suplement';

  @override
  String get healthMedsDose => 'Dawka';

  @override
  String get healthMedsFrequencyDaily => 'Codziennie';

  @override
  String get healthMedsFrequencyWeekly => 'Co tydzień';

  @override
  String get healthMedsNotes => 'Notatki';

  @override
  String get healthMedsActive => 'Aktywny';

  @override
  String get healthMedsCancel => 'Anuluj';

  @override
  String get healthMedsSave => 'Zapisz';

  @override
  String get healthMedsUnnamed => 'Bez nazwy';

  @override
  String get healthRoutineEmpty =>
      'Nie ma jeszcze rutyn. Dodaj pierwszą, aby zacząć.';

  @override
  String get healthRoutineAddRoutine => 'Dodaj rutynę';

  @override
  String get healthRoutineNewRoutine => 'Nowa rutyna';

  @override
  String get healthRoutineEditRoutine => 'Edytuj rutynę';

  @override
  String get healthRoutineName => 'Nazwa rutyny';

  @override
  String get healthRoutineTypeDaily => 'Dzienna';

  @override
  String get healthRoutineTypeWeekly => 'Tygodniowa';

  @override
  String get healthRoutineCategoryHealth => 'Zdrowie';

  @override
  String get healthRoutineCategoryMindset => 'Nastawienie';

  @override
  String get healthRoutineCategoryMobility => 'Mobilność';

  @override
  String get healthRoutineCategoryRecovery => 'Regeneracja';

  @override
  String get healthRoutineNotes => 'Notatki';

  @override
  String get healthRoutineReminder => 'Przypomnienie';

  @override
  String get healthRoutineActive => 'Aktywna';

  @override
  String get healthRoutineCancel => 'Anuluj';

  @override
  String get healthRoutineSave => 'Zapisz';

  @override
  String get healthRoutineUnnamed => 'Bez nazwy';

  @override
  String get healthRecoveryScreenTitle => 'Centrum regeneracji';

  @override
  String get healthRecoveryLogTooltip => 'Zapisz dane snu';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'Ocena snu opiera się na zaleceniach AASM. HRV i tętno spoczynkowe korzystają z trendów własnej wartości wyjściowej, a nie uniwersalnych progów.';

  @override
  String get healthRecoveryEmpty =>
      'Nie ma jeszcze danych regeneracji. Zapisz sen, HRV lub tętno, aby zobaczyć spostrzeżenia o regeneracji.';

  @override
  String get healthRecoveryEmptyCta => 'Zapisz dane snu';

  @override
  String get healthRecoverySleepError => 'Błąd wczytywania danych snu';

  @override
  String get healthRecoverySleepDurationTitle => 'Czas snu';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'Średnia z 7 dni: $hours godz.';
  }

  @override
  String get healthRecoveryMeetsAasm => 'Spełnia AASM';

  @override
  String get healthRecoveryBelowAasm => 'Poniżej AASM (co najmniej 7 godz.)';

  @override
  String get healthRecoverySleepDebtTitle => 'Dług snu (7 dni)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'Poniżej celu AASM o $hours godz.';
  }

  @override
  String get healthRecoveryHrvTitle => 'Wartość wyjściowa HRV (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'Osobista wartość wyjściowa z 21 dni. Nie stosuje się uniwersalnych progów.';

  @override
  String get healthRecoveryRhrTitle => 'Wyjściowe tętno spoczynkowe';

  @override
  String get healthRecoveryRhrNote =>
      'Tętno spoczynkowe podwyższone względem własnej wartości wyjściowej może wskazywać na niepełną regenerację.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'Obecnie: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'Wartość wyjściowa: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'Wynik gotowości';

  @override
  String get healthStressScreenTitle => 'Stres i umysł';

  @override
  String get healthStressLogTooltip => 'Zapisz dane stresu';

  @override
  String get healthStressPss10Title =>
      'Kwestionariusz odczuwanego stresu PSS-10';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Ostatni wynik: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Ukończono: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10 mierzy odczuwany stres na podstawie samoopisu. Nie służy do diagnozy ani nie wyznacza progów punktowych.';

  @override
  String get healthStressDailyLogTitle => 'Dzienny zapis stresu';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'W tym tygodniu: liczba wpisów $_temp0, $average';
  }

  @override
  String get healthStressDailyHint =>
      'Szybki codzienny zapis (0–10). Używany, gdy PSS-10 jest niedostępny.';

  @override
  String get healthStressLogToday => 'Zapisz dzisiejszy stres';

  @override
  String get healthStressBreathworkTitle => 'Ćwiczenia oddechowe i medytacja';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba sesji w tym tygodniu: $_temp0';
  }

  @override
  String get healthStressBreathworkNote =>
      'Modyfikator behawioralny: dodaje do +5 do wyniku stresu (limit)';

  @override
  String get healthStressMoodTitle => 'Nastrój i funkcje poznawcze';

  @override
  String get healthStressMoodEmpty =>
      'W tym okresie nie ma zapisów nastroju. Zapisz nastrój na ekranie Dzisiaj.';

  @override
  String get healthStressMoodSummaryTitle => 'Podsumowanie nastroju';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wpisów nastroju w tym okresie: $_temp0';
  }

  @override
  String get healthStressCorrelationTitle => 'Spostrzeżenia o korelacjach';

  @override
  String get healthStressCorrelationEmpty =>
      'Korelacje stresu, snu i HRV pojawią się tutaj, gdy zbierze się wystarczająca ilość danych.';

  @override
  String get healthStressCorrelationNote =>
      'Korelacja nie oznacza przyczynowości. To wyłącznie zaobserwowane wzorce.';

  @override
  String get healthPss10ResultDisclaimer =>
      'Ten wynik odzwierciedla odczuwany stres z ostatniego miesiąca. Nie jest diagnozą kliniczną. Jeśli doświadczasz znacznego stresu, rozważ rozmowę ze specjalistą medycznym.';

  @override
  String get healthPss10Reference =>
      'Źródło: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'Nigdy';

  @override
  String get healthPss10OptionAlmostNever => 'Prawie nigdy';

  @override
  String get healthPss10OptionSometimes => 'Czasami';

  @override
  String get healthPss10OptionFairlyOften => 'Dość często';

  @override
  String get healthPss10OptionVeryOften => 'Bardzo często';

  @override
  String get healthPss10Question1 =>
      'Jak często w ostatnim miesiącu zdarzało Ci się odczuwać zdenerwowanie z powodu czegoś niespodziewanego?';

  @override
  String get healthPss10Question2 =>
      'Jak często w ostatnim miesiącu pojawiało się poczucie braku kontroli nad ważnymi sprawami w Twoim życiu?';

  @override
  String get healthPss10Question3 =>
      'Jak często w ostatnim miesiącu zdarzało Ci się czuć napięcie i stres?';

  @override
  String get healthPss10Question4 =>
      'Jak często w ostatnim miesiącu pojawiała się pewność, że potrafisz poradzić sobie z osobistymi problemami?';

  @override
  String get healthPss10Question5 =>
      'Jak często w ostatnim miesiącu pojawiało się poczucie, że sprawy układają się po Twojej myśli?';

  @override
  String get healthPss10Question6 =>
      'Jak często w ostatnim miesiącu zdarzało Ci się czuć, że nie radzisz sobie ze wszystkimi rzeczami, które musisz zrobić?';

  @override
  String get healthPss10Question7 =>
      'Jak często w ostatnim miesiącu udawało Ci się panować nad rozdrażnieniem w swoim życiu?';

  @override
  String get healthPss10Question8 =>
      'Jak często w ostatnim miesiącu pojawiało się poczucie panowania nad sytuacją?';

  @override
  String get healthPss10Question9 =>
      'Jak często w ostatnim miesiącu zdarzało Ci się złościć z powodu rzeczy, nad którymi nie masz kontroli?';

  @override
  String get healthPss10Question10 =>
      'Jak często w ostatnim miesiącu pojawiało się poczucie, że trudności narastają tak bardzo, że nie potrafisz ich pokonać?';

  @override
  String get healthTimelinePreventiveTitle => 'Badania profilaktyczne';

  @override
  String get healthTimelineDueOverdue => 'Do wykonania / Po terminie';

  @override
  String get healthTimelineUpcoming => 'Nadchodzące';

  @override
  String get healthTimelineHistory => 'Historia';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'Ogólne przypomnienia o zdrowiu. Po indywidualne zalecenia skonsultuj się ze swoim specjalistą medycznym.';

  @override
  String get healthAnalyticsCorrelationTitle => 'Macierz korelacji';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'Analiza wymaga danych z co najmniej kilku tygodni';

  @override
  String get healthAnalyticsPerformanceTitle => 'Analiza sprawności';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'Nie wykryto problemów ze sprawnością';

  @override
  String get healthAnalyticsDeficiencyTitle => 'Wykrywanie niedoborów';

  @override
  String get healthAnalyticsNoDeficiencies => 'Nie wykryto niedoborów';

  @override
  String get healthAnalyticsInjuryTitle => 'Przewidywanie urazów';

  @override
  String get healthAnalyticsLoadError => 'Nie udało się wczytać danych';

  @override
  String get healthFitnessLoadError => 'Nie udało się wczytać danych';

  @override
  String get educationAnalyticsEmpty =>
      'Nie ma jeszcze aktywności nauki. Analizy pojawią się po dodaniu przedmiotów i zapisaniu sesji.';

  @override
  String get educationAnalyticsNoSubjects =>
      'Brak zapisanej nauki w tym okresie.';

  @override
  String get educationAnalyticsError => 'Nie udało się wczytać analiz.';

  @override
  String get educationAnalyticsUnitHours => 'godz.';

  @override
  String get educationAnalyticsUnitDays => 'Dni';

  @override
  String get trackersTitle => 'Pomiary';

  @override
  String get trackersAddTooltip => 'Dodaj pomiar';

  @override
  String get trackersSegmentActive => 'Aktywne';

  @override
  String get trackersSegmentArchived => 'Zarchiwizowane';

  @override
  String get trackersEmptyActive => 'Nie ma jeszcze pomiarów.';

  @override
  String get trackersEmptyArchived => 'Brak zarchiwizowanych pomiarów.';

  @override
  String get trackersMenuEdit => 'Edytuj';

  @override
  String get trackersMenuPin => 'Przypnij';

  @override
  String get trackersMenuUnpin => 'Odepnij';

  @override
  String get trackersMenuMoveUp => 'Przesuń przypięty wyżej';

  @override
  String get trackersMenuMoveDown => 'Przesuń przypięty niżej';

  @override
  String get trackersMenuArchive => 'Archiwizuj';

  @override
  String get trackersMenuUnarchive => 'Przywróć z archiwum';

  @override
  String get trackersMaxPinned => 'Maksymalnie 6 przypiętych';

  @override
  String get trackersInvalidTarget => 'Nieprawidłowa wartość docelowa';

  @override
  String get trackersSheetNewTitle => 'Nowy pomiar';

  @override
  String get trackersSheetEditTitle => 'Edytuj pomiar';

  @override
  String get trackersFieldTitle => 'Tytuł';

  @override
  String get trackersFieldValueType => 'Rodzaj wartości';

  @override
  String get trackersFieldUnit => 'Jednostka (opcjonalnie)';

  @override
  String get trackersFieldEnableTarget => 'Włącz cel';

  @override
  String get trackersFieldTargetValue => 'Wartość docelowa';

  @override
  String get trackersFieldTargetDirection => 'Kierunek celu';

  @override
  String get trackersFieldAggregation => 'Agregacja';

  @override
  String get trackersFieldScaleMin => 'Minimum skali';

  @override
  String get trackersFieldScaleMax => 'Maksimum skali';

  @override
  String get trackersFieldIcon => 'Ikona';

  @override
  String get trackersFieldColor => 'Kolor';

  @override
  String get trackersDirectionAtLeast => 'Co najmniej';

  @override
  String get trackersDirectionAtMost => 'Co najwyżej';

  @override
  String get trackersDirectionExact => 'Dokładnie';

  @override
  String get trackersAggregationSum => 'Suma';

  @override
  String get trackersAggregationAverage => 'Średnia';

  @override
  String get trackersAggregationLast => 'Ostatnia';

  @override
  String get trackersButtonCancel => 'Anuluj';

  @override
  String get trackersButtonSave => 'Zapisz';

  @override
  String get trackersTypeBoolean => 'Tak/Nie';

  @override
  String get trackersTypeText => 'Tekst';

  @override
  String get trackersTypeScale => 'Skala';

  @override
  String get trackersTypeNumeric => 'Liczbowa';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'Liczbowa ($unit)';
  }

  @override
  String get trackersIconFitness => 'Sprawność';

  @override
  String get trackersIconFood => 'Jedzenie';

  @override
  String get trackersIconMoney => 'Pieniądze';

  @override
  String get trackersIconRead => 'Czytanie';

  @override
  String get trackersIconMood => 'Nastrój';

  @override
  String get trackersIconWater => 'Woda';

  @override
  String get trackersIconSleep => 'Sen';

  @override
  String get trackersIconCheck => 'Zaznaczenie';

  @override
  String get trackersIconStar => 'Gwiazda';

  @override
  String get trackersColorDefault => 'Domyślny';

  @override
  String get trackersColorBlue => 'Niebieski';

  @override
  String get trackersColorGreen => 'Zielony';

  @override
  String get trackersColorOrange => 'Pomarańczowy';

  @override
  String get trackersColorPurple => 'Fioletowy';

  @override
  String get trackersColorPink => 'Różowy';

  @override
  String get trackersColorRed => 'Czerwony';

  @override
  String get trackersColorTeal => 'Turkusowy';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Usunięte wpisy';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Nie ma usuniętych wpisów do przywrócenia.';

  @override
  String get trackerDetailRestoreEntry => 'Przywróć';

  @override
  String get trackerDetailRestoreExplanation =>
      'Przywrócenie ponownie dodaje do tego pomiaru tę samą wartość, datę i notatkę.';

  @override
  String get trackerDetailTitle => 'Pomiar';

  @override
  String get trackerDetailNotFound => 'Nie znaleziono pomiaru';

  @override
  String get trackerDetailAddEntryTooltip => 'Dodaj wpis';

  @override
  String get trackerDetailEmptyEntries => 'Nie ma jeszcze wpisów.';

  @override
  String get trackerDetailMenuEdit => 'Edytuj';

  @override
  String get trackerDetailMenuDelete => 'Usuń';

  @override
  String get trackerDetailDeleteDialogTitle => 'Usunąć wpis?';

  @override
  String get trackerDetailDeleteDialogBody => 'To usunie wpis z pomiaru.';

  @override
  String get trackerDetailButtonCancel => 'Anuluj';

  @override
  String get trackerDetailButtonDelete => 'Usuń';

  @override
  String get trackerDetailButtonSave => 'Zapisz';

  @override
  String get trackerDetailEntrySheetNewTitle => 'Nowy wpis';

  @override
  String get trackerDetailEntrySheetEditTitle => 'Edytuj wpis';

  @override
  String get trackerDetailPickDate => 'Wybierz datę';

  @override
  String get trackerDetailPickTime => 'Wybierz godzinę';

  @override
  String get trackerDetailEntryDone => 'Wykonano';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'Wartość ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'Tekst';

  @override
  String get trackerDetailEntryFieldValue => 'Wartość';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'Wartość ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'Notatka (opcjonalnie)';

  @override
  String get trackerDetailValueDone => 'Wykonano';

  @override
  String get trackerDetailValueNotDone => 'Nie wykonano';

  @override
  String get trackerDetailValueText => 'Tekst';

  @override
  String get trackerDetailTypeBoolean => 'Tak/Nie';

  @override
  String get trackerDetailTypeText => 'Tekst';

  @override
  String get trackerDetailTypeScale => 'Skala';

  @override
  String get trackerDetailTypeNumeric => 'Liczbowa';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'Liczbowa ($unit)';
  }

  @override
  String get archiveTitle => 'Centrum archiwum';

  @override
  String get archiveActionCancel => 'Anuluj';

  @override
  String get archiveActionSelect => 'Wybierz';

  @override
  String get archiveSearchLabel => 'Szukaj zarchiwizowanych kategorii';

  @override
  String get archiveEmptyTitle => 'Brak zarchiwizowanych kategorii';

  @override
  String get archiveEmptyMessage =>
      'Zarchiwizowane kategorie pojawią się tutaj.';

  @override
  String archiveArchivedOn(String date) {
    return 'Zarchiwizowano $date';
  }

  @override
  String get archiveMenuUnarchive => 'Przywróć z archiwum';

  @override
  String get archiveMenuDeletePermanently => 'Usuń trwale';

  @override
  String archiveSelectedCount(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get archiveBulkDelete => 'Usuń';

  @override
  String archiveBulkUnarchive(int count) {
    return 'Przywróć z archiwum ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'Przywrócić „$title” z archiwum?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'Przywrócić wybrane kategorie z archiwum?';

  @override
  String get archiveDialogCancel => 'Anuluj';

  @override
  String get archiveDialogUnarchive => 'Przywróć z archiwum';

  @override
  String get archiveDialogDeletePermanently => 'Usuń trwale';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'Trwale usunąć „$title”?';
  }

  @override
  String get archiveDeleteOneBody =>
      'Tej operacji nie można cofnąć. Pomiar, jego wpisy i plany zostaną usunięte. Usunięcie w chmurze wymaga połączenia i pozostanie oczekujące do potwierdzenia.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Trwale usunąć kategorie w liczbie $_temp0?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Tej operacji nie można cofnąć. Te pomiary, ich wpisy i plany zostaną usunięte. Usunięcie w chmurze wymaga połączenia i pozostanie oczekujące do potwierdzenia.';

  @override
  String get archiveRemotePending =>
      'Usunięcie w chmurze nie zostało jeszcze potwierdzone. Połącz się z internetem i spróbuj ponownie.';

  @override
  String get archiveDeletedLocally =>
      'Usunięto z tego urządzenia. Usunięcie w chmurze oczekuje.';

  @override
  String get archiveRemoteConfirmed => 'Usunięcie w chmurze potwierdzone.';

  @override
  String get archiveSelectionChanged =>
      'Archiwum się zmieniło. Sprawdź wybór i spróbuj ponownie.';

  @override
  String get archiveSnackRestored => 'Przywrócono';

  @override
  String get archiveSnackDeleted => 'Usunięto trwale';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Trwale usunięte kategorie: $_temp0';
  }

  @override
  String get archiveDateToday => 'dzisiaj';

  @override
  String get archiveDateYesterday => 'wczoraj';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0 temu';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'dnia $day.$month.$year';
  }

  @override
  String get exportTitle => 'Eksport';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionCategory => 'Kategoria';

  @override
  String get exportSectionDateRange => 'Zakres dat';

  @override
  String get exportSectionPreview => 'Podgląd';

  @override
  String get exportAllCategories => 'Wszystkie kategorie';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (zarchiwizowana)';
  }

  @override
  String get exportFieldCategory => 'Kategoria';

  @override
  String get exportIncludeArchived => 'Uwzględnij zarchiwizowane kategorie';

  @override
  String get exportRangeCustom => 'Własny';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wpisów do eksportu: $_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'Pominięte nieprawidłowe elementy: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'Zakres: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'Kategoria: $label';
  }

  @override
  String get exportButtonExport => 'Eksportuj do pliku';

  @override
  String get exportButtonExporting => 'Eksportowanie…';

  @override
  String get exportLastPathTitle => 'Ścieżka ostatniego eksportu';

  @override
  String get exportCopyPath => 'Kopiuj ścieżkę';

  @override
  String get exportSnackPathCopied => 'Ścieżka skopiowana';

  @override
  String get exportErrorTitle => 'Eksport nie powiódł się';

  @override
  String get exportSnackFailed => 'Eksport nie powiódł się';

  @override
  String get exportSnackDone => 'Wyeksportowano';

  @override
  String get searchTitle => 'Szukaj';

  @override
  String searchTabEntries(int count) {
    return 'Wpisy ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'Kategorie ($count)';
  }

  @override
  String get searchLoadingTitle => 'Wczytywanie';

  @override
  String get searchLoadingMessage => 'Przygotowywanie wyszukiwania…';

  @override
  String get searchTypeToSearchTitle => 'Wpisz, aby wyszukać';

  @override
  String get searchEntriesHint =>
      'Szukaj wpisów według notatki, wartości lub kategorii.';

  @override
  String get searchCategoriesHint => 'Szukaj kategorii według tytułu.';

  @override
  String get searchNoResultsTitle => 'Brak wyników';

  @override
  String get searchNoResultsMessage => 'Spróbuj innego wyszukiwania.';

  @override
  String get searchAreasOffNote =>
      'Wpisy z wyłączonych kategorii pamięci nie są przeszukiwane.';

  @override
  String get searchAreasOffOpen => 'Otwórz ustawienia pamięci';

  @override
  String searchShowingLatest(int count) {
    return 'Wyświetlane ostatnie elementy: $count (zawęź wyszukiwanie, aby zobaczyć więcej)';
  }

  @override
  String get searchFieldLabel => 'Szukaj';

  @override
  String get searchFilterAll => 'Wszystkie';

  @override
  String get searchFilterCustom => 'Własne';

  @override
  String get searchIncludeArchived => 'Uwzględnij zarchiwizowane';

  @override
  String get searchFieldCategory => 'Kategoria';

  @override
  String get searchAllCategories => 'Wszystkie kategorie';

  @override
  String get searchCategoryArchived => 'Zarchiwizowana';

  @override
  String get searchCategoryActive => 'Aktywna';

  @override
  String get searchErrorTitle => 'Nie udało się wczytać wyszukiwania';

  @override
  String get healthLogsTitle => 'Logi działania';

  @override
  String get healthLogsLoadingTitle => 'Wczytywanie logów';

  @override
  String get healthLogsLoadingMessage =>
      'Pobieranie ostatnich logów działania…';

  @override
  String get healthLogsErrorTitle => 'Nie udało się wczytać logów';

  @override
  String get healthLogsRetry => 'Spróbuj ponownie';

  @override
  String get healthLogsFilterAll => 'Wszystkie';

  @override
  String get healthLogsFilterError => 'Błąd';

  @override
  String get healthLogsFilterWarn => 'Ostrzeżenie';

  @override
  String get healthLogsFilterInfo => 'Informacja';

  @override
  String get healthLogsCopy => 'Kopiuj';

  @override
  String get healthLogsExport => 'Eksportuj';

  @override
  String get healthLogsClear => 'Wyczyść';

  @override
  String healthLogsShowingLatest(int count) {
    return 'Wyświetlane ostatnie elementy: $count';
  }

  @override
  String get healthLogsEmptyTitle => 'Nie ma jeszcze logów';

  @override
  String get healthLogsEmptyMessage => 'Logi działania pojawią się tutaj.';

  @override
  String get healthLogsEmptyFilterTitle => 'Brak logów dla tego filtra';

  @override
  String get healthLogsEmptyFilterMessage => 'Spróbuj innego filtra.';

  @override
  String get healthLogsSnackCopied => 'Skopiowano';

  @override
  String get healthLogsExportUnsupported =>
      'Eksport nie jest jeszcze obsługiwany';

  @override
  String healthLogsExportedTo(String path) {
    return 'Wyeksportowano do $path';
  }

  @override
  String get healthLogsExportFailed => 'Eksport nie powiódł się';

  @override
  String get healthLogsClearDialogTitle =>
      'Wyczyścić wszystkie logi działania?';

  @override
  String get healthLogsClearDialogBody => 'To trwale usunie wszystkie logi.';

  @override
  String get healthLogsDialogCancel => 'Anuluj';

  @override
  String get healthLogsDialogClear => 'Wyczyść';

  @override
  String get healthLogsSnackCleared => 'Logi wyczyszczone';

  @override
  String get calendarTitle => 'Archiwum';

  @override
  String get calendarEmptyDay => 'Brak wpisów na ten dzień.';

  @override
  String get calendarUnknownLabel => 'Nieznane';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'Miesięcznie • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'Poprzedni';

  @override
  String get monthlyNextTooltip => 'Następny';

  @override
  String monthlyBestStreak(int count) {
    return 'Najlepsza seria: $count';
  }

  @override
  String get monthlyWeekdayMon => 'Pon.';

  @override
  String get monthlyWeekdayTue => 'Wt.';

  @override
  String get monthlyWeekdayWed => 'Śr.';

  @override
  String get monthlyWeekdayThu => 'Czw.';

  @override
  String get monthlyWeekdayFri => 'Pt.';

  @override
  String get monthlyWeekdaySat => 'Sob.';

  @override
  String get monthlyWeekdaySun => 'Niedz.';

  @override
  String monthlyDayDone(int done, int total) {
    return 'Wykonano: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wskaźników: $_temp0';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      many: '$hours',
      few: '$hours',
      one: '$hours',
    );
    return 'Liczba godzin: $_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      many: '$weeks',
      few: '$weeks',
      one: '$weeks',
    );
    return 'Liczba tygodni: $_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      one: '$days',
    );
    return 'Dni w tygodniu: $_temp0';
  }

  @override
  String get templatesMetaFastCycle => 'Szybki cykl';

  @override
  String get templatesMetaSustainable => 'Możliwe do utrzymania';

  @override
  String get templatesMetaLowCarbGrams => 'Poniżej 100 g węglowodanów';

  @override
  String get templatesMetaMinuteRange => '45–60 min';

  @override
  String get templatesMetaDaily => 'Codziennie';

  @override
  String get templatesDomainBloodwork => 'Krew';

  @override
  String get templatesDomainBreathing => 'Oddychanie';

  @override
  String get templatesDomainRoutine => 'Rutyna';

  @override
  String get templatesDomainDiet => 'Dieta';

  @override
  String get templatesDomainWorkout => 'Trening';

  @override
  String get templatesDomainSleep => 'Sen';

  @override
  String get templatesBreathingBoxTitle => 'Oddychanie kwadratowe';

  @override
  String get templatesBreathingBoxTagline => 'Równowaga i skupienie';

  @override
  String get templatesBreathing478Title => 'Technika 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'Wyciszenie przed snem';

  @override
  String get templatesBreathingCoherentTitle => 'Oddychanie koherentne';

  @override
  String get templatesBreathingCoherentTagline => 'Zmienność rytmu serca';

  @override
  String get templatesBreathingTriangleTitle => 'Oddychanie trójkątne';

  @override
  String get templatesBreathingTriangleTagline => 'Prosty początek';

  @override
  String get templatesBreathingExtendedTitle => 'Wydłużony wydech';

  @override
  String get templatesBreathingExtendedTagline => 'Aktywacja przywspółczulna';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'Energia i odporność';

  @override
  String get templatesRoutineMorningTitle => 'Poranna rutyna';

  @override
  String get templatesRoutineMorningTagline => 'Początek idealnego dnia';

  @override
  String get templatesRoutineEveningTitle => 'Wieczorna rutyna';

  @override
  String get templatesRoutineEveningTagline => 'Odpoczynek i przygotowanie';

  @override
  String get templatesRoutineDeepWorkTitle => 'Blok pracy głębokiej';

  @override
  String get templatesRoutineDeepWorkTagline => '90 min skupienia';

  @override
  String get templatesDietMediterraneanTitle => 'Dieta śródziemnomorska';

  @override
  String get templatesDietMediterraneanTagline => 'Zrównoważona na dłużej';

  @override
  String get templatesDietLowCarbTitle => 'Niskowęglowodanowa';

  @override
  String get templatesDietLowCarbTagline => 'Kontrola glikemii';

  @override
  String get templatesDietFasting168Title => 'Post przerywany 16/8';

  @override
  String get templatesDietFasting168Tagline => 'Elastyczność metaboliczna';

  @override
  String get templatesWorkoutPplTitle => 'Push / Pull / Legs';

  @override
  String get templatesWorkoutPplTagline => 'Klasyczna hipertrofia';

  @override
  String get templatesWorkoutFullBodyTitle => 'Całe ciało';

  @override
  String get templatesWorkoutFullBodyTagline => 'Poziom początkujący';

  @override
  String get templatesWorkoutZone2Title => 'Cardio w strefie 2';

  @override
  String get templatesWorkoutZone2Tagline => 'Wydolność mitochondrialna';

  @override
  String get templatesSleepHygieneTitle => 'Schemat higieny snu';

  @override
  String get templatesSleepHygieneTagline => 'Reset rytmu dobowego';

  @override
  String get templatesSleepBlueLightTitle =>
      'Ograniczenie niebieskiego światła';

  @override
  String get templatesSleepBlueLightTagline => 'Ochrona melatoniny';

  @override
  String get todayMoodTrendEmpty =>
      'Nie ma jeszcze wpisów nastroju. Zacznij od dzisiejszego zapisu.';

  @override
  String get todayMoodSaveError => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get todayMoodEmotionHappy => 'Szczęście';

  @override
  String get todayMoodEmotionPeaceful => 'Spokój';

  @override
  String get todayMoodEmotionMotivated => 'Motywacja';

  @override
  String get todayMoodEmotionWorried => 'Zmartwienie';

  @override
  String get todayMoodEmotionStressed => 'Stres';

  @override
  String get todayMoodEmotionTired => 'Zmęczenie';

  @override
  String get todayMoodEmotionSad => 'Smutek';

  @override
  String get todayMoodEmotionAngry => 'Złość';

  @override
  String get todayMoodEmotionFocused => 'Skupienie';

  @override
  String get todayMoodEmotionJoyful => 'Radość';

  @override
  String get todayMoodEmotionGrateful => 'Wdzięczność';

  @override
  String get todayMoodEmotionAnxious => 'Niepokój';

  @override
  String get todayMoodTriggerWork => 'Praca';

  @override
  String get todayMoodTriggerFamily => 'Rodzina';

  @override
  String get todayMoodTriggerHealth => 'Zdrowie';

  @override
  String get todayMoodTriggerMoney => 'Finanse';

  @override
  String get todayMoodTriggerRelationship => 'Relacja';

  @override
  String get todayMoodTriggerSleep => 'Sen';

  @override
  String get todayMoodTriggerOther => 'Inne';

  @override
  String get lifeMeditationOutlineNote =>
      'To zarys programu — wykonuj powyższe kroki we własnym tempie.';

  @override
  String get financePortfolioEmptyTitle => 'Nie dodano jeszcze aktywów.';

  @override
  String get financePortfolioEmptyBody =>
      'Wpisz bieżącą wartość posiadanych aktywów; wartość netto i alokacja pojawią się tutaj.';

  @override
  String get financePortfolioAddAssetButton => 'Dodaj aktywo';

  @override
  String get financePortfolioFormAddTitle => 'Dodaj aktywo';

  @override
  String get financePortfolioFormEditTitle => 'Edytuj aktywo';

  @override
  String get financePortfolioFieldName => 'Nazwa aktywa';

  @override
  String get financePortfolioFieldType =>
      'Rodzaj (np. gotówka, złoto, fundusz)';

  @override
  String get financePortfolioFieldValue => 'Bieżąca wartość';

  @override
  String get financeFormSaveButton => 'Zapisz';

  @override
  String get financeFormDeleteButton => 'Usuń';

  @override
  String get financeAssetTypeOther => 'Inne';

  @override
  String get financeBudgetEmptyTitle => 'Nie dodano jeszcze budżetów.';

  @override
  String get financeBudgetEmptyBody =>
      'Ustaw miesięczny limit dla kategorii; wydatki są obliczane automatycznie z rzeczywistych transakcji.';

  @override
  String get financeBudgetAddButton => 'Dodaj budżet';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ budżet $total';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return 'Wykorzystano $percent%';
  }

  @override
  String get financeBudgetFormAddTitle => 'Dodaj budżet';

  @override
  String get financeBudgetFormEditTitle => 'Edytuj budżet';

  @override
  String get financeBudgetFieldCategory => 'Kategoria';

  @override
  String get financeBudgetFieldLimit => 'Limit miesięczny';

  @override
  String get financeGoalsEmptyTitle => 'Nie dodano jeszcze celów.';

  @override
  String get financeGoalsEmptyBody =>
      'Ustaw cel oszczędnościowy; będziemy śledzić postęp i przewidywany termin ukończenia.';

  @override
  String get financeGoalsAddButton => 'Dodaj cel';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Aktywne cele: $_temp0 · średnia';
  }

  @override
  String get financeGoalsEtaCompleted => 'Ukończono';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      many: '$months',
      few: '$months',
      one: '$months',
    );
    return '~$_temp0 mies. · $amount/mies.';
  }

  @override
  String get financeGoalsEtaNoContribution =>
      'Nie ustawiono miesięcznej wpłaty';

  @override
  String get financeGoalsFormAddTitle => 'Dodaj cel';

  @override
  String get financeGoalsFormEditTitle => 'Edytuj cel';

  @override
  String get financeGoalsFieldName => 'Nazwa celu';

  @override
  String get financeGoalsFieldTarget => 'Kwota docelowa';

  @override
  String get financeGoalsFieldCurrent => 'Bieżąca kwota';

  @override
  String get financeGoalsFieldMonthly => 'Miesięczna wpłata';

  @override
  String get financeSubsEmptyTitle => 'Nie dodano jeszcze subskrypcji.';

  @override
  String get financeSubsEmptyBody =>
      'Dodaj aktywne subskrypcje; zobacz łączny koszt miesięczny w jednym miejscu.';

  @override
  String get financeSubsAddSubscriptionButton => 'Dodaj subskrypcję';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Aktywne subskrypcje: $_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ mies.';

  @override
  String get financeSubsPerYear => '/ rok';

  @override
  String get financeSubsFormAddTitle => 'Dodaj subskrypcję';

  @override
  String get financeSubsFormEditTitle => 'Edytuj subskrypcję';

  @override
  String get financeSubsFieldName => 'Nazwa';

  @override
  String get financeSubsFieldAmount => 'Kwota';

  @override
  String get financeSubsFieldCategory => 'Kategoria (np. rozrywka)';

  @override
  String get financeSubsPeriodMonthly => 'Miesięcznie';

  @override
  String get financeSubsPeriodYearly => 'Rocznie';

  @override
  String get diagnosticsTopBarLabel => 'Ustawienia · Diagnostyka';

  @override
  String get diagnosticsTitle => 'Diagnostyka';

  @override
  String get diagnosticsIntro =>
      'Ten plik zawiera informacje techniczne i ostatnie logi; służy do rozwiązywania problemów.';

  @override
  String get diagnosticsGenerating => 'Generowanie…';

  @override
  String get diagnosticsGenerateExport => 'Wygeneruj i eksportuj';

  @override
  String get diagnosticsExportFailed => 'Eksport nie powiódł się';

  @override
  String get diagnosticsExportSuccess => 'Dane diagnostyczne wyeksportowane';

  @override
  String get diagnosticsLastGenerated => 'Ostatnio wygenerowano';

  @override
  String get diagnosticsCopyPath => 'Kopiuj ścieżkę';

  @override
  String get diagnosticsPathCopied => 'Ścieżka skopiowana';

  @override
  String get aiJournalTitle => 'Szybki wpis';

  @override
  String get aiJournalInstruction =>
      'Opowiedz, jak minął Ci dzień, a zapiszę to za Ciebie.';

  @override
  String get aiJournalHint =>
      'Np. „Trening 45 min, sałatka z kurczakiem ~500 kcal, 2 L wypitej wody, 30 min nauki matematyki”';

  @override
  String get aiJournalSubmitButton => 'Przeanalizuj i zapisz';

  @override
  String get aiJournalStatusAnalyzing => 'Analizowanie…';

  @override
  String get aiJournalStatusApplying => 'Stosowanie…';

  @override
  String get aiJournalStatusCancelled => 'Anulowano.';

  @override
  String get aiJournalNothingApplied =>
      'Nie udało się nic zapisać — Twój tekst nadal tu jest. Spróbuj ponownie lub zapisz dane ręcznie.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Zastosowane działania: $_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI nie jest włączone. Twój tekst pozostaje; nadal możesz dodać wpis ręcznie.';

  @override
  String get healthNoTrainingYet =>
      'Nie zapisano jeszcze treningu. Użyj przycisku dodawania, aby zapisać pierwszą sesję.';

  @override
  String get healthNoBodyDataYet => 'Nie ma jeszcze danych składu ciała.';

  @override
  String get healthNoNutritionYet =>
      'Nie zapisano jeszcze odżywiania. Użyj przycisku dodawania, aby zapisać pierwszy posiłek.';

  @override
  String get healthNoMealsLogged => 'Nie zapisano dzisiaj posiłków.';

  @override
  String get healthBiologyTopBarLabel => 'Zdrowie · Biologia';

  @override
  String get healthNoVitalsYet =>
      'Nie ma jeszcze pomiarów parametrów życiowych. Użyj przycisku dodawania, aby zapisać pierwszy pomiar.';

  @override
  String get healthNoBloodPanelYet => 'Nie zapisano jeszcze panelu badań krwi.';

  @override
  String get healthNoNutrientPanelYet =>
      'Nie zapisano jeszcze panelu składników odżywczych.';

  @override
  String get healthSupplementStackTitle => 'Dzisiejsze suplementy';

  @override
  String get archivedCatsTitle => 'Zarchiwizowane kategorie';

  @override
  String get archivedCatsEmptyTitle => 'Brak zarchiwizowanych tytułów';

  @override
  String get archivedCatsEmptyMessage =>
      'Zarchiwizuj kategorię, aby zobaczyć ją tutaj.';

  @override
  String get archivedCatsErrorTitle =>
      'Nie udało się wczytać zarchiwizowanych kategorii';

  @override
  String get archivedCatsErrorMessage => 'Spróbuj ponownie.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'Jednostka: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'Przywróć z archiwum';

  @override
  String get archivedCatsUnarchivedSnack => 'Przywrócono kategorię z archiwum';

  @override
  String get archivedCatsActionFailedSnack => 'Operacja nie powiodła się';

  @override
  String get archivedCatsTypeBoolean => 'Tak/Nie';

  @override
  String get archivedCatsTypeText => 'Tekst';

  @override
  String get archivedCatsTypeScale => 'Skala';

  @override
  String get archivedCatsTypeNumeric => 'Liczbowa';

  @override
  String get sysRecoverySecurityWarning =>
      'OSTRZEŻENIE DOTYCZĄCE BEZPIECZEŃSTWA';

  @override
  String get sysRecoveryDbFailed => 'Nie udało się otworzyć bazy danych.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'Aplikacja nie ma teraz dostępu do klucza zabezpieczającego Twoje dane. Spróbuj ponownie, gdy bezpieczna pamięć będzie dostępna, lub skontaktuj się z pomocą. Reset danych lokalnych nie przywróci dostępu do klucza.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Twoje dane nadal są na tym telefonie. Zwolnij miejsce lub odczekaj chwilę, a potem spróbuj ponownie. Jeśli problem się powtarza, skontaktuj się z pomocą.';

  @override
  String get sysRecoveryResetUnfinished =>
      'Reset nie został ukończony. Część danych mogła już zostać usunięta. Kontynuowanie usunie resztę.';

  @override
  String get sysRecoveryFaultPersists =>
      'Aplikacja nie mogła otworzyć Twoich danych przy kilku uruchomieniach. Dane nadal są na tym telefonie. Najpierw uruchom telefon ponownie, zaktualizuj aplikację i spróbuj jeszcze raz. Jeśli to nie pomoże, skontaktuj się z pomocą albo zresetuj dane i zacznij od nowa.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Twoje dane nadal są na tym telefonie, ale ich klucz zabezpieczeń nie został przeniesiony razem z nimi podczas tworzenia kopii zapasowej lub zmiany telefonu.\n\nNa starym telefonie zaktualizuj aplikację i utwórz plik przenoszenia za pomocą „$feature” w Ustawieniach. Możesz też skonfigurować ten telefon ponownie z zaszyfrowanej kopii zapasowej z komputera.\n\nJeśli stary telefon nie jest już dostępny, tych danych nie można otworzyć. Możesz zresetować aplikację i zacząć od nowa.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Twoje dane nadal są na tym telefonie, ale ich klucz zabezpieczeń nie został przeniesiony razem z nimi podczas tworzenia kopii zapasowej lub zmiany telefonu.\n\nNa starym telefonie zaktualizuj aplikację i utwórz plik przenoszenia za pomocą „$feature” w Ustawieniach.\n\nJeśli stary telefon nie jest już dostępny, tych danych nie można otworzyć. Możesz zresetować aplikację i zacząć od nowa.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Reset trwale usuwa dane z tego telefonu. Tej operacji nie można cofnąć.';

  @override
  String get sysRecoveryRetry => 'Spróbuj ponownie';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'Zresetuj dane lokalne (operacja destrukcyjna)';

  @override
  String get sysRecoveryResetTitle => 'Zresetować wszystkie dane lokalne?';

  @override
  String get sysRecoveryResetWarning =>
      'To TRWALE usunie wszystkie lokalne dane zdrowotne, finansowe i osobiste.';

  @override
  String get sysRecoveryResetIrreversible => 'Tej operacji nie można cofnąć.';

  @override
  String get sysRecoveryCancel => 'Anuluj';

  @override
  String get sysRecoveryResetEverything => 'ZRESETUJ WSZYSTKO';

  @override
  String get sysRecoveryConfirmTitle => 'Potwierdź reset';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'Aby potwierdzić, wpisz „$token”:';
  }

  @override
  String get sysRecoveryConfirm => 'Potwierdź';

  @override
  String get safeRecoveryCriticalError => 'BŁĄD KRYTYCZNY';

  @override
  String get safeRecoveryHeadline => 'Coś poszło nie tak.';

  @override
  String get safeRecoveryQuote =>
      '„LifeOS nie może bezpiecznie kontynuować. Spróbuj ponownie uruchomić aplikację”.';

  @override
  String get safeRecoveryRestart => 'Uruchom aplikację ponownie';

  @override
  String get safeRecoveryResetLocal => 'Zresetuj dane lokalne';

  @override
  String get safeRecoveryResetDialogTitle => 'Zresetować dane?';

  @override
  String get safeRecoveryResetDialogBody =>
      'Wszystkie dane lokalne zostaną usunięte. Tej operacji nie można cofnąć.';

  @override
  String get safeRecoveryResetDialogCancel => 'Anuluj';

  @override
  String get safeRecoveryResetDialogConfirm => 'Zresetuj';

  @override
  String get backFabLabel => 'Wstecz';

  @override
  String get dosedTagAdd => 'Dodaj';

  @override
  String get aiConfirmReviewTitle => 'Sprawdź wyniki AI';

  @override
  String get aiConfirmActionsTitle => 'Potwierdź działania';

  @override
  String aiConfirmConfidence(int percent) {
    return 'Pewność: $percent%';
  }

  @override
  String get aiConfirmCancel => 'Anuluj';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zastosuj $count działania',
      many: 'Zastosuj $count działań',
      few: 'Zastosuj $count działania',
      one: 'Zastosuj $count działanie',
      zero: 'Zastosuj działanie',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'Nie ma jeszcze aktywnych celów. Utwórz pierwszy cel powyżej.';

  @override
  String get educationPomodoroFocusTip =>
      'Chroń czas skupienia — w tej sesji zajmij się najtrudniejszym zadaniem, a rozpraszacze zostaw na później.';

  @override
  String get educationPomodoroFocusLabel => 'Sesja skupienia';

  @override
  String get educationPomodoroBreakLabel => 'Przerwa';

  @override
  String get educationPomodoroSessionsEmpty =>
      'Brak dzisiejszych zapisów nauki.';

  @override
  String get educationPomodoroCourseLabel => 'PRZEDMIOT';

  @override
  String get educationPomodoroCoursePick => 'Wybierz przedmiot';

  @override
  String get educationPomodoroNoCourses =>
      'Najpierw dodaj przedmiot, aby czas skupienia był zapisywany i pojawiał się w analizach.';

  @override
  String get educationPomodoroAddCourse => 'Dodaj przedmiot';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się zapisać $count ukończonego bloku skupienia.',
      many: 'Nie udało się zapisać $count ukończonych bloków skupienia.',
      few: 'Nie udało się zapisać $count ukończonych bloków skupienia.',
      one: 'Nie udało się zapisać 1 ukończonego bloku skupienia.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'Zapisane dzisiaj';

  @override
  String get educationPomodoroStatusDone => 'Gotowe';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String get stressLevelOptimal => 'Optymalny — gotowość';

  @override
  String get stressLevelLow => 'Niski stres';

  @override
  String get stressLevelModerate => 'Umiarkowane obciążenie';

  @override
  String get stressLevelHigh => 'Wysokie obciążenie';

  @override
  String get stressLevelOverreached => 'Przeciążenie';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'Tętno spoczynkowe';

  @override
  String get stressFactorSleepDebt => 'Dług snu';

  @override
  String get stressFactorTrainingLoad => 'Obciążenie treningowe';

  @override
  String get stressFactorNasaTlx => 'Subiektywny (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'Gotowość';

  @override
  String get recoveryLevelModerate => 'Umiarkowana';

  @override
  String get recoveryLevelFatigued => 'Zmęczenie';

  @override
  String get recoveryLevelRest => 'Odpoczynek';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV poniżej wartości wyjściowej — rozważ lżejszy dzień';

  @override
  String get recoveryRecHrvSuppressed =>
      'Znacznie obniżone HRV — postaw na odpoczynek';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'Tętno spoczynkowe wyższe o $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'Ostatniej nocy tylko $hours godz. snu';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'Skumulowany dług snu: $hours godz.';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'Ostatnio duże obciążenie treningowe — monitoruj regenerację';

  @override
  String get recoveryRecGood =>
      'Regeneracja wygląda dobrze — gotowość do treningu';

  @override
  String get financeTodayNoTransactions => 'Brak dzisiejszych transakcji.';

  @override
  String get categoriesHeading => 'Kategorie';

  @override
  String get brainMoodSaveFailed => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get brainMoodScaleVeryBad => 'Bardzo źle';

  @override
  String get brainMoodScaleBad => 'Źle';

  @override
  String get brainMoodScaleOkay => 'W porządku';

  @override
  String get brainMoodScaleGood => 'Dobrze';

  @override
  String get brainMoodScaleVeryGood => 'Bardzo dobrze';

  @override
  String get brainEnergyScaleVeryLow => 'Bardzo niska';

  @override
  String get brainEnergyScaleLow => 'Niska';

  @override
  String get brainEnergyScaleMedium => 'Średnia';

  @override
  String get brainEnergyScaleHigh => 'Wysoka';

  @override
  String get brainEnergyScaleVeryHigh => 'Bardzo wysoka';

  @override
  String get brainCycleSaveFailed => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get brainCyclePhaseBlurbMenstrual =>
      'Początek cyklu. Daj sobie przestrzeń.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'Energia rośnie. Dobry czas na nowe rzeczy.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'Okno szczytowej energii.';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'Faza zwalniania. Postaw na odpoczynek.';

  @override
  String get brainCyclePhaseMenstrual => 'Miesiączkowa';

  @override
  String get brainCyclePhaseFollicular => 'Folikularna';

  @override
  String get brainCyclePhaseOvulation => 'Owulacja';

  @override
  String get brainCyclePhaseLuteal => 'Lutealna';

  @override
  String get onboardingRecoAddFailed =>
      'Nie udało się dodać. Spróbuj ponownie.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '✓ Dodane rutyny: $_temp0 + 1 program';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '✓ Dodane rutyny: $_temp0';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'Reset snu w 7 dni';

  @override
  String get onboardingRecoProgramMorningReset21 => 'Poranny reset w 21 dni';

  @override
  String get onboardingRecoProgramHabit66 => 'Nowy nawyk w 66 dni';

  @override
  String get todayHydrationAddButton => 'Dodaj';

  @override
  String get healthInsightSleepDebtTitle => 'Skumulowany dług snu';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'W ostatnim tygodniu wykryto dług snu wynoszący $hours godz. AASM zaleca co najmniej 7 godzin na noc.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'Przez kilka najbliższych nocy celuj w dodatkowe 30–60 minut snu';

  @override
  String get healthInsightSleepDebtStep2 => 'Utrzymuj stałe godziny snu';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Ogranicz czas przed ekranem na 1 godzinę przed snem';

  @override
  String get healthInsightLoadSpikeTitle =>
      'Nagły wzrost obciążenia treningowego';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Tygodniowe obciążenie treningowe wzrosło o $percent% względem poprzedniego tygodnia. Szybkie zwiększanie obciążenia może podnosić ryzyko urazu.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Rozważ lżejszą sesję lub dzień aktywnej regeneracji';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Obserwuj nietypowe zmęczenie lub dyskomfort stawów';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Zwiększaj obciążenie treningowe stopniowo o 10–15% tygodniowo';

  @override
  String get healthInsightStressHighTitle => 'Wykryto podwyższony stres';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Twój wynik stresu to $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      'Wypróbuj 5-minutowe ćwiczenie oddechowe';

  @override
  String get healthInsightStressHighStep2 =>
      'Jeśli to możliwe, wybierz się na krótki spacer na zewnątrz';

  @override
  String get healthInsightStressHighStep3 =>
      'Rozważ zapisanie przyczyn stresu, aby lepiej je zauważać';

  @override
  String get healthInsightNutritionTitle => 'Odżywianie poza celem';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Twój wynik zgodności z planem żywieniowym to $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Sprawdź docelowe kalorie i makroskładniki';

  @override
  String get healthInsightNutritionStep2 =>
      'Zaplanuj posiłki na kolejne 2–3 dni';

  @override
  String get healthInsightNutritionStep3 =>
      'Jeśli śledzenie jest trudne, zacznij od spożycia białka';

  @override
  String get healthInsightCardioTitle => 'Parametry kardiometaboliczne';

  @override
  String get healthInsightCardioReason =>
      'Niektóre wskaźniki kardiometaboliczne są poza prawidłowym zakresem.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Twoje średnie ciśnienie krwi $systolic/$diastolic mmHg jest poza prawidłowym zakresem.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'Twoje HbA1c $value jest poza prawidłowym zakresem.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Twoje średnie ciśnienie krwi $systolic/$diastolic mmHg i HbA1c $hba1c są poza prawidłowym zakresem.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'Omów te trendy ze swoim specjalistą medycznym';

  @override
  String get healthInsightCardioStep2 => 'Kontynuuj regularne monitorowanie';

  @override
  String get healthInsightCardioDisclaimer =>
      'To nie jest diagnoza medyczna. W sprawie interpretacji klinicznej skonsultuj się ze specjalistą medycznym.';

  @override
  String get healthInsightSystemStrainTitleHigh =>
      'Wysokie obciążenie organizmu';

  @override
  String get healthInsightSystemStrainTitleElevated =>
      'Podwyższone obciążenie organizmu';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'Złożony wynik obciążenia: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'Wykryto wiele sygnałów stresu.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'Tej nocy postaw na co najmniej 8 godzin snu';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Rozważ dzień odpoczynku lub aktywnej regeneracji';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Ogranicz spożycie kofeiny i substancji pobudzających';

  @override
  String get healthInsightAutonomicTitle => 'Podwyższona aktywność współczulna';

  @override
  String get healthInsightAutonomicStep1 =>
      'Ćwicz głęboki oddech lub oddychanie kwadratowe (schemat 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 =>
      'Tymczasowo ogranicz trening o dużej intensywności';

  @override
  String get healthInsightAutonomicStep3 =>
      'Skup się na aktywacji przywspółczulnej: spacery w naturze, medytacja';

  @override
  String get healthInsightCardioRiskTitle =>
      'Podwyższone ryzyko kardiometaboliczne';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'Wynik ryzyka: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor =>
      'Rozpoznano wiele czynników ryzyka.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'Omów profil ryzyka ze swoim specjalistą medycznym';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Skup się na czynnikach, które można zmienić: ruchu, diecie i zarządzaniu stresem';

  @override
  String get healthInsightCrpSpikeTitle =>
      'Wykryto nagły wzrost stanu zapalnego';

  @override
  String get healthInsightCrpSpikeStep1 => 'Obserwuj objawy i zapisuj choroby';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'Zapewnij odpowiedni odpoczynek i regenerację';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'Rozważ kontrolne badanie CRP za 2–4 tygodnie';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count badania do wykonania',
      many: '$count badań do wykonania',
      few: '$count badania do wykonania',
      one: '$count badanie do wykonania',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Masz $count badania profilaktycznego, które może wymagać zaplanowania.',
      many:
          'Masz $count badań profilaktycznych, które mogą wymagać zaplanowania.',
      few:
          'Masz $count badania profilaktyczne, które mogą wymagać zaplanowania.',
      one:
          'Masz $count badanie profilaktyczne, które może wymagać zaplanowania.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Sprawdź harmonogram badań na Osi czasu zdrowia';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Zaplanuj zaległe badania ze swoim specjalistą';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Ogólne przypomnienia o zdrowiu. Rzeczywisty harmonogram badań określa Twój specjalista medyczny.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Wynik: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Sprawność wymaga uwagi';

  @override
  String get healthInsightFitnessModerateTitle => 'Sprawność może się poprawić';

  @override
  String get healthInsightStrengthLowTitle => 'Siła wymaga uwagi';

  @override
  String get healthInsightStrengthModerateTitle => 'Siła może się poprawić';

  @override
  String get healthInsightSleepLowTitle => 'Sen wymaga uwagi';

  @override
  String get healthInsightSleepModerateTitle => 'Sen może się poprawić';

  @override
  String get healthInsightNutritionLowTitle => 'Odżywianie wymaga uwagi';

  @override
  String get healthInsightNutritionModerateTitle =>
      'Odżywianie może się poprawić';

  @override
  String get healthInsightStressLowTitle => 'Stres wymaga uwagi';

  @override
  String get healthInsightStressModerateTitle => 'Stres może się poprawić';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Zdrowie kardiometaboliczne wymaga uwagi';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Zdrowie kardiometaboliczne może się poprawić';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Celuj w co najmniej 150 min umiarkowanej aktywności tygodniowo (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'Zacznij od 10-minutowych spacerów i stopniowo wydłużaj';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Celuj w co najmniej 2 dni treningu siłowego tygodniowo (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Skup się na ruchach wielostawowych dla głównych grup mięśni';

  @override
  String get healthInsightSleepActionStep1 =>
      'Celuj w co najmniej 7 godzin snu na noc (AASM)';

  @override
  String get healthInsightSleepActionStep2 => 'Utrzymuj stałe godziny snu';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Regularnie zapisuj posiłki, aby lepiej je śledzić';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Najpierw skup się na realizacji celów białka';

  @override
  String get healthInsightStressActionStep1 =>
      'Przejrzyj ostatnie zapisy dotyczące stresu';

  @override
  String get healthInsightStressActionStep2 =>
      'Wypróbuj codziennie 5 minut ćwiczeń oddechowych lub medytacji';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'Kontynuuj regularne monitorowanie';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Skonsultuj interpretację ze specjalistą medycznym';

  @override
  String get screeningAnnualCheckupTitle => 'Coroczny przegląd zdrowia';

  @override
  String get screeningAnnualCheckupRationale =>
      'Zalecany co roku wszystkim dorosłym.';

  @override
  String get screeningBloodPanelTitle => 'Coroczny panel badań krwi';

  @override
  String get screeningBloodPanelRationale =>
      'Coroczne kompleksowe badania krwi do śledzenia wartości wyjściowych.';

  @override
  String get screeningDentalTitle => 'Kontrola stomatologiczna';

  @override
  String get screeningDentalRationale =>
      'Zalecana co 6 miesięcy dla zdrowia jamy ustnej.';

  @override
  String get screeningEyeExamTitle => 'Badanie wzroku';

  @override
  String get screeningEyeExamRationale =>
      'Badania wzroku są zalecane co 1–2 lata.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'Coroczne badania wzroku są zalecane dorosłym w wieku 60 lat i starszym.';

  @override
  String get screeningBloodPressureTitle => 'Pomiar ciśnienia krwi';

  @override
  String get screeningBloodPressureRationale =>
      'Regularne monitorowanie ciśnienia jest zalecane wszystkim dorosłym.';

  @override
  String get screeningLipidPanelTitle => 'Lipidogram';

  @override
  String get screeningLipidPanelRationale =>
      'Badanie lipidów co 4–6 lat dla dorosłych poniżej 40. roku życia.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'Coroczne badanie lipidów jest zalecane dorosłym w wieku 40 lat i starszym.';

  @override
  String get screeningDiabetesTitle =>
      'Badanie przesiewowe cukrzycy (HbA1c/glukoza na czczo)';

  @override
  String get screeningDiabetesRationale =>
      'Badanie przesiewowe cukrzycy co 3 lata jest zalecane dorosłym w wieku 35 lat i starszym.';

  @override
  String get screeningColonTitle => 'Badanie przesiewowe raka jelita grubego';

  @override
  String get screeningColonRationale =>
      'Badanie przesiewowe jelita grubego jest zalecane od 45. roku życia.';

  @override
  String get screeningSkinTitle => 'Badanie przesiewowe raka skóry';

  @override
  String get screeningSkinRationale => 'Zalecane coroczne badanie skóry.';

  @override
  String get healthAnalyticsEmpty =>
      'Za mało danych zdrowotnych do analizy. Gdy zaczniesz zapisywać aktywność, sen i odżywianie, pojawią się tutaj osobiste spostrzeżenia.';

  @override
  String get genericError => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get paywallUpgradeCta => 'Zmień plan';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Podsumowanie miesiąca';

  @override
  String get paywallLabelHealthAnalytics => 'Analizy zdrowia';

  @override
  String get paywallLabelEducationAnalytics => 'Analizy edukacji';

  @override
  String get appShellOfflineBanner =>
      'Offline — Twoje zmiany są zapisywane lokalnie';

  @override
  String get paywallLabelAiJournal => 'Dziennik AI';

  @override
  String get lifeJournalSaveFailed =>
      'Nie udało się zapisać — tekst nadal jest w polu, spróbuj ponownie.';

  @override
  String get paywallLabelTrackers => 'Pomiary';

  @override
  String get paywallLabelCrossDomain => 'Spostrzeżenia między obszarami';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value min';
  }

  @override
  String get unitHourShort => 'godz.';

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
    return '$hours godz. $minutes min';
  }

  @override
  String get routineTypeAvoidLabel => 'Rezygnacja';

  @override
  String get bloodCategoryHematology => 'Hematologia';

  @override
  String get bloodCategoryMetabolic => 'Metabolizm';

  @override
  String get bloodCategoryLipid => 'Lipidy';

  @override
  String get bloodCategoryLiver => 'Wątroba';

  @override
  String get bloodCategoryKidney => 'Nerki';

  @override
  String get bloodCategoryThyroid => 'Tarczyca';

  @override
  String get bloodCategoryHormone => 'Hormony';

  @override
  String get bloodCategoryVitamin => 'Witaminy';

  @override
  String get bloodCategoryMineral => 'Minerały';

  @override
  String get bloodCategoryInflammation => 'Stan zapalny';

  @override
  String get bloodCategoryCardiac => 'Serce';

  @override
  String get meditationLevelBeginner => 'Początkujący';

  @override
  String get meditationLevelIntermediate => 'Średnio zaawansowany';

  @override
  String get meditationLevelAdvanced => 'Zaawansowany';

  @override
  String get meditationProg1Title => 'Uważność w 7 dni';

  @override
  String get meditationProg1Style => 'Uważność';

  @override
  String get meditationProg1Duration => '7 dni × 10 min';

  @override
  String get meditationProg1Desc =>
      'Powrót do oddechu, skanowanie ciała i zauważanie bieżącej chwili.';

  @override
  String get meditationProg1S1 => 'Dzień 1 — Tylko oddech (10 min)';

  @override
  String get meditationProg1S2 => 'Dzień 2 — Skanowanie ciała (10 min)';

  @override
  String get meditationProg1S3 => 'Dzień 3 — Obserwowanie myśli (12 min)';

  @override
  String get meditationProg1S4 => 'Dzień 4 — Świadomość dźwięków (10 min)';

  @override
  String get meditationProg1S5 => 'Dzień 5 — Medytacja w ruchu (15 min)';

  @override
  String get meditationProg1S6 => 'Dzień 6 — Otwarta świadomość (15 min)';

  @override
  String get meditationProg1S7 => 'Dzień 7 — Wdzięczność i intencja (12 min)';

  @override
  String get meditationProg2Title => 'Metta (życzliwość)';

  @override
  String get meditationProg2Style => 'Życzliwość';

  @override
  String get meditationProg2Duration => '14 dni × 12 min';

  @override
  String get meditationProg2Desc =>
      'Kierowanie współczucia najpierw do siebie, następnie do bliskich, a potem do wszystkich.';

  @override
  String get meditationProg2S1 => 'Tydzień 1 — Miłość do siebie';

  @override
  String get meditationProg2S2 =>
      'Tydzień 2 — Do bliskich, obcych i wszystkich';

  @override
  String get meditationProg3Title => 'Program ćwiczeń oddechowych';

  @override
  String get meditationProg3Style => 'Pranajama';

  @override
  String get meditationProg3Duration => '21 dni × 15 min';

  @override
  String get meditationProg3Desc =>
      'Techniki 4-7-8, oddychania kwadratowego i naprzemiennego oddychania przez nozdrza.';

  @override
  String get meditationProg3S1 => 'Tydzień 1 — Oddech 4-7-8';

  @override
  String get meditationProg3S2 => 'Tydzień 2 — Oddychanie kwadratowe (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Tydzień 3 — Nadi Shodhana (naprzemiennie przez nozdrza)';

  @override
  String get meditationProg4Title => 'Medytacja do snu';

  @override
  String get meditationProg4Style => 'Joga nidra';

  @override
  String get meditationProg4Duration => 'Elastycznie × 20 min';

  @override
  String get meditationProg4Desc =>
      'Rozluźnienie całego ciała w łóżku i przechodzenie w sen.';

  @override
  String get meditationProg4S1 => 'Skanowanie ciała (20 min)';

  @override
  String get meditationProg4S2 => 'Rotacja uwagi w jodze nidra (20 min)';

  @override
  String get meditationProg4S3 => 'Liczenie i oddech (15 min)';

  @override
  String get meditationProg5Title => 'Budowanie skupienia';

  @override
  String get meditationProg5Style => 'Koncentracja';

  @override
  String get meditationProg5Duration => '30 dni × 12 min';

  @override
  String get meditationProg5Desc =>
      'Skupienie na jednym punkcie i utrzymywanie uwagi.';

  @override
  String get meditationProg5S1 =>
      'Tydzień 1 — Wpatrywanie się w płomień świecy';

  @override
  String get meditationProg5S2 => 'Tydzień 2 — Powtarzanie mantry';

  @override
  String get meditationProg5S3 => 'Tydzień 3 — Liczenie (1–10)';

  @override
  String get meditationProg5S4 => 'Tydzień 4 — Otwarta uwaga';

  @override
  String get meditationProg6Title => 'Vipassana (wgląd)';

  @override
  String get meditationProg6Style => 'Wgląd';

  @override
  String get meditationProg6Duration => '60 dni × 30 min';

  @override
  String get meditationProg6Desc =>
      'Obserwowanie przemijającej natury myśli i uczuć.';

  @override
  String get meditationProg6S1 => 'Miesiąc 1 — Anapana (świadomość oddechu)';

  @override
  String get meditationProg6S2 => 'Miesiąc 2 — Vipassana (odczucia ciała)';

  @override
  String legalLastUpdated(String date) {
    return 'Ostatnia aktualizacja: $date';
  }

  @override
  String get legalPrivacyTitle => 'Polityka prywatności';

  @override
  String get legalPrivacyUpdatedDate => '30 grudnia 2026';

  @override
  String get legalPrivacyContact =>
      'Wnioski o usunięcie danych, przeniesienie lub sprzeciw: support@yulalab.com — odpowiedź w ciągu 30 dni zgodnie z RODO/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. Zbierane dane';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS przetwarza dane dotyczące zdrowia, finansów, edukacji i życia głównie na Twoim urządzeniu. Jeśli utworzysz konto, adres e-mail i zapis uwierzytelniania są przechowywane w Supabase. Aplikacja używa losowo wygenerowanego identyfikatora urządzenia do rozróżniania instalacji i konfliktów synchronizacji.';

  @override
  String get legalPrivacyS1P2 => 'Dane, które mogą być zbierane:';

  @override
  String get legalPrivacyS1P3 => '• Konto: e-mail, skrót hasła';

  @override
  String get legalPrivacyS1P4 =>
      '• Zdrowie: zapisy snu, treningów, odżywiania, leków i parametrów życiowych, które wprowadzasz samodzielnie. Za Twoją zgodą LifeOS odczytuje z Apple Health / Health Connect tylko kroki, sen i treningi; dni miesiączki odczytuje tylko wtedy, gdy osobno na to pozwolisz w śledzeniu cyklu. LifeOS niczego nie zapisuje w tych aplikacjach.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finanse: zapisy transakcji, budżetów, celów i subskrypcji';

  @override
  String get legalPrivacyS1P6 =>
      '• Życie: nawyki, dziennik, wdzięczność, wizja';

  @override
  String get legalPrivacyS1P7 =>
      '• Diagnostyka: raporty błędów Sentry są wysyłane tylko po wyraźnym włączeniu raportowania awarii. Pola użytkownika i e-mail są usuwane przed wysłaniem; techniczny kontekst urządzenia, systemu operacyjnego i błędu może pozostać.';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: przetwarzanie tekstu online wymaga osobnego zatwierdzenia każdego żądania. Zatwierdzenie pokazuje wybrany tekst, ewentualną lokalną datę odniesienia, dostawcę i model. Zgoda na synchronizację w chmurze nie upoważnia do udostępniania AI.';

  @override
  String get legalPrivacyS1P9 =>
      '• Identyfikator techniczny: losowy identyfikator urządzenia, wersja aplikacji i informacje o stanie synchronizacji';

  @override
  String get legalPrivacyS2Heading => '2. Przechowywanie danych';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS przechowuje zapisy w lokalnej pamięci aplikacji. Ochrona zależy od platformy i rodzaju pamięci; Ustawienia Brain pokazują jej aktualny stan. Opcjonalna synchronizacja w chmurze pozostaje wyłączona, dopóki jej nie włączysz.';

  @override
  String get legalPrivacyS2P2 =>
      'Jeśli wyraźnie włączysz synchronizację w chmurze, obsługiwana treść modułów śledzenia, identyfikator urządzenia i znaczniki czasu są wysyłane do Supabase. Dostęp jest ograniczony przez tożsamość konta i Row Level Security; systemowi online nie przypisuje się bezwzględnej gwarancji dostępu ani dostępności.';

  @override
  String get legalPrivacyS3Heading => '3. Usługi stron trzecich';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (konto i opcjonalna synchronizacja): przetwarza e-mail i zapisy uwierzytelniania, a po włączeniu synchronizacji także obsługiwaną treść modułów śledzenia i techniczne pola synchronizacji.';

  @override
  String get legalPrivacyS3P2 =>
      '• AI online jest opcjonalne i wymaga osobnego zatwierdzenia dokładnego tekstu każdego żądania. Ręczne zapisy działają bez AI.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (opcjonalna diagnostyka): może wysyłać zdarzenia błędów i wydajności tylko po wyraźnym włączeniu raportowania awarii. Automatyczne śledzenie sesji jest wyłączone; pola użytkownika i e-mail są usuwane, ale kontekst techniczny może pozostać.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: zarządzanie subskrypcjami.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: odczyt wyłącznie za Twoją zgodą.';

  @override
  String get legalPrivacyS4Heading => '4. Wykorzystanie danych przez AI';

  @override
  String get legalPrivacyS4P1 =>
      'Gdy AI online jest dostępne, zatwierdzony tekst przechodzi przez uwierzytelnioną bramę LifeOS do dostawcy wskazanego przy zatwierdzeniu. Wysyłane są tylko wybrany tekst i wymagana data odniesienia; zapisane dane, dźwięk i zdjęcia nie są automatycznie dołączane. Brama przechowuje identyfikatory żądań, kont i sesji, znaczniki czasu limitów oraz liczniki tokenów i kosztów do kontroli dostępu i użycia; surowe prompty i odpowiedzi modelu nie są przechowywane w rejestrze limitów. Przetwarzanie przez dostawcę podlega jego obowiązującym warunkom. Lokalne ręczne zapisy nie wymagają AI ani synchronizacji w chmurze.';

  @override
  String get legalPrivacyS5Heading => '5. Twoje prawa wynikające z RODO / KVKK';

  @override
  String get legalPrivacyS5P1 => 'Na mocy RODO i KVKK masz następujące prawa:';

  @override
  String get legalPrivacyS5P2 =>
      '• Dostęp do danych i żądanie kopii (Ja → Eksport)';

  @override
  String get legalPrivacyS5P3 => '• Sprostowanie danych';

  @override
  String get legalPrivacyS5P4 =>
      '• Żądanie usunięcia konta i danych (Ustawienia → Konto → Trwale usuń moje konto lub kroki usunięcia przez stronę). Wynik lokalny nie dowodzi usunięcia zdalnego; poczekaj na osobne potwierdzenie. Potwierdzenia usunięcia, logi błędów usługi, zapisy bezpieczeństwa lub audytu i historia rozliczeń sklepu mogą być zachowane, gdy jest to wymagane operacyjnie lub prawnie.';

  @override
  String get legalPrivacyS5P5 => '• Sprzeciw wobec przetwarzania';

  @override
  String get legalPrivacyS5P6 =>
      '• Przeniesienie danych do innej usługi (eksport JSON)';

  @override
  String get legalPrivacyS6Heading => '6. Prywatność dzieci';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS jest przeznaczony wyłącznie dla osób dorosłych. Aby z niego korzystać, musisz mieć co najmniej 18 lat.';

  @override
  String get legalPrivacyS7Heading => '7. Zmiany';

  @override
  String get legalPrivacyS7P1 =>
      'Gdy ta polityka ulegnie zmianie, wyślemy powiadomienie w aplikacji. Przy istotnych zmianach ponownie poprosimy o zgodę.';

  @override
  String get legalTermsTitle => 'Warunki świadczenia usług';

  @override
  String get legalTermsUpdatedDate => '20 października 2026';

  @override
  String get legalTermsContact =>
      'Pytania prawne i skargi: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Opis usługi';

  @override
  String get legalTermsS1P1 =>
      'LifeOS to osobisty system zarządzania życiem, który pomaga śledzić dane zdrowotne, finansowe, edukacyjne, życiowe i dotyczące pojazdu w jednej aplikacji. Ma wyłącznie charakter informacyjny — NIE stanowi porady medycznej, finansowej ani prawnej.';

  @override
  String get legalTermsS2Heading => '2. Odpowiedzialność za konto';

  @override
  String get legalTermsS2P1 =>
      'Odpowiadasz za bezpieczeństwo swojego konta i zachowanie hasła w poufności. Jak najszybciej powiadom nas o nieuprawnionym użyciu konta.';

  @override
  String get legalTermsS3Heading => '3. Subskrypcje i opłaty';

  @override
  String get legalTermsS3P1 =>
      'Podstawowe funkcje LifeOS są bezpłatne. Dostępne nazwy planów, okresy rozliczeniowe, ceny i możliwość zakupu odpowiadają dokładnie temu, co pokazuje podpisany ekran zakupu App Store lub Google Play w chwili zakupu. Wcześniejsze zakupy mogą też być rozpoznawane przy przywracaniu lub migracji; ten dokument nie jest ofertą konkretnego planu.';

  @override
  String get legalTermsS3P2 =>
      'Subskrypcje odnawiają się automatycznie według ceny, okresu rozliczeniowego i zasad odnowienia pokazanych w sklepie. Zarządzaj odnowieniem lub anuluj je przed następną datą rozliczenia zgodnie z warunkami sklepu. Odinstalowanie LifeOS lub usunięcie konta LifeOS nie anuluje automatycznie subskrypcji sklepowej.';

  @override
  String get legalTermsS3P3 =>
      'Do zarządzania subskrypcją lub złożenia wniosku o zwrot użyj sklepu, w którym dokonano zakupu. Apple: https://support.apple.com/118428 i https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 i https://support.google.com/googleplay/answer/2479637. Uprawnienie do zwrotu i zasady anulowania różnią się zależnie od kraju lub regionu. Twoje bezwzględnie obowiązujące prawa ustawowe pozostają nienaruszone.';

  @override
  String get legalTermsS4Heading => '4. Zabronione zastosowania';

  @override
  String get legalTermsS4P1 => 'Zabronione jest korzystanie z LifeOS do:';

  @override
  String get legalTermsS4P2 => '• Działań niezgodnych z prawem';

  @override
  String get legalTermsS4P3 =>
      '• Nieuprawnionego dostępu do danych innych użytkowników';

  @override
  String get legalTermsS4P4 => '• Inżynierii wstecznej usługi';

  @override
  String get legalTermsS4P5 =>
      '• Spamu, tworzenia fałszywych kont i automatycznego pobierania danych';

  @override
  String get legalTermsS5Heading => '5. Zastrzeżenie medyczne / finansowe';

  @override
  String get legalTermsS5P1 =>
      'Sugestie zdrowotne i spostrzeżenia AI w LifeOS mają wyłącznie charakter informacyjny. W sprawach zdrowotnych skonsultuj się z lekarzem, a w decyzjach finansowych z doradcą finansowym.';

  @override
  String get legalTermsS6Heading => '6. Ograniczenie odpowiedzialności';

  @override
  String get legalTermsS6P1 =>
      'LifeOS jest udostępniany „w stanie, w jakim jest”. Nie gwarantujemy nieprzerwanego ani bezbłędnego działania. Nie ponosimy odpowiedzialności za utratę danych ani szkody bezpośrednie lub pośrednie — zalecamy regularne kopie zapasowe.';

  @override
  String get legalTermsS7Heading => '7. Zakończenie korzystania';

  @override
  String get legalTermsS7P1 =>
      'W razie naruszenia warunków zastrzegamy prawo do zawieszenia lub zamknięcia konta. Możesz też usunąć konto w dowolnej chwili (Ustawienia → Konto → Trwale usuń moje konto).';

  @override
  String get legalTermsS8Heading => '8. Prawo właściwe';

  @override
  String get legalTermsS8P1 =>
      'Te warunki podlegają prawu Republiki Turcji. Spory podlegają jurysdykcji sądów w Stambule.';

  @override
  String get routerMissingDateParam => 'Brak parametru daty';

  @override
  String get routerMissingTrackerId => 'Brak identyfikatora pomiaru';

  @override
  String get routerMissingTaskId => 'Brak identyfikatora zadania';

  @override
  String get routerNotFoundTitle => 'Nie znaleziono strony';

  @override
  String routerNotFoundMessage(String location) {
    return 'Nie udało się znaleźć poszukiwanej treści.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Przejdź na stronę główną';

  @override
  String get homeDomainAssets => 'Majątek';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count składnika majątku',
      many: '$count składników majątku',
      few: '$count składniki majątku',
      one: '$count składnik majątku',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminu',
      many: '$count terminów',
      few: '$count terminy',
      one: '$count termin',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Majątek';

  @override
  String get assetsEmpty =>
      'Nie ma jeszcze składników majątku. Dodaj pierwszy — pojazd, sprzęt domowy lub dowolną rzecz, którą chcesz śledzić.';

  @override
  String get assetsEmptyCta => 'Dodaj składnik majątku';

  @override
  String get assetsKindVehicle => 'Pojazd';

  @override
  String get assetsKindAppliance => 'Sprzęt domowy';

  @override
  String get assetsKindElectronics => 'Elektronika';

  @override
  String get assetsKindOther => 'Inny';

  @override
  String get assetsFuelGasoline => 'Benzyna';

  @override
  String get assetsFuelDiesel => 'Diesel';

  @override
  String get assetsFuelHybrid => 'Hybryda';

  @override
  String get assetsFuelEv => 'Elektryczny (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Inne';

  @override
  String get assetsFieldName => 'Nazwa';

  @override
  String get assetsFieldPurchaseDate => 'Data zakupu (opcjonalnie)';

  @override
  String get assetsFieldPurchaseCost => 'Koszt zakupu (opcjonalnie)';

  @override
  String get assetsFieldWarrantyUntil => 'Gwarancja do (opcjonalnie)';

  @override
  String get assetsFieldInsuranceRenewal =>
      'Odnowienie ubezpieczenia (opcjonalnie)';

  @override
  String get assetsFieldSerialNo => 'Numer seryjny (opcjonalnie)';

  @override
  String get assetsFieldMake => 'Marka';

  @override
  String get assetsFieldModel => 'Model';

  @override
  String get assetsFieldModelYear => 'Rok modelowy';

  @override
  String get assetsFieldMileage => 'Przebieg (km)';

  @override
  String get assetsSectionVehicleDetails => 'Szczegóły pojazdu';

  @override
  String get assetsSave => 'Zapisz';

  @override
  String get assetsFormAddTitle => 'Dodaj składnik majątku';

  @override
  String get assetsFormEditTitle => 'Edytuj składnik majątku';

  @override
  String get assetsValidationNameRequired => 'Nazwa jest wymagana';

  @override
  String get assetsEditButton => 'Edytuj';

  @override
  String get assetsSectionReminders => 'PRZYPOMNIENIA';

  @override
  String get assetsSectionRecords => 'ZAPISY';

  @override
  String get assetsReminderKindOilChange => 'Wymiana oleju';

  @override
  String get assetsReminderKindInspection => 'Przegląd';

  @override
  String get assetsReminderKindTireSeasonal => 'Opony sezonowe';

  @override
  String get assetsReminderKindBattery12v => 'Akumulator 12 V';

  @override
  String get assetsReminderKindBrakeFluid => 'Płyn hamulcowy';

  @override
  String get assetsReminderKindService => 'Serwis';

  @override
  String get assetsReminderKindCustom => 'Przypomnienie';

  @override
  String get assetsReminderWarranty => 'Koniec gwarancji';

  @override
  String get assetsReminderInsurance => 'Odnowienie ubezpieczenia';

  @override
  String get assetsDueBadge => 'Termin teraz';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'za $days dnia',
      many: 'za $days dni',
      few: 'za $days dni',
      one: 'za $days dzień',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: 'Pozostało $km km',
      many: 'Pozostało $km km',
      few: 'Pozostały $km km',
      one: 'Pozostał $km km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Ustaw harmonogram konserwacji';

  @override
  String get assetsApplyTemplatesSub =>
      'Dodaje standardowe przypomnienia (wymiana oleju, opony, przegląd…) na podstawie rodzaju paliwa pojazdu.';

  @override
  String get assetsApplyTemplatesDone =>
      'Przypomnienia o konserwacji zaplanowane — pojawią się tutaj, gdy zbliżą się terminy.';

  @override
  String get assetsRemindersEmpty => 'Nie ma jeszcze przypomnień.';

  @override
  String get assetsRecordsEmpty => 'Nie ma jeszcze zapisów.';

  @override
  String get assetsRecordAdd => 'Dodaj zapis';

  @override
  String get assetsRecordTypeService => 'Serwis';

  @override
  String get assetsRecordTypeFuel => 'Paliwo';

  @override
  String get assetsRecordTypeCharge => 'Ładowanie';

  @override
  String get assetsRecordTypeInsurance => 'Ubezpieczenie';

  @override
  String get assetsRecordTypeTax => 'Podatek';

  @override
  String get assetsRecordTypeRepair => 'Naprawa';

  @override
  String get assetsRecordTypeInspection => 'Przegląd';

  @override
  String get assetsRecordTypeOther => 'Inne';

  @override
  String get assetsRecordFieldAmount => 'Kwota (opcjonalnie)';

  @override
  String get assetsRecordFieldDate => 'Data';

  @override
  String get assetsRecordFieldOdometer => 'Przebieg licznika (km, opcjonalnie)';

  @override
  String get assetsRecordFieldEnergy => 'Energia (kWh, opcjonalnie)';

  @override
  String get assetsRecordFieldNote => 'Notatka (opcjonalnie)';

  @override
  String get assetsDeleteConfirmTitle => 'Usunąć składnik majątku?';

  @override
  String get assetsDeleteConfirmBody =>
      'Usunie to również jego zapisy i przypomnienia. Tej operacji nie można cofnąć.';

  @override
  String get assetsDeleteConfirmConfirm => 'Usuń';

  @override
  String get assetsDeleteConfirmCancel => 'Anuluj';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Usunąć zapis?';

  @override
  String get assetsRecordDeleteConfirmBody => 'Tej operacji nie można cofnąć.';

  @override
  String get assetsMileageUpdate => 'Zaktualizuj przebieg';

  @override
  String get assetsMileageUpdateField => 'Bieżący przebieg (km)';

  @override
  String get assetsRecordFinanceToggle => 'Zapisz też jako wydatek w Finansach';

  @override
  String get assetsRecordFinanceSnack => 'Zapis dodany · Ujęto w Finansach';

  @override
  String get assetsRecordBridgedTag => 'W Finansach';

  @override
  String get assetsDueNotifTitle =>
      'Zbliża się termin dotyczący składnika Twojego majątku';

  @override
  String get assetsDueNotifBody =>
      'Sprawdź przypomnienia — nic nie zostanie zapisane bez Ciebie.';

  @override
  String get importTitle => 'Importuj dane';

  @override
  String get importIntro =>
      'Twoje dane należą do Ciebie. Wybierz plik wyeksportowany z innej aplikacji — zobaczysz i zatwierdzisz każdy wiersz, zanim cokolwiek trafi do LifeOS.';

  @override
  String get importSupportedFormats =>
      'Obsługiwane formaty: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Ogólny CSV';

  @override
  String get importPickFile => 'Wybierz plik';

  @override
  String get importDrivvoUnsupported =>
      'Nie udało się zweryfikować wariantu tego pliku Drivvo — udostępnij go nam, a dodamy obsługę.';

  @override
  String get importGenericPreviewTitle => 'Pierwsze 5 wierszy';

  @override
  String get importHasHeader => 'Pierwszy wiersz jest nagłówkiem';

  @override
  String get importColumnDate => 'Data *';

  @override
  String get importColumnAmount => 'Kwota *';

  @override
  String get importColumnType => 'Rodzaj';

  @override
  String get importColumnCategory => 'Kategoria';

  @override
  String get importColumnNote => 'Notatka';

  @override
  String get importColumnNone => 'Brak';

  @override
  String importColumnGeneric(int index) {
    return 'Kolumna $index';
  }

  @override
  String get importPreviewButton => 'Podgląd';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read',
      many: '$read',
      few: '$read',
      one: '$read',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors',
      many: '$errors',
      few: '$errors',
      one: '$errors',
    );
    return 'Odczytane wiersze: $_temp0 · błędy: $_temp1';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Wiersz $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Nie udało się odczytać daty';

  @override
  String get importReasonBadNumber => 'Nie udało się odczytać liczby';

  @override
  String get importReasonMissingField => 'Brakuje wymaganego pola';

  @override
  String get importReasonUnknownMood => 'Nierozpoznana etykieta nastroju';

  @override
  String get importReasonEmptyRow => 'Pusty wiersz';

  @override
  String get importReasonTooFewColumns => 'Za mało kolumn';

  @override
  String get importWarnMultiVehicle =>
      'Ten plik zawiera więcej niż jeden pojazd — odczytano tylko zapisy pierwszego.';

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
  String get importFormatGenericFinance => 'Ogólny CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Pojazd docelowy';

  @override
  String get importTargetVehicleMissing =>
      'Najpierw dodaj pojazd w Majątku — wiersze paliwa i kosztów wymagają celu.';

  @override
  String get importTargetVehicleMissingCta => 'Przejdź do Majątku';

  @override
  String get importTargetHabitsTitle => 'Dopasowanie nawyków';

  @override
  String get importSkipHabit => 'Pomiń';

  @override
  String get importIncludeDuplicates => 'Dodaj również duplikaty';

  @override
  String get importIncludeDuplicatesWarn =>
      'Powielone wiersze też zostaną zapisane — dzienne sumy mogą być zawyżone.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return 'Do zapisu: $apply · duplikaty: $duplicate · bez celu: $noTarget';
  }

  @override
  String get importDecisionApply => 'Zastosuj';

  @override
  String get importDecisionDuplicate => 'Duplikat';

  @override
  String get importDecisionNoTarget => 'Brak celu';

  @override
  String get importApplyCta => 'Importuj';

  @override
  String get importResultTitle => 'Import zakończony';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written',
      many: '$written',
      few: '$written',
      one: '$written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates',
      many: '$duplicates',
      few: '$duplicates',
      one: '$duplicates',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget',
      many: '$noTarget',
      few: '$noTarget',
      one: '$noTarget',
    );
    return 'Zapisano: $_temp0 · pominięte duplikaty: $_temp1 · pominięte wiersze bez celu: $_temp2';
  }

  @override
  String importResultByKind(String parts) {
    return 'Zapisano: $parts';
  }

  @override
  String get importKindFinanceExpense => 'Wydatki';

  @override
  String get importKindFinanceIncome => 'Wpisy przychodów';

  @override
  String get importKindMood => 'Wpisy nastroju';

  @override
  String get importKindFuelRecord => 'Zapisy tankowania';

  @override
  String get importKindCostRecord => 'Zapisy wydatków';

  @override
  String get importKindHabitCheck => 'Wykonania nawyków';

  @override
  String get importDoneCta => 'Gotowe';

  @override
  String get importRestartCta => 'Importuj kolejny plik';

  @override
  String get settingsRowImportTitle => 'Importuj dane';

  @override
  String get settingsRowImportSub =>
      'Wczytaj dane z Fuelio, Daylio, Loop lub pliku CSV';

  @override
  String get yourDataNoLockIn =>
      'Twoje dane należą do Ciebie: eksportuj je w dowolnej chwili lub wczytaj z innej aplikacji.';

  @override
  String get exportNoLockInIntro =>
      'Bez uzależnienia od aplikacji: wszystko, co tutaj eksportujesz, należy do Ciebie.';

  @override
  String get importMoodMapTitle => 'Dopasuj etykiety nastroju';

  @override
  String get importMoodMapSub =>
      'Ten plik zawiera własne etykiety nastroju, których domyślnie nie rozpoznajemy. Dopasuj każdą do poziomu lub ją pomiń.';

  @override
  String get importMoodMapSkip => 'Pomiń';

  @override
  String get importMoodLevel1 => '1 Okropnie';

  @override
  String get importMoodLevel2 => '2 Źle';

  @override
  String get importMoodLevel3 => '3 Tak sobie';

  @override
  String get importMoodLevel4 => '4 Dobrze';

  @override
  String get importMoodLevel5 => '5 Super';

  @override
  String get importMoodMapContinue => 'Kontynuuj';

  @override
  String get importDecimalSep => 'Separator dziesiętny';

  @override
  String get importDecimalSepAuto => 'Automatycznie';

  @override
  String get importDecimalSepDot => 'Kropka (1234.56)';

  @override
  String get importDecimalSepComma => 'Przecinek (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Niejednoznaczna liczba — wybierz separator dziesiętny';

  @override
  String get importWarnMultiMood =>
      'W niektóre dni było więcej niż jeden wpis nastroju — zachowano tylko ostatni w pliku.';

  @override
  String get coursesTitle => 'Kursy';

  @override
  String get coursesEmpty =>
      'Nie ma jeszcze kursów. Dodaj pierwszy — szkolny, internetowy lub książkę, z której się uczysz.';

  @override
  String get coursesEmptyCta => 'Dodaj kurs';

  @override
  String get booksAddCta => 'Dodaj książkę';

  @override
  String get booksEditTitle => 'Edytuj książkę';

  @override
  String get courseFormAddTitle => 'Dodaj kurs';

  @override
  String get courseFormEditTitle => 'Edytuj kurs';

  @override
  String get courseFormFieldName => 'Nazwa';

  @override
  String get courseFormFieldPlatform => 'Platforma (opcjonalnie)';

  @override
  String get courseFormFieldStartDate => 'Data rozpoczęcia';

  @override
  String get courseFormFieldEndDate => 'Data zakończenia (opcjonalnie)';

  @override
  String get courseFormFieldProgress => 'Postęp (%)';

  @override
  String get courseFormFieldCertificateUrl => 'URL certyfikatu (opcjonalnie)';

  @override
  String get courseFormSave => 'Zapisz';

  @override
  String get courseFormValidationNameRequired => 'Nazwa jest wymagana';

  @override
  String get courseFormValidationCertificateUrl =>
      'Wpisz prawidłowy link (zaczynający się od http:// lub https://)';

  @override
  String get courseFormValidationEndDate =>
      'Data zakończenia nie może być wcześniejsza niż data rozpoczęcia';

  @override
  String get courseTypeSchool => 'Szkoła';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Nauka własna';

  @override
  String get courseTypeBook => 'Książka';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'Otwórz certyfikat';

  @override
  String get coursesDeleteConfirmTitle => 'Usunąć kurs?';

  @override
  String get coursesDeleteAlso =>
      'Usunie to również zapisy nauki i cel tygodniowy.';

  @override
  String get coursesDeleteConfirmBody => 'Tej operacji nie można cofnąć.';

  @override
  String get coursesDeleteConfirmConfirm => 'Usuń';

  @override
  String get coursesDeleteConfirmCancel => 'Anuluj';

  @override
  String get daySummaryPrefix => 'Dzisiaj:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lekcji',
      many: '$count lekcji',
      few: '$count lekcje',
      one: '$count lekcja',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutyny',
      many: '$count rutyn',
      few: '$count rutyny',
      one: '$count rutyna',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningu',
      many: '$count treningów',
      few: '$count treningi',
      one: '$count trening',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle =>
      'Nie udało się potwierdzić Twojej subskrypcji';

  @override
  String get entitlementRepairBody =>
      'Nie udało się zweryfikować tej subskrypcji dla Twojego konta. Zaloguj się na konto LifeOS użyte do zakupu i spróbuj ponownie. Jeśli problem trwa, skontaktuj się z pomocą.';

  @override
  String get entitlementRepairAction => 'Ponów weryfikację';

  @override
  String get entitlementRepairBusy => 'Weryfikowanie…';

  @override
  String get providerKeysTitle => 'Klucze dostawców';

  @override
  String get providerKeysSubtitle =>
      'Zarządzaj chronionym na urządzeniu dostępem do dostawców';

  @override
  String get providerStateNotConfigured => 'Nieskonfigurowany';

  @override
  String get providerStateStoredUnverified => 'Zapisany, niezweryfikowany';

  @override
  String get providerStateActiveVerified => 'Aktywny, zweryfikowany';

  @override
  String get providerStateAccessDisabled => 'Dostęp wyłączony';

  @override
  String get providerStateStorageUnavailable => 'Pamięć niedostępna';

  @override
  String get providerKeyFieldLabel => 'Klucz dostawcy';

  @override
  String get providerSaveUnverified => 'Zapisz bez weryfikacji';

  @override
  String get providerVerify => 'Zweryfikuj';

  @override
  String get providerRemoveKey => 'Usuń klucz';

  @override
  String get providerKeyRemoved => 'Klucz usunięty';

  @override
  String get providerKeyRemovalIncomplete =>
      'Dostęp do dostawcy wyłączony; bezpieczne usunięcie nieukończone';

  @override
  String get v6AppearanceTitle => 'Wygląd';

  @override
  String get v6ReduceGlass => 'Ogranicz przezroczystość';

  @override
  String get v6ReduceGlassHelp =>
      'Używaj nieprzezroczystych powierzchni, aby ułatwić czytanie.';

  @override
  String get v6ReduceMotion => 'Ogranicz ruch';

  @override
  String get v6AppearanceSaveFailed =>
      'Nie udało się zapisać preferencji. Spróbuj ponownie.';

  @override
  String get v6DailyFlow => 'Plan dnia';

  @override
  String get v6Mood => 'Nastrój';

  @override
  String v6OpenArea(String area) {
    return 'Narzędzia: $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'Dodaj zapis w obszarze $area';
  }

  @override
  String get v6RecordsUnavailable => 'Nie udało się wczytać zapisów';

  @override
  String get v6TodayRecords => 'Dzisiejsze zapisy';

  @override
  String get v6Pending => 'Przypomnienia na teraz';

  @override
  String get v6JournalFocus => 'Dodaj notatkę';

  @override
  String get v6Tasks => 'Zadania';

  @override
  String get v6Inventory => 'Inwentarz';

  @override
  String get v6Study => 'Nauka';

  @override
  String get v6NoRecords => 'Nie ma jeszcze zapisów';

  @override
  String get nightBootPreparing => 'Przygotowywanie Twojej przestrzeni…';

  @override
  String get nightBootMigrating => 'Aktualizowanie danych lokalnych…';

  @override
  String get nightBootMigrationHint => 'To może potrwać kilka sekund.';

  @override
  String get nightBootSecurity => 'Przygotowywanie bezpiecznej pamięci…';

  @override
  String get nightBootKeepOpen => 'Pozostaw LifeOS otwarte.';

  @override
  String get todayCaptureUncertain =>
      'Niektóre wpisy mogły zostać zapisane. Sprawdź zapisy, zanim dodasz poprawioną wersję. Ten szkic nie zostanie wysłany ponownie.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Nie udało się otworzyć potwierdzenia. Nic nie zapisano; szkic jest gotowy do ponownej próby.';

  @override
  String get brainZReportPreviewTitle => 'Sprawdź przed zapisaniem';

  @override
  String get brainZReportPreviewBody =>
      'Nic nie zapisano. Sprawdź ilości i wybierz nowe pomiary do zapisu. Dotychczasowe pomiary i wpisy Dzisiaj pozostaną bez zmian.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Pomiar na ten dzień jest już zapisany. Zostanie zachowany i nie będzie dodany ponownie.';

  @override
  String get brainZReportRejected =>
      'Niektóre pomiary mają nieobsługiwane jednostki lub sprzeczne dane i zostały pominięte. Sprawdź je w oryginalnym wpisie.';

  @override
  String get brainZReportConfirmSelected => 'Zapisz wybrane pomiary';

  @override
  String get brainZReportDiscardPreview => 'Odrzuć podgląd';

  @override
  String get brainZReportUndoSaved => 'Cofnij ten zapis';

  @override
  String get brainZReportUndoScope =>
      'Możesz cofnąć ten zapis, dopóki ten ekran jest otwarty, pod warunkiem że zapisy się nie zmieniły.';

  @override
  String get brainZReportReviewFailed =>
      'Zapis lub cofnięcie nie mogły zostać ukończone. Istniejące dane zachowano. Sprawdź ponownie; jeśli zapisy się zmieniły, zweryfikuj je w oryginalnym wpisie.';

  @override
  String get brainZReportSaveUndone =>
      'Ten zapis został cofnięty. Wcześniejsze zapisy pozostały bez zmian.';

  @override
  String get aiGatewayTitle => 'AI ONLINE';

  @override
  String get aiGatewayDescription =>
      'AI online wymaga osobnego zatwierdzenia każdego tekstu. Do dostawcy AI trafia tylko zatwierdzony przez Ciebie tekst; jeśli nie używasz AI, nic nie jest udostępniane. Serwer kontroluje dzienne limity i dostępność. Ręczne zapisy działają bez AI.';

  @override
  String get aiGatewayStatusAvailable => 'AI online jest dostępne.';

  @override
  String get aiGatewayStatusUnavailable =>
      'AI online jest obecnie niedostępne.';

  @override
  String get aiGatewayUnavailable =>
      'AI jest niedostępne lub Twoja sesja wymaga uwagi. Tekst został zachowany. Możesz dodać wpis ręcznie.';

  @override
  String get aiGatewayPaused =>
      'AI jest u nas na jakiś czas wstrzymane. Twój tekst został zachowany i nic nie zostało policzone. Możesz użyć ręcznego wpisu.';

  @override
  String get aiGatewayLimit =>
      'Osiągnięto limit użycia AI. Tekst został zachowany. Ręczne wpisy pozostają dostępne.';

  @override
  String get aiShareTitle => 'Udostępnić ten tekst AI?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Ten tekst zostanie wysłany przez serwer LifeOS do $provider, model $model, aby zamienić go we wpisy do sprawdzenia lub odpowiedzieć na Twoje pytanie. Tekst może zawierać napisane przez Ciebie informacje o zdrowiu lub inne wrażliwe dane osobowe; zostanie przekazany do Stanów Zjednoczonych i tam przetworzony. Żadne inne zapisy, dźwięk ani zdjęcia nie są dodawane. LifeOS nie przechowuje tekstu ani odpowiedzi AI na swoim serwerze; Anthropic przechowuje je zgodnie ze swoimi warunkami handlowymi. Zgodnie z warunkami handlowymi Anthropic nie są one używane do trenowania modeli. Wysłanego tekstu nie można wycofać. Dzienny limit: $limit żądań AI. Sprawdź tekst poniżej.';
  }

  @override
  String get aiShareSend => 'Zgadzam się, wyślij';

  @override
  String get aiShareConsentLabel =>
      'Wyrażam wyraźną zgodę na przetwarzanie tego tekstu, w tym ewentualnych informacji o zdrowiu, przez Anthropic w USA na potrzeby tego żądania.';

  @override
  String get aiSharePrivacyLink => 'Polityka prywatności';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (USA)';

  @override
  String get aiAnswerQuestionOnly =>
      'Wyłącznie na podstawie Twojego pytania. Twoja zapisana historia nie została udostępniona.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Kwoty w tej odpowiedzi nie pochodzą z Twoich zapisów i mogą być błędne. Do własnych danych użyj „Zapytaj moje wpisy”.';

  @override
  String get aiGatewayReviewRequired =>
      'Wynik poprzedniego żądania AI jest nieznany. Tekst został zachowany. Nowe żądanie AI możesz wysłać za około dziesięć minut. Nadal możesz dodawać zapisy ręcznie.';

  @override
  String get aiGatewayNotRetryable =>
      'Wynik poprzedniego przetwarzania tego tekstu jest nieznany, więc nie można go jeszcze wysłać ponownie. Tekst został zachowany. Spróbuj ponownie za około dziesięć minut lub dodaj zapis ręcznie.';

  @override
  String get aiGatewayModelRefused =>
      'AI nie odpowiedziało na to żądanie. Tekst został zachowany.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'Nie udało się użyć odpowiedzi AI. Tekst został zachowany; możesz spróbować ponownie później.';

  @override
  String get supportSummaryTitle => 'Podsumowanie dla pomocy';

  @override
  String get supportSummaryDescription =>
      'Przed skopiowaniem sprawdź podsumowanie. Zawiera wersję aplikacji i kompilacji, system operacyjny, czas utworzenia w UTC, wersję schematu danych i zapisane kody stanu synchronizacji. Brakujące wartości pozostają nieznane. Logi i treści osobiste nie są uwzględniane. Nic nie jest wysyłane automatycznie.';

  @override
  String get supportSummaryGenerate => 'Utwórz podsumowanie';

  @override
  String get supportSummaryRefresh => 'Odśwież podsumowanie';

  @override
  String get supportSummaryCopy => 'Kopiuj podsumowanie';

  @override
  String get supportSummaryCopied => 'Podsumowanie skopiowane';

  @override
  String get supportSummaryCopyFailed =>
      'Nie udało się skopiować podsumowania. Spróbuj ponownie.';

  @override
  String get supportSummaryGenerateFailed =>
      'Nie udało się utworzyć podsumowania. Spróbuj ponownie.';

  @override
  String get legalPrivacyS4P2 =>
      'Dziennik głosowy i Z-Report mogą korzystać z systemowego rozpoznawania mowy. Zależnie od urządzenia, systemu operacyjnego i ustawień dostawca usługi rozpoznawania mowy może przetwarzać dźwięk przez sieć. Dostępność i przetwarzanie wyłącznie na urządzeniu nie są gwarantowane. Możesz zamiast tego wpisać tekst ręcznie.';

  @override
  String get healthPss10CollectionPaused =>
      'Nowe kwestionariusze PSS-10 są tymczasowo niedostępne na czas weryfikacji praw do ich wykorzystania oraz wersji językowych. Istniejące zapisy pozostają bez zmian. Inne funkcje monitorowania stresu są nadal dostępne.';

  @override
  String get financeManualPendingNotice =>
      'Poprzedni wpis może być niekompletny. Wznów go albo wybierz „Finanse · Nowa transakcja”, aby rozpocząć osobny wpis.';

  @override
  String get financeManualResumeButton => 'Wznów wpis';

  @override
  String get settingsReauthTitle => 'Zaloguj się ponownie dla bezpieczeństwa';

  @override
  String get settingsReauthBody =>
      'Aby usunąć konto, ostatnie logowanie musi pochodzić z ostatnich 10 minut. Zaloguj się ponownie na to konto. Konto nie zostało usunięte.';

  @override
  String get settingsReauthButton => 'Zaloguj się ponownie';

  @override
  String get settingsReauthButtonSemantics =>
      'Zaloguj się ponownie, aby kontynuować usuwanie konta';

  @override
  String get settingsReauthCancelled =>
      'Logowanie nie zostało ukończone. Konto nie zostało usunięte.';

  @override
  String get settingsReauthOtherAccount =>
      'Zalogowano się na inne konto, więc usuwanie nie zostało kontynuowane. Żadne konto nie zostało usunięte.';

  @override
  String get settingsReauthStillRequired =>
      'Nie udało się potwierdzić, że logowanie jest niedawne. Konto nie zostało usunięte. Spróbuj ponownie.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Obecnie nie można potwierdzić bezpiecznego usunięcia danych wyłącznie tego konta. Konto ani lokalne zapisy nie zostały usunięte.';

  @override
  String get todayStressComputationHeader =>
      'WSKAŹNIK STRESU — SPOSÓB OBLICZANIA\n\nWynik = Σ (waga × wartość znormalizowana) × 100';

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
    return '▸ $name$suffix\n   Wartość surowa: $raw\n   $formula\n   Znormalizowana: $normalized\n   Waga: $weight\n   Udział: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Suma = $total\nWynik = $score/100 ($level)\n\nŹródła\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Zdrowie: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g białka';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml wody';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value h snu';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value min cardio';
  }

  @override
  String get aiSummaryWorkoutDone => 'trening ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Inwestycja';

  @override
  String get aiSummaryTxWithdraw => 'Wypłata';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Nauka: $minutes min';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Zgodność: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Nie zrozumiano: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'śr.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Wiek';

  @override
  String get healthCardioFactorSystolic => 'Ciśnienie skurczowe';

  @override
  String get healthCardioFactorTotalCholesterol => 'Cholesterol całkowity';

  @override
  String get healthCardioFactorMaleSex => 'Płeć męska';

  @override
  String get healthCardioFactorSmoking => 'Obecne palenie';

  @override
  String get receiptScanAction => 'Skanuj paragon';

  @override
  String get receiptScanRationaleTitle => 'Skanuj paragon';

  @override
  String get receiptScanRationaleBody =>
      'Aparat otwiera się tylko na czas tego skanu. Paragon jest odczytywany na Twoim urządzeniu; zdjęcie nie jest zapisywane ani nigdzie wysyłane. Znaleziona kwota, data i sprzedawca są pokazywane do potwierdzenia.';

  @override
  String get receiptScanContinue => 'Dalej';

  @override
  String get receiptScanCancel => 'Anuluj';

  @override
  String get receiptScanUnavailable =>
      'Skanowanie paragonów jest teraz niedostępne. Możesz wpisać kwotę.';

  @override
  String get receiptScanNoTotal =>
      'Na tym paragonie nie znaleziono sumy. Spróbuj ponownie z całym paragonem w kadrze albo wpisz kwotę.';

  @override
  String get receiptScanFallbackLabel => 'Paragon';

  @override
  String receiptScanSheetDated(String date) {
    return 'Data paragonu: $date. Zdjęcie zostało odczytane na Twoim urządzeniu i nie zostało zachowane.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Na paragonie nie ma wyraźnej daty, więc wpis zostanie zapisany pod datą $date. Zdjęcie zostało odczytane na Twoim urządzeniu i nie zostało zachowane.';
  }

  @override
  String get mcpSettingsTitle => 'Połącz swojego klienta AI';

  @override
  String get mcpSettingsSub =>
      'Dostęp tylko do odczytu dla Twojej aplikacji AI';

  @override
  String get mcpIntro =>
      'Daj swojej aplikacji AI (Claude, ChatGPT i inne) dostęp tylko do odczytu do podsumowania wybranych kategorii.';

  @override
  String get mcpConsent =>
      'Przy tym połączeniu podsumowanie wybranych kategorii jest przechowywane na serwerze w postaci zaszyfrowanej. Gdy Twój klient AI pyta, serwer otwiera je tylko na ten moment i go nie zapisuje. Każdy, kto ma token, może odczytać podsumowanie; nie udostępniaj go.';

  @override
  String get mcpLabelField => 'Nazwa połączenia';

  @override
  String get mcpCategoriesLabel => 'Kategorie';

  @override
  String get mcpCategoryOffHint => 'Wyłączona w pamięci mentora';

  @override
  String get mcpDurationLabel => 'Czas trwania';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0';
  }

  @override
  String get mcpCreate => 'Utwórz połączenie';

  @override
  String get mcpNoCategory => 'Wybierz co najmniej jedną kategorię.';

  @override
  String get mcpTokenOnceTitle => 'Skopiuj teraz swój token';

  @override
  String get mcpTokenOnceBody =>
      'Ten token nie zostanie pokazany ponownie. Każdy, kto go ma, może odczytać podsumowanie; nie udostępniaj go.';

  @override
  String get mcpCopy => 'Kopiuj';

  @override
  String get mcpCopied => 'Skopiowano';

  @override
  String get mcpDone => 'Gotowe';

  @override
  String get mcpConnections => 'Twoje połączenia';

  @override
  String mcpExpires(String date) {
    return 'Koniec: $date';
  }

  @override
  String get mcpRevoked => 'Dostęp cofnięty';

  @override
  String get mcpRevokeWaiting =>
      'Zakończono na tym telefonie. Serwer dowie się o tym, gdy tylko będzie można się z nim połączyć.';

  @override
  String get mcpRevoke => 'Cofnij dostęp';

  @override
  String get mcpAccessLog => 'Dziennik dostępu';

  @override
  String get mcpAccessLogEmpty => 'Nie było jeszcze dostępu.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 elem.';
  }

  @override
  String get mcpUnavailable => 'Serwer połączeń nie jest jeszcze gotowy.';

  @override
  String get mcpApproveTitle => 'Prośba o dostęp';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client prosi o odczyt podsumowania Twoich wpisów. Odpowiedź trafi do $host.';
  }

  @override
  String get mcpPeriodLabel => 'Dane z ostatnich';

  @override
  String get mcpApproveSample => 'Przykład tego, co otrzyma';

  @override
  String get mcpApproveSampleEmpty =>
      'W tych obszarach w tym okresie nie ma nic.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Co zostanie udostępnione, dzień po dniu: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Także wzorce znalezione między nimi w tym okresie.';

  @override
  String get mcpApproveSampleFailed =>
      'Nie udało się przygotować podsumowania, więc teraz nie można niczego udostępnić.';

  @override
  String mcpApproveEnds(String client) {
    return 'Dostęp kończy się 15 minut po tym, jak $client go odbierze, a od razu, gdy go cofniesz.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client prosi o obszar zdrowia. Zapisy o zdrowiu nie są udostępniane zewnętrznym aplikacjom.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Dane z Apple Health ani Health Connect nigdy nie są udostępniane.';

  @override
  String get mcpApproveIrreversible =>
      'Tego, co aplikacja już odczytała, nie da się cofnąć.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client znajduje się w tym kraju: $country. To, na co pozwolisz, opuszcza aplikację i trafia tam.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'To, co otrzyma $client, podlega warunkom tej usługi, a nie warunkom LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Zgodnie ze swoimi warunkami $client nie trenuje modeli AI na tych danych.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Zgodnie ze swoimi warunkami $client może trenować modele AI na tych danych.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Zgodnie z warunkami tej usługi to Ty wybierasz w ustawieniach $client, czy modele AI mogą być trenowane na tych danych.';
  }

  @override
  String get mcpApproveTermsLink => 'Przeczytaj warunki';

  @override
  String get mcpApproveAllow => 'Zezwól';

  @override
  String get mcpApproveDeny => 'Odmów';

  @override
  String mcpApproveDone(String client) {
    return 'Dostęp przyznany. Możesz wrócić do $client.';
  }

  @override
  String get mcpApproveRefused =>
      'Nie można odpowiedzieć na tę prośbę: aplikacja, która ją wysłała, jest nieznana lub link jest niepełny.';

  @override
  String get mcpApproveConsent =>
      'Najpierw zezwól w ustawieniach prywatności na dostęp aplikacji zewnętrznych.';

  @override
  String get mcpServerAddress => 'Adres dla Twojej aplikacji AI';

  @override
  String get mcpServerAddressHint =>
      'Dodaj ten adres w swojej aplikacji AI. Za każdym razem poprosi tutaj o Twoją zgodę.';

  @override
  String get aiReportEmailAction => 'Wyślij do pomocy e-mailem';

  @override
  String get aiReportIncludeAnswer => 'Dołącz tekst odpowiedzi';

  @override
  String get aiReportEmailSubject => 'Zgłoszenie odpowiedzi AI w LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'Nie znaleziono aplikacji pocztowej. Napisz na $email.';
  }

  @override
  String get crisisTitle => 'Nie musisz być z tym w pojedynkę';

  @override
  String get crisisBody =>
      'Dziękujemy za tę wiadomość. LifeOS nie może pomóc w nagłej sytuacji, a ten tekst nie został wysłany do AI. Jeśli grozi Ci bezpośrednie niebezpieczeństwo, zadzwoń pod lokalny numer alarmowy. Poniżej znajdziesz bezpłatny, poufny telefon zaufania w swoim kraju.';

  @override
  String get crisisFindHelpline => 'Znajdź telefon zaufania';

  @override
  String get crisisClose => 'Zamknij';

  @override
  String get settingsRowCoachingTitle => 'Coaching';

  @override
  String get settingsRowCoachingSub => 'Wybierz ton coachingu';

  @override
  String get settingsRowMemoryTitle => 'Pamięć';

  @override
  String get settingsRowMemorySub =>
      'Co LifeOS pamięta z Twoich potwierdzonych wpisów';

  @override
  String get settingsMemoryHeroNoAi => 'Co pamięta LifeOS.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return '$a i $b: w Twoich wpisach nie ma jeszcze stałego związku.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Czat tymczasowy: serwer LifeOS nie przechowuje ani tego tekstu, ani jego odcisku. Na potrzeby dziennego limitu AI przechowuje z tego zapytania tylko konto, identyfikator, sesję logowania, czas, rodzaj, plan, cennik, długość w tokenach, koszt i to, czy się zakończyło.';

  @override
  String dataGoesTo(String places) {
    return 'Dokąd trafia: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'ten telefon';

  @override
  String get dataPlaceLifeosServer => 'serwer LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, dostawca AI online';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'przez serwer LifeOS do AI online, tylko w tekście, który za każdym razem zatwierdzasz';

  @override
  String get dataPlaceCrashService => 'Sentry, usługa raportów o awariach';

  @override
  String get dataPlaceExternalTool => 'zewnętrzne narzędzie AI, które łączysz';

  @override
  String get aiMadeTag => 'Utworzone przez AI';

  @override
  String get dataPlaceSpeechService =>
      'usługa rozpoznawania mowy telefonu, która może przetwarzać Twój głos online';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'dostawca AI online, podawany przed każdym wysłaniem';

  @override
  String get mcpConsentNeeded =>
      'Zewnętrzny dostęp AI jest wyłączony, więc nic nie wysłano. Najpierw włącz go w Uprawnieniach.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ostatnie wiadomości z tej rozmowy ($count: Twoje pytania i odpowiedzi AI) są również wysyłane jako kontekst. LifeOS nie przechowuje ich na swoim serwerze.',
      many:
          'Ostatnie wiadomości z tej rozmowy ($count: Twoje pytania i odpowiedzi AI) są również wysyłane jako kontekst. LifeOS nie przechowuje ich na swoim serwerze.',
      few:
          'Ostatnie wiadomości z tej rozmowy ($count: Twoje pytania i odpowiedzi AI) są również wysyłane jako kontekst. LifeOS nie przechowuje ich na swoim serwerze.',
      one:
          'Ostatnia wiadomość z tej rozmowy (Twoje pytanie lub odpowiedź AI) jest również wysyłana jako kontekst. LifeOS nie przechowuje jej na swoim serwerze.',
    );
    return '$_temp0';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Wyłącznie na podstawie tej rozmowy. Twoje zapisane wpisy nie zostały udostępnione.';

  @override
  String get brainChatNew => 'Nowa rozmowa';

  @override
  String get brainChatDeviceOnly =>
      'Ta rozmowa pozostaje tylko w pamięci tego urządzenia. Nie jest zapisywana ani synchronizowana.';

  @override
  String get xferFeatureName => 'Zmieniam telefon';

  @override
  String get xferNewPhoneEntry => 'Mam kopię zapasową ze starego telefonu';

  @override
  String get xferSettingsSub =>
      'Przenoszenie danych na nowy telefon za pomocą zaszyfrowanego pliku';

  @override
  String get xferExportIntro =>
      'Zostanie utworzony zaszyfrowany plik z Twoimi danymi oraz kod. Przenieś plik na nowy telefon i tam wpisz kod. Nic nie opuści tego telefonu, dopóki plik nie zostanie udostępniony.';

  @override
  String get xferExportCreate => 'Utwórz plik przenoszenia';

  @override
  String get xferExportWorking => 'Przygotowywanie pliku…';

  @override
  String get xferExportCodeTitle => 'Kod przenoszenia';

  @override
  String get xferExportCodeNote =>
      'Zapisz ten kod lub przechowaj go w bezpiecznym miejscu. Bez kodu nie można otworzyć pliku, a aplikacja go nie zapisuje. Nie wysyłaj kodu razem z plikiem.';

  @override
  String get xferExportShare => 'Udostępnij plik';

  @override
  String xferExportErrKeys(String contact) {
    return 'Nie udało się odczytać klucza zabezpieczeń na tym telefonie, więc nic nie zostało spakowane. Nic nie zostało zmienione. Spróbuj ponownie; jeśli problem się powtarza, napisz na $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Nie udało się otworzyć danych w celu spakowania. Nic nie zostało zmienione. Spróbuj ponownie; jeśli problem się powtarza, napisz na $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'Nie udało się teraz wykonać spójnej kopii danych. Nic nie zostało zmienione. Zamknij inne aplikacje i spróbuj ponownie.';

  @override
  String get xferExportErrVerify =>
      'Nie udało się zweryfikować kopii, więc plik nie został utworzony. Nic nie zostało zmienione. Spróbuj ponownie.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Na tym telefonie jest plik danych, którego ta wersja nie może bezpiecznie spakować, dlatego plik przenoszenia nie został utworzony: plik z brakującymi danymi byłby gorszy niż jego brak. Twoje dane na tym telefonie pozostały nietknięte. Napisz na $contact, a pomożemy w przeniesieniu.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Nie udało się utworzyć pliku przenoszenia. Nic nie zostało zmienione. Spróbuj ponownie; jeśli problem się powtarza, napisz na $contact.';
  }

  @override
  String get xferContactSupport => 'Skontaktuj się z pomocą';

  @override
  String get xferRestoreIntro =>
      'Wybierz plik przenoszenia utworzony na starym telefonie i wpisz jego kod. Działa to tylko na telefonie, który nie ma jeszcze danych LifeOS.';

  @override
  String get xferRestorePickFile => 'Wybierz plik przenoszenia';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Plik: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Kod przenoszenia';

  @override
  String get xferRestoreStart => 'Przenieś moje dane na ten telefon';

  @override
  String get xferRestoreWorking => 'Sprawdzanie pliku i przenoszenie danych…';

  @override
  String get xferRestoreErrCodeFormat =>
      'To nie wygląda na kod przenoszenia. Sprawdź go i spróbuj ponownie.';

  @override
  String get xferRestoreErrWrong =>
      'Kod jest nieprawidłowy lub plik jest uszkodzony. Na tym telefonie nic nie zostało zmienione. Sprawdź kod i plik.';

  @override
  String get xferRestoreErrNotPackage =>
      'To nie jest plik przenoszenia LifeOS. Nic nie zostało zmienione.';

  @override
  String get xferRestoreErrNewer =>
      'Ten plik został utworzony w nowszej wersji LifeOS. Zaktualizuj aplikację na tym telefonie i spróbuj ponownie. Nic nie zostało zmienione.';

  @override
  String get xferRestoreErrDamaged =>
      'Plik jest niekompletny lub uszkodzony. Skopiuj go ponownie ze starego telefonu. Nic nie zostało zmienione.';

  @override
  String get xferRestoreErrHasData =>
      'Ten telefon ma już dane LifeOS, więc nic nie zostało zastąpione. Przenoszenie danych działa tylko na telefonie bez danych.';

  @override
  String get xferRestoreErrStorage =>
      'Nie udało się teraz odczytać bezpiecznej pamięci telefonu. Nic nie zostało zmienione. Spróbuj ponownie za chwilę.';

  @override
  String get xferRestoreErrPlacement =>
      'Przenoszenie danych zostało przerwane. Twoje pliki są bezpieczne. Całkowicie zamknij LifeOS i otwórz go ponownie; przenoszenie będzie kontynuowane.';

  @override
  String get xferRestoreErrPending =>
      'Przenoszenie jest już w toku. Aby je kontynuować, całkowicie zamknij LifeOS i otwórz go ponownie.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Nie udało się przenieść danych. Nic nie zostało usunięte. Spróbuj ponownie; jeśli problem się powtarza, napisz na $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'Dane są na tym telefonie';

  @override
  String get xferRestoreDoneBody =>
      'Aby kontynuować, całkowicie zamknij LifeOS i otwórz go ponownie.';

  @override
  String get xferRestoreAsideNote =>
      'Pliki na tym telefonie, których nie udało się odczytać, zostały odłożone na bok, a nie usunięte.';

  @override
  String get xferResumeFailedTitle => 'Przenoszenie zostało przerwane';

  @override
  String get xferResumeFailedBody =>
      'LifeOS nie zdołał dokończyć przenoszenia danych. Nic nie zostało usunięte. Można spróbować ponownie albo zrezygnować z tego przenoszenia i otworzyć aplikację normalnie.';

  @override
  String get xferResumeAbandon => 'Zrezygnuj z przenoszenia';

  @override
  String get xferLegacyTitle => 'Stare niezaszyfrowane kopie zapasowe';

  @override
  String xferLegacyBody(int count) {
    return 'Stare pliki kopii zapasowych z wcześniejszych wersji: $count. Są zapisane na tym telefonie bez szyfrowania i zawierają wpisy jako zwykły tekst.';
  }

  @override
  String get todayPriorityTitle => 'Wymaga uwagi';

  @override
  String get todayPriorityWhyNow => 'Dlaczego teraz';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return '$kind: po terminie ($_temp0)';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: dzisiaj';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: jutro';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return '$kind: za $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'Gwarancja kończy się dzisiaj';

  @override
  String get todayPriorityWarrantyTomorrow => 'Gwarancja kończy się jutro';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return 'Gwarancja kończy się za $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'Twój tekst';

  @override
  String get todayPrioritySheetType => 'Rodzaj';

  @override
  String get todayPrioritySheetDate => 'Data';

  @override
  String get todayPrioritySheetSource => 'Źródło';

  @override
  String get todayPrioritySheetConfirmed => 'Potwierdzono';

  @override
  String get todayPrioritySourceUserManual => 'Wpisane przez Ciebie';

  @override
  String get todayPrioritySourceImportCsv => 'Import CSV';

  @override
  String get todayPrioritySourceHealthkit => 'Dane zdrowotne';

  @override
  String get todayPrioritySourceCalendar => 'Kalendarz';

  @override
  String get todayPrioritySourcePhotoOcr => 'Skan zdjęcia';

  @override
  String get todayPrioritySourceParsedAi => 'Odczytane z Twojego tekstu';

  @override
  String xferLegacyHint(String feature) {
    return 'Chcesz zachować kopię? Najpierw utwórz zaszyfrowany plik za pomocą „$feature”.';
  }

  @override
  String get xferLegacyDelete => 'Usuń je';

  @override
  String get xferLegacyKeep => 'Na razie zostaw';

  @override
  String get xferLegacyConfirmTitle => 'Usunąć stare pliki kopii zapasowych?';

  @override
  String get xferLegacyConfirmBody =>
      'Zostaną usunięte z tego telefonu i nie będzie można ich przywrócić.';

  @override
  String get xferLegacyDeleted =>
      'Stare pliki kopii zapasowych zostały usunięte.';

  @override
  String get xferLegacyShared =>
      'Te pliki mogą zawierać także wpisy innych osób, które korzystały z aplikacji na tym telefonie.';

  @override
  String get xferLegacyOnlyCopy =>
      'Jeden z tych plików może zawierać wpisy, których nie ma w aplikacji. Jeśli go usuniesz, te wpisy przepadną na zawsze.';

  @override
  String get xferLegacyReview => 'Zobacz';

  @override
  String get xferLegacyDeleteFailed =>
      'Nie udało się usunąć starych plików kopii zapasowych. Spróbuj ponownie.';

  @override
  String get xferDeviceBackupNotice =>
      'Kopia zapasowa telefonu (iCloud lub Google) nie obejmuje danych LifeOS. Przed zmianą telefonu należy utworzyć tutaj plik przenoszenia. Wpisów z dziennika wdzięczności jeszcze w nim nie ma.';

  @override
  String xferBackupNotice(String feature) {
    return 'Nowe kopie zapasowe w postaci zwykłego tekstu nie są już tworzone. Aby wykonać kopię zapasową lub przenieść dane, użyj „$feature” w Ustawieniach.';
  }

  @override
  String get memoryAskEntry => 'Zapytaj moje wpisy';

  @override
  String get memoryAskHint =>
      'np. Jakie rachunki miały termin w zeszłym miesiącu?';

  @override
  String get memoryAskSend => 'Zapytaj';

  @override
  String get memoryNotUnderstood =>
      'Nie zrozumiałem. Możesz zapytać na przykład:';

  @override
  String get memoryExampleBill =>
      'Jakie rachunki miały termin w zeszłym miesiącu?';

  @override
  String get memoryExampleWarranty => 'Czy któraś gwarancja niedługo wygasa?';

  @override
  String get memoryExampleAppointment => 'Czy mam spotkania w tym tygodniu?';

  @override
  String get memoryUnreadable =>
      'Nie mogłem teraz odczytać Twoich wpisów, więc nie mogę odpowiedzieć. Spróbuj później.';

  @override
  String get memoryUnsupported =>
      'Na razie nie mogę odpowiedzieć na to z Twoich wpisów. Wydatki, przychody, sumy i dane zdrowotne nie są uwzględnione.';

  @override
  String get memoryTopicBill => 'rachunek';

  @override
  String get memoryTopicAppointment => 'spotkanie';

  @override
  String get memoryTopicWarranty => 'gwarancja';

  @override
  String get memoryPeriodAll => 'Wszystkie daty';

  @override
  String get memoryPeriodToday => 'Dziś';

  @override
  String get memoryPeriodTomorrow => 'Jutro';

  @override
  String get memoryPeriodThisWeek => 'Ten tydzień';

  @override
  String get memoryPeriodLastWeek => 'Zeszły tydzień';

  @override
  String get memoryPeriodThisMonth => 'Ten miesiąc';

  @override
  String get memoryPeriodLastMonth => 'Zeszły miesiąc';

  @override
  String get memoryPeriodUpcoming => 'Nadchodzące (od dziś do 30 dni naprzód)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Następne $days dnia',
      many: 'Następne $days dni',
      few: 'Następne $days dni',
      one: 'Następny 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ostatnie $days dnia',
      many: 'Ostatnie $days dni',
      few: 'Ostatnie $days dni',
      one: 'Ostatni 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Okres: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wpisu: $topic',
      many: '$n wpisów: $topic',
      few: '$n wpisy: $topic',
      one: '1 wpis: $topic',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Tak';

  @override
  String memoryNoneInRange(String topic) {
    return 'W tym okresie nie masz potwierdzonych wpisów ($topic).';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Nie potwierdzono jeszcze żadnych wpisów ($topic), więc nie wiem.';
  }

  @override
  String get memoryLimitsTitle => 'Ograniczenia';

  @override
  String get memoryLimitOnlyConfirmed =>
      'Liczone są tylko wpisy potwierdzone przez Ciebie.';

  @override
  String get memoryLimitBillNoPayment =>
      'Rachunki nie przechowują statusu płatności, więc nie wiem, które zostały opłacone.';

  @override
  String get memoryLimitWarrantyEnd =>
      'Zapisana data gwarancji jest traktowana jako data jej końca.';

  @override
  String get memorySourcesTitle => 'Wpisy źródłowe';

  @override
  String get memoryItemAmount => 'Kwota';

  @override
  String get settingsStreakShowTitle => 'Pokaż serie';

  @override
  String get settingsStreakShowSub =>
      'Domyślnie wyłączone. Pojedynczy opuszczony dzień nie przerywa serii.';

  @override
  String get settingsStreakPauseTitle => 'Wstrzymaj serie';

  @override
  String get settingsStreakPauseSub =>
      'Wstrzymane dni nie przerywają serii i się nie liczą. Wyłącz, aby wznowić.';

  @override
  String get todayFocusTitle => 'Priorytety na dziś';

  @override
  String get todayFocusSub => 'Wybierz, co pokazać najpierw';

  @override
  String get todayFocusIntro =>
      'Wybierz, co ma być na górze w Dziś. Jeśli nic nie wybierzesz, obowiązuje kolejność ogólna.';

  @override
  String get todayFocusAreaBills => 'Rachunki';

  @override
  String get todayFocusAreaAppointments => 'Wizyty';

  @override
  String get todayFocusAreaWarranties => 'Gwarancje';

  @override
  String get todayFocusGeneralHint =>
      'Brak wyboru: Dziś używa ogólnej kolejności.';

  @override
  String get todayFocusSave => 'Zapisz';

  @override
  String get todayFocusSaved => 'Priorytety zapisane';

  @override
  String get todayFocusOnbTitle => 'Co ma wyróżniać Dziś? (opcjonalnie)';

  @override
  String get nehirSensitiveShow => 'Pokazuj wrażliwe wpisy';

  @override
  String get nehirSensitiveShowSub =>
      'Zdrowie, pieniądze i sprawy osobiste w tym przebiegu dnia. Wyłączone, dopóki nie włączysz.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Dawne wpisy w dzienniku pozostają ukryte, gdy wrażliwe wpisy są wyłączone.';

  @override
  String get nehirAxisPast => 'Przeszłość';

  @override
  String get nehirAxisNow => 'Teraz';

  @override
  String get nehirAxisFuture => 'Nadchodzące';

  @override
  String get nehirAxisDayEnd => 'Koniec dnia';

  @override
  String get nehirAxisTimed => 'Z godziną';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Jutro · pozycje: $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'Jutro · nic nie zaplanowano';

  @override
  String get nehirEmptyPlan => 'Na dziś nic nie zaplanowano.';

  @override
  String get nehirSaySomething => 'Możesz powiedzieć:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'Czy jakieś urządzenie ma gwarancję, która wkrótce wygasa?';

  @override
  String get nehirMood => 'Nastrój';

  @override
  String get nehirJournalHint => 'Dziennik… co masz na myśli?';

  @override
  String get nehirJournalSave => 'Zapisz';

  @override
  String get nehirJournalSaved => 'Dziennik zapisany';

  @override
  String get nehirJournalReadOnly =>
      'Dziennik można pisać tylko dzisiaj; ten dzień jest tylko do podglądu.';

  @override
  String get nehirJournalNone => 'Brak dziennika z tego dnia.';

  @override
  String get nehirMore => 'Więcej';

  @override
  String get nehirArchive => 'Archiwum — minione dni';

  @override
  String get nehirPrograms => 'Programy';

  @override
  String get nehirAiJournal => 'Dziennik AI';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => 'Szybki wpis';

  @override
  String get nehirQuickTitle => 'Szybki wpis';

  @override
  String get nehirQuickNote =>
      'Wpis ręczny. Główna droga: opowiedz lub zapytaj.';

  @override
  String get nehirSummaryTitle => 'Podsumowanie dnia';

  @override
  String get nehirSummaryNone => 'Nic nie zapisano dla tego dnia.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rutyny: ukończono $done z $total';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Potwierdzone wpisy: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Woda: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Woda';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'Wodę można dodać tylko dzisiaj.';

  @override
  String get nehirJumpTomorrow => 'Jutro';

  @override
  String get nehirJumpNextWeek => 'Przyszły tydzień';

  @override
  String get nehirJumpNextMonth => 'Przyszły miesiąc';

  @override
  String get nehirJumpClose => 'Zamknij';

  @override
  String get nehirPrevMonth => 'Poprzedni miesiąc';

  @override
  String get nehirNextMonth => 'Następny miesiąc';

  @override
  String get nehirPrevWeek => 'Poprzedni tydzień';

  @override
  String get nehirNextWeek => 'Następny tydzień';

  @override
  String get nehirWeeklySummary => 'Podsumowanie tygodnia';

  @override
  String get nehirMonthlyDigest => 'Podsumowanie miesiąca';

  @override
  String get nehirCellToday => 'dziś';

  @override
  String get nehirAmendKeepsOld => 'Stara wartość zostaje w historii zmian.';

  @override
  String get nehirAmendSaved =>
      'Poprawka zapisana; stara wartość jest w historii.';

  @override
  String get nehirAmendFailed =>
      'Nie udało się zapisać poprawki; wpis się nie zmienił.';

  @override
  String get nehirAmendNotForKind =>
      'Wpisy pomiarów i finansów są zapisywane także na innych ekranach, więc nie można ich tu poprawić; edytuj je na odpowiednim ekranie.';

  @override
  String get nehirAmendFuture =>
      'Zrealizowanego wpisu (paragonu) nie można przenieść na przyszłą datę.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji dzisiaj',
      many: '$count transakcji dzisiaj',
      few: '$count transakcje dzisiaj',
      one: '1 transakcja dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu zdrowotnego dzisiaj',
      many: '$count wpisów zdrowotnych dzisiaj',
      few: '$count wpisy zdrowotne dzisiaj',
      one: '1 wpis zdrowotny dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktywnej rutyny',
      many: '$count aktywnych rutyn',
      few: '$count aktywne rutyny',
      one: '1 aktywna rutyna',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Otwiera istniejący ekran obszaru; Twoje wpisy zostają tam, gdzie są.';

  @override
  String get importPdfFormatNote =>
      'Wyciągi w formacie PDF z tekstem, który można zaznaczyć, również są odczytywane na Twoim urządzeniu; zeskanowane pliki PDF nie są obsługiwane.';

  @override
  String get importPdfNoText =>
      'Nie znaleziono tekstu w tym pliku PDF. Może to być skan, a LifeOS nie wykonuje OCR.';

  @override
  String get importPdfNoRows =>
      'W tym pliku PDF nie znaleziono wierszy z datą i kwotą.';

  @override
  String get importPdfEncrypted =>
      'Ten plik PDF jest chroniony hasłem lub zaszyfrowany; usuń zabezpieczenie i spróbuj ponownie.';

  @override
  String get importPdfUnreadable =>
      'Nie udało się odczytać tego pliku PDF; plik może być uszkodzony.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Ten plik PDF ma więcej niż $max stron; podziel go i spróbuj ponownie.';
  }

  @override
  String get nehirChangesTitle => 'Zmiany';

  @override
  String get nehirChangesPeriodLabel => 'Zakres czasu';

  @override
  String get nehirChangesPeriodWeek => 'Ostatni tydzień';

  @override
  String get nehirChangesPeriodMonth => 'Ten miesiąc';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia z wpisami w tym zakresie',
      many: '$count dni z wpisami w tym zakresie',
      few: '$count dni z wpisami w tym zakresie',
      one: '1 dzień z wpisami w tym zakresie',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Źródło: wpisy pomiarów';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Źródło: $count wspólnego dnia',
      many: 'Źródło: $count wspólnych dni',
      few: 'Źródło: $count wspólne dni',
      one: 'Źródło: 1 wspólny dzień',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'Pewność: policzona z wpisów';

  @override
  String get nehirChangesConfStrong => 'Pewność: wysoka';

  @override
  String get nehirChangesConfCandidate => 'Pewność: kandydat';

  @override
  String get nehirChangesRelationLabel => 'Możliwy związek (nie przyczynowy)';

  @override
  String get nehirChangesNoDiff =>
      'Porównanie z poprzednim zakresem nie jest jeszcze dostępne; tutaj widać tylko to, co można policzyć z wpisów.';

  @override
  String get nehirChangesEmpty =>
      'Brak wpisów do pokazania w tym zakresie. Pojawią się tutaj, gdy dodasz wpisy.';

  @override
  String get nehirChangesMismatchLabel => 'Niespójność';

  @override
  String get lifeStringsChatAdd => 'Dodaj na czacie';

  @override
  String get lifeStringsChatReply => 'Odpowiedz na czacie';

  @override
  String get lifeStringsChatFix => 'Popraw na czacie';

  @override
  String get lifeStringsChatAsk => 'Zapytaj na czacie';

  @override
  String get lifeStringsNotMedical => 'To nie jest porada medyczna.';

  @override
  String get lifeStringsNotInvestment => 'To nie jest porada inwestycyjna.';

  @override
  String get lifeStringsCorrelationNote =>
      'Wzorce to korelacje, a nie przyczyny. To nie diagnoza ani porada, tylko sygnał wart uwagi.';

  @override
  String get lifeStringsToday => 'Dzisiaj';

  @override
  String get lifeStringsGoalsLabel => 'Cele na dziś';

  @override
  String get lifeStringsSearch => 'Szukaj';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Ukończone zadania: $pct%';
  }

  @override
  String get lifeStringsTasksName => 'Zadania codzienne';

  @override
  String get lifeStringsWaterName => 'Woda';

  @override
  String get lifeStringsCaloriesIn => 'Spożyte kalorie';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total zadania',
      many: '$total zadań',
      few: '$total zadań',
      one: '$total zadania',
    );
    return '$done / $_temp0';
  }

  @override
  String get lifeStringsRoutines => 'Rutyny';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total ukończono';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Brak rutyn.';

  @override
  String get lifeStringsTasksTitle => 'Dzisiejsze zadania';

  @override
  String get lifeStringsDiscover => 'Odkrywaj';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Obszary: $_temp0';
  }

  @override
  String get lifeStringsInsights => 'Spostrzeżenia';

  @override
  String get lifeStringsPatternsTag => 'Wzorzec';

  @override
  String get lifeStringsInsightTag => 'Spostrzeżenie';

  @override
  String get lifeStringsSuggestionTag => 'Sugestia';

  @override
  String get yasamStringsSections => 'Sekcje';

  @override
  String get yasamStringsAlignmentBarLabel => 'Dzisiejsze dopasowanie';

  @override
  String get yasamStringsGoalIntroTitle =>
      'Ustawianie celów zniknęło z tego ekranu';

  @override
  String get yasamStringsGoalIntroBody =>
      'Ustawianie celów przez czat będzie dostępne wkrótce. Na razie ten ekran pokazuje Twoje zapisane cele.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Ustawienie celu nie jest oceną medyczną ani psychologiczną. Jeśli myślisz o zrobieniu sobie krzywdy, czat wskaże Ci infolinię pomocy; w nagłym wypadku zadzwoń pod lokalny numer alarmowy.';

  @override
  String get yasamStringsGoalsSaved => 'Zapisane cele';

  @override
  String get yasamStringsGoalsNoneSaved => 'Brak zapisanych celów.';

  @override
  String get yasamStringsHabitsTitle => 'Twoje nawyki';

  @override
  String get yasamStringsHabitsEmpty => 'Brak nawyków.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n d.';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Zrobione dziś';

  @override
  String get yasamStringsHabitNotYet => 'Dziś jeszcze nie';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Tydzień $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Cele';

  @override
  String get yasamStringsQpEmptyBody => 'Brak planu na ten kwartał.';

  @override
  String get yasamStringsQpTimeline => 'Kamienie milowe';

  @override
  String get yasamStringsQpNoMilestones => 'Brak kamieni milowych.';

  @override
  String get benStringsSettingsTitle => 'Ja';

  @override
  String get benStringsForget => 'Zapomnij';

  @override
  String get benStringsAddFact => 'Dodaj';

  @override
  String get benStringsSelected => 'Wybrany';

  @override
  String get benStringsProfileSummaryLabel => 'Podsumowanie profilu';

  @override
  String get benStringsSaving => 'Zapisywanie';

  @override
  String get benStringsPlanSelected => 'wybrany';

  @override
  String get benStringsPlanNotSelected => 'niewybrany';

  @override
  String get benStringsLastBackup => 'Ostatnia kopia zapasowa';

  @override
  String get benStringsNoBackupYet => 'Brak kopii zapasowej';

  @override
  String get benStringsOnThisDevice => 'Na tym urządzeniu';

  @override
  String get benStringsDays7 => '7 dni';

  @override
  String get benStringsDays30 => '30 dni';

  @override
  String get benStringsArchivedSection => 'Zarchiwizowane';

  @override
  String get benStringsSupportSection => 'Pomoc';

  @override
  String get benStringsExportSection => 'Eksport';

  @override
  String get benStringsLogsLevelSection => 'Poziom';

  @override
  String get benStringsLogsActionsSection => 'Akcje';

  @override
  String get benStringsLogsEntriesSection => 'Wpisy';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Dziennik wdzięczności';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Ostatnie 7 dni';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Notatki: $_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Wczoraj';

  @override
  String get yasamStringsGratitudeEmpty => 'Brak notatek wdzięczności.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Medytacja';

  @override
  String get yasamStringsBreathingScreenTitle => 'Oddech';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Aktywności stylu życia';

  @override
  String get yasamStringsStatusTodo => 'Do zrobienia';

  @override
  String get yasamStringsStatusInProgress => 'W toku';

  @override
  String get yasamStringsStatusCompleted => 'Zrobione';

  @override
  String get yasamStringsStatusDropped => 'Porzucone';

  @override
  String get yasamStringsJournalNoEntry => 'Brak wpisu na dziś.';

  @override
  String get yasamStringsJournalRecent => 'Ostatnie wpisy';

  @override
  String get yasamStringsJournalCaffeine => 'Kofeina (filiżanki)';

  @override
  String get yasamStringsJournalAlcohol => 'Alkohol (jednostki)';

  @override
  String get yasamStringsJournalScreen => 'Czas przed ekranem';

  @override
  String get yasamStringsJournalOutdoor => 'Czas na świeżym powietrzu';

  @override
  String get yasamStringsJournalSocial => 'Kontakty towarzyskie';

  @override
  String get yasamStringsJournalStress => 'Poziom stresu';

  @override
  String get yasamStringsJournalNotes => 'Notatka';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m min';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h godz. $r min';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h godz.';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Charakter';

  @override
  String get yasamStringsVisionScreenTitle => 'Wizja';

  @override
  String get yasamStringsVisionEmpty => 'Nie napisano jeszcze wizji.';

  @override
  String get yasamStringsAreaHealth => 'Zdrowie';

  @override
  String get yasamStringsAreaWealth => 'Pieniądze';

  @override
  String get yasamStringsAreaRelationships => 'Relacje';

  @override
  String get yasamStringsAreaGrowth => 'Rozwój';

  @override
  String get yasamStringsAreaContribution => 'Wkład';

  @override
  String get yasamStringsAreaLifestyle => 'Styl życia';

  @override
  String get yasamStringsProjectScreenTitle => 'Projekt';

  @override
  String get yasamStringsProjectNoSteps => 'Brak kroków.';

  @override
  String get yasamStringsProjectSteps => 'Kroki';

  @override
  String get yasamStringsFreedomScreenTitle => 'Kalkulator wolności';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Stosowanie szablonu przez czat będzie dostępne wkrótce.';

  @override
  String get financeForecastTitle => 'Najbliższe 30/90 dni';

  @override
  String get financeForecastRowSub => 'Szacunek na podstawie Twoich wpisów';

  @override
  String get financeForecastRange30 => '30 dni';

  @override
  String get financeForecastRange90 => '90 dni';

  @override
  String get financeForecastLoad => 'Subskrypcje i rachunki';

  @override
  String get financeForecastIncome => 'Oczekiwane wpływy';

  @override
  String get financeForecastVar => 'Szacowane codzienne wydatki';

  @override
  String get financeForecastNet => 'Saldo';

  @override
  String financeForecastSkipped(int count) {
    return 'Pominięto w szacunku: $count (brak użytecznej daty lub okresu)';
  }

  @override
  String get financeForecastEmptyTitle => 'Na razie nie ma czego szacować';

  @override
  String get financeForecastEmptyBody =>
      'Dodaj subskrypcje lub wpływy z terminem płatności oraz kilka dni wydatków, a tutaj pojawi się szacunek.';

  @override
  String get financeForecastDisclaimer =>
      'To szacunek, a nie pewność. Opiera się na zapisanych wpisach i dotychczasowych wydatkach.';

  @override
  String get financeForecastError => 'Nie udało się wczytać szacunku.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Prawdopodobny zakres: od $low do $high';
  }

  @override
  String get financeForecastRangeNote =>
      'Zakres oparty na Twoich codziennych wydatkach z ostatnich 90 dni. To szacunek, w rzeczywistości może wyjść inaczej.';

  @override
  String get chatClose => 'Zamknij czat';

  @override
  String get chatGuide =>
      'Napisz lub powiedz, jak minął Ci dzień, albo zrób zdjęcie; LifeOS to zapisze. Tutaj możesz też pytać o swoje zapisy.';

  @override
  String get chatHint => 'Wiadomość';

  @override
  String get chatHintAiOff => 'Napisz teraz; przetworzę później';

  @override
  String get chatAiOffTitle => 'AI jest teraz wyłączone';

  @override
  String get chatAiOffBody =>
      'Zapisałem Twój tekst jako notatkę. Gdy AI będzie włączone, zamienię ją na zapis i poproszę o zatwierdzenie.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Oczekujące notatki: $_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'AI jest włączone. Czy zamienić Twoje oczekujące notatki ($_temp0) na zapisy?';
  }

  @override
  String get chatProcessNow => 'Przetwórz teraz';

  @override
  String get chatAdd => 'Dodaj';

  @override
  String get chatPhoto => 'Zdjęcie';

  @override
  String get chatReceipt => 'Paragon';

  @override
  String get chatGallery => 'Galeria';

  @override
  String get chatPhotoReceived =>
      'Mam Twoje zdjęcie. Odczytywanie zapisów ze zdjęć nie jest jeszcze podłączone; napisz, co przedstawia, a zapiszę to.';

  @override
  String get chatPhotoLost =>
      'Nie udało się zachować zdjęcia wybranego przed zamknięciem aplikacji. Wybierz je ponownie, jeśli nadal go potrzebujesz.';

  @override
  String get chatTemporaryStart => 'Rozpocznij czat tymczasowy';

  @override
  String get chatTemporaryEnd => 'Zakończ czat tymczasowy';

  @override
  String get chatTemporaryBanner =>
      'Czat tymczasowy: gdy go opuścisz, nic z niego nie zostanie na tym telefonie. To, co zapiszesz samodzielnie, zostaje, bez tych słów.';

  @override
  String get chatTemporaryToPhone =>
      'Twoje słowa nie trafiają do nikogo: są czytane tylko na tym telefonie.';

  @override
  String get chatTemporaryToAi =>
      'Twoje słowa trafiają do AI online tylko za Twoją zgodą, udzielaną osobno dla każdej wiadomości. Serwer LifeOS nie przechowuje tekstu ani jego odcisku; na potrzeby dziennego limitu przechowuje z każdego zapytania tylko konto, identyfikator, sesję logowania, czas, rodzaj, plan, cennik, długość w tokenach, koszt i to, czy się zakończyło.';

  @override
  String get chatTemporaryNotKept =>
      'Nie zachowano: czat tymczasowy nie przechowuje niczego na później. Powiedz to ponownie w zwykłym czacie, jeśli chcesz to zapisać.';

  @override
  String get chatVoiceStart => 'Dyktuj';

  @override
  String get chatVoiceStop => 'Przestań słuchać';

  @override
  String get chatSend => 'Wyślij';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Znalazłem zapisy: $_temp0. Zapiszę je po Twoim zatwierdzeniu:';
  }

  @override
  String get chatApprove => 'Zatwierdź';

  @override
  String get chatFix => 'Popraw';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'Zapisano zapisy: $_temp0.';
  }

  @override
  String get chatNothingApplied =>
      'Nic nie udało się zapisać. Tekst został zachowany; możesz spróbować ponownie.';

  @override
  String get chatFixHint => 'Popraw wiadomość i wyślij ją ponownie.';

  @override
  String get chatFixKeptPending =>
      'W polu jest tekst; Twoja oczekująca notatka została zachowana.';

  @override
  String get chatDeleteNote => 'Usuń notatkę';

  @override
  String get chatNoRecords =>
      'Nie udało mi się zamienić tego na zapis. Czy możesz dodać nieco więcej szczegółów?';

  @override
  String get chatThinking => 'Myślę…';

  @override
  String get chatUnknownRow => 'Nie zrozumiano';

  @override
  String get chatSaveFailed =>
      'Nie udało mi się zapisać notatki. Tekst został zachowany; spróbuj ponownie.';

  @override
  String get chatTwinSkipped =>
      'Podobny zapis już istnieje; nie dodano ponownie.';

  @override
  String get chatFailedBeforeWrite =>
      'Nie udało się przetworzyć. Nic nie zapisano.';

  @override
  String get chatKindWater => 'woda';

  @override
  String get chatKindSleep => 'sen';

  @override
  String get chatKindExpense => 'wydatek';

  @override
  String get chatKindIncome => 'przychód';

  @override
  String get chatKindMood => 'nastrój';

  @override
  String get chatKindRecord => 'zapis';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '120 zł zakupy';

  @override
  String get chatExampleIncome => '3000 zł salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Do zapisania potrzebuję dokładnej ilości ($names). Nic nie zapisałem; czy możesz napisać to ponownie z ilością? Przykład: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Twój tekst: „$raw”';
  }

  @override
  String get chatHedgeNote =>
      'Sformułowanie wydaje się niepewne (przeczenie, czas przeszły lub przyszły?). Sprawdź oryginalny tekst i zatwierdź tylko, jeśli jest poprawny.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (nie podano jednostki; zapisano jako $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Wynik badania: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: nie podano wartości';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: liczba jest niejasna (separator dziesiętny?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: jednostka to nie $unit; nie przeliczam jednostek';
  }

  @override
  String chatAskLab(String parts) {
    return 'Zapis wyniku badania wymaga jasnej wartości i jednostki. Nic nie zapisano. $parts. Przykład: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'rano';

  @override
  String get chatTimingNoon => 'w południe';

  @override
  String get chatTimingEvening => 'wieczorem';

  @override
  String get chatMedKindSupplement => 'Suplement';

  @override
  String get chatMedKindMedication => 'Lek';

  @override
  String get chatFreqWeekly => 'co tydzień';

  @override
  String get chatFreqDaily => 'codziennie';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'Plan ($kind): $name · $dose · $freq$timing · start: dziś';
  }

  @override
  String chatMedExists(String name) {
    return '$name jest już w Twoim planie; nie dodano ponownie.';
  }

  @override
  String get chatHabitFreqDaily => 'codziennie';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      one: '$n',
    );
    return 'dni w tygodniu: $_temp0';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Nowy nawyk: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'Nawyk $name już istnieje; nie dodano ponownie.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Nawyk wykonany: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name jest już dziś zaznaczony; nic nie zapisałem.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Nowy cel: $title · wartość docelowa: $target · obszar: życie';
  }

  @override
  String chatGoalExists(String title) {
    return 'Cel $title jest już w planie; nie dodano ponownie.';
  }

  @override
  String get chatGoalNoPlan =>
      'Brak aktywnego planu kwartalnego; najpierw utwórz plan (np. create 2026 Q4 plan). Nic nie zapisałem.';

  @override
  String get chatGoalPlanFull =>
      'Aktywny plan ma już 4 cele; nie dodałem kolejnego.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Plan kwartalny: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'sty–mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'kwi–cze $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'lip–wrz $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'paź–gru $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'Plan na $title (lub nakładający się) już istnieje; nie dodano ponownie.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Dziennik wdzięczności (dziś, wiersz $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Dzisiejszy dziennik wdzięczności ma już 3 wiersze; nie nadpisałem.';

  @override
  String get chatGratitudeExists =>
      'Ten wiersz jest już w dzisiejszym dzienniku wdzięczności; nie dodano ponownie.';

  @override
  String chatMixedLife(String parts) {
    return 'W jednej wiadomości jest więcej niż jeden wpis; żadnego nie zapisałem. Wyślij je osobno: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: nie podano dawki';
  }

  @override
  String get chatAskMedNoName => 'nie podano nazwy';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: nie podano częstotliwości (codziennie / co tydzień)';
  }

  @override
  String get chatAskHabitNoName => 'nie podano nazwy nawyku';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: ile dni w tygodniu (1–7)?';
  }

  @override
  String get chatAskHabitNotFound => 'nie znalazłem nawyku o tej nazwie';

  @override
  String get chatAskGoalNoName => 'nie podano nazwy celu';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: wartość docelowa nie jest podana jako jedna liczba (np. 12 książek)';
  }

  @override
  String get chatAskPlanNoQuarter => 'który kwartał? (np. create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'nie podano tekstu wdzięczności (np. gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'Brakuje niektórych danych. Nic nie zapisano. $parts. Przykład: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: pomyśl o ostatnim miesiącu. Zadam 10 pytań; na każde odpowiedz liczbą 0–4 lub słowami ($scale). Napisz \"cancel\", aby przerwać. To nie jest diagnoza ani interpretacja medyczna.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Pytanie $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Nie potrafiłem odczytać tego jako odpowiedzi; nic nie zapisano. Napisz liczbę 0–4 lub jedną z opcji. Zadaję to samo pytanie jeszcze raz.';

  @override
  String get chatPssCancelled => 'PSS-10 anulowano. Nic nie zapisano.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 ukończono. Suma: $total/40. Zapiszę po Twoim zatwierdzeniu:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Pozycja $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Suma: $total/40 (pozycje 4, 5, 7 i 8 są punktowane odwrotnie)';
  }

  @override
  String get chatEditKindMed => 'plan leku/suplementu';

  @override
  String get chatEditKindHabit => 'nawyk';

  @override
  String get chatEditKindGoal => 'cel';

  @override
  String get chatEditKindGratitude => 'wiersz wdzięczności';

  @override
  String get chatEditKindWater => 'zapis wody';

  @override
  String get chatEditKindSleep => 'zapis snu';

  @override
  String get chatEditKindExpense => 'zapis wydatku';

  @override
  String get chatEditKindIncome => 'zapis przychodu';

  @override
  String get chatEditKindMood => 'zapis nastroju';

  @override
  String get chatEditKindLab => 'zapis wyniku badania';

  @override
  String get chatEditKindPlan => 'plan kwartalny';

  @override
  String get chatEditAnyKind => 'edytowalny zapis';

  @override
  String get chatEditBulk =>
      'Nie usuwam zbiorczo. Wskaż jeden zapis (np. “delete the last medication”) lub usuń wszystkie dane w Ustawieniach. Niczego nie usunąłem.';

  @override
  String get chatEditLastUntracked =>
      'Ostatni zapis, który dodałem, jest rodzaju, którego nie mogę usunąć z czatu (woda, sen, wydatki, nastrój, badania…); niczego innego nie usunąłem. Usuń go na jego ekranie. Niczego nie zmieniłem.';

  @override
  String get chatEditMulti =>
      'W wiadomości jest więcej niż jeden rodzaj; o który chodzi? Podaj jeden rodzaj. Niczego nie zmieniłem.';

  @override
  String get chatEditNeedKind =>
      'Co mam poprawić? Podaj rodzaj (np. “make the goal 12”, “make the dose 10 mg”). Niczego nie zmieniłem.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Nie mogę usunąć z czatu: $kind. Jest zapisywany w kilku miejscach i nie da się go bezpiecznie cofnąć. Usuń go na jego ekranie. Niczego nie zmieniłem.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Nie mogę poprawić z czatu: $kind. Jest zapisywany w kilku miejscach i nie da się go bezpiecznie cofnąć. Popraw go na jego ekranie. Niczego nie zmieniłem.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Nie znalazłem w tej sesji nic, co zapisałem z czatu ($kind). Niczego nie zmieniłem.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Jest więcej niż jeden zapis; który usunąć? Odpowiedz numerem lub nazwą (albo “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Jest więcej niż jeden zapis; który poprawić? Odpowiedz numerem lub nazwą (albo “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Nie zrozumiałem wyboru; niczego nie zmieniłem. Powiedz jeszcze raz, jeśli chcesz.';

  @override
  String get chatEditCancelled => 'Dobrze, anulowano; niczego nie zmieniłem.';

  @override
  String get chatEditChanged =>
      'Ten zapis już nie istnieje lub został zmieniony; nie ruszałem go.';

  @override
  String get chatEditHabitHasLogs =>
      'Ten nawyk ma zaznaczone dni; usunięcie skasuje je bezpowrotnie. Usuń go na ekranie Nawyków. Nie ruszałem go.';

  @override
  String get chatEditGoalProgress =>
      'Ten cel ma postęp; usunięcie go skasuje. Usuń cel na ekranie Celów. Nie ruszałem go.';

  @override
  String get chatEditNeedDose =>
      'Napisz nową dawkę z jednostką (np. “make the dose 10 mg”). Niczego nie zmieniłem.';

  @override
  String get chatEditNeedNumber =>
      'Napisz nową wartość jako jedną liczbę (np. “make the goal 12”). Niczego nie zmieniłem.';

  @override
  String get chatEditDeleteTitle =>
      'Czy potwierdzasz usunięcie tego zapisu? Nie można tego cofnąć:';

  @override
  String get chatEditFixTitle => 'Czy potwierdzasz tę zmianę?';

  @override
  String get chatConfirmDelete => 'Usuń';

  @override
  String get chatConfirmFix => 'Zmień';

  @override
  String get chatCancelEdit => 'Anuluj';

  @override
  String get chatDeletedOk => 'Usunięto.';

  @override
  String get chatFixedOk => 'Zmieniono.';

  @override
  String get chatEditNotDone =>
      'Nic się nie zmieniło: zapis już nie istnieje lub został zmieniony.';

  @override
  String chatDelRow(String item) {
    return 'Do usunięcia: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Dane o zdrowiu: zostaną trwale usunięte z Twojego planu leków. To nie jest porada medyczna; przed odstawieniem leku porozmawiaj z lekarzem.';

  @override
  String get chatDelTracesRow =>
      'Wszystko, co z niego wynika (sumy dnia, powiązane wpisy), zostanie usunięte razem. Nie można tego cofnąć.';

  @override
  String get chatEditBlocked =>
      'Niczego nie usunąłem: przy tym samym wpisie jest Twoja własna notatka lub czynniki. Usuń go na jego ekranie.';

  @override
  String get chatEraseUnfinished =>
      'Usuwanie rozpoczęło się, ale nie zostało ukończone. Reszta będzie kontynuowana przy następnym otwarciu aplikacji.';

  @override
  String get chatEraseNotStarted =>
      'Nie udało się rozpocząć usuwania, nic nie zostało usunięte. Możesz spróbować ponownie.';

  @override
  String get chatEraseGone =>
      'Tego wpisu już nie ma albo został później zmieniony.';

  @override
  String chatFixRow(String item, String to) {
    return 'Zmieni się: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / serial';

  @override
  String get chatLifestyleCatRead => 'Książka';

  @override
  String get chatLifestyleCatPlay => 'Gra';

  @override
  String get chatLifestyleCatHobby => 'Hobby';

  @override
  String get chatLifestyleStatusDone => 'zakończone';

  @override
  String get chatLifestyleStatusProgress => 'w toku';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Lista stylu życia: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '„$title” jest już na Twojej liście stylu życia; nie dodałem ponownie.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Nie zrozumiałem tytułu, więc nic nie zapisałem. Przykład: I watched Severance · I started reading Dune · hobby: chess';

  @override
  String get chatEditKindLifestyle => 'wpis stylu życia';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Nie mogę edytować wpisu stylu życia z czatu. Usuń go i dodaj ponownie z właściwymi danymi. Niczego nie zmieniłem.';

  @override
  String get backupFileUnusable =>
      'Nie udało się użyć tego pliku kopii zapasowej. Sprawdź plik i spróbuj ponownie.';

  @override
  String get fullExportRowTitle => 'Pobierz wszystkie moje dane (czytelne)';

  @override
  String get fullExportIntro =>
      'Otrzymaj jeden plik ZIP ze wszystkimi swoimi danymi w prostych, czytelnych plikach. Służy do przeczytania danych i zabrania ich w inne miejsce; nie można go przywrócić w aplikacji.';

  @override
  String get fullExportWarning =>
      'Ten plik nie jest zaszyfrowany. Zawiera Twoje dane zdrowotne i finansowe. Uważaj, gdzie go zapisujesz i komu go wysyłasz.';

  @override
  String get fullExportButton => 'Utwórz i udostępnij plik';

  @override
  String get fullExportWorking => 'Przygotowywanie pliku…';

  @override
  String get fullExportError =>
      'Nie udało się utworzyć pliku. Nic nie zostało zmienione. Spróbuj ponownie.';

  @override
  String get fullExportReadme =>
      'LifeOS - czytelny eksport wszystkich Twoich danych\n=================================================\nTen ZIP to zwykła, NIEZASZYFROWANA kopia Twoich danych, przygotowana do przeczytania i zabrania w inne miejsce. Zawiera informacje zdrowotne i finansowe: przechowuj go ostrożnie.\n- manifest.json wymienia każdy plik, liczbę jego wierszy oraz to, co pominięto, i dlaczego.\n- db/<tabela>.json: jedna tablica JSON na każdą tabelę bazy danych.\n- boxes/<skrzynka>.json: jedna tablica JSON z parami klucza i wartości na każdą skrzynkę danych aplikacji.\n- Sekrety, klucze, pamięci podręczne i rekordy systemowe NIE są uwzględnione (zobacz manifest).\n- Tego pliku nie można przywrócić w aplikacji. Użyj do tego zaszyfrowanego pliku przenoszenia.\n';

  @override
  String get consentTitle => 'Uprawnienia';

  @override
  String get consentRequiredBadge => 'Potrzebne do tego żądania';

  @override
  String get consentAiTitle => 'Wysyłanie do AI';

  @override
  String get consentAiBody =>
      'Tekst, który piszesz, jest wysyłany przez serwer LifeOS do dostawcy AI, aby Ci odpowiedzieć lub zamienić go na wpisy. Może zawierać wpisane przez Ciebie dane o zdrowiu lub inne wrażliwe informacje i jest przetwarzany w Stanach Zjednoczonych. Po wysłaniu nie można go cofnąć.';

  @override
  String get consentAiGrant => 'Zezwól na wysyłanie do AI';

  @override
  String get consentAiWithdraw => 'Cofnij zgodę na AI';

  @override
  String get consentAiReconsent => 'Potwierdź ponownie zgodę na AI';

  @override
  String get consentHealthTitle => 'Dane o zdrowiu';

  @override
  String get consentHealthBody =>
      'Zezwalasz na przetwarzanie w aplikacji danych z Twojej platformy zdrowotnej.';

  @override
  String get consentHealthGrant => 'Zezwól na dane o zdrowiu';

  @override
  String get consentHealthWithdraw => 'Cofnij zgodę na dane o zdrowiu';

  @override
  String get consentHealthReconsent =>
      'Potwierdź ponownie zgodę na dane o zdrowiu';

  @override
  String get consentCrashTitle => 'Raporty o awariach';

  @override
  String get consentCrashBody =>
      'Gdy aplikacja ulegnie awarii, wysyłany jest raport techniczny bez treści osobistych.';

  @override
  String get consentCrashGrant => 'Zezwól na raporty o awariach';

  @override
  String get consentCrashWithdraw => 'Cofnij zgodę na raporty o awariach';

  @override
  String get consentCrashReconsent =>
      'Potwierdź ponownie zgodę na raporty o awariach';

  @override
  String get consentExternalTitle => 'Zewnętrzny dostęp AI';

  @override
  String get consentExternalBody =>
      'Zezwalasz zewnętrznemu narzędziu AI na dostęp do wybranych przez Ciebie podsumowań.';

  @override
  String get consentExternalGrant => 'Zezwól na dostęp zewnętrzny';

  @override
  String get consentExternalWithdraw => 'Cofnij zgodę na dostęp zewnętrzny';

  @override
  String get consentExternalReconsent =>
      'Potwierdź ponownie zgodę na dostęp zewnętrzny';

  @override
  String get consentUsageTitle => 'Liczenie pierwszego miesiąca';

  @override
  String get consentUsageBody =>
      'Pomaga nam sprawdzić, czy LifeOS przydaje się w pierwszym miesiącu. Na nasz serwer trafiają tylko cztery znaczniki: Twój pierwszy zapisany wpis i to, czy otwierasz aplikację ponownie następnego dnia, w dniach od 7 do 13 i w dniach od 30 do 36, każdy z tygodniem Twojego początku i dniem, w którym do nas dotarł. Są powiązane z Twoim kontem i przechowywane najwyżej 90 dni. Liczymy Cię tylko wtedy, gdy zezwolisz na to najpóźniej w dniu pierwszego wpisu. Bez treści, bez kwot, bez danych o zdrowiu. Gdy to wyłączysz, wysłane znaczniki zostaną usunięte, gdy aplikacja następnym razem połączy się z naszym serwerem, a Ty będziesz na swoim koncie, i to konto nie będzie już liczone. Aplikacja działa tak samo w obu przypadkach.';

  @override
  String get consentUsageGrant => 'Zezwól na liczenie';

  @override
  String get consentUsageWithdraw => 'Zatrzymaj liczenie';

  @override
  String get consentUsageReconsent => 'Potwierdź liczenie ponownie';

  @override
  String get consentNotNow => 'Nie teraz';

  @override
  String get consentStatusNotAsked => 'Wyłączone';

  @override
  String get consentStatusGranted => 'Włączone';

  @override
  String get consentStatusWithdrawn => 'Cofnięte';

  @override
  String get consentStatusNeedsReconsent =>
      'Tekst się zmienił, potwierdź ponownie';

  @override
  String get consentStatusOtherAccount => 'Wyłączone dla tego konta';

  @override
  String get consentScopeFinance => 'Teksty o finansach';

  @override
  String get consentScopeRelationships => 'Notatki o relacjach';

  @override
  String get consentAiTasksTitle => 'Funkcje AI';

  @override
  String get consentTaskAsk => 'Czat';

  @override
  String get consentTaskJournalExtract => 'Wpisy z dziennika';

  @override
  String get consentTaskMetricsExtract => 'Wpisy z pomiarów';

  @override
  String get consentTaskOpen => 'Włączone';

  @override
  String get consentTaskClosed => 'Wyłączone';

  @override
  String get consentExtractionNeedsBoth =>
      'Ta funkcja wymaga zgody na zdrowie i na finanse jednocześnie; jeśli brakuje jednej, pozostaje wyłączona.';

  @override
  String get consentGrantFinance => 'Zezwól na teksty o finansach';

  @override
  String get consentGrantRelationships => 'Zezwól na notatki o relacjach';

  @override
  String get consentOutcomeSignedOut =>
      'Najpierw zaloguj się, aby użyć tej zgody.';

  @override
  String get consentOutcomeStorageFailed =>
      'Nie udało się zapisać decyzji; zgoda nie została włączona.';

  @override
  String get consentOutcomeServerPending =>
      'Zapisano, ale nie dotarło do serwera; ponowna próba nastąpi po ponownym otwarciu aplikacji, ponownym zalogowaniu lub otwarciu tego ekranu.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'Zgoda została wyłączona, ale zapisu nie udało się zachować; sprawdź ponownie po ponownym otwarciu aplikacji.';

  @override
  String get privacyConsentCardTitle => 'Uprawnienia';

  @override
  String get privacyConsentCardBody =>
      'Zobacz i zmień, co LifeOS może robić z AI, danymi o zdrowiu, raportami o awariach i dostępem zewnętrznym. Każda zgoda jest osobna i pozostaje wyłączona, dopóki jej nie włączysz.';

  @override
  String get privacyConsentCardButton => 'Zarządzaj uprawnieniami';

  @override
  String get appFailureNetworkWhat =>
      'Jesteś offline, więc nie udało się połączyć z internetem.';

  @override
  String get appFailureNetworkSafe =>
      'Twoje dane są bezpieczne na tym urządzeniu.';

  @override
  String get appFailureNetworkAction =>
      'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get appFailureSessionWhat => 'Twoja sesja wygasła.';

  @override
  String get appFailureSessionSafe =>
      'Nic, co tu zapisano, nie zostało utracone.';

  @override
  String get appFailureSessionAction =>
      'Zaloguj się ponownie, aby kontynuować.';

  @override
  String get appFailureRateLimitedWhat => 'Zbyt wiele żądań w krótkim czasie.';

  @override
  String get appFailureRateLimitedSafe =>
      'Twoje dane są bezpieczne na tym urządzeniu.';

  @override
  String get appFailureRateLimitedAction =>
      'Poczekaj chwilę i spróbuj ponownie.';

  @override
  String get appFailureConflictWhat =>
      'To zmieniło się w innym miejscu w tym samym czasie.';

  @override
  String get appFailureConflictSafe =>
      'Obie wersje się zderzyły; wersja na tym urządzeniu nadal tu jest.';

  @override
  String get appFailureConflictAction =>
      'Odśwież, aby zobaczyć najnowszą wersję, i w razie potrzeby powtórz zmianę.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'Nie udało się potwierdzić, czy operacja się powiodła.';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'Twój wpis nadal jest na tym urządzeniu.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Sprawdź listę, zanim zrobisz to ponownie; może być już zapisane.';

  @override
  String get appFailureStorageWhat =>
      'To urządzenie nie mogło odczytać ani zapisać chronionej pamięci.';

  @override
  String get appFailureStorageSafe => 'Niczego nie usunęliśmy.';

  @override
  String get appFailureStorageAction =>
      'Zwolnij miejsce lub uruchom aplikację ponownie i spróbuj jeszcze raz.';

  @override
  String get appFailureValidationWhat => 'Niektóre dane są nieprawidłowe.';

  @override
  String get appFailureValidationSafe =>
      'Nic jeszcze nie zapisano i nic nie zginęło.';

  @override
  String get appFailureValidationAction => 'Popraw dane i spróbuj ponownie.';

  @override
  String get appFailureUnknownWhat => 'Wystąpił nieoczekiwany problem.';

  @override
  String get appFailureUnknownSafe =>
      'Nic nie zostało usunięte; ostatnia zmiana mogła nie zostać zapisana.';

  @override
  String get appFailureUnknownAction =>
      'Uruchom aplikację ponownie. Jeśli problem wraca, skontaktuj się z pomocą.';

  @override
  String get consentCardTitle => 'Potrzebna zgoda';

  @override
  String consentCardBody(String classes) {
    return 'To żądanie zawiera dane z tych obszarów: $classes. Aby je wysłać, najpierw musisz wyrazić zgodę.';
  }

  @override
  String get consentCardOpen => 'Otwórz uprawnienia';

  @override
  String get consentCardClassNormal => 'ogólne';

  @override
  String get consentCardClassHealth => 'zdrowie';

  @override
  String get consentCardClassFinance => 'finanse';

  @override
  String get consentCardClassRelationships => 'relacje';

  @override
  String get settingsGroupAccount => 'Konto';

  @override
  String get settingsGroupMyData => 'Moje dane';

  @override
  String get settingsGroupPrivacyConsent => 'Prywatność i zgoda';

  @override
  String get settingsGroupAppearanceLanguage => 'Wygląd i język';

  @override
  String get settingsGroupSubscription => 'Subskrypcja';

  @override
  String get nehirTabToday => 'Dziś';

  @override
  String get nehirTabDiscover => 'Odkrywaj';

  @override
  String get nehirTabInsights => 'Spostrzeżenia';

  @override
  String get nehirTabMe => 'Ja';

  @override
  String get nehirZoomLabel => 'Widok';

  @override
  String get nehirZoomDay => 'Dzień';

  @override
  String get nehirZoomWeek => 'Tydzień';

  @override
  String get nehirZoomMonth => 'Miesiąc';

  @override
  String get nehirTodayButton => 'Dziś';

  @override
  String get nehirGoToDate => 'Przejdź do daty';

  @override
  String get nehirPastInfo =>
      'Dzień minął: tylko podgląd. Ukończ/Pomiń jest dostępne tylko na dziś.';

  @override
  String get nehirFutureInfo =>
      'Dzień przyszły: tylko podgląd. Ukończ/Pomiń jest dostępne tylko na dziś.';

  @override
  String get nehirStatusPlanned => 'Zaplanowane';

  @override
  String get nehirStatusDetected => 'Wykryte · czeka na potwierdzenie';

  @override
  String get nehirStatusConfirmed => 'Potwierdzone';

  @override
  String get nehirStatusDone => 'Zrobione';

  @override
  String get nehirStatusDevice => 'Z urządzenia';

  @override
  String get nehirStatusSkipped => 'Pominięte';

  @override
  String get nehirStatusPrefix => 'Stan';

  @override
  String get nehirComplete => 'Ukończ';

  @override
  String get nehirSkip => 'Pomiń';

  @override
  String get nehirGroupUntimed => 'O dowolnej porze';

  @override
  String get nehirEmptyDay => 'Brak wpisów z tego dnia';

  @override
  String get nehirEmptyDayHint =>
      'Pojawi się tutaj, gdy dodasz rutynę lub potwierdzisz wpis.';

  @override
  String get nehirEmptyWeek => 'Brak wpisów w tym tygodniu';

  @override
  String get nehirLoadError => 'Nie udało się odczytać wpisów';

  @override
  String get nehirSourceManual => 'Wpisane przez Ciebie';

  @override
  String get nehirSourceImport => 'Zaimportowane';

  @override
  String get nehirSourceHealth => 'Dane zdrowotne';

  @override
  String get nehirSourceCalendar => 'Kalendarz';

  @override
  String get nehirSourcePhoto => 'Zdjęcie';

  @override
  String get nehirSourceAi => 'Odczytane z tekstu';

  @override
  String get nehirSourcePrefix => 'Źródło';

  @override
  String get nehirRoutineSource => 'Rutyna';

  @override
  String get nehirAreasTitle => 'Obszary';

  @override
  String get nehirAreaFinance => 'Finanse';

  @override
  String get nehirAreaHealth => 'Zdrowie';

  @override
  String get nehirAreaEducation => 'Nauka i praca';

  @override
  String get nehirAreaLife => 'Życie';

  @override
  String get nehirAreaAssets => 'Majątek';

  @override
  String get nehirKindExpense => 'Wydatek';

  @override
  String get nehirKindIncome => 'Przychód';

  @override
  String get nehirKindWater => 'Woda';

  @override
  String get nehirKindSleep => 'Sen';

  @override
  String get nehirKindCaffeine => 'Kofeina';

  @override
  String get nehirKindWorkout => 'Trening';

  @override
  String get nehirKindSteps => 'Kroki';

  @override
  String get nehirKindMood => 'Nastrój';

  @override
  String get nehirKindBill => 'Rachunek';

  @override
  String get nehirKindAppointment => 'Wizyta';

  @override
  String get nehirKindWarranty => 'Gwarancja';

  @override
  String get nehirKindReceipt => 'Paragon';

  @override
  String get nehirKindUnknown => 'Nierozpoznane';

  @override
  String get nehirInputHint => 'Opowiedz lub zapytaj…';

  @override
  String get nehirSend => 'Wyślij';

  @override
  String get nehirNotUnderstood =>
      'Nie zrozumiałem. Napisz wpis (np. \"450 TL at the market today\") albo pytanie (np. \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'Nie mogę na to odpowiedzieć na podstawie Twoich lokalnych wpisów. Możesz pytać tylko o potwierdzone rachunki, wizyty i gwarancje.';

  @override
  String get nehirClose => 'Zamknij';

  @override
  String get nehirAnswerSources => 'Wpisy źródłowe';

  @override
  String get nehirAskedLabel => 'Twoje pytanie';

  @override
  String get nehirNoWriteNote => 'Pytanie nie zostało zapisane.';

  @override
  String nehirPendingTitle(int n) {
    return 'Czeka na potwierdzenie: $n';
  }

  @override
  String get nehirPendingNote =>
      'Szkice nie są wpisami: dopóki ich nie potwierdzisz, nie trafiają do żadnego podsumowania. Zostają po zamknięciu aplikacji.';

  @override
  String get nehirUnderstood => 'Co zrozumiałem';

  @override
  String get nehirFieldKind => 'Rodzaj';

  @override
  String get nehirFieldAmount => 'Kwota';

  @override
  String get nehirFieldDate => 'Data';

  @override
  String get nehirDateMissing => 'Data? (nie wybrano)';

  @override
  String get nehirDateAskHint =>
      'Ten rodzaj wymaga daty; wybierz ją przez Popraw.';

  @override
  String get nehirDateIsSelectedDay => 'wybrany dzień';

  @override
  String get nehirTimeNote =>
      'Godzina nie jest zapisywana osobno; zostaje w surowym tekście.';

  @override
  String get nehirConfirm => 'Potwierdź';

  @override
  String get nehirFix => 'Popraw';

  @override
  String get nehirDiscard => 'Odrzuć';

  @override
  String get nehirCheckedLabel => 'Sprawdzone, jest dobrze';

  @override
  String get nehirLowConfidence => 'Niska pewność: sprawdź kwotę i datę.';

  @override
  String get nehirDetectedNotDone =>
      'Tylko wykryte; nie jest wpisem, dopóki nie potwierdzisz.';

  @override
  String get nehirTwinTitle => 'Podobny wpis już istnieje.';

  @override
  String get nehirTwinAdd => 'Dodaj mimo to';

  @override
  String get nehirSavedDuplicate =>
      'Ten wpis już istniał; nie zapisano go ponownie.';

  @override
  String get nehirRejectedWrite =>
      'Nie udało się zapisać (nieprawidłowa wartość). Nic nie zapisano.';

  @override
  String get nehirCurrencyMismatch =>
      'Waluta nie zgadza się z Twoim profilem; nic nie zapisano.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Nie rozpoznano waluty (obsługiwane: TRY, USD, EUR); wpis nie zostanie zapisany. Zmień tekst przez $button.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'W tekście jest $textCode, a w profilu $profileCode; bez zmiany jednostki wpis nie zostanie zapisany. Zmień kwotę lub tekst przez $button.';
  }

  @override
  String get nehirWriteError => 'Wystąpił błąd; wpis został cofnięty.';

  @override
  String get nehirSavedOk => 'Zapisano.';

  @override
  String get nehirFutureMeasureNote =>
      'W dniu przyszłym nie ma wpisów, tylko plany: rzeczywisty wydatek lub pomiar nie zapisuje się na dzień przyszły. Wybierz dziś albo dzień z przeszłości.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'Zostanie zapisane na dzień: $target.';
  }

  @override
  String get nehirFixTitle => 'Popraw wpis';

  @override
  String get nehirAmountField => 'Kwota / wartość';

  @override
  String get nehirPickDate => 'Wybierz datę';

  @override
  String get nehirSave => 'Zapisz';

  @override
  String get nehirInvalidAmount => 'Wpisz prawidłową liczbę.';

  @override
  String get nehirDetailTitle => 'Szczegóły wpisu';

  @override
  String get nehirDetailRaw => 'Surowy tekst';

  @override
  String get nehirDetailConfirmedAt => 'Potwierdzono';

  @override
  String get nehirDetailConfidence => 'Pewność';

  @override
  String get nehirDetailEdits => 'Historia poprawek';

  @override
  String get nehirDetailNoEdits => 'Brak poprawek';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '1 wpis',
      zero: 'brak wpisów',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Spróbuj ponownie za około $seconds sekundy.',
      many: 'Spróbuj ponownie za około $seconds sekund.',
      few: 'Spróbuj ponownie za około $seconds sekundy.',
      one: 'Spróbuj ponownie za około 1 sekundę.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Spróbuj ponownie za około $minutes minuty.',
      many: 'Spróbuj ponownie za około $minutes minut.',
      few: 'Spróbuj ponownie za około $minutes minuty.',
      one: 'Spróbuj ponownie za około 1 minutę.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Pytanie';

  @override
  String smartQuestionShift(String metric) {
    return 'Dzisiejsze „$metric” wygląda inaczej niż zwykle. Na czacie można dodać notatkę.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'Dziś nie ma jeszcze wpisu dla „$metric”, a w większość dni jest. Na czacie można go dodać.';
  }

  @override
  String get smartQuestionAnswer => 'Otwórz czat';

  @override
  String get smartQuestionDismiss => 'Nie teraz';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric dzisiaj';
  }

  @override
  String get guestMemoryTitle =>
      'Przenieść pamięć z obszaru gościa na Twoje konto?';

  @override
  String get guestMemoryWhat =>
      'Gdy używano tego telefonu bez logowania, LifeOS utworzył pamięć w obszarze gościa: notatki z Twoich wpisów, powiązania między nimi oraz informacje i spostrzeżenia o Tobie.';

  @override
  String guestMemoryCount(int count) {
    return 'Elementy, które można przenieść: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Elementy, które zostają w obszarze gościa, bo Twoje konto ma już własny wpis o tym samym lub jego pamięć jest pełna: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Dokąd: to konto';

  @override
  String guestMemoryToAccount(String account) {
    return 'Dokąd: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Po przeniesieniu będą należeć tylko do tego konta i znikną z obszaru gościa. Tego nie można cofnąć.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Jeśli zostawisz je osobno, nic się nie zmieni. Możesz przenieść je później w Ustawieniach, w sekcji „$screen”.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Zapisy o pieniądzach w każdym przypadku zostają w obszarze gościa. Informacje o pieniądzach zawarte w pamięci są przenoszone razem z nią.';

  @override
  String get guestMemoryRecordsHere =>
      'Jeśli w obszarze gościa był profil, dziennik lub wpisy o zdrowiu, należą już do tego konta.';

  @override
  String get guestMemoryRecordsStay =>
      'Profil, dziennik i wpisy o zdrowiu z obszaru gościa zostają w obszarze gościa.';

  @override
  String get guestMemoryKeep => 'Zostaw osobno';

  @override
  String get guestMemoryMove => 'Przenieś na moje konto';

  @override
  String get guestMemoryMoved =>
      'Pamięć z obszaru gościa jest teraz na Twoim koncie.';

  @override
  String get guestMemoryUnfinished =>
      'Przenoszenie jeszcze się nie zakończyło. LifeOS dokończy je samodzielnie.';

  @override
  String get guestMemoryNotMoved =>
      'Nic nie zostało przeniesione. Możesz spróbować ponownie w Ustawieniach.';

  @override
  String get guestMemoryCardTitle => 'Pamięć w obszarze gościa';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price miesięcznie';
  }

  @override
  String get pw2TermsRenewal =>
      'Odnawia się automatycznie co miesiąc, dopóki nie anulujesz.';

  @override
  String get pw2TermsTrialEnd =>
      'Jeśli sklep oferuje Ci bezpłatny okres próbny, po zakończeniu zmienia się on w płatną subskrypcję miesięczną, chyba że anulujesz ją na czas: w App Store co najmniej 24 godziny przed końcem, w Google Play przed końcem.';

  @override
  String get pw2TermsCancel =>
      'Możesz anulować w dowolnej chwili w sekcji Subskrypcje w App Store lub Google Play. Usunięcie aplikacji nie anuluje subskrypcji.';

  @override
  String get pw2TermsImmediateStart =>
      'Kupując, żądasz natychmiastowego rozpoczęcia Premium. W przypadkach przewidzianych prawem skorzystanie z prawa odstąpienia od umowy może nie być potem możliwe. Twoje bezwzględnie obowiązujące prawa pozostają nienaruszone.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Do $count zapytań do AI dziennie.';
  }

  @override
  String get rk1Title => 'Kod odzyskiwania';

  @override
  String get rk1Why =>
      'Dzięki temu kodowi można otworzyć zsynchronizowane dane na nowym telefonie, nawet gdy starego już nie ma.';

  @override
  String get rk1Keep =>
      'Zapisz kod na papierze i przechowuj go poza telefonem. Możesz też użyć menedżera haseł, który da się otworzyć bez tego telefonu.';

  @override
  String get rk1Avoid =>
      'Nie rób zrzutu ekranu, nie trzymaj kodu w notatce na tym telefonie i nikomu go nie wysyłaj. Nikt z naszego zespołu nigdy Cię o niego nie poprosi.';

  @override
  String get rk1Lost =>
      'Jeśli zgubisz kod, ale Twoje dane nadal otwierają się na jednym z używanych telefonów, utwórz tam nowy kod. Jeśli takiego telefonu też nie ma, nikt nie otworzy Twoich zsynchronizowanych danych, nawet my.';

  @override
  String get rk1Seen =>
      'Ktoś mógł zobaczyć Twój stary kod. Nowy kod go zastępuje: tego, co zsynchronizujesz od teraz, stary kod nie otworzy. Przez co najmniej tydzień stary kod razem z logowaniem do konta nadal otwiera to, co zsynchronizowano przed dzisiejszym dniem, dlatego dbaj o bezpieczeństwo logowania. Twoje pozostałe telefony zostają wylogowane i przestają synchronizować, dopóki nie zostaną ponownie zatwierdzone. Danych, które ktoś już skopiował, nie da się odebrać.';

  @override
  String get rk1Confirm =>
      'Wpisz kod jeszcze raz, abyśmy mogli sprawdzić, czy został dobrze zapisany.';

  @override
  String get rk1Invalid =>
      'To nie wygląda na kod odzyskiwania. Sprawdź go i spróbuj ponownie.';

  @override
  String get rk1Newer =>
      'Ten kod utworzono w nowszej wersji LifeOS. Zaktualizuj aplikację na tym telefonie i spróbuj ponownie.';

  @override
  String get syncNeedsPairing =>
      'Twoje konto ma już zaszyfrowane dane. Aby otworzyć je na tym telefonie, zatwierdź ten telefon na telefonie, który już synchronizuje, albo wpisz kod odzyskiwania. Nic nie zostało zmienione ani wysłane.';

  @override
  String get syncRootConflict =>
      'Ten telefon ma inny klucz niż Twoje konto. Synchronizacja została zatrzymana, żeby nic nie zostało nadpisane. Twoje dane na tym telefonie zostają.';

  @override
  String get pairingCompareTitle => 'Dodać nowy telefon?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '„$device” prosi o dostęp do Twoich zsynchronizowanych danych. Zgódź się tylko wtedy, gdy tamten telefon pokazuje ten sam kod: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Ta prośba została już użyta. Zacznij od nowa na nowym telefonie.';

  @override
  String get pairingRefusedExpired =>
      'Ta prośba wygasła. Zacznij od nowa na nowym telefonie.';

  @override
  String get pairingRefusedChanged =>
      'Coś w tej prośbie się zmieniło, więc nic nie zostało udostępnione. Zacznij od nowa na nowym telefonie.';

  @override
  String get pairingRefusedForeign => 'Ta prośba należy do innego konta.';

  @override
  String get pairingRefusedRepeated =>
      'Ten telefon ma już dostęp do Twoich zsynchronizowanych danych.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Nic nie zostało udostępnione, bo kody nie zostały potwierdzone.';

  @override
  String get aiSourceFieldAmount => 'Kwota';

  @override
  String get aiSourceFieldCurrency => 'Waluta';

  @override
  String get aiSourceFieldUnit => 'Jednostka';

  @override
  String get aiSourceFieldType => 'Rodzaj';

  @override
  String get aiSourceFieldPerson => 'Osoba';

  @override
  String get aiSourceFieldDay => 'Dzień';

  @override
  String get aiSourceFieldTime => 'Godzina';

  @override
  String aiSourceNotInText(String field) {
    return '$field: nie ma w Twoim tekście';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Potwierdź $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Nie zostanie zapisane: ta część wydaje polecenia asystentowi';

  @override
  String get routePlanNotSaved =>
      'To brzmi jak plan, więc nic nie zapisano. Napisz to ponownie, gdy się wydarzy.';

  @override
  String get routeNegationNotSaved =>
      'Piszesz, że to się nie wydarzyło, więc nic nie zapisano.';

  @override
  String get routeChangeAsk =>
      'Aby zmienić wcześniejszy wpis, otwórz go i popraw lub usuń. Nic nowego nie zapisano.';

  @override
  String get routeQuestionOffline =>
      'Gdy AI jest wyłączone, nie mogę odpowiadać na pytania. Z pytania nic nie zapisano.';

  @override
  String get storyWorkoutCardio => 'Cardio';

  @override
  String get storyWorkoutStretch => 'Rozciąganie';

  @override
  String get storyWorkoutStrength => 'Siła';

  @override
  String get storyWorkoutOther => 'Inny trening';

  @override
  String get storyMealBreakfast => 'Śniadanie';

  @override
  String get storyMealLunch => 'Obiad';

  @override
  String get storyMealDinner => 'Kolacja';

  @override
  String get storyMealSnack => 'Przekąska';

  @override
  String get storyBodyWeight => 'Waga';

  @override
  String get storyBodyFat => 'Tkanka tłuszczowa';

  @override
  String get storyBodyWaist => 'Talia';

  @override
  String get storyBodyHips => 'Biodra';

  @override
  String get storyBodyChest => 'Klatka piersiowa';

  @override
  String get storyBodyNeck => 'Szyja';

  @override
  String get storyVitalsPulse => 'Tętno';

  @override
  String get storyVitalsRestingPulse => 'Tętno spoczynkowe';

  @override
  String get storyVitalsPressure => 'Ciśnienie krwi';

  @override
  String get srcStateNotConnected => 'Nie połączono';

  @override
  String get srcStateReading => 'Odczyt…';

  @override
  String get srcStateOk => 'Odczytano';

  @override
  String get srcStatePartial =>
      'Odczytano częściowo: niektóre typy są niedozwolone';

  @override
  String get srcStateRefused => 'Odmówiono dostępu';

  @override
  String get srcStateRevoked => 'Dostęp cofnięty';

  @override
  String get srcStateCancelled => 'Anulowano';

  @override
  String get srcStateError => 'Nie udało się odczytać';

  @override
  String get srcStatePaused => 'Wstrzymano';

  @override
  String get srcNeverRead => 'Jeszcze nie odczytano';

  @override
  String srcLastRead(String time) {
    return 'Ostatni odczyt: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Nowe $newCount · Zapisane wcześniej $known · Do sprawdzenia $conflicts · Nieodczytane $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Cofnięte przez Ciebie: $count';
  }

  @override
  String get srcReadNow => 'Odczytaj teraz';

  @override
  String get srcPause => 'Wstrzymaj';

  @override
  String get srcForget => 'Zapomnij';

  @override
  String get storyTrackerExists =>
      'Masz już pomiar o tej nazwie. Nic nowego nie zostanie dodane.';

  @override
  String get storyTrackerUnitDiffers =>
      'Twój pomiar o tej nazwie używa innej jednostki. Sprawdź jednostkę.';

  @override
  String get storyTrackerUnchecked =>
      'Nie udało się teraz odczytać Twoich pomiarów, więc tego nie można jeszcze dodać.';

  @override
  String get storyTrackerLimit =>
      'Osiągnięto liczbę aktywnych pomiarów. Zarchiwizuj jeden, aby dodać kolejny.';

  @override
  String storyBubbleExample(String text) {
    return 'Przykład, nic nie zostanie zapisane: $text';
  }

  @override
  String get storyBubbleClose => 'Zamknij sugestię';

  @override
  String get storyOriginTitle => 'Z Twoich słów';

  @override
  String get storyOriginSaid => 'Twoimi słowami';

  @override
  String get storyOriginFromSource => 'Z połączonego źródła';

  @override
  String get storyOriginInferred => 'Część wartości uzupełniła aplikacja';

  @override
  String get storyOriginComputed => 'Utworzone przez aplikację z innych wpisów';

  @override
  String get storyOriginUnconfirmed => 'Zapisane bez pytania';

  @override
  String get storyRoutineStateDone => 'Zrobione';

  @override
  String get storyRoutineStateSkipped => 'Pominięte';

  @override
  String get storyRoutineFreqDaily => 'Codziennie';

  @override
  String get storyRoutineFreqWeekdays => 'W dni robocze';

  @override
  String get storyRoutineFreqDays => 'W wybrane dni';

  @override
  String get storyRoutineMinutesRange =>
      'Minuty muszą być liczbą całkowitą od 1 do 1440.';

  @override
  String get storyRoutineTimeNotATime => 'To nie jest godzina.';

  @override
  String get storyRoutineDaysAsked => 'Które dni?';

  @override
  String get storyRoutineWhich =>
      'Która rutyna? Żadna z Twoich nie pasuje do tych słów.';

  @override
  String get stripSave => 'Zapisz';

  @override
  String get stripDrop => 'Odrzuć';

  @override
  String get stripFix => 'Popraw';

  @override
  String get stripUndo => 'Cofnij';

  @override
  String get stripSaveAgain => 'Zapisz ponownie';

  @override
  String get stripSaved => 'Zapisano';

  @override
  String get stripSavedWithoutAsking => 'Zapisano bez pytania';

  @override
  String get stripDropped => 'Odrzucono, nic nie zapisano';

  @override
  String get stripUndone => 'Cofnięto';

  @override
  String get stripRefused =>
      'Nie zapisano: te wartości pochodzą z poleceń, a nie z Twojej wypowiedzi.';

  @override
  String get stripFailed =>
      'Jeszcze nie zapisano. Spróbuj ponownie; nie da się zapisać dwa razy.';

  @override
  String get stripAsked => 'nie podano';

  @override
  String stripCheckField(String field) {
    return 'Sprawdź: $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Inne odczytanie ($n z $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Już zapisane: $summary';
  }

  @override
  String get stripKeepExisting => 'Zostaw zapisane';

  @override
  String get stripKeepBoth => 'Zostaw oba';

  @override
  String get stripReplace => 'Zastąp';

  @override
  String get stripCurrencyUnclear =>
      'Waluta jest niejasna, więc nic nie zapisano.';

  @override
  String stripFromSource(String source) {
    return 'Z: $source';
  }

  @override
  String get stripNoteDuplicate => 'Już raz zapisano; nic nowego nie zapisano.';

  @override
  String get stripNoteForeignOwner =>
      'Teraz otwarte jest inne konto; nic nie zmieniono.';

  @override
  String get stripNoteNoGate =>
      'Zapisywanie tutaj nie jest jeszcze gotowe na tym telefonie; nic nie zapisano.';

  @override
  String get stripNoteInterfered =>
      'Ten wpis zmienił się po zapisaniu; nic nie cofnięto.';

  @override
  String get stripNoteExpired => 'Za późno, by cofnąć to tutaj.';

  @override
  String get stripNoteRejected =>
      'Jedna wartość jest nieprawidłowa; nic nie zapisano.';

  @override
  String get stripNoteNotUnderstood =>
      'Nie zrozumiano; nic z tego nie zapisano.';

  @override
  String get stripKindExpense => 'Wydatek';

  @override
  String get stripKindMeasure => 'Pomiar';

  @override
  String get stripKindPerson => 'Osoba';

  @override
  String get stripFieldPersonName => 'Imię';

  @override
  String get stripFieldPersonCard => 'Która osoba?';

  @override
  String get stripPersonNew => 'Nowa osoba';

  @override
  String get stripFieldAmount => 'Kwota';

  @override
  String get stripFieldDay => 'Dzień';

  @override
  String get stripFieldTime => 'Godzina';

  @override
  String get stripFieldValue => 'Wartość';

  @override
  String get stripFieldNote => 'Notatka';

  @override
  String get stripCurrency => 'Waluta';

  @override
  String get stripInvalid => 'To nie jest prawidłowa wartość.';

  @override
  String get stripFixCancel => 'Anuluj';

  @override
  String get stripFixDone => 'Gotowe';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cofnięto: usunięto $n wpisu.',
      many: 'Cofnięto: usunięto $n wpisów.',
      few: 'Cofnięto: usunięto $n wpisy.',
      one: 'Cofnięto: usunięto $n wpis.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Wyślij ponownie';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Ta notatka może być już zapisana (aplikacja zamknęła się podczas zapisu): „$text”. Sprawdź ją, a potem wyślij ponownie lub usuń.';
  }

  @override
  String get stripKeepSeparately => 'Zachowaj osobno';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Reguła: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Zapisane transakcje z tymi słowami: $matching. Już w tej kategorii: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'W innej kategorii, bez zmian do przejrzenia: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Tylko nowe transakcje dostaną tę kategorię; zapisane się nie zmienią.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Jeszcze nie zapisano: najpierw zobacz podgląd tej reguły.';

  @override
  String get storyFinanceRuleConflict =>
      'Te słowa trafiają już do innej kategorii. Najpierw zostaw jedną regułę.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Podaj sklep albo słowo z notatki; reguła dla każdej transakcji nie powstanie.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Budżet: $category · $amount miesięcznie';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Zapisywany jest tylko limit; wydatki liczone są z Twoich transakcji.';

  @override
  String get storyBudgetMonthOnly =>
      'Budżety są miesięczne. Podaj kwotę na miesiąc; nic nie jest przeliczane za Ciebie.';

  @override
  String storyBudgetExists(String category) {
    return '$category ma już budżet. Zastąp go lub zachowaj; drugi nie zostanie utworzony.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Cel oszczędnościowy: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Zapisywany w celach finansowych, nie w celach życiowych.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Ten cel jest prowadzony w $currency. Zmiana w innej walucie nie jest wprowadzana, nic nie jest przeliczane.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name ma już cel oszczędnościowy. Zastąp go albo zachowaj; drugi nie zostanie utworzony.';
  }

  @override
  String get storyCategoryExists =>
      'Masz już kategorię o tej nazwie. Nic nowego nie zostanie dodane.';

  @override
  String get storyCategoryUnchecked =>
      'Nie udało się teraz odczytać Twoich kategorii, więc tej nie można jeszcze dodać.';

  @override
  String get storyCategoryLimit =>
      'Osiągnięto liczbę aktywnych kategorii. Zarchiwizuj jedną, aby dodać kolejną.';

  @override
  String get storyPlanCategoryNotFound =>
      'Nie masz kategorii o tej nazwie. Plan można dodać tylko do istniejącej kategorii.';

  @override
  String get storyPlanUnchecked =>
      'Nie udało się teraz odczytać Twoich kategorii i planów, więc tego planu nie można jeszcze dodać.';

  @override
  String get storyPlanExists =>
      'Masz już ten plan. Nic nowego nie zostanie dodane.';

  @override
  String get settingsDeleteNotDoneTitle => 'Usunięcie konta niepotwierdzone';

  @override
  String get settingsDeleteNotDoneBody =>
      'Usuwanie na naszym serwerze nie powiodło się lub nie zostało potwierdzone. Twoje zapisy na tym telefonie nie zostały usunięte; usunięto tylko klucze, które sam(a) wpisałeś(-aś) dla zewnętrznych usług danych, więc dodaj je ponownie, jeśli z nich korzystasz. Twoje konto i jego dane na naszym serwerze najprawdopodobniej też nadal istnieją, chyba że serwer usunął je całkowicie lub częściowo, zanim połączenie zostało zerwane lub dotarła jego odpowiedź. Spróbuj ponownie później. Jeśli nadal się nie uda, napisz do pomocy technicznej.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Nie udało się potwierdzić usunięcia. Twoje dane na tym telefonie zostają: nic nie zostanie usunięte, dopóki nasz serwer nie potwierdzi usunięcia, a aplikacja zapyta o to ponownie przy następnym uruchomieniu, o ile to konto nadal jest zalogowane. Spróbuj ponownie. Klucze, które sam(a) wpisałeś(-aś) dla zewnętrznych usług danych, mogły już zostać usunięte.';

  @override
  String get ageGateEraseGuestData => 'Usuń moje dane z tego telefonu';

  @override
  String get guestEraseDialogTitle => 'Usuń dane z tego telefonu';

  @override
  String get guestEraseDialogIntro =>
      'Korzystasz z aplikacji bez logowania. Jeśli masz konto, ono pozostanie. Aby je usunąć, najpierw się zaloguj. Twoje wpisy są tylko na tym telefonie. Jeśli je usuniesz:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Twoje wpisy w aplikacji na tym telefonie zostaną usunięte, a także wpisane przez Ciebie klucze do zewnętrznych usług danych.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Kopie zapasowe samej aplikacji na tym telefonie również mogą zostać usunięte.';

  @override
  String get guestEraseButton => 'Usuń';

  @override
  String get guestErasedSnack =>
      'Twoje wpisy na tym telefonie zostały usunięte.';

  @override
  String get guestEraseFailedSnack =>
      'Usuwanie nie zostało ukończone. Część danych mogła już zniknąć. Spróbuj ponownie.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Teraz zalogowane jest inne konto, więc usuwanie nie było kontynuowane.';

  @override
  String get settingsDeleteStoppedBody =>
      'Twoje konto zostało usunięte z naszego serwera. Usuwanie Twoich wpisów z tego telefonu nie zostało jednak ukończone; być może jednego z nich nie da się odczytać. Najpierw spróbuj ponownie. Jeśli znów się zatrzyma, możesz usunąć wszystko, co aplikacja ma na tym telefonie.';

  @override
  String get settingsEraseEverythingButton => 'Usuń wszystko z tego telefonu';

  @override
  String get settingsEraseEverythingIntro =>
      'Wszystko, co aplikacja przechowuje na tym telefonie, zostanie usunięte, a aplikacja zacznie od konfiguracji. Nic innego na telefonie nie zostanie naruszone.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Dotyczy to także obszaru gościa i wpisów innych kont używanych na tym telefonie, jeśli takie są. Wpisów, które są tylko na tym telefonie, nie da się przywrócić.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Subskrypcja: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Oczekiwane odnowienie, nie płatność: nic nie jest liczone jako wydatek.';

  @override
  String storySubscriptionExists(String name) {
    return '$name jest już zapisana. Zastąp kwotę i dzień albo ją zachowaj; druga nie zostanie utworzona.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Nie podano dnia obciążenia; pozostaje pusty, dopóki go nie podasz.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Inwestycja: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'To kwota podana przez Ciebie. LifeOS nie sprawdza żadnej ceny rynkowej.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Twój portfel jest prowadzony w $currency. Podaj kwotę w $currency; nic nie jest przeliczane.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name jest już w Twoim portfelu. Zastąp podane wcześniej dane albo je zachowaj; druga pozycja nie zostanie utworzona.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Nowa rzecz: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'Gwarancja: $name · do $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'Przypomnienie: $name · $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Która to z Twoich rzeczy? Nic nie zostanie zapisane, dopóki jej nie wybierzesz.';

  @override
  String get storyAssetNoThing =>
      'Żadna z Twoich rzeczy nie pasuje. Najpierw dodaj tę rzecz; nic nie zostało zapisane.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name ma już to przypomnienie. Zmień datę lub ją zachowaj; drugie nie zostanie utworzone.';
  }

  @override
  String get storyStudyTypeCourse => 'Kurs';

  @override
  String get storyStudyTypeBook => 'Książka';

  @override
  String get storyStudyNameTooLong =>
      'Ta nazwa jest za długa. Użyj najwyżej 80 znaków.';

  @override
  String get srcErrSignRule =>
      'Wybierz, jak ten wyciąg pokazuje wydatki: minusem czy plusem.';

  @override
  String get srcErrCurrency => 'Wybierz walutę tego wyciągu.';

  @override
  String get srcErrEncrypted =>
      'Ten plik jest chroniony hasłem. Nic nie zostało odczytane.';

  @override
  String get srcErrNotStatement =>
      'Tego pliku nie udało się odczytać jako wyciągu. Nic się nie zmieniło.';

  @override
  String get srcErrNoTextPdf =>
      'Ten PDF nie zawiera tekstu, wygląda na skan. Nic nie zostało odczytane.';

  @override
  String get srcErrTooLarge =>
      'Ten plik jest za duży. Nic nie zostało odczytane.';

  @override
  String get srcErrAccount => 'Wybierz konto, do którego należy ten wyciąg.';

  @override
  String get srcErrDateOrder =>
      'Wybierz, jak zapisane są daty tego wyciągu: najpierw dzień czy najpierw miesiąc.';

  @override
  String get storyTaskStateOpen => 'Do zrobienia';

  @override
  String get storyTaskStateDone => 'Zrobione';

  @override
  String get storyTaskDayPast =>
      'Ten dzień jest wcześniejszy niż dzień, w którym to napisano. Wybierz ten dzień lub późniejszy.';

  @override
  String get storyTaskDayWeek =>
      'Ten dzień nie należy do podanego tygodnia. Wybierz dzień z tego tygodnia.';

  @override
  String get storyTaskCloseOnly =>
      'Zostanie zapisane tylko wtedy, gdy kończy jedno z Twoich otwartych zadań.';

  @override
  String get recordsPdfButton => 'Utwórz czytelny PDF';

  @override
  String get recordsPdfHint =>
      'Albo pobierz wszystkie swoje wpisy jako jeden PDF do czytania lub druku: według rodzaju i dnia, za darmo i bez szyfrowania.';

  @override
  String get recordsPdfExportRow =>
      'Czytelny PDF wszystkich moich wpisów (za darmo)';

  @override
  String get recordsPdfTitle => 'Moje wpisy';

  @override
  String get recordsPdfFileIntro =>
      'Ten plik zawiera Twoje własne wpisy z LifeOS. Nie jest zaszyfrowany: przechowuj go w bezpiecznym miejscu.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Utworzono $date';
  }

  @override
  String get recordsPdfContents => 'Spis treści';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '$count wpis',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profil';

  @override
  String get recordsPdfGroupToday => 'Dni, notatki i podsumowania';

  @override
  String get recordsPdfGroupRoutines => 'Rutyny i nawyki';

  @override
  String get recordsPdfGroupGoals => 'Cele';

  @override
  String get recordsPdfGroupHealth => 'Zdrowie';

  @override
  String get recordsPdfGroupNutrition => 'Odżywianie';

  @override
  String get recordsPdfGroupEducation => 'Nauka';

  @override
  String get recordsPdfGroupFinance => 'Pieniądze';

  @override
  String get recordsPdfGroupBelongings => 'Rzeczy i pojazdy';

  @override
  String get recordsPdfGroupMemory => 'Pamięć';

  @override
  String get recordsPdfGroupRecords => 'Wpisy';

  @override
  String get recordsPdfGroupSettings => 'Ustawienia';

  @override
  String get recordsPdfGroupHistory => 'Historia i zachowane kopie';

  @override
  String get recordsPdfGroupOther => 'Inne wpisy';

  @override
  String get recordsPdfNoDate => 'Bez daty';

  @override
  String get recordsPdfDeleted => 'Usunięto';

  @override
  String get recordsPdfNotInFile => 'brak w tym pliku';

  @override
  String get recordsPdfBinary => 'zawartość pliku (w eksporcie ZIP)';

  @override
  String get recordsPdfUnreadableValue => 'nie do odczytania (w eksporcie ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'Te rodzaje nie mają jeszcze miejsca; ich wpisy są w \"Inne wpisy\":';

  @override
  String get recordsPdfIncomplete =>
      'Tych rodzajów nie udało się odczytać i nie ma ich w tym pliku:';

  @override
  String get recordsPdfYes => 'tak';

  @override
  String get recordsPdfNo => 'nie';

  @override
  String get recordsPdfScriptNote =>
      'Część tekstu używa pisma, którego ten PDF nie potrafi narysować. Czytelny eksport ZIP zawiera go dokładnie.';

  @override
  String searchTabRecords(int count) {
    return 'Historia ($count)';
  }

  @override
  String get searchReadyTitle => 'Gotowe widoki';

  @override
  String get searchReadyWeek => 'Ostatnie 7 dni';

  @override
  String get searchReadyMoney => 'Finanse, ostatnie 30 dni';

  @override
  String get searchReadyHealth => 'Zdrowie, ostatnie 7 dni';

  @override
  String get searchRecordGone => 'Tego wpisu nie można już wyświetlić.';

  @override
  String get searchRecordRelated => 'Powiązane wpisy';

  @override
  String get searchRecordOpenPlace => 'Otwórz tam, gdzie jest zapisane';

  @override
  String searchAnswerTotal(String amount) {
    return 'Suma tych wpisów: $amount';
  }

  @override
  String get storyHistoryOpen => 'Zapisane z Twoich słów';

  @override
  String get storyHistoryTitle => 'Zapisane z Twoich słów';

  @override
  String get storyHistoryEmpty => 'Z Twoich słów nie zapisano jeszcze niczego.';

  @override
  String get storyHistorySaved => 'Zapisano';

  @override
  String get storyHistoryChanged => 'Poprawiono';

  @override
  String get storyHistoryDeleted => 'Usunięto';

  @override
  String get storyHistoryCorrect => 'Popraw';

  @override
  String get storyHistoryDeleteAsk =>
      'Usunąć ten wpis? Możesz to cofnąć zaraz potem.';

  @override
  String get storyHistoryDone => 'Gotowe';

  @override
  String get storyHistoryNotDone =>
      'Nie udało się tego zmienić. Nic nie zapisano.';

  @override
  String get storyHistoryUndoLate =>
      'Od tego czasu zmieniono go ponownie. Niczego nie cofnięto.';

  @override
  String get storyHistoryAmount => 'Kwota';

  @override
  String get storyHistoryNote => 'Notatka';

  @override
  String get storyHistoryWords => 'Albo napisz poprawkę';

  @override
  String get storyHistoryValueOther => 'Zapisano jeszcze jeden szczegół';

  @override
  String get sickDayMark => 'Dziś choruję';

  @override
  String get sickDayMarked =>
      'Dzisiejszy dzień jest oznaczony jako dzień choroby.';

  @override
  String get sickDayUnmark => 'Usuń oznaczenie';

  @override
  String get sickDayAsk =>
      'Chcesz coś z tego odłożyć? Bez twojej odpowiedzi nic się nie zmieni.';

  @override
  String get sickDayHow =>
      'Zadania i programy przechodzą na jutro. Rutyny są pomijane tylko dzisiaj.';

  @override
  String get sickDayPutOff => 'Odłóż zaznaczone';

  @override
  String get sickDayKeep => 'Zostaw wszystko';

  @override
  String sickDayCount(int count) {
    return 'Odłożone dzisiaj: $count';
  }

  @override
  String get sickDayNotAll =>
      'Nie wszystko udało się odłożyć. Reszta nadal jest tutaj.';

  @override
  String get storyTasksOpen => 'Do zrobienia';

  @override
  String get storyTasksDone => 'Zrobione dziś';

  @override
  String get storyTasksLater => 'Później';

  @override
  String get assistantSaveSettingTitle => 'Siri może zapisywać';

  @override
  String get assistantSaveSettingSub =>
      'To, co mówisz Siri, trafia do pola czatu. Nic nie zostanie zapisane bez Twojej zgody.';

  @override
  String get assistantMemorySettingTitle => 'Siri może pytać Twoją pamięć';

  @override
  String get assistantMemorySettingSub =>
      'Otwiera aplikację z Twoim pytaniem. Odpowiedzi pochodzą tylko z Twoich zapisów, ze źródłami, i nigdy przy zablokowanym telefonie.';

  @override
  String get periodAiAsk => 'Niech AI wybierze najważniejsze';

  @override
  String get periodAiLabel =>
      'Wybrane przez AI · każda liczba obliczona z Twoich wpisów';

  @override
  String get periodAiNothing => 'Nie ma tu nic, co da się pokazać z dowodem.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, liczba wpisów: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: łącznie $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: średnio $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: najniżej $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: najwyżej $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wpisu',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '1 wpis',
    );
    return 'Źródła: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'Transakcje';

  @override
  String get lifeTextFinUpcomingTitle => 'Nadchodzące płatności';

  @override
  String get lifeTextFinTxDetailTitle => 'Transakcja';

  @override
  String get lifeTextFinLoadError => 'Nie udało się wczytać.';

  @override
  String get lifeTextFinSectionsLabel => 'Sekcje';

  @override
  String get lifeTextFinRulesRow => 'Reguły kategorii';

  @override
  String get lifeTextFinCashflowRow => 'Przepływy pieniężne';

  @override
  String get lifeTextFinRemaining => 'Pozostało';

  @override
  String get lifeTextFinOver => 'Przekroczono';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · pozostało';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'W zeszłym miesiącu, ten sam dzień';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ O $amount mniej niż dotąd w zeszłym miesiącu';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ O $amount więcej niż dotąd w zeszłym miesiącu';
  }

  @override
  String get lifeTextFinNoMonthActivity =>
      'W tym miesiącu nic się jeszcze nie wydarzyło.';

  @override
  String get lifeTextFinDueTitle => 'Do zapłaty teraz';

  @override
  String lifeTextFinDueLogged(String title) {
    return 'Zapisano: $title.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Cele oszczędnościowe i inwestycyjne';

  @override
  String get lifeTextFinNoGoals => 'Brak celów.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Zeszły miesiąc · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Weekendowe podsumowanie';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'W tym tygodniu wydano $total; największa część to $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Wczoraj';

  @override
  String get lifeTextFinNoTxToday => 'Dzisiaj nie ma jeszcze transakcji.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Nadchodzące płatności · $total';
  }

  @override
  String get lifeTextFinNoUpcoming =>
      'W tym miesiącu nie ma nadchodzących płatności.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · pozostałe płatności';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n płatności',
      many: '$n płatności',
      few: '$n płatności',
      one: '1 płatność',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Do zapłaty';

  @override
  String get lifeTextFinNoPayments => 'Brak płatności.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Przychód $income · zostało $rest';
  }

  @override
  String get lifeTextFinNoTxMonth =>
      'W tym miesiącu nie ma jeszcze transakcji.';

  @override
  String get lifeTextFinBudgetImpact => 'Wpływ na budżet';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Zostało $amount w tym miesiącu';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'Przekroczono o $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'Budżet: $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'z $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return 'Wydano $pct% · dzień $day miesiąca ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return 'Kategoria $cat przekracza budżet o $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Brak budżetów.';

  @override
  String get lifeTextFinMethodFlat => 'Stałe limity';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Metoda budżetu';

  @override
  String get lifeTextFinNoIncomeNote =>
      'W tym miesiącu nie zapisano przychodów; nie można obliczyć celu.';

  @override
  String get lifeTextFinAllAssigned => 'Cały przychód został przydzielony.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Nieprzydzielone: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Przydzielono o $amount za dużo';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · o $amount za dużo';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'tydz. $n';
  }

  @override
  String get lifeTextFinTopMerchants => 'Najwięcej';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zakupu',
      many: '$n zakupów',
      few: '$n zakupy',
      one: '1 zakup',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'Wykres tygodniowych wydatków: $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'W tym miesiącu brak transakcji w tej kategorii.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Łączny postęp celów';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Średnia z $n celu',
      many: 'Średnia z $n celów',
      few: 'Średnia z $n celów',
      one: 'Średnia z 1 celu',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Cel osiągnięty.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'W tym tempie gotowe: ok. $when';
  }

  @override
  String get lifeTextFinEtaNone =>
      'Brak miesięcznej wpłaty; nie można oszacować.';

  @override
  String get lifeTextFinEstimatedEnd => 'Szacowany koniec';

  @override
  String get lifeTextFinTargetDate => 'Data docelowa';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Potrzebne miesięcznie, by zdążyć w terminie';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n składnika majątku',
      many: '$n składników majątku',
      few: '$n składniki majątku',
      one: '1 składnik majątku',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Alokacja';

  @override
  String get lifeTextFinHoldings => 'Pozycje';

  @override
  String get lifeTextFinNoAssets => 'Brak składników majątku.';

  @override
  String get lifeTextFinShare => 'Udział w portfelu';

  @override
  String get lifeTextFinQuantity => 'Ilość';

  @override
  String get lifeTextFinAvgCost => 'Średni koszt';

  @override
  String get lifeTextFinTotalCost => 'Koszt całkowity';

  @override
  String get lifeTextFinVsCost => 'W stosunku do kosztu';

  @override
  String get lifeTextFinPricesDelayed => 'Ceny mogą być opóźnione.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Wartości opierają się na tym, co wpisano.';

  @override
  String get lifeTextFinMonthlyTotal => 'Suma miesięczna (ok.)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subskrypcji · ≈ $yearly rocznie',
      many: '$n subskrypcji · ≈ $yearly rocznie',
      few: '$n subskrypcje · ≈ $yearly rocznie',
      one: '1 subskrypcja · ≈ $yearly rocznie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Brak subskrypcji.';

  @override
  String get lifeTextFinDueBadge => 'Do zapłaty';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'następna: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/mies.';

  @override
  String get lifeTextFinPerYear => '/rok';

  @override
  String get lifeTextFinanceRecordTitle => 'Wpis finansowy';

  @override
  String get lifeTextFinanceRecordTag => 'Jak dodać';

  @override
  String get lifeTextFinanceRecordHow =>
      'Wpisz wydatek lub przychód na czacie, na przykład „640 zł na zakupy”. Zdjęcie paragonu dodasz przyciskiem + na czacie.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Niedokończone wpisy';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Wcześniejszy wpis może być niedokończony. Kontynuuj, aby go dokończyć.';

  @override
  String get lifeTextFinanceRecordResume => 'Dokończ wpis';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Reguły kategorii';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Gdy transakcja pasuje do reguły, trafia automatycznie do tej kategorii. Reguły są sprawdzane po kolei; wygrywa pierwsza pasująca.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active z $total reguły jest włączonych',
      many: '$active z $total reguł jest włączonych',
      few: '$active z $total reguł jest włączonych',
      one: '$active z 1 reguły jest włączona',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Brak reguł.';

  @override
  String get lifeTextFinanceRulesOpContains => 'zawiera';

  @override
  String get lifeTextFinanceRulesOpEquals => 'jest równe';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'zaczyna się od';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'usuwa kategorię';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'priorytet $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Przepływy pieniężne';

  @override
  String get lifeTextCashflowBeta => 'Wersja próbna';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Tygodniowe wypływy';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'tydz. $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Wykres słupkowy prognozowanych wypływów tygodniowych. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Najwyższe prognozowane wypływy są w tygodniu $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Twoje składniki majątku';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nadchodzącego zadania',
      many: '$n nadchodzących zadań',
      few: '$n nadchodzące zadania',
      one: '1 nadchodzące zadanie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Brak nadchodzących zadań';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Brak składników majątku.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zadania',
      many: '$n zadań',
      few: '$n zadania',
      one: '1 zadanie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Kupiono';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Cena zakupu';

  @override
  String get lifeTextAssetsKvWarranty => 'Koniec gwarancji';

  @override
  String get lifeTextAssetsKvSerial => 'Nr seryjny';

  @override
  String get lifeTextAssetsKvMileage => 'Przebieg';

  @override
  String get lifeTextAssetsInFinance => 'Zaksięgowano w Finansach';

  @override
  String get lifeTextAssetsNotFound => 'Nie znaleziono składnika majątku.';

  @override
  String get lifeTextAssetsGateTitle => 'Dodawanie i edycja składników majątku';

  @override
  String get lifeTextAssetsGateBody =>
      'Na tym ekranie nie dodaje się ani nie edytuje składników majątku. Widzisz je tutaj; w razie pytań zapytaj na czacie.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Dzienna zgodność · dziś';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Dzisiejsze wpisy';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Brak wpisów na dziś.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wpisu',
      many: '$n wpisów',
      few: '$n wpisy',
      one: '1 wpis',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wyniku',
      many: '$n wyników',
      few: '$n wyniki',
      one: '1 wynik',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Jak porządkowane są Twoje zapisy.';

  @override
  String get lifeTextCatEmpty => 'Brak kategorii.';

  @override
  String get lifeTextCatNoMatch => 'Brak pasującej kategorii.';

  @override
  String get lifeTextCatLoadFailed => 'Nie udało się wczytać kategorii.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kategorii',
      many: '$n kategorii',
      few: '$n kategorie',
      one: '1 kategoria',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Nie znaleziono kategorii.';

  @override
  String get lifeTextCatDelete => 'Usuń kategorię';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d d.';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Zarchiwizowane kategorie są ukryte; ich dawne zapisy pozostają.';

  @override
  String get lifeTextArchivedEmpty => 'Brak zarchiwizowanych kategorii.';

  @override
  String get lifeTextTrkIntro => 'Co śledzisz i jakie masz cele.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Przypięte · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Opcje';

  @override
  String get lifeTextTrkDeletedTitle => 'Usunięte wpisy';

  @override
  String get lifeTextTrkDeletedEmpty => 'Brak usuniętych wpisów.';

  @override
  String get lifeTextTrkTarget => 'Cel';

  @override
  String get lifeTextTrkLoadFailed => 'Nie udało się wczytać wpisów.';

  @override
  String get lifeTextEduWeekLabel => 'Ten tydzień · nauka';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Ostatnie 7 dni · minuty nauki dziennie';

  @override
  String get lifeTextEduWeekHint =>
      'Tygodniowa suma i podział na dni pojawią się tu w miarę zapisywania nauki.';

  @override
  String get lifeTextEduTodayTitle => 'Dzisiejsza nauka';

  @override
  String get lifeTextEduTodayEmpty => 'Dziś nie zapisano nauki.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Dziś łącznie $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Narzędzia do nauki';

  @override
  String get lifeTextEduNavPlan => 'Plan tygodniowy';

  @override
  String get lifeTextEduNavAnalytics => 'Analityka';

  @override
  String get lifeTextEduLoadError => 'Nie udało się wczytać danych.';

  @override
  String get lifeTextEduCoursesEmpty => 'Brak kursów.';

  @override
  String get lifeTextEduBooksEmpty => 'Brak książek.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'W toku · $n kursu',
      many: 'W toku · $n kursów',
      few: 'W toku · $n kursy',
      one: 'W toku · 1 kurs',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Czytam · $n książki',
      many: 'Czytam · $n książek',
      few: 'Czytam · $n książki',
      one: 'Czytam · 1 książka',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Kurs online';

  @override
  String get lifeTextEduTypeSelfStudy => 'Samodzielna nauka';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Nie ma jeszcze przedmiotu, do którego można zapisać czas skupienia. Dodaj na czacie wpis o nauce z nazwą przedmiotu, a wybierzesz go tutaj.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return 'Ukończono $done z $total rund';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia',
      many: '$n dni',
      few: '$n dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Plan tygodniowy';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zaplanowana nauka w $n kursu',
      many: 'Zaplanowana nauka w $n kursach',
      few: 'Zaplanowana nauka w $n kursach',
      one: 'Zaplanowana nauka w 1 kursie',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'Nie zapisano planu tygodniowego.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$done nauki z $planned zaplanowanych';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done nauki · brak planu na tydzień';
  }

  @override
  String get lifeTextEduReviewStudied => 'Przerobiono';

  @override
  String get lifeTextEduReviewSubjects => 'Według przedmiotu';

  @override
  String get lifeTextEduReviewEmpty => 'W tym tygodniu nie zapisano nauki.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Cel osiągnięty';

  @override
  String get lifeTextEduSubjectLow => '↓ Poniżej połowy celu';

  @override
  String get lifeTextEduSubjectOnTrack => '→ Zgodnie z planem';

  @override
  String get lifeTextEduAnalyticsTitle => 'Analityka nauki';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Ostatnie 30 dni · nauka';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'Średnia według dnia tygodnia (minuty)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Średnia liczba minut nauki według dnia tygodnia. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'Najwięcej uczysz się w dzień: $day, około $minutes min dziennie.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Podział na przedmioty';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'W ostatnich 30 dniach nie zapisano nauki.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Mapa regularności';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Nauka w $days z ostatnich 90 dni; najbardziej aktywny dzień: $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Ostatnie tygodnie';

  @override
  String get lifeTextEduHistoryRecentDays => 'Ostatnie dni nauki';

  @override
  String get lifeTextEduHistoryYesterday => 'Wczoraj';

  @override
  String get lifeTextEduHistoryEmpty => 'Nie zapisano jeszcze nauki.';

  @override
  String get lifeTextEduRoutineTitle => 'Rutyna tygodniowa';

  @override
  String get lifeTextEduRoutineNone => 'Nie zapisano rutyny tygodniowej.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Brak bloków na ten dzień.';

  @override
  String get lifeTextStudyChatAdd => 'Dodaj wpis o nauce na czacie';

  @override
  String get lifeTextProgramDaysSection => 'Dni';

  @override
  String get lifeTextProgramLoadFailed => 'Nie udało się wczytać programu.';

  @override
  String get lifeTextProgramNoneTitle => 'Brak programów';

  @override
  String get lifeTextProgramNoneNote => 'Brak dostępnych programów.';

  @override
  String get lifeTextProgramChatNote =>
      'Pytania o programy możesz zadać na czacie.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Dzień $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Ukończono $done/$total dnia',
      many: 'Ukończono $done/$total dni',
      few: 'Ukończono $done/$total dni',
      one: 'Ukończono $done/1 dzień',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Dzień $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Tydzień $week · Twój list';
  }

  @override
  String get lifeTextProgramStart => 'Rozpocznij program';

  @override
  String get lifeTextProgramStartedTag => 'Rozpoczęty';

  @override
  String get lifeTextProgramAbandon => 'Opuść program';

  @override
  String get lifeTextProgramTodayDone => 'Dzisiaj gotowe';

  @override
  String get lifeTextProgramFinishedTag => 'Ukończony';

  @override
  String get lifeTextProgramStatusPending => 'oczekuje';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return 'Rozpoczęto: „$name”.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return 'Wznowiono: „$name”.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return 'Wstrzymano: „$name”. Możesz wznowić w dowolnej chwili.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return 'Uruchomiono ponownie: „$name”.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return 'Zakończono: „$name”.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Dzień $day ukończony.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dzień $day ukończony · dodano $count rutyny.',
      many: 'Dzień $day ukończony · dodano $count rutyn.',
      few: 'Dzień $day ukończony · dodano $count rutyny.',
      one: 'Dzień $day ukończony · dodano 1 rutynę.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Opuścić program?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '„$name” zostanie zakończony. Twój postęp zostanie zachowany i możesz zacząć od nowa.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Opuść';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '„$name” jest wstrzymany. Po wznowieniu będzie kontynuowany od miejsca, w którym został przerwany.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Program zakończony. Pytania możesz zadać na czacie.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'pominięto $missed dnia',
      many: 'pominięto $missed dni',
      few: 'pominięto $missed dni',
      one: 'pominięto 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n celu',
      many: '$n celów',
      few: '$n cele',
      one: '1 cel',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly miesięcznie';
  }

  @override
  String get lifeTextAssetsNearestToday => 'Najbliższe jest dziś';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Najbliższe za $days dnia',
      many: 'Najbliższe za $days dni',
      few: 'Najbliższe za $days dni',
      one: 'Najbliższe za 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Zobacz wszystko';

  @override
  String get lifeTextFinTypeTransfer => 'Przelew';

  @override
  String get lifeTextFinMethodZero => 'Od zera';

  @override
  String get lifeTextFinanceRecordRetry => 'Spróbuj ponownie';

  @override
  String get lifeTextFinanceRulesOn => 'Włączona';

  @override
  String get lifeTextAssetsDetailInfo => 'Szczegóły';

  @override
  String get lifeTextCatStateArchived => 'Zarchiwizowane';

  @override
  String get lifeTextCatEntryCount => 'Liczba wpisów';

  @override
  String get lifeTextTrkArchived => 'Zarchiwizowane';

  @override
  String get lifeTextTrkEmptyArchived => 'Brak zarchiwizowanych pomiarów.';

  @override
  String get lifeTextTrkNoTarget => 'Brak celu';

  @override
  String get lifeTextEduRetry => 'Spróbuj ponownie';

  @override
  String get lifeTextEduOngoing => 'W toku';

  @override
  String get lifeTextEduFinished => 'Ukończone';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Kursy';

  @override
  String get lifeTextEduReviewPlanned => 'Zaplanowano';

  @override
  String get lifeTextEduAnalyticsStreak => 'Seria';

  @override
  String get lifeTextProgramActiveSection => 'W toku';

  @override
  String get crisisBodyOfficial =>
      'Dziękujemy za tę wiadomość. LifeOS nie może pomóc w nagłym wypadku, a ten tekst nie został wysłany do AI. Jeśli grozi Ci bezpośrednie niebezpieczeństwo, zadzwoń pod lokalny numer alarmowy.';

  @override
  String get crisisNoCheckedLine =>
      'Nie mamy tu sprawdzonego telefonu zaufania dla Twojego kraju. Lokalny numer alarmowy pomoże o każdej porze.';

  @override
  String crisisCallLine(String name, String number) {
    return 'Zadzwoń: $name, $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Źródło: $host, odczytano $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Numer alarmowy: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Średnia: $value · wpisy: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'Najniższa: $low · najwyższa: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Suma: $value';
  }

  @override
  String get searchHealthNote =>
      'Tylko Twoje własne wpisy, zsumowane. To nie jest ocena medyczna.';

  @override
  String crisisLinesCountry(String country) {
    return 'Te numery dotyczą kraju, w którym, jak się wydaje, znajduje się ten telefon ($country), sądząc po sieci komórkowej lub strefie czasowej. Jeśli jesteś gdzie indziej, zadzwoń pod tamtejszy numer alarmowy.';
  }

  @override
  String get imageTextEntry => 'Odczytaj tekst ze zdjęcia';

  @override
  String get imageTextTitle => 'Tekst ze zdjęcia';

  @override
  String get imageTextIntro =>
      'Zdjęcie jest odczytywane na tym telefonie. Nie jest nigdzie wysyłane i zostaje usunięte, gdy opuścisz ten ekran. Nic nie jest zapisywane, dopóki samodzielnie nie wyślesz tekstu.';

  @override
  String get imageTextUnavailable =>
      'Ten telefon nie potrafi jeszcze odczytać tekstu ze zdjęcia. Możesz wpisać tekst ręcznie.';

  @override
  String get imageTextLatinOnly =>
      'Na tym telefonie odczytywane są tylko litery łacińskie (A, B, C). Inne pisma mogą dać błędne litery.';

  @override
  String get imageTextOtherLetters =>
      'Na tym telefonie można odczytać ze zdjęcia tylko litery łacińskie (A, B, C), a nie litery Twojego języka. Możesz wpisać tekst ręcznie.';

  @override
  String get imageTextFromGallery => 'Wybierz zdjęcie';

  @override
  String get imageTextFromCamera => 'Zrób zdjęcie';

  @override
  String get imageTextCropHint =>
      'Przeciągnij po zdjęciu, aby odczytać tylko jego część.';

  @override
  String get imageTextReadPart => 'Odczytaj tę część';

  @override
  String get imageTextWholePhoto => 'Całe zdjęcie';

  @override
  String get imageTextNothingFound =>
      'Nie znaleziono tu tekstu. Spróbuj innej części lub innego zdjęcia.';

  @override
  String get imageTextFailed =>
      'Nie udało się odczytać tego zdjęcia. Spróbuj innego.';

  @override
  String get imageTextCheckFigures =>
      'Sprawdź zaznaczone wiersze: błędy odczytu są najczęściej w liczbach. Możesz poprawić każdy wiersz.';

  @override
  String get imageTextUse => 'Użyj tego tekstu';

  @override
  String get srcImportTitle => 'Importuj z innej aplikacji';

  @override
  String get srcImportAsk => 'Z której aplikacji jest ten plik?';

  @override
  String get srcImportAskOther => 'Żadna z tych';

  @override
  String get srcImportHabits =>
      'Do której z Twoich rutyn należy każdy nawyk? Nawyk bez rutyny nie zostanie zaimportowany.';

  @override
  String get srcImportMoods =>
      'Jakim nastrojem jest każda z tych etykiet? Etykieta bez nastroju nie zostanie zaimportowana.';

  @override
  String get srcImportSkip => 'Nie importuj';

  @override
  String get srcImportShowPreview => 'Pokaż podgląd';

  @override
  String get srcImportPreviewNote =>
      'Nic nie zostanie zapisane, dopóki nie powiesz tak.';

  @override
  String srcImportToAdd(int count) {
    return 'Do dodania: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Już są: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Być może już są, zostawione bez zmian: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Załączniki policzone, nie zaimportowane: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Nie wzięte: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Tak, zapisz ($count)';
  }

  @override
  String get srcImportNothingNew => 'Nie ma nic nowego do dodania.';

  @override
  String srcImportSaved(int count) {
    return 'Zapisane: $count';
  }

  @override
  String get srcImportUndo => 'Cofnij cały ten import';

  @override
  String srcImportUndone(int count) {
    return 'Cofnięte: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Zmienione po imporcie, więc zachowane: $count';
  }

  @override
  String get srcImportOtherOwner =>
      'Konto się zmieniło. Nic nie zostało zapisane.';

  @override
  String get srcImportFileError =>
      'Nie udało się odczytać tego pliku. Nic nie zostało zapisane.';

  @override
  String get srcImportTooLarge =>
      'Ten plik jest za duży do importu. Nic nie zostało zapisane.';

  @override
  String get srcImportReasonDate => 'data nieczytelna';

  @override
  String get srcImportReasonMood => 'nieznany nastrój';

  @override
  String get srcImportReasonValue => 'nieznana wartość';

  @override
  String get srcImportReasonPeriod =>
      'data poza zakresem, który można zaimportować';

  @override
  String get srcImportReasonNoTarget =>
      'nie ma gdzie zapisać (nie wybrano rutyny albo brak tekstu)';

  @override
  String get srcImportReasonEarlierMood =>
      'wcześniejszy nastrój z tego samego dnia';

  @override
  String get srcImportReasonNotMarked =>
      'wypełnione przez aplikację, nie przez Ciebie';

  @override
  String get srcImportReasonMissed => 'oznaczone jako pominięte';

  @override
  String get srcImportReasonOther => 'nie w czytelnej formie';

  @override
  String get srcImportReasonSameDay => 'inne oznaczenie tego samego dnia';

  @override
  String srcImportNotSaved(int count) {
    return 'Nie zapisano: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Zapisywanie przerwał błąd. Zapisane zostaje; otwórz plik ponownie, aby to zobaczyć.';

  @override
  String get srcImportUndoStopped => 'Cofanie przerwał błąd. Spróbuj ponownie.';

  @override
  String get srcImportUndoOtherOwner =>
      'Konto się zmieniło. Nic nie zostało cofnięte.';

  @override
  String get srcImportNothingUndone => 'Nie było nic do cofnięcia.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Jeszcze nie cofnięto: $count. Spróbuj cofnąć ponownie.';
  }

  @override
  String get srcStatementName => 'Wyciąg z banku lub karty';

  @override
  String get srcStatementAccount => 'Nazwa konta';

  @override
  String get srcStatementAccountHint =>
      'Używaj zawsze tej samej nazwy dla tego konta, aby jego operacje były rozpoznawane w każdym pliku.';

  @override
  String get srcStatementSignMinus => 'Wydatki mają minus';

  @override
  String get srcStatementSignPlus => 'Wydatki mają plus albo nie mają znaku';

  @override
  String get srcStatementSignAllIn => 'Brak wydatków, same wpływy';

  @override
  String get srcStatementDayFirst => 'Najpierw dzień';

  @override
  String get srcStatementMonthFirst => 'Najpierw miesiąc';

  @override
  String get srcStatementDecimal => 'Jak ten plik zapisuje ułamki dziesiętne?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Wpływy: $income · Wydatki: $expense';
  }

  @override
  String get srcStatementCheck => 'Sprawdź kwoty i znaki, zanim powiesz tak.';

  @override
  String get srcStatementMaybe =>
      'Te operacje mogą już być w Twoich zapisach. Zapisana zostaje; wybierz „Zostaw oba” tylko wtedy, gdy to inna operacja.';

  @override
  String get srcImportReasonCurrency =>
      'w innej walucie niż Twój profil finansowy';

  @override
  String get srcImportReasonTransfer =>
      'przelew między Twoimi własnymi kontami';

  @override
  String get srcMonarchNote =>
      'Przelewy między Twoimi własnymi kontami są pomijane, gdy mają angielskie nazwy kategorii Monarch.';

  @override
  String get affordTitle => 'Czy mnie na to stać?';

  @override
  String get affordIntro =>
      'Twoje własne wpisy pieniędzy z ostatnich trzech pełnych miesięcy obok wpisanej ceny. To nie jest porada finansowa; decyzja należy do Ciebie.';

  @override
  String get affordPriceLabel => 'Cena';

  @override
  String affordPriceLine(String price) {
    return 'Wpisana cena: $price';
  }

  @override
  String get affordPriceInvalid => 'Wpisz kwotę, np. 120 lub 120,50.';

  @override
  String get affordMoneyIn => 'Wpływy';

  @override
  String get affordMoneyOut => 'Wydatki';

  @override
  String get affordNoRecords => 'brak wpisów';

  @override
  String get affordNothing =>
      'Twoje dane nie zawierają wpisów pieniędzy z ostatnich trzech pełnych miesięcy, które można pokazać, albo obszar finansów jest wyłączony.';

  @override
  String get weeklySupportTitle => 'To, co śledzisz, tydzień po tygodniu';

  @override
  String get weeklySupportIntro =>
      'Dla każdej wybranej rzeczy Twoje własne wpisy z ostatnich dwóch pełnych tygodni obok siebie. Bez celów i porad; Ty decydujesz, co robić.';

  @override
  String get weeklySupportNoneChosen =>
      'Wybierz, co chcesz śledzić co tydzień.';

  @override
  String get weeklySupportNothing => 'Brak wpisów do pokazania w tym tygodniu.';

  @override
  String get weeklySupportChoose => 'Wybierz, co śledzić';

  @override
  String get experimentTitle => 'Twój własny eksperyment';

  @override
  String get experimentIntro =>
      'Wybierz coś, co zapisujesz, i coś, co mierzysz. Aplikacja zestawia dni z pierwszym z pozostałymi dniami, tylko na podstawie Twoich wpisów, na tym telefonie.';

  @override
  String get experimentStart => 'Rozpocznij eksperyment';

  @override
  String get experimentConditionLabel => 'Dni z';

  @override
  String get experimentOutcomeLabel => 'Patrz na';

  @override
  String get experimentConsent =>
      'Od dziś aplikacja czyta na tym telefonie Twoje wpisy o zdrowiu, aby zestawić te dwie rzeczy obok siebie. Nic nie opuszcza telefonu. To nie pokazuje przyczyny i nie jest poradą medyczną. Możesz przerwać w każdej chwili; wtedy nic z eksperymentu nie zostaje zapisane.';

  @override
  String get experimentAgree => 'Zgadzam się';

  @override
  String experimentDaysWith(String thing) {
    return 'Dni z: $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'Dni bez: $thing';
  }

  @override
  String get experimentNoCause =>
      'To nie pokazuje przyczyny: to tylko Twoje wpisy obok siebie.';

  @override
  String get experimentStop => 'Zakończ eksperyment';

  @override
  String get experimentTooEarly =>
      'Od rozpoczęcia nie minął jeszcze pełny dzień.';

  @override
  String get experimentNothing => 'Brak wpisów do pokazania dla tych dni.';

  @override
  String get decisionNotWhole =>
      'Tu nie pokazano: te wpisy są wyłączone lub nie da się ich odczytać w całości.';

  @override
  String get stripKindAsset => 'Twoje rzeczy';

  @override
  String get stripKindTracker => 'Nowy pomiar';

  @override
  String get stripKindCategory => 'Nowa kategoria';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Reguła kategorii';

  @override
  String get stripKindBudget => 'Budżet';

  @override
  String get stripKindFinanceGoal => 'Cel oszczędnościowy';

  @override
  String get stripKindSubscription => 'Subskrypcja';

  @override
  String get stripKindPortfolio => 'Inwestycja';

  @override
  String get stripKindStudy => 'Nauka';

  @override
  String get stripKindWorkout => 'Trening';

  @override
  String get stripKindMeal => 'Posiłek';

  @override
  String get stripKindBody => 'Pomiar ciała';

  @override
  String get stripKindVitals => 'Tętno i ciśnienie';

  @override
  String get stripKindTask => 'Zadanie';

  @override
  String get stripKindRoutine => 'Rutyna';

  @override
  String get stripKindLifePlan => 'Plan życiowy';

  @override
  String get stripKindLifePlanProgress => 'Postęp planu';

  @override
  String get stripKindHabitCheck => 'Nawyk';

  @override
  String get stripKindJournal => 'Dziennik';

  @override
  String get stripKindOther => 'Wpis';

  @override
  String get stripFieldEntity => 'Powiązane z';

  @override
  String get stripFieldName => 'Nazwa';

  @override
  String get stripFieldTitle => 'Tytuł';

  @override
  String get stripFieldCategory => 'Kategoria';

  @override
  String get stripFieldPeriod => 'Okres';

  @override
  String get stripFieldNextCharge => 'Następne obciążenie';

  @override
  String get stripFieldPattern => 'Słowa w notatce';

  @override
  String get stripFieldType => 'Rodzaj';

  @override
  String get stripFieldQuantity => 'Ilość';

  @override
  String get stripFieldAmountTold => 'Podana kwota';

  @override
  String get stripFieldRole => 'Kwota to';

  @override
  String get stripFieldThing => 'Rzecz';

  @override
  String get stripFieldThingKind => 'Rodzaj rzeczy';

  @override
  String get stripFieldBoughtOn => 'Kupione';

  @override
  String get stripFieldWarranty => 'Gwarancja do';

  @override
  String get stripFieldReminder => 'Przypomnienie';

  @override
  String get stripFieldDue => 'Termin';

  @override
  String get stripFieldKm => 'Przy przebiegu';

  @override
  String get stripFieldCadence => 'Jak często';

  @override
  String get stripFieldTarget => 'Cel';

  @override
  String get stripFieldUnit => 'Jednostka';

  @override
  String get stripFieldMinutes => 'Minuty';

  @override
  String get stripFieldFoods => 'Jedzenie';

  @override
  String get stripFieldCalories => 'Kalorie';

  @override
  String get stripFieldGrams => 'Gramy';

  @override
  String get stripFieldMeal => 'Posiłek';

  @override
  String get stripFieldMetric => 'Pomiar';

  @override
  String get stripFieldLower => 'Wartość dolna';

  @override
  String get stripFieldUpper => 'Wartość górna';

  @override
  String get stripFieldActivity => 'Aktywność';

  @override
  String get stripFieldState => 'Stan';

  @override
  String get stripFieldCloses => 'Kończy zadanie';

  @override
  String get stripFieldRoutine => 'Rutyna';

  @override
  String get stripFieldDays => 'Dni';

  @override
  String get stripFieldHorizon => 'Horyzont';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'Postęp';

  @override
  String get stripFieldText => 'Tekst';

  @override
  String get stripFieldPreview => 'Podgląd';

  @override
  String get stripFieldCourse => 'Kurs lub książka';

  @override
  String get stripFieldOther => 'Szczegół';

  @override
  String get stripEntityNone => 'Żadne z nich';

  @override
  String get stripEntityChoose =>
      'Kilka Twoich wpisów ma tę nazwę. Wybierz jeden albo żaden.';

  @override
  String get stripValueUnreadable => 'niejasne';

  @override
  String get stripPeriodQuarterly => 'Co trzy miesiące';

  @override
  String get stripPortfolioTypeStock => 'Akcje';

  @override
  String get stripPortfolioTypeCrypto => 'Kryptowaluta';

  @override
  String get stripPortfolioTypeGold => 'Złoto';

  @override
  String get stripPortfolioRoleUnit => 'Cena jednej sztuki';

  @override
  String get stripPortfolioRoleTotal => 'Zapłacono łącznie';

  @override
  String get stripPortfolioRoleValue => 'Obecna wartość według Ciebie';

  @override
  String stripProblemAsked(String field) {
    return 'Nie podano jeszcze: $field. Dotknij, aby podać.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field: to nie jest dzień. Wybierz dzień.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field jest po dzisiejszym dniu. Wybierz dziś lub wcześniejszy dzień.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field musi być po dzisiejszym dniu.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field: za długie. Skróć.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field: wartość musi być większa od zera.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field jest poza wartościami, które można zapisać. Sprawdź.';
  }

  @override
  String get stripProblemMoodRange => 'Nastrój to liczba całkowita od 1 do 5.';

  @override
  String stripProblemUnit(String field) {
    return 'Jednostka pola $field nie pasuje. Sprawdź.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'Wybierz: $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field: nie ma tego w Twoich słowach. Sprawdź.';
  }

  @override
  String get stripProblemPressureOrder =>
      'Wartość dolna musi być mniejsza niż górna.';

  @override
  String get stripAlreadySavedThatDay =>
      'Tego dnia masz już zapisany podobny wpis.';

  @override
  String get storyFinanceRuleExists =>
      'Masz już tę regułę. Nic nowego nie zostanie dodane.';

  @override
  String storyAssetThingExists(String name) {
    return '$name jest już wśród Twoich rzeczy. Zostaje bez zmian; druga nie zostanie utworzona.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku',
      many: '$count lat',
      few: '$count lata',
      one: '1 rok',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value min';
  }

  @override
  String stripUnitHours(String value) {
    return '$value godz.';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kroku',
      many: '$countString kroków',
      few: '$countString kroki',
      one: '1 krok',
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
      other: '$countString filiżanki',
      many: '$countString filiżanek',
      few: '$countString filiżanki',
      one: '1 filiżanka',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value z 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value ud./min';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value%';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString jednostki',
      many: '$countString jednostek',
      few: '$countString jednostki',
      one: '1 jednostka',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Osoba';

  @override
  String get stripEntityKindAccount => 'Konto';

  @override
  String get stripEntityKindPlace => 'Miejsce';

  @override
  String get stripEntityKindThing => 'Rzecz';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Ta subskrypcja jest prowadzona w $currency. Zmiana w innej walucie nie jest wprowadzana, nic nie jest przeliczane.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name jest zapisane jako inny rodzaj aktywa. Rodzaj nie jest zmieniany; nic nie zapisano.';
  }

  @override
  String get stripCurrencyKept =>
      'To jest prowadzone w innej walucie. Zmiana w innej walucie nie jest wprowadzana, nic nie jest przeliczane.';

  @override
  String get storyFinanceRuleNoMovements =>
      'Twoich transakcji nie można tu odczytać, więc ta reguła nie ma podglądu. Nic nie zostanie zapisane.';

  @override
  String get stripSourceBank => 'Twój wyciąg bankowy';

  @override
  String get stripSourceFile => 'zaimportowany plik';

  @override
  String get searchWordOther => 'Inne';

  @override
  String get searchWordAssetStock => 'Akcje';

  @override
  String get searchWordAssetCrypto => 'Kryptowaluty';

  @override
  String get searchWordAssetGold => 'Złoto';

  @override
  String get searchWordAssetCash => 'Gotówka';

  @override
  String get searchWordBiweekly => 'Co dwa tygodnie';

  @override
  String get searchWordQuarterly => 'Co trzy miesiące';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku',
      many: '$count lat',
      few: '$count lata',
      one: '1 rok',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'Wstrzymane';

  @override
  String get searchWordStopped => 'Porzucone';

  @override
  String get searchWordCompleted => 'Ukończone';

  @override
  String get searchWordStudy => 'Nauka';

  @override
  String get meaningConsentTitle =>
      'Wyszukiwanie według znaczenia przez usługę zewnętrzną';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Aby znajdować wpisy według ich znaczenia, a nie tylko słów, LifeOS wysyła do $recipient (kraj przetwarzania: $country): tekst wpisów i faktów zachowanych w pamięci, które wyszukiwanie może czytać (tylko włączone przez Ciebie obszary), słowa, których szukasz, oraz kod Twojego konta (nie imię ani e-mail). Usługa zamienia teksty na liczby i odsyła je. Nic nie jest wysyłane, zanim wyrazisz tu zgodę.';
  }

  @override
  String get meaningConsentHealth =>
      'Te teksty mogą zawierać informacje o zdrowiu. Wyrażając zgodę, wyraźnie zgadzasz się na to przekazanie. Ta zgoda jest oddzielna od wszystkich innych uprawnień, a odmowa niczego innego nie zmienia.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient używa tekstów tylko do tworzenia tych liczb i do niczego innego. Nie przechowuje ich dłużej, niż potrzeba do odpowiedzi, i usuwa wszystko, co przechowuje dla Twojego konta, najpóźniej 30 dni po wycofaniu zgody. Na tym telefonie liczby są przechowywane tylko wtedy, gdy aplikacja działa.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'Zgodę możesz wycofać w każdej chwili. Wyszukiwanie używa wtedy tylko słów, liczby na tym telefonie są usuwane, a $recipient zostaje poproszony o usunięcie tego, co przechowuje dla Twojego konta.';
  }

  @override
  String get meaningConsentOn => 'Zezwolono';

  @override
  String get meaningConsentOff => 'Nie zezwolono';

  @override
  String get meaningConsentGrant => 'Zgadzam się';

  @override
  String get meaningConsentWithdraw => 'Wycofaj';

  @override
  String get meaningConsentFailed =>
      'Nie udało się zapisać. Twój wybór pozostał bez zmian.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'Zgoda wycofana. $recipient nie potwierdził jeszcze usunięcia; LifeOS pyta ponownie za każdym razem, gdy otwierasz tę stronę.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'Nadać $value także innym wpisom ze słowami „$words”?';
  }

  @override
  String get correctionLearnOnce => 'Tylko ten raz';

  @override
  String get correctionLearnAlways => 'Zawsze';

  @override
  String get correctionLearnPreviewTitle => 'Zanim coś się zmieni';

  @override
  String get correctionLearnPreviewSub =>
      'Te zapisane wpisy mają te same słowa. Odznacz te, które mają zostać bez zmian. Każdą zmianę można cofnąć osobno w historii.';

  @override
  String get correctionLearnPreviewNone =>
      'Żaden inny zapisany wpis by się nie zmienił. Reguła obowiązuje dla tego, co opowiesz od teraz.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Teraz: $from · nowe: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Reguła dla tych samych słów daje już $value. Najpierw ją wycofaj.';
  }

  @override
  String get correctionLearnTakeBackOld => 'Wycofaj tamtą regułę';

  @override
  String get correctionLearnApply => 'Zachowaj regułę';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Reguła zachowana. Zmienione: $changed · pozostawione bez zmian: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'Reguła nie została zachowana. Nic nie zmieniono.';

  @override
  String get correctionRulesTitle => 'Wyuczone z Twoich poprawek';

  @override
  String get correctionRulesEmpty =>
      'Na razie brak reguł. Po poprawce możesz wybrać „Zawsze”.';

  @override
  String correctionRulesRule(String words, String value) {
    return '„$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Wycofana';

  @override
  String get correctionRulesWithdraw => 'Wycofaj';

  @override
  String get correctionRulesWithdrawAsk =>
      'Wycofać tę regułę? Od teraz niczego już nie zmieni.';

  @override
  String get correctionRulesWithdrawUndo => 'Wycofaj i cofnij jej zmiany';

  @override
  String get correctionRulesWithdrawKeep => 'Wycofaj, zachowaj jej zmiany';

  @override
  String get correctionRulesErase => 'Usuń';

  @override
  String get correctionRulesEraseAsk =>
      'Usunąć tę regułę z telefonu? To, co zmieniła, zostaje bez zmian.';

  @override
  String correctionRulesLeft(int count) {
    return 'Zmienione ponownie od tamtej pory, pozostawione bez zmian: $count';
  }

  @override
  String get correctionLearnWords =>
      'Reguła obowiązuje dla wpisów ze wszystkimi tymi słowami (dotknij słowa, aby je pominąć):';

  @override
  String get countryNameAT => 'Austria';

  @override
  String get countryNameBE => 'Belgia';

  @override
  String get countryNameBG => 'Bułgaria';

  @override
  String get countryNameHR => 'Chorwacja';

  @override
  String get countryNameCY => 'Cypr';

  @override
  String get countryNameCZ => 'Czechy';

  @override
  String get countryNameDK => 'Dania';

  @override
  String get countryNameEE => 'Estonia';

  @override
  String get countryNameFI => 'Finlandia';

  @override
  String get countryNameFR => 'Francja';

  @override
  String get countryNameDE => 'Niemcy';

  @override
  String get countryNameGR => 'Grecja';

  @override
  String get countryNameHU => 'Węgry';

  @override
  String get countryNameIE => 'Irlandia';

  @override
  String get countryNameIT => 'Włochy';

  @override
  String get countryNameLV => 'Łotwa';

  @override
  String get countryNameLT => 'Litwa';

  @override
  String get countryNameLU => 'Luksemburg';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Holandia';

  @override
  String get countryNamePL => 'Polska';

  @override
  String get countryNamePT => 'Portugalia';

  @override
  String get countryNameRO => 'Rumunia';

  @override
  String get countryNameSK => 'Słowacja';

  @override
  String get countryNameSI => 'Słowenia';

  @override
  String get countryNameES => 'Hiszpania';

  @override
  String get countryNameSE => 'Szwecja';

  @override
  String get countryNameUS => 'Stany Zjednoczone';

  @override
  String get countryNameGB => 'Wielka Brytania';

  @override
  String get countryNameBR => 'Brazylia';

  @override
  String get countryNameJP => 'Japonia';

  @override
  String get countryNameKR => 'Korea Południowa';

  @override
  String get countryNameTR => 'Turcja';

  @override
  String get healthReadTypes => 'Co odczytać';

  @override
  String get healthTypeSleep => 'Sen';

  @override
  String get healthTypeWorkout => 'Treningi';

  @override
  String get healthTypeSteps => 'Kroki';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ostatnie $count dnia',
      many: 'ostatnie $count dni',
      few: 'ostatnie $count dni',
      one: 'ostatni $count dzień',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Zostanie odczytane: $what, $period.';
  }

  @override
  String get healthReadNothing => 'Wybierz co najmniej jeden rodzaj.';

  @override
  String get healthPausedNote =>
      'Wstrzymane: nic nie jest odczytywane, dopóki nie wybierzesz Odczytaj teraz.';

  @override
  String get healthReadCancelled =>
      'Odczyt anulowany. Nic z niego nie zostało zachowane.';

  @override
  String get healthForgetTitle => 'Zapomnieć to źródło?';

  @override
  String get healthForgetStays => 'Zostaje: wpisy już zapisane przez Ciebie.';

  @override
  String get healthForgetGoes =>
      'Znika: połączenie, jego znaczniki, Twój wybór rodzajów i okresu oraz to, co ten ekran odczytał, ale nie zapisał.';

  @override
  String get healthForgetSystem =>
      'Dostęp przyznany w systemie można cofnąć tylko w ustawieniach systemu.';

  @override
  String chatEntryFrom(String area) {
    return 'Z obszaru: $area';
  }

  @override
  String get chatEntryHide => 'Ukryj';

  @override
  String get chatEntryExampleHealth =>
      'Na przykład: 7 godzin snu, 2 litry wody';

  @override
  String get chatEntryExampleFinance => 'Na przykład: 40 na obiad';

  @override
  String get chatEntryExampleEducation => 'Na przykład: 30 minut angielskiego';

  @override
  String get chatEntryExampleLife =>
      'Na przykład: poranny bieg, w piątek zadzwonić do mamy';

  @override
  String get chatEntryExampleVehicle =>
      'Na przykład: dziś serwis auta przy 45 000 km';

  @override
  String get rk1WroteDown => 'Kod jest zapisany';

  @override
  String get rk1Field => 'Kod odzyskiwania';

  @override
  String get rk1Check => 'Sprawdź kod';

  @override
  String get rk1ShowAgain => 'Pokaż kod ponownie';

  @override
  String get rk1Hidden => 'Kod jest ukryty, gdy LifeOS działa w tle.';

  @override
  String get rk1NotWritten =>
      'Nowy kod nie został zapisany. Spróbuj ponownie; dopóki nie zostanie zapisany, zachowaj poprzedni kod, jeśli go masz.';

  @override
  String get syncKeysRowTitle => 'Klucze szyfrowanej synchronizacji';

  @override
  String get syncKeysRowSub =>
      'Kod odzyskiwania, Twoje telefony, droga powrotu';

  @override
  String get syncKeysTitle => 'Szyfrowana synchronizacja';

  @override
  String get syncKeysSignedOut =>
      'Szyfrowana synchronizacja nie jest włączona dla tego konta na tym telefonie.';

  @override
  String get syncKeysStartRowSub =>
      'Wyłączona na tym telefonie. Tutaj ją uruchomisz';

  @override
  String get syncKeysStartsWithCode =>
      'Szyfrowana synchronizacja jest wyłączona na tym telefonie. Uruchomi się tutaj sama, gdy tylko utworzysz swój kod odzyskiwania. Synchronizowane dane opuszczają ten telefon w postaci zaszyfrowanej.';

  @override
  String get syncKeysStartsWithPairing =>
      'Szyfrowana synchronizacja jest wyłączona na tym telefonie. Uruchomi się tutaj sama, gdy tylko ten telefon zostanie zatwierdzony albo Twój kod odzyskiwania otworzy Twoje dane.';

  @override
  String get syncKeysSignInAgain =>
      'Dla bezpieczeństwa zaloguj się ponownie na swoje konto, a potem spróbuj jeszcze raz.';

  @override
  String get syncKeysFailed =>
      'Nie udało się. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get syncKeysTryAgain => 'Spróbuj ponownie';

  @override
  String get syncKeysCancel => 'Anuluj';

  @override
  String get syncKeysCodeNoMatch =>
      'Ten kod nie otwiera zsynchronizowanych danych tego konta. Sprawdź go i spróbuj ponownie.';

  @override
  String get syncKeysSignInNeeded =>
      'Na nowym telefonie najpierw logujesz się na to konto, a potem wpisujesz kod. Sam kod nie wystarczy.';

  @override
  String get syncKeysSignInApple =>
      'To konto nie ma hasła: logowanie odbywa się przez Apple. Na nowym telefonie najpierw logujesz się tym samym kontem Apple, a potem wpisujesz kod.';

  @override
  String get syncKeysSignInGoogle =>
      'To konto nie ma hasła: logowanie odbywa się przez Google. Na nowym telefonie najpierw logujesz się tym samym kontem Google, a potem wpisujesz kod.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Twoja szyfrowana synchronizacja została zaczęta od nowa w dniu $date. To, co zsynchronizowano wcześniej, nie otwiera się na telefonach skonfigurowanych od tego czasu.';
  }

  @override
  String get syncKeysOwed =>
      'Twoje klucze się zmieniły. Utwórz teraz nowy kod odzyskiwania, aby zawsze móc wrócić do swoich danych.';

  @override
  String get syncKeysNoCode =>
      'Nie masz jeszcze kodu odzyskiwania. Utwórz go teraz, aby móc otworzyć swoje dane na nowym telefonie.';

  @override
  String get syncKeysReady =>
      'Ten telefon synchronizuje dane w postaci zaszyfrowanej. Twoje dane mogą otworzyć tylko Twoje telefony albo Twój kod odzyskiwania razem z Twoim kontem.';

  @override
  String get syncKeysNewCode => 'Utwórz nowy kod odzyskiwania';

  @override
  String get syncKeysAddPhone => 'Dodaj telefon';

  @override
  String get syncKeysCodeSeen => 'Ktoś mógł zobaczyć mój kod';

  @override
  String get syncKeysRemoveOthers => 'Usuń wszystkie inne telefony';

  @override
  String get syncKeysRemoveOthersBody =>
      'Wszystkie Twoje inne telefony przestają synchronizować i nie mogą odczytać tego, co dodasz od teraz. To, co już mają, zostaje na nich. Może pojawić się prośba o ponowne zalogowanie, a potem utworzysz nowy kod odzyskiwania.';

  @override
  String get syncKeysRemoveOthersYes => 'Usuń je';

  @override
  String get syncKeysOlderStays =>
      'To, co zsynchronizowano przed tym krokiem, nadal otwiera się na Twoich telefonach, które to miały, oraz za pomocą nowego kodu odzyskiwania.';

  @override
  String get syncKeysPairThis =>
      'Zatwierdź ten telefon na moim drugim telefonie';

  @override
  String get syncKeysEnterCode => 'Wpisz kod odzyskiwania';

  @override
  String get syncKeysEnterCodeBody =>
      'Wpisz zapisany kod odzyskiwania. Zostanie sprawdzony, zanim cokolwiek zostanie zapisane na tym telefonie.';

  @override
  String get syncKeysOpen => 'Otwórz moje dane';

  @override
  String get syncKeysOpened =>
      'Twoje zsynchronizowane dane znowu otwierają się na tym telefonie.';

  @override
  String get syncKeysOpenedOlder =>
      'Twój kod otworzył część danych: to, co zsynchronizowano przed zmianą Twoich kluczy, która nastąpiła po utworzeniu tego kodu. Aby otworzyć resztę, zatwierdź ten telefon na innym swoim telefonie. Jeśli takiego nie masz, wróć, aby zobaczyć inne sposoby.';

  @override
  String get syncKeysTakeBack => 'Odzyskaj moje konto';

  @override
  String get syncKeysTakeBackBody =>
      'Ten telefon ma Twoje klucze sprzed rozpoczęcia od nowa. Odzyskanie sprawi, że znów będą kluczami Twojego konta. Wszystkie Twoje inne telefony przestaną synchronizować, dopóki ich ponownie nie zatwierdzisz, a to, co telefony skonfigurowane po rozpoczęciu od nowa zsynchronizowały od tamtej pory, nie otworzy się tutaj. Może pojawić się prośba o ponowne zalogowanie, a potem utworzysz nowy kod odzyskiwania.';

  @override
  String get syncKeysTakeBackNo =>
      'Ten telefon nie może odzyskać Twojego konta. Użyj innego swojego telefonu, który synchronizował wcześniej, albo kodu odzyskiwania.';

  @override
  String get syncKeysStartOver => 'Zacznij od nowa';

  @override
  String get syncKeysStartOverFirst =>
      'Czy masz jeszcze kod odzyskiwania albo inny telefon ze swoimi danymi? Spróbuj najpierw tego; może otworzyć Twoje dane bez zaczynania od nowa.';

  @override
  String get syncKeysStartOverBody =>
      'Jeśli zaczniesz od nowa, wszystko, co dotąd zsynchronizowano, pozostanie zablokowane: nie da się tego otworzyć na tym telefonie i nikt nie otworzy tego za Ciebie, nawet my. Dane na tym telefonie zostają. Twoje inne telefony przestaną synchronizować, dopóki ich ponownie nie zatwierdzisz.';

  @override
  String get syncKeysStartOverAgree =>
      'Rozumiem, że moich wcześniej zsynchronizowanych danych nie da się tu otworzyć.';

  @override
  String get syncKeysStartedOverDone =>
      'Synchronizacja zaczęta od nowa. Utwórz teraz nowy kod odzyskiwania.';

  @override
  String get syncKeysSetAside => 'Użyj klucza mojego konta';

  @override
  String get syncKeysSetAsideBody =>
      'Klucz tego telefonu zostanie odłożony, nie usunięty. Potem zatwierdź ten telefon na innym swoim telefonie albo wpisz kod odzyskiwania.';

  @override
  String get syncKeysPairWaiting =>
      'Na telefonie, który już synchronizuje, otwórz Ustawienia, Klucze szyfrowanej synchronizacji, Dodaj telefon. Nie zamykaj tego ekranu.';

  @override
  String get syncKeysPairCompare =>
      'Twój drugi telefon pokazuje teraz kod. Zgódź się tam tylko wtedy, gdy jest taki sam jak ten:';

  @override
  String get syncKeysPaired =>
      'Ten telefon otwiera teraz Twoje zsynchronizowane dane.';

  @override
  String get syncKeysAddWaiting =>
      'Oczekiwanie na nowy telefon. Nie zamykaj tego ekranu.';

  @override
  String get syncKeysAddNone =>
      'Żaden telefon teraz nie prosi. Na nowym telefonie zaloguj się i wybierz „Zatwierdź ten telefon na moim drugim telefonie”.';

  @override
  String get syncKeysAddWho =>
      'Te telefony proszą o otwarcie Twoich zsynchronizowanych danych. Wybierz jeden tylko wtedy, gdy prośba wyszła przed chwilą od Ciebie, z telefonu, który trzymasz w ręku:';

  @override
  String get syncKeysLookAgain => 'Sprawdź ponownie';

  @override
  String get syncKeysSameCode => 'Ten sam kod, dodaj ten telefon';

  @override
  String get syncKeysNotSame => 'Kody się różnią';

  @override
  String get syncKeysAdded =>
      'Nowy telefon został dodany. Od teraz synchronizuje.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '„$device” prosi o otwarcie Twoich zsynchronizowanych danych. Zgódź się tylko wtedy, gdy prośba wyszła przed chwilą od Ciebie, z telefonu, który trzymasz w ręku, i pokazuje on ten sam kod: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Jeśli to nie Ty, zmień hasło i nie zatwierdzaj żadnego telefonu, którego nie znasz.';

  @override
  String get syncKeysNotYouApple =>
      'Jeśli to nie Ty, zabezpiecz swoje konto Apple, na przykład ustawiając tam nowe hasło, i nie zatwierdzaj żadnego telefonu, którego nie znasz.';

  @override
  String get syncKeysNotYouGoogle =>
      'Jeśli to nie Ty, zabezpiecz swoje konto Google, na przykład ustawiając tam nowe hasło, i nie zatwierdzaj żadnego telefonu, którego nie znasz.';

  @override
  String get syncKeysNotYouOther =>
      'Jeśli to nie Ty, zabezpiecz swój sposób logowania i nie zatwierdzaj żadnego telefonu, którego nie znasz.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Ten telefon już otwiera Twoje zsynchronizowane dane. Nie trzeba niczego zaczynać od nowa.';

  @override
  String get syncKeysStartOverNothing =>
      'Nie ma jeszcze szyfrowanej synchronizacji, którą można zacząć od nowa.';

  @override
  String get syncKeysStartOverRaced =>
      'Inny telefon zmienił Twoje klucze w tej samej chwili. Tutaj nic nie zostało zmienione. Wróć i sprawdź ponownie.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Ten telefon nadal otwiera to, co zsynchronizowano, gdy był używany. Jeśli zaczniesz od nowa, to, co Twoje inne telefony zsynchronizowały po tym, jak ten telefon przestał synchronizować, pozostanie zablokowane: nie da się tego otworzyć na tym telefonie i nikt nie otworzy tego za Ciebie, nawet my. Twoje inne telefony przestaną synchronizować, dopóki ich ponownie nie zatwierdzisz.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Rozumiem, że danych, które moje inne telefony zsynchronizowały później, nie da się tu otworzyć.';

  @override
  String get syncKeysPairDiffer =>
      'Jeśli kody nie są takie same, niczego nie zatwierdzaj na drugim telefonie i zacznij tutaj jeszcze raz.';

  @override
  String get syncKeysStartAgain => 'Zacznij jeszcze raz';

  @override
  String get syncKeysNotSameNext =>
      'Na nowym telefonie dotknij „Zacznij jeszcze raz”, a potem wybierz go tutaj ponownie.';

  @override
  String get syncKeysChanged =>
      'W międzyczasie zmieniło się Twoje konto albo ten telefon. Sprawdź ponownie, zanim spróbujesz jeszcze raz.';

  @override
  String get searchClearTooltip => 'Wyczyść wyszukiwanie';

  @override
  String get zReportPhotoRemove => 'Usuń zdjęcie';

  @override
  String get healthReadNoneHere =>
      'Ten telefon nie może podać żadnego z tych typów danych zdrowotnych.';

  @override
  String get startSimpleIntro =>
      'Zacznij od opowiedzenia o swoim dniu na czacie. Im dłużej korzystasz z aplikacji, tym więcej pojawi się tutaj.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kolejnego obszaru pojawi się tutaj, gdy zaczniesz z niego korzystać',
      many:
          '$count kolejnych obszarów pojawi się tutaj, gdy zaczniesz z nich korzystać',
      few:
          '$count kolejne obszary pojawią się tutaj, gdy zaczniesz z nich korzystać',
      one: '1 kolejny obszar pojawi się tutaj, gdy zaczniesz z niego korzystać',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Pokaż pełny ekran startowy';

  @override
  String get startShowSimple => 'Użyj prostszego ekranu startowego';

  @override
  String get correctionValueGone => 'wpis, którego już nie ma';

  @override
  String get ritualTitleMorning => 'Twój poranek';

  @override
  String get ritualTitleEvening => 'Twój wieczór';

  @override
  String get ritualCardStart =>
      'Kilka krótkich pytań, po jednym na każdy obszar, z którego korzystasz.';

  @override
  String get ritualCardContinue => 'Kontynuuj od miejsca, w którym przerwano.';

  @override
  String get ritualQuestionSleep => 'Jak minęła noc?';

  @override
  String get ritualQuestionIntention =>
      'Co jest dziś dla Ciebie najważniejsze?';

  @override
  String get ritualQuestionMood => 'Jak się dziś wieczorem czujesz?';

  @override
  String get ritualQuestionSpend => 'Jakieś wydatki lub płatności?';

  @override
  String get ritualQuestionLearn =>
      'Coś nowego, czego udało się nauczyć, albo coś, czego chcesz się nauczyć?';

  @override
  String get ritualQuestionDone => 'Co udało się dziś zrobić?';

  @override
  String get ritualQuestionVehicle =>
      'Coś w sprawie pojazdu, na przykład paliwo lub serwis?';

  @override
  String get ritualQuestionOpen => 'Coś do zapisania?';

  @override
  String ritualStep(int current, int total) {
    return 'Pytanie $current z $total';
  }

  @override
  String get ritualAnswerHint => 'Twoja odpowiedź';

  @override
  String get ritualSend => 'Wyślij';

  @override
  String get ritualSkip => 'Pomiń';

  @override
  String get ritualNotToday => 'Nie dziś';

  @override
  String get ritualDoneMorning => 'To wszystko na ten poranek.';

  @override
  String get ritualDoneEvening => 'To wszystko na ten wieczór.';

  @override
  String get ritualNothingTaken =>
      'Nie ma tu nic do zapisania. Możesz o tym napisać na czacie w dowolnej chwili.';

  @override
  String get ritualSettled => 'Na razie nie ma więcej pytań.';

  @override
  String get ritualSkipped => 'Dobrze. Do następnego razu.';

  @override
  String get ritualIsOff => 'Pytania poranne i wieczorne są wyłączone.';

  @override
  String get ritualEnded =>
      'Ten rytuał otwarto jakiś czas temu, więc nie przyjmuje już odpowiedzi.';

  @override
  String get ritualOtherAccount =>
      'Teraz jest zalogowane inne konto, więc nic nie zostanie tu zapisane.';

  @override
  String ritualDayNote(String day) {
    return 'Te odpowiedzi trafią do dnia $day.';
  }

  @override
  String get ritualTurnOff => 'Wyłącz';

  @override
  String get ritualTurnOn => 'Włącz';

  @override
  String get ritualOffSaid =>
      'Pytania poranne i wieczorne są wyłączone. Możesz je włączyć w Ustawieniach.';

  @override
  String get ritualChoiceNotKept =>
      'Nie udało się zapisać tego wyboru. Spróbuj ponownie.';

  @override
  String get ritualBackToToday => 'Wróć do Dziś';

  @override
  String get ritualSettingsTitle => 'Pytania poranne i wieczorne';

  @override
  String get ritualSettingsSub =>
      'Kilka krótkich pytań w Dziś, rano i wieczorem. Pominięcie jest zawsze w porządku.';

  @override
  String get settingsNoticesTitle => 'Powiadomienia';

  @override
  String get settingsNoticesSub =>
      'Ustawione przypomnienia przychodzą o swojej porze. Sam z siebie LifeOS pisze najwyżej trzy razy w tygodniu i nie w nocy. Wyłączone: nic nie przychodzi.';

  @override
  String get settingsNoticesBlocked =>
      'Telefon nie pozwala na powiadomienia z LifeOS. Możesz to zmienić w ustawieniach telefonu.';

  @override
  String get startShowRiver => 'Pokaż rzekę dnia';

  @override
  String get healthNeedsSignIn =>
      'Najpierw się zaloguj. Zgoda na dane o zdrowiu należy do Twojego konta; bez konta o nic nie pytamy i niczego nie odczytujemy.';

  @override
  String healthNeedsPermission(String source) {
    return 'Najpierw zezwól na dane o zdrowiu w LifeOS. Potem $source zapyta, co można odczytać.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source nie działa na tym telefonie. Nadal możesz opowiedzieć LifeOS o swoim śnie i treningach.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source: brak instalacji lub potrzebna aktualizacja. Zrób to najpierw, a potem spróbuj ponownie.';
  }

  @override
  String get healthStoreGet => 'Otwórz sklep';

  @override
  String healthSheetFailed(String source) {
    return 'Ekran uprawnień $source się nie otworzył. Niczego nie odczytano.';
  }

  @override
  String get importPickerFailed =>
      'Nie udało się otworzyć okna plików lub samego pliku. Niczego nie zmieniono. Spróbuj ponownie lub wybierz inny plik.';

  @override
  String get confirmSwitchTitle => 'Pytaj przed zapisaniem';

  @override
  String get confirmSwitchSub =>
      'Gdy wyłączone, jasny nowy wydatek wpisany na czacie jest zapisywany od razu, z oznaczeniem „Zapisano bez pytania”, i można go cofnąć. O wszystko inne aplikacja nadal pyta.';

  @override
  String get confirmSwitchCardOff => 'Zapisuj jasne wydatki bez pytania';

  @override
  String get confirmSwitchCardOn => 'Znów pytaj przed zapisaniem';

  @override
  String get confirmSwitchSaidOff =>
      'Od teraz zapisuję jasny nowy wydatek bez pytania. Możesz go cofnąć, a o wszystko inne nadal pytam. Aby to zmienić, napisz „pytaj przed zapisaniem”.';

  @override
  String get confirmSwitchSaidOn => 'Pytam przed zapisaniem.';

  @override
  String get openChoiceTitle => 'Wybór czeka';

  @override
  String openChoiceLastCommon(String value) {
    return 'Ostatnia wspólna wartość: $value';
  }

  @override
  String get openChoiceNoCommon => 'Nie ma jeszcze wspólnej wartości';

  @override
  String get openChoiceKeepBoth => 'Zachowaj oba';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wpisów, w których czeka wybór: $_temp0; suma używa ostatniej wspólnej wartości';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      one: '$count',
    );
    return 'Liczba wpisów poza sumą: $_temp0; brak wspólnej wartości';
  }

  @override
  String get recordFieldDirection => 'Kierunek';

  @override
  String get recordFieldTxType => 'Rodzaj transakcji';

  @override
  String get recordFieldAvgPrice => 'Średnia cena';

  @override
  String get recordFieldOdometerKm => 'Licznik kilometrów (km)';

  @override
  String get recordFieldEnergyKwh => 'Energia (kWh)';

  @override
  String get recordFieldSets => 'Serie';

  @override
  String get recordFieldReps => 'Powtórzenia';

  @override
  String get recordFieldAvgHeartRate => 'Średnie tętno';

  @override
  String get recordFieldMaxHeartRate => 'Najwyższe tętno';

  @override
  String get recordFieldHrZoneMinutes => 'Minuty w strefach tętna';

  @override
  String get recordFieldDistanceKm => 'Dystans (km)';

  @override
  String get recordFieldZoneMinutes => 'Minuty w strefach';

  @override
  String get recordFieldSodiumMg => 'Sód (mg)';

  @override
  String get recordFieldPotassiumMg => 'Potas (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnez (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Żelazo (mg)';

  @override
  String get recordFieldVitB12Mcg => 'Witamina B12 (µg)';

  @override
  String get recordFieldVitDIu => 'Witamina D (IU)';

  @override
  String get recordFieldZincMg => 'Cynk (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Ładunek glikemiczny';

  @override
  String get recordFieldPortionGrams => 'Porcja (g)';

  @override
  String get recordFieldLeftArmCm => 'Lewe ramię (cm)';

  @override
  String get recordFieldRightArmCm => 'Prawe ramię (cm)';

  @override
  String get recordFieldLeftThighCm => 'Lewe udo (cm)';

  @override
  String get recordFieldRightThighCm => 'Prawe udo (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Lewa łydka (cm)';

  @override
  String get recordFieldRightCalfCm => 'Prawa łydka (cm)';

  @override
  String get recordFieldShouldersCm => 'Barki (cm)';

  @override
  String get recordFieldLabName => 'Laboratorium';

  @override
  String get recordFieldBurnoutScore => 'Wynik wypalenia';

  @override
  String get recordFieldMentalClarity => 'Jasność umysłu';

  @override
  String get recordFieldDeepWorkHours => 'Praca głęboka (godziny)';

  @override
  String get recordFieldBreathworkMinutes => 'Ćwiczenia oddechowe (min)';

  @override
  String get recordFieldIntakeTiming => 'Pora przyjmowania';

  @override
  String get recordFieldScheduledTimes => 'Zaplanowane godziny';

  @override
  String get recordFieldIsCyclic => 'Przyjmowane cyklicznie';

  @override
  String get recordFieldCycleDaysOn => 'Dni przyjmowania';

  @override
  String get recordFieldCycleDaysOff => 'Dni przerwy';

  @override
  String get recordFieldScheduledTime => 'Zaplanowana godzina';

  @override
  String get recordFieldIsTaken => 'Przyjęto';

  @override
  String get recordFieldCompletedDaysJson => 'Ukończone dni';

  @override
  String get recordFieldScore => 'Wynik';
}
