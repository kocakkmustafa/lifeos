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
      'الأنماط هي ارتباطات. القوة ≥ 0.7 متينة · 0.5–0.7 محتملة. لا تعني وجود سببية — بل إشارات تتغيّر معًا.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'كلما ارتفع \"$a\"، يميل \"$b\" إلى الارتفاع أيضًا.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'كلما ارتفع \"$a\"، يميل \"$b\" إلى الانخفاض.';
  }

  @override
  String get brainInsightStrengthLabel => 'القوة';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\nقيس على مدى $n يومًا مشتركًا (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      'يبقى دماغك على جهازك مشفّرًا. الاقتراحات لأغراض المعلومات فقط؛ وليست تشخيصًا أو نصيحة استثمارية.';

  @override
  String get brainSettingsPrivacyCard =>
      'دماغك بنسبة 100% على جهازك ومشفّر (sqlite3mc). لا تخرج منه أي بيانات شخصية. تُرسَل فقط استعلامات مجهولة للأسعار/الأخبار/الطقس.';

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
  String get healthLastBloodworkMeta => 'آخر تحليل · 14 فبراير · لوحة 3';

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
  String get miscWeeklyCardMood => 'متوسط المزاج';

  @override
  String get miscWeeklyCardFocus => 'ساعات التركيز';

  @override
  String get miscWeeklyCardHabit => 'العادات';

  @override
  String get miscWeeklyCardAlignment => 'المواءمة';

  @override
  String get miscWeeklyAiRoleTag => 'تأمّل · الذكاء الاصطناعي';

  @override
  String get miscWeeklySectionRetreat => 'خلوة من 3 أسئلة';

  @override
  String get miscWeeklyQuestion1Label => 'السؤال 1';

  @override
  String get miscWeeklyQuestion2Label => 'السؤال 2';

  @override
  String get miscWeeklyQuestion3Label => 'السؤال 3';

  @override
  String get miscWeeklySectionThemes => 'سحب المواضيع (آخر 30 يومًا)';

  @override
  String get miscWeeklySaveReport => 'حفظ التقرير الأسبوعي';

  @override
  String get miscWeeklyPastReports => 'التقارير السابقة (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"سأحفظ هذا ضمن فئة الحياة بثقة 72%. وسآخذه بعين الاعتبار في المحادثة التالية.\"';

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
  String get onb2HeroTitle => 'الذكاء الاصطناعي الوحيد الذي يرى حياتك كاملة.';

  @override
  String get onb2HeroQuote => 'لا شيء يغادر جهازك.';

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
  String get pw2RowSync => 'مزامنة ونسخ احتياطي مشفّران';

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
  String get pw2TrialN2T => 'اليوم 12 · تذكير';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · إشعار \"الخصم بعد يومين\"';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'يكتمل تلقائيًا من بيانات صحتك';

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
