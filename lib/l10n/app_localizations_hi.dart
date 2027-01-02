// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'गोपनीयता सूचना';

  @override
  String get pendingWithdrawalBannerClosed =>
      'आपकी सुरक्षा के लिए कुछ अनुमतियाँ बंद कर दी गईं।';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'हम कुछ अनुमतियाँ बंद करने की प्रक्रिया पूरी नहीं कर सके, इसलिए दोबारा कोशिश रोक दी गई।';

  @override
  String get pendingWithdrawalBannerOk => 'ठीक है';

  @override
  String get pendingWithdrawalBannerReopen => 'अनुमतियाँ फिर से चालू करें';

  @override
  String get bloodCatalogRangeTitle => 'इन सीमाओं के बारे में';

  @override
  String get bloodCatalogRangeBody =>
      'ये कैटलॉग की सीमाएँ हैं, आपकी प्रयोगशाला रिपोर्ट की सीमाएँ नहीं। अपनी रिपोर्ट में दी गई इकाइयाँ और संदर्भ अंतराल जाँचें।';

  @override
  String get bloodCatalogReviewTitle => 'अपने नतीजों की समीक्षा करें';

  @override
  String get bloodCatalogReviewBody =>
      'इन सीमाओं के भीतर या बाहर का कोई मान अपने आप किसी बीमारी का निदान नहीं कर सकता, न ही उसकी संभावना को नकार सकता है। अपने नतीजों पर योग्य चिकित्सक से चर्चा करें।';

  @override
  String get bloodCatalogUrgentNotice =>
      'यह स्क्रीन आपात स्थिति का आकलन नहीं करती। गंभीर और तत्काल ध्यान देने योग्य लक्षण हों तो तुरंत चिकित्सा सहायता लें।';

  @override
  String get lifeGratitudeGuidance =>
      'आप पंक्तियाँ खाली छोड़ सकते हैं। तैयार होने पर सहेजें।';

  @override
  String get lifeBreathingGuidance =>
      'एक लय चुनें और टाइमर का अनुसरण करें। आप किसी भी समय रोक सकते हैं।';

  @override
  String get settingsMentorSampleLabel => 'शैली का उदाहरण';

  @override
  String get settingsMentorCalmSample1 =>
      'आज के लिए ऐसा एक छोटा कदम चुनें जो आपको संभव लगे।';

  @override
  String get settingsMentorCalmSample2 =>
      'आप योजना छोड़े बिना उसमें बदलाव कर सकते हैं।';

  @override
  String get settingsMentorToughSample1 =>
      'अपना अगला कदम चुनें और तय करें कि उसे कब करेंगे।';

  @override
  String get settingsMentorToughSample2 =>
      'योजना स्पष्ट बनाएँ: क्या, कब और कहाँ?';

  @override
  String get settingsMentorStoicSample1 =>
      'आज जिन बातों पर आपका असर पड़ सकता है, उन पर ध्यान दें।';

  @override
  String get settingsMentorStoicSample2 =>
      'अपने नियंत्रण में आने वाले अगले कदम पर लौटें।';

  @override
  String get settingsMemoryCategoryEmpty =>
      'इस श्रेणी में अभी कोई नोट नहीं सहेजा गया है।';

  @override
  String get settingsMemoryEmpty =>
      'अभी कोई नोट सहेजा नहीं गया है। किसी पसंद या जानकारी को याद रखने के लिए ऊपर नोट जोड़ें।';

  @override
  String get settingsMemoryExamples =>
      'उदाहरण: “मुझे सुबह व्यायाम करना पसंद है” या “मैं शांत कमरे में बेहतर पढ़ पाता हूँ”।';

  @override
  String settingsMemoryAddedOn(String date) {
    return '$date को जोड़ा गया';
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
    return 'नींद के माप — गणना कैसे होती है\n\n1) बिस्तर में बिताया समय (TIB)\n   = जागने का समय − सोने के लिए लेटने का समय\n   = $wakeTime − $bedTime\n   = $tibMinutes मिनट  ($tibHours घंटे)\n\n2) कुल नींद का समय (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes मिनट  ($tstHours घंटे)\n\n3) नींद की दक्षता (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\nपरिभाषाएँ\n  SOL  = नींद आने में लगने वाला समय\n  WASO = नींद आने के बाद रात में जागे रहने का समय\n\nसंदर्भ: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — दिन की शुरुआत में आज़माएँ';

  @override
  String get routinesSuggestMindRationale =>
      'सुबह ऐसा शांत समय आज़माएँ जो आपके लिए सुविधाजनक हो।';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — सोने से एक घंटा पहले';

  @override
  String get routinesSuggestSleepRationale =>
      'सोने से पहले ऐसा नियमित समय चुनें जो आपको अनुकूल हो।';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — शाम से कुछ पहले';

  @override
  String get routinesSuggestMovementRationale =>
      'इस समय को आज़माएँ और अपने कार्यक्रम के अनुसार बदलें।';

  @override
  String get routinesSuggestNutritionHeadline => '08:00 — नाश्ते के साथ जोड़ें';

  @override
  String get routinesSuggestNutritionRationale =>
      'अपनी दिनचर्या याद रखने के लिए नाश्ते को संकेत बनाएँ।';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — सुबह का एकाग्रता सत्र';

  @override
  String get routinesSuggestFocusRationale =>
      'अपने दिन के अनुसार एकाग्रता के लिए समय तय करें।';

  @override
  String get rutinStringsRoutinesTitle => 'मेरी दिनचर्याएँ';

  @override
  String get rutinStringsRoutineScreenTitle => 'दिनचर्या';

  @override
  String get rutinStringsRoutinesTodayLabel => 'आज';

  @override
  String get rutinStringsRoutinesTodayCaption => 'दिनचर्याएँ पूरी हुईं';

  @override
  String get rutinStringsRoutinesTodayNoRoutine =>
      'आज के लिए कोई दिनचर्या नहीं';

  @override
  String get rutinStringsRoutineDoneToday => 'आज पूरा हुआ';

  @override
  String get rutinStringsRoutineWaitingToday => 'आज बाकी है';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'पिछले 7 दिन $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'आज पूरा करें';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '$name को आज पूरा करें';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'पूरा हुआ';

  @override
  String get rutinStringsRoutinesInsightsLink => 'दिनचर्या का विश्लेषण';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'अभी कोई दिनचर्या नहीं';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'आपकी कोई सहेजी हुई दिनचर्या नहीं है। दिनचर्याएँ बनने पर वे यहाँ दिखेंगी।';

  @override
  String get rutinStringsRoutinesCountSuffix => 'दिनचर्याएँ';

  @override
  String get rutinStringsInsightsTitle => 'दिनचर्या का विश्लेषण';

  @override
  String get rutinStringsInsightsConsistency => 'निरंतरता';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'पिछले 30 दिन, प्रति दिनचर्या औसत';

  @override
  String get rutinStringsInsightsStatActive => 'सक्रिय दिनचर्याएँ';

  @override
  String get rutinStringsInsightsStatLast30 => 'पिछले 30 दिन';

  @override
  String get rutinStringsInsightsStatTotal => 'कुल';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'पिछले 30 दिनों में आपकी सबसे ज़्यादा पूरी की गई दिनचर्या: $name ($_temp0 दिन)।';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'आपका सबसे मज़बूत दिन: $day।';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'क्षेत्र के अनुसार';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 बार पूरा · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'स्वास्थ्य डेटा';

  @override
  String get rutinStringsRoutineStreakCaption => 'दिन का सिलसिला';

  @override
  String get rutinStringsRoutineLongest => 'सबसे लंबा';

  @override
  String get rutinStringsRoutineStrength => 'आदत की मज़बूती';

  @override
  String get rutinStringsRoutineLast30 => 'पिछले 30 दिन';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n दिन';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'एक छूट का दिन इस्तेमाल हुआ; सिलसिला जारी है।';

  @override
  String get rutinStringsRoutineTodayTitle => 'आज';

  @override
  String get rutinStringsRoutineDetailsTitle => 'विवरण';

  @override
  String get rutinStringsRoutineKvArea => 'क्षेत्र';

  @override
  String get rutinStringsRoutineKvFrequency => 'आवृत्ति';

  @override
  String get rutinStringsRoutineKvStreakType => 'सिलसिले का प्रकार';

  @override
  String get rutinStringsRoutineKvCritical => 'ज़रूरी';

  @override
  String get rutinStringsRoutineKvReminder => 'अनुस्मारक';

  @override
  String get rutinStringsRoutineKvTracking => 'ट्रैकिंग';

  @override
  String get rutinStringsRoutineKvIdentity => 'पहचान वाक्य';

  @override
  String get rutinStringsRoutineKvTemplate => 'टेम्पलेट स्रोत';

  @override
  String get rutinStringsRoutineYes => 'हां';

  @override
  String get rutinStringsHeatmapTitle => 'पिछले 12 सप्ताह';

  @override
  String get rutinStringsHeatmapLegendDone => 'पूरा';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'छोड़ा गया';

  @override
  String get rutinStringsHeatmapLegendNone => 'कोई रिकॉर्ड नहीं';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done दिन पूरे',
      one: '$done दिन पूरा',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped दिन छोड़े गए',
      one: '$skipped दिन छोड़ा गया',
    );
    return 'पिछले 12 सप्ताह में: $_temp0, $_temp1।';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'पूरा';

  @override
  String get rutinStringsHeatmapStateSkipped => 'छोड़ा गया';

  @override
  String get rutinStringsHeatmapStateNone => 'कोई रिकॉर्ड नहीं';

  @override
  String get rutinStringsWeeklyTitle => 'साप्ताहिक पूर्णता';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'प्रति सप्ताह पूरे हुए दिन: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total दिन पूरे हुए',
      one: '$total दिन पूरा हुआ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best',
      one: '$best',
    );
    return '12 सप्ताह में $_temp0। सबसे अच्छा सप्ताह: $_temp1 दिन।';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'इस अवधि में कोई दिन पूरा नहीं हुआ।';

  @override
  String get rutinStringsRoutineNotesTitle => 'नोट्स';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'रविवार 20:00 — साप्ताहिक समीक्षा';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'अपने पैसों की स्थिति की समीक्षा के लिए हर सप्ताह समय निकालें।';

  @override
  String get routinesSuggestHealthFallbackHeadline => '07:30 आज़माएँ';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'ऐसा नियमित समय चुनें जो आपके दिन में सुविधाजनक हो।';

  @override
  String get routinesSuggestFinanceFallbackHeadline =>
      'साप्ताहिक समीक्षा पर विचार करें';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'साप्ताहिक कार्यक्रम आज़माएँ और ज़रूरत के अनुसार बदलें।';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — सुबह एकाग्रता का समय';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'अपने कार्यक्रम के अनुकूल पढ़ाई का समय चुनें।';

  @override
  String get financeMerchantLabel => 'विक्रेता';

  @override
  String get lifeJournalTemplatesSub => 'कृतज्ञता, स्टोइक लेखन, सुबह के पन्ने';

  @override
  String get brainInsightsRecordedData => 'दर्ज किए गए डेटा';

  @override
  String get nightThemeSystem => 'सिस्टम';

  @override
  String get nightThemeLight => 'हल्का';

  @override
  String get nightThemeDark => 'गहरा';

  @override
  String get nightThemeHelp =>
      'सिस्टम चुनने पर डिवाइस की दिखावट का अनुसरण होगा।';

  @override
  String get ageGateTitle => 'शुरू करने से पहले';

  @override
  String get ageGateIntro =>
      'अपना जन्म वर्ष और जन्म माह बताइए। हम इस जाँच का केवल नतीजा रखते हैं, आपकी जन्म तिथि कभी नहीं।';

  @override
  String get ageGateYearLabel => 'जन्म वर्ष';

  @override
  String get ageGateMonthLabel => 'जन्म माह';

  @override
  String get ageGateContinue => 'आगे बढ़ें';

  @override
  String get ageGateLockedTitle => 'LifeOS अभी आपके लिए उपलब्ध नहीं है';

  @override
  String get ageGateLockedBody =>
      'सच बताने के लिए धन्यवाद। LifeOS वयस्कों के लिए बना है, इसलिए हम आपके लिए ऐप नहीं खोल सकते। इस डिवाइस पर कुछ भी नहीं मिटाया गया है, और आप अपना डेटा कभी भी एक्सपोर्ट कर सकते हैं।';

  @override
  String get ageGateExportData => 'मेरा डेटा एक्सपोर्ट करें';

  @override
  String get health => 'स्वास्थ्य';

  @override
  String get finance => 'वित्त';

  @override
  String get education => 'शिक्षा';

  @override
  String get life => 'जीवन';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get steps => 'कदम';

  @override
  String get sleep => 'नींद';

  @override
  String get heartRate => 'हृदय गति';

  @override
  String get weight => 'वज़न';

  @override
  String get budget => 'बजट';

  @override
  String get goals => 'लक्ष्य';

  @override
  String get journal => 'डायरी';

  @override
  String get vehicle => 'वाहन';

  @override
  String get today => 'आज';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'मिटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get add => 'जोड़ें';

  @override
  String get search => 'खोजें';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get error => 'त्रुटि';

  @override
  String get success => 'सफल';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get version => 'संस्करण';

  @override
  String get calories => 'कैलोरी';

  @override
  String get protein => 'प्रोटीन';

  @override
  String get carbs => 'कार्बोहाइड्रेट';

  @override
  String get fat => 'वसा';

  @override
  String get fiber => 'फ़ाइबर';

  @override
  String get water => 'पानी';

  @override
  String get medicalDisclaimerTitle => 'चिकित्सा संबंधी अस्वीकरण';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS आपके व्यक्तिगत स्वास्थ्य माप दर्ज करने में मदद करने वाला एक साधन है। इसका उद्देश्य निदान करना, इलाज करना या चिकित्सा सलाह देना नहीं है। ऐप के डेटा और विश्लेषण किसी योग्य स्वास्थ्य पेशेवर का विकल्प नहीं हैं।\n\nकेवल LifeOS के डेटा के आधार पर स्वास्थ्य संबंधी निर्णय न लें। कोई दवा या इलाज बदलने या नई स्वास्थ्य योजना शुरू करने से पहले लाइसेंस प्राप्त स्वास्थ्य सेवा प्रदाता से सलाह लें।\n\nआपात स्थिति में तुरंत अपने स्थानीय आपातकालीन नंबर पर कॉल करें।\n\nLifeOS का उपयोग करने का अर्थ है कि आप इस अस्वीकरण को स्वीकार करते हैं।';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'मैंने यह अस्वीकरण पढ़ लिया है और इसे स्वीकार करता/करती हूँ';

  @override
  String get medicalDisclaimerAcceptButton => 'जारी रखें';

  @override
  String get medicalDisclaimerCloseButton => 'बंद करें';

  @override
  String get close => 'बंद करें';

  @override
  String get restorePurchases => 'बहाल करें';

  @override
  String get restoreCompleted =>
      'बहाली का अनुरोध भेज दिया गया है। खरीद की पुष्टि होने के बाद पहुँच दिखाई देगी। कोई बदलाव न दिखे तो स्टोर में इस्तेमाल किया गया खाता जाँचें।';

  @override
  String get subscriptionActivated => 'आपकी सदस्यता अब सक्रिय है।';

  @override
  String get addVehicle => 'वाहन जोड़ें';

  @override
  String get invalidNumber => 'कृपया मान्य संख्या दर्ज करें';

  @override
  String get biologicalAge => 'जैविक आयु';

  @override
  String get brainTopBarLabel => 'ब्रेन';

  @override
  String get brainCrossPatternsHero => 'अलग-अलग क्षेत्रों के पैटर्न।';

  @override
  String get appFailureDetailsLabel => 'विवरण';

  @override
  String get brainAskSectionLabel => 'ब्रेन से पूछें';

  @override
  String get brainAskHelper =>
      'अपने जीवन के डेटा पर आधारित सवाल पूछें — जैसे, “जिन दिनों मेरी नींद सबसे अच्छी होती है, उन दिनों मैं क्या करता हूँ?”';

  @override
  String get brainAskThinking => 'ब्रेन सोच रहा है…';

  @override
  String get brainAskButton => 'ब्रेन से पूछें';

  @override
  String get brainDisclaimerShort =>
      'सुझाव केवल जानकारी के लिए हैं; ये निदान या निवेश की सलाह नहीं हैं।';

  @override
  String get brainInsightsEmpty =>
      'अभी कोई पैटर्न नहीं है। विश्लेषण के लिए कम से कम 14 दिनों का एक-दूसरे से जुड़ा डेटा चाहिए, जैसे उन्हीं दिनों की मनोदशा और नींद। पर्याप्त डेटा होने पर भी पैटर्न मिलना तय नहीं है।';

  @override
  String get brainInsightsEmptyCta => 'किसी टेम्पलेट से शुरू करें';

  @override
  String get brainInsightActionCta => 'इसे दिनचर्या बनाएँ';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total संबंध मिले',
      one: '$total संबंध मिला',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong मज़बूत संकेत हैं',
      one: '$strong मज़बूत संकेत है',
    );
    return 'मुझे $_temp0 — इनमें $_temp1। आप किसे देखना चाहते हैं?';
  }

  @override
  String brainFilterAll(Object count) {
    return 'सभी · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'मज़बूत · $count';
  }

  @override
  String get brainNoStrongInFilter =>
      'इस फ़िल्टर में कोई मज़बूत पैटर्न नहीं है।';

  @override
  String get brainCorrelationFootnote =>
      'पैटर्न सहसंबंध हैं। मज़बूती ≥ 0.85: मज़बूत · 0.60–0.85: संभावित · कम से कम 14 साझा दिन। इनसे कारण और परिणाम साबित नहीं होते — ये साथ बदलने वाले संकेत हैं।';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '“$a” बढ़ने पर “$b” भी बढ़ने की प्रवृत्ति दिखाता है।';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '“$a” बढ़ने पर “$b” घटने की प्रवृत्ति दिखाता है।';
  }

  @override
  String get brainVerdictStrong => 'मज़बूत';

  @override
  String get brainVerdictCandidate => 'संभावित';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n साझा दिनों में',
      one: '$n साझा दिन में',
    );
    return '$_temp0 मापा गया (r = $r)।';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'अवधि: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'यह सहसंबंध है, कारण का प्रमाण नहीं — ध्यान देने योग्य संकेत है, निदान नहीं।';

  @override
  String get brainInsightConfHigh => 'उच्च भरोसा';

  @override
  String get brainInsightConfMedium => 'मध्यम भरोसा';

  @override
  String get brainInsightConfLow => 'कम भरोसा';

  @override
  String get brainInsightConfUncertain => 'अनिश्चित';

  @override
  String get periodSummaryTitle => 'अवधि का सार';

  @override
  String get periodSummaryComputedNote =>
      'आपके रिकॉर्ड से इसी डिवाइस पर गणना की गई।';

  @override
  String get periodSummaryWeek => 'इस सप्ताह';

  @override
  String get periodSummaryMonth => 'इस महीने';

  @override
  String get periodSummaryWeekSoFar =>
      'इस सप्ताह अब तक, पिछले सप्ताह के उतने ही हिस्से से तुलना।';

  @override
  String get periodSummaryMonthSoFar =>
      'इस महीने अब तक, पिछले महीने के उतने ही हिस्से से तुलना।';

  @override
  String get periodSummaryEmpty =>
      'इस अवधि में इस क्षेत्र में अभी कोई रिकॉर्ड नहीं है।';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में',
      one: '$count दिन में',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'औसत $mean (सबसे कम $min, सबसे ज़्यादा $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'एक मान: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियां नहीं हुआ के रूप में चिह्नित, 0 गिनी गईं',
      one: '$count प्रविष्टि नहीं हुआ के रूप में चिह्नित, 0 गिनी गई',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'इस अवधि में कोई रिकॉर्ड नहीं';

  @override
  String periodSummaryPrevious(String records) {
    return 'पिछली अवधि: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'पिछली अवधि में कोई रिकॉर्ड नहीं है, इसलिए तुलना नहीं हुई।';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'औसत में बदलाव: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'औसत नहीं बदला';

  @override
  String get periodSummaryMeanTooLittle =>
      'औसत की तुलना के लिए मान बहुत कम हैं।';

  @override
  String get periodSummaryMeanNotComparable => 'औसत की तुलना नहीं की जा सकी।';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return 'स्रोत: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count और रिकॉर्ड सूची में नहीं हैं',
      one: '$count और रिकॉर्ड सूची में नहीं है',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'नहीं हुआ';

  @override
  String get periodSummaryHiddenNote =>
      'जिन क्षेत्रों की श्रेणी मेमोरी सेटिंग में बंद है, वे यहां नहीं दिखाए जाते।';

  @override
  String get periodSummaryNearZero => 'लगभग 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 दिन का डेटा';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'डेटा अपर्याप्त ($_temp0 दिन) — कोई संबंध नहीं बताया जा रहा';
  }

  @override
  String get brainInsightConfNotCausationShort => 'संबंध है, कारण नहीं';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'जिस दिन \"$a\" ज़्यादा हो, उसके अगले दिन \"$b\" अक्सर ज़्यादा रहता है।';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'जिस दिन \"$a\" ज़्यादा हो, उसके अगले दिन \"$b\" अक्सर कम रहता है।';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r के लिए 95% दायरा: $low से $high।';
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
    return '\"$a\" ज़्यादा वाले दिन (n=$highDays): \"$b\" का औसत $highMean · कम वाले दिन (n=$lowDays): $lowMean।';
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
    return '\"$a\" ज़्यादा वाले दिनों के बाद (n=$highDays): अगले दिन \"$b\" का औसत $highMean · कम वाले दिनों के बाद (n=$lowDays): $lowMean।';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'जिस दिन \"$a\" ज़्यादा हो, उसके $_temp0 दिन बाद \"$b\" अक्सर ज़्यादा रहता है।';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'जिस दिन \"$a\" ज़्यादा हो, उसके $_temp0 दिन बाद \"$b\" अक्सर कम रहता है।';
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
    return '\"$a\" ज़्यादा वाले दिनों के बाद (n=$highDays): $_temp0 दिन बाद \"$b\" का औसत $highMean · कम वाले दिनों के बाद (n=$lowDays): $lowMean।';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": अभी पर्याप्त साझा दिन नहीं — और चाहिए: $days।';
  }

  @override
  String get appLockTitle => 'LifeOS लॉक है';

  @override
  String get appLockSubtitle => 'जारी रखने के लिए अनलॉक करें।';

  @override
  String get appLockUnlock => 'अनलॉक करें';

  @override
  String get appLockReason => 'अपना डेटा देखने के लिए LifeOS अनलॉक करें';

  @override
  String get appLockUnavailable =>
      'ऐप लॉक इस्तेमाल करने के लिए Face ID, Touch ID, फ़िंगरप्रिंट या डिवाइस पासकोड सेट करें।';

  @override
  String get appLockSettingTitle => 'ऐप लॉक';

  @override
  String get appLockSettingSub =>
      'LifeOS खुलते समय Face ID, फ़िंगरप्रिंट या डिवाइस पासकोड माँगें।';

  @override
  String get brainStreakForgivenessNote =>
      'एक दिन छूटने से आदत नहीं टूटती — शोध के अनुसार एक बार चूकना आपको पीछे नहीं धकेलता। जहाँ रुके थे, वहीं से आगे बढ़ें।';

  @override
  String get reengageChannelName => 'हल्के-फुल्के हालचाल';

  @override
  String get reengageChannelDesc =>
      'आपके डिजिटल साथी ने जो सीखा है, उसे देखने का कभी-कभार मिलने वाला सहज निमंत्रण — बार-बार की टोका-टाकी नहीं।';

  @override
  String get earlyWindowTitle => 'दूसरा सप्ताह — सबसे कठिन मोड़';

  @override
  String get earlyWindowBody =>
      'आदतें जमने में औसतन लगभग 66 दिन लगते हैं और अक्सर दूसरे–तीसरे सप्ताह में लोग चूकते हैं। एक दिन छूटने से मेहनत बेकार नहीं होती — थोड़ी-थोड़ी निरंतरता काफ़ी है।';

  @override
  String get reengageTitle => 'शांत सप्ताह — कोई बात नहीं';

  @override
  String get reengageBody =>
      'आपके डिजिटल साथी ने आपके बारे में क्या सीखा, यह देखने के लिए दो मिनट काफ़ी हैं। कुछ दर्ज करना ज़रूरी नहीं।';

  @override
  String get routinesTodayCompleteAction => 'पूरा करें';

  @override
  String get routinesSkipToday => 'आज जानबूझकर छोड़ें';

  @override
  String get routinesSkipTodaySub =>
      'इससे आपका सिलसिला या आदत की मज़बूती प्रभावित नहीं होती — यह एक चुनाव है, चूक नहीं।';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return 'आज $name छोड़ा गया — आपका सिलसिला सुरक्षित है।';
  }

  @override
  String get todayFreshStartKicker => 'नई शुरुआत';

  @override
  String get todayFreshStartWeek =>
      'नया सप्ताह — कोई छोटा कदम शुरू करने का अच्छा समय।';

  @override
  String get todayFreshStartMonth =>
      'नया महीना — कोई छोटा कदम शुरू करने का अच्छा समय।';

  @override
  String get todayFreshStartCta => 'कार्यक्रम देखें';

  @override
  String get todayFreshStartDismiss => 'आज नहीं';

  @override
  String get routinesStrengthLabel => 'आदत की मज़बूती';

  @override
  String get routinesStrengthHint =>
      'हाल के दिनों का असर ज़्यादा होता है — चूक से कमी आती है, सब कुछ शून्य नहीं होता।';

  @override
  String get settingsRowYourDataTitle => 'आपके डेटा के बारे में';

  @override
  String get settingsRowYourDataSub =>
      'यह कहाँ रहता है, AI क्या देखता है, क्या सिंक होता है';

  @override
  String get yourDataTitle => 'आपका डेटा';

  @override
  String get yourDataHero =>
      'डिवाइस पर रिकॉर्ड दर्ज करना। मैन्युअल प्रविष्टि ऑफ़लाइन भी काम करती है।';

  @override
  String get yourDataWhereTitle => 'यह कहाँ रहता है';

  @override
  String get yourDataWhereBody =>
      'LifeOS रिकॉर्ड इस डिवाइस पर रखता है। क्लाउड सिंक चालू करने पर समर्थित माप रिकॉर्ड आपके खाते में भी भेजे जाते हैं। स्टोरेज की सुरक्षा प्लेटफ़ॉर्म और स्टोरेज के प्रकार पर निर्भर करती है।';

  @override
  String get yourDataAiTitle => 'AI क्या देखता है';

  @override
  String get yourDataAiBody =>
      'ऑनलाइन AI को केवल वह पाठ मिलता है जो हर अनुरोध की अलग मंज़ूरी में दिखाया जाता है; ज़रूरत होने पर उसमें स्थानीय संदर्भ तारीख भी शामिल होती है। मंज़ूरी में प्रदाता और मॉडल का नाम दिया जाता है। आपका सहेजा इतिहास, तस्वीरें और ऑडियो अपने आप नहीं जोड़े जाते। AI के बिना हाथ से रिकॉर्ड दर्ज करना ऑफ़लाइन भी काम करता है।';

  @override
  String get yourDataSyncTitle => 'क्या सिंक होता है — केवल आपके चालू करने पर';

  @override
  String get yourDataSyncBody =>
      'साइन इन किए गए खाते के लिए आपके चालू करने तक क्लाउड सिंक बंद रहता है। इसमें समर्थित माप और प्रविष्टियाँ शामिल होती हैं; यह हर क्षेत्र का पूरा बैकअप नहीं है। सिंक या बाहरी डेटा स्रोत चालू करने से पहले गोपनीयता की जानकारी देखें।';

  @override
  String get yourDataProofTitle => 'खुद जाँचें';

  @override
  String get yourDataProofBody =>
      'हाथ से रिकॉर्ड दर्ज करना और उपलब्ध स्थानीय विश्लेषण ऑफ़लाइन काम करते हैं। वैकल्पिक ऑनलाइन AI के लिए कनेक्शन, उपलब्ध सेवा और हर अनुरोध के ठीक उसी पाठ की आपकी मंज़ूरी चाहिए। क्लाउड सिंक अलग चुनाव है; AI उपलब्ध न होने पर भी हाथ से प्रविष्टि कर सकते हैं।';

  @override
  String get yourDataYoursTitle => 'डेटा आपका है, साथ ले जा सकते हैं';

  @override
  String get yourDataBackupCta => 'अपने डेटा का बैकअप लें';

  @override
  String get yourDataPolicyCta => 'गोपनीयता नीति';

  @override
  String get todayCaptureHint => 'लिखें: “कॉफ़ी 45, पानी 500, 8 घंटे सोया”';

  @override
  String get todayCaptureVoiceStart => 'अपना दिन बताइए';

  @override
  String get todayCaptureVoiceStop => 'रोकें और टेक्स्ट जोड़ें';

  @override
  String get todayCaptureVoiceUnavailable =>
      'इस डिवाइस या भाषा में वॉइस इनपुट उपलब्ध नहीं है। आप टाइप कर सकते हैं।';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ सहेजी गईं',
      one: '$count प्रविष्टि सहेजी गई',
    );
    return '$_temp0';
  }

  @override
  String get captureSheetTitle => 'मैंने यह समझा';

  @override
  String get captureSheetUnknown => 'समझ नहीं आया — सहेजा नहीं जाएगा';

  @override
  String get captureSheetUnknownLabel => 'समझ नहीं आया';

  @override
  String get captureSheetLowConfidence => 'इसे जाँचें';

  @override
  String get captureSheetEdit => 'मान सुधारें';

  @override
  String get captureSheetEditInvalid =>
      'यह मान इस प्रविष्टि प्रकार के लिए सही नहीं है।';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ',
      one: '$count प्रविष्टि',
    );
    return '$_temp0 जोड़ें';
  }

  @override
  String get captureSheetCancel => 'रद्द करें';

  @override
  String get captureTypeExpense => 'खर्च';

  @override
  String get captureTypeIncome => 'आय';

  @override
  String get captureTypeWater => 'पानी';

  @override
  String get captureTypeSleep => 'नींद';

  @override
  String get captureTypeCaffeine => 'कैफ़ीन';

  @override
  String get captureTypeWorkout => 'व्यायाम';

  @override
  String get captureTypeSteps => 'कदम';

  @override
  String get captureTypeMood => 'मनोदशा';

  @override
  String get captureTypeBill => 'बिल';

  @override
  String get captureTypeAppointment => 'अपॉइंटमेंट';

  @override
  String get captureTypeWarranty => 'वारंटी';

  @override
  String get captureTypeReceipt => 'रसीद';

  @override
  String get captureSheetDateNeeded => 'तारीख चाहिए';

  @override
  String get captureTwinTitle => 'यह डुप्लिकेट लगता है';

  @override
  String get captureTwinBody =>
      'इससे मिलता-जुलता रिकॉर्ड पहले से सहेजा हुआ है। फिर भी जोड़ें?';

  @override
  String get captureTwinAdd => 'फिर भी जोड़ें';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count पहले से सहेजे थे — छोड़े गए';
  }

  @override
  String get financeDueTitle => 'अभी देय';

  @override
  String get financeDueConfirm => 'दर्ज करें';

  @override
  String get financeDueSkip => 'छोड़ें';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title दर्ज किया गया';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / वर्ष';
  }

  @override
  String get financeSubsDueBadge => 'अभी देय';

  @override
  String get financeSubKindSubscription => 'सदस्यता';

  @override
  String get financeSubKindBill => 'बिल';

  @override
  String get financeSubKindRent => 'किराया';

  @override
  String get financeSubKindSalary => 'वेतन';

  @override
  String get financeSubsFieldNextCharge => 'अगली देय तारीख (वैकल्पिक)';

  @override
  String get financeBudgetMethodFlat => 'मनमुताबिक';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'शून्य-आधारित';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'बिना आवंटन: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'अतिरिक्त आवंटन: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'हर इकाई के लिए काम तय है।';

  @override
  String get financeBudgetNoIncomeNote =>
      'इस महीने कोई आय दर्ज नहीं है — इसलिए लक्ष्य नहीं निकाले जा सकते और हम मनमाने लक्ष्य नहीं बनाते।';

  @override
  String get financeBudgetApply503020 => 'असली आय के आधार पर लागू करें';

  @override
  String get financeBudget503020Applied =>
      'इस महीने की असली आय से 3 लिफ़ाफ़े तय किए गए';

  @override
  String get financeBudgetCatNeeds => 'ज़रूरतें';

  @override
  String get financeBudgetCatWants => 'इच्छाएँ';

  @override
  String get financeBudgetCatSavings => 'बचत';

  @override
  String get financeReflectTitle => 'साप्ताहिक चिंतन';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'इस सप्ताह आपने $amount खर्च किए — सबसे ज़्यादा $category में।';
  }

  @override
  String get financeReflectQuestion =>
      'कौन-सा खर्च सही लगा और कौन-सा आदतन हुआ? कोई आलोचना नहीं — सिर्फ़ ध्यान देना है।';

  @override
  String get financeReflectCta => 'एक नोट लिखें';

  @override
  String get financeReflectJournalTitle => 'पैसों पर साप्ताहिक चिंतन';

  @override
  String get financeReflectSaved => 'आपकी डायरी में सहेजा गया';

  @override
  String get financeDueNotifTitle => 'एक नियमित मद देय है';

  @override
  String get financeDueNotifBody =>
      'वित्त स्क्रीन पर इसकी पुष्टि करें या छोड़ें — आपकी अनुमति के बिना कुछ दर्ज नहीं होता।';

  @override
  String get financeReflectNotifTitle => 'पैसों पर 2 मिनट का चिंतन';

  @override
  String get financeReflectNotifBody =>
      'सप्ताह खत्म हो रहा है — एक नज़र डालें कि पैसे कहाँ गए।';

  @override
  String get brainInsightHideWrong => 'गलत · छिपाएँ';

  @override
  String get brainMiniChartInsufficient => 'डेटा पर्याप्त नहीं है';

  @override
  String get brainAskFieldHint => 'अपने ब्रेन से कोई सवाल पूछें…';

  @override
  String get brainAnswerNeedsModel =>
      'AI उपलब्ध नहीं है। आपका सहेजा डेटा और स्थानीय पैटर्न उपलब्ध हैं।';

  @override
  String get brainAnswerRoleTag => 'ब्रेन';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 सेल पर आधारित — केवल आपका डेटा।';
  }

  @override
  String get brainSettingsTopBar => 'ब्रेन सेटिंग';

  @override
  String get brainSettingsSubtitle =>
      'ब्रेन की उपलब्धता, स्थानीय स्टोरेज और गोपनीयता के विकल्प सँभालें।';

  @override
  String get brainSettingsPrivacySection => '🔒 गोपनीयता';

  @override
  String get brainSettingsPreparing => 'तैयार हो रहा है…';

  @override
  String get brainSettingsCycleSection => '🩸 मासिक धर्म / चक्र ट्रैकिंग';

  @override
  String get brainSettingsCycleDesc =>
      'यह पूरी तरह आपके डिवाइस पर रहता है। इसे चालू करने पर आज की स्क्रीन पर चक्र कार्ड दिखेगा; चक्र के चरण की जानकारी मनोदशा और नींद के साथ आपके विश्लेषण में शामिल होगी।';

  @override
  String get brainSettingsOpenCycleTracking => 'चक्र ट्रैकिंग चालू करें';

  @override
  String get brainSettingsCycleCardOpened =>
      'आज की स्क्रीन पर चक्र कार्ड चालू कर दिया गया है।';

  @override
  String get brainSettingsStatsSection => '📊 ब्रेन के आँकड़े';

  @override
  String get brainSettingsReportDesc =>
      'AI का कोई जवाब गलत या अनुचित लगा? उसे चिह्नित करें — आपकी रिपोर्ट इसी डिवाइस पर निजी रहती है।';

  @override
  String get aiReportTitle => 'AI के जवाब की रिपोर्ट करें';

  @override
  String get aiReportSubtitle =>
      'गलत या अनुचित AI जवाब को चिह्नित करें। आपकी रिपोर्ट इस डिवाइस पर सहेजी जाती है; आप चाहें तो इसे खुद ईमेल से सपोर्ट को भी भेज सकते हैं।';

  @override
  String get aiReportReasonInaccurate => 'गलत';

  @override
  String get aiReportReasonInappropriate => 'अनुचित';

  @override
  String get aiReportReasonUnhelpful => 'काम का नहीं';

  @override
  String get aiReportReasonOther => 'अन्य';

  @override
  String get aiReportNoteHint => 'जानकारी जोड़ें (वैकल्पिक)';

  @override
  String get aiReportSubmit => 'रिपोर्ट सहेजें';

  @override
  String get aiReportSaved =>
      'धन्यवाद — आपकी रिपोर्ट इस डिवाइस पर सहेज दी गई है।';

  @override
  String get brainSettingsResetSection => '🗑 ब्रेन रीसेट करें';

  @override
  String get brainSettingsResetDesc =>
      'आपके ब्रेन के सभी जानकारी वाले सेल हमेशा के लिए मिटा देता है। इसे वापस नहीं किया जा सकता — सावधानी बरतें।';

  @override
  String get brainSettingsResetting => 'रीसेट हो रहा है…';

  @override
  String get brainSettingsResetButton => 'ब्रेन रीसेट करें';

  @override
  String get brainSettingsDisclaimerPlain =>
      'आपका ब्रेन इसी डिवाइस पर रहता है; ऑनलाइन AI को हर अनुरोध में केवल वही टेक्स्ट मिलता है जिसकी आप अनुमति देते हैं। सुझाव केवल जानकारी के लिए हैं; ये चिकित्सा या निवेश की सलाह नहीं हैं।';

  @override
  String get brainSettingsDisclaimer =>
      'ब्रेन के सुझाव ऐप में उपलब्ध जानकारी पर आधारित हैं। ये केवल जानकारी के लिए हैं, निदान या निवेश की सलाह नहीं।';

  @override
  String get brainSettingsPrivacyCard =>
      'ब्रेन के रिकॉर्ड इस डिवाइस पर रखे जाते हैं। स्टोरेज की स्थिति यहाँ दिखाई जाती है, जिसमें रिकॉर्ड अस्थायी होने की चेतावनी भी शामिल है। वैकल्पिक ऑनलाइन AI को हर अनुरोध के लिए केवल आपका मंज़ूर किया पाठ भेजा जाता है; क्लाउड सिंक और बाहरी डेटा स्रोत अलग चुनाव हैं।';

  @override
  String get brainStorageFallbackWarning =>
      'इस डिवाइस पर एन्क्रिप्टेड ब्रेन डेटाबेस खुल नहीं सका, इसलिए ब्रेन अस्थायी मेमोरी में चल रहा है: इस सत्र में लिखी गई कोई भी जानकारी सहेजी नहीं जाती और ऐप बंद करने पर मिट जाएगी। आम तौर पर ऐप फिर शुरू करने से यह ठीक हो जाता है।';

  @override
  String get brainSettingsModelLabel => 'मॉडल';

  @override
  String get brainSettingsTierLabel => 'स्तर';

  @override
  String get brainSettingsStatusLabel => 'स्थिति';

  @override
  String get brainSettingsStatusLoaded => 'लोड हो गया';

  @override
  String get brainSettingsCapabilitiesLabel => 'क्षमताएँ';

  @override
  String get brainTierBasic => 'बेसिक (केवल पाठ)';

  @override
  String get brainTierStandard => 'स्टैंडर्ड (पाठ + RAG)';

  @override
  String get brainTierFull => 'पूर्ण (मल्टीमोडल)';

  @override
  String get brainTierNone => 'कोई नहीं';

  @override
  String get brainCapabilityGenerate => 'पाठ तैयार करना';

  @override
  String get brainCapabilityEmbed => 'अर्थ के आधार पर खोज';

  @override
  String get brainCapabilityFunctionCall => 'संरचित जानकारी निकालना';

  @override
  String get brainCapabilityTranscribe => 'आवाज़ से पाठ';

  @override
  String get brainCapabilityVision => 'दृश्य जानकारी समझना';

  @override
  String get brainSettingsCellCountEmpty =>
      'आपके ब्रेन में अभी कोई जानकारी वाला सेल नहीं है। “ब्रेन सेटअप” से जानकारी जोड़ें या “Z-रिपोर्ट” में अपने दिन को प्रोसेस करें।';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जानकारी वाले सेल हैं',
      one: '$count जानकारी वाला सेल है',
    );
    return 'आपके ब्रेन में $_temp0।';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'मॉडल लोड नहीं हो सका। डिवाइस में उपलब्ध मेमोरी जाँचें। नए डाउनलोड के लिए नेटवर्क कनेक्शन, डाउनलोड की सहमति और सत्यापित Hugging Face क्रेडेंशियल चाहिए। आप फिर कोशिश कर सकते हैं।';

  @override
  String get brainSettingsResetDone => 'आपका ब्रेन रीसेट हो गया है।';

  @override
  String get brainSettingsResetDialogBody =>
      'आपके ब्रेन के सभी जानकारी वाले सेल (स्वास्थ्य प्रोफ़ाइल, लक्ष्य, प्रोसेस किए गए दिन, निकाले गए पैटर्न) हमेशा के लिए मिटा दिए जाएँगे।';

  @override
  String get brainSettingsResetIrreversible =>
      'इस कार्रवाई को वापस नहीं किया जा सकता।';

  @override
  String get brainSettingsCancel => 'रद्द करें';

  @override
  String get brainSetupTopBar => 'ब्रेन सेटअप';

  @override
  String get brainSetupTitle => 'अपने ब्रेन को शुरुआती जानकारी दें';

  @override
  String get brainSetupSubtitle =>
      'आपकी दी गई जानकारी आपके डिवाइस पर रहती है और आपका निजी ब्रेन बनाती है। इसे ऑनलाइन AI अनुरोधों के साथ अपने-आप नहीं जोड़ा जाता — वैकल्पिक AI हर बार केवल वही पाठ भेजता है जिसे आप मंज़ूर करते हैं। जितना चाहें उतना बताएँ, सब कुछ वैकल्पिक है।';

  @override
  String get privacyHook3 =>
      'वैकल्पिक ऑनलाइन AI के लिए कनेक्शन और हर अनुरोध के ठीक उसी पाठ की आपकी मंज़ूरी चाहिए। मंज़ूरी में प्रदाता और मॉडल का नाम दिया जाता है। हाथ से प्रविष्टियाँ AI के बिना भी काम करती हैं।';

  @override
  String get brainSetupHealthSection => '🩺 स्वास्थ्य प्रोफ़ाइल';

  @override
  String get brainSetupHealthDesc =>
      'ताकि ब्रेन अपने सुझावों को सुरक्षित रख सके — आपकी जोड़ी जानकारी निदान नहीं, केवल संदर्भ है।';

  @override
  String get brainSetupDiseasesLabel => 'स्वास्थ्य स्थितियाँ';

  @override
  String get brainSetupDiseasesHint => 'जैसे टाइप 2 मधुमेह';

  @override
  String get brainSetupAllergiesLabel => 'एलर्जी';

  @override
  String get brainSetupAllergiesHint => 'जैसे मूँगफली, पराग';

  @override
  String get brainSetupMedicationsLabel => 'दवाएँ';

  @override
  String get brainSetupMedicationsHint => 'जैसे Metformin';

  @override
  String get brainSetupSupplementsLabel => 'पूरक आहार';

  @override
  String get brainSetupSupplementsHint => 'जैसे विटामिन D, ओमेगा-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 अभी का मैं';

  @override
  String get brainSetupCurrentSelfHint => 'इस समय आप खुद का वर्णन कैसे करेंगे?';

  @override
  String get brainSetupDreamSelfSection => '✨ वह मैं, जो बनना चाहता हूँ';

  @override
  String get brainSetupDreamSelfHint => 'आप कैसा व्यक्ति बनना चाहते हैं?';

  @override
  String get brainSetupGoalsSection => '🎯 लक्ष्य';

  @override
  String get brainSetupGoalsDesc => 'ठोस या अमूर्त, दोनों तरह के हो सकते हैं।';

  @override
  String get brainSetupGoalsLabel => 'आपके लक्ष्य';

  @override
  String get brainSetupGoalsHint => 'मैराथन दौड़ना / स्क्रीन पर कम समय…';

  @override
  String get brainSetupSeeding => 'ब्रेन तैयार हो रहा है…';

  @override
  String get brainSetupBuildButton => 'मेरा ब्रेन बनाएँ';

  @override
  String get brainSetupSkipButton => 'अभी छोड़ें';

  @override
  String get brainSetupNeedAtLeastOne =>
      'अपना ब्रेन बनाने के लिए कम से कम एक जानकारी जोड़ें (स्वास्थ्य स्थिति, लक्ष्य या “अभी का मैं”)।';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जानकारियों',
      one: '$count जानकारी',
    );
    return '$_temp0 से आपका ब्रेन तैयार हुआ।';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जानकारियों',
      one: '$count जानकारी',
    );
    return '$_temp0 से आपका ब्रेन तैयार हुआ। अब यह केवल आपके डेटा के आधार पर आपके दिनों को समझने के लिए तैयार है।';
  }

  @override
  String get brainSetupResultEmpty =>
      'ब्रेन में जोड़ने के लिए कोई जानकारी नहीं मिली। चाहें तो फ़ील्ड भरकर फिर कोशिश करें।';

  @override
  String get brainSetupResultRoleTag => 'ब्रेन · तैयार';

  @override
  String get brainSetupDisclaimer =>
      'आपकी दी गई जानकारी आपके डिवाइस पर रहती है। सुझाव केवल जानकारी के लिए हैं; ये निदान या निवेश की सलाह नहीं हैं।';

  @override
  String get brainSetupAddButton => 'जोड़ें';

  @override
  String get brainZReportMicFailed =>
      'माइक्रोफ़ोन शुरू नहीं हो सका — रिकॉर्डिंग शुरू नहीं हुई और कुछ भी रिकॉर्ड नहीं किया गया। माइक्रोफ़ोन की अनुमति जाँचें या नीचे अपने दिन के बारे में लिखें।';

  @override
  String get brainZReportMicDenied =>
      'माइक्रोफ़ोन की अनुमति अस्वीकार कर दी गई, इसलिए रिकॉर्डिंग शुरू नहीं हुई। अनुमति देने के लिए सेटिंग्स खोलें, इस ऐप की अनुमतियों में माइक्रोफ़ोन चालू करें — या नीचे अपना दिन टाइप करें।';

  @override
  String get brainZReportMicOpenSettings => 'सेटिंग्स खोलें';

  @override
  String get brainZReportPhotoPrompt =>
      'इस तस्वीर में दिख रहे खाने और पेय का लगभग कितनी मात्रा है, इसके साथ वर्णन करें। एक छोटे वाक्य में जवाब दें। पक्का न हो तो अनुमान लगाने के बजाय ऐसा ही बताएँ।';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'कुछ तस्वीरों का विश्लेषण नहीं हो सका और उन्हें शामिल नहीं किया गया। प्रोसेस करने से पहले ऊपर का पाठ जाँचें।';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'आपकी तस्वीरों का विश्लेषण नहीं हुआ: तस्वीरों का विश्लेषण अभी उपलब्ध नहीं है। उन्हें आज की रिपोर्ट में नहीं जोड़ा गया।';

  @override
  String get brainZReportAbsentValue => 'नहीं हुआ';

  @override
  String get brainZReportTopBar => 'Z-रिपोर्ट';

  @override
  String get brainZReportTitle => 'अपने दिन को ब्रेन में प्रोसेस करें';

  @override
  String get brainZReportSubtitle =>
      'शाम को अपने दिन का वर्णन कुछ वाक्यों में करें — ब्रेन केवल आपके डेटा से सीखता है, जो आपके डिवाइस पर रहता है। अगर आप इसे प्रोसेस करने के लिए ऑनलाइन AI इस्तेमाल करते हैं, तो केवल वही टेक्स्ट भेजा जाता है जिसकी आप अनुमति देते हैं।';

  @override
  String get brainZReportVoiceSection => '🎙 आवाज़ की रिपोर्ट';

  @override
  String get brainZReportVoiceDesc =>
      'रिकॉर्डिंग शुरू करें, अपने दिन के बारे में बोलें और रोकें। पाठ में बदलने के बाद आप उसे नीचे संपादित कर सकते हैं — या खुद लिख सकते हैं।';

  @override
  String get brainZReportFoodSection => '🍽 खाने की तस्वीर';

  @override
  String get brainZReportFoodDesc =>
      'अपने भोजन की तस्वीर लें — AI तैयार होने पर वह हर तस्वीर का अपने आप विश्लेषण करता है (खाने का प्रकार + मात्रा)।';

  @override
  String get brainZReportTakePhoto => 'तस्वीर लें';

  @override
  String get brainZReportPickGallery => 'गैलरी से चुनें';

  @override
  String get brainZReportAutoAnalyzed =>
      'AI तैयार होने पर अपने आप विश्लेषण किया जाता है।';

  @override
  String get brainZReportProcessSection => '📝 दिन को प्रोसेस करें';

  @override
  String get brainZReportProcessing => 'ब्रेन प्रोसेस कर रहा है…';

  @override
  String get brainZReportEmptyNote =>
      'प्रोसेस करने के लिए पहले अपने दिन के बारे में कुछ वाक्य लिखें या खाने की तस्वीर जोड़ें।';

  @override
  String get brainZReportNoMetrics =>
      'इस रिपोर्ट से अभी कोई मापने योग्य जानकारी नहीं निकाली जा सकी।';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count माप ब्रेन में प्रोसेस किए गए',
      one: '$count माप ब्रेन में प्रोसेस किया गया',
    );
    return '$_temp0। आपका दिन अब अलग-अलग क्षेत्रों के पैटर्न का हिस्सा है।';
  }

  @override
  String get brainZReportResultRoleTag => 'ब्रेन · प्रोसेस किया गया';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'इन मापों की पुष्टि बाकी है (दोहरी गिनती संभव है): $metrics।';
  }

  @override
  String get brainZReportTranscriptHint =>
      'आज आपने क्या किया? जैसे “मैंने 2 लीटर पानी पिया, 8,000 कदम चला, शाम को 30 मिनट टहला…”';

  @override
  String get brainZReportTranscribing => 'आवाज़ को पाठ में बदला जा रहा है…';

  @override
  String get brainZReportStopRecording => 'रिकॉर्डिंग रोकें';

  @override
  String get brainZReportStartRecording => 'रिकॉर्डिंग शुरू करें';

  @override
  String get brainZReportRecordingPulse => 'रिकॉर्ड हो रहा है';

  @override
  String get brainZReportDisclaimer =>
      'सुझाव केवल जानकारी के लिए हैं; ये निदान या निवेश की सलाह नहीं हैं।';

  @override
  String get brainCycleOptInQuestion =>
      'क्या आप मासिक धर्म / चक्र ट्रैक करना चाहेंगे?';

  @override
  String get brainCycleOptInPrivacy =>
      'यह पूरी तरह आपके डिवाइस पर रहता है और कभी बाहर नहीं जाता। आप इसे कभी भी बंद कर सकते हैं और सारा डेटा मिटा सकते हैं।';

  @override
  String get brainCycleOptInYes => 'हाँ, सेटअप करें';

  @override
  String get brainCycleOptInNo => 'नहीं';

  @override
  String get brainCycleOptInSkip => 'अभी छोड़ें';

  @override
  String get brainCycleSetupTitle => 'चक्र सेटअप';

  @override
  String get brainCycleAvgLength => 'चक्र की औसत अवधि';

  @override
  String get brainCycleLastPeriodStart => 'पिछले मासिक धर्म की शुरुआत';

  @override
  String get brainCycleRegularityLabel => 'नियमितता';

  @override
  String get brainCycleStatusOptional => 'स्थिति (वैकल्पिक)';

  @override
  String get brainCycleClear => 'साफ़ करें';

  @override
  String get brainCycleSaving => 'सहेजा जा रहा है…';

  @override
  String get brainCycleSave => 'सहेजें';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0 दिन';
  }

  @override
  String get brainCycleChange => 'बदलें';

  @override
  String get brainCycleTodaysPhase => 'आज का चरण';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'पिछली जांच · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'मान';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'संदर्भ $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'यह मान';

  @override
  String get saglikDetayStringsConsultTag => 'डॉक्टर से बात करें';

  @override
  String get saglikDetayStringsRecoveryToday => 'रिकवरी · आज';

  @override
  String get saglikDetayStringsFactors => 'कारक';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'नींद, HRV या हार्ट रेट का डेटा उपलब्ध होने पर रिकवरी यहां दिखेगी।';

  @override
  String get saglikDetayStringsStressDailyEmpty =>
      'अभी कोई तनाव रिकॉर्ड नहीं है।';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'विश्लेषण · ताज़ा';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf प्रदर्शन · $def पोषण और मेटाबॉलिक';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'विश्लेषण';

  @override
  String get saglikDetayStringsSeverityAlert => 'चेतावनी';

  @override
  String get saglikDetayStringsSeverityWarning => 'ध्यान दें';

  @override
  String get saglikDetayStringsSeverityNudge => 'सुझाव';

  @override
  String get saglikDetayStringsSeverityInfo => 'जानकारी';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'ट्रेनिंग';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'पोषण';

  @override
  String get saglikDetayStringsProgramMedsTab => 'दवाइयां';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'दिनचर्या';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'यह स्क्रीन आपका सहेजा हुआ प्रोग्राम दिखाती है। चैट से इसे बदलने की सुविधा जल्द आ रही है।';

  @override
  String get saglikDetayStringsProgramActive => 'सक्रिय';

  @override
  String get saglikDetayStringsProgramPaused => 'रुका हुआ';

  @override
  String get brainCycleEdit => 'बदलें';

  @override
  String get brainCycleLengthRow => 'चक्र की अवधि';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 दिन';
  }

  @override
  String get brainCycleStatusRow => 'स्थिति';

  @override
  String get brainCycleRegularityRegular => 'नियमित';

  @override
  String get brainCycleRegularityIrregular => 'अनियमित';

  @override
  String get brainCycleStatusPregnancy => 'गर्भावस्था';

  @override
  String get brainCycleStatusBreastfeeding => 'स्तनपान';

  @override
  String get brainCycleStatusBirthControl => 'गर्भनिरोध';

  @override
  String get brainCycleStatusPerimenopause => 'पेरिमेनोपॉज़';

  @override
  String get brainCycleSyncAction => 'स्वास्थ्य डेटा से अपडेट करें';

  @override
  String get brainCycleSyncDialogTitle => 'चक्र की आधार तारीख अपडेट करें?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'आपके स्वास्थ्य डेटा में पिछले मासिक धर्म की शुरुआत $date दिखाई गई है। चक्र की आधार तारीख इस तारीख से अपडेट करें?';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'अपडेट करें';

  @override
  String get brainCycleSyncDialogCancel => 'रद्द करें';

  @override
  String get brainCycleSyncNoData =>
      'आपके स्वास्थ्य डेटा में मासिक धर्म का कोई रिकॉर्ड नहीं मिला।';

  @override
  String get brainCycleSyncDenied =>
      'अनुमति नहीं मिली। सिंक करने के लिए स्वास्थ्य सेटिंग में पहुँच चालू करें।';

  @override
  String get brainCycleSyncPrivacyNote =>
      'सीधे Apple Health / Health Connect से पढ़ता है। कुछ भी आपके डिवाइस से बाहर नहीं जाता।';

  @override
  String get brainMoodErrorRead =>
      'अभी पढ़ा नहीं जा सका। आपका डेटा डिवाइस पर सुरक्षित है।';

  @override
  String get brainMoodRetry => 'फिर कोशिश करें';

  @override
  String get brainMoodTodayLabel => 'आज';

  @override
  String get brainMoodEditLink => 'बदलें';

  @override
  String get brainMoodRow => 'आपकी मनोदशा';

  @override
  String get brainEnergyRow => 'ऊर्जा';

  @override
  String get brainMoodFormTitle => 'आज आप कैसा महसूस कर रहे हैं?';

  @override
  String get brainMoodLabel => 'मनोदशा';

  @override
  String get brainMoodFactorsLabel => 'असर डालने वाले कारण';

  @override
  String get brainMoodFactorsHide => 'छिपाएँ';

  @override
  String get brainMoodFactorsAdd => 'जोड़ें';

  @override
  String get brainMoodSaving => 'सहेजा जा रहा है…';

  @override
  String get brainMoodSave => 'सहेजें';

  @override
  String get brainMoodHistoryDisconnected =>
      'कनेक्ट नहीं हो सका। आपका डेटा डिवाइस पर सुरक्षित है।';

  @override
  String get brainMoodHistoryEmpty =>
      'आपने अभी मनोदशा की कोई प्रविष्टि नहीं की है। अपनी पहली प्रविष्टि करें।';

  @override
  String get brainMoodHistoryLast30 => 'पिछले 30 दिन';

  @override
  String get brainMoodHistorySubtitle =>
      'हर दिन आपकी मनोदशा। अधिक मान = बेहतर।';

  @override
  String get brainMoodHistoryRecentEntries => 'हाल की प्रविष्टियाँ';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · ऊर्जा $energy/5';
  }

  @override
  String get brainStreakCurrent => 'मौजूदा सिलसिला';

  @override
  String get brainStreakLongest => 'सबसे लंबा';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'फिर शुरू करें — आपका सबसे अच्छा सिलसिला $_temp0 दिन था 💪';
  }

  @override
  String get brainStreakOneDay => '1 दिन';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 दिन';
  }

  @override
  String get brainStreakFreezeActive =>
      'फ़्रीज़ चालू है — आपका सिलसिला सुरक्षित है';

  @override
  String get brainStreakHeatmapEmpty =>
      'अभी डेटा नहीं है। अपना पहला दिन पूरा करें।';

  @override
  String get brainStreakLegendCompleted => 'पूरा किया गया';

  @override
  String get brainStreakLegendSkipped => 'छोड़ा गया';

  @override
  String get brainStreakLegendMissed => 'चूक गया';

  @override
  String get brainStreakBadgeDay => 'दिन';

  @override
  String get brainDomainAddAction => '+ जोड़ें';

  @override
  String get brainDomainTodayLabel => 'आज';

  @override
  String get brainDomainDailySummaryEmpty =>
      'आज का सारांश अभी नहीं है। दिन के साथ-साथ इसमें जानकारी जुड़ती जाएगी।';

  @override
  String get educationAreaTitle => 'क्षेत्र · शिक्षा';

  @override
  String get educationPillToday => 'आज';

  @override
  String get educationPillCourses => 'पाठ्यक्रम';

  @override
  String get educationPillBooks => 'किताबें';

  @override
  String get educationCoursesEmpty => 'आपने अभी कोई पाठ्यक्रम नहीं जोड़ा है।';

  @override
  String get educationBooksEmpty => 'आपने अभी कोई किताब नहीं जोड़ी है।';

  @override
  String get lifeDailySummaryTitle => 'दैनिक सारांश';

  @override
  String get domainContentEmptyDefault =>
      'अभी डेटा नहीं है। अपनी पहली प्रविष्टि करें।';

  @override
  String get healthRoleCoach => 'कोच';

  @override
  String get brainMetricWater => 'पानी';

  @override
  String get brainMetricSleep => 'नींद';

  @override
  String get brainMetricSteps => 'कदम';

  @override
  String get brainMetricMood => 'मनोदशा';

  @override
  String get brainMetricWorkout => 'व्यायाम';

  @override
  String get brainMetricWeight => 'वज़न';

  @override
  String get brainMetricCaffeine => 'कैफ़ीन';

  @override
  String get brainMetricScreenTime => 'स्क्रीन पर बिताया समय';

  @override
  String get brainMetricMeditation => 'ध्यान';

  @override
  String get brainMetricReading => 'पढ़ना';

  @override
  String get brainMetricGratitude => 'कृतज्ञता';

  @override
  String get brainMetricEnergy => 'ऊर्जा';

  @override
  String get brainMetricCyclePhase => 'चक्र का चरण';

  @override
  String get brainMetricCalories => 'कैलोरी';

  @override
  String get brainMetricAnxiety => 'चिंता';

  @override
  String get brainMetricHeight => 'लंबाई';

  @override
  String get brainMetricSpending => 'खर्च';

  @override
  String get mcpApproveUnnamed =>
      'कुछ रिकॉर्ड साझा नहीं किए जाते: यह पक्का नहीं है कि आपने उन्हें खुद दर्ज किया है, या ऐप के पास आपकी भाषा में उनके लिए कोई नाम नहीं है।';

  @override
  String get educationPillPomodoro => 'पोमोडोरो';

  @override
  String get educationPillPlan => 'योजना';

  @override
  String get educationPillReview => 'समीक्षा';

  @override
  String get educationAddTaskTemplateChip => 'काम / टेम्पलेट जोड़ें';

  @override
  String get educationHubSheetTitle => 'शिक्षा · काम / टेम्पलेट जोड़ें';

  @override
  String get educationHubSheetSubtitle =>
      'तुरंत काम जोड़ें, तैयार टेम्पलेट चुनें या उन्नत साधन इस्तेमाल करें।';

  @override
  String get educationSectionQuickAdd => 'तुरंत जोड़ें';

  @override
  String get educationHubNewTaskTitle => 'नया काम';

  @override
  String get educationHubNewTaskSub => 'पाठ्यक्रम, किताब, असाइनमेंट जोड़ें';

  @override
  String get educationHubNewBookTitle => 'नई किताब';

  @override
  String get educationHubNewBookSub => 'पढ़ने की सूची में जोड़ें';

  @override
  String get educationSectionStudyTemplates => 'पढ़ाई के टेम्पलेट';

  @override
  String get educationHubPomodoroVariantsTitle => 'Pomodoro के रूप';

  @override
  String get educationHubPomodoroVariantsSub =>
      'क्लासिक 25/5, 52/17, 90 मिनट · 5 रूप';

  @override
  String get educationHubStudyTechniquesTitle => 'पढ़ाई की तकनीकें';

  @override
  String get educationHubStudyTechniquesSub =>
      'अंतराल पर दोहराना, सक्रिय स्मरण, Feynman';

  @override
  String get educationSectionAdvancedTools => 'उन्नत साधन';

  @override
  String get educationHubWeeklyPlanningTitle => 'साप्ताहिक योजना';

  @override
  String get educationHubWeeklyPlanningSub =>
      'पाठ्यक्रम के अनुसार साप्ताहिक पढ़ाई के लक्ष्य';

  @override
  String get educationHubWeeklyReviewTitle => 'साप्ताहिक समीक्षा';

  @override
  String get educationHubWeeklyReviewSub =>
      'दर्ज पढ़ाई के समय की अपनी साप्ताहिक योजना से तुलना करें';

  @override
  String get educationHubRoutineTemplatesTitle => 'दिनचर्या के टेम्पलेट';

  @override
  String get educationHubRoutineTemplatesSub => 'सुबह के पढ़ाई सत्र';

  @override
  String get educationHubHistoryTitle => 'इतिहास';

  @override
  String get educationHubHistorySub => 'दर्ज पढ़ाई का इतिहास';

  @override
  String get educationHeroThisWeek => 'इस सप्ताह';

  @override
  String get educationHeroStudyLabel => 'पढ़ाई की';

  @override
  String get educationPomodoroAppBar => 'शिक्षा · Pomodoro';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'सत्र $session · $_temp0 मिनट बाकी।';
  }

  @override
  String get educationPomodoroFocusMode => 'एकाग्रता मोड';

  @override
  String get educationPomodoroShortBreak => 'छोटा विराम';

  @override
  String get educationPomodoroLongBreak => 'लंबा विराम';

  @override
  String get educationPomodoroPause => 'रोकें';

  @override
  String get educationPomodoroResume => 'फिर शुरू करें';

  @override
  String get educationPomodoroBreak => 'विराम';

  @override
  String get educationPomodoroReset => 'रीसेट करें';

  @override
  String get educationPomodoroTodaySessions => 'आज के पढ़ाई रिकॉर्ड';

  @override
  String get educationPomodoroTodayTotalFocus => 'आज पढ़ाई का समय';

  @override
  String get educationHistoryAppBar => 'शिक्षा · इतिहास';

  @override
  String get educationHistoryStudyHistory => 'पढ़ाई का इतिहास';

  @override
  String get educationHistorySubtitle => 'निरंतरता और हाल के सप्ताह।';

  @override
  String get educationHistoryEmpty =>
      'अभी पढ़ाई का समय दर्ज नहीं है। पूरे हुए Pomodoro सत्रों और आपके दर्ज किए पढ़ाई रिकॉर्ड से यहाँ इतिहास बनेगा।';

  @override
  String get educationHistoryRecentWeeks => 'हाल के सप्ताह';

  @override
  String get educationHistoryThisWeek => 'इस सप्ताह';

  @override
  String get educationHistoryLastWeek => 'पिछले सप्ताह';

  @override
  String get educationHistoryTwoWeeksAgo => '2 सप्ताह पहले';

  @override
  String get educationHistoryThreeWeeksAgo => '3 सप्ताह पहले';

  @override
  String get educationHistoryConsistencyHeatmap => 'निरंतरता का हीटमैप';

  @override
  String get educationHistoryLast90Days => 'पिछले 90 दिन';

  @override
  String get educationRoutineEditorAppBar => 'शिक्षा · समय-सारणी बदलें';

  @override
  String get educationRoutineEditorNoBlocks => 'इस दिन के लिए कोई सत्र नहीं है';

  @override
  String get educationRoutineEditorAddBlock => 'सत्र जोड़ें';

  @override
  String get educationRoutineEditorNewBlock => 'नया सत्र';

  @override
  String get educationRoutineEditorAddStudyBlock => 'पढ़ाई का सत्र जोड़ें';

  @override
  String get educationRoutineEditorTitleHint => 'शीर्षक (जैसे सुबह की पढ़ाई)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'शुरुआत: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'समाप्ति: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'विषय (वैकल्पिक)';

  @override
  String get educationTaskDetailTitleFallback => 'काम';

  @override
  String get educationTaskDetailNotFound => 'काम नहीं मिला।';

  @override
  String get educationTaskDetailNoEstimate => 'अनुमान नहीं है';

  @override
  String get educationTaskDetailCompleted => 'पूरा हुआ';

  @override
  String get educationTaskDetailInProgress => 'जारी है';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'आज $minutes मिनट काम किया';
  }

  @override
  String get educationTaskDetailProgress => 'प्रगति';

  @override
  String get educationTaskDetailAddSession => 'पढ़ाई का सत्र जोड़ें';

  @override
  String get educationTaskDetailMinutesHint => 'मिनट';

  @override
  String get educationTaskDetailAddSessionButton => 'सत्र जोड़ें';

  @override
  String get educationTaskDetailMarkCompleted => 'पूरा हुआ चिह्नित करें';

  @override
  String get educationTaskDetailTaskCompleted => 'काम पूरा हुआ';

  @override
  String get educationTaskDetailTodayActivity => 'आज की गतिविधि';

  @override
  String get saglikStringsSleepDetail => 'नींद का विवरण';

  @override
  String get saglikStringsWeek => 'सप्ताह';

  @override
  String get saglikStringsMonth => 'महीना';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'पिछली $days रातें',
      one: 'पिछली $days रात',
    );
    return '$_temp0 · औसत';
  }

  @override
  String get saglikStringsSleepBest => 'सबसे अच्छी';

  @override
  String get saglikStringsSleepShortest => 'सबसे छोटी';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'पिछली $days रातें',
      one: 'पिछली $days रात',
    );
    return '$_temp0';
  }

  @override
  String get saglikStringsSleepTarget7 => 'लक्ष्य 7 घं';

  @override
  String get saglikStringsLastNight => 'बीती रात';

  @override
  String get saglikStringsSleepTotal => 'सोने का समय';

  @override
  String get saglikStringsSleepInBed => 'बिस्तर पर';

  @override
  String get saglikStringsSleepScore => 'नींद का स्कोर';

  @override
  String get saglikStringsSleepScoreHow =>
      'आप कितनी देर सोए और, जहाँ पता हो, बिस्तर पर बिताए समय का कितना हिस्सा सोए। हर रात अपने आप में गिनी जाती है।';

  @override
  String get saglikStringsSleepAwake => 'जागते हुए';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'आखिरी रिकॉर्ड · $day/$month';
  }

  @override
  String get saglikStringsSleepEfficiency => 'दक्षता';

  @override
  String get saglikStringsSleepEmpty =>
      'अभी कोई नींद का रिकॉर्ड नहीं है। आप चैट में बता सकते हैं।';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'इस अवधि में आपकी औसत नींद लक्ष्य से $pct% कम है।';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights दर्ज रातों का औसत',
      one: '$nights दर्ज रात',
    );
    return '$_temp0 आपके लक्ष्य के बराबर या उससे ऊपर है।';
  }

  @override
  String get saglikStringsHourUnit => 'घं';

  @override
  String get saglikStringsMinUnit => 'मिनट';

  @override
  String get saglikStringsNoData => 'अभी कोई डेटा नहीं है।';

  @override
  String get saglikStringsStressFactors => 'कारक';

  @override
  String get saglikStringsStressNoInputsNote =>
      'स्कोर सिर्फ़ आपके डिवाइस और रिकॉर्ड के डेटा से बनता है; जो कारक नहीं मिलते उन्हें डिफ़ॉल्ट मान से गिना जाता है।';

  @override
  String get saglikStringsMedsTaken => 'ली गई';

  @override
  String get saglikStringsMedsPending => 'बाकी';

  @override
  String get saglikStringsMedsEmpty =>
      'आज के लिए कोई दवा या सप्लीमेंट योजना नहीं है।';

  @override
  String get saglikStringsMealsEmpty => 'आज के लिए कोई भोजन योजना नहीं है।';

  @override
  String get saglikStringsWaterToday => 'पानी · आज';

  @override
  String get saglikStringsWaterEmpty =>
      'आज अभी तक पानी का कोई रिकॉर्ड नहीं है।';

  @override
  String get saglikStringsWaterLogs => 'आज के रिकॉर्ड';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'लक्ष्य $ml मिली';
  }

  @override
  String get saglikStringsWorkoutRest => 'आज आराम का दिन है।';

  @override
  String get saglikStringsProgramToday => 'आज का प्रोग्राम';

  @override
  String get saglikStringsCardioEmpty =>
      'आज के लिए कोई कार्डियो योजना नहीं है।';

  @override
  String get saglikStringsStretchEmpty =>
      'आज के लिए कोई स्ट्रेचिंग योजना नहीं है।';

  @override
  String get saglikStringsDone => 'ठीक है';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes मिनट काम किया';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes मिनट · $percent% सहेजा गया';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'शिक्षा · माप';

  @override
  String get educationTrackerDetailNotFound => 'माप नहीं मिला।';

  @override
  String get educationTrackerDetailCurrentProgress => 'मौजूदा प्रगति';

  @override
  String get educationTrackerDetailThisWeek => 'इस सप्ताह';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'लक्ष्य से $_temp0 मिनट पीछे';
  }

  @override
  String get educationTrackerDetailOnPlan => 'योजना के अनुसार';

  @override
  String get educationTrackerDetailGoals => 'लक्ष्य';

  @override
  String get educationTrackerDetailWeeklyGoal => 'साप्ताहिक लक्ष्य';

  @override
  String get educationTrackerDetailMonthlyGoal => 'मासिक लक्ष्य';

  @override
  String get educationTrackerDetailDeadline => 'अंतिम तारीख';

  @override
  String get educationTrackerDetailHealthScore => 'माप स्थिति का स्कोर';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'स्कोर: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat =>
      '• सब कुछ बढ़िया दिख रहा है!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'स्कोर: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• नियमित रिकॉर्ड...';

  @override
  String get educationTrackerDetailForecast => 'लंबी अवधि का अनुमान';

  @override
  String get educationTrackerDetailForecastLocked =>
      'आपकी मौजूदा रफ़्तार (औसतन 140 मिनट/सप्ताह) से आप अपने सालाना लक्ष्य का लगभग 78% पूरा करेंगे।';

  @override
  String get educationTrackerDetailAdaptiveSuggestion =>
      'आपके अनुसार लक्ष्य का सुझाव';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'आप अपने साप्ताहिक लक्ष्य से बहुत आगे हैं ($percent%)! क्या इसे 10% बढ़ाएँ?';
  }

  @override
  String get educationTrackerDetailApply => 'लागू करें';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'कल की योजना में जोड़ें (+30 मिनट)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'साप्ताहिक पैकेज में जोड़ें';

  @override
  String get educationWeeklyReviewAppBar => 'शिक्षा · साप्ताहिक समीक्षा';

  @override
  String get educationWeeklyReviewExporting => 'रिपोर्ट एक्सपोर्ट हो रही है...';

  @override
  String get educationWeeklyReviewThisWeek => 'इस सप्ताह';

  @override
  String get educationWeeklyReviewSubtitle => 'आपका साप्ताहिक प्रदर्शन।';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'साप्ताहिक प्रदर्शन';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours पढ़ाई की';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'इस सप्ताह आपने अपने $score% लक्ष्य पूरे किए।';
  }

  @override
  String get educationWeeklyReviewBySubject => 'विषय के अनुसार';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI कोच · अगला सप्ताह';

  @override
  String get educationWeeklyReviewAutoAdjustGoals =>
      'लक्ष्य अपने आप समायोजित करें';

  @override
  String get educationAnalyticsAppBar => 'शिक्षा · विश्लेषण';

  @override
  String get educationAnalyticsSubtitle => 'आपके 30 दिनों का नक्शा।';

  @override
  String get educationAnalyticsKpiTotalHours => 'कुल घंटे';

  @override
  String get educationAnalyticsKpiActiveDays => 'सक्रिय दिन';

  @override
  String get educationAnalyticsKpiStreak => 'सिलसिला';

  @override
  String get educationAnalyticsKpiFocusPercent => 'एकाग्रता %';

  @override
  String get educationAnalyticsDailyHours => 'पिछले 30 दिन · रोज़ के घंटे';

  @override
  String get educationAnalyticsLegendLow => 'कम';

  @override
  String get educationAnalyticsLegendHigh => 'ज़्यादा';

  @override
  String get educationAnalyticsLegendToday => 'आज';

  @override
  String get educationAnalyticsFocusByHour =>
      'घंटे के अनुसार एकाग्रता की तीव्रता';

  @override
  String get educationAnalyticsSubjectDistribution =>
      'विषयों में समय का बँटवारा';

  @override
  String get educationAnalyticsFootnote =>
      'एकाग्रता % में Pomodoro के दौरान आए व्यवधान और फ़ोन का इस्तेमाल गिना जाता है। घंटे की तीव्रता पिछले 90 दिनों की चलती अवधि पर आधारित है।';

  @override
  String get educationWeeklyPlanAppBar => 'शिक्षा · साप्ताहिक योजना';

  @override
  String get educationWeeklyPlanGoalLabel => 'साप्ताहिक लक्ष्य';

  @override
  String get educationWeeklyPlanSetGoal => 'अपना लक्ष्य तय करें।';

  @override
  String get educationWeeklyPlanTotalHours => 'सप्ताह के कुल घंटे';

  @override
  String get educationWeeklyPlanAllocate => 'समय बाँटें';

  @override
  String get educationWeeklyPlanDistribute =>
      'अपने लक्ष्य के घंटों को सक्रिय पाठ्यक्रमों में बाँटें।';

  @override
  String get educationWeeklyPlanNoCourses =>
      'योजना बनाने के लिए कोई पाठ्यक्रम नहीं है।';

  @override
  String get educationWeeklyPlanSave => 'साप्ताहिक योजना सहेजें';

  @override
  String get educationWeeklyPlanSaved => 'योजना सहेजी गई!';

  @override
  String get financePillToday => 'आज';

  @override
  String get financePillPortfolio => 'पोर्टफ़ोलियो';

  @override
  String get financePillBudget => 'बजट';

  @override
  String get financePillGoals => 'लक्ष्य';

  @override
  String get financePillSubscriptions => 'सदस्यताएँ';

  @override
  String get financePillNews => 'समाचार';

  @override
  String get financeTopBarHome => 'क्षेत्र · वित्त';

  @override
  String get financeTopBarPortfolio => 'वित्त · पोर्टफ़ोलियो';

  @override
  String get financeTopBarBudget => 'वित्त · बजट';

  @override
  String get financeTopBarGoals => 'वित्त · लक्ष्य';

  @override
  String get financeTopBarNews => 'वित्त · समाचार';

  @override
  String get financeTopBarNewEntry => 'वित्त · नया लेन-देन';

  @override
  String get financeRoleTagFinance => 'वित्त';

  @override
  String get financeRoleTagPlanner => 'योजनाकार';

  @override
  String get financeRoleTagGuide => 'मार्गदर्शक';

  @override
  String get financeRoleTagCommentator => 'विश्लेषक';

  @override
  String get financeAddTransactionTemplateChip => 'लेन-देन / टेम्पलेट जोड़ें';

  @override
  String get financeHubSheetTitle => 'वित्त · लेन-देन / टेम्पलेट जोड़ें';

  @override
  String get financeHubSheetSubtitle =>
      'तुरंत लेन-देन जोड़ें, तैयार वित्तीय टेम्पलेट चुनें या प्रबंधन करें।';

  @override
  String get financeSectionQuickTransaction => 'तुरंत लेन-देन';

  @override
  String get financeHubQuickEntryTitle => 'तुरंत लेन-देन दर्ज करें';

  @override
  String get financeHubQuickEntrySub =>
      'आय, खर्च, ट्रांसफ़र · एक ही फ़ॉर्म में';

  @override
  String get financeSectionFinanceTemplates => 'वित्त के टेम्पलेट';

  @override
  String get financeHubBudgetSystemsTitle => 'बजट प्रणालियाँ';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20, शून्य-आधारित, लिफ़ाफ़ा · 4 प्रणालियाँ';

  @override
  String get financeHubInvestmentStrategiesTitle => 'निवेश की रणनीतियाँ';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, तीन-फ़ंड, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => 'कर्ज़ चुकाने की योजनाएँ';

  @override
  String get financeHubDebtPlansSub => 'स्नोबॉल, एवलांच, ऋण समेकन';

  @override
  String get financeSectionManagement => 'प्रबंधन';

  @override
  String get financeHubPortfolioMgmtTitle => 'पोर्टफ़ोलियो प्रबंधन';

  @override
  String get financeHubPortfolioMgmtSub => 'संपत्ति का आवंटन';

  @override
  String get financeHubBudgetSub => 'श्रेणियों की सीमाएँ';

  @override
  String get financeHubGoalsSub => 'आपातकालीन निधि, घर, छुट्टी';

  @override
  String get financeHubSubscriptionsSub =>
      'सक्रिय और इस्तेमाल न होने वाली सदस्यताएँ देखें';

  @override
  String get financeHubNewsSub => 'बाज़ार + पोर्टफ़ोलियो';

  @override
  String get financeHubRulesTitle => 'अपने आप श्रेणी तय करने के नियम';

  @override
  String get financeHubRulesSub => 'विक्रेता → श्रेणी';

  @override
  String get financeHeroNetWorthLabel => 'शुद्ध संपत्ति';

  @override
  String get financeEntryAddIncomeTitle => 'आय जोड़ें';

  @override
  String get financeEntryAddExpenseTitle => 'खर्च जोड़ें';

  @override
  String get financeEntryAddSavingsTitle => 'बचत जोड़ें';

  @override
  String get financeEntryDefaultTitle => 'वित्त';

  @override
  String get financeEntryNounIncome => 'आय';

  @override
  String get financeEntryNounExpense => 'खर्च';

  @override
  String get financeEntryNounSavings => 'बचत';

  @override
  String get financeEntryNounRecord => 'रिकॉर्ड';

  @override
  String get financeEntryTodaysTotal => 'आज का कुल';

  @override
  String get financeEntryAmountLabel => 'राशि';

  @override
  String get financeEntryCategoryLabel => 'श्रेणी';

  @override
  String get financeEntryTargetInvestmentLabel => 'लक्षित निवेश';

  @override
  String get financeEntryNoteHint => 'नोट (वैकल्पिक)';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$noun सहेजें';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'आज के $noun रिकॉर्ड';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'मान्य राशि दर्ज करें';

  @override
  String get financeQuickSaveButton => 'लेन-देन सहेजें';

  @override
  String get financeQuickSegmentExpense => 'खर्च';

  @override
  String get financeQuickSegmentIncome => 'आय';

  @override
  String get financeQuickSegmentTransfer => 'ट्रांसफ़र';

  @override
  String get financeQuickFieldDescription => 'विवरण';

  @override
  String get financeQuickFieldDate => 'तारीख';

  @override
  String get financeQuickFieldAccount => 'खाता';

  @override
  String get financeQuickFieldTag => 'टैग';

  @override
  String get financeQuickAddTagPlaceholder => '+ टैग जोड़ें';

  @override
  String get financeQuickCategoryLabel => 'श्रेणी';

  @override
  String get financeCategoryGroceries => 'किराने का सामान';

  @override
  String get financeCategoryFood => 'खाना';

  @override
  String get financeCategoryTransport => 'आवागमन';

  @override
  String get financeCategoryBills => 'बिल';

  @override
  String get financeCategoryHealth => 'स्वास्थ्य';

  @override
  String get financeCategoryEntertainment => 'मनोरंजन';

  @override
  String get financeCategoryEducation => 'शिक्षा';

  @override
  String get financeCategoryOther => 'अन्य';

  @override
  String get financeQuickAiCategorized =>
      'मैंने इसे “किराने का सामान” श्रेणी में रखा।';

  @override
  String get financeQuickAiCategorizedDetail =>
      'स्थान + राशि + समय → Migros के किराने वाले पैटर्न से मेल मिला। गलत हो तो नीचे बदलें।';

  @override
  String get financeBudgetSectionCategories => 'श्रेणियाँ';

  @override
  String get financeBudgetSectionFixedExpenses => 'नियत खर्च (अपने आप)';

  @override
  String get financeRulesBackLabel => 'वित्त';

  @override
  String get financeRulesNewRuleLink => '+ नया नियम';

  @override
  String get financeRulesHeroTitle => 'अपने आप श्रेणी तय करने के\nनियम।';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'श्रेणी तय करने के नियम · $count सक्रिय';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '“लेन-देन आने पर इन नियमों को क्रम से जाँचा जाता है; पहली मेल खाने वाली श्रेणी दी जाती है।”';

  @override
  String get financeRulesStatActive => 'सक्रिय नियम';

  @override
  String get financeRulesStatTotal => 'कुल नियम';

  @override
  String get financeRulesStatAccuracy => 'सटीकता दर';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'नियम “$name” मिटा दिया गया';
  }

  @override
  String get financeRulesFooterNote =>
      'नियम क्रम से चलते हैं — पहला मेल लागू होता है। नए लेन-देन की श्रेणी अपने आप तय होती है; आप हमेशा हाथ से श्रेणी बदल सकते हैं।';

  @override
  String get financeRulesDismissDelete => 'मिटाएँ';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'प्राथमिकता $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '“अभी कोई नियम नहीं है। एक नियम जोड़ें ताकि आगे के लेन-देन की श्रेणी अपने आप तय हो।”';

  @override
  String get financeRulesCreateFirstButton => '+ पहला नियम बनाएँ';

  @override
  String get financeRulesEditorTitle => 'नया नियम।';

  @override
  String get financeRulesEditorSubtitle =>
      '“एक शर्त लिखें और लक्ष्य श्रेणी चुनें। मैं इसे पहले लेन-देन पर जाँचूँगा।”';

  @override
  String get financeRulesEditorIfLabel => 'अगर';

  @override
  String get financeRulesFieldDescription => 'विवरण';

  @override
  String get financeRulesFieldAmount => 'राशि';

  @override
  String get financeRulesFieldAccount => 'खाता';

  @override
  String get financeRulesContainsLabel => 'शामिल है';

  @override
  String get financeRulesValueHint => 'starbucks, कॉफ़ी शॉप';

  @override
  String get financeRulesAssignCategoryLabel => 'श्रेणी तय करें';

  @override
  String get financeRulesCategoryHint => 'कैफ़े';

  @override
  String get financeRulesApplyNote =>
      '“अब से इस नियम से मेल खाने वाले लेन-देन को जोड़ते ही उनकी श्रेणी अपने आप तय होगी। पहले के लेन-देन की मौजूदा श्रेणी नहीं बदलेगी।”';

  @override
  String get financeRulesCancelButton => 'रद्द करें';

  @override
  String get financeRulesSaveButton => 'नियम सहेजें';

  @override
  String get financeGoalsSectionActive => 'सक्रिय लक्ष्य';

  @override
  String get financeGoalsSectionCompleted => 'पूरे हुए';

  @override
  String get financeGoalsHeaderLabel => 'लक्ष्यों की कुल प्रगति';

  @override
  String get financeNewsSectionMarketSummary => 'बाज़ार का सारांश';

  @override
  String get financeNewsHeroTitle => 'आज की सुर्खियाँ।';

  @override
  String get financeNewsEmptyState => 'कोई समाचार नहीं है।';

  @override
  String get financeNewsSentimentPositive => 'तेज़ी का रुख';

  @override
  String get financeNewsSentimentNegative => 'मंदी का रुख';

  @override
  String get financeNewsSentimentNeutral => 'तटस्थ';

  @override
  String get financePortfolioSectionAllocation => 'आवंटन';

  @override
  String get financePortfolioSectionHoldings => 'निवेश';

  @override
  String get financePortfolioSectionMonthlySummary => 'मासिक सारांश';

  @override
  String get financePortfolioNetWorthLabel => 'शुद्ध संपत्ति';

  @override
  String get financePortfolioLast30Days => 'पिछले 30 दिन';

  @override
  String get financeSubsBackLabel => 'वित्त';

  @override
  String get financeSubsAddButton => '+ सदस्यता जोड़ें';

  @override
  String get financeSubsCancelBothLink => 'दोनों रद्द करें →';

  @override
  String get financeSubsFooterNote =>
      'इस्तेमाल का डेटा आपके सहेजे बैंक विवरणों और आप ऐप कितनी बार खोलते हैं, उसके आधार पर निकाला जाता है।';

  @override
  String get financeSubsUnusedBadge => 'इस्तेमाल नहीं हुई';

  @override
  String get healthTopBarLabel => 'क्षेत्र · स्वास्थ्य';

  @override
  String get healthPillToday => 'आज';

  @override
  String get healthPillTraining => 'प्रशिक्षण';

  @override
  String get healthPillNutrition => 'पोषण';

  @override
  String get healthPillSleep => 'नींद';

  @override
  String get healthPillStress => 'तनाव';

  @override
  String get healthPillMedication => 'दवा';

  @override
  String get healthPillMeasurement => 'माप';

  @override
  String get healthPillBloodwork => 'रक्त जाँच';

  @override
  String get healthAddRoutineLog => 'दिनचर्या / रिकॉर्ड जोड़ें';

  @override
  String get healthStressNowLevel => 'तनाव का मौजूदा स्तर';

  @override
  String get healthStressCalm => 'शांत';

  @override
  String get healthStressVeryHigh => 'बहुत ज़्यादा';

  @override
  String get healthStressSaveNow => 'अभी दर्ज करें';

  @override
  String get healthLast24Hours => 'पिछले 24 घंटे';

  @override
  String get healthStressLevelLabel => 'तनाव का स्तर';

  @override
  String healthStressSavedSnack(Object level) {
    return 'तनाव $level/10 सहेजा गया';
  }

  @override
  String get healthNewMeasurement => 'नया माप';

  @override
  String get healthMeasurementType => 'माप का प्रकार';

  @override
  String get healthMeasureWeight => 'वज़न (kg)';

  @override
  String get healthMeasureBodyFat => 'शरीर की चर्बी (%)';

  @override
  String get healthMeasureWaist => 'कमर (cm)';

  @override
  String get healthMeasureHip => 'कूल्हे (cm)';

  @override
  String get healthMeasureChest => 'छाती (cm)';

  @override
  String get healthMeasureArm => 'बाँह (cm)';

  @override
  String get healthValueLabel => 'मान';

  @override
  String get healthValueHintExample => 'जैसे 75.5';

  @override
  String get healthSaveButton => 'सहेजें';

  @override
  String get healthRecentMeasurements => 'हाल के माप';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value सहेजा गया';
  }

  @override
  String get healthHubSheetTitle => 'स्वास्थ्य · दिनचर्या / रिकॉर्ड जोड़ें';

  @override
  String get healthHubSheetSubtitle =>
      'तुरंत रिकॉर्ड, तैयार टेम्पलेट या प्रबंधन केंद्र चुनें।';

  @override
  String get healthQuickLog => 'तुरंत रिकॉर्ड';

  @override
  String get healthAddActivity => 'गतिविधि जोड़ें';

  @override
  String get healthAddActivitySub => 'व्यायाम, भोजन, माप — एक ही फ़ॉर्म में';

  @override
  String get healthReadyTemplates => 'तैयार टेम्पलेट';

  @override
  String get healthWorkoutPrograms => 'व्यायाम कार्यक्रम';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8 कार्यक्रम';

  @override
  String get healthNutritionPlans => 'पोषण योजनाएँ';

  @override
  String get healthNutritionPlansSub =>
      'भूमध्यसागरीय, कीटो, IF, कट/बल्क · 9 योजनाएँ';

  @override
  String get healthHubMedsTitle => 'दवाएँ';

  @override
  String get healthHubMedsSub => 'क्या और कब लेते हैं, उसे दर्ज करें';

  @override
  String get healthHubStretchTitle => 'स्ट्रेचिंग कार्यक्रम';

  @override
  String get healthHubStretchSub => 'गतिशीलता की दिनचर्या, कदम-दर-कदम';

  @override
  String get healthSupplementStacks => 'पूरक आहार के समूह';

  @override
  String get healthSupplementStacksSub => 'सुबह, शाम, व्यायाम से पहले · 8 समूह';

  @override
  String get healthManagement => 'प्रबंधन';

  @override
  String get healthTrainingManagementMenu => 'प्रशिक्षण प्रबंधन';

  @override
  String get healthTrainingManagementMenuSub => 'योजना, सेट, प्रगति';

  @override
  String get healthNutritionManagementMenu => 'पोषण प्रबंधन';

  @override
  String get healthNutritionManagementMenuSub =>
      'मैक्रो लक्ष्य, भोजन का टेम्पलेट';

  @override
  String get healthMedsSupplementMenu => 'दवाएँ और पूरक आहार';

  @override
  String get healthMedsSupplementMenuSub => 'मौजूदा सेवन योजना';

  @override
  String get healthRoutinesMenu => 'दिनचर्याएँ';

  @override
  String get healthRoutinesMenuSub => 'सुबह/शाम की योजना';

  @override
  String get healthTimelineMenu => 'स्वास्थ्य का समयक्रम';

  @override
  String get healthTimelineMenuSub => 'घटनाएँ, उपलब्धियाँ';

  @override
  String get healthRecoveryMenu => 'रिकवरी का विश्लेषण';

  @override
  String get healthRecoveryMenuSub => 'HRV, नींद, तनाव का भार';

  @override
  String get healthStressAnalyticsMenu => 'तनाव का विश्लेषण';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, आवृत्ति';

  @override
  String get healthIntegrationsMenu => 'स्वास्थ्य इंटीग्रेशन';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub =>
      'सहसंबंध, प्रदर्शन और कमी संबंधी विश्लेषण';

  @override
  String get healthBiologyMenu => 'जैविक और महत्वपूर्ण शारीरिक माप';

  @override
  String get healthBiologyMenuSub =>
      'महत्वपूर्ण मापों के रुझान, रक्त और पोषक तत्वों के पैनल';

  @override
  String get healthBodyMenu => 'शरीर के माप';

  @override
  String get healthBodyMenuSub => 'कमर, कूल्हे, छाती और बाँह';

  @override
  String get healthBloodworkMenu => 'रक्त जाँच';

  @override
  String get healthBloodworkMenuSub => 'संकेतक, संदर्भ सीमाएँ और रुझान';

  @override
  String get healthWellnessScoreMenu => 'सेहत का स्कोर';

  @override
  String get healthWellnessScoreMenuSub =>
      'रोज़ की तत्परता और क्षेत्रवार विवरण';

  @override
  String get healthReadinessLabel => 'तत्परता';

  @override
  String get healthStringsHealthTitle => 'स्वास्थ्य';

  @override
  String get healthStringsHealthReadiness => 'तत्परता · आज';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'भरोसा $pct%';
  }

  @override
  String get healthStringsHealthNoScore =>
      'अभी कोई स्कोर नहीं है। डेटा जमा होने पर इसकी गणना होती है।';

  @override
  String get healthStringsAreaTraining => 'ट्रेनिंग';

  @override
  String get healthStringsAreaTrainingSub => 'सेशन और शरीर की संरचना';

  @override
  String get healthStringsAreaNutrition => 'पोषण';

  @override
  String get healthStringsAreaNutritionSub => 'भोजन और मैक्रो';

  @override
  String get healthStringsAreaHydration => 'पानी';

  @override
  String get healthStringsAreaHydrationSub => 'आज का पानी और लक्ष्य';

  @override
  String get healthStringsAreaSleep => 'नींद';

  @override
  String get healthStringsAreaSleepSub => 'अवधि और नियमितता';

  @override
  String get healthStringsAreaMeds => 'दवाइयां';

  @override
  String get healthStringsAreaMedsSub => 'आज का शेड्यूल';

  @override
  String get healthStringsAreaBiology => 'जीवविज्ञान और वाइटल्स';

  @override
  String get healthStringsAreaBiologySub => 'हार्ट रेट, ब्लड प्रेशर, ऑक्सीजन';

  @override
  String get healthStringsAreaBloodwork => 'ब्लड टेस्ट';

  @override
  String get healthStringsAreaBloodworkSub => 'मार्कर और पैनल';

  @override
  String get healthStringsAreaBody => 'शरीर की माप';

  @override
  String get healthStringsAreaBodySub => 'वज़न, फैट, घेरे की माप';

  @override
  String get healthStringsAreaStress => 'तनाव और मन';

  @override
  String get healthStringsAreaStressSub => 'तनाव का स्तर और सांस';

  @override
  String get healthStringsAreaChronic => 'दीर्घकालिक देखभाल';

  @override
  String get healthStringsAreaChronicSub => 'दवा, माप और जांच एक जगह';

  @override
  String get healthStringsAreaTimeline => 'टाइमलाइन';

  @override
  String get healthStringsAreaTimelineSub => 'स्वास्थ्य घटनाओं का क्रम';

  @override
  String get healthStringsAreaHealthAnalytics => 'स्वास्थ्य एनालिटिक्स';

  @override
  String get healthStringsAreaHealthAnalyticsSub => 'रुझान और विस्तृत विश्लेषण';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 सेशन';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n सक्रिय';
  }

  @override
  String get healthStringsLoading => 'लोड हो रहा है';

  @override
  String get healthStringsLoadError => 'डेटा लोड नहीं हो सका।';

  @override
  String get healthStringsSeeAll => 'सभी माप';

  @override
  String get healthStringsBloodworkLink => 'ब्लड टेस्ट';

  @override
  String get healthMetricMovement => 'गतिविधि';

  @override
  String get healthBiologyVitalsHeader => 'जैविक और महत्वपूर्ण शारीरिक माप';

  @override
  String get healthVitalTrendsTitle => 'महत्वपूर्ण मापों के रुझान और पैनल।';

  @override
  String get healthVitalTrendsHeader => 'महत्वपूर्ण शारीरिक मापों के रुझान';

  @override
  String get healthBloodPanelHeader => 'रक्त जाँच पैनल';

  @override
  String get healthLastBloodPanel => 'सबसे हाल का रक्त जाँच पैनल';

  @override
  String get healthNutrientPanelHeader => 'पोषक तत्वों का पैनल';

  @override
  String get healthRecordsHeader => 'स्वास्थ्य रिकॉर्ड';

  @override
  String get healthAllergies => 'एलर्जी';

  @override
  String get healthNotRecorded => 'दर्ज नहीं है';

  @override
  String get healthVitalHeartRate => 'हृदय गति';

  @override
  String get healthVitalBloodOxygen => 'रक्त में ऑक्सीजन';

  @override
  String get healthVitalBodyTemp => 'शरीर का तापमान';

  @override
  String get healthVitalBloodGlucose => 'रक्त शर्करा';

  @override
  String get healthBodyTopBarLabel => 'स्वास्थ्य · शरीर';

  @override
  String get healthBodyTrackingTitle => 'शरीर के मापों की ट्रैकिंग।';

  @override
  String get healthWeightTrend90d => 'वज़न का रुझान · 90 दिन';

  @override
  String get healthLast5Measurements => 'पिछले 5 माप';

  @override
  String get healthNewMeasurementButton => '+ नया माप';

  @override
  String get healthFromSmartScale => 'स्मार्ट तराज़ू से लें';

  @override
  String get healthNutritionTopBarLabel => 'स्वास्थ्य · पोषण';

  @override
  String get healthDailyNutritionHeader => 'दैनिक पोषण';

  @override
  String get healthTodaysBalanceTitle => 'आज का संतुलन।';

  @override
  String get healthMealTimelineHeader => 'भोजन का समयक्रम';

  @override
  String get healthLowProteinWarning =>
      'प्रोटीन का सेवन कम है — आप प्रोटीन शेक पर विचार कर सकते हैं।';

  @override
  String get healthMacroCalories => 'कैलोरी';

  @override
  String get healthMacroProtein => 'प्रोटीन';

  @override
  String get healthMacroCarbs => 'कार्बोहाइड्रेट';

  @override
  String get healthMacroFat => 'वसा';

  @override
  String get healthTrainingTopBarLabel => 'स्वास्थ्य · प्रशिक्षण';

  @override
  String get healthFitnessBodyHeader => 'फ़िटनेस और शरीर';

  @override
  String get healthTrainingFormTitle => 'प्रशिक्षण और फ़िटनेस।';

  @override
  String get healthWeeklyProgressHeader => 'साप्ताहिक प्रगति';

  @override
  String get healthSparklineSoon => 'स्पार्कलाइन (जल्द)';

  @override
  String get healthTrainingProgramHeader => 'प्रशिक्षण कार्यक्रम';

  @override
  String get healthNoPlan => 'कोई योजना नहीं';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '$_temp0 सक्रिय मिनट';
  }

  @override
  String get healthBodyCompositionHeader => 'शरीर की संरचना';

  @override
  String get healthNoDataYet => 'अभी डेटा नहीं है।';

  @override
  String get healthStatWeight => 'वज़न';

  @override
  String get healthStatFat => 'वसा';

  @override
  String get healthStatMuscle => 'मांसपेशियाँ';

  @override
  String get healthWellnessTopBarLabel => 'स्वास्थ्य · सेहत का स्कोर';

  @override
  String get healthWellnessScoreTitle => 'सेहत का स्कोर';

  @override
  String get healthDailyReadinessSubtitle => 'रोज़ की तत्परता';

  @override
  String get healthTotalWellness => 'कुल सेहत';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'भरोसे का स्तर कम है ($percent%)। कुछ डेटा उपलब्ध नहीं है (नींद, HRV या गतिविधि)।';
  }

  @override
  String get healthDomainDistribution => 'क्षेत्रवार विवरण';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'पिछले 7 दिन · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'भरोसे का स्तर $percent%';
  }

  @override
  String get healthScoreLoadError => 'अभी स्कोर की गणना नहीं हो सकती।';

  @override
  String get healthDimFitness => 'फ़िटनेस';

  @override
  String get healthDimStrength => 'ताकत';

  @override
  String get healthDimSleep => 'नींद';

  @override
  String get healthDimNutrition => 'पोषण';

  @override
  String get healthDimStress => 'तनाव';

  @override
  String get healthDimCardio => 'हृदय और चयापचय संबंधी';

  @override
  String get healthHowTitle => 'इस स्कोर की गणना कैसे होती है';

  @override
  String get healthHowShrinkage =>
      'हर क्षेत्र को आपके दर्ज किए डेटा की मात्रा के अनुसार भरोसे का स्तर मिलता है। कम भरोसे वाले क्षेत्रों को तटस्थ 70 की ओर समायोजित किया जाता है और उनका भार कम रहता है — कम डेटा से झूठा मज़बूत स्कोर नहीं बन सकता।';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'भार $weight% · भरोसे का स्तर $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: शामिल नहीं — अभी पर्याप्त डेटा नहीं है';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'सिस्टम पर भार का समायोजन: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'रिकवरी संतुलन का समायोजन: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total में से $active क्षेत्रों में',
      one: '$total में से $active क्षेत्र में',
    );
    return '$_temp0 पर्याप्त डेटा है · औसत भरोसे का स्तर $percent%';
  }

  @override
  String get healthFactors => 'कारक';

  @override
  String get healthSuggestion => 'सुझाव';

  @override
  String get healthMedicalDisclaimer =>
      'केवल जानकारी के लिए; चिकित्सा सलाह नहीं।';

  @override
  String get healthMedTopBarLabel => 'स्वास्थ्य · दवाएँ';

  @override
  String get healthMedSupplementHeader => 'दवाएँ और पूरक आहार';

  @override
  String get healthTodaysScheduleTitle => 'आज का कार्यक्रम।';

  @override
  String get healthTodaysScheduleHeader => 'आज का कार्यक्रम';

  @override
  String get healthNoMedsToday => 'आज के लिए कोई दवा निर्धारित नहीं है।';

  @override
  String get healthInteractionWarning => 'परस्पर प्रभाव की चेतावनी';

  @override
  String get healthInteractionWarningBody =>
      '2 घंटे के अंतर के भीतर लेने पर मैग्नीशियम और एंटीबायोटिक एक-दूसरे को प्रभावित कर सकते हैं।';

  @override
  String get healthSupplementStackHeader => 'पूरक आहार का समूह';

  @override
  String get healthVitalsTopBarLabel => 'स्वास्थ्य · महत्वपूर्ण शारीरिक माप';

  @override
  String get healthVitalSignalsTitle => 'महत्वपूर्ण शारीरिक संकेत।';

  @override
  String get healthBloodworkTopBarLabel => 'स्वास्थ्य · जैविक माप · रक्त जाँच';

  @override
  String get healthAllMarkersTitle => 'सभी संकेतक।';

  @override
  String get healthAddPanelButton => '+ पैनल जोड़ें';

  @override
  String get healthDownloadPdf => 'PDF के रूप में डाउनलोड करें';

  @override
  String get healthShareWithDoctor => 'डॉक्टर के साथ साझा करें';

  @override
  String get healthBloodworkFooterHelp =>
      'पैनल की PDF खींचकर छोड़ें या तस्वीर लें — AI संकेतक अपने आप निकालता है। संदर्भ सीमाएँ हर प्रयोगशाला के अनुसार सामान्यीकृत होती हैं।';

  @override
  String get healthMarkerLabel => 'संकेतक';

  @override
  String get healthNoteOptionalHint => 'नोट (वैकल्पिक)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker सहेजा गया';
  }

  @override
  String get healthMarkerSearchHint => 'संकेतक खोजें…';

  @override
  String get healthMarkerNotFound => 'संकेतक नहीं मिला';

  @override
  String get healthEnterNewValue => 'नया मान दर्ज करें';

  @override
  String get healthReferenceRange => 'संदर्भ सीमा';

  @override
  String get bloodTrendTitle => 'रुझान';

  @override
  String get bloodTrendSingle =>
      'रुझान देखने के लिए कम से कम दो जाँचें चाहिए — आपकी अगली जाँच के बाद यहाँ ग्राफ़ दिखेगा।';

  @override
  String get bloodTrendLatest => 'सबसे हाल का';

  @override
  String get bloodTrendPrevious => 'पिछला';

  @override
  String get bloodTrendRising => 'बढ़ रहा है';

  @override
  String get bloodTrendFalling => 'घट रहा है';

  @override
  String get bloodTrendStable => 'स्थिर';

  @override
  String get bloodConsultPersistent =>
      'पिछली दो जाँचों में यह मान संदर्भ सीमा से बाहर रहा है। आप किसी स्वास्थ्य पेशेवर से बात करने पर विचार कर सकते हैं।';

  @override
  String get bloodConsultSevere =>
      'यह मान संदर्भ सीमा से काफ़ी बाहर है। आप किसी स्वास्थ्य पेशेवर से बात करने पर विचार कर सकते हैं।';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS निदान नहीं करता; यह केवल आपके अपने डेटा का सारांश है। निर्णयों के बारे में अपने डॉक्टर से बात करें।';

  @override
  String get healthTrainingManagementTitle => 'प्रशिक्षण प्रबंधन';

  @override
  String get healthAddProgram => 'कार्यक्रम जोड़ें';

  @override
  String get healthMedsManagementTitle => 'दवाएँ और पूरक आहार';

  @override
  String get healthNutritionLabTitle => 'पोषण प्रयोगशाला';

  @override
  String get healthRoutinesManagementTitle => 'दैनिक और साप्ताहिक दिनचर्याएँ';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 प्रश्नावली';

  @override
  String get healthTimelineScreenTitle => 'स्वास्थ्य का समयक्रम';

  @override
  String get healthConnectScreenTitle => 'स्वास्थ्य इंटीग्रेशन';

  @override
  String get healthAnalyticsScreenTitle => 'स्वास्थ्य विश्लेषण';

  @override
  String homeTopBarAreas(Object date) {
    return '5 क्षेत्र · $date';
  }

  @override
  String get homeDomainHealth => 'स्वास्थ्य';

  @override
  String get homeDomainFinance => 'वित्त';

  @override
  String get homeDomainEducation => 'शिक्षा';

  @override
  String get homeDomainLife => 'जीवन';

  @override
  String get homeDomainVehicle => 'वाहन';

  @override
  String homeVehicleWithName(Object name) {
    return 'वाहन · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'कोई वाहन नहीं जोड़ा गया';

  @override
  String homeVehicleService(Object date) {
    return 'सर्विस $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours घंटे नींद';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनों का',
      one: '$days दिन का',
    );
    return '$_temp0 सिलसिला';
  }

  @override
  String get healthStringsTrainingSessions => 'हाल के सेशन';

  @override
  String get healthStringsTrainingEmpty => 'अभी कोई ट्रेनिंग नहीं है।';

  @override
  String get healthStringsBodyComposition => 'शरीर की संरचना';

  @override
  String get healthStringsBodyEmpty => 'अभी शरीर का कोई डेटा नहीं है।';

  @override
  String get healthStringsNutritionToday => 'आज का संतुलन';

  @override
  String get healthStringsNutritionEmpty => 'आज कोई भोजन नहीं।';

  @override
  String get healthStringsMeals => 'भोजन';

  @override
  String get healthStringsCalories => 'कैलोरी';

  @override
  String get healthStringsProtein => 'प्रोटीन';

  @override
  String get healthStringsCarbs => 'कार्बोहाइड्रेट';

  @override
  String get healthStringsFat => 'फैट';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'लक्ष्य $target kcal';
  }

  @override
  String get healthStringsVitals => 'वाइटल्स';

  @override
  String get healthStringsVitalsEmpty => 'अभी कोई वाइटल्स नहीं हैं।';

  @override
  String get healthStringsMedsToday => 'आज का शेड्यूल';

  @override
  String get healthStringsMedsEmpty => 'आज कोई दवा नहीं।';

  @override
  String get healthStringsTaken => 'ली गई';

  @override
  String get healthStringsPending => 'बाकी';

  @override
  String get healthStringsSupplementStack => 'सप्लीमेंट सूची';

  @override
  String get healthStringsChronicTitle => 'दीर्घकालिक देखभाल';

  @override
  String get healthStringsChronicIntro =>
      'आपकी नियमित दवा, माप और जांच की निगरानी एक ही स्क्रीन पर।';

  @override
  String get healthStringsBodyTitle => 'शरीर की माप';

  @override
  String get healthStringsBodyRecords => 'रिकॉर्ड';

  @override
  String get healthStringsBodyNone => 'अभी कोई माप नहीं है।';

  @override
  String get healthStringsScoreTitle => 'स्वास्थ्य स्कोर';

  @override
  String get healthStringsComponents => 'घटक';

  @override
  String get healthStringsHowTitle => 'स्कोर की गणना कैसे होती है';

  @override
  String get healthStringsLowConfidence =>
      'भरोसा कम है; स्कोर अधूरे डेटा पर आधारित है।';

  @override
  String get healthStringsPssBody =>
      'आप PSS-10 के जवाब चैट में देते हैं: 10 सवाल एक-एक करके पूछे जाते हैं और अंत में कुल स्कोर आपकी मंज़ूरी के लिए दिखाया जाता है। शुरू करने के लिए चैट में “चलो PSS-10 करें” लिखें। यह कोई निदान या चिकित्सीय व्याख्या नहीं है।';

  @override
  String get healthStringsPssSafety =>
      'अगर आप बहुत परेशान या असुरक्षित महसूस कर रहे हैं, तो चैट में लिखें; हम सहायता के विकल्प दिखाएंगे। आपातकाल में अपने स्थानीय आपातकालीन नंबर पर कॉल करें।';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return 'आज $minutes मिनट';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 काम';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'तालमेल $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आदतें',
      one: '$count आदत',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => 'क्षेत्र · जीवन';

  @override
  String get lifeTopBarHabits => 'जीवन · आदतें';

  @override
  String get lifeTopBarQuarterlyPlan => 'जीवन · तिमाही योजना';

  @override
  String get lifeTopBarGoals => 'जीवन · लक्ष्य';

  @override
  String get lifeTopBarCharacter => 'जीवन · चरित्र';

  @override
  String get lifeTopBarMeditation => 'जीवन · ध्यान';

  @override
  String get lifeTopBarBreathing => 'जीवन · साँस के अभ्यास';

  @override
  String get lifeTopBarVision => 'जीवन · दूरदृष्टि';

  @override
  String get lifeTopBarLifestyle => 'जीवन · जीवनशैली';

  @override
  String get lifeTopBarFreedom => 'जीवन · स्वतंत्रता सिम्युलेटर';

  @override
  String get lifeTopBarGratitude => 'जीवन · कृतज्ञता';

  @override
  String get lifeCenterScreenTitle => 'जीवन केंद्र';

  @override
  String get lifePillToday => 'आज';

  @override
  String get lifePillGoals => 'लक्ष्य';

  @override
  String get lifePillAlignment => 'तालमेल';

  @override
  String get lifePillCharacter => 'चरित्र';

  @override
  String get lifePillVision => 'दूरदृष्टि';

  @override
  String get lifeRoleTagPsychologist => 'मनोवैज्ञानिक';

  @override
  String get lifeAddLife => 'जीवन संबंधी जानकारी जोड़ें';

  @override
  String get lifeHeroAlignmentThisMonth => 'इस महीने का तालमेल';

  @override
  String get lifeTodayAlignmentQuestion =>
      'आज आपके काम आपके मूल्यों से कितने मेल खाते थे?';

  @override
  String get lifeTodayHabits => 'आज की आदतें';

  @override
  String get lifeTodayJournal => 'आज की डायरी';

  @override
  String get lifeHabitsLoading => 'आदतें लोड हो रही हैं…';

  @override
  String get lifeNoHabitsYet => 'अभी कोई आदत नहीं है।';

  @override
  String get lifeAddHabit => 'आदत जोड़ें';

  @override
  String get lifeGoalsLoading => 'लक्ष्य लोड हो रहे हैं…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'कोई सक्रिय तिमाही योजना नहीं है।';

  @override
  String get lifeCreateQuarterlyPlanCta => 'तिमाही योजना बनाएँ';

  @override
  String get lifeGoalTotal => 'कुल';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount लक्ष्य · औसत $average · सप्ताह $week/12',
      one: '$goalCount लक्ष्य · औसत $average · सप्ताह $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'इस तिमाही';

  @override
  String get lifeMonthlyAlignmentTrend => 'मासिक तालमेल का रुझान';

  @override
  String get lifeTrendThisWeek => 'इस सप्ताह';

  @override
  String get lifeTrendAverage => 'औसत';

  @override
  String get lifeTrendLastWeek => 'पिछला सप्ताह';

  @override
  String get lifeTrendTwoWeeksAgo => '2 सप्ताह पहले';

  @override
  String get lifeTrendThreeWeeksAgo => '3 सप्ताह पहले';

  @override
  String get lifeTrendMonthly => 'मासिक';

  @override
  String get lifeTrendRising => 'बढ़ रहा है';

  @override
  String get lifeTrendFalling => 'घट रहा है';

  @override
  String get lifeTrendNotEnoughData => 'अभी डेटा पर्याप्त नहीं है';

  @override
  String get lifeCharacterEmptyMessage =>
      'डायरी और आदतों का पर्याप्त डेटा होने पर आपके चरित्र के गुण यहाँ दिखेंगे।';

  @override
  String get lifeOpenCharacterFarm => 'चरित्र की बगिया खोलें';

  @override
  String get lifeVisionEmptyMessage =>
      'आपने अभी अपनी 10 साल की दूरदृष्टि नहीं लिखी है। जीवन के हर क्षेत्र में अपना मनचाहा भविष्य यहाँ बताएँ।';

  @override
  String get lifeOpenVisionNotebook => 'दूरदृष्टि की नोटबुक खोलें';

  @override
  String get lifeJournalHint => 'आज आपके मन में क्या है?';

  @override
  String get lifeSaveArrow => 'सहेजें →';

  @override
  String get lifeJournalDefaultTitle => 'डायरी';

  @override
  String get lifeJournalSaved => 'डायरी सहेजी गई';

  @override
  String get lifeHubTitle => 'जीवन · जोड़ें';

  @override
  String get lifeHubSubtitle => 'लक्ष्य, टेम्पलेट, साधन — सब एक मेन्यू में।';

  @override
  String get lifeHubSectionGoalMgmt => 'लक्ष्य और प्रबंधन';

  @override
  String get lifeHubNewGoal => 'नया लक्ष्य';

  @override
  String get lifeHubNewGoalSub => 'SMART लक्ष्य बनाएँ';

  @override
  String get lifeHubQuarterlyPlan => 'तिमाही योजना';

  @override
  String get lifeHubQuarterlyPlanSub => '12 सप्ताह · दूरदृष्टि → काम';

  @override
  String get lifeHubHabits => 'आदतें';

  @override
  String get lifeHubHabitsSub => 'ट्रैकिंग + प्रगति';

  @override
  String get lifeHubLifeCenter => 'जीवन केंद्र';

  @override
  String get lifeHubLifeCenterSub =>
      'आज जो महत्वपूर्ण था, उसे दर्ज करें — इससे आपके तालमेल का स्कोर बनता है';

  @override
  String get todayQuickChipLifeCenter => '+ जीवन केंद्र';

  @override
  String get lifeHubLifestyle => 'जीवनशैली';

  @override
  String get lifeHubLifestyleSub =>
      'आपकी डायरी से ली गई फ़िल्में, सीरीज़, किताबें और गेम';

  @override
  String get lifeHubTemplates => 'टेम्पलेट ब्राउज़र';

  @override
  String get lifeHubTemplatesSub => 'हर क्षेत्र के लिए तैयार कार्यक्रम';

  @override
  String get lifeHubSectionTemplates => 'जीवन के टेम्पलेट';

  @override
  String get lifeHubHabitFrameworks => 'आदतों की रूपरेखाएँ';

  @override
  String get lifeHubMeditationPrograms => 'ध्यान कार्यक्रम';

  @override
  String get lifeHubBreathingExercises => 'साँस के अभ्यास';

  @override
  String get lifeHubGratitudeJournalTemplate => 'कृतज्ञता और डायरी';

  @override
  String get lifeHubGoalFrameworks => 'लक्ष्यों की रूपरेखाएँ';

  @override
  String get lifeHubSectionTools => 'जीवन के साधन';

  @override
  String get lifeHubProjects => 'परियोजनाएँ';

  @override
  String get lifeHubProjectsSub => 'तिमाही की सक्रिय परियोजनाएँ';

  @override
  String get lifeHubCharacterFarm => 'चरित्र की बगिया';

  @override
  String get lifeHubCharacterFarmSub => '6 गुण · लंबे समय की आदतें';

  @override
  String get lifeHubVisionNotebook => 'दूरदृष्टि की नोटबुक';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10 साल के सपने';

  @override
  String get lifeHubFreedomSimulator => 'स्वतंत्रता सिम्युलेटर';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'निष्क्रिय आय बनाम खर्च पूरे होने की अवधि';

  @override
  String get lifeHubLifeJournal => 'जीवन डायरी';

  @override
  String get lifeHubLifeJournalSub => 'उस पल की भावना + दिन पर चिंतन';

  @override
  String get lifeHubBreathingSub => 'अभ्यास स्क्रीन';

  @override
  String get lifeHubGratitudeJournal => 'कृतज्ञता डायरी';

  @override
  String get lifeHubGratitudeJournalSub => '3 बातें · शाम की आदत';

  @override
  String get lifeHubMeditationProgramsSub => '6 कार्यक्रम · 7–30 दिन';

  @override
  String get lifeHabitsTitle => 'आदतें';

  @override
  String get lifeHabitsEmptyTitle => 'अभी कोई आदत नहीं जोड़ी गई है';

  @override
  String get lifeHabitsEmptyHint => 'शुरू करने के लिए नीचे + बटन पर टैप करें';

  @override
  String get lifeHabitsAllDone => 'बहुत अच्छे! सभी आदतें पूरी हुईं!';

  @override
  String get lifeHabitsKeepGoing => 'जारी रखें, आप बस पहुँचने वाले हैं!';

  @override
  String get lifeHabitChained => 'दूसरी आदत से जुड़ी';

  @override
  String get lifeNewHabit => 'नई आदत';

  @override
  String get lifeHabitNameHint => 'आदत का नाम...';

  @override
  String get lifeChooseIcon => 'आइकन चुनें';

  @override
  String get lifeFrequency => 'आवृत्ति';

  @override
  String get lifeFreqDaily => 'हर दिन';

  @override
  String get lifeFreqWeekdays => 'सप्ताह के कार्यदिवस';

  @override
  String get lifeFreqWeekends => 'सप्ताहांत';

  @override
  String get lifeFreqCustom => 'मनमुताबिक';

  @override
  String get lifeFreqFlexible => 'लचीली';

  @override
  String get lifeWeeklyTargetLabel => 'प्रति सप्ताह दिन';

  @override
  String get lifeWeeklyTargetHint =>
      'एक दिन छूटने से कुछ नहीं टूटेगा — केवल पूरे सप्ताह की गिनती होती है।';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return 'इस सप्ताह $done/$target';
  }

  @override
  String get lifeAddHabitButton => 'आदत जोड़ें';

  @override
  String get lifeQpEmptyTitle => 'कोई सक्रिय तिमाही योजना नहीं है';

  @override
  String get lifeQpEmptyBody =>
      '12 सप्ताह की योजना बनाएँ और\nअपनी ऊर्जा महत्वपूर्ण बातों पर लगाएँ।';

  @override
  String get lifeQpCreateButton => 'तिमाही योजना बनाएँ';

  @override
  String get lifeQpNotStarted => 'योजना अभी शुरू नहीं हुई है';

  @override
  String get lifeQpCompleted => 'योजना पूरी हुई';

  @override
  String get lifeQpVision => 'दूरदृष्टि';

  @override
  String get lifeQpVisionPlaceholder =>
      'अपनी तिमाही की दूरदृष्टि लिखने के लिए टैप करें...';

  @override
  String get lifeQpAddFirstGoal =>
      'अपना पहला लक्ष्य जोड़ने के लिए + बटन पर टैप करें (अधिकतम 4)';

  @override
  String get lifeQpTimelineTitle => '12 सप्ताह का समयक्रम';

  @override
  String get lifeQpVisionStatementTitle => 'दूरदृष्टि का वक्तव्य';

  @override
  String get lifeQpVisionHint =>
      'इस तिमाही में आप किस बात पर ध्यान देना चाहते हैं?';

  @override
  String get lifeSave => 'सहेजें';

  @override
  String get lifeNewGoalTitle => 'नया लक्ष्य';

  @override
  String get lifeEditGoalTitle => 'लक्ष्य बदलें';

  @override
  String get lifeGoalName => 'लक्ष्य का नाम';

  @override
  String get lifeDescriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String get lifeModule => 'मॉड्यूल';

  @override
  String get lifeTargetValue => 'लक्षित मान';

  @override
  String get lifeUnit => 'इकाई';

  @override
  String get lifeCurrentValue => 'मौजूदा मान';

  @override
  String get lifePriorityRange => 'प्राथमिकता (1-4)';

  @override
  String get lifeAdd => 'जोड़ें';

  @override
  String get lifeUpdate => 'अपडेट करें';

  @override
  String get lifeModuleHealth => 'स्वास्थ्य';

  @override
  String get lifeModuleEducation => 'शिक्षा';

  @override
  String get lifeModuleFinance => 'वित्त';

  @override
  String get lifeModuleLife => 'जीवन';

  @override
  String get lifeDeleteGoalTitle => 'लक्ष्य मिटाएँ';

  @override
  String get lifeCancel => 'रद्द करें';

  @override
  String get lifeDelete => 'मिटाएँ';

  @override
  String get lifeDeletePlanTitle => 'योजना मिटाएँ';

  @override
  String get lifeDeletePlanConfirm =>
      'क्या आप वाकई यह तिमाही योजना मिटाना चाहते हैं?';

  @override
  String get lifeCenterDailyAlignment => 'रोज़ का तालमेल';

  @override
  String get lifeCenterScoreEducation => 'शिक्षा';

  @override
  String get lifeCenterScoreHealth => 'स्वास्थ्य';

  @override
  String get lifeCenterScoreFinance => 'वित्त';

  @override
  String get lifeCenterScoreLifeCenter => 'जीवन केंद्र';

  @override
  String get lifeCenterScoreSleep => 'नींद';

  @override
  String get lifeCenterLongTermQuestion =>
      'आज आपने अपने लंबे समय के लक्ष्यों के लिए क्या किया?';

  @override
  String get lifeCenterEntryHint =>
      'जैसे परीक्षा के लिए 2 घंटे पढ़ा, नौकरी के लिए 3 आवेदन भेजे...';

  @override
  String get lifeCenterCategory => 'श्रेणी';

  @override
  String get lifeCenterAddEntry => 'प्रविष्टि जोड़ें';

  @override
  String get lifeCenterNoEntries =>
      'अभी कोई प्रविष्टि नहीं है। अपनी प्रगति पर विचार करें।';

  @override
  String get lifeCenterEmptyEntryWarning => 'अपनी प्रगति के बारे में कुछ लिखें';

  @override
  String get lifeGoalCreateTitle => 'लक्ष्य बनाएँ';

  @override
  String get lifeGoalCreateSubtitle => 'SMART लक्ष्य तय करें';

  @override
  String get lifeGoalInfoSection => 'लक्ष्य का विवरण';

  @override
  String get lifeGoalFieldTitle => 'शीर्षक';

  @override
  String get lifeGoalTitleHint => 'आपके लक्ष्य का नाम';

  @override
  String get lifeGoalFieldDescription => 'विवरण';

  @override
  String get lifeGoalDescriptionHint => 'अपने लक्ष्य का विस्तार से वर्णन करें';

  @override
  String get lifeGoalCategory => 'श्रेणी';

  @override
  String get lifeGoalCatHealth => 'स्वास्थ्य';

  @override
  String get lifeGoalCatFinance => 'वित्त';

  @override
  String get lifeGoalCatEducation => 'शिक्षा';

  @override
  String get lifeGoalCatCareer => 'करियर';

  @override
  String get lifeGoalCatRelationships => 'रिश्ते';

  @override
  String get lifeGoalCatPersonalGrowth => 'व्यक्तिगत विकास';

  @override
  String get lifeGoalTermType => 'अवधि का प्रकार';

  @override
  String get lifeGoalTermShort => 'छोटी अवधि';

  @override
  String get lifeGoalTermShortRange => '1-3 महीने';

  @override
  String get lifeGoalTermMedium => 'मध्यम अवधि';

  @override
  String get lifeGoalTermMediumRange => '3-12 महीने';

  @override
  String get lifeGoalTermLong => 'लंबी अवधि';

  @override
  String get lifeGoalTermLongRange => '1-5 वर्ष';

  @override
  String get lifeGoalMeasurable => 'मापने योग्य लक्ष्य';

  @override
  String get lifeGoalTargetValue => 'लक्षित मान';

  @override
  String get lifeGoalUnit => 'इकाई';

  @override
  String get lifeGoalUnitHint => 'km, \$, किताबें...';

  @override
  String get lifeGoalDeadline => 'अंतिम तारीख';

  @override
  String get lifeGoalPickDate => 'तारीख चुनें...';

  @override
  String get lifeGoalMilestones => 'पड़ाव';

  @override
  String get lifeGoalAddMilestone => 'पड़ाव जोड़ें';

  @override
  String get lifeGoalPriority => 'प्राथमिकता';

  @override
  String get lifeGoalPriorityLow => 'कम';

  @override
  String get lifeGoalPriorityMedium => 'मध्यम';

  @override
  String get lifeGoalPriorityHigh => 'ज़्यादा';

  @override
  String get lifeGoalPriorityCritical => 'अत्यंत महत्वपूर्ण';

  @override
  String get lifeGoalCreateButton => 'लक्ष्य बनाएँ';

  @override
  String get lifeGoalActiveGoals => 'सक्रिय लक्ष्य';

  @override
  String get lifeMilestoneDialogTitle => 'पड़ाव';

  @override
  String get lifeMilestoneNameHint => 'उप-लक्ष्य का नाम';

  @override
  String get lifeMilestoneDateOptional => 'तारीख चुनें (वैकल्पिक)';

  @override
  String get lifeGoalEmptyTitleWarning => 'कृपया लक्ष्य का शीर्षक दर्ज करें';

  @override
  String get lifeGoalCreated => 'लक्ष्य बनाया गया';

  @override
  String get lifeLifestyleHubTitle => 'जीवनशैली केंद्र';

  @override
  String get lifeLifestyleTabWatch => 'देखना';

  @override
  String get lifeLifestyleTabLibrary => 'लाइब्रेरी';

  @override
  String get lifeLifestyleTabPlay => 'गेम';

  @override
  String get lifeLifestyleAddComingSoon => 'जल्द आ रहा है: गतिविधि जोड़ें';

  @override
  String get lifeLifestyleEmptyWatch => 'अभी कोई फ़िल्म या शो नहीं है';

  @override
  String get lifeLifestyleEmptyRead => 'अभी कोई किताब नहीं है';

  @override
  String get lifeLifestyleEmptyPlay => 'अभी कोई गेम या शौक नहीं है';

  @override
  String get lifeMeditationTitle => 'ध्यान कार्यक्रम';

  @override
  String get lifeMeditationSubtitle =>
      'शुरुआती से उन्नत स्तर तक मार्गदर्शित अभ्यास';

  @override
  String get lifeMeditationSessions => 'सत्र';

  @override
  String get lifeMeditationStart => 'कार्यक्रम शुरू करें';

  @override
  String get lifeBreathingTitle => 'साँस का टाइमर।';

  @override
  String get lifeBreathingPhaseInhale => 'साँस लें';

  @override
  String get lifeBreathingPhaseHold => 'साँस रोकें';

  @override
  String get lifeBreathingPhaseExhale => 'साँस छोड़ें';

  @override
  String get lifeBreathingRhythm => 'लय';

  @override
  String get lifeBreathingPatternBox => 'बॉक्स';

  @override
  String get lifeBreathingPatternCalm => 'शांत';

  @override
  String get lifeBreathingPatternBalance => 'संतुलन';

  @override
  String get lifeBreathingPatternLong => 'लंबी';

  @override
  String get lifeBreathingPause => 'रोकें';

  @override
  String get lifeBreathingResume => 'फिर शुरू करें';

  @override
  String get lifeCharacterTitle => 'चरित्र की बगिया।';

  @override
  String get lifeCharacterAvgLast30d => 'औसत · पिछले 30 दिन';

  @override
  String get lifeCharacterFooter =>
      'चरित्र गुणों के स्कोर डायरी, आदतों, वित्त और मनोदशा के डेटा के सहसंबंध से अपने आप निकलते हैं। इन्हें हाथ से नहीं बदला जा सकता — ये आपके जीने के तरीके से बदलते हैं।';

  @override
  String get lifeFreedomTitle => 'स्वतंत्रता कितनी दूर है?';

  @override
  String get lifeFreedomNetWorth => 'शुद्ध संपत्ति';

  @override
  String get lifeFreedomPassiveIncome => 'निष्क्रिय आय';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ माह · लाभांश + ब्याज';

  @override
  String get lifeFreedomMonthlySpendLabel =>
      'आप हर महीने कितना खर्च करना चाहते हैं';

  @override
  String get lifeFreedomAssumptions => 'मान्यताएँ';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'मासिक DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'अपेक्षित सालाना प्रतिफल';

  @override
  String get lifeFreedomAssumptionInflation => 'महँगाई';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'सुरक्षित निकासी';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'लक्षित पूँजी';

  @override
  String get lifeFreedomDisclaimer =>
      'यह अनुमान है, निवेश की सलाह नहीं। आप मान्यताओं में बदलाव करके मॉडल समायोजित कर सकते हैं।';

  @override
  String get lifeGratitudeTitle => 'आज की कृतज्ञता।';

  @override
  String get lifeGratitudePrompt => '“आज की 3 बातें...”';

  @override
  String get lifeGratitudeHint1 => 'पहली बात...';

  @override
  String get lifeGratitudeHint2 => 'दूसरी बात...';

  @override
  String get lifeGratitudeHint3 => 'तीसरी बात...';

  @override
  String get lifeGratitudeSkip => 'छोड़ें';

  @override
  String get lifeGratitudeSaved => 'आज की कृतज्ञता सहेजी गई।';

  @override
  String get lifeGratitudeLast7DaysPattern => 'पिछले 7 दिनों का पैटर्न';

  @override
  String get lifeVisionYear1 => 'आज से 1 साल बाद।';

  @override
  String get lifeVisionYear3 => 'आज से 3 साल बाद।';

  @override
  String get lifeVisionYear5 => 'आज से 5 साल बाद।';

  @override
  String get lifeVisionYear10 => 'आज से 10 साल बाद।';

  @override
  String get lifeVisionEdit => 'बदलें';

  @override
  String get lifeVisionChipFamily => '+ परिवार';

  @override
  String get lifeVisionChipPlace => '+ जगह';

  @override
  String get lifeVisionChipWork => '+ काम';

  @override
  String get lifeVisionChipHabit => '+ आदत';

  @override
  String get lifeVisionChipRelationship => '+ रिश्ता';

  @override
  String get lifeVisionFooter =>
      'आपकी दूरदृष्टि आपके लक्ष्यों और तालमेल पैनल का आधार बनती है। लक्ष्यों का तालमेल देखें →';

  @override
  String get lifeProjectDetailHeader => 'परियोजना का विवरण';

  @override
  String get lifeProjectStatus => 'स्थिति';

  @override
  String get lifeProjectCompleted => 'पूरा हुआ';

  @override
  String get lifeProjectInProgress => 'जारी है';

  @override
  String get lifeProjectMilestones => 'पड़ाव';

  @override
  String get lifeProjectRequiredResources => 'ज़रूरी संसाधन';

  @override
  String get miscVehicleTopBarLabel => 'क्षेत्र · वाहन';

  @override
  String get miscVehicleHubChip => '+ ईंधन / सर्विस / टेम्पलेट';

  @override
  String get miscVehiclePillToday => 'आज';

  @override
  String get miscVehiclePillService => 'सर्विस';

  @override
  String get miscVehiclePillInsurance => 'बीमा';

  @override
  String get miscVehiclePillFuel => 'ईंधन';

  @override
  String get miscVehiclePillCost => 'लागत';

  @override
  String get miscVehiclePillVehicles => 'वाहन';

  @override
  String get miscVehicleHubSheetTitle => 'वाहन · जोड़ें';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'ईंधन, सर्विस, खर्च या रखरखाव का टेम्पलेट जोड़ें।';

  @override
  String get miscVehicleSectionQuickAdd => 'तुरंत जोड़ें';

  @override
  String get miscVehicleQuickFuelTitle => 'ईंधन भरवाना';

  @override
  String get miscVehicleQuickFuelSub => 'लीटर, कीमत, पंप';

  @override
  String get miscVehicleQuickServiceTitle => 'सर्विस रिकॉर्ड';

  @override
  String get miscVehicleQuickServiceSub => 'तेल, फ़िल्टर, पुर्ज़े';

  @override
  String get miscVehicleQuickExpenseTitle => 'खर्च';

  @override
  String get miscVehicleQuickExpenseSub => 'पार्किंग, टोल, बीमा';

  @override
  String get miscVehicleSectionTemplates => 'रखरखाव के टेम्पलेट';

  @override
  String get miscVehicleTplScheduleTitle => 'सर्विस का कार्यक्रम';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · मानक';

  @override
  String get miscVehicleTplByFuelTitle => 'ईंधन के प्रकार के अनुसार';

  @override
  String get miscVehicleTplByFuelSub =>
      'पेट्रोल, डीज़ल, हाइब्रिड/EV के लिए अलग';

  @override
  String get miscVehicleTplSeasonalTitle => 'मौसम की तैयारी';

  @override
  String get miscVehicleTplSeasonalSub => 'सर्दी (अक्टूबर) · गर्मी (मार्च)';

  @override
  String get miscVehicleKpiConsumption => 'खपत';

  @override
  String get miscVehicleKpiConsumptionSub => 'पिछले 30 दिनों का औसत';

  @override
  String get miscVehicleKpiThisMonth => 'इस महीने';

  @override
  String get miscVehicleKpiMonthly => 'मासिक';

  @override
  String get miscVehicleKpiMonthlySub => 'ईंधन + सर्विस';

  @override
  String get miscProgramsTopBarLabel => 'कार्यक्रम';

  @override
  String get miscProgramsHeroSubtitle =>
      'कई दिनों की रूपरेखा, धीरे-धीरे बदलाव। किसी एक आदत से कहीं गहरा परिवर्तन।';

  @override
  String get miscSectionActive => 'सक्रिय';

  @override
  String get miscProgramUnknown => 'अज्ञात';

  @override
  String get miscProgramsSectionLibrary => 'लाइब्रेरी';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'दिन $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 दिन';
  }

  @override
  String get miscProgramCtaActive => 'सक्रिय';

  @override
  String get miscProgramStart => 'कार्यक्रम शुरू करें';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ आपने “$name” कार्यक्रम शुरू किया';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'कार्यक्रम';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'दिन $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '“$name” फिर शुरू किया गया';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई दिनचर्याएँ जोड़ी गईं',
      one: '$count नई दिनचर्या जोड़ी गई',
    );
    return '✓ दिन $day पूरा हुआ · $_temp0';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ दिन $day पूरा हुआ';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '“$name” दोबारा शुरू किया गया';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ आपने “$name” कार्यक्रम शुरू किया';
  }

  @override
  String get miscProgramStartButton => 'कार्यक्रम शुरू करें';

  @override
  String get miscProgramSectionDays => 'दिन';

  @override
  String get miscProgramPauseButton => 'कार्यक्रम रोकें';

  @override
  String miscProgramPausedSnack(Object name) {
    return '“$name” रोक दिया गया — जब चाहें फिर जारी रखें';
  }

  @override
  String get miscProgramAbandonTitle => 'कार्यक्रम छोड़ें?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '“$name” रोक दिया जाएगा। आपकी प्रगति सहेजी जाती है और आप इसे कभी भी दोबारा शुरू कर सकते हैं।';
  }

  @override
  String get miscCancel => 'रद्द करें';

  @override
  String get miscProgramAbandonConfirm => 'छोड़ें';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '“$name” रोक दिया गया';
  }

  @override
  String get miscProgramAbandonFooter => 'कार्यक्रम छोड़ें';

  @override
  String miscProgramDayLabel(Object day) {
    return 'दिन $day';
  }

  @override
  String get miscProgramPausedBadge => 'रुका हुआ';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '“$name” अभी रुका हुआ है। जब चाहें फिर जारी रखें — आप उसी दिन से आगे बढ़ेंगे जहाँ रुके थे, कोई दिन नहीं खोएगा।';
  }

  @override
  String get miscProgramResumeButton => 'फिर शुरू करें';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'आज — दिन $day';
  }

  @override
  String get miscProgramTodayDone => 'आज पूरा हुआ ✓';

  @override
  String get miscProgramCompleteToday => 'आज का दिन पूरा करें';

  @override
  String get miscProgramFinishedBadge => 'पूरा हुआ';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पूरे हुए',
      one: '$days दिन पूरा हुआ',
    );
    return '$_temp0 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'Smart Builder में अपनी दिनचर्या बनाएँ';

  @override
  String get miscProgramRestartButton => 'कार्यक्रम दोबारा शुरू करें';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'सप्ताह $week · आपका पत्र';
  }

  @override
  String get miscProgramLetterPreparing => 'आपका पत्र तैयार हो रहा है…';

  @override
  String get miscZRaporuTopBarLabel => 'जीवन · Z-रिपोर्ट';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 रिपोर्ट';
  }

  @override
  String get miscZRaporuTitle => 'दैनिक Z-रिपोर्ट';

  @override
  String get miscZRaporuSubtitle => '5 मिनट में अपने दिन का सार लिखें';

  @override
  String get miscZRaporuMicroTip =>
      'अपनी दैनिक Z-रिपोर्ट की नियमितता बढ़ाएँ! आपने पिछले 7 दिनों में 4 रिपोर्ट भेजी हैं।';

  @override
  String get miscZRaporuRecording => 'रिकॉर्ड हो रहा है...';

  @override
  String get miscZRaporuTapToSpeak => 'बोलने के लिए टैप करें';

  @override
  String get miscZRaporuTextHint => 'या यहाँ लिखें...';

  @override
  String get miscZRaporuExtractFields => 'निकाली जाने वाली जानकारी के फ़ील्ड';

  @override
  String get miscZRaporuModuleHealth => 'स्वास्थ्य';

  @override
  String get miscZRaporuModuleFinance => 'वित्त';

  @override
  String get miscZRaporuModuleEducation => 'शिक्षा';

  @override
  String get miscZRaporuModuleLife => 'जीवन';

  @override
  String get miscZRaporuSubmit => 'मेरी रिपोर्ट जमा करें';

  @override
  String get miscZRaporuExtractedData => 'निकाला गया डेटा';

  @override
  String get miscZRaporuPreviousReports => 'पिछली रिपोर्ट';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डेटा बिंदु निकाले गए',
      one: '$count डेटा बिंदु निकाला गया',
    );
    return '$_temp0';
  }

  @override
  String get miscZRaporuEnterTextOrRecord =>
      'कृपया पाठ दर्ज करें या रिकॉर्ड करें';

  @override
  String get miscZRaporuProcessing => 'रिपोर्ट प्रोसेस हो रही है...';

  @override
  String get miscPaywallDisclaimerHeader => 'जानकारी';

  @override
  String get miscPaywallDisclaimerBody =>
      'हर अवधि के अंत में सदस्यता अपने आप नवीनीकृत होती है; आप कभी भी रद्द कर सकते हैं। भुगतान App Store / Google Play से लिया जाता है। ';

  @override
  String get miscPaywallRightOfWithdrawal => 'अनुबंध से हटने का अधिकार';

  @override
  String get miscPaywallTermsOfUse => 'उपयोग की शर्तें';

  @override
  String get miscPaywallPrivacyNotice => 'गोपनीयता सूचना';

  @override
  String get miscPaywallFree => 'मुफ़्त';

  @override
  String get miscPaywallProductUnavailable =>
      'चुना हुआ उत्पाद अभी स्टोर से नहीं मिल पा रहा है। कृपया कुछ सेकंड बाद फिर कोशिश करें।';

  @override
  String get miscPaywallPurchasePending =>
      'आपकी खरीद की मंज़ूरी बाकी है। पुष्टि होने पर आपको सूचित किया जाएगा।';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'बहाली विफल रही: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain एक Premium सुविधा है';
  }

  @override
  String get miscPaywallLockedBody =>
      'सभी क्षेत्रों को खोलने और उन्नत विश्लेषण इस्तेमाल करने के लिए सदस्यता शुरू करें।';

  @override
  String get miscPaywallUpgrade => 'अपग्रेड करें';

  @override
  String get miscWeeklyTopBarLabel => 'जीवन · चिंतन';

  @override
  String get miscWeeklyTitle => 'Z-रिपोर्ट';

  @override
  String get miscWeeklySectionEssence => 'इस सप्ताह का सार';

  @override
  String get miscWeeklyAiRoleTag => 'चिंतन · AI';

  @override
  String get miscWeeklySectionRetreat => 'साप्ताहिक चिंतन';

  @override
  String get miscErrorStateTitle => 'कुछ गड़बड़ हुई';

  @override
  String get onboardingConsentDialogTitle => 'आखिरी पुष्टियाँ';

  @override
  String get onboardingConsentIntro =>
      'LifeOS शुरू करने से पहले हमें ये पुष्टियाँ चाहिए:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'मैंने गोपनीयता नीति पढ़ ली है और इसे स्वीकार करता/करती हूँ';

  @override
  String get onboardingConsentPrivacyLink => 'गोपनीयता नीति पढ़ें';

  @override
  String get onboardingConsentTermsTitle =>
      'मैं उपयोग की शर्तें स्वीकार करता/करती हूँ';

  @override
  String get onboardingConsentTermsLink => 'शर्तें पढ़ें';

  @override
  String get onboardingConsentAiTitle =>
      'AI सुविधाएँ चालू करें (आपके सवाल एक AI सेवा द्वारा प्रोसेस किए जाते हैं)';

  @override
  String get onboardingConsentAiHint =>
      'आपके पिछले डेटा का इस्तेमाल AI को प्रशिक्षित करने में नहीं होता। आप बाद में मैं → गोपनीयता से इसे बंद कर सकते हैं।';

  @override
  String get onboardingConsentSyncTitle => 'क्लाउड सिंक (वैकल्पिक)';

  @override
  String get onboardingConsentSyncHint =>
      'अलग-अलग डिवाइस के बीच सिंक करने के लिए। चाहें तो इसे बंद रखें।';

  @override
  String get onboardingConsentCancelButton => 'रद्द करें';

  @override
  String get onboardingConsentConfirmButton => 'पुष्टि करें और शुरू करें';

  @override
  String get onboardingRecoTopBar => 'आपके लिए सुझाया गया';

  @override
  String get onboardingRecoTitle => 'कहाँ से शुरू करें?';

  @override
  String get onboardingRecoSubtitle =>
      'एक क्षेत्र चुनें — मैं वैज्ञानिक आधार वाला शुरुआती समूह सुझाऊँगा।';

  @override
  String get onboardingRecoFocusSleep => 'बेहतर नींद';

  @override
  String get onboardingRecoFocusFitness => 'गतिविधि';

  @override
  String get onboardingRecoFocusMind => 'मन / तनाव';

  @override
  String get onboardingRecoFocusLearning => 'सीखना / एकाग्रता';

  @override
  String get onboardingRecoFocusNutrition => 'पोषण';

  @override
  String get onboardingRecoFocusNewHabit => 'नई आदत';

  @override
  String get onboardingRecoSeededNote =>
      'शुरुआती सवालों के आपके जवाबों से चुना गया — चाहें तो बदलें।';

  @override
  String get onboardingRecoDailyTimeLabel => 'रोज़ का समय';

  @override
  String get onboardingRecoTimeLow => 'थोड़ा · 5 मिनट';

  @override
  String get onboardingRecoTimeMedium => 'मध्यम · 15 मिनट';

  @override
  String get onboardingRecoTimeHigh => 'भरपूर · 45 मिनट';

  @override
  String get onboardingRecoStructureTitle => 'मुझे मार्गदर्शित कार्यक्रम चाहिए';

  @override
  String get onboardingRecoStructureSubtitle =>
      'कई दिनों की कदम-दर-कदम यात्रा जोड़ता है।';

  @override
  String get onboardingRecoForYouLabel => 'आपके लिए';

  @override
  String get onboardingRecoProgramLabel => 'कार्यक्रम';

  @override
  String get onboardingRecoProgramSubtitle => 'मार्गदर्शित यात्रा';

  @override
  String get onboardingRecoRoutinesLabel => 'दिनचर्याएँ';

  @override
  String get onboardingRecoAddAllButton => 'सभी जोड़ें';

  @override
  String get onboardingRecoSkip => 'अभी छोड़ें';

  @override
  String get onboardingPersonaHeaderLabel => 'पहचान का चुनाव';

  @override
  String get onboardingPersonaTitle => 'आप कौन हैं?';

  @override
  String get onboardingPersonaSubtitle =>
      'आपके चुनाव से LifeOS आपके अनुसार बनता है — डैशबोर्ड, शुरुआती लक्ष्य और AI के सुझाव उसी के हिसाब से ढलते हैं।';

  @override
  String get onboardingPersonaConfirmEmpty => 'एक पहचान चुनें';

  @override
  String get onboardingPersonaConfirmSelected => 'मेरी पहचान की पुष्टि करें →';

  @override
  String get onboardingPersonaAthleteTitle => 'खिलाड़ी';

  @override
  String get onboardingPersonaAthleteTagline => 'प्रदर्शन, रिकवरी, प्रशिक्षण';

  @override
  String get onboardingPersonaProfessionalTitle => 'पेशेवर';

  @override
  String get onboardingPersonaProfessionalTagline => 'उत्पादकता, वित्त, संतुलन';

  @override
  String get onboardingPersonaStudentTitle => 'विद्यार्थी';

  @override
  String get onboardingPersonaStudentTagline => 'पढ़ाई, फ़्लैशकार्ड, एकाग्रता';

  @override
  String get onboardingPersonaParentTitle => 'अभिभावक';

  @override
  String get onboardingPersonaParentTagline => 'परिवार, दिनचर्या, योजना';

  @override
  String get onboardingPersonaRetireeTitle => 'सेवानिवृत्त';

  @override
  String get onboardingPersonaRetireeTagline => 'स्वास्थ्य, सामाजिक जीवन, शौक';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'उद्यमी';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, माप, विकास';

  @override
  String get onboardingPersonaCustomTitle => 'मनमुताबिक';

  @override
  String get onboardingPersonaCustomTagline =>
      'सभी डैशबोर्ड चालू, खुद सेटअप करें';

  @override
  String get onboardingHealthAppBarTitle => 'स्वास्थ्य प्रोफ़ाइल';

  @override
  String get onboardingHealthStep1Title => 'बुनियादी जानकारी';

  @override
  String get onboardingHealthStep1Desc =>
      'आपके BMR और TDEE की सटीक गणना के लिए ये जानकारी चाहिए।';

  @override
  String get onboardingHealthFillAllError => 'कृपया सभी फ़ील्ड भरें';

  @override
  String get onboardingHealthGenderMale => 'पुरुष';

  @override
  String get onboardingHealthGenderFemale => 'महिला';

  @override
  String get onboardingHealthFieldAge => 'उम्र';

  @override
  String get onboardingHealthFieldHeight => 'कद';

  @override
  String get onboardingHealthFieldWeight => 'वज़न';

  @override
  String get onboardingHealthStep2Title => 'चिकित्सा इतिहास';

  @override
  String get onboardingHealthStep2Desc =>
      'कोई मौजूदा स्वास्थ्य स्थिति, एलर्जी या दवा?';

  @override
  String get onboardingHealthAddMedicalItem =>
      'चिकित्सा संबंधी जानकारी जोड़ें (वैकल्पिक)';

  @override
  String get onboardingHealthStep3Title => 'मुख्य लक्ष्य';

  @override
  String get onboardingHealthStep3Desc => 'आप क्या हासिल करना चाहते हैं?';

  @override
  String get onboardingHealthGoalCut => 'शरीर की चर्बी घटाना';

  @override
  String get onboardingHealthGoalBulk => 'शरीर का वज़न बढ़ाना';

  @override
  String get onboardingHealthGoalMaintain => 'बनाए रखना';

  @override
  String get onboardingHealthGoalRecomp => 'चर्बी घटाना और मांसपेशियाँ बढ़ाना';

  @override
  String get onboardingHealthStep4Title => 'गतिविधि का स्तर';

  @override
  String get onboardingHealthStep4Desc => 'औसतन आप कितने सक्रिय रहते हैं?';

  @override
  String get onboardingHealthActivitySedentary => 'कम गतिविधि (1.2)';

  @override
  String get onboardingHealthActivityLight => 'हल्की गतिविधि (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'मध्यम गतिविधि (1.55)';

  @override
  String get onboardingHealthActivityActive => 'सक्रिय (1.725)';

  @override
  String get onboardingHealthStep5Title => 'खानपान की पसंद';

  @override
  String get onboardingHealthStep5Desc =>
      'आप अपने मैक्रोपोषक तत्वों का बँटवारा कैसे पसंद करते हैं?';

  @override
  String get onboardingHealthDietBalanced => 'संतुलित';

  @override
  String get onboardingHealthDietHighProtein => 'अधिक प्रोटीन';

  @override
  String get onboardingHealthDietLowCarb => 'कम कार्बोहाइड्रेट';

  @override
  String get onboardingHealthStep6Title => 'व्यायाम की रूपरेखा';

  @override
  String get onboardingHealthStep6Desc =>
      'सप्ताह में अलग-अलग व्यायाम का बँटवारा तय करें।';

  @override
  String get onboardingHealthStep6Placeholder =>
      'व्यायाम विभाजन का मसौदा... अभी आगे पर टैप करें।';

  @override
  String get onboardingHealthStep7Title => 'व्यायाम बनाने का साधन';

  @override
  String get onboardingHealthStep7Desc => 'हर दिन के लिए अपने व्यायाम चुनें।';

  @override
  String get onboardingHealthStep7Placeholder =>
      'अपनी दिनचर्या बनाएँ... कार्डियो पर जाने के लिए आगे पर टैप करें';

  @override
  String get onboardingHealthStep8Title => 'कार्डियो लक्ष्य';

  @override
  String get onboardingHealthStep8Desc => 'सप्ताह के लक्ष्य मिनट।';

  @override
  String get onboardingHealthFieldMinPerWeek => 'मिनट / सप्ताह';

  @override
  String get onboardingHealthStep9Title => 'पानी का लक्ष्य';

  @override
  String get onboardingHealthStep9Desc =>
      'हम शरीर के हर kg वज़न के लिए 35 ml की सलाह देते हैं।';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / दिन';

  @override
  String get onboardingHealthStep10Title => 'नींद का लक्ष्य';

  @override
  String get onboardingHealthStep10Desc => 'हर रात 7–9 घंटे का लक्ष्य रखें।';

  @override
  String get onboardingHealthFieldHours => 'घंटे';

  @override
  String get onboardingHealthStep11Title => 'समीक्षा करें और योजना बनाएँ';

  @override
  String get onboardingHealthStep11Desc =>
      'ये आपके गणना किए गए शुरुआती मान हैं।';

  @override
  String get onboardingHealthSummaryGoal => 'लक्ष्य';

  @override
  String get onboardingHealthSummaryTargetCalories => 'लक्षित कैलोरी';

  @override
  String get onboardingHealthSummaryProtein => 'प्रोटीन';

  @override
  String get onboardingHealthSummaryFat => 'वसा';

  @override
  String get onboardingHealthSummaryCarbs => 'कार्बोहाइड्रेट';

  @override
  String get onboardingHealthSubmitBuilding => 'तैयार हो रहा है...';

  @override
  String get onboardingHealthSubmitButton => 'सेटअप पूरा करें';

  @override
  String get onboardingWizardBack => 'पीछे';

  @override
  String get onboardingFinanceAppBarTitle => 'वित्त का सेटअप';

  @override
  String get onboardingFinanceSkip => 'छोड़ें';

  @override
  String get onboardingFinanceStep1Title => 'आय का प्रकार';

  @override
  String get onboardingFinanceStep1Subtitle => 'आपकी मुख्य आय कैसे होती है?';

  @override
  String get onboardingFinanceIncomeSalary => 'वेतन';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'स्वरोज़गार';

  @override
  String get onboardingFinanceIncomeMixed => 'मिश्रित';

  @override
  String get onboardingFinancePayFreqLabel => 'भुगतान की आवृत्ति';

  @override
  String get onboardingFinancePayWeekly => 'साप्ताहिक';

  @override
  String get onboardingFinancePayBiweekly => 'हर दो सप्ताह में';

  @override
  String get onboardingFinancePayMonthly => 'मासिक';

  @override
  String get onboardingFinanceStep2Title => 'मासिक आँकड़े';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'अपनी मासिक राशियों का अनुमान दर्ज करें।';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'मासिक आय';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => 'मासिक नियत खर्च';

  @override
  String get onboardingFinanceDailyNetBudget => 'रोज़ का शुद्ध बजट';

  @override
  String get onboardingFinanceStep3Title => 'देय ज़िम्मेदारियाँ';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'क्या आपके ऊपर कोई कर्ज़ या नियमित देय ज़िम्मेदारी है?';

  @override
  String get onboardingFinanceDebtNo => 'कोई कर्ज़ नहीं';

  @override
  String get onboardingFinanceDebtYes => 'कर्ज़ है';

  @override
  String get onboardingFinanceObligationLabel => 'देय ज़िम्मेदारियों का स्तर';

  @override
  String get onboardingFinanceLevelLow => 'कम';

  @override
  String get onboardingFinanceLevelMedium => 'मध्यम';

  @override
  String get onboardingFinanceLevelHigh => 'ज़्यादा';

  @override
  String get onboardingFinanceStep4Title => 'जोखिम प्रोफ़ाइल';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'निवेश में जोखिम लेने को लेकर आप कितने सहज हैं?';

  @override
  String get onboardingFinanceRiskConservative => 'सावधानी वाला';

  @override
  String get onboardingFinanceRiskBalanced => 'संतुलित';

  @override
  String get onboardingFinanceRiskAggressive => 'अधिक जोखिम वाला';

  @override
  String get onboardingFinanceHorizonLabel => 'निवेश की अवधि';

  @override
  String get onboardingFinanceHorizonShort => 'छोटी (< 2 वर्ष)';

  @override
  String get onboardingFinanceHorizonMedium => 'मध्यम (2–5 वर्ष)';

  @override
  String get onboardingFinanceHorizonLong => 'लंबी (5+ वर्ष)';

  @override
  String get onboardingFinanceStep5Title => 'पोर्टफ़ोलियो';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'चाहें तो अपनी मौजूदा संपत्तियाँ जोड़ें। आप यह चरण छोड़ सकते हैं।';

  @override
  String get onboardingFinanceAddAsset => 'संपत्ति जोड़ें';

  @override
  String get onboardingFinanceStep6Title => 'बचत के लक्ष्य';

  @override
  String get onboardingFinanceStep6Subtitle => 'अपने वित्तीय लक्ष्य तय करें।';

  @override
  String get onboardingFinanceSavingsRate => 'बचत की दर';

  @override
  String get onboardingFinanceEmergencyFund => 'आपातकालीन निधि';

  @override
  String get onboardingFinanceMonthlySavings => 'मासिक बचत';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'आपातकालीन निधि का लक्ष्य';

  @override
  String get onboardingFinanceStep7Title => 'समीक्षा करें और बनाएँ';

  @override
  String get onboardingFinanceStep7Subtitle => 'आपका वित्तीय परिवेश तैयार है।';

  @override
  String get onboardingFinanceSubmitButton => 'सेटअप पूरा करें';

  @override
  String get onboardingFinanceSummaryIncomeType => 'आय का प्रकार';

  @override
  String get onboardingFinanceSummaryPayFreq => 'भुगतान की आवृत्ति';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'नियत खर्च';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'जोखिम प्रोफ़ाइल';

  @override
  String get onboardingFinanceSummaryHorizon => 'समयावधि';

  @override
  String get onboardingFinanceSummaryAssets => 'संपत्तियाँ';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'लक्षित बचत';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'संपत्ति जोड़ें';

  @override
  String get onboardingFinanceAssetFieldType => 'प्रकार';

  @override
  String get onboardingFinanceAssetFieldName => 'नाम (वैकल्पिक)';

  @override
  String get onboardingFinanceDialogCancel => 'रद्द करें';

  @override
  String get onboardingFinanceDialogAdd => 'जोड़ें';

  @override
  String get routinesTopBarTitle => 'मेरी दिनचर्याएँ';

  @override
  String get routinesNewFab => 'नई दिनचर्या';

  @override
  String get routinesModuleAll => 'सभी';

  @override
  String get routinesModuleHealth => 'स्वास्थ्य';

  @override
  String get routinesModuleLife => 'जीवन';

  @override
  String get routinesModuleEducation => 'शिक्षा';

  @override
  String get routinesModuleFinance => 'वित्त';

  @override
  String get routinesActiveHeading => 'सक्रिय दिनचर्याएँ';

  @override
  String get routinesSearchHint => 'दिनचर्याएँ खोजें…';

  @override
  String get routinesNoFilterMatch => 'फ़िल्टर से कोई दिनचर्या मेल नहीं खाती';

  @override
  String get routinesEmptyTitle => 'आपकी अभी कोई दिनचर्या नहीं है';

  @override
  String get routinesEmptySubtitle =>
      'टेम्पलेट लाइब्रेरी से चुनें या शुरुआत से अपनी दिनचर्या बनाएँ।';

  @override
  String get routinesBrowseTemplates => 'टेम्पलेट देखें';

  @override
  String get routinesDeleteDialogTitle => 'दिनचर्या मिटाएँ?';

  @override
  String get routinesCancel => 'रद्द करें';

  @override
  String get routinesDelete => 'मिटाएँ';

  @override
  String get routinesGentleStreakTooltip =>
      'लचीला सिलसिला: 1 बार छोड़ सकते हैं';

  @override
  String get routinesCompleteTodayTooltip => 'आज पूरा करें';

  @override
  String get routinesDetailTopBarTitle => 'दिनचर्या';

  @override
  String get routinesPillCritical => 'अत्यंत महत्वपूर्ण';

  @override
  String get routinesPillGentleStreak => 'लचीला सिलसिला';

  @override
  String get routinesPillStrictStreak => 'सख्त सिलसिला';

  @override
  String get routinesHeatmapSectionLabel => 'पिछले 12 सप्ताह';

  @override
  String get routinesConsistencySectionLabel => 'निरंतरता · 7 दिनों का औसत';

  @override
  String get routinesEditButton => 'बदलें';

  @override
  String get routinesCompleteTodayButton => 'आज पूरा करें';

  @override
  String get routinesDeleteRoutineButton => 'दिनचर्या मिटाएँ';

  @override
  String get routinesTemplateSourceLabel => 'टेम्पलेट का स्रोत';

  @override
  String get routinesIdentityLabel => 'पहचान · क्यों';

  @override
  String get routinesNotesLabel => 'नोट';

  @override
  String get routinesConsistencyChartEmpty =>
      'कुछ दिन पूरे करने पर आपकी निरंतरता का ग्राफ़ यहाँ दिखेगा।';

  @override
  String get routinesBuilderEditTopBar => 'बदलें';

  @override
  String get routinesBuilderNewTopBar => 'नई दिनचर्या';

  @override
  String get routinesBuilderEditHeading => 'दिनचर्या बदलें';

  @override
  String get routinesBuilderNewHeading => 'शुरुआत से दिनचर्या';

  @override
  String get routinesBuilderEditSubtitle =>
      'इस दिनचर्या के फ़ील्ड अपडेट करें। पिछले पूरे किए दिन सुरक्षित रहते हैं।';

  @override
  String get routinesBuilderNewSubtitle =>
      'टेम्पलेट की जगह अपनी दिनचर्या जोड़ें। सब एक स्क्रीन पर।';

  @override
  String get routinesBuilderNameLabel => 'नाम';

  @override
  String get routinesBuilderNameHint => 'जैसे सुबह 10 मिनट ध्यान';

  @override
  String get routinesBuilderIdentityLabel => 'पहचान · क्यों (वैकल्पिक)';

  @override
  String get routinesBuilderIdentityHelp =>
      'यह दिनचर्या आपको कैसा व्यक्ति बनाती है? पहचान पर आधारित आदतें ज़्यादा समय टिकती हैं।';

  @override
  String get routinesBuilderIdentityHint =>
      'जैसे मैं स्वस्थ और अनुशासित व्यक्ति बनना चाहता हूँ';

  @override
  String get routinesBuilderTrackTypeLabel => 'आप इसे कैसे ट्रैक करते हैं?';

  @override
  String get routinesKindCheckbox => 'चेक करें';

  @override
  String get routinesKindQuantity => 'गिनती';

  @override
  String get routinesKindDuration => 'अवधि (मिनट)';

  @override
  String get routinesKindTargetByDate => 'तारीख के अनुसार';

  @override
  String get routinesKindAvoid => 'छोड़ें';

  @override
  String get routinesHealthSourceSteps => 'कदम';

  @override
  String get routinesHealthSourceSleep => 'नींद';

  @override
  String get routinesHealthSourceWorkout => 'व्यायाम';

  @override
  String get routinesModuleLifeChip => 'जीवन';

  @override
  String get routinesWeekdayMon => 'सोम';

  @override
  String get routinesWeekdayTue => 'मंगल';

  @override
  String get routinesWeekdayWed => 'बुध';

  @override
  String get routinesWeekdayThu => 'गुरु';

  @override
  String get routinesWeekdayFri => 'शुक्र';

  @override
  String get routinesWeekdaySat => 'शनि';

  @override
  String get routinesWeekdaySun => 'रवि';

  @override
  String get routinesBuilderNotFoundSnack => 'दिनचर्या नहीं मिली';

  @override
  String get routinesBuilderNameRequiredSnack => 'दिनचर्या का नाम ज़रूरी है';

  @override
  String get routinesBuilderPickDaySnack => 'कम से कम एक दिन चुनें';

  @override
  String get routinesAvoidExplainer =>
      'छोड़ने की दिनचर्या: आप किसी ऐसे काम से बचते हैं जो नहीं करना चाहते (शराब, स्क्रीन, धूम्रपान…)। हर परहेज़ वाला दिन चिह्नित करें — आपका सिलसिला “परहेज़ वाले दिनों” की गिनती करता है।';

  @override
  String get routinesTargetHint3 => 'लक्ष्य (जैसे 3)';

  @override
  String get routinesUnitHintGlass => 'इकाई (जैसे गिलास)';

  @override
  String get routinesDurationHint20 => 'मिनटों में अवधि (जैसे 20)';

  @override
  String get routinesTargetHint5 => 'लक्ष्य (जैसे 5)';

  @override
  String get routinesUnitHintKg => 'इकाई (जैसे kg)';

  @override
  String get routinesPickEndDate => 'समाप्ति की तारीख चुनें';

  @override
  String get routinesHealthAutoLabel =>
      'स्वास्थ्य डेटा से अपने आप पूरा करें (वैकल्पिक)';

  @override
  String get routinesHealthStepsExplainer =>
      'रोज़ के कदम 7,000 से अधिक होते ही Apple Health / Health Connect इस दिनचर्या को अपने आप पूरा चिह्नित करता है। अनुमति डिवाइस पर माँगी जाती है।';

  @override
  String get routinesHealthSleepExplainer =>
      'रात की नींद 6 घंटे (360 मिनट) से अधिक होते ही यह दिनचर्या अपने आप पूरी होती है। अनुमति डिवाइस पर माँगी जाती है।';

  @override
  String get routinesHealthWorkoutExplainer =>
      'उस दिन व्यायाम का रिकॉर्ड मिलने पर यह दिनचर्या अपने आप पूरी होती है। अनुमति डिवाइस पर माँगी जाती है।';

  @override
  String get routinesAreaLabel => 'कौन-सा क्षेत्र?';

  @override
  String get routinesFrequencyLabel => 'आवृत्ति';

  @override
  String get routinesFreqDailySegment => 'हर दिन';

  @override
  String get routinesFreqSpecificDaysSegment => 'चुने हुए दिन';

  @override
  String get routinesDescriptionLabel => 'विवरण (वैकल्पिक)';

  @override
  String get routinesDescriptionHint => 'जैसे हर दिन जागने के तुरंत बाद';

  @override
  String get routinesReminderLabel => 'अनुस्मारक';

  @override
  String get routinesReminderNone => 'कोई अनुस्मारक नहीं (जोड़ें)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'आप आम तौर पर $time के आसपास दर्ज करते हैं';
  }

  @override
  String get routinesReminderUseSuggestion => 'इस्तेमाल करें';

  @override
  String get routinesCriticalLabel => 'अत्यंत महत्वपूर्ण दिनचर्या';

  @override
  String get routinesCriticalSub =>
      'इस दिनचर्या को छोड़ने पर दिन को “आधा पूरा” स्कोर मिलता है';

  @override
  String get routinesGentleStreakLabel => 'लचीला सिलसिला';

  @override
  String get routinesGentleStreakSub =>
      'चालू: 1 बार छोड़ सकते हैं। बंद: सख्त — एक चूक से सिलसिला रीसेट हो जाता है।';

  @override
  String get routinesSaveChangesButton => 'बदलाव सहेजें';

  @override
  String get routinesSaveRoutineButton => 'दिनचर्या सहेजें';

  @override
  String get routinesInsightsTopBar => 'विश्लेषण';

  @override
  String get routinesInsightsEmpty =>
      'अभी कोई दिनचर्या नहीं है। कुछ दिनचर्याएँ जोड़ने और पूरी करने पर आपके विश्लेषण यहाँ दिखेंगे।';

  @override
  String get routinesInsightsHeading => 'दिनचर्या का विश्लेषण';

  @override
  String get routinesStatActive => 'सक्रिय दिनचर्याएँ';

  @override
  String get routinesStatTotalCompletions => 'कुल बार पूरा किया';

  @override
  String get routinesStatLast30 => 'पिछले 30 दिन';

  @override
  String get routinesStatConsistency => 'निरंतरता';

  @override
  String get routinesInsightMostConsistent => 'सबसे नियमित';

  @override
  String get routinesInsightStrongestWeekday => 'आपका सबसे मज़बूत दिन';

  @override
  String get routinesModuleBreakdownLabel => 'मॉड्यूल के अनुसार विवरण';

  @override
  String get routinesHealthSectionLabel => 'स्वास्थ्य';

  @override
  String get routinesHealthSyncDescription =>
      'Apple Health / Health Connect से कदम, नींद और व्यायाम का डेटा पढ़कर मेल खाने वाली दिनचर्याएँ अपने आप पूरी करता है। अनुमति डिवाइस पर माँगी जाती है।';

  @override
  String get routinesHealthSyncFailed =>
      'स्वास्थ्य डेटा नहीं पढ़ा जा सका — डिवाइस पर अनुमति चाहिए।';

  @override
  String get routinesHealthSyncNoMatch =>
      'पूरा करने के लिए मेल खाता स्वास्थ्य डेटा नहीं मिला।';

  @override
  String get routinesHealthSyncBusy => 'सिंक हो रहा है…';

  @override
  String get routinesHealthSyncButton => 'स्वास्थ्य डेटा से सिंक करें';

  @override
  String get routinesValueCheckInEnterValue => 'आज का मान दर्ज करें';

  @override
  String get routinesValueCheckInValueHint => 'मान';

  @override
  String get routinesValueCheckInNoteHint => 'नोट (वैकल्पिक)';

  @override
  String get routinesValueCheckInInvalidNumber => 'मान्य संख्या दर्ज करें';

  @override
  String get routinesValueCheckInCancel => 'रद्द करें';

  @override
  String get routinesSaveButton => 'सहेजें';

  @override
  String get routinesTodaySectionLabel => 'मेरी दिनचर्याएँ';

  @override
  String get routinesTodaySeeAll => 'सभी देखें';

  @override
  String get routinesTodayEmptyTitle => 'आपकी अभी कोई दिनचर्या नहीं है';

  @override
  String get routinesTodayEmptySubtitle =>
      'टेम्पलेट लाइब्रेरी से चुनें या अपनी दिनचर्या बनाएँ';

  @override
  String get routinesTodayGentleStreakTooltip => 'लचीला सिलसिला';

  @override
  String get routinesTodayCompleteTooltip => 'पूरा करें';

  @override
  String get routinesMonthJan => 'जन.';

  @override
  String get routinesMonthFeb => 'फ़र.';

  @override
  String get routinesMonthMar => 'मार्च';

  @override
  String get routinesMonthApr => 'अप्रै.';

  @override
  String get routinesMonthMay => 'मई';

  @override
  String get routinesMonthJun => 'जून';

  @override
  String get routinesMonthJul => 'जुल.';

  @override
  String get routinesMonthAug => 'अग.';

  @override
  String get routinesMonthSep => 'सितं.';

  @override
  String get routinesMonthOct => 'अक्टू.';

  @override
  String get routinesMonthNov => 'नवं.';

  @override
  String get routinesMonthDec => 'दिसं.';

  @override
  String get settingsTopBarTitle => 'सेटिंग';

  @override
  String get settingsHeroTitle => 'मैं।';

  @override
  String get settingsSectionProfile => 'प्रोफ़ाइल';

  @override
  String get settingsRowIdentityTitle => 'आपकी पहचान';

  @override
  String get settingsRowIdentitySub => 'शारीरिक माप, लक्ष्य, सोने का समय';

  @override
  String get settingsRowArchivedCategoriesTitle => 'संग्रहीत श्रेणियाँ';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'संग्रहीत की गई चीज़ें देखें और बहाल करें';

  @override
  String get settingsRowMentorPersonaTitle => 'मार्गदर्शक का व्यक्तित्व';

  @override
  String get settingsRowMentorPersonaSub => 'AI कोच की बातचीत का लहजा चुनें';

  @override
  String get settingsRowAiMemoryTitle => 'AI मेमोरी';

  @override
  String get settingsRowAiMemorySub =>
      'AI को आपके बारे में याद रहने वाली बातें';

  @override
  String get settingsRowRoutinesTitle => 'मेरी दिनचर्याएँ';

  @override
  String get settingsRowRoutinesSub =>
      'सक्रिय दिनचर्याएँ देखें, पूरी करें और बदलें';

  @override
  String get settingsRowInsightsTitle => 'विश्लेषण';

  @override
  String get settingsRowInsightsSub =>
      'निरंतरता, सबसे नियमित दिनचर्या, मॉड्यूल के अनुसार विवरण';

  @override
  String get settingsRowBrainSetupTitle => 'ब्रेन सेटअप';

  @override
  String get settingsRowBrainSetupSub =>
      'स्वास्थ्य प्रोफ़ाइल + मौजूदा/मनचाहा व्यक्तित्व + लक्ष्यों से ब्रेन को शुरुआती जानकारी दें';

  @override
  String get settingsRowBrainInsightsTitle => 'ब्रेन का विश्लेषण';

  @override
  String get settingsRowBrainInsightsSub =>
      'अलग-अलग क्षेत्रों के पैटर्न + ब्रेन से निजी सवाल पूछें';

  @override
  String get settingsRowZReportTitle => 'Z-रिपोर्ट (दैनिक)';

  @override
  String get settingsRowZReportSub =>
      'हर शाम आवाज़ या पाठ से अपना दिन ब्रेन में दर्ज करें';

  @override
  String get settingsRowBrainSettingsTitle => 'ब्रेन सेटिंग';

  @override
  String get settingsRowBrainSettingsSub => 'गोपनीयता + ब्रेन रीसेट';

  @override
  String get settingsRowProgramsTitle => 'कार्यक्रम';

  @override
  String get settingsRowProgramsSub =>
      'कई दिनों के कार्यक्रम — 21 दिनों में सुबह की नई शुरुआत आदि।';

  @override
  String get settingsSectionFinance => 'वित्त';

  @override
  String get settingsRowCategoryRulesTitle => 'अपने आप श्रेणी तय करने के नियम';

  @override
  String get settingsRowCategoryRulesSub => 'विक्रेता → श्रेणी तय करना';

  @override
  String get settingsRowSubscriptionsTitle => 'सदस्यताएँ';

  @override
  String get settingsRowSubscriptionsSub =>
      'सक्रिय और इस्तेमाल न होने वाली सदस्यताएँ ट्रैक करें';

  @override
  String get settingsSectionAccount => 'खाता';

  @override
  String get settingsRowSignInTitle => 'साइन इन / साइन अप';

  @override
  String get settingsRowSignInSub => 'क्लाउड सिंक के लिए';

  @override
  String get settingsRowSignOutTitle => 'साइन आउट';

  @override
  String get settingsRowSignOutSub => 'इस डिवाइस पर क्लाउड सिंक रुक जाएगा';

  @override
  String get settingsSignOutDialogTitle => 'साइन आउट करें?';

  @override
  String get settingsSignOutDialogBody =>
      'आपका स्थानीय डेटा इस डिवाइस पर रहता है। दोबारा साइन इन करने तक क्लाउड सिंक रुकता है।';

  @override
  String get settingsSignedOutSnack => 'साइन आउट हो गया।';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'इस डिवाइस पर साइन आउट हो गया। सर्वर का सत्र रद्द होने की पुष्टि नहीं हो सकी।';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'प्रदाता के क्रेडेंशियल हटाए नहीं जा सके। फिर साइन आउट करने की कोशिश करें।';

  @override
  String get settingsRowPlansTitle => 'योजनाएँ / अपग्रेड';

  @override
  String get settingsRowPlansSub => 'मुफ़्त / Premium — स्टोर के विकल्प';

  @override
  String get settingsSectionData => 'डेटा';

  @override
  String get settingsRowCategoriesTitle => 'श्रेणियाँ';

  @override
  String get settingsRowCategoriesSub =>
      'सक्रिय और संग्रहीत ट्रैकिंग श्रेणियाँ';

  @override
  String get settingsRowTrackersTitle => 'मनमुताबिक माप';

  @override
  String get settingsRowTrackersSub =>
      'अपने रोज़ के मापों से कुछ भी ट्रैक करें';

  @override
  String get settingsRowTemplateLibraryTitle => 'टेम्पलेट लाइब्रेरी';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60+ तैयार योजनाएँ · प्रशिक्षण, पोषण, वित्त, आदतें';

  @override
  String get settingsRowSyncNowTitle => 'अभी सिंक करें';

  @override
  String get settingsRowSyncNowSub => 'क्लाउड के साथ हाथ से सिंक करें';

  @override
  String get settingsSyncStartedSnack => 'सिंक शुरू हुआ।';

  @override
  String get settingsSyncDoneSnack => 'सिंक पूरा हुआ — आपका डेटा अद्यतित है।';

  @override
  String get settingsSyncHeldSub =>
      'कुछ रिकॉर्ड रोके गए हैं — देखने के लिए टैप करें';

  @override
  String get settingsSyncHeldDialogTitle => 'रोके गए रिकॉर्ड';

  @override
  String get settingsSyncHeldDialogBody =>
      'यह डिवाइस 30 दिन से ज़्यादा ऑफ़लाइन रहा, इसलिए जो रिकॉर्ड अब सर्वर पर नहीं हैं वे अपलोड नहीं हुए — हो सकता है किसी दूसरे डिवाइस ने उन्हें हटा दिया हो। दोबारा सिंक पहले इस डिवाइस पर बैकअप सहेजता है, फिर सर्वर की पूरी स्थिति लोड करता है (सर्वर मान्य है, हटाए गए रिकॉर्ड हटे रहते हैं) और आपके न भेजे गए बदलाव फिर से भेजता है। कहीं और हटाए गए रिकॉर्ड के बदलाव छोड़ दिए जाते हैं।';

  @override
  String get settingsSyncResyncAction => 'दोबारा सिंक करें';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued बदलाव फिर भेजे गए',
      one: '$requeued बदलाव फिर भेजा गया',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded छोड़े गए',
      one: '$discarded छोड़ा गया',
    );
    return 'दोबारा सिंक पूरा: $_temp0, $_temp1 क्योंकि रिकॉर्ड कहीं और हटाया गया था। बैकअप इस डिवाइस पर रहता है।';
  }

  @override
  String get syncBackupsTitle => 'सिंक बैकअप';

  @override
  String get syncBackupsIntro =>
      'हर दोबारा सिंक से पहले न भेजे गए बदलाव और रोके गए रिकॉर्ड इस डिवाइस पर सहेजे जाते हैं। बहाली उन्हें वापस लिखती और फिर से भेजती है; बैकअप बना रहता है।';

  @override
  String get syncBackupsEmpty =>
      'अभी कोई बैकअप नहीं है। पहली बार दोबारा सिंक करने पर यहाँ दिखेगा।';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 रिकॉर्ड';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count और';
  }

  @override
  String get syncBackupsRestoreAction => 'बहाल करें';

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
      other: '$skipped छोड़े गए (हमेशा के लिए हटाए गए या माप नहीं मिला)',
      one: '$skipped छोड़ा गया (हमेशा के लिए हटाया गया या माप नहीं मिला)',
    );
    return '$_temp0 रिकॉर्ड बहाल, $_temp1।';
  }

  @override
  String get syncBackupsConfirmBody =>
      'बहाली इन रिकॉर्ड के मौजूदा संस्करण को इस डिवाइस पर और सिंक के बाद आपके दूसरे डिवाइस पर बदल देगी। जारी रखें?';

  @override
  String get settingsSyncBackupsRowTitle => 'सिंक बैकअप';

  @override
  String get settingsSyncBackupsRowSub =>
      'दोबारा सिंक से पहले सहेजे गए रिकॉर्ड';

  @override
  String get settingsSyncQuotaSnack =>
      'क्लाउड स्टोरेज भर गया है। नए रिकॉर्ड और लंबे हुए बदलाव केवल इस डिवाइस पर रहते हैं। जगह बनाने के लिए संग्रह केंद्र में श्रेणियाँ हमेशा के लिए हटाएँ। आपके दूसरे डिवाइस के बदलाव आते रहेंगे।';

  @override
  String get settingsSyncTooLargeSnack =>
      'एक रिकॉर्ड सिंक होने के लिए बहुत बड़ा है। वह इसी डिवाइस पर रहता है और बाकी को नहीं रोकता।';

  @override
  String get settingsSyncQuotaRowSub =>
      'क्लाउड स्टोरेज भरा है: नए रिकॉर्ड इस डिवाइस पर रहते हैं';

  @override
  String get settingsSyncPausedSub =>
      'सिंक हमारी ओर से रुका हुआ है। आपका डेटा इस डिवाइस पर सुरक्षित है';

  @override
  String get settingsSyncPausedSnack =>
      'सिंक हमारी ओर से कुछ समय के लिए रुका हुआ है। आपका डेटा इस डिवाइस पर सुरक्षित है और कुछ भी नहीं खोया। बाद में यह अपने आप फिर चलेगा।';

  @override
  String get syncReviewTitle => 'दो डिवाइस पर बदला गया';

  @override
  String syncReviewRowSub(int count) {
    return 'देखने के लिए: $count';
  }

  @override
  String get syncReviewIntro =>
      'आपके दो डिवाइस ने एक ही रिकॉर्ड बदला, या यह डिवाइस अपना संस्करण नहीं पढ़ सका। मान्य संस्करण सबसे पहले है। दूसरा यहीं रहता है और आपके देखने के 30 दिन बाद हट जाता है।';

  @override
  String get syncReviewClock =>
      'कौन-सा बदलाव बाद का है, यह डिवाइस की घड़ियाँ तय करती हैं। अगर कोई घड़ी ग़लत है, तो ग़लत संस्करण मान्य हो सकता है।';

  @override
  String get syncReviewSeenBefore => 'पहले देखे गए';

  @override
  String get syncReviewMore =>
      'दोनों संस्करण किसी ऐसी चीज़ में भी अलग हैं जो यहाँ नहीं दिखती, जैसे आइकन, रंग या आवृत्ति।';

  @override
  String get syncReviewEmpty => 'देखने के लिए कुछ नहीं है।';

  @override
  String get syncReviewCounts => 'यह संस्करण मान्य है';

  @override
  String get syncReviewOther => 'यह संस्करण मान्य नहीं है';

  @override
  String get syncReviewThisDevice => 'यह डिवाइस';

  @override
  String get syncReviewOtherDevice => 'दूसरा डिवाइस';

  @override
  String get syncReviewDeleted => 'हटाया गया';

  @override
  String get syncReviewSeen => 'मैंने देख लिया';

  @override
  String syncReviewDropped(int count) {
    return 'सूची भर जाने से हटे पुराने संस्करण: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'LifeOS के नए संस्करण से सहेजे गए: $count। इन्हें देखने के लिए ऐप अपडेट करें।';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'पढ़े नहीं जा सके: $count। वे सर्वर पर रहते हैं; हम फिर कोशिश करेंगे।';
  }

  @override
  String get syncRefusedNotYours => 'दूसरे खाते के रिकॉर्ड नहीं दिखाए गए।';

  @override
  String get syncUpdateAppSnack =>
      'सिंक पूरा हुआ। कुछ रिकॉर्ड के लिए LifeOS का नया संस्करण चाहिए: ऐप अपडेट करें।';

  @override
  String get settingsRowExportTitle => 'एक्सपोर्ट करें';

  @override
  String get settingsRowExportSub => 'JSON / CSV डाउनलोड करें';

  @override
  String get settingsRowDoctorReportTitle => 'डॉक्टर के लिए रिपोर्ट (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'अपने स्वास्थ्य डेटा का स्पष्ट सारांश साझा करें';

  @override
  String get doctorReportPeriodTitle => 'रिपोर्ट की अवधि';

  @override
  String get doctorReportPeriod7 => 'पिछले 7 दिन';

  @override
  String get doctorReportPeriod30 => 'पिछले 30 दिन';

  @override
  String get doctorReportPeriod90 => 'पिछले 90 दिन';

  @override
  String get doctorReportNote =>
      'चिकित्सकों के साथ आसानी से साझा करने के लिए PDF अंग्रेज़ी में बनती है। आपके साझा करने का चुनाव करने तक कुछ भी डिवाइस से बाहर नहीं जाता।';

  @override
  String get doctorReportGenerate => 'बनाएँ और साझा करें';

  @override
  String get settingsRowBackupTitle => 'बैकअप';

  @override
  String get settingsRowBackupSub => 'स्थानीय आंशिक बैकअप';

  @override
  String get settingsRowArchiveTitle => 'संग्रह';

  @override
  String get settingsRowArchiveSub => 'सभी मासिक रिपोर्ट';

  @override
  String get settingsSectionDiagnostics => 'तकनीकी जाँच';

  @override
  String get settingsRowDiagnosticsTitle => 'तकनीकी जाँच';

  @override
  String get settingsRowDiagnosticsSub => 'ऐप लॉग, क्रैश रिपोर्ट';

  @override
  String get settingsRowHealthLogsTitle => 'ऐप लॉग';

  @override
  String get settingsRowHealthLogsSub => 'ऐप का विस्तृत तकनीकी लॉग';

  @override
  String get settingsRowPrivacyTitle => 'गोपनीयता';

  @override
  String get settingsRowPrivacySub =>
      'डेटा के नियंत्रण और वैकल्पिक क्रैश रिपोर्ट';

  @override
  String get settingsRowPrivacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get settingsRowPrivacyPolicySub => 'डेटा का इस्तेमाल, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => 'उपयोग की शर्तें';

  @override
  String get settingsRowTermsSub => 'सेवा की शर्तें, सदस्यता के नियम';

  @override
  String get settingsSectionAccountActions => 'खाते से जुड़ी कार्रवाइयाँ';

  @override
  String get settingsRowDeleteAccountTitle => 'मेरा खाता हमेशा के लिए मिटाएँ';

  @override
  String get settingsRowDeleteAccountSub =>
      'ऑनलाइन मिटाने का अनुरोध भेजता है और इस डिवाइस पर इस खाते का डेटा मिटा देता है।';

  @override
  String get settingsAppFooter =>
      'LifeOS · ऑफ़लाइन-प्रथम व्यक्तिगत जीवन संचालन प्रणाली।';

  @override
  String get settingsDeleteDialogTitle => 'खाता मिटाएँ';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => 'खाता मिटाने पर यह होगा:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• ऐप हमारे सर्वर से आपका ऑनलाइन खाता और सिंक किए गए रिकॉर्ड हटाने को कहता है। सर्वर के हटाने की पुष्टि करने के बाद ही वह इस डिवाइस पर इस खाते का डेटा मिटाता है; इस फ़ोन का अतिथि क्षेत्र और अन्य खाते बने रहते हैं। अगर फ़ोन पर किसी और का डेटा नहीं है, तो उस पर सब कुछ मिटा दिया जाता है और ऐप सेटअप से फिर शुरू होता है। अगर ऐप इसकी जाँच नहीं कर पाता, तो वह केवल इस खाते का डेटा मिटाता है। ऐप के पुराने संस्करणों की वे फ़ाइलें, जो किसी खाते की नहीं हैं, तब तक बनी रहती हैं जब तक कोई और फ़ोन का उपयोग करता है। अगर हटाना विफल हो या उसकी पुष्टि न हो सके, तो इस डिवाइस का कोई रिकॉर्ड नहीं मिटता (बाहरी डेटा सेवाओं के लिए आपकी खुद डाली गई कुंजियाँ पहले हटा दी जाती हैं); आप देखेंगे कि क्या बचा है और फिर से कोशिश कर सकेंगे।';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• आपकी सक्रिय सदस्यता हो तो उसे App Store/Play में अलग से रद्द करना होगा।';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• इस कार्रवाई को वापस नहीं किया जा सकता।';

  @override
  String get settingsDeleteConfirmPrompt =>
      'पुष्टि करने के लिए नीचे “DELETE” लिखें:';

  @override
  String get settingsCancelButton => 'रद्द करें';

  @override
  String get settingsDeleteAccountButton => 'मेरा खाता मिटाएँ';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'ऑनलाइन खाता मिटने की पुष्टि नहीं हुई';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'इस डिवाइस का डेटा साफ़ कर दिया गया है। आपके ऑनलाइन खाते और क्लाउड डेटा के मिटने की पुष्टि नहीं हो सकी; वे अभी भी मौजूद हो सकते हैं। मिटाने का अनुरोध भेजने के लिए फिर साइन इन करें या गोपनीयता नीति में दिए विवरण से सहायता से संपर्क करें।';

  @override
  String get settingsAccountDeletedSnack =>
      'आपका खाता मिटा दिया गया है। साइन आउट हो रहा है...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'खाता नहीं मिटाया जा सका: $error';
  }

  @override
  String get settingsDialogDismissButton => 'बंद करें';

  @override
  String get settingsDialogConfirmButton => 'ठीक है';

  @override
  String get settingsDomainFinance => 'वित्त';

  @override
  String get settingsDomainLife => 'जीवन';

  @override
  String get settingsDomainHealth => 'स्वास्थ्य';

  @override
  String get settingsDomainVehicle => 'वाहन';

  @override
  String get settingsDomainCalendar => 'कैलेंडर';

  @override
  String get settingsDomainEducation => 'शिक्षा';

  @override
  String get settingsMemoryHero => 'AI को क्या याद रहता है।';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बातें सहेजी गईं',
      one: '$count बात सहेजी गई',
    );
    return '$_temp0';
  }

  @override
  String get settingsMemoryComposerHint => 'नई बात जोड़ें...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'सहेजे जाने की पुष्टि नहीं हो सकी। आपका लिखा पाठ हटाया नहीं गया है।';

  @override
  String get settingsMemoryDeleteUnconfirmed =>
      'मिटाए जाने की पुष्टि नहीं हो सकी।';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      'मैं इसे आपके लिखे अनुसार, बिना श्रेणी के सहेजूँगा।';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'सभी · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'स्वास्थ्य · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'वित्त · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'शिक्षा · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'जीवन · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'वाहन · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'ये आपके सहेजे नोट हैं। आप यहाँ इन्हें जोड़ या हटा सकते हैं।';

  @override
  String get settingsMemoryCategoriesTitle => 'मेमोरी क्या सीख सकती है';

  @override
  String get settingsMemoryCategoriesSub =>
      'आपकी पुष्टि की गई प्रविष्टियों से सीखती है। कोई श्रेणी बंद करने पर उससे सीखा गया हट जाता है।';

  @override
  String get settingsMemoryCategoryRelationships => 'रिश्ते';

  @override
  String get settingsMemoryLearning => 'मेरे रिकॉर्ड से सीखें';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'अभी जवाब नहीं दिया: जब तक आप इसे चालू नहीं करते, इससे कुछ नहीं सीखा जाता।';

  @override
  String get settingsMemoryReset => 'मेमोरी रीसेट करें';

  @override
  String get settingsMemoryResetConfirm =>
      'मेमोरी में सब कुछ भूल जाएँ? सीखे गए पैटर्न अपने-आप वापस नहीं आएँगे।';

  @override
  String get settingsMemoryDerivedMeta =>
      'आपकी प्रविष्टियों से सीखा गया · वे प्रविष्टियाँ हटने पर हट जाएगा';

  @override
  String get mentorNoticeTitle => 'आपका मार्गदर्शक';

  @override
  String get mentorNoticeBody =>
      'आपके रिकॉर्ड से एक अवलोकन मिला है। ऐप खोलें और “विश्लेषण” में देखें।';

  @override
  String get settingsMentorNoticeTitle => 'मार्गदर्शक की सूचना';

  @override
  String get settingsMentorNoticeSub =>
      'आपके पुष्टि किए गए रिकॉर्ड से कोई अवलोकन मिलने पर एक छोटा नोट। अवलोकन और उसका स्रोत आप ऐप में पढ़ते हैं। आधार न हो तो कुछ नहीं भेजा जाता। अगर आपने “रोज़” चुना है और आपका कोई दिनचर्या अनुस्मारक है, तो यह अलग से नहीं, उसी के अंदर आता है।';

  @override
  String get settingsMentorNoticeDaily => 'रोज़';

  @override
  String get settingsMentorNoticeWeekly => 'साप्ताहिक';

  @override
  String get settingsMentorNoticeOff => 'बंद';

  @override
  String get mentorAskSectionLabel => 'अपने रिकॉर्ड से पूछें';

  @override
  String get mentorAskHelper =>
      'जवाब सिर्फ़ आपके पुष्टि किए गए रिकॉर्ड से, नीचे स्रोत के साथ। ऑफ़लाइन चलता है।';

  @override
  String get mentorAskHint => 'जैसे: मेरी नींद कैसी चल रही है?';

  @override
  String get mentorAskButton => 'पूछें';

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
    return '$label: पिछले 7 दिनों में औसत $recent ($_temp0 दिन), उससे पहले के 30 दिनों में $baseline ($_temp1 दिन)।';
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
    return '$label: पिछले 7 दिनों में औसत $recent ($_temp0 दिन); तुलना के लिए पहले का डेटा नहीं।';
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
    return '$label: पिछले 7 दिनों में कोई रिकॉर्ड नहीं; उससे पहले के 30 दिनों में औसत $baseline ($_temp0 दिन)।';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: पिछले 37 दिनों में कोई रिकॉर्ड नहीं।';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनों के',
      one: '$days दिन के',
    );
    return 'स्रोत: आपके $_temp0 रिकॉर्ड। पैटर्न कारण नहीं है।';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'यह सवाल आपके रिकॉर्ड से नहीं जुड़ पाया। आपके रिकॉर्ड इनमें हैं: $list।';
  }

  @override
  String get mentorAnswerNoRecords => 'जवाब देने के लिए अभी कोई रिकॉर्ड नहीं।';

  @override
  String get peopleSuggestLabel => 'व्यक्ति कार्ड से जोड़ें (वैकल्पिक)';

  @override
  String get peopleTitle => 'लोग';

  @override
  String get peopleSettingsSub => 'व्यक्ति कार्ड, सिर्फ़ इस डिवाइस पर';

  @override
  String get peopleIntro =>
      'जब आप किसी के बारे में लिखते हैं, तो पुष्टि स्क्रीन पर उन्हें एक कार्ड से जोड़ सकते हैं। कार्ड इसी डिवाइस पर रहते हैं और कभी भेजे नहीं जाते।';

  @override
  String get peopleEmpty => 'अभी कोई व्यक्ति कार्ड नहीं।';

  @override
  String get peopleOff =>
      'मेमोरी सेटिंग में रिश्ते बंद हैं, इसलिए व्यक्ति कार्ड छिपे हैं और कोई नाम सुझाया नहीं जाता।';

  @override
  String peopleMentionCount(int count) {
    return 'उल्लेख: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'पिछली बार: $date';
  }

  @override
  String get peopleDeleteTitle => 'यह कार्ड हटाएँ?';

  @override
  String get peopleDeleteBody =>
      'कार्ड और उसके लिंक हटा दिए जाएँगे। आपके नोट रहेंगे।';

  @override
  String get relatedRecordsTitle => 'संबंधित रिकॉर्ड';

  @override
  String onThisDayTitle(String date) {
    return 'एक साल पहले आज · $date';
  }

  @override
  String get onThisDaySource => 'स्रोत: उस दिन के आपके पुष्टि किए गए रिकॉर्ड।';

  @override
  String get onThisDayShowFeelings => 'उस दिन की मनोदशा दिखाएँ';

  @override
  String memoryAddedLine(String sentence) {
    return 'मेमोरी में जोड़ा गया: $sentence';
  }

  @override
  String get memoryAddedUndo => 'पूर्ववत करें';

  @override
  String memoryProposalLine(String sentence) {
    return 'क्या इसे मेमोरी में रखें? $sentence';
  }

  @override
  String get memoryProposalKeep => 'रखें';

  @override
  String get memoryProposalNo => 'नहीं';

  @override
  String get memoryFactPending =>
      'सुझाया गया, जब तक आप इसे न रखें मेमोरी में नहीं';

  @override
  String get memoryFactUnsupported =>
      'आँकड़े अब इसका समर्थन नहीं करते · उपयोग नहीं होता';

  @override
  String get memoryFactKept =>
      'आपके रिकॉर्ड से सीखा · मेमोरी में, आप इसे यहाँ मिटा सकते हैं';

  @override
  String get memoryChatKnowsNothing =>
      'मैंने अभी तक आपके बारे में कुछ नहीं सीखा है।';

  @override
  String get memoryChatKnows => 'मैं आपके बारे में यह जानता हूँ:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'इसे भूल जाऊँ? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '“$fact” को “$words” में बदलूँ?';
  }

  @override
  String get memoryChatChoose => 'कई चीज़ें मेल खाती हैं। आपका मतलब किससे है?';

  @override
  String get memoryChatDone => 'हो गया। बदलाव मेमोरी स्क्रीन पर दिखता है।';

  @override
  String get memoryChatNotFound =>
      'मेरी जानकारी में कुछ भी इन शब्दों से मेल नहीं खाता। कुछ नहीं बदला।';

  @override
  String get memoryChatFailed => 'सहेजा नहीं जा सका। कुछ नहीं बदला।';

  @override
  String get memoryChatUnchanged => 'ठीक है, कुछ नहीं बदला।';

  @override
  String get memoryChatForget => 'भूल जाएँ';

  @override
  String get memoryChatChange => 'बदलें';

  @override
  String get settingsMentorSaveButton => 'शैली चुनें';

  @override
  String get settingsMentorSectionLabel => 'मार्गदर्शक का व्यक्तित्व';

  @override
  String get settingsMentorIntroQuote =>
      'लहजा चुनें। नीचे हर शैली के उदाहरण दिए गए हैं।';

  @override
  String get settingsMentorPersonaCalmName => 'शांत कोच';

  @override
  String get settingsMentorPersonaToughName => 'सख्त कोच';

  @override
  String get settingsMentorPersonaStoicName => 'स्टोइक ज्ञानी';

  @override
  String get settingsMentorFooter =>
      'चुनने के लिए किसी शैली पर टैप करें। आप अपना चुनाव यहाँ बदल सकते हैं।';

  @override
  String get settingsProfileAppBarTitle => 'प्रोफ़ाइल';

  @override
  String get settingsProfileSectionPersonal => 'व्यक्तिगत जानकारी';

  @override
  String get settingsProfileFieldFullName => 'पूरा नाम';

  @override
  String get settingsProfileFieldEmail => 'ईमेल';

  @override
  String get settingsProfileFieldBirthDate => 'जन्म की तारीख';

  @override
  String get settingsProfileFieldGender => 'लिंग';

  @override
  String get settingsProfileFieldHeight => 'कद (cm)';

  @override
  String get settingsProfileFieldWeight => 'वज़न (kg)';

  @override
  String get settingsProfileGenderMale => 'पुरुष';

  @override
  String get settingsProfileGenderFemale => 'महिला';

  @override
  String get settingsProfileGenderOther => 'अन्य';

  @override
  String get settingsProfileFieldBloodType => 'रक्त समूह';

  @override
  String get settingsProfileFieldChronicDiseases =>
      'पुरानी स्वास्थ्य स्थितियाँ';

  @override
  String get settingsProfileFieldAllergies => 'एलर्जी';

  @override
  String get settingsProfileAllergiesHint => 'कॉमा से अलग करें';

  @override
  String get settingsProfileSectionGoals => 'लक्ष्य';

  @override
  String get settingsProfileGoalDailyCalories => 'रोज़ की कैलोरी';

  @override
  String get settingsProfileGoalDailyWater => 'रोज़ का पानी';

  @override
  String get settingsProfileGoalSleep => 'नींद का लक्ष्य';

  @override
  String get settingsProfileGoalWeeklyExercise => 'साप्ताहिक व्यायाम';

  @override
  String get settingsProfileGoalMonthlySavings => 'मासिक बचत';

  @override
  String get settingsProfileGoalYearlyReading => 'सालाना पढ़ना';

  @override
  String get settingsProfileUnitHours => 'घंटे';

  @override
  String get settingsProfileUnitDays => 'दिन';

  @override
  String get settingsProfileUnitBooks => 'किताबें';

  @override
  String get settingsProfileSectionPreferences => 'पसंद';

  @override
  String get settingsProfileFieldLanguage => 'भाषा';

  @override
  String get settingsProfileFieldTheme => 'थीम';

  @override
  String get settingsProfileUpdateButton => 'प्रोफ़ाइल अपडेट करें';

  @override
  String get settingsProfileUpdatedSnack => 'प्रोफ़ाइल अपडेट हुई';

  @override
  String get todayDomainFinance => 'वित्त';

  @override
  String get todayDomainEducation => 'शिक्षा';

  @override
  String get todayDomainLife => 'जीवन';

  @override
  String get todayDomainVehicle => 'वाहन';

  @override
  String get todayGreetingMorning => 'सुप्रभात';

  @override
  String get todayGreetingAfternoon => 'शुभ दोपहर';

  @override
  String get todayGreetingEvening => 'शुभ संध्या';

  @override
  String get todayGreetingNight => 'शुभ रात्रि';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 दिन';
  }

  @override
  String get todaySectionQuickAdd => 'तुरंत जोड़ें';

  @override
  String get todayQuickChipWeight => '+ वज़न';

  @override
  String get todayQuickChipMeal => '+ भोजन';

  @override
  String get todayQuickChipTransaction => '+ लेन-देन';

  @override
  String get todayQuickChipPomodoro => '+ Pomodoro';

  @override
  String get todayQuickChipMood => '+ मनोदशा';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => 'डायरी';

  @override
  String get todayJournalHint => 'आज आपके मन में क्या है?';

  @override
  String get todayJournalSave => 'सहेजें →';

  @override
  String get todayJournalDefaultTitle => 'डायरी';

  @override
  String get todayMonthJanuary => 'जनवरी';

  @override
  String get todayMonthFebruary => 'फ़रवरी';

  @override
  String get todayMonthMarch => 'मार्च';

  @override
  String get todayMonthApril => 'अप्रैल';

  @override
  String get todayMonthMay => 'मई';

  @override
  String get todayMonthJune => 'जून';

  @override
  String get todayMonthJuly => 'जुलाई';

  @override
  String get todayMonthAugust => 'अगस्त';

  @override
  String get todayMonthSeptember => 'सितंबर';

  @override
  String get todayMonthOctober => 'अक्टूबर';

  @override
  String get todayMonthNovember => 'नवंबर';

  @override
  String get todayMonthDecember => 'दिसंबर';

  @override
  String get todayWeekdayMonday => 'सोमवार';

  @override
  String get todayWeekdayTuesday => 'मंगलवार';

  @override
  String get todayWeekdayWednesday => 'बुधवार';

  @override
  String get todayWeekdayThursday => 'गुरुवार';

  @override
  String get todayWeekdayFriday => 'शुक्रवार';

  @override
  String get todayWeekdaySaturday => 'शनिवार';

  @override
  String get todayWeekdaySunday => 'रविवार';

  @override
  String get todayWeekdayShortMon => 'सोम';

  @override
  String get todayWeekdayShortTue => 'मंगल';

  @override
  String get todayWeekdayShortWed => 'बुध';

  @override
  String get todayWeekdayShortThu => 'गुरु';

  @override
  String get todayWeekdayShortFri => 'शुक्र';

  @override
  String get todayWeekdayShortSat => 'शनि';

  @override
  String get todayWeekdayShortSun => 'रवि';

  @override
  String get todayTabToday => 'आज';

  @override
  String get todayTabAreas => 'खोजें';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 क्षेत्र';
  }

  @override
  String get discoverAskInChat => 'चैट में पूछें';

  @override
  String get discoverNotMedical => 'यह चिकित्सीय सलाह नहीं है।';

  @override
  String get discoverNotInvestment => 'यह निवेश सलाह नहीं है।';

  @override
  String get discoverLensesTitle => 'खोज के नज़रिए';

  @override
  String get discoverLensEducationWorkTitle => 'शिक्षा और कार्य';

  @override
  String get discoverLensLifeQuestion => 'लक्ष्य, दिनचर्या, महत्वपूर्ण तारीखें';

  @override
  String get discoverLensFinanceQuestion =>
      'अगले 30 दिनों में आपका पैसा कहाँ जा रहा है?';

  @override
  String get discoverLensHealthQuestion =>
      'केवल वे स्वास्थ्य संकेत जो आप चालू करते हैं';

  @override
  String get discoverLensEducationWorkQuestion =>
      'आपकी एकाग्रता और सीखने की योजना';

  @override
  String get discoverLensAssetsQuestion => 'वारंटी, पॉलिसी और रखरखाव';

  @override
  String get todayTabInsights => 'विश्लेषण';

  @override
  String get todayTabMe => 'मैं';

  @override
  String get todayHowComputedHeader => 'गणना कैसे होती है';

  @override
  String get todaySleepTitle => 'नींद';

  @override
  String get todaySleepManualEntryHeader => 'नींद हाथ से दर्ज करें';

  @override
  String get todaySleepBedtime => 'सोने के लिए लेटने का समय';

  @override
  String get todaySleepWaketime => 'जागने का समय';

  @override
  String get todaySleepSol => 'नींद आने का समय (SOL)';

  @override
  String get todaySleepWaso => 'रात में जागना (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count मिनट';
  }

  @override
  String get todaySleepSave => 'नींद का डेटा सहेजें';

  @override
  String get todaySaved => 'सहेजा गया';

  @override
  String get todaySectionLast7Days => 'पिछले 7 दिन';

  @override
  String get todayStressTitle => 'तनाव';

  @override
  String get todayStressFactorBreakdownHeader => 'कारकों का विवरण';

  @override
  String get todayStressManualInputsHeader => 'हाथ से दर्ज जानकारी (वैकल्पिक)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => 'आराम के समय हृदय गति (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'तनाव का स्कोर सहेजें';

  @override
  String get todayStressFactorDefaultSuffix => ' (डिफ़ॉल्ट)';

  @override
  String get todayDietTitle => 'पोषण';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal बाकी';
  }

  @override
  String get todayDietCustomFoodHeader => 'मनमुताबिक भोजन जोड़ें';

  @override
  String get todayDietFoodNameHint => 'खाने का नाम';

  @override
  String get todayAddButton => 'जोड़ें';

  @override
  String get todayHydrationGoalTitle => 'रोज़ के पानी का लक्ष्य';

  @override
  String get todayHydrationTitle => 'पानी का सेवन';

  @override
  String get todaySectionQuickAddShort => 'तुरंत जोड़ें';

  @override
  String get todayHydrationCustomMlHint => 'मनचाही ml मात्रा';

  @override
  String get todayHydrationTodaysLogHeader => 'आज के रिकॉर्ड';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'अभी कोई रिकॉर्ड नहीं है।';

  @override
  String get todayMedsTitle => 'दवाएँ और पूरक आहार';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total ली गईं';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count बाकी';
  }

  @override
  String get todayMedsGroupMeds => 'दवाएँ';

  @override
  String get todayMedsGroupSupplements => 'पूरक आहार';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'आज छूटी हुई ($count)';
  }

  @override
  String get todayMedsTaken => 'ली गई';

  @override
  String get todayMedsTapToTake => 'लेने के लिए टैप करें';

  @override
  String get todayMoodTitle => 'मनोदशा की ट्रैकिंग';

  @override
  String get todayMoodEnergyLevel => 'ऊर्जा का स्तर';

  @override
  String get todayMoodAnxietyLevel => 'बेचैनी का स्तर';

  @override
  String get todayMoodEmotionsHeader => 'भावनाएँ';

  @override
  String get todayMoodStressTriggersHeader => 'तनाव बढ़ाने वाले कारण';

  @override
  String get todayMoodGratitudeHeader => 'आज आप किन बातों के लिए आभारी हैं?';

  @override
  String get todayMoodGratitudeHint => 'कृतज्ञता का आपका नोट...';

  @override
  String get todayMoodJournalNoteHeader => 'डायरी का नोट';

  @override
  String get todayMoodJournalNoteHint => 'आपका दिन कैसा था...';

  @override
  String get todayMoodSelectorHeader => 'आज आप कैसा महसूस कर रहे हैं?';

  @override
  String get todayMoodLabelVeryBad => 'बहुत बुरा';

  @override
  String get todayMoodLabelBad => 'बुरा';

  @override
  String get todayMoodLabelNormal => 'सामान्य';

  @override
  String get todayMoodLabelGood => 'अच्छा';

  @override
  String get todayMoodLabelVeryGood => 'बहुत अच्छा';

  @override
  String get todayMoodSavedSnack => 'आपकी मनोदशा सहेज दी गई है';

  @override
  String get todaySaveButton => 'सहेजें';

  @override
  String get todayCardioTitle => 'कार्डियो';

  @override
  String get todayCardioCustomMinutesHint => 'मनचाहे मिनट';

  @override
  String get todaySaveButtonAlt => 'सहेजें';

  @override
  String get todayWorkoutTitle => 'व्यायाम';

  @override
  String get todayWorkoutRestDay => 'आराम का दिन — कोई व्यायाम नहीं।';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total सेट पूरे हुए',
      one: '$total सेट पूरा हुआ',
    );
    return '$done/$_temp0';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'सेट $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 बार';
  }

  @override
  String get todayStretchTitle => 'स्ट्रेचिंग और गतिशीलता';

  @override
  String get todayLifestyleTitle => 'जीवनशैली की डायरी';

  @override
  String get todayLifestyleCaffeine => 'कैफ़ीन';

  @override
  String get todayLifestyleCaffeineSub => 'आज के कप';

  @override
  String get todayLifestyleAlcohol => 'शराब';

  @override
  String get todayLifestyleAlcoholSub => 'आज की इकाइयाँ';

  @override
  String get todayLifestyleScreenTime => 'स्क्रीन पर बिताया समय';

  @override
  String get todayLifestyleOutdoorTime => 'बाहर बिताया समय';

  @override
  String get todayLifestyleSocial => 'लोगों से मेलजोल';

  @override
  String get todayLifestyleSocialSub => 'सार्थक संबंध';

  @override
  String get todayLifestyleStressLevel => 'तनाव का स्तर';

  @override
  String get todayLifestyleStressCalm => 'शांत';

  @override
  String get todayLifestyleStressMax => 'अधिकतम';

  @override
  String get todayLifestyleNotes => 'नोट';

  @override
  String get todayLifestyleNotesHint => 'आज की कोई खास बात...';

  @override
  String get todayLifestyleSave => 'डायरी सहेजें';

  @override
  String get todayLifestyleSavedSnack => 'जीवनशैली की डायरी सहेजी गई';

  @override
  String authResetLinkSent(Object email) {
    return 'अगर कोई खाता $email का इस्तेमाल करता है, तो रीसेट लिंक आ रहा है।';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'मान ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'शिक्षा · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · सीमा पार हुई';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other:
          '$habitCount आदतें सक्रिय · $streak दिनों से लगातार प्रविष्टियों का सिलसिला',
      one:
          '$habitCount आदत सक्रिय · $streak दिनों से लगातार प्रविष्टियों का सिलसिला',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'आज $completed/$total पूरी हुईं';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 सप्ताह बाकी';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'प्राथमिकता $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'क्या आप वाकई “$title” लक्ष्य मिटाना चाहते हैं?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · चक्र $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'चक्र $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '“आपकी मौजूदा रफ़्तार — यानी तिमाही DCA, 38% बचत — से आप $age की उम्र में स्वतंत्र हो जाएँगे।”';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0 वर्ष में · 4% सुरक्षित निकासी दर';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title कार्यक्रम शुरू हुआ';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'जीवन · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अनुच्छेद अभी भी नहीं बदले हैं',
      one: '$count अनुच्छेद अभी भी नहीं बदला है',
    );
    return '“आपने इसे दिसंबर 2025 में लिखा और पिछले 4 महीनों में 3 बार पढ़ा। $_temp0।”';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'आज की प्रविष्टियाँ ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • $_temp0 रिकॉर्ड';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 रिकॉर्ड';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'मान: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मदें',
      one: '$count मद',
    );
    return '$_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 दिन';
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
      other: '$total दिन पूरे किए',
      one: '$total दिन पूरा किया',
    );
    return 'आपकी “$programName” यात्रा पूरी हुई। आपने $completed/$_temp0 ($consistency% निरंतरता)$missedSuffix।';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays दिन छूटे',
      one: '$missedDays दिन छूटा',
    );
    return ' · $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'सप्ताह $week पूरा हो गया और आपने लगभग हर दिन पूरा किया ($days/7)। आप “$program” की लय में ढल रहे हैं — याद रखें कि यह पहले कितना मुश्किल लगता था। पिछले सप्ताह यह दूर लग सकता था; अब यह आदत बन रहा है। यह रफ़्तार बहुत अच्छी है।';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'सप्ताह $week में आपने $days/7 दिन कदम बढ़ाया। शरीर और मन ढल रहे हैं — आप आधे से आगे हैं और यह रफ़्तार बनाए रखी जा सकती है। जिन दिनों आप नहीं चूके, उनमें क्या समान था? अगले सप्ताह वैसा ही माहौल बनाए रखने की कोशिश करें।';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return 'सप्ताह $week में $days/7। यह कम नहीं है — शून्य से बेहतर है। छूटे दिनों के लिए खुद को दोष न दें; वजह आलस नहीं, संकेत की कमी या बहुत ज़्यादा कठिनाई है। एक कदम छोटा करें: जैसे 10 की जगह 3 मिनट आज़माएँ। अगले सप्ताह शुरू करें।';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'सप्ताह $week पूरा हुआ। अभी यह आदत नहीं बन पाई और कोई बात नहीं। शुरुआत में ज़्यादातर लोग गिरते हैं, उठते हैं और फिर कोशिश करते हैं। कार्यक्रम आपको बाँधकर नहीं रखता — जब चाहें दिन 1 से शुरू कर सकते हैं। इस सप्ताह क्या कमी थी? उसे ठीक करें और कार्यक्रम पर लौटें।';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'हर दिन $time पर';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · पिछले 30 दिनों में $_temp0 बार';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनचर्याएँ पूरी हुईं',
      one: '$count दिनचर्या पूरी हुई',
    );
    return '✓ स्वास्थ्य डेटा से $_temp0।';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ आज के लिए “$name” पूरी हुई';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total दिनचर्याएँ सहेजी गईं',
      one: '$total दिनचर्या सहेजी गई',
    );
    return '$_temp0';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · टेम्पलेट से या शुरुआत से';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown दिखाई गईं';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '“$name” मिटा दी जाएगी। इस कार्रवाई को वापस नहीं किया जा सकता।';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'अनुस्मारक $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ “$name” अपडेट हुई';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ दिनचर्या “$name” बनाई गई';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'समाप्ति: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'लक्ष्य: $target · आज आपने क्या किया?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 विशेषज्ञ डिज़ाइन · चुनें → अपने अनुसार बदलें → इस्तेमाल करें';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 टेम्पलेट';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 चरण';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · टेम्पलेट';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मदें',
      one: '$count मद',
    );
    return '$_temp0';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '“$title” को मनमुताबिक बदलना जल्द उपलब्ध होगा';
  }

  @override
  String templatesNoResults(Object query) {
    return '“$query” के लिए कोई नतीजा नहीं मिला';
  }

  @override
  String get authErrorEmailPasswordRequired => '“ईमेल और पासवर्ड ज़रूरी हैं।”';

  @override
  String get authErrorPasswordPolicy =>
      '“पासवर्ड सुरक्षा की शर्तों को पूरा नहीं करता।”';

  @override
  String get authConfirmEmailNotice =>
      '“अपना ईमेल देखें — खाते की पुष्टि करें।”';

  @override
  String get authErrorCredentialsMismatch =>
      '“ईमेल या पासवर्ड मेल नहीं खाता। फिर कोशिश करें?”';

  @override
  String get authForgotPasswordTitle => 'पासवर्ड रीसेट करें';

  @override
  String get authForgotPasswordBody =>
      'आपके ईमेल पते पर रीसेट लिंक भेजा जाएगा।';

  @override
  String get authEmailHint => 'ईमेल';

  @override
  String get authCancel => 'रद्द करें';

  @override
  String get authSend => 'भेजें';

  @override
  String get authErrorValidEmailRequired => '“मान्य ईमेल ज़रूरी है।”';

  @override
  String get authWelcomeTitle => 'LifeOS में\nआपका स्वागत है।';

  @override
  String get authWelcomeSubtitle => '“आपका डेटा आपका है।”';

  @override
  String get authEmailLabel => 'ईमेल';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authForgotPasswordLink => 'पासवर्ड भूल गया/गई';

  @override
  String get authPasswordMinHint => 'कम से कम 8 अक्षर';

  @override
  String get authPasswordRuleMinLength => 'कम से कम 8 अक्षर';

  @override
  String get authPasswordRuleUppercase => 'कम से कम 1 बड़ा अक्षर (अपरकेस)';

  @override
  String get authPasswordRuleLowercase => 'कम से कम 1 छोटा अक्षर (लोअरकेस)';

  @override
  String get authPasswordRuleDigit => 'कम से कम 1 अंक';

  @override
  String get authPasswordRuleSpecial => 'कम से कम 1 विशेष चिह्न (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'इस ईमेल से पहले से कोई खाता हो सकता है। साइन इन करने या पासवर्ड रीसेट करने की कोशिश करें।';

  @override
  String get authErrorLabel => 'त्रुटि';

  @override
  String get authCreateAccount => 'खाता बनाएँ';

  @override
  String get authSignIn => 'साइन इन करें';

  @override
  String get authLegalPrefix => 'जारी रखने पर आप स्वीकार करते हैं: ';

  @override
  String get authTermsOfUse => 'उपयोग की शर्तें';

  @override
  String get authLegalAnd => ' और ';

  @override
  String get authPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get authLegalSuffix => '।';

  @override
  String get authSignInTab => 'साइन इन करें';

  @override
  String get authSignUpTab => 'साइन अप';

  @override
  String get routinesDeleteConfirmTitle => 'दिनचर्या मिटाएँ?';

  @override
  String get routinesDeleteCancel => 'रद्द करें';

  @override
  String get routinesDeleteConfirmButton => 'मिटाएँ';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ “$name” आज पूरी हुई';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '“$name” मिटा दी गई';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ “$name” पूरी हुई';
  }

  @override
  String get routineReminderChannelName => 'दिनचर्या के अनुस्मारक';

  @override
  String get routineReminderChannelDesc =>
      'आपकी दिनचर्याओं के लिए रोज़ के अनुस्मारक';

  @override
  String get routineReminderTitle => 'दिनचर्या का समय';

  @override
  String get routineReminderBodyCalm =>
      'एक हल्की याद: आपकी दिनचर्या इंतज़ार कर रही है — जब भी आप तैयार हों।';

  @override
  String get routineReminderBodyTough =>
      'कोई बहाना नहीं। आज की दिनचर्या अभी पूरी करें।';

  @override
  String get routineReminderBodyStoic =>
      'आपके नियंत्रण में क्या है: यह दिनचर्या। इस पर ध्यान दें।';

  @override
  String get routineReminderActionDone => 'पूरा';

  @override
  String get logEditTopBarLabel => 'रिकॉर्ड · बदलें';

  @override
  String get logEditTitle => 'रोज़ की प्रविष्टि';

  @override
  String get logEditSearchHint => 'श्रेणी खोजें';

  @override
  String get logEditNoValueYet => 'अभी कोई मान नहीं है';

  @override
  String get logEditNoRecordsYet => 'अभी कोई रिकॉर्ड नहीं है';

  @override
  String get logEditSaveButton => 'सहेजें';

  @override
  String get logEditCancelButton => 'रद्द करें';

  @override
  String get logEditTextLabel => 'पाठ';

  @override
  String get lifeMilestoneCancelButton => 'रद्द करें';

  @override
  String get lifeMilestoneAddButton => 'जोड़ें';

  @override
  String get healthBodyLastMeasurementMeta => 'पिछला माप · आज सुबह 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => 'आखिरी अपडेट · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'मान';

  @override
  String get healthBloodworkSaveButton => 'सहेजें';

  @override
  String get financeBudgetMonthHeader => 'इस महीने · अप्रैल';

  @override
  String get financeSubsRoleTagFinance => 'वित्त';

  @override
  String get financeSubsSectionActive => 'सक्रिय · 5';

  @override
  String get financeSubsSectionUnused => 'इस्तेमाल नहीं हुई · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'जीवन का सेटअप';

  @override
  String get onboardingFlowSkip => 'छोड़ें';

  @override
  String get onboardingFlowNext => 'आगे';

  @override
  String get onboardingFlowBuilding => 'तैयार हो रहा है...';

  @override
  String get onboardingFlowLifeIdentityTitle =>
      'आप कैसा व्यक्ति बनना चाहते हैं?';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'उस व्यक्ति का वर्णन करें जो आप बनने की कोशिश कर रहे हैं।';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'जैसे एक अनुशासित, आर्थिक रूप से स्वतंत्र रचनाकार, जो अपनी शर्तों पर जीता है।';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'पहचान के टैग';

  @override
  String get onboardingFlowLifeDomainTitle => 'जीवन की प्राथमिकताएँ';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'अपने जीवन में हर क्षेत्र का महत्व आँकें (1–5)।';

  @override
  String get onboardingFlowLifeDomainHealth => 'स्वास्थ्य';

  @override
  String get onboardingFlowLifeDomainFinance => 'वित्त';

  @override
  String get onboardingFlowLifeDomainEducation => 'शिक्षा';

  @override
  String get onboardingFlowLifeDomainRelationships => 'रिश्ते';

  @override
  String get onboardingFlowLifeDomainMindset => 'सोचने का नज़रिया';

  @override
  String get onboardingFlowLifeDomainFreedom => 'स्वतंत्रता';

  @override
  String get onboardingFlowLifeVisionTitle => 'लंबी अवधि की दूरदृष्टि';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'अलग-अलग समयावधियों के लक्ष्य जोड़ें।';

  @override
  String get onboardingFlowLifeAddGoal => 'लक्ष्य जोड़ें';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'समयावधि';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'शीर्षक';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'मापने योग्य लक्ष्य';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'जैसे \$100k की शुद्ध संपत्ति';

  @override
  String get onboardingFlowCancel => 'रद्द करें';

  @override
  String get onboardingFlowAdd => 'जोड़ें';

  @override
  String get onboardingFlowLifeDirectionTitle => 'रणनीतिक दिशा';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'इस वर्ष आपके फैसलों को क्या दिशा दे रहा है?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'इस वर्ष का मुख्य ध्यान';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'जैसे अपने स्टार्टअप से आर्थिक स्वतंत्रता बनाना';

  @override
  String get onboardingFlowLifeChangeLabel => 'क्या बदलना ज़रूरी है';

  @override
  String get onboardingFlowLifeChangeHint =>
      'जैसे गहन काम के सत्र टालना बंद करना';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'तालमेल का नियम';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'किस स्थिति में दिन को आपके लक्ष्यों के अनुकूल माना जाए?';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'कम से कम 1 अत्यंत महत्वपूर्ण काम पूरा करें';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      '3+ उत्पादक घंटे दर्ज करें';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine =>
      'अपनी रोज़ की दिनचर्या का पालन करें';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'मनमुताबिक नियम';

  @override
  String get onboardingFlowLifeFinishButton => 'जीवन का सेटअप पूरा करें';

  @override
  String get onboardingFlowEducationAppBarTitle => 'शिक्षा का सेटअप';

  @override
  String get onboardingFlowEducationFocusTitle => 'मौजूदा ध्यान';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'इस समय आपकी पढ़ाई या करियर का मुख्य लक्ष्य क्या है?';

  @override
  String get onboardingFlowEducationFocusUniversity => 'विश्वविद्यालय';

  @override
  String get onboardingFlowEducationFocusExam => 'परीक्षा';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'करियर बदलना';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'कौशल बढ़ाना';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'रुचि के टैग';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'साप्ताहिक लक्ष्य';

  @override
  String get onboardingFlowEducationItemsTitle => 'पढ़ाई के विषय';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'वे पाठ्यक्रम, किताबें या परियोजनाएँ जोड़ें जिन पर आप अभी काम कर रहे हैं।';

  @override
  String get onboardingFlowEducationAddItem => 'विषय जोड़ें';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'जैसे Calculus 101, Python Bootcamp';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'सप्ताह में उपलब्ध समय';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'आप किन दिनों पढ़ाई के लिए उपलब्ध हैं?';

  @override
  String get onboardingFlowDayMonday => 'सोमवार';

  @override
  String get onboardingFlowDayTuesday => 'मंगलवार';

  @override
  String get onboardingFlowDayWednesday => 'बुधवार';

  @override
  String get onboardingFlowDayThursday => 'गुरुवार';

  @override
  String get onboardingFlowDayFriday => 'शुक्रवार';

  @override
  String get onboardingFlowDaySaturday => 'शनिवार';

  @override
  String get onboardingFlowDaySunday => 'रविवार';

  @override
  String get onboardingFlowEducationScheduleTitle => 'समय-सारणी बनाने का साधन';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'हमने आपके साप्ताहिक मिनट बराबर बाँट दिए हैं। ज़रूरत हो तो बदलें।';

  @override
  String get onboardingFlowEducationScheduleEmpty =>
      'अभी समय-सारणी नहीं बनी है।';

  @override
  String get onboardingFlowEducationReviewTitle => 'समीक्षा करें और बनाएँ';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'आपका सीखने का परिवेश तैयार है।';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'ध्यान';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'सक्रिय विषय';

  @override
  String get onboardingFlowEducationFinishButton => 'सेटअप पूरा करें';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'मौजूदा मान (\$)';

  @override
  String get templatesLibraryTitle => 'टेम्पलेट लाइब्रेरी';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'टेम्पलेट · $domain';
  }

  @override
  String get templatesScratchRoutine => 'शुरुआत से दिनचर्या';

  @override
  String get templatesReadyHeading => 'तैयार टेम्पलेट';

  @override
  String get templatesRecommendCta =>
      'कहाँ से शुरू करें, तय नहीं कर पा रहे? मुझे वैज्ञानिक आधार वाला शुरुआती विकल्प सुझाने दें।';

  @override
  String get templatesSearchHint => 'टेम्पलेट खोजें...';

  @override
  String get templatesDomainAll => 'सभी';

  @override
  String get templatesNoMatch => 'कोई मेल खाता टेम्पलेट नहीं है';

  @override
  String get templatesNotFoundTitle => 'टेम्पलेट नहीं मिला';

  @override
  String get templatesNotFoundHeading => 'यह टेम्पलेट मौजूद नहीं है';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => 'विवरण';

  @override
  String get templatesSectionWhy => 'यही क्यों?';

  @override
  String get templatesSectionContents => 'सामग्री';

  @override
  String get templatesSectionEvidence => 'वैज्ञानिक आधार';

  @override
  String get templatesUseCta => 'यह टेम्पलेट इस्तेमाल करें';

  @override
  String get templatesCustomizeFirst => 'पहले अपने अनुसार बदलें';

  @override
  String get templatesStartStepByStep => 'कदम-दर-कदम शुरू करें';

  @override
  String templatesAddedToList(Object title) {
    return '✓ “$title” आपकी दिनचर्या सूची में जोड़ा गया';
  }

  @override
  String get templatesPlayerTitle => 'कदम-दर-कदम';

  @override
  String get templatesNoSteps => 'इस टेम्पलेट में कोई चरण नहीं है';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'चरण $number';
  }

  @override
  String get templatesBack => 'पीछे';

  @override
  String get templatesFinishAddRoutine => 'पूरा करें और दिनचर्या में जोड़ें';

  @override
  String get templatesNextStep => 'अगला चरण';

  @override
  String get templatesUniversalTitle => 'लाइब्रेरी';

  @override
  String get templatesUniversalSearchHint => 'टेम्पलेट, पैनल, प्रोटोकॉल खोजें…';

  @override
  String get templatesUniversalEmptyCategory =>
      'इस श्रेणी में कोई सामग्री नहीं है';

  @override
  String get categoriesTitle => 'श्रेणियाँ';

  @override
  String get categoriesArchive => 'संग्रह';

  @override
  String get categoriesEmptyTitle => 'अभी कोई श्रेणी नहीं है';

  @override
  String get categoriesEmptyMessage =>
      'शुरू करने के लिए अपनी पहली श्रेणी जोड़ें।';

  @override
  String get categoriesSearchHint => 'श्रेणियाँ खोजें';

  @override
  String get categoriesNoMatchTitle => 'कोई मेल नहीं';

  @override
  String get categoriesNoMatchMessage => 'किसी और तरह खोजें।';

  @override
  String get categoriesInactive => 'निष्क्रिय';

  @override
  String get categoriesBuiltIn => 'पहले से शामिल';

  @override
  String get categoriesUnarchived => 'श्रेणी संग्रह से बहाल हुई';

  @override
  String get categoriesArchived => 'श्रेणी संग्रहीत हुई';

  @override
  String get categoriesActionFailed => 'कार्रवाई विफल रही';

  @override
  String get categoriesLoadFailedTitle => 'श्रेणियाँ लोड नहीं हो सकीं';

  @override
  String get categoriesTryAgain => 'कृपया फिर कोशिश करें।';

  @override
  String get categoriesNewCategory => 'नई श्रेणी';

  @override
  String get categoriesFieldTitle => 'शीर्षक';

  @override
  String get categoriesFieldType => 'प्रकार';

  @override
  String get categoriesTypeBoolean => 'हाँ/नहीं (हुआ / नहीं हुआ)';

  @override
  String get categoriesTypeNumeric => 'संख्या (kg, min, ₺, गिनती)';

  @override
  String get categoriesTypeText => 'पाठ';

  @override
  String get categoriesTypeScale => 'मापनी (1-10, 0-5)';

  @override
  String get categoriesFieldUnit => 'इकाई';

  @override
  String get categoriesFieldMin => 'न्यूनतम';

  @override
  String get categoriesFieldMax => 'अधिकतम';

  @override
  String get categoriesFieldColor => 'रंग';

  @override
  String get categoriesFieldIcon => 'आइकन';

  @override
  String get categoriesCancel => 'रद्द करें';

  @override
  String get categoriesCreate => 'बनाएँ';

  @override
  String get categoriesNameRequired => 'नाम ज़रूरी है';

  @override
  String get categoriesNameTaken => 'नाम पहले से इस्तेमाल हो रहा है';

  @override
  String get categoriesCreated => 'श्रेणी बनाई गई';

  @override
  String get categoriesCreateFailed => 'श्रेणी नहीं बनाई जा सकी';

  @override
  String get categoriesTypeShortBoolean => 'हाँ/नहीं';

  @override
  String get categoriesTypeShortScale => 'मापनी';

  @override
  String get categoriesTypeShortNumeric => 'संख्या';

  @override
  String get categoriesDetailFallback => 'श्रेणी';

  @override
  String get categoriesNotFound => 'श्रेणी नहीं मिली';

  @override
  String categoriesDetailHeader(Object title) {
    return 'श्रेणी · $title';
  }

  @override
  String get categoriesSectionDetails => 'विवरण';

  @override
  String get categoriesActive => 'सक्रिय';

  @override
  String get categoriesSave => 'सहेजें';

  @override
  String get categoriesSectionLogs => 'रिकॉर्ड प्रविष्टियाँ';

  @override
  String get categoriesNoEntries => 'अभी कोई प्रविष्टि नहीं है।';

  @override
  String get categoriesSectionPlans => 'योजनाएँ';

  @override
  String get categoriesAddPlan => 'योजना जोड़ें';

  @override
  String get categoriesNoPlans => 'अभी कोई योजना नहीं है।';

  @override
  String get categoriesYes => 'हाँ';

  @override
  String get categoriesNo => 'नहीं';

  @override
  String categoriesSourceLabel(Object source) {
    return 'स्रोत: $source';
  }

  @override
  String get categoriesFilterAll => 'सभी';

  @override
  String get categoriesCadenceDaily => 'दैनिक';

  @override
  String get categoriesCadenceWeekly => 'साप्ताहिक';

  @override
  String get categoriesCadenceMonthly => 'मासिक';

  @override
  String get categoriesCadenceYearly => 'सालाना';

  @override
  String get categoriesFilterWithNotes => 'नोट के साथ';

  @override
  String get categoriesFilterRecent => 'हाल की';

  @override
  String get categoriesFilter7d => '7 दिन';

  @override
  String get categoriesFilter30d => '30 दिन';

  @override
  String get categoriesFilter90d => '90 दिन';

  @override
  String get categoriesSummaryCount => 'प्रविष्टियाँ';

  @override
  String get categoriesSummaryTotal => 'कुल';

  @override
  String get categoriesSummaryAvg => 'औसत';

  @override
  String get categoriesNewEntry => 'नई प्रविष्टि';

  @override
  String get categoriesEditEntry => 'प्रविष्टि बदलें';

  @override
  String get categoriesPickDate => 'तारीख चुनें';

  @override
  String get categoriesCompleted => 'पूरा हुआ';

  @override
  String get categoriesFieldNote => 'नोट';

  @override
  String get categoriesFieldSource => 'स्रोत';

  @override
  String get categoriesDeleteConfirmTitle => 'श्रेणी मिटाएँ?';

  @override
  String get categoriesDeleteConfirmBody =>
      'इस श्रेणी की सभी प्रविष्टियाँ मिटा दी जाएँगी।';

  @override
  String get categoriesDelete => 'मिटाएँ';

  @override
  String get categoriesNewPlan => 'नई योजना';

  @override
  String get categoriesEditPlan => 'योजना बदलें';

  @override
  String get categoriesFieldCadence => 'आवृत्ति';

  @override
  String get categoriesFieldDetailOptional => 'विवरण (वैकल्पिक)';

  @override
  String get categoriesDeletePlanTitle => 'योजना मिटाएँ?';

  @override
  String get categoriesDeletePlanBody => 'यह योजना हमेशा के लिए मिटा दी जाएगी।';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'चरण $step, कुल $total';
  }

  @override
  String get onboardingBack => 'पीछे';

  @override
  String get onboardingContinue => 'जारी रखें';

  @override
  String get onboardingInitialize => 'LifeOS शुरू करें';

  @override
  String get onboardingOptionalSuffix => '(वैकल्पिक)';

  @override
  String get onboardingStepActorTitle => 'मुख्य किरदार';

  @override
  String get onboardingStepActorSubtitle =>
      'आपके शारीरिक माप LifeOS की हर गणना का आधार हैं।';

  @override
  String get onboardingGenderLabel => 'लिंग';

  @override
  String get onboardingGenderMale => 'पुरुष';

  @override
  String get onboardingGenderFemale => 'महिला';

  @override
  String get onboardingAgeLabel => 'उम्र';

  @override
  String get onboardingUnitYears => 'वर्ष';

  @override
  String get onboardingHeightLabel => 'कद';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => 'वज़न';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => 'इंजन';

  @override
  String get onboardingStepEngineSubtitle =>
      'मौजूदा स्वास्थ्य स्थितियाँ, दवाएँ और पूरक आहार — AI की सलाह को सुरक्षित और आपके अनुकूल रखने के लिए इस्तेमाल होते हैं।';

  @override
  String get onboardingConditionsLabel => 'स्वास्थ्य स्थितियाँ';

  @override
  String get onboardingConditionsHint => 'जैसे दमा, उच्च रक्तचाप';

  @override
  String get onboardingMedicationsLabel => 'अभी ली जा रही दवाएँ';

  @override
  String get onboardingMedicationNamePlaceholder => 'दवा का नाम';

  @override
  String get onboardingMedicationDosePlaceholder => 'खुराक (जैसे 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'आवृत्ति (जैसे 1×/दिन)';

  @override
  String get onboardingSupplementsLabel => 'पूरक आहार';

  @override
  String get onboardingSupplementNamePlaceholder => 'पूरक आहार का नाम';

  @override
  String get onboardingSupplementFreqPlaceholder => 'आवृत्ति (जैसे रोज़)';

  @override
  String get onboardingAllergiesLabel => 'एलर्जी';

  @override
  String get onboardingAllergiesHint => 'जैसे मूँगफली, penicillin';

  @override
  String get onboardingStepMotionTitle => 'गतिविधि';

  @override
  String get onboardingStepMotionSubtitle =>
      'अपनी गतिविधि का शुरुआती स्तर और वे दिन तय करें जिनमें आप नियमित व्यायाम करते हैं।';

  @override
  String get onboardingActivityLevelLabel => 'गतिविधि का स्तर';

  @override
  String get onboardingActivitySedentary => 'बहुत कम सक्रिय';

  @override
  String get onboardingActivitySedentaryDesc =>
      'डेस्क का काम, ज़्यादातर बैठना।';

  @override
  String get onboardingActivityLight => 'थोड़ा सक्रिय';

  @override
  String get onboardingActivityLightDesc => 'प्रति सप्ताह 1–3 हल्के सत्र।';

  @override
  String get onboardingActivityModerate => 'मध्यम सक्रिय';

  @override
  String get onboardingActivityModerateDesc => 'प्रति सप्ताह 3–5 मध्यम सत्र।';

  @override
  String get onboardingActivityVery => 'बहुत सक्रिय';

  @override
  String get onboardingActivityVeryDesc => 'प्रति सप्ताह 6+ तीव्र सत्र।';

  @override
  String get onboardingActivitySuper => 'अत्यधिक सक्रिय';

  @override
  String get onboardingActivitySuperDesc => 'खिलाड़ी / शारीरिक मेहनत वाला काम।';

  @override
  String get onboardingWorkoutDaysLabel => 'व्यायाम के दिन';

  @override
  String get onboardingDayMon => 'सो';

  @override
  String get onboardingDayTue => 'मं';

  @override
  String get onboardingDayWed => 'बु';

  @override
  String get onboardingDayThu => 'गु';

  @override
  String get onboardingDayFri => 'शु';

  @override
  String get onboardingDaySat => 'श';

  @override
  String get onboardingDaySun => 'र';

  @override
  String get onboardingStepRechargeTitle => 'नई ऊर्जा';

  @override
  String get onboardingStepRechargeSubtitle =>
      'अच्छी नींद बाकी सभी मापों की नींव है।';

  @override
  String get onboardingSleepTargetLabel => 'नींद की लक्षित अवधि';

  @override
  String get onboardingUnitHours => 'घंटे';

  @override
  String get onboardingScheduleLabel => 'समय-सारणी';

  @override
  String get onboardingBedtimeLabel => 'सोने के लिए लेटने का समय';

  @override
  String get onboardingWakeUpLabel => 'जागना';

  @override
  String get onboardingStepNorthStarTitle => 'ध्रुव तारा';

  @override
  String get onboardingStepNorthStarSubtitle =>
      'अपनी दिशा चुनें। बाकी गणना हम करेंगे।';

  @override
  String get onboardingGoalLose => 'घटाएँ';

  @override
  String get onboardingGoalLoseDesc =>
      'बिना चर्बी वाले शारीरिक ऊतक को बनाए रखते हुए लगातार कैलोरी की कमी।';

  @override
  String get onboardingGoalMaintain => 'बनाए रखना';

  @override
  String get onboardingGoalMaintainDesc =>
      'स्थिर वज़न, प्रदर्शन और रिकवरी पर ध्यान।';

  @override
  String get onboardingGoalGain => 'बढ़ाएँ';

  @override
  String get onboardingGoalGainDesc =>
      'मांसपेशियों की वृद्धि के लिए अतिरिक्त कैलोरी।';

  @override
  String get onboardingDailyFuelLabel => 'आपकी रोज़ की ऊर्जा';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'प्रोटीन';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => 'नया पासवर्ड तय करें';

  @override
  String get resetPasswordBody => 'अपने खाते के लिए नया पासवर्ड दर्ज करें।';

  @override
  String get resetPasswordSubmit => 'पासवर्ड अपडेट करें';

  @override
  String get resetPasswordSuccess => 'आपका पासवर्ड अपडेट हो गया है।';

  @override
  String get resetPasswordFailed =>
      'पासवर्ड अपडेट नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get authErrorOffline =>
      'आप ऑफ़लाइन हैं। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get authErrorRateLimited =>
      'कम समय में बहुत ज़्यादा कोशिशें हुईं। खातों की सुरक्षा के लिए हम नई कोशिशें कुछ मिनट रोकते हैं। पता और पासवर्ड जाँचें, फिर दोबारा कोशिश करें; मांगा गया ईमेल आने में एक घंटे तक लग सकता है।';

  @override
  String get authErrorRateLimitedMail =>
      'कम समय में बहुत ज़्यादा ईमेल मांगे गए। खातों की सुरक्षा के लिए हम नए अनुरोध कुछ देर रोकते हैं। इनबॉक्स और स्पैम फ़ोल्डर देखें; नया ईमेल आप थोड़ी देर बाद, ज़्यादा से ज़्यादा एक घंटे में मांग सकते हैं।';

  @override
  String get authErrorEmailUnconfirmed =>
      'साइन इन करने से पहले अपने ईमेल की पुष्टि करें।';

  @override
  String get authErrorRecoveryExpired =>
      'यह रीसेट लिंक समाप्त हो गया है या पहले इस्तेमाल हो चुका है। नया लिंक माँगें।';

  @override
  String get authErrorSessionExpired =>
      'आपका सत्र समाप्त हो गया है। फिर साइन इन करें।';

  @override
  String get authErrorSessionEnded =>
      'आपको साइन आउट कर दिया गया है। आपके रिकॉर्ड अब भी इस फ़ोन पर हैं। उन्हें देखने के लिए उसी खाते में साइन इन करें।';

  @override
  String get authErrorSessionChanged =>
      'आपका सत्र बदल गया है। जारी रखने के लिए नया रीसेट लिंक खोलें।';

  @override
  String get authErrorUnavailable =>
      'यह अनुरोध पूरा नहीं हो सका। फिर कोशिश करें।';

  @override
  String get authErrorCaptchaFailed =>
      'सुरक्षा जाँच पूरी नहीं हुई। फिर कोशिश करें।';

  @override
  String get authCaptchaLabel => 'सुरक्षा जाँच';

  @override
  String get authCheckEmailTitle => 'अपना ईमेल देखें';

  @override
  String authCheckEmailBody(Object email) {
    return 'अगर $email से नया खाता बन सकता है, तो पुष्टि लिंक आ रहा है। खाता सेट करना पूरा करने के लिए उसे खोलें। क्या इस पते से आपका खाता पहले से है? साइन इन करें या पासवर्ड रीसेट करें।';
  }

  @override
  String get authCheckEmailResend => 'ईमेल दोबारा भेजें';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds सेकंड में दोबारा भेजें';
  }

  @override
  String get authCheckEmailResent =>
      'अगर यह पता लिंक पा सकता है, तो लिंक आ रहा है।';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'पहले $email की पुष्टि करें: हमारे भेजे ईमेल का लिंक खोलें। अगर ईमेल नहीं आया या उसकी समय-सीमा खत्म हो गई, तो नीचे से नया लिंक मांगें।';
  }

  @override
  String get authCheckEmailChange => 'दूसरा पता इस्तेमाल करें';

  @override
  String get authLinkWorking => 'आपका लिंक खुल रहा है…';

  @override
  String get authLinkSwitchTitle => 'खाता बदलें?';

  @override
  String authLinkSwitchBody(Object email) {
    return 'आप $email से साइन इन हैं। यह लिंक उस खाते को खोलता है जिसे यह भेजा गया था और इस फ़ोन पर आपको साइन आउट कर देता है। इसे तभी खोलें जब यह ईमेल आपने माँगा हो।';
  }

  @override
  String get authLinkSwitchConfirm => 'लिंक खोलें';

  @override
  String get authLinkConfirmedTitle => 'ईमेल की पुष्टि हो गई';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'आप $email से साइन इन हैं।';
  }

  @override
  String get authLinkFailedTitle => 'इस लिंक ने काम नहीं किया';

  @override
  String get authLinkExpired =>
      'इसका समय समाप्त हो गया है या यह पहले इस्तेमाल हो चुका है। अगर आपके ईमेल की पुष्टि हो चुकी है, तो बस साइन इन करें। नहीं तो खुद को नया ईमेल भेजें।';

  @override
  String get authLinkDamaged =>
      'यह अधूरा है, खराब है या LifeOS का नहीं है। इसे सीधे हमारे ईमेल से खोलें या खुद को नया ईमेल भेजें।';

  @override
  String get authLinkSendConfirmation => 'नया पुष्टि ईमेल भेजें';

  @override
  String get authLinkSendReset => 'नया रीसेट ईमेल भेजें';

  @override
  String authLinkSent(Object email) {
    return 'अगर $email के लिए कोई खाता इंतज़ार में है, तो नया ईमेल भेजा जा रहा है।';
  }

  @override
  String get authErrorNotInThisVersion =>
      'इस संस्करण में खाते से साइन इन करना उपलब्ध नहीं है। आपका डेटा इसी फ़ोन में रहता है।';

  @override
  String get onb2HeroTitle => 'ऐसा AI जो आपका पूरा जीवन देखता है।';

  @override
  String get onb2HeroTitleNoAi => 'आपका पूरा जीवन, एक ही जगह।';

  @override
  String get onb2HeroQuote =>
      'डिवाइस पर रिकॉर्ड दर्ज करना। मैन्युअल प्रविष्टि ऑफ़लाइन भी काम करती है।';

  @override
  String get onb2Proof1T => 'स्थानीय रिकॉर्ड';

  @override
  String get onb2Proof1D =>
      'रोज़ के रिकॉर्ड अपने डिवाइस पर रखें। क्लाउड सिंक वैकल्पिक है।';

  @override
  String get onb2Proof2T => 'खाता ज़रूरी नहीं';

  @override
  String get onb2Proof2D => 'ईमेल नहीं। पहले ही पल से पूरा इस्तेमाल।';

  @override
  String get onb2Proof3T => 'आपकी मंज़ूरी से AI';

  @override
  String get onb2Proof3D =>
      'ऑनलाइन AI उपलब्ध होने पर भेजने से पहले ठीक वही पाठ और प्रदाता का नाम देखें।';

  @override
  String get onb2Disclaimer =>
      'LifeOS कोई चिकित्सा ऐप नहीं है; यह निदान या इलाज नहीं करता। दिखाए गए पैटर्न सहसंबंध हैं, कारण का प्रमाण नहीं।';

  @override
  String get onb2DisclaimerAck => 'समझ गया/गई';

  @override
  String get onb2Start => 'शुरू करें';

  @override
  String get onboardingPhoneEnough =>
      'स्मार्टवॉच ज़रूरी नहीं है — LifeOS आपके फ़ोन के डेटा और हाथ से दर्ज जानकारी से पूरी तरह काम करता है।';

  @override
  String get onboardingAhaExampleTag => 'विश्लेषण का उदाहरण';

  @override
  String get onboardingAhaExampleInsight =>
      'जिन सप्ताहों में आपकी नींद 6 घंटे से कम होती है, आपका खर्च 23% बढ़ता है।';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS आपके चुने हुए दर्ज डेटा में संबंध ढूँढ़ता है। यह केवल समझाने का उदाहरण है, भविष्यवाणी नहीं; पैटर्न मिलने के लिए पर्याप्त साझा डेटा चाहिए और इसकी गारंटी नहीं है।';

  @override
  String get onb2IntentTitle => 'अभी आप सबसे ज़्यादा क्या सुधारना चाहते हैं?';

  @override
  String get onb2IntentSub =>
      'एक चुनें — आपका डिजिटल साथी यहाँ से शुरू करेगा। इसे बाद में कभी भी बदल सकते हैं।';

  @override
  String get onb2IntentSleep => 'बेहतर नींद';

  @override
  String get onb2IntentSleepD => 'लय + आराम';

  @override
  String get onb2IntentEnergy => 'ज़्यादा ऊर्जा';

  @override
  String get onb2IntentEnergyD => 'गतिविधि + पोषण';

  @override
  String get onb2IntentMoney => 'पैसों पर नियंत्रण';

  @override
  String get onb2IntentMoneyD => 'बजट + बचत';

  @override
  String get onb2IntentFocus => 'एकाग्रता और सीखना';

  @override
  String get onb2IntentFocusD => 'गहन काम';

  @override
  String get onb2IntentHabit => 'आदतों में निरंतरता';

  @override
  String get onb2IntentHabitD => 'दिनचर्या + सिलसिला';

  @override
  String get onb2IntentBalance => 'कुल संतुलन';

  @override
  String get onb2IntentBalanceD => 'हर चीज़ का थोड़ा हिस्सा';

  @override
  String get onb2SkipForNow => 'अभी छोड़ें';

  @override
  String get onb2Continue => 'जारी रखें';

  @override
  String get onb2ContextTitle => 'कुछ आसान सवाल।';

  @override
  String get onb2ContextSub =>
      'दवाओं और शारीरिक मापों जैसी विस्तृत जानकारी बाद में आएगी — जब आप पहली बार वह सुविधा इस्तेमाल करेंगे।';

  @override
  String get onb2BedtimeQ => 'आप आम तौर पर कब सोने के लिए लेटते हैं?';

  @override
  String get onb2BedBefore22 => '22:00 से पहले';

  @override
  String get onb2BedAfter01 => '01:00 के बाद';

  @override
  String get onb2WakeQ => 'जागने के समय का लक्ष्य?';

  @override
  String get onb2WakeVariable => 'बदलता रहता है';

  @override
  String get onb2SleepTargetLabel => 'नींद का लक्ष्य';

  @override
  String get onb2SkipStep => 'छोड़ें';

  @override
  String get onb2TwinForming => 'आपका डिजिटल साथी बन रहा है।';

  @override
  String get onb2TwinFormingSub =>
      'आपके चुनावों से एक असली शुरुआत तैयार हो रही है।';

  @override
  String get onb2SeedRoutineSub => '3 चरण · रोज़';

  @override
  String get onb2SeedTrackingT => 'ट्रैकिंग तैयार है';

  @override
  String get onb2SeedTrackingD => 'तुरंत जोड़ना और हाथ से प्रविष्टियाँ';

  @override
  String get onb2SeedInsightT => 'पहले विश्लेषण का लक्ष्य';

  @override
  String get onb2SeedInsightD => '14 दिनों के डेटा से आपका पहला पैटर्न';

  @override
  String get onb2Ready => 'तैयार';

  @override
  String get onb2RoutineSleep => 'शाम को शांत होना';

  @override
  String get onb2RoutineEnergy => 'सुबह की ऊर्जा वाली दिनचर्या';

  @override
  String get onb2RoutineMoney => 'शाम का खर्च रिकॉर्ड';

  @override
  String get onb2RoutineFocus => 'गहरी एकाग्रता का सत्र';

  @override
  String get onb2RoutineHabit => 'रोज़ की आधार दिनचर्या';

  @override
  String get onb2RoutineBalance => 'शाम की संतुलन दिनचर्या';

  @override
  String get onb2FirstTouchTitle => 'आज के लिए एक टैप।';

  @override
  String get onb2FirstTouchSub =>
      'अपना पानी दर्ज करें — यहीं से आपका डिजिटल साथी सीखना शुरू करता है।';

  @override
  String get onb2WaterCup => 'एक गिलास पानी';

  @override
  String get onb2WaterHint => 'पीते जाएँ, भरते जाएँ · लक्ष्य 2.5 L';

  @override
  String get onb2FirstLogCelebrate =>
      'जारी रखें पर टैप करने पर आपकी चुनी मात्रा सहेजी जाती है।';

  @override
  String get onb2WaterRecorded =>
      'यह मात्रा दर्ज हो चुकी है। जारी रखने से यह दोबारा नहीं जुड़ती।';

  @override
  String get onb2DoLater => 'बाद में करूँगा/करूँगी';

  @override
  String get onb2NotifTitle => 'शाम की दिनचर्या के लिए याद दिलाएँ?';

  @override
  String get onb2NotifSub =>
      'आपके मार्गदर्शक के लहजे में, दिन में अधिकतम 1 बार। कभी भी बंद करें।';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · मार्गदर्शक';

  @override
  String get onb2NotifFootnote =>
      'कोई स्पैम नहीं। केवल दिनचर्या के समय एक हल्की याद।';

  @override
  String get privacyHookPermissionMicro =>
      'अनुस्मारक आपके डिवाइस पर तय किए जाते हैं — उनकी कोई जानकारी बाहर नहीं जाती।';

  @override
  String get onb2NotifDecline => 'अभी नहीं';

  @override
  String get onb2NotifAccept => 'मुझे याद दिलाएँ';

  @override
  String get onb2PaywallTitle => 'तीनों के लिए एक ऐप?';

  @override
  String get onb2PaywallSub =>
      'स्वास्थ्य, पैसा और सीखना एक जगह। मुफ़्त योजना से शुरू करें और Premium के विकल्प देखें।';

  @override
  String get onb2FreeFeatures =>
      '5 क्षेत्र · तुरंत जोड़ना · साप्ताहिक सारांश · 5 सक्रिय दिनचर्याएँ';

  @override
  String get onb2ProFeatures =>
      'ज़्यादा दिनचर्याएँ · उपलब्ध होने पर वैकल्पिक ऑनलाइन AI, हर अनुरोध के पाठ की मंज़ूरी के साथ · अलग-अलग क्षेत्रों के पैटर्न · मासिक सारांश';

  @override
  String get onb2ProFeaturesNoAi =>
      'ज़्यादा दिनचर्याएँ · अलग-अलग क्षेत्रों के पैटर्न · मासिक सारांश';

  @override
  String get onb2ContinueFree => 'मुफ़्त योजना के साथ जारी रखें';

  @override
  String get onb2TryPro => 'Premium देखें';

  @override
  String get todayNowKickerRoutine => 'अभी · दिनचर्या';

  @override
  String get todayNowKickerBreak => 'अभी · ज़रा साँस लें';

  @override
  String get todayNowKickerEvening => 'अभी · दिन का अंत';

  @override
  String get todayNowMoodSub => 'दोपहर का हालचाल · 10 सेकंड';

  @override
  String get todayNowEveningTitle => '5 मिनट में अपने दिन के बारे में बताएँ।';

  @override
  String get todayNowEveningSub => 'Z-रिपोर्ट · आवाज़ या पाठ';

  @override
  String get todayNowStartZ => 'Z-रिपोर्ट शुरू करें';

  @override
  String get todayNowTomorrow => 'कल';

  @override
  String get todayNowComplete => 'पूरा करें';

  @override
  String get todayNowSnooze => 'बाद में';

  @override
  String get todayNowAllDone => 'आज का सब पूरा है — बस गतिविधि पर नज़र रखें।';

  @override
  String get todayNowTodayTag => 'आज';

  @override
  String get todaySectionPulse => 'क्षेत्रों की गतिविधि';

  @override
  String get todayArchiveRow => 'संग्रह — पिछले दिन';

  @override
  String get pw2Hero => 'स्वास्थ्य, पैसा और सीखना — एक डिजिटल साथी।';

  @override
  String get pw2HeroSub =>
      'मुफ़्त योजना उपलब्ध रहती है। Premium विश्लेषण और कनेक्शन की सुविधाएँ जोड़ता है।';

  @override
  String get pw2TableTitle => 'स्पष्ट तुलना';

  @override
  String get pw2RowDomains => '5 क्षेत्रों की बुनियादी ट्रैकिंग';

  @override
  String get pw2RowQuickAdd => 'तुरंत जोड़ें';

  @override
  String get pw2RowWeekly => 'साप्ताहिक सारांश';

  @override
  String get pw2RowRoutines => 'सक्रिय दिनचर्याएँ';

  @override
  String get pw2RowTrackers => 'मनमुताबिक माप';

  @override
  String get pw2RowAiJournal =>
      'उपलब्ध होने पर वैकल्पिक ऑनलाइन AI से डायरी का विश्लेषण';

  @override
  String get pw2RowCross => 'अलग-अलग क्षेत्रों के सहसंबंध';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'मासिक सारांश';

  @override
  String get pw2RowVoiceZ => 'आवाज़ की Z-रिपोर्ट';

  @override
  String get pw2RowAnalytics => 'उन्नत विश्लेषण';

  @override
  String get pw2RowExport => 'डेटा एक्सपोर्ट';

  @override
  String get pw2TrialTitle => '14 दिनों का ट्रायल · कब क्या होता है';

  @override
  String get pw2TrialNoSurprise =>
      'कोई चौंकाने वाली बात नहीं। तारीखें स्पष्ट हैं।';

  @override
  String get pw2TrialN1T => 'आज · पूरी पहुँच';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · सभी Pro सुविधाएँ';
  }

  @override
  String get pw2TrialN2T => 'दिन 12 · अभी भी मुफ़्त';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2 दिन बाकी — स्टोर में कभी भी रद्द करें';
  }

  @override
  String get pw2TrialN3T => 'दिन 14 · भुगतान शुरू';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · रद्द नहीं करने पर स्टोर शुल्क लेगा';
  }

  @override
  String get pw2TrialCta => '14 दिन मुफ़्त आज़माएँ';

  @override
  String get pw2OfferConfirmationNote =>
      'आपकी पुष्टि से पहले स्टोर कीमत, भुगतान की शर्तें और आपके लिए उपलब्ध कोई भी ऑफ़र दिखाता है।';

  @override
  String get pw2GoPro => 'Premium लें';

  @override
  String get pw2AlreadyPremium => 'आप पहले से Premium हैं';

  @override
  String get pw2CheckingAccount => 'इस खाते की खरीदारी जाँची जा रही है…';

  @override
  String get pw2CheckFailed =>
      'इस खाते की खरीदारी जाँची नहीं जा सकी, इसलिए आपका कोई अधिकार शायद अभी यहाँ न दिखे। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get restoreRefusedOtherAccount =>
      'यह खरीदारी किसी दूसरे LifeOS खाते की है। इसे इस्तेमाल करने के लिए उस खाते में साइन इन करें।';

  @override
  String get restoreRefusedSignIn =>
      'अपने LifeOS खाते में साइन इन करें, फिर दोबारा बहाल करें।';

  @override
  String get restoreRefusedNotConfirmed =>
      'स्टोर ने इस खाते के लिए किसी सक्रिय खरीदारी की पुष्टि नहीं की।';

  @override
  String get restoreRefusedUnreachable =>
      'हम अभी खरीदारी की जाँच नहीं कर सके। कुछ भी नहीं बदला है। बाद में फिर कोशिश करें।';

  @override
  String get onb2PlusActive => 'आपका Plus प्लान सक्रिय है';

  @override
  String get paywallPlusTitle => 'आपके पास Plus प्लान है। इसमें शामिल है:';

  @override
  String get paywallPlusOther =>
      'बाकी सुविधाएँ Premium का हिस्सा हैं। बदलने के लिए अपने स्टोर में Plus रद्द करें। उसकी अवधि खत्म होने पर आप यहाँ Premium शुरू कर सकते हैं।';

  @override
  String get paywallManageSubscription => 'सदस्यता प्रबंधित करें';

  @override
  String get pw2GoPlus => 'Plus लें';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/माह · अपने आप नवीनीकरण · कभी भी रद्द करें';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/वर्ष · अपने आप नवीनीकरण · कभी भी रद्द करें';
  }

  @override
  String get pw2PeriodMonthly => 'मासिक';

  @override
  String get pw2PeriodYearly => 'सालाना';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent% बचाएँ';
  }

  @override
  String get pw2YearlyTrialNote =>
      'मुफ़्त ट्रायल मासिक योजनाओं पर लागू है — सालाना योजना तुरंत शुरू होती है।';

  @override
  String get pw2NoTrialNote =>
      'इस उत्पाद पर ट्रायल नहीं है — लेकिन मुफ़्त योजना हमेशा पूर्ण और असीमित है। चाहें तो पहले उसे आज़माएँ।';

  @override
  String get pw2StoreFailMsg =>
      'स्टोर से कनेक्ट नहीं हो सका। कीमतें लोड नहीं हुईं — कनेक्शन जाँचें।';

  @override
  String get pw2CtaWaitsPrice => 'कीमत लोड होने पर सक्रिय होता है';

  @override
  String get pw2FreeWorks =>
      'कीमतें लोड न होने पर भी मुफ़्त योजना हमेशा पूरी तरह काम करती है।';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'आपकी योजना क्लाउड सिंक चालू नहीं करती। वैकल्पिक कनेक्शन सेटिंग में अलग से सँभाले जाते हैं।';

  @override
  String get paywallFreeTierPromise =>
      'मुफ़्त योजना आपसे कभी नहीं छीनी जाएगी — आज जो मुफ़्त है, वह मुफ़्त ही रहेगा।';

  @override
  String get twinStateEmpty =>
      'अभी हमारी मुलाकात हुई है। जानकारी देने के साथ मैं बेहतर समझूँगा।';

  @override
  String get twinStateSparse => 'मैं आकार ले रहा हूँ — कुछ दिन और।';

  @override
  String get twinStateRich =>
      'अब मैं आपको अच्छी तरह जानता हूँ। कुछ पूछना चाहेंगे?';

  @override
  String get twinStateDormant =>
      'मैं यहीं हूँ, इंतज़ार करूँगा। तैयार हों तो लौटें।';

  @override
  String get twinLabel => 'आपका डिजिटल साथी';

  @override
  String get healthConnectTitle => 'अपना स्वास्थ्य डेटा जोड़ें';

  @override
  String healthConnectBody(String source) {
    return '$source से केवल वे कदम, नींद और व्यायाम पढ़ें जिनकी आप अनुमति दें। पहुँच आप डिवाइस की स्वास्थ्य सेटिंग में नियंत्रित करते हैं।';
  }

  @override
  String get healthConnectCta => 'कनेक्ट करें';

  @override
  String get healthConnectConnected => 'कनेक्ट हो गया';

  @override
  String get healthConnectAppleRequestCompleted => 'पहुँच का अनुरोध पूरा हुआ';

  @override
  String get healthConnectAppleReadAccessHint =>
      'पढ़ने की पहुँच Apple Health में सँभालें। LifeOS यह नहीं जाँच सकता कि आपने किन डेटा प्रकारों की अनुमति दी है।';

  @override
  String get healthConnectSyncNow => 'अभी सिंक करें';

  @override
  String get healthConnectSyncing => 'सिंक हो रहा है…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return 'आज $_temp0 कदम';
  }

  @override
  String get healthConnectDenied =>
      'अनुमति चाहिए — सेटिंग में स्वास्थ्य डेटा की पहुँच चालू करें।';

  @override
  String get healthPhoneEnough =>
      'पहनने वाला डिवाइस नहीं है? LifeOS केवल आपके फ़ोन से भी पूरी तरह काम करता है।';

  @override
  String get privacyHook2 =>
      'स्वास्थ्य, आदतें और दिनचर्याएँ एक जगह ट्रैक करें। स्वास्थ्य डेटा की पहुँच और क्लाउड सिंक वैकल्पिक हैं; उपलब्ध सुविधाएँ आपके डिवाइस और अनुमतियों पर निर्भर करती हैं।';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'आपके स्वास्थ्य डेटा से अपने आप पूरा हुआ';

  @override
  String get healthCoachEmpty =>
      'डेटा दर्ज करने पर आपका कोच यहाँ सुझाव देना शुरू करता है।';

  @override
  String get healthReadinessEmptyHint =>
      'Apple Health जोड़ें या रिकॉर्ड दर्ज करें — आपके असली डेटा से यहाँ तत्परता का स्कोर और माप बनेंगे।';

  @override
  String get healthEmptyToday =>
      'आज कोई प्रविष्टि नहीं है। जोड़ने पर दिन के रिकॉर्ड यहाँ दिखेंगे।';

  @override
  String get healthEmptyWorkout => 'अभी कोई व्यायाम दर्ज नहीं है।';

  @override
  String get healthEmptyNutrition => 'अभी कोई भोजन दर्ज नहीं है।';

  @override
  String get healthEmptySleep => 'अभी नींद दर्ज नहीं है।';

  @override
  String get healthEmptyMedication => 'अभी कोई दवा या पूरक आहार दर्ज नहीं है।';

  @override
  String get healthEmptyBloodwork => 'अभी कोई रक्त जाँच दर्ज नहीं है।';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes मिनट · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'P $p · C $c · F $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '$hours घंटे $minutes मिनट नींद';
  }

  @override
  String get healthHubWorkoutLogTitle => 'व्यायाम दर्ज करें';

  @override
  String get healthHubWorkoutLogSub =>
      'अवधि और कैलोरी के साथ ताकत या कार्डियो का सत्र';

  @override
  String get healthHubNutritionLogTitle => 'भोजन दर्ज करें';

  @override
  String get healthHubNutritionLogSub =>
      'कैलोरी और मैक्रो के साथ भोजन — कोई अनुमान नहीं लगाया जाता';

  @override
  String get healthEmptyMeasurementHistory => 'अभी कोई माप दर्ज नहीं है।';

  @override
  String get healthEmptyLogCta => 'रिकॉर्ड जोड़ें';

  @override
  String get chronicTitle => 'नियमित स्वास्थ्य ट्रैकिंग';

  @override
  String get chronicIntro =>
      'दवा, माप या रक्त जाँच नियमित दर्ज करने वाले सभी लोगों के लिए — सब एक जगह।';

  @override
  String chronicMedsCount(String count) {
    return 'सक्रिय दवाएँ: $count';
  }

  @override
  String get chronicEmptyMeds =>
      'अभी कोई सक्रिय दवा नहीं है। जोड़ने के लिए टैप करें।';

  @override
  String chronicMeasurementsLast(String date) {
    return 'पिछला माप: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'अभी कोई माप दर्ज नहीं है। जोड़ने के लिए टैप करें।';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 पैनल दर्ज · आखिरी: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'अभी कोई रक्त जाँच दर्ज नहीं है। पहला पैनल जोड़ने के लिए टैप करें।';

  @override
  String get healthChronicRowTitle => 'नियमित स्वास्थ्य ट्रैकिंग';

  @override
  String get healthChronicRowSub =>
      'अपनी दवाएँ, माप और रक्त जाँच एक जगह ट्रैक करें';

  @override
  String get educationMentorEmpty =>
      'पढ़ाई दर्ज करने पर आपका मार्गदर्शक यहाँ सुझाव देना शुरू करता है।';

  @override
  String get educationMentorRoleTag => 'मार्गदर्शक';

  @override
  String get educationHeroEmptyHint =>
      'पढ़ाई का समय दर्ज करने पर साप्ताहिक कुल और रोज़ का विवरण यहाँ बनेगा।';

  @override
  String get educationEmptyToday => 'आज की पढ़ाई दर्ज नहीं है।';

  @override
  String get educationEmptyCourses => 'आपने अभी कोई पाठ्यक्रम नहीं जोड़ा है।';

  @override
  String get educationEmptyBooks => 'आपने अभी कोई किताब नहीं जोड़ी है।';

  @override
  String get educationEmptyPomodoro => 'अभी कोई pomodoro सत्र नहीं है।';

  @override
  String get educationEmptyPlan => 'अभी साप्ताहिक योजना नहीं है।';

  @override
  String get educationEmptyReview =>
      'समीक्षा के लिए कम से कम कुछ दिनों का पढ़ाई डेटा चाहिए।';

  @override
  String get educationEmptyAddCta => 'काम / टेम्पलेट जोड़ें';

  @override
  String get miscVehicleEmpty =>
      'आपने अभी कोई वाहन नहीं जोड़ा है। ईंधन, सर्विस और लागत एक जगह ट्रैक करने के लिए वाहन जोड़ें।';

  @override
  String get miscVehicleEmptyCta => 'वाहन जोड़ें';

  @override
  String get healthBloodworkEmpty =>
      'अभी रक्त जाँच नहीं जोड़ी गई है। पैनल के नतीजे दर्ज करने पर संकेतक, संदर्भ सीमाएँ और रुझान यहाँ दिखेंगे।';

  @override
  String get healthVitalsEmptyMessage =>
      'Apple Health या Health Connect जोड़ने या डेटा दर्ज करने पर महत्वपूर्ण शारीरिक माप यहाँ दिखेंगे।';

  @override
  String get healthBodyMeasurementsEmpty =>
      'अभी शरीर के माप नहीं हैं। पहला माप दर्ज करने पर वज़न, कमर, चर्बी और मांसपेशियों के रुझान यहाँ दिखेंगे।';

  @override
  String get weeklyEssenceEmpty =>
      'साप्ताहिक सारांश के लिए अभी पर्याप्त डेटा नहीं है। मनोदशा, एकाग्रता और आदतें दर्ज करने पर इस सप्ताह का सार यहाँ दिखेगा।';

  @override
  String get weeklyReflectionEmpty =>
      'अभी कोई चिंतन नहीं है। डायरी में पर्याप्त प्रविष्टियाँ होने पर साप्ताहिक सारांश यहाँ दिखेगा।';

  @override
  String get mealBreakfast => 'नाश्ता';

  @override
  String get mealLunch => 'दोपहर का खाना';

  @override
  String get mealDinner => 'रात का खाना';

  @override
  String get mealSnack => 'हल्का नाश्ता';

  @override
  String get mealPreWorkout => 'व्यायाम से पहले';

  @override
  String get mealPostWorkout => 'व्यायाम के बाद';

  @override
  String get healthLogWorkoutTitle => 'व्यायाम दर्ज करें';

  @override
  String get healthLogCardioTitle => 'कार्डियो दर्ज करें';

  @override
  String get healthLogMealTitle => 'भोजन दर्ज करें';

  @override
  String get healthLogVitalTitle => 'माप दर्ज करें';

  @override
  String get healthLogSheetSubtitle =>
      'केवल आपकी दर्ज जानकारी सहेजी जाती है — कोई अनुमान नहीं लगाया जाता।';

  @override
  String get healthFieldName => 'नाम (वैकल्पिक)';

  @override
  String get healthFieldDurationMin => 'अवधि (मिनट)';

  @override
  String get healthFieldCaloriesKcal => 'कैलोरी (kcal)';

  @override
  String get healthFieldActivityName => 'गतिविधि';

  @override
  String get healthFieldDistanceKm => 'दूरी (km, वैकल्पिक)';

  @override
  String get healthFieldProteinG => 'प्रोटीन (g)';

  @override
  String get healthFieldCarbsG => 'कार्बोहाइड्रेट (g)';

  @override
  String get healthFieldFatG => 'वसा (g)';

  @override
  String get healthFieldValue => 'मान';

  @override
  String get healthLogSave => 'सहेजें';

  @override
  String get healthLogPositiveNumber => '0 से बड़ी संख्या दर्ज करें';

  @override
  String get healthLogSavedSnack => 'सहेजा गया';

  @override
  String get healthLogFailedSnack =>
      'सहेजा नहीं जा सका — कुछ भी दर्ज नहीं हुआ, फिर कोशिश करें।';

  @override
  String get commonNotSavedSnack =>
      'लागू नहीं हो सका — कुछ नहीं बदला। फिर कोशिश करें।';

  @override
  String get healthVitalRestingHr => 'आराम के समय हृदय गति';

  @override
  String get healthVitalSystolic => 'सिस्टोलिक';

  @override
  String get healthVitalDiastolic => 'डायस्टोलिक';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'गतिशीलता';

  @override
  String get healthTrainingTypeOther => 'अन्य';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 सत्र · $minutes मिनट';
  }

  @override
  String get healthBodyCompAllMeasurements => 'सभी माप';

  @override
  String healthBodyCompLatest(String date) {
    return 'सबसे हाल का: $date';
  }

  @override
  String get healthStatWaist => 'कमर';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भोजन',
      one: '$count भोजन',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'पिछला सप्ताह';

  @override
  String get weeklyNextWeek => 'अगला सप्ताह';

  @override
  String get weeklyMetricSleep => 'औसत नींद';

  @override
  String get weeklyMetricWater => 'पानी';

  @override
  String get weeklyMetricFocus => 'एकाग्रता का समय';

  @override
  String get monthlySummarySection => 'महीने का सारांश';

  @override
  String get weeklyMetricHabits => 'आदतें';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 बार पूरा किया';
  }

  @override
  String get weeklyMetricRoutines => 'दिनचर्या पूरी करना';

  @override
  String get weeklyMetricAlignment => 'तालमेल';

  @override
  String get weeklyMetricJournal => 'डायरी की प्रविष्टियाँ';

  @override
  String weeklyValueHours(String hours) {
    return '$hours घं.';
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
    return '$start – $end के बीच के नोट से';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'स्वतंत्रता सिम्युलेटर आपकी असली शुद्ध संपत्ति और बचत के डेटा पर चलता है। वित्त में अपनी संपत्तियाँ और मासिक बचत जोड़ें; यहाँ दिखेगा कि आप आर्थिक स्वतंत्रता कब हासिल करेंगे।';

  @override
  String get lifeProjectMilestonesEmpty =>
      'अभी कोई पड़ाव नहीं है। अपने लक्ष्य जोड़ने के लिए परियोजना बदलें।';

  @override
  String get lifeProjectResourcesEmpty =>
      'अभी कोई संसाधन नहीं है। इस परियोजना के लिए बजट और समय जैसे संसाधन जोड़ें।';

  @override
  String lifeProjectDeadline(String date) {
    return 'अंतिम तारीख: $date';
  }

  @override
  String get alignSuggestPushTask => 'एक अत्यंत महत्वपूर्ण काम आगे बढ़ाएँ।';

  @override
  String get alignSuggestFixPhysical => 'अपनी शारीरिक दिनचर्या सुधारें।';

  @override
  String get alignSuggestControlSpending => 'अपने खर्च पर नियंत्रण रखें।';

  @override
  String get alignSuggestLogGoals =>
      'अपने लंबे समय के लक्ष्यों के लिए कुछ दर्ज करें।';

  @override
  String get alignSuggestImproveSleep => 'अपनी नींद की गुणवत्ता सुधारें।';

  @override
  String get alignSuggestSolidDiscipline => 'आज अच्छा अनुशासन रहा।';

  @override
  String get alignSuggestStartLogging =>
      'आज एक चीज़ दर्ज करें — आपका स्कोर आपके असली रिकॉर्ड से शुरू होता है।';

  @override
  String get alignNoDataYet => 'अभी डेटा नहीं है';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — दिशा से भटके · 10 — पूरी तरह अनुकूल · आज $score';
  }

  @override
  String get profileChronicDiabetes => 'मधुमेह';

  @override
  String get profileChronicHypertension => 'उच्च रक्तचाप';

  @override
  String get profileChronicAsthma => 'दमा';

  @override
  String get profileChronicHeart => 'हृदय संबंधी स्थिति';

  @override
  String get profileChronicThyroid => 'थायरॉइड';

  @override
  String get profileChronicOther => 'अन्य';

  @override
  String get profileFieldSelectPlaceholder => 'चुनें...';

  @override
  String get backupTitle => 'बैकअप और बहाली';

  @override
  String get backupLoadingTitle => 'लोड हो रहा है';

  @override
  String get backupLoadingMessage => 'बैकअप के साधन तैयार हो रहे हैं...';

  @override
  String get backupToolsUnavailable => 'बैकअप के साधन उपलब्ध नहीं हैं';

  @override
  String get backupSectionBackup => 'बैकअप';

  @override
  String get backupPartialScopeNotice =>
      'इसमें केवल माप श्रेणियाँ, माप प्रविष्टियाँ, माप योजनाएँ, डायरी की प्रविष्टियाँ और मिटाने के रिकॉर्ड शामिल हैं। मॉड्यूल डेटाबेस और ऐप का अन्य डेटा शामिल नहीं है। यह LifeOS का पूरा बैकअप नहीं है।';

  @override
  String get backupLocalFileNotice =>
      'एक्सपोर्ट की गई JSON फ़ाइल एन्क्रिप्टेड नहीं है। यह इस डिवाइस पर LifeOS के अंदर सहेजी जाती है; यह स्क्रीन फ़ाइल साझा नहीं करती और न iCloud या Google Drive में भेजती है। ऐप हटाने या डिवाइस खोने पर यह कॉपी मिट सकती है।';

  @override
  String get backupExportToFile => 'बैकअप फ़ाइल में एक्सपोर्ट करें';

  @override
  String backupExportedTo(String path) {
    return '$path पर एक्सपोर्ट किया गया';
  }

  @override
  String backupLastExport(String path) {
    return 'आखिरी एक्सपोर्ट: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'एक्सपोर्ट का समय: $dateTime';
  }

  @override
  String get backupSectionRestore => 'बहाल करें';

  @override
  String get backupRestoreMode => 'बहाली का तरीका';

  @override
  String get backupModeReplace => 'बदलें';

  @override
  String get backupFilePickerUnsupported =>
      'फ़ाइल चुनने की सुविधा अभी समर्थित नहीं है';

  @override
  String get backupChooseFile => 'बैकअप फ़ाइल चुनें';

  @override
  String get backupPasteFilePath => 'फ़ाइल का पथ पेस्ट करें';

  @override
  String get backupLoadPreview => 'प्रीव्यू लोड करें';

  @override
  String get backupReplaceWarning =>
      'बदलने पर स्थानीय डेटा पर नया डेटा लिखा जाएगा।';

  @override
  String get backupRestoreButton => 'बैकअप बहाल करें';

  @override
  String get backupPreviewTitle => 'प्रीव्यू';

  @override
  String backupPreviewSchema(String version) {
    return 'स्कीमा: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'एक्सपोर्ट की तारीख: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'श्रेणियाँ: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'प्रविष्टियाँ: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'योजनाएँ: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'डायरी की प्रविष्टियाँ: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'अमान्य होने पर छोड़ी गईं: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'बैकअप बहाल करें?';

  @override
  String get backupRestoreDialogBody =>
      'यह स्थानीय डेटा को बदल देगा। सुनिश्चित करें कि आपके पास सुरक्षित बैकअप है।';

  @override
  String get backupCancel => 'रद्द करें';

  @override
  String get backupRestoreConfirm => 'बहाल करें';

  @override
  String get backupRestoreCompleted => 'बहाली पूरी हुई';

  @override
  String get privacyTitle => 'गोपनीयता और डेटा';

  @override
  String get privacyYourDataTitle => 'आपका डेटा';

  @override
  String get privacyYourDataBody1 =>
      'LifeOS आपका डेटा मुख्य रूप से आपके डिवाइस पर रखता है।';

  @override
  String get privacyYourDataBody2 =>
      'प्रविष्टियाँ, श्रेणियाँ, योजनाएँ और नोट ऐप के स्टोरेज में स्थानीय रूप से सहेजे जाते हैं।';

  @override
  String get privacyYourDataBody3 =>
      'वैकल्पिक सिंक, ऑनलाइन AI, बाहरी डेटा स्रोत और क्रैश रिपोर्ट अपनी सेटिंग या मंज़ूरियों के तहत संबंधित प्रदाताओं को डेटा भेज सकते हैं।';

  @override
  String get privacySyncTitle => 'सिंक (वैकल्पिक)';

  @override
  String get privacySyncBody1 =>
      'साइन इन किए खाते के लिए क्लाउड सिंक चालू करने पर समर्थित माप और प्रविष्टियाँ उस खाते में कॉपी होती हैं।';

  @override
  String get privacySyncBody2 =>
      'सिंक पूरा बैकअप नहीं है। अपडेट या मिटाने से अलग-अलग डिवाइस पर रिकॉर्ड बदल सकते हैं।';

  @override
  String get privacySyncBody3 =>
      'आप सिंक चालू किए बिना LifeOS इस्तेमाल कर सकते हैं।';

  @override
  String get privacyBackupTitle => 'बैकअप और एक्सपोर्ट';

  @override
  String get privacyBackupBody1 =>
      'बैकअप के साधन बैकअप स्क्रीन पर दिखाया गया समर्थित डेटा एक्सपोर्ट करते हैं।';

  @override
  String get privacyBackupBody2 =>
      'बैकअप स्क्रीन अपना दायरा और फ़ाइल सहेजने का स्थान दिखाती है। एक्सपोर्ट की गई फ़ाइलें क्लाउड सिंक से अलग हैं।';

  @override
  String get privacyBackupBody3 =>
      'एक्सपोर्ट की गई फ़ाइलों में संवेदनशील जानकारी हो सकती है।';

  @override
  String get privacyLogsTitle => 'लॉग और तकनीकी जाँच';

  @override
  String get privacyLogsBody1 =>
      'समस्याओं का पता लगाने में मदद के लिए LifeOS आपके डिवाइस पर तकनीकी लॉग रखता है।';

  @override
  String get privacyLogsBody2 =>
      'स्थानीय लॉग का विवरण और क्रैश रिपोर्ट भेजना अलग-अलग सेटिंग हैं।';

  @override
  String get privacyDiagnosticsLogsLabel => 'तकनीकी जाँच के लॉग';

  @override
  String get privacyVerbosityQuiet => 'कम विवरण';

  @override
  String get privacyVerbosityNormal => 'सामान्य';

  @override
  String get privacyVerbosityVerbose => 'अधिक विवरण';

  @override
  String get privacyVerbosityHelp =>
      'कम विवरण वाले लॉग में केवल चेतावनी और त्रुटियाँ होती हैं। अधिक विवरण में सहायता के लिए अतिरिक्त जानकारी जुड़ती है।';

  @override
  String get privacyCrashReportsTitle => 'क्रैश रिपोर्ट';

  @override
  String get privacyCrashReportsBody =>
      'आपके स्पष्ट रूप से चालू करने तक क्रैश रिपोर्ट भेजना बंद रहता है। भेजने से पहले उपयोगकर्ता और ईमेल के फ़ील्ड हटाए जाते हैं; तकनीकी त्रुटि का संदर्भ रह सकता है। आप इसे फिर बंद कर सकते हैं।';

  @override
  String get privacyCrashReportsToggle => 'वैकल्पिक क्रैश रिपोर्ट भेजें';

  @override
  String get privacyControlTitle => 'आपका नियंत्रण';

  @override
  String get privacyControlBody1 => 'डेटा कभी भी मिटाएँ या संग्रहीत करें';

  @override
  String get privacyControlBody2 => 'अपना डेटा एक्सपोर्ट या बहाल करें';

  @override
  String get privacyControlBody3 => 'सिंक बंद करें';

  @override
  String get privacyControlBody4 => 'लॉग साफ़ करें';

  @override
  String get privacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get privacyPolicyButton => 'गोपनीयता नीति देखें';

  @override
  String get healthConnectAppleHealthDescription =>
      'डेटा अपने आप सिंक करने के लिए Apple Health से कनेक्ट करें';

  @override
  String get healthConnectHealthConnectDescription =>
      'डेटा अपने आप सिंक करने के लिए Google Health Connect से कनेक्ट करें';

  @override
  String healthConnectLastSync(String time) {
    return 'आखिरी सिंक: $time';
  }

  @override
  String get healthConnectDataPermissions => 'डेटा की अनुमतियाँ';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '$metric के लिए अनुमति नहीं मिली';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'डेटा के टकराव का समाधान';

  @override
  String get healthConnectConflictResolutionDescription =>
      'एक ही माप का हाथ से दर्ज और स्वचालित, दोनों डेटा मौजूद होने पर:';

  @override
  String get healthConnectPreferAutomaticLabel =>
      'स्वचालित डेटा को प्राथमिकता (डिफ़ॉल्ट)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'पहनने वाले डिवाइस/API का डेटा इस्तेमाल होता है। हाथ से की प्रविष्टियाँ संदर्भ के लिए रहती हैं।';

  @override
  String get healthConnectPreferManualLabel => 'हाथ से दर्ज डेटा को प्राथमिकता';

  @override
  String get healthConnectPreferManualDescription =>
      'दोनों होने पर हाथ से दर्ज प्रविष्टियाँ स्वचालित डेटा की जगह लेती हैं।';

  @override
  String get healthConnectMetricSteps => 'कदम';

  @override
  String get healthConnectMetricWorkouts => 'व्यायाम';

  @override
  String get healthConnectMetricActiveMinutes => 'सक्रिय मिनट';

  @override
  String get healthConnectMetricSleepDuration => 'नींद की अवधि';

  @override
  String get healthConnectMetricSleepStages => 'नींद के चरण';

  @override
  String get healthConnectMetricRestingHeartRate => 'आराम के समय हृदय गति';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'रक्तचाप';

  @override
  String get quickAddTitle => 'तुरंत जोड़ें';

  @override
  String quickAddDateLabel(String date) {
    return 'तारीख: $date';
  }

  @override
  String get quickAddEmptyTitle => 'कोई पिन की हुई श्रेणी नहीं है';

  @override
  String get quickAddEmptyMessage =>
      'तुरंत जोड़ें इस्तेमाल करने के लिए श्रेणियाँ पिन करें।';

  @override
  String get quickAddAddAllFilled => 'सभी भरी हुई प्रविष्टियाँ जोड़ें';

  @override
  String get quickAddNothingToAdd => 'जोड़ने के लिए कुछ नहीं है';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ जोड़ी गईं',
      one: '$count प्रविष्टि जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String get quickAddInvalidNumber => 'अमान्य संख्या';

  @override
  String get quickAddNoteTooltip => 'नोट';

  @override
  String get quickAddDone => 'पूरा';

  @override
  String get quickAddTextLabel => 'पाठ';

  @override
  String get quickAddValueLabel => 'मान';

  @override
  String get quickAddNoteLabel => 'नोट';

  @override
  String quickAddAddedSingle(String title) {
    return 'जोड़ा गया: $title';
  }

  @override
  String get quickAddAddButton => 'जोड़ें';

  @override
  String get quickAddUndo => 'पूर्ववत करें';

  @override
  String get quickAddUndone => 'पूर्ववत किया गया';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'आप जितनी पढ़ाई दर्ज करेंगे, आपका मार्गदर्शक उसी डेटा के आधार पर निजी सुझाव देना शुरू करेगा।';

  @override
  String get healthScoreEmptyMessage =>
      'आपकी तत्परता का स्कोर असली स्वास्थ्य डेटा से निकलता है। Apple Health जोड़ें या नींद/गतिविधि/HRV दर्ज करें — स्कोर यहाँ दिखेगा।';

  @override
  String get healthScoreEmptyCta => 'स्वास्थ्य डेटा जोड़ें';

  @override
  String get financeDeleteConfirmTitle => 'मिटाएँ?';

  @override
  String get financeDeleteConfirmBody =>
      'क्या आप वाकई यह मद मिटाना चाहते हैं? इसे वापस नहीं किया जा सकता।';

  @override
  String get financeDeleteCancel => 'रद्द करें';

  @override
  String get financeDeleteConfirm => 'मिटाएँ';

  @override
  String get healthStressHistoryEmpty => 'अभी तनाव की कोई प्रविष्टि नहीं है';

  @override
  String get healthTrainingEmpty =>
      'अभी कोई प्रशिक्षण कार्यक्रम नहीं है। शुरू करने के लिए पहला कार्यक्रम जोड़ें।';

  @override
  String get healthTrainingNewProgram => 'नया कार्यक्रम';

  @override
  String get healthTrainingEditProgram => 'कार्यक्रम बदलें';

  @override
  String get healthTrainingProgramName => 'कार्यक्रम का नाम';

  @override
  String get healthTrainingTypeStrength => 'ताकत';

  @override
  String get healthTrainingTypeCardio => 'कार्डियो';

  @override
  String get healthTrainingTypeStretch => 'स्ट्रेचिंग';

  @override
  String get healthTrainingTypeSport => 'खेल';

  @override
  String get healthTrainingWeeklyFrequency => 'साप्ताहिक आवृत्ति';

  @override
  String get healthTrainingDurationMin => 'अवधि (मिनट)';

  @override
  String get healthTrainingIntensityLow => 'कम';

  @override
  String get healthTrainingIntensityModerate => 'मध्यम';

  @override
  String get healthTrainingIntensityHigh => 'ज़्यादा';

  @override
  String get healthTrainingNotes => 'नोट';

  @override
  String get healthTrainingActive => 'सक्रिय';

  @override
  String get healthTrainingCancel => 'रद्द करें';

  @override
  String get healthTrainingSave => 'सहेजें';

  @override
  String get healthTrainingUnnamed => 'बिना नाम';

  @override
  String get healthTrainingPerWeekShort => 'बार/सप्ताह';

  @override
  String get healthTrainingMinutesShort => 'मिनट';

  @override
  String get healthNutritionEmpty =>
      'अभी कोई पोषण योजना नहीं है। शुरू करने के लिए पहली योजना जोड़ें।';

  @override
  String get healthNutritionAddPlan => 'योजना जोड़ें';

  @override
  String get healthNutritionNewPlan => 'नई योजना';

  @override
  String get healthNutritionEditPlan => 'योजना बदलें';

  @override
  String get healthNutritionPlanName => 'योजना का नाम';

  @override
  String get healthNutritionTypeDaily => 'दैनिक';

  @override
  String get healthNutritionTypeWeekly => 'साप्ताहिक';

  @override
  String get healthNutritionTargetCalories => 'लक्षित कैलोरी';

  @override
  String get healthNutritionProteinG => 'प्रोटीन (g)';

  @override
  String get healthNutritionCarbsG => 'कार्बोहाइड्रेट (g)';

  @override
  String get healthNutritionFatsG => 'वसा (g)';

  @override
  String get healthNutritionMealsPerDay => 'रोज़ के भोजन';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 भोजन';
  }

  @override
  String get healthNutritionNotes => 'नोट';

  @override
  String get healthNutritionActive => 'सक्रिय';

  @override
  String get healthNutritionCancel => 'रद्द करें';

  @override
  String get healthNutritionSave => 'सहेजें';

  @override
  String get healthNutritionUnnamed => 'बिना नाम';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty =>
      'अभी कोई दवा या पूरक आहार नहीं है। शुरू करने के लिए पहला जोड़ें।';

  @override
  String get healthMedsAddItem => 'दवा / पूरक आहार जोड़ें';

  @override
  String get healthMedsNewItem => 'नई मद';

  @override
  String get healthMedsEditItem => 'मद बदलें';

  @override
  String get healthMedsName => 'नाम';

  @override
  String get healthMedsTypeMedication => 'दवा';

  @override
  String get healthMedsTypeSupplement => 'पूरक आहार';

  @override
  String get healthMedsDose => 'खुराक';

  @override
  String get healthMedsFrequencyDaily => 'दैनिक';

  @override
  String get healthMedsFrequencyWeekly => 'साप्ताहिक';

  @override
  String get healthMedsNotes => 'नोट';

  @override
  String get healthMedsActive => 'सक्रिय';

  @override
  String get healthMedsCancel => 'रद्द करें';

  @override
  String get healthMedsSave => 'सहेजें';

  @override
  String get healthMedsUnnamed => 'बिना नाम';

  @override
  String get healthRoutineEmpty =>
      'अभी कोई दिनचर्या नहीं है। शुरू करने के लिए पहली दिनचर्या जोड़ें।';

  @override
  String get healthRoutineAddRoutine => 'दिनचर्या जोड़ें';

  @override
  String get healthRoutineNewRoutine => 'नई दिनचर्या';

  @override
  String get healthRoutineEditRoutine => 'दिनचर्या बदलें';

  @override
  String get healthRoutineName => 'दिनचर्या का नाम';

  @override
  String get healthRoutineTypeDaily => 'दैनिक';

  @override
  String get healthRoutineTypeWeekly => 'साप्ताहिक';

  @override
  String get healthRoutineCategoryHealth => 'स्वास्थ्य';

  @override
  String get healthRoutineCategoryMindset => 'सोचने का नज़रिया';

  @override
  String get healthRoutineCategoryMobility => 'गतिशीलता';

  @override
  String get healthRoutineCategoryRecovery => 'रिकवरी';

  @override
  String get healthRoutineNotes => 'नोट';

  @override
  String get healthRoutineReminder => 'अनुस्मारक';

  @override
  String get healthRoutineActive => 'सक्रिय';

  @override
  String get healthRoutineCancel => 'रद्द करें';

  @override
  String get healthRoutineSave => 'सहेजें';

  @override
  String get healthRoutineUnnamed => 'बिना नाम';

  @override
  String get healthRecoveryScreenTitle => 'रिकवरी केंद्र';

  @override
  String get healthRecoveryLogTooltip => 'नींद का डेटा दर्ज करें';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'नींद का स्कोर AASM की सिफ़ारिशों पर आधारित है। HRV और आराम के समय हृदय गति के लिए व्यक्तिगत आधारभूत रुझान इस्तेमाल होते हैं, सब पर लागू सीमाएँ नहीं।';

  @override
  String get healthRecoveryEmpty =>
      'अभी रिकवरी का डेटा नहीं है। रिकवरी का विश्लेषण देखने के लिए नींद, HRV या हृदय गति का डेटा दर्ज करें।';

  @override
  String get healthRecoveryEmptyCta => 'नींद का डेटा दर्ज करें';

  @override
  String get healthRecoverySleepError => 'नींद का डेटा लोड करने में त्रुटि';

  @override
  String get healthRecoverySleepDurationTitle => 'नींद की अवधि';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7 दिनों का औसत: $hours घंटे';
  }

  @override
  String get healthRecoveryMeetsAasm => 'AASM के अनुसार पर्याप्त';

  @override
  String get healthRecoveryBelowAasm => 'AASM से कम (7+ घंटे)';

  @override
  String get healthRecoverySleepDebtTitle => 'नींद की कमी (7 दिन)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'AASM लक्ष्य से $hours घंटे कम';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV (RMSSD) का व्यक्तिगत आधार';

  @override
  String get healthRecoveryHrvNote =>
      'व्यक्तिगत 21 दिनों का आधार। सब पर लागू सीमाएँ इस्तेमाल नहीं होतीं।';

  @override
  String get healthRecoveryRhrTitle => 'आराम के समय हृदय गति का व्यक्तिगत आधार';

  @override
  String get healthRecoveryRhrNote =>
      'निजी सामान्य स्तर से अधिक RHR अधूरी रिकवरी का संकेत हो सकता है।';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'वर्तमान: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'सामान्य स्तर: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'तत्परता स्कोर';

  @override
  String get healthStressScreenTitle => 'तनाव और मन';

  @override
  String get healthStressLogTooltip => 'तनाव का डेटा दर्ज करें';

  @override
  String get healthStressPss10Title => 'महसूस किए गए तनाव की PSS-10 प्रश्नावली';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'नवीनतम स्कोर: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'पूरा हुआ: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10 खुद बताए गए महसूस किए तनाव को मापता है। यह निदान या स्कोर की कटऑफ़ सीमा नहीं देता।';

  @override
  String get healthStressDailyLogTitle => 'रोज़ का तनाव रिकॉर्ड';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ',
      one: '$count प्रविष्टि',
    );
    return 'इस सप्ताह: $_temp0, $average';
  }

  @override
  String get healthStressDailyHint =>
      'रोज़ का त्वरित इनपुट (0–10)। PSS-10 उपलब्ध न होने पर इस्तेमाल होता है।';

  @override
  String get healthStressLogToday => 'आज का तनाव दर्ज करें';

  @override
  String get healthStressBreathworkTitle => 'श्वसन अभ्यास और ध्यान';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'इस सप्ताह $_temp0 सत्र';
  }

  @override
  String get healthStressBreathworkNote =>
      'व्यवहार संबंधी समायोजन: तनाव स्कोर में अधिकतम +5 जोड़ता है (सीमा)';

  @override
  String get healthStressMoodTitle => 'मनोदशा और संज्ञान';

  @override
  String get healthStressMoodEmpty =>
      'इस अवधि में मनोदशा की कोई प्रविष्टि नहीं है। आज स्क्रीन से अपनी मनोदशा दर्ज करें।';

  @override
  String get healthStressMoodSummaryTitle => 'मनोदशा का सारांश';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ',
      one: '$count प्रविष्टि',
    );
    return 'इस अवधि में मनोदशा की $_temp0';
  }

  @override
  String get healthStressCorrelationTitle => 'सहसंबंध संबंधी जानकारी';

  @override
  String get healthStressCorrelationEmpty =>
      'पर्याप्त डेटा उपलब्ध होने पर तनाव, नींद और HRV के बीच सहसंबंध यहाँ दिखेंगे।';

  @override
  String get healthStressCorrelationNote =>
      'सहसंबंध का मतलब कारण होना नहीं है। ये केवल देखे गए पैटर्न हैं।';

  @override
  String get healthPss10ResultDisclaimer =>
      'यह स्कोर पिछले महीने आपके महसूस किए गए तनाव को दर्शाता है। यह चिकित्सकीय निदान नहीं है। यदि आप बहुत अधिक तनाव महसूस कर रहे हैं, तो किसी स्वास्थ्य पेशेवर से बात करने पर विचार करें।';

  @override
  String get healthPss10Reference =>
      'संदर्भ: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'कभी नहीं';

  @override
  String get healthPss10OptionAlmostNever => 'लगभग कभी नहीं';

  @override
  String get healthPss10OptionSometimes => 'कभी-कभी';

  @override
  String get healthPss10OptionFairlyOften => 'अक्सर';

  @override
  String get healthPss10OptionVeryOften => 'बहुत बार';

  @override
  String get healthPss10Question1 =>
      'पिछले महीने, किसी अप्रत्याशित घटना के कारण आप कितनी बार परेशान हुए?';

  @override
  String get healthPss10Question2 =>
      'पिछले महीने, आपको कितनी बार लगा कि आप अपने जीवन की महत्वपूर्ण चीज़ों को नियंत्रित नहीं कर पा रहे हैं?';

  @override
  String get healthPss10Question3 =>
      'पिछले महीने, आपने कितनी बार घबराहट और तनाव महसूस किया?';

  @override
  String get healthPss10Question4 =>
      'पिछले महीने, अपनी निजी समस्याएँ संभालने की क्षमता पर आपने कितनी बार भरोसा महसूस किया?';

  @override
  String get healthPss10Question5 =>
      'पिछले महीने, आपको कितनी बार लगा कि चीज़ें आपके अनुकूल हो रही हैं?';

  @override
  String get healthPss10Question6 =>
      'पिछले महीने, आपको कितनी बार लगा कि आपको जो कुछ करना था, वह सब आप संभाल नहीं पा रहे हैं?';

  @override
  String get healthPss10Question7 =>
      'पिछले महीने, आप अपने जीवन की झुँझलाहटों को कितनी बार नियंत्रित कर पाए?';

  @override
  String get healthPss10Question8 =>
      'पिछले महीने, आपको कितनी बार लगा कि स्थिति आपके नियंत्रण में है?';

  @override
  String get healthPss10Question9 =>
      'पिछले महीने, अपने नियंत्रण से बाहर की चीज़ों के कारण आपको कितनी बार गुस्सा आया?';

  @override
  String get healthPss10Question10 =>
      'पिछले महीने, आपको कितनी बार लगा कि मुश्किलें इतनी बढ़ती जा रही हैं कि आप उनसे पार नहीं पा सकते?';

  @override
  String get healthTimelinePreventiveTitle => 'निवारक जाँचें';

  @override
  String get healthTimelineDueOverdue => 'समय आ गया / समय बीत गया';

  @override
  String get healthTimelineUpcoming => 'आगामी';

  @override
  String get healthTimelineHistory => 'इतिहास';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'सामान्य स्वास्थ्य जागरूकता के लिए अनुस्मारक। निजी सुझावों के लिए अपने स्वास्थ्य सेवा प्रदाता से सलाह लें।';

  @override
  String get healthAnalyticsCorrelationTitle => 'सहसंबंध मैट्रिक्स';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'विश्लेषण के लिए कम से कम कुछ सप्ताह का डेटा चाहिए';

  @override
  String get healthAnalyticsPerformanceTitle => 'प्रदर्शन विश्लेषण';

  @override
  String get healthAnalyticsNoPerformanceIssues =>
      'प्रदर्शन संबंधी कोई समस्या नहीं मिली';

  @override
  String get healthAnalyticsDeficiencyTitle => 'कमी का पता लगाना';

  @override
  String get healthAnalyticsNoDeficiencies => 'कोई कमी नहीं मिली';

  @override
  String get healthAnalyticsInjuryTitle => 'चोट की संभावना का अनुमान';

  @override
  String get healthAnalyticsLoadError => 'डेटा लोड नहीं हो सका';

  @override
  String get healthFitnessLoadError => 'डेटा लोड नहीं हो सका';

  @override
  String get educationAnalyticsEmpty =>
      'अभी पढ़ाई की कोई गतिविधि नहीं है। विषय जोड़ने और सत्र दर्ज करने के बाद विश्लेषण यहाँ दिखेगा।';

  @override
  String get educationAnalyticsNoSubjects =>
      'इस अवधि में पढ़ाई का कोई रिकॉर्ड नहीं है।';

  @override
  String get educationAnalyticsError => 'विश्लेषण लोड नहीं हो सका।';

  @override
  String get educationAnalyticsUnitHours => 'घं.';

  @override
  String get educationAnalyticsUnitDays => 'दिन';

  @override
  String get trackersTitle => 'माप';

  @override
  String get trackersAddTooltip => 'माप जोड़ें';

  @override
  String get trackersSegmentActive => 'सक्रिय';

  @override
  String get trackersSegmentArchived => 'संग्रहीत';

  @override
  String get trackersEmptyActive => 'अभी कोई माप नहीं है।';

  @override
  String get trackersEmptyArchived => 'कोई संग्रहीत माप नहीं है।';

  @override
  String get trackersMenuEdit => 'बदलें';

  @override
  String get trackersMenuPin => 'पिन करें';

  @override
  String get trackersMenuUnpin => 'पिन हटाएँ';

  @override
  String get trackersMenuMoveUp => 'पिन किए गए को ऊपर ले जाएँ';

  @override
  String get trackersMenuMoveDown => 'पिन किए गए को नीचे ले जाएँ';

  @override
  String get trackersMenuArchive => 'संग्रहीत करें';

  @override
  String get trackersMenuUnarchive => 'संग्रह से निकालें';

  @override
  String get trackersMaxPinned => 'अधिकतम 6 पिन';

  @override
  String get trackersInvalidTarget => 'लक्ष्य का मान अमान्य है';

  @override
  String get trackersSheetNewTitle => 'नया माप';

  @override
  String get trackersSheetEditTitle => 'माप बदलें';

  @override
  String get trackersFieldTitle => 'शीर्षक';

  @override
  String get trackersFieldValueType => 'मान का प्रकार';

  @override
  String get trackersFieldUnit => 'इकाई (वैकल्पिक)';

  @override
  String get trackersFieldEnableTarget => 'लक्ष्य चालू करें';

  @override
  String get trackersFieldTargetValue => 'लक्ष्य का मान';

  @override
  String get trackersFieldTargetDirection => 'लक्ष्य की दिशा';

  @override
  String get trackersFieldAggregation => 'एकत्रीकरण';

  @override
  String get trackersFieldScaleMin => 'पैमाने का न्यूनतम मान';

  @override
  String get trackersFieldScaleMax => 'पैमाने का अधिकतम मान';

  @override
  String get trackersFieldIcon => 'आइकन';

  @override
  String get trackersFieldColor => 'रंग';

  @override
  String get trackersDirectionAtLeast => 'कम से कम';

  @override
  String get trackersDirectionAtMost => 'अधिकतम';

  @override
  String get trackersDirectionExact => 'बिल्कुल बराबर';

  @override
  String get trackersAggregationSum => 'योग';

  @override
  String get trackersAggregationAverage => 'औसत';

  @override
  String get trackersAggregationLast => 'अंतिम';

  @override
  String get trackersButtonCancel => 'रद्द करें';

  @override
  String get trackersButtonSave => 'सहेजें';

  @override
  String get trackersTypeBoolean => 'हाँ/नहीं';

  @override
  String get trackersTypeText => 'पाठ';

  @override
  String get trackersTypeScale => 'मापनी';

  @override
  String get trackersTypeNumeric => 'संख्या';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'संख्यात्मक ($unit)';
  }

  @override
  String get trackersIconFitness => 'फ़िटनेस';

  @override
  String get trackersIconFood => 'खाना';

  @override
  String get trackersIconMoney => 'पैसा';

  @override
  String get trackersIconRead => 'पढ़ना';

  @override
  String get trackersIconMood => 'मनोदशा';

  @override
  String get trackersIconWater => 'पानी';

  @override
  String get trackersIconSleep => 'नींद';

  @override
  String get trackersIconCheck => 'चेक करें';

  @override
  String get trackersIconStar => 'तारा';

  @override
  String get trackersColorDefault => 'डिफ़ॉल्ट';

  @override
  String get trackersColorBlue => 'नीला';

  @override
  String get trackersColorGreen => 'हरा';

  @override
  String get trackersColorOrange => 'नारंगी';

  @override
  String get trackersColorPurple => 'बैंगनी';

  @override
  String get trackersColorPink => 'गुलाबी';

  @override
  String get trackersColorRed => 'लाल';

  @override
  String get trackersColorTeal => 'हरित-नीला';

  @override
  String get trackerDetailDeletedEntriesTitle => 'मिटाई गई प्रविष्टियाँ';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'बहाल करने के लिए कोई मिटाई गई प्रविष्टि नहीं है।';

  @override
  String get trackerDetailRestoreEntry => 'बहाल करें';

  @override
  String get trackerDetailRestoreExplanation =>
      'बहाल करने पर वही मान, तारीख और नोट इस माप में वापस जुड़ जाते हैं।';

  @override
  String get trackerDetailTitle => 'माप';

  @override
  String get trackerDetailNotFound => 'माप नहीं मिला';

  @override
  String get trackerDetailAddEntryTooltip => 'प्रविष्टि जोड़ें';

  @override
  String get trackerDetailEmptyEntries => 'अभी कोई प्रविष्टि नहीं है।';

  @override
  String get trackerDetailMenuEdit => 'बदलें';

  @override
  String get trackerDetailMenuDelete => 'मिटाएँ';

  @override
  String get trackerDetailDeleteDialogTitle => 'प्रविष्टि मिटाएँ?';

  @override
  String get trackerDetailDeleteDialogBody =>
      'इससे यह प्रविष्टि आपके माप से हट जाएगी।';

  @override
  String get trackerDetailButtonCancel => 'रद्द करें';

  @override
  String get trackerDetailButtonDelete => 'मिटाएँ';

  @override
  String get trackerDetailButtonSave => 'सहेजें';

  @override
  String get trackerDetailEntrySheetNewTitle => 'नई प्रविष्टि';

  @override
  String get trackerDetailEntrySheetEditTitle => 'प्रविष्टि बदलें';

  @override
  String get trackerDetailPickDate => 'तारीख चुनें';

  @override
  String get trackerDetailPickTime => 'समय चुनें';

  @override
  String get trackerDetailEntryDone => 'पूरा';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'मान ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'पाठ';

  @override
  String get trackerDetailEntryFieldValue => 'मान';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'मान ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'नोट (वैकल्पिक)';

  @override
  String get trackerDetailValueDone => 'पूरा';

  @override
  String get trackerDetailValueNotDone => 'नहीं किया';

  @override
  String get trackerDetailValueText => 'पाठ';

  @override
  String get trackerDetailTypeBoolean => 'हाँ/नहीं';

  @override
  String get trackerDetailTypeText => 'पाठ';

  @override
  String get trackerDetailTypeScale => 'मापनी';

  @override
  String get trackerDetailTypeNumeric => 'संख्या';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'संख्यात्मक ($unit)';
  }

  @override
  String get archiveTitle => 'संग्रह केंद्र';

  @override
  String get archiveActionCancel => 'रद्द करें';

  @override
  String get archiveActionSelect => 'चुनें';

  @override
  String get archiveSearchLabel => 'संग्रहीत श्रेणियाँ खोजें';

  @override
  String get archiveEmptyTitle => 'कोई संग्रहीत श्रेणी नहीं है';

  @override
  String get archiveEmptyMessage => 'संग्रहीत श्रेणियाँ यहाँ दिखेंगी।';

  @override
  String archiveArchivedOn(String date) {
    return '$date को संग्रहीत किया गया';
  }

  @override
  String get archiveMenuUnarchive => 'संग्रह से निकालें';

  @override
  String get archiveMenuDeletePermanently => 'स्थायी रूप से मिटाएँ';

  @override
  String archiveSelectedCount(int count) {
    return 'चुने गए: $count';
  }

  @override
  String get archiveBulkDelete => 'मिटाएँ';

  @override
  String archiveBulkUnarchive(int count) {
    return 'संग्रह से निकालें ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '\"$title\" को संग्रह से निकालें?';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'चुनी हुई श्रेणियों को संग्रह से निकालें?';

  @override
  String get archiveDialogCancel => 'रद्द करें';

  @override
  String get archiveDialogUnarchive => 'संग्रह से निकालें';

  @override
  String get archiveDialogDeletePermanently => 'स्थायी रूप से मिटाएँ';

  @override
  String archiveDeleteOneTitle(String title) {
    return '\"$title\" को स्थायी रूप से मिटाएँ?';
  }

  @override
  String get archiveDeleteOneBody =>
      'यह कार्रवाई वापस नहीं ली जा सकती। यह माप, इसकी प्रविष्टियाँ और योजनाएँ मिटा दी जाएँगी। क्लाउड से मिटाने के लिए कनेक्शन चाहिए और पुष्टि होने तक यह लंबित रहेगा।';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count श्रेणियाँ',
      one: '$count श्रेणी',
    );
    return '$_temp0 स्थायी रूप से मिटाएँ?';
  }

  @override
  String get archiveDeleteManyBody =>
      'यह कार्रवाई वापस नहीं ली जा सकती। ये माप, उनकी प्रविष्टियाँ और योजनाएँ मिटा दी जाएँगी। क्लाउड से मिटाने के लिए कनेक्शन चाहिए और पुष्टि होने तक यह लंबित रहेगा।';

  @override
  String get archiveRemotePending =>
      'क्लाउड से मिटाने की अभी पुष्टि नहीं हुई है। इंटरनेट से जुड़कर फिर कोशिश करें।';

  @override
  String get archiveDeletedLocally =>
      'इस डिवाइस से मिटा दिया गया। क्लाउड से मिटाना लंबित है।';

  @override
  String get archiveRemoteConfirmed => 'क्लाउड से मिटाने की पुष्टि हो गई।';

  @override
  String get archiveSelectionChanged =>
      'संग्रह बदल गया है। अपना चयन जाँचकर फिर कोशिश करें।';

  @override
  String get archiveSnackRestored => 'बहाल किया गया';

  @override
  String get archiveSnackDeleted => 'स्थायी रूप से मिटाया गया';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count श्रेणियाँ स्थायी रूप से मिटाई गईं',
      one: '$count श्रेणी स्थायी रूप से मिटाई गई',
    );
    return '$_temp0';
  }

  @override
  String get archiveDateToday => 'आज';

  @override
  String get archiveDateYesterday => 'कल';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 दिन पहले';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$day/$month/$year को';
  }

  @override
  String get exportTitle => 'एक्सपोर्ट करें';

  @override
  String get exportSectionFormat => 'फ़ॉर्मैट';

  @override
  String get exportSectionCategory => 'श्रेणी';

  @override
  String get exportSectionDateRange => 'तारीख की सीमा';

  @override
  String get exportSectionPreview => 'प्रीव्यू';

  @override
  String get exportAllCategories => 'सभी श्रेणियाँ';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (संग्रहीत)';
  }

  @override
  String get exportFieldCategory => 'श्रेणी';

  @override
  String get exportIncludeArchived => 'संग्रहीत श्रेणियाँ शामिल करें';

  @override
  String get exportRangeCustom => 'मनमुताबिक';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियाँ',
      one: '$count प्रविष्टि',
    );
    return 'निर्यात होगा: $_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'अमान्य होने पर छोड़ी गईं: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'अवधि: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'श्रेणी: $label';
  }

  @override
  String get exportButtonExport => 'फ़ाइल में निर्यात करें';

  @override
  String get exportButtonExporting => 'निर्यात हो रहा है...';

  @override
  String get exportLastPathTitle => 'पिछले निर्यात का पथ';

  @override
  String get exportCopyPath => 'पथ कॉपी करें';

  @override
  String get exportSnackPathCopied => 'पथ कॉपी हो गया';

  @override
  String get exportErrorTitle => 'निर्यात विफल रहा';

  @override
  String get exportSnackFailed => 'निर्यात विफल रहा';

  @override
  String get exportSnackDone => 'निर्यात हो गया';

  @override
  String get searchTitle => 'खोजें';

  @override
  String searchTabEntries(int count) {
    return 'प्रविष्टियाँ ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'श्रेणियाँ ($count)';
  }

  @override
  String get searchLoadingTitle => 'लोड हो रहा है';

  @override
  String get searchLoadingMessage => 'खोज तैयार हो रही है…';

  @override
  String get searchTypeToSearchTitle => 'खोजने के लिए लिखें';

  @override
  String get searchEntriesHint => 'नोट, मान या श्रेणी से प्रविष्टियाँ खोजें।';

  @override
  String get searchCategoriesHint => 'नाम से श्रेणियाँ खोजें।';

  @override
  String get searchNoResultsTitle => 'कोई नतीजा नहीं';

  @override
  String get searchNoResultsMessage => 'कुछ और खोजें।';

  @override
  String get searchAreasOffNote =>
      'मेमोरी की बंद श्रेणियों के रिकॉर्ड खोजे नहीं जाते।';

  @override
  String get searchAreasOffOpen => 'मेमोरी सेटिंग खोलें';

  @override
  String searchShowingLatest(int count) {
    return 'नवीनतम $count दिखा रहे हैं (और देखने के लिए खोज सटीक करें)';
  }

  @override
  String get searchFieldLabel => 'खोजें';

  @override
  String get searchFilterAll => 'सभी';

  @override
  String get searchFilterCustom => 'मनमुताबिक';

  @override
  String get searchIncludeArchived => 'संग्रहीत शामिल करें';

  @override
  String get searchFieldCategory => 'श्रेणी';

  @override
  String get searchAllCategories => 'सभी श्रेणियाँ';

  @override
  String get searchCategoryArchived => 'संग्रहीत';

  @override
  String get searchCategoryActive => 'सक्रिय';

  @override
  String get searchErrorTitle => 'खोज लोड नहीं हो सकी';

  @override
  String get healthLogsTitle => 'ऐप लॉग';

  @override
  String get healthLogsLoadingTitle => 'लॉग लोड हो रहे हैं';

  @override
  String get healthLogsLoadingMessage => 'हाल के ऐप लॉग लाए जा रहे हैं...';

  @override
  String get healthLogsErrorTitle => 'लॉग लोड नहीं हो सके';

  @override
  String get healthLogsRetry => 'फिर कोशिश करें';

  @override
  String get healthLogsFilterAll => 'सभी';

  @override
  String get healthLogsFilterError => 'त्रुटि';

  @override
  String get healthLogsFilterWarn => 'चेतावनी';

  @override
  String get healthLogsFilterInfo => 'जानकारी';

  @override
  String get healthLogsCopy => 'कॉपी करें';

  @override
  String get healthLogsExport => 'एक्सपोर्ट करें';

  @override
  String get healthLogsClear => 'साफ़ करें';

  @override
  String healthLogsShowingLatest(int count) {
    return 'नवीनतम $count दिखा रहे हैं';
  }

  @override
  String get healthLogsEmptyTitle => 'अभी कोई लॉग नहीं है';

  @override
  String get healthLogsEmptyMessage => 'ऐप लॉग यहाँ दिखेंगे।';

  @override
  String get healthLogsEmptyFilterTitle => 'इस फ़िल्टर के लिए कोई लॉग नहीं है';

  @override
  String get healthLogsEmptyFilterMessage => 'दूसरा फ़िल्टर आज़माएँ।';

  @override
  String get healthLogsSnackCopied => 'कॉपी हो गया';

  @override
  String get healthLogsExportUnsupported => 'निर्यात अभी समर्थित नहीं है';

  @override
  String healthLogsExportedTo(String path) {
    return '$path पर एक्सपोर्ट किया गया';
  }

  @override
  String get healthLogsExportFailed => 'निर्यात विफल रहा';

  @override
  String get healthLogsClearDialogTitle => 'सभी ऐप लॉग साफ़ करें?';

  @override
  String get healthLogsClearDialogBody =>
      'इससे सभी ऐप लॉग स्थायी रूप से हट जाएँगे।';

  @override
  String get healthLogsDialogCancel => 'रद्द करें';

  @override
  String get healthLogsDialogClear => 'साफ़ करें';

  @override
  String get healthLogsSnackCleared => 'लॉग साफ़ हो गए';

  @override
  String get calendarTitle => 'संग्रह';

  @override
  String get calendarEmptyDay => 'इस दिन की कोई प्रविष्टि नहीं है।';

  @override
  String get calendarUnknownLabel => 'अज्ञात';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'मासिक • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'पिछला';

  @override
  String get monthlyNextTooltip => 'आगे';

  @override
  String monthlyBestStreak(int count) {
    return 'सबसे लंबा सिलसिला: $count';
  }

  @override
  String get monthlyWeekdayMon => 'सोम';

  @override
  String get monthlyWeekdayTue => 'मंगल';

  @override
  String get monthlyWeekdayWed => 'बुध';

  @override
  String get monthlyWeekdayThu => 'गुरु';

  @override
  String get monthlyWeekdayFri => 'शुक्र';

  @override
  String get monthlyWeekdaySat => 'शनि';

  @override
  String get monthlyWeekdaySun => 'रवि';

  @override
  String monthlyDayDone(int done, int total) {
    return 'पूरा: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 मार्कर';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours घंटे',
      one: '$hours घंटा',
    );
    return '$_temp0';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 सप्ताह';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 दिन / सप्ताह';
  }

  @override
  String get templatesMetaFastCycle => 'तेज़ चक्र';

  @override
  String get templatesMetaSustainable => 'लंबे समय तक अपनाने योग्य';

  @override
  String get templatesMetaLowCarbGrams => '< 100 g कार्बोहाइड्रेट';

  @override
  String get templatesMetaMinuteRange => '45–60 मिनट';

  @override
  String get templatesMetaDaily => 'दैनिक';

  @override
  String get templatesDomainBloodwork => 'रक्त';

  @override
  String get templatesDomainBreathing => 'श्वसन';

  @override
  String get templatesDomainRoutine => 'दिनचर्या';

  @override
  String get templatesDomainDiet => 'आहार';

  @override
  String get templatesDomainWorkout => 'व्यायाम';

  @override
  String get templatesDomainSleep => 'नींद';

  @override
  String get templatesBreathingBoxTitle => 'बॉक्स ब्रीदिंग';

  @override
  String get templatesBreathingBoxTagline => 'संतुलन और एकाग्रता';

  @override
  String get templatesBreathing478Title => '4-7-8 तकनीक';

  @override
  String get templatesBreathing478Tagline => 'सोने से पहले शांति';

  @override
  String get templatesBreathingCoherentTitle => 'लयबद्ध श्वसन';

  @override
  String get templatesBreathingCoherentTagline => 'हृदय गति परिवर्तनशीलता';

  @override
  String get templatesBreathingTriangleTitle => 'त्रिकोण श्वसन';

  @override
  String get templatesBreathingTriangleTagline => 'आसान शुरुआत';

  @override
  String get templatesBreathingExtendedTitle => 'लंबे समय तक साँस छोड़ना';

  @override
  String get templatesBreathingExtendedTagline => 'पैरासिम्पैथेटिक सक्रियण';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'ऊर्जा और सहनक्षमता';

  @override
  String get templatesRoutineMorningTitle => 'सुबह की दिनचर्या';

  @override
  String get templatesRoutineMorningTagline => 'एक आदर्श दिन की शुरुआत';

  @override
  String get templatesRoutineEveningTitle => 'शाम की दिनचर्या';

  @override
  String get templatesRoutineEveningTagline => 'आराम और तैयारी';

  @override
  String get templatesRoutineDeepWorkTitle => 'गहन काम का समय';

  @override
  String get templatesRoutineDeepWorkTagline => '90 मिनट का एकाग्रता सत्र';

  @override
  String get templatesDietMediterraneanTitle => 'भूमध्यसागरीय आहार';

  @override
  String get templatesDietMediterraneanTagline => 'लंबे समय के लिए संतुलित';

  @override
  String get templatesDietLowCarbTitle => 'कम कार्बोहाइड्रेट';

  @override
  String get templatesDietLowCarbTagline => 'रक्त शर्करा नियंत्रण';

  @override
  String get templatesDietFasting168Title => 'आंतरायिक उपवास 16/8';

  @override
  String get templatesDietFasting168Tagline => 'चयापचय लचीलापन';

  @override
  String get templatesWorkoutPplTitle => 'पुश / पुल / पैर';

  @override
  String get templatesWorkoutPplTagline => 'पारंपरिक मांसपेशी वृद्धि';

  @override
  String get templatesWorkoutFullBodyTitle => 'पूरा शरीर';

  @override
  String get templatesWorkoutFullBodyTagline => 'शुरुआती स्तर';

  @override
  String get templatesWorkoutZone2Title => 'ज़ोन 2 कार्डियो';

  @override
  String get templatesWorkoutZone2Tagline => 'माइटोकॉन्ड्रिया की क्षमता';

  @override
  String get templatesSleepHygieneTitle => 'स्वस्थ नींद का प्रोटोकॉल';

  @override
  String get templatesSleepHygieneTagline => 'जैविक घड़ी को फिर व्यवस्थित करना';

  @override
  String get templatesSleepBlueLightTitle => 'नीली रोशनी कम करना';

  @override
  String get templatesSleepBlueLightTagline => 'मेलाटोनिन का संरक्षण';

  @override
  String get todayMoodTrendEmpty =>
      'अभी मनोदशा की कोई प्रविष्टि नहीं है। आज की मनोदशा दर्ज करके शुरू करें।';

  @override
  String get todayMoodSaveError => 'सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get todayMoodEmotionHappy => 'खुश';

  @override
  String get todayMoodEmotionPeaceful => 'शांत';

  @override
  String get todayMoodEmotionMotivated => 'प्रेरित';

  @override
  String get todayMoodEmotionWorried => 'चिंतित';

  @override
  String get todayMoodEmotionStressed => 'तनावग्रस्त';

  @override
  String get todayMoodEmotionTired => 'थका हुआ';

  @override
  String get todayMoodEmotionSad => 'उदास';

  @override
  String get todayMoodEmotionAngry => 'गुस्से में';

  @override
  String get todayMoodEmotionFocused => 'एकाग्र';

  @override
  String get todayMoodEmotionJoyful => 'आनंदित';

  @override
  String get todayMoodEmotionGrateful => 'आभारी';

  @override
  String get todayMoodEmotionAnxious => 'बेचैन';

  @override
  String get todayMoodTriggerWork => 'काम';

  @override
  String get todayMoodTriggerFamily => 'परिवार';

  @override
  String get todayMoodTriggerHealth => 'स्वास्थ्य';

  @override
  String get todayMoodTriggerMoney => 'पैसा';

  @override
  String get todayMoodTriggerRelationship => 'रिश्ता';

  @override
  String get todayMoodTriggerSleep => 'नींद';

  @override
  String get todayMoodTriggerOther => 'अन्य';

  @override
  String get lifeMeditationOutlineNote =>
      'यह कार्यक्रम की रूपरेखा है — ऊपर दिए चरण अपनी गति से पूरे करें।';

  @override
  String get financePortfolioEmptyTitle =>
      'आपने अभी कोई संपत्ति नहीं जोड़ी है।';

  @override
  String get financePortfolioEmptyBody =>
      'अपनी संपत्तियों का वर्तमान मूल्य दर्ज करें; आपकी कुल संपत्ति और उसका आवंटन यहाँ दिखेगा।';

  @override
  String get financePortfolioAddAssetButton => 'संपत्ति जोड़ें';

  @override
  String get financePortfolioFormAddTitle => 'संपत्ति जोड़ें';

  @override
  String get financePortfolioFormEditTitle => 'संपत्ति बदलें';

  @override
  String get financePortfolioFieldName => 'संपत्ति का नाम';

  @override
  String get financePortfolioFieldType => 'प्रकार (जैसे नकद, सोना, फ़ंड)';

  @override
  String get financePortfolioFieldValue => 'वर्तमान मूल्य';

  @override
  String get financeFormSaveButton => 'सहेजें';

  @override
  String get financeFormDeleteButton => 'मिटाएँ';

  @override
  String get financeAssetTypeOther => 'अन्य';

  @override
  String get financeBudgetEmptyTitle => 'आपने अभी कोई बजट नहीं जोड़ा है।';

  @override
  String get financeBudgetEmptyBody =>
      'हर श्रेणी के लिए मासिक सीमा तय करें; असली लेन-देन से आपके खर्च की गणना अपने आप होगी।';

  @override
  String get financeBudgetAddButton => 'बजट जोड़ें';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total बजट';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% इस्तेमाल हुआ';
  }

  @override
  String get financeBudgetFormAddTitle => 'बजट जोड़ें';

  @override
  String get financeBudgetFormEditTitle => 'बजट बदलें';

  @override
  String get financeBudgetFieldCategory => 'श्रेणी';

  @override
  String get financeBudgetFieldLimit => 'मासिक सीमा';

  @override
  String get financeGoalsEmptyTitle => 'आपने अभी कोई लक्ष्य नहीं जोड़ा है।';

  @override
  String get financeGoalsEmptyBody =>
      'बचत का लक्ष्य तय करें; हम आपकी प्रगति और पूरा होने के अनुमानित समय को ट्रैक करेंगे।';

  @override
  String get financeGoalsAddButton => 'लक्ष्य जोड़ें';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 सक्रिय लक्ष्य · औसत';
  }

  @override
  String get financeGoalsEtaCompleted => 'पूरा किया गया';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months महीने',
      one: '$months महीना',
    );
    return '~$_temp0 · $amount/महीना';
  }

  @override
  String get financeGoalsEtaNoContribution => 'मासिक योगदान तय नहीं है';

  @override
  String get financeGoalsFormAddTitle => 'लक्ष्य जोड़ें';

  @override
  String get financeGoalsFormEditTitle => 'लक्ष्य बदलें';

  @override
  String get financeGoalsFieldName => 'लक्ष्य का नाम';

  @override
  String get financeGoalsFieldTarget => 'लक्ष्य राशि';

  @override
  String get financeGoalsFieldCurrent => 'वर्तमान राशि';

  @override
  String get financeGoalsFieldMonthly => 'मासिक योगदान';

  @override
  String get financeSubsEmptyTitle => 'आपने अभी कोई सदस्यता नहीं जोड़ी है।';

  @override
  String get financeSubsEmptyBody =>
      'अपनी सक्रिय सदस्यताएँ जोड़ें; उनकी कुल मासिक लागत एक जगह देखें।';

  @override
  String get financeSubsAddSubscriptionButton => 'सदस्यता जोड़ें';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय सदस्यताएँ',
      one: '$count सक्रिय सदस्यता',
    );
    return '$_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ माह';

  @override
  String get financeSubsPerYear => '/ वर्ष';

  @override
  String get financeSubsFormAddTitle => 'सदस्यता जोड़ें';

  @override
  String get financeSubsFormEditTitle => 'सदस्यता बदलें';

  @override
  String get financeSubsFieldName => 'नाम';

  @override
  String get financeSubsFieldAmount => 'राशि';

  @override
  String get financeSubsFieldCategory => 'श्रेणी (जैसे मनोरंजन)';

  @override
  String get financeSubsPeriodMonthly => 'मासिक';

  @override
  String get financeSubsPeriodYearly => 'सालाना';

  @override
  String get diagnosticsTopBarLabel => 'सेटिंग · तकनीकी जाँच';

  @override
  String get diagnosticsTitle => 'तकनीकी जाँच';

  @override
  String get diagnosticsIntro =>
      'इस फ़ाइल में तकनीकी जानकारी और हाल के लॉग हैं; इसका इस्तेमाल समस्याएँ सुलझाने के लिए होता है।';

  @override
  String get diagnosticsGenerating => 'बनाया जा रहा है...';

  @override
  String get diagnosticsGenerateExport => 'बनाएँ और निर्यात करें';

  @override
  String get diagnosticsExportFailed => 'निर्यात विफल रहा';

  @override
  String get diagnosticsExportSuccess => 'तकनीकी जाँच की जानकारी निर्यात हो गई';

  @override
  String get diagnosticsLastGenerated => 'पिछली बार बनाया गया';

  @override
  String get diagnosticsCopyPath => 'पथ कॉपी करें';

  @override
  String get diagnosticsPathCopied => 'पथ कॉपी हो गया';

  @override
  String get aiJournalTitle => 'त्वरित प्रविष्टि';

  @override
  String get aiJournalInstruction =>
      'बताएँ कि आज आपने क्या किया और मैं उसे आपके लिए दर्ज कर दूँगा।';

  @override
  String get aiJournalHint =>
      'जैसे \"45 मिनट व्यायाम किया, चिकन सलाद खाया ~500cal, 2L पानी पिया, 30 मिनट गणित पढ़ा\"';

  @override
  String get aiJournalSubmitButton => 'विश्लेषण करके दर्ज करें';

  @override
  String get aiJournalStatusAnalyzing => 'विश्लेषण हो रहा है…';

  @override
  String get aiJournalStatusApplying => 'लागू किया जा रहा है…';

  @override
  String get aiJournalStatusCancelled => 'रद्द किया गया।';

  @override
  String get aiJournalNothingApplied =>
      'कुछ भी सहेजा नहीं जा सका — आपका लिखा हुआ अभी यहीं है। फिर कोशिश करें या खुद दर्ज करें।';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्रवाइयाँ लागू की गईं',
      one: '$count कार्रवाई लागू की गई',
    );
    return '$_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI चालू नहीं है। आपका लिखा हुआ सुरक्षित है; खुद प्रविष्टि करना उपलब्ध है।';

  @override
  String get healthNoTrainingYet =>
      'अभी कोई प्रशिक्षण दर्ज नहीं है। पहला सत्र दर्ज करने के लिए जोड़ें बटन इस्तेमाल करें।';

  @override
  String get healthNoBodyDataYet => 'अभी शरीर की संरचना का डेटा नहीं है।';

  @override
  String get healthNoNutritionYet =>
      'अभी पोषण दर्ज नहीं है। पहला भोजन दर्ज करने के लिए जोड़ें बटन इस्तेमाल करें।';

  @override
  String get healthNoMealsLogged => 'आज कोई भोजन दर्ज नहीं है।';

  @override
  String get healthBiologyTopBarLabel => 'स्वास्थ्य · जीवविज्ञान';

  @override
  String get healthNoVitalsYet =>
      'अभी कोई जीवन संकेत माप नहीं है। पहला माप दर्ज करने के लिए जोड़ें बटन इस्तेमाल करें।';

  @override
  String get healthNoBloodPanelYet => 'अभी कोई रक्त जाँच पैनल दर्ज नहीं है।';

  @override
  String get healthNoNutrientPanelYet =>
      'अभी कोई पोषक तत्व जाँच पैनल दर्ज नहीं है।';

  @override
  String get healthSupplementStackTitle => 'आज के सप्लीमेंट';

  @override
  String get archivedCatsTitle => 'संग्रहीत श्रेणियाँ';

  @override
  String get archivedCatsEmptyTitle => 'कोई संग्रहीत शीर्षक नहीं है';

  @override
  String get archivedCatsEmptyMessage =>
      'किसी श्रेणी को यहाँ देखने के लिए उसे संग्रहीत करें।';

  @override
  String get archivedCatsErrorTitle => 'संग्रहीत श्रेणियाँ लोड नहीं हो सकीं';

  @override
  String get archivedCatsErrorMessage => 'कृपया फिर कोशिश करें।';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'इकाई: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'संग्रह से निकालें';

  @override
  String get archivedCatsUnarchivedSnack => 'श्रेणी संग्रह से बहाल हुई';

  @override
  String get archivedCatsActionFailedSnack => 'कार्रवाई विफल रही';

  @override
  String get archivedCatsTypeBoolean => 'हाँ/नहीं';

  @override
  String get archivedCatsTypeText => 'पाठ';

  @override
  String get archivedCatsTypeScale => 'मापनी';

  @override
  String get archivedCatsTypeNumeric => 'संख्या';

  @override
  String get sysRecoverySecurityWarning => 'सुरक्षा चेतावनी';

  @override
  String get sysRecoveryDbFailed => 'डेटाबेस खोला नहीं जा सका।';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'ऐप अभी आपके डेटा की सुरक्षा कुंजी तक नहीं पहुँच पा रहा है। सुरक्षित स्टोरेज उपलब्ध होने पर फिर कोशिश करें या सहायता से संपर्क करें। स्थानीय डेटा रीसेट करने से कुंजी का एक्सेस वापस नहीं आएगा।';

  @override
  String get sysRecoveryTemporaryFault =>
      'आपका डेटा अब भी इस फ़ोन पर है। स्टोरेज खाली करें या थोड़ा इंतज़ार करें, फिर दोबारा कोशिश करें। समस्या बनी रहे, तो सहायता से संपर्क करें।';

  @override
  String get sysRecoveryResetUnfinished =>
      'रीसेट पूरा नहीं हुआ है। कुछ डेटा पहले ही मिट चुका हो सकता है। जारी रखने पर बाकी डेटा भी मिट जाएगा।';

  @override
  String get sysRecoveryFaultPersists =>
      'ऐप कई बार शुरू होने पर भी आपका डेटा नहीं खोल पाया। डेटा अब भी इस फ़ोन पर है। पहले फ़ोन को रीस्टार्ट करें, ऐप अपडेट करें और दोबारा कोशिश करें। इससे मदद न मिले, तो सहायता से संपर्क करें या रीसेट करके नई शुरुआत करें।';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'आपका डेटा अब भी इस फ़ोन पर है, लेकिन फ़ोन का बैकअप लेते या उसे बदलते समय उसकी सुरक्षा कुंजी उसके साथ नहीं आई।\n\nअपने पुराने फ़ोन पर ऐप अपडेट करें और सेटिंग्स में “$feature” से एक ट्रांसफ़र फ़ाइल बनाएँ। या इस फ़ोन को किसी एन्क्रिप्टेड कंप्यूटर बैकअप से फिर से सेट करें।\n\nअगर आपके पास पुराना फ़ोन अब नहीं है, तो यह डेटा खोला नहीं जा सकता। आप रीसेट करके नए सिरे से शुरू कर सकते हैं।';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'आपका डेटा अब भी इस फ़ोन पर है, लेकिन फ़ोन का बैकअप लेते या उसे बदलते समय उसकी सुरक्षा कुंजी उसके साथ नहीं आई।\n\nअपने पुराने फ़ोन पर ऐप अपडेट करें और सेटिंग्स में “$feature” से एक ट्रांसफ़र फ़ाइल बनाएँ।\n\nअगर आपके पास पुराना फ़ोन अब नहीं है, तो यह डेटा खोला नहीं जा सकता। आप रीसेट करके नए सिरे से शुरू कर सकते हैं।';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'रीसेट करने से इस फ़ोन का डेटा हमेशा के लिए मिट जाता है। इसे वापस नहीं किया जा सकता।';

  @override
  String get sysRecoveryRetry => 'फिर कोशिश करें';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'स्थानीय डेटा रीसेट करें (डेटा मिट जाएगा)';

  @override
  String get sysRecoveryResetTitle => 'सारा स्थानीय डेटा रीसेट करें?';

  @override
  String get sysRecoveryResetWarning =>
      'इससे आपका सारा स्थानीय स्वास्थ्य, वित्तीय और निजी डेटा स्थायी रूप से मिट जाएगा।';

  @override
  String get sysRecoveryResetIrreversible =>
      'यह कार्रवाई वापस नहीं ली जा सकती।';

  @override
  String get sysRecoveryCancel => 'रद्द करें';

  @override
  String get sysRecoveryResetEverything => 'सब कुछ रीसेट करें';

  @override
  String get sysRecoveryConfirmTitle => 'रीसेट की पुष्टि करें';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'पुष्टि के लिए कृपया \"$token\" लिखें:';
  }

  @override
  String get sysRecoveryConfirm => 'पुष्टि करें';

  @override
  String get safeRecoveryCriticalError => 'गंभीर त्रुटि';

  @override
  String get safeRecoveryHeadline => 'कुछ गड़बड़ हो गई।';

  @override
  String get safeRecoveryQuote =>
      '\"LifeOS सुरक्षित रूप से जारी नहीं रह सकता। ऐप फिर से शुरू करें।\"';

  @override
  String get safeRecoveryRestart => 'ऐप फिर से शुरू करें';

  @override
  String get safeRecoveryResetLocal => 'स्थानीय डेटा रीसेट करें';

  @override
  String get safeRecoveryResetDialogTitle => 'डेटा रीसेट करें?';

  @override
  String get safeRecoveryResetDialogBody =>
      'सारा स्थानीय डेटा मिट जाएगा। यह कार्रवाई वापस नहीं ली जा सकती।';

  @override
  String get safeRecoveryResetDialogCancel => 'रद्द करें';

  @override
  String get safeRecoveryResetDialogConfirm => 'रीसेट करें';

  @override
  String get backFabLabel => 'पीछे';

  @override
  String get dosedTagAdd => 'जोड़ें';

  @override
  String get aiConfirmReviewTitle => 'AI के नतीजे जाँचें';

  @override
  String get aiConfirmActionsTitle => 'कार्रवाइयों की पुष्टि करें';

  @override
  String aiConfirmConfidence(int percent) {
    return 'विश्वास स्तर: $percent%';
  }

  @override
  String get aiConfirmCancel => 'रद्द करें';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्रवाइयाँ लागू करें',
      one: '$count कार्रवाई लागू करें',
      zero: 'कार्रवाई लागू करें',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'अभी कोई सक्रिय लक्ष्य नहीं है। ऊपर अपना पहला लक्ष्य बनाएँ।';

  @override
  String get educationPomodoroFocusTip =>
      'अपने एकाग्रता समय को बचाएँ — इस सत्र में सबसे कठिन काम करें और ध्यान भटकाने वाली चीज़ें बाद के लिए रखें।';

  @override
  String get educationPomodoroFocusLabel => 'एकाग्रता सत्र';

  @override
  String get educationPomodoroBreakLabel => 'विराम';

  @override
  String get educationPomodoroSessionsEmpty =>
      'आज पढ़ाई का कोई रिकॉर्ड नहीं है।';

  @override
  String get educationPomodoroCourseLabel => 'विषय';

  @override
  String get educationPomodoroCoursePick => 'विषय चुनें';

  @override
  String get educationPomodoroNoCourses =>
      'पहले विषय जोड़ें, ताकि आपका एकाग्रता समय सहेजा जाए और विश्लेषण में दिखे।';

  @override
  String get educationPomodoroAddCourse => 'विषय जोड़ें';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पूरे किए गए एकाग्रता खंड सहेजे नहीं जा सके।',
      one: '$count पूरा किया गया एकाग्रता खंड सहेजा नहीं जा सका।',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'आज सहेजे गए';

  @override
  String get educationPomodoroStatusDone => 'पूरा';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hoursघं. $minutesमि.';
  }

  @override
  String get stressLevelOptimal => 'अनुकूल – तैयार';

  @override
  String get stressLevelLow => 'कम तनाव';

  @override
  String get stressLevelModerate => 'मध्यम भार';

  @override
  String get stressLevelHigh => 'अधिक दबाव';

  @override
  String get stressLevelOverreached => 'क्षमता से अधिक दबाव';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'आराम की हृदय गति';

  @override
  String get stressFactorSleepDebt => 'नींद की कमी';

  @override
  String get stressFactorTrainingLoad => 'प्रशिक्षण भार';

  @override
  String get stressFactorNasaTlx => 'व्यक्तिपरक (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'तैयार';

  @override
  String get recoveryLevelModerate => 'मध्यम';

  @override
  String get recoveryLevelFatigued => 'थकानग्रस्त';

  @override
  String get recoveryLevelRest => 'आराम';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV सामान्य स्तर से कम है, हल्का दिन रखने पर विचार करें';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV बहुत कम है, आराम को प्राथमिकता दें';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'आराम की हृदय गति $bpm bpm बढ़ी है';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'कल रात केवल $hoursघं. नींद';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'कुल $hoursघं. नींद की कमी';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'हाल में प्रशिक्षण भार अधिक रहा है, रिकवरी पर नज़र रखें';

  @override
  String get recoveryRecGood =>
      'रिकवरी अच्छी लग रही है, प्रशिक्षण के लिए तैयार';

  @override
  String get financeTodayNoTransactions => 'आज कोई लेन-देन नहीं है।';

  @override
  String get categoriesHeading => 'श्रेणियाँ';

  @override
  String get brainMoodSaveFailed => 'सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get brainMoodScaleVeryBad => 'बहुत खराब';

  @override
  String get brainMoodScaleBad => 'खराब';

  @override
  String get brainMoodScaleOkay => 'ठीक';

  @override
  String get brainMoodScaleGood => 'अच्छा';

  @override
  String get brainMoodScaleVeryGood => 'बहुत अच्छा';

  @override
  String get brainEnergyScaleVeryLow => 'बहुत कम';

  @override
  String get brainEnergyScaleLow => 'कम';

  @override
  String get brainEnergyScaleMedium => 'मध्यम';

  @override
  String get brainEnergyScaleHigh => 'ज़्यादा';

  @override
  String get brainEnergyScaleVeryHigh => 'बहुत अधिक';

  @override
  String get brainCycleSaveFailed => 'सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get brainCyclePhaseBlurbMenstrual => 'चक्र की शुरुआत। खुद को समय दें।';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'ऊर्जा बढ़ती है। नई चीज़ों के लिए अच्छा समय।';

  @override
  String get brainCyclePhaseBlurbOvulation => 'ऊर्जा सबसे अधिक होने की अवधि।';

  @override
  String get brainCyclePhaseBlurbLuteal =>
      'गति धीमी होने का चरण। आराम को प्राथमिकता दें।';

  @override
  String get brainCyclePhaseMenstrual => 'मासिक धर्म';

  @override
  String get brainCyclePhaseFollicular => 'फ़ॉलिक्युलर';

  @override
  String get brainCyclePhaseOvulation => 'अंडोत्सर्जन';

  @override
  String get brainCyclePhaseLuteal => 'ल्यूटियल';

  @override
  String get onboardingRecoAddFailed =>
      'जोड़ा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनचर्याएँ',
      one: '$count दिनचर्या',
    );
    return '✓ $_temp0 + 1 कार्यक्रम जोड़ा गया';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनचर्याएँ जोड़ी गईं',
      one: '$count दिनचर्या जोड़ी गई',
    );
    return '✓ $_temp0';
  }

  @override
  String get onboardingRecoProgramSleepReset7 =>
      '7 दिनों में नींद व्यवस्थित करें';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      '21 दिनों में सुबह की दिनचर्या व्यवस्थित करें';

  @override
  String get onboardingRecoProgramHabit66 => '66 दिनों में नई आदत';

  @override
  String get todayHydrationAddButton => 'जोड़ें';

  @override
  String get healthInsightSleepDebtTitle => 'नींद की जमा कमी';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'पिछले सप्ताह $hours घंटे की नींद की कमी मिली। AASM हर रात 7 या अधिक घंटे की सलाह देता है।';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'अगली कुछ रातों में 30–60 मिनट अतिरिक्त नींद का लक्ष्य रखें';

  @override
  String get healthInsightSleepDebtStep2 => 'सोने-जागने का समय नियमित रखें';

  @override
  String get healthInsightSleepDebtStep3 =>
      'सोने से 1 घंटा पहले स्क्रीन का इस्तेमाल सीमित करें';

  @override
  String get healthInsightLoadSpikeTitle => 'प्रशिक्षण भार में तेज़ बढ़ोतरी';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'पिछले सप्ताह की तुलना में साप्ताहिक प्रशिक्षण भार $percent% बढ़ा। भार तेज़ी से बढ़ने पर चोट का जोखिम बढ़ सकता है।';
  }

  @override
  String get healthInsightLoadSpikeStep1 =>
      'हल्के सत्र या सक्रिय रिकवरी के दिन पर विचार करें';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'असामान्य थकान या जोड़ों की परेशानी पर नज़र रखें';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'प्रशिक्षण भार धीरे-धीरे प्रति सप्ताह 10–15% बढ़ाएँ';

  @override
  String get healthInsightStressHighTitle => 'बढ़ा हुआ तनाव मिला';

  @override
  String healthInsightStressHighReason(int score) {
    return 'आपका तनाव स्कोर $score/100 है।';
  }

  @override
  String get healthInsightStressHighStep1 => '5 मिनट का श्वसन अभ्यास आज़माएँ';

  @override
  String get healthInsightStressHighStep2 => 'संभव हो तो बाहर थोड़ी देर टहलें';

  @override
  String get healthInsightStressHighStep3 =>
      'जागरूकता के लिए तनाव के कारण दर्ज करने पर विचार करें';

  @override
  String get healthInsightNutritionTitle => 'पोषण लक्ष्य से दूर';

  @override
  String healthInsightNutritionReason(int score) {
    return 'आपका पोषण अनुपालन स्कोर $score/100 है।';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'अपने कैलोरी और मैक्रो लक्ष्य जाँचें';

  @override
  String get healthInsightNutritionStep2 =>
      'अगले 2–3 दिनों के भोजन की योजना पहले बनाएँ';

  @override
  String get healthInsightNutritionStep3 =>
      'ट्रैक करना मुश्किल हो तो पहले प्रोटीन के सेवन पर ध्यान दें';

  @override
  String get healthInsightCardioTitle => 'हृदय और चयापचय के माप';

  @override
  String get healthInsightCardioReason =>
      'कुछ हृदय और चयापचय संकेतक सामान्य सीमा से बाहर हैं।';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'आपका औसत रक्तचाप $systolic/$diastolic mmHg सामान्य सीमा से बाहर है।';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'आपका HbA1c $value सामान्य सीमा से बाहर है।';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'आपका औसत रक्तचाप $systolic/$diastolic mmHg और आपका HbA1c $hba1c सामान्य सीमा से बाहर हैं।';
  }

  @override
  String get healthInsightCardioStep1 =>
      'इन रुझानों पर अपने स्वास्थ्य सेवा प्रदाता से बात करें';

  @override
  String get healthInsightCardioStep2 => 'नियमित निगरानी जारी रखें';

  @override
  String get healthInsightCardioDisclaimer =>
      'यह चिकित्सकीय निदान नहीं है। चिकित्सकीय व्याख्या के लिए स्वास्थ्य पेशेवर से सलाह लें।';

  @override
  String get healthInsightSystemStrainTitleHigh => 'शरीर पर अधिक दबाव';

  @override
  String get healthInsightSystemStrainTitleElevated => 'शरीर पर बढ़ा हुआ दबाव';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'संयुक्त दबाव स्कोर: $score/100। $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'तनाव के कई संकेत मिले।';

  @override
  String get healthInsightSystemStrainStep1 =>
      'आज रात 8 या अधिक घंटे की नींद को प्राथमिकता दें';

  @override
  String get healthInsightSystemStrainStep2 =>
      'आराम या सक्रिय रिकवरी का दिन रखने पर विचार करें';

  @override
  String get healthInsightSystemStrainStep3 =>
      'कैफ़ीन और उत्तेजक पदार्थों का सेवन कम करें';

  @override
  String get healthInsightAutonomicTitle => 'सिम्पैथेटिक गतिविधि बढ़ी हुई है';

  @override
  String get healthInsightAutonomicStep1 =>
      'गहरी साँस या बॉक्स ब्रीदिंग का अभ्यास करें (4-7-8 क्रम)';

  @override
  String get healthInsightAutonomicStep2 =>
      'कुछ समय के लिए अधिक तीव्रता वाला प्रशिक्षण सीमित करें';

  @override
  String get healthInsightAutonomicStep3 =>
      'पैरासिम्पैथेटिक सक्रियण पर ध्यान दें: प्रकृति में टहलना, ध्यान';

  @override
  String get healthInsightCardioRiskTitle =>
      'हृदय और चयापचय का जोखिम बढ़ा हुआ है';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'जोखिम स्कोर: $score/100। $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => 'जोखिम के कई कारक मिले।';

  @override
  String get healthInsightCardioRiskStep1 =>
      'जोखिम की स्थिति पर अपने स्वास्थ्य सेवा प्रदाता से बात करें';

  @override
  String get healthInsightCardioRiskStep2 =>
      'बदले जा सकने वाले कारकों पर ध्यान दें: व्यायाम, आहार, तनाव प्रबंधन';

  @override
  String get healthInsightCrpSpikeTitle => 'सूजन में तेज़ बढ़ोतरी मिली';

  @override
  String get healthInsightCrpSpikeStep1 =>
      'लक्षणों पर नज़र रखें और किसी भी बीमारी को दर्ज करें';

  @override
  String get healthInsightCrpSpikeStep2 =>
      'पर्याप्त आराम और रिकवरी सुनिश्चित करें';

  @override
  String get healthInsightCrpSpikeStep3 =>
      '2–4 सप्ताह में दोबारा CRP जाँच पर विचार करें';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जाँचों का समय हो गया है',
      one: '$count जाँच का समय हो गया है',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपकी $count निवारक जाँचों का समय तय करने की ज़रूरत हो सकती है।',
      one: 'आपकी $count निवारक जाँच का समय तय करने की ज़रूरत हो सकती है।',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'स्वास्थ्य समयरेखा में अपनी जाँचों का कार्यक्रम देखें';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'लंबित जाँचों का समय अपने प्रदाता के साथ तय करें';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'सामान्य जागरूकता के अनुस्मारक। जाँच का वास्तविक कार्यक्रम आपका प्रदाता तय करता है।';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'स्कोर: $score/100।';
  }

  @override
  String get healthInsightFitnessLowTitle => 'फ़िटनेस पर ध्यान चाहिए';

  @override
  String get healthInsightFitnessModerateTitle => 'फ़िटनेस बेहतर हो सकती है';

  @override
  String get healthInsightStrengthLowTitle => 'ताकत पर ध्यान चाहिए';

  @override
  String get healthInsightStrengthModerateTitle => 'ताकत बेहतर हो सकती है';

  @override
  String get healthInsightSleepLowTitle => 'नींद पर ध्यान चाहिए';

  @override
  String get healthInsightSleepModerateTitle => 'नींद बेहतर हो सकती है';

  @override
  String get healthInsightNutritionLowTitle => 'पोषण पर ध्यान चाहिए';

  @override
  String get healthInsightNutritionModerateTitle => 'पोषण बेहतर हो सकता है';

  @override
  String get healthInsightStressLowTitle => 'तनाव पर ध्यान चाहिए';

  @override
  String get healthInsightStressModerateTitle =>
      'तनाव की स्थिति बेहतर हो सकती है';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'हृदय और चयापचय पर ध्यान चाहिए';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'हृदय और चयापचय की स्थिति बेहतर हो सकती है';

  @override
  String get healthInsightFitnessActionStep1 =>
      'प्रति सप्ताह 150 या अधिक मिनट मध्यम गतिविधि का लक्ष्य रखें (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      '10 मिनट के पैदल सत्रों से शुरू करके धीरे-धीरे बढ़ाएँ';

  @override
  String get healthInsightStrengthActionStep1 =>
      'प्रति सप्ताह 2 या अधिक दिन शक्ति प्रशिक्षण का लक्ष्य रखें (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'प्रमुख मांसपेशी समूहों के लिए कई जोड़ इस्तेमाल करने वाली गतिविधियों पर ध्यान दें';

  @override
  String get healthInsightSleepActionStep1 =>
      'हर रात 7 या अधिक घंटे का लक्ष्य रखें (AASM)';

  @override
  String get healthInsightSleepActionStep2 => 'सोने-जागने का समय नियमित रखें';

  @override
  String get healthInsightNutritionActionStep1 =>
      'बेहतर ट्रैकिंग के लिए भोजन नियमित रूप से दर्ज करें';

  @override
  String get healthInsightNutritionActionStep2 =>
      'पहले प्रोटीन लक्ष्य पूरे करने पर ध्यान दें';

  @override
  String get healthInsightStressActionStep1 =>
      'अपने हाल के तनाव रिकॉर्ड जाँचें';

  @override
  String get healthInsightStressActionStep2 =>
      'हर दिन 5 मिनट श्वसन अभ्यास या ध्यान आज़माएँ';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'नियमित निगरानी जारी रखें';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'व्याख्या के लिए स्वास्थ्य सेवा प्रदाता से सलाह लें';

  @override
  String get screeningAnnualCheckupTitle => 'वार्षिक स्वास्थ्य जाँच';

  @override
  String get screeningAnnualCheckupRationale =>
      'सभी वयस्कों के लिए हर साल सुझाई जाती है।';

  @override
  String get screeningBloodPanelTitle => 'वार्षिक रक्त जाँच पैनल';

  @override
  String get screeningBloodPanelRationale =>
      'सामान्य स्तर ट्रैक करने के लिए हर साल व्यापक रक्त जाँच।';

  @override
  String get screeningDentalTitle => 'दाँतों की जाँच';

  @override
  String get screeningDentalRationale =>
      'मुँह के स्वास्थ्य के लिए हर 6 महीने में सुझाई जाती है।';

  @override
  String get screeningEyeExamTitle => 'आँखों की जाँच';

  @override
  String get screeningEyeExamRationale =>
      'हर 1–2 साल में आँखों की जाँच सुझाई जाती है।';

  @override
  String get screeningEyeExamRationaleSenior =>
      '60 या अधिक उम्र के वयस्कों के लिए हर साल आँखों की जाँच सुझाई जाती है।';

  @override
  String get screeningBloodPressureTitle => 'रक्तचाप की जाँच';

  @override
  String get screeningBloodPressureRationale =>
      'सभी वयस्कों के लिए नियमित BP निगरानी सुझाई जाती है।';

  @override
  String get screeningLipidPanelTitle => 'लिपिड पैनल';

  @override
  String get screeningLipidPanelRationale =>
      '40 से कम उम्र के वयस्कों के लिए हर 4–6 साल में लिपिड जाँच।';

  @override
  String get screeningLipidPanelRationaleSenior =>
      '40 या अधिक उम्र के वयस्कों के लिए हर साल लिपिड जाँच सुझाई जाती है।';

  @override
  String get screeningDiabetesTitle => 'मधुमेह जाँच (HbA1c/खाली पेट ग्लूकोज़)';

  @override
  String get screeningDiabetesRationale =>
      '35 या अधिक उम्र के वयस्कों के लिए हर 3 साल में मधुमेह जाँच सुझाई जाती है।';

  @override
  String get screeningColonTitle => 'कोलोरेक्टल कैंसर जाँच';

  @override
  String get screeningColonRationale =>
      '45 साल की उम्र से कोलोरेक्टल जाँच शुरू करने की सलाह दी जाती है।';

  @override
  String get screeningSkinTitle => 'त्वचा कैंसर जाँच';

  @override
  String get screeningSkinRationale => 'हर साल त्वचा की जाँच सुझाई जाती है।';

  @override
  String get healthAnalyticsEmpty =>
      'विश्लेषण के लिए अभी पर्याप्त स्वास्थ्य डेटा नहीं है। गतिविधि, नींद और पोषण दर्ज करना शुरू करने पर आपके डेटा पर आधारित जानकारी यहाँ दिखेगी।';

  @override
  String get genericError => 'कुछ गड़बड़ हो गई। कृपया फिर कोशिश करें।';

  @override
  String get paywallUpgradeCta => 'अपग्रेड करें';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'मासिक सारांश';

  @override
  String get paywallLabelHealthAnalytics => 'स्वास्थ्य विश्लेषण';

  @override
  String get paywallLabelEducationAnalytics => 'शिक्षा विश्लेषण';

  @override
  String get appShellOfflineBanner =>
      'ऑफ़लाइन — आपके बदलाव स्थानीय रूप से सहेजे जा रहे हैं';

  @override
  String get paywallLabelAiJournal => 'AI डायरी';

  @override
  String get lifeJournalSaveFailed =>
      'सहेजा नहीं जा सका — आपका लिखा हुआ बॉक्स में मौजूद है, फिर कोशिश करें।';

  @override
  String get paywallLabelTrackers => 'माप';

  @override
  String get paywallLabelCrossDomain => 'अलग-अलग क्षेत्रों की संयुक्त जानकारी';

  @override
  String get paywallLabelZReport => 'Z-रिपोर्ट';

  @override
  String unitMinutesShort(String value) {
    return '$value मिनट';
  }

  @override
  String get unitHourShort => 'घं.';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target मिनट';
  }

  @override
  String unitDaysShort(String value) {
    return '$value दिन';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hoursघं. $minutesमि.';
  }

  @override
  String get routineTypeAvoidLabel => 'छोड़ें';

  @override
  String get bloodCategoryHematology => 'रक्तविज्ञान';

  @override
  String get bloodCategoryMetabolic => 'चयापचय';

  @override
  String get bloodCategoryLipid => 'लिपिड';

  @override
  String get bloodCategoryLiver => 'यकृत';

  @override
  String get bloodCategoryKidney => 'गुर्दा';

  @override
  String get bloodCategoryThyroid => 'थायरॉइड';

  @override
  String get bloodCategoryHormone => 'हार्मोन';

  @override
  String get bloodCategoryVitamin => 'विटामिन';

  @override
  String get bloodCategoryMineral => 'खनिज';

  @override
  String get bloodCategoryInflammation => 'सूजन';

  @override
  String get bloodCategoryCardiac => 'हृदय';

  @override
  String get meditationLevelBeginner => 'शुरुआती';

  @override
  String get meditationLevelIntermediate => 'मध्यवर्ती';

  @override
  String get meditationLevelAdvanced => 'उन्नत';

  @override
  String get meditationProg1Title => '7 दिनों की सचेतनता';

  @override
  String get meditationProg1Style => 'सचेतनता';

  @override
  String get meditationProg1Duration => '7 दिन × 10 मिनट';

  @override
  String get meditationProg1Desc =>
      'साँस पर लौटना, शरीर का अवलोकन और वर्तमान क्षण पर ध्यान देना।';

  @override
  String get meditationProg1S1 => 'दिन 1 — सिर्फ़ साँस लेना (10 मिनट)';

  @override
  String get meditationProg1S2 => 'दिन 2 — शरीर का अवलोकन (10 मिनट)';

  @override
  String get meditationProg1S3 => 'दिन 3 — विचारों का अवलोकन (12 मिनट)';

  @override
  String get meditationProg1S4 =>
      'दिन 4 — ध्वनियों के प्रति जागरूकता (10 मिनट)';

  @override
  String get meditationProg1S5 => 'दिन 5 — चलते हुए ध्यान (15 मिनट)';

  @override
  String get meditationProg1S6 => 'दिन 6 — खुली जागरूकता (15 मिनट)';

  @override
  String get meditationProg1S7 => 'दिन 7 — कृतज्ञता + संकल्प (12 मिनट)';

  @override
  String get meditationProg2Title => 'मैत्री ध्यान (Metta)';

  @override
  String get meditationProg2Style => 'प्रेमपूर्ण करुणा';

  @override
  String get meditationProg2Duration => '14 दिन × 12 मिनट';

  @override
  String get meditationProg2Desc =>
      'पहले अपने लिए, फिर प्रियजनों के लिए, फिर सभी के लिए करुणा भेजना।';

  @override
  String get meditationProg2S1 => 'सप्ताह 1 — अपने लिए प्रेम';

  @override
  String get meditationProg2S2 =>
      'सप्ताह 2 — प्रियजनों, अजनबियों और सभी के लिए';

  @override
  String get meditationProg3Title => 'श्वसन अभ्यास कार्यक्रम';

  @override
  String get meditationProg3Style => 'प्राणायाम';

  @override
  String get meditationProg3Duration => '21 दिन × 15 मिनट';

  @override
  String get meditationProg3Desc =>
      '4-7-8, बॉक्स ब्रीदिंग और बारी-बारी से नासिका से साँस लेने की तकनीकें।';

  @override
  String get meditationProg3S1 => 'सप्ताह 1 — 4-7-8 श्वसन';

  @override
  String get meditationProg3S2 => 'सप्ताह 2 — बॉक्स ब्रीदिंग (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'सप्ताह 3 — नाड़ी शोधन (बारी-बारी से नासिका से श्वसन)';

  @override
  String get meditationProg4Title => 'नींद के लिए ध्यान';

  @override
  String get meditationProg4Style => 'योग निद्रा';

  @override
  String get meditationProg4Duration => 'लचीला × 20 मिनट';

  @override
  String get meditationProg4Desc =>
      'बिस्तर पर पूरे शरीर को आराम देना और नींद में उतरना।';

  @override
  String get meditationProg4S1 => 'शरीर का अवलोकन (20 मिनट)';

  @override
  String get meditationProg4S2 => 'योग निद्रा में ध्यान का क्रम (20 मिनट)';

  @override
  String get meditationProg4S3 => 'गिनती + साँस (15 मिनट)';

  @override
  String get meditationProg5Title => 'एकाग्रता बढ़ाना';

  @override
  String get meditationProg5Style => 'एकाग्रता';

  @override
  String get meditationProg5Duration => '30 दिन × 12 मिनट';

  @override
  String get meditationProg5Desc => 'एक बिंदु पर एकाग्रता और लगातार ध्यान।';

  @override
  String get meditationProg5S1 => 'सप्ताह 1 — मोमबत्ती की लौ को देखना';

  @override
  String get meditationProg5S2 => 'सप्ताह 2 — मंत्र दोहराना';

  @override
  String get meditationProg5S3 => 'सप्ताह 3 — गिनती (1–10)';

  @override
  String get meditationProg5S4 => 'सप्ताह 4 — खुला ध्यान';

  @override
  String get meditationProg6Title => 'विपश्यना (अंतर्दृष्टि)';

  @override
  String get meditationProg6Style => 'अंतर्दृष्टि';

  @override
  String get meditationProg6Duration => '60 दिन × 30 मिनट';

  @override
  String get meditationProg6Desc =>
      'विचारों और भावनाओं की क्षणभंगुर प्रकृति का अवलोकन।';

  @override
  String get meditationProg6S1 => 'महीना 1 — आनापान (साँस की जागरूकता)';

  @override
  String get meditationProg6S2 => 'महीना 2 — विपश्यना (शारीरिक संवेदनाएँ)';

  @override
  String legalLastUpdated(String date) {
    return 'पिछला अपडेट: $date';
  }

  @override
  String get legalPrivacyTitle => 'गोपनीयता नीति';

  @override
  String get legalPrivacyUpdatedDate => '30 दिसंबर 2026';

  @override
  String get legalPrivacyContact =>
      'डेटा मिटाने, स्थानांतरित करने या आपत्ति संबंधी अनुरोधों के लिए: support@yulalab.com — GDPR/KVKK के तहत 30 दिनों में उत्तर दिया जाता है।';

  @override
  String get legalPrivacyS1Heading => '1. हम कौन-सा डेटा एकत्र करते हैं';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS मुख्य रूप से आपके स्वास्थ्य, वित्त, शिक्षा और जीवन के डेटा को आपके डिवाइस पर संसाधित करता है। खाता बनाने पर आपका ईमेल पता और प्रमाणीकरण रिकॉर्ड Supabase में संग्रहीत होते हैं। इंस्टॉलेशन और सिंक टकरावों में अंतर करने के लिए ऐप एक बेतरतीब ढंग से बनाया गया डिवाइस पहचानकर्ता इस्तेमाल करता है।';

  @override
  String get legalPrivacyS1P2 => 'एकत्र किया जा सकने वाला डेटा:';

  @override
  String get legalPrivacyS1P3 => '• खाता: ईमेल, हैश किया गया पासवर्ड';

  @override
  String get legalPrivacyS1P4 =>
      '• स्वास्थ्य: नींद, व्यायाम, पोषण, दवाओं और जीवन संकेतों के वे रिकॉर्ड जो आप खुद दर्ज करते हैं। आपकी अनुमति से LifeOS, Apple Health / Health Connect से केवल कदम, नींद और व्यायाम का डेटा पढ़ता है; मासिक धर्म के दिन केवल तभी पढ़े जाते हैं जब आप चक्र ट्रैकिंग में अलग से अनुमति दें। LifeOS इन ऐप्स में कुछ नहीं लिखता।';

  @override
  String get legalPrivacyS1P5 =>
      '• वित्त: लेन-देन, बजट, लक्ष्य और सदस्यता रिकॉर्ड';

  @override
  String get legalPrivacyS1P6 =>
      '• जीवन: आदतें, डायरी, कृतज्ञता, भविष्य की कल्पना';

  @override
  String get legalPrivacyS1P7 =>
      '• निदान: Sentry त्रुटि रिपोर्ट केवल तभी भेजी जाती हैं जब आप स्पष्ट रूप से क्रैश रिपोर्टिंग चालू करते हैं। भेजने से पहले उपयोगकर्ता और ईमेल फ़ील्ड हटा दिए जाते हैं; डिवाइस, ऑपरेटिंग सिस्टम और त्रुटि का तकनीकी संदर्भ रह सकता है।';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: ऑनलाइन टेक्स्ट प्रोसेसिंग के हर अनुरोध के लिए अलग अनुमति चाहिए। अनुमति में चुना हुआ टेक्स्ट, कोई स्थानीय संदर्भ तारीख, प्रदाता और मॉडल दिखते हैं। क्लाउड सिंक की सहमति AI के साथ साझा करने की अनुमति नहीं देती।';

  @override
  String get legalPrivacyS1P9 =>
      '• तकनीकी पहचानकर्ता: बेतरतीब ढंग से बनाया गया डिवाइस पहचानकर्ता, ऐप संस्करण और सिंक स्थिति की जानकारी';

  @override
  String get legalPrivacyS2Heading => '2. डेटा का भंडारण';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS रिकॉर्ड को स्थानीय ऐप स्टोरेज में रखता है। सुरक्षा प्लेटफ़ॉर्म और स्टोरेज के प्रकार पर निर्भर करती है; ब्रेन सेटिंग में वर्तमान स्टोरेज स्थिति दिखती है। वैकल्पिक क्लाउड सिंक आपके चालू करने तक बंद रहता है।';

  @override
  String get legalPrivacyS2P2 =>
      'स्पष्ट रूप से क्लाउड सिंक चालू करने पर समर्थित ट्रैकर सामग्री, डिवाइस पहचानकर्ता और टाइमस्टैम्प Supabase को भेजे जाते हैं। एक्सेस खाता पहचान और Row Level Security से सीमित है; किसी ऑनलाइन सिस्टम के लिए एक्सेस या उपलब्धता की पूर्ण गारंटी नहीं दी जाती।';

  @override
  String get legalPrivacyS3Heading => '3. तृतीय-पक्ष सेवाएँ';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (खाता + वैकल्पिक सिंक): ईमेल और प्रमाणीकरण रिकॉर्ड को संसाधित करता है; सिंक चालू होने पर समर्थित ट्रैकर सामग्री और तकनीकी सिंक फ़ील्ड भी।';

  @override
  String get legalPrivacyS3P2 =>
      '• ऑनलाइन AI वैकल्पिक है और हर अनुरोध में ठीक उसी टेक्स्ट के लिए अलग अनुमति चाहिए। AI के बिना भी खुद रिकॉर्ड दर्ज किए जा सकते हैं।';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (वैकल्पिक निदान): केवल आपके स्पष्ट रूप से क्रैश रिपोर्टिंग चालू करने पर त्रुटि और प्रदर्शन इवेंट भेज सकता है। अपने आप सत्र ट्रैक करना बंद है; उपयोगकर्ता और ईमेल फ़ील्ड हटा दिए जाते हैं, जबकि तकनीकी संदर्भ रह सकता है।';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: सदस्यता प्रबंधन।';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: केवल आपकी अनुमति से डेटा पढ़ते हैं।';

  @override
  String get legalPrivacyS4Heading => '4. AI द्वारा डेटा का इस्तेमाल';

  @override
  String get legalPrivacyS4P1 =>
      'ऑनलाइन AI उपलब्ध होने पर अनुमोदित टेक्स्ट, प्रमाणित LifeOS गेटवे से अनुमति में बताए गए प्रदाता तक जाता है। केवल चुना हुआ टेक्स्ट और ज़रूरी संदर्भ तारीख भेजी जाती है; सहेजे हुए रिकॉर्ड, ऑडियो और फ़ोटो अपने आप नहीं जोड़े जाते। एक्सेस और उपयोग नियंत्रण के लिए गेटवे अनुरोध पहचानकर्ता, खाता/सत्र पहचानकर्ता, कोटा टाइमस्टैम्प और टोकन/लागत काउंटर रखता है; मूल प्रॉम्प्ट और मॉडल के जवाब उसके कोटा लेजर में संग्रहीत नहीं होते। प्रदाता की प्रोसेसिंग उसकी लागू शर्तों के अधीन है। स्थानीय रूप से खुद रिकॉर्ड दर्ज करने के लिए AI या क्लाउड सिंक ज़रूरी नहीं है।';

  @override
  String get legalPrivacyS5Heading => '5. आपके GDPR / KVKK अधिकार';

  @override
  String get legalPrivacyS5P1 => 'GDPR और KVKK के तहत आपको ये अधिकार हैं:';

  @override
  String get legalPrivacyS5P2 =>
      '• अपना डेटा देखें और उसकी प्रति माँगें (मैं → निर्यात)';

  @override
  String get legalPrivacyS5P3 => '• अपना डेटा सुधारें';

  @override
  String get legalPrivacyS5P4 =>
      '• अपना खाता और डेटा मिटाने का अनुरोध करें (सेटिंग → खाता → मेरा खाता हमेशा के लिए मिटाएँ या वेब पर दिए मिटाने के चरण)। स्थानीय नतीजा दूरस्थ रूप से मिटाने का प्रमाण नहीं है; अलग पुष्टि का इंतज़ार करें। संचालन या कानून की ज़रूरत के अनुसार मिटाने की रसीदें, सेवा त्रुटि लॉग, सुरक्षा या ऑडिट रिकॉर्ड और स्टोर बिलिंग इतिहास रखा जा सकता है।';

  @override
  String get legalPrivacyS5P5 => '• प्रोसेसिंग पर आपत्ति करें';

  @override
  String get legalPrivacyS5P6 =>
      '• अपना डेटा दूसरी सेवा में ले जाएँ (JSON निर्यात)';

  @override
  String get legalPrivacyS6Heading => '6. बच्चों की गोपनीयता';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS केवल वयस्कों के लिए है। इसे इस्तेमाल करने के लिए आपकी उम्र 18 साल या उससे ज़्यादा होनी चाहिए।';

  @override
  String get legalPrivacyS7Heading => '7. बदलाव';

  @override
  String get legalPrivacyS7P1 =>
      'इस नीति में बदलाव होने पर हम ऐप में सूचना भेजेंगे। महत्वपूर्ण बदलावों के लिए हम आपकी सहमति फिर माँगेंगे।';

  @override
  String get legalTermsTitle => 'सेवा की शर्तें';

  @override
  String get legalTermsUpdatedDate => '20 अक्टूबर 2026';

  @override
  String get legalTermsContact =>
      'कानूनी सवालों और शिकायतों के लिए: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. सेवा का विवरण';

  @override
  String get legalTermsS1P1 =>
      'LifeOS जीवन प्रबंधन का निजी सिस्टम है जो एक ऐप में आपके स्वास्थ्य, वित्त, शिक्षा, जीवन और वाहन के डेटा को ट्रैक करने में मदद करता है। यह केवल जानकारी के लिए है — यह चिकित्सा, वित्तीय या कानूनी सलाह नहीं है।';

  @override
  String get legalTermsS2Heading => '2. खाते की ज़िम्मेदारी';

  @override
  String get legalTermsS2P1 =>
      'अपने खाते की सुरक्षा आपकी ज़िम्मेदारी है। अपना पासवर्ड गोपनीय रखें। खाते का बिना अनुमति इस्तेमाल होने पर हमें जल्द से जल्द बताएँ।';

  @override
  String get legalTermsS3Heading => '3. सदस्यताएँ और शुल्क';

  @override
  String get legalTermsS3P1 =>
      'LifeOS की मुख्य सुविधाएँ मुफ़्त हैं। उपलब्ध योजनाओं के नाम, बिलिंग अवधि, कीमतें और बिक्री की उपलब्धता वही हैं जो खरीद के समय आधिकारिक App Store या Google Play खरीद स्क्रीन पर दिखाई जाती हैं। बहाली या माइग्रेशन के लिए पुरानी खरीद भी पहचानी जा सकती है; यह दस्तावेज़ किसी खास योजना का प्रस्ताव नहीं है।';

  @override
  String get legalTermsS3P2 =>
      'आपके स्टोर में दिखाई गई कीमत, बिलिंग अवधि और नवीनीकरण की शर्तों के अनुसार सदस्यताएँ अपने आप नवीनीकृत होती हैं। अगली बिलिंग तारीख से पहले उसी स्टोर की शर्तों के अनुसार नवीनीकरण प्रबंधित या रद्द करें। LifeOS अनइंस्टॉल करने या अपना LifeOS खाता मिटाने से स्टोर की सदस्यता अपने आप रद्द नहीं होती।';

  @override
  String get legalTermsS3P3 =>
      'सदस्यता प्रबंधित करने या रिफ़ंड माँगने के लिए वही स्टोर इस्तेमाल करें जहाँ खरीद की थी। Apple: https://support.apple.com/118428 और https://support.apple.com/118223। Google Play: https://support.google.com/googleplay/answer/7018481 और https://support.google.com/googleplay/answer/2479637। रिफ़ंड की पात्रता और रद्द करने के नियम देश या क्षेत्र के अनुसार अलग होते हैं। आपके अनिवार्य वैधानिक अधिकार प्रभावित नहीं होते।';

  @override
  String get legalTermsS4Heading => '4. निषिद्ध इस्तेमाल';

  @override
  String get legalTermsS4P1 => 'इन कामों के लिए LifeOS का इस्तेमाल निषिद्ध है:';

  @override
  String get legalTermsS4P2 => '• गैरकानूनी गतिविधियाँ';

  @override
  String get legalTermsS4P3 => '• दूसरे उपयोगकर्ताओं के डेटा तक अनधिकृत पहुँच';

  @override
  String get legalTermsS4P4 => '• सेवा की रिवर्स इंजीनियरिंग';

  @override
  String get legalTermsS4P5 =>
      '• स्पैम, नकली खाते बनाना, स्वचालित डेटा स्क्रैपिंग';

  @override
  String get legalTermsS5Heading => '5. चिकित्सा / वित्तीय अस्वीकरण';

  @override
  String get legalTermsS5P1 =>
      'LifeOS के स्वास्थ्य सुझाव और AI जानकारी केवल जानकारी देने के लिए हैं। स्वास्थ्य समस्याओं के लिए अपने डॉक्टर और वित्तीय निर्णयों के लिए वित्तीय सलाहकार से सलाह लें।';

  @override
  String get legalTermsS6Heading => '6. देयता की सीमा';

  @override
  String get legalTermsS6P1 =>
      'LifeOS \"जैसा है\" के आधार पर उपलब्ध है। इसके बिना रुकावट या त्रुटि-मुक्त चलने की गारंटी नहीं है। डेटा खोने या प्रत्यक्ष अथवा अप्रत्यक्ष नुकसान के लिए हम देयता स्वीकार नहीं करते — नियमित बैकअप सुझाए जाते हैं।';

  @override
  String get legalTermsS7Heading => '7. समाप्ति';

  @override
  String get legalTermsS7P1 =>
      'इन शर्तों का उल्लंघन करने पर हम आपका खाता निलंबित या बंद करने का अधिकार रखते हैं। आप भी कभी भी अपना खाता मिटा सकते हैं (सेटिंग → खाता → मेरा खाता हमेशा के लिए मिटाएँ)।';

  @override
  String get legalTermsS8Heading => '8. लागू कानून';

  @override
  String get legalTermsS8P1 =>
      'ये शर्तें Türkiye गणराज्य के कानूनों के अधीन हैं। विवाद इस्तांबुल की अदालतों के अधिकार क्षेत्र में आते हैं।';

  @override
  String get routerMissingDateParam => 'तारीख का पैरामीटर मौजूद नहीं है';

  @override
  String get routerMissingTrackerId => 'माप ID मौजूद नहीं है';

  @override
  String get routerMissingTaskId => 'काम की ID मौजूद नहीं है';

  @override
  String get routerNotFoundTitle => 'पेज नहीं मिला';

  @override
  String routerNotFoundMessage(String location) {
    return 'आप जो खोज रहे थे, वह हमें नहीं मिला।\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'होम पर जाएँ';

  @override
  String get homeDomainAssets => 'संपत्तियाँ';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count संपत्तियाँ',
      one: '$count संपत्ति',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count का समय हो गया',
      one: '$count का समय हो गया',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'संपत्तियाँ';

  @override
  String get assetsEmpty =>
      'अभी कोई संपत्ति नहीं है। अपनी पहली संपत्ति जोड़ें — वाहन, उपकरण या कोई भी चीज़ जिसे आप ट्रैक करना चाहते हैं।';

  @override
  String get assetsEmptyCta => 'संपत्ति जोड़ें';

  @override
  String get assetsKindVehicle => 'वाहन';

  @override
  String get assetsKindAppliance => 'उपकरण';

  @override
  String get assetsKindElectronics => 'इलेक्ट्रॉनिक्स';

  @override
  String get assetsKindOther => 'अन्य';

  @override
  String get assetsFuelGasoline => 'पेट्रोल';

  @override
  String get assetsFuelDiesel => 'डीज़ल';

  @override
  String get assetsFuelHybrid => 'हाइब्रिड';

  @override
  String get assetsFuelEv => 'इलेक्ट्रिक (EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'अन्य';

  @override
  String get assetsFieldName => 'नाम';

  @override
  String get assetsFieldPurchaseDate => 'खरीद की तारीख (वैकल्पिक)';

  @override
  String get assetsFieldPurchaseCost => 'खरीद की लागत (वैकल्पिक)';

  @override
  String get assetsFieldWarrantyUntil => 'वारंटी की अंतिम तारीख (वैकल्पिक)';

  @override
  String get assetsFieldInsuranceRenewal => 'बीमा नवीनीकरण (वैकल्पिक)';

  @override
  String get assetsFieldSerialNo => 'सीरियल नंबर (वैकल्पिक)';

  @override
  String get assetsFieldMake => 'निर्माता';

  @override
  String get assetsFieldModel => 'मॉडल';

  @override
  String get assetsFieldModelYear => 'मॉडल वर्ष';

  @override
  String get assetsFieldMileage => 'चला हुआ फ़ासला (km)';

  @override
  String get assetsSectionVehicleDetails => 'वाहन का विवरण';

  @override
  String get assetsSave => 'सहेजें';

  @override
  String get assetsFormAddTitle => 'संपत्ति जोड़ें';

  @override
  String get assetsFormEditTitle => 'संपत्ति बदलें';

  @override
  String get assetsValidationNameRequired => 'नाम ज़रूरी है';

  @override
  String get assetsEditButton => 'बदलें';

  @override
  String get assetsSectionReminders => 'अनुस्मारक';

  @override
  String get assetsSectionRecords => 'रिकॉर्ड';

  @override
  String get assetsReminderKindOilChange => 'तेल बदलना';

  @override
  String get assetsReminderKindInspection => 'निरीक्षण';

  @override
  String get assetsReminderKindTireSeasonal => 'मौसमी टायर';

  @override
  String get assetsReminderKindBattery12v => '12V बैटरी';

  @override
  String get assetsReminderKindBrakeFluid => 'ब्रेक फ़्लूइड';

  @override
  String get assetsReminderKindService => 'सर्विस';

  @override
  String get assetsReminderKindCustom => 'अनुस्मारक';

  @override
  String get assetsReminderWarranty => 'वारंटी समाप्त होने वाली है';

  @override
  String get assetsReminderInsurance => 'बीमा नवीनीकरण';

  @override
  String get assetsDueBadge => 'समय हो गया';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन में',
      one: '$days दिन में',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km बाकी',
      one: '$km km बाकी',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'रखरखाव का कार्यक्रम बनाएँ';

  @override
  String get assetsApplyTemplatesSub =>
      'इस वाहन के ईंधन के प्रकार के आधार पर सामान्य अनुस्मारक जोड़ता है (तेल बदलना, टायर, निरीक्षण…)।';

  @override
  String get assetsApplyTemplatesDone =>
      'रखरखाव अनुस्मारक तय हो गए — तारीख पास आने पर वे यहाँ दिखेंगे।';

  @override
  String get assetsRemindersEmpty => 'अभी कोई अनुस्मारक नहीं है।';

  @override
  String get assetsRecordsEmpty => 'अभी कोई रिकॉर्ड नहीं है।';

  @override
  String get assetsRecordAdd => 'रिकॉर्ड जोड़ें';

  @override
  String get assetsRecordTypeService => 'सर्विस';

  @override
  String get assetsRecordTypeFuel => 'ईंधन';

  @override
  String get assetsRecordTypeCharge => 'चार्ज';

  @override
  String get assetsRecordTypeInsurance => 'बीमा';

  @override
  String get assetsRecordTypeTax => 'कर';

  @override
  String get assetsRecordTypeRepair => 'मरम्मत';

  @override
  String get assetsRecordTypeInspection => 'निरीक्षण';

  @override
  String get assetsRecordTypeOther => 'अन्य';

  @override
  String get assetsRecordFieldAmount => 'राशि (वैकल्पिक)';

  @override
  String get assetsRecordFieldDate => 'तारीख';

  @override
  String get assetsRecordFieldOdometer => 'ओडोमीटर (km, वैकल्पिक)';

  @override
  String get assetsRecordFieldEnergy => 'ऊर्जा (kWh, वैकल्पिक)';

  @override
  String get assetsRecordFieldNote => 'नोट (वैकल्पिक)';

  @override
  String get assetsDeleteConfirmTitle => 'संपत्ति मिटाएँ?';

  @override
  String get assetsDeleteConfirmBody =>
      'इसके रिकॉर्ड और अनुस्मारक भी मिट जाएँगे। यह वापस नहीं लिया जा सकता।';

  @override
  String get assetsDeleteConfirmConfirm => 'मिटाएँ';

  @override
  String get assetsDeleteConfirmCancel => 'रद्द करें';

  @override
  String get assetsRecordDeleteConfirmTitle => 'रिकॉर्ड मिटाएँ?';

  @override
  String get assetsRecordDeleteConfirmBody => 'यह वापस नहीं लिया जा सकता।';

  @override
  String get assetsMileageUpdate => 'चला हुआ फ़ासला अपडेट करें';

  @override
  String get assetsMileageUpdateField => 'वर्तमान चला हुआ फ़ासला (km)';

  @override
  String get assetsRecordFinanceToggle =>
      'वित्त में भी खर्च के रूप में दर्ज करें';

  @override
  String get assetsRecordFinanceSnack =>
      'रिकॉर्ड जुड़ गया · वित्त में दर्ज हो गया';

  @override
  String get assetsRecordBridgedTag => 'वित्त में';

  @override
  String get assetsDueNotifTitle => 'आपकी एक संपत्ति की तारीख पास आ रही है';

  @override
  String get assetsDueNotifBody =>
      'उसके अनुस्मारक देखें — आपकी अनुमति के बिना कुछ दर्ज नहीं होता।';

  @override
  String get importTitle => 'डेटा आयात करें';

  @override
  String get importIntro =>
      'आपका डेटा आपका है। किसी दूसरे ऐप से निर्यात की गई फ़ाइल लाएँ — LifeOS में कुछ भी जुड़ने से पहले आप हर पंक्ति देखेंगे और मंज़ूर करेंगे।';

  @override
  String get importSupportedFormats =>
      'समर्थित फ़ॉर्मैट: Fuelio · Drivvo · Daylio · Loop Habit Tracker · सामान्य CSV';

  @override
  String get importPickFile => 'फ़ाइल चुनें';

  @override
  String get importDrivvoUnsupported =>
      'हम इस Drivvo फ़ाइल के प्रकार की पुष्टि नहीं कर पाए — इसे हमारे साथ साझा करें, हम इसके लिए समर्थन जोड़ेंगे।';

  @override
  String get importGenericPreviewTitle => 'पहली 5 पंक्तियाँ';

  @override
  String get importHasHeader => 'पहली पंक्ति शीर्षक है';

  @override
  String get importColumnDate => 'तारीख *';

  @override
  String get importColumnAmount => 'राशि *';

  @override
  String get importColumnType => 'प्रकार';

  @override
  String get importColumnCategory => 'श्रेणी';

  @override
  String get importColumnNote => 'नोट';

  @override
  String get importColumnNone => 'कोई नहीं';

  @override
  String importColumnGeneric(int index) {
    return 'कॉलम $index';
  }

  @override
  String get importPreviewButton => 'प्रीव्यू';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read पंक्तियाँ पढ़ीं',
      one: '$read पंक्ति पढ़ी',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors त्रुटियाँ',
      one: '$errors त्रुटि',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'पंक्ति $line: $reason';
  }

  @override
  String get importReasonBadDate => 'तारीख पढ़ी नहीं जा सकी';

  @override
  String get importReasonBadNumber => 'संख्या पढ़ी नहीं जा सकी';

  @override
  String get importReasonMissingField => 'एक ज़रूरी फ़ील्ड मौजूद नहीं है';

  @override
  String get importReasonUnknownMood => 'मनोदशा का लेबल पहचाना नहीं गया';

  @override
  String get importReasonEmptyRow => 'खाली पंक्ति';

  @override
  String get importReasonTooFewColumns => 'पर्याप्त कॉलम नहीं हैं';

  @override
  String get importWarnMultiVehicle =>
      'इस फ़ाइल में एक से अधिक वाहन हैं — केवल पहले वाहन के रिकॉर्ड पढ़े गए।';

  @override
  String importFormatDetected(String format) {
    return 'फ़ॉर्मैट: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'सामान्य CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'लक्षित वाहन';

  @override
  String get importTargetVehicleMissing =>
      'पहले संपत्तियों में वाहन जोड़ें — ईंधन और लागत वाली पंक्तियों के लिए लक्ष्य चाहिए।';

  @override
  String get importTargetVehicleMissingCta => 'संपत्तियों पर जाएँ';

  @override
  String get importTargetHabitsTitle => 'आदतों का मिलान';

  @override
  String get importSkipHabit => 'छोड़ें';

  @override
  String get importIncludeDuplicates => 'दोहराई गई पंक्तियाँ भी जोड़ें';

  @override
  String get importIncludeDuplicatesWarn =>
      'दोहराई गई पंक्तियाँ भी लिखी जाएँगी — रोज़ के कुल मान बढ़ सकते हैं।';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '$apply लिखनी हैं · $duplicate दोहराई गई · $noTarget बिना लक्ष्य';
  }

  @override
  String get importDecisionApply => 'लागू करें';

  @override
  String get importDecisionDuplicate => 'दोहराई गई';

  @override
  String get importDecisionNoTarget => 'कोई लक्ष्य नहीं';

  @override
  String get importApplyCta => 'आयात करें';

  @override
  String get importResultTitle => 'आयात पूरा हुआ';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written लिखीं',
      one: '$written लिखी',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: '$duplicates दोहराई गई पंक्तियाँ छोड़ीं',
      one: '$duplicates दोहराई गई पंक्ति छोड़ी',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: '$noTarget बिना लक्ष्य की पंक्तियाँ छोड़ीं',
      one: '$noTarget बिना लक्ष्य की पंक्ति छोड़ी',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts लिखे गए';
  }

  @override
  String get importKindFinanceExpense => 'खर्च';

  @override
  String get importKindFinanceIncome => 'आय की प्रविष्टियाँ';

  @override
  String get importKindMood => 'मनोदशा की प्रविष्टियाँ';

  @override
  String get importKindFuelRecord => 'ईंधन रिकॉर्ड';

  @override
  String get importKindCostRecord => 'खर्च रिकॉर्ड';

  @override
  String get importKindHabitCheck => 'आदत पूरी होने के रिकॉर्ड';

  @override
  String get importDoneCta => 'पूरा';

  @override
  String get importRestartCta => 'दूसरी फ़ाइल आयात करें';

  @override
  String get settingsRowImportTitle => 'डेटा आयात करें';

  @override
  String get settingsRowImportSub =>
      'Fuelio, Daylio, Loop या CSV फ़ाइल से डेटा लाएँ';

  @override
  String get yourDataNoLockIn =>
      'आपका डेटा आपका है: कभी भी निर्यात करें या किसी दूसरे ऐप से लाएँ।';

  @override
  String get exportNoLockInIntro =>
      'कोई बंधन नहीं: यहाँ से निर्यात किया गया सब कुछ आप अपने पास रख सकते हैं।';

  @override
  String get importMoodMapTitle => 'अपनी मनोदशा के लेबल मिलाएँ';

  @override
  String get importMoodMapSub =>
      'इस फ़ाइल में मनोदशा के ऐसे निजी लेबल हैं जिन्हें हम अपने आप नहीं पहचानते। हर एक को किसी स्तर से मिलाएँ या छोड़ दें।';

  @override
  String get importMoodMapSkip => 'छोड़ें';

  @override
  String get importMoodLevel1 => '1 बहुत खराब';

  @override
  String get importMoodLevel2 => '2 खराब';

  @override
  String get importMoodLevel3 => '3 सामान्य';

  @override
  String get importMoodLevel4 => '4 अच्छा';

  @override
  String get importMoodLevel5 => '5 शानदार';

  @override
  String get importMoodMapContinue => 'जारी रखें';

  @override
  String get importDecimalSep => 'दशमलव विभाजक';

  @override
  String get importDecimalSepAuto => 'स्वचालित';

  @override
  String get importDecimalSepDot => 'बिंदु (1234.56)';

  @override
  String get importDecimalSepComma => 'अल्पविराम (1234,56)';

  @override
  String get importReasonAmbiguousNumber =>
      'संख्या अस्पष्ट है — दशमलव विभाजक चुनें';

  @override
  String get importWarnMultiMood =>
      'कुछ दिनों में मनोदशा की एक से अधिक प्रविष्टियाँ थीं — फ़ाइल की केवल अंतिम प्रविष्टि रखी गई।';

  @override
  String get coursesTitle => 'पाठ्यक्रम';

  @override
  String get coursesEmpty =>
      'अभी कोई पाठ्यक्रम नहीं है। अपना पहला जोड़ें — स्कूल, ऑनलाइन पाठ्यक्रम या वह किताब जिसे आप पढ़ रहे हैं।';

  @override
  String get coursesEmptyCta => 'पाठ्यक्रम जोड़ें';

  @override
  String get booksAddCta => 'किताब जोड़ें';

  @override
  String get booksEditTitle => 'किताब बदलें';

  @override
  String get courseFormAddTitle => 'पाठ्यक्रम जोड़ें';

  @override
  String get courseFormEditTitle => 'पाठ्यक्रम बदलें';

  @override
  String get courseFormFieldName => 'नाम';

  @override
  String get courseFormFieldPlatform => 'प्लेटफ़ॉर्म (वैकल्पिक)';

  @override
  String get courseFormFieldStartDate => 'शुरुआत की तारीख';

  @override
  String get courseFormFieldEndDate => 'समाप्ति की तारीख (वैकल्पिक)';

  @override
  String get courseFormFieldProgress => 'प्रगति (%)';

  @override
  String get courseFormFieldCertificateUrl => 'प्रमाणपत्र URL (वैकल्पिक)';

  @override
  String get courseFormSave => 'सहेजें';

  @override
  String get courseFormValidationNameRequired => 'नाम ज़रूरी है';

  @override
  String get courseFormValidationCertificateUrl =>
      'सही लिंक दर्ज करें (http:// या https:// से शुरू होने वाला)';

  @override
  String get courseFormValidationEndDate =>
      'समाप्ति की तारीख शुरुआत से पहले नहीं हो सकती';

  @override
  String get courseTypeSchool => 'स्कूल';

  @override
  String get courseTypeOnline => 'ऑनलाइन';

  @override
  String get courseTypeSelfStudy => 'स्वाध्याय';

  @override
  String get courseTypeBook => 'किताब';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => 'प्रमाणपत्र खोलें';

  @override
  String get coursesDeleteConfirmTitle => 'पाठ्यक्रम मिटाएँ?';

  @override
  String get coursesDeleteAlso =>
      'इससे पढ़ाई के रिकॉर्ड और साप्ताहिक लक्ष्य भी मिट जाएँगे।';

  @override
  String get coursesDeleteConfirmBody => 'यह वापस नहीं लिया जा सकता।';

  @override
  String get coursesDeleteConfirmConfirm => 'मिटाएँ';

  @override
  String get coursesDeleteConfirmCancel => 'रद्द करें';

  @override
  String get daySummaryPrefix => 'आज:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाठ',
      one: '$count पाठ',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनचर्याएँ',
      one: '$count दिनचर्या',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count व्यायाम',
      one: '$count व्यायाम',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'हम आपकी सदस्यता की पुष्टि नहीं कर पाए';

  @override
  String get entitlementRepairBody =>
      'हम आपके खाते के लिए इस सदस्यता को सत्यापित नहीं कर पाए। खरीद के समय इस्तेमाल किए गए LifeOS खाते में साइन इन करके फिर कोशिश करें। समस्या बनी रहे तो सहायता से संपर्क करें।';

  @override
  String get entitlementRepairAction => 'सत्यापन फिर आज़माएँ';

  @override
  String get entitlementRepairBusy => 'सत्यापन हो रहा है…';

  @override
  String get providerKeysTitle => 'प्रदाता कुंजियाँ';

  @override
  String get providerKeysSubtitle =>
      'डिवाइस पर सुरक्षित प्रदाता एक्सेस प्रबंधित करें';

  @override
  String get providerStateNotConfigured => 'कॉन्फ़िगर नहीं किया गया';

  @override
  String get providerStateStoredUnverified => 'बिना सत्यापन सहेजी गई';

  @override
  String get providerStateActiveVerified => 'सक्रिय और सत्यापित';

  @override
  String get providerStateAccessDisabled => 'एक्सेस बंद है';

  @override
  String get providerStateStorageUnavailable => 'स्टोरेज उपलब्ध नहीं है';

  @override
  String get providerKeyFieldLabel => 'प्रदाता कुंजी';

  @override
  String get providerSaveUnverified => 'बिना सत्यापन सहेजें';

  @override
  String get providerVerify => 'सत्यापित करें';

  @override
  String get providerRemoveKey => 'कुंजी हटाएँ';

  @override
  String get providerKeyRemoved => 'कुंजी हटा दी गई';

  @override
  String get providerKeyRemovalIncomplete =>
      'प्रदाता एक्सेस बंद है; सुरक्षित रूप से हटाना अधूरा है';

  @override
  String get v6AppearanceTitle => 'दिखावट';

  @override
  String get v6ReduceGlass => 'पारदर्शिता कम करें';

  @override
  String get v6ReduceGlassHelp =>
      'आसानी से पढ़ने के लिए अपारदर्शी सतहें इस्तेमाल करें।';

  @override
  String get v6ReduceMotion => 'गतिशील प्रभाव कम करें';

  @override
  String get v6AppearanceSaveFailed =>
      'पसंद सहेजी नहीं जा सकी। फिर कोशिश करें।';

  @override
  String get v6DailyFlow => 'दैनिक प्रवाह';

  @override
  String get v6Mood => 'मनोदशा';

  @override
  String v6OpenArea(String area) {
    return '$area के साधन';
  }

  @override
  String v6AddRecord(String area) {
    return '$area में रिकॉर्ड जोड़ें';
  }

  @override
  String get v6RecordsUnavailable => 'रिकॉर्ड लोड नहीं हो सके';

  @override
  String get v6TodayRecords => 'आज के रिकॉर्ड';

  @override
  String get v6Pending => 'जिन अनुस्मारकों का समय हो गया';

  @override
  String get v6JournalFocus => 'नोट जोड़ें';

  @override
  String get v6Tasks => 'काम';

  @override
  String get v6Inventory => 'सामान सूची';

  @override
  String get v6Study => 'पढ़ाई';

  @override
  String get v6NoRecords => 'अभी कोई रिकॉर्ड नहीं है';

  @override
  String get nightBootPreparing => 'आपका कार्यक्षेत्र तैयार हो रहा है…';

  @override
  String get nightBootMigrating => 'स्थानीय डेटा अपडेट हो रहा है…';

  @override
  String get nightBootMigrationHint => 'इसमें कुछ सेकंड लग सकते हैं।';

  @override
  String get nightBootSecurity => 'सुरक्षित स्टोरेज तैयार हो रहा है…';

  @override
  String get nightBootKeepOpen => 'कृपया LifeOS खुला रखें।';

  @override
  String get todayCaptureUncertain =>
      'कुछ प्रविष्टियाँ सहेजी गई हो सकती हैं। सुधारी गई प्रविष्टि दर्ज करने से पहले अपने रिकॉर्ड जाँचें। यह मसौदा दोबारा नहीं भेजा जाएगा।';

  @override
  String get todayCaptureBeforeWriteError =>
      'पुष्टि नहीं खुल सकी। कुछ भी सहेजा नहीं गया; आपका मसौदा फिर कोशिश करने के लिए तैयार है।';

  @override
  String get brainZReportPreviewTitle => 'सहेजने से पहले जाँचें';

  @override
  String get brainZReportPreviewBody =>
      'कुछ भी सहेजा नहीं गया है। मात्राएँ जाँचें और सहेजने के लिए नए माप चुनें। पुराने माप और आज की प्रविष्टियाँ नहीं बदलेंगी।';

  @override
  String get brainZReportAlreadyRecorded =>
      'इस दिन का माप पहले से दर्ज है। वह सुरक्षित रखा गया है और दोबारा नहीं जोड़ा जाएगा।';

  @override
  String get brainZReportRejected =>
      'कुछ मापों की इकाइयाँ समर्थित नहीं हैं या डेटा में टकराव है, इसलिए उन्हें छोड़ दिया गया। मूल प्रविष्टि में उन्हें जाँचें।';

  @override
  String get brainZReportConfirmSelected => 'चुने गए माप सहेजें';

  @override
  String get brainZReportDiscardPreview => 'पूर्वावलोकन छोड़ें';

  @override
  String get brainZReportUndoSaved => 'यह सहेजना वापस लें';

  @override
  String get brainZReportUndoScope =>
      'इस स्क्रीन के खुले रहने तक आप यह सहेजना वापस ले सकते हैं, बशर्ते रिकॉर्ड बदले न हों।';

  @override
  String get brainZReportReviewFailed =>
      'सहेजना या वापस लेना पूरा नहीं हो सका। मौजूदा डेटा सुरक्षित रखा गया। फिर जाँचें; रिकॉर्ड बदले हों तो उनकी मूल प्रविष्टि में जाँचें।';

  @override
  String get brainZReportSaveUndone =>
      'यह सहेजना वापस ले लिया गया। आपके पुराने रिकॉर्ड नहीं बदले।';

  @override
  String get aiGatewayTitle => 'ऑनलाइन AI';

  @override
  String get aiGatewayDescription =>
      'ऑनलाइन AI में हर टेक्स्ट के लिए अलग अनुमति ली जाती है। AI प्रदाता को केवल वही टेक्स्ट भेजा जाता है जिसकी आप अनुमति देते हैं; AI इस्तेमाल न करने पर कुछ भी साझा नहीं होता। रोज़ की सीमा और उपलब्धता सर्वर नियंत्रित करता है। AI के बिना भी खुद रिकॉर्ड दर्ज कर सकते हैं।';

  @override
  String get aiGatewayStatusAvailable => 'ऑनलाइन AI उपलब्ध है।';

  @override
  String get aiGatewayStatusUnavailable => 'ऑनलाइन AI अभी उपलब्ध नहीं है।';

  @override
  String get aiGatewayUnavailable =>
      'AI उपलब्ध नहीं है या आपके सत्र पर ध्यान देने की ज़रूरत है। आपका लिखा हुआ रखा गया है। आप खुद प्रविष्टि कर सकते हैं।';

  @override
  String get aiGatewayPaused =>
      'AI हमारी ओर से कुछ समय के लिए रुका हुआ है। आपका टेक्स्ट रखा गया है और कुछ भी गिना नहीं गया। आप मैन्युअल प्रविष्टि का उपयोग कर सकते हैं।';

  @override
  String get aiGatewayLimit =>
      'AI इस्तेमाल की सीमा पूरी हो गई। आपका लिखा हुआ रखा गया है। खुद प्रविष्टि करना उपलब्ध है।';

  @override
  String get aiShareTitle => 'यह टेक्स्ट AI के साथ साझा करें?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'यह टेक्स्ट LifeOS के सर्वर के ज़रिए $provider (मॉडल: $model) को भेजा जाएगा, ताकि इसे ऐसे रिकॉर्ड में बदला जा सके जिन्हें आप जाँच सकें, या आपके सवाल का जवाब दिया जा सके। टेक्स्ट में आपकी लिखी स्वास्थ्य या अन्य संवेदनशील निजी जानकारी हो सकती है, और इसे संयुक्त राज्य अमेरिका भेजकर वहीं प्रोसेस किया जाएगा। कोई अन्य रिकॉर्ड, ऑडियो या फ़ोटो नहीं जोड़ा जाता। LifeOS टेक्स्ट या AI का जवाब अपने सर्वर पर नहीं रखता; Anthropic इन्हें अपनी व्यावसायिक शर्तों के अनुसार रखता है। Anthropic की व्यावसायिक शर्तों के अनुसार, इनका इस्तेमाल मॉडल को प्रशिक्षित करने के लिए नहीं किया जाता। भेजने के बाद टेक्स्ट वापस नहीं लिया जा सकता। रोज़ की सीमा: $limit AI अनुरोध। नीचे दिया टेक्स्ट जाँचें।';
  }

  @override
  String get aiShareSend => 'मैं सहमत हूँ, भेजें';

  @override
  String get aiShareConsentLabel =>
      'मैं स्पष्ट रूप से सहमति देता/देती हूँ कि इस अनुरोध के लिए यह टेक्स्ट, किसी भी स्वास्थ्य जानकारी सहित, अमेरिका में Anthropic द्वारा प्रोसेस किया जाए।';

  @override
  String get aiSharePrivacyLink => 'गोपनीयता नीति';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (अमेरिका)';

  @override
  String get aiAnswerQuestionOnly =>
      'केवल आपके सवाल पर आधारित। आपका सहेजा हुआ इतिहास साझा नहीं किया गया।';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'इस उत्तर में दी गई राशियाँ आपके रिकॉर्ड से नहीं हैं और गलत हो सकती हैं। अपने डेटा के लिए “अपने रिकॉर्ड से पूछें” का उपयोग करें।';

  @override
  String get aiGatewayReviewRequired =>
      'पिछले AI नतीजे की स्थिति अज्ञात है। आपका लिखा हुआ रखा गया है। आप लगभग दस मिनट बाद नया AI अनुरोध भेज सकते हैं। आप अभी भी खुद रिकॉर्ड जोड़ सकते हैं।';

  @override
  String get aiGatewayNotRetryable =>
      'इस पाठ के पिछले नतीजे की स्थिति अज्ञात है, इसलिए इसे अभी फिर नहीं भेजा जा सकता। आपका पाठ सुरक्षित रखा गया है। लगभग दस मिनट बाद फिर कोशिश करें या रिकॉर्ड हाथ से जोड़ें।';

  @override
  String get aiGatewayModelRefused =>
      'AI ने इस अनुरोध का जवाब नहीं दिया। आपका लिखा हुआ रखा गया है।';

  @override
  String get aiGatewayModelOutputInvalid =>
      'AI का जवाब इस्तेमाल करने लायक नहीं था। आपका लिखा हुआ रखा गया है; आप बाद में फिर कोशिश कर सकते हैं।';

  @override
  String get supportSummaryTitle => 'सहायता सारांश';

  @override
  String get supportSummaryDescription =>
      'कॉपी करने से पहले सारांश देखें। इसमें ऐप और बिल्ड का संस्करण, ऑपरेटिंग सिस्टम, बनने का UTC समय, डेटा स्कीमा का संस्करण और सहेजे सिंक स्थिति कोड शामिल हैं। जो मान उपलब्ध नहीं हैं, वे अज्ञात रहते हैं। लॉग और व्यक्तिगत सामग्री शामिल नहीं होती। कुछ भी अपने आप नहीं भेजा जाता।';

  @override
  String get supportSummaryGenerate => 'सारांश बनाएँ';

  @override
  String get supportSummaryRefresh => 'सारांश ताज़ा करें';

  @override
  String get supportSummaryCopy => 'सारांश कॉपी करें';

  @override
  String get supportSummaryCopied => 'सारांश कॉपी हुआ';

  @override
  String get supportSummaryCopyFailed =>
      'सारांश कॉपी नहीं हो सका। फिर कोशिश करें।';

  @override
  String get supportSummaryGenerateFailed =>
      'सारांश नहीं बनाया जा सका। फिर कोशिश करें।';

  @override
  String get legalPrivacyS4P2 =>
      'आवाज़ की डायरी और Z-Report में सिस्टम की वाक् पहचान का इस्तेमाल हो सकता है। आपके डिवाइस, ऑपरेटिंग सिस्टम और सेटिंग के अनुसार वाक् सेवा प्रदाता नेटवर्क के ज़रिए ऑडियो प्रोसेस कर सकता है। सेवा की उपलब्धता और पूरी प्रोसेसिंग आपके डिवाइस पर ही होने की गारंटी नहीं है। आप इसकी जगह लिखना चुन सकते हैं।';

  @override
  String get healthPss10CollectionPaused =>
      'इस्तेमाल की अनुमतियों और अलग-अलग भाषाओं के संस्करणों की समीक्षा के दौरान नई PSS-10 प्रश्नावलियाँ अस्थायी रूप से उपलब्ध नहीं हैं। मौजूदा रिकॉर्ड में कोई बदलाव नहीं हुआ है। तनाव पर नज़र रखने की अन्य सुविधाएँ उपलब्ध हैं।';

  @override
  String get financeManualPendingNotice =>
      'पिछली कोई प्रविष्टि अधूरी हो सकती है। उसे आगे बढ़ाएँ या अलग प्रविष्टि शुरू करने के लिए “वित्त · नया लेन-देन” चुनें।';

  @override
  String get financeManualResumeButton => 'प्रविष्टि आगे बढ़ाएँ';

  @override
  String get settingsReauthTitle => 'अपनी सुरक्षा के लिए फिर से साइन इन करें';

  @override
  String get settingsReauthBody =>
      'खाता मिटाने के लिए आपका पिछला साइन इन पिछले 10 मिनट के भीतर होना चाहिए। इसी खाते से फिर से साइन इन करें। आपका खाता नहीं मिटाया गया है।';

  @override
  String get settingsReauthButton => 'फिर से साइन इन करें';

  @override
  String get settingsReauthButtonSemantics =>
      'खाता मिटाना जारी रखने के लिए फिर से साइन इन करें';

  @override
  String get settingsReauthCancelled =>
      'साइन इन पूरा नहीं हुआ। आपका खाता नहीं मिटाया गया है।';

  @override
  String get settingsReauthOtherAccount =>
      'आपने किसी दूसरे खाते से साइन इन किया, इसलिए मिटाना जारी नहीं रहा। कोई खाता नहीं मिटाया गया।';

  @override
  String get settingsReauthStillRequired =>
      'यह पुष्टि नहीं हो सकी कि आपका साइन इन हाल का है। आपका खाता नहीं मिटाया गया है। कृपया फिर से कोशिश करें।';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'फ़िलहाल यह पुष्टि नहीं की जा सकती कि केवल इस खाते को सुरक्षित रूप से हटाया जा सकता है। खाता और स्थानीय रिकॉर्ड नहीं हटाए गए हैं।';

  @override
  String get todayStressComputationHeader =>
      'तनाव सूचकांक — गणना कैसे होती है\n\nस्कोर = Σ (भार × सामान्यीकृत मान) × 100';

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
    return '▸ $name$suffix\n   मूल मान: $raw\n   $formula\n   सामान्यीकृत: $normalized\n   भार: $weight\n   योगदान: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'कुल = $total\nस्कोर = $score/100 ($level)\n\nसंदर्भ\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 स्वास्थ्य: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value ग्राम प्रोटीन';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value मिली पानी';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value घंटे नींद';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value मिनट कार्डियो';
  }

  @override
  String get aiSummaryWorkoutDone => 'वर्कआउट ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'निवेश';

  @override
  String get aiSummaryTxWithdraw => 'निकासी';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 पढ़ाई: $minutes मिनट';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 तालमेल: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ समझ नहीं आया: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'औसत: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'आयु';

  @override
  String get healthCardioFactorSystolic => 'सिस्टोलिक रक्तचाप';

  @override
  String get healthCardioFactorTotalCholesterol => 'कुल कोलेस्ट्रॉल';

  @override
  String get healthCardioFactorMaleSex => 'पुरुष लिंग';

  @override
  String get healthCardioFactorSmoking => 'वर्तमान धूम्रपान';

  @override
  String get receiptScanAction => 'रसीद स्कैन करें';

  @override
  String get receiptScanRationaleTitle => 'रसीद स्कैन करें';

  @override
  String get receiptScanRationaleBody =>
      'कैमरा सिर्फ़ इसी स्कैन के लिए खुलता है। रसीद आपके डिवाइस पर ही पढ़ी जाती है; तस्वीर न सेव होती है, न कहीं भेजी जाती है। मिली हुई राशि, तारीख और दुकान का नाम आपकी पुष्टि के लिए दिखाए जाते हैं।';

  @override
  String get receiptScanContinue => 'जारी रखें';

  @override
  String get receiptScanCancel => 'रद्द करें';

  @override
  String get receiptScanUnavailable =>
      'रसीद स्कैन अभी उपलब्ध नहीं है। आप राशि टाइप कर सकते हैं।';

  @override
  String get receiptScanNoTotal =>
      'इस रसीद पर कुल राशि नहीं मिली। पूरी रसीद फ़्रेम में रखकर फिर से कोशिश करें, या राशि टाइप करें।';

  @override
  String get receiptScanFallbackLabel => 'रसीद';

  @override
  String receiptScanSheetDated(String date) {
    return 'रसीद की तारीख: $date। तस्वीर आपके डिवाइस पर पढ़ी गई और रखी नहीं गई।';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'रसीद पर साफ़ तारीख नहीं है, इसलिए प्रविष्टि $date को सेव होगी। तस्वीर आपके डिवाइस पर पढ़ी गई और रखी नहीं गई।';
  }

  @override
  String get mcpSettingsTitle => 'अपने AI क्लाइंट से जोड़ें';

  @override
  String get mcpSettingsSub => 'अपने AI ऐप के लिए सिर्फ़ पढ़ने की पहुँच';

  @override
  String get mcpIntro =>
      'चुनी गई श्रेणियों के सारांश तक अपने AI ऐप (Claude, ChatGPT आदि) को सिर्फ़ पढ़ने की पहुँच दें।';

  @override
  String get mcpConsent =>
      'इस कनेक्शन से चुनी गई श्रेणियों का सारांश सर्वर पर एन्क्रिप्टेड रहता है। जब आपका AI क्लाइंट पूछता है, सर्वर उसे सिर्फ़ उसी पल खोलता है और सहेजता नहीं। टोकन वाला कोई भी यह सारांश पढ़ सकता है; इसे साझा न करें।';

  @override
  String get mcpLabelField => 'कनेक्शन का नाम';

  @override
  String get mcpCategoriesLabel => 'श्रेणियाँ';

  @override
  String get mcpCategoryOffHint => 'मार्गदर्शक की मेमोरी में बंद';

  @override
  String get mcpDurationLabel => 'अवधि';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 दिन';
  }

  @override
  String get mcpCreate => 'कनेक्शन बनाएँ';

  @override
  String get mcpNoCategory => 'कम से कम एक श्रेणी चुनें।';

  @override
  String get mcpTokenOnceTitle => 'अपना टोकन अभी कॉपी करें';

  @override
  String get mcpTokenOnceBody =>
      'यह टोकन दोबारा नहीं दिखेगा। जिसके पास यह है वह सारांश पढ़ सकता है; इसे साझा न करें।';

  @override
  String get mcpCopy => 'कॉपी करें';

  @override
  String get mcpCopied => 'कॉपी हो गया';

  @override
  String get mcpDone => 'हो गया';

  @override
  String get mcpConnections => 'आपके कनेक्शन';

  @override
  String mcpExpires(String date) {
    return '$date को समाप्त';
  }

  @override
  String get mcpRevoked => 'रद्द किया गया';

  @override
  String get mcpRevokeWaiting =>
      'इस फ़ोन पर बंद कर दिया गया। सर्वर से संपर्क होते ही उसे बताया जाएगा।';

  @override
  String get mcpRevoke => 'एक्सेस हटाएँ';

  @override
  String get mcpAccessLog => 'एक्सेस लॉग';

  @override
  String get mcpAccessLogEmpty => 'अभी कोई एक्सेस नहीं।';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 आइटम';
  }

  @override
  String get mcpUnavailable => 'कनेक्शन सर्वर अभी तैयार नहीं है।';

  @override
  String get mcpApproveTitle => 'पहुँच का अनुरोध';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client आपके रिकॉर्ड का सारांश पढ़ना चाहता है। जवाब $host पर जाता है।';
  }

  @override
  String get mcpPeriodLabel => 'पिछले इतने दिनों का डेटा';

  @override
  String get mcpApproveSample => 'उसे क्या मिलेगा, इसका नमूना';

  @override
  String get mcpApproveSampleEmpty =>
      'इस अवधि में इन क्षेत्रों में कुछ नहीं है।';

  @override
  String mcpApproveKinds(String kinds) {
    return 'दिन-ब-दिन जो साझा होगा: $kinds.';
  }

  @override
  String get mcpApprovePatterns => 'इस अवधि में इनके बीच मिले पैटर्न भी।';

  @override
  String get mcpApproveSampleFailed =>
      'सारांश नहीं बन सका, इसलिए अभी कुछ भी साझा नहीं किया जा सकता।';

  @override
  String mcpApproveEnds(String client) {
    return '$client के इसे लेने के 15 मिनट बाद पहुँच खत्म हो जाती है, और आप रद्द करें तो तुरंत।';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client ने स्वास्थ्य क्षेत्र माँगा है। स्वास्थ्य रिकॉर्ड बाहरी ऐप के साथ साझा नहीं किए जाते।';
  }

  @override
  String get mcpApproveHealthNote =>
      'Apple Health या Health Connect का डेटा कभी साझा नहीं होता।';

  @override
  String get mcpApproveIrreversible =>
      'ऐप जो पहले पढ़ चुका है, उसे वापस नहीं लिया जा सकता।';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client इस देश में है: $country। आप जिसकी अनुमति देते हैं, वह ऐप से बाहर वहाँ जाता है।';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client को जो मिलता है, उस पर LifeOS की नहीं, उसकी अपनी शर्तें लागू होती हैं।';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'अपनी शर्तों के अनुसार $client इस डेटा से AI मॉडल को प्रशिक्षित नहीं करता।';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'अपनी शर्तों के अनुसार $client इस डेटा से AI मॉडल को प्रशिक्षित कर सकता है।';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'उसकी शर्तों के अनुसार, इस डेटा से AI मॉडल को प्रशिक्षित किया जा सकता है या नहीं, यह आप $client की सेटिंग में चुनते हैं।';
  }

  @override
  String get mcpApproveTermsLink => 'उसकी शर्तें पढ़ें';

  @override
  String get mcpApproveAllow => 'अनुमति दें';

  @override
  String get mcpApproveDeny => 'मना करें';

  @override
  String mcpApproveDone(String client) {
    return 'पहुँच दे दी गई। आप $client पर लौट सकते हैं।';
  }

  @override
  String get mcpApproveRefused =>
      'इस अनुरोध का जवाब नहीं दिया जा सकता: भेजने वाला ऐप ज्ञात नहीं है या लिंक अधूरा है।';

  @override
  String get mcpApproveConsent =>
      'पहले अपनी गोपनीयता सेटिंग में बाहरी ऐप्स को पहुँच की अनुमति दें।';

  @override
  String get mcpServerAddress => 'आपके AI ऐप के लिए पता';

  @override
  String get mcpServerAddressHint =>
      'यह पता अपने AI ऐप में जोड़ें। फिर वह हर बार यहाँ आपकी मंज़ूरी माँगेगा।';

  @override
  String get aiReportEmailAction => 'ईमेल से सपोर्ट को भेजें';

  @override
  String get aiReportIncludeAnswer => 'जवाब का टेक्स्ट जोड़ें';

  @override
  String get aiReportEmailSubject => 'LifeOS AI जवाब रिपोर्ट';

  @override
  String aiReportNoMail(String email) {
    return 'कोई मेल ऐप नहीं मिला। $email पर लिखें।';
  }

  @override
  String get crisisTitle => 'आप अकेले नहीं हैं';

  @override
  String get crisisBody =>
      'यह लिखने के लिए धन्यवाद। LifeOS आपात स्थिति में मदद नहीं कर सकता, और यह टेक्स्ट AI को नहीं भेजा गया। अगर आप तुरंत खतरे में हैं, तो अपने स्थानीय आपातकालीन नंबर पर कॉल करें। नीचे अपने देश में मुफ़्त और गोपनीय हेल्पलाइन खोज सकते हैं।';

  @override
  String get crisisFindHelpline => 'हेल्पलाइन खोजें';

  @override
  String get crisisClose => 'बंद करें';

  @override
  String get settingsRowCoachingTitle => 'कोचिंग';

  @override
  String get settingsRowCoachingSub => 'कोचिंग का अंदाज़ चुनें';

  @override
  String get settingsRowMemoryTitle => 'मेमोरी';

  @override
  String get settingsRowMemorySub =>
      'आपके पुष्टि किए गए रिकॉर्ड से LifeOS को जो याद है';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOS को जो याद है।';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'आपके रिकॉर्ड में $a और $b के बीच अभी कोई स्थिर संबंध नहीं है।';
  }

  @override
  String get aiShareTemporaryNote =>
      'अस्थायी चैट: LifeOS सर्वर न यह टेक्स्ट रखता है, न उसका फ़िंगरप्रिंट। आपकी दैनिक AI सीमा के लिए वह इस अनुरोध का केवल खाता, ID, साइन-इन सत्र, समय, प्रकार, प्लान, मूल्य सूची, टोकन में लंबाई, लागत और यह कि वह पूरा हुआ या नहीं, रखता है।';

  @override
  String dataGoesTo(String places) {
    return 'कहाँ जाता है: $places।';
  }

  @override
  String get dataPlaceThisPhone => 'यह फ़ोन';

  @override
  String get dataPlaceLifeosServer => 'LifeOS सर्वर (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider, ऑनलाइन AI प्रदाता';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'LifeOS सर्वर से होकर ऑनलाइन AI तक, केवल उस टेक्स्ट में जिसे आप हर बार स्वीकृत करते हैं';

  @override
  String get dataPlaceCrashService => 'Sentry, क्रैश रिपोर्ट सेवा';

  @override
  String get dataPlaceExternalTool => 'आपके द्वारा जोड़ा गया बाहरी AI टूल';

  @override
  String get aiMadeTag => 'AI द्वारा बनाया गया';

  @override
  String get dataPlaceSpeechService =>
      'फ़ोन की स्पीच पहचान सेवा, जो आपकी आवाज़ को ऑनलाइन प्रोसेस कर सकती है';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'ऑनलाइन AI प्रदाता, हर भेजने से पहले नाम बताया जाता है';

  @override
  String get mcpConsentNeeded =>
      'बाहरी AI एक्सेस बंद है, इसलिए कुछ नहीं भेजा गया। पहले अनुमतियों में इसे चालू करें।';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'इस चैट के पिछले $count संदेश (आपके सवाल और AI के जवाब) भी संदर्भ के रूप में भेजे जाते हैं। LifeOS इन्हें अपने सर्वर पर नहीं रखता।',
      one:
          'इस चैट का पिछला संदेश (आपका सवाल या AI का जवाब) भी संदर्भ के रूप में भेजा जाता है। LifeOS इसे अपने सर्वर पर नहीं रखता।',
    );
    return '$_temp0';
  }

  @override
  String get aiAnswerConversationOnly =>
      'केवल इस चैट पर आधारित। आपके सहेजे गए रिकॉर्ड साझा नहीं किए गए।';

  @override
  String get brainChatNew => 'नई चैट';

  @override
  String get brainChatDeviceOnly =>
      'यह चैट केवल इस डिवाइस की मेमोरी में रहती है। इसे न सहेजा जाता है, न सिंक किया जाता है।';

  @override
  String get xferFeatureName => 'फ़ोन बदलना';

  @override
  String get xferNewPhoneEntry => 'मेरे पास पुराने फ़ोन का बैकअप है';

  @override
  String get xferSettingsSub =>
      'एन्क्रिप्टेड फ़ाइल से अपना डेटा नए फ़ोन में ले जाएँ';

  @override
  String get xferExportIntro =>
      'इससे आपके डेटा की एक एन्क्रिप्टेड फ़ाइल और एक अलग कोड बनता है। फ़ाइल को अपने नए फ़ोन में रखें और वहाँ कोड दर्ज करें। जब तक आप फ़ाइल साझा नहीं करते, इस फ़ोन से कुछ भी बाहर नहीं जाता।';

  @override
  String get xferExportCreate => 'ट्रांसफ़र फ़ाइल बनाएँ';

  @override
  String get xferExportWorking => 'आपकी फ़ाइल तैयार हो रही है…';

  @override
  String get xferExportCodeTitle => 'आपका ट्रांसफ़र कोड';

  @override
  String get xferExportCodeNote =>
      'इस कोड को लिख लें या किसी सुरक्षित जगह पर रखें। इसके बिना फ़ाइल खोली नहीं जा सकती, और ऐप इसे सहेजकर नहीं रखता। कोड को फ़ाइल के साथ न भेजें।';

  @override
  String get xferExportShare => 'फ़ाइल साझा करें';

  @override
  String xferExportErrKeys(String contact) {
    return 'इस फ़ोन की सुरक्षा कुंजी पढ़ी नहीं जा सकी, इसलिए कुछ भी पैक नहीं किया गया। कुछ भी नहीं बदला गया। फिर से कोशिश करें; अगर बार-बार हो, तो $contact से संपर्क करें।';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'आपका डेटा पैक करने के लिए खोला नहीं जा सका। कुछ भी नहीं बदला गया। फिर से कोशिश करें; अगर बार-बार हो, तो $contact से संपर्क करें।';
  }

  @override
  String get xferExportErrConsistency =>
      'आपके डेटा की एक सुसंगत कॉपी अभी नहीं बन सकी। कुछ भी नहीं बदला गया। दूसरे ऐप बंद करके फिर से कोशिश करें।';

  @override
  String get xferExportErrVerify =>
      'कॉपी की पुष्टि नहीं हो सकी, इसलिए कोई फ़ाइल नहीं बनाई गई। कुछ भी नहीं बदला गया। फिर से कोशिश करें।';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'इस फ़ोन में एक डेटा फ़ाइल है जिसे यह संस्करण सुरक्षित रूप से पैक नहीं कर सकता, इसलिए ट्रांसफ़र फ़ाइल नहीं बनाई गई: अधूरे डेटा वाली फ़ाइल, फ़ाइल न होने से भी बुरी है। इस फ़ोन पर आपका डेटा जैसा था वैसा ही है। कृपया $contact से संपर्क करें, हम उसे ले जाने में आपकी मदद करेंगे।';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'ट्रांसफ़र फ़ाइल नहीं बनाई जा सकी। कुछ भी नहीं बदला गया। फिर से कोशिश करें; अगर बार-बार हो, तो $contact से संपर्क करें।';
  }

  @override
  String get xferContactSupport => 'सहायता से संपर्क करें';

  @override
  String get xferRestoreIntro =>
      'अपने पुराने फ़ोन पर बनाई गई ट्रांसफ़र फ़ाइल चुनें और उसका कोड दर्ज करें। यह केवल ऐसे फ़ोन पर काम करता है जिसमें अभी तक LifeOS का कोई डेटा नहीं है।';

  @override
  String get xferRestorePickFile => 'ट्रांसफ़र फ़ाइल चुनें';

  @override
  String xferRestoreFileChosen(String name) {
    return 'फ़ाइल: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'ट्रांसफ़र कोड';

  @override
  String get xferRestoreStart => 'मेरा डेटा इस फ़ोन में ले जाएँ';

  @override
  String get xferRestoreWorking =>
      'फ़ाइल जाँची जा रही है और आपका डेटा ले जाया जा रहा है…';

  @override
  String get xferRestoreErrCodeFormat =>
      'यह ट्रांसफ़र कोड जैसा नहीं लगता। इसे जाँचें और फिर से कोशिश करें।';

  @override
  String get xferRestoreErrWrong =>
      'कोड गलत है या फ़ाइल खराब है। इस फ़ोन पर कुछ भी नहीं बदला गया। कोड और फ़ाइल जाँचें।';

  @override
  String get xferRestoreErrNotPackage =>
      'यह LifeOS की ट्रांसफ़र फ़ाइल नहीं है। कुछ भी नहीं बदला गया।';

  @override
  String get xferRestoreErrNewer =>
      'यह फ़ाइल LifeOS के नए संस्करण से बनाई गई थी। इस फ़ोन पर ऐप अपडेट करें और फिर से कोशिश करें। कुछ भी नहीं बदला गया।';

  @override
  String get xferRestoreErrDamaged =>
      'फ़ाइल अधूरी या खराब है। इसे पुराने फ़ोन से दोबारा कॉपी करें। कुछ भी नहीं बदला गया।';

  @override
  String get xferRestoreErrHasData =>
      'इस फ़ोन में पहले से LifeOS का डेटा है, इसलिए कुछ भी बदला नहीं गया। डेटा केवल बिना डेटा वाले फ़ोन में ही ले जाया जा सकता है।';

  @override
  String get xferRestoreErrStorage =>
      'फ़ोन का सुरक्षित स्टोरेज अभी पढ़ा नहीं जा सका। कुछ भी नहीं बदला गया। थोड़ी देर बाद फिर से कोशिश करें।';

  @override
  String get xferRestoreErrPlacement =>
      'आपके डेटा का ले जाया जाना बीच में रुक गया। आपकी फ़ाइलें सुरक्षित रखी गई हैं। LifeOS को पूरी तरह बंद करके फिर से खोलें; यह जारी रहेगा।';

  @override
  String get xferRestoreErrPending =>
      'एक ट्रांसफ़र पहले से जारी है। उसे जारी रखने के लिए LifeOS को पूरी तरह बंद करके फिर से खोलें।';

  @override
  String xferRestoreErrOther(String contact) {
    return 'आपका डेटा ले जाया नहीं जा सका। कुछ भी नहीं मिटाया गया। फिर से कोशिश करें; अगर बार-बार हो, तो $contact से संपर्क करें।';
  }

  @override
  String get xferRestoreDoneTitle => 'आपका डेटा इस फ़ोन पर है';

  @override
  String get xferRestoreDoneBody =>
      'जारी रखने के लिए LifeOS को पूरी तरह बंद करके फिर से खोलें।';

  @override
  String get xferRestoreAsideNote =>
      'इस फ़ोन की जो फ़ाइलें पढ़ी नहीं जा सकीं, उन्हें अलग रखा गया है, मिटाया नहीं गया।';

  @override
  String get xferResumeFailedTitle => 'ट्रांसफ़र बीच में रुक गया';

  @override
  String get xferResumeFailedBody =>
      'LifeOS आपका डेटा ले जाना पूरा नहीं कर सका। कुछ भी नहीं मिटाया गया। आप फिर से कोशिश कर सकते हैं, या इस ट्रांसफ़र को छोड़कर ऐप को सामान्य रूप से खोल सकते हैं।';

  @override
  String get xferResumeAbandon => 'इस ट्रांसफ़र को छोड़ें';

  @override
  String get xferLegacyTitle => 'पुराने बिना एन्क्रिप्शन वाले बैकअप';

  @override
  String xferLegacyBody(int count) {
    return 'पिछले संस्करणों की पुरानी बैकअप फ़ाइलें: $count। ये इस फ़ोन पर बिना एन्क्रिप्शन के रखी हैं और इनमें प्रविष्टियाँ सादे टेक्स्ट के रूप में हैं।';
  }

  @override
  String get todayPriorityTitle => 'पहले इन पर ध्यान दें';

  @override
  String get todayPriorityWhyNow => 'अभी क्यों';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return '$kind: $_temp0 की देरी';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: आज';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: कल';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return '$kind: $_temp0 में';
  }

  @override
  String get todayPriorityWarrantyToday => 'वारंटी आज समाप्त हो रही है';

  @override
  String get todayPriorityWarrantyTomorrow => 'वारंटी कल समाप्त हो रही है';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return 'वारंटी $_temp0 में समाप्त होगी';
  }

  @override
  String get todayPrioritySheetRaw => 'आपने जो लिखा';

  @override
  String get todayPrioritySheetType => 'प्रकार';

  @override
  String get todayPrioritySheetDate => 'तारीख';

  @override
  String get todayPrioritySheetSource => 'स्रोत';

  @override
  String get todayPrioritySheetConfirmed => 'पुष्टि का समय';

  @override
  String get todayPrioritySourceUserManual => 'आपने खुद लिखा';

  @override
  String get todayPrioritySourceImportCsv => 'CSV आयात';

  @override
  String get todayPrioritySourceHealthkit => 'स्वास्थ्य डेटा';

  @override
  String get todayPrioritySourceCalendar => 'कैलेंडर';

  @override
  String get todayPrioritySourcePhotoOcr => 'फ़ोटो स्कैन';

  @override
  String get todayPrioritySourceParsedAi => 'आपके टेक्स्ट से समझा गया';

  @override
  String xferLegacyHint(String feature) {
    return 'क्या आप एक कॉपी रखना चाहते हैं? पहले “$feature” से एक एन्क्रिप्टेड फ़ाइल बनाएँ।';
  }

  @override
  String get xferLegacyDelete => 'इन्हें मिटाएँ';

  @override
  String get xferLegacyKeep => 'अभी रहने दें';

  @override
  String get xferLegacyConfirmTitle => 'पुरानी बैकअप फ़ाइलें मिटाएँ?';

  @override
  String get xferLegacyConfirmBody =>
      'ये इस फ़ोन से मिटा दी जाएँगी और वापस नहीं लाई जा सकेंगी।';

  @override
  String get xferLegacyDeleted => 'पुरानी बैकअप फ़ाइलें मिटा दी गईं।';

  @override
  String get xferLegacyShared =>
      'इन फ़ाइलों में उन दूसरे लोगों की प्रविष्टियाँ भी हो सकती हैं जिन्होंने इस फ़ोन पर ऐप इस्तेमाल किया है।';

  @override
  String get xferLegacyOnlyCopy =>
      'इनमें से एक फ़ाइल में ऐसी प्रविष्टियाँ हो सकती हैं जो ऐप में नहीं हैं। उसे हटाने पर वे प्रविष्टियाँ हमेशा के लिए चली जाएँगी।';

  @override
  String get xferLegacyReview => 'देखें';

  @override
  String get xferLegacyDeleteFailed =>
      'पुरानी बैकअप फ़ाइलें मिटाई नहीं जा सकीं। कृपया फिर से कोशिश करें।';

  @override
  String get xferDeviceBackupNotice =>
      'आपके फ़ोन के अपने बैकअप (iCloud या Google) में आपका LifeOS डेटा शामिल नहीं होता। फ़ोन बदलने से पहले यहाँ ट्रांसफ़र फ़ाइल बनाएँ। कृतज्ञता डायरी की पंक्तियाँ अभी उस फ़ाइल में नहीं हैं।';

  @override
  String xferBackupNotice(String feature) {
    return 'अब नए सादे टेक्स्ट बैकअप नहीं बनाए जाते। अपना डेटा बैकअप करने या ले जाने के लिए सेटिंग्स में “$feature” का उपयोग करें।';
  }

  @override
  String get memoryAskEntry => 'अपने रिकॉर्ड से पूछें';

  @override
  String get memoryAskHint => 'जैसे: पिछले महीने कौन से बिल देय थे?';

  @override
  String get memoryAskSend => 'पूछें';

  @override
  String get memoryNotUnderstood =>
      'मैं यह समझ नहीं पाया। आप इस तरह पूछ सकते हैं:';

  @override
  String get memoryExampleBill => 'पिछले महीने कौन से बिल देय थे?';

  @override
  String get memoryExampleWarranty => 'क्या कोई वारंटी जल्द खत्म हो रही है?';

  @override
  String get memoryExampleAppointment => 'क्या इस हफ़्ते कोई अपॉइंटमेंट है?';

  @override
  String get memoryUnreadable =>
      'अभी मैं आपके रिकॉर्ड नहीं पढ़ पाया, इसलिए जवाब नहीं दे सकता। बाद में फिर कोशिश करें।';

  @override
  String get memoryUnsupported =>
      'मैं अभी इसका जवाब आपके रिकॉर्ड से नहीं दे सकता। खर्च, आय, कुल राशि और स्वास्थ्य रिकॉर्ड शामिल नहीं हैं।';

  @override
  String get memoryTopicBill => 'बिल';

  @override
  String get memoryTopicAppointment => 'अपॉइंटमेंट';

  @override
  String get memoryTopicWarranty => 'वारंटी';

  @override
  String get memoryPeriodAll => 'सभी तारीखें';

  @override
  String get memoryPeriodToday => 'आज';

  @override
  String get memoryPeriodTomorrow => 'कल';

  @override
  String get memoryPeriodThisWeek => 'इस हफ़्ते';

  @override
  String get memoryPeriodLastWeek => 'पिछले हफ़्ते';

  @override
  String get memoryPeriodThisMonth => 'इस महीने';

  @override
  String get memoryPeriodLastMonth => 'पिछले महीने';

  @override
  String get memoryPeriodUpcoming => 'आने वाले (आज से 30 दिन बाद तक)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return 'अगले $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return 'पिछले $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'अवधि: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$topic के $n रिकॉर्ड',
      one: '$topic का $n रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'हाँ';

  @override
  String memoryNoneInRange(String topic) {
    return 'इस अवधि में आपका पुष्टि किया हुआ कोई $topic रिकॉर्ड नहीं है।';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'आपने अभी तक कोई $topic रिकॉर्ड पुष्ट नहीं किया है, इसलिए मुझे नहीं पता।';
  }

  @override
  String get memoryLimitsTitle => 'सीमाएँ';

  @override
  String get memoryLimitOnlyConfirmed =>
      'सिर्फ़ वही रिकॉर्ड गिने जाते हैं जिनकी आपने पुष्टि की है।';

  @override
  String get memoryLimitBillNoPayment =>
      'बिल में भुगतान की स्थिति सहेजी नहीं जाती, इसलिए मैं नहीं बता सकता कि कौन से चुकाए गए।';

  @override
  String get memoryLimitWarrantyEnd =>
      'वारंटी की सहेजी गई तारीख को उसकी समाप्ति तिथि माना जाता है।';

  @override
  String get memorySourcesTitle => 'स्रोत रिकॉर्ड';

  @override
  String get memoryItemAmount => 'राशि';

  @override
  String get settingsStreakShowTitle => 'सिलसिला दिखाएँ';

  @override
  String get settingsStreakShowSub =>
      'डिफ़ॉल्ट रूप से बंद। एक छूटा हुआ दिन सिलसिला नहीं तोड़ता।';

  @override
  String get settingsStreakPauseTitle => 'सिलसिला रोकें';

  @override
  String get settingsStreakPauseSub =>
      'रोके गए दिन आपका सिलसिला न तोड़ते हैं, न गिने जाते हैं। फिर से शुरू करने के लिए बंद करें।';

  @override
  String get todayFocusTitle => 'आज के फ़ोकस क्षेत्र';

  @override
  String get todayFocusSub => 'चुनें कि आज में पहले क्या दिखे';

  @override
  String get todayFocusIntro =>
      'चुनें कि आज में आप पहले क्या देखना चाहते हैं। खाली छोड़ने पर सामान्य क्रम रहेगा।';

  @override
  String get todayFocusAreaBills => 'बिल';

  @override
  String get todayFocusAreaAppointments => 'अपॉइंटमेंट';

  @override
  String get todayFocusAreaWarranties => 'वारंटी';

  @override
  String get todayFocusGeneralHint =>
      'कोई चयन नहीं: आज सामान्य क्रम इस्तेमाल करता है।';

  @override
  String get todayFocusSave => 'सहेजें';

  @override
  String get todayFocusSaved => 'फ़ोकस क्षेत्र सहेजे गए';

  @override
  String get todayFocusOnbTitle => 'आज में पहले क्या दिखे? (वैकल्पिक)';

  @override
  String get nehirSensitiveShow => 'संवेदनशील रिकॉर्ड दिखाएँ';

  @override
  String get nehirSensitiveShowSub =>
      'इस दिन के प्रवाह में सेहत, पैसे और निजी रिकॉर्ड। आप चालू न करें तब तक बंद।';

  @override
  String get nehirSensitiveJournalHidden =>
      'संवेदनशील रिकॉर्ड बंद होने पर पिछली डायरी प्रविष्टियाँ छिपी रहती हैं।';

  @override
  String get nehirAxisPast => 'बीता हुआ';

  @override
  String get nehirAxisNow => 'अभी';

  @override
  String get nehirAxisFuture => 'आगामी';

  @override
  String get nehirAxisDayEnd => 'दिन का अंत';

  @override
  String get nehirAxisTimed => 'समय सहित';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'कल · $_temp0 आइटम';
  }

  @override
  String get nehirTomorrowNone => 'कल · कुछ नियोजित नहीं';

  @override
  String get nehirEmptyPlan => 'आज कुछ नियोजित नहीं है।';

  @override
  String get nehirSaySomething => 'आप कह सकते हैं:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 =>
      'क्या कोई डिवाइस है जिसकी वारंटी जल्द खत्म हो रही है?';

  @override
  String get nehirMood => 'मूड';

  @override
  String get nehirJournalHint => 'डायरी… आपके मन में क्या चल रहा है?';

  @override
  String get nehirJournalSave => 'सहेजें';

  @override
  String get nehirJournalSaved => 'डायरी सहेजी गई';

  @override
  String get nehirJournalReadOnly =>
      'डायरी केवल आज लिखी जा सकती है; यह दिन केवल देखने के लिए है।';

  @override
  String get nehirJournalNone => 'इस दिन की कोई डायरी नहीं है।';

  @override
  String get nehirMore => 'और देखें';

  @override
  String get nehirArchive => 'संग्रह — बीते दिन';

  @override
  String get nehirPrograms => 'प्रोग्राम';

  @override
  String get nehirAiJournal => 'AI डायरी';

  @override
  String get nehirZReport => 'Z-रिपोर्ट';

  @override
  String get nehirQuickTooltip => 'त्वरित प्रविष्टि';

  @override
  String get nehirQuickTitle => 'त्वरित प्रविष्टि';

  @override
  String get nehirQuickNote =>
      'मैन्युअल प्रविष्टि। मुख्य तरीका: बताएँ या पूछें।';

  @override
  String get nehirSummaryTitle => 'दिन का सारांश';

  @override
  String get nehirSummaryNone => 'इस दिन कुछ दर्ज नहीं है।';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'दिनचर्या: $total में से $done पूरी';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'पुष्ट रिकॉर्ड: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'पानी: $ml मिली';
  }

  @override
  String get nehirWaterTitle => 'पानी';

  @override
  String get nehirWaterAdd250 => '+250 मिली';

  @override
  String get nehirWaterAdd500 => '+500 मिली';

  @override
  String get nehirWaterTodayOnly => 'पानी केवल आज जोड़ा जा सकता है।';

  @override
  String get nehirJumpTomorrow => 'कल';

  @override
  String get nehirJumpNextWeek => 'अगला सप्ताह';

  @override
  String get nehirJumpNextMonth => 'अगला महीना';

  @override
  String get nehirJumpClose => 'बंद करें';

  @override
  String get nehirPrevMonth => 'पिछला महीना';

  @override
  String get nehirNextMonth => 'अगला महीना';

  @override
  String get nehirPrevWeek => 'पिछला सप्ताह';

  @override
  String get nehirNextWeek => 'अगला सप्ताह';

  @override
  String get nehirWeeklySummary => 'साप्ताहिक सारांश';

  @override
  String get nehirMonthlyDigest => 'मासिक सारांश';

  @override
  String get nehirCellToday => 'आज';

  @override
  String get nehirAmendKeepsOld => 'पुराना मान संपादन इतिहास में रहता है।';

  @override
  String get nehirAmendSaved => 'सुधार सहेजा गया; पुराना मान इतिहास में है।';

  @override
  String get nehirAmendFailed =>
      'सुधार सहेजा नहीं जा सका; रिकॉर्ड अपरिवर्तित है।';

  @override
  String get nehirAmendNotForKind =>
      'माप और वित्त रिकॉर्ड अन्य स्क्रीन पर भी लिखे जाते हैं, इसलिए उन्हें यहाँ सुधारा नहीं जा सकता; उन्हें संबंधित स्क्रीन पर संपादित करें।';

  @override
  String get nehirAmendFuture =>
      'पूरा हो चुका रिकॉर्ड (रसीद) भविष्य की तारीख़ पर नहीं ले जाया जा सकता।';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count लेन-देन',
      one: 'आज $count लेन-देन',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count स्वास्थ्य रिकॉर्ड',
      one: 'आज $count स्वास्थ्य रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय दिनचर्याएँ',
      one: '$count सक्रिय दिनचर्या',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'मौजूदा क्षेत्र स्क्रीन खुलती है; आपके रिकॉर्ड वहीं रहते हैं जहाँ वे हैं।';

  @override
  String get importPdfFormatNote =>
      'चुने जा सकने वाले टेक्स्ट वाले PDF स्टेटमेंट भी आपके डिवाइस पर पढ़े जाते हैं; स्कैन किए गए PDF समर्थित नहीं हैं।';

  @override
  String get importPdfNoText =>
      'इस PDF में कोई टेक्स्ट नहीं मिला। यह स्कैन हो सकता है, और LifeOS OCR नहीं करता।';

  @override
  String get importPdfNoRows =>
      'इस PDF में तारीख और राशि वाली कोई पंक्ति नहीं मिली।';

  @override
  String get importPdfEncrypted =>
      'यह PDF पासवर्ड से सुरक्षित या एन्क्रिप्टेड है; सुरक्षा हटाकर फिर से कोशिश करें।';

  @override
  String get importPdfUnreadable =>
      'यह PDF पढ़ा नहीं जा सका; फ़ाइल खराब हो सकती है।';

  @override
  String importPdfTooManyPages(int max) {
    return 'इस PDF में $max से ज़्यादा पन्ने हैं; इसे बाँटकर फिर से कोशिश करें।';
  }

  @override
  String get nehirChangesTitle => 'बदलाव';

  @override
  String get nehirChangesPeriodLabel => 'समय सीमा';

  @override
  String get nehirChangesPeriodWeek => 'पिछला सप्ताह';

  @override
  String get nehirChangesPeriodMonth => 'इस महीने';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस सीमा में $count दिन रिकॉर्ड वाले',
      one: 'इस सीमा में $count दिन रिकॉर्ड वाला',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'स्रोत: माप रिकॉर्ड';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्रोत: $count साझा दिन',
      one: 'स्रोत: $count साझा दिन',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'भरोसा: रिकॉर्ड से गिना गया';

  @override
  String get nehirChangesConfStrong => 'भरोसा: उच्च';

  @override
  String get nehirChangesConfCandidate => 'भरोसा: अभी पुष्ट नहीं';

  @override
  String get nehirChangesRelationLabel => 'संभावित संबंध (कारण नहीं)';

  @override
  String get nehirChangesNoDiff =>
      'पिछली सीमा से तुलना अभी उपलब्ध नहीं है; यहाँ केवल वही दिखता है जिसे रिकॉर्ड से गिना जा सकता है।';

  @override
  String get nehirChangesEmpty =>
      'इस सीमा में दिखाने के लिए कोई रिकॉर्ड नहीं है। रिकॉर्ड जोड़ने पर वे यहाँ दिखेंगे।';

  @override
  String get nehirChangesMismatchLabel => 'असंगति';

  @override
  String get lifeStringsChatAdd => 'चैट में जोड़ें';

  @override
  String get lifeStringsChatReply => 'चैट में जवाब दें';

  @override
  String get lifeStringsChatFix => 'चैट में सुधारें';

  @override
  String get lifeStringsChatAsk => 'चैट में पूछें';

  @override
  String get lifeStringsNotMedical => 'यह चिकित्सीय सलाह नहीं है।';

  @override
  String get lifeStringsNotInvestment => 'यह निवेश सलाह नहीं है।';

  @override
  String get lifeStringsCorrelationNote =>
      'पैटर्न सहसंबंध हैं, कारण नहीं। यह निदान या सलाह नहीं, बल्कि देखने लायक एक संकेत है।';

  @override
  String get lifeStringsToday => 'आज';

  @override
  String get lifeStringsGoalsLabel => 'आज के लक्ष्य';

  @override
  String get lifeStringsSearch => 'खोजें';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'पूरे हुए कार्य $pct%';
  }

  @override
  String get lifeStringsTasksName => 'दैनिक कार्य';

  @override
  String get lifeStringsWaterName => 'पानी';

  @override
  String get lifeStringsCaloriesIn => 'ली गई कैलोरी';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 कार्य';
  }

  @override
  String get lifeStringsRoutines => 'दिनचर्या';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total पूरी';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'अभी कोई दिनचर्या नहीं।';

  @override
  String get lifeStringsTasksTitle => 'आज के कार्य';

  @override
  String get lifeStringsDiscover => 'एक्सप्लोर करें';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 क्षेत्र';
  }

  @override
  String get lifeStringsInsights => 'विश्लेषण';

  @override
  String get lifeStringsPatternsTag => 'पैटर्न';

  @override
  String get lifeStringsInsightTag => 'विश्लेषण';

  @override
  String get lifeStringsSuggestionTag => 'सुझाव';

  @override
  String get yasamStringsSections => 'अनुभाग';

  @override
  String get yasamStringsAlignmentBarLabel => 'आज का तालमेल';

  @override
  String get yasamStringsGoalIntroTitle =>
      'लक्ष्य तय करना अब इस स्क्रीन पर नहीं है';

  @override
  String get yasamStringsGoalIntroBody =>
      'चैट से लक्ष्य तय करने की सुविधा जल्द आ रही है। फ़िलहाल यह स्क्रीन आपके सहेजे हुए लक्ष्य दिखाती है।';

  @override
  String get yasamStringsGoalSafetyNote =>
      'लक्ष्य तय करना कोई चिकित्सीय या मनोवैज्ञानिक आकलन नहीं है। अगर आप खुद को नुकसान पहुंचाने के बारे में सोच रहे हैं, तो चैट आपको हेल्पलाइन की ओर ले जाएगी; आपातकाल में अपने स्थानीय आपातकालीन नंबर पर कॉल करें।';

  @override
  String get yasamStringsGoalsSaved => 'सहेजे हुए लक्ष्य';

  @override
  String get yasamStringsGoalsNoneSaved => 'अभी कोई सहेजा हुआ लक्ष्य नहीं है।';

  @override
  String get yasamStringsHabitsTitle => 'आपकी आदतें';

  @override
  String get yasamStringsHabitsEmpty => 'अभी कोई आदत नहीं है।';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n दिन';
  }

  @override
  String get yasamStringsHabitDoneToday => 'आज हो गया';

  @override
  String get yasamStringsHabitNotYet => 'आज अभी नहीं हुआ';

  @override
  String yasamStringsWeekOf(int w) {
    return 'सप्ताह $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'लक्ष्य';

  @override
  String get yasamStringsQpEmptyBody => 'इस तिमाही के लिए कोई योजना नहीं है।';

  @override
  String get yasamStringsQpTimeline => 'मील के पत्थर';

  @override
  String get yasamStringsQpNoMilestones => 'अभी कोई मील का पत्थर नहीं है।';

  @override
  String get benStringsSettingsTitle => 'मैं';

  @override
  String get benStringsForget => 'भूल जाएं';

  @override
  String get benStringsAddFact => 'जोड़ें';

  @override
  String get benStringsSelected => 'चुना गया';

  @override
  String get benStringsProfileSummaryLabel => 'प्रोफ़ाइल सार';

  @override
  String get benStringsSaving => 'सहेजा जा रहा है';

  @override
  String get benStringsPlanSelected => 'चुना गया';

  @override
  String get benStringsPlanNotSelected => 'चुना नहीं गया';

  @override
  String get benStringsLastBackup => 'आखिरी बैकअप';

  @override
  String get benStringsNoBackupYet => 'अभी कोई बैकअप नहीं';

  @override
  String get benStringsOnThisDevice => 'इस डिवाइस पर';

  @override
  String get benStringsDays7 => '7 दिन';

  @override
  String get benStringsDays30 => '30 दिन';

  @override
  String get benStringsArchivedSection => 'संग्रहीत';

  @override
  String get benStringsSupportSection => 'सहायता';

  @override
  String get benStringsExportSection => 'एक्सपोर्ट';

  @override
  String get benStringsLogsLevelSection => 'स्तर';

  @override
  String get benStringsLogsActionsSection => 'कार्रवाइयां';

  @override
  String get benStringsLogsEntriesSection => 'प्रविष्टियां';

  @override
  String get yasamStringsGratitudeScreenTitle => 'कृतज्ञता डायरी';

  @override
  String get yasamStringsGratitudeWeekLabel => 'पिछले 7 दिन';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नोट्स',
      one: '$n नोट',
    );
    return '$_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'कल';

  @override
  String get yasamStringsGratitudeEmpty => 'अभी कोई कृतज्ञता नोट नहीं है।';

  @override
  String get yasamStringsMeditationScreenTitle => 'ध्यान';

  @override
  String get yasamStringsBreathingScreenTitle => 'सांस';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'जीवनशैली गतिविधियां';

  @override
  String get yasamStringsStatusTodo => 'करना है';

  @override
  String get yasamStringsStatusInProgress => 'जारी है';

  @override
  String get yasamStringsStatusCompleted => 'पूरा';

  @override
  String get yasamStringsStatusDropped => 'छोड़ा गया';

  @override
  String get yasamStringsJournalNoEntry => 'आज के लिए कोई प्रविष्टि नहीं है।';

  @override
  String get yasamStringsJournalRecent => 'हाल की प्रविष्टियां';

  @override
  String get yasamStringsJournalCaffeine => 'कैफ़ीन (कप)';

  @override
  String get yasamStringsJournalAlcohol => 'शराब (यूनिट)';

  @override
  String get yasamStringsJournalScreen => 'स्क्रीन टाइम';

  @override
  String get yasamStringsJournalOutdoor => 'बाहर बिताया समय';

  @override
  String get yasamStringsJournalSocial => 'सामाजिक संपर्क';

  @override
  String get yasamStringsJournalStress => 'तनाव का स्तर';

  @override
  String get yasamStringsJournalNotes => 'नोट';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m मिनट';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h घं $r मिनट';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h घं';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'चरित्र';

  @override
  String get yasamStringsVisionScreenTitle => 'विज़न';

  @override
  String get yasamStringsVisionEmpty => 'अभी कोई विज़न नहीं लिखा गया है।';

  @override
  String get yasamStringsAreaHealth => 'स्वास्थ्य';

  @override
  String get yasamStringsAreaWealth => 'पैसा';

  @override
  String get yasamStringsAreaRelationships => 'रिश्ते';

  @override
  String get yasamStringsAreaGrowth => 'विकास';

  @override
  String get yasamStringsAreaContribution => 'योगदान';

  @override
  String get yasamStringsAreaLifestyle => 'जीवनशैली';

  @override
  String get yasamStringsProjectScreenTitle => 'प्रोजेक्ट';

  @override
  String get yasamStringsProjectNoSteps => 'अभी कोई चरण नहीं है।';

  @override
  String get yasamStringsProjectSteps => 'चरण';

  @override
  String get yasamStringsFreedomScreenTitle => 'आज़ादी कैलकुलेटर';

  @override
  String get yasamStringsTemplatesChatHint =>
      'चैट से टेम्पलेट लागू करने की सुविधा जल्द आ रही है।';

  @override
  String get financeForecastTitle => 'अगले 30/90 दिन';

  @override
  String get financeForecastRowSub => 'आपके रिकॉर्ड पर आधारित अनुमान';

  @override
  String get financeForecastRange30 => '30 दिन';

  @override
  String get financeForecastRange90 => '90 दिन';

  @override
  String get financeForecastLoad => 'सदस्यताएँ और बिल';

  @override
  String get financeForecastIncome => 'अपेक्षित आय';

  @override
  String get financeForecastVar => 'अनुमानित रोज़मर्रा का खर्च';

  @override
  String get financeForecastNet => 'शुद्ध';

  @override
  String financeForecastSkipped(int count) {
    return 'अनुमान में शामिल नहीं: $count (उपयोग योग्य तारीख़ या अवधि नहीं)';
  }

  @override
  String get financeForecastEmptyTitle => 'अभी अनुमान लगाने के लिए कुछ नहीं है';

  @override
  String get financeForecastEmptyBody =>
      'देय तारीख़ वाली सदस्यताएँ या आय और कुछ दिनों का खर्च जोड़ें, तो अनुमान यहाँ दिखेगा।';

  @override
  String get financeForecastDisclaimer =>
      'यह अनुमान है, निश्चित नहीं। यह आपके सहेजे रिकॉर्ड और पिछले खर्च पर आधारित है।';

  @override
  String get financeForecastError => 'अनुमान लोड नहीं हो सका।';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'संभावित दायरा: $low से $high';
  }

  @override
  String get financeForecastRangeNote =>
      'पिछले 90 दिनों के रोज़मर्रा के खर्च पर आधारित दायरा। यह अनुमान है, असल में अलग हो सकता है।';

  @override
  String get chatClose => 'चैट बंद करें';

  @override
  String get chatGuide =>
      'आज आपने क्या किया, यह लिखें, बोलें या उसकी फ़ोटो जोड़ें; LifeOS इसे दर्ज कर लेगा। अपने रिकॉर्ड के बारे में सवाल भी यहीं पूछ सकते हैं।';

  @override
  String get chatHint => 'संदेश';

  @override
  String get chatHintAiOff => 'अभी लिखें; बाद में प्रोसेस होगा';

  @override
  String get chatAiOffTitle => 'अभी एआई बंद है';

  @override
  String get chatAiOffBody =>
      'आपने जो लिखा, उसे मैंने नोट के रूप में सहेज लिया है। एआई चालू होने पर मैं उसे रिकॉर्ड में बदलकर आपकी मंज़ूरी माँगूँगा।';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 नोट लंबित';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'एआई चालू है। क्या मैं आपके $_temp0 लंबित नोट को रिकॉर्ड में बदल दूँ?';
  }

  @override
  String get chatProcessNow => 'अभी प्रोसेस करें';

  @override
  String get chatAdd => 'जोड़ें';

  @override
  String get chatPhoto => 'फ़ोटो';

  @override
  String get chatReceipt => 'रसीद';

  @override
  String get chatGallery => 'गैलरी';

  @override
  String get chatPhotoReceived =>
      'आपकी फ़ोटो मिल गई। तस्वीर से रिकॉर्ड पढ़ना अभी जुड़ा नहीं है; बताइए उसमें क्या है, मैं दर्ज कर लूँगा।';

  @override
  String get chatPhotoLost =>
      'ऐप बंद होने से पहले चुनी गई एक फ़ोटो रखी नहीं जा सकी। ज़रूरत हो तो उसे फिर से चुनें।';

  @override
  String get chatTemporaryStart => 'अस्थायी चैट शुरू करें';

  @override
  String get chatTemporaryEnd => 'अस्थायी चैट खत्म करें';

  @override
  String get chatTemporaryBanner =>
      'अस्थायी चैट: इसे छोड़ने पर इस फ़ोन पर इसका कुछ भी नहीं रहता। जो आप खुद सहेजते हैं वह रहता है, इन शब्दों के बिना।';

  @override
  String get chatTemporaryToPhone =>
      'आपके शब्द किसी के पास नहीं जाते: वे केवल इसी फ़ोन पर पढ़े जाते हैं।';

  @override
  String get chatTemporaryToAi =>
      'आपके शब्द ऑनलाइन AI को तभी जाते हैं जब आप हर संदेश के लिए सहमति देते हैं। LifeOS सर्वर न टेक्स्ट रखता है, न उसका फ़िंगरप्रिंट; आपकी दैनिक सीमा के लिए वह हर अनुरोध का केवल खाता, ID, साइन-इन सत्र, समय, प्रकार, प्लान, मूल्य सूची, टोकन में लंबाई, लागत और यह कि वह पूरा हुआ या नहीं, रखता है।';

  @override
  String get chatTemporaryNotKept =>
      'सहेजा नहीं गया: अस्थायी चैट बाद के लिए कुछ नहीं रखती। सहेजना हो तो सामान्य चैट में फिर से कहें।';

  @override
  String get chatVoiceStart => 'बोलकर लिखें';

  @override
  String get chatVoiceStop => 'सुनना बंद करें';

  @override
  String get chatSend => 'भेजें';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'मुझे $n रिकॉर्ड मिले। आपकी मंज़ूरी मिलते ही मैं उन्हें सहेज दूँगा',
      one: 'मुझे $n रिकॉर्ड मिला। आपकी मंज़ूरी मिलते ही मैं उसे सहेज दूँगा',
    );
    return '$_temp0:';
  }

  @override
  String get chatApprove => 'मंज़ूर करें';

  @override
  String get chatFix => 'बदलें';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n रिकॉर्ड सहेजे गए',
      one: '$n रिकॉर्ड सहेजा गया',
    );
    return '$_temp0।';
  }

  @override
  String get chatNothingApplied =>
      'कुछ भी सहेजा नहीं जा सका। आपका टेक्स्ट बना हुआ है; दोबारा कोशिश कर सकते हैं।';

  @override
  String get chatFixHint => 'संदेश बदलकर दोबारा भेजें।';

  @override
  String get chatFixKeptPending =>
      'बॉक्स में टेक्स्ट है; आपका लंबित नोट बना रहेगा।';

  @override
  String get chatDeleteNote => 'नोट हटाएँ';

  @override
  String get chatNoRecords =>
      'मैं इसे रिकॉर्ड में नहीं बदल सका। क्या आप थोड़ा और ब्योरा लिख सकते हैं?';

  @override
  String get chatThinking => 'सोच रहा हूँ…';

  @override
  String get chatUnknownRow => 'समझ नहीं आया';

  @override
  String get chatSaveFailed =>
      'मैं नोट सहेज नहीं सका। आपका टेक्स्ट बना हुआ है; फिर कोशिश करें।';

  @override
  String get chatTwinSkipped =>
      'इससे मिलता-जुलता रिकॉर्ड पहले से है; दोबारा नहीं जोड़ा।';

  @override
  String get chatFailedBeforeWrite =>
      'प्रोसेस नहीं हो सका। कुछ भी सहेजा नहीं गया।';

  @override
  String get chatKindWater => 'पानी';

  @override
  String get chatKindSleep => 'नींद';

  @override
  String get chatKindExpense => 'खर्च';

  @override
  String get chatKindIncome => 'आय';

  @override
  String get chatKindMood => 'मनोदशा';

  @override
  String get chatKindRecord => 'रिकॉर्ड';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '₹120 किराना';

  @override
  String get chatExampleIncome => '₹3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'इसे दर्ज करने के लिए सही मात्रा चाहिए ($names)। कोई रिकॉर्ड नहीं सहेजा गया; क्या आप मात्रा के साथ दोबारा लिख सकते हैं? उदाहरण: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'आपने लिखा: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'शब्दों से स्थिति साफ़ नहीं है (नकारात्मक, बीता हुआ या आने वाला?)। मूल टेक्स्ट देखें और सही हो तभी मंज़ूर करें।';

  @override
  String chatLabUnitNote(String unit) {
    return ' (इकाई नहीं लिखी; $unit में सहेजा जाएगा)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'लैब मान: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: मान नहीं लिखा';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: संख्या साफ़ नहीं है (दशमलव चिह्न?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: इकाई $unit नहीं है; मैं इकाइयाँ नहीं बदलता';
  }

  @override
  String chatAskLab(String parts) {
    return 'लैब रिकॉर्ड के लिए मान और इकाई साफ़ होनी चाहिए। कुछ भी सहेजा नहीं गया। $parts। उदाहरण: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'सुबह';

  @override
  String get chatTimingNoon => 'दोपहर';

  @override
  String get chatTimingEvening => 'शाम';

  @override
  String get chatMedKindSupplement => 'सप्लीमेंट';

  @override
  String get chatMedKindMedication => 'दवा';

  @override
  String get chatFreqWeekly => 'साप्ताहिक';

  @override
  String get chatFreqDaily => 'रोज़ाना';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind योजना: $name · $dose · $freq$timing · शुरुआत: आज';
  }

  @override
  String chatMedExists(String name) {
    return '$name आपकी योजना में पहले से है; दोबारा नहीं जोड़ा।';
  }

  @override
  String get chatHabitFreqDaily => 'हर दिन';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'हफ़्ते में $_temp0 दिन';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'नई आदत: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'आदत $name पहले से है; दोबारा नहीं जोड़ी।';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'आदत पूरी हुई: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name आज पहले से चिह्नित है; मैंने कुछ नहीं लिखा।';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'नया लक्ष्य: $title · लक्ष्य मान: $target · क्षेत्र: जीवन';
  }

  @override
  String chatGoalExists(String title) {
    return 'लक्ष्य $title योजना में पहले से है; दोबारा नहीं जोड़ा।';
  }

  @override
  String get chatGoalNoPlan =>
      'कोई सक्रिय तिमाही योजना नहीं है; पहले एक बनाएँ (जैसे: create 2026 Q4 plan)। मैंने कुछ नहीं लिखा।';

  @override
  String get chatGoalPlanFull =>
      'सक्रिय योजना में पहले से 4 लक्ष्य हैं; नया नहीं जोड़ा।';

  @override
  String chatPlanRow(String title, String range) {
    return 'तिमाही योजना: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'जन–मार्च $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'अप्रैल–जून $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'जुलाई–सितं $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'अक्तू–दिसं $year';
  }

  @override
  String chatPlanExists(String title) {
    return '$title के लिए योजना (या उससे टकराती योजना) पहले से है; दोबारा नहीं जोड़ी।';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'कृतज्ञता डायरी (आज, पंक्ति $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'आज की कृतज्ञता डायरी में पहले से 3 पंक्तियाँ हैं; मैंने कुछ नहीं बदला।';

  @override
  String get chatGratitudeExists =>
      'यह पंक्ति आज की कृतज्ञता डायरी में पहले से है; दोबारा नहीं जोड़ी।';

  @override
  String chatMixedLife(String parts) {
    return 'एक संदेश में एक से ज़्यादा प्रविष्टियाँ हैं; मैंने कोई नहीं लिखी। कृपया इन्हें अलग-अलग भेजें: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: खुराक नहीं लिखी';
  }

  @override
  String get chatAskMedNoName => 'नाम नहीं लिखा';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: बारंबारता नहीं लिखी (रोज़ / साप्ताहिक)';
  }

  @override
  String get chatAskHabitNoName => 'आदत का नाम नहीं लिखा';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: हफ़्ते में कितने दिन (1-7)?';
  }

  @override
  String get chatAskHabitNotFound => 'इस नाम की कोई आदत नहीं मिली';

  @override
  String get chatAskGoalNoName => 'लक्ष्य का नाम नहीं लिखा';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: लक्ष्य मान एक संख्या के रूप में नहीं लिखा (जैसे 12 किताबें)';
  }

  @override
  String get chatAskPlanNoQuarter =>
      'कौन-सी तिमाही? (जैसे: create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'कृतज्ञता का टेक्स्ट नहीं लिखा (जैसे: gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'कुछ जानकारी अधूरी है। कुछ भी सहेजा नहीं गया। $parts। उदाहरण: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: पिछले एक महीने के बारे में सोचें। मैं 10 सवाल पूछूँगा; हर एक का जवाब 0–4 के किसी अंक से या शब्दों से दें ($scale)। रोकने के लिए \"cancel\" लिखें। यह कोई निदान या चिकित्सकीय व्याख्या नहीं है।';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'प्रश्न $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'मैं इसे जवाब के रूप में नहीं समझ सका; कुछ भी सहेजा नहीं गया। 0–4 का कोई अंक या कोई विकल्प लिखें। वही सवाल फिर पूछ रहा हूँ।';

  @override
  String get chatPssCancelled => 'PSS-10 रद्द किया गया। कुछ भी सहेजा नहीं गया।';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 पूरा हुआ। कुल: $total/40। आपकी मंज़ूरी मिलते ही सहेज दूँगा:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'प्रश्न $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'कुल: $total/40 (प्रश्न 4, 5, 7 और 8 का अंक उलटा गिना जाता है)';
  }

  @override
  String get chatEditKindMed => 'दवा/सप्लीमेंट योजना';

  @override
  String get chatEditKindHabit => 'आदत';

  @override
  String get chatEditKindGoal => 'लक्ष्य';

  @override
  String get chatEditKindGratitude => 'कृतज्ञता पंक्ति';

  @override
  String get chatEditKindWater => 'पानी का रिकॉर्ड';

  @override
  String get chatEditKindSleep => 'नींद का रिकॉर्ड';

  @override
  String get chatEditKindExpense => 'खर्च का रिकॉर्ड';

  @override
  String get chatEditKindIncome => 'आय का रिकॉर्ड';

  @override
  String get chatEditKindMood => 'मनोदशा का रिकॉर्ड';

  @override
  String get chatEditKindLab => 'लैब रिकॉर्ड';

  @override
  String get chatEditKindPlan => 'तिमाही योजना';

  @override
  String get chatEditAnyKind => 'बदला जा सकने वाला रिकॉर्ड';

  @override
  String get chatEditBulk =>
      'मैं एक साथ बहुत कुछ नहीं हटाता। कोई एक रिकॉर्ड बताएँ (जैसे “delete the last medication”) या सेटिंग्स से सारा डेटा मिटाएँ। मैंने कुछ नहीं हटाया।';

  @override
  String get chatEditLastUntracked =>
      'मैंने जो आख़िरी रिकॉर्ड लिखा, वह ऐसे प्रकार का है जिसे चैट से नहीं हटाया जा सकता (पानी, नींद, खर्च, मनोदशा, लैब…); मैंने कोई और रिकॉर्ड नहीं हटाया। उसे उसकी स्क्रीन से हटाएँ। मैंने कुछ नहीं बदला।';

  @override
  String get chatEditMulti =>
      'आपने एक से ज़्यादा प्रकार बताए; कौन-सा? एक ही प्रकार बताएँ। मैंने कुछ नहीं बदला।';

  @override
  String get chatEditNeedKind =>
      'मैं क्या सुधारूँ? प्रकार बताएँ (जैसे “make the goal 12”, “make the dose 10 mg”)। मैंने कुछ नहीं बदला।';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'मैं चैट से $kind नहीं हटा सकता: यह कई जगह लिखा जाता है और सुरक्षित रूप से वापस नहीं किया जा सकता। इसे उसकी स्क्रीन से हटाएँ। मैंने कुछ नहीं बदला।';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'मैं चैट से $kind नहीं सुधार सकता: यह कई जगह लिखा जाता है और सुरक्षित रूप से वापस नहीं किया जा सकता। इसे उसकी स्क्रीन से सुधारें। मैंने कुछ नहीं बदला।';
  }

  @override
  String chatEditNone(String kind) {
    return 'इस सत्र में चैट से लिखा मुझे कोई $kind नहीं मिला। मैंने कुछ नहीं बदला।';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'एक से ज़्यादा रिकॉर्ड हैं; किसे हटाऊँ? संख्या या नाम लिखें (या रद्द करने के लिए “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'एक से ज़्यादा रिकॉर्ड हैं; किसे सुधारूँ? संख्या या नाम लिखें (या रद्द करने के लिए “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'चुनाव समझ नहीं आया; मैंने कुछ नहीं बदला। चाहें तो दोबारा बताएँ।';

  @override
  String get chatEditCancelled => 'ठीक है, रद्द किया; मैंने कुछ नहीं बदला।';

  @override
  String get chatEditChanged =>
      'वह रिकॉर्ड अब नहीं है या बाद में बदल गया है; मैंने उसे नहीं छुआ।';

  @override
  String get chatEditHabitHasLogs =>
      'इस आदत के चिह्नित दिन हैं; हटाने पर वे हमेशा के लिए मिट जाएँगे। इसे आदतें स्क्रीन से हटाएँ। मैंने इसे नहीं छुआ।';

  @override
  String get chatEditGoalProgress =>
      'इस लक्ष्य में प्रगति दर्ज है; हटाने पर वह भी मिट जाएगी। इसे लक्ष्य स्क्रीन से हटाएँ। मैंने इसे नहीं छुआ।';

  @override
  String get chatEditNeedDose =>
      'नई खुराक इकाई के साथ लिखें (जैसे “make the dose 10 mg”)। मैंने कुछ नहीं बदला।';

  @override
  String get chatEditNeedNumber =>
      'नया मान एक संख्या के रूप में लिखें (जैसे “make the goal 12”)। मैंने कुछ नहीं बदला।';

  @override
  String get chatEditDeleteTitle =>
      'क्या आप इस रिकॉर्ड को हटाने की पुष्टि करते हैं? इसे वापस नहीं किया जा सकता:';

  @override
  String get chatEditFixTitle => 'क्या आप इस बदलाव की पुष्टि करते हैं?';

  @override
  String get chatConfirmDelete => 'हटाएँ';

  @override
  String get chatConfirmFix => 'बदलें';

  @override
  String get chatCancelEdit => 'रद्द करें';

  @override
  String get chatDeletedOk => 'हटा दिया गया।';

  @override
  String get chatFixedOk => 'बदल दिया गया।';

  @override
  String get chatEditNotDone =>
      'कुछ नहीं बदला: रिकॉर्ड अब नहीं है या बाद में बदल गया है।';

  @override
  String chatDelRow(String item) {
    return 'हटाया जाएगा: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'स्वास्थ्य डेटा: आपकी दवा योजना से हमेशा के लिए हटा दिया जाएगा। यह चिकित्सकीय सलाह नहीं है; कोई दवा बंद करने से पहले अपने डॉक्टर से बात करें।';

  @override
  String get chatDelTracesRow =>
      'इससे बना सब कुछ (दिन के कुल, जुड़ी प्रविष्टियाँ) साथ में हटा दिया जाएगा। इसे वापस नहीं किया जा सकता।';

  @override
  String get chatEditBlocked =>
      'मैंने कुछ नहीं हटाया: उसी प्रविष्टि पर आपका अपना नोट या कारक हैं। कृपया उसकी स्क्रीन से हटाएँ।';

  @override
  String get chatEraseUnfinished =>
      'हटाना शुरू हुआ, पर पूरा नहीं हुआ। बाकी अगली बार ऐप खुलने पर जारी रहेगा।';

  @override
  String get chatEraseNotStarted =>
      'हटाना शुरू नहीं हो सका, कुछ भी नहीं हटाया गया। आप फिर से कोशिश कर सकते हैं।';

  @override
  String get chatEraseGone =>
      'यह प्रविष्टि अब मौजूद नहीं है या बाद में बदल गई है।';

  @override
  String chatFixRow(String item, String to) {
    return 'बदलेगा: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => 'फ़िल्म / सीरीज़';

  @override
  String get chatLifestyleCatRead => 'किताब';

  @override
  String get chatLifestyleCatPlay => 'गेम';

  @override
  String get chatLifestyleCatHobby => 'शौक';

  @override
  String get chatLifestyleStatusDone => 'पूरा';

  @override
  String get chatLifestyleStatusProgress => 'जारी';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'जीवनशैली सूची: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title” आपकी जीवनशैली सूची में पहले से है; दोबारा नहीं जोड़ा।';
  }

  @override
  String get chatAskLifestyleTitle =>
      'मैं नाम समझ नहीं पाया, इसलिए कुछ सहेजा नहीं। उदाहरण: मैंने Severance देखी · मैंने Dune पढ़ना शुरू किया · शौक: शतरंज';

  @override
  String get chatEditKindLifestyle => 'जीवनशैली प्रविष्टि';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'मैं चैट से जीवनशैली प्रविष्टि नहीं बदल सकता। उसे हटाएँ और सही जानकारी के साथ दोबारा जोड़ें। मैंने कुछ नहीं बदला।';

  @override
  String get backupFileUnusable =>
      'इस बैकअप फ़ाइल का उपयोग नहीं किया जा सका। कृपया फ़ाइल की जाँच करें और दोबारा प्रयास करें।';

  @override
  String get fullExportRowTitle => 'मेरा सारा डेटा डाउनलोड करें (पढ़ने योग्य)';

  @override
  String get fullExportIntro =>
      'अपना सारा डेटा सादी, पढ़ने योग्य फ़ाइलों में एक ZIP फ़ाइल के रूप में पाएँ। यह आपका डेटा पढ़ने और कहीं और ले जाने के लिए है; इसे ऐप में वापस बहाल नहीं किया जा सकता।';

  @override
  String get fullExportWarning =>
      'यह फ़ाइल एन्क्रिप्टेड नहीं है। इसमें आपका स्वास्थ्य और वित्त डेटा है। ध्यान रखें कि इसे कहाँ सहेजते हैं और किसे भेजते हैं।';

  @override
  String get fullExportButton => 'फ़ाइल बनाएँ और साझा करें';

  @override
  String get fullExportWorking => 'आपकी फ़ाइल तैयार हो रही है…';

  @override
  String get fullExportError =>
      'फ़ाइल नहीं बन सकी। कुछ भी नहीं बदला। फिर से कोशिश करें।';

  @override
  String get fullExportReadme =>
      'LifeOS - आपके सारे डेटा का पढ़ने योग्य एक्सपोर्ट\n=============================================\nयह ZIP आपके डेटा की सादी, बिना एन्क्रिप्शन वाली कॉपी है, ताकि आप इसे पढ़ सकें और कहीं और ले जा सकें। इसमें स्वास्थ्य और वित्त की जानकारी है: इसे सावधानी से रखें।\n- manifest.json हर फ़ाइल, उसकी पंक्तियों की संख्या और क्या छोड़ा गया व क्यों, सूचीबद्ध करती है।\n- db/<table>.json: हर डेटाबेस टेबल के लिए एक JSON ऐरे।\n- boxes/<box>.json: ऐप के हर स्टोरेज बॉक्स के लिए कुंजी और मान के जोड़ों का एक JSON ऐरे।\n- गोपनीय जानकारी, कुंजियाँ, कैश और सिस्टम रिकॉर्ड शामिल नहीं हैं (manifest देखें)।\n- इस फ़ाइल को ऐप में बहाल नहीं किया जा सकता। इसके लिए एन्क्रिप्टेड ट्रांसफ़र फ़ाइल का उपयोग करें।\n';

  @override
  String get consentTitle => 'अनुमतियाँ';

  @override
  String get consentRequiredBadge => 'इस अनुरोध के लिए ज़रूरी';

  @override
  String get consentAiTitle => 'AI को भेजना';

  @override
  String get consentAiBody =>
      'आप जो टेक्स्ट लिखते हैं, वह LifeOS सर्वर के ज़रिए AI प्रदाता को भेजा जाता है, ताकि वह जवाब दे सके या उसे प्रविष्टियों में बदल सके। उसमें आपकी लिखी सेहत या दूसरी संवेदनशील जानकारी हो सकती है, और उसे अमेरिका में प्रोसेस किया जाता है। भेजने के बाद उसे वापस नहीं लिया जा सकता।';

  @override
  String get consentAiGrant => 'AI को भेजने की अनुमति दें';

  @override
  String get consentAiWithdraw => 'AI अनुमति वापस लें';

  @override
  String get consentAiReconsent => 'AI अनुमति की दोबारा पुष्टि करें';

  @override
  String get consentHealthTitle => 'सेहत का डेटा';

  @override
  String get consentHealthBody =>
      'आप अपने हेल्थ प्लेटफ़ॉर्म के डेटा को ऐप में प्रोसेस करने की अनुमति देते हैं।';

  @override
  String get consentHealthGrant => 'सेहत के डेटा की अनुमति दें';

  @override
  String get consentHealthWithdraw => 'सेहत की अनुमति वापस लें';

  @override
  String get consentHealthReconsent => 'सेहत की अनुमति की दोबारा पुष्टि करें';

  @override
  String get consentCrashTitle => 'क्रैश रिपोर्ट';

  @override
  String get consentCrashBody =>
      'ऐप क्रैश होने पर निजी सामग्री के बिना एक तकनीकी रिपोर्ट भेजी जाती है।';

  @override
  String get consentCrashGrant => 'क्रैश रिपोर्ट की अनुमति दें';

  @override
  String get consentCrashWithdraw => 'क्रैश रिपोर्ट की अनुमति वापस लें';

  @override
  String get consentCrashReconsent =>
      'क्रैश रिपोर्ट की अनुमति की दोबारा पुष्टि करें';

  @override
  String get consentExternalTitle => 'बाहरी AI पहुँच';

  @override
  String get consentExternalBody =>
      'आप किसी बाहरी AI टूल को अपने चुने हुए सारांशों तक पहुँचने की अनुमति देते हैं।';

  @override
  String get consentExternalGrant => 'बाहरी पहुँच की अनुमति दें';

  @override
  String get consentExternalWithdraw => 'बाहरी पहुँच की अनुमति वापस लें';

  @override
  String get consentExternalReconsent =>
      'बाहरी पहुँच की अनुमति की दोबारा पुष्टि करें';

  @override
  String get consentUsageTitle => 'पहले महीने की गिनती';

  @override
  String get consentUsageBody =>
      'इससे हमें पता चलता है कि पहले महीने में LifeOS काम का है या नहीं। हमारे सर्वर पर सिर्फ़ चार निशान जाते हैं: आपकी पहली सहेजी गई प्रविष्टि, और क्या आप अगले दिन, दिन 7 से 13 के बीच और दिन 30 से 36 के बीच ऐप फिर खोलते हैं, हर एक के साथ वह हफ़्ता जब आपने शुरू किया और वह दिन जब निशान हम तक पहुँचा। ये आपके खाते से जुड़े होते हैं और ज़्यादा से ज़्यादा 90 दिन रखे जाते हैं। आपकी गिनती तभी होती है जब आप अपनी पहली प्रविष्टि के दिन तक इसकी अनुमति दें। कोई सामग्री नहीं, कोई रकम नहीं, कोई स्वास्थ्य डेटा नहीं। बंद करने पर, अगली बार जब आपके साइन इन रहते ऐप हमारे सर्वर तक पहुँचता है तब भेजा गया हटा दिया जाता है, और इस खाते की गिनती दोबारा नहीं होती। ऐप दोनों हालत में एक जैसा चलता है।';

  @override
  String get consentUsageGrant => 'गिनती की अनुमति दें';

  @override
  String get consentUsageWithdraw => 'गिनती रोकें';

  @override
  String get consentUsageReconsent => 'गिनती की फिर से पुष्टि करें';

  @override
  String get consentNotNow => 'अभी नहीं';

  @override
  String get consentStatusNotAsked => 'बंद';

  @override
  String get consentStatusGranted => 'चालू';

  @override
  String get consentStatusWithdrawn => 'वापस ली गई';

  @override
  String get consentStatusNeedsReconsent =>
      'टेक्स्ट बदल गया है, कृपया दोबारा पुष्टि करें';

  @override
  String get consentStatusOtherAccount => 'इस खाते के लिए बंद';

  @override
  String get consentScopeFinance => 'पैसों से जुड़े टेक्स्ट';

  @override
  String get consentScopeRelationships => 'रिश्तों के नोट';

  @override
  String get consentAiTasksTitle => 'AI सुविधाएँ';

  @override
  String get consentTaskAsk => 'चैट';

  @override
  String get consentTaskJournalExtract => 'डायरी से प्रविष्टियाँ';

  @override
  String get consentTaskMetricsExtract => 'माप से प्रविष्टियाँ';

  @override
  String get consentTaskOpen => 'चालू';

  @override
  String get consentTaskClosed => 'बंद';

  @override
  String get consentExtractionNeedsBoth =>
      'इस सुविधा को सेहत और पैसों की दोनों अनुमतियाँ एक साथ चाहिए; एक भी कम हो तो यह बंद रहती है।';

  @override
  String get consentGrantFinance => 'पैसों से जुड़े टेक्स्ट की अनुमति दें';

  @override
  String get consentGrantRelationships => 'रिश्तों के नोट की अनुमति दें';

  @override
  String get consentOutcomeSignedOut => 'इस अनुमति के लिए पहले साइन इन करें।';

  @override
  String get consentOutcomeStorageFailed =>
      'फ़ैसला सहेजा नहीं जा सका; अनुमति चालू नहीं हुई।';

  @override
  String get consentOutcomeServerPending =>
      'सहेज लिया गया, पर सर्वर तक नहीं पहुँचा; ऐप दोबारा खुलने, फिर से साइन इन करने या यह स्क्रीन खुलने पर दोबारा कोशिश होगी।';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'अनुमति बंद कर दी गई, पर रिकॉर्ड सहेजा नहीं जा सका; ऐप दोबारा खुलने पर फिर जाँचें।';

  @override
  String get privacyConsentCardTitle => 'अनुमतियाँ';

  @override
  String get privacyConsentCardBody =>
      'देखें और बदलें कि LifeOS AI, सेहत के डेटा, क्रैश रिपोर्ट और बाहरी पहुँच के साथ क्या कर सकता है। हर अनुमति अलग है और आपके चालू करने तक बंद रहती है।';

  @override
  String get privacyConsentCardButton => 'अनुमतियाँ प्रबंधित करें';

  @override
  String get appFailureNetworkWhat =>
      'आप ऑफ़लाइन हैं, इसलिए इंटरनेट तक नहीं पहुँचा जा सका।';

  @override
  String get appFailureNetworkSafe => 'आपका डेटा इस डिवाइस पर सुरक्षित है।';

  @override
  String get appFailureNetworkAction =>
      'अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get appFailureSessionWhat => 'आपका सत्र समाप्त हो गया है।';

  @override
  String get appFailureSessionSafe => 'यहाँ सहेजा गया कुछ भी खोया नहीं है।';

  @override
  String get appFailureSessionAction => 'जारी रखने के लिए फिर से साइन इन करें।';

  @override
  String get appFailureRateLimitedWhat => 'कम समय में बहुत अधिक अनुरोध हुए।';

  @override
  String get appFailureRateLimitedSafe => 'आपका डेटा इस डिवाइस पर सुरक्षित है।';

  @override
  String get appFailureRateLimitedAction => 'थोड़ी देर रुकें, फिर कोशिश करें।';

  @override
  String get appFailureConflictWhat => 'यह उसी समय कहीं और बदल गया।';

  @override
  String get appFailureConflictSafe =>
      'दोनों संस्करण टकरा गए; इस डिवाइस का संस्करण अब भी मौजूद है।';

  @override
  String get appFailureConflictAction =>
      'नवीनतम संस्करण देखने के लिए रीलोड करें, ज़रूरत हो तो बदलाव दोबारा करें।';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'हम पुष्टि नहीं कर पाए कि यह पूरा हुआ या नहीं।';

  @override
  String get appFailureOutcomeUnknownSafe =>
      'आपकी प्रविष्टि अब भी इस डिवाइस पर है।';

  @override
  String get appFailureOutcomeUnknownAction =>
      'दोबारा करने से पहले अपनी सूची देखें; हो सकता है यह पहले ही सहेजा जा चुका हो।';

  @override
  String get appFailureStorageWhat =>
      'यह डिवाइस अपना सुरक्षित स्टोरेज पढ़ या लिख नहीं सका।';

  @override
  String get appFailureStorageSafe => 'हमने कुछ भी नहीं हटाया।';

  @override
  String get appFailureStorageAction =>
      'जगह खाली करें या ऐप फिर से शुरू करें, फिर कोशिश करें।';

  @override
  String get appFailureValidationWhat => 'कुछ जानकारी मान्य नहीं है।';

  @override
  String get appFailureValidationSafe =>
      'अभी कुछ भी सहेजा नहीं गया और कुछ खोया भी नहीं।';

  @override
  String get appFailureValidationAction =>
      'जानकारी ठीक करें और फिर कोशिश करें।';

  @override
  String get appFailureUnknownWhat => 'कुछ अनपेक्षित गड़बड़ हो गई।';

  @override
  String get appFailureUnknownSafe =>
      'कुछ भी हटाया नहीं गया; हो सकता है आपका आखिरी बदलाव सहेजा न गया हो।';

  @override
  String get appFailureUnknownAction =>
      'ऐप फिर से शुरू करें। समस्या बनी रहे तो सहायता से संपर्क करें।';

  @override
  String get consentCardTitle => 'अनुमति ज़रूरी है';

  @override
  String consentCardBody(String classes) {
    return 'इस अनुरोध में इन क्षेत्रों का डेटा है: $classes। भेजने से पहले अनुमति देनी होगी।';
  }

  @override
  String get consentCardOpen => 'अनुमतियाँ खोलें';

  @override
  String get consentCardClassNormal => 'सामान्य';

  @override
  String get consentCardClassHealth => 'स्वास्थ्य';

  @override
  String get consentCardClassFinance => 'वित्त';

  @override
  String get consentCardClassRelationships => 'रिश्ते';

  @override
  String get settingsGroupAccount => 'खाता';

  @override
  String get settingsGroupMyData => 'मेरा डेटा';

  @override
  String get settingsGroupPrivacyConsent => 'गोपनीयता और सहमति';

  @override
  String get settingsGroupAppearanceLanguage => 'दिखावट और भाषा';

  @override
  String get settingsGroupSubscription => 'सदस्यता';

  @override
  String get nehirTabToday => 'आज';

  @override
  String get nehirTabDiscover => 'एक्सप्लोर';

  @override
  String get nehirTabInsights => 'विश्लेषण';

  @override
  String get nehirTabMe => 'मैं';

  @override
  String get nehirZoomLabel => 'दृश्य';

  @override
  String get nehirZoomDay => 'दिन';

  @override
  String get nehirZoomWeek => 'सप्ताह';

  @override
  String get nehirZoomMonth => 'महीना';

  @override
  String get nehirTodayButton => 'आज';

  @override
  String get nehirGoToDate => 'तारीख पर जाएँ';

  @override
  String get nehirPastInfo =>
      'बीता दिन: केवल देखने के लिए। पूरा करें/छोड़ें सिर्फ़ आज के लिए उपलब्ध है।';

  @override
  String get nehirFutureInfo =>
      'आने वाला दिन: केवल देखने के लिए। पूरा करें/छोड़ें सिर्फ़ आज के लिए उपलब्ध है।';

  @override
  String get nehirStatusPlanned => 'नियोजित';

  @override
  String get nehirStatusDetected => 'पहचाना गया · पुष्टि की प्रतीक्षा';

  @override
  String get nehirStatusConfirmed => 'पुष्टि हो चुकी';

  @override
  String get nehirStatusDone => 'पूरा हुआ';

  @override
  String get nehirStatusDevice => 'डिवाइस से';

  @override
  String get nehirStatusSkipped => 'छोड़ा गया';

  @override
  String get nehirStatusPrefix => 'स्थिति';

  @override
  String get nehirComplete => 'पूरा करें';

  @override
  String get nehirSkip => 'छोड़ें';

  @override
  String get nehirGroupUntimed => 'किसी भी समय';

  @override
  String get nehirEmptyDay => 'इस दिन के लिए कुछ दर्ज नहीं है';

  @override
  String get nehirEmptyDayHint =>
      'जब आप कोई दिनचर्या जोड़ेंगे या किसी प्रविष्टि की पुष्टि करेंगे, तो वह यहाँ दिखेगी।';

  @override
  String get nehirEmptyWeek => 'इस सप्ताह कुछ दर्ज नहीं है';

  @override
  String get nehirLoadError => 'रिकॉर्ड पढ़े नहीं जा सके';

  @override
  String get nehirSourceManual => 'आपने स्वयं दर्ज किया';

  @override
  String get nehirSourceImport => 'आयात किया गया';

  @override
  String get nehirSourceHealth => 'स्वास्थ्य डेटा';

  @override
  String get nehirSourceCalendar => 'कैलेंडर';

  @override
  String get nehirSourcePhoto => 'फ़ोटो';

  @override
  String get nehirSourceAi => 'टेक्स्ट से निकाला गया';

  @override
  String get nehirSourcePrefix => 'स्रोत';

  @override
  String get nehirRoutineSource => 'दिनचर्या';

  @override
  String get nehirAreasTitle => 'क्षेत्र';

  @override
  String get nehirAreaFinance => 'वित्त';

  @override
  String get nehirAreaHealth => 'स्वास्थ्य';

  @override
  String get nehirAreaEducation => 'शिक्षा और काम';

  @override
  String get nehirAreaLife => 'जीवन';

  @override
  String get nehirAreaAssets => 'संपत्तियाँ';

  @override
  String get nehirKindExpense => 'खर्च';

  @override
  String get nehirKindIncome => 'आय';

  @override
  String get nehirKindWater => 'पानी';

  @override
  String get nehirKindSleep => 'नींद';

  @override
  String get nehirKindCaffeine => 'कैफ़ीन';

  @override
  String get nehirKindWorkout => 'वर्कआउट';

  @override
  String get nehirKindSteps => 'कदम';

  @override
  String get nehirKindMood => 'मनोदशा';

  @override
  String get nehirKindBill => 'बिल';

  @override
  String get nehirKindAppointment => 'अपॉइंटमेंट';

  @override
  String get nehirKindWarranty => 'वारंटी';

  @override
  String get nehirKindReceipt => 'रसीद';

  @override
  String get nehirKindUnknown => 'समझ नहीं आया';

  @override
  String get nehirInputHint => 'बताएँ या पूछें…';

  @override
  String get nehirSend => 'भेजें';

  @override
  String get nehirNotUnderstood =>
      'मैं इसे समझ नहीं पाया। कोई प्रविष्टि लिखें (जैसे \"450 TL at the market today\") या कोई सवाल (जैसे \"my bills in the next 14 days?\")।';

  @override
  String get nehirOutOfScope =>
      'मैं इसका उत्तर आपके स्थानीय रिकॉर्ड से नहीं दे सकता। आप सिर्फ़ पुष्टि किए गए बिल, अपॉइंटमेंट और वारंटी के बारे में पूछ सकते हैं।';

  @override
  String get nehirClose => 'बंद करें';

  @override
  String get nehirAnswerSources => 'स्रोत रिकॉर्ड';

  @override
  String get nehirAskedLabel => 'आपका सवाल';

  @override
  String get nehirNoWriteNote => 'सवाल सहेजा नहीं गया।';

  @override
  String nehirPendingTitle(int n) {
    return 'पुष्टि की प्रतीक्षा में $n';
  }

  @override
  String get nehirPendingNote =>
      'ड्राफ़्ट रिकॉर्ड नहीं होते: पुष्टि करने तक वे किसी सारांश में शामिल नहीं होते। ऐप बंद होने पर भी वे बने रहते हैं।';

  @override
  String get nehirUnderstood => 'मैंने क्या समझा';

  @override
  String get nehirFieldKind => 'प्रकार';

  @override
  String get nehirFieldAmount => 'राशि';

  @override
  String get nehirFieldDate => 'तारीख';

  @override
  String get nehirDateMissing => 'तारीख? (चुनी नहीं गई)';

  @override
  String get nehirDateAskHint =>
      'इस प्रकार के लिए तारीख ज़रूरी है; सुधारें से चुनें।';

  @override
  String get nehirDateIsSelectedDay => 'चुना हुआ दिन';

  @override
  String get nehirTimeNote =>
      'समय अलग से सहेजा नहीं जाता; वह मूल टेक्स्ट में रहता है।';

  @override
  String get nehirConfirm => 'पुष्टि करें';

  @override
  String get nehirFix => 'सुधारें';

  @override
  String get nehirDiscard => 'हटाएँ';

  @override
  String get nehirCheckedLabel => 'मैंने जाँच लिया, यह सही है';

  @override
  String get nehirLowConfidence => 'कम भरोसा: राशि और तारीख जाँचें।';

  @override
  String get nehirDetectedNotDone =>
      'सिर्फ़ पहचाना गया है; पुष्टि करने तक यह रिकॉर्ड नहीं है।';

  @override
  String get nehirTwinTitle => 'मिलता-जुलता रिकॉर्ड पहले से मौजूद है।';

  @override
  String get nehirTwinAdd => 'फिर भी जोड़ें';

  @override
  String get nehirSavedDuplicate =>
      'यह रिकॉर्ड पहले से था; दोबारा नहीं लिखा गया।';

  @override
  String get nehirRejectedWrite =>
      'सहेजा नहीं जा सका (मान अमान्य है)। कुछ भी सहेजा नहीं गया।';

  @override
  String get nehirCurrencyMismatch =>
      'मुद्रा आपकी प्रोफ़ाइल से मेल नहीं खाती; कुछ भी सहेजा नहीं गया।';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'मुद्रा समझ नहीं आई (समर्थित: TRY, USD, EUR); इसे सहेजा नहीं जाएगा। $button से टेक्स्ट बदलें।';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'आपके टेक्स्ट में $textCode है, प्रोफ़ाइल में $profileCode; इकाई बदले बिना इसे सहेजा नहीं जाएगा। $button से राशि या टेक्स्ट बदलें।';
  }

  @override
  String get nehirWriteError => 'त्रुटि हुई; प्रविष्टि वापस ले ली गई।';

  @override
  String get nehirSavedOk => 'सहेजा गया।';

  @override
  String get nehirFutureMeasureNote =>
      'आने वाले दिन पर प्रविष्टि नहीं, सिर्फ़ योजनाएँ होती हैं: वास्तविक खर्च या माप आने वाले दिन पर सहेजे नहीं जाते। आज या बीता दिन चुनें।';

  @override
  String nehirWillBeSavedOn(String target) {
    return '$target को सहेजा जाएगा।';
  }

  @override
  String get nehirFixTitle => 'प्रविष्टि सुधारें';

  @override
  String get nehirAmountField => 'राशि / मान';

  @override
  String get nehirPickDate => 'तारीख चुनें';

  @override
  String get nehirSave => 'सहेजें';

  @override
  String get nehirInvalidAmount => 'मान्य संख्या दर्ज करें।';

  @override
  String get nehirDetailTitle => 'प्रविष्टि का विवरण';

  @override
  String get nehirDetailRaw => 'मूल टेक्स्ट';

  @override
  String get nehirDetailConfirmedAt => 'पुष्टि का समय';

  @override
  String get nehirDetailConfidence => 'भरोसा';

  @override
  String get nehirDetailEdits => 'सुधार का इतिहास';

  @override
  String get nehirDetailNoEdits => 'कोई सुधार नहीं';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '1 रिकॉर्ड',
      zero: 'कोई रिकॉर्ड नहीं',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'लगभग $seconds सेकंड बाद फिर कोशिश करें।',
      one: 'लगभग $seconds सेकंड बाद फिर कोशिश करें।',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'लगभग $minutes मिनट बाद फिर कोशिश करें।',
      one: 'लगभग $minutes मिनट बाद फिर कोशिश करें।',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, $amount मिली';
  }

  @override
  String get smartQuestionTitle => 'आपके लिए एक सवाल';

  @override
  String smartQuestionShift(String metric) {
    return 'आज “$metric” सामान्य से अलग दिख रहा है। चैट में नोट जोड़ा जा सकता है।';
  }

  @override
  String smartQuestionGap(String metric) {
    return '“$metric” ज़्यादातर दिन दर्ज होता है, पर आज अभी तक नहीं हुआ। चैट में जोड़ा जा सकता है।';
  }

  @override
  String get smartQuestionAnswer => 'चैट खोलें';

  @override
  String get smartQuestionDismiss => 'अभी नहीं';

  @override
  String smartQuestionDraft(String metric) {
    return 'आज $metric';
  }

  @override
  String get guestMemoryTitle =>
      'अतिथि क्षेत्र की मेमोरी अपने खाते में ले जाएँ?';

  @override
  String get guestMemoryWhat =>
      'जब आप साइन इन किए बिना यह फ़ोन इस्तेमाल कर रहे थे, तब LifeOS ने अतिथि क्षेत्र में एक मेमोरी बनाई: आपकी प्रविष्टियों से बने नोट, उनके आपसी संबंध, और आपके बारे में बातें और विश्लेषण।';

  @override
  String guestMemoryCount(int count) {
    return 'ले जाई जा सकने वाली प्रविष्टियाँ: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'अतिथि क्षेत्र में रहने वाली प्रविष्टियाँ, क्योंकि आपके खाते में उसी चीज़ की अपनी प्रविष्टि है या उसकी मेमोरी भर चुकी है: $count।';
  }

  @override
  String get guestMemoryToThisAccount => 'कहाँ: यह खाता';

  @override
  String guestMemoryToAccount(String account) {
    return 'कहाँ: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'ले जाने पर ये सिर्फ़ इसी खाते की हो जाएँगी और अतिथि क्षेत्र से हट जाएँगी। इसे वापस नहीं किया जा सकता।';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'अलग रखने पर कुछ नहीं बदलता। आप इन्हें बाद में सेटिंग में “$screen” से ले जा सकते हैं।';
  }

  @override
  String get guestMemoryMoneyStays =>
      'पैसों के रिकॉर्ड दोनों ही स्थितियों में अतिथि क्षेत्र में रहते हैं। मेमोरी में मौजूद पैसों की बातें उसके साथ जाती हैं।';

  @override
  String get guestMemoryRecordsHere =>
      'अगर अतिथि क्षेत्र में प्रोफ़ाइल, डायरी या सेहत की प्रविष्टियाँ थीं, तो वे पहले से इसी खाते की हैं।';

  @override
  String get guestMemoryRecordsStay =>
      'अतिथि क्षेत्र की प्रोफ़ाइल, डायरी और सेहत की प्रविष्टियाँ अतिथि क्षेत्र में ही रहती हैं।';

  @override
  String get guestMemoryKeep => 'अलग रखें';

  @override
  String get guestMemoryMove => 'मेरे खाते में ले जाएँ';

  @override
  String get guestMemoryMoved => 'अतिथि क्षेत्र की मेमोरी अब आपके खाते में है।';

  @override
  String get guestMemoryUnfinished =>
      'ले जाना अभी पूरा नहीं हुआ है। LifeOS इसे अपने आप पूरा करेगा।';

  @override
  String get guestMemoryNotMoved =>
      'कुछ भी नहीं ले जाया गया। आप सेटिंग में फिर से कोशिश कर सकते हैं।';

  @override
  String get guestMemoryCardTitle => 'अतिथि क्षेत्र की मेमोरी';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price प्रति माह';
  }

  @override
  String get pw2TermsRenewal =>
      'जब तक आप रद्द नहीं करते, हर महीने अपने आप नवीनीकृत होती है।';

  @override
  String get pw2TermsTrialEnd =>
      'अगर स्टोर आपको मुफ़्त ट्रायल देता है, तो समय पर रद्द न करने पर वह खत्म होते ही सशुल्क मासिक सदस्यता बन जाता है। App Store पर खत्म होने से कम से कम 24 घंटे पहले और Google Play पर खत्म होने से पहले रद्द करें।';

  @override
  String get pw2TermsCancel =>
      'आप App Store या Google Play के सदस्यता अनुभाग में कभी भी रद्द कर सकते हैं। ऐप हटाने से सदस्यता रद्द नहीं होती।';

  @override
  String get pw2TermsImmediateStart =>
      'खरीदकर आप Premium को तुरंत शुरू करने का अनुरोध करते हैं। कानून में बताए गए मामलों में इसके बाद आप अनुबंध से हटने का अधिकार इस्तेमाल न कर पाएँ, ऐसा हो सकता है। आपके अनिवार्य अधिकार सुरक्षित हैं।';

  @override
  String aiDailyLimitNote(int count) {
    return 'प्रतिदिन अधिकतम $count एआई अनुरोध।';
  }

  @override
  String get rk1Title => 'आपका रिकवरी कोड';

  @override
  String get rk1Why =>
      'इस कोड से आप अपना सिंक किया हुआ डेटा नए फ़ोन पर खोल सकते हैं, भले ही पुराना फ़ोन आपके पास न हो।';

  @override
  String get rk1Keep =>
      'कोड को काग़ज़ पर लिखें और फ़ोन से अलग किसी जगह रखें। ऐसा पासवर्ड मैनेजर भी ठीक है जिसे आप इस फ़ोन के बिना भी खोल सकें।';

  @override
  String get rk1Avoid =>
      'स्क्रीनशॉट न लें, कोड को इस फ़ोन के किसी नोट में न रखें और किसी को न भेजें। हमारी टीम का कोई भी व्यक्ति आपसे यह कोड कभी नहीं माँगेगा।';

  @override
  String get rk1Lost =>
      'अगर कोड खो जाए, लेकिन आपका डेटा आपके किसी फ़ोन पर अब भी खुलता हो, तो वहाँ नया कोड बनाएँ। अगर ऐसा कोई फ़ोन भी न हो, तो आपका सिंक किया हुआ डेटा कोई नहीं खोल सकता, हम भी नहीं।';

  @override
  String get rk1Seen =>
      'हो सकता है किसी ने आपका पुराना कोड देख लिया हो। यह नया कोड उसकी जगह लेता है: अब से आप जो सिंक करेंगे, वह पुराने कोड से नहीं खुलेगा। कम से कम एक हफ़्ते तक, पुराना कोड आपके खाते के साइन-इन के साथ मिलकर आज से पहले सिंक किया गया डेटा अब भी खोलता है, इसलिए अपना साइन-इन सुरक्षित रखें। आपके दूसरे फ़ोन साइन आउट हो जाते हैं और तब तक सिंक नहीं करते जब तक आप उन्हें फिर से मंज़ूरी न दें। जो डेटा किसी ने पहले ही कॉपी कर लिया है, उसे वापस नहीं लिया जा सकता।';

  @override
  String get rk1Confirm =>
      'कोड एक बार फिर दर्ज करें, ताकि हम जाँच सकें कि आपने उसे सही लिखा है।';

  @override
  String get rk1Invalid =>
      'यह रिकवरी कोड नहीं लगता। इसे जाँचें और फिर से कोशिश करें।';

  @override
  String get rk1Newer =>
      'यह कोड LifeOS के नए संस्करण से बनाया गया है। इस फ़ोन पर ऐप अपडेट करें और फिर से कोशिश करें।';

  @override
  String get syncNeedsPairing =>
      'आपके खाते में पहले से एन्क्रिप्ट किया हुआ डेटा है। इसे इस फ़ोन पर खोलने के लिए, इस फ़ोन को किसी ऐसे फ़ोन से मंज़ूरी दें जो पहले से सिंक करता है, या अपना रिकवरी कोड डालें। कुछ भी बदला या भेजा नहीं गया।';

  @override
  String get syncRootConflict =>
      'इस फ़ोन में आपके खाते से अलग कुंजी है। सिंक रोक दिया गया है ताकि कुछ भी ओवरराइट न हो। इस फ़ोन पर आपका डेटा बना रहता है।';

  @override
  String get pairingCompareTitle => 'नया फ़ोन जोड़ें?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device” आपका सिंक किया हुआ डेटा खोलना चाहता है। हाँ तभी कहें जब वह फ़ोन भी यही कोड दिखाए: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'यह अनुरोध पहले ही इस्तेमाल हो चुका है। नए फ़ोन पर फिर से शुरू करें।';

  @override
  String get pairingRefusedExpired =>
      'इस अनुरोध की समय-सीमा खत्म हो गई है। नए फ़ोन पर फिर से शुरू करें।';

  @override
  String get pairingRefusedChanged =>
      'इस अनुरोध में कुछ बदल गया है, इसलिए कुछ भी साझा नहीं किया गया। नए फ़ोन पर फिर से शुरू करें।';

  @override
  String get pairingRefusedForeign => 'यह अनुरोध किसी दूसरे खाते का है।';

  @override
  String get pairingRefusedRepeated =>
      'इस फ़ोन के पास पहले से आपके सिंक किए हुए डेटा की पहुँच है।';

  @override
  String get pairingRefusedNotConfirmed =>
      'कोड की पुष्टि नहीं हुई, इसलिए कुछ भी साझा नहीं किया गया।';

  @override
  String get aiSourceFieldAmount => 'राशि';

  @override
  String get aiSourceFieldCurrency => 'मुद्रा';

  @override
  String get aiSourceFieldUnit => 'इकाई';

  @override
  String get aiSourceFieldType => 'प्रकार';

  @override
  String get aiSourceFieldPerson => 'व्यक्ति';

  @override
  String get aiSourceFieldDay => 'दिन';

  @override
  String get aiSourceFieldTime => 'समय';

  @override
  String aiSourceNotInText(String field) {
    return '$field: आपके लिखे में नहीं है';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '$field की पुष्टि करें: $value';
  }

  @override
  String get aiSourceRefused =>
      'सहेजा नहीं जाएगा: यह हिस्सा सहायक को निर्देश देता है';

  @override
  String get routePlanNotSaved =>
      'यह एक योजना लगती है, इसलिए कुछ भी सहेजा नहीं गया। जब यह हो जाए तब दोबारा लिखें।';

  @override
  String get routeNegationNotSaved =>
      'आपने कहा कि ऐसा नहीं हुआ, इसलिए कुछ भी सहेजा नहीं गया।';

  @override
  String get routeChangeAsk =>
      'पिछली प्रविष्टि बदलने के लिए उसे खोलें और वहीं सुधारें या हटाएँ। कुछ नया सहेजा नहीं गया।';

  @override
  String get routeQuestionOffline =>
      'AI बंद होने पर मैं सवालों का जवाब नहीं दे सकता। सवाल से कुछ भी सहेजा नहीं गया।';

  @override
  String get storyWorkoutCardio => 'कार्डियो';

  @override
  String get storyWorkoutStretch => 'स्ट्रेचिंग';

  @override
  String get storyWorkoutStrength => 'स्ट्रेंथ';

  @override
  String get storyWorkoutOther => 'अन्य वर्कआउट';

  @override
  String get storyMealBreakfast => 'नाश्ता';

  @override
  String get storyMealLunch => 'दोपहर का खाना';

  @override
  String get storyMealDinner => 'रात का खाना';

  @override
  String get storyMealSnack => 'स्नैक';

  @override
  String get storyBodyWeight => 'वज़न';

  @override
  String get storyBodyFat => 'शरीर की चर्बी';

  @override
  String get storyBodyWaist => 'कमर';

  @override
  String get storyBodyHips => 'कूल्हे';

  @override
  String get storyBodyChest => 'छाती';

  @override
  String get storyBodyNeck => 'गर्दन';

  @override
  String get storyVitalsPulse => 'नाड़ी';

  @override
  String get storyVitalsRestingPulse => 'आराम के समय नाड़ी';

  @override
  String get storyVitalsPressure => 'रक्तचाप';

  @override
  String get srcStateNotConnected => 'जुड़ा नहीं है';

  @override
  String get srcStateReading => 'पढ़ा जा रहा है…';

  @override
  String get srcStateOk => 'पढ़ लिया';

  @override
  String get srcStatePartial =>
      'आंशिक रूप से पढ़ा: कुछ प्रकारों की अनुमति नहीं है';

  @override
  String get srcStateRefused => 'पहुँच अस्वीकार';

  @override
  String get srcStateRevoked => 'पहुँच वापस ली गई';

  @override
  String get srcStateCancelled => 'रद्द किया गया';

  @override
  String get srcStateError => 'पढ़ा नहीं जा सका';

  @override
  String get srcStatePaused => 'रुका हुआ';

  @override
  String get srcNeverRead => 'अभी तक नहीं पढ़ा';

  @override
  String srcLastRead(String time) {
    return 'पिछली बार पढ़ा: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'नए $newCount · पहले से सहेजे $known · जाँचने हैं $conflicts · नहीं पढ़े गए $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'आपने पूर्ववत किए: $count';
  }

  @override
  String get srcReadNow => 'अभी पढ़ें';

  @override
  String get srcPause => 'रोकें';

  @override
  String get srcForget => 'भूल जाएँ';

  @override
  String get storyTrackerExists =>
      'इस नाम का माप आपके पास पहले से है। कुछ नया नहीं जोड़ा गया।';

  @override
  String get storyTrackerUnitDiffers =>
      'इस नाम का आपका माप किसी दूसरी इकाई का उपयोग करता है। इकाई जाँच लें।';

  @override
  String get storyTrackerUnchecked =>
      'आपके माप अभी पढ़े नहीं जा सके, इसलिए यह अभी नहीं जोड़ा जा सकता।';

  @override
  String get storyTrackerLimit =>
      'आप सक्रिय मापों की संख्या तक पहुँच गए हैं। दूसरा जोड़ने के लिए एक को संग्रहीत करें।';

  @override
  String storyBubbleExample(String text) {
    return 'उदाहरण, कुछ भी सहेजा नहीं जाता: $text';
  }

  @override
  String get storyBubbleClose => 'सुझाव बंद करें';

  @override
  String get storyOriginTitle => 'आपके शब्दों से';

  @override
  String get storyOriginSaid => 'आपके अपने शब्दों में';

  @override
  String get storyOriginFromSource => 'जुड़े स्रोत से';

  @override
  String get storyOriginInferred => 'कुछ मान ऐप ने भरे हैं';

  @override
  String get storyOriginComputed => 'ऐप ने अन्य रिकॉर्ड से बनाया';

  @override
  String get storyOriginUnconfirmed => 'बिना पूछे सहेजा गया';

  @override
  String get storyRoutineStateDone => 'हो गया';

  @override
  String get storyRoutineStateSkipped => 'छोड़ा गया';

  @override
  String get storyRoutineFreqDaily => 'हर दिन';

  @override
  String get storyRoutineFreqWeekdays => 'सोमवार से शुक्रवार';

  @override
  String get storyRoutineFreqDays => 'कुछ खास दिन';

  @override
  String get storyRoutineMinutesRange =>
      'मिनट 1 से 1440 के बीच पूर्ण संख्या होने चाहिए।';

  @override
  String get storyRoutineTimeNotATime => 'यह दिन का कोई समय नहीं है।';

  @override
  String get storyRoutineDaysAsked => 'कौन से दिन?';

  @override
  String get storyRoutineWhich =>
      'कौन सी दिनचर्या? आपकी किसी भी दिनचर्या से ये शब्द मेल नहीं खाए।';

  @override
  String get stripSave => 'सहेजें';

  @override
  String get stripDrop => 'छोड़ें';

  @override
  String get stripFix => 'सुधारें';

  @override
  String get stripUndo => 'पूर्ववत करें';

  @override
  String get stripSaveAgain => 'फिर से सहेजें';

  @override
  String get stripSaved => 'सहेजा गया';

  @override
  String get stripSavedWithoutAsking => 'बिना पूछे सहेजा गया';

  @override
  String get stripDropped => 'छोड़ा गया, कुछ नहीं सहेजा गया';

  @override
  String get stripUndone => 'पूर्ववत किया गया';

  @override
  String get stripRefused =>
      'नहीं सहेजा गया: ये मान निर्देशों से आए, आपकी कही बात से नहीं।';

  @override
  String get stripFailed =>
      'अभी तक नहीं सहेजा गया। फिर कोशिश करें; यह दो बार नहीं सहेजा जा सकता।';

  @override
  String get stripAsked => 'नहीं बताया';

  @override
  String stripCheckField(String field) {
    return '$field जाँचें';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'दूसरा अर्थ ($n / $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'पहले से सहेजा गया: $summary';
  }

  @override
  String get stripKeepExisting => 'सहेजा हुआ रखें';

  @override
  String get stripKeepBoth => 'दोनों रखें';

  @override
  String get stripReplace => 'बदलें';

  @override
  String get stripCurrencyUnclear =>
      'मुद्रा स्पष्ट नहीं है, इसलिए नहीं सहेजा गया।';

  @override
  String stripFromSource(String source) {
    return '$source से';
  }

  @override
  String get stripNoteDuplicate =>
      'यह एक बार सहेजा जा चुका है; कुछ नया नहीं सहेजा गया।';

  @override
  String get stripNoteForeignOwner => 'अभी दूसरा खाता खुला है; कुछ नहीं बदला।';

  @override
  String get stripNoteNoGate =>
      'इस फ़ोन पर यहाँ से सहेजना अभी तैयार नहीं है; कुछ नहीं सहेजा गया।';

  @override
  String get stripNoteInterfered =>
      'सहेजने के बाद यह प्रविष्टि बदली गई; कुछ पूर्ववत नहीं हुआ।';

  @override
  String get stripNoteExpired => 'यहाँ पूर्ववत करने में बहुत देर हो गई है।';

  @override
  String get stripNoteRejected => 'एक मान मान्य नहीं है; कुछ नहीं सहेजा गया।';

  @override
  String get stripNoteNotUnderstood => 'समझ नहीं आया; इससे कुछ नहीं सहेजा गया।';

  @override
  String get stripKindExpense => 'खर्च';

  @override
  String get stripKindMeasure => 'माप';

  @override
  String get stripKindPerson => 'व्यक्ति';

  @override
  String get stripFieldPersonName => 'नाम';

  @override
  String get stripFieldPersonCard => 'कौन-सा व्यक्ति?';

  @override
  String get stripPersonNew => 'एक नया व्यक्ति';

  @override
  String get stripFieldAmount => 'राशि';

  @override
  String get stripFieldDay => 'दिन';

  @override
  String get stripFieldTime => 'समय';

  @override
  String get stripFieldValue => 'मान';

  @override
  String get stripFieldNote => 'नोट';

  @override
  String get stripCurrency => 'मुद्रा';

  @override
  String get stripInvalid => 'यह मान्य मान नहीं है।';

  @override
  String get stripFixCancel => 'रद्द करें';

  @override
  String get stripFixDone => 'हो गया';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'पूर्ववत: $n प्रविष्टियाँ हटाई गईं।',
      one: 'पूर्ववत: $n प्रविष्टि हटाई गई।',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'फिर से भेजें';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'यह नोट शायद पहले ही सहेजा जा चुका है (सहेजते समय ऐप बंद हो गया): \"$text\"। जाँच लें, फिर दोबारा भेजें या हटाएँ।';
  }

  @override
  String get stripKeepSeparately => 'अलग रखें';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'नियम: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'इन शब्दों वाले सहेजे गए लेन-देन: $matching. पहले से इस श्रेणी में: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'दूसरी श्रेणी में, आपकी समीक्षा के लिए जैसे के तैसे: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'यह श्रेणी केवल नए लेन-देन को मिलेगी; सहेजे गए नहीं बदलेंगे।';

  @override
  String get storyFinanceRuleNoPreview =>
      'अभी सहेजा नहीं गया: पहले इस नियम का पूर्वावलोकन देखें।';

  @override
  String get storyFinanceRuleConflict =>
      'ये शब्द पहले से दूसरी श्रेणी में जाते हैं। पहले एक ही नियम रखें।';

  @override
  String get storyFinanceRuleTooGeneral =>
      'कोई दुकान या नोट का कोई शब्द बताएं; हर लेन-देन के लिए नियम नहीं बनाया जाता।';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'बजट: $category · $amount प्रति माह';
  }

  @override
  String get storyBudgetLimitOnly =>
      'केवल सीमा सहेजी जाती है; आपका खर्च आपके लेन-देन से गिना जाता है।';

  @override
  String get storyBudgetMonthOnly =>
      'बजट महीने के हिसाब से रखे जाते हैं। मासिक राशि लिखें; आपके लिए कुछ बदला नहीं जाता।';

  @override
  String storyBudgetExists(String category) {
    return '$category का बजट पहले से है। उसे बदलें या रखें; दूसरा नहीं बनाया जाता।';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'बचत लक्ष्य: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'यह आपके पैसों के लक्ष्यों में सहेजा जाता है, जीवन के लक्ष्यों में नहीं।';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'यह लक्ष्य $currency में रखा जाता है। किसी दूसरी मुद्रा में बदलाव नहीं किया जाता और कुछ भी बदला नहीं जाता।';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name के लिए पहले से एक बचत लक्ष्य है। इसे बदलें या रखें; दूसरा नहीं बनाया जाता।';
  }

  @override
  String get storyCategoryExists =>
      'इस नाम की श्रेणी आपके पास पहले से है। कुछ नया नहीं जोड़ा गया।';

  @override
  String get storyCategoryUnchecked =>
      'आपकी श्रेणियाँ अभी पढ़ी नहीं जा सकीं, इसलिए यह अभी नहीं जोड़ी जा सकती।';

  @override
  String get storyCategoryLimit =>
      'आप सक्रिय श्रेणियों की संख्या तक पहुँच गए हैं। दूसरी जोड़ने के लिए एक को संग्रहीत करें।';

  @override
  String get storyPlanCategoryNotFound =>
      'इस नाम की कोई श्रेणी आपके पास नहीं है। योजना केवल पहले से मौजूद श्रेणी में जोड़ी जाती है।';

  @override
  String get storyPlanUnchecked =>
      'आपकी श्रेणियाँ और योजनाएँ अभी पढ़ी नहीं जा सकीं, इसलिए यह योजना अभी नहीं जोड़ी जा सकती।';

  @override
  String get storyPlanExists =>
      'यह योजना आपके पास पहले से है। कुछ नया नहीं जोड़ा गया।';

  @override
  String get settingsDeleteNotDoneTitle => 'खाता हटाने की पुष्टि नहीं हुई';

  @override
  String get settingsDeleteNotDoneBody =>
      'हमारे सर्वर पर हटाना विफल रहा या इसकी पुष्टि नहीं हो सकी। इस फ़ोन पर आपके रिकॉर्ड नहीं मिटाए गए; केवल वे कुंजियाँ हटाई गईं जो आपने बाहरी डेटा सेवाओं के लिए खुद डाली थीं, इसलिए अगर आप उनका उपयोग करते हैं तो उन्हें फिर से जोड़ें। हमारे सर्वर पर आपका खाता और उसका डेटा भी बहुत संभव है कि अभी मौजूद हो, जब तक कि कनेक्शन टूटने या उसका जवाब आने से पहले सर्वर ने उन्हें पूरी तरह या आंशिक रूप से हटा न दिया हो। थोड़ी देर बाद फिर से कोशिश करें। अगर फिर भी न हो, तो सहायता को लिखें।';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'हटाने की पुष्टि नहीं हो सकी। इस फ़ोन पर आपका डेटा बना रहता है: जब तक हमारा सर्वर हटाने की पुष्टि नहीं करता, कुछ नहीं मिटता, और ऐप अगली बार शुरू होने पर फिर से पूछता है, जब तक आप इसी खाते में साइन इन हैं। फिर से कोशिश करें। बाहरी डेटा सेवाओं के लिए आपकी खुद डाली गई कुंजियाँ शायद पहले ही हटा दी गई हैं।';

  @override
  String get ageGateEraseGuestData => 'इस फ़ोन पर मेरा डेटा मिटाएँ';

  @override
  String get guestEraseDialogTitle => 'इस फ़ोन का डेटा मिटाएँ';

  @override
  String get guestEraseDialogIntro =>
      'आपने साइन इन नहीं किया है। अगर आपका कोई खाता है, तो वह बना रहेगा। उसे मिटाने के लिए पहले साइन इन करें। आपके रिकॉर्ड केवल इस फ़ोन पर हैं। अगर आप इन रिकॉर्ड को मिटाते हैं:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• इस फ़ोन पर ऐप में आपके रिकॉर्ड मिटा दिए जाते हैं, और बाहरी डेटा सेवाओं के लिए आपकी खुद डाली गई कुंजियाँ भी।';

  @override
  String get guestEraseDialogBulletBackups =>
      '• इस फ़ोन पर ऐप के अपने बैकअप भी मिटाए जा सकते हैं।';

  @override
  String get guestEraseButton => 'मिटाएँ';

  @override
  String get guestErasedSnack => 'इस फ़ोन पर आपके रिकॉर्ड मिटा दिए गए।';

  @override
  String get guestEraseFailedSnack =>
      'मिटाना पूरा नहीं हुआ। डेटा का कुछ हिस्सा शायद पहले ही हट चुका है। फिर से कोशिश करें।';

  @override
  String get settingsDeleteOtherAccountNow =>
      'अब किसी दूसरे खाते से साइन इन है, इसलिए हटाना जारी नहीं रहा।';

  @override
  String get settingsDeleteStoppedBody =>
      'आपका खाता हमारे सर्वर से हटा दिया गया है। लेकिन इस फ़ोन पर आपके रिकॉर्ड मिटाना पूरा नहीं हुआ; हो सकता है कि उनमें से कोई एक पढ़ा न जा सके। पहले फिर से कोशिश करें। अगर यह फिर रुक जाए, तो आप इस फ़ोन पर ऐप का सब कुछ मिटा सकते हैं।';

  @override
  String get settingsEraseEverythingButton => 'इस फ़ोन पर सब कुछ मिटाएँ';

  @override
  String get settingsEraseEverythingIntro =>
      'इस फ़ोन पर ऐप का रखा सब कुछ मिटा दिया जाता है और ऐप सेटअप से फिर शुरू होता है। फ़ोन की किसी और चीज़ को नहीं छुआ जाता।';

  @override
  String get settingsEraseEverythingOthers =>
      '• इसमें अतिथि क्षेत्र और इस फ़ोन पर इस्तेमाल हुए अन्य खातों के रिकॉर्ड भी शामिल हैं, अगर वे हों। जो रिकॉर्ड केवल इस फ़ोन पर हैं, उन्हें वापस नहीं लाया जा सकता।';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'सदस्यता: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'अपेक्षित नवीनीकरण, भुगतान नहीं: इसे खर्च नहीं गिना जाता।';

  @override
  String storySubscriptionExists(String name) {
    return '$name पहले से सहेजी गई है। राशि और दिन बदलें या इसे रखें; दूसरी नहीं बनाई जाती।';
  }

  @override
  String get storySubscriptionNoDay =>
      'शुल्क का दिन नहीं बताया गया; जब तक आप न दें, यह खाली रहेगा।';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'निवेश: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'यह वही राशि है जो आपने बताई। LifeOS कोई बाज़ार भाव नहीं खोजता।';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'आपका पोर्टफ़ोलियो $currency में रखा जाता है। राशि $currency में दें; कुछ भी बदला नहीं जाता।';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name पहले से आपके पोर्टफ़ोलियो में है। जो आपने बताया उससे बदलें या इसे रखें; दूसरा नहीं बनाया जाता।';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'नई चीज़: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name की वारंटी $date तक';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name के लिए अनुस्मारक: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'यह आपकी कौन-सी चीज़ है? जब तक आप एक नहीं चुनते, कुछ सहेजा नहीं जाता।';

  @override
  String get storyAssetNoThing =>
      'आपकी कोई भी चीज़ मेल नहीं खाती। पहले चीज़ जोड़ें; कुछ सहेजा नहीं गया।';

  @override
  String storyAssetOneReminder(String name) {
    return '$name के लिए यह अनुस्मारक पहले से है। इसकी तारीख बदलें या रखें; दूसरा नहीं बनाया जाता।';
  }

  @override
  String get storyStudyTypeCourse => 'कोर्स';

  @override
  String get storyStudyTypeBook => 'किताब';

  @override
  String get storyStudyNameTooLong =>
      'यह नाम बहुत लंबा है। अधिकतम 80 अक्षर रखें।';

  @override
  String get srcErrSignRule =>
      'चुनें कि यह स्टेटमेंट बाहर जाने वाला पैसा कैसे दिखाता है: माइनस से या प्लस से।';

  @override
  String get srcErrCurrency => 'इस स्टेटमेंट की मुद्रा चुनें।';

  @override
  String get srcErrEncrypted =>
      'यह फ़ाइल पासवर्ड से सुरक्षित है। कुछ भी नहीं पढ़ा गया।';

  @override
  String get srcErrNotStatement =>
      'यह फ़ाइल स्टेटमेंट के रूप में नहीं पढ़ी जा सकी। कुछ नहीं बदला।';

  @override
  String get srcErrNoTextPdf =>
      'इस PDF में कोई टेक्स्ट नहीं है, यह स्कैन जैसी लगती है। कुछ भी नहीं पढ़ा गया।';

  @override
  String get srcErrTooLarge => 'यह फ़ाइल बहुत बड़ी है। कुछ भी नहीं पढ़ा गया।';

  @override
  String get srcErrAccount => 'चुनें कि यह स्टेटमेंट किस खाते का है।';

  @override
  String get srcErrDateOrder =>
      'चुनें कि इस स्टेटमेंट की तारीखें कैसे लिखी हैं: पहले दिन या पहले महीना।';

  @override
  String get storyTaskStateOpen => 'करना है';

  @override
  String get storyTaskStateDone => 'हो गया';

  @override
  String get storyTaskDayPast =>
      'यह दिन लिखने के दिन से पहले का है। वही दिन या उसके बाद का दिन चुनें।';

  @override
  String get storyTaskDayWeek =>
      'यह दिन बताए गए हफ़्ते में नहीं है। उसी हफ़्ते का कोई दिन चुनें।';

  @override
  String get storyTaskCloseOnly =>
      'यह तभी सहेजा जाता है जब यह आपके किसी खुले काम को पूरा करे।';

  @override
  String get recordsPdfButton => 'पढ़ने योग्य PDF बनाएँ';

  @override
  String get recordsPdfHint =>
      'या अपने सभी रिकॉर्ड पढ़ने या प्रिंट करने के लिए एक PDF में पाएँ: प्रकार और दिन के अनुसार समूहित, मुफ़्त और बिना एन्क्रिप्शन के। PDF के शीर्षक अंग्रेज़ी में हैं और आपकी भाषा के कुछ अक्षर नहीं दिख सकते; ZIP निर्यात सब कुछ ठीक वैसा ही रखता है।';

  @override
  String get recordsPdfExportRow =>
      'मेरे सभी रिकॉर्ड का पढ़ने योग्य PDF (मुफ़्त)';

  @override
  String get recordsPdfTitle => 'मेरे रिकॉर्ड';

  @override
  String get recordsPdfFileIntro =>
      'इस फ़ाइल में LifeOS से आपके अपने रिकॉर्ड हैं। यह एन्क्रिप्ट नहीं है: इसे सुरक्षित जगह रखें।';

  @override
  String recordsPdfCreatedOn(String date) {
    return '$date को बनाया गया';
  }

  @override
  String get recordsPdfContents => 'विषय-सूची';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'प्रोफ़ाइल';

  @override
  String get recordsPdfGroupToday => 'दिन, नोट्स और सारांश';

  @override
  String get recordsPdfGroupRoutines => 'दिनचर्याएँ और आदतें';

  @override
  String get recordsPdfGroupGoals => 'लक्ष्य';

  @override
  String get recordsPdfGroupHealth => 'स्वास्थ्य';

  @override
  String get recordsPdfGroupNutrition => 'पोषण';

  @override
  String get recordsPdfGroupEducation => 'सीखना';

  @override
  String get recordsPdfGroupFinance => 'पैसा';

  @override
  String get recordsPdfGroupBelongings => 'सामान और वाहन';

  @override
  String get recordsPdfGroupMemory => 'मेमोरी';

  @override
  String get recordsPdfGroupRecords => 'रिकॉर्ड';

  @override
  String get recordsPdfGroupSettings => 'सेटिंग्स';

  @override
  String get recordsPdfGroupHistory => 'इतिहास और रखी गई प्रतियाँ';

  @override
  String get recordsPdfGroupOther => 'अन्य रिकॉर्ड';

  @override
  String get recordsPdfNoDate => 'कोई तारीख नहीं';

  @override
  String get recordsPdfDeleted => 'हटाया गया';

  @override
  String get recordsPdfNotInFile => 'इस फ़ाइल में नहीं';

  @override
  String get recordsPdfBinary => 'फ़ाइल सामग्री (ZIP निर्यात में)';

  @override
  String get recordsPdfUnreadableValue => 'पढ़ा नहीं जा सका (ZIP निर्यात में)';

  @override
  String get recordsPdfUnmapped =>
      'इन प्रकारों की अभी कोई जगह नहीं है; इनके रिकॉर्ड \"अन्य रिकॉर्ड\" में हैं:';

  @override
  String get recordsPdfIncomplete =>
      'ये प्रकार पढ़े नहीं जा सके और इस फ़ाइल में नहीं हैं:';

  @override
  String get recordsPdfYes => 'हाँ';

  @override
  String get recordsPdfNo => 'नहीं';

  @override
  String get recordsPdfScriptNote =>
      'कुछ पाठ ऐसी लिपि में है जिसे यह PDF नहीं दिखा सकता। पढ़ने योग्य ZIP निर्यात में वह ठीक वैसा ही है।';

  @override
  String searchTabRecords(int count) {
    return 'इतिहास ($count)';
  }

  @override
  String get searchReadyTitle => 'तैयार दृश्य';

  @override
  String get searchReadyWeek => 'पिछले 7 दिन';

  @override
  String get searchReadyMoney => 'वित्त, पिछले 30 दिन';

  @override
  String get searchReadyHealth => 'स्वास्थ्य, पिछले 7 दिन';

  @override
  String get searchRecordGone => 'यह रिकॉर्ड अब दिखाया नहीं जा सकता।';

  @override
  String get searchRecordRelated => 'संबंधित रिकॉर्ड';

  @override
  String get searchRecordOpenPlace => 'जहाँ सहेजा है वहाँ खोलें';

  @override
  String searchAnswerTotal(String amount) {
    return 'इन रिकॉर्ड का कुल: $amount';
  }

  @override
  String get storyHistoryOpen => 'आपके शब्दों से सहेजा गया';

  @override
  String get storyHistoryTitle => 'आपके शब्दों से सहेजा गया';

  @override
  String get storyHistoryEmpty =>
      'आपके शब्दों से अभी तक कुछ सहेजा नहीं गया है।';

  @override
  String get storyHistorySaved => 'सहेजा गया';

  @override
  String get storyHistoryChanged => 'सुधारा गया';

  @override
  String get storyHistoryDeleted => 'हटाया गया';

  @override
  String get storyHistoryCorrect => 'सुधारें';

  @override
  String get storyHistoryDeleteAsk =>
      'यह रिकॉर्ड हटाएँ? आप तुरंत बाद इसे पूर्ववत कर सकते हैं।';

  @override
  String get storyHistoryDone => 'हो गया';

  @override
  String get storyHistoryNotDone =>
      'इसे बदला नहीं जा सका। कुछ भी सहेजा नहीं गया।';

  @override
  String get storyHistoryUndoLate =>
      'तब से इसे फिर बदला गया है। कुछ भी वापस नहीं लिया गया।';

  @override
  String get storyHistoryAmount => 'राशि';

  @override
  String get storyHistoryNote => 'नोट';

  @override
  String get storyHistoryWords => 'या सुधार लिखें';

  @override
  String get storyHistoryValueOther => 'एक और विवरण सहेजा गया है';

  @override
  String get sickDayMark => 'मैं आज बीमार हूँ';

  @override
  String get sickDayMarked => 'आपने आज को बीमारी का दिन चिह्नित किया है।';

  @override
  String get sickDayUnmark => 'चिह्न हटाएँ';

  @override
  String get sickDayAsk =>
      'क्या आप इनमें से कुछ टालना चाहते हैं? आपके जवाब के बिना कुछ नहीं बदलेगा।';

  @override
  String get sickDayHow =>
      'काम और प्रोग्राम कल पर चले जाते हैं। रूटीन सिर्फ़ आज के लिए छोड़े जाते हैं।';

  @override
  String get sickDayPutOff => 'चुने हुए टालें';

  @override
  String get sickDayKeep => 'सब वैसे ही रखें';

  @override
  String sickDayCount(int count) {
    return 'आज टाले गए: $count';
  }

  @override
  String get sickDayNotAll => 'सब कुछ टाला नहीं जा सका। बाकी अभी भी यहाँ है।';

  @override
  String get storyTasksOpen => 'करना है';

  @override
  String get storyTasksDone => 'आज पूरे हुए';

  @override
  String get storyTasksLater => 'बाद में';

  @override
  String get assistantSaveSettingTitle => 'Siri सहेज सकता है';

  @override
  String get assistantSaveSettingSub =>
      'Siri से कही बातें चैट बॉक्स में आती हैं। आपकी हाँ के बिना कुछ नहीं सहेजा जाता।';

  @override
  String get assistantMemorySettingTitle => 'Siri आपकी मेमोरी से पूछ सकता है';

  @override
  String get assistantMemorySettingSub =>
      'आपके सवाल के साथ ऐप खोलता है। जवाब सिर्फ़ आपके अपने रिकॉर्ड से, स्रोतों के साथ आते हैं, और फ़ोन लॉक होने पर कभी नहीं।';

  @override
  String get periodAiAsk => 'AI को मुख्य बातें चुनने दें';

  @override
  String get periodAiLabel => 'AI ने चुना · हर संख्या आपके रिकॉर्ड से गिनी गई';

  @override
  String get periodAiNothing => 'यहाँ प्रमाण के साथ दिखाने लायक कुछ नहीं है।';

  @override
  String periodAiCount(String label, String value) {
    return '$label, रिकॉर्ड की संख्या: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: कुल $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: औसत $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: सबसे कम $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: सबसे ज़्यादा $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return 'स्रोत: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'लेन-देन';

  @override
  String get lifeTextFinUpcomingTitle => 'आने वाले भुगतान';

  @override
  String get lifeTextFinTxDetailTitle => 'लेन-देन';

  @override
  String get lifeTextFinLoadError => 'लोड नहीं हो सका।';

  @override
  String get lifeTextFinSectionsLabel => 'अनुभाग';

  @override
  String get lifeTextFinRulesRow => 'श्रेणी नियम';

  @override
  String get lifeTextFinCashflowRow => 'नकदी प्रवाह';

  @override
  String get lifeTextFinRemaining => 'शेष';

  @override
  String get lifeTextFinOver => 'अधिक';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · शेष';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'पिछले महीने, इसी दिन';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ अब तक पिछले महीने से $amount कम';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ अब तक पिछले महीने से $amount अधिक';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'इस महीने अभी कोई गतिविधि नहीं है।';

  @override
  String get lifeTextFinDueTitle => 'अभी देय';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title दर्ज हो गया।';
  }

  @override
  String get lifeTextFinGoalsSection => 'बचत और निवेश लक्ष्य';

  @override
  String get lifeTextFinNoGoals => 'अभी कोई लक्ष्य नहीं है।';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'पिछला महीना · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'सप्ताहांत चिंतन';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'इस सप्ताह आपने $total खर्च किए; सबसे बड़ा हिस्सा $top का था।';
  }

  @override
  String get lifeTextFinYesterday => 'कल';

  @override
  String get lifeTextFinNoTxToday => 'आज अभी कोई लेन-देन नहीं है।';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'आने वाले भुगतान · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'इस महीने कोई आने वाला भुगतान नहीं है।';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · शेष भुगतान';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n भुगतान',
      one: '$n भुगतान',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'देय';

  @override
  String get lifeTextFinNoPayments => 'अभी कोई भुगतान नहीं है।';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'आय $income · शेष $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'इस महीने अभी कोई लेन-देन नहीं है।';

  @override
  String get lifeTextFinBudgetImpact => 'बजट पर असर';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'इस महीने $amount बचे हैं';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '$amount अधिक';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month का बजट';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '$limit में से';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% खर्च · महीने का दिन $day ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat बजट से $amount अधिक है।';
  }

  @override
  String get lifeTextFinNoBudgets => 'अभी कोई बजट नहीं है।';

  @override
  String get lifeTextFinMethodFlat => 'निश्चित सीमाएँ';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'बजट पद्धति';

  @override
  String get lifeTextFinNoIncomeNote =>
      'इस महीने कोई आय दर्ज नहीं है; लक्ष्य की गणना नहीं हो सकती।';

  @override
  String get lifeTextFinAllAssigned => 'सारी आय आवंटित है।';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'अनावंटित: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return '$amount अधिक आवंटित';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · $amount अधिक';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'सप्ताह $n';
  }

  @override
  String get lifeTextFinTopMerchants => 'सबसे अधिक';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n खरीदारियाँ',
      one: '$n खरीदारी',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat का साप्ताहिक खर्च चार्ट';
  }

  @override
  String get lifeTextFinNoCategoryTx =>
      'इस महीने इस श्रेणी में कोई लेन-देन नहीं है।';

  @override
  String get lifeTextFinTotalGoalProgress => 'लक्ष्यों की कुल प्रगति';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n लक्ष्यों का औसत',
      one: '$n लक्ष्य का औसत',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'लक्ष्य पूरा हुआ।';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'इस गति से लगभग $when तक पूरा होगा';
  }

  @override
  String get lifeTextFinEtaNone =>
      'कोई मासिक योगदान नहीं; अनुमान नहीं लग सकता।';

  @override
  String get lifeTextFinEstimatedEnd => 'अनुमानित समाप्ति';

  @override
  String get lifeTextFinTargetDate => 'लक्ष्य तिथि';

  @override
  String get lifeTextFinNeededPerMonth =>
      'तिथि तक पहुँचने के लिए प्रति माह आवश्यक';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n संपत्तियाँ',
      one: '$n संपत्ति',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'आवंटन';

  @override
  String get lifeTextFinHoldings => 'होल्डिंग';

  @override
  String get lifeTextFinNoAssets => 'अभी कोई संपत्ति नहीं है।';

  @override
  String get lifeTextFinShare => 'पोर्टफोलियो में हिस्सा';

  @override
  String get lifeTextFinQuantity => 'मात्रा';

  @override
  String get lifeTextFinAvgCost => 'औसत लागत';

  @override
  String get lifeTextFinTotalCost => 'कुल लागत';

  @override
  String get lifeTextFinVsCost => 'लागत की तुलना में';

  @override
  String get lifeTextFinPricesDelayed => 'कीमतें देर से अपडेट हो सकती हैं।';

  @override
  String get lifeTextFinValuesUserEntered =>
      'मान आपके दर्ज किए गए डेटा पर आधारित हैं।';

  @override
  String get lifeTextFinMonthlyTotal => 'मासिक कुल (लगभग)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n सदस्यताएँ · ≈ $yearly प्रति वर्ष',
      one: '$n सदस्यता · ≈ $yearly प्रति वर्ष',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'अभी कोई सदस्यता नहीं है।';

  @override
  String get lifeTextFinDueBadge => 'देय';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'अगला: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/माह';

  @override
  String get lifeTextFinPerYear => '/वर्ष';

  @override
  String get lifeTextFinanceRecordTitle => 'वित्त प्रविष्टि';

  @override
  String get lifeTextFinanceRecordTag => 'कैसे जोड़ें';

  @override
  String get lifeTextFinanceRecordHow =>
      'चैट में अपना खर्च या आय लिखें, जैसे “किराने पर 640 खर्च किए”। चैट में + बटन से रसीद की फ़ोटो जोड़ सकते हैं।';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'अधूरी प्रविष्टियाँ';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'हो सकता है कोई पिछली प्रविष्टि अधूरी हो। उसे पूरा करने के लिए आगे बढ़ें।';

  @override
  String get lifeTextFinanceRecordResume => 'प्रविष्टि पूरी करें';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'श्रेणी नियम';

  @override
  String get lifeTextFinanceRulesIntro =>
      'जब कोई लेन-देन किसी नियम से मेल खाता है, तो वह अपने-आप उस श्रेणी में चला जाता है। नियम क्रम से जाँचे जाते हैं; पहला मेल जीतता है।';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total में से $active नियम चालू हैं',
      one: '$total में से $active नियम चालू है',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'अभी कोई नियम नहीं है।';

  @override
  String get lifeTextFinanceRulesOpContains => 'में शामिल है';

  @override
  String get lifeTextFinanceRulesOpEquals => 'के बराबर है';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'से शुरू होता है';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'श्रेणी हटाता है';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'प्राथमिकता $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'नकदी प्रवाह';

  @override
  String get lifeTextCashflowBeta => 'परीक्षण';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'साप्ताहिक निकासी';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'सप्ताह $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'अनुमानित साप्ताहिक निकासी का स्तंभ चार्ट। $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'अनुमानित निकासी सप्ताह $week में सबसे अधिक है: $amount।';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'आपकी संपत्तियाँ';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n आगामी कार्य',
      one: '$n आगामी कार्य',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'कोई आगामी कार्य नहीं';

  @override
  String get lifeTextAssetsEmptyNeutral => 'अभी कोई संपत्ति नहीं है।';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n कार्य',
      one: '$n कार्य',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'खरीद की तारीख';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'खरीद लागत';

  @override
  String get lifeTextAssetsKvWarranty => 'वारंटी समाप्त';

  @override
  String get lifeTextAssetsKvSerial => 'क्रम संख्या';

  @override
  String get lifeTextAssetsKvMileage => 'माइलेज';

  @override
  String get lifeTextAssetsInFinance => 'वित्त में दर्ज';

  @override
  String get lifeTextAssetsNotFound => 'संपत्ति नहीं मिली।';

  @override
  String get lifeTextAssetsGateTitle => 'संपत्तियाँ जोड़ना और बदलना';

  @override
  String get lifeTextAssetsGateBody =>
      'इस स्क्रीन पर संपत्तियाँ जोड़ी या बदली नहीं जातीं। आप उन्हें यहाँ देख सकते हैं; कोई सवाल हो तो चैट में पूछें।';

  @override
  String get lifeTextLifeCenterHeroLabel => 'दैनिक तालमेल · आज';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'आज की प्रविष्टियाँ';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'आज के लिए कोई प्रविष्टि नहीं।';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n प्रविष्टियाँ',
      one: '$n प्रविष्टि',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n परिणाम',
      one: '$n परिणाम',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'आपके रिकॉर्ड कैसे रखे जाते हैं।';

  @override
  String get lifeTextCatEmpty => 'अभी कोई श्रेणी नहीं है।';

  @override
  String get lifeTextCatNoMatch => 'कोई मेल खाती श्रेणी नहीं।';

  @override
  String get lifeTextCatLoadFailed => 'श्रेणियाँ लोड नहीं हो सकीं।';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n श्रेणियाँ',
      one: '$n श्रेणी',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'श्रेणी नहीं मिली।';

  @override
  String get lifeTextCatDelete => 'श्रेणी हटाएँ';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d दिन';
  }

  @override
  String get lifeTextArchivedIntro =>
      'संग्रहीत श्रेणियाँ छिपी रहती हैं; उनके पुराने रिकॉर्ड बने रहते हैं।';

  @override
  String get lifeTextArchivedEmpty => 'कोई संग्रहीत श्रेणी नहीं।';

  @override
  String get lifeTextTrkIntro => 'आप क्या ट्रैक करते हैं और आपके लक्ष्य।';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'पिन किए गए · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'विकल्प';

  @override
  String get lifeTextTrkDeletedTitle => 'हटाए गए रिकॉर्ड';

  @override
  String get lifeTextTrkDeletedEmpty => 'कोई हटाया गया रिकॉर्ड नहीं।';

  @override
  String get lifeTextTrkTarget => 'लक्ष्य';

  @override
  String get lifeTextTrkLoadFailed => 'रिकॉर्ड लोड नहीं हो सके।';

  @override
  String get lifeTextEduWeekLabel => 'इस सप्ताह · पढ़ाई';

  @override
  String get lifeTextEduWeekChartLabel =>
      'पिछले 7 दिन · प्रति दिन पढ़ाई के मिनट';

  @override
  String get lifeTextEduWeekHint =>
      'जैसे-जैसे आप पढ़ाई दर्ज करते हैं, आपका साप्ताहिक कुल और दिनवार बँटवारा यहाँ बनता है।';

  @override
  String get lifeTextEduTodayTitle => 'आज की पढ़ाई';

  @override
  String get lifeTextEduTodayEmpty => 'आज कोई पढ़ाई दर्ज नहीं है।';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'आज का कुल $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'शिक्षा के टूल';

  @override
  String get lifeTextEduNavPlan => 'साप्ताहिक योजना';

  @override
  String get lifeTextEduNavAnalytics => 'विश्लेषण';

  @override
  String get lifeTextEduLoadError => 'डेटा लोड नहीं हो सका।';

  @override
  String get lifeTextEduCoursesEmpty => 'अभी कोई कोर्स नहीं है।';

  @override
  String get lifeTextEduBooksEmpty => 'अभी कोई किताब नहीं है।';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'जारी · $n कोर्स',
      one: 'जारी · $n कोर्स',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'पढ़ रहे हैं · $n किताबें',
      one: 'पढ़ रहे हैं · $n किताब',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'ऑनलाइन कोर्स';

  @override
  String get lifeTextEduTypeSelfStudy => 'स्वयं अध्ययन';

  @override
  String get lifeTextEduFocusNoCourses =>
      'अभी ऐसा कोई विषय नहीं है जिस पर फ़ोकस समय दर्ज किया जा सके। चैट में किसी विषय के नाम के साथ पढ़ाई का लॉग जोड़ें, फिर आप उसे यहाँ चुन सकेंगे।';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$total में से $done राउंड पूरे';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन',
      one: '$n दिन',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'साप्ताहिक योजना';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n कोर्स में नियोजित पढ़ाई',
      one: '$n कोर्स में नियोजित पढ़ाई',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'कोई साप्ताहिक योजना सहेजी नहीं गई है।';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '$planned नियोजित में से $done पढ़ाई';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done पढ़ाई · इस सप्ताह की कोई योजना नहीं';
  }

  @override
  String get lifeTextEduReviewStudied => 'पढ़ाई की';

  @override
  String get lifeTextEduReviewSubjects => 'विषय के अनुसार';

  @override
  String get lifeTextEduReviewEmpty => 'इस सप्ताह कोई पढ़ाई दर्ज नहीं है।';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ लक्ष्य पूरा';

  @override
  String get lifeTextEduSubjectLow => '↓ लक्ष्य के आधे से कम';

  @override
  String get lifeTextEduSubjectOnTrack => '→ सही राह पर';

  @override
  String get lifeTextEduAnalyticsTitle => 'पढ़ाई का विश्लेषण';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'पिछले 30 दिन · पढ़ाई';

  @override
  String get lifeTextEduAnalyticsByWeekday =>
      'सप्ताह के दिन के अनुसार औसत (मिनट)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'सप्ताह के दिन के अनुसार पढ़ाई के औसत मिनट। $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'आप $day को सबसे ज़्यादा पढ़ते हैं, लगभग $minutes मिनट प्रतिदिन।';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'विषयों का बँटवारा';

  @override
  String get lifeTextEduAnalyticsEmpty =>
      'पिछले 30 दिनों में कोई पढ़ाई दर्ज नहीं है।';

  @override
  String get lifeTextEduHistoryHeatmap => 'निरंतरता मानचित्र';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'पिछले 90 दिनों में $days दिन पढ़ाई की; सबसे व्यस्त दिन $top।';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'हाल के सप्ताह';

  @override
  String get lifeTextEduHistoryRecentDays => 'हाल के पढ़ाई वाले दिन';

  @override
  String get lifeTextEduHistoryYesterday => 'कल';

  @override
  String get lifeTextEduHistoryEmpty => 'अभी कोई पढ़ाई दर्ज नहीं है।';

  @override
  String get lifeTextEduRoutineTitle => 'साप्ताहिक दिनचर्या';

  @override
  String get lifeTextEduRoutineNone =>
      'कोई साप्ताहिक दिनचर्या सहेजी नहीं गई है।';

  @override
  String get lifeTextEduRoutineDayEmpty => 'इस दिन के लिए कोई ब्लॉक नहीं।';

  @override
  String get lifeTextStudyChatAdd => 'चैट में पढ़ाई का लॉग जोड़ें';

  @override
  String get lifeTextProgramDaysSection => 'दिन';

  @override
  String get lifeTextProgramLoadFailed => 'प्रोग्राम लोड नहीं हो सका।';

  @override
  String get lifeTextProgramNoneTitle => 'अभी कोई प्रोग्राम नहीं';

  @override
  String get lifeTextProgramNoneNote => 'कोई प्रोग्राम उपलब्ध नहीं है।';

  @override
  String get lifeTextProgramChatNote =>
      'आप प्रोग्राम के बारे में चैट में सवाल पूछ सकते हैं।';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'दिन $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total दिन पूरे',
      one: '$done/$total दिन पूरा',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'दिन $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'सप्ताह $week · आपका पत्र';
  }

  @override
  String get lifeTextProgramStart => 'प्रोग्राम शुरू करें';

  @override
  String get lifeTextProgramStartedTag => 'शुरू हुआ';

  @override
  String get lifeTextProgramAbandon => 'प्रोग्राम छोड़ें';

  @override
  String get lifeTextProgramTodayDone => 'आज पूरा हो गया';

  @override
  String get lifeTextProgramFinishedTag => 'पूरा हुआ';

  @override
  String get lifeTextProgramStatusPending => 'लंबित';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '“$name” शुरू हो गया।';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '“$name” फिर शुरू हुआ।';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '“$name” रुका हुआ है। आप कभी भी फिर शुरू कर सकते हैं।';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '“$name” फिर से शुरू हुआ।';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '“$name” बंद हुआ।';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'दिन $day पूरा हुआ।';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिन $day पूरा हुआ · $count दिनचर्याएँ जोड़ी गईं।',
      one: 'दिन $day पूरा हुआ · $count दिनचर्या जोड़ी गई।',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'प्रोग्राम छोड़ें?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name” बंद हो जाएगा। आपकी प्रगति सुरक्षित रहेगी और आप फिर शुरू कर सकते हैं।';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'छोड़ें';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name” रुका हुआ है। फिर शुरू करने पर यह वहीं से आगे बढ़ेगा जहाँ आप थे।';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'प्रोग्राम पूरा हो गया। आप चैट में सवाल पूछ सकते हैं।';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed दिन छूटे',
      one: '$missed दिन छूटा',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n लक्ष्य',
      one: '$n लक्ष्य',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly प्रति माह';
  }

  @override
  String get lifeTextAssetsNearestToday => 'सबसे नज़दीकी आज है';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'सबसे नज़दीकी $days दिन में',
      one: 'सबसे नज़दीकी $days दिन में',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'सभी देखें';

  @override
  String get lifeTextFinTypeTransfer => 'ट्रांसफ़र';

  @override
  String get lifeTextFinMethodZero => 'शून्य-आधारित';

  @override
  String get lifeTextFinanceRecordRetry => 'फिर कोशिश करें';

  @override
  String get lifeTextFinanceRulesOn => 'चालू';

  @override
  String get lifeTextAssetsDetailInfo => 'विवरण';

  @override
  String get lifeTextCatStateArchived => 'संग्रहीत';

  @override
  String get lifeTextCatEntryCount => 'रिकॉर्ड की संख्या';

  @override
  String get lifeTextTrkArchived => 'संग्रहीत';

  @override
  String get lifeTextTrkEmptyArchived => 'कोई संग्रहीत माप नहीं।';

  @override
  String get lifeTextTrkNoTarget => 'कोई लक्ष्य नहीं';

  @override
  String get lifeTextEduRetry => 'फिर कोशिश करें';

  @override
  String get lifeTextEduOngoing => 'जारी';

  @override
  String get lifeTextEduFinished => 'पूरे हुए';

  @override
  String get lifeTextEduPlanCoursesLabel => 'कोर्स';

  @override
  String get lifeTextEduReviewPlanned => 'नियोजित';

  @override
  String get lifeTextEduAnalyticsStreak => 'लगातार दिन';

  @override
  String get lifeTextProgramActiveSection => 'जारी';

  @override
  String get crisisBodyOfficial =>
      'यह लिखने के लिए धन्यवाद। LifeOS आपात स्थिति में मदद नहीं कर सकता, और यह टेक्स्ट AI को नहीं भेजा गया। अगर आप तुरंत खतरे में हैं, तो अपने स्थानीय आपातकालीन नंबर पर कॉल करें।';

  @override
  String get crisisNoCheckedLine =>
      'यहाँ आपके देश के लिए कोई जाँची हुई हेल्पलाइन नहीं है। आपका स्थानीय आपातकालीन नंबर किसी भी समय मदद करता है।';

  @override
  String crisisCallLine(String name, String number) {
    return '$name को कॉल करें: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'स्रोत: $host, $date को पढ़ा गया';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'आपातकालीन नंबर: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'औसत: $value · रिकॉर्ड: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'सबसे कम: $low · सबसे अधिक: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'कुल: $value';
  }

  @override
  String get searchHealthNote =>
      'सिर्फ़ आपके अपने रिकॉर्ड, जोड़े गए। यह कोई चिकित्सीय आकलन नहीं है।';

  @override
  String crisisLinesCountry(String country) {
    return 'ये नंबर उस देश ($country) के लिए हैं जहाँ मोबाइल नेटवर्क या समय क्षेत्र के अनुसार यह फ़ोन मौजूद लगता है। अगर आप कहीं और हैं, तो वहाँ के स्थानीय आपातकालीन नंबर पर कॉल करें।';
  }

  @override
  String get imageTextEntry => 'फ़ोटो से टेक्स्ट पढ़ें';

  @override
  String get imageTextTitle => 'फ़ोटो का टेक्स्ट';

  @override
  String get imageTextIntro =>
      'फ़ोटो इसी फ़ोन पर पढ़ी जाती है। यह कहीं नहीं भेजी जाती और इस स्क्रीन से निकलते ही मिटा दी जाती है। जब तक आप ख़ुद टेक्स्ट नहीं भेजते, कुछ भी सेव नहीं होता।';

  @override
  String get imageTextUnavailable =>
      'यह फ़ोन अभी फ़ोटो से टेक्स्ट नहीं पढ़ सकता। आप टेक्स्ट टाइप कर सकते हैं।';

  @override
  String get imageTextLatinOnly =>
      'इस फ़ोन पर केवल लैटिन अक्षर (A, B, C) पढ़े जाते हैं। दूसरी लिपियाँ ग़लत अक्षरों में आ सकती हैं।';

  @override
  String get imageTextOtherLetters =>
      'इस फ़ोन पर फ़ोटो से केवल लैटिन अक्षर (A, B, C) पढ़े जा सकते हैं, आपकी भाषा के अक्षर नहीं। आप टेक्स्ट टाइप कर सकते हैं।';

  @override
  String get imageTextFromGallery => 'फ़ोटो चुनें';

  @override
  String get imageTextFromCamera => 'फ़ोटो लें';

  @override
  String get imageTextCropHint =>
      'सिर्फ़ एक हिस्सा पढ़ने के लिए फ़ोटो पर खींचें।';

  @override
  String get imageTextReadPart => 'यह हिस्सा पढ़ें';

  @override
  String get imageTextWholePhoto => 'पूरी फ़ोटो';

  @override
  String get imageTextNothingFound =>
      'यहाँ कोई टेक्स्ट नहीं मिला। कोई दूसरा हिस्सा या दूसरी फ़ोटो आज़माएँ।';

  @override
  String get imageTextFailed => 'यह फ़ोटो पढ़ी नहीं जा सकी। कोई दूसरी आज़माएँ।';

  @override
  String get imageTextCheckFigures =>
      'चिह्नित पंक्तियाँ जाँचें: पढ़ने की ग़लतियाँ ज़्यादातर अंकों में होती हैं। आप हर पंक्ति ठीक कर सकते हैं।';

  @override
  String get imageTextUse => 'यह टेक्स्ट इस्तेमाल करें';

  @override
  String get srcImportTitle => 'किसी दूसरे ऐप से आयात करें';

  @override
  String get srcImportAsk => 'यह फ़ाइल किस ऐप की है?';

  @override
  String get srcImportAskOther => 'इनमें से कोई नहीं';

  @override
  String get srcImportHabits =>
      'हर आदत आपकी किस दिनचर्या की है? जिस आदत की दिनचर्या नहीं चुनी गई, वह आयात नहीं होगी।';

  @override
  String get srcImportMoods =>
      'इनमें से हर लेबल कौन-सा मूड है? जिस लेबल का मूड नहीं चुना गया, वह आयात नहीं होगा।';

  @override
  String get srcImportSkip => 'आयात न करें';

  @override
  String get srcImportShowPreview => 'पूर्वावलोकन दिखाएँ';

  @override
  String get srcImportPreviewNote =>
      'जब तक आप हाँ नहीं कहते, कुछ भी सहेजा नहीं जाता।';

  @override
  String srcImportToAdd(int count) {
    return 'जोड़ने के लिए: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'पहले से मौजूद: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'शायद पहले से मौजूद, जैसे थे वैसे छोड़े गए: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'अटैचमेंट गिने गए, आयात नहीं हुए: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'नहीं लिए गए: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'हाँ, सहेजें ($count)';
  }

  @override
  String get srcImportNothingNew => 'जोड़ने के लिए कुछ नया नहीं है।';

  @override
  String srcImportSaved(int count) {
    return 'सहेजे गए: $count';
  }

  @override
  String get srcImportUndo => 'यह पूरा आयात वापस लें';

  @override
  String srcImportUndone(int count) {
    return 'वापस लिए गए: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'आयात के बाद बदले गए, इसलिए रखे गए: $count';
  }

  @override
  String get srcImportOtherOwner => 'खाता बदल गया। कुछ भी सहेजा नहीं गया।';

  @override
  String get srcImportFileError =>
      'यह फ़ाइल पढ़ी नहीं जा सकी। कुछ भी सहेजा नहीं गया।';

  @override
  String get srcImportTooLarge =>
      'यह फ़ाइल आयात के लिए बहुत बड़ी है। कुछ भी सहेजा नहीं गया।';

  @override
  String get srcImportReasonDate => 'तारीख़ पढ़ी नहीं जा सकी';

  @override
  String get srcImportReasonMood => 'मूड पता नहीं';

  @override
  String get srcImportReasonValue => 'मान पता नहीं';

  @override
  String get srcImportReasonPeriod =>
      'तारीख़ आयात की जा सकने वाली सीमा से बाहर';

  @override
  String get srcImportReasonNoTarget =>
      'सहेजने की जगह नहीं (कोई दिनचर्या नहीं चुनी या कोई शब्द नहीं)';

  @override
  String get srcImportReasonEarlierMood => 'उसी दिन का पहले का मूड';

  @override
  String get srcImportReasonNotMarked => 'ऐप ने भरा, आपने नहीं';

  @override
  String get srcImportReasonMissed => 'छूटा हुआ चिह्नित';

  @override
  String get srcImportReasonOther => 'पढ़ने योग्य रूप में नहीं';

  @override
  String get srcImportReasonSameDay => 'उसी दिन का एक और निशान';

  @override
  String srcImportNotSaved(int count) {
    return 'सहेजा नहीं गया: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'सहेजना एक त्रुटि से रुक गया। जो सहेजा गया वह रहेगा; देखने के लिए फ़ाइल फिर से खोलें।';

  @override
  String get srcImportUndoStopped =>
      'पूर्ववत करना एक त्रुटि से रुक गया। फिर से कोशिश करें।';

  @override
  String get srcImportUndoOtherOwner =>
      'खाता बदल गया। कुछ भी वापस नहीं लिया गया।';

  @override
  String get srcImportNothingUndone => 'वापस लेने के लिए कुछ नहीं था।';

  @override
  String srcImportUndoOpen(int count) {
    return 'अभी वापस नहीं लिया गया: $count। फिर से पूर्ववत करें।';
  }

  @override
  String get srcStatementName => 'बैंक या कार्ड स्टेटमेंट';

  @override
  String get srcStatementAccount => 'खाते का नाम';

  @override
  String get srcStatementAccountHint =>
      'इस खाते के लिए हर बार एक ही नाम रखें, ताकि इसके लेन-देन हर फ़ाइल में पहचाने जा सकें।';

  @override
  String get srcStatementSignMinus => 'जाने वाले पैसे पर माइनस है';

  @override
  String get srcStatementSignPlus =>
      'जाने वाले पैसे पर प्लस है या कोई चिह्न नहीं';

  @override
  String get srcStatementSignAllIn =>
      'कोई पैसा बाहर नहीं गया, सारा पैसा आया है';

  @override
  String get srcStatementDayFirst => 'पहले दिन';

  @override
  String get srcStatementMonthFirst => 'पहले महीना';

  @override
  String get srcStatementDecimal => 'यह फ़ाइल दशमलव कैसे लिखती है?';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'आया: $income · गया: $expense';
  }

  @override
  String get srcStatementCheck => 'हाँ कहने से पहले राशि और चिह्न जाँच लें।';

  @override
  String get srcStatementMaybe =>
      'ये शायद आपके रिकॉर्ड में पहले से हैं। सहेजा हुआ बना रहता है; “दोनों रखें” तभी चुनें जब यह कोई दूसरा लेन-देन हो।';

  @override
  String get srcImportReasonCurrency =>
      'आपकी वित्त प्रोफ़ाइल से अलग मुद्रा में';

  @override
  String get srcImportReasonTransfer => 'आपके अपने खातों के बीच ट्रांसफ़र';

  @override
  String get srcMonarchNote =>
      'आपके अपने खातों के बीच के ट्रांसफ़र तब छोड़ दिए जाते हैं जब उन पर Monarch के अंग्रेज़ी श्रेणी नाम हों।';

  @override
  String get affordTitle => 'क्या यह मेरे बजट में है?';

  @override
  String get affordIntro =>
      'पिछले तीन पूरे महीनों के आपके अपने पैसों के रिकॉर्ड, आपकी लिखी कीमत के साथ। यह वित्तीय सलाह नहीं है; फ़ैसला आपका है।';

  @override
  String get affordPriceLabel => 'कीमत';

  @override
  String affordPriceLine(String price) {
    return 'आपकी लिखी कीमत: $price';
  }

  @override
  String get affordPriceInvalid => 'कोई राशि लिखें, जैसे 120 या 120.50।';

  @override
  String get affordMoneyIn => 'आमदनी';

  @override
  String get affordMoneyOut => 'ख़र्च';

  @override
  String get affordNoRecords => 'कोई रिकॉर्ड नहीं';

  @override
  String get affordNothing =>
      'पिछले तीन पूरे महीनों का कोई दिखाने लायक पैसों का रिकॉर्ड नहीं है, या वित्त क्षेत्र बंद है।';

  @override
  String get weeklySupportTitle => 'आप जो हर हफ़्ते देखते हैं';

  @override
  String get weeklySupportIntro =>
      'आपकी चुनी हर चीज़ के लिए, पिछले दो पूरे हफ़्तों के आपके अपने रिकॉर्ड साथ-साथ। कोई लक्ष्य नहीं, कोई सलाह नहीं; क्या करना है, आप तय करते हैं।';

  @override
  String get weeklySupportNoneChosen =>
      'चुनें कि आप हर हफ़्ते क्या देखना चाहते हैं।';

  @override
  String get weeklySupportNothing =>
      'इस हफ़्ते दिखाने के लिए कोई रिकॉर्ड नहीं।';

  @override
  String get weeklySupportChoose => 'चुनें क्या देखना है';

  @override
  String get experimentTitle => 'आपका अपना प्रयोग';

  @override
  String get experimentIntro =>
      'कोई चीज़ चुनें जिसे आप दर्ज करते हैं और कोई चीज़ जिसे आप मापते हैं। ऐप पहली वाली के दिनों को बाकी दिनों के साथ रखता है, सिर्फ़ आपके रिकॉर्ड से, इसी फ़ोन पर।';

  @override
  String get experimentStart => 'प्रयोग शुरू करें';

  @override
  String get experimentConditionLabel => 'वे दिन जिनमें';

  @override
  String get experimentOutcomeLabel => 'देखें';

  @override
  String get experimentConsent =>
      'आज से ऐप इस फ़ोन पर आपके स्वास्थ्य रिकॉर्ड पढ़ता है ताकि इन दोनों को साथ-साथ रख सके। फ़ोन से कुछ बाहर नहीं जाता। यह कोई कारण नहीं दिखाता और यह चिकित्सा सलाह नहीं है। आप कभी भी रोक सकते हैं; तब प्रयोग का कुछ भी नहीं रखा जाता।';

  @override
  String get experimentAgree => 'मैं सहमत हूँ';

  @override
  String experimentDaysWith(String thing) {
    return '$thing वाले दिन';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '$thing के बिना दिन';
  }

  @override
  String get experimentNoCause =>
      'यह कोई कारण नहीं दिखाता: यह सिर्फ़ आपके रिकॉर्ड साथ-साथ हैं।';

  @override
  String get experimentStop => 'प्रयोग रोकें';

  @override
  String get experimentTooEarly =>
      'शुरुआत से अभी तक एक भी पूरा दिन नहीं बीता है।';

  @override
  String get experimentNothing => 'इन दिनों के लिए दिखाने को कोई रिकॉर्ड नहीं।';

  @override
  String get decisionNotWhole =>
      'यहाँ नहीं दिखाया गया: ये रिकॉर्ड बंद हैं या पूरे नहीं पढ़े जा सकते।';

  @override
  String get stripKindAsset => 'आपकी चीज़ें';

  @override
  String get stripKindTracker => 'नया माप';

  @override
  String get stripKindCategory => 'नई श्रेणी';

  @override
  String get stripKindPlan => 'योजना';

  @override
  String get stripKindFinanceRule => 'श्रेणी नियम';

  @override
  String get stripKindBudget => 'बजट';

  @override
  String get stripKindFinanceGoal => 'बचत लक्ष्य';

  @override
  String get stripKindSubscription => 'सदस्यता';

  @override
  String get stripKindPortfolio => 'निवेश';

  @override
  String get stripKindStudy => 'पढ़ाई';

  @override
  String get stripKindWorkout => 'व्यायाम';

  @override
  String get stripKindMeal => 'भोजन';

  @override
  String get stripKindBody => 'शरीर का माप';

  @override
  String get stripKindVitals => 'नब्ज़ और रक्तचाप';

  @override
  String get stripKindTask => 'कार्य';

  @override
  String get stripKindRoutine => 'दिनचर्या';

  @override
  String get stripKindLifePlan => 'जीवन योजना';

  @override
  String get stripKindLifePlanProgress => 'योजना की प्रगति';

  @override
  String get stripKindHabitCheck => 'आदत';

  @override
  String get stripKindJournal => 'डायरी';

  @override
  String get stripKindOther => 'प्रविष्टि';

  @override
  String get stripFieldEntity => 'संबंधित प्रविष्टि';

  @override
  String get stripFieldName => 'नाम';

  @override
  String get stripFieldTitle => 'शीर्षक';

  @override
  String get stripFieldCategory => 'श्रेणी';

  @override
  String get stripFieldPeriod => 'अवधि';

  @override
  String get stripFieldNextCharge => 'अगला भुगतान';

  @override
  String get stripFieldPattern => 'नोट के शब्द';

  @override
  String get stripFieldType => 'प्रकार';

  @override
  String get stripFieldQuantity => 'मात्रा';

  @override
  String get stripFieldAmountTold => 'आपकी बताई राशि';

  @override
  String get stripFieldRole => 'राशि है';

  @override
  String get stripFieldThing => 'चीज़';

  @override
  String get stripFieldThingKind => 'चीज़ का प्रकार';

  @override
  String get stripFieldBoughtOn => 'खरीदने का दिन';

  @override
  String get stripFieldWarranty => 'वारंटी की अंतिम तारीख';

  @override
  String get stripFieldReminder => 'अनुस्मारक';

  @override
  String get stripFieldDue => 'नियत तारीख';

  @override
  String get stripFieldKm => 'किलोमीटर पर';

  @override
  String get stripFieldCadence => 'कितनी बार';

  @override
  String get stripFieldTarget => 'लक्ष्य';

  @override
  String get stripFieldUnit => 'इकाई';

  @override
  String get stripFieldMinutes => 'मिनट';

  @override
  String get stripFieldFoods => 'खाद्य पदार्थ';

  @override
  String get stripFieldCalories => 'कैलोरी';

  @override
  String get stripFieldGrams => 'ग्राम';

  @override
  String get stripFieldMeal => 'भोजन';

  @override
  String get stripFieldMetric => 'माप';

  @override
  String get stripFieldLower => 'निचला मान';

  @override
  String get stripFieldUpper => 'ऊपरी मान';

  @override
  String get stripFieldActivity => 'गतिविधि';

  @override
  String get stripFieldState => 'स्थिति';

  @override
  String get stripFieldCloses => 'पूरा होने वाला कार्य';

  @override
  String get stripFieldRoutine => 'दिनचर्या';

  @override
  String get stripFieldDays => 'दिन';

  @override
  String get stripFieldHorizon => 'अवधि';

  @override
  String get stripFieldPlan => 'योजना';

  @override
  String get stripFieldPercent => 'प्रगति';

  @override
  String get stripFieldText => 'पाठ';

  @override
  String get stripFieldPreview => 'पूर्वावलोकन';

  @override
  String get stripFieldCourse => 'कोर्स या किताब';

  @override
  String get stripFieldOther => 'विवरण';

  @override
  String get stripEntityNone => 'इनमें से कोई नहीं';

  @override
  String get stripEntityChoose =>
      'आपकी कई प्रविष्टियों का यही नाम है। एक चुनें, या कोई नहीं।';

  @override
  String get stripValueUnreadable => 'स्पष्ट नहीं';

  @override
  String get stripPeriodQuarterly => 'हर तीन महीने';

  @override
  String get stripPortfolioTypeStock => 'शेयर';

  @override
  String get stripPortfolioTypeCrypto => 'क्रिप्टो';

  @override
  String get stripPortfolioTypeGold => 'सोना';

  @override
  String get stripPortfolioRoleUnit => 'एक की कीमत';

  @override
  String get stripPortfolioRoleTotal => 'कुल भुगतान';

  @override
  String get stripPortfolioRoleValue => 'आपके अनुसार अभी का मूल्य';

  @override
  String stripProblemAsked(String field) {
    return '$field: अभी नहीं बताया गया। देने के लिए टैप करें।';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field कोई दिन नहीं है। एक दिन चुनें।';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field आज के बाद है। आज या पहले का कोई दिन चुनें।';
  }

  @override
  String stripProblemPast(String field) {
    return '$field: आज के बाद का दिन होना चाहिए।';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field: टेक्स्ट बहुत लंबा है। इसे छोटा करें।';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field: मान शून्य से अधिक होना चाहिए।';
  }

  @override
  String stripProblemRange(String field) {
    return '$field सहेजे जा सकने वाले मानों से बाहर है। जाँचें।';
  }

  @override
  String get stripProblemMoodRange => 'मूड 1 से 5 तक की पूर्ण संख्या है।';

  @override
  String stripProblemUnit(String field) {
    return '$field की इकाई मेल नहीं खाती। जाँचें।';
  }

  @override
  String stripProblemChoose(String field) {
    return '$field चुनें।';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field: आपके शब्दों में नहीं मिला। जाँचें।';
  }

  @override
  String get stripProblemPressureOrder =>
      'निचला मान ऊपरी मान से कम होना चाहिए।';

  @override
  String get stripAlreadySavedThatDay => 'उस दिन आपने ऐसा एक पहले ही सहेजा है।';

  @override
  String get storyFinanceRuleExists =>
      'यह नियम पहले से है। कुछ नया नहीं जोड़ा जाता।';

  @override
  String storyAssetThingExists(String name) {
    return '$name पहले से आपकी चीज़ों में है। यह जैसा है वैसा ही रहता है; दूसरा नहीं बनाया जाता।';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '$count साल',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value मिनट';
  }

  @override
  String stripUnitHours(String value) {
    return '$value घंटे';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString क़दम',
      one: '$countString क़दम',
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
      other: '$countString कप',
      one: '$countString कप',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '5 में से $value';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value धड़कन/मिनट';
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
      other: '$countString यूनिट',
      one: '$countString यूनिट',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'व्यक्ति';

  @override
  String get stripEntityKindAccount => 'खाता';

  @override
  String get stripEntityKindPlace => 'जगह';

  @override
  String get stripEntityKindThing => 'चीज़';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'यह सदस्यता $currency में रखी जाती है। किसी दूसरी मुद्रा में बदलाव नहीं किया जाता और कुछ भी बदला नहीं जाता।';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name किसी दूसरे प्रकार की संपत्ति के रूप में सहेजा गया है। प्रकार नहीं बदला जाता; कुछ भी सहेजा नहीं गया।';
  }

  @override
  String get stripCurrencyKept =>
      'यह किसी दूसरी मुद्रा में रखा जाता है। किसी दूसरी मुद्रा में बदलाव नहीं किया जाता और कुछ भी बदला नहीं जाता।';

  @override
  String get storyFinanceRuleNoMovements =>
      'आपके लेन-देन यहाँ पढ़े नहीं जा सकते, इसलिए इस नियम का कोई पूर्वावलोकन नहीं है। कुछ भी सहेजा नहीं जाता।';

  @override
  String get stripSourceBank => 'आपके बैंक स्टेटमेंट';

  @override
  String get stripSourceFile => 'आपकी आयात की हुई फ़ाइल';

  @override
  String get searchWordOther => 'अन्य';

  @override
  String get searchWordAssetStock => 'शेयर';

  @override
  String get searchWordAssetCrypto => 'क्रिप्टो';

  @override
  String get searchWordAssetGold => 'सोना';

  @override
  String get searchWordAssetCash => 'नकद';

  @override
  String get searchWordBiweekly => 'हर दो हफ़्ते';

  @override
  String get searchWordQuarterly => 'हर तीन महीने';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल',
      one: '$count साल',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'रुका हुआ';

  @override
  String get searchWordStopped => 'छोड़ा गया';

  @override
  String get searchWordCompleted => 'पूरा हुआ';

  @override
  String get searchWordStudy => 'पढ़ाई';

  @override
  String get meaningConsentTitle => 'बाहरी सेवा के साथ अर्थ से खोज';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'रिकॉर्ड को केवल उनके शब्दों से नहीं, उनके अर्थ से भी ढूँढने के लिए LifeOS $recipient (प्रोसेसिंग का देश: $country) को ये भेजता है: उन रिकॉर्ड और मेमोरी में रखी गई बातों का टेक्स्ट जिन्हें खोज पढ़ सकती है (केवल वे क्षेत्र जिन्हें आपने चालू किया है), वे शब्द जो आप खोजते हैं, और आपके खाते का एक कोड (आपका नाम या ईमेल नहीं)। यह सेवा टेक्स्ट को संख्याओं में बदलकर वापस भेजती है। यहाँ आपकी सहमति से पहले कुछ भी नहीं भेजा जाता।';
  }

  @override
  String get meaningConsentHealth =>
      'इन टेक्स्ट में स्वास्थ्य की जानकारी हो सकती है। सहमति देकर आप इस भेजने के लिए अपनी स्पष्ट सहमति देते हैं। यह बाकी सभी अनुमतियों से अलग है, और मना करने से और कुछ नहीं बदलता।';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient टेक्स्ट का उपयोग केवल ये संख्याएँ बनाने के लिए करती है, किसी और काम के लिए नहीं। यह उन्हें जवाब देने के लिए ज़रूरी समय से ज़्यादा नहीं रखती और आपकी सहमति वापस लेने के 30 दिनों के भीतर आपके खाते के लिए रखी हर चीज़ मिटा देती है। इस फ़ोन पर संख्याएँ केवल ऐप चलने तक रखी जाती हैं।';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'आप कभी भी सहमति वापस ले सकते हैं। तब खोज केवल शब्दों से होगी, इस फ़ोन की संख्याएँ मिटा दी जाएँगी और $recipient से आपके खाते के लिए रखी चीज़ें मिटाने को कहा जाएगा।';
  }

  @override
  String get meaningConsentOn => 'अनुमति है';

  @override
  String get meaningConsentOff => 'अनुमति नहीं है';

  @override
  String get meaningConsentGrant => 'मैं सहमत हूँ';

  @override
  String get meaningConsentWithdraw => 'सहमति वापस लें';

  @override
  String get meaningConsentFailed =>
      'सहेजा नहीं जा सका। आपका चुनाव पहले जैसा है।';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'सहमति वापस ली गई। $recipient ने अभी मिटाने की पुष्टि नहीं की है; जब भी आप यह पेज खोलते हैं, LifeOS फिर से पूछता है।';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'क्या “$words” शब्दों वाले दूसरे रिकॉर्ड को भी $value दिया जाए?';
  }

  @override
  String get correctionLearnOnce => 'सिर्फ़ इस बार';

  @override
  String get correctionLearnAlways => 'हमेशा';

  @override
  String get correctionLearnPreviewTitle => 'कुछ भी बदलने से पहले';

  @override
  String get correctionLearnPreviewSub =>
      'इन सहेजे गए रिकॉर्ड में वही शब्द हैं। जिन्हें जैसा है वैसा रहने देना है, उनका निशान हटाएँ। हर बदलाव को इतिहास में अलग से पूर्ववत किया जा सकता है।';

  @override
  String get correctionLearnPreviewNone =>
      'कोई दूसरा सहेजा गया रिकॉर्ड नहीं बदलेगा। नियम अब से आप जो बताएँगे उस पर लागू होगा।';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'अभी: $from · नया: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'इन्हीं शब्दों के लिए एक नियम पहले से $value देता है। पहले उसे वापस लें।';
  }

  @override
  String get correctionLearnTakeBackOld => 'वह नियम वापस लें';

  @override
  String get correctionLearnApply => 'नियम रखें';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'नियम रखा गया। बदले: $changed · जैसे थे वैसे छोड़े: $left';
  }

  @override
  String get correctionLearnNotKept => 'नियम नहीं रखा गया। कुछ नहीं बदला।';

  @override
  String get correctionRulesTitle => 'आपके सुधारों से सीखा गया';

  @override
  String get correctionRulesEmpty =>
      'अभी कोई नियम नहीं। किसी सुधार के बाद आप “हमेशा” चुन सकते हैं।';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'वापस लिया गया';

  @override
  String get correctionRulesWithdraw => 'वापस लें';

  @override
  String get correctionRulesWithdrawAsk =>
      'यह नियम वापस लें? अब से यह कुछ नहीं बदलेगा।';

  @override
  String get correctionRulesWithdrawUndo =>
      'वापस लें और इसके बदलाव पूर्ववत करें';

  @override
  String get correctionRulesWithdrawKeep => 'वापस लें, इसके बदलाव रहने दें';

  @override
  String get correctionRulesErase => 'मिटाएँ';

  @override
  String get correctionRulesEraseAsk =>
      'यह नियम फ़ोन से मिटाएँ? इसने जो बदला वह वैसा ही रहेगा।';

  @override
  String correctionRulesLeft(int count) {
    return 'तब से फिर बदले, जैसे हैं वैसे छोड़े: $count';
  }

  @override
  String get correctionLearnWords =>
      'नियम उन रिकॉर्ड पर लागू है जिनमें ये सभी शब्द हों (किसी को छोड़ने के लिए उस पर टैप करें):';

  @override
  String get countryNameAT => 'ऑस्ट्रिया';

  @override
  String get countryNameBE => 'बेल्जियम';

  @override
  String get countryNameBG => 'बुल्गारिया';

  @override
  String get countryNameHR => 'क्रोएशिया';

  @override
  String get countryNameCY => 'साइप्रस';

  @override
  String get countryNameCZ => 'चेकिया';

  @override
  String get countryNameDK => 'डेनमार्क';

  @override
  String get countryNameEE => 'एस्टोनिया';

  @override
  String get countryNameFI => 'फ़िनलैंड';

  @override
  String get countryNameFR => 'फ़्रांस';

  @override
  String get countryNameDE => 'जर्मनी';

  @override
  String get countryNameGR => 'यूनान';

  @override
  String get countryNameHU => 'हंगरी';

  @override
  String get countryNameIE => 'आयरलैंड';

  @override
  String get countryNameIT => 'इटली';

  @override
  String get countryNameLV => 'लातविया';

  @override
  String get countryNameLT => 'लिथुआनिया';

  @override
  String get countryNameLU => 'लग्ज़मबर्ग';

  @override
  String get countryNameMT => 'माल्टा';

  @override
  String get countryNameNL => 'नीदरलैंड';

  @override
  String get countryNamePL => 'पोलैंड';

  @override
  String get countryNamePT => 'पुर्तगाल';

  @override
  String get countryNameRO => 'रोमानिया';

  @override
  String get countryNameSK => 'स्लोवाकिया';

  @override
  String get countryNameSI => 'स्लोवेनिया';

  @override
  String get countryNameES => 'स्पेन';

  @override
  String get countryNameSE => 'स्वीडन';

  @override
  String get countryNameUS => 'संयुक्त राज्य';

  @override
  String get countryNameGB => 'यूनाइटेड किंगडम';

  @override
  String get countryNameBR => 'ब्राज़ील';

  @override
  String get countryNameJP => 'जापान';

  @override
  String get countryNameKR => 'दक्षिण कोरिया';

  @override
  String get countryNameTR => 'तुर्किये';

  @override
  String get healthReadTypes => 'क्या पढ़ा जाए';

  @override
  String get healthTypeSleep => 'नींद';

  @override
  String get healthTypeWorkout => 'वर्कआउट';

  @override
  String get healthTypeSteps => 'कदम';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पिछले $count दिन',
      one: 'पिछले $count दिन',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'पढ़ा जाएगा: $what, $period.';
  }

  @override
  String get healthReadNothing => 'कम से कम एक प्रकार चुनें।';

  @override
  String get healthPausedNote =>
      'रुका हुआ: जब तक आप अभी पढ़ें नहीं चुनते, कुछ नहीं पढ़ा जाता।';

  @override
  String get healthReadCancelled =>
      'पढ़ना रद्द हुआ। उसमें से कुछ भी नहीं रखा गया।';

  @override
  String get healthForgetTitle => 'यह स्रोत भूल जाएँ?';

  @override
  String get healthForgetStays =>
      'रहता है: वे रिकॉर्ड जो आपने पहले ही सहेजे हैं।';

  @override
  String get healthForgetGoes =>
      'जाता है: कनेक्शन, उसके निशान, प्रकार और अवधि का आपका चुनाव, और जो इस स्क्रीन ने पढ़ा पर सहेजा नहीं।';

  @override
  String get healthForgetSystem =>
      'सिस्टम में दी गई अनुमति केवल सिस्टम सेटिंग्स में वापस ली जा सकती है।';

  @override
  String chatEntryFrom(String area) {
    return '$area से';
  }

  @override
  String get chatEntryHide => 'छिपाएँ';

  @override
  String get chatEntryExampleHealth => 'उदाहरण: 7 घंटे की नींद, 2 लीटर पानी';

  @override
  String get chatEntryExampleFinance => 'उदाहरण: दोपहर के खाने पर 40 खर्च किए';

  @override
  String get chatEntryExampleEducation => 'उदाहरण: 30 मिनट अंग्रेज़ी पढ़ी';

  @override
  String get chatEntryExampleLife =>
      'उदाहरण: सुबह दौड़ लगाई, शुक्रवार को माँ को फ़ोन करना';

  @override
  String get chatEntryExampleVehicle =>
      'उदाहरण: आज 45,000 किमी पर गाड़ी की सर्विस हुई';

  @override
  String get rk1WroteDown => 'मैंने इसे लिख लिया है';

  @override
  String get rk1Field => 'रिकवरी कोड';

  @override
  String get rk1Check => 'कोड जाँचें';

  @override
  String get rk1ShowAgain => 'कोड फिर से दिखाएँ';

  @override
  String get rk1Hidden => 'जब तक LifeOS बैकग्राउंड में है, कोड छिपा रहता है।';

  @override
  String get rk1NotWritten =>
      'नया कोड सहेजा नहीं गया। फिर से कोशिश करें; जब तक यह सहेजा न जाए, पहले वाला कोई भी कोड संभालकर रखें।';

  @override
  String get syncKeysRowTitle => 'एन्क्रिप्टेड सिंक की कुंजियाँ';

  @override
  String get syncKeysRowSub => 'रिकवरी कोड, आपके फ़ोन, वापसी का रास्ता';

  @override
  String get syncKeysTitle => 'एन्क्रिप्टेड सिंक';

  @override
  String get syncKeysSignedOut =>
      'इस फ़ोन पर इस खाते के लिए एन्क्रिप्टेड सिंक चालू नहीं है।';

  @override
  String get syncKeysStartRowSub => 'इस फ़ोन पर बंद है। इसे यहीं से शुरू करें';

  @override
  String get syncKeysStartsWithCode =>
      'इस फ़ोन पर एन्क्रिप्टेड सिंक बंद है। जैसे ही आप अपना रिकवरी कोड बना लेंगे, यह यहाँ अपने आप शुरू हो जाएगा। सिंक होने वाला डेटा इस फ़ोन से एन्क्रिप्ट होकर ही बाहर जाता है।';

  @override
  String get syncKeysStartsWithPairing =>
      'इस फ़ोन पर एन्क्रिप्टेड सिंक बंद है। जैसे ही इस फ़ोन को मंज़ूरी मिलेगी या आपका रिकवरी कोड आपका डेटा खोलेगा, यह यहाँ अपने आप शुरू हो जाएगा।';

  @override
  String get syncKeysSignInAgain =>
      'आपकी सुरक्षा के लिए, अपने खाते में फिर से साइन इन करें, फिर एक बार और कोशिश करें।';

  @override
  String get syncKeysFailed =>
      'यह नहीं हो पाया। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get syncKeysTryAgain => 'फिर से कोशिश करें';

  @override
  String get syncKeysCancel => 'रद्द करें';

  @override
  String get syncKeysCodeNoMatch =>
      'यह कोड इस खाते का सिंक किया हुआ डेटा नहीं खोलता। इसे जाँचें और फिर से कोशिश करें।';

  @override
  String get syncKeysSignInNeeded =>
      'नए फ़ोन पर आप पहले इस खाते में साइन इन करते हैं, फिर कोड डालते हैं। सिर्फ़ कोड काफ़ी नहीं है।';

  @override
  String get syncKeysSignInApple =>
      'इस खाते का कोई पासवर्ड नहीं है: यह Apple से साइन इन करता है। नए फ़ोन पर आप पहले उसी Apple खाते से साइन इन करते हैं, फिर कोड डालते हैं।';

  @override
  String get syncKeysSignInGoogle =>
      'इस खाते का कोई पासवर्ड नहीं है: यह Google से साइन इन करता है। नए फ़ोन पर आप पहले उसी Google खाते से साइन इन करते हैं, फिर कोड डालते हैं।';

  @override
  String syncKeysStartedOver(String date) {
    return 'आपका एन्क्रिप्टेड सिंक $date को नए सिरे से शुरू किया गया। उससे पहले सिंक किया गया डेटा उसके बाद सेट किए गए फ़ोन पर नहीं खुलता।';
  }

  @override
  String get syncKeysOwed =>
      'आपकी कुंजियाँ बदल गई हैं। अभी नया रिकवरी कोड बनाएँ, ताकि आप हमेशा अपने डेटा तक वापस पहुँच सकें।';

  @override
  String get syncKeysNoCode =>
      'आपके पास अभी कोई रिकवरी कोड नहीं है। अभी एक बनाएँ, ताकि आप नए फ़ोन पर अपना डेटा खोल सकें।';

  @override
  String get syncKeysReady =>
      'यह फ़ोन एन्क्रिप्ट करके सिंक करता है। सिर्फ़ आपके फ़ोन, या आपके खाते के साथ आपका रिकवरी कोड, आपका डेटा खोल सकते हैं।';

  @override
  String get syncKeysNewCode => 'नया रिकवरी कोड बनाएँ';

  @override
  String get syncKeysAddPhone => 'फ़ोन जोड़ें';

  @override
  String get syncKeysCodeSeen => 'हो सकता है किसी ने मेरा कोड देख लिया हो';

  @override
  String get syncKeysRemoveOthers => 'बाकी सभी फ़ोन हटाएँ';

  @override
  String get syncKeysRemoveOthersBody =>
      'आपके बाकी सभी फ़ोन सिंक करना बंद कर देते हैं और अब से आप जो जोड़ेंगे, उसे नहीं पढ़ सकते। जो उनके पास पहले से है, वह उन्हीं पर रहता है। हो सकता है आपसे फिर से साइन इन करने को कहा जाए, और उसके बाद आप नया रिकवरी कोड बनाएँगे।';

  @override
  String get syncKeysRemoveOthersYes => 'हटाएँ';

  @override
  String get syncKeysOlderStays =>
      'इस कदम से पहले सिंक किया गया डेटा आपके उन फ़ोन पर अब भी खुलता है जिन पर वह था, और आपके नए रिकवरी कोड से भी।';

  @override
  String get syncKeysPairThis => 'इस फ़ोन को मेरे दूसरे फ़ोन पर मंज़ूरी दें';

  @override
  String get syncKeysEnterCode => 'रिकवरी कोड डालें';

  @override
  String get syncKeysEnterCodeBody =>
      'वह रिकवरी कोड टाइप करें जो आपने लिखा था। इस फ़ोन पर कुछ भी सहेजने से पहले इसकी जाँच होती है।';

  @override
  String get syncKeysOpen => 'मेरा डेटा खोलें';

  @override
  String get syncKeysOpened =>
      'आपका सिंक किया हुआ डेटा इस फ़ोन पर फिर से खुलता है।';

  @override
  String get syncKeysOpenedOlder =>
      'आपके कोड ने आपके डेटा का एक हिस्सा खोला: वह, जो इस कोड के बनने के बाद आपकी कुंजियाँ बदलने से पहले सिंक हुआ था। बाकी के लिए, इस फ़ोन को अपने किसी दूसरे फ़ोन पर मंज़ूरी दें। अगर ऐसा कोई फ़ोन नहीं है, तो दूसरे तरीकों के लिए वापस जाएँ।';

  @override
  String get syncKeysTakeBack => 'मेरा खाता वापस लें';

  @override
  String get syncKeysTakeBackBody =>
      'इस फ़ोन में नए सिरे से शुरू करने से पहले की आपकी कुंजियाँ हैं। वापस लेने पर वे फिर से आपके खाते की कुंजियाँ बन जाती हैं। आपके बाकी सभी फ़ोन तब तक सिंक नहीं करते जब तक आप उन्हें फिर से मंज़ूरी न दें, और नए सिरे से शुरू करने के बाद सेट किए गए फ़ोन ने तब से जो सिंक किया है, वह यहाँ नहीं खुलता। हो सकता है आपसे फिर से साइन इन करने को कहा जाए, और उसके बाद आप नया रिकवरी कोड बनाएँगे।';

  @override
  String get syncKeysTakeBackNo =>
      'यह फ़ोन आपका खाता वापस नहीं ले सकता। अपने किसी दूसरे फ़ोन का इस्तेमाल करें जो पहले सिंक करता था, या अपने रिकवरी कोड का।';

  @override
  String get syncKeysStartOver => 'नए सिरे से शुरू करें';

  @override
  String get syncKeysStartOverFirst =>
      'क्या आपके पास अब भी आपका रिकवरी कोड है, या आपके डेटा वाला कोई दूसरा फ़ोन? पहले वह आज़माएँ; हो सकता है उससे नए सिरे से शुरू किए बिना आपका डेटा खुल जाए।';

  @override
  String get syncKeysStartOverBody =>
      'अगर आप नए सिरे से शुरू करते हैं, तो अब तक सिंक किया गया सब कुछ बंद रहता है: इसे इस फ़ोन पर नहीं खोला जा सकता, और कोई भी इसे आपके लिए नहीं खोल सकता, हम भी नहीं। इस फ़ोन पर मौजूद डेटा बना रहता है। आपके दूसरे फ़ोन तब तक सिंक नहीं करते जब तक आप उन्हें फिर से मंज़ूरी न दें।';

  @override
  String get syncKeysStartOverAgree =>
      'मैं समझता/समझती हूँ कि पहले सिंक किया गया मेरा डेटा यहाँ नहीं खोला जा सकता।';

  @override
  String get syncKeysStartedOverDone =>
      'सिंक नए सिरे से शुरू हो गया। अभी नया रिकवरी कोड बनाएँ।';

  @override
  String get syncKeysSetAside => 'मेरे खाते की कुंजी इस्तेमाल करें';

  @override
  String get syncKeysSetAsideBody =>
      'इस फ़ोन की कुंजी अलग रख दी जाती है, मिटाई नहीं जाती। फिर इस फ़ोन को अपने किसी दूसरे फ़ोन पर मंज़ूरी दें, या अपना रिकवरी कोड डालें।';

  @override
  String get syncKeysPairWaiting =>
      'जो फ़ोन पहले से सिंक करता है, उस पर सेटिंग, एन्क्रिप्टेड सिंक की कुंजियाँ, फ़ोन जोड़ें खोलें। यह स्क्रीन खुली रखें।';

  @override
  String get syncKeysPairCompare =>
      'आपका दूसरा फ़ोन अब एक कोड दिखा रहा है। वहाँ हाँ तभी कहें जब वह इस कोड जैसा ही हो:';

  @override
  String get syncKeysPaired => 'यह फ़ोन अब आपका सिंक किया हुआ डेटा खोलता है।';

  @override
  String get syncKeysAddWaiting =>
      'नए फ़ोन का इंतज़ार है। यह स्क्रीन खुली रखें।';

  @override
  String get syncKeysAddNone =>
      'अभी कोई फ़ोन अनुरोध नहीं कर रहा है। नए फ़ोन पर साइन इन करें और “इस फ़ोन को मेरे दूसरे फ़ोन पर मंज़ूरी दें” चुनें।';

  @override
  String get syncKeysAddWho =>
      'ये फ़ोन आपका सिंक किया हुआ डेटा खोलने का अनुरोध कर रहे हैं। किसी एक को तभी चुनें जब आपने अभी-अभी खुद उसका अनुरोध किया हो, उस फ़ोन पर जो आपके हाथ में है:';

  @override
  String get syncKeysLookAgain => 'फिर से देखें';

  @override
  String get syncKeysSameCode => 'कोड वही है, यह फ़ोन जोड़ें';

  @override
  String get syncKeysNotSame => 'कोड अलग हैं';

  @override
  String get syncKeysAdded => 'नया फ़ोन जोड़ दिया गया। यह अब से सिंक करता है।';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device” आपका सिंक किया हुआ डेटा खोलने का अनुरोध कर रहा है। हाँ तभी कहें जब आपने अभी-अभी खुद इसका अनुरोध किया हो, उस फ़ोन पर जो आपके हाथ में है, और वह यही कोड दिखाए: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'अगर यह आप नहीं थे, तो अपना पासवर्ड बदलें और किसी भी अनजान फ़ोन को मंज़ूरी न दें।';

  @override
  String get syncKeysNotYouApple =>
      'अगर यह आप नहीं थे, तो अपना Apple खाता सुरक्षित करें, जैसे वहाँ नया पासवर्ड रखकर, और किसी भी अनजान फ़ोन को मंज़ूरी न दें।';

  @override
  String get syncKeysNotYouGoogle =>
      'अगर यह आप नहीं थे, तो अपना Google खाता सुरक्षित करें, जैसे वहाँ नया पासवर्ड रखकर, और किसी भी अनजान फ़ोन को मंज़ूरी न दें।';

  @override
  String get syncKeysNotYouOther =>
      'अगर यह आप नहीं थे, तो साइन इन करने का अपना तरीका सुरक्षित करें और किसी भी अनजान फ़ोन को मंज़ूरी न दें।';

  @override
  String get syncKeysStartOverNotNeeded =>
      'यह फ़ोन पहले से आपका सिंक किया हुआ डेटा खोलता है। कुछ भी नए सिरे से शुरू करने की ज़रूरत नहीं है।';

  @override
  String get syncKeysStartOverNothing =>
      'अभी कोई एन्क्रिप्टेड सिंक नहीं है जिसे नए सिरे से शुरू किया जा सके।';

  @override
  String get syncKeysStartOverRaced =>
      'उसी समय किसी दूसरे फ़ोन ने आपकी कुंजियाँ बदल दीं। यहाँ कुछ भी नहीं बदला गया। वापस जाएँ और फिर से देखें।';

  @override
  String get syncKeysStartOverOlderBody =>
      'यह फ़ोन अब भी वह डेटा खोलता है जो इसके इस्तेमाल के दौरान सिंक हुआ था। अगर आप नए सिरे से शुरू करते हैं, तो इस फ़ोन के सिंक बंद होने के बाद आपके दूसरे फ़ोन ने जो सिंक किया, वह बंद रहता है: इसे इस फ़ोन पर नहीं खोला जा सकता, और कोई भी इसे आपके लिए नहीं खोल सकता, हम भी नहीं। आपके दूसरे फ़ोन तब तक सिंक नहीं करते जब तक आप उन्हें फिर से मंज़ूरी न दें।';

  @override
  String get syncKeysStartOverOlderAgree =>
      'मैं समझता/समझती हूँ कि मेरे दूसरे फ़ोन ने बाद में जो डेटा सिंक किया, उसे यहाँ नहीं खोला जा सकता।';

  @override
  String get syncKeysPairDiffer =>
      'अगर कोड एक जैसे नहीं हैं, तो दूसरे फ़ोन पर किसी चीज़ को मंज़ूरी न दें और यहाँ फिर से शुरू करें।';

  @override
  String get syncKeysStartAgain => 'फिर से शुरू करें';

  @override
  String get syncKeysNotSameNext =>
      'नए फ़ोन पर “फिर से शुरू करें” पर टैप करें, फिर यहाँ उसे एक बार और चुनें।';

  @override
  String get syncKeysChanged =>
      'इस बीच आपका खाता या यह फ़ोन बदल गया। एक बार और कोशिश करने से पहले फिर से देखें।';

  @override
  String get searchClearTooltip => 'खोज साफ़ करें';

  @override
  String get zReportPhotoRemove => 'फ़ोटो हटाएँ';

  @override
  String get healthReadNoneHere =>
      'यह फ़ोन इनमें से कोई भी स्वास्थ्य प्रकार नहीं दे सकता।';

  @override
  String get startSimpleIntro =>
      'चैट में अपने दिन के बारे में बताकर शुरू करें। ऐप जितना इस्तेमाल करेंगे, यहाँ उतना ज़्यादा दिखेगा।';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count और क्षेत्र इस्तेमाल करने पर यहाँ दिखेंगे',
      one: '$count और क्षेत्र इस्तेमाल करने पर यहाँ दिखेगा',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'पूरी शुरुआती स्क्रीन दिखाएँ';

  @override
  String get startShowSimple => 'सरल शुरुआती स्क्रीन इस्तेमाल करें';

  @override
  String get correctionValueGone => 'एक रिकॉर्ड जो अब मौजूद नहीं है';

  @override
  String get ritualTitleMorning => 'आपकी सुबह';

  @override
  String get ritualTitleEvening => 'आपकी शाम';

  @override
  String get ritualCardStart =>
      'कुछ छोटे सवाल, हर उस क्षेत्र के लिए एक जिसे आप इस्तेमाल करते हैं।';

  @override
  String get ritualCardContinue => 'जहाँ छोड़ा था वहीं से जारी रखें।';

  @override
  String get ritualQuestionSleep => 'नींद कैसी रही?';

  @override
  String get ritualQuestionIntention => 'आज आपके लिए सबसे ज़रूरी क्या है?';

  @override
  String get ritualQuestionMood => 'आज शाम आप कैसा महसूस कर रहे हैं?';

  @override
  String get ritualQuestionSpend => 'कोई खर्च या भुगतान?';

  @override
  String get ritualQuestionLearn => 'कुछ सीखा या कुछ सीखना चाहते हैं?';

  @override
  String get ritualQuestionDone => 'आज क्या पूरा हुआ?';

  @override
  String get ritualQuestionVehicle =>
      'वाहन के बारे में कुछ, जैसे ईंधन या सर्विस?';

  @override
  String get ritualQuestionOpen => 'कुछ नोट करना है?';

  @override
  String ritualStep(int current, int total) {
    return 'सवाल $current / $total';
  }

  @override
  String get ritualAnswerHint => 'आपका जवाब';

  @override
  String get ritualSend => 'भेजें';

  @override
  String get ritualSkip => 'छोड़ें';

  @override
  String get ritualNotToday => 'आज नहीं';

  @override
  String get ritualDoneMorning => 'आज सुबह के लिए इतना ही।';

  @override
  String get ritualDoneEvening => 'आज शाम के लिए इतना ही।';

  @override
  String get ritualNothingTaken =>
      'यहाँ सहेजने लायक कुछ नहीं है। आप कभी भी चैट में बता सकते हैं।';

  @override
  String get ritualSettled => 'अभी पूछने के लिए और कुछ नहीं है।';

  @override
  String get ritualSkipped => 'ठीक है। अगली बार मिलते हैं।';

  @override
  String get ritualIsOff => 'सुबह और शाम के सवाल बंद हैं।';

  @override
  String get ritualEnded =>
      'ये सवाल कुछ समय पहले खोले गए थे, इसलिए अब इनके जवाब नहीं लिए जाते।';

  @override
  String get ritualOtherAccount =>
      'अभी दूसरा खाता खुला है, इसलिए यहाँ कुछ सहेजा नहीं जाता।';

  @override
  String ritualDayNote(String day) {
    return 'ये जवाब $day में जाते हैं।';
  }

  @override
  String get ritualTurnOff => 'बंद करें';

  @override
  String get ritualTurnOn => 'चालू करें';

  @override
  String get ritualOffSaid =>
      'सुबह और शाम के सवाल बंद हैं। आप इन्हें सेटिंग्स में फिर चालू कर सकते हैं।';

  @override
  String get ritualChoiceNotKept =>
      'यह विकल्प सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get ritualBackToToday => 'आज पर वापस जाएँ';

  @override
  String get ritualSettingsTitle => 'सुबह और शाम के सवाल';

  @override
  String get ritualSettingsSub =>
      'सुबह और शाम आज में कुछ छोटे सवाल। छोड़ना हमेशा ठीक है।';

  @override
  String get settingsNoticesTitle => 'सूचनाएँ';

  @override
  String get settingsNoticesSub =>
      'आपके लगाए अनुस्मारक अपने समय पर आते हैं। LifeOS अपनी ओर से हफ्ते में ज़्यादा से ज़्यादा तीन बार लिखता है और रात में नहीं। बंद होने पर कुछ नहीं आता।';

  @override
  String get settingsNoticesBlocked =>
      'आपका फ़ोन LifeOS की सूचनाओं की अनुमति नहीं देता। इसे फ़ोन की सेटिंग में बदला जा सकता है।';

  @override
  String get startShowRiver => 'दिन की धारा दिखाएँ';

  @override
  String get healthNeedsSignIn =>
      'पहले साइन इन करें। स्वास्थ्य डेटा की अनुमति आपके खाते से जुड़ी है; खाते के बिना न कुछ पूछा जाता है, न पढ़ा जाता है।';

  @override
  String healthNeedsPermission(String source) {
    return 'पहले LifeOS में स्वास्थ्य डेटा की अनुमति दें। उसके बाद $source पूछेगा कि क्या पढ़ा जा सकता है।';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source इस फ़ोन पर काम नहीं करता। आप फिर भी LifeOS को अपनी नींद और वर्कआउट के बारे में बता सकते हैं।';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source इंस्टॉल नहीं है या उसे अपडेट चाहिए। पहले वह करें, फिर दोबारा कोशिश करें।';
  }

  @override
  String get healthStoreGet => 'स्टोर खोलें';

  @override
  String healthSheetFailed(String source) {
    return '$source की अनुमति स्क्रीन नहीं खुली। कुछ भी नहीं पढ़ा गया।';
  }

  @override
  String get importPickerFailed =>
      'फ़ाइल विंडो या फ़ाइल नहीं खुल सकी। कुछ भी नहीं बदला गया। दोबारा कोशिश करें या कोई दूसरी फ़ाइल चुनें।';

  @override
  String get confirmSwitchTitle => 'सहेजने से पहले पूछें';

  @override
  String get confirmSwitchSub =>
      'बंद होने पर, चैट में लिखा गया स्पष्ट नया ख़र्च तुरंत सहेजा जाता है, उस पर “बिना पूछे सहेजा गया” लिखा होता है और उसे पूर्ववत किया जा सकता है। बाकी सब कुछ पहले की तरह पूछा जाता है।';

  @override
  String get confirmSwitchCardOff => 'स्पष्ट ख़र्च बिना पूछे सहेजें';

  @override
  String get confirmSwitchCardOn => 'सहेजने से पहले फिर से पूछें';

  @override
  String get confirmSwitchSaidOff =>
      'अब से स्पष्ट नया ख़र्च बिना पूछे सहेजा जाएगा। आप उसे पूर्ववत कर सकते हैं, और बाकी सब कुछ पूछा जाएगा। वापस बदलने के लिए लिखें “सहेजने से पहले पूछें”।';

  @override
  String get confirmSwitchSaidOn => 'सहेजने से पहले पूछा जाएगा।';

  @override
  String get openChoiceTitle => 'एक चुनाव बाकी है';

  @override
  String openChoiceLastCommon(String value) {
    return 'आखिरी साझा मान: $value';
  }

  @override
  String get openChoiceNoCommon => 'अभी कोई साझा मान नहीं';

  @override
  String get openChoiceKeepBoth => 'दोनों रखें';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 रिकॉर्ड में चुनाव बाकी है; कुल में आखिरी साझा मान लिया गया है';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 रिकॉर्ड कुल में शामिल नहीं: कोई साझा मान नहीं';
  }

  @override
  String get recordFieldDirection => 'दिशा';

  @override
  String get recordFieldTxType => 'लेनदेन का प्रकार';

  @override
  String get recordFieldAvgPrice => 'औसत कीमत';

  @override
  String get recordFieldOdometerKm => 'ओडोमीटर (किमी)';

  @override
  String get recordFieldEnergyKwh => 'ऊर्जा (kWh)';

  @override
  String get recordFieldSets => 'सेट';

  @override
  String get recordFieldReps => 'दोहराव';

  @override
  String get recordFieldAvgHeartRate => 'औसत हृदय गति';

  @override
  String get recordFieldMaxHeartRate => 'अधिकतम हृदय गति';

  @override
  String get recordFieldHrZoneMinutes => 'हृदय गति क्षेत्र के मिनट';

  @override
  String get recordFieldDistanceKm => 'दूरी (किमी)';

  @override
  String get recordFieldZoneMinutes => 'क्षेत्र के मिनट';

  @override
  String get recordFieldSodiumMg => 'सोडियम (मिग्रा)';

  @override
  String get recordFieldPotassiumMg => 'पोटैशियम (मिग्रा)';

  @override
  String get recordFieldMagnesiumMg => 'मैग्नीशियम (मिग्रा)';

  @override
  String get recordFieldOmega3G => 'ओमेगा-3 (ग्रा)';

  @override
  String get recordFieldIronMg => 'आयरन (मिग्रा)';

  @override
  String get recordFieldVitB12Mcg => 'विटामिन B12 (µg)';

  @override
  String get recordFieldVitDIu => 'विटामिन D (IU)';

  @override
  String get recordFieldZincMg => 'ज़िंक (मिग्रा)';

  @override
  String get recordFieldGlycemicLoad => 'ग्लाइसेमिक लोड';

  @override
  String get recordFieldPortionGrams => 'मात्रा (ग्रा)';

  @override
  String get recordFieldLeftArmCm => 'बायाँ हाथ (सेमी)';

  @override
  String get recordFieldRightArmCm => 'दायाँ हाथ (सेमी)';

  @override
  String get recordFieldLeftThighCm => 'बाईं जाँघ (सेमी)';

  @override
  String get recordFieldRightThighCm => 'दाईं जाँघ (सेमी)';

  @override
  String get recordFieldLeftCalfCm => 'बाईं पिंडली (सेमी)';

  @override
  String get recordFieldRightCalfCm => 'दाईं पिंडली (सेमी)';

  @override
  String get recordFieldShouldersCm => 'कंधे (सेमी)';

  @override
  String get recordFieldLabName => 'प्रयोगशाला';

  @override
  String get recordFieldBurnoutScore => 'बर्नआउट स्कोर';

  @override
  String get recordFieldMentalClarity => 'मानसिक स्पष्टता';

  @override
  String get recordFieldDeepWorkHours => 'गहन काम (घंटे)';

  @override
  String get recordFieldBreathworkMinutes => 'श्वास अभ्यास (मिनट)';

  @override
  String get recordFieldIntakeTiming => 'लेने का समय';

  @override
  String get recordFieldScheduledTimes => 'निर्धारित समय';

  @override
  String get recordFieldIsCyclic => 'चक्रों में लिया जाता है';

  @override
  String get recordFieldCycleDaysOn => 'लेने के दिन';

  @override
  String get recordFieldCycleDaysOff => 'विराम के दिन';

  @override
  String get recordFieldScheduledTime => 'तय समय';

  @override
  String get recordFieldIsTaken => 'लिया गया';

  @override
  String get recordFieldCompletedDaysJson => 'पूरे किए गए दिन';

  @override
  String get recordFieldScore => 'स्कोर';
}
