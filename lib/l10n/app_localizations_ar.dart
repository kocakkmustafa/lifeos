// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'إشعار الخصوصية';

  @override
  String get pendingWithdrawalBannerClosed =>
      'تم إيقاف بعض الأذونات لأجل أمانك.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      'تعذّر إكمال إيقاف بعض الأذونات، فتوقفنا عن إعادة المحاولة.';

  @override
  String get pendingWithdrawalBannerOk => 'حسنًا';

  @override
  String get pendingWithdrawalBannerReopen => 'إعادة تفعيل الأذونات';

  @override
  String get bloodCatalogRangeTitle => 'حول هذه النطاقات';

  @override
  String get bloodCatalogRangeBody =>
      'هذه نطاقات مرجعية من الكتالوج، وليست من تقرير مختبرك. تحقّق من الوحدات والنطاق المرجعي في تقريرك نفسه.';

  @override
  String get bloodCatalogReviewTitle => 'راجع نتائجك';

  @override
  String get bloodCatalogReviewBody =>
      'لا تكفي نتيجة داخل هذه النطاقات أو خارجها، بمفردها، لتشخيص حالة مرضية أو استبعادها. ناقش نتائجك مع مختص مؤهل في الرعاية الصحية.';

  @override
  String get bloodCatalogUrgentNotice =>
      'لا تقيّم هذه الشاشة الحالات الطارئة. اطلب رعاية طبية عاجلة عند ظهور أعراض طارئة.';

  @override
  String get lifeGratitudeGuidance =>
      'يمكنك ترك السطور فارغة. احفظ عندما تكون مستعدًا.';

  @override
  String get lifeBreathingGuidance =>
      'اختر إيقاعًا واتبع المؤقت. يمكنك الإيقاف المؤقت في أي وقت.';

  @override
  String get settingsMentorSampleLabel => 'مثال على الأسلوب';

  @override
  String get settingsMentorCalmSample1 =>
      'اختر خطوة صغيرة تشعر أنها ممكنة اليوم.';

  @override
  String get settingsMentorCalmSample2 => 'يمكنك تعديل خطتك دون التخلّي عنها.';

  @override
  String get settingsMentorToughSample1 =>
      'اختر خطوتك التالية وحدّد وقت تنفيذها.';

  @override
  String get settingsMentorToughSample2 =>
      'اجعل الخطة محدّدة: ماذا ستفعل، ومتى وأين؟';

  @override
  String get settingsMentorStoicSample1 =>
      'ركّز على ما يمكنك التأثير فيه اليوم.';

  @override
  String get settingsMentorStoicSample2 =>
      'عُد إلى الخطوة التالية التي تقع ضمن قدرتك على التحكم.';

  @override
  String get settingsMemoryCategoryEmpty =>
      'لا توجد ملاحظات محفوظة في هذه الفئة بعد.';

  @override
  String get settingsMemoryEmpty =>
      'لا توجد ملاحظات محفوظة بعد. أضف ملاحظة أعلاه لتتذكّر تفضيلًا أو تفصيلًا.';

  @override
  String get settingsMemoryExamples =>
      'مثال: «أفضّل التمرين صباحًا» أو «أدرس بصورة أفضل في غرفة هادئة».';

  @override
  String settingsMemoryAddedOn(String date) {
    return 'أُضيف في $date';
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
    return 'مقاييس النوم — طريقة الحساب\n\n1) الوقت في السرير (TIB)\n   = وقت الاستيقاظ − وقت النوم\n   = $wakeTime − $bedTime\n   = $tibMinutes دقيقة  ($tibHours ساعة)\n\n2) إجمالي وقت النوم (TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes دقيقة  ($tstHours ساعة)\n\n3) كفاءة النوم (SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent٪\n\nالتعريفات\n  SOL  = مدة الاستغراق في النوم\n  WASO = وقت اليقظة بعد بدء النوم (مدة الاستيقاظ ليلًا)\n\nالمرجع: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — جرّب بداية اليوم';

  @override
  String get routinesSuggestMindRationale => 'جرّب وقتًا هادئًا يناسب صباحك.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — قبل موعد النوم بساعة';

  @override
  String get routinesSuggestSleepRationale =>
      'اختر وقتًا ثابتًا قبل النوم يناسبك.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — آخر فترة بعد الظهر';

  @override
  String get routinesSuggestMovementRationale =>
      'جرّب هذا الوقت وعدّله بحسب جدولك.';

  @override
  String get routinesSuggestNutritionHeadline => '08:00 — اربطها بوجبة الإفطار';

  @override
  String get routinesSuggestNutritionRationale =>
      'اجعل الإفطار تذكيرًا بروتينك.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — فترة تركيز صباحية';

  @override
  String get routinesSuggestFocusRationale => 'خصّص فترة تركيز تناسب يومك.';

  @override
  String get rutinStringsRoutinesTitle => 'روتيناتي';

  @override
  String get rutinStringsRoutineScreenTitle => 'الروتين';

  @override
  String get rutinStringsRoutinesTodayLabel => 'اليوم';

  @override
  String get rutinStringsRoutinesTodayCaption => 'روتينات مكتملة';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => 'لا روتينات لهذا اليوم';

  @override
  String get rutinStringsRoutineDoneToday => 'تم اليوم';

  @override
  String get rutinStringsRoutineWaitingToday => 'بانتظار اليوم';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return 'آخر 7 أيام $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => 'أكمله اليوم';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return 'أكمل $name اليوم';
  }

  @override
  String get rutinStringsRoutineMarkedDone => 'اكتمل';

  @override
  String get rutinStringsRoutinesInsightsLink => 'رؤى الروتين';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'لا روتينات بعد';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      'ليس لديك روتينات محفوظة. ستظهر هنا بمجرد إنشائها.';

  @override
  String get rutinStringsRoutinesCountSuffix => 'روتينات';

  @override
  String get rutinStringsInsightsTitle => 'رؤى الروتين';

  @override
  String get rutinStringsInsightsConsistency => 'الانتظام';

  @override
  String get rutinStringsInsightsConsistencyCaption =>
      'آخر 30 يومًا، المتوسط لكل روتين';

  @override
  String get rutinStringsInsightsStatActive => 'الروتينات النشطة';

  @override
  String get rutinStringsInsightsStatLast30 => 'آخر 30 يومًا';

  @override
  String get rutinStringsInsightsStatTotal => 'الإجمالي';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'أكثر روتين أكملته في آخر 30 يومًا: $name (عدد الأيام: $_temp0).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'أقوى يوم في الأسبوع لديك: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => 'حسب المجال';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'مرات الإكمال: $_temp0 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => 'بيانات الصحة';

  @override
  String get rutinStringsRoutineStreakCaption => 'أيام متتالية';

  @override
  String get rutinStringsRoutineLongest => 'الأطول';

  @override
  String get rutinStringsRoutineStrength => 'قوة العادة';

  @override
  String get rutinStringsRoutineLast30 => 'آخر 30 يومًا';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n ي';
  }

  @override
  String get rutinStringsRoutineFreezeNote =>
      'استُخدم يوم سماح؛ والسلسلة مستمرة.';

  @override
  String get rutinStringsRoutineTodayTitle => 'اليوم';

  @override
  String get rutinStringsRoutineDetailsTitle => 'التفاصيل';

  @override
  String get rutinStringsRoutineKvArea => 'المجال';

  @override
  String get rutinStringsRoutineKvFrequency => 'التكرار';

  @override
  String get rutinStringsRoutineKvStreakType => 'نوع السلسلة';

  @override
  String get rutinStringsRoutineKvCritical => 'مهم';

  @override
  String get rutinStringsRoutineKvReminder => 'تذكير';

  @override
  String get rutinStringsRoutineKvTracking => 'التتبع';

  @override
  String get rutinStringsRoutineKvIdentity => 'جملة الهوية';

  @override
  String get rutinStringsRoutineKvTemplate => 'مصدر القالب';

  @override
  String get rutinStringsRoutineYes => 'نعم';

  @override
  String get rutinStringsHeatmapTitle => 'آخر 12 أسبوعًا';

  @override
  String get rutinStringsHeatmapLegendDone => 'تم';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'تم التخطي';

  @override
  String get rutinStringsHeatmapLegendNone => 'لا سجل';

  @override
  String rutinStringsHeatmapSummary(int done, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done',
      many: '$done',
      few: '$done',
      two: '$done',
      one: '$done',
      zero: '$done',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      many: '$skipped',
      few: '$skipped',
      two: '$skipped',
      one: '$skipped',
      zero: '$skipped',
    );
    return 'في آخر 12 أسبوعًا: الأيام المكتملة $_temp0، والأيام التي تم تخطيها $_temp1.';
  }

  @override
  String get rutinStringsHeatmapStateDone => 'تم';

  @override
  String get rutinStringsHeatmapStateSkipped => 'تم التخطي';

  @override
  String get rutinStringsHeatmapStateNone => 'لا سجل';

  @override
  String get rutinStringsWeeklyTitle => 'الإكمال الأسبوعي';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return 'الأيام المكتملة في كل أسبوع: $list';
  }

  @override
  String rutinStringsWeeklySummary(int total, int best) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: '$best',
      many: '$best',
      few: '$best',
      two: '$best',
      one: '$best',
      zero: '$best',
    );
    return 'الأيام المكتملة في 12 أسبوعًا: $_temp0. الأيام المكتملة في أفضل أسبوع: $_temp1.';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'لا أيام مكتملة في هذه الفترة.';

  @override
  String get rutinStringsRoutineNotesTitle => 'ملاحظات';

  @override
  String get routinesSuggestFinanceWeeklyHeadline =>
      'الأحد 20:00 — مراجعة أسبوعية';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      'خصّص موعدًا أسبوعيًا لمراجعة شؤونك المالية.';

  @override
  String get routinesSuggestHealthFallbackHeadline => 'جرّب 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      'اختر وقتًا منتظمًا يناسب يومك.';

  @override
  String get routinesSuggestFinanceFallbackHeadline => 'فكّر في مراجعة أسبوعية';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      'جرّب جدولًا أسبوعيًا وعدّله عند الحاجة.';

  @override
  String get routinesSuggestEducationFallbackHeadline =>
      '09:00 — فترة تركيز صباحية';

  @override
  String get routinesSuggestEducationFallbackRationale =>
      'اختر وقتًا للدراسة يناسب جدولك.';

  @override
  String get financeMerchantLabel => 'المتجر';

  @override
  String get lifeJournalTemplatesSub => 'الامتنان، الرواقية، صفحات الصباح';

  @override
  String get brainInsightsRecordedData => 'البيانات المسجّلة';

  @override
  String get nightThemeSystem => 'النظام';

  @override
  String get nightThemeLight => 'فاتح';

  @override
  String get nightThemeDark => 'داكن';

  @override
  String get nightThemeHelp => 'يتبع خيار النظام مظهر جهازك.';

  @override
  String get ageGateTitle => 'قبل أن نبدأ';

  @override
  String get ageGateIntro =>
      'أخبرنا بسنة ميلادك وشهره. نحتفظ بنتيجة هذا الفحص فقط، ولا نحتفظ بتاريخ ميلادك أبدًا.';

  @override
  String get ageGateYearLabel => 'سنة الميلاد';

  @override
  String get ageGateMonthLabel => 'شهر الميلاد';

  @override
  String get ageGateContinue => 'متابعة';

  @override
  String get ageGateLockedTitle => 'LifeOS غير متاح لك الآن';

  @override
  String get ageGateLockedBody =>
      'شكرًا لصراحتك. LifeOS مصمم للبالغين، لذلك لا يمكننا فتح التطبيق لك. لم يُحذف أي شيء على هذا الجهاز، ويمكنك تصدير بياناتك في أي وقت.';

  @override
  String get ageGateExportData => 'تصدير بياناتي';

  @override
  String get health => 'الصحة';

  @override
  String get finance => 'المال';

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
  String get loading => 'جارٍ التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'تم بنجاح';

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
  String get medicalDisclaimerTitle => 'إخلاء مسؤولية طبية';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS أداة صُمّمت لمساعدتك على تتبّع مقاييس صحتك الشخصية. وهي غير مخصّصة للتشخيص أو العلاج أو تقديم المشورة الطبية. لا تُغني بيانات التطبيق ورؤاه عن مختص مؤهل في الرعاية الصحية.\n\nلا تتخذ قرارات صحية اعتمادًا على بيانات LifeOS وحدها. استشر مقدم رعاية صحية مرخّصًا قبل تغيير أي دواء أو علاج أو بدء نظام جديد.\n\nفي حالة الطوارئ، اتصل فورًا برقم الطوارئ المحلي.\n\nباستخدام LifeOS، فإنك تقبل إخلاء المسؤولية هذا.';

  @override
  String get medicalDisclaimerAcceptCheckbox =>
      'قرأت إخلاء المسؤولية هذا وأوافق عليه';

  @override
  String get medicalDisclaimerAcceptButton => 'متابعة';

  @override
  String get medicalDisclaimerCloseButton => 'إغلاق';

  @override
  String get close => 'إغلاق';

  @override
  String get restorePurchases => 'استعادة';

  @override
  String get restoreCompleted =>
      'طُلبت الاستعادة. يظهر الوصول بعد التحقّق من الشراء. إذا لم يتغيّر شيء، تحقّق من الحساب المستخدم في متجرك.';

  @override
  String get subscriptionActivated => 'أصبح اشتراكك نشطًا الآن.';

  @override
  String get addVehicle => 'إضافة مركبة';

  @override
  String get invalidNumber => 'يرجى إدخال رقم صالح';

  @override
  String get biologicalAge => 'العمر البيولوجي';

  @override
  String get brainTopBarLabel => 'العقل';

  @override
  String get brainCrossPatternsHero => 'أنماط مترابطة.';

  @override
  String get appFailureDetailsLabel => 'التفاصيل';

  @override
  String get brainAskSectionLabel => 'اسأل العقل';

  @override
  String get brainAskHelper =>
      'اطرح سؤالًا يستند إلى بيانات حياتك، مثل: «ماذا أفعل في الأيام التي أنام فيها بصورة أفضل؟»';

  @override
  String get brainAskThinking => 'العقل يفكّر…';

  @override
  String get brainAskButton => 'اسأل العقل';

  @override
  String get brainDisclaimerShort =>
      'الاقتراحات للمعلومات فقط؛ وليست نصائح تشخيصية أو استثمارية.';

  @override
  String get brainInsightsEmpty =>
      'لا توجد أنماط بعد. يحتاج التحليل إلى بيانات متداخلة لمدة 14 يومًا على الأقل؛ مثل المزاج والنوم في الأيام نفسها. لا نضمن ظهور نمط حتى مع توافر بيانات كافية.';

  @override
  String get brainInsightsEmptyCta => 'ابدأ بقالب';

  @override
  String get brainInsightActionCta => 'حوّل هذا إلى روتين';

  @override
  String brainInsightsSummary(int total, int strong) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strong,
      locale: localeName,
      other: '$strong',
      many: '$strong',
      few: '$strong',
      two: '$strong',
      one: '$strong',
      zero: '$strong',
    );
    return 'العلاقات التي رصدتُها: $_temp0 — منها إشارات قوية: $_temp1. أيّها تريد استكشافها؟';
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
  String get brainNoStrongInFilter => 'لا توجد أنماط قوية ضمن هذا المرشح.';

  @override
  String get brainCorrelationFootnote =>
      'الأنماط ارتباطات. قوة ≥ 0.85 قوية · 0.60–0.85 محتملة · 14 يومًا مشتركًا على الأقل. ولا تعني السببية؛ بل إشارات تتحرّك معًا.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return 'كلما ارتفع «$a»، مال «$b» إلى الارتفاع أيضًا.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return 'كلما ارتفع «$a»، مال «$b» إلى الانخفاض.';
  }

  @override
  String get brainVerdictStrong => 'قوي';

  @override
  String get brainVerdictCandidate => 'محتمل';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم مشترك',
      many: '$n يومًا مشتركًا',
      few: '$n أيام مشتركة',
      two: 'يومين مشتركين ($n)',
      one: 'يوم مشترك واحد',
      zero: '$n يوم مشترك',
    );
    return 'قيس خلال $_temp0 (r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return 'الفترة: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      'ارتباط وليس سببية — إشارة تستحق المتابعة، وليست تشخيصًا.';

  @override
  String get brainInsightConfHigh => 'ثقة عالية';

  @override
  String get brainInsightConfMedium => 'ثقة متوسطة';

  @override
  String get brainInsightConfLow => 'ثقة منخفضة';

  @override
  String get brainInsightConfUncertain => 'غير مؤكد';

  @override
  String get periodSummaryTitle => 'ملخص الفترة';

  @override
  String get periodSummaryComputedNote => 'حُسب على هذا الجهاز من سجلاتك.';

  @override
  String get periodSummaryWeek => 'هذا الأسبوع';

  @override
  String get periodSummaryMonth => 'هذا الشهر';

  @override
  String get periodSummaryWeekSoFar =>
      'هذا الأسبوع حتى الآن، مقارنةً بالجزء نفسه من الأسبوع الماضي.';

  @override
  String get periodSummaryMonthSoFar =>
      'هذا الشهر حتى الآن، مقارنةً بالجزء نفسه من الشهر الماضي.';

  @override
  String get periodSummaryEmpty => 'لا سجلات في هذا المجال لهذه الفترة بعد.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان ($count)',
      one: '$count سجل',
      zero: '$count سجل',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في $count يوم',
      many: 'في $count يومًا',
      few: 'في $count أيام',
      two: 'في يومين ($count)',
      one: 'في $count يوم',
      zero: 'في $count يوم',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return 'المتوسط $mean (الأدنى $min، الأعلى $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return 'قيمة واحدة: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل مُعلَّمة بأنها لم تحدث، وحُسبت 0',
      many: '$count سجلًا مُعلَّمة بأنها لم تحدث، وحُسبت 0',
      few: '$count سجلات مُعلَّمة بأنها لم تحدث، وحُسبت 0',
      two: 'سجلان مُعلَّمان بأنهما لم يحدثا، وحُسبا 0 ($count)',
      one: '$count سجل مُعلَّم بأنه لم يحدث، وحُسب 0',
      zero: '$count سجل مُعلَّمة بأنها لم تحدث، وحُسبت 0',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'لا سجلات في هذه الفترة';

  @override
  String periodSummaryPrevious(String records) {
    return 'الفترة السابقة: $records';
  }

  @override
  String get periodSummaryNoPrevious =>
      'لا سجلات في الفترة السابقة، لذا لا توجد مقارنة.';

  @override
  String periodSummaryMeanChange(String delta) {
    return 'تغيّر المتوسط: $delta';
  }

  @override
  String get periodSummaryMeanSame => 'المتوسط لم يتغيّر';

  @override
  String get periodSummaryMeanTooLittle =>
      'القيم قليلة جدًا لمقارنة المتوسطات.';

  @override
  String get periodSummaryMeanNotComparable => 'تعذّرت مقارنة المتوسطات.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان ($count)',
      one: '$count سجل',
      zero: '$count سجل',
    );
    return 'المصادر: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل آخر غير مدرج',
      many: '$count سجلًا آخر غير مدرج',
      few: '$count سجلات أخرى غير مدرجة',
      two: 'سجلان آخران غير مدرجين ($count)',
      one: '$count سجل آخر غير مدرج',
      zero: '$count سجل آخر غير مدرج',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'لم يحدث';

  @override
  String get periodSummaryHiddenNote =>
      'المجالات التي أُوقفت فئتها في إعدادات الذاكرة لا تظهر هنا.';

  @override
  String get periodSummaryNearZero => 'تقريبًا 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومين ($n)',
      one: 'يوم واحد',
      zero: '$n يوم',
    );
    return 'بيانات $_temp0';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'بيانات غير كافية (عدد الأيام: $_temp0) — لا يُزعم وجود علاقة';
  }

  @override
  String get brainInsightConfNotCausationShort => 'علاقة وليست سببًا';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return 'بعد يوم يكون فيه \"$a\" أعلى، يميل \"$b\" إلى الارتفاع في اليوم التالي.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return 'بعد يوم يكون فيه \"$a\" أعلى، يميل \"$b\" إلى الانخفاض في اليوم التالي.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'نطاق 95٪ لمعامل r: من $low إلى $high.';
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
    return 'أيام \"$a\" الأعلى (n=$highDays): متوسط \"$b\" ‏$highMean · الأيام الأدنى (n=$lowDays): $lowMean.';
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
    return 'بعد أيام \"$a\" الأعلى (n=$highDays): متوسط \"$b\" في اليوم التالي $highMean · بعد الأيام الأدنى (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين ($days)',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'بعد يوم يكون فيه \"$a\" أعلى، يميل \"$b\" إلى الارتفاع بعد $_temp0.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين ($days)',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'بعد يوم يكون فيه \"$a\" أعلى، يميل \"$b\" إلى الانخفاض بعد $_temp0.';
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
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين ($days)',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'بعد أيام \"$a\" الأعلى (n=$highDays): متوسط \"$b\" بعد $_temp0 $highMean · بعد الأيام الأدنى (n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": لا توجد أيام مشتركة كافية بعد — المطلوب أيضًا: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS مقفل';

  @override
  String get appLockSubtitle => 'افتح القفل للمتابعة.';

  @override
  String get appLockUnlock => 'فتح القفل';

  @override
  String get appLockReason => 'افتح قفل LifeOS لرؤية بياناتك';

  @override
  String get appLockUnavailable =>
      'اضبط Face ID أو Touch ID أو بصمة الإصبع أو رمز مرور الجهاز لاستخدام قفل التطبيق.';

  @override
  String get appLockSettingTitle => 'قفل التطبيق';

  @override
  String get appLockSettingSub =>
      'يطلب LifeOS بصمة الإصبع أو Face ID أو رمز مرور الجهاز عند فتحه.';

  @override
  String get brainStreakForgivenessNote =>
      'تفويت يوم لا يفسد العادة؛ تشير الأبحاث إلى أن تفويت مرة واحدة لا يعيدك إلى البداية. تابع من حيث توقفت.';

  @override
  String get reengageChannelName => 'تذكيرات لطيفة';

  @override
  String get reengageChannelDesc =>
      'دعوة نادرة ولطيفة لمراجعة ما تعلّمه توأمك — دون إلحاح.';

  @override
  String get earlyWindowTitle => 'الأسبوع الثاني — المنعطف الأصعب';

  @override
  String get earlyWindowBody =>
      'تستقر العادات خلال نحو 66 يومًا في المتوسط، وغالبًا ما يتعثر الناس في الأسبوعين الثاني والثالث. تفويت يوم لا يمحو تقدمك؛ يكفي الاستمرار بخطوات صغيرة.';

  @override
  String get reengageTitle => 'أسبوع هادئ — لا بأس بذلك';

  @override
  String get reengageBody =>
      'تكفي دقيقتان للاطّلاع على ما تعلّمه توأمك عنك. لا حاجة إلى تسجيل بيانات.';

  @override
  String get routinesTodayCompleteAction => 'إكمال';

  @override
  String get routinesSkipToday => 'تخطَّ اليوم عن قصد';

  @override
  String get routinesSkipTodaySub =>
      'لا يضر ذلك بسلسلة الاستمرار ولا بقوة العادة؛ فهو اختيار وليس تفويتًا.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return 'تم تخطّي $name اليوم — سلسلة استمرارك محفوظة.';
  }

  @override
  String get todayFreshStartKicker => 'بداية جديدة';

  @override
  String get todayFreshStartWeek => 'أسبوع جديد — فرصة مناسبة لبدء خطوة صغيرة.';

  @override
  String get todayFreshStartMonth => 'شهر جديد — فرصة مناسبة لبدء خطوة صغيرة.';

  @override
  String get todayFreshStartCta => 'تصفّح البرامج';

  @override
  String get todayFreshStartDismiss => 'ليس اليوم';

  @override
  String get routinesStrengthLabel => 'قوة العادة';

  @override
  String get routinesStrengthHint =>
      'للأيام الأخيرة وزن أكبر؛ التفويت يضعفها قليلًا ولا يعيدها إلى الصفر.';

  @override
  String get settingsRowYourDataTitle => 'حول بياناتك';

  @override
  String get settingsRowYourDataSub =>
      'مكان حفظها، وما يراه الذكاء الاصطناعي، وما تتم مزامنته';

  @override
  String get yourDataTitle => 'بياناتك';

  @override
  String get yourDataHero => 'تسجيل محلي. الإدخالات اليدوية تعمل دون اتصال.';

  @override
  String get yourDataWhereTitle => 'مكان الحفظ';

  @override
  String get yourDataWhereBody =>
      'يحتفظ LifeOS بالسجلات على هذا الجهاز. إذا فعّلت المزامنة السحابية، تُرسَل أيضًا سجلات القياسات المدعومة إلى حسابك. تختلف حماية التخزين بحسب المنصة ونوع التخزين.';

  @override
  String get yourDataAiTitle => 'ما يراه الذكاء الاصطناعي';

  @override
  String get yourDataAiBody =>
      'يتلقى الذكاء الاصطناعي عبر الإنترنت النص الظاهر فقط، بعد موافقة منفصلة لكل طلب، مع تاريخ مرجعي محلي عند الحاجة. توضّح شاشة الموافقة اسم المزوّد والنموذج. لا يُرفق سجلّك المحفوظ أو صورك أو صوتك تلقائيًا. يعمل التسجيل اليدوي دون اتصال ودون ذكاء اصطناعي.';

  @override
  String get yourDataSyncTitle => 'ما تتم مزامنته — عند تفعيلك له فقط';

  @override
  String get yourDataSyncBody =>
      'تظل المزامنة السحابية معطّلة حتى تفعّلها لحساب مسجّل الدخول. تشمل القياسات والسجلات المدعومة، وليست نسخة احتياطية كاملة لكل الأقسام. راجع تفاصيل الخصوصية قبل تفعيل المزامنة أو مصادر البيانات الخارجية.';

  @override
  String get yourDataProofTitle => 'تحقّق بنفسك';

  @override
  String get yourDataProofBody =>
      'يعمل التسجيل اليدوي والرؤى المحلية المتاحة دون اتصال. يحتاج الذكاء الاصطناعي الاختياري عبر الإنترنت إلى اتصال وخدمة متاحة وموافقتك على النص المحدّد في كل طلب. المزامنة السحابية خيار منفصل؛ ويظل الإدخال اليدوي متاحًا عند تعذّر الذكاء الاصطناعي.';

  @override
  String get yourDataYoursTitle => 'بياناتك لك ويمكنك أخذها';

  @override
  String get yourDataBackupCta => 'انسخ بياناتك احتياطيًا';

  @override
  String get yourDataPolicyCta => 'سياسة الخصوصية';

  @override
  String get todayCaptureHint => 'اكتب مثلًا: «قهوة 45، ماء 500، نمت 8 ساعات»';

  @override
  String get todayCaptureVoiceStart => 'احكِ يومك';

  @override
  String get todayCaptureVoiceStop => 'أوقف وأدرج النص';

  @override
  String get todayCaptureVoiceUnavailable =>
      'الإدخال الصوتي غير متاح على هذا الجهاز أو بهذه اللغة. يمكنك الكتابة بدلًا من ذلك.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد السجلات المحفوظة: $_temp0';
  }

  @override
  String get captureSheetTitle => 'هذا ما فهمته';

  @override
  String get captureSheetUnknown => 'لم يُفهم — لن يُحفَظ';

  @override
  String get captureSheetUnknownLabel => 'لم يُفهم';

  @override
  String get captureSheetLowConfidence => 'تحقّق من هذا';

  @override
  String get captureSheetEdit => 'تصحيح القيمة';

  @override
  String get captureSheetEditInvalid => 'هذه القيمة لا تناسب نوع الإدخال هذا.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلين ($count)',
      one: 'سجل واحد',
      zero: '$count سجل',
    );
    return 'إضافة $_temp0';
  }

  @override
  String get captureSheetCancel => 'إلغاء';

  @override
  String get captureTypeExpense => 'مصروف';

  @override
  String get captureTypeIncome => 'دخل';

  @override
  String get captureTypeWater => 'الماء';

  @override
  String get captureTypeSleep => 'النوم';

  @override
  String get captureTypeCaffeine => 'الكافيين';

  @override
  String get captureTypeWorkout => 'التمرين';

  @override
  String get captureTypeSteps => 'الخطوات';

  @override
  String get captureTypeMood => 'المزاج';

  @override
  String get captureTypeBill => 'فاتورة';

  @override
  String get captureTypeAppointment => 'موعد';

  @override
  String get captureTypeWarranty => 'ضمان';

  @override
  String get captureTypeReceipt => 'إيصال';

  @override
  String get captureSheetDateNeeded => 'التاريخ مطلوب';

  @override
  String get captureTwinTitle => 'يبدو مكرّرًا';

  @override
  String get captureTwinBody =>
      'لقد حفظت سجلًا مشابهًا جدًا من قبل. هل تريد إضافته على أي حال؟';

  @override
  String get captureTwinAdd => 'أضِف على أي حال';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count محفوظ مسبقًا — تم التخطي';
  }

  @override
  String get financeDueTitle => 'مستحق الآن';

  @override
  String get financeDueConfirm => 'تسجيله';

  @override
  String get financeDueSkip => 'تخطّي';

  @override
  String financeDueLoggedSnack(Object title) {
    return 'تم تسجيل $title';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / سنة';
  }

  @override
  String get financeSubsDueBadge => 'مستحق الآن';

  @override
  String get financeSubKindSubscription => 'اشتراك';

  @override
  String get financeSubKindBill => 'فاتورة';

  @override
  String get financeSubKindRent => 'إيجار';

  @override
  String get financeSubKindSalary => 'راتب';

  @override
  String get financeSubsFieldNextCharge => 'تاريخ الاستحقاق التالي (اختياري)';

  @override
  String get financeBudgetMethodFlat => 'حرّة';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'الميزانية الصفرية';

  @override
  String financeBudgetUnassigned(Object amount) {
    return 'غير مخصّص: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return 'تخصيص زائد: $amount';
  }

  @override
  String get financeBudgetAllAssigned => 'لكل وحدة مالية مهمّة.';

  @override
  String get financeBudgetNoIncomeNote =>
      'لم يُسجّل دخل هذا الشهر؛ لذلك لا يمكن اشتقاق الأهداف، ولا نختلقها.';

  @override
  String get financeBudgetApply503020 => 'تطبيق استنادًا إلى الدخل الفعلي';

  @override
  String get financeBudget503020Applied =>
      'تم تحديد 3 مخصّصات من الدخل الفعلي لهذا الشهر';

  @override
  String get financeBudgetCatNeeds => 'الاحتياجات';

  @override
  String get financeBudgetCatWants => 'الرغبات';

  @override
  String get financeBudgetCatSavings => 'المدّخرات';

  @override
  String get financeReflectTitle => 'تأمل أسبوعي';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return 'أنفقت هذا الأسبوع $amount — وتصدّرت فئة $category.';
  }

  @override
  String get financeReflectQuestion =>
      'ما الذي شعرت أنه مناسب، وما الذي كان بدافع العادة؟ دون أحكام؛ مجرّد ملاحظة.';

  @override
  String get financeReflectCta => 'اكتب ملاحظة';

  @override
  String get financeReflectJournalTitle => 'تأمل مالي أسبوعي';

  @override
  String get financeReflectSaved => 'حُفظ في يومياتك';

  @override
  String get financeDueNotifTitle => 'حان موعد عنصر متكرّر';

  @override
  String get financeDueNotifBody =>
      'أكّده أو تخطّه من شاشة المال — لا يُسجّل شيء دون موافقتك.';

  @override
  String get financeReflectNotifTitle => 'تأمل مالي لدقيقتين';

  @override
  String get financeReflectNotifBody =>
      'يقترب الأسبوع من نهايته — ألقِ نظرة سريعة على أوجه الإنفاق.';

  @override
  String get brainInsightHideWrong => 'غير صحيح · إخفاء';

  @override
  String get brainMiniChartInsufficient => 'بيانات غير كافية';

  @override
  String get brainAskFieldHint => 'اطرح سؤالًا على عقلك…';

  @override
  String get brainAnswerNeedsModel =>
      'الذكاء الاصطناعي غير متاح. تظل بياناتك المحفوظة والأنماط المحلية متاحة.';

  @override
  String get brainAnswerRoleTag => 'العقل';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خلية',
      many: '$count خلية',
      few: '$count خلايا',
      two: 'خليتين ($count)',
      one: 'خلية واحدة',
      zero: '$count خلية',
    );
    return 'استنادًا إلى $_temp0 — من بياناتك وحدها.';
  }

  @override
  String get brainSettingsTopBar => 'إعدادات العقل';

  @override
  String get brainSettingsSubtitle =>
      'أدِر إتاحة العقل والتخزين المحلي وخيارات الخصوصية.';

  @override
  String get brainSettingsPrivacySection => '🔒 الخصوصية';

  @override
  String get brainSettingsPreparing => 'جارٍ التحضير…';

  @override
  String get brainSettingsCycleSection => '🩸 تتبّع الحيض / الدورة';

  @override
  String get brainSettingsCycleDesc =>
      'تبقى البيانات بالكامل على جهازك. عند التفعيل، تظهر بطاقة الدورة في شاشة اليوم، وتُضاف معلومات مراحلها إلى الرؤى مع المزاج والنوم.';

  @override
  String get brainSettingsOpenCycleTracking => 'تفعيل تتبّع الدورة';

  @override
  String get brainSettingsCycleCardOpened =>
      'تم تفعيل بطاقة الدورة في شاشة اليوم.';

  @override
  String get brainSettingsStatsSection => '📊 إحصاءات العقل';

  @override
  String get brainSettingsReportDesc =>
      'هل لاحظت إجابة غير صحيحة أو غير مناسبة من الذكاء الاصطناعي؟ أبلغ عنها — يظل بلاغك خاصًا على هذا الجهاز.';

  @override
  String get aiReportTitle => 'الإبلاغ عن إجابة ذكاء اصطناعي';

  @override
  String get aiReportSubtitle =>
      'أشِر إلى إجابة ذكاء اصطناعي غير دقيقة أو غير لائقة. يُحفظ بلاغك على هذا الجهاز، ويمكنك أيضاً إرساله بنفسك إلى الدعم بالبريد.';

  @override
  String get aiReportReasonInaccurate => 'غير دقيق';

  @override
  String get aiReportReasonInappropriate => 'غير مناسب';

  @override
  String get aiReportReasonUnhelpful => 'غير مفيد';

  @override
  String get aiReportReasonOther => 'أخرى';

  @override
  String get aiReportNoteHint => 'إضافة تفاصيل (اختياري)';

  @override
  String get aiReportSubmit => 'حفظ البلاغ';

  @override
  String get aiReportSaved => 'شكرًا — حُفظ بلاغك على هذا الجهاز.';

  @override
  String get brainSettingsResetSection => '🗑 إعادة ضبط العقل';

  @override
  String get brainSettingsResetDesc =>
      'يحذف نهائيًا جميع خلايا المعرفة في عقلك. لا يمكن التراجع عن ذلك — توخَّ الحذر.';

  @override
  String get brainSettingsResetting => 'جارٍ إعادة الضبط…';

  @override
  String get brainSettingsResetButton => 'إعادة ضبط العقل';

  @override
  String get brainSettingsDisclaimerPlain =>
      'يبقى عقلك على هذا الجهاز؛ ولا يتلقى الذكاء الاصطناعي عبر الإنترنت إلا النص الذي توافق عليه في كل طلب. الاقتراحات معلوماتية، وليست نصائح طبية أو استثمارية.';

  @override
  String get brainSettingsDisclaimer =>
      'تستخدم اقتراحات العقل المعلومات المتاحة في التطبيق. وهي للمعلومات فقط، وليست نصائح تشخيصية أو استثمارية.';

  @override
  String get brainSettingsPrivacyCard =>
      'تُخزّن سجلات العقل على هذا الجهاز. تظهر حالة التخزين هنا، مع تحذير إذا كانت السجلات مؤقتة. لا يرسل الذكاء الاصطناعي الاختياري عبر الإنترنت إلا النص الذي توافق عليه في كل طلب؛ والمزامنة السحابية ومصادر البيانات الخارجية خيارات منفصلة.';

  @override
  String get brainStorageFallbackWarning =>
      'تعذّر فتح قاعدة بيانات العقل المشفّرة على هذا الجهاز؛ لذلك يعمل العقل في ذاكرة مؤقتة: كل ما يُكتب خلال هذه الجلسة لن يُحفَظ وسيُفقَد عند إغلاق التطبيق. غالبًا ما تحل إعادة تشغيل التطبيق المشكلة.';

  @override
  String get brainSettingsModelLabel => 'النموذج';

  @override
  String get brainSettingsTierLabel => 'المستوى';

  @override
  String get brainSettingsStatusLabel => 'الحالة';

  @override
  String get brainSettingsStatusLoaded => 'محمّل في الذاكرة';

  @override
  String get brainSettingsCapabilitiesLabel => 'القدرات';

  @override
  String get brainTierBasic => 'أساسي (نص فقط)';

  @override
  String get brainTierStandard => 'قياسي (نص + RAG)';

  @override
  String get brainTierFull => 'كامل (متعدد الوسائط)';

  @override
  String get brainTierNone => 'لا شيء';

  @override
  String get brainCapabilityGenerate => 'توليد النصوص';

  @override
  String get brainCapabilityEmbed => 'البحث الدلالي';

  @override
  String get brainCapabilityFunctionCall => 'استخراج منظّم';

  @override
  String get brainCapabilityTranscribe => 'تحويل الكلام إلى نص';

  @override
  String get brainCapabilityVision => 'فهم الصور';

  @override
  String get brainSettingsCellCountEmpty =>
      'لا توجد خلايا معرفة في عقلك بعد. زوّده بمعلومات من «إعداد العقل» أو عالج يومك باستخدام «تقرير Z».';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد خلايا المعرفة في عقلك: $_temp0.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'تعذّر تحميل النموذج. تحقّق من الذاكرة المتاحة على الجهاز. تتطلّب التنزيلات الجديدة اتصالًا بالشبكة وموافقة على التنزيل وبيانات اعتماد Hugging Face متحقّقًا منها. يمكنك المحاولة مجددًا.';

  @override
  String get brainSettingsResetDone => 'تمت إعادة ضبط عقلك.';

  @override
  String get brainSettingsResetDialogBody =>
      'ستُحذف نهائيًا جميع خلايا المعرفة في عقلك (الملف الصحي والأهداف والأيام المعالَجة والأنماط المستخرَجة).';

  @override
  String get brainSettingsResetIrreversible =>
      'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get brainSettingsCancel => 'إلغاء';

  @override
  String get brainSetupTopBar => 'إعداد العقل';

  @override
  String get brainSetupTitle => 'زوّد عقلك بالمعلومات';

  @override
  String get brainSetupSubtitle =>
      'تبقى المعلومات التي تقدمها على جهازك وتبني عقلك الشخصي. لا تُرفَق تلقائيًا بطلبات الذكاء الاصطناعي عبر الإنترنت — ولا يرسل الذكاء الاصطناعي الاختياري إلا النص الذي توافق عليه في كل مرة. شارك القدر الذي تريده؛ فكل ذلك اختياري.';

  @override
  String get privacyHook3 =>
      'يحتاج الذكاء الاصطناعي الاختياري عبر الإنترنت إلى اتصال وموافقتك على النص المحدّد لكل طلب. توضّح الموافقة اسم المزوّد والنموذج. يعمل الإدخال اليدوي دون ذكاء اصطناعي.';

  @override
  String get brainSetupHealthSection => '🩺 الملف الصحي';

  @override
  String get brainSetupHealthDesc =>
      '(none: the English promises more than the Arabic; decide on the English first)';

  @override
  String get brainSetupDiseasesLabel => 'الحالات الصحية';

  @override
  String get brainSetupDiseasesHint => 'مثل السكري من النوع الثاني';

  @override
  String get brainSetupAllergiesLabel => 'الحساسية';

  @override
  String get brainSetupAllergiesHint => 'مثل الفول السوداني وحبوب اللقاح';

  @override
  String get brainSetupMedicationsLabel => 'الأدوية';

  @override
  String get brainSetupMedicationsHint => 'مثل الميتفورمين';

  @override
  String get brainSetupSupplementsLabel => 'المكمّلات';

  @override
  String get brainSetupSupplementsHint => 'مثل فيتامين D وأوميغا-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 شخصيتي الحالية';

  @override
  String get brainSetupCurrentSelfHint => 'كيف تصف نفسك الآن؟';

  @override
  String get brainSetupDreamSelfSection => '✨ شخصيتي المنشودة';

  @override
  String get brainSetupDreamSelfHint => 'من تريد أن تصبح؟';

  @override
  String get brainSetupGoalsSection => '🎯 الأهداف';

  @override
  String get brainSetupGoalsDesc => 'يمكن أن تكون ملموسة أو معنوية.';

  @override
  String get brainSetupGoalsLabel => 'أهدافك';

  @override
  String get brainSetupGoalsHint => 'ركض ماراثون / تقليل وقت الشاشة…';

  @override
  String get brainSetupSeeding => 'جارٍ بناء العقل…';

  @override
  String get brainSetupBuildButton => 'بناء عقلي';

  @override
  String get brainSetupSkipButton => 'التخطّي الآن';

  @override
  String get brainSetupNeedAtLeastOne =>
      'أضف معلومة واحدة على الأقل لبناء عقلك (حالة صحية، أو هدف، أو «شخصيتي الحالية»).';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معلومة',
      many: '$count معلومة',
      few: '$count معلومات',
      two: 'معلومتين ($count)',
      one: 'معلومة واحدة',
      zero: '$count معلومة',
    );
    return 'تم بناء عقلك باستخدام $_temp0.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معلومة',
      many: '$count معلومة',
      few: '$count معلومات',
      two: 'معلومتين ($count)',
      one: 'معلومة واحدة',
      zero: '$count معلومة',
    );
    return 'تم بناء عقلك باستخدام $_temp0. وهو جاهز الآن لفهم أيامك من بياناتك وحدها.';
  }

  @override
  String get brainSetupResultEmpty =>
      'لم نعثر على معلومات لإضافتها إلى العقل. املأ الحقول وحاول مجددًا إن أردت.';

  @override
  String get brainSetupResultRoleTag => 'العقل · تم بناؤه';

  @override
  String get brainSetupDisclaimer =>
      'تبقى المعلومات التي تقدمها على جهازك. الاقتراحات للمعلومات فقط؛ وليست نصائح تشخيصية أو استثمارية.';

  @override
  String get brainSetupAddButton => 'إضافة';

  @override
  String get brainZReportMicFailed =>
      'تعذّر تشغيل الميكروفون — لم يبدأ التسجيل ولم يُلتقَط أي شيء. تحقّق من إذن الميكروفون، أو اكتب تفاصيل يومك أدناه.';

  @override
  String get brainZReportMicDenied =>
      'تم رفض إذن الميكروفون، لذلك لم يبدأ التسجيل. للسماح به، افتح الإعدادات، ثم أذونات هذا التطبيق وفعّل الميكروفون — أو اكتب يومك في الأسفل.';

  @override
  String get brainZReportMicOpenSettings => 'فتح الإعدادات';

  @override
  String get brainZReportPhotoPrompt =>
      'صِف الطعام والشراب الظاهرَين في هذه الصورة، مع تقدير تقريبي لحجم الحصص. أجب بجملة قصيرة واحدة. إن لم تكن متأكدًا، فاذكر ذلك بدل التخمين.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      'تعذّر تحليل بعض الصور فاستُبعِدت. تحقّق من النص أعلاه قبل المعالجة.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      'لم تُحلَّل صورك: تحليل الصور غير متاح حاليًا. لم تُضَف إلى تقرير اليوم.';

  @override
  String get brainZReportAbsentValue => 'لم يحدث';

  @override
  String get brainZReportTopBar => 'تقرير Z';

  @override
  String get brainZReportTitle => 'أدخل يومك في معرفة العقل';

  @override
  String get brainZReportSubtitle =>
      'في المساء، صِف يومك ببضع جمل — يتعلّم العقل من بياناتك وحدها، وتبقى على جهازك. إذا استخدمت الذكاء الاصطناعي عبر الإنترنت لمعالجتها، فلا يُرسَل إلا النص الذي توافق عليه.';

  @override
  String get brainZReportVoiceSection => '🎙 تقرير صوتي';

  @override
  String get brainZReportVoiceDesc =>
      'ابدأ التسجيل، وتحدّث عن يومك، ثم أوقفه. بعد تحويل الصوت إلى نص، يمكنك تعديل النص أدناه — أو كتابته بنفسك.';

  @override
  String get brainZReportFoodSection => '🍽 صورة طعام';

  @override
  String get brainZReportFoodDesc =>
      'صوّر وجباتك — عندما يصبح الذكاء الاصطناعي جاهزًا، يحلّل كل صورة تلقائيًا (نوع الطعام + حجم الحصة).';

  @override
  String get brainZReportTakePhoto => 'التقاط صورة';

  @override
  String get brainZReportPickGallery => 'اختيار من المعرض';

  @override
  String get brainZReportAutoAnalyzed =>
      'تُحلَّل تلقائيًا عندما يصبح الذكاء الاصطناعي جاهزًا.';

  @override
  String get brainZReportProcessSection => '📝 معالجة اليوم';

  @override
  String get brainZReportProcessing => 'العقل يعالج البيانات…';

  @override
  String get brainZReportEmptyNote =>
      'للمعالجة، صِف يومك أولًا ببضع جمل أو أضف صورة طعام.';

  @override
  String get brainZReportNoMetrics =>
      'لم يُستخرَج شيء قابل للقياس من هذا التقرير بعد.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد القياسات التي أُدخلت إلى العقل: $_temp0. أصبح يومك جزءًا من أنماطك العابرة للمجالات.';
  }

  @override
  String get brainZReportResultRoleTag => 'العقل · تمت المعالجة';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return 'هذه المقاييس تنتظر التأكيد (لاحتمال احتسابها مرتين): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      'ماذا فعلت اليوم؟ مثلًا: «شربت لترَين من الماء، ومشيت 8,000 خطوة، ومشيت 30 دقيقة مساءً…»';

  @override
  String get brainZReportTranscribing => 'جارٍ تحويل الصوت إلى نص…';

  @override
  String get brainZReportStopRecording => 'إيقاف التسجيل';

  @override
  String get brainZReportStartRecording => 'بدء التسجيل';

  @override
  String get brainZReportRecordingPulse => 'جارٍ التسجيل';

  @override
  String get brainZReportDisclaimer =>
      'الاقتراحات للمعلومات فقط؛ وليست نصائح تشخيصية أو استثمارية.';

  @override
  String get brainCycleOptInQuestion => 'هل تريدين تتبّع الحيض / الدورة؟';

  @override
  String get brainCycleOptInPrivacy =>
      'تبقى البيانات بالكامل على جهازك ولا تغادره مطلقًا. يمكنك تعطيل التتبّع وحذف جميع البيانات في أي وقت.';

  @override
  String get brainCycleOptInYes => 'نعم، إعدادها';

  @override
  String get brainCycleOptInNo => 'لا';

  @override
  String get brainCycleOptInSkip => 'التخطّي الآن';

  @override
  String get brainCycleSetupTitle => 'إعداد الدورة';

  @override
  String get brainCycleAvgLength => 'متوسط طول الدورة';

  @override
  String get brainCycleLastPeriodStart => 'بداية آخر حيض';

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
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value يوم',
      many: '$value يومًا',
      few: '$value أيام',
      two: 'يومان ($value)',
      one: 'يوم واحد',
      zero: '$value يوم',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleChange => 'تغيير';

  @override
  String get brainCycleTodaysPhase => 'مرحلة اليوم';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return 'آخر فحص · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => 'قيم';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return 'المرجع $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'هذه القيمة';

  @override
  String get saglikDetayStringsConsultTag => 'تحدّث إلى طبيب';

  @override
  String get saglikDetayStringsRecoveryToday => 'التعافي · اليوم';

  @override
  String get saglikDetayStringsFactors => 'العوامل';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      'يظهر التعافي هنا عند توفر بيانات النوم أو HRV أو معدل النبض.';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'لا سجلات توتر بعد.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => 'التحليل · الأحدث';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf للأداء · $def للتغذية والأيض';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => 'رؤى';

  @override
  String get saglikDetayStringsSeverityAlert => 'تنبيه';

  @override
  String get saglikDetayStringsSeverityWarning => 'انتبه';

  @override
  String get saglikDetayStringsSeverityNudge => 'اقتراح';

  @override
  String get saglikDetayStringsSeverityInfo => 'معلومة';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'التمرين';

  @override
  String get saglikDetayStringsProgramNutritionTab => 'التغذية';

  @override
  String get saglikDetayStringsProgramMedsTab => 'الأدوية';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'الروتين';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'تعرض هذه الشاشة برنامجك المحفوظ. تغييره عبر المحادثة قادم قريبًا.';

  @override
  String get saglikDetayStringsProgramActive => 'نشط';

  @override
  String get saglikDetayStringsProgramPaused => 'متوقف مؤقتًا';

  @override
  String get brainCycleEdit => 'تعديل';

  @override
  String get brainCycleLengthRow => 'طول الدورة';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان ($count)',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get brainCycleStatusRow => 'الحالة';

  @override
  String get brainCycleRegularityRegular => 'منتظمة';

  @override
  String get brainCycleRegularityIrregular => 'غير منتظمة';

  @override
  String get brainCycleStatusPregnancy => 'الحمل';

  @override
  String get brainCycleStatusBreastfeeding => 'الرضاعة الطبيعية';

  @override
  String get brainCycleStatusBirthControl => 'وسائل منع الحمل';

  @override
  String get brainCycleStatusPerimenopause => 'مرحلة ما قبل انقطاع الطمث';

  @override
  String get brainCycleSyncAction => 'التحديث من البيانات الصحية';

  @override
  String get brainCycleSyncDialogTitle => 'هل تريدين تحديث تاريخ مرجع الدورة؟';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'تُظهر بياناتك الصحية أن بداية آخر حيض كانت في $date. هل تريدين اعتماد هذا التاريخ مرجعًا للدورة؟';
  }

  @override
  String get brainCycleSyncDialogConfirm => 'تحديث';

  @override
  String get brainCycleSyncDialogCancel => 'إلغاء';

  @override
  String get brainCycleSyncNoData => 'لم يُعثَر على سجل حيض في بياناتك الصحية.';

  @override
  String get brainCycleSyncDenied =>
      'رُفض الإذن. فعّلي الوصول في إعدادات الصحة للمزامنة.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'تُقرأ مباشرة من Apple Health / Health Connect. لا يغادر شيء جهازك.';

  @override
  String get brainMoodErrorRead =>
      'تعذّرت القراءة الآن. بياناتك محفوظة بأمان على جهازك.';

  @override
  String get brainMoodRetry => 'المحاولة مجددًا';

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
  String get brainMoodFactorsLabel => 'العوامل المؤثرة';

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
      'تعذّر الاتصال. بياناتك محفوظة بأمان على جهازك.';

  @override
  String get brainMoodHistoryEmpty => 'لا توجد سجلات مزاج بعد. أضف سجلك الأول.';

  @override
  String get brainMoodHistoryLast30 => 'آخر 30 يومًا';

  @override
  String get brainMoodHistorySubtitle =>
      'مزاجك يومًا بيوم. القيمة الأعلى تعني مزاجًا أفضل.';

  @override
  String get brainMoodHistoryRecentEntries => 'السجلات الأخيرة';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · الطاقة $energy/5';
  }

  @override
  String get brainStreakCurrent => 'سلسلة الاستمرار الحالية';

  @override
  String get brainStreakLongest => 'الأطول';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'ابدأ من جديد — أطول سلسلة لك بالأيام: $_temp0 💪';
  }

  @override
  String get brainStreakOneDay => 'يوم واحد';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد الأيام: $_temp0';
  }

  @override
  String get brainStreakFreezeActive => 'التجميد مفعّل — سلسلة استمرارك محمية';

  @override
  String get brainStreakHeatmapEmpty => 'لا توجد بيانات بعد. أكمل يومك الأول.';

  @override
  String get brainStreakLegendCompleted => 'مكتمل';

  @override
  String get brainStreakLegendSkipped => 'تم تخطّيه';

  @override
  String get brainStreakLegendMissed => 'فائت';

  @override
  String get brainStreakBadgeDay => 'أيام';

  @override
  String get brainDomainAddAction => '+ إضافة';

  @override
  String get brainDomainTodayLabel => 'اليوم';

  @override
  String get brainDomainDailySummaryEmpty =>
      'لا يوجد ملخّص لليوم بعد. يكتمل تدريجيًا خلال اليوم.';

  @override
  String get educationAreaTitle => 'المجالات · التعليم';

  @override
  String get educationPillToday => 'اليوم';

  @override
  String get educationPillCourses => 'الدورات';

  @override
  String get educationPillBooks => 'الكتب';

  @override
  String get educationCoursesEmpty => 'لم تضف أي دورات بعد.';

  @override
  String get educationBooksEmpty => 'لم تضف أي كتب بعد.';

  @override
  String get lifeDailySummaryTitle => 'الملخّص اليومي';

  @override
  String get domainContentEmptyDefault => 'لا توجد بيانات بعد. أضف سجلك الأول.';

  @override
  String get healthRoleCoach => 'المدرّب';

  @override
  String get brainMetricWater => 'الماء';

  @override
  String get brainMetricSleep => 'النوم';

  @override
  String get brainMetricSteps => 'الخطوات';

  @override
  String get brainMetricMood => 'المزاج';

  @override
  String get brainMetricWorkout => 'حصة تمرين';

  @override
  String get brainMetricWeight => 'الوزن';

  @override
  String get brainMetricCaffeine => 'الكافيين';

  @override
  String get brainMetricScreenTime => 'وقت الشاشة';

  @override
  String get brainMetricMeditation => 'التأمل';

  @override
  String get brainMetricReading => 'القراءة';

  @override
  String get brainMetricGratitude => 'الامتنان';

  @override
  String get brainMetricEnergy => 'الطاقة';

  @override
  String get brainMetricCyclePhase => 'مرحلة الدورة';

  @override
  String get brainMetricCalories => 'السعرات الحرارية';

  @override
  String get brainMetricAnxiety => 'القلق';

  @override
  String get brainMetricHeight => 'الطول';

  @override
  String get brainMetricSpending => 'الإنفاق';

  @override
  String get mcpApproveUnnamed =>
      'بعض السجلات لا تتم مشاركتها: ليس مؤكدًا أنك أدخلتها بنفسك، أو ليس لدى التطبيق اسم لها بلغتك.';

  @override
  String get educationPillPomodoro => 'بومودورو';

  @override
  String get educationPillPlan => 'الخطة';

  @override
  String get educationPillReview => 'المراجعة';

  @override
  String get educationAddTaskTemplateChip => 'إضافة مهمة / قالب';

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
  String get educationHubPomodoroVariantsTitle => 'أنواع بومودورو';

  @override
  String get educationHubPomodoroVariantsSub =>
      'التقليدي 25/5، و52/17، و90 دقيقة · خمسة أنواع';

  @override
  String get educationHubStudyTechniquesTitle => 'تقنيات الدراسة';

  @override
  String get educationHubStudyTechniquesSub =>
      'التكرار المتباعد، الاسترجاع النشط، فاينمان';

  @override
  String get educationSectionAdvancedTools => 'أدوات متقدمة';

  @override
  String get educationHubWeeklyPlanningTitle => 'التخطيط الأسبوعي';

  @override
  String get educationHubWeeklyPlanningSub =>
      'أهداف الدراسة الأسبوعية بحسب الدورة';

  @override
  String get educationHubWeeklyReviewTitle => 'المراجعة الأسبوعية';

  @override
  String get educationHubWeeklyReviewSub =>
      'قارن وقت الدراسة المسجّل بخطتك الأسبوعية';

  @override
  String get educationHubRoutineTemplatesTitle => 'قوالب الروتين';

  @override
  String get educationHubRoutineTemplatesSub => 'فترات الدراسة الصباحية';

  @override
  String get educationHubHistoryTitle => 'السجل';

  @override
  String get educationHubHistorySub => 'سجل الدراسة المسجّل';

  @override
  String get educationHeroThisWeek => 'هذا الأسبوع';

  @override
  String get educationHeroStudyLabel => 'دراسة';

  @override
  String get educationPomodoroAppBar => 'التعليم · بومودورو';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      two: '$minutes',
      one: '$minutes',
      zero: '$minutes',
    );
    return 'الجلسة $session · المتبقّي $_temp0 د.';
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
  String get educationPomodoroResume => 'استئناف';

  @override
  String get educationPomodoroBreak => 'استراحة';

  @override
  String get educationPomodoroReset => 'إعادة ضبط';

  @override
  String get educationPomodoroTodaySessions => 'سجلات الدراسة اليوم';

  @override
  String get educationPomodoroTodayTotalFocus => 'وقت الدراسة اليوم';

  @override
  String get educationHistoryAppBar => 'التعليم · السجل';

  @override
  String get educationHistoryStudyHistory => 'سجل الدراسة';

  @override
  String get educationHistorySubtitle => 'الاستمرارية والأسابيع الأخيرة.';

  @override
  String get educationHistoryEmpty =>
      'لم يُسجّل وقت دراسة بعد. ستبني جلسات بومودورو المكتملة وسجلات الدراسة التي تدخلها سجلك هنا.';

  @override
  String get educationHistoryRecentWeeks => 'الأسابيع الأخيرة';

  @override
  String get educationHistoryThisWeek => 'هذا الأسبوع';

  @override
  String get educationHistoryLastWeek => 'الأسبوع الماضي';

  @override
  String get educationHistoryTwoWeeksAgo => 'قبل أسبوعين';

  @override
  String get educationHistoryThreeWeeksAgo => 'قبل ثلاثة أسابيع';

  @override
  String get educationHistoryConsistencyHeatmap => 'خريطة الاستمرارية الحرارية';

  @override
  String get educationHistoryLast90Days => 'آخر 90 يومًا';

  @override
  String get educationRoutineEditorAppBar => 'التعليم · تعديل الجدول';

  @override
  String get educationRoutineEditorNoBlocks => 'لا توجد فترات لهذا اليوم';

  @override
  String get educationRoutineEditorAddBlock => 'إضافة فترة';

  @override
  String get educationRoutineEditorNewBlock => 'فترة جديدة';

  @override
  String get educationRoutineEditorAddStudyBlock => 'إضافة فترة دراسة';

  @override
  String get educationRoutineEditorTitleHint =>
      'العنوان (مثل الدراسة الصباحية)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return 'البداية: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return 'النهاية: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => 'المادة (اختياري)';

  @override
  String get educationTaskDetailTitleFallback => 'مهمة';

  @override
  String get educationTaskDetailNotFound => 'لم يُعثَر على المهمة.';

  @override
  String get educationTaskDetailNoEstimate => 'لا يوجد تقدير';

  @override
  String get educationTaskDetailCompleted => 'مكتملة';

  @override
  String get educationTaskDetailInProgress => 'قيد التنفيذ';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return 'وقت الدراسة اليوم: $minutes د';
  }

  @override
  String get educationTaskDetailProgress => 'التقدّم';

  @override
  String get educationTaskDetailAddSession => 'إضافة جلسة دراسة';

  @override
  String get educationTaskDetailMinutesHint => 'دقائق';

  @override
  String get educationTaskDetailAddSessionButton => 'إضافة جلسة';

  @override
  String get educationTaskDetailMarkCompleted => 'وضع علامة «مكتملة»';

  @override
  String get educationTaskDetailTaskCompleted => 'اكتملت المهمة';

  @override
  String get educationTaskDetailTodayActivity => 'نشاط اليوم';

  @override
  String get saglikStringsSleepDetail => 'تفاصيل النوم';

  @override
  String get saglikStringsWeek => 'أسبوع';

  @override
  String get saglikStringsMonth => 'شهر';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'الليالي الأخيرة ($_temp0) · المتوسط';
  }

  @override
  String get saglikStringsSleepBest => 'الأفضل';

  @override
  String get saglikStringsSleepShortest => 'الأقصر';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'الليالي الأخيرة ($_temp0)';
  }

  @override
  String get saglikStringsSleepTarget7 => 'الهدف 7 س';

  @override
  String get saglikStringsLastNight => 'الليلة الماضية';

  @override
  String get saglikStringsSleepTotal => 'وقت النوم';

  @override
  String get saglikStringsSleepInBed => 'في السرير';

  @override
  String get saglikStringsSleepScore => 'درجة النوم';

  @override
  String get saglikStringsSleepScoreHow =>
      'مدة نومك، ونسبة ما نمته من وقتك في السرير إن كانت معروفة. تُحسب كل ليلة وحدها.';

  @override
  String get saglikStringsSleepAwake => 'مستيقظ';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return 'آخر سجل · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => 'الكفاءة';

  @override
  String get saglikStringsSleepEmpty =>
      'لا سجلات نوم بعد. يمكنك إخبار المحادثة.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'متوسط نومك في هذه الفترة أقل من هدفك بنسبة $pct٪.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      many: '$nights',
      few: '$nights',
      two: '$nights',
      one: '$nights',
      zero: '$nights',
    );
    return 'متوسط الليالي المسجلة ($_temp0) يساوي هدفك أو يزيد عليه.';
  }

  @override
  String get saglikStringsHourUnit => 'س';

  @override
  String get saglikStringsMinUnit => 'د';

  @override
  String get saglikStringsNoData => 'لا بيانات بعد.';

  @override
  String get saglikStringsStressFactors => 'العوامل';

  @override
  String get saglikStringsStressNoInputsNote =>
      'تستخدم النتيجة بيانات جهازك وسجلاتك فقط؛ وتُحتسب العوامل الناقصة بقيمة افتراضية.';

  @override
  String get saglikStringsMedsTaken => 'تم تناوله';

  @override
  String get saglikStringsMedsPending => 'قيد الانتظار';

  @override
  String get saglikStringsMedsEmpty => 'لا خطة أدوية أو مكملات لهذا اليوم.';

  @override
  String get saglikStringsMealsEmpty => 'لا خطة وجبات لهذا اليوم.';

  @override
  String get saglikStringsWaterToday => 'الماء · اليوم';

  @override
  String get saglikStringsWaterEmpty => 'لا سجلات ماء لهذا اليوم بعد.';

  @override
  String get saglikStringsWaterLogs => 'سجلات اليوم';

  @override
  String saglikStringsWaterGoal(int ml) {
    return 'الهدف $ml مل';
  }

  @override
  String get saglikStringsWorkoutRest => 'اليوم يوم راحة.';

  @override
  String get saglikStringsProgramToday => 'برنامج اليوم';

  @override
  String get saglikStringsCardioEmpty => 'لا خطة كارديو لهذا اليوم.';

  @override
  String get saglikStringsStretchEmpty => 'لا خطة إطالة لهذا اليوم.';

  @override
  String get saglikStringsDone => 'تم';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent٪ · وقت الدراسة $minutes د';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes د · تم حفظ $percent٪';
  }

  @override
  String get educationTrackerDetailAppBarFallback => 'التعليم · القياس';

  @override
  String get educationTrackerDetailNotFound => 'لم يُعثَر على القياس.';

  @override
  String get educationTrackerDetailCurrentProgress => 'التقدّم الحالي';

  @override
  String get educationTrackerDetailThisWeek => 'هذا الأسبوع';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      two: '$minutes',
      one: '$minutes',
      zero: '$minutes',
    );
    return 'أقل من الهدف بمقدار $_temp0 د';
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
  String get educationTrackerDetailHealthScore => 'درجة حالة القياس';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'الدرجة: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• كل شيء يبدو رائعًا!';

  @override
  String get educationTrackerDetailHealthLockedScore => 'الدرجة: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• تسجيل منتظم...';

  @override
  String get educationTrackerDetailForecast => 'توقّع طويل الأمد';

  @override
  String get educationTrackerDetailForecastLocked =>
      'بوتيرتك الحالية (متوسط 140 دقيقة أسبوعيًا)، ستصل إلى نحو 78٪ من هدفك السنوي.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => 'اقتراح هدف متكيّف';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return 'تتجاوز هدفك الأسبوعي بقوة ($percent٪)! هل نرفعه بنسبة 10٪؟';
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
  String get educationWeeklyReviewAppBar => 'التعليم · المراجعة الأسبوعية';

  @override
  String get educationWeeklyReviewExporting => 'جارٍ تصدير التقرير...';

  @override
  String get educationWeeklyReviewThisWeek => 'هذا الأسبوع';

  @override
  String get educationWeeklyReviewSubtitle => 'أداؤك الأسبوعي.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => 'الأداء الأسبوعي';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return 'مدة الدراسة: $hours';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return 'أكملت $score٪ من أهدافك هذا الأسبوع.';
  }

  @override
  String get educationWeeklyReviewBySubject => 'بحسب المادة';

  @override
  String get educationWeeklyReviewAiCoachTag =>
      'مدرّب الذكاء الاصطناعي · الأسبوع المقبل';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => 'ضبط الأهداف تلقائيًا';

  @override
  String get educationAnalyticsAppBar => 'التعليم · التحليلات';

  @override
  String get educationAnalyticsSubtitle => 'خريطة أيامك الثلاثين.';

  @override
  String get educationAnalyticsKpiTotalHours => 'إجمالي الساعات';

  @override
  String get educationAnalyticsKpiActiveDays => 'الأيام النشطة';

  @override
  String get educationAnalyticsKpiStreak => 'سلسلة الاستمرار';

  @override
  String get educationAnalyticsKpiFocusPercent => 'نسبة التركيز';

  @override
  String get educationAnalyticsDailyHours => 'آخر 30 يومًا · الساعات اليومية';

  @override
  String get educationAnalyticsLegendLow => 'منخفض';

  @override
  String get educationAnalyticsLegendHigh => 'مرتفع';

  @override
  String get educationAnalyticsLegendToday => 'اليوم';

  @override
  String get educationAnalyticsFocusByHour => 'شدة التركيز بحسب الساعة';

  @override
  String get educationAnalyticsSubjectDistribution => 'توزيع المواد';

  @override
  String get educationAnalyticsFootnote =>
      'تأخذ نسبة التركيز في الحسبان المقاطعات واستخدام الهاتف أثناء بومودورو. تعتمد شدة كل ساعة على نافذة متحرّكة من 90 يومًا.';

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
  String get financeTopBarHome => 'المجالات · المال';

  @override
  String get financeTopBarPortfolio => 'المال · المحفظة';

  @override
  String get financeTopBarBudget => 'المال · الميزانية';

  @override
  String get financeTopBarGoals => 'المال · الأهداف';

  @override
  String get financeTopBarNews => 'المال · الأخبار';

  @override
  String get financeTopBarNewEntry => 'المال · معاملة جديدة';

  @override
  String get financeRoleTagFinance => 'المال';

  @override
  String get financeRoleTagPlanner => 'المخطّط';

  @override
  String get financeRoleTagGuide => 'الدليل';

  @override
  String get financeRoleTagCommentator => 'المحلّل';

  @override
  String get financeAddTransactionTemplateChip => 'إضافة معاملة / قالب';

  @override
  String get financeHubSheetTitle => 'المال · إضافة معاملة / قالب';

  @override
  String get financeHubSheetSubtitle =>
      'معاملة سريعة أو قالب مالي جاهز أو إدارة.';

  @override
  String get financeSectionQuickTransaction => 'معاملة سريعة';

  @override
  String get financeHubQuickEntryTitle => 'إدخال معاملة سريع';

  @override
  String get financeHubQuickEntrySub => 'دخل أو مصروف أو تحويل · في نموذج واحد';

  @override
  String get financeSectionFinanceTemplates => 'قوالب مالية';

  @override
  String get financeHubBudgetSystemsTitle => 'أنظمة الميزانية';

  @override
  String get financeHubBudgetSystemsSub =>
      '50/30/20، والميزانية الصفرية، والمظاريف · أربعة أنظمة';

  @override
  String get financeHubInvestmentStrategiesTitle => 'استراتيجيات الاستثمار';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA، ومحفظة الصناديق الثلاثة، و60/40، وجميع الأحوال، وFIRE';

  @override
  String get financeHubDebtPlansTitle => 'خطط سداد الديون';

  @override
  String get financeHubDebtPlansSub =>
      'كرة الثلج، الانهيار الجليدي، توحيد الديون';

  @override
  String get financeSectionManagement => 'الإدارة';

  @override
  String get financeHubPortfolioMgmtTitle => 'إدارة المحفظة';

  @override
  String get financeHubPortfolioMgmtSub => 'توزيع الأصول';

  @override
  String get financeHubBudgetSub => 'حدود الفئات';

  @override
  String get financeHubGoalsSub => 'صندوق الطوارئ، المنزل، العطلة';

  @override
  String get financeHubSubscriptionsSub => 'عرض النشطة وغير المستخدمة';

  @override
  String get financeHubNewsSub => 'السوق والمحفظة';

  @override
  String get financeHubRulesTitle => 'قواعد التصنيف التلقائي';

  @override
  String get financeHubRulesSub => 'المتجر ← الفئة';

  @override
  String get financeHeroNetWorthLabel => 'صافي الثروة';

  @override
  String get financeEntryAddIncomeTitle => 'إضافة دخل';

  @override
  String get financeEntryAddExpenseTitle => 'إضافة مصروف';

  @override
  String get financeEntryAddSavingsTitle => 'إضافة ادخار';

  @override
  String get financeEntryDefaultTitle => 'المال';

  @override
  String get financeEntryNounIncome => 'دخل';

  @override
  String get financeEntryNounExpense => 'مصروف';

  @override
  String get financeEntryNounSavings => 'المدّخرات';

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
  String get financeQuickAiCategorized => 'صنّفتها ضمن فئة «البقالة».';

  @override
  String get financeQuickAiCategorizedDetail =>
      'الموقع + المبلغ + الوقت ← تطابقت مع نمط التسوّق في Migros. غيّرها أدناه إن كانت غير صحيحة.';

  @override
  String get financeBudgetSectionCategories => 'الفئات';

  @override
  String get financeBudgetSectionFixedExpenses => 'المصروفات الثابتة (تلقائية)';

  @override
  String get financeRulesBackLabel => 'المال';

  @override
  String get financeRulesNewRuleLink => '+ قاعدة جديدة';

  @override
  String get financeRulesHeroTitle => 'قواعد التصنيف\nالتلقائي.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'قواعد التصنيف التلقائي · $count نشطة';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '«عند وصول معاملة، تُفحَص هذه القواعد بالترتيب؛ وتُسنَد أول فئة مطابقة».';

  @override
  String get financeRulesStatActive => 'قواعد نشطة';

  @override
  String get financeRulesStatTotal => 'إجمالي القواعد';

  @override
  String get financeRulesStatAccuracy => 'معدل الدقة';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'تم حذف القاعدة «$name»';
  }

  @override
  String get financeRulesFooterNote =>
      'تُنفَّذ القواعد بالترتيب؛ ويُعتمَد التطابق الأول. تُصنَّف المعاملات الجديدة تلقائيًا، ويمكنك دائمًا تغيير الفئة يدويًا.';

  @override
  String get financeRulesDismissDelete => 'حذف';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return 'الأولوية $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '«لا توجد قواعد بعد. أضف قاعدة لتُصنَّف المعاملات المستقبلية تلقائيًا».';

  @override
  String get financeRulesCreateFirstButton => '+ إنشاء أول قاعدة';

  @override
  String get financeRulesEditorTitle => 'قاعدة جديدة.';

  @override
  String get financeRulesEditorSubtitle =>
      '«اكتب شرطًا واختر الفئة المستهدفة. سأختبره على أول معاملة».';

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
  String get financeRulesAssignCategoryLabel => 'تعيين الفئة';

  @override
  String get financeRulesCategoryHint => 'المقاهي';

  @override
  String get financeRulesApplyNote =>
      '«من الآن فصاعدًا، ستُصنَّف المعاملات المطابقة لهذه القاعدة تلقائيًا عند إضافتها. تحتفظ المعاملات الحالية بفئاتها الموجودة».';

  @override
  String get financeRulesCancelButton => 'إلغاء';

  @override
  String get financeRulesSaveButton => 'حفظ القاعدة';

  @override
  String get financeGoalsSectionActive => 'الأهداف النشطة';

  @override
  String get financeGoalsSectionCompleted => 'مكتملة';

  @override
  String get financeGoalsHeaderLabel => 'إجمالي التقدّم نحو الأهداف';

  @override
  String get financeNewsSectionMarketSummary => 'ملخّص السوق';

  @override
  String get financeNewsHeroTitle => 'عناوين اليوم.';

  @override
  String get financeNewsEmptyState => 'لا توجد أخبار.';

  @override
  String get financeNewsSentimentPositive => 'صعودي';

  @override
  String get financeNewsSentimentNegative => 'هبوطي';

  @override
  String get financeNewsSentimentNeutral => 'محايد';

  @override
  String get financePortfolioSectionAllocation => 'التوزيع';

  @override
  String get financePortfolioSectionHoldings => 'الأصول المملوكة';

  @override
  String get financePortfolioSectionMonthlySummary => 'الملخّص الشهري';

  @override
  String get financePortfolioNetWorthLabel => 'صافي الثروة';

  @override
  String get financePortfolioLast30Days => 'آخر 30 يومًا';

  @override
  String get financeSubsBackLabel => 'المال';

  @override
  String get financeSubsAddButton => '+ إضافة اشتراك';

  @override
  String get financeSubsCancelBothLink => 'إلغاء كليهما ←';

  @override
  String get financeSubsFooterNote =>
      'تُحسب بيانات الاستخدام من كشوفك المصرفية المحفوظة ومعدل فتحك للتطبيق.';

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
  String get healthPillMedication => 'الأدوية';

  @override
  String get healthPillMeasurement => 'القياسات';

  @override
  String get healthPillBloodwork => 'التحاليل المخبرية';

  @override
  String get healthAddRoutineLog => 'إضافة روتين / سجل';

  @override
  String get healthStressNowLevel => 'مستوى التوتر الحالي';

  @override
  String get healthStressCalm => 'هادئ';

  @override
  String get healthStressVeryHigh => 'مرتفع جدًا';

  @override
  String get healthStressSaveNow => 'تسجيل الآن';

  @override
  String get healthLast24Hours => 'آخر 24 ساعة';

  @override
  String get healthStressLevelLabel => 'مستوى التوتر';

  @override
  String healthStressSavedSnack(Object level) {
    return 'تم حفظ مستوى التوتر $level/10';
  }

  @override
  String get healthNewMeasurement => 'قياس جديد';

  @override
  String get healthMeasurementType => 'نوع القياس';

  @override
  String get healthMeasureWeight => 'الوزن (كغ)';

  @override
  String get healthMeasureBodyFat => 'دهون الجسم (%)';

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
  String get healthValueHintExample => 'مثل 75.5';

  @override
  String get healthSaveButton => 'حفظ';

  @override
  String get healthRecentMeasurements => 'القياسات الأخيرة';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return 'تم حفظ $type: $value';
  }

  @override
  String get healthHubSheetTitle => 'الصحة · إضافة روتين / سجل';

  @override
  String get healthHubSheetSubtitle =>
      'اختر سجلًا سريعًا أو قالبًا جاهزًا أو مركز الإدارة.';

  @override
  String get healthQuickLog => 'تسجيل سريع';

  @override
  String get healthAddActivity => 'إضافة نشاط';

  @override
  String get healthAddActivitySub => 'تمرين أو وجبة أو قياس — في نموذج واحد';

  @override
  String get healthReadyTemplates => 'قوالب جاهزة';

  @override
  String get healthWorkoutPrograms => 'برامج التمرين';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts، وPPL، وCouch to 5K · ثمانية برامج';

  @override
  String get healthNutritionPlans => 'خطط التغذية';

  @override
  String get healthNutritionPlansSub =>
      'المتوسطية، والكيتو، والصيام المتقطع، وخفض/زيادة الوزن · تسع خطط';

  @override
  String get healthHubMedsTitle => 'الأدوية';

  @override
  String get healthHubMedsSub => 'تتبّع ما تتناوله ومتى تتناوله';

  @override
  String get healthHubStretchTitle => 'برنامج الإطالة';

  @override
  String get healthHubStretchSub => 'روتين للحركة، خطوة بخطوة';

  @override
  String get healthSupplementStacks => 'مجموعات المكمّلات';

  @override
  String get healthSupplementStacksSub =>
      'الصباح، والمساء، وقبل التمرين · ثماني مجموعات';

  @override
  String get healthManagement => 'الإدارة';

  @override
  String get healthTrainingManagementMenu => 'إدارة التدريب';

  @override
  String get healthTrainingManagementMenuSub => 'الخطة والمجموعات والتقدّم';

  @override
  String get healthNutritionManagementMenu => 'إدارة التغذية';

  @override
  String get healthNutritionManagementMenuSub =>
      'هدف المغذّيات الكبرى وقالب الوجبة';

  @override
  String get healthMedsSupplementMenu => 'الأدوية والمكمّلات';

  @override
  String get healthMedsSupplementMenuSub => 'النظام الحالي';

  @override
  String get healthRoutinesMenu => 'الروتينات';

  @override
  String get healthRoutinesMenuSub => 'بروتوكول الصباح/المساء';

  @override
  String get healthTimelineMenu => 'الخط الزمني للصحة';

  @override
  String get healthTimelineMenuSub => 'الأحداث والمحطات';

  @override
  String get healthRecoveryMenu => 'تحليل التعافي';

  @override
  String get healthRecoveryMenuSub => 'HRV، والنوم، وحِمل التوتر';

  @override
  String get healthStressAnalyticsMenu => 'تحليلات التوتر';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX، والتكرار';

  @override
  String get healthIntegrationsMenu => 'تكاملات الصحة';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub => 'الارتباطات ورؤى الأداء والنقص';

  @override
  String get healthBiologyMenu => 'الأحياء والمؤشرات الحيوية';

  @override
  String get healthBiologyMenuSub =>
      'اتجاهات المؤشرات الحيوية وتحاليل الدم والمغذّيات';

  @override
  String get healthBodyMenu => 'قياسات الجسم';

  @override
  String get healthBodyMenuSub => 'الخصر والوركان والصدر والذراع';

  @override
  String get healthBloodworkMenu => 'التحاليل المخبرية';

  @override
  String get healthBloodworkMenuSub => 'المؤشرات والنطاقات المرجعية والاتجاهات';

  @override
  String get healthWellnessScoreMenu => 'درجة العافية';

  @override
  String get healthWellnessScoreMenuSub => 'الاستعداد اليومي وتفصيل المجالات';

  @override
  String get healthReadinessLabel => 'الاستعداد';

  @override
  String get healthStringsHealthTitle => 'الصحة';

  @override
  String get healthStringsHealthReadiness => 'الاستعداد · اليوم';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return 'الثقة $pct٪';
  }

  @override
  String get healthStringsHealthNoScore =>
      'لا نتيجة بعد. تُحسب مع تراكم البيانات.';

  @override
  String get healthStringsAreaTraining => 'التمرين';

  @override
  String get healthStringsAreaTrainingSub => 'الجلسات وتركيب الجسم';

  @override
  String get healthStringsAreaNutrition => 'التغذية';

  @override
  String get healthStringsAreaNutritionSub => 'الوجبات والمغذيات الكبرى';

  @override
  String get healthStringsAreaHydration => 'الماء';

  @override
  String get healthStringsAreaHydrationSub => 'ماء اليوم والهدف';

  @override
  String get healthStringsAreaSleep => 'النوم';

  @override
  String get healthStringsAreaSleepSub => 'المدة والانتظام';

  @override
  String get healthStringsAreaMeds => 'الأدوية';

  @override
  String get healthStringsAreaMedsSub => 'جدول اليوم';

  @override
  String get healthStringsAreaBiology => 'الأحياء والعلامات الحيوية';

  @override
  String get healthStringsAreaBiologySub => 'النبض وضغط الدم والأكسجين';

  @override
  String get healthStringsAreaBloodwork => 'تحاليل الدم';

  @override
  String get healthStringsAreaBloodworkSub => 'المؤشرات واللوحات';

  @override
  String get healthStringsAreaBody => 'قياسات الجسم';

  @override
  String get healthStringsAreaBodySub => 'الوزن والدهون والمحيطات';

  @override
  String get healthStringsAreaStress => 'التوتر والذهن';

  @override
  String get healthStringsAreaStressSub => 'مستوى التوتر والتنفس';

  @override
  String get healthStringsAreaChronic => 'الرعاية المزمنة';

  @override
  String get healthStringsAreaChronicSub =>
      'الأدوية والقياسات والتحاليل في مكان واحد';

  @override
  String get healthStringsAreaTimeline => 'الخط الزمني';

  @override
  String get healthStringsAreaTimelineSub => 'تسلسل الأحداث الصحية';

  @override
  String get healthStringsAreaHealthAnalytics => 'تحليلات الصحة';

  @override
  String get healthStringsAreaHealthAnalyticsSub => 'الاتجاهات والتحليل المفصل';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'الجلسات: $_temp0';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n نشطة';
  }

  @override
  String get healthStringsLoading => 'جارٍ التحميل';

  @override
  String get healthStringsLoadError => 'تعذّر تحميل البيانات.';

  @override
  String get healthStringsSeeAll => 'كل القياسات';

  @override
  String get healthStringsBloodworkLink => 'تحاليل الدم';

  @override
  String get healthMetricMovement => 'الحركة';

  @override
  String get healthBiologyVitalsHeader => 'الأحياء والمؤشرات الحيوية';

  @override
  String get healthVitalTrendsTitle => 'اتجاهات المؤشرات الحيوية والتحليل.';

  @override
  String get healthVitalTrendsHeader => 'اتجاهات المؤشرات الحيوية';

  @override
  String get healthBloodPanelHeader => 'تحليل الدم';

  @override
  String get healthLastBloodPanel => 'أحدث تحليل دم';

  @override
  String get healthNutrientPanelHeader => 'تحليل المغذّيات';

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
  String get healthWeightTrend90d => 'اتجاه الوزن · 90 يومًا';

  @override
  String get healthLast5Measurements => 'آخر خمسة قياسات';

  @override
  String get healthNewMeasurementButton => '+ قياس جديد';

  @override
  String get healthFromSmartScale => 'الاستيراد من ميزان ذكي';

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
      'كمية البروتين المتناوَلة منخفضة — يمكنك التفكير في مخفوق بروتين.';

  @override
  String get healthMacroCalories => 'السعرات الحرارية';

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
  String get healthSparklineSoon => 'رسم اتجاه مصغّر (قريبًا)';

  @override
  String get healthTrainingProgramHeader => 'برنامج التدريب';

  @override
  String get healthNoPlan => 'لا توجد خطة';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      many: '$minutes',
      few: '$minutes',
      two: '$minutes',
      one: '$minutes',
      zero: '$minutes',
    );
    return 'دقائق النشاط: $_temp0';
  }

  @override
  String get healthBodyCompositionHeader => 'تركيب الجسم';

  @override
  String get healthNoDataYet => 'لا توجد بيانات بعد.';

  @override
  String get healthStatWeight => 'الوزن';

  @override
  String get healthStatFat => 'الدهون';

  @override
  String get healthStatMuscle => 'العضلات';

  @override
  String get healthWellnessTopBarLabel => 'الصحة · درجة العافية';

  @override
  String get healthWellnessScoreTitle => 'درجة العافية';

  @override
  String get healthDailyReadinessSubtitle => 'الاستعداد اليومي';

  @override
  String get healthTotalWellness => 'العافية الإجمالية';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return 'ثقة منخفضة ($percent٪). بعض البيانات مفقود (النوم أو HRV أو النشاط).';
  }

  @override
  String get healthDomainDistribution => 'تفصيل المجالات';

  @override
  String healthScoreWindow(Object start, Object end) {
    return 'آخر سبعة أيام · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return 'الثقة $percent٪';
  }

  @override
  String get healthScoreLoadError => 'يتعذّر حساب الدرجة الآن.';

  @override
  String get healthDimFitness => 'اللياقة';

  @override
  String get healthDimStrength => 'القوة';

  @override
  String get healthDimSleep => 'النوم';

  @override
  String get healthDimNutrition => 'التغذية';

  @override
  String get healthDimStress => 'التوتر';

  @override
  String get healthDimCardio => 'صحة القلب والأيض';

  @override
  String get healthHowTitle => 'كيفية حساب هذه الدرجة';

  @override
  String get healthHowShrinkage =>
      'يُحدَّد لكل مجال مستوى ثقة بحسب مقدار البيانات التي سجّلتها. تُقرَّب المجالات منخفضة الثقة من الدرجة المحايدة 70 ويُمنَح لها وزن أقل؛ فلا توحي البيانات الشحيحة بدرجة قوية زائفة.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return 'الوزن النسبي $weight٪ · الثقة $confidence٪';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: غير مشمول — لا توجد بيانات كافية بعد';
  }

  @override
  String healthHowStrain(Object delta) {
    return 'تعديل إجهاد الجسم: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return 'تعديل توازن التعافي: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return 'المجالات التي تتوافر لها بيانات كافية: $active من $_temp0 · متوسط الثقة $percent٪';
  }

  @override
  String get healthFactors => 'العوامل';

  @override
  String get healthSuggestion => 'اقتراح';

  @override
  String get healthMedicalDisclaimer => 'للمعلومات فقط؛ وليس مشورة طبية.';

  @override
  String get healthMedTopBarLabel => 'الصحة · الأدوية';

  @override
  String get healthMedSupplementHeader => 'الأدوية والمكمّلات';

  @override
  String get healthTodaysScheduleTitle => 'جدول اليوم.';

  @override
  String get healthTodaysScheduleHeader => 'جدول اليوم';

  @override
  String get healthNoMedsToday => 'لا توجد أدوية مجدولة اليوم.';

  @override
  String get healthInteractionWarning => 'تحذير من تداخل دوائي';

  @override
  String get healthInteractionWarningBody =>
      'قد يتداخل المغنيسيوم مع المضادات الحيوية إذا أُخذا بفاصل أقل من ساعتين.';

  @override
  String get healthSupplementStackHeader => 'مجموعة المكمّلات';

  @override
  String get healthVitalsTopBarLabel => 'الصحة · المؤشرات الحيوية';

  @override
  String get healthVitalSignalsTitle => 'الإشارات الحيوية.';

  @override
  String get healthBloodworkTopBarLabel =>
      'الصحة · الأحياء · التحاليل المخبرية';

  @override
  String get healthAllMarkersTitle => 'جميع المؤشرات.';

  @override
  String get healthAddPanelButton => '+ إضافة تحليل';

  @override
  String get healthDownloadPdf => 'تنزيل بصيغة PDF';

  @override
  String get healthShareWithDoctor => 'المشاركة مع الطبيب';

  @override
  String get healthBloodworkFooterHelp =>
      'اسحب ملفات تحاليل PDF وأفلتها أو التقط صورة — يستخرج الذكاء الاصطناعي المؤشرات تلقائيًا. تُوحَّد النطاقات المرجعية بحسب المختبر.';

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
  String get healthMarkerNotFound => 'لم يُعثَر على المؤشر';

  @override
  String get healthEnterNewValue => 'إدخال قيمة جديدة';

  @override
  String get healthReferenceRange => 'النطاق المرجعي';

  @override
  String get bloodTrendTitle => 'الاتجاه';

  @override
  String get bloodTrendSingle =>
      'تحتاج إلى تحليلين على الأقل لرؤية الاتجاه؛ سيظهر المنحنى هنا بعد تحليلك التالي.';

  @override
  String get bloodTrendLatest => 'الأحدث';

  @override
  String get bloodTrendPrevious => 'السابق';

  @override
  String get bloodTrendRising => 'يرتفع';

  @override
  String get bloodTrendFalling => 'ينخفض';

  @override
  String get bloodTrendStable => 'مستقر';

  @override
  String get bloodConsultPersistent =>
      'ظهرت هذه القيمة خارج النطاق المرجعي في آخر تحليلين لك. يمكنك التفكير في مناقشتها مع مختص في الرعاية الصحية.';

  @override
  String get bloodConsultSevere =>
      'هذه القيمة بعيدة عن النطاق المرجعي. يمكنك التفكير في مناقشتها مع مختص في الرعاية الصحية.';

  @override
  String get bloodConsultDisclaimer =>
      'لا يشخّص LifeOS الحالات؛ فهذا ملخّص لبياناتك فقط. ناقش القرارات مع طبيبك.';

  @override
  String get healthTrainingManagementTitle => 'إدارة التدريب';

  @override
  String get healthAddProgram => 'إضافة برنامج';

  @override
  String get healthMedsManagementTitle => 'الأدوية والمكمّلات';

  @override
  String get healthNutritionLabTitle => 'مختبر التغذية';

  @override
  String get healthRoutinesManagementTitle => 'الروتينات اليومية والأسبوعية';

  @override
  String get healthPss10ScreenTitle => 'استبيان PSS-10';

  @override
  String get healthTimelineScreenTitle => 'الخط الزمني للصحة';

  @override
  String get healthConnectScreenTitle => 'تكاملات الصحة';

  @override
  String get healthAnalyticsScreenTitle => 'تحليلات الصحة';

  @override
  String homeTopBarAreas(Object date) {
    return 'خمسة مجالات · $date';
  }

  @override
  String get homeDomainHealth => 'الصحة';

  @override
  String get homeDomainFinance => 'المال';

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
  String get homeVehicleNoneAdded => 'لم تُضَف مركبة';

  @override
  String homeVehicleService(Object date) {
    return 'الصيانة $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return 'النوم $hours س';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'سلسلة الاستمرار بالأيام: $_temp0';
  }

  @override
  String get healthStringsTrainingSessions => 'الجلسات الأخيرة';

  @override
  String get healthStringsTrainingEmpty => 'لا تمارين بعد.';

  @override
  String get healthStringsBodyComposition => 'تركيب الجسم';

  @override
  String get healthStringsBodyEmpty => 'لا بيانات للجسم بعد.';

  @override
  String get healthStringsNutritionToday => 'توازن اليوم';

  @override
  String get healthStringsNutritionEmpty => 'لا وجبات اليوم.';

  @override
  String get healthStringsMeals => 'الوجبات';

  @override
  String get healthStringsCalories => 'السعرات';

  @override
  String get healthStringsProtein => 'البروتين';

  @override
  String get healthStringsCarbs => 'الكربوهيدرات';

  @override
  String get healthStringsFat => 'الدهون';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return 'الهدف $target سعرة حرارية';
  }

  @override
  String get healthStringsVitals => 'العلامات الحيوية';

  @override
  String get healthStringsVitalsEmpty => 'لا علامات حيوية بعد.';

  @override
  String get healthStringsMedsToday => 'جدول اليوم';

  @override
  String get healthStringsMedsEmpty => 'لا أدوية اليوم.';

  @override
  String get healthStringsTaken => 'تم تناوله';

  @override
  String get healthStringsPending => 'قيد الانتظار';

  @override
  String get healthStringsSupplementStack => 'قائمة المكملات';

  @override
  String get healthStringsChronicTitle => 'الرعاية المزمنة';

  @override
  String get healthStringsChronicIntro =>
      'تتبّع أدويتك وقياساتك وتحاليلك المنتظمة في شاشة واحدة.';

  @override
  String get healthStringsBodyTitle => 'قياسات الجسم';

  @override
  String get healthStringsBodyRecords => 'السجلات';

  @override
  String get healthStringsBodyNone => 'لا قياسات بعد.';

  @override
  String get healthStringsScoreTitle => 'نتيجة الصحة';

  @override
  String get healthStringsComponents => 'المكوّنات';

  @override
  String get healthStringsHowTitle => 'كيف تُحسب النتيجة';

  @override
  String get healthStringsLowConfidence =>
      'الثقة منخفضة؛ تعتمد النتيجة على بيانات ناقصة.';

  @override
  String get healthStringsPssBody =>
      'تجيب عن PSS-10 في المحادثة: أطرح عليك الأسئلة العشرة واحدًا تلو الآخر وأعرض عليك المجموع في النهاية لتوافق عليه. للبدء، اكتب في المحادثة \"لنجرِ PSS-10\". هذا ليس تشخيصًا ولا تفسيرًا طبيًا.';

  @override
  String get healthStringsPssSafety =>
      'إذا شعرت بإرهاق شديد أو بأنك غير آمن، فاكتب في المحادثة وسنعرض عليك خيارات الدعم. في حالة الطوارئ اتصل برقم الطوارئ المحلي.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return 'اليوم: $minutes د';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return '$completed/$_temp0 من المهام';
  }

  @override
  String homeMetricAlignment(Object score) {
    return 'التوافق $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عادة',
      many: '$count عادة',
      few: '$count عادات',
      two: 'عادتان',
      one: 'عادة واحدة',
      zero: 'لا عادات',
    );
    return '$_temp0';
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
  String get lifeTopBarFreedom => 'الحياة · محاكي الاستقلال المالي';

  @override
  String get lifeTopBarGratitude => 'الحياة · الامتنان';

  @override
  String get lifeCenterScreenTitle => 'مركز الحياة';

  @override
  String get lifePillToday => 'اليوم';

  @override
  String get lifePillGoals => 'الأهداف';

  @override
  String get lifePillAlignment => 'التوافق';

  @override
  String get lifePillCharacter => 'الشخصية';

  @override
  String get lifePillVision => 'الرؤية';

  @override
  String get lifeRoleTagPsychologist => 'الأخصائي النفسي';

  @override
  String get lifeAddLife => 'إضافة إلى الحياة';

  @override
  String get lifeHeroAlignmentThisMonth => 'التوافق هذا الشهر';

  @override
  String get lifeTodayAlignmentQuestion =>
      'إلى أي مدى اتفقت أفعالك مع قيمك اليوم؟';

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
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount هدف · المتوسط $average · الأسبوع $week/12',
      many: '$goalCount هدفًا · المتوسط $average · الأسبوع $week/12',
      few: '$goalCount أهداف · المتوسط $average · الأسبوع $week/12',
      two: 'هدفان · المتوسط $average · الأسبوع $week/12',
      one: 'هدف واحد · المتوسط $average · الأسبوع $week/12',
      zero: 'لا أهداف · المتوسط $average · الأسبوع $week/12',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => 'هذا الفصل';

  @override
  String get lifeMonthlyAlignmentTrend => 'اتجاه التوافق الشهري';

  @override
  String get lifeTrendThisWeek => 'هذا الأسبوع';

  @override
  String get lifeTrendAverage => 'المتوسط';

  @override
  String get lifeTrendLastWeek => 'الأسبوع الماضي';

  @override
  String get lifeTrendTwoWeeksAgo => 'قبل أسبوعين';

  @override
  String get lifeTrendThreeWeeksAgo => 'قبل ثلاثة أسابيع';

  @override
  String get lifeTrendMonthly => 'شهري';

  @override
  String get lifeTrendRising => 'يرتفع';

  @override
  String get lifeTrendFalling => 'ينخفض';

  @override
  String get lifeTrendNotEnoughData => 'لا توجد بيانات كافية بعد';

  @override
  String get lifeCharacterEmptyMessage =>
      'ستظهر سمات شخصيتك هنا عند توافر بيانات كافية عن اليوميات والعادات.';

  @override
  String get lifeOpenCharacterFarm => 'فتح مزرعة الشخصية';

  @override
  String get lifeVisionEmptyMessage =>
      'لم تكتب رؤيتك للعشر سنوات المقبلة بعد. صِف هنا المستقبل الذي تريده لكل مجال من حياتك.';

  @override
  String get lifeOpenVisionNotebook => 'فتح دفتر الرؤية';

  @override
  String get lifeJournalHint => 'بماذا تفكّر اليوم؟';

  @override
  String get lifeSaveArrow => 'حفظ ←';

  @override
  String get lifeJournalDefaultTitle => 'اليوميات';

  @override
  String get lifeJournalSaved => 'تم حفظ اليوميات';

  @override
  String get lifeHubTitle => 'الحياة · إضافة';

  @override
  String get lifeHubSubtitle => 'أهداف وقوالب وأدوات — في قائمة واحدة.';

  @override
  String get lifeHubSectionGoalMgmt => 'الأهداف والإدارة';

  @override
  String get lifeHubNewGoal => 'هدف جديد';

  @override
  String get lifeHubNewGoalSub => 'إنشاء هدف وفق SMART';

  @override
  String get lifeHubQuarterlyPlan => 'الخطة الفصلية';

  @override
  String get lifeHubQuarterlyPlanSub => '12 أسبوعًا · رؤية ← مهمة';

  @override
  String get lifeHubHabits => 'العادات';

  @override
  String get lifeHubHabitsSub => 'التتبّع والتقدّم';

  @override
  String get lifeHubLifeCenter => 'مركز الحياة';

  @override
  String get lifeHubLifeCenterSub =>
      'سجّل ما كان مهمًا اليوم — فهو يدعم درجة توافقك';

  @override
  String get todayQuickChipLifeCenter => '+ مركز الحياة';

  @override
  String get lifeHubLifestyle => 'نمط الحياة';

  @override
  String get lifeHubLifestyleSub =>
      'أفلام ومسلسلات وكتب وألعاب مستخرَجة من يومياتك';

  @override
  String get lifeHubTemplates => 'متصفّح القوالب';

  @override
  String get lifeHubTemplatesSub => 'برامج جاهزة لجميع المجالات';

  @override
  String get lifeHubSectionTemplates => 'قوالب الحياة';

  @override
  String get lifeHubHabitFrameworks => 'أُطر بناء العادات';

  @override
  String get lifeHubMeditationPrograms => 'برامج التأمل';

  @override
  String get lifeHubBreathingExercises => 'تمارين التنفّس';

  @override
  String get lifeHubGratitudeJournalTemplate => 'الامتنان واليوميات';

  @override
  String get lifeHubGoalFrameworks => 'أُطر الأهداف';

  @override
  String get lifeHubSectionTools => 'أدوات الحياة';

  @override
  String get lifeHubProjects => 'المشاريع';

  @override
  String get lifeHubProjectsSub => 'مشاريع الفصل النشطة';

  @override
  String get lifeHubCharacterFarm => 'مزرعة الشخصية';

  @override
  String get lifeHubCharacterFarmSub => 'ست سمات · عادات طويلة الأمد';

  @override
  String get lifeHubVisionNotebook => 'دفتر الرؤية';

  @override
  String get lifeHubVisionNotebookSub => 'أحلام لسنة/ثلاث/خمس/عشر سنوات';

  @override
  String get lifeHubFreedomSimulator => 'محاكي الاستقلال المالي';

  @override
  String get lifeHubFreedomSimulatorSub =>
      'الدخل السلبي مقابل مدة تغطية النفقات';

  @override
  String get lifeHubLifeJournal => 'يوميات الحياة';

  @override
  String get lifeHubLifeJournalSub => 'شعور اللحظة والتأمل اليومي';

  @override
  String get lifeHubBreathingSub => 'شاشة الممارسة';

  @override
  String get lifeHubGratitudeJournal => 'يوميات الامتنان';

  @override
  String get lifeHubGratitudeJournalSub => 'ثلاثة عناصر · طقس مسائي';

  @override
  String get lifeHubMeditationProgramsSub => 'ستة برامج · من 7 إلى 30 يومًا';

  @override
  String get lifeHabitsTitle => 'العادات';

  @override
  String get lifeHabitsEmptyTitle => 'لم تُضَف عادات بعد';

  @override
  String get lifeHabitsEmptyHint => 'اضغط الزر + أدناه للبدء';

  @override
  String get lifeHabitsAllDone => 'رائع! أنجزت جميع العادات!';

  @override
  String get lifeHabitsKeepGoing => 'واصل، فقد أوشكت على الانتهاء!';

  @override
  String get lifeHabitChained => 'مترابطة';

  @override
  String get lifeNewHabit => 'عادة جديدة';

  @override
  String get lifeHabitNameHint => 'اسم العادة...';

  @override
  String get lifeChooseIcon => 'اختيار أيقونة';

  @override
  String get lifeFrequency => 'التكرار';

  @override
  String get lifeFreqDaily => 'كل يوم';

  @override
  String get lifeFreqWeekdays => 'أيام العمل';

  @override
  String get lifeFreqWeekends => 'عطلة نهاية الأسبوع';

  @override
  String get lifeFreqCustom => 'مخصّص';

  @override
  String get lifeFreqFlexible => 'مرن';

  @override
  String get lifeWeeklyTargetLabel => 'أيام في الأسبوع';

  @override
  String get lifeWeeklyTargetHint =>
      'تفويت يوم لن يفسد شيئًا؛ فالمهم هو حصيلة الأسبوع.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '$done/$target هذا الأسبوع';
  }

  @override
  String get lifeAddHabitButton => 'إضافة عادة';

  @override
  String get lifeQpEmptyTitle => 'لا توجد خطة فصلية نشطة';

  @override
  String get lifeQpEmptyBody =>
      'أنشئ خطة لمدة 12 أسبوعًا\nووجّه طاقتك إلى ما يهمك.';

  @override
  String get lifeQpCreateButton => 'إنشاء خطة فصلية';

  @override
  String get lifeQpNotStarted => 'لم تبدأ الخطة بعد';

  @override
  String get lifeQpCompleted => 'اكتملت الخطة';

  @override
  String get lifeQpVision => 'الرؤية';

  @override
  String get lifeQpVisionPlaceholder => 'اضغط لكتابة رؤيتك لهذا الفصل...';

  @override
  String get lifeQpAddFirstGoal =>
      'اضغط الزر + لإضافة هدفك الأول (حتى أربعة أهداف)';

  @override
  String get lifeQpTimelineTitle => 'خط زمني من 12 أسبوعًا';

  @override
  String get lifeQpVisionStatementTitle => 'بيان الرؤية';

  @override
  String get lifeQpVisionHint => 'ما الذي تريد أن يتمحور حوله هذا الفصل؟';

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
  String get lifeModule => 'الوحدة الوظيفية';

  @override
  String get lifeTargetValue => 'القيمة المستهدفة';

  @override
  String get lifeUnit => 'وحدة القياس';

  @override
  String get lifeCurrentValue => 'القيمة الحالية';

  @override
  String get lifePriorityRange => 'الأولوية (1–4)';

  @override
  String get lifeAdd => 'إضافة';

  @override
  String get lifeUpdate => 'تحديث';

  @override
  String get lifeModuleHealth => 'الصحة';

  @override
  String get lifeModuleEducation => 'التعليم';

  @override
  String get lifeModuleFinance => 'المال';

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
  String get lifeDeletePlanConfirm => 'هل تريد بالتأكيد حذف هذه الخطة الفصلية؟';

  @override
  String get lifeCenterDailyAlignment => 'التوافق اليومي';

  @override
  String get lifeCenterScoreEducation => 'التعليم';

  @override
  String get lifeCenterScoreHealth => 'الصحة';

  @override
  String get lifeCenterScoreFinance => 'المال';

  @override
  String get lifeCenterScoreLifeCenter => 'مركز الحياة';

  @override
  String get lifeCenterScoreSleep => 'النوم';

  @override
  String get lifeCenterLongTermQuestion =>
      'ماذا فعلت اليوم من أجل أهدافك طويلة الأمد؟';

  @override
  String get lifeCenterEntryHint =>
      'مثلًا: درست ساعتين للامتحان، وأرسلت ثلاثة طلبات توظيف...';

  @override
  String get lifeCenterCategory => 'الفئة';

  @override
  String get lifeCenterAddEntry => 'إضافة سجل';

  @override
  String get lifeCenterNoEntries => 'لا توجد سجلات بعد. تأمل تقدّمك.';

  @override
  String get lifeCenterEmptyEntryWarning => 'اكتب شيئًا عن تقدّمك';

  @override
  String get lifeGoalCreateTitle => 'إنشاء هدف';

  @override
  String get lifeGoalCreateSubtitle => 'حدّد هدفًا وفق SMART';

  @override
  String get lifeGoalInfoSection => 'تفاصيل الهدف';

  @override
  String get lifeGoalFieldTitle => 'العنوان';

  @override
  String get lifeGoalTitleHint => 'اسم هدفك';

  @override
  String get lifeGoalFieldDescription => 'الوصف';

  @override
  String get lifeGoalDescriptionHint => 'صِف هدفك بالتفصيل';

  @override
  String get lifeGoalCategory => 'الفئة';

  @override
  String get lifeGoalCatHealth => 'الصحة';

  @override
  String get lifeGoalCatFinance => 'المال';

  @override
  String get lifeGoalCatEducation => 'التعليم';

  @override
  String get lifeGoalCatCareer => 'المسيرة المهنية';

  @override
  String get lifeGoalCatRelationships => 'العلاقات';

  @override
  String get lifeGoalCatPersonalGrowth => 'النمو الشخصي';

  @override
  String get lifeGoalTermType => 'نوع المدة';

  @override
  String get lifeGoalTermShort => 'قصيرة الأمد';

  @override
  String get lifeGoalTermShortRange => 'من شهر إلى ثلاثة أشهر';

  @override
  String get lifeGoalTermMedium => 'متوسطة الأمد';

  @override
  String get lifeGoalTermMediumRange => 'من 3 إلى 12 شهرًا';

  @override
  String get lifeGoalTermLong => 'طويلة الأمد';

  @override
  String get lifeGoalTermLongRange => 'من سنة إلى خمس سنوات';

  @override
  String get lifeGoalMeasurable => 'هدف قابل للقياس';

  @override
  String get lifeGoalTargetValue => 'القيمة المستهدفة';

  @override
  String get lifeGoalUnit => 'وحدة القياس';

  @override
  String get lifeGoalUnitHint => 'كم، \$، كتب...';

  @override
  String get lifeGoalDeadline => 'الموعد النهائي';

  @override
  String get lifeGoalPickDate => 'اختيار تاريخ...';

  @override
  String get lifeGoalMilestones => 'المحطات';

  @override
  String get lifeGoalAddMilestone => 'إضافة محطة';

  @override
  String get lifeGoalPriority => 'الأولوية';

  @override
  String get lifeGoalPriorityLow => 'منخفضة';

  @override
  String get lifeGoalPriorityMedium => 'متوسطة';

  @override
  String get lifeGoalPriorityHigh => 'مرتفعة';

  @override
  String get lifeGoalPriorityCritical => 'حرجة';

  @override
  String get lifeGoalCreateButton => 'إنشاء هدف';

  @override
  String get lifeGoalActiveGoals => 'الأهداف النشطة';

  @override
  String get lifeMilestoneDialogTitle => 'محطة';

  @override
  String get lifeMilestoneNameHint => 'اسم الهدف الفرعي';

  @override
  String get lifeMilestoneDateOptional => 'اختيار تاريخ (اختياري)';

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
  String get lifeMeditationSubtitle =>
      'ممارسات موجّهة من المستوى المبتدئ إلى المتقدم';

  @override
  String get lifeMeditationSessions => 'الجلسات';

  @override
  String get lifeMeditationStart => 'بدء البرنامج';

  @override
  String get lifeBreathingTitle => 'مؤقت التنفّس.';

  @override
  String get lifeBreathingPhaseInhale => 'شهيق';

  @override
  String get lifeBreathingPhaseHold => 'حبس النفس';

  @override
  String get lifeBreathingPhaseExhale => 'زفير';

  @override
  String get lifeBreathingRhythm => 'الإيقاع';

  @override
  String get lifeBreathingPatternBox => 'مربّع';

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
      'تُحسب درجات السمات تلقائيًا من ارتباط بيانات اليوميات والعادات والمال والمزاج. لا يمكن تعديلها يدويًا؛ فهي تتغيّر مع ممارستك للحياة.';

  @override
  String get lifeFreedomTitle => 'كم تبقّى حتى الاستقلال المالي؟';

  @override
  String get lifeFreedomNetWorth => 'صافي الثروة';

  @override
  String get lifeFreedomPassiveIncome => 'الدخل السلبي';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ شهر · توزيعات أرباح + فوائد';

  @override
  String get lifeFreedomMonthlySpendLabel => 'ما تريد إنفاقه شهريًا';

  @override
  String get lifeFreedomAssumptions => 'الافتراضات';

  @override
  String get lifeFreedomAssumptionMonthlyDca => 'استثمار دوري شهري (DCA)';

  @override
  String get lifeFreedomAssumptionExpectedReturn => 'العائد السنوي المتوقع';

  @override
  String get lifeFreedomAssumptionInflation => 'التضخّم';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => 'معدل السحب الآمن';

  @override
  String get lifeFreedomAssumptionTargetCapital => 'رأس المال المستهدف';

  @override
  String get lifeFreedomDisclaimer =>
      'هذا تقدير وليس نصيحة استثمارية. يمكنك ضبط النموذج من خلال الافتراضات.';

  @override
  String get lifeGratitudeTitle => 'امتنان اليوم.';

  @override
  String get lifeGratitudePrompt => '«ثلاثة أشياء لهذا اليوم...»';

  @override
  String get lifeGratitudeHint1 => 'الشيء الأول...';

  @override
  String get lifeGratitudeHint2 => 'الشيء الثاني...';

  @override
  String get lifeGratitudeHint3 => 'الشيء الثالث...';

  @override
  String get lifeGratitudeSkip => 'تخطّي';

  @override
  String get lifeGratitudeSaved => 'تم حفظ امتنان اليوم.';

  @override
  String get lifeGratitudeLast7DaysPattern => 'نمط الأيام السبعة الماضية';

  @override
  String get lifeVisionYear1 => 'بعد سنة من الآن.';

  @override
  String get lifeVisionYear3 => 'بعد ثلاث سنوات من الآن.';

  @override
  String get lifeVisionYear5 => 'بعد خمس سنوات من الآن.';

  @override
  String get lifeVisionYear10 => 'بعد عشر سنوات من الآن.';

  @override
  String get lifeVisionEdit => 'تعديل';

  @override
  String get lifeVisionChipFamily => '+ الأسرة';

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
      'تدعم رؤيتك أهدافك ولوحة التوافق. عرض توافق الأهداف ←';

  @override
  String get lifeProjectDetailHeader => 'تفاصيل المشروع';

  @override
  String get lifeProjectStatus => 'الحالة';

  @override
  String get lifeProjectCompleted => 'مكتمل';

  @override
  String get lifeProjectInProgress => 'قيد التنفيذ';

  @override
  String get lifeProjectMilestones => 'المحطات';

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
  String get miscVehicleQuickFuelSub => 'اللترات والسعر والمحطة';

  @override
  String get miscVehicleQuickServiceTitle => 'سجل صيانة';

  @override
  String get miscVehicleQuickServiceSub => 'الزيت والمرشح والقطع';

  @override
  String get miscVehicleQuickExpenseTitle => 'مصروف';

  @override
  String get miscVehicleQuickExpenseSub => 'مواقف السيارات والرسوم والتأمين';

  @override
  String get miscVehicleSectionTemplates => 'قوالب الصيانة';

  @override
  String get miscVehicleTplScheduleTitle => 'جدول الصيانة';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K كم · قياسي';

  @override
  String get miscVehicleTplByFuelTitle => 'بحسب نوع الوقود';

  @override
  String get miscVehicleTplByFuelSub =>
      'مخصّص للبنزين والديزل والهجين/الكهربائي';

  @override
  String get miscVehicleTplSeasonalTitle => 'الاستعداد الموسمي';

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
      'بنية تمتد لعدة أيام وتطوّر تدريجي. تغيير أعمق بكثير من عادة منفردة.';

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
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'المدة بالأيام: $_temp0';
  }

  @override
  String get miscProgramCtaActive => 'نشط';

  @override
  String get miscProgramStart => 'بدء البرنامج';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ بدأتَ برنامج «$name»';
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
    return 'تم استئناف «$name»';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count روتين جديد',
      many: 'أُضيف $count روتينًا جديدًا',
      few: 'أُضيفت $count روتينات جديدة',
      two: 'أُضيف روتينان جديدان ($count)',
      one: 'أُضيف روتين جديد واحد',
      zero: 'أُضيف $count روتين جديد',
    );
    return '✓ اكتمل اليوم $day · $_temp0';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ اكتمل اليوم $day';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return 'أُعيد بدء «$name»';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ بدأتَ برنامج «$name»';
  }

  @override
  String get miscProgramStartButton => 'بدء البرنامج';

  @override
  String get miscProgramSectionDays => 'الأيام';

  @override
  String get miscProgramPauseButton => 'إيقاف البرنامج مؤقتًا';

  @override
  String miscProgramPausedSnack(Object name) {
    return 'أُوقف «$name» مؤقتًا — استأنفه متى شئت';
  }

  @override
  String get miscProgramAbandonTitle => 'هل تريد إنهاء البرنامج؟';

  @override
  String miscProgramAbandonBody(Object name) {
    return 'سيتوقف «$name». يُحفَظ تقدّمك ويمكنك البدء من جديد في أي وقت.';
  }

  @override
  String get miscCancel => 'إلغاء';

  @override
  String get miscProgramAbandonConfirm => 'إنهاء';

  @override
  String miscProgramStoppedSnack(Object name) {
    return 'تم إيقاف «$name»';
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
    return 'برنامج «$name» متوقف مؤقتًا حاليًا. استأنفه متى شئت؛ ستتابع من اليوم الذي توقفت عنده دون فقدان أيام.';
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
  String get miscProgramCompleteToday => 'إكمال اليوم';

  @override
  String get miscProgramFinishedBadge => 'مكتمل';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'أيام مكتملة: $_temp0 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine =>
      'أنشئ روتينك الخاص باستخدام المنشئ الذكي';

  @override
  String get miscProgramRestartButton => 'إعادة بدء البرنامج';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return 'الأسبوع $week · رسالتك';
  }

  @override
  String get miscProgramLetterPreparing => 'جارٍ تحضير رسالتك…';

  @override
  String get miscZRaporuTopBarLabel => 'الحياة · تقرير Z';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد التقارير: $_temp0';
  }

  @override
  String get miscZRaporuTitle => 'تقرير Z اليومي';

  @override
  String get miscZRaporuSubtitle => 'لخّص يومك في خمس دقائق';

  @override
  String get miscZRaporuMicroTip =>
      'عزّز انتظام تقارير Z اليومية! أرسلت أربعة تقارير خلال الأيام السبعة الماضية.';

  @override
  String get miscZRaporuRecording => 'جارٍ التسجيل...';

  @override
  String get miscZRaporuTapToSpeak => 'اضغط للتحدث';

  @override
  String get miscZRaporuTextHint => 'أو اكتب هنا...';

  @override
  String get miscZRaporuExtractFields => 'الحقول المراد استخراجها';

  @override
  String get miscZRaporuModuleHealth => 'الصحة';

  @override
  String get miscZRaporuModuleFinance => 'المال';

  @override
  String get miscZRaporuModuleEducation => 'التعليم';

  @override
  String get miscZRaporuModuleLife => 'الحياة';

  @override
  String get miscZRaporuSubmit => 'إرسال تقريري';

  @override
  String get miscZRaporuExtractedData => 'البيانات المستخرَجة';

  @override
  String get miscZRaporuPreviousReports => 'التقارير السابقة';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد نقاط البيانات المستخرَجة: $_temp0';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'يرجى إدخال نص أو تسجيل صوت';

  @override
  String get miscZRaporuProcessing => 'جارٍ معالجة التقرير...';

  @override
  String get miscPaywallDisclaimerHeader => 'الإفصاح';

  @override
  String get miscPaywallDisclaimerBody =>
      'يتجدّد الاشتراك تلقائيًا في نهاية كل فترة؛ ويمكنك إلغاؤه في أي وقت. تُحصَّل الدفعة عبر App Store / Google Play.';

  @override
  String get miscPaywallRightOfWithdrawal => 'حق العدول';

  @override
  String get miscPaywallTermsOfUse => 'شروط الاستخدام';

  @override
  String get miscPaywallPrivacyNotice => 'إشعار الخصوصية';

  @override
  String get miscPaywallFree => 'مجاني';

  @override
  String get miscPaywallProductUnavailable =>
      'يتعذّر جلب المنتج المحدّد من المتجر الآن. يرجى المحاولة مجددًا بعد بضع ثوانٍ.';

  @override
  String get miscPaywallPurchasePending =>
      'عملية شرائك تنتظر الموافقة. سنُخطرك بعد تأكيدها.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return 'فشلت الاستعادة: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain ميزة ضمن Premium';
  }

  @override
  String get miscPaywallLockedBody =>
      'ابدأ اشتراكك لفتح جميع المجالات والوصول إلى التحليلات المتقدمة.';

  @override
  String get miscPaywallUpgrade => 'ترقية';

  @override
  String get miscWeeklyTopBarLabel => 'الحياة · التأمل الذاتي';

  @override
  String get miscWeeklyTitle => 'تقرير Z';

  @override
  String get miscWeeklySectionEssence => 'خلاصة هذا الأسبوع';

  @override
  String get miscWeeklyAiRoleTag => 'تأمل ذاتي · ذكاء اصطناعي';

  @override
  String get miscWeeklySectionRetreat => 'تأمل أسبوعي';

  @override
  String get miscErrorStateTitle => 'حدث خطأ ما';

  @override
  String get onboardingConsentDialogTitle => 'التأكيدات النهائية';

  @override
  String get onboardingConsentIntro =>
      'قبل بدء استخدام LifeOS، نحتاج إلى التأكيدات التالية:';

  @override
  String get onboardingConsentPrivacyTitle =>
      'قرأت سياسة الخصوصية وأوافق عليها';

  @override
  String get onboardingConsentPrivacyLink => 'قراءة سياسة الخصوصية';

  @override
  String get onboardingConsentTermsTitle => 'أوافق على شروط الاستخدام';

  @override
  String get onboardingConsentTermsLink => 'قراءة الشروط';

  @override
  String get onboardingConsentAiTitle =>
      'تفعيل ميزات الذكاء الاصطناعي (تتم معالجة استعلاماتك بواسطة خدمة ذكاء اصطناعي)';

  @override
  String get onboardingConsentAiHint =>
      'لا تُستخدم بياناتك السابقة لتدريب الذكاء الاصطناعي. يمكنك تعطيل ذلك لاحقًا من أنا ← الخصوصية.';

  @override
  String get onboardingConsentSyncTitle => 'المزامنة السحابية (اختياري)';

  @override
  String get onboardingConsentSyncHint =>
      'للمزامنة بين الأجهزة. اتركها معطّلة إن كنت تفضّل ذلك.';

  @override
  String get onboardingConsentCancelButton => 'إلغاء';

  @override
  String get onboardingConsentConfirmButton => 'تأكيد وبدء';

  @override
  String get onboardingRecoTopBar => 'مقترح لك';

  @override
  String get onboardingRecoTitle => 'من أين نبدأ؟';

  @override
  String get onboardingRecoSubtitle =>
      'اختر مجالًا؛ وسأقترح مجموعة بداية تستند إلى أدلة علمية.';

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
      'اختيرت استنادًا إلى إجاباتك عند الإعداد — غيّرها إن أردت.';

  @override
  String get onboardingRecoDailyTimeLabel => 'الوقت اليومي';

  @override
  String get onboardingRecoTimeLow => 'خفيف · خمس دقائق';

  @override
  String get onboardingRecoTimeMedium => 'متوسط · 15 دقيقة';

  @override
  String get onboardingRecoTimeHigh => 'وفير · 45 دقيقة';

  @override
  String get onboardingRecoStructureTitle => 'أريد برنامجًا موجّهًا';

  @override
  String get onboardingRecoStructureSubtitle =>
      'يضيف مسارًا تدريجيًا يمتد لعدة أيام.';

  @override
  String get onboardingRecoForYouLabel => 'لك';

  @override
  String get onboardingRecoProgramLabel => 'البرنامج';

  @override
  String get onboardingRecoProgramSubtitle => 'مسار موجّه';

  @override
  String get onboardingRecoRoutinesLabel => 'الروتينات';

  @override
  String get onboardingRecoAddAllButton => 'إضافة الكل';

  @override
  String get onboardingRecoSkip => 'التخطّي الآن';

  @override
  String get onboardingPersonaHeaderLabel => 'اختيار الهوية';

  @override
  String get onboardingPersonaTitle => 'من أنت؟';

  @override
  String get onboardingPersonaSubtitle =>
      'يُشكّل اختيارك LifeOS حولك؛ فتتكيّف لوحات المعلومات والأهداف الافتراضية واقتراحات الذكاء الاصطناعي وفقًا له.';

  @override
  String get onboardingPersonaConfirmEmpty => 'اختر هوية';

  @override
  String get onboardingPersonaConfirmSelected => 'تأكيد هويتي ←';

  @override
  String get onboardingPersonaAthleteTitle => 'رياضي';

  @override
  String get onboardingPersonaAthleteTagline => 'الأداء والتعافي والتدريب';

  @override
  String get onboardingPersonaProfessionalTitle => 'مهني';

  @override
  String get onboardingPersonaProfessionalTagline =>
      'الإنتاجية والمال والتوازن';

  @override
  String get onboardingPersonaStudentTitle => 'طالب';

  @override
  String get onboardingPersonaStudentTagline =>
      'الدراسة والبطاقات التعليمية والتركيز';

  @override
  String get onboardingPersonaParentTitle => 'والد / والدة';

  @override
  String get onboardingPersonaParentTagline => 'الأسرة والروتين والتخطيط';

  @override
  String get onboardingPersonaRetireeTitle => 'متقاعد';

  @override
  String get onboardingPersonaRetireeTagline =>
      'الصحة والتواصل الاجتماعي والهوايات';

  @override
  String get onboardingPersonaEntrepreneurTitle => 'رائد أعمال';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKRs، والمقاييس، والنمو';

  @override
  String get onboardingPersonaCustomTitle => 'مخصّص';

  @override
  String get onboardingPersonaCustomTagline =>
      'كل لوحات المعلومات مفعّلة؛ أعدّها بنفسك';

  @override
  String get onboardingHealthAppBarTitle => 'الملف الصحي';

  @override
  String get onboardingHealthStep1Title => 'معلومات أساسية';

  @override
  String get onboardingHealthStep1Desc => 'نحتاج إليها لحساب BMR وTDEE بدقة.';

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
      'هل لديك حالات صحية أو حساسية أو أدوية حالية؟';

  @override
  String get onboardingHealthAddMedicalItem => 'إضافة معلومة طبية (اختياري)';

  @override
  String get onboardingHealthStep3Title => 'الهدف الأساسي';

  @override
  String get onboardingHealthStep3Desc => 'ما الذي تحاول تحقيقه؟';

  @override
  String get onboardingHealthGoalCut => 'خسارة الدهون';

  @override
  String get onboardingHealthGoalBulk => 'زيادة الكتلة';

  @override
  String get onboardingHealthGoalMaintain => 'الحفاظ على الوزن';

  @override
  String get onboardingHealthGoalRecomp => 'إعادة تركيب الجسم';

  @override
  String get onboardingHealthStep4Title => 'مستوى النشاط';

  @override
  String get onboardingHealthStep4Desc => 'ما متوسط مستوى نشاطك؟';

  @override
  String get onboardingHealthActivitySedentary => 'قليل الحركة (1.2)';

  @override
  String get onboardingHealthActivityLight => 'خفيف (1.375)';

  @override
  String get onboardingHealthActivityModerate => 'متوسط (1.55)';

  @override
  String get onboardingHealthActivityActive => 'نشط (1.725)';

  @override
  String get onboardingHealthStep5Title => 'التفضيل الغذائي';

  @override
  String get onboardingHealthStep5Desc => 'كيف تفضّل توزيع المغذّيات الكبرى؟';

  @override
  String get onboardingHealthDietBalanced => 'متوازن';

  @override
  String get onboardingHealthDietHighProtein => 'عالي البروتين';

  @override
  String get onboardingHealthDietLowCarb => 'منخفض الكربوهيدرات';

  @override
  String get onboardingHealthStep6Title => 'بنية التمرين';

  @override
  String get onboardingHealthStep6Desc => 'حدّد توزيع تمارينك الأسبوعي.';

  @override
  String get onboardingHealthStep6Placeholder =>
      'مسودة توزيع التمارين... اضغط «التالي» حاليًا.';

  @override
  String get onboardingHealthStep7Title => 'منشئ التمارين';

  @override
  String get onboardingHealthStep7Desc => 'اختر تمارينك لكل يوم.';

  @override
  String get onboardingHealthStep7Placeholder =>
      'ابنِ روتينك... اضغط «التالي» للانتقال إلى تمارين القلب';

  @override
  String get onboardingHealthStep8Title => 'هدف تمارين القلب';

  @override
  String get onboardingHealthStep8Desc => 'الدقائق المستهدفة أسبوعيًا.';

  @override
  String get onboardingHealthFieldMinPerWeek => 'دقائق / أسبوع';

  @override
  String get onboardingHealthStep9Title => 'هدف الماء';

  @override
  String get onboardingHealthStep9Desc => 'نوصي بـ 35 مل لكل كغ من وزن الجسم.';

  @override
  String get onboardingHealthFieldMlPerDay => 'مل / يوم';

  @override
  String get onboardingHealthStep10Title => 'هدف النوم';

  @override
  String get onboardingHealthStep10Desc =>
      'استهدف النوم من 7 إلى 9 ساعات كل ليلة.';

  @override
  String get onboardingHealthFieldHours => 'ساعات';

  @override
  String get onboardingHealthStep11Title => 'المراجعة وبناء المحرك';

  @override
  String get onboardingHealthStep11Desc => 'هذه هي القيم الأساسية المحسوبة لك.';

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
  String get onboardingHealthSubmitBuilding => 'جارٍ البناء...';

  @override
  String get onboardingHealthSubmitButton => 'إكمال الإعداد';

  @override
  String get onboardingWizardBack => 'رجوع';

  @override
  String get onboardingFinanceAppBarTitle => 'إعداد الشؤون المالية';

  @override
  String get onboardingFinanceSkip => 'تخطّي';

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
  String get onboardingFinancePayFreqLabel => 'دورية استلام الدخل';

  @override
  String get onboardingFinancePayWeekly => 'أسبوعي';

  @override
  String get onboardingFinancePayBiweekly => 'كل أسبوعين';

  @override
  String get onboardingFinancePayMonthly => 'شهري';

  @override
  String get onboardingFinanceStep2Title => 'الأرقام الشهرية';

  @override
  String get onboardingFinanceStep2Subtitle =>
      'أدخل المبالغ الشهرية التقريبية.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => 'الدخل الشهري';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense =>
      'المصروفات الشهرية الثابتة';

  @override
  String get onboardingFinanceDailyNetBudget => 'صافي الميزانية اليومية';

  @override
  String get onboardingFinanceStep3Title => 'الالتزامات';

  @override
  String get onboardingFinanceStep3Subtitle =>
      'هل لديك ديون قائمة أو التزامات مستمرة؟';

  @override
  String get onboardingFinanceDebtNo => 'دون ديون';

  @override
  String get onboardingFinanceDebtYes => 'لديّ ديون';

  @override
  String get onboardingFinanceObligationLabel => 'مستوى الالتزامات';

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
      'ما مدى ارتياحك لتحمّل مخاطر الاستثمار؟';

  @override
  String get onboardingFinanceRiskConservative => 'محافظ';

  @override
  String get onboardingFinanceRiskBalanced => 'متوازن';

  @override
  String get onboardingFinanceRiskAggressive => 'عالي المخاطر';

  @override
  String get onboardingFinanceHorizonLabel => 'أفق الاستثمار';

  @override
  String get onboardingFinanceHorizonShort => 'قصير (أقل من سنتين)';

  @override
  String get onboardingFinanceHorizonMedium => 'متوسط (من سنتين إلى خمس سنوات)';

  @override
  String get onboardingFinanceHorizonLong => 'طويل (خمس سنوات فأكثر)';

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
  String get onboardingFinanceSavingsRate => 'معدل الادخار';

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
  String get onboardingFinanceSummaryPayFreq => 'دورية استلام الدخل';

  @override
  String get onboardingFinanceSummaryFixedExpense => 'المصروفات الثابتة';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'ملف المخاطر';

  @override
  String get onboardingFinanceSummaryHorizon => 'الأفق الزمني';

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
  String get routinesModuleFinance => 'المال';

  @override
  String get routinesActiveHeading => 'الروتينات النشطة';

  @override
  String get routinesSearchHint => 'البحث في الروتينات…';

  @override
  String get routinesNoFilterMatch => 'لا توجد روتينات تطابق المرشحات';

  @override
  String get routinesEmptyTitle => 'ليس لديك أي روتين بعد';

  @override
  String get routinesEmptySubtitle =>
      'اختر روتينًا من مكتبة القوالب أو أنشئ روتينك من البداية.';

  @override
  String get routinesBrowseTemplates => 'تصفّح القوالب';

  @override
  String get routinesDeleteDialogTitle => 'هل تريد حذف الروتين؟';

  @override
  String get routinesCancel => 'إلغاء';

  @override
  String get routinesDelete => 'حذف';

  @override
  String get routinesGentleStreakTooltip =>
      'سلسلة مرنة: يُسمَح بتخطّي مرة واحدة';

  @override
  String get routinesCompleteTodayTooltip => 'إكمال اليوم';

  @override
  String get routinesDetailTopBarTitle => 'روتين';

  @override
  String get routinesPillCritical => 'بالغ الأهمية';

  @override
  String get routinesPillGentleStreak => 'سلسلة استمرار مرنة';

  @override
  String get routinesPillStrictStreak => 'سلسلة استمرار صارمة';

  @override
  String get routinesHeatmapSectionLabel => 'آخر 12 أسبوعًا';

  @override
  String get routinesConsistencySectionLabel => 'الاستمرارية · متوسط سبعة أيام';

  @override
  String get routinesEditButton => 'تعديل';

  @override
  String get routinesCompleteTodayButton => 'إكمال اليوم';

  @override
  String get routinesDeleteRoutineButton => 'حذف الروتين';

  @override
  String get routinesTemplateSourceLabel => 'مصدر القالب';

  @override
  String get routinesIdentityLabel => 'الهوية · السبب';

  @override
  String get routinesNotesLabel => 'الملاحظات';

  @override
  String get routinesConsistencyChartEmpty =>
      'سيظهر منحنى استمراريتك هنا بعد إكمال بضعة أيام.';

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
      'حدّث حقول هذا الروتين. يُحفَظ ما أنجزته سابقًا.';

  @override
  String get routinesBuilderNewSubtitle =>
      'أضف روتينك الخاص بدل قالب. كل شيء في شاشة واحدة.';

  @override
  String get routinesBuilderNameLabel => 'الاسم';

  @override
  String get routinesBuilderNameHint => 'مثل تأمل صباحي لعشر دقائق';

  @override
  String get routinesBuilderIdentityLabel => 'الهوية · السبب (اختياري)';

  @override
  String get routinesBuilderIdentityHelp =>
      'أيّ شخص يجعلك هذا الروتين؟ العادات المرتبطة بالهوية تدوم أطول.';

  @override
  String get routinesBuilderIdentityHint =>
      'مثل: أريد أن أكون شخصًا يتمتع بالصحة والانضباط';

  @override
  String get routinesBuilderTrackTypeLabel => 'كيف تتتبّعه؟';

  @override
  String get routinesKindCheckbox => 'علامة إنجاز';

  @override
  String get routinesKindQuantity => 'عدد';

  @override
  String get routinesKindDuration => 'المدة (دقائق)';

  @override
  String get routinesKindTargetByDate => 'بحسب التاريخ';

  @override
  String get routinesKindAvoid => 'إقلاع';

  @override
  String get routinesHealthSourceSteps => 'الخطوات';

  @override
  String get routinesHealthSourceSleep => 'النوم';

  @override
  String get routinesHealthSourceWorkout => 'حصة تمرين';

  @override
  String get routinesModuleLifeChip => 'الحياة';

  @override
  String get routinesWeekdayMon => 'الإثنين';

  @override
  String get routinesWeekdayTue => 'الثلاثاء';

  @override
  String get routinesWeekdayWed => 'الأربعاء';

  @override
  String get routinesWeekdayThu => 'الخميس';

  @override
  String get routinesWeekdayFri => 'الجمعة';

  @override
  String get routinesWeekdaySat => 'السبت';

  @override
  String get routinesWeekdaySun => 'الأحد';

  @override
  String get routinesBuilderNotFoundSnack => 'لم يُعثَر على الروتين';

  @override
  String get routinesBuilderNameRequiredSnack => 'يحتاج الروتين إلى اسم';

  @override
  String get routinesBuilderPickDaySnack => 'اختر يومًا واحدًا على الأقل';

  @override
  String get routinesAvoidExplainer =>
      'روتين الإقلاع: تتجنّب شيئًا لا تريد فعله (الكحول أو الشاشة أو التدخين…). ضع علامة لكل يوم خالٍ منه؛ فتحسب سلسلة الاستمرار «الأيام الخالية».';

  @override
  String get routinesTargetHint3 => 'الهدف (مثل 3)';

  @override
  String get routinesUnitHintGlass => 'الوحدة (مثل كوب)';

  @override
  String get routinesDurationHint20 => 'المدة بالدقائق (مثل 20)';

  @override
  String get routinesTargetHint5 => 'الهدف (مثل 5)';

  @override
  String get routinesUnitHintKg => 'الوحدة (مثل كغ)';

  @override
  String get routinesPickEndDate => 'اختيار تاريخ الانتهاء';

  @override
  String get routinesHealthAutoLabel => 'الإكمال التلقائي من الصحة (اختياري)';

  @override
  String get routinesHealthStepsExplainer =>
      'يضع Apple Health / Health Connect علامة إكمال على هذا الروتين تلقائيًا عندما تتجاوز خطواتك اليومية 7,000. يُطلَب الإذن على الجهاز.';

  @override
  String get routinesHealthSleepExplainer =>
      'يكتمل هذا الروتين تلقائيًا عندما تتجاوز مدة نومك ليلًا ست ساعات (360 دقيقة). يُطلَب الإذن على الجهاز.';

  @override
  String get routinesHealthWorkoutExplainer =>
      'يكتمل هذا الروتين تلقائيًا عند تسجيل تمرين في ذلك اليوم. يُطلَب الإذن على الجهاز.';

  @override
  String get routinesAreaLabel => 'أي مجال؟';

  @override
  String get routinesFrequencyLabel => 'التكرار';

  @override
  String get routinesFreqDailySegment => 'كل يوم';

  @override
  String get routinesFreqSpecificDaysSegment => 'أيام محدّدة';

  @override
  String get routinesDescriptionLabel => 'الوصف (اختياري)';

  @override
  String get routinesDescriptionHint => 'مثل: كل يوم بعد الاستيقاظ مباشرة';

  @override
  String get routinesReminderLabel => 'تذكير';

  @override
  String get routinesReminderNone => 'لا يوجد تذكير (إضافة تذكير)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'تسجّل عادةً في نحو $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'استخدام';

  @override
  String get routinesCriticalLabel => 'روتين بالغ الأهمية';

  @override
  String get routinesCriticalSub =>
      'يمنح تخطّي هذا الروتين اليومَ درجة «نصف مكتمل»';

  @override
  String get routinesGentleStreakLabel => 'سلسلة استمرار مرنة';

  @override
  String get routinesGentleStreakSub =>
      'عند التفعيل: يُسمَح بتخطّي مرة واحدة. عند التعطيل: صارم؛ يعيد تفويت مرة واحدة سلسلة الاستمرار إلى الصفر.';

  @override
  String get routinesSaveChangesButton => 'حفظ التغييرات';

  @override
  String get routinesSaveRoutineButton => 'حفظ الروتين';

  @override
  String get routinesInsightsTopBar => 'الرؤى';

  @override
  String get routinesInsightsEmpty =>
      'لا توجد روتينات بعد. ستظهر الرؤى هنا بعد إضافة بضعة روتينات وإكمالها.';

  @override
  String get routinesInsightsHeading => 'رؤى الروتينات';

  @override
  String get routinesStatActive => 'الروتينات النشطة';

  @override
  String get routinesStatTotalCompletions => 'إجمالي مرات الإكمال';

  @override
  String get routinesStatLast30 => 'آخر 30 يومًا';

  @override
  String get routinesStatConsistency => 'الاستمرارية';

  @override
  String get routinesInsightMostConsistent => 'الأكثر انتظامًا';

  @override
  String get routinesInsightStrongestWeekday => 'يومك الأقوى';

  @override
  String get routinesModuleBreakdownLabel => 'التفصيل بحسب الوحدة';

  @override
  String get routinesHealthSectionLabel => 'الصحة';

  @override
  String get routinesHealthSyncDescription =>
      'يقرأ بيانات الخطوات والنوم والتمارين من Apple Health / Health Connect ويكمل الروتينات المطابقة تلقائيًا. يُطلَب الإذن على الجهاز.';

  @override
  String get routinesHealthSyncFailed =>
      'تعذّرت قراءة البيانات الصحية — يلزم إذن على الجهاز.';

  @override
  String get routinesHealthSyncNoMatch =>
      'لم يُعثَر على بيانات صحية مطابقة للإكمال.';

  @override
  String get routinesHealthSyncBusy => 'جارٍ المزامنة…';

  @override
  String get routinesHealthSyncButton => 'المزامنة مع البيانات الصحية';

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
  String get routinesTodayEmptyTitle => 'ليس لديك أي روتين بعد';

  @override
  String get routinesTodayEmptySubtitle =>
      'اختر من مكتبة القوالب أو أنشئ روتينك الخاص';

  @override
  String get routinesTodayGentleStreakTooltip => 'سلسلة استمرار مرنة';

  @override
  String get routinesTodayCompleteTooltip => 'إكمال';

  @override
  String get routinesMonthJan => 'يناير';

  @override
  String get routinesMonthFeb => 'فبراير';

  @override
  String get routinesMonthMar => 'مارس';

  @override
  String get routinesMonthApr => 'أبريل';

  @override
  String get routinesMonthMay => 'مايو';

  @override
  String get routinesMonthJun => 'يونيو';

  @override
  String get routinesMonthJul => 'يوليو';

  @override
  String get routinesMonthAug => 'أغسطس';

  @override
  String get routinesMonthSep => 'سبتمبر';

  @override
  String get routinesMonthOct => 'أكتوبر';

  @override
  String get routinesMonthNov => 'نوفمبر';

  @override
  String get routinesMonthDec => 'ديسمبر';

  @override
  String get settingsTopBarTitle => 'الإعدادات';

  @override
  String get settingsHeroTitle => 'أنا.';

  @override
  String get settingsSectionProfile => 'الملف الشخصي';

  @override
  String get settingsRowIdentityTitle => 'هويتك';

  @override
  String get settingsRowIdentitySub => 'قياسات الجسم والأهداف وموعد النوم';

  @override
  String get settingsRowArchivedCategoriesTitle => 'الفئات المؤرشفة';

  @override
  String get settingsRowArchivedCategoriesSub => 'اعرض ما أرشفته واستعِده';

  @override
  String get settingsRowMentorPersonaTitle => 'شخصية المرشد';

  @override
  String get settingsRowMentorPersonaSub => 'اختر نبرة تدريب الذكاء الاصطناعي';

  @override
  String get settingsRowAiMemoryTitle => 'ذاكرة الذكاء الاصطناعي';

  @override
  String get settingsRowAiMemorySub =>
      'المعلومات التي يتذكّرها الذكاء الاصطناعي عنك';

  @override
  String get settingsRowRoutinesTitle => 'روتيناتي';

  @override
  String get settingsRowRoutinesSub => 'اعرض الروتينات النشطة وأكملها وعدّلها';

  @override
  String get settingsRowInsightsTitle => 'الرؤى';

  @override
  String get settingsRowInsightsSub =>
      'الاستمرارية والروتين الأكثر ثباتًا والتفصيل بحسب الوحدة';

  @override
  String get settingsRowBrainSetupTitle => 'إعداد العقل';

  @override
  String get settingsRowBrainSetupSub =>
      'زوّد العقل بملفك الصحي وشخصيتك الحالية والمنشودة وأهدافك';

  @override
  String get settingsRowBrainInsightsTitle => 'رؤى العقل';

  @override
  String get settingsRowBrainInsightsSub =>
      'أنماط عابرة للمجالات وطرح أسئلة شخصية على العقل';

  @override
  String get settingsRowZReportTitle => 'تقرير Z (يومي)';

  @override
  String get settingsRowZReportSub =>
      'سجّل يومك في العقل كل مساء بالصوت أو النص';

  @override
  String get settingsRowBrainSettingsTitle => 'إعدادات العقل';

  @override
  String get settingsRowBrainSettingsSub => 'الخصوصية وإعادة ضبط العقل';

  @override
  String get settingsRowProgramsTitle => 'البرامج';

  @override
  String get settingsRowProgramsSub =>
      'برامج متعددة الأيام — مثل إعادة ضبط الصباح خلال 21 يومًا';

  @override
  String get settingsSectionFinance => 'المال';

  @override
  String get settingsRowCategoryRulesTitle => 'قواعد التصنيف التلقائي';

  @override
  String get settingsRowCategoryRulesSub => 'إسناد المتجر إلى الفئة';

  @override
  String get settingsRowSubscriptionsTitle => 'الاشتراكات';

  @override
  String get settingsRowSubscriptionsSub =>
      'تتبّع الاشتراكات النشطة وغير المستخدمة';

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
  String get settingsSignOutDialogTitle => 'هل تريد تسجيل الخروج؟';

  @override
  String get settingsSignOutDialogBody =>
      'تبقى بياناتك المحلية على هذا الجهاز. تتوقف المزامنة السحابية مؤقتًا حتى تسجّل الدخول مجددًا.';

  @override
  String get settingsSignedOutSnack => 'تم تسجيل الخروج.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'تم تسجيل الخروج على هذا الجهاز. تعذّر تأكيد إبطال جلسة الخادم.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      'تعذّر حذف بيانات اعتماد المزوّد. حاول تسجيل الخروج مجددًا.';

  @override
  String get settingsRowPlansTitle => 'الخطط / الترقية';

  @override
  String get settingsRowPlansSub => 'مجاني / Premium — خيارات المتجر';

  @override
  String get settingsSectionData => 'البيانات';

  @override
  String get settingsRowCategoriesTitle => 'الفئات';

  @override
  String get settingsRowCategoriesSub => 'فئات التتبّع النشطة والمؤرشفة';

  @override
  String get settingsRowTrackersTitle => 'قياسات مخصّصة';

  @override
  String get settingsRowTrackersSub => 'تتبّع ما تشاء بمقاييسك اليومية الخاصة';

  @override
  String get settingsRowTemplateLibraryTitle => 'مكتبة القوالب';

  @override
  String get settingsRowTemplateLibrarySub =>
      'أكثر من 60 خطة جاهزة · التدريب والتغذية والمال والعادات';

  @override
  String get settingsRowSyncNowTitle => 'المزامنة الآن';

  @override
  String get settingsRowSyncNowSub => 'مزامنة يدوية مع السحابة';

  @override
  String get settingsSyncStartedSnack => 'بدأت المزامنة.';

  @override
  String get settingsSyncDoneSnack => 'اكتملت المزامنة — بياناتك محدّثة.';

  @override
  String get settingsSyncHeldSub => 'بعض السجلات معلّقة — اضغط للمراجعة';

  @override
  String get settingsSyncHeldDialogTitle => 'سجلات معلّقة';

  @override
  String get settingsSyncHeldDialogBody =>
      'ظل هذا الجهاز دون اتصال لأكثر من 30 يومًا، لذلك لم يتم رفع بعض السجلات التي لم تعد موجودة على الخادم — ربما حذفها جهاز آخر. تحفظ إعادة المزامنة نسخة احتياطية على هذا الجهاز أولًا، ثم تحمّل الحالة الكاملة من الخادم (الخادم هو المرجع وتبقى السجلات المحذوفة محذوفة)، وتعيد إرسال تغييراتك غير المرسلة. تُهمل التغييرات على السجلات المحذوفة في مكان آخر.';

  @override
  String get settingsSyncResyncAction => 'إعادة المزامنة';

  @override
  String settingsSyncResyncDone(int requeued, int discarded) {
    String _temp0 = intl.Intl.pluralLogic(
      requeued,
      locale: localeName,
      other: '$requeued',
      many: '$requeued',
      few: '$requeued',
      two: '$requeued',
      one: '$requeued',
      zero: '$requeued',
    );
    String _temp1 = intl.Intl.pluralLogic(
      discarded,
      locale: localeName,
      other: '$discarded',
      many: '$discarded',
      few: '$discarded',
      two: '$discarded',
      one: '$discarded',
      zero: '$discarded',
    );
    return 'اكتملت إعادة المزامنة. التغييرات التي أُعيد إرسالها: $_temp0، والتغييرات التي أُهملت لأن السجل حُذف في مكان آخر: $_temp1. تبقى نسخة احتياطية على هذا الجهاز.';
  }

  @override
  String get syncBackupsTitle => 'نسخ المزامنة الاحتياطية';

  @override
  String get syncBackupsIntro =>
      'قبل كل إعادة مزامنة تُحفظ على هذا الجهاز التغييرات غير المرسلة والسجلات المعلّقة. تعيدها الاستعادة وترسلها من جديد، وتبقى النسخة الاحتياطية.';

  @override
  String get syncBackupsEmpty =>
      'لا توجد نسخ احتياطية بعد. ستظهر هنا أول نسخة عند أول إعادة مزامنة.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '$when · السجلات: $_temp0';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count أخرى';
  }

  @override
  String get syncBackupsRestoreAction => 'استعادة';

  @override
  String syncBackupsRestored(int restored, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored',
      many: '$restored',
      few: '$restored',
      two: '$restored',
      one: '$restored',
      zero: '$restored',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped',
      many: '$skipped',
      few: '$skipped',
      two: '$skipped',
      one: '$skipped',
      zero: '$skipped',
    );
    return 'السجلات المستعادة: $_temp0، والسجلات التي تم تخطيها: $_temp1 (محذوفة نهائيًا أو بلا قياسها).';
  }

  @override
  String get syncBackupsConfirmBody =>
      'ستؤدي الاستعادة إلى استبدال النسخة الحالية من هذه السجلات على هذا الجهاز، وبعد المزامنة على أجهزتك الأخرى. هل تتابع؟';

  @override
  String get settingsSyncBackupsRowTitle => 'نسخ المزامنة الاحتياطية';

  @override
  String get settingsSyncBackupsRowSub => 'سجلات حُفظت قبل إعادة المزامنة';

  @override
  String get settingsSyncQuotaSnack =>
      'مساحة التخزين السحابي ممتلئة. تبقى السجلات الجديدة والتغييرات الأطول على هذا الجهاز فقط. لتوفير مساحة، احذف الفئات نهائيًا من مركز الأرشيف. وتستمر التغييرات من أجهزتك الأخرى في الوصول.';

  @override
  String get settingsSyncTooLargeSnack =>
      'أحد السجلات أكبر من أن تتم مزامنته. يبقى على هذا الجهاز ولا يعيق السجلات الأخرى.';

  @override
  String get settingsSyncQuotaRowSub =>
      'التخزين السحابي ممتلئ: السجلات الجديدة تبقى على هذا الجهاز';

  @override
  String get settingsSyncPausedSub =>
      'المزامنة متوقفة مؤقتًا من جهتنا. بياناتك آمنة على هذا الجهاز';

  @override
  String get settingsSyncPausedSnack =>
      'المزامنة متوقفة مؤقتًا من جهتنا لبعض الوقت. بياناتك آمنة على هذا الجهاز ولم يُفقد شيء. ستستأنف تلقائيًا لاحقًا.';

  @override
  String get syncReviewTitle => 'تغيّر على جهازين';

  @override
  String syncReviewRowSub(int count) {
    return 'للاطلاع: $count';
  }

  @override
  String get syncReviewIntro =>
      'غيّر جهازان من أجهزتك السجل نفسه، أو تعذّر على هذا الجهاز قراءة نسخته. النسخة المعتمدة تظهر أولاً. وتبقى الأخرى هنا ثم تُزال بعد 30 يومًا من اطّلاعك عليها.';

  @override
  String get syncReviewClock =>
      'ساعات الأجهزة هي التي تحدد الأحدث. إذا كانت إحداها خاطئة فقد تُعتمد النسخة الخطأ.';

  @override
  String get syncReviewSeenBefore => 'سبق الاطلاع عليها';

  @override
  String get syncReviewMore =>
      'تختلف النسختان أيضًا في شيء لا يظهر هنا، مثل الأيقونة أو اللون أو التكرار.';

  @override
  String get syncReviewEmpty => 'لا يوجد ما تطّلع عليه.';

  @override
  String get syncReviewCounts => 'هذه النسخة معتمدة';

  @override
  String get syncReviewOther => 'هذه النسخة غير معتمدة';

  @override
  String get syncReviewThisDevice => 'هذا الجهاز';

  @override
  String get syncReviewOtherDevice => 'جهاز آخر';

  @override
  String get syncReviewDeleted => 'محذوف';

  @override
  String get syncReviewSeen => 'اطّلعت عليه';

  @override
  String syncReviewDropped(int count) {
    return 'نسخ أقدم لم تعد موجودة لأن القائمة امتلأت: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return 'محفوظة بإصدار أحدث من LifeOS: $count. حدّث التطبيق لرؤيتها.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return 'تعذّرت قراءتها: $count. تبقى على الخادم وسنحاول مجددًا.';
  }

  @override
  String get syncRefusedNotYours => 'لم تُعرض سجلات تخص حسابًا آخر.';

  @override
  String get syncUpdateAppSnack =>
      'اكتملت المزامنة. تحتاج بعض السجلات إلى إصدار أحدث من LifeOS: حدّث التطبيق.';

  @override
  String get settingsRowExportTitle => 'تصدير';

  @override
  String get settingsRowExportSub => 'تنزيل JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => 'تقرير الطبيب (PDF)';

  @override
  String get settingsRowDoctorReportSub =>
      'شارك ملخّصًا واضحًا لبياناتك الصحية';

  @override
  String get doctorReportPeriodTitle => 'فترة التقرير';

  @override
  String get doctorReportPeriod7 => 'آخر سبعة أيام';

  @override
  String get doctorReportPeriod30 => 'آخر 30 يومًا';

  @override
  String get doctorReportPeriod90 => 'آخر 90 يومًا';

  @override
  String get doctorReportNote =>
      'يُنشأ ملف PDF باللغة الإنجليزية لتسهيل مشاركته مع المختصين الصحيين. لا تغادر بياناتك جهازك إلا إذا اخترت مشاركتها.';

  @override
  String get doctorReportGenerate => 'إنشاء ومشاركة';

  @override
  String get settingsRowBackupTitle => 'نسخة احتياطية';

  @override
  String get settingsRowBackupSub => 'نسخة احتياطية محلية جزئية';

  @override
  String get settingsRowArchiveTitle => 'الأرشيف';

  @override
  String get settingsRowArchiveSub => 'جميع التقارير الشهرية';

  @override
  String get settingsSectionDiagnostics => 'التشخيصات';

  @override
  String get settingsRowDiagnosticsTitle => 'التشخيصات';

  @override
  String get settingsRowDiagnosticsSub =>
      'سجلات التطبيق التقنية وتقارير الأعطال';

  @override
  String get settingsRowHealthLogsTitle => 'سجلات التطبيق التقنية';

  @override
  String get settingsRowHealthLogsSub => 'سجل تقني تفصيلي للتطبيق';

  @override
  String get settingsRowPrivacyTitle => 'الخصوصية';

  @override
  String get settingsRowPrivacySub =>
      'التحكم في البيانات وتقارير الأعطال الاختيارية';

  @override
  String get settingsRowPrivacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get settingsRowPrivacyPolicySub => 'استخدام البيانات وGDPR وKVKK';

  @override
  String get settingsRowTermsTitle => 'شروط الاستخدام';

  @override
  String get settingsRowTermsSub => 'شروط الخدمة وقواعد الاشتراك';

  @override
  String get settingsSectionAccountActions => 'إجراءات الحساب';

  @override
  String get settingsRowDeleteAccountTitle => 'حذف حسابي نهائيًا';

  @override
  String get settingsRowDeleteAccountSub =>
      'يطلب الحذف عبر الإنترنت ويمسح بيانات هذا الحساب على هذا الجهاز.';

  @override
  String get settingsAppFooter =>
      'LifeOS · نظام تشغيل شخصي للحياة، يعمل محليًا أولًا.';

  @override
  String get settingsDeleteDialogTitle => 'حذف الحساب';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => 'إذا حذفت حسابك، سيحدث ما يلي:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• يطلب التطبيق من خادمنا حذف حسابك على الإنترنت وسجلاتك المتزامنة. ولا يمسح بيانات هذا الحساب على هذا الجهاز إلا بعد أن يؤكد الخادم الحذف؛ وتبقى منطقة الضيف والحسابات الأخرى على هذا الهاتف. وإذا لم تكن لأي شخص آخر بيانات على الهاتف، يُمسح كل ما عليه ويبدأ التطبيق من الإعداد من جديد. إذا لم يتمكن التطبيق من التحقق من ذلك، فإنه يمسح بيانات هذا الحساب فقط. وتبقى ملفات الإصدارات السابقة من التطبيق التي لا تخص أي حساب ما دام شخص آخر يستخدم الهاتف. إذا فشل الحذف أو تعذّر تأكيده، فلا يُمسح أي سجل على هذا الجهاز (تُزال أولًا المفاتيح التي أدخلتها بنفسك لخدمات البيانات الخارجية)؛ وسترى ما بقي ويمكنك المحاولة مرة أخرى.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• إذا كان لديك اشتراك نشط، فعليك إلغاؤه أيضًا بشكل منفصل في App Store/Play.';

  @override
  String get settingsDeleteDialogBulletIrreversible =>
      '• لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get settingsDeleteConfirmPrompt => 'للتأكيد، اكتب «DELETE» أدناه:';

  @override
  String get settingsCancelButton => 'إلغاء';

  @override
  String get settingsDeleteAccountButton => 'حذف حسابي';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle =>
      'لم يُؤكَّد حذف الحساب عبر الإنترنت';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'تم مسح البيانات على هذا الجهاز. تعذّر تأكيد حذف حسابك عبر الإنترنت وبياناتك السحابية؛ وقد تكون ما زالت موجودة. سجّل الدخول مجددًا لطلب الحذف، أو تواصل مع الدعم باستخدام التفاصيل الواردة في سياسة الخصوصية.';

  @override
  String get settingsAccountDeletedSnack =>
      'تم حذف حسابك. جارٍ تسجيل الخروج...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'تعذّر حذف الحساب: $error';
  }

  @override
  String get settingsDialogDismissButton => 'إغلاق';

  @override
  String get settingsDialogConfirmButton => 'حسنًا';

  @override
  String get settingsDomainFinance => 'المال';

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
  String get settingsMemoryHero => 'ما يتذكّره الذكاء الاصطناعي.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد المعلومات المحفوظة: $_temp0';
  }

  @override
  String get settingsMemoryComposerHint => 'إضافة معلومة جديدة...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      'تعذّر تأكيد الحفظ. لم نمسح ما أدخلته.';

  @override
  String get settingsMemoryDeleteUnconfirmed => 'تعذّر تأكيد الحذف.';

  @override
  String get settingsMemoryAddPreviewNoAi => 'سأحفظ النص كما كتبته، دون فئة.';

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
    return 'المال · $count';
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
      'هذه ملاحظاتك المحفوظة. يمكنك إضافتها أو حذفها هنا.';

  @override
  String get settingsMemoryCategoriesTitle => 'ما يمكن للذاكرة أن تتعلّمه';

  @override
  String get settingsMemoryCategoriesSub =>
      'تتعلّم من السجلات التي أكّدتها. إيقاف فئة يحذف ما تعلّمته منها.';

  @override
  String get settingsMemoryCategoryRelationships => 'العلاقات';

  @override
  String get settingsMemoryLearning => 'التعلّم من سجلاتي';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'لم تُجب بعد: لا يُتعلَّم منها شيء حتى تشغّلها.';

  @override
  String get settingsMemoryReset => 'إعادة ضبط الذاكرة';

  @override
  String get settingsMemoryResetConfirm =>
      'هل تريد نسيان كل ما في الذاكرة؟ لن تعود الأنماط المتعلَّمة من تلقاء نفسها.';

  @override
  String get settingsMemoryDerivedMeta =>
      'تعلّمته من سجلاتك · يُحذف إذا حُذفت تلك السجلات';

  @override
  String get mentorNoticeTitle => 'مرشدك';

  @override
  String get mentorNoticeBody =>
      'توجد ملاحظة مستخلصة من سجلاتك. افتح التطبيق وانظر في قسم «رؤى».';

  @override
  String get settingsMentorNoticeTitle => 'تنبيه المرشد';

  @override
  String get settingsMentorNoticeSub =>
      'تنبيه قصير عند وجود ملاحظة مستخلصة من سجلاتك المؤكدة. تقرأ الملاحظة ومصدرها في التطبيق. لا يُرسل شيء إن لم يوجد ما تستند إليه. إذا اخترت «يوميًا» وكان لديك تذكير روتين، فإنه يصل ضمنه بدلاً من أن يصل منفصلاً.';

  @override
  String get settingsMentorNoticeDaily => 'يوميًا';

  @override
  String get settingsMentorNoticeWeekly => 'أسبوعيًا';

  @override
  String get settingsMentorNoticeOff => 'متوقف';

  @override
  String get mentorAskSectionLabel => 'اسأل سجلاتك';

  @override
  String get mentorAskHelper =>
      'الإجابات من السجلات التي أكدتها فقط، مع المصدر أسفلها. تعمل دون اتصال.';

  @override
  String get mentorAskHint => 'مثال: كيف حال نومي؟';

  @override
  String get mentorAskButton => 'اسأل';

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
      two: '$recentDays',
      one: '$recentDays',
      zero: '$recentDays',
    );
    String _temp1 = intl.Intl.pluralLogic(
      baselineDays,
      locale: localeName,
      other: '$baselineDays',
      many: '$baselineDays',
      few: '$baselineDays',
      two: '$baselineDays',
      one: '$baselineDays',
      zero: '$baselineDays',
    );
    return '$label: المتوسط $recent في آخر 7 أيام (عدد الأيام: $_temp0)، و$baseline في الثلاثين يومًا السابقة (عدد الأيام: $_temp1).';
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
      two: '$recentDays',
      one: '$recentDays',
      zero: '$recentDays',
    );
    return '$label: المتوسط $recent في آخر 7 أيام (عدد الأيام: $_temp0)؛ لا توجد بيانات سابقة للمقارنة.';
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
      two: '$baselineDays',
      one: '$baselineDays',
      zero: '$baselineDays',
    );
    return '$label: لا سجلات في آخر 7 أيام؛ المتوسط $baseline في الثلاثين يومًا السابقة (عدد الأيام: $_temp0).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: لا سجلات في آخر 37 يومًا.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'المصدر: سجلاتك (عدد الأيام: $_temp0). النمط ليس سببًا.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'لم أستطع ربط السؤال بسجلاتك. لديك سجلات في: $list.';
  }

  @override
  String get mentorAnswerNoRecords => 'لا توجد سجلات بعد للإجابة.';

  @override
  String get peopleSuggestLabel => 'اربط ببطاقة شخص (اختياري)';

  @override
  String get peopleTitle => 'الأشخاص';

  @override
  String get peopleSettingsSub => 'بطاقات الأشخاص، على هذا الجهاز فقط';

  @override
  String get peopleIntro =>
      'عندما تكتب عن شخص ما، يمكنك ربطه ببطاقة في شاشة التأكيد. تبقى البطاقات على هذا الجهاز ولا تُرسل أبداً.';

  @override
  String get peopleEmpty => 'لا توجد بطاقات أشخاص بعد.';

  @override
  String get peopleOff =>
      'العلاقات معطّلة في إعدادات الذاكرة، لذا البطاقات مخفية ولا تُقترح أسماء.';

  @override
  String peopleMentionCount(int count) {
    return 'الإشارات: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return 'الأخيرة: $date';
  }

  @override
  String get peopleDeleteTitle => 'حذف هذه البطاقة؟';

  @override
  String get peopleDeleteBody => 'تُزال البطاقة وروابطها. تبقى ملاحظاتك.';

  @override
  String get relatedRecordsTitle => 'سجلات ذات صلة';

  @override
  String onThisDayTitle(String date) {
    return 'قبل عام في مثل هذا اليوم · $date';
  }

  @override
  String get onThisDaySource => 'المصدر: سجلاتك المؤكدة من ذلك اليوم.';

  @override
  String get onThisDayShowFeelings => 'إظهار حالتي المزاجية في ذلك اليوم';

  @override
  String memoryAddedLine(String sentence) {
    return 'أُضيف إلى الذاكرة: $sentence';
  }

  @override
  String get memoryAddedUndo => 'تراجع';

  @override
  String memoryProposalLine(String sentence) {
    return 'هل تحتفظ بهذا في الذاكرة؟ $sentence';
  }

  @override
  String get memoryProposalKeep => 'احتفظ';

  @override
  String get memoryProposalNo => 'لا';

  @override
  String get memoryFactPending => 'مقترح، ليس في الذاكرة حتى تحتفظ به';

  @override
  String get memoryFactUnsupported => 'لم تعد الأرقام تدعم هذا · غير مستخدم';

  @override
  String get memoryFactKept => 'مستفاد من سجلاتك · في الذاكرة، ويمكنك حذفه هنا';

  @override
  String get memoryChatKnowsNothing => 'لم أتعلم عنك شيئًا بعد.';

  @override
  String get memoryChatKnows => 'هذا ما أعرفه عنك:';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'هل أنسى هذا؟ «$fact»';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return 'هل أغيّر «$fact» إلى «$words»؟';
  }

  @override
  String get memoryChatChoose => 'هناك عدة أشياء مطابقة. أيها تقصد؟';

  @override
  String get memoryChatDone => 'تم. يظهر التغيير في شاشة الذاكرة.';

  @override
  String get memoryChatNotFound =>
      'لا شيء مما أعرفه يطابق هذه الكلمات. لم يتغير شيء.';

  @override
  String get memoryChatFailed => 'تعذّر الحفظ. لم يتغير شيء.';

  @override
  String get memoryChatUnchanged => 'حسنًا، لم يتغير شيء.';

  @override
  String get memoryChatForget => 'انسَ';

  @override
  String get memoryChatChange => 'غيّر';

  @override
  String get settingsMentorSaveButton => 'اختيار أسلوب';

  @override
  String get settingsMentorSectionLabel => 'شخصية المرشد';

  @override
  String get settingsMentorIntroQuote =>
      'اختر نبرة. توضّح الأمثلة أدناه كل أسلوب.';

  @override
  String get settingsMentorPersonaCalmName => 'المدرّب الهادئ';

  @override
  String get settingsMentorPersonaToughName => 'المدرّب الحازم';

  @override
  String get settingsMentorPersonaStoicName => 'الحكيم الرواقي';

  @override
  String get settingsMentorFooter =>
      'اضغط أسلوبًا لاختياره. يمكنك تغيير اختيارك هنا.';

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
  String get settingsProfileFieldWeight => 'الوزن (كغ)';

  @override
  String get settingsProfileGenderMale => 'ذكر';

  @override
  String get settingsProfileGenderFemale => 'أنثى';

  @override
  String get settingsProfileGenderOther => 'آخر';

  @override
  String get settingsProfileFieldBloodType => 'فصيلة الدم';

  @override
  String get settingsProfileFieldChronicDiseases => 'الحالات المزمنة';

  @override
  String get settingsProfileFieldAllergies => 'الحساسية';

  @override
  String get settingsProfileAllergiesHint => 'افصل بينها بفواصل';

  @override
  String get settingsProfileSectionGoals => 'الأهداف';

  @override
  String get settingsProfileGoalDailyCalories => 'السعرات اليومية';

  @override
  String get settingsProfileGoalDailyWater => 'الماء اليومي';

  @override
  String get settingsProfileGoalSleep => 'هدف النوم';

  @override
  String get settingsProfileGoalWeeklyExercise => 'التمرين الأسبوعي';

  @override
  String get settingsProfileGoalMonthlySavings => 'الادخار الشهري';

  @override
  String get settingsProfileGoalYearlyReading => 'القراءة السنوية';

  @override
  String get settingsProfileUnitHours => 'ساعات';

  @override
  String get settingsProfileUnitDays => 'أيام';

  @override
  String get settingsProfileUnitBooks => 'كتب';

  @override
  String get settingsProfileSectionPreferences => 'التفضيلات';

  @override
  String get settingsProfileFieldLanguage => 'اللغة';

  @override
  String get settingsProfileFieldTheme => 'المظهر';

  @override
  String get settingsProfileUpdateButton => 'تحديث الملف الشخصي';

  @override
  String get settingsProfileUpdatedSnack => 'تم تحديث الملف الشخصي';

  @override
  String get todayDomainFinance => 'المال';

  @override
  String get todayDomainEducation => 'التعليم';

  @override
  String get todayDomainLife => 'الحياة';

  @override
  String get todayDomainVehicle => 'المركبة';

  @override
  String get todayGreetingMorning => 'صباح الخير';

  @override
  String get todayGreetingAfternoon => 'نهارك سعيد';

  @override
  String get todayGreetingEvening => 'مساء الخير';

  @override
  String get todayGreetingNight => 'تصبح على خير';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'الأيام: $_temp0';
  }

  @override
  String get todaySectionQuickAdd => 'إضافة سريعة';

  @override
  String get todayQuickChipWeight => '+ وزن';

  @override
  String get todayQuickChipMeal => '+ وجبة';

  @override
  String get todayQuickChipTransaction => '+ معاملة';

  @override
  String get todayQuickChipPomodoro => '+ بومودورو';

  @override
  String get todayQuickChipMood => '+ مزاج';

  @override
  String get todayQuickChipKm => '+ كم';

  @override
  String get todaySectionJournal => 'اليوميات';

  @override
  String get todayJournalHint => 'بماذا تفكّر اليوم؟';

  @override
  String get todayJournalSave => 'حفظ ←';

  @override
  String get todayJournalDefaultTitle => 'اليوميات';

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
  String get todayWeekdayShortMon => 'الإثنين';

  @override
  String get todayWeekdayShortTue => 'الثلاثاء';

  @override
  String get todayWeekdayShortWed => 'الأربعاء';

  @override
  String get todayWeekdayShortThu => 'الخميس';

  @override
  String get todayWeekdayShortFri => 'الجمعة';

  @override
  String get todayWeekdayShortSat => 'السبت';

  @override
  String get todayWeekdayShortSun => 'الأحد';

  @override
  String get todayTabToday => 'اليوم';

  @override
  String get todayTabAreas => 'اكتشف';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجال',
      many: '$count مجالًا',
      few: '$count مجالات',
      two: 'مجالان ($count)',
      one: 'مجال واحد',
      zero: '$count مجال',
    );
    return '$_temp0';
  }

  @override
  String get discoverAskInChat => 'اسأل في المحادثة';

  @override
  String get discoverNotMedical => 'هذه ليست نصيحة طبية.';

  @override
  String get discoverNotInvestment => 'هذه ليست نصيحة استثمارية.';

  @override
  String get discoverLensesTitle => 'عدسات الاكتشاف';

  @override
  String get discoverLensEducationWorkTitle => 'التعليم والعمل';

  @override
  String get discoverLensLifeQuestion => 'الأهداف والروتين والتواريخ المهمة';

  @override
  String get discoverLensFinanceQuestion =>
      'إلى أين يذهب مالك خلال الأيام الثلاثين القادمة؟';

  @override
  String get discoverLensHealthQuestion => 'إشارات الصحة التي تفعّلها فقط';

  @override
  String get discoverLensEducationWorkQuestion => 'خطة تركيزك وتعلمك';

  @override
  String get discoverLensAssetsQuestion => 'الضمانات ووثائق التأمين والصيانة';

  @override
  String get todayTabInsights => 'الرؤى';

  @override
  String get todayTabMe => 'أنا';

  @override
  String get todayHowComputedHeader => 'كيفية الحساب';

  @override
  String get todaySleepTitle => 'النوم';

  @override
  String get todaySleepManualEntryHeader => 'إدخال النوم يدويًا';

  @override
  String get todaySleepBedtime => 'موعد النوم';

  @override
  String get todaySleepWaketime => 'وقت الاستيقاظ';

  @override
  String get todaySleepSol => 'الاستغراق في النوم (SOL)';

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
  String get todaySectionLast7Days => 'آخر سبعة أيام';

  @override
  String get todayStressTitle => 'التوتر';

  @override
  String get todayStressFactorBreakdownHeader => 'تفصيل العوامل';

  @override
  String get todayStressManualInputsHeader => 'مدخلات يدوية (اختياري)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ملّي ثانية)';

  @override
  String get todayStressInputRestingHr => 'النبض في الراحة (نبضة/دقيقة)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0–100)';

  @override
  String get todayStressSave => 'حفظ درجة التوتر';

  @override
  String get todayStressFactorDefaultSuffix => ' (افتراضي)';

  @override
  String get todayDietTitle => 'التغذية';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return 'المتبقّي $kcal سعرة حرارية';
  }

  @override
  String get todayDietCustomFoodHeader => 'إضافة طعام مخصّص';

  @override
  String get todayDietFoodNameHint => 'اسم الطعام';

  @override
  String get todayAddButton => 'إضافة';

  @override
  String get todayHydrationGoalTitle => 'هدف الماء اليومي';

  @override
  String get todayHydrationTitle => 'الترطيب';

  @override
  String get todaySectionQuickAddShort => 'إضافة سريعة';

  @override
  String get todayHydrationCustomMlHint => 'كمية مخصّصة بالمل';

  @override
  String get todayHydrationTodaysLogHeader => 'سجل اليوم';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => 'لا توجد سجلات بعد.';

  @override
  String get todayMedsTitle => 'الأدوية والمكمّلات';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return 'تم تناول $taken / $total';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return 'المتبقّي: $count';
  }

  @override
  String get todayMedsGroupMeds => 'الأدوية';

  @override
  String get todayMedsGroupSupplements => 'المكمّلات';

  @override
  String todayMedsMissingHeader(Object count) {
    return 'ما فات اليوم ($count)';
  }

  @override
  String get todayMedsTaken => 'تم تناوله';

  @override
  String get todayMedsTapToTake => 'اضغط لتسجيل التناول';

  @override
  String get todayMoodTitle => 'تتبّع المزاج';

  @override
  String get todayMoodEnergyLevel => 'مستوى الطاقة';

  @override
  String get todayMoodAnxietyLevel => 'مستوى القلق';

  @override
  String get todayMoodEmotionsHeader => 'المشاعر';

  @override
  String get todayMoodStressTriggersHeader => 'مسبّبات التوتر';

  @override
  String get todayMoodGratitudeHeader => 'ما الذي تشعر بالامتنان له اليوم؟';

  @override
  String get todayMoodGratitudeHint => 'ملاحظة امتنانك...';

  @override
  String get todayMoodJournalNoteHeader => 'ملاحظة يومية';

  @override
  String get todayMoodJournalNoteHint => 'كيف كان يومك...';

  @override
  String get todayMoodSelectorHeader => 'كيف تشعر اليوم؟';

  @override
  String get todayMoodLabelVeryBad => 'سيئ جدًا';

  @override
  String get todayMoodLabelBad => 'سيئ';

  @override
  String get todayMoodLabelNormal => 'طبيعي';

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
  String get todayCardioCustomMinutesHint => 'دقائق مخصّصة';

  @override
  String get todaySaveButtonAlt => 'حفظ';

  @override
  String get todayWorkoutTitle => 'حصة تمرين';

  @override
  String get todayWorkoutRestDay => 'يوم راحة — لا يوجد تمرين.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return 'اكتملت $done/$_temp0 من المجموعات';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'المجموعة $number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'التكرارات: $_temp0';
  }

  @override
  String get todayStretchTitle => 'الإطالة وتحسين الحركة';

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
  String get todayLifestyleOutdoorTime => 'الوقت في الهواء الطلق';

  @override
  String get todayLifestyleSocial => 'التفاعل الاجتماعي';

  @override
  String get todayLifestyleSocialSub => 'تواصل ذو معنى';

  @override
  String get todayLifestyleStressLevel => 'مستوى التوتر';

  @override
  String get todayLifestyleStressCalm => 'هادئ';

  @override
  String get todayLifestyleStressMax => 'الحد الأقصى';

  @override
  String get todayLifestyleNotes => 'ملاحظات';

  @override
  String get todayLifestyleNotesHint => 'أي شيء لافت اليوم...';

  @override
  String get todayLifestyleSave => 'حفظ اليوميات';

  @override
  String get todayLifestyleSavedSnack => 'تم حفظ يوميات نمط الحياة';

  @override
  String authResetLinkSent(Object email) {
    return 'إذا كان هناك حساب يستخدم $email، فرابط إعادة الضبط في الطريق إليك.';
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
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount عادة نشطة · أيام التسجيل المتتالية: $streak',
      many: '$habitCount عادة نشطة · أيام التسجيل المتتالية: $streak',
      few: '$habitCount عادات نشطة · أيام التسجيل المتتالية: $streak',
      two: 'عادتان نشطتان · أيام التسجيل المتتالية: $streak',
      one: 'عادة واحدة نشطة · أيام التسجيل المتتالية: $streak',
      zero: 'لا عادات نشطة · أيام التسجيل المتتالية: $streak',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return 'اكتمل اليوم $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      many: '$weeks',
      few: '$weeks',
      two: '$weeks',
      one: '$weeks',
      zero: '$weeks',
    );
    return 'أسابيع متبقية: $_temp0';
  }

  @override
  String lifeQpPriority(Object priority) {
    return 'الأولوية $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return 'هل تريد بالتأكيد حذف الهدف «$title»؟';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · الدورة $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return 'الدورة $cycle/$total';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '«بوتيرتك الحالية — أي بالاستثمار الدوري الفصلي ومعدل ادخار 38٪ — تصل إلى الاستقلال المالي في عمر $age».';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      many: '$years',
      few: '$years',
      two: '$years',
      one: '$years',
      zero: '$years',
    );
    return 'عدد السنوات المتبقية: $_temp0 · معدل سحب آمن 4٪';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return 'بدأ برنامج $title';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'الحياة · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '«كتبتَ هذا في ديسمبر 2025 وقرأته ثلاث مرات خلال الأشهر الأربعة الماضية. ما زال عدد الفقرات دون تغيير: $_temp0».';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return 'سجلات اليوم ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '$value $unit • عدد السجلات: $_temp0';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد السجلات: $_temp0';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return 'القيمة: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد العناصر: $_temp0';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'المدة بالأيام: $_temp0';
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
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return 'اكتمل مسارك في «$programName». الأيام المنجزة: $completed/$_temp0 (انتظام $consistency٪)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      many: '$missedDays',
      few: '$missedDays',
      two: '$missedDays',
      one: '$missedDays',
      zero: '$missedDays',
    );
    return ' · أيام فائتة: $_temp0';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return 'انتهى الأسبوع $week وأنجزت المهمة في كل يوم تقريبًا ($days/7). بدأتَ تعتاد إيقاع «$program»؛ ولا تنسَ كم كان ما أنجزته هذا الأسبوع صعبًا سابقًا. ربما بدا بعيدًا الأسبوع الماضي، لكنه يتحوّل الآن إلى عادة. هذه وتيرة رائعة.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return 'اتخذت الخطوة في $days/7 من أيام الأسبوع $week. يتكيّف جسمك وعقلك؛ لقد تجاوزت النصف، وهذه وتيرة قابلة للاستمرار. ما القاسم المشترك بين الأيام التي لم تتعثر فيها؟ حاول الحفاظ على تلك البيئة الأسبوع المقبل.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$days/7 في الأسبوع $week. هذا ليس قليلًا؛ فهو أفضل من الصفر. لا تقسُ على نفسك بسبب الأيام الفائتة؛ فالمشكلة ليست الكسل، بل غياب محفّز أو زيادة الصعوبة. صغّر خطوة واحدة: جرّب مثلًا ثلاث دقائق بدل عشر. ابدأ الأسبوع المقبل.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return 'انتهى الأسبوع $week. لم تترسّخ العادة بعد، ولا بأس بذلك. يتعثر معظم الناس في البداية ثم ينهضون ويحاولون مجددًا. البرنامج لا يضغط عليك؛ يمكنك البدء من اليوم الأول متى شئت. ما الذي كان ينقص هذا الأسبوع؟ أصلحه ثم عُد إلى البرنامج.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return 'كل يوم في $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '$name · عدد المرات في آخر 30 يومًا: $_temp0';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '✓ الروتينات المكتملة من البيانات الصحية: $_temp0.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ اكتمل «$name» لهذا اليوم';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return 'عدد الروتينات المحفوظة: $_temp0';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · من قالب أو من البداية';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · المعروض $shown';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return 'سيُحذف «$name». لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'تذكير $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ تم تحديث «$name»';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ تم إنشاء الروتين «$name»';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return 'ينتهي: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return 'الهدف: $target · ماذا فعلت اليوم؟';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصميم من الخبراء',
      many: '$count تصميمًا من الخبراء',
      few: '$count تصاميم من الخبراء',
      two: 'تصميمان من الخبراء ($count)',
      one: 'تصميم خبراء واحد',
      zero: '$count تصميم من الخبراء',
    );
    return '$_temp0 · اختر ← خصّص ← استخدم';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد القوالب: $_temp0';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد الخطوات: $_temp0';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · قالب';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد العناصر: $_temp0';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return 'تخصيص «$title» قريبًا';
  }

  @override
  String templatesNoResults(Object query) {
    return 'لا توجد نتائج لـ «$query»';
  }

  @override
  String get authErrorEmailPasswordRequired =>
      '«البريد الإلكتروني وكلمة المرور مطلوبان».';

  @override
  String get authErrorPasswordPolicy =>
      '«كلمة المرور لا تستوفي متطلبات الأمان».';

  @override
  String get authConfirmEmailNotice =>
      '«تحقّق من بريدك الإلكتروني لتأكيد حسابك».';

  @override
  String get authErrorCredentialsMismatch =>
      '«البريد الإلكتروني أو كلمة المرور غير مطابق. هل تريد المحاولة مجددًا؟»';

  @override
  String get authForgotPasswordTitle => 'إعادة ضبط كلمة المرور';

  @override
  String get authForgotPasswordBody =>
      'سيُرسَل رابط إعادة الضبط إلى عنوان بريدك الإلكتروني.';

  @override
  String get authEmailHint => 'البريد الإلكتروني';

  @override
  String get authCancel => 'إلغاء';

  @override
  String get authSend => 'إرسال';

  @override
  String get authErrorValidEmailRequired => '«يلزم بريد إلكتروني صالح».';

  @override
  String get authWelcomeTitle => 'مرحبًا بك في\nLifeOS.';

  @override
  String get authWelcomeSubtitle => '«بياناتك ملكك».';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authForgotPasswordLink => 'نسيت كلمة المرور';

  @override
  String get authPasswordMinHint => 'ثمانية محارف على الأقل';

  @override
  String get authPasswordRuleMinLength => '8 أحرف على الأقل';

  @override
  String get authPasswordRuleUppercase => 'حرف كبير واحد على الأقل';

  @override
  String get authPasswordRuleLowercase => 'حرف صغير واحد على الأقل';

  @override
  String get authPasswordRuleDigit => 'رقم واحد على الأقل';

  @override
  String get authPasswordRuleSpecial => 'رمز خاص واحد على الأقل (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'قد يكون هناك حساب بهذا البريد الإلكتروني بالفعل. جرّب تسجيل الدخول أو إعادة تعيين كلمة المرور.';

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
  String get routinesDeleteConfirmTitle => 'هل تريد حذف الروتين؟';

  @override
  String get routinesDeleteCancel => 'إلغاء';

  @override
  String get routinesDeleteConfirmButton => 'حذف';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ اكتمل «$name» اليوم';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return 'تم حذف «$name»';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ اكتمل «$name»';
  }

  @override
  String get routineReminderChannelName => 'تذكيرات الروتينات';

  @override
  String get routineReminderChannelDesc => 'تذكيرات يومية بروتيناتك';

  @override
  String get routineReminderTitle => 'حان وقت الروتين';

  @override
  String get routineReminderBodyCalm =>
      'تذكير لطيف: روتينك بانتظارك — متى كنت مستعدًا.';

  @override
  String get routineReminderBodyTough => 'لا أعذار. أنجز روتين اليوم — الآن.';

  @override
  String get routineReminderBodyStoic =>
      'هذا الروتين ضمن قدرتك على التحكم؛ اعتنِ به.';

  @override
  String get routineReminderActionDone => 'تم';

  @override
  String get logEditTopBarLabel => 'السجل · تعديل';

  @override
  String get logEditTitle => 'تفقّد يومي';

  @override
  String get logEditSearchHint => 'البحث عن فئة';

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
  String get financeSubsRoleTagFinance => 'المال';

  @override
  String get financeSubsSectionActive => 'نشط · 5';

  @override
  String get financeSubsSectionUnused => 'غير مستخدم · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'إعداد الحياة';

  @override
  String get onboardingFlowSkip => 'تخطّي';

  @override
  String get onboardingFlowNext => 'التالي';

  @override
  String get onboardingFlowBuilding => 'جارٍ البناء...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'من تريد أن تكون؟';

  @override
  String get onboardingFlowLifeIdentitySubtitle =>
      'صِف الشخص الذي تسعى إلى أن تصبحه.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      'مثل مبدع منضبط ومستقل ماليًا يعيش وفق اختياراته.';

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
  String get onboardingFlowLifeDomainFreedom => 'الاستقلال';

  @override
  String get onboardingFlowLifeVisionTitle => 'الرؤية طويلة الأمد';

  @override
  String get onboardingFlowLifeVisionSubtitle =>
      'أضف أهدافًا لآفاق زمنية مختلفة.';

  @override
  String get onboardingFlowLifeAddGoal => 'إضافة هدف';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => 'الأفق الزمني';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'العنوان';

  @override
  String get onboardingFlowLifeGoalTargetLabel => 'هدف قابل للقياس';

  @override
  String get onboardingFlowLifeGoalTargetHint => 'مثل صافي ثروة 100 ألف دولار';

  @override
  String get onboardingFlowCancel => 'إلغاء';

  @override
  String get onboardingFlowAdd => 'إضافة';

  @override
  String get onboardingFlowLifeDirectionTitle => 'الاتجاه الاستراتيجي';

  @override
  String get onboardingFlowLifeDirectionSubtitle =>
      'ما الذي يوجّه قراراتك هذا العام؟';

  @override
  String get onboardingFlowLifePrimaryFocusLabel =>
      'محور التركيز الأساسي هذا العام';

  @override
  String get onboardingFlowLifePrimaryFocusHint =>
      'مثل بناء الاستقلال المالي من خلال شركتي الناشئة';

  @override
  String get onboardingFlowLifeChangeLabel => 'ما الذي يجب أن يتغيّر';

  @override
  String get onboardingFlowLifeChangeHint =>
      'مثل التوقّف عن تأجيل جلسات العمل العميق';

  @override
  String get onboardingFlowLifeAlignmentTitle => 'قاعدة التوافق';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'متى يُحتسَب اليوم متوافقًا مع أهدافك؟';

  @override
  String get onboardingFlowLifeAlignmentMinTask =>
      'إكمال مهمة أساسية واحدة على الأقل';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours =>
      'تسجيل ثلاث ساعات إنتاجية فأكثر';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => 'اتباع روتيني اليومي';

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
      'ما هدفك التعليمي أو المهني الأساسي الآن؟';

  @override
  String get onboardingFlowEducationFocusUniversity => 'الجامعة';

  @override
  String get onboardingFlowEducationFocusExam => 'امتحان';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'تغيير المسار المهني';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'بناء المهارات';

  @override
  String get onboardingFlowEducationInterestTagsLabel => 'وسوم الاهتمامات';

  @override
  String get onboardingFlowEducationWeeklyTarget => 'الهدف الأسبوعي';

  @override
  String get onboardingFlowEducationItemsTitle => 'موضوعات الدراسة';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      'أضف الدورات أو الكتب أو المشاريع التي تعمل عليها حاليًا.';

  @override
  String get onboardingFlowEducationAddItem => 'إضافة موضوع';

  @override
  String get onboardingFlowEducationAddItemHint =>
      'مثل التفاضل والتكامل 101، أو معسكر Python';

  @override
  String get onboardingFlowEducationAvailabilityTitle =>
      'الوقت المتاح أسبوعيًا';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle =>
      'ما الأيام المتاحة لك للدراسة؟';

  @override
  String get onboardingFlowDayMonday => 'الإثنين';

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
      'وزّعنا دقائقك الأسبوعية بالتساوي. عدّلها عند الحاجة.';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'لم يُنشأ جدول بعد.';

  @override
  String get onboardingFlowEducationReviewTitle => 'المراجعة والإنشاء';

  @override
  String get onboardingFlowEducationReviewSubtitle =>
      'بيئة التعلّم الخاصة بك جاهزة.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => 'التركيز';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'الموضوعات النشطة';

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
  String get templatesScratchRoutine => 'روتين من البداية';

  @override
  String get templatesReadyHeading => 'قوالب جاهزة';

  @override
  String get templatesRecommendCta =>
      'لا تعرف من أين تبدأ؟ دعني أقترح نقطة بداية تستند إلى أدلة علمية.';

  @override
  String get templatesSearchHint => 'البحث في القوالب...';

  @override
  String get templatesDomainAll => 'الكل';

  @override
  String get templatesNoMatch => 'لا توجد قوالب مطابقة';

  @override
  String get templatesNotFoundTitle => 'لم يُعثَر على القالب';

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
  String get templatesUseCta => 'استخدام هذا القالب';

  @override
  String get templatesCustomizeFirst => 'التخصيص أولًا';

  @override
  String get templatesStartStepByStep => 'البدء خطوة بخطوة';

  @override
  String templatesAddedToList(Object title) {
    return '✓ أُضيف «$title» إلى قائمة روتيناتك';
  }

  @override
  String get templatesPlayerTitle => 'خطوة بخطوة';

  @override
  String get templatesNoSteps => 'لا توجد خطوات في هذا القالب';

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
  String get templatesFinishAddRoutine => 'إنهاء وإضافة إلى الروتين';

  @override
  String get templatesNextStep => 'الخطوة التالية';

  @override
  String get templatesUniversalTitle => 'المكتبة';

  @override
  String get templatesUniversalSearchHint =>
      'ابحث في القوالب والتحاليل والبروتوكولات…';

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
  String get categoriesSearchHint => 'البحث في الفئات';

  @override
  String get categoriesNoMatchTitle => 'لا توجد مطابقة';

  @override
  String get categoriesNoMatchMessage => 'جرّب بحثًا مختلفًا.';

  @override
  String get categoriesInactive => 'غير نشط';

  @override
  String get categoriesBuiltIn => 'مدمج';

  @override
  String get categoriesUnarchived => 'أُزيلت الفئة من الأرشيف';

  @override
  String get categoriesArchived => 'تمت أرشفة الفئة';

  @override
  String get categoriesActionFailed => 'فشل الإجراء';

  @override
  String get categoriesLoadFailedTitle => 'تعذّر تحميل الفئات';

  @override
  String get categoriesTryAgain => 'يرجى المحاولة مجددًا.';

  @override
  String get categoriesNewCategory => 'فئة جديدة';

  @override
  String get categoriesFieldTitle => 'العنوان';

  @override
  String get categoriesFieldType => 'النوع';

  @override
  String get categoriesTypeBoolean => 'نعم/لا (منجز / غير منجز)';

  @override
  String get categoriesTypeNumeric => 'عددي (كغ، دقيقة، ₺، عدد)';

  @override
  String get categoriesTypeText => 'نص';

  @override
  String get categoriesTypeScale => 'مقياس (1–10، 0–5)';

  @override
  String get categoriesFieldUnit => 'وحدة القياس';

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
  String get categoriesNameTaken => 'الاسم مستخدم بالفعل';

  @override
  String get categoriesCreated => 'تم إنشاء الفئة';

  @override
  String get categoriesCreateFailed => 'تعذّر إنشاء الفئة';

  @override
  String get categoriesTypeShortBoolean => 'نعم/لا';

  @override
  String get categoriesTypeShortScale => 'مقياس';

  @override
  String get categoriesTypeShortNumeric => 'عددي';

  @override
  String get categoriesDetailFallback => 'الفئة';

  @override
  String get categoriesNotFound => 'لم يُعثَر على الفئة';

  @override
  String categoriesDetailHeader(Object title) {
    return 'الفئة · $title';
  }

  @override
  String get categoriesSectionDetails => 'التفاصيل';

  @override
  String get categoriesActive => 'نشط';

  @override
  String get categoriesSave => 'حفظ';

  @override
  String get categoriesSectionLogs => 'سجلات الإدخال';

  @override
  String get categoriesNoEntries => 'لا توجد سجلات بعد.';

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
  String get categoriesFilterRecent => 'الأحدث';

  @override
  String get categoriesFilter7d => '7 أيام';

  @override
  String get categoriesFilter30d => '30 يومًا';

  @override
  String get categoriesFilter90d => '90 يومًا';

  @override
  String get categoriesSummaryCount => 'السجلات';

  @override
  String get categoriesSummaryTotal => 'الإجمالي';

  @override
  String get categoriesSummaryAvg => 'المتوسط';

  @override
  String get categoriesNewEntry => 'سجل جديد';

  @override
  String get categoriesEditEntry => 'تعديل السجل';

  @override
  String get categoriesPickDate => 'اختيار التاريخ';

  @override
  String get categoriesCompleted => 'مكتملة';

  @override
  String get categoriesFieldNote => 'ملاحظة';

  @override
  String get categoriesFieldSource => 'المصدر';

  @override
  String get categoriesDeleteConfirmTitle => 'هل تريد حذف الفئة؟';

  @override
  String get categoriesDeleteConfirmBody =>
      'ستُحذف جميع السجلات ضمن هذه الفئة.';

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
  String get categoriesDeletePlanTitle => 'هل تريد حذف الخطة؟';

  @override
  String get categoriesDeletePlanBody => 'ستُحذف هذه الخطة نهائيًا.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingBack => 'رجوع';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingInitialize => 'تهيئة LifeOS';

  @override
  String get onboardingOptionalSuffix => '(اختياري)';

  @override
  String get onboardingStepActorTitle => 'الشخص';

  @override
  String get onboardingStepActorSubtitle =>
      'قياساتك الحيوية هي الأساس لكل مقياس يحسبه LifeOS.';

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
  String get onboardingUnitKg => 'كغ';

  @override
  String get onboardingUnitLb => 'رطل';

  @override
  String get onboardingStepEngineTitle => 'المحرك';

  @override
  String get onboardingStepEngineSubtitle =>
      'الحالات الصحية الحالية والأدوية والمكمّلات — تُستخدَم لجعل نصائح الذكاء الاصطناعي آمنة ومناسبة لك.';

  @override
  String get onboardingConditionsLabel => 'الحالات الطبية';

  @override
  String get onboardingConditionsHint => 'مثل الربو وارتفاع ضغط الدم';

  @override
  String get onboardingMedicationsLabel => 'الأدوية الحالية';

  @override
  String get onboardingMedicationNamePlaceholder => 'اسم الدواء';

  @override
  String get onboardingMedicationDosePlaceholder => 'الجرعة (مثل 10 ملغ)';

  @override
  String get onboardingMedicationFreqPlaceholder => 'التكرار (مثل مرة يوميًا)';

  @override
  String get onboardingSupplementsLabel => 'المكمّلات';

  @override
  String get onboardingSupplementNamePlaceholder => 'اسم المكمّل';

  @override
  String get onboardingSupplementFreqPlaceholder => 'التكرار (مثل يوميًا)';

  @override
  String get onboardingAllergiesLabel => 'الحساسية';

  @override
  String get onboardingAllergiesHint => 'مثل الفول السوداني والبنسلين';

  @override
  String get onboardingStepMotionTitle => 'الحركة';

  @override
  String get onboardingStepMotionSubtitle =>
      'حدّد مستوى نشاطك الأساسي والأيام التي تتمرّن فيها بانتظام.';

  @override
  String get onboardingActivityLevelLabel => 'مستوى النشاط';

  @override
  String get onboardingActivitySedentary => 'قليل الحركة';

  @override
  String get onboardingActivitySedentaryDesc => 'عمل مكتبي وجلوس معظم الوقت.';

  @override
  String get onboardingActivityLight => 'نشاط خفيف';

  @override
  String get onboardingActivityLightDesc =>
      'من جلسة إلى ثلاث جلسات خفيفة أسبوعيًا.';

  @override
  String get onboardingActivityModerate => 'نشاط متوسط';

  @override
  String get onboardingActivityModerateDesc =>
      'من ثلاث إلى خمس جلسات متوسطة أسبوعيًا.';

  @override
  String get onboardingActivityVery => 'نشاط مرتفع';

  @override
  String get onboardingActivityVeryDesc => 'ست جلسات مكثفة أسبوعيًا فأكثر.';

  @override
  String get onboardingActivitySuper => 'نشاط مرتفع جدًا';

  @override
  String get onboardingActivitySuperDesc => 'رياضي / عمل بدني.';

  @override
  String get onboardingWorkoutDaysLabel => 'أيام التمرين';

  @override
  String get onboardingDayMon => 'اثن';

  @override
  String get onboardingDayTue => 'ثلا';

  @override
  String get onboardingDayWed => 'أرب';

  @override
  String get onboardingDayThu => 'خمي';

  @override
  String get onboardingDayFri => 'جمع';

  @override
  String get onboardingDaySat => 'سبت';

  @override
  String get onboardingDaySun => 'أحد';

  @override
  String get onboardingStepRechargeTitle => 'إعادة الشحن';

  @override
  String get onboardingStepRechargeSubtitle =>
      'النوم الجيد أساس جميع المقاييس الأخرى.';

  @override
  String get onboardingSleepTargetLabel => 'مدة النوم المستهدفة';

  @override
  String get onboardingUnitHours => 'س';

  @override
  String get onboardingScheduleLabel => 'الجدول';

  @override
  String get onboardingBedtimeLabel => 'موعد النوم';

  @override
  String get onboardingWakeUpLabel => 'الاستيقاظ';

  @override
  String get onboardingStepNorthStarTitle => 'البوصلة';

  @override
  String get onboardingStepNorthStarSubtitle => 'اختر اتجاهك؛ وسنحسب الباقي.';

  @override
  String get onboardingGoalLose => 'خسارة';

  @override
  String get onboardingGoalLoseDesc =>
      'عجز مستمر في السعرات مع الحفاظ على الكتلة الخالية من الدهون.';

  @override
  String get onboardingGoalMaintain => 'الحفاظ على الوزن';

  @override
  String get onboardingGoalMaintainDesc =>
      'وزن ثابت مع التركيز على الأداء والتعافي.';

  @override
  String get onboardingGoalGain => 'زيادة';

  @override
  String get onboardingGoalGainDesc => 'فائض يهدف إلى تضخّم العضلات.';

  @override
  String get onboardingDailyFuelLabel => 'وقودك اليومي';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories سعرة حرارية';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'البروتين';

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
  String get resetPasswordSuccess => 'تم تحديث كلمة مرورك.';

  @override
  String get resetPasswordFailed =>
      'تعذّر تحديث كلمة المرور. يرجى المحاولة مجددًا.';

  @override
  String get authErrorOffline => 'أنت غير متصل. تحقّق من اتصالك وحاول مجددًا.';

  @override
  String get authErrorRateLimited =>
      'محاولات كثيرة في وقت قصير. لحماية الحسابات نوقف المحاولات الجديدة لبضع دقائق. تحقّق من العنوان وكلمة المرور ثم حاول مجددًا؛ قد يستغرق وصول البريد المطلوب حتى ساعة.';

  @override
  String get authErrorRateLimitedMail =>
      'طُلبت رسائل كثيرة في وقت قصير. لحماية الحسابات نوقف الطلبات الجديدة لبعض الوقت. تحقّق من البريد الوارد ومجلد الرسائل غير المرغوب فيها؛ يمكنك طلب رسالة جديدة لاحقًا، خلال ساعة على الأكثر.';

  @override
  String get authErrorEmailUnconfirmed =>
      'أكّد بريدك الإلكتروني قبل تسجيل الدخول.';

  @override
  String get authErrorRecoveryExpired =>
      'انتهت صلاحية رابط إعادة الضبط أو استُخدم بالفعل. اطلب رابطًا جديدًا.';

  @override
  String get authErrorSessionExpired => 'انتهت جلستك. سجّل الدخول مجددًا.';

  @override
  String get authErrorSessionEnded =>
      'تم تسجيل خروجك. لا تزال سجلاتك على هذا الهاتف. سجّل الدخول إلى الحساب نفسه لرؤيتها.';

  @override
  String get authErrorSessionChanged =>
      'تغيّرت جلستك. افتح رابط إعادة ضبط جديدًا للمتابعة.';

  @override
  String get authErrorUnavailable => 'تعذّر إكمال هذا الطلب. حاول مجددًا.';

  @override
  String get authErrorCaptchaFailed => 'لم ينجح التحقق الأمني. حاول مجددًا.';

  @override
  String get authCaptchaLabel => 'التحقق الأمني';

  @override
  String get authCheckEmailTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String authCheckEmailBody(Object email) {
    return 'إذا كان يمكن استخدام $email لحساب جديد، فرابط التأكيد في الطريق إليك. افتحه لإكمال إعداد حسابك. هل لديك حساب بهذا العنوان بالفعل؟ سجّل الدخول أو أعد تعيين كلمة المرور.';
  }

  @override
  String get authCheckEmailResend => 'إعادة إرسال البريد';

  @override
  String authCheckEmailResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get authCheckEmailResent =>
      'إذا كان هذا العنوان يستطيع استلام رابط، فهو في الطريق إليك.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'أكّد $email أولًا: افتح الرابط في البريد الذي أرسلناه. إذا لم يصل أو انتهت صلاحيته، فاطلب رابطًا جديدًا أدناه.';
  }

  @override
  String get authCheckEmailChange => 'استخدام عنوان آخر';

  @override
  String get authLinkWorking => 'جارٍ فتح الرابط…';

  @override
  String get authLinkSwitchTitle => 'هل تريد تبديل الحساب؟';

  @override
  String authLinkSwitchBody(Object email) {
    return 'أنت مسجّل الدخول بحساب $email. يفتح هذا الرابط الحساب الذي أُرسل إليه ويسجّل خروجك من هذا الهاتف. لا تفتحه إلا إذا طلبت هذه الرسالة بنفسك.';
  }

  @override
  String get authLinkSwitchConfirm => 'فتح الرابط';

  @override
  String get authLinkConfirmedTitle => 'تم تأكيد البريد الإلكتروني';

  @override
  String authLinkConfirmedBody(Object email) {
    return 'أنت مسجّل الدخول بحساب $email.';
  }

  @override
  String get authLinkFailedTitle => 'لم يعمل هذا الرابط';

  @override
  String get authLinkExpired =>
      'انتهت صلاحيته أو استُخدم بالفعل. إذا كان بريدك الإلكتروني مؤكدًا، فما عليك سوى تسجيل الدخول. وإلا فأرسل إلى نفسك رسالة جديدة.';

  @override
  String get authLinkDamaged =>
      'الرابط ناقص أو تالف أو ليس من LifeOS. افتحه مباشرة من رسالتنا أو أرسل إلى نفسك رسالة جديدة.';

  @override
  String get authLinkSendConfirmation => 'إرسال رسالة تأكيد جديدة';

  @override
  String get authLinkSendReset => 'إرسال رسالة إعادة ضبط جديدة';

  @override
  String authLinkSent(Object email) {
    return 'إذا كان هناك حساب بانتظار الإجراء للعنوان $email، فستصل رسالة جديدة قريبًا.';
  }

  @override
  String get authErrorNotInThisVersion =>
      'تسجيل الدخول إلى الحساب غير متاح في هذا الإصدار. تبقى بياناتك على هذا الهاتف.';

  @override
  String get onb2HeroTitle => 'ذكاء اصطناعي يرى حياتك كاملة.';

  @override
  String get onb2HeroTitleNoAi => 'حياتك كلها في مكان واحد.';

  @override
  String get onb2HeroQuote => 'تسجيل محلي. الإدخالات اليدوية تعمل دون اتصال.';

  @override
  String get onb2Proof1T => 'سجلات محلية';

  @override
  String get onb2Proof1D =>
      'احتفظ بسجلاتك اليومية على جهازك. المزامنة السحابية اختيارية.';

  @override
  String get onb2Proof2T => 'دون حساب';

  @override
  String get onb2Proof2D => 'دون بريد إلكتروني. استخدام كامل من اللحظة الأولى.';

  @override
  String get onb2Proof3T => 'ذكاء اصطناعي بموافقتك';

  @override
  String get onb2Proof3D =>
      'عند إتاحة الذكاء الاصطناعي عبر الإنترنت، راجع النص المحدّد واسم المزوّد قبل الإرسال.';

  @override
  String get onb2Disclaimer =>
      'LifeOS ليس تطبيقًا طبيًا؛ ولا يشخّص أو يعالج. الأنماط المعروضة ارتباطات وليست علاقات سببية.';

  @override
  String get onb2DisclaimerAck => 'فهمت';

  @override
  String get onb2Start => 'البدء';

  @override
  String get onboardingPhoneEnough =>
      'لا تحتاج إلى ساعة ذكية؛ يعمل LifeOS بالكامل ببيانات هاتفك وما تسجّله يدويًا.';

  @override
  String get onboardingAhaExampleTag => 'مثال على الرؤى';

  @override
  String get onboardingAhaExampleInsight =>
      'في الأسابيع التي يقل نومك فيها عن ست ساعات، يرتفع إنفاقك بنسبة 23٪.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'يبحث LifeOS عن علاقات في البيانات التي تختار تسجيلها. هذا مثال توضيحي وليس تنبؤًا؛ ويتوقف العثور على نمط على توافر بيانات متداخلة كافية، ولا نضمن ظهوره.';

  @override
  String get onb2IntentTitle => 'ما الذي ترغب في تحسينه أكثر الآن؟';

  @override
  String get onb2IntentSub =>
      'اختر مجالًا واحدًا؛ فمنه يبدأ توأمك. يمكنك تغييره لاحقًا دائمًا.';

  @override
  String get onb2IntentSleep => 'نوم أفضل';

  @override
  String get onb2IntentSleepD => 'الإيقاع والراحة';

  @override
  String get onb2IntentEnergy => 'طاقة أكبر';

  @override
  String get onb2IntentEnergyD => 'الحركة والتغذية';

  @override
  String get onb2IntentMoney => 'التحكّم في المال';

  @override
  String get onb2IntentMoneyD => 'الميزانية والادخار';

  @override
  String get onb2IntentFocus => 'التركيز والتعلّم';

  @override
  String get onb2IntentFocusD => 'العمل العميق';

  @override
  String get onb2IntentHabit => 'الانتظام في العادات';

  @override
  String get onb2IntentHabitD => 'الروتين وسلسلة الاستمرار';

  @override
  String get onb2IntentBalance => 'التوازن العام';

  @override
  String get onb2IntentBalanceD => 'قليل من كل شيء';

  @override
  String get onb2SkipForNow => 'التخطّي الآن';

  @override
  String get onb2Continue => 'متابعة';

  @override
  String get onb2ContextTitle => 'بضعة أسئلة خفيفة.';

  @override
  String get onb2ContextSub =>
      'المعلومات الحساسة كالأدوية والقياسات الحيوية تأتي لاحقًا، عند استخدام الميزة للمرة الأولى.';

  @override
  String get onb2BedtimeQ => 'متى تخلد إلى النوم عادةً؟';

  @override
  String get onb2BedBefore22 => 'قبل 22:00';

  @override
  String get onb2BedAfter01 => 'بعد 01:00';

  @override
  String get onb2WakeQ => 'موعد الاستيقاظ المستهدف؟';

  @override
  String get onb2WakeVariable => 'متغيّر';

  @override
  String get onb2SleepTargetLabel => 'النوم المستهدف';

  @override
  String get onb2SkipStep => 'تخطّي';

  @override
  String get onb2TwinForming => 'يتكوّن توأمك.';

  @override
  String get onb2TwinFormingSub => 'نبني بداية واقعية من اختياراتك.';

  @override
  String get onb2SeedRoutineSub => 'ثلاث خطوات · يوميًا';

  @override
  String get onb2SeedTrackingT => 'التتبّع جاهز';

  @override
  String get onb2SeedTrackingD => 'الإضافة السريعة والإدخال اليدوي';

  @override
  String get onb2SeedInsightT => 'هدف الرؤية الأولى';

  @override
  String get onb2SeedInsightD => 'نمطك الأول بعد 14 يومًا من البيانات';

  @override
  String get onb2Ready => 'جاهز';

  @override
  String get onb2RoutineSleep => 'التهدئة المسائية';

  @override
  String get onb2RoutineEnergy => 'روتين الطاقة الصباحي';

  @override
  String get onb2RoutineMoney => 'سجل الإنفاق المسائي';

  @override
  String get onb2RoutineFocus => 'فترة تركيز عميق';

  @override
  String get onb2RoutineHabit => 'روتين يومي ثابت';

  @override
  String get onb2RoutineBalance => 'روتين التوازن المسائي';

  @override
  String get onb2FirstTouchTitle => 'لمسة واحدة لليوم.';

  @override
  String get onb2FirstTouchSub => 'سجّل الماء؛ فمن هنا يبدأ توأمك بالتعلّم.';

  @override
  String get onb2WaterCup => 'كوب ماء';

  @override
  String get onb2WaterHint => 'أضف ما تشربه · الهدف 2.5 لتر';

  @override
  String get onb2FirstLogCelebrate =>
      'تُحفَظ الكمية التي اخترتها عند الضغط على «متابعة».';

  @override
  String get onb2WaterRecorded =>
      'سُجّلت هذه الكمية. لن تضيفها المتابعة مرة أخرى.';

  @override
  String get onb2DoLater => 'سأفعل ذلك لاحقًا';

  @override
  String get onb2NotifTitle => 'هل تريد تذكيرًا بروتينك المسائي؟';

  @override
  String get onb2NotifSub =>
      'بصوت مرشدك، مرة واحدة يوميًا كحد أقصى. عطّله في أي وقت.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · المرشد';

  @override
  String get onb2NotifFootnote =>
      'دون إزعاج. تذكير لطيف واحد في وقت روتينك فقط.';

  @override
  String get privacyHookPermissionMicro =>
      'تُجدول التذكيرات على جهازك؛ ولا يغادره شيء يتعلق بها.';

  @override
  String get onb2NotifDecline => 'ليس الآن';

  @override
  String get onb2NotifAccept => 'ذكّرني';

  @override
  String get onb2PaywallTitle => 'تطبيق واحد للأمور الثلاثة؟';

  @override
  String get onb2PaywallSub =>
      'الصحة والمال والتعلّم في مكان واحد. ابدأ بالخطة المجانية واستكشف خيارات Premium.';

  @override
  String get onb2FreeFeatures =>
      'خمسة مجالات · إضافة سريعة · ملخّص أسبوعي · خمسة روتينات نشطة';

  @override
  String get onb2ProFeatures =>
      'روتينات أكثر · ذكاء اصطناعي اختياري عبر الإنترنت عند إتاحته، بموافقة على نص كل طلب · أنماط عابرة للمجالات · ملخّصات شهرية';

  @override
  String get onb2ProFeaturesNoAi =>
      'روتينات أكثر · أنماط عابرة للمجالات · ملخّصات شهرية';

  @override
  String get onb2ContinueFree => 'المتابعة مجانًا';

  @override
  String get onb2TryPro => 'استكشاف Premium';

  @override
  String get todayNowKickerRoutine => 'الآن · الروتين';

  @override
  String get todayNowKickerBreak => 'الآن · خذ نفسًا';

  @override
  String get todayNowKickerEvening => 'الآن · نهاية اليوم';

  @override
  String get todayNowMoodSub => 'تفقّد منتصف اليوم · عشر ثوانٍ';

  @override
  String get todayNowEveningTitle => 'احكِ يومك في خمس دقائق.';

  @override
  String get todayNowEveningSub => 'تقرير Z · صوت أو نص';

  @override
  String get todayNowStartZ => 'بدء تقرير Z';

  @override
  String get todayNowTomorrow => 'غدًا';

  @override
  String get todayNowComplete => 'إكمال';

  @override
  String get todayNowSnooze => 'لاحقًا';

  @override
  String get todayNowAllDone => 'أنجزت كل شيء لليوم — راقب النبض فقط.';

  @override
  String get todayNowTodayTag => 'اليوم';

  @override
  String get todaySectionPulse => 'نبض المجالات';

  @override
  String get todayArchiveRow => 'الأرشيف — الأيام السابقة';

  @override
  String get pw2Hero => 'الصحة والمال والتعلّم — توأم واحد.';

  @override
  String get pw2HeroSub =>
      'تظل الخطة المجانية متاحة. يضيف Premium ميزات التحليل والاتصال.';

  @override
  String get pw2TableTitle => 'مقارنة واضحة';

  @override
  String get pw2RowDomains => 'تتبّع أساسي لخمسة مجالات';

  @override
  String get pw2RowQuickAdd => 'إضافة سريعة';

  @override
  String get pw2RowWeekly => 'ملخّص أسبوعي';

  @override
  String get pw2RowRoutines => 'الروتينات النشطة';

  @override
  String get pw2RowTrackers => 'قياسات مخصّصة';

  @override
  String get pw2RowAiJournal =>
      'تحليل اختياري لليوميات بالذكاء الاصطناعي عبر الإنترنت، عند إتاحته';

  @override
  String get pw2RowCross => 'ارتباطات عابرة للمجالات';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => 'ملخّص شهري';

  @override
  String get pw2RowVoiceZ => 'تقرير Z صوتي';

  @override
  String get pw2RowAnalytics => 'تحليلات متقدمة';

  @override
  String get pw2RowExport => 'تصدير البيانات';

  @override
  String get pw2TrialTitle => 'تجربة لمدة 14 يومًا · ما الذي يحدث ومتى';

  @override
  String get pw2TrialNoSurprise => 'دون مفاجآت. التواريخ واضحة.';

  @override
  String get pw2TrialN1T => 'اليوم · وصول كامل';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · جميع ميزات Pro';
  }

  @override
  String get pw2TrialN2T => 'اليوم 12 · ما زالت مجانية';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · بقي يومان — ألغِ في أي وقت من المتجر';
  }

  @override
  String get pw2TrialN3T => 'اليوم 14 · تبدأ الفوترة';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · يُحصّل المتجر الرسوم ما لم تُلغِ';
  }

  @override
  String get pw2TrialCta => 'جرّب مجانًا لمدة 14 يومًا';

  @override
  String get pw2OfferConfirmationNote =>
      'قبل التأكيد، يعرض المتجر السعر وشروط الفوترة وأي عرض متاح لك.';

  @override
  String get pw2GoPro => 'الترقية إلى Premium';

  @override
  String get pw2AlreadyPremium => 'أنت بالفعل على Premium';

  @override
  String get pw2CheckingAccount => 'جارٍ التحقق من مشتريات هذا الحساب…';

  @override
  String get pw2CheckFailed =>
      'تعذّر التحقق من مشتريات هذا الحساب، لذا قد لا يظهر هنا بعدُ حقٌّ تملكه. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get restoreRefusedOtherAccount =>
      'عملية الشراء هذه تخص حساب LifeOS آخر. سجّل الدخول إلى ذلك الحساب لاستخدامها.';

  @override
  String get restoreRefusedSignIn =>
      'سجّل الدخول إلى حسابك في LifeOS، ثم أعد الاستعادة.';

  @override
  String get restoreRefusedNotConfirmed =>
      'لم يؤكد المتجر وجود عملية شراء نشطة لهذا الحساب.';

  @override
  String get restoreRefusedUnreachable =>
      'تعذّر علينا التحقق من عملية الشراء الآن. لم يتغير شيء. حاول مرة أخرى لاحقًا.';

  @override
  String get onb2PlusActive => 'خطة Plus لديك نشطة';

  @override
  String get paywallPlusTitle => 'لديك خطة Plus. وتشمل:';

  @override
  String get paywallPlusOther =>
      'الوظائف الأخرى جزء من Premium. للتبديل، ألغِ Plus من متجرك. وعند انتهاء مدتها يمكنك بدء Premium من هنا.';

  @override
  String get paywallManageSubscription => 'إدارة الاشتراك';

  @override
  String get pw2GoPlus => 'الترقية إلى Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/شهر · يتجدّد تلقائيًا · الإلغاء في أي وقت';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/سنة · يتجدّد تلقائيًا · الإلغاء في أي وقت';
  }

  @override
  String get pw2PeriodMonthly => 'شهري';

  @override
  String get pw2PeriodYearly => 'سنوي';

  @override
  String pw2YearlySavings(Object percent) {
    return 'وفّر $percent٪';
  }

  @override
  String get pw2YearlyTrialNote =>
      'تنطبق التجربة المجانية على الخطط الشهرية؛ وتبدأ الخطة السنوية فورًا.';

  @override
  String get pw2NoTrialNote =>
      'لا تتوافر تجربة لهذا المنتج؛ لكن الخطة المجانية كاملة وغير محدودة دائمًا. جرّبها أولًا إن أردت.';

  @override
  String get pw2StoreFailMsg =>
      'تعذّر الوصول إلى المتجر. لم تُحمَّل الأسعار؛ تحقّق من اتصالك.';

  @override
  String get pw2CtaWaitsPrice => 'يتفعّل بعد تحميل السعر';

  @override
  String get pw2FreeWorks =>
      'تعمل الخطة المجانية دائمًا بكامل ميزاتها، إلى الأبد؛ حتى إذا تعذّر تحميل الأسعار.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'لا تفعّل خطتك المزامنة السحابية. تُدار الاتصالات الاختيارية بشكل منفصل في إعداداتك.';

  @override
  String get paywallFreeTierPromise =>
      'لن تُسحَب منك الخطة المجانية؛ ما هو مجاني اليوم يبقى مجانيًا.';

  @override
  String get twinStateEmpty =>
      'ما زلنا في بداية التعارف. سأصبح أدقّ كلما زوّدتني بالمعلومات.';

  @override
  String get twinStateSparse => 'بدأتُ أتشكّل — بضعة أيام أخرى.';

  @override
  String get twinStateRich => 'أعرفك جيدًا الآن. هل تريد أن تسأل عن شيء؟';

  @override
  String get twinStateDormant => 'أنا هنا وسأنتظر. عُد عندما تكون مستعدًا.';

  @override
  String get twinLabel => 'توأمك';

  @override
  String get healthConnectTitle => 'اربط بياناتك الصحية';

  @override
  String healthConnectBody(String source) {
    return 'اقرأ ما تسمح به من بيانات الخطوات والنوم والتمارين من $source. تتحكّم في الوصول من إعدادات الصحة على جهازك.';
  }

  @override
  String get healthConnectCta => 'ربط';

  @override
  String get healthConnectConnected => 'متصل';

  @override
  String get healthConnectAppleRequestCompleted => 'اكتمل طلب الوصول';

  @override
  String get healthConnectAppleReadAccessHint =>
      'أدِر صلاحية القراءة في Apple Health. لا يستطيع LifeOS التحقّق من أنواع البيانات التي سمحت بها.';

  @override
  String get healthConnectSyncNow => 'المزامنة الآن';

  @override
  String get healthConnectSyncing => 'جارٍ المزامنة…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      many: '$steps',
      few: '$steps',
      two: '$steps',
      one: '$steps',
      zero: '$steps',
    );
    return 'خطوات اليوم: $_temp0';
  }

  @override
  String get healthConnectDenied =>
      'يلزم إذن — فعّل الوصول إلى البيانات الصحية في الإعدادات.';

  @override
  String get healthPhoneEnough =>
      'لا تملك جهازًا قابلًا للارتداء؟ يعمل LifeOS بالكامل بهاتفك وحده.';

  @override
  String get privacyHook2 =>
      'تتبّع الصحة والعادات والروتينات في مكان واحد. الوصول إلى البيانات الصحية والمزامنة السحابية اختياريان؛ وتعتمد الميزات المتاحة على جهازك والأذونات.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip =>
      'اكتمل تلقائيًا من بياناتك الصحية';

  @override
  String get healthCoachEmpty => 'يبدأ مدرّبك بالتحدث هنا مع تسجيلك للبيانات.';

  @override
  String get healthReadinessEmptyHint =>
      'اربط Apple Health أو أضف سجلًا؛ فتُبنى هنا درجة استعدادك ومقاييسك من بياناتك الحقيقية.';

  @override
  String get healthEmptyToday =>
      'لا توجد سجلات اليوم. تظهر سجلات يومك هنا كلما أضفتها.';

  @override
  String get healthEmptyWorkout => 'لم تُسجَّل تمارين بعد.';

  @override
  String get healthEmptyNutrition => 'لم تُسجَّل وجبات بعد.';

  @override
  String get healthEmptySleep => 'لم يُسجَّل نوم بعد.';

  @override
  String get healthEmptyMedication => 'لم تُسجَّل أدوية أو مكمّلات بعد.';

  @override
  String get healthEmptyBloodwork => 'لم تُسجَّل تحاليل مخبرية بعد.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes د · $kcal سعرة حرارية';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'بروتين $p · كربوهيدرات $c · دهون $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return 'النوم $hours س $minutes د';
  }

  @override
  String get healthHubWorkoutLogTitle => 'تسجيل تمرين';

  @override
  String get healthHubWorkoutLogSub =>
      'جلسة قوة أو تمارين قلب مع المدة والسعرات';

  @override
  String get healthHubNutritionLogTitle => 'تسجيل وجبة';

  @override
  String get healthHubNutritionLogSub =>
      'وجبة مع السعرات والمغذّيات الكبرى — دون تقديرات';

  @override
  String get healthEmptyMeasurementHistory => 'لم تُسجَّل قياسات بعد.';

  @override
  String get healthEmptyLogCta => 'إضافة سجل';

  @override
  String get chronicTitle => 'تتبّع الحالات المزمنة';

  @override
  String get chronicIntro =>
      'لمن يتتبّع الأدوية أو القياسات أو التحاليل بانتظام — كل شيء في مكان واحد.';

  @override
  String chronicMedsCount(String count) {
    return 'الأدوية الحالية: $count';
  }

  @override
  String get chronicEmptyMeds => 'لا توجد أدوية حالية بعد. اضغط لإضافة دواء.';

  @override
  String chronicMeasurementsLast(String date) {
    return 'آخر قياس: $date';
  }

  @override
  String get chronicEmptyMeasurements =>
      'لم تُسجَّل قياسات بعد. اضغط لإضافة قياس.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'التحاليل المسجّلة: $_temp0 · الأحدث: $date';
  }

  @override
  String get chronicEmptyBloodwork =>
      'لم تُسجَّل تحاليل مخبرية بعد. اضغط لإضافة أول تحليل.';

  @override
  String get healthChronicRowTitle => 'تتبّع الحالات المزمنة';

  @override
  String get healthChronicRowSub =>
      'تتبّع أدويتك وقياساتك وتحاليلك في مكان واحد';

  @override
  String get educationMentorEmpty => 'يبدأ مرشدك بالتحدث هنا مع تسجيل دراستك.';

  @override
  String get educationMentorRoleTag => 'المرشد';

  @override
  String get educationHeroEmptyHint =>
      'يُبنى إجمالي الأسبوع والتفصيل اليومي هنا مع تسجيل وقت الدراسة.';

  @override
  String get educationEmptyToday => 'لم تُسجَّل دراسة اليوم.';

  @override
  String get educationEmptyCourses => 'لم تضف أي دورات بعد.';

  @override
  String get educationEmptyBooks => 'لم تضف أي كتب بعد.';

  @override
  String get educationEmptyPomodoro => 'لا توجد جلسات بومودورو بعد.';

  @override
  String get educationEmptyPlan => 'لا توجد خطة أسبوعية بعد.';

  @override
  String get educationEmptyReview =>
      'تحتاج المراجعة إلى بيانات دراسة لبضعة أيام على الأقل.';

  @override
  String get educationEmptyAddCta => 'إضافة مهمة / قالب';

  @override
  String get miscVehicleEmpty =>
      'لم تضف مركبة بعد. أضف واحدة لتتبّع الوقود والصيانة والتكاليف في مكان واحد.';

  @override
  String get miscVehicleEmptyCta => 'إضافة مركبة';

  @override
  String get healthBloodworkEmpty =>
      'لم تُضَف تحاليل مخبرية بعد. عند إدخال نتائجك، تظهر هنا المؤشرات والنطاقات المرجعية والاتجاهات.';

  @override
  String get healthVitalsEmptyMessage =>
      'ستظهر مؤشراتك الحيوية هنا بعد ربط Apple Health أو Health Connect، أو مع تسجيل البيانات.';

  @override
  String get healthBodyMeasurementsEmpty =>
      'لا توجد قياسات جسم بعد. بعد تسجيل قياسك الأول، تظهر هنا اتجاهات الوزن والخصر ودهون الجسم والعضلات.';

  @override
  String get weeklyEssenceEmpty =>
      'لا توجد بيانات كافية للملخّص الأسبوعي بعد. مع تتبّع المزاج والتركيز والعادات، تظهر خلاصة أسبوعك هنا.';

  @override
  String get weeklyReflectionEmpty =>
      'لا يوجد تأمل ذاتي بعد. يظهر ملخّص أسبوعي هنا بعد تراكم سجلات يوميات كافية.';

  @override
  String get mealBreakfast => 'الإفطار';

  @override
  String get mealLunch => 'الغداء';

  @override
  String get mealDinner => 'العشاء';

  @override
  String get mealSnack => 'وجبة خفيفة';

  @override
  String get mealPreWorkout => 'قبل التمرين';

  @override
  String get mealPostWorkout => 'بعد التمرين';

  @override
  String get healthLogWorkoutTitle => 'تسجيل تمرين';

  @override
  String get healthLogCardioTitle => 'تسجيل تمارين قلب';

  @override
  String get healthLogMealTitle => 'تسجيل وجبة';

  @override
  String get healthLogVitalTitle => 'تسجيل قياس';

  @override
  String get healthLogSheetSubtitle =>
      'يُحفَظ ما تدخله فقط؛ ولا تُقدَّر أي قيم.';

  @override
  String get healthFieldName => 'الاسم (اختياري)';

  @override
  String get healthFieldDurationMin => 'المدة (دقائق)';

  @override
  String get healthFieldCaloriesKcal => 'السعرات (سعرة حرارية)';

  @override
  String get healthFieldActivityName => 'النشاط';

  @override
  String get healthFieldDistanceKm => 'المسافة (كم، اختياري)';

  @override
  String get healthFieldProteinG => 'البروتين (غ)';

  @override
  String get healthFieldCarbsG => 'الكربوهيدرات (غ)';

  @override
  String get healthFieldFatG => 'الدهون (غ)';

  @override
  String get healthFieldValue => 'القيمة';

  @override
  String get healthLogSave => 'حفظ';

  @override
  String get healthLogPositiveNumber => 'أدخل رقمًا أكبر من صفر';

  @override
  String get healthLogSavedSnack => 'تم الحفظ';

  @override
  String get healthLogFailedSnack =>
      'تعذّر الحفظ — لم يُكتَب شيء. حاول مجددًا.';

  @override
  String get commonNotSavedSnack =>
      'تعذّر التطبيق — لم يتغيّر شيء. حاول مجددًا.';

  @override
  String get healthVitalRestingHr => 'معدل ضربات القلب في الراحة';

  @override
  String get healthVitalSystolic => 'الضغط الانقباضي';

  @override
  String get healthVitalDiastolic => 'الضغط الانبساطي';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => 'تحسين الحركة';

  @override
  String get healthTrainingTypeOther => 'أخرى';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد الجلسات: $_temp0 · $minutes د';
  }

  @override
  String get healthBodyCompAllMeasurements => 'جميع القياسات';

  @override
  String healthBodyCompLatest(String date) {
    return 'الأحدث: $date';
  }

  @override
  String get healthStatWaist => 'الخصر';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وجبة',
      many: '$count وجبة',
      few: '$count وجبات',
      two: 'وجبتان',
      one: 'وجبة واحدة',
      zero: 'لا وجبات',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => 'الأسبوع السابق';

  @override
  String get weeklyNextWeek => 'الأسبوع التالي';

  @override
  String get weeklyMetricSleep => 'متوسط النوم';

  @override
  String get weeklyMetricWater => 'الماء';

  @override
  String get weeklyMetricFocus => 'وقت التركيز';

  @override
  String get monthlySummarySection => 'ملخّص الشهر';

  @override
  String get weeklyMetricHabits => 'العادات';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'مرات الإكمال: $_temp0';
  }

  @override
  String get weeklyMetricRoutines => 'إكمال الروتين';

  @override
  String get weeklyMetricAlignment => 'التوافق';

  @override
  String get weeklyMetricJournal => 'سجلات اليوميات';

  @override
  String weeklyValueHours(String hours) {
    return '$hours س';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '$liters لتر';
  }

  @override
  String weeklyValuePercent(int pct) {
    return '$pct٪';
  }

  @override
  String weeklyValueScore(int score) {
    return '$score/100';
  }

  @override
  String weeklyInsightRange(String start, String end) {
    return 'من الملاحظات بين $start و$end';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      'يستند محاكي الاستقلال المالي إلى بيانات صافي ثروتك وادخارك الفعلية. أضف أصولك ومدّخراتك الشهرية في قسم المال؛ وسترى هنا موعد وصولك إلى الاستقلال المالي.';

  @override
  String get lifeProjectMilestonesEmpty =>
      'لا توجد محطات بعد. عدّل هذا المشروع لإضافة أهدافك.';

  @override
  String get lifeProjectResourcesEmpty =>
      'لا توجد موارد بعد. أضف للمشروع موارد كالميزانية والوقت.';

  @override
  String lifeProjectDeadline(String date) {
    return 'الموعد النهائي: $date';
  }

  @override
  String get alignSuggestPushTask => 'أنجز مهمة أساسية واحدة.';

  @override
  String get alignSuggestFixPhysical => 'حسّن روتينك البدني.';

  @override
  String get alignSuggestControlSpending => 'تحكّم في إنفاقك.';

  @override
  String get alignSuggestLogGoals => 'سجّل شيئًا يخدم أهدافك طويلة الأمد.';

  @override
  String get alignSuggestImproveSleep => 'حسّن جودة نومك.';

  @override
  String get alignSuggestSolidDiscipline => 'انضباط قوي اليوم.';

  @override
  String get alignSuggestStartLogging =>
      'سجّل شيئًا واحدًا اليوم؛ فتبدأ درجتك مما تسجّله فعليًا.';

  @override
  String get alignNoDataYet => 'لا توجد بيانات بعد';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — بعيد عن المسار · 10 — متوافق تمامًا · اليوم $score';
  }

  @override
  String get profileChronicDiabetes => 'السكري';

  @override
  String get profileChronicHypertension => 'ارتفاع ضغط الدم';

  @override
  String get profileChronicAsthma => 'الربو';

  @override
  String get profileChronicHeart => 'حالة قلبية';

  @override
  String get profileChronicThyroid => 'الغدة الدرقية';

  @override
  String get profileChronicOther => 'أخرى';

  @override
  String get profileFieldSelectPlaceholder => 'اختيار...';

  @override
  String get backupTitle => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupLoadingTitle => 'جارٍ التحميل';

  @override
  String get backupLoadingMessage => 'جارٍ تحضير أدوات النسخ الاحتياطي...';

  @override
  String get backupToolsUnavailable => 'أدوات النسخ الاحتياطي غير متاحة';

  @override
  String get backupSectionBackup => 'نسخة احتياطية';

  @override
  String get backupPartialScopeNotice =>
      'يشمل فقط فئات القياسات وسجلاتها وخططها واليوميات وسجلات الحذف. لا يشمل قواعد بيانات الوحدات أو بيانات التطبيق الأخرى. هذه ليست نسخة احتياطية كاملة من LifeOS.';

  @override
  String get backupLocalFileNotice =>
      'ملف JSON المُصدَّر غير مشفّر. يُحفَظ داخل LifeOS على هذا الجهاز؛ ولا تشارك هذه الشاشة الملفات أو تنقلها إلى iCloud أو Google Drive. قد يؤدي إلغاء تثبيت التطبيق أو فقدان الجهاز إلى إزالة هذه النسخة.';

  @override
  String get backupExportToFile => 'تصدير نسخة احتياطية إلى ملف';

  @override
  String backupExportedTo(String path) {
    return 'تم التصدير إلى $path';
  }

  @override
  String backupLastExport(String path) {
    return 'آخر تصدير: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return 'وقت التصدير: $dateTime';
  }

  @override
  String get backupSectionRestore => 'استعادة';

  @override
  String get backupRestoreMode => 'وضع الاستعادة';

  @override
  String get backupModeReplace => 'استبدال';

  @override
  String get backupFilePickerUnsupported => 'منتقي الملفات غير مدعوم بعد';

  @override
  String get backupChooseFile => 'اختيار ملف النسخة الاحتياطية';

  @override
  String get backupPasteFilePath => 'لصق مسار الملف';

  @override
  String get backupLoadPreview => 'تحميل المعاينة';

  @override
  String get backupReplaceWarning =>
      'سيؤدي الاستبدال إلى الكتابة فوق البيانات المحلية.';

  @override
  String get backupRestoreButton => 'استعادة النسخة الاحتياطية';

  @override
  String get backupPreviewTitle => 'معاينة';

  @override
  String backupPreviewSchema(String version) {
    return 'المخطّط: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return 'وقت التصدير: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'الفئات: $count';
  }

  @override
  String backupPreviewEntries(int count) {
    return 'السجلات: $count';
  }

  @override
  String backupPreviewPlans(int count) {
    return 'الخطط: $count';
  }

  @override
  String backupPreviewNotes(int count) {
    return 'سجلات اليوميات: $count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return 'المدخلات غير الصالحة المتخطّاة: $count';
  }

  @override
  String get backupRestoreDialogTitle => 'هل تريد استعادة النسخة الاحتياطية؟';

  @override
  String get backupRestoreDialogBody =>
      'سيستبدل هذا البيانات المحلية. تأكّد من وجود نسخة احتياطية آمنة.';

  @override
  String get backupCancel => 'إلغاء';

  @override
  String get backupRestoreConfirm => 'استعادة';

  @override
  String get backupRestoreCompleted => 'اكتملت الاستعادة';

  @override
  String get privacyTitle => 'الخصوصية والبيانات';

  @override
  String get privacyYourDataTitle => 'بياناتك';

  @override
  String get privacyYourDataBody1 =>
      'يخزّن LifeOS بياناتك على جهازك بشكل أساسي.';

  @override
  String get privacyYourDataBody2 =>
      'تُحفَظ السجلات والفئات والخطط والملاحظات محليًا باستخدام مساحة تخزين التطبيق.';

  @override
  String get privacyYourDataBody3 =>
      'قد ترسل المزامنة الاختيارية والذكاء الاصطناعي عبر الإنترنت ومصادر البيانات الخارجية وتقارير الأعطال بيانات إلى مزوّديها وفق إعداداتها أو موافقاتها الخاصة.';

  @override
  String get privacySyncTitle => 'المزامنة (اختياري)';

  @override
  String get privacySyncBody1 =>
      'إذا فعّلت المزامنة السحابية لحساب مسجّل الدخول، تُنسَخ القياسات والسجلات المدعومة إلى ذلك الحساب.';

  @override
  String get privacySyncBody2 =>
      'المزامنة ليست نسخة احتياطية كاملة. قد تستبدل التحديثات أو عمليات الحذف السجلات عبر الأجهزة.';

  @override
  String get privacySyncBody3 => 'يمكنك استخدام LifeOS دون تفعيل المزامنة.';

  @override
  String get privacyBackupTitle => 'النسخ الاحتياطي والتصدير';

  @override
  String get privacyBackupBody1 =>
      'تُصدّر أدوات النسخ الاحتياطي البيانات المدعومة الموضّحة في شاشة النسخ الاحتياطي.';

  @override
  String get privacyBackupBody2 =>
      'توضّح شاشة النسخ الاحتياطي نطاقها وموقع الملف المحفوظ. الملفات المُصدَّرة منفصلة عن المزامنة السحابية.';

  @override
  String get privacyBackupBody3 =>
      'قد تحتوي الملفات المُصدَّرة على معلومات حساسة.';

  @override
  String get privacyLogsTitle => 'السجلات والتشخيصات';

  @override
  String get privacyLogsBody1 =>
      'يحتفظ LifeOS بسجلات تقنية على جهازك للمساعدة في تشخيص المشكلات.';

  @override
  String get privacyLogsBody2 =>
      'تفاصيل السجل المحلي وإرسال تقارير الأعطال إعدادان منفصلان.';

  @override
  String get privacyDiagnosticsLogsLabel => 'سجلات التشخيص';

  @override
  String get privacyVerbosityQuiet => 'مقتضب';

  @override
  String get privacyVerbosityNormal => 'طبيعي';

  @override
  String get privacyVerbosityVerbose => 'تفصيلي';

  @override
  String get privacyVerbosityHelp =>
      'يسجّل الوضع المقتضب التحذيرات والأخطاء فقط. يضيف الوضع التفصيلي معلومات أكثر للدعم.';

  @override
  String get privacyCrashReportsTitle => 'تقارير الأعطال';

  @override
  String get privacyCrashReportsBody =>
      'تظل تقارير الأعطال معطّلة حتى تفعّلها صراحةً. تُزال حقول المستخدم والبريد الإلكتروني قبل الإرسال؛ وقد يبقى سياق الخطأ التقني. يمكنك تعطيلها مجددًا.';

  @override
  String get privacyCrashReportsToggle => 'إرسال تقارير أعطال اختيارية';

  @override
  String get privacyControlTitle => 'تحكّمك';

  @override
  String get privacyControlBody1 => 'احذف البيانات أو أرشفها في أي وقت';

  @override
  String get privacyControlBody2 => 'صدّر بياناتك أو استعِدها';

  @override
  String get privacyControlBody3 => 'تعطيل المزامنة';

  @override
  String get privacyControlBody4 => 'مسح السجلات';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get privacyPolicyButton => 'عرض سياسة الخصوصية';

  @override
  String get healthConnectAppleHealthDescription =>
      'الربط بـ Apple Health لمزامنة البيانات تلقائيًا';

  @override
  String get healthConnectHealthConnectDescription =>
      'الربط بـ Google Health Connect لمزامنة البيانات تلقائيًا';

  @override
  String healthConnectLastSync(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get healthConnectDataPermissions => 'أذونات البيانات';

  @override
  String healthConnectPermissionDenied(String metric) {
    return 'رُفض الإذن لـ $metric';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'حل تعارض البيانات';

  @override
  String get healthConnectConflictResolutionDescription =>
      'عند وجود بيانات يدوية وتلقائية للمقياس نفسه:';

  @override
  String get healthConnectPreferAutomaticLabel => 'تفضيل التلقائية (افتراضي)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'يستخدم بيانات الجهاز القابل للارتداء/API. تُحفَظ المدخلات اليدوية كمرجع.';

  @override
  String get healthConnectPreferManualLabel => 'تفضيل اليدوية';

  @override
  String get healthConnectPreferManualDescription =>
      'تتقدّم المدخلات اليدوية على البيانات التلقائية عند وجود النوعين.';

  @override
  String get healthConnectMetricSteps => 'الخطوات';

  @override
  String get healthConnectMetricWorkouts => 'التمارين';

  @override
  String get healthConnectMetricActiveMinutes => 'دقائق النشاط';

  @override
  String get healthConnectMetricSleepDuration => 'مدة النوم';

  @override
  String get healthConnectMetricSleepStages => 'مراحل النوم';

  @override
  String get healthConnectMetricRestingHeartRate =>
      'معدل ضربات القلب في الراحة';

  @override
  String get healthConnectMetricHrv => 'HRV (RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => 'ضغط الدم';

  @override
  String get quickAddTitle => 'إضافة سريعة';

  @override
  String quickAddDateLabel(String date) {
    return 'التاريخ: $date';
  }

  @override
  String get quickAddEmptyTitle => 'لا توجد فئات مثبّتة';

  @override
  String get quickAddEmptyMessage => 'ثبّت فئات لاستخدام الإضافة السريعة.';

  @override
  String get quickAddAddAllFilled => 'إضافة جميع الحقول المعبّأة';

  @override
  String get quickAddNothingToAdd => 'لا يوجد ما يُضاف';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'السجلات المضافة: $_temp0';
  }

  @override
  String get quickAddInvalidNumber => 'رقم غير صالح';

  @override
  String get quickAddNoteTooltip => 'ملاحظة';

  @override
  String get quickAddDone => 'تم';

  @override
  String get quickAddTextLabel => 'نص';

  @override
  String get quickAddValueLabel => 'القيمة';

  @override
  String get quickAddNoteLabel => 'ملاحظة';

  @override
  String quickAddAddedSingle(String title) {
    return 'أُضيف: $title';
  }

  @override
  String get quickAddAddButton => 'إضافة';

  @override
  String get quickAddUndo => 'تراجع';

  @override
  String get quickAddUndone => 'تم التراجع';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      'مع تسجيل المزيد من الدراسة، سيبدأ مرشدك بتقديم اقتراحات شخصية تستند إلى هذه البيانات.';

  @override
  String get healthScoreEmptyMessage =>
      'تُحسب درجة استعدادك من بياناتك الصحية الفعلية. اربط Apple Health أو سجّل النوم/النشاط/HRV؛ وستظهر درجتك هنا.';

  @override
  String get healthScoreEmptyCta => 'ربط البيانات الصحية';

  @override
  String get financeDeleteConfirmTitle => 'هل تريد الحذف؟';

  @override
  String get financeDeleteConfirmBody =>
      'هل تريد بالتأكيد حذف هذا العنصر؟ لا يمكن التراجع عن ذلك.';

  @override
  String get financeDeleteCancel => 'إلغاء';

  @override
  String get financeDeleteConfirm => 'حذف';

  @override
  String get healthStressHistoryEmpty => 'لا توجد سجلات توتر بعد';

  @override
  String get healthTrainingEmpty =>
      'لا توجد برامج تدريب بعد. أضف برنامجك الأول للبدء.';

  @override
  String get healthTrainingNewProgram => 'برنامج جديد';

  @override
  String get healthTrainingEditProgram => 'تعديل البرنامج';

  @override
  String get healthTrainingProgramName => 'اسم البرنامج';

  @override
  String get healthTrainingTypeStrength => 'القوة';

  @override
  String get healthTrainingTypeCardio => 'تمارين القلب';

  @override
  String get healthTrainingTypeStretch => 'إطالة';

  @override
  String get healthTrainingTypeSport => 'رياضة';

  @override
  String get healthTrainingWeeklyFrequency => 'التكرار الأسبوعي';

  @override
  String get healthTrainingDurationMin => 'المدة (دقائق)';

  @override
  String get healthTrainingIntensityLow => 'منخفض';

  @override
  String get healthTrainingIntensityModerate => 'متوسط';

  @override
  String get healthTrainingIntensityHigh => 'مرتفع';

  @override
  String get healthTrainingNotes => 'ملاحظات';

  @override
  String get healthTrainingActive => 'نشط';

  @override
  String get healthTrainingCancel => 'إلغاء';

  @override
  String get healthTrainingSave => 'حفظ';

  @override
  String get healthTrainingUnnamed => 'بلا اسم';

  @override
  String get healthTrainingPerWeekShort => 'مرة/أسبوع';

  @override
  String get healthTrainingMinutesShort => 'د';

  @override
  String get healthNutritionEmpty =>
      'لا توجد خطط تغذية بعد. أضف خطتك الأولى للبدء.';

  @override
  String get healthNutritionAddPlan => 'إضافة خطة';

  @override
  String get healthNutritionNewPlan => 'خطة جديدة';

  @override
  String get healthNutritionEditPlan => 'تعديل الخطة';

  @override
  String get healthNutritionPlanName => 'اسم الخطة';

  @override
  String get healthNutritionTypeDaily => 'يومي';

  @override
  String get healthNutritionTypeWeekly => 'أسبوعي';

  @override
  String get healthNutritionTargetCalories => 'السعرات المستهدفة';

  @override
  String get healthNutritionProteinG => 'البروتين (غ)';

  @override
  String get healthNutritionCarbsG => 'الكربوهيدرات (غ)';

  @override
  String get healthNutritionFatsG => 'الدهون (غ)';

  @override
  String get healthNutritionMealsPerDay => 'الوجبات يوميًا';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد الوجبات: $_temp0';
  }

  @override
  String get healthNutritionNotes => 'ملاحظات';

  @override
  String get healthNutritionActive => 'نشط';

  @override
  String get healthNutritionCancel => 'إلغاء';

  @override
  String get healthNutritionSave => 'حفظ';

  @override
  String get healthNutritionUnnamed => 'بلا اسم';

  @override
  String get healthNutritionKcalShort => 'سعرة حرارية';

  @override
  String get healthMedsEmpty =>
      'لا توجد أدوية أو مكمّلات بعد. أضف العنصر الأول للبدء.';

  @override
  String get healthMedsAddItem => 'إضافة دواء / مكمّل';

  @override
  String get healthMedsNewItem => 'عنصر جديد';

  @override
  String get healthMedsEditItem => 'تعديل العنصر';

  @override
  String get healthMedsName => 'الاسم';

  @override
  String get healthMedsTypeMedication => 'دواء';

  @override
  String get healthMedsTypeSupplement => 'مكمّل';

  @override
  String get healthMedsDose => 'الجرعة';

  @override
  String get healthMedsFrequencyDaily => 'يومي';

  @override
  String get healthMedsFrequencyWeekly => 'أسبوعي';

  @override
  String get healthMedsNotes => 'ملاحظات';

  @override
  String get healthMedsActive => 'نشط';

  @override
  String get healthMedsCancel => 'إلغاء';

  @override
  String get healthMedsSave => 'حفظ';

  @override
  String get healthMedsUnnamed => 'بلا اسم';

  @override
  String get healthRoutineEmpty =>
      'لا توجد روتينات بعد. أضف روتينك الأول للبدء.';

  @override
  String get healthRoutineAddRoutine => 'إضافة روتين';

  @override
  String get healthRoutineNewRoutine => 'روتين جديد';

  @override
  String get healthRoutineEditRoutine => 'تعديل الروتين';

  @override
  String get healthRoutineName => 'اسم الروتين';

  @override
  String get healthRoutineTypeDaily => 'يومي';

  @override
  String get healthRoutineTypeWeekly => 'أسبوعي';

  @override
  String get healthRoutineCategoryHealth => 'الصحة';

  @override
  String get healthRoutineCategoryMindset => 'العقلية';

  @override
  String get healthRoutineCategoryMobility => 'تحسين الحركة';

  @override
  String get healthRoutineCategoryRecovery => 'التعافي';

  @override
  String get healthRoutineNotes => 'ملاحظات';

  @override
  String get healthRoutineReminder => 'تذكير';

  @override
  String get healthRoutineActive => 'نشط';

  @override
  String get healthRoutineCancel => 'إلغاء';

  @override
  String get healthRoutineSave => 'حفظ';

  @override
  String get healthRoutineUnnamed => 'بلا اسم';

  @override
  String get healthRecoveryScreenTitle => 'مركز التعافي';

  @override
  String get healthRecoveryLogTooltip => 'تسجيل بيانات النوم';

  @override
  String get healthRecoveryAasmDisclaimer =>
      'تستند درجة النوم إلى توصيات AASM. يستخدم HRV والنبض في الراحة اتجاهات خطك الأساسي الشخصي، وليس عتبات عامة.';

  @override
  String get healthRecoveryEmpty =>
      'لا توجد بيانات تعافٍ بعد. سجّل النوم أو HRV أو النبض لرؤية رؤى التعافي.';

  @override
  String get healthRecoveryEmptyCta => 'تسجيل بيانات النوم';

  @override
  String get healthRecoverySleepError => 'خطأ في تحميل بيانات النوم';

  @override
  String get healthRecoverySleepDurationTitle => 'مدة النوم';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return 'متوسط سبعة أيام: $hours س';
  }

  @override
  String get healthRecoveryMeetsAasm => 'يستوفي توصيات AASM';

  @override
  String get healthRecoveryBelowAasm => 'أقل من توصيات AASM (سبع ساعات فأكثر)';

  @override
  String get healthRecoverySleepDebtTitle => 'دين النوم (سبعة أيام)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'أقل من هدف AASM بمقدار $hours س';
  }

  @override
  String get healthRecoveryHrvTitle => 'الخط الأساسي لـ HRV (RMSSD)';

  @override
  String get healthRecoveryHrvNote =>
      'خط أساسي شخصي لمدة 21 يومًا. لا تُطبَّق عتبات عامة.';

  @override
  String get healthRecoveryRhrTitle =>
      'الخط الأساسي لمعدل ضربات القلب في الراحة';

  @override
  String get healthRecoveryRhrNote =>
      'قد يشير ارتفاع النبض في الراحة فوق خطك الأساسي الشخصي إلى تعافٍ غير مكتمل.';

  @override
  String get healthRecoveryUnitMs => 'ملّي ثانية';

  @override
  String get healthRecoveryUnitBpm => 'نبضة/دقيقة';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return 'الحالي: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return 'الخط الأساسي: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'درجة الاستعداد';

  @override
  String get healthStressScreenTitle => 'التوتر والعقل';

  @override
  String get healthStressLogTooltip => 'تسجيل بيانات التوتر';

  @override
  String get healthStressPss10Title => 'استبيان PSS-10 للضغط النفسي المُدرَك';

  @override
  String healthStressPss10LatestScore(int score) {
    return 'أحدث درجة: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return 'اكتمل: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'يقيس PSS-10 الضغط النفسي المُدرَك وفق التقييم الذاتي. ولا يقدّم تشخيصًا أو حدودًا فاصلة للدرجات.';

  @override
  String get healthStressDailyLogTitle => 'سجل التوتر اليومي';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان ($count)',
      one: 'سجل واحد',
      zero: '$count سجل',
    );
    return 'هذا الأسبوع: $_temp0، $average';
  }

  @override
  String get healthStressDailyHint =>
      'إدخال يومي سريع (0–10). يُستخدم عند عدم توافر PSS-10.';

  @override
  String get healthStressLogToday => 'تسجيل توتر اليوم';

  @override
  String get healthStressBreathworkTitle => 'التنفّس والتأمل';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'جلسات هذا الأسبوع: $_temp0';
  }

  @override
  String get healthStressBreathworkNote =>
      'معدِّل سلوكي: يضيف حتى +5 إلى درجة التوتر (حد أقصى)';

  @override
  String get healthStressMoodTitle => 'المزاج والإدراك';

  @override
  String get healthStressMoodEmpty =>
      'لا توجد سجلات مزاج في هذه الفترة. سجّل مزاجك من شاشة اليوم.';

  @override
  String get healthStressMoodSummaryTitle => 'ملخّص المزاج';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'سجلات المزاج في هذه الفترة: $_temp0';
  }

  @override
  String get healthStressCorrelationTitle => 'رؤى الارتباطات';

  @override
  String get healthStressCorrelationEmpty =>
      'ستظهر هنا ارتباطات التوتر والنوم وHRV عند توافر بيانات كافية.';

  @override
  String get healthStressCorrelationNote =>
      'الارتباط لا يعني السببية. هذه أنماط ملاحَظة فقط.';

  @override
  String get healthPss10ResultDisclaimer =>
      'تعكس هذه الدرجة توترك المُدرَك خلال الشهر الماضي. وهي ليست تشخيصًا سريريًا. إذا كنت تعاني توترًا كبيرًا، ففكّر في التحدث مع مختص في الرعاية الصحية.';

  @override
  String get healthPss10Reference =>
      'المرجع: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'أبدًا';

  @override
  String get healthPss10OptionAlmostNever => 'نادرًا جدًا';

  @override
  String get healthPss10OptionSometimes => 'أحيانًا';

  @override
  String get healthPss10OptionFairlyOften => 'كثيرًا نسبيًا';

  @override
  String get healthPss10OptionVeryOften => 'كثيرًا جدًا';

  @override
  String get healthPss10Question1 =>
      'خلال الشهر الماضي، كم مرة انزعجت بسبب أمر حدث بصورة غير متوقعة؟';

  @override
  String get healthPss10Question2 =>
      'خلال الشهر الماضي، كم مرة شعرت أنك غير قادر على التحكّم في الأمور المهمة في حياتك؟';

  @override
  String get healthPss10Question3 =>
      'خلال الشهر الماضي، كم مرة شعرت بالعصبية والتوتر؟';

  @override
  String get healthPss10Question4 =>
      'خلال الشهر الماضي، كم مرة شعرت بالثقة في قدرتك على التعامل مع مشكلاتك الشخصية؟';

  @override
  String get healthPss10Question5 =>
      'خلال الشهر الماضي، كم مرة شعرت أن الأمور تسير كما تريد؟';

  @override
  String get healthPss10Question6 =>
      'خلال الشهر الماضي، كم مرة وجدت أنك لا تستطيع التعامل مع جميع الأمور التي ينبغي عليك القيام بها؟';

  @override
  String get healthPss10Question7 =>
      'خلال الشهر الماضي، كم مرة استطعت السيطرة على ما يثير انزعاجك في حياتك؟';

  @override
  String get healthPss10Question8 =>
      'خلال الشهر الماضي، كم مرة شعرت أنك مسيطر على الأمور؟';

  @override
  String get healthPss10Question9 =>
      'خلال الشهر الماضي، كم مرة غضبت بسبب أمور خارجة عن سيطرتك؟';

  @override
  String get healthPss10Question10 =>
      'خلال الشهر الماضي، كم مرة شعرت أن الصعوبات تتراكم إلى حد لا تستطيع التغلب عليها؟';

  @override
  String get healthTimelinePreventiveTitle => 'الفحوص الوقائية';

  @override
  String get healthTimelineDueOverdue => 'مستحقة / متأخرة';

  @override
  String get healthTimelineUpcoming => 'قادمة';

  @override
  String get healthTimelineHistory => 'السجل';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      'تذكيرات عامة للتوعية الصحية. استشر مقدم الرعاية الصحية للحصول على توصيات مخصّصة.';

  @override
  String get healthAnalyticsCorrelationTitle => 'مصفوفة الارتباطات';

  @override
  String get healthAnalyticsNeedsMoreData =>
      'يحتاج التحليل إلى بيانات لبضعة أسابيع على الأقل';

  @override
  String get healthAnalyticsPerformanceTitle => 'تحليل الأداء';

  @override
  String get healthAnalyticsNoPerformanceIssues => 'لم تُرصَد مشكلات أداء';

  @override
  String get healthAnalyticsDeficiencyTitle => 'رصد النقص';

  @override
  String get healthAnalyticsNoDeficiencies => 'لم يُرصَد نقص';

  @override
  String get healthAnalyticsInjuryTitle => 'توقّع الإصابات';

  @override
  String get healthAnalyticsLoadError => 'تعذّر تحميل البيانات';

  @override
  String get healthFitnessLoadError => 'تعذّر تحميل البيانات';

  @override
  String get educationAnalyticsEmpty =>
      'لا يوجد نشاط دراسي بعد. تظهر تحليلاتك هنا بعد إضافة مواد وتسجيل جلسات.';

  @override
  String get educationAnalyticsNoSubjects =>
      'لا توجد دراسة مسجّلة في هذه الفترة.';

  @override
  String get educationAnalyticsError => 'تعذّر تحميل التحليلات.';

  @override
  String get educationAnalyticsUnitHours => 'س';

  @override
  String get educationAnalyticsUnitDays => 'أيام';

  @override
  String get trackersTitle => 'القياسات';

  @override
  String get trackersAddTooltip => 'إضافة قياس';

  @override
  String get trackersSegmentActive => 'نشط';

  @override
  String get trackersSegmentArchived => 'مؤرشف';

  @override
  String get trackersEmptyActive => 'لا توجد قياسات بعد.';

  @override
  String get trackersEmptyArchived => 'لا توجد قياسات مؤرشفة.';

  @override
  String get trackersMenuEdit => 'تعديل';

  @override
  String get trackersMenuPin => 'تثبيت';

  @override
  String get trackersMenuUnpin => 'إلغاء التثبيت';

  @override
  String get trackersMenuMoveUp => 'نقل المثبّت إلى الأعلى';

  @override
  String get trackersMenuMoveDown => 'نقل المثبّت إلى الأسفل';

  @override
  String get trackersMenuArchive => 'أرشفة';

  @override
  String get trackersMenuUnarchive => 'إزالة من الأرشيف';

  @override
  String get trackersMaxPinned => 'ستة عناصر مثبّتة كحد أقصى';

  @override
  String get trackersInvalidTarget => 'قيمة هدف غير صالحة';

  @override
  String get trackersSheetNewTitle => 'قياس جديد';

  @override
  String get trackersSheetEditTitle => 'تعديل القياس';

  @override
  String get trackersFieldTitle => 'العنوان';

  @override
  String get trackersFieldValueType => 'نوع القيمة';

  @override
  String get trackersFieldUnit => 'الوحدة (اختياري)';

  @override
  String get trackersFieldEnableTarget => 'تفعيل الهدف';

  @override
  String get trackersFieldTargetValue => 'القيمة المستهدفة';

  @override
  String get trackersFieldTargetDirection => 'اتجاه الهدف';

  @override
  String get trackersFieldAggregation => 'التجميع';

  @override
  String get trackersFieldScaleMin => 'الحد الأدنى للمقياس';

  @override
  String get trackersFieldScaleMax => 'الحد الأقصى للمقياس';

  @override
  String get trackersFieldIcon => 'الأيقونة';

  @override
  String get trackersFieldColor => 'اللون';

  @override
  String get trackersDirectionAtLeast => 'على الأقل';

  @override
  String get trackersDirectionAtMost => 'على الأكثر';

  @override
  String get trackersDirectionExact => 'مطابق تمامًا';

  @override
  String get trackersAggregationSum => 'المجموع';

  @override
  String get trackersAggregationAverage => 'المتوسط';

  @override
  String get trackersAggregationLast => 'الأخير';

  @override
  String get trackersButtonCancel => 'إلغاء';

  @override
  String get trackersButtonSave => 'حفظ';

  @override
  String get trackersTypeBoolean => 'نعم/لا';

  @override
  String get trackersTypeText => 'نص';

  @override
  String get trackersTypeScale => 'مقياس';

  @override
  String get trackersTypeNumeric => 'عددي';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return 'عددي ($unit)';
  }

  @override
  String get trackersIconFitness => 'اللياقة';

  @override
  String get trackersIconFood => 'الطعام';

  @override
  String get trackersIconMoney => 'المال';

  @override
  String get trackersIconRead => 'قراءة';

  @override
  String get trackersIconMood => 'المزاج';

  @override
  String get trackersIconWater => 'الماء';

  @override
  String get trackersIconSleep => 'النوم';

  @override
  String get trackersIconCheck => 'علامة إنجاز';

  @override
  String get trackersIconStar => 'نجمة';

  @override
  String get trackersColorDefault => 'افتراضي';

  @override
  String get trackersColorBlue => 'أزرق';

  @override
  String get trackersColorGreen => 'أخضر';

  @override
  String get trackersColorOrange => 'برتقالي';

  @override
  String get trackersColorPurple => 'بنفسجي';

  @override
  String get trackersColorPink => 'وردي';

  @override
  String get trackersColorRed => 'أحمر';

  @override
  String get trackersColorTeal => 'أخضر مزرق';

  @override
  String get trackerDetailDeletedEntriesTitle => 'السجلات المحذوفة';

  @override
  String get trackerDetailDeletedEntriesEmpty =>
      'لا توجد سجلات محذوفة لاستعادتها.';

  @override
  String get trackerDetailRestoreEntry => 'استعادة';

  @override
  String get trackerDetailRestoreExplanation =>
      'تعيد الاستعادة القيمة والتاريخ والملاحظة نفسها إلى هذا القياس.';

  @override
  String get trackerDetailTitle => 'قياس';

  @override
  String get trackerDetailNotFound => 'لم يُعثَر على القياس';

  @override
  String get trackerDetailAddEntryTooltip => 'إضافة سجل';

  @override
  String get trackerDetailEmptyEntries => 'لا توجد سجلات بعد.';

  @override
  String get trackerDetailMenuEdit => 'تعديل';

  @override
  String get trackerDetailMenuDelete => 'حذف';

  @override
  String get trackerDetailDeleteDialogTitle => 'هل تريد حذف السجل؟';

  @override
  String get trackerDetailDeleteDialogBody => 'سيُزيل هذا السجل من قياسك.';

  @override
  String get trackerDetailButtonCancel => 'إلغاء';

  @override
  String get trackerDetailButtonDelete => 'حذف';

  @override
  String get trackerDetailButtonSave => 'حفظ';

  @override
  String get trackerDetailEntrySheetNewTitle => 'سجل جديد';

  @override
  String get trackerDetailEntrySheetEditTitle => 'تعديل السجل';

  @override
  String get trackerDetailPickDate => 'اختيار التاريخ';

  @override
  String get trackerDetailPickTime => 'اختيار الوقت';

  @override
  String get trackerDetailEntryDone => 'تم';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return 'القيمة ($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => 'نص';

  @override
  String get trackerDetailEntryFieldValue => 'القيمة';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return 'القيمة ($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => 'ملاحظة (اختياري)';

  @override
  String get trackerDetailValueDone => 'تم';

  @override
  String get trackerDetailValueNotDone => 'غير منجز';

  @override
  String get trackerDetailValueText => 'نص';

  @override
  String get trackerDetailTypeBoolean => 'نعم/لا';

  @override
  String get trackerDetailTypeText => 'نص';

  @override
  String get trackerDetailTypeScale => 'مقياس';

  @override
  String get trackerDetailTypeNumeric => 'عددي';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return 'عددي ($unit)';
  }

  @override
  String get archiveTitle => 'مركز الأرشيف';

  @override
  String get archiveActionCancel => 'إلغاء';

  @override
  String get archiveActionSelect => 'اختيار';

  @override
  String get archiveSearchLabel => 'البحث في الفئات المؤرشفة';

  @override
  String get archiveEmptyTitle => 'لا توجد فئات مؤرشفة';

  @override
  String get archiveEmptyMessage => 'ستظهر الفئات المؤرشفة هنا.';

  @override
  String archiveArchivedOn(String date) {
    return 'الأرشفة: $date';
  }

  @override
  String get archiveMenuUnarchive => 'إزالة من الأرشيف';

  @override
  String get archiveMenuDeletePermanently => 'حذف نهائي';

  @override
  String archiveSelectedCount(int count) {
    return 'المحدّد: $count';
  }

  @override
  String get archiveBulkDelete => 'حذف';

  @override
  String archiveBulkUnarchive(int count) {
    return 'إزالة من الأرشيف ($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return 'هل تريد إزالة «$title» من الأرشيف؟';
  }

  @override
  String get archiveUnarchiveManyTitle =>
      'هل تريد إزالة الفئات المحدّدة من الأرشيف؟';

  @override
  String get archiveDialogCancel => 'إلغاء';

  @override
  String get archiveDialogUnarchive => 'إزالة من الأرشيف';

  @override
  String get archiveDialogDeletePermanently => 'حذف نهائي';

  @override
  String archiveDeleteOneTitle(String title) {
    return 'هل تريد حذف «$title» نهائيًا؟';
  }

  @override
  String get archiveDeleteOneBody =>
      'لا يمكن التراجع عن هذا الإجراء. سيُحذف هذا القياس وسجلاته وخططه. يتطلّب الحذف السحابي اتصالًا ويظل معلّقًا حتى تأكيده.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة',
      many: '$count فئة',
      few: '$count فئات',
      two: 'فئتين ($count)',
      one: 'فئة واحدة',
      zero: '$count فئة',
    );
    return 'هل تريد حذف $_temp0 نهائيًا؟';
  }

  @override
  String get archiveDeleteManyBody =>
      'لا يمكن التراجع عن هذا الإجراء. ستُحذف هذه القياسات وسجلاتها وخططها. يتطلّب الحذف السحابي اتصالًا ويظل معلّقًا حتى تأكيده.';

  @override
  String get archiveRemotePending =>
      'لم يُؤكَّد الحذف السحابي بعد. اتصل بالإنترنت وأعِد المحاولة.';

  @override
  String get archiveDeletedLocally =>
      'حُذف من هذا الجهاز. الحذف السحابي معلّق.';

  @override
  String get archiveRemoteConfirmed => 'تم تأكيد الحذف السحابي.';

  @override
  String get archiveSelectionChanged =>
      'تغيّر الأرشيف. راجع اختيارك وحاول مجددًا.';

  @override
  String get archiveSnackRestored => 'تمت الاستعادة';

  @override
  String get archiveSnackDeleted => 'حُذف نهائيًا';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'الفئات المحذوفة نهائيًا: $_temp0';
  }

  @override
  String get archiveDateToday => 'اليوم';

  @override
  String get archiveDateYesterday => 'أمس';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومين ($count)',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return 'قبل $_temp0';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return 'في $day/$month/$year';
  }

  @override
  String get exportTitle => 'تصدير';

  @override
  String get exportSectionFormat => 'الصيغة';

  @override
  String get exportSectionCategory => 'الفئة';

  @override
  String get exportSectionDateRange => 'النطاق الزمني';

  @override
  String get exportSectionPreview => 'معاينة';

  @override
  String get exportAllCategories => 'جميع الفئات';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title (مؤرشف)';
  }

  @override
  String get exportFieldCategory => 'الفئة';

  @override
  String get exportIncludeArchived => 'تضمين الفئات المؤرشفة';

  @override
  String get exportRangeCustom => 'مخصّص';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان ($count)',
      one: 'سجل واحد',
      zero: '$count سجل',
    );
    return 'سيُصدَّر $_temp0';
  }

  @override
  String exportPreviewSkipped(int count) {
    return 'المدخلات غير الصالحة المتخطّاة: $count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return 'النطاق: $start ← $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'الفئة: $label';
  }

  @override
  String get exportButtonExport => 'تصدير إلى ملف';

  @override
  String get exportButtonExporting => 'جارٍ التصدير...';

  @override
  String get exportLastPathTitle => 'مسار آخر تصدير';

  @override
  String get exportCopyPath => 'نسخ المسار';

  @override
  String get exportSnackPathCopied => 'تم نسخ المسار';

  @override
  String get exportErrorTitle => 'فشل التصدير';

  @override
  String get exportSnackFailed => 'فشل التصدير';

  @override
  String get exportSnackDone => 'تم التصدير';

  @override
  String get searchTitle => 'بحث';

  @override
  String searchTabEntries(int count) {
    return 'السجلات ($count)';
  }

  @override
  String searchTabCategories(int count) {
    return 'الفئات ($count)';
  }

  @override
  String get searchLoadingTitle => 'جارٍ التحميل';

  @override
  String get searchLoadingMessage => 'جارٍ تحضير البحث…';

  @override
  String get searchTypeToSearchTitle => 'اكتب للبحث';

  @override
  String get searchEntriesHint =>
      'ابحث في السجلات بحسب الملاحظة أو القيمة أو الفئة.';

  @override
  String get searchCategoriesHint => 'ابحث في الفئات بحسب العنوان.';

  @override
  String get searchNoResultsTitle => 'لا توجد نتائج';

  @override
  String get searchNoResultsMessage => 'جرّب بحثًا آخر.';

  @override
  String get searchAreasOffNote =>
      'لا يشمل البحث السجلات في فئات الذاكرة المتوقفة.';

  @override
  String get searchAreasOffOpen => 'فتح إعدادات الذاكرة';

  @override
  String searchShowingLatest(int count) {
    return 'عرض آخر $count (حدّد البحث أكثر لرؤية المزيد)';
  }

  @override
  String get searchFieldLabel => 'بحث';

  @override
  String get searchFilterAll => 'الكل';

  @override
  String get searchFilterCustom => 'مخصّص';

  @override
  String get searchIncludeArchived => 'تضمين المؤرشف';

  @override
  String get searchFieldCategory => 'الفئة';

  @override
  String get searchAllCategories => 'جميع الفئات';

  @override
  String get searchCategoryArchived => 'مؤرشف';

  @override
  String get searchCategoryActive => 'نشط';

  @override
  String get searchErrorTitle => 'فشل تحميل البحث';

  @override
  String get healthLogsTitle => 'سجلات التطبيق التقنية';

  @override
  String get healthLogsLoadingTitle => 'جارٍ تحميل السجلات';

  @override
  String get healthLogsLoadingMessage =>
      'جارٍ جلب سجلات التطبيق التقنية الأخيرة...';

  @override
  String get healthLogsErrorTitle => 'فشل تحميل السجلات';

  @override
  String get healthLogsRetry => 'إعادة المحاولة';

  @override
  String get healthLogsFilterAll => 'الكل';

  @override
  String get healthLogsFilterError => 'خطأ';

  @override
  String get healthLogsFilterWarn => 'تحذير';

  @override
  String get healthLogsFilterInfo => 'معلومة';

  @override
  String get healthLogsCopy => 'نسخ';

  @override
  String get healthLogsExport => 'تصدير';

  @override
  String get healthLogsClear => 'مسح';

  @override
  String healthLogsShowingLatest(int count) {
    return 'عرض آخر $count';
  }

  @override
  String get healthLogsEmptyTitle => 'لا توجد سجلات بعد';

  @override
  String get healthLogsEmptyMessage => 'ستظهر سجلات التطبيق التقنية هنا.';

  @override
  String get healthLogsEmptyFilterTitle => 'لا توجد سجلات لهذا المرشح';

  @override
  String get healthLogsEmptyFilterMessage => 'جرّب مرشحًا آخر.';

  @override
  String get healthLogsSnackCopied => 'تم النسخ';

  @override
  String get healthLogsExportUnsupported => 'التصدير غير مدعوم بعد';

  @override
  String healthLogsExportedTo(String path) {
    return 'تم التصدير إلى $path';
  }

  @override
  String get healthLogsExportFailed => 'فشل التصدير';

  @override
  String get healthLogsClearDialogTitle =>
      'هل تريد مسح جميع سجلات التطبيق التقنية؟';

  @override
  String get healthLogsClearDialogBody =>
      'سيؤدي هذا إلى إزالة جميع سجلات التطبيق التقنية نهائيًا.';

  @override
  String get healthLogsDialogCancel => 'إلغاء';

  @override
  String get healthLogsDialogClear => 'مسح';

  @override
  String get healthLogsSnackCleared => 'تم مسح السجلات';

  @override
  String get calendarTitle => 'الأرشيف';

  @override
  String get calendarEmptyDay => 'لا توجد سجلات لهذا اليوم.';

  @override
  String get calendarUnknownLabel => 'غير معروف';

  @override
  String calendarKcal(int calories) {
    return '$calories سعرة حرارية';
  }

  @override
  String monthlyTitle(int year, String month) {
    return 'شهري • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => 'السابق';

  @override
  String get monthlyNextTooltip => 'التالي';

  @override
  String monthlyBestStreak(int count) {
    return 'أفضل سلسلة استمرار: $count';
  }

  @override
  String get monthlyWeekdayMon => 'الإثنين';

  @override
  String get monthlyWeekdayTue => 'الثلاثاء';

  @override
  String get monthlyWeekdayWed => 'الأربعاء';

  @override
  String get monthlyWeekdayThu => 'الخميس';

  @override
  String get monthlyWeekdayFri => 'الجمعة';

  @override
  String get monthlyWeekdaySat => 'السبت';

  @override
  String get monthlyWeekdaySun => 'الأحد';

  @override
  String monthlyDayDone(int done, int total) {
    return 'المنجز: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'عدد المؤشرات: $_temp0';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      many: '$hours',
      few: '$hours',
      two: '$hours',
      one: '$hours',
      zero: '$hours',
    );
    return '$_temp0 س';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      many: '$weeks',
      few: '$weeks',
      two: '$weeks',
      one: '$weeks',
      zero: '$weeks',
    );
    return 'الأسابيع: $_temp0';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان ($days)',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return '$_temp0 / أسبوع';
  }

  @override
  String get templatesMetaFastCycle => 'دورة سريعة';

  @override
  String get templatesMetaSustainable => 'قابل للاستمرار';

  @override
  String get templatesMetaLowCarbGrams => 'أقل من 100 غ كربوهيدرات';

  @override
  String get templatesMetaMinuteRange => '45–60 دقيقة';

  @override
  String get templatesMetaDaily => 'يومي';

  @override
  String get templatesDomainBloodwork => 'الدم';

  @override
  String get templatesDomainBreathing => 'التنفّس';

  @override
  String get templatesDomainRoutine => 'روتين';

  @override
  String get templatesDomainDiet => 'النظام الغذائي';

  @override
  String get templatesDomainWorkout => 'حصة تمرين';

  @override
  String get templatesDomainSleep => 'النوم';

  @override
  String get templatesBreathingBoxTitle => 'التنفّس المربّع';

  @override
  String get templatesBreathingBoxTagline => 'التوازن والتركيز';

  @override
  String get templatesBreathing478Title => 'تقنية 4-7-8';

  @override
  String get templatesBreathing478Tagline => 'الهدوء قبل النوم';

  @override
  String get templatesBreathingCoherentTitle => 'التنفّس المتناغم';

  @override
  String get templatesBreathingCoherentTagline => 'تباين معدل ضربات القلب';

  @override
  String get templatesBreathingTriangleTitle => 'التنفّس المثلث';

  @override
  String get templatesBreathingTriangleTagline => 'بداية بسيطة';

  @override
  String get templatesBreathingExtendedTitle => 'إطالة الزفير';

  @override
  String get templatesBreathingExtendedTagline => 'تنشيط الجهاز نظير الودي';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => 'الطاقة والقدرة على التحمّل';

  @override
  String get templatesRoutineMorningTitle => 'روتين الصباح';

  @override
  String get templatesRoutineMorningTagline => 'بداية يوم مثالي';

  @override
  String get templatesRoutineEveningTitle => 'روتين المساء';

  @override
  String get templatesRoutineEveningTagline => 'الراحة والاستعداد';

  @override
  String get templatesRoutineDeepWorkTitle => 'فترة عمل عميق';

  @override
  String get templatesRoutineDeepWorkTagline => 'جلسة تركيز لمدة 90 دقيقة';

  @override
  String get templatesDietMediterraneanTitle => 'حمية البحر الأبيض المتوسط';

  @override
  String get templatesDietMediterraneanTagline => 'توازن طويل الأمد';

  @override
  String get templatesDietLowCarbTitle => 'منخفض الكربوهيدرات';

  @override
  String get templatesDietLowCarbTagline => 'التحكّم في سكر الدم';

  @override
  String get templatesDietFasting168Title => 'الصيام المتقطع 16/8';

  @override
  String get templatesDietFasting168Tagline => 'المرونة الأيضية';

  @override
  String get templatesWorkoutPplTitle => 'دفع / سحب / أرجل';

  @override
  String get templatesWorkoutPplTagline => 'تضخّم عضلي تقليدي';

  @override
  String get templatesWorkoutFullBodyTitle => 'الجسم بالكامل';

  @override
  String get templatesWorkoutFullBodyTagline => 'مستوى مبتدئ';

  @override
  String get templatesWorkoutZone2Title => 'تمارين القلب في المنطقة الثانية';

  @override
  String get templatesWorkoutZone2Tagline => 'قدرة الميتوكوندريا';

  @override
  String get templatesSleepHygieneTitle => 'بروتوكول عادات النوم الصحية';

  @override
  String get templatesSleepHygieneTagline => 'إعادة ضبط الإيقاع اليومي';

  @override
  String get templatesSleepBlueLightTitle => 'تقليل الضوء الأزرق';

  @override
  String get templatesSleepBlueLightTagline => 'حماية الميلاتونين';

  @override
  String get todayMoodTrendEmpty =>
      'لا توجد سجلات مزاج بعد. ابدأ بتسجيل اليوم.';

  @override
  String get todayMoodSaveError => 'تعذّر الحفظ. يرجى المحاولة مجددًا.';

  @override
  String get todayMoodEmotionHappy => 'سعيد';

  @override
  String get todayMoodEmotionPeaceful => 'مطمئن';

  @override
  String get todayMoodEmotionMotivated => 'متحمّس';

  @override
  String get todayMoodEmotionWorried => 'قلق';

  @override
  String get todayMoodEmotionStressed => 'متوتر';

  @override
  String get todayMoodEmotionTired => 'متعب';

  @override
  String get todayMoodEmotionSad => 'حزين';

  @override
  String get todayMoodEmotionAngry => 'غاضب';

  @override
  String get todayMoodEmotionFocused => 'مركّز';

  @override
  String get todayMoodEmotionJoyful => 'مبتهج';

  @override
  String get todayMoodEmotionGrateful => 'ممتن';

  @override
  String get todayMoodEmotionAnxious => 'يشعر بالقلق';

  @override
  String get todayMoodTriggerWork => 'العمل';

  @override
  String get todayMoodTriggerFamily => 'الأسرة';

  @override
  String get todayMoodTriggerHealth => 'الصحة';

  @override
  String get todayMoodTriggerMoney => 'المال';

  @override
  String get todayMoodTriggerRelationship => 'العلاقة';

  @override
  String get todayMoodTriggerSleep => 'النوم';

  @override
  String get todayMoodTriggerOther => 'أخرى';

  @override
  String get lifeMeditationOutlineNote =>
      'هذا مخطّط للبرنامج؛ اتبع الخطوات أعلاه وفق وتيرتك.';

  @override
  String get financePortfolioEmptyTitle => 'لم تضف أي أصول بعد.';

  @override
  String get financePortfolioEmptyBody =>
      'أدخل القيمة الحالية لأصولك؛ ليظهر هنا صافي الثروة وتوزيع الأصول.';

  @override
  String get financePortfolioAddAssetButton => 'إضافة أصل';

  @override
  String get financePortfolioFormAddTitle => 'إضافة أصل';

  @override
  String get financePortfolioFormEditTitle => 'تعديل الأصل';

  @override
  String get financePortfolioFieldName => 'اسم الأصل';

  @override
  String get financePortfolioFieldType => 'النوع (مثل نقد أو ذهب أو صندوق)';

  @override
  String get financePortfolioFieldValue => 'القيمة الحالية';

  @override
  String get financeFormSaveButton => 'حفظ';

  @override
  String get financeFormDeleteButton => 'حذف';

  @override
  String get financeAssetTypeOther => 'أخرى';

  @override
  String get financeBudgetEmptyTitle => 'لم تضف أي ميزانيات بعد.';

  @override
  String get financeBudgetEmptyBody =>
      'حدّد حدًا شهريًا لكل فئة؛ ويُحسب إنفاقك تلقائيًا من المعاملات الفعلية.';

  @override
  String get financeBudgetAddButton => 'إضافة ميزانية';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total من الميزانية';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return 'استُخدم $percent٪';
  }

  @override
  String get financeBudgetFormAddTitle => 'إضافة ميزانية';

  @override
  String get financeBudgetFormEditTitle => 'تعديل الميزانية';

  @override
  String get financeBudgetFieldCategory => 'الفئة';

  @override
  String get financeBudgetFieldLimit => 'الحد الشهري';

  @override
  String get financeGoalsEmptyTitle => 'لم تضف أي أهداف بعد.';

  @override
  String get financeGoalsEmptyBody =>
      'حدّد هدفًا للادخار؛ وسنتتبّع تقدّمك والموعد المتوقع لإنجازه.';

  @override
  String get financeGoalsAddButton => 'إضافة هدف';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'الأهداف النشطة: $_temp0 · المتوسط';
  }

  @override
  String get financeGoalsEtaCompleted => 'مكتمل';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      many: '$months',
      few: '$months',
      two: '$months',
      one: '$months',
      zero: '$months',
    );
    return 'الأشهر المتبقية: نحو $_temp0 · $amount/شهر';
  }

  @override
  String get financeGoalsEtaNoContribution => 'لم تُحدَّد مساهمة شهرية';

  @override
  String get financeGoalsFormAddTitle => 'إضافة هدف';

  @override
  String get financeGoalsFormEditTitle => 'تعديل الهدف';

  @override
  String get financeGoalsFieldName => 'اسم الهدف';

  @override
  String get financeGoalsFieldTarget => 'المبلغ المستهدف';

  @override
  String get financeGoalsFieldCurrent => 'المبلغ الحالي';

  @override
  String get financeGoalsFieldMonthly => 'المساهمة الشهرية';

  @override
  String get financeSubsEmptyTitle => 'لم تضف أي اشتراكات بعد.';

  @override
  String get financeSubsEmptyBody =>
      'أضف اشتراكاتك النشطة؛ لتطّلع على تكلفتها الشهرية الإجمالية في مكان واحد.';

  @override
  String get financeSubsAddSubscriptionButton => 'إضافة اشتراك';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'الاشتراكات النشطة: $_temp0';
  }

  @override
  String get financeSubsPerMonth => '/ شهر';

  @override
  String get financeSubsPerYear => '/ سنة';

  @override
  String get financeSubsFormAddTitle => 'إضافة اشتراك';

  @override
  String get financeSubsFormEditTitle => 'تعديل الاشتراك';

  @override
  String get financeSubsFieldName => 'الاسم';

  @override
  String get financeSubsFieldAmount => 'المبلغ';

  @override
  String get financeSubsFieldCategory => 'الفئة (مثل الترفيه)';

  @override
  String get financeSubsPeriodMonthly => 'شهري';

  @override
  String get financeSubsPeriodYearly => 'سنوي';

  @override
  String get diagnosticsTopBarLabel => 'الإعدادات · التشخيصات';

  @override
  String get diagnosticsTitle => 'التشخيصات';

  @override
  String get diagnosticsIntro =>
      'يحتوي هذا الملف على معلومات تقنية وسجلات حديثة؛ ويُستخدم لاستكشاف المشكلات وإصلاحها.';

  @override
  String get diagnosticsGenerating => 'جارٍ الإنشاء...';

  @override
  String get diagnosticsGenerateExport => 'إنشاء وتصدير';

  @override
  String get diagnosticsExportFailed => 'فشل التصدير';

  @override
  String get diagnosticsExportSuccess => 'تم تصدير التشخيصات';

  @override
  String get diagnosticsLastGenerated => 'آخر إنشاء';

  @override
  String get diagnosticsCopyPath => 'نسخ المسار';

  @override
  String get diagnosticsPathCopied => 'تم نسخ المسار';

  @override
  String get aiJournalTitle => 'إدخال سريع';

  @override
  String get aiJournalInstruction => 'أخبرني بما فعلته اليوم وسأسجّله لك.';

  @override
  String get aiJournalHint =>
      'مثل: «تمرّنت 45 دقيقة، وأكلت سلطة دجاج بنحو 500 سعرة، وشربت لترَين من الماء، ودرست الرياضيات 30 دقيقة»';

  @override
  String get aiJournalSubmitButton => 'تحليل وتسجيل';

  @override
  String get aiJournalStatusAnalyzing => 'جارٍ التحليل…';

  @override
  String get aiJournalStatusApplying => 'جارٍ التطبيق…';

  @override
  String get aiJournalStatusCancelled => 'تم الإلغاء.';

  @override
  String get aiJournalNothingApplied =>
      'تعذّر حفظ أي شيء؛ وما زال نصك هنا. حاول مجددًا أو سجّله يدويًا.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'الإجراءات المُطبَّقة: $_temp0';
  }

  @override
  String get aiJournalCloudDisabled =>
      'الذكاء الاصطناعي غير مفعّل. يُحتفَظ بنصك؛ ويظل الإدخال اليدوي متاحًا.';

  @override
  String get healthNoTrainingYet =>
      'لم يُسجَّل تدريب بعد. استخدم زر الإضافة لتسجيل جلستك الأولى.';

  @override
  String get healthNoBodyDataYet => 'لا توجد بيانات لتركيب الجسم بعد.';

  @override
  String get healthNoNutritionYet =>
      'لم تُسجَّل تغذية بعد. استخدم زر الإضافة لتسجيل وجبتك الأولى.';

  @override
  String get healthNoMealsLogged => 'لم تُسجَّل وجبات اليوم.';

  @override
  String get healthBiologyTopBarLabel => 'الصحة · الأحياء';

  @override
  String get healthNoVitalsYet =>
      'لا توجد قياسات حيوية بعد. استخدم زر الإضافة لتسجيل قراءتك الأولى.';

  @override
  String get healthNoBloodPanelYet => 'لم يُسجَّل تحليل دم بعد.';

  @override
  String get healthNoNutrientPanelYet => 'لم يُسجَّل تحليل مغذّيات بعد.';

  @override
  String get healthSupplementStackTitle => 'مكمّلات اليوم';

  @override
  String get archivedCatsTitle => 'الفئات المؤرشفة';

  @override
  String get archivedCatsEmptyTitle => 'لا توجد عناوين مؤرشفة';

  @override
  String get archivedCatsEmptyMessage => 'أرشف فئة لتظهر هنا.';

  @override
  String get archivedCatsErrorTitle => 'فشل تحميل الفئات المؤرشفة';

  @override
  String get archivedCatsErrorMessage => 'يرجى المحاولة مجددًا.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return 'الوحدة: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'إزالة من الأرشيف';

  @override
  String get archivedCatsUnarchivedSnack => 'أُزيلت الفئة من الأرشيف';

  @override
  String get archivedCatsActionFailedSnack => 'فشل الإجراء';

  @override
  String get archivedCatsTypeBoolean => 'نعم/لا';

  @override
  String get archivedCatsTypeText => 'نص';

  @override
  String get archivedCatsTypeScale => 'مقياس';

  @override
  String get archivedCatsTypeNumeric => 'عددي';

  @override
  String get sysRecoverySecurityWarning => 'تحذير أمني';

  @override
  String get sysRecoveryDbFailed => 'تعذّر فتح قاعدة البيانات.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      'لا يستطيع التطبيق الوصول إلى مفتاح أمان بياناتك الآن. أعِد المحاولة عند إتاحة التخزين الآمن، أو تواصل مع الدعم. إعادة ضبط البيانات المحلية لن تُعيد الوصول إلى المفتاح.';

  @override
  String get sysRecoveryTemporaryFault =>
      'لا تزال بياناتك على هذا الهاتف. وفّر مساحة تخزين أو انتظر قليلًا، ثم حاول مجددًا. إذا استمرت المشكلة، فتواصل مع الدعم.';

  @override
  String get sysRecoveryResetUnfinished =>
      'لم تكتمل إعادة الضبط. ربما حُذفت بعض البيانات بالفعل. ستؤدي المتابعة إلى حذف الباقي.';

  @override
  String get sysRecoveryFaultPersists =>
      'تعذّر على التطبيق فتح بياناتك في عدة مرات تشغيل. لا تزال البيانات على هذا الهاتف. أعد تشغيل الهاتف أولًا، وحدّث التطبيق، ثم حاول مجددًا. إذا لم ينجح ذلك، فتواصل مع الدعم أو أعد الضبط وابدأ من جديد.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'لا تزال بياناتك على هذا الهاتف، لكن مفتاح الأمان الخاص بها لم ينتقل معها عند نسخ الهاتف احتياطيًا أو تبديله.\n\nعلى هاتفك القديم، حدّث التطبيق وأنشئ ملف نقل عبر “$feature” في الإعدادات. أو أعد إعداد هذا الهاتف من نسخة احتياطية مشفّرة على الكمبيوتر.\n\nإذا لم يعد الهاتف القديم بحوزتك، فلا يمكن فتح هذه البيانات. يمكنك إعادة الضبط والبدء من جديد.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'لا تزال بياناتك على هذا الهاتف، لكن مفتاح الأمان الخاص بها لم ينتقل معها عند نسخ الهاتف احتياطيًا أو تبديله.\n\nعلى هاتفك القديم، حدّث التطبيق وأنشئ ملف نقل عبر “$feature” في الإعدادات.\n\nإذا لم يعد الهاتف القديم بحوزتك، فلا يمكن فتح هذه البيانات. يمكنك إعادة الضبط والبدء من جديد.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'تؤدي إعادة الضبط إلى حذف البيانات الموجودة على هذا الهاتف نهائيًا، ولا يمكن التراجع عن ذلك.';

  @override
  String get sysRecoveryRetry => 'المحاولة مجددًا';

  @override
  String get sysRecoveryResetLocalDestructive =>
      'إعادة ضبط البيانات المحلية (إجراء مدمّر)';

  @override
  String get sysRecoveryResetTitle =>
      'هل تريد إعادة ضبط جميع البيانات المحلية؟';

  @override
  String get sysRecoveryResetWarning =>
      'سيحذف هذا نهائيًا جميع بياناتك الصحية والمالية والشخصية المحلية.';

  @override
  String get sysRecoveryResetIrreversible => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get sysRecoveryCancel => 'إلغاء';

  @override
  String get sysRecoveryResetEverything => 'إعادة ضبط كل شيء';

  @override
  String get sysRecoveryConfirmTitle => 'تأكيد إعادة الضبط';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return 'يرجى كتابة «$token» للتأكيد:';
  }

  @override
  String get sysRecoveryConfirm => 'تأكيد';

  @override
  String get safeRecoveryCriticalError => 'خطأ حرج';

  @override
  String get safeRecoveryHeadline => 'حدث خطأ ما.';

  @override
  String get safeRecoveryQuote =>
      '«لا يستطيع LifeOS المتابعة بأمان. حاول إعادة تشغيل التطبيق».';

  @override
  String get safeRecoveryRestart => 'أعِد تشغيل التطبيق';

  @override
  String get safeRecoveryResetLocal => 'إعادة ضبط البيانات المحلية';

  @override
  String get safeRecoveryResetDialogTitle => 'هل تريد إعادة ضبط البيانات؟';

  @override
  String get safeRecoveryResetDialogBody =>
      'ستُحذف جميع البيانات المحلية. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get safeRecoveryResetDialogCancel => 'إلغاء';

  @override
  String get safeRecoveryResetDialogConfirm => 'إعادة ضبط';

  @override
  String get backFabLabel => 'رجوع';

  @override
  String get dosedTagAdd => 'إضافة';

  @override
  String get aiConfirmReviewTitle => 'مراجعة نتائج الذكاء الاصطناعي';

  @override
  String get aiConfirmActionsTitle => 'تأكيد الإجراءات';

  @override
  String aiConfirmConfidence(int percent) {
    return 'الثقة: $percent٪';
  }

  @override
  String get aiConfirmCancel => 'إلغاء';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تطبيق $count إجراء',
      many: 'تطبيق $count إجراءً',
      few: 'تطبيق $count إجراءات',
      two: 'تطبيق إجراءين',
      one: 'تطبيق إجراء واحد',
      zero: 'تطبيق الإجراء',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty =>
      'لا توجد أهداف نشطة بعد. أنشئ هدفك الأول أعلاه.';

  @override
  String get educationPomodoroFocusTip =>
      'احمِ فترة تركيزك؛ تعامل مع أصعب مهامك في هذه الجلسة واترك المشتتات لوقت لاحق.';

  @override
  String get educationPomodoroFocusLabel => 'جلسة تركيز';

  @override
  String get educationPomodoroBreakLabel => 'استراحة';

  @override
  String get educationPomodoroSessionsEmpty => 'لا توجد سجلات دراسة اليوم.';

  @override
  String get educationPomodoroCourseLabel => 'المادة';

  @override
  String get educationPomodoroCoursePick => 'اختر مادة';

  @override
  String get educationPomodoroNoCourses =>
      'أضف مادة أولًا ليُحفَظ وقت تركيزك ويظهر في التحليلات.';

  @override
  String get educationPomodoroAddCourse => 'إضافة مادة';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر حفظ $count فترة تركيز مكتملة.',
      many: 'تعذّر حفظ $count فترة تركيز مكتملة.',
      few: 'تعذّر حفظ $count فترات تركيز مكتملة.',
      two: 'تعذّر حفظ فترتَي تركيز مكتملتين.',
      one: 'تعذّر حفظ فترة تركيز مكتملة واحدة.',
      zero: 'لا توجد فترات تركيز مكتملة غير محفوظة.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => 'المحفوظ اليوم';

  @override
  String get educationPomodoroStatusDone => 'منجز';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours س و$minutes د';
  }

  @override
  String get stressLevelOptimal => 'أمثل — مستعد';

  @override
  String get stressLevelLow => 'توتر منخفض';

  @override
  String get stressLevelModerate => 'حِمل متوسط';

  @override
  String get stressLevelHigh => 'إجهاد مرتفع';

  @override
  String get stressLevelOverreached => 'إجهاد يتجاوز القدرة';

  @override
  String get stressFactorHrv => 'HRV (RMSSD)';

  @override
  String get stressFactorRestingHr => 'النبض في الراحة';

  @override
  String get stressFactorSleepDebt => 'دين النوم';

  @override
  String get stressFactorTrainingLoad => 'الحِمل التدريبي';

  @override
  String get stressFactorNasaTlx => 'ذاتي (NASA-TLX)';

  @override
  String get recoveryLevelReady => 'جاهز';

  @override
  String get recoveryLevelModerate => 'متوسط';

  @override
  String get recoveryLevelFatigued => 'مرهق';

  @override
  String get recoveryLevelRest => 'راحة';

  @override
  String get recoveryRecHrvBelowBaseline =>
      'HRV أقل من خطك الأساسي؛ فكّر في يوم خفيف';

  @override
  String get recoveryRecHrvSuppressed =>
      'HRV منخفض بدرجة كبيرة؛ أعطِ الراحة الأولوية';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return 'النبض في الراحة مرتفع بمقدار $bpm نبضة/دقيقة';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return 'نمت $hours س فقط الليلة الماضية';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return 'دين نوم متراكم قدره $hours س';
  }

  @override
  String get recoveryRecHighTrainingLoad =>
      'حِمل تدريبي مرتفع مؤخرًا؛ راقب التعافي';

  @override
  String get recoveryRecGood => 'يبدو التعافي جيدًا؛ وأنت مستعد للتدريب';

  @override
  String get financeTodayNoTransactions => 'لا توجد معاملات اليوم.';

  @override
  String get categoriesHeading => 'الفئات';

  @override
  String get brainMoodSaveFailed => 'تعذّر الحفظ. يرجى المحاولة مجددًا.';

  @override
  String get brainMoodScaleVeryBad => 'سيئ جدًا';

  @override
  String get brainMoodScaleBad => 'سيئ';

  @override
  String get brainMoodScaleOkay => 'مقبول';

  @override
  String get brainMoodScaleGood => 'جيد';

  @override
  String get brainMoodScaleVeryGood => 'جيد جدًا';

  @override
  String get brainEnergyScaleVeryLow => 'منخفض جدًا';

  @override
  String get brainEnergyScaleLow => 'منخفض';

  @override
  String get brainEnergyScaleMedium => 'متوسط';

  @override
  String get brainEnergyScaleHigh => 'مرتفع';

  @override
  String get brainEnergyScaleVeryHigh => 'مرتفع جدًا';

  @override
  String get brainCycleSaveFailed => 'تعذّر الحفظ. يرجى المحاولة مجددًا.';

  @override
  String get brainCyclePhaseBlurbMenstrual => 'بداية الدورة. امنحي نفسك مساحة.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      'ترتفع الطاقة. وقت مناسب لأمور جديدة.';

  @override
  String get brainCyclePhaseBlurbOvulation => 'فترة ذروة الطاقة.';

  @override
  String get brainCyclePhaseBlurbLuteal => 'مرحلة تباطؤ. أعطي الراحة الأولوية.';

  @override
  String get brainCyclePhaseMenstrual => 'الحيض';

  @override
  String get brainCyclePhaseFollicular => 'المرحلة الجُريبية';

  @override
  String get brainCyclePhaseOvulation => 'الإباضة';

  @override
  String get brainCyclePhaseLuteal => 'المرحلة الأصفرية';

  @override
  String get onboardingRecoAddFailed => 'تعذّرت الإضافة. يرجى المحاولة مجددًا.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روتين',
      many: '$count روتينًا',
      few: '$count روتينات',
      two: 'روتينان ($count)',
      one: 'روتين واحد',
      zero: '$count روتين',
    );
    return '✓ أُضيف برنامج واحد و$_temp0';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count روتين',
      many: 'أُضيف $count روتينًا',
      few: 'أُضيفت $count روتينات',
      two: 'أُضيف روتينان ($count)',
      one: 'أُضيف روتين واحد',
      zero: 'أُضيف $count روتين',
    );
    return '✓ $_temp0';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => 'إعادة ضبط النوم في سبعة أيام';

  @override
  String get onboardingRecoProgramMorningReset21 =>
      'إعادة ضبط الصباح في 21 يومًا';

  @override
  String get onboardingRecoProgramHabit66 => 'عادة جديدة في 66 يومًا';

  @override
  String get todayHydrationAddButton => 'إضافة';

  @override
  String get healthInsightSleepDebtTitle => 'دين النوم المتراكم';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return 'رُصد دين نوم قدره $hours س خلال الأسبوع الماضي. توصي AASM بسبع ساعات أو أكثر كل ليلة.';
  }

  @override
  String get healthInsightSleepDebtStep1 =>
      'استهدف 30–60 دقيقة نوم إضافية في الليالي القليلة المقبلة';

  @override
  String get healthInsightSleepDebtStep2 => 'حافظ على جدول نوم ثابت';

  @override
  String get healthInsightSleepDebtStep3 =>
      'قلّل وقت الشاشة خلال الساعة السابقة للنوم';

  @override
  String get healthInsightLoadSpikeTitle => 'ارتفاع مفاجئ في الحِمل التدريبي';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return 'زاد حِملك التدريبي الأسبوعي بنسبة $percent٪ مقارنة بالأسبوع الماضي. قد تزيد الزيادة السريعة في الحِمل خطر الإصابة.';
  }

  @override
  String get healthInsightLoadSpikeStep1 => 'فكّر في جلسة أخف أو يوم تعافٍ نشط';

  @override
  String get healthInsightLoadSpikeStep2 =>
      'راقب التعب غير المعتاد أو انزعاج المفاصل';

  @override
  String get healthInsightLoadSpikeStep3 =>
      'زِد الحِمل التدريبي تدريجيًا بنسبة 10–15٪ أسبوعيًا';

  @override
  String get healthInsightStressHighTitle => 'رُصد توتر مرتفع';

  @override
  String healthInsightStressHighReason(int score) {
    return 'درجة توترك $score/100.';
  }

  @override
  String get healthInsightStressHighStep1 => 'جرّب تمرين تنفّس لخمس دقائق';

  @override
  String get healthInsightStressHighStep2 =>
      'تمشَّ قليلًا في الهواء الطلق إن أمكن';

  @override
  String get healthInsightStressHighStep3 =>
      'فكّر في تسجيل أسباب توترك لزيادة الوعي بها';

  @override
  String get healthInsightNutritionTitle => 'التغذية بعيدة عن الهدف';

  @override
  String healthInsightNutritionReason(int score) {
    return 'درجة التزامك الغذائي $score/100.';
  }

  @override
  String get healthInsightNutritionStep1 =>
      'راجع أهداف السعرات والمغذّيات الكبرى';

  @override
  String get healthInsightNutritionStep2 =>
      'خطّط وجبات اليومين أو الثلاثة المقبلة مسبقًا';

  @override
  String get healthInsightNutritionStep3 =>
      'ركّز أولًا على البروتين إذا كان التتبّع صعبًا';

  @override
  String get healthInsightCardioTitle => 'مقاييس القلب والأيض';

  @override
  String get healthInsightCardioReason =>
      'بعض مؤشرات القلب والأيض خارج النطاق الطبيعي.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return 'متوسط ضغط دمك $systolic/$diastolic mmHg خارج النطاق الطبيعي.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'قيمة HbA1c لديك $value خارج النطاق الطبيعي.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return 'متوسط ضغط دمك $systolic/$diastolic mmHg وقيمة HbA1c لديك $hba1c خارج النطاق الطبيعي.';
  }

  @override
  String get healthInsightCardioStep1 =>
      'ناقش هذه الاتجاهات مع مقدم الرعاية الصحية';

  @override
  String get healthInsightCardioStep2 => 'واصل المتابعة المنتظمة';

  @override
  String get healthInsightCardioDisclaimer =>
      'هذا ليس تشخيصًا طبيًا. يرجى استشارة مختص في الرعاية الصحية للتفسير السريري.';

  @override
  String get healthInsightSystemStrainTitleHigh => 'إجهاد الجسم مرتفع';

  @override
  String get healthInsightSystemStrainTitleElevated => 'إجهاد الجسم متزايد';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return 'درجة الإجهاد المركّبة: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor =>
      'رُصدت عدة إشارات للتوتر.';

  @override
  String get healthInsightSystemStrainStep1 =>
      'أعطِ الأولوية للنوم ثماني ساعات أو أكثر الليلة';

  @override
  String get healthInsightSystemStrainStep2 => 'فكّر في يوم راحة أو تعافٍ نشط';

  @override
  String get healthInsightSystemStrainStep3 => 'قلّل تناول الكافيين والمنبّهات';

  @override
  String get healthInsightAutonomicTitle => 'نشاط الجهاز الودي مرتفع';

  @override
  String get healthInsightAutonomicStep1 =>
      'مارس التنفّس العميق أو التنفّس المربّع (نمط 4-7-8)';

  @override
  String get healthInsightAutonomicStep2 => 'قلّل التدريب عالي الشدة مؤقتًا';

  @override
  String get healthInsightAutonomicStep3 =>
      'ركّز على تنشيط الجهاز نظير الودي: المشي في الطبيعة والتأمل';

  @override
  String get healthInsightCardioRiskTitle => 'خطر القلب والأيض مرتفع';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'درجة الخطر: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => 'حُدّدت عدة عوامل خطر.';

  @override
  String get healthInsightCardioRiskStep1 =>
      'ناقش ملف المخاطر مع مقدم الرعاية الصحية';

  @override
  String get healthInsightCardioRiskStep2 =>
      'ركّز على العوامل القابلة للتعديل: التمرين والغذاء وإدارة التوتر';

  @override
  String get healthInsightCrpSpikeTitle => 'رُصد ارتفاع مفاجئ في الالتهاب';

  @override
  String get healthInsightCrpSpikeStep1 => 'راقب الأعراض وسجّل أي مرض';

  @override
  String get healthInsightCrpSpikeStep2 => 'احرص على الراحة والتعافي الكافيين';

  @override
  String get healthInsightCrpSpikeStep3 =>
      'فكّر في إعادة فحص CRP خلال أسبوعين إلى أربعة أسابيع';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فحص مستحق',
      many: '$count فحصًا مستحقًا',
      few: '$count فحوص مستحقة',
      two: 'فحصان مستحقان',
      one: 'فحص واحد مستحق',
      zero: 'لا فحوص مستحقة',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لديك $count فحص وقائي قد يكون موعد جدولتها قد حان.',
      many: 'لديك $count فحصًا وقائيًا قد يكون موعد جدولتها قد حان.',
      few: 'لديك $count فحوص وقائية قد يكون موعد جدولتها قد حان.',
      two: 'لديك فحصان وقائيان قد يكون موعد جدولتهما قد حان.',
      one: 'لديك فحص وقائي واحد قد يكون موعد جدولته قد حان.',
      zero: 'ليس لديك فحوص وقائية قد حان موعد جدولتها.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 =>
      'راجع جدول فحوصك في الخط الزمني للصحة';

  @override
  String get healthInsightScreeningOverdueStep2 =>
      'حدّد مواعيد الفحوص المتأخرة مع مقدم الرعاية';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      'تذكيرات عامة للتوعية. يحدّد مقدم الرعاية جدول الفحوص الفعلي.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'الدرجة: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => 'اللياقة تحتاج إلى اهتمام';

  @override
  String get healthInsightFitnessModerateTitle => 'يمكن تحسين اللياقة';

  @override
  String get healthInsightStrengthLowTitle => 'القوة تحتاج إلى اهتمام';

  @override
  String get healthInsightStrengthModerateTitle => 'يمكن تحسين القوة';

  @override
  String get healthInsightSleepLowTitle => 'النوم يحتاج إلى اهتمام';

  @override
  String get healthInsightSleepModerateTitle => 'يمكن تحسين النوم';

  @override
  String get healthInsightNutritionLowTitle => 'التغذية تحتاج إلى اهتمام';

  @override
  String get healthInsightNutritionModerateTitle => 'يمكن تحسين التغذية';

  @override
  String get healthInsightStressLowTitle => 'التوتر يحتاج إلى اهتمام';

  @override
  String get healthInsightStressModerateTitle => 'يمكن تحسين التوتر';

  @override
  String get healthInsightCardiometabolicLowTitle =>
      'صحة القلب والأيض تحتاج إلى اهتمام';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      'يمكن تحسين صحة القلب والأيض';

  @override
  String get healthInsightFitnessActionStep1 =>
      'استهدف 150 دقيقة أو أكثر من النشاط المتوسط أسبوعيًا (WHO)';

  @override
  String get healthInsightFitnessActionStep2 =>
      'ابدأ بجلسات مشي لعشر دقائق ثم زِدها تدريجيًا';

  @override
  String get healthInsightStrengthActionStep1 =>
      'استهدف يومين أو أكثر من تمارين القوة أسبوعيًا (WHO)';

  @override
  String get healthInsightStrengthActionStep2 =>
      'ركّز على الحركات المركّبة للمجموعات العضلية الكبرى';

  @override
  String get healthInsightSleepActionStep1 =>
      'استهدف سبع ساعات أو أكثر كل ليلة (AASM)';

  @override
  String get healthInsightSleepActionStep2 => 'التزم بجدول نوم ثابت';

  @override
  String get healthInsightNutritionActionStep1 =>
      'سجّل الوجبات بانتظام لتحسين التتبّع';

  @override
  String get healthInsightNutritionActionStep2 =>
      'ركّز أولًا على بلوغ أهداف البروتين';

  @override
  String get healthInsightStressActionStep1 => 'راجع سجلات توترك الأخيرة';

  @override
  String get healthInsightStressActionStep2 =>
      'جرّب تمارين التنفّس أو التأمل لخمس دقائق يوميًا';

  @override
  String get healthInsightCardiometabolicActionStep1 =>
      'واصل المتابعة المنتظمة';

  @override
  String get healthInsightCardiometabolicActionStep2 =>
      'استشر مقدم الرعاية الصحية لتفسير النتائج';

  @override
  String get screeningAnnualCheckupTitle => 'الفحص الصحي السنوي';

  @override
  String get screeningAnnualCheckupRationale =>
      'يُوصى به سنويًا لجميع البالغين.';

  @override
  String get screeningBloodPanelTitle => 'تحليل الدم السنوي';

  @override
  String get screeningBloodPanelRationale =>
      'تحاليل دم شاملة سنوية لتتبّع الخط الأساسي.';

  @override
  String get screeningDentalTitle => 'فحص الأسنان';

  @override
  String get screeningDentalRationale => 'يُوصى به كل ستة أشهر لصحة الفم.';

  @override
  String get screeningEyeExamTitle => 'فحص العين';

  @override
  String get screeningEyeExamRationale => 'يُوصى بفحص العين كل سنة إلى سنتين.';

  @override
  String get screeningEyeExamRationaleSenior =>
      'يُوصى بفحص العين سنويًا للبالغين بعمر 60 سنة فأكثر.';

  @override
  String get screeningBloodPressureTitle => 'قياس ضغط الدم';

  @override
  String get screeningBloodPressureRationale =>
      'يُوصى بمتابعة ضغط الدم بانتظام لجميع البالغين.';

  @override
  String get screeningLipidPanelTitle => 'تحليل الدهون';

  @override
  String get screeningLipidPanelRationale =>
      'فحص الدهون كل أربع إلى ست سنوات للبالغين دون 40 سنة.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      'يُوصى بفحص الدهون سنويًا للبالغين بعمر 40 سنة فأكثر.';

  @override
  String get screeningDiabetesTitle => 'فحص السكري (HbA1c/سكر صائم)';

  @override
  String get screeningDiabetesRationale =>
      'يُوصى بفحص السكري كل ثلاث سنوات للبالغين بعمر 35 سنة فأكثر.';

  @override
  String get screeningColonTitle => 'فحص سرطان القولون والمستقيم';

  @override
  String get screeningColonRationale =>
      'يُوصى ببدء فحص القولون والمستقيم عند عمر 45 سنة.';

  @override
  String get screeningSkinTitle => 'فحص سرطان الجلد';

  @override
  String get screeningSkinRationale => 'يُوصى بفحص الجلد سنويًا.';

  @override
  String get healthAnalyticsEmpty =>
      'لا توجد بيانات صحية كافية للتحليلات بعد. عند بدء تسجيل النشاط والنوم والتغذية، تظهر الرؤى المخصّصة هنا.';

  @override
  String get genericError => 'حدث خطأ ما. يرجى المحاولة مجددًا.';

  @override
  String get paywallUpgradeCta => 'ترقية';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => 'الملخّص الشهري';

  @override
  String get paywallLabelHealthAnalytics => 'تحليلات الصحة';

  @override
  String get paywallLabelEducationAnalytics => 'تحليلات التعليم';

  @override
  String get appShellOfflineBanner => 'دون اتصال — تُحفَظ تغييراتك محليًا';

  @override
  String get paywallLabelAiJournal => 'يوميات الذكاء الاصطناعي';

  @override
  String get lifeJournalSaveFailed =>
      'تعذّر الحفظ؛ وما زال نصك في الحقل. حاول مجددًا.';

  @override
  String get paywallLabelTrackers => 'القياسات';

  @override
  String get paywallLabelCrossDomain => 'رؤى عابرة للمجالات';

  @override
  String get paywallLabelZReport => 'تقرير Z';

  @override
  String unitMinutesShort(String value) {
    return '$value د';
  }

  @override
  String get unitHourShort => 'س';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target د';
  }

  @override
  String unitDaysShort(String value) {
    return '$value يوم';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours س و$minutes د';
  }

  @override
  String get routineTypeAvoidLabel => 'الإقلاع';

  @override
  String get bloodCategoryHematology => 'صورة الدم';

  @override
  String get bloodCategoryMetabolic => 'الأيض';

  @override
  String get bloodCategoryLipid => 'الدهون';

  @override
  String get bloodCategoryLiver => 'الكبد';

  @override
  String get bloodCategoryKidney => 'الكلى';

  @override
  String get bloodCategoryThyroid => 'الغدة الدرقية';

  @override
  String get bloodCategoryHormone => 'الهرمونات';

  @override
  String get bloodCategoryVitamin => 'الفيتامينات';

  @override
  String get bloodCategoryMineral => 'المعادن';

  @override
  String get bloodCategoryInflammation => 'الالتهاب';

  @override
  String get bloodCategoryCardiac => 'القلب';

  @override
  String get meditationLevelBeginner => 'مبتدئ';

  @override
  String get meditationLevelIntermediate => 'متوسط';

  @override
  String get meditationLevelAdvanced => 'متقدم';

  @override
  String get meditationProg1Title => 'اليقظة الذهنية في سبعة أيام';

  @override
  String get meditationProg1Style => 'اليقظة الذهنية';

  @override
  String get meditationProg1Duration => 'سبعة أيام × عشر دقائق';

  @override
  String get meditationProg1Desc =>
      'العودة إلى التنفّس، ومسح الجسم، والانتباه إلى اللحظة الحالية.';

  @override
  String get meditationProg1S1 => 'اليوم الأول — التنفّس فقط (عشر دقائق)';

  @override
  String get meditationProg1S2 => 'اليوم الثاني — مسح الجسم (عشر دقائق)';

  @override
  String get meditationProg1S3 => 'اليوم الثالث — مراقبة الأفكار (12 دقيقة)';

  @override
  String get meditationProg1S4 => 'اليوم الرابع — الوعي بالأصوات (عشر دقائق)';

  @override
  String get meditationProg1S5 =>
      'اليوم الخامس — التأمل أثناء المشي (15 دقيقة)';

  @override
  String get meditationProg1S6 => 'اليوم السادس — الوعي المفتوح (15 دقيقة)';

  @override
  String get meditationProg1S7 => 'اليوم السابع — الامتنان والنية (12 دقيقة)';

  @override
  String get meditationProg2Title => 'ميتا (المحبّة واللطف)';

  @override
  String get meditationProg2Style => 'المحبّة واللطف';

  @override
  String get meditationProg2Duration => '14 يومًا × 12 دقيقة';

  @override
  String get meditationProg2Desc =>
      'توجيه التعاطف إلى نفسك أولًا، ثم إلى أحبّائك، ثم إلى الجميع.';

  @override
  String get meditationProg2S1 => 'الأسبوع الأول — محبّة الذات';

  @override
  String get meditationProg2S2 =>
      'الأسبوع الثاني — إلى الأحبّة والغرباء والجميع';

  @override
  String get meditationProg3Title => 'برنامج تمارين التنفّس';

  @override
  String get meditationProg3Style => 'براناياما';

  @override
  String get meditationProg3Duration => '21 يومًا × 15 دقيقة';

  @override
  String get meditationProg3Desc =>
      'تقنيات 4-7-8، والتنفّس المربّع، والتنفّس بالتناوب بين فتحتي الأنف.';

  @override
  String get meditationProg3S1 => 'الأسبوع الأول — تنفّس 4-7-8';

  @override
  String get meditationProg3S2 => 'الأسبوع الثاني — التنفّس المربّع (4-4-4-4)';

  @override
  String get meditationProg3S3 =>
      'الأسبوع الثالث — نادي شودهانا (بالتناوب بين فتحتي الأنف)';

  @override
  String get meditationProg4Title => 'تأمل النوم';

  @override
  String get meditationProg4Style => 'يوغا نيدرا';

  @override
  String get meditationProg4Duration => 'مرن × 20 دقيقة';

  @override
  String get meditationProg4Desc =>
      'إرخاء الجسم بالكامل في السرير والاسترسال إلى النوم.';

  @override
  String get meditationProg4S1 => 'مسح الجسم (20 دقيقة)';

  @override
  String get meditationProg4S2 => 'دورة يوغا نيدرا (20 دقيقة)';

  @override
  String get meditationProg4S3 => 'العدّ والتنفس (15 دقيقة)';

  @override
  String get meditationProg5Title => 'بناء التركيز';

  @override
  String get meditationProg5Style => 'التركيز الذهني';

  @override
  String get meditationProg5Duration => '30 يومًا × 12 دقيقة';

  @override
  String get meditationProg5Desc =>
      'التركيز على نقطة واحدة والحفاظ على الانتباه.';

  @override
  String get meditationProg5S1 => 'الأسبوع الأول — تأمل شعلة شمعة';

  @override
  String get meditationProg5S2 => 'الأسبوع الثاني — تكرار عبارة تأملية';

  @override
  String get meditationProg5S3 => 'الأسبوع الثالث — العدّ (1–10)';

  @override
  String get meditationProg5S4 => 'الأسبوع الرابع — الانتباه المفتوح';

  @override
  String get meditationProg6Title => 'فيباسانا (البصيرة)';

  @override
  String get meditationProg6Style => 'البصيرة';

  @override
  String get meditationProg6Duration => '60 يومًا × 30 دقيقة';

  @override
  String get meditationProg6Desc =>
      'ملاحظة الطبيعة المتغيّرة للأفكار والمشاعر.';

  @override
  String get meditationProg6S1 => 'الشهر الأول — أنابانا (الوعي بالتنفّس)';

  @override
  String get meditationProg6S2 => 'الشهر الثاني — فيباسانا (الإحساس بالجسم)';

  @override
  String legalLastUpdated(String date) {
    return 'آخر تحديث: $date';
  }

  @override
  String get legalPrivacyTitle => 'سياسة الخصوصية';

  @override
  String get legalPrivacyUpdatedDate => '30 ديسمبر 2026';

  @override
  String get legalPrivacyContact =>
      'لطلبات حذف البيانات أو نقلها أو الاعتراض على معالجتها: support@yulalab.com — يُرَد خلال 30 يومًا بموجب GDPR/KVKK.';

  @override
  String get legalPrivacyS1Heading => '1. البيانات التي نجمعها';

  @override
  String get legalPrivacyS1P1 =>
      'يعالج LifeOS بيانات الصحة والمال والتعليم والحياة على جهازك بشكل أساسي. إذا أنشأت حسابًا، يُخزَّن بريدك الإلكتروني وسجل المصادقة في Supabase. يستخدم التطبيق معرّف جهاز مولّدًا عشوائيًا لتمييز عمليات التثبيت وتعارضات المزامنة.';

  @override
  String get legalPrivacyS1P2 => 'البيانات التي قد تُجمَع:';

  @override
  String get legalPrivacyS1P3 =>
      '• الحساب: البريد الإلكتروني وكلمة المرور المُجزّأة';

  @override
  String get legalPrivacyS1P4 =>
      '• الصحة: سجلات النوم والتمارين والتغذية والأدوية والمؤشرات الحيوية التي تدخلها بنفسك. بإذنك، لا يقرأ LifeOS من Apple Health / Health Connect إلا الخطوات والنوم والتمارين، ولا يقرأ أيام الدورة الشهرية إلا إذا سمحت بذلك على حدة في تتبع الدورة. لا يكتب LifeOS شيئًا في هذه التطبيقات.';

  @override
  String get legalPrivacyS1P5 =>
      '• المال: سجلات المعاملات والميزانيات والأهداف والاشتراكات';

  @override
  String get legalPrivacyS1P6 =>
      '• الحياة: العادات واليوميات والامتنان والرؤية';

  @override
  String get legalPrivacyS1P7 =>
      '• التشخيصات: تُرسَل تقارير أخطاء Sentry فقط إذا فعّلت تقارير الأعطال صراحةً. تُزال حقول المستخدم والبريد الإلكتروني قبل الإرسال؛ وقد يبقى سياق تقني للجهاز ونظام التشغيل والخطأ.';

  @override
  String get legalPrivacyS1P8 =>
      '• الذكاء الاصطناعي: تتطلّب معالجة النصوص عبر الإنترنت موافقة منفصلة لكل طلب. تعرض الموافقة النص المحدّد وأي تاريخ مرجعي محلي والمزوّد والنموذج. الموافقة على المزامنة السحابية لا تسمح بمشاركة البيانات مع الذكاء الاصطناعي.';

  @override
  String get legalPrivacyS1P9 =>
      '• المعرّف التقني: معرّف جهاز مولّد عشوائيًا، وإصدار التطبيق، ومعلومات حالة المزامنة';

  @override
  String get legalPrivacyS2Heading => '2. تخزين البيانات';

  @override
  String get legalPrivacyS2P1 =>
      'يحتفظ LifeOS بالسجلات في مساحة تخزين التطبيق المحلية. تختلف الحماية بحسب المنصة ونوع التخزين؛ وتعرض إعدادات العقل حالة التخزين الحالية. تظل المزامنة السحابية الاختيارية معطّلة حتى تفعّلها.';

  @override
  String get legalPrivacyS2P2 =>
      'إذا فعّلت المزامنة السحابية صراحةً، تُرسَل محتويات المتتبّعات المدعومة ومعرّف الجهاز والطوابع الزمنية إلى Supabase. يُقيَّد الوصول بهوية الحساب وأمان مستوى الصفوف؛ ولا يُقدَّم ضمان مطلق للوصول أو الإتاحة في نظام عبر الإنترنت.';

  @override
  String get legalPrivacyS3Heading => '3. خدمات الجهات الخارجية';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase (الحساب والمزامنة الاختيارية): يعالج البريد الإلكتروني وسجلات المصادقة، إضافة إلى محتويات المتتبّعات المدعومة والحقول التقنية عند تفعيل المزامنة.';

  @override
  String get legalPrivacyS3P2 =>
      '• الذكاء الاصطناعي عبر الإنترنت اختياري، ويتطلّب موافقة منفصلة على النص المحدّد لكل طلب. يعمل التسجيل اليدوي دون ذكاء اصطناعي.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry (تشخيصات اختيارية): قد يرسل أحداث الأخطاء والأداء فقط إذا فعّلت تقارير الأعطال صراحةً. تتبّع الجلسات التلقائي معطّل؛ وتُزال حقول المستخدم والبريد الإلكتروني، وقد يبقى السياق التقني.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: إدارة الاشتراكات.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: قراءة فقط بإذنك.';

  @override
  String get legalPrivacyS4Heading => '4. استخدام البيانات للذكاء الاصطناعي';

  @override
  String get legalPrivacyS4P1 =>
      'عند إتاحة الذكاء الاصطناعي عبر الإنترنت، يمر النص الموافق عليه عبر بوابة LifeOS الموثّقة إلى المزوّد المذكور في الموافقة. يُرسَل النص المحدّد والتاريخ المرجعي المطلوب فقط؛ ولا تُرفق السجلات المحفوظة أو الصوت أو الصور تلقائيًا. تحتفظ البوابة بمعرّفات الطلبات والحساب/الجلسة والطوابع الزمنية للحصة وعدادات الرموز والتكلفة لضبط الوصول والاستخدام؛ ولا تُخزَّن المطالبات الخام أو ردود النموذج في سجل الحصص. تخضع معالجة المزوّد لشروطه المعمول بها. لا يتطلّب التسجيل اليدوي المحلي ذكاءً اصطناعيًا أو مزامنة سحابية.';

  @override
  String get legalPrivacyS5Heading => '5. حقوقك بموجب GDPR / KVKK';

  @override
  String get legalPrivacyS5P1 => 'لديك الحقوق التالية بموجب GDPR وKVKK:';

  @override
  String get legalPrivacyS5P2 =>
      '• الوصول إلى بياناتك وطلب نسخة منها (أنا ← تصدير)';

  @override
  String get legalPrivacyS5P3 => '• تصحيح بياناتك';

  @override
  String get legalPrivacyS5P4 =>
      '• طلب حذف حسابك وبياناتك (الإعدادات ← الحساب ← حذف حسابي نهائيًا، أو خطوات الحذف على الويب). لا تثبت النتيجة المحلية الحذف البعيد؛ انتظر تأكيدًا منفصلًا. قد يُحتفَظ بإيصالات الحذف وسجلات أخطاء الخدمة وسجلات الأمان أو التدقيق وسجل فوترة المتجر عند الضرورة التشغيلية أو القانونية.';

  @override
  String get legalPrivacyS5P5 => '• الاعتراض على المعالجة';

  @override
  String get legalPrivacyS5P6 => '• نقل بياناتك إلى خدمة أخرى (تصدير JSON)';

  @override
  String get legalPrivacyS6Heading => '6. خصوصية الأطفال';

  @override
  String get legalPrivacyS6P1 =>
      'LifeOS مخصّص للبالغين فقط. يجب أن يكون عمرك 18 سنة أو أكثر لاستخدامه.';

  @override
  String get legalPrivacyS7Heading => '7. التغييرات';

  @override
  String get legalPrivacyS7P1 =>
      'عند تغيير هذه السياسة، سنرسل إشعارًا داخل التطبيق. وللتغييرات الجوهرية، سنطلب موافقتك مجددًا.';

  @override
  String get legalTermsTitle => 'شروط الخدمة';

  @override
  String get legalTermsUpdatedDate => '20 أكتوبر 2026';

  @override
  String get legalTermsContact =>
      'للأسئلة القانونية والشكاوى: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. وصف الخدمة';

  @override
  String get legalTermsS1P1 =>
      'LifeOS نظام تشغيل شخصي للحياة يساعدك على تتبّع بيانات الصحة والمال والتعليم والحياة والمركبة في تطبيق واحد. وهو للمعلومات فقط؛ وليس مشورة طبية أو مالية أو قانونية.';

  @override
  String get legalTermsS2Heading => '2. مسؤولية الحساب';

  @override
  String get legalTermsS2P1 =>
      'أنت مسؤول عن أمان حسابك وعن الحفاظ على سرية كلمة مرورك. أخطرنا بأسرع وقت ممكن إذا استُخدم حسابك دون إذن.';

  @override
  String get legalTermsS3Heading => '3. الاشتراكات والرسوم';

  @override
  String get legalTermsS3P1 =>
      'ميزات LifeOS الأساسية مجانية. أسماء الخطط وفترات الفوترة والأسعار وإتاحة البيع هي بالضبط ما تعرضه واجهة الشراء المعتمدة في App Store أو Google Play وقت الشراء. قد يُعترَف أيضًا بالمشتريات السابقة للاستعادة أو الترحيل؛ وهذه الوثيقة ليست عرضًا لأي خطة محدّدة.';

  @override
  String get legalTermsS3P2 =>
      'تتجدّد الاشتراكات تلقائيًا وفق السعر وفترة الفوترة وشروط التجديد التي يعرضها متجرك. أدِر التجديد أو ألغِه قبل موعد الفوترة التالي وفق شروط المتجر. لا يؤدي إلغاء تثبيت LifeOS أو حذف حسابك فيه إلى إلغاء اشتراك المتجر تلقائيًا.';

  @override
  String get legalTermsS3P3 =>
      'استخدم المتجر الذي اشتريت منه لإدارة اشتراكك أو طلب استرداد المبلغ. Apple: https://support.apple.com/118428 و https://support.apple.com/118223 . Google Play: https://support.google.com/googleplay/answer/7018481 و https://support.google.com/googleplay/answer/2479637 . تختلف أهلية الاسترداد وقواعد الإلغاء بحسب البلد أو المنطقة. لا تتأثر حقوقك القانونية الإلزامية.';

  @override
  String get legalTermsS4Heading => '4. الاستخدامات المحظورة';

  @override
  String get legalTermsS4P1 => 'يُحظَر استخدام LifeOS فيما يلي:';

  @override
  String get legalTermsS4P2 => '• الأنشطة غير القانونية';

  @override
  String get legalTermsS4P3 =>
      '• الوصول غير المصرّح به إلى بيانات مستخدمين آخرين';

  @override
  String get legalTermsS4P4 => '• الهندسة العكسية للخدمة';

  @override
  String get legalTermsS4P5 =>
      '• الرسائل المزعجة وإنشاء الحسابات الوهمية واستخلاص البيانات آليًا';

  @override
  String get legalTermsS5Heading => '5. إخلاء المسؤولية الطبية / المالية';

  @override
  String get legalTermsS5P1 =>
      'اقتراحات LifeOS الصحية ورؤى الذكاء الاصطناعي للمعلومات فقط. استشر طبيبك بشأن الحالات الطبية ومستشارًا ماليًا بشأن القرارات المالية.';

  @override
  String get legalTermsS6Heading => '6. حدود المسؤولية';

  @override
  String get legalTermsS6P1 =>
      'يُقدَّم LifeOS «كما هو». لا نضمن تشغيله دون انقطاع أو أخطاء. لا نتحمّل مسؤولية فقدان البيانات أو الأضرار المباشرة أو غير المباشرة؛ ونوصي بالنسخ الاحتياطي المنتظم.';

  @override
  String get legalTermsS7Heading => '7. الإنهاء';

  @override
  String get legalTermsS7P1 =>
      'إذا خالفت هذه الشروط، نحتفظ بحق تعليق حسابك أو إغلاقه. يمكنك أيضًا حذف حسابك في أي وقت (الإعدادات ← الحساب ← حذف حسابي نهائيًا).';

  @override
  String get legalTermsS8Heading => '8. القانون الحاكم';

  @override
  String get legalTermsS8P1 =>
      'تخضع هذه الشروط لقوانين جمهورية تركيا. وتختص محاكم إسطنبول بالنظر في المنازعات.';

  @override
  String get routerMissingDateParam => 'معامل التاريخ مفقود';

  @override
  String get routerMissingTrackerId => 'معرّف القياس مفقود';

  @override
  String get routerMissingTaskId => 'معرّف المهمة مفقود';

  @override
  String get routerNotFoundTitle => 'الصفحة غير موجودة';

  @override
  String routerNotFoundMessage(String location) {
    return 'تعذّر العثور على ما تبحث عنه.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'الانتقال إلى الرئيسية';

  @override
  String get homeDomainAssets => 'الأصول';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصل',
      many: '$count أصلًا',
      few: '$count أصول',
      two: 'أصلان',
      one: 'أصل واحد',
      zero: 'لا أصول',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موعد مستحق',
      many: '$count موعدًا مستحقًا',
      few: '$count مواعيد مستحقة',
      two: 'موعدان مستحقان',
      one: 'موعد واحد مستحق',
      zero: 'لا مواعيد مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => 'الأصول';

  @override
  String get assetsEmpty =>
      'لا توجد أصول بعد. أضف أصلك الأول؛ مركبة أو جهازًا منزليًا أو أي شيء آخر تريد تتبّعه.';

  @override
  String get assetsEmptyCta => 'إضافة أصل';

  @override
  String get assetsKindVehicle => 'المركبة';

  @override
  String get assetsKindAppliance => 'جهاز منزلي';

  @override
  String get assetsKindElectronics => 'إلكترونيات';

  @override
  String get assetsKindOther => 'أخرى';

  @override
  String get assetsFuelGasoline => 'بنزين';

  @override
  String get assetsFuelDiesel => 'ديزل';

  @override
  String get assetsFuelHybrid => 'هجين';

  @override
  String get assetsFuelEv => 'كهربائي (EV)';

  @override
  String get assetsFuelLpg => 'غاز بترولي مسال (LPG)';

  @override
  String get assetsFuelOther => 'أخرى';

  @override
  String get assetsFieldName => 'الاسم';

  @override
  String get assetsFieldPurchaseDate => 'تاريخ الشراء (اختياري)';

  @override
  String get assetsFieldPurchaseCost => 'تكلفة الشراء (اختياري)';

  @override
  String get assetsFieldWarrantyUntil => 'الضمان حتى (اختياري)';

  @override
  String get assetsFieldInsuranceRenewal => 'تجديد التأمين (اختياري)';

  @override
  String get assetsFieldSerialNo => 'الرقم التسلسلي (اختياري)';

  @override
  String get assetsFieldMake => 'الشركة المصنّعة';

  @override
  String get assetsFieldModel => 'الطراز';

  @override
  String get assetsFieldModelYear => 'سنة الطراز';

  @override
  String get assetsFieldMileage => 'المسافة المقطوعة (كم)';

  @override
  String get assetsSectionVehicleDetails => 'تفاصيل المركبة';

  @override
  String get assetsSave => 'حفظ';

  @override
  String get assetsFormAddTitle => 'إضافة أصل';

  @override
  String get assetsFormEditTitle => 'تعديل الأصل';

  @override
  String get assetsValidationNameRequired => 'الاسم مطلوب';

  @override
  String get assetsEditButton => 'تعديل';

  @override
  String get assetsSectionReminders => 'التذكيرات';

  @override
  String get assetsSectionRecords => 'السجلات';

  @override
  String get assetsReminderKindOilChange => 'تغيير الزيت';

  @override
  String get assetsReminderKindInspection => 'الفحص';

  @override
  String get assetsReminderKindTireSeasonal => 'الإطارات الموسمية';

  @override
  String get assetsReminderKindBattery12v => 'بطارية 12 فولت';

  @override
  String get assetsReminderKindBrakeFluid => 'سائل الفرامل';

  @override
  String get assetsReminderKindService => 'الصيانة';

  @override
  String get assetsReminderKindCustom => 'تذكير';

  @override
  String get assetsReminderWarranty => 'انتهاء الضمان';

  @override
  String get assetsReminderInsurance => 'تجديد التأمين';

  @override
  String get assetsDueBadge => 'مستحق الآن';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خلال $days يوم',
      many: 'خلال $days يومًا',
      few: 'خلال $days أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km كيلومتر متبقٍ',
      many: '$km كيلومترًا متبقيًا',
      few: '$km كيلومترات متبقية',
      two: 'كيلومتران متبقيان',
      one: 'كيلومتر واحد متبقٍ',
      zero: 'لا كيلومترات متبقية',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => 'إعداد جدول الصيانة';

  @override
  String get assetsApplyTemplatesSub =>
      'يضيف تذكيرات قياسية (تغيير الزيت والإطارات والفحص…) بحسب نوع وقود هذه المركبة.';

  @override
  String get assetsApplyTemplatesDone =>
      'جُدولت تذكيرات الصيانة؛ وستظهر هنا مع اقتراب مواعيدها.';

  @override
  String get assetsRemindersEmpty => 'لا توجد تذكيرات بعد.';

  @override
  String get assetsRecordsEmpty => 'لا توجد سجلات بعد.';

  @override
  String get assetsRecordAdd => 'إضافة سجل';

  @override
  String get assetsRecordTypeService => 'الصيانة';

  @override
  String get assetsRecordTypeFuel => 'الوقود';

  @override
  String get assetsRecordTypeCharge => 'شحن';

  @override
  String get assetsRecordTypeInsurance => 'التأمين';

  @override
  String get assetsRecordTypeTax => 'ضريبة';

  @override
  String get assetsRecordTypeRepair => 'إصلاح';

  @override
  String get assetsRecordTypeInspection => 'الفحص';

  @override
  String get assetsRecordTypeOther => 'أخرى';

  @override
  String get assetsRecordFieldAmount => 'المبلغ (اختياري)';

  @override
  String get assetsRecordFieldDate => 'التاريخ';

  @override
  String get assetsRecordFieldOdometer => 'عداد المسافة (كم، اختياري)';

  @override
  String get assetsRecordFieldEnergy => 'الطاقة (كيلوواط ساعة، اختياري)';

  @override
  String get assetsRecordFieldNote => 'ملاحظة (اختياري)';

  @override
  String get assetsDeleteConfirmTitle => 'هل تريد حذف الأصل؟';

  @override
  String get assetsDeleteConfirmBody =>
      'ستُحذف أيضًا سجلاته وتذكيراته. لا يمكن التراجع عن ذلك.';

  @override
  String get assetsDeleteConfirmConfirm => 'حذف';

  @override
  String get assetsDeleteConfirmCancel => 'إلغاء';

  @override
  String get assetsRecordDeleteConfirmTitle => 'هل تريد حذف السجل؟';

  @override
  String get assetsRecordDeleteConfirmBody => 'لا يمكن التراجع عن ذلك.';

  @override
  String get assetsMileageUpdate => 'تحديث المسافة المقطوعة';

  @override
  String get assetsMileageUpdateField => 'المسافة المقطوعة الحالية (كم)';

  @override
  String get assetsRecordFinanceToggle => 'تسجيله أيضًا كمصروف في قسم المال';

  @override
  String get assetsRecordFinanceSnack => 'أُضيف السجل · سُجّل في قسم المال';

  @override
  String get assetsRecordBridgedTag => 'في قسم المال';

  @override
  String get assetsDueNotifTitle => 'اقترب موعد مرتبط بأحد أصولك';

  @override
  String get assetsDueNotifBody =>
      'راجع تذكيراته؛ فلا يُسجَّل شيء دون موافقتك.';

  @override
  String get importTitle => 'استيراد البيانات';

  @override
  String get importIntro =>
      'بياناتك ملكك. أحضر ملفًا صدّرته من تطبيق آخر؛ وسترى كل صف وتوافق عليه قبل دخوله إلى LifeOS.';

  @override
  String get importSupportedFormats =>
      'الصيغ المدعومة: Fuelio · Drivvo · Daylio · Loop Habit Tracker · CSV عام';

  @override
  String get importPickFile => 'اختيار ملف';

  @override
  String get importDrivvoUnsupported =>
      'تعذّر التحقّق من نوع ملف Drivvo هذا؛ شاركه معنا لنضيف دعمه.';

  @override
  String get importGenericPreviewTitle => 'أول خمسة صفوف';

  @override
  String get importHasHeader => 'الصف الأول عنوان للأعمدة';

  @override
  String get importColumnDate => 'التاريخ *';

  @override
  String get importColumnAmount => 'المبلغ *';

  @override
  String get importColumnType => 'النوع';

  @override
  String get importColumnCategory => 'الفئة';

  @override
  String get importColumnNote => 'ملاحظة';

  @override
  String get importColumnNone => 'لا شيء';

  @override
  String importColumnGeneric(int index) {
    return 'العمود $index';
  }

  @override
  String get importPreviewButton => 'معاينة';

  @override
  String importPreviewCounts(int read, int errors) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read',
      many: '$read',
      few: '$read',
      two: '$read',
      one: '$read',
      zero: '$read',
    );
    String _temp1 = intl.Intl.pluralLogic(
      errors,
      locale: localeName,
      other: '$errors',
      many: '$errors',
      few: '$errors',
      two: '$errors',
      one: '$errors',
      zero: '$errors',
    );
    return 'الصفوف المقروءة: $_temp0 · الأخطاء: $_temp1';
  }

  @override
  String importErrorLine(int line, String reason) {
    return 'السطر $line: $reason';
  }

  @override
  String get importReasonBadDate => 'تعذّرت قراءة التاريخ';

  @override
  String get importReasonBadNumber => 'تعذّرت قراءة الرقم';

  @override
  String get importReasonMissingField => 'حقل مطلوب مفقود';

  @override
  String get importReasonUnknownMood => 'تسمية مزاج غير معروفة';

  @override
  String get importReasonEmptyRow => 'صف فارغ';

  @override
  String get importReasonTooFewColumns => 'أعمدة غير كافية';

  @override
  String get importWarnMultiVehicle =>
      'يحتوي هذا الملف على أكثر من مركبة؛ قُرئت سجلات المركبة الأولى فقط.';

  @override
  String importFormatDetected(String format) {
    return 'الصيغة: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => 'CSV عام';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => 'المركبة المستهدفة';

  @override
  String get importTargetVehicleMissing =>
      'أضف مركبة في قسم الأصول أولًا؛ فصفوف الوقود والتكاليف تحتاج إلى هدف.';

  @override
  String get importTargetVehicleMissingCta => 'الانتقال إلى الأصول';

  @override
  String get importTargetHabitsTitle => 'مطابقة العادات';

  @override
  String get importSkipHabit => 'تخطّي';

  @override
  String get importIncludeDuplicates => 'إضافة الصفوف المكرّرة أيضًا';

  @override
  String get importIncludeDuplicatesWarn =>
      'ستُكتَب الصفوف المكرّرة أيضًا؛ وقد تضخّم الإجماليات اليومية.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return 'للكتابة: $apply · مكرّر: $duplicate · بلا هدف: $noTarget';
  }

  @override
  String get importDecisionApply => 'تطبيق';

  @override
  String get importDecisionDuplicate => 'مكرّر';

  @override
  String get importDecisionNoTarget => 'بلا هدف';

  @override
  String get importApplyCta => 'استيراد';

  @override
  String get importResultTitle => 'اكتمل الاستيراد';

  @override
  String importResultSummary(int written, int duplicates, int noTarget) {
    String _temp0 = intl.Intl.pluralLogic(
      written,
      locale: localeName,
      other: '$written',
      many: '$written',
      few: '$written',
      two: '$written',
      one: '$written',
      zero: '$written',
    );
    String _temp1 = intl.Intl.pluralLogic(
      duplicates,
      locale: localeName,
      other: 'تُخطّي $duplicates مكرّر',
      many: 'تُخطّي $duplicates مكرّرًا',
      few: 'تُخطّيت $duplicates مكرّرات',
      two: 'تُخطّي مكرّران ($duplicates)',
      one: 'تُخطّي مكرّر واحد',
      zero: 'تُخطّي $duplicates مكرّر',
    );
    String _temp2 = intl.Intl.pluralLogic(
      noTarget,
      locale: localeName,
      other: 'تُخطّي $noTarget صف بلا هدف',
      many: 'تُخطّي $noTarget صفًّا بلا هدف',
      few: 'تُخطّيت $noTarget صفوف بلا هدف',
      two: 'تُخطّي صفّان بلا هدف ($noTarget)',
      one: 'تُخطّي صف واحد بلا هدف',
      zero: 'تُخطّي $noTarget صف بلا هدف',
    );
    return 'كُتب $_temp0 · $_temp1 · $_temp2';
  }

  @override
  String importResultByKind(String parts) {
    return 'كُتب $parts';
  }

  @override
  String get importKindFinanceExpense => 'مصروفات';

  @override
  String get importKindFinanceIncome => 'سجلات دخل';

  @override
  String get importKindMood => 'سجلات مزاج';

  @override
  String get importKindFuelRecord => 'سجلات وقود';

  @override
  String get importKindCostRecord => 'سجلات مصروفات';

  @override
  String get importKindHabitCheck => 'علامات إنجاز العادات';

  @override
  String get importDoneCta => 'تم';

  @override
  String get importRestartCta => 'استيراد ملف آخر';

  @override
  String get settingsRowImportTitle => 'استيراد البيانات';

  @override
  String get settingsRowImportSub =>
      'استورد بيانات من Fuelio أو Daylio أو Loop أو ملف CSV';

  @override
  String get yourDataNoLockIn =>
      'بياناتك ملكك: صدّرها في أي وقت أو استوردها من تطبيق آخر.';

  @override
  String get exportNoLockInIntro =>
      'دون احتجاز للبيانات: كل ما تصدّره هنا يمكنك الاحتفاظ به.';

  @override
  String get importMoodMapTitle => 'طابق تسميات مزاجك';

  @override
  String get importMoodMapSub =>
      'يستخدم هذا الملف تسميات مزاج مخصّصة لا نتعرّف عليها افتراضيًا. طابق كل تسمية مع مستوى أو تخطّها.';

  @override
  String get importMoodMapSkip => 'تخطّي';

  @override
  String get importMoodLevel1 => '1 سيئ للغاية';

  @override
  String get importMoodLevel2 => '2 سيئ';

  @override
  String get importMoodLevel3 => '3 عادي';

  @override
  String get importMoodLevel4 => '4 جيد';

  @override
  String get importMoodLevel5 => '5 رائع';

  @override
  String get importMoodMapContinue => 'متابعة';

  @override
  String get importDecimalSep => 'الفاصل العشري';

  @override
  String get importDecimalSepAuto => 'تلقائي';

  @override
  String get importDecimalSepDot => 'نقطة (1234.56)';

  @override
  String get importDecimalSepComma => 'فاصلة (1234,56)';

  @override
  String get importReasonAmbiguousNumber => 'رقم ملتبس — اختر فاصلًا عشريًا';

  @override
  String get importWarnMultiMood =>
      'احتوت بعض الأيام على أكثر من سجل مزاج؛ فاحتُفظ بآخر سجل منها في الملف فقط.';

  @override
  String get coursesTitle => 'الدورات';

  @override
  String get coursesEmpty =>
      'لا توجد دورات بعد. أضف دورتك الأولى؛ مادة دراسية أو دورة عبر الإنترنت أو كتابًا تدرسه.';

  @override
  String get coursesEmptyCta => 'إضافة دورة';

  @override
  String get booksAddCta => 'إضافة كتاب';

  @override
  String get booksEditTitle => 'تعديل الكتاب';

  @override
  String get courseFormAddTitle => 'إضافة دورة';

  @override
  String get courseFormEditTitle => 'تعديل الدورة';

  @override
  String get courseFormFieldName => 'الاسم';

  @override
  String get courseFormFieldPlatform => 'المنصة (اختياري)';

  @override
  String get courseFormFieldStartDate => 'تاريخ البداية';

  @override
  String get courseFormFieldEndDate => 'تاريخ النهاية (اختياري)';

  @override
  String get courseFormFieldProgress => 'التقدّم (%)';

  @override
  String get courseFormFieldCertificateUrl => 'رابط الشهادة (اختياري)';

  @override
  String get courseFormSave => 'حفظ';

  @override
  String get courseFormValidationNameRequired => 'الاسم مطلوب';

  @override
  String get courseFormValidationCertificateUrl =>
      'أدخل رابطًا صالحًا (يبدأ بـ http:// أو https://)';

  @override
  String get courseFormValidationEndDate =>
      'لا يجوز أن يسبق تاريخ النهاية تاريخ البداية';

  @override
  String get courseTypeSchool => 'مدرسة';

  @override
  String get courseTypeOnline => 'عبر الإنترنت';

  @override
  String get courseTypeSelfStudy => 'تعلّم ذاتي';

  @override
  String get courseTypeBook => 'كتاب';

  @override
  String coursesProgressPct(int pct) {
    return '$pct٪';
  }

  @override
  String get coursesCertificateOpen => 'فتح الشهادة';

  @override
  String get coursesDeleteConfirmTitle => 'هل تريد حذف الدورة؟';

  @override
  String get coursesDeleteAlso =>
      'سيؤدي ذلك أيضًا إلى حذف سجلات الدراسة والهدف الأسبوعي.';

  @override
  String get coursesDeleteConfirmBody => 'لا يمكن التراجع عن ذلك.';

  @override
  String get coursesDeleteConfirmConfirm => 'حذف';

  @override
  String get coursesDeleteConfirmCancel => 'إلغاء';

  @override
  String get daySummaryPrefix => 'اليوم:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count درس',
      many: '$count درسًا',
      few: '$count دروس',
      two: 'درسان',
      one: 'درس واحد',
      zero: 'لا دروس',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روتين',
      many: '$count روتينًا',
      few: '$count روتينات',
      two: 'روتينان',
      one: 'روتين واحد',
      zero: 'لا روتينات',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين',
      many: '$count تمرينًا',
      few: '$count تمارين',
      two: 'تمرينان',
      one: 'تمرين واحد',
      zero: 'لا تمارين',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'تعذّر تأكيد اشتراكك';

  @override
  String get entitlementRepairBody =>
      'تعذّر التحقّق من هذا الاشتراك لحسابك. سجّل الدخول إلى حساب LifeOS الذي استخدمته للشراء وحاول مجددًا. إذا استمرت المشكلة، تواصل مع الدعم.';

  @override
  String get entitlementRepairAction => 'إعادة محاولة التحقّق';

  @override
  String get entitlementRepairBusy => 'جارٍ التحقّق…';

  @override
  String get providerKeysTitle => 'مفاتيح المزوّدين';

  @override
  String get providerKeysSubtitle => 'إدارة وصول المزوّد المحمي على الجهاز';

  @override
  String get providerStateNotConfigured => 'غير مُعَدّ';

  @override
  String get providerStateStoredUnverified => 'محفوظ دون تحقّق';

  @override
  String get providerStateActiveVerified => 'نشط ومتحقّق منه';

  @override
  String get providerStateAccessDisabled => 'الوصول معطّل';

  @override
  String get providerStateStorageUnavailable => 'التخزين غير متاح';

  @override
  String get providerKeyFieldLabel => 'مفتاح المزوّد';

  @override
  String get providerSaveUnverified => 'حفظ دون تحقّق';

  @override
  String get providerVerify => 'تحقّق';

  @override
  String get providerRemoveKey => 'إزالة المفتاح';

  @override
  String get providerKeyRemoved => 'أُزيل المفتاح';

  @override
  String get providerKeyRemovalIncomplete =>
      'عُطّل وصول المزوّد؛ والإزالة الآمنة غير مكتملة';

  @override
  String get v6AppearanceTitle => 'المظهر';

  @override
  String get v6ReduceGlass => 'تقليل التأثير الزجاجي';

  @override
  String get v6ReduceGlassHelp => 'استخدم أسطحًا معتمة لتسهيل القراءة.';

  @override
  String get v6ReduceMotion => 'تقليل الحركة';

  @override
  String get v6AppearanceSaveFailed => 'تعذّر حفظ التفضيل. حاول مجددًا.';

  @override
  String get v6DailyFlow => 'المسار اليومي';

  @override
  String get v6Mood => 'المزاج';

  @override
  String v6OpenArea(String area) {
    return 'أدوات $area';
  }

  @override
  String v6AddRecord(String area) {
    return 'إضافة سجل في $area';
  }

  @override
  String get v6RecordsUnavailable => 'تعذّر تحميل السجلات';

  @override
  String get v6TodayRecords => 'سجلات اليوم';

  @override
  String get v6Pending => 'التذكيرات المستحقة';

  @override
  String get v6JournalFocus => 'إضافة ملاحظة';

  @override
  String get v6Tasks => 'المهام';

  @override
  String get v6Inventory => 'المخزون';

  @override
  String get v6Study => 'الدراسة';

  @override
  String get v6NoRecords => 'لا توجد سجلات بعد';

  @override
  String get nightBootPreparing => 'جارٍ تحضير مساحة عملك…';

  @override
  String get nightBootMigrating => 'جارٍ تحديث البيانات المحلية…';

  @override
  String get nightBootMigrationHint => 'قد يستغرق هذا بضع ثوانٍ.';

  @override
  String get nightBootSecurity => 'جارٍ تحضير التخزين الآمن…';

  @override
  String get nightBootKeepOpen => 'يرجى إبقاء LifeOS مفتوحًا.';

  @override
  String get todayCaptureUncertain =>
      'قد تكون بعض السجلات حُفظت. تحقّق منها قبل إدخال نص مصحّح. لن تُرسَل هذه المسودة مجددًا.';

  @override
  String get todayCaptureBeforeWriteError =>
      'تعذّر فتح شاشة التأكيد. لم يُحفَظ شيء؛ ومسودتك جاهزة للمحاولة مجددًا.';

  @override
  String get brainZReportPreviewTitle => 'المراجعة قبل الحفظ';

  @override
  String get brainZReportPreviewBody =>
      'لم يُحفَظ شيء. راجع المبالغ واختر القياسات الجديدة لحفظها. تظل القياسات الحالية وسجلات اليوم دون تغيير.';

  @override
  String get brainZReportAlreadyRecorded =>
      'سُجّل قياس لهذا اليوم بالفعل. يُحفَظ كما هو ولن يُضاف مجددًا.';

  @override
  String get brainZReportRejected =>
      'استُبعِدت بعض القياسات لوحدات غير مدعومة أو بيانات متعارضة. راجعها في السجل الأصلي.';

  @override
  String get brainZReportConfirmSelected => 'حفظ القياسات المحدّدة';

  @override
  String get brainZReportDiscardPreview => 'تجاهل المعاينة';

  @override
  String get brainZReportUndoSaved => 'التراجع عن هذا الحفظ';

  @override
  String get brainZReportUndoScope =>
      'يمكنك التراجع عن هذا الحفظ ما دامت هذه الشاشة مفتوحة، بشرط ألا تكون السجلات قد تغيّرت.';

  @override
  String get brainZReportReviewFailed =>
      'تعذّر إكمال الحفظ أو التراجع. حُفظت البيانات الحالية. راجع مجددًا؛ وإذا تغيّرت سجلات، فتحقّق منها في السجل الأصلي.';

  @override
  String get brainZReportSaveUndone =>
      'تم التراجع عن هذا الحفظ. سجلاتك السابقة لم تتغيّر.';

  @override
  String get aiGatewayTitle => 'الذكاء الاصطناعي عبر الإنترنت';

  @override
  String get aiGatewayDescription =>
      'يستخدم الذكاء الاصطناعي عبر الإنترنت موافقة منفصلة لكل نص. لا يُرسَل إلى مزوّد الذكاء الاصطناعي إلا النص الذي توافق عليه؛ وإذا لم تستخدم الذكاء الاصطناعي فلا يُشارَك شيء. يتحكّم الخادم في الحدود اليومية والإتاحة. يعمل التسجيل اليدوي دون ذكاء اصطناعي.';

  @override
  String get aiGatewayStatusAvailable => 'الذكاء الاصطناعي عبر الإنترنت متاح.';

  @override
  String get aiGatewayStatusUnavailable =>
      'الذكاء الاصطناعي عبر الإنترنت غير متاح حاليًا.';

  @override
  String get aiGatewayUnavailable =>
      'الذكاء الاصطناعي غير متاح أو تحتاج جلستك إلى معالجة. احتُفظ بنصك. يمكنك الإدخال يدويًا.';

  @override
  String get aiGatewayPaused =>
      'الذكاء الاصطناعي متوقف مؤقتًا من جهتنا لبعض الوقت. تم الاحتفاظ بنصك ولم يُحتسب شيء. يمكنك استخدام الإدخال اليدوي.';

  @override
  String get aiGatewayLimit =>
      'بلغت الحد المسموح لاستخدام الذكاء الاصطناعي. احتُفظ بنصك. يظل الإدخال اليدوي متاحًا.';

  @override
  String get aiShareTitle => 'هل تريد مشاركة هذا النص مع الذكاء الاصطناعي؟';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'سيُرسَل هذا النص عبر خادم LifeOS إلى $provider، النموذج $model، لتحويله إلى سجلات يمكنك مراجعتها أو للإجابة عن سؤالك. قد يتضمن النص معلومات صحية أو معلومات شخصية حساسة أخرى كتبتها، وسيُنقَل إلى الولايات المتحدة ويُعالَج هناك. لن تُضاف سجلات أخرى أو صوت أو صور. لا يخزّن LifeOS النص ولا رد الذكاء الاصطناعي على خادمه؛ وتحتفظ بهما Anthropic وفقًا لشروطها التجارية. ووفقًا للشروط التجارية لـ Anthropic، لا يُستخدمان لتدريب النماذج. بعد الإرسال لا يمكن سحب النص. الحد اليومي: $limit من طلبات الذكاء الاصطناعي. راجع النص أدناه.';
  }

  @override
  String get aiShareSend => 'أوافق، أرسل';

  @override
  String get aiShareConsentLabel =>
      'أوافق صراحةً على أن تعالج Anthropic هذا النص في الولايات المتحدة لهذا الطلب، بما في ذلك أي معلومات صحية.';

  @override
  String get aiSharePrivacyLink => 'سياسة الخصوصية';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC (الولايات المتحدة)';

  @override
  String get aiAnswerQuestionOnly =>
      'استنادًا إلى سؤالك فقط. لم يُشارَك سجلّك المحفوظ.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'المبالغ في هذه الإجابة لا تأتي من سجلاتك وقد لا تكون صحيحة. استخدم «اسأل سجلاتي» لبياناتك الخاصة.';

  @override
  String get aiGatewayReviewRequired =>
      'نتيجة طلب الذكاء الاصطناعي السابق غير معروفة. احتُفظ بنصك. يمكنك إرسال طلب جديد للذكاء الاصطناعي بعد نحو عشر دقائق. ما زال بإمكانك إضافة السجلات يدويًا.';

  @override
  String get aiGatewayNotRetryable =>
      'نتيجة هذا النص السابقة غير معروفة؛ لذا لا يمكن إرساله مجددًا الآن. احتُفظ بنصك. حاول مرة أخرى بعد نحو عشر دقائق أو أضف السجل يدويًا.';

  @override
  String get aiGatewayModelRefused =>
      'لم يردّ الذكاء الاصطناعي على هذا الطلب. احتُفظ بنصك.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'تعذّر استخدام ردّ الذكاء الاصطناعي. احتُفظ بنصك؛ يمكنك المحاولة مرة أخرى لاحقًا.';

  @override
  String get supportSummaryTitle => 'ملخص للدعم';

  @override
  String get supportSummaryDescription =>
      'راجع الملخص قبل نسخه. يتضمن إصدار التطبيق ورقم البنية، ونظام التشغيل، ووقت الإنشاء بتوقيت UTC، وإصدار مخطط البيانات، ورموز حالة المزامنة المحفوظة. تبقى القيم المفقودة غير معروفة. لا يتضمن السجلات أو المحتوى الشخصي. لا يُرسل أي شيء تلقائيًا.';

  @override
  String get supportSummaryGenerate => 'إنشاء ملخص';

  @override
  String get supportSummaryRefresh => 'تحديث الملخص';

  @override
  String get supportSummaryCopy => 'نسخ الملخص';

  @override
  String get supportSummaryCopied => 'تم نسخ الملخص';

  @override
  String get supportSummaryCopyFailed => 'تعذّر نسخ الملخص. حاول مرة أخرى.';

  @override
  String get supportSummaryGenerateFailed =>
      'تعذّر إنشاء الملخص. حاول مرة أخرى.';

  @override
  String get legalPrivacyS4P2 =>
      'قد يستخدم التدوين الصوتي وZ-Report خدمة التعرّف على الكلام في النظام. وقد يعالج مقدّم خدمة الكلام الصوت عبر الشبكة حسب الجهاز ونظام التشغيل والإعدادات. لا تتوفر ضمانات لإتاحة الخدمة أو اقتصار المعالجة على الجهاز. يمكنك اختيار كتابة النص بدلًا من ذلك.';

  @override
  String get healthPss10CollectionPaused =>
      'الاستبيانات الجديدة لمقياس PSS-10 غير متاحة مؤقتًا ريثما تُراجَع حقوق استخدامه وإصداراته اللغوية. السجلات الحالية لم تتغيّر. وتظل ميزات تتبّع التوتر الأخرى متاحة.';

  @override
  String get financeManualPendingNotice =>
      'قد يكون سجل سابق غير مكتمل. استأنفه، أو اختر «المال · معاملة جديدة» لبدء سجل منفصل.';

  @override
  String get financeManualResumeButton => 'استئناف السجل';

  @override
  String get settingsReauthTitle => 'سجّل الدخول مجددًا لحمايتك';

  @override
  String get settingsReauthBody =>
      'لحذف حسابك، يجب أن يكون آخر تسجيل دخول لك خلال آخر 10 دقائق. سجّل الدخول مجددًا بهذا الحساب. لم يُحذف حسابك.';

  @override
  String get settingsReauthButton => 'تسجيل الدخول مجددًا';

  @override
  String get settingsReauthButtonSemantics =>
      'سجّل الدخول مجددًا لمتابعة حذف حسابك';

  @override
  String get settingsReauthCancelled =>
      'لم يكتمل تسجيل الدخول. لم يُحذف حسابك.';

  @override
  String get settingsReauthOtherAccount =>
      'سجّلت الدخول بحساب آخر، لذلك لم يستمر الحذف. لم يُحذف أي حساب.';

  @override
  String get settingsReauthStillRequired =>
      'تعذّر التأكد من أن تسجيل دخولك حديث. لم يُحذف حسابك. يُرجى المحاولة مرة أخرى.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      'يتعذّر حاليًا التحقق من إمكانية الحذف الآمن الخاص بهذا الحساب. لم يُحذف الحساب أو السجلات المحلية.';

  @override
  String get todayStressComputationHeader =>
      'مؤشر التوتر — طريقة الحساب\n\nالدرجة = Σ (الوزن × القيمة المعيارية) × 100';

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
    return '▸ $name$suffix\n   القيمة الخام: $raw\n   $formula\n   القيمة المعيارية: $normalized\n   الوزن: $weight\n   المساهمة: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return 'المجموع = $total\nالدرجة = $score/100 ($level)\n\nالمراجع\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 الصحة: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value سعرة حرارية';
  }

  @override
  String aiSummaryProtein(String value) {
    return '$value غ بروتين';
  }

  @override
  String aiSummaryWater(String value) {
    return '$value مل ماء';
  }

  @override
  String aiSummarySleep(String value) {
    return '$value س نوم';
  }

  @override
  String aiSummaryCardio(String value) {
    return '$value د كارديو';
  }

  @override
  String get aiSummaryWorkoutDone => 'تمرين ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => 'استثمار';

  @override
  String get aiSummaryTxWithdraw => 'سحب';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 دراسة: $minutes د';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 التوافق: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ لم يُفهم: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return 'المتوسط: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => 'العمر';

  @override
  String get healthCardioFactorSystolic => 'ضغط الدم الانقباضي';

  @override
  String get healthCardioFactorTotalCholesterol => 'الكوليسترول الكلي';

  @override
  String get healthCardioFactorMaleSex => 'الجنس الذكري';

  @override
  String get healthCardioFactorSmoking => 'التدخين الحالي';

  @override
  String get receiptScanAction => 'مسح إيصال';

  @override
  String get receiptScanRationaleTitle => 'مسح إيصال';

  @override
  String get receiptScanRationaleBody =>
      'تُفتح الكاميرا لهذا المسح فقط. يُقرأ الإيصال على جهازك؛ ولا تُحفظ الصورة ولا تُرسل إلى أي مكان. يُعرض عليك المبلغ والتاريخ واسم المتجر الذي يُعثر عليه لتأكيده.';

  @override
  String get receiptScanContinue => 'متابعة';

  @override
  String get receiptScanCancel => 'إلغاء';

  @override
  String get receiptScanUnavailable =>
      'مسح الإيصالات غير متاح الآن. يمكنك كتابة المبلغ بدلًا من ذلك.';

  @override
  String get receiptScanNoTotal =>
      'لم يُعثر على إجمالي في هذا الإيصال. حاول مرة أخرى مع ظهور الإيصال كاملًا، أو اكتب المبلغ.';

  @override
  String get receiptScanFallbackLabel => 'إيصال';

  @override
  String receiptScanSheetDated(String date) {
    return 'تاريخ الإيصال: $date. قُرئت الصورة على جهازك ولم تُحفظ.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'لا يوجد تاريخ واضح على الإيصال، لذا سيُحفظ الإدخال بتاريخ $date. قُرئت الصورة على جهازك ولم تُحفظ.';
  }

  @override
  String get mcpSettingsTitle => 'اربط عميل الذكاء الاصطناعي';

  @override
  String get mcpSettingsSub => 'وصول للقراءة فقط لتطبيقك الخاص';

  @override
  String get mcpIntro =>
      'امنح تطبيقك الخاص (Claude وChatGPT وغيرهما) وصولاً للقراءة فقط إلى ملخص الفئات التي تختارها.';

  @override
  String get mcpConsent =>
      'مع هذا الاتصال يُحفظ ملخص الفئات المختارة مشفراً على الخادم. عندما يسأل عميلك، يفتحه الخادم في تلك اللحظة فقط ولا يحتفظ به. يمكن لأي شخص لديه الرمز قراءة هذا الملخص؛ لا تشاركه.';

  @override
  String get mcpLabelField => 'اسم الاتصال';

  @override
  String get mcpCategoriesLabel => 'الفئات';

  @override
  String get mcpCategoryOffHint => 'معطّلة في ذاكرة المرشد';

  @override
  String get mcpDurationLabel => 'المدة';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      many: '$days',
      few: '$days',
      two: '$days',
      one: '$days',
      zero: '$days',
    );
    return 'المدة بالأيام: $_temp0';
  }

  @override
  String get mcpCreate => 'إنشاء الاتصال';

  @override
  String get mcpNoCategory => 'اختر فئة واحدة على الأقل.';

  @override
  String get mcpTokenOnceTitle => 'انسخ رمزك الآن';

  @override
  String get mcpTokenOnceBody =>
      'لن يُعرض هذا الرمز مرة أخرى. يمكن لأي شخص يملكه قراءة الملخص؛ لا تشاركه.';

  @override
  String get mcpCopy => 'نسخ';

  @override
  String get mcpCopied => 'تم النسخ';

  @override
  String get mcpDone => 'تم';

  @override
  String get mcpConnections => 'اتصالاتك';

  @override
  String mcpExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get mcpRevoked => 'أُلغي';

  @override
  String get mcpRevokeWaiting =>
      'انتهى على هذا الهاتف. سيُبلَّغ الخادم فور إمكانية الوصول إليه.';

  @override
  String get mcpRevoke => 'إلغاء الوصول';

  @override
  String get mcpAccessLog => 'سجل الوصول';

  @override
  String get mcpAccessLogEmpty => 'لا يوجد وصول بعد.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return '$tool · $category · العناصر: $_temp0';
  }

  @override
  String get mcpUnavailable => 'خادم الاتصال ليس جاهزاً بعد.';

  @override
  String get mcpApproveTitle => 'طلب وصول';

  @override
  String mcpApproveWho(String client, String host) {
    return 'يطلب $client قراءة ملخص لسجلاتك. يذهب الرد إلى $host.';
  }

  @override
  String get mcpPeriodLabel => 'بيانات آخر';

  @override
  String get mcpApproveSample => 'مثال لما سيحصل عليه';

  @override
  String get mcpApproveSampleEmpty =>
      'لا يوجد شيء في هذه المجالات لهذه الفترة.';

  @override
  String mcpApproveKinds(String kinds) {
    return 'ما يُشارَك يومًا بيوم: $kinds.';
  }

  @override
  String get mcpApprovePatterns =>
      'وكذلك الأنماط التي وُجدت بينها في هذه الفترة.';

  @override
  String get mcpApproveSampleFailed =>
      'تعذّر إعداد الملخص، لذا لا يمكن مشاركة أي شيء الآن.';

  @override
  String mcpApproveEnds(String client) {
    return 'ينتهي الوصول بعد 15 دقيقة من استلام $client له، وفورًا إذا ألغيته.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return 'طلب $client مجال الصحة. لا تتم مشاركة سجلات الصحة مع التطبيقات الخارجية.';
  }

  @override
  String get mcpApproveHealthNote =>
      'لا تتم مشاركة بيانات Apple Health أو Health Connect أبدًا.';

  @override
  String get mcpApproveIrreversible => 'لا يمكن سحب ما قرأه التطبيق بالفعل.';

  @override
  String mcpApproveCountry(String client, String country) {
    return 'يقع $client في هذا البلد: $country. ما تسمح به يغادر التطبيق ويُرسل إلى هناك.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return 'ما يستلمه $client يخضع لشروطه الخاصة، لا لشروط LifeOS.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return 'وفقًا لشروطه، لا يدرّب $client نماذج الذكاء الاصطناعي على هذه البيانات.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return 'وفقًا لشروطه، قد يدرّب $client نماذج الذكاء الاصطناعي على هذه البيانات.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return 'وفقًا لشروطه، تختار في إعدادات $client ما إذا كان يجوز تدريب نماذج الذكاء الاصطناعي على هذه البيانات.';
  }

  @override
  String get mcpApproveTermsLink => 'قراءة شروطه';

  @override
  String get mcpApproveAllow => 'سماح';

  @override
  String get mcpApproveDeny => 'رفض';

  @override
  String mcpApproveDone(String client) {
    return 'تم منح الوصول. يمكنك العودة إلى $client.';
  }

  @override
  String get mcpApproveRefused =>
      'لا يمكن الرد على هذا الطلب: التطبيق المرسل غير معروف أو الرابط غير مكتمل.';

  @override
  String get mcpApproveConsent =>
      'اسمح أولًا بوصول التطبيقات الخارجية في إعدادات الخصوصية.';

  @override
  String get mcpServerAddress => 'عنوان لتطبيق الذكاء الاصطناعي';

  @override
  String get mcpServerAddressHint =>
      'أضف هذا العنوان في تطبيق الذكاء الاصطناعي. سيطلب موافقتك هنا في كل مرة.';

  @override
  String get aiReportEmailAction => 'أرسل إلى الدعم بالبريد';

  @override
  String get aiReportIncludeAnswer => 'إرفاق نص الإجابة';

  @override
  String get aiReportEmailSubject => 'بلاغ عن إجابة ذكاء اصطناعي في LifeOS';

  @override
  String aiReportNoMail(String email) {
    return 'لم يُعثر على تطبيق بريد. راسل $email.';
  }

  @override
  String get crisisTitle => 'لست وحدك';

  @override
  String get crisisBody =>
      'شكراً لكتابتك هذا. لا يستطيع LifeOS المساعدة في حالات الطوارئ، ولم يُرسل هذا النص إلى الذكاء الاصطناعي. إذا كنت في خطر فوري، فاتصل برقم الطوارئ المحلي. يمكنك أدناه العثور على خط مساعدة مجاني وسري في بلدك.';

  @override
  String get crisisFindHelpline => 'ابحث عن خط مساعدة';

  @override
  String get crisisClose => 'إغلاق';

  @override
  String get settingsRowCoachingTitle => 'التوجيه';

  @override
  String get settingsRowCoachingSub => 'اختر نبرة التوجيه';

  @override
  String get settingsRowMemoryTitle => 'الذاكرة';

  @override
  String get settingsRowMemorySub => 'ما يتذكره LifeOS من سجلاتك المؤكدة';

  @override
  String get settingsMemoryHeroNoAi => 'ما يتذكره LifeOS.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return 'لا توجد بعد علاقة ثابتة بين $a و$b في سجلاتك.';
  }

  @override
  String get aiShareTemporaryNote =>
      'محادثة مؤقتة: لا يحتفظ خادم LifeOS بهذا النص ولا ببصمته. ومن أجل حدّك اليومي للذكاء الاصطناعي يحتفظ فقط بالحساب والمعرّف وجلسة الدخول والوقت والنوع والخطة وقائمة الأسعار والطول بالرموز والتكلفة وما إذا اكتمل، لهذا الطلب.';

  @override
  String dataGoesTo(String places) {
    return 'إلى أين يذهب: $places.';
  }

  @override
  String get dataPlaceThisPhone => 'هذا الهاتف';

  @override
  String get dataPlaceLifeosServer => 'خادم LifeOS (Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '$provider، مزوّد الذكاء الاصطناعي عبر الإنترنت';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'عبر خادم LifeOS إلى الذكاء الاصطناعي عبر الإنترنت، فقط في نص توافق عليه في كل مرة';

  @override
  String get dataPlaceCrashService => 'Sentry، خدمة تقارير الأعطال';

  @override
  String get dataPlaceExternalTool =>
      'أداة الذكاء الاصطناعي الخارجية التي تربطها';

  @override
  String get aiMadeTag => 'من صنع الذكاء الاصطناعي';

  @override
  String get dataPlaceSpeechService =>
      'خدمة التعرف على الكلام في الهاتف، وقد تعالج صوتك عبر الإنترنت';

  @override
  String get dataPlaceAiProviderUnnamed =>
      'مزوّد الذكاء الاصطناعي عبر الإنترنت، ويُذكر اسمه قبل كل إرسال';

  @override
  String get mcpConsentNeeded =>
      'الوصول الخارجي للذكاء الاصطناعي متوقف، لذلك لم يُرسل شيء. شغّله أولًا من الأذونات.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تُرسَل أيضًا آخر رسائل هذه المحادثة، وعددها $count (أسئلتك وردود الذكاء الاصطناعي)، كسياق. لا يحتفظ LifeOS بها على خادمه.',
      many:
          'تُرسَل أيضًا آخر رسائل هذه المحادثة، وعددها $count (أسئلتك وردود الذكاء الاصطناعي)، كسياق. لا يحتفظ LifeOS بها على خادمه.',
      few:
          'تُرسَل أيضًا آخر رسائل هذه المحادثة، وعددها $count (أسئلتك وردود الذكاء الاصطناعي)، كسياق. لا يحتفظ LifeOS بها على خادمه.',
      two:
          'تُرسَل أيضًا آخر رسائل هذه المحادثة، وعددها $count (أسئلتك وردود الذكاء الاصطناعي)، كسياق. لا يحتفظ LifeOS بها على خادمه.',
      one:
          'تُرسَل أيضًا آخر رسالة في هذه المحادثة (سؤالك أو رد الذكاء الاصطناعي) كسياق. لا يحتفظ LifeOS بها على خادمه.',
      zero:
          'تُرسَل أيضًا آخر رسائل هذه المحادثة، وعددها $count (أسئلتك وردود الذكاء الاصطناعي)، كسياق. لا يحتفظ LifeOS بها على خادمه.',
    );
    return '$_temp0';
  }

  @override
  String get aiAnswerConversationOnly =>
      'استنادًا إلى هذه المحادثة فقط. لم تُشارَك سجلاتك المحفوظة.';

  @override
  String get brainChatNew => 'محادثة جديدة';

  @override
  String get brainChatDeviceOnly =>
      'تبقى هذه المحادثة في ذاكرة هذا الجهاز فقط، ولا تُحفظ ولا تُزامَن.';

  @override
  String get xferFeatureName => 'أغيّر هاتفي';

  @override
  String get xferNewPhoneEntry => 'لديّ نسخة احتياطية من هاتفي القديم';

  @override
  String get xferSettingsSub => 'انقل بياناتك إلى هاتف جديد عبر ملف مشفّر';

  @override
  String get xferExportIntro =>
      'يُنشئ هذا ملفًا مشفّرًا يحتوي على بياناتك ورمزًا. انقل الملف إلى هاتفك الجديد وأدخل الرمز هناك. لا يغادر أي شيء هذا الهاتف ما لم تشارك الملف.';

  @override
  String get xferExportCreate => 'إنشاء ملف النقل';

  @override
  String get xferExportWorking => 'جارٍ تحضير ملفك…';

  @override
  String get xferExportCodeTitle => 'رمز النقل الخاص بك';

  @override
  String get xferExportCodeNote =>
      'دوّن هذا الرمز أو احتفظ به في مكان آمن. لا يمكن فتح الملف بدونه، ولا يحتفظ التطبيق به. لا ترسل الرمز مع الملف.';

  @override
  String get xferExportShare => 'مشاركة الملف';

  @override
  String xferExportErrKeys(String contact) {
    return 'تعذّرت قراءة مفتاح الأمان على هذا الهاتف، لذا لم يُحزَم أي شيء. لم يتغيّر أي شيء. حاول مرة أخرى؛ وإن تكرر ذلك، تواصل مع $contact.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'تعذّر فتح بياناتك لتحزيمها. لم يتغيّر أي شيء. حاول مرة أخرى؛ وإن تكرر ذلك، تواصل مع $contact.';
  }

  @override
  String get xferExportErrConsistency =>
      'تعذّر إنشاء نسخة متسقة من بياناتك الآن. لم يتغيّر أي شيء. أغلق التطبيقات الأخرى وحاول مرة أخرى.';

  @override
  String get xferExportErrVerify =>
      'تعذّر التحقق من النسخة، لذا لم يُنشأ أي ملف. لم يتغيّر أي شيء. حاول مرة أخرى.';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'يحتوي هذا الهاتف على ملف بيانات لا يستطيع هذا الإصدار تحزيمه بأمان، لذا لم يُنشأ ملف النقل: فملف تنقصه بيانات أسوأ من عدم وجود ملف. بياناتك على هذا الهاتف لم تُمَس. يُرجى التواصل مع $contact وسنساعدك على نقلها.';
  }

  @override
  String xferExportErrOther(String contact) {
    return 'تعذّر إنشاء ملف النقل. لم يتغيّر أي شيء. حاول مرة أخرى؛ وإن تكرر ذلك، تواصل مع $contact.';
  }

  @override
  String get xferContactSupport => 'التواصل مع الدعم';

  @override
  String get xferRestoreIntro =>
      'اختر ملف النقل الذي أنشأته على هاتفك القديم وأدخل رمزه. لا يعمل هذا إلا على هاتف لا توجد عليه بيانات LifeOS بعد.';

  @override
  String get xferRestorePickFile => 'اختيار ملف النقل';

  @override
  String xferRestoreFileChosen(String name) {
    return 'الملف: $name';
  }

  @override
  String get xferRestoreCodeLabel => 'رمز النقل';

  @override
  String get xferRestoreStart => 'انقل بياناتي إلى هذا الهاتف';

  @override
  String get xferRestoreWorking => 'جارٍ فحص الملف ونقل بياناتك…';

  @override
  String get xferRestoreErrCodeFormat =>
      'لا يبدو هذا رمز نقل. تحقق منه وحاول مرة أخرى.';

  @override
  String get xferRestoreErrWrong =>
      'الرمز خاطئ أو الملف تالف. لم يتغيّر أي شيء على هذا الهاتف. تحقق من الرمز والملف.';

  @override
  String get xferRestoreErrNotPackage =>
      'هذا ليس ملف نقل من LifeOS. لم يتغيّر أي شيء.';

  @override
  String get xferRestoreErrNewer =>
      'أُنشئ هذا الملف بإصدار أحدث من LifeOS. حدّث التطبيق على هذا الهاتف وحاول مرة أخرى. لم يتغيّر أي شيء.';

  @override
  String get xferRestoreErrDamaged =>
      'الملف ناقص أو تالف. انسخه مرة أخرى من الهاتف القديم. لم يتغيّر أي شيء.';

  @override
  String get xferRestoreErrHasData =>
      'يحتوي هذا الهاتف بالفعل على بيانات LifeOS، لذا لم يُستبدل أي شيء. لا يعمل نقل البيانات إلا إلى هاتف لا توجد عليه بيانات.';

  @override
  String get xferRestoreErrStorage =>
      'تعذّرت قراءة التخزين الآمن للهاتف قبل قليل. لم يتغيّر أي شيء. حاول مرة أخرى بعد قليل.';

  @override
  String get xferRestoreErrPlacement =>
      'توقف نقل بياناتك قبل اكتماله. ملفاتك في أمان. أغلق LifeOS تمامًا ثم افتحه مرة أخرى؛ وسيواصل النقل.';

  @override
  String get xferRestoreErrPending =>
      'هناك عملية نقل قيد التنفيذ بالفعل. أغلق LifeOS تمامًا ثم افتحه مرة أخرى لمتابعتها.';

  @override
  String xferRestoreErrOther(String contact) {
    return 'تعذّر نقل بياناتك. لم يُحذف أي شيء. حاول مرة أخرى؛ وإن تكرر ذلك، تواصل مع $contact.';
  }

  @override
  String get xferRestoreDoneTitle => 'بياناتك الآن على هذا الهاتف';

  @override
  String get xferRestoreDoneBody =>
      'أغلق LifeOS تمامًا ثم افتحه مرة أخرى للمتابعة.';

  @override
  String get xferRestoreAsideNote =>
      'الملفات التي تعذّرت قراءتها على هذا الهاتف حُفظت جانبًا ولم تُحذف.';

  @override
  String get xferResumeFailedTitle => 'توقف النقل قبل اكتماله';

  @override
  String get xferResumeFailedBody =>
      'لم يتمكن LifeOS من إكمال نقل بياناتك. لم يُحذف أي شيء. يمكنك المحاولة مرة أخرى، أو التخلي عن هذا النقل وفتح التطبيق بشكل طبيعي.';

  @override
  String get xferResumeAbandon => 'التخلي عن هذا النقل';

  @override
  String get xferLegacyTitle => 'نسخ احتياطية قديمة غير مشفّرة';

  @override
  String xferLegacyBody(int count) {
    return 'ملفات النسخ الاحتياطي القديمة من الإصدارات السابقة: $count. وهي مخزّنة على هذا الهاتف دون تشفير وتحتوي على سجلات كنص عادي.';
  }

  @override
  String get todayPriorityTitle => 'يحتاج إلى اهتمام';

  @override
  String get todayPriorityWhyNow => 'لماذا الآن';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return '$kind: متأخر منذ $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: اليوم';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: غدًا';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return '$kind: بعد $_temp0';
  }

  @override
  String get todayPriorityWarrantyToday => 'ينتهي الضمان اليوم';

  @override
  String get todayPriorityWarrantyTomorrow => 'ينتهي الضمان غدًا';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'ينتهي الضمان بعد $_temp0';
  }

  @override
  String get todayPrioritySheetRaw => 'ما كتبته';

  @override
  String get todayPrioritySheetType => 'النوع';

  @override
  String get todayPrioritySheetDate => 'التاريخ';

  @override
  String get todayPrioritySheetSource => 'المصدر';

  @override
  String get todayPrioritySheetConfirmed => 'وقت التأكيد';

  @override
  String get todayPrioritySourceUserManual => 'كتبته بنفسك';

  @override
  String get todayPrioritySourceImportCsv => 'استيراد CSV';

  @override
  String get todayPrioritySourceHealthkit => 'بيانات الصحة';

  @override
  String get todayPrioritySourceCalendar => 'التقويم';

  @override
  String get todayPrioritySourcePhotoOcr => 'مسح صورة';

  @override
  String get todayPrioritySourceParsedAi => 'قُرئ من نصك';

  @override
  String xferLegacyHint(String feature) {
    return 'هل تريد الاحتفاظ بنسخة؟ أنشئ أولًا ملفًا مشفّرًا عبر “$feature”.';
  }

  @override
  String get xferLegacyDelete => 'حذفها';

  @override
  String get xferLegacyKeep => 'الإبقاء عليها حاليًا';

  @override
  String get xferLegacyConfirmTitle =>
      'هل تريد حذف ملفات النسخ الاحتياطي القديمة؟';

  @override
  String get xferLegacyConfirmBody =>
      'ستُحذف من هذا الهاتف ولا يمكن استعادتها.';

  @override
  String get xferLegacyDeleted => 'حُذفت ملفات النسخ الاحتياطي القديمة.';

  @override
  String get xferLegacyShared =>
      'قد تحتوي هذه الملفات أيضًا على سجلات أشخاص آخرين استخدموا التطبيق على هذا الهاتف.';

  @override
  String get xferLegacyOnlyCopy =>
      'قد يحتوي أحد هذه الملفات على سجلات غير موجودة في التطبيق. إذا حذفته، فستُفقد تلك السجلات نهائيًا.';

  @override
  String get xferLegacyReview => 'عرض';

  @override
  String get xferLegacyDeleteFailed =>
      'تعذّر حذف ملفات النسخ الاحتياطي القديمة. يُرجى المحاولة مرة أخرى.';

  @override
  String get xferDeviceBackupNotice =>
      'لا تتضمن النسخة الاحتياطية الخاصة بهاتفك (iCloud أو Google) بيانات LifeOS. قبل تغيير الهاتف، أنشئ ملف نقل من هنا. لا يتضمن هذا الملف سطور يوميات الامتنان بعد.';

  @override
  String xferBackupNotice(String feature) {
    return 'لم تعد تُنشأ نسخ احتياطية جديدة بنص عادي. لنسخ بياناتك احتياطيًا أو نقلها، استخدم “$feature” في الإعدادات.';
  }

  @override
  String get memoryAskEntry => 'اسأل سجلاتي';

  @override
  String get memoryAskHint => 'مثال: ما الفواتير التي استحقت الشهر الماضي؟';

  @override
  String get memoryAskSend => 'اسأل';

  @override
  String get memoryNotUnderstood => 'لم أفهم ذلك. يمكنك أن تسأل مثل:';

  @override
  String get memoryExampleBill => 'ما الفواتير التي استحقت الشهر الماضي؟';

  @override
  String get memoryExampleWarranty => 'هل لدي ضمان على وشك الانتهاء؟';

  @override
  String get memoryExampleAppointment => 'هل لدي مواعيد هذا الأسبوع؟';

  @override
  String get memoryUnreadable =>
      'لم أستطع قراءة سجلاتك الآن، لذلك لا يمكنني الإجابة. حاول مرة أخرى لاحقًا.';

  @override
  String get memoryUnsupported =>
      'لا يمكنني الإجابة عن هذا من سجلاتك بعد. المصروفات والدخل والمجاميع وسجلات الصحة غير مشمولة.';

  @override
  String get memoryTopicBill => 'فاتورة';

  @override
  String get memoryTopicAppointment => 'موعد';

  @override
  String get memoryTopicWarranty => 'ضمان';

  @override
  String get memoryPeriodAll => 'كل التواريخ';

  @override
  String get memoryPeriodToday => 'اليوم';

  @override
  String get memoryPeriodTomorrow => 'غدًا';

  @override
  String get memoryPeriodThisWeek => 'هذا الأسبوع';

  @override
  String get memoryPeriodLastWeek => 'الأسبوع الماضي';

  @override
  String get memoryPeriodThisMonth => 'هذا الشهر';

  @override
  String get memoryPeriodLastMonth => 'الشهر الماضي';

  @override
  String get memoryPeriodUpcoming => 'القادم (من اليوم حتى بعد 30 يومًا)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'الأيام القادمة: $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$days يوم',
    );
    return 'الأيام الماضية: $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return 'الفترة: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سجل ($topic)',
      many: '$n سجلًا ($topic)',
      few: '$n سجلات ($topic)',
      two: 'سجلان ($topic)',
      one: 'سجل واحد ($topic)',
      zero: 'لا سجلات ($topic)',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'نعم';

  @override
  String memoryNoneInRange(String topic) {
    return 'ليس لديك سجلات مؤكدة ($topic) في هذه الفترة.';
  }

  @override
  String memoryNoRecords(String topic) {
    return 'لم تؤكد أي سجلات ($topic) بعد، لذلك لا أعرف.';
  }

  @override
  String get memoryLimitsTitle => 'الحدود';

  @override
  String get memoryLimitOnlyConfirmed => 'تُحتسب فقط السجلات التي أكدتها.';

  @override
  String get memoryLimitBillNoPayment =>
      'الفواتير لا تحفظ حالة الدفع، لذلك لا أستطيع معرفة أيها دُفع.';

  @override
  String get memoryLimitWarrantyEnd =>
      'يُعامل التاريخ المحفوظ للضمان على أنه تاريخ انتهائه.';

  @override
  String get memorySourcesTitle => 'السجلات المصدر';

  @override
  String get memoryItemAmount => 'المبلغ';

  @override
  String get settingsStreakShowTitle => 'إظهار السلاسل';

  @override
  String get settingsStreakShowSub =>
      'متوقفة افتراضيًا. يوم واحد فائت لا يكسر السلسلة.';

  @override
  String get settingsStreakPauseTitle => 'إيقاف السلاسل مؤقتًا';

  @override
  String get settingsStreakPauseSub =>
      'الأيام الموقوفة لا تكسر سلسلتك ولا تُحتسب. أوقف الخيار للاستئناف.';

  @override
  String get todayFocusTitle => 'محاور تركيز اليوم';

  @override
  String get todayFocusSub => 'اختر ما يظهر أولًا في اليوم';

  @override
  String get todayFocusIntro =>
      'اختر ما تريد أن يظهر أولًا في اليوم. إذا تركته فارغًا يُستخدم الترتيب العام.';

  @override
  String get todayFocusAreaBills => 'الفواتير';

  @override
  String get todayFocusAreaAppointments => 'المواعيد';

  @override
  String get todayFocusAreaWarranties => 'الضمانات';

  @override
  String get todayFocusGeneralHint =>
      'لم تختر شيئًا: تستخدم شاشة «اليوم» الترتيب العام.';

  @override
  String get todayFocusSave => 'حفظ';

  @override
  String get todayFocusSaved => 'تم حفظ محاور التركيز';

  @override
  String get todayFocusOnbTitle =>
      'ما الذي تريد أن تعرضه شاشة «اليوم» أولًا؟ (اختياري)';

  @override
  String get nehirSensitiveShow => 'إظهار السجلات الحساسة';

  @override
  String get nehirSensitiveShowSub =>
      'الصحة والمال والأمور الشخصية في تدفق اليوم هذا. متوقف ما لم تفعّله.';

  @override
  String get nehirSensitiveJournalHidden =>
      'تبقى مدخلات اليوميات السابقة مخفية ما دامت السجلات الحساسة متوقفة.';

  @override
  String get nehirAxisPast => 'الماضي';

  @override
  String get nehirAxisNow => 'الآن';

  @override
  String get nehirAxisFuture => 'القادم';

  @override
  String get nehirAxisDayEnd => 'نهاية اليوم';

  @override
  String get nehirAxisTimed => 'بوقت محدد';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'غدًا · العناصر: $_temp0';
  }

  @override
  String get nehirTomorrowNone => 'غدًا · لا شيء مخطط';

  @override
  String get nehirEmptyPlan => 'لا شيء مخطط اليوم.';

  @override
  String get nehirSaySomething => 'يمكنك أن تقول:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => 'هل هناك جهاز ينتهي ضمانه قريباً؟';

  @override
  String get nehirMood => 'المزاج';

  @override
  String get nehirJournalHint => 'اليوميات… ما الذي يدور في بالك؟';

  @override
  String get nehirJournalSave => 'حفظ';

  @override
  String get nehirJournalSaved => 'تم حفظ اليوميات';

  @override
  String get nehirJournalReadOnly =>
      'تُكتب اليوميات اليوم فقط؛ هذا اليوم للعرض فقط.';

  @override
  String get nehirJournalNone => 'لا توجد يوميات لهذا اليوم.';

  @override
  String get nehirMore => 'المزيد';

  @override
  String get nehirArchive => 'الأرشيف — الأيام الماضية';

  @override
  String get nehirPrograms => 'البرامج';

  @override
  String get nehirAiJournal => 'يوميات الذكاء الاصطناعي';

  @override
  String get nehirZReport => 'تقرير Z';

  @override
  String get nehirQuickTooltip => 'إدخال سريع';

  @override
  String get nehirQuickTitle => 'إدخال سريع';

  @override
  String get nehirQuickNote => 'إدخال يدوي. الطريقة الرئيسية: أخبر أو اسأل.';

  @override
  String get nehirSummaryTitle => 'ملخص اليوم';

  @override
  String get nehirSummaryNone => 'لا يوجد شيء مسجّل لهذا اليوم.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'الروتينات: اكتمل $done من $total';
  }

  @override
  String nehirSummaryRecords(int n) {
    return 'السجلات المؤكدة: $n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return 'الماء: $ml مل';
  }

  @override
  String get nehirWaterTitle => 'الماء';

  @override
  String get nehirWaterAdd250 => '+250 مل';

  @override
  String get nehirWaterAdd500 => '+500 مل';

  @override
  String get nehirWaterTodayOnly => 'يمكن إضافة الماء اليوم فقط.';

  @override
  String get nehirJumpTomorrow => 'غدًا';

  @override
  String get nehirJumpNextWeek => 'الأسبوع القادم';

  @override
  String get nehirJumpNextMonth => 'الشهر القادم';

  @override
  String get nehirJumpClose => 'إغلاق';

  @override
  String get nehirPrevMonth => 'الشهر السابق';

  @override
  String get nehirNextMonth => 'الشهر التالي';

  @override
  String get nehirPrevWeek => 'الأسبوع السابق';

  @override
  String get nehirNextWeek => 'الأسبوع التالي';

  @override
  String get nehirWeeklySummary => 'الملخص الأسبوعي';

  @override
  String get nehirMonthlyDigest => 'الملخص الشهري';

  @override
  String get nehirCellToday => 'اليوم';

  @override
  String get nehirAmendKeepsOld => 'تبقى القيمة القديمة في سجل التعديلات.';

  @override
  String get nehirAmendSaved =>
      'تم حفظ التصحيح؛ القيمة القديمة في سجل التعديلات.';

  @override
  String get nehirAmendFailed => 'تعذّر حفظ التصحيح؛ السجل لم يتغير.';

  @override
  String get nehirAmendNotForKind =>
      'تُكتب سجلات القياسات والمالية في شاشات أخرى أيضًا، لذلك لا يمكن تصحيحها هنا؛ عدّلها في الشاشة المناسبة.';

  @override
  String get nehirAmendFuture =>
      'لا يمكن نقل سجل مكتمل (إيصال) إلى تاريخ مستقبلي.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة اليوم',
      many: '$count معاملة اليوم',
      few: '$count معاملات اليوم',
      two: 'معاملتان اليوم',
      one: 'معاملة واحدة اليوم',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل صحي اليوم',
      many: '$count سجلًا صحيًا اليوم',
      few: '$count سجلات صحية اليوم',
      two: 'سجلان صحيان اليوم',
      one: 'سجل صحي واحد اليوم',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روتين نشط',
      many: '$count روتينًا نشطًا',
      few: '$count روتينات نشطة',
      two: 'روتينان نشطان',
      one: 'روتين نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote =>
      'يفتح شاشة المجال الحالية؛ تبقى سجلاتك في مكانها.';

  @override
  String get importPdfFormatNote =>
      'تُقرأ أيضًا كشوف الحساب بصيغة PDF التي تحتوي على نص قابل للتحديد على جهازك؛ ملفات PDF الممسوحة ضوئيًا غير مدعومة.';

  @override
  String get importPdfNoText =>
      'لم يُعثر على نص في ملف PDF هذا. ربما يكون ممسوحًا ضوئيًا، وLifeOS لا يجري OCR.';

  @override
  String get importPdfNoRows =>
      'لم يُعثر في ملف PDF هذا على أسطر تحتوي على تاريخ ومبلغ.';

  @override
  String get importPdfEncrypted =>
      'ملف PDF هذا محمي بكلمة مرور أو مشفّر؛ أزل الحماية وحاول مرة أخرى.';

  @override
  String get importPdfUnreadable =>
      'تعذّرت قراءة ملف PDF هذا؛ ربما الملف تالف.';

  @override
  String importPdfTooManyPages(int max) {
    return 'يحتوي ملف PDF هذا على أكثر من $max صفحة؛ قسّمه وحاول مرة أخرى.';
  }

  @override
  String get nehirChangesTitle => 'التغييرات';

  @override
  String get nehirChangesPeriodLabel => 'النطاق الزمني';

  @override
  String get nehirChangesPeriodWeek => 'الأسبوع الماضي';

  @override
  String get nehirChangesPeriodMonth => 'هذا الشهر';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم فيها سجلات ضمن هذا النطاق',
      many: '$count يومًا فيها سجلات ضمن هذا النطاق',
      few: '$count أيام فيها سجلات ضمن هذا النطاق',
      two: 'يومان فيهما سجلات ضمن هذا النطاق',
      one: 'يوم واحد فيه سجلات ضمن هذا النطاق',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'المصدر: سجلات القياسات';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'المصدر: $count يوم مشترك',
      many: 'المصدر: $count يومًا مشتركًا',
      few: 'المصدر: $count أيام مشتركة',
      two: 'المصدر: يومان مشتركان',
      one: 'المصدر: يوم مشترك واحد',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => 'الثقة: محسوبة من السجلات';

  @override
  String get nehirChangesConfStrong => 'الثقة: عالية';

  @override
  String get nehirChangesConfCandidate => 'الثقة: مرشّحة';

  @override
  String get nehirChangesRelationLabel => 'علاقة محتملة (ليست سببية)';

  @override
  String get nehirChangesNoDiff =>
      'المقارنة مع النطاق السابق غير متاحة بعد؛ يظهر هنا فقط ما يمكن عدّه من السجلات.';

  @override
  String get nehirChangesEmpty =>
      'لا توجد سجلات لعرضها في هذا النطاق. ستظهر هنا عند إضافة سجلات.';

  @override
  String get nehirChangesMismatchLabel => 'تناقض';

  @override
  String get lifeStringsChatAdd => 'أضف في المحادثة';

  @override
  String get lifeStringsChatReply => 'ردّ في المحادثة';

  @override
  String get lifeStringsChatFix => 'صحّح في المحادثة';

  @override
  String get lifeStringsChatAsk => 'اسأل في المحادثة';

  @override
  String get lifeStringsNotMedical => 'هذه ليست نصيحة طبية.';

  @override
  String get lifeStringsNotInvestment => 'هذه ليست نصيحة استثمارية.';

  @override
  String get lifeStringsCorrelationNote =>
      'الأنماط ارتباطات وليست أسبابًا. ليست تشخيصًا ولا نصيحة، بل إشارة تستحق المتابعة.';

  @override
  String get lifeStringsToday => 'اليوم';

  @override
  String get lifeStringsGoalsLabel => 'أهداف اليوم';

  @override
  String get lifeStringsSearch => 'بحث';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'المهام المنجزة $pct٪';
  }

  @override
  String get lifeStringsTasksName => 'المهام اليومية';

  @override
  String get lifeStringsWaterName => 'الماء';

  @override
  String get lifeStringsCaloriesIn => 'السعرات المتناولة';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      many: '$total',
      few: '$total',
      two: '$total',
      one: '$total',
      zero: '$total',
    );
    return 'المهام: $done / $_temp0';
  }

  @override
  String get lifeStringsRoutines => 'الروتينات';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total مكتملة';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'لا توجد روتينات بعد.';

  @override
  String get lifeStringsTasksTitle => 'مهام اليوم';

  @override
  String get lifeStringsDiscover => 'استكشف';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'المجالات: $_temp0';
  }

  @override
  String get lifeStringsInsights => 'رؤى';

  @override
  String get lifeStringsPatternsTag => 'نمط';

  @override
  String get lifeStringsInsightTag => 'رؤية';

  @override
  String get lifeStringsSuggestionTag => 'اقتراح';

  @override
  String get yasamStringsSections => 'الأقسام';

  @override
  String get yasamStringsAlignmentBarLabel => 'توافق اليوم';

  @override
  String get yasamStringsGoalIntroTitle =>
      'لم يعد تحديد الأهداف على هذه الشاشة';

  @override
  String get yasamStringsGoalIntroBody =>
      'تحديد الأهداف عبر المحادثة قادم قريبًا. حاليًا تعرض هذه الشاشة أهدافك المحفوظة.';

  @override
  String get yasamStringsGoalSafetyNote =>
      'تحديد هدف ليس تقييمًا طبيًا أو نفسيًا. إذا كنت تفكر في إيذاء نفسك، فستوجّهك المحادثة إلى خط مساعدة؛ وفي حالة الطوارئ اتصل برقم الطوارئ المحلي.';

  @override
  String get yasamStringsGoalsSaved => 'الأهداف المحفوظة';

  @override
  String get yasamStringsGoalsNoneSaved => 'لا أهداف محفوظة بعد.';

  @override
  String get yasamStringsHabitsTitle => 'عاداتك';

  @override
  String get yasamStringsHabitsEmpty => 'لا عادات بعد.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n ي';
  }

  @override
  String get yasamStringsHabitDoneToday => 'تم اليوم';

  @override
  String get yasamStringsHabitNotYet => 'لم يتم بعد اليوم';

  @override
  String yasamStringsWeekOf(int w) {
    return 'الأسبوع $w / 12';
  }

  @override
  String get yasamStringsQpGoals => 'الأهداف';

  @override
  String get yasamStringsQpEmptyBody => 'لا توجد خطة لهذا الربع.';

  @override
  String get yasamStringsQpTimeline => 'المحطات الرئيسية';

  @override
  String get yasamStringsQpNoMilestones => 'لا محطات رئيسية بعد.';

  @override
  String get benStringsSettingsTitle => 'أنا';

  @override
  String get benStringsForget => 'انسَ';

  @override
  String get benStringsAddFact => 'إضافة';

  @override
  String get benStringsSelected => 'محدد';

  @override
  String get benStringsProfileSummaryLabel => 'ملخص الملف الشخصي';

  @override
  String get benStringsSaving => 'جارٍ الحفظ';

  @override
  String get benStringsPlanSelected => 'محددة';

  @override
  String get benStringsPlanNotSelected => 'غير محددة';

  @override
  String get benStringsLastBackup => 'آخر نسخة احتياطية';

  @override
  String get benStringsNoBackupYet => 'لا نسخة احتياطية بعد';

  @override
  String get benStringsOnThisDevice => 'على هذا الجهاز';

  @override
  String get benStringsDays7 => '7 أيام';

  @override
  String get benStringsDays30 => '30 يومًا';

  @override
  String get benStringsArchivedSection => 'المؤرشف';

  @override
  String get benStringsSupportSection => 'الدعم';

  @override
  String get benStringsExportSection => 'التصدير';

  @override
  String get benStringsLogsLevelSection => 'المستوى';

  @override
  String get benStringsLogsActionsSection => 'الإجراءات';

  @override
  String get benStringsLogsEntriesSection => 'السجلات';

  @override
  String get yasamStringsGratitudeScreenTitle => 'يوميات الامتنان';

  @override
  String get yasamStringsGratitudeWeekLabel => 'آخر 7 أيام';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'الملاحظات: $_temp0';
  }

  @override
  String get yasamStringsGratitudeYesterday => 'أمس';

  @override
  String get yasamStringsGratitudeEmpty => 'لا ملاحظات امتنان بعد.';

  @override
  String get yasamStringsMeditationScreenTitle => 'التأمل';

  @override
  String get yasamStringsBreathingScreenTitle => 'التنفس';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'أنشطة نمط الحياة';

  @override
  String get yasamStringsStatusTodo => 'للقيام به';

  @override
  String get yasamStringsStatusInProgress => 'جارٍ';

  @override
  String get yasamStringsStatusCompleted => 'تم';

  @override
  String get yasamStringsStatusDropped => 'متروك';

  @override
  String get yasamStringsJournalNoEntry => 'لا سجل لهذا اليوم.';

  @override
  String get yasamStringsJournalRecent => 'السجلات الأخيرة';

  @override
  String get yasamStringsJournalCaffeine => 'الكافيين (أكواب)';

  @override
  String get yasamStringsJournalAlcohol => 'الكحول (وحدات)';

  @override
  String get yasamStringsJournalScreen => 'وقت الشاشة';

  @override
  String get yasamStringsJournalOutdoor => 'الوقت في الهواء الطلق';

  @override
  String get yasamStringsJournalSocial => 'اللقاءات الاجتماعية';

  @override
  String get yasamStringsJournalStress => 'مستوى التوتر';

  @override
  String get yasamStringsJournalNotes => 'ملاحظة';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m د';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h س $r د';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$hس';
  }

  @override
  String get yasamStringsCharacterScreenTitle => 'الشخصية';

  @override
  String get yasamStringsVisionScreenTitle => 'الرؤية';

  @override
  String get yasamStringsVisionEmpty => 'لم تُكتب رؤية بعد.';

  @override
  String get yasamStringsAreaHealth => 'الصحة';

  @override
  String get yasamStringsAreaWealth => 'المال';

  @override
  String get yasamStringsAreaRelationships => 'العلاقات';

  @override
  String get yasamStringsAreaGrowth => 'النمو';

  @override
  String get yasamStringsAreaContribution => 'المساهمة';

  @override
  String get yasamStringsAreaLifestyle => 'نمط الحياة';

  @override
  String get yasamStringsProjectScreenTitle => 'المشروع';

  @override
  String get yasamStringsProjectNoSteps => 'لا خطوات بعد.';

  @override
  String get yasamStringsProjectSteps => 'الخطوات';

  @override
  String get yasamStringsFreedomScreenTitle => 'حاسبة الحرية';

  @override
  String get yasamStringsTemplatesChatHint =>
      'تطبيق القالب عبر المحادثة قادم قريبًا.';

  @override
  String get financeForecastTitle => 'الأيام الـ30/90 القادمة';

  @override
  String get financeForecastRowSub => 'تقدير من سجلاتك';

  @override
  String get financeForecastRange30 => '30 يومًا';

  @override
  String get financeForecastRange90 => '90 يومًا';

  @override
  String get financeForecastLoad => 'الاشتراكات والفواتير';

  @override
  String get financeForecastIncome => 'الدخل المتوقع';

  @override
  String get financeForecastVar => 'تقدير الإنفاق اليومي';

  @override
  String get financeForecastNet => 'الصافي';

  @override
  String financeForecastSkipped(int count) {
    return 'غير مشمولة في التقدير: $count (لا يوجد تاريخ أو دورية قابلة للاستخدام)';
  }

  @override
  String get financeForecastEmptyTitle => 'لا يوجد ما يُقدَّر بعد';

  @override
  String get financeForecastEmptyBody =>
      'أضف اشتراكات أو دخلًا بتاريخ استحقاق، مع إنفاق بضعة أيام، وسيظهر التقدير هنا.';

  @override
  String get financeForecastDisclaimer =>
      'هذا تقدير وليس يقينًا. يعتمد على سجلاتك المحفوظة وإنفاقك السابق.';

  @override
  String get financeForecastError => 'تعذّر تحميل التقدير.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return 'النطاق المحتمل: من $low إلى $high';
  }

  @override
  String get financeForecastRangeNote =>
      'نطاق مبني على إنفاقك اليومي خلال آخر 90 يومًا. هذا تقدير، وقد يختلف الواقع.';

  @override
  String get chatClose => 'إغلاق المحادثة';

  @override
  String get chatGuide =>
      'اكتب ما فعلته اليوم أو قله أو صوّره؛ يسجّله LifeOS. يمكنك أيضًا السؤال عن سجلاتك هنا.';

  @override
  String get chatHint => 'رسالة';

  @override
  String get chatHintAiOff => 'اكتب الآن؛ وتتم المعالجة لاحقًا';

  @override
  String get chatAiOffTitle => 'الذكاء الاصطناعي متوقف حاليًا';

  @override
  String get chatAiOffBody =>
      'حفظتُ ما كتبته كملاحظة. عند تشغيل الذكاء الاصطناعي سأحوّلها إلى سجل وأطلب موافقتك.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'الملاحظات المعلّقة: $_temp0';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'الذكاء الاصطناعي يعمل. هل أحوّل ملاحظاتك المعلّقة ($_temp0) إلى سجلات؟';
  }

  @override
  String get chatProcessNow => 'عالج الآن';

  @override
  String get chatAdd => 'إضافة';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get chatReceipt => 'إيصال';

  @override
  String get chatGallery => 'المعرض';

  @override
  String get chatPhotoReceived =>
      'استلمتُ صورتك. قراءة السجلات من الصور غير متاحة بعد؛ اكتب ما تُظهره وسأسجّله.';

  @override
  String get chatPhotoLost =>
      'تعذّر الاحتفاظ بصورة اخترتها قبل إغلاق التطبيق. اخترها مرة أخرى إن كنت لا تزال تحتاجها.';

  @override
  String get chatTemporaryStart => 'ابدأ محادثة مؤقتة';

  @override
  String get chatTemporaryEnd => 'أنهِ المحادثة المؤقتة';

  @override
  String get chatTemporaryBanner =>
      'محادثة مؤقتة: عندما تغادرها لا يبقى منها شيء على هذا الهاتف. ما تحفظه بنفسك يبقى، من دون هذه الكلمات.';

  @override
  String get chatTemporaryToPhone =>
      'كلماتك لا تذهب إلى أحد: تُقرأ على هذا الهاتف فقط.';

  @override
  String get chatTemporaryToAi =>
      'تذهب كلماتك إلى الذكاء الاصطناعي عبر الإنترنت فقط عندما توافق على كل رسالة. لا يحتفظ خادم LifeOS بأي نص ولا ببصمته؛ ومن أجل حدّك اليومي يحتفظ فقط بالحساب والمعرّف وجلسة الدخول والوقت والنوع والخطة وقائمة الأسعار والطول بالرموز والتكلفة وما إذا اكتمل، لكل طلب.';

  @override
  String get chatTemporaryNotKept =>
      'لم يُحفظ: المحادثة المؤقتة لا تحتفظ بشيء لوقت لاحق. قله مرة أخرى في محادثة عادية إذا أردت حفظه.';

  @override
  String get chatVoiceStart => 'إملاء صوتي';

  @override
  String get chatVoiceStop => 'إيقاف الاستماع';

  @override
  String get chatSend => 'إرسال';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سجل. سأحفظها',
      many: '$n سجلًا. سأحفظها',
      few: '$n سجلات. سأحفظها',
      two: 'سجلين ($n). سأحفظهما',
      one: 'سجلًا واحدًا. سأحفظه',
      zero: '$n سجل. سأحفظها',
    );
    return 'وجدتُ $_temp0 عند موافقتك:';
  }

  @override
  String get chatApprove => 'موافقة';

  @override
  String get chatFix => 'تعديل';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تم حفظ $n سجل',
      many: 'تم حفظ $n سجلًا',
      few: 'تم حفظ $n سجلات',
      two: 'تم حفظ سجلين ($n)',
      one: 'تم حفظ سجل واحد',
      zero: 'تم حفظ $n سجل',
    );
    return '$_temp0.';
  }

  @override
  String get chatNothingApplied =>
      'تعذّر حفظ أي شيء. نصّك محفوظ؛ يمكنك المحاولة مجددًا.';

  @override
  String get chatFixHint => 'عدّل الرسالة وأرسلها مرة أخرى.';

  @override
  String get chatFixKeptPending => 'في الحقل نص؛ ملاحظتك المعلّقة لم تُحذف.';

  @override
  String get chatDeleteNote => 'حذف الملاحظة';

  @override
  String get chatNoRecords =>
      'لم أستطع تحويل ذلك إلى سجل. هل يمكنك إضافة بعض التفاصيل؟';

  @override
  String get chatThinking => 'أفكّر…';

  @override
  String get chatUnknownRow => 'لم يُفهم';

  @override
  String get chatSaveFailed =>
      'لم أستطع حفظ الملاحظة. نصّك محفوظ؛ حاول مرة أخرى.';

  @override
  String get chatTwinSkipped => 'يوجد سجل مشابه؛ لم تتم إضافته مرة أخرى.';

  @override
  String get chatFailedBeforeWrite => 'تعذّرت المعالجة. لم يُحفظ شيء.';

  @override
  String get chatKindWater => 'ماء';

  @override
  String get chatKindSleep => 'نوم';

  @override
  String get chatKindExpense => 'مصروف';

  @override
  String get chatKindIncome => 'دخل';

  @override
  String get chatKindMood => 'مزاج';

  @override
  String get chatKindRecord => 'سجل';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '120 \$ بقالة';

  @override
  String get chatExampleIncome => '3000 \$ salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return 'أحتاج إلى الكمية الدقيقة لتسجيل ذلك ($names). لم أحفظ أي سجل؛ هل يمكنك كتابته مجددًا مع الكمية؟ مثال: $example';
  }

  @override
  String chatRawLine(String raw) {
    return 'ما كتبته: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      'الصياغة تبدو غير مؤكدة (نفي أم ماضٍ أم مستقبل؟). راجع النص الأصلي ووافق فقط إن كان صحيحًا.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (لم تُكتب وحدة؛ ستُحفظ بوحدة $unit)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return 'قيمة تحليل: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: لم تُكتب قيمة';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: الرقم غير واضح (الفاصلة العشرية؟)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: الوحدة ليست $unit؛ لا أحوّل الوحدات';
  }

  @override
  String chatAskLab(String parts) {
    return 'يحتاج سجل التحليل إلى قيمة ووحدة واضحتين. لم يُحفظ شيء. $parts. مثال: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => 'صباحًا';

  @override
  String get chatTimingNoon => 'ظهرًا';

  @override
  String get chatTimingEvening => 'مساءً';

  @override
  String get chatMedKindSupplement => 'مكمّل';

  @override
  String get chatMedKindMedication => 'دواء';

  @override
  String get chatFreqWeekly => 'أسبوعيًا';

  @override
  String get chatFreqDaily => 'يوميًا';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return 'خطة $kind: $name · $dose · $freq$timing · البدء: اليوم';
  }

  @override
  String chatMedExists(String name) {
    return '$name موجود بالفعل في خطتك؛ لم يُضف مرة أخرى.';
  }

  @override
  String get chatHabitFreqDaily => 'كل يوم';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      many: '$n',
      few: '$n',
      two: '$n',
      one: '$n',
      zero: '$n',
    );
    return 'عدد الأيام أسبوعيًا: $_temp0';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return 'عادة جديدة: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return 'العادة $name موجودة بالفعل؛ لم تُضف مرة أخرى.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return 'تمت العادة: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name مُعلَّمة بالفعل اليوم؛ لم أكتب شيئًا.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return 'هدف جديد: $title · القيمة المستهدفة: $target · المجال: الحياة';
  }

  @override
  String chatGoalExists(String title) {
    return 'الهدف $title موجود بالفعل في الخطة؛ لم يُضف مرة أخرى.';
  }

  @override
  String get chatGoalNoPlan =>
      'لا توجد خطة ربع سنوية نشطة؛ أنشئ واحدة أولًا (مثل: create 2026 Q4 plan). لم أكتب شيئًا.';

  @override
  String get chatGoalPlanFull =>
      'الخطة النشطة تحتوي بالفعل على 4 أهداف؛ لم أضف هدفًا آخر.';

  @override
  String chatPlanRow(String title, String range) {
    return 'خطة ربع سنوية: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return 'يناير–مارس $year';
  }

  @override
  String chatQuarterRange2(int year) {
    return 'أبريل–يونيو $year';
  }

  @override
  String chatQuarterRange3(int year) {
    return 'يوليو–سبتمبر $year';
  }

  @override
  String chatQuarterRange4(int year) {
    return 'أكتوبر–ديسمبر $year';
  }

  @override
  String chatPlanExists(String title) {
    return 'توجد بالفعل خطة لـ $title (أو خطة متداخلة)؛ لم تُضف مرة أخرى.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return 'يوميات الامتنان (اليوم، السطر $line): $text';
  }

  @override
  String get chatGratitudeFull =>
      'يوميات الامتنان لهذا اليوم تحتوي بالفعل على 3 أسطر؛ لم أكتب فوقها.';

  @override
  String get chatGratitudeExists =>
      'هذا السطر موجود بالفعل في يوميات الامتنان لهذا اليوم؛ لم يُضف مرة أخرى.';

  @override
  String chatMixedLife(String parts) {
    return 'هناك أكثر من إدخال واحد في رسالة واحدة؛ لم أكتب أيًّا منها. أرسل هذه كلًّا على حدة: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: لم تُكتب الجرعة';
  }

  @override
  String get chatAskMedNoName => 'لم يُكتب اسم الدواء';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: لم يُكتب التكرار (يوميًا / أسبوعيًا)';
  }

  @override
  String get chatAskHabitNoName => 'لم يُكتب اسم العادة';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: كم يومًا في الأسبوع (1-7)؟';
  }

  @override
  String get chatAskHabitNotFound => 'لم أجد عادة بهذا الاسم';

  @override
  String get chatAskGoalNoName => 'لم يُكتب اسم الهدف';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: لم تُكتب القيمة المستهدفة كرقم واحد (مثل 12 كتابًا)';
  }

  @override
  String get chatAskPlanNoQuarter => 'أي ربع سنة؟ (مثل: create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      'لم يُكتب نص الامتنان (مثل: gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return 'هناك معلومات ناقصة. لم يُحفظ شيء. $parts. مثال: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: فكّر في الشهر الأخير. سأطرح 10 أسئلة؛ أجب عن كل سؤال برقم من 0 إلى 4 أو بالكلمات ($scale). اكتب \"cancel\" للتوقف. هذا ليس تشخيصًا ولا تفسيرًا طبيًا.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return 'السؤال $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      'لم أستطع فهم ذلك كإجابة؛ لم يُحفظ شيء. اكتب رقمًا من 0 إلى 4 أو أحد الخيارات. سأطرح السؤال نفسه مرة أخرى.';

  @override
  String get chatPssCancelled => 'تم إلغاء PSS-10. لم يُحفظ شيء.';

  @override
  String chatPssCardTitle(int total) {
    return 'اكتمل PSS-10. المجموع: $total/40. سأحفظه عند موافقتك:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return 'البند $n: $answer ($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return 'المجموع: $total/40 (تُحتسب البنود 4 و5 و7 و8 بتسجيل معكوس)';
  }

  @override
  String get chatEditKindMed => 'خطة دواء/مكمّل';

  @override
  String get chatEditKindHabit => 'عادة';

  @override
  String get chatEditKindGoal => 'هدف';

  @override
  String get chatEditKindGratitude => 'سطر امتنان';

  @override
  String get chatEditKindWater => 'سجل الماء';

  @override
  String get chatEditKindSleep => 'سجل النوم';

  @override
  String get chatEditKindExpense => 'سجل مصروف';

  @override
  String get chatEditKindIncome => 'سجل دخل';

  @override
  String get chatEditKindMood => 'سجل المزاج';

  @override
  String get chatEditKindLab => 'سجل تحليل';

  @override
  String get chatEditKindPlan => 'خطة ربع سنوية';

  @override
  String get chatEditAnyKind => 'سجل قابل للتعديل';

  @override
  String get chatEditBulk =>
      'لا أحذف بشكل جماعي. اذكر سجلًا واحدًا (مثل “delete the last medication”) أو امسح كل البيانات من الإعدادات. لم أحذف شيئًا.';

  @override
  String get chatEditLastUntracked =>
      'آخر سجل كتبته من نوع لا يمكن حذفه من المحادثة (ماء، نوم، مصروف، مزاج، تحاليل…)؛ ولم أحذف أي سجل آخر. احذفه من شاشته. لم أغيّر شيئًا.';

  @override
  String get chatEditMulti =>
      'ذكرتَ أكثر من نوع؛ أيّها؟ اذكر نوعًا واحدًا. لم أغيّر شيئًا.';

  @override
  String get chatEditNeedKind =>
      'ماذا أصحّح؟ اذكر النوع (مثل “make the goal 12”، “make the dose 10 mg”). لم أغيّر شيئًا.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'لا يمكنني حذف $kind من المحادثة: فهو يُكتب في عدة أماكن ولا يمكن التراجع عنه بأمان. احذفه من شاشته. لم أغيّر شيئًا.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'لا يمكنني تصحيح $kind من المحادثة: فهو يُكتب في عدة أماكن ولا يمكن التراجع عنه بأمان. صحّحه من شاشته. لم أغيّر شيئًا.';
  }

  @override
  String chatEditNone(String kind) {
    return 'لم أجد في هذه الجلسة شيئًا كتبتُه من المحادثة من هذا النوع: $kind. لم أغيّر شيئًا.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return 'هناك أكثر من سجل؛ أيّها أحذف؟ أجب برقم أو اسم (أو “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return 'هناك أكثر من سجل؛ أيّها أصحّح؟ أجب برقم أو اسم (أو “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      'لم أفهم الاختيار؛ لم أغيّر شيئًا. قله مرة أخرى إن شئت.';

  @override
  String get chatEditCancelled => 'حسنًا، تم الإلغاء؛ لم أغيّر شيئًا.';

  @override
  String get chatEditChanged =>
      'هذا السجل لم يعد موجودًا أو تغيّر منذ ذلك الحين؛ لم ألمسه.';

  @override
  String get chatEditHabitHasLogs =>
      'لهذه العادة أيام مُعلَّمة؛ الحذف سيمحوها نهائيًا. احذفها من شاشة العادات. لم ألمسها.';

  @override
  String get chatEditGoalProgress =>
      'لهذا الهدف تقدّم مسجَّل؛ الحذف سيمحوه. احذفه من شاشة الأهداف. لم ألمسه.';

  @override
  String get chatEditNeedDose =>
      'اكتب الجرعة الجديدة مع الوحدة (مثل “make the dose 10 mg”). لم أغيّر شيئًا.';

  @override
  String get chatEditNeedNumber =>
      'اكتب القيمة الجديدة كرقم واحد (مثل “make the goal 12”). لم أغيّر شيئًا.';

  @override
  String get chatEditDeleteTitle =>
      'هل تؤكد حذف هذا السجل؟ لا يمكن التراجع عن ذلك:';

  @override
  String get chatEditFixTitle => 'هل تؤكد هذا التغيير؟';

  @override
  String get chatConfirmDelete => 'حذف';

  @override
  String get chatConfirmFix => 'تغيير';

  @override
  String get chatCancelEdit => 'إلغاء';

  @override
  String get chatDeletedOk => 'تم الحذف.';

  @override
  String get chatFixedOk => 'تم التغيير.';

  @override
  String get chatEditNotDone =>
      'لم يتغير شيء: السجل لم يعد موجودًا أو تغيّر منذ ذلك الحين.';

  @override
  String chatDelRow(String item) {
    return 'سيُحذف: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      'بيانات صحية: تُحذف نهائيًا من خطة أدويتك. هذه ليست نصيحة طبية؛ استشر طبيبك قبل إيقاف أي دواء.';

  @override
  String get chatDelTracesRow =>
      'يُحذف معه كل ما اشتُقّ منه (إجماليات اليوم والسجلات المرتبطة). لا يمكن التراجع عن ذلك.';

  @override
  String get chatEditBlocked =>
      'لم أحذف شيئًا: توجد ملاحظتك أو عوامل خاصة بك على السجل نفسه. احذفه من شاشته.';

  @override
  String get chatEraseUnfinished =>
      'بدأ الحذف لكنه لم يكتمل. سيُستكمل الباقي عند فتح التطبيق في المرة القادمة.';

  @override
  String get chatEraseNotStarted =>
      'تعذّر بدء الحذف ولم يُحذف أي شيء. يمكنك المحاولة مرة أخرى.';

  @override
  String get chatEraseGone =>
      'لم يعد هذا السجل موجودًا أو تغيّر منذ ذلك الحين.';

  @override
  String chatFixRow(String item, String to) {
    return 'سيتغيّر: $item ← $to';
  }

  @override
  String get chatLifestyleCatWatch => 'فيلم / مسلسل';

  @override
  String get chatLifestyleCatRead => 'كتاب';

  @override
  String get chatLifestyleCatPlay => 'لعبة';

  @override
  String get chatLifestyleCatHobby => 'هواية';

  @override
  String get chatLifestyleStatusDone => 'منتهٍ';

  @override
  String get chatLifestyleStatusProgress => 'جارٍ';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'قائمة نمط الحياة: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '«$title» موجود بالفعل في قائمة نمط حياتك؛ لم أضفه مرة أخرى.';
  }

  @override
  String get chatAskLifestyleTitle =>
      'لم أفهم العنوان، لذلك لم أحفظ شيئًا. مثال: شاهدت Severance · بدأت قراءة Dune · هواية: الشطرنج';

  @override
  String get chatEditKindLifestyle => 'سجل نمط الحياة';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'لا أستطيع تعديل سجل نمط الحياة من المحادثة. احذفه وأضفه مجددًا بالبيانات الصحيحة. لم أغيّر شيئًا.';

  @override
  String get backupFileUnusable =>
      'تعذّر استخدام ملف النسخة الاحتياطية هذا. يُرجى التحقق من الملف والمحاولة مرة أخرى.';

  @override
  String get fullExportRowTitle => 'تنزيل كل بياناتي (بصيغة مقروءة)';

  @override
  String get fullExportIntro =>
      'احصل على ملف ZIP واحد يضم كل بياناتك في ملفات بسيطة ومقروءة. هو مخصص لقراءة بياناتك ونقلها إلى مكان آخر، ولا يمكن استعادته داخل التطبيق.';

  @override
  String get fullExportWarning =>
      'هذا الملف غير مشفّر ويحتوي على بياناتك الصحية والمالية. انتبه إلى المكان الذي تحفظه فيه والجهة التي ترسله إليها.';

  @override
  String get fullExportButton => 'إنشاء الملف ومشاركته';

  @override
  String get fullExportWorking => 'جارٍ تجهيز ملفك…';

  @override
  String get fullExportError =>
      'تعذّر إنشاء الملف. لم يتغيّر أي شيء. حاول مرة أخرى.';

  @override
  String get fullExportReadme =>
      'LifeOS - تصدير مقروء لكل بياناتك\n=============================\nهذا الملف المضغوط نسخة عادية وغير مشفّرة من بياناتك، أُعدّت لتتمكن من قراءتها ونقلها إلى مكان آخر. يحتوي على معلومات صحية ومالية، فاحفظه بعناية.\n- يسرد manifest.json كل ملف وعدد صفوفه وما استُبعد وسبب ذلك.\n- db/<table>.json: مصفوفة JSON واحدة لكل جدول في قاعدة البيانات.\n- boxes/<box>.json: مصفوفة JSON من أزواج المفتاح والقيمة لكل صندوق تخزين في التطبيق.\n- الأسرار والمفاتيح والذاكرة المؤقتة وسجلات النظام غير مشمولة (راجع manifest).\n- لا يمكن استعادة هذا الملف داخل التطبيق. لذلك استخدم ملف النقل المشفّر.\n';

  @override
  String get consentTitle => 'الأذونات';

  @override
  String get consentRequiredBadge => 'مطلوب لهذا الطلب';

  @override
  String get consentAiTitle => 'الإرسال إلى الذكاء الاصطناعي';

  @override
  String get consentAiBody =>
      'يُرسل النص الذي تكتبه عبر خادم LifeOS إلى مزوّد الذكاء الاصطناعي ليردّ عليك أو يحوّله إلى سجلات. قد يتضمن بيانات صحية أو معلومات حساسة أخرى كتبتها، ويُعالَج في الولايات المتحدة. بعد الإرسال لا يمكن سحبه.';

  @override
  String get consentAiGrant => 'السماح بالإرسال إلى الذكاء الاصطناعي';

  @override
  String get consentAiWithdraw => 'سحب إذن الذكاء الاصطناعي';

  @override
  String get consentAiReconsent => 'تأكيد إذن الذكاء الاصطناعي مجددًا';

  @override
  String get consentHealthTitle => 'البيانات الصحية';

  @override
  String get consentHealthBody =>
      'تسمح بمعالجة بيانات منصتك الصحية داخل التطبيق.';

  @override
  String get consentHealthGrant => 'السماح بالبيانات الصحية';

  @override
  String get consentHealthWithdraw => 'سحب الإذن الصحي';

  @override
  String get consentHealthReconsent => 'تأكيد الإذن الصحي مجددًا';

  @override
  String get consentCrashTitle => 'تقارير الأعطال';

  @override
  String get consentCrashBody =>
      'عند تعطّل التطبيق يُرسل تقرير تقني لا يحتوي على محتوى شخصي.';

  @override
  String get consentCrashGrant => 'السماح بتقارير الأعطال';

  @override
  String get consentCrashWithdraw => 'سحب إذن تقارير الأعطال';

  @override
  String get consentCrashReconsent => 'تأكيد إذن تقارير الأعطال مجددًا';

  @override
  String get consentExternalTitle => 'وصول خارجي للذكاء الاصطناعي';

  @override
  String get consentExternalBody =>
      'تسمح لأداة ذكاء اصطناعي خارجية بالوصول إلى الملخصات التي تختارها.';

  @override
  String get consentExternalGrant => 'السماح بالوصول الخارجي';

  @override
  String get consentExternalWithdraw => 'سحب إذن الوصول الخارجي';

  @override
  String get consentExternalReconsent => 'تأكيد إذن الوصول الخارجي مجددًا';

  @override
  String get consentUsageTitle => 'عدّ الشهر الأول';

  @override
  String get consentUsageBody =>
      'يساعدنا على معرفة ما إذا كان LifeOS مفيدًا في الشهر الأول. تصل إلى خادمنا أربع علامات فقط: أول إدخال تحفظه، وهل تفتح التطبيق مجددًا في اليوم التالي، وفي الأيام 7 إلى 13، وفي الأيام 30 إلى 36، كل منها مع الأسبوع الذي بدأت فيه واليوم الذي وصلت فيه إلينا. ترتبط بحسابك وتُحفظ 90 يومًا على الأكثر. لا تُحتسب إلا إذا سمحت بذلك حتى نهاية يوم إدخالك الأول. لا محتوى ولا مبالغ ولا بيانات صحية. إذا أوقفته، يُحذف ما أُرسل في المرة التالية التي يصل فيها التطبيق إلى خادمنا وأنت مسجّل الدخول، ولا يُحتسب هذا الحساب مجددًا. ويعمل التطبيق بالطريقة نفسها في الحالتين.';

  @override
  String get consentUsageGrant => 'السماح بالعدّ';

  @override
  String get consentUsageWithdraw => 'إيقاف العدّ';

  @override
  String get consentUsageReconsent => 'تأكيد العدّ مرة أخرى';

  @override
  String get consentNotNow => 'ليس الآن';

  @override
  String get consentStatusNotAsked => 'متوقف';

  @override
  String get consentStatusGranted => 'مفعّل';

  @override
  String get consentStatusWithdrawn => 'مسحوب';

  @override
  String get consentStatusNeedsReconsent => 'تغيّر النص، أكّد من جديد';

  @override
  String get consentStatusOtherAccount => 'متوقف لهذا الحساب';

  @override
  String get consentScopeFinance => 'نصوص المال';

  @override
  String get consentScopeRelationships => 'ملاحظات العلاقات';

  @override
  String get consentAiTasksTitle => 'ميزات الذكاء الاصطناعي';

  @override
  String get consentTaskAsk => 'المحادثة';

  @override
  String get consentTaskJournalExtract => 'سجلات من اليوميات';

  @override
  String get consentTaskMetricsExtract => 'سجلات من القياسات';

  @override
  String get consentTaskOpen => 'مفعّل';

  @override
  String get consentTaskClosed => 'متوقف';

  @override
  String get consentExtractionNeedsBoth =>
      'تحتاج هذه الميزة إلى الإذن الصحي وإذن المال معًا؛ وإن نقص أحدهما تبقى متوقفة.';

  @override
  String get consentGrantFinance => 'السماح بنصوص المال';

  @override
  String get consentGrantRelationships => 'السماح بملاحظات العلاقات';

  @override
  String get consentOutcomeSignedOut => 'سجّل الدخول أولًا لاستخدام هذا الإذن.';

  @override
  String get consentOutcomeStorageFailed =>
      'تعذّر حفظ القرار؛ لم يُفعَّل الإذن.';

  @override
  String get consentOutcomeServerPending =>
      'تم الحفظ لكنه لم يصل إلى الخادم؛ ستُعاد المحاولة عند إعادة فتح التطبيق أو تسجيل الدخول من جديد أو فتح هذه الشاشة.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      'أُوقف الإذن لكن تعذّر حفظ السجل؛ تحقّق مجددًا عند إعادة فتح التطبيق.';

  @override
  String get privacyConsentCardTitle => 'الأذونات';

  @override
  String get privacyConsentCardBody =>
      'اطّلع على ما يمكن لـ LifeOS فعله مع الذكاء الاصطناعي والبيانات الصحية وتقارير الأعطال والوصول الخارجي وغيّره. كل إذن مستقل ويبقى متوقفًا حتى تفعّله.';

  @override
  String get privacyConsentCardButton => 'إدارة الأذونات';

  @override
  String get appFailureNetworkWhat =>
      'أنت غير متصل، لذلك تعذّر الوصول إلى الإنترنت.';

  @override
  String get appFailureNetworkSafe => 'بياناتك آمنة على هذا الجهاز.';

  @override
  String get appFailureNetworkAction => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get appFailureSessionWhat => 'انتهت جلستك.';

  @override
  String get appFailureSessionSafe => 'لم يضع أي شيء حفظته هنا.';

  @override
  String get appFailureSessionAction => 'سجّل الدخول مرة أخرى للمتابعة.';

  @override
  String get appFailureRateLimitedWhat => 'طلبات كثيرة جدًا في وقت قصير.';

  @override
  String get appFailureRateLimitedSafe => 'بياناتك آمنة على هذا الجهاز.';

  @override
  String get appFailureRateLimitedAction => 'انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get appFailureConflictWhat => 'تغيّر هذا في مكان آخر في الوقت نفسه.';

  @override
  String get appFailureConflictSafe =>
      'تعارضت النسختان؛ والنسخة الموجودة على هذا الجهاز ما زالت موجودة.';

  @override
  String get appFailureConflictAction =>
      'أعد التحميل لرؤية أحدث نسخة، ثم أعد تعديلك إن لزم.';

  @override
  String get appFailureOutcomeUnknownWhat =>
      'لم نتمكن من تأكيد اكتمال العملية.';

  @override
  String get appFailureOutcomeUnknownSafe => 'سجلّك ما زال على هذا الجهاز.';

  @override
  String get appFailureOutcomeUnknownAction =>
      'راجع قائمتك قبل التكرار؛ فقد يكون السجل محفوظًا بالفعل.';

  @override
  String get appFailureStorageWhat =>
      'تعذّر على هذا الجهاز قراءة التخزين المحمي أو الكتابة فيه.';

  @override
  String get appFailureStorageSafe => 'لم نحذف أي شيء.';

  @override
  String get appFailureStorageAction =>
      'حرّر مساحة أو أعد تشغيل التطبيق ثم حاول مرة أخرى.';

  @override
  String get appFailureValidationWhat => 'بعض البيانات غير صالحة.';

  @override
  String get appFailureValidationSafe => 'لم يُحفظ شيء بعد ولم يضع شيء.';

  @override
  String get appFailureValidationAction => 'صحّح البيانات وحاول مرة أخرى.';

  @override
  String get appFailureUnknownWhat => 'حدث خطأ غير متوقع.';

  @override
  String get appFailureUnknownSafe =>
      'لم يُحذف شيء؛ وقد لا يكون آخر تغيير قد حُفظ.';

  @override
  String get appFailureUnknownAction =>
      'أعد تشغيل التطبيق. إذا استمر ذلك، تواصل مع الدعم.';

  @override
  String get consentCardTitle => 'الإذن مطلوب';

  @override
  String consentCardBody(String classes) {
    return 'يتضمن هذا الطلب بيانات من هذه المجالات: $classes. يلزم السماح بها قبل الإرسال.';
  }

  @override
  String get consentCardOpen => 'فتح الأذونات';

  @override
  String get consentCardClassNormal => 'عامة';

  @override
  String get consentCardClassHealth => 'الصحة';

  @override
  String get consentCardClassFinance => 'المالية';

  @override
  String get consentCardClassRelationships => 'العلاقات';

  @override
  String get settingsGroupAccount => 'الحساب';

  @override
  String get settingsGroupMyData => 'بياناتي';

  @override
  String get settingsGroupPrivacyConsent => 'الخصوصية والموافقة';

  @override
  String get settingsGroupAppearanceLanguage => 'المظهر واللغة';

  @override
  String get settingsGroupSubscription => 'الاشتراك';

  @override
  String get nehirTabToday => 'اليوم';

  @override
  String get nehirTabDiscover => 'استكشف';

  @override
  String get nehirTabInsights => 'رؤى';

  @override
  String get nehirTabMe => 'أنا';

  @override
  String get nehirZoomLabel => 'العرض';

  @override
  String get nehirZoomDay => 'يوم';

  @override
  String get nehirZoomWeek => 'أسبوع';

  @override
  String get nehirZoomMonth => 'شهر';

  @override
  String get nehirTodayButton => 'اليوم';

  @override
  String get nehirGoToDate => 'الانتقال إلى تاريخ';

  @override
  String get nehirPastInfo =>
      'يوم مضى: للعرض فقط. إكمال/تخطي متاح لليوم الحالي فقط.';

  @override
  String get nehirFutureInfo =>
      'يوم قادم: للعرض فقط. إكمال/تخطي متاح لليوم الحالي فقط.';

  @override
  String get nehirStatusPlanned => 'مخطَّط';

  @override
  String get nehirStatusDetected => 'تم الرصد · بانتظار التأكيد';

  @override
  String get nehirStatusConfirmed => 'مؤكَّد';

  @override
  String get nehirStatusDone => 'تم';

  @override
  String get nehirStatusDevice => 'من الجهاز';

  @override
  String get nehirStatusSkipped => 'تم التخطي';

  @override
  String get nehirStatusPrefix => 'الحالة';

  @override
  String get nehirComplete => 'إكمال';

  @override
  String get nehirSkip => 'تخطي';

  @override
  String get nehirGroupUntimed => 'في أي وقت';

  @override
  String get nehirEmptyDay => 'لا يوجد شيء مسجَّل لهذا اليوم';

  @override
  String get nehirEmptyDayHint => 'سيظهر هنا عندما تضيف روتينًا أو تؤكد سجلًا.';

  @override
  String get nehirEmptyWeek => 'لا يوجد شيء مسجَّل هذا الأسبوع';

  @override
  String get nehirLoadError => 'تعذّرت قراءة السجلات';

  @override
  String get nehirSourceManual => 'أدخلته بنفسك';

  @override
  String get nehirSourceImport => 'مستورد';

  @override
  String get nehirSourceHealth => 'بيانات صحية';

  @override
  String get nehirSourceCalendar => 'التقويم';

  @override
  String get nehirSourcePhoto => 'صورة';

  @override
  String get nehirSourceAi => 'مستخرج من نص';

  @override
  String get nehirSourcePrefix => 'المصدر';

  @override
  String get nehirRoutineSource => 'روتين';

  @override
  String get nehirAreasTitle => 'المجالات';

  @override
  String get nehirAreaFinance => 'المال';

  @override
  String get nehirAreaHealth => 'الصحة';

  @override
  String get nehirAreaEducation => 'التعليم والعمل';

  @override
  String get nehirAreaLife => 'الحياة';

  @override
  String get nehirAreaAssets => 'الأصول';

  @override
  String get nehirKindExpense => 'مصروف';

  @override
  String get nehirKindIncome => 'دخل';

  @override
  String get nehirKindWater => 'ماء';

  @override
  String get nehirKindSleep => 'نوم';

  @override
  String get nehirKindCaffeine => 'كافيين';

  @override
  String get nehirKindWorkout => 'تمرين';

  @override
  String get nehirKindSteps => 'خطوات';

  @override
  String get nehirKindMood => 'مزاج';

  @override
  String get nehirKindBill => 'فاتورة';

  @override
  String get nehirKindAppointment => 'موعد';

  @override
  String get nehirKindWarranty => 'ضمان';

  @override
  String get nehirKindReceipt => 'إيصال';

  @override
  String get nehirKindUnknown => 'غير مفهوم';

  @override
  String get nehirInputHint => 'احكِ أو اسأل…';

  @override
  String get nehirSend => 'إرسال';

  @override
  String get nehirNotUnderstood =>
      'لم أفهم ذلك. اكتب سجلًا (مثال: \"450 TL at the market today\") أو سؤالًا (مثال: \"my bills in the next 14 days?\").';

  @override
  String get nehirOutOfScope =>
      'لا أستطيع الإجابة عن ذلك من سجلاتك المحلية. يمكنك السؤال فقط عن الفواتير والمواعيد والضمانات المؤكَّدة.';

  @override
  String get nehirClose => 'إغلاق';

  @override
  String get nehirAnswerSources => 'السجلات المصدر';

  @override
  String get nehirAskedLabel => 'سؤالك';

  @override
  String get nehirNoWriteNote => 'لم يُحفظ السؤال.';

  @override
  String nehirPendingTitle(int n) {
    return '$n بانتظار التأكيد';
  }

  @override
  String get nehirPendingNote =>
      'المسودات ليست سجلات: ما لم تؤكدها لا تدخل في أي ملخص. وتبقى عند إغلاق التطبيق.';

  @override
  String get nehirUnderstood => 'ما فهمته';

  @override
  String get nehirFieldKind => 'النوع';

  @override
  String get nehirFieldAmount => 'المبلغ';

  @override
  String get nehirFieldDate => 'التاريخ';

  @override
  String get nehirDateMissing => 'التاريخ؟ (لم يُختر)';

  @override
  String get nehirDateAskHint => 'هذا النوع يحتاج إلى تاريخ؛ اختره عبر تصحيح.';

  @override
  String get nehirDateIsSelectedDay => 'اليوم المحدد';

  @override
  String get nehirTimeNote => 'لا يُحفظ الوقت بشكل منفصل؛ يبقى في النص الأصلي.';

  @override
  String get nehirConfirm => 'تأكيد';

  @override
  String get nehirFix => 'تصحيح';

  @override
  String get nehirDiscard => 'تجاهل';

  @override
  String get nehirCheckedLabel => 'راجعته وهو صحيح';

  @override
  String get nehirLowConfidence => 'ثقة منخفضة: راجع المبلغ والتاريخ.';

  @override
  String get nehirDetectedNotDone => 'تم رصده فقط؛ ليس سجلًا حتى تؤكده.';

  @override
  String get nehirTwinTitle => 'يوجد سجل مشابه بالفعل.';

  @override
  String get nehirTwinAdd => 'أضف على أي حال';

  @override
  String get nehirSavedDuplicate =>
      'هذا السجل موجود مسبقًا؛ لم تتم كتابته مرة أخرى.';

  @override
  String get nehirRejectedWrite =>
      'تعذّر الحفظ (قيمة غير صالحة). لم يُحفظ شيء.';

  @override
  String get nehirCurrencyMismatch =>
      'العملة لا تطابق ملفك الشخصي؛ لم يُحفظ شيء.';

  @override
  String nehirCurrencyUnclear(String button) {
    return 'لم يتم التعرف على العملة (المدعومة: TRY وUSD وEUR)؛ لن يُحفظ. استخدم $button لتغيير النص.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'نصك يذكر $textCode وملفك الشخصي $profileCode؛ لن يُحفظ ما لم تتغير الوحدة. استخدم $button لتغيير المبلغ أو النص.';
  }

  @override
  String get nehirWriteError => 'حدث خطأ؛ تم التراجع عن السجل.';

  @override
  String get nehirSavedOk => 'تم الحفظ.';

  @override
  String get nehirFutureMeasureNote =>
      'لا سجلات في يوم قادم، بل خطط فقط: لا يُحفظ مصروف أو قياس فعلي في يوم قادم. اختر اليوم أو يومًا مضى.';

  @override
  String nehirWillBeSavedOn(String target) {
    return 'سيُحفظ في $target.';
  }

  @override
  String get nehirFixTitle => 'تصحيح السجل';

  @override
  String get nehirAmountField => 'المبلغ / القيمة';

  @override
  String get nehirPickDate => 'اختر التاريخ';

  @override
  String get nehirSave => 'حفظ';

  @override
  String get nehirInvalidAmount => 'أدخل رقمًا صالحًا.';

  @override
  String get nehirDetailTitle => 'تفاصيل السجل';

  @override
  String get nehirDetailRaw => 'النص الأصلي';

  @override
  String get nehirDetailConfirmedAt => 'وقت التأكيد';

  @override
  String get nehirDetailConfidence => 'الثقة';

  @override
  String get nehirDetailEdits => 'سجل التصحيحات';

  @override
  String get nehirDetailNoEdits => 'لا تصحيحات';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'حاول مرة أخرى بعد نحو $seconds ثانية.',
      many: 'حاول مرة أخرى بعد نحو $seconds ثانية.',
      few: 'حاول مرة أخرى بعد نحو $seconds ثوانٍ.',
      two: 'حاول مرة أخرى بعد نحو ثانيتين.',
      one: 'حاول مرة أخرى بعد نحو ثانية واحدة.',
      zero: 'حاول مرة أخرى بعد نحو $seconds ثانية.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'حاول مرة أخرى بعد نحو $minutes دقيقة.',
      many: 'حاول مرة أخرى بعد نحو $minutes دقيقة.',
      few: 'حاول مرة أخرى بعد نحو $minutes دقائق.',
      two: 'حاول مرة أخرى بعد نحو دقيقتين.',
      one: 'حاول مرة أخرى بعد نحو دقيقة واحدة.',
      zero: 'حاول مرة أخرى بعد نحو $minutes دقيقة.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water، $amount مل';
  }

  @override
  String get smartQuestionTitle => 'سؤال لك';

  @override
  String smartQuestionShift(String metric) {
    return 'تبدو قيمة «$metric» اليوم مختلفة عن المعتاد. يمكنك إضافة ملاحظة في المحادثة.';
  }

  @override
  String smartQuestionGap(String metric) {
    return 'لم يُسجَّل «$metric» اليوم بعد، رغم تسجيله في معظم الأيام. يمكن إضافته في المحادثة.';
  }

  @override
  String get smartQuestionAnswer => 'افتح المحادثة';

  @override
  String get smartQuestionDismiss => 'ليس الآن';

  @override
  String smartQuestionDraft(String metric) {
    return '$metric اليوم';
  }

  @override
  String get guestMemoryTitle => 'هل تريد نقل ذاكرة منطقة الضيف إلى حسابك؟';

  @override
  String get guestMemoryWhat =>
      'أثناء استخدامك هذا الهاتف دون تسجيل الدخول، أنشأ LifeOS ذاكرة في منطقة الضيف: ملاحظات من سجلاتك، والروابط بينها، ومعلومات ورؤى عنك.';

  @override
  String guestMemoryCount(int count) {
    return 'عدد العناصر التي يمكن نقلها: $count';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'عدد العناصر التي تبقى في منطقة الضيف لأن لدى حسابك سجلًا خاصًا به للشيء نفسه أو لأن ذاكرته ممتلئة: $count.';
  }

  @override
  String get guestMemoryToThisAccount => 'الوجهة: هذا الحساب';

  @override
  String guestMemoryToAccount(String account) {
    return 'الوجهة: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      'إذا نقلتها، فستصبح تابعة لهذا الحساب وحده وتخرج من منطقة الضيف. لا يمكن التراجع عن ذلك.';

  @override
  String guestMemoryNoMeans(String screen) {
    return 'إذا أبقيتها منفصلة، فلن يتغير شيء. يمكنك نقلها لاحقًا من الإعدادات ضمن «$screen».';
  }

  @override
  String get guestMemoryMoneyStays =>
      'تبقى سجلات المال في منطقة الضيف في كلتا الحالتين. أما المعلومات عن المال الموجودة في الذاكرة فتنتقل معها.';

  @override
  String get guestMemoryRecordsHere =>
      'إذا كان في منطقة الضيف ملف شخصي أو يوميات أو سجلات صحة، فهي تابعة لهذا الحساب بالفعل.';

  @override
  String get guestMemoryRecordsStay =>
      'يبقى الملف الشخصي واليوميات وسجلات الصحة الخاصة بمنطقة الضيف في منطقة الضيف.';

  @override
  String get guestMemoryKeep => 'إبقاؤها منفصلة';

  @override
  String get guestMemoryMove => 'نقلها إلى حسابي';

  @override
  String get guestMemoryMoved => 'أصبحت ذاكرة منطقة الضيف في حسابك الآن.';

  @override
  String get guestMemoryUnfinished =>
      'لم يكتمل النقل بعد. سيُكمله LifeOS تلقائيًا.';

  @override
  String get guestMemoryNotMoved =>
      'لم يُنقل أي شيء. يمكنك المحاولة مجددًا من الإعدادات.';

  @override
  String get guestMemoryCardTitle => 'الذاكرة في منطقة الضيف';

  @override
  String pw2TermsPricePeriod(String price) {
    return '$price شهريًا';
  }

  @override
  String get pw2TermsRenewal => 'يتجدّد تلقائيًا كل شهر إلى أن تلغيه.';

  @override
  String get pw2TermsTrialEnd =>
      'إذا عرض عليك المتجر تجربة مجانية، فإنها تتحول عند انتهائها إلى اشتراك شهري مدفوع ما لم تلغِ في الوقت المناسب: قبل النهاية بـ 24 ساعة على الأقل في App Store، وقبل النهاية في Google Play.';

  @override
  String get pw2TermsCancel =>
      'يمكنك الإلغاء في أي وقت من قسم الاشتراكات في App Store أو Google Play. إزالة التطبيق لا تلغي الاشتراك.';

  @override
  String get pw2TermsImmediateStart =>
      'بالشراء تطلب أن يبدأ Premium فورًا. في الحالات التي ينص عليها القانون، قد لا تتمكن بعد ذلك من ممارسة حق العدول. حقوقك الإلزامية محفوظة.';

  @override
  String aiDailyLimitNote(int count) {
    return 'الحد الأقصى لطلبات الذكاء الاصطناعي يوميًا: $count.';
  }

  @override
  String get rk1Title => 'رمز الاسترداد الخاص بك';

  @override
  String get rk1Why =>
      'بهذا الرمز يمكنك فتح بياناتك المتزامنة على هاتف جديد، حتى إن لم يعد هاتفك القديم معك.';

  @override
  String get rk1Keep =>
      'اكتب الرمز على ورقة واحتفظ بها في مكان غير هاتفك. ويصلح أيضًا مدير كلمات مرور يمكنك فتحه من دون هذا الهاتف.';

  @override
  String get rk1Avoid =>
      'لا تلتقط صورة للشاشة، ولا تحفظ الرمز في ملاحظة على هذا الهاتف، ولا ترسله إلى أي شخص. لن يطلبه منك أي شخص من فريقنا أبدًا.';

  @override
  String get rk1Lost =>
      'إذا فقدت الرمز وكانت بياناتك لا تزال تُفتح على أحد هواتفك، فأنشئ رمزًا جديدًا هناك. وإذا لم يكن لديك هاتف كهذا أيضًا، فلن يستطيع أحد فتح بياناتك المتزامنة، ولا حتى نحن.';

  @override
  String get rk1Seen =>
      'ربما رأى أحدٌ رمزك القديم. هذا الرمز الجديد يحلّ محلّه: ما تزامنه من الآن فصاعدًا يبقى مغلقًا أمام الرمز القديم. ولمدة أسبوع على الأقل، يظل الرمز القديم مع تسجيل الدخول إلى حسابك يفتح ما تمت مزامنته قبل اليوم، لذا حافظ على أمان تسجيل دخولك. يُسجَّل الخروج من هواتفك الأخرى وتتوقف عن المزامنة حتى توافق عليها مرة أخرى. البيانات التي نسخها أحدٌ بالفعل لا يمكن استرجاعها منه.';

  @override
  String get rk1Confirm =>
      'أدخل الرمز مرة أخرى لنتحقق من أنك دوّنته بشكل صحيح.';

  @override
  String get rk1Invalid => 'لا يبدو هذا رمز استرداد. تحقق منه وحاول مرة أخرى.';

  @override
  String get rk1Newer =>
      'أُنشئ هذا الرمز بإصدار أحدث من LifeOS. حدّث التطبيق على هذا الهاتف وحاول مرة أخرى.';

  @override
  String get syncNeedsPairing =>
      'يحتوي حسابك بالفعل على بيانات مشفّرة. لفتحها على هذا الهاتف، وافق على هذا الهاتف من هاتف يُجري المزامنة بالفعل، أو أدخل رمز الاسترداد. لم يُغيَّر أو يُرسل أي شيء.';

  @override
  String get syncRootConflict =>
      'يحمل هذا الهاتف مفتاحًا مختلفًا عن مفتاح حسابك. توقفت المزامنة حتى لا يُستبدل أي شيء. تبقى بياناتك على هذا الهاتف كما هي.';

  @override
  String get pairingCompareTitle => 'هل تريد إضافة هاتف جديد؟';

  @override
  String pairingCompareBody(Object code, Object device) {
    return 'يطلب “$device” فتح بياناتك المتزامنة. وافق فقط إذا كان ذلك الهاتف يعرض الرمز نفسه: $code';
  }

  @override
  String get pairingRefusedUsed =>
      'تم استخدام هذا الطلب من قبل. ابدأ من جديد على الهاتف الجديد.';

  @override
  String get pairingRefusedExpired =>
      'انتهت صلاحية هذا الطلب. ابدأ من جديد على الهاتف الجديد.';

  @override
  String get pairingRefusedChanged =>
      'تغيّر شيء ما في هذا الطلب، لذلك لم تتم مشاركة أي شيء. ابدأ من جديد على الهاتف الجديد.';

  @override
  String get pairingRefusedForeign => 'هذا الطلب يخص حسابًا آخر.';

  @override
  String get pairingRefusedRepeated =>
      'هذا الهاتف لديه بالفعل وصول إلى بياناتك المتزامنة.';

  @override
  String get pairingRefusedNotConfirmed =>
      'لم تتم مشاركة أي شيء لأنه لم يتم تأكيد الرمزين.';

  @override
  String get aiSourceFieldAmount => 'المبلغ';

  @override
  String get aiSourceFieldCurrency => 'العملة';

  @override
  String get aiSourceFieldUnit => 'الوحدة';

  @override
  String get aiSourceFieldType => 'النوع';

  @override
  String get aiSourceFieldPerson => 'الشخص';

  @override
  String get aiSourceFieldDay => 'التاريخ';

  @override
  String get aiSourceFieldTime => 'الوقت';

  @override
  String aiSourceNotInText(String field) {
    return '$field: غير موجود في كلامك';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return 'تأكيد $field: $value';
  }

  @override
  String get aiSourceRefused => 'لن يُحفظ: هذا الجزء يعطي المساعد أوامر';

  @override
  String get routePlanNotSaved =>
      'يبدو هذا خطة، لذلك لم يُحفظ شيء. اكتبه مرة أخرى بعد أن يحدث.';

  @override
  String get routeNegationNotSaved => 'ذكرت أن ذلك لم يحدث، لذلك لم يُحفظ شيء.';

  @override
  String get routeChangeAsk =>
      'لتغيير إدخال سابق، افتحه وصحّحه أو احذفه هناك. لم يُحفظ شيء جديد.';

  @override
  String get routeQuestionOffline =>
      'لا يمكنني الإجابة عن الأسئلة والذكاء الاصطناعي متوقف. لم يُحفظ شيء من السؤال.';

  @override
  String get storyWorkoutCardio => 'تمارين القلب';

  @override
  String get storyWorkoutStretch => 'تمارين الإطالة';

  @override
  String get storyWorkoutStrength => 'تمارين القوة';

  @override
  String get storyWorkoutOther => 'تمرين آخر';

  @override
  String get storyMealBreakfast => 'الفطور';

  @override
  String get storyMealLunch => 'الغداء';

  @override
  String get storyMealDinner => 'العشاء';

  @override
  String get storyMealSnack => 'وجبة خفيفة';

  @override
  String get storyBodyWeight => 'الوزن';

  @override
  String get storyBodyFat => 'نسبة الدهون';

  @override
  String get storyBodyWaist => 'الخصر';

  @override
  String get storyBodyHips => 'الوركان';

  @override
  String get storyBodyChest => 'الصدر';

  @override
  String get storyBodyNeck => 'الرقبة';

  @override
  String get storyVitalsPulse => 'النبض';

  @override
  String get storyVitalsRestingPulse => 'النبض أثناء الراحة';

  @override
  String get storyVitalsPressure => 'ضغط الدم';

  @override
  String get srcStateNotConnected => 'غير متصل';

  @override
  String get srcStateReading => 'جارٍ القراءة…';

  @override
  String get srcStateOk => 'تمت القراءة';

  @override
  String get srcStatePartial => 'قراءة جزئية: بعض الأنواع غير مسموح بها';

  @override
  String get srcStateRefused => 'تم رفض الوصول';

  @override
  String get srcStateRevoked => 'تم سحب الوصول';

  @override
  String get srcStateCancelled => 'أُلغي';

  @override
  String get srcStateError => 'تعذّرت القراءة';

  @override
  String get srcStatePaused => 'متوقف مؤقتًا';

  @override
  String get srcNeverRead => 'لم تتم القراءة بعد';

  @override
  String srcLastRead(String time) {
    return 'آخر قراءة: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return 'جديد $newCount · محفوظ من قبل $known · للمراجعة $conflicts · لم يُقرأ $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'تراجعتَ عنها: $count';
  }

  @override
  String get srcReadNow => 'اقرأ الآن';

  @override
  String get srcPause => 'إيقاف مؤقت';

  @override
  String get srcForget => 'انسَ';

  @override
  String get storyTrackerExists =>
      'لديك بالفعل قياس بهذا الاسم. لن تتم إضافة شيء جديد.';

  @override
  String get storyTrackerUnitDiffers =>
      'قياسك بهذا الاسم يستخدم وحدة أخرى. تحقّق من الوحدة.';

  @override
  String get storyTrackerUnchecked =>
      'تعذّرت قراءة قياساتك الآن، لذا لا يمكن إضافة هذا القياس بعد.';

  @override
  String get storyTrackerLimit =>
      'وصلت إلى عدد القياسات النشطة. أرشِف واحدًا لإضافة آخر.';

  @override
  String storyBubbleExample(String text) {
    return 'مثال، لا يُحفظ أي شيء: $text';
  }

  @override
  String get storyBubbleClose => 'إغلاق الاقتراح';

  @override
  String get storyOriginTitle => 'من كلماتك';

  @override
  String get storyOriginSaid => 'بكلماتك';

  @override
  String get storyOriginFromSource => 'من مصدر متصل';

  @override
  String get storyOriginInferred => 'أكمل التطبيق بعض القيم';

  @override
  String get storyOriginComputed => 'أنشأه التطبيق من سجلات أخرى';

  @override
  String get storyOriginUnconfirmed => 'حُفظ دون سؤال';

  @override
  String get storyRoutineStateDone => 'تم';

  @override
  String get storyRoutineStateSkipped => 'تم التخطي';

  @override
  String get storyRoutineFreqDaily => 'كل يوم';

  @override
  String get storyRoutineFreqWeekdays => 'أيام العمل';

  @override
  String get storyRoutineFreqDays => 'أيام محددة';

  @override
  String get storyRoutineMinutesRange =>
      'يجب أن تكون الدقائق عددًا صحيحًا من 1 إلى 1440.';

  @override
  String get storyRoutineTimeNotATime => 'هذا ليس وقتًا من اليوم.';

  @override
  String get storyRoutineDaysAsked => 'أي أيام؟';

  @override
  String get storyRoutineWhich =>
      'أي روتين؟ لم يطابق أي من روتيناتك هذه الكلمات.';

  @override
  String get stripSave => 'حفظ';

  @override
  String get stripDrop => 'تجاهل';

  @override
  String get stripFix => 'تصحيح';

  @override
  String get stripUndo => 'تراجع';

  @override
  String get stripSaveAgain => 'حفظ مرة أخرى';

  @override
  String get stripSaved => 'تم الحفظ';

  @override
  String get stripSavedWithoutAsking => 'تم الحفظ دون سؤال';

  @override
  String get stripDropped => 'تم التجاهل، لم يُحفظ شيء';

  @override
  String get stripUndone => 'تم التراجع';

  @override
  String get stripRefused =>
      'لم يُحفظ: هذه القيم جاءت من تعليمات، لا مما قلته.';

  @override
  String get stripFailed => 'لم يُحفظ بعد. حاول مرة أخرى؛ لا يمكن حفظه مرتين.';

  @override
  String get stripAsked => 'غير مذكور';

  @override
  String stripCheckField(String field) {
    return 'تحقق من $field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return 'قراءة أخرى ($n من $m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return 'محفوظ مسبقًا: $summary';
  }

  @override
  String get stripKeepExisting => 'الإبقاء على المحفوظ';

  @override
  String get stripKeepBoth => 'الإبقاء على الاثنين';

  @override
  String get stripReplace => 'استبدال';

  @override
  String get stripCurrencyUnclear => 'العملة غير واضحة، لذلك لم يُحفظ.';

  @override
  String stripFromSource(String source) {
    return 'من $source';
  }

  @override
  String get stripNoteDuplicate => 'حُفظ مرة من قبل؛ لم يُحفظ شيء جديد.';

  @override
  String get stripNoteForeignOwner => 'حساب آخر مفتوح الآن؛ لم يتغير شيء.';

  @override
  String get stripNoteNoGate =>
      'الحفظ من هنا غير جاهز بعد على هذا الهاتف؛ لم يُحفظ شيء.';

  @override
  String get stripNoteInterfered =>
      'تغيّر هذا السجل بعد حفظه؛ لم يتم التراجع عن شيء.';

  @override
  String get stripNoteExpired => 'فات أوان التراجع هنا.';

  @override
  String get stripNoteRejected => 'قيمة غير صالحة؛ لم يُحفظ شيء.';

  @override
  String get stripNoteNotUnderstood => 'لم يُفهم؛ لم يُحفظ منه شيء.';

  @override
  String get stripKindExpense => 'مصروف';

  @override
  String get stripKindMeasure => 'قياس';

  @override
  String get stripKindPerson => 'شخص';

  @override
  String get stripFieldPersonName => 'الاسم';

  @override
  String get stripFieldPersonCard => 'أي شخص؟';

  @override
  String get stripPersonNew => 'شخص جديد';

  @override
  String get stripFieldAmount => 'المبلغ';

  @override
  String get stripFieldDay => 'التاريخ';

  @override
  String get stripFieldTime => 'الوقت';

  @override
  String get stripFieldValue => 'القيمة';

  @override
  String get stripFieldNote => 'ملاحظة';

  @override
  String get stripCurrency => 'العملة';

  @override
  String get stripInvalid => 'هذه ليست قيمة صالحة.';

  @override
  String get stripFixCancel => 'إلغاء';

  @override
  String get stripFixDone => 'تم';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تم التراجع: أزيل $n سجل.',
      many: 'تم التراجع: أزيل $n سجلًا.',
      few: 'تم التراجع: أزيلت $n سجلات.',
      two: 'تم التراجع: أزيل سجلان.',
      one: 'تم التراجع: أزيل سجل واحد.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'إرسال مرة أخرى';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'ربما حُفظت هذه الملاحظة بالفعل (أُغلق التطبيق أثناء حفظها): \"$text\". تحقّق منها، ثم أرسلها مرة أخرى أو احذفها.';
  }

  @override
  String get stripKeepSeparately => 'الاحتفاظ بشكل منفصل';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'قاعدة: $pattern ← $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'الحركات المحفوظة التي تحتوي هذه الكلمات: $matching. الموجودة في هذه الفئة أصلًا: $already.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return 'في فئة أخرى، تُركت كما هي لتراجعها: $count';
  }

  @override
  String get storyFinanceRuleNewOnly =>
      'تحصل الحركات الجديدة فقط على هذه الفئة؛ المحفوظة لا تتغير.';

  @override
  String get storyFinanceRuleNoPreview =>
      'لم تُحفظ بعد: انظر أولًا إلى معاينة هذه القاعدة.';

  @override
  String get storyFinanceRuleConflict =>
      'هذه الكلمات تذهب أصلًا إلى فئة أخرى. أبقِ قاعدة واحدة أولًا.';

  @override
  String get storyFinanceRuleTooGeneral =>
      'اذكر متجرًا أو كلمة من الملاحظة؛ لا تُنشأ قاعدة لكل الحركات.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return 'الميزانية: $category · $amount شهريًا';
  }

  @override
  String get storyBudgetLimitOnly =>
      'يُحفظ الحد فقط؛ ويُحسب إنفاقك من معاملاتك.';

  @override
  String get storyBudgetMonthOnly =>
      'تُحفظ الميزانيات شهريًا. اكتب المبلغ الشهري؛ لا يُحوَّل شيء نيابةً عنك.';

  @override
  String storyBudgetExists(String category) {
    return 'لـ$category ميزانية بالفعل. استبدلها أو احتفظ بها؛ لا تُنشأ ميزانية ثانية.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return 'هدف الادخار: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart =>
      'يُحفظ في أهدافك المالية، لا في أهداف حياتك.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'يُحتفظ بهذا الهدف بعملة $currency. لا يُجرى تغيير بعملة أخرى ولا يُحوَّل شيء.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return 'لدى $name هدف ادخار بالفعل. استبدله أو احتفظ به؛ لا يُنشأ هدف ثانٍ.';
  }

  @override
  String get storyCategoryExists =>
      'لديك بالفعل فئة بهذا الاسم. لن تتم إضافة شيء جديد.';

  @override
  String get storyCategoryUnchecked =>
      'تعذّرت قراءة فئاتك الآن، لذا لا يمكن إضافة هذه الفئة بعد.';

  @override
  String get storyCategoryLimit =>
      'وصلت إلى عدد الفئات النشطة. أرشِف واحدة لإضافة أخرى.';

  @override
  String get storyPlanCategoryNotFound =>
      'ليست لديك فئة بهذا الاسم. تُضاف الخطة فقط إلى فئة موجودة لديك.';

  @override
  String get storyPlanUnchecked =>
      'تعذّرت قراءة فئاتك وخططك الآن، لذا لا يمكن إضافة هذه الخطة بعد.';

  @override
  String get storyPlanExists => 'لديك هذه الخطة بالفعل. لن تتم إضافة شيء جديد.';

  @override
  String get settingsDeleteNotDoneTitle => 'لم يتأكد حذف الحساب';

  @override
  String get settingsDeleteNotDoneBody =>
      'فشل الحذف على خادمنا أو تعذّر تأكيده. لم تُمسح سجلاتك على هذا الهاتف؛ أُزيلت فقط المفاتيح التي أدخلتها بنفسك لخدمات البيانات الخارجية، فأضفها مجددًا إن كنت تستخدمها. وحسابك وبياناته على خادمنا على الأرجح ما زالت موجودة أيضًا، إلا إذا كان الخادم قد حذفها كلها أو بعضها قبل انقطاع الاتصال أو وصول رده. حاول مرة أخرى لاحقًا. إن استمر الفشل، فراسل الدعم.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      'تعذّر تأكيد الحذف. تبقى بياناتك على هذا الهاتف: لا يُمسح شيء حتى يؤكد خادمنا الحذف، ويسأل التطبيق عن ذلك مرة أخرى عند تشغيله التالي ما دمت مسجّلًا الدخول بهذا الحساب. حاول مرة أخرى. قد تكون المفاتيح التي أدخلتها بنفسك لخدمات البيانات الخارجية قد أُزيلت بالفعل.';

  @override
  String get ageGateEraseGuestData => 'امسح بياناتي على هذا الهاتف';

  @override
  String get guestEraseDialogTitle => 'مسح البيانات على هذا الهاتف';

  @override
  String get guestEraseDialogIntro =>
      'أنت لم تسجّل الدخول. إذا كان لديك حساب، فسيبقى. لحذفه، سجّل الدخول أولًا. سجلاتك موجودة على هذا الهاتف فقط. إذا مسحتها:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• تُمسح سجلاتك في التطبيق على هذا الهاتف، وكذلك المفاتيح التي أدخلتها بنفسك لخدمات البيانات الخارجية.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• قد تُمسح أيضاً النسخ الاحتياطية الخاصة بالتطبيق على هذا الهاتف.';

  @override
  String get guestEraseButton => 'مسح';

  @override
  String get guestErasedSnack => 'تم مسح سجلاتك على هذا الهاتف.';

  @override
  String get guestEraseFailedSnack =>
      'لم يكتمل المسح. ربما حُذف جزء من البيانات بالفعل. حاول مرة أخرى.';

  @override
  String get settingsDeleteOtherAccountNow =>
      'تم تسجيل الدخول الآن بحساب آخر، لذلك لم يستمر الحذف.';

  @override
  String get settingsDeleteStoppedBody =>
      'حُذف حسابك من خادمنا. لكن مسح سجلاتك على هذا الهاتف لم يكتمل؛ فقد يكون أحدها غير قابل للقراءة. حاول مرة أخرى أولًا. وإذا توقف المسح مجددًا، يمكنك مسح كل ما يحفظه التطبيق على هذا الهاتف.';

  @override
  String get settingsEraseEverythingButton => 'مسح كل شيء على هذا الهاتف';

  @override
  String get settingsEraseEverythingIntro =>
      'يُمسح كل ما يحفظه التطبيق على هذا الهاتف، ويبدأ التطبيق من الإعداد من جديد. ولا يُمس أي شيء آخر على الهاتف.';

  @override
  String get settingsEraseEverythingOthers =>
      '• يشمل ذلك منطقة الضيف وسجلات الحسابات الأخرى المستخدمة على هذا الهاتف، إن وُجدت. ولا يمكن استعادة السجلات المحفوظة على هذا الهاتف فقط.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'اشتراك: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal =>
      'تجديد متوقع وليس دفعة: لا يُحسب كإنفاق.';

  @override
  String storySubscriptionExists(String name) {
    return '$name محفوظ بالفعل. استبدل المبلغ واليوم أو احتفظ به؛ لا يُنشأ اشتراك ثانٍ.';
  }

  @override
  String get storySubscriptionNoDay =>
      'لم يُذكر يوم الخصم؛ يبقى فارغًا حتى تحدده.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return 'استثمار: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      'هذا هو المبلغ الذي ذكرته. لا يبحث LifeOS عن أي سعر سوق.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'تُحفظ محفظتك بعملة $currency. أدخل المبلغ بعملة $currency؛ لا يتم تحويل أي شيء.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name موجود بالفعل في محفظتك. استبدل ما ذكرته أو احتفظ به؛ لا تُنشأ نسخة ثانية.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return 'غرض جديد: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return 'ضمان $name حتى $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return 'تذكير لـ $name: $due';
  }

  @override
  String get storyAssetChooseThing =>
      'أي غرض من أغراضك هو؟ لا يُحفظ شيء حتى تختار واحدًا.';

  @override
  String get storyAssetNoThing =>
      'لا يناسب أي من أغراضك. أضف الغرض أولًا؛ لم يُحفظ شيء.';

  @override
  String storyAssetOneReminder(String name) {
    return 'لدى $name هذا التذكير بالفعل. استبدل تاريخه أو احتفظ به؛ لا يُنشأ تذكير ثانٍ.';
  }

  @override
  String get storyStudyTypeCourse => 'دورة';

  @override
  String get storyStudyTypeBook => 'كتاب';

  @override
  String get storyStudyNameTooLong =>
      'هذا الاسم طويل جدًا. استخدم 80 حرفًا على الأكثر.';

  @override
  String get srcErrSignRule =>
      'اختر كيف يُظهر هذا الكشف المال الخارج: بعلامة ناقص أم بعلامة زائد.';

  @override
  String get srcErrCurrency => 'اختر عملة هذا الكشف.';

  @override
  String get srcErrEncrypted =>
      'هذا الملف محمي بكلمة مرور. لم تتم قراءة أي شيء.';

  @override
  String get srcErrNotStatement =>
      'تعذرت قراءة هذا الملف ككشف حساب. لم يتغير شيء.';

  @override
  String get srcErrNoTextPdf =>
      'لا يحتوي ملف PDF هذا على نص، يبدو أنه صورة ممسوحة. لم تتم قراءة أي شيء.';

  @override
  String get srcErrTooLarge => 'هذا الملف كبير جدًا. لم تتم قراءة أي شيء.';

  @override
  String get srcErrAccount => 'اختر الحساب الذي يخصه هذا الكشف.';

  @override
  String get srcErrDateOrder =>
      'اختر كيف كُتبت تواريخ هذا الكشف: اليوم أولاً أم الشهر أولاً.';

  @override
  String get storyTaskStateOpen => 'للقيام به';

  @override
  String get storyTaskStateDone => 'تم';

  @override
  String get storyTaskDayPast =>
      'هذا اليوم قبل اليوم الذي كتبته فيه. اختر ذلك اليوم أو يومًا بعده.';

  @override
  String get storyTaskDayWeek =>
      'هذا اليوم ليس في الأسبوع الذي ذكرته. اختر يومًا من ذلك الأسبوع.';

  @override
  String get storyTaskCloseOnly =>
      'لا يُحفظ هذا إلا إذا أنهى إحدى مهامك المفتوحة.';

  @override
  String get recordsPdfButton => 'إنشاء ملف PDF سهل القراءة';

  @override
  String get recordsPdfHint =>
      'أو احصل على كل سجلاتك في ملف PDF واحد للقراءة أو الطباعة: مجمّعة حسب النوع واليوم، مجانًا ودون تشفير. عناوين الملف بالإنجليزية وقد لا تظهر بعض حروف لغتك؛ تصدير ZIP يحفظ كل شيء كما هو.';

  @override
  String get recordsPdfExportRow => 'ملف PDF سهل القراءة لكل سجلاتي (مجانًا)';

  @override
  String get recordsPdfTitle => 'سجلاتي';

  @override
  String get recordsPdfFileIntro =>
      'يحتوي هذا الملف على سجلاتك الخاصة من LifeOS. الملف غير مشفّر: احفظه في مكان آمن.';

  @override
  String recordsPdfCreatedOn(String date) {
    return 'أُنشئ في $date';
  }

  @override
  String get recordsPdfContents => 'المحتويات';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'الملف الشخصي';

  @override
  String get recordsPdfGroupToday => 'الأيام والملاحظات والملخصات';

  @override
  String get recordsPdfGroupRoutines => 'الروتين والعادات';

  @override
  String get recordsPdfGroupGoals => 'الأهداف';

  @override
  String get recordsPdfGroupHealth => 'الصحة';

  @override
  String get recordsPdfGroupNutrition => 'التغذية';

  @override
  String get recordsPdfGroupEducation => 'التعلّم';

  @override
  String get recordsPdfGroupFinance => 'المال';

  @override
  String get recordsPdfGroupBelongings => 'الممتلكات والمركبات';

  @override
  String get recordsPdfGroupMemory => 'الذاكرة';

  @override
  String get recordsPdfGroupRecords => 'السجلات';

  @override
  String get recordsPdfGroupSettings => 'الإعدادات';

  @override
  String get recordsPdfGroupHistory => 'السجل والنسخ المحفوظة';

  @override
  String get recordsPdfGroupOther => 'سجلات أخرى';

  @override
  String get recordsPdfNoDate => 'بلا تاريخ';

  @override
  String get recordsPdfDeleted => 'محذوف';

  @override
  String get recordsPdfNotInFile => 'غير موجود في هذا الملف';

  @override
  String get recordsPdfBinary => 'محتوى ملف (في تصدير ZIP)';

  @override
  String get recordsPdfUnreadableValue => 'تعذّرت قراءته (في تصدير ZIP)';

  @override
  String get recordsPdfUnmapped =>
      'هذه الأنواع ليس لها مكان بعد؛ سجلاتها تحت \"سجلات أخرى\":';

  @override
  String get recordsPdfIncomplete =>
      'تعذّرت قراءة هذه الأنواع وهي غير موجودة في هذا الملف:';

  @override
  String get recordsPdfYes => 'نعم';

  @override
  String get recordsPdfNo => 'لا';

  @override
  String get recordsPdfScriptNote =>
      'بعض النصوص تستخدم كتابة لا يستطيع ملف PDF هذا رسمها. تصدير ZIP سهل القراءة يحتويها كما هي.';

  @override
  String searchTabRecords(int count) {
    return 'السجل الزمني ($count)';
  }

  @override
  String get searchReadyTitle => 'عروض جاهزة';

  @override
  String get searchReadyWeek => 'آخر 7 أيام';

  @override
  String get searchReadyMoney => 'المال، آخر 30 يومًا';

  @override
  String get searchReadyHealth => 'الصحة، آخر 7 أيام';

  @override
  String get searchRecordGone => 'لم يعد بالإمكان عرض هذا السجل.';

  @override
  String get searchRecordRelated => 'سجلات ذات صلة';

  @override
  String get searchRecordOpenPlace => 'افتح حيث حُفظ';

  @override
  String searchAnswerTotal(String amount) {
    return 'مجموع هذه السجلات: $amount';
  }

  @override
  String get storyHistoryOpen => 'محفوظ من كلماتك';

  @override
  String get storyHistoryTitle => 'محفوظ من كلماتك';

  @override
  String get storyHistoryEmpty => 'لم يُحفظ شيء من كلماتك بعد.';

  @override
  String get storyHistorySaved => 'محفوظ';

  @override
  String get storyHistoryChanged => 'مُصحَّح';

  @override
  String get storyHistoryDeleted => 'محذوف';

  @override
  String get storyHistoryCorrect => 'تصحيح';

  @override
  String get storyHistoryDeleteAsk =>
      'هل تريد حذف هذا السجل؟ يمكنك التراجع مباشرة بعد ذلك.';

  @override
  String get storyHistoryDone => 'تم';

  @override
  String get storyHistoryNotDone => 'تعذّر التغيير. لم يُحفظ شيء.';

  @override
  String get storyHistoryUndoLate =>
      'تغيّر مرة أخرى منذ ذلك الحين. لم يُتراجع عن شيء.';

  @override
  String get storyHistoryAmount => 'المبلغ';

  @override
  String get storyHistoryNote => 'ملاحظة';

  @override
  String get storyHistoryWords => 'أو اكتب التصحيح';

  @override
  String get storyHistoryValueOther => 'تم حفظ تفصيل آخر';

  @override
  String get sickDayMark => 'أشعر بالمرض اليوم';

  @override
  String get sickDayMarked => 'وضعت علامة على اليوم كيوم مرض.';

  @override
  String get sickDayUnmark => 'إزالة العلامة';

  @override
  String get sickDayAsk =>
      'هل تريد تأجيل شيء من هذا؟ لن يتغيّر شيء من دون جوابك.';

  @override
  String get sickDayHow =>
      'تنتقل المهام والبرامج إلى الغد. ويُتخطّى الروتين اليوم فقط.';

  @override
  String get sickDayPutOff => 'تأجيل المحدد';

  @override
  String get sickDayKeep => 'إبقاء كل شيء';

  @override
  String sickDayCount(int count) {
    return 'المؤجَّل اليوم: $count';
  }

  @override
  String get sickDayNotAll =>
      'تعذّر تأجيل كل شيء. ما تبقّى ما زال معروضًا هنا.';

  @override
  String get storyTasksOpen => 'للإنجاز';

  @override
  String get storyTasksDone => 'أُنجز اليوم';

  @override
  String get storyTasksLater => 'لاحقًا';

  @override
  String get assistantSaveSettingTitle => 'يمكن لـ Siri الحفظ';

  @override
  String get assistantSaveSettingSub =>
      'ما تقوله لـ Siri يذهب إلى مربع المحادثة. لا يُحفظ شيء دون موافقتك.';

  @override
  String get assistantMemorySettingTitle => 'يمكن لـ Siri سؤال ذاكرتك';

  @override
  String get assistantMemorySettingSub =>
      'يفتح التطبيق بسؤالك. تأتي الإجابات من سجلاتك فقط مع مصادرها، ولا تأتي أبدًا والهاتف مقفل.';

  @override
  String get periodAiAsk => 'دع الذكاء الاصطناعي يختار الأبرز';

  @override
  String get periodAiLabel =>
      'اختاره الذكاء الاصطناعي · كل رقم محسوب من سجلاتك';

  @override
  String get periodAiNothing => 'لا يوجد هنا ما يمكن عرضه مع دليله.';

  @override
  String periodAiCount(String label, String value) {
    return '$label، عدد السجلات: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: الإجمالي $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: المتوسط $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: الأدنى $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: الأعلى $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان ($count)',
      one: '$count سجل',
      zero: '$count سجل',
    );
    return 'المصادر: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => 'المعاملات';

  @override
  String get lifeTextFinUpcomingTitle => 'المدفوعات القادمة';

  @override
  String get lifeTextFinTxDetailTitle => 'معاملة';

  @override
  String get lifeTextFinLoadError => 'تعذّر التحميل.';

  @override
  String get lifeTextFinSectionsLabel => 'الأقسام';

  @override
  String get lifeTextFinRulesRow => 'قواعد الفئات';

  @override
  String get lifeTextFinCashflowRow => 'التدفق النقدي';

  @override
  String get lifeTextFinRemaining => 'المتبقي';

  @override
  String get lifeTextFinOver => 'تجاوز';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · المتبقي';
  }

  @override
  String get lifeTextFinLastMonthSameDay => 'الشهر الماضي، في اليوم نفسه';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ أقل بمقدار $amount من الشهر الماضي حتى الآن';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ أكثر بمقدار $amount من الشهر الماضي حتى الآن';
  }

  @override
  String get lifeTextFinNoMonthActivity => 'لا نشاط هذا الشهر بعد.';

  @override
  String get lifeTextFinDueTitle => 'مستحق الآن';

  @override
  String lifeTextFinDueLogged(String title) {
    return 'تم تسجيل $title.';
  }

  @override
  String get lifeTextFinGoalsSection => 'أهداف الادخار والاستثمار';

  @override
  String get lifeTextFinNoGoals => 'لا أهداف بعد.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return 'الشهر الماضي · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => 'تأمل نهاية الأسبوع';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return 'أنفقت $total هذا الأسبوع؛ وكان الجزء الأكبر على $top.';
  }

  @override
  String get lifeTextFinYesterday => 'أمس';

  @override
  String get lifeTextFinNoTxToday => 'لا معاملات اليوم بعد.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return 'المدفوعات القادمة · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => 'لا مدفوعات قادمة هذا الشهر.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · المدفوعات المتبقية';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دفعة',
      many: '$n دفعة',
      few: '$n دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => 'مستحق';

  @override
  String get lifeTextFinNoPayments => 'لا مدفوعات بعد.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return 'الدخل $income · المتبقي $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => 'لا معاملات هذا الشهر بعد.';

  @override
  String get lifeTextFinBudgetImpact => 'الأثر على الميزانية';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return 'متبقٍ $amount هذا الشهر';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return 'تجاوز بمقدار $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return 'ميزانية $month';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return 'من $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return 'تم إنفاق $pct٪ · اليوم $day من الشهر ($dayPct٪)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return 'تجاوزت فئة $cat الميزانية بمقدار $amount.';
  }

  @override
  String get lifeTextFinNoBudgets => 'لا ميزانيات بعد.';

  @override
  String get lifeTextFinMethodFlat => 'حدود ثابتة';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => 'طريقة الميزانية';

  @override
  String get lifeTextFinNoIncomeNote =>
      'لم يُسجَّل دخل هذا الشهر؛ لا يمكن حساب هدف.';

  @override
  String get lifeTextFinAllAssigned => 'تم تخصيص كل الدخل.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return 'غير مخصّص: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return 'تجاوز التخصيص بمقدار $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct٪ · تجاوز بمقدار $amount';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct٪';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return 'أ$n';
  }

  @override
  String get lifeTextFinTopMerchants => 'الأكثر';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عملية شراء',
      many: '$n عملية شراء',
      few: '$n عمليات شراء',
      two: 'عمليتا شراء',
      one: 'عملية شراء واحدة',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return 'مخطط الإنفاق الأسبوعي لفئة $cat';
  }

  @override
  String get lifeTextFinNoCategoryTx => 'لا معاملات في هذه الفئة هذا الشهر.';

  @override
  String get lifeTextFinTotalGoalProgress => 'التقدّم الإجمالي في الأهداف';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'متوسط $n هدف',
      many: 'متوسط $n هدفًا',
      few: 'متوسط $n أهداف',
      two: 'متوسط هدفين',
      one: 'متوسط هدف واحد',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => 'تم بلوغ الهدف.';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'بهذه الوتيرة، سيكتمل تقريبًا في $when';
  }

  @override
  String get lifeTextFinEtaNone => 'لا مساهمة شهرية؛ لا يوجد تقدير.';

  @override
  String get lifeTextFinEstimatedEnd => 'الانتهاء المتوقع';

  @override
  String get lifeTextFinTargetDate => 'التاريخ المستهدف';

  @override
  String get lifeTextFinNeededPerMonth => 'المطلوب شهريًا لبلوغ التاريخ';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أصل',
      many: '$n أصلًا',
      few: '$n أصول',
      two: 'أصلان',
      one: 'أصل واحد',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => 'التوزيع';

  @override
  String get lifeTextFinHoldings => 'المقتنيات';

  @override
  String get lifeTextFinNoAssets => 'لا أصول بعد.';

  @override
  String get lifeTextFinShare => 'حصة من المحفظة';

  @override
  String get lifeTextFinQuantity => 'الكمية';

  @override
  String get lifeTextFinAvgCost => 'متوسط التكلفة';

  @override
  String get lifeTextFinTotalCost => 'إجمالي التكلفة';

  @override
  String get lifeTextFinVsCost => 'مقارنةً بالتكلفة';

  @override
  String get lifeTextFinPricesDelayed => 'قد تتأخر الأسعار.';

  @override
  String get lifeTextFinValuesUserEntered => 'القيم مبنية على ما أدخلته.';

  @override
  String get lifeTextFinMonthlyTotal => 'الإجمالي الشهري (تقريبي)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n اشتراك · ≈ $yearly سنويًا',
      many: '$n اشتراكًا · ≈ $yearly سنويًا',
      few: '$n اشتراكات · ≈ $yearly سنويًا',
      two: 'اشتراكان · ≈ $yearly سنويًا',
      one: 'اشتراك واحد · ≈ $yearly سنويًا',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'لا اشتراكات بعد.';

  @override
  String get lifeTextFinDueBadge => 'مستحق';

  @override
  String lifeTextFinNextCharge(String date) {
    return 'التالي: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/شهر';

  @override
  String get lifeTextFinPerYear => '/سنة';

  @override
  String get lifeTextFinanceRecordTitle => 'سجل مالي';

  @override
  String get lifeTextFinanceRecordTag => 'طريقة الإضافة';

  @override
  String get lifeTextFinanceRecordHow =>
      'اكتب مصروفك أو دخلك في المحادثة، مثل «أنفقت 640 على البقالة». يمكنك إضافة صورة الإيصال بزر + في المحادثة.';

  @override
  String get lifeTextFinanceRecordPendingTitle => 'سجلات غير مكتملة';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      'قد يكون هناك سجل سابق غير مكتمل. تابع لإكماله.';

  @override
  String get lifeTextFinanceRecordResume => 'إكمال السجل';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'قواعد الفئات';

  @override
  String get lifeTextFinanceRulesIntro =>
      'عندما تطابق معاملةٌ قاعدةً، توضع تلقائيًا في تلك الفئة. تُفحص القواعد بالترتيب؛ وتفوز أول قاعدة مطابقة.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$active من أصل $total قاعدة مفعّلة',
      many: '$active من أصل $total قاعدة مفعّلة',
      few: '$active من أصل $total قواعد مفعّلة',
      two: '$active من أصل قاعدتين مفعّلة',
      one: '$active من أصل قاعدة واحدة مفعّلة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'لا قواعد بعد.';

  @override
  String get lifeTextFinanceRulesOpContains => 'يحتوي على';

  @override
  String get lifeTextFinanceRulesOpEquals => 'يساوي';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'يبدأ بـ';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'يمسح الفئة';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return 'الأولوية $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'التدفق النقدي';

  @override
  String get lifeTextCashflowBeta => 'تجريبي';

  @override
  String get lifeTextCashflowWeeklyOutTitle => 'المصروفات الأسبوعية';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return 'أسبوع $n';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return 'مخطط أعمدة للمصروفات الأسبوعية المتوقعة. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return 'أعلى مصروفات متوقعة في الأسبوع $week: $amount.';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'أصولك';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مهمة قادمة',
      many: '$n مهمة قادمة',
      few: '$n مهام قادمة',
      two: 'مهمتان قادمتان',
      one: 'مهمة قادمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => 'لا مهام قادمة';

  @override
  String get lifeTextAssetsEmptyNeutral => 'لا أصول بعد.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مهمة',
      many: '$n مهمة',
      few: '$n مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => 'تاريخ الشراء';

  @override
  String get lifeTextAssetsKvPurchaseCost => 'تكلفة الشراء';

  @override
  String get lifeTextAssetsKvWarranty => 'انتهاء الضمان';

  @override
  String get lifeTextAssetsKvSerial => 'الرقم التسلسلي';

  @override
  String get lifeTextAssetsKvMileage => 'المسافة المقطوعة';

  @override
  String get lifeTextAssetsInFinance => 'مُرحَّل إلى المالية';

  @override
  String get lifeTextAssetsNotFound => 'الأصل غير موجود.';

  @override
  String get lifeTextAssetsGateTitle => 'إضافة الأصول وتعديلها';

  @override
  String get lifeTextAssetsGateBody =>
      'لا تُضاف الأصول ولا تُعدَّل في هذه الشاشة. تراها هنا، ويمكنك السؤال في المحادثة إن كان لديك سؤال.';

  @override
  String get lifeTextLifeCenterHeroLabel => 'التوافق اليومي · اليوم';

  @override
  String get lifeTextLifeCenterEntriesTitle => 'سجلات اليوم';

  @override
  String get lifeTextLifeCenterEntriesEmpty => 'لا سجلات لهذا اليوم.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سجل',
      many: '$n سجلًا',
      few: '$n سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نتيجة',
      many: '$n نتيجة',
      few: '$n نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => 'كيف تُحفظ سجلاتك.';

  @override
  String get lifeTextCatEmpty => 'لا فئات بعد.';

  @override
  String get lifeTextCatNoMatch => 'لا فئة مطابقة.';

  @override
  String get lifeTextCatLoadFailed => 'تعذّر تحميل الفئات.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n فئة',
      many: '$n فئة',
      few: '$n فئات',
      two: 'فئتان',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'الفئة غير موجودة.';

  @override
  String get lifeTextCatDelete => 'حذف الفئة';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d ي';
  }

  @override
  String get lifeTextArchivedIntro =>
      'الفئات المؤرشفة مخفية؛ وتبقى سجلاتها السابقة.';

  @override
  String get lifeTextArchivedEmpty => 'لا فئات مؤرشفة.';

  @override
  String get lifeTextTrkIntro => 'ما تتتبّعه وأهدافك.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'مثبّت · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'خيارات';

  @override
  String get lifeTextTrkDeletedTitle => 'السجلات المحذوفة';

  @override
  String get lifeTextTrkDeletedEmpty => 'لا سجلات محذوفة.';

  @override
  String get lifeTextTrkTarget => 'الهدف';

  @override
  String get lifeTextTrkLoadFailed => 'تعذّر تحميل السجلات.';

  @override
  String get lifeTextEduWeekLabel => 'هذا الأسبوع · الدراسة';

  @override
  String get lifeTextEduWeekChartLabel => 'آخر 7 أيام · دقائق الدراسة يوميًا';

  @override
  String get lifeTextEduWeekHint =>
      'يتكوّن هنا إجمالي أسبوعك وتوزيعه اليومي كلما سجّلت دراستك.';

  @override
  String get lifeTextEduTodayTitle => 'دراسة اليوم';

  @override
  String get lifeTextEduTodayEmpty => 'لم تُسجَّل دراسة اليوم.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return 'إجمالي اليوم $duration';
  }

  @override
  String get lifeTextEduMoreTitle => 'أدوات التعليم';

  @override
  String get lifeTextEduNavPlan => 'الخطة الأسبوعية';

  @override
  String get lifeTextEduNavAnalytics => 'التحليلات';

  @override
  String get lifeTextEduLoadError => 'تعذّر تحميل البيانات.';

  @override
  String get lifeTextEduCoursesEmpty => 'لا دورات بعد.';

  @override
  String get lifeTextEduBooksEmpty => 'لا كتب بعد.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قيد التقدّم · $n دورة',
      many: 'قيد التقدّم · $n دورة',
      few: 'قيد التقدّم · $n دورات',
      two: 'قيد التقدّم · دورتان',
      one: 'قيد التقدّم · دورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'قيد القراءة · $n كتاب',
      many: 'قيد القراءة · $n كتابًا',
      few: 'قيد القراءة · $n كتب',
      two: 'قيد القراءة · كتابان',
      one: 'قيد القراءة · كتاب واحد',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'دورة عبر الإنترنت';

  @override
  String get lifeTextEduTypeSelfStudy => 'دراسة ذاتية';

  @override
  String get lifeTextEduFocusNoCourses =>
      'لا توجد مادة لتسجيل وقت التركيز عليها بعد. أضف سجل دراسة باسم مادة في المحادثة وستتمكن من اختيارها هنا.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return 'الجولات المكتملة: $done من $total';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => 'الخطة الأسبوعية';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'دراسة مخطّطة في $n دورة',
      many: 'دراسة مخطّطة في $n دورة',
      few: 'دراسة مخطّطة في $n دورات',
      two: 'دراسة مخطّطة في دورتين',
      one: 'دراسة مخطّطة في دورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => 'لا توجد خطة أسبوعية محفوظة.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return 'درست $done من أصل $planned مخطط لها';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return 'درست $done · لا خطة لهذا الأسبوع';
  }

  @override
  String get lifeTextEduReviewStudied => 'تمت دراسته';

  @override
  String get lifeTextEduReviewSubjects => 'حسب المادة';

  @override
  String get lifeTextEduReviewEmpty => 'لا دراسة مسجّلة هذا الأسبوع.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ تم بلوغ الهدف';

  @override
  String get lifeTextEduSubjectLow => '↓ أقل من نصف الهدف';

  @override
  String get lifeTextEduSubjectOnTrack => '→ على المسار';

  @override
  String get lifeTextEduAnalyticsTitle => 'تحليلات الدراسة';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => 'آخر 30 يومًا · الدراسة';

  @override
  String get lifeTextEduAnalyticsByWeekday => 'المتوسط حسب يوم الأسبوع (دقائق)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return 'متوسط دقائق الدراسة حسب يوم الأسبوع. $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return 'أكثر أيام دراستك: $day، بنحو $minutes د يوميًا.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => 'توزيع المواد';

  @override
  String get lifeTextEduAnalyticsEmpty => 'لا دراسة مسجّلة في آخر 30 يومًا.';

  @override
  String get lifeTextEduHistoryHeatmap => 'خريطة الانتظام';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return 'درست في $days من آخر 90 يومًا؛ وأكثر الأيام نشاطًا $top.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => 'الأسابيع الأخيرة';

  @override
  String get lifeTextEduHistoryRecentDays => 'أيام الدراسة الأخيرة';

  @override
  String get lifeTextEduHistoryYesterday => 'أمس';

  @override
  String get lifeTextEduHistoryEmpty => 'لا دراسة مسجّلة بعد.';

  @override
  String get lifeTextEduRoutineTitle => 'الروتين الأسبوعي';

  @override
  String get lifeTextEduRoutineNone => 'لا روتين أسبوعي محفوظ.';

  @override
  String get lifeTextEduRoutineDayEmpty => 'لا فترات في هذا اليوم.';

  @override
  String get lifeTextStudyChatAdd => 'أضف سجل دراسة في المحادثة';

  @override
  String get lifeTextProgramDaysSection => 'الأيام';

  @override
  String get lifeTextProgramLoadFailed => 'تعذّر تحميل البرنامج.';

  @override
  String get lifeTextProgramNoneTitle => 'لا برامج بعد';

  @override
  String get lifeTextProgramNoneNote => 'لا توجد برامج متاحة.';

  @override
  String get lifeTextProgramChatNote =>
      'يمكنك طرح أسئلة عن البرامج في المحادثة.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return 'اليوم $day / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'تم $done من $total يوم',
      many: 'تم $done من $total يومًا',
      few: 'تم $done من $total أيام',
      two: 'تم $done من يومين',
      one: 'تم $done من يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return 'اليوم $day';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return 'الأسبوع $week · رسالتك';
  }

  @override
  String get lifeTextProgramStart => 'ابدأ البرنامج';

  @override
  String get lifeTextProgramStartedTag => 'بدأ';

  @override
  String get lifeTextProgramAbandon => 'مغادرة البرنامج';

  @override
  String get lifeTextProgramTodayDone => 'اكتمل اليوم';

  @override
  String get lifeTextProgramFinishedTag => 'منتهٍ';

  @override
  String get lifeTextProgramStatusPending => 'قيد الانتظار';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return 'بدأ «$name».';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return 'استُؤنف «$name».';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return 'أُوقف «$name» مؤقتًا. يمكنك المتابعة في أي وقت.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return 'أُعيد تشغيل «$name».';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return 'أُوقف «$name».';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return 'اكتمل اليوم $day.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتمل اليوم $day · أُضيف $count روتين.',
      many: 'اكتمل اليوم $day · أُضيف $count روتينًا.',
      few: 'اكتمل اليوم $day · أُضيفت $count روتينات.',
      two: 'اكتمل اليوم $day · أُضيف روتينان.',
      one: 'اكتمل اليوم $day · أُضيف روتين واحد.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'مغادرة البرنامج؟';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return 'سيتوقف «$name». يُحفظ تقدّمك ويمكنك البدء من جديد.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'مغادرة';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '«$name» متوقف مؤقتًا. عند الاستئناف يتابع من حيث توقفت.';
  }

  @override
  String get lifeTextProgramRoutineAsk =>
      'انتهى البرنامج. يمكنك طرح أسئلة في المحادثة.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'تخطّيت $missed يوم',
      many: 'تخطّيت $missed يومًا',
      few: 'تخطّيت $missed أيام',
      two: 'تخطّيت يومين',
      one: 'تخطّيت يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n هدف',
      many: '$n هدفًا',
      few: '$n أهداف',
      two: 'هدفان',
      one: 'هدف واحد',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '$monthly شهريًا';
  }

  @override
  String get lifeTextAssetsNearestToday => 'الأقرب اليوم';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'الأقرب بعد $days يوم',
      many: 'الأقرب بعد $days يومًا',
      few: 'الأقرب بعد $days أيام',
      two: 'الأقرب بعد يومين',
      one: 'الأقرب بعد يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'عرض الكل';

  @override
  String get lifeTextFinTypeTransfer => 'تحويل';

  @override
  String get lifeTextFinMethodZero => 'قائم على الصفر';

  @override
  String get lifeTextFinanceRecordRetry => 'حاول مرة أخرى';

  @override
  String get lifeTextFinanceRulesOn => 'مفعّلة';

  @override
  String get lifeTextAssetsDetailInfo => 'التفاصيل';

  @override
  String get lifeTextCatStateArchived => 'مؤرشف';

  @override
  String get lifeTextCatEntryCount => 'عدد السجلات';

  @override
  String get lifeTextTrkArchived => 'مؤرشف';

  @override
  String get lifeTextTrkEmptyArchived => 'لا قياسات مؤرشفة.';

  @override
  String get lifeTextTrkNoTarget => 'بلا هدف';

  @override
  String get lifeTextEduRetry => 'حاول مرة أخرى';

  @override
  String get lifeTextEduOngoing => 'قيد التقدّم';

  @override
  String get lifeTextEduFinished => 'مكتملة';

  @override
  String get lifeTextEduPlanCoursesLabel => 'الدورات';

  @override
  String get lifeTextEduReviewPlanned => 'مخطَّط';

  @override
  String get lifeTextEduAnalyticsStreak => 'سلسلة الاستمرار';

  @override
  String get lifeTextProgramActiveSection => 'قيد التقدّم';

  @override
  String get crisisBodyOfficial =>
      'شكرًا لأنك كتبت هذا. لا يستطيع LifeOS المساعدة في حالات الطوارئ، ولم يُرسل هذا النص إلى الذكاء الاصطناعي. إذا كنت في خطر فوري، فاتصل برقم الطوارئ المحلي.';

  @override
  String get crisisNoCheckedLine =>
      'ليس لدينا هنا خط مساعدة تم التحقق منه لبلدك. رقم الطوارئ المحلي يساعدك في أي وقت.';

  @override
  String crisisCallLine(String name, String number) {
    return 'اتصل بـ $name: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return 'المصدر: $host، قُرئ في $date';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return 'رقم الطوارئ: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return 'المتوسط: $value · السجلات: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return 'الأدنى: $low · الأعلى: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return 'المجموع: $value';
  }

  @override
  String get searchHealthNote =>
      'سجلاتك أنت فقط، مجموعةً. هذا ليس تقييمًا طبيًا.';

  @override
  String crisisLinesCountry(String country) {
    return 'هذه الأرقام للبلد الذي يبدو أن هذا الهاتف موجود فيه ($country)، حسب شبكة الجوال أو المنطقة الزمنية. إذا كنت في مكان آخر، فاتصل برقم الطوارئ المحلي هناك.';
  }

  @override
  String get imageTextEntry => 'قراءة النص من صورة';

  @override
  String get imageTextTitle => 'النص من صورة';

  @override
  String get imageTextIntro =>
      'تُقرأ الصورة على هذا الهاتف. لا تُرسل إلى أي مكان وتُحذف عند مغادرة هذه الشاشة. لا يُحفظ شيء حتى ترسل النص بنفسك.';

  @override
  String get imageTextUnavailable =>
      'لا يستطيع هذا الهاتف قراءة النص من صورة بعد. يمكنك كتابة النص بدلًا من ذلك.';

  @override
  String get imageTextLatinOnly =>
      'يقرأ هذا الهاتف الحروف اللاتينية فقط (A, B, C). وقد تظهر الكتابات الأخرى بحروف خاطئة.';

  @override
  String get imageTextOtherLetters =>
      'لا يستطيع هذا الهاتف أن يقرأ من الصورة سوى الحروف اللاتينية (A, B, C)، وليس حروف لغتك. يمكنك كتابة النص بدلًا من ذلك.';

  @override
  String get imageTextFromGallery => 'اختيار صورة';

  @override
  String get imageTextFromCamera => 'التقاط صورة';

  @override
  String get imageTextCropHint => 'اسحب فوق الصورة لقراءة جزء واحد فقط.';

  @override
  String get imageTextReadPart => 'قراءة هذا الجزء';

  @override
  String get imageTextWholePhoto => 'الصورة كاملة';

  @override
  String get imageTextNothingFound =>
      'لم يُعثر على نص هنا. جرّب جزءًا آخر أو صورة أخرى.';

  @override
  String get imageTextFailed => 'تعذّرت قراءة هذه الصورة. جرّب صورة أخرى.';

  @override
  String get imageTextCheckFigures =>
      'راجع الأسطر المعلَّمة: أخطاء القراءة تكون غالبًا في الأرقام. يمكنك تصحيح كل سطر.';

  @override
  String get imageTextUse => 'استخدام هذا النص';

  @override
  String get srcImportTitle => 'استيراد من تطبيق آخر';

  @override
  String get srcImportAsk => 'من أي تطبيق هذا الملف؟';

  @override
  String get srcImportAskOther => 'لا شيء مما سبق';

  @override
  String get srcImportHabits =>
      'لأي من روتيناتك تنتمي كل عادة؟ العادة التي بلا روتين لا تُستورد.';

  @override
  String get srcImportMoods =>
      'أي مزاج تعنيه كل تسمية من هذه؟ التسمية التي بلا مزاج لا تُستورد.';

  @override
  String get srcImportSkip => 'لا تستورد';

  @override
  String get srcImportShowPreview => 'اعرض المعاينة';

  @override
  String get srcImportPreviewNote => 'لا يُحفظ شيء حتى توافق.';

  @override
  String srcImportToAdd(int count) {
    return 'للإضافة: $count';
  }

  @override
  String srcImportKnown(int count) {
    return 'موجودة بالفعل: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'ربما موجودة بالفعل، تُركت كما هي: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return 'مرفقات محسوبة ولم تُستورد: $count';
  }

  @override
  String srcImportRefused(int count) {
    return 'لم تؤخذ: $count';
  }

  @override
  String srcImportSave(int count) {
    return 'نعم، احفظ ($count)';
  }

  @override
  String get srcImportNothingNew => 'لا جديد للإضافة.';

  @override
  String srcImportSaved(int count) {
    return 'حُفظت: $count';
  }

  @override
  String get srcImportUndo => 'تراجع عن هذا الاستيراد كله';

  @override
  String srcImportUndone(int count) {
    return 'تم التراجع عن: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return 'تغيّرت بعد الاستيراد فبقيت: $count';
  }

  @override
  String get srcImportOtherOwner => 'تغيّر الحساب. لم يُحفظ شيء.';

  @override
  String get srcImportFileError => 'تعذّرت قراءة هذا الملف. لم يُحفظ شيء.';

  @override
  String get srcImportTooLarge => 'هذا الملف أكبر من أن يُستورد. لم يُحفظ شيء.';

  @override
  String get srcImportReasonDate => 'التاريخ غير مقروء';

  @override
  String get srcImportReasonMood => 'المزاج غير معروف';

  @override
  String get srcImportReasonValue => 'القيمة غير معروفة';

  @override
  String get srcImportReasonPeriod => 'تاريخ خارج النطاق الذي يمكن استيراده';

  @override
  String get srcImportReasonNoTarget =>
      'لا مكان لحفظه (لم يُختر روتين أو لا نص)';

  @override
  String get srcImportReasonEarlierMood => 'مزاج سابق في اليوم نفسه';

  @override
  String get srcImportReasonNotMarked => 'ملأه التطبيق وليس أنت';

  @override
  String get srcImportReasonMissed => 'مُعلَّم كفائت';

  @override
  String get srcImportReasonOther => 'ليس بصيغة مقروءة';

  @override
  String get srcImportReasonSameDay => 'علامة أخرى لليوم نفسه';

  @override
  String srcImportNotSaved(int count) {
    return 'لم يُحفظ: $count';
  }

  @override
  String get srcImportSaveStopped =>
      'توقف الحفظ بسبب خطأ. ما حُفظ يبقى؛ افتح الملف مرة أخرى لتراه.';

  @override
  String get srcImportUndoStopped => 'توقف التراجع بسبب خطأ. حاول مرة أخرى.';

  @override
  String get srcImportUndoOtherOwner => 'تغيّر الحساب. لم يتم التراجع عن شيء.';

  @override
  String get srcImportNothingUndone => 'لم يكن هناك ما يمكن التراجع عنه.';

  @override
  String srcImportUndoOpen(int count) {
    return 'لم يتم التراجع عنها بعد: $count. حاول التراجع مرة أخرى.';
  }

  @override
  String get srcStatementName => 'كشف حساب بنكي أو كشف بطاقة';

  @override
  String get srcStatementAccount => 'اسم الحساب';

  @override
  String get srcStatementAccountHint =>
      'استخدم الاسم نفسه لهذا الحساب في كل مرة، كي يتم التعرّف على حركاته في كل ملف.';

  @override
  String get srcStatementSignMinus => 'المال الخارج بعلامة ناقص';

  @override
  String get srcStatementSignPlus => 'المال الخارج بعلامة زائد أو بلا علامة';

  @override
  String get srcStatementSignAllIn => 'لا يوجد مال خارج، كله مال داخل';

  @override
  String get srcStatementDayFirst => 'اليوم أولًا';

  @override
  String get srcStatementMonthFirst => 'الشهر أولًا';

  @override
  String get srcStatementDecimal => 'كيف يكتب هذا الملف الكسور العشرية؟';

  @override
  String srcStatementTotals(String income, String expense) {
    return 'الداخل: $income · الخارج: $expense';
  }

  @override
  String get srcStatementCheck => 'راجع المبالغ والعلامات قبل أن توافق.';

  @override
  String get srcStatementMaybe =>
      'قد تكون هذه الحركات موجودة في سجلاتك بالفعل. تبقى الحركة المحفوظة؛ اختر «الإبقاء على الاثنين» فقط إذا كانت حركة أخرى.';

  @override
  String get srcImportReasonCurrency => 'بعملة مختلفة عن عملة ملفك المالي';

  @override
  String get srcImportReasonTransfer => 'تحويل بين حساباتك';

  @override
  String get srcMonarchNote =>
      'تُستبعد التحويلات بين حساباتك عندما تحمل أسماء فئات Monarch الإنجليزية.';

  @override
  String get affordTitle => 'هل أستطيع تحمّل هذا؟';

  @override
  String get affordIntro =>
      'سجلاتك المالية لآخر ثلاثة أشهر كاملة بجانب السعر الذي تكتبه. هذه ليست نصيحة مالية؛ القرار لك.';

  @override
  String get affordPriceLabel => 'السعر';

  @override
  String affordPriceLine(String price) {
    return 'السعر الذي كتبته: $price';
  }

  @override
  String get affordPriceInvalid => 'اكتب مبلغًا، مثل 120 أو 120.50.';

  @override
  String get affordMoneyIn => 'الوارد';

  @override
  String get affordMoneyOut => 'الصادر';

  @override
  String get affordNoRecords => 'لا سجلات';

  @override
  String get affordNothing =>
      'لا توجد في سجلاتك سجلات مالية لآخر ثلاثة أشهر كاملة يمكن عرضها، أو أن مجال المال متوقف.';

  @override
  String get weeklySupportTitle => 'ما تتابعه أسبوعًا بأسبوع';

  @override
  String get weeklySupportIntro =>
      'لكل ما اخترته، سجلاتك لآخر أسبوعين كاملين جنبًا إلى جنب. لا أهداف ولا نصائح؛ أنت تقرّر ما تفعله.';

  @override
  String get weeklySupportNoneChosen => 'اختر ما تريد متابعته كل أسبوع.';

  @override
  String get weeklySupportNothing => 'لا سجلات يمكن عرضها في هذا الأسبوع.';

  @override
  String get weeklySupportChoose => 'اختر ما تتابعه';

  @override
  String get experimentTitle => 'تجربتك الشخصية';

  @override
  String get experimentIntro =>
      'اختر شيئًا تسجّله وشيئًا تقيسه. يضع التطبيق أيام وجود الأول بجانب الأيام الأخرى، من سجلاتك فقط وعلى هذا الهاتف.';

  @override
  String get experimentStart => 'ابدأ تجربة';

  @override
  String get experimentConditionLabel => 'الأيام التي فيها';

  @override
  String get experimentOutcomeLabel => 'انظر إلى';

  @override
  String get experimentConsent =>
      'من اليوم يقرأ التطبيق سجلاتك الصحية على هذا الهاتف ليضع هذين الأمرين جنبًا إلى جنب. لا يغادر شيء الهاتف. هذا لا يُظهر سببًا، وليس نصيحة طبية. يمكنك الإيقاف في أي وقت، وعندها لا يُحتفظ بأي شيء من التجربة.';

  @override
  String get experimentAgree => 'أوافق';

  @override
  String experimentDaysWith(String thing) {
    return 'أيام فيها $thing';
  }

  @override
  String experimentDaysWithout(String thing) {
    return 'أيام بدون $thing';
  }

  @override
  String get experimentNoCause =>
      'هذا لا يُظهر سببًا: إنه سجلاتك فقط جنبًا إلى جنب.';

  @override
  String get experimentStop => 'أوقف التجربة';

  @override
  String get experimentTooEarly => 'لم يمرّ يوم كامل بعد منذ البداية.';

  @override
  String get experimentNothing => 'لا سجلات يمكن عرضها لهذه الأيام.';

  @override
  String get decisionNotWhole =>
      'لا يُعرض شيء هنا: هذه السجلات متوقفة أو لا يمكن قراءتها كاملة.';

  @override
  String get stripKindAsset => 'أغراضك';

  @override
  String get stripKindTracker => 'قياس جديد';

  @override
  String get stripKindCategory => 'فئة جديدة';

  @override
  String get stripKindPlan => 'خطة';

  @override
  String get stripKindFinanceRule => 'قاعدة فئة';

  @override
  String get stripKindBudget => 'ميزانية';

  @override
  String get stripKindFinanceGoal => 'هدف ادخار';

  @override
  String get stripKindSubscription => 'اشتراك';

  @override
  String get stripKindPortfolio => 'استثمار';

  @override
  String get stripKindStudy => 'دراسة';

  @override
  String get stripKindWorkout => 'تمرين';

  @override
  String get stripKindMeal => 'وجبة';

  @override
  String get stripKindBody => 'قياس الجسم';

  @override
  String get stripKindVitals => 'النبض وضغط الدم';

  @override
  String get stripKindTask => 'مهمة';

  @override
  String get stripKindRoutine => 'روتين';

  @override
  String get stripKindLifePlan => 'خطة الحياة';

  @override
  String get stripKindLifePlanProgress => 'تقدم الخطة';

  @override
  String get stripKindHabitCheck => 'عادة';

  @override
  String get stripKindJournal => 'يوميات';

  @override
  String get stripKindOther => 'إدخال';

  @override
  String get stripFieldEntity => 'مرتبط بـ';

  @override
  String get stripFieldName => 'الاسم';

  @override
  String get stripFieldTitle => 'العنوان';

  @override
  String get stripFieldCategory => 'الفئة';

  @override
  String get stripFieldPeriod => 'الفترة';

  @override
  String get stripFieldNextCharge => 'الخصم التالي';

  @override
  String get stripFieldPattern => 'كلمات الملاحظة';

  @override
  String get stripFieldType => 'النوع';

  @override
  String get stripFieldQuantity => 'الكمية';

  @override
  String get stripFieldAmountTold => 'المبلغ الذي ذكرته';

  @override
  String get stripFieldRole => 'المبلغ هو';

  @override
  String get stripFieldThing => 'الغرض';

  @override
  String get stripFieldThingKind => 'نوع الغرض';

  @override
  String get stripFieldBoughtOn => 'تاريخ الشراء';

  @override
  String get stripFieldWarranty => 'الضمان حتى';

  @override
  String get stripFieldReminder => 'التذكير';

  @override
  String get stripFieldDue => 'الموعد';

  @override
  String get stripFieldKm => 'عند الكيلومترات';

  @override
  String get stripFieldCadence => 'كم مرة';

  @override
  String get stripFieldTarget => 'الهدف';

  @override
  String get stripFieldUnit => 'الوحدة';

  @override
  String get stripFieldMinutes => 'الدقائق';

  @override
  String get stripFieldFoods => 'الأطعمة';

  @override
  String get stripFieldCalories => 'السعرات';

  @override
  String get stripFieldGrams => 'الغرامات';

  @override
  String get stripFieldMeal => 'الوجبة';

  @override
  String get stripFieldMetric => 'القياس';

  @override
  String get stripFieldLower => 'القيمة الدنيا';

  @override
  String get stripFieldUpper => 'القيمة العليا';

  @override
  String get stripFieldActivity => 'النشاط';

  @override
  String get stripFieldState => 'الحالة';

  @override
  String get stripFieldCloses => 'تنهي المهمة';

  @override
  String get stripFieldRoutine => 'الروتين';

  @override
  String get stripFieldDays => 'الأيام';

  @override
  String get stripFieldHorizon => 'المدى';

  @override
  String get stripFieldPlan => 'الخطة';

  @override
  String get stripFieldPercent => 'التقدم';

  @override
  String get stripFieldText => 'النص';

  @override
  String get stripFieldPreview => 'المعاينة';

  @override
  String get stripFieldCourse => 'الدورة أو الكتاب';

  @override
  String get stripFieldOther => 'التفصيل';

  @override
  String get stripEntityNone => 'لا شيء منها';

  @override
  String get stripEntityChoose =>
      'عدة إدخالات لديك تحمل هذا الاسم. اختر واحدًا أو لا شيء منها.';

  @override
  String get stripValueUnreadable => 'غير واضح';

  @override
  String get stripPeriodQuarterly => 'كل ثلاثة أشهر';

  @override
  String get stripPortfolioTypeStock => 'سهم';

  @override
  String get stripPortfolioTypeCrypto => 'عملة مشفرة';

  @override
  String get stripPortfolioTypeGold => 'ذهب';

  @override
  String get stripPortfolioRoleUnit => 'سعر الواحدة';

  @override
  String get stripPortfolioRoleTotal => 'إجمالي المدفوع';

  @override
  String get stripPortfolioRoleValue => 'القيمة الحالية كما ذكرتها';

  @override
  String stripProblemAsked(String field) {
    return 'لم يُذكر الحقل «$field» بعد. انقر عليه لإدخاله.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field ليس يومًا. اختر يومًا.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field بعد اليوم. اختر اليوم أو يومًا سابقًا.';
  }

  @override
  String stripProblemPast(String field) {
    return 'يجب أن يكون $field بعد اليوم.';
  }

  @override
  String stripProblemTooLong(String field) {
    return 'الحقل «$field» طويل جدًا. اجعله أقصر.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return 'يجب أن تكون قيمة «$field» أكبر من صفر.';
  }

  @override
  String stripProblemRange(String field) {
    return 'الحقل «$field» خارج القيم التي يمكن حفظها. تحقق منه.';
  }

  @override
  String get stripProblemMoodRange => 'المزاج رقم صحيح من 1 إلى 5.';

  @override
  String stripProblemUnit(String field) {
    return 'وحدة $field غير مناسبة. تحقق منها.';
  }

  @override
  String stripProblemChoose(String field) {
    return 'اختر $field.';
  }

  @override
  String stripProblemNoSource(String field) {
    return 'لم يُعثر على $field في كلماتك. تحقق منه.';
  }

  @override
  String get stripProblemPressureOrder =>
      'يجب أن تكون القيمة الدنيا أقل من العليا.';

  @override
  String get stripAlreadySavedThatDay =>
      'لديك بالفعل إدخال مثل هذا في ذلك اليوم.';

  @override
  String get storyFinanceRuleExists =>
      'لديك هذه القاعدة بالفعل. لن تتم إضافة شيء جديد.';

  @override
  String storyAssetThingExists(String name) {
    return '$name موجود بالفعل بين أغراضك. يبقى كما هو؛ لن يُنشأ ثانٍ.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value د';
  }

  @override
  String stripUnitHours(String value) {
    return '$value س';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString خطوة',
      many: '$countString خطوة',
      few: '$countString خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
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
      other: '$countString كوب',
      many: '$countString كوبًا',
      few: '$countString أكواب',
      two: 'كوبان',
      one: 'كوب واحد',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value من 5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value نبضة/دقيقة';
  }

  @override
  String stripUnitPercent(String value) {
    return '$value٪';
  }

  @override
  String stripUnitShares(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString وحدة',
      many: '$countString وحدة',
      few: '$countString وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => 'شخص';

  @override
  String get stripEntityKindAccount => 'حساب';

  @override
  String get stripEntityKindPlace => 'مكان';

  @override
  String get stripEntityKindThing => 'غرض';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'يُحتفظ بهذا الاشتراك بعملة $currency. لا يُجرى تغيير بعملة أخرى ولا يُحوَّل شيء.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name محفوظ كنوع آخر من الأصول. لا يتغيّر النوع؛ لم يُحفظ شيء.';
  }

  @override
  String get stripCurrencyKept =>
      'يُحتفظ بهذا بعملة أخرى. لا يُجرى تغيير بعملة أخرى ولا يُحوَّل شيء.';

  @override
  String get storyFinanceRuleNoMovements =>
      'لا يمكن قراءة حركاتك هنا، لذا لا توجد معاينة لهذه القاعدة. لا يُحفظ شيء.';

  @override
  String get stripSourceBank => 'كشف حسابك البنكي';

  @override
  String get stripSourceFile => 'ملف استوردته';

  @override
  String get searchWordOther => 'أخرى';

  @override
  String get searchWordAssetStock => 'أسهم';

  @override
  String get searchWordAssetCrypto => 'عملات مشفرة';

  @override
  String get searchWordAssetGold => 'ذهب';

  @override
  String get searchWordAssetCash => 'نقد';

  @override
  String get searchWordBiweekly => 'كل أسبوعين';

  @override
  String get searchWordQuarterly => 'كل ثلاثة أشهر';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => 'متوقف مؤقتًا';

  @override
  String get searchWordStopped => 'متروك';

  @override
  String get searchWordCompleted => 'مكتمل';

  @override
  String get searchWordStudy => 'دراسة';

  @override
  String get meaningConsentTitle => 'البحث بالمعنى عبر خدمة خارجية';

  @override
  String meaningConsentBody(String recipient, String country) {
    return 'للعثور على سجلاتك بحسب معناها وليس بكلماتها فقط، يرسل LifeOS إلى $recipient (بلد المعالجة: $country): نص السجلات والمعلومات المحفوظة في الذاكرة التي يُسمح للبحث بقراءتها (فقط المجالات التي فعّلتها)، والكلمات التي تبحث عنها، ورمزًا لحسابك (لا اسمك ولا بريدك). تحوّل الخدمة النصوص إلى أرقام وتعيدها. لا يُرسل أي شيء قبل موافقتك هنا.';
  }

  @override
  String get meaningConsentHealth =>
      'قد تحتوي هذه النصوص على معلومات صحية. بموافقتك تمنح موافقتك الصريحة على هذا النقل. هذه الموافقة منفصلة عن كل الأذونات الأخرى، والرفض لا يغيّر أي شيء آخر.';

  @override
  String meaningConsentRetention(String recipient) {
    return 'تستخدم $recipient النصوص فقط لصنع هذه الأرقام ولا لشيء آخر. لا تحتفظ بها أطول مما يلزم للرد، وتحذف كل ما تحتفظ به لحسابك خلال 30 يومًا على الأكثر من سحب موافقتك. على هذا الهاتف تُحفظ الأرقام فقط أثناء عمل التطبيق.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return 'يمكنك سحب موافقتك في أي وقت. عندها يستخدم البحث الكلمات فقط، وتُحذف الأرقام من هذا الهاتف، ويُطلب من $recipient حذف ما تحتفظ به لحسابك.';
  }

  @override
  String get meaningConsentOn => 'مسموح';

  @override
  String get meaningConsentOff => 'غير مسموح';

  @override
  String get meaningConsentGrant => 'أوافق';

  @override
  String get meaningConsentWithdraw => 'سحب الموافقة';

  @override
  String get meaningConsentFailed => 'تعذّر الحفظ. اختيارك كما كان.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return 'سُحبت الموافقة. لم تؤكد $recipient الحذف بعد؛ يطلب LifeOS ذلك مرة أخرى كلما فتحت هذه الصفحة.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return 'هل تُعطى القيمة $value أيضًا للسجلات الأخرى التي فيها الكلمات «$words»؟';
  }

  @override
  String get correctionLearnOnce => 'هذه المرة فقط';

  @override
  String get correctionLearnAlways => 'دائمًا';

  @override
  String get correctionLearnPreviewTitle => 'قبل أن يتغير أي شيء';

  @override
  String get correctionLearnPreviewSub =>
      'هذه السجلات المحفوظة فيها الكلمات نفسها. أزل العلامة عن السجلات التي تبقى كما هي. يمكن التراجع عن كل تغيير وحده في السجل.';

  @override
  String get correctionLearnPreviewNone =>
      'لن يتغير أي سجل محفوظ آخر. القاعدة تسري على ما ترويه من الآن.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return 'الآن: $from · الجديد: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return 'توجد قاعدة للكلمات نفسها تعطي $value. اسحبها أولًا.';
  }

  @override
  String get correctionLearnTakeBackOld => 'اسحب تلك القاعدة';

  @override
  String get correctionLearnApply => 'احتفظ بالقاعدة';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'تم الاحتفاظ بالقاعدة. تغيّر: $changed · بقي كما كان: $left';
  }

  @override
  String get correctionLearnNotKept =>
      'لم يتم الاحتفاظ بالقاعدة. لم يتغير شيء.';

  @override
  String get correctionRulesTitle => 'ما تعلّمناه من تصحيحاتك';

  @override
  String get correctionRulesEmpty =>
      'لا توجد قواعد بعد. بعد أي تصحيح يمكنك اختيار «دائمًا».';

  @override
  String correctionRulesRule(String words, String value) {
    return '«$words»: $value';
  }

  @override
  String get correctionRulesWithdrawn => 'مسحوبة';

  @override
  String get correctionRulesWithdraw => 'اسحب';

  @override
  String get correctionRulesWithdrawAsk =>
      'هل تسحب هذه القاعدة؟ لن تغيّر شيئًا من الآن.';

  @override
  String get correctionRulesWithdrawUndo => 'اسحبها وتراجع عن تغييراتها';

  @override
  String get correctionRulesWithdrawKeep => 'اسحبها وأبقِ تغييراتها';

  @override
  String get correctionRulesErase => 'احذف';

  @override
  String get correctionRulesEraseAsk =>
      'هل تحذف هذه القاعدة من الهاتف؟ ما غيّرته يبقى كما هو.';

  @override
  String correctionRulesLeft(int count) {
    return 'تغيّر مرة أخرى منذ ذلك الحين وبقي كما هو: $count';
  }

  @override
  String get correctionLearnWords =>
      'تسري القاعدة على السجلات التي فيها كل هذه الكلمات (اضغط على كلمة لاستبعادها):';

  @override
  String get countryNameAT => 'النمسا';

  @override
  String get countryNameBE => 'بلجيكا';

  @override
  String get countryNameBG => 'بلغاريا';

  @override
  String get countryNameHR => 'كرواتيا';

  @override
  String get countryNameCY => 'قبرص';

  @override
  String get countryNameCZ => 'التشيك';

  @override
  String get countryNameDK => 'الدنمارك';

  @override
  String get countryNameEE => 'إستونيا';

  @override
  String get countryNameFI => 'فنلندا';

  @override
  String get countryNameFR => 'فرنسا';

  @override
  String get countryNameDE => 'ألمانيا';

  @override
  String get countryNameGR => 'اليونان';

  @override
  String get countryNameHU => 'المجر';

  @override
  String get countryNameIE => 'أيرلندا';

  @override
  String get countryNameIT => 'إيطاليا';

  @override
  String get countryNameLV => 'لاتفيا';

  @override
  String get countryNameLT => 'ليتوانيا';

  @override
  String get countryNameLU => 'لوكسمبورغ';

  @override
  String get countryNameMT => 'مالطا';

  @override
  String get countryNameNL => 'هولندا';

  @override
  String get countryNamePL => 'بولندا';

  @override
  String get countryNamePT => 'البرتغال';

  @override
  String get countryNameRO => 'رومانيا';

  @override
  String get countryNameSK => 'سلوفاكيا';

  @override
  String get countryNameSI => 'سلوفينيا';

  @override
  String get countryNameES => 'إسبانيا';

  @override
  String get countryNameSE => 'السويد';

  @override
  String get countryNameUS => 'الولايات المتحدة';

  @override
  String get countryNameGB => 'المملكة المتحدة';

  @override
  String get countryNameBR => 'البرازيل';

  @override
  String get countryNameJP => 'اليابان';

  @override
  String get countryNameKR => 'كوريا الجنوبية';

  @override
  String get countryNameTR => 'تركيا';

  @override
  String get healthReadTypes => 'ما يُقرأ';

  @override
  String get healthTypeSleep => 'النوم';

  @override
  String get healthTypeWorkout => 'التمارين';

  @override
  String get healthTypeSteps => 'الخطوات';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $count يوم',
      many: 'آخر $count يومًا',
      few: 'آخر $count أيام',
      two: 'آخر يومين',
      one: 'آخر يوم',
      zero: 'آخر $count يوم',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return 'سيُقرأ: $what، $period.';
  }

  @override
  String get healthReadNothing => 'اختر نوعًا واحدًا على الأقل.';

  @override
  String get healthPausedNote =>
      'متوقف مؤقتًا: لا يُقرأ شيء حتى تختار اقرأ الآن.';

  @override
  String get healthReadCancelled => 'أُلغيت القراءة. لم يُحفظ منها شيء.';

  @override
  String get healthForgetTitle => 'هل تنسى هذا المصدر؟';

  @override
  String get healthForgetStays => 'يبقى: السجلات التي حفظتها من قبل.';

  @override
  String get healthForgetGoes =>
      'يذهب: الاتصال وعلاماته واختيارك للأنواع والمدة وما قرأته هذه الشاشة ولم يُحفظ.';

  @override
  String get healthForgetSystem =>
      'الإذن الذي منحته في النظام لا يُسحب إلا من إعدادات النظام.';

  @override
  String chatEntryFrom(String area) {
    return 'من $area';
  }

  @override
  String get chatEntryHide => 'إخفاء';

  @override
  String get chatEntryExampleHealth =>
      'مثلًا: نمت 7 ساعات، شربت لترين من الماء';

  @override
  String get chatEntryExampleFinance => 'مثلًا: صرفت 40 على الغداء';

  @override
  String get chatEntryExampleEducation => 'مثلًا: درست الإنجليزية 30 دقيقة';

  @override
  String get chatEntryExampleLife => 'مثلًا: ركضت صباحًا، أتصل بأمي يوم الجمعة';

  @override
  String get chatEntryExampleVehicle =>
      'مثلًا: صيانة السيارة اليوم عند 45,000 كم';

  @override
  String get rk1WroteDown => 'لقد كتبته';

  @override
  String get rk1Field => 'رمز الاسترداد';

  @override
  String get rk1Check => 'تحقّق من الرمز';

  @override
  String get rk1ShowAgain => 'اعرض الرمز مرة أخرى';

  @override
  String get rk1Hidden => 'يكون الرمز مخفيًا ما دام LifeOS في الخلفية.';

  @override
  String get rk1NotWritten =>
      'لم يُحفظ الرمز الجديد. حاول مرة أخرى؛ وإلى أن يُحفظ، احتفظ بأي رمز كان لديك من قبل.';

  @override
  String get syncKeysRowTitle => 'مفاتيح المزامنة المشفّرة';

  @override
  String get syncKeysRowSub => 'رمز الاسترداد، هواتفك، طريق العودة';

  @override
  String get syncKeysTitle => 'المزامنة المشفّرة';

  @override
  String get syncKeysSignedOut =>
      'المزامنة المشفّرة غير مفعّلة لهذا الحساب على هذا الهاتف.';

  @override
  String get syncKeysStartRowSub =>
      'غير مفعّلة على هذا الهاتف. يمكنك بدؤها من هنا';

  @override
  String get syncKeysStartsWithCode =>
      'المزامنة المشفّرة غير مفعّلة على هذا الهاتف. تبدأ هنا تلقائيًا بمجرد أن تنشئ رمز الاسترداد. ما تتم مزامنته يغادر هذا الهاتف مشفّرًا.';

  @override
  String get syncKeysStartsWithPairing =>
      'المزامنة المشفّرة غير مفعّلة على هذا الهاتف. تبدأ هنا تلقائيًا بمجرد الموافقة على هذا الهاتف أو عندما يفتح رمز الاسترداد بياناتك.';

  @override
  String get syncKeysSignInAgain =>
      'لأمانك، سجّل الدخول إلى حسابك مرة أخرى، ثم حاول مجددًا.';

  @override
  String get syncKeysFailed => 'لم ينجح ذلك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get syncKeysTryAgain => 'حاول مرة أخرى';

  @override
  String get syncKeysCancel => 'إلغاء';

  @override
  String get syncKeysCodeNoMatch =>
      'هذا الرمز لا يفتح البيانات المتزامنة لهذا الحساب. تحقّق منه وحاول مرة أخرى.';

  @override
  String get syncKeysSignInNeeded =>
      'على هاتف جديد، تسجّل الدخول أولًا إلى هذا الحساب، ثم تُدخل الرمز. الرمز وحده لا يكفي.';

  @override
  String get syncKeysSignInApple =>
      'هذا الحساب ليس له كلمة مرور: يُسجَّل الدخول إليه عبر Apple. على هاتف جديد، تسجّل الدخول أولًا بحساب Apple نفسه، ثم تُدخل الرمز.';

  @override
  String get syncKeysSignInGoogle =>
      'هذا الحساب ليس له كلمة مرور: يُسجَّل الدخول إليه عبر Google. على هاتف جديد، تسجّل الدخول أولًا بحساب Google نفسه، ثم تُدخل الرمز.';

  @override
  String syncKeysStartedOver(String date) {
    return 'بدأت مزامنتك المشفّرة من الصفر في $date. ما تمت مزامنته قبل ذلك لا يُفتح على الهواتف التي أُعدّت منذ ذلك الحين.';
  }

  @override
  String get syncKeysOwed =>
      'تغيّرت مفاتيحك. أنشئ رمز استرداد جديدًا الآن، حتى تتمكن دائمًا من العودة إلى بياناتك.';

  @override
  String get syncKeysNoCode =>
      'ليس لديك رمز استرداد بعد. أنشئ واحدًا الآن، حتى تتمكن من فتح بياناتك على هاتف جديد.';

  @override
  String get syncKeysReady =>
      'هذا الهاتف يزامن بشكل مشفّر. لا يستطيع فتح بياناتك إلا هواتفك، أو رمز الاسترداد الخاص بك مع حسابك.';

  @override
  String get syncKeysNewCode => 'أنشئ رمز استرداد جديدًا';

  @override
  String get syncKeysAddPhone => 'أضف هاتفًا';

  @override
  String get syncKeysCodeSeen => 'ربما رأى أحدٌ رمزي';

  @override
  String get syncKeysRemoveOthers => 'أزل كل الهواتف الأخرى';

  @override
  String get syncKeysRemoveOthersBody =>
      'تتوقف كل هواتفك الأخرى عن المزامنة ولا يمكنها قراءة ما تضيفه من الآن فصاعدًا. ما لديها بالفعل يبقى عليها. قد يُطلب منك تسجيل الدخول مرة أخرى، وبعد ذلك تنشئ رمز استرداد جديدًا.';

  @override
  String get syncKeysRemoveOthersYes => 'أزلها';

  @override
  String get syncKeysOlderStays =>
      'ما تمت مزامنته قبل هذه الخطوة لا يزال يُفتح على هواتفك التي كان عليها، وبرمز الاسترداد الجديد.';

  @override
  String get syncKeysPairThis => 'وافق على هذا الهاتف من هاتفي الآخر';

  @override
  String get syncKeysEnterCode => 'أدخل رمز الاسترداد';

  @override
  String get syncKeysEnterCodeBody =>
      'اكتب رمز الاسترداد الذي دوّنته. يتم التحقق منه قبل حفظ أي شيء على هذا الهاتف.';

  @override
  String get syncKeysOpen => 'افتح بياناتي';

  @override
  String get syncKeysOpened =>
      'بياناتك المتزامنة تُفتح على هذا الهاتف من جديد.';

  @override
  String get syncKeysOpenedOlder =>
      'فتح رمزك جزءًا من بياناتك: ما تمت مزامنته قبل أن تتغير مفاتيحك بعد إنشاء هذا الرمز. أما الباقي، فوافق على هذا الهاتف من هاتف آخر من هواتفك. وإن لم يكن لديك هاتف آخر، فارجع لترى الطرق الأخرى.';

  @override
  String get syncKeysTakeBack => 'استعد حسابي';

  @override
  String get syncKeysTakeBackBody =>
      'يحمل هذا الهاتف مفاتيحك من قبل البدء من الصفر. عند الاستعادة تصبح مفاتيح حسابك من جديد. تتوقف كل هواتفك الأخرى عن المزامنة حتى توافق عليها مرة أخرى، وما زامنته منذ ذلك الحين الهواتف التي أُعدّت بعد البدء من الصفر لا يُفتح هنا. قد يُطلب منك تسجيل الدخول مرة أخرى، وبعد ذلك تنشئ رمز استرداد جديدًا.';

  @override
  String get syncKeysTakeBackNo =>
      'لا يستطيع هذا الهاتف استعادة حسابك. استخدم هاتفًا آخر من هواتفك كان يزامن من قبل، أو رمز الاسترداد الخاص بك.';

  @override
  String get syncKeysStartOver => 'ابدأ من الصفر';

  @override
  String get syncKeysStartOverFirst =>
      'هل لا يزال لديك رمز الاسترداد، أو هاتف آخر عليه بياناتك؟ جرّب ذلك أولًا؛ فقد يفتح بياناتك من دون البدء من الصفر.';

  @override
  String get syncKeysStartOverBody =>
      'إذا بدأت من الصفر، يبقى كل ما تمت مزامنته حتى الآن مقفلًا: لا يمكن فتحه على هذا الهاتف، ولا يستطيع أحد فتحه لك، ولا حتى نحن. تبقى البيانات الموجودة على هذا الهاتف. تتوقف هواتفك الأخرى عن المزامنة حتى توافق عليها مرة أخرى.';

  @override
  String get syncKeysStartOverAgree =>
      'أفهم أن بياناتي المتزامنة من قبل لا يمكن فتحها هنا.';

  @override
  String get syncKeysStartedOverDone =>
      'بدأت المزامنة من الصفر. أنشئ رمز استرداد جديدًا الآن.';

  @override
  String get syncKeysSetAside => 'استخدم مفتاح حسابي';

  @override
  String get syncKeysSetAsideBody =>
      'يُوضع مفتاح هذا الهاتف جانبًا، ولا يُحذف. ثم وافق على هذا الهاتف من هاتف آخر من هواتفك، أو أدخل رمز الاسترداد الخاص بك.';

  @override
  String get syncKeysPairWaiting =>
      'على هاتف يزامن بالفعل، افتح الإعدادات، ثم مفاتيح المزامنة المشفّرة، ثم أضف هاتفًا. أبقِ هذه الشاشة مفتوحة.';

  @override
  String get syncKeysPairCompare =>
      'يعرض هاتفك الآخر الآن رمزًا. وافق هناك فقط إذا كان مطابقًا لهذا الرمز:';

  @override
  String get syncKeysPaired => 'هذا الهاتف يفتح الآن بياناتك المتزامنة.';

  @override
  String get syncKeysAddWaiting =>
      'في انتظار الهاتف الجديد. أبقِ هذه الشاشة مفتوحة.';

  @override
  String get syncKeysAddNone =>
      'لا يطلب أي هاتف الآن. على الهاتف الجديد، سجّل الدخول واختر “وافق على هذا الهاتف من هاتفي الآخر”.';

  @override
  String get syncKeysAddWho =>
      'تطلب هذه الهواتف فتح بياناتك المتزامنة. اختر واحدًا فقط إذا كنت أنت من طلب ذلك للتو، على هاتف تمسكه بيدك:';

  @override
  String get syncKeysLookAgain => 'انظر مرة أخرى';

  @override
  String get syncKeysSameCode => 'الرمز نفسه، أضف هذا الهاتف';

  @override
  String get syncKeysNotSame => 'الرمزان مختلفان';

  @override
  String get syncKeysAdded => 'أُضيف الهاتف الجديد. يزامن من الآن فصاعدًا.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return 'يطلب “$device” فتح بياناتك المتزامنة. وافق فقط إذا كنت أنت من طلب ذلك للتو، على هاتف تمسكه بيدك، وكان يعرض الرمز نفسه: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      'إذا لم تكن أنت، فغيّر كلمة المرور ولا توافق على أي هاتف لا تعرفه.';

  @override
  String get syncKeysNotYouApple =>
      'إذا لم تكن أنت، فأمّن حسابك في Apple، مثلًا بكلمة مرور جديدة هناك، ولا توافق على أي هاتف لا تعرفه.';

  @override
  String get syncKeysNotYouGoogle =>
      'إذا لم تكن أنت، فأمّن حسابك في Google، مثلًا بكلمة مرور جديدة هناك، ولا توافق على أي هاتف لا تعرفه.';

  @override
  String get syncKeysNotYouOther =>
      'إذا لم تكن أنت، فأمّن الطريقة التي تسجّل بها الدخول ولا توافق على أي هاتف لا تعرفه.';

  @override
  String get syncKeysStartOverNotNeeded =>
      'هذا الهاتف يفتح بياناتك المتزامنة بالفعل. لا حاجة إلى البدء من الصفر.';

  @override
  String get syncKeysStartOverNothing =>
      'لا توجد بعد مزامنة مشفّرة للبدء فيها من الصفر.';

  @override
  String get syncKeysStartOverRaced =>
      'غيّر هاتف آخر مفاتيحك في اللحظة نفسها. لم يتغير شيء هنا. ارجع وانظر مرة أخرى.';

  @override
  String get syncKeysStartOverOlderBody =>
      'لا يزال هذا الهاتف يفتح ما تمت مزامنته أثناء استخدامه. إذا بدأت من الصفر، يبقى مقفلًا ما زامنته هواتفك الأخرى بعد أن توقف هذا الهاتف عن المزامنة: لا يمكن فتحه على هذا الهاتف، ولا يستطيع أحد فتحه لك، ولا حتى نحن. تتوقف هواتفك الأخرى عن المزامنة حتى توافق عليها مرة أخرى.';

  @override
  String get syncKeysStartOverOlderAgree =>
      'أفهم أن البيانات التي زامنتها هواتفي الأخرى لاحقًا لا يمكن فتحها هنا.';

  @override
  String get syncKeysPairDiffer =>
      'إذا لم يكن الرمزان متطابقين، فلا توافق على أي شيء على الهاتف الآخر وابدأ هنا من جديد.';

  @override
  String get syncKeysStartAgain => 'ابدأ من جديد';

  @override
  String get syncKeysNotSameNext =>
      'على الهاتف الجديد، اضغط “ابدأ من جديد”، ثم اختره هنا مرة أخرى.';

  @override
  String get syncKeysChanged =>
      'تغيّر حسابك أو هذا الهاتف في هذه الأثناء. انظر مرة أخرى قبل أن تحاول مجددًا.';

  @override
  String get searchClearTooltip => 'مسح البحث';

  @override
  String get zReportPhotoRemove => 'إزالة الصورة';

  @override
  String get healthReadNoneHere =>
      'لا يستطيع هذا الهاتف تقديم أي من أنواع الصحة هذه.';

  @override
  String get startSimpleIntro =>
      'ابدأ بالحديث عن يومك في المحادثة. سيظهر هنا المزيد كلما استخدمت التطبيق.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيظهر هنا $count مجال آخر عند استخدامها',
      many: 'سيظهر هنا $count مجالًا آخر عند استخدامها',
      few: 'ستظهر هنا $count مجالات أخرى عند استخدامها',
      two: 'سيظهر هنا مجالان آخران عند استخدامهما',
      one: 'سيظهر هنا مجال آخر عند استخدامه',
      zero: 'لا توجد مجالات أخرى',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'عرض شاشة البداية الكاملة';

  @override
  String get startShowSimple => 'استخدام شاشة بداية أبسط';

  @override
  String get correctionValueGone => 'سجل لم يعد موجودًا';

  @override
  String get ritualTitleMorning => 'صباحك';

  @override
  String get ritualTitleEvening => 'مساؤك';

  @override
  String get ritualCardStart => 'بعض الأسئلة القصيرة، سؤال لكل مجال تستخدمه.';

  @override
  String get ritualCardContinue => 'تابع من حيث توقفت.';

  @override
  String get ritualQuestionSleep => 'كيف كان نومك؟';

  @override
  String get ritualQuestionIntention => 'ما الأهم بالنسبة إليك اليوم؟';

  @override
  String get ritualQuestionMood => 'كيف تشعر هذا المساء؟';

  @override
  String get ritualQuestionSpend => 'هل هناك إنفاق أو دفع؟';

  @override
  String get ritualQuestionLearn => 'هل تعلمت شيئًا أو تريد تعلم شيء؟';

  @override
  String get ritualQuestionDone => 'ماذا أنجزت اليوم؟';

  @override
  String get ritualQuestionVehicle =>
      'هل هناك شيء يخص مركبتك، مثل الوقود أو الصيانة؟';

  @override
  String get ritualQuestionOpen => 'هل هناك ما تريد تدوينه؟';

  @override
  String ritualStep(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String get ritualAnswerHint => 'إجابتك';

  @override
  String get ritualSend => 'إرسال';

  @override
  String get ritualSkip => 'تخطٍّ';

  @override
  String get ritualNotToday => 'ليس اليوم';

  @override
  String get ritualDoneMorning => 'هذا كل شيء لهذا الصباح.';

  @override
  String get ritualDoneEvening => 'هذا كل شيء لهذا المساء.';

  @override
  String get ritualNothingTaken =>
      'لا يوجد هنا ما يُحفظ. يمكنك قوله في المحادثة في أي وقت.';

  @override
  String get ritualSettled => 'لا يوجد ما يُسأل الآن.';

  @override
  String get ritualSkipped => 'حسنًا. إلى المرة القادمة.';

  @override
  String get ritualIsOff => 'أسئلة الصباح والمساء متوقفة.';

  @override
  String get ritualEnded =>
      'فُتحت هذه الأسئلة منذ مدة، لذا لم تعد تقبل إجابات.';

  @override
  String get ritualOtherAccount =>
      'حساب آخر مسجل الدخول الآن، لذا لا يُحفظ شيء هنا.';

  @override
  String ritualDayNote(String day) {
    return 'تُسجَّل هذه الإجابات في يوم $day.';
  }

  @override
  String get ritualTurnOff => 'إيقاف';

  @override
  String get ritualTurnOn => 'تشغيل';

  @override
  String get ritualOffSaid =>
      'أسئلة الصباح والمساء متوقفة. يمكنك تشغيلها من الإعدادات.';

  @override
  String get ritualChoiceNotKept => 'تعذّر حفظ هذا الاختيار. حاول مرة أخرى.';

  @override
  String get ritualBackToToday => 'العودة إلى اليوم';

  @override
  String get ritualSettingsTitle => 'أسئلة الصباح والمساء';

  @override
  String get ritualSettingsSub =>
      'بعض الأسئلة القصيرة في اليوم صباحًا ومساءً. التخطي مقبول دائمًا.';

  @override
  String get settingsNoticesTitle => 'الإشعارات';

  @override
  String get settingsNoticesSub =>
      'التذكيرات التي تضبطها تصل في وقتها. ومن تلقاء نفسه يكتب LifeOS ثلاث مرات في الأسبوع على الأكثر، وليس ليلًا. عند الإيقاف لا يصل شيء.';

  @override
  String get settingsNoticesBlocked =>
      'هاتفك لا يسمح بإشعارات LifeOS. يمكنك تغيير ذلك من إعدادات الهاتف.';

  @override
  String get startShowRiver => 'عرض نهر اليوم';

  @override
  String get healthNeedsSignIn =>
      'سجّل الدخول أولًا. إذن البيانات الصحية مرتبط بحسابك، ومن دون حساب لا يُطلب شيء ولا يُقرأ شيء.';

  @override
  String healthNeedsPermission(String source) {
    return 'اسمح أولًا بالبيانات الصحية في LifeOS. بعد ذلك يسألك $source عمّا يمكن قراءته.';
  }

  @override
  String healthStoreNotHere(String source) {
    return 'لا يعمل $source على هذا الهاتف. لا يزال بإمكانك إخبار LifeOS عن نومك وتمارينك.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source غير مثبّت أو يحتاج إلى تحديث. افعل ذلك أولًا ثم حاول مرة أخرى.';
  }

  @override
  String get healthStoreGet => 'افتح المتجر';

  @override
  String healthSheetFailed(String source) {
    return 'لم تُفتح شاشة أذونات $source. لم يُقرأ شيء.';
  }

  @override
  String get importPickerFailed =>
      'تعذّر فتح نافذة الملفات أو الملف. لم يتغيّر شيء. حاول مرة أخرى أو اختر ملفًا آخر.';

  @override
  String get confirmSwitchTitle => 'السؤال قبل الحفظ';

  @override
  String get confirmSwitchSub =>
      'عند الإيقاف، يُحفظ فورًا كل مصروف جديد وواضح تكتبه في الدردشة، مع علامة «تم الحفظ دون سؤال»، ويمكنك التراجع عنه. وكل ما عداه يبقى السؤال عنه.';

  @override
  String get confirmSwitchCardOff => 'حفظ المصروفات الواضحة دون سؤال';

  @override
  String get confirmSwitchCardOn => 'العودة إلى السؤال قبل الحفظ';

  @override
  String get confirmSwitchSaidOff =>
      'من الآن أحفظ المصروف الجديد الواضح دون سؤال. يمكنك التراجع عنه، وأستمر في السؤال عن كل ما عداه. للعودة اكتب «اسأل قبل الحفظ».';

  @override
  String get confirmSwitchSaidOn => 'أسأل قبل الحفظ.';

  @override
  String get openChoiceTitle => 'هناك خيار ينتظر';

  @override
  String openChoiceLastCommon(String value) {
    return 'آخر قيمة مشتركة: $value';
  }

  @override
  String get openChoiceNoCommon => 'لا توجد قيمة مشتركة بعد';

  @override
  String get openChoiceKeepBoth => 'الاحتفاظ بالاثنين';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'السجلات التي تنتظر خيارًا: $_temp0؛ يستخدم المجموع آخر قيمة مشتركة';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      many: '$count',
      few: '$count',
      two: '$count',
      one: '$count',
      zero: '$count',
    );
    return 'السجلات غير المحسوبة في المجموع: $_temp0، لعدم وجود قيمة مشتركة';
  }

  @override
  String get recordFieldDirection => 'الاتجاه';

  @override
  String get recordFieldTxType => 'نوع المعاملة';

  @override
  String get recordFieldAvgPrice => 'متوسط السعر';

  @override
  String get recordFieldOdometerKm => 'عداد المسافة (كم)';

  @override
  String get recordFieldEnergyKwh => 'الطاقة (كيلوواط ساعة)';

  @override
  String get recordFieldSets => 'المجموعات';

  @override
  String get recordFieldReps => 'التكرارات';

  @override
  String get recordFieldAvgHeartRate => 'متوسط النبض';

  @override
  String get recordFieldMaxHeartRate => 'أعلى نبض';

  @override
  String get recordFieldHrZoneMinutes => 'دقائق مناطق النبض';

  @override
  String get recordFieldDistanceKm => 'المسافة (كم)';

  @override
  String get recordFieldZoneMinutes => 'دقائق المناطق';

  @override
  String get recordFieldSodiumMg => 'الصوديوم (ملغ)';

  @override
  String get recordFieldPotassiumMg => 'البوتاسيوم (ملغ)';

  @override
  String get recordFieldMagnesiumMg => 'المغنيسيوم (ملغ)';

  @override
  String get recordFieldOmega3G => 'أوميغا 3 (غ)';

  @override
  String get recordFieldIronMg => 'الحديد (ملغ)';

  @override
  String get recordFieldVitB12Mcg => 'فيتامين ب12 (ميكروغرام)';

  @override
  String get recordFieldVitDIu => 'فيتامين د (وحدة دولية)';

  @override
  String get recordFieldZincMg => 'الزنك (ملغ)';

  @override
  String get recordFieldGlycemicLoad => 'الحمل الجلايسيمي';

  @override
  String get recordFieldPortionGrams => 'الحصة (غ)';

  @override
  String get recordFieldLeftArmCm => 'الذراع اليسرى (سم)';

  @override
  String get recordFieldRightArmCm => 'الذراع اليمنى (سم)';

  @override
  String get recordFieldLeftThighCm => 'الفخذ الأيسر (سم)';

  @override
  String get recordFieldRightThighCm => 'الفخذ الأيمن (سم)';

  @override
  String get recordFieldLeftCalfCm => 'الساق اليسرى (سم)';

  @override
  String get recordFieldRightCalfCm => 'الساق اليمنى (سم)';

  @override
  String get recordFieldShouldersCm => 'الكتفان (سم)';

  @override
  String get recordFieldLabName => 'المختبر';

  @override
  String get recordFieldBurnoutScore => 'درجة الإرهاق';

  @override
  String get recordFieldMentalClarity => 'صفاء الذهن';

  @override
  String get recordFieldDeepWorkHours => 'العمل العميق (ساعات)';

  @override
  String get recordFieldBreathworkMinutes => 'تمارين التنفس (دقيقة)';

  @override
  String get recordFieldIntakeTiming => 'وقت التناول';

  @override
  String get recordFieldScheduledTimes => 'الأوقات المحددة';

  @override
  String get recordFieldIsCyclic => 'يؤخذ على دورات';

  @override
  String get recordFieldCycleDaysOn => 'أيام التناول';

  @override
  String get recordFieldCycleDaysOff => 'أيام التوقف';

  @override
  String get recordFieldScheduledTime => 'الوقت المحدد';

  @override
  String get recordFieldIsTaken => 'تم التناول';

  @override
  String get recordFieldCompletedDaysJson => 'الأيام المكتملة';

  @override
  String get recordFieldScore => 'الدرجة';
}
