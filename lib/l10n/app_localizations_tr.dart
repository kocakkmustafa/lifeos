// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'Gizlilik bildirimi';

  @override
  String get pendingWithdrawalBannerClosed =>
      'Bazı izinler güvenliğin için kapatıldı.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'Bazı izinleri kapatma işlemini tamamlayamadık, bu yüzden yeniden denemeyi durdurduk.';

  @override
  String get pendingWithdrawalBannerOk => 'Tamam';

  @override
  String get pendingWithdrawalBannerReopen => 'İzinleri yeniden aç';

  @override
  String get bloodCatalogRangeTitle => 'Bu aralıklar hakkında';

  @override
  String get bloodCatalogRangeBody =>
      'Bunlar katalog aralıklarıdır; laboratuvar raporundaki aralıklar değildir. Kendi raporundaki birimleri ve referans aralığını kontrol et.';

  @override
  String get bloodCatalogReviewTitle => 'Sonuçlarını değerlendir';

  @override
  String get bloodCatalogReviewBody =>
      'Bu aralıkların içinde veya dışında bir değer, tek başına tanı koyamaz veya bir hastalığı dışlayamaz. Sonuçlarını bir hekimle değerlendir.';

  @override
  String get bloodCatalogUrgentNotice =>
      'Bu ekran acil durum değerlendirmesi yapmaz. Acil belirtiler için acil tıbbi yardım al.';

  @override
  String get lifeGratitudeGuidance =>
      'Satırları boş bırakabilirsin. Hazır olduğunda kaydet.';

  @override
  String get lifeBreathingGuidance =>
      'Bir ritim seç ve zamanlayıcıyı takip et. İstediğin zaman duraklatabilirsin.';

  @override
  String get settingsMentorSampleLabel => 'ÖRNEK ÜSLUP';

  @override
  String get settingsMentorCalmSample1 =>
      'Bugün sana uygun gelen küçük bir adım seç.';

  @override
  String get settingsMentorCalmSample2 =>
      'Planından vazgeçmeden onu değiştirebilirsin.';

  @override
  String get settingsMentorToughSample1 =>
      'Sıradaki adımını seç ve ne zaman yapacağına karar ver.';

  @override
  String get settingsMentorToughSample2 =>
      'Planı netleştir: ne, ne zaman ve nerede?';

  @override
  String get settingsMentorStoicSample1 =>
      'Bugün etkileyebildiğin şeylere odaklan.';

  @override
  String get settingsMentorStoicSample2 =>
      'Kontrolündeki bir sonraki adıma dön.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'Bu kategoride henüz kayıtlı not yok.';

  @override
  String get settingsMemoryEmpty =>
      'Henüz kayıtlı not yok. Bir tercihi veya ayrıntıyı hatırlamak için yukarıdan not ekle.';

  @override
  String get settingsMemoryExamples =>
      'Örnek: “Sabah egzersizini tercih ederim” veya “En iyi sessiz bir odada çalışırım”.';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'Eklenme: $date';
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
    return 'UYKU ÖLÇÜMLERİ — NASIL HESAPLANIYOR\n\n1) Yatakta Geçen Süre (TIB)\n   = Kalkış saati − Yatış saati\n   = $wakeTime − $bedTime\n   = $tibMinutes dk  (${tibHours}sa)\n\n2) Toplam Uyku Süresi (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes dk  (${tstHours}sa)\n\n3) Uyku Verimliliği (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = %$efficiencyPercent\n\nTanımlar\n  SOL  = Uykuya dalma gecikmesi (uykuya dalmak için geçen süre)\n  WASO = Uyku başladıktan sonraki uyanıklık (gece boyunca uyanık kalınan süre)\n\nRef: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => 'Saat 07:00 — günün başında dene';

  @override
  String get routinesSuggestMindRationale =>
      'Sabahına uyan sakin bir zaman dene.';

  @override
  String get routinesSuggestSleepHeadline => 'Saat 22:00 — yatış öncesi 1 saat';

  @override
  String get routinesSuggestSleepRationale =>
      'Sana uyan, yatmadan önce düzenli bir zaman seç.';

  @override
  String get routinesSuggestMovementHeadline =>
      'Saat 17:30 — geç öğleden sonra';

  @override
  String get routinesSuggestMovementRationale =>
      'Bu saati dene ve programına göre ayarla.';

  @override
  String get routinesSuggestNutritionHeadline =>
      'Saat 08:00 — kahvaltıya bağla';

  @override
  String get routinesSuggestNutritionRationale =>
      'Rutinini hatırlamak için kahvaltıyı bir işaret olarak kullan.';

  @override
  String get routinesSuggestFocusHeadline =>
      'Saat 09:30 — sabahın derin iş bloğu';

  @override
  String get routinesSuggestFocusRationale =>
      'Gününe uyan bir odaklanma aralığı ayır.';

  @override
  String get rutinStringsRoutinesTitle => 'Rutinlerim';

  @override
  String get rutinStringsRoutineScreenTitle => 'Rutin';

  @override
  String get rutinStringsRoutinesTodayLabel => 'Bugün';

  @override
  String get rutinStringsRoutinesTodayCaption => 'rutin tamamlandı';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'Bugün için rutin yok';

  @override
  String get rutinStringsRoutineDoneToday => 'Bugün tamam';

  @override
  String get rutinStringsRoutineWaitingToday => 'Bugün bekliyor';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'son 7 gün $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'Bugün tamamla';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '$name rutinini bugün tamamla';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'Tamamlandı';

  @override
  String get rutinStringsRoutinesInsightsLink => 'Rutin içgörüleri';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'Henüz rutin yok';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'Kayıtlı bir rutinin yok. Rutinlerin oluştuğunda burada listelenir.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'rutin';

  @override
  String get rutinStringsInsightsTitle => 'Rutin içgörüleri';

  @override
  String get rutinStringsInsightsConsistency => 'Tutarlılık';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'son 30 gün, rutin başına ortalama';

  @override
  String get rutinStringsInsightsStatActive => 'Aktif rutin';

  @override
  String get rutinStringsInsightsStatLast30 => 'Son 30 gün';

  @override
  String get rutinStringsInsightsStatTotal => 'Toplam';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Son 30 günde en çok tamamladığın rutin: $name ($_temp0 gün).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'En çok tamamlama yaptığın gün: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'Alanlara göre';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 tamamlama · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'Sağlık verisi';

  @override
  String get rutinStringsRoutineStreakCaption => 'günlük seri';

  @override
  String get rutinStringsRoutineLongest => 'En uzun';

  @override
  String get rutinStringsRoutineStrength => 'Alışkanlık gücü';

  @override
  String get rutinStringsRoutineLast30 => 'Son 30 gün';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n gün';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'Esnek gün kullanıldı, seri sürüyor.';

  @override
  String get rutinStringsRoutineTodayTitle => 'Bugün';

  @override
  String get rutinStringsRoutineDetailsTitle => 'Ayrıntılar';

  @override
  String get rutinStringsRoutineKvArea => 'Alan';

  @override
  String get rutinStringsRoutineKvFrequency => 'Sıklık';

  @override
  String get rutinStringsRoutineKvStreakType => 'Seri türü';

  @override
  String get rutinStringsRoutineKvCritical => 'Önemli';

  @override
  String get rutinStringsRoutineKvReminder => 'Hatırlatma';

  @override
  String get rutinStringsRoutineKvTracking => 'Takip';

  @override
  String get rutinStringsRoutineKvIdentity => 'Kimlik cümlesi';

  @override
  String get rutinStringsRoutineKvTemplate => 'Şablon kaynağı';

  @override
  String get rutinStringsRoutineYes => 'Evet';

  @override
  String get rutinStringsHeatmapTitle => 'Son 12 hafta';

  @override
  String get rutinStringsHeatmapLegendDone => 'Tamam';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'Atlandı';

  @override
  String get rutinStringsHeatmapLegendNone => 'Kayıt yok';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done',
      one: '$done',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return 'Son 12 haftada $_temp0 gün tamam, $_temp1 gün atlandı.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'tamam';

  @override
  String get rutinStringsHeatmapStateSkipped => 'atlandı';

  @override
  String get rutinStringsHeatmapStateNone => 'kayıt yok';

  @override
  String get rutinStringsWeeklyTitle => 'Haftalık tamamlama';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'Haftalık tamamlanan gün sayısı: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best',
      one: '$best',
    );
    return 'Son 12 haftada toplam $_temp0 gün tamam. En yüksek hafta: $_temp1 gün.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'Bu dönemde tamamlanan gün yok.';

  @override
  String get rutinStringsRoutineNotesTitle => 'Notlar';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'Pazar 20:00 — haftalık değerlendirme';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'Mali durumunu değerlendirmek için haftalık bir zaman ayır.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'Saat 07:30 önerisi';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'Gününe uyan düzenli bir zaman seç.';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'Haftalık değerlendirme düşün';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'Haftalık bir program dene ve ihtiyacına göre ayarla.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      'Saat 09:00 — sabah odak penceresi';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'Programına uyan bir çalışma zamanı seç.';

  @override
  String get financeMerchantLabel => 'İşletme';

  @override
  String get lifeJournalTemplatesSub =>
      'Şükran, Stoacı günlük, Sabah Sayfaları';

  @override
  String get brainInsightsRecordedData => 'KAYDEDİLEN VERİLER';

  @override
  String get nightThemeSystem => 'Sistem';

  @override
  String get nightThemeLight => 'Açık';

  @override
  String get nightThemeDark => 'Koyu';

  @override
  String get nightThemeHelp => 'Sistem, cihazının görünümünü takip eder.';

  @override
  String get ageGateTitle => 'Başlamadan önce';

  @override
  String get ageGateIntro =>
      'Doğum yılını ve ayını söyle. Bu kontrolün yalnız sonucunu saklarız, doğum tarihini asla.';

  @override
  String get ageGateYearLabel => 'Doğum yılı';

  @override
  String get ageGateMonthLabel => 'Doğum ayı';

  @override
  String get ageGateContinue => 'Devam';

  @override
  String get ageGateLockedTitle => 'LifeOS şu an senin için uygun değil';

  @override
  String get ageGateLockedBody =>
      'Dürüst olduğun için teşekkürler. LifeOS yetişkinler için yapıldı, bu yüzden uygulamayı senin için açamıyoruz. Bu cihazdaki hiçbir şey silinmedi ve verilerini istediğin zaman dışa aktarabilirsin.';

  @override
  String get ageGateExportData => 'Verilerimi dışa aktar';

  @override
  String get health => 'Sağlık';

  @override
  String get finance => 'Finans';

  @override
  String get education => 'Eğitim';

  @override
  String get life => 'Yaşam';

  @override
  String get profile => 'Profil';

  @override
  String get steps => 'Adımlar';

  @override
  String get sleep => 'Uyku';

  @override
  String get heartRate => 'Nabız';

  @override
  String get weight => 'Kilo';

  @override
  String get budget => 'Bütçe';

  @override
  String get goals => 'Hedefler';

  @override
  String get journal => 'Günlük';

  @override
  String get vehicle => 'Araç';

  @override
  String get today => 'Bugün';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get add => 'Ekle';

  @override
  String get search => 'Ara';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get error => 'Hata';

  @override
  String get success => 'Başarılı';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get version => 'Sürüm';

  @override
  String get calories => 'Kalori';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Karbonhidrat';

  @override
  String get fat => 'Yağ';

  @override
  String get fiber => 'Lif';

  @override
  String get water => 'Su';

  @override
  String get medicalDisclaimerTitle => 'Tıbbi Sorumluluk Reddi';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS, kişisel sağlık metriklerini takip etmen için tasarlanmış bir araçtır. Uygulama; tanı koymak, hastalık tedavi etmek veya tıbbi öneri sunmak için tasarlanmamıştır. Uygulamadaki veriler ve içgörüler, bir hekimin yerine geçmez.\n\nSağlığınla ilgili bir kararı yalnızca LifeOS verisine dayanarak alma. Herhangi bir semptom, ilaç veya tedavi konusunda mutlaka yetkili bir sağlık uzmanıyla görüş.\n\nAcil bir durumda bulunduğun bölgenin acil yardım numarasını hemen ara.\n\nLifeOS kullanımı, bu sorumluluk reddini kabul ettiğin anlamına gelir.';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'Okudum ve kabul ediyorum';

  @override
  String get medicalDisclaimerAcceptButton => 'Devam et';

  @override
  String get medicalDisclaimerCloseButton => 'Kapat';

  @override
  String get close => 'Kapat';

  @override
  String get restorePurchases => 'Geri Yükle';

  @override
  String get restoreCompleted =>
      'Geri yükleme istendi. Erişim, satın alma doğrulandıktan sonra görünür. Bir değişiklik olmazsa mağazada kullandığın hesabı kontrol et.';

  @override
  String get subscriptionActivated => 'Aboneliğin başarıyla aktifleşti.';

  @override
  String get addVehicle => 'Araç Ekle';

  @override
  String get invalidNumber => 'Lütfen geçerli bir sayı gir';

  @override
  String get biologicalAge => 'Biyolojik Yaş';

  @override
  String get brainTopBarLabel => 'Beyin';

  @override
  String get brainCrossPatternsHero => 'Çapraz örüntüler.';

  @override
  String get appFailureDetailsLabel => 'Ayrıntı';

  @override
  String get brainAskSectionLabel => 'BEYNE SOR';

  @override
  String get brainAskHelper =>
      'Kendi yaşam verine dayalı bir soru sor — örn. \"en iyi uyuduğum günlerde ne yapıyorum?\"';

  @override
  String get brainAskThinking => 'Beyin düşünüyor…';

  @override
  String get brainAskButton => 'Beyne sor';

  @override
  String get brainDisclaimerShort =>
      'Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.';

  @override
  String get brainInsightsEmpty =>
      'Henüz örüntü yok. Analiz için aynı günlerde kaydedilmiş en az 14 günlük ortak veri gerekir; örneğin ruh hâli ve uyku. Yeterli veri olsa da örüntü bulunması garanti edilmez.';

  @override
  String get brainInsightsEmptyCta => 'Şablonla başla';

  @override
  String get brainInsightActionCta => 'Bunu rutine çevir';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong',
      one: '$strong',
    );
    return '$_temp0 ilişki yakaladım — $_temp1 güçlü işaret. Hangisine bakmak istersin?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'Tümü · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'Güçlü · $count';
  }

  @override
  String get brainNoStrongInFilter => 'Bu filtrede güçlü örüntü yok.';

  @override
  String get brainCorrelationFootnote =>
      'Örüntüler korelasyondur. Güç ≥ 0.85 güçlü · 0.60–0.85 olası · en az 14 ortak gün. Nedensellik ima etmez — birlikte değişen sinyallerdir.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '\"$a\" yükseldikçe \"$b\" değeri de yükselme eğiliminde.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '\"$a\" yükseldikçe \"$b\" düşme eğiliminde.';
  }

  @override
  String get brainVerdictStrong => 'güçlü';

  @override
  String get brainVerdictCandidate => 'olası';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 ortak günde ölçüldü (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'Pencere: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'Korelasyon, nedensellik değil — teşhis değil, izlemeye değer bir sinyal.';

  @override
  String get brainInsightConfHigh => 'Yüksek güven';

  @override
  String get brainInsightConfMedium => 'Orta güven';

  @override
  String get brainInsightConfLow => 'Düşük güven';

  @override
  String get brainInsightConfUncertain => 'Belirsiz';

  @override
  String get periodSummaryTitle => 'Dönem özeti';

  @override
  String get periodSummaryComputedNote =>
      'Bu cihazda kayıtlarından hesaplandı.';

  @override
  String get periodSummaryWeek => 'Bu hafta';

  @override
  String get periodSummaryMonth => 'Bu ay';

  @override
  String get periodSummaryWeekSoFar =>
      'Bu hafta şimdiye kadar; geçen haftanın aynı süresiyle kıyaslandı.';

  @override
  String get periodSummaryMonthSoFar =>
      'Bu ay şimdiye kadar; geçen ayın aynı süresiyle kıyaslandı.';

  @override
  String get periodSummaryEmpty => 'Bu dönemde bu alanda henüz kayıt yok.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '1 kayıt',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günde',
      one: '1 günde',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'Ortalama $mean (en düşük $min, en yüksek $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'Tek değer: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt olmadı diye işaretli, 0 sayıldı',
      one: '1 kayıt olmadı diye işaretli, 0 sayıldı',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'Bu dönemde kayıt yok';

  @override
  String periodSummaryPrevious(String records) {
    return 'Önceki dönem: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'Önceki dönemde kayıt yok; kıyas yapılmadı.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'Ortalama farkı: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'Ortalama değişmedi';

  @override
  String get periodSummaryMeanTooLittle =>
      'Ortalamaları kıyaslamak için değer az.';

  @override
  String get periodSummaryMeanNotComparable => 'Ortalamalar kıyaslanamadı.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '1 kayıt',
    );
    return 'Kaynaklar: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt daha listelenmedi',
      one: '1 kayıt daha listelenmedi',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'olmadı';

  @override
  String get periodSummaryHiddenNote =>
      'Hafıza ayarlarında kapalı kategorideki alanlar burada gösterilmez.';

  @override
  String get periodSummaryNearZero => 'neredeyse 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 gün veri';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Yetersiz veri ($_temp0 gün) — ilişki iddia edilmez';
  }

  @override
  String get brainInsightConfNotCausationShort => 'İlişki, neden değil';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return '\"$a\" değerinin yüksek olduğu günün ertesinde \"$b\" değeri de yüksek olma eğiliminde.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return '\"$a\" yüksek olan günün ertesinde \"$b\" düşük olma eğiliminde.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r için %95 aralığı: $low ile $high arası.';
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
    return '\"$a\" yüksek günler (n=$highDays): \"$b\" ortalaması $highMean · düşük günler (n=$lowDays): $lowMean.';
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
    return '\"$a\" yüksek günlerin ertesi (n=$highDays): \"$b\" ortalaması $highMean · düşük günlerin ertesi (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '\"$a\" değerinin yüksek olduğu günden $_temp0 gün sonra \"$b\" değeri de yüksek olma eğiliminde.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '\"$a\" yüksek olan günden $_temp0 gün sonra \"$b\" düşük olma eğiliminde.';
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
      other: '$days',
      one: '$days',
    );
    return '\"$a\" yüksek günlerden $_temp0 gün sonra (n=$highDays): \"$b\" ortalaması $highMean · düşük günlerden $days gün sonra (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": henüz yeterli ortak gün yok — gereken ek gün: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS kilitli';

  @override
  String get appLockSubtitle => 'Devam etmek için kilidi aç.';

  @override
  String get appLockUnlock => 'Kilidi aç';

  @override
  String get appLockReason => 'Verilerini görmek için LifeOS kilidini aç';

  @override
  String get appLockUnavailable =>
      'Uygulama kilidini kullanmak için Face ID, Touch ID, parmak izi ya da cihaz parolası ayarla.';

  @override
  String get appLockSettingTitle => 'Uygulama kilidi';

  @override
  String get appLockSettingSub =>
      'LifeOS açılırken Face ID, parmak izi ya da cihaz parolası iste.';

  @override
  String get brainStreakForgivenessNote =>
      'Bir günü kaçırmak alışkanlığı bozmaz — araştırmalar tek bir atlamanın süreci geriletmediğini gösteriyor. Kaldığın yerden devam et.';

  @override
  String get reengageChannelName => 'Nazik hatırlatmalar';

  @override
  String get reengageChannelDesc =>
      'İkinci benliğinin öğrendiklerine bakmak için nadir, nazik bir davet — asla dırdır değil.';

  @override
  String get earlyWindowTitle => 'İkinci hafta — en zor viraj';

  @override
  String get earlyWindowBody =>
      'Alışkanlıklar ortalama 66 günde oturur; çoğu kişi 2-3. haftada tökezler. Bir gün kaçırmak hiçbir şeyi geri almaz — küçük devamlar yeter.';

  @override
  String get reengageTitle => 'Sessiz bir hafta — sorun değil';

  @override
  String get reengageBody =>
      'İkinci benliğinin senin hakkında öğrendiklerine bakmak için 2 dakika yeter. Kayıt girmen şart değil.';

  @override
  String get routinesTodayCompleteAction => 'Tamamla';

  @override
  String get routinesSkipToday => 'Bugünü bilinçli atla';

  @override
  String get routinesSkipTodaySub =>
      'Serine ve gücüne dokunmaz — bu bir kaçırma değil, tercih.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '$name bugün atlandı — serin güvende.';
  }

  @override
  String get todayFreshStartKicker => 'TEMİZ SAYFA';

  @override
  String get todayFreshStartWeek =>
      'Yeni hafta — küçük bir şeye başlamak için iyi bir an.';

  @override
  String get todayFreshStartMonth =>
      'Yeni ay — küçük bir şeye başlamak için iyi bir an.';

  @override
  String get todayFreshStartCta => 'Programlara bak';

  @override
  String get todayFreshStartDismiss => 'Bugün değil';

  @override
  String get routinesStrengthLabel => 'ALIŞKANLIK GÜCÜ';

  @override
  String get routinesStrengthHint =>
      'Yakın günler daha ağır sayılır — kaçırma azaltır, asla sıfırlamaz.';

  @override
  String get settingsRowYourDataTitle => 'Verilerin hakkında';

  @override
  String get settingsRowYourDataSub =>
      'Nerede durur, AI ne görür, ne eşitlenir';

  @override
  String get yourDataTitle => 'Verilerin';

  @override
  String get yourDataHero => 'Yerel kayıt. Elle girişler çevrimdışı çalışır.';

  @override
  String get yourDataWhereTitle => 'NEREDE DURUYOR';

  @override
  String get yourDataWhereBody =>
      'LifeOS kayıtları bu cihazda tutar. Bulut eşitlemesini açarsan desteklenen takip kayıtları hesabına da gönderilir. Depolama koruması platforma ve depolama türüne bağlıdır.';

  @override
  String get yourDataAiTitle => 'AI NE GÖRÜYOR';

  @override
  String get yourDataAiBody =>
      'Çevrimiçi AI, her istek için ayrı onayda gösterilen metni ve gerekiyorsa yerel referans tarihini alır. Onayda sağlayıcı ve model belirtilir. Kayıt geçmişin, fotoğrafların ve sesin otomatik eklenmez. Manuel kayıt AI olmadan çevrimdışı çalışır.';

  @override
  String get yourDataSyncTitle => 'NE EŞİTLENİR — YALNIZ SEN AÇARSAN';

  @override
  String get yourDataSyncBody =>
      'Bulut eşitlemesi, oturum açılmış bir hesap için sen etkinleştirene kadar kapalıdır. Desteklenen takip öğelerini ve kayıtlarını kapsar; tüm alanların eksiksiz yedeği değildir. Eşitlemeyi veya dış veri kaynaklarını açmadan önce gizlilik ayrıntılarını incele.';

  @override
  String get yourDataProofTitle => 'KENDİN DOĞRULA';

  @override
  String get yourDataProofBody =>
      'Manuel kayıt ve kullanılabilir yerel içgörüler çevrimdışı çalışır. İsteğe bağlı çevrimiçi AI için bağlantı, kullanılabilir hizmet ve her istekte tam metin onayın gerekir. Bulut eşitlemesi ayrı bir seçimdir; AI kullanılamadığında manuel kayıt kullanılabilir.';

  @override
  String get yourDataYoursTitle => 'VERİ SENİN, GÖTÜREBİLİRSİN';

  @override
  String get yourDataBackupCta => 'Verini yedekle';

  @override
  String get yourDataPolicyCta => 'Gizlilik politikası';

  @override
  String get todayCaptureHint =>
      'Yaz gitsin: \"kahve 45, su 500, 8 saat uyudum\"';

  @override
  String get todayCaptureVoiceStart => 'Gününü anlat';

  @override
  String get todayCaptureVoiceStop => 'Durdur ve metni ekle';

  @override
  String get todayCaptureVoiceUnavailable =>
      'Sesli giriş bu cihazda ya da bu dilde kullanılamıyor. Yazarak girebilirsin.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıt eklendi';
  }

  @override
  String get captureSheetTitle => 'ŞUNU ANLADIM';

  @override
  String get captureSheetUnknown => 'anlaşılmadı — yazılmayacak';

  @override
  String get captureSheetUnknownLabel => 'Anlaşılmadı';

  @override
  String get captureSheetLowConfidence => 'kontrol et';

  @override
  String get captureSheetEdit => 'Değeri düzelt';

  @override
  String get captureSheetEditInvalid => 'Bu değer bu kayıt türüne uymuyor.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kaydı ekle';
  }

  @override
  String get captureSheetCancel => 'Vazgeç';

  @override
  String get captureTypeExpense => 'Harcama';

  @override
  String get captureTypeIncome => 'Gelir';

  @override
  String get captureTypeWater => 'Su';

  @override
  String get captureTypeSleep => 'Uyku';

  @override
  String get captureTypeCaffeine => 'Kafein';

  @override
  String get captureTypeWorkout => 'Egzersiz';

  @override
  String get captureTypeSteps => 'Adım';

  @override
  String get captureTypeMood => 'Ruh hâli';

  @override
  String get captureTypeBill => 'Fatura';

  @override
  String get captureTypeAppointment => 'Randevu';

  @override
  String get captureTypeWarranty => 'Garanti';

  @override
  String get captureTypeReceipt => 'Dekont / fiş';

  @override
  String get captureSheetDateNeeded => 'tarih gerekli';

  @override
  String get captureTwinTitle => 'Daha önce kaydedilmiş gibi';

  @override
  String get captureTwinBody =>
      'Buna çok benzer bir kayıt zaten var. Yine de eklensin mi?';

  @override
  String get captureTwinAdd => 'Yine de ekle';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count kayıt zaten vardı — atlandı';
  }

  @override
  String get financeDueTitle => 'VADESİ GELENLER';

  @override
  String get financeDueConfirm => 'Onayla';

  @override
  String get financeDueSkip => 'Atla';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title kaydedildi';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / yıl';
  }

  @override
  String get financeSubsDueBadge => 'vadesi geldi';

  @override
  String get financeSubKindSubscription => 'Abonelik';

  @override
  String get financeSubKindBill => 'Fatura';

  @override
  String get financeSubKindRent => 'Kira';

  @override
  String get financeSubKindSalary => 'Maaş';

  @override
  String get financeSubsFieldNextCharge => 'Sonraki vade (opsiyonel)';

  @override
  String get financeBudgetMethodFlat => 'Serbest';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'Sıfır bazlı';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'Atanmamış: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'Fazla atanan: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'Her kuruşun bir görevi var.';

  @override
  String get financeBudgetNoIncomeNote =>
      'Bu ay gelir kaydı yok — hedefler türetilemez; biz de uydurmuyoruz.';

  @override
  String get financeBudgetApply503020 => 'Gerçek gelire göre uygula';

  @override
  String get financeBudget503020Applied =>
      'Bu ayın gerçek gelirinden 3 zarf oluşturuldu';

  @override
  String get financeBudgetCatNeeds => 'İhtiyaçlar';

  @override
  String get financeBudgetCatWants => 'İstekler';

  @override
  String get financeBudgetCatSavings => 'Birikim';

  @override
  String get financeReflectTitle => 'HAFTALIK YANSIMA';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'Bu hafta $amount harcadın — başı $category çekti.';
  }

  @override
  String get financeReflectQuestion =>
      'Hangisi iyi hissettirdi, hangisi alışkanlıktı? Yargı yok — sadece fark etmek.';

  @override
  String get financeReflectCta => 'Kısa not al';

  @override
  String get financeReflectJournalTitle => 'Haftalık para yansıması';

  @override
  String get financeReflectSaved => 'Günlüğüne kaydedildi';

  @override
  String get financeDueNotifTitle => 'Vadesi gelen kayıt var';

  @override
  String get financeDueNotifBody =>
      'Finans ekranından onayla ya da atla — sensiz hiçbir şey yazılmaz.';

  @override
  String get financeReflectNotifTitle => '2 dakikalık para yansıması';

  @override
  String get financeReflectNotifBody =>
      'Hafta kapanıyor — nereye gittiğine kısa bir bakış.';

  @override
  String get brainInsightHideWrong => 'Yanlış · gizle';

  @override
  String get brainMiniChartInsufficient => 'yetersiz veri';

  @override
  String get brainAskFieldHint => 'Beynine bir soru sor…';

  @override
  String get brainAnswerNeedsModel =>
      'AI kullanılamıyor. Kayıtların ve yerel örüntülerin kullanılabilir.';

  @override
  String get brainAnswerRoleTag => 'BEYİN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Dayandığı $_temp0 hücre — yalnızca senin verin.';
  }

  @override
  String get brainSettingsTopBar => 'Beyin Ayarları';

  @override
  String get brainSettingsSubtitle =>
      'Beynin kullanılabilirliğini, yerel depolamayı ve gizlilik seçimlerini yönet.';

  @override
  String get brainSettingsPrivacySection => '🔒 GİZLİLİK';

  @override
  String get brainSettingsPreparing => 'Hazırlanıyor…';

  @override
  String get brainSettingsCycleSection => '🩸 REGL / DÖNGÜ TAKİBİ';

  @override
  String get brainSettingsCycleDesc =>
      'Tamamen cihazında kalır. Açarsan Bugün ekranında bir döngü kartı belirir; faz bilgisi ruh hâli/uyku ile birlikte içgörüye katılır.';

  @override
  String get brainSettingsOpenCycleTracking => 'Döngü takibini aç';

  @override
  String get brainSettingsCycleCardOpened =>
      'Bugün ekranında döngü kartı açıldı.';

  @override
  String get brainSettingsStatsSection => '📊 BEYİN İSTATİSTİĞİ';

  @override
  String get brainSettingsReportDesc =>
      'AI yanlış ya da uygunsuz bir şey mi söyledi? İşaretle — raporun bu cihazda gizli kalır.';

  @override
  String get aiReportTitle => 'AI yanıtını bildir';

  @override
  String get aiReportSubtitle =>
      'Yanlış ya da uygunsuz bir AI çıktısını işaretle. Raporun bu cihazda saklanır; istersen e-postayla destek ekibine de kendin gönderebilirsin.';

  @override
  String get aiReportReasonInaccurate => 'Yanlış';

  @override
  String get aiReportReasonInappropriate => 'Uygunsuz';

  @override
  String get aiReportReasonUnhelpful => 'Yararsız';

  @override
  String get aiReportReasonOther => 'Diğer';

  @override
  String get aiReportNoteHint => 'Detay ekle (isteğe bağlı)';

  @override
  String get aiReportSubmit => 'Raporu kaydet';

  @override
  String get aiReportSaved => 'Teşekkürler — raporun bu cihazda saklandı.';

  @override
  String get brainSettingsResetSection => '🗑 BEYNİ SIFIRLA';

  @override
  String get brainSettingsResetDesc =>
      'Beynindeki tüm bilgi hücrelerini kalıcı olarak siler. Geri alınamaz — dikkatli ol.';

  @override
  String get brainSettingsResetting => 'Sıfırlanıyor…';

  @override
  String get brainSettingsResetButton => 'Beyni sıfırla';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Beynin bu cihazda kalır; çevrimiçi AI\'a yalnız her istek için onayladığın metin gider. Öneriler bilgilendirme amaçlıdır; tıbbi tavsiye ya da yatırım tavsiyesi değildir.';

  @override
  String get brainSettingsDisclaimer =>
      'Beyin önerileri uygulamadaki mevcut bilgileri kullanır. Bilgilendirme amaçlıdır; teşhis veya yatırım tavsiyesi değildir.';

  @override
  String get brainSettingsPrivacyCard =>
      'Beyin kayıtları bu cihazda tutulur. Kayıtlar geçiciyse gösterilen uyarı dahil depolama durumu burada yer alır. İsteğe bağlı çevrimiçi AI yalnız her istekte onayladığın metni gönderir; bulut eşitlemesi ve dış veri kaynakları ayrı seçimlerdir.';

  @override
  String get brainStorageFallbackWarning =>
      'Şifreli beyin veritabanı bu cihazda açılamadı; beyin geçici bellekte çalışıyor: bu oturumda yazılanlar KAYDEDİLMİYOR ve uygulamayı kapatınca kaybolacak. Uygulamayı yeniden başlatmak genellikle sorunu çözer.';

  @override
  String get brainSettingsModelLabel => 'Model';

  @override
  String get brainSettingsTierLabel => 'Katman';

  @override
  String get brainSettingsStatusLabel => 'Durum';

  @override
  String get brainSettingsStatusLoaded => 'Yüklü';

  @override
  String get brainSettingsCapabilitiesLabel => 'Yetenekler';

  @override
  String get brainTierBasic => 'Temel (yalnız metin)';

  @override
  String get brainTierStandard => 'Standart (metin + RAG)';

  @override
  String get brainTierFull => 'Tam (çok modlu)';

  @override
  String get brainTierNone => 'Yok';

  @override
  String get brainCapabilityGenerate => 'Metin üretimi';

  @override
  String get brainCapabilityEmbed => 'Anlamsal arama';

  @override
  String get brainCapabilityFunctionCall => 'Yapılandırılmış çıkarım';

  @override
  String get brainCapabilityTranscribe => 'Sesi metne çevirme';

  @override
  String get brainCapabilityVision => 'Görsel anlama';

  @override
  String get brainSettingsCellCountEmpty =>
      'Beyninde henüz bilgi hücresi yok. \"Beyin Kurulumu\" ile tohumla ya da \"Z-Rapor\" ile gününü işle.';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Beyninde $_temp0 bilgi hücresi var.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'Model yüklenemedi. Kullanılabilir cihaz belleğini kontrol et. Yeni indirmeler ağ bağlantısı, indirme onayı ve doğrulanmış Hugging Face kimlik bilgisi gerektirir. Tekrar deneyebilirsin.';

  @override
  String get brainSettingsResetDone => 'Beynin sıfırlandı.';

  @override
  String get brainSettingsResetDialogBody =>
      'Beynindeki TÜM bilgi hücreleri (sağlık profili, hedefler, işlenen günler, çıkarılan örüntüler) kalıcı olarak silinir.';

  @override
  String get brainSettingsResetIrreversible => 'Bu işlem geri alınamaz.';

  @override
  String get brainSettingsCancel => 'İptal';

  @override
  String get brainSetupTopBar => 'Beyin Kurulumu';

  @override
  String get brainSetupTitle => 'Beynini tohumla';

  @override
  String get brainSetupSubtitle =>
      'Verdiğin bilgiler CİHAZINDA kalır; sana özel beynini oluşturur. Çevrimiçi AI isteklerine otomatik olarak eklenmez — isteğe bağlı AI yalnız her seferinde onayladığın metni gönderir. İstediğin kadarını paylaş, hepsi opsiyonel.';

  @override
  String get privacyHook3 =>
      'İsteğe bağlı çevrimiçi AI için bağlantı ve her istekte tam metin onayın gerekir. Onayda sağlayıcı ve model belirtilir. Manuel kayıtlar AI olmadan çalışır.';

  @override
  String get brainSetupHealthSection => '🩺 SAĞLIK PROFİLİ';

  @override
  String get brainSetupHealthDesc =>
      'Beynin önerilerini güvenli tutması için — eklediklerin teşhis değil, yalnızca bağlamdır.';

  @override
  String get brainSetupDiseasesLabel => 'Hastalıklar';

  @override
  String get brainSetupDiseasesHint => 'Örn. Tip 2 diyabet';

  @override
  String get brainSetupAllergiesLabel => 'Alerjiler';

  @override
  String get brainSetupAllergiesHint => 'Örn. Fıstık, polen';

  @override
  String get brainSetupMedicationsLabel => 'İlaçlar';

  @override
  String get brainSetupMedicationsHint => 'Örn. Metformin';

  @override
  String get brainSetupSupplementsLabel => 'Takviyeler';

  @override
  String get brainSetupSupplementsHint => 'Örn. D vitamini, omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 ŞU ANKİ BEN';

  @override
  String get brainSetupCurrentSelfHint => 'Şu an kendini nasıl tanımlarsın?';

  @override
  String get brainSetupDreamSelfSection => '✨ HAYALİMDEKİ BEN';

  @override
  String get brainSetupDreamSelfHint => 'Olmak istediğin?';

  @override
  String get brainSetupGoalsSection => '🎯 HEDEFLER';

  @override
  String get brainSetupGoalsDesc => 'Somut ya da soyut olabilir.';

  @override
  String get brainSetupGoalsLabel => 'Hedeflerin';

  @override
  String get brainSetupGoalsHint => 'Maraton koşmak / Daha az ekran…';

  @override
  String get brainSetupSeeding => 'Beyin kuruluyor…';

  @override
  String get brainSetupBuildButton => 'Beynimi oluştur';

  @override
  String get brainSetupSkipButton => 'Şimdilik geç';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Beynini oluşturmak için en az bir bilgi ekle (hastalık, hedef ya da \"şu anki ben\").';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Beynin $_temp0 bilgiyle kuruldu.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Beynin $_temp0 bilgiyle kuruldu. Artık günlerini yalnızca senin verinden okumaya hazır.';
  }

  @override
  String get brainSetupResultEmpty =>
      'Beyne eklenecek bilgi bulunamadı. Dilersen alanları doldurup tekrar dene.';

  @override
  String get brainSetupResultRoleTag => 'BEYİN · KURULDU';

  @override
  String get brainSetupDisclaimer =>
      'Verdiğin bilgiler cihazında kalır. Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.';

  @override
  String get brainSetupAddButton => 'Ekle';

  @override
  String get brainZReportMicFailed =>
      'Mikrofon başlatılamadı — kayıt başlamadı, hiçbir şey kaydedilmedi. Mikrofon iznini kontrol et ya da gününü aşağıya yazabilirsin.';

  @override
  String get brainZReportMicDenied =>
      'Mikrofon izni reddedildi, bu yüzden kayıt başlamadı. Açmak için Ayarlar\'da bu uygulamanın izinlerinden Mikrofon\'u aç — ya da gününü aşağıya yazabilirsin.';

  @override
  String get brainZReportMicOpenSettings => 'Ayarları aç';

  @override
  String get brainZReportPhotoPrompt =>
      'Bu fotoğraftaki yiyecek ve içecekleri, kabaca porsiyonlarıyla birlikte tek kısa cümlede anlat. Emin değilsen tahmin etme, emin olmadığını söyle.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'Bazı fotoğraflar analiz edilemedi ve dışarıda kaldı. İşlemeden önce yukarıdaki metni kontrol et.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'Fotoğrafların analiz edilmedi: fotoğraf analizi şu an kullanılamıyor. Bugünün raporuna eklenmediler.';

  @override
  String get brainZReportAbsentValue => 'olmadı';

  @override
  String get brainZReportTopBar => 'Z-Rapor';

  @override
  String get brainZReportTitle => 'Günü beyne işle';

  @override
  String get brainZReportSubtitle =>
      'Akşam birkaç cümleyle gününü anlat — beyin yalnızca SENİN verinden öğrenir ve veri cihazında kalır. İşlemek için çevrimiçi AI\'ı kullanırsan yalnız onayladığın metin gönderilir.';

  @override
  String get brainZReportVoiceSection => '🎙 SESLİ RAPOR';

  @override
  String get brainZReportVoiceDesc =>
      'Kaydı başlat, gününü anlat, durdur. Çözümlenince aşağıdaki metni düzenleyebilir — ya da elle de yazabilirsin.';

  @override
  String get brainZReportFoodSection => '🍽 YEMEK FOTOĞRAFI';

  @override
  String get brainZReportFoodDesc =>
      'Öğünlerini fotoğrafla — AI hazır olunca her kareyi otomatik analiz eder (yemek sınıfı + porsiyon).';

  @override
  String get brainZReportTakePhoto => 'Fotoğraf çek';

  @override
  String get brainZReportPickGallery => 'Galeriden seç';

  @override
  String get brainZReportAutoAnalyzed =>
      'AI hazır olunca otomatik analiz edilir.';

  @override
  String get brainZReportProcessSection => '📝 GÜNÜ İŞLE';

  @override
  String get brainZReportProcessing => 'Beyin işliyor…';

  @override
  String get brainZReportEmptyNote =>
      'İşlemek için önce gününü birkaç cümleyle anlat ya da bir yemek fotoğrafı ekle.';

  @override
  String get brainZReportNoMetrics =>
      'Bu rapordan henüz ölçülebilir bir şey çıkarılamadı.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 ölçüm beyne işlendi. Günün, alanlar arası örüntülerin bir parçası oldu.';
  }

  @override
  String get brainZReportResultRoleTag => 'BEYİN · İŞLENDİ';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'Şu metrikler onay bekliyor (çift sayım şüphesi): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'Bugün ne yaptın? Örn. \"2 litre su içtim, 8 bin adım attım, akşam 30 dakika yürüdüm…\"';

  @override
  String get brainZReportTranscribing => 'Çözümleniyor…';

  @override
  String get brainZReportStopRecording => 'Kaydı durdur';

  @override
  String get brainZReportStartRecording => 'Kaydı başlat';

  @override
  String get brainZReportRecordingPulse => 'Kaydediliyor';

  @override
  String get brainZReportDisclaimer =>
      'Öneriler bilgilendirme amaçlıdır; teşhis/yatırım tavsiyesi değildir.';

  @override
  String get brainCycleOptInQuestion => 'Regl / döngü takip etmek ister misin?';

  @override
  String get brainCycleOptInPrivacy =>
      'Tamamen cihazında kalır, dışarı çıkmaz. İstediğin an kapatır ve tüm veriyi silebilirsin.';

  @override
  String get brainCycleOptInYes => 'Evet, kur';

  @override
  String get brainCycleOptInNo => 'Hayır';

  @override
  String get brainCycleOptInSkip => 'Şimdilik atla';

  @override
  String get brainCycleSetupTitle => 'DÖNGÜ KURULUMU';

  @override
  String get brainCycleAvgLength => 'Ortalama döngü uzunluğu';

  @override
  String get brainCycleLastPeriodStart => 'Son adet başlangıcı';

  @override
  String get brainCycleRegularityLabel => 'Düzenlilik';

  @override
  String get brainCycleStatusOptional => 'Durum (opsiyonel)';

  @override
  String get brainCycleClear => 'temizle';

  @override
  String get brainCycleSaving => 'Kaydediliyor…';

  @override
  String get brainCycleSave => 'Kaydet';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0 gün';
  }

  @override
  String get brainCycleChange => 'değiştir';

  @override
  String get brainCycleTodaysPhase => 'BUGÜNKÜ FAZ';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'Son tahlil · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'değer';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'referans $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'Bu değer';

  @override
  String get saglikDetayStringsConsultTag => 'Doktora danış';

  @override
  String get saglikDetayStringsRecoveryToday => 'Toparlanma · bugün';

  @override
  String get saglikDetayStringsFactors => 'Etkenler';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'Uyku, HRV ya da nabız verisi eklendiğinde toparlanma burada görünür.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'Henüz stres kaydı yok.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'Analiz · son durum';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf performans · $def beslenme ve metabolik';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'içgörü';

  @override
  String get saglikDetayStringsSeverityAlert => 'Uyarı';

  @override
  String get saglikDetayStringsSeverityWarning => 'Dikkat';

  @override
  String get saglikDetayStringsSeverityNudge => 'Öneri';

  @override
  String get saglikDetayStringsSeverityInfo => 'Bilgi';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'Antrenman';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'Beslenme';

  @override
  String get saglikDetayStringsProgramMedsTab => 'İlaç';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'Rutin';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'Bu ekran kayıtlı programını gösterir. Programı sohbetle değiştirme özelliği yakında geliyor.';

  @override
  String get saglikDetayStringsProgramActive => 'Etkin';

  @override
  String get saglikDetayStringsProgramPaused => 'Duraklatıldı';

  @override
  String get brainCycleEdit => 'Düzenle';

  @override
  String get brainCycleLengthRow => 'Döngü uzunluğu';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 gün';
  }

  @override
  String get brainCycleStatusRow => 'Durum';

  @override
  String get brainCycleRegularityRegular => 'Düzenli';

  @override
  String get brainCycleRegularityIrregular => 'Düzensiz';

  @override
  String get brainCycleStatusPregnancy => 'Gebelik';

  @override
  String get brainCycleStatusBreastfeeding => 'Emzirme';

  @override
  String get brainCycleStatusBirthControl => 'Doğum kontrolü';

  @override
  String get brainCycleStatusPerimenopause => 'Perimenopoz';

  @override
  String get brainCycleSyncAction => 'Sağlık verisinden güncelle';

  @override
  String get brainCycleSyncDialogTitle => 'Döngü çapası güncellensin mi?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'Sağlık verinde son adet başlangıcı: $date. Döngü çapası bu tarihe güncellensin mi?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'Güncelle';

  @override
  String get brainCycleSyncDialogCancel => 'Vazgeç';

  @override
  String get brainCycleSyncNoData => 'Sağlık verinde adet kaydı bulunamadı.';

  @override
  String get brainCycleSyncDenied =>
      'İzin verilmedi. Eşitleme için Sağlık ayarlarından erişime izin ver.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Bu veri doğrudan Apple Health / Health Connect\'ten okunur. Cihazından çıkmaz.';

  @override
  String get brainMoodErrorRead =>
      'Şu an okunamadı. Verilerin cihazda güvende.';

  @override
  String get brainMoodRetry => 'Tekrar dene';

  @override
  String get brainMoodTodayLabel => 'BUGÜN';

  @override
  String get brainMoodEditLink => 'düzenle';

  @override
  String get brainMoodRow => 'Ruh hâlin';

  @override
  String get brainEnergyRow => 'Enerji';

  @override
  String get brainMoodFormTitle => 'BUGÜN NASILSIN?';

  @override
  String get brainMoodLabel => 'Ruh hâli';

  @override
  String get brainMoodFactorsLabel => 'Etkileyen faktörler';

  @override
  String get brainMoodFactorsHide => 'gizle';

  @override
  String get brainMoodFactorsAdd => 'ekle';

  @override
  String get brainMoodSaving => 'Kaydediliyor…';

  @override
  String get brainMoodSave => 'Kaydet';

  @override
  String get brainMoodHistoryDisconnected =>
      'Bağlanılamadı. Verilerin cihazda güvende.';

  @override
  String get brainMoodHistoryEmpty =>
      'Henüz ruh hâli kaydın yok. İlk kaydını ekle.';

  @override
  String get brainMoodHistoryLast30 => 'Son 30 gün';

  @override
  String get brainMoodHistorySubtitle =>
      'Ruh hâlin gün gün. Yüksek = daha iyi.';

  @override
  String get brainMoodHistoryRecentEntries => 'SON KAYITLAR';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · enerji $energy/5';
  }

  @override
  String get brainStreakCurrent => 'Mevcut seri';

  @override
  String get brainStreakLongest => 'En uzun';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Yeniden başla — en iyin $_temp0 gündü 💪';
  }

  @override
  String get brainStreakOneDay => '1 gün';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 gün';
  }

  @override
  String get brainStreakFreezeActive => 'Seri dondurma aktif — serin korunuyor';

  @override
  String get brainStreakHeatmapEmpty => 'Henüz veri yok. İlk gününü tamamla.';

  @override
  String get brainStreakLegendCompleted => 'tamamlandı';

  @override
  String get brainStreakLegendSkipped => 'atlandı';

  @override
  String get brainStreakLegendMissed => 'kaçırıldı';

  @override
  String get brainStreakBadgeDay => 'gün';

  @override
  String get brainDomainAddAction => '+ Ekle';

  @override
  String get brainDomainTodayLabel => 'BUGÜN';

  @override
  String get brainDomainDailySummaryEmpty =>
      'Bugün için henüz özet yok. Gün ilerledikçe dolacak.';

  @override
  String get educationAreaTitle => 'Alanlar · Eğitim';

  @override
  String get educationPillToday => 'Bugün';

  @override
  String get educationPillCourses => 'Kurslar';

  @override
  String get educationPillBooks => 'Kitaplar';

  @override
  String get educationCoursesEmpty => 'Henüz kurs eklemedin.';

  @override
  String get educationBooksEmpty => 'Henüz kitap eklemedin.';

  @override
  String get lifeDailySummaryTitle => 'Günlük Özet';

  @override
  String get domainContentEmptyDefault => 'Henüz veri yok. İlk kaydını ekle.';

  @override
  String get healthRoleCoach => 'KOÇ';

  @override
  String get brainMetricWater => 'Su';

  @override
  String get brainMetricSleep => 'Uyku';

  @override
  String get brainMetricSteps => 'Adım';

  @override
  String get brainMetricMood => 'Ruh hâli';

  @override
  String get brainMetricWorkout => 'Antrenman';

  @override
  String get brainMetricWeight => 'Kilo';

  @override
  String get brainMetricCaffeine => 'Kafein';

  @override
  String get brainMetricScreenTime => 'Ekran süresi';

  @override
  String get brainMetricMeditation => 'Meditasyon';

  @override
  String get brainMetricReading => 'Okuma';

  @override
  String get brainMetricGratitude => 'Şükran';

  @override
  String get brainMetricEnergy => 'Enerji';

  @override
  String get brainMetricCyclePhase => 'Döngü fazı';

  @override
  String get brainMetricCalories => 'Kalori';

  @override
  String get brainMetricAnxiety => 'Kaygı';

  @override
  String get brainMetricHeight => 'Boy';

  @override
  String get brainMetricSpending => 'Harcama';

  @override
  String get mcpApproveUnnamed =>
      'Bazı kayıtlar paylaşılmaz: senin girdiğin kesin değil ya da uygulamanın senin dilinde onlar için bir adı yok.';

  @override
  String get educationPillPomodoro => 'Pomodoro';

  @override
  String get educationPillPlan => 'Plan';

  @override
  String get educationPillReview => 'Değerlendirme';

  @override
  String get educationAddTaskTemplateChip => 'Görev / Şablon ekle';

  @override
  String get educationHubSheetTitle => 'Eğitim · Görev / Şablon ekle';

  @override
  String get educationHubSheetSubtitle =>
      'Hızlı görev, hazır şablon, veya gelişmiş araçlar.';

  @override
  String get educationSectionQuickAdd => 'HIZLI EKLE';

  @override
  String get educationHubNewTaskTitle => 'Yeni görev';

  @override
  String get educationHubNewTaskSub => 'Kurs, kitap, ödev ekle';

  @override
  String get educationHubNewBookTitle => 'Yeni kitap';

  @override
  String get educationHubNewBookSub => 'Okuma listesine ekle';

  @override
  String get educationSectionStudyTemplates => 'ÇALIŞMA ŞABLONLARI';

  @override
  String get educationHubPomodoroVariantsTitle => 'Pomodoro varyantları';

  @override
  String get educationHubPomodoroVariantsSub =>
      'Klasik 25/5, 52/17, 90 dk · 5 çeşit';

  @override
  String get educationHubStudyTechniquesTitle => 'Çalışma teknikleri';

  @override
  String get educationHubStudyTechniquesSub =>
      'Aralıklı tekrar, Aktif hatırlama, Feynman';

  @override
  String get educationSectionAdvancedTools => 'GELİŞMİŞ ARAÇLAR';

  @override
  String get educationHubWeeklyPlanningTitle => 'Haftalık planlama';

  @override
  String get educationHubWeeklyPlanningSub =>
      'Derslere göre haftalık çalışma hedefleri';

  @override
  String get educationHubWeeklyReviewTitle => 'Haftalık değerlendirme';

  @override
  String get educationHubWeeklyReviewSub =>
      'Kaydedilen çalışma süresini haftalık planınla karşılaştır';

  @override
  String get educationHubRoutineTemplatesTitle => 'Rutin şablonları';

  @override
  String get educationHubRoutineTemplatesSub => 'Sabah çalışma blokları';

  @override
  String get educationHubHistoryTitle => 'Geçmiş';

  @override
  String get educationHubHistorySub => 'Kaydedilen çalışma geçmişi';

  @override
  String get educationHeroThisWeek => 'BU HAFTA';

  @override
  String get educationHeroStudyLabel => 'çalışma';

  @override
  String get educationPomodoroAppBar => 'Eğitim · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '$session. seans · $_temp0 dakika kaldı.';
  }

  @override
  String get educationPomodoroFocusMode => 'odak modu';

  @override
  String get educationPomodoroShortBreak => 'kısa mola';

  @override
  String get educationPomodoroLongBreak => 'uzun mola';

  @override
  String get educationPomodoroPause => 'Duraklat';

  @override
  String get educationPomodoroResume => 'Devam';

  @override
  String get educationPomodoroBreak => 'Mola';

  @override
  String get educationPomodoroReset => 'Sıfırla';

  @override
  String get educationPomodoroTodaySessions => 'Bugünkü çalışma kayıtları';

  @override
  String get educationPomodoroTodayTotalFocus => 'Bugünkü çalışma süresi';

  @override
  String get educationHistoryAppBar => 'Eğitim · Geçmiş';

  @override
  String get educationHistoryStudyHistory => 'ÇALIŞMA GEÇMİŞİ';

  @override
  String get educationHistorySubtitle => 'Tutarlılık ve son haftalar.';

  @override
  String get educationHistoryEmpty =>
      'Henüz kayıtlı çalışma süresi yok. Tamamladığın Pomodoro oturumları (ve girdiğin çalışma kayıtları) geçmişini burada oluşturur.';

  @override
  String get educationHistoryRecentWeeks => 'SON HAFTALAR';

  @override
  String get educationHistoryThisWeek => 'Bu Hafta';

  @override
  String get educationHistoryLastWeek => 'Geçen Hafta';

  @override
  String get educationHistoryTwoWeeksAgo => '2 Hafta Önce';

  @override
  String get educationHistoryThreeWeeksAgo => '3 Hafta Önce';

  @override
  String get educationHistoryConsistencyHeatmap => 'Tutarlılık Isı Haritası';

  @override
  String get educationHistoryLast90Days => 'Son 90 gün';

  @override
  String get educationRoutineEditorAppBar => 'Eğitim · Program Düzenle';

  @override
  String get educationRoutineEditorNoBlocks => 'Bu gün için blok yok';

  @override
  String get educationRoutineEditorAddBlock => 'Blok Ekle';

  @override
  String get educationRoutineEditorNewBlock => 'YENİ BLOK';

  @override
  String get educationRoutineEditorAddStudyBlock => 'Bir çalışma bloku ekle';

  @override
  String get educationRoutineEditorTitleHint => 'Başlık (örn. Sabah Çalışması)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'Başlangıç: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'Bitiş: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'Konu (Opsiyonel)';

  @override
  String get educationTaskDetailTitleFallback => 'Görev';

  @override
  String get educationTaskDetailNotFound => 'Görev bulunamadı.';

  @override
  String get educationTaskDetailNoEstimate => 'Tahmin yok';

  @override
  String get educationTaskDetailCompleted => 'Tamamlandı';

  @override
  String get educationTaskDetailInProgress => 'Devam ediyor';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'Bugün $minutes dk çalışıldı';
  }

  @override
  String get educationTaskDetailProgress => 'İLERLEME';

  @override
  String get educationTaskDetailAddSession => 'ÇALIŞMA OTURUMU EKLE';

  @override
  String get educationTaskDetailMinutesHint => 'Dakika';

  @override
  String get educationTaskDetailAddSessionButton => 'Oturum ekle';

  @override
  String get educationTaskDetailMarkCompleted => 'Tamamlandı olarak işaretle';

  @override
  String get educationTaskDetailTaskCompleted => 'Görev tamamlandı';

  @override
  String get educationTaskDetailTodayActivity => 'BUGÜNKÜ ETKİNLİK';

  @override
  String get saglikStringsSleepDetail => 'Uyku ayrıntısı';

  @override
  String get saglikStringsWeek => 'Hafta';

  @override
  String get saglikStringsMonth => 'Ay';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Son $_temp0 gece · ortalama';
  }

  @override
  String get saglikStringsSleepBest => 'En iyi';

  @override
  String get saglikStringsSleepShortest => 'En kısa';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Son $_temp0 gece';
  }

  @override
  String get saglikStringsSleepTarget7 => 'hedef 7 sa';

  @override
  String get saglikStringsLastNight => 'Dün gece';

  @override
  String get saglikStringsSleepTotal => 'Toplam uyku';

  @override
  String get saglikStringsSleepInBed => 'Yatakta';

  @override
  String get saglikStringsSleepScore => 'Uyku puanı';

  @override
  String get saglikStringsSleepScoreHow =>
      'Ne kadar uyuduğun ve biliniyorsa yatakta geçen sürenin ne kadarında uyuduğun. Her gece tek başına sayılır.';

  @override
  String get saglikStringsSleepAwake => 'Uyanık';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'Son kayıt · $day.$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'Verimlilik';

  @override
  String get saglikStringsSleepEmpty =>
      'Henüz uyku kaydı yok. Sohbette söyleyebilirsin.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'Bu dönemde ortalama uykun hedefin %$pct altında.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return '$_temp0 kayıtlı gecenin ortalaması hedefinde ya da üzerinde.';
  }

  @override
  String get saglikStringsHourUnit => 'sa';

  @override
  String get saglikStringsMinUnit => 'dk';

  @override
  String get saglikStringsNoData => 'Henüz veri yok.';

  @override
  String get saglikStringsStressFactors => 'Etkenler';

  @override
  String get saglikStringsStressNoInputsNote =>
      'Skor yalnız cihazdan ve kayıtlardan gelen verilerle hesaplanır; eksik etkenler varsayılan değerle sayılır.';

  @override
  String get saglikStringsMedsTaken => 'Alındı';

  @override
  String get saglikStringsMedsPending => 'Bekliyor';

  @override
  String get saglikStringsMedsEmpty =>
      'Bugün için ilaç ya da takviye planı yok.';

  @override
  String get saglikStringsMealsEmpty => 'Bugün için öğün planı yok.';

  @override
  String get saglikStringsWaterToday => 'Su · bugün';

  @override
  String get saglikStringsWaterEmpty => 'Bugün henüz su kaydı yok.';

  @override
  String get saglikStringsWaterLogs => 'Bugünün kayıtları';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'Hedef $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => 'Bugün dinlenme günü.';

  @override
  String get saglikStringsProgramToday => 'Bugünün programı';

  @override
  String get saglikStringsCardioEmpty => 'Bugün için kardiyo planı yok.';

  @override
  String get saglikStringsStretchEmpty => 'Bugün için esneme planı yok.';

  @override
  String get saglikStringsDone => 'Tamam';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '%$percent · $minutes dk çalışıldı';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes dk · %$percent kaydedildi';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'Eğitim · Ölçüm';

  @override
  String get educationTrackerDetailNotFound => 'Ölçüm bulunamadı.';

  @override
  String get educationTrackerDetailCurrentProgress => 'GÜNCEL İLERLEME';

  @override
  String get educationTrackerDetailThisWeek => 'Bu hafta';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'Hedefin $_temp0 dakika gerisinde';
  }

  @override
  String get educationTrackerDetailOnPlan => 'Plan dahilinde';

  @override
  String get educationTrackerDetailGoals => 'HEDEFLER';

  @override
  String get educationTrackerDetailWeeklyGoal => 'Haftalık hedef';

  @override
  String get educationTrackerDetailMonthlyGoal => 'Aylık hedef';

  @override
  String get educationTrackerDetailDeadline => 'Son tarih';

  @override
  String get educationTrackerDetailHealthScore => 'ÖLÇÜM SAĞLIK PUANI';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'Puan: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• Her şey harika görünüyor!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'Puan: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason =>
      '• Tutarlı kayıtlar...';

  @override
  String get educationTrackerDetailForecast => 'UZUN VADELİ TAHMİN';

  @override
  String get educationTrackerDetailForecastLocked =>
      'Mevcut tempoda (ort. 140dk/hafta), yıllık hedefinin ~%78\'ine ulaşacaksın.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'Uyarlanabilir hedef önerisi';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'Haftalık hedefini eziyorsun (%$percent)! Hedefi %10 artıralım mı?';
  }

  @override
  String get educationTrackerDetailApply => 'Uygula';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'Yarınki plana ekle (+30dk)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => 'Haftalık pakete ekle';

  @override
  String get educationWeeklyReviewAppBar => 'Eğitim · Haftalık Değerlendirme';

  @override
  String get educationWeeklyReviewExporting => 'Rapor dışa aktarılıyor...';

  @override
  String get educationWeeklyReviewThisWeek => 'BU HAFTA';

  @override
  String get educationWeeklyReviewSubtitle => 'Haftalık performansın.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'HAFTALIK PERFORMANS';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours çalışma';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'Bu hafta hedeflerini tamamlama oranın: %$score.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'KONU BAZINDA';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI KOÇ · GELECEK HAFTA';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'Hedefleri Otomatik Ayarla';

  @override
  String get educationAnalyticsAppBar => 'Eğitim · Analitik';

  @override
  String get educationAnalyticsSubtitle => '30 günün haritası.';

  @override
  String get educationAnalyticsKpiTotalHours => 'Toplam saat';

  @override
  String get educationAnalyticsKpiActiveDays => 'Çalışılan gün';

  @override
  String get educationAnalyticsKpiStreak => 'Seri';

  @override
  String get educationAnalyticsKpiFocusPercent => 'Odak %';

  @override
  String get educationAnalyticsDailyHours => 'SON 30 GÜN · GÜNLÜK SAAT';

  @override
  String get educationAnalyticsLegendLow => 'az';

  @override
  String get educationAnalyticsLegendHigh => 'çok';

  @override
  String get educationAnalyticsLegendToday => 'bugün';

  @override
  String get educationAnalyticsFocusByHour => 'SAATE GÖRE ODAK YOĞUNLUĞU';

  @override
  String get educationAnalyticsSubjectDistribution => 'KONU DAĞILIMI';

  @override
  String get educationAnalyticsFootnote =>
      'Odak %, pomodoro içi kesinti ve telefon kullanımına bakar. Saat yoğunluğu son 90 günün kayan penceresidir.';

  @override
  String get educationWeeklyPlanAppBar => 'Eğitim · Haftalık Plan';

  @override
  String get educationWeeklyPlanGoalLabel => 'HAFTALIK HEDEF';

  @override
  String get educationWeeklyPlanSetGoal => 'Hedefini belirle.';

  @override
  String get educationWeeklyPlanTotalHours => 'Toplam haftalık saat';

  @override
  String get educationWeeklyPlanAllocate => 'ZAMAN AYIR';

  @override
  String get educationWeeklyPlanDistribute =>
      'Hedef saatlerini aktif derslere dağıt.';

  @override
  String get educationWeeklyPlanNoCourses => 'Planlanacak ders yok.';

  @override
  String get educationWeeklyPlanSave => 'Haftalık Planı Kaydet';

  @override
  String get educationWeeklyPlanSaved => 'Plan kaydedildi!';

  @override
  String get financePillToday => 'Bugün';

  @override
  String get financePillPortfolio => 'Portföy';

  @override
  String get financePillBudget => 'Bütçe';

  @override
  String get financePillGoals => 'Hedefler';

  @override
  String get financePillSubscriptions => 'Abonelikler';

  @override
  String get financePillNews => 'Haberler';

  @override
  String get financeTopBarHome => 'Alanlar · Finans';

  @override
  String get financeTopBarPortfolio => 'Finans · Portföy';

  @override
  String get financeTopBarBudget => 'Finans · Bütçe';

  @override
  String get financeTopBarGoals => 'Finans · Hedefler';

  @override
  String get financeTopBarNews => 'Finans · Haberler';

  @override
  String get financeTopBarNewEntry => 'Finans · Yeni işlem';

  @override
  String get financeRoleTagFinance => 'FİNANS';

  @override
  String get financeRoleTagPlanner => 'PLANLAYICI';

  @override
  String get financeRoleTagGuide => 'REHBER';

  @override
  String get financeRoleTagCommentator => 'YORUMCU';

  @override
  String get financeAddTransactionTemplateChip => 'İşlem / Şablon ekle';

  @override
  String get financeHubSheetTitle => 'Finans · İşlem / Şablon ekle';

  @override
  String get financeHubSheetSubtitle =>
      'Hızlı işlem, hazır finansal şablon, veya yönetim.';

  @override
  String get financeSectionQuickTransaction => 'HIZLI İŞLEM';

  @override
  String get financeHubQuickEntryTitle => 'Hızlı işlem girişi';

  @override
  String get financeHubQuickEntrySub => 'Gelir, gider, transfer · tek formda';

  @override
  String get financeSectionFinanceTemplates => 'FİNANS ŞABLONLARI';

  @override
  String get financeHubBudgetSystemsTitle => 'Bütçe sistemleri';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, Sıfır bazlı, Zarf · 4 sistem';

  @override
  String get financeHubInvestmentStrategiesTitle => 'Yatırım stratejileri';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'Borç ödeme planları';

  @override
  String get financeHubDebtPlansSub => 'Snowball, Avalanche, Birleştirme';

  @override
  String get financeSectionManagement => 'YÖNETİM';

  @override
  String get financeHubPortfolioMgmtTitle => 'Portföy yönetimi';

  @override
  String get financeHubPortfolioMgmtSub => 'Varlık dağılımı';

  @override
  String get financeHubBudgetSub => 'Kategori limitleri';

  @override
  String get financeHubGoalsSub => 'Acil fon, ev, tatil';

  @override
  String get financeHubSubscriptionsSub => 'Aktif + kullanılmayanları gör';

  @override
  String get financeHubNewsSub => 'Piyasa + portföy';

  @override
  String get financeHubRulesTitle => 'Otomatik kategori kuralları';

  @override
  String get financeHubRulesSub => 'İşletme → kategori';

  @override
  String get financeHeroNetWorthLabel => 'NET DEĞER';

  @override
  String get financeEntryAddIncomeTitle => 'Gelir Ekle';

  @override
  String get financeEntryAddExpenseTitle => 'Gider Ekle';

  @override
  String get financeEntryAddSavingsTitle => 'Tasarruf Ekle';

  @override
  String get financeEntryDefaultTitle => 'Finans';

  @override
  String get financeEntryNounIncome => 'Gelir';

  @override
  String get financeEntryNounExpense => 'Gider';

  @override
  String get financeEntryNounSavings => 'Tasarruf';

  @override
  String get financeEntryNounRecord => 'Kayıt';

  @override
  String get financeEntryTodaysTotal => 'Bugünün toplamı';

  @override
  String get financeEntryAmountLabel => 'TUTAR';

  @override
  String get financeEntryCategoryLabel => 'KATEGORİ';

  @override
  String get financeEntryTargetInvestmentLabel => 'HEDEF YATIRIM';

  @override
  String get financeEntryNoteHint => 'Not (opsiyonel)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'Kaydet: $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'BUGÜNKÜ $noun KAYITLARI';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'Geçerli bir tutar gir';

  @override
  String get financeQuickSaveButton => 'İşlemi kaydet';

  @override
  String get financeQuickSegmentExpense => 'Gider';

  @override
  String get financeQuickSegmentIncome => 'Gelir';

  @override
  String get financeQuickSegmentTransfer => 'Transfer';

  @override
  String get financeQuickFieldDescription => 'Açıklama';

  @override
  String get financeQuickFieldDate => 'Tarih';

  @override
  String get financeQuickFieldAccount => 'Hesap';

  @override
  String get financeQuickFieldTag => 'Etiket';

  @override
  String get financeQuickAddTagPlaceholder => '+ etiket ekle';

  @override
  String get financeQuickCategoryLabel => 'KATEGORİ';

  @override
  String get financeCategoryGroceries => 'Market';

  @override
  String get financeCategoryFood => 'Yemek';

  @override
  String get financeCategoryTransport => 'Ulaşım';

  @override
  String get financeCategoryBills => 'Faturalar';

  @override
  String get financeCategoryHealth => 'Sağlık';

  @override
  String get financeCategoryEntertainment => 'Eğlence';

  @override
  String get financeCategoryEducation => 'Eğitim';

  @override
  String get financeCategoryOther => 'Diğer';

  @override
  String get financeQuickAiCategorized =>
      '\"Market\" kategorisi olarak işaretledim.';

  @override
  String get financeQuickAiCategorizedDetail =>
      'Konum + tutar + saat → Migros market alışverişi örüntüsüyle eşleşti. Yanlışsa aşağıdan değiştir.';

  @override
  String get financeBudgetSectionCategories => 'KATEGORİLER';

  @override
  String get financeBudgetSectionFixedExpenses => 'SABİT HARCAMALAR (otomatik)';

  @override
  String get financeRulesBackLabel => 'Finans';

  @override
  String get financeRulesNewRuleLink => '+ Yeni kural';

  @override
  String get financeRulesHeroTitle => 'Otomatik kategori\nkuralları.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'OTOMATİK KATEGORİ KURALLARI · $count AKTİF';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"İşlem geldiğinde sırayla bu kurallara bakar; ilk eşleşen kategori atanır.\"';

  @override
  String get financeRulesStatActive => 'aktif kural';

  @override
  String get financeRulesStatTotal => 'toplam kural';

  @override
  String get financeRulesStatAccuracy => 'doğruluk oranı';

  @override
  String financeRulesDeletedSnack(Object name) {
    return '\"$name\" kuralı silindi';
  }

  @override
  String get financeRulesFooterNote =>
      'Kurallar sırayla işler — ilk eşleşen kazanır. Yeni işlemler otomatik kategorilenir; kategoriyi istediğin zaman elle değiştirebilirsin.';

  @override
  String get financeRulesDismissDelete => 'Sil';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'öncelik $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"Henüz kural yok. Bir tane ekle, gelecekteki işlemler otomatik kategorize olsun.\"';

  @override
  String get financeRulesCreateFirstButton => '+ İlk kuralı oluştur';

  @override
  String get financeRulesEditorTitle => 'Yeni kural.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"Bir koşul yaz, hedef kategoriyi seç. İlk işlemde test ederim.\"';

  @override
  String get financeRulesEditorIfLabel => 'EĞER';

  @override
  String get financeRulesFieldDescription => 'açıklama';

  @override
  String get financeRulesFieldAmount => 'tutar';

  @override
  String get financeRulesFieldAccount => 'hesap';

  @override
  String get financeRulesContainsLabel => 'İÇERİYORSA';

  @override
  String get financeRulesValueHint => 'starbucks, kahve dünyası';

  @override
  String get financeRulesAssignCategoryLabel => 'KATEGORİ ATA';

  @override
  String get financeRulesCategoryHint => 'kafeler';

  @override
  String get financeRulesApplyNote =>
      '\"Bundan sonra bu kurala uyan işlemler, sen eklerken otomatik kategorilenir. Mevcut işlemler hâlihazırdaki kategorilerinde kalır.\"';

  @override
  String get financeRulesCancelButton => 'Vazgeç';

  @override
  String get financeRulesSaveButton => 'Kuralı kaydet';

  @override
  String get financeGoalsSectionActive => 'AKTİF HEDEFLER';

  @override
  String get financeGoalsSectionCompleted => 'TAMAMLANAN';

  @override
  String get financeGoalsHeaderLabel => 'TOPLAM HEDEF İLERLEMESİ';

  @override
  String get financeNewsSectionMarketSummary => 'PİYASA ÖZETİ';

  @override
  String get financeNewsHeroTitle => 'Bugünün başlıkları.';

  @override
  String get financeNewsEmptyState => 'Haber yok.';

  @override
  String get financeNewsSentimentPositive => 'Yükseliş';

  @override
  String get financeNewsSentimentNegative => 'Düşüş';

  @override
  String get financeNewsSentimentNeutral => 'Nötr';

  @override
  String get financePortfolioSectionAllocation => 'DAĞILIM';

  @override
  String get financePortfolioSectionHoldings => 'POZİSYONLAR';

  @override
  String get financePortfolioSectionMonthlySummary => 'AYLIK ÖZET';

  @override
  String get financePortfolioNetWorthLabel => 'NET DEĞER';

  @override
  String get financePortfolioLast30Days => 'son 30 gün';

  @override
  String get financeSubsBackLabel => 'Finans';

  @override
  String get financeSubsAddButton => '+ Abonelik ekle';

  @override
  String get financeSubsCancelBothLink => 'İkisini de iptal et →';

  @override
  String get financeSubsFooterNote =>
      'Kullanım verisi, kayıtlı banka ekstresi + uygulama açılım sıklığıyla hesaplanır.';

  @override
  String get financeSubsUnusedBadge => 'Kullanılmıyor';

  @override
  String get healthTopBarLabel => 'Alanlar · Sağlık';

  @override
  String get healthPillToday => 'Bugün';

  @override
  String get healthPillTraining => 'Antrenman';

  @override
  String get healthPillNutrition => 'Beslenme';

  @override
  String get healthPillSleep => 'Uyku';

  @override
  String get healthPillStress => 'Stres';

  @override
  String get healthPillMedication => 'İlaç';

  @override
  String get healthPillMeasurement => 'Ölçüm';

  @override
  String get healthPillBloodwork => 'Kan tahlili';

  @override
  String get healthAddRoutineLog => 'Rutin / kayıt ekle';

  @override
  String get healthStressNowLevel => 'ŞU AN STRES SEVİYESİ';

  @override
  String get healthStressCalm => 'Sakin';

  @override
  String get healthStressVeryHigh => 'Çok yüksek';

  @override
  String get healthStressSaveNow => 'Şu an kaydet';

  @override
  String get healthLast24Hours => 'SON 24 SAAT';

  @override
  String get healthStressLevelLabel => 'Stres seviyesi';

  @override
  String healthStressSavedSnack(Object level) {
    return 'Stres $level/10 kaydedildi';
  }

  @override
  String get healthNewMeasurement => 'YENİ ÖLÇÜM';

  @override
  String get healthMeasurementType => 'Ölçüm tipi';

  @override
  String get healthMeasureWeight => 'Kilo (kg)';

  @override
  String get healthMeasureBodyFat => 'Yağ yüzdesi (%)';

  @override
  String get healthMeasureWaist => 'Bel (cm)';

  @override
  String get healthMeasureHip => 'Kalça (cm)';

  @override
  String get healthMeasureChest => 'Göğüs (cm)';

  @override
  String get healthMeasureArm => 'Kol (cm)';

  @override
  String get healthValueLabel => 'Değer';

  @override
  String get healthValueHintExample => 'örn. 75.5';

  @override
  String get healthSaveButton => 'Kaydet';

  @override
  String get healthRecentMeasurements => 'SON ÖLÇÜMLER';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value kaydedildi';
  }

  @override
  String get healthHubSheetTitle => 'Sağlık · Rutin / kayıt ekle';

  @override
  String get healthHubSheetSubtitle =>
      'Hızlı kayıt, hazır şablon veya yönetim merkezi seç.';

  @override
  String get healthQuickLog => 'HIZLI KAYIT';

  @override
  String get healthAddActivity => 'Etkinlik ekle';

  @override
  String get healthAddActivitySub => 'Antrenman, yemek, ölçüm — tek formda';

  @override
  String get healthReadyTemplates => 'HAZIR ŞABLONLAR';

  @override
  String get healthWorkoutPrograms => 'Antrenman programları';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 program';

  @override
  String get healthNutritionPlans => 'Beslenme planları';

  @override
  String get healthNutritionPlansSub => 'Akdeniz, Keto, IF, Cut/Bulk · 9 plan';

  @override
  String get healthHubMedsTitle => 'İlaçlar';

  @override
  String get healthHubMedsSub => 'Ne aldığını ve ne zaman aldığını takip et';

  @override
  String get healthHubStretchTitle => 'Esneme programı';

  @override
  String get healthHubStretchSub => 'Adım adım hareketlilik rutini';

  @override
  String get healthSupplementStacks => 'Takviye setleri';

  @override
  String get healthSupplementStacksSub =>
      'Sabah, akşam, antrenman öncesi · 8 set';

  @override
  String get healthManagement => 'YÖNETİM';

  @override
  String get healthTrainingManagementMenu => 'Antrenman yönetimi';

  @override
  String get healthTrainingManagementMenuSub => 'Plan, set, ilerleme';

  @override
  String get healthNutritionManagementMenu => 'Beslenme yönetimi';

  @override
  String get healthNutritionManagementMenuSub => 'Makro hedefi, öğün şablonu';

  @override
  String get healthMedsSupplementMenu => 'İlaç & takviye';

  @override
  String get healthMedsSupplementMenuSub => 'Aktif rejim';

  @override
  String get healthRoutinesMenu => 'Rutinler';

  @override
  String get healthRoutinesMenuSub => 'Sabah/akşam protokolü';

  @override
  String get healthTimelineMenu => 'Sağlık zaman çizelgesi';

  @override
  String get healthTimelineMenuSub => 'Olaylar, kilometre taşları';

  @override
  String get healthRecoveryMenu => 'Toparlanma analizi';

  @override
  String get healthRecoveryMenuSub => 'HRV, uyku, stres yükü';

  @override
  String get healthStressAnalyticsMenu => 'Stres analitiği';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, frekans';

  @override
  String get healthIntegrationsMenu => 'Sağlık entegrasyonları';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'Korelasyon, performans ve eksiklik içgörüleri';

  @override
  String get healthBiologyMenu => 'Biyoloji & vitaller';

  @override
  String get healthBiologyMenuSub => 'Vital trendler, kan & besin panelleri';

  @override
  String get healthBodyMenu => 'Vücut ölçümleri';

  @override
  String get healthBodyMenuSub => 'Bel, kalça, göğüs & kol';

  @override
  String get healthBloodworkMenu => 'Kan tahlili';

  @override
  String get healthBloodworkMenuSub =>
      'Belirteçler, referans aralıkları & trendler';

  @override
  String get healthWellnessScoreMenu => 'İyi oluş skoru';

  @override
  String get healthWellnessScoreMenuSub => 'Günlük hazır olma & alan dağılımı';

  @override
  String get healthReadinessLabel => 'HAZIRLIK';

  @override
  String get healthStringsHealthTitle => 'Sağlık';

  @override
  String get healthStringsHealthReadiness => 'Hazırlık skoru · bugün';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'Güven %$pct';
  }

  @override
  String get healthStringsHealthNoScore =>
      'Henüz skor yok. Veri biriktikçe hesaplanır.';

  @override
  String get healthStringsAreaTraining => 'Antrenman';

  @override
  String get healthStringsAreaTrainingSub => 'Seanslar ve vücut kompozisyonu';

  @override
  String get healthStringsAreaNutrition => 'Beslenme';

  @override
  String get healthStringsAreaNutritionSub => 'Öğünler ve makrolar';

  @override
  String get healthStringsAreaHydration => 'Su';

  @override
  String get healthStringsAreaHydrationSub => 'Bugünkü su ve hedef';

  @override
  String get healthStringsAreaSleep => 'Uyku';

  @override
  String get healthStringsAreaSleepSub => 'Süre ve düzen';

  @override
  String get healthStringsAreaMeds => 'İlaçlar';

  @override
  String get healthStringsAreaMedsSub => 'Bugünün programı';

  @override
  String get healthStringsAreaBiology => 'Biyoloji ve vitaller';

  @override
  String get healthStringsAreaBiologySub => 'Nabız, tansiyon, oksijen';

  @override
  String get healthStringsAreaBloodwork => 'Kan tahlili';

  @override
  String get healthStringsAreaBloodworkSub => 'Belirteçler ve paneller';

  @override
  String get healthStringsAreaBody => 'Vücut ölçüleri';

  @override
  String get healthStringsAreaBodySub => 'Kilo, yağ, çevre ölçüleri';

  @override
  String get healthStringsAreaStress => 'Stres ve zihin';

  @override
  String get healthStringsAreaStressSub => 'Stres düzeyi ve nefes';

  @override
  String get healthStringsAreaChronic => 'Kronik takip';

  @override
  String get healthStringsAreaChronicSub => 'İlaç, ölçüm ve tahlil tek yerde';

  @override
  String get healthStringsAreaTimeline => 'Zaman çizelgesi';

  @override
  String get healthStringsAreaTimelineSub => 'Sağlık olaylarının akışı';

  @override
  String get healthStringsAreaHealthAnalytics => 'Sağlık analitiği';

  @override
  String get healthStringsAreaHealthAnalyticsSub =>
      'Eğilimler ve ayrıntılı analiz';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 seans';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n aktif';
  }

  @override
  String get healthStringsLoading => 'Yükleniyor';

  @override
  String get healthStringsLoadError => 'Veri yüklenemedi.';

  @override
  String get healthStringsSeeAll => 'Tüm ölçümler';

  @override
  String get healthStringsBloodworkLink => 'Kan tahlili';

  @override
  String get healthMetricMovement => 'Hareket';

  @override
  String get healthBiologyVitalsHeader => 'BİYOLOJİ & VİTALLER';

  @override
  String get healthVitalTrendsTitle => 'Vital trendler ve panel.';

  @override
  String get healthVitalTrendsHeader => 'VİTAL TRENDLER';

  @override
  String get healthBloodPanelHeader => 'KAN PANELİ';

  @override
  String get healthLastBloodPanel => 'Son kan paneli';

  @override
  String get healthNutrientPanelHeader => 'BESİN PANELİ';

  @override
  String get healthRecordsHeader => 'SAĞLIK KAYITLARI';

  @override
  String get healthAllergies => 'Alerjiler';

  @override
  String get healthNotRecorded => 'Kaydedilmemiş';

  @override
  String get healthVitalHeartRate => 'Kalp atışı';

  @override
  String get healthVitalBloodOxygen => 'Kan oksijeni';

  @override
  String get healthVitalBodyTemp => 'Vücut ısısı';

  @override
  String get healthVitalBloodGlucose => 'Kan şekeri';

  @override
  String get healthBodyTopBarLabel => 'Sağlık · Vücut';

  @override
  String get healthBodyTrackingTitle => 'Vücut takibi.';

  @override
  String get healthWeightTrend90d => 'KİLO TRENDİ · 90 GÜN';

  @override
  String get healthLast5Measurements => 'SON 5 ÖLÇÜM';

  @override
  String get healthNewMeasurementButton => '+ Yeni ölçüm';

  @override
  String get healthFromSmartScale => 'Akıllı tartıdan al';

  @override
  String get healthNutritionTopBarLabel => 'Sağlık · Beslenme';

  @override
  String get healthDailyNutritionHeader => 'GÜNLÜK BESLENME';

  @override
  String get healthTodaysBalanceTitle => 'Bugünün dengesi.';

  @override
  String get healthMealTimelineHeader => 'ÖĞÜN ZAMAN ÇİZELGESİ';

  @override
  String get healthLowProteinWarning =>
      'Düşük protein alımı — bir protein içeceği düşünebilirsin.';

  @override
  String get healthMacroCalories => 'Kalori';

  @override
  String get healthMacroProtein => 'Protein';

  @override
  String get healthMacroCarbs => 'Karb';

  @override
  String get healthMacroFat => 'Yağ';

  @override
  String get healthTrainingTopBarLabel => 'Sağlık · Antrenman';

  @override
  String get healthFitnessBodyHeader => 'FİTNESS & VÜCUT';

  @override
  String get healthTrainingFormTitle => 'Antrenman ve form.';

  @override
  String get healthWeeklyProgressHeader => 'HAFTALIK İLERLEME';

  @override
  String get healthSparklineSoon => 'Mini grafik (yakında)';

  @override
  String get healthTrainingProgramHeader => 'ANTRENMAN PROGRAMI';

  @override
  String get healthNoPlan => 'Plan yok';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '$_temp0 aktif dakika';
  }

  @override
  String get healthBodyCompositionHeader => 'VÜCUT KOMPOZİSYONU';

  @override
  String get healthNoDataYet => 'Henüz veri yok.';

  @override
  String get healthStatWeight => 'Ağırlık';

  @override
  String get healthStatFat => 'Yağ';

  @override
  String get healthStatMuscle => 'Kas';

  @override
  String get healthWellnessTopBarLabel => 'Sağlık · İyi Oluş Skoru';

  @override
  String get healthWellnessScoreTitle => 'İyi Oluş Skoru';

  @override
  String get healthDailyReadinessSubtitle => 'Günlük hazır olma durumu';

  @override
  String get healthTotalWellness => 'Toplam İyi Oluş';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'Düşük güven (%$percent). Bazı veriler eksik (Uyku, HRV veya Aktivite).';
  }

  @override
  String get healthDomainDistribution => 'ALAN DAĞILIMI';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'Son 7 gün · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'GÜVEN %$percent';
  }

  @override
  String get healthScoreLoadError => 'Skor şu anda hesaplanamıyor.';

  @override
  String get healthDimFitness => 'Kondisyon';

  @override
  String get healthDimStrength => 'Kuvvet';

  @override
  String get healthDimSleep => 'Uyku';

  @override
  String get healthDimNutrition => 'Beslenme';

  @override
  String get healthDimStress => 'Stres';

  @override
  String get healthDimCardio => 'Kardiyometabolik';

  @override
  String get healthHowTitle => 'BU SKOR NASIL HESAPLANIYOR';

  @override
  String get healthHowShrinkage =>
      'Her alan, kaydettiğin veri miktarına göre bir güven seviyesi alır. Düşük güvenli alanlar nötr 70\'e çekilir ve daha az ağırlık taşır — az veri güçlü bir skor uyduramaz.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'Ağırlık %$weight · güven %$confidence';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: dahil edilmedi — henüz yeterli veri yok';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'Sistem yükü düzeltmesi: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'Toparlanma dengesi düzeltmesi: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0 alandan $active tanesinde yeterli veri var · ortalama güven %$percent';
  }

  @override
  String get healthFactors => 'Faktörler';

  @override
  String get healthSuggestion => 'Öneri';

  @override
  String get healthMedicalDisclaimer =>
      'Bilgi amaçlıdır; tıbbi tavsiye değildir.';

  @override
  String get healthMedTopBarLabel => 'Sağlık · İlaç';

  @override
  String get healthMedSupplementHeader => 'İLAÇ & TAKVİYE';

  @override
  String get healthTodaysScheduleTitle => 'Bugünün programı.';

  @override
  String get healthTodaysScheduleHeader => 'BUGÜNÜN PROGRAMI';

  @override
  String get healthNoMedsToday => 'Bugün için ilaç planlı değil.';

  @override
  String get healthInteractionWarning => 'Etkileşim uyarısı';

  @override
  String get healthInteractionWarningBody =>
      'Magnezyum ve antibiyotikler 2 saat içinde alınırsa etkileşim olası.';

  @override
  String get healthSupplementStackHeader => 'TAKVİYE SETİ';

  @override
  String get healthVitalsTopBarLabel => 'Sağlık · Vitaller';

  @override
  String get healthVitalSignalsTitle => 'Yaşamsal sinyaller.';

  @override
  String get healthBloodworkTopBarLabel => 'Sağlık · Biyoloji · Kan tahlili';

  @override
  String get healthAllMarkersTitle => 'Tüm belirteçler.';

  @override
  String get healthAddPanelButton => '+ Panel ekle';

  @override
  String get healthDownloadPdf => 'PDF olarak indir';

  @override
  String get healthShareWithDoctor => 'Doktorla paylaş';

  @override
  String get healthBloodworkFooterHelp =>
      'Panel PDF\'lerini sürükle bırak ya da fotoğraf çek — AI belirteçleri otomatik çıkarır. Referans aralıkları laboratuvara göre normalize edilir.';

  @override
  String get healthMarkerLabel => 'Belirteç';

  @override
  String get healthNoteOptionalHint => 'Not (opsiyonel)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker kaydedildi';
  }

  @override
  String get healthMarkerSearchHint => 'Belirteç ara…';

  @override
  String get healthMarkerNotFound => 'Belirteç bulunamadı';

  @override
  String get healthEnterNewValue => 'Yeni değer gir';

  @override
  String get healthReferenceRange => 'Referans aralığı';

  @override
  String get bloodTrendTitle => 'Trend';

  @override
  String get bloodTrendSingle =>
      'Trend için en az iki test gerekli — sonraki tahlilinde burada eğrini göreceksin';

  @override
  String get bloodTrendLatest => 'Son';

  @override
  String get bloodTrendPrevious => 'Önceki';

  @override
  String get bloodTrendRising => 'Yükseliyor';

  @override
  String get bloodTrendFalling => 'Düşüyor';

  @override
  String get bloodTrendStable => 'Sabit';

  @override
  String get bloodConsultPersistent =>
      'Bu değer üst üste iki testte referans aralığının dışında görünüyor. Bir sağlık profesyoneline danışmayı düşünebilirsin.';

  @override
  String get bloodConsultSevere =>
      'Bu değer referans aralığının oldukça dışında görünüyor. Bir sağlık profesyoneline danışmayı düşünebilirsin.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS tanı koymaz; bu yalnız senin verinin özetidir. Kararlar için doktoruna danış.';

  @override
  String get healthTrainingManagementTitle => 'Antrenman Yönetimi';

  @override
  String get healthAddProgram => 'Program ekle';

  @override
  String get healthMedsManagementTitle => 'İlaç & Takviye';

  @override
  String get healthNutritionLabTitle => 'Beslenme Laboratuvarı';

  @override
  String get healthRoutinesManagementTitle => 'Günlük & Haftalık Rutinler';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 anketi';

  @override
  String get healthTimelineScreenTitle => 'Sağlık Zaman Çizelgesi';

  @override
  String get healthConnectScreenTitle => 'Sağlık Entegrasyonları';

  @override
  String get healthAnalyticsScreenTitle => 'Sağlık Analitiği';

  @override
  String homeTopBarAreas(Object date) {
    return '5 alan · $date';
  }

  @override
  String get homeDomainHealth => 'Sağlık';

  @override
  String get homeDomainFinance => 'Finans';

  @override
  String get homeDomainEducation => 'Eğitim';

  @override
  String get homeDomainLife => 'Yaşam';

  @override
  String get homeDomainVehicle => 'Araç';

  @override
  String homeVehicleWithName(Object name) {
    return 'Araç · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'araç eklenmedi';

  @override
  String homeVehicleService(Object date) {
    return 'servis $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours sa uyku';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Seri $_temp0 gün';
  }

  @override
  String get healthStringsTrainingSessions => 'Son seanslar';

  @override
  String get healthStringsTrainingEmpty => 'Henüz antrenman kaydı yok.';

  @override
  String get healthStringsBodyComposition => 'Vücut kompozisyonu';

  @override
  String get healthStringsBodyEmpty => 'Henüz vücut verisi yok.';

  @override
  String get healthStringsNutritionToday => 'Bugünün dengesi';

  @override
  String get healthStringsNutritionEmpty => 'Bugün öğün kaydı yok.';

  @override
  String get healthStringsMeals => 'Öğünler';

  @override
  String get healthStringsCalories => 'Kalori';

  @override
  String get healthStringsProtein => 'Protein';

  @override
  String get healthStringsCarbs => 'Karbonhidrat';

  @override
  String get healthStringsFat => 'Yağ';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'Hedef $target kcal';
  }

  @override
  String get healthStringsVitals => 'Vitaller';

  @override
  String get healthStringsVitalsEmpty => 'Henüz vital kaydı yok.';

  @override
  String get healthStringsMedsToday => 'Bugünün programı';

  @override
  String get healthStringsMedsEmpty => 'Bugün için ilaç yok.';

  @override
  String get healthStringsTaken => 'Alındı';

  @override
  String get healthStringsPending => 'Bekliyor';

  @override
  String get healthStringsSupplementStack => 'Takviye listesi';

  @override
  String get healthStringsChronicTitle => 'Kronik takip';

  @override
  String get healthStringsChronicIntro =>
      'Düzenli ilaç, ölçüm ve tahlil takibin tek ekranda.';

  @override
  String get healthStringsBodyTitle => 'Vücut ölçüleri';

  @override
  String get healthStringsBodyRecords => 'Kayıtlar';

  @override
  String get healthStringsBodyNone => 'Henüz ölçüm yok.';

  @override
  String get healthStringsScoreTitle => 'Sağlık skoru';

  @override
  String get healthStringsComponents => 'Bileşenler';

  @override
  String get healthStringsHowTitle => 'Skor nasıl hesaplanıyor';

  @override
  String get healthStringsLowConfidence =>
      'Güven düşük; skor eksik veriye dayanıyor.';

  @override
  String get healthStringsPssBody =>
      'PSS-10\'u sohbette yanıtlarsın: 10 soruyu sırayla sorarım, sonda toplamı onayına sunarım. Başlatmak için sohbete \"PSS-10 yapalım\" yaz. Bu bir tanı ya da tıbbi yorum değildir.';

  @override
  String get healthStringsPssSafety =>
      'Kendini çok bunalmış ya da güvende değil hissediyorsan sohbette yaz; destek yollarını gösteririz. Acil durumda yerel acil hattını ara.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes dk bugün';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 görev';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'Hizalama $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    return '$count alışkanlık';
  }

  @override
  String get lifeTopBarHome => 'Alanlar · Yaşam';

  @override
  String get lifeTopBarHabits => 'Yaşam · Alışkanlıklar';

  @override
  String get lifeTopBarQuarterlyPlan => 'Yaşam · Çeyreklik Plan';

  @override
  String get lifeTopBarGoals => 'Yaşam · Hedefler';

  @override
  String get lifeTopBarCharacter => 'Yaşam · Karakter';

  @override
  String get lifeTopBarMeditation => 'Yaşam · Meditasyon';

  @override
  String get lifeTopBarBreathing => 'Yaşam · Nefes';

  @override
  String get lifeTopBarVision => 'Yaşam · Vizyon';

  @override
  String get lifeTopBarLifestyle => 'Yaşam · Yaşam Tarzı';

  @override
  String get lifeTopBarFreedom => 'Yaşam · Özgürlük simülatörü';

  @override
  String get lifeTopBarGratitude => 'Yaşam · Şükran';

  @override
  String get lifeCenterScreenTitle => 'Yaşam Merkezi';

  @override
  String get lifePillToday => 'Bugün';

  @override
  String get lifePillGoals => 'Hedefler';

  @override
  String get lifePillAlignment => 'Hizalama';

  @override
  String get lifePillCharacter => 'Karakter';

  @override
  String get lifePillVision => 'Vizyon';

  @override
  String get lifeRoleTagPsychologist => 'PSİKOLOG';

  @override
  String get lifeAddLife => 'Yaşam ekle';

  @override
  String get lifeHeroAlignmentThisMonth => 'BU AY HİZALAMA';

  @override
  String get lifeTodayAlignmentQuestion =>
      'BUGÜN DEĞERLERİNLE NE KADAR HİZALIYDIN?';

  @override
  String get lifeTodayHabits => 'BUGÜNKÜ ALIŞKANLIKLAR';

  @override
  String get lifeTodayJournal => 'BUGÜNKÜ GÜNLÜK';

  @override
  String get lifeHabitsLoading => 'Alışkanlıklar yükleniyor…';

  @override
  String get lifeNoHabitsYet => 'Henüz alışkanlık yok.';

  @override
  String get lifeAddHabit => 'Alışkanlık ekle';

  @override
  String get lifeGoalsLoading => 'Hedefler yükleniyor…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'Aktif çeyreklik plan yok.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'Çeyreklik plan oluştur';

  @override
  String get lifeGoalTotal => 'TOPLAM';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount hedef · ortalama $average · hafta $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'Bu çeyrek';

  @override
  String get lifeMonthlyAlignmentTrend => 'AYLIK HİZALAMA TRENDİ';

  @override
  String get lifeTrendThisWeek => 'Bu hafta';

  @override
  String get lifeTrendAverage => 'Ortalama';

  @override
  String get lifeTrendLastWeek => 'Geçen hafta';

  @override
  String get lifeTrendTwoWeeksAgo => '2 hafta önce';

  @override
  String get lifeTrendThreeWeeksAgo => '3 hafta önce';

  @override
  String get lifeTrendMonthly => 'Aylık';

  @override
  String get lifeTrendRising => 'yükseliş';

  @override
  String get lifeTrendFalling => 'düşüş';

  @override
  String get lifeTrendNotEnoughData => 'Henüz yeterli veri yok';

  @override
  String get lifeCharacterEmptyMessage =>
      'Karakter özellikleri, günlük ve alışkanlık verilerin yeterli hâle geldiğinde burada görünür.';

  @override
  String get lifeOpenCharacterFarm => 'Karakter çiftliğini aç';

  @override
  String get lifeVisionEmptyMessage =>
      'Henüz 10 yıllık vizyonunu yazmadın. Hayatının her alanı için nasıl bir gelecek istediğini buraya yaz.';

  @override
  String get lifeOpenVisionNotebook => 'Vizyon defterini aç';

  @override
  String get lifeJournalHint => 'Bugün aklından neler geçiyor?';

  @override
  String get lifeSaveArrow => 'Kaydet →';

  @override
  String get lifeJournalDefaultTitle => 'Günlük';

  @override
  String get lifeJournalSaved => 'Günlük kaydedildi';

  @override
  String get lifeHubTitle => 'Yaşam · Ekle';

  @override
  String get lifeHubSubtitle => 'Hedef, şablon, araç — tümü tek menüde.';

  @override
  String get lifeHubSectionGoalMgmt => 'HEDEF & YÖNETİM';

  @override
  String get lifeHubNewGoal => 'Yeni hedef';

  @override
  String get lifeHubNewGoalSub => 'SMART hedef oluştur';

  @override
  String get lifeHubQuarterlyPlan => 'Çeyreklik plan';

  @override
  String get lifeHubQuarterlyPlanSub => '12 hafta · vizyon → görev';

  @override
  String get lifeHubHabits => 'Alışkanlıklar';

  @override
  String get lifeHubHabitsSub => 'Takip + ilerleme';

  @override
  String get lifeHubLifeCenter => 'Yaşam merkezi';

  @override
  String get lifeHubLifeCenterSub =>
      'Bugün önemli olanı yaz — hizalama skorunu besler';

  @override
  String get todayQuickChipLifeCenter => '+ yaşam merkezi';

  @override
  String get lifeHubLifestyle => 'Yaşam Tarzı';

  @override
  String get lifeHubLifestyleSub =>
      'Günlüğünden yakalanan film, dizi, kitap ve oyunlar';

  @override
  String get lifeHubTemplates => 'Şablon tarayıcı';

  @override
  String get lifeHubTemplatesSub => 'Her alan için hazır programlar';

  @override
  String get lifeHubSectionTemplates => 'YAŞAM ŞABLONLARI';

  @override
  String get lifeHubHabitFrameworks => 'Alışkanlık çerçeveleri';

  @override
  String get lifeHubMeditationPrograms => 'Meditasyon programları';

  @override
  String get lifeHubBreathingExercises => 'Nefes egzersizleri';

  @override
  String get lifeHubGratitudeJournalTemplate => 'Şükran & günlük';

  @override
  String get lifeHubGoalFrameworks => 'Hedef çerçeveleri';

  @override
  String get lifeHubSectionTools => 'YAŞAM ARAÇLARI';

  @override
  String get lifeHubProjects => 'Projeler';

  @override
  String get lifeHubProjectsSub => 'Aktif çeyreğin projeleri';

  @override
  String get lifeHubCharacterFarm => 'Karakter çiftliği';

  @override
  String get lifeHubCharacterFarmSub => '6 özellik · uzun vadeli alışkanlıklar';

  @override
  String get lifeHubVisionNotebook => 'Vizyon defteri';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10 yıllık hayaller';

  @override
  String get lifeHubFreedomSimulator => 'Özgürlük simülatörü';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'Pasif gelir ve gider karşılama süresi';

  @override
  String get lifeHubLifeJournal => 'Yaşam günlüğü';

  @override
  String get lifeHubLifeJournalSub => 'Anlık his + günlük yansıma';

  @override
  String get lifeHubBreathingSub => 'Pratik ekranı';

  @override
  String get lifeHubGratitudeJournal => 'Şükran günlüğü';

  @override
  String get lifeHubGratitudeJournalSub => '3 madde · akşam ritüeli';

  @override
  String get lifeHubMeditationProgramsSub => '6 program · 7-30 gün';

  @override
  String get lifeHabitsTitle => 'Alışkanlıklar';

  @override
  String get lifeHabitsEmptyTitle => 'Henüz alışkanlık eklenmedi';

  @override
  String get lifeHabitsEmptyHint =>
      'Aşağıdaki + butonuna dokunarak başlayabilirsin';

  @override
  String get lifeHabitsAllDone => 'Harika! Tüm alışkanlıklar tamam!';

  @override
  String get lifeHabitsKeepGoing => 'Devam et, yaklaşıyorsun!';

  @override
  String get lifeHabitChained => 'Zincirli';

  @override
  String get lifeNewHabit => 'Yeni Alışkanlık';

  @override
  String get lifeHabitNameHint => 'Alışkanlık adı...';

  @override
  String get lifeChooseIcon => 'İkon seç';

  @override
  String get lifeFrequency => 'Sıklık';

  @override
  String get lifeFreqDaily => 'Her gün';

  @override
  String get lifeFreqWeekdays => 'Hafta içi';

  @override
  String get lifeFreqWeekends => 'Hafta sonu';

  @override
  String get lifeFreqCustom => 'Özel';

  @override
  String get lifeFreqFlexible => 'Esnek';

  @override
  String get lifeWeeklyTargetLabel => 'Haftada kaç gün';

  @override
  String get lifeWeeklyTargetHint =>
      'Bir gün kaçırmak hiçbir şeyi bozmaz — sadece hafta sayılır.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return 'bu hafta $done/$target';
  }

  @override
  String get lifeAddHabitButton => 'Alışkanlık Ekle';

  @override
  String get lifeQpEmptyTitle => 'Aktif çeyreklik plan yok';

  @override
  String get lifeQpEmptyBody =>
      '12 haftalık bir plan oluşturup\nenerjini önemli olana yönlendir.';

  @override
  String get lifeQpCreateButton => 'Çeyreklik Plan Oluştur';

  @override
  String get lifeQpNotStarted => 'Plan henüz başlamadı';

  @override
  String get lifeQpCompleted => 'Plan tamamlandı';

  @override
  String get lifeQpVision => 'Vizyon';

  @override
  String get lifeQpVisionPlaceholder =>
      'Çeyreklik vizyonunu yazmak için dokun...';

  @override
  String get lifeQpAddFirstGoal =>
      'İlk hedefini eklemek için + butonuna dokun (en fazla 4)';

  @override
  String get lifeQpTimelineTitle => '12 Haftalık Zaman Çizelgesi';

  @override
  String get lifeQpVisionStatementTitle => 'Vizyon İfadesi';

  @override
  String get lifeQpVisionHint =>
      'Bu çeyreğin neyle ilgili olmasını istiyorsun?';

  @override
  String get lifeSave => 'Kaydet';

  @override
  String get lifeNewGoalTitle => 'Yeni Hedef';

  @override
  String get lifeEditGoalTitle => 'Hedefi Düzenle';

  @override
  String get lifeGoalName => 'Hedef Adı';

  @override
  String get lifeDescriptionOptional => 'Açıklama (opsiyonel)';

  @override
  String get lifeModule => 'Modül';

  @override
  String get lifeTargetValue => 'Hedef Değer';

  @override
  String get lifeUnit => 'Birim';

  @override
  String get lifeCurrentValue => 'Mevcut Değer';

  @override
  String get lifePriorityRange => 'Öncelik (1-4)';

  @override
  String get lifeAdd => 'Ekle';

  @override
  String get lifeUpdate => 'Güncelle';

  @override
  String get lifeModuleHealth => 'Sağlık';

  @override
  String get lifeModuleEducation => 'Eğitim';

  @override
  String get lifeModuleFinance => 'Finans';

  @override
  String get lifeModuleLife => 'Yaşam';

  @override
  String get lifeDeleteGoalTitle => 'Hedefi Sil';

  @override
  String get lifeCancel => 'İptal';

  @override
  String get lifeDelete => 'Sil';

  @override
  String get lifeDeletePlanTitle => 'Planı Sil';

  @override
  String get lifeDeletePlanConfirm =>
      'Bu çeyreklik planı silmek istediğinden emin misin?';

  @override
  String get lifeCenterDailyAlignment => 'GÜNLÜK HİZALAMA';

  @override
  String get lifeCenterScoreEducation => 'Eğitim';

  @override
  String get lifeCenterScoreHealth => 'Sağlık';

  @override
  String get lifeCenterScoreFinance => 'Finans';

  @override
  String get lifeCenterScoreLifeCenter => 'Yaşam Merkezi';

  @override
  String get lifeCenterScoreSleep => 'Uyku';

  @override
  String get lifeCenterLongTermQuestion =>
      'BUGÜN UZUN VADELİ HEDEFLERİN İÇİN NE YAPTIN?';

  @override
  String get lifeCenterEntryHint =>
      'Örn. 2 saat sınav çalıştım, 3 iş başvurusu gönderdim...';

  @override
  String get lifeCenterCategory => 'KATEGORİ';

  @override
  String get lifeCenterAddEntry => 'Kayıt ekle';

  @override
  String get lifeCenterNoEntries => 'Henüz kayıt yok. İlerlemen üzerine düşün.';

  @override
  String get lifeCenterEmptyEntryWarning => 'İlerlemen hakkında bir şey yaz';

  @override
  String get lifeGoalCreateTitle => 'Hedef Oluştur';

  @override
  String get lifeGoalCreateSubtitle => 'SMART hedef tanımla';

  @override
  String get lifeGoalInfoSection => 'Hedef Bilgileri';

  @override
  String get lifeGoalFieldTitle => 'Başlık';

  @override
  String get lifeGoalTitleHint => 'Hedefinin adı';

  @override
  String get lifeGoalFieldDescription => 'Açıklama';

  @override
  String get lifeGoalDescriptionHint => 'Hedefini detaylı açıkla';

  @override
  String get lifeGoalCategory => 'Kategori';

  @override
  String get lifeGoalCatHealth => 'Sağlık';

  @override
  String get lifeGoalCatFinance => 'Finans';

  @override
  String get lifeGoalCatEducation => 'Eğitim';

  @override
  String get lifeGoalCatCareer => 'Kariyer';

  @override
  String get lifeGoalCatRelationships => 'İlişkiler';

  @override
  String get lifeGoalCatPersonalGrowth => 'Kişisel Gelişim';

  @override
  String get lifeGoalTermType => 'Vade Tipi';

  @override
  String get lifeGoalTermShort => 'Kısa Vadeli';

  @override
  String get lifeGoalTermShortRange => '1-3 ay';

  @override
  String get lifeGoalTermMedium => 'Orta Vadeli';

  @override
  String get lifeGoalTermMediumRange => '3-12 ay';

  @override
  String get lifeGoalTermLong => 'Uzun Vadeli';

  @override
  String get lifeGoalTermLongRange => '1-5 yıl';

  @override
  String get lifeGoalMeasurable => 'Ölçülebilir Hedef';

  @override
  String get lifeGoalTargetValue => 'Hedef Değer';

  @override
  String get lifeGoalUnit => 'Birim';

  @override
  String get lifeGoalUnitHint => 'km, TL, kitap...';

  @override
  String get lifeGoalDeadline => 'Son Tarih';

  @override
  String get lifeGoalPickDate => 'Tarih seç...';

  @override
  String get lifeGoalMilestones => 'Kilometre Taşları';

  @override
  String get lifeGoalAddMilestone => 'Kilometre Taşı Ekle';

  @override
  String get lifeGoalPriority => 'Öncelik';

  @override
  String get lifeGoalPriorityLow => 'Düşük';

  @override
  String get lifeGoalPriorityMedium => 'Orta';

  @override
  String get lifeGoalPriorityHigh => 'Yüksek';

  @override
  String get lifeGoalPriorityCritical => 'Kritik';

  @override
  String get lifeGoalCreateButton => 'Hedef Oluştur';

  @override
  String get lifeGoalActiveGoals => 'Aktif Hedefler';

  @override
  String get lifeMilestoneDialogTitle => 'Kilometre Taşı';

  @override
  String get lifeMilestoneNameHint => 'Alt hedef adı';

  @override
  String get lifeMilestoneDateOptional => 'Tarih seç (opsiyonel)';

  @override
  String get lifeGoalEmptyTitleWarning => 'Lütfen bir hedef başlığı gir';

  @override
  String get lifeGoalCreated => 'Hedef oluşturuldu';

  @override
  String get lifeLifestyleHubTitle => 'Yaşam Tarzı';

  @override
  String get lifeLifestyleTabWatch => 'İzleme';

  @override
  String get lifeLifestyleTabLibrary => 'Kütüphane';

  @override
  String get lifeLifestyleTabPlay => 'Oyun';

  @override
  String get lifeLifestyleAddComingSoon => 'Yakında: Aktivite ekleme';

  @override
  String get lifeLifestyleEmptyWatch => 'Henüz film veya dizi yok';

  @override
  String get lifeLifestyleEmptyRead => 'Henüz kitap yok';

  @override
  String get lifeLifestyleEmptyPlay => 'Henüz oyun veya hobi yok';

  @override
  String get lifeMeditationTitle => 'Meditasyon Programları';

  @override
  String get lifeMeditationSubtitle =>
      'Başlangıçtan ileri seviyeye rehberli pratikler';

  @override
  String get lifeMeditationSessions => 'OTURUMLAR';

  @override
  String get lifeMeditationStart => 'PROGRAMI BAŞLAT';

  @override
  String get lifeBreathingTitle => 'Nefes zamanlayıcısı.';

  @override
  String get lifeBreathingPhaseInhale => 'nefes al';

  @override
  String get lifeBreathingPhaseHold => 'tut';

  @override
  String get lifeBreathingPhaseExhale => 'ver';

  @override
  String get lifeBreathingRhythm => 'RİTİM';

  @override
  String get lifeBreathingPatternBox => 'kutu';

  @override
  String get lifeBreathingPatternCalm => 'sakin';

  @override
  String get lifeBreathingPatternBalance => 'denge';

  @override
  String get lifeBreathingPatternLong => 'uzun';

  @override
  String get lifeBreathingPause => 'Duraklat';

  @override
  String get lifeBreathingResume => 'Devam et';

  @override
  String get lifeCharacterTitle => 'Karakter çiftliği.';

  @override
  String get lifeCharacterAvgLast30d => 'ORTALAMA · SON 30G';

  @override
  String get lifeCharacterFooter =>
      'Özellik skorları günlük, alışkanlık, finans ve ruh hâli verisinin korelasyonundan otomatik hesaplanır. Elle değiştirilemez — yaşayarak değişir.';

  @override
  String get lifeFreedomTitle => 'Özgürlüğe ne kadar?';

  @override
  String get lifeFreedomNetWorth => 'Net değer';

  @override
  String get lifeFreedomPassiveIncome => 'Pasif gelir';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ ay · temettü + faiz';

  @override
  String get lifeFreedomMonthlySpendLabel => 'Ayda harcamak istediğin';

  @override
  String get lifeFreedomAssumptions => 'VARSAYIMLAR';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'Aylık DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'Beklenen yıllık getiri';

  @override
  String get lifeFreedomAssumptionInflation => 'Enflasyon';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'Güvenli çekim';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'Hedef sermaye';

  @override
  String get lifeFreedomDisclaimer =>
      'Bu bir tahmindir, yatırım tavsiyesi değildir. Modeli varsayımlardan ayarlayabilirsin.';

  @override
  String get lifeGratitudeTitle => 'Bugünün şükranı.';

  @override
  String get lifeGratitudePrompt => '\"Bugün için 3 şey...\"';

  @override
  String get lifeGratitudeHint1 => 'İlk şey...';

  @override
  String get lifeGratitudeHint2 => 'İkinci şey...';

  @override
  String get lifeGratitudeHint3 => 'Üçüncü şey...';

  @override
  String get lifeGratitudeSkip => 'Atla';

  @override
  String get lifeGratitudeSaved => 'Bugünün şükranı kaydedildi.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'SON 7 GÜNÜN ÖRÜNTÜSÜ';

  @override
  String get lifeVisionYear1 => '1 yıl sonra.';

  @override
  String get lifeVisionYear3 => '3 yıl sonra.';

  @override
  String get lifeVisionYear5 => '5 yıl sonra.';

  @override
  String get lifeVisionYear10 => '10 yıl sonra.';

  @override
  String get lifeVisionEdit => 'Düzenle';

  @override
  String get lifeVisionChipFamily => '+ aile';

  @override
  String get lifeVisionChipPlace => '+ yer';

  @override
  String get lifeVisionChipWork => '+ iş';

  @override
  String get lifeVisionChipHabit => '+ alışkanlık';

  @override
  String get lifeVisionChipRelationship => '+ ilişki';

  @override
  String get lifeVisionFooter =>
      'Vizyon, hedeflerini ve hizalama panelini besler. Hedef hizalamayı gör →';

  @override
  String get lifeProjectDetailHeader => 'PROJE DETAYI';

  @override
  String get lifeProjectStatus => 'DURUM';

  @override
  String get lifeProjectCompleted => 'Tamamlandı';

  @override
  String get lifeProjectInProgress => 'Devam ediyor';

  @override
  String get lifeProjectMilestones => 'KİLOMETRE TAŞLARI';

  @override
  String get lifeProjectRequiredResources => 'GEREKEN KAYNAKLAR';

  @override
  String get miscVehicleTopBarLabel => 'Alanlar · Araç';

  @override
  String get miscVehicleHubChip => '+ Yakıt / Servis / Şablon';

  @override
  String get miscVehiclePillToday => 'Bugün';

  @override
  String get miscVehiclePillService => 'Servis';

  @override
  String get miscVehiclePillInsurance => 'Sigorta';

  @override
  String get miscVehiclePillFuel => 'Yakıt';

  @override
  String get miscVehiclePillCost => 'Maliyet';

  @override
  String get miscVehiclePillVehicles => 'Araçlar';

  @override
  String get miscVehicleHubSheetTitle => 'Araç · Ekle';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'Yakıt, servis, gider veya bakım şablonu ekle.';

  @override
  String get miscVehicleSectionQuickAdd => 'HIZLI EKLE';

  @override
  String get miscVehicleQuickFuelTitle => 'Yakıt dolumu';

  @override
  String get miscVehicleQuickFuelSub => 'Litre, fiyat, istasyon';

  @override
  String get miscVehicleQuickServiceTitle => 'Servis kaydı';

  @override
  String get miscVehicleQuickServiceSub => 'Yağ, filtre, parça';

  @override
  String get miscVehicleQuickExpenseTitle => 'Gider';

  @override
  String get miscVehicleQuickExpenseSub => 'Otopark, köprü, sigorta';

  @override
  String get miscVehicleSectionTemplates => 'BAKIM ŞABLONLARI';

  @override
  String get miscVehicleTplScheduleTitle => 'Servis takvimi';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · standart';

  @override
  String get miscVehicleTplByFuelTitle => 'Yakıt tipine göre';

  @override
  String get miscVehicleTplByFuelSub =>
      'Benzinli, dizel, hibrit/elektrikli için ayrı';

  @override
  String get miscVehicleTplSeasonalTitle => 'Sezonluk hazırlık';

  @override
  String get miscVehicleTplSeasonalSub => 'Kış (Ekim) · Yaz (Mart)';

  @override
  String get miscVehicleKpiConsumption => 'TÜKETİM';

  @override
  String get miscVehicleKpiConsumptionSub => 'son 30 gün ort.';

  @override
  String get miscVehicleKpiThisMonth => 'BU AY';

  @override
  String get miscVehicleKpiMonthly => 'AYLIK';

  @override
  String get miscVehicleKpiMonthlySub => 'yakıt + servis';

  @override
  String get miscProgramsTopBarLabel => 'Programlar';

  @override
  String get miscProgramsHeroSubtitle =>
      'Çok günlük yapı, kademeli evrim. Tek bir alışkanlıktan çok daha derin bir değişim.';

  @override
  String get miscSectionActive => 'AKTİF';

  @override
  String get miscProgramUnknown => 'Bilinmiyor';

  @override
  String get miscProgramsSectionLibrary => 'KÜTÜPHANE';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'Gün $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün';
  }

  @override
  String get miscProgramCtaActive => 'Aktif';

  @override
  String get miscProgramStart => 'Programa Başla';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ \"$name\" programına başladın';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'Program';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'Gün $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" devam ediyor';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ Gün $day tamamlandı · $_temp0 yeni rutin eklendi';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ Gün $day tamamlandı';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" yeniden başlatıldı';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ \"$name\" programına başladın';
  }

  @override
  String get miscProgramStartButton => 'Programa Başla';

  @override
  String get miscProgramSectionDays => 'GÜNLER';

  @override
  String get miscProgramPauseButton => 'Programı duraklat';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" duraklatıldı — istediğin zaman devam et';
  }

  @override
  String get miscProgramAbandonTitle => 'Program bırakılsın mı?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\" durdurulacak. İlerlemen kayıtlı kalır, yeniden başlayabilirsin.';
  }

  @override
  String get miscCancel => 'Vazgeç';

  @override
  String get miscProgramAbandonConfirm => 'Bırak';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" durduruldu';
  }

  @override
  String get miscProgramAbandonFooter => 'Programı bırak';

  @override
  String miscProgramDayLabel(Object day) {
    return 'Gün $day';
  }

  @override
  String get miscProgramPausedBadge => 'DURAKLATILDI';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" şu an duraklatılmış. İstediğin zaman devam et — kaldığın günden başlayacaksın, kaybolan gün yok.';
  }

  @override
  String get miscProgramResumeButton => 'Devam et';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'BUGÜN — GÜN $day';
  }

  @override
  String get miscProgramTodayDone => 'Bugün tamamlandı ✓';

  @override
  String get miscProgramCompleteToday => 'Bugünü tamamla';

  @override
  String get miscProgramFinishedBadge => 'TAMAMLANDI';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün tamamlandı 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Rutin oluşturucuda kendi rutinini oluştur';

  @override
  String get miscProgramRestartButton => 'Programı tekrar başlat';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'HAFTA $week · MEKTUBUN';
  }

  @override
  String get miscProgramLetterPreparing => 'Mektubun hazırlanıyor…';

  @override
  String get miscZRaporuTopBarLabel => 'Yaşam · Z-Raporu';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 rapor';
  }

  @override
  String get miscZRaporuTitle => 'Günlük Z-Raporu';

  @override
  String get miscZRaporuSubtitle => '5 dakikada gününü özetle';

  @override
  String get miscZRaporuMicroTip =>
      'Günlük Z-Raporunun tutarlılığını artır! Son 7 günde 4 rapor gönderdin.';

  @override
  String get miscZRaporuRecording => 'Kayıt yapılıyor...';

  @override
  String get miscZRaporuTapToSpeak => 'Konuşmak için bas';

  @override
  String get miscZRaporuTextHint => 'Veya buraya yaz...';

  @override
  String get miscZRaporuExtractFields => 'Çıkarılacak alanlar';

  @override
  String get miscZRaporuModuleHealth => 'Sağlık';

  @override
  String get miscZRaporuModuleFinance => 'Finans';

  @override
  String get miscZRaporuModuleEducation => 'Eğitim';

  @override
  String get miscZRaporuModuleLife => 'Yaşam';

  @override
  String get miscZRaporuSubmit => 'Raporumu Gönder';

  @override
  String get miscZRaporuExtractedData => 'Çıkarılan Veriler';

  @override
  String get miscZRaporuPreviousReports => 'Önceki Raporlar';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 veri çıkarıldı';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'Lütfen metin gir veya kayıt yap';

  @override
  String get miscZRaporuProcessing => 'Rapor işleniyor...';

  @override
  String get miscPaywallDisclaimerHeader => 'BİLGİLENDİRME';

  @override
  String get miscPaywallDisclaimerBody =>
      'Abonelik, dönem sonunda otomatik yenilenir; istediğin an iptal edebilirsin. Ödeme App Store / Google Play üzerinden alınır. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'Cayma hakkı';

  @override
  String get miscPaywallTermsOfUse => 'Kullanım koşulları';

  @override
  String get miscPaywallPrivacyNotice => 'KVKK aydınlatma';

  @override
  String get miscPaywallFree => 'Ücretsiz';

  @override
  String get miscPaywallProductUnavailable =>
      'Seçilen ürün şu anda mağazadan getirilemiyor. Birkaç saniye sonra tekrar dene.';

  @override
  String get miscPaywallPurchasePending =>
      'Satın alma onay bekliyor. Onaylandığında bilgilendirileceksin.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'Geri yükleme başarısız: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain Premium bir özellik';
  }

  @override
  String get miscPaywallLockedBody =>
      'Tüm alanların kilidini açmak ve gelişmiş analitiğe erişmek için aboneliğini başlat.';

  @override
  String get miscPaywallUpgrade => 'Yükselt';

  @override
  String get miscWeeklyTopBarLabel => 'Yaşam · Yansıma';

  @override
  String get miscWeeklyTitle => 'Z-Raporu';

  @override
  String get miscWeeklySectionEssence => 'BU HAFTANIN ÖZÜ';

  @override
  String get miscWeeklyAiRoleTag => 'YANSIMA · AI';

  @override
  String get miscWeeklySectionRetreat => 'HAFTALIK YANSIMA';

  @override
  String get miscErrorStateTitle => 'Bir şeyler ters gitti';

  @override
  String get onboardingConsentDialogTitle => 'Son onaylar';

  @override
  String get onboardingConsentIntro =>
      'LifeOS\'u kullanmaya başlamadan önce şu onayları alıyoruz:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'Gizlilik politikasını okudum ve kabul ediyorum';

  @override
  String get onboardingConsentPrivacyLink => 'Gizlilik politikasını oku';

  @override
  String get onboardingConsentTermsTitle =>
      'Kullanım koşullarını kabul ediyorum';

  @override
  String get onboardingConsentTermsLink => 'Koşulları oku';

  @override
  String get onboardingConsentAiTitle =>
      'AI özelliklerini etkinleştir (sorguların bir AI servisinde işlenir)';

  @override
  String get onboardingConsentAiHint =>
      'Geçmiş verin AI eğitiminde KULLANILMAZ. Sonra Ben → Gizlilik\'ten kapatabilirsin.';

  @override
  String get onboardingConsentSyncTitle => 'Bulut eşitlemesi (opsiyonel)';

  @override
  String get onboardingConsentSyncHint =>
      'Cihazlar arası eşitleme için. İstemezsen kapalı bırak.';

  @override
  String get onboardingConsentCancelButton => 'İptal';

  @override
  String get onboardingConsentConfirmButton => 'Onayla & Başla';

  @override
  String get onboardingRecoTopBar => 'Senin için öneri';

  @override
  String get onboardingRecoTitle => 'Nereden başlayalım?';

  @override
  String get onboardingRecoSubtitle =>
      'Bir alan seç — bilim destekli bir başlangıç seti önereyim.';

  @override
  String get onboardingRecoFocusSleep => 'Daha iyi uyku';

  @override
  String get onboardingRecoFocusFitness => 'Hareket';

  @override
  String get onboardingRecoFocusMind => 'Zihin / stres';

  @override
  String get onboardingRecoFocusLearning => 'Öğrenme / odak';

  @override
  String get onboardingRecoFocusNutrition => 'Beslenme';

  @override
  String get onboardingRecoFocusNewHabit => 'Yeni alışkanlık';

  @override
  String get onboardingRecoSeededNote =>
      'Başlangıçta verdiğin cevaplara göre seçildi — istersen değiştir.';

  @override
  String get onboardingRecoDailyTimeLabel => 'GÜNLÜK ZAMAN';

  @override
  String get onboardingRecoTimeLow => 'Az · 5 dk';

  @override
  String get onboardingRecoTimeMedium => 'Orta · 15 dk';

  @override
  String get onboardingRecoTimeHigh => 'Bol · 45 dk';

  @override
  String get onboardingRecoStructureTitle => 'Rehberli program istiyorum';

  @override
  String get onboardingRecoStructureSubtitle =>
      'Çok günlü, kademeli bir yolculuk ekler.';

  @override
  String get onboardingRecoForYouLabel => 'SENİN İÇİN';

  @override
  String get onboardingRecoProgramLabel => 'PROGRAM';

  @override
  String get onboardingRecoProgramSubtitle => 'Rehberli yolculuk';

  @override
  String get onboardingRecoRoutinesLabel => 'RUTİNLER';

  @override
  String get onboardingRecoAddAllButton => 'Hepsini ekle';

  @override
  String get onboardingRecoSkip => 'Şimdilik geç';

  @override
  String get onboardingPersonaHeaderLabel => 'KİMLİK SEÇİMİ';

  @override
  String get onboardingPersonaTitle => 'Sen kimsin?';

  @override
  String get onboardingPersonaSubtitle =>
      'Seçimin LifeOS\'u senin etrafında kurar — panolar, varsayılan hedefler ve AI önerileri buna göre şekillenir.';

  @override
  String get onboardingPersonaConfirmEmpty => 'BİR KİMLİK SEÇ';

  @override
  String get onboardingPersonaConfirmSelected => 'KİMLİĞİMİ ONAYLA →';

  @override
  String get onboardingPersonaAthleteTitle => 'Sporcu';

  @override
  String get onboardingPersonaAthleteTagline =>
      'Performans, toparlanma, antrenman';

  @override
  String get onboardingPersonaProfessionalTitle => 'Profesyonel';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'Verimlilik, finans, denge';

  @override
  String get onboardingPersonaStudentTitle => 'Öğrenci';

  @override
  String get onboardingPersonaStudentTagline => 'Çalışma, bilgi kartları, odak';

  @override
  String get onboardingPersonaParentTitle => 'Ebeveyn';

  @override
  String get onboardingPersonaParentTagline => 'Aile, rutin, planlama';

  @override
  String get onboardingPersonaRetireeTitle => 'Emekli';

  @override
  String get onboardingPersonaRetireeTagline => 'Sağlık, sosyal, hobi';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'Girişimci';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, metrikler, büyüme';

  @override
  String get onboardingPersonaCustomTitle => 'Özel';

  @override
  String get onboardingPersonaCustomTagline => 'Tüm panolar açık, sen kur';

  @override
  String get onboardingHealthAppBarTitle => 'Sağlık Profili';

  @override
  String get onboardingHealthStep1Title => 'Temel Bilgiler';

  @override
  String get onboardingHealthStep1Desc =>
      'BMR ve TDEE\'ni doğru hesaplamak için bunlara ihtiyacımız var.';

  @override
  String get onboardingHealthFillAllError => 'Lütfen tüm alanları doldur';

  @override
  String get onboardingHealthGenderMale => 'Erkek';

  @override
  String get onboardingHealthGenderFemale => 'Kadın';

  @override
  String get onboardingHealthFieldAge => 'Yaş';

  @override
  String get onboardingHealthFieldHeight => 'Boy';

  @override
  String get onboardingHealthFieldWeight => 'Kilo';

  @override
  String get onboardingHealthStep2Title => 'Tıbbi Geçmiş';

  @override
  String get onboardingHealthStep2Desc =>
      'Aktif bir rahatsızlık, alerji veya ilaç var mı?';

  @override
  String get onboardingHealthAddMedicalItem => 'Tıbbi Öğe Ekle (Opsiyonel)';

  @override
  String get onboardingHealthStep3Title => 'Birincil Hedef';

  @override
  String get onboardingHealthStep3Desc => 'Neyi başarmaya çalışıyorsun?';

  @override
  String get onboardingHealthGoalCut => 'Yağ Yakımı';

  @override
  String get onboardingHealthGoalBulk => 'Kütle Artışı';

  @override
  String get onboardingHealthGoalMaintain => 'Koruma';

  @override
  String get onboardingHealthGoalRecomp => 'Rekompozisyon';

  @override
  String get onboardingHealthStep4Title => 'Aktivite Seviyesi';

  @override
  String get onboardingHealthStep4Desc => 'Ortalama ne kadar aktifsin?';

  @override
  String get onboardingHealthActivitySedentary => 'Hareketsiz (1.2)';

  @override
  String get onboardingHealthActivityLight => 'Hafif (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'Orta (1.55)';

  @override
  String get onboardingHealthActivityActive => 'Aktif (1.725)';

  @override
  String get onboardingHealthStep5Title => 'Beslenme Tercihi';

  @override
  String get onboardingHealthStep5Desc =>
      'Makro besinlerini nasıl dağıtmayı tercih edersin?';

  @override
  String get onboardingHealthDietBalanced => 'Dengeli';

  @override
  String get onboardingHealthDietHighProtein => 'Yüksek Protein';

  @override
  String get onboardingHealthDietLowCarb => 'Düşük Karbonhidrat';

  @override
  String get onboardingHealthStep6Title => 'Antrenman Yapısı';

  @override
  String get onboardingHealthStep6Desc =>
      'Haftalık antrenman bölümünü tanımla.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'Bölüm yapısı taslağı... Şimdilik İleri\'ye dokun.';

  @override
  String get onboardingHealthStep7Title => 'Egzersiz Oluşturucu';

  @override
  String get onboardingHealthStep7Desc => 'Her gün için egzersizlerini seç.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'Rutin oluştur... Kardiyoya geçmek için İleri\'ye dokun';

  @override
  String get onboardingHealthStep8Title => 'Kardiyo Hedefi';

  @override
  String get onboardingHealthStep8Desc => 'Haftalık hedef dakika.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'Dakika / Hafta';

  @override
  String get onboardingHealthStep9Title => 'Su Hedefi';

  @override
  String get onboardingHealthStep9Desc =>
      'Vücut ağırlığının her kg\'ı için 35ml öneriyoruz.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / Gün';

  @override
  String get onboardingHealthStep10Title => 'Uyku Hedefi';

  @override
  String get onboardingHealthStep10Desc => 'Gece başına 7-9 saat hedefle.';

  @override
  String get onboardingHealthFieldHours => 'Saat';

  @override
  String get onboardingHealthStep11Title => 'Gözden Geçir & Motoru Kur';

  @override
  String get onboardingHealthStep11Desc =>
      'Hesaplanan referans değerlerin burada.';

  @override
  String get onboardingHealthSummaryGoal => 'Hedef';

  @override
  String get onboardingHealthSummaryTargetCalories => 'Hedef Kalori';

  @override
  String get onboardingHealthSummaryProtein => 'Protein';

  @override
  String get onboardingHealthSummaryFat => 'Yağ';

  @override
  String get onboardingHealthSummaryCarbs => 'Karbonhidrat';

  @override
  String get onboardingHealthSubmitBuilding => 'Oluşturuluyor...';

  @override
  String get onboardingHealthSubmitButton => 'Kurulumu Tamamla';

  @override
  String get onboardingWizardBack => 'Geri';

  @override
  String get onboardingFinanceAppBarTitle => 'Finans Kurulumu';

  @override
  String get onboardingFinanceSkip => 'Atla';

  @override
  String get onboardingFinanceStep1Title => 'Gelir Türü';

  @override
  String get onboardingFinanceStep1Subtitle =>
      'Birincil gelirini nasıl elde ediyorsun?';

  @override
  String get onboardingFinanceIncomeSalary => 'Maaş';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'Serbest Çalışan';

  @override
  String get onboardingFinanceIncomeMixed => 'Karma';

  @override
  String get onboardingFinancePayFreqLabel => 'ÖDEME SIKLIĞI';

  @override
  String get onboardingFinancePayWeekly => 'Haftalık';

  @override
  String get onboardingFinancePayBiweekly => 'İki Haftalık';

  @override
  String get onboardingFinancePayMonthly => 'Aylık';

  @override
  String get onboardingFinanceStep2Title => 'Aylık Rakamlar';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'Yaklaşık aylık tutarlarını gir.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'Aylık Gelir';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'Aylık Sabit Giderler';

  @override
  String get onboardingFinanceDailyNetBudget => 'Günlük Net Bütçe';

  @override
  String get onboardingFinanceStep3Title => 'Yükümlülükler';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'Aktif borcun veya süregelen yükümlülüğün var mı?';

  @override
  String get onboardingFinanceDebtNo => 'Borç Yok';

  @override
  String get onboardingFinanceDebtYes => 'Borç Var';

  @override
  String get onboardingFinanceObligationLabel => 'YÜKÜMLÜLÜK SEVİYESİ';

  @override
  String get onboardingFinanceLevelLow => 'Düşük';

  @override
  String get onboardingFinanceLevelMedium => 'Orta';

  @override
  String get onboardingFinanceLevelHigh => 'Yüksek';

  @override
  String get onboardingFinanceStep4Title => 'Risk Profili';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'Yatırım riskine ne kadar rahat yaklaşıyorsun?';

  @override
  String get onboardingFinanceRiskConservative => 'Korumacı';

  @override
  String get onboardingFinanceRiskBalanced => 'Dengeli';

  @override
  String get onboardingFinanceRiskAggressive => 'Agresif';

  @override
  String get onboardingFinanceHorizonLabel => 'YATIRIM VADESİ';

  @override
  String get onboardingFinanceHorizonShort => 'Kısa (< 2 yıl)';

  @override
  String get onboardingFinanceHorizonMedium => 'Orta (2-5 yıl)';

  @override
  String get onboardingFinanceHorizonLong => 'Uzun (5+ yıl)';

  @override
  String get onboardingFinanceStep5Title => 'Portföy';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'İstersen mevcut varlıklarını ekle. Bu adımı atlayabilirsin.';

  @override
  String get onboardingFinanceAddAsset => 'Varlık Ekle';

  @override
  String get onboardingFinanceStep6Title => 'Tasarruf Hedefleri';

  @override
  String get onboardingFinanceStep6Subtitle => 'Finansal hedeflerini belirle.';

  @override
  String get onboardingFinanceSavingsRate => 'Tasarruf Oranı';

  @override
  String get onboardingFinanceEmergencyFund => 'Acil Durum Fonu';

  @override
  String get onboardingFinanceMonthlySavings => 'Aylık Tasarruf';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'Acil Durum Fonu Hedefi';

  @override
  String get onboardingFinanceStep7Title => 'Gözden Geçir & Oluştur';

  @override
  String get onboardingFinanceStep7Subtitle => 'Finans ortamın hazır.';

  @override
  String get onboardingFinanceSubmitButton => 'Kurulumu Bitir';

  @override
  String get onboardingFinanceSummaryIncomeType => 'Gelir Türü';

  @override
  String get onboardingFinanceSummaryPayFreq => 'Ödeme Sıklığı';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'Sabit Giderler';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'Risk Profili';

  @override
  String get onboardingFinanceSummaryHorizon => 'Vade';

  @override
  String get onboardingFinanceSummaryAssets => 'Varlıklar';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'Hedef Tasarruf';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'Varlık Ekle';

  @override
  String get onboardingFinanceAssetFieldType => 'Tür';

  @override
  String get onboardingFinanceAssetFieldName => 'Ad (opsiyonel)';

  @override
  String get onboardingFinanceDialogCancel => 'İptal';

  @override
  String get onboardingFinanceDialogAdd => 'Ekle';

  @override
  String get routinesTopBarTitle => 'Rutinlerim';

  @override
  String get routinesNewFab => 'Yeni rutin';

  @override
  String get routinesModuleAll => 'Hepsi';

  @override
  String get routinesModuleHealth => 'Sağlık';

  @override
  String get routinesModuleLife => 'Yaşam';

  @override
  String get routinesModuleEducation => 'Eğitim';

  @override
  String get routinesModuleFinance => 'Finans';

  @override
  String get routinesActiveHeading => 'Aktif rutinler';

  @override
  String get routinesSearchHint => 'Rutin ara…';

  @override
  String get routinesNoFilterMatch => 'Filtrelere uyan rutin yok';

  @override
  String get routinesEmptyTitle => 'Henüz rutinin yok';

  @override
  String get routinesEmptySubtitle =>
      'Şablon kütüphanesinden seç ya da sıfırdan kendine özel rutin yarat.';

  @override
  String get routinesBrowseTemplates => 'Şablonlara göz at';

  @override
  String get routinesDeleteDialogTitle => 'Rutin silinsin mi?';

  @override
  String get routinesCancel => 'Vazgeç';

  @override
  String get routinesDelete => 'Sil';

  @override
  String get routinesGentleStreakTooltip => 'Esnek seri: 1 atlama serbest';

  @override
  String get routinesCompleteTodayTooltip => 'Bugün tamamla';

  @override
  String get routinesDetailTopBarTitle => 'Rutin';

  @override
  String get routinesPillCritical => 'Kritik';

  @override
  String get routinesPillGentleStreak => 'Esnek seri';

  @override
  String get routinesPillStrictStreak => 'Kesintisiz seri';

  @override
  String get routinesHeatmapSectionLabel => 'SON 12 HAFTA';

  @override
  String get routinesConsistencySectionLabel =>
      'TUTARLILIK · 7 GÜNLÜK ORTALAMA';

  @override
  String get routinesEditButton => 'Düzenle';

  @override
  String get routinesCompleteTodayButton => 'Bugün tamamla';

  @override
  String get routinesDeleteRoutineButton => 'Rutini sil';

  @override
  String get routinesTemplateSourceLabel => 'ŞABLON KAYNAĞI';

  @override
  String get routinesIdentityLabel => 'KİMLİK · NEDEN';

  @override
  String get routinesNotesLabel => 'NOTLAR';

  @override
  String get routinesConsistencyChartEmpty =>
      'Birkaç gün tamamladıkça tutarlılık eğrin burada belirir.';

  @override
  String get routinesBuilderEditTopBar => 'Düzenle';

  @override
  String get routinesBuilderNewTopBar => 'Yeni Rutin';

  @override
  String get routinesBuilderEditHeading => 'Rutini düzenle';

  @override
  String get routinesBuilderNewHeading => 'Sıfırdan rutin';

  @override
  String get routinesBuilderEditSubtitle =>
      'Bu rutinin alanlarını güncelle. Geçmiş tamamlamalar korunur.';

  @override
  String get routinesBuilderNewSubtitle =>
      'Bir şablon yerine kendi yapındakini ekle. Her şey tek ekranda.';

  @override
  String get routinesBuilderNameLabel => 'Adı';

  @override
  String get routinesBuilderNameHint => 'örn. Sabah 10 dk meditasyon';

  @override
  String get routinesBuilderIdentityLabel => 'Kimlik · Neden (opsiyonel)';

  @override
  String get routinesBuilderIdentityHelp =>
      'Bu rutin seni kim yapıyor? Kimlik temelli alışkanlıklar daha kalıcıdır.';

  @override
  String get routinesBuilderIdentityHint =>
      'örn. Sağlıklı ve disiplinli biri olmak istiyorum';

  @override
  String get routinesBuilderTrackTypeLabel => 'Nasıl izlersin?';

  @override
  String get routinesKindCheckbox => 'Tik';

  @override
  String get routinesKindQuantity => 'Sayı';

  @override
  String get routinesKindDuration => 'Süre (dk)';

  @override
  String get routinesKindTargetByDate => 'Tarihli';

  @override
  String get routinesKindAvoid => 'Bırakma';

  @override
  String get routinesHealthSourceSteps => 'Adım';

  @override
  String get routinesHealthSourceSleep => 'Uyku';

  @override
  String get routinesHealthSourceWorkout => 'Antrenman';

  @override
  String get routinesModuleLifeChip => 'Yaşam';

  @override
  String get routinesWeekdayMon => 'Pzt';

  @override
  String get routinesWeekdayTue => 'Sal';

  @override
  String get routinesWeekdayWed => 'Çar';

  @override
  String get routinesWeekdayThu => 'Per';

  @override
  String get routinesWeekdayFri => 'Cum';

  @override
  String get routinesWeekdaySat => 'Cmt';

  @override
  String get routinesWeekdaySun => 'Paz';

  @override
  String get routinesBuilderNotFoundSnack => 'Rutin bulunamadı';

  @override
  String get routinesBuilderNameRequiredSnack => 'Rutinin bir adı olmalı';

  @override
  String get routinesBuilderPickDaySnack => 'En az bir gün seç';

  @override
  String get routinesAvoidExplainer =>
      'Bırakma rutini: yapmak istemediğin bir şeyden kaçınırsın (alkol, ekran, sigara…). Temiz geçen her günü işaretle — serin \"temiz gün\" sayar.';

  @override
  String get routinesTargetHint3 => 'Hedef (örn. 3)';

  @override
  String get routinesUnitHintGlass => 'Birim (örn. bardak)';

  @override
  String get routinesDurationHint20 => 'Süre dakika (örn. 20)';

  @override
  String get routinesTargetHint5 => 'Hedef (örn. 5)';

  @override
  String get routinesUnitHintKg => 'Birim (örn. kg)';

  @override
  String get routinesPickEndDate => 'Bitiş tarihi seç';

  @override
  String get routinesHealthAutoLabel =>
      'Sağlık verisinden otomatik tamamla (opsiyonel)';

  @override
  String get routinesHealthStepsExplainer =>
      'Apple Health / Health Connect günlük adımın 7.000\'i geçince bu rutini otomatik işaretler. İzin cihazda istenir.';

  @override
  String get routinesHealthSleepExplainer =>
      'Gece uykun 6 saati (360 dk) geçince bu rutin otomatik tamamlanır. İzin cihazda istenir.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'O gün kayıtlı bir antrenman olduğunda bu rutin otomatik tamamlanır. İzin cihazda istenir.';

  @override
  String get routinesAreaLabel => 'Hangi alan?';

  @override
  String get routinesFrequencyLabel => 'Sıklık';

  @override
  String get routinesFreqDailySegment => 'Her gün';

  @override
  String get routinesFreqSpecificDaysSegment => 'Belirli günler';

  @override
  String get routinesDescriptionLabel => 'Açıklama (opsiyonel)';

  @override
  String get routinesDescriptionHint => 'örn. Her gün uyanır uyanmaz';

  @override
  String get routinesReminderLabel => 'Hatırlatma';

  @override
  String get routinesReminderNone => 'Hatırlatma yok (ekle)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'Genelde $time civarında kaydediyorsun';
  }

  @override
  String get routinesReminderUseSuggestion => 'Kullan';

  @override
  String get routinesCriticalLabel => 'Kritik rutin';

  @override
  String get routinesCriticalSub =>
      'Bu rutini atlamak güne \"yarıda\" puanı verir';

  @override
  String get routinesGentleStreakLabel => 'Esnek seri';

  @override
  String get routinesGentleStreakSub =>
      'Açık: 1 atlama serbest. Kapalı: bir günü kaçırmak seriyi sıfırlar.';

  @override
  String get routinesSaveChangesButton => 'Değişiklikleri Kaydet';

  @override
  String get routinesSaveRoutineButton => 'Rutini Kaydet';

  @override
  String get routinesInsightsTopBar => 'İçgörüler';

  @override
  String get routinesInsightsEmpty =>
      'Henüz rutin yok. Birkaç rutin ekleyip tamamladıkça içgörülerin burada belirir.';

  @override
  String get routinesInsightsHeading => 'Rutin İçgörüleri';

  @override
  String get routinesStatActive => 'Aktif rutin';

  @override
  String get routinesStatTotalCompletions => 'Toplam tamamlama';

  @override
  String get routinesStatLast30 => 'Son 30 gün';

  @override
  String get routinesStatConsistency => 'Tutarlılık';

  @override
  String get routinesInsightMostConsistent => 'En istikrarlı';

  @override
  String get routinesInsightStrongestWeekday => 'En güçlü günün';

  @override
  String get routinesModuleBreakdownLabel => 'MODÜL DAĞILIMI';

  @override
  String get routinesHealthSectionLabel => 'SAĞLIK';

  @override
  String get routinesHealthSyncDescription =>
      'Apple Health / Health Connect\'ten adım, uyku ve antrenman verisini okuyup eşleşen rutinleri otomatik tamamlar. İzin cihazda istenir.';

  @override
  String get routinesHealthSyncFailed =>
      'Sağlık verisi okunamadı — cihazda izin gerekli.';

  @override
  String get routinesHealthSyncNoMatch =>
      'Tamamlanacak eşleşen sağlık verisi bulunamadı.';

  @override
  String get routinesHealthSyncBusy => 'Eşitleniyor…';

  @override
  String get routinesHealthSyncButton => 'Sağlık verisiyle eşitle';

  @override
  String get routinesValueCheckInEnterValue => 'Bugünkü değeri gir';

  @override
  String get routinesValueCheckInValueHint => 'Değer';

  @override
  String get routinesValueCheckInNoteHint => 'Not (opsiyonel)';

  @override
  String get routinesValueCheckInInvalidNumber => 'Geçerli bir sayı gir';

  @override
  String get routinesValueCheckInCancel => 'Vazgeç';

  @override
  String get routinesSaveButton => 'Kaydet';

  @override
  String get routinesTodaySectionLabel => 'RUTİNLERİM';

  @override
  String get routinesTodaySeeAll => 'Tümünü gör';

  @override
  String get routinesTodayEmptyTitle => 'Henüz rutinin yok';

  @override
  String get routinesTodayEmptySubtitle =>
      'Şablon kütüphanesinden seç ya da kendi rutinini oluştur';

  @override
  String get routinesTodayGentleStreakTooltip => 'Esnek seri';

  @override
  String get routinesTodayCompleteTooltip => 'Tamamla';

  @override
  String get routinesMonthJan => 'Oca';

  @override
  String get routinesMonthFeb => 'Şub';

  @override
  String get routinesMonthMar => 'Mar';

  @override
  String get routinesMonthApr => 'Nis';

  @override
  String get routinesMonthMay => 'May';

  @override
  String get routinesMonthJun => 'Haz';

  @override
  String get routinesMonthJul => 'Tem';

  @override
  String get routinesMonthAug => 'Ağu';

  @override
  String get routinesMonthSep => 'Eyl';

  @override
  String get routinesMonthOct => 'Eki';

  @override
  String get routinesMonthNov => 'Kas';

  @override
  String get routinesMonthDec => 'Ara';

  @override
  String get settingsTopBarTitle => 'Ayarlar';

  @override
  String get settingsHeroTitle => 'Ben.';

  @override
  String get settingsSectionProfile => 'PROFİL';

  @override
  String get settingsRowIdentityTitle => 'Kimliğin';

  @override
  String get settingsRowIdentitySub => 'Biyometriler, hedefler, uyku aralığı';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Arşivlenen kategoriler';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'Arşivlediklerini gör ve geri getir';

  @override
  String get settingsRowMentorPersonaTitle => 'Mentor kişiliği';

  @override
  String get settingsRowMentorPersonaSub => 'AI koçluk tonunu seç';

  @override
  String get settingsRowAiMemoryTitle => 'AI Hafızası';

  @override
  String get settingsRowAiMemorySub =>
      'AI\'ın senin hakkında hatırladığı bilgiler';

  @override
  String get settingsRowRoutinesTitle => 'Rutinlerim';

  @override
  String get settingsRowRoutinesSub => 'Aktif rutinleri gör, tamamla, düzenle';

  @override
  String get settingsRowInsightsTitle => 'İçgörüler';

  @override
  String get settingsRowInsightsSub =>
      'Tutarlılık, en istikrarlı rutin, modül dağılımı';

  @override
  String get settingsRowBrainSetupTitle => 'Beyin Kurulumu';

  @override
  String get settingsRowBrainSetupSub =>
      'Sağlık profili + şu anki/hayalimdeki ben + hedeflerle beyni tohumla';

  @override
  String get settingsRowBrainInsightsTitle => 'Beyin İçgörüleri';

  @override
  String get settingsRowBrainInsightsSub =>
      'Alanlar arası örüntüler + beyne kişisel soru sor';

  @override
  String get settingsRowZReportTitle => 'Z-Rapor (Günlük)';

  @override
  String get settingsRowZReportSub =>
      'Akşam sesli/yazılı raporla günü beyne işle';

  @override
  String get settingsRowBrainSettingsTitle => 'Beyin Ayarları';

  @override
  String get settingsRowBrainSettingsSub => 'Gizlilik + beyni sıfırla';

  @override
  String get settingsRowProgramsTitle => 'Programlar';

  @override
  String get settingsRowProgramsSub =>
      'Çok günlük programlar — 21 günlük sabah yenilenmesi, vb.';

  @override
  String get settingsSectionFinance => 'FİNANS';

  @override
  String get settingsRowCategoryRulesTitle => 'Otomatik kategori kuralları';

  @override
  String get settingsRowCategoryRulesSub => 'İşletme → kategori atama';

  @override
  String get settingsRowSubscriptionsTitle => 'Abonelikler';

  @override
  String get settingsRowSubscriptionsSub =>
      'Aktif + kullanılmayan abonelik takibi';

  @override
  String get settingsSectionAccount => 'HESAP';

  @override
  String get settingsRowSignInTitle => 'Giriş yap / Kayıt ol';

  @override
  String get settingsRowSignInSub => 'Bulut eşitlemesi için';

  @override
  String get settingsRowSignOutTitle => 'Oturumu kapat';

  @override
  String get settingsRowSignOutSub => 'Bulut eşitlemesi bu cihazda durur';

  @override
  String get settingsSignOutDialogTitle => 'Oturum kapatılsın mı?';

  @override
  String get settingsSignOutDialogBody =>
      'Yerel verilerin bu cihazda kalır. Tekrar giriş yapana kadar bulut eşitlemesi durur.';

  @override
  String get settingsSignedOutSnack => 'Oturum kapatıldı.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'Bu cihazda oturum kapatıldı. Sunucudaki oturum iptali doğrulanamadı.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'Sağlayıcı bilgileri kaldırılamadı. Oturumu kapatmayı yeniden dene.';

  @override
  String get settingsRowPlansTitle => 'Planlar / Yükselt';

  @override
  String get settingsRowPlansSub => 'Ücretsiz / Premium — mağaza seçenekleri';

  @override
  String get settingsSectionData => 'VERİ';

  @override
  String get settingsRowCategoriesTitle => 'Kategoriler';

  @override
  String get settingsRowCategoriesSub => 'Aktif + arşivli takip kategorileri';

  @override
  String get settingsRowTrackersTitle => 'Özel ölçümler';

  @override
  String get settingsRowTrackersSub =>
      'Kendi günlük metriklerinle her şeyi takip et';

  @override
  String get settingsRowTemplateLibraryTitle => 'Şablon kütüphanesi';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ hazır plan · antrenman, beslenme, finans, alışkanlık';

  @override
  String get settingsRowSyncNowTitle => 'Şimdi eşitle';

  @override
  String get settingsRowSyncNowSub => 'Bulutla elle eşitleme';

  @override
  String get settingsSyncStartedSnack => 'Eşitleme başlatıldı.';

  @override
  String get settingsSyncDoneSnack => 'Eşitleme tamamlandı — verilerin güncel.';

  @override
  String get settingsSyncHeldSub =>
      'Bazı kayıtlar bekletiliyor — incelemek için dokun';

  @override
  String get settingsSyncHeldDialogTitle => 'Bekletilen kayıtlar';

  @override
  String get settingsSyncHeldDialogBody =>
      'Bu cihaz 30 günden uzun süre çevrimdışı kaldı; sunucuda artık olmayan bazı kayıtlar yüklenmedi — başka bir cihaz bunları silmiş olabilir. Yeniden eşitleme önce bu cihaza yedek alır, sonra sunucudaki tam durumu yükler (sunucu geçerlidir, silinmiş kayıtlar silinmiş kalır) ve gönderilmemiş değişikliklerini yeniden yollar. Başka yerde silinmiş kayıtlara ait değişiklikler atılır.';

  @override
  String get settingsSyncResyncAction => 'Yeniden eşitle';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued',
      one: '$requeued',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded',
      one: '$discarded',
    );
    return 'Yeniden eşitleme tamam: $_temp0 değişiklik yeniden gönderildi, $_temp1 değişiklik kayıt başka yerde silindiği için atıldı. Yedek bu cihazda durur.';
  }

  @override
  String get syncBackupsTitle => 'Eşitleme yedekleri';

  @override
  String get syncBackupsIntro =>
      'Her yeniden eşitlemeden önce gönderilmemiş değişiklikler ve bekletilen kayıtlar bu cihazda saklanır. Geri yükleme onları yeniden yazar ve tekrar gönderir; yedek durur.';

  @override
  String get syncBackupsEmpty =>
      'Henüz yedek yok. İlk yeniden eşitlemede burada görünür.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 kayıt';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count kayıt daha';
  }

  @override
  String get syncBackupsRestoreAction => 'Geri yükle';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored',
      one: '$restored',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      one: '$skipped',
    );
    return '$_temp0 kayıt geri yüklendi, $_temp1 atlandı (kalıcı silinmiş ya da ölçümü yok).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'Geri yükleme bu kayıtların şu anki sürümünü bu cihazda ve eşitlemeden sonra diğer cihazlarında ezer. Devam edilsin mi?';

  @override
  String get settingsSyncBackupsRowTitle => 'Eşitleme yedekleri';

  @override
  String get settingsSyncBackupsRowSub =>
      'Yeniden eşitlemeden önce saklanan kayıtlar';

  @override
  String get settingsSyncQuotaSnack =>
      'Bulut alanı doldu. Yeni kayıtlar ve uzayan değişiklikler yalnızca bu cihazda kalıyor. Yer açmak için Arşiv Merkezi içinde kategorileri kalıcı olarak sil. Diğer cihazlarındaki değişiklikler gelmeye devam ediyor.';

  @override
  String get settingsSyncTooLargeSnack =>
      'Bir kayıt eşitlenemeyecek kadar büyük. Bu cihazda kalıyor ve diğerlerini durdurmuyor.';

  @override
  String get settingsSyncQuotaRowSub =>
      'Bulut alanı dolu: yeni kayıtlar bu cihazda kalıyor';

  @override
  String get settingsSyncPausedSub =>
      'Eşitleme bizim tarafta duraklatıldı. Verilerin bu cihazda güvende';

  @override
  String get settingsSyncPausedSnack =>
      'Eşitleme bizim tarafta bir süreliğine duraklatıldı. Verilerin bu cihazda güvende, hiçbir şey kaybolmadı. Daha sonra kendiliğinden sürecek.';

  @override
  String get syncReviewTitle => 'İki cihazda değişenler';

  @override
  String syncReviewRowSub(int count) {
    return 'Bakılacak: $count';
  }

  @override
  String get syncReviewIntro =>
      'İki cihazın aynı kaydı değiştirdi ya da bu cihaz kendi sürümünü okuyamadı. Geçerli sürüm üsttedir. Öbürü burada durur ve gördükten 30 gün sonra silinir.';

  @override
  String get syncReviewClock =>
      'Hangisinin sonra olduğunu cihazların saati belirler. Saatlerden biri yanlışsa yanlış sürüm geçerli olabilir.';

  @override
  String get syncReviewSeenBefore => 'Görülenler';

  @override
  String get syncReviewMore =>
      'İki sürüm burada gösterilmeyen bir şeyde de ayrılıyor; örneğin simge, renk ya da sıklık.';

  @override
  String get syncReviewEmpty => 'Bakılacak bir şey yok.';

  @override
  String get syncReviewCounts => 'Bu sürüm geçerli';

  @override
  String get syncReviewOther => 'Bu sürüm geçerli değil';

  @override
  String get syncReviewThisDevice => 'Bu cihaz';

  @override
  String get syncReviewOtherDevice => 'Öbür cihaz';

  @override
  String get syncReviewDeleted => 'Silindi';

  @override
  String get syncReviewSeen => 'Gördüm';

  @override
  String syncReviewDropped(int count) {
    return 'Liste dolduğu için kalmayan eski sürümler: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'LifeOS\'un daha yeni bir sürümüyle kaydedilen: $count. Görmek için uygulamayı güncelle.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'Okunamayan: $count. Sunucuda duruyorlar; yeniden deneyeceğiz.';
  }

  @override
  String get syncRefusedNotYours =>
      'Başka bir hesaba ait kayıtlar gösterilmedi.';

  @override
  String get syncUpdateAppSnack =>
      'Eşitleme tamam. Bazı kayıtlar için LifeOS\'un daha yeni sürümü gerekiyor: uygulamayı güncelle.';

  @override
  String get settingsRowExportTitle => 'Dışa aktar';

  @override
  String get settingsRowExportSub => 'JSON / CSV indirme';

  @override
  String get settingsRowDoctorReportTitle => 'Doktor raporu (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'Sağlık verinin temiz bir özetini paylaş';

  @override
  String get doctorReportPeriodTitle => 'Rapor aralığı';

  @override
  String get doctorReportPeriod7 => 'Son 7 gün';

  @override
  String get doctorReportPeriod30 => 'Son 30 gün';

  @override
  String get doctorReportPeriod90 => 'Son 90 gün';

  @override
  String get doctorReportNote =>
      'PDF, klinisyenlerle kolay paylaşım için İngilizce oluşturulur. Sen paylaşmadıkça hiçbir şey cihazından çıkmaz.';

  @override
  String get doctorReportGenerate => 'Oluştur ve paylaş';

  @override
  String get settingsRowBackupTitle => 'Yedek';

  @override
  String get settingsRowBackupSub => 'Kısmi yerel yedek';

  @override
  String get settingsRowArchiveTitle => 'Arşiv';

  @override
  String get settingsRowArchiveSub => 'Tüm aylık raporlar';

  @override
  String get settingsSectionDiagnostics => 'TANILAMA';

  @override
  String get settingsRowDiagnosticsTitle => 'Tanılama';

  @override
  String get settingsRowDiagnosticsSub => 'Uygulama durumu ve çökme raporları';

  @override
  String get settingsRowHealthLogsTitle => 'Uygulama günlükleri';

  @override
  String get settingsRowHealthLogsSub => 'Uygulamanın ayrıntılı olay kayıtları';

  @override
  String get settingsRowPrivacyTitle => 'Gizlilik';

  @override
  String get settingsRowPrivacySub =>
      'Veri kontrolleri ve isteğe bağlı çökme raporları';

  @override
  String get settingsRowPrivacyPolicyTitle => 'Gizlilik politikası';

  @override
  String get settingsRowPrivacyPolicySub => 'Veri kullanımı, KVKK, GDPR';

  @override
  String get settingsRowTermsTitle => 'Kullanım koşulları';

  @override
  String get settingsRowTermsSub => 'Hizmet şartları, abonelik kuralları';

  @override
  String get settingsSectionAccountActions => 'HESAP İŞLEMLERİ';

  @override
  String get settingsRowDeleteAccountTitle => 'Hesabımı kalıcı olarak sil';

  @override
  String get settingsRowDeleteAccountSub =>
      'Çevrimiçi silme istenir; bu hesabın bu cihazdaki verileri silinir.';

  @override
  String get settingsAppFooter =>
      'LifeOS · Çevrimdışı öncelikli kişisel yaşam işletim sistemi.';

  @override
  String get settingsDeleteDialogTitle => 'Hesabı sil';

  @override
  String get settingsDeleteConfirmWord => 'SİL';

  @override
  String get settingsDeleteDialogIntro => 'Hesabını silersen şunlar olur:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• Sunucumuzda çevrimiçi hesabının ve eşitlenen kayıtlarının silinmesi istenir. Uygulama bu hesabın bu cihazdaki verilerini ancak sunucu silmeyi doğruladıktan sonra siler; bu telefondaki misafir alanı ve diğer hesaplar kalır. Telefonda başka kimsenin verisi yoksa telefondaki her şey silinir ve uygulama kurulumdan yeniden başlar. Uygulama bunu denetleyemezse yalnız bu hesabın verilerini siler. Eski uygulama sürümlerinden kalan ve hiçbir hesaba ait olmayan dosyalar, telefonu başka biri kullandıkça kalır. Silme başarısız olur ya da doğrulanamazsa bu cihazdaki kayıtların silinmez (dış veri servisleri için kendin girdiğin anahtarlar önce kaldırılır); neyin durduğunu görür ve yeniden deneyebilirsin.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• Aktif aboneliğin VARSA App Store/Play\'den ayrıca iptal etmen gerekir.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• Bu işlem geri alınamaz.';

  @override
  String get settingsDeleteConfirmPrompt =>
      'Onaylamak için aşağıya \"SİL\" yaz:';

  @override
  String get settingsCancelButton => 'İptal';

  @override
  String get settingsDeleteAccountButton => 'Hesabımı sil';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'Hesabının silindiği doğrulanamadı';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'Bu cihazdaki veriler temizlendi. Hesabının ve buluttaki verilerinin silindiğini doğrulayamadık; bunlar hâlâ mevcut olabilir. Silme talebini tekrar göndermek için yeniden giriş yapabilir veya gizlilik politikasındaki iletişim bilgileriyle destek alabilirsin.';

  @override
  String get settingsAccountDeletedSnack =>
      'Hesabın silindi. Oturum kapatılıyor...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'Hesap silinemedi: $error';
  }

  @override
  String get settingsDialogDismissButton => 'Vazgeç';

  @override
  String get settingsDialogConfirmButton => 'Tamam';

  @override
  String get settingsDomainFinance => 'Finans';

  @override
  String get settingsDomainLife => 'Yaşam';

  @override
  String get settingsDomainHealth => 'Sağlık';

  @override
  String get settingsDomainVehicle => 'Araç';

  @override
  String get settingsDomainCalendar => 'Takvim';

  @override
  String get settingsDomainEducation => 'Eğitim';

  @override
  String get settingsMemoryHero => 'AI\'ın hatırladığı.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 BİLGİ KAYITLI';
  }

  @override
  String get settingsMemoryComposerHint => 'Yeni bir bilgi ekle...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'Kaydı doğrulayamadık. Yazdıklarını silmedik.';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'Silme işlemini doğrulayamadık.';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'Bunu yazdığın gibi, kategorisiz kaydedeceğim.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'Tümü · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'Sağlık · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'Finans · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'Eğitim · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'Yaşam · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'Araç · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'Bunlar kayıtlı notların. Buradan not ekleyebilir veya silebilirsin.';

  @override
  String get settingsMemoryCategoriesTitle => 'Hafızanın öğrenebilecekleri';

  @override
  String get settingsMemoryCategoriesSub =>
      'Onayladığın kayıtlardan öğrenilir. Bir kategoriyi kapatınca ondan öğrenilenler silinir.';

  @override
  String get settingsMemoryCategoryRelationships => 'İlişkiler';

  @override
  String get settingsMemoryLearning => 'Kayıtlarımdan öğren';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'Henüz cevap vermedin: açana kadar buradan bir şey öğrenilmez.';

  @override
  String get settingsMemoryReset => 'Hafızayı sıfırla';

  @override
  String get settingsMemoryResetConfirm =>
      'Hafızadaki her şey unutulsun mu? Öğrenilmiş örüntüler kendiliğinden geri gelmez.';

  @override
  String get settingsMemoryDerivedMeta =>
      'Kayıtlarından öğrenildi · o kayıtlar silinirse silinir';

  @override
  String get mentorNoticeTitle => 'Mentorun';

  @override
  String get mentorNoticeBody =>
      'Kayıtlarından çıkan bir gözlem var. Uygulamayı açıp “İçgörü” bölümüne bak.';

  @override
  String get settingsMentorNoticeTitle => 'Mentor bildirimi';

  @override
  String get settingsMentorNoticeSub =>
      'Onayladığın kayıtlardan bir gözlem çıktığında kısa bir not. Gözlemi ve kaynağını uygulamada okursun. Dayanacak kayıt yoksa gönderilmez. “Günlük” seçiliyse ve rutin hatırlatman varsa ayrı gelmez, onun içinde gelir.';

  @override
  String get settingsMentorNoticeDaily => 'Günlük';

  @override
  String get settingsMentorNoticeWeekly => 'Haftalık';

  @override
  String get settingsMentorNoticeOff => 'Kapalı';

  @override
  String get mentorAskSectionLabel => 'KAYITLARINA SOR';

  @override
  String get mentorAskHelper =>
      'Yanıt yalnız onayladığın kayıtlardan kurulur; kaynağı altında yazar. Çevrimdışı çalışır.';

  @override
  String get mentorAskHint => 'ör. uykum nasıl gidiyor?';

  @override
  String get mentorAskButton => 'Sor';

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
      one: '$recentDays',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      one: '$baselineDays',
    );
    return '$label: son 7 günde ortalama $recent ($_temp0 gün), önceki 30 günde $baseline ($_temp1 gün).';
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
      one: '$recentDays',
    );
    return '$label: son 7 günde ortalama $recent ($_temp0 gün); karşılaştıracak önceki kayıt yok.';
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
      one: '$baselineDays',
    );
    return '$label: son 7 günde kayıt yok; önceki 30 günde ortalama $baseline ($_temp0 gün).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: son 37 günde kayıt yok.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'Kaynak: $_temp0 günlük kaydın. Örüntü, neden değildir.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'Bu soruyu kayıtlarından birine bağlayamadım. Kaydın olan alanlar: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'Yanıtlayacak kayıt henüz yok.';

  @override
  String get peopleSuggestLabel => 'Kişi kartına bağla (isteğe bağlı)';

  @override
  String get peopleTitle => 'Kişiler';

  @override
  String get peopleSettingsSub => 'Kişi kartları, yalnız bu cihazda';

  @override
  String get peopleIntro =>
      'Biri hakkında yazdığında onay ekranında onu bir karta bağlayabilirsin. Kartlar bu cihazda kalır, hiçbir yere gönderilmez.';

  @override
  String get peopleEmpty => 'Henüz kişi kartı yok.';

  @override
  String get peopleOff =>
      'Hafıza ayarlarında ilişkiler kapalı; kişi kartları gizli ve ad önerilmiyor.';

  @override
  String peopleMentionCount(int count) {
    return 'Geçtiği kayıt: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'Son: $date';
  }

  @override
  String get peopleDeleteTitle => 'Bu kart silinsin mi?';

  @override
  String get peopleDeleteBody =>
      'Kart ve bağlantıları kaldırılır. Notların kalır.';

  @override
  String get relatedRecordsTitle => 'İlgili kayıtlar';

  @override
  String onThisDayTitle(String date) {
    return 'GEÇEN YIL BUGÜN · $date';
  }

  @override
  String get onThisDaySource => 'Kaynak: o günkü onaylı kayıtların.';

  @override
  String get onThisDayShowFeelings => 'O gün nasıl hissettiğimi göster';

  @override
  String memoryAddedLine(String sentence) {
    return 'Hafızaya eklendi: $sentence';
  }

  @override
  String get memoryAddedUndo => 'Geri al';

  @override
  String memoryProposalLine(String sentence) {
    return 'Hafızada kalsın mı? $sentence';
  }

  @override
  String get memoryProposalKeep => 'Kalsın';

  @override
  String get memoryProposalNo => 'Hayır';

  @override
  String get memoryFactPending => 'Önerildi, sen tutana kadar hafızada değil';

  @override
  String get memoryFactUnsupported =>
      'Sayılar bunu artık taşımıyor · kullanılmıyor';

  @override
  String get memoryFactKept =>
      'Kayıtlarından öğrenildi · hafızada, buradan silebilirsin';

  @override
  String get memoryChatKnowsNothing =>
      'Henüz senin hakkında bir şey öğrenmedim.';

  @override
  String get memoryChatKnows => 'Senin hakkında bildiklerim:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'Bunu unutayım mı? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '“$fact”, “$words” olarak değişsin mi?';
  }

  @override
  String get memoryChatChoose => 'Birkaç şey uyuyor. Hangisini kastediyorsun?';

  @override
  String get memoryChatDone => 'Tamam. Değişiklik hafıza ekranında görünüyor.';

  @override
  String get memoryChatNotFound =>
      'Bildiklerimden hiçbiri bu sözlere uymuyor. Hiçbir şey değişmedi.';

  @override
  String get memoryChatFailed => 'Kaydedilemedi. Hiçbir şey değişmedi.';

  @override
  String get memoryChatUnchanged => 'Peki, hiçbir şey değişmedi.';

  @override
  String get memoryChatForget => 'Unut';

  @override
  String get memoryChatChange => 'Değiştir';

  @override
  String get settingsMentorSaveButton => 'Bir üslup seç';

  @override
  String get settingsMentorSectionLabel => 'MENTOR KİŞİLİĞİ';

  @override
  String get settingsMentorIntroQuote =>
      'Bir ton seç. Aşağıdaki örnekler her üslubu gösterir.';

  @override
  String get settingsMentorPersonaCalmName => 'Sakin Koç';

  @override
  String get settingsMentorPersonaToughName => 'Sert Koç';

  @override
  String get settingsMentorPersonaStoicName => 'Stoik Bilge';

  @override
  String get settingsMentorFooter =>
      'Seçmek için bir üsluba dokun. Seçimini buradan değiştirebilirsin.';

  @override
  String get settingsProfileAppBarTitle => 'Profil';

  @override
  String get settingsProfileSectionPersonal => 'Kişisel Bilgiler';

  @override
  String get settingsProfileFieldFullName => 'Ad Soyad';

  @override
  String get settingsProfileFieldEmail => 'E-posta';

  @override
  String get settingsProfileFieldBirthDate => 'Doğum Tarihi';

  @override
  String get settingsProfileFieldGender => 'Cinsiyet';

  @override
  String get settingsProfileFieldHeight => 'Boy (cm)';

  @override
  String get settingsProfileFieldWeight => 'Kilo (kg)';

  @override
  String get settingsProfileGenderMale => 'Erkek';

  @override
  String get settingsProfileGenderFemale => 'Kadın';

  @override
  String get settingsProfileGenderOther => 'Diğer';

  @override
  String get settingsProfileFieldBloodType => 'Kan Grubu';

  @override
  String get settingsProfileFieldChronicDiseases => 'Kronik Hastalıklar';

  @override
  String get settingsProfileFieldAllergies => 'Alerjiler';

  @override
  String get settingsProfileAllergiesHint => 'Virgülle ayır';

  @override
  String get settingsProfileSectionGoals => 'Hedefler';

  @override
  String get settingsProfileGoalDailyCalories => 'Günlük Kalori';

  @override
  String get settingsProfileGoalDailyWater => 'Günlük Su';

  @override
  String get settingsProfileGoalSleep => 'Uyku Hedefi';

  @override
  String get settingsProfileGoalWeeklyExercise => 'Haftalık Egzersiz';

  @override
  String get settingsProfileGoalMonthlySavings => 'Aylık Tasarruf';

  @override
  String get settingsProfileGoalYearlyReading => 'Yıllık Okuma';

  @override
  String get settingsProfileUnitHours => 'saat';

  @override
  String get settingsProfileUnitDays => 'gün';

  @override
  String get settingsProfileUnitBooks => 'kitap';

  @override
  String get settingsProfileSectionPreferences => 'Tercihler';

  @override
  String get settingsProfileFieldLanguage => 'Dil';

  @override
  String get settingsProfileFieldTheme => 'Tema';

  @override
  String get settingsProfileUpdateButton => 'Profili Güncelle';

  @override
  String get settingsProfileUpdatedSnack => 'Profil güncellendi';

  @override
  String get todayDomainFinance => 'Finans';

  @override
  String get todayDomainEducation => 'Eğitim';

  @override
  String get todayDomainLife => 'Yaşam';

  @override
  String get todayDomainVehicle => 'Araç';

  @override
  String get todayGreetingMorning => 'Günaydın';

  @override
  String get todayGreetingAfternoon => 'Tünaydın';

  @override
  String get todayGreetingEvening => 'İyi akşamlar';

  @override
  String get todayGreetingNight => 'İyi geceler';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün';
  }

  @override
  String get todaySectionQuickAdd => 'HIZLI GİRİŞ';

  @override
  String get todayQuickChipWeight => '+ kilo';

  @override
  String get todayQuickChipMeal => '+ öğün';

  @override
  String get todayQuickChipTransaction => '+ işlem';

  @override
  String get todayQuickChipPomodoro => '+ pomodoro';

  @override
  String get todayQuickChipMood => '+ ruh hâli';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'GÜNLÜK';

  @override
  String get todayJournalHint => 'Bugün aklından neler geçiyor?';

  @override
  String get todayJournalSave => 'Kaydet →';

  @override
  String get todayJournalDefaultTitle => 'Günlük';

  @override
  String get todayMonthJanuary => 'Ocak';

  @override
  String get todayMonthFebruary => 'Şubat';

  @override
  String get todayMonthMarch => 'Mart';

  @override
  String get todayMonthApril => 'Nisan';

  @override
  String get todayMonthMay => 'Mayıs';

  @override
  String get todayMonthJune => 'Haziran';

  @override
  String get todayMonthJuly => 'Temmuz';

  @override
  String get todayMonthAugust => 'Ağustos';

  @override
  String get todayMonthSeptember => 'Eylül';

  @override
  String get todayMonthOctober => 'Ekim';

  @override
  String get todayMonthNovember => 'Kasım';

  @override
  String get todayMonthDecember => 'Aralık';

  @override
  String get todayWeekdayMonday => 'Pazartesi';

  @override
  String get todayWeekdayTuesday => 'Salı';

  @override
  String get todayWeekdayWednesday => 'Çarşamba';

  @override
  String get todayWeekdayThursday => 'Perşembe';

  @override
  String get todayWeekdayFriday => 'Cuma';

  @override
  String get todayWeekdaySaturday => 'Cumartesi';

  @override
  String get todayWeekdaySunday => 'Pazar';

  @override
  String get todayWeekdayShortMon => 'Pzt';

  @override
  String get todayWeekdayShortTue => 'Sal';

  @override
  String get todayWeekdayShortWed => 'Çar';

  @override
  String get todayWeekdayShortThu => 'Per';

  @override
  String get todayWeekdayShortFri => 'Cum';

  @override
  String get todayWeekdayShortSat => 'Cmt';

  @override
  String get todayWeekdayShortSun => 'Paz';

  @override
  String get todayTabToday => 'Bugün';

  @override
  String get todayTabAreas => 'Keşfet';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 alan';
  }

  @override
  String get discoverAskInChat => 'Sohbette sor';

  @override
  String get discoverNotMedical => 'Bu bir tıbbi tavsiye değildir.';

  @override
  String get discoverNotInvestment => 'Yatırım tavsiyesi değildir.';

  @override
  String get discoverLensesTitle => 'Keşfet lensleri';

  @override
  String get discoverLensEducationWorkTitle => 'Eğitim & İş';

  @override
  String get discoverLensLifeQuestion => 'Hedefler, rutinler, önemli tarihler';

  @override
  String get discoverLensFinanceQuestion =>
      'Önümüzdeki 30 gün para nereye gidiyor?';

  @override
  String get discoverLensHealthQuestion => 'Yalnız açtığın sağlık sinyalleri';

  @override
  String get discoverLensEducationWorkQuestion => 'Odak ve öğrenme planın';

  @override
  String get discoverLensAssetsQuestion => 'Garanti, poliçe ve bakım';

  @override
  String get todayTabInsights => 'İçgörü';

  @override
  String get todayTabMe => 'Ben';

  @override
  String get todayHowComputedHeader => 'NASIL HESAPLANIYOR';

  @override
  String get todaySleepTitle => 'Uyku';

  @override
  String get todaySleepManualEntryHeader => 'MANUEL UYKU GİRİŞİ';

  @override
  String get todaySleepBedtime => 'Yatış saati';

  @override
  String get todaySleepWaketime => 'Kalkış saati';

  @override
  String get todaySleepSol => 'Uykuya geçiş (SOL)';

  @override
  String get todaySleepWaso => 'Gece uyanma (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count dk';
  }

  @override
  String get todaySleepSave => 'Uyku verisini kaydet';

  @override
  String get todaySaved => 'Kaydedildi';

  @override
  String get todaySectionLast7Days => 'SON 7 GÜN';

  @override
  String get todayStressTitle => 'Stres';

  @override
  String get todayStressFactorBreakdownHeader => 'FAKTÖR DAĞILIMI';

  @override
  String get todayStressManualInputsHeader => 'MANUEL GİRİŞLER (OPSİYONEL)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'İstirahat nabzı (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'Stres skorunu kaydet';

  @override
  String get todayStressFactorDefaultSuffix => ' (varsayılan)';

  @override
  String get todayDietTitle => 'Beslenme';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal kaldı';
  }

  @override
  String get todayDietCustomFoodHeader => 'ÖZEL YEMEK EKLE';

  @override
  String get todayDietFoodNameHint => 'Yemek adı';

  @override
  String get todayAddButton => 'Ekle';

  @override
  String get todayHydrationGoalTitle => 'Günlük su hedefi';

  @override
  String get todayHydrationTitle => 'Hidrasyon';

  @override
  String get todaySectionQuickAddShort => 'HIZLI EKLE';

  @override
  String get todayHydrationCustomMlHint => 'Özel ml';

  @override
  String get todayHydrationTodaysLogHeader => 'BUGÜNÜN KAYITLARI';

  @override
  String todayHydrationRecordCount(num count) {
    return '$count kayıt';
  }

  @override
  String get todayHydrationEmpty => 'Henüz kayıt yok.';

  @override
  String get todayMedsTitle => 'İlaç ve Takviye';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total Alındı';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count kaldı';
  }

  @override
  String get todayMedsGroupMeds => 'İLAÇLAR';

  @override
  String get todayMedsGroupSupplements => 'TAKVİYELER';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'BUGÜN ALINMAYAN ($count)';
  }

  @override
  String get todayMedsTaken => 'Alındı';

  @override
  String get todayMedsTapToTake => 'Almak için dokun';

  @override
  String get todayMoodTitle => 'Ruh hâli takibi';

  @override
  String get todayMoodEnergyLevel => 'Enerji seviyesi';

  @override
  String get todayMoodAnxietyLevel => 'Kaygı seviyesi';

  @override
  String get todayMoodEmotionsHeader => 'DUYGULAR';

  @override
  String get todayMoodStressTriggersHeader => 'STRES KAYNAKLARI';

  @override
  String get todayMoodGratitudeHeader => 'BUGÜN NEYE MİNNETTARSIN?';

  @override
  String get todayMoodGratitudeHint => 'Minnet notun...';

  @override
  String get todayMoodJournalNoteHeader => 'GÜNLÜK NOTU';

  @override
  String get todayMoodJournalNoteHint => 'Bugün nasıl geçti...';

  @override
  String get todayMoodSelectorHeader => 'BUGÜN NASIL HİSSEDİYORSUN?';

  @override
  String get todayMoodLabelVeryBad => 'Çok Kötü';

  @override
  String get todayMoodLabelBad => 'Kötü';

  @override
  String get todayMoodLabelNormal => 'Normal';

  @override
  String get todayMoodLabelGood => 'İyi';

  @override
  String get todayMoodLabelVeryGood => 'Çok İyi';

  @override
  String get todayMoodSavedSnack => 'Ruh hâlin kaydedildi';

  @override
  String get todaySaveButton => 'Kaydet';

  @override
  String get todayCardioTitle => 'Kardiyo';

  @override
  String get todayCardioCustomMinutesHint => 'Özel dakika';

  @override
  String get todaySaveButtonAlt => 'Kaydet';

  @override
  String get todayWorkoutTitle => 'Antrenman';

  @override
  String get todayWorkoutRestDay => 'Dinlenme günü — antrenman yok.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done/$_temp0 set tamamlandı';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'Set $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 tekrar';
  }

  @override
  String get todayStretchTitle => 'Esneme ve Mobilite';

  @override
  String get todayLifestyleTitle => 'Yaşam Günlüğü';

  @override
  String get todayLifestyleCaffeine => 'Kafein';

  @override
  String get todayLifestyleCaffeineSub => 'bugünkü fincan';

  @override
  String get todayLifestyleAlcohol => 'Alkol';

  @override
  String get todayLifestyleAlcoholSub => 'bugünkü birim';

  @override
  String get todayLifestyleScreenTime => 'Ekran Süresi';

  @override
  String get todayLifestyleOutdoorTime => 'Dışarıda Süre';

  @override
  String get todayLifestyleSocial => 'Sosyal Etkileşim';

  @override
  String get todayLifestyleSocialSub => 'anlamlı temas';

  @override
  String get todayLifestyleStressLevel => 'Stres Seviyesi';

  @override
  String get todayLifestyleStressCalm => 'Sakin';

  @override
  String get todayLifestyleStressMax => 'Maks';

  @override
  String get todayLifestyleNotes => 'Notlar';

  @override
  String get todayLifestyleNotesHint => 'Bugün dikkat çeken bir şey...';

  @override
  String get todayLifestyleSave => 'Günlüğü kaydet';

  @override
  String get todayLifestyleSavedSnack => 'Yaşam günlüğü kaydedildi';

  @override
  String authResetLinkSent(Object email) {
    return '$email adresiyle bir hesap varsa sıfırlama bağlantısı yolda.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'Değer ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'Eğitim · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '%$percent · sınır aşıldı';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    return '$habitCount aktif alışkanlık · $streak günlük kayıt serisi';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'Bugün $completed/$total tamamlandı';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 hafta kaldı';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'Öncelik $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '\"$title\" hedefini silmek istediğinden emin misin?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · döngü $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'Döngü $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"Şu anki tempoda — yani üç aylık DCA, %38 tasarruf — $age yaşında özgürsün.\"';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0 yıl sonra · %4 güvenli çekim oranı';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title programı başlatıldı';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'Yaşam · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '\"Aralık 2025\'te yazdın, son 4 ayda 3 kez okudun. $_temp0 paragraf hâlâ değişmemiş.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'BUGÜNKÜ KAYITLAR ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • $_temp0 kayıt';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıt';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'Değer: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 öğe';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün';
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
      one: '$total',
    );
    return '\"$programName\" yolculuğun bitti. $completed/$_temp0 gün işaretledin (%$consistency istikrar)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · $_temp0 gün atladın';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'Hafta $week bitti ve neredeyse her gün işaretledin ($days/7). \"$program\" programının ritmine giriyorsun — bunun eskiden ne kadar zor geldiğini unutma. Geçen hafta belki uzaktı; şimdi alışkanlık oluyor. Bu hız muhteşem.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '$week. haftada $days/7 gün adım attın. Beden ve zihin adapte oluyor — haftanın yarısından fazlasını tamamladın ve bu sürdürülebilir bir oran. Aksamayan günlerdeki ortak nokta neydi? Önümüzdeki hafta o ortamı korumaya çalış.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return 'Hafta $week için $days/7. Az değil — sıfırdan iyi. Eksik günler için kendine yüklenme; sebep tembellik değil, tetikleyici eksik veya zorluk fazlaydı. Bir adımı küçült: mesela 10 dk yerine 3 dk dene. Bir sonraki hafta başla.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'Hafta $week kapandı. Henüz tutmadı ve sorun değil. Çoğu insan başlangıçta düşer, kalkar, tekrar dener. Program seni beklemiyor — istediğin zaman 1. günden başlayabilirsin. Bu hafta eksik olan neydi? Onu çöz, programa dön.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'Her gün $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · son 30 günde $_temp0 kez';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutin sağlık verisinden tamamlandı.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" bugün için tamamlandı';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0 rutin kayıtlı';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · şablondan ya da sıfırdan';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown gösteriliyor';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\" silinecek. Bu işlem geri alınabilir değil.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'Hatırlatma $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" güncellendi';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ \"$name\" rutini oluşturuldu';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'Bitiş: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'Hedef: $target · bugün ne yaptın?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 uzman tasarımı · seç → özelleştir → kullan';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 şablon';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 adım';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · Şablon';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 öğe';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '\"$title\" özelleştirme yakında';
  }

  @override
  String templatesNoResults(Object query) {
    return '\"$query\" için sonuç yok';
  }

  @override
  String get authErrorEmailPasswordRequired => '\"E-posta ve şifre gerekli.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"Şifre güvenlik kurallarına uymuyor.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"E-postanı kontrol et — hesabını onayla.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"E-posta ya da şifre eşleşmiyor. Bir daha denemek ister misin?\"';

  @override
  String get authForgotPasswordTitle => 'Şifre sıfırlama';

  @override
  String get authForgotPasswordBody =>
      'E-posta adresine sıfırlama bağlantısı gönderilecek.';

  @override
  String get authEmailHint => 'E-posta';

  @override
  String get authCancel => 'İptal';

  @override
  String get authSend => 'Gönder';

  @override
  String get authErrorValidEmailRequired => '\"Geçerli bir e-posta gerekli.\"';

  @override
  String get authWelcomeTitle => 'LifeOS\'a\nhoş geldin.';

  @override
  String get authWelcomeSubtitle => '\"Verilerin senin.\"';

  @override
  String get authEmailLabel => 'E-POSTA';

  @override
  String get authEmailSampleHint => 'ad@ornek.com';

  @override
  String get authPasswordLabel => 'ŞİFRE';

  @override
  String get authForgotPasswordLink => 'Şifremi unuttum';

  @override
  String get authPasswordMinHint => 'en az 8 karakter';

  @override
  String get authPasswordRuleMinLength => 'En az 8 karakter';

  @override
  String get authPasswordRuleUppercase => 'En az 1 büyük harf';

  @override
  String get authPasswordRuleLowercase => 'En az 1 küçük harf';

  @override
  String get authPasswordRuleDigit => 'En az 1 rakam';

  @override
  String get authPasswordRuleSpecial => 'En az 1 özel karakter (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Bu e-postayla zaten bir hesap olabilir. Giriş yapmayı ya da şifreni sıfırlamayı dene.';

  @override
  String get authErrorLabel => 'HATA';

  @override
  String get authCreateAccount => 'Hesap oluştur';

  @override
  String get authSignIn => 'Giriş yap';

  @override
  String get authLegalPrefix => 'Devam ederek ';

  @override
  String get authTermsOfUse => 'Kullanım koşulları';

  @override
  String get authLegalAnd => ' ve ';

  @override
  String get authPrivacyPolicy => 'Gizlilik politikası';

  @override
  String get authLegalSuffix => '\'nı kabul edersin.';

  @override
  String get authSignInTab => 'Giriş yap';

  @override
  String get authSignUpTab => 'Kayıt ol';

  @override
  String get routinesDeleteConfirmTitle => 'Rutin silinsin mi?';

  @override
  String get routinesDeleteCancel => 'Vazgeç';

  @override
  String get routinesDeleteConfirmButton => 'Sil';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" bugün tamamlandı';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" silindi';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" tamamlandı';
  }

  @override
  String get routineReminderChannelName => 'Rutin hatırlatmaları';

  @override
  String get routineReminderChannelDesc =>
      'Günlük rutinlerin için hatırlatma bildirimleri';

  @override
  String get routineReminderTitle => 'Rutin zamanı';

  @override
  String get routineReminderBodyCalm =>
      'Nazik bir hatırlatma: rutinin seni bekliyor — hazır olduğunda.';

  @override
  String get routineReminderBodyTough =>
      'Bahane yok. Bugünkü rutini hallet — şimdi.';

  @override
  String get routineReminderBodyStoic =>
      'Kontrolünde olan şu: bu rutin. Onunla ilgilen.';

  @override
  String get routineReminderActionDone => 'Tamamladım';

  @override
  String get logEditTopBarLabel => 'Kayıt · Düzenle';

  @override
  String get logEditTitle => 'Günlük Kayıt';

  @override
  String get logEditSearchHint => 'Kategori ara';

  @override
  String get logEditNoValueYet => 'Henüz değer yok';

  @override
  String get logEditNoRecordsYet => 'Henüz kayıt yok';

  @override
  String get logEditSaveButton => 'Kaydet';

  @override
  String get logEditCancelButton => 'İptal';

  @override
  String get logEditTextLabel => 'Metin';

  @override
  String get lifeMilestoneCancelButton => 'İptal';

  @override
  String get lifeMilestoneAddButton => 'Ekle';

  @override
  String get healthBodyLastMeasurementMeta => 'SON ÖLÇÜM · BU SABAH 07:14';

  @override
  String get healthVitalsLastUpdatedMeta =>
      'SON GÜNCELLEME · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'Değer';

  @override
  String get healthBloodworkSaveButton => 'Kaydet';

  @override
  String get financeBudgetMonthHeader => 'BU AY · NİSAN';

  @override
  String get financeSubsRoleTagFinance => 'FİNANS';

  @override
  String get financeSubsSectionActive => 'AKTİF · 5';

  @override
  String get financeSubsSectionUnused => 'KULLANILMIYOR · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'Yaşam Kurulumu';

  @override
  String get onboardingFlowSkip => 'Atla';

  @override
  String get onboardingFlowNext => 'İleri';

  @override
  String get onboardingFlowBuilding => 'Oluşturuluyor...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'Kim Olmak İstiyorsun?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'Olmaya çalıştığın kişiyi tanımla.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'örn. Kendi şartlarında yaşayan, disiplinli ve finansal bağımsız bir üretici.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'KİMLİK ETİKETLERİ';

  @override
  String get onboardingFlowLifeDomainTitle => 'Yaşam Öncelikleri';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'Her alanın hayatındaki önemini değerlendir (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'Sağlık';

  @override
  String get onboardingFlowLifeDomainFinance => 'Finans';

  @override
  String get onboardingFlowLifeDomainEducation => 'Eğitim';

  @override
  String get onboardingFlowLifeDomainRelationships => 'İlişkiler';

  @override
  String get onboardingFlowLifeDomainMindset => 'Zihniyet';

  @override
  String get onboardingFlowLifeDomainFreedom => 'Özgürlük';

  @override
  String get onboardingFlowLifeVisionTitle => 'Uzun Vadeli Vizyon';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'Farklı zaman ufuklarında hedefler ekle.';

  @override
  String get onboardingFlowLifeAddGoal => 'Hedef Ekle';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'Ufuk';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'Başlık';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'Ölçülebilir Hedef';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'örn. 100 bin TL net değer';

  @override
  String get onboardingFlowCancel => 'İptal';

  @override
  String get onboardingFlowAdd => 'Ekle';

  @override
  String get onboardingFlowLifeDirectionTitle => 'Stratejik Yön';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'Bu yıl kararlarına ne yön veriyor?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'BU YILKİ BİRİNCİL ODAK';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'örn. Girişimimle finansal bağımsızlık inşa etmek';

  @override
  String get onboardingFlowLifeChangeLabel => 'NE DEĞİŞMELİ';

  @override
  String get onboardingFlowLifeChangeHint =>
      'örn. Derin çalışma seanslarını ertelemeyi bırakmak';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'Hizalama Kuralı';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'Bir gün ne zaman hedeflerinle hizalı sayılmalı?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'En az 1 kritik görevi tamamla';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      '3+ verimli saat kaydet';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => 'Günlük rutinime uy';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'Özel kural';

  @override
  String get onboardingFlowLifeFinishButton => 'Yaşam Kurulumunu Bitir';

  @override
  String get onboardingFlowEducationAppBarTitle => 'Eğitim Kurulumu';

  @override
  String get onboardingFlowEducationFocusTitle => 'Mevcut Odak';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'Şu anki birincil eğitim veya kariyer hedefin nedir?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'ÜNİVERSİTE';

  @override
  String get onboardingFlowEducationFocusExam => 'SINAV';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'KARİYER DEĞİŞİMİ';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'BECERİ GELİŞTİRME';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'İlgi Etiketleri';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'Haftalık Hedef';

  @override
  String get onboardingFlowEducationItemsTitle => 'Çalışma Konuları';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'Şu anda üzerinde çalıştığın dersleri, kitapları veya projeleri ekle.';

  @override
  String get onboardingFlowEducationAddItem => 'Konu Ekle';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'Örn. Kalkülüs 101, Python Kampı';

  @override
  String get onboardingFlowEducationAvailabilityTitle => 'Haftalık Uygunluk';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'Hangi günler çalışmaya uygunsun?';

  @override
  String get onboardingFlowDayMonday => 'Pazartesi';

  @override
  String get onboardingFlowDayTuesday => 'Salı';

  @override
  String get onboardingFlowDayWednesday => 'Çarşamba';

  @override
  String get onboardingFlowDayThursday => 'Perşembe';

  @override
  String get onboardingFlowDayFriday => 'Cuma';

  @override
  String get onboardingFlowDaySaturday => 'Cumartesi';

  @override
  String get onboardingFlowDaySunday => 'Pazar';

  @override
  String get onboardingFlowEducationScheduleTitle => 'Program Oluşturucu';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'Haftalık dakikalarını eşit dağıttık. Gerekirse düzenle.';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'Henüz program oluşturulmadı.';

  @override
  String get onboardingFlowEducationReviewTitle => 'Gözden Geçir & Oluştur';

  @override
  String get onboardingFlowEducationReviewSubtitle => 'Eğitim ortamın hazır.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'Odak';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'Aktif Konular';

  @override
  String get onboardingFlowEducationFinishButton => 'Kurulumu Bitir';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'Güncel Değer (\$)';

  @override
  String get templatesLibraryTitle => 'Şablon Kütüphanesi';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'Şablonlar · $domain';
  }

  @override
  String get templatesScratchRoutine => 'Sıfırdan rutin';

  @override
  String get templatesReadyHeading => 'Hazır Şablonlar';

  @override
  String get templatesRecommendCta =>
      'Nereden başlayacağını bilmiyor musun? Sana bilim destekli bir başlangıç önereyim.';

  @override
  String get templatesSearchHint => 'Şablon ara...';

  @override
  String get templatesDomainAll => 'Tümü';

  @override
  String get templatesNoMatch => 'Eşleşen şablon yok';

  @override
  String get templatesNotFoundTitle => 'Şablon bulunamadı';

  @override
  String get templatesNotFoundHeading => 'Bu şablon mevcut değil';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'AÇIKLAMA';

  @override
  String get templatesSectionWhy => 'NEDEN BU?';

  @override
  String get templatesSectionContents => 'İÇİNDEKİLER';

  @override
  String get templatesSectionEvidence => 'BİLİMSEL DAYANAK';

  @override
  String get templatesUseCta => 'Bu Şablonu Kullan';

  @override
  String get templatesCustomizeFirst => 'Önce özelleştir';

  @override
  String get templatesStartStepByStep => 'Adım adım başlat';

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\" rutin listene eklendi';
  }

  @override
  String get templatesPlayerTitle => 'Adım adım';

  @override
  String get templatesNoSteps => 'Bu şablonun adımları yok';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ADIM $number';
  }

  @override
  String get templatesBack => 'Geri';

  @override
  String get templatesFinishAddRoutine => 'Bitir ve rutine ekle';

  @override
  String get templatesNextStep => 'Sonraki adım';

  @override
  String get templatesUniversalTitle => 'Kütüphane';

  @override
  String get templatesUniversalSearchHint => 'Şablon, panel, protokol ara…';

  @override
  String get templatesUniversalEmptyCategory => 'Bu kategoride içerik yok';

  @override
  String get categoriesTitle => 'Kategoriler';

  @override
  String get categoriesArchive => 'Arşiv';

  @override
  String get categoriesEmptyTitle => 'Henüz kategori yok';

  @override
  String get categoriesEmptyMessage => 'Başlamak için ilk kategorini ekle.';

  @override
  String get categoriesSearchHint => 'Kategori ara';

  @override
  String get categoriesNoMatchTitle => 'Eşleşme yok';

  @override
  String get categoriesNoMatchMessage => 'Farklı bir arama dene.';

  @override
  String get categoriesInactive => 'Pasif';

  @override
  String get categoriesBuiltIn => 'Hazır';

  @override
  String get categoriesUnarchived => 'Kategori arşivden çıkarıldı';

  @override
  String get categoriesArchived => 'Kategori arşivlendi';

  @override
  String get categoriesActionFailed => 'İşlem başarısız';

  @override
  String get categoriesLoadFailedTitle => 'Kategoriler yüklenemedi';

  @override
  String get categoriesTryAgain => 'Lütfen tekrar dene.';

  @override
  String get categoriesNewCategory => 'Yeni Kategori';

  @override
  String get categoriesFieldTitle => 'Başlık';

  @override
  String get categoriesFieldType => 'Tip';

  @override
  String get categoriesTypeBoolean => 'Evet/Hayır (yapıldı / yapılmadı)';

  @override
  String get categoriesTypeNumeric => 'Sayısal (kg, dk, ₺, adet)';

  @override
  String get categoriesTypeText => 'Metin';

  @override
  String get categoriesTypeScale => 'Ölçek (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'Birim';

  @override
  String get categoriesFieldMin => 'Min';

  @override
  String get categoriesFieldMax => 'Max';

  @override
  String get categoriesFieldColor => 'Renk';

  @override
  String get categoriesFieldIcon => 'İkon';

  @override
  String get categoriesCancel => 'İptal';

  @override
  String get categoriesCreate => 'Oluştur';

  @override
  String get categoriesNameRequired => 'İsim gerekli';

  @override
  String get categoriesNameTaken => 'İsim zaten kullanılıyor';

  @override
  String get categoriesCreated => 'Kategori oluşturuldu';

  @override
  String get categoriesCreateFailed => 'Kategori oluşturulamadı';

  @override
  String get categoriesTypeShortBoolean => 'Evet/Hayır';

  @override
  String get categoriesTypeShortScale => 'Ölçek';

  @override
  String get categoriesTypeShortNumeric => 'Sayısal';

  @override
  String get categoriesDetailFallback => 'Kategori';

  @override
  String get categoriesNotFound => 'Kategori bulunamadı';

  @override
  String categoriesDetailHeader(Object title) {
    return 'Kategori · $title';
  }

  @override
  String get categoriesSectionDetails => 'Detaylar';

  @override
  String get categoriesActive => 'Aktif';

  @override
  String get categoriesSave => 'Kaydet';

  @override
  String get categoriesSectionLogs => 'Kayıtlar';

  @override
  String get categoriesNoEntries => 'Henüz kayıt yok.';

  @override
  String get categoriesSectionPlans => 'Planlar';

  @override
  String get categoriesAddPlan => 'Plan ekle';

  @override
  String get categoriesNoPlans => 'Henüz plan yok.';

  @override
  String get categoriesYes => 'Evet';

  @override
  String get categoriesNo => 'Hayır';

  @override
  String categoriesSourceLabel(Object source) {
    return 'Kaynak: $source';
  }

  @override
  String get categoriesFilterAll => 'Tümü';

  @override
  String get categoriesCadenceDaily => 'Günlük';

  @override
  String get categoriesCadenceWeekly => 'Haftalık';

  @override
  String get categoriesCadenceMonthly => 'Aylık';

  @override
  String get categoriesCadenceYearly => 'Yıllık';

  @override
  String get categoriesFilterWithNotes => 'Notlu';

  @override
  String get categoriesFilterRecent => 'Yeni';

  @override
  String get categoriesFilter7d => '7g';

  @override
  String get categoriesFilter30d => '30g';

  @override
  String get categoriesFilter90d => '90g';

  @override
  String get categoriesSummaryCount => 'Kayıt';

  @override
  String get categoriesSummaryTotal => 'Toplam';

  @override
  String get categoriesSummaryAvg => 'Ort.';

  @override
  String get categoriesNewEntry => 'Yeni Kayıt';

  @override
  String get categoriesEditEntry => 'Kaydı Düzenle';

  @override
  String get categoriesPickDate => 'Tarih seç';

  @override
  String get categoriesCompleted => 'Tamamlandı';

  @override
  String get categoriesFieldNote => 'Not';

  @override
  String get categoriesFieldSource => 'Kaynak';

  @override
  String get categoriesDeleteConfirmTitle => 'Kategori silinsin mi?';

  @override
  String get categoriesDeleteConfirmBody =>
      'Bu kategori altındaki tüm kayıtlar silinecek.';

  @override
  String get categoriesDelete => 'Sil';

  @override
  String get categoriesNewPlan => 'Yeni Plan';

  @override
  String get categoriesEditPlan => 'Planı Düzenle';

  @override
  String get categoriesFieldCadence => 'Sıklık';

  @override
  String get categoriesFieldDetailOptional => 'Detay (opsiyonel)';

  @override
  String get categoriesDeletePlanTitle => 'Plan silinsin mi?';

  @override
  String get categoriesDeletePlanBody => 'Bu plan kalıcı olarak silinecek.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'ADIM $step / $total';
  }

  @override
  String get onboardingBack => 'Geri';

  @override
  String get onboardingContinue => 'Devam';

  @override
  String get onboardingInitialize => 'LifeOS\'u Başlat';

  @override
  String get onboardingOptionalSuffix => '(opsiyonel)';

  @override
  String get onboardingStepActorTitle => 'Aktör';

  @override
  String get onboardingStepActorSubtitle =>
      'Biyometrik verilerin, LifeOS\'un hesapladığı her metriğin temelidir.';

  @override
  String get onboardingGenderLabel => 'CİNSİYET';

  @override
  String get onboardingGenderMale => 'Erkek';

  @override
  String get onboardingGenderFemale => 'Kadın';

  @override
  String get onboardingAgeLabel => 'Yaş';

  @override
  String get onboardingUnitYears => 'yaş';

  @override
  String get onboardingHeightLabel => 'Boy';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'Ağırlık';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'Motor';

  @override
  String get onboardingStepEngineSubtitle =>
      'Mevcut hastalıklar, ilaçlar ve takviyeler — AI önerilerini güvenli ve sana özel tutmak için kullanılır.';

  @override
  String get onboardingConditionsLabel => 'Sağlık durumları';

  @override
  String get onboardingConditionsHint => 'örn. astım, hipertansiyon';

  @override
  String get onboardingMedicationsLabel => 'Kullanılan ilaçlar';

  @override
  String get onboardingMedicationNamePlaceholder => 'İlaç adı';

  @override
  String get onboardingMedicationDosePlaceholder => 'Doz (örn. 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'Sıklık (örn. günde 1)';

  @override
  String get onboardingSupplementsLabel => 'Takviyeler';

  @override
  String get onboardingSupplementNamePlaceholder => 'Takviye adı';

  @override
  String get onboardingSupplementFreqPlaceholder => 'Sıklık (örn. her gün)';

  @override
  String get onboardingAllergiesLabel => 'Alerjiler';

  @override
  String get onboardingAllergiesHint => 'örn. fıstık, penisilin';

  @override
  String get onboardingStepMotionTitle => 'Hareket';

  @override
  String get onboardingStepMotionSubtitle =>
      'Aktivite seviyeni ve düzenli antrenman yaptığın günleri belirle.';

  @override
  String get onboardingActivityLevelLabel => 'AKTİVİTE SEVİYESİ';

  @override
  String get onboardingActivitySedentary => 'Hareketsiz';

  @override
  String get onboardingActivitySedentaryDesc =>
      'Masa başı iş, çoğunlukla oturarak.';

  @override
  String get onboardingActivityLight => 'Az aktif';

  @override
  String get onboardingActivityLightDesc => 'Haftada 1–3 hafif antrenman.';

  @override
  String get onboardingActivityModerate => 'Orta düzeyde aktif';

  @override
  String get onboardingActivityModerateDesc =>
      'Haftada 3–5 orta yoğunlukta antrenman.';

  @override
  String get onboardingActivityVery => 'Çok aktif';

  @override
  String get onboardingActivityVeryDesc => 'Haftada 6+ yoğun antrenman.';

  @override
  String get onboardingActivitySuper => 'Süper aktif';

  @override
  String get onboardingActivitySuperDesc => 'Sporcu / fiziksel iş.';

  @override
  String get onboardingWorkoutDaysLabel => 'ANTRENMAN GÜNLERİ';

  @override
  String get onboardingDayMon => 'Pt';

  @override
  String get onboardingDayTue => 'Sa';

  @override
  String get onboardingDayWed => 'Ça';

  @override
  String get onboardingDayThu => 'Pe';

  @override
  String get onboardingDayFri => 'Cu';

  @override
  String get onboardingDaySat => 'Ct';

  @override
  String get onboardingDaySun => 'Pa';

  @override
  String get onboardingStepRechargeTitle => 'Yenilenme';

  @override
  String get onboardingStepRechargeSubtitle =>
      'Kaliteli uyku, diğer tüm metriklerin temelidir.';

  @override
  String get onboardingSleepTargetLabel => 'Uyku hedefi';

  @override
  String get onboardingUnitHours => 'sa';

  @override
  String get onboardingScheduleLabel => 'UYKU DÜZENİ';

  @override
  String get onboardingBedtimeLabel => 'Yatma zamanı';

  @override
  String get onboardingWakeUpLabel => 'Uyanma';

  @override
  String get onboardingStepNorthStarTitle => 'Kutup Yıldızı';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'Yönünü seç. Gerisini biz hesaplarız.';

  @override
  String get onboardingGoalLose => 'Kilo Ver';

  @override
  String get onboardingGoalLoseDesc =>
      'Yağsız kütleyi koruyarak sürdürülebilir kalori açığı.';

  @override
  String get onboardingGoalMaintain => 'Koru';

  @override
  String get onboardingGoalMaintainDesc =>
      'Sabit kilo; performans ve toparlanmaya odaklan.';

  @override
  String get onboardingGoalGain => 'Kilo Al';

  @override
  String get onboardingGoalGainDesc => 'Kas gelişimine yönelik kalori fazlası.';

  @override
  String get onboardingDailyFuelLabel => 'GÜNLÜK YAKITIN';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'PROTEİN';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'Yeni şifre belirle';

  @override
  String get resetPasswordBody => 'Hesabın için yeni bir şifre gir.';

  @override
  String get resetPasswordSubmit => 'Şifreyi güncelle';

  @override
  String get resetPasswordSuccess => 'Şifren güncellendi.';

  @override
  String get resetPasswordFailed => 'Şifre güncellenemedi. Lütfen tekrar dene.';

  @override
  String get authErrorOffline =>
      'Bağlantı kurulamadı. İnternetini kontrol edip yeniden dene.';

  @override
  String get authErrorRateLimited =>
      'Kısa sürede çok fazla deneme oldu. Hesapları korumak için yeni denemeleri birkaç dakika durduruyoruz. Adresi ve şifreyi kontrol et, sonra yeniden dene; istenen bir e-postanın gelmesi bir saati bulabilir.';

  @override
  String get authErrorRateLimitedMail =>
      'Kısa sürede çok fazla e-posta istendi. Hesapları korumak için yeni istekleri bir süre durduruyoruz. Gelen kutunu ve istenmeyen klasörünü kontrol et; yeni e-postayı biraz sonra, en geç bir saat içinde isteyebilirsin.';

  @override
  String get authErrorEmailUnconfirmed =>
      'Oturum açmadan önce e-postanı onayla.';

  @override
  String get authErrorRecoveryExpired =>
      'Bu sıfırlama bağlantısının süresi dolmuş veya daha önce kullanılmış. Yeni bir bağlantı iste.';

  @override
  String get authErrorSessionExpired =>
      'Oturumunun süresi dolmuş. Yeniden giriş yap.';

  @override
  String get authErrorSessionEnded =>
      'Oturumun kapandı. Kayıtların bu telefonda duruyor. Görmek için aynı hesapla giriş yap.';

  @override
  String get authErrorSessionChanged =>
      'Oturumun değişti. Devam etmek için yeni bir sıfırlama bağlantısı aç.';

  @override
  String get authErrorUnavailable => 'İşlem tamamlanamadı. Yeniden dene.';

  @override
  String get authErrorCaptchaFailed =>
      'Güvenlik doğrulaması geçilemedi. Yeniden dene.';

  @override
  String get authCaptchaLabel => 'Güvenlik doğrulaması';

  @override
  String get authCheckEmailTitle => 'E-postanı kontrol et';

  @override
  String authCheckEmailBody(Object email) {
    return '$email yeni bir hesap için kullanılabiliyorsa onay bağlantısı yolda. Hesabını tamamlamak için bağlantıyı aç. Bu adresle zaten bir hesabın var mı? Giriş yap ya da şifreni sıfırla.';
  }

  @override
  String get authCheckEmailResend => 'E-postayı yeniden gönder';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds sn sonra yeniden gönder';
  }

  @override
  String get authCheckEmailResent =>
      'Bu adres bağlantı alabiliyorsa bağlantı yolda.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'Önce $email adresini onayla: gönderdiğimiz e-postadaki bağlantıyı aç. Gelmediyse ya da süresi dolduysa aşağıdan yenisini iste.';
  }

  @override
  String get authCheckEmailChange => 'Adresi değiştir';

  @override
  String get authLinkWorking => 'Bağlantın açılıyor…';

  @override
  String get authLinkSwitchTitle => 'Hesap değiştirilsin mi?';

  @override
  String authLinkSwitchBody(Object email) {
    return '$email hesabıyla oturumun açık. Bu bağlantı, gönderildiği hesabı açar ve bu telefondaki oturumunu kapatır. Yalnız bu e-postayı sen istediysen aç.';
  }

  @override
  String get authLinkSwitchConfirm => 'Bağlantıyı aç';

  @override
  String get authLinkConfirmedTitle => 'E-posta onaylandı';

  @override
  String authLinkConfirmedBody(Object email) {
    return '$email hesabıyla oturum açtın.';
  }

  @override
  String get authLinkFailedTitle => 'Bu bağlantı çalışmadı';

  @override
  String get authLinkExpired =>
      'Süresi dolmuş veya daha önce kullanılmış. E-postan zaten onaylıysa giriş yapman yeterli. Değilse kendine yeni bir e-posta gönder.';

  @override
  String get authLinkDamaged =>
      'Eksik, bozuk ya da LifeOS\'a ait değil. Bağlantıyı doğrudan e-postamızdan aç veya kendine yeni bir e-posta gönder.';

  @override
  String get authLinkSendConfirmation => 'Yeni onay e-postası gönder';

  @override
  String get authLinkSendReset => 'Yeni sıfırlama e-postası gönder';

  @override
  String authLinkSent(Object email) {
    return '$email için bekleyen bir hesap varsa yeni e-posta yolda.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'Bu sürümde hesap girişi kullanılamıyor. Verilerin bu telefonda durur.';

  @override
  String get onb2HeroTitle => 'Hayatının tamamını gören bir AI.';

  @override
  String get onb2HeroTitleNoAi => 'Hayatının tamamı, tek bir yerde.';

  @override
  String get onb2HeroQuote => 'Yerel kayıt. Elle girişler çevrimdışı çalışır.';

  @override
  String get onb2Proof1T => 'Yerel kayıtlar';

  @override
  String get onb2Proof1D =>
      'Günlük kayıtlarını cihazında tut. Bulut eşitlemesi isteğe bağlıdır.';

  @override
  String get onb2Proof2T => 'Hesapsız';

  @override
  String get onb2Proof2D => 'E-posta yok. İlk saniyeden tam kullanım.';

  @override
  String get onb2Proof3T => 'Onayınla AI';

  @override
  String get onb2Proof3D =>
      'Çevrimiçi AI kullanılabildiğinde göndermeden önce tam metni ve belirtilen sağlayıcıyı incele.';

  @override
  String get onb2Disclaimer =>
      'LifeOS tıbbi bir uygulama değildir; teşhis ya da tedavi sunmaz. Gösterilen örüntüler korelasyondur, nedensellik değil.';

  @override
  String get onb2DisclaimerAck => 'Anladım';

  @override
  String get onb2Start => 'Başla';

  @override
  String get onboardingPhoneEnough =>
      'Akıllı saat şart değil — LifeOS telefonundaki verilerle ve elle girdiklerinle eksiksiz çalışır.';

  @override
  String get onboardingAhaExampleTag => 'ÖRNEK İÇGÖRÜ';

  @override
  String get onboardingAhaExampleInsight =>
      'Uykunun 6 saatin altına düştüğü haftalarda harcamaların %23 artıyor.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS senin kaydettiğin verilerde ilişkiler arar. Bu yalnızca bir örnektir, bir öngörü değildir; örüntü bulunması yeterli ortak veriye bağlıdır ve garanti edilmez.';

  @override
  String get onb2IntentTitle => 'Şu an en çok neyi düzeltmek istiyorsun?';

  @override
  String get onb2IntentSub =>
      'Birini seç — ikinci benliğin buradan başlar. Sonra her zaman değiştirebilirsin.';

  @override
  String get onb2IntentSleep => 'Daha iyi uyku';

  @override
  String get onb2IntentSleepD => 'Düzen + dinlenme';

  @override
  String get onb2IntentEnergy => 'Daha çok enerji';

  @override
  String get onb2IntentEnergyD => 'Hareket + beslenme';

  @override
  String get onb2IntentMoney => 'Para kontrolü';

  @override
  String get onb2IntentMoneyD => 'Bütçe + tasarruf';

  @override
  String get onb2IntentFocus => 'Odak / öğrenme';

  @override
  String get onb2IntentFocusD => 'Derin çalışma';

  @override
  String get onb2IntentHabit => 'Alışkanlık tutarlılığı';

  @override
  String get onb2IntentHabitD => 'Rutin + seri';

  @override
  String get onb2IntentBalance => 'Genel denge';

  @override
  String get onb2IntentBalanceD => 'Hepsi biraz';

  @override
  String get onb2SkipForNow => 'Şimdilik geç';

  @override
  String get onb2Continue => 'Devam';

  @override
  String get onb2ContextTitle => 'Birkaç hafif soru.';

  @override
  String get onb2ContextSub =>
      'Ağır şeyler (ilaç, biyometri) sonra — ilgili özelliği ilk kullandığında.';

  @override
  String get onb2BedtimeQ => 'Genelde kaçta yatıyorsun?';

  @override
  String get onb2BedBefore22 => '22:00\'den önce';

  @override
  String get onb2BedAfter01 => '01:00\'den sonra';

  @override
  String get onb2WakeQ => 'Kalkış hedefin?';

  @override
  String get onb2WakeVariable => 'değişken';

  @override
  String get onb2SleepTargetLabel => 'Hedef uyku süresi';

  @override
  String get onb2SkipStep => 'Atla';

  @override
  String get onb2TwinForming => 'İkinci benliğin kuruluyor.';

  @override
  String get onb2TwinFormingSub =>
      'Seçimlerinden gerçek bir başlangıç dokuyorum.';

  @override
  String get onb2SeedRoutineSub => '3 adım · günlük';

  @override
  String get onb2SeedTrackingT => 'Takip hazır';

  @override
  String get onb2SeedTrackingD => 'Hızlı ekleme ve manuel kayıtlar';

  @override
  String get onb2SeedInsightT => 'İlk içgörü hedefi';

  @override
  String get onb2SeedInsightD => '14 günlük veriyle ilk örüntün';

  @override
  String get onb2Ready => 'Hazır';

  @override
  String get onb2RoutineSleep => 'Akşam yavaşlama rutini';

  @override
  String get onb2RoutineEnergy => 'Sabah enerji rutini';

  @override
  String get onb2RoutineMoney => 'Akşam harcama kaydı';

  @override
  String get onb2RoutineFocus => 'Derin odak bloğu';

  @override
  String get onb2RoutineHabit => 'Günlük çapa rutini';

  @override
  String get onb2RoutineBalance => 'Akşam denge rutini';

  @override
  String get onb2FirstTouchTitle => 'Bugün için tek dokunuş.';

  @override
  String get onb2FirstTouchSub =>
      'Suyunu kaydet — ikinci benliğin öğrenmeye buradan başlar.';

  @override
  String get onb2WaterCup => 'Bir bardak su';

  @override
  String get onb2WaterHint => 'İçtikçe doldur · hedef 2.5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'Seçtiğin miktar Devam\'a dokunduğunda kaydedilir.';

  @override
  String get onb2WaterRecorded =>
      'Bu miktar kaydedildi. Devam etmek yeniden kayıt eklemez.';

  @override
  String get onb2DoLater => 'Sonra yaparım';

  @override
  String get onb2NotifTitle => 'Akşam rutinini hatırlatalım mı?';

  @override
  String get onb2NotifSub =>
      'Mentor\'unun sesinden, günde en fazla 1 bildirim. İstediğin an kapatırsın.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · Mentor';

  @override
  String get onb2NotifFootnote =>
      'Spam yok. Sadece seçtiğin rutinin saatinde, tek nazik dokunuş.';

  @override
  String get privacyHookPermissionMicro =>
      'Hatırlatmalar cihazında planlanır — onlara dair hiçbir şey cihazdan çıkmaz.';

  @override
  String get onb2NotifDecline => 'Şimdilik kapalı';

  @override
  String get onb2NotifAccept => 'Hatırlat';

  @override
  String get onb2PaywallTitle => 'Üçü de tek uygulamada?';

  @override
  String get onb2PaywallSub =>
      'Sağlık, para ve öğrenme tek yerde. Ücretsiz başlayabilir, Premium seçeneklerini inceleyebilirsin.';

  @override
  String get onb2FreeFeatures =>
      '5 alanda takip · hızlı ekleme · haftalık özet · 5 aktif rutin';

  @override
  String get onb2ProFeatures =>
      'Daha fazla rutin · kullanılabildiğinde her istekte metin onaylı çevrimiçi AI · alanlar arası örüntüler · aylık özetler';

  @override
  String get onb2ProFeaturesNoAi =>
      'Daha fazla rutin · alanlar arası örüntüler · aylık özetler';

  @override
  String get onb2ContinueFree => 'Ücretsiz devam et';

  @override
  String get onb2TryPro => 'Premium\'u incele';

  @override
  String get todayNowKickerRoutine => 'ŞİMDİ · RUTİN';

  @override
  String get todayNowKickerBreak => 'ŞİMDİ · ARA VER';

  @override
  String get todayNowKickerEvening => 'ŞİMDİ · GÜN SONU';

  @override
  String get todayNowMoodSub => 'gün ortası kaydı · 10 saniye';

  @override
  String get todayNowEveningTitle => 'Bugünü 5 dakika anlat.';

  @override
  String get todayNowEveningSub => 'Z-Raporu · sesli ya da yazılı';

  @override
  String get todayNowStartZ => 'Z-Raporu\'na başla';

  @override
  String get todayNowTomorrow => 'Yarın';

  @override
  String get todayNowComplete => 'Tamamla';

  @override
  String get todayNowSnooze => 'Ertele';

  @override
  String get todayNowAllDone => 'Bugün tamam — sadece nabzı izle.';

  @override
  String get todayNowTodayTag => 'bugün';

  @override
  String get todaySectionPulse => 'Alan nabzı';

  @override
  String get todayArchiveRow => 'Arşiv — geçmiş günler';

  @override
  String get pw2Hero => 'Sağlık, para ve öğrenme — tek yerde.';

  @override
  String get pw2HeroSub =>
      'Ücretsiz katman kullanılabilir kalır. Premium, ek analiz ve bağlantı özellikleri sunar.';

  @override
  String get pw2TableTitle => 'Dürüst karşılaştırma';

  @override
  String get pw2RowDomains => '5 alanda temel takip';

  @override
  String get pw2RowQuickAdd => 'Hızlı ekleme';

  @override
  String get pw2RowWeekly => 'Haftalık özet';

  @override
  String get pw2RowRoutines => 'Aktif rutin';

  @override
  String get pw2RowTrackers => 'Özel ölçüm';

  @override
  String get pw2RowAiJournal =>
      'Kullanılabildiğinde isteğe bağlı çevrimiçi AI günlük analizi';

  @override
  String get pw2RowCross => 'Alanlar arası korelasyon';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'Aylık özet';

  @override
  String get pw2RowVoiceZ => 'Sesli Z-Raporu';

  @override
  String get pw2RowAnalytics => 'Gelişmiş analitik';

  @override
  String get pw2RowExport => 'Veri dışa aktarımı';

  @override
  String get pw2TrialTitle => '14 günlük deneme · ne zaman ne olur';

  @override
  String get pw2TrialNoSurprise => 'Sürpriz yok. Tarihler net.';

  @override
  String get pw2TrialN1T => 'Bugün · tam erişim açıldı';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · tüm Premium özellikleri';
  }

  @override
  String get pw2TrialN2T => '12. gün · hâlâ ücretsiz';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2 gün kaldı — mağazadan dilediğin an iptal edebilirsin';
  }

  @override
  String get pw2TrialN3T => '14. gün · ücretlendirme başlar';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · iptal etmezsen mağaza tahsil eder';
  }

  @override
  String get pw2TrialCta => '14 gün ücretsiz dene';

  @override
  String get pw2OfferConfirmationNote =>
      'Onaylamadan önce mağaza fiyatı, faturalandırma koşullarını ve sana sunulan teklifleri gösterir.';

  @override
  String get pw2GoPro => 'Premium\'a geç';

  @override
  String get pw2AlreadyPremium => 'Zaten Premium\'sun';

  @override
  String get pw2CheckingAccount => 'Bu hesabın satın alımları denetleniyor…';

  @override
  String get pw2CheckFailed =>
      'Bu hesabın satın alımları denetlenemedi; sahip olduğun bir hak burada henüz görünmeyebilir. Bağlantını kontrol edip yeniden dene.';

  @override
  String get restoreRefusedOtherAccount =>
      'Bu satın alma başka bir LifeOS hesabına ait. Kullanmak için o hesapla giriş yap.';

  @override
  String get restoreRefusedSignIn =>
      'LifeOS hesabına giriş yap, sonra yeniden geri yükle.';

  @override
  String get restoreRefusedNotConfirmed =>
      'Mağaza bu hesap için etkin bir satın alma doğrulamadı.';

  @override
  String get restoreRefusedUnreachable =>
      'Satın almayı şu anda kontrol edemedik. Hiçbir şey değişmedi. Daha sonra yeniden dene.';

  @override
  String get onb2PlusActive => 'Plus planın etkin';

  @override
  String get paywallPlusTitle => 'Plus planın var. İçindekiler:';

  @override
  String get paywallPlusOther =>
      'Diğer işlevler Premium\'a dahil. Geçmek için mağazanda Plus\'ı iptal et. Süresi dolunca Premium\'u buradan başlatabilirsin.';

  @override
  String get paywallManageSubscription => 'Aboneliği yönet';

  @override
  String get pw2GoPlus => 'Plus\'a geç';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/ay · otomatik yenilenir · istediğin an iptal';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/yıl · otomatik yenilenir · istediğin an iptal';
  }

  @override
  String get pw2PeriodMonthly => 'Aylık';

  @override
  String get pw2PeriodYearly => 'Yıllık';

  @override
  String pw2YearlySavings(Object percent) {
    return '%$percent tasarruf';
  }

  @override
  String get pw2YearlyTrialNote =>
      'Ücretsiz deneme aylık planlarda geçerli — yıllık plan hemen başlar.';

  @override
  String get pw2NoTrialNote =>
      'Deneme bu üründe yok — ama Ücretsiz plan her zaman tam ve süresiz. İstersen önce onu yaşa.';

  @override
  String get pw2StoreFailMsg =>
      'Mağazaya ulaşılamadı. Fiyatlar yüklenemedi — bağlantını kontrol et.';

  @override
  String get pw2CtaWaitsPrice => 'fiyat yüklenince aktif olur';

  @override
  String get pw2FreeWorks =>
      'Ücretsiz plan her zaman tam ve süresiz çalışır — fiyat yüklenemese bile.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'Planın bulut eşitlemesini kendiliğinden açmaz. İsteğe bağlı bağlantılar ayarlarından ayrıca yönetilir.';

  @override
  String get paywallFreeTierPromise =>
      'Ücretsiz katman asla kaldırılmaz — bugün ücretsiz olan, ücretsiz kalır.';

  @override
  String get twinStateEmpty => 'Henüz tanışıyoruz. Besledikçe netleşeceğim.';

  @override
  String get twinStateSparse => 'Şekil almaya başladım — birkaç gün daha.';

  @override
  String get twinStateRich =>
      'Seni iyi tanıyorum. Sormak istediğin bir şey var mı?';

  @override
  String get twinStateDormant =>
      'Buradayım, beklerim. Hazır olduğunda dönersin.';

  @override
  String get twinLabel => 'İKİNCİ BENLİĞİN';

  @override
  String get healthConnectTitle => 'Sağlık verilerini bağla';

  @override
  String healthConnectBody(String source) {
    return '$source üzerinden izin verdiğin adım, uyku ve antrenman verilerini oku. Erişimi cihazının sağlık ayarlarından yönetebilirsin.';
  }

  @override
  String get healthConnectCta => 'Bağlan';

  @override
  String get healthConnectConnected => 'Bağlı';

  @override
  String get healthConnectAppleRequestCompleted => 'Erişim isteği tamamlandı';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Okuma erişimini Apple Health\'ten yönet. LifeOS, hangi veri türlerine izin verdiğini doğrulayamaz.';

  @override
  String get healthConnectSyncNow => 'Şimdi eşitle';

  @override
  String get healthConnectSyncing => 'Eşitleniyor…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return 'bugün $_temp0 adım';
  }

  @override
  String get healthConnectDenied =>
      'İzin gerekli — Ayarlar\'dan sağlık erişimini aç.';

  @override
  String get healthPhoneEnough =>
      'Akıllı saat yok mu? LifeOS sadece telefonunla da eksiksiz çalışır.';

  @override
  String get privacyHook2 =>
      'Sağlık, alışkanlık ve rutinlerini tek yerde takip et. Sağlık erişimi ve bulut eşitlemesi isteğe bağlıdır; kullanılabilir özellikler cihazına ve izinlerine bağlıdır.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'Sağlık verinden otomatik tamamlanır';

  @override
  String get healthCoachEmpty =>
      'Verilerini kaydettikçe koçun burada konuşmaya başlar.';

  @override
  String get healthReadinessEmptyHint =>
      'Apple Health\'i bağla ya da gün içi kayıt ekle — hazırlık skorun ve metriklerin gerçek verinle burada oluşur.';

  @override
  String get healthEmptyToday =>
      'Bugün için kayıt yok. Gün içi kayıtlarını ekledikçe burada görünür.';

  @override
  String get healthEmptyWorkout => 'Henüz antrenman kaydı yok.';

  @override
  String get healthEmptyNutrition => 'Henüz öğün kaydı yok.';

  @override
  String get healthEmptySleep => 'Henüz uyku kaydı yok.';

  @override
  String get healthEmptyMedication => 'Henüz ilaç veya takviye kaydı yok.';

  @override
  String get healthEmptyBloodwork => 'Henüz tahlil kaydı yok.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes dk · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · K $c · Y $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '$hours sa $minutes dk uyku';
  }

  @override
  String get healthHubWorkoutLogTitle => 'Antrenman kaydet';

  @override
  String get healthHubWorkoutLogSub =>
      'Süre ve kaloriyle kuvvet ya da kardiyo seansı';

  @override
  String get healthHubNutritionLogTitle => 'Öğün kaydet';

  @override
  String get healthHubNutritionLogSub =>
      'Kalori ve makrolarla öğün — hiçbir değer tahmin edilmez';

  @override
  String get healthEmptyMeasurementHistory => 'Henüz ölçüm kaydı yok.';

  @override
  String get healthEmptyLogCta => 'Kayıt ekle';

  @override
  String get chronicTitle => 'Kronik takip';

  @override
  String get chronicIntro =>
      'Düzenli ilaç, ölçüm veya tahlil takibi yapanlar için tek yer.';

  @override
  String chronicMedsCount(String count) {
    return 'Aktif ilaç: $count';
  }

  @override
  String get chronicEmptyMeds => 'Henüz aktif ilaç yok. Eklemek için dokun.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'Son ölçüm: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'Henüz ölçüm kaydı yok. Eklemek için dokun.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıtlı tahlil · son: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'Henüz tahlil kaydı yok. İlk panelini eklemek için dokun.';

  @override
  String get healthChronicRowTitle => 'Kronik takip';

  @override
  String get healthChronicRowSub =>
      'İlaç, ölçüm ve tahlillerini tek yerde izle';

  @override
  String get educationMentorEmpty =>
      'Çalışmalarını kaydettikçe mentorun burada konuşmaya başlar.';

  @override
  String get educationMentorRoleTag => 'MENTOR';

  @override
  String get educationHeroEmptyHint =>
      'Çalışmalarını kaydettikçe haftalık toplamın ve günlük dağılımın burada oluşur.';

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
      'Henüz tahlil eklemedin. Panel sonuçlarını girdiğinde belirteçlerin, referans aralıkların ve trendlerin burada görünür.';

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
      'Henüz yansıma yok. Yeterli günlük girişi biriktiğinde haftalık bir özet burada görünür.';

  @override
  String get mealBreakfast => 'Kahvaltı';

  @override
  String get mealLunch => 'Öğle yemeği';

  @override
  String get mealDinner => 'Akşam yemeği';

  @override
  String get mealSnack => 'Atıştırmalık';

  @override
  String get mealPreWorkout => 'Antrenman öncesi';

  @override
  String get mealPostWorkout => 'Antrenman sonrası';

  @override
  String get healthLogWorkoutTitle => 'Antrenman ekle';

  @override
  String get healthLogCardioTitle => 'Kardiyo ekle';

  @override
  String get healthLogMealTitle => 'Öğün ekle';

  @override
  String get healthLogVitalTitle => 'Ölçüm ekle';

  @override
  String get healthLogSheetSubtitle =>
      'Yalnız girdiğin kaydedilir — hiçbir değer tahmin edilmez.';

  @override
  String get healthFieldName => 'Ad (opsiyonel)';

  @override
  String get healthFieldDurationMin => 'Süre (dk)';

  @override
  String get healthFieldCaloriesKcal => 'Kalori (kcal)';

  @override
  String get healthFieldActivityName => 'Aktivite';

  @override
  String get healthFieldDistanceKm => 'Mesafe (km, opsiyonel)';

  @override
  String get healthFieldProteinG => 'Protein (g)';

  @override
  String get healthFieldCarbsG => 'Karbonhidrat (g)';

  @override
  String get healthFieldFatG => 'Yağ (g)';

  @override
  String get healthFieldValue => 'Değer';

  @override
  String get healthLogSave => 'Kaydet';

  @override
  String get healthLogPositiveNumber => '0\'dan büyük bir sayı gir';

  @override
  String get healthLogSavedSnack => 'Kaydedildi';

  @override
  String get healthLogFailedSnack =>
      'Kaydedilemedi — hiçbir şey yazılmadı, tekrar dene.';

  @override
  String get commonNotSavedSnack =>
      'Uygulanamadı — hiçbir şey değişmedi, tekrar dene.';

  @override
  String get healthVitalRestingHr => 'Dinlenme nabzı';

  @override
  String get healthVitalSystolic => 'Büyük tansiyon';

  @override
  String get healthVitalDiastolic => 'Küçük tansiyon';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'Mobilite';

  @override
  String get healthTrainingTypeOther => 'Diğer';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 seans · $minutes dk';
  }

  @override
  String get healthBodyCompAllMeasurements => 'Tüm ölçümler';

  @override
  String healthBodyCompLatest(String date) {
    return 'Son ölçüm: $date';
  }

  @override
  String get healthStatWaist => 'Bel';

  @override
  String healthMealsCount(int count) {
    return '$count öğün';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'Önceki hafta';

  @override
  String get weeklyNextWeek => 'Sonraki hafta';

  @override
  String get weeklyMetricSleep => 'Uyku ortalaması';

  @override
  String get weeklyMetricWater => 'Su';

  @override
  String get weeklyMetricFocus => 'Odak süresi';

  @override
  String get monthlySummarySection => 'AY ÖZETİ';

  @override
  String get weeklyMetricHabits => 'Alışkanlık';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 tamamlama';
  }

  @override
  String get weeklyMetricRoutines => 'Rutin tamamlama';

  @override
  String get weeklyMetricAlignment => 'Hizalama';

  @override
  String get weeklyMetricJournal => 'Günlük girişi';

  @override
  String weeklyValueHours(String hours) {
    return '$hours sa';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters L';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '%$pct';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return '$start – $end arası notlardan';
  }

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
  String get alignSuggestStartLogging =>
      'Bugün bir şey kaydet — skor, gerçekten girdiğin veriden başlar.';

  @override
  String get alignNoDataYet => 'henüz veri yok';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — uzaktım · 10 — tam hizada · bugün $score';
  }

  @override
  String get profileChronicDiabetes => 'Diyabet';

  @override
  String get profileChronicHypertension => 'Hipertansiyon';

  @override
  String get profileChronicAsthma => 'Astım';

  @override
  String get profileChronicHeart => 'Kalp rahatsızlığı';

  @override
  String get profileChronicThyroid => 'Tiroid';

  @override
  String get profileChronicOther => 'Diğer';

  @override
  String get profileFieldSelectPlaceholder => 'Seç...';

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
  String get backupPartialScopeNotice =>
      'Yalnızca takip kategorileri, takip kayıtları, takip planları, günlük girişleri ve silinme kayıtlarını içerir. Modül veritabanları ve uygulamanın diğer verileri dahil değildir. Bu, eksiksiz bir LifeOS yedeği değildir.';

  @override
  String get backupLocalFileNotice =>
      'Aktarılan JSON dosyası şifrelenmez. Bu cihazda LifeOS içinde saklanır; bu ekran dosya paylaşmaz, iCloud veya Google Drive\'a aktarım yapmaz. Uygulamayı kaldırmak veya cihazı kaybetmek bu kopyayı silebilir.';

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
    return 'Günlük girişleri: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'Atlanan geçersiz: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'Yedek geri yüklensin mi?';

  @override
  String get backupRestoreDialogBody =>
      'Bu işlem yerel verileri değiştirir. Güvenli bir yedeğin olduğundan emin ol.';

  @override
  String get backupCancel => 'İptal';

  @override
  String get backupRestoreConfirm => 'Geri Yükle';

  @override
  String get backupRestoreCompleted => 'Geri yükleme tamamlandı';

  @override
  String get privacyTitle => 'Gizlilik ve Veriler';

  @override
  String get privacyYourDataTitle => 'Verilerin';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS, verilerini öncelikli olarak senin cihazında saklar.';

  @override
  String get privacyYourDataBody2 =>
      'Kayıtlar, kategoriler, planlar ve notlar uygulama deposu kullanılarak yerel olarak saklanır.';

  @override
  String get privacyYourDataBody3 =>
      'İsteğe bağlı eşitleme, çevrimiçi AI, dış veri kaynakları ve çökme raporlama, kendi ayar veya onayları kapsamında ilgili sağlayıcılara veri gönderebilir.';

  @override
  String get privacySyncTitle => 'Eşitleme (İsteğe Bağlı)';

  @override
  String get privacySyncBody1 =>
      'Oturum açılmış bir hesap için bulut eşitlemesini etkinleştirirsen, desteklenen takip öğeleri ve kayıtları o hesaba kopyalanır.';

  @override
  String get privacySyncBody2 =>
      'Eşitleme eksiksiz bir yedek değildir. Güncellemeler veya silmeler cihazlar arasındaki kayıtların yerini alabilir.';

  @override
  String get privacySyncBody3 =>
      'LifeOS\'u eşitlemeyi etkinleştirmeden de kullanabilirsin.';

  @override
  String get privacyBackupTitle => 'Yedekleme ve Dışa Aktarma';

  @override
  String get privacyBackupBody1 =>
      'Yedek araçları, yedek ekranında belirtilen desteklenen verileri dışa aktarır.';

  @override
  String get privacyBackupBody2 =>
      'Yedek ekranı kapsamını ve dosyanın kaydedildiği konumu gösterir. Dışa aktarılan dosyalar bulut eşitlemesinden ayrıdır.';

  @override
  String get privacyBackupBody3 =>
      'Dışa aktarılan dosyalar hassas bilgiler içerebilir.';

  @override
  String get privacyLogsTitle => 'Günlükler ve Tanılama';

  @override
  String get privacyLogsBody1 =>
      'LifeOS, sorunları tanılamaya yardımcı olmak için cihazında teknik günlükler tutar.';

  @override
  String get privacyLogsBody2 =>
      'Yerel günlük ayrıntısı ve çökme raporu gönderimi ayrı ayarlardır.';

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
  String get privacyCrashReportsTitle => 'Çökme raporları';

  @override
  String get privacyCrashReportsBody =>
      'Çökme raporlama, sen açıkça etkinleştirene kadar kapalıdır. Kullanıcı ve e-posta alanları gönderimden önce kaldırılır; teknik hata bağlamı kalabilir. Daha sonra tekrar kapatabilirsin.';

  @override
  String get privacyCrashReportsToggle => 'İsteğe bağlı çökme raporu gönder';

  @override
  String get privacyControlTitle => 'Kontrol Sende';

  @override
  String get privacyControlBody1 => 'Verileri istediğin zaman sil veya arşivle';

  @override
  String get privacyControlBody2 => 'Verilerini dışa aktar veya geri yükle';

  @override
  String get privacyControlBody3 => 'Eşitlemeyi devre dışı bırak';

  @override
  String get privacyControlBody4 => 'Günlükleri temizle';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get privacyPolicyButton => 'Gizlilik Politikasını Görüntüle';

  @override
  String get healthConnectAppleHealthDescription =>
      'Otomatik veri eşitlemesi için Apple Health\'e bağlan';

  @override
  String get healthConnectHealthConnectDescription =>
      'Otomatik veri eşitlemesi için Google Health Connect\'e bağlan';

  @override
  String healthConnectLastSync(String time) {
    return 'Son eşitleme: $time';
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
      'Hızlı Ekle\'yi kullanmak için kategori sabitle.';

  @override
  String get quickAddAddAllFilled => 'Doldurulanları Ekle';

  @override
  String get quickAddNothingToAdd => 'Eklenecek bir şey yok';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıt eklendi';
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
      'Daha fazla çalışma kaydettikçe mentorun bu verilere dayalı kişisel öneriler sunmaya başlar.';

  @override
  String get healthScoreEmptyMessage =>
      'Hazırlık skorun gerçek sağlık verinle hesaplanır. Apple Health\'i bağla ya da uyku/aktivite/HRV kaydet — skorun burada oluşur.';

  @override
  String get healthScoreEmptyCta => 'Sağlık verisi bağla';

  @override
  String get financeDeleteConfirmTitle => 'Silinsin mi?';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 öğün';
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
  String get healthRoutineReminder => 'Hatırlatma';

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
  String get healthStressPss10Title => 'PSS-10 algılanan stres anketi';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'Son Puan: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'Tamamlandı: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10, kişinin bildirdiği algılanan stresi ölçer. Tanı veya puan eşikleri sunmaz.';

  @override
  String get healthStressDailyLogTitle => 'Günlük Stres Kaydı';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Bu hafta: $_temp0 kayıt, $average';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Bu hafta $_temp0 seans';
  }

  @override
  String get healthStressBreathworkNote =>
      'Davranışsal değiştirici: stres puanına en fazla +5 ekler (üst sınır)';

  @override
  String get healthStressMoodTitle => 'Ruh Hâli & Bilişsel';

  @override
  String get healthStressMoodEmpty =>
      'Bu dönemde ruh hâli kaydı yok. Ruh hâlini Bugün ekranından kaydet.';

  @override
  String get healthStressMoodSummaryTitle => 'Ruh Hâli Özeti';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Bu dönemde $_temp0 ruh hâli kaydı';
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
  String get healthPss10ResultDisclaimer =>
      'Bu puan son bir ayda algıladığın stresi yansıtır. Klinik bir tanı değildir. Belirgin stres yaşıyorsan bir sağlık uzmanına başvurmayı düşün.';

  @override
  String get healthPss10Reference =>
      'Kaynak: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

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
  String get healthTimelinePreventiveTitle => 'Önleyici Taramalar';

  @override
  String get healthTimelineDueOverdue => 'Zamanı Gelen / Gecikmiş';

  @override
  String get healthTimelineUpcoming => 'Yaklaşan';

  @override
  String get healthTimelineHistory => 'Geçmiş';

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
  String get trackersTitle => 'Ölçümler';

  @override
  String get trackersAddTooltip => 'Ölçüm ekle';

  @override
  String get trackersSegmentActive => 'Etkin';

  @override
  String get trackersSegmentArchived => 'Arşivlenmiş';

  @override
  String get trackersEmptyActive => 'Henüz ölçüm yok.';

  @override
  String get trackersEmptyArchived => 'Arşivlenmiş ölçüm yok.';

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
  String get trackersSheetNewTitle => 'Yeni Ölçüm';

  @override
  String get trackersSheetEditTitle => 'Ölçümü Düzenle';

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
  String get trackersIconStar => 'Yıldız';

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
  String get trackersColorRed => 'Kırmızı';

  @override
  String get trackersColorTeal => 'Turkuaz';

  @override
  String get trackerDetailDeletedEntriesTitle => 'Silinen kayıtlar';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'Geri yüklenecek silinmiş kayıt yok.';

  @override
  String get trackerDetailRestoreEntry => 'Geri yükle';

  @override
  String get trackerDetailRestoreExplanation =>
      'Geri yükleme, aynı değer, tarih ve notu bu ölçüme yeniden ekler.';

  @override
  String get trackerDetailTitle => 'Ölçüm';

  @override
  String get trackerDetailNotFound => 'Ölçüm bulunamadı';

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
      'Bu, kaydı ölçümünden kaldıracak.';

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
      'Bu işlem geri alınamaz. Bu ölçüm, kayıtları ve planları silinecek. Buluttan silme bağlantı gerektirir ve doğrulanana kadar beklemede kalır.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kategori kalıcı olarak silinsin mi?';
  }

  @override
  String get archiveDeleteManyBody =>
      'Bu işlem geri alınamaz. Bu ölçümler, kayıtları ve planları silinecek. Buluttan silme bağlantı gerektirir ve doğrulanana kadar beklemede kalır.';

  @override
  String get archiveRemotePending =>
      'Buluttan silme henüz doğrulanmadı. İnternete bağlanıp yeniden dene.';

  @override
  String get archiveDeletedLocally =>
      'Bu cihazdan silindi. Buluttan silme beklemede.';

  @override
  String get archiveRemoteConfirmed => 'Buluttan silme doğrulandı.';

  @override
  String get archiveSelectionChanged =>
      'Arşiv değişti. Seçimini kontrol edip yeniden dene.';

  @override
  String get archiveSnackRestored => 'Geri yüklendi';

  @override
  String get archiveSnackDeleted => 'Kalıcı olarak silindi';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kategori kalıcı olarak silindi';
  }

  @override
  String get archiveDateToday => 'bugün';

  @override
  String get archiveDateYesterday => 'dün';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 gün önce';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Dışa aktarılacak: $_temp0 kayıt';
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
  String get searchTypeToSearchTitle => 'Aramak için yaz';

  @override
  String get searchEntriesHint =>
      'Kayıtları not, değer veya kategoriye göre ara.';

  @override
  String get searchCategoriesHint => 'Kategorileri başlığa göre ara.';

  @override
  String get searchNoResultsTitle => 'Sonuç yok';

  @override
  String get searchNoResultsMessage => 'Başka bir arama dene.';

  @override
  String get searchAreasOffNote =>
      'Kapalı hafıza kategorilerindeki kayıtlar aranmaz.';

  @override
  String get searchAreasOffOpen => 'Hafıza ayarlarını aç';

  @override
  String searchShowingLatest(int count) {
    return 'En son $count gösteriliyor (daha fazlası için aramayı daralt)';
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
  String get healthLogsTitle => 'Uygulama Günlükleri';

  @override
  String get healthLogsLoadingTitle => 'Günlükler yükleniyor';

  @override
  String get healthLogsLoadingMessage =>
      'Son uygulama günlükleri getiriliyor...';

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
  String get healthLogsEmptyMessage => 'Uygulama günlükleri burada görünecek.';

  @override
  String get healthLogsEmptyFilterTitle => 'Bu filtre için günlük yok';

  @override
  String get healthLogsEmptyFilterMessage => 'Başka bir filtre dene.';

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
      'Tüm uygulama günlükleri temizlensin mi?';

  @override
  String get healthLogsClearDialogBody =>
      'Bu, tüm uygulama günlüklerini kalıcı olarak kaldıracak.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 belirteç';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0 saat';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 hafta';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün / hafta';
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
  String get templatesBreathingExtendedTitle => 'Uzun nefes verme';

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
  String get templatesDietFasting168Tagline => 'Metabolik esneklik';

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
      'Henüz ruh hâli kaydın yok. Bugünü kaydederek başla.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 aktif hedef · ortalama';
  }

  @override
  String get financeGoalsEtaCompleted => 'tamamlandı';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '~$_temp0 ay · ayda $amount';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 aktif abonelik';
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
  String get diagnosticsTopBarLabel => 'Ayarlar · Tanılama';

  @override
  String get diagnosticsTitle => 'Tanılama';

  @override
  String get diagnosticsIntro =>
      'Bu dosya teknik bilgiyi ve son günlükleri içerir; sorun giderme için kullanılır.';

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
  String get aiJournalTitle => 'Hızlı Kayıt';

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
  String get aiJournalNothingApplied =>
      'Hiçbir şey kaydedilemedi — metnin duruyor. Tekrar dene ya da elle gir.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 işlem uygulandı';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI etkin değil. Metnin korundu; manuel giriş yapabilirsin.';

  @override
  String get healthNoTrainingYet =>
      'Henüz antrenman kaydı yok. Ekle butonuyla ilk antrenmanını kaydet.';

  @override
  String get healthNoBodyDataYet => 'Henüz vücut kompozisyonu verisi yok.';

  @override
  String get healthNoNutritionYet =>
      'Henüz beslenme kaydı yok. Ekle butonuyla ilk öğününü kaydet.';

  @override
  String get healthNoMealsLogged => 'Bugün için kayıtlı öğün yok.';

  @override
  String get healthBiologyTopBarLabel => 'Sağlık · Biyoloji';

  @override
  String get healthNoVitalsYet =>
      'Henüz vital ölçümü yok. Ekle butonuyla ilk ölçümünü kaydet.';

  @override
  String get healthNoBloodPanelYet => 'Henüz kan paneli kaydı yok.';

  @override
  String get healthNoNutrientPanelYet => 'Henüz besin paneli kaydı yok.';

  @override
  String get healthSupplementStackTitle => 'Bugünün takviyeleri';

  @override
  String get archivedCatsTitle => 'Arşivlenmiş Kategoriler';

  @override
  String get archivedCatsEmptyTitle => 'Arşivlenmiş kategori yok';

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
  String get sysRecoveryKeyAccessUnavailable =>
      'Uygulama şu anda verilerinin güvenlik anahtarına erişemiyor. Güvenli depolama erişimi geri geldiğinde yeniden dene veya destek al. Yerel verileri sıfırlamak anahtar erişimini geri getirmez.';

  @override
  String get sysRecoveryTemporaryFault =>
      'Verilerin hâlâ bu telefonda. Depolama alanı aç ya da biraz bekle, sonra tekrar dene. Sorun sürerse destek al.';

  @override
  String get sysRecoveryResetUnfinished =>
      'Sıfırlama bitmedi. Bazı veriler silinmiş olabilir. Devam edersen kalanlar da silinir.';

  @override
  String get sysRecoveryFaultPersists =>
      'Uygulama birkaç açılışta verilerini açamadı. Veriler hâlâ bu telefonda. Önce telefonu yeniden başlat, uygulamayı güncelle ve tekrar dene. Bu işe yaramazsa destek al ya da sıfırlayıp yeniden başla.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'Verilerin hâlâ bu telefonda, ancak güvenlik anahtarı telefon yedeklenirken ya da değiştirilirken birlikte aktarılmadı.\n\nEski telefonunda uygulamayı güncelle ve Ayarlar\'daki “$feature” ile taşıma dosyası oluştur. Ya da bu telefonu şifreli bir bilgisayar yedeğinden yeniden kur.\n\nEski telefonun artık elinde değilse bu veriler açılamaz. Sıfırlayıp yeniden başlayabilirsin.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'Verilerin hâlâ bu telefonda, ancak güvenlik anahtarı telefon yedeklenirken ya da değiştirilirken birlikte aktarılmadı.\n\nEski telefonunda uygulamayı güncelle ve Ayarlar\'daki “$feature” ile taşıma dosyası oluştur.\n\nEski telefonun artık elinde değilse bu veriler açılamaz. Sıfırlayıp yeniden başlayabilirsin.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'Sıfırlamak, bu telefondaki verileri kalıcı olarak siler ve geri alınamaz.';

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
  String get safeRecoveryResetDialogTitle => 'Veriler sıfırlansın mı?';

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
  String get aiConfirmReviewTitle => 'Yapay Zekâ Sonuçlarını İncele';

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
  String get educationPomodoroSessionsEmpty => 'Bugün çalışma kaydı yok.';

  @override
  String get educationPomodoroCourseLabel => 'KONU';

  @override
  String get educationPomodoroCoursePick => 'Konu seç';

  @override
  String get educationPomodoroNoCourses =>
      'Odak sürenin kaydedilmesi ve analitiğinde görünmesi için önce bir konu ekle.';

  @override
  String get educationPomodoroAddCourse => 'Konu ekle';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    return '$count tamamlanan odak bloğu kaydedilemedi.';
  }

  @override
  String get educationPomodoroSavedToday => 'Bugün kaydedilen';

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
      'HRV temel seviyenin altında, hafif bir gün düşün';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV belirgin şekilde baskılanmış, dinlenmeye öncelik ver';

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
      'Son zamanlarda yüksek antrenman yükü, toparlanmanı izle';

  @override
  String get recoveryRecGood => 'Toparlanma iyi görünüyor, antrenmana hazırsın';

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
  String get brainCyclePhaseMenstrual => 'Adet';

  @override
  String get brainCyclePhaseFollicular => 'Foliküler';

  @override
  String get brainCyclePhaseOvulation => 'Ovülasyon';

  @override
  String get brainCyclePhaseLuteal => 'Luteal';

  @override
  String get onboardingRecoAddFailed => 'Eklenemedi. Lütfen tekrar dene.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutin + 1 program eklendi';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $_temp0 rutin eklendi';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7 Günlük Uyku Yenilenmesi';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      '21 Günlük Sabah Yenilenmesi';

  @override
  String get onboardingRecoProgramHabit66 => '66 Günlük Yeni Alışkanlık';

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
      'Önümüzdeki birkaç gece 30-60 dakika fazladan uyumayı hedefle';

  @override
  String get healthInsightSleepDebtStep2 => 'Tutarlı bir uyku programı sürdür';

  @override
  String get healthInsightSleepDebtStep3 =>
      'Yatmadan 1 saat önce ekran süresini sınırla';

  @override
  String get healthInsightLoadSpikeTitle => 'Antrenman Yükü Sıçraması';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'Haftalık antrenman yükü geçen haftaya göre %$percent arttı. Hızlı yük artışları yaralanma riskini yükseltebilir.';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'Daha hafif bir seans veya aktif toparlanma günü düşün';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'Olağandışı yorgunluk veya eklem rahatsızlığı için kendini izle';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'Antrenman yükünü haftada %10-15 oranında kademeli artır';

  @override
  String get healthInsightStressHighTitle => 'Yüksek Stres Tespit Edildi';

  @override
  String healthInsightStressHighReason(int score) {
    return 'Stres puanın $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 =>
      '5 dakikalık bir nefes egzersizi dene';

  @override
  String get healthInsightStressHighStep2 =>
      'Mümkünse dışarıda kısa bir yürüyüş yap';

  @override
  String get healthInsightStressHighStep3 =>
      'Farkındalık için stresine neyin yol açtığını not etmeyi düşün';

  @override
  String get healthInsightNutritionTitle => 'Beslenme Hedef Dışı';

  @override
  String healthInsightNutritionReason(int score) {
    return 'Beslenme uyum puanın $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'Kalori ve makro hedeflerini gözden geçir';

  @override
  String get healthInsightNutritionStep2 =>
      'Önümüzdeki 2-3 gün için öğünlerini önceden planla';

  @override
  String get healthInsightNutritionStep3 =>
      'Takip zorsa önce protein alımına odaklan';

  @override
  String get healthInsightCardioTitle => 'Kardiyometabolik Metrikler';

  @override
  String get healthInsightCardioReason =>
      'Bazı kardiyometabolik göstergeler normal aralığın dışında.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'Ortalama tansiyonun $systolic/$diastolic mmHg; normal aralığın dışında.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'HbA1c değerin $value; normal aralığın dışında.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'Ortalama tansiyonun $systolic/$diastolic mmHg ve HbA1c değerin $hba1c; ikisi de normal aralığın dışında.';
  }

  @override
  String get healthInsightCardioStep1 => 'Bu eğilimleri sağlık uzmanınla görüş';

  @override
  String get healthInsightCardioStep2 => 'Düzenli takibi sürdür';

  @override
  String get healthInsightCardioDisclaimer =>
      'Bu bir tıbbi teşhis değildir. Klinik yorum için lütfen bir sağlık uzmanına danış.';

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
      'Bu gece 8+ saat uykuya öncelik ver';

  @override
  String get healthInsightSystemStrainStep2 =>
      'Bir dinlenme veya aktif toparlanma günü düşün';

  @override
  String get healthInsightSystemStrainStep3 =>
      'Kafein ve uyarıcı alımını azalt';

  @override
  String get healthInsightAutonomicTitle => 'Sempatik Aktivite Artmış';

  @override
  String get healthInsightAutonomicStep1 =>
      'Derin nefes veya kutu nefesi (4-7-8 düzeni) uygula';

  @override
  String get healthInsightAutonomicStep2 =>
      'Yüksek yoğunluklu antrenmanı geçici olarak sınırla';

  @override
  String get healthInsightAutonomicStep3 =>
      'Parasempatik aktivasyona odaklan: doğa yürüyüşleri, meditasyon';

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
      'Risk profilini sağlık uzmanınla görüş';

  @override
  String get healthInsightCardioRiskStep2 =>
      'Değiştirilebilir faktörlere odaklan: egzersiz, beslenme, stres yönetimi';

  @override
  String get healthInsightCrpSpikeTitle =>
      'İltihaplanma Sıçraması Tespit Edildi';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'Belirtileri izle ve herhangi bir hastalığı kaydet';

  @override
  String get healthInsightCrpSpikeStep2 => 'Yeterince dinlen ve toparlan';

  @override
  String get healthInsightCrpSpikeStep3 =>
      '2-4 hafta içinde takip CRP testi yaptırmayı düşün';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    return '$count Tarama Zamanı Geldi';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Planlanması gerekebilecek $count koruyucu taraman var.',
      one: 'Planlanması gerekebilecek 1 koruyucu taraman var.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'Sağlık Zaman Tüneli\'nde tarama programını gözden geçir';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'Zamanı geçmiş kontrolleri sağlık uzmanınla planla';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'Genel farkındalık hatırlatıcıları. Gerçek tarama programını sağlık uzmanın belirler.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'Puan: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'Kondisyon Dikkat Gerektiriyor';

  @override
  String get healthInsightFitnessModerateTitle => 'Kondisyon Geliştirilebilir';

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
  String get healthInsightStressModerateTitle => 'Stres Azaltılabilir';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'Kardiyometabolik Sağlık Dikkat Gerektiriyor';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'Kardiyometabolik Sağlık Geliştirilebilir';

  @override
  String get healthInsightFitnessActionStep1 =>
      'Haftada 150+ dakika orta yoğunlukta aktivite hedefle (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      '10 dakikalık yürüyüş seanslarıyla başlayıp kademeli artır';

  @override
  String get healthInsightStrengthActionStep1 =>
      'Haftada 2+ kuvvet antrenmanı gününü hedefle (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'Büyük kas grupları için bileşik hareketlere odaklan';

  @override
  String get healthInsightSleepActionStep1 =>
      'Gecede 7+ saat uykuyu hedefle (AASM)';

  @override
  String get healthInsightSleepActionStep2 =>
      'Tutarlı bir uyku programı sürdür';

  @override
  String get healthInsightNutritionActionStep1 =>
      'Daha iyi takip için öğünleri tutarlı şekilde kaydet';

  @override
  String get healthInsightNutritionActionStep2 =>
      'Önce protein hedeflerine ulaşmaya odaklan';

  @override
  String get healthInsightStressActionStep1 =>
      'Son stres kayıtlarını gözden geçir';

  @override
  String get healthInsightStressActionStep2 =>
      'Her gün 5 dakika nefes çalışması veya meditasyon dene';

  @override
  String get healthInsightCardiometabolicActionStep1 => 'Düzenli takibi sürdür';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'Yorum için sağlık uzmanına danış';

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
      '60 yaş ve üzeri yetişkinler için yıllık göz muayenesi önerilir.';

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
      '40 yaş ve üzeri yetişkinler için yıllık lipit testi önerilir.';

  @override
  String get screeningDiabetesTitle => 'Diyabet Taraması (HbA1c/Açlık Glukozu)';

  @override
  String get screeningDiabetesRationale =>
      '35 yaş ve üzeri yetişkinler için 3 yılda bir diyabet taraması önerilir.';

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
      'Sağlık analitiği için henüz yeterli veri yok. Egzersiz, uyku ve beslenme verilerini kaydetmeye başladıkça kişisel içgörüler burada görünecek.';

  @override
  String get genericError => 'Bir hata oluştu. Lütfen tekrar dene.';

  @override
  String get paywallUpgradeCta => 'Yükselt';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'Aylık Özet';

  @override
  String get paywallLabelHealthAnalytics => 'Sağlık Analitiği';

  @override
  String get paywallLabelEducationAnalytics => 'Eğitim Analitiği';

  @override
  String get appShellOfflineBanner =>
      'Çevrimdışı — değişikliklerin yerel olarak kaydediliyor';

  @override
  String get paywallLabelAiJournal => 'AI Günlüğü';

  @override
  String get lifeJournalSaveFailed =>
      'Kaydedilemedi — metnin kutuda duruyor, tekrar dene.';

  @override
  String get paywallLabelTrackers => 'Ölçümler';

  @override
  String get paywallLabelCrossDomain => 'Alanlar Arası İçgörüler';

  @override
  String get paywallLabelZReport => 'Z-Raporu';

  @override
  String unitMinutesShort(String value) {
    return '$value dk';
  }

  @override
  String get unitHourShort => 'sa';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target dk';
  }

  @override
  String unitDaysShort(String value) {
    return '$value gün';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get routineTypeAvoidLabel => 'Bırakma';

  @override
  String get bloodCategoryHematology => 'Hematoloji';

  @override
  String get bloodCategoryMetabolic => 'Metabolik';

  @override
  String get bloodCategoryLipid => 'Lipit';

  @override
  String get bloodCategoryLiver => 'Karaciğer';

  @override
  String get bloodCategoryKidney => 'Böbrek';

  @override
  String get bloodCategoryThyroid => 'Tiroid';

  @override
  String get bloodCategoryHormone => 'Hormon';

  @override
  String get bloodCategoryVitamin => 'Vitamin';

  @override
  String get bloodCategoryMineral => 'Mineral';

  @override
  String get bloodCategoryInflammation => 'İltihap';

  @override
  String get bloodCategoryCardiac => 'Kardiyak';

  @override
  String get meditationLevelBeginner => 'Başlangıç';

  @override
  String get meditationLevelIntermediate => 'Orta';

  @override
  String get meditationLevelAdvanced => 'İleri';

  @override
  String get meditationProg1Title => '7 Günlük Farkındalık';

  @override
  String get meditationProg1Style => 'Farkındalık';

  @override
  String get meditationProg1Duration => '7 gün × 10 dk';

  @override
  String get meditationProg1Desc =>
      'Nefese dönüş, vücut taraması, anı fark etme.';

  @override
  String get meditationProg1S1 => 'Gün 1 — Sadece nefes (10 dk)';

  @override
  String get meditationProg1S2 => 'Gün 2 — Vücut taraması (10 dk)';

  @override
  String get meditationProg1S3 => 'Gün 3 — Düşüncelere bakma (12 dk)';

  @override
  String get meditationProg1S4 => 'Gün 4 — Ses farkındalığı (10 dk)';

  @override
  String get meditationProg1S5 => 'Gün 5 — Yürüyüş meditasyonu (15 dk)';

  @override
  String get meditationProg1S6 => 'Gün 6 — Açık farkındalık (15 dk)';

  @override
  String get meditationProg1S7 => 'Gün 7 — Şükran + niyet (12 dk)';

  @override
  String get meditationProg2Title => 'Metta (Sevgi-Şefkat)';

  @override
  String get meditationProg2Style => 'Sevgi-Şefkat';

  @override
  String get meditationProg2Duration => '14 gün × 12 dk';

  @override
  String get meditationProg2Desc =>
      'Önce kendine, sonra yakınlarına, sonra herkese şefkat gönderme.';

  @override
  String get meditationProg2S1 => 'Hafta 1 — Kendine sevgi';

  @override
  String get meditationProg2S2 =>
      'Hafta 2 — Sevdiklerine, tanımadıklarına, herkese';

  @override
  String get meditationProg3Title => 'Nefes Çalışması Programı';

  @override
  String get meditationProg3Style => 'Pranayama';

  @override
  String get meditationProg3Duration => '21 gün × 15 dk';

  @override
  String get meditationProg3Desc =>
      '4-7-8, kutu nefes ve dönüşümlü burun deliği teknikleri.';

  @override
  String get meditationProg3S1 => 'Hafta 1 — 4-7-8 nefes';

  @override
  String get meditationProg3S2 => 'Hafta 2 — Kutu nefes (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'Hafta 3 — Nadi Shodhana (dönüşümlü burun deliği)';

  @override
  String get meditationProg4Title => 'Uyku Meditasyonu';

  @override
  String get meditationProg4Style => 'Yoga Nidra';

  @override
  String get meditationProg4Duration => 'Esnek × 20 dk';

  @override
  String get meditationProg4Desc =>
      'Yatakta tüm vücudu gevşetme, uykuya dalma.';

  @override
  String get meditationProg4S1 => 'Vücut taraması (20 dk)';

  @override
  String get meditationProg4S2 => 'Yoga Nidra rotasyonu (20 dk)';

  @override
  String get meditationProg4S3 => 'Sayma + nefes (15 dk)';

  @override
  String get meditationProg5Title => 'Odak Geliştirme';

  @override
  String get meditationProg5Style => 'Konsantrasyon';

  @override
  String get meditationProg5Duration => '30 gün × 12 dk';

  @override
  String get meditationProg5Desc =>
      'Tek noktaya yöneliş, dikkatin sürekliliği.';

  @override
  String get meditationProg5S1 => 'Hafta 1 — Mum aleve bakma';

  @override
  String get meditationProg5S2 => 'Hafta 2 — Mantra tekrarı';

  @override
  String get meditationProg5S3 => 'Hafta 3 — Sayma (1-10)';

  @override
  String get meditationProg5S4 => 'Hafta 4 — Açık dikkat';

  @override
  String get meditationProg6Title => 'Vipassana (İçgörü)';

  @override
  String get meditationProg6Style => 'İçgörü';

  @override
  String get meditationProg6Duration => '60 gün × 30 dk';

  @override
  String get meditationProg6Desc =>
      'Düşünce ve duyguların geçici doğasını gözlemleme.';

  @override
  String get meditationProg6S1 => 'Ay 1 — Anapana (nefes farkındalığı)';

  @override
  String get meditationProg6S2 => 'Ay 2 — Vipassana (beden duyumları)';

  @override
  String legalLastUpdated(String date) {
    return 'Son güncelleme: $date';
  }

  @override
  String get legalPrivacyTitle => 'Gizlilik Politikası';

  @override
  String get legalPrivacyUpdatedDate => '30 Aralık 2026';

  @override
  String get legalPrivacyContact =>
      'Veri silme, taşıma veya itiraz talepleri için: support@yulalab.com — KVKK kapsamında 30 gün içinde yanıtlanır.';

  @override
  String get legalPrivacyS1Heading => '1. Toplanan veriler';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS, sağlık, finans, eğitim ve yaşam verilerini öncelikle cihazında işler. Hesap oluşturursan e-posta adresin ve kimlik doğrulama kaydın Supabase\'de saklanır. Uygulama, kurulumunu ve senkronizasyon çakışmalarını ayırt etmek için rastgele üretilen bir cihaz kimliği kullanır.';

  @override
  String get legalPrivacyS1P2 => 'Toplanabilecek veriler:';

  @override
  String get legalPrivacyS1P3 => '• Hesap: e-posta, hash\'lenmiş şifre';

  @override
  String get legalPrivacyS1P4 =>
      '• Sağlık: kendin girdiğin uyku, antrenman, beslenme, ilaç ve vital kayıtları. LifeOS, izin verirsen Apple Health / Health Connect\'ten yalnızca adım, uyku ve antrenman verilerini okur; adet günlerini yalnızca döngü takibinde ayrıca izin verirsen okur. LifeOS bu uygulamalara hiçbir şey yazmaz.';

  @override
  String get legalPrivacyS1P5 =>
      '• Finans: işlem, bütçe, hedef, abonelik kayıtları';

  @override
  String get legalPrivacyS1P6 => '• Yaşam: alışkanlık, journal, şükran, vizyon';

  @override
  String get legalPrivacyS1P7 =>
      '• Tanılama: Sentry hata raporları yalnızca crash reporting seçeneğini açıkça etkinleştirirsen gönderilir. Kullanıcı ve e-posta alanları gönderimden önce kaldırılır; teknik cihaz, işletim sistemi ve hata bağlamı kalabilir.';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: çevrimiçi metin işleme her istek için ayrı onay gerektirir. Onayda seçilen metin, varsa yerel referans tarihi, sağlayıcı ve model gösterilir. Bulut senkronizasyonu onayı AI paylaşımını kapsamaz.';

  @override
  String get legalPrivacyS1P9 =>
      '• Teknik tanımlayıcı: rastgele cihaz kimliği, uygulama sürümü ve senkronizasyon durum bilgileri';

  @override
  String get legalPrivacyS2Heading => '2. Veri depolama';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS kayıtları cihazdaki uygulama depolarında tutar. Koruma platforma ve depolama türüne bağlıdır; Beyin Ayarları güncel depolama durumunu gösterir. İsteğe bağlı bulut senkronu siz etkinleştirene kadar kapalıdır.';

  @override
  String get legalPrivacyS2P2 =>
      'Bulut senkronunu açıkça etkinleştirirseniz desteklenen takip içeriği, cihaz kimliği ve zaman damgaları Supabase altyapısına aktarılır. Erişim, hesap kimliği ve Row Level Security politikalarıyla sınırlandırılır; hiçbir çevrimiçi sistem için mutlak erişim veya kesintisizlik garantisi verilmez.';

  @override
  String get legalPrivacyS3Heading => '3. Üçüncü taraf servisler';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (hesap + isteğe bağlı senkronizasyon): e-posta ve kimlik doğrulama kaydını, senkronizasyon açıldığında desteklenen takip içeriğini ve teknik senkronizasyon alanlarını işler.';

  @override
  String get legalPrivacyS3P2 =>
      '• Çevrimiçi AI isteğe bağlıdır ve her istek için tam metnin ayrı onayını gerektirir. Manuel kayıt AI olmadan çalışır.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (isteğe bağlı tanılama): yalnız crash reporting\'i açıkça etkinleştirirsen hata ve performans olayları gönderebilir. Otomatik oturum takibi kapalıdır; kullanıcı ve e-posta alanları temizlenir, teknik bağlam kalabilir.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: abonelik yönetimi.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: sadece sen izin verirsen okunur.';

  @override
  String get legalPrivacyS4Heading => '4. AI veri kullanımı';

  @override
  String get legalPrivacyS4P1 =>
      'Çevrimiçi AI kullanılabilir olduğunda, onaylanan metin kimlik doğrulamalı LifeOS geçidi üzerinden onayda belirtilen sağlayıcıya iletilir. Yalnız seçilen metin ve gerekli referans tarihi gönderilir; kayıt geçmişi, ses ve fotoğraflar otomatik eklenmez. Geçit; erişim ve kullanım kontrolü için istek kimliklerini, hesap/oturum kimliklerini, kota zamanlarını ve token/maliyet sayaçlarını saklar; ham metin ve model yanıtlarını kota defterine kaydetmez. Sağlayıcının işlemesi ilgili sağlayıcının geçerli koşullarına tabidir. Yerel manuel kayıt AI veya bulut senkronizasyonu gerektirmez.';

  @override
  String get legalPrivacyS5Heading => '5. KVKK / GDPR hakların';

  @override
  String get legalPrivacyS5P1 =>
      'KVKK ve GDPR çerçevesinde şu haklara sahipsin:';

  @override
  String get legalPrivacyS5P2 =>
      '• Verilerine erişme ve kopyasını isteme (Ben → Dışa aktar)';

  @override
  String get legalPrivacyS5P3 => '• Verilerini düzeltme';

  @override
  String get legalPrivacyS5P4 =>
      '• Hesabının ve verilerinin silinmesini talep etme (Ayarlar → Hesap → Hesabımı kalıcı olarak sil veya web silme adımları). Yerel sonuç, uzak hesabın silindiğini kanıtlamaz; ayrı tamamlanma onayı beklenmelidir. Silme işlem kayıtları, hizmet hata günlükleri, güvenlik veya audit kayıtları ve mağaza faturalama geçmişi operasyonel ya da yasal gereklilik sürdüğü ölçüde saklanabilir.';

  @override
  String get legalPrivacyS5P5 => '• İşlemeye itiraz etme';

  @override
  String get legalPrivacyS5P6 =>
      '• Verilerini başka servise taşıma (JSON export)';

  @override
  String get legalPrivacyS6Heading => '6. Çocukların gizliliği';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS yalnızca yetişkinler içindir. Kullanmak için 18 yaşında veya daha büyük olmalısın.';

  @override
  String get legalPrivacyS7Heading => '7. Değişiklikler';

  @override
  String get legalPrivacyS7P1 =>
      'Bu politika değiştirildiğinde uygulama içi bildirim göndereceğiz. Önemli değişikliklerde tekrar onay isteyeceğiz.';

  @override
  String get legalTermsTitle => 'Kullanım Koşulları';

  @override
  String get legalTermsUpdatedDate => '20 Ekim 2026';

  @override
  String get legalTermsContact =>
      'Hukuki sorular ve şikayetler için: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. Hizmet tanımı';

  @override
  String get legalTermsS1P1 =>
      'LifeOS, kullanıcının sağlık, finans, eğitim, yaşam ve araç verilerini tek bir uygulamada takip etmesine yardım eden kişisel yaşam işletim sistemidir. Bilgi amaçlıdır — tıbbi, finansal veya hukuki tavsiye DEĞİLDİR.';

  @override
  String get legalTermsS2Heading => '2. Hesap sorumluluğu';

  @override
  String get legalTermsS2P1 =>
      'Hesap güvenliğin senin sorumluluğundadır. Şifrenin gizliliğini sen korursun. Hesabın izinsiz kullanıldığında en kısa sürede bize bildirim ver.';

  @override
  String get legalTermsS3Heading => '3. Abonelik ve ücretler';

  @override
  String get legalTermsS3P1 =>
      'LifeOS temel özellikleri ücretsizdir. Kullanılabilir plan adları, dönemler, fiyatlar ve satış uygunluğu yalnız satın alma anındaki imzalı App Store veya Google Play satın alma yüzeyinde gösterildiği kadardır. Eski satın alımlar geri yükleme veya geçiş için ayrıca tanınabilir; bu belge belirli bir plan teklifi değildir.';

  @override
  String get legalTermsS3P2 =>
      'Abonelikler, mağazanızın gösterdiği fiyat, faturalama dönemi ve yenileme koşullarına göre otomatik yenilenir. Yenilemeyi mağazanızın koşullarına göre bir sonraki faturalama tarihinden önce yönetin veya iptal edin. LifeOS uygulamasını kaldırmak ya da LifeOS hesabınızı silmek, mağaza aboneliğini otomatik olarak iptal etmez.';

  @override
  String get legalTermsS3P3 =>
      'Aboneliğinizi yönetmek veya iade istemek için satın aldığınız mağazayı kullanın. Apple: https://support.apple.com/118428 ve https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 ve https://support.google.com/googleplay/answer/2479637. İade uygunluğu ve iptal kuralları ülkeye veya bölgeye göre değişir. Emredici yasal haklarınız saklıdır.';

  @override
  String get legalTermsS4Heading => '4. Yasak kullanımlar';

  @override
  String get legalTermsS4P1 => 'LifeOS\'i şu amaçlarla kullanmak yasaktır:';

  @override
  String get legalTermsS4P2 => '• Yasa dışı faaliyetler';

  @override
  String get legalTermsS4P3 =>
      '• Başka kullanıcıların verilerine yetkisiz erişim';

  @override
  String get legalTermsS4P4 =>
      '• Servisin tersine mühendisliği veya reverse engineering';

  @override
  String get legalTermsS4P5 =>
      '• Spam, sahte hesap üretimi, otomatik veri çekme (scraping)';

  @override
  String get legalTermsS5Heading => '5. Tıbbi/finansal disclaimer';

  @override
  String get legalTermsS5P1 =>
      'LifeOS\'in sağlık önerileri ve AI içgörüleri sadece bilgi amaçlıdır. Tıbbi durum için doktorunuza, finansal kararlar için mali müşavirinize danışın.';

  @override
  String get legalTermsS6Heading => '6. Sorumluluk sınırı';

  @override
  String get legalTermsS6P1 =>
      'LifeOS \"olduğu gibi\" sunulur. Kesintisiz veya hatasız çalışacağı garanti edilmez. Veri kaybı, doğrudan veya dolaylı zararlar için sorumluluk üstlenmiyoruz — düzenli yedek alman önerilir.';

  @override
  String get legalTermsS7Heading => '7. Fesih';

  @override
  String get legalTermsS7P1 =>
      'Bu koşulları ihlal edersen hesabını askıya alma veya kapatma hakkını saklı tutarız. Sen de istediğin zaman hesabını silebilirsin (Ayarlar → Hesap → Hesabımı kalıcı olarak sil).';

  @override
  String get legalTermsS8Heading => '8. Uygulanacak hukuk';

  @override
  String get legalTermsS8P1 =>
      'Bu koşullar Türkiye Cumhuriyeti hukukuna tabidir. Anlaşmazlıklar İstanbul mahkemelerinin yetkisindedir.';

  @override
  String get routerMissingDateParam => 'Eksik tarih parametresi';

  @override
  String get routerMissingTrackerId => 'Eksik ölçüm kimliği';

  @override
  String get routerMissingTaskId => 'Eksik görev ID\'si';

  @override
  String get routerNotFoundTitle => 'Sayfa bulunamadı';

  @override
  String routerNotFoundMessage(String location) {
    return 'Aradığını bulamadık.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'Ana sayfaya dön';

  @override
  String get homeDomainAssets => 'Varlıklar';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count varlık',
      one: '1 varlık',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vadesi gelen: $count',
      one: 'Vadesi gelen: 1',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'Varlıklar';

  @override
  String get assetsEmpty =>
      'Henüz varlık yok. İlkini ekle — bir araç, beyaz eşya ya da takip etmek istediğin başka bir şey.';

  @override
  String get assetsEmptyCta => 'Varlık ekle';

  @override
  String get assetsKindVehicle => 'Araç';

  @override
  String get assetsKindAppliance => 'Beyaz eşya';

  @override
  String get assetsKindElectronics => 'Elektronik';

  @override
  String get assetsKindOther => 'Diğer';

  @override
  String get assetsFuelGasoline => 'Benzin';

  @override
  String get assetsFuelDiesel => 'Dizel';

  @override
  String get assetsFuelHybrid => 'Hibrit';

  @override
  String get assetsFuelEv => 'Elektrikli (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'Diğer';

  @override
  String get assetsFieldName => 'Ad';

  @override
  String get assetsFieldPurchaseDate => 'Satın alma tarihi (opsiyonel)';

  @override
  String get assetsFieldPurchaseCost => 'Satın alma tutarı (opsiyonel)';

  @override
  String get assetsFieldWarrantyUntil => 'Garanti bitişi (opsiyonel)';

  @override
  String get assetsFieldInsuranceRenewal => 'Sigorta yenileme (opsiyonel)';

  @override
  String get assetsFieldSerialNo => 'Seri numarası (opsiyonel)';

  @override
  String get assetsFieldMake => 'Marka';

  @override
  String get assetsFieldModel => 'Model';

  @override
  String get assetsFieldModelYear => 'Model yılı';

  @override
  String get assetsFieldMileage => 'Kilometre (km)';

  @override
  String get assetsSectionVehicleDetails => 'Araç detayları';

  @override
  String get assetsSave => 'Kaydet';

  @override
  String get assetsFormAddTitle => 'Varlık ekle';

  @override
  String get assetsFormEditTitle => 'Varlığı düzenle';

  @override
  String get assetsValidationNameRequired => 'Ad zorunludur';

  @override
  String get assetsEditButton => 'Düzenle';

  @override
  String get assetsSectionReminders => 'HATIRLATMALAR';

  @override
  String get assetsSectionRecords => 'KAYITLAR';

  @override
  String get assetsReminderKindOilChange => 'Yağ değişimi';

  @override
  String get assetsReminderKindInspection => 'Muayene';

  @override
  String get assetsReminderKindTireSeasonal => 'Mevsimlik lastik';

  @override
  String get assetsReminderKindBattery12v => '12V akü';

  @override
  String get assetsReminderKindBrakeFluid => 'Fren hidroliği';

  @override
  String get assetsReminderKindService => 'Bakım';

  @override
  String get assetsReminderKindCustom => 'Hatırlatma';

  @override
  String get assetsReminderWarranty => 'Garanti bitiyor';

  @override
  String get assetsReminderInsurance => 'Sigorta yenileme';

  @override
  String get assetsDueBadge => 'vadesi geldi';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
      one: '1 gün sonra',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km kaldı',
      one: '1 km kaldı',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'Bakım şablonlarını kur';

  @override
  String get assetsApplyTemplatesSub =>
      'Bu aracın yakıt tipine göre standart hatırlatmalar ekler (yağ değişimi, lastik, muayene…).';

  @override
  String get assetsApplyTemplatesDone =>
      'Bakım hatırlatmaları kuruldu — tarihleri yaklaştıkça burada görünecek.';

  @override
  String get assetsRemindersEmpty => 'Henüz hatırlatma yok.';

  @override
  String get assetsRecordsEmpty => 'Henüz kayıt yok.';

  @override
  String get assetsRecordAdd => 'Kayıt ekle';

  @override
  String get assetsRecordTypeService => 'Bakım';

  @override
  String get assetsRecordTypeFuel => 'Yakıt';

  @override
  String get assetsRecordTypeCharge => 'Şarj';

  @override
  String get assetsRecordTypeInsurance => 'Sigorta';

  @override
  String get assetsRecordTypeTax => 'Vergi';

  @override
  String get assetsRecordTypeRepair => 'Tamir';

  @override
  String get assetsRecordTypeInspection => 'Muayene';

  @override
  String get assetsRecordTypeOther => 'Diğer';

  @override
  String get assetsRecordFieldAmount => 'Tutar (opsiyonel)';

  @override
  String get assetsRecordFieldDate => 'Tarih';

  @override
  String get assetsRecordFieldOdometer => 'Kilometre (opsiyonel)';

  @override
  String get assetsRecordFieldEnergy => 'Enerji (kWh, opsiyonel)';

  @override
  String get assetsRecordFieldNote => 'Not (opsiyonel)';

  @override
  String get assetsDeleteConfirmTitle => 'Varlık silinsin mi?';

  @override
  String get assetsDeleteConfirmBody =>
      'Bu, bağlı kayıtları ve hatırlatmaları da silecek. Bu işlem geri alınamaz.';

  @override
  String get assetsDeleteConfirmConfirm => 'Sil';

  @override
  String get assetsDeleteConfirmCancel => 'Vazgeç';

  @override
  String get assetsRecordDeleteConfirmTitle => 'Kayıt silinsin mi?';

  @override
  String get assetsRecordDeleteConfirmBody => 'Bu işlem geri alınamaz.';

  @override
  String get assetsMileageUpdate => 'Kilometreyi güncelle';

  @override
  String get assetsMileageUpdateField => 'Güncel kilometre (km)';

  @override
  String get assetsRecordFinanceToggle => 'Finans\'a harcama olarak da kaydet';

  @override
  String get assetsRecordFinanceSnack => 'Kayıt eklendi · Finans\'a işlendi';

  @override
  String get assetsRecordBridgedTag => 'Finans\'ta';

  @override
  String get assetsDueNotifTitle => 'Bir varlığının yaklaşan tarihi var';

  @override
  String get assetsDueNotifBody =>
      'Hatırlatmalarına bak — senin onayın olmadan hiçbir şey kaydedilmez.';

  @override
  String get importTitle => 'Veri içe aktar';

  @override
  String get importIntro =>
      'Verin senin. Başka bir uygulamadan dışa aktardığın dosyayı buraya getir — LifeOS\'a hiçbir şey yazılmadan önce her satırı görüp onaylarsın.';

  @override
  String get importSupportedFormats =>
      'Desteklenen formatlar: Fuelio · Drivvo · Daylio · Loop Habit Tracker · Genel CSV';

  @override
  String get importPickFile => 'Dosya seç';

  @override
  String get importDrivvoUnsupported =>
      'Bu Drivvo varyantını doğrulayamadık — dosyanı paylaşırsan bu varyantı da ekleriz.';

  @override
  String get importGenericPreviewTitle => 'İlk 5 satır';

  @override
  String get importHasHeader => 'İlk satır başlık';

  @override
  String get importColumnDate => 'Tarih *';

  @override
  String get importColumnAmount => 'Tutar *';

  @override
  String get importColumnType => 'Tür';

  @override
  String get importColumnCategory => 'Kategori';

  @override
  String get importColumnNote => 'Not';

  @override
  String get importColumnNone => 'Yok';

  @override
  String importColumnGeneric(int index) {
    return 'Kolon $index';
  }

  @override
  String get importPreviewButton => 'Önizle';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read',
      one: '$read',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors',
      one: '$errors',
    );
    return '$_temp0 satır okundu · $_temp1 hata';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'Satır $line: $reason';
  }

  @override
  String get importReasonBadDate => 'Tarih okunamadı';

  @override
  String get importReasonBadNumber => 'Sayı okunamadı';

  @override
  String get importReasonMissingField => 'Zorunlu bir alan eksik';

  @override
  String get importReasonUnknownMood => 'Tanınmayan ruh hâli etiketi';

  @override
  String get importReasonEmptyRow => 'Boş satır';

  @override
  String get importReasonTooFewColumns => 'Kolon sayısı yetersiz';

  @override
  String get importWarnMultiVehicle =>
      'Bu dosyada birden fazla araç var — yalnız ilk aracın kayıtları okundu.';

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
  String get importFormatGenericFinance => 'Genel CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'Hedef araç';

  @override
  String get importTargetVehicleMissing =>
      'Önce Varlıklar\'dan bir araç ekle — yakıt ve gider satırlarının bir hedefi olmalı.';

  @override
  String get importTargetVehicleMissingCta => 'Varlıklar\'a git';

  @override
  String get importTargetHabitsTitle => 'Alışkanlık eşlemesi';

  @override
  String get importSkipHabit => 'Atla';

  @override
  String get importIncludeDuplicates => 'Mükerrer olanları da ekle';

  @override
  String get importIncludeDuplicatesWarn =>
      'Mükerrer kayıtlar da yazılır — gün toplamları şişebilir.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply yazılacak · $duplicate mükerrer · $noTarget hedefsiz';
  }

  @override
  String get importDecisionApply => 'Uygula';

  @override
  String get importDecisionDuplicate => 'Mükerrer';

  @override
  String get importDecisionNoTarget => 'Hedefsiz';

  @override
  String get importApplyCta => 'İçe aktar';

  @override
  String get importResultTitle => 'İçe aktarma tamamlandı';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written',
      one: '$written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates',
      one: '$duplicates',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget',
      one: '$noTarget',
    );
    return '$_temp0 yazıldı · $_temp1 mükerrer atlandı · $_temp2 hedefsiz atlandı';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts yazıldı';
  }

  @override
  String get importKindFinanceExpense => 'harcama';

  @override
  String get importKindFinanceIncome => 'gelir';

  @override
  String get importKindMood => 'ruh hâli';

  @override
  String get importKindFuelRecord => 'yakıt kaydı';

  @override
  String get importKindCostRecord => 'gider kaydı';

  @override
  String get importKindHabitCheck => 'alışkanlık işareti';

  @override
  String get importDoneCta => 'Bitti';

  @override
  String get importRestartCta => 'Başka dosya aktar';

  @override
  String get settingsRowImportTitle => 'Veri içe aktar';

  @override
  String get settingsRowImportSub =>
      'Fuelio, Daylio, Loop ya da bir CSV dosyasından veri getir';

  @override
  String get yourDataNoLockIn =>
      'Verin senin: istediğin an dışa aktar, başka uygulamadan getir.';

  @override
  String get exportNoLockInIntro =>
      'Kilitlenme yok: burada dışa aktardığın her şey senindir.';

  @override
  String get importMoodMapTitle => 'Ruh hâli etiketlerini eşle';

  @override
  String get importMoodMapSub =>
      'Bu dosya varsayılan olarak tanımadığımız özel ruh hâli etiketleri kullanıyor. Her birini bir seviyeyle eşleştir ya da atla.';

  @override
  String get importMoodMapSkip => 'Atla';

  @override
  String get importMoodLevel1 => '1 Çok kötü';

  @override
  String get importMoodLevel2 => '2 Kötü';

  @override
  String get importMoodLevel3 => '3 Orta';

  @override
  String get importMoodLevel4 => '4 İyi';

  @override
  String get importMoodLevel5 => '5 Harika';

  @override
  String get importMoodMapContinue => 'Devam';

  @override
  String get importDecimalSep => 'Ondalık ayracı';

  @override
  String get importDecimalSepAuto => 'Otomatik';

  @override
  String get importDecimalSepDot => 'Nokta (1234.56)';

  @override
  String get importDecimalSepComma => 'Virgül (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'Belirsiz sayı — ondalık ayracı seç';

  @override
  String get importWarnMultiMood =>
      'Bazı günlerde birden fazla ruh hâli kaydı vardı — yalnız dosyada en son görünen tutuldu.';

  @override
  String get coursesTitle => 'Kurslar';

  @override
  String get coursesEmpty =>
      'Henüz kurs eklemedin. İlkini ekle — okul, bir online kurs ya da çalıştığın bir kitap.';

  @override
  String get coursesEmptyCta => 'Kurs ekle';

  @override
  String get booksAddCta => 'Kitap ekle';

  @override
  String get booksEditTitle => 'Kitabı düzenle';

  @override
  String get courseFormAddTitle => 'Kurs ekle';

  @override
  String get courseFormEditTitle => 'Kursu düzenle';

  @override
  String get courseFormFieldName => 'Ad';

  @override
  String get courseFormFieldPlatform => 'Platform (opsiyonel)';

  @override
  String get courseFormFieldStartDate => 'Başlangıç tarihi';

  @override
  String get courseFormFieldEndDate => 'Bitiş tarihi (opsiyonel)';

  @override
  String get courseFormFieldProgress => 'İlerleme (%)';

  @override
  String get courseFormFieldCertificateUrl => 'Sertifika linki (opsiyonel)';

  @override
  String get courseFormSave => 'Kaydet';

  @override
  String get courseFormValidationNameRequired => 'Ad zorunlu';

  @override
  String get courseFormValidationCertificateUrl =>
      'Geçerli bir link gir (http:// ya da https:// ile başlamalı)';

  @override
  String get courseFormValidationEndDate =>
      'Bitiş tarihi başlangıçtan önce olamaz';

  @override
  String get courseTypeSchool => 'Okul';

  @override
  String get courseTypeOnline => 'Online';

  @override
  String get courseTypeSelfStudy => 'Kendi çalışmam';

  @override
  String get courseTypeBook => 'Kitap';

  @override
  String coursesProgressPct(int pct) {
    return '%$pct';
  }

  @override
  String get coursesCertificateOpen => 'Sertifikayı aç';

  @override
  String get coursesDeleteConfirmTitle => 'Kurs silinsin mi?';

  @override
  String get coursesDeleteAlso =>
      'Bu, çalışma kayıtlarını ve haftalık hedefi de siler.';

  @override
  String get coursesDeleteConfirmBody => 'Bu işlem geri alınamaz.';

  @override
  String get coursesDeleteConfirmConfirm => 'Sil';

  @override
  String get coursesDeleteConfirmCancel => 'Vazgeç';

  @override
  String get daySummaryPrefix => 'Bugün:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ders',
      one: '1 ders',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      one: '1 rutin',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman',
      one: '1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'Aboneliğini doğrulayamadık';

  @override
  String get entitlementRepairBody =>
      'Abonelik bu hesap için doğrulanamadı. Satın almayı yaptığın LifeOS hesabıyla giriş yapıp yeniden dene. Sorun sürerse destekle iletişime geç.';

  @override
  String get entitlementRepairAction => 'Doğrulamayı yeniden dene';

  @override
  String get entitlementRepairBusy => 'Doğrulanıyor…';

  @override
  String get providerKeysTitle => 'Sağlayıcı anahtarları';

  @override
  String get providerKeysSubtitle =>
      'Cihazda güvenle saklanan sağlayıcı erişimini yönet';

  @override
  String get providerStateNotConfigured => 'Yapılandırılmadı';

  @override
  String get providerStateStoredUnverified => 'Doğrulanmadan saklandı';

  @override
  String get providerStateActiveVerified => 'Etkin ve doğrulandı';

  @override
  String get providerStateAccessDisabled => 'Erişim devre dışı';

  @override
  String get providerStateStorageUnavailable => 'Güvenli depo kullanılamıyor';

  @override
  String get providerKeyFieldLabel => 'Sağlayıcı anahtarı';

  @override
  String get providerSaveUnverified => 'Doğrulamadan kaydet';

  @override
  String get providerVerify => 'Doğrula';

  @override
  String get providerRemoveKey => 'Anahtarı kaldır';

  @override
  String get providerKeyRemoved => 'Anahtar kaldırıldı';

  @override
  String get providerKeyRemovalIncomplete =>
      'Sağlayıcı erişimi kapatıldı; güvenli kaldırma tamamlanmadı';

  @override
  String get v6AppearanceTitle => 'Görünüm';

  @override
  String get v6ReduceGlass => 'Camı azalt';

  @override
  String get v6ReduceGlassHelp =>
      'Daha rahat okumak için opak yüzeyler kullan.';

  @override
  String get v6ReduceMotion => 'Hareketi azalt';

  @override
  String get v6AppearanceSaveFailed => 'Tercih kaydedilemedi. Tekrar dene.';

  @override
  String get v6DailyFlow => 'Günün akışı';

  @override
  String get v6Mood => 'Ruh hâli';

  @override
  String v6OpenArea(String area) {
    return '$area araçları';
  }

  @override
  String v6AddRecord(String area) {
    return '$area kaydı ekle';
  }

  @override
  String get v6RecordsUnavailable => 'Kayıtlar yüklenemedi';

  @override
  String get v6TodayRecords => 'Bugünün kayıtları';

  @override
  String get v6Pending => 'Vadesi gelenler';

  @override
  String get v6JournalFocus => 'Not ekle';

  @override
  String get v6Tasks => 'Görevler';

  @override
  String get v6Inventory => 'Envanter';

  @override
  String get v6Study => 'Çalışma';

  @override
  String get v6NoRecords => 'Henüz kayıt yok';

  @override
  String get nightBootPreparing => 'Alanların hazırlanıyor…';

  @override
  String get nightBootMigrating => 'Yerel veriler güncelleniyor…';

  @override
  String get nightBootMigrationHint => 'Bu işlem birkaç saniye sürebilir.';

  @override
  String get nightBootSecurity => 'Güvenli depolama hazırlanıyor…';

  @override
  String get nightBootKeepOpen => 'Lütfen LifeOS’u açık bırak.';

  @override
  String get todayCaptureUncertain =>
      'Bazı kayıtlar kaydedilmiş olabilir. Düzeltilmiş bir giriş yapmadan önce kayıtlarını kontrol et. Bu taslak tekrar gönderilmeyecek.';

  @override
  String get todayCaptureBeforeWriteError =>
      'Onay açılamadı. Hiçbir şey kaydedilmedi; taslağın yeniden denemeye hazır.';

  @override
  String get brainZReportPreviewTitle => 'Kaydetmeden önce kontrol et';

  @override
  String get brainZReportPreviewBody =>
      'Henüz kayıt yapılmadı. Miktarları kontrol edip kaydedilecek yeni ölçümleri seç. Mevcut ölçümler ve Bugün kayıtları değişmez.';

  @override
  String get brainZReportAlreadyRecorded =>
      'Bu gün için bir ölçüm zaten kayıtlı. Korunacak ve yeniden eklenmeyecek.';

  @override
  String get brainZReportRejected =>
      'Bazı ölçümlerin birimi desteklenmiyor veya verileri çelişiyor; önizlemeye alınmadı. Asıl kaydı kontrol et.';

  @override
  String get brainZReportConfirmSelected => 'Seçili ölçümleri kaydet';

  @override
  String get brainZReportDiscardPreview => 'Önizlemeyi iptal et';

  @override
  String get brainZReportUndoSaved => 'Bu kaydı geri al';

  @override
  String get brainZReportUndoScope =>
      'Bu ekran açıkken ve kayıtlar değişmediyse bu kaydı geri alabilirsin.';

  @override
  String get brainZReportReviewFailed =>
      'Kaydetme veya geri alma tamamlanamadı. Mevcut veriler korundu. Yeniden önizle; kayıtlar değiştiyse asıl kaydı kontrol et.';

  @override
  String get brainZReportSaveUndone =>
      'Bu kayıt geri alındı. Önceki kayıtların değişmedi.';

  @override
  String get aiGatewayTitle => 'ÇEVRİMİÇİ AI';

  @override
  String get aiGatewayDescription =>
      'Çevrimiçi AI her metin için ayrı onay kullanır. AI sağlayıcısına yalnız onayladığın metin gönderilir; AI kullanmazsan hiçbir şey paylaşılmaz. Günlük limitler ve kullanılabilirlik sunucuda belirlenir. Manuel kayıt AI olmadan çalışır.';

  @override
  String get aiGatewayStatusAvailable => 'Çevrimiçi AI kullanılabilir.';

  @override
  String get aiGatewayStatusUnavailable =>
      'Çevrimiçi AI şu anda kullanılamıyor.';

  @override
  String get aiGatewayUnavailable =>
      'AI kullanılamıyor veya oturumunun kontrol edilmesi gerekiyor. Metnin korundu. Manuel giriş yapabilirsin.';

  @override
  String get aiGatewayPaused =>
      'AI bizim tarafta bir süreliğine duraklatıldı. Metnin korundu ve hiçbir şey sayılmadı. Manuel giriş yapabilirsin.';

  @override
  String get aiGatewayLimit =>
      'AI kullanım sınırına ulaşıldı. Metnin korundu. Manuel giriş yapabilirsin.';

  @override
  String get aiShareTitle => 'Bu metin AI ile paylaşılsın mı?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'Bu metin, inceleyebileceğin kayıtlara dönüştürülmek ya da sorduğun soruyu yanıtlamak için LifeOS sunucusu üzerinden $provider hizmetine (model: $model) gönderilecek. Metin, yazdığın sağlık veya başka hassas kişisel bilgiler içerebilir; Amerika Birleşik Devletleri\'ne aktarılır ve orada işlenir. Başka kayıt, ses veya fotoğraf eklenmez. LifeOS metni ve AI yanıtını sunucusunda saklamaz; Anthropic bunları kendi ticari şartlarına göre saklar. Anthropic\'in ticari şartlarına göre bunlar model eğitiminde kullanılmaz. Gönderildikten sonra metin geri alınamaz. Günlük sınır: $limit AI isteği. Aşağıdaki metni kontrol et.';
  }

  @override
  String get aiShareSend => 'Onaylıyorum, gönder';

  @override
  String get aiShareConsentLabel =>
      'Bu metnin, içerebileceği sağlık bilgileri dahil, bu istek için ABD\'de Anthropic tarafından işlenmesine açıkça rıza veriyorum.';

  @override
  String get aiSharePrivacyLink => 'Gizlilik politikası';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (ABD)';

  @override
  String get aiAnswerQuestionOnly =>
      'Yalnız sorduğun soruya dayanır. Kayıtlı geçmişin paylaşılmadı.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'Bu cevaptaki tutarlar kayıtlarından gelmiyor; doğru olmayabilir. Kendi kayıtların için “Kayıtlarımdan sor”u kullan.';

  @override
  String get aiGatewayReviewRequired =>
      'Önceki AI işleminin sonucu bilinmiyor. Metnin korundu. Yaklaşık on dakika sonra yeni bir AI isteği gönderebilirsin. Manuel kayıt ekleyebilirsin.';

  @override
  String get aiGatewayNotRetryable =>
      'Bu metnin önceki işlem sonucu bilinmediği için şimdilik yeniden gönderilemez. Metnin korundu. Yaklaşık on dakika sonra yeniden dene veya manuel kayıt ekle.';

  @override
  String get aiGatewayModelRefused =>
      'AI bu isteği yanıtlamadı. Metnin korundu. Manuel giriş yapabilirsin.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'AI\'ın yanıtı kullanılamadı. Metnin korundu. Daha sonra yeniden deneyebilir veya manuel giriş yapabilirsin.';

  @override
  String get supportSummaryTitle => 'Destek özeti';

  @override
  String get supportSummaryDescription =>
      'Kopyalamadan önce özeti incele. Yalnız uygulama ve derleme sürümü, işletim sistemi, UTC üretim zamanı, veri şeması sürümü ve kaydedilmiş eşitleme durum kodları bulunur. Eksik değerler bilinmiyor olarak kalır. Günlükler ve kişisel içerik eklenmez. Hiçbir şey otomatik gönderilmez.';

  @override
  String get supportSummaryGenerate => 'Özet oluştur';

  @override
  String get supportSummaryRefresh => 'Özeti yenile';

  @override
  String get supportSummaryCopy => 'Özeti kopyala';

  @override
  String get supportSummaryCopied => 'Özet kopyalandı';

  @override
  String get supportSummaryCopyFailed => 'Özet kopyalanamadı. Tekrar dene.';

  @override
  String get supportSummaryGenerateFailed =>
      'Özet oluşturulamadı. Tekrar dene.';

  @override
  String get legalPrivacyS4P2 =>
      'Sesli günlük ve Z-Report, sistemin konuşma tanıma hizmetini kullanabilir. Cihazına, işletim sistemine ve ayarlarına göre ses, konuşma hizmeti sağlayıcısı tarafından ağ üzerinden işlenebilir. Kullanılabilirlik ve işlemenin tamamen cihazında yapılması garanti değildir. Bunun yerine elle yazmayı seçebilirsin.';

  @override
  String get healthPss10CollectionPaused =>
      'Kullanım izinleri ve dil uyarlamaları incelenirken yeni PSS-10 anketleri geçici olarak kullanılamıyor. Mevcut kayıtlar değişmedi. Diğer stres takibi özelliklerini kullanmaya devam edebilirsin.';

  @override
  String get financeManualPendingNotice =>
      'Önceki bir kayıt tamamlanmamış olabilir. Bu kayda devam et veya ayrı bir kayıt başlatmak için “Finans · Yeni işlem” seçeneğini seç.';

  @override
  String get financeManualResumeButton => 'Kayda devam et';

  @override
  String get settingsReauthTitle => 'Güvenliğin için yeniden giriş yap';

  @override
  String get settingsReauthBody =>
      'Hesabını silmek için en son girişin son 10 dakika içinde yapılmış olmalı. Bu hesapla yeniden giriş yap. Hesabın silinmedi.';

  @override
  String get settingsReauthButton => 'Yeniden giriş yap';

  @override
  String get settingsReauthButtonSemantics =>
      'Hesabını silmeye devam etmek için yeniden giriş yap';

  @override
  String get settingsReauthCancelled =>
      'Giriş tamamlanmadı. Hesabın silinmedi.';

  @override
  String get settingsReauthOtherAccount =>
      'Başka bir hesapla giriş yaptın, bu yüzden silme sürmedi. Hiçbir hesap silinmedi.';

  @override
  String get settingsReauthStillRequired =>
      'Girişinin yakın zamanda yapıldığı doğrulanamadı. Hesabın silinmedi. Lütfen yeniden dene.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'Hesaba özel güvenli silme şu anda doğrulanamıyor. Hesap da yerel kayıtlar da silinmedi.';

  @override
  String get todayStressComputationHeader =>
      'STRES ENDEKSİ — NASIL HESAPLANIYOR\n\nPuan = Σ (ağırlık × normalize değer) × 100';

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
    return '▸ $name$suffix\n   Ham değer: $raw\n   $formula\n   Normalize: $normalized\n   Ağırlık: $weight\n   Katkı: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'Toplam = $total\nPuan = $score/100 ($level)\n\nKaynaklar\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 Sağlık: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value g protein';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value ml su';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value sa uyku';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value dk kardiyo';
  }

  @override
  String get aiSummaryWorkoutDone => 'antrenman ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'Yatırım';

  @override
  String get aiSummaryTxWithdraw => 'Para çekme';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 Çalışma: $minutes dk';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 Hizalama: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ Anlaşılamadı: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'ort.: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'Yaş';

  @override
  String get healthCardioFactorSystolic => 'Sistolik kan basıncı';

  @override
  String get healthCardioFactorTotalCholesterol => 'Toplam kolesterol';

  @override
  String get healthCardioFactorMaleSex => 'Erkek cinsiyet';

  @override
  String get healthCardioFactorSmoking => 'Aktif sigara kullanımı';

  @override
  String get receiptScanAction => 'Fiş tara';

  @override
  String get receiptScanRationaleTitle => 'Fişi tara';

  @override
  String get receiptScanRationaleBody =>
      'Kamera yalnız bu tarama için açılır. Fiş cihazında okunur; görüntü saklanmaz ve hiçbir yere gönderilmez. Bulunan tutar, tarih ve satıcı onayına sunulur.';

  @override
  String get receiptScanContinue => 'Devam';

  @override
  String get receiptScanCancel => 'Vazgeç';

  @override
  String get receiptScanUnavailable =>
      'Fiş tarama şu an kullanılamıyor. Tutarı yazarak ekleyebilirsin.';

  @override
  String get receiptScanNoTotal =>
      'Bu fişte toplam bulunamadı. Fişin tamamı görünecek şekilde yeniden dene ya da tutarı yaz.';

  @override
  String get receiptScanFallbackLabel => 'Fiş';

  @override
  String receiptScanSheetDated(String date) {
    return 'Fiş tarihi: $date. Görüntü cihazında okundu ve saklanmadı.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'Fişte net bir tarih yok; kayıt $date gününe yazılacak. Görüntü cihazında okundu ve saklanmadı.';
  }

  @override
  String get mcpSettingsTitle => 'AI istemcini bağla';

  @override
  String get mcpSettingsSub => 'Kendi AI uygulaman için salt okunur erişim';

  @override
  String get mcpIntro =>
      'Seçtiğin kategorilerin özetini kendi AI uygulamana (Claude, ChatGPT vb.) salt okunur aç.';

  @override
  String get mcpConsent =>
      'Bu bağlantıyla seçtiğin kategorilerin özeti şifreli olarak sunucuda durur. AI istemcin sorduğunda sunucu özeti yalnız o an açar ve saklamaz. Token\'ı olan herkes bu özeti okuyabilir; paylaşma.';

  @override
  String get mcpLabelField => 'Bağlantı adı';

  @override
  String get mcpCategoriesLabel => 'Kategoriler';

  @override
  String get mcpCategoryOffHint => 'Mentör hafızasında kapalı';

  @override
  String get mcpDurationLabel => 'Süre';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 gün';
  }

  @override
  String get mcpCreate => 'Bağlantı oluştur';

  @override
  String get mcpNoCategory => 'En az bir kategori seç.';

  @override
  String get mcpTokenOnceTitle => 'Token\'ını şimdi kopyala';

  @override
  String get mcpTokenOnceBody =>
      'Bu token bir daha gösterilmez. Sahip olan herkes özeti okuyabilir; paylaşma.';

  @override
  String get mcpCopy => 'Kopyala';

  @override
  String get mcpCopied => 'Kopyalandı';

  @override
  String get mcpDone => 'Tamam';

  @override
  String get mcpConnections => 'Bağlantıların';

  @override
  String mcpExpires(String date) {
    return 'Bitiş: $date';
  }

  @override
  String get mcpRevoked => 'İptal edildi';

  @override
  String get mcpRevokeWaiting =>
      'Bu telefonda bitti. Sunucuya ulaşılır ulaşılmaz ona da bildirilecek.';

  @override
  String get mcpRevoke => 'İptal et';

  @override
  String get mcpAccessLog => 'Erişim günlüğü';

  @override
  String get mcpAccessLogEmpty => 'Henüz erişim yok.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 öğe';
  }

  @override
  String get mcpUnavailable => 'Bağlantı sunucusu henüz hazır değil.';

  @override
  String get mcpApproveTitle => 'Erişim isteği';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client senin kayıtlarının bir özetini okumak istiyor. Yanıt $host adresine gider.';
  }

  @override
  String get mcpPeriodLabel => 'Son';

  @override
  String get mcpApproveSample => 'Alacağı verinin örneği';

  @override
  String get mcpApproveSampleEmpty =>
      'Bu dönemde bu alanlarda paylaşılacak bir şey yok.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'Gün gün gidecek olanlar: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'Bu dönemde aralarında bulunan örüntüler de gider.';

  @override
  String get mcpApproveSampleFailed =>
      'Özet hazırlanamadı, bu yüzden şu an hiçbir şey paylaşılamaz.';

  @override
  String mcpApproveEnds(String client) {
    return 'Erişim, $client onu aldıktan 15 dakika sonra, sen iptal edersen hemen biter.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client sağlık alanını istedi. Sağlık kayıtları dış uygulamalarla paylaşılmaz.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Apple Health ya da Health Connect\'ten gelen veri hiçbir zaman paylaşılmaz.';

  @override
  String get mcpApproveIrreversible =>
      'Uygulamanın daha önce okuduğu geri alınamaz.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client şu ülkede: $country. İzin verdiklerin uygulamadan çıkıp oraya gider.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client aldığı veriye LifeOS\'un değil, kendi koşullarını uygular.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'Kendi koşullarına göre $client bu veriyle yapay zekâ modeli eğitmez.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'Kendi koşullarına göre $client bu veriyle yapay zekâ modeli eğitebilir.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'Kendi koşullarına göre, bu veriyle yapay zekâ modeli eğitilip eğitilmeyeceğini $client ayarlarından sen seçersin.';
  }

  @override
  String get mcpApproveTermsLink => 'Koşullarını oku';

  @override
  String get mcpApproveAllow => 'İzin ver';

  @override
  String get mcpApproveDeny => 'Reddet';

  @override
  String mcpApproveDone(String client) {
    return 'Erişim verildi. $client uygulamasına dönebilirsin.';
  }

  @override
  String get mcpApproveRefused =>
      'Bu istek yanıtlanamaz: gönderen uygulama tanınmıyor ya da bağlantı eksik.';

  @override
  String get mcpApproveConsent =>
      'Önce gizlilik ayarlarında dış uygulamalara erişime izin ver.';

  @override
  String get mcpServerAddress => 'Yapay zekâ uygulaman için adres';

  @override
  String get mcpServerAddressHint =>
      'Bu adresi yapay zekâ uygulamana ekle. Uygulama her seferinde onayını burada ister.';

  @override
  String get aiReportEmailAction => 'E-postayla destek ekibine gönder';

  @override
  String get aiReportIncludeAnswer => 'Yanıt metnini ekle';

  @override
  String get aiReportEmailSubject => 'LifeOS AI yanıtı bildirimi';

  @override
  String aiReportNoMail(String email) {
    return 'Posta uygulaması bulunamadı. $email adresine yaz.';
  }

  @override
  String get crisisTitle => 'Yalnız değilsin';

  @override
  String get crisisBody =>
      'Bunu yazdığın için teşekkürler. LifeOS acil durumlarda yardım edemez ve bu metin AI\'ya gönderilmedi. Şu anda tehlikedeysen bulunduğun yerin acil numarasını ara (Türkiye\'de 112). Aşağıdan ülkendeki ücretsiz ve gizli bir destek hattını bulabilirsin.';

  @override
  String get crisisFindHelpline => 'Destek hattı bul';

  @override
  String get crisisClose => 'Kapat';

  @override
  String get settingsRowCoachingTitle => 'Koçluk';

  @override
  String get settingsRowCoachingSub => 'Koçluk tonunu seç';

  @override
  String get settingsRowMemoryTitle => 'Hafıza';

  @override
  String get settingsRowMemorySub =>
      'Onayladığın kayıtlardan LifeOS\'un hatırladıkları';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOS\'un hatırladıkları.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'Kayıtlarında $a ile $b arasında henüz tutarlı bir bağ yok.';
  }

  @override
  String get aiShareTemporaryNote =>
      'Geçici sohbet: LifeOS sunucusu bu metni de onun parmak izini de tutmaz. Günlük yapay zekâ sınırın için bu isteğin yalnız hesabını, kimliğini, oturumunu, zamanını, türünü, planını, fiyat listesini, token cinsinden uzunluğunu, maliyetini ve bitip bitmediğini tutar.';

  @override
  String dataGoesTo(String places) {
    return 'Nereye gider: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'bu telefon';

  @override
  String get dataPlaceLifeosServer => 'LifeOS sunucusu (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, çevrimiçi yapay zekâ sağlayıcısı';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'LifeOS sunucusu üzerinden çevrimiçi yapay zekâya, yalnız her seferinde onayladığın bir metinde';

  @override
  String get dataPlaceCrashService => 'Sentry, çökme raporu hizmeti';

  @override
  String get dataPlaceExternalTool => 'bağladığın dış yapay zekâ aracı';

  @override
  String get aiMadeTag => 'Yapay zekâ yaptı';

  @override
  String get dataPlaceSpeechService =>
      'telefonun konuşma tanıma hizmeti, sesini çevrimiçi işleyebilir';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'her gönderimden önce adı söylenen çevrimiçi yapay zekâ sağlayıcısı';

  @override
  String get mcpConsentNeeded =>
      'Dış yapay zekâ erişimi kapalı, hiçbir şey gönderilmedi. Önce İzinler\'den aç.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bu sohbetin son $count mesajı (soruların ve AI yanıtları) da bağlam olarak gönderilir. LifeOS bunları sunucusunda saklamaz.',
      one:
          'Bu sohbetin son mesajı (sorun veya AI yanıtı) da bağlam olarak gönderilir. LifeOS bunu sunucusunda saklamaz.',
    );
    return '$_temp0';
  }

  @override
  String get aiAnswerConversationOnly =>
      'Yalnız bu sohbete dayanır. Kayıtlı verilerin paylaşılmadı.';

  @override
  String get brainChatNew => 'Yeni sohbet';

  @override
  String get brainChatDeviceOnly =>
      'Bu sohbet yalnız bu cihazın belleğinde durur; kaydedilmez, eşitlenmez.';

  @override
  String get xferFeatureName => 'Telefon değiştiriyorum';

  @override
  String get xferNewPhoneEntry => 'Eski telefonumdan yedeğim var';

  @override
  String get xferSettingsSub =>
      'Verilerini şifreli bir dosyayla yeni telefona taşı';

  @override
  String get xferExportIntro =>
      'Verilerinle şifreli bir dosya ve bir kod oluşturulur. Dosyayı yeni telefonuna al, orada kodu gir. Dosyayı sen paylaşmadıkça hiçbir şey bu telefondan çıkmaz.';

  @override
  String get xferExportCreate => 'Taşıma dosyası oluştur';

  @override
  String get xferExportWorking => 'Dosyan hazırlanıyor…';

  @override
  String get xferExportCodeTitle => 'Taşıma kodun';

  @override
  String get xferExportCodeNote =>
      'Bu kodu bir yere yaz ya da güvenli bir yerde sakla. Dosya kodsuz açılamaz ve uygulama kodu saklamaz. Kodu dosyayla birlikte gönderme.';

  @override
  String get xferExportShare => 'Dosyayı paylaş';

  @override
  String xferExportErrKeys(String contact) {
    return 'Bu telefondaki güvenlik anahtarı okunamadı, bu yüzden hiçbir şey paketlenmedi. Hiçbir şey değişmedi. Yeniden dene; sürerse $contact adresine yaz.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'Verilerin paketlemek için açılamadı. Hiçbir şey değişmedi. Yeniden dene; sürerse $contact adresine yaz.';
  }

  @override
  String get xferExportErrConsistency =>
      'Verilerinin tutarlı bir kopyası şu an alınamadı. Hiçbir şey değişmedi. Diğer uygulamaları kapatıp yeniden dene.';

  @override
  String get xferExportErrVerify =>
      'Kopya doğrulanamadı, bu yüzden dosya oluşturulmadı. Hiçbir şey değişmedi. Yeniden dene.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'Bu telefonda bu sürümün güvenle paketleyemediği bir veri dosyası var; bu yüzden taşıma dosyası oluşturulmadı: eksik veri içeren bir dosya, hiç dosya olmamasından daha kötüdür. Bu telefondaki verilerin olduğu gibi duruyor. Taşıman için $contact adresine yaz, sana yardım edelim.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'Taşıma dosyası oluşturulamadı. Hiçbir şey değişmedi. Yeniden dene; sürerse $contact adresine yaz.';
  }

  @override
  String get xferContactSupport => 'Destekle iletişime geç';

  @override
  String get xferRestoreIntro =>
      'Eski telefonunda oluşturduğun taşıma dosyasını seç ve kodunu gir. Bu yalnızca henüz LifeOS verisi olmayan bir telefonda çalışır.';

  @override
  String get xferRestorePickFile => 'Taşıma dosyasını seç';

  @override
  String xferRestoreFileChosen(String name) {
    return 'Dosya: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'Taşıma kodu';

  @override
  String get xferRestoreStart => 'Verilerimi bu telefona taşı';

  @override
  String get xferRestoreWorking => 'Dosya denetleniyor ve verilerin taşınıyor…';

  @override
  String get xferRestoreErrCodeFormat =>
      'Bu bir taşıma koduna benzemiyor. Kontrol edip yeniden dene.';

  @override
  String get xferRestoreErrWrong =>
      'Kod yanlış ya da dosya bozuk. Bu telefonda hiçbir şey değişmedi. Kodu ve dosyayı kontrol et.';

  @override
  String get xferRestoreErrNotPackage =>
      'Bu bir LifeOS taşıma dosyası değil. Hiçbir şey değişmedi.';

  @override
  String get xferRestoreErrNewer =>
      'Bu dosya LifeOS\'un daha yeni bir sürümüyle oluşturulmuş. Bu telefondaki uygulamayı güncelleyip yeniden dene. Hiçbir şey değişmedi.';

  @override
  String get xferRestoreErrDamaged =>
      'Dosya eksik ya da bozuk. Eski telefondan yeniden kopyala. Hiçbir şey değişmedi.';

  @override
  String get xferRestoreErrHasData =>
      'Bu telefonda zaten LifeOS verisi var, bu yüzden hiçbir şey değiştirilmedi. Taşıma yalnızca verisi olmayan bir telefona yapılır.';

  @override
  String get xferRestoreErrStorage =>
      'Telefonun güvenli deposu şu an okunamadı. Hiçbir şey değişmedi. Biraz sonra yeniden dene.';

  @override
  String get xferRestoreErrPlacement =>
      'Verilerinin taşınması yarıda kesildi. Dosyaların güvende. LifeOS\'u tamamen kapatıp yeniden aç; kaldığı yerden sürecek.';

  @override
  String get xferRestoreErrPending =>
      'Yarım kalmış bir taşıma var. Sürdürmek için LifeOS\'u tamamen kapatıp yeniden aç.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'Verilerin taşınamadı. Hiçbir şey silinmedi. Yeniden dene; sürerse $contact adresine yaz.';
  }

  @override
  String get xferRestoreDoneTitle => 'Verilerin bu telefonda';

  @override
  String get xferRestoreDoneBody =>
      'Devam etmek için LifeOS\'u tamamen kapatıp yeniden aç.';

  @override
  String get xferRestoreAsideNote =>
      'Bu telefonda okunamayan dosyalar silinmedi, ayrı bir yere alındı.';

  @override
  String get xferResumeFailedTitle => 'Taşıma yarıda kaldı';

  @override
  String get xferResumeFailedBody =>
      'LifeOS verilerinin taşınmasını bitiremedi. Hiçbir şey silinmedi. Yeniden deneyebilir ya da bu taşımayı bırakıp uygulamayı normal açabilirsin.';

  @override
  String get xferResumeAbandon => 'Bu taşımayı bırak';

  @override
  String get xferLegacyTitle => 'Eski şifresiz yedekler';

  @override
  String xferLegacyBody(int count) {
    return 'Önceki sürümlerden kalan yedek dosyaları: $count. Bu telefonda şifresiz duruyor ve kayıtları düz metin olarak içeriyor.';
  }

  @override
  String get todayPriorityTitle => 'Önce bunlar';

  @override
  String get todayPriorityWhyNow => 'Neden şimdi';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return '$kind: $_temp0 gecikti';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: bugün';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: yarın';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return '$kind: $_temp0 sonra';
  }

  @override
  String get todayPriorityWarrantyToday => 'Garanti bugün bitiyor';

  @override
  String get todayPriorityWarrantyTomorrow => 'Garanti yarın bitiyor';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return 'Garanti $_temp0 sonra bitiyor';
  }

  @override
  String get todayPrioritySheetRaw => 'Yazdığın';

  @override
  String get todayPrioritySheetType => 'Tür';

  @override
  String get todayPrioritySheetDate => 'Tarih';

  @override
  String get todayPrioritySheetSource => 'Kaynak';

  @override
  String get todayPrioritySheetConfirmed => 'Onay zamanı';

  @override
  String get todayPrioritySourceUserManual => 'Sen yazdın';

  @override
  String get todayPrioritySourceImportCsv => 'CSV içe aktarma';

  @override
  String get todayPrioritySourceHealthkit => 'Sağlık verisi';

  @override
  String get todayPrioritySourceCalendar => 'Takvim';

  @override
  String get todayPrioritySourcePhotoOcr => 'Fotoğraf tarama';

  @override
  String get todayPrioritySourceParsedAi => 'Yazından okundu';

  @override
  String xferLegacyHint(String feature) {
    return 'Bir kopya saklamak ister misin? Önce “$feature” ile şifreli bir dosya oluştur.';
  }

  @override
  String get xferLegacyDelete => 'Sil';

  @override
  String get xferLegacyKeep => 'Şimdilik kalsın';

  @override
  String get xferLegacyConfirmTitle => 'Eski yedek dosyaları silinsin mi?';

  @override
  String get xferLegacyConfirmBody =>
      'Bu telefondan silinecek ve geri getirilemez.';

  @override
  String get xferLegacyDeleted => 'Eski yedek dosyaları silindi.';

  @override
  String get xferLegacyShared =>
      'Bu dosyalarda, uygulamayı bu telefonda kullanan başka kişilerin kayıtları da olabilir.';

  @override
  String get xferLegacyOnlyCopy =>
      'Bu dosyalardan birinde uygulamada bulunmayan kayıtlar olabilir. Silersen o kayıtlar bir daha geri gelmez.';

  @override
  String get xferLegacyReview => 'Göz at';

  @override
  String get xferLegacyDeleteFailed =>
      'Eski yedek dosyaları silinemedi. Lütfen yeniden dene.';

  @override
  String get xferDeviceBackupNotice =>
      'Telefonunun kendi yedeği (iCloud ya da Google) LifeOS verilerini içermez. Telefon değiştirmeden önce buradan taşıma dosyası oluştur. Şükran günlüğü satırları bu dosyada henüz yok.';

  @override
  String xferBackupNotice(String feature) {
    return 'Artık yeni düz metin yedek oluşturulmuyor. Verilerini yedeklemek ya da taşımak için Ayarlar\'daki “$feature” bölümünü kullan.';
  }

  @override
  String get memoryAskEntry => 'Kayıtlarımdan sor';

  @override
  String get memoryAskHint => 'ör. Geçen ay hangi faturalarım vardı?';

  @override
  String get memoryAskSend => 'Sor';

  @override
  String get memoryNotUnderstood => 'Bunu anlayamadım. Şunları sorabilirsin:';

  @override
  String get memoryExampleBill => 'Geçen ay hangi faturalarım vardı?';

  @override
  String get memoryExampleWarranty => 'Garantisi yaklaşan cihazım var mı?';

  @override
  String get memoryExampleAppointment => 'Bu hafta randevum var mı?';

  @override
  String get memoryUnreadable =>
      'Kayıtlarını şu an okuyamadım, bu yüzden cevap veremiyorum. Sonra tekrar dene.';

  @override
  String get memoryUnsupported =>
      'Buna henüz kayıtlarından cevap veremiyorum. Harcama, gelir, toplamlar ve sağlık kayıtları dahil değil.';

  @override
  String get memoryTopicBill => 'fatura';

  @override
  String get memoryTopicAppointment => 'randevu';

  @override
  String get memoryTopicWarranty => 'garanti';

  @override
  String get memoryPeriodAll => 'Tüm tarihler';

  @override
  String get memoryPeriodToday => 'Bugün';

  @override
  String get memoryPeriodTomorrow => 'Yarın';

  @override
  String get memoryPeriodThisWeek => 'Bu hafta';

  @override
  String get memoryPeriodLastWeek => 'Geçen hafta';

  @override
  String get memoryPeriodThisMonth => 'Bu ay';

  @override
  String get memoryPeriodLastMonth => 'Geçen ay';

  @override
  String get memoryPeriodUpcoming =>
      'Yaklaşan (bugünden 30 gün sonrasına kadar, bugün dahil)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return 'Önümüzdeki $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return 'Son $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'Dönem: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n $topic kaydı',
      one: '1 $topic kaydı',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'Evet';

  @override
  String memoryNoneInRange(String topic) {
    return 'Bu dönemde onayladığın $topic kaydı yok.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'Henüz onayladığın bir $topic kaydı yok, bu yüzden bilmiyorum.';
  }

  @override
  String get memoryLimitsTitle => 'Sınırlar';

  @override
  String get memoryLimitOnlyConfirmed => 'Yalnız onayladığın kayıtlar sayılır.';

  @override
  String get memoryLimitBillNoPayment =>
      'Faturalarda ödeme durumu tutulmaz; hangilerinin ödendiğini söyleyemem.';

  @override
  String get memoryLimitWarrantyEnd =>
      'Garantide kayıtlı tarih, bitiş tarihi sayılır.';

  @override
  String get memorySourcesTitle => 'Kaynak kayıtlar';

  @override
  String get memoryItemAmount => 'Tutar';

  @override
  String get settingsStreakShowTitle => 'Serileri göster';

  @override
  String get settingsStreakShowSub =>
      'Varsayılan olarak kapalı. Tek kaçırılan gün seriyi bozmaz.';

  @override
  String get settingsStreakPauseTitle => 'Serileri duraklat';

  @override
  String get settingsStreakPauseSub =>
      'Duraklatılan günler seriyi ne bozar ne de sayılır. Sürdürmek için kapat.';

  @override
  String get todayFocusTitle => 'Bugün odak alanları';

  @override
  String get todayFocusSub => 'Bugün\'de neyin önce geleceğini seç';

  @override
  String get todayFocusIntro =>
      'Bugün\'de önce görmek istediklerini seç. Boş bırakırsan Bugün genel sıralamayı kullanır.';

  @override
  String get todayFocusAreaBills => 'Faturalar';

  @override
  String get todayFocusAreaAppointments => 'Randevular';

  @override
  String get todayFocusAreaWarranties => 'Garantiler';

  @override
  String get todayFocusGeneralHint =>
      'Seçim yok: Bugün genel sıralamayı kullanır.';

  @override
  String get todayFocusSave => 'Kaydet';

  @override
  String get todayFocusSaved => 'Odak alanları kaydedildi';

  @override
  String get todayFocusOnbTitle => 'Bugün neyi öne çıkarsın? (isteğe bağlı)';

  @override
  String get nehirSensitiveShow => 'Hassas kayıtları göster';

  @override
  String get nehirSensitiveShowSub =>
      'Sağlık, para ve kişisel kayıtlar bu gün akışında. Sen açmadıkça kapalı.';

  @override
  String get nehirSensitiveJournalHidden =>
      'Hassas kayıtlar kapalıyken geçmiş günlük yazıları gizli kalır.';

  @override
  String get nehirAxisPast => 'Geçmiş';

  @override
  String get nehirAxisNow => 'Şimdi';

  @override
  String get nehirAxisFuture => 'Gelecek';

  @override
  String get nehirAxisDayEnd => 'Gün sonu';

  @override
  String get nehirAxisTimed => 'Saatli';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Yarın · $_temp0 satır';
  }

  @override
  String get nehirTomorrowNone => 'Yarın · plan yok';

  @override
  String get nehirEmptyPlan => 'Bugün için plan yok.';

  @override
  String get nehirSaySomething => 'Şunu söyleyebilirsin:';

  @override
  String get nehirExample1 => 'Yarın doktor randevum var';

  @override
  String get nehirExample2 => 'Önümüzdeki 14 günde faturalarım?';

  @override
  String get nehirExample3 => 'Garantisi yaklaşan cihazım var mı?';

  @override
  String get nehirMood => 'Ruh hâli';

  @override
  String get nehirJournalHint => 'Günlük… bugün aklından neler geçiyor?';

  @override
  String get nehirJournalSave => 'Kaydet';

  @override
  String get nehirJournalSaved => 'Günlük kaydedildi';

  @override
  String get nehirJournalReadOnly =>
      'Günlük yalnız bugün yazılır; bu gün için yalnız görüntülenir.';

  @override
  String get nehirJournalNone => 'Bu gün için günlük yok.';

  @override
  String get nehirMore => 'Daha fazla';

  @override
  String get nehirArchive => 'Arşiv — geçmiş günler';

  @override
  String get nehirPrograms => 'Programlar';

  @override
  String get nehirAiJournal => 'AI günlüğü';

  @override
  String get nehirZReport => 'Z-raporu';

  @override
  String get nehirQuickTooltip => 'Hızlı kayıt';

  @override
  String get nehirQuickTitle => 'Hızlı kayıt';

  @override
  String get nehirQuickNote => 'Elle giriş. Ana yol: Anlat ya da sor.';

  @override
  String get nehirSummaryTitle => 'Gün özeti';

  @override
  String get nehirSummaryNone => 'Bu gün için kayıt yok.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'Rutinler: $done/$total tamamlandı';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'Onaylı kayıt: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'Su: $ml ml';
  }

  @override
  String get nehirWaterTitle => 'Su';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => 'Su yalnız bugün eklenir.';

  @override
  String get nehirJumpTomorrow => 'Yarın';

  @override
  String get nehirJumpNextWeek => 'Gelecek hafta';

  @override
  String get nehirJumpNextMonth => 'Gelecek ay';

  @override
  String get nehirJumpClose => 'Kapat';

  @override
  String get nehirPrevMonth => 'Önceki ay';

  @override
  String get nehirNextMonth => 'Sonraki ay';

  @override
  String get nehirPrevWeek => 'Önceki hafta';

  @override
  String get nehirNextWeek => 'Sonraki hafta';

  @override
  String get nehirWeeklySummary => 'Hafta özeti';

  @override
  String get nehirMonthlyDigest => 'Aylık özet';

  @override
  String get nehirCellToday => 'bugün';

  @override
  String get nehirAmendKeepsOld => 'Eski değer düzeltme geçmişinde kalır.';

  @override
  String get nehirAmendSaved => 'Düzeltme kaydedildi; eski değer geçmişte.';

  @override
  String get nehirAmendFailed => 'Düzeltme kaydedilemedi; kayıt değişmedi.';

  @override
  String get nehirAmendNotForKind =>
      'Ölçüm ve finans kayıtları başka ekranlara da yazıldığı için buradan düzeltilemez; ilgili ekrandan düzenle.';

  @override
  String get nehirAmendFuture =>
      'Gerçekleşen kayıt (fiş) gelecek bir güne taşınamaz.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugün $count işlem',
      one: 'Bugün 1 işlem',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugün $count sağlık kaydı',
      one: 'Bugün 1 sağlık kaydı',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktif rutin',
      one: '1 aktif rutin',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'Mevcut alan ekranını açar; kayıtların olduğu yerde kalır.';

  @override
  String get importPdfFormatNote =>
      'Seçilebilir metinli PDF ekstreleri de cihazında okunur; taranmış PDF desteklenmez.';

  @override
  String get importPdfNoText =>
      'Bu PDF’de metin bulunamadı. Taranmış olabilir; LifeOS OCR yapmaz.';

  @override
  String get importPdfNoRows =>
      'Bu PDF’de tarih ve tutar içeren satır bulunamadı.';

  @override
  String get importPdfEncrypted =>
      'Bu PDF parola korumalı ya da şifreli; korumayı kaldırıp yeniden dene.';

  @override
  String get importPdfUnreadable => 'Bu PDF okunamadı; dosya bozuk olabilir.';

  @override
  String importPdfTooManyPages(int max) {
    return 'Bu PDF $max sayfadan uzun; bölüp yeniden dene.';
  }

  @override
  String get nehirChangesTitle => 'Değişimler';

  @override
  String get nehirChangesPeriodLabel => 'Zaman aralığı';

  @override
  String get nehirChangesPeriodWeek => 'Geçen hafta';

  @override
  String get nehirChangesPeriodMonth => 'Bu ay';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu aralıkta $count günde kayıt var',
      one: 'Bu aralıkta 1 günde kayıt var',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'Kaynak: ölçüm kayıtları';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaynak: $count ortak gün',
      one: 'Kaynak: 1 ortak gün',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'Güven: kayıttan sayım';

  @override
  String get nehirChangesConfStrong => 'Güven: yüksek';

  @override
  String get nehirChangesConfCandidate => 'Güven: aday';

  @override
  String get nehirChangesRelationLabel => 'Olası ilişki (nedensel değil)';

  @override
  String get nehirChangesNoDiff =>
      'Önceki aralıkla fark hesabı henüz yok; burada yalnız kayıttan sayılabilenler görünür.';

  @override
  String get nehirChangesEmpty =>
      'Bu aralıkta gösterilecek kayıt yok. Kayıt ekledikçe burada görünür.';

  @override
  String get nehirChangesMismatchLabel => 'Tutarsızlık';

  @override
  String get lifeStringsChatAdd => 'Sohbette ekle';

  @override
  String get lifeStringsChatReply => 'Sohbette yanıtla';

  @override
  String get lifeStringsChatFix => 'Sohbette düzelt';

  @override
  String get lifeStringsChatAsk => 'Sohbette sor';

  @override
  String get lifeStringsNotMedical => 'Bu bir tıbbi tavsiye değildir.';

  @override
  String get lifeStringsNotInvestment => 'Yatırım tavsiyesi değildir.';

  @override
  String get lifeStringsCorrelationNote =>
      'Örüntüler korelasyondur, nedensellik değil. Teşhis ya da tavsiye değil, izlemeye değer bir sinyal.';

  @override
  String get lifeStringsToday => 'Bugün';

  @override
  String get lifeStringsGoalsLabel => 'Günün hedefleri';

  @override
  String get lifeStringsSearch => 'Ara';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'Görev tamamlama %$pct';
  }

  @override
  String get lifeStringsTasksName => 'Günlük görevler';

  @override
  String get lifeStringsWaterName => 'Su';

  @override
  String get lifeStringsCaloriesIn => 'Alınan kalori';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 görev';
  }

  @override
  String get lifeStringsRoutines => 'Rutinler';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total tamam';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'Henüz rutin yok.';

  @override
  String get lifeStringsTasksTitle => 'Bugünün görevleri';

  @override
  String get lifeStringsDiscover => 'Keşfet';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 alan';
  }

  @override
  String get lifeStringsInsights => 'İçgörü';

  @override
  String get lifeStringsPatternsTag => 'Örüntü';

  @override
  String get lifeStringsInsightTag => 'İçgörü';

  @override
  String get lifeStringsSuggestionTag => 'Öneri';

  @override
  String get yasamStringsSections => 'Bölümler';

  @override
  String get yasamStringsAlignmentBarLabel => 'Bugünkü hizalama';

  @override
  String get yasamStringsGoalIntroTitle => 'Hedef kurma ekrandan kalktı';

  @override
  String get yasamStringsGoalIntroBody =>
      'Hedefleri sohbetle kurma yakında. Şimdilik bu ekran kayıtlı hedeflerini gösterir.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'Hedef kurmak tıbbi ya da psikolojik bir değerlendirme değildir. Kendine zarar vermeyi düşünüyorsan sohbette yardım hattı yönlendirmesi çıkar; acil durumda bulunduğun yerin acil numarasını ara (Türkiye\'de 112).';

  @override
  String get yasamStringsGoalsSaved => 'Kayıtlı hedefler';

  @override
  String get yasamStringsGoalsNoneSaved => 'Henüz kayıtlı hedef yok.';

  @override
  String get yasamStringsHabitsTitle => 'Alışkanlıkların';

  @override
  String get yasamStringsHabitsEmpty => 'Henüz alışkanlık yok.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n gün';
  }

  @override
  String get yasamStringsHabitDoneToday => 'Bugün yapıldı';

  @override
  String get yasamStringsHabitNotYet => 'Bugün henüz yok';

  @override
  String yasamStringsWeekOf(int w) {
    return 'Hafta $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'Hedefler';

  @override
  String get yasamStringsQpEmptyBody => 'Bu çeyrek için plan yok.';

  @override
  String get yasamStringsQpTimeline => 'Kilometre taşları';

  @override
  String get yasamStringsQpNoMilestones => 'Henüz kilometre taşı yok.';

  @override
  String get benStringsSettingsTitle => 'Ben';

  @override
  String get benStringsForget => 'Unut';

  @override
  String get benStringsAddFact => 'Ekle';

  @override
  String get benStringsSelected => 'Seçili';

  @override
  String get benStringsProfileSummaryLabel => 'Profil özeti';

  @override
  String get benStringsSaving => 'Kaydediliyor';

  @override
  String get benStringsPlanSelected => 'seçili';

  @override
  String get benStringsPlanNotSelected => 'seçili değil';

  @override
  String get benStringsLastBackup => 'Son yedek';

  @override
  String get benStringsNoBackupYet => 'Henüz yedek yok';

  @override
  String get benStringsOnThisDevice => 'Bu cihazda';

  @override
  String get benStringsDays7 => '7 gün';

  @override
  String get benStringsDays30 => '30 gün';

  @override
  String get benStringsArchivedSection => 'Arşivlenenler';

  @override
  String get benStringsSupportSection => 'Destek';

  @override
  String get benStringsExportSection => 'Dışa aktarma';

  @override
  String get benStringsLogsLevelSection => 'Düzey';

  @override
  String get benStringsLogsActionsSection => 'İşlemler';

  @override
  String get benStringsLogsEntriesSection => 'Kayıtlar';

  @override
  String get yasamStringsGratitudeScreenTitle => 'Şükran günlüğü';

  @override
  String get yasamStringsGratitudeWeekLabel => 'Son 7 gün';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 not';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'Dün';

  @override
  String get yasamStringsGratitudeEmpty => 'Henüz şükran notu yok.';

  @override
  String get yasamStringsMeditationScreenTitle => 'Meditasyon';

  @override
  String get yasamStringsBreathingScreenTitle => 'Nefes';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'Yaşam tarzı';

  @override
  String get yasamStringsStatusTodo => 'Sırada';

  @override
  String get yasamStringsStatusInProgress => 'Sürüyor';

  @override
  String get yasamStringsStatusCompleted => 'Bitti';

  @override
  String get yasamStringsStatusDropped => 'Bırakıldı';

  @override
  String get yasamStringsJournalNoEntry => 'Bugün için kayıt yok.';

  @override
  String get yasamStringsJournalRecent => 'Son kayıtlar';

  @override
  String get yasamStringsJournalCaffeine => 'Kafein (fincan)';

  @override
  String get yasamStringsJournalAlcohol => 'Alkol (birim)';

  @override
  String get yasamStringsJournalScreen => 'Ekran süresi';

  @override
  String get yasamStringsJournalOutdoor => 'Dışarıda geçen süre';

  @override
  String get yasamStringsJournalSocial => 'Sosyal temas';

  @override
  String get yasamStringsJournalStress => 'Stres düzeyi';

  @override
  String get yasamStringsJournalNotes => 'Not';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m dk';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h sa $r dk';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h sa';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'Karakter';

  @override
  String get yasamStringsVisionScreenTitle => 'Vizyon';

  @override
  String get yasamStringsVisionEmpty => 'Bu ufuk için henüz vizyon yazılmadı.';

  @override
  String get yasamStringsAreaHealth => 'Sağlık';

  @override
  String get yasamStringsAreaWealth => 'Para';

  @override
  String get yasamStringsAreaRelationships => 'İlişkiler';

  @override
  String get yasamStringsAreaGrowth => 'Gelişim';

  @override
  String get yasamStringsAreaContribution => 'Katkı';

  @override
  String get yasamStringsAreaLifestyle => 'Yaşam tarzı';

  @override
  String get yasamStringsProjectScreenTitle => 'Proje';

  @override
  String get yasamStringsProjectNoSteps => 'Henüz adım yok.';

  @override
  String get yasamStringsProjectSteps => 'Adımlar';

  @override
  String get yasamStringsFreedomScreenTitle => 'Özgürlük hesabı';

  @override
  String get yasamStringsTemplatesChatHint =>
      'Şablonu sohbetle uygulama yakında.';

  @override
  String get financeForecastTitle => 'Önümüzdeki 30/90 gün';

  @override
  String get financeForecastRowSub => 'Kayıtlarına dayalı tahmin';

  @override
  String get financeForecastRange30 => '30 gün';

  @override
  String get financeForecastRange90 => '90 gün';

  @override
  String get financeForecastLoad => 'Abonelikler ve faturalar';

  @override
  String get financeForecastIncome => 'Beklenen gelir';

  @override
  String get financeForecastVar => 'Tahmini gündelik harcama';

  @override
  String get financeForecastNet => 'Net';

  @override
  String financeForecastSkipped(int count) {
    return 'Hesaba katılmayan kayıt: $count (kullanılabilir tarih ya da periyot yok)';
  }

  @override
  String get financeForecastEmptyTitle => 'Henüz tahmin edilecek veri yok';

  @override
  String get financeForecastEmptyBody =>
      'Ödeme tarihli abonelik ya da gelir ve birkaç günlük harcama ekleyince tahmin burada görünür.';

  @override
  String get financeForecastDisclaimer =>
      'Bu bir tahmindir, kesin değildir. Kayıtlı verilerine ve geçmiş harcamana dayanır.';

  @override
  String get financeForecastError => 'Tahmin yüklenemedi.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'Olası aralık: $low ile $high arası';
  }

  @override
  String get financeForecastRangeNote =>
      'Son 90 gündeki gündelik harcamana göre bir aralık. Bu bir tahmindir, gerçekte farklı olabilir.';

  @override
  String get chatClose => 'Sohbeti kapat';

  @override
  String get chatGuide =>
      'Gün içinde ne yaptığını yaz, söyle ya da fotoğrafını ekle; LifeOS kaydeder. Kayıtların hakkında soru sormak için de buraya yazabilirsin.';

  @override
  String get chatHint => 'Mesaj';

  @override
  String get chatHintAiOff => 'Yaz; sonra işlenir';

  @override
  String get chatAiOffTitle => 'Şu an yapay zekâ kapalı';

  @override
  String get chatAiOffBody =>
      'Yazdığını not olarak sakladım. Yapay zekâ açılınca kayda çevirip onayına sunacağım.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Bekleyen $_temp0 not';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'Yapay zekâ açık. Bekleyen $_temp0 notunu kayda çevireyim mi?';
  }

  @override
  String get chatProcessNow => 'Şimdi işle';

  @override
  String get chatAdd => 'Ekle';

  @override
  String get chatPhoto => 'Fotoğraf';

  @override
  String get chatReceipt => 'Fiş';

  @override
  String get chatGallery => 'Galeri';

  @override
  String get chatPhotoReceived =>
      'Fotoğrafı aldım. Görselden kayıt çıkarma henüz bağlı değil; ne olduğunu yazarsan kaydederim.';

  @override
  String get chatPhotoLost =>
      'Uygulama kapanmadan önce seçtiğin bir fotoğraf saklanamadı. Hâlâ gerekiyorsa yeniden seç.';

  @override
  String get chatTemporaryStart => 'Geçici sohbet başlat';

  @override
  String get chatTemporaryEnd => 'Geçici sohbeti bitir';

  @override
  String get chatTemporaryBanner =>
      'Geçici sohbet: çıktığında bu telefonda ondan hiçbir şey kalmaz. Kendin kaydettiğin kalır, bu sözler olmadan.';

  @override
  String get chatTemporaryToPhone =>
      'Sözlerin kimseye gitmez: yalnız bu telefonda okunur.';

  @override
  String get chatTemporaryToAi =>
      'Sözlerin çevrimiçi yapay zekâya yalnız her mesaj için onay verdiğinde gider. LifeOS sunucusu metni de onun parmak izini de tutmaz; günlük sınırın için her isteğin yalnız hesabını, kimliğini, oturumunu, zamanını, türünü, planını, fiyat listesini, token cinsinden uzunluğunu, maliyetini ve bitip bitmediğini tutar.';

  @override
  String get chatTemporaryNotKept =>
      'Saklanmadı: geçici sohbet sonrası için hiçbir şey tutmaz. Kaydedilmesini istersen normal sohbette yeniden söyle.';

  @override
  String get chatVoiceStart => 'Sesle yaz';

  @override
  String get chatVoiceStop => 'Dinlemeyi durdur';

  @override
  String get chatSend => 'Gönder';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 kayıt çıkardım. Onaylarsan işliyorum:';
  }

  @override
  String get chatApprove => 'Onayla';

  @override
  String get chatFix => 'Düzelt';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 kayıt işlendi.';
  }

  @override
  String get chatNothingApplied =>
      'Kayıt yazılamadı. Metin duruyor; tekrar deneyebilirsin.';

  @override
  String get chatFixHint => 'Mesajı düzeltip yeniden gönderebilirsin.';

  @override
  String get chatFixKeptPending =>
      'Kutuda yazı var; bekleyen notun silinmedi, kalıyor.';

  @override
  String get chatDeleteNote => 'Notu sil';

  @override
  String get chatNoRecords =>
      'Bunu kayda çeviremedim. Biraz daha ayrıntı yazar mısın?';

  @override
  String get chatThinking => 'Düşünüyorum…';

  @override
  String get chatUnknownRow => 'Anlaşılamadı';

  @override
  String get chatSaveFailed =>
      'Notu saklayamadım. Metin duruyor; tekrar deneyebilirsin.';

  @override
  String get chatTwinSkipped => 'Benzer bir kayıt var; yeniden eklenmedi.';

  @override
  String get chatFailedBeforeWrite => 'Kayıt işlenemedi. Hiçbir şey yazılmadı.';

  @override
  String get chatKindWater => 'su';

  @override
  String get chatKindSleep => 'uyku';

  @override
  String get chatKindExpense => 'harcama';

  @override
  String get chatKindIncome => 'gelir';

  @override
  String get chatKindMood => 'ruh hâli';

  @override
  String get chatKindRecord => 'kayıt';

  @override
  String get chatExampleWater => '500 ml su içtim';

  @override
  String get chatExampleSleep => '7 saat uyudum';

  @override
  String get chatExampleExpense => '120 TL market';

  @override
  String get chatExampleIncome => '3000 TL maaş';

  @override
  String get chatExampleMood => 'ruh halim 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'Bunu kaydetmek için tam miktar lazım ($names). Hiçbir kayıt yazmadım; miktarla yeniden yazar mısın? Örnek: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'Yazdığın: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'İfade belirsiz görünüyor (olumsuz, geçmiş ya da gelecek olabilir). Ham metne bakıp yalnız doğruysa onayla.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (birim yazılmadı; $unit olarak kaydedilir)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'Tahlil: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: değer yazılmamış';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: sayı net değil (ondalık ayracı?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: birim $unit değil; birim çevirmiyorum';
  }

  @override
  String chatAskLab(String parts) {
    return 'Tahlil kaydı için değer ve birim net olmalı. Hiçbir kayıt yazmadım. $parts. Örnek: hemoglobin 13,5 g/dL';
  }

  @override
  String get chatTimingMorning => 'sabah';

  @override
  String get chatTimingNoon => 'öğle';

  @override
  String get chatTimingEvening => 'akşam';

  @override
  String get chatMedKindSupplement => 'Takviye';

  @override
  String get chatMedKindMedication => 'İlaç';

  @override
  String get chatFreqWeekly => 'haftalık';

  @override
  String get chatFreqDaily => 'günlük';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind planı: $name · $dose · $freq$timing · başlangıç: bugün';
  }

  @override
  String chatMedExists(String name) {
    return '$name planında zaten var; yeniden eklenmedi.';
  }

  @override
  String get chatHabitFreqDaily => 'her gün';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'haftada $_temp0 gün';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'Yeni alışkanlık: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return '$name alışkanlığı zaten var; yeniden eklenmedi.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'Alışkanlık yapıldı: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name bugün zaten işaretli; bir şey yazmadım.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'Yeni hedef: $title · hedef değer: $target · alan: yaşam';
  }

  @override
  String chatGoalExists(String title) {
    return '$title hedefi planda zaten var; yeniden eklenmedi.';
  }

  @override
  String get chatGoalNoPlan =>
      'Aktif bir çeyrek planı yok; hedef için önce plan oluştur (ör. 2026 Q4 planı oluştur). Bir şey yazmadım.';

  @override
  String get chatGoalPlanFull =>
      'Aktif planda 4 hedef dolu; yenisini eklemedim.';

  @override
  String chatPlanRow(String title, String range) {
    return 'Çeyrek planı: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'Oca–Mar $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'Nis–Haz $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'Tem–Eyl $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'Eki–Ara $year';
  }

  @override
  String chatPlanExists(String title) {
    return '$title için plan (ya da çakışan bir plan) zaten var; yeniden eklenmedi.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'Şükran günlüğü (bugün, $line. satır): $text';
  }

  @override
  String get chatGratitudeFull =>
      'Bugünün şükran günlüğünde 3 satır dolu; üzerine yazmadım.';

  @override
  String get chatGratitudeExists =>
      'Bu satır bugünün şükran günlüğünde zaten var; yeniden eklenmedi.';

  @override
  String chatMixedLife(String parts) {
    return 'Tek mesajda birden çok kayıt var; hiçbirini yazmadım. Şunları ayrı ayrı yazar mısın: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: doz yazılmamış';
  }

  @override
  String get chatAskMedNoName => 'ilaç adı yazılmamış';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: sıklık yazılmamış (her gün / haftada)';
  }

  @override
  String get chatAskHabitNoName => 'alışkanlık adı yazılmamış';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: haftada kaç gün (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'bu adda bir alışkanlık bulamadım';

  @override
  String get chatAskGoalNoName => 'hedef adı yazılmamış';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: hedef değeri tek bir sayı olarak yazılmamış (ör. 12 kitap)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'hangi çeyrek? (ör. 2026 Q4 planı oluştur)';

  @override
  String get chatAskGratitudeNoText =>
      'şükran metni yazılmamış (ör. şükran: ailem sağlıklı)';

  @override
  String chatAskLife(String parts) {
    return 'Kayıt için eksik bilgi var. Hiçbir kayıt yazmadım. $parts. Örnek: günde 1 kez 500 mg metformin ekle · alışkanlık ekle: yürüyüş';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: son bir ayı düşün. 10 soru soracağım; her birine 0–4 arası bir sayıyla ya da kelimeyle yanıt ver ($scale). Bırakmak için \"iptal\" yaz. Bu bir tanı ya da tıbbi yorum değildir.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'Soru $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'Bunu yanıt olarak anlayamadım; bir şey kaydetmedim. 0–4 arası bir sayı ya da seçenek yaz. Aynı soruyu yeniden soruyorum.';

  @override
  String get chatPssCancelled =>
      'PSS-10 iptal edildi. Hiçbir şey kaydedilmedi.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 tamamlandı. Toplam: $total/40. Onaylarsan kaydediyorum:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'Madde $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'Toplam: $total/40 (4., 5., 7. ve 8. madde ters puanlanır)';
  }

  @override
  String get chatEditKindMed => 'ilaç/takviye planı';

  @override
  String get chatEditKindHabit => 'alışkanlık';

  @override
  String get chatEditKindGoal => 'hedef';

  @override
  String get chatEditKindGratitude => 'şükran satırı';

  @override
  String get chatEditKindWater => 'su kaydı';

  @override
  String get chatEditKindSleep => 'uyku kaydı';

  @override
  String get chatEditKindExpense => 'harcama kaydı';

  @override
  String get chatEditKindIncome => 'gelir kaydı';

  @override
  String get chatEditKindMood => 'ruh hâli kaydı';

  @override
  String get chatEditKindLab => 'tahlil kaydı';

  @override
  String get chatEditKindPlan => 'çeyrek planı';

  @override
  String get chatEditAnyKind => 'düzenlenebilir bir kayıt';

  @override
  String get chatEditBulk =>
      'Toplu silme yapmam. Tek tek söyle (ör. «son ilacı sil») ya da tüm veriyi Ayarlar\'dan sil. Hiçbir şeyi silmedim.';

  @override
  String get chatEditLastUntracked =>
      'En son yazdığım kayıt sohbetten silinemeyen bir türde (su, uyku, harcama, ruh hâli, tahlil…); başka bir kaydı silmedim. İlgili ekrandan sil. Hiçbir şeyi değiştirmedim.';

  @override
  String get chatEditMulti =>
      'Birden çok tür yazdın; hangisini? Tek türü adıyla söyle. Hiçbir şeyi değiştirmedim.';

  @override
  String get chatEditNeedKind =>
      'Neyi düzelteyim? Türünü yaz (ör. «hedefi 12 yap», «ilacı 10 mg yap»). Hiçbir şeyi değiştirmedim.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'Sohbetten $kind silemiyorum: bu kayıt birden çok yere yazıldığı için güvenle geri alınamıyor. İlgili ekrandan kendin sil. Hiçbir şeyi değiştirmedim.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'Sohbetten $kind düzeltemiyorum: bu kayıt birden çok yere yazıldığı için güvenle geri alınamıyor. İlgili ekrandan kendin düzelt. Hiçbir şeyi değiştirmedim.';
  }

  @override
  String chatEditNone(String kind) {
    return 'Bu oturumda sohbetle yazdığım $kind bulamadım. Hiçbir şeyi değiştirmedim.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'Birden çok kayıt var; hangisini silmemi istersin? Numara ya da ad yaz (vazgeçmek için «iptal»):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'Birden çok kayıt var; hangisini düzeltmemi istersin? Numara ya da ad yaz (vazgeçmek için «iptal»):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'Seçim anlaşılmadı; hiçbir şeyi değiştirmedim. İstersen yeniden söyle.';

  @override
  String get chatEditCancelled =>
      'Tamam, vazgeçildi; hiçbir şeyi değiştirmedim.';

  @override
  String get chatEditChanged =>
      'Bu kayıt artık yok ya da sonradan değişmiş; dokunmadım.';

  @override
  String get chatEditHabitHasLogs =>
      'Bu alışkanlığın işaretlenmiş günleri var; silmek onları da yok eder ve geri alınamaz. Alışkanlıklar ekranından sil. Dokunmadım.';

  @override
  String get chatEditGoalProgress =>
      'Bu hedefte ilerleme var; silmek onu da yok eder. Hedefler ekranından sil. Dokunmadım.';

  @override
  String get chatEditNeedDose =>
      'Yeni doz ve birimi yaz (ör. «ilacı 10 mg yap»). Hiçbir şeyi değiştirmedim.';

  @override
  String get chatEditNeedNumber =>
      'Yeni değeri tek bir sayı olarak yaz (ör. «hedefi 12 yap»). Hiçbir şeyi değiştirmedim.';

  @override
  String get chatEditDeleteTitle =>
      'Şu kaydı silmemi onaylıyor musun? Geri alınamaz:';

  @override
  String get chatEditFixTitle => 'Şu değişikliği yapmamı onaylıyor musun?';

  @override
  String get chatConfirmDelete => 'Sil';

  @override
  String get chatConfirmFix => 'Değiştir';

  @override
  String get chatCancelEdit => 'Vazgeç';

  @override
  String get chatDeletedOk => 'Silindi.';

  @override
  String get chatFixedOk => 'Değiştirildi.';

  @override
  String get chatEditNotDone =>
      'Değişiklik yapılmadı: kayıt artık yok ya da sonradan değişmiş.';

  @override
  String chatDelRow(String item) {
    return 'Silinecek: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'Sağlık verisi: ilaç planından kalıcı silinir. Bu bir tıbbi öneri değildir; ilacı bırakmadan önce hekimine danış.';

  @override
  String get chatDelTracesRow =>
      'Ondan türeyen her şey (gün toplamları, bağlı kayıtlar) birlikte silinir. Geri alınamaz.';

  @override
  String get chatEditBlocked =>
      'Hiçbir şeyi silmedim: aynı kayıtta senin kendi notun ya da faktörlerin var. İlgili ekrandan kendin sil.';

  @override
  String get chatEraseUnfinished =>
      'Silme başladı ama bitmedi. Kalanı, uygulama bir dahaki açılışında kaldığı yerden sürdürür.';

  @override
  String get chatEraseNotStarted =>
      'Silmeye başlayamadım, hiçbir şey silinmedi. Tekrar deneyebilirsin.';

  @override
  String get chatEraseGone => 'Bu kayıt artık yok ya da sonradan değişmiş.';

  @override
  String chatFixRow(String item, String to) {
    return 'Değişecek: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'Film / dizi';

  @override
  String get chatLifestyleCatRead => 'Kitap';

  @override
  String get chatLifestyleCatPlay => 'Oyun';

  @override
  String get chatLifestyleCatHobby => 'Hobi';

  @override
  String get chatLifestyleStatusDone => 'bitti';

  @override
  String get chatLifestyleStatusProgress => 'sürüyor';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'Yaşam tarzı listesi: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” yaşam tarzı listende zaten var; yeniden eklemedim.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'Adı anlayamadım, hiçbir şey kaydetmedim. Örnek: Severance izledim · Dune\'u okumaya başladım · hobi: satranç';

  @override
  String get chatEditKindLifestyle => 'yaşam tarzı kaydı';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'Yaşam tarzı kaydını sohbetten düzeltemiyorum. Sil ve doğru bilgiyle yeniden ekle. Hiçbir şeyi değiştirmedim.';

  @override
  String get backupFileUnusable =>
      'Bu yedek dosyası kullanılamadı. Dosyayı kontrol edip yeniden dene.';

  @override
  String get fullExportRowTitle => 'Tüm verilerimi indir (okunabilir)';

  @override
  String get fullExportIntro =>
      'Tüm verilerini düz, okunabilir dosyalar hâlinde tek bir ZIP olarak al. Verilerini okumak ve başka yere götürmek içindir; uygulamaya geri yüklenemez.';

  @override
  String get fullExportWarning =>
      'Bu dosya şifresiz; içinde sağlık ve finans verin var. Nereye kaydettiğine ve kime gönderdiğine dikkat et.';

  @override
  String get fullExportButton => 'Dosyayı oluştur ve paylaş';

  @override
  String get fullExportWorking => 'Dosyan hazırlanıyor…';

  @override
  String get fullExportError =>
      'Dosya oluşturulamadı. Hiçbir şey değişmedi. Yeniden dene.';

  @override
  String get fullExportReadme =>
      'LifeOS - tüm verilerinin okunabilir dökümü\n==========================================\nBu ZIP, verilerinin ŞİFRESİZ düz bir kopyasıdır; okuyabilmen ve başka yere götürebilmen içindir. Sağlık ve finans bilgisi içerir: dikkatle sakla.\n- manifest.json her dosyayı, satır sayısını ve neyin neden dışarıda kaldığını listeler.\n- db/<tablo>.json: her veri tabanı tablosu için bir JSON dizisi.\n- boxes/<kutu>.json: her uygulama kutusu için anahtar ve değer çiftlerinden oluşan bir JSON dizisi.\n- Sırlar, anahtarlar, önbellekler ve sistem kayıtları DAHİL DEĞİLDİR (manifeste bak).\n- Bu dosya uygulamaya geri yüklenemez; bunun için şifreli taşıma dosyasını kullan.\n';

  @override
  String get consentTitle => 'İzinler';

  @override
  String get consentRequiredBadge => 'Bu istek için gerekli';

  @override
  String get consentAiTitle => 'Yapay zekâya gönderme';

  @override
  String get consentAiBody =>
      'Yazdığın metin, sana yanıt vermek ya da kayıtlara dönüştürmek için LifeOS sunucusu üzerinden yapay zekâ sağlayıcısına gönderilir. Metin, yazdığın sağlık veya başka hassas bilgiler içerebilir ve Amerika Birleşik Devletleri\'nde işlenir. Gönderildikten sonra geri alınamaz.';

  @override
  String get consentAiGrant => 'Yapay zekâya göndermeye izin ver';

  @override
  String get consentAiWithdraw => 'Yapay zekâ iznini geri çek';

  @override
  String get consentAiReconsent => 'Yapay zekâ iznini yeniden onayla';

  @override
  String get consentHealthTitle => 'Sağlık verisi';

  @override
  String get consentHealthBody =>
      'Sağlık platformundaki verilerin uygulamada işlenmesine izin verirsin.';

  @override
  String get consentHealthGrant => 'Sağlık verisine izin ver';

  @override
  String get consentHealthWithdraw => 'Sağlık iznini geri çek';

  @override
  String get consentHealthReconsent => 'Sağlık iznini yeniden onayla';

  @override
  String get consentCrashTitle => 'Çökme raporu';

  @override
  String get consentCrashBody =>
      'Uygulama çöktüğünde içerik taşımayan teknik rapor gönderilir.';

  @override
  String get consentCrashGrant => 'Çökme raporuna izin ver';

  @override
  String get consentCrashWithdraw => 'Çökme raporu iznini geri çek';

  @override
  String get consentCrashReconsent => 'Çökme raporu iznini yeniden onayla';

  @override
  String get consentExternalTitle => 'Dış yapay zekâ erişimi';

  @override
  String get consentExternalBody =>
      'Seçtiğin özetlere dış bir yapay zekâ aracının erişmesine izin verirsin.';

  @override
  String get consentExternalGrant => 'Dış erişime izin ver';

  @override
  String get consentExternalWithdraw => 'Dış erişim iznini geri çek';

  @override
  String get consentExternalReconsent => 'Dış erişim iznini yeniden onayla';

  @override
  String get consentUsageTitle => 'İlk ayın sayımı';

  @override
  String get consentUsageBody =>
      'LifeOS\'un ilk ayda işe yarayıp yaramadığını görmemize yardım eder. Sunucumuza yalnız dört işaret gider: uygulamaya ilk kaydını eklemiş olman ve uygulamayı ertesi gün, 7-13. günlerde ve 30-36. günlerde yeniden açıp açmadığın; her biri, başladığın hafta ve bize ulaştığı günle birlikte. İşaretler hesabına bağlıdır ve en çok 90 gün saklanır. Yalnız uygulamaya ilk kaydını eklediğin güne kadar izin verirsen sayılırsın. İçerik, tutar ya da sağlık verisi gitmez. Kapatırsan gönderilenler, oturumun açıkken uygulama sunucumuza bir sonraki ulaştığında silinir ve bu hesap yeniden sayılmaz. Uygulama iki durumda da aynı çalışır.';

  @override
  String get consentUsageGrant => 'Sayıma izin ver';

  @override
  String get consentUsageWithdraw => 'Sayımı durdur';

  @override
  String get consentUsageReconsent => 'Sayımı yeniden onayla';

  @override
  String get consentNotNow => 'Şimdi değil';

  @override
  String get consentStatusNotAsked => 'Kapalı';

  @override
  String get consentStatusGranted => 'Açık';

  @override
  String get consentStatusWithdrawn => 'Geri çekildi';

  @override
  String get consentStatusNeedsReconsent =>
      'Metin değişti, yeniden onay gerekiyor';

  @override
  String get consentStatusOtherAccount => 'Bu hesap için kapalı';

  @override
  String get consentScopeFinance => 'Finans metinleri';

  @override
  String get consentScopeRelationships => 'İlişki notları';

  @override
  String get consentAiTasksTitle => 'Yapay zekâ özellikleri';

  @override
  String get consentTaskAsk => 'Sohbet';

  @override
  String get consentTaskJournalExtract => 'Günlükten kayıt çıkarma';

  @override
  String get consentTaskMetricsExtract => 'Ölçümlerden kayıt çıkarma';

  @override
  String get consentTaskOpen => 'Açık';

  @override
  String get consentTaskClosed => 'Kapalı';

  @override
  String get consentExtractionNeedsBoth =>
      'Bu özellik sağlık ve finans izinlerinin ikisini birlikte ister; biri eksikse kapalı kalır.';

  @override
  String get consentGrantFinance => 'Finans metinlerine izin ver';

  @override
  String get consentGrantRelationships => 'İlişki notlarına izin ver';

  @override
  String get consentOutcomeSignedOut => 'Bu izin için önce giriş yapmalısın.';

  @override
  String get consentOutcomeStorageFailed =>
      'Karar kaydedilemedi; izin açılmadı.';

  @override
  String get consentOutcomeServerPending =>
      'Kaydedildi, ama sunucuya iletilemedi; uygulama yeniden açılınca, yeniden giriş yapılınca ya da bu ekran açılınca yeniden denenecek.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'İzin kapatıldı ama kayıt saklanamadı; uygulama yeniden açılınca tekrar kontrol et.';

  @override
  String get privacyConsentCardTitle => 'İzinler';

  @override
  String get privacyConsentCardBody =>
      'LifeOS\'un yapay zekâ, sağlık verisi, çökme raporu ve dış erişimle neler yapabileceğini gör ve değiştir. Her izin ayrıdır ve sen açana kadar kapalı kalır.';

  @override
  String get privacyConsentCardButton => 'İzinleri yönet';

  @override
  String get appFailureNetworkWhat =>
      'Çevrimdışısın, bu yüzden internete ulaşılamadı.';

  @override
  String get appFailureNetworkSafe => 'Verin bu cihazda güvende.';

  @override
  String get appFailureNetworkAction => 'Bağlantını kontrol edip tekrar dene.';

  @override
  String get appFailureSessionWhat => 'Oturumun sona erdi.';

  @override
  String get appFailureSessionSafe =>
      'Burada kaydettiğin hiçbir şey kaybolmadı.';

  @override
  String get appFailureSessionAction => 'Devam etmek için yeniden giriş yap.';

  @override
  String get appFailureRateLimitedWhat =>
      'Kısa sürede çok fazla istek gönderildi.';

  @override
  String get appFailureRateLimitedSafe => 'Verin bu cihazda güvende.';

  @override
  String get appFailureRateLimitedAction => 'Biraz bekleyip tekrar dene.';

  @override
  String get appFailureConflictWhat =>
      'Bu kayıt aynı anda başka bir yerde değişti.';

  @override
  String get appFailureConflictSafe =>
      'İki sürüm çakıştı; cihazındaki sürüm duruyor.';

  @override
  String get appFailureConflictAction =>
      'Son sürümü görmek için yenile, gerekirse düzenlemeni tekrar yap.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'İşlemin tamamlanıp tamamlanmadığını doğrulayamadık.';

  @override
  String get appFailureOutcomeUnknownSafe => 'Kaydın bu cihazda duruyor.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'Tekrar yapmadan önce listeni kontrol et; zaten kaydedilmiş olabilir.';

  @override
  String get appFailureStorageWhat =>
      'Bu cihaz korumalı depolamasını okuyamadı ya da yazamadı.';

  @override
  String get appFailureStorageSafe => 'Hiçbir şey silmedik.';

  @override
  String get appFailureStorageAction =>
      'Yer aç ya da uygulamayı yeniden başlat, sonra tekrar dene.';

  @override
  String get appFailureValidationWhat => 'Bazı bilgiler geçerli değil.';

  @override
  String get appFailureValidationSafe =>
      'Henüz hiçbir şey kaydedilmedi, hiçbir şey de kaybolmadı.';

  @override
  String get appFailureValidationAction => 'Bilgileri düzeltip tekrar dene.';

  @override
  String get appFailureUnknownWhat => 'Beklenmedik bir sorun oldu.';

  @override
  String get appFailureUnknownSafe =>
      'Bir şey silinmedi; son değişikliğin kaydedilmemiş olabilir.';

  @override
  String get appFailureUnknownAction =>
      'Uygulamayı yeniden başlat. Sürerse destekle iletişime geç.';

  @override
  String get consentCardTitle => 'İzin gerekiyor';

  @override
  String consentCardBody(String classes) {
    return 'Bu istek $classes verisi içeriyor; göndermek için izin gerekiyor.';
  }

  @override
  String get consentCardOpen => 'İzinleri aç';

  @override
  String get consentCardClassNormal => 'genel';

  @override
  String get consentCardClassHealth => 'sağlık';

  @override
  String get consentCardClassFinance => 'finans';

  @override
  String get consentCardClassRelationships => 'ilişki';

  @override
  String get settingsGroupAccount => 'Hesap';

  @override
  String get settingsGroupMyData => 'Verilerim';

  @override
  String get settingsGroupPrivacyConsent => 'Gizlilik ve izinler';

  @override
  String get settingsGroupAppearanceLanguage => 'Görünüm ve dil';

  @override
  String get settingsGroupSubscription => 'Abonelik';

  @override
  String get nehirTabToday => 'Bugün';

  @override
  String get nehirTabDiscover => 'Keşfet';

  @override
  String get nehirTabInsights => 'İçgörü';

  @override
  String get nehirTabMe => 'Ben';

  @override
  String get nehirZoomLabel => 'Görünüm';

  @override
  String get nehirZoomDay => 'Gün';

  @override
  String get nehirZoomWeek => 'Hafta';

  @override
  String get nehirZoomMonth => 'Ay';

  @override
  String get nehirTodayButton => 'Bugün';

  @override
  String get nehirGoToDate => 'Tarihe git';

  @override
  String get nehirPastInfo =>
      'Geçmiş gün: yalnız görüntüleme. Tamamla/Atla bugün için açıktır.';

  @override
  String get nehirFutureInfo =>
      'Gelecek gün: yalnız görüntüleme. Tamamla/Atla bugün için açıktır.';

  @override
  String get nehirStatusPlanned => 'Planlanan';

  @override
  String get nehirStatusDetected => 'Algılandı · onay bekliyor';

  @override
  String get nehirStatusConfirmed => 'Onaylı';

  @override
  String get nehirStatusDone => 'Gerçekleşen';

  @override
  String get nehirStatusDevice => 'Cihazdan';

  @override
  String get nehirStatusSkipped => 'Atlandı';

  @override
  String get nehirStatusPrefix => 'Durum';

  @override
  String get nehirComplete => 'Tamamla';

  @override
  String get nehirSkip => 'Atla';

  @override
  String get nehirGroupUntimed => 'Gün içi';

  @override
  String get nehirEmptyDay => 'Bu gün için kayıt yok';

  @override
  String get nehirEmptyDayHint =>
      'Bir rutin eklediğinde ya da bir kaydı onayladığında burada görünür.';

  @override
  String get nehirEmptyWeek => 'Bu hafta kayıt yok';

  @override
  String get nehirLoadError => 'Kayıtlar okunamadı';

  @override
  String get nehirSourceManual => 'Elle girildi';

  @override
  String get nehirSourceImport => 'İçe aktarıldı';

  @override
  String get nehirSourceHealth => 'Sağlık verisi';

  @override
  String get nehirSourceCalendar => 'Takvim';

  @override
  String get nehirSourcePhoto => 'Fotoğraf';

  @override
  String get nehirSourceAi => 'Metinden ayrıştırıldı';

  @override
  String get nehirSourcePrefix => 'Kaynak';

  @override
  String get nehirRoutineSource => 'Rutin';

  @override
  String get nehirAreasTitle => 'Alanlar';

  @override
  String get nehirAreaFinance => 'Finans';

  @override
  String get nehirAreaHealth => 'Sağlık';

  @override
  String get nehirAreaEducation => 'Eğitim ve İş';

  @override
  String get nehirAreaLife => 'Yaşam';

  @override
  String get nehirAreaAssets => 'Varlıklar';

  @override
  String get nehirKindExpense => 'Harcama';

  @override
  String get nehirKindIncome => 'Gelir';

  @override
  String get nehirKindWater => 'Su';

  @override
  String get nehirKindSleep => 'Uyku';

  @override
  String get nehirKindCaffeine => 'Kafein';

  @override
  String get nehirKindWorkout => 'Antrenman';

  @override
  String get nehirKindSteps => 'Adım';

  @override
  String get nehirKindMood => 'Ruh hâli';

  @override
  String get nehirKindBill => 'Fatura';

  @override
  String get nehirKindAppointment => 'Randevu';

  @override
  String get nehirKindWarranty => 'Garanti';

  @override
  String get nehirKindReceipt => 'Dekont / fiş';

  @override
  String get nehirKindUnknown => 'Anlaşılamadı';

  @override
  String get nehirInputHint => 'Anlat ya da sor…';

  @override
  String get nehirSend => 'Gönder';

  @override
  String get nehirNotUnderstood =>
      'Bunu anlayamadım. Bir kayıt (ör. \"bugün markete 450 TL\") ya da bir soru (ör. \"önümüzdeki 14 günde faturalarım?\") yazabilirsin.';

  @override
  String get nehirOutOfScope =>
      'Bunu yerel kayıtlarından yanıtlayamıyorum. Yalnız onayladığın fatura, randevu ve garanti kayıtlarını sorabilirsin.';

  @override
  String get nehirClose => 'Kapat';

  @override
  String get nehirAnswerSources => 'Kaynak kayıtlar';

  @override
  String get nehirAskedLabel => 'Sorduğun';

  @override
  String get nehirNoWriteNote => 'Soru kayda dönüşmedi.';

  @override
  String nehirPendingTitle(int n) {
    return 'Onay bekleyen $n';
  }

  @override
  String get nehirPendingNote =>
      'Taslaklar kayıt değildir; onaylayana kadar hiçbir özete girmez. Uygulama kapanınca kalır.';

  @override
  String get nehirUnderstood => 'Anladığım';

  @override
  String get nehirFieldKind => 'Tür';

  @override
  String get nehirFieldAmount => 'Tutar';

  @override
  String get nehirFieldDate => 'Tarih';

  @override
  String get nehirDateMissing => 'Tarih? (seçilmedi)';

  @override
  String get nehirDateAskHint => 'Bu tür için tarih gerekli; Düzelt ile seç.';

  @override
  String get nehirDateIsSelectedDay => 'seçili gün';

  @override
  String get nehirTimeNote => 'Saat ayrı saklanmaz; ham metinde kalır.';

  @override
  String get nehirConfirm => 'Onayla';

  @override
  String get nehirFix => 'Düzelt';

  @override
  String get nehirDiscard => 'Vazgeç';

  @override
  String get nehirCheckedLabel => 'Kontrol ettim, doğru';

  @override
  String get nehirLowConfidence => 'Düşük güven: tutarı ve tarihi kontrol et.';

  @override
  String get nehirDetectedNotDone =>
      'Yalnız algılandı; onaylayana kadar kayıt değildir.';

  @override
  String get nehirTwinTitle => 'Benzer bir kayıt zaten var.';

  @override
  String get nehirTwinAdd => 'Yine de ekle';

  @override
  String get nehirSavedDuplicate => 'Bu kayıt zaten vardı; tekrar yazılmadı.';

  @override
  String get nehirRejectedWrite =>
      'Kayıt yazılamadı (değer geçersiz). Hiçbir şey kaydedilmedi.';

  @override
  String get nehirCurrencyMismatch =>
      'Para birimi profilindekiyle uyuşmuyor; kayıt yazılmadı.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'Para birimi anlaşılamadı (desteklenen: TRY, USD, EUR); kayıt yazılmaz. $button ile metni değiştir.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'Metinde $textCode, profilin $profileCode; birimi değiştirmeden kaydedilmez. $button ile tutarı ya da metni değiştir.';
  }

  @override
  String get nehirWriteError => 'Yazarken hata oldu; kayıt geri alındı.';

  @override
  String get nehirSavedOk => 'Kaydedildi.';

  @override
  String get nehirFutureMeasureNote =>
      'Gelecek güne kayıt yok, yalnız plan: gerçekleşen harcama/ölçüm gelecek güne yazılmaz. Bugünü ya da geçmiş bir günü seç.';

  @override
  String nehirWillBeSavedOn(String target) {
    return '$target gününe kaydedilecek.';
  }

  @override
  String get nehirFixTitle => 'Kaydı düzelt';

  @override
  String get nehirAmountField => 'Tutar / değer';

  @override
  String get nehirPickDate => 'Tarih seç';

  @override
  String get nehirSave => 'Kaydet';

  @override
  String get nehirInvalidAmount => 'Geçerli bir sayı gir.';

  @override
  String get nehirDetailTitle => 'Kayıt ayrıntısı';

  @override
  String get nehirDetailRaw => 'Ham metin';

  @override
  String get nehirDetailConfirmedAt => 'Onay zamanı';

  @override
  String get nehirDetailConfidence => 'Güven';

  @override
  String get nehirDetailEdits => 'Düzeltme geçmişi';

  @override
  String get nehirDetailNoEdits => 'Düzeltme yok';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '1 kayıt',
      zero: 'kayıt yok',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Yaklaşık $seconds saniye sonra tekrar dene.',
      one: 'Yaklaşık $seconds saniye sonra tekrar dene.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Yaklaşık $minutes dakika sonra tekrar dene.',
      one: 'Yaklaşık $minutes dakika sonra tekrar dene.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount ml';
  }

  @override
  String get smartQuestionTitle => 'Sana bir sorum var';

  @override
  String smartQuestionShift(String metric) {
    return 'Bugünkü “$metric” her zamankinden farklı görünüyor. İstersen sohbette not ekleyebilirsin.';
  }

  @override
  String smartQuestionGap(String metric) {
    return '“$metric” kaydını çoğu gün tutuyorsun ama bugün henüz yok. İstersen sohbette ekleyebilirsin.';
  }

  @override
  String get smartQuestionAnswer => 'Sohbeti aç';

  @override
  String get smartQuestionDismiss => 'Şimdi değil';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric bugün';
  }

  @override
  String get guestMemoryTitle => 'Misafir hafızası hesabına taşınsın mı?';

  @override
  String get guestMemoryWhat =>
      'Bu telefonu giriş yapmadan kullanırken LifeOS misafir alanında bir hafıza oluşturdu: kayıtlarından çıkan notlar, aralarındaki bağlantılar, seninle ilgili gerçekler ve içgörüler.';

  @override
  String guestMemoryCount(int count) {
    return 'Taşınabilecek kayıt: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'Hesabında aynı şey için ayrı bir kayıt olduğu ya da hesabının hafızası dolu olduğu için misafir alanında kalan kayıt: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'Hedef: bu hesap';

  @override
  String guestMemoryToAccount(String account) {
    return 'Hedef: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'Taşırsan yalnız bu hesaba ait olurlar ve misafir alanından çıkarlar. Bu işlem geri alınamaz.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'Ayrı tutarsan hiçbir şey değişmez. İstersen sonra Ayarlar’daki “$screen” bölümünden taşıyabilirsin.';
  }

  @override
  String get guestMemoryMoneyStays =>
      'Para kayıtları her durumda misafir alanında kalır. Hafızada yer alan, parayla ilgili bilgiler de hafızayla birlikte taşınır.';

  @override
  String get guestMemoryRecordsHere =>
      'Misafir alanında profil, günlük ya da sağlık kaydı vardıysa bunlar zaten bu hesaba ait.';

  @override
  String get guestMemoryRecordsStay =>
      'Misafir alanındaki profil, günlük ve sağlık kayıtları misafir alanında kalır.';

  @override
  String get guestMemoryKeep => 'Ayrı tut';

  @override
  String get guestMemoryMove => 'Hesabıma taşı';

  @override
  String get guestMemoryMoved => 'Misafir hafızası artık hesabında.';

  @override
  String get guestMemoryUnfinished =>
      'Taşıma henüz bitmedi. LifeOS bunu kendiliğinden tamamlayacak.';

  @override
  String get guestMemoryNotMoved =>
      'Hiçbir şey taşınmadı. Ayarlar’dan yeniden deneyebilirsin.';

  @override
  String get guestMemoryCardTitle => 'Misafir alanındaki hafıza';

  @override
  String pw2TermsPricePeriod(String price) {
    return 'Ayda $price';
  }

  @override
  String get pw2TermsRenewal =>
      'Sen iptal edene kadar her ay otomatik yenilenir.';

  @override
  String get pw2TermsTrialEnd =>
      'Mağaza sana ücretsiz deneme sunuyorsa, zamanında iptal etmezsen deneme sonunda ücretli aylık aboneliğe dönüşür. App Store\'da bitişten en az 24 saat önce, Google Play\'de bitişten önce iptal et.';

  @override
  String get pw2TermsCancel =>
      'App Store ya da Google Play\'deki Abonelikler bölümünden istediğin zaman iptal edebilirsin. Uygulamayı kaldırmak aboneliği iptal etmez.';

  @override
  String get pw2TermsImmediateStart =>
      'Satın alarak Premium\'un hemen başlamasını istersin. Yasanın öngördüğü durumlarda bundan sonra cayma hakkını kullanamayabilirsin. Emredici hakların saklıdır.';

  @override
  String aiDailyLimitNote(int count) {
    return 'Günde en fazla $count yapay zekâ isteği.';
  }

  @override
  String get rk1Title => 'Kurtarma kodun';

  @override
  String get rk1Why =>
      'Eski telefonun elinde olmasa bile, eşitlenen verilerini bu kodla yeni telefonunda açabilirsin.';

  @override
  String get rk1Keep =>
      'Kodu kâğıda yaz ve telefonundan ayrı bir yerde sakla. Bu telefon olmadan da açabildiğin bir parola yöneticisi de olur.';

  @override
  String get rk1Avoid =>
      'Ekran görüntüsü alma, kodu bu telefondaki bir nota yazma ve kimseye gönderme. Ekibimizden hiç kimse senden bu kodu istemez.';

  @override
  String get rk1Lost =>
      'Kodu kaybedersen ama verilerin telefonlarından birinde hâlâ açılıyorsa, orada yeni bir kod oluştur. Böyle bir telefonun da yoksa eşitlenen verilerini kimse açamaz, biz de açamayız.';

  @override
  String get rk1Seen =>
      'Eski kodunu biri görmüş olabilir. Bu yeni kod onun yerini alır: bundan sonra eşitlediklerini eski kod açamaz. En az bir hafta boyunca eski kod, hesap girişinle birlikte bugünden önce eşitlenenleri hâlâ açar; bu yüzden hesap girişini güvende tut. Diğer telefonlarının oturumu kapatılır ve sen onları yeniden onaylayana kadar eşitleme yapmazlar. Birinin zaten kopyaladığı veriler geri alınamaz.';

  @override
  String get rk1Confirm =>
      'Doğru yazdığını kontrol edebilmemiz için kodu bir kez daha gir.';

  @override
  String get rk1Invalid =>
      'Bu bir kurtarma koduna benzemiyor. Kontrol edip yeniden dene.';

  @override
  String get rk1Newer =>
      'Bu kod LifeOS\'un daha yeni bir sürümünde oluşturulmuş. Bu telefondaki uygulamayı güncelleyip yeniden dene.';

  @override
  String get syncNeedsPairing =>
      'Hesabında zaten şifreli veri var. Bu telefonda açmak için bu telefonu zaten eşitleme yapan bir telefondan onayla ya da kurtarma kodunu gir. Hiçbir şey değiştirilmedi ve gönderilmedi.';

  @override
  String get syncRootConflict =>
      'Bu telefonda hesabındakinden farklı bir anahtar var. Hiçbir şeyin üzerine yazılmasın diye eşitleme durdu. Bu telefondaki verilerin yerinde kalır.';

  @override
  String get pairingCompareTitle => 'Yeni bir telefon eklensin mi?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” senin eşitlenen verilerini açmak istiyor. Yalnızca o telefon da aynı kodu gösteriyorsa evet de: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'Bu istek zaten kullanıldı. Yeni telefonda baştan başla.';

  @override
  String get pairingRefusedExpired =>
      'Bu isteğin süresi doldu. Yeni telefonda baştan başla.';

  @override
  String get pairingRefusedChanged =>
      'Bu istekte bir şey değişti, bu yüzden hiçbir şey paylaşılmadı. Yeni telefonda baştan başla.';

  @override
  String get pairingRefusedForeign => 'Bu istek başka bir hesaba ait.';

  @override
  String get pairingRefusedRepeated =>
      'Bu telefon eşitlenen verilerine zaten erişebiliyor.';

  @override
  String get pairingRefusedNotConfirmed =>
      'Kodlar onaylanmadığı için hiçbir şey paylaşılmadı.';

  @override
  String get aiSourceFieldAmount => 'Tutar';

  @override
  String get aiSourceFieldCurrency => 'Para birimi';

  @override
  String get aiSourceFieldUnit => 'Birim';

  @override
  String get aiSourceFieldType => 'Tür';

  @override
  String get aiSourceFieldPerson => 'Kişi';

  @override
  String get aiSourceFieldDay => 'Gün';

  @override
  String get aiSourceFieldTime => 'Saat';

  @override
  String aiSourceNotInText(String field) {
    return '$field: yazdıklarında yok';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'Onayla, $field: $value';
  }

  @override
  String get aiSourceRefused =>
      'Kaydedilmez: bu kısım asistana talimat veriyor';

  @override
  String get routePlanNotSaved =>
      'Bu bir plan gibi görünüyor; hiçbir şey kaydedilmedi. Gerçekleştiğinde yeniden yaz.';

  @override
  String get routeNegationNotSaved =>
      'Olmadığını söyledin; hiçbir şey kaydedilmedi.';

  @override
  String get routeChangeAsk =>
      'Önceki bir kaydı değiştirmek için kaydı aç, orada düzelt ya da sil. Yeni bir şey kaydedilmedi.';

  @override
  String get routeQuestionOffline =>
      'Yapay zekâ kapalıyken soruları yanıtlayamıyorum. Sorudan hiçbir şey kaydedilmedi.';

  @override
  String get storyWorkoutCardio => 'Kardiyo';

  @override
  String get storyWorkoutStretch => 'Esneme';

  @override
  String get storyWorkoutStrength => 'Kuvvet';

  @override
  String get storyWorkoutOther => 'Diğer antrenman';

  @override
  String get storyMealBreakfast => 'Kahvaltı';

  @override
  String get storyMealLunch => 'Öğle yemeği';

  @override
  String get storyMealDinner => 'Akşam yemeği';

  @override
  String get storyMealSnack => 'Ara öğün';

  @override
  String get storyBodyWeight => 'Kilo';

  @override
  String get storyBodyFat => 'Yağ oranı';

  @override
  String get storyBodyWaist => 'Bel';

  @override
  String get storyBodyHips => 'Kalça';

  @override
  String get storyBodyChest => 'Göğüs';

  @override
  String get storyBodyNeck => 'Boyun';

  @override
  String get storyVitalsPulse => 'Nabız';

  @override
  String get storyVitalsRestingPulse => 'Dinlenik nabız';

  @override
  String get storyVitalsPressure => 'Tansiyon';

  @override
  String get srcStateNotConnected => 'Bağlı değil';

  @override
  String get srcStateReading => 'Okunuyor…';

  @override
  String get srcStateOk => 'Okundu';

  @override
  String get srcStatePartial => 'Kısmen okundu: bazı türlere izin yok';

  @override
  String get srcStateRefused => 'Erişim reddedildi';

  @override
  String get srcStateRevoked => 'Erişim geri alındı';

  @override
  String get srcStateCancelled => 'İptal edildi';

  @override
  String get srcStateError => 'Okunamadı';

  @override
  String get srcStatePaused => 'Duraklatıldı';

  @override
  String get srcNeverRead => 'Henüz okunmadı';

  @override
  String srcLastRead(String time) {
    return 'Son okuma: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'Yeni $newCount · Önceden kaydedilen $known · Kontrol edilecek $conflicts · Okunamayan $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'Senin geri aldıkların: $count';
  }

  @override
  String get srcReadNow => 'Şimdi oku';

  @override
  String get srcPause => 'Duraklat';

  @override
  String get srcForget => 'Unut';

  @override
  String get storyTrackerExists =>
      'Bu adda bir ölçümün zaten var. Yeni bir şey eklenmez.';

  @override
  String get storyTrackerUnitDiffers =>
      'Bu addaki ölçümün başka bir birim kullanıyor. Birimi kontrol et.';

  @override
  String get storyTrackerUnchecked =>
      'Ölçümlerin şu an okunamadı, bu yüzden bu ölçüm henüz eklenemiyor.';

  @override
  String get storyTrackerLimit =>
      'Etkin ölçüm sayısının sınırına ulaştın. Yenisini eklemek için birini arşivle.';

  @override
  String storyBubbleExample(String text) {
    return 'Örnek, hiçbir şey kaydedilmez: $text';
  }

  @override
  String get storyBubbleClose => 'Öneriyi kapat';

  @override
  String get storyOriginTitle => 'Senin sözlerinden';

  @override
  String get storyOriginSaid => 'Senin sözlerinle';

  @override
  String get storyOriginFromSource => 'Bağlı bir kaynaktan';

  @override
  String get storyOriginInferred => 'Bazı değerleri uygulama doldurdu';

  @override
  String get storyOriginComputed => 'Uygulama diğer kayıtlardan oluşturdu';

  @override
  String get storyOriginUnconfirmed => 'Sorulmadan kaydedildi';

  @override
  String get storyRoutineStateDone => 'Yapıldı';

  @override
  String get storyRoutineStateSkipped => 'Atlandı';

  @override
  String get storyRoutineFreqDaily => 'Her gün';

  @override
  String get storyRoutineFreqWeekdays => 'Hafta içi';

  @override
  String get storyRoutineFreqDays => 'Belirli günler';

  @override
  String get storyRoutineMinutesRange =>
      'Dakika, 1 ile 1440 arasında tam sayı olmalı.';

  @override
  String get storyRoutineTimeNotATime => 'Bu bir saat değil.';

  @override
  String get storyRoutineDaysAsked => 'Hangi günler?';

  @override
  String get storyRoutineWhich =>
      'Hangi rutin? Seninkilerden hiçbiri bu sözlerle eşleşmedi.';

  @override
  String get stripSave => 'Kaydet';

  @override
  String get stripDrop => 'Vazgeç';

  @override
  String get stripFix => 'Düzelt';

  @override
  String get stripUndo => 'Geri al';

  @override
  String get stripSaveAgain => 'Yeniden kaydet';

  @override
  String get stripSaved => 'Kaydedildi';

  @override
  String get stripSavedWithoutAsking => 'Onay sorulmadan kaydedildi';

  @override
  String get stripDropped => 'Vazgeçildi, hiçbir şey kaydedilmedi';

  @override
  String get stripUndone => 'Geri alındı';

  @override
  String get stripRefused =>
      'Kaydedilmedi: bu değerler senin söylediğinden değil, talimatlardan geldi.';

  @override
  String get stripFailed =>
      'Henüz kaydedilmedi. Yeniden dene; iki kez kaydedilemez.';

  @override
  String get stripAsked => 'söylenmedi';

  @override
  String stripCheckField(String field) {
    return '$field alanını kontrol et';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'Başka yorum ($n/$m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'Zaten kayıtlı: $summary';
  }

  @override
  String get stripKeepExisting => 'Kayıtlı olan kalsın';

  @override
  String get stripKeepBoth => 'İkisi de kalsın';

  @override
  String get stripReplace => 'Yerine koy';

  @override
  String get stripCurrencyUnclear =>
      'Para birimi belli değil, bu yüzden kaydedilmedi.';

  @override
  String stripFromSource(String source) {
    return 'Kaynak: $source';
  }

  @override
  String get stripNoteDuplicate =>
      'Bu zaten bir kez kaydedildi; yeni bir şey kaydedilmedi.';

  @override
  String get stripNoteForeignOwner =>
      'Şu an başka bir hesap açık; hiçbir şey değişmedi.';

  @override
  String get stripNoteNoGate =>
      'Buradan kaydetme bu telefonda henüz hazır değil; hiçbir şey kaydedilmedi.';

  @override
  String get stripNoteInterfered =>
      'Bu kayıt kaydedildikten sonra değişti; geri alınmadı.';

  @override
  String get stripNoteExpired => 'Bunu burada geri almak için geç.';

  @override
  String get stripNoteRejected =>
      'Bir değer geçerli değil; hiçbir şey kaydedilmedi.';

  @override
  String get stripNoteNotUnderstood =>
      'Anlaşılmadı; bundan hiçbir şey kaydedilmedi.';

  @override
  String get stripKindExpense => 'Harcama';

  @override
  String get stripKindMeasure => 'Ölçüm';

  @override
  String get stripKindPerson => 'Kişi';

  @override
  String get stripFieldPersonName => 'Ad';

  @override
  String get stripFieldPersonCard => 'Hangi kişi?';

  @override
  String get stripPersonNew => 'Yeni bir kişi';

  @override
  String get stripFieldAmount => 'Tutar';

  @override
  String get stripFieldDay => 'Gün';

  @override
  String get stripFieldTime => 'Saat';

  @override
  String get stripFieldValue => 'Değer';

  @override
  String get stripFieldNote => 'Not';

  @override
  String get stripCurrency => 'Para birimi';

  @override
  String get stripInvalid => 'Bu geçerli bir değer değil.';

  @override
  String get stripFixCancel => 'İptal';

  @override
  String get stripFixDone => 'Tamam';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Geri alındı: $n kayıt kaldırıldı.',
      one: 'Geri alındı: 1 kayıt kaldırıldı.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'Yeniden gönder';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'Bu not kaydedilmiş olabilir (kaydedilirken uygulama kapandı): \"$text\". Kontrol et, sonra yeniden gönder ya da sil.';
  }

  @override
  String get stripKeepSeparately => 'Ayrı tut';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'Kural: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'Bu sözcükleri içeren kayıtlı işlem: $matching. Zaten bu kategoride olan: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'Başka kategoride, incelemen için olduğu gibi bırakılan: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'Bu kategori yalnız yeni işlemlere verilir; kayıtlı olanlar değişmez.';

  @override
  String get storyFinanceRuleNoPreview =>
      'Henüz kaydedilmedi: önce bu kuralın önizlemesine bak.';

  @override
  String get storyFinanceRuleConflict =>
      'Bu sözcükler zaten başka bir kategoriye gidiyor. Önce tek bir kural bırak.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'Bir mağaza ya da nottan bir sözcük yaz; her işleme uyan kural yapılmaz.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'Bütçe: $category · ayda $amount';
  }

  @override
  String get storyBudgetLimitOnly =>
      'Yalnız limit kaydedilir; harcaman kendi işlemlerinden hesaplanır.';

  @override
  String get storyBudgetMonthOnly =>
      'Bütçeler aylık tutulur. Aylık tutarı yaz; senin yerine çevrilmez.';

  @override
  String storyBudgetExists(String category) {
    return '$category için zaten bir bütçe var. Değiştir ya da koru; ikincisi açılmaz.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'Tasarruf hedefi: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'Yaşam hedeflerine değil, para hedeflerine kaydedilir.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'Bu hedef $currency olarak tutuluyor. Başka para birimiyle değişiklik yapılmaz, hiçbir şey çevrilmez.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name için zaten bir tasarruf hedefi var. Değiştir ya da koru; ikincisi oluşturulmaz.';
  }

  @override
  String get storyCategoryExists =>
      'Bu adda bir kategorin zaten var. Yeni bir şey eklenmez.';

  @override
  String get storyCategoryUnchecked =>
      'Kategorilerin şu an okunamadı, bu yüzden bu kategori henüz eklenemiyor.';

  @override
  String get storyCategoryLimit =>
      'Etkin kategori sayısının sınırına ulaştın. Yenisini eklemek için birini arşivle.';

  @override
  String get storyPlanCategoryNotFound =>
      'Bu adda bir kategorin yok. Plan yalnızca var olan bir kategoriye eklenir.';

  @override
  String get storyPlanUnchecked =>
      'Kategorilerin ve planların şu an okunamadı, bu yüzden bu plan henüz eklenemiyor.';

  @override
  String get storyPlanExists => 'Bu plan zaten var. Yeni bir şey eklenmez.';

  @override
  String get settingsDeleteNotDoneTitle => 'Hesap silme doğrulanmadı';

  @override
  String get settingsDeleteNotDoneBody =>
      'Sunucumuzdaki silme başarısız oldu ya da doğrulanamadı. Bu telefondaki kayıtların silinmedi; yalnız dış veri servisleri için kendin girdiğin anahtarlar kaldırıldı, kullanıyorsan onları yeniden ekle. Hesabın ve onun sunucumuzdaki verileri de büyük olasılıkla duruyor; bağlantı kopmadan ya da yanıt gelmeden önce sunucu onları tamamen ya da kısmen sildiyse gitmiş olabilirler. Biraz sonra yeniden dene. Yine olmazsa destek adresine yaz.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'Silme işlemi doğrulanamadı. Bu telefondaki verilerin duruyor: sunucumuz silmeyi doğrulamadan hiçbir şey silinmez ve bu hesapta oturumun açık kaldığı sürece uygulama bir sonraki açılışında bunu yeniden sorar. Yeniden dene. Dış veri servisleri için kendi girdiğin anahtarlar silinmiş olabilir.';

  @override
  String get ageGateEraseGuestData => 'Bu telefondaki verilerimi sil';

  @override
  String get guestEraseDialogTitle => 'Bu telefondaki verileri sil';

  @override
  String get guestEraseDialogIntro =>
      'Giriş yapmadın. Bir hesabın varsa, o kalır. Onu silmek için önce giriş yap. Kayıtların yalnızca bu telefonda. Onları silersen:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• Uygulamadaki bu telefonda duran kayıtların ve dış veri servisleri için kendi girdiğin anahtarlar silinir.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• Uygulamanın bu telefondaki kendi yedekleri de silinebilir.';

  @override
  String get guestEraseButton => 'Sil';

  @override
  String get guestErasedSnack => 'Bu telefondaki kayıtların silindi.';

  @override
  String get guestEraseFailedSnack =>
      'Silme tamamlanmadı. Verilerin bir kısmı silinmiş olabilir. Yeniden dene.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'Artık başka bir hesapla oturum açık; bu yüzden silme devam etmedi.';

  @override
  String get settingsDeleteStoppedBody =>
      'Hesabın sunucumuzdan silindi. Bu telefondaki kayıtlarının silinmesi ise tamamlanamadı; içlerinden biri okunamıyor olabilir. Önce yeniden dene. Yine takılırsa uygulamanın bu telefondaki her şeyini silebilirsin.';

  @override
  String get settingsEraseEverythingButton => 'Bu telefondaki her şeyi sil';

  @override
  String get settingsEraseEverythingIntro =>
      'Uygulamanın bu telefonda tuttuğu her şey silinir ve uygulama kurulumdan yeniden başlar. Telefondaki başka hiçbir şeye dokunulmaz.';

  @override
  String get settingsEraseEverythingOthers =>
      '• Varsa misafir alanının ve bu telefonda kullanılan diğer hesapların kayıtları da silinir. Yalnız bu telefonda duran kayıtlar geri getirilemez.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'Abonelik: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'Beklenen bir yenileme, ödeme değil: harcama sayılmaz.';

  @override
  String storySubscriptionExists(String name) {
    return '$name zaten kayıtlı. Tutarını ve gününü değiştir ya da koru; ikincisi oluşturulmaz.';
  }

  @override
  String get storySubscriptionNoDay =>
      'Ödeme günü söylenmedi; sen verene kadar boş kalır.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'Varlık: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'Bu senin söylediğin tutar. LifeOS piyasa fiyatı aramaz.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'Portföyün $currency ile tutuluyor. Tutarı $currency olarak ver; hiçbir şey çevrilmez.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name zaten portföyünde. Söylediğinle değiştir ya da koru; ikincisi oluşturulmaz.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'Yeni eşya: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name garantisi $date tarihine kadar';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name için hatırlatma: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'Hangi eşyan? Sen seçene kadar hiçbir şey kaydedilmez.';

  @override
  String get storyAssetNoThing =>
      'Eşyalarından hiçbiri uymuyor. Önce eşyayı ekle; hiçbir şey kaydedilmedi.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name için bu hatırlatma zaten var. Tarihini değiştir ya da koru; ikincisi oluşturulmaz.';
  }

  @override
  String get storyStudyTypeCourse => 'Kurs';

  @override
  String get storyStudyTypeBook => 'Kitap';

  @override
  String get storyStudyNameTooLong =>
      'Bu ad çok uzun. En fazla 80 karakter kullan.';

  @override
  String get srcErrSignRule =>
      'Bu ekstrenin çıkan parayı nasıl gösterdiğini seç: eksiyle mi artıyla mı.';

  @override
  String get srcErrCurrency => 'Bu ekstrenin para birimini seç.';

  @override
  String get srcErrEncrypted =>
      'Bu dosya parolayla korunuyor. Hiçbir şey okunmadı.';

  @override
  String get srcErrNotStatement =>
      'Bu dosya ekstre olarak okunamadı. Hiçbir şey değişmedi.';

  @override
  String get srcErrNoTextPdf =>
      'Bu PDF\'de metin yok, taranmış gibi görünüyor. Hiçbir şey okunmadı.';

  @override
  String get srcErrTooLarge => 'Bu dosya çok büyük. Hiçbir şey okunmadı.';

  @override
  String get srcErrAccount => 'Bu ekstrenin hangi hesaba ait olduğunu seç.';

  @override
  String get srcErrDateOrder =>
      'Bu ekstrede tarihlerin nasıl yazıldığını seç: önce gün mü önce ay mı.';

  @override
  String get storyTaskStateOpen => 'Yapılacak';

  @override
  String get storyTaskStateDone => 'Yapıldı';

  @override
  String get storyTaskDayPast =>
      'Bu gün, yazdığın günden önce. O günü ya da daha sonraki bir günü seç.';

  @override
  String get storyTaskDayWeek =>
      'Bu gün, söylediğin haftada değil. O haftadan bir gün seç.';

  @override
  String get storyTaskCloseOnly =>
      'Bu, yalnız açık görevlerinden birini bitiriyorsa kaydedilir.';

  @override
  String get recordsPdfButton => 'Okunabilir PDF oluştur';

  @override
  String get recordsPdfHint =>
      'Ya da tüm kayıtlarını okumak veya yazdırmak için tek bir PDF olarak al: türe ve güne göre gruplu, ücretsiz ve şifresiz.';

  @override
  String get recordsPdfExportRow =>
      'Tüm kayıtlarımın okunabilir PDF\'i (ücretsiz)';

  @override
  String get recordsPdfTitle => 'Kayıtlarım';

  @override
  String get recordsPdfFileIntro =>
      'Bu dosya LifeOS\'taki kendi kayıtlarını içerir. Şifreli değildir: güvenli bir yerde sakla.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'Oluşturulma: $date';
  }

  @override
  String get recordsPdfContents => 'İçindekiler';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '$count kayıt',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'Profil';

  @override
  String get recordsPdfGroupToday => 'Günler, notlar ve özetler';

  @override
  String get recordsPdfGroupRoutines => 'Rutinler ve alışkanlıklar';

  @override
  String get recordsPdfGroupGoals => 'Hedefler';

  @override
  String get recordsPdfGroupHealth => 'Sağlık';

  @override
  String get recordsPdfGroupNutrition => 'Beslenme';

  @override
  String get recordsPdfGroupEducation => 'Öğrenme';

  @override
  String get recordsPdfGroupFinance => 'Para';

  @override
  String get recordsPdfGroupBelongings => 'Eşyalar ve araçlar';

  @override
  String get recordsPdfGroupMemory => 'Hafıza';

  @override
  String get recordsPdfGroupRecords => 'Kayıtlar';

  @override
  String get recordsPdfGroupSettings => 'Ayarlar';

  @override
  String get recordsPdfGroupHistory => 'Geçmiş ve saklanan kopyalar';

  @override
  String get recordsPdfGroupOther => 'Diğer kayıtlar';

  @override
  String get recordsPdfNoDate => 'Tarih yok';

  @override
  String get recordsPdfDeleted => 'Silindi';

  @override
  String get recordsPdfNotInFile => 'bu dosyada yok';

  @override
  String get recordsPdfBinary => 'dosya içeriği (ZIP dışa aktarımında)';

  @override
  String get recordsPdfUnreadableValue => 'okunamadı (ZIP dışa aktarımında)';

  @override
  String get recordsPdfUnmapped =>
      'Bu türlerin henüz bir yeri yok; kayıtları \"Diğer kayıtlar\" altında:';

  @override
  String get recordsPdfIncomplete => 'Bu türler okunamadı ve bu dosyada yok:';

  @override
  String get recordsPdfYes => 'evet';

  @override
  String get recordsPdfNo => 'hayır';

  @override
  String get recordsPdfScriptNote =>
      'Bazı metinler bu PDF\'in çizemediği bir yazı sistemi kullanıyor. Okunabilir ZIP dışa aktarımı onları aynen içerir.';

  @override
  String searchTabRecords(int count) {
    return 'Geçmiş ($count)';
  }

  @override
  String get searchReadyTitle => 'Hazır görünümler';

  @override
  String get searchReadyWeek => 'Son 7 gün';

  @override
  String get searchReadyMoney => 'Finans, son 30 gün';

  @override
  String get searchReadyHealth => 'Sağlık, son 7 gün';

  @override
  String get searchRecordGone => 'Bu kayıt artık gösterilemiyor.';

  @override
  String get searchRecordRelated => 'İlgili kayıtlar';

  @override
  String get searchRecordOpenPlace => 'Kaydedildiği yerde aç';

  @override
  String searchAnswerTotal(String amount) {
    return 'Bu kayıtların toplamı: $amount';
  }

  @override
  String get storyHistoryOpen => 'Sözlerinden kaydedilenler';

  @override
  String get storyHistoryTitle => 'Sözlerinden kaydedilenler';

  @override
  String get storyHistoryEmpty => 'Sözlerinden henüz bir şey kaydedilmedi.';

  @override
  String get storyHistorySaved => 'Kaydedildi';

  @override
  String get storyHistoryChanged => 'Düzeltildi';

  @override
  String get storyHistoryDeleted => 'Silindi';

  @override
  String get storyHistoryCorrect => 'Düzelt';

  @override
  String get storyHistoryDeleteAsk =>
      'Bu kayıt silinsin mi? Hemen ardından geri alabilirsin.';

  @override
  String get storyHistoryDone => 'Tamam';

  @override
  String get storyHistoryNotDone =>
      'Bu değiştirilemedi. Hiçbir şey kaydedilmedi.';

  @override
  String get storyHistoryUndoLate =>
      'O zamandan beri yeniden değişti. Hiçbir şey geri alınmadı.';

  @override
  String get storyHistoryAmount => 'Tutar';

  @override
  String get storyHistoryNote => 'Not';

  @override
  String get storyHistoryWords => 'Ya da düzeltmeyi yaz';

  @override
  String get storyHistoryValueOther => 'Bir ayrıntı daha kayıtlı';

  @override
  String get sickDayMark => 'Bugün hastayım';

  @override
  String get sickDayMarked => 'Bugünü hasta günü olarak işaretledin.';

  @override
  String get sickDayUnmark => 'İşareti kaldır';

  @override
  String get sickDayAsk =>
      'Bunlardan ertelemek istediğin var mı? Sen söylemeden hiçbir şey ertelenmez.';

  @override
  String get sickDayHow =>
      'Görevler ve programlar yarına kalır. Rutinler yalnız bugün atlanır.';

  @override
  String get sickDayPutOff => 'Seçilenleri ertele';

  @override
  String get sickDayKeep => 'Hepsi kalsın';

  @override
  String sickDayCount(int count) {
    return 'Bugün ertelenen: $count';
  }

  @override
  String get sickDayNotAll => 'Hepsi ertelenemedi. Kalanlar hâlâ burada.';

  @override
  String get storyTasksOpen => 'Yapılacak';

  @override
  String get storyTasksDone => 'Bugün yapılanlar';

  @override
  String get storyTasksLater => 'Sonraki günler';

  @override
  String get assistantSaveSettingTitle => 'Siri kaydedebilir';

  @override
  String get assistantSaveSettingSub =>
      'Siri\'ye söylediklerin sohbet kutusuna gelir. Senin onayın olmadan hiçbir şey kaydedilmez.';

  @override
  String get assistantMemorySettingTitle => 'Siri hafızana sorabilir';

  @override
  String get assistantMemorySettingSub =>
      'Uygulamayı sorduğun soruyla açar. Yanıt yalnız kendi kayıtlarından, kaynaklarıyla gelir; telefon kilitliyken hiç gelmez.';

  @override
  String get periodAiAsk => 'Öne çıkanları yapay zekâ seçsin';

  @override
  String get periodAiLabel =>
      'Yapay zekâ seçti · her sayı kayıtlarından hesaplandı';

  @override
  String get periodAiNothing =>
      'Burada kanıtıyla gösterilebilecek bir şey yok.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, kayıt sayısı: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: toplam $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: ortalama $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: en düşük $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: en yüksek $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
      one: '1 kayıt',
    );
    return 'Kaynaklar: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'İşlemler';

  @override
  String get lifeTextFinUpcomingTitle => 'Yaklaşan ödemeler';

  @override
  String get lifeTextFinTxDetailTitle => 'İşlem';

  @override
  String get lifeTextFinLoadError => 'Yüklenemedi.';

  @override
  String get lifeTextFinSectionsLabel => 'Bölümler';

  @override
  String get lifeTextFinRulesRow => 'Kategori kuralları';

  @override
  String get lifeTextFinCashflowRow => 'Nakit akışı';

  @override
  String get lifeTextFinRemaining => 'Kalan';

  @override
  String get lifeTextFinOver => 'Aşım';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · kalan';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'Geçen ay, aynı gün';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ Geçen aya göre $amount daha az harcadın';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ Geçen aya göre $amount daha fazla harcadın';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'Bu ay henüz işlem yok.';

  @override
  String get lifeTextFinDueTitle => 'Vadesi gelenler';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title deftere işlendi.';
  }

  @override
  String get lifeTextFinGoalsSection => 'Tasarruf ve yatırım hedefleri';

  @override
  String get lifeTextFinNoGoals => 'Henüz hedef yok.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'Geçen ay · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'Hafta sonu yansıması';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'Bu hafta $total harcadın; en büyük pay $top.';
  }

  @override
  String get lifeTextFinYesterday => 'Dün';

  @override
  String get lifeTextFinNoTxToday => 'Bugün henüz işlem yok.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'Yaklaşan ödemeler · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'Bu ay yaklaşan ödeme yok.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · kalan ödemeler';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ödeme',
      one: '1 ödeme',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'Vadesi gelen';

  @override
  String get lifeTextFinNoPayments => 'Henüz ödeme yok.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'Gelir $income · kalan $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'Bu ayda henüz işlem yok.';

  @override
  String get lifeTextFinBudgetImpact => 'Bütçeye etkisi';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'Bu ay $amount kaldı';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '$amount aşıldı';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month bütçesi';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '/ $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '%$pct harcandı · ayın $day. günü (%$dayPct)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat bütçesi $amount aşıldı.';
  }

  @override
  String get lifeTextFinNoBudgets => 'Henüz bütçe yok.';

  @override
  String get lifeTextFinMethodFlat => 'Sabit limit';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'Bütçe yöntemi';

  @override
  String get lifeTextFinNoIncomeNote =>
      'Bu ay gelir kaydı yok; hedef hesaplanamıyor.';

  @override
  String get lifeTextFinAllAssigned =>
      'Gelirin tamamı kategorilere dağıtılmış.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'Dağıtılmamış: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'Gelirden fazla dağıtılmış: $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ %$pct · $amount aşıldı';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '%$pct';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return '$n. hf';
  }

  @override
  String get lifeTextFinTopMerchants => 'En çok';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alışveriş',
      one: '1 alışveriş',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat haftalık harcama grafiği';
  }

  @override
  String get lifeTextFinNoCategoryTx => 'Bu kategoride bu ay işlem yok.';

  @override
  String get lifeTextFinTotalGoalProgress => 'Toplam hedef ilerlemesi';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hedefin ortalaması',
      one: '1 hedefin ortalaması',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'Hedefe ulaşıldı.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'Bu hızla $when civarında tamam';
  }

  @override
  String get lifeTextFinEtaNone => 'Aylık katkı yok; tahmin yapılamıyor.';

  @override
  String get lifeTextFinEstimatedEnd => 'Tahmini bitiş';

  @override
  String get lifeTextFinTargetDate => 'Hedef tarihi';

  @override
  String get lifeTextFinNeededPerMonth =>
      'Hedef tarihine yetişmek için gereken aylık tutar';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n varlık',
      one: '1 varlık',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'Dağılım';

  @override
  String get lifeTextFinHoldings => 'Varlıklar';

  @override
  String get lifeTextFinNoAssets => 'Henüz varlık yok.';

  @override
  String get lifeTextFinShare => 'Portföydeki payı';

  @override
  String get lifeTextFinQuantity => 'Miktar';

  @override
  String get lifeTextFinAvgCost => 'Ortalama maliyet';

  @override
  String get lifeTextFinTotalCost => 'Toplam maliyet';

  @override
  String get lifeTextFinVsCost => 'Maliyete göre';

  @override
  String get lifeTextFinPricesDelayed => 'Fiyatlar gecikmeli olabilir.';

  @override
  String get lifeTextFinValuesUserEntered =>
      'Değerler senin girdiğin bilgilere dayanır.';

  @override
  String get lifeTextFinMonthlyTotal => 'Aylık toplam (yaklaşık)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n abonelik · yılda ≈ $yearly',
      one: '1 abonelik · yılda ≈ $yearly',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'Henüz abonelik yok.';

  @override
  String get lifeTextFinDueBadge => 'Vadesi geldi';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'sonraki: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/ay';

  @override
  String get lifeTextFinPerYear => '/yıl';

  @override
  String get lifeTextFinanceRecordTitle => 'Finans kaydı';

  @override
  String get lifeTextFinanceRecordTag => 'Nasıl eklenir';

  @override
  String get lifeTextFinanceRecordHow =>
      'Harcamanı ya da gelirini sohbete yaz, örneğin “Markette 640 ₺ harcadım”. Fişin fotoğrafını sohbetteki + düğmesinden ekleyebilirsin.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'Tamamlanmamış kayıtlar';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'Önceki bir kayıt tamamlanmamış olabilir. Devam ederek kaydı tamamla.';

  @override
  String get lifeTextFinanceRecordResume => 'Kaydı tamamla';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'Kategori kuralları';

  @override
  String get lifeTextFinanceRulesIntro =>
      'Bir işlem bir kurala uyarsa kendiliğinden o kategoriye girer. Kurallara sırayla bakılır; ilk eşleşen kazanır.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total kuralın $active tanesi etkin',
      one: '1 kuralın $active tanesi etkin',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'Henüz kural yok.';

  @override
  String get lifeTextFinanceRulesOpContains => 'içeriyorsa';

  @override
  String get lifeTextFinanceRulesOpEquals => 'eşitse';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'ile başlıyorsa';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'kategoriyi temizler';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'öncelik $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'Nakit akışı';

  @override
  String get lifeTextCashflowBeta => 'Deneme';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'Haftalık çıkış';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return '$n. hf';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'Haftalık tahmini çıkış sütun grafiği. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'Tahmini çıkış en çok $week. haftada: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'Varlıkların';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n yaklaşan görev',
      one: '1 yaklaşan görev',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'Yaklaşan görev yok';

  @override
  String get lifeTextAssetsEmptyNeutral => 'Henüz varlık yok.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n görev',
      one: '1 görev',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'Satın alma';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'Satın alma tutarı';

  @override
  String get lifeTextAssetsKvWarranty => 'Garanti bitişi';

  @override
  String get lifeTextAssetsKvSerial => 'Seri no';

  @override
  String get lifeTextAssetsKvMileage => 'Kilometre';

  @override
  String get lifeTextAssetsInFinance => 'Finans\'a işlendi';

  @override
  String get lifeTextAssetsNotFound => 'Varlık bulunamadı.';

  @override
  String get lifeTextAssetsGateTitle => 'Varlık ekleme ve düzenleme';

  @override
  String get lifeTextAssetsGateBody =>
      'Varlıklar bu ekrandan eklenip düzenlenmez. Varlıklarını burada görürsün; bir şey sormak istersen sohbete geçebilirsin.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'Günlük hizalama · bugün';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'Bugünkü kayıtlar';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'Bugün için kayıt yok.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kayıt',
      one: '1 kayıt',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sonuç',
      one: '1 sonuç',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'Kayıtların hangi türde tutulduğu.';

  @override
  String get lifeTextCatEmpty => 'Henüz kategori yok.';

  @override
  String get lifeTextCatNoMatch => 'Eşleşen kategori yok.';

  @override
  String get lifeTextCatLoadFailed => 'Kategoriler yüklenemedi.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kategori',
      one: '1 kategori',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'Kategori bulunamadı.';

  @override
  String get lifeTextCatDelete => 'Kategoriyi sil';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d gün';
  }

  @override
  String get lifeTextArchivedIntro =>
      'Arşivdeki kategoriler gizlenir, geçmiş kayıtları durur.';

  @override
  String get lifeTextArchivedEmpty => 'Arşivde kategori yok.';

  @override
  String get lifeTextTrkIntro => 'Takip ettiklerin ve hedeflerin.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'Sabitlenenler · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'Seçenekler';

  @override
  String get lifeTextTrkDeletedTitle => 'Silinmiş kayıtlar';

  @override
  String get lifeTextTrkDeletedEmpty => 'Silinmiş kayıt yok.';

  @override
  String get lifeTextTrkTarget => 'Hedef';

  @override
  String get lifeTextTrkLoadFailed => 'Kayıtlar yüklenemedi.';

  @override
  String get lifeTextEduWeekLabel => 'Bu hafta · çalışma';

  @override
  String get lifeTextEduWeekChartLabel =>
      'Son 7 gün · günlük çalışma dakikaları';

  @override
  String get lifeTextEduWeekHint =>
      'Çalışma kaydı oldukça haftalık toplamın ve günlük dağılımın burada oluşur.';

  @override
  String get lifeTextEduTodayTitle => 'Bugünün çalışması';

  @override
  String get lifeTextEduTodayEmpty => 'Bugün için çalışma kaydı yok.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'Bugün toplam $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'Eğitim araçları';

  @override
  String get lifeTextEduNavPlan => 'Haftalık plan';

  @override
  String get lifeTextEduNavAnalytics => 'Analiz';

  @override
  String get lifeTextEduLoadError => 'Veriler okunamadı.';

  @override
  String get lifeTextEduCoursesEmpty => 'Henüz kayıtlı kurs yok.';

  @override
  String get lifeTextEduBooksEmpty => 'Henüz kayıtlı kitap yok.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Devam eden · $n kurs',
      one: 'Devam eden · 1 kurs',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Okunan · $n kitap',
      one: 'Okunan · 1 kitap',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'Online kurs';

  @override
  String get lifeTextEduTypeSelfStudy => 'Kendi çalışmam';

  @override
  String get lifeTextEduFocusNoCourses =>
      'Odak süresinin yazılacağı bir konu yok. Sohbette bir konu adıyla çalışma kaydı ekleyince burada seçebilirsin.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$done / $total tur tamamlandı';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'Haftalık plan';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kursta planlanan çalışma',
      one: '1 kursta planlanan çalışma',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'Kayıtlı haftalık plan yok.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return 'Planlanan $planned, çalışılan $done';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done çalışıldı · hafta için plan yok';
  }

  @override
  String get lifeTextEduReviewStudied => 'Çalışma';

  @override
  String get lifeTextEduReviewSubjects => 'Konulara göre';

  @override
  String get lifeTextEduReviewEmpty => 'Bu hafta çalışma kaydı yok.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ Hedefe ulaşıldı';

  @override
  String get lifeTextEduSubjectLow => '↓ Hedefin yarısının altında';

  @override
  String get lifeTextEduSubjectOnTrack => '→ Yolunda';

  @override
  String get lifeTextEduAnalyticsTitle => 'Eğitim analizi';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'Son 30 gün · çalışma';

  @override
  String get lifeTextEduAnalyticsByWeekday => 'Güne göre ortalama (dakika)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'Haftanın gününe göre ortalama çalışma dakikası. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'En çok çalıştığın gün $day; günde ortalama $minutes dk.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'Konu dağılımı';

  @override
  String get lifeTextEduAnalyticsEmpty => 'Son 30 günde çalışma kaydı yok.';

  @override
  String get lifeTextEduHistoryHeatmap => 'Süreklilik haritası';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'Son 90 günde $days gün çalışıldı; en yoğun gün $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'Son haftalar';

  @override
  String get lifeTextEduHistoryRecentDays => 'Son çalışılan günler';

  @override
  String get lifeTextEduHistoryYesterday => 'Dün';

  @override
  String get lifeTextEduHistoryEmpty => 'Henüz çalışma kaydı yok.';

  @override
  String get lifeTextEduRoutineTitle => 'Haftalık rutin';

  @override
  String get lifeTextEduRoutineNone => 'Kayıtlı haftalık rutin şablonu yok.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'Bu gün için blok yok.';

  @override
  String get lifeTextStudyChatAdd => 'Sohbette çalışma kaydı ekle';

  @override
  String get lifeTextProgramDaysSection => 'Günler';

  @override
  String get lifeTextProgramLoadFailed => 'Program yüklenemedi.';

  @override
  String get lifeTextProgramNoneTitle => 'Henüz program yok';

  @override
  String get lifeTextProgramNoneNote => 'Kullanılabilir program bulunamadı.';

  @override
  String get lifeTextProgramChatNote =>
      'Programlar hakkında sohbette soru sorabilirsin.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'Gün $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total gün tamamlandı',
      one: '$done/1 gün tamamlandı',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'Gün $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'Hafta $week · Mektubun';
  }

  @override
  String get lifeTextProgramStart => 'Programa başla';

  @override
  String get lifeTextProgramStartedTag => 'Başladı';

  @override
  String get lifeTextProgramAbandon => 'Programı bırak';

  @override
  String get lifeTextProgramTodayDone => 'Bugün tamamlandı';

  @override
  String get lifeTextProgramFinishedTag => 'Tamamlandı';

  @override
  String get lifeTextProgramStatusPending => 'bekliyor';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '“$name” başladı.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '“$name” devam ediyor.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '“$name” duraklatıldı. İstediğin zaman devam edebilirsin.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '“$name” yeniden başladı.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '“$name” durduruldu.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'Gün $day tamamlandı.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day. gün tamamlandı · $count rutin eklendi.',
      one: '$day. gün tamamlandı · 1 rutin eklendi.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'Program bırakılsın mı?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name” durdurulacak. İlerlemen kayıtlı kalır, yeniden başlayabilirsin.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'Bırak';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name” duraklatıldı. Devam ettiğinde kaldığın günden sürer.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'Program bitti. Sorularını sohbette sorabilirsin.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed gün atladın',
      one: '1 gün atladın',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hedef',
      one: '1 hedef',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return 'aylık $monthly katkı';
  }

  @override
  String get lifeTextAssetsNearestToday => 'en yakını bugün';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en yakını $days gün sonra',
      one: 'en yakını 1 gün sonra',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'Tümü';

  @override
  String get lifeTextFinTypeTransfer => 'Aktarım';

  @override
  String get lifeTextFinMethodZero => 'Sıfır tabanlı';

  @override
  String get lifeTextFinanceRecordRetry => 'Yeniden dene';

  @override
  String get lifeTextFinanceRulesOn => 'Etkin';

  @override
  String get lifeTextAssetsDetailInfo => 'Bilgiler';

  @override
  String get lifeTextCatStateArchived => 'Arşivde';

  @override
  String get lifeTextCatEntryCount => 'Kayıt sayısı';

  @override
  String get lifeTextTrkArchived => 'Arşivde';

  @override
  String get lifeTextTrkEmptyArchived => 'Arşivde ölçüm yok.';

  @override
  String get lifeTextTrkNoTarget => 'Hedef yok';

  @override
  String get lifeTextEduRetry => 'Yeniden dene';

  @override
  String get lifeTextEduOngoing => 'Devam edenler';

  @override
  String get lifeTextEduFinished => 'Tamamlananlar';

  @override
  String get lifeTextEduPlanCoursesLabel => 'Kurslar';

  @override
  String get lifeTextEduReviewPlanned => 'Plan';

  @override
  String get lifeTextEduAnalyticsStreak => 'Seri';

  @override
  String get lifeTextProgramActiveSection => 'Sürdürdüklerin';

  @override
  String get crisisBodyOfficial =>
      'Bunu yazdığın için teşekkürler. LifeOS acil bir durumda yardım edemez ve bu metin yapay zekâya gönderilmedi. Şu anda tehlikedeysen bulunduğun yerin acil numarasını ara.';

  @override
  String get crisisNoCheckedLine =>
      'Ülken için burada denetlenmiş bir yardım hattı yok. Bulunduğun yerin acil numarası her zaman yardım eder.';

  @override
  String crisisCallLine(String name, String number) {
    return '$name hattını ara: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'Kaynak: $host, okunduğu gün $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'Acil numara: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'Ortalama: $value · kayıt: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'En düşük: $low · en yüksek: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'Toplam: $value';
  }

  @override
  String get searchHealthNote =>
      'Yalnız kendi kayıtların, toplanmış hâli. Bu tıbbi bir değerlendirme değildir.';

  @override
  String crisisLinesCountry(String country) {
    return 'Bu numaralar, mobil ağa ya da saat dilimine göre bu telefonun bulunduğu tahmin edilen ülke ($country) içindir. Başka bir yerdeysen oradaki acil numarayı ara.';
  }

  @override
  String get imageTextEntry => 'Fotoğraftan metin oku';

  @override
  String get imageTextTitle => 'Fotoğraftaki metin';

  @override
  String get imageTextIntro =>
      'Fotoğraf bu telefonda okunur. Hiçbir yere gönderilmez ve bu ekrandan çıkınca silinir. Metni kendin gönderene kadar hiçbir şey kaydedilmez.';

  @override
  String get imageTextUnavailable =>
      'Bu telefon fotoğraftaki metni henüz okuyamıyor. Metni yazarak girebilirsin.';

  @override
  String get imageTextLatinOnly =>
      'Bu telefonda yalnız Latin harfleri (A, B, C) okunur. Başka yazılar yanlış harflerle çıkabilir.';

  @override
  String get imageTextOtherLetters =>
      'Bu telefonda fotoğraftan yalnız Latin harfleri (A, B, C) okunabiliyor, dilinin harfleri okunamıyor. Metni yazarak girebilirsin.';

  @override
  String get imageTextFromGallery => 'Fotoğraf seç';

  @override
  String get imageTextFromCamera => 'Fotoğraf çek';

  @override
  String get imageTextCropHint =>
      'Yalnız bir bölümü okumak için fotoğrafın üzerinde sürükle.';

  @override
  String get imageTextReadPart => 'Bu bölümü oku';

  @override
  String get imageTextWholePhoto => 'Tüm fotoğraf';

  @override
  String get imageTextNothingFound =>
      'Burada metin bulunamadı. Başka bir bölümü ya da başka bir fotoğrafı dene.';

  @override
  String get imageTextFailed => 'Bu fotoğraf okunamadı. Başka bir tane dene.';

  @override
  String get imageTextCheckFigures =>
      'İşaretli satırlara bak: okuma hataları en çok sayılarda olur. Her satırı düzeltebilirsin.';

  @override
  String get imageTextUse => 'Bu metni kullan';

  @override
  String get srcImportTitle => 'Başka bir uygulamadan getir';

  @override
  String get srcImportAsk => 'Bu dosya hangi uygulamadan?';

  @override
  String get srcImportAskOther => 'Hiçbiri';

  @override
  String get srcImportHabits =>
      'Her alışkanlık hangi rutinin? Rutini seçilmeyen alışkanlık getirilmez.';

  @override
  String get srcImportMoods =>
      'Bu etiketlerin her biri hangi ruh hâli? Ruh hâli seçilmeyen etiket getirilmez.';

  @override
  String get srcImportSkip => 'Getirilmesin';

  @override
  String get srcImportShowPreview => 'Önizlemeyi göster';

  @override
  String get srcImportPreviewNote =>
      'Sen evet diyene kadar hiçbir şey kaydedilmez.';

  @override
  String srcImportToAdd(int count) {
    return 'Eklenecek: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'Zaten var: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'Zaten olabilir, olduğu gibi bırakıldı: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'Ekler sayıldı, getirilmedi: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'Alınmadı: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'Evet, kaydet ($count)';
  }

  @override
  String get srcImportNothingNew => 'Eklenecek yeni bir şey yok.';

  @override
  String srcImportSaved(int count) {
    return 'Kaydedildi: $count';
  }

  @override
  String get srcImportUndo => 'Bu getirmenin tamamını geri al';

  @override
  String srcImportUndone(int count) {
    return 'Geri alındı: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'Getirmeden sonra değiştiği için korundu: $count';
  }

  @override
  String get srcImportOtherOwner => 'Hesap değişti. Hiçbir şey kaydedilmedi.';

  @override
  String get srcImportFileError =>
      'Bu dosya okunamadı. Hiçbir şey kaydedilmedi.';

  @override
  String get srcImportTooLarge =>
      'Bu dosya getirmek için çok büyük. Hiçbir şey kaydedilmedi.';

  @override
  String get srcImportReasonDate => 'tarih okunamadı';

  @override
  String get srcImportReasonMood => 'ruh hâli bilinmiyor';

  @override
  String get srcImportReasonValue => 'değer bilinmiyor';

  @override
  String get srcImportReasonPeriod => 'tarih getirilebilecek aralığın dışında';

  @override
  String get srcImportReasonNoTarget =>
      'kaydedilecek yer yok (rutin seçilmedi ya da yazı yok)';

  @override
  String get srcImportReasonEarlierMood => 'aynı günün daha önceki ruh hâli';

  @override
  String get srcImportReasonNotMarked => 'uygulama doldurmuş, sen değil';

  @override
  String get srcImportReasonMissed => 'yapılmadı diye işaretli';

  @override
  String get srcImportReasonOther => 'okunabilir biçimde değil';

  @override
  String get srcImportReasonSameDay => 'aynı günün başka bir işareti';

  @override
  String srcImportNotSaved(int count) {
    return 'Kaydedilmedi: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'Kaydetme bir hatayla durdu. Kaydedilenler kalır; görmek için dosyayı yeniden aç.';

  @override
  String get srcImportUndoStopped =>
      'Geri alma bir hatayla durdu. Yeniden dene.';

  @override
  String get srcImportUndoOtherOwner =>
      'Hesap değişti. Hiçbir şey geri alınmadı.';

  @override
  String get srcImportNothingUndone => 'Geri alınacak bir şey yoktu.';

  @override
  String srcImportUndoOpen(int count) {
    return 'Henüz geri alınmadı: $count. Geri almayı yeniden dene.';
  }

  @override
  String get srcStatementName => 'Banka veya kart ekstresi';

  @override
  String get srcStatementAccount => 'Hesap adı';

  @override
  String get srcStatementAccountHint =>
      'Bu hesap için her seferinde aynı adı kullan; böylece hareketleri her dosyada tanınır.';

  @override
  String get srcStatementSignMinus => 'Çıkan parada eksi var';

  @override
  String get srcStatementSignPlus => 'Çıkan parada artı var ya da işaret yok';

  @override
  String get srcStatementSignAllIn => 'Çıkan para yok, hepsi gelen para';

  @override
  String get srcStatementDayFirst => 'Önce gün';

  @override
  String get srcStatementMonthFirst => 'Önce ay';

  @override
  String get srcStatementDecimal => 'Bu dosyada ondalıklar nasıl yazılıyor?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'Giren: $income · Çıkan: $expense';
  }

  @override
  String get srcStatementCheck =>
      'Evet demeden önce tutarları ve işaretleri kontrol et.';

  @override
  String get srcStatementMaybe =>
      'Bunlar kayıtlarında zaten olabilir. Kayıtlı olan kalır; yalnız başka bir hareketse “İkisi de kalsın”ı seç.';

  @override
  String get srcImportReasonCurrency =>
      'finans profilinden farklı bir para biriminde';

  @override
  String get srcImportReasonTransfer => 'kendi hesapların arasında aktarım';

  @override
  String get srcMonarchNote =>
      'Kendi hesapların arasındaki aktarımlar, Monarch\'ın İngilizce kategori adlarını taşıyorsa dışarıda bırakılır.';

  @override
  String get affordTitle => 'Bunu karşılayabilir miyim?';

  @override
  String get affordIntro =>
      'Son üç tam ayın kendi para kayıtların, yazdığın fiyatın yanında. Bu bir finansal tavsiye değildir; kararı sen verirsin.';

  @override
  String get affordPriceLabel => 'Fiyat';

  @override
  String affordPriceLine(String price) {
    return 'Yazdığın fiyat: $price';
  }

  @override
  String get affordPriceInvalid => '120 ya da 120,50 gibi bir tutar yaz.';

  @override
  String get affordMoneyIn => 'Gelen para';

  @override
  String get affordMoneyOut => 'Giden para';

  @override
  String get affordNoRecords => 'kayıt yok';

  @override
  String get affordNothing =>
      'Kayıtlarında son üç tam aya ait gösterilebilecek para kaydı yok ya da finans alanı kapalı.';

  @override
  String get weeklySupportTitle => 'Hafta hafta izlediklerin';

  @override
  String get weeklySupportIntro =>
      'Seçtiğin her şey için son iki tam haftanın kendi kayıtların yan yana. Hedef yok, tavsiye yok; ne yapacağına sen karar verirsin.';

  @override
  String get weeklySupportNoneChosen =>
      'Her hafta neyi izlemek istediğini seç.';

  @override
  String get weeklySupportNothing => 'Bu haftada gösterilecek kayıt yok.';

  @override
  String get weeklySupportChoose => 'Neyi izleyeceğini seç';

  @override
  String get experimentTitle => 'Kendi deneyin';

  @override
  String get experimentIntro =>
      'Kaydettiğin bir şeyi ve ölçtüğün bir şeyi seç. Uygulama ilkinin olduğu günleri diğer günlerin yanına koyar; yalnız kendi kayıtlarından, bu telefonda.';

  @override
  String get experimentStart => 'Deney başlat';

  @override
  String get experimentConditionLabel => 'Olan günler';

  @override
  String get experimentOutcomeLabel => 'Bakılacak';

  @override
  String get experimentConsent =>
      'Bugünden itibaren uygulama bu telefondaki sağlık kayıtlarını okur ve bu ikisini yan yana koyar. Hiçbir şey telefondan çıkmaz. Bu bir neden göstermez ve tıbbi tavsiye değildir. İstediğin an durdurabilirsin; o zaman deneyden hiçbir şey saklanmaz.';

  @override
  String get experimentAgree => 'Kabul ediyorum';

  @override
  String experimentDaysWith(String thing) {
    return '$thing olan günler';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '$thing olmayan günler';
  }

  @override
  String get experimentNoCause =>
      'Bu bir neden göstermez: yalnız kendi kayıtların yan yana.';

  @override
  String get experimentStop => 'Deneyi durdur';

  @override
  String get experimentTooEarly =>
      'Başlangıçtan bu yana henüz tam bir gün geçmedi.';

  @override
  String get experimentNothing => 'Bu günler için gösterilecek kayıt yok.';

  @override
  String get decisionNotWhole =>
      'Burada gösterilmiyor: bu kayıtlar kapalı ya da tamamı okunamıyor.';

  @override
  String get stripKindAsset => 'Eşyaların';

  @override
  String get stripKindTracker => 'Yeni ölçüm';

  @override
  String get stripKindCategory => 'Yeni kategori';

  @override
  String get stripKindPlan => 'Plan';

  @override
  String get stripKindFinanceRule => 'Kategori kuralı';

  @override
  String get stripKindBudget => 'Bütçe';

  @override
  String get stripKindFinanceGoal => 'Tasarruf hedefi';

  @override
  String get stripKindSubscription => 'Abonelik';

  @override
  String get stripKindPortfolio => 'Varlık';

  @override
  String get stripKindStudy => 'Çalışma';

  @override
  String get stripKindWorkout => 'Antrenman';

  @override
  String get stripKindMeal => 'Öğün';

  @override
  String get stripKindBody => 'Vücut ölçüsü';

  @override
  String get stripKindVitals => 'Nabız ve tansiyon';

  @override
  String get stripKindTask => 'Görev';

  @override
  String get stripKindRoutine => 'Rutin';

  @override
  String get stripKindLifePlan => 'Yaşam planı';

  @override
  String get stripKindLifePlanProgress => 'Plan ilerlemesi';

  @override
  String get stripKindHabitCheck => 'Alışkanlık';

  @override
  String get stripKindJournal => 'Günlük';

  @override
  String get stripKindOther => 'Kayıt';

  @override
  String get stripFieldEntity => 'Bağlantı';

  @override
  String get stripFieldName => 'Ad';

  @override
  String get stripFieldTitle => 'Başlık';

  @override
  String get stripFieldCategory => 'Kategori';

  @override
  String get stripFieldPeriod => 'Dönem';

  @override
  String get stripFieldNextCharge => 'Sonraki ödeme';

  @override
  String get stripFieldPattern => 'Nottaki sözcükler';

  @override
  String get stripFieldType => 'Tür';

  @override
  String get stripFieldQuantity => 'Miktar';

  @override
  String get stripFieldAmountTold => 'Söylediğin tutar';

  @override
  String get stripFieldRole => 'Tutar şu';

  @override
  String get stripFieldThing => 'Eşya';

  @override
  String get stripFieldThingKind => 'Eşya türü';

  @override
  String get stripFieldBoughtOn => 'Alış günü';

  @override
  String get stripFieldWarranty => 'Garanti bitişi';

  @override
  String get stripFieldReminder => 'Hatırlatma';

  @override
  String get stripFieldDue => 'Zamanı';

  @override
  String get stripFieldKm => 'Kilometrede';

  @override
  String get stripFieldCadence => 'Ne sıklıkla';

  @override
  String get stripFieldTarget => 'Hedef';

  @override
  String get stripFieldUnit => 'Birim';

  @override
  String get stripFieldMinutes => 'Dakika';

  @override
  String get stripFieldFoods => 'Yiyecekler';

  @override
  String get stripFieldCalories => 'Kalori';

  @override
  String get stripFieldGrams => 'Gram';

  @override
  String get stripFieldMeal => 'Öğün';

  @override
  String get stripFieldMetric => 'Ölçüm';

  @override
  String get stripFieldLower => 'Küçük değer';

  @override
  String get stripFieldUpper => 'Büyük değer';

  @override
  String get stripFieldActivity => 'Etkinlik';

  @override
  String get stripFieldState => 'Durum';

  @override
  String get stripFieldCloses => 'Kapattığı görev';

  @override
  String get stripFieldRoutine => 'Rutin';

  @override
  String get stripFieldDays => 'Günler';

  @override
  String get stripFieldHorizon => 'Ufuk';

  @override
  String get stripFieldPlan => 'Plan';

  @override
  String get stripFieldPercent => 'İlerleme';

  @override
  String get stripFieldText => 'Metin';

  @override
  String get stripFieldPreview => 'Önizleme';

  @override
  String get stripFieldCourse => 'Kurs ya da kitap';

  @override
  String get stripFieldOther => 'Ayrıntı';

  @override
  String get stripEntityNone => 'Hiçbiri';

  @override
  String get stripEntityChoose =>
      'Bu ad birden fazla kaydında var. Birini seç ya da hiçbirini.';

  @override
  String get stripValueUnreadable => 'belirsiz';

  @override
  String get stripPeriodQuarterly => 'Üç ayda bir';

  @override
  String get stripPortfolioTypeStock => 'Hisse senedi';

  @override
  String get stripPortfolioTypeCrypto => 'Kripto';

  @override
  String get stripPortfolioTypeGold => 'Altın';

  @override
  String get stripPortfolioRoleUnit => 'Birinin fiyatı';

  @override
  String get stripPortfolioRoleTotal => 'Toplam ödenen';

  @override
  String get stripPortfolioRoleValue => 'Söylediğin güncel değer';

  @override
  String stripProblemAsked(String field) {
    return '$field henüz söylenmedi. Vermek için dokun.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field bir gün değil. Bir gün seç.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field bugünden sonra. Bugünü ya da daha önceki bir günü seç.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field bugünden sonra olmalı.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field çok uzun. Kısalt.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field sıfırdan büyük olmalı.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field kaydedilebilecek değerlerin dışında. Kontrol et.';
  }

  @override
  String get stripProblemMoodRange => 'Ruh hâli 1 ile 5 arasında tam sayıdır.';

  @override
  String stripProblemUnit(String field) {
    return '$field birimi uymuyor. Kontrol et.';
  }

  @override
  String stripProblemChoose(String field) {
    return '$field seç.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field sözlerinde bulunamadı. Kontrol et.';
  }

  @override
  String get stripProblemPressureOrder =>
      'Küçük değer büyük değerden düşük olmalı.';

  @override
  String get stripAlreadySavedThatDay =>
      'O gün buna benzer bir kaydın zaten var.';

  @override
  String get storyFinanceRuleExists =>
      'Bu kural zaten var. Yeni bir şey eklenmez.';

  @override
  String storyAssetThingExists(String name) {
    return '$name zaten eşyaların arasında. Olduğu gibi kalır; ikincisi oluşturulmaz.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
      one: '1 yıl',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value dk';
  }

  @override
  String stripUnitHours(String value) {
    return '$value sa';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString adım',
      one: '1 adım',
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
      other: '$countString fincan',
      one: '1 fincan',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '5 üzerinden $value';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value atım/dk';
  }

  @override
  String stripUnitPercent(String value) {
    return '%$value';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString adet',
      one: '1 adet',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'Kişi';

  @override
  String get stripEntityKindAccount => 'Hesap';

  @override
  String get stripEntityKindPlace => 'Yer';

  @override
  String get stripEntityKindThing => 'Eşya';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'Bu abonelik $currency olarak tutuluyor. Başka para birimiyle değişiklik yapılmaz, hiçbir şey çevrilmez.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name başka türde bir varlık olarak kayıtlı. Tür değişikliği yapılmaz; hiçbir şey kaydedilmedi.';
  }

  @override
  String get stripCurrencyKept =>
      'Bu kayıt başka bir para biriminde tutuluyor. Başka para birimiyle değişiklik yapılmaz, hiçbir şey çevrilmez.';

  @override
  String get storyFinanceRuleNoMovements =>
      'İşlemlerin burada okunamıyor, bu yüzden bu kuralın önizlemesi yok. Hiçbir şey kaydedilmez.';

  @override
  String get stripSourceBank => 'banka ekstren';

  @override
  String get stripSourceFile => 'içe aktardığın bir dosya';

  @override
  String get searchWordOther => 'Diğer';

  @override
  String get searchWordAssetStock => 'Hisse';

  @override
  String get searchWordAssetCrypto => 'Kripto';

  @override
  String get searchWordAssetGold => 'Altın';

  @override
  String get searchWordAssetCash => 'Nakit';

  @override
  String get searchWordBiweekly => 'İki haftada bir';

  @override
  String get searchWordQuarterly => 'Üç ayda bir';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
      one: '1 yıl',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'Duraklatıldı';

  @override
  String get searchWordStopped => 'Bırakıldı';

  @override
  String get searchWordCompleted => 'Tamamlandı';

  @override
  String get searchWordStudy => 'Ders çalışma';

  @override
  String get meaningConsentTitle => 'Dış hizmetle anlamdan arama';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'Kayıtları yalnız kelimeleriyle değil anlamıyla da bulmak için LifeOS, $recipient (işlendiği ülke: $country) hizmetine şunları gönderir: aramanın okuyabildiği kayıtların ve saklanan hafıza bilgilerinin metni (yalnız açtığın alanlar), aradığın kelimeler ve hesabını belirten bir kod (adın ya da e-postan değil). Hizmet metinleri sayılara çevirip geri yollar. Burada onay vermeden hiçbir şey gönderilmez.';
  }

  @override
  String get meaningConsentHealth =>
      'Bu metinlerde sağlık bilgisi olabilir. Onay vererek bu aktarıma açık rızanı vermiş olursun. Bu izin diğer bütün izinlerden ayrıdır; hayır demek başka hiçbir şeyi değiştirmez.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient metinleri yalnız bu sayıları yapmak için kullanır, başka hiçbir iş için kullanmaz. Metinleri yanıt vermek için gerekenden uzun tutmaz ve iznini geri çektiğinde hesabın için tuttuğu her şeyi en geç 30 gün içinde siler. Bu telefonda sayılar yalnız uygulama açıkken tutulur.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'İzni istediğin an geri çekebilirsin. Arama o zaman yalnız kelimelerle yapılır, bu telefondaki sayılar silinir ve $recipient hizmetinden hesabın için tuttuklarını silmesi istenir.';
  }

  @override
  String get meaningConsentOn => 'İzin verildi';

  @override
  String get meaningConsentOff => 'İzin verilmedi';

  @override
  String get meaningConsentGrant => 'Onaylıyorum';

  @override
  String get meaningConsentWithdraw => 'İzni geri çek';

  @override
  String get meaningConsentFailed =>
      'Kaydedilemedi. Seçimin eskisi gibi duruyor.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'İzin geri çekildi. $recipient silmeyi henüz doğrulamadı; LifeOS bu sayfayı her açtığında yeniden sorar.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '“$words” sözcükleri geçen diğer kayıtlara da $value verilsin mi?';
  }

  @override
  String get correctionLearnOnce => 'Yalnız bu kez';

  @override
  String get correctionLearnAlways => 'Her zaman';

  @override
  String get correctionLearnPreviewTitle => 'Bir şey değişmeden önce';

  @override
  String get correctionLearnPreviewSub =>
      'Bu kayıtlarda aynı sözcükler geçiyor. Olduğu gibi kalacakların işaretini kaldır. Her değişiklik geçmişte tek başına geri alınabilir.';

  @override
  String get correctionLearnPreviewNone =>
      'Başka kayıtlı kayıt değişmez. Kural bundan sonra anlattıkların için geçerli.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'Şimdi: $from · yeni: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'Aynı sözcükler için bir kural zaten $value veriyor. Önce onu geri çek.';
  }

  @override
  String get correctionLearnTakeBackOld => 'O kuralı geri çek';

  @override
  String get correctionLearnApply => 'Kuralı sakla';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'Kural saklandı. Değişen: $changed · olduğu gibi kalan: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'Kural saklanmadı. Hiçbir şey değişmedi.';

  @override
  String get correctionRulesTitle => 'Düzeltmelerinden öğrenilenler';

  @override
  String get correctionRulesEmpty =>
      'Henüz kural yok. Bir düzeltmeden sonra “Her zaman”ı seçebilirsin.';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'Geri çekildi';

  @override
  String get correctionRulesWithdraw => 'Geri çek';

  @override
  String get correctionRulesWithdrawAsk =>
      'Bu kural geri çekilsin mi? Bundan sonra hiçbir şeyi değiştirmez.';

  @override
  String get correctionRulesWithdrawUndo =>
      'Geri çek ve değişikliklerini geri al';

  @override
  String get correctionRulesWithdrawKeep => 'Geri çek, değişiklikleri kalsın';

  @override
  String get correctionRulesErase => 'Sil';

  @override
  String get correctionRulesEraseAsk =>
      'Bu kural telefondan silinsin mi? Değiştirdikleri olduğu gibi kalır.';

  @override
  String correctionRulesLeft(int count) {
    return 'O zamandan beri yeniden değişen, olduğu gibi bırakılan: $count';
  }

  @override
  String get correctionLearnWords =>
      'Kural bu sözcüklerin hepsi geçen kayıtlar için geçerli (dışarıda bırakmak için birine dokun):';

  @override
  String get countryNameAT => 'Avusturya';

  @override
  String get countryNameBE => 'Belçika';

  @override
  String get countryNameBG => 'Bulgaristan';

  @override
  String get countryNameHR => 'Hırvatistan';

  @override
  String get countryNameCY => 'Kıbrıs';

  @override
  String get countryNameCZ => 'Çekya';

  @override
  String get countryNameDK => 'Danimarka';

  @override
  String get countryNameEE => 'Estonya';

  @override
  String get countryNameFI => 'Finlandiya';

  @override
  String get countryNameFR => 'Fransa';

  @override
  String get countryNameDE => 'Almanya';

  @override
  String get countryNameGR => 'Yunanistan';

  @override
  String get countryNameHU => 'Macaristan';

  @override
  String get countryNameIE => 'İrlanda';

  @override
  String get countryNameIT => 'İtalya';

  @override
  String get countryNameLV => 'Letonya';

  @override
  String get countryNameLT => 'Litvanya';

  @override
  String get countryNameLU => 'Lüksemburg';

  @override
  String get countryNameMT => 'Malta';

  @override
  String get countryNameNL => 'Hollanda';

  @override
  String get countryNamePL => 'Polonya';

  @override
  String get countryNamePT => 'Portekiz';

  @override
  String get countryNameRO => 'Romanya';

  @override
  String get countryNameSK => 'Slovakya';

  @override
  String get countryNameSI => 'Slovenya';

  @override
  String get countryNameES => 'İspanya';

  @override
  String get countryNameSE => 'İsveç';

  @override
  String get countryNameUS => 'Amerika Birleşik Devletleri';

  @override
  String get countryNameGB => 'Birleşik Krallık';

  @override
  String get countryNameBR => 'Brezilya';

  @override
  String get countryNameJP => 'Japonya';

  @override
  String get countryNameKR => 'Güney Kore';

  @override
  String get countryNameTR => 'Türkiye';

  @override
  String get healthReadTypes => 'Ne okunsun';

  @override
  String get healthTypeSleep => 'Uyku';

  @override
  String get healthTypeWorkout => 'Antrenmanlar';

  @override
  String get healthTypeSteps => 'Adımlar';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'son $count gün',
      one: 'son $count gün',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'Okunacak: $what, $period.';
  }

  @override
  String get healthReadNothing => 'En az bir tür seç.';

  @override
  String get healthPausedNote =>
      'Duraklatıldı: Şimdi oku\'yu seçene kadar hiçbir şey okunmaz.';

  @override
  String get healthReadCancelled =>
      'Okuma iptal edildi. Okunanlardan hiçbir şey kaydedilmedi.';

  @override
  String get healthForgetTitle => 'Bu kaynak unutulsun mu?';

  @override
  String get healthForgetStays => 'Kalır: zaten kaydettiğin kayıtlar.';

  @override
  String get healthForgetGoes =>
      'Gider: bağlantı, kaynağa ait işaretler, tür ve dönem seçimin, bu ekranda okunup kaydedilmeyenler.';

  @override
  String get healthForgetSystem =>
      'Sistemde verdiğin izin yalnız sistem ayarlarından geri alınabilir.';

  @override
  String chatEntryFrom(String area) {
    return '$area ekranından';
  }

  @override
  String get chatEntryHide => 'Gizle';

  @override
  String get chatEntryExampleHealth =>
      'Örneğin: 7 saat uyudum, 2 litre su içtim';

  @override
  String get chatEntryExampleFinance => 'Örneğin: öğle yemeğine 40 harcadım';

  @override
  String get chatEntryExampleEducation =>
      'Örneğin: 30 dakika İngilizce çalıştım';

  @override
  String get chatEntryExampleLife =>
      'Örneğin: sabah koşusu yaptım, cuma annemi ara';

  @override
  String get chatEntryExampleVehicle =>
      'Örneğin: araba bugün 45.000 km\'de bakıma girdi';

  @override
  String get rk1WroteDown => 'Kodu yazdım';

  @override
  String get rk1Field => 'Kurtarma kodu';

  @override
  String get rk1Check => 'Kodu kontrol et';

  @override
  String get rk1ShowAgain => 'Kodu yeniden göster';

  @override
  String get rk1Hidden => 'LifeOS arka plandayken kod gizlenir.';

  @override
  String get rk1NotWritten =>
      'Yeni kod kaydedilmedi. Yeniden dene; kaydedilene kadar varsa önceki kodunu sakla.';

  @override
  String get syncKeysRowTitle => 'Şifreli eşitleme anahtarları';

  @override
  String get syncKeysRowSub => 'Kurtarma kodu, telefonların, geri dönüş yolu';

  @override
  String get syncKeysTitle => 'Şifreli eşitleme';

  @override
  String get syncKeysSignedOut =>
      'Bu telefonda bu hesap için şifreli eşitleme açık değil.';

  @override
  String get syncKeysStartRowSub => 'Bu telefonda kapalı. Buradan başlatırsın';

  @override
  String get syncKeysStartsWithCode =>
      'Şifreli eşitleme bu telefonda kapalı. Kurtarma kodunu oluşturduğunda burada kendiliğinden başlar. Eşitlenenler bu telefondan şifreli çıkar.';

  @override
  String get syncKeysStartsWithPairing =>
      'Şifreli eşitleme bu telefonda kapalı. Bu telefon onaylandığında ya da kurtarma kodun verilerini açtığında burada kendiliğinden başlar.';

  @override
  String get syncKeysSignInAgain =>
      'Güvenliğin için hesabına yeniden giriş yap, sonra bir kez daha dene.';

  @override
  String get syncKeysFailed =>
      'Bu olmadı. Bağlantını kontrol edip yeniden dene.';

  @override
  String get syncKeysTryAgain => 'Yeniden dene';

  @override
  String get syncKeysCancel => 'Vazgeç';

  @override
  String get syncKeysCodeNoMatch =>
      'Bu kod, bu hesabın eşitlenen verilerini açmıyor. Kontrol edip yeniden dene.';

  @override
  String get syncKeysSignInNeeded =>
      'Yeni bir telefonda önce bu hesaba giriş yaparsın, sonra kodu girersin. Tek başına kod yetmez.';

  @override
  String get syncKeysSignInApple =>
      'Bu hesabın parolası yok: Apple ile giriş yapıyor. Yeni bir telefonda önce aynı Apple hesabıyla giriş yaparsın, sonra kodu girersin.';

  @override
  String get syncKeysSignInGoogle =>
      'Bu hesabın parolası yok: Google ile giriş yapıyor. Yeni bir telefonda önce aynı Google hesabıyla giriş yaparsın, sonra kodu girersin.';

  @override
  String syncKeysStartedOver(String date) {
    return 'Şifreli eşitlemen $date tarihinde baştan başlatıldı. Bundan önce eşitlenenler, o tarihten sonra kurulan telefonlarda açılmaz.';
  }

  @override
  String get syncKeysOwed =>
      'Anahtarların değişti. Verilerine her zaman geri dönebilmek için şimdi yeni bir kurtarma kodu oluştur.';

  @override
  String get syncKeysNoCode =>
      'Henüz bir kurtarma kodun yok. Verilerini yeni bir telefonda açabilmek için şimdi bir tane oluştur.';

  @override
  String get syncKeysReady =>
      'Bu telefon şifreli eşitleme yapıyor. Verilerini yalnızca telefonların ya da hesabınla birlikte kurtarma kodun açabilir.';

  @override
  String get syncKeysNewCode => 'Yeni kurtarma kodu oluştur';

  @override
  String get syncKeysAddPhone => 'Telefon ekle';

  @override
  String get syncKeysCodeSeen => 'Kodumu biri görmüş olabilir';

  @override
  String get syncKeysRemoveOthers => 'Diğer tüm telefonları kaldır';

  @override
  String get syncKeysRemoveOthersBody =>
      'Diğer tüm telefonların eşitlemeyi bırakır ve bundan sonra senin eklediklerini okuyamaz. Onlarda zaten olanlar onlarda kalır. Yeniden giriş yapman istenebilir; ardından yeni bir kurtarma kodu oluşturursun.';

  @override
  String get syncKeysRemoveOthersYes => 'Kaldır';

  @override
  String get syncKeysOlderStays =>
      'Bu adımdan önce eşitlenenler, onlara sahip olan telefonlarında ve yeni kurtarma kodunla hâlâ açılır.';

  @override
  String get syncKeysPairThis => 'Bu telefonu diğer telefonumdan onayla';

  @override
  String get syncKeysEnterCode => 'Kurtarma kodunu gir';

  @override
  String get syncKeysEnterCodeBody =>
      'Yazdığın kurtarma kodunu gir. Bu telefona herhangi bir şey kaydedilmeden önce kontrol edilir.';

  @override
  String get syncKeysOpen => 'Verilerimi aç';

  @override
  String get syncKeysOpened =>
      'Eşitlenen verilerin bu telefonda yeniden açılıyor.';

  @override
  String get syncKeysOpenedOlder =>
      'Kodun verilerinin bir kısmını açtı: anahtarların bu kod oluşturulduktan sonra değişti ve açılan kısım, o değişiklikten önce eşitlenenler. Geri kalanı için bu telefonu diğer telefonlarından birinde onayla. Öyle bir telefonun yoksa diğer yollar için geri dön.';

  @override
  String get syncKeysTakeBack => 'Hesabımı geri al';

  @override
  String get syncKeysTakeBackBody =>
      'Bu telefonda, baştan başlatmadan önceki anahtarların var. Geri almak, onları yeniden hesabının anahtarları yapar. Diğer tüm telefonların, sen onları yeniden onaylayana kadar eşitlemeyi bırakır; baştan başlatmadan sonra kurulan telefonların o zamandan beri eşitledikleri burada açılmaz. Yeniden giriş yapman istenebilir; ardından yeni bir kurtarma kodu oluşturursun.';

  @override
  String get syncKeysTakeBackNo =>
      'Bu telefon hesabını geri alamaz. Daha önce eşitleme yapmış diğer telefonlarından birini ya da kurtarma kodunu kullan.';

  @override
  String get syncKeysStartOver => 'Baştan başlat';

  @override
  String get syncKeysStartOverFirst =>
      'Kurtarma kodun ya da verilerinin olduğu başka bir telefonun hâlâ var mı? Önce onu dene; baştan başlatmadan verilerini açabilir.';

  @override
  String get syncKeysStartOverBody =>
      'Baştan başlatırsan şimdiye kadar eşitlenen her şey kilitli kalır: bu telefonda açılamaz ve senin için kimse açamaz, biz bile. Bu telefondaki veriler kalır. Diğer telefonların, sen onları yeniden onaylayana kadar eşitlemeyi bırakır.';

  @override
  String get syncKeysStartOverAgree =>
      'Daha önce eşitlenen verilerimin burada açılamayacağını anlıyorum.';

  @override
  String get syncKeysStartedOverDone =>
      'Eşitleme baştan başlatıldı. Şimdi yeni bir kurtarma kodu oluştur.';

  @override
  String get syncKeysSetAside => 'Hesabımın anahtarını kullan';

  @override
  String get syncKeysSetAsideBody =>
      'Bu telefonun anahtarı silinmez, kenara konur. Sonra bu telefonu diğer telefonlarından birinde onayla ya da kurtarma kodunu gir.';

  @override
  String get syncKeysPairWaiting =>
      'Zaten eşitleme yapan bir telefonda Ayarlar, Şifreli eşitleme anahtarları, Telefon ekle\'yi aç. Bu ekranı açık tut.';

  @override
  String get syncKeysPairCompare =>
      'Diğer telefonun şimdi bir kod gösteriyor. Orada yalnızca kod buradakiyle aynıysa evet de:';

  @override
  String get syncKeysPaired => 'Bu telefon artık eşitlenen verilerini açıyor.';

  @override
  String get syncKeysAddWaiting =>
      'Yeni telefon bekleniyor. Bu ekranı açık tut.';

  @override
  String get syncKeysAddNone =>
      'Şu anda istekte bulunan bir telefon yok. Yeni telefonda giriş yap ve “Bu telefonu diğer telefonumdan onayla”yı seç.';

  @override
  String get syncKeysAddWho =>
      'Bu telefonlar senin eşitlenen verilerini açmak istiyor. Birini yalnızca bunu az önce, elindeki bir telefonda kendin istediysen seç:';

  @override
  String get syncKeysLookAgain => 'Yeniden bak';

  @override
  String get syncKeysSameCode => 'Kod aynı, bu telefonu ekle';

  @override
  String get syncKeysNotSame => 'Kodlar farklı';

  @override
  String get syncKeysAdded =>
      'Yeni telefon eklendi. Bundan sonra eşitleme yapar.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device” senin eşitlenen verilerini açmak istiyor. Yalnızca bunu az önce, elindeki bir telefonda kendin istediysen ve o telefon aynı kodu gösteriyorsa evet de: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'Bu sen değilsen parolanı değiştir ve tanımadığın hiçbir telefonu onaylama.';

  @override
  String get syncKeysNotYouApple =>
      'Bu sen değilsen Apple hesabını güvene al, örneğin orada yeni bir parola belirleyerek, ve tanımadığın hiçbir telefonu onaylama.';

  @override
  String get syncKeysNotYouGoogle =>
      'Bu sen değilsen Google hesabını güvene al, örneğin orada yeni bir parola belirleyerek, ve tanımadığın hiçbir telefonu onaylama.';

  @override
  String get syncKeysNotYouOther =>
      'Bu sen değilsen giriş yöntemini güvene al ve tanımadığın hiçbir telefonu onaylama.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'Bu telefon eşitlenen verilerini zaten açıyor. Hiçbir şeyi baştan başlatmak gerekmiyor.';

  @override
  String get syncKeysStartOverNothing =>
      'Henüz baştan başlatılacak bir şifreli eşitleme yok.';

  @override
  String get syncKeysStartOverRaced =>
      'Başka bir telefon aynı anda senin anahtarlarını değiştirdi. Burada hiçbir şey değişmedi. Geri dönüp yeniden bak.';

  @override
  String get syncKeysStartOverOlderBody =>
      'Bu telefon, kullanımdayken eşitlenenleri hâlâ açıyor. Baştan başlatırsan, bu telefon eşitlemeyi bıraktıktan sonra diğer telefonlarının eşitledikleri kilitli kalır: bu telefonda açılamaz ve senin için kimse açamaz, biz bile. Diğer telefonların, sen onları yeniden onaylayana kadar eşitlemeyi bırakır.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'Diğer telefonlarımın daha sonra eşitlediği verilerin burada açılamayacağını anlıyorum.';

  @override
  String get syncKeysPairDiffer =>
      'Kodlar aynı değilse diğer telefonda hiçbir şeyi onaylama ve burada yeniden başla.';

  @override
  String get syncKeysStartAgain => 'Yeniden başla';

  @override
  String get syncKeysNotSameNext =>
      'Yeni telefonda “Yeniden başla”ya dokun, sonra onu burada bir kez daha seç.';

  @override
  String get syncKeysChanged =>
      'Bu arada hesabın ya da bu telefon değişti. Bir kez daha denemeden önce yeniden bak.';

  @override
  String get searchClearTooltip => 'Aramayı temizle';

  @override
  String get zReportPhotoRemove => 'Fotoğrafı kaldır';

  @override
  String get healthReadNoneHere =>
      'Bu telefon bu sağlık türlerinin hiçbirini veremiyor.';

  @override
  String get startSimpleIntro =>
      'Gününü sohbette anlatarak başla. Uygulamayı kullandıkça burada daha fazlası görünür.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alan daha, kullandığında burada görünür',
      one: '$count alan daha, kullandığında burada görünür',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'Tam başlangıç ekranını göster';

  @override
  String get startShowSimple => 'Daha sade başlangıç ekranını kullan';

  @override
  String get correctionValueGone => 'artık olmayan bir kayıt';

  @override
  String get ritualTitleMorning => 'Sabahın';

  @override
  String get ritualTitleEvening => 'Akşamın';

  @override
  String get ritualCardStart => 'Kullandığın her alan için kısa bir soru.';

  @override
  String get ritualCardContinue => 'Kaldığın yerden devam et.';

  @override
  String get ritualQuestionSleep => 'Nasıl uyudun?';

  @override
  String get ritualQuestionIntention => 'Bugün senin için en önemli şey ne?';

  @override
  String get ritualQuestionMood => 'Bu akşam kendini nasıl hissediyorsun?';

  @override
  String get ritualQuestionSpend => 'Bir harcama ya da ödeme oldu mu?';

  @override
  String get ritualQuestionLearn =>
      'Öğrendiğin ya da öğrenmek istediğin bir şey var mı?';

  @override
  String get ritualQuestionDone => 'Bugün neleri bitirdin?';

  @override
  String get ritualQuestionVehicle =>
      'Aracınla ilgili bir şey var mı, yakıt ya da bakım gibi?';

  @override
  String get ritualQuestionOpen => 'Not etmek istediğin bir şey var mı?';

  @override
  String ritualStep(int current, int total) {
    return 'Soru $current / $total';
  }

  @override
  String get ritualAnswerHint => 'Cevabın';

  @override
  String get ritualSend => 'Gönder';

  @override
  String get ritualSkip => 'Geç';

  @override
  String get ritualNotToday => 'Bugün değil';

  @override
  String get ritualDoneMorning => 'Bu sabahlık bu kadar.';

  @override
  String get ritualDoneEvening => 'Bu akşamlık bu kadar.';

  @override
  String get ritualNothingTaken =>
      'Burada kaydedilecek bir şey yok. İstediğin zaman sohbette anlatabilirsin.';

  @override
  String get ritualSettled => 'Şimdilik sorulacak başka bir şey yok.';

  @override
  String get ritualSkipped => 'Tamam. Bir dahaki sefere görüşürüz.';

  @override
  String get ritualIsOff => 'Sabah ve akşam soruları kapalı.';

  @override
  String get ritualEnded =>
      'Bu ritüel bir süre önce açıldı, artık cevap almıyor.';

  @override
  String get ritualOtherAccount =>
      'Şu an başka bir hesap açık, burada hiçbir şey kaydedilmez.';

  @override
  String ritualDayNote(String day) {
    return 'Bu cevaplar $day gününe yazılır.';
  }

  @override
  String get ritualTurnOff => 'Kapat';

  @override
  String get ritualTurnOn => 'Aç';

  @override
  String get ritualOffSaid =>
      'Sabah ve akşam soruları kapandı. Ayarlar\'dan yeniden açabilirsin.';

  @override
  String get ritualChoiceNotKept =>
      'Bu seçim kaydedilemedi. Lütfen yeniden dene.';

  @override
  String get ritualBackToToday => 'Bugün\'e dön';

  @override
  String get ritualSettingsTitle => 'Sabah ve akşam soruları';

  @override
  String get ritualSettingsSub =>
      'Sabah ve akşam Bugün\'de birkaç kısa soru. Geçmek her zaman serbest.';

  @override
  String get settingsNoticesTitle => 'Bildirimler';

  @override
  String get settingsNoticesSub =>
      'Kurduğun hatırlatmalar saatinde gelir. LifeOS kendiliğinden haftada en çok üç kez yazar, gece yazmaz. Kapalıyken hiçbir şey gelmez.';

  @override
  String get settingsNoticesBlocked =>
      'Telefonun LifeOS bildirimlerine izin vermiyor. Bunu telefon ayarlarından değiştirebilirsin.';

  @override
  String get startShowRiver => 'Gün Nehri\'ni göster';

  @override
  String get healthNeedsSignIn =>
      'Önce giriş yap. Sağlık verisi izni hesabına bağlıdır; hesap olmadan hiçbir şey sorulmaz ve okunmaz.';

  @override
  String healthNeedsPermission(String source) {
    return 'Önce LifeOS\'ta sağlık verisine izin ver. Sonra neyin okunabileceğini $source sorar.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source bu telefonda çalışmıyor. Uykunu ve antrenmanlarını LifeOS\'a yine de anlatabilirsin.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source yüklü değil ya da güncellenmesi gerekiyor. Önce bunu yap, sonra yeniden dene.';
  }

  @override
  String get healthStoreGet => 'Mağazayı aç';

  @override
  String healthSheetFailed(String source) {
    return '$source izin ekranı açılmadı. Hiçbir şey okunmadı.';
  }

  @override
  String get importPickerFailed =>
      'Dosya penceresi ya da dosya açılamadı. Hiçbir şey değişmedi. Yeniden dene ya da başka bir dosya seç.';

  @override
  String get confirmSwitchTitle => 'Kaydetmeden önce sor';

  @override
  String get confirmSwitchSub =>
      'Kapalıyken sohbete yazdığın açık ve yeni bir harcama hemen kaydedilir, “Onay sorulmadan kaydedildi” diye işaretlenir ve geri alınabilir. Geri kalan her şey yine sorulur.';

  @override
  String get confirmSwitchCardOff => 'Açık harcamaları sormadan kaydet';

  @override
  String get confirmSwitchCardOn => 'Kaydetmeden önce yine sor';

  @override
  String get confirmSwitchSaidOff =>
      'Bundan sonra açık ve yeni bir harcamayı sormadan kaydederim. Geri alabilirsin; geri kalan her şeyi yine sorarım. Eski hâline döndürmek için “kaydetmeden önce sor” yaz.';

  @override
  String get confirmSwitchSaidOn => 'Kaydetmeden önce sorarım.';

  @override
  String get openChoiceTitle => 'Bir seçim bekliyor';

  @override
  String openChoiceLastCommon(String value) {
    return 'Son ortak değer: $value';
  }

  @override
  String get openChoiceNoCommon => 'Henüz ortak değer yok';

  @override
  String get openChoiceKeepBoth => 'İkisini de tut';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıtta seçim bekliyor; toplam son ortak değeri kullanıyor';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 kayıt toplama katılmadı: ortak değer yok';
  }

  @override
  String get recordFieldDirection => 'Yön';

  @override
  String get recordFieldTxType => 'İşlem türü';

  @override
  String get recordFieldAvgPrice => 'Ortalama fiyat';

  @override
  String get recordFieldOdometerKm => 'Kilometre sayacı (km)';

  @override
  String get recordFieldEnergyKwh => 'Enerji (kWh)';

  @override
  String get recordFieldSets => 'Setler';

  @override
  String get recordFieldReps => 'Tekrar';

  @override
  String get recordFieldAvgHeartRate => 'Ortalama nabız';

  @override
  String get recordFieldMaxHeartRate => 'En yüksek nabız';

  @override
  String get recordFieldHrZoneMinutes => 'Nabız bölgesi dakikaları';

  @override
  String get recordFieldDistanceKm => 'Mesafe (km)';

  @override
  String get recordFieldZoneMinutes => 'Bölge dakikaları';

  @override
  String get recordFieldSodiumMg => 'Sodyum (mg)';

  @override
  String get recordFieldPotassiumMg => 'Potasyum (mg)';

  @override
  String get recordFieldMagnesiumMg => 'Magnezyum (mg)';

  @override
  String get recordFieldOmega3G => 'Omega-3 (g)';

  @override
  String get recordFieldIronMg => 'Demir (mg)';

  @override
  String get recordFieldVitB12Mcg => 'B12 vitamini (µg)';

  @override
  String get recordFieldVitDIu => 'D vitamini (IU)';

  @override
  String get recordFieldZincMg => 'Çinko (mg)';

  @override
  String get recordFieldGlycemicLoad => 'Glisemik yük';

  @override
  String get recordFieldPortionGrams => 'Porsiyon (g)';

  @override
  String get recordFieldLeftArmCm => 'Sol kol (cm)';

  @override
  String get recordFieldRightArmCm => 'Sağ kol (cm)';

  @override
  String get recordFieldLeftThighCm => 'Sol uyluk (cm)';

  @override
  String get recordFieldRightThighCm => 'Sağ uyluk (cm)';

  @override
  String get recordFieldLeftCalfCm => 'Sol baldır (cm)';

  @override
  String get recordFieldRightCalfCm => 'Sağ baldır (cm)';

  @override
  String get recordFieldShouldersCm => 'Omuz (cm)';

  @override
  String get recordFieldLabName => 'Laboratuvar';

  @override
  String get recordFieldBurnoutScore => 'Tükenmişlik puanı';

  @override
  String get recordFieldMentalClarity => 'Zihin açıklığı';

  @override
  String get recordFieldDeepWorkHours => 'Derin çalışma (saat)';

  @override
  String get recordFieldBreathworkMinutes => 'Nefes çalışması (dk)';

  @override
  String get recordFieldIntakeTiming => 'Alma zamanı';

  @override
  String get recordFieldScheduledTimes => 'Planlanan saatler';

  @override
  String get recordFieldIsCyclic => 'Dönemli kullanım';

  @override
  String get recordFieldCycleDaysOn => 'Kullanılan gün';

  @override
  String get recordFieldCycleDaysOff => 'Ara verilen gün';

  @override
  String get recordFieldScheduledTime => 'Planlanan saat';

  @override
  String get recordFieldIsTaken => 'Alındı';

  @override
  String get recordFieldCompletedDaysJson => 'Tamamlanan günler';

  @override
  String get recordFieldScore => 'Puan';
}
