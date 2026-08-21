// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get health => 'الصحة';

  @override
  String get finance => 'المالية';

  @override
  String get education => 'التعليم';

  @override
  String get life => 'الحياة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get steps => 'الخطوات';

  @override
  String get sleep => 'النوم';

  @override
  String get heartRate => 'معدل ضربات القلب';

  @override
  String get weight => 'الوزن';

  @override
  String get budget => 'الميزانية';

  @override
  String get goals => 'الأهداف';

  @override
  String get journal => 'اليوميات';

  @override
  String get vehicle => 'المركبة';

  @override
  String get today => 'اليوم';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get add => 'إضافة';

  @override
  String get search => 'بحث';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجح';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get version => 'الإصدار';

  @override
  String get calories => 'السعرات الحرارية';

  @override
  String get protein => 'البروتين';

  @override
  String get carbs => 'الكربوهيدرات';

  @override
  String get fat => 'الدهون';

  @override
  String get fiber => 'الألياف';

  @override
  String get water => 'الماء';

  @override
  String get medicalDisclaimerTitle => 'إخلاء المسؤولية الطبية';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS هو أداة مصممة لمساعدتك على تتبع مقاييس صحتك الشخصية. الغرض من التطبيق ليس تشخيص الأمراض أو علاجها أو تقديم نصائح طبية. البيانات والرؤى داخل التطبيق ليست بديلاً عن أخصائي الرعاية الصحية المؤهل.\n\nلا تتخذ قرارات صحية بناءً على بيانات LifeOS وحدها. استشر مقدم رعاية صحية مرخصًا قبل تغيير أي دواء أو علاج أو البدء بنظام جديد.\n\nفي حالة الطوارئ، اتصل برقم الطوارئ المحلي على الفور.\n\nاستخدامك لـ LifeOS يعني أنك تقبل هذا الإخلاء.';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'لقد قرأت وأقبل هذا الإخلاء';

  @override
  String get medicalDisclaimerAcceptButton => 'متابعة';

  @override
  String get medicalDisclaimerCloseButton => 'إغلاق';

  @override
  String get close => 'إغلاق';

  @override
  String get restorePurchases => 'استعادة';

  @override
  String get restoreCompleted => 'تمت الاستعادة.';

  @override
  String get subscriptionActivated => 'تم تفعيل اشتراكك بنجاح.';

  @override
  String get addVehicle => 'إضافة مركبة';

  @override
  String get invalidNumber => 'الرجاء إدخال رقم صالح';

  @override
  String get biologicalAge => 'العمر البيولوجي';

  @override
  String get brainTopBarLabel => 'الدماغ';

  @override
  String get brainCrossPatternsHero => 'أنماط متقاطعة.';

  @override
  String brainInsightsLoadError(Object error) {
    return 'تعذّر تحميل الرؤى: $error';
  }

  @override
  String get brainAskSectionLabel => 'اسأل الدماغ';

  @override
  String get brainAskHelper =>
      'اطرح سؤالاً مبنيًّا على بيانات حياتك الخاصة — مثل: \"ماذا أفعل في الأيام التي أنام فيها أفضل؟\"';

  @override
  String get brainAskThinking => 'الدماغ يفكّر…';

  @override
  String get brainAskButton => 'اسأل الدماغ';

  @override
  String get brainDisclaimerShort =>
      'الاقتراحات لأغراض المعلومات فقط؛ وليست تشخيصًا أو نصيحة استثمارية.';

  @override
  String get brainInsightsEmpty =>
      'لا توجد أنماط بعد — يحتاج الدماغ إلى 5 أيام على الأقل من البيانات المتداخلة.\nسجّل الشيئين نفسيهما (مثل المزاج + النوم) لمدة 5 أيام، وسيظهر هنا أول رابط بين المجالات.';

  @override
  String get brainInsightsEmptyCta => 'ابدأ بقالب';

  @override
  String get brainInsightActionCta => 'حوّل هذا إلى روتين';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return 'رصدت $total علاقة — منها $strong إشارة قوية. أيّها تريد أن تنظر إليه؟';
  }

  @override
  String brainFilterAll(Object count) {
    return 'الكل · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return 'قوية · $count';
  }

  @override
  String get brainInsightsLast90Days => 'آخر 90 يومًا';

  @override
  String get brainNoStrongInFilter => 'لا توجد أنماط قوية في هذا المرشّح.';

  @override
  String get brainCorrelationFootnote =>
      'الأنماط هي ارتباطات. القوة ≥ 0.85 متينة · 0.60–0.85 محتملة. لا تعني وجود سببية — بل إشارات تتغيّر معًا.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'كلما ارتفع \"$a\"، يميل \"$b\" إلى الارتفاع أيضًا.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'كلما ارتفع \"$a\"، يميل \"$b\" إلى الانخفاض.';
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
  String get brainInsightHideWrong => 'خطأ · إخفاء';

  @override
  String get brainMiniChartInsufficient => 'بيانات غير كافية';

  @override
  String get brainAskFieldHint => 'اطرح سؤالاً على دماغك…';

  @override
  String get brainAnswerNeedsModel =>
      'تتطلّب المحادثة نموذج ذكاء اصطناعي على الجهاز (الإعدادات → \"تنزيل ذكاء الدماغ\"). حتى ذلك الحين، تُظهر الأنماط أعلاه الروابط المستخلصة من بياناتك كلما سجّلت روتينك.';

  @override
  String get brainAnswerRoleTag => 'الدماغ';

  @override
  String brainAnswerGroundedCells(Object count) {
    return 'مبنيّ على $count خلية — بياناتك فقط.';
  }

  @override
  String get brainSettingsTopBar => 'إعدادات الدماغ';

  @override
  String get brainSettingsSubtitle =>
      'حالة دماغك على الجهاز وخصوصيته وإدارته — كلّها تحت سيطرتك.';

  @override
  String get brainSettingsPrivacySection => '🔒 الخصوصية';

  @override
  String get brainSettingsAiModelSection => '🧩 حالة نموذج الذكاء الاصطناعي';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'تعذّر قراءة حالة النموذج: $error';
  }

  @override
  String get brainSettingsPreparing => 'جارٍ التحضير…';

  @override
  String get brainSettingsDownloadAi => 'تنزيل ذكاء الدماغ';

  @override
  String get brainModelDownloadConfirmTitle =>
      'هل تريد تنزيل نموذج الذكاء الاصطناعي؟';

  @override
  String get brainModelDownloadConfirmBody =>
      'نموذج الذكاء الاصطناعي على الجهاز تنزيل كبير (~2.4 غيغابايت). يُنصح باستخدام Wi-Fi — قد تُفرض رسوم على بيانات الجوال. وهو اختياري: كل ميزات LifeOS الأخرى تعمل بدونه، وبياناتك لا تغادر جهازك أبدًا.';

  @override
  String get brainModelDownloadConfirmCta => 'تنزيل';

  @override
  String get brainSettingsCycleSection => '🩸 تتبّع الدورة الشهرية';

  @override
  String get brainSettingsCycleDesc =>
      'تبقى كاملةً على جهازك. إذا فعّلتها، تظهر بطاقة دورة في شاشة \"اليوم\"؛ وتنضمّ معلومات الطور إلى رؤاك إلى جانب المزاج والنوم.';

  @override
  String get brainSettingsOpenCycleTracking => 'تفعيل تتبّع الدورة';

  @override
  String get brainSettingsCycleCardOpened =>
      'تم تفعيل بطاقة الدورة في شاشة \"اليوم\".';

  @override
  String get brainSettingsStatsSection => '📊 إحصاءات الدماغ';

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
    return 'تعذّر قراءة عدد الخلايا: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 إعادة ضبط الدماغ';

  @override
  String get brainSettingsResetDesc =>
      'يحذف نهائيًّا جميع خلايا المعرفة في دماغك. لا يمكن التراجع — كن حذرًا.';

  @override
  String get brainSettingsResetting => 'جارٍ إعادة الضبط…';

  @override
  String get brainSettingsResetButton => 'إعادة ضبط الدماغ';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'يبقى دماغك على جهازك مشفّرًا. الاقتراحات لأغراض المعلومات فقط؛ وليست تشخيصًا أو نصيحة استثمارية.';

  @override
  String get brainSettingsPrivacyCard =>
      'دماغك بنسبة 100% على جهازك ومشفّر (sqlite3mc). لا تخرج منه أي بيانات شخصية. تُرسَل فقط استعلامات مجهولة للأسعار/الأخبار/الطقس.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'لم يُنزَّل ذكاء الدماغ بعد. عند تنزيله، يُنظّم أيامك تلقائيًّا ويمكنك طرح أسئلة شخصية على الدماغ. حتى ذلك الحين، لا يجد الدماغ أنماطًا إلا من المعلومات التي تُدخلها يدويًّا.';

  @override
  String get brainSettingsModelLabel => 'النموذج';

  @override
  String get brainSettingsTierLabel => 'المستوى';

  @override
  String get brainSettingsStatusLabel => 'الحالة';

  @override
  String get brainSettingsStatusLoaded => 'محمَّل';

  @override
  String get brainSettingsStatusDownloaded => 'تم التنزيل';

  @override
  String get brainSettingsStatusNotDownloaded => 'لم يُنزَّل';

  @override
  String get brainSettingsCapabilitiesLabel => 'القدرات';

  @override
  String get brainTierBasic => 'أساسي (نص فقط)';

  @override
  String get brainTierStandard => 'قياسي (نص + RAG)';

  @override
  String get brainTierFull => 'كامل (متعدّد الوسائط)';

  @override
  String get brainTierNone => 'لا شيء';

  @override
  String get brainCapabilityGenerate => 'توليد النص';

  @override
  String get brainCapabilityEmbed => 'البحث الدلالي';

  @override
  String get brainCapabilityFunctionCall => 'استخلاص مُهيكل';

  @override
  String get brainCapabilityTranscribe => 'تحويل الكلام إلى نص';

  @override
  String get brainCapabilityVision => 'الفهم البصري';

  @override
  String get brainSettingsCellCountEmpty =>
      'لا توجد خلايا معرفة في دماغك بعد. ابدأه عبر \"إعداد الدماغ\" أو عالِج يومك عبر \"تقرير Z\".';

  @override
  String brainSettingsCellCount(Object count) {
    return 'يحتوي دماغك على $count خلية معرفة.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'جارٍ تنزيل/تحميل نموذج الذكاء الاصطناعي… النموذج الأول كبير (~2.4 جيجابايت) — يُنصح بشبكة Wi-Fi. تُحدَّث الحالة عند الانتهاء.';

  @override
  String get brainSettingsDownloadSuccess =>
      'ذكاء الدماغ جاهز ✅ — ستُولَّد الاقتراحات الآن على الجهاز.';

  @override
  String get brainSettingsDownloadFailed =>
      'تعذّر تحميل النموذج. المطلوب: شبكة + ذاكرة جهاز كافية (رمز HuggingFace لـ embedder/1B). يمكنك المحاولة مرة أخرى.';

  @override
  String get brainSettingsResetDone => 'تمت إعادة ضبط دماغك.';

  @override
  String get brainSettingsResetDialogBody =>
      'ستُحذَف نهائيًّا جميع خلايا المعرفة في دماغك (الملف الصحي، الأهداف، الأيام المعالجة، الأنماط المستخلصة).';

  @override
  String get brainSettingsResetIrreversible =>
      'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get brainSettingsCancel => 'إلغاء';

  @override
  String get brainSetupTopBar => 'إعداد الدماغ';

  @override
  String get brainSetupTitle => 'ابدأ تهيئة دماغك';

  @override
  String get brainSetupSubtitle =>
      'تبقى المعلومات التي تقدّمها على جهازك وتبني دماغك الشخصي. لا يُرسَل أي منها إلى السحابة — شارك ما تشاء، وكلّه اختياري.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 الملف الصحي';

  @override
  String get brainSetupHealthDesc =>
      'كي يحافظ الدماغ على أمان اقتراحاته — ما تضيفه ليس تشخيصًا، بل مجرّد سياق.';

  @override
  String get brainSetupDiseasesLabel => 'الأمراض';

  @override
  String get brainSetupDiseasesHint => 'مثل: السكري من النوع 2';

  @override
  String get brainSetupAllergiesLabel => 'الحساسية';

  @override
  String get brainSetupAllergiesHint => 'مثل: الفول السوداني، حبوب اللقاح';

  @override
  String get brainSetupMedicationsLabel => 'الأدوية';

  @override
  String get brainSetupMedicationsHint => 'مثل: ميتفورمين';

  @override
  String get brainSetupSupplementsLabel => 'المكمّلات';

  @override
  String get brainSetupSupplementsHint => 'مثل: فيتامين D، أوميغا-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 أنا الآن';

  @override
  String get brainSetupCurrentSelfHint => 'كيف تصف نفسك الآن؟';

  @override
  String get brainSetupDreamSelfSection => '✨ أنا التي أحلم بها';

  @override
  String get brainSetupDreamSelfHint => 'من تريد أن تصبح؟';

  @override
  String get brainSetupGoalsSection => '🎯 الأهداف';

  @override
  String get brainSetupGoalsDesc => 'يمكن أن تكون ملموسة أو مجرّدة.';

  @override
  String get brainSetupGoalsLabel => 'أهدافك';

  @override
  String get brainSetupGoalsHint => 'الجري في ماراثون / تقليل وقت الشاشة…';

  @override
  String get brainSetupSeeding => 'جارٍ بناء الدماغ…';

  @override
  String get brainSetupBuildButton => 'أنشئ دماغي';

  @override
  String get brainSetupSkipButton => 'تخطّ الآن';

  @override
  String get brainSetupNeedAtLeastOne =>
      'أضف معلومة واحدة على الأقل لبناء دماغك (مرض، أو هدف، أو \"أنا الآن\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'تم بناء دماغك بـ $count معلومة.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'تم بناء دماغك بـ $count معلومة. وهو الآن جاهز لقراءة أيامك من بياناتك وحدها.';
  }

  @override
  String get brainSetupResultEmpty =>
      'لم يُعثر على معلومات لإضافتها إلى الدماغ. إن أردت، املأ الحقول وحاول مرة أخرى.';

  @override
  String get brainSetupResultRoleTag => 'الدماغ · جاهز';

  @override
  String get brainSetupDisclaimer =>
      'تبقى المعلومات التي تقدّمها على جهازك. الاقتراحات لأغراض المعلومات فقط؛ وليست تشخيصًا أو نصيحة استثمارية.';

  @override
  String get brainSetupAddButton => 'إضافة';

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
  String get brainZReportTopBar => 'تقرير Z';

  @override
  String get brainZReportTitle => 'عالِج يومك في الدماغ';

  @override
  String get brainZReportSubtitle =>
      'في المساء، صِف يومك بجُمل قليلة — يتعلّم الدماغ من بياناتك أنت فقط، ويبقى خاصًّا على جهازك.';

  @override
  String get brainZReportVoiceSection => '🎙 تقرير صوتي';

  @override
  String get brainZReportVoiceDesc =>
      'ابدأ التسجيل، احكِ يومك، ثم أوقفه. بعد التفريغ، يمكنك تعديل النص أدناه — أو كتابته بنفسك.';

  @override
  String get brainZReportFoodSection => '🍽 صورة الطعام';

  @override
  String get brainZReportFoodDesc =>
      'صوّر وجباتك — عندما يصبح الذكاء الاصطناعي جاهزًا، يحلّل كل صورة تلقائيًّا (نوع الطعام + الحصّة).';

  @override
  String get brainZReportTakePhoto => 'التقاط صورة';

  @override
  String get brainZReportPickGallery => 'اختر من المعرض';

  @override
  String get brainZReportAutoAnalyzed =>
      'يُحلَّل تلقائيًّا عندما يصبح الذكاء الاصطناعي جاهزًا.';

  @override
  String get brainZReportProcessSection => '📝 معالجة اليوم';

  @override
  String get brainZReportProcessing => 'الدماغ يعالج…';

  @override
  String get brainZReportEmptyNote =>
      'للمعالجة، صِف يومك أولاً بجُمل قليلة أو أضف صورة طعام.';

  @override
  String get brainZReportNoMetrics =>
      'لم يُستخلَص بعد أي شيء قابل للقياس من هذا التقرير. عند تنزيل ذكاء دماغك، يُنظّم يومك تلقائيًّا.';

  @override
  String brainZReportResultProcessed(Object count) {
    return 'تمت معالجة $count قياسًا في الدماغ. أصبح يومك جزءًا من أنماطك العابرة للمجالات.';
  }

  @override
  String get brainZReportResultRoleTag => 'الدماغ · تمت المعالجة';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'هذه المقاييس بانتظار التأكيد (اشتباه بعدّ مزدوج): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'ماذا فعلت اليوم؟ مثل: \"شربت لترين من الماء، مشيت 8 آلاف خطوة، وتمشّيت 30 دقيقة مساءً…\"';

  @override
  String get brainZReportTranscribing => 'جارٍ التفريغ…';

  @override
  String get brainZReportStopRecording => 'إيقاف التسجيل';

  @override
  String get brainZReportStartRecording => 'بدء التسجيل';

  @override
  String get brainZReportRecordingPulse => 'جارٍ التسجيل';

  @override
  String get brainZReportDisclaimer =>
      'تبقى البيانات الملتقطة على جهازك. الاقتراحات لأغراض المعلومات فقط؛ وليست تشخيصًا أو نصيحة استثمارية.';

  @override
  String get brainCycleOptInQuestion => 'هل تريد تتبّع دورتك الشهرية؟';

  @override
  String get brainCycleOptInPrivacy =>
      'تبقى كاملةً على جهازك ولا تخرج أبدًا. يمكنك إيقافها وحذف كل البيانات في أي وقت.';

  @override
  String get brainCycleOptInYes => 'نعم، إعداده';

  @override
  String get brainCycleOptInNo => 'لا';

  @override
  String get brainCycleOptInSkip => 'تخطّ الآن';

  @override
  String get brainCycleSetupTitle => 'إعداد الدورة';

  @override
  String get brainCycleAvgLength => 'متوسّط طول الدورة';

  @override
  String get brainCycleLastPeriodStart => 'بداية آخر دورة';

  @override
  String get brainCycleRegularityLabel => 'الانتظام';

  @override
  String get brainCycleStatusOptional => 'الحالة (اختياري)';

  @override
  String get brainCycleClear => 'مسح';

  @override
  String get brainCycleSaving => 'جارٍ الحفظ…';

  @override
  String get brainCycleSave => 'حفظ';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value يومًا';
  }

  @override
  String get brainCycleChange => 'تغيير';

  @override
  String get brainCycleTodaysPhase => 'طور اليوم';

  @override
  String get brainCycleEdit => 'تعديل';

  @override
  String get brainCycleLengthRow => 'طول الدورة';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count يومًا';
  }

  @override
  String get brainCycleStatusRow => 'الحالة';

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
      'تعذّرت القراءة الآن. بياناتك آمنة على جهازك.';

  @override
  String get brainMoodRetry => 'حاول مرة أخرى';

  @override
  String get brainMoodTodayLabel => 'اليوم';

  @override
  String get brainMoodEditLink => 'تعديل';

  @override
  String get brainMoodRow => 'مزاجك';

  @override
  String get brainEnergyRow => 'الطاقة';

  @override
  String get brainMoodFormTitle => 'كيف حالك اليوم؟';

  @override
  String get brainMoodLabel => 'المزاج';

  @override
  String get brainMoodFactorsLabel => 'العوامل المؤثّرة';

  @override
  String get brainMoodFactorsHide => 'إخفاء';

  @override
  String get brainMoodFactorsAdd => 'إضافة';

  @override
  String get brainMoodSaving => 'جارٍ الحفظ…';

  @override
  String get brainMoodSave => 'حفظ';

  @override
  String get brainMoodHistoryDisconnected =>
      'تعذّر الاتصال. بياناتك آمنة على جهازك.';

  @override
  String get brainMoodHistoryEmpty =>
      'ليست لديك أي سجلات مزاج بعد. سجّل أول واحد.';

  @override
  String get brainMoodHistoryLast30 => 'آخر 30 يومًا';

  @override
  String get brainMoodHistorySubtitle => 'مزاجك يومًا بيوم. الأعلى = أفضل.';

  @override
  String get brainMoodHistoryRecentEntries => 'أحدث السجلات';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · الطاقة $energy/5';
  }

  @override
  String get brainStreakCurrent => 'السلسلة الحالية';

  @override
  String get brainStreakLongest => 'الأطول';

  @override
  String brainStreakRestart(Object days) {
    return 'ابدأ من جديد — كان أفضل رقم لك $days يومًا 💪';
  }

  @override
  String get brainStreakOneDay => 'يوم واحد';

  @override
  String brainStreakDays(Object count) {
    return '$count يومًا';
  }

  @override
  String get brainStreakFreezeActive => 'التجميد مفعّل — سلسلتك محميّة';

  @override
  String get brainStreakHeatmapEmpty => 'لا توجد بيانات بعد. أكمل يومك الأول.';

  @override
  String get brainStreakLegendCompleted => 'مكتمل';

  @override
  String get brainStreakLegendSkipped => 'متخطّى';

  @override
  String get brainStreakLegendMissed => 'فائت';

  @override
  String get brainStreakBadgeDay => 'يوم';

  @override
  String get brainDomainAddAction => '+ إضافة';

  @override
  String get brainDomainTodayLabel => 'اليوم';

  @override
  String get brainDomainDailySummaryEmpty =>
      'لا يوجد ملخّص لليوم بعد. سيمتلئ مع تقدّم اليوم.';

  @override
  String get educationAreaTitle => 'المجالات · التعليم';

  @override
  String get educationPillToday => 'اليوم';

  @override
  String get educationPillCourses => 'الدورات';

  @override
  String get educationPillBooks => 'الكتب';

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
  String get educationPillPomodoro => 'بومودورو';

  @override
  String get educationPillPlan => 'الخطة';

  @override
  String get educationPillReview => 'التقييم';

  @override
  String get educationAddTaskTemplateChip => '+ إضافة مهمة / قالب';

  @override
  String get educationHubSheetTitle => 'التعليم · إضافة مهمة / قالب';

  @override
  String get educationHubSheetSubtitle =>
      'مهمة سريعة أو قالب جاهز أو أدوات متقدمة.';

  @override
  String get educationSectionQuickAdd => 'إضافة سريعة';

  @override
  String get educationHubNewTaskTitle => 'مهمة جديدة';

  @override
  String get educationHubNewTaskSub => 'إضافة دورة أو كتاب أو واجب';

  @override
  String get educationHubNewBookTitle => 'كتاب جديد';

  @override
  String get educationHubNewBookSub => 'إضافة إلى قائمة القراءة';

  @override
  String get educationSectionStudyTemplates => 'قوالب الدراسة';

  @override
  String get educationHubPomodoroVariantsTitle => 'أنماط بومودورو';

  @override
  String get educationHubPomodoroVariantsSub =>
      'كلاسيكي 25/5، 52/17، 90 دقيقة · 5 أنماط';

  @override
  String get educationHubStudyTechniquesTitle => 'تقنيات الدراسة';

  @override
  String get educationHubStudyTechniquesSub =>
      'التكرار المتباعد، الاستدعاء النشط، فاينمان';

  @override
  String get educationSectionAdvancedTools => 'أدوات متقدمة';

  @override
  String get educationHubWeeklyPlanningTitle => 'التخطيط الأسبوعي';

  @override
  String get educationHubWeeklyPlanningSub => 'توزيع 12 ساعة';

  @override
  String get educationHubWeeklyReviewTitle => 'التقييم الأسبوعي';

  @override
  String get educationHubWeeklyReviewSub => 'ملخصات الساعات والجلسات والعائد';

  @override
  String get educationHubRoutineTemplatesTitle => 'قوالب الروتين';

  @override
  String get educationHubRoutineTemplatesSub => 'كتل دراسة صباحية';

  @override
  String get educationHubHistoryTitle => 'السجل';

  @override
  String get educationHubHistorySub => 'جميع المهام المكتملة';

  @override
  String get educationHeroThisWeek => 'هذا الأسبوع';

  @override
  String get educationHeroStudyLabel => 'دراسة';

  @override
  String get educationPomodoroAppBar => 'التعليم · بومودورو';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return 'الجلسة $session · بقي $minutes دقيقة.';
  }

  @override
  String get educationPomodoroFocusMode => 'وضع التركيز';

  @override
  String get educationPomodoroShortBreak => 'استراحة قصيرة';

  @override
  String get educationPomodoroLongBreak => 'استراحة طويلة';

  @override
  String get educationPomodoroPause => 'إيقاف مؤقت';

  @override
  String get educationPomodoroResume => 'متابعة';

  @override
  String get educationPomodoroBreak => 'استراحة';

  @override
  String get educationPomodoroReset => 'إعادة ضبط';

  @override
  String get educationPomodoroTodaySessions => 'جلسات اليوم';

  @override
  String get educationPomodoroTodayTotalFocus => 'إجمالي تركيز اليوم';

  @override
  String get educationHistoryAppBar => 'التعليم · السجل';

  @override
  String get educationHistoryStudyHistory => 'سجل الدراسة';

  @override
  String get educationHistorySubtitle => 'الاستمرارية والأسابيع الأخيرة.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

  @override
  String get educationHistoryRecentWeeks => 'الأسابيع الأخيرة';

  @override
  String get educationHistoryThisWeek => 'هذا الأسبوع';

  @override
  String get educationHistoryLastWeek => 'الأسبوع الماضي';

  @override
  String get educationHistoryTwoWeeksAgo => 'قبل أسبوعين';

  @override
  String get educationHistoryThreeWeeksAgo => 'قبل 3 أسابيع';

  @override
  String get educationHistoryConsistencyHeatmap => 'خريطة حرارية للاستمرارية';

  @override
  String get educationHistoryLast90Days => 'آخر 90 يومًا';

  @override
  String get educationRoutineEditorAppBar => 'التعليم · تعديل الجدول';

  @override
  String get educationRoutineEditorNoBlocks => 'لا توجد كتل لهذا اليوم';

  @override
  String get educationRoutineEditorAddBlock => 'إضافة كتلة';

  @override
  String get educationRoutineEditorNewBlock => 'كتلة جديدة';

  @override
  String get educationRoutineEditorAddStudyBlock => 'أضف كتلة دراسة';

  @override
  String get educationRoutineEditorTitleHint => 'العنوان (مثل دراسة الصباح)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'البداية: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'النهاية: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'الموضوع (اختياري)';

  @override
  String get educationTaskDetailTitleFallback => 'مهمة';

  @override
  String get educationTaskDetailNotFound => 'لم يتم العثور على المهمة.';

  @override
  String get educationTaskDetailNoEstimate => 'لا يوجد تقدير';

  @override
  String get educationTaskDetailCompleted => 'مكتمل';

  @override
  String get educationTaskDetailInProgress => 'قيد التنفيذ';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'تم العمل $minutes دقيقة اليوم';
  }

  @override
  String get educationTaskDetailProgress => 'التقدم';

  @override
  String get educationTaskDetailAddSession => 'إضافة جلسة دراسة';

  @override
  String get educationTaskDetailMinutesHint => 'دقائق';

  @override
  String get educationTaskDetailAddSessionButton => 'إضافة جلسة';

  @override
  String get educationTaskDetailMarkCompleted => 'وضع علامة كمكتمل';

  @override
  String get educationTaskDetailTaskCompleted => 'اكتملت المهمة';

  @override
  String get educationTaskDetailTodayActivity => 'نشاط اليوم';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · تم العمل $minutes دقيقة';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes دقيقة · تم حفظ $percent%';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'التعليم · المتتبع';

  @override
  String get educationTrackerDetailNotFound => 'لم يتم العثور على المتتبع.';

  @override
  String get educationTrackerDetailCurrentProgress => 'التقدم الحالي';

  @override
  String get educationTrackerDetailThisWeek => 'هذا الأسبوع';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return 'متأخر $minutes دقيقة عن الهدف';
  }

  @override
  String get educationTrackerDetailOnPlan => 'وفق الخطة';

  @override
  String get educationTrackerDetailGoals => 'الأهداف';

  @override
  String get educationTrackerDetailWeeklyGoal => 'الهدف الأسبوعي';

  @override
  String get educationTrackerDetailMonthlyGoal => 'الهدف الشهري';

  @override
  String get educationTrackerDetailDeadline => 'الموعد النهائي';

  @override
  String get educationTrackerDetailHealthScore => 'درجة صحة المتتبع';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'الدرجة: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• كل شيء يبدو رائعًا!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'الدرجة: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• سجلات منتظمة...';

  @override
  String get educationTrackerDetailForecast => 'التوقع طويل المدى';

  @override
  String get educationTrackerDetailForecastLocked =>
      'بالوتيرة الحالية (بمتوسط 140 دقيقة/أسبوع)، ستصل إلى نحو 78% من هدفك السنوي.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => 'اقتراح هدف تكيّفي';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'أنت تتجاوز هدفك الأسبوعي ($percent%)! هل نرفعه بنسبة 10%؟';
  }

  @override
  String get educationTrackerDetailApply => 'تطبيق';

  @override
  String get educationTrackerDetailAddToTomorrow =>
      'إضافة إلى خطة الغد (+30 دقيقة)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage =>
      'إضافة إلى الحزمة الأسبوعية';

  @override
  String get educationWeeklyReviewAppBar => 'التعليم · التقييم الأسبوعي';

  @override
  String get educationWeeklyReviewExporting => 'جارٍ تصدير التقرير...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => 'هذا الأسبوع';

  @override
  String get educationWeeklyReviewSubtitle => 'أداؤك الأسبوعي.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'الأداء الأسبوعي';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours دراسة';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'أكملت $score% من أهدافك هذا الأسبوع.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'حسب الموضوع';

  @override
  String get educationWeeklyReviewAiCoachTag =>
      'مدرب الذكاء الاصطناعي · الأسبوع القادم';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => 'ضبط الأهداف تلقائيًا';

  @override
  String get educationAnalyticsAppBar => 'التعليم · التحليلات';

  @override
  String get educationAnalyticsSubtitle => 'خريطة آخر 30 يومًا.';

  @override
  String get educationAnalyticsKpiTotalHours => 'إجمالي الساعات';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => 'التتابع';

  @override
  String get educationAnalyticsKpiFocusPercent => 'التركيز %';

  @override
  String get educationAnalyticsDailyHours => 'آخر 30 يومًا · الساعات اليومية';

  @override
  String get educationAnalyticsLegendLow => 'قليل';

  @override
  String get educationAnalyticsLegendHigh => 'كثير';

  @override
  String get educationAnalyticsLegendToday => 'اليوم';

  @override
  String get educationAnalyticsFocusByHour => 'شدة التركيز حسب الساعة';

  @override
  String get educationAnalyticsSubjectDistribution => 'توزيع المواد';

  @override
  String get educationAnalyticsFootnote =>
      'تأخذ نسبة التركيز في الاعتبار المقاطعات أثناء البومودورو واستخدام الهاتف. شدة الساعة متحركة على مدى 90 يومًا.';

  @override
  String get educationWeeklyPlanAppBar => 'التعليم · الخطة الأسبوعية';

  @override
  String get educationWeeklyPlanGoalLabel => 'الهدف الأسبوعي';

  @override
  String get educationWeeklyPlanSetGoal => 'حدّد هدفك.';

  @override
  String get educationWeeklyPlanTotalHours => 'إجمالي الساعات الأسبوعية';

  @override
  String get educationWeeklyPlanAllocate => 'تخصيص الوقت';

  @override
  String get educationWeeklyPlanDistribute =>
      'وزّع ساعات هدفك على الدورات النشطة.';

  @override
  String get educationWeeklyPlanNoCourses => 'لا توجد دورات للتخطيط.';

  @override
  String get educationWeeklyPlanSave => 'حفظ الخطة الأسبوعية';

  @override
  String get educationWeeklyPlanSaved => 'تم حفظ الخطة!';

  @override
  String get financePillToday => 'اليوم';

  @override
  String get financePillPortfolio => 'المحفظة';

  @override
  String get financePillBudget => 'الميزانية';

  @override
  String get financePillGoals => 'الأهداف';

  @override
  String get financePillSubscriptions => 'الاشتراكات';

  @override
  String get financePillNews => 'الأخبار';

  @override
  String get financeTopBarHome => 'المجالات · المالية';

  @override
  String get financeTopBarPortfolio => 'المالية · المحفظة';

  @override
  String get financeTopBarBudget => 'المالية · الميزانية';

  @override
  String get financeTopBarGoals => 'المالية · الأهداف';

  @override
  String get financeTopBarNews => 'المالية · الأخبار';

  @override
  String get financeTopBarNewEntry => 'المالية · معاملة جديدة';

  @override
  String get financeRoleTagFinance => 'المالية';

  @override
  String get financeRoleTagPlanner => 'المُخطِّط';

  @override
  String get financeRoleTagGuide => 'الدليل';

  @override
  String get financeRoleTagCommentator => 'المُحلِّل';

  @override
  String get financeAddTransactionTemplateChip => '+ إضافة معاملة / قالب';

  @override
  String get financeHubSheetTitle => 'المالية · إضافة معاملة / قالب';

  @override
  String get financeHubSheetSubtitle =>
      'معاملة سريعة، أو قالب مالي جاهز، أو إدارة.';

  @override
  String get financeSectionQuickTransaction => 'معاملة سريعة';

  @override
  String get financeHubQuickEntryTitle => 'إدخال معاملة سريع';

  @override
  String get financeHubQuickEntrySub => 'دخل، مصروف، تحويل · في نموذج واحد';

  @override
  String get financeSectionFinanceTemplates => 'قوالب مالية';

  @override
  String get financeHubBudgetSystemsTitle => 'أنظمة الميزانية';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20، الميزانية الصفرية، المظاريف · 4 أنظمة';

  @override
  String get financeHubInvestmentStrategiesTitle => 'استراتيجيات الاستثمار';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA، 3-Fund، 60/40، All Weather، FIRE';

  @override
  String get financeHubDebtPlansTitle => 'خطط سداد الديون';

  @override
  String get financeHubDebtPlansSub => 'كرة الثلج، الانهيار، الدمج';

  @override
  String get financeSectionManagement => 'الإدارة';

  @override
  String get financeHubPortfolioMgmtTitle => 'إدارة المحفظة';

  @override
  String get financeHubPortfolioMgmtSub => 'توزيع الأصول';

  @override
  String get financeHubBudgetSub => 'حدود الفئات';

  @override
  String get financeHubGoalsSub => 'صندوق الطوارئ، المنزل، الإجازة';

  @override
  String get financeHubSubscriptionsSub => 'عرض النشطة + غير المستخدمة';

  @override
  String get financeHubNewsSub => 'السوق + المحفظة';

  @override
  String get financeHubRulesTitle => 'قواعد التصنيف التلقائية';

  @override
  String get financeHubRulesSub => 'التاجر → الفئة';

  @override
  String get financeHeroNetWorthLabel => 'صافي الثروة';

  @override
  String get financeEntryAddIncomeTitle => 'إضافة دخل';

  @override
  String get financeEntryAddExpenseTitle => 'إضافة مصروف';

  @override
  String get financeEntryAddSavingsTitle => 'إضافة ادخار';

  @override
  String get financeEntryDefaultTitle => 'المالية';

  @override
  String get financeEntryNounIncome => 'الدخل';

  @override
  String get financeEntryNounExpense => 'المصروف';

  @override
  String get financeEntryNounSavings => 'الادخار';

  @override
  String get financeEntryNounRecord => 'سجل';

  @override
  String get financeEntryTodaysTotal => 'إجمالي اليوم';

  @override
  String get financeEntryAmountLabel => 'المبلغ';

  @override
  String get financeEntryCategoryLabel => 'الفئة';

  @override
  String get financeEntryTargetInvestmentLabel => 'الاستثمار المستهدف';

  @override
  String get financeEntryNoteHint => 'ملاحظة (اختياري)';

  @override
  String financeEntrySaveButton(Object noun) {
    return 'حفظ $noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return 'سجلات $noun اليوم';
  }

  @override
  String get financeEntryInvalidAmountSnack => 'أدخل مبلغًا صالحًا';

  @override
  String get financeQuickSaveButton => 'حفظ المعاملة';

  @override
  String get financeQuickSegmentExpense => 'مصروف';

  @override
  String get financeQuickSegmentIncome => 'دخل';

  @override
  String get financeQuickSegmentTransfer => 'تحويل';

  @override
  String get financeQuickFieldDescription => 'الوصف';

  @override
  String get financeQuickFieldDate => 'التاريخ';

  @override
  String get financeQuickFieldAccount => 'الحساب';

  @override
  String get financeQuickFieldTag => 'وسم';

  @override
  String get financeQuickAddTagPlaceholder => '+ إضافة وسم';

  @override
  String get financeQuickCategoryLabel => 'الفئة';

  @override
  String get financeCategoryGroceries => 'البقالة';

  @override
  String get financeCategoryFood => 'الطعام';

  @override
  String get financeCategoryTransport => 'النقل';

  @override
  String get financeCategoryBills => 'الفواتير';

  @override
  String get financeCategoryHealth => 'الصحة';

  @override
  String get financeCategoryEntertainment => 'الترفيه';

  @override
  String get financeCategoryEducation => 'التعليم';

  @override
  String get financeCategoryOther => 'أخرى';

  @override
  String get financeQuickAiCategorized => 'وضعت علامة عليها كفئة \"البقالة\".';

  @override
  String get financeQuickAiCategorizedDetail =>
      'الموقع + المبلغ + الوقت → تطابق مع نمط متجر Migros. إذا كان خطأً، غيّره من الأسفل.';

  @override
  String get financeBudgetSectionCategories => 'الفئات';

  @override
  String get financeBudgetSectionFixedExpenses => 'المصروفات الثابتة (تلقائي)';

  @override
  String get financeRulesBackLabel => 'المالية';

  @override
  String get financeRulesNewRuleLink => '+ قاعدة جديدة';

  @override
  String get financeRulesHeroTitle => 'قواعد التصنيف\nالتلقائية.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'قواعد التصنيف التلقائي · $count نشطة';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '\"عند وصول معاملة، يتم فحص هذه القواعد بالترتيب؛ وتُسنَد أول فئة مطابقة.\"';

  @override
  String get financeRulesStatActive => 'قواعد نشطة';

  @override
  String get financeRulesStatTotal => 'إجمالي القواعد';

  @override
  String get financeRulesStatAccuracy => 'معدل الدقة';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'تم حذف القاعدة \"$name\"';
  }

  @override
  String get financeRulesFooterNote =>
      'تُنفَّذ القواعد بالترتيب. وإذا لم يكن هناك تطابق، يقترح الذكاء الاصطناعي فئة — وافق عليها أو صحّحها، وسيتعلّم في المرة القادمة.';

  @override
  String get financeRulesDismissDelete => 'حذف';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'الأولوية $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"لا توجد قواعد بعد. أضف واحدة لتُصنَّف المعاملات المستقبلية تلقائيًا.\"';

  @override
  String get financeRulesCreateFirstButton => '+ إنشاء أول قاعدة';

  @override
  String get financeRulesEditorTitle => 'قاعدة جديدة.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"اكتب شرطًا، واختر الفئة المستهدفة. سأختبره في أول معاملة.\"';

  @override
  String get financeRulesEditorIfLabel => 'إذا';

  @override
  String get financeRulesFieldDescription => 'الوصف';

  @override
  String get financeRulesFieldAmount => 'المبلغ';

  @override
  String get financeRulesFieldAccount => 'الحساب';

  @override
  String get financeRulesContainsLabel => 'يحتوي على';

  @override
  String get financeRulesValueHint => 'ستاربكس، مقهى';

  @override
  String get financeRulesAssignCategoryLabel => 'تعيين فئة';

  @override
  String get financeRulesCategoryHint => 'مقاهٍ';

  @override
  String get financeRulesApplyNote =>
      '\"سأطبّق هذه القاعدة على معاملات آخر 30 يومًا — وتُصنَّف المطابقات تلقائيًا.\"';

  @override
  String get financeRulesCancelButton => 'إلغاء';

  @override
  String get financeRulesSaveButton => 'حفظ القاعدة';

  @override
  String get financeGoalsSectionActive => 'الأهداف النشطة';

  @override
  String get financeGoalsSectionCompleted => 'المكتملة';

  @override
  String get financeGoalsHeaderLabel => 'إجمالي تقدّم الأهداف';

  @override
  String get financeNewsSectionMarketSummary => 'ملخص السوق';

  @override
  String get financeNewsHeroTitle => 'عناوين اليوم.';

  @override
  String get financeNewsEmptyState => 'لا توجد أخبار.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get financeNewsSentimentPositive => 'صعود';

  @override
  String get financeNewsSentimentNegative => 'هبوط';

  @override
  String get financeNewsSentimentNeutral => 'محايد';

  @override
  String get financePortfolioSectionAllocation => 'التوزيع';

  @override
  String get financePortfolioSectionHoldings => 'المراكز';

  @override
  String get financePortfolioSectionMonthlySummary => 'الملخص الشهري';

  @override
  String get financePortfolioNetWorthLabel => 'صافي الثروة';

  @override
  String get financePortfolioLast30Days => 'آخر 30 يومًا';

  @override
  String get financeSubsBackLabel => 'المالية';

  @override
  String get financeSubsAddButton => '+ إضافة اشتراك';

  @override
  String get financeSubsCancelBothLink => 'إلغاء كليهما →';

  @override
  String get financeSubsFooterNote =>
      'تُحتسب بيانات الاستخدام من كشوف حسابك البنكي المحفوظة + عدد مرات فتح التطبيق.';

  @override
  String get financeSubsUnusedBadge => 'غير مستخدم';

  @override
  String get healthTopBarLabel => 'المجالات · الصحة';

  @override
  String get healthPillToday => 'اليوم';

  @override
  String get healthPillTraining => 'التدريب';

  @override
  String get healthPillNutrition => 'التغذية';

  @override
  String get healthPillSleep => 'النوم';

  @override
  String get healthPillStress => 'التوتر';

  @override
  String get healthPillMedication => 'الدواء';

  @override
  String get healthPillMeasurement => 'القياس';

  @override
  String get healthPillBloodwork => 'تحليل الدم';

  @override
  String get healthAddRoutineLog => '+ إضافة روتين / سجل';

  @override
  String get healthStressNowLevel => 'مستوى التوتر الحالي';

  @override
  String get healthStressCalm => 'هادئ';

  @override
  String get healthStressVeryHigh => 'مرتفع جداً';

  @override
  String get healthStressSaveNow => 'سجّل الآن';

  @override
  String get healthLast24Hours => 'آخر 24 ساعة';

  @override
  String get healthStressLevelLabel => 'مستوى التوتر';

  @override
  String healthStressSavedSnack(Object level) {
    return 'تم حفظ التوتر $level/10';
  }

  @override
  String get healthNewMeasurement => 'قياس جديد';

  @override
  String get healthMeasurementType => 'نوع القياس';

  @override
  String get healthMeasureWeight => 'الوزن (كجم)';

  @override
  String get healthMeasureBodyFat => 'نسبة الدهون (%)';

  @override
  String get healthMeasureWaist => 'الخصر (سم)';

  @override
  String get healthMeasureHip => 'الورك (سم)';

  @override
  String get healthMeasureChest => 'الصدر (سم)';

  @override
  String get healthMeasureArm => 'الذراع (سم)';

  @override
  String get healthValueLabel => 'القيمة';

  @override
  String get healthValueHintExample => 'مثال: 75.5';

  @override
  String get healthSaveButton => 'حفظ';

  @override
  String get healthRecentMeasurements => 'القياسات الأخيرة';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: تم حفظ $value';
  }

  @override
  String get healthHubSheetTitle => 'الصحة · إضافة روتين / سجل';

  @override
  String get healthHubSheetSubtitle =>
      'اختر سجلاً سريعاً أو قالباً جاهزاً أو مركز الإدارة.';

  @override
  String get healthQuickLog => 'سجل سريع';

  @override
  String get healthAddActivity => 'إضافة نشاط';

  @override
  String get healthAddActivitySub => 'تمرين، وجبة، قياس — في نموذج واحد';

  @override
  String get healthReadyTemplates => 'قوالب جاهزة';

  @override
  String get healthWorkoutPrograms => 'برامج التمرين';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts، PPL، Couch to 5K · 8 برامج';

  @override
  String get healthNutritionPlans => 'خطط التغذية';

  @override
  String get healthNutritionPlansSub =>
      'متوسطي، كيتو، الصيام المتقطع، تنشيف/تضخيم · 9 خطط';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => 'حزم المكملات';

  @override
  String get healthSupplementStacksSub => 'صباح، مساء، قبل التمرين · 8 حزم';

  @override
  String get healthManagement => 'الإدارة';

  @override
  String get healthTrainingManagementMenu => 'إدارة التدريب';

  @override
  String get healthTrainingManagementMenuSub => 'خطة، مجموعة، تقدّم';

  @override
  String get healthNutritionManagementMenu => 'إدارة التغذية';

  @override
  String get healthNutritionManagementMenuSub => 'هدف الماكروز، قالب الوجبات';

  @override
  String get healthMedsSupplementMenu => 'الأدوية والمكملات';

  @override
  String get healthMedsSupplementMenuSub => 'النظام النشط';

  @override
  String get healthRoutinesMenu => 'الروتينات';

  @override
  String get healthRoutinesMenuSub => 'بروتوكول الصباح/المساء';

  @override
  String get healthTimelineMenu => 'الخط الزمني للصحة';

  @override
  String get healthTimelineMenuSub => 'الأحداث، المحطات';

  @override
  String get healthRecoveryMenu => 'تحليل التعافي';

  @override
  String get healthRecoveryMenuSub =>
      'تقلب معدل ضربات القلب، النوم، حمل التوتر';

  @override
  String get healthStressAnalyticsMenu => 'تحليلات التوتر';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX، التكرار';

  @override
  String get healthPss10Menu => 'مقياس PSS-10';

  @override
  String get healthPss10MenuSub => '10 أسئلة · التوتر المُدرَك';

  @override
  String get healthIntegrationsMenu => 'تكاملات الصحة';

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
  String get healthReadinessLabel => 'الجاهزية';

  @override
  String get healthMetricMovement => 'الحركة';

  @override
  String healthErrorWithDetail(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get healthBiologyVitalsHeader => 'البيولوجيا والعلامات الحيوية';

  @override
  String get healthVitalTrendsTitle => 'اتجاهات العلامات الحيوية واللوحة.';

  @override
  String get healthVitalTrendsHeader => 'اتجاهات العلامات الحيوية';

  @override
  String get healthBloodPanelHeader => 'لوحة الدم';

  @override
  String get healthLastBloodPanel => 'آخر لوحة دم';

  @override
  String get healthStatusNormal => 'طبيعي';

  @override
  String get healthNutrientPanelHeader => 'لوحة العناصر الغذائية';

  @override
  String get healthStatusLow => 'منخفض';

  @override
  String get healthRecordsHeader => 'السجلات الصحية';

  @override
  String get healthAllergies => 'الحساسية';

  @override
  String get healthNotRecorded => 'غير مسجّل';

  @override
  String get healthVitalHeartRate => 'معدل ضربات القلب';

  @override
  String get healthVitalBloodOxygen => 'أكسجين الدم';

  @override
  String get healthVitalBodyTemp => 'درجة حرارة الجسم';

  @override
  String get healthVitalBloodGlucose => 'سكر الدم';

  @override
  String get healthBodyTopBarLabel => 'الصحة · الجسم';

  @override
  String get healthBodyTrackingTitle => 'تتبّع الجسم.';

  @override
  String get healthWeightTrend90d => 'اتجاه الوزن · 90 يوماً';

  @override
  String get healthLast5Measurements => 'آخر 5 قياسات';

  @override
  String get healthNewMeasurementButton => '+ قياس جديد';

  @override
  String get healthFromSmartScale => 'الحصول من الميزان الذكي';

  @override
  String get healthNutritionTopBarLabel => 'الصحة · التغذية';

  @override
  String get healthDailyNutritionHeader => 'التغذية اليومية';

  @override
  String get healthTodaysBalanceTitle => 'توازن اليوم.';

  @override
  String get healthMealTimelineHeader => 'الخط الزمني للوجبات';

  @override
  String get healthLowProteinWarning =>
      'انخفاض في تناول البروتين — قد تفكّر في مشروب بروتين.';

  @override
  String get healthMacroCalories => 'السعرات';

  @override
  String get healthMacroProtein => 'البروتين';

  @override
  String get healthMacroCarbs => 'الكربوهيدرات';

  @override
  String get healthMacroFat => 'الدهون';

  @override
  String get healthTrainingTopBarLabel => 'الصحة · التدريب';

  @override
  String get healthFitnessBodyHeader => 'اللياقة والجسم';

  @override
  String get healthTrainingFormTitle => 'التدريب واللياقة.';

  @override
  String get healthWeeklyProgressHeader => 'التقدّم الأسبوعي';

  @override
  String get healthSparklineSoon => 'الرسم المصغّر (قريباً)';

  @override
  String get healthTrainingProgramHeader => 'برنامج التدريب';

  @override
  String get healthNoPlan => 'لا توجد خطة';

  @override
  String healthActiveMinutes(Object minutes) {
    return '$minutes دقيقة نشطة';
  }

  @override
  String get healthBodyCompositionHeader => 'تكوين الجسم';

  @override
  String get healthNoDataYet => 'لا توجد بيانات بعد.';

  @override
  String get healthStatWeight => 'الوزن';

  @override
  String get healthStatFat => 'الدهون';

  @override
  String get healthStatMuscle => 'العضلات';

  @override
  String get healthWellnessTopBarLabel => 'الصحة · مؤشر العافية';

  @override
  String get healthWellnessScoreTitle => 'مؤشر العافية';

  @override
  String get healthDailyReadinessSubtitle => 'الجاهزية اليومية';

  @override
  String get healthTotalWellness => 'إجمالي العافية';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'ثقة منخفضة ($percent%). بعض البيانات مفقودة (النوم أو HRV أو النشاط).';
  }

  @override
  String get healthDomainDistribution => 'توزيع المجالات';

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
  String get healthFactors => 'العوامل';

  @override
  String get healthSuggestion => 'اقتراح';

  @override
  String get healthMedicalDisclaimer => 'لأغراض إعلامية؛ وليست نصيحة طبية.';

  @override
  String get healthMedTopBarLabel => 'الصحة · الدواء';

  @override
  String get healthMedSupplementHeader => 'الأدوية والمكملات';

  @override
  String get healthTodaysScheduleTitle => 'جدول اليوم.';

  @override
  String get healthTodaysScheduleHeader => 'جدول اليوم';

  @override
  String get healthNoMedsToday => 'لا يوجد دواء مجدول لهذا اليوم.';

  @override
  String get healthInteractionWarning => 'تحذير من التفاعل';

  @override
  String get healthInteractionWarningBody =>
      'قد يحدث تفاعل بين المغنيسيوم والمضادات الحيوية إذا تم تناولهما خلال ساعتين.';

  @override
  String get healthSupplementStackHeader => 'حزمة المكملات';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return 'تعذّر حفظ الدواء: $error';
  }

  @override
  String get healthVitalsTopBarLabel => 'الصحة · العلامات الحيوية';

  @override
  String get healthVitalSignalsTitle => 'الإشارات الحيوية.';

  @override
  String get healthBloodworkTopBarLabel => 'الصحة · البيولوجيا · تحليل الدم';

  @override
  String get healthAllMarkersTitle => 'جميع المؤشرات.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count مؤشر · 3 خارج النطاق';
  }

  @override
  String get healthAddPanelButton => '+ إضافة لوحة';

  @override
  String get healthDownloadPdf => 'تنزيل بصيغة PDF';

  @override
  String get healthShareWithDoctor => 'مشاركة مع الطبيب';

  @override
  String get healthBloodworkFooterHelp =>
      'اسحب وأفلت ملفات PDF للوحات أو التقط صورة — يستخرج الذكاء الاصطناعي المؤشرات تلقائياً. تُطبَّع النطاقات المرجعية حسب المختبر.';

  @override
  String get healthBloodworkEntryTitle => 'إدخال جديد';

  @override
  String get healthMarkerLabel => 'المؤشر';

  @override
  String get healthNoteOptionalHint => 'ملاحظة (اختياري)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return 'تم حفظ $marker';
  }

  @override
  String get healthMarkerSearchHint => 'البحث عن مؤشر…';

  @override
  String get healthStatusOutOfOptimal => 'خارج النطاق المثالي';

  @override
  String get healthMarkerNotFound => 'المؤشر غير موجود';

  @override
  String get healthEnterNewValue => 'إدخال قيمة جديدة';

  @override
  String get healthReferenceRange => 'النطاق المرجعي';

  @override
  String get healthStatusOptimal => 'مثالي';

  @override
  String get healthStatusBorderlineLong => 'حدّي';

  @override
  String get healthStatusHigh => 'مرتفع';

  @override
  String get healthWhenLow => 'عند الانخفاض';

  @override
  String get healthWhenHigh => 'عند الارتفاع';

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
  String get healthTrainingManagementTitle => 'إدارة التدريب';

  @override
  String get healthAddProgram => 'إضافة برنامج';

  @override
  String get healthMedsManagementTitle => 'الأدوية والمكملات';

  @override
  String get healthNutritionLabTitle => 'مختبر التغذية';

  @override
  String get healthRoutinesManagementTitle => 'روتينات يومية وأسبوعية';

  @override
  String get healthPss10ScreenTitle => 'تقييم PSS-10';

  @override
  String get healthTimelineScreenTitle => 'الخط الزمني للصحة';

  @override
  String get healthConnectScreenTitle => 'تكاملات الصحة';

  @override
  String get healthAnalyticsScreenTitle => 'تحليلات الصحة';

  @override
  String homeTopBarAreas(Object date) {
    return '5 مجالات · $date';
  }

  @override
  String get homeDomainHealth => 'الصحة';

  @override
  String get homeDomainFinance => 'المالية';

  @override
  String get homeDomainEducation => 'التعليم';

  @override
  String get homeDomainLife => 'الحياة';

  @override
  String get homeDomainVehicle => 'المركبة';

  @override
  String homeVehicleWithName(Object name) {
    return 'المركبة · $name';
  }

  @override
  String get homeVehicleNoneAdded => 'لم تتم إضافة مركبة';

  @override
  String homeVehicleService(Object date) {
    return 'صيانة $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours س نوم';
  }

  @override
  String homeMetricStreak(Object days) {
    return 'سلسلة $days يوم';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '$minutes د اليوم';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total مهمة';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'المواءمة $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count عادة';
  }

  @override
  String get lifeTopBarHome => 'المجالات · الحياة';

  @override
  String get lifeTopBarHabits => 'الحياة · العادات';

  @override
  String get lifeTopBarQuarterlyPlan => 'الحياة · الخطة الفصلية';

  @override
  String get lifeTopBarGoals => 'الحياة · الأهداف';

  @override
  String get lifeTopBarCharacter => 'الحياة · الشخصية';

  @override
  String get lifeTopBarMeditation => 'الحياة · التأمل';

  @override
  String get lifeTopBarBreathing => 'الحياة · التنفّس';

  @override
  String get lifeTopBarVision => 'الحياة · الرؤية';

  @override
  String get lifeTopBarLifestyle => 'الحياة · نمط الحياة';

  @override
  String get lifeTopBarFreedom => 'الحياة · محاكي الحرية';

  @override
  String get lifeTopBarGratitude => 'الحياة · الامتنان';

  @override
  String get lifeCenterScreenTitle => 'مركز الحياة';

  @override
  String get lifePillToday => 'اليوم';

  @override
  String get lifePillGoals => 'الأهداف';

  @override
  String get lifePillAlignment => 'المواءمة';

  @override
  String get lifePillCharacter => 'الشخصية';

  @override
  String get lifePillVision => 'الرؤية';

  @override
  String get lifeRoleTagPsychologist => 'أخصائي نفسي';

  @override
  String get lifeAddLife => '+ إضافة حياة';

  @override
  String get lifeHeroAlignmentThisMonth => 'المواءمة هذا الشهر';

  @override
  String get lifeTodayAlignmentQuestion =>
      'إلى أي مدى كنت متوائمًا مع قيمك اليوم؟';

  @override
  String get lifeTodayHabits => 'عادات اليوم';

  @override
  String get lifeTodayJournal => 'يوميات اليوم';

  @override
  String get lifeHabitsLoading => 'جارٍ تحميل العادات…';

  @override
  String get lifeNoHabitsYet => 'لا توجد عادات بعد.';

  @override
  String get lifeAddHabit => 'إضافة عادة';

  @override
  String get lifeGoalsLoading => 'جارٍ تحميل الأهداف…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'لا توجد خطة فصلية نشطة.';

  @override
  String get lifeCreateQuarterlyPlanCta => 'إنشاء خطة فصلية';

  @override
  String get lifeGoalTotal => 'الإجمالي';

  @override
  String get lifeThisQuarter => 'هذا الفصل';

  @override
  String get lifeMonthlyAlignmentTrend => 'اتجاه المواءمة الشهري';

  @override
  String get lifeTrendThisWeek => 'هذا الأسبوع';

  @override
  String get lifeTrendAverage => 'المتوسط';

  @override
  String get lifeTrendLastWeek => 'الأسبوع الماضي';

  @override
  String get lifeTrendTwoWeeksAgo => 'قبل أسبوعين';

  @override
  String get lifeTrendThreeWeeksAgo => 'قبل 3 أسابيع';

  @override
  String get lifeTrendMonthly => 'شهري';

  @override
  String get lifeTrendRising => 'صاعد';

  @override
  String get lifeTrendFalling => 'هابط';

  @override
  String get lifeTrendNotEnoughData => 'لا توجد بيانات كافية بعد';

  @override
  String get lifeCharacterEmptyMessage =>
      'أدِر سمات شخصيتك في شاشة المزرعة المخصّصة.';

  @override
  String get lifeOpenCharacterFarm => 'فتح مزرعة الشخصية';

  @override
  String get lifeVisionEmptyMessage =>
      'اكتب رؤاك لـ 1/3/5/10 سنوات في الدفتر المخصّص.';

  @override
  String get lifeOpenVisionNotebook => 'فتح دفتر الرؤية';

  @override
  String get lifeJournalHint => 'بماذا تفكّر اليوم؟';

  @override
  String get lifeSaveArrow => 'حفظ →';

  @override
  String get lifeJournalDefaultTitle => 'يوميات';

  @override
  String get lifeJournalSaved => 'تم حفظ اليوميات';

  @override
  String get lifeHubTitle => 'الحياة · إضافة';

  @override
  String get lifeHubSubtitle =>
      'الأهداف والقوالب والأدوات — كلها في قائمة واحدة.';

  @override
  String get lifeHubSectionGoalMgmt => 'الأهداف والإدارة';

  @override
  String get lifeHubNewGoal => 'هدف جديد';

  @override
  String get lifeHubNewGoalSub => 'إنشاء هدف SMART';

  @override
  String get lifeHubQuarterlyPlan => 'خطة فصلية';

  @override
  String get lifeHubQuarterlyPlanSub => '12 أسبوعًا · رؤية → مهمة';

  @override
  String get lifeHubHabits => 'العادات';

  @override
  String get lifeHubHabitsSub => 'تتبّع + تقدّم';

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
  String get lifeHubSectionTemplates => 'قوالب الحياة';

  @override
  String get lifeHubHabitFrameworks => 'أطر العادات';

  @override
  String get lifeHubMeditationPrograms => 'برامج التأمل';

  @override
  String get lifeHubBreathingExercises => 'تمارين التنفّس';

  @override
  String get lifeHubGratitudeJournalTemplate => 'الامتنان واليوميات';

  @override
  String get lifeHubGoalFrameworks => 'أطر الأهداف';

  @override
  String get lifeHubSectionTools => 'أدوات الحياة';

  @override
  String get lifeHubProjects => 'المشاريع';

  @override
  String get lifeHubProjectsSub => 'مشاريع الفصل النشط';

  @override
  String get lifeHubCharacterFarm => 'مزرعة الشخصية';

  @override
  String get lifeHubCharacterFarmSub => '6 سمات · عادات طويلة المدى';

  @override
  String get lifeHubVisionNotebook => 'دفتر الرؤية';

  @override
  String get lifeHubVisionNotebookSub => 'أحلام 1/3/5/10 سنوات';

  @override
  String get lifeHubFreedomSimulator => 'محاكي الحرية';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'الدخل السلبي مقابل مدى تغطية النفقات';

  @override
  String get lifeHubLifeJournal => 'يوميات الحياة';

  @override
  String get lifeHubLifeJournalSub => 'شعور اللحظة + تأمّل يومي';

  @override
  String get lifeHubBreathingSub => 'شاشة التمرين';

  @override
  String get lifeHubGratitudeJournal => 'يوميات الامتنان';

  @override
  String get lifeHubGratitudeJournalSub => '3 عناصر · طقس مسائي';

  @override
  String get lifeHubMeditationProgramsSub => '6 برامج · 7-30 يومًا';

  @override
  String get lifeHabitsTitle => 'العادات';

  @override
  String get lifeHabitsEmptyTitle => 'لم تُضَف أي عادات بعد';

  @override
  String get lifeHabitsEmptyHint => 'اضغط زر + بالأسفل للبدء';

  @override
  String get lifeHabitsAllDone => 'رائع! اكتملت كل العادات!';

  @override
  String get lifeHabitsKeepGoing => 'واصِل، أوشكت على الوصول!';

  @override
  String get lifeHabitChained => 'مترابط';

  @override
  String get lifeNewHabit => 'عادة جديدة';

  @override
  String get lifeHabitNameHint => 'اسم العادة...';

  @override
  String get lifeChooseIcon => 'اختر أيقونة';

  @override
  String get lifeFrequency => 'التكرار';

  @override
  String get lifeFreqDaily => 'كل يوم';

  @override
  String get lifeFreqWeekdays => 'أيام الأسبوع';

  @override
  String get lifeFreqWeekends => 'عطلة نهاية الأسبوع';

  @override
  String get lifeFreqCustom => 'مخصّص';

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
  String get lifeAddHabitButton => 'إضافة عادة';

  @override
  String get lifeQpEmptyTitle => 'لا توجد خطة فصلية نشطة';

  @override
  String get lifeQpEmptyBody =>
      'أنشئ خطة من 12 أسبوعًا\nووجّه طاقتك نحو ما يهم.';

  @override
  String get lifeQpCreateButton => 'إنشاء خطة فصلية';

  @override
  String get lifeQpNotStarted => 'لم تبدأ الخطة بعد';

  @override
  String get lifeQpCompleted => 'اكتملت الخطة';

  @override
  String get lifeQpVision => 'الرؤية';

  @override
  String get lifeQpVisionPlaceholder => 'اضغط لكتابة رؤيتك الفصلية...';

  @override
  String get lifeQpAddFirstGoal => 'اضغط زر + لإضافة هدفك الأول (حتى 4)';

  @override
  String get lifeQpTimelineTitle => 'الجدول الزمني لـ 12 أسبوعًا';

  @override
  String get lifeQpVisionStatementTitle => 'بيان الرؤية';

  @override
  String get lifeQpVisionHint => 'ما الذي تريد أن يدور حوله هذا الفصل؟';

  @override
  String get lifeSave => 'حفظ';

  @override
  String get lifeNewGoalTitle => 'هدف جديد';

  @override
  String get lifeEditGoalTitle => 'تعديل الهدف';

  @override
  String get lifeGoalName => 'اسم الهدف';

  @override
  String get lifeDescriptionOptional => 'الوصف (اختياري)';

  @override
  String get lifeModule => 'الوحدة';

  @override
  String get lifeTargetValue => 'القيمة المستهدفة';

  @override
  String get lifeUnit => 'الوحدة';

  @override
  String get lifeCurrentValue => 'القيمة الحالية';

  @override
  String get lifePriorityRange => 'الأولوية (1-4)';

  @override
  String get lifeAdd => 'إضافة';

  @override
  String get lifeUpdate => 'تحديث';

  @override
  String get lifeModuleHealth => 'الصحة';

  @override
  String get lifeModuleEducation => 'التعليم';

  @override
  String get lifeModuleFinance => 'المالية';

  @override
  String get lifeModuleLife => 'الحياة';

  @override
  String get lifeDeleteGoalTitle => 'حذف الهدف';

  @override
  String get lifeCancel => 'إلغاء';

  @override
  String get lifeDelete => 'حذف';

  @override
  String get lifeDeletePlanTitle => 'حذف الخطة';

  @override
  String get lifeDeletePlanConfirm => 'هل أنت متأكد من حذف هذه الخطة الفصلية؟';

  @override
  String get lifeCenterDailyAlignment => 'المواءمة اليومية';

  @override
  String get lifeCenterScoreEducation => 'التعليم';

  @override
  String get lifeCenterScoreHealth => 'الصحة';

  @override
  String get lifeCenterScoreFinance => 'المالية';

  @override
  String get lifeCenterScoreLifeCenter => 'مركز الحياة';

  @override
  String get lifeCenterScoreSleep => 'النوم';

  @override
  String get lifeCenterLongTermQuestion =>
      'ماذا فعلت اليوم من أجل أهدافك بعيدة المدى؟';

  @override
  String get lifeCenterEntryHint =>
      'مثال: درست ساعتين للامتحان، أرسلت 3 طلبات عمل...';

  @override
  String get lifeCenterCategory => 'الفئة';

  @override
  String get lifeCenterAddEntry => 'إضافة سجل';

  @override
  String get lifeCenterNoEntries => 'لا توجد سجلات بعد. تأمّل في تقدّمك.';

  @override
  String get lifeCenterEmptyEntryWarning => 'اكتب شيئًا عن تقدّمك';

  @override
  String get lifeGoalCreateTitle => 'إنشاء هدف';

  @override
  String get lifeGoalCreateSubtitle => 'حدّد هدف SMART';

  @override
  String get lifeGoalInfoSection => 'تفاصيل الهدف';

  @override
  String get lifeGoalFieldTitle => 'العنوان';

  @override
  String get lifeGoalTitleHint => 'اسم هدفك';

  @override
  String get lifeGoalFieldDescription => 'الوصف';

  @override
  String get lifeGoalDescriptionHint => 'صف هدفك بالتفصيل';

  @override
  String get lifeGoalCategory => 'الفئة';

  @override
  String get lifeGoalCatHealth => 'الصحة';

  @override
  String get lifeGoalCatFinance => 'المالية';

  @override
  String get lifeGoalCatEducation => 'التعليم';

  @override
  String get lifeGoalCatCareer => 'المسار المهني';

  @override
  String get lifeGoalCatRelationships => 'العلاقات';

  @override
  String get lifeGoalCatPersonalGrowth => 'النموّ الشخصي';

  @override
  String get lifeGoalTermType => 'نوع المدة';

  @override
  String get lifeGoalTermShort => 'قصير المدى';

  @override
  String get lifeGoalTermShortRange => '1-3 أشهر';

  @override
  String get lifeGoalTermMedium => 'متوسط المدى';

  @override
  String get lifeGoalTermMediumRange => '3-12 شهرًا';

  @override
  String get lifeGoalTermLong => 'طويل المدى';

  @override
  String get lifeGoalTermLongRange => '1-5 سنوات';

  @override
  String get lifeGoalMeasurable => 'هدف قابل للقياس';

  @override
  String get lifeGoalTargetValue => 'القيمة المستهدفة';

  @override
  String get lifeGoalUnit => 'الوحدة';

  @override
  String get lifeGoalUnitHint => 'كم، ر.س، كتب...';

  @override
  String get lifeGoalDeadline => 'الموعد النهائي';

  @override
  String get lifeGoalPickDate => 'اختر تاريخًا...';

  @override
  String get lifeGoalMilestones => 'المراحل الأساسية';

  @override
  String get lifeGoalAddMilestone => 'إضافة مرحلة';

  @override
  String get lifeGoalPriority => 'الأولوية';

  @override
  String get lifeGoalPriorityLow => 'منخفضة';

  @override
  String get lifeGoalPriorityMedium => 'متوسطة';

  @override
  String get lifeGoalPriorityHigh => 'عالية';

  @override
  String get lifeGoalPriorityCritical => 'حرجة';

  @override
  String get lifeGoalCreateButton => 'إنشاء هدف';

  @override
  String get lifeGoalActiveGoals => 'الأهداف النشطة';

  @override
  String get lifeMilestoneDialogTitle => 'مرحلة أساسية';

  @override
  String get lifeMilestoneNameHint => 'اسم الهدف الفرعي';

  @override
  String get lifeMilestoneDateOptional => 'اختر تاريخًا (اختياري)';

  @override
  String get lifeGoalEmptyTitleWarning => 'يرجى إدخال عنوان للهدف';

  @override
  String get lifeGoalCreated => 'تم إنشاء الهدف';

  @override
  String get lifeLifestyleHubTitle => 'مركز نمط الحياة';

  @override
  String get lifeLifestyleTabWatch => 'المشاهدة';

  @override
  String get lifeLifestyleTabLibrary => 'المكتبة';

  @override
  String get lifeLifestyleTabPlay => 'الألعاب';

  @override
  String get lifeLifestyleAddComingSoon => 'قريبًا: إضافة نشاط';

  @override
  String get lifeLifestyleEmptyWatch => 'لا توجد أفلام أو مسلسلات بعد';

  @override
  String get lifeLifestyleEmptyRead => 'لا توجد كتب بعد';

  @override
  String get lifeLifestyleEmptyPlay => 'لا توجد ألعاب أو هوايات بعد';

  @override
  String get lifeMeditationTitle => 'برامج التأمل';

  @override
  String get lifeMeditationSubtitle => 'تمارين موجَّهة من المبتدئ إلى المتقدّم';

  @override
  String get lifeMeditationSessions => 'الجلسات';

  @override
  String get lifeMeditationStart => 'ابدأ البرنامج';

  @override
  String get lifeBreathingTitle => '4 دقائق من التنفّس.';

  @override
  String get lifeBreathingPhaseInhale => 'شهيق';

  @override
  String get lifeBreathingPhaseHold => 'احبس';

  @override
  String get lifeBreathingPhaseExhale => 'زفير';

  @override
  String get lifeBreathingRhythm => 'الإيقاع';

  @override
  String get lifeBreathingPatternBox => 'صندوقي';

  @override
  String get lifeBreathingPatternCalm => 'هدوء';

  @override
  String get lifeBreathingPatternBalance => 'توازن';

  @override
  String get lifeBreathingPatternLong => 'طويل';

  @override
  String get lifeBreathingPause => 'إيقاف مؤقت';

  @override
  String get lifeBreathingResume => 'استئناف';

  @override
  String get lifeCharacterTitle => 'مزرعة الشخصية.';

  @override
  String get lifeCharacterAvgLast30d => 'المتوسط · آخر 30 يومًا';

  @override
  String get lifeCharacterFooter =>
      'تُحتسب درجات السمات تلقائيًا من ترابط بيانات اليوميات والعادات والمالية والمزاج. لا يمكن تعديلها يدويًا — بل تتغيّر بالعيش.';

  @override
  String get lifeFreedomTitle => 'كم يبقى حتى الحرية؟';

  @override
  String get lifeFreedomNetWorth => 'صافي الثروة';

  @override
  String get lifeFreedomPassiveIncome => 'الدخل السلبي';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ شهر · أرباح + فوائد';

  @override
  String get lifeFreedomMonthlySpendLabel => 'ما تريد إنفاقه شهريًا';

  @override
  String get lifeFreedomAssumptions => 'الافتراضات';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'متوسط التكلفة الشهري (DCA)';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'العائد السنوي المتوقّع';

  @override
  String get lifeFreedomAssumptionInflation => 'التضخّم';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'السحب الآمن';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'رأس المال المستهدف';

  @override
  String get lifeFreedomDisclaimer =>
      'هذا تقدير وليس نصيحة استثمارية. يمكنك تعديل النموذج من الافتراضات.';

  @override
  String get lifeGratitudeTitle => 'امتنان اليوم.';

  @override
  String get lifeGratitudePrompt => '«3 أشياء لهذا اليوم...»';

  @override
  String get lifeGratitudeHint1 => 'الشيء الأول...';

  @override
  String get lifeGratitudeHint2 => 'الشيء الثاني...';

  @override
  String get lifeGratitudeHint3 => 'الشيء الثالث...';

  @override
  String get lifeGratitudeSkip => 'تخطٍّ';

  @override
  String get lifeGratitudeSaved => 'تم حفظ امتنان اليوم.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'نمط آخر 7 أيام';

  @override
  String get lifeVisionYear1 => 'بعد سنة واحدة.';

  @override
  String get lifeVisionYear3 => 'بعد 3 سنوات.';

  @override
  String get lifeVisionYear5 => 'بعد 5 سنوات.';

  @override
  String get lifeVisionYear10 => 'بعد 10 سنوات.';

  @override
  String get lifeVisionEdit => 'تعديل';

  @override
  String get lifeVisionChipFamily => '+ العائلة';

  @override
  String get lifeVisionChipPlace => '+ المكان';

  @override
  String get lifeVisionChipWork => '+ العمل';

  @override
  String get lifeVisionChipHabit => '+ عادة';

  @override
  String get lifeVisionChipRelationship => '+ علاقة';

  @override
  String get lifeVisionFooter =>
      'تغذّي رؤيتك أهدافك ولوحة المواءمة. عرض مواءمة الأهداف →';

  @override
  String get lifeProjectDetailHeader => 'تفاصيل المشروع';

  @override
  String get lifeProjectStatus => 'الحالة';

  @override
  String get lifeProjectCompleted => 'مكتمل';

  @override
  String get lifeProjectInProgress => 'قيد التنفيذ';

  @override
  String get lifeProjectMilestones => 'المراحل الأساسية';

  @override
  String get lifeProjectRequiredResources => 'الموارد المطلوبة';

  @override
  String get miscVehicleTopBarLabel => 'المجالات · المركبة';

  @override
  String get miscVehicleHubChip => '+ وقود / صيانة / قالب';

  @override
  String get miscVehiclePillToday => 'اليوم';

  @override
  String get miscVehiclePillService => 'الصيانة';

  @override
  String get miscVehiclePillInsurance => 'التأمين';

  @override
  String get miscVehiclePillFuel => 'الوقود';

  @override
  String get miscVehiclePillCost => 'التكلفة';

  @override
  String get miscVehiclePillVehicles => 'المركبات';

  @override
  String get miscVehicleHubSheetTitle => 'المركبة · إضافة';

  @override
  String get miscVehicleHubSheetSubtitle =>
      'أضف وقودًا أو صيانة أو مصروفًا أو قالب صيانة.';

  @override
  String get miscVehicleSectionQuickAdd => 'إضافة سريعة';

  @override
  String get miscVehicleQuickFuelTitle => 'تعبئة الوقود';

  @override
  String get miscVehicleQuickFuelSub => 'اللترات، السعر، المحطة';

  @override
  String get miscVehicleQuickServiceTitle => 'سجل الصيانة';

  @override
  String get miscVehicleQuickServiceSub => 'زيت، فلتر، قطع';

  @override
  String get miscVehicleQuickExpenseTitle => 'مصروف';

  @override
  String get miscVehicleQuickExpenseSub => 'موقف، رسوم عبور، تأمين';

  @override
  String get miscVehicleSectionTemplates => 'قوالب الصيانة';

  @override
  String get miscVehicleTplScheduleTitle => 'جدول الصيانة';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K كم · قياسي';

  @override
  String get miscVehicleTplByFuelTitle => 'حسب نوع الوقود';

  @override
  String get miscVehicleTplByFuelSub => 'بنزين، ديزل، خاص بالهجين/الكهربائي';

  @override
  String get miscVehicleTplSeasonalTitle => 'التحضير الموسمي';

  @override
  String get miscVehicleTplSeasonalSub => 'الشتاء (أكتوبر) · الصيف (مارس)';

  @override
  String get miscVehicleKpiConsumption => 'الاستهلاك';

  @override
  String get miscVehicleKpiConsumptionSub => 'متوسط آخر 30 يومًا';

  @override
  String get miscVehicleKpiThisMonth => 'هذا الشهر';

  @override
  String get miscVehicleKpiMonthly => 'شهري';

  @override
  String get miscVehicleKpiMonthlySub => 'وقود + صيانة';

  @override
  String get miscProgramsTopBarLabel => 'البرامج';

  @override
  String get miscProgramsHeroSubtitle =>
      'بنية متعددة الأيام، تطور تدريجي. تغيير أعمق بكثير من عادة واحدة.';

  @override
  String get miscSectionActive => 'نشط';

  @override
  String get miscProgramUnknown => 'غير معروف';

  @override
  String get miscProgramsSectionLibrary => 'المكتبة';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return 'اليوم $currentDay / $total';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days يومًا';
  }

  @override
  String get miscProgramCtaActive => 'نشط';

  @override
  String get miscProgramStart => 'ابدأ البرنامج';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ لقد بدأت برنامج \"$name\"';
  }

  @override
  String miscLoadFailed(Object error) {
    return 'فشل التحميل: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'البرنامج';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return 'اليوم $currentDay · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return 'تم استئناف \"$name\"';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ اكتمل اليوم $day · تمت إضافة $count روتين جديد';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ اكتمل اليوم $day';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return 'تمت إعادة تشغيل \"$name\"';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ لقد بدأت برنامج \"$name\"';
  }

  @override
  String get miscProgramStartButton => 'ابدأ البرنامج';

  @override
  String get miscProgramSectionDays => 'الأيام';

  @override
  String get miscProgramPauseButton => 'إيقاف البرنامج مؤقتًا';

  @override
  String miscProgramPausedSnack(Object name) {
    return 'تم إيقاف \"$name\" مؤقتًا — استأنف متى شئت';
  }

  @override
  String get miscProgramAbandonTitle => 'إنهاء البرنامج؟';

  @override
  String miscProgramAbandonBody(Object name) {
    return 'سيتم إيقاف \"$name\". يبقى تقدمك محفوظًا ويمكنك البدء من جديد في أي وقت.';
  }

  @override
  String get miscCancel => 'إلغاء';

  @override
  String get miscProgramAbandonConfirm => 'إنهاء';

  @override
  String miscProgramStoppedSnack(Object name) {
    return 'تم إيقاف \"$name\"';
  }

  @override
  String get miscProgramAbandonFooter => 'إنهاء البرنامج';

  @override
  String miscProgramDayLabel(Object day) {
    return 'اليوم $day';
  }

  @override
  String get miscProgramPausedBadge => 'متوقف مؤقتًا';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\" متوقف مؤقتًا حاليًا. استأنف متى شئت — ستكمل من اليوم الذي توقفت عنده، دون فقدان أي يوم.';
  }

  @override
  String get miscProgramResumeButton => 'استئناف';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return 'اليوم — اليوم $day';
  }

  @override
  String get miscProgramTodayDone => 'اكتمل اليوم ✓';

  @override
  String get miscProgramCompleteToday => 'أكمل اليوم';

  @override
  String get miscProgramFinishedBadge => 'اكتمل';

  @override
  String miscProgramDaysCompleted(Object days) {
    return 'اكتمل $days يومًا 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'أنشئ روتينك الخاص في Smart Builder';

  @override
  String get miscProgramRestartButton => 'إعادة تشغيل البرنامج';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'الأسبوع $week · رسالتك';
  }

  @override
  String get miscProgramLetterPreparing => 'يتم تحضير رسالتك…';

  @override
  String get miscZRaporuTopBarLabel => 'الحياة · تقرير Z';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count تقرير';
  }

  @override
  String get miscZRaporuTitle => 'تقرير Z اليومي';

  @override
  String get miscZRaporuSubtitle => 'لخّص يومك في 5 دقائق';

  @override
  String get miscZRaporuMicroTip =>
      'عزّز انتظام تقرير Z اليومي! لقد أرسلت 4 تقارير في آخر 7 أيام.';

  @override
  String get miscZRaporuRecording => 'جارٍ التسجيل...';

  @override
  String get miscZRaporuTapToSpeak => 'اضغط للتحدث';

  @override
  String get miscZRaporuTextHint => 'أو اكتب هنا...';

  @override
  String get miscZRaporuExtractFields => 'المجالات المراد استخراجها';

  @override
  String get miscZRaporuModuleHealth => 'الصحة';

  @override
  String get miscZRaporuModuleFinance => 'المالية';

  @override
  String get miscZRaporuModuleEducation => 'التعليم';

  @override
  String get miscZRaporuModuleLife => 'الحياة';

  @override
  String get miscZRaporuSubmit => 'إرسال تقريري';

  @override
  String get miscZRaporuExtractedData => 'البيانات المستخرجة';

  @override
  String get miscZRaporuPreviousReports => 'التقارير السابقة';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return 'تم استخراج $count بيانات';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'الرجاء إدخال نص أو التسجيل';

  @override
  String get miscZRaporuProcessing => 'جارٍ معالجة التقرير...';

  @override
  String get miscPaywallDisclaimerHeader => 'إشعار';

  @override
  String get miscPaywallDisclaimerBody =>
      'يتجدد الاشتراك تلقائيًا في نهاية كل فترة؛ يمكنك الإلغاء في أي وقت. يتم خصم الدفع عبر App Store / Google Play. ';

  @override
  String get miscPaywallRightOfWithdrawal => 'حق الانسحاب';

  @override
  String get miscPaywallTermsOfUse => 'شروط الاستخدام';

  @override
  String get miscPaywallPrivacyNotice => 'إشعار الخصوصية';

  @override
  String get miscPaywallFree => 'مجاني';

  @override
  String get miscPaywallProductUnavailable =>
      'تعذّر جلب المنتج المحدد من المتجر حاليًا. يُرجى المحاولة مرة أخرى بعد بضع ثوانٍ.';

  @override
  String get miscPaywallPurchasePending =>
      'عملية الشراء قيد الموافقة. سيتم إعلامك عند تأكيدها.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'فشل الاستعادة: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return 'فشل الشراء: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain ميزة Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'ابدأ اشتراكك لفتح جميع المجالات والوصول إلى التحليلات المتقدمة.';

  @override
  String get miscPaywallUpgrade => 'ترقية';

  @override
  String get miscWeeklyTopBarLabel => 'الحياة · تأمّل';

  @override
  String get miscWeeklyTitle => 'تقرير Z';

  @override
  String get miscWeeklySectionEssence => 'جوهر هذا الأسبوع';

  @override
  String get miscWeeklyAiRoleTag => 'تأمّل · الذكاء الاصطناعي';

  @override
  String get miscWeeklySectionRetreat => 'خلوة من 3 أسئلة';

  @override
  String get miscErrorStateTitle => 'حدث خطأ ما';

  @override
  String get onboardingConsentDialogTitle => 'التأكيدات النهائية';

  @override
  String get onboardingConsentIntro =>
      'قبل البدء في استخدام LifeOS، نحتاج إلى الموافقات التالية:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'لقد قرأت سياسة الخصوصية وأوافق عليها';

  @override
  String get onboardingConsentPrivacyLink => 'اقرأ سياسة الخصوصية';

  @override
  String get onboardingConsentTermsTitle => 'أوافق على شروط الاستخدام';

  @override
  String get onboardingConsentTermsLink => 'اقرأ الشروط';

  @override
  String get onboardingConsentAiTitle =>
      'تفعيل ميزات الذكاء الاصطناعي (تُرسَل الاستعلامات إلى Google Gemini)';

  @override
  String get onboardingConsentAiHint =>
      'لا تُستخدَم بياناتك السابقة في تدريب الذكاء الاصطناعي. يمكنك إيقاف ذلك لاحقًا من أنا ← الخصوصية.';

  @override
  String get onboardingConsentSyncTitle => 'المزامنة السحابية (اختياري)';

  @override
  String get onboardingConsentSyncHint =>
      'للمزامنة بين الأجهزة. اتركه مغلقًا إذا لم ترغب.';

  @override
  String get onboardingConsentCancelButton => 'إلغاء';

  @override
  String get onboardingConsentConfirmButton => 'تأكيد والبدء';

  @override
  String get onboardingRecoTopBar => 'موصى به لك';

  @override
  String get onboardingRecoTitle => 'من أين نبدأ؟';

  @override
  String get onboardingRecoSubtitle =>
      'اختر مجالًا — سأقترح مجموعة بداية مدعومة علميًا.';

  @override
  String get onboardingRecoFocusSleep => 'نوم أفضل';

  @override
  String get onboardingRecoFocusFitness => 'الحركة';

  @override
  String get onboardingRecoFocusMind => 'العقل / التوتر';

  @override
  String get onboardingRecoFocusLearning => 'التعلّم / التركيز';

  @override
  String get onboardingRecoFocusNutrition => 'التغذية';

  @override
  String get onboardingRecoFocusNewHabit => 'عادة جديدة';

  @override
  String get onboardingRecoSeededNote =>
      'تم اختياره بناءً على إجاباتك في الإعداد — غيّره إذا أردت.';

  @override
  String get onboardingRecoDailyTimeLabel => 'الوقت اليومي';

  @override
  String get onboardingRecoTimeLow => 'قليل · ٥ د';

  @override
  String get onboardingRecoTimeMedium => 'متوسط · ١٥ د';

  @override
  String get onboardingRecoTimeHigh => 'كثير · ٤٥ د';

  @override
  String get onboardingRecoStructureTitle => 'أريد برنامجًا موجَّهًا';

  @override
  String get onboardingRecoStructureSubtitle =>
      'يضيف رحلة تدريجية تمتد لعدة أيام.';

  @override
  String get onboardingRecoForYouLabel => 'من أجلك';

  @override
  String get onboardingRecoProgramLabel => 'البرنامج';

  @override
  String get onboardingRecoProgramSubtitle => 'رحلة موجَّهة';

  @override
  String get onboardingRecoRoutinesLabel => 'الروتينات';

  @override
  String get onboardingRecoAddAllButton => 'إضافة الكل';

  @override
  String get onboardingRecoSkip => 'تخطٍّ الآن';

  @override
  String get onboardingPersonaHeaderLabel => 'اختيار الهوية';

  @override
  String get onboardingPersonaTitle => 'من أنت؟';

  @override
  String get onboardingPersonaSubtitle =>
      'اختيارك يبني LifeOS حولك — تتشكّل لوحات المعلومات والأهداف الافتراضية واقتراحات الذكاء الاصطناعي وفقًا لذلك.';

  @override
  String get onboardingPersonaConfirmEmpty => 'اختر هوية';

  @override
  String get onboardingPersonaConfirmSelected => 'تأكيد هويتي ←';

  @override
  String get onboardingPersonaAthleteTitle => 'رياضي';

  @override
  String get onboardingPersonaAthleteTagline => 'الأداء، التعافي، التدريب';

  @override
  String get onboardingPersonaProfessionalTitle => 'محترف';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'الإنتاجية، المال، التوازن';

  @override
  String get onboardingPersonaStudentTitle => 'طالب';

  @override
  String get onboardingPersonaStudentTagline =>
      'الدراسة، البطاقات التعليمية، التركيز';

  @override
  String get onboardingPersonaParentTitle => 'والد';

  @override
  String get onboardingPersonaParentTagline => 'العائلة، الروتين، التخطيط';

  @override
  String get onboardingPersonaRetireeTitle => 'متقاعد';

  @override
  String get onboardingPersonaRetireeTagline =>
      'الصحة، الحياة الاجتماعية، الهوايات';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'رائد أعمال';

  @override
  String get onboardingPersonaEntrepreneurTagline =>
      'الأهداف والنتائج الرئيسية، المقاييس، النمو';

  @override
  String get onboardingPersonaCustomTitle => 'مخصّص';

  @override
  String get onboardingPersonaCustomTagline =>
      'جميع لوحات المعلومات مفعّلة، أعدّها بنفسك';

  @override
  String get onboardingHealthAppBarTitle => 'الملف الصحي';

  @override
  String get onboardingHealthStep1Title => 'المعلومات الأساسية';

  @override
  String get onboardingHealthStep1Desc =>
      'نحتاج إلى هذه البيانات لحساب معدّل الأيض الأساسي وإجمالي الإنفاق اليومي بدقّة.';

  @override
  String get onboardingHealthFillAllError => 'يرجى ملء جميع الحقول';

  @override
  String get onboardingHealthGenderMale => 'ذكر';

  @override
  String get onboardingHealthGenderFemale => 'أنثى';

  @override
  String get onboardingHealthFieldAge => 'العمر';

  @override
  String get onboardingHealthFieldHeight => 'الطول';

  @override
  String get onboardingHealthFieldWeight => 'الوزن';

  @override
  String get onboardingHealthStep2Title => 'التاريخ الطبي';

  @override
  String get onboardingHealthStep2Desc =>
      'هل لديك أي حالات أو حساسية أو أدوية حالية؟';

  @override
  String get onboardingHealthAddMedicalItem => 'إضافة عنصر طبي (اختياري)';

  @override
  String get onboardingHealthStep3Title => 'الهدف الأساسي';

  @override
  String get onboardingHealthStep3Desc => 'ما الذي تحاول تحقيقه؟';

  @override
  String get onboardingHealthGoalCut => 'حرق الدهون';

  @override
  String get onboardingHealthGoalBulk => 'زيادة الكتلة';

  @override
  String get onboardingHealthGoalMaintain => 'المحافظة';

  @override
  String get onboardingHealthGoalRecomp => 'إعادة التكوين';

  @override
  String get onboardingHealthStep4Title => 'مستوى النشاط';

  @override
  String get onboardingHealthStep4Desc => 'ما مدى نشاطك في المتوسط؟';

  @override
  String get onboardingHealthActivitySedentary => 'خامل (1.2)';

  @override
  String get onboardingHealthActivityLight => 'خفيف (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'معتدل (1.55)';

  @override
  String get onboardingHealthActivityActive => 'نشِط (1.725)';

  @override
  String get onboardingHealthStep5Title => 'تفضيل النظام الغذائي';

  @override
  String get onboardingHealthStep5Desc => 'كيف تفضّل توزيع المغذّيات الكبرى؟';

  @override
  String get onboardingHealthDietBalanced => 'متوازن';

  @override
  String get onboardingHealthDietHighProtein => 'عالي البروتين';

  @override
  String get onboardingHealthDietLowCarb => 'قليل الكربوهيدرات';

  @override
  String get onboardingHealthStep6Title => 'هيكل التمرين';

  @override
  String get onboardingHealthStep6Desc => 'حدّد تقسيم تمارينك الأسبوعي.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'مسودّة هيكل التقسيم... اضغط التالي الآن.';

  @override
  String get onboardingHealthStep7Title => 'منشئ التمارين';

  @override
  String get onboardingHealthStep7Desc => 'اختر تمارينك لكل يوم.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'أنشئ روتينك... اضغط التالي للانتقال إلى الكارديو';

  @override
  String get onboardingHealthStep8Title => 'هدف الكارديو';

  @override
  String get onboardingHealthStep8Desc => 'الدقائق المستهدفة أسبوعيًا.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'دقيقة / أسبوع';

  @override
  String get onboardingHealthStep9Title => 'هدف الماء';

  @override
  String get onboardingHealthStep9Desc => 'نوصي بـ 35 مل لكل كجم من وزن الجسم.';

  @override
  String get onboardingHealthFieldMlPerDay => 'مل / يوم';

  @override
  String get onboardingHealthStep10Title => 'هدف النوم';

  @override
  String get onboardingHealthStep10Desc => 'استهدف 7–9 ساعات في الليلة.';

  @override
  String get onboardingHealthFieldHours => 'ساعات';

  @override
  String get onboardingHealthStep11Title => 'المراجعة وبناء المحرّك';

  @override
  String get onboardingHealthStep11Desc => 'إليك القيم المرجعية المحسوبة.';

  @override
  String get onboardingHealthSummaryGoal => 'الهدف';

  @override
  String get onboardingHealthSummaryTargetCalories => 'السعرات المستهدفة';

  @override
  String get onboardingHealthSummaryProtein => 'البروتين';

  @override
  String get onboardingHealthSummaryFat => 'الدهون';

  @override
  String get onboardingHealthSummaryCarbs => 'الكربوهيدرات';

  @override
  String get onboardingHealthSubmitBuilding => 'جارٍ الإنشاء...';

  @override
  String get onboardingHealthSubmitButton => 'إكمال الإعداد';

  @override
  String get onboardingWizardBack => 'رجوع';

  @override
  String get onboardingFinanceAppBarTitle => 'إعداد التمويل';

  @override
  String get onboardingFinanceSkip => 'تخطٍّ';

  @override
  String get onboardingFinanceStep1Title => 'نوع الدخل';

  @override
  String get onboardingFinanceStep1Subtitle => 'كيف تحصل على دخلك الأساسي؟';

  @override
  String get onboardingFinanceIncomeSalary => 'راتب';

  @override
  String get onboardingFinanceIncomeSelfEmployed => 'عمل حر';

  @override
  String get onboardingFinanceIncomeMixed => 'مختلط';

  @override
  String get onboardingFinancePayFreqLabel => 'تكرار الدفع';

  @override
  String get onboardingFinancePayWeekly => 'أسبوعي';

  @override
  String get onboardingFinancePayBiweekly => 'كل أسبوعين';

  @override
  String get onboardingFinancePayMonthly => 'شهري';

  @override
  String get onboardingFinanceStep2Title => 'الأرقام الشهرية';

  @override
  String get onboardingFinanceStep2Subtitle => 'أدخل مبالغك الشهرية التقريبية.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'الدخل الشهري';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'المصروفات الثابتة الشهرية';

  @override
  String get onboardingFinanceDailyNetBudget => 'الميزانية الصافية اليومية';

  @override
  String get onboardingFinanceStep3Title => 'الالتزامات';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'هل لديك ديون نشطة أو التزامات مستمرة؟';

  @override
  String get onboardingFinanceDebtNo => 'لا ديون';

  @override
  String get onboardingFinanceDebtYes => 'يوجد ديون';

  @override
  String get onboardingFinanceObligationLabel => 'مستوى الالتزام';

  @override
  String get onboardingFinanceLevelLow => 'منخفض';

  @override
  String get onboardingFinanceLevelMedium => 'متوسط';

  @override
  String get onboardingFinanceLevelHigh => 'مرتفع';

  @override
  String get onboardingFinanceStep4Title => 'ملف المخاطر';

  @override
  String get onboardingFinanceStep4Subtitle =>
      'ما مدى ارتياحك لمخاطر الاستثمار؟';

  @override
  String get onboardingFinanceRiskConservative => 'محافظ';

  @override
  String get onboardingFinanceRiskBalanced => 'متوازن';

  @override
  String get onboardingFinanceRiskAggressive => 'عدواني';

  @override
  String get onboardingFinanceHorizonLabel => 'أفق الاستثمار';

  @override
  String get onboardingFinanceHorizonShort => 'قصير (أقل من سنتين)';

  @override
  String get onboardingFinanceHorizonMedium => 'متوسط (2–5 سنوات)';

  @override
  String get onboardingFinanceHorizonLong => 'طويل (5+ سنوات)';

  @override
  String get onboardingFinanceStep5Title => 'المحفظة';

  @override
  String get onboardingFinanceStep5Subtitle =>
      'أضف أصولك الحالية إن أردت. يمكنك تخطّي هذه الخطوة.';

  @override
  String get onboardingFinanceAddAsset => 'إضافة أصل';

  @override
  String get onboardingFinanceStep6Title => 'أهداف الادخار';

  @override
  String get onboardingFinanceStep6Subtitle => 'حدّد أهدافك المالية.';

  @override
  String get onboardingFinanceSavingsRate => 'معدّل الادخار';

  @override
  String get onboardingFinanceEmergencyFund => 'صندوق الطوارئ';

  @override
  String get onboardingFinanceMonthlySavings => 'الادخار الشهري';

  @override
  String get onboardingFinanceEmergencyFundTarget => 'هدف صندوق الطوارئ';

  @override
  String get onboardingFinanceStep7Title => 'المراجعة والإنشاء';

  @override
  String get onboardingFinanceStep7Subtitle => 'بيئتك المالية جاهزة.';

  @override
  String get onboardingFinanceSubmitButton => 'إنهاء الإعداد';

  @override
  String get onboardingFinanceSummaryIncomeType => 'نوع الدخل';

  @override
  String get onboardingFinanceSummaryPayFreq => 'تكرار الدفع';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'المصروفات الثابتة';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'ملف المخاطر';

  @override
  String get onboardingFinanceSummaryHorizon => 'الأفق';

  @override
  String get onboardingFinanceSummaryAssets => 'الأصول';

  @override
  String get onboardingFinanceSummaryTargetSavings => 'الادخار المستهدف';

  @override
  String get onboardingFinanceAddAssetDialogTitle => 'إضافة أصل';

  @override
  String get onboardingFinanceAssetFieldType => 'النوع';

  @override
  String get onboardingFinanceAssetFieldName => 'الاسم (اختياري)';

  @override
  String get onboardingFinanceDialogCancel => 'إلغاء';

  @override
  String get onboardingFinanceDialogAdd => 'إضافة';

  @override
  String get routinesTopBarTitle => 'روتيناتي';

  @override
  String get routinesNewFab => 'روتين جديد';

  @override
  String get routinesModuleAll => 'الكل';

  @override
  String get routinesModuleHealth => 'الصحة';

  @override
  String get routinesModuleLife => 'الحياة';

  @override
  String get routinesModuleEducation => 'التعليم';

  @override
  String get routinesModuleFinance => 'المالية';

  @override
  String get routinesActiveHeading => 'الروتينات النشطة';

  @override
  String get routinesSearchHint => 'ابحث عن روتين…';

  @override
  String get routinesNoFilterMatch => 'لا توجد روتينات تطابق عوامل التصفية';

  @override
  String get routinesEmptyTitle => 'ليس لديك أي روتينات بعد';

  @override
  String get routinesEmptySubtitle =>
      'اختر واحدًا من مكتبة القوالب أو أنشئ روتينك الخاص من البداية.';

  @override
  String get routinesBrowseTemplates => 'تصفح القوالب';

  @override
  String get routinesDeleteDialogTitle => 'حذف الروتين؟';

  @override
  String get routinesCancel => 'إلغاء';

  @override
  String get routinesDelete => 'حذف';

  @override
  String get routinesGentleStreakTooltip =>
      'سلسلة متساهلة: يُسمح بتفويت مرة واحدة';

  @override
  String get routinesCompleteTodayTooltip => 'أكمل اليوم';

  @override
  String get routinesDetailTopBarTitle => 'روتين';

  @override
  String get routinesPillCritical => 'حرجة';

  @override
  String get routinesPillGentleStreak => 'سلسلة متساهلة';

  @override
  String get routinesPillStrictStreak => 'سلسلة صارمة';

  @override
  String get routinesHeatmapSectionLabel => 'آخر 12 أسبوعًا';

  @override
  String get routinesConsistencySectionLabel => 'الاتساق · متوسط 7 أيام';

  @override
  String get routinesEditButton => 'تعديل';

  @override
  String get routinesCompleteTodayButton => 'أكمل اليوم';

  @override
  String get routinesDeleteRoutineButton => 'حذف الروتين';

  @override
  String get routinesTemplateSourceLabel => 'مصدر القالب';

  @override
  String get routinesIdentityLabel => 'الهوية · لماذا';

  @override
  String get routinesNotesLabel => 'ملاحظات';

  @override
  String get routinesConsistencyChartEmpty =>
      'سيظهر منحنى اتساقك هنا بمجرد إكمالك بضعة أيام.';

  @override
  String get routinesBuilderEditTopBar => 'تعديل';

  @override
  String get routinesBuilderNewTopBar => 'روتين جديد';

  @override
  String get routinesBuilderEditHeading => 'تعديل الروتين';

  @override
  String get routinesBuilderNewHeading => 'روتين من البداية';

  @override
  String get routinesBuilderEditSubtitle =>
      'حدّث حقول هذا الروتين. يتم الحفاظ على الإكمالات السابقة.';

  @override
  String get routinesBuilderNewSubtitle =>
      'أضف روتينك الخاص بدلاً من قالب. كل شيء في شاشة واحدة.';

  @override
  String get routinesBuilderNameLabel => 'الاسم';

  @override
  String get routinesBuilderNameHint => 'مثال: تأمل صباحي لمدة 10 دقائق';

  @override
  String get routinesBuilderIdentityLabel => 'الهوية · لماذا (اختياري)';

  @override
  String get routinesBuilderIdentityHelp =>
      'من تجعلك هذه العادة؟ العادات القائمة على الهوية تدوم أطول.';

  @override
  String get routinesBuilderIdentityHint =>
      'مثال: أريد أن أكون شخصًا صحيًا ومنضبطًا';

  @override
  String get routinesBuilderTrackTypeLabel => 'كيف تتابعه؟';

  @override
  String get routinesKindCheckbox => 'علامة';

  @override
  String get routinesKindQuantity => 'عدد';

  @override
  String get routinesKindDuration => 'المدة (دقيقة)';

  @override
  String get routinesKindTargetByDate => 'بموعد';

  @override
  String get routinesKindAvoid => 'الإقلاع';

  @override
  String get routinesHealthSourceSteps => 'الخطوات';

  @override
  String get routinesHealthSourceSleep => 'النوم';

  @override
  String get routinesHealthSourceWorkout => 'تمرين';

  @override
  String get routinesModuleLifeChip => 'الحياة';

  @override
  String get routinesWeekdayMon => 'إثن';

  @override
  String get routinesWeekdayTue => 'ثلا';

  @override
  String get routinesWeekdayWed => 'أرب';

  @override
  String get routinesWeekdayThu => 'خمي';

  @override
  String get routinesWeekdayFri => 'جمع';

  @override
  String get routinesWeekdaySat => 'سبت';

  @override
  String get routinesWeekdaySun => 'أحد';

  @override
  String get routinesBuilderNotFoundSnack => 'لم يتم العثور على الروتين';

  @override
  String get routinesBuilderNameRequiredSnack => 'يجب أن يكون للروتين اسم';

  @override
  String get routinesBuilderPickDaySnack => 'اختر يومًا واحدًا على الأقل';

  @override
  String get routinesAvoidExplainer =>
      'روتين الإقلاع: تتجنب شيئًا لا تريد فعله (الكحول، الشاشة، التدخين…). علّم كل يوم نظيف — سلسلتك تحسب \"الأيام النظيفة\".';

  @override
  String get routinesTargetHint3 => 'الهدف (مثال: 3)';

  @override
  String get routinesUnitHintGlass => 'الوحدة (مثال: كوب)';

  @override
  String get routinesDurationHint20 => 'المدة بالدقائق (مثال: 20)';

  @override
  String get routinesTargetHint5 => 'الهدف (مثال: 5)';

  @override
  String get routinesUnitHintKg => 'الوحدة (مثال: كجم)';

  @override
  String get routinesPickEndDate => 'اختر تاريخ الانتهاء';

  @override
  String get routinesHealthAutoLabel => 'إكمال تلقائي من الصحة (اختياري)';

  @override
  String get routinesHealthStepsExplainer =>
      'يضع Apple Health / Health Connect علامة على هذا الروتين تلقائيًا عندما تتجاوز خطواتك اليومية 7000. يُطلب الإذن على الجهاز.';

  @override
  String get routinesHealthSleepExplainer =>
      'يكتمل هذا الروتين تلقائيًا عندما يتجاوز نومك الليلي 6 ساعات (360 دقيقة). يُطلب الإذن على الجهاز.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'يكتمل هذا الروتين تلقائيًا عند تسجيل تمرين في ذلك اليوم. يُطلب الإذن على الجهاز.';

  @override
  String get routinesAreaLabel => 'أي مجال؟';

  @override
  String get routinesFrequencyLabel => 'التكرار';

  @override
  String get routinesFreqDailySegment => 'كل يوم';

  @override
  String get routinesFreqSpecificDaysSegment => 'أيام محددة';

  @override
  String get routinesDescriptionLabel => 'الوصف (اختياري)';

  @override
  String get routinesDescriptionHint => 'مثال: كل يوم فور الاستيقاظ';

  @override
  String get routinesReminderLabel => 'تذكير';

  @override
  String get routinesReminderNone => 'لا تذكير (أضف واحدًا)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      'نظام الإشعارات سيأتي في تحديث لاحق؛ في الوقت الحالي يُحفظ فقط.';

  @override
  String get routinesCriticalLabel => 'روتين حرج';

  @override
  String get routinesCriticalSub =>
      'تخطّي هذا الروتين يمنح اليوم تقييم \"غير مكتمل\"';

  @override
  String get routinesGentleStreakLabel => 'سلسلة متساهلة';

  @override
  String get routinesGentleStreakSub =>
      'مفعّل: يُسمح بتفويت مرة واحدة. معطّل: صارم — تفويت واحد يعيد ضبط السلسلة.';

  @override
  String get routinesSaveChangesButton => 'حفظ التغييرات';

  @override
  String get routinesSaveRoutineButton => 'حفظ الروتين';

  @override
  String get routinesNotifTrackerComingSoon =>
      'سيأتي ربط الإشعارات والمتعقّب في تحديث لاحق.';

  @override
  String get routinesInsightsTopBar => 'رؤى';

  @override
  String get routinesInsightsEmpty =>
      'لا توجد روتينات بعد. ستظهر رؤاك هنا بمجرد إضافتك وإكمالك بعض الروتينات.';

  @override
  String get routinesInsightsHeading => 'رؤى الروتين';

  @override
  String get routinesStatActive => 'روتينات نشطة';

  @override
  String get routinesStatTotalCompletions => 'إجمالي الإكمالات';

  @override
  String get routinesStatLast30 => 'آخر 30 يومًا';

  @override
  String get routinesStatConsistency => 'الاتساق';

  @override
  String get routinesInsightMostConsistent => 'الأكثر اتساقًا';

  @override
  String get routinesInsightStrongestWeekday => 'أقوى يوم لديك';

  @override
  String get routinesModuleBreakdownLabel => 'توزيع الوحدات';

  @override
  String get routinesHealthSectionLabel => 'الصحة';

  @override
  String get routinesHealthSyncDescription =>
      'يقرأ بيانات الخطوات والنوم والتمارين من Apple Health / Health Connect ويكمل الروتينات المطابقة تلقائيًا. يُطلب الإذن على الجهاز.';

  @override
  String get routinesHealthSyncFailed =>
      'تعذّرت قراءة بيانات الصحة — الإذن مطلوب على الجهاز.';

  @override
  String get routinesHealthSyncNoMatch =>
      'لم يتم العثور على بيانات صحية مطابقة لإكمالها.';

  @override
  String get routinesHealthSyncBusy => 'جارٍ المزامنة…';

  @override
  String get routinesHealthSyncButton => 'المزامنة مع بيانات الصحة';

  @override
  String get routinesValueCheckInEnterValue => 'أدخل قيمة اليوم';

  @override
  String get routinesValueCheckInValueHint => 'القيمة';

  @override
  String get routinesValueCheckInNoteHint => 'ملاحظة (اختياري)';

  @override
  String get routinesValueCheckInInvalidNumber => 'أدخل رقمًا صالحًا';

  @override
  String get routinesValueCheckInCancel => 'إلغاء';

  @override
  String get routinesSaveButton => 'حفظ';

  @override
  String get routinesTodaySectionLabel => 'روتيناتي';

  @override
  String get routinesTodaySeeAll => 'عرض الكل';

  @override
  String get routinesTodayEmptyTitle => 'ليس لديك أي روتينات بعد';

  @override
  String get routinesTodayEmptySubtitle =>
      'اختر واحدًا من مكتبة القوالب أو أنشئ روتينك الخاص';

  @override
  String get routinesTodayGentleStreakTooltip => 'سلسلة متساهلة';

  @override
  String get routinesTodayCompleteTooltip => 'إكمال';

  @override
  String get routinesMonthJan => 'ينا';

  @override
  String get routinesMonthFeb => 'فبر';

  @override
  String get routinesMonthMar => 'مار';

  @override
  String get routinesMonthApr => 'أبر';

  @override
  String get routinesMonthMay => 'ماي';

  @override
  String get routinesMonthJun => 'يون';

  @override
  String get routinesMonthJul => 'يول';

  @override
  String get routinesMonthAug => 'أغس';

  @override
  String get routinesMonthSep => 'سبت';

  @override
  String get routinesMonthOct => 'أكت';

  @override
  String get routinesMonthNov => 'نوف';

  @override
  String get routinesMonthDec => 'ديس';

  @override
  String get settingsTopBarTitle => 'الإعدادات';

  @override
  String get settingsHeroTitle => 'أنا.';

  @override
  String get settingsSectionProfile => 'الملف الشخصي';

  @override
  String get settingsRowIdentityTitle => 'هويتك';

  @override
  String get settingsRowIdentitySub => 'القياسات الحيوية، الأهداف، نافذة النوم';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'شخصية المرشد';

  @override
  String get settingsRowMentorPersonaSub =>
      'اختر نبرة التدريب بالذكاء الاصطناعي';

  @override
  String get settingsRowAiMemoryTitle => 'ذاكرة الذكاء الاصطناعي';

  @override
  String get settingsRowAiMemorySub => 'حقائق يتذكرها الذكاء الاصطناعي عنك';

  @override
  String get settingsRowRoutinesTitle => 'روتيناتي';

  @override
  String get settingsRowRoutinesSub => 'عرض الروتينات النشطة وإكمالها وتعديلها';

  @override
  String get settingsRowInsightsTitle => 'رؤى';

  @override
  String get settingsRowInsightsSub =>
      'الاتساق، أكثر روتين استقراراً، توزيع الوحدات';

  @override
  String get settingsRowBrainSetupTitle => 'إعداد الدماغ';

  @override
  String get settingsRowBrainSetupSub =>
      'زوّد الدماغ بملفك الصحي + ذاتك الحالية/المثالية + الأهداف';

  @override
  String get settingsRowBrainInsightsTitle => 'رؤى الدماغ';

  @override
  String get settingsRowBrainInsightsSub =>
      'أنماط عبر المجالات + اطرح أسئلة شخصية على الدماغ';

  @override
  String get settingsRowZReportTitle => 'تقرير Z (يومي)';

  @override
  String get settingsRowZReportSub =>
      'سجّل يومك في الدماغ كل مساء صوتياً أو كتابياً';

  @override
  String get settingsRowBrainSettingsTitle => 'إعدادات الدماغ';

  @override
  String get settingsRowBrainSettingsSub =>
      'حالة النموذج + التنزيل + الخصوصية + إعادة تعيين الدماغ';

  @override
  String get settingsRowProgramsTitle => 'البرامج';

  @override
  String get settingsRowProgramsSub =>
      'برامج متعددة الأيام — إعادة ضبط صباحية لـ 21 يوماً، إلخ.';

  @override
  String get settingsRowHouseholdTitle => 'الأسرة';

  @override
  String get settingsRowHouseholdSub => 'مشاركة البيانات مع العائلة / الشريك';

  @override
  String get settingsSectionFinance => 'المالية';

  @override
  String get settingsRowCategoryRulesTitle => 'قواعد التصنيف التلقائي';

  @override
  String get settingsRowCategoryRulesSub => 'التاجر → تعيين الفئة';

  @override
  String get settingsRowSubscriptionsTitle => 'الاشتراكات';

  @override
  String get settingsRowSubscriptionsSub =>
      'تتبع الاشتراكات النشطة وغير المستخدمة';

  @override
  String get settingsSectionAccount => 'الحساب';

  @override
  String get settingsRowSignInTitle => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get settingsRowSignInSub => 'للمزامنة السحابية';

  @override
  String get settingsRowSignOutTitle => 'تسجيل الخروج';

  @override
  String get settingsRowSignOutSub => 'تتوقف المزامنة السحابية على هذا الجهاز';

  @override
  String get settingsSignOutDialogTitle => 'تسجيل الخروج؟';

  @override
  String get settingsSignOutDialogBody =>
      'تبقى بياناتك المحلية على هذا الجهاز. تتوقف المزامنة السحابية مؤقتًا حتى تسجّل الدخول مرة أخرى.';

  @override
  String get settingsSignedOutSnack => 'تم تسجيل الخروج.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'فشل تسجيل الخروج: $error';
  }

  @override
  String get settingsRowPlansTitle => 'الخطط / الترقية';

  @override
  String get settingsRowPlansSub =>
      'مجاني / متوسط / كامل — تجربة مجانية لمدة شهر';

  @override
  String get settingsSectionData => 'البيانات';

  @override
  String get settingsRowCategoriesTitle => 'الفئات';

  @override
  String get settingsRowCategoriesSub => 'فئات التتبع النشطة والمؤرشفة';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => 'مكتبة القوالب';

  @override
  String get settingsRowTemplateLibrarySub =>
      'أكثر من 60 خطة جاهزة · التمرين، التغذية، المالية، العادات';

  @override
  String get settingsRowSyncNowTitle => 'المزامنة الآن';

  @override
  String get settingsRowSyncNowSub => 'مزامنة يدوية مع السحابة';

  @override
  String get settingsSyncStartedSnack => 'بدأت المزامنة.';

  @override
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsRowExportTitle => 'تصدير';

  @override
  String get settingsRowExportSub => 'تنزيل JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'تقرير الطبيب (PDF)';

  @override
  String get settingsRowDoctorReportSub => 'شارك ملخصًا واضحًا لبياناتك الصحية';

  @override
  String get doctorReportPeriodTitle => 'فترة التقرير';

  @override
  String get doctorReportPeriod7 => 'آخر 7 أيام';

  @override
  String get doctorReportPeriod30 => 'آخر 30 يومًا';

  @override
  String get doctorReportPeriod90 => 'آخر 90 يومًا';

  @override
  String get doctorReportNote =>
      'يُنشأ ملف PDF بالإنجليزية لتسهيل مشاركته مع الأطباء. لا يغادر أي شيء جهازك ما لم تشاركه بنفسك.';

  @override
  String get doctorReportGenerate => 'إنشاء ومشاركة';

  @override
  String doctorReportFailed(Object error) {
    return 'تعذّر إنشاء التقرير: $error';
  }

  @override
  String get settingsRowBackupTitle => 'نسخة احتياطية';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'الأرشيف';

  @override
  String get settingsRowArchiveSub => 'جميع التقارير الشهرية';

  @override
  String get settingsSectionDiagnostics => 'التشخيص';

  @override
  String get settingsRowDiagnosticsTitle => 'التشخيص';

  @override
  String get settingsRowDiagnosticsSub => 'سجلات حالة التطبيق، تقارير الأعطال';

  @override
  String get settingsRowHealthLogsTitle => 'سجلات الحالة';

  @override
  String get settingsRowHealthLogsSub => 'سجل مفصّل لحالة التطبيق';

  @override
  String get settingsRowPrivacyTitle => 'الخصوصية';

  @override
  String get settingsRowPrivacySub =>
      'اللائحة العامة لحماية البيانات وإلغاء الاشتراك في Sentry';

  @override
  String get settingsRowPrivacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get settingsRowPrivacyPolicySub =>
      'استخدام البيانات، اللائحة العامة لحماية البيانات، KVKK';

  @override
  String get settingsRowTermsTitle => 'شروط الاستخدام';

  @override
  String get settingsRowTermsSub => 'شروط الخدمة، قواعد الاشتراك';

  @override
  String get settingsSectionAccountActions => 'إجراءات الحساب';

  @override
  String get settingsRowDeleteAccountTitle => 'حذف حسابي نهائياً';

  @override
  String get settingsRowDeleteAccountSub =>
      'سيتم حذف جميع بياناتك. لا يمكن التراجع عن ذلك.';

  @override
  String get settingsAppFooter =>
      'LifeOS v1.5.0 · نظام تشغيل للحياة الشخصية يعمل دون اتصال أولاً.';

  @override
  String get settingsDeleteDialogTitle => 'حذف الحساب';

  @override
  String get settingsDeleteConfirmWord => 'حذف';

  @override
  String get settingsDeleteDialogIntro => 'إذا حذفت حسابك، سيحدث ما يلي:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• سيتم حذف جميع بياناتك (العادات، الأهداف، السجلات).';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• إذا كان لديك اشتراك نشط، يجب إلغاؤه أيضاً بشكل منفصل من App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get settingsDeleteConfirmPrompt => 'للتأكيد، اكتب \"حذف\" بالأسفل:';

  @override
  String get settingsCancelButton => 'إلغاء';

  @override
  String get settingsDeleteAccountButton => 'حذف حسابي';

  @override
  String get settingsAccountDeletedSnack =>
      'تم حذف حسابك. جارٍ تسجيل الخروج...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'تعذّر حذف الحساب: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => 'إنشاء أسرة';

  @override
  String get settingsHouseholdCreateDialogHint => 'المنزل';

  @override
  String get settingsHouseholdJoinDialogTitle => 'الانضمام بالرمز';

  @override
  String get settingsHouseholdJoinedSnack => 'لقد انضممت إلى الأسرة.';

  @override
  String get settingsHouseholdOfflineSnack =>
      'لمشاركة الأسرة، أنشئ حساباً أولاً — الإعدادات ← الحساب.';

  @override
  String get settingsDialogDismissButton => 'تجاهل';

  @override
  String get settingsDialogConfirmButton => 'موافق';

  @override
  String get settingsHouseholdEmptyHero => 'الأسرة.';

  @override
  String get settingsHouseholdEmptyLabel => 'لا توجد أسرة بعد';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"أنشئ أسرة — يمكن لشريكك أو طفلك أو ضيفك مشاركة المجالات التي تختارها معك.\"';

  @override
  String get settingsHouseholdCreateButton => 'إنشاء أسرة';

  @override
  String get settingsHouseholdJoinButton => 'الانضمام بالرمز';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return 'الأسرة: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count عضو · 5 مشاركات';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      'المشاركة فورية؛ أي تسجيل يقوم به أحد الأعضاء يظهر للجميع على الفور. يمكن للمالك دائماً الوصول إلى جميع البيانات.';

  @override
  String get settingsHouseholdSelf => 'أنت';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"المالك\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'عضو\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => 'المالك';

  @override
  String get settingsHouseholdRolePartner => 'شريك';

  @override
  String get settingsHouseholdRoleGuest => 'ضيف';

  @override
  String get settingsHouseholdShareLevelFull => 'وصول كامل';

  @override
  String get settingsHouseholdShareLevelReadOnly => 'للقراءة فقط';

  @override
  String get settingsHouseholdShareNotShared => 'غير مشترك';

  @override
  String get settingsDomainFinance => 'المالية';

  @override
  String get settingsDomainLife => 'الحياة';

  @override
  String get settingsDomainHealth => 'الصحة';

  @override
  String get settingsDomainVehicle => 'المركبة';

  @override
  String get settingsDomainCalendar => 'التقويم';

  @override
  String get settingsDomainEducation => 'التعليم';

  @override
  String get settingsHouseholdGenerateInviteLoading => 'جارٍ إنشاء رمز الدعوة…';

  @override
  String get settingsHouseholdGenerateInvite => 'إنشاء رمز دعوة';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"الرمز صالح لمدة 72 ساعة. لا يرى العضو الجديد سوى الأذونات التي تمنحها.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"شارك هذا الرمز — صالح حتى ينضم شخص واحد.\"';

  @override
  String get settingsHouseholdCodeValid72h => 'صالح لمدة 72 ساعة';

  @override
  String get settingsHouseholdCopyButton => 'نسخ';

  @override
  String get settingsHouseholdShareButton => 'مشاركة';

  @override
  String get settingsMemoryHero => 'ما يتذكره الذكاء الاصطناعي.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count حقيقة محفوظة';
  }

  @override
  String get settingsMemoryComposerHint => 'أضف حقيقة جديدة...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'الكل · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'الصحة · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'المالية · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return 'التعليم · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'الحياة · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return 'المركبة · $count';
  }

  @override
  String get settingsMemoryFooter =>
      'يقرأ الذكاء الاصطناعي هذه الحقائق قبل كل رد ويخصصه لك.';

  @override
  String get settingsMentorSaveButton => 'حفظ';

  @override
  String get settingsMentorSectionLabel => 'شخصية المرشد';

  @override
  String get settingsMentorIntroQuote =>
      '\"اختر نبرة. سيقدّم الذكاء الاصطناعي جميع إجاباته بهذا الصوت.\"';

  @override
  String get settingsMentorPersonaCalmName => 'مدرب هادئ';

  @override
  String get settingsMentorPersonaToughName => 'مدرب صارم';

  @override
  String get settingsMentorPersonaStoicName => 'الحكيم الرواقي';

  @override
  String get settingsMentorFooter =>
      'تحدد الشخصية صياغة الذكاء الاصطناعي اليومية وأسئلة التأمل وملخصات تقرير Z. يمكنك تغييرها في أي وقت أثناء المحادثة.';

  @override
  String get settingsProfileAppBarTitle => 'الملف الشخصي';

  @override
  String get settingsProfileSectionPersonal => 'المعلومات الشخصية';

  @override
  String get settingsProfileFieldFullName => 'الاسم الكامل';

  @override
  String get settingsProfileFieldEmail => 'البريد الإلكتروني';

  @override
  String get settingsProfileFieldBirthDate => 'تاريخ الميلاد';

  @override
  String get settingsProfileFieldGender => 'الجنس';

  @override
  String get settingsProfileFieldHeight => 'الطول (سم)';

  @override
  String get settingsProfileFieldWeight => 'الوزن (كجم)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => 'فصيلة الدم';

  @override
  String get settingsProfileFieldChronicDiseases => 'الأمراض المزمنة';

  @override
  String get settingsProfileFieldAllergies => 'الحساسية';

  @override
  String get settingsProfileAllergiesHint => 'افصل بفواصل';

  @override
  String get settingsProfileSectionGoals => 'الأهداف';

  @override
  String get settingsProfileGoalDailyCalories => 'السعرات اليومية';

  @override
  String get settingsProfileGoalDailyWater => 'الماء اليومي';

  @override
  String get settingsProfileGoalSleep => 'هدف النوم';

  @override
  String get settingsProfileGoalWeeklyExercise => 'التمارين الأسبوعية';

  @override
  String get settingsProfileGoalMonthlySavings => 'الادخار الشهري';

  @override
  String get settingsProfileGoalYearlyReading => 'القراءة السنوية';

  @override
  String get settingsProfileUnitHours => 'ساعة';

  @override
  String get settingsProfileUnitDays => 'يوم';

  @override
  String get settingsProfileUnitBooks => 'كتاب';

  @override
  String get settingsProfileSectionPreferences => 'التفضيلات';

  @override
  String get settingsProfileFieldLanguage => 'اللغة';

  @override
  String get settingsProfileFieldTheme => 'السمة';

  @override
  String get settingsProfileUpdateButton => 'تحديث الملف الشخصي';

  @override
  String get settingsProfileUpdatedSnack => 'تم تحديث الملف الشخصي';

  @override
  String get todayDomainFinance => 'المالية';

  @override
  String get todayDomainEducation => 'التعليم';

  @override
  String get todayDomainLife => 'الحياة';

  @override
  String get todayDomainVehicle => 'المركبة';

  @override
  String get todayGreetingMorning => 'صباح الخير';

  @override
  String get todayGreetingAfternoon => 'طاب نهارك';

  @override
  String get todayGreetingEvening => 'مساء الخير';

  @override
  String get todayGreetingNight => 'تصبح على خير';

  @override
  String todayStreakDays(Object days) {
    return '$days يوم';
  }

  @override
  String get todaySectionQuickAdd => 'إضافة سريعة';

  @override
  String get todayQuickChipWeight => '+ الوزن';

  @override
  String get todayQuickChipMeal => '+ وجبة';

  @override
  String get todayQuickChipTransaction => '+ معاملة';

  @override
  String get todayQuickChipPomodoro => '+ بومودورو';

  @override
  String get todayQuickChipMood => '+ المزاج';

  @override
  String get todayQuickChipKm => '+ كم';

  @override
  String get todaySectionJournal => 'اليوميات';

  @override
  String get todayJournalHint => 'بماذا تفكر اليوم؟';

  @override
  String get todayJournalSave => 'حفظ →';

  @override
  String get todayJournalDefaultTitle => 'يوميات';

  @override
  String get todayMonthJanuary => 'يناير';

  @override
  String get todayMonthFebruary => 'فبراير';

  @override
  String get todayMonthMarch => 'مارس';

  @override
  String get todayMonthApril => 'أبريل';

  @override
  String get todayMonthMay => 'مايو';

  @override
  String get todayMonthJune => 'يونيو';

  @override
  String get todayMonthJuly => 'يوليو';

  @override
  String get todayMonthAugust => 'أغسطس';

  @override
  String get todayMonthSeptember => 'سبتمبر';

  @override
  String get todayMonthOctober => 'أكتوبر';

  @override
  String get todayMonthNovember => 'نوفمبر';

  @override
  String get todayMonthDecember => 'ديسمبر';

  @override
  String get todayWeekdayMonday => 'الإثنين';

  @override
  String get todayWeekdayTuesday => 'الثلاثاء';

  @override
  String get todayWeekdayWednesday => 'الأربعاء';

  @override
  String get todayWeekdayThursday => 'الخميس';

  @override
  String get todayWeekdayFriday => 'الجمعة';

  @override
  String get todayWeekdaySaturday => 'السبت';

  @override
  String get todayWeekdaySunday => 'الأحد';

  @override
  String get todayWeekdayShortMon => 'إثن';

  @override
  String get todayWeekdayShortTue => 'ثلا';

  @override
  String get todayWeekdayShortWed => 'أرب';

  @override
  String get todayWeekdayShortThu => 'خمي';

  @override
  String get todayWeekdayShortFri => 'جمع';

  @override
  String get todayWeekdayShortSat => 'سبت';

  @override
  String get todayWeekdayShortSun => 'أحد';

  @override
  String get todayTabToday => 'اليوم';

  @override
  String get todayTabAreas => 'المجالات';

  @override
  String get todayTabInsights => 'رؤى';

  @override
  String get todayTabMe => 'أنا';

  @override
  String get todayHowComputedHeader => 'كيف يُحتسب';

  @override
  String get todaySleepTitle => 'النوم';

  @override
  String get todaySleepManualEntryHeader => 'إدخال النوم يدويًا';

  @override
  String get todaySleepBedtime => 'وقت النوم';

  @override
  String get todaySleepWaketime => 'وقت الاستيقاظ';

  @override
  String get todaySleepSol => 'بدء النوم (SOL)';

  @override
  String get todaySleepWaso => 'الاستيقاظ الليلي (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count د';
  }

  @override
  String get todaySleepSave => 'حفظ بيانات النوم';

  @override
  String get todaySaved => 'تم الحفظ';

  @override
  String get todaySectionLast7Days => 'آخر 7 أيام';

  @override
  String get todayStressTitle => 'التوتر';

  @override
  String get todayStressFactorBreakdownHeader => 'تفصيل العوامل';

  @override
  String get todayStressManualInputsHeader => 'إدخالات يدوية (اختياري)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (مللي ثانية)';

  @override
  String get todayStressInputRestingHr =>
      'معدل ضربات القلب أثناء الراحة (نبضة/د)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

  @override
  String get todayStressSave => 'حفظ درجة التوتر';

  @override
  String get todayStressFactorDefaultSuffix => ' (افتراضي)';

  @override
  String get todayDietTitle => 'التغذية';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'بقي $kcal سعرة';
  }

  @override
  String get todayDietCustomFoodHeader => 'إضافة طعام مخصص';

  @override
  String get todayDietFoodNameHint => 'اسم الطعام';

  @override
  String get todayAddButton => 'إضافة';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => 'الترطيب';

  @override
  String get todaySectionQuickAddShort => 'إضافة سريعة';

  @override
  String get todayHydrationCustomMlHint => 'مل مخصص';

  @override
  String get todayHydrationTodaysLogHeader => 'سجل اليوم';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count سجل';
  }

  @override
  String get todayHydrationEmpty => 'لا توجد سجلات بعد.';

  @override
  String get todayMedsTitle => 'الأدوية والمكملات';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total تم تناولها';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'بقي $count';
  }

  @override
  String get todayMedsGroupMeds => 'الأدوية';

  @override
  String get todayMedsGroupSupplements => 'المكملات';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'الفائتة اليوم ($count)';
  }

  @override
  String get todayMedsTaken => 'تم تناوله';

  @override
  String get todayMedsTapToTake => 'اضغط للتناول';

  @override
  String get todayMoodTitle => 'تتبّع المزاج';

  @override
  String get todayMoodEnergyLevel => 'مستوى الطاقة';

  @override
  String get todayMoodAnxietyLevel => 'مستوى القلق';

  @override
  String get todayMoodEmotionsHeader => 'المشاعر';

  @override
  String get todayMoodStressTriggersHeader => 'مصادر التوتر';

  @override
  String get todayMoodGratitudeHeader => 'بماذا تشعر بالامتنان اليوم؟';

  @override
  String get todayMoodGratitudeHint => 'ملاحظة امتنانك...';

  @override
  String get todayMoodJournalNoteHeader => 'ملاحظة اليوميات';

  @override
  String get todayMoodJournalNoteHint => 'كيف كان يومك...';

  @override
  String get todayMoodSelectorHeader => 'كيف تشعر اليوم؟';

  @override
  String get todayMoodLabelVeryBad => 'سيئ جدًا';

  @override
  String get todayMoodLabelBad => 'سيئ';

  @override
  String get todayMoodLabelNormal => 'عادي';

  @override
  String get todayMoodLabelGood => 'جيد';

  @override
  String get todayMoodLabelVeryGood => 'جيد جدًا';

  @override
  String get todayMoodSavedSnack => 'تم حفظ مزاجك';

  @override
  String get todaySaveButton => 'حفظ';

  @override
  String get todayCardioTitle => 'تمارين القلب';

  @override
  String get todayCardioCustomMinutesHint => 'دقائق مخصصة';

  @override
  String get todaySaveButtonAlt => 'حفظ';

  @override
  String get todayWorkoutTitle => 'التمرين';

  @override
  String get todayWorkoutRestDay => 'يوم راحة — لا يوجد تمرين.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return 'اكتملت $done/$total مجموعة';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'المجموعة $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count تكرار';
  }

  @override
  String get todayStretchTitle => 'الإطالة والمرونة';

  @override
  String get todayLifestyleTitle => 'يوميات نمط الحياة';

  @override
  String get todayLifestyleCaffeine => 'الكافيين';

  @override
  String get todayLifestyleCaffeineSub => 'أكواب اليوم';

  @override
  String get todayLifestyleAlcohol => 'الكحول';

  @override
  String get todayLifestyleAlcoholSub => 'وحدات اليوم';

  @override
  String get todayLifestyleScreenTime => 'وقت الشاشة';

  @override
  String get todayLifestyleOutdoorTime => 'الوقت في الخارج';

  @override
  String get todayLifestyleSocial => 'التفاعل الاجتماعي';

  @override
  String get todayLifestyleSocialSub => 'تواصل ذو معنى';

  @override
  String get todayLifestyleStressLevel => 'مستوى التوتر';

  @override
  String get todayLifestyleStressCalm => 'هادئ';

  @override
  String get todayLifestyleStressMax => 'أقصى';

  @override
  String get todayLifestyleNotes => 'ملاحظات';

  @override
  String get todayLifestyleNotesHint => 'أي شيء ملحوظ اليوم...';

  @override
  String get todayLifestyleSave => 'حفظ اليوميات';

  @override
  String get todayLifestyleSavedSnack => 'تم حفظ يوميات نمط الحياة';

  @override
  String authResetLinkSent(Object email) {
    return 'تم إرسال رابط إعادة التعيين إلى $email';
  }

  @override
  String authResetFailed(Object error) {
    return 'تعذّر إرسال إعادة التعيين: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return 'القيمة ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return 'التعليم · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent٪ · تم تجاوز الحد';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount أهداف نشطة · سلسلة $streak يوم';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'اكتمل اليوم $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return 'بقي $weeks أسبوع';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'الأولوية $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'هل أنت متأكد أنك تريد حذف الهدف \"$title\"؟';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · دورة $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total دورة · نبض القلب 64 ← 58 نبضة/د';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"بوتيرتك الحالية — أي الاستثمار الدوري الفصلي، 38٪ ادخار — ستصبح حرًّا في سن $age.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return 'بعد $years سنة · معدل سحب آمن 4٪';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'تم بدء برنامج $title';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'الحياة · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '\"كتبتها في ديسمبر 2025 وقرأتها 3 مرات خلال الأشهر الأربعة الماضية. $count فقرة ما زالت دون تغيير.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'سجلات اليوم ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count سجل';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count سجل';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'القيمة: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count عنصر';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'فشل الإعداد: $error. حاول مرة أخرى.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'فشل الإعداد: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days يوم';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return 'اكتملت رحلة \"$programName\". لقد أكملت $completed/$total يوم (الاتساق $consistency٪)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · فاتك $missedDays يوم';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'انتهى الأسبوع $week وقد أكملت معظم الأيام ($days/7). أنت تدخل في إيقاع برنامج \"$program\" — لا تنسَ كم كان صعبًا ما تخطّيته هذا الأسبوع من قبل. ربما بدا بعيدًا الأسبوع الماضي؛ والآن أصبح عادة. هذه الوتيرة رائعة.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'في الأسبوع $week خطوت الخطوة في $days/7 أيام. الجسد والعقل يتكيفان — لقد تجاوزت المنتصف وهذه وتيرة مستدامة. ما القاسم المشترك بين الأيام التي لم تتعثر فيها؟ حاول الحفاظ على تلك البيئة الأسبوع المقبل.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 للأسبوع $week. ليس قليلاً — إنه أفضل من الصفر. لا تلُم نفسك على الأيام الفائتة؛ السبب ليس الكسل، بل محفّز مفقود أو صعوبة زائدة. صغّر خطوة واحدة: مثلاً جرّب 3 دقائق بدل 10. ابدأ الأسبوع المقبل.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'انتهى الأسبوع $week. لم يثبت بعد، ولا بأس بذلك. معظم الناس يتعثرون في البداية ثم ينهضون ويحاولون مجددًا. البرنامج لا ينتظرك — يمكنك البدء من اليوم الأول متى شئت. ما الذي كان ناقصًا هذا الأسبوع؟ عالجه وعُد إلى البرنامج.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'كل يوم في $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · $count مرة خلال آخر 30 يومًا';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ تم إكمال $count روتين من بيانات الصحة.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ تم إكمال \"$name\" لهذا اليوم';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total روتين محفوظ';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · من قالب أو من الصفر';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · يتم عرض $shown';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'سيتم حذف \"$name\". لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'تذكير $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ تم تحديث \"$name\"';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ تم إنشاء روتين \"$name\"';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'الانتهاء: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'الهدف: $target · ماذا فعلت اليوم؟';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count تصميم من الخبراء · اختر ← خصّص ← استخدم';
  }

  @override
  String templatesCount(Object count) {
    return '$count قالب';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count خطوة';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · قالب';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count عنصر';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'تخصيص \"$title\" قريبًا';
  }

  @override
  String templatesNoResults(Object query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '\"البريد الإلكتروني وكلمة المرور مطلوبان.\"';

  @override
  String get authErrorPasswordPolicy =>
      '\"كلمة المرور لا تستوفي متطلبات الأمان.\"';

  @override
  String get authConfirmEmailNotice =>
      '\"تحقق من بريدك الإلكتروني — أكّد حسابك.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"البريد الإلكتروني أو كلمة المرور غير متطابقين. هل تريد المحاولة مرة أخرى؟\"';

  @override
  String get authForgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authForgotPasswordBody =>
      'سيتم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني.';

  @override
  String get authEmailHint => 'البريد الإلكتروني';

  @override
  String get authCancel => 'إلغاء';

  @override
  String get authSend => 'إرسال';

  @override
  String get authErrorValidEmailRequired =>
      '\"يلزم إدخال بريد إلكتروني صالح.\"';

  @override
  String get authWelcomeTitle => 'مرحبًا بك في\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '\"بياناتك ملك لك.\"';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authForgotPasswordLink => 'نسيت كلمة المرور';

  @override
  String get authPasswordMinHint => '8 أحرف على الأقل';

  @override
  String get authErrorLabel => 'خطأ';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authLegalPrefix => 'بالمتابعة، فإنك توافق على ';

  @override
  String get authTermsOfUse => 'شروط الاستخدام';

  @override
  String get authLegalAnd => ' و';

  @override
  String get authPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get authLegalSuffix => '.';

  @override
  String get authSignInTab => 'تسجيل الدخول';

  @override
  String get authSignUpTab => 'إنشاء حساب';

  @override
  String get routinesDeleteConfirmTitle => 'حذف الروتين؟';

  @override
  String get routinesDeleteCancel => 'إلغاء';

  @override
  String get routinesDeleteConfirmButton => 'حذف';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ تم إكمال \"$name\" اليوم';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return 'تم حذف \"$name\"';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ تم إكمال \"$name\"';
  }

  @override
  String get routineReminderChannelName => 'تذكيرات الروتين';

  @override
  String get routineReminderChannelDesc => 'تذكيرات يومية لروتيناتك';

  @override
  String get routineReminderBodyCalm =>
      'تذكير لطيف: روتينك بانتظارك — متى كنت مستعدًا.';

  @override
  String get routineReminderBodyTough => 'بلا أعذار. أنجز روتين اليوم — الآن.';

  @override
  String get routineReminderBodyStoic => 'ما بِيدك: هذا الروتين. اعتنِ به.';

  @override
  String get routineReminderActionDone => 'تم';

  @override
  String get logEditTopBarLabel => 'السجل · تحرير';

  @override
  String get logEditTitle => 'تسجيل الوصول اليومي';

  @override
  String get logEditSearchHint => 'بحث عن فئة';

  @override
  String get logEditNoValueYet => 'لا توجد قيمة بعد';

  @override
  String get logEditNoRecordsYet => 'لا توجد سجلات بعد';

  @override
  String get logEditSaveButton => 'حفظ';

  @override
  String get logEditCancelButton => 'إلغاء';

  @override
  String get logEditTextLabel => 'نص';

  @override
  String get lifeMilestoneCancelButton => 'إلغاء';

  @override
  String get lifeMilestoneAddButton => 'إضافة';

  @override
  String get healthBodyLastMeasurementMeta => 'آخر قياس · هذا الصباح 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => 'آخر تحديث · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => 'القيمة';

  @override
  String get healthBloodworkSaveButton => 'حفظ';

  @override
  String get financeBudgetMonthHeader => 'هذا الشهر · أبريل';

  @override
  String get financeSubsRoleTagFinance => 'المالية';

  @override
  String get financeSubsSectionActive => 'نشطة · 5';

  @override
  String get financeSubsSectionUnused => 'غير مستخدمة · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'إعداد الحياة';

  @override
  String get onboardingFlowSkip => 'تخطّي';

  @override
  String get onboardingFlowNext => 'التالي';

  @override
  String get onboardingFlowBuilding => 'جارٍ الإنشاء...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'من تريد أن تكون؟';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'صِف الشخص الذي تسعى أن تصبحه.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'مثال: مُبدع منضبط ومستقل مالياً يعيش وفق شروطه الخاصة.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'وسوم الهوية';

  @override
  String get onboardingFlowLifeDomainTitle => 'أولويات الحياة';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      'قيّم أهمية كل مجال في حياتك (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => 'الصحة';

  @override
  String get onboardingFlowLifeDomainFinance => 'المال';

  @override
  String get onboardingFlowLifeDomainEducation => 'التعليم';

  @override
  String get onboardingFlowLifeDomainRelationships => 'العلاقات';

  @override
  String get onboardingFlowLifeDomainMindset => 'العقلية';

  @override
  String get onboardingFlowLifeDomainFreedom => 'الحرية';

  @override
  String get onboardingFlowLifeVisionTitle => 'الرؤية طويلة المدى';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'أضِف أهدافاً على آفاق زمنية مختلفة.';

  @override
  String get onboardingFlowLifeAddGoal => 'إضافة هدف';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'الأفق';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'العنوان';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'هدف قابل للقياس';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'مثال: صافي ثروة 100 ألف';

  @override
  String get onboardingFlowCancel => 'إلغاء';

  @override
  String get onboardingFlowAdd => 'إضافة';

  @override
  String get onboardingFlowLifeDirectionTitle => 'التوجّه الاستراتيجي';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'ما الذي يوجّه قراراتك هذا العام؟';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => 'التركيز الأساسي هذا العام';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'مثال: بناء استقلال مالي عبر مشروعي الناشئ';

  @override
  String get onboardingFlowLifeChangeLabel => 'ما الذي يجب أن يتغيّر';

  @override
  String get onboardingFlowLifeChangeHint =>
      'مثال: التوقّف عن تأجيل جلسات العمل العميق';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'قاعدة المواءمة';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'متى يجب اعتبار اليوم متوائماً مع أهدافك؟';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'أكمل مهمة حاسمة واحدة على الأقل';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'سجّل 3 ساعات منتجة أو أكثر';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => 'اتّبع روتيني اليومي';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'قاعدة مخصّصة';

  @override
  String get onboardingFlowLifeFinishButton => 'إنهاء إعداد الحياة';

  @override
  String get onboardingFlowEducationAppBarTitle => 'إعداد التعليم';

  @override
  String get onboardingFlowEducationFocusTitle => 'التركيز الحالي';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      'ما هو هدفك التعليمي أو المهني الأساسي الآن؟';

  @override
  String get onboardingFlowEducationFocusUniversity => 'الجامعة';

  @override
  String get onboardingFlowEducationFocusExam => 'الامتحان';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'تغيير المسار المهني';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'بناء المهارات';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'وسوم الاهتمام';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'الهدف الأسبوعي';

  @override
  String get onboardingFlowEducationItemsTitle => 'مواضيع الدراسة';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'أضِف الدورات أو الكتب أو المشاريع التي تعمل عليها حالياً.';

  @override
  String get onboardingFlowEducationAddItem => 'إضافة موضوع';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'مثال: التفاضل والتكامل 101، معسكر بايثون';

  @override
  String get onboardingFlowEducationAvailabilityTitle => 'التوفّر الأسبوعي';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'ما الأيام التي يمكنك الدراسة فيها؟';

  @override
  String get onboardingFlowDayMonday => 'الاثنين';

  @override
  String get onboardingFlowDayTuesday => 'الثلاثاء';

  @override
  String get onboardingFlowDayWednesday => 'الأربعاء';

  @override
  String get onboardingFlowDayThursday => 'الخميس';

  @override
  String get onboardingFlowDayFriday => 'الجمعة';

  @override
  String get onboardingFlowDaySaturday => 'السبت';

  @override
  String get onboardingFlowDaySunday => 'الأحد';

  @override
  String get onboardingFlowEducationScheduleTitle => 'منشئ الجدول';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      'وزّعنا دقائقك الأسبوعية بالتساوي. عدّلها إذا لزم الأمر.';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'لم يُنشأ أي جدول بعد.';

  @override
  String get onboardingFlowEducationReviewTitle => 'مراجعة وإنشاء';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'بيئة التعلّم الخاصة بك جاهزة.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'التركيز';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'المواضيع النشطة';

  @override
  String get onboardingFlowEducationFinishButton => 'إنهاء الإعداد';

  @override
  String get onboardingFlowFinanceAssetValueLabel => 'القيمة الحالية (\$)';

  @override
  String get templatesLibraryTitle => 'مكتبة القوالب';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'القوالب · $domain';
  }

  @override
  String get templatesScratchRoutine => 'روتين من الصفر';

  @override
  String get templatesReadyHeading => 'قوالب جاهزة';

  @override
  String get templatesRecommendCta =>
      'لا تعرف من أين تبدأ؟ دعني أقترح عليك نقطة انطلاق مبنية على العلم.';

  @override
  String get templatesSearchHint => 'ابحث عن قوالب...';

  @override
  String get templatesDomainAll => 'الكل';

  @override
  String get templatesNoMatch => 'لا توجد قوالب مطابقة';

  @override
  String get templatesNotFoundTitle => 'لم يتم العثور على القالب';

  @override
  String get templatesNotFoundHeading => 'هذا القالب غير موجود';

  @override
  String templatesIdLabel(Object id) {
    return 'المعرّف: $id';
  }

  @override
  String get templatesSectionDescription => 'الوصف';

  @override
  String get templatesSectionWhy => 'لماذا هذا؟';

  @override
  String get templatesSectionContents => 'المحتويات';

  @override
  String get templatesSectionEvidence => 'الأساس العلمي';

  @override
  String get templatesUseCta => 'استخدم هذا القالب';

  @override
  String get templatesCustomizeFirst => 'خصّص أولاً';

  @override
  String get templatesStartStepByStep => 'ابدأ خطوة بخطوة';

  @override
  String templatesSaveFailed(Object error) {
    return 'تعذّر حفظ الروتين: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ تمت إضافة \"$title\" إلى قائمة روتينك';
  }

  @override
  String get templatesPlayerTitle => 'خطوة بخطوة';

  @override
  String get templatesNoSteps => 'هذا القالب لا يحتوي على خطوات';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'الخطوة $number';
  }

  @override
  String get templatesBack => 'رجوع';

  @override
  String get templatesFinishAddRoutine => 'أنهِ وأضف إلى الروتين';

  @override
  String get templatesNextStep => 'الخطوة التالية';

  @override
  String templatesAddFailed(Object error) {
    return 'تعذّرت الإضافة: $error';
  }

  @override
  String get templatesUniversalTitle => 'المكتبة';

  @override
  String get templatesUniversalSearchHint =>
      'ابحث عن قوالب أو لوحات أو بروتوكولات…';

  @override
  String get templatesUniversalEmptyCategory => 'لا يوجد محتوى في هذه الفئة';

  @override
  String get categoriesTitle => 'الفئات';

  @override
  String get categoriesArchive => 'الأرشيف';

  @override
  String get categoriesEmptyTitle => 'لا توجد فئات بعد';

  @override
  String get categoriesEmptyMessage => 'أضف فئتك الأولى للبدء.';

  @override
  String get categoriesSearchHint => 'ابحث عن فئات';

  @override
  String get categoriesNoMatchTitle => 'لا تطابق';

  @override
  String get categoriesNoMatchMessage => 'جرّب بحثًا مختلفًا.';

  @override
  String get categoriesInactive => 'غير نشطة';

  @override
  String get categoriesBuiltIn => 'مدمجة';

  @override
  String get categoriesUnarchived => 'تم إلغاء أرشفة الفئة';

  @override
  String get categoriesArchived => 'تمت أرشفة الفئة';

  @override
  String get categoriesActionFailed => 'فشل الإجراء';

  @override
  String get categoriesLoadFailedTitle => 'تعذّر تحميل الفئات';

  @override
  String get categoriesTryAgain => 'يرجى المحاولة مرة أخرى.';

  @override
  String get categoriesNewCategory => 'فئة جديدة';

  @override
  String get categoriesFieldTitle => 'العنوان';

  @override
  String get categoriesFieldType => 'النوع';

  @override
  String get categoriesTypeBoolean => 'منطقي (تم / لم يتم)';

  @override
  String get categoriesTypeNumeric => 'رقمي (كجم، دقيقة، ₺، عدد)';

  @override
  String get categoriesTypeText => 'نص';

  @override
  String get categoriesTypeScale => 'مقياس (1-10، 0-5)';

  @override
  String get categoriesFieldUnit => 'الوحدة';

  @override
  String get categoriesFieldMin => 'الحد الأدنى';

  @override
  String get categoriesFieldMax => 'الحد الأقصى';

  @override
  String get categoriesFieldColor => 'اللون';

  @override
  String get categoriesFieldIcon => 'الأيقونة';

  @override
  String get categoriesCancel => 'إلغاء';

  @override
  String get categoriesCreate => 'إنشاء';

  @override
  String get categoriesNameRequired => 'الاسم مطلوب';

  @override
  String get categoriesNameTaken => 'الاسم مُستخدَم بالفعل';

  @override
  String get categoriesCreated => 'تم إنشاء الفئة';

  @override
  String get categoriesCreateFailed => 'تعذّر إنشاء الفئة';

  @override
  String get categoriesTypeShortBoolean => 'منطقي';

  @override
  String get categoriesTypeShortScale => 'مقياس';

  @override
  String get categoriesTypeShortNumeric => 'رقمي';

  @override
  String get categoriesDetailFallback => 'الفئة';

  @override
  String get categoriesNotFound => 'لم يتم العثور على الفئة';

  @override
  String categoriesDetailHeader(Object title) {
    return 'الفئة · $title';
  }

  @override
  String get categoriesSectionDetails => 'التفاصيل';

  @override
  String get categoriesActive => 'نشطة';

  @override
  String get categoriesSave => 'حفظ';

  @override
  String get categoriesSectionLogs => 'سجلات الإدخال';

  @override
  String get categoriesNoEntries => 'لا توجد إدخالات بعد.';

  @override
  String get categoriesSectionPlans => 'الخطط';

  @override
  String get categoriesAddPlan => 'إضافة خطة';

  @override
  String get categoriesNoPlans => 'لا توجد خطط بعد.';

  @override
  String get categoriesYes => 'نعم';

  @override
  String get categoriesNo => 'لا';

  @override
  String categoriesSourceLabel(Object source) {
    return 'المصدر: $source';
  }

  @override
  String get categoriesFilterAll => 'الكل';

  @override
  String get categoriesCadenceDaily => 'يومي';

  @override
  String get categoriesCadenceWeekly => 'أسبوعي';

  @override
  String get categoriesCadenceMonthly => 'شهري';

  @override
  String get categoriesCadenceYearly => 'سنوي';

  @override
  String get categoriesFilterWithNotes => 'مع ملاحظات';

  @override
  String get categoriesFilterRecent => 'حديثة';

  @override
  String get categoriesFilter7d => '7 أيام';

  @override
  String get categoriesFilter30d => '30 يومًا';

  @override
  String get categoriesFilter90d => '90 يومًا';

  @override
  String get categoriesSummaryCount => 'الإدخالات';

  @override
  String get categoriesSummaryTotal => 'الإجمالي';

  @override
  String get categoriesSummaryAvg => 'المتوسط';

  @override
  String get categoriesNewEntry => 'إدخال جديد';

  @override
  String get categoriesEditEntry => 'تعديل الإدخال';

  @override
  String get categoriesPickDate => 'اختر التاريخ';

  @override
  String get categoriesCompleted => 'مكتمل';

  @override
  String get categoriesFieldNote => 'ملاحظة';

  @override
  String get categoriesFieldSource => 'المصدر';

  @override
  String get categoriesDeleteConfirmTitle => 'حذف الفئة؟';

  @override
  String get categoriesDeleteConfirmBody =>
      'سيتم حذف جميع الإدخالات ضمن هذه الفئة.';

  @override
  String get categoriesDelete => 'حذف';

  @override
  String get categoriesNewPlan => 'خطة جديدة';

  @override
  String get categoriesEditPlan => 'تعديل الخطة';

  @override
  String get categoriesFieldCadence => 'التكرار';

  @override
  String get categoriesFieldDetailOptional => 'التفاصيل (اختياري)';

  @override
  String get categoriesDeletePlanTitle => 'حذف الخطة؟';

  @override
  String get categoriesDeletePlanBody => 'سيتم حذف هذه الخطة نهائيًا.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingBack => 'رجوع';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingInitialize => 'بدء LifeOS';

  @override
  String get onboardingOptionalSuffix => '(اختياري)';

  @override
  String get onboardingStepActorTitle => 'الفاعل';

  @override
  String get onboardingStepActorSubtitle =>
      'بياناتك الحيوية هي الأساس لكل مقياس يحسبه LifeOS.';

  @override
  String get onboardingGenderLabel => 'الجنس';

  @override
  String get onboardingGenderMale => 'ذكر';

  @override
  String get onboardingGenderFemale => 'أنثى';

  @override
  String get onboardingAgeLabel => 'العمر';

  @override
  String get onboardingUnitYears => 'سنة';

  @override
  String get onboardingHeightLabel => 'الطول';

  @override
  String get onboardingUnitCm => 'سم';

  @override
  String get onboardingUnitFt => 'قدم';

  @override
  String get onboardingWeightLabel => 'الوزن';

  @override
  String get onboardingUnitKg => 'كجم';

  @override
  String get onboardingUnitLb => 'رطل';

  @override
  String get onboardingStepEngineTitle => 'المحرك';

  @override
  String get onboardingStepEngineSubtitle =>
      'الحالات الصحية والأدوية والمكملات الحالية — تُستخدم لإبقاء نصائح الذكاء الاصطناعي آمنة ومخصصة.';

  @override
  String get onboardingConditionsLabel => 'الحالات الصحية';

  @override
  String get onboardingConditionsHint => 'مثل: الربو، ارتفاع ضغط الدم';

  @override
  String get onboardingMedicationsLabel => 'الأدوية الحالية';

  @override
  String get onboardingMedicationNamePlaceholder => 'اسم الدواء';

  @override
  String get onboardingMedicationDosePlaceholder => 'الجرعة (مثل 10 ملغ)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'التكرار (مثل مرة/يوم)';

  @override
  String get onboardingSupplementsLabel => 'المكملات';

  @override
  String get onboardingSupplementNamePlaceholder => 'اسم المكمل';

  @override
  String get onboardingSupplementDosePlaceholder =>
      'الجرعة (مثل 1000 وحدة دولية)';

  @override
  String get onboardingSupplementFreqPlaceholder => 'التكرار (مثل يوميًا)';

  @override
  String get onboardingAllergiesLabel => 'الحساسية';

  @override
  String get onboardingAllergiesHint => 'مثل: الفول السوداني، البنسلين';

  @override
  String get onboardingStepMotionTitle => 'الحركة';

  @override
  String get onboardingStepMotionSubtitle =>
      'حدد مستوى نشاطك الأساسي والأيام التي تتدرب فيها بانتظام.';

  @override
  String get onboardingActivityLevelLabel => 'مستوى النشاط';

  @override
  String get onboardingActivitySedentary => 'خامل';

  @override
  String get onboardingActivitySedentaryDesc => 'عمل مكتبي، جالس معظم الوقت.';

  @override
  String get onboardingActivityLight => 'نشاط خفيف';

  @override
  String get onboardingActivityLightDesc => '1–3 جلسات خفيفة أسبوعيًا.';

  @override
  String get onboardingActivityModerate => 'نشاط متوسط';

  @override
  String get onboardingActivityModerateDesc => '3–5 جلسات متوسطة أسبوعيًا.';

  @override
  String get onboardingActivityVery => 'نشاط عالٍ';

  @override
  String get onboardingActivityVeryDesc => 'أكثر من 6 جلسات مكثفة أسبوعيًا.';

  @override
  String get onboardingActivitySuper => 'نشاط فائق';

  @override
  String get onboardingActivitySuperDesc => 'رياضي / عمل بدني.';

  @override
  String get onboardingWorkoutDaysLabel => 'أيام التمرين';

  @override
  String get onboardingDayMon => 'إث';

  @override
  String get onboardingDayTue => 'ثل';

  @override
  String get onboardingDayWed => 'أر';

  @override
  String get onboardingDayThu => 'خم';

  @override
  String get onboardingDayFri => 'جم';

  @override
  String get onboardingDaySat => 'سب';

  @override
  String get onboardingDaySun => 'أح';

  @override
  String get onboardingStepRechargeTitle => 'إعادة الشحن';

  @override
  String get onboardingStepRechargeSubtitle =>
      'النوم الجيد هو أساس كل المقاييس الأخرى.';

  @override
  String get onboardingSleepTargetLabel => 'مدة النوم المستهدفة';

  @override
  String get onboardingUnitHours => 'ساعة';

  @override
  String get onboardingScheduleLabel => 'الجدول';

  @override
  String get onboardingBedtimeLabel => 'وقت النوم';

  @override
  String get onboardingWakeUpLabel => 'الاستيقاظ';

  @override
  String get onboardingStepNorthStarTitle => 'النجم القطبي';

  @override
  String get onboardingStepNorthStarSubtitle => 'اختر اتجاهك، وسنحسب الباقي.';

  @override
  String get onboardingGoalLose => 'إنقاص';

  @override
  String get onboardingGoalLoseDesc =>
      'عجز حراري مستمر مع الحفاظ على الكتلة العضلية.';

  @override
  String get onboardingGoalMaintain => 'محافظة';

  @override
  String get onboardingGoalMaintainDesc =>
      'وزن ثابت مع التركيز على الأداء والتعافي.';

  @override
  String get onboardingGoalGain => 'زيادة';

  @override
  String get onboardingGoalGainDesc => 'فائض حراري يستهدف تضخيم العضلات.';

  @override
  String get onboardingDailyFuelLabel => 'وقودك اليومي';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories سعرة';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'بروتين';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams غ';
  }

  @override
  String get resetPasswordTitle => 'تعيين كلمة مرور جديدة';

  @override
  String get resetPasswordBody => 'أدخل كلمة مرور جديدة لحسابك.';

  @override
  String get resetPasswordSubmit => 'تحديث كلمة المرور';

  @override
  String get resetPasswordSuccess => 'تم تحديث كلمة المرور.';

  @override
  String get resetPasswordFailed => 'تعذر تحديث كلمة المرور. حاول مرة أخرى.';

  @override
  String get onb2HeroTitle => 'ذكاء اصطناعي يرى حياتك كاملة.';

  @override
  String get onb2HeroQuote => 'لا شيء يغادر جهازك إلا إذا فعّلت المزامنة.';

  @override
  String get onb2Proof1T => 'مشفّر';

  @override
  String get onb2Proof1D => 'مقفل على الجهاز بـ SQLCipher. السحابة اختيارية.';

  @override
  String get onb2Proof2T => 'بدون حساب';

  @override
  String get onb2Proof2D => 'لا بريد إلكتروني. استخدام كامل من الثانية الأولى.';

  @override
  String get onb2Proof3T => 'ذكاء اصطناعي على الجهاز';

  @override
  String get onb2Proof3D => 'Gemma يعمل على هاتفك — بلا خادم.';

  @override
  String get onb2Disclaimer =>
      'LifeOS ليس تطبيقًا طبيًا؛ لا يشخّص ولا يعالج. الأنماط المعروضة ارتباطات لا علاقة سببية.';

  @override
  String get onb2DisclaimerAck => 'فهمت';

  @override
  String get onb2Start => 'ابدأ';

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
  String get onb2IntentTitle => 'ما أكثر ما تريد تحسينه الآن؟';

  @override
  String get onb2IntentSub =>
      'اختر واحدًا — يبدأ توأمك من هنا. يمكنك تغييره لاحقًا.';

  @override
  String get onb2IntentSleep => 'نوم أفضل';

  @override
  String get onb2IntentSleepD => 'إيقاع + راحة';

  @override
  String get onb2IntentEnergy => 'طاقة أكبر';

  @override
  String get onb2IntentEnergyD => 'حركة + تغذية';

  @override
  String get onb2IntentMoney => 'التحكم بالمال';

  @override
  String get onb2IntentMoneyD => 'ميزانية + ادخار';

  @override
  String get onb2IntentFocus => 'تركيز وتعلّم';

  @override
  String get onb2IntentFocusD => 'عمل عميق';

  @override
  String get onb2IntentHabit => 'انتظام العادات';

  @override
  String get onb2IntentHabitD => 'روتين + سلسلة';

  @override
  String get onb2IntentBalance => 'توازن عام';

  @override
  String get onb2IntentBalanceD => 'قليل من كل شيء';

  @override
  String get onb2SkipForNow => 'تخطَّ الآن';

  @override
  String get onb2Continue => 'متابعة';

  @override
  String get onb2ContextTitle => 'بضعة أسئلة خفيفة.';

  @override
  String get onb2ContextSub =>
      'الأمور الثقيلة (الأدوية، القياسات) لاحقًا — عند أول استخدام للميزة.';

  @override
  String get onb2BedtimeQ => 'متى تنام عادةً؟';

  @override
  String get onb2BedBefore22 => 'قبل 22:00';

  @override
  String get onb2BedAfter01 => 'بعد 01:00';

  @override
  String get onb2WakeQ => 'هدف الاستيقاظ؟';

  @override
  String get onb2WakeVariable => 'متغيّر';

  @override
  String get onb2SleepTargetLabel => 'هدف النوم';

  @override
  String get onb2SkipStep => 'تخطّي';

  @override
  String get onb2TwinForming => 'توأمك يتشكّل.';

  @override
  String get onb2TwinFormingSub => 'أنسج بداية حقيقية من اختياراتك.';

  @override
  String get onb2SeedRoutineSub => '3 خطوات · يوميًا';

  @override
  String get onb2SeedTrackingT => 'التتبّع جاهز';

  @override
  String get onb2SeedTrackingD => 'إضافة سريعة + يدويًا أو HealthKit';

  @override
  String get onb2SeedInsightT => 'هدف أول رؤية';

  @override
  String get onb2SeedInsightD => 'أول نمط لك مع بيانات 5 أيام';

  @override
  String get onb2Ready => 'جاهز';

  @override
  String get onb2RoutineSleep => 'روتين تهدئة المساء';

  @override
  String get onb2RoutineEnergy => 'روتين طاقة الصباح';

  @override
  String get onb2RoutineMoney => 'تسجيل مصاريف المساء';

  @override
  String get onb2RoutineFocus => 'فترة تركيز عميق';

  @override
  String get onb2RoutineHabit => 'روتين الارتكاز اليومي';

  @override
  String get onb2RoutineBalance => 'روتين توازن المساء';

  @override
  String get onb2FirstTouchTitle => 'لمسة واحدة لليوم.';

  @override
  String get onb2FirstTouchSub => 'سجّل ماءك — من هنا يبدأ توأمك بالتعلّم.';

  @override
  String get onb2WaterCup => 'كوب ماء';

  @override
  String get onb2WaterHint => 'املأ كلما شربت · الهدف 2.5 لتر';

  @override
  String get onb2FirstLogCelebrate =>
      'وصل أول سجل لك. بدأ توأمك يتعلّم — وسيُظهر أول نمط مع بيانات 5 أيام.';

  @override
  String get onb2DoLater => 'سأفعل لاحقًا';

  @override
  String get onb2NotifTitle => 'هل نذكّرك بروتين المساء؟';

  @override
  String get onb2NotifSub =>
      'بصوت مرشدك، إشعار واحد كحد أقصى يوميًا. أوقفه متى شئت.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · المرشد';

  @override
  String get onb2NotifPreviewBody =>
      '\"اقترب وقت تهدئة المساء. هل أنت مستعد لإنهاء اليوم؟\"';

  @override
  String get onb2NotifFootnote =>
      'لا إزعاج. تنبيه لطيف واحد في وقت روتينك فقط.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => 'ليس الآن';

  @override
  String get onb2NotifAccept => 'ذكّرني';

  @override
  String get onb2PaywallTitle => 'هل تريد لتوأمك أن يتعمّق؟';

  @override
  String get onb2PaywallSub => 'ابدأ بحرية مع Free. يفتح Pro تحليلًا أعمق.';

  @override
  String get onb2FreeFeatures =>
      '5 مجالات · إضافة سريعة · ملخّص أسبوعي · 5 روتينات نشطة';

  @override
  String get onb2ProFeatures =>
      'روتينات غير محدودة · ذكاء اصطناعي على الجهاز · ارتباطات بين المجالات · HealthKit · ملخّص شهري · مزامنة مشفّرة';

  @override
  String get onb2ContinueFree => 'تابع مع Free';

  @override
  String get onb2TryPro => 'جرّب Pro';

  @override
  String get todayNowKickerRoutine => 'الآن · روتين';

  @override
  String get todayNowKickerBreak => 'الآن · استراحة';

  @override
  String get todayNowKickerEvening => 'الآن · نهاية اليوم';

  @override
  String get todayNowMoodSub => 'تسجيل منتصف اليوم · 10 ثوانٍ';

  @override
  String get todayNowEveningTitle => 'احكِ يومك في 5 دقائق.';

  @override
  String get todayNowEveningSub => 'تقرير Z · صوتًا أو كتابة';

  @override
  String get todayNowStartZ => 'ابدأ تقرير Z';

  @override
  String get todayNowTomorrow => 'غدًا';

  @override
  String get todayNowComplete => 'أكمِل';

  @override
  String get todayNowSnooze => 'لاحقًا';

  @override
  String get todayNowAllDone => 'انتهى كل شيء اليوم — راقب النبض فقط.';

  @override
  String get todayNowTodayTag => 'اليوم';

  @override
  String get todaySectionPulse => 'نبض المجالات';

  @override
  String get todayArchiveRow => 'الأرشيف — الأيام الماضية';

  @override
  String get pw2Hero => 'دع توأمك يتعمّق.';

  @override
  String get pw2HeroSub =>
      'ابدأ بحرية مع Free. يفتح Pro الارتباطات بين المجالات والتحليل اليومي على الجهاز.';

  @override
  String get pw2TableTitle => 'مقارنة صادقة';

  @override
  String get pw2RowDomains => 'تتبّع أساسي لخمسة مجالات';

  @override
  String get pw2RowQuickAdd => 'إضافة سريعة';

  @override
  String get pw2RowWeekly => 'ملخّص أسبوعي';

  @override
  String get pw2RowRoutines => 'روتينات نشطة';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'تحليل اليوميات بالذكاء الاصطناعي على الجهاز';

  @override
  String get pw2RowCross => 'ارتباطات بين المجالات';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'ملخّص شهري';

  @override
  String get pw2RowVoiceZ => 'تقرير Z الصوتي';

  @override
  String get pw2RowAnalytics => 'تحليلات متقدمة';

  @override
  String get pw2RowSync => 'مزامنة التتبّع عبر الأجهزة';

  @override
  String get pw2RowExport => 'تصدير البيانات';

  @override
  String get pw2TrialTitle => 'تجربة 14 يومًا · ماذا ومتى';

  @override
  String get pw2TrialNoSurprise => 'لا مفاجآت. التواريخ واضحة.';

  @override
  String get pw2TrialN1T => 'اليوم · وصول كامل';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · كل ميزات Pro';
  }

  @override
  String get pw2TrialN2T => 'اليوم 12 · لا يزال مجانيًا';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · يومان متبقيان — يمكنك الإلغاء من المتجر';
  }

  @override
  String get pw2TrialN3T => 'اليوم 14 · يبدأ الخصم';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · يخصم المتجر ما لم تُلغِ';
  }

  @override
  String get pw2TrialCta => 'جرّب 14 يومًا مجانًا';

  @override
  String get pw2GoPro => 'انتقل إلى Pro';

  @override
  String get pw2GoPlus => 'انتقل إلى Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/شهر · تجديد تلقائي · إلغاء في أي وقت';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/سنة · تجديد تلقائي · إلغاء في أي وقت';
  }

  @override
  String get pw2PeriodMonthly => 'شهري';

  @override
  String get pw2PeriodYearly => 'سنوي';

  @override
  String pw2YearlySavings(Object percent) {
    return 'وفّر $percent%';
  }

  @override
  String get pw2YearlyTrialNote =>
      'التجربة المجانية تنطبق على الخطط الشهرية — الخطة السنوية تبدأ فورًا.';

  @override
  String get pw2NoTrialNote =>
      'لا تجربة لهذا المنتج — لكن Free كامل ودائم مجانًا. جرّبه أولًا إن شئت.';

  @override
  String get pw2StoreFailMsg =>
      'تعذّر الوصول إلى المتجر. لم تُحمَّل الأسعار — تحقق من اتصالك.';

  @override
  String get pw2CtaWaitsPrice => 'تُفعَّل عند تحميل السعر';

  @override
  String get pw2FreeWorks =>
      'يعمل Free دائمًا بالكامل — حتى لو لم تُحمَّل الأسعار.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'The one thing that doesn\'t change when you upgrade: your data still stays on your phone — nothing leaves unless you turn on sync.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

  @override
  String get twinStateEmpty => 'ما زلنا نتعارف. سأصبح أوضح كلما غذّيتني.';

  @override
  String get twinStateSparse => 'بدأت أتشكّل — بضعة أيام أخرى.';

  @override
  String get twinStateRich => 'أعرفك جيدًا الآن. هل تريد أن تسأل شيئًا؟';

  @override
  String get twinStateDormant => 'أنا هنا، سأنتظر. عُد متى كنت مستعدًا.';

  @override
  String get twinLabel => 'توأمك';

  @override
  String get healthConnectTitle => 'اربط بيانات صحتك';

  @override
  String healthConnectBody(String source) {
    return 'اجلب الخطوات والنوم ومعدل ضربات القلب والتمارين من $source تلقائيًا. تبقى بياناتك مشفّرة على جهازك.';
  }

  @override
  String get healthConnectCta => 'اربط';

  @override
  String get healthConnectConnected => 'متصل';

  @override
  String get healthConnectSyncNow => 'زامن الآن';

  @override
  String get healthConnectSyncing => 'جارٍ المزامنة…';

  @override
  String healthConnectStepsToday(String steps) {
    return '$steps خطوة اليوم';
  }

  @override
  String get healthConnectDenied =>
      'الإذن مطلوب — فعّل الوصول الصحي من الإعدادات.';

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
      'يكتمل تلقائيًا من بيانات صحتك';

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
  String get entitlementRepairTitle => 'لم نتمكن من تأكيد اشتراكك';

  @override
  String get entitlementRepairBody =>
      'عملية الشراء نشطة على هذا الجهاز، لكن خادمنا لم يتمكن من ربطها بحسابك. قد تفقد الوصول عند إعادة التثبيت أو تغيير الهاتف. الاستعادة تستغرق ثوانٍ وتصلح ذلك.';

  @override
  String get entitlementRepairAction => 'استعادة المشتريات';

  @override
  String get entitlementRepairBusy => 'جارٍ الاستعادة…';
}
