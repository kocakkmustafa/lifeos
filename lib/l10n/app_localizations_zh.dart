// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => '隐私提示';

  @override
  String get pendingWithdrawalBannerClosed => '为了你的安全，部分权限已关闭。';

  @override
  String get pendingWithdrawalBannerLoopStopped => '我们未能完成部分权限的关闭，已停止重试。';

  @override
  String get pendingWithdrawalBannerOk => '好的';

  @override
  String get pendingWithdrawalBannerReopen => '重新开启权限';

  @override
  String get bloodCatalogRangeTitle => '关于这些参考范围';

  @override
  String get bloodCatalogRangeBody =>
      '这些是目录中的参考范围，并非你的化验报告所列范围。请核对你本人报告上的单位和参考区间。';

  @override
  String get bloodCatalogReviewTitle => '查看你的结果';

  @override
  String get bloodCatalogReviewBody =>
      '仅凭某个数值处于这些范围之内或之外，无法诊断或排除某种疾病。请与合格的临床医务人员讨论你的结果。';

  @override
  String get bloodCatalogUrgentNotice => '此页面不评估急症。如出现紧急症状，请及时寻求急诊医疗服务。';

  @override
  String get lifeGratitudeGuidance => '可以留空。准备好后再保存。';

  @override
  String get lifeBreathingGuidance => '选择一种节奏，跟随计时器练习。你可以随时暂停。';

  @override
  String get settingsMentorSampleLabel => '风格示例';

  @override
  String get settingsMentorCalmSample1 => '选择今天觉得能够做到的一小步。';

  @override
  String get settingsMentorCalmSample2 => '你可以调整计划，而不必放弃它。';

  @override
  String get settingsMentorToughSample1 => '选定下一步行动，并决定何时执行。';

  @override
  String get settingsMentorToughSample2 => '把计划说具体：做什么、何时做、在哪里做？';

  @override
  String get settingsMentorStoicSample1 => '专注于今天你能够影响的事情。';

  @override
  String get settingsMentorStoicSample2 => '回到你能掌控的下一步。';

  @override
  String get settingsMemoryCategoryEmpty => '此分类中尚未保存笔记。';

  @override
  String get settingsMemoryEmpty => '尚无已保存的笔记。在上方添加一条笔记，记住某个偏好或细节。';

  @override
  String get settingsMemoryExamples => '例如：“我喜欢早上锻炼”或“安静的房间最适合我学习”。';

  @override
  String settingsMemoryAddedOn(String date) {
    return '添加于 $date';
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
    return '睡眠指标——计算方式\n\n1) 卧床时间（TIB）\n   = 起床时间 − 上床时间\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) 总睡眠时间（TST）\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) 睡眠效率（SE%）\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\n定义\n  SOL  = 入睡潜伏期（入睡所需时间）\n  WASO = 入睡后觉醒时间（夜间清醒的时间）\n\n参考：Buysse 等，PSQI 1989；AASM 标准\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00——试试一天刚开始的时候';

  @override
  String get routinesSuggestMindRationale => '试着选择适合你早晨安排的安静时段。';

  @override
  String get routinesSuggestSleepHeadline => '22:00——睡前一小时';

  @override
  String get routinesSuggestSleepRationale => '选择适合自己的固定睡前时段。';

  @override
  String get routinesSuggestMovementHeadline => '17:30——傍晚前';

  @override
  String get routinesSuggestMovementRationale => '试试这个时间，再根据你的日程调整。';

  @override
  String get routinesSuggestNutritionHeadline => '08:00——与早餐搭配';

  @override
  String get routinesSuggestNutritionRationale => '用早餐提醒自己完成例行事项。';

  @override
  String get routinesSuggestFocusHeadline => '09:30——上午专注时段';

  @override
  String get routinesSuggestFocusRationale => '预留一段适合当天安排的专注时间。';

  @override
  String get rutinStringsRoutinesTitle => '我的例行事项';

  @override
  String get rutinStringsRoutineScreenTitle => '例行事项';

  @override
  String get rutinStringsRoutinesTodayLabel => '今天';

  @override
  String get rutinStringsRoutinesTodayCaption => '个例行事项已完成';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => '今天没有例行事项';

  @override
  String get rutinStringsRoutineDoneToday => '今天已完成';

  @override
  String get rutinStringsRoutineWaitingToday => '今天待完成';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '近 7 天 $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => '今天完成';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '今天完成$name';
  }

  @override
  String get rutinStringsRoutineMarkedDone => '已完成';

  @override
  String get rutinStringsRoutinesInsightsLink => '例行事项洞察';

  @override
  String get rutinStringsRoutinesEmptyTitle => '还没有例行事项';

  @override
  String get rutinStringsRoutinesEmptyBody => '你还没有已保存的例行事项。创建后会列在这里。';

  @override
  String get rutinStringsRoutinesCountSuffix => '个例行事项';

  @override
  String get rutinStringsInsightsTitle => '例行事项洞察';

  @override
  String get rutinStringsInsightsConsistency => '坚持度';

  @override
  String get rutinStringsInsightsConsistencyCaption => '近 30 天，每个例行事项的平均值';

  @override
  String get rutinStringsInsightsStatActive => '进行中的例行事项';

  @override
  String get rutinStringsInsightsStatLast30 => '近 30 天';

  @override
  String get rutinStringsInsightsStatTotal => '总计';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '近 30 天你完成最多的例行事项：$name（$_temp0 天）。';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return '你完成得最好的星期：$day。';
  }

  @override
  String get rutinStringsInsightsModulesTitle => '按领域';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '完成 $_temp0 次 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => '健康数据';

  @override
  String get rutinStringsRoutineStreakCaption => '天连续记录';

  @override
  String get rutinStringsRoutineLongest => '最长';

  @override
  String get rutinStringsRoutineStrength => '习惯强度';

  @override
  String get rutinStringsRoutineLast30 => '近 30 天';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n天';
  }

  @override
  String get rutinStringsRoutineFreezeNote => '已使用一个宽限日，连续记录继续保持。';

  @override
  String get rutinStringsRoutineTodayTitle => '今天';

  @override
  String get rutinStringsRoutineDetailsTitle => '详情';

  @override
  String get rutinStringsRoutineKvArea => '领域';

  @override
  String get rutinStringsRoutineKvFrequency => '频率';

  @override
  String get rutinStringsRoutineKvStreakType => '连续类型';

  @override
  String get rutinStringsRoutineKvCritical => '重要';

  @override
  String get rutinStringsRoutineKvReminder => '提醒';

  @override
  String get rutinStringsRoutineKvTracking => '追踪';

  @override
  String get rutinStringsRoutineKvIdentity => '身份宣言';

  @override
  String get rutinStringsRoutineKvTemplate => '模板来源';

  @override
  String get rutinStringsRoutineYes => '是';

  @override
  String get rutinStringsHeatmapTitle => '近 12 周';

  @override
  String get rutinStringsHeatmapLegendDone => '已完成';

  @override
  String get rutinStringsHeatmapLegendSkipped => '已跳过';

  @override
  String get rutinStringsHeatmapLegendNone => '无记录';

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
    return '近 12 周：完成 $_temp0 天，跳过 $_temp1 天。';
  }

  @override
  String get rutinStringsHeatmapStateDone => '已完成';

  @override
  String get rutinStringsHeatmapStateSkipped => '已跳过';

  @override
  String get rutinStringsHeatmapStateNone => '无记录';

  @override
  String get rutinStringsWeeklyTitle => '每周完成情况';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return '每周完成天数：$list';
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
    return '12 周内共完成 $_temp0 天。最佳一周：$_temp1 天。';
  }

  @override
  String get rutinStringsWeeklyEmpty => '此期间没有已完成的天数。';

  @override
  String get rutinStringsRoutineNotesTitle => '备注';

  @override
  String get routinesSuggestFinanceWeeklyHeadline => '周日 20:00——每周回顾';

  @override
  String get routinesSuggestFinanceWeeklyRationale => '每周留出一段时间回顾财务状况。';

  @override
  String get routinesSuggestHealthFallbackHeadline => '试试 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale => '选择适合每天安排的固定时间。';

  @override
  String get routinesSuggestFinanceFallbackHeadline => '考虑每周回顾一次';

  @override
  String get routinesSuggestFinanceFallbackRationale => '试着安排每周固定回顾，并按需调整。';

  @override
  String get routinesSuggestEducationFallbackHeadline => '09:00——上午专注窗口';

  @override
  String get routinesSuggestEducationFallbackRationale => '选择符合你日程的学习时间。';

  @override
  String get financeMerchantLabel => '商家';

  @override
  String get lifeJournalTemplatesSub => '感恩、斯多葛、晨间书写';

  @override
  String get brainInsightsRecordedData => '已记录数据';

  @override
  String get nightThemeSystem => '跟随系统';

  @override
  String get nightThemeLight => '浅色';

  @override
  String get nightThemeDark => '深色';

  @override
  String get nightThemeHelp => '跟随系统将使用设备的外观设置。';

  @override
  String get ageGateTitle => '开始之前';

  @override
  String get ageGateIntro => '请告诉我们你的出生年份和月份。我们只保存这次核对的结果，绝不保存你的出生日期。';

  @override
  String get ageGateYearLabel => '出生年份';

  @override
  String get ageGateMonthLabel => '出生月份';

  @override
  String get ageGateContinue => '继续';

  @override
  String get ageGateLockedTitle => 'LifeOS 目前不适用于你';

  @override
  String get ageGateLockedBody =>
      '感谢你的坦诚。LifeOS 面向成年人，所以我们无法为你打开应用。此设备上的任何内容都没有被删除，你可以随时导出自己的数据。';

  @override
  String get ageGateExportData => '导出我的数据';

  @override
  String get health => '健康';

  @override
  String get finance => '财务';

  @override
  String get education => '学习';

  @override
  String get life => '生活';

  @override
  String get profile => '个人资料';

  @override
  String get steps => '步数';

  @override
  String get sleep => '睡眠';

  @override
  String get heartRate => '心率';

  @override
  String get weight => '体重';

  @override
  String get budget => '预算';

  @override
  String get goals => '目标';

  @override
  String get journal => '日记';

  @override
  String get vehicle => '车辆';

  @override
  String get today => '今天';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get add => '添加';

  @override
  String get search => '搜索';

  @override
  String get loading => '加载中…';

  @override
  String get error => '错误';

  @override
  String get success => '成功';

  @override
  String get retry => '重试';

  @override
  String get version => '版本';

  @override
  String get calories => '热量';

  @override
  String get protein => '蛋白质';

  @override
  String get carbs => '碳水化合物';

  @override
  String get fat => '脂肪';

  @override
  String get fiber => '膳食纤维';

  @override
  String get water => '饮水';

  @override
  String get medicalDisclaimerTitle => '医疗免责声明';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS 是帮助你记录个人健康指标的工具，不用于诊断、治疗或提供医疗建议。应用中的数据和洞察不能替代合格医疗专业人员的意见。\n\n请勿仅根据 LifeOS 数据作出健康决定。在调整任何药物、治疗或开始新的健康计划之前，请咨询持有执业资格的医疗服务人员。\n\n遇到紧急情况时，请立即拨打当地急救电话。\n\n使用 LifeOS 即表示你接受本免责声明。';

  @override
  String get medicalDisclaimerAcceptCheckbox => '我已阅读并接受本免责声明';

  @override
  String get medicalDisclaimerAcceptButton => '继续';

  @override
  String get medicalDisclaimerCloseButton => '关闭';

  @override
  String get close => '关闭';

  @override
  String get restorePurchases => '恢复';

  @override
  String get restoreCompleted =>
      '已请求恢复购买。购买验证完成后，将显示相应访问权限。如果没有变化，请检查你在商店中使用的账户。';

  @override
  String get subscriptionActivated => '你的订阅现已生效。';

  @override
  String get addVehicle => '添加车辆';

  @override
  String get invalidNumber => '请输入有效数字';

  @override
  String get biologicalAge => '生物年龄';

  @override
  String get brainTopBarLabel => '大脑';

  @override
  String get brainCrossPatternsHero => '跨领域关联。';

  @override
  String get appFailureDetailsLabel => '详情';

  @override
  String get brainAskSectionLabel => '询问大脑';

  @override
  String get brainAskHelper => '根据你自己的生活数据提问，例如：“睡得最好的那些天，我都做了些什么？”';

  @override
  String get brainAskThinking => '大脑正在思考…';

  @override
  String get brainAskButton => '询问大脑';

  @override
  String get brainDisclaimerShort => '建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainInsightsEmpty =>
      '尚未发现模式。分析至少需要 14 天有重叠记录的数据，例如同一天的心情和睡眠。即使数据充足，也不保证一定能发现模式。';

  @override
  String get brainInsightsEmptyCta => '从模板开始';

  @override
  String get brainInsightActionCta => '将其设为例行事项';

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
    return '发现了 $_temp0 个关联，其中 $_temp1 个为强信号。你想查看哪一个？';
  }

  @override
  String brainFilterAll(Object count) {
    return '全部 · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return '强信号 · $count';
  }

  @override
  String get brainNoStrongInFilter => '此筛选条件下没有强模式。';

  @override
  String get brainCorrelationFootnote =>
      '模式表示相关性。强度 ≥ 0.85 为强信号，0.60–0.85 为可能相关；至少需要 14 个共同记录日。这不意味着因果关系，只表示变化趋势相伴。';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '“$a”升高时，“$b”也往往升高。';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '“$a”升高时，“$b”往往下降。';
  }

  @override
  String get brainVerdictStrong => '强';

  @override
  String get brainVerdictCandidate => '可能相关';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '基于 $_temp0 个共同记录日测量（r = $r）。';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return '时间范围：$start – $end';
  }

  @override
  String get brainInsightNotCausation => '这是相关性，而非因果关系——是值得观察的信号，不是诊断。';

  @override
  String get brainInsightConfHigh => '置信度高';

  @override
  String get brainInsightConfMedium => '置信度中';

  @override
  String get brainInsightConfLow => '置信度低';

  @override
  String get brainInsightConfUncertain => '不确定';

  @override
  String get periodSummaryTitle => '周期摘要';

  @override
  String get periodSummaryComputedNote => '根据你的记录在此设备上计算。';

  @override
  String get periodSummaryWeek => '本周';

  @override
  String get periodSummaryMonth => '本月';

  @override
  String get periodSummaryWeekSoFar => '本周截至目前，与上周同一时段相比。';

  @override
  String get periodSummaryMonthSoFar => '本月截至目前，与上月同一时段相比。';

  @override
  String get periodSummaryEmpty => '此周期内该领域暂无记录。';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 天',
      one: '共 1 天',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return '平均 $mean（最低 $min，最高 $max）';
  }

  @override
  String periodSummarySingleValue(String value) {
    return '仅一个值：$value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录标记为未发生，按 0 计算',
      one: '1 条记录标记为未发生，按 0 计算',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => '本周期无记录';

  @override
  String periodSummaryPrevious(String records) {
    return '上一周期：$records';
  }

  @override
  String get periodSummaryNoPrevious => '上一周期没有记录，因此无法比较。';

  @override
  String periodSummaryMeanChange(String delta) {
    return '平均值变化：$delta';
  }

  @override
  String get periodSummaryMeanSame => '平均值不变';

  @override
  String get periodSummaryMeanTooLittle => '数值太少，无法比较平均值。';

  @override
  String get periodSummaryMeanNotComparable => '无法比较平均值。';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '来源：$_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 条记录未列出',
      one: '另有 1 条记录未列出',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => '未发生';

  @override
  String get periodSummaryHiddenNote => '在记忆设置中已关闭类别的领域不会显示在这里。';

  @override
  String get periodSummaryNearZero => '接近 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0天数据';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '数据不足（$_temp0天）——不作关系判断';
  }

  @override
  String get brainInsightConfNotCausationShort => '是关联，不是原因';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return '“$a”较高的第二天，“$b”往往也较高。';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return '“$a”较高的第二天，“$b”往往较低。';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r 的 95% 区间：$low 至 $high。';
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
    return '“$a”较高的日子（n=$highDays）：“$b”平均 $highMean · 较低的日子（n=$lowDays）：$lowMean。';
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
    return '“$a”较高的日子之后（n=$highDays）：次日“$b”平均 $highMean · 较低的日子之后（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '“$a”较高的那天过去 $_temp0 天后，“$b”往往也较高。';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '“$a”较高的那天过去 $_temp0 天后，“$b”往往较低。';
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
    return '“$a”较高的日子之后（n=$highDays）：$_temp0天后“$b”平均 $highMean · 较低的日子之后（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '“$a” × “$b”：共同记录的天数还不够——还需要：$days。';
  }

  @override
  String get appLockTitle => 'LifeOS 已锁定';

  @override
  String get appLockSubtitle => '解锁后继续。';

  @override
  String get appLockUnlock => '解锁';

  @override
  String get appLockReason => '解锁 LifeOS 以查看你的数据';

  @override
  String get appLockUnavailable => '请设置面容 ID、触控 ID、指纹或设备密码以使用应用锁。';

  @override
  String get appLockSettingTitle => '应用锁';

  @override
  String get appLockSettingSub => '打开 LifeOS 时要求面容 ID、指纹或设备密码。';

  @override
  String get brainStreakForgivenessNote =>
      '漏掉一天不会破坏习惯——研究表明，偶尔跳过一次不会让你前功尽弃。从上次停下的地方继续即可。';

  @override
  String get reengageChannelName => '温和问候';

  @override
  String get reengageChannelDesc => '偶尔温柔地邀请你回顾数字分身学到了什么，绝不催促。';

  @override
  String get earlyWindowTitle => '第二周——最容易遇到挑战的转折点';

  @override
  String get earlyWindowBody =>
      '习惯形成平均约需 66 天，而第 2–3 周往往最容易中断。漏掉一天并不会推翻之前的努力，继续迈出小步就足够了。';

  @override
  String get reengageTitle => '安静的一周——没关系';

  @override
  String get reengageBody => '花两分钟看看数字分身了解到了什么，无需记录任何内容。';

  @override
  String get routinesTodayCompleteAction => '完成';

  @override
  String get routinesSkipToday => '今天主动跳过';

  @override
  String get routinesSkipTodaySub => '不会影响连续记录或习惯强度——这是选择，不是遗漏。';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '今天已跳过 $name，连续记录不受影响。';
  }

  @override
  String get todayFreshStartKicker => '全新开始';

  @override
  String get todayFreshStartWeek => '新的一周——适合从一件小事开始。';

  @override
  String get todayFreshStartMonth => '新的一月——适合从一件小事开始。';

  @override
  String get todayFreshStartCta => '浏览计划';

  @override
  String get todayFreshStartDismiss => '今天不了';

  @override
  String get routinesStrengthLabel => '习惯强度';

  @override
  String get routinesStrengthHint => '最近几天权重更高，漏掉一次会使强度下降，但不会归零。';

  @override
  String get settingsRowYourDataTitle => '关于你的数据';

  @override
  String get settingsRowYourDataSub => '存在哪里、AI 能看到什么、哪些内容会同步';

  @override
  String get yourDataTitle => '你的数据';

  @override
  String get yourDataHero => '本地记录，手动记录可离线使用。';

  @override
  String get yourDataWhereTitle => '数据存储位置';

  @override
  String get yourDataWhereBody =>
      'LifeOS 将记录保存在此设备上。开启云端同步后，受支持的测量记录也会发送到你的账户。存储保护取决于平台和存储类型。';

  @override
  String get yourDataAiTitle => 'AI 能看到什么';

  @override
  String get yourDataAiBody =>
      '在线 AI 仅接收每次请求中单独确认页面所显示的文本，必要时包括本地参考日期。确认页面会注明服务提供商和模型。已保存的历史记录、照片和音频不会自动附加。无需 AI，也可离线手动记录。';

  @override
  String get yourDataSyncTitle => '同步哪些内容——仅在你开启后';

  @override
  String get yourDataSyncBody =>
      '在你为已登录账户开启之前，云端同步保持关闭。同步涵盖受支持的测量及记录，并非所有领域的完整备份。开启同步或外部数据源前，请先查看隐私详情。';

  @override
  String get yourDataProofTitle => '亲自查看';

  @override
  String get yourDataProofBody =>
      '手动记录和可用的本地洞察支持离线使用。可选在线 AI 需要网络连接、可用的服务，以及你对每次请求所发送的确切文本的确认。云端同步是另一项独立选择；AI 不可用时仍可手动输入。';

  @override
  String get yourDataYoursTitle => '数据可由你带走';

  @override
  String get yourDataBackupCta => '备份你的数据';

  @override
  String get yourDataPolicyCta => '隐私政策';

  @override
  String get todayCaptureHint => '输入示例：“咖啡 45，饮水 500，睡了 8 小时”';

  @override
  String get todayCaptureVoiceStart => '说说你的一天';

  @override
  String get todayCaptureVoiceStop => '停止并插入文字';

  @override
  String get todayCaptureVoiceUnavailable => '此设备或语言不支持语音输入。你可以改为输入文字。';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已保存 $_temp0 条记录';
  }

  @override
  String get captureSheetTitle => '以下是我理解的内容';

  @override
  String get captureSheetUnknown => '未能理解，不会保存';

  @override
  String get captureSheetUnknownLabel => '未能理解';

  @override
  String get captureSheetLowConfidence => '请核对';

  @override
  String get captureSheetEdit => '更正数值';

  @override
  String get captureSheetEditInvalid => '此数值不适用于该记录类型。';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '添加 $_temp0 条记录';
  }

  @override
  String get captureSheetCancel => '取消';

  @override
  String get captureTypeExpense => '支出';

  @override
  String get captureTypeIncome => '收入';

  @override
  String get captureTypeWater => '饮水';

  @override
  String get captureTypeSleep => '睡眠';

  @override
  String get captureTypeCaffeine => '咖啡因';

  @override
  String get captureTypeWorkout => '运动';

  @override
  String get captureTypeSteps => '步数';

  @override
  String get captureTypeMood => '心情';

  @override
  String get captureTypeBill => '账单';

  @override
  String get captureTypeAppointment => '预约';

  @override
  String get captureTypeWarranty => '保修';

  @override
  String get captureTypeReceipt => '收据';

  @override
  String get captureSheetDateNeeded => '需要日期';

  @override
  String get captureTwinTitle => '看起来是重复记录';

  @override
  String get captureTwinBody => '你已保存了非常相似的记录。仍要添加吗？';

  @override
  String get captureTwinAdd => '仍然添加';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count 条已保存，已跳过';
  }

  @override
  String get financeDueTitle => '当前到期';

  @override
  String get financeDueConfirm => '记录此项';

  @override
  String get financeDueSkip => '跳过';

  @override
  String financeDueLoggedSnack(Object title) {
    return '已记录 $title';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / 年';
  }

  @override
  String get financeSubsDueBadge => '当前到期';

  @override
  String get financeSubKindSubscription => '订阅';

  @override
  String get financeSubKindBill => '账单';

  @override
  String get financeSubKindRent => '房租';

  @override
  String get financeSubKindSalary => '工资';

  @override
  String get financeSubsFieldNextCharge => '下次到期日（可选）';

  @override
  String get financeBudgetMethodFlat => '自由设置';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => '零基预算';

  @override
  String financeBudgetUnassigned(Object amount) {
    return '未分配：$amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return '超额分配：$amount';
  }

  @override
  String get financeBudgetAllAssigned => '每一笔金额都有用途。';

  @override
  String get financeBudgetNoIncomeNote => '本月尚无收入记录，无法推导目标，也不会凭空生成。';

  @override
  String get financeBudgetApply503020 => '根据实际收入应用';

  @override
  String get financeBudget503020Applied => '已根据本月实际收入设置 3 个预算信封';

  @override
  String get financeBudgetCatNeeds => '必需开支';

  @override
  String get financeBudgetCatWants => '可选开支';

  @override
  String get financeBudgetCatSavings => '储蓄';

  @override
  String get financeReflectTitle => '每周反思';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return '本周支出 $amount，其中 $category 最多。';
  }

  @override
  String get financeReflectQuestion => '哪些支出让你觉得值得，哪些只是习惯？不作评判，只是留意。';

  @override
  String get financeReflectCta => '写一条笔记';

  @override
  String get financeReflectJournalTitle => '每周财务反思';

  @override
  String get financeReflectSaved => '已保存到日记';

  @override
  String get financeDueNotifTitle => '有一项周期收支已到期';

  @override
  String get financeDueNotifBody => '请在财务页面确认或跳过，未经你确认不会记录。';

  @override
  String get financeReflectNotifTitle => '两分钟财务反思';

  @override
  String get financeReflectNotifBody => '一周即将结束，简单回顾资金去向。';

  @override
  String get brainInsightHideWrong => '不正确 · 隐藏';

  @override
  String get brainMiniChartInsufficient => '数据不足';

  @override
  String get brainAskFieldHint => '向你的大脑提问…';

  @override
  String get brainAnswerNeedsModel => 'AI 暂不可用。你保存的数据和本地模式仍然可用。';

  @override
  String get brainAnswerRoleTag => '大脑';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '基于 $_temp0 个知识单元，仅使用你的数据。';
  }

  @override
  String get brainSettingsTopBar => '大脑设置';

  @override
  String get brainSettingsSubtitle => '管理大脑可用性、本地存储及隐私选项。';

  @override
  String get brainSettingsPrivacySection => '🔒 隐私';

  @override
  String get brainSettingsPreparing => '准备中…';

  @override
  String get brainSettingsCycleSection => '🩸 经期 / 月经周期跟踪';

  @override
  String get brainSettingsCycleDesc =>
      '所有数据均保留在你的设备上。开启后，今天页面会显示周期卡片；周期阶段信息也会与心情、睡眠一起用于洞察。';

  @override
  String get brainSettingsOpenCycleTracking => '开启周期跟踪';

  @override
  String get brainSettingsCycleCardOpened => '已在今天页面启用周期卡片。';

  @override
  String get brainSettingsStatsSection => '📊 大脑统计';

  @override
  String get brainSettingsReportDesc => '发现 AI 给出的内容有误或不恰当？可以标记，你的报告仅保存在此设备上。';

  @override
  String get aiReportTitle => '报告 AI 回应';

  @override
  String get aiReportSubtitle =>
      '标记不准确或不当的 AI 回答。报告会保存在此设备上；你也可以自己通过邮件发送给支持团队。';

  @override
  String get aiReportReasonInaccurate => '不准确';

  @override
  String get aiReportReasonInappropriate => '不恰当';

  @override
  String get aiReportReasonUnhelpful => '没有帮助';

  @override
  String get aiReportReasonOther => '其他';

  @override
  String get aiReportNoteHint => '添加详情（可选）';

  @override
  String get aiReportSubmit => '保存报告';

  @override
  String get aiReportSaved => '谢谢，报告已保存在此设备上。';

  @override
  String get brainSettingsResetSection => '🗑 重置大脑';

  @override
  String get brainSettingsResetDesc => '永久删除大脑中的全部知识单元。此操作无法撤销，请谨慎操作。';

  @override
  String get brainSettingsResetting => '重置中…';

  @override
  String get brainSettingsResetButton => '重置大脑';

  @override
  String get brainSettingsDisclaimerPlain =>
      '你的大脑数据保留在此设备上；在线 AI 只会收到你每次批准的文本。建议仅供参考，不构成医疗或投资建议。';

  @override
  String get brainSettingsDisclaimer => '大脑建议基于应用内可用的信息，仅供参考，不构成诊断或投资建议。';

  @override
  String get brainSettingsPrivacyCard =>
      '大脑记录保存在此设备上。此处显示存储状态，包括记录为临时数据时的警告。可选在线 AI 仅发送你为每次请求确认的文本；云端同步和外部数据源是独立选项。';

  @override
  String get brainStorageFallbackWarning =>
      '无法在此设备上打开加密的大脑数据库，因此大脑正在临时内存中运行：本次会话写入的任何内容均不会保存，关闭应用后将丢失。重启应用通常可以解决此问题。';

  @override
  String get brainSettingsModelLabel => '模型';

  @override
  String get brainSettingsTierLabel => '级别';

  @override
  String get brainSettingsStatusLabel => '状态';

  @override
  String get brainSettingsStatusLoaded => '已加载';

  @override
  String get brainSettingsCapabilitiesLabel => '功能';

  @override
  String get brainTierBasic => '基础版（仅文本）';

  @override
  String get brainTierStandard => '标准版（文本 + RAG）';

  @override
  String get brainTierFull => '完整版（多模态）';

  @override
  String get brainTierNone => '无';

  @override
  String get brainCapabilityGenerate => '文本生成';

  @override
  String get brainCapabilityEmbed => '语义搜索';

  @override
  String get brainCapabilityFunctionCall => '结构化提取';

  @override
  String get brainCapabilityTranscribe => '语音转文字';

  @override
  String get brainCapabilityVision => '图像理解';

  @override
  String get brainSettingsCellCountEmpty =>
      '大脑中尚无知识单元。可通过“大脑初始化”添加基础信息，或用“Z-Report”整理一天的记录。';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '你的大脑中有 $_temp0 个知识单元。';
  }

  @override
  String get brainSettingsDownloadFailed =>
      '无法加载模型。请检查设备可用内存。新的模型下载需要网络连接、下载授权及已验证的 Hugging Face 凭据。你可以重试。';

  @override
  String get brainSettingsResetDone => '你的大脑已重置。';

  @override
  String get brainSettingsResetDialogBody =>
      '大脑中的全部知识单元，包括健康资料、目标、已处理的日常记录及提取出的模式，都将被永久删除。';

  @override
  String get brainSettingsResetIrreversible => '此操作无法撤销。';

  @override
  String get brainSettingsCancel => '取消';

  @override
  String get brainSetupTopBar => '大脑初始化';

  @override
  String get brainSetupTitle => '为大脑添加基础信息';

  @override
  String get brainSetupSubtitle =>
      '你提供的信息保留在自己的设备上，用于构建个人大脑，不会自动附加到在线 AI 请求中——可选 AI 每次只发送你确认的文本。你可以自行决定分享多少，所有项目均为可选项。';

  @override
  String get privacyHook3 =>
      '可选在线 AI 需要网络连接，以及你对每次请求所发送的确切文本的确认。确认页面会注明服务提供商和模型。无需 AI，也可手动记录。';

  @override
  String get brainSetupHealthSection => '🩺 健康资料';

  @override
  String get brainSetupHealthDesc => '帮助大脑在提出建议时注意安全；你添加的是背景信息，而非诊断。';

  @override
  String get brainSetupDiseasesLabel => '健康状况';

  @override
  String get brainSetupDiseasesHint => '例如：2 型糖尿病';

  @override
  String get brainSetupAllergiesLabel => '过敏';

  @override
  String get brainSetupAllergiesHint => '例如：花生、花粉';

  @override
  String get brainSetupMedicationsLabel => '药物';

  @override
  String get brainSetupMedicationsHint => '例如：二甲双胍';

  @override
  String get brainSetupSupplementsLabel => '补充剂';

  @override
  String get brainSetupSupplementsHint => '例如：维生素 D、omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 现在的我';

  @override
  String get brainSetupCurrentSelfHint => '你会如何描述现在的自己？';

  @override
  String get brainSetupDreamSelfSection => '✨ 理想中的我';

  @override
  String get brainSetupDreamSelfHint => '你希望成为怎样的人？';

  @override
  String get brainSetupGoalsSection => '🎯 目标';

  @override
  String get brainSetupGoalsDesc => '可以是具体的，也可以是抽象的。';

  @override
  String get brainSetupGoalsLabel => '你的目标';

  @override
  String get brainSetupGoalsHint => '跑马拉松 / 减少屏幕使用时间…';

  @override
  String get brainSetupSeeding => '正在构建大脑…';

  @override
  String get brainSetupBuildButton => '构建我的大脑';

  @override
  String get brainSetupSkipButton => '暂时跳过';

  @override
  String get brainSetupNeedAtLeastOne => '请至少添加一项信息来构建大脑，例如健康状况、目标或“现在的我”。';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已用 $_temp0 项信息构建你的大脑。';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已用 $_temp0 项信息构建你的大脑。现在可以仅根据你自己的数据来理解你的日常记录。';
  }

  @override
  String get brainSetupResultEmpty => '未找到可添加到大脑的信息。如有需要，请填写字段后重试。';

  @override
  String get brainSetupResultRoleTag => '大脑 · 已构建';

  @override
  String get brainSetupDisclaimer => '你提供的信息保留在设备上。建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainSetupAddButton => '添加';

  @override
  String get brainZReportMicFailed =>
      '无法启动麦克风，录音未开始，也未采集任何内容。请检查麦克风权限，或直接在下方输入今天的情况。';

  @override
  String get brainZReportMicDenied =>
      '麦克风权限被拒绝，录音未开始。要允许，请打开设置，进入此应用的权限并开启麦克风——或直接在下方输入你的一天。';

  @override
  String get brainZReportMicOpenSettings => '打开设置';

  @override
  String get brainZReportPhotoPrompt =>
      '描述照片中的食物和饮品，并估计份量。请用一句简短的话回答。不确定时请明确说明，不要猜测。';

  @override
  String get brainZReportPhotosPartlyAnalyzed => '部分照片无法分析，已被排除。处理前请检查上方文本。';

  @override
  String get brainZReportPhotosNotAnalyzed => '照片未被分析：照片分析目前不可用。照片内容未加入今天的报告。';

  @override
  String get brainZReportAbsentValue => '没有发生';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => '将一天的记录整理到大脑中';

  @override
  String get brainZReportSubtitle =>
      '晚上用几句话描述你的一天。大脑仅从你自己的数据中学习，数据保留在设备上。如果你使用在线 AI 处理，只会发送你批准的文本。';

  @override
  String get brainZReportVoiceSection => '🎙 语音报告';

  @override
  String get brainZReportVoiceDesc =>
      '开始录音，讲述你的一天，然后停止。转写完成后，你可以编辑下方文本，也可以自行输入。';

  @override
  String get brainZReportFoodSection => '🍽 餐食照片';

  @override
  String get brainZReportFoodDesc => '拍下餐食，AI 就绪后会自动分析每张照片中的食物类型及份量。';

  @override
  String get brainZReportTakePhoto => '拍照';

  @override
  String get brainZReportPickGallery => '从相册选择';

  @override
  String get brainZReportAutoAnalyzed => 'AI 就绪后自动分析。';

  @override
  String get brainZReportProcessSection => '📝 整理这一天';

  @override
  String get brainZReportProcessing => '大脑正在处理…';

  @override
  String get brainZReportEmptyNote => '请先用几句话描述你的一天，或添加餐食照片，然后再处理。';

  @override
  String get brainZReportNoMetrics => '尚未从此报告中提取到可衡量的数据。';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已将 $_temp0 项测量数据整理到大脑中。这一天已纳入跨领域模式分析。';
  }

  @override
  String get brainZReportResultRoleTag => '大脑 · 已处理';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '以下指标等待确认，可能存在重复计数：$metrics。';
  }

  @override
  String get brainZReportTranscriptHint =>
      '你今天做了什么？例如：“我喝了 2 升水，走了 8,000 步，晚上散步 30 分钟…”';

  @override
  String get brainZReportTranscribing => '转写中…';

  @override
  String get brainZReportStopRecording => '停止录音';

  @override
  String get brainZReportStartRecording => '开始录音';

  @override
  String get brainZReportRecordingPulse => '录音中';

  @override
  String get brainZReportDisclaimer => '建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainCycleOptInQuestion => '想跟踪经期或月经周期吗？';

  @override
  String get brainCycleOptInPrivacy => '数据完全保留在你的设备上，不会离开设备。你可以随时关闭此功能并删除全部数据。';

  @override
  String get brainCycleOptInYes => '是，开始设置';

  @override
  String get brainCycleOptInNo => '否';

  @override
  String get brainCycleOptInSkip => '暂时跳过';

  @override
  String get brainCycleSetupTitle => '周期设置';

  @override
  String get brainCycleAvgLength => '平均周期长度';

  @override
  String get brainCycleLastPeriodStart => '上次月经开始日期';

  @override
  String get brainCycleRegularityLabel => '规律性';

  @override
  String get brainCycleStatusOptional => '状态（可选）';

  @override
  String get brainCycleClear => '清除';

  @override
  String get brainCycleSaving => '保存中…';

  @override
  String get brainCycleSave => '保存';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0 天';
  }

  @override
  String get brainCycleChange => '更改';

  @override
  String get brainCycleTodaysPhase => '今天所处阶段';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return '最近一次检查 · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => '项数值';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return '参考范围 $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => '此数值';

  @override
  String get saglikDetayStringsConsultTag => '请咨询医生';

  @override
  String get saglikDetayStringsRecoveryToday => '恢复 · 今天';

  @override
  String get saglikDetayStringsFactors => '影响因素';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      '有睡眠、心率变异性或心率数据后，恢复情况会显示在这里。';

  @override
  String get saglikDetayStringsStressDailyEmpty => '还没有压力记录。';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => '分析 · 最新';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf 项表现 · $def 项营养与代谢';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => '条洞察';

  @override
  String get saglikDetayStringsSeverityAlert => '警示';

  @override
  String get saglikDetayStringsSeverityWarning => '注意';

  @override
  String get saglikDetayStringsSeverityNudge => '建议';

  @override
  String get saglikDetayStringsSeverityInfo => '信息';

  @override
  String get saglikDetayStringsProgramTrainingTab => '训练';

  @override
  String get saglikDetayStringsProgramNutritionTab => '营养';

  @override
  String get saglikDetayStringsProgramMedsTab => '药物';

  @override
  String get saglikDetayStringsProgramRoutineTab => '例行事项';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      '此页面显示你已保存的计划。通过聊天修改计划的功能即将推出。';

  @override
  String get saglikDetayStringsProgramActive => '进行中';

  @override
  String get saglikDetayStringsProgramPaused => '已暂停';

  @override
  String get brainCycleEdit => '编辑';

  @override
  String get brainCycleLengthRow => '周期长度';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天';
  }

  @override
  String get brainCycleStatusRow => '状态';

  @override
  String get brainCycleRegularityRegular => '规律';

  @override
  String get brainCycleRegularityIrregular => '不规律';

  @override
  String get brainCycleStatusPregnancy => '怀孕';

  @override
  String get brainCycleStatusBreastfeeding => '哺乳期';

  @override
  String get brainCycleStatusBirthControl => '避孕';

  @override
  String get brainCycleStatusPerimenopause => '围绝经期';

  @override
  String get brainCycleSyncAction => '从健康数据更新';

  @override
  String get brainCycleSyncDialogTitle => '更新周期起始日期？';

  @override
  String brainCycleSyncDialogBody(String date) {
    return '健康数据显示上次月经开始日期为 $date。是否将周期起始日期更新为这一天？';
  }

  @override
  String get brainCycleSyncDialogConfirm => '更新';

  @override
  String get brainCycleSyncDialogCancel => '取消';

  @override
  String get brainCycleSyncNoData => '健康数据中未找到月经记录。';

  @override
  String get brainCycleSyncDenied => '权限被拒绝。请在健康设置中允许访问，以便同步。';

  @override
  String get brainCycleSyncPrivacyNote =>
      '直接读取 Apple Health / Health Connect，数据不会离开你的设备。';

  @override
  String get brainMoodErrorRead => '暂时无法读取。你的数据安全地保存在设备上。';

  @override
  String get brainMoodRetry => '再试一次';

  @override
  String get brainMoodTodayLabel => '今天';

  @override
  String get brainMoodEditLink => '编辑';

  @override
  String get brainMoodRow => '你的心情';

  @override
  String get brainEnergyRow => '精力';

  @override
  String get brainMoodFormTitle => '你今天感觉如何？';

  @override
  String get brainMoodLabel => '心情';

  @override
  String get brainMoodFactorsLabel => '影响因素';

  @override
  String get brainMoodFactorsHide => '隐藏';

  @override
  String get brainMoodFactorsAdd => '添加';

  @override
  String get brainMoodSaving => '保存中…';

  @override
  String get brainMoodSave => '保存';

  @override
  String get brainMoodHistoryDisconnected => '无法连接。你的数据安全地保存在设备上。';

  @override
  String get brainMoodHistoryEmpty => '尚无心情记录，来添加第一条吧。';

  @override
  String get brainMoodHistoryLast30 => '最近 30 天';

  @override
  String get brainMoodHistorySubtitle => '逐日查看心情，数值越高表示心情越好。';

  @override
  String get brainMoodHistoryRecentEntries => '最近记录';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · 精力 $energy/5';
  }

  @override
  String get brainStreakCurrent => '当前连续记录';

  @override
  String get brainStreakLongest => '最长连续记录';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '重新开始吧，你的最佳纪录是 $_temp0 天 💪';
  }

  @override
  String get brainStreakOneDay => '1 天';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天';
  }

  @override
  String get brainStreakFreezeActive => '冻结保护已生效，连续记录受到保护';

  @override
  String get brainStreakHeatmapEmpty => '尚无数据。完成第一天的记录吧。';

  @override
  String get brainStreakLegendCompleted => '已完成';

  @override
  String get brainStreakLegendSkipped => '已跳过';

  @override
  String get brainStreakLegendMissed => '未完成';

  @override
  String get brainStreakBadgeDay => '天';

  @override
  String get brainDomainAddAction => '+ 添加';

  @override
  String get brainDomainTodayLabel => '今天';

  @override
  String get brainDomainDailySummaryEmpty => '今天尚无摘要，会随着一天的记录逐步补充。';

  @override
  String get educationAreaTitle => '领域 · 学习';

  @override
  String get educationPillToday => '今天';

  @override
  String get educationPillCourses => '课程';

  @override
  String get educationPillBooks => '书籍';

  @override
  String get educationCoursesEmpty => '你尚未添加课程。';

  @override
  String get educationBooksEmpty => '你尚未添加书籍。';

  @override
  String get lifeDailySummaryTitle => '每日摘要';

  @override
  String get domainContentEmptyDefault => '尚无数据，添加第一条记录吧。';

  @override
  String get healthRoleCoach => '教练';

  @override
  String get brainMetricWater => '饮水';

  @override
  String get brainMetricSleep => '睡眠';

  @override
  String get brainMetricSteps => '步数';

  @override
  String get brainMetricMood => '心情';

  @override
  String get brainMetricWorkout => '锻炼';

  @override
  String get brainMetricWeight => '体重';

  @override
  String get brainMetricCaffeine => '咖啡因';

  @override
  String get brainMetricScreenTime => '屏幕使用时间';

  @override
  String get brainMetricMeditation => '冥想';

  @override
  String get brainMetricReading => '阅读';

  @override
  String get brainMetricGratitude => '感恩';

  @override
  String get brainMetricEnergy => '精力';

  @override
  String get brainMetricCyclePhase => '周期阶段';

  @override
  String get brainMetricCalories => '卡路里';

  @override
  String get brainMetricAnxiety => '焦虑';

  @override
  String get brainMetricHeight => '身高';

  @override
  String get brainMetricSpending => '支出';

  @override
  String get mcpApproveUnnamed =>
      '部分记录不会被共享：无法确定它们是由你自己输入的，或者本应用在你的语言中没有它们的名称。';

  @override
  String get educationPillPomodoro => '番茄钟';

  @override
  String get educationPillPlan => '计划';

  @override
  String get educationPillReview => '回顾';

  @override
  String get educationAddTaskTemplateChip => '添加任务 / 模板';

  @override
  String get educationHubSheetTitle => '学习 · 添加任务 / 模板';

  @override
  String get educationHubSheetSubtitle => '快速添加任务、使用现成模板，或打开高级工具。';

  @override
  String get educationSectionQuickAdd => '快速添加';

  @override
  String get educationHubNewTaskTitle => '新任务';

  @override
  String get educationHubNewTaskSub => '添加课程、书籍或作业';

  @override
  String get educationHubNewBookTitle => '新书籍';

  @override
  String get educationHubNewBookSub => '加入阅读清单';

  @override
  String get educationSectionStudyTemplates => '学习模板';

  @override
  String get educationHubPomodoroVariantsTitle => '番茄钟变体';

  @override
  String get educationHubPomodoroVariantsSub => '经典 25/5、52/17、90 分钟 · 5 种变体';

  @override
  String get educationHubStudyTechniquesTitle => '学习方法';

  @override
  String get educationHubStudyTechniquesSub => '间隔重复、主动回忆、费曼学习法';

  @override
  String get educationSectionAdvancedTools => '高级工具';

  @override
  String get educationHubWeeklyPlanningTitle => '每周规划';

  @override
  String get educationHubWeeklyPlanningSub => '按课程设置每周学习目标';

  @override
  String get educationHubWeeklyReviewTitle => '每周回顾';

  @override
  String get educationHubWeeklyReviewSub => '将已记录的学习时间与每周计划进行比较';

  @override
  String get educationHubRoutineTemplatesTitle => '例行事项模板';

  @override
  String get educationHubRoutineTemplatesSub => '晨间学习时段';

  @override
  String get educationHubHistoryTitle => '历史记录';

  @override
  String get educationHubHistorySub => '已记录的学习历史';

  @override
  String get educationHeroThisWeek => '本周';

  @override
  String get educationHeroStudyLabel => '已学习';

  @override
  String get educationPomodoroAppBar => '学习 · 番茄钟';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '第 $session 次专注，还剩 $_temp0 分钟。';
  }

  @override
  String get educationPomodoroFocusMode => '专注模式';

  @override
  String get educationPomodoroShortBreak => '短休息';

  @override
  String get educationPomodoroLongBreak => '长休息';

  @override
  String get educationPomodoroPause => '暂停';

  @override
  String get educationPomodoroResume => '继续';

  @override
  String get educationPomodoroBreak => '休息';

  @override
  String get educationPomodoroReset => '重置';

  @override
  String get educationPomodoroTodaySessions => '今天的学习记录';

  @override
  String get educationPomodoroTodayTotalFocus => '今天的学习时间';

  @override
  String get educationHistoryAppBar => '学习 · 历史记录';

  @override
  String get educationHistoryStudyHistory => '学习历史';

  @override
  String get educationHistorySubtitle => '查看持续性与最近几周的情况。';

  @override
  String get educationHistoryEmpty => '尚未记录学习时间。完成的番茄钟及你手动添加的学习记录，将构成这里的历史。';

  @override
  String get educationHistoryRecentWeeks => '最近几周';

  @override
  String get educationHistoryThisWeek => '本周';

  @override
  String get educationHistoryLastWeek => '上周';

  @override
  String get educationHistoryTwoWeeksAgo => '两周前';

  @override
  String get educationHistoryThreeWeeksAgo => '三周前';

  @override
  String get educationHistoryConsistencyHeatmap => '持续性热力图';

  @override
  String get educationHistoryLast90Days => '最近 90 天';

  @override
  String get educationRoutineEditorAppBar => '学习 · 编辑日程';

  @override
  String get educationRoutineEditorNoBlocks => '这一天没有安排时段';

  @override
  String get educationRoutineEditorAddBlock => '添加时段';

  @override
  String get educationRoutineEditorNewBlock => '新时段';

  @override
  String get educationRoutineEditorAddStudyBlock => '添加学习时段';

  @override
  String get educationRoutineEditorTitleHint => '标题（例如：晨间学习）';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return '开始：$time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return '结束：$time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => '科目（可选）';

  @override
  String get educationTaskDetailTitleFallback => '任务';

  @override
  String get educationTaskDetailNotFound => '未找到任务。';

  @override
  String get educationTaskDetailNoEstimate => '无预估时间';

  @override
  String get educationTaskDetailCompleted => '已完成';

  @override
  String get educationTaskDetailInProgress => '进行中';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '今天已学习 $minutes min';
  }

  @override
  String get educationTaskDetailProgress => '进度';

  @override
  String get educationTaskDetailAddSession => '添加学习时段记录';

  @override
  String get educationTaskDetailMinutesHint => '分钟';

  @override
  String get educationTaskDetailAddSessionButton => '添加记录';

  @override
  String get educationTaskDetailMarkCompleted => '标记为已完成';

  @override
  String get educationTaskDetailTaskCompleted => '任务已完成';

  @override
  String get educationTaskDetailTodayActivity => '今天的活动';

  @override
  String get saglikStringsSleepDetail => '睡眠详情';

  @override
  String get saglikStringsWeek => '周';

  @override
  String get saglikStringsMonth => '月';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '近 $_temp0 晚 · 平均';
  }

  @override
  String get saglikStringsSleepBest => '最佳';

  @override
  String get saglikStringsSleepShortest => '最短';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '近 $_temp0 晚';
  }

  @override
  String get saglikStringsSleepTarget7 => '目标 7 小时';

  @override
  String get saglikStringsLastNight => '昨晚';

  @override
  String get saglikStringsSleepTotal => '睡眠时长';

  @override
  String get saglikStringsSleepInBed => '在床时间';

  @override
  String get saglikStringsSleepScore => '睡眠评分';

  @override
  String get saglikStringsSleepScoreHow =>
      '根据你睡了多久，以及在已知时，躺在床上的时间里有多少在睡觉。每一晚单独计算。';

  @override
  String get saglikStringsSleepAwake => '清醒';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return '最近记录 · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => '睡眠效率';

  @override
  String get saglikStringsSleepEmpty => '还没有睡眠记录。你可以在聊天中告诉我。';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return '此期间你的平均睡眠比目标低 $pct%。';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return '$_temp0 个已记录夜晚的平均值达到或高于你的目标。';
  }

  @override
  String get saglikStringsHourUnit => '小时';

  @override
  String get saglikStringsMinUnit => '分钟';

  @override
  String get saglikStringsNoData => '暂无数据。';

  @override
  String get saglikStringsStressFactors => '影响因素';

  @override
  String get saglikStringsStressNoInputsNote => '分数仅使用来自你设备和记录的数据；缺失的因素按默认值计算。';

  @override
  String get saglikStringsMedsTaken => '已服用';

  @override
  String get saglikStringsMedsPending => '待服用';

  @override
  String get saglikStringsMedsEmpty => '今天没有药物或补剂计划。';

  @override
  String get saglikStringsMealsEmpty => '今天没有饮食计划。';

  @override
  String get saglikStringsWaterToday => '饮水 · 今天';

  @override
  String get saglikStringsWaterEmpty => '今天还没有饮水记录。';

  @override
  String get saglikStringsWaterLogs => '今天的记录';

  @override
  String saglikStringsWaterGoal(int ml) {
    return '目标 $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => '今天是休息日。';

  @override
  String get saglikStringsProgramToday => '今天的计划';

  @override
  String get saglikStringsCardioEmpty => '今天没有有氧运动计划。';

  @override
  String get saglikStringsStretchEmpty => '今天没有拉伸计划。';

  @override
  String get saglikStringsDone => '完成';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · 已学习 $minutes min';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '已保存 $minutes min · $percent%';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '学习 · 测量';

  @override
  String get educationTrackerDetailNotFound => '未找到测量。';

  @override
  String get educationTrackerDetailCurrentProgress => '当前进度';

  @override
  String get educationTrackerDetailThisWeek => '本周';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '距离目标还差 $_temp0 分钟';
  }

  @override
  String get educationTrackerDetailOnPlan => '符合计划';

  @override
  String get educationTrackerDetailGoals => '目标';

  @override
  String get educationTrackerDetailWeeklyGoal => '每周目标';

  @override
  String get educationTrackerDetailMonthlyGoal => '每月目标';

  @override
  String get educationTrackerDetailDeadline => '截止日期';

  @override
  String get educationTrackerDetailHealthScore => '测量健康评分';

  @override
  String educationTrackerDetailScore(Object score) {
    return '评分：$score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• 一切看起来都很不错！';

  @override
  String get educationTrackerDetailHealthLockedScore => '评分：85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 持续记录中…';

  @override
  String get educationTrackerDetailForecast => '长期预测';

  @override
  String get educationTrackerDetailForecastLocked =>
      '按当前进度（平均每周 140 min），你将完成年度目标的约 78%。';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '自适应目标建议';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '你本周的目标完成得很出色（$percent%）！要提高 10% 吗？';
  }

  @override
  String get educationTrackerDetailApply => '应用';

  @override
  String get educationTrackerDetailAddToTomorrow => '加入明天的计划（+30 min）';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '加入每周计划包';

  @override
  String get educationWeeklyReviewAppBar => '学习 · 每周回顾';

  @override
  String get educationWeeklyReviewExporting => '正在导出报告…';

  @override
  String get educationWeeklyReviewThisWeek => '本周';

  @override
  String get educationWeeklyReviewSubtitle => '查看你的每周表现。';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '每周表现';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '已学习 $hours';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '本周你完成了 $score% 的目标。';
  }

  @override
  String get educationWeeklyReviewBySubject => '按科目';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI 教练 · 下周';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => '自动调整目标';

  @override
  String get educationAnalyticsAppBar => '学习 · 分析';

  @override
  String get educationAnalyticsSubtitle => '你的 30 天概览。';

  @override
  String get educationAnalyticsKpiTotalHours => '总小时数';

  @override
  String get educationAnalyticsKpiActiveDays => '活跃天数';

  @override
  String get educationAnalyticsKpiStreak => '连续记录';

  @override
  String get educationAnalyticsKpiFocusPercent => '专注 %';

  @override
  String get educationAnalyticsDailyHours => '最近 30 天 · 每日小时数';

  @override
  String get educationAnalyticsLegendLow => '低';

  @override
  String get educationAnalyticsLegendHigh => '高';

  @override
  String get educationAnalyticsLegendToday => '今天';

  @override
  String get educationAnalyticsFocusByHour => '各时段专注强度';

  @override
  String get educationAnalyticsSubjectDistribution => '科目分布';

  @override
  String get educationAnalyticsFootnote =>
      '专注百分比会考虑番茄钟期间的中断和手机使用情况。各时段强度基于滚动 90 天的数据。';

  @override
  String get educationWeeklyPlanAppBar => '学习 · 每周计划';

  @override
  String get educationWeeklyPlanGoalLabel => '每周目标';

  @override
  String get educationWeeklyPlanSetGoal => '设置你的目标。';

  @override
  String get educationWeeklyPlanTotalHours => '每周总小时数';

  @override
  String get educationWeeklyPlanAllocate => '分配时间';

  @override
  String get educationWeeklyPlanDistribute => '将目标小时数分配到活跃课程中。';

  @override
  String get educationWeeklyPlanNoCourses => '没有可用于规划的课程。';

  @override
  String get educationWeeklyPlanSave => '保存每周计划';

  @override
  String get educationWeeklyPlanSaved => '计划已保存！';

  @override
  String get financePillToday => '今天';

  @override
  String get financePillPortfolio => '投资组合';

  @override
  String get financePillBudget => '预算';

  @override
  String get financePillGoals => '目标';

  @override
  String get financePillSubscriptions => '订阅';

  @override
  String get financePillNews => '新闻';

  @override
  String get financeTopBarHome => '领域 · 财务';

  @override
  String get financeTopBarPortfolio => '财务 · 投资组合';

  @override
  String get financeTopBarBudget => '财务 · 预算';

  @override
  String get financeTopBarGoals => '财务 · 目标';

  @override
  String get financeTopBarNews => '财务 · 新闻';

  @override
  String get financeTopBarNewEntry => '财务 · 新交易';

  @override
  String get financeRoleTagFinance => '财务';

  @override
  String get financeRoleTagPlanner => '规划助手';

  @override
  String get financeRoleTagGuide => '指南';

  @override
  String get financeRoleTagCommentator => '分析师';

  @override
  String get financeAddTransactionTemplateChip => '添加交易 / 模板';

  @override
  String get financeHubSheetTitle => '财务 · 添加交易 / 模板';

  @override
  String get financeHubSheetSubtitle => '快速记录交易、使用现成财务模板，或进入管理页面。';

  @override
  String get financeSectionQuickTransaction => '快速交易';

  @override
  String get financeHubQuickEntryTitle => '快速交易录入';

  @override
  String get financeHubQuickEntrySub => '收入、支出、转账，一张表单完成';

  @override
  String get financeSectionFinanceTemplates => '财务模板';

  @override
  String get financeHubBudgetSystemsTitle => '预算体系';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20、零基预算、信封法 · 4 种体系';

  @override
  String get financeHubInvestmentStrategiesTitle => '投资策略';

  @override
  String get financeHubInvestmentStrategiesSub => 'DCA、三基金、60/40、全天候、FIRE';

  @override
  String get financeHubDebtPlansTitle => '还债计划';

  @override
  String get financeHubDebtPlansSub => '雪球法、雪崩法、债务整合';

  @override
  String get financeSectionManagement => '管理';

  @override
  String get financeHubPortfolioMgmtTitle => '投资组合管理';

  @override
  String get financeHubPortfolioMgmtSub => '资产配置';

  @override
  String get financeHubBudgetSub => '分类限额';

  @override
  String get financeHubGoalsSub => '应急储备、住房、旅行';

  @override
  String get financeHubSubscriptionsSub => '查看活跃与闲置订阅';

  @override
  String get financeHubNewsSub => '市场与投资组合';

  @override
  String get financeHubRulesTitle => '自动分类规则';

  @override
  String get financeHubRulesSub => '商家 → 分类';

  @override
  String get financeHeroNetWorthLabel => '净资产';

  @override
  String get financeEntryAddIncomeTitle => '添加收入';

  @override
  String get financeEntryAddExpenseTitle => '添加支出';

  @override
  String get financeEntryAddSavingsTitle => '添加储蓄';

  @override
  String get financeEntryDefaultTitle => '财务';

  @override
  String get financeEntryNounIncome => '收入';

  @override
  String get financeEntryNounExpense => '支出';

  @override
  String get financeEntryNounSavings => '储蓄';

  @override
  String get financeEntryNounRecord => '记录';

  @override
  String get financeEntryTodaysTotal => '今天的总额';

  @override
  String get financeEntryAmountLabel => '金额';

  @override
  String get financeEntryCategoryLabel => '分类';

  @override
  String get financeEntryTargetInvestmentLabel => '目标投资';

  @override
  String get financeEntryNoteHint => '备注（可选）';

  @override
  String financeEntrySaveButton(Object noun) {
    return '保存$noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '今天的$noun记录';
  }

  @override
  String get financeEntryInvalidAmountSnack => '请输入有效金额';

  @override
  String get financeQuickSaveButton => '保存交易';

  @override
  String get financeQuickSegmentExpense => '支出';

  @override
  String get financeQuickSegmentIncome => '收入';

  @override
  String get financeQuickSegmentTransfer => '转账';

  @override
  String get financeQuickFieldDescription => '描述';

  @override
  String get financeQuickFieldDate => '日期';

  @override
  String get financeQuickFieldAccount => '账户';

  @override
  String get financeQuickFieldTag => '标签';

  @override
  String get financeQuickAddTagPlaceholder => '+ 添加标签';

  @override
  String get financeQuickCategoryLabel => '分类';

  @override
  String get financeCategoryGroceries => '日用杂货';

  @override
  String get financeCategoryFood => '食物';

  @override
  String get financeCategoryTransport => '交通';

  @override
  String get financeCategoryBills => '账单';

  @override
  String get financeCategoryHealth => '健康';

  @override
  String get financeCategoryEntertainment => '娱乐';

  @override
  String get financeCategoryEducation => '学习';

  @override
  String get financeCategoryOther => '其他';

  @override
  String get financeQuickAiCategorized => '已将其标记为“日用杂货”分类。';

  @override
  String get financeQuickAiCategorizedDetail =>
      '位置 + 金额 + 时间 → 匹配到 Migros 杂货消费模式。如有误，请在下方更改。';

  @override
  String get financeBudgetSectionCategories => '分类';

  @override
  String get financeBudgetSectionFixedExpenses => '固定支出（自动）';

  @override
  String get financeRulesBackLabel => '财务';

  @override
  String get financeRulesNewRuleLink => '+ 新规则';

  @override
  String get financeRulesHeroTitle => '自动分类\n规则。';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return '自动分类规则 · $count 条生效';
  }

  @override
  String get financeRulesHeroSubtitle => '“收到交易时，将依次检查这些规则，并采用首个匹配的分类。”';

  @override
  String get financeRulesStatActive => '生效规则';

  @override
  String get financeRulesStatTotal => '规则总数';

  @override
  String get financeRulesStatAccuracy => '准确率';

  @override
  String financeRulesDeletedSnack(Object name) {
    return '已删除规则“$name”';
  }

  @override
  String get financeRulesFooterNote => '规则按顺序执行，首个匹配项优先。新交易会自动分类，你随时可以手动更改分类。';

  @override
  String get financeRulesDismissDelete => '删除';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '优先级 $priority';
  }

  @override
  String get financeRulesEmptyState => '“尚无规则。添加一条规则，让之后的交易自动分类。”';

  @override
  String get financeRulesCreateFirstButton => '+ 创建第一条规则';

  @override
  String get financeRulesEditorTitle => '新规则。';

  @override
  String get financeRulesEditorSubtitle => '“填写条件，选择目标分类。我会在第一笔交易中测试它。”';

  @override
  String get financeRulesEditorIfLabel => '如果';

  @override
  String get financeRulesFieldDescription => '描述';

  @override
  String get financeRulesFieldAmount => '金额';

  @override
  String get financeRulesFieldAccount => '账户';

  @override
  String get financeRulesContainsLabel => '包含';

  @override
  String get financeRulesValueHint => 'Starbucks、咖啡店';

  @override
  String get financeRulesAssignCategoryLabel => '指定分类';

  @override
  String get financeRulesCategoryHint => '咖啡馆';

  @override
  String get financeRulesApplyNote =>
      '“从现在起，添加符合此规则的交易时，系统会自动分类。已有交易将保留原来的分类。”';

  @override
  String get financeRulesCancelButton => '取消';

  @override
  String get financeRulesSaveButton => '保存规则';

  @override
  String get financeGoalsSectionActive => '进行中的目标';

  @override
  String get financeGoalsSectionCompleted => '已完成';

  @override
  String get financeGoalsHeaderLabel => '目标总体进度';

  @override
  String get financeNewsSectionMarketSummary => '市场摘要';

  @override
  String get financeNewsHeroTitle => '今日要闻。';

  @override
  String get financeNewsEmptyState => '暂无新闻。';

  @override
  String get financeNewsSentimentPositive => '看涨';

  @override
  String get financeNewsSentimentNegative => '看跌';

  @override
  String get financeNewsSentimentNeutral => '中性';

  @override
  String get financePortfolioSectionAllocation => '配置';

  @override
  String get financePortfolioSectionHoldings => '持仓';

  @override
  String get financePortfolioSectionMonthlySummary => '月度摘要';

  @override
  String get financePortfolioNetWorthLabel => '净资产';

  @override
  String get financePortfolioLast30Days => '最近 30 天';

  @override
  String get financeSubsBackLabel => '财务';

  @override
  String get financeSubsAddButton => '+ 添加订阅';

  @override
  String get financeSubsCancelBothLink => '取消两项 →';

  @override
  String get financeSubsFooterNote => '使用情况根据你保存的银行对账单及打开应用的频率计算。';

  @override
  String get financeSubsUnusedBadge => '未使用';

  @override
  String get healthTopBarLabel => '领域 · 健康';

  @override
  String get healthPillToday => '今天';

  @override
  String get healthPillTraining => '训练';

  @override
  String get healthPillNutrition => '营养';

  @override
  String get healthPillSleep => '睡眠';

  @override
  String get healthPillStress => '压力';

  @override
  String get healthPillMedication => '用药';

  @override
  String get healthPillMeasurement => '测量';

  @override
  String get healthPillBloodwork => '血液检查';

  @override
  String get healthAddRoutineLog => '添加例行事项 / 记录';

  @override
  String get healthStressNowLevel => '当前压力水平';

  @override
  String get healthStressCalm => '平静';

  @override
  String get healthStressVeryHigh => '很高';

  @override
  String get healthStressSaveNow => '立即记录';

  @override
  String get healthLast24Hours => '最近 24 小时';

  @override
  String get healthStressLevelLabel => '压力水平';

  @override
  String healthStressSavedSnack(Object level) {
    return '已保存压力值 $level/10';
  }

  @override
  String get healthNewMeasurement => '新测量';

  @override
  String get healthMeasurementType => '测量类型';

  @override
  String get healthMeasureWeight => '体重（kg）';

  @override
  String get healthMeasureBodyFat => '体脂（%）';

  @override
  String get healthMeasureWaist => '腰围（cm）';

  @override
  String get healthMeasureHip => '臀围（cm）';

  @override
  String get healthMeasureChest => '胸围（cm）';

  @override
  String get healthMeasureArm => '臂围（cm）';

  @override
  String get healthValueLabel => '数值';

  @override
  String get healthValueHintExample => '例如：75.5';

  @override
  String get healthSaveButton => '保存';

  @override
  String get healthRecentMeasurements => '最近测量';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '已保存 $type：$value';
  }

  @override
  String get healthHubSheetTitle => '健康 · 添加例行事项 / 记录';

  @override
  String get healthHubSheetSubtitle => '选择快速记录、现成模板或管理中心。';

  @override
  String get healthQuickLog => '快速记录';

  @override
  String get healthAddActivity => '添加活动';

  @override
  String get healthAddActivitySub => '训练、餐食、测量，一张表单完成';

  @override
  String get healthReadyTemplates => '现成模板';

  @override
  String get healthWorkoutPrograms => '训练计划';

  @override
  String get healthWorkoutProgramsSub => 'StrongLifts、PPL、Couch to 5K · 8 个计划';

  @override
  String get healthNutritionPlans => '营养计划';

  @override
  String get healthNutritionPlansSub => '地中海、生酮、间歇性禁食、减脂/增肌 · 9 个计划';

  @override
  String get healthHubMedsTitle => '药物';

  @override
  String get healthHubMedsSub => '记录服用了什么以及何时服用';

  @override
  String get healthHubStretchTitle => '拉伸计划';

  @override
  String get healthHubStretchSub => '循序渐进的活动度练习';

  @override
  String get healthSupplementStacks => '补充剂组合';

  @override
  String get healthSupplementStacksSub => '早晨、晚间、训练前 · 8 种组合';

  @override
  String get healthManagement => '管理';

  @override
  String get healthTrainingManagementMenu => '训练管理';

  @override
  String get healthTrainingManagementMenuSub => '计划、组数、进度';

  @override
  String get healthNutritionManagementMenu => '营养管理';

  @override
  String get healthNutritionManagementMenuSub => '宏量营养素目标、餐食模板';

  @override
  String get healthMedsSupplementMenu => '药物与补充剂';

  @override
  String get healthMedsSupplementMenuSub => '当前方案';

  @override
  String get healthRoutinesMenu => '例行事项';

  @override
  String get healthRoutinesMenuSub => '晨间 / 晚间方案';

  @override
  String get healthTimelineMenu => '健康时间线';

  @override
  String get healthTimelineMenuSub => '事件、里程碑';

  @override
  String get healthRecoveryMenu => '恢复分析';

  @override
  String get healthRecoveryMenuSub => 'HRV、睡眠、压力负荷';

  @override
  String get healthStressAnalyticsMenu => '压力分析';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX、频率';

  @override
  String get healthIntegrationsMenu => '健康集成';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub => '相关性、表现与营养不足洞察';

  @override
  String get healthBiologyMenu => '生理与生命体征';

  @override
  String get healthBiologyMenuSub => '生命体征趋势、血液与营养指标组';

  @override
  String get healthBodyMenu => '身体围度';

  @override
  String get healthBodyMenuSub => '腰围、臀围、胸围与臂围';

  @override
  String get healthBloodworkMenu => '血液检查';

  @override
  String get healthBloodworkMenuSub => '指标、参考范围与趋势';

  @override
  String get healthWellnessScoreMenu => '健康状态评分';

  @override
  String get healthWellnessScoreMenuSub => '每日准备状态与各领域分项';

  @override
  String get healthReadinessLabel => '准备状态';

  @override
  String get healthStringsHealthTitle => '健康';

  @override
  String get healthStringsHealthReadiness => '准备状态 · 今天';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return '可信度 $pct%';
  }

  @override
  String get healthStringsHealthNoScore => '暂无分数。随着数据积累会自动计算。';

  @override
  String get healthStringsAreaTraining => '训练';

  @override
  String get healthStringsAreaTrainingSub => '训练课程与身体成分';

  @override
  String get healthStringsAreaNutrition => '营养';

  @override
  String get healthStringsAreaNutritionSub => '饮食与宏量营养素';

  @override
  String get healthStringsAreaHydration => '饮水';

  @override
  String get healthStringsAreaHydrationSub => '今日饮水与目标';

  @override
  String get healthStringsAreaSleep => '睡眠';

  @override
  String get healthStringsAreaSleepSub => '时长与规律';

  @override
  String get healthStringsAreaMeds => '药物';

  @override
  String get healthStringsAreaMedsSub => '今天的安排';

  @override
  String get healthStringsAreaBiology => '生理与生命体征';

  @override
  String get healthStringsAreaBiologySub => '心率、血压、血氧';

  @override
  String get healthStringsAreaBloodwork => '血液检查';

  @override
  String get healthStringsAreaBloodworkSub => '指标与检查套餐';

  @override
  String get healthStringsAreaBody => '身体测量';

  @override
  String get healthStringsAreaBodySub => '体重、体脂、围度';

  @override
  String get healthStringsAreaStress => '压力与心理';

  @override
  String get healthStringsAreaStressSub => '压力水平与呼吸';

  @override
  String get healthStringsAreaChronic => '慢性病管理';

  @override
  String get healthStringsAreaChronicSub => '药物、测量与检查集中在一处';

  @override
  String get healthStringsAreaTimeline => '时间线';

  @override
  String get healthStringsAreaTimelineSub => '健康事件的时间流';

  @override
  String get healthStringsAreaHealthAnalytics => '健康分析';

  @override
  String get healthStringsAreaHealthAnalyticsSub => '趋势与详细分析';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 次训练';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n 种使用中';
  }

  @override
  String get healthStringsLoading => '加载中';

  @override
  String get healthStringsLoadError => '无法加载数据。';

  @override
  String get healthStringsSeeAll => '全部测量';

  @override
  String get healthStringsBloodworkLink => '血液检查';

  @override
  String get healthMetricMovement => '活动';

  @override
  String get healthBiologyVitalsHeader => '生理与生命体征';

  @override
  String get healthVitalTrendsTitle => '生命体征趋势与指标组。';

  @override
  String get healthVitalTrendsHeader => '生命体征趋势';

  @override
  String get healthBloodPanelHeader => '血液指标组';

  @override
  String get healthLastBloodPanel => '最近一次血液检查';

  @override
  String get healthNutrientPanelHeader => '营养指标组';

  @override
  String get healthRecordsHeader => '健康记录';

  @override
  String get healthAllergies => '过敏';

  @override
  String get healthNotRecorded => '未记录';

  @override
  String get healthVitalHeartRate => '心率';

  @override
  String get healthVitalBloodOxygen => '血氧';

  @override
  String get healthVitalBodyTemp => '体温';

  @override
  String get healthVitalBloodGlucose => '血糖';

  @override
  String get healthBodyTopBarLabel => '健康 · 身体';

  @override
  String get healthBodyTrackingTitle => '身体跟踪。';

  @override
  String get healthWeightTrend90d => '体重趋势 · 90 天';

  @override
  String get healthLast5Measurements => '最近 5 次测量';

  @override
  String get healthNewMeasurementButton => '+ 新测量';

  @override
  String get healthFromSmartScale => '从智能体重秤获取';

  @override
  String get healthNutritionTopBarLabel => '健康 · 营养';

  @override
  String get healthDailyNutritionHeader => '每日营养';

  @override
  String get healthTodaysBalanceTitle => '今天的平衡。';

  @override
  String get healthMealTimelineHeader => '餐食时间线';

  @override
  String get healthLowProteinWarning => '蛋白质摄入偏低，可以考虑补充蛋白奶昔。';

  @override
  String get healthMacroCalories => '热量';

  @override
  String get healthMacroProtein => '蛋白质';

  @override
  String get healthMacroCarbs => '碳水';

  @override
  String get healthMacroFat => '脂肪';

  @override
  String get healthTrainingTopBarLabel => '健康 · 训练';

  @override
  String get healthFitnessBodyHeader => '体能与身体';

  @override
  String get healthTrainingFormTitle => '训练与体能。';

  @override
  String get healthWeeklyProgressHeader => '每周进度';

  @override
  String get healthSparklineSoon => '迷你趋势图（即将推出）';

  @override
  String get healthTrainingProgramHeader => '训练计划';

  @override
  String get healthNoPlan => '暂无计划';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '活动 $_temp0 分钟';
  }

  @override
  String get healthBodyCompositionHeader => '身体成分';

  @override
  String get healthNoDataYet => '暂无数据。';

  @override
  String get healthStatWeight => '体重';

  @override
  String get healthStatFat => '脂肪';

  @override
  String get healthStatMuscle => '肌肉';

  @override
  String get healthWellnessTopBarLabel => '健康 · 健康状态评分';

  @override
  String get healthWellnessScoreTitle => '健康状态评分';

  @override
  String get healthDailyReadinessSubtitle => '每日准备状态';

  @override
  String get healthTotalWellness => '总体健康状态';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '可信度较低（$percent%）。部分数据缺失，例如睡眠、HRV 或活动数据。';
  }

  @override
  String get healthDomainDistribution => '领域分项';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '最近 7 天 · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return '可信度 $percent%';
  }

  @override
  String get healthScoreLoadError => '暂时无法计算评分。';

  @override
  String get healthDimFitness => '体能';

  @override
  String get healthDimStrength => '力量';

  @override
  String get healthDimSleep => '睡眠';

  @override
  String get healthDimNutrition => '营养';

  @override
  String get healthDimStress => '压力';

  @override
  String get healthDimCardio => '心血管代谢';

  @override
  String get healthHowTitle => '此评分如何计算';

  @override
  String get healthHowShrinkage =>
      '每个领域的可信度由已记录的数据量决定。低可信度领域的得分会向中性值 70 收缩，并降低其权重，避免少量数据造成虚高评分。';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return '权重 $weight% · 可信度 $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim：未纳入，数据尚不足';
  }

  @override
  String healthHowStrain(Object delta) {
    return '系统负荷调整：$delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return '恢复平衡调整：$delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0 个领域中有 $active 个数据充足 · 平均可信度 $percent%';
  }

  @override
  String get healthFactors => '影响因素';

  @override
  String get healthSuggestion => '建议';

  @override
  String get healthMedicalDisclaimer => '仅供参考，不构成医疗建议。';

  @override
  String get healthMedTopBarLabel => '健康 · 用药';

  @override
  String get healthMedSupplementHeader => '药物与补充剂';

  @override
  String get healthTodaysScheduleTitle => '今天的安排。';

  @override
  String get healthTodaysScheduleHeader => '今天的安排';

  @override
  String get healthNoMedsToday => '今天没有用药安排。';

  @override
  String get healthInteractionWarning => '相互作用警告';

  @override
  String get healthInteractionWarningBody => '镁与抗生素若在 2 小时内服用，可能发生相互作用。';

  @override
  String get healthSupplementStackHeader => '补充剂组合';

  @override
  String get healthVitalsTopBarLabel => '健康 · 生命体征';

  @override
  String get healthVitalSignalsTitle => '生命体征。';

  @override
  String get healthBloodworkTopBarLabel => '健康 · 生理 · 血液检查';

  @override
  String get healthAllMarkersTitle => '全部指标。';

  @override
  String get healthAddPanelButton => '+ 添加指标组';

  @override
  String get healthDownloadPdf => '下载为 PDF';

  @override
  String get healthShareWithDoctor => '与医生分享';

  @override
  String get healthBloodworkFooterHelp =>
      '拖放检查报告 PDF 或拍照，AI 会自动提取指标。参考范围会按各实验室进行标准化。';

  @override
  String get healthMarkerLabel => '指标';

  @override
  String get healthNoteOptionalHint => '备注（可选）';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '已保存 $marker';
  }

  @override
  String get healthMarkerSearchHint => '搜索指标…';

  @override
  String get healthMarkerNotFound => '未找到指标';

  @override
  String get healthEnterNewValue => '输入新数值';

  @override
  String get healthReferenceRange => '参考范围';

  @override
  String get bloodTrendTitle => '趋势';

  @override
  String get bloodTrendSingle => '至少需要两次检查才能查看趋势，下次检查后将在此显示曲线。';

  @override
  String get bloodTrendLatest => '最新';

  @override
  String get bloodTrendPrevious => '上一次';

  @override
  String get bloodTrendRising => '上升';

  @override
  String get bloodTrendFalling => '下降';

  @override
  String get bloodTrendStable => '稳定';

  @override
  String get bloodConsultPersistent => '最近两次检查中，此数值均超出参考范围。可以考虑咨询医疗专业人员。';

  @override
  String get bloodConsultSevere => '此数值明显超出参考范围。可以考虑咨询医疗专业人员。';

  @override
  String get bloodConsultDisclaimer => 'LifeOS 不作诊断，这只是你本人数据的摘要。有关决定请与你的医生讨论。';

  @override
  String get healthTrainingManagementTitle => '训练管理';

  @override
  String get healthAddProgram => '添加计划';

  @override
  String get healthMedsManagementTitle => '药物与补充剂';

  @override
  String get healthNutritionLabTitle => '营养实验室';

  @override
  String get healthRoutinesManagementTitle => '每日与每周例行事项';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 问卷';

  @override
  String get healthTimelineScreenTitle => '健康时间线';

  @override
  String get healthConnectScreenTitle => '健康集成';

  @override
  String get healthAnalyticsScreenTitle => '健康分析';

  @override
  String homeTopBarAreas(Object date) {
    return '5 个领域 · $date';
  }

  @override
  String get homeDomainHealth => '健康';

  @override
  String get homeDomainFinance => '财务';

  @override
  String get homeDomainEducation => '学习';

  @override
  String get homeDomainLife => '生活';

  @override
  String get homeDomainVehicle => '车辆';

  @override
  String homeVehicleWithName(Object name) {
    return '车辆 · $name';
  }

  @override
  String get homeVehicleNoneAdded => '尚未添加车辆';

  @override
  String homeVehicleService(Object date) {
    return '保养 $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '睡眠 ${hours}h';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '连续 $_temp0 天';
  }

  @override
  String get healthStringsTrainingSessions => '最近的训练';

  @override
  String get healthStringsTrainingEmpty => '还没有训练记录。';

  @override
  String get healthStringsBodyComposition => '身体成分';

  @override
  String get healthStringsBodyEmpty => '暂无身体数据。';

  @override
  String get healthStringsNutritionToday => '今日平衡';

  @override
  String get healthStringsNutritionEmpty => '今天没有饮食记录。';

  @override
  String get healthStringsMeals => '饮食';

  @override
  String get healthStringsCalories => '热量';

  @override
  String get healthStringsProtein => '蛋白质';

  @override
  String get healthStringsCarbs => '碳水化合物';

  @override
  String get healthStringsFat => '脂肪';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return '目标 $target kcal';
  }

  @override
  String get healthStringsVitals => '生命体征';

  @override
  String get healthStringsVitalsEmpty => '还没有生命体征记录。';

  @override
  String get healthStringsMedsToday => '今天的安排';

  @override
  String get healthStringsMedsEmpty => '今天没有药物。';

  @override
  String get healthStringsTaken => '已服用';

  @override
  String get healthStringsPending => '待服用';

  @override
  String get healthStringsSupplementStack => '补剂清单';

  @override
  String get healthStringsChronicTitle => '慢性病管理';

  @override
  String get healthStringsChronicIntro => '你的定期用药、测量和检查追踪，集中在一个页面。';

  @override
  String get healthStringsBodyTitle => '身体测量';

  @override
  String get healthStringsBodyRecords => '记录';

  @override
  String get healthStringsBodyNone => '还没有测量记录。';

  @override
  String get healthStringsScoreTitle => '健康分数';

  @override
  String get healthStringsComponents => '组成部分';

  @override
  String get healthStringsHowTitle => '分数如何计算';

  @override
  String get healthStringsLowConfidence => '可信度较低；分数基于不完整的数据。';

  @override
  String get healthStringsPssBody =>
      '你在聊天中回答 PSS-10：我会逐个提出 10 个问题，最后把总分展示给你确认。要开始，请在聊天中输入“我们来做 PSS-10”。这不是诊断或医学解读。';

  @override
  String get healthStringsPssSafety =>
      '如果你感到不堪重负或不安全，请在聊天中告诉我们，我们会显示求助选项。紧急情况下，请拨打当地紧急电话。';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '今天 $minutes min';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 项任务';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '目标一致度 $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个习惯',
      one: '1 个习惯',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => '领域 · 生活';

  @override
  String get lifeTopBarHabits => '生活 · 习惯';

  @override
  String get lifeTopBarQuarterlyPlan => '生活 · 季度计划';

  @override
  String get lifeTopBarGoals => '生活 · 目标';

  @override
  String get lifeTopBarCharacter => '生活 · 性格';

  @override
  String get lifeTopBarMeditation => '生活 · 冥想';

  @override
  String get lifeTopBarBreathing => '生活 · 呼吸';

  @override
  String get lifeTopBarVision => '生活 · 愿景';

  @override
  String get lifeTopBarLifestyle => '生活 · 生活方式';

  @override
  String get lifeTopBarFreedom => '生活 · 财务自由模拟器';

  @override
  String get lifeTopBarGratitude => '生活 · 感恩';

  @override
  String get lifeCenterScreenTitle => '生活中心';

  @override
  String get lifePillToday => '今天';

  @override
  String get lifePillGoals => '目标';

  @override
  String get lifePillAlignment => '目标一致度';

  @override
  String get lifePillCharacter => '性格';

  @override
  String get lifePillVision => '愿景';

  @override
  String get lifeRoleTagPsychologist => '心理学家';

  @override
  String get lifeAddLife => '添加生活事项';

  @override
  String get lifeHeroAlignmentThisMonth => '本月目标一致度';

  @override
  String get lifeTodayAlignmentQuestion => '今天你的行动与你的价值观有多一致？';

  @override
  String get lifeTodayHabits => '今天的习惯';

  @override
  String get lifeTodayJournal => '今天的日记';

  @override
  String get lifeHabitsLoading => '正在加载习惯…';

  @override
  String get lifeNoHabitsYet => '尚无习惯。';

  @override
  String get lifeAddHabit => '添加习惯';

  @override
  String get lifeGoalsLoading => '正在加载目标…';

  @override
  String get lifeNoActiveQuarterlyPlan => '暂无进行中的季度计划。';

  @override
  String get lifeCreateQuarterlyPlanCta => '创建季度计划';

  @override
  String get lifeGoalTotal => '总计';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount 个目标 · 平均 $average · 第 $week/12 周',
      one: '1 个目标 · 平均 $average · 第 $week/12 周',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => '本季度';

  @override
  String get lifeMonthlyAlignmentTrend => '每月目标一致度趋势';

  @override
  String get lifeTrendThisWeek => '本周';

  @override
  String get lifeTrendAverage => '平均';

  @override
  String get lifeTrendLastWeek => '上周';

  @override
  String get lifeTrendTwoWeeksAgo => '两周前';

  @override
  String get lifeTrendThreeWeeksAgo => '三周前';

  @override
  String get lifeTrendMonthly => '每月';

  @override
  String get lifeTrendRising => '上升';

  @override
  String get lifeTrendFalling => '下降';

  @override
  String get lifeTrendNotEnoughData => '数据尚不足';

  @override
  String get lifeCharacterEmptyMessage => '积累足够的日记和习惯数据后，你的性格特征会显示在这里。';

  @override
  String get lifeOpenCharacterFarm => '打开性格农场';

  @override
  String get lifeVisionEmptyMessage => '你尚未写下十年愿景。可以在这里描述生活各个领域中你期望的未来。';

  @override
  String get lifeOpenVisionNotebook => '打开愿景笔记本';

  @override
  String get lifeJournalHint => '今天有什么心事？';

  @override
  String get lifeSaveArrow => '保存 →';

  @override
  String get lifeJournalDefaultTitle => '日记';

  @override
  String get lifeJournalSaved => '日记已保存';

  @override
  String get lifeHubTitle => '生活 · 添加';

  @override
  String get lifeHubSubtitle => '目标、模板、工具，尽在同一菜单。';

  @override
  String get lifeHubSectionGoalMgmt => '目标与管理';

  @override
  String get lifeHubNewGoal => '新目标';

  @override
  String get lifeHubNewGoalSub => '创建 SMART 目标';

  @override
  String get lifeHubQuarterlyPlan => '季度计划';

  @override
  String get lifeHubQuarterlyPlanSub => '12 周 · 愿景 → 任务';

  @override
  String get lifeHubHabits => '习惯';

  @override
  String get lifeHubHabitsSub => '跟踪与进度';

  @override
  String get lifeHubLifeCenter => '生活中心';

  @override
  String get lifeHubLifeCenterSub => '记录今天对你重要的事情，用于计算目标一致度评分';

  @override
  String get todayQuickChipLifeCenter => '+ 生活中心';

  @override
  String get lifeHubLifestyle => '生活方式';

  @override
  String get lifeHubLifestyleSub => '从日记中提取的电影、剧集、书籍和游戏';

  @override
  String get lifeHubTemplates => '模板浏览器';

  @override
  String get lifeHubTemplatesSub => '涵盖各领域的现成计划';

  @override
  String get lifeHubSectionTemplates => '生活模板';

  @override
  String get lifeHubHabitFrameworks => '习惯框架';

  @override
  String get lifeHubMeditationPrograms => '冥想计划';

  @override
  String get lifeHubBreathingExercises => '呼吸练习';

  @override
  String get lifeHubGratitudeJournalTemplate => '感恩与日记';

  @override
  String get lifeHubGoalFrameworks => '目标框架';

  @override
  String get lifeHubSectionTools => '生活工具';

  @override
  String get lifeHubProjects => '项目';

  @override
  String get lifeHubProjectsSub => '本季度进行中的项目';

  @override
  String get lifeHubCharacterFarm => '性格农场';

  @override
  String get lifeHubCharacterFarmSub => '6 种特征 · 长期习惯';

  @override
  String get lifeHubVisionNotebook => '愿景笔记本';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10 年的梦想';

  @override
  String get lifeHubFreedomSimulator => '财务自由模拟器';

  @override
  String get lifeHubFreedomSimulatorSub => '被动收入与支出可支撑时长';

  @override
  String get lifeHubLifeJournal => '生活日记';

  @override
  String get lifeHubLifeJournalSub => '当下感受与每日反思';

  @override
  String get lifeHubBreathingSub => '练习页面';

  @override
  String get lifeHubGratitudeJournal => '感恩日记';

  @override
  String get lifeHubGratitudeJournalSub => '3 项 · 晚间仪式';

  @override
  String get lifeHubMeditationProgramsSub => '6 个计划 · 7–30 天';

  @override
  String get lifeHabitsTitle => '习惯';

  @override
  String get lifeHabitsEmptyTitle => '尚未添加习惯';

  @override
  String get lifeHabitsEmptyHint => '点击下方的 + 按钮开始';

  @override
  String get lifeHabitsAllDone => '太好了！所有习惯都已完成！';

  @override
  String get lifeHabitsKeepGoing => '继续加油，就快完成了！';

  @override
  String get lifeHabitChained => '已串联';

  @override
  String get lifeNewHabit => '新习惯';

  @override
  String get lifeHabitNameHint => '习惯名称…';

  @override
  String get lifeChooseIcon => '选择图标';

  @override
  String get lifeFrequency => '频率';

  @override
  String get lifeFreqDaily => '每天';

  @override
  String get lifeFreqWeekdays => '工作日';

  @override
  String get lifeFreqWeekends => '周末';

  @override
  String get lifeFreqCustom => '自定义';

  @override
  String get lifeFreqFlexible => '灵活';

  @override
  String get lifeWeeklyTargetLabel => '每周天数';

  @override
  String get lifeWeeklyTargetHint => '漏掉一天没关系，只按整周完成情况计算。';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '本周 $done/$target';
  }

  @override
  String get lifeAddHabitButton => '添加习惯';

  @override
  String get lifeQpEmptyTitle => '暂无进行中的季度计划';

  @override
  String get lifeQpEmptyBody => '创建一份 12 周计划，\n将精力投入真正重要的事情。';

  @override
  String get lifeQpCreateButton => '创建季度计划';

  @override
  String get lifeQpNotStarted => '计划尚未开始';

  @override
  String get lifeQpCompleted => '计划已完成';

  @override
  String get lifeQpVision => '愿景';

  @override
  String get lifeQpVisionPlaceholder => '点击填写季度愿景…';

  @override
  String get lifeQpAddFirstGoal => '点击 + 按钮添加第一个目标，最多可添加 4 个';

  @override
  String get lifeQpTimelineTitle => '12 周时间线';

  @override
  String get lifeQpVisionStatementTitle => '愿景陈述';

  @override
  String get lifeQpVisionHint => '你希望本季度围绕什么展开？';

  @override
  String get lifeSave => '保存';

  @override
  String get lifeNewGoalTitle => '新目标';

  @override
  String get lifeEditGoalTitle => '编辑目标';

  @override
  String get lifeGoalName => '目标名称';

  @override
  String get lifeDescriptionOptional => '描述（可选）';

  @override
  String get lifeModule => '模块';

  @override
  String get lifeTargetValue => '目标值';

  @override
  String get lifeUnit => '单位';

  @override
  String get lifeCurrentValue => '当前值';

  @override
  String get lifePriorityRange => '优先级（1-4）';

  @override
  String get lifeAdd => '添加';

  @override
  String get lifeUpdate => '更新';

  @override
  String get lifeModuleHealth => '健康';

  @override
  String get lifeModuleEducation => '学习';

  @override
  String get lifeModuleFinance => '财务';

  @override
  String get lifeModuleLife => '生活';

  @override
  String get lifeDeleteGoalTitle => '删除目标';

  @override
  String get lifeCancel => '取消';

  @override
  String get lifeDelete => '删除';

  @override
  String get lifeDeletePlanTitle => '删除计划';

  @override
  String get lifeDeletePlanConfirm => '确定要删除此季度计划吗？';

  @override
  String get lifeCenterDailyAlignment => '每日目标一致度';

  @override
  String get lifeCenterScoreEducation => '学习';

  @override
  String get lifeCenterScoreHealth => '健康';

  @override
  String get lifeCenterScoreFinance => '财务';

  @override
  String get lifeCenterScoreLifeCenter => '生活中心';

  @override
  String get lifeCenterScoreSleep => '睡眠';

  @override
  String get lifeCenterLongTermQuestion => '今天为长期目标做了些什么？';

  @override
  String get lifeCenterEntryHint => '例如：为考试学习 2 小时，投递 3 份求职申请…';

  @override
  String get lifeCenterCategory => '分类';

  @override
  String get lifeCenterAddEntry => '添加记录';

  @override
  String get lifeCenterNoEntries => '尚无记录，来回顾一下自己的进展吧。';

  @override
  String get lifeCenterEmptyEntryWarning => '写一点关于进展的内容';

  @override
  String get lifeGoalCreateTitle => '创建目标';

  @override
  String get lifeGoalCreateSubtitle => '定义 SMART 目标';

  @override
  String get lifeGoalInfoSection => '目标详情';

  @override
  String get lifeGoalFieldTitle => '标题';

  @override
  String get lifeGoalTitleHint => '你的目标名称';

  @override
  String get lifeGoalFieldDescription => '描述';

  @override
  String get lifeGoalDescriptionHint => '详细描述你的目标';

  @override
  String get lifeGoalCategory => '分类';

  @override
  String get lifeGoalCatHealth => '健康';

  @override
  String get lifeGoalCatFinance => '财务';

  @override
  String get lifeGoalCatEducation => '学习';

  @override
  String get lifeGoalCatCareer => '职业';

  @override
  String get lifeGoalCatRelationships => '人际关系';

  @override
  String get lifeGoalCatPersonalGrowth => '个人成长';

  @override
  String get lifeGoalTermType => '期限类型';

  @override
  String get lifeGoalTermShort => '短期';

  @override
  String get lifeGoalTermShortRange => '1-3 个月';

  @override
  String get lifeGoalTermMedium => '中期';

  @override
  String get lifeGoalTermMediumRange => '3-12 个月';

  @override
  String get lifeGoalTermLong => '长期';

  @override
  String get lifeGoalTermLongRange => '1-5 年';

  @override
  String get lifeGoalMeasurable => '可衡量的目标';

  @override
  String get lifeGoalTargetValue => '目标值';

  @override
  String get lifeGoalUnit => '单位';

  @override
  String get lifeGoalUnitHint => 'km、\$、本…';

  @override
  String get lifeGoalDeadline => '截止日期';

  @override
  String get lifeGoalPickDate => '选择日期…';

  @override
  String get lifeGoalMilestones => '里程碑';

  @override
  String get lifeGoalAddMilestone => '添加里程碑';

  @override
  String get lifeGoalPriority => '优先级';

  @override
  String get lifeGoalPriorityLow => '低';

  @override
  String get lifeGoalPriorityMedium => '中等';

  @override
  String get lifeGoalPriorityHigh => '高';

  @override
  String get lifeGoalPriorityCritical => '关键';

  @override
  String get lifeGoalCreateButton => '创建目标';

  @override
  String get lifeGoalActiveGoals => '进行中的目标';

  @override
  String get lifeMilestoneDialogTitle => '里程碑';

  @override
  String get lifeMilestoneNameHint => '子目标名称';

  @override
  String get lifeMilestoneDateOptional => '选择日期（可选）';

  @override
  String get lifeGoalEmptyTitleWarning => '请输入目标标题';

  @override
  String get lifeGoalCreated => '目标已创建';

  @override
  String get lifeLifestyleHubTitle => '生活方式中心';

  @override
  String get lifeLifestyleTabWatch => '观影';

  @override
  String get lifeLifestyleTabLibrary => '书库';

  @override
  String get lifeLifestyleTabPlay => '游戏';

  @override
  String get lifeLifestyleAddComingSoon => '即将推出：添加活动';

  @override
  String get lifeLifestyleEmptyWatch => '尚无电影或剧集';

  @override
  String get lifeLifestyleEmptyRead => '尚无书籍';

  @override
  String get lifeLifestyleEmptyPlay => '尚无游戏或爱好';

  @override
  String get lifeMeditationTitle => '冥想计划';

  @override
  String get lifeMeditationSubtitle => '从入门到进阶的引导练习';

  @override
  String get lifeMeditationSessions => '练习次数';

  @override
  String get lifeMeditationStart => '开始计划';

  @override
  String get lifeBreathingTitle => '呼吸计时器。';

  @override
  String get lifeBreathingPhaseInhale => '吸气';

  @override
  String get lifeBreathingPhaseHold => '屏息';

  @override
  String get lifeBreathingPhaseExhale => '呼气';

  @override
  String get lifeBreathingRhythm => '节奏';

  @override
  String get lifeBreathingPatternBox => '方形呼吸';

  @override
  String get lifeBreathingPatternCalm => '平静';

  @override
  String get lifeBreathingPatternBalance => '平衡';

  @override
  String get lifeBreathingPatternLong => '延长';

  @override
  String get lifeBreathingPause => '暂停';

  @override
  String get lifeBreathingResume => '继续';

  @override
  String get lifeCharacterTitle => '性格农场。';

  @override
  String get lifeCharacterAvgLast30d => '平均 · 最近 30 天';

  @override
  String get lifeCharacterFooter =>
      '性格评分根据日记、习惯、财务及心情数据的关联自动计算，无法手动编辑，而是随你的生活变化。';

  @override
  String get lifeFreedomTitle => '离财务自由还有多远？';

  @override
  String get lifeFreedomNetWorth => '净资产';

  @override
  String get lifeFreedomPassiveIncome => '被动收入';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ 月 · 股息 + 利息';

  @override
  String get lifeFreedomMonthlySpendLabel => '你希望每月支出的金额';

  @override
  String get lifeFreedomAssumptions => '假设条件';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '每月 DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '预期年回报率';

  @override
  String get lifeFreedomAssumptionInflation => '通胀';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '安全提取率';

  @override
  String get lifeFreedomAssumptionTargetCapital => '目标本金';

  @override
  String get lifeFreedomDisclaimer => '这只是估算，不构成投资建议。你可以通过调整假设条件来修改模型。';

  @override
  String get lifeGratitudeTitle => '今天的感恩。';

  @override
  String get lifeGratitudePrompt => '“今天值得感恩的 3 件事…”';

  @override
  String get lifeGratitudeHint1 => '第一件…';

  @override
  String get lifeGratitudeHint2 => '第二件…';

  @override
  String get lifeGratitudeHint3 => '第三件…';

  @override
  String get lifeGratitudeSkip => '跳过';

  @override
  String get lifeGratitudeSaved => '今天的感恩记录已保存。';

  @override
  String get lifeGratitudeLast7DaysPattern => '最近 7 天的模式';

  @override
  String get lifeVisionYear1 => '一年后。';

  @override
  String get lifeVisionYear3 => '三年后。';

  @override
  String get lifeVisionYear5 => '五年后。';

  @override
  String get lifeVisionYear10 => '十年后。';

  @override
  String get lifeVisionEdit => '编辑';

  @override
  String get lifeVisionChipFamily => '+ 家庭';

  @override
  String get lifeVisionChipPlace => '+ 地点';

  @override
  String get lifeVisionChipWork => '+ 工作';

  @override
  String get lifeVisionChipHabit => '+ 习惯';

  @override
  String get lifeVisionChipRelationship => '+ 关系';

  @override
  String get lifeVisionFooter => '愿景会用于你的目标和目标一致度面板。查看目标一致度 →';

  @override
  String get lifeProjectDetailHeader => '项目详情';

  @override
  String get lifeProjectStatus => '状态';

  @override
  String get lifeProjectCompleted => '已完成';

  @override
  String get lifeProjectInProgress => '进行中';

  @override
  String get lifeProjectMilestones => '里程碑';

  @override
  String get lifeProjectRequiredResources => '所需资源';

  @override
  String get miscVehicleTopBarLabel => '领域 · 车辆';

  @override
  String get miscVehicleHubChip => '+ 加油 / 保养 / 模板';

  @override
  String get miscVehiclePillToday => '今天';

  @override
  String get miscVehiclePillService => '保养';

  @override
  String get miscVehiclePillInsurance => '保险';

  @override
  String get miscVehiclePillFuel => '燃油';

  @override
  String get miscVehiclePillCost => '费用';

  @override
  String get miscVehiclePillVehicles => '车辆';

  @override
  String get miscVehicleHubSheetTitle => '车辆 · 添加';

  @override
  String get miscVehicleHubSheetSubtitle => '添加加油、保养、费用或保养模板。';

  @override
  String get miscVehicleSectionQuickAdd => '快速添加';

  @override
  String get miscVehicleQuickFuelTitle => '加油';

  @override
  String get miscVehicleQuickFuelSub => '升数、价格、加油站';

  @override
  String get miscVehicleQuickServiceTitle => '保养记录';

  @override
  String get miscVehicleQuickServiceSub => '机油、滤清器、零件';

  @override
  String get miscVehicleQuickExpenseTitle => '支出';

  @override
  String get miscVehicleQuickExpenseSub => '停车费、通行费、保险';

  @override
  String get miscVehicleSectionTemplates => '保养模板';

  @override
  String get miscVehicleTplScheduleTitle => '保养日程';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · 标准';

  @override
  String get miscVehicleTplByFuelTitle => '按燃料类型';

  @override
  String get miscVehicleTplByFuelSub => '适用于汽油、柴油、混合动力 / 电动车';

  @override
  String get miscVehicleTplSeasonalTitle => '换季准备';

  @override
  String get miscVehicleTplSeasonalSub => '冬季（10 月）· 夏季（3 月）';

  @override
  String get miscVehicleKpiConsumption => '油耗';

  @override
  String get miscVehicleKpiConsumptionSub => '最近 30 天平均';

  @override
  String get miscVehicleKpiThisMonth => '本月';

  @override
  String get miscVehicleKpiMonthly => '每月';

  @override
  String get miscVehicleKpiMonthlySub => '燃油 + 保养';

  @override
  String get miscProgramsTopBarLabel => '计划';

  @override
  String get miscProgramsHeroSubtitle => '跨越多天的安排，循序渐进地改变，比单一习惯带来更深入的变化。';

  @override
  String get miscSectionActive => '进行中';

  @override
  String get miscProgramUnknown => '未知';

  @override
  String get miscProgramsSectionLibrary => '资料库';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '第 $currentDay / $total 天';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get miscProgramCtaActive => '进行中';

  @override
  String get miscProgramStart => '开始计划';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ 你已开始“$name”计划';
  }

  @override
  String get miscProgramDetailTopBarLabel => '计划';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return '第 $currentDay 天 · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '已继续“$name”';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 第 $day 天已完成 · 新增 $_temp0 项例行事项';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ 第 $day 天已完成';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '已重新开始“$name”';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ 你已开始“$name”计划';
  }

  @override
  String get miscProgramStartButton => '开始计划';

  @override
  String get miscProgramSectionDays => '天数';

  @override
  String get miscProgramPauseButton => '暂停计划';

  @override
  String miscProgramPausedSnack(Object name) {
    return '“$name”已暂停，随时可以继续';
  }

  @override
  String get miscProgramAbandonTitle => '退出计划？';

  @override
  String miscProgramAbandonBody(Object name) {
    return '“$name”将停止。进度会保存，你可以随时重新开始。';
  }

  @override
  String get miscCancel => '取消';

  @override
  String get miscProgramAbandonConfirm => '退出';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '“$name”已停止';
  }

  @override
  String get miscProgramAbandonFooter => '退出计划';

  @override
  String miscProgramDayLabel(Object day) {
    return '第 $day 天';
  }

  @override
  String get miscProgramPausedBadge => '已暂停';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '“$name”目前已暂停。随时可以继续，从停下的那一天接着进行，不会丢失天数。';
  }

  @override
  String get miscProgramResumeButton => '继续';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '今天——第 $day 天';
  }

  @override
  String get miscProgramTodayDone => '今天已完成 ✓';

  @override
  String get miscProgramCompleteToday => '完成今天的事项';

  @override
  String get miscProgramFinishedBadge => '已完成';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '已完成 $_temp0 天 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => '在智能构建器中创建自己的例行事项';

  @override
  String get miscProgramRestartButton => '重新开始计划';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '第 $week 周 · 给你的信';
  }

  @override
  String get miscProgramLetterPreparing => '正在准备给你的信…';

  @override
  String get miscZRaporuTopBarLabel => '生活 · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 份报告';
  }

  @override
  String get miscZRaporuTitle => '每日 Z-Report';

  @override
  String get miscZRaporuSubtitle => '用 5 分钟总结你的一天';

  @override
  String get miscZRaporuMicroTip => '让每日 Z-Report 更连贯！最近 7 天你已提交 4 份报告。';

  @override
  String get miscZRaporuRecording => '录音中…';

  @override
  String get miscZRaporuTapToSpeak => '点击开始讲述';

  @override
  String get miscZRaporuTextHint => '也可以在此输入…';

  @override
  String get miscZRaporuExtractFields => '待提取字段';

  @override
  String get miscZRaporuModuleHealth => '健康';

  @override
  String get miscZRaporuModuleFinance => '财务';

  @override
  String get miscZRaporuModuleEducation => '学习';

  @override
  String get miscZRaporuModuleLife => '生活';

  @override
  String get miscZRaporuSubmit => '提交我的报告';

  @override
  String get miscZRaporuExtractedData => '已提取数据';

  @override
  String get miscZRaporuPreviousReports => '以往报告';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已提取 $_temp0 项数据';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => '请输入文本或录音';

  @override
  String get miscZRaporuProcessing => '正在处理报告…';

  @override
  String get miscPaywallDisclaimerHeader => '说明';

  @override
  String get miscPaywallDisclaimerBody =>
      '订阅将在每个周期结束时自动续订，你可以随时取消。付款通过 App Store / Google Play 收取。';

  @override
  String get miscPaywallRightOfWithdrawal => '撤销权';

  @override
  String get miscPaywallTermsOfUse => '使用条款';

  @override
  String get miscPaywallPrivacyNotice => '隐私说明';

  @override
  String get miscPaywallFree => '免费';

  @override
  String get miscPaywallProductUnavailable => '暂时无法从商店获取所选产品，请几秒后重试。';

  @override
  String get miscPaywallPurchasePending => '你的购买正在等待批准，确认后会通知你。';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '恢复失败：$error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain 是 Premium 功能';
  }

  @override
  String get miscPaywallLockedBody => '开始订阅，解锁全部领域并使用高级分析功能。';

  @override
  String get miscPaywallUpgrade => '升级';

  @override
  String get miscWeeklyTopBarLabel => '生活 · 反思';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => '本周要点';

  @override
  String get miscWeeklyAiRoleTag => '反思 · AI';

  @override
  String get miscWeeklySectionRetreat => '每周反思';

  @override
  String get miscErrorStateTitle => '出现了问题';

  @override
  String get onboardingConsentDialogTitle => '最后确认';

  @override
  String get onboardingConsentIntro => '开始使用 LifeOS 前，我们需要你确认以下事项：';

  @override
  String get onboardingConsentPrivacyTitle => '我已阅读并接受隐私政策';

  @override
  String get onboardingConsentPrivacyLink => '阅读隐私政策';

  @override
  String get onboardingConsentTermsTitle => '我接受使用条款';

  @override
  String get onboardingConsentTermsLink => '阅读条款';

  @override
  String get onboardingConsentAiTitle => '启用 AI 功能（你的查询将由 AI 服务处理）';

  @override
  String get onboardingConsentAiHint => '你的历史数据不会用于训练 AI。之后可在“我 → 隐私”中关闭。';

  @override
  String get onboardingConsentSyncTitle => '云同步（可选）';

  @override
  String get onboardingConsentSyncHint => '用于在设备间同步。如果你愿意，也可以保持关闭。';

  @override
  String get onboardingConsentCancelButton => '取消';

  @override
  String get onboardingConsentConfirmButton => '确认并开始';

  @override
  String get onboardingRecoTopBar => '为你推荐';

  @override
  String get onboardingRecoTitle => '从哪里开始？';

  @override
  String get onboardingRecoSubtitle => '选择一个领域，我会推荐有科学依据的入门组合。';

  @override
  String get onboardingRecoFocusSleep => '改善睡眠';

  @override
  String get onboardingRecoFocusFitness => '活动';

  @override
  String get onboardingRecoFocusMind => '心理 / 压力';

  @override
  String get onboardingRecoFocusLearning => '学习 / 专注';

  @override
  String get onboardingRecoFocusNutrition => '营养';

  @override
  String get onboardingRecoFocusNewHabit => '新习惯';

  @override
  String get onboardingRecoSeededNote => '根据你的入门问卷答案选定，可按需要更改。';

  @override
  String get onboardingRecoDailyTimeLabel => '每日用时';

  @override
  String get onboardingRecoTimeLow => '轻量 · 5 分钟';

  @override
  String get onboardingRecoTimeMedium => '适中 · 15 分钟';

  @override
  String get onboardingRecoTimeHigh => '充裕 · 45 分钟';

  @override
  String get onboardingRecoStructureTitle => '我想参加引导计划';

  @override
  String get onboardingRecoStructureSubtitle => '添加一个为期多天、循序渐进的旅程。';

  @override
  String get onboardingRecoForYouLabel => '为你精选';

  @override
  String get onboardingRecoProgramLabel => '计划';

  @override
  String get onboardingRecoProgramSubtitle => '引导旅程';

  @override
  String get onboardingRecoRoutinesLabel => '例行事项';

  @override
  String get onboardingRecoAddAllButton => '全部添加';

  @override
  String get onboardingRecoSkip => '暂时跳过';

  @override
  String get onboardingPersonaHeaderLabel => '身份选择';

  @override
  String get onboardingPersonaTitle => '你是谁？';

  @override
  String get onboardingPersonaSubtitle =>
      '你的选择将帮助 LifeOS 围绕你进行设置，调整仪表盘、默认目标和 AI 建议。';

  @override
  String get onboardingPersonaConfirmEmpty => '选择身份';

  @override
  String get onboardingPersonaConfirmSelected => '确认我的身份 →';

  @override
  String get onboardingPersonaAthleteTitle => '运动员';

  @override
  String get onboardingPersonaAthleteTagline => '表现、恢复、训练';

  @override
  String get onboardingPersonaProfessionalTitle => '职场人士';

  @override
  String get onboardingPersonaProfessionalTagline => '效率、财务、平衡';

  @override
  String get onboardingPersonaStudentTitle => '学生';

  @override
  String get onboardingPersonaStudentTagline => '学习、记忆卡、专注';

  @override
  String get onboardingPersonaParentTitle => '家长';

  @override
  String get onboardingPersonaParentTagline => '家庭、例行事项、规划';

  @override
  String get onboardingPersonaRetireeTitle => '退休人士';

  @override
  String get onboardingPersonaRetireeTagline => '健康、社交、爱好';

  @override
  String get onboardingPersonaEntrepreneurTitle => '创业者';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR、指标、增长';

  @override
  String get onboardingPersonaCustomTitle => '自定义';

  @override
  String get onboardingPersonaCustomTagline => '启用全部仪表盘，自行设置';

  @override
  String get onboardingHealthAppBarTitle => '健康档案';

  @override
  String get onboardingHealthStep1Title => '基本信息';

  @override
  String get onboardingHealthStep1Desc => '我们需要这些信息来准确计算你的 BMR 和 TDEE。';

  @override
  String get onboardingHealthFillAllError => '请填写所有字段';

  @override
  String get onboardingHealthGenderMale => '男';

  @override
  String get onboardingHealthGenderFemale => '女';

  @override
  String get onboardingHealthFieldAge => '年龄';

  @override
  String get onboardingHealthFieldHeight => '身高';

  @override
  String get onboardingHealthFieldWeight => '体重';

  @override
  String get onboardingHealthStep2Title => '病史';

  @override
  String get onboardingHealthStep2Desc => '是否有现患疾病、过敏或正在使用的药物？';

  @override
  String get onboardingHealthAddMedicalItem => '添加医疗记录（可选）';

  @override
  String get onboardingHealthStep3Title => '主要目标';

  @override
  String get onboardingHealthStep3Desc => '你希望实现什么？';

  @override
  String get onboardingHealthGoalCut => '减脂';

  @override
  String get onboardingHealthGoalBulk => '增重';

  @override
  String get onboardingHealthGoalMaintain => '保持';

  @override
  String get onboardingHealthGoalRecomp => '体态重塑';

  @override
  String get onboardingHealthStep4Title => '活动水平';

  @override
  String get onboardingHealthStep4Desc => '你平时的活动量如何？';

  @override
  String get onboardingHealthActivitySedentary => '久坐（1.2）';

  @override
  String get onboardingHealthActivityLight => '轻度（1.375）';

  @override
  String get onboardingHealthActivityModerate => '中度（1.55）';

  @override
  String get onboardingHealthActivityActive => '活跃（1.725）';

  @override
  String get onboardingHealthStep5Title => '饮食偏好';

  @override
  String get onboardingHealthStep5Desc => '你希望如何分配宏量营养素？';

  @override
  String get onboardingHealthDietBalanced => '均衡';

  @override
  String get onboardingHealthDietHighProtein => '高蛋白';

  @override
  String get onboardingHealthDietLowCarb => '低碳水';

  @override
  String get onboardingHealthStep6Title => '训练安排';

  @override
  String get onboardingHealthStep6Desc => '确定每周的分化训练安排。';

  @override
  String get onboardingHealthStep6Placeholder => '训练安排草稿…暂时请点“下一步”。';

  @override
  String get onboardingHealthStep7Title => '动作构建器';

  @override
  String get onboardingHealthStep7Desc => '为每天选择训练动作。';

  @override
  String get onboardingHealthStep7Placeholder => '制定例行训练…点“下一步”继续设置有氧运动';

  @override
  String get onboardingHealthStep8Title => '有氧运动目标';

  @override
  String get onboardingHealthStep8Desc => '每周目标分钟数。';

  @override
  String get onboardingHealthFieldMinPerWeek => '分钟 / 周';

  @override
  String get onboardingHealthStep9Title => '饮水目标';

  @override
  String get onboardingHealthStep9Desc => '我们建议每公斤体重摄入 35 ml。';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / 天';

  @override
  String get onboardingHealthStep10Title => '睡眠目标';

  @override
  String get onboardingHealthStep10Desc => '争取每晚睡 7–9 小时。';

  @override
  String get onboardingHealthFieldHours => '小时';

  @override
  String get onboardingHealthStep11Title => '检查并构建引擎';

  @override
  String get onboardingHealthStep11Desc => '以下是计算出的基础数值。';

  @override
  String get onboardingHealthSummaryGoal => '目标';

  @override
  String get onboardingHealthSummaryTargetCalories => '目标热量';

  @override
  String get onboardingHealthSummaryProtein => '蛋白质';

  @override
  String get onboardingHealthSummaryFat => '脂肪';

  @override
  String get onboardingHealthSummaryCarbs => '碳水';

  @override
  String get onboardingHealthSubmitBuilding => '正在构建…';

  @override
  String get onboardingHealthSubmitButton => '完成设置';

  @override
  String get onboardingWizardBack => '返回';

  @override
  String get onboardingFinanceAppBarTitle => '财务设置';

  @override
  String get onboardingFinanceSkip => '跳过';

  @override
  String get onboardingFinanceStep1Title => '收入类型';

  @override
  String get onboardingFinanceStep1Subtitle => '你的主要收入来源是什么？';

  @override
  String get onboardingFinanceIncomeSalary => '工资';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '自雇';

  @override
  String get onboardingFinanceIncomeMixed => '混合';

  @override
  String get onboardingFinancePayFreqLabel => '发薪频率';

  @override
  String get onboardingFinancePayWeekly => '每周';

  @override
  String get onboardingFinancePayBiweekly => '每两周';

  @override
  String get onboardingFinancePayMonthly => '每月';

  @override
  String get onboardingFinanceStep2Title => '月度金额';

  @override
  String get onboardingFinanceStep2Subtitle => '请输入每月的大致金额。';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '月收入';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '每月固定支出';

  @override
  String get onboardingFinanceDailyNetBudget => '每日净预算';

  @override
  String get onboardingFinanceStep3Title => '财务义务';

  @override
  String get onboardingFinanceStep3Subtitle => '你是否有未偿债务或持续的财务义务？';

  @override
  String get onboardingFinanceDebtNo => '无债务';

  @override
  String get onboardingFinanceDebtYes => '有债务';

  @override
  String get onboardingFinanceObligationLabel => '义务水平';

  @override
  String get onboardingFinanceLevelLow => '低';

  @override
  String get onboardingFinanceLevelMedium => '中等';

  @override
  String get onboardingFinanceLevelHigh => '高';

  @override
  String get onboardingFinanceStep4Title => '风险偏好';

  @override
  String get onboardingFinanceStep4Subtitle => '你对投资风险的接受程度如何？';

  @override
  String get onboardingFinanceRiskConservative => '保守型';

  @override
  String get onboardingFinanceRiskBalanced => '均衡';

  @override
  String get onboardingFinanceRiskAggressive => '进取型';

  @override
  String get onboardingFinanceHorizonLabel => '投资期限';

  @override
  String get onboardingFinanceHorizonShort => '短期（少于 2 年）';

  @override
  String get onboardingFinanceHorizonMedium => '中期（2–5 年）';

  @override
  String get onboardingFinanceHorizonLong => '长期（5 年以上）';

  @override
  String get onboardingFinanceStep5Title => '投资组合';

  @override
  String get onboardingFinanceStep5Subtitle => '如有需要，可添加现有资产。此步骤可以跳过。';

  @override
  String get onboardingFinanceAddAsset => '添加资产';

  @override
  String get onboardingFinanceStep6Title => '储蓄目标';

  @override
  String get onboardingFinanceStep6Subtitle => '设定你的财务目标。';

  @override
  String get onboardingFinanceSavingsRate => '储蓄率';

  @override
  String get onboardingFinanceEmergencyFund => '应急基金';

  @override
  String get onboardingFinanceMonthlySavings => '每月储蓄';

  @override
  String get onboardingFinanceEmergencyFundTarget => '应急基金目标';

  @override
  String get onboardingFinanceStep7Title => '检查并创建';

  @override
  String get onboardingFinanceStep7Subtitle => '你的财务环境已准备就绪。';

  @override
  String get onboardingFinanceSubmitButton => '完成设置';

  @override
  String get onboardingFinanceSummaryIncomeType => '收入类型';

  @override
  String get onboardingFinanceSummaryPayFreq => '发薪频率';

  @override
  String get onboardingFinanceSummaryFixedExpense => '固定支出';

  @override
  String get onboardingFinanceSummaryRiskProfile => '风险偏好';

  @override
  String get onboardingFinanceSummaryHorizon => '期限';

  @override
  String get onboardingFinanceSummaryAssets => '资产';

  @override
  String get onboardingFinanceSummaryTargetSavings => '目标储蓄';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '添加资产';

  @override
  String get onboardingFinanceAssetFieldType => '类型';

  @override
  String get onboardingFinanceAssetFieldName => '名称（可选）';

  @override
  String get onboardingFinanceDialogCancel => '取消';

  @override
  String get onboardingFinanceDialogAdd => '添加';

  @override
  String get routinesTopBarTitle => '我的例行事项';

  @override
  String get routinesNewFab => '新建例行事项';

  @override
  String get routinesModuleAll => '全部';

  @override
  String get routinesModuleHealth => '健康';

  @override
  String get routinesModuleLife => '生活';

  @override
  String get routinesModuleEducation => '学习';

  @override
  String get routinesModuleFinance => '财务';

  @override
  String get routinesActiveHeading => '进行中的例行事项';

  @override
  String get routinesSearchHint => '搜索例行事项…';

  @override
  String get routinesNoFilterMatch => '没有符合筛选条件的例行事项';

  @override
  String get routinesEmptyTitle => '你还没有例行事项';

  @override
  String get routinesEmptySubtitle => '从模板库中选择，或从零开始创建。';

  @override
  String get routinesBrowseTemplates => '浏览模板';

  @override
  String get routinesDeleteDialogTitle => '删除例行事项？';

  @override
  String get routinesCancel => '取消';

  @override
  String get routinesDelete => '删除';

  @override
  String get routinesGentleStreakTooltip => '宽松连续记录：允许跳过 1 次';

  @override
  String get routinesCompleteTodayTooltip => '完成今天的事项';

  @override
  String get routinesDetailTopBarTitle => '例行事项';

  @override
  String get routinesPillCritical => '关键';

  @override
  String get routinesPillGentleStreak => '宽松连续记录';

  @override
  String get routinesPillStrictStreak => '严格连续记录';

  @override
  String get routinesHeatmapSectionLabel => '最近 12 周';

  @override
  String get routinesConsistencySectionLabel => '坚持程度 · 7 天平均';

  @override
  String get routinesEditButton => '编辑';

  @override
  String get routinesCompleteTodayButton => '完成今天的事项';

  @override
  String get routinesDeleteRoutineButton => '删除例行事项';

  @override
  String get routinesTemplateSourceLabel => '模板来源';

  @override
  String get routinesIdentityLabel => '身份 · 动机';

  @override
  String get routinesNotesLabel => '备注';

  @override
  String get routinesConsistencyChartEmpty => '完成几天后，这里会显示你的坚持曲线。';

  @override
  String get routinesBuilderEditTopBar => '编辑';

  @override
  String get routinesBuilderNewTopBar => '新建例行事项';

  @override
  String get routinesBuilderEditHeading => '编辑例行事项';

  @override
  String get routinesBuilderNewHeading => '从零创建例行事项';

  @override
  String get routinesBuilderEditSubtitle => '更新此例行事项的字段。以往完成记录会保留。';

  @override
  String get routinesBuilderNewSubtitle => '不使用模板，添加自己的事项。所有设置都在同一屏幕。';

  @override
  String get routinesBuilderNameLabel => '名称';

  @override
  String get routinesBuilderNameHint => '例如：晨间冥想 10 分钟';

  @override
  String get routinesBuilderIdentityLabel => '身份 · 动机（可选）';

  @override
  String get routinesBuilderIdentityHelp => '这项例行事项会让你成为怎样的人？基于身份的习惯更容易持久。';

  @override
  String get routinesBuilderIdentityHint => '例如：我想成为健康、自律的人';

  @override
  String get routinesBuilderTrackTypeLabel => '如何记录？';

  @override
  String get routinesKindCheckbox => '勾选';

  @override
  String get routinesKindQuantity => '计数';

  @override
  String get routinesKindDuration => '时长（分钟）';

  @override
  String get routinesKindTargetByDate => '截止日期';

  @override
  String get routinesKindAvoid => '戒除';

  @override
  String get routinesHealthSourceSteps => '步数';

  @override
  String get routinesHealthSourceSleep => '睡眠';

  @override
  String get routinesHealthSourceWorkout => '锻炼';

  @override
  String get routinesModuleLifeChip => '生活';

  @override
  String get routinesWeekdayMon => '周一';

  @override
  String get routinesWeekdayTue => '周二';

  @override
  String get routinesWeekdayWed => '周三';

  @override
  String get routinesWeekdayThu => '周四';

  @override
  String get routinesWeekdayFri => '周五';

  @override
  String get routinesWeekdaySat => '周六';

  @override
  String get routinesWeekdaySun => '周日';

  @override
  String get routinesBuilderNotFoundSnack => '未找到例行事项';

  @override
  String get routinesBuilderNameRequiredSnack => '请为例行事项命名';

  @override
  String get routinesBuilderPickDaySnack => '请至少选择一天';

  @override
  String get routinesAvoidExplainer =>
      '戒除类例行事项：避免不想做的事（饮酒、看屏幕、吸烟等）。每天未做时进行标记，连续记录会统计“未做天数”。';

  @override
  String get routinesTargetHint3 => '目标（例如：3）';

  @override
  String get routinesUnitHintGlass => '单位（例如：杯）';

  @override
  String get routinesDurationHint20 => '时长，单位为分钟（例如：20）';

  @override
  String get routinesTargetHint5 => '目标（例如：5）';

  @override
  String get routinesUnitHintKg => '单位（例如：kg）';

  @override
  String get routinesPickEndDate => '选择结束日期';

  @override
  String get routinesHealthAutoLabel => '根据健康数据自动完成（可选）';

  @override
  String get routinesHealthStepsExplainer =>
      '每日步数超过 7,000 步时，Apple Health / Health Connect 会自动标记完成。将在设备上请求权限。';

  @override
  String get routinesHealthSleepExplainer =>
      '夜间睡眠超过 6 小时（360 分钟）时，此事项会自动完成。将在设备上请求权限。';

  @override
  String get routinesHealthWorkoutExplainer => '当天有训练记录时，此事项会自动完成。将在设备上请求权限。';

  @override
  String get routinesAreaLabel => '哪个领域？';

  @override
  String get routinesFrequencyLabel => '频率';

  @override
  String get routinesFreqDailySegment => '每天';

  @override
  String get routinesFreqSpecificDaysSegment => '指定日期';

  @override
  String get routinesDescriptionLabel => '描述（可选）';

  @override
  String get routinesDescriptionHint => '例如：每天起床后立即进行';

  @override
  String get routinesReminderLabel => '提醒';

  @override
  String get routinesReminderNone => '无提醒（添加一个）';

  @override
  String routinesReminderSuggestion(Object time) {
    return '你通常在 $time 左右记录';
  }

  @override
  String get routinesReminderUseSuggestion => '使用';

  @override
  String get routinesCriticalLabel => '关键例行事项';

  @override
  String get routinesCriticalSub => '跳过此事项会让当天获得“完成一半”的评分';

  @override
  String get routinesGentleStreakLabel => '宽松连续记录';

  @override
  String get routinesGentleStreakSub => '开启：允许跳过 1 次。关闭：严格模式，漏一次就会重置连续记录。';

  @override
  String get routinesSaveChangesButton => '保存更改';

  @override
  String get routinesSaveRoutineButton => '保存例行事项';

  @override
  String get routinesInsightsTopBar => '洞察';

  @override
  String get routinesInsightsEmpty => '还没有例行事项。添加并完成几项后，这里会显示洞察。';

  @override
  String get routinesInsightsHeading => '例行事项洞察';

  @override
  String get routinesStatActive => '进行中的例行事项';

  @override
  String get routinesStatTotalCompletions => '完成总次数';

  @override
  String get routinesStatLast30 => '最近 30 天';

  @override
  String get routinesStatConsistency => '坚持程度';

  @override
  String get routinesInsightMostConsistent => '坚持最稳定的事项';

  @override
  String get routinesInsightStrongestWeekday => '表现最好的一天';

  @override
  String get routinesModuleBreakdownLabel => '模块分布';

  @override
  String get routinesHealthSectionLabel => '健康';

  @override
  String get routinesHealthSyncDescription =>
      '从 Apple Health / Health Connect 读取步数、睡眠和训练数据，自动完成匹配的例行事项。将在设备上请求权限。';

  @override
  String get routinesHealthSyncFailed => '无法读取健康数据，需要在设备上授予权限。';

  @override
  String get routinesHealthSyncNoMatch => '未找到可用于完成事项的匹配健康数据。';

  @override
  String get routinesHealthSyncBusy => '正在同步…';

  @override
  String get routinesHealthSyncButton => '同步健康数据';

  @override
  String get routinesValueCheckInEnterValue => '输入今天的数值';

  @override
  String get routinesValueCheckInValueHint => '数值';

  @override
  String get routinesValueCheckInNoteHint => '备注（可选）';

  @override
  String get routinesValueCheckInInvalidNumber => '请输入有效数字';

  @override
  String get routinesValueCheckInCancel => '取消';

  @override
  String get routinesSaveButton => '保存';

  @override
  String get routinesTodaySectionLabel => '我的例行事项';

  @override
  String get routinesTodaySeeAll => '查看全部';

  @override
  String get routinesTodayEmptyTitle => '你还没有例行事项';

  @override
  String get routinesTodayEmptySubtitle => '从模板库中选择，或创建自己的例行事项';

  @override
  String get routinesTodayGentleStreakTooltip => '宽松连续记录';

  @override
  String get routinesTodayCompleteTooltip => '完成';

  @override
  String get routinesMonthJan => '1 月';

  @override
  String get routinesMonthFeb => '2 月';

  @override
  String get routinesMonthMar => '3 月';

  @override
  String get routinesMonthApr => '4 月';

  @override
  String get routinesMonthMay => '5 月';

  @override
  String get routinesMonthJun => '6 月';

  @override
  String get routinesMonthJul => '7 月';

  @override
  String get routinesMonthAug => '8 月';

  @override
  String get routinesMonthSep => '9 月';

  @override
  String get routinesMonthOct => '10 月';

  @override
  String get routinesMonthNov => '11 月';

  @override
  String get routinesMonthDec => '12 月';

  @override
  String get settingsTopBarTitle => '设置';

  @override
  String get settingsHeroTitle => '我。';

  @override
  String get settingsSectionProfile => '个人资料';

  @override
  String get settingsRowIdentityTitle => '你的身份';

  @override
  String get settingsRowIdentitySub => '身体指标、目标、睡眠时段';

  @override
  String get settingsRowArchivedCategoriesTitle => '已归档分类';

  @override
  String get settingsRowArchivedCategoriesSub => '查看并恢复已归档内容';

  @override
  String get settingsRowMentorPersonaTitle => '导师风格';

  @override
  String get settingsRowMentorPersonaSub => '选择 AI 指导的语气';

  @override
  String get settingsRowAiMemoryTitle => 'AI 记忆';

  @override
  String get settingsRowAiMemorySub => 'AI 记住的关于你的信息';

  @override
  String get settingsRowRoutinesTitle => '我的例行事项';

  @override
  String get settingsRowRoutinesSub => '查看、完成和编辑进行中的例行事项';

  @override
  String get settingsRowInsightsTitle => '洞察';

  @override
  String get settingsRowInsightsSub => '坚持程度、最稳定的事项、模块分布';

  @override
  String get settingsRowBrainSetupTitle => '大脑初始化';

  @override
  String get settingsRowBrainSetupSub => '将健康档案、当前与理想自我、目标导入大脑';

  @override
  String get settingsRowBrainInsightsTitle => '大脑洞察';

  @override
  String get settingsRowBrainInsightsSub => '跨领域关联，并向大脑提出个人问题';

  @override
  String get settingsRowZReportTitle => 'Z-Report（每日）';

  @override
  String get settingsRowZReportSub => '每晚用语音或文字将一天记录到大脑中';

  @override
  String get settingsRowBrainSettingsTitle => '大脑设置';

  @override
  String get settingsRowBrainSettingsSub => '隐私及重置大脑';

  @override
  String get settingsRowProgramsTitle => '计划';

  @override
  String get settingsRowProgramsSub => '多日计划，例如 21 天晨间重启';

  @override
  String get settingsSectionFinance => '财务';

  @override
  String get settingsRowCategoryRulesTitle => '自动分类规则';

  @override
  String get settingsRowCategoryRulesSub => '商家 → 分类分配';

  @override
  String get settingsRowSubscriptionsTitle => '订阅';

  @override
  String get settingsRowSubscriptionsSub => '追踪使用中及闲置的订阅';

  @override
  String get settingsSectionAccount => '账户';

  @override
  String get settingsRowSignInTitle => '登录 / 注册';

  @override
  String get settingsRowSignInSub => '用于云同步';

  @override
  String get settingsRowSignOutTitle => '退出登录';

  @override
  String get settingsRowSignOutSub => '此设备将停止云同步';

  @override
  String get settingsSignOutDialogTitle => '退出登录？';

  @override
  String get settingsSignOutDialogBody => '本地数据将保留在此设备上。再次登录前，云同步将暂停。';

  @override
  String get settingsSignedOutSnack => '已退出登录。';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      '已在此设备上退出登录，但无法确认服务器会话已撤销。';

  @override
  String get settingsSignOutProviderBlockedSnack => '无法移除提供方凭证。请再次尝试退出登录。';

  @override
  String get settingsRowPlansTitle => '方案 / 升级';

  @override
  String get settingsRowPlansSub => '免费版 / Premium · 商店选项';

  @override
  String get settingsSectionData => '数据';

  @override
  String get settingsRowCategoriesTitle => '分类';

  @override
  String get settingsRowCategoriesSub => '使用中及已归档的追踪分类';

  @override
  String get settingsRowTrackersTitle => '自定义测量';

  @override
  String get settingsRowTrackersSub => '用自己的每日指标追踪任何事项';

  @override
  String get settingsRowTemplateLibraryTitle => '模板库';

  @override
  String get settingsRowTemplateLibrarySub => '60 个以上现成计划 · 训练、饮食、财务、习惯';

  @override
  String get settingsRowSyncNowTitle => '立即同步';

  @override
  String get settingsRowSyncNowSub => '手动与云端同步';

  @override
  String get settingsSyncStartedSnack => '同步已开始。';

  @override
  String get settingsSyncDoneSnack => '同步完成，数据已更新。';

  @override
  String get settingsSyncHeldSub => '有些记录被暂缓——点按查看';

  @override
  String get settingsSyncHeldDialogTitle => '暂缓的记录';

  @override
  String get settingsSyncHeldDialogBody =>
      '此设备离线超过 30 天，因此服务器上已不存在的部分记录没有上传——可能已在其他设备上被删除。重新同步会先在此设备保存备份，再从服务器加载完整状态（以服务器为准，已删除的记录保持删除），并重新发送你尚未发送的更改。对在别处已删除记录的更改会被丢弃。';

  @override
  String get settingsSyncResyncAction => '重新同步';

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
    return '重新同步完成：已重新发送 $_temp0 项更改，因记录在别处已删除而丢弃 $_temp1 项。备份保留在此设备上。';
  }

  @override
  String get syncBackupsTitle => '同步备份';

  @override
  String get syncBackupsIntro =>
      '每次重新同步前，未发送的更改和暂缓的记录会保存在此设备上。恢复会将它们写回并重新发送；备份会保留。';

  @override
  String get syncBackupsEmpty => '暂无备份。首次重新同步时会出现在这里。';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 条记录';
  }

  @override
  String syncBackupsMore(Object count) {
    return '另有 $count 条';
  }

  @override
  String get syncBackupsRestoreAction => '恢复';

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
    return '已恢复 $_temp0 条记录，跳过 $_temp1 条（已永久删除或缺少其测量）。';
  }

  @override
  String get syncBackupsConfirmBody =>
      '恢复会覆盖这些记录在此设备上的当前版本，同步后也会覆盖你其他设备上的版本。要继续吗？';

  @override
  String get settingsSyncBackupsRowTitle => '同步备份';

  @override
  String get settingsSyncBackupsRowSub => '重新同步前保存的记录';

  @override
  String get settingsSyncQuotaSnack =>
      '云存储已满。新记录和变长的更改只保存在此设备上。要腾出空间，请在归档中心中永久删除分类。其他设备上的更改仍会同步过来。';

  @override
  String get settingsSyncTooLargeSnack => '有一条记录太大，无法同步。它会保留在此设备上，不影响其他记录。';

  @override
  String get settingsSyncQuotaRowSub => '云存储已满：新记录保存在此设备上';

  @override
  String get settingsSyncPausedSub => '同步已在我们这边暂停。你的数据在此设备上是安全的';

  @override
  String get settingsSyncPausedSnack =>
      '同步已在我们这边暂停一段时间。你的数据在此设备上是安全的，没有丢失任何内容。稍后会自动继续。';

  @override
  String get syncReviewTitle => '在两台设备上更改';

  @override
  String syncReviewRowSub(int count) {
    return '待查看：$count';
  }

  @override
  String get syncReviewIntro =>
      '你的两台设备更改了同一条记录，或者此设备无法读取自己的版本。采用的版本排在前面。另一个版本保留在这里，在你看过 30 天后移除。';

  @override
  String get syncReviewClock => '哪个更晚由设备的时钟决定。如果其中一个时钟不准，可能会采用错误的版本。';

  @override
  String get syncReviewSeenBefore => '已看过';

  @override
  String get syncReviewMore => '两个版本还有此处未显示的差异，例如图标、颜色或频率。';

  @override
  String get syncReviewEmpty => '没有需要查看的内容。';

  @override
  String get syncReviewCounts => '已采用此版本';

  @override
  String get syncReviewOther => '未采用此版本';

  @override
  String get syncReviewThisDevice => '此设备';

  @override
  String get syncReviewOtherDevice => '其他设备';

  @override
  String get syncReviewDeleted => '已删除';

  @override
  String get syncReviewSeen => '我已查看';

  @override
  String syncReviewDropped(int count) {
    return '因列表已满而不再保留的旧版本：$count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return '由更新版本的 LifeOS 保存：$count。更新应用即可查看。';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return '无法读取：$count。它们仍在服务器上，我们会重试。';
  }

  @override
  String get syncRefusedNotYours => '未显示属于其他账户的记录。';

  @override
  String get syncUpdateAppSnack => '同步完成。部分记录需要更新版本的 LifeOS：请更新应用。';

  @override
  String get settingsRowExportTitle => '导出';

  @override
  String get settingsRowExportSub => '下载 JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => '医生报告（PDF）';

  @override
  String get settingsRowDoctorReportSub => '分享简明的健康数据摘要';

  @override
  String get doctorReportPeriodTitle => '报告时间段';

  @override
  String get doctorReportPeriod7 => '最近 7 天';

  @override
  String get doctorReportPeriod30 => '最近 30 天';

  @override
  String get doctorReportPeriod90 => '最近 90 天';

  @override
  String get doctorReportNote => 'PDF 将以英语生成，方便与临床医生分享。除非你选择分享，否则数据不会离开设备。';

  @override
  String get doctorReportGenerate => '生成并分享';

  @override
  String get settingsRowBackupTitle => '备份';

  @override
  String get settingsRowBackupSub => '本地部分备份';

  @override
  String get settingsRowArchiveTitle => '归档';

  @override
  String get settingsRowArchiveSub => '全部月度报告';

  @override
  String get settingsSectionDiagnostics => '诊断';

  @override
  String get settingsRowDiagnosticsTitle => '诊断';

  @override
  String get settingsRowDiagnosticsSub => '应用日志、崩溃报告';

  @override
  String get settingsRowHealthLogsTitle => '应用日志';

  @override
  String get settingsRowHealthLogsSub => '详细的应用技术日志';

  @override
  String get settingsRowPrivacyTitle => '隐私';

  @override
  String get settingsRowPrivacySub => '数据控制及可选的崩溃报告';

  @override
  String get settingsRowPrivacyPolicyTitle => '隐私政策';

  @override
  String get settingsRowPrivacyPolicySub => '数据使用、GDPR、KVKK';

  @override
  String get settingsRowTermsTitle => '使用条款';

  @override
  String get settingsRowTermsSub => '服务条款、订阅规则';

  @override
  String get settingsSectionAccountActions => '账户操作';

  @override
  String get settingsRowDeleteAccountTitle => '永久删除我的账户';

  @override
  String get settingsRowDeleteAccountSub => '请求在线删除，并清除此设备上该账户的数据。';

  @override
  String get settingsAppFooter => 'LifeOS · 离线优先的个人生活操作系统。';

  @override
  String get settingsDeleteDialogTitle => '删除账户';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => '删除账户后，将发生以下情况：';

  @override
  String get settingsDeleteDialogBulletData =>
      '• 应用会先请求我们的服务器删除你的在线账户和已同步的记录。只有在服务器确认删除后，应用才会清除此设备上该账户的数据；这部手机上的访客区域和其他账户会保留。如果手机上没有其他人的数据，手机上的所有内容都会被清除，应用将从初始设置流程重新开始。如果应用无法确认这一点，则只清除该账户的数据。旧版应用留下的、不属于任何账户的文件，在其他人仍使用这部手机时会保留。如果删除失败或无法确认，此设备上不会清除任何记录（你自己为外部数据服务输入的密钥会先被移除）；你会看到仍保留的内容，并可以重试。';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 如果有有效订阅，你还必须单独在 App Store / Play 中取消订阅。';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• 此操作无法撤销。';

  @override
  String get settingsDeleteConfirmPrompt => '请在下方输入“DELETE”以确认：';

  @override
  String get settingsCancelButton => '取消';

  @override
  String get settingsDeleteAccountButton => '删除我的账户';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle => '尚未确认在线账户删除';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      '此设备上的数据已清除。我们无法确认在线账户及云端数据已删除，它们可能仍然存在。请重新登录以请求删除，或通过隐私政策中的联系方式联系支持。';

  @override
  String get settingsAccountDeletedSnack => '你的账户已删除。正在退出登录…';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return '无法删除账户：$error';
  }

  @override
  String get settingsDialogDismissButton => '关闭';

  @override
  String get settingsDialogConfirmButton => '确定';

  @override
  String get settingsDomainFinance => '财务';

  @override
  String get settingsDomainLife => '生活';

  @override
  String get settingsDomainHealth => '健康';

  @override
  String get settingsDomainVehicle => '车辆';

  @override
  String get settingsDomainCalendar => '日历';

  @override
  String get settingsDomainEducation => '学习';

  @override
  String get settingsMemoryHero => 'AI 记住的信息。';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已保存 $_temp0 条信息';
  }

  @override
  String get settingsMemoryComposerHint => '添加新信息…';

  @override
  String get settingsMemorySaveUnconfirmed => '无法确认保存是否成功。你的输入仍然保留。';

  @override
  String get settingsMemoryDeleteUnconfirmed => '无法确认删除是否成功。';

  @override
  String get settingsMemoryAddPreviewNoAi => '我会按原文保存，不添加分类。';

  @override
  String settingsMemoryFilterAll(Object count) {
    return '全部 · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return '健康 · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return '财务 · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '学习 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return '生活 · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '车辆 · $count';
  }

  @override
  String get settingsMemoryFooter => '这里是你保存的笔记，可在此添加或移除。';

  @override
  String get settingsMemoryCategoriesTitle => '记忆可以学习的内容';

  @override
  String get settingsMemoryCategoriesSub => '从你确认过的记录中学习。关闭某个类别会删除从中学到的内容。';

  @override
  String get settingsMemoryCategoryRelationships => '人际关系';

  @override
  String get settingsMemoryLearning => '从我的记录中学习';

  @override
  String get settingsMemoryCategoryUnanswered => '尚未回答：在你开启之前，不会从中学习任何内容。';

  @override
  String get settingsMemoryReset => '重置记忆';

  @override
  String get settingsMemoryResetConfirm => '要忘记记忆中的所有内容吗？已学到的规律不会自行恢复。';

  @override
  String get settingsMemoryDerivedMeta => '从你的记录中学到 · 这些记录被删除时一并删除';

  @override
  String get mentorNoticeTitle => '你的导师';

  @override
  String get mentorNoticeBody => '从你的记录中得出了一条观察。打开应用，在“洞察”中查看。';

  @override
  String get settingsMentorNoticeTitle => '导师提醒';

  @override
  String get settingsMentorNoticeSub =>
      '当从你确认过的记录中得出观察时，发送一条简短提示。观察内容和来源可在应用中查看。没有依据时不会发送。如果你选择了“每天”并设置了例行事项提醒，它会包含在该提醒中，而不会单独发送。';

  @override
  String get settingsMentorNoticeDaily => '每天';

  @override
  String get settingsMentorNoticeWeekly => '每周';

  @override
  String get settingsMentorNoticeOff => '关闭';

  @override
  String get mentorAskSectionLabel => '问问你的记录';

  @override
  String get mentorAskHelper => '回答只来自你确认过的记录，并在下方注明来源。可离线使用。';

  @override
  String get mentorAskHint => '例如：我最近睡得怎么样？';

  @override
  String get mentorAskButton => '提问';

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
    return '$label：最近 7 天平均 $recent（$_temp0 天），之前 30 天为 $baseline（$_temp1 天）。';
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
    return '$label：最近 7 天平均 $recent（$_temp0 天）；没有更早的数据可比较。';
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
    return '$label：最近 7 天没有记录；之前 30 天平均 $baseline（$_temp0 天）。';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label：最近 37 天没有记录。';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '来源：你 $_temp0 天的记录。规律不等于原因。';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return '无法把这个问题对应到你的记录。你有记录的项目：$list。';
  }

  @override
  String get mentorAnswerNoRecords => '还没有可用于回答的记录。';

  @override
  String get peopleSuggestLabel => '关联到人物卡片（可选）';

  @override
  String get peopleTitle => '人物';

  @override
  String get peopleSettingsSub => '人物卡片，仅在此设备上';

  @override
  String get peopleIntro => '当你写到某人时，可以在确认界面把对方关联到一张卡片。卡片只保存在此设备上，从不发送。';

  @override
  String get peopleEmpty => '还没有人物卡片。';

  @override
  String get peopleOff => '记忆设置中的人际关系已关闭，因此人物卡片已隐藏，也不会推荐名字。';

  @override
  String peopleMentionCount(int count) {
    return '提及：$count';
  }

  @override
  String peopleLastSeen(String date) {
    return '最近：$date';
  }

  @override
  String get peopleDeleteTitle => '删除这张卡片？';

  @override
  String get peopleDeleteBody => '卡片及其关联会被移除。你的笔记会保留。';

  @override
  String get relatedRecordsTitle => '相关记录';

  @override
  String onThisDayTitle(String date) {
    return '一年前的今天 · $date';
  }

  @override
  String get onThisDaySource => '来源：你那天确认过的记录。';

  @override
  String get onThisDayShowFeelings => '显示当天的心情';

  @override
  String memoryAddedLine(String sentence) {
    return '已加入记忆：$sentence';
  }

  @override
  String get memoryAddedUndo => '撤销';

  @override
  String memoryProposalLine(String sentence) {
    return '保留在记忆中吗？$sentence';
  }

  @override
  String get memoryProposalKeep => '保留';

  @override
  String get memoryProposalNo => '不';

  @override
  String get memoryFactPending => '已建议，保留之前不在记忆中';

  @override
  String get memoryFactUnsupported => '数据已不再支持这一点 · 未使用';

  @override
  String get memoryFactKept => '从你的记录中学到 · 已在记忆中，可在此删除';

  @override
  String get memoryChatKnowsNothing => '我还没有了解到关于你的任何信息。';

  @override
  String get memoryChatKnows => '我所知道的关于你的信息：';

  @override
  String memoryChatForgetAsk(String fact) {
    return '要忘记这条吗？“$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '要把“$fact”改为“$words”吗？';
  }

  @override
  String get memoryChatChoose => '有多条符合。你指的是哪一条？';

  @override
  String get memoryChatDone => '已完成。更改会显示在记忆页面中。';

  @override
  String get memoryChatNotFound => '我所知道的内容中没有符合这些词的。没有任何更改。';

  @override
  String get memoryChatFailed => '无法保存。没有任何更改。';

  @override
  String get memoryChatUnchanged => '好的，没有任何更改。';

  @override
  String get memoryChatForget => '忘记';

  @override
  String get memoryChatChange => '更改';

  @override
  String get settingsMentorSaveButton => '选择风格';

  @override
  String get settingsMentorSectionLabel => '导师风格';

  @override
  String get settingsMentorIntroQuote => '选择一种语气。下方示例展示了各自的风格。';

  @override
  String get settingsMentorPersonaCalmName => '温和教练';

  @override
  String get settingsMentorPersonaToughName => '严格教练';

  @override
  String get settingsMentorPersonaStoicName => '斯多葛智者';

  @override
  String get settingsMentorFooter => '点按风格即可选择，可在此更改。';

  @override
  String get settingsProfileAppBarTitle => '个人资料';

  @override
  String get settingsProfileSectionPersonal => '个人信息';

  @override
  String get settingsProfileFieldFullName => '姓名';

  @override
  String get settingsProfileFieldEmail => '电子邮箱';

  @override
  String get settingsProfileFieldBirthDate => '出生日期';

  @override
  String get settingsProfileFieldGender => '性别';

  @override
  String get settingsProfileFieldHeight => '身高（cm）';

  @override
  String get settingsProfileFieldWeight => '体重（kg）';

  @override
  String get settingsProfileGenderMale => '男';

  @override
  String get settingsProfileGenderFemale => '女';

  @override
  String get settingsProfileGenderOther => '其他';

  @override
  String get settingsProfileFieldBloodType => '血型';

  @override
  String get settingsProfileFieldChronicDiseases => '慢性疾病';

  @override
  String get settingsProfileFieldAllergies => '过敏';

  @override
  String get settingsProfileAllergiesHint => '用逗号分隔';

  @override
  String get settingsProfileSectionGoals => '目标';

  @override
  String get settingsProfileGoalDailyCalories => '每日热量';

  @override
  String get settingsProfileGoalDailyWater => '每日饮水';

  @override
  String get settingsProfileGoalSleep => '睡眠目标';

  @override
  String get settingsProfileGoalWeeklyExercise => '每周运动';

  @override
  String get settingsProfileGoalMonthlySavings => '每月储蓄';

  @override
  String get settingsProfileGoalYearlyReading => '年度阅读';

  @override
  String get settingsProfileUnitHours => '小时';

  @override
  String get settingsProfileUnitDays => '天';

  @override
  String get settingsProfileUnitBooks => '本书';

  @override
  String get settingsProfileSectionPreferences => '偏好设置';

  @override
  String get settingsProfileFieldLanguage => '语言';

  @override
  String get settingsProfileFieldTheme => '主题';

  @override
  String get settingsProfileUpdateButton => '更新资料';

  @override
  String get settingsProfileUpdatedSnack => '资料已更新';

  @override
  String get todayDomainFinance => '财务';

  @override
  String get todayDomainEducation => '学习';

  @override
  String get todayDomainLife => '生活';

  @override
  String get todayDomainVehicle => '车辆';

  @override
  String get todayGreetingMorning => '早上好';

  @override
  String get todayGreetingAfternoon => '下午好';

  @override
  String get todayGreetingEvening => '晚上好';

  @override
  String get todayGreetingNight => '晚安';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get todaySectionQuickAdd => '快速添加';

  @override
  String get todayQuickChipWeight => '+ 体重';

  @override
  String get todayQuickChipMeal => '+ 餐食';

  @override
  String get todayQuickChipTransaction => '+ 交易';

  @override
  String get todayQuickChipPomodoro => '+ 番茄钟';

  @override
  String get todayQuickChipMood => '+ 心情';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => '日记';

  @override
  String get todayJournalHint => '今天有什么心事？';

  @override
  String get todayJournalSave => '保存 →';

  @override
  String get todayJournalDefaultTitle => '日记';

  @override
  String get todayMonthJanuary => '1 月';

  @override
  String get todayMonthFebruary => '2 月';

  @override
  String get todayMonthMarch => '3 月';

  @override
  String get todayMonthApril => '4 月';

  @override
  String get todayMonthMay => '5 月';

  @override
  String get todayMonthJune => '6 月';

  @override
  String get todayMonthJuly => '7 月';

  @override
  String get todayMonthAugust => '8 月';

  @override
  String get todayMonthSeptember => '9 月';

  @override
  String get todayMonthOctober => '10 月';

  @override
  String get todayMonthNovember => '11 月';

  @override
  String get todayMonthDecember => '12 月';

  @override
  String get todayWeekdayMonday => '星期一';

  @override
  String get todayWeekdayTuesday => '星期二';

  @override
  String get todayWeekdayWednesday => '星期三';

  @override
  String get todayWeekdayThursday => '星期四';

  @override
  String get todayWeekdayFriday => '星期五';

  @override
  String get todayWeekdaySaturday => '星期六';

  @override
  String get todayWeekdaySunday => '星期日';

  @override
  String get todayWeekdayShortMon => '周一';

  @override
  String get todayWeekdayShortTue => '周二';

  @override
  String get todayWeekdayShortWed => '周三';

  @override
  String get todayWeekdayShortThu => '周四';

  @override
  String get todayWeekdayShortFri => '周五';

  @override
  String get todayWeekdayShortSat => '周六';

  @override
  String get todayWeekdayShortSun => '周日';

  @override
  String get todayTabToday => '今天';

  @override
  String get todayTabAreas => '发现';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个领域';
  }

  @override
  String get discoverAskInChat => '在聊天中提问';

  @override
  String get discoverNotMedical => '这不是医疗建议。';

  @override
  String get discoverNotInvestment => '这不是投资建议。';

  @override
  String get discoverLensesTitle => '发现视角';

  @override
  String get discoverLensEducationWorkTitle => '学习与工作';

  @override
  String get discoverLensLifeQuestion => '目标、例行事项、重要日期';

  @override
  String get discoverLensFinanceQuestion => '未来30天钱花在哪里？';

  @override
  String get discoverLensHealthQuestion => '仅限你开启的健康信号';

  @override
  String get discoverLensEducationWorkQuestion => '你的专注与学习计划';

  @override
  String get discoverLensAssetsQuestion => '保修、保单与维护';

  @override
  String get todayTabInsights => '洞察';

  @override
  String get todayTabMe => '我';

  @override
  String get todayHowComputedHeader => '计算方式';

  @override
  String get todaySleepTitle => '睡眠';

  @override
  String get todaySleepManualEntryHeader => '手动记录睡眠';

  @override
  String get todaySleepBedtime => '就寝时间';

  @override
  String get todaySleepWaketime => '起床时间';

  @override
  String get todaySleepSol => '入睡潜伏期（SOL）';

  @override
  String get todaySleepWaso => '夜间清醒时间（WASO）';

  @override
  String todayMinutesShort(Object count) {
    return '$count 分钟';
  }

  @override
  String get todaySleepSave => '保存睡眠数据';

  @override
  String get todaySaved => '已保存';

  @override
  String get todaySectionLast7Days => '最近 7 天';

  @override
  String get todayStressTitle => '压力';

  @override
  String get todayStressFactorBreakdownHeader => '因素明细';

  @override
  String get todayStressManualInputsHeader => '手动输入（可选）';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD（ms）';

  @override
  String get todayStressInputRestingHr => '静息心率（bpm）';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX（0–100）';

  @override
  String get todayStressSave => '保存压力评分';

  @override
  String get todayStressFactorDefaultSuffix => '（默认）';

  @override
  String get todayDietTitle => '营养';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '还剩 $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => '添加自定义食物';

  @override
  String get todayDietFoodNameHint => '食物名称';

  @override
  String get todayAddButton => '添加';

  @override
  String get todayHydrationGoalTitle => '每日饮水目标';

  @override
  String get todayHydrationTitle => '补水';

  @override
  String get todaySectionQuickAddShort => '快速添加';

  @override
  String get todayHydrationCustomMlHint => '自定义 ml';

  @override
  String get todayHydrationTodaysLogHeader => '今日记录';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => '暂无记录。';

  @override
  String get todayMedsTitle => '药物与补充剂';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '已服用 $taken / $total';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '还剩 $count';
  }

  @override
  String get todayMedsGroupMeds => '药物';

  @override
  String get todayMedsGroupSupplements => '补充剂';

  @override
  String todayMedsMissingHeader(Object count) {
    return '今日漏服（$count）';
  }

  @override
  String get todayMedsTaken => '已服用';

  @override
  String get todayMedsTapToTake => '点按以标记服用';

  @override
  String get todayMoodTitle => '心情追踪';

  @override
  String get todayMoodEnergyLevel => '精力水平';

  @override
  String get todayMoodAnxietyLevel => '焦虑程度';

  @override
  String get todayMoodEmotionsHeader => '情绪';

  @override
  String get todayMoodStressTriggersHeader => '压力诱因';

  @override
  String get todayMoodGratitudeHeader => '今天你感恩什么？';

  @override
  String get todayMoodGratitudeHint => '你的感恩笔记…';

  @override
  String get todayMoodJournalNoteHeader => '日记备注';

  @override
  String get todayMoodJournalNoteHint => '今天过得怎么样…';

  @override
  String get todayMoodSelectorHeader => '你今天感觉如何？';

  @override
  String get todayMoodLabelVeryBad => '很差';

  @override
  String get todayMoodLabelBad => '差';

  @override
  String get todayMoodLabelNormal => '正常';

  @override
  String get todayMoodLabelGood => '好';

  @override
  String get todayMoodLabelVeryGood => '很好';

  @override
  String get todayMoodSavedSnack => '心情已保存';

  @override
  String get todaySaveButton => '保存';

  @override
  String get todayCardioTitle => '有氧运动';

  @override
  String get todayCardioCustomMinutesHint => '自定义分钟数';

  @override
  String get todaySaveButtonAlt => '保存';

  @override
  String get todayWorkoutTitle => '锻炼';

  @override
  String get todayWorkoutRestDay => '休息日，无训练。';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '已完成 $done/$_temp0 组';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return '第 $number 组';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 次';
  }

  @override
  String get todayStretchTitle => '拉伸与活动度';

  @override
  String get todayLifestyleTitle => '生活方式日记';

  @override
  String get todayLifestyleCaffeine => '咖啡因';

  @override
  String get todayLifestyleCaffeineSub => '今天的杯数';

  @override
  String get todayLifestyleAlcohol => '酒精';

  @override
  String get todayLifestyleAlcoholSub => '今天的单位数';

  @override
  String get todayLifestyleScreenTime => '屏幕时间';

  @override
  String get todayLifestyleOutdoorTime => '户外时间';

  @override
  String get todayLifestyleSocial => '社交互动';

  @override
  String get todayLifestyleSocialSub => '有意义的联系';

  @override
  String get todayLifestyleStressLevel => '压力水平';

  @override
  String get todayLifestyleStressCalm => '平静';

  @override
  String get todayLifestyleStressMax => '最高';

  @override
  String get todayLifestyleNotes => '备注';

  @override
  String get todayLifestyleNotesHint => '今天有什么值得记录的事…';

  @override
  String get todayLifestyleSave => '保存日记';

  @override
  String get todayLifestyleSavedSnack => '生活方式日记已保存';

  @override
  String authResetLinkSent(Object email) {
    return '如果有账户使用 $email，重置链接正在发送中。';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '数值（$unit）';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '学习 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 已超出限额';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount 个习惯进行中 · 连续 $streak 天有记录',
      one: '1 个习惯进行中 · 连续 $streak 天有记录',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '今天已完成 $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '还剩 $_temp0 周';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '优先级 $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '确定要删除目标“$title”吗？';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · 第 $cycle/$total 轮';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '第 $cycle/$total 轮';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '“按照目前的进度，即每季度定投、储蓄率 38%，你将在 $age 岁实现财务自由。”';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0 年后 · 4% 安全提取率';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '已开始 $title 计划';
  }

  @override
  String lifeProjectTitle(Object title) {
    return '生活 · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '“你于 2025 年 12 月写下它，并在过去 4 个月里读了 3 次。仍有 $_temp0 个段落未改动。”';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '今日记录（$count）';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • $_temp0 条记录';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '数值：$value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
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
    return '你的“$programName”旅程已完成。你完成了 $completed/$_temp0 天（坚持程度 $consistency%）$missedSuffix。';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · 你漏了 $_temp0 天';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '第 $week 周结束了，你几乎每天都完成了（$days/7）。你正在适应“$program”的节奏，别忘了这件事以前有多难。上周可能还觉得遥远，现在正在变成习惯。这样的节奏很棒。';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '第 $week 周，你在 $days/7 天迈出了这一步。身心正在适应，你已超过一半，这是可持续的频率。那些顺利坚持的日子有什么共同点？下周试着保留那样的环境。';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '第 $week 周完成了 $days/7 天。这并不少，总比零好。别因漏掉几天而责备自己，原因不是懒惰，而是缺少触发提示或难度过高。把一步缩小，例如用 3 分钟代替 10 分钟，下周重新开始。';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '第 $week 周结束了。目前还没养成习惯，没关系。大多数人开始时都会跌倒、站起来，再试一次。计划不会催你，随时可以从第 1 天开始。这周缺少什么？调整好再回来。';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '每天 $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · 最近 30 天完成 $_temp0 次';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已根据健康数据完成 $_temp0 项例行事项。';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ 今天已完成“$name”';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '已保存 $_temp0 项例行事项';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · 来自模板或从零创建';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · 显示 $shown 项';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '“$name”将被删除，此操作无法撤销。';
  }

  @override
  String routinesReminderAt(Object time) {
    return '提醒 $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ “$name”已更新';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ 已创建例行事项“$name”';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return '结束日期：$year-$month-$day';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return '目标：$target · 你今天完成了多少？';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个专业设计 · 选择 → 自定义 → 使用';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个模板';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个步骤';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · 模板';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '“$title”的自定义功能即将推出';
  }

  @override
  String templatesNoResults(Object query) {
    return '未找到“$query”的结果';
  }

  @override
  String get authErrorEmailPasswordRequired => '“请填写邮箱和密码。”';

  @override
  String get authErrorPasswordPolicy => '“密码不符合安全要求。”';

  @override
  String get authConfirmEmailNotice => '“请查收邮件并确认你的账户。”';

  @override
  String get authErrorCredentialsMismatch => '“邮箱或密码不匹配。要再试一次吗？”';

  @override
  String get authForgotPasswordTitle => '重置密码';

  @override
  String get authForgotPasswordBody => '重置链接将发送到你的邮箱。';

  @override
  String get authEmailHint => '电子邮箱';

  @override
  String get authCancel => '取消';

  @override
  String get authSend => '发送';

  @override
  String get authErrorValidEmailRequired => '“请输入有效邮箱。”';

  @override
  String get authWelcomeTitle => '欢迎使用\nLifeOS。';

  @override
  String get authWelcomeSubtitle => '“你的数据属于你。”';

  @override
  String get authEmailLabel => '电子邮箱';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authForgotPasswordLink => '忘记密码';

  @override
  String get authPasswordMinHint => '至少 8 个字符';

  @override
  String get authPasswordRuleMinLength => '至少 8 个字符';

  @override
  String get authPasswordRuleUppercase => '至少 1 个大写字母';

  @override
  String get authPasswordRuleLowercase => '至少 1 个小写字母';

  @override
  String get authPasswordRuleDigit => '至少 1 个数字';

  @override
  String get authPasswordRuleSpecial => '至少 1 个特殊字符（!@#\$%^&*...）';

  @override
  String get authErrorEmailAlreadyRegistered => '此邮箱可能已注册账号。请尝试登录或重置密码。';

  @override
  String get authErrorLabel => '错误';

  @override
  String get authCreateAccount => '创建账户';

  @override
  String get authSignIn => '登录';

  @override
  String get authLegalPrefix => '继续即表示你接受';

  @override
  String get authTermsOfUse => '使用条款';

  @override
  String get authLegalAnd => '及';

  @override
  String get authPrivacyPolicy => '隐私政策';

  @override
  String get authLegalSuffix => '。';

  @override
  String get authSignInTab => '登录';

  @override
  String get authSignUpTab => '注册';

  @override
  String get routinesDeleteConfirmTitle => '删除例行事项？';

  @override
  String get routinesDeleteCancel => '取消';

  @override
  String get routinesDeleteConfirmButton => '删除';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ 今天已完成“$name”';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '“$name”已删除';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ “$name”已完成';
  }

  @override
  String get routineReminderChannelName => '例行事项提醒';

  @override
  String get routineReminderChannelDesc => '你的例行事项每日提醒';

  @override
  String get routineReminderTitle => '例行事项时间到了';

  @override
  String get routineReminderBodyCalm => '温柔提醒：你的例行事项在等你，准备好时再开始。';

  @override
  String get routineReminderBodyTough => '别找借口。现在就完成今天的例行事项。';

  @override
  String get routineReminderBodyStoic => '你能掌控的事：这项例行事项。用心完成它。';

  @override
  String get routineReminderActionDone => '完成';

  @override
  String get logEditTopBarLabel => '记录 · 编辑';

  @override
  String get logEditTitle => '每日记录';

  @override
  String get logEditSearchHint => '搜索分类';

  @override
  String get logEditNoValueYet => '暂无数值';

  @override
  String get logEditNoRecordsYet => '暂无记录';

  @override
  String get logEditSaveButton => '保存';

  @override
  String get logEditCancelButton => '取消';

  @override
  String get logEditTextLabel => '文本';

  @override
  String get lifeMilestoneCancelButton => '取消';

  @override
  String get lifeMilestoneAddButton => '添加';

  @override
  String get healthBodyLastMeasurementMeta => '最近测量 · 今天早上 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '最近更新 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '数值';

  @override
  String get healthBloodworkSaveButton => '保存';

  @override
  String get financeBudgetMonthHeader => '本月 · 4 月';

  @override
  String get financeSubsRoleTagFinance => '财务';

  @override
  String get financeSubsSectionActive => '使用中 · 5';

  @override
  String get financeSubsSectionUnused => '未使用 · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => '生活设置';

  @override
  String get onboardingFlowSkip => '跳过';

  @override
  String get onboardingFlowNext => '下一步';

  @override
  String get onboardingFlowBuilding => '正在构建…';

  @override
  String get onboardingFlowLifeIdentityTitle => '你想成为怎样的人？';

  @override
  String get onboardingFlowLifeIdentitySubtitle => '描述你努力想成为的那个人。';

  @override
  String get onboardingFlowLifeIdentityHint => '例如：一个自律、经济独立、按自己的方式生活的创作者。';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => '身份标签';

  @override
  String get onboardingFlowLifeDomainTitle => '生活优先事项';

  @override
  String get onboardingFlowLifeDomainSubtitle => '评估各领域对你的重要程度（1–5）。';

  @override
  String get onboardingFlowLifeDomainHealth => '健康';

  @override
  String get onboardingFlowLifeDomainFinance => '财务';

  @override
  String get onboardingFlowLifeDomainEducation => '学习';

  @override
  String get onboardingFlowLifeDomainRelationships => '人际关系';

  @override
  String get onboardingFlowLifeDomainMindset => '心态';

  @override
  String get onboardingFlowLifeDomainFreedom => '自由';

  @override
  String get onboardingFlowLifeVisionTitle => '长期愿景';

  @override
  String get onboardingFlowLifeVisionSubtitle => '添加不同时间跨度的目标。';

  @override
  String get onboardingFlowLifeAddGoal => '添加目标';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '期限';

  @override
  String get onboardingFlowLifeGoalTitleLabel => '标题';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '可衡量的目标';

  @override
  String get onboardingFlowLifeGoalTargetHint => '例如：净资产 10 万美元';

  @override
  String get onboardingFlowCancel => '取消';

  @override
  String get onboardingFlowAdd => '添加';

  @override
  String get onboardingFlowLifeDirectionTitle => '战略方向';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '今年什么在引导你的决策？';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '今年的主要重点';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '例如：通过创业实现经济独立';

  @override
  String get onboardingFlowLifeChangeLabel => '必须改变的事';

  @override
  String get onboardingFlowLifeChangeHint => '例如：不再拖延深度工作时段';

  @override
  String get onboardingFlowLifeAlignmentTitle => '目标一致度规则';

  @override
  String get onboardingFlowLifeAlignmentSubtitle => '什么样的一天才算与目标一致？';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '至少完成 1 项关键任务';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '记录 3 小时以上的高效工作';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '遵循每日例行安排';

  @override
  String get onboardingFlowLifeAlignmentCustom => '自定义规则';

  @override
  String get onboardingFlowLifeFinishButton => '完成生活设置';

  @override
  String get onboardingFlowEducationAppBarTitle => '学习设置';

  @override
  String get onboardingFlowEducationFocusTitle => '当前重点';

  @override
  String get onboardingFlowEducationFocusSubtitle => '你目前最主要的教育或职业目标是什么？';

  @override
  String get onboardingFlowEducationFocusUniversity => '大学';

  @override
  String get onboardingFlowEducationFocusExam => '考试';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => '转行';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => '技能培养';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '兴趣标签';

  @override
  String get onboardingFlowEducationWeeklyTarget => '每周目标';

  @override
  String get onboardingFlowEducationItemsTitle => '学习主题';

  @override
  String get onboardingFlowEducationItemsSubtitle => '添加你正在学习的课程、阅读的书籍或进行的项目。';

  @override
  String get onboardingFlowEducationAddItem => '添加主题';

  @override
  String get onboardingFlowEducationAddItemHint => '例如：微积分 101、Python 训练营';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '每周可用时间';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle => '哪些天可以学习？';

  @override
  String get onboardingFlowDayMonday => '星期一';

  @override
  String get onboardingFlowDayTuesday => '星期二';

  @override
  String get onboardingFlowDayWednesday => '星期三';

  @override
  String get onboardingFlowDayThursday => '星期四';

  @override
  String get onboardingFlowDayFriday => '星期五';

  @override
  String get onboardingFlowDaySaturday => '星期六';

  @override
  String get onboardingFlowDaySunday => '星期日';

  @override
  String get onboardingFlowEducationScheduleTitle => '日程构建器';

  @override
  String get onboardingFlowEducationScheduleSubtitle => '我们已将每周分钟数平均分配，可按需要调整。';

  @override
  String get onboardingFlowEducationScheduleEmpty => '尚未创建日程。';

  @override
  String get onboardingFlowEducationReviewTitle => '检查并创建';

  @override
  String get onboardingFlowEducationReviewSubtitle => '你的学习环境已准备就绪。';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '重点';

  @override
  String get onboardingFlowEducationReviewActiveItems => '进行中的主题';

  @override
  String get onboardingFlowEducationFinishButton => '完成设置';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '当前价值（\$）';

  @override
  String get templatesLibraryTitle => '模板库';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return '模板 · $domain';
  }

  @override
  String get templatesScratchRoutine => '从零创建例行事项';

  @override
  String get templatesReadyHeading => '现成模板';

  @override
  String get templatesRecommendCta => '不知道从哪里开始？让我推荐一个有科学依据的起点。';

  @override
  String get templatesSearchHint => '搜索模板…';

  @override
  String get templatesDomainAll => '全部';

  @override
  String get templatesNoMatch => '没有匹配的模板';

  @override
  String get templatesNotFoundTitle => '未找到模板';

  @override
  String get templatesNotFoundHeading => '此模板不存在';

  @override
  String templatesIdLabel(Object id) {
    return 'ID：$id';
  }

  @override
  String get templatesSectionDescription => '说明';

  @override
  String get templatesSectionWhy => '为什么选它？';

  @override
  String get templatesSectionContents => '内容';

  @override
  String get templatesSectionEvidence => '科学依据';

  @override
  String get templatesUseCta => '使用此模板';

  @override
  String get templatesCustomizeFirst => '先自定义';

  @override
  String get templatesStartStepByStep => '逐步开始';

  @override
  String templatesAddedToList(Object title) {
    return '✓ “$title”已添加到例行事项列表';
  }

  @override
  String get templatesPlayerTitle => '逐步进行';

  @override
  String get templatesNoSteps => '此模板没有步骤';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return '第 $number 步';
  }

  @override
  String get templatesBack => '返回';

  @override
  String get templatesFinishAddRoutine => '完成并添加到例行事项';

  @override
  String get templatesNextStep => '下一步';

  @override
  String get templatesUniversalTitle => '资料库';

  @override
  String get templatesUniversalSearchHint => '搜索模板、指标组、方案…';

  @override
  String get templatesUniversalEmptyCategory => '此分类暂无内容';

  @override
  String get categoriesTitle => '分类';

  @override
  String get categoriesArchive => '归档';

  @override
  String get categoriesEmptyTitle => '暂无分类';

  @override
  String get categoriesEmptyMessage => '添加第一个分类以开始。';

  @override
  String get categoriesSearchHint => '搜索分类';

  @override
  String get categoriesNoMatchTitle => '没有匹配项';

  @override
  String get categoriesNoMatchMessage => '请尝试其他搜索词。';

  @override
  String get categoriesInactive => '未启用';

  @override
  String get categoriesBuiltIn => '内置';

  @override
  String get categoriesUnarchived => '分类已取消归档';

  @override
  String get categoriesArchived => '分类已归档';

  @override
  String get categoriesActionFailed => '操作失败';

  @override
  String get categoriesLoadFailedTitle => '无法加载分类';

  @override
  String get categoriesTryAgain => '请重试。';

  @override
  String get categoriesNewCategory => '新建分类';

  @override
  String get categoriesFieldTitle => '标题';

  @override
  String get categoriesFieldType => '类型';

  @override
  String get categoriesTypeBoolean => '是/否（完成 / 未完成）';

  @override
  String get categoriesTypeNumeric => '数值（kg、分钟、₺、次数）';

  @override
  String get categoriesTypeText => '文本';

  @override
  String get categoriesTypeScale => '量表（1–10、0–5）';

  @override
  String get categoriesFieldUnit => '单位';

  @override
  String get categoriesFieldMin => '最低';

  @override
  String get categoriesFieldMax => '最高';

  @override
  String get categoriesFieldColor => '颜色';

  @override
  String get categoriesFieldIcon => '图标';

  @override
  String get categoriesCancel => '取消';

  @override
  String get categoriesCreate => '创建';

  @override
  String get categoriesNameRequired => '请填写名称';

  @override
  String get categoriesNameTaken => '名称已被使用';

  @override
  String get categoriesCreated => '分类已创建';

  @override
  String get categoriesCreateFailed => '无法创建分类';

  @override
  String get categoriesTypeShortBoolean => '是/否';

  @override
  String get categoriesTypeShortScale => '量表';

  @override
  String get categoriesTypeShortNumeric => '数值';

  @override
  String get categoriesDetailFallback => '分类';

  @override
  String get categoriesNotFound => '未找到分类';

  @override
  String categoriesDetailHeader(Object title) {
    return '分类 · $title';
  }

  @override
  String get categoriesSectionDetails => '详情';

  @override
  String get categoriesActive => '已启用';

  @override
  String get categoriesSave => '保存';

  @override
  String get categoriesSectionLogs => '记录条目';

  @override
  String get categoriesNoEntries => '暂无条目。';

  @override
  String get categoriesSectionPlans => '计划';

  @override
  String get categoriesAddPlan => '添加计划';

  @override
  String get categoriesNoPlans => '暂无计划。';

  @override
  String get categoriesYes => '是';

  @override
  String get categoriesNo => '否';

  @override
  String categoriesSourceLabel(Object source) {
    return '来源：$source';
  }

  @override
  String get categoriesFilterAll => '全部';

  @override
  String get categoriesCadenceDaily => '每日';

  @override
  String get categoriesCadenceWeekly => '每周';

  @override
  String get categoriesCadenceMonthly => '每月';

  @override
  String get categoriesCadenceYearly => '每年';

  @override
  String get categoriesFilterWithNotes => '含备注';

  @override
  String get categoriesFilterRecent => '最近';

  @override
  String get categoriesFilter7d => '7 天';

  @override
  String get categoriesFilter30d => '30 天';

  @override
  String get categoriesFilter90d => '90 天';

  @override
  String get categoriesSummaryCount => '条目';

  @override
  String get categoriesSummaryTotal => '总计';

  @override
  String get categoriesSummaryAvg => '平均';

  @override
  String get categoriesNewEntry => '新建条目';

  @override
  String get categoriesEditEntry => '编辑条目';

  @override
  String get categoriesPickDate => '选择日期';

  @override
  String get categoriesCompleted => '已完成';

  @override
  String get categoriesFieldNote => '备注';

  @override
  String get categoriesFieldSource => '来源';

  @override
  String get categoriesDeleteConfirmTitle => '删除分类？';

  @override
  String get categoriesDeleteConfirmBody => '此分类下的全部条目将被删除。';

  @override
  String get categoriesDelete => '删除';

  @override
  String get categoriesNewPlan => '新建计划';

  @override
  String get categoriesEditPlan => '编辑计划';

  @override
  String get categoriesFieldCadence => '频率';

  @override
  String get categoriesFieldDetailOptional => '详情（可选）';

  @override
  String get categoriesDeletePlanTitle => '删除计划？';

  @override
  String get categoriesDeletePlanBody => '此计划将被永久删除。';

  @override
  String onboardingStepOf(Object step, Object total) {
    return '第 $step / $total 步';
  }

  @override
  String get onboardingBack => '返回';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingInitialize => '初始化 LifeOS';

  @override
  String get onboardingOptionalSuffix => '（可选）';

  @override
  String get onboardingStepActorTitle => '主角';

  @override
  String get onboardingStepActorSubtitle => '你的身体指标是 LifeOS 计算各项指标的基础。';

  @override
  String get onboardingGenderLabel => '性别';

  @override
  String get onboardingGenderMale => '男';

  @override
  String get onboardingGenderFemale => '女';

  @override
  String get onboardingAgeLabel => '年龄';

  @override
  String get onboardingUnitYears => '岁';

  @override
  String get onboardingHeightLabel => '身高';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => '体重';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => '引擎';

  @override
  String get onboardingStepEngineSubtitle =>
      '现患疾病、药物和补充剂，用于让 AI 建议更安全、更符合个人情况。';

  @override
  String get onboardingConditionsLabel => '疾病';

  @override
  String get onboardingConditionsHint => '例如：哮喘、高血压';

  @override
  String get onboardingMedicationsLabel => '正在使用的药物';

  @override
  String get onboardingMedicationNamePlaceholder => '药物名称';

  @override
  String get onboardingMedicationDosePlaceholder => '剂量（例如：10 mg）';

  @override
  String get onboardingMedicationFreqPlaceholder => '频率（例如：每天 1 次）';

  @override
  String get onboardingSupplementsLabel => '补充剂';

  @override
  String get onboardingSupplementNamePlaceholder => '补充剂名称';

  @override
  String get onboardingSupplementFreqPlaceholder => '频率（例如：每天）';

  @override
  String get onboardingAllergiesLabel => '过敏';

  @override
  String get onboardingAllergiesHint => '例如：花生、青霉素';

  @override
  String get onboardingStepMotionTitle => '运动';

  @override
  String get onboardingStepMotionSubtitle => '设定活动基线，以及能稳定训练的日期。';

  @override
  String get onboardingActivityLevelLabel => '活动水平';

  @override
  String get onboardingActivitySedentary => '久坐';

  @override
  String get onboardingActivitySedentaryDesc => '办公工作，大部分时间坐着。';

  @override
  String get onboardingActivityLight => '轻度活跃';

  @override
  String get onboardingActivityLightDesc => '每周 1–3 次轻度运动。';

  @override
  String get onboardingActivityModerate => '中度活跃';

  @override
  String get onboardingActivityModerateDesc => '每周 3–5 次中等强度运动。';

  @override
  String get onboardingActivityVery => '高度活跃';

  @override
  String get onboardingActivityVeryDesc => '每周 6 次以上高强度运动。';

  @override
  String get onboardingActivitySuper => '极度活跃';

  @override
  String get onboardingActivitySuperDesc => '运动员 / 体力工作者。';

  @override
  String get onboardingWorkoutDaysLabel => '训练日期';

  @override
  String get onboardingDayMon => '一';

  @override
  String get onboardingDayTue => '二';

  @override
  String get onboardingDayWed => '三';

  @override
  String get onboardingDayThu => '四';

  @override
  String get onboardingDayFri => '五';

  @override
  String get onboardingDaySat => '六';

  @override
  String get onboardingDaySun => '日';

  @override
  String get onboardingStepRechargeTitle => '充电';

  @override
  String get onboardingStepRechargeSubtitle => '优质睡眠是其他所有指标的基础。';

  @override
  String get onboardingSleepTargetLabel => '目标睡眠时长';

  @override
  String get onboardingUnitHours => '小时';

  @override
  String get onboardingScheduleLabel => '日程';

  @override
  String get onboardingBedtimeLabel => '就寝时间';

  @override
  String get onboardingWakeUpLabel => '起床';

  @override
  String get onboardingStepNorthStarTitle => '北极星';

  @override
  String get onboardingStepNorthStarSubtitle => '选择方向，剩下的交给我们计算。';

  @override
  String get onboardingGoalLose => '减重';

  @override
  String get onboardingGoalLoseDesc => '持续热量缺口，同时保留瘦体重。';

  @override
  String get onboardingGoalMaintain => '保持';

  @override
  String get onboardingGoalMaintainDesc => '保持体重稳定，关注表现和恢复。';

  @override
  String get onboardingGoalGain => '增重';

  @override
  String get onboardingGoalGainDesc => '通过热量盈余促进肌肉增长。';

  @override
  String get onboardingDailyFuelLabel => '你的每日能量';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => '蛋白质';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => '设置新密码';

  @override
  String get resetPasswordBody => '为你的账户输入新密码。';

  @override
  String get resetPasswordSubmit => '更新密码';

  @override
  String get resetPasswordSuccess => '密码已更新。';

  @override
  String get resetPasswordFailed => '无法更新密码，请重试。';

  @override
  String get authErrorOffline => '你处于离线状态，请检查网络后重试。';

  @override
  String get authErrorRateLimited =>
      '短时间内尝试次数过多。为保护账户，我们会暂停新的尝试几分钟。请检查地址和密码后再试；已请求的邮件最多可能需要一小时才能送达。';

  @override
  String get authErrorRateLimitedMail =>
      '短时间内请求的邮件过多。为保护账户，我们会暂停新的请求一段时间。请查看收件箱和垃圾邮件文件夹；稍后即可重新请求邮件，最迟一小时内。';

  @override
  String get authErrorEmailUnconfirmed => '请先确认邮箱再登录。';

  @override
  String get authErrorRecoveryExpired => '此重置链接已过期或已使用，请申请新链接。';

  @override
  String get authErrorSessionExpired => '会话已过期，请重新登录。';

  @override
  String get authErrorSessionEnded => '你已退出登录。你的记录仍保存在这部手机上。登录同一账号即可查看。';

  @override
  String get authErrorSessionChanged => '会话已更改，请打开新的重置链接以继续。';

  @override
  String get authErrorUnavailable => '无法完成此请求，请重试。';

  @override
  String get authErrorCaptchaFailed => '安全验证未通过，请重试。';

  @override
  String get authCaptchaLabel => '安全验证';

  @override
  String get authCheckEmailTitle => '请查收邮件';

  @override
  String authCheckEmailBody(Object email) {
    return '如果 $email 可用于新账户，确认链接正在发送中。打开链接即可完成账户设置。已用这个地址注册过账户？请登录或重置密码。';
  }

  @override
  String get authCheckEmailResend => '重新发送邮件';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds 秒后可重新发送';
  }

  @override
  String get authCheckEmailResent => '如果此地址可以接收链接，链接正在发送中。';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return '请先确认 $email：打开我们发送的邮件中的链接。如果没有收到或已过期，请在下方重新获取。';
  }

  @override
  String get authCheckEmailChange => '使用其他地址';

  @override
  String get authLinkWorking => '正在打开链接…';

  @override
  String get authLinkSwitchTitle => '要切换账号吗？';

  @override
  String authLinkSwitchBody(Object email) {
    return '你已登录 $email。此链接会打开它所发送到的账号，并在这部手机上退出当前账号。仅当这封邮件是你本人申请的，才打开它。';
  }

  @override
  String get authLinkSwitchConfirm => '打开链接';

  @override
  String get authLinkConfirmedTitle => '邮箱已确认';

  @override
  String authLinkConfirmedBody(Object email) {
    return '你已登录 $email。';
  }

  @override
  String get authLinkFailedTitle => '此链接无法使用';

  @override
  String get authLinkExpired => '链接已过期或已使用。如果邮箱已确认，直接登录即可；否则请给自己发送一封新邮件。';

  @override
  String get authLinkDamaged =>
      '链接不完整、已损坏或并非来自 LifeOS。请直接从我们的邮件中打开，或给自己发送一封新邮件。';

  @override
  String get authLinkSendConfirmation => '发送新的确认邮件';

  @override
  String get authLinkSendReset => '发送新的重置邮件';

  @override
  String authLinkSent(Object email) {
    return '如果 $email 有待处理的账号，新邮件很快就会送达。';
  }

  @override
  String get authErrorNotInThisVersion => '此版本暂不支持账号登录。你的数据仍保存在这部手机上。';

  @override
  String get onb2HeroTitle => '洞察你整个生活的 AI。';

  @override
  String get onb2HeroTitleNoAi => '你的整个生活，尽在一处。';

  @override
  String get onb2HeroQuote => '本地记录，手动记录可离线使用。';

  @override
  String get onb2Proof1T => '本地记录';

  @override
  String get onb2Proof1D => '在设备上保存每日记录。云同步为可选功能。';

  @override
  String get onb2Proof2T => '无需账户';

  @override
  String get onb2Proof2D => '无需邮箱，从第一秒起即可完整使用。';

  @override
  String get onb2Proof3T => '经你批准的 AI';

  @override
  String get onb2Proof3D => '在线 AI 可用时，在发送前检查准确文本及具名提供方。';

  @override
  String get onb2Disclaimer => 'LifeOS 不是医疗应用，不进行诊断或治疗。展示的模式仅为相关性，不代表因果关系。';

  @override
  String get onb2DisclaimerAck => '明白了';

  @override
  String get onb2Start => '开始使用';

  @override
  String get onboardingPhoneEnough => '无需智能手表，LifeOS 可通过手机数据和手动记录完整运行。';

  @override
  String get onboardingAhaExampleTag => '洞察示例';

  @override
  String get onboardingAhaExampleInsight => '在你睡眠不足 6 小时的那些周里，支出会增加 23%。';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS 会在你选择记录的数据中寻找关联。这只是说明性示例，并非预测；发现模式需要足够的重叠数据，无法保证一定发现。';

  @override
  String get onb2IntentTitle => '你现在最想改善什么？';

  @override
  String get onb2IntentSub => '选择一项，你的数字分身从这里开始。之后随时可更改。';

  @override
  String get onb2IntentSleep => '改善睡眠';

  @override
  String get onb2IntentSleepD => '节律 + 休息';

  @override
  String get onb2IntentEnergy => '更多精力';

  @override
  String get onb2IntentEnergyD => '运动 + 营养';

  @override
  String get onb2IntentMoney => '掌控财务';

  @override
  String get onb2IntentMoneyD => '预算 + 储蓄';

  @override
  String get onb2IntentFocus => '专注与学习';

  @override
  String get onb2IntentFocusD => '深度工作';

  @override
  String get onb2IntentHabit => '坚持习惯';

  @override
  String get onb2IntentHabitD => '例行事项 + 连续记录';

  @override
  String get onb2IntentBalance => '整体平衡';

  @override
  String get onb2IntentBalanceD => '各方面兼顾';

  @override
  String get onb2SkipForNow => '暂时跳过';

  @override
  String get onb2Continue => '继续';

  @override
  String get onb2ContextTitle => '几个简单的问题。';

  @override
  String get onb2ContextSub => '复杂信息（药物、身体指标）留到首次使用相关功能时再填写。';

  @override
  String get onb2BedtimeQ => '你通常几点睡觉？';

  @override
  String get onb2BedBefore22 => '22:00 之前';

  @override
  String get onb2BedAfter01 => '01:00 之后';

  @override
  String get onb2WakeQ => '目标起床时间？';

  @override
  String get onb2WakeVariable => '不固定';

  @override
  String get onb2SleepTargetLabel => '目标睡眠';

  @override
  String get onb2SkipStep => '跳过';

  @override
  String get onb2TwinForming => '你的数字分身正在形成。';

  @override
  String get onb2TwinFormingSub => '根据你的选择，编织一个切实的起点。';

  @override
  String get onb2SeedRoutineSub => '3 个步骤 · 每天';

  @override
  String get onb2SeedTrackingT => '追踪已就绪';

  @override
  String get onb2SeedTrackingD => '快速添加和手动记录';

  @override
  String get onb2SeedInsightT => '首个洞察目标';

  @override
  String get onb2SeedInsightD => '用 14 天的数据发现首个模式';

  @override
  String get onb2Ready => '就绪';

  @override
  String get onb2RoutineSleep => '晚间放松';

  @override
  String get onb2RoutineEnergy => '晨间活力例行安排';

  @override
  String get onb2RoutineMoney => '晚间支出记录';

  @override
  String get onb2RoutineFocus => '深度专注时段';

  @override
  String get onb2RoutineHabit => '每日锚点例行安排';

  @override
  String get onb2RoutineBalance => '晚间平衡例行安排';

  @override
  String get onb2FirstTouchTitle => '今天，只需点一下。';

  @override
  String get onb2FirstTouchSub => '记录饮水，你的数字分身从这里开始学习。';

  @override
  String get onb2WaterCup => '一杯水';

  @override
  String get onb2WaterHint => '边喝边记录 · 目标 2.5 L';

  @override
  String get onb2FirstLogCelebrate => '点按“继续”时将保存所选的量。';

  @override
  String get onb2WaterRecorded => '此数量已记录，继续不会重复添加。';

  @override
  String get onb2DoLater => '稍后再做';

  @override
  String get onb2NotifTitle => '想为晚间例行事项设置提醒吗？';

  @override
  String get onb2NotifSub => '用导师的语气，每天最多 1 次，随时可关闭。';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · 导师';

  @override
  String get onb2NotifFootnote => '没有骚扰，仅在例行事项的时间温柔提醒一次。';

  @override
  String get privacyHookPermissionMicro => '提醒在设备上安排，相关信息不会离开设备。';

  @override
  String get onb2NotifDecline => '暂时不用';

  @override
  String get onb2NotifAccept => '提醒我';

  @override
  String get onb2PaywallTitle => '三个领域，一个应用？';

  @override
  String get onb2PaywallSub => '健康、财务与学习汇聚一处。从免费版开始，探索 Premium 选项。';

  @override
  String get onb2FreeFeatures => '5 大领域 · 快速添加 · 每周摘要 · 5 项进行中的例行事项';

  @override
  String get onb2ProFeatures => '更多例行事项 · 可用时选择在线 AI，每次请求前批准文本 · 跨领域模式 · 月度摘要';

  @override
  String get onb2ProFeaturesNoAi => '更多例行事项 · 跨领域模式 · 月度摘要';

  @override
  String get onb2ContinueFree => '继续使用免费版';

  @override
  String get onb2TryPro => '探索 Premium';

  @override
  String get todayNowKickerRoutine => '现在 · 例行事项';

  @override
  String get todayNowKickerBreak => '现在 · 深呼吸';

  @override
  String get todayNowKickerEvening => '现在 · 一天结束';

  @override
  String get todayNowMoodSub => '午间记录 · 10 秒';

  @override
  String get todayNowEveningTitle => '用 5 分钟讲述今天。';

  @override
  String get todayNowEveningSub => 'Z-Report · 语音或文字';

  @override
  String get todayNowStartZ => '开始 Z-Report';

  @override
  String get todayNowTomorrow => '明天';

  @override
  String get todayNowComplete => '完成';

  @override
  String get todayNowSnooze => '稍后';

  @override
  String get todayNowAllDone => '今天全部完成，看看领域脉动吧。';

  @override
  String get todayNowTodayTag => '今天';

  @override
  String get todaySectionPulse => '领域脉动';

  @override
  String get todayArchiveRow => '归档——过去的日子';

  @override
  String get pw2Hero => '健康、财务与学习，一个数字分身。';

  @override
  String get pw2HeroSub => '免费版将继续提供。Premium 增加分析和连接功能。';

  @override
  String get pw2TableTitle => '如实对比';

  @override
  String get pw2RowDomains => '5 大领域基础追踪';

  @override
  String get pw2RowQuickAdd => '快速添加';

  @override
  String get pw2RowWeekly => '每周摘要';

  @override
  String get pw2RowRoutines => '进行中的例行事项';

  @override
  String get pw2RowTrackers => '自定义测量';

  @override
  String get pw2RowAiJournal => '可用时选择在线 AI 日记分析';

  @override
  String get pw2RowCross => '跨领域相关性';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => '每月摘要';

  @override
  String get pw2RowVoiceZ => '语音 Z-Report';

  @override
  String get pw2RowAnalytics => '高级分析';

  @override
  String get pw2RowExport => '数据导出';

  @override
  String get pw2TrialTitle => '14 天试用 · 各阶段说明';

  @override
  String get pw2TrialNoSurprise => '没有意外，日期清晰。';

  @override
  String get pw2TrialN1T => '今天 · 完整访问';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · 全部 Pro 功能';
  }

  @override
  String get pw2TrialN2T => '第 12 天 · 仍然免费';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 还剩 2 天，可随时在商店取消';
  }

  @override
  String get pw2TrialN3T => '第 14 天 · 开始计费';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 若未取消，商店将扣费';
  }

  @override
  String get pw2TrialCta => '免费试用 14 天';

  @override
  String get pw2OfferConfirmationNote => '确认前，商店会显示价格、计费条款及你可享用的优惠。';

  @override
  String get pw2GoPro => '升级至 Premium';

  @override
  String get pw2AlreadyPremium => '你已是 Premium 用户';

  @override
  String get pw2CheckingAccount => '正在核对此账户的购买记录…';

  @override
  String get pw2CheckFailed => '无法核对此账户的购买记录，因此你拥有的权益可能暂时不会显示在这里。请检查网络连接后重试。';

  @override
  String get restoreRefusedOtherAccount => '此购买属于另一个 LifeOS 账户。请登录该账户后使用。';

  @override
  String get restoreRefusedSignIn => '请登录你的 LifeOS 账户，然后重新恢复购买。';

  @override
  String get restoreRefusedNotConfirmed => '商店未确认此账户有有效的购买。';

  @override
  String get restoreRefusedUnreachable => '目前无法核实此购买。没有任何更改。请稍后重试。';

  @override
  String get onb2PlusActive => '你的 Plus 方案已生效';

  @override
  String get paywallPlusTitle => '你正在使用 Plus 方案，其中包括：';

  @override
  String get paywallPlusOther =>
      '其他功能属于 Premium。如需切换，请在商店中取消 Plus。到期后，你可以在这里开通 Premium。';

  @override
  String get paywallManageSubscription => '管理订阅';

  @override
  String get pw2GoPlus => '升级至 Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/月 · 自动续订 · 随时可取消';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/年 · 自动续订 · 随时可取消';
  }

  @override
  String get pw2PeriodMonthly => '每月';

  @override
  String get pw2PeriodYearly => '每年';

  @override
  String pw2YearlySavings(Object percent) {
    return '节省 $percent%';
  }

  @override
  String get pw2YearlyTrialNote => '免费试用适用于月度方案，年度方案将立即开始。';

  @override
  String get pw2NoTrialNote => '此产品不提供试用，但免费版始终完整且不限量。你可以先试用免费版。';

  @override
  String get pw2StoreFailMsg => '无法连接商店，价格未加载，请检查网络。';

  @override
  String get pw2CtaWaitsPrice => '价格加载后启用';

  @override
  String get pw2FreeWorks => '即使价格加载失败，免费版也始终可以完整使用。';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 => '你的方案不会自动启用云同步。可选连接需在设置中单独管理。';

  @override
  String get paywallFreeTierPromise => '免费版不会突然被取消，今天免费的功能将继续免费。';

  @override
  String get twinStateEmpty => '我们刚认识。你提供的记录越多，我就越清晰。';

  @override
  String get twinStateSparse => '我正在逐渐成形，再给我几天。';

  @override
  String get twinStateRich => '现在我很了解你了，有什么想问的吗？';

  @override
  String get twinStateDormant => '我在这里等你，准备好了再回来。';

  @override
  String get twinLabel => '你的数字分身';

  @override
  String get healthConnectTitle => '连接健康数据';

  @override
  String healthConnectBody(String source) {
    return '从 $source 读取你允许的步数、睡眠和训练数据。可在设备健康设置中控制访问权限。';
  }

  @override
  String get healthConnectCta => '连接';

  @override
  String get healthConnectConnected => '已连接';

  @override
  String get healthConnectAppleRequestCompleted => '访问请求已完成';

  @override
  String get healthConnectAppleReadAccessHint =>
      '请在 Apple Health 中管理读取权限。LifeOS 无法检查你允许了哪些数据类型。';

  @override
  String get healthConnectSyncNow => '立即同步';

  @override
  String get healthConnectSyncing => '正在同步…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return '今天 $_temp0 步';
  }

  @override
  String get healthConnectDenied => '需要权限，请在设置中启用健康数据访问。';

  @override
  String get healthPhoneEnough => '没有可穿戴设备？LifeOS 仅使用手机也能完整运行。';

  @override
  String get privacyHook2 => '在一处追踪健康、习惯和例行事项。健康数据访问与云同步均为可选，功能可用性取决于设备和权限。';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => '已根据健康数据自动完成';

  @override
  String get healthCoachEmpty => '随着你记录数据，教练将在这里开始提供指导。';

  @override
  String get healthReadinessEmptyHint =>
      '连接 Apple Health 或添加记录，你的准备状态评分与指标会根据真实数据在这里逐渐形成。';

  @override
  String get healthEmptyToday => '今天暂无条目，添加记录后会显示在这里。';

  @override
  String get healthEmptyWorkout => '尚未记录训练。';

  @override
  String get healthEmptyNutrition => '尚未记录餐食。';

  @override
  String get healthEmptySleep => '尚未记录睡眠。';

  @override
  String get healthEmptyMedication => '尚未记录药物或补充剂。';

  @override
  String get healthEmptyBloodwork => '尚未记录血液检查。';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes 分钟 · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return '蛋白质 $p · 碳水 $c · 脂肪 $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '睡眠 $hours 小时 $minutes 分钟';
  }

  @override
  String get healthHubWorkoutLogTitle => '记录一次训练';

  @override
  String get healthHubWorkoutLogSub => '力量或有氧训练，记录时长和热量';

  @override
  String get healthHubNutritionLogTitle => '记录一餐';

  @override
  String get healthHubNutritionLogSub => '记录餐食热量和宏量营养素，不进行估算';

  @override
  String get healthEmptyMeasurementHistory => '尚未记录测量数据。';

  @override
  String get healthEmptyLogCta => '添加记录';

  @override
  String get chronicTitle => '慢性病追踪';

  @override
  String get chronicIntro => '适合定期记录药物、测量或血液检查的人，让信息汇聚一处。';

  @override
  String chronicMedsCount(String count) {
    return '正在使用的药物：$count';
  }

  @override
  String get chronicEmptyMeds => '尚无正在使用的药物，点按添加。';

  @override
  String chronicMeasurementsLast(String date) {
    return '最近测量：$date';
  }

  @override
  String get chronicEmptyMeasurements => '尚无测量记录，点按添加。';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已记录 $_temp0 组检查 · 最近：$date';
  }

  @override
  String get chronicEmptyBloodwork => '尚无血液检查记录，点按添加第一组检查。';

  @override
  String get healthChronicRowTitle => '慢性病追踪';

  @override
  String get healthChronicRowSub => '在一处追踪药物、测量和血液检查';

  @override
  String get educationMentorEmpty => '随着你记录学习，导师将在这里开始提供指导。';

  @override
  String get educationMentorRoleTag => '导师';

  @override
  String get educationHeroEmptyHint => '随着学习时间记录增加，这里会显示每周总计和每日明细。';

  @override
  String get educationEmptyToday => '今天尚无学习记录。';

  @override
  String get educationEmptyCourses => '你尚未添加课程。';

  @override
  String get educationEmptyBooks => '你尚未添加书籍。';

  @override
  String get educationEmptyPomodoro => '尚无番茄钟记录。';

  @override
  String get educationEmptyPlan => '尚无每周计划。';

  @override
  String get educationEmptyReview => '回顾需要至少几天的学习数据。';

  @override
  String get educationEmptyAddCta => '添加任务 / 模板';

  @override
  String get miscVehicleEmpty => '你还没有添加车辆。添加后，可在一处追踪燃油、保养和费用。';

  @override
  String get miscVehicleEmptyCta => '添加车辆';

  @override
  String get healthBloodworkEmpty => '尚未添加血液检查。输入检查结果后，这里会显示指标、参考范围和趋势。';

  @override
  String get healthVitalsEmptyMessage =>
      '连接 Apple Health 或 Health Connect 后，或手动记录数据时，这里会显示生命体征。';

  @override
  String get healthBodyMeasurementsEmpty =>
      '尚无身体测量数据。记录首次测量后，这里会显示体重、腰围、体脂和肌肉趋势。';

  @override
  String get weeklyEssenceEmpty => '目前还没有足够数据生成每周摘要。追踪心情、专注和习惯后，本周要点会显示在这里。';

  @override
  String get weeklyReflectionEmpty => '尚无反思。积累足够日记后，这里会显示每周摘要。';

  @override
  String get mealBreakfast => '早餐';

  @override
  String get mealLunch => '午餐';

  @override
  String get mealDinner => '晚餐';

  @override
  String get mealSnack => '加餐';

  @override
  String get mealPreWorkout => '训练前';

  @override
  String get mealPostWorkout => '训练后';

  @override
  String get healthLogWorkoutTitle => '记录训练';

  @override
  String get healthLogCardioTitle => '记录有氧运动';

  @override
  String get healthLogMealTitle => '记录餐食';

  @override
  String get healthLogVitalTitle => '记录测量';

  @override
  String get healthLogSheetSubtitle => '仅保存你输入的内容，不进行估算。';

  @override
  String get healthFieldName => '名称（可选）';

  @override
  String get healthFieldDurationMin => '时长（分钟）';

  @override
  String get healthFieldCaloriesKcal => '热量（kcal）';

  @override
  String get healthFieldActivityName => '活动';

  @override
  String get healthFieldDistanceKm => '距离（km，可选）';

  @override
  String get healthFieldProteinG => '蛋白质（g）';

  @override
  String get healthFieldCarbsG => '碳水化合物（g）';

  @override
  String get healthFieldFatG => '脂肪（g）';

  @override
  String get healthFieldValue => '数值';

  @override
  String get healthLogSave => '保存';

  @override
  String get healthLogPositiveNumber => '请输入大于 0 的数字';

  @override
  String get healthLogSavedSnack => '已保存';

  @override
  String get healthLogFailedSnack => '无法保存，未写入任何内容，请重试。';

  @override
  String get commonNotSavedSnack => '无法应用，未发生更改。请重试。';

  @override
  String get healthVitalRestingHr => '静息心率';

  @override
  String get healthVitalSystolic => '收缩压';

  @override
  String get healthVitalDiastolic => '舒张压';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => '活动度';

  @override
  String get healthTrainingTypeOther => '其他';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 次训练 · $minutes 分钟';
  }

  @override
  String get healthBodyCompAllMeasurements => '全部测量';

  @override
  String healthBodyCompLatest(String date) {
    return '最近：$date';
  }

  @override
  String get healthStatWaist => '腰围';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 餐',
      one: '1 餐',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => '上一周';

  @override
  String get weeklyNextWeek => '下一周';

  @override
  String get weeklyMetricSleep => '平均睡眠';

  @override
  String get weeklyMetricWater => '饮水';

  @override
  String get weeklyMetricFocus => '专注时间';

  @override
  String get monthlySummarySection => '月度摘要';

  @override
  String get weeklyMetricHabits => '习惯';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '完成 $_temp0 次';
  }

  @override
  String get weeklyMetricRoutines => '例行事项完成情况';

  @override
  String get weeklyMetricAlignment => '目标一致度';

  @override
  String get weeklyMetricJournal => '日记条目';

  @override
  String weeklyValueHours(String hours) {
    return '$hours 小时';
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
    return '来自 $start – $end 的笔记';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      '财务自由模拟器使用真实净资产和储蓄数据。在财务中添加资产及每月储蓄后，这里会显示预计何时实现财务自由。';

  @override
  String get lifeProjectMilestonesEmpty => '暂无里程碑。编辑此项目以添加目标。';

  @override
  String get lifeProjectResourcesEmpty => '暂无资源。为此项目添加预算、时间等资源。';

  @override
  String lifeProjectDeadline(String date) {
    return '截止日期：$date';
  }

  @override
  String get alignSuggestPushTask => '推进一项关键任务。';

  @override
  String get alignSuggestFixPhysical => '调整身体相关例行安排。';

  @override
  String get alignSuggestControlSpending => '控制支出。';

  @override
  String get alignSuggestLogGoals => '为长期目标记录一项进展。';

  @override
  String get alignSuggestImproveSleep => '改善睡眠质量。';

  @override
  String get alignSuggestSolidDiscipline => '今天的自律表现不错。';

  @override
  String get alignSuggestStartLogging => '今天记录一件事，评分从你实际记录的内容开始。';

  @override
  String get alignNoDataYet => '暂无数据';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1——偏离方向 · 10——完全一致 · 今天 $score';
  }

  @override
  String get profileChronicDiabetes => '糖尿病';

  @override
  String get profileChronicHypertension => '高血压';

  @override
  String get profileChronicAsthma => '哮喘';

  @override
  String get profileChronicHeart => '心脏疾病';

  @override
  String get profileChronicThyroid => '甲状腺';

  @override
  String get profileChronicOther => '其他';

  @override
  String get profileFieldSelectPlaceholder => '选择…';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupLoadingTitle => '正在加载';

  @override
  String get backupLoadingMessage => '正在准备备份工具…';

  @override
  String get backupToolsUnavailable => '备份工具不可用';

  @override
  String get backupSectionBackup => '备份';

  @override
  String get backupPartialScopeNotice =>
      '仅包含测量分类、测量条目、测量计划、日记条目和删除记录。不包含模块数据库及其他应用数据。这不是完整的 LifeOS 备份。';

  @override
  String get backupLocalFileNotice =>
      '导出的 JSON 文件未加密。它保存在此设备的 LifeOS 内；此屏幕不会分享文件，也不会将其传输至 iCloud 或 Google Drive。卸载应用或丢失设备可能导致此副本丢失。';

  @override
  String get backupExportToFile => '将备份导出为文件';

  @override
  String backupExportedTo(String path) {
    return '已导出至 $path';
  }

  @override
  String backupLastExport(String path) {
    return '上次导出：$path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return '导出时间：$dateTime';
  }

  @override
  String get backupSectionRestore => '恢复';

  @override
  String get backupRestoreMode => '恢复模式';

  @override
  String get backupModeReplace => '替换';

  @override
  String get backupFilePickerUnsupported => '暂不支持文件选择器';

  @override
  String get backupChooseFile => '选择备份文件';

  @override
  String get backupPasteFilePath => '粘贴文件路径';

  @override
  String get backupLoadPreview => '加载预览';

  @override
  String get backupReplaceWarning => '替换会覆盖本地数据。';

  @override
  String get backupRestoreButton => '恢复备份';

  @override
  String get backupPreviewTitle => '预览';

  @override
  String backupPreviewSchema(String version) {
    return '结构版本：$version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return '导出时间：$date';
  }

  @override
  String backupPreviewCategories(int count) {
    return '分类：$count';
  }

  @override
  String backupPreviewEntries(int count) {
    return '条目：$count';
  }

  @override
  String backupPreviewPlans(int count) {
    return '计划：$count';
  }

  @override
  String backupPreviewNotes(int count) {
    return '日记条目：$count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return '已跳过无效项：$count';
  }

  @override
  String get backupRestoreDialogTitle => '恢复备份？';

  @override
  String get backupRestoreDialogBody => '这将替换本地数据，请确保有安全的备份。';

  @override
  String get backupCancel => '取消';

  @override
  String get backupRestoreConfirm => '恢复';

  @override
  String get backupRestoreCompleted => '恢复完成';

  @override
  String get privacyTitle => '隐私与数据';

  @override
  String get privacyYourDataTitle => '你的数据';

  @override
  String get privacyYourDataBody1 => 'LifeOS 主要将数据存储在你的设备上。';

  @override
  String get privacyYourDataBody2 => '条目、分类、计划和笔记通过应用存储保存在本地。';

  @override
  String get privacyYourDataBody3 =>
      '可选同步、在线 AI、外部数据源和崩溃报告可依据各自的设置或批准，将数据发送给相关提供方。';

  @override
  String get privacySyncTitle => '同步（可选）';

  @override
  String get privacySyncBody1 => '如果为已登录账户启用云同步，支持的测量和条目将复制到该账户。';

  @override
  String get privacySyncBody2 => '同步并非完整备份。更新或删除可能替换各设备上的记录。';

  @override
  String get privacySyncBody3 => '无需启用同步也能使用 LifeOS。';

  @override
  String get privacyBackupTitle => '备份与导出';

  @override
  String get privacyBackupBody1 => '备份工具会导出备份屏幕所列的受支持数据。';

  @override
  String get privacyBackupBody2 => '备份屏幕会显示范围和文件保存位置。导出文件与云同步相互独立。';

  @override
  String get privacyBackupBody3 => '导出文件可能包含敏感信息。';

  @override
  String get privacyLogsTitle => '日志与诊断';

  @override
  String get privacyLogsBody1 => 'LifeOS 在设备上保留技术日志，以帮助诊断问题。';

  @override
  String get privacyLogsBody2 => '本地日志详细程度与发送崩溃报告是两个独立设置。';

  @override
  String get privacyDiagnosticsLogsLabel => '诊断日志';

  @override
  String get privacyVerbosityQuiet => '精简';

  @override
  String get privacyVerbosityNormal => '正常';

  @override
  String get privacyVerbosityVerbose => '详细';

  @override
  String get privacyVerbosityHelp => '精简模式仅记录警告和错误，详细模式会添加更多信息供支持排查。';

  @override
  String get privacyCrashReportsTitle => '崩溃报告';

  @override
  String get privacyCrashReportsBody =>
      '在你明确启用前，不会发送崩溃报告。发送前会移除用户和邮箱字段，但可能保留技术错误背景。之后可再次关闭。';

  @override
  String get privacyCrashReportsToggle => '发送可选崩溃报告';

  @override
  String get privacyControlTitle => '你的控制权';

  @override
  String get privacyControlBody1 => '随时删除或归档数据';

  @override
  String get privacyControlBody2 => '导出或恢复数据';

  @override
  String get privacyControlBody3 => '关闭同步';

  @override
  String get privacyControlBody4 => '清除日志';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get privacyPolicyButton => '查看隐私政策';

  @override
  String get healthConnectAppleHealthDescription => '连接 Apple Health 以自动同步数据';

  @override
  String get healthConnectHealthConnectDescription =>
      '连接 Google Health Connect 以自动同步数据';

  @override
  String healthConnectLastSync(String time) {
    return '上次同步：$time';
  }

  @override
  String get healthConnectDataPermissions => '数据权限';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '未获准访问$metric';
  }

  @override
  String get healthConnectConflictResolutionTitle => '数据冲突处理';

  @override
  String get healthConnectConflictResolutionDescription => '同一指标同时存在手动和自动数据时：';

  @override
  String get healthConnectPreferAutomaticLabel => '优先自动数据（默认）';

  @override
  String get healthConnectPreferAutomaticDescription =>
      '使用可穿戴设备 / API 数据，手动记录保留作参考。';

  @override
  String get healthConnectPreferManualLabel => '优先手动数据';

  @override
  String get healthConnectPreferManualDescription => '两者同时存在时，手动记录覆盖自动数据。';

  @override
  String get healthConnectMetricSteps => '步数';

  @override
  String get healthConnectMetricWorkouts => '训练';

  @override
  String get healthConnectMetricActiveMinutes => '活动分钟数';

  @override
  String get healthConnectMetricSleepDuration => '睡眠时长';

  @override
  String get healthConnectMetricSleepStages => '睡眠阶段';

  @override
  String get healthConnectMetricRestingHeartRate => '静息心率';

  @override
  String get healthConnectMetricHrv => 'HRV（RMSSD）';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => '血压';

  @override
  String get quickAddTitle => '快速添加';

  @override
  String quickAddDateLabel(String date) {
    return '日期：$date';
  }

  @override
  String get quickAddEmptyTitle => '没有置顶分类';

  @override
  String get quickAddEmptyMessage => '将分类置顶以使用快速添加。';

  @override
  String get quickAddAddAllFilled => '添加全部已填项';

  @override
  String get quickAddNothingToAdd => '没有可添加内容';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已添加 $_temp0 条记录';
  }

  @override
  String get quickAddInvalidNumber => '无效数字';

  @override
  String get quickAddNoteTooltip => '备注';

  @override
  String get quickAddDone => '完成';

  @override
  String get quickAddTextLabel => '文本';

  @override
  String get quickAddValueLabel => '数值';

  @override
  String get quickAddNoteLabel => '备注';

  @override
  String quickAddAddedSingle(String title) {
    return '已添加：$title';
  }

  @override
  String get quickAddAddButton => '添加';

  @override
  String get quickAddUndo => '撤销';

  @override
  String get quickAddUndone => '已撤销';

  @override
  String get educationWeeklyReviewCoachEmpty => '随着学习记录增加，导师会根据数据开始提供个人建议。';

  @override
  String get healthScoreEmptyMessage =>
      '准备状态评分根据真实健康数据计算。连接 Apple Health，或记录睡眠、活动、HRV 后，这里会显示评分。';

  @override
  String get healthScoreEmptyCta => '连接健康数据';

  @override
  String get financeDeleteConfirmTitle => '删除？';

  @override
  String get financeDeleteConfirmBody => '确定要删除此项吗？此操作无法撤销。';

  @override
  String get financeDeleteCancel => '取消';

  @override
  String get financeDeleteConfirm => '删除';

  @override
  String get healthStressHistoryEmpty => '暂无压力记录';

  @override
  String get healthTrainingEmpty => '暂无训练计划。添加第一个计划以开始。';

  @override
  String get healthTrainingNewProgram => '新建计划';

  @override
  String get healthTrainingEditProgram => '编辑计划';

  @override
  String get healthTrainingProgramName => '计划名称';

  @override
  String get healthTrainingTypeStrength => '力量';

  @override
  String get healthTrainingTypeCardio => '有氧运动';

  @override
  String get healthTrainingTypeStretch => '拉伸';

  @override
  String get healthTrainingTypeSport => '运动';

  @override
  String get healthTrainingWeeklyFrequency => '每周频次';

  @override
  String get healthTrainingDurationMin => '时长（分钟）';

  @override
  String get healthTrainingIntensityLow => '低';

  @override
  String get healthTrainingIntensityModerate => '中等';

  @override
  String get healthTrainingIntensityHigh => '高';

  @override
  String get healthTrainingNotes => '备注';

  @override
  String get healthTrainingActive => '进行中';

  @override
  String get healthTrainingCancel => '取消';

  @override
  String get healthTrainingSave => '保存';

  @override
  String get healthTrainingUnnamed => '未命名';

  @override
  String get healthTrainingPerWeekShort => '次/周';

  @override
  String get healthTrainingMinutesShort => '分钟';

  @override
  String get healthNutritionEmpty => '暂无饮食计划。添加第一个计划以开始。';

  @override
  String get healthNutritionAddPlan => '添加计划';

  @override
  String get healthNutritionNewPlan => '新建计划';

  @override
  String get healthNutritionEditPlan => '编辑计划';

  @override
  String get healthNutritionPlanName => '计划名称';

  @override
  String get healthNutritionTypeDaily => '每日';

  @override
  String get healthNutritionTypeWeekly => '每周';

  @override
  String get healthNutritionTargetCalories => '目标热量';

  @override
  String get healthNutritionProteinG => '蛋白质（g）';

  @override
  String get healthNutritionCarbsG => '碳水化合物（g）';

  @override
  String get healthNutritionFatsG => '脂肪（g）';

  @override
  String get healthNutritionMealsPerDay => '每日餐数';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 餐';
  }

  @override
  String get healthNutritionNotes => '备注';

  @override
  String get healthNutritionActive => '进行中';

  @override
  String get healthNutritionCancel => '取消';

  @override
  String get healthNutritionSave => '保存';

  @override
  String get healthNutritionUnnamed => '未命名';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty => '暂无药物或补充剂。添加第一项以开始。';

  @override
  String get healthMedsAddItem => '添加药物 / 补充剂';

  @override
  String get healthMedsNewItem => '新建项目';

  @override
  String get healthMedsEditItem => '编辑项目';

  @override
  String get healthMedsName => '名称';

  @override
  String get healthMedsTypeMedication => '药物';

  @override
  String get healthMedsTypeSupplement => '补充剂';

  @override
  String get healthMedsDose => '剂量';

  @override
  String get healthMedsFrequencyDaily => '每日';

  @override
  String get healthMedsFrequencyWeekly => '每周';

  @override
  String get healthMedsNotes => '备注';

  @override
  String get healthMedsActive => '使用中';

  @override
  String get healthMedsCancel => '取消';

  @override
  String get healthMedsSave => '保存';

  @override
  String get healthMedsUnnamed => '未命名';

  @override
  String get healthRoutineEmpty => '暂无例行事项。添加第一项以开始。';

  @override
  String get healthRoutineAddRoutine => '添加例行事项';

  @override
  String get healthRoutineNewRoutine => '新建例行事项';

  @override
  String get healthRoutineEditRoutine => '编辑例行事项';

  @override
  String get healthRoutineName => '例行事项名称';

  @override
  String get healthRoutineTypeDaily => '每日';

  @override
  String get healthRoutineTypeWeekly => '每周';

  @override
  String get healthRoutineCategoryHealth => '健康';

  @override
  String get healthRoutineCategoryMindset => '心态';

  @override
  String get healthRoutineCategoryMobility => '活动度';

  @override
  String get healthRoutineCategoryRecovery => '恢复';

  @override
  String get healthRoutineNotes => '备注';

  @override
  String get healthRoutineReminder => '提醒';

  @override
  String get healthRoutineActive => '进行中';

  @override
  String get healthRoutineCancel => '取消';

  @override
  String get healthRoutineSave => '保存';

  @override
  String get healthRoutineUnnamed => '未命名';

  @override
  String get healthRecoveryScreenTitle => '恢复中心';

  @override
  String get healthRecoveryLogTooltip => '记录睡眠数据';

  @override
  String get healthRecoveryAasmDisclaimer =>
      '睡眠评分基于 AASM 建议。HRV 和静息心率使用个人基线趋势，不使用统一阈值。';

  @override
  String get healthRecoveryEmpty => '暂无恢复数据。记录睡眠、HRV 或心率数据以查看恢复洞察。';

  @override
  String get healthRecoveryEmptyCta => '记录睡眠数据';

  @override
  String get healthRecoverySleepError => '加载睡眠数据时出错';

  @override
  String get healthRecoverySleepDurationTitle => '睡眠时长';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7 天平均：$hours 小时';
  }

  @override
  String get healthRecoveryMeetsAasm => '达到 AASM 建议';

  @override
  String get healthRecoveryBelowAasm => '低于 AASM 建议（7 小时以上）';

  @override
  String get healthRecoverySleepDebtTitle => '睡眠债（7 天）';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '比 AASM 目标少 $hours 小时';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV（RMSSD）基线';

  @override
  String get healthRecoveryHrvNote => '个人 21 天基线，不使用统一阈值。';

  @override
  String get healthRecoveryRhrTitle => '静息心率基线';

  @override
  String get healthRecoveryRhrNote => '静息心率高于个人基线可能表示尚未完全恢复。';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => '次/分';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return '当前：$value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return '基线：$value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => '准备状态评分';

  @override
  String get healthStressScreenTitle => '压力与心理';

  @override
  String get healthStressLogTooltip => '记录压力数据';

  @override
  String get healthStressPss10Title => 'PSS-10 感知压力问卷';

  @override
  String healthStressPss10LatestScore(int score) {
    return '最近评分：$score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return '完成时间：$date';
  }

  @override
  String get healthStressPss10Citation => 'PSS-10 衡量自我报告的感知压力，不提供诊断或评分分界值。';

  @override
  String get healthStressDailyLogTitle => '每日压力记录';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本周：$_temp0 条记录，$average';
  }

  @override
  String get healthStressDailyHint => '每日快速输入（0–10）。PSS-10 不可用时使用。';

  @override
  String get healthStressLogToday => '记录今天的压力';

  @override
  String get healthStressBreathworkTitle => '呼吸练习与冥想';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本周 $_temp0 次';
  }

  @override
  String get healthStressBreathworkNote => '行为修正项：最多为压力评分增加 +5 分（上限）';

  @override
  String get healthStressMoodTitle => '心情与认知';

  @override
  String get healthStressMoodEmpty => '本时段暂无心情条目。可在“今天”屏幕记录心情。';

  @override
  String get healthStressMoodSummaryTitle => '心情摘要';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本时段 $_temp0 条心情记录';
  }

  @override
  String get healthStressCorrelationTitle => '相关性洞察';

  @override
  String get healthStressCorrelationEmpty => '数据充足时，这里会显示压力、睡眠与 HRV 之间的相关性。';

  @override
  String get healthStressCorrelationNote => '相关性不代表因果关系，这些仅是观察到的模式。';

  @override
  String get healthPss10ResultDisclaimer =>
      '此评分反映你过去一个月的感知压力，并非临床诊断。如果压力显著，请考虑咨询医疗专业人员。';

  @override
  String get healthPss10Reference =>
      '参考文献：Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => '从不';

  @override
  String get healthPss10OptionAlmostNever => '几乎从不';

  @override
  String get healthPss10OptionSometimes => '有时';

  @override
  String get healthPss10OptionFairlyOften => '较常';

  @override
  String get healthPss10OptionVeryOften => '很常';

  @override
  String get healthPss10Question1 => '过去一个月中，你有多常因意外发生的事而感到不安？';

  @override
  String get healthPss10Question2 => '过去一个月中，你有多常觉得无法控制生活中的重要事情？';

  @override
  String get healthPss10Question3 => '过去一个月中，你有多常感到紧张和有压力？';

  @override
  String get healthPss10Question4 => '过去一个月中，你有多常对自己处理个人问题的能力感到有信心？';

  @override
  String get healthPss10Question5 => '过去一个月中，你有多常觉得事情正朝着对自己有利的方向发展？';

  @override
  String get healthPss10Question6 => '过去一个月中，你有多常觉得无法应付所有必须做的事情？';

  @override
  String get healthPss10Question7 => '过去一个月中，你有多常能够控制生活中的烦心事？';

  @override
  String get healthPss10Question8 => '过去一个月中，你有多常觉得一切尽在掌握之中？';

  @override
  String get healthPss10Question9 => '过去一个月中，你有多常因无法控制的事情而生气？';

  @override
  String get healthPss10Question10 => '过去一个月中，你有多常觉得困难堆积如山，无法克服？';

  @override
  String get healthTimelinePreventiveTitle => '预防性筛查';

  @override
  String get healthTimelineDueOverdue => '到期 / 逾期';

  @override
  String get healthTimelineUpcoming => '即将到来';

  @override
  String get healthTimelineHistory => '历史记录';

  @override
  String get healthTimelinePreventiveDisclaimer => '一般健康提醒。个性化建议请咨询医疗服务提供者。';

  @override
  String get healthAnalyticsCorrelationTitle => '相关性矩阵';

  @override
  String get healthAnalyticsNeedsMoreData => '分析至少需要几周的数据';

  @override
  String get healthAnalyticsPerformanceTitle => '表现分析';

  @override
  String get healthAnalyticsNoPerformanceIssues => '未发现表现问题';

  @override
  String get healthAnalyticsDeficiencyTitle => '缺乏检测';

  @override
  String get healthAnalyticsNoDeficiencies => '未发现缺乏情况';

  @override
  String get healthAnalyticsInjuryTitle => '受伤预测';

  @override
  String get healthAnalyticsLoadError => '无法加载数据';

  @override
  String get healthFitnessLoadError => '无法加载数据';

  @override
  String get educationAnalyticsEmpty => '尚无学习活动。添加科目并记录学习后，这里会显示分析。';

  @override
  String get educationAnalyticsNoSubjects => '此范围内暂无学习记录。';

  @override
  String get educationAnalyticsError => '无法加载分析。';

  @override
  String get educationAnalyticsUnitHours => '小时';

  @override
  String get educationAnalyticsUnitDays => '天';

  @override
  String get trackersTitle => '测量';

  @override
  String get trackersAddTooltip => '添加测量';

  @override
  String get trackersSegmentActive => '使用中';

  @override
  String get trackersSegmentArchived => '已归档';

  @override
  String get trackersEmptyActive => '暂无测量。';

  @override
  String get trackersEmptyArchived => '没有已归档的测量。';

  @override
  String get trackersMenuEdit => '编辑';

  @override
  String get trackersMenuPin => '置顶';

  @override
  String get trackersMenuUnpin => '取消置顶';

  @override
  String get trackersMenuMoveUp => '上移置顶项';

  @override
  String get trackersMenuMoveDown => '下移置顶项';

  @override
  String get trackersMenuArchive => '归档';

  @override
  String get trackersMenuUnarchive => '取消归档';

  @override
  String get trackersMaxPinned => '最多置顶 6 项';

  @override
  String get trackersInvalidTarget => '无效目标值';

  @override
  String get trackersSheetNewTitle => '新建测量';

  @override
  String get trackersSheetEditTitle => '编辑测量';

  @override
  String get trackersFieldTitle => '标题';

  @override
  String get trackersFieldValueType => '数值类型';

  @override
  String get trackersFieldUnit => '单位（可选）';

  @override
  String get trackersFieldEnableTarget => '启用目标';

  @override
  String get trackersFieldTargetValue => '目标值';

  @override
  String get trackersFieldTargetDirection => '目标方向';

  @override
  String get trackersFieldAggregation => '汇总方式';

  @override
  String get trackersFieldScaleMin => '量表最小值';

  @override
  String get trackersFieldScaleMax => '量表最大值';

  @override
  String get trackersFieldIcon => '图标';

  @override
  String get trackersFieldColor => '颜色';

  @override
  String get trackersDirectionAtLeast => '至少';

  @override
  String get trackersDirectionAtMost => '至多';

  @override
  String get trackersDirectionExact => '恰好';

  @override
  String get trackersAggregationSum => '求和';

  @override
  String get trackersAggregationAverage => '平均';

  @override
  String get trackersAggregationLast => '最后一项';

  @override
  String get trackersButtonCancel => '取消';

  @override
  String get trackersButtonSave => '保存';

  @override
  String get trackersTypeBoolean => '是/否';

  @override
  String get trackersTypeText => '文本';

  @override
  String get trackersTypeScale => '量表';

  @override
  String get trackersTypeNumeric => '数值';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackersIconFitness => '体能';

  @override
  String get trackersIconFood => '食物';

  @override
  String get trackersIconMoney => '金钱';

  @override
  String get trackersIconRead => '阅读';

  @override
  String get trackersIconMood => '心情';

  @override
  String get trackersIconWater => '饮水';

  @override
  String get trackersIconSleep => '睡眠';

  @override
  String get trackersIconCheck => '勾选';

  @override
  String get trackersIconStar => '星标';

  @override
  String get trackersColorDefault => '默认';

  @override
  String get trackersColorBlue => '蓝色';

  @override
  String get trackersColorGreen => '绿色';

  @override
  String get trackersColorOrange => '橙色';

  @override
  String get trackersColorPurple => '紫色';

  @override
  String get trackersColorPink => '粉色';

  @override
  String get trackersColorRed => '红色';

  @override
  String get trackersColorTeal => '蓝绿色';

  @override
  String get trackerDetailDeletedEntriesTitle => '已删除条目';

  @override
  String get trackerDetailDeletedEntriesEmpty => '没有可恢复的已删除条目。';

  @override
  String get trackerDetailRestoreEntry => '恢复';

  @override
  String get trackerDetailRestoreExplanation => '恢复会将相同数值、日期和备注重新添加到此测量。';

  @override
  String get trackerDetailTitle => '测量';

  @override
  String get trackerDetailNotFound => '未找到测量';

  @override
  String get trackerDetailAddEntryTooltip => '添加条目';

  @override
  String get trackerDetailEmptyEntries => '暂无条目。';

  @override
  String get trackerDetailMenuEdit => '编辑';

  @override
  String get trackerDetailMenuDelete => '删除';

  @override
  String get trackerDetailDeleteDialogTitle => '删除条目？';

  @override
  String get trackerDetailDeleteDialogBody => '这将从测量中移除此条目。';

  @override
  String get trackerDetailButtonCancel => '取消';

  @override
  String get trackerDetailButtonDelete => '删除';

  @override
  String get trackerDetailButtonSave => '保存';

  @override
  String get trackerDetailEntrySheetNewTitle => '新建条目';

  @override
  String get trackerDetailEntrySheetEditTitle => '编辑条目';

  @override
  String get trackerDetailPickDate => '选择日期';

  @override
  String get trackerDetailPickTime => '选择时间';

  @override
  String get trackerDetailEntryDone => '完成';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackerDetailEntryFieldText => '文本';

  @override
  String get trackerDetailEntryFieldValue => '数值';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackerDetailEntryFieldNote => '备注（可选）';

  @override
  String get trackerDetailValueDone => '完成';

  @override
  String get trackerDetailValueNotDone => '未完成';

  @override
  String get trackerDetailValueText => '文本';

  @override
  String get trackerDetailTypeBoolean => '是/否';

  @override
  String get trackerDetailTypeText => '文本';

  @override
  String get trackerDetailTypeScale => '量表';

  @override
  String get trackerDetailTypeNumeric => '数值';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get archiveTitle => '归档中心';

  @override
  String get archiveActionCancel => '取消';

  @override
  String get archiveActionSelect => '选择';

  @override
  String get archiveSearchLabel => '搜索已归档分类';

  @override
  String get archiveEmptyTitle => '没有已归档分类';

  @override
  String get archiveEmptyMessage => '已归档分类会显示在这里。';

  @override
  String archiveArchivedOn(String date) {
    return '归档于 $date';
  }

  @override
  String get archiveMenuUnarchive => '取消归档';

  @override
  String get archiveMenuDeletePermanently => '永久删除';

  @override
  String archiveSelectedCount(int count) {
    return '已选择：$count';
  }

  @override
  String get archiveBulkDelete => '删除';

  @override
  String archiveBulkUnarchive(int count) {
    return '取消归档（$count）';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '取消归档“$title”？';
  }

  @override
  String get archiveUnarchiveManyTitle => '取消归档所选分类？';

  @override
  String get archiveDialogCancel => '取消';

  @override
  String get archiveDialogUnarchive => '取消归档';

  @override
  String get archiveDialogDeletePermanently => '永久删除';

  @override
  String archiveDeleteOneTitle(String title) {
    return '永久删除“$title”？';
  }

  @override
  String get archiveDeleteOneBody =>
      '此操作无法撤销。此测量及其条目和计划将被删除。云端删除需要网络连接，确认前会保持待处理状态。';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '永久删除 $_temp0 个分类？';
  }

  @override
  String get archiveDeleteManyBody =>
      '此操作无法撤销。这些测量及其条目和计划将被删除。云端删除需要网络连接，确认前会保持待处理状态。';

  @override
  String get archiveRemotePending => '云端删除尚未确认，请连接网络并重试。';

  @override
  String get archiveDeletedLocally => '已从此设备删除，云端删除待处理。';

  @override
  String get archiveRemoteConfirmed => '云端删除已确认。';

  @override
  String get archiveSelectionChanged => '归档内容已更改，请检查选择后重试。';

  @override
  String get archiveSnackRestored => '已恢复';

  @override
  String get archiveSnackDeleted => '已永久删除';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已永久删除 $_temp0 个分类';
  }

  @override
  String get archiveDateToday => '今天';

  @override
  String get archiveDateYesterday => '昨天';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天前';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$year/$month/$day';
  }

  @override
  String get exportTitle => '导出';

  @override
  String get exportSectionFormat => '格式';

  @override
  String get exportSectionCategory => '分类';

  @override
  String get exportSectionDateRange => '日期范围';

  @override
  String get exportSectionPreview => '预览';

  @override
  String get exportAllCategories => '全部分类';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title（已归档）';
  }

  @override
  String get exportFieldCategory => '分类';

  @override
  String get exportIncludeArchived => '包含已归档分类';

  @override
  String get exportRangeCustom => '自定义';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '将导出：$_temp0 条记录';
  }

  @override
  String exportPreviewSkipped(int count) {
    return '已跳过无效项：$count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return '范围：$start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return '分类：$label';
  }

  @override
  String get exportButtonExport => '导出到文件';

  @override
  String get exportButtonExporting => '正在导出…';

  @override
  String get exportLastPathTitle => '上次导出路径';

  @override
  String get exportCopyPath => '复制路径';

  @override
  String get exportSnackPathCopied => '路径已复制';

  @override
  String get exportErrorTitle => '导出失败';

  @override
  String get exportSnackFailed => '导出失败';

  @override
  String get exportSnackDone => '已导出';

  @override
  String get searchTitle => '搜索';

  @override
  String searchTabEntries(int count) {
    return '条目（$count）';
  }

  @override
  String searchTabCategories(int count) {
    return '分类（$count）';
  }

  @override
  String get searchLoadingTitle => '正在加载';

  @override
  String get searchLoadingMessage => '正在准备搜索…';

  @override
  String get searchTypeToSearchTitle => '输入以搜索';

  @override
  String get searchEntriesHint => '按备注、数值或分类搜索条目。';

  @override
  String get searchCategoriesHint => '按标题搜索分类。';

  @override
  String get searchNoResultsTitle => '没有结果';

  @override
  String get searchNoResultsMessage => '请尝试其他搜索词。';

  @override
  String get searchAreasOffNote => '已关闭的记忆类别中的记录不会被搜索。';

  @override
  String get searchAreasOffOpen => '打开记忆设置';

  @override
  String searchShowingLatest(int count) {
    return '显示最近 $count 条（细化搜索可查看更多）';
  }

  @override
  String get searchFieldLabel => '搜索';

  @override
  String get searchFilterAll => '全部';

  @override
  String get searchFilterCustom => '自定义';

  @override
  String get searchIncludeArchived => '包含已归档项';

  @override
  String get searchFieldCategory => '分类';

  @override
  String get searchAllCategories => '全部分类';

  @override
  String get searchCategoryArchived => '已归档';

  @override
  String get searchCategoryActive => '进行中';

  @override
  String get searchErrorTitle => '无法加载搜索';

  @override
  String get healthLogsTitle => '应用日志';

  @override
  String get healthLogsLoadingTitle => '正在加载日志';

  @override
  String get healthLogsLoadingMessage => '正在获取最近的应用日志…';

  @override
  String get healthLogsErrorTitle => '无法加载日志';

  @override
  String get healthLogsRetry => '重试';

  @override
  String get healthLogsFilterAll => '全部';

  @override
  String get healthLogsFilterError => '错误';

  @override
  String get healthLogsFilterWarn => '警告';

  @override
  String get healthLogsFilterInfo => '信息';

  @override
  String get healthLogsCopy => '复制';

  @override
  String get healthLogsExport => '导出';

  @override
  String get healthLogsClear => '清除';

  @override
  String healthLogsShowingLatest(int count) {
    return '显示最近 $count 条';
  }

  @override
  String get healthLogsEmptyTitle => '暂无日志';

  @override
  String get healthLogsEmptyMessage => '应用日志会显示在这里。';

  @override
  String get healthLogsEmptyFilterTitle => '此筛选条件下暂无日志';

  @override
  String get healthLogsEmptyFilterMessage => '请尝试其他筛选条件。';

  @override
  String get healthLogsSnackCopied => '已复制';

  @override
  String get healthLogsExportUnsupported => '暂不支持导出';

  @override
  String healthLogsExportedTo(String path) {
    return '已导出至 $path';
  }

  @override
  String get healthLogsExportFailed => '导出失败';

  @override
  String get healthLogsClearDialogTitle => '清除全部应用日志？';

  @override
  String get healthLogsClearDialogBody => '这将永久移除全部应用日志。';

  @override
  String get healthLogsDialogCancel => '取消';

  @override
  String get healthLogsDialogClear => '清除';

  @override
  String get healthLogsSnackCleared => '日志已清除';

  @override
  String get calendarTitle => '归档';

  @override
  String get calendarEmptyDay => '当天暂无条目。';

  @override
  String get calendarUnknownLabel => '未知';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return '月度 • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => '上一个';

  @override
  String get monthlyNextTooltip => '下一个';

  @override
  String monthlyBestStreak(int count) {
    return '最长连续记录：$count';
  }

  @override
  String get monthlyWeekdayMon => '周一';

  @override
  String get monthlyWeekdayTue => '周二';

  @override
  String get monthlyWeekdayWed => '周三';

  @override
  String get monthlyWeekdayThu => '周四';

  @override
  String get monthlyWeekdayFri => '周五';

  @override
  String get monthlyWeekdaySat => '周六';

  @override
  String get monthlyWeekdaySun => '周日';

  @override
  String monthlyDayDone(int done, int total) {
    return '已完成：$done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项指标';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0 小时';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 周';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '每周 $_temp0 天';
  }

  @override
  String get templatesMetaFastCycle => '快速周期';

  @override
  String get templatesMetaSustainable => '可持续';

  @override
  String get templatesMetaLowCarbGrams => '碳水少于 100 g';

  @override
  String get templatesMetaMinuteRange => '45–60 分钟';

  @override
  String get templatesMetaDaily => '每日';

  @override
  String get templatesDomainBloodwork => '血液';

  @override
  String get templatesDomainBreathing => '呼吸';

  @override
  String get templatesDomainRoutine => '例行事项';

  @override
  String get templatesDomainDiet => '饮食';

  @override
  String get templatesDomainWorkout => '锻炼';

  @override
  String get templatesDomainSleep => '睡眠';

  @override
  String get templatesBreathingBoxTitle => '箱式呼吸';

  @override
  String get templatesBreathingBoxTagline => '平衡与专注';

  @override
  String get templatesBreathing478Title => '4-7-8 技巧';

  @override
  String get templatesBreathing478Tagline => '睡前平静';

  @override
  String get templatesBreathingCoherentTitle => '协调呼吸';

  @override
  String get templatesBreathingCoherentTagline => '心率变异性';

  @override
  String get templatesBreathingTriangleTitle => '三角呼吸';

  @override
  String get templatesBreathingTriangleTagline => '简单入门';

  @override
  String get templatesBreathingExtendedTitle => '延长呼气';

  @override
  String get templatesBreathingExtendedTagline => '副交感神经激活';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => '精力与韧性';

  @override
  String get templatesRoutineMorningTitle => '晨间例行安排';

  @override
  String get templatesRoutineMorningTagline => '理想一天的开始';

  @override
  String get templatesRoutineEveningTitle => '晚间例行安排';

  @override
  String get templatesRoutineEveningTagline => '休息与准备';

  @override
  String get templatesRoutineDeepWorkTitle => '深度工作时段';

  @override
  String get templatesRoutineDeepWorkTagline => '90 分钟专注时段';

  @override
  String get templatesDietMediterraneanTitle => '地中海饮食';

  @override
  String get templatesDietMediterraneanTagline => '长期均衡';

  @override
  String get templatesDietLowCarbTitle => '低碳水';

  @override
  String get templatesDietLowCarbTagline => '血糖控制';

  @override
  String get templatesDietFasting168Title => '16/8 间歇性禁食';

  @override
  String get templatesDietFasting168Tagline => '代谢灵活性';

  @override
  String get templatesWorkoutPplTitle => '推 / 拉 / 腿';

  @override
  String get templatesWorkoutPplTagline => '经典增肌训练';

  @override
  String get templatesWorkoutFullBodyTitle => '全身训练';

  @override
  String get templatesWorkoutFullBodyTagline => '初级';

  @override
  String get templatesWorkoutZone2Title => '二区有氧';

  @override
  String get templatesWorkoutZone2Tagline => '线粒体能力';

  @override
  String get templatesSleepHygieneTitle => '睡眠卫生方案';

  @override
  String get templatesSleepHygieneTagline => '昼夜节律重置';

  @override
  String get templatesSleepBlueLightTitle => '减少蓝光';

  @override
  String get templatesSleepBlueLightTagline => '保护褪黑素';

  @override
  String get todayMoodTrendEmpty => '暂无心情条目，从记录今天开始。';

  @override
  String get todayMoodSaveError => '无法保存，请重试。';

  @override
  String get todayMoodEmotionHappy => '开心';

  @override
  String get todayMoodEmotionPeaceful => '平静';

  @override
  String get todayMoodEmotionMotivated => '有动力';

  @override
  String get todayMoodEmotionWorried => '担忧';

  @override
  String get todayMoodEmotionStressed => '有压力';

  @override
  String get todayMoodEmotionTired => '疲惫';

  @override
  String get todayMoodEmotionSad => '悲伤';

  @override
  String get todayMoodEmotionAngry => '生气';

  @override
  String get todayMoodEmotionFocused => '专注';

  @override
  String get todayMoodEmotionJoyful => '喜悦';

  @override
  String get todayMoodEmotionGrateful => '感恩';

  @override
  String get todayMoodEmotionAnxious => '焦虑';

  @override
  String get todayMoodTriggerWork => '工作';

  @override
  String get todayMoodTriggerFamily => '家庭';

  @override
  String get todayMoodTriggerHealth => '健康';

  @override
  String get todayMoodTriggerMoney => '金钱';

  @override
  String get todayMoodTriggerRelationship => '关系';

  @override
  String get todayMoodTriggerSleep => '睡眠';

  @override
  String get todayMoodTriggerOther => '其他';

  @override
  String get lifeMeditationOutlineNote => '这是计划大纲，请按自己的节奏完成上方步骤。';

  @override
  String get financePortfolioEmptyTitle => '你尚未添加资产。';

  @override
  String get financePortfolioEmptyBody => '输入所拥有资产的当前价值，这里会显示净资产和配置比例。';

  @override
  String get financePortfolioAddAssetButton => '添加资产';

  @override
  String get financePortfolioFormAddTitle => '添加资产';

  @override
  String get financePortfolioFormEditTitle => '编辑资产';

  @override
  String get financePortfolioFieldName => '资产名称';

  @override
  String get financePortfolioFieldType => '类型（例如：现金、黄金、基金）';

  @override
  String get financePortfolioFieldValue => '当前价值';

  @override
  String get financeFormSaveButton => '保存';

  @override
  String get financeFormDeleteButton => '删除';

  @override
  String get financeAssetTypeOther => '其他';

  @override
  String get financeBudgetEmptyTitle => '你尚未添加预算。';

  @override
  String get financeBudgetEmptyBody => '为各分类设置每月限额，支出会根据真实交易自动计算。';

  @override
  String get financeBudgetAddButton => '添加预算';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total 预算';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '已使用 $percent%';
  }

  @override
  String get financeBudgetFormAddTitle => '添加预算';

  @override
  String get financeBudgetFormEditTitle => '编辑预算';

  @override
  String get financeBudgetFieldCategory => '分类';

  @override
  String get financeBudgetFieldLimit => '每月限额';

  @override
  String get financeGoalsEmptyTitle => '你尚未添加目标。';

  @override
  String get financeGoalsEmptyBody => '设定储蓄目标，我们会追踪进度和预计完成时间。';

  @override
  String get financeGoalsAddButton => '添加目标';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个进行中的目标 · 平均';
  }

  @override
  String get financeGoalsEtaCompleted => '已完成';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '约 $_temp0 个月 · 每月 $amount';
  }

  @override
  String get financeGoalsEtaNoContribution => '未设置每月投入';

  @override
  String get financeGoalsFormAddTitle => '添加目标';

  @override
  String get financeGoalsFormEditTitle => '编辑目标';

  @override
  String get financeGoalsFieldName => '目标名称';

  @override
  String get financeGoalsFieldTarget => '目标金额';

  @override
  String get financeGoalsFieldCurrent => '当前金额';

  @override
  String get financeGoalsFieldMonthly => '每月投入';

  @override
  String get financeSubsEmptyTitle => '你尚未添加订阅。';

  @override
  String get financeSubsEmptyBody => '添加有效订阅，在一处查看每月总费用。';

  @override
  String get financeSubsAddSubscriptionButton => '添加订阅';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项有效订阅';
  }

  @override
  String get financeSubsPerMonth => '/ 月';

  @override
  String get financeSubsPerYear => '/ 年';

  @override
  String get financeSubsFormAddTitle => '添加订阅';

  @override
  String get financeSubsFormEditTitle => '编辑订阅';

  @override
  String get financeSubsFieldName => '名称';

  @override
  String get financeSubsFieldAmount => '金额';

  @override
  String get financeSubsFieldCategory => '分类（例如：娱乐）';

  @override
  String get financeSubsPeriodMonthly => '每月';

  @override
  String get financeSubsPeriodYearly => '每年';

  @override
  String get diagnosticsTopBarLabel => '设置 · 诊断';

  @override
  String get diagnosticsTitle => '诊断';

  @override
  String get diagnosticsIntro => '此文件包含技术信息和最近日志，用于排查问题。';

  @override
  String get diagnosticsGenerating => '正在生成…';

  @override
  String get diagnosticsGenerateExport => '生成并导出';

  @override
  String get diagnosticsExportFailed => '导出失败';

  @override
  String get diagnosticsExportSuccess => '诊断信息已导出';

  @override
  String get diagnosticsLastGenerated => '上次生成';

  @override
  String get diagnosticsCopyPath => '复制路径';

  @override
  String get diagnosticsPathCopied => '路径已复制';

  @override
  String get aiJournalTitle => '快速记录';

  @override
  String get aiJournalInstruction => '告诉我你今天做了什么，我来帮你记录。';

  @override
  String get aiJournalHint => '例如：“训练了 45 分钟，吃了鸡肉沙拉约 500 卡，喝了 2L 水，学了 30 分钟数学”';

  @override
  String get aiJournalSubmitButton => '分析并记录';

  @override
  String get aiJournalStatusAnalyzing => '正在分析…';

  @override
  String get aiJournalStatusApplying => '正在应用…';

  @override
  String get aiJournalStatusCancelled => '已取消。';

  @override
  String get aiJournalNothingApplied => '未能保存任何内容，你的文本仍在。请重试或手动记录。';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已应用 $_temp0 项操作';
  }

  @override
  String get aiJournalCloudDisabled => 'AI 未启用。文本已保留，仍可手动记录。';

  @override
  String get healthNoTrainingYet => '尚未记录训练。使用添加按钮记录首次训练。';

  @override
  String get healthNoBodyDataYet => '暂无身体成分数据。';

  @override
  String get healthNoNutritionYet => '尚未记录饮食。使用添加按钮记录第一餐。';

  @override
  String get healthNoMealsLogged => '今天尚未记录餐食。';

  @override
  String get healthBiologyTopBarLabel => '健康 · 生物指标';

  @override
  String get healthNoVitalsYet => '暂无生命体征测量。使用添加按钮记录首次读数。';

  @override
  String get healthNoBloodPanelYet => '尚未记录血液检查组。';

  @override
  String get healthNoNutrientPanelYet => '尚未记录营养检查组。';

  @override
  String get healthSupplementStackTitle => '今日补充剂';

  @override
  String get archivedCatsTitle => '已归档分类';

  @override
  String get archivedCatsEmptyTitle => '没有已归档标题';

  @override
  String get archivedCatsEmptyMessage => '归档一个分类后即可在此查看。';

  @override
  String get archivedCatsErrorTitle => '无法加载已归档分类';

  @override
  String get archivedCatsErrorMessage => '请重试。';

  @override
  String archivedCatsUnitLabel(String unit) {
    return '单位：$unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => '取消归档';

  @override
  String get archivedCatsUnarchivedSnack => '分类已取消归档';

  @override
  String get archivedCatsActionFailedSnack => '操作失败';

  @override
  String get archivedCatsTypeBoolean => '是/否';

  @override
  String get archivedCatsTypeText => '文本';

  @override
  String get archivedCatsTypeScale => '量表';

  @override
  String get archivedCatsTypeNumeric => '数值';

  @override
  String get sysRecoverySecurityWarning => '安全警告';

  @override
  String get sysRecoveryDbFailed => '无法打开数据库。';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      '应用目前无法访问数据安全密钥。请在安全存储可用时重试，或联系支持。重置本地数据无法恢复密钥访问。';

  @override
  String get sysRecoveryTemporaryFault =>
      '你的数据仍在这部手机上。请释放存储空间或稍等片刻，然后再试一次。如果问题仍然存在，请联系支持。';

  @override
  String get sysRecoveryResetUnfinished => '重置尚未完成。部分数据可能已被删除。继续操作会删除其余数据。';

  @override
  String get sysRecoveryFaultPersists =>
      '应用多次启动都无法打开你的数据。数据仍在这部手机上。请先重启手机、更新应用，然后再试一次。如果仍然无效，请联系支持，或重置并重新开始。';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return '你的数据仍在这部手机上，但在手机备份或更换时，其安全密钥没有一并转移过来。\n\n请在旧手机上更新应用，并通过设置中的“$feature”创建迁移文件。或者，从加密的电脑备份中重新设置这部手机。\n\n如果你已不再拥有旧手机，这些数据将无法打开。你可以重置并重新开始。';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return '你的数据仍在这部手机上，但在手机备份或更换时，其安全密钥没有一并转移过来。\n\n请在旧手机上更新应用，并通过设置中的“$feature”创建迁移文件。\n\n如果你已不再拥有旧手机，这些数据将无法打开。你可以重置并重新开始。';
  }

  @override
  String get sysRecoveryKeyMissingResetNote => '重置会永久删除这部手机上的数据，且无法撤销。';

  @override
  String get sysRecoveryRetry => '再试一次';

  @override
  String get sysRecoveryResetLocalDestructive => '重置本地数据（破坏性操作）';

  @override
  String get sysRecoveryResetTitle => '重置全部本地数据？';

  @override
  String get sysRecoveryResetWarning => '这将永久删除所有本地健康、财务及个人数据。';

  @override
  String get sysRecoveryResetIrreversible => '此操作无法撤销。';

  @override
  String get sysRecoveryCancel => '取消';

  @override
  String get sysRecoveryResetEverything => '重置全部内容';

  @override
  String get sysRecoveryConfirmTitle => '确认重置';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return '请输入“$token”以确认：';
  }

  @override
  String get sysRecoveryConfirm => '确认';

  @override
  String get safeRecoveryCriticalError => '严重错误';

  @override
  String get safeRecoveryHeadline => '出现了问题。';

  @override
  String get safeRecoveryQuote => '“LifeOS 无法安全继续运行，请尝试重启应用。”';

  @override
  String get safeRecoveryRestart => '重启应用';

  @override
  String get safeRecoveryResetLocal => '重置本地数据';

  @override
  String get safeRecoveryResetDialogTitle => '重置数据？';

  @override
  String get safeRecoveryResetDialogBody => '全部本地数据将被删除，此操作无法撤销。';

  @override
  String get safeRecoveryResetDialogCancel => '取消';

  @override
  String get safeRecoveryResetDialogConfirm => '重置';

  @override
  String get backFabLabel => '返回';

  @override
  String get dosedTagAdd => '添加';

  @override
  String get aiConfirmReviewTitle => '检查 AI 结果';

  @override
  String get aiConfirmActionsTitle => '确认操作';

  @override
  String aiConfirmConfidence(int percent) {
    return '置信度：$percent%';
  }

  @override
  String get aiConfirmCancel => '取消';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '应用 $count 项操作',
      one: '应用 $count 项操作',
      zero: '应用操作',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty => '暂无进行中的目标。请在上方创建第一个目标。';

  @override
  String get educationPomodoroFocusTip => '保护专注时段，这次先处理最难的任务，把干扰留到之后。';

  @override
  String get educationPomodoroFocusLabel => '专注时段';

  @override
  String get educationPomodoroBreakLabel => '休息';

  @override
  String get educationPomodoroSessionsEmpty => '今天暂无学习记录。';

  @override
  String get educationPomodoroCourseLabel => '科目';

  @override
  String get educationPomodoroCoursePick => '选择科目';

  @override
  String get educationPomodoroNoCourses => '请先添加科目，以便保存专注时间并在分析中显示。';

  @override
  String get educationPomodoroAddCourse => '添加科目';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个已完成的专注时段无法保存。',
      one: '1 个已完成的专注时段无法保存。',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => '今天已保存';

  @override
  String get educationPomodoroStatusDone => '完成';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get stressLevelOptimal => '最佳——就绪';

  @override
  String get stressLevelLow => '低压力';

  @override
  String get stressLevelModerate => '中等负荷';

  @override
  String get stressLevelHigh => '高负担';

  @override
  String get stressLevelOverreached => '负荷过度';

  @override
  String get stressFactorHrv => 'HRV（RMSSD）';

  @override
  String get stressFactorRestingHr => '静息心率';

  @override
  String get stressFactorSleepDebt => '睡眠债';

  @override
  String get stressFactorTrainingLoad => '训练负荷';

  @override
  String get stressFactorNasaTlx => '主观评分（NASA-TLX）';

  @override
  String get recoveryLevelReady => '就绪';

  @override
  String get recoveryLevelModerate => '中等';

  @override
  String get recoveryLevelFatigued => '疲劳';

  @override
  String get recoveryLevelRest => '休息';

  @override
  String get recoveryRecHrvBelowBaseline => 'HRV 低于基线，考虑安排轻松的一天';

  @override
  String get recoveryRecHrvSuppressed => 'HRV 明显下降，请优先休息';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return '静息心率升高 $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return '昨晚仅睡了 $hours 小时';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '累计睡眠债 $hours 小时';
  }

  @override
  String get recoveryRecHighTrainingLoad => '近期训练负荷较高，请关注恢复';

  @override
  String get recoveryRecGood => '恢复状况良好，可以准备训练';

  @override
  String get financeTodayNoTransactions => '今天暂无交易。';

  @override
  String get categoriesHeading => '分类';

  @override
  String get brainMoodSaveFailed => '无法保存，请重试。';

  @override
  String get brainMoodScaleVeryBad => '很差';

  @override
  String get brainMoodScaleBad => '差';

  @override
  String get brainMoodScaleOkay => '还行';

  @override
  String get brainMoodScaleGood => '好';

  @override
  String get brainMoodScaleVeryGood => '很好';

  @override
  String get brainEnergyScaleVeryLow => '很低';

  @override
  String get brainEnergyScaleLow => '低';

  @override
  String get brainEnergyScaleMedium => '中等';

  @override
  String get brainEnergyScaleHigh => '高';

  @override
  String get brainEnergyScaleVeryHigh => '很高';

  @override
  String get brainCycleSaveFailed => '无法保存，请重试。';

  @override
  String get brainCyclePhaseBlurbMenstrual => '周期开始了，给自己一些空间。';

  @override
  String get brainCyclePhaseBlurbFollicular => '精力上升，适合尝试新事物。';

  @override
  String get brainCyclePhaseBlurbOvulation => '精力高峰时段。';

  @override
  String get brainCyclePhaseBlurbLuteal => '节奏放缓的阶段，请优先休息。';

  @override
  String get brainCyclePhaseMenstrual => '月经期';

  @override
  String get brainCyclePhaseFollicular => '卵泡期';

  @override
  String get brainCyclePhaseOvulation => '排卵期';

  @override
  String get brainCyclePhaseLuteal => '黄体期';

  @override
  String get onboardingRecoAddFailed => '无法添加，请重试。';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已添加 $_temp0 项例行事项和 1 个计划';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已添加 $_temp0 项例行事项';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7 天睡眠重启';

  @override
  String get onboardingRecoProgramMorningReset21 => '21 天晨间重启';

  @override
  String get onboardingRecoProgramHabit66 => '66 天新习惯';

  @override
  String get todayHydrationAddButton => '添加';

  @override
  String get healthInsightSleepDebtTitle => '累计睡眠债';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return '过去一周检测到 $hours 小时睡眠债。AASM 建议每晚睡眠 7 小时以上。';
  }

  @override
  String get healthInsightSleepDebtStep1 => '接下来几晚争取多睡 30–60 分钟';

  @override
  String get healthInsightSleepDebtStep2 => '保持稳定的睡眠作息';

  @override
  String get healthInsightSleepDebtStep3 => '睡前 1 小时限制屏幕时间';

  @override
  String get healthInsightLoadSpikeTitle => '训练负荷骤增';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return '每周训练负荷比上周增加 $percent%。负荷迅速增加可能提高受伤风险。';
  }

  @override
  String get healthInsightLoadSpikeStep1 => '考虑安排较轻的训练或主动恢复日';

  @override
  String get healthInsightLoadSpikeStep2 => '留意异常疲劳或关节不适';

  @override
  String get healthInsightLoadSpikeStep3 => '每周逐步增加 10–15% 的训练负荷';

  @override
  String get healthInsightStressHighTitle => '检测到压力升高';

  @override
  String healthInsightStressHighReason(int score) {
    return '你的压力评分为 $score/100。';
  }

  @override
  String get healthInsightStressHighStep1 => '尝试 5 分钟呼吸练习';

  @override
  String get healthInsightStressHighStep2 => '如有可能，到户外短暂散步';

  @override
  String get healthInsightStressHighStep3 => '可考虑记录压力来源，帮助提高觉察。';

  @override
  String get healthInsightNutritionTitle => '营养偏离目标';

  @override
  String healthInsightNutritionReason(int score) {
    return '你的饮食达标评分为 $score/100。';
  }

  @override
  String get healthInsightNutritionStep1 => '检查热量和宏量营养素目标';

  @override
  String get healthInsightNutritionStep2 => '提前规划接下来 2–3 天的餐食';

  @override
  String get healthInsightNutritionStep3 => '如果记录困难，先关注蛋白质摄入';

  @override
  String get healthInsightCardioTitle => '心血管代谢指标';

  @override
  String get healthInsightCardioReason => '部分心血管代谢指标超出正常范围。';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return '你的平均血压（$systolic/$diastolic mmHg）超出正常范围。';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return '你的 HbA1c（$value）超出正常范围。';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return '你的平均血压（$systolic/$diastolic mmHg）和 HbA1c（$hba1c）超出正常范围。';
  }

  @override
  String get healthInsightCardioStep1 => '与医疗服务提供者讨论这些趋势';

  @override
  String get healthInsightCardioStep2 => '继续定期监测';

  @override
  String get healthInsightCardioDisclaimer => '这不是医学诊断。临床解读请咨询医疗专业人员。';

  @override
  String get healthInsightSystemStrainTitleHigh => '系统负担较高';

  @override
  String get healthInsightSystemStrainTitleElevated => '系统负担升高';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return '综合负担评分：$score/100。$factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor => '检测到多个压力信号。';

  @override
  String get healthInsightSystemStrainStep1 => '今晚优先保证 8 小时以上睡眠';

  @override
  String get healthInsightSystemStrainStep2 => '考虑安排休息日或主动恢复日';

  @override
  String get healthInsightSystemStrainStep3 => '减少咖啡因和其他兴奋性物质的摄入';

  @override
  String get healthInsightAutonomicTitle => '交感神经活动升高';

  @override
  String get healthInsightAutonomicStep1 => '练习深呼吸或箱式呼吸（4-7-8 模式）';

  @override
  String get healthInsightAutonomicStep2 => '暂时限制高强度训练';

  @override
  String get healthInsightAutonomicStep3 => '关注副交感神经激活：自然中散步、冥想';

  @override
  String get healthInsightCardioRiskTitle => '心血管代谢风险升高';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return '风险评分：$score/100。$factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => '发现多个风险因素。';

  @override
  String get healthInsightCardioRiskStep1 => '与医疗服务提供者讨论风险情况';

  @override
  String get healthInsightCardioRiskStep2 => '关注可改变的因素：运动、饮食、压力管理';

  @override
  String get healthInsightCrpSpikeTitle => '检测到炎症指标骤升';

  @override
  String get healthInsightCrpSpikeStep1 => '监测症状，并记录任何疾病';

  @override
  String get healthInsightCrpSpikeStep2 => '确保充分休息与恢复';

  @override
  String get healthInsightCrpSpikeStep3 => '考虑在 2–4 周后复查 CRP';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项筛查到期',
      one: '1 项筛查到期',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你可能有 $count 项预防性筛查需要预约。',
      one: '你可能有 1 项预防性筛查需要预约。',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 => '在健康时间线中检查筛查安排';

  @override
  String get healthInsightScreeningOverdueStep2 => '与医疗服务提供者预约逾期检查';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      '一般健康提醒。实际筛查安排由医疗服务提供者确定。';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return '评分：$score/100。';
  }

  @override
  String get healthInsightFitnessLowTitle => '体能需要关注';

  @override
  String get healthInsightFitnessModerateTitle => '体能有待改善';

  @override
  String get healthInsightStrengthLowTitle => '力量需要关注';

  @override
  String get healthInsightStrengthModerateTitle => '力量有待改善';

  @override
  String get healthInsightSleepLowTitle => '睡眠需要关注';

  @override
  String get healthInsightSleepModerateTitle => '睡眠有待改善';

  @override
  String get healthInsightNutritionLowTitle => '营养需要关注';

  @override
  String get healthInsightNutritionModerateTitle => '营养有待改善';

  @override
  String get healthInsightStressLowTitle => '压力需要关注';

  @override
  String get healthInsightStressModerateTitle => '压力状况有待改善';

  @override
  String get healthInsightCardiometabolicLowTitle => '心血管代谢需要关注';

  @override
  String get healthInsightCardiometabolicModerateTitle => '心血管代谢有待改善';

  @override
  String get healthInsightFitnessActionStep1 => '争取每周进行 150 分钟以上中等强度活动（WHO）';

  @override
  String get healthInsightFitnessActionStep2 => '从每次散步 10 分钟开始，逐步增加';

  @override
  String get healthInsightStrengthActionStep1 => '目标为每周至少 2 天力量训练（WHO）';

  @override
  String get healthInsightStrengthActionStep2 => '关注主要肌群的复合动作';

  @override
  String get healthInsightSleepActionStep1 => '争取每晚睡眠 7 小时以上（AASM）';

  @override
  String get healthInsightSleepActionStep2 => '保持稳定的睡眠作息';

  @override
  String get healthInsightNutritionActionStep1 => '持续记录餐食，改善追踪效果';

  @override
  String get healthInsightNutritionActionStep2 => '先关注达到蛋白质目标';

  @override
  String get healthInsightStressActionStep1 => '查看最近的压力记录';

  @override
  String get healthInsightStressActionStep2 => '每天尝试 5 分钟呼吸练习或冥想';

  @override
  String get healthInsightCardiometabolicActionStep1 => '继续定期监测';

  @override
  String get healthInsightCardiometabolicActionStep2 => '咨询医疗服务提供者进行解读';

  @override
  String get screeningAnnualCheckupTitle => '年度健康体检';

  @override
  String get screeningAnnualCheckupRationale => '建议所有成年人每年进行一次。';

  @override
  String get screeningBloodPanelTitle => '年度血液检查组';

  @override
  String get screeningBloodPanelRationale => '每年进行全面血液检查，用于追踪基线。';

  @override
  String get screeningDentalTitle => '牙科检查';

  @override
  String get screeningDentalRationale => '为维护口腔健康，建议每 6 个月检查一次。';

  @override
  String get screeningEyeExamTitle => '眼科检查';

  @override
  String get screeningEyeExamRationale => '建议每 1–2 年进行眼科检查。';

  @override
  String get screeningEyeExamRationaleSenior => '建议 60 岁以上成年人每年进行眼科检查。';

  @override
  String get screeningBloodPressureTitle => '血压检查';

  @override
  String get screeningBloodPressureRationale => '建议所有成年人定期监测血压。';

  @override
  String get screeningLipidPanelTitle => '血脂检查组';

  @override
  String get screeningLipidPanelRationale => '未满 40 岁的成年人每 4–6 年进行血脂筛查。';

  @override
  String get screeningLipidPanelRationaleSenior => '建议 40 岁以上成年人每年进行血脂检测。';

  @override
  String get screeningDiabetesTitle => '糖尿病筛查（HbA1c / 空腹血糖）';

  @override
  String get screeningDiabetesRationale => '建议 35 岁以上成年人每 3 年进行糖尿病筛查。';

  @override
  String get screeningColonTitle => '结直肠癌筛查';

  @override
  String get screeningColonRationale => '建议从 45 岁开始进行结直肠筛查。';

  @override
  String get screeningSkinTitle => '皮肤癌筛查';

  @override
  String get screeningSkinRationale => '建议每年进行皮肤检查。';

  @override
  String get healthAnalyticsEmpty => '目前健康数据不足以分析。开始记录活动、睡眠和饮食后，这里会显示个人洞察。';

  @override
  String get genericError => '出现了问题，请重试。';

  @override
  String get paywallUpgradeCta => '升级';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => '月度摘要';

  @override
  String get paywallLabelHealthAnalytics => '健康分析';

  @override
  String get paywallLabelEducationAnalytics => '教育分析';

  @override
  String get appShellOfflineBanner => '离线——更改正在保存到本地';

  @override
  String get paywallLabelAiJournal => 'AI 日记';

  @override
  String get lifeJournalSaveFailed => '无法保存，文本仍在输入框中，请重试。';

  @override
  String get paywallLabelTrackers => '测量';

  @override
  String get paywallLabelCrossDomain => '跨领域洞察';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value 分钟';
  }

  @override
  String get unitHourShort => '小时';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target 分钟';
  }

  @override
  String unitDaysShort(String value) {
    return '$value 天';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get routineTypeAvoidLabel => '戒除';

  @override
  String get bloodCategoryHematology => '血液学';

  @override
  String get bloodCategoryMetabolic => '代谢';

  @override
  String get bloodCategoryLipid => '血脂';

  @override
  String get bloodCategoryLiver => '肝脏';

  @override
  String get bloodCategoryKidney => '肾脏';

  @override
  String get bloodCategoryThyroid => '甲状腺';

  @override
  String get bloodCategoryHormone => '激素';

  @override
  String get bloodCategoryVitamin => '维生素';

  @override
  String get bloodCategoryMineral => '矿物质';

  @override
  String get bloodCategoryInflammation => '炎症';

  @override
  String get bloodCategoryCardiac => '心脏';

  @override
  String get meditationLevelBeginner => '初级';

  @override
  String get meditationLevelIntermediate => '中级';

  @override
  String get meditationLevelAdvanced => '高级';

  @override
  String get meditationProg1Title => '7 天正念';

  @override
  String get meditationProg1Style => '正念';

  @override
  String get meditationProg1Duration => '7 天 × 10 分钟';

  @override
  String get meditationProg1Desc => '回归呼吸、身体扫描、觉察当下。';

  @override
  String get meditationProg1S1 => '第 1 天——只关注呼吸（10 分钟）';

  @override
  String get meditationProg1S2 => '第 2 天——身体扫描（10 分钟）';

  @override
  String get meditationProg1S3 => '第 3 天——观察想法（12 分钟）';

  @override
  String get meditationProg1S4 => '第 4 天——声音觉察（10 分钟）';

  @override
  String get meditationProg1S5 => '第 5 天——行走冥想（15 分钟）';

  @override
  String get meditationProg1S6 => '第 6 天——开放觉察（15 分钟）';

  @override
  String get meditationProg1S7 => '第 7 天——感恩与意图（12 分钟）';

  @override
  String get meditationProg2Title => 'Metta（慈心）';

  @override
  String get meditationProg2Style => '慈心';

  @override
  String get meditationProg2Duration => '14 天 × 12 分钟';

  @override
  String get meditationProg2Desc => '先向自己，再向亲近的人，最后向所有人传递慈悲。';

  @override
  String get meditationProg2S1 => '第 1 周——关爱自己';

  @override
  String get meditationProg2S2 => '第 2 周——面向亲人、陌生人及所有人';

  @override
  String get meditationProg3Title => '呼吸练习计划';

  @override
  String get meditationProg3Style => '调息法';

  @override
  String get meditationProg3Duration => '21 天 × 15 分钟';

  @override
  String get meditationProg3Desc => '4-7-8、箱式呼吸和交替鼻孔呼吸技巧。';

  @override
  String get meditationProg3S1 => '第 1 周——4-7-8 呼吸';

  @override
  String get meditationProg3S2 => '第 2 周——箱式呼吸（4-4-4-4）';

  @override
  String get meditationProg3S3 => '第 3 周——Nadi Shodhana（交替鼻孔呼吸）';

  @override
  String get meditationProg4Title => '睡眠冥想';

  @override
  String get meditationProg4Style => '瑜伽休息术';

  @override
  String get meditationProg4Duration => '灵活安排 × 20 分钟';

  @override
  String get meditationProg4Desc => '在床上放松全身，逐渐进入睡眠。';

  @override
  String get meditationProg4S1 => '身体扫描（20 分钟）';

  @override
  String get meditationProg4S2 => '瑜伽休息术轮换觉察（20 分钟）';

  @override
  String get meditationProg4S3 => '计数与呼吸（15 分钟）';

  @override
  String get meditationProg5Title => '专注力培养';

  @override
  String get meditationProg5Style => '集中注意力';

  @override
  String get meditationProg5Duration => '30 天 × 12 分钟';

  @override
  String get meditationProg5Desc => '单点专注与持续注意。';

  @override
  String get meditationProg5S1 => '第 1 周——凝视烛焰';

  @override
  String get meditationProg5S2 => '第 2 周——重复真言';

  @override
  String get meditationProg5S3 => '第 3 周——计数（1–10）';

  @override
  String get meditationProg5S4 => '第 4 周——开放注意';

  @override
  String get meditationProg6Title => 'Vipassana（内观）';

  @override
  String get meditationProg6Style => '内观';

  @override
  String get meditationProg6Duration => '60 天 × 30 分钟';

  @override
  String get meditationProg6Desc => '观察想法与感受的无常本质。';

  @override
  String get meditationProg6S1 => '第 1 个月——Anapana（呼吸觉察）';

  @override
  String get meditationProg6S2 => '第 2 个月——Vipassana（身体感受）';

  @override
  String legalLastUpdated(String date) {
    return '最后更新：$date';
  }

  @override
  String get legalPrivacyTitle => '隐私政策';

  @override
  String get legalPrivacyUpdatedDate => '2026年12月30日';

  @override
  String get legalPrivacyContact =>
      '数据删除、可携带或反对处理请求请联系：support@yulalab.com。依据 GDPR / KVKK，将在 30 天内答复。';

  @override
  String get legalPrivacyS1Heading => '1. 我们收集的数据';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS 主要在设备上处理健康、财务、教育和生活数据。如果创建账户，邮箱和身份验证记录会存储在 Supabase 中。应用使用随机生成的设备标识符，区分安装实例和同步冲突。';

  @override
  String get legalPrivacyS1P2 => '可能收集的数据：';

  @override
  String get legalPrivacyS1P3 => '• 账户：邮箱、经过哈希处理的密码';

  @override
  String get legalPrivacyS1P4 =>
      '• 健康：你自己记录的睡眠、训练、饮食、药物和生命体征数据。经你许可，LifeOS 只从 Apple Health / Health Connect 读取步数、睡眠和锻炼数据；只有在周期记录中另行允许时，才会读取经期日期。LifeOS 不会向这些应用写入任何内容。';

  @override
  String get legalPrivacyS1P5 => '• 财务：交易、预算、目标和订阅记录';

  @override
  String get legalPrivacyS1P6 => '• 生活：习惯、日记、感恩、愿景';

  @override
  String get legalPrivacyS1P7 =>
      '• 诊断：仅在你明确启用崩溃报告时发送 Sentry 错误报告。发送前会移除用户和邮箱字段，但可能保留设备、操作系统及错误的技术背景。';

  @override
  String get legalPrivacyS1P8 =>
      '• AI：在线文本处理需要每次请求单独批准。批准界面会显示所选文本、相关本地参考日期、提供方和模型。云同步同意并不授权 AI 数据共享。';

  @override
  String get legalPrivacyS1P9 => '• 技术标识：随机生成的设备标识符、应用版本和同步状态信息';

  @override
  String get legalPrivacyS2Heading => '2. 数据存储';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS 在应用本地存储中保存记录。保护措施取决于平台和存储类型；大脑设置会显示当前存储状态。可选云同步在你启用前保持关闭。';

  @override
  String get legalPrivacyS2P2 =>
      '如果你明确启用云同步，受支持的追踪器内容、设备标识符及时间戳将发送至 Supabase。访问受账户身份和行级安全性限制；对在线系统不作绝对访问或可用性保证。';

  @override
  String get legalPrivacyS3Heading => '3. 第三方服务';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase（账户及可选同步）：处理邮箱和身份验证记录；启用同步后，还会处理受支持的追踪器内容和同步技术字段。';

  @override
  String get legalPrivacyS3P2 => '• 在线 AI 为可选功能，每次请求均需单独批准确切文本。手动记录无需 AI。';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry（可选诊断）：仅在你明确启用崩溃报告时，才可能发送错误和性能事件。自动会话追踪已关闭；用户和邮箱字段会移除，但可能保留技术背景。';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing：订阅管理。';

  @override
  String get legalPrivacyS3P5 => '• Apple Health / Health Connect：仅经你许可后读取。';

  @override
  String get legalPrivacyS4Heading => '4. AI 数据使用';

  @override
  String get legalPrivacyS4P1 =>
      '在线 AI 可用时，已批准文本经身份验证的 LifeOS 网关传递给批准界面具名的提供方。仅发送所选文本及所需参考日期，不会自动附加已保存记录、音频或照片。网关会保留请求标识符、账户 / 会话标识符、配额时间戳及令牌 / 费用计数，用于访问和用量控制；配额账本不存储原始提示词或模型回复。提供方处理受其适用条款约束。本地手动记录不需要 AI 或云同步。';

  @override
  String get legalPrivacyS5Heading => '5. 你的 GDPR / KVKK 权利';

  @override
  String get legalPrivacyS5P1 => '依据 GDPR 和 KVKK，你享有以下权利：';

  @override
  String get legalPrivacyS5P2 => '• 访问数据并索取副本（我 → 导出）';

  @override
  String get legalPrivacyS5P3 => '• 更正数据';

  @override
  String get legalPrivacyS5P4 =>
      '• 请求删除账户和数据（设置 → 账号 → 永久删除我的账户，或使用网页删除步骤）。本地结果无法证明远程删除，请等待单独确认。出于运营或法律要求，删除回执、服务错误日志、安全或审计记录以及商店账单历史可能会被保留。';

  @override
  String get legalPrivacyS5P5 => '• 反对处理';

  @override
  String get legalPrivacyS5P6 => '• 将数据迁移至其他服务（JSON 导出）';

  @override
  String get legalPrivacyS6Heading => '6. 儿童隐私';

  @override
  String get legalPrivacyS6P1 => 'LifeOS 仅面向成年人。你必须年满 18 岁才能使用。';

  @override
  String get legalPrivacyS7Heading => '7. 变更';

  @override
  String get legalPrivacyS7P1 => '政策变更时，我们会发送应用内通知。对于重大变更，我们会再次征求你的同意。';

  @override
  String get legalTermsTitle => '服务条款';

  @override
  String get legalTermsUpdatedDate => '2026年10月20日';

  @override
  String get legalTermsContact => '法律问题与投诉请联系：support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. 服务说明';

  @override
  String get legalTermsS1P1 =>
      'LifeOS 是个人生活操作系统，帮助你在一个应用中追踪健康、财务、教育、生活和车辆数据。它仅供信息参考，不构成医疗、财务或法律建议。';

  @override
  String get legalTermsS2Heading => '2. 账户责任';

  @override
  String get legalTermsS2P1 => '你有责任维护账户安全并对密码保密。如发现账户被未经授权使用，请尽快通知我们。';

  @override
  String get legalTermsS3Heading => '3. 订阅与费用';

  @override
  String get legalTermsS3P1 =>
      'LifeOS 核心功能免费。可用方案名称、计费周期、价格和销售状态，以购买时 App Store 或 Google Play 的已签名购买界面所示内容为准。旧版购买也可能被识别，用于恢复或迁移；本文件不构成任何特定方案的要约。';

  @override
  String get legalTermsS3P2 =>
      '订阅将按照商店显示的价格、计费周期和续订条款自动续订。请根据该商店的条款，在下一计费日期前管理或取消续订。卸载 LifeOS 或删除 LifeOS 账户，并不会自动取消商店订阅。';

  @override
  String get legalTermsS3P3 =>
      '请通过购买订阅的商店管理订阅或申请退款。Apple：https://support.apple.com/118428 和 https://support.apple.com/118223。Google Play：https://support.google.com/googleplay/answer/7018481 和 https://support.google.com/googleplay/answer/2479637。退款资格和取消规则因国家或地区而异。你的强制性法定权利不受影响。';

  @override
  String get legalTermsS4Heading => '4. 禁止用途';

  @override
  String get legalTermsS4P1 => '禁止将 LifeOS 用于以下行为：';

  @override
  String get legalTermsS4P2 => '• 非法活动';

  @override
  String get legalTermsS4P3 => '• 未经授权访问其他用户的数据';

  @override
  String get legalTermsS4P4 => '• 对服务进行逆向工程';

  @override
  String get legalTermsS4P5 => '• 发送垃圾信息、创建虚假账户、自动抓取数据';

  @override
  String get legalTermsS5Heading => '5. 医疗 / 财务免责声明';

  @override
  String get legalTermsS5P1 =>
      'LifeOS 健康建议和 AI 洞察仅供信息参考。医疗问题请咨询医生，财务决策请咨询财务顾问。';

  @override
  String get legalTermsS6Heading => '6. 责任限制';

  @override
  String get legalTermsS6P1 =>
      'LifeOS 按“现状”提供，不保证不间断或无错误运行。我们不承担数据丢失或直接、间接损害责任，建议定期备份。';

  @override
  String get legalTermsS7Heading => '7. 终止';

  @override
  String get legalTermsS7P1 =>
      '如果违反本条款，我们保留暂停或关闭账户的权利。你也可随时删除账户（设置 → 账号 → 永久删除我的账户）。';

  @override
  String get legalTermsS8Heading => '8. 适用法律';

  @override
  String get legalTermsS8P1 => '本条款适用土耳其共和国法律。争议由伊斯坦布尔法院管辖。';

  @override
  String get routerMissingDateParam => '缺少日期参数';

  @override
  String get routerMissingTrackerId => '缺少测量 ID';

  @override
  String get routerMissingTaskId => '缺少任务 ID';

  @override
  String get routerNotFoundTitle => '未找到页面';

  @override
  String routerNotFoundMessage(String location) {
    return '找不到你要查找的内容。\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => '返回首页';

  @override
  String get homeDomainAssets => '资产';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
      one: '1 项资产',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项到期',
      one: '1 项到期',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => '资产';

  @override
  String get assetsEmpty => '暂无资产。添加第一项资产，例如车辆、家电或其他想追踪的物品。';

  @override
  String get assetsEmptyCta => '添加资产';

  @override
  String get assetsKindVehicle => '车辆';

  @override
  String get assetsKindAppliance => '家电';

  @override
  String get assetsKindElectronics => '电子产品';

  @override
  String get assetsKindOther => '其他';

  @override
  String get assetsFuelGasoline => '汽油';

  @override
  String get assetsFuelDiesel => '柴油';

  @override
  String get assetsFuelHybrid => '混合动力';

  @override
  String get assetsFuelEv => '纯电（EV）';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => '其他';

  @override
  String get assetsFieldName => '名称';

  @override
  String get assetsFieldPurchaseDate => '购买日期（可选）';

  @override
  String get assetsFieldPurchaseCost => '购买费用（可选）';

  @override
  String get assetsFieldWarrantyUntil => '保修截止日期（可选）';

  @override
  String get assetsFieldInsuranceRenewal => '保险续保日期（可选）';

  @override
  String get assetsFieldSerialNo => '序列号（可选）';

  @override
  String get assetsFieldMake => '品牌';

  @override
  String get assetsFieldModel => '车型';

  @override
  String get assetsFieldModelYear => '车型年份';

  @override
  String get assetsFieldMileage => '里程（km）';

  @override
  String get assetsSectionVehicleDetails => '车辆详情';

  @override
  String get assetsSave => '保存';

  @override
  String get assetsFormAddTitle => '添加资产';

  @override
  String get assetsFormEditTitle => '编辑资产';

  @override
  String get assetsValidationNameRequired => '请填写名称';

  @override
  String get assetsEditButton => '编辑';

  @override
  String get assetsSectionReminders => '提醒';

  @override
  String get assetsSectionRecords => '记录';

  @override
  String get assetsReminderKindOilChange => '更换机油';

  @override
  String get assetsReminderKindInspection => '检查';

  @override
  String get assetsReminderKindTireSeasonal => '季节性轮胎';

  @override
  String get assetsReminderKindBattery12v => '12V 电池';

  @override
  String get assetsReminderKindBrakeFluid => '制动液';

  @override
  String get assetsReminderKindService => '保养';

  @override
  String get assetsReminderKindCustom => '提醒';

  @override
  String get assetsReminderWarranty => '保修即将到期';

  @override
  String get assetsReminderInsurance => '保险续保';

  @override
  String get assetsDueBadge => '当前到期';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后',
      one: '1 天后',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '还剩 $km km',
      one: '还剩 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => '设置保养日程';

  @override
  String get assetsApplyTemplatesSub => '根据车辆燃料类型，添加标准提醒（更换机油、轮胎、检查等）。';

  @override
  String get assetsApplyTemplatesDone => '保养提醒已安排，日期临近时会显示在这里。';

  @override
  String get assetsRemindersEmpty => '暂无提醒。';

  @override
  String get assetsRecordsEmpty => '暂无记录。';

  @override
  String get assetsRecordAdd => '添加记录';

  @override
  String get assetsRecordTypeService => '保养';

  @override
  String get assetsRecordTypeFuel => '燃油';

  @override
  String get assetsRecordTypeCharge => '充电';

  @override
  String get assetsRecordTypeInsurance => '保险';

  @override
  String get assetsRecordTypeTax => '税费';

  @override
  String get assetsRecordTypeRepair => '维修';

  @override
  String get assetsRecordTypeInspection => '检查';

  @override
  String get assetsRecordTypeOther => '其他';

  @override
  String get assetsRecordFieldAmount => '金额（可选）';

  @override
  String get assetsRecordFieldDate => '日期';

  @override
  String get assetsRecordFieldOdometer => '里程表读数（km，可选）';

  @override
  String get assetsRecordFieldEnergy => '能量（kWh，可选）';

  @override
  String get assetsRecordFieldNote => '备注（可选）';

  @override
  String get assetsDeleteConfirmTitle => '删除资产？';

  @override
  String get assetsDeleteConfirmBody => '其记录和提醒也将一并删除。此操作无法撤销。';

  @override
  String get assetsDeleteConfirmConfirm => '删除';

  @override
  String get assetsDeleteConfirmCancel => '取消';

  @override
  String get assetsRecordDeleteConfirmTitle => '删除记录？';

  @override
  String get assetsRecordDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get assetsMileageUpdate => '更新里程';

  @override
  String get assetsMileageUpdateField => '当前里程（km）';

  @override
  String get assetsRecordFinanceToggle => '同时在财务中记录为支出';

  @override
  String get assetsRecordFinanceSnack => '记录已添加 · 已记入财务';

  @override
  String get assetsRecordBridgedTag => '已记入财务';

  @override
  String get assetsDueNotifTitle => '你的一项资产有日期即将到来';

  @override
  String get assetsDueNotifBody => '检查相关提醒，未经你操作不会记录任何内容。';

  @override
  String get importTitle => '导入数据';

  @override
  String get importIntro =>
      '你的数据属于你。导入从其他应用导出的文件，在任何数据进入 LifeOS 前，你都可以查看并批准每一行。';

  @override
  String get importSupportedFormats =>
      '支持格式：Fuelio · Drivvo · Daylio · Loop Habit Tracker · 通用 CSV';

  @override
  String get importPickFile => '选择文件';

  @override
  String get importDrivvoUnsupported => '无法验证此 Drivvo 文件的具体格式。请与我们分享，我们将添加支持。';

  @override
  String get importGenericPreviewTitle => '前 5 行';

  @override
  String get importHasHeader => '首行为表头';

  @override
  String get importColumnDate => '日期 *';

  @override
  String get importColumnAmount => '金额 *';

  @override
  String get importColumnType => '类型';

  @override
  String get importColumnCategory => '分类';

  @override
  String get importColumnNote => '备注';

  @override
  String get importColumnNone => '无';

  @override
  String importColumnGeneric(int index) {
    return '第 $index 列';
  }

  @override
  String get importPreviewButton => '预览';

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
    return '已读取 $_temp0 行 · $_temp1 个错误';
  }

  @override
  String importErrorLine(int line, String reason) {
    return '第 $line 行：$reason';
  }

  @override
  String get importReasonBadDate => '无法读取日期';

  @override
  String get importReasonBadNumber => '无法读取数字';

  @override
  String get importReasonMissingField => '缺少必填字段';

  @override
  String get importReasonUnknownMood => '无法识别心情标签';

  @override
  String get importReasonEmptyRow => '空行';

  @override
  String get importReasonTooFewColumns => '列数不足';

  @override
  String get importWarnMultiVehicle => '此文件包含多辆车，仅读取了第一辆车的记录。';

  @override
  String importFormatDetected(String format) {
    return '格式：$format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => '通用 CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => '目标车辆';

  @override
  String get importTargetVehicleMissing => '请先在资产中添加车辆，燃油和费用行需要目标车辆。';

  @override
  String get importTargetVehicleMissingCta => '前往资产';

  @override
  String get importTargetHabitsTitle => '习惯映射';

  @override
  String get importSkipHabit => '跳过';

  @override
  String get importIncludeDuplicates => '同时添加重复项';

  @override
  String get importIncludeDuplicatesWarn => '重复行也会写入，每日总计可能因此偏高。';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '待写入 $apply 行 · 重复 $duplicate 行 · 无目标 $noTarget 行';
  }

  @override
  String get importDecisionApply => '应用';

  @override
  String get importDecisionDuplicate => '重复';

  @override
  String get importDecisionNoTarget => '无目标';

  @override
  String get importApplyCta => '导入';

  @override
  String get importResultTitle => '导入完成';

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
    return '已写入 $_temp0 行 · 跳过 $_temp1 行重复项 · 跳过 $_temp2 行无目标项';
  }

  @override
  String importResultByKind(String parts) {
    return '已写入 $parts';
  }

  @override
  String get importKindFinanceExpense => '支出';

  @override
  String get importKindFinanceIncome => '收入条目';

  @override
  String get importKindMood => '心情条目';

  @override
  String get importKindFuelRecord => '燃油记录';

  @override
  String get importKindCostRecord => '费用记录';

  @override
  String get importKindHabitCheck => '习惯勾选';

  @override
  String get importDoneCta => '完成';

  @override
  String get importRestartCta => '导入另一个文件';

  @override
  String get settingsRowImportTitle => '导入数据';

  @override
  String get settingsRowImportSub => '从 Fuelio、Daylio、Loop 或 CSV 文件导入数据';

  @override
  String get yourDataNoLockIn => '你的数据属于你：随时导出，或从其他应用导入。';

  @override
  String get exportNoLockInIntro => '不被锁定：这里导出的所有内容都归你保留。';

  @override
  String get importMoodMapTitle => '匹配心情标签';

  @override
  String get importMoodMapSub => '此文件使用了默认无法识别的自定义心情标签。请将各标签匹配到相应级别，或跳过。';

  @override
  String get importMoodMapSkip => '跳过';

  @override
  String get importMoodLevel1 => '1 糟糕';

  @override
  String get importMoodLevel2 => '2 差';

  @override
  String get importMoodLevel3 => '3 一般';

  @override
  String get importMoodLevel4 => '4 好';

  @override
  String get importMoodLevel5 => '5 很棒';

  @override
  String get importMoodMapContinue => '继续';

  @override
  String get importDecimalSep => '小数分隔符';

  @override
  String get importDecimalSepAuto => '自动';

  @override
  String get importDecimalSepDot => '点号（1234.56）';

  @override
  String get importDecimalSepComma => '逗号（1234,56）';

  @override
  String get importReasonAmbiguousNumber => '数字含义不明确，请选择小数分隔符';

  @override
  String get importWarnMultiMood => '部分日期有多条心情记录，仅保留了文件中最后一条。';

  @override
  String get coursesTitle => '课程';

  @override
  String get coursesEmpty => '暂无课程。添加第一项，可以是学校课程、在线课程或正在研读的书籍。';

  @override
  String get coursesEmptyCta => '添加课程';

  @override
  String get booksAddCta => '添加书籍';

  @override
  String get booksEditTitle => '编辑书籍';

  @override
  String get courseFormAddTitle => '添加课程';

  @override
  String get courseFormEditTitle => '编辑课程';

  @override
  String get courseFormFieldName => '名称';

  @override
  String get courseFormFieldPlatform => '平台（可选）';

  @override
  String get courseFormFieldStartDate => '开始日期';

  @override
  String get courseFormFieldEndDate => '结束日期（可选）';

  @override
  String get courseFormFieldProgress => '进度（%）';

  @override
  String get courseFormFieldCertificateUrl => '证书 URL（可选）';

  @override
  String get courseFormSave => '保存';

  @override
  String get courseFormValidationNameRequired => '请填写名称';

  @override
  String get courseFormValidationCertificateUrl =>
      '请输入有效链接（以 http:// 或 https:// 开头）';

  @override
  String get courseFormValidationEndDate => '结束日期不能早于开始日期';

  @override
  String get courseTypeSchool => '学校';

  @override
  String get courseTypeOnline => '在线';

  @override
  String get courseTypeSelfStudy => '自学';

  @override
  String get courseTypeBook => '书籍';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => '打开证书';

  @override
  String get coursesDeleteConfirmTitle => '删除课程？';

  @override
  String get coursesDeleteAlso => '学习记录和每周目标也将一并删除。';

  @override
  String get coursesDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get coursesDeleteConfirmConfirm => '删除';

  @override
  String get coursesDeleteConfirmCancel => '取消';

  @override
  String get daySummaryPrefix => '今天：';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 节课',
      one: '1 节课',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项例行事项',
      one: '1 项例行事项',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
      one: '1 次训练',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => '无法确认你的订阅';

  @override
  String get entitlementRepairBody =>
      '无法为你的账户验证此订阅。请登录购买时使用的 LifeOS 账户后重试。如果问题持续，请联系支持。';

  @override
  String get entitlementRepairAction => '重新验证';

  @override
  String get entitlementRepairBusy => '正在验证…';

  @override
  String get providerKeysTitle => '提供方密钥';

  @override
  String get providerKeysSubtitle => '管理设备安全存储中的提供方访问权限';

  @override
  String get providerStateNotConfigured => '未配置';

  @override
  String get providerStateStoredUnverified => '已存储，未验证';

  @override
  String get providerStateActiveVerified => '已启用，已验证';

  @override
  String get providerStateAccessDisabled => '访问已禁用';

  @override
  String get providerStateStorageUnavailable => '存储不可用';

  @override
  String get providerKeyFieldLabel => '提供方密钥';

  @override
  String get providerSaveUnverified => '保存，暂不验证';

  @override
  String get providerVerify => '验证';

  @override
  String get providerRemoveKey => '移除密钥';

  @override
  String get providerKeyRemoved => '密钥已移除';

  @override
  String get providerKeyRemovalIncomplete => '提供方访问已禁用，但安全移除尚未完成';

  @override
  String get v6AppearanceTitle => '外观';

  @override
  String get v6ReduceGlass => '减少透明玻璃效果';

  @override
  String get v6ReduceGlassHelp => '使用不透明表面，方便阅读。';

  @override
  String get v6ReduceMotion => '减少动态效果';

  @override
  String get v6AppearanceSaveFailed => '无法保存偏好设置，请重试。';

  @override
  String get v6DailyFlow => '每日流程';

  @override
  String get v6Mood => '心情';

  @override
  String v6OpenArea(String area) {
    return '$area工具';
  }

  @override
  String v6AddRecord(String area) {
    return '在$area中添加记录';
  }

  @override
  String get v6RecordsUnavailable => '无法加载记录';

  @override
  String get v6TodayRecords => '今日记录';

  @override
  String get v6Pending => '到期提醒';

  @override
  String get v6JournalFocus => '添加笔记';

  @override
  String get v6Tasks => '任务';

  @override
  String get v6Inventory => '物品清单';

  @override
  String get v6Study => '学习';

  @override
  String get v6NoRecords => '暂无记录';

  @override
  String get nightBootPreparing => '正在准备工作区…';

  @override
  String get nightBootMigrating => '正在更新本地数据…';

  @override
  String get nightBootMigrationHint => '这可能需要几秒钟。';

  @override
  String get nightBootSecurity => '正在准备安全存储…';

  @override
  String get nightBootKeepOpen => '请保持 LifeOS 开启。';

  @override
  String get todayCaptureUncertain => '部分条目可能已保存。提交修正内容前，请先检查记录。此草稿不会再次提交。';

  @override
  String get todayCaptureBeforeWriteError => '无法打开确认界面。未保存任何内容，草稿可以重试。';

  @override
  String get brainZReportPreviewTitle => '保存前检查';

  @override
  String get brainZReportPreviewBody =>
      '尚未保存任何内容。请检查数值，并选择要保存的新测量数据。现有测量及“今天”条目保持不变。';

  @override
  String get brainZReportAlreadyRecorded => '当天已记录一项测量。该记录会保留，不会重复添加。';

  @override
  String get brainZReportRejected => '部分测量使用不受支持的单位或数据存在冲突，已被排除。请在原始条目中检查。';

  @override
  String get brainZReportConfirmSelected => '保存所选测量';

  @override
  String get brainZReportDiscardPreview => '放弃预览';

  @override
  String get brainZReportUndoSaved => '撤销此次保存';

  @override
  String get brainZReportUndoScope => '只要此屏幕仍然打开且记录未更改，你就可以撤销此次保存。';

  @override
  String get brainZReportReviewFailed =>
      '保存或撤销未能完成。现有数据已保留。请重新检查；如果记录已更改，请在原始条目中查看。';

  @override
  String get brainZReportSaveUndone => '此次保存已撤销，以前的记录保持不变。';

  @override
  String get aiGatewayTitle => '在线 AI';

  @override
  String get aiGatewayDescription =>
      '在线 AI 对每段文本单独征求批准。只有你批准的文本才会发送给 AI 提供方；不使用 AI 时不会共享任何内容。服务器控制每日限额和可用性。手动记录无需 AI。';

  @override
  String get aiGatewayStatusAvailable => '在线 AI 可用。';

  @override
  String get aiGatewayStatusUnavailable => '在线 AI 目前不可用。';

  @override
  String get aiGatewayUnavailable => 'AI 不可用，或会话需要处理。文本已保留，你可以使用手动输入。';

  @override
  String get aiGatewayPaused => 'AI 已在我们这边暂停一段时间。你的文本已保留，没有计入任何次数。你可以使用手动输入。';

  @override
  String get aiGatewayLimit => '已达到 AI 使用限额。文本已保留，仍可手动输入。';

  @override
  String get aiShareTitle => '将此文本分享给 AI？';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return '此文本将经由 LifeOS 服务器发送至 $provider（模型：$model），用于将其转换为可供你核对的记录或回答你的问题。文本可能包含你写下的健康信息或其他敏感个人信息，并将被传输至美国并在当地处理。不会添加其他记录、音频或照片。LifeOS 不会在其服务器上存储该文本或 AI 回复；Anthropic 依据其商业条款保留这些内容。根据 Anthropic 的商业条款，这些内容不会用于训练模型。文本一经发送便无法撤回。每日限额：$limit 次 AI 请求。请检查下方文本。';
  }

  @override
  String get aiShareSend => '我同意，发送';

  @override
  String get aiShareConsentLabel =>
      '我明确同意 Anthropic 为本次请求在美国处理此文本，包括其中可能含有的健康信息。';

  @override
  String get aiSharePrivacyLink => '隐私政策';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC（美国）';

  @override
  String get aiAnswerQuestionOnly => '仅根据你的问题回答，未分享已保存的历史记录。';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      '此回答中的金额并非来自你的记录，可能不准确。要查询你自己的数据，请使用“向我的记录提问”。';

  @override
  String get aiGatewayReviewRequired =>
      '上一次 AI 结果未知。文本已保留。约十分钟后可以发送新的 AI 请求。仍可手动添加记录。';

  @override
  String get aiGatewayNotRetryable =>
      '此文本的上一次结果未知，因此暂时无法再次发送。文本已保留。请约十分钟后重试，或手动添加记录。';

  @override
  String get aiGatewayModelRefused => 'AI 未回应此请求。文本已保留。';

  @override
  String get aiGatewayModelOutputInvalid => 'AI 的回复无法使用。文本已保留，你可以稍后重试。';

  @override
  String get supportSummaryTitle => '支持摘要';

  @override
  String get supportSummaryDescription =>
      '复制前请检查摘要。内容包括应用及构建版本、操作系统、UTC 生成时间、数据结构版本和已保存的同步状态代码。缺失值保持未知。不包含日志和个人内容，不会自动发送任何信息。';

  @override
  String get supportSummaryGenerate => '创建摘要';

  @override
  String get supportSummaryRefresh => '刷新摘要';

  @override
  String get supportSummaryCopy => '复制摘要';

  @override
  String get supportSummaryCopied => '摘要已复制';

  @override
  String get supportSummaryCopyFailed => '无法复制摘要，请重试。';

  @override
  String get supportSummaryGenerateFailed => '无法创建摘要，请重试。';

  @override
  String get legalPrivacyS4P2 =>
      '语音日记和 Z-Report 可能使用系统语音识别。根据设备、操作系统和设置，语音服务提供方可能通过网络处理音频。不保证服务始终可用，也不保证全部处理均在设备上完成。你可以选择键入文本。';

  @override
  String get healthPss10CollectionPaused =>
      '在审核量表使用许可和语言版本期间，暂不提供新的 PSS-10 问卷。现有记录保持不变。其他压力跟踪功能仍可使用。';

  @override
  String get financeManualPendingNotice =>
      '之前的一条记录可能尚未完成。请继续处理该记录，或选择“财务 · 新交易”开始另一条独立记录。';

  @override
  String get financeManualResumeButton => '继续处理记录';

  @override
  String get settingsReauthTitle => '为了你的安全，请重新登录';

  @override
  String get settingsReauthBody =>
      '要删除账户，你最近一次登录必须在过去 10 分钟内。请使用此账户重新登录。你的账户尚未删除。';

  @override
  String get settingsReauthButton => '重新登录';

  @override
  String get settingsReauthButtonSemantics => '重新登录以继续删除你的账户';

  @override
  String get settingsReauthCancelled => '登录未完成。你的账户尚未删除。';

  @override
  String get settingsReauthOtherAccount => '你使用了其他账户登录，因此删除未继续。没有删除任何账户。';

  @override
  String get settingsReauthStillRequired => '无法确认你的登录是最近进行的。你的账户尚未删除。请重试。';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      '目前无法确认能否安全地仅删除此账户。账户和本地记录均未删除。';

  @override
  String get todayStressComputationHeader =>
      '压力指数 — 计算方式\n\n得分 = Σ（权重 × 归一化值）× 100';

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
    return '▸ $name$suffix\n   原始值：$raw\n   $formula\n   归一化值：$normalized\n   权重：$weight\n   贡献：$contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return '合计 = $total\n得分 = $score/100（$level）\n\n参考文献\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 健康：$details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value 千卡';
  }

  @override
  String aiSummaryProtein(String value) {
    return '蛋白质 $value 克';
  }

  @override
  String aiSummaryWater(String value) {
    return '饮水 $value 毫升';
  }

  @override
  String aiSummarySleep(String value) {
    return '睡眠 $value 小时';
  }

  @override
  String aiSummaryCardio(String value) {
    return '有氧 $value 分钟';
  }

  @override
  String get aiSummaryWorkoutDone => '训练 ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type：$amount';
  }

  @override
  String get aiSummaryTxInvest => '投资';

  @override
  String get aiSummaryTxWithdraw => '取款';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 学习：$minutes 分钟';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 一致度：$score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ 无法理解：$reason';
  }

  @override
  String healthStressAverage(String value) {
    return '平均：$value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label：$value';
  }

  @override
  String get healthCardioFactorAge => '年龄';

  @override
  String get healthCardioFactorSystolic => '收缩压';

  @override
  String get healthCardioFactorTotalCholesterol => '总胆固醇';

  @override
  String get healthCardioFactorMaleSex => '男性';

  @override
  String get healthCardioFactorSmoking => '目前吸烟';

  @override
  String get receiptScanAction => '扫描小票';

  @override
  String get receiptScanRationaleTitle => '扫描小票';

  @override
  String get receiptScanRationaleBody =>
      '相机只为这次扫描打开。小票在你的设备上读取；图片不会保存，也不会发送到任何地方。识别出的金额、日期和商家会先给你确认。';

  @override
  String get receiptScanContinue => '继续';

  @override
  String get receiptScanCancel => '取消';

  @override
  String get receiptScanUnavailable => '小票扫描暂时不可用。你可以直接输入金额。';

  @override
  String get receiptScanNoTotal => '这张小票上没有找到合计金额。请让整张小票入镜后重试，或直接输入金额。';

  @override
  String get receiptScanFallbackLabel => '小票';

  @override
  String receiptScanSheetDated(String date) {
    return '小票日期：$date。图片已在你的设备上读取，未被保留。';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return '小票上没有清晰的日期，因此将记录在 $date。图片已在你的设备上读取，未被保留。';
  }

  @override
  String get mcpSettingsTitle => '连接你的 AI 客户端';

  @override
  String get mcpSettingsSub => '为你自己的 AI 应用提供只读访问';

  @override
  String get mcpIntro => '让你自己的 AI 应用（Claude、ChatGPT 等）以只读方式访问你所选类别的摘要。';

  @override
  String get mcpConsent =>
      '通过此连接，所选类别的摘要会加密存储在服务器上。当你的 AI 客户端请求时，服务器只在那一刻打开它，且不保存。任何持有令牌的人都能读取此摘要；请勿分享。';

  @override
  String get mcpLabelField => '连接名称';

  @override
  String get mcpCategoriesLabel => '类别';

  @override
  String get mcpCategoryOffHint => '已在导师记忆中关闭';

  @override
  String get mcpDurationLabel => '时长';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get mcpCreate => '创建连接';

  @override
  String get mcpNoCategory => '请至少选择一个类别。';

  @override
  String get mcpTokenOnceTitle => '现在复制你的令牌';

  @override
  String get mcpTokenOnceBody => '此令牌不会再次显示。持有者都能读取摘要；请勿分享。';

  @override
  String get mcpCopy => '复制';

  @override
  String get mcpCopied => '已复制';

  @override
  String get mcpDone => '完成';

  @override
  String get mcpConnections => '你的连接';

  @override
  String mcpExpires(String date) {
    return '$date 到期';
  }

  @override
  String get mcpRevoked => '已撤销';

  @override
  String get mcpRevokeWaiting => '已在此手机上结束。一旦能连接到服务器，就会通知服务器。';

  @override
  String get mcpRevoke => '撤销';

  @override
  String get mcpAccessLog => '访问日志';

  @override
  String get mcpAccessLogEmpty => '暂无访问。';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 项';
  }

  @override
  String get mcpUnavailable => '连接服务器尚未就绪。';

  @override
  String get mcpApproveTitle => '访问请求';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client 请求读取你的记录摘要。回复将发送到 $host。';
  }

  @override
  String get mcpPeriodLabel => '数据范围：最近';

  @override
  String get mcpApproveSample => '它将收到的内容示例';

  @override
  String get mcpApproveSampleEmpty => '这段时间内这些领域没有内容。';

  @override
  String mcpApproveKinds(String kinds) {
    return '按天分享的内容：$kinds。';
  }

  @override
  String get mcpApprovePatterns => '以及这段时间内它们之间发现的规律。';

  @override
  String get mcpApproveSampleFailed => '无法生成摘要，因此现在无法分享任何内容。';

  @override
  String mcpApproveEnds(String client) {
    return '$client 取走访问权 15 分钟后访问结束；你撤销时立即结束。';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client 请求了健康领域。健康记录不会与外部应用共享。';
  }

  @override
  String get mcpApproveHealthNote =>
      '来自 Apple Health 或 Health Connect 的数据绝不会被共享。';

  @override
  String get mcpApproveIrreversible => '应用已经读取的内容无法收回。';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client 所在国家：$country。你允许共享的内容会离开本应用并发送到那里。';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client 收到的内容适用它自己的条款，而不是 LifeOS 的条款。';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return '根据其条款，$client 不会用这些数据训练 AI 模型。';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return '根据其条款，$client 可能会用这些数据训练 AI 模型。';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return '根据其条款，你可以在 $client 的设置中决定是否允许用这些数据训练 AI 模型。';
  }

  @override
  String get mcpApproveTermsLink => '阅读其条款';

  @override
  String get mcpApproveAllow => '允许';

  @override
  String get mcpApproveDeny => '拒绝';

  @override
  String mcpApproveDone(String client) {
    return '已授予访问。你可以返回 $client。';
  }

  @override
  String get mcpApproveRefused => '无法回应此请求：发送请求的应用未知，或链接不完整。';

  @override
  String get mcpApproveConsent => '请先在隐私设置中允许外部应用访问。';

  @override
  String get mcpServerAddress => 'AI 应用的地址';

  @override
  String get mcpServerAddressHint => '在你的 AI 应用中添加此地址。之后它每次都会在这里请求你的批准。';

  @override
  String get aiReportEmailAction => '通过邮件发送给支持团队';

  @override
  String get aiReportIncludeAnswer => '附上回答内容';

  @override
  String get aiReportEmailSubject => 'LifeOS AI 回答报告';

  @override
  String aiReportNoMail(String email) {
    return '未找到邮件应用。请写信至 $email。';
  }

  @override
  String get crisisTitle => '你并不孤单';

  @override
  String get crisisBody =>
      '谢谢你写下这些。LifeOS 无法在紧急情况下提供帮助，这段文字也没有发送给 AI。如果你正处于紧急危险中，请拨打当地的紧急电话。你可以在下方找到你所在国家免费且保密的求助热线。';

  @override
  String get crisisFindHelpline => '查找求助热线';

  @override
  String get crisisClose => '关闭';

  @override
  String get settingsRowCoachingTitle => '辅导';

  @override
  String get settingsRowCoachingSub => '选择辅导语气';

  @override
  String get settingsRowMemoryTitle => '记忆';

  @override
  String get settingsRowMemorySub => 'LifeOS 从你确认的记录中记住的内容';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOS 记住的内容。';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return '你的记录中，$a和$b之间还没有稳定的关联。';
  }

  @override
  String get aiShareTemporaryNote =>
      '临时聊天：LifeOS 服务器既不保存这段文字，也不保存用于识别它的校验值。（其余不变）';

  @override
  String dataGoesTo(String places) {
    return '去向：$places。';
  }

  @override
  String get dataPlaceThisPhone => '这部手机';

  @override
  String get dataPlaceLifeosServer => 'LifeOS 服务器（Supabase）';

  @override
  String dataPlaceAiProvider(String provider) {
    return '在线 AI 提供方 $provider';
  }

  @override
  String get dataPlaceApprovedAiText => '经 LifeOS 服务器发往在线 AI，仅限你每次批准的文字';

  @override
  String get dataPlaceCrashService => '崩溃报告服务 Sentry';

  @override
  String get dataPlaceExternalTool => '你连接的外部 AI 工具';

  @override
  String get aiMadeTag => '由 AI 生成';

  @override
  String get dataPlaceSpeechService => '手机的语音识别服务（可能在线处理你的语音）';

  @override
  String get dataPlaceAiProviderUnnamed => '在线 AI 提供方，每次发送前会告知名称';

  @override
  String get mcpConsentNeeded => '外部 AI 访问已关闭，因此没有发送任何内容。请先在“权限”中开启。';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本次对话最近的 $_temp0 条消息（你的问题和 AI 回复）也会作为上下文一并发送。LifeOS 不会在服务器上保存这些内容。';
  }

  @override
  String get aiAnswerConversationOnly => '仅根据本次对话回答，未分享已保存的记录。';

  @override
  String get brainChatNew => '新对话';

  @override
  String get brainChatDeviceOnly => '本次对话仅保存在此设备的内存中，不会被存储或同步。';

  @override
  String get xferFeatureName => '我要换手机';

  @override
  String get xferNewPhoneEntry => '我有旧手机的备份';

  @override
  String get xferSettingsSub => '通过加密文件，将你的数据迁移到新手机';

  @override
  String get xferExportIntro =>
      '这会生成一个包含你数据的加密文件和一个代码。请将文件放到新手机上，并在新手机上输入该代码。除非你分享该文件，否则任何内容都不会离开这部手机。';

  @override
  String get xferExportCreate => '创建迁移文件';

  @override
  String get xferExportWorking => '正在准备你的文件…';

  @override
  String get xferExportCodeTitle => '你的迁移代码';

  @override
  String get xferExportCodeNote =>
      '请记下此代码，或将其保存在安全的地方。没有它就无法打开文件，且应用不会保存该代码。请不要将代码与文件一起发送。';

  @override
  String get xferExportShare => '分享文件';

  @override
  String xferExportErrKeys(String contact) {
    return '无法读取这部手机上的安全密钥，因此没有打包任何内容。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return '无法打开你的数据进行打包。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferExportErrConsistency => '目前无法生成你数据的一致副本。未做任何更改。请关闭其他应用后重试。';

  @override
  String get xferExportErrVerify => '无法验证副本，因此未生成文件。未做任何更改。请重试。';

  @override
  String xferExportErrUnsupported(String contact) {
    return '这部手机上有一个此版本无法安全打包的数据文件，因此未创建迁移文件：数据不全的文件比没有文件更糟。这部手机上的数据完好无损。请联系 $contact，我们会帮助你迁移。';
  }

  @override
  String xferExportErrOther(String contact) {
    return '无法创建迁移文件。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferContactSupport => '联系支持';

  @override
  String get xferRestoreIntro =>
      '请选择你在旧手机上创建的迁移文件，并输入其代码。此操作仅适用于尚无 LifeOS 数据的手机。';

  @override
  String get xferRestorePickFile => '选择迁移文件';

  @override
  String xferRestoreFileChosen(String name) {
    return '文件：$name';
  }

  @override
  String get xferRestoreCodeLabel => '迁移代码';

  @override
  String get xferRestoreStart => '将我的数据迁移到这部手机';

  @override
  String get xferRestoreWorking => '正在检查文件并迁移你的数据…';

  @override
  String get xferRestoreErrCodeFormat => '这看起来不是迁移代码。请检查后重试。';

  @override
  String get xferRestoreErrWrong => '代码错误或文件已损坏。这部手机上未做任何更改。请检查代码和文件。';

  @override
  String get xferRestoreErrNotPackage => '这不是 LifeOS 迁移文件。未做任何更改。';

  @override
  String get xferRestoreErrNewer =>
      '此文件由更新版本的 LifeOS 创建。请更新这部手机上的应用后重试。未做任何更改。';

  @override
  String get xferRestoreErrDamaged => '文件不完整或已损坏。请从旧手机重新复制。未做任何更改。';

  @override
  String get xferRestoreErrHasData =>
      '这部手机上已有 LifeOS 数据，因此未替换任何内容。迁移数据仅适用于没有数据的手机。';

  @override
  String get xferRestoreErrStorage => '目前无法读取手机的安全存储。未做任何更改。请稍后重试。';

  @override
  String get xferRestoreErrPlacement =>
      '数据迁移被中断。你的文件是安全的。请完全关闭 LifeOS 后重新打开，迁移将继续。';

  @override
  String get xferRestoreErrPending => '已有一项迁移正在进行。请完全关闭 LifeOS 后重新打开以继续。';

  @override
  String xferRestoreErrOther(String contact) {
    return '无法迁移你的数据。未删除任何内容。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferRestoreDoneTitle => '你的数据已在这部手机上';

  @override
  String get xferRestoreDoneBody => '请完全关闭 LifeOS 后重新打开，以继续。';

  @override
  String get xferRestoreAsideNote => '这部手机上无法读取的文件已被单独存放，并未删除。';

  @override
  String get xferResumeFailedTitle => '迁移已中断';

  @override
  String get xferResumeFailedBody =>
      'LifeOS 未能完成数据迁移。未删除任何内容。你可以重试，也可以放弃本次迁移并正常打开应用。';

  @override
  String get xferResumeAbandon => '放弃本次迁移';

  @override
  String get xferLegacyTitle => '旧的未加密备份';

  @override
  String xferLegacyBody(int count) {
    return '早期版本留下的旧备份文件：$count 个。它们未经加密存放在这部手机上，并以纯文本形式包含记录。';
  }

  @override
  String get todayPriorityTitle => '需要优先处理';

  @override
  String get todayPriorityWhyNow => '为什么是现在';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$kind：已逾期 $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind：今天';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind：明天';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$kind：$_temp0后';
  }

  @override
  String get todayPriorityWarrantyToday => '保修今天到期';

  @override
  String get todayPriorityWarrantyTomorrow => '保修明天到期';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '保修将在 $_temp0后到期';
  }

  @override
  String get todayPrioritySheetRaw => '你输入的内容';

  @override
  String get todayPrioritySheetType => '类型';

  @override
  String get todayPrioritySheetDate => '日期';

  @override
  String get todayPrioritySheetSource => '来源';

  @override
  String get todayPrioritySheetConfirmed => '确认时间';

  @override
  String get todayPrioritySourceUserManual => '手动输入';

  @override
  String get todayPrioritySourceImportCsv => 'CSV 导入';

  @override
  String get todayPrioritySourceHealthkit => '健康数据';

  @override
  String get todayPrioritySourceCalendar => '日历';

  @override
  String get todayPrioritySourcePhotoOcr => '照片扫描';

  @override
  String get todayPrioritySourceParsedAi => '从你的文字中识别';

  @override
  String xferLegacyHint(String feature) {
    return '想保留一份副本吗？请先用“$feature”创建一个加密文件。';
  }

  @override
  String get xferLegacyDelete => '删除';

  @override
  String get xferLegacyKeep => '暂时保留';

  @override
  String get xferLegacyConfirmTitle => '要删除旧的备份文件吗？';

  @override
  String get xferLegacyConfirmBody => '它们将从这部手机上删除，且无法恢复。';

  @override
  String get xferLegacyDeleted => '旧的备份文件已删除。';

  @override
  String get xferLegacyShared => '这些文件中也可能包含在这部手机上使用过本应用的其他人的记录。';

  @override
  String get xferLegacyOnlyCopy => '其中一个文件可能包含应用中没有的记录。如果删除该文件，这些记录将永久丢失。';

  @override
  String get xferLegacyReview => '查看';

  @override
  String get xferLegacyDeleteFailed => '无法删除旧的备份文件。请重试。';

  @override
  String get xferDeviceBackupNotice =>
      '手机自带的备份（iCloud 或 Google）不包含你的 LifeOS 数据。更换手机前，请在此创建迁移文件。感恩日记的内容目前还不在该文件中。';

  @override
  String xferBackupNotice(String feature) {
    return '不再创建新的纯文本备份。如需备份或迁移你的数据，请使用设置中的“$feature”。';
  }

  @override
  String get memoryAskEntry => '向我的记录提问';

  @override
  String get memoryAskHint => '例如：上个月哪些账单到期？';

  @override
  String get memoryAskSend => '提问';

  @override
  String get memoryNotUnderstood => '我没听懂。你可以这样问：';

  @override
  String get memoryExampleBill => '上个月哪些账单到期？';

  @override
  String get memoryExampleWarranty => '有快到期的保修吗？';

  @override
  String get memoryExampleAppointment => '这周有预约吗？';

  @override
  String get memoryUnreadable => '我现在无法读取你的记录，所以无法回答。请稍后再试。';

  @override
  String get memoryUnsupported => '我暂时还不能根据你的记录回答这个问题。支出、收入、合计和健康记录不包含在内。';

  @override
  String get memoryTopicBill => '账单';

  @override
  String get memoryTopicAppointment => '预约';

  @override
  String get memoryTopicWarranty => '保修';

  @override
  String get memoryPeriodAll => '所有日期';

  @override
  String get memoryPeriodToday => '今天';

  @override
  String get memoryPeriodTomorrow => '明天';

  @override
  String get memoryPeriodThisWeek => '本周';

  @override
  String get memoryPeriodLastWeek => '上周';

  @override
  String get memoryPeriodThisMonth => '本月';

  @override
  String get memoryPeriodLastMonth => '上个月';

  @override
  String get memoryPeriodUpcoming => '即将到来（今天起至 30 天后）';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '未来 $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '最近 $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return '时间范围：$period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条$topic记录',
      one: '1 条$topic记录',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => '有';

  @override
  String memoryNoneInRange(String topic) {
    return '这段时间内你没有已确认的$topic记录。';
  }

  @override
  String memoryNoRecords(String topic) {
    return '你还没有确认过任何$topic记录，所以我不知道。';
  }

  @override
  String get memoryLimitsTitle => '限制';

  @override
  String get memoryLimitOnlyConfirmed => '只统计你已确认的记录。';

  @override
  String get memoryLimitBillNoPayment => '账单不保存付款状态，所以我无法判断哪些已付款。';

  @override
  String get memoryLimitWarrantyEnd => '保修中保存的日期按到期日处理。';

  @override
  String get memorySourcesTitle => '来源记录';

  @override
  String get memoryItemAmount => '金额';

  @override
  String get settingsStreakShowTitle => '显示连续记录';

  @override
  String get settingsStreakShowSub => '默认关闭。漏掉一天不会中断连续记录。';

  @override
  String get settingsStreakPauseTitle => '暂停连续记录';

  @override
  String get settingsStreakPauseSub => '暂停的日子既不会中断也不计入连续记录。关闭即可恢复。';

  @override
  String get todayFocusTitle => '今日关注领域';

  @override
  String get todayFocusSub => '选择今日优先显示的内容';

  @override
  String get todayFocusIntro => '选择希望今日优先显示的内容。留空则使用常规排序。';

  @override
  String get todayFocusAreaBills => '账单';

  @override
  String get todayFocusAreaAppointments => '预约';

  @override
  String get todayFocusAreaWarranties => '保修';

  @override
  String get todayFocusGeneralHint => '未选择：今日使用常规排序。';

  @override
  String get todayFocusSave => '保存';

  @override
  String get todayFocusSaved => '已保存关注领域';

  @override
  String get todayFocusOnbTitle => '今日应优先显示什么？（可选）';

  @override
  String get nehirSensitiveShow => '显示敏感记录';

  @override
  String get nehirSensitiveShowSub => '在当天动态中显示健康、金钱和个人记录。开启前保持关闭。';

  @override
  String get nehirSensitiveJournalHidden => '敏感记录关闭时，以往的日记保持隐藏。';

  @override
  String get nehirAxisPast => '过去';

  @override
  String get nehirAxisNow => '现在';

  @override
  String get nehirAxisFuture => '即将到来';

  @override
  String get nehirAxisDayEnd => '日终';

  @override
  String get nehirAxisTimed => '定时';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '明天 · $_temp0 项';
  }

  @override
  String get nehirTomorrowNone => '明天 · 暂无安排';

  @override
  String get nehirEmptyPlan => '今天暂无安排。';

  @override
  String get nehirSaySomething => '你可以说：';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => '有没有保修即将到期的设备？';

  @override
  String get nehirMood => '心情';

  @override
  String get nehirJournalHint => '日记…你在想什么？';

  @override
  String get nehirJournalSave => '保存';

  @override
  String get nehirJournalSaved => '日记已保存';

  @override
  String get nehirJournalReadOnly => '日记只能在当天书写；这一天仅可查看。';

  @override
  String get nehirJournalNone => '这一天没有日记。';

  @override
  String get nehirMore => '更多';

  @override
  String get nehirArchive => '归档 — 过去的日子';

  @override
  String get nehirPrograms => '计划';

  @override
  String get nehirAiJournal => 'AI 日记';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => '快速记录';

  @override
  String get nehirQuickTitle => '快速记录';

  @override
  String get nehirQuickNote => '手动输入。主要方式：讲述或提问。';

  @override
  String get nehirSummaryTitle => '当日摘要';

  @override
  String get nehirSummaryNone => '这一天没有任何记录。';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return '例行事项：已完成 $done / $total';
  }

  @override
  String nehirSummaryRecords(int n) {
    return '已确认记录：$n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return '饮水：$ml 毫升';
  }

  @override
  String get nehirWaterTitle => '饮水';

  @override
  String get nehirWaterAdd250 => '+250 毫升';

  @override
  String get nehirWaterAdd500 => '+500 毫升';

  @override
  String get nehirWaterTodayOnly => '只能为今天添加饮水。';

  @override
  String get nehirJumpTomorrow => '明天';

  @override
  String get nehirJumpNextWeek => '下周';

  @override
  String get nehirJumpNextMonth => '下个月';

  @override
  String get nehirJumpClose => '关闭';

  @override
  String get nehirPrevMonth => '上个月';

  @override
  String get nehirNextMonth => '下个月';

  @override
  String get nehirPrevWeek => '上一周';

  @override
  String get nehirNextWeek => '下一周';

  @override
  String get nehirWeeklySummary => '每周摘要';

  @override
  String get nehirMonthlyDigest => '每月摘要';

  @override
  String get nehirCellToday => '今天';

  @override
  String get nehirAmendKeepsOld => '旧值会保留在修改历史中。';

  @override
  String get nehirAmendSaved => '更正已保存；旧值在历史记录中。';

  @override
  String get nehirAmendFailed => '无法保存更正；记录未更改。';

  @override
  String get nehirAmendNotForKind => '测量和财务记录也会写入其他页面，因此无法在此更正；请到对应页面编辑。';

  @override
  String get nehirAmendFuture => '已完成的记录（收据）不能移到未来的日期。';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天 $count 笔交易',
      one: '今天 1 笔交易',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天 $count 条健康记录',
      one: '今天 1 条健康记录',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个进行中的例行事项',
      one: '1 个进行中的例行事项',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote => '打开现有的领域页面；你的记录仍保留在原处。';

  @override
  String get importPdfFormatNote => '包含可选中文本的 PDF 对账单也会在你的设备上读取；不支持扫描版 PDF。';

  @override
  String get importPdfNoText => '此 PDF 中未找到文本。它可能是扫描件，而 LifeOS 不进行 OCR。';

  @override
  String get importPdfNoRows => '此 PDF 中未找到包含日期和金额的行。';

  @override
  String get importPdfEncrypted => '此 PDF 受密码保护或已加密；请移除保护后重试。';

  @override
  String get importPdfUnreadable => '无法读取此 PDF；文件可能已损坏。';

  @override
  String importPdfTooManyPages(int max) {
    return '此 PDF 超过 $max 页；请拆分后重试。';
  }

  @override
  String get nehirChangesTitle => '变化';

  @override
  String get nehirChangesPeriodLabel => '时间范围';

  @override
  String get nehirChangesPeriodWeek => '上周';

  @override
  String get nehirChangesPeriodMonth => '本月';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此范围内有 $count 天有记录',
      one: '此范围内有 1 天有记录',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => '来源：测量记录';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '来源：$count 个共同日',
      one: '来源：1 个共同日',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => '可信度：根据记录统计';

  @override
  String get nehirChangesConfStrong => '可信度：高';

  @override
  String get nehirChangesConfCandidate => '可信度：候选';

  @override
  String get nehirChangesRelationLabel => '可能的关联（非因果）';

  @override
  String get nehirChangesNoDiff => '尚无与上一范围的对比；这里仅显示可从记录中统计的内容。';

  @override
  String get nehirChangesEmpty => '此范围内没有可显示的记录。添加记录后会显示在这里。';

  @override
  String get nehirChangesMismatchLabel => '不一致';

  @override
  String get lifeStringsChatAdd => '在聊天中添加';

  @override
  String get lifeStringsChatReply => '在聊天中回复';

  @override
  String get lifeStringsChatFix => '在聊天中修正';

  @override
  String get lifeStringsChatAsk => '在聊天中提问';

  @override
  String get lifeStringsNotMedical => '这不是医疗建议。';

  @override
  String get lifeStringsNotInvestment => '这不是投资建议。';

  @override
  String get lifeStringsCorrelationNote => '规律只是相关性，不是因果关系。这不是诊断或建议，只是值得留意的信号。';

  @override
  String get lifeStringsToday => '今天';

  @override
  String get lifeStringsGoalsLabel => '今日目标';

  @override
  String get lifeStringsSearch => '搜索';

  @override
  String lifeStringsTasksProgress(int pct) {
    return '任务完成 $pct%';
  }

  @override
  String get lifeStringsTasksName => '每日任务';

  @override
  String get lifeStringsWaterName => '饮水';

  @override
  String get lifeStringsCaloriesIn => '摄入热量';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 项任务';
  }

  @override
  String get lifeStringsRoutines => '例行事项';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '已完成 $done / $total';
  }

  @override
  String get lifeStringsRoutinesEmpty => '暂无例行事项。';

  @override
  String get lifeStringsTasksTitle => '今日任务';

  @override
  String get lifeStringsDiscover => '发现';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 个领域';
  }

  @override
  String get lifeStringsInsights => '洞察';

  @override
  String get lifeStringsPatternsTag => '规律';

  @override
  String get lifeStringsInsightTag => '洞察';

  @override
  String get lifeStringsSuggestionTag => '建议';

  @override
  String get yasamStringsSections => '板块';

  @override
  String get yasamStringsAlignmentBarLabel => '今日目标一致度';

  @override
  String get yasamStringsGoalIntroTitle => '设定目标已不在此页面进行';

  @override
  String get yasamStringsGoalIntroBody => '通过聊天设定目标的功能即将推出。目前此页面显示你已保存的目标。';

  @override
  String get yasamStringsGoalSafetyNote =>
      '设定目标不是医学或心理评估。如果你正在考虑伤害自己，聊天会为你指引求助热线；紧急情况下，请拨打当地紧急电话。';

  @override
  String get yasamStringsGoalsSaved => '已保存的目标';

  @override
  String get yasamStringsGoalsNoneSaved => '还没有已保存的目标。';

  @override
  String get yasamStringsHabitsTitle => '你的习惯';

  @override
  String get yasamStringsHabitsEmpty => '还没有习惯。';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n天';
  }

  @override
  String get yasamStringsHabitDoneToday => '今天已完成';

  @override
  String get yasamStringsHabitNotYet => '今天还没做';

  @override
  String yasamStringsWeekOf(int w) {
    return '第 $w 周 / 12';
  }

  @override
  String get yasamStringsQpGoals => '目标';

  @override
  String get yasamStringsQpEmptyBody => '本季度没有计划。';

  @override
  String get yasamStringsQpTimeline => '里程碑';

  @override
  String get yasamStringsQpNoMilestones => '还没有里程碑。';

  @override
  String get benStringsSettingsTitle => '我';

  @override
  String get benStringsForget => '忘记';

  @override
  String get benStringsAddFact => '添加';

  @override
  String get benStringsSelected => '已选择';

  @override
  String get benStringsProfileSummaryLabel => '资料摘要';

  @override
  String get benStringsSaving => '保存中';

  @override
  String get benStringsPlanSelected => '已选择';

  @override
  String get benStringsPlanNotSelected => '未选择';

  @override
  String get benStringsLastBackup => '上次备份';

  @override
  String get benStringsNoBackupYet => '还没有备份';

  @override
  String get benStringsOnThisDevice => '在此设备上';

  @override
  String get benStringsDays7 => '7 天';

  @override
  String get benStringsDays30 => '30 天';

  @override
  String get benStringsArchivedSection => '已归档';

  @override
  String get benStringsSupportSection => '支持';

  @override
  String get benStringsExportSection => '导出';

  @override
  String get benStringsLogsLevelSection => '级别';

  @override
  String get benStringsLogsActionsSection => '操作';

  @override
  String get benStringsLogsEntriesSection => '条目';

  @override
  String get yasamStringsGratitudeScreenTitle => '感恩日记';

  @override
  String get yasamStringsGratitudeWeekLabel => '近 7 天';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 条笔记';
  }

  @override
  String get yasamStringsGratitudeYesterday => '昨天';

  @override
  String get yasamStringsGratitudeEmpty => '还没有感恩笔记。';

  @override
  String get yasamStringsMeditationScreenTitle => '冥想';

  @override
  String get yasamStringsBreathingScreenTitle => '呼吸';

  @override
  String get yasamStringsLifestyleActivitiesTitle => '生活方式活动';

  @override
  String get yasamStringsStatusTodo => '待办';

  @override
  String get yasamStringsStatusInProgress => '进行中';

  @override
  String get yasamStringsStatusCompleted => '已完成';

  @override
  String get yasamStringsStatusDropped => '已放弃';

  @override
  String get yasamStringsJournalNoEntry => '今天没有记录。';

  @override
  String get yasamStringsJournalRecent => '最近记录';

  @override
  String get yasamStringsJournalCaffeine => '咖啡因（杯）';

  @override
  String get yasamStringsJournalAlcohol => '酒精（单位）';

  @override
  String get yasamStringsJournalScreen => '屏幕时间';

  @override
  String get yasamStringsJournalOutdoor => '户外时间';

  @override
  String get yasamStringsJournalSocial => '社交接触';

  @override
  String get yasamStringsJournalStress => '压力水平';

  @override
  String get yasamStringsJournalNotes => '备注';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m分钟';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h小时$r分钟';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h小时';
  }

  @override
  String get yasamStringsCharacterScreenTitle => '性格';

  @override
  String get yasamStringsVisionScreenTitle => '愿景';

  @override
  String get yasamStringsVisionEmpty => '还没有写下愿景。';

  @override
  String get yasamStringsAreaHealth => '健康';

  @override
  String get yasamStringsAreaWealth => '财富';

  @override
  String get yasamStringsAreaRelationships => '人际关系';

  @override
  String get yasamStringsAreaGrowth => '成长';

  @override
  String get yasamStringsAreaContribution => '贡献';

  @override
  String get yasamStringsAreaLifestyle => '生活方式';

  @override
  String get yasamStringsProjectScreenTitle => '项目';

  @override
  String get yasamStringsProjectNoSteps => '还没有步骤。';

  @override
  String get yasamStringsProjectSteps => '步骤';

  @override
  String get yasamStringsFreedomScreenTitle => '自由计算器';

  @override
  String get yasamStringsTemplatesChatHint => '通过聊天应用模板的功能即将推出。';

  @override
  String get financeForecastTitle => '未来 30/90 天';

  @override
  String get financeForecastRowSub => '根据你的记录估算';

  @override
  String get financeForecastRange30 => '30 天';

  @override
  String get financeForecastRange90 => '90 天';

  @override
  String get financeForecastLoad => '订阅和账单';

  @override
  String get financeForecastIncome => '预期收入';

  @override
  String get financeForecastVar => '预估日常支出';

  @override
  String get financeForecastNet => '净额';

  @override
  String financeForecastSkipped(int count) {
    return '未计入估算的记录：$count 条（没有可用的日期或周期）';
  }

  @override
  String get financeForecastEmptyTitle => '暂时没有可估算的内容';

  @override
  String get financeForecastEmptyBody => '添加带有到期日的订阅或收入，再加上几天的支出，这里就会出现估算。';

  @override
  String get financeForecastDisclaimer => '这只是估算，并非确定。依据是你保存的记录和过去的支出。';

  @override
  String get financeForecastError => '无法加载估算。';

  @override
  String financeForecastRangeLine(String low, String high) {
    return '可能的范围：$low 至 $high';
  }

  @override
  String get financeForecastRangeNote => '根据你过去 90 天的日常支出得出的范围。这只是估算，实际情况可能不同。';

  @override
  String get chatClose => '关闭聊天';

  @override
  String get chatGuide => '写下、说出或拍下你今天做的事，LifeOS 会为你记录。你也可以在这里询问自己的记录。';

  @override
  String get chatHint => '消息';

  @override
  String get chatHintAiOff => '先写下，稍后处理';

  @override
  String get chatAiOffTitle => 'AI 目前已关闭';

  @override
  String get chatAiOffBody => '我已把你写的内容保存为笔记。AI 开启后，我会把它转成记录并请你确认。';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '待处理笔记 $_temp0 条';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'AI 已开启。要把你的 $_temp0 条待处理笔记转成记录吗？';
  }

  @override
  String get chatProcessNow => '立即处理';

  @override
  String get chatAdd => '添加';

  @override
  String get chatPhoto => '照片';

  @override
  String get chatReceipt => '小票';

  @override
  String get chatGallery => '相册';

  @override
  String get chatPhotoReceived => '已收到你的照片。目前还不能从图片中读取记录；告诉我图片内容，我来记录。';

  @override
  String get chatPhotoLost => '应用关闭前你选择的一张照片未能保留。如仍需要，请重新选择。';

  @override
  String get chatTemporaryStart => '开始临时聊天';

  @override
  String get chatTemporaryEnd => '结束临时聊天';

  @override
  String get chatTemporaryBanner =>
      '临时聊天：离开后，这部手机上不会留下任何内容。你自己保存的内容会保留，但不含这些话。';

  @override
  String get chatTemporaryToPhone => '你的话不会发给任何人：只在这部手机上读取。';

  @override
  String get chatTemporaryToAi => '……LifeOS 服务器既不保存文字，也不保存用于识别它的校验值……（其余不变）';

  @override
  String get chatTemporaryNotKept => '未保存：临时聊天不会为以后保留任何内容。如需保存，请在普通聊天中再说一遍。';

  @override
  String get chatVoiceStart => '语音输入';

  @override
  String get chatVoiceStop => '停止聆听';

  @override
  String get chatSend => '发送';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '我找到了 $_temp0 条记录。你确认后我就保存：';
  }

  @override
  String get chatApprove => '确认';

  @override
  String get chatFix => '修改';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '已保存 $_temp0 条记录。';
  }

  @override
  String get chatNothingApplied => '没有保存成功。你的文字仍保留，可以再试一次。';

  @override
  String get chatFixHint => '修改消息后再发送一次。';

  @override
  String get chatFixKeptPending => '输入框里已有文字；你的待处理笔记已保留。';

  @override
  String get chatDeleteNote => '删除笔记';

  @override
  String get chatNoRecords => '我没能把它转成记录。可以再补充一点细节吗？';

  @override
  String get chatThinking => '思考中…';

  @override
  String get chatUnknownRow => '未能理解';

  @override
  String get chatSaveFailed => '没能保存笔记。你的文字仍保留，请再试一次。';

  @override
  String get chatTwinSkipped => '已有类似记录，未重复添加。';

  @override
  String get chatFailedBeforeWrite => '无法处理。没有保存任何内容。';

  @override
  String get chatKindWater => '饮水';

  @override
  String get chatKindSleep => '睡眠';

  @override
  String get chatKindExpense => '支出';

  @override
  String get chatKindIncome => '收入';

  @override
  String get chatKindMood => '心情';

  @override
  String get chatKindRecord => '记录';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '买菜 120 元';

  @override
  String get chatExampleIncome => '3000 元 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return '记录这个需要确切的数量（$names）。我没有保存任何记录；请带上数量重新写一次。例如：$example';
  }

  @override
  String chatRawLine(String raw) {
    return '你写的是：“$raw”';
  }

  @override
  String get chatHedgeNote => '这句话的表述不太确定（可能是否定、过去或将来）。请核对原文，无误后再确认。';

  @override
  String chatLabUnitNote(String unit) {
    return '（未写单位，将按 $unit 保存）';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return '化验值：$marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker：未写数值';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker：数字不清楚（小数点分隔符？）';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker：单位不是 $unit；我不做单位换算';
  }

  @override
  String chatAskLab(String parts) {
    return '化验记录需要明确的数值和单位。没有保存任何内容。$parts。例如：hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => '早上';

  @override
  String get chatTimingNoon => '中午';

  @override
  String get chatTimingEvening => '晚上';

  @override
  String get chatMedKindSupplement => '补充剂';

  @override
  String get chatMedKindMedication => '药物';

  @override
  String get chatFreqWeekly => '每周';

  @override
  String get chatFreqDaily => '每天';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind计划：$name · $dose · $freq$timing · 开始：今天';
  }

  @override
  String chatMedExists(String name) {
    return '$name 已在你的计划中，未重复添加。';
  }

  @override
  String get chatHabitFreqDaily => '每天';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '每周 $_temp0 天';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return '新习惯：$name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return '习惯“$name”已存在，未重复添加。';
  }

  @override
  String chatHabitDoneRow(String name) {
    return '习惯已完成：$name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name 今天已打卡；我没有写入任何内容。';
  }

  @override
  String chatGoalRow(String title, String target) {
    return '新目标：$title · 目标值：$target · 领域：生活';
  }

  @override
  String chatGoalExists(String title) {
    return '目标“$title”已在计划中，未重复添加。';
  }

  @override
  String get chatGoalNoPlan =>
      '没有有效的季度计划；请先创建一个（例如：create 2026 Q4 plan）。我没有写入任何内容。';

  @override
  String get chatGoalPlanFull => '当前计划已有 4 个目标；我没有再添加。';

  @override
  String chatPlanRow(String title, String range) {
    return '季度计划：$title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return '$year年1–3月';
  }

  @override
  String chatQuarterRange2(int year) {
    return '$year年4–6月';
  }

  @override
  String chatQuarterRange3(int year) {
    return '$year年7–9月';
  }

  @override
  String chatQuarterRange4(int year) {
    return '$year年10–12月';
  }

  @override
  String chatPlanExists(String title) {
    return '已存在 $title 的计划（或时间重叠的计划），未重复添加。';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return '感恩日记（今天，第 $line 行）：$text';
  }

  @override
  String get chatGratitudeFull => '今天的感恩日记已有 3 行；我没有覆盖。';

  @override
  String get chatGratitudeExists => '这一行已在今天的感恩日记中，未重复添加。';

  @override
  String chatMixedLife(String parts) {
    return '一条消息里有多个条目；我一个都没有写入。请分开发送：$parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name：未写剂量';
  }

  @override
  String get chatAskMedNoName => '未写名称';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name：未写频率（每天／每周）';
  }

  @override
  String get chatAskHabitNoName => '未写习惯名称';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name：每周几天（1-7）？';
  }

  @override
  String get chatAskHabitNotFound => '没有找到这个名称的习惯';

  @override
  String get chatAskGoalNoName => '未写目标名称';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name：目标值不是单个数字（例如 12 本书）';
  }

  @override
  String get chatAskPlanNoQuarter => '哪个季度？（例如：create 2026 Q4 plan）';

  @override
  String get chatAskGratitudeNoText =>
      '未写感恩内容（例如：gratitude: my family is well）';

  @override
  String chatAskLife(String parts) {
    return '缺少一些信息。没有保存任何内容。$parts。例如：add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10：回想过去一个月。我会问 10 个问题；请用 0–4 的数字或文字回答（$scale）。输入 \"cancel\" 可停止。这不是诊断，也不是医学解读。';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return '问题 $n/10：$text';
  }

  @override
  String get chatPssInvalid =>
      '我无法把这当作回答；没有保存任何内容。请输入 0–4 的数字或其中一个选项。我再问一次同一个问题。';

  @override
  String get chatPssCancelled => '已取消 PSS-10。没有保存任何内容。';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 已完成。总分：$total/40。你确认后我就保存：';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return '第 $n 项：$answer（$label）';
  }

  @override
  String chatPssTotalRow(int total) {
    return '总分：$total/40（第 4、5、7、8 项反向计分）';
  }

  @override
  String get chatEditKindMed => '药物/补充剂计划';

  @override
  String get chatEditKindHabit => '习惯';

  @override
  String get chatEditKindGoal => '目标';

  @override
  String get chatEditKindGratitude => '感恩行';

  @override
  String get chatEditKindWater => '饮水记录';

  @override
  String get chatEditKindSleep => '睡眠记录';

  @override
  String get chatEditKindExpense => '支出记录';

  @override
  String get chatEditKindIncome => '收入记录';

  @override
  String get chatEditKindMood => '心情记录';

  @override
  String get chatEditKindLab => '化验记录';

  @override
  String get chatEditKindPlan => '季度计划';

  @override
  String get chatEditAnyKind => '可修改的记录';

  @override
  String get chatEditBulk =>
      '我不会批量删除。请指定单条记录（例如 “delete the last medication”），或在设置中清除全部数据。我没有删除任何内容。';

  @override
  String get chatEditLastUntracked =>
      '我写入的最近一条记录属于无法在聊天中删除的类型（饮水、睡眠、支出、心情、化验等）；我没有删除其他记录。请在对应页面中删除。我没有改动任何内容。';

  @override
  String get chatEditMulti => '你提到了不止一种类型；是哪一种？请只说一种。我没有改动任何内容。';

  @override
  String get chatEditNeedKind =>
      '要修改什么？请写明类型（例如 “make the goal 12”、“make the dose 10 mg”）。我没有改动任何内容。';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return '我无法在聊天中删除$kind：它会写入多个位置，无法安全撤销。请在对应页面中删除。我没有改动任何内容。';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return '我无法在聊天中修改$kind：它会写入多个位置，无法安全撤销。请在对应页面中修改。我没有改动任何内容。';
  }

  @override
  String chatEditNone(String kind) {
    return '在本次会话中，我没有找到通过聊天写入的$kind。我没有改动任何内容。';
  }

  @override
  String chatEditChooseDelete(String list) {
    return '有多条记录；要删除哪一条？请回复编号或名称（或 “cancel”）：\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return '有多条记录；要修改哪一条？请回复编号或名称（或 “cancel”）：\n$list';
  }

  @override
  String get chatEditChoiceDropped => '我没听懂你的选择；没有改动任何内容。需要的话请再说一次。';

  @override
  String get chatEditCancelled => '好的，已取消；我没有改动任何内容。';

  @override
  String get chatEditChanged => '该记录已不存在或之后有变动；我没有动它。';

  @override
  String get chatEditHabitHasLogs => '这个习惯有已打卡的日期；删除会永久清除它们。请在“习惯”页面中删除。我没有动它。';

  @override
  String get chatEditGoalProgress => '这个目标有进度；删除会一并清除。请在“目标”页面中删除。我没有动它。';

  @override
  String get chatEditNeedDose =>
      '请写出带单位的新剂量（例如 “make the dose 10 mg”）。我没有改动任何内容。';

  @override
  String get chatEditNeedNumber =>
      '请把新数值写成单个数字（例如 “make the goal 12”）。我没有改动任何内容。';

  @override
  String get chatEditDeleteTitle => '确认删除这条记录吗？此操作无法撤销：';

  @override
  String get chatEditFixTitle => '确认这项修改吗？';

  @override
  String get chatConfirmDelete => '删除';

  @override
  String get chatConfirmFix => '更改';

  @override
  String get chatCancelEdit => '取消';

  @override
  String get chatDeletedOk => '已删除。';

  @override
  String get chatFixedOk => '已更改。';

  @override
  String get chatEditNotDone => '没有任何更改：该记录已不存在或之后有变动。';

  @override
  String chatDelRow(String item) {
    return '将删除：$item';
  }

  @override
  String get chatHealthDeleteNote => '健康数据：将从你的用药计划中永久删除。这不是医疗建议；停药前请咨询医生。';

  @override
  String get chatDelTracesRow => '由它衍生的一切（当日合计、关联记录）会一并删除，无法撤销。';

  @override
  String get chatEditBlocked => '我没有删除任何内容：同一条记录上有你自己的备注或因素。请在对应页面删除。';

  @override
  String get chatEraseUnfinished => '删除已开始，但尚未完成。其余部分会在下次打开应用时继续。';

  @override
  String get chatEraseNotStarted => '无法开始删除，未删除任何内容。你可以重试。';

  @override
  String get chatEraseGone => '这条记录已不存在，或之后已被更改。';

  @override
  String chatFixRow(String item, String to) {
    return '将更改：$item → $to';
  }

  @override
  String get chatLifestyleCatWatch => '电影 / 剧集';

  @override
  String get chatLifestyleCatRead => '书籍';

  @override
  String get chatLifestyleCatPlay => '游戏';

  @override
  String get chatLifestyleCatHobby => '爱好';

  @override
  String get chatLifestyleStatusDone => '已完成';

  @override
  String get chatLifestyleStatusProgress => '进行中';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return '生活方式列表：$category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title”已在你的生活方式列表中，没有重复添加。';
  }

  @override
  String get chatAskLifestyleTitle =>
      '我没听清名称，所以什么都没保存。例如：我看了 Severance · 我开始读 Dune · 爱好：国际象棋';

  @override
  String get chatEditKindLifestyle => '生活方式记录';

  @override
  String get chatEditFixLifestyleUnsupported =>
      '我无法在聊天中修改生活方式记录。请删除后用正确的信息重新添加。我没有改动任何内容。';

  @override
  String get backupFileUnusable => '无法使用此备份文件。请检查文件后重试。';

  @override
  String get fullExportRowTitle => '下载我的全部数据（可读）';

  @override
  String get fullExportIntro =>
      '获取一个 ZIP 文件，其中以简单、可读的文件保存你的全部数据。它用于阅读你的数据并带到其他地方；无法恢复到应用中。';

  @override
  String get fullExportWarning => '此文件未加密，其中包含你的健康和财务数据。请注意保存位置以及发送给谁。';

  @override
  String get fullExportButton => '创建并分享文件';

  @override
  String get fullExportWorking => '正在准备你的文件…';

  @override
  String get fullExportError => '无法创建文件。未做任何更改。请重试。';

  @override
  String get fullExportReadme =>
      'LifeOS - 你全部数据的可读导出\n=============================\n此 ZIP 是你数据的普通、未加密副本，方便你阅读并带到其他地方。其中包含健康和财务信息，请妥善保管。\n- manifest.json 列出每个文件、其行数，以及哪些内容被排除及原因。\n- db/<表>.json：每个数据库表对应一个 JSON 数组。\n- boxes/<盒>.json：每个应用存储盒对应一个由键和值组成的 JSON 数组。\n- 机密、密钥、缓存和系统记录不包含在内（见 manifest）。\n- 此文件无法恢复到应用中。如需恢复，请使用加密的迁移文件。\n';

  @override
  String get consentTitle => '权限';

  @override
  String get consentRequiredBadge => '此请求需要';

  @override
  String get consentAiTitle => '发送给 AI';

  @override
  String get consentAiBody =>
      '你写下的文字会通过 LifeOS 服务器发送给 AI 服务商，用来回答你或转成记录。其中可能包含你写下的健康信息或其他敏感信息，并会在美国处理。发送后无法撤回。';

  @override
  String get consentAiGrant => '允许发送给 AI';

  @override
  String get consentAiWithdraw => '撤回 AI 权限';

  @override
  String get consentAiReconsent => '重新确认 AI 权限';

  @override
  String get consentHealthTitle => '健康数据';

  @override
  String get consentHealthBody => '你允许在应用中处理健康平台里的数据。';

  @override
  String get consentHealthGrant => '允许健康数据';

  @override
  String get consentHealthWithdraw => '撤回健康权限';

  @override
  String get consentHealthReconsent => '重新确认健康权限';

  @override
  String get consentCrashTitle => '崩溃报告';

  @override
  String get consentCrashBody => '应用崩溃时，会发送不含个人内容的技术报告。';

  @override
  String get consentCrashGrant => '允许崩溃报告';

  @override
  String get consentCrashWithdraw => '撤回崩溃报告权限';

  @override
  String get consentCrashReconsent => '重新确认崩溃报告权限';

  @override
  String get consentExternalTitle => '外部 AI 访问';

  @override
  String get consentExternalBody => '你允许外部 AI 工具访问你选定的摘要。';

  @override
  String get consentExternalGrant => '允许外部访问';

  @override
  String get consentExternalWithdraw => '撤回外部访问权限';

  @override
  String get consentExternalReconsent => '重新确认外部访问权限';

  @override
  String get consentUsageTitle => '首月统计';

  @override
  String get consentUsageBody =>
      '帮助我们了解 LifeOS 在第一个月是否有用。只有四个标记会发送到我们的服务器：你第一次保存的记录，以及你是否在次日、第 7 至 13 天和第 30 至 36 天再次打开应用，每个都带有你开始的那一周和到达我们服务器的日期。标记与你的账户关联，最多保留 90 天。只有在第一次记录当天或之前允许，才会计入。不含内容、金额或健康数据。关闭后，应用下次在你登录状态下连接到我们的服务器时会删除已发送的内容，此账户也不会再计入。无论开关，应用都照常工作。';

  @override
  String get consentUsageGrant => '允许统计';

  @override
  String get consentUsageWithdraw => '停止统计';

  @override
  String get consentUsageReconsent => '再次确认统计';

  @override
  String get consentNotNow => '暂不';

  @override
  String get consentStatusNotAsked => '已关闭';

  @override
  String get consentStatusGranted => '已开启';

  @override
  String get consentStatusWithdrawn => '已撤回';

  @override
  String get consentStatusNeedsReconsent => '文字已更改，请重新确认';

  @override
  String get consentStatusOtherAccount => '此账户已关闭';

  @override
  String get consentScopeFinance => '财务文字';

  @override
  String get consentScopeRelationships => '关系笔记';

  @override
  String get consentAiTasksTitle => 'AI 功能';

  @override
  String get consentTaskAsk => '聊天';

  @override
  String get consentTaskJournalExtract => '从日记生成记录';

  @override
  String get consentTaskMetricsExtract => '从测量值生成记录';

  @override
  String get consentTaskOpen => '已开启';

  @override
  String get consentTaskClosed => '已关闭';

  @override
  String get consentExtractionNeedsBoth => '此功能需要同时拥有健康和财务权限；缺少任何一项都会保持关闭。';

  @override
  String get consentGrantFinance => '允许财务文字';

  @override
  String get consentGrantRelationships => '允许关系笔记';

  @override
  String get consentOutcomeSignedOut => '请先登录再使用此权限。';

  @override
  String get consentOutcomeStorageFailed => '无法保存你的选择；权限未开启。';

  @override
  String get consentOutcomeServerPending =>
      '已保存，但未能送达服务器；会在重新打开应用、重新登录或打开此页面时再试。';

  @override
  String get consentOutcomeWithdrawnUnsaved => '权限已关闭，但记录未能保存；重新打开应用时请再检查一次。';

  @override
  String get privacyConsentCardTitle => '权限';

  @override
  String get privacyConsentCardBody =>
      '查看并更改 LifeOS 可以如何使用 AI、健康数据、崩溃报告和外部访问。每项权限相互独立，在你开启之前保持关闭。';

  @override
  String get privacyConsentCardButton => '管理权限';

  @override
  String get appFailureNetworkWhat => '你当前离线，无法连接互联网。';

  @override
  String get appFailureNetworkSafe => '你的数据在此设备上是安全的。';

  @override
  String get appFailureNetworkAction => '请检查网络连接后重试。';

  @override
  String get appFailureSessionWhat => '你的登录已过期。';

  @override
  String get appFailureSessionSafe => '你在这里保存的内容都没有丢失。';

  @override
  String get appFailureSessionAction => '请重新登录后继续。';

  @override
  String get appFailureRateLimitedWhat => '短时间内请求过多。';

  @override
  String get appFailureRateLimitedSafe => '你的数据在此设备上是安全的。';

  @override
  String get appFailureRateLimitedAction => '请稍等片刻再试。';

  @override
  String get appFailureConflictWhat => '这项内容同时在别处被修改了。';

  @override
  String get appFailureConflictSafe => '两个版本发生了冲突；此设备上的版本仍然保留。';

  @override
  String get appFailureConflictAction => '请刷新查看最新版本，如有需要再重新修改。';

  @override
  String get appFailureOutcomeUnknownWhat => '我们无法确认操作是否已完成。';

  @override
  String get appFailureOutcomeUnknownSafe => '你的记录仍保留在此设备上。';

  @override
  String get appFailureOutcomeUnknownAction => '重试前请先查看列表，它可能已经保存。';

  @override
  String get appFailureStorageWhat => '此设备无法读取或写入受保护的存储。';

  @override
  String get appFailureStorageSafe => '我们没有删除任何内容。';

  @override
  String get appFailureStorageAction => '请释放空间或重启应用后重试。';

  @override
  String get appFailureValidationWhat => '部分信息无效。';

  @override
  String get appFailureValidationSafe => '目前还没有保存任何内容，也没有丢失任何内容。';

  @override
  String get appFailureValidationAction => '请修正信息后重试。';

  @override
  String get appFailureUnknownWhat => '出现了意外问题。';

  @override
  String get appFailureUnknownSafe => '没有任何内容被删除；但你最近的修改可能没有保存。';

  @override
  String get appFailureUnknownAction => '请重启应用。如果问题持续，请联系支持。';

  @override
  String get consentCardTitle => '需要授权';

  @override
  String consentCardBody(String classes) {
    return '此请求包含以下类别的数据：$classes。发送前需要你先允许。';
  }

  @override
  String get consentCardOpen => '打开权限';

  @override
  String get consentCardClassNormal => '一般';

  @override
  String get consentCardClassHealth => '健康';

  @override
  String get consentCardClassFinance => '财务';

  @override
  String get consentCardClassRelationships => '人际关系';

  @override
  String get settingsGroupAccount => '账号';

  @override
  String get settingsGroupMyData => '我的数据';

  @override
  String get settingsGroupPrivacyConsent => '隐私与授权';

  @override
  String get settingsGroupAppearanceLanguage => '外观与语言';

  @override
  String get settingsGroupSubscription => '订阅';

  @override
  String get nehirTabToday => '今天';

  @override
  String get nehirTabDiscover => '发现';

  @override
  String get nehirTabInsights => '洞察';

  @override
  String get nehirTabMe => '我';

  @override
  String get nehirZoomLabel => '视图';

  @override
  String get nehirZoomDay => '日';

  @override
  String get nehirZoomWeek => '周';

  @override
  String get nehirZoomMonth => '月';

  @override
  String get nehirTodayButton => '今天';

  @override
  String get nehirGoToDate => '跳转到日期';

  @override
  String get nehirPastInfo => '过去的日期：仅可查看。“完成/跳过”只适用于今天。';

  @override
  String get nehirFutureInfo => '未来的日期：仅可查看。“完成/跳过”只适用于今天。';

  @override
  String get nehirStatusPlanned => '已计划';

  @override
  String get nehirStatusDetected => '已识别 · 待确认';

  @override
  String get nehirStatusConfirmed => '已确认';

  @override
  String get nehirStatusDone => '已完成';

  @override
  String get nehirStatusDevice => '来自设备';

  @override
  String get nehirStatusSkipped => '已跳过';

  @override
  String get nehirStatusPrefix => '状态';

  @override
  String get nehirComplete => '完成';

  @override
  String get nehirSkip => '跳过';

  @override
  String get nehirGroupUntimed => '任意时间';

  @override
  String get nehirEmptyDay => '这一天没有记录';

  @override
  String get nehirEmptyDayHint => '添加例行事项或确认一条记录后，会显示在这里。';

  @override
  String get nehirEmptyWeek => '本周没有记录';

  @override
  String get nehirLoadError => '无法读取记录';

  @override
  String get nehirSourceManual => '手动输入';

  @override
  String get nehirSourceImport => '已导入';

  @override
  String get nehirSourceHealth => '健康数据';

  @override
  String get nehirSourceCalendar => '日历';

  @override
  String get nehirSourcePhoto => '照片';

  @override
  String get nehirSourceAi => '从文字中解析';

  @override
  String get nehirSourcePrefix => '来源';

  @override
  String get nehirRoutineSource => '例行事项';

  @override
  String get nehirAreasTitle => '领域';

  @override
  String get nehirAreaFinance => '财务';

  @override
  String get nehirAreaHealth => '健康';

  @override
  String get nehirAreaEducation => '学习与工作';

  @override
  String get nehirAreaLife => '生活';

  @override
  String get nehirAreaAssets => '资产';

  @override
  String get nehirKindExpense => '支出';

  @override
  String get nehirKindIncome => '收入';

  @override
  String get nehirKindWater => '饮水';

  @override
  String get nehirKindSleep => '睡眠';

  @override
  String get nehirKindCaffeine => '咖啡因';

  @override
  String get nehirKindWorkout => '运动';

  @override
  String get nehirKindSteps => '步数';

  @override
  String get nehirKindMood => '心情';

  @override
  String get nehirKindBill => '账单';

  @override
  String get nehirKindAppointment => '预约';

  @override
  String get nehirKindWarranty => '保修';

  @override
  String get nehirKindReceipt => '收据';

  @override
  String get nehirKindUnknown => '无法识别';

  @override
  String get nehirInputHint => '说说看，或者提问…';

  @override
  String get nehirSend => '发送';

  @override
  String get nehirNotUnderstood =>
      '我没看懂。请输入一条记录（例如\"450 TL at the market today\"）或一个问题（例如\"my bills in the next 14 days?\"）。';

  @override
  String get nehirOutOfScope => '我无法根据你的本地记录回答这个问题。你只能询问已确认的账单、预约和保修记录。';

  @override
  String get nehirClose => '关闭';

  @override
  String get nehirAnswerSources => '来源记录';

  @override
  String get nehirAskedLabel => '你的问题';

  @override
  String get nehirNoWriteNote => '该问题没有被保存。';

  @override
  String nehirPendingTitle(int n) {
    return '$n 条待确认';
  }

  @override
  String get nehirPendingNote => '草稿不是记录：确认之前不会计入任何汇总。关闭应用后草稿仍会保留。';

  @override
  String get nehirUnderstood => '我的理解';

  @override
  String get nehirFieldKind => '类型';

  @override
  String get nehirFieldAmount => '金额';

  @override
  String get nehirFieldDate => '日期';

  @override
  String get nehirDateMissing => '日期？（未选择）';

  @override
  String get nehirDateAskHint => '此类型需要日期；请用“修改”来选择。';

  @override
  String get nehirDateIsSelectedDay => '所选日期';

  @override
  String get nehirTimeNote => '时间不单独保存，保留在原始文字中。';

  @override
  String get nehirConfirm => '确认';

  @override
  String get nehirFix => '修改';

  @override
  String get nehirDiscard => '放弃';

  @override
  String get nehirCheckedLabel => '我已检查，没有问题';

  @override
  String get nehirLowConfidence => '可信度较低：请检查金额和日期。';

  @override
  String get nehirDetectedNotDone => '仅为识别结果；确认之前不算记录。';

  @override
  String get nehirTwinTitle => '已存在相似的记录。';

  @override
  String get nehirTwinAdd => '仍然添加';

  @override
  String get nehirSavedDuplicate => '这条记录已存在，没有重复写入。';

  @override
  String get nehirRejectedWrite => '无法保存（数值无效）。没有保存任何内容。';

  @override
  String get nehirCurrencyMismatch => '货币与你的个人资料不一致，没有保存任何内容。';

  @override
  String nehirCurrencyUnclear(String button) {
    return '无法识别货币（支持：TRY、USD、EUR），不会保存。请用“$button”更改文字。';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return '文字中是 $textCode，你的资料是 $profileCode；不更改单位就不会保存。请用“$button”更改金额或文字。';
  }

  @override
  String get nehirWriteError => '发生错误，记录已撤销。';

  @override
  String get nehirSavedOk => '已保存。';

  @override
  String get nehirFutureMeasureNote =>
      '未来的日期不能记录，只能做计划：实际的支出或测量值不会保存到未来的日期。请选择今天或过去的日期。';

  @override
  String nehirWillBeSavedOn(String target) {
    return '将保存到 $target。';
  }

  @override
  String get nehirFixTitle => '修改记录';

  @override
  String get nehirAmountField => '金额 / 数值';

  @override
  String get nehirPickDate => '选择日期';

  @override
  String get nehirSave => '保存';

  @override
  String get nehirInvalidAmount => '请输入有效的数字。';

  @override
  String get nehirDetailTitle => '记录详情';

  @override
  String get nehirDetailRaw => '原始文字';

  @override
  String get nehirDetailConfirmedAt => '确认时间';

  @override
  String get nehirDetailConfidence => '可信度';

  @override
  String get nehirDetailEdits => '修改历史';

  @override
  String get nehirDetailNoEdits => '没有修改';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
      zero: '没有记录',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '请约 $seconds 秒后再试。',
      one: '请约 $seconds 秒后再试。',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '请约 $minutes 分钟后再试。',
      one: '请约 $minutes 分钟后再试。',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water，$amount 毫升';
  }

  @override
  String get smartQuestionTitle => '有个问题';

  @override
  String smartQuestionShift(String metric) {
    return '今天的“$metric”和平时不太一样。可以在聊天中补充一条备注。';
  }

  @override
  String smartQuestionGap(String metric) {
    return '你大多数天都会记录“$metric”，今天还没有。可以在聊天中补上。';
  }

  @override
  String get smartQuestionAnswer => '打开聊天';

  @override
  String get smartQuestionDismiss => '暂时不用';

  @override
  String smartQuestionDraft(String metric) {
    return '今天的$metric';
  }

  @override
  String get guestMemoryTitle => '要把访客区域的记忆移到你的账户吗？';

  @override
  String get guestMemoryWhat =>
      '在你未登录使用这部手机期间，LifeOS 在访客区域建立了记忆：来自你记录的笔记、它们之间的关联，以及关于你的信息和洞察。';

  @override
  String guestMemoryCount(int count) {
    return '可移动的条目：$count 条';
  }

  @override
  String guestMemoryStaying(int count) {
    return '因你的账户中已有同一事项的记录或账户记忆已满而留在访客区域的条目：$count 条。';
  }

  @override
  String get guestMemoryToThisAccount => '移到：此账户';

  @override
  String guestMemoryToAccount(String account) {
    return '移到：$account';
  }

  @override
  String get guestMemoryYesMeans => '移动后，它们只属于此账户，并从访客区域移除。此操作无法撤销。';

  @override
  String guestMemoryNoMeans(String screen) {
    return '如果保持分开，一切不变。你以后可以在设置的“$screen”中移动。';
  }

  @override
  String get guestMemoryMoneyStays => '无论如何选择，财务记录都会留在访客区域。记忆中关于钱的信息会随记忆一起移动。';

  @override
  String get guestMemoryRecordsHere => '如果访客区域曾有个人资料、日记或健康记录，它们已经属于此账户。';

  @override
  String get guestMemoryRecordsStay => '访客区域的个人资料、日记和健康记录会留在访客区域。';

  @override
  String get guestMemoryKeep => '保持分开';

  @override
  String get guestMemoryMove => '移到我的账户';

  @override
  String get guestMemoryMoved => '访客区域的记忆现在已在你的账户中。';

  @override
  String get guestMemoryUnfinished => '移动尚未完成。LifeOS 会自动完成。';

  @override
  String get guestMemoryNotMoved => '没有移动任何内容。你可以在设置中重试。';

  @override
  String get guestMemoryCardTitle => '访客区域的记忆';

  @override
  String pw2TermsPricePeriod(String price) {
    return '每月 $price';
  }

  @override
  String get pw2TermsRenewal => '在你取消之前，每月自动续订。';

  @override
  String get pw2TermsTrialEnd =>
      '如果商店向你提供免费试用，试用结束后将转为付费的按月订阅，除非你及时取消：App Store 须至少在结束前 24 小时取消，Google Play 须在结束前取消。';

  @override
  String get pw2TermsCancel =>
      '你可以随时在 App Store 或 Google Play 的“订阅”中取消。移除应用不会取消订阅。';

  @override
  String get pw2TermsImmediateStart =>
      '购买即表示你要求 Premium 立即开始。在法律规定的情形下，此后你可能无法再行使撤销权。你的强制性权利予以保留。';

  @override
  String aiDailyLimitNote(int count) {
    return '每天最多 $count 次 AI 请求。';
  }

  @override
  String get rk1Title => '你的恢复代码';

  @override
  String get rk1Why => '有了此代码，即使旧手机已不在手边，你也可以在新手机上打开已同步的数据。';

  @override
  String get rk1Keep => '请将代码写在纸上，并存放在手机以外的地方。也可以使用不依赖这部手机就能打开的密码管理器。';

  @override
  String get rk1Avoid =>
      '请不要截屏，不要将代码存放在这部手机的备忘录中，也不要发送给任何人。我们团队的任何人都绝不会向你索要此代码。';

  @override
  String get rk1Lost =>
      '如果代码丢失，但你的某部手机仍能打开数据，请在那部手机上创建新代码。如果连这样的手机也没有，任何人都无法打开你已同步的数据，我们也不能。';

  @override
  String get rk1Seen =>
      '可能有人看到了你的旧代码。新代码将取代它：从现在起你同步的内容，旧代码无法打开。至少一周内，旧代码加上你的账户登录仍能打开今天之前同步的内容，因此请保护好你的账户登录。你的其他手机会被退出登录，并停止同步，直到你再次批准它们。别人已经复制的数据无法收回。';

  @override
  String get rk1Confirm => '请再次输入代码，以便我们确认你记录无误。';

  @override
  String get rk1Invalid => '这看起来不像恢复代码。请检查后重试。';

  @override
  String get rk1Newer => '此代码由更新版本的 LifeOS 创建。请更新这部手机上的应用，然后重试。';

  @override
  String get syncNeedsPairing =>
      '你的账户中已有加密数据。要在这台手机上打开，请在一台已经同步的手机上批准这台手机，或输入你的恢复代码。没有任何内容被更改或发送。';

  @override
  String get syncRootConflict =>
      '这台手机上的密钥与你的账户不同。同步已停止，以免任何内容被覆盖。这台手机上的数据仍会保留。';

  @override
  String get pairingCompareTitle => '要添加新手机吗？';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device”请求打开你的同步数据。只有当那台手机显示相同的代码时才同意：$code';
  }

  @override
  String get pairingRefusedUsed => '此请求已被使用。请在新手机上重新开始。';

  @override
  String get pairingRefusedExpired => '此请求已过期。请在新手机上重新开始。';

  @override
  String get pairingRefusedChanged => '此请求中有内容发生了变化，因此没有共享任何内容。请在新手机上重新开始。';

  @override
  String get pairingRefusedForeign => '此请求属于另一个账户。';

  @override
  String get pairingRefusedRepeated => '这台手机已经可以访问你的同步数据。';

  @override
  String get pairingRefusedNotConfirmed => '代码未经确认，因此没有共享任何内容。';

  @override
  String get aiSourceFieldAmount => '金额';

  @override
  String get aiSourceFieldCurrency => '货币';

  @override
  String get aiSourceFieldUnit => '单位';

  @override
  String get aiSourceFieldType => '类型';

  @override
  String get aiSourceFieldPerson => '人物';

  @override
  String get aiSourceFieldDay => '日期';

  @override
  String get aiSourceFieldTime => '时间';

  @override
  String aiSourceNotInText(String field) {
    return '$field：你的文字里没有';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '确认$field：$value';
  }

  @override
  String get aiSourceRefused => '不保存：这部分是在给助手下指令';

  @override
  String get routePlanNotSaved => '这看起来是一个计划，所以没有保存任何内容。等它发生后再写一次。';

  @override
  String get routeNegationNotSaved => '你说这件事没有发生，所以没有保存任何内容。';

  @override
  String get routeChangeAsk => '要更改之前的记录，请打开它并在那里修改或删除。没有保存任何新内容。';

  @override
  String get routeQuestionOffline => 'AI 关闭时我无法回答问题。问题中的内容没有被保存。';

  @override
  String get storyWorkoutCardio => '有氧运动';

  @override
  String get storyWorkoutStretch => '拉伸';

  @override
  String get storyWorkoutStrength => '力量训练';

  @override
  String get storyWorkoutOther => '其他锻炼';

  @override
  String get storyMealBreakfast => '早餐';

  @override
  String get storyMealLunch => '午餐';

  @override
  String get storyMealDinner => '晚餐';

  @override
  String get storyMealSnack => '零食';

  @override
  String get storyBodyWeight => '体重';

  @override
  String get storyBodyFat => '体脂率';

  @override
  String get storyBodyWaist => '腰围';

  @override
  String get storyBodyHips => '臀围';

  @override
  String get storyBodyChest => '胸围';

  @override
  String get storyBodyNeck => '颈围';

  @override
  String get storyVitalsPulse => '脉搏';

  @override
  String get storyVitalsRestingPulse => '静息脉搏';

  @override
  String get storyVitalsPressure => '血压';

  @override
  String get srcStateNotConnected => '未连接';

  @override
  String get srcStateReading => '正在读取…';

  @override
  String get srcStateOk => '已读取';

  @override
  String get srcStatePartial => '部分读取：有些类型未获允许';

  @override
  String get srcStateRefused => '访问被拒绝';

  @override
  String get srcStateRevoked => '访问已撤回';

  @override
  String get srcStateCancelled => '已取消';

  @override
  String get srcStateError => '无法读取';

  @override
  String get srcStatePaused => '已暂停';

  @override
  String get srcNeverRead => '尚未读取';

  @override
  String srcLastRead(String time) {
    return '上次读取：$time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return '新的 $newCount · 之前已保存 $known · 待核对 $conflicts · 未能读取 $rejects';
  }

  @override
  String srcUndone(int count) {
    return '你撤销的：$count';
  }

  @override
  String get srcReadNow => '立即读取';

  @override
  String get srcPause => '暂停';

  @override
  String get srcForget => '忘记';

  @override
  String get storyTrackerExists => '你已有一个同名的测量项。不会添加新内容。';

  @override
  String get storyTrackerUnitDiffers => '你这个名称的测量项使用的是另一个单位。请检查单位。';

  @override
  String get storyTrackerUnchecked => '暂时无法读取你的测量项，因此还不能添加这一项。';

  @override
  String get storyTrackerLimit => '你的有效测量项已达到上限。归档一个即可添加新的。';

  @override
  String storyBubbleExample(String text) {
    return '示例，不会保存任何内容：$text';
  }

  @override
  String get storyBubbleClose => '关闭建议';

  @override
  String get storyOriginTitle => '来自你的话';

  @override
  String get storyOriginSaid => '按你的原话';

  @override
  String get storyOriginFromSource => '来自已连接的来源';

  @override
  String get storyOriginInferred => '部分数值由应用补全';

  @override
  String get storyOriginComputed => '由应用根据其他记录生成';

  @override
  String get storyOriginUnconfirmed => '未经询问直接保存';

  @override
  String get storyRoutineStateDone => '已完成';

  @override
  String get storyRoutineStateSkipped => '已跳过';

  @override
  String get storyRoutineFreqDaily => '每天';

  @override
  String get storyRoutineFreqWeekdays => '工作日';

  @override
  String get storyRoutineFreqDays => '特定日期';

  @override
  String get storyRoutineMinutesRange => '分钟必须是 1 到 1440 之间的整数。';

  @override
  String get storyRoutineTimeNotATime => '这不是一个时间。';

  @override
  String get storyRoutineDaysAsked => '哪几天？';

  @override
  String get storyRoutineWhich => '哪个例行事项？你的例行事项里没有与这些词匹配的。';

  @override
  String get stripSave => '保存';

  @override
  String get stripDrop => '放弃';

  @override
  String get stripFix => '更正';

  @override
  String get stripUndo => '撤销';

  @override
  String get stripSaveAgain => '再次保存';

  @override
  String get stripSaved => '已保存';

  @override
  String get stripSavedWithoutAsking => '已保存，未询问';

  @override
  String get stripDropped => '已放弃，未保存任何内容';

  @override
  String get stripUndone => '已撤销';

  @override
  String get stripRefused => '未保存：这些数值来自指令，而不是你说的话。';

  @override
  String get stripFailed => '尚未保存。请重试；不会重复保存。';

  @override
  String get stripAsked => '未说明';

  @override
  String stripCheckField(String field) {
    return '请检查$field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return '另一种理解（$n/$m）';
  }

  @override
  String stripAlreadySaved(String summary) {
    return '已保存：$summary';
  }

  @override
  String get stripKeepExisting => '保留已保存的';

  @override
  String get stripKeepBoth => '两者都保留';

  @override
  String get stripReplace => '替换';

  @override
  String get stripCurrencyUnclear => '货币不明确，因此未保存。';

  @override
  String stripFromSource(String source) {
    return '来自$source';
  }

  @override
  String get stripNoteDuplicate => '已经保存过一次；没有保存新内容。';

  @override
  String get stripNoteForeignOwner => '当前打开的是另一个账户；没有任何更改。';

  @override
  String get stripNoteNoGate => '此手机上暂不能从这里保存；未保存任何内容。';

  @override
  String get stripNoteInterfered => '该记录在保存后被更改；未撤销任何内容。';

  @override
  String get stripNoteExpired => '现在在这里撤销已经太晚了。';

  @override
  String get stripNoteRejected => '有数值无效；未保存任何内容。';

  @override
  String get stripNoteNotUnderstood => '未能理解；没有保存其中任何内容。';

  @override
  String get stripKindExpense => '支出';

  @override
  String get stripKindMeasure => '测量';

  @override
  String get stripKindPerson => '人物';

  @override
  String get stripFieldPersonName => '名字';

  @override
  String get stripFieldPersonCard => '是哪一位？';

  @override
  String get stripPersonNew => '一位新的人';

  @override
  String get stripFieldAmount => '金额';

  @override
  String get stripFieldDay => '日期';

  @override
  String get stripFieldTime => '时间';

  @override
  String get stripFieldValue => '数值';

  @override
  String get stripFieldNote => '备注';

  @override
  String get stripCurrency => '货币';

  @override
  String get stripInvalid => '这不是有效的数值。';

  @override
  String get stripFixCancel => '取消';

  @override
  String get stripFixDone => '完成';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '已撤销：撤回了 $n 条记录。',
      one: '已撤销：撤回了 1 条记录。',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => '再次发送';

  @override
  String chatPendingMaybeSaved(String text) {
    return '这条笔记可能已经保存（保存时应用关闭了）：“$text”。请先检查，然后再次发送或删除。';
  }

  @override
  String get stripKeepSeparately => '分开保留';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return '规则：$pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return '含这些词的已保存流水：$matching 笔。已在此分类：$already 笔。';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return '在其他分类、保持原样供你查看的：$count 笔';
  }

  @override
  String get storyFinanceRuleNewOnly => '只有新的流水会得到这个分类；已保存的不会改变。';

  @override
  String get storyFinanceRuleNoPreview => '尚未保存：请先查看这条规则的预览。';

  @override
  String get storyFinanceRuleConflict => '这些词已经归到另一个分类。请先只保留一条规则。';

  @override
  String get storyFinanceRuleTooGeneral => '请写出商家或备注里的词；不会创建适用于所有流水的规则。';

  @override
  String storyBudgetTitle(String category, String amount) {
    return '预算：$category · 每月 $amount';
  }

  @override
  String get storyBudgetLimitOnly => '只保存上限；你的支出按你的收支记录计算。';

  @override
  String get storyBudgetMonthOnly => '预算按月保存。请填写每月金额；不会替你换算。';

  @override
  String storyBudgetExists(String category) {
    return '$category已有预算。请替换或保留；不会再建第二个。';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return '储蓄目标：$name · $amount';
  }

  @override
  String get storyFinanceGoalApart => '保存到你的理财目标，而不是人生目标。';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return '此目标以 $currency 记录。不会用其他货币修改，也不会换算。';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name 已有储蓄目标。替换或保留它；不会再建第二个。';
  }

  @override
  String get storyCategoryExists => '你已有一个同名的类别。不会添加新内容。';

  @override
  String get storyCategoryUnchecked => '暂时无法读取你的类别，因此还不能添加这一项。';

  @override
  String get storyCategoryLimit => '你的有效类别已达到上限。归档一个即可添加新的。';

  @override
  String get storyPlanCategoryNotFound => '你没有这个名称的类别。计划只能添加到已有的类别中。';

  @override
  String get storyPlanUnchecked => '暂时无法读取你的类别和计划，因此还不能添加这个计划。';

  @override
  String get storyPlanExists => '你已有这个计划。不会添加新内容。';

  @override
  String get settingsDeleteNotDoneTitle => '账户删除未确认';

  @override
  String get settingsDeleteNotDoneBody =>
      '我们服务器上的删除失败或无法确认。此手机上的记录没有被删除；只有你自己为外部数据服务输入的密钥已被移除，如果你在使用，请重新添加。你的账户及其在我们服务器上的数据很可能也仍然存在，除非在连接中断或回复到达之前，服务器已删除了全部或部分内容。请稍后重试。如果仍然失败，请联系支持。';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      '无法确认删除。你在这部手机上的数据会保留：在我们的服务器确认删除之前不会清除任何内容，只要你仍登录此账户，应用会在下次启动时再次确认。请重试。你为外部数据服务自行输入的密钥可能已被移除。';

  @override
  String get ageGateEraseGuestData => '清除此手机上的我的数据';

  @override
  String get guestEraseDialogTitle => '清除此手机上的数据';

  @override
  String get guestEraseDialogIntro =>
      '你尚未登录。如果你有账户，账户会保留。要删除账户，请先登录。你的记录只在这部手机上。如果清除这些记录：';

  @override
  String get guestEraseDialogBulletRecords =>
      '• 此手机上应用内的记录会被清除，你为外部数据服务自行输入的密钥也会被清除。';

  @override
  String get guestEraseDialogBulletBackups => '• 应用在此手机上的自有备份也可能被清除。';

  @override
  String get guestEraseButton => '清除';

  @override
  String get guestErasedSnack => '此手机上的记录已清除。';

  @override
  String get guestEraseFailedSnack => '清除未完成。部分数据可能已被清除。请重试。';

  @override
  String get settingsDeleteOtherAccountNow => '现在登录的是另一个账户，因此删除没有继续。';

  @override
  String get settingsDeleteStoppedBody =>
      '你的账户已从我们的服务器删除。但此手机上的记录没有全部清除；其中可能有一条无法读取。请先重试。如果仍然停止，你可以清除应用在此手机上的所有内容。';

  @override
  String get settingsEraseEverythingButton => '清除此手机上的所有内容';

  @override
  String get settingsEraseEverythingIntro =>
      '应用保存在此手机上的所有内容都会被清除，应用将从设置重新开始。手机上的其他内容不受影响。';

  @override
  String get settingsEraseEverythingOthers =>
      '• 如果有访客区域和在此手机上使用过的其他账户的记录，也会一并清除。仅保存在此手机上的记录无法恢复。';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return '订阅：$name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal => '预计的续订，不是付款：不计为支出。';

  @override
  String storySubscriptionExists(String name) {
    return '$name 已保存。替换金额和日期，或保留它；不会再建第二个。';
  }

  @override
  String get storySubscriptionNoDay => '未说明扣费日；在你填写之前保持为空。';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return '持有资产：$name · $quantity';
  }

  @override
  String get storyPortfolioToldValue => '这是你说出的金额。LifeOS 不会查询任何市场价格。';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return '你的投资组合以 $currency 记账。请用 $currency 填写金额；不会进行任何换算。';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name 已在你的投资组合中。用你说的内容替换或保留它；不会再创建第二个。';
  }

  @override
  String storyAssetThingTitle(String name) {
    return '新物品：$name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name 的保修期至 $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name 的提醒：$due';
  }

  @override
  String get storyAssetChooseThing => '是你的哪件物品？在你选择之前不会保存任何内容。';

  @override
  String get storyAssetNoThing => '没有匹配的物品。请先添加该物品；未保存任何内容。';

  @override
  String storyAssetOneReminder(String name) {
    return '$name 已有此提醒。替换其日期或保留；不会创建第二个。';
  }

  @override
  String get storyStudyTypeCourse => '课程';

  @override
  String get storyStudyTypeBook => '书';

  @override
  String get storyStudyNameTooLong => '名称太长。最多使用 80 个字符。';

  @override
  String get srcErrSignRule => '选择此对账单如何表示支出：用负号还是正号。';

  @override
  String get srcErrCurrency => '选择此对账单的币种。';

  @override
  String get srcErrEncrypted => '此文件受密码保护。未读取任何内容。';

  @override
  String get srcErrNotStatement => '无法将此文件作为对账单读取。没有任何更改。';

  @override
  String get srcErrNoTextPdf => '此 PDF 没有文字，看起来是扫描件。未读取任何内容。';

  @override
  String get srcErrTooLarge => '此文件太大。未读取任何内容。';

  @override
  String get srcErrAccount => '选择此对账单属于哪个账户。';

  @override
  String get srcErrDateOrder => '选择此对账单的日期写法：先日还是先月。';

  @override
  String get storyTaskStateOpen => '待办';

  @override
  String get storyTaskStateDone => '已完成';

  @override
  String get storyTaskDayPast => '这一天早于你写下它的日期。请选择那一天或之后的日期。';

  @override
  String get storyTaskDayWeek => '这一天不在你说的那一周。请选择那一周中的某一天。';

  @override
  String get storyTaskCloseOnly => '只有在它完成你的某个待办任务时才会保存。';

  @override
  String get recordsPdfButton => '生成易读的 PDF';

  @override
  String get recordsPdfHint =>
      '或者把你的全部记录导出为一个 PDF，方便阅读或打印：按类型和日期分组，免费且未加密。PDF 的标题为英文，中文字符可能无法显示；ZIP 导出完整保留所有内容。';

  @override
  String get recordsPdfExportRow => '我全部记录的易读 PDF（免费）';

  @override
  String get recordsPdfTitle => '我的记录';

  @override
  String get recordsPdfFileIntro => '此文件包含你在 LifeOS 中的个人记录。文件未加密，请妥善保管。';

  @override
  String recordsPdfCreatedOn(String date) {
    return '创建于 $date';
  }

  @override
  String get recordsPdfContents => '目录';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '$count 条记录',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => '个人资料';

  @override
  String get recordsPdfGroupToday => '日常、笔记和总结';

  @override
  String get recordsPdfGroupRoutines => '例行事项和习惯';

  @override
  String get recordsPdfGroupGoals => '目标';

  @override
  String get recordsPdfGroupHealth => '健康';

  @override
  String get recordsPdfGroupNutrition => '营养';

  @override
  String get recordsPdfGroupEducation => '学习';

  @override
  String get recordsPdfGroupFinance => '财务';

  @override
  String get recordsPdfGroupBelongings => '物品和车辆';

  @override
  String get recordsPdfGroupMemory => '记忆';

  @override
  String get recordsPdfGroupRecords => '记录';

  @override
  String get recordsPdfGroupSettings => '设置';

  @override
  String get recordsPdfGroupHistory => '历史和保留的副本';

  @override
  String get recordsPdfGroupOther => '其他记录';

  @override
  String get recordsPdfNoDate => '无日期';

  @override
  String get recordsPdfDeleted => '已删除';

  @override
  String get recordsPdfNotInFile => '不在此文件中';

  @override
  String get recordsPdfBinary => '文件内容（在 ZIP 导出中）';

  @override
  String get recordsPdfUnreadableValue => '无法读取（在 ZIP 导出中）';

  @override
  String get recordsPdfUnmapped => '这些类型还没有归类，它们的记录在“其他记录”下：';

  @override
  String get recordsPdfIncomplete => '这些类型无法读取，不在此文件中：';

  @override
  String get recordsPdfYes => '是';

  @override
  String get recordsPdfNo => '否';

  @override
  String get recordsPdfScriptNote =>
      '部分文字使用了此 PDF 无法显示的文字系统。易读的 ZIP 导出中完整保留了它们。';

  @override
  String searchTabRecords(int count) {
    return '历史（$count）';
  }

  @override
  String get searchReadyTitle => '现成视图';

  @override
  String get searchReadyWeek => '最近7天';

  @override
  String get searchReadyMoney => '财务，最近30天';

  @override
  String get searchReadyHealth => '健康，最近7天';

  @override
  String get searchRecordGone => '此记录已无法显示。';

  @override
  String get searchRecordRelated => '相关记录';

  @override
  String get searchRecordOpenPlace => '在保存位置打开';

  @override
  String searchAnswerTotal(String amount) {
    return '这些记录的合计：$amount';
  }

  @override
  String get storyHistoryOpen => '从你的话中保存的记录';

  @override
  String get storyHistoryTitle => '从你的话中保存的记录';

  @override
  String get storyHistoryEmpty => '还没有从你的话中保存任何内容。';

  @override
  String get storyHistorySaved => '已保存';

  @override
  String get storyHistoryChanged => '已更正';

  @override
  String get storyHistoryDeleted => '已删除';

  @override
  String get storyHistoryCorrect => '更正';

  @override
  String get storyHistoryDeleteAsk => '删除这条记录？之后可以立即撤销。';

  @override
  String get storyHistoryDone => '完成';

  @override
  String get storyHistoryNotDone => '无法更改。未保存任何内容。';

  @override
  String get storyHistoryUndoLate => '此后它又被更改过。未撤销任何内容。';

  @override
  String get storyHistoryAmount => '金额';

  @override
  String get storyHistoryNote => '备注';

  @override
  String get storyHistoryWords => '或写下更正';

  @override
  String get storyHistoryValueOther => '还保存了一项其他内容';

  @override
  String get sickDayMark => '我今天生病了';

  @override
  String get sickDayMarked => '你把今天标记为生病日。';

  @override
  String get sickDayUnmark => '取消标记';

  @override
  String get sickDayAsk => '想推迟其中的哪些吗？你不回答，什么都不会变动。';

  @override
  String get sickDayHow => '任务和计划移到明天。日常习惯只跳过今天。';

  @override
  String get sickDayPutOff => '推迟选中的';

  @override
  String get sickDayKeep => '全部保留';

  @override
  String sickDayCount(int count) {
    return '今天已推迟：$count';
  }

  @override
  String get sickDayNotAll => '未能全部推迟。剩下的仍在这里。';

  @override
  String get storyTasksOpen => '待办';

  @override
  String get storyTasksDone => '今天完成';

  @override
  String get storyTasksLater => '以后';

  @override
  String get assistantSaveSettingTitle => '允许 Siri 保存';

  @override
  String get assistantSaveSettingSub => '你对 Siri 说的话会进入聊天输入框。未经你确认，不会保存任何内容。';

  @override
  String get assistantMemorySettingTitle => '允许 Siri 查询你的记忆';

  @override
  String get assistantMemorySettingSub =>
      '带着你的问题打开应用。答案只来自你自己的记录并附来源，手机锁定时绝不显示。';

  @override
  String get periodAiAsk => '让 AI 挑选重点';

  @override
  String get periodAiLabel => '由 AI 挑选 · 每个数字都由你的记录计算';

  @override
  String get periodAiNothing => '这里没有能附带依据显示的内容。';

  @override
  String periodAiCount(String label, String value) {
    return '$label，记录数：$value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label：合计 $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label：平均 $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label：最低 $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label：最高 $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '来源：$_temp0';
  }

  @override
  String get lifeTextFinTransactions => '交易';

  @override
  String get lifeTextFinUpcomingTitle => '即将到期的付款';

  @override
  String get lifeTextFinTxDetailTitle => '交易';

  @override
  String get lifeTextFinLoadError => '无法加载。';

  @override
  String get lifeTextFinSectionsLabel => '板块';

  @override
  String get lifeTextFinRulesRow => '分类规则';

  @override
  String get lifeTextFinCashflowRow => '现金流';

  @override
  String get lifeTextFinRemaining => '剩余';

  @override
  String get lifeTextFinOver => '超支';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · 剩余';
  }

  @override
  String get lifeTextFinLastMonthSameDay => '上月同一天';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ 截至目前比上月少 $amount';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ 截至目前比上月多 $amount';
  }

  @override
  String get lifeTextFinNoMonthActivity => '本月暂无动态。';

  @override
  String get lifeTextFinDueTitle => '现已到期';

  @override
  String lifeTextFinDueLogged(String title) {
    return '已记录 $title。';
  }

  @override
  String get lifeTextFinGoalsSection => '储蓄与投资目标';

  @override
  String get lifeTextFinNoGoals => '还没有目标。';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return '上月 · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => '周末回顾';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return '本周共支出 $total，占比最大的是 $top。';
  }

  @override
  String get lifeTextFinYesterday => '昨天';

  @override
  String get lifeTextFinNoTxToday => '今天还没有交易。';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return '即将到期的付款 · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => '本月没有即将到期的付款。';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · 剩余付款';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 笔付款',
      one: '1 笔付款',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => '到期';

  @override
  String get lifeTextFinNoPayments => '还没有付款。';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return '收入 $income · 剩余 $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => '本月还没有交易。';

  @override
  String get lifeTextFinBudgetImpact => '对预算的影响';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return '本月还剩 $amount';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '超支 $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month预算';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '上限 $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '已花费 $pct% · 本月第 $day 天（$dayPct%）';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat超出预算 $amount。';
  }

  @override
  String get lifeTextFinNoBudgets => '还没有预算。';

  @override
  String get lifeTextFinMethodFlat => '固定限额';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => '预算方法';

  @override
  String get lifeTextFinNoIncomeNote => '本月没有收入记录，无法计算目标。';

  @override
  String get lifeTextFinAllAssigned => '收入已全部分配。';

  @override
  String lifeTextFinUnassigned(String amount) {
    return '未分配：$amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return '超额分配 $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · 超出 $amount';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return '第$n周';
  }

  @override
  String get lifeTextFinTopMerchants => '最多';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 笔消费',
      one: '1 笔消费',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat每周支出图表';
  }

  @override
  String get lifeTextFinNoCategoryTx => '本月此分类下没有交易。';

  @override
  String get lifeTextFinTotalGoalProgress => '目标总进度';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个目标的平均值',
      one: '1 个目标的平均值',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => '目标已达成。';

  @override
  String lifeTextFinEtaAt(String when) {
    return '按当前进度，约在 $when 完成';
  }

  @override
  String get lifeTextFinEtaNone => '没有每月投入，无法估算。';

  @override
  String get lifeTextFinEstimatedEnd => '预计完成';

  @override
  String get lifeTextFinTargetDate => '目标日期';

  @override
  String get lifeTextFinNeededPerMonth => '按期达成每月所需金额';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项资产',
      one: '1 项资产',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => '配置';

  @override
  String get lifeTextFinHoldings => '持仓';

  @override
  String get lifeTextFinNoAssets => '还没有资产。';

  @override
  String get lifeTextFinShare => '占投资组合比例';

  @override
  String get lifeTextFinQuantity => '数量';

  @override
  String get lifeTextFinAvgCost => '平均成本';

  @override
  String get lifeTextFinTotalCost => '总成本';

  @override
  String get lifeTextFinVsCost => '对比成本';

  @override
  String get lifeTextFinPricesDelayed => '价格可能有延迟。';

  @override
  String get lifeTextFinValuesUserEntered => '数值基于你输入的内容。';

  @override
  String get lifeTextFinMonthlyTotal => '每月合计（约）';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项订阅 · 每年约 $yearly',
      one: '1 项订阅 · 每年约 $yearly',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => '还没有订阅。';

  @override
  String get lifeTextFinDueBadge => '到期';

  @override
  String lifeTextFinNextCharge(String date) {
    return '下次：$date';
  }

  @override
  String get lifeTextFinPerMonth => '/月';

  @override
  String get lifeTextFinPerYear => '/年';

  @override
  String get lifeTextFinanceRecordTitle => '财务记录';

  @override
  String get lifeTextFinanceRecordTag => '添加方法';

  @override
  String get lifeTextFinanceRecordHow =>
      '在聊天中写下你的支出或收入，例如“买菜花了640”。也可以用聊天里的 + 按钮添加小票照片。';

  @override
  String get lifeTextFinanceRecordPendingTitle => '未完成的记录';

  @override
  String get lifeTextFinanceRecordPendingNote => '之前的记录可能尚未完成，继续即可完成。';

  @override
  String get lifeTextFinanceRecordResume => '完成记录';

  @override
  String get lifeTextFinanceRulesScreenTitle => '分类规则';

  @override
  String get lifeTextFinanceRulesIntro => '交易与规则匹配时，会自动归入该分类。规则按顺序检查，先匹配到的生效。';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 条规则中 $active 条已开启',
      one: '1 条规则中 $active 条已开启',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => '还没有规则。';

  @override
  String get lifeTextFinanceRulesOpContains => '包含';

  @override
  String get lifeTextFinanceRulesOpEquals => '等于';

  @override
  String get lifeTextFinanceRulesOpStartsWith => '开头为';

  @override
  String get lifeTextFinanceRulesClearsCategory => '清除分类';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return '优先级 $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => '现金流';

  @override
  String get lifeTextCashflowBeta => '试用';

  @override
  String get lifeTextCashflowWeeklyOutTitle => '每周支出';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return '第$n周';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return '每周预计支出柱状图。$summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return '预计支出最高的是第 $week 周：$amount。';
  }

  @override
  String get lifeTextAssetsHeroLabel => '你的资产';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项待办',
      one: '1 项待办',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => '没有待办';

  @override
  String get lifeTextAssetsEmptyNeutral => '还没有资产。';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项任务',
      one: '1 项任务',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => '购买日期';

  @override
  String get lifeTextAssetsKvPurchaseCost => '购买成本';

  @override
  String get lifeTextAssetsKvWarranty => '保修到期';

  @override
  String get lifeTextAssetsKvSerial => '序列号';

  @override
  String get lifeTextAssetsKvMileage => '里程';

  @override
  String get lifeTextAssetsInFinance => '已计入财务';

  @override
  String get lifeTextAssetsNotFound => '找不到该资产。';

  @override
  String get lifeTextAssetsGateTitle => '添加和编辑资产';

  @override
  String get lifeTextAssetsGateBody => '此页面不能添加或编辑资产，只能查看；有疑问可以在聊天中询问。';

  @override
  String get lifeTextLifeCenterHeroLabel => '每日目标一致度 · 今天';

  @override
  String get lifeTextLifeCenterEntriesTitle => '今天的记录';

  @override
  String get lifeTextLifeCenterEntriesEmpty => '今天没有记录。';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条结果',
      one: '1 条结果',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => '记录的整理方式。';

  @override
  String get lifeTextCatEmpty => '还没有分类。';

  @override
  String get lifeTextCatNoMatch => '没有匹配的分类。';

  @override
  String get lifeTextCatLoadFailed => '无法加载分类。';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个分类',
      one: '1 个分类',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => '找不到该分类。';

  @override
  String get lifeTextCatDelete => '删除分类';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d天';
  }

  @override
  String get lifeTextArchivedIntro => '已归档的分类会被隐藏，其过往记录仍会保留。';

  @override
  String get lifeTextArchivedEmpty => '没有已归档的分类。';

  @override
  String get lifeTextTrkIntro => '你追踪的内容和目标。';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return '已置顶 · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => '选项';

  @override
  String get lifeTextTrkDeletedTitle => '已删除的记录';

  @override
  String get lifeTextTrkDeletedEmpty => '没有已删除的记录。';

  @override
  String get lifeTextTrkTarget => '目标';

  @override
  String get lifeTextTrkLoadFailed => '无法加载记录。';

  @override
  String get lifeTextEduWeekLabel => '本周 · 学习';

  @override
  String get lifeTextEduWeekChartLabel => '最近 7 天 · 每天学习分钟数';

  @override
  String get lifeTextEduWeekHint => '记录学习后，这里会逐步显示本周总量和每日分布。';

  @override
  String get lifeTextEduTodayTitle => '今日学习';

  @override
  String get lifeTextEduTodayEmpty => '今天还没有学习记录。';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return '今日共 $duration';
  }

  @override
  String get lifeTextEduMoreTitle => '学习工具';

  @override
  String get lifeTextEduNavPlan => '每周计划';

  @override
  String get lifeTextEduNavAnalytics => '分析';

  @override
  String get lifeTextEduLoadError => '无法加载数据。';

  @override
  String get lifeTextEduCoursesEmpty => '还没有课程。';

  @override
  String get lifeTextEduBooksEmpty => '还没有书。';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '进行中 · $n 门课程',
      one: '进行中 · 1 门课程',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '在读 · $n 本书',
      one: '在读 · 1 本书',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => '在线课程';

  @override
  String get lifeTextEduTypeSelfStudy => '自学';

  @override
  String get lifeTextEduFocusNoCourses =>
      '还没有可以记录专注时间的科目。在聊天中添加带科目名称的学习记录后，就能在这里选择。';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '已完成 $done/$total 轮';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => '每周计划';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '已在 $n 门课程中安排学习',
      one: '已在 1 门课程中安排学习',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => '没有已保存的每周计划。';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '已学 $done / 计划 $planned';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '已学 $done · 本周无计划';
  }

  @override
  String get lifeTextEduReviewStudied => '已学习';

  @override
  String get lifeTextEduReviewSubjects => '按科目';

  @override
  String get lifeTextEduReviewEmpty => '本周没有学习记录。';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ 已达成目标';

  @override
  String get lifeTextEduSubjectLow => '↓ 不足目标的一半';

  @override
  String get lifeTextEduSubjectOnTrack => '→ 进度正常';

  @override
  String get lifeTextEduAnalyticsTitle => '学习分析';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => '最近 30 天 · 学习';

  @override
  String get lifeTextEduAnalyticsByWeekday => '按星期平均（分钟）';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return '按星期的平均学习分钟数。$detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return '你在$day学得最多，平均每天约 $minutes 分钟。';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => '科目分布';

  @override
  String get lifeTextEduAnalyticsEmpty => '最近 30 天没有学习记录。';

  @override
  String get lifeTextEduHistoryHeatmap => '坚持度地图';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return '最近 90 天中有 $days 天学习；最活跃的是$top。';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => '最近几周';

  @override
  String get lifeTextEduHistoryRecentDays => '最近的学习日';

  @override
  String get lifeTextEduHistoryYesterday => '昨天';

  @override
  String get lifeTextEduHistoryEmpty => '还没有学习记录。';

  @override
  String get lifeTextEduRoutineTitle => '每周例行事项';

  @override
  String get lifeTextEduRoutineNone => '没有已保存的每周例行事项。';

  @override
  String get lifeTextEduRoutineDayEmpty => '这一天没有时间段。';

  @override
  String get lifeTextStudyChatAdd => '在聊天中添加学习记录';

  @override
  String get lifeTextProgramDaysSection => '每日安排';

  @override
  String get lifeTextProgramLoadFailed => '无法加载计划。';

  @override
  String get lifeTextProgramNoneTitle => '还没有计划';

  @override
  String get lifeTextProgramNoneNote => '没有可用的计划。';

  @override
  String get lifeTextProgramChatNote => '关于计划的问题，可以在聊天中提问。';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return '第 $day 天 / 共 $total 天';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已完成 $done/$total 天',
      one: '已完成 $done/1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return '第 $day 天';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return '第 $week 周 · 你的信';
  }

  @override
  String get lifeTextProgramStart => '开始计划';

  @override
  String get lifeTextProgramStartedTag => '已开始';

  @override
  String get lifeTextProgramAbandon => '退出计划';

  @override
  String get lifeTextProgramTodayDone => '今天已完成';

  @override
  String get lifeTextProgramFinishedTag => '已结束';

  @override
  String get lifeTextProgramStatusPending => '待办';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '已开始“$name”。';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '已继续“$name”。';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '已暂停“$name”，随时可以继续。';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '已重新开始“$name”。';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '已停止“$name”。';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return '第 $day 天已完成。';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第 $day 天已完成 · 已添加 $count 项例行事项。',
      one: '第 $day 天已完成 · 已添加 1 项例行事项。',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => '退出计划？';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name”将停止。你的进度会保留，可以重新开始。';
  }

  @override
  String get lifeTextProgramAbandonConfirm => '退出';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name”已暂停。继续后会从你停下的地方接着进行。';
  }

  @override
  String get lifeTextProgramRoutineAsk => '计划已结束，可以在聊天中提问。';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '跳过了 $missed 天',
      one: '跳过了 1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个目标',
      one: '1 个目标',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '每月 $monthly';
  }

  @override
  String get lifeTextAssetsNearestToday => '最近的就是今天';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '最近的在 $days 天后',
      one: '最近的在 1 天后',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => '查看全部';

  @override
  String get lifeTextFinTypeTransfer => '转账';

  @override
  String get lifeTextFinMethodZero => '零基预算';

  @override
  String get lifeTextFinanceRecordRetry => '重试';

  @override
  String get lifeTextFinanceRulesOn => '已开启';

  @override
  String get lifeTextAssetsDetailInfo => '详情';

  @override
  String get lifeTextCatStateArchived => '已归档';

  @override
  String get lifeTextCatEntryCount => '记录数';

  @override
  String get lifeTextTrkArchived => '已归档';

  @override
  String get lifeTextTrkEmptyArchived => '没有已归档的测量。';

  @override
  String get lifeTextTrkNoTarget => '无目标';

  @override
  String get lifeTextEduRetry => '重试';

  @override
  String get lifeTextEduOngoing => '进行中';

  @override
  String get lifeTextEduFinished => '已完成';

  @override
  String get lifeTextEduPlanCoursesLabel => '课程';

  @override
  String get lifeTextEduReviewPlanned => '计划';

  @override
  String get lifeTextEduAnalyticsStreak => '连续天数';

  @override
  String get lifeTextProgramActiveSection => '进行中';

  @override
  String get crisisBodyOfficial =>
      '谢谢你写下这些。LifeOS 无法在紧急情况下提供帮助，这段文字没有发送给 AI。如果你正处于紧急危险中，请拨打当地的紧急电话。';

  @override
  String get crisisNoCheckedLine => '这里没有经过核实的你所在国家的求助热线。当地的紧急电话随时可以提供帮助。';

  @override
  String crisisCallLine(String name, String number) {
    return '拨打$name：$number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return '来源：$host，于$date查阅';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return '紧急电话：$number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return '平均：$value · 记录：$count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return '最低：$low · 最高：$high';
  }

  @override
  String searchHealthTotal(String value) {
    return '合计：$value';
  }

  @override
  String get searchHealthNote => '仅为你自己的记录相加。这不是医学评估。';

  @override
  String crisisLinesCountry(String country) {
    return '这些号码适用于此手机似乎所在的国家或地区（$country，根据移动网络或时区判断）。如果你在其他地方，请拨打当地的紧急电话。';
  }

  @override
  String get imageTextEntry => '从照片读取文字';

  @override
  String get imageTextTitle => '照片中的文字';

  @override
  String get imageTextIntro =>
      '照片在这台手机上读取，不会发送到任何地方，离开此页面时即被删除。在你亲自发送文字之前，不会保存任何内容。';

  @override
  String get imageTextUnavailable => '这台手机暂时无法读取照片中的文字。你可以直接输入文字。';

  @override
  String get imageTextLatinOnly => '这台手机只能读取拉丁字母（A、B、C），其他文字可能会变成错误的字母。';

  @override
  String get imageTextOtherLetters =>
      '这台手机只能从照片中读取拉丁字母（A、B、C），无法读取中文。你可以直接输入文字。';

  @override
  String get imageTextFromGallery => '选择照片';

  @override
  String get imageTextFromCamera => '拍照';

  @override
  String get imageTextCropHint => '在照片上拖动，只读取其中一部分。';

  @override
  String get imageTextReadPart => '读取这部分';

  @override
  String get imageTextWholePhoto => '整张照片';

  @override
  String get imageTextNothingFound => '这里没有找到文字。试试其他部分或其他照片。';

  @override
  String get imageTextFailed => '无法读取这张照片。请换一张试试。';

  @override
  String get imageTextCheckFigures => '请检查标记的行：读取错误大多出现在数字上。每一行都可以修改。';

  @override
  String get imageTextUse => '使用这段文字';

  @override
  String get srcImportTitle => '从其他应用导入';

  @override
  String get srcImportAsk => '这个文件来自哪个应用？';

  @override
  String get srcImportAskOther => '都不是';

  @override
  String get srcImportHabits => '每个习惯对应你的哪个例行事项？未选择例行事项的习惯不会导入。';

  @override
  String get srcImportMoods => '这些标签各是什么心情？未选择心情的标签不会导入。';

  @override
  String get srcImportSkip => '不导入';

  @override
  String get srcImportShowPreview => '显示预览';

  @override
  String get srcImportPreviewNote => '在你确认之前，不会保存任何内容。';

  @override
  String srcImportToAdd(int count) {
    return '待添加：$count';
  }

  @override
  String srcImportKnown(int count) {
    return '已存在：$count';
  }

  @override
  String srcImportMaybe(int count) {
    return '可能已存在，保持原样：$count';
  }

  @override
  String srcImportAttachments(int count) {
    return '附件已计数，未导入：$count';
  }

  @override
  String srcImportRefused(int count) {
    return '未采用：$count';
  }

  @override
  String srcImportSave(int count) {
    return '确认保存（$count）';
  }

  @override
  String get srcImportNothingNew => '没有新的内容需要添加。';

  @override
  String srcImportSaved(int count) {
    return '已保存：$count';
  }

  @override
  String get srcImportUndo => '撤销这次全部导入';

  @override
  String srcImportUndone(int count) {
    return '已撤回：$count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return '导入后已被修改，因此保留：$count';
  }

  @override
  String get srcImportOtherOwner => '账户已切换。没有保存任何内容。';

  @override
  String get srcImportFileError => '无法读取此文件。没有保存任何内容。';

  @override
  String get srcImportTooLarge => '此文件太大，无法导入。没有保存任何内容。';

  @override
  String get srcImportReasonDate => '日期无法读取';

  @override
  String get srcImportReasonMood => '未知心情';

  @override
  String get srcImportReasonValue => '未知数值';

  @override
  String get srcImportReasonPeriod => '日期超出可导入的范围';

  @override
  String get srcImportReasonNoTarget => '没有可保存的位置（未选择例行事项或没有文字）';

  @override
  String get srcImportReasonEarlierMood => '同一天较早的心情';

  @override
  String get srcImportReasonNotMarked => '由应用填写，而不是你';

  @override
  String get srcImportReasonMissed => '标记为未完成';

  @override
  String get srcImportReasonOther => '不是可读的格式';

  @override
  String get srcImportReasonSameDay => '同一天的另一个标记';

  @override
  String srcImportNotSaved(int count) {
    return '未保存：$count';
  }

  @override
  String get srcImportSaveStopped => '保存因错误而停止。已保存的会保留；再次打开文件即可查看。';

  @override
  String get srcImportUndoStopped => '撤销因错误而停止。请重试。';

  @override
  String get srcImportUndoOtherOwner => '账户已更换。没有撤回任何内容。';

  @override
  String get srcImportNothingUndone => '没有可撤回的内容。';

  @override
  String srcImportUndoOpen(int count) {
    return '尚未撤回：$count。请再次撤销。';
  }

  @override
  String get srcStatementName => '银行或银行卡对账单';

  @override
  String get srcStatementAccount => '账户名称';

  @override
  String get srcStatementAccountHint => '每次都为此账户使用相同的名称，这样每个文件中的交易都能被识别。';

  @override
  String get srcStatementSignMinus => '支出带减号';

  @override
  String get srcStatementSignPlus => '支出带加号或没有符号';

  @override
  String get srcStatementSignAllIn => '没有支出，全部是收入';

  @override
  String get srcStatementDayFirst => '日在前';

  @override
  String get srcStatementMonthFirst => '月在前';

  @override
  String get srcStatementDecimal => '此文件如何书写小数？';

  @override
  String srcStatementTotals(String income, String expense) {
    return '收入：$income · 支出：$expense';
  }

  @override
  String get srcStatementCheck => '确认之前，请检查金额和正负号。';

  @override
  String get srcStatementMaybe => '这些可能已在你的记录中。已保存的会保留；只有当它是另一笔交易时才选择“两者都保留”。';

  @override
  String get srcImportReasonCurrency => '货币与你的财务资料不同';

  @override
  String get srcImportReasonTransfer => '你自己账户之间的转账';

  @override
  String get srcMonarchNote => '你自己账户之间的转账，如果带有 Monarch 的英文类别名称，则不会导入。';

  @override
  String get affordTitle => '我负担得起吗？';

  @override
  String get affordIntro => '你自己最近三个完整月份的资金记录，与你输入的价格并列显示。这不是理财建议，由你自己决定。';

  @override
  String get affordPriceLabel => '价格';

  @override
  String affordPriceLine(String price) {
    return '你输入的价格：$price';
  }

  @override
  String get affordPriceInvalid => '请输入金额，例如 120 或 120.50。';

  @override
  String get affordMoneyIn => '收入';

  @override
  String get affordMoneyOut => '支出';

  @override
  String get affordNoRecords => '无记录';

  @override
  String get affordNothing => '你的记录中没有最近三个完整月份可显示的资金记录，或者财务领域已关闭。';

  @override
  String get weeklySupportTitle => '你每周关注的内容';

  @override
  String get weeklySupportIntro =>
      '你选择的每一项，都会并列显示你自己最近两个完整周的记录。没有目标，没有建议；怎么做由你决定。';

  @override
  String get weeklySupportNoneChosen => '选择你每周想关注的内容。';

  @override
  String get weeklySupportNothing => '这一周没有可显示的记录。';

  @override
  String get weeklySupportChoose => '选择关注内容';

  @override
  String get experimentTitle => '你自己的实验';

  @override
  String get experimentIntro =>
      '选一项你记录的内容和一项你测量的内容。应用会把有前者的日子与其他日子并列显示，只用你自己的记录，只在这部手机上。';

  @override
  String get experimentStart => '开始实验';

  @override
  String get experimentConditionLabel => '有以下内容的日子';

  @override
  String get experimentOutcomeLabel => '查看';

  @override
  String get experimentConsent =>
      '从今天起，应用会在这部手机上读取你的健康记录，把这两项并列显示。任何内容都不会离开手机。这并不说明原因，也不是医疗建议。你可以随时停止，停止后不会保留实验的任何内容。';

  @override
  String get experimentAgree => '我同意';

  @override
  String experimentDaysWith(String thing) {
    return '有$thing的日子';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '没有$thing的日子';
  }

  @override
  String get experimentNoCause => '这并不说明原因：只是把你的记录并列在一起。';

  @override
  String get experimentStop => '停止实验';

  @override
  String get experimentTooEarly => '自开始以来还没有过完整的一天。';

  @override
  String get experimentNothing => '这些日子没有可显示的记录。';

  @override
  String get decisionNotWhole => '此处不显示：这些记录已关闭，或无法完整读取。';

  @override
  String get stripKindAsset => '你的物品';

  @override
  String get stripKindTracker => '新的测量';

  @override
  String get stripKindCategory => '新的类别';

  @override
  String get stripKindPlan => '计划';

  @override
  String get stripKindFinanceRule => '分类规则';

  @override
  String get stripKindBudget => '预算';

  @override
  String get stripKindFinanceGoal => '储蓄目标';

  @override
  String get stripKindSubscription => '订阅';

  @override
  String get stripKindPortfolio => '持仓';

  @override
  String get stripKindStudy => '学习';

  @override
  String get stripKindWorkout => '锻炼';

  @override
  String get stripKindMeal => '餐食';

  @override
  String get stripKindBody => '身体测量';

  @override
  String get stripKindVitals => '脉搏和血压';

  @override
  String get stripKindTask => '任务';

  @override
  String get stripKindRoutine => '例行事项';

  @override
  String get stripKindLifePlan => '人生规划';

  @override
  String get stripKindLifePlanProgress => '计划进度';

  @override
  String get stripKindHabitCheck => '习惯';

  @override
  String get stripKindJournal => '日记';

  @override
  String get stripKindOther => '记录';

  @override
  String get stripFieldEntity => '关联到';

  @override
  String get stripFieldName => '名称';

  @override
  String get stripFieldTitle => '标题';

  @override
  String get stripFieldCategory => '类别';

  @override
  String get stripFieldPeriod => '周期';

  @override
  String get stripFieldNextCharge => '下次扣费';

  @override
  String get stripFieldPattern => '备注中的词';

  @override
  String get stripFieldType => '类型';

  @override
  String get stripFieldQuantity => '数量';

  @override
  String get stripFieldAmountTold => '你说的金额';

  @override
  String get stripFieldRole => '金额是';

  @override
  String get stripFieldThing => '物品';

  @override
  String get stripFieldThingKind => '物品类型';

  @override
  String get stripFieldBoughtOn => '购买日期';

  @override
  String get stripFieldWarranty => '保修至';

  @override
  String get stripFieldReminder => '提醒';

  @override
  String get stripFieldDue => '到期';

  @override
  String get stripFieldKm => '里程';

  @override
  String get stripFieldCadence => '频率';

  @override
  String get stripFieldTarget => '目标';

  @override
  String get stripFieldUnit => '单位';

  @override
  String get stripFieldMinutes => '分钟';

  @override
  String get stripFieldFoods => '食物';

  @override
  String get stripFieldCalories => '热量';

  @override
  String get stripFieldGrams => '克数';

  @override
  String get stripFieldMeal => '餐次';

  @override
  String get stripFieldMetric => '测量项';

  @override
  String get stripFieldLower => '低压值';

  @override
  String get stripFieldUpper => '高压值';

  @override
  String get stripFieldActivity => '活动';

  @override
  String get stripFieldState => '状态';

  @override
  String get stripFieldCloses => '完成的任务';

  @override
  String get stripFieldRoutine => '例行事项';

  @override
  String get stripFieldDays => '日子';

  @override
  String get stripFieldHorizon => '期限';

  @override
  String get stripFieldPlan => '计划';

  @override
  String get stripFieldPercent => '进度';

  @override
  String get stripFieldText => '正文';

  @override
  String get stripFieldPreview => '预览';

  @override
  String get stripFieldCourse => '课程或书';

  @override
  String get stripFieldOther => '细节';

  @override
  String get stripEntityNone => '都不是';

  @override
  String get stripEntityChoose => '你有多条记录叫这个名字。选择一条，或都不选。';

  @override
  String get stripValueUnreadable => '不清楚';

  @override
  String get stripPeriodQuarterly => '每三个月';

  @override
  String get stripPortfolioTypeStock => '股票';

  @override
  String get stripPortfolioTypeCrypto => '加密货币';

  @override
  String get stripPortfolioTypeGold => '黄金';

  @override
  String get stripPortfolioRoleUnit => '单价';

  @override
  String get stripPortfolioRoleTotal => '总共支付';

  @override
  String get stripPortfolioRoleValue => '你说的当前价值';

  @override
  String stripProblemAsked(String field) {
    return '还没有说$field。点按即可填写。';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field不是日期。请选择日期。';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field晚于今天。请选择今天或更早的日期。';
  }

  @override
  String stripProblemPast(String field) {
    return '$field必须晚于今天。';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field太长了，请缩短。';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field必须大于零。';
  }

  @override
  String stripProblemRange(String field) {
    return '$field超出可保存的范围，请检查。';
  }

  @override
  String get stripProblemMoodRange => '心情是 1 到 5 的整数。';

  @override
  String stripProblemUnit(String field) {
    return '$field的单位不匹配，请检查。';
  }

  @override
  String stripProblemChoose(String field) {
    return '请选择$field。';
  }

  @override
  String stripProblemNoSource(String field) {
    return '在你的话中没有找到$field，请检查。';
  }

  @override
  String get stripProblemPressureOrder => '低压值必须低于高压值。';

  @override
  String get stripAlreadySavedThatDay => '那天你已经保存过类似的记录。';

  @override
  String get storyFinanceRuleExists => '你已经有这条规则。不会新增内容。';

  @override
  String storyAssetThingExists(String name) {
    return '$name已经在你的物品中。保持不变；不会再建第二个。';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '1 年',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value 分钟';
  }

  @override
  String stripUnitHours(String value) {
    return '$value 小时';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 步',
      one: '1 步',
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
      other: '$countString 杯',
      one: '1 杯',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value/5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value 次/分';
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
      other: '$countString 份',
      one: '1 份',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => '人物';

  @override
  String get stripEntityKindAccount => '账户';

  @override
  String get stripEntityKindPlace => '地点';

  @override
  String get stripEntityKindThing => '物品';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return '此订阅以 $currency 记录。不会用其他货币修改，也不会换算。';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name 已保存为另一种资产类型。不会更改类型；没有保存任何内容。';
  }

  @override
  String get stripCurrencyKept => '这条记录以另一种货币记录。不会用其他货币修改，也不会换算。';

  @override
  String get storyFinanceRuleNoMovements => '这里无法读取你的收支记录，所以这条规则没有预览。不会保存任何内容。';

  @override
  String get stripSourceBank => '你的银行对账单';

  @override
  String get stripSourceFile => '你导入的文件';

  @override
  String get searchWordOther => '其他';

  @override
  String get searchWordAssetStock => '股票';

  @override
  String get searchWordAssetCrypto => '加密货币';

  @override
  String get searchWordAssetGold => '黄金';

  @override
  String get searchWordAssetCash => '现金';

  @override
  String get searchWordBiweekly => '每两周';

  @override
  String get searchWordQuarterly => '每三个月';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
      one: '1年',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => '已暂停';

  @override
  String get searchWordStopped => '已放弃';

  @override
  String get searchWordCompleted => '已完成';

  @override
  String get searchWordStudy => '学习';

  @override
  String get meaningConsentTitle => '通过外部服务按含义搜索';

  @override
  String meaningConsentBody(String recipient, String country) {
    return '为了按含义而不只是按字词找到记录，LifeOS 会向$recipient（处理所在国家：$country）发送：搜索可以读取的记录和已保存记忆的文本（仅限你开启的领域）、你搜索的字词，以及代表你账户的一个代码（不是你的姓名或邮箱）。该服务把文本转换成数字并返回。在你于此处同意之前，不会发送任何内容。';
  }

  @override
  String get meaningConsentHealth =>
      '这些文本可能包含健康信息。同意即表示你明确同意这次传输。此同意独立于其他所有权限，拒绝不会改变其他任何设置。';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient只用这些文本生成数字，不作其他用途。它保存文本的时间不超过回答所需，并在你撤回同意后 30 天内删除为你的账户保存的全部内容。在这部手机上，数字只在应用运行时保留。';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return '你可以随时撤回同意。之后搜索只使用字词，这部手机上的数字会被删除，并会要求$recipient删除为你的账户保存的内容。';
  }

  @override
  String get meaningConsentOn => '已允许';

  @override
  String get meaningConsentOff => '未允许';

  @override
  String get meaningConsentGrant => '我同意';

  @override
  String get meaningConsentWithdraw => '撤回同意';

  @override
  String get meaningConsentFailed => '无法保存。你的选择保持不变。';

  @override
  String meaningConsentForgetPending(String recipient) {
    return '已撤回同意。$recipient尚未确认删除；每次打开此页面时，LifeOS 都会再次请求。';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '也给其他含有“$words”这些词的记录填入 $value 吗？';
  }

  @override
  String get correctionLearnOnce => '仅此一次';

  @override
  String get correctionLearnAlways => '始终';

  @override
  String get correctionLearnPreviewTitle => '在任何更改之前';

  @override
  String get correctionLearnPreviewSub =>
      '这些已保存的记录含有相同的词。取消勾选要保持原样的记录。每项更改都可以在历史中单独撤销。';

  @override
  String get correctionLearnPreviewNone => '没有其他已保存的记录会改变。此规则适用于你今后讲述的内容。';

  @override
  String correctionLearnNowNew(String from, String to) {
    return '当前：$from · 新值：$to';
  }

  @override
  String correctionLearnConflict(String value) {
    return '相同词语的规则已经填入 $value。请先撤回它。';
  }

  @override
  String get correctionLearnTakeBackOld => '撤回那条规则';

  @override
  String get correctionLearnApply => '保留规则';

  @override
  String correctionLearnKept(int changed, int left) {
    return '规则已保留。已更改：$changed · 保持原样：$left';
  }

  @override
  String get correctionLearnNotKept => '规则未保留。没有任何更改。';

  @override
  String get correctionRulesTitle => '从你的更正中学到的';

  @override
  String get correctionRulesEmpty => '还没有规则。更正之后你可以选择“始终”。';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”：$value';
  }

  @override
  String get correctionRulesWithdrawn => '已撤回';

  @override
  String get correctionRulesWithdraw => '撤回';

  @override
  String get correctionRulesWithdrawAsk => '撤回这条规则？今后它不会再更改任何内容。';

  @override
  String get correctionRulesWithdrawUndo => '撤回并撤销其更改';

  @override
  String get correctionRulesWithdrawKeep => '撤回，保留其更改';

  @override
  String get correctionRulesErase => '删除';

  @override
  String get correctionRulesEraseAsk => '从手机中删除这条规则？它更改过的内容保持原样。';

  @override
  String correctionRulesLeft(int count) {
    return '此后再次更改、保持原样的记录：$count';
  }

  @override
  String get correctionLearnWords => '此规则适用于含有以下全部词语的记录（点按某个词可将其排除）：';

  @override
  String get countryNameAT => '奥地利';

  @override
  String get countryNameBE => '比利时';

  @override
  String get countryNameBG => '保加利亚';

  @override
  String get countryNameHR => '克罗地亚';

  @override
  String get countryNameCY => '塞浦路斯';

  @override
  String get countryNameCZ => '捷克';

  @override
  String get countryNameDK => '丹麦';

  @override
  String get countryNameEE => '爱沙尼亚';

  @override
  String get countryNameFI => '芬兰';

  @override
  String get countryNameFR => '法国';

  @override
  String get countryNameDE => '德国';

  @override
  String get countryNameGR => '希腊';

  @override
  String get countryNameHU => '匈牙利';

  @override
  String get countryNameIE => '爱尔兰';

  @override
  String get countryNameIT => '意大利';

  @override
  String get countryNameLV => '拉脱维亚';

  @override
  String get countryNameLT => '立陶宛';

  @override
  String get countryNameLU => '卢森堡';

  @override
  String get countryNameMT => '马耳他';

  @override
  String get countryNameNL => '荷兰';

  @override
  String get countryNamePL => '波兰';

  @override
  String get countryNamePT => '葡萄牙';

  @override
  String get countryNameRO => '罗马尼亚';

  @override
  String get countryNameSK => '斯洛伐克';

  @override
  String get countryNameSI => '斯洛文尼亚';

  @override
  String get countryNameES => '西班牙';

  @override
  String get countryNameSE => '瑞典';

  @override
  String get countryNameUS => '美国';

  @override
  String get countryNameGB => '英国';

  @override
  String get countryNameBR => '巴西';

  @override
  String get countryNameJP => '日本';

  @override
  String get countryNameKR => '韩国';

  @override
  String get countryNameTR => '土耳其';

  @override
  String get healthReadTypes => '读取内容';

  @override
  String get healthTypeSleep => '睡眠';

  @override
  String get healthTypeWorkout => '锻炼';

  @override
  String get healthTypeSteps => '步数';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最近 $count 天',
      one: '最近 $count 天',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return '将读取：$what，$period。';
  }

  @override
  String get healthReadNothing => '请至少选择一种类型。';

  @override
  String get healthPausedNote => '已暂停：在你选择立即读取之前不会读取任何内容。';

  @override
  String get healthReadCancelled => '已取消读取。未保留任何内容。';

  @override
  String get healthForgetTitle => '忘记此来源？';

  @override
  String get healthForgetStays => '保留：你已保存的记录。';

  @override
  String get healthForgetGoes => '移除：连接、其标记、你对类型和时段的选择，以及此页面已读取但未保存的内容。';

  @override
  String get healthForgetSystem => '你在系统中授予的权限只能在系统设置中撤回。';

  @override
  String chatEntryFrom(String area) {
    return '来自$area';
  }

  @override
  String get chatEntryHide => '隐藏';

  @override
  String get chatEntryExampleHealth => '例如：睡了7小时，喝了2升水';

  @override
  String get chatEntryExampleFinance => '例如：午饭花了40';

  @override
  String get chatEntryExampleEducation => '例如：学了30分钟英语';

  @override
  String get chatEntryExampleLife => '例如：早上跑步了，周五给妈妈打电话';

  @override
  String get chatEntryExampleVehicle => '例如：今天在45,000公里时保养了车';

  @override
  String get rk1WroteDown => '我已记下';

  @override
  String get rk1Field => '恢复代码';

  @override
  String get rk1Check => '检查代码';

  @override
  String get rk1ShowAgain => '再次显示代码';

  @override
  String get rk1Hidden => 'LifeOS 在后台时，代码会被隐藏。';

  @override
  String get rk1NotWritten => '新代码未保存。请重试；在保存成功之前，请保留你之前的代码（如有）。';

  @override
  String get syncKeysRowTitle => '加密同步密钥';

  @override
  String get syncKeysRowSub => '恢复代码、你的手机、找回方法';

  @override
  String get syncKeysTitle => '加密同步';

  @override
  String get syncKeysSignedOut => '这台手机上未为此账户开启加密同步。';

  @override
  String get syncKeysStartRowSub => '这台手机上未开启。可在这里开始';

  @override
  String get syncKeysStartsWithCode =>
      '这台手机上未开启加密同步。创建恢复代码后，它会在这里自动开始。同步的数据会以加密形式离开这台手机。';

  @override
  String get syncKeysStartsWithPairing =>
      '这台手机上未开启加密同步。这台手机获得批准，或你的恢复代码打开你的数据后，它会在这里自动开始。';

  @override
  String get syncKeysSignInAgain => '为了你的安全，请重新登录你的账户，然后再试一次。';

  @override
  String get syncKeysFailed => '操作未成功。请检查网络连接后重试。';

  @override
  String get syncKeysTryAgain => '重试';

  @override
  String get syncKeysCancel => '取消';

  @override
  String get syncKeysCodeNoMatch => '此代码无法打开此账户的同步数据。请检查后重试。';

  @override
  String get syncKeysSignInNeeded => '在新手机上，你需要先登录此账户，然后输入代码。仅有代码是不够的。';

  @override
  String get syncKeysSignInApple =>
      '此账户没有密码：它通过 Apple 登录。在新手机上，你需要先用同一个 Apple 账户登录，然后输入代码。';

  @override
  String get syncKeysSignInGoogle =>
      '此账户没有密码：它通过 Google 登录。在新手机上，你需要先用同一个 Google 账户登录，然后输入代码。';

  @override
  String syncKeysStartedOver(String date) {
    return '你的加密同步已于 $date 重新开始。在此之前同步的内容，无法在之后设置的手机上打开。';
  }

  @override
  String get syncKeysOwed => '你的密钥已更改。请立即创建新的恢复代码，以便你随时都能找回你的数据。';

  @override
  String get syncKeysNoCode => '你还没有恢复代码。请立即创建一个，以便在新手机上打开你的数据。';

  @override
  String get syncKeysReady => '这台手机正在进行加密同步。只有你的手机，或你的恢复代码加上你的账户，才能打开你的数据。';

  @override
  String get syncKeysNewCode => '创建新的恢复代码';

  @override
  String get syncKeysAddPhone => '添加手机';

  @override
  String get syncKeysCodeSeen => '可能有人看到了我的代码';

  @override
  String get syncKeysRemoveOthers => '移除所有其他手机';

  @override
  String get syncKeysRemoveOthersBody =>
      '你的所有其他手机都会停止同步，并且无法读取你从现在起添加的内容。它们上面已有的内容会保留。你可能需要重新登录，之后你需要创建新的恢复代码。';

  @override
  String get syncKeysRemoveOthersYes => '移除';

  @override
  String get syncKeysOlderStays => '此步骤之前同步的内容，仍可在原本拥有这些内容的手机上打开，也可用你的新恢复代码打开。';

  @override
  String get syncKeysPairThis => '在我的另一台手机上批准这台手机';

  @override
  String get syncKeysEnterCode => '输入恢复代码';

  @override
  String get syncKeysEnterCodeBody => '输入你记下的恢复代码。在这台手机上保存任何内容之前，会先检查它。';

  @override
  String get syncKeysOpen => '打开我的数据';

  @override
  String get syncKeysOpened => '你的同步数据又可以在这台手机上打开了。';

  @override
  String get syncKeysOpenedOlder =>
      '你的代码打开了部分数据：你的密钥在此代码创建后发生了更改，打开的是那次更改之前同步的内容。其余部分，请在你的另一台手机上批准这台手机。如果没有这样的手机，请返回查看其他方法。';

  @override
  String get syncKeysTakeBack => '取回我的账户';

  @override
  String get syncKeysTakeBackBody =>
      '这台手机保存着重新开始之前的你的密钥。取回后，这些密钥会再次成为你账户的密钥。你的所有其他手机都会停止同步，直到你再次批准它们；重新开始之后设置的手机从那时起同步的内容，在这里无法打开。你可能需要重新登录，之后你需要创建新的恢复代码。';

  @override
  String get syncKeysTakeBackNo => '这台手机无法取回你的账户。请使用你之前同步过的另一台手机，或你的恢复代码。';

  @override
  String get syncKeysStartOver => '重新开始';

  @override
  String get syncKeysStartOverFirst =>
      '你还有恢复代码，或另一台存有你数据的手机吗？请先试试那个；它也许能打开你的数据，而无需重新开始。';

  @override
  String get syncKeysStartOverBody =>
      '如果你重新开始，到目前为止同步的所有内容都会保持锁定：无法在这台手机上打开，任何人都无法替你打开，我们也不能。这台手机上的数据会保留。你的其他手机会停止同步，直到你再次批准它们。';

  @override
  String get syncKeysStartOverAgree => '我明白，我之前同步的数据无法在这里打开。';

  @override
  String get syncKeysStartedOverDone => '同步已重新开始。请立即创建新的恢复代码。';

  @override
  String get syncKeysSetAside => '使用我账户的密钥';

  @override
  String get syncKeysSetAsideBody =>
      '这台手机的密钥会被放在一边，而不是删除。然后，请在你的另一台手机上批准这台手机，或输入你的恢复代码。';

  @override
  String get syncKeysPairWaiting =>
      '在一台已经同步的手机上，依次打开“设置”、“加密同步密钥”、“添加手机”。请保持此屏幕打开。';

  @override
  String get syncKeysPairCompare => '你的另一台手机现在显示了一个代码。只有当它与这里的代码相同时，才在那台手机上同意：';

  @override
  String get syncKeysPaired => '这台手机现在可以打开你的同步数据了。';

  @override
  String get syncKeysAddWaiting => '正在等待新手机。请保持此屏幕打开。';

  @override
  String get syncKeysAddNone => '目前没有手机发出请求。请在新手机上登录，然后选择“在我的另一台手机上批准这台手机”。';

  @override
  String get syncKeysAddWho => '以下手机请求打开你的同步数据。只有当你刚刚在自己手中的手机上亲自发出请求时，才选择其中一台：';

  @override
  String get syncKeysLookAgain => '重新查看';

  @override
  String get syncKeysSameCode => '代码相同，添加这台手机';

  @override
  String get syncKeysNotSame => '代码不同';

  @override
  String get syncKeysAdded => '新手机已添加。从现在起它会同步。';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device”请求打开你的同步数据。只有当你刚刚在自己手中的手机上亲自发出请求，并且它显示相同的代码时，才同意：$code';
  }

  @override
  String get syncKeysNotYouPassword => '如果不是你本人，请更改密码，并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouApple =>
      '如果不是你本人，请保护你的 Apple 账户（例如在那里设置新密码），并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouGoogle =>
      '如果不是你本人，请保护你的 Google 账户（例如在那里设置新密码），并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouOther => '如果不是你本人，请保护你的登录方式，并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysStartOverNotNeeded => '这台手机已经可以打开你的同步数据。无需重新开始。';

  @override
  String get syncKeysStartOverNothing => '目前还没有可以重新开始的加密同步。';

  @override
  String get syncKeysStartOverRaced => '另一台手机在同一时刻更改了你的密钥。这里没有做任何更改。请返回并重新查看。';

  @override
  String get syncKeysStartOverOlderBody =>
      '这台手机仍能打开它在使用期间同步的内容。如果你重新开始，在这台手机停止同步之后你的其他手机同步的内容将保持锁定：无法在这台手机上打开，任何人都无法替你打开，我们也不能。你的其他手机会停止同步，直到你再次批准它们。';

  @override
  String get syncKeysStartOverOlderAgree => '我明白，我的其他手机之后同步的数据无法在这里打开。';

  @override
  String get syncKeysPairDiffer => '如果代码不同，请不要在另一台手机上批准任何内容，并在这里从头再来。';

  @override
  String get syncKeysStartAgain => '从头再来';

  @override
  String get syncKeysNotSameNext => '请在新手机上点按“从头再来”，然后在这里再次选择它。';

  @override
  String get syncKeysChanged => '在此期间，你的账户或这台手机发生了变化。请先重新查看，再试一次。';

  @override
  String get searchClearTooltip => '清除搜索';

  @override
  String get zReportPhotoRemove => '移除照片';

  @override
  String get healthReadNoneHere => '这部手机无法提供这些健康类型中的任何一种。';

  @override
  String get startSimpleIntro => '先在聊天中讲讲你的一天。你使用得越多，这里显示的内容就越多。';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 个领域，使用后会显示在这里',
      one: '还有 1 个领域，使用后会显示在这里',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => '显示完整的开始界面';

  @override
  String get startShowSimple => '使用更简单的开始界面';

  @override
  String get correctionValueGone => '已不存在的记录';

  @override
  String get ritualTitleMorning => '你的早晨';

  @override
  String get ritualTitleEvening => '你的晚上';

  @override
  String get ritualCardStart => '几个简短的问题，你使用的每个领域一个。';

  @override
  String get ritualCardContinue => '从上次停下的地方继续。';

  @override
  String get ritualQuestionSleep => '睡得怎么样？';

  @override
  String get ritualQuestionIntention => '今天对你来说最重要的是什么？';

  @override
  String get ritualQuestionMood => '今晚感觉怎么样？';

  @override
  String get ritualQuestionSpend => '有花钱或付款吗？';

  @override
  String get ritualQuestionLearn => '有学到或想学的东西吗？';

  @override
  String get ritualQuestionDone => '今天完成了什么？';

  @override
  String get ritualQuestionVehicle => '关于你的车辆有什么吗，比如加油或保养？';

  @override
  String get ritualQuestionOpen => '有什么想记下来的吗？';

  @override
  String ritualStep(int current, int total) {
    return '第 $current 题，共 $total 题';
  }

  @override
  String get ritualAnswerHint => '你的回答';

  @override
  String get ritualSend => '发送';

  @override
  String get ritualSkip => '跳过';

  @override
  String get ritualNotToday => '今天不了';

  @override
  String get ritualDoneMorning => '今天早上就到这里。';

  @override
  String get ritualDoneEvening => '今天晚上就到这里。';

  @override
  String get ritualNothingTaken => '这里没有要保存的内容。你随时可以在聊天中说。';

  @override
  String get ritualSettled => '现在没有别的要问了。';

  @override
  String get ritualSkipped => '好的，下次见。';

  @override
  String get ritualIsOff => '早晚问题已关闭。';

  @override
  String get ritualEnded => '这次问答已开启一段时间，不再接收回答。';

  @override
  String get ritualOtherAccount => '现在登录的是另一个账户，因此这里不会保存任何内容。';

  @override
  String ritualDayNote(String day) {
    return '这些回答会记到 $day。';
  }

  @override
  String get ritualTurnOff => '关闭';

  @override
  String get ritualTurnOn => '开启';

  @override
  String get ritualOffSaid => '早晚问题已关闭。你可以在设置中重新开启。';

  @override
  String get ritualChoiceNotKept => '无法保存这个选择。请重试。';

  @override
  String get ritualBackToToday => '返回今天';

  @override
  String get ritualSettingsTitle => '早晚问题';

  @override
  String get ritualSettingsSub => '早上和晚上在今天页面上的几个简短问题。随时都可以跳过。';

  @override
  String get settingsNoticesTitle => '通知';

  @override
  String get settingsNoticesSub =>
      '你设置的提醒会准时送达。LifeOS 主动发送的通知每周最多三次，夜间不会发送。关闭后不会收到任何通知。';

  @override
  String get settingsNoticesBlocked => '你的手机不允许 LifeOS 发送通知。你可以在手机设置中更改。';

  @override
  String get startShowRiver => '显示一日之河';

  @override
  String get healthNeedsSignIn => '请先登录。健康数据的权限属于你的账户；没有账户时，不会询问，也不会读取任何内容。';

  @override
  String healthNeedsPermission(String source) {
    return '请先在 LifeOS 中允许使用健康数据。之后 $source 会询问可以读取哪些内容。';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source 无法在这部手机上使用。你仍然可以把睡眠和锻炼告诉 LifeOS。';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source 未安装或需要更新。请先完成，然后重试。';
  }

  @override
  String get healthStoreGet => '打开应用商店';

  @override
  String healthSheetFailed(String source) {
    return '$source 的权限页面没有打开。没有读取任何内容。';
  }

  @override
  String get importPickerFailed => '无法打开文件窗口或该文件。没有更改任何内容。请重试或选择其他文件。';

  @override
  String get confirmSwitchTitle => '保存前询问';

  @override
  String get confirmSwitchSub =>
      '关闭后，你在聊天中写下的明确的新支出会立即保存，标记为“已保存，未询问”，并且可以撤销。其他内容仍会询问。';

  @override
  String get confirmSwitchCardOff => '明确的支出直接保存，不询问';

  @override
  String get confirmSwitchCardOn => '保存前重新询问';

  @override
  String get confirmSwitchSaidOff =>
      '从现在起，明确的新支出会直接保存，不再询问。你可以撤销，其他内容仍会询问。要改回来，请写“保存前询问”。';

  @override
  String get confirmSwitchSaidOn => '保存前会先询问。';

  @override
  String get openChoiceTitle => '有一项选择待定';

  @override
  String openChoiceLastCommon(String value) {
    return '上一个共同的值：$value';
  }

  @override
  String get openChoiceNoCommon => '还没有共同的值';

  @override
  String get openChoiceKeepBoth => '两个都保留';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录有待选择；总计使用上一个共同的值';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录未计入总计：没有共同的值';
  }

  @override
  String get recordFieldDirection => '方向';

  @override
  String get recordFieldTxType => '交易类型';

  @override
  String get recordFieldAvgPrice => '平均价格';

  @override
  String get recordFieldOdometerKm => '里程表（公里）';

  @override
  String get recordFieldEnergyKwh => '电量（千瓦时）';

  @override
  String get recordFieldSets => '组数';

  @override
  String get recordFieldReps => '次数';

  @override
  String get recordFieldAvgHeartRate => '平均心率';

  @override
  String get recordFieldMaxHeartRate => '最高心率';

  @override
  String get recordFieldHrZoneMinutes => '心率区间分钟数';

  @override
  String get recordFieldDistanceKm => '距离（公里）';

  @override
  String get recordFieldZoneMinutes => '区间分钟数';

  @override
  String get recordFieldSodiumMg => '钠（毫克）';

  @override
  String get recordFieldPotassiumMg => '钾（毫克）';

  @override
  String get recordFieldMagnesiumMg => '镁（毫克）';

  @override
  String get recordFieldOmega3G => '欧米伽-3（克）';

  @override
  String get recordFieldIronMg => '铁（毫克）';

  @override
  String get recordFieldVitB12Mcg => '维生素 B12（微克）';

  @override
  String get recordFieldVitDIu => '维生素 D（国际单位）';

  @override
  String get recordFieldZincMg => '锌（毫克）';

  @override
  String get recordFieldGlycemicLoad => '血糖负荷';

  @override
  String get recordFieldPortionGrams => '份量（克）';

  @override
  String get recordFieldLeftArmCm => '左臂（厘米）';

  @override
  String get recordFieldRightArmCm => '右臂（厘米）';

  @override
  String get recordFieldLeftThighCm => '左大腿（厘米）';

  @override
  String get recordFieldRightThighCm => '右大腿（厘米）';

  @override
  String get recordFieldLeftCalfCm => '左小腿（厘米）';

  @override
  String get recordFieldRightCalfCm => '右小腿（厘米）';

  @override
  String get recordFieldShouldersCm => '肩部（厘米）';

  @override
  String get recordFieldLabName => '化验机构';

  @override
  String get recordFieldBurnoutScore => '倦怠评分';

  @override
  String get recordFieldMentalClarity => '思维清晰度';

  @override
  String get recordFieldDeepWorkHours => '深度工作（小时）';

  @override
  String get recordFieldBreathworkMinutes => '呼吸练习（分钟）';

  @override
  String get recordFieldIntakeTiming => '服用时机';

  @override
  String get recordFieldScheduledTimes => '计划时间（多个）';

  @override
  String get recordFieldIsCyclic => '按周期服用';

  @override
  String get recordFieldCycleDaysOn => '服用天数';

  @override
  String get recordFieldCycleDaysOff => '停用天数';

  @override
  String get recordFieldScheduledTime => '计划时间';

  @override
  String get recordFieldIsTaken => '已服用';

  @override
  String get recordFieldCompletedDaysJson => '已完成的天数';

  @override
  String get recordFieldScore => '分数';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get pendingWithdrawalBannerLabel => '隐私提示';

  @override
  String get pendingWithdrawalBannerClosed => '为了你的安全，部分权限已关闭。';

  @override
  String get pendingWithdrawalBannerLoopStopped => '我们未能完成部分权限的关闭，已停止重试。';

  @override
  String get pendingWithdrawalBannerOk => '好的';

  @override
  String get pendingWithdrawalBannerReopen => '重新开启权限';

  @override
  String get bloodCatalogRangeTitle => '关于这些参考范围';

  @override
  String get bloodCatalogRangeBody =>
      '这些是目录中的参考范围，并非你的化验报告所列范围。请核对你本人报告上的单位和参考区间。';

  @override
  String get bloodCatalogReviewTitle => '查看你的结果';

  @override
  String get bloodCatalogReviewBody =>
      '仅凭某个数值处于这些范围之内或之外，无法诊断或排除某种疾病。请与合格的临床医务人员讨论你的结果。';

  @override
  String get bloodCatalogUrgentNotice => '此页面不评估急症。如出现紧急症状，请及时寻求急诊医疗服务。';

  @override
  String get lifeGratitudeGuidance => '可以留空。准备好后再保存。';

  @override
  String get lifeBreathingGuidance => '选择一种节奏，跟随计时器练习。你可以随时暂停。';

  @override
  String get settingsMentorSampleLabel => '风格示例';

  @override
  String get settingsMentorCalmSample1 => '选择今天觉得能够做到的一小步。';

  @override
  String get settingsMentorCalmSample2 => '你可以调整计划，而不必放弃它。';

  @override
  String get settingsMentorToughSample1 => '选定下一步行动，并决定何时执行。';

  @override
  String get settingsMentorToughSample2 => '把计划说具体：做什么、何时做、在哪里做？';

  @override
  String get settingsMentorStoicSample1 => '专注于今天你能够影响的事情。';

  @override
  String get settingsMentorStoicSample2 => '回到你能掌控的下一步。';

  @override
  String get settingsMemoryCategoryEmpty => '此分类中尚未保存笔记。';

  @override
  String get settingsMemoryEmpty => '尚无已保存的笔记。在上方添加一条笔记，记住某个偏好或细节。';

  @override
  String get settingsMemoryExamples => '例如：“我喜欢早上锻炼”或“安静的房间最适合我学习”。';

  @override
  String settingsMemoryAddedOn(String date) {
    return '添加于 $date';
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
    return '睡眠指标——计算方式\n\n1) 卧床时间（TIB）\n   = 起床时间 − 上床时间\n   = $wakeTime − $bedTime\n   = $tibMinutes min  (${tibHours}h)\n\n2) 总睡眠时间（TST）\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes min  (${tstHours}h)\n\n3) 睡眠效率（SE%）\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\n定义\n  SOL  = 入睡潜伏期（入睡所需时间）\n  WASO = 入睡后觉醒时间（夜间清醒的时间）\n\n参考：Buysse 等，PSQI 1989；AASM 标准\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00——试试一天刚开始的时候';

  @override
  String get routinesSuggestMindRationale => '试着选择适合你早晨安排的安静时段。';

  @override
  String get routinesSuggestSleepHeadline => '22:00——睡前一小时';

  @override
  String get routinesSuggestSleepRationale => '选择适合自己的固定睡前时段。';

  @override
  String get routinesSuggestMovementHeadline => '17:30——傍晚前';

  @override
  String get routinesSuggestMovementRationale => '试试这个时间，再根据你的日程调整。';

  @override
  String get routinesSuggestNutritionHeadline => '08:00——与早餐搭配';

  @override
  String get routinesSuggestNutritionRationale => '用早餐提醒自己完成例行事项。';

  @override
  String get routinesSuggestFocusHeadline => '09:30——上午专注时段';

  @override
  String get routinesSuggestFocusRationale => '预留一段适合当天安排的专注时间。';

  @override
  String get rutinStringsRoutinesTitle => '我的例行事项';

  @override
  String get rutinStringsRoutineScreenTitle => '例行事项';

  @override
  String get rutinStringsRoutinesTodayLabel => '今天';

  @override
  String get rutinStringsRoutinesTodayCaption => '个例行事项已完成';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => '今天没有例行事项';

  @override
  String get rutinStringsRoutineDoneToday => '今天已完成';

  @override
  String get rutinStringsRoutineWaitingToday => '今天待完成';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '近 7 天 $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => '今天完成';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '今天完成$name';
  }

  @override
  String get rutinStringsRoutineMarkedDone => '已完成';

  @override
  String get rutinStringsRoutinesInsightsLink => '例行事项洞察';

  @override
  String get rutinStringsRoutinesEmptyTitle => '还没有例行事项';

  @override
  String get rutinStringsRoutinesEmptyBody => '你还没有已保存的例行事项。创建后会列在这里。';

  @override
  String get rutinStringsRoutinesCountSuffix => '个例行事项';

  @override
  String get rutinStringsInsightsTitle => '例行事项洞察';

  @override
  String get rutinStringsInsightsConsistency => '坚持度';

  @override
  String get rutinStringsInsightsConsistencyCaption => '近 30 天，每个例行事项的平均值';

  @override
  String get rutinStringsInsightsStatActive => '进行中的例行事项';

  @override
  String get rutinStringsInsightsStatLast30 => '近 30 天';

  @override
  String get rutinStringsInsightsStatTotal => '总计';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '近 30 天你完成最多的例行事项：$name（$_temp0 天）。';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return '你完成得最好的星期：$day。';
  }

  @override
  String get rutinStringsInsightsModulesTitle => '按领域';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '完成 $_temp0 次 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => '健康数据';

  @override
  String get rutinStringsRoutineStreakCaption => '天连续记录';

  @override
  String get rutinStringsRoutineLongest => '最长';

  @override
  String get rutinStringsRoutineStrength => '习惯强度';

  @override
  String get rutinStringsRoutineLast30 => '近 30 天';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n天';
  }

  @override
  String get rutinStringsRoutineFreezeNote => '已使用一个宽限日，连续记录继续保持。';

  @override
  String get rutinStringsRoutineTodayTitle => '今天';

  @override
  String get rutinStringsRoutineDetailsTitle => '详情';

  @override
  String get rutinStringsRoutineKvArea => '领域';

  @override
  String get rutinStringsRoutineKvFrequency => '频率';

  @override
  String get rutinStringsRoutineKvStreakType => '连续类型';

  @override
  String get rutinStringsRoutineKvCritical => '重要';

  @override
  String get rutinStringsRoutineKvReminder => '提醒';

  @override
  String get rutinStringsRoutineKvTracking => '追踪';

  @override
  String get rutinStringsRoutineKvIdentity => '身份宣言';

  @override
  String get rutinStringsRoutineKvTemplate => '模板来源';

  @override
  String get rutinStringsRoutineYes => '是';

  @override
  String get rutinStringsHeatmapTitle => '近 12 周';

  @override
  String get rutinStringsHeatmapLegendDone => '已完成';

  @override
  String get rutinStringsHeatmapLegendSkipped => '已跳过';

  @override
  String get rutinStringsHeatmapLegendNone => '无记录';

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
    return '近 12 周：完成 $_temp0 天，跳过 $_temp1 天。';
  }

  @override
  String get rutinStringsHeatmapStateDone => '已完成';

  @override
  String get rutinStringsHeatmapStateSkipped => '已跳过';

  @override
  String get rutinStringsHeatmapStateNone => '无记录';

  @override
  String get rutinStringsWeeklyTitle => '每周完成情况';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return '每周完成天数：$list';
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
    return '12 周内共完成 $_temp0 天。最佳一周：$_temp1 天。';
  }

  @override
  String get rutinStringsWeeklyEmpty => '此期间没有已完成的天数。';

  @override
  String get rutinStringsRoutineNotesTitle => '备注';

  @override
  String get routinesSuggestFinanceWeeklyHeadline => '周日 20:00——每周回顾';

  @override
  String get routinesSuggestFinanceWeeklyRationale => '每周留出一段时间回顾财务状况。';

  @override
  String get routinesSuggestHealthFallbackHeadline => '试试 07:30';

  @override
  String get routinesSuggestHealthFallbackRationale => '选择适合每天安排的固定时间。';

  @override
  String get routinesSuggestFinanceFallbackHeadline => '考虑每周回顾一次';

  @override
  String get routinesSuggestFinanceFallbackRationale => '试着安排每周固定回顾，并按需调整。';

  @override
  String get routinesSuggestEducationFallbackHeadline => '09:00——上午专注窗口';

  @override
  String get routinesSuggestEducationFallbackRationale => '选择符合你日程的学习时间。';

  @override
  String get financeMerchantLabel => '商家';

  @override
  String get lifeJournalTemplatesSub => '感恩、斯多葛、晨间书写';

  @override
  String get brainInsightsRecordedData => '已记录数据';

  @override
  String get nightThemeSystem => '跟随系统';

  @override
  String get nightThemeLight => '浅色';

  @override
  String get nightThemeDark => '深色';

  @override
  String get nightThemeHelp => '跟随系统将使用设备的外观设置。';

  @override
  String get ageGateTitle => '开始之前';

  @override
  String get ageGateIntro => '请告诉我们你的出生年份和月份。我们只保存这次核对的结果，绝不保存你的出生日期。';

  @override
  String get ageGateYearLabel => '出生年份';

  @override
  String get ageGateMonthLabel => '出生月份';

  @override
  String get ageGateContinue => '继续';

  @override
  String get ageGateLockedTitle => 'LifeOS 目前不适用于你';

  @override
  String get ageGateLockedBody =>
      '感谢你的坦诚。LifeOS 面向成年人，所以我们无法为你打开应用。此设备上的任何内容都没有被删除，你可以随时导出自己的数据。';

  @override
  String get ageGateExportData => '导出我的数据';

  @override
  String get health => '健康';

  @override
  String get finance => '财务';

  @override
  String get education => '学习';

  @override
  String get life => '生活';

  @override
  String get profile => '个人资料';

  @override
  String get steps => '步数';

  @override
  String get sleep => '睡眠';

  @override
  String get heartRate => '心率';

  @override
  String get weight => '体重';

  @override
  String get budget => '预算';

  @override
  String get goals => '目标';

  @override
  String get journal => '日记';

  @override
  String get vehicle => '车辆';

  @override
  String get today => '今天';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get add => '添加';

  @override
  String get search => '搜索';

  @override
  String get loading => '加载中…';

  @override
  String get error => '错误';

  @override
  String get success => '成功';

  @override
  String get retry => '重试';

  @override
  String get version => '版本';

  @override
  String get calories => '热量';

  @override
  String get protein => '蛋白质';

  @override
  String get carbs => '碳水化合物';

  @override
  String get fat => '脂肪';

  @override
  String get fiber => '膳食纤维';

  @override
  String get water => '饮水';

  @override
  String get medicalDisclaimerTitle => '医疗免责声明';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS 是帮助你记录个人健康指标的工具，不用于诊断、治疗或提供医疗建议。应用中的数据和洞察不能替代合格医疗专业人员的意见。\n\n请勿仅根据 LifeOS 数据作出健康决定。在调整任何药物、治疗或开始新的健康计划之前，请咨询持有执业资格的医疗服务人员。\n\n遇到紧急情况时，请立即拨打当地急救电话。\n\n使用 LifeOS 即表示你接受本免责声明。';

  @override
  String get medicalDisclaimerAcceptCheckbox => '我已阅读并接受本免责声明';

  @override
  String get medicalDisclaimerAcceptButton => '继续';

  @override
  String get medicalDisclaimerCloseButton => '关闭';

  @override
  String get close => '关闭';

  @override
  String get restorePurchases => '恢复';

  @override
  String get restoreCompleted =>
      '已请求恢复购买。购买验证完成后，将显示相应访问权限。如果没有变化，请检查你在商店中使用的账户。';

  @override
  String get subscriptionActivated => '你的订阅现已生效。';

  @override
  String get addVehicle => '添加车辆';

  @override
  String get invalidNumber => '请输入有效数字';

  @override
  String get biologicalAge => '生物年龄';

  @override
  String get brainTopBarLabel => '大脑';

  @override
  String get brainCrossPatternsHero => '跨领域关联。';

  @override
  String get appFailureDetailsLabel => '详情';

  @override
  String get brainAskSectionLabel => '询问大脑';

  @override
  String get brainAskHelper => '根据你自己的生活数据提问，例如：“睡得最好的那些天，我都做了些什么？”';

  @override
  String get brainAskThinking => '大脑正在思考…';

  @override
  String get brainAskButton => '询问大脑';

  @override
  String get brainDisclaimerShort => '建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainInsightsEmpty =>
      '尚未发现模式。分析至少需要 14 天有重叠记录的数据，例如同一天的心情和睡眠。即使数据充足，也不保证一定能发现模式。';

  @override
  String get brainInsightsEmptyCta => '从模板开始';

  @override
  String get brainInsightActionCta => '将其设为例行事项';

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
    return '发现了 $_temp0 个关联，其中 $_temp1 个为强信号。你想查看哪一个？';
  }

  @override
  String brainFilterAll(Object count) {
    return '全部 · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return '强信号 · $count';
  }

  @override
  String get brainNoStrongInFilter => '此筛选条件下没有强模式。';

  @override
  String get brainCorrelationFootnote =>
      '模式表示相关性。强度 ≥ 0.85 为强信号，0.60–0.85 为可能相关；至少需要 14 个共同记录日。这不意味着因果关系，只表示变化趋势相伴。';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '“$a”升高时，“$b”也往往升高。';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '“$a”升高时，“$b”往往下降。';
  }

  @override
  String get brainVerdictStrong => '强';

  @override
  String get brainVerdictCandidate => '可能相关';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '基于 $_temp0 个共同记录日测量（r = $r）。';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return '时间范围：$start – $end';
  }

  @override
  String get brainInsightNotCausation => '这是相关性，而非因果关系——是值得观察的信号，不是诊断。';

  @override
  String get brainInsightConfHigh => '置信度高';

  @override
  String get brainInsightConfMedium => '置信度中';

  @override
  String get brainInsightConfLow => '置信度低';

  @override
  String get brainInsightConfUncertain => '不确定';

  @override
  String get periodSummaryTitle => '周期摘要';

  @override
  String get periodSummaryComputedNote => '根据你的记录在此设备上计算。';

  @override
  String get periodSummaryWeek => '本周';

  @override
  String get periodSummaryMonth => '本月';

  @override
  String get periodSummaryWeekSoFar => '本周截至目前，与上周同一时段相比。';

  @override
  String get periodSummaryMonthSoFar => '本月截至目前，与上月同一时段相比。';

  @override
  String get periodSummaryEmpty => '此周期内该领域暂无记录。';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 天',
      one: '共 1 天',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return '平均 $mean（最低 $min，最高 $max）';
  }

  @override
  String periodSummarySingleValue(String value) {
    return '仅一个值：$value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录标记为未发生，按 0 计算',
      one: '1 条记录标记为未发生，按 0 计算',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => '本周期无记录';

  @override
  String periodSummaryPrevious(String records) {
    return '上一周期：$records';
  }

  @override
  String get periodSummaryNoPrevious => '上一周期没有记录，因此无法比较。';

  @override
  String periodSummaryMeanChange(String delta) {
    return '平均值变化：$delta';
  }

  @override
  String get periodSummaryMeanSame => '平均值不变';

  @override
  String get periodSummaryMeanTooLittle => '数值太少，无法比较平均值。';

  @override
  String get periodSummaryMeanNotComparable => '无法比较平均值。';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '来源：$_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 条记录未列出',
      one: '另有 1 条记录未列出',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => '未发生';

  @override
  String get periodSummaryHiddenNote => '在记忆设置中已关闭类别的领域不会显示在这里。';

  @override
  String get periodSummaryNearZero => '接近 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0天数据';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '数据不足（$_temp0天）——不作关系判断';
  }

  @override
  String get brainInsightConfNotCausationShort => '是关联，不是原因';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return '“$a”较高的第二天，“$b”往往也较高。';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return '“$a”较高的第二天，“$b”往往较低。';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r 的 95% 区间：$low 至 $high。';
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
    return '“$a”较高的日子（n=$highDays）：“$b”平均 $highMean · 较低的日子（n=$lowDays）：$lowMean。';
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
    return '“$a”较高的日子之后（n=$highDays）：次日“$b”平均 $highMean · 较低的日子之后（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '“$a”较高的那天过去 $_temp0 天后，“$b”往往也较高。';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '“$a”较高的那天过去 $_temp0 天后，“$b”往往较低。';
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
    return '“$a”较高的日子之后（n=$highDays）：$_temp0天后“$b”平均 $highMean · 较低的日子之后（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '“$a” × “$b”：共同记录的天数还不够——还需要：$days。';
  }

  @override
  String get appLockTitle => 'LifeOS 已锁定';

  @override
  String get appLockSubtitle => '解锁后继续。';

  @override
  String get appLockUnlock => '解锁';

  @override
  String get appLockReason => '解锁 LifeOS 以查看你的数据';

  @override
  String get appLockUnavailable => '请设置面容 ID、触控 ID、指纹或设备密码以使用应用锁。';

  @override
  String get appLockSettingTitle => '应用锁';

  @override
  String get appLockSettingSub => '打开 LifeOS 时要求面容 ID、指纹或设备密码。';

  @override
  String get brainStreakForgivenessNote =>
      '漏掉一天不会破坏习惯——研究表明，偶尔跳过一次不会让你前功尽弃。从上次停下的地方继续即可。';

  @override
  String get reengageChannelName => '温和问候';

  @override
  String get reengageChannelDesc => '偶尔温柔地邀请你回顾数字分身学到了什么，绝不催促。';

  @override
  String get earlyWindowTitle => '第二周——最容易遇到挑战的转折点';

  @override
  String get earlyWindowBody =>
      '习惯形成平均约需 66 天，而第 2–3 周往往最容易中断。漏掉一天并不会推翻之前的努力，继续迈出小步就足够了。';

  @override
  String get reengageTitle => '安静的一周——没关系';

  @override
  String get reengageBody => '花两分钟看看数字分身了解到了什么，无需记录任何内容。';

  @override
  String get routinesTodayCompleteAction => '完成';

  @override
  String get routinesSkipToday => '今天主动跳过';

  @override
  String get routinesSkipTodaySub => '不会影响连续记录或习惯强度——这是选择，不是遗漏。';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '今天已跳过 $name，连续记录不受影响。';
  }

  @override
  String get todayFreshStartKicker => '全新开始';

  @override
  String get todayFreshStartWeek => '新的一周——适合从一件小事开始。';

  @override
  String get todayFreshStartMonth => '新的一月——适合从一件小事开始。';

  @override
  String get todayFreshStartCta => '浏览计划';

  @override
  String get todayFreshStartDismiss => '今天不了';

  @override
  String get routinesStrengthLabel => '习惯强度';

  @override
  String get routinesStrengthHint => '最近几天权重更高，漏掉一次会使强度下降，但不会归零。';

  @override
  String get settingsRowYourDataTitle => '关于你的数据';

  @override
  String get settingsRowYourDataSub => '存在哪里、AI 能看到什么、哪些内容会同步';

  @override
  String get yourDataTitle => '你的数据';

  @override
  String get yourDataHero => '本地记录，手动记录可离线使用。';

  @override
  String get yourDataWhereTitle => '数据存储位置';

  @override
  String get yourDataWhereBody =>
      'LifeOS 将记录保存在此设备上。开启云端同步后，受支持的测量记录也会发送到你的账户。存储保护取决于平台和存储类型。';

  @override
  String get yourDataAiTitle => 'AI 能看到什么';

  @override
  String get yourDataAiBody =>
      '在线 AI 仅接收每次请求中单独确认页面所显示的文本，必要时包括本地参考日期。确认页面会注明服务提供商和模型。已保存的历史记录、照片和音频不会自动附加。无需 AI，也可离线手动记录。';

  @override
  String get yourDataSyncTitle => '同步哪些内容——仅在你开启后';

  @override
  String get yourDataSyncBody =>
      '在你为已登录账户开启之前，云端同步保持关闭。同步涵盖受支持的测量及记录，并非所有领域的完整备份。开启同步或外部数据源前，请先查看隐私详情。';

  @override
  String get yourDataProofTitle => '亲自查看';

  @override
  String get yourDataProofBody =>
      '手动记录和可用的本地洞察支持离线使用。可选在线 AI 需要网络连接、可用的服务，以及你对每次请求所发送的确切文本的确认。云端同步是另一项独立选择；AI 不可用时仍可手动输入。';

  @override
  String get yourDataYoursTitle => '数据可由你带走';

  @override
  String get yourDataBackupCta => '备份你的数据';

  @override
  String get yourDataPolicyCta => '隐私政策';

  @override
  String get todayCaptureHint => '输入示例：“咖啡 45，饮水 500，睡了 8 小时”';

  @override
  String get todayCaptureVoiceStart => '说说你的一天';

  @override
  String get todayCaptureVoiceStop => '停止并插入文字';

  @override
  String get todayCaptureVoiceUnavailable => '此设备或语言不支持语音输入。你可以改为输入文字。';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已保存 $_temp0 条记录';
  }

  @override
  String get captureSheetTitle => '以下是我理解的内容';

  @override
  String get captureSheetUnknown => '未能理解，不会保存';

  @override
  String get captureSheetUnknownLabel => '未能理解';

  @override
  String get captureSheetLowConfidence => '请核对';

  @override
  String get captureSheetEdit => '更正数值';

  @override
  String get captureSheetEditInvalid => '此数值不适用于该记录类型。';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '添加 $_temp0 条记录';
  }

  @override
  String get captureSheetCancel => '取消';

  @override
  String get captureTypeExpense => '支出';

  @override
  String get captureTypeIncome => '收入';

  @override
  String get captureTypeWater => '饮水';

  @override
  String get captureTypeSleep => '睡眠';

  @override
  String get captureTypeCaffeine => '咖啡因';

  @override
  String get captureTypeWorkout => '运动';

  @override
  String get captureTypeSteps => '步数';

  @override
  String get captureTypeMood => '心情';

  @override
  String get captureTypeBill => '账单';

  @override
  String get captureTypeAppointment => '预约';

  @override
  String get captureTypeWarranty => '保修';

  @override
  String get captureTypeReceipt => '收据';

  @override
  String get captureSheetDateNeeded => '需要日期';

  @override
  String get captureTwinTitle => '看起来是重复记录';

  @override
  String get captureTwinBody => '你已保存了非常相似的记录。仍要添加吗？';

  @override
  String get captureTwinAdd => '仍然添加';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count 条已保存，已跳过';
  }

  @override
  String get financeDueTitle => '当前到期';

  @override
  String get financeDueConfirm => '记录此项';

  @override
  String get financeDueSkip => '跳过';

  @override
  String financeDueLoggedSnack(Object title) {
    return '已记录 $title';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / 年';
  }

  @override
  String get financeSubsDueBadge => '当前到期';

  @override
  String get financeSubKindSubscription => '订阅';

  @override
  String get financeSubKindBill => '账单';

  @override
  String get financeSubKindRent => '房租';

  @override
  String get financeSubKindSalary => '工资';

  @override
  String get financeSubsFieldNextCharge => '下次到期日（可选）';

  @override
  String get financeBudgetMethodFlat => '自由设置';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => '零基预算';

  @override
  String financeBudgetUnassigned(Object amount) {
    return '未分配：$amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return '超额分配：$amount';
  }

  @override
  String get financeBudgetAllAssigned => '每一笔金额都有用途。';

  @override
  String get financeBudgetNoIncomeNote => '本月尚无收入记录，无法推导目标，也不会凭空生成。';

  @override
  String get financeBudgetApply503020 => '根据实际收入应用';

  @override
  String get financeBudget503020Applied => '已根据本月实际收入设置 3 个预算信封';

  @override
  String get financeBudgetCatNeeds => '必需开支';

  @override
  String get financeBudgetCatWants => '可选开支';

  @override
  String get financeBudgetCatSavings => '储蓄';

  @override
  String get financeReflectTitle => '每周反思';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return '本周支出 $amount，其中 $category 最多。';
  }

  @override
  String get financeReflectQuestion => '哪些支出让你觉得值得，哪些只是习惯？不作评判，只是留意。';

  @override
  String get financeReflectCta => '写一条笔记';

  @override
  String get financeReflectJournalTitle => '每周财务反思';

  @override
  String get financeReflectSaved => '已保存到日记';

  @override
  String get financeDueNotifTitle => '有一项周期收支已到期';

  @override
  String get financeDueNotifBody => '请在财务页面确认或跳过，未经你确认不会记录。';

  @override
  String get financeReflectNotifTitle => '两分钟财务反思';

  @override
  String get financeReflectNotifBody => '一周即将结束，简单回顾资金去向。';

  @override
  String get brainInsightHideWrong => '不正确 · 隐藏';

  @override
  String get brainMiniChartInsufficient => '数据不足';

  @override
  String get brainAskFieldHint => '向你的大脑提问…';

  @override
  String get brainAnswerNeedsModel => 'AI 暂不可用。你保存的数据和本地模式仍然可用。';

  @override
  String get brainAnswerRoleTag => '大脑';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '基于 $_temp0 个知识单元，仅使用你的数据。';
  }

  @override
  String get brainSettingsTopBar => '大脑设置';

  @override
  String get brainSettingsSubtitle => '管理大脑可用性、本地存储及隐私选项。';

  @override
  String get brainSettingsPrivacySection => '🔒 隐私';

  @override
  String get brainSettingsPreparing => '准备中…';

  @override
  String get brainSettingsCycleSection => '🩸 经期 / 月经周期跟踪';

  @override
  String get brainSettingsCycleDesc =>
      '所有数据均保留在你的设备上。开启后，今天页面会显示周期卡片；周期阶段信息也会与心情、睡眠一起用于洞察。';

  @override
  String get brainSettingsOpenCycleTracking => '开启周期跟踪';

  @override
  String get brainSettingsCycleCardOpened => '已在今天页面启用周期卡片。';

  @override
  String get brainSettingsStatsSection => '📊 大脑统计';

  @override
  String get brainSettingsReportDesc => '发现 AI 给出的内容有误或不恰当？可以标记，你的报告仅保存在此设备上。';

  @override
  String get aiReportTitle => '报告 AI 回应';

  @override
  String get aiReportSubtitle =>
      '标记不准确或不当的 AI 回答。报告会保存在此设备上；你也可以自己通过邮件发送给支持团队。';

  @override
  String get aiReportReasonInaccurate => '不准确';

  @override
  String get aiReportReasonInappropriate => '不恰当';

  @override
  String get aiReportReasonUnhelpful => '没有帮助';

  @override
  String get aiReportReasonOther => '其他';

  @override
  String get aiReportNoteHint => '添加详情（可选）';

  @override
  String get aiReportSubmit => '保存报告';

  @override
  String get aiReportSaved => '谢谢，报告已保存在此设备上。';

  @override
  String get brainSettingsResetSection => '🗑 重置大脑';

  @override
  String get brainSettingsResetDesc => '永久删除大脑中的全部知识单元。此操作无法撤销，请谨慎操作。';

  @override
  String get brainSettingsResetting => '重置中…';

  @override
  String get brainSettingsResetButton => '重置大脑';

  @override
  String get brainSettingsDisclaimerPlain =>
      '你的大脑数据保留在此设备上；在线 AI 只会收到你每次批准的文本。建议仅供参考，不构成医疗或投资建议。';

  @override
  String get brainSettingsDisclaimer => '大脑建议基于应用内可用的信息，仅供参考，不构成诊断或投资建议。';

  @override
  String get brainSettingsPrivacyCard =>
      '大脑记录保存在此设备上。此处显示存储状态，包括记录为临时数据时的警告。可选在线 AI 仅发送你为每次请求确认的文本；云端同步和外部数据源是独立选项。';

  @override
  String get brainStorageFallbackWarning =>
      '无法在此设备上打开加密的大脑数据库，因此大脑正在临时内存中运行：本次会话写入的任何内容均不会保存，关闭应用后将丢失。重启应用通常可以解决此问题。';

  @override
  String get brainSettingsModelLabel => '模型';

  @override
  String get brainSettingsTierLabel => '级别';

  @override
  String get brainSettingsStatusLabel => '状态';

  @override
  String get brainSettingsStatusLoaded => '已加载';

  @override
  String get brainSettingsCapabilitiesLabel => '功能';

  @override
  String get brainTierBasic => '基础版（仅文本）';

  @override
  String get brainTierStandard => '标准版（文本 + RAG）';

  @override
  String get brainTierFull => '完整版（多模态）';

  @override
  String get brainTierNone => '无';

  @override
  String get brainCapabilityGenerate => '文本生成';

  @override
  String get brainCapabilityEmbed => '语义搜索';

  @override
  String get brainCapabilityFunctionCall => '结构化提取';

  @override
  String get brainCapabilityTranscribe => '语音转文字';

  @override
  String get brainCapabilityVision => '图像理解';

  @override
  String get brainSettingsCellCountEmpty =>
      '大脑中尚无知识单元。可通过“大脑初始化”添加基础信息，或用“Z-Report”整理一天的记录。';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '你的大脑中有 $_temp0 个知识单元。';
  }

  @override
  String get brainSettingsDownloadFailed =>
      '无法加载模型。请检查设备可用内存。新的模型下载需要网络连接、下载授权及已验证的 Hugging Face 凭据。你可以重试。';

  @override
  String get brainSettingsResetDone => '你的大脑已重置。';

  @override
  String get brainSettingsResetDialogBody =>
      '大脑中的全部知识单元，包括健康资料、目标、已处理的日常记录及提取出的模式，都将被永久删除。';

  @override
  String get brainSettingsResetIrreversible => '此操作无法撤销。';

  @override
  String get brainSettingsCancel => '取消';

  @override
  String get brainSetupTopBar => '大脑初始化';

  @override
  String get brainSetupTitle => '为大脑添加基础信息';

  @override
  String get brainSetupSubtitle =>
      '你提供的信息保留在自己的设备上，用于构建个人大脑，不会自动附加到在线 AI 请求中——可选 AI 每次只发送你确认的文本。你可以自行决定分享多少，所有项目均为可选项。';

  @override
  String get privacyHook3 =>
      '可选在线 AI 需要网络连接，以及你对每次请求所发送的确切文本的确认。确认页面会注明服务提供商和模型。无需 AI，也可手动记录。';

  @override
  String get brainSetupHealthSection => '🩺 健康资料';

  @override
  String get brainSetupHealthDesc => '帮助大脑在提出建议时注意安全；你添加的是背景信息，而非诊断。';

  @override
  String get brainSetupDiseasesLabel => '健康状况';

  @override
  String get brainSetupDiseasesHint => '例如：2 型糖尿病';

  @override
  String get brainSetupAllergiesLabel => '过敏';

  @override
  String get brainSetupAllergiesHint => '例如：花生、花粉';

  @override
  String get brainSetupMedicationsLabel => '药物';

  @override
  String get brainSetupMedicationsHint => '例如：二甲双胍';

  @override
  String get brainSetupSupplementsLabel => '补充剂';

  @override
  String get brainSetupSupplementsHint => '例如：维生素 D、omega-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 现在的我';

  @override
  String get brainSetupCurrentSelfHint => '你会如何描述现在的自己？';

  @override
  String get brainSetupDreamSelfSection => '✨ 理想中的我';

  @override
  String get brainSetupDreamSelfHint => '你希望成为怎样的人？';

  @override
  String get brainSetupGoalsSection => '🎯 目标';

  @override
  String get brainSetupGoalsDesc => '可以是具体的，也可以是抽象的。';

  @override
  String get brainSetupGoalsLabel => '你的目标';

  @override
  String get brainSetupGoalsHint => '跑马拉松 / 减少屏幕使用时间…';

  @override
  String get brainSetupSeeding => '正在构建大脑…';

  @override
  String get brainSetupBuildButton => '构建我的大脑';

  @override
  String get brainSetupSkipButton => '暂时跳过';

  @override
  String get brainSetupNeedAtLeastOne => '请至少添加一项信息来构建大脑，例如健康状况、目标或“现在的我”。';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已用 $_temp0 项信息构建你的大脑。';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已用 $_temp0 项信息构建你的大脑。现在可以仅根据你自己的数据来理解你的日常记录。';
  }

  @override
  String get brainSetupResultEmpty => '未找到可添加到大脑的信息。如有需要，请填写字段后重试。';

  @override
  String get brainSetupResultRoleTag => '大脑 · 已构建';

  @override
  String get brainSetupDisclaimer => '你提供的信息保留在设备上。建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainSetupAddButton => '添加';

  @override
  String get brainZReportMicFailed =>
      '无法启动麦克风，录音未开始，也未采集任何内容。请检查麦克风权限，或直接在下方输入今天的情况。';

  @override
  String get brainZReportMicDenied =>
      '麦克风权限被拒绝，录音未开始。要允许，请打开设置，进入此应用的权限并开启麦克风——或直接在下方输入你的一天。';

  @override
  String get brainZReportMicOpenSettings => '打开设置';

  @override
  String get brainZReportPhotoPrompt =>
      '描述照片中的食物和饮品，并估计份量。请用一句简短的话回答。不确定时请明确说明，不要猜测。';

  @override
  String get brainZReportPhotosPartlyAnalyzed => '部分照片无法分析，已被排除。处理前请检查上方文本。';

  @override
  String get brainZReportPhotosNotAnalyzed => '照片未被分析：照片分析目前不可用。照片内容未加入今天的报告。';

  @override
  String get brainZReportAbsentValue => '没有发生';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => '将一天的记录整理到大脑中';

  @override
  String get brainZReportSubtitle =>
      '晚上用几句话描述你的一天。大脑仅从你自己的数据中学习，数据保留在设备上。如果你使用在线 AI 处理，只会发送你批准的文本。';

  @override
  String get brainZReportVoiceSection => '🎙 语音报告';

  @override
  String get brainZReportVoiceDesc =>
      '开始录音，讲述你的一天，然后停止。转写完成后，你可以编辑下方文本，也可以自行输入。';

  @override
  String get brainZReportFoodSection => '🍽 餐食照片';

  @override
  String get brainZReportFoodDesc => '拍下餐食，AI 就绪后会自动分析每张照片中的食物类型及份量。';

  @override
  String get brainZReportTakePhoto => '拍照';

  @override
  String get brainZReportPickGallery => '从相册选择';

  @override
  String get brainZReportAutoAnalyzed => 'AI 就绪后自动分析。';

  @override
  String get brainZReportProcessSection => '📝 整理这一天';

  @override
  String get brainZReportProcessing => '大脑正在处理…';

  @override
  String get brainZReportEmptyNote => '请先用几句话描述你的一天，或添加餐食照片，然后再处理。';

  @override
  String get brainZReportNoMetrics => '尚未从此报告中提取到可衡量的数据。';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已将 $_temp0 项测量数据整理到大脑中。这一天已纳入跨领域模式分析。';
  }

  @override
  String get brainZReportResultRoleTag => '大脑 · 已处理';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '以下指标等待确认，可能存在重复计数：$metrics。';
  }

  @override
  String get brainZReportTranscriptHint =>
      '你今天做了什么？例如：“我喝了 2 升水，走了 8,000 步，晚上散步 30 分钟…”';

  @override
  String get brainZReportTranscribing => '转写中…';

  @override
  String get brainZReportStopRecording => '停止录音';

  @override
  String get brainZReportStartRecording => '开始录音';

  @override
  String get brainZReportRecordingPulse => '录音中';

  @override
  String get brainZReportDisclaimer => '建议仅供参考，不构成诊断或投资建议。';

  @override
  String get brainCycleOptInQuestion => '想跟踪经期或月经周期吗？';

  @override
  String get brainCycleOptInPrivacy => '数据完全保留在你的设备上，不会离开设备。你可以随时关闭此功能并删除全部数据。';

  @override
  String get brainCycleOptInYes => '是，开始设置';

  @override
  String get brainCycleOptInNo => '否';

  @override
  String get brainCycleOptInSkip => '暂时跳过';

  @override
  String get brainCycleSetupTitle => '周期设置';

  @override
  String get brainCycleAvgLength => '平均周期长度';

  @override
  String get brainCycleLastPeriodStart => '上次月经开始日期';

  @override
  String get brainCycleRegularityLabel => '规律性';

  @override
  String get brainCycleStatusOptional => '状态（可选）';

  @override
  String get brainCycleClear => '清除';

  @override
  String get brainCycleSaving => '保存中…';

  @override
  String get brainCycleSave => '保存';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0 天';
  }

  @override
  String get brainCycleChange => '更改';

  @override
  String get brainCycleTodaysPhase => '今天所处阶段';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return '最近一次检查 · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => '项数值';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return '参考范围 $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => '此数值';

  @override
  String get saglikDetayStringsConsultTag => '请咨询医生';

  @override
  String get saglikDetayStringsRecoveryToday => '恢复 · 今天';

  @override
  String get saglikDetayStringsFactors => '影响因素';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      '有睡眠、心率变异性或心率数据后，恢复情况会显示在这里。';

  @override
  String get saglikDetayStringsStressDailyEmpty => '还没有压力记录。';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => '分析 · 最新';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '$perf 项表现 · $def 项营养与代谢';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => '条洞察';

  @override
  String get saglikDetayStringsSeverityAlert => '警示';

  @override
  String get saglikDetayStringsSeverityWarning => '注意';

  @override
  String get saglikDetayStringsSeverityNudge => '建议';

  @override
  String get saglikDetayStringsSeverityInfo => '信息';

  @override
  String get saglikDetayStringsProgramTrainingTab => '训练';

  @override
  String get saglikDetayStringsProgramNutritionTab => '营养';

  @override
  String get saglikDetayStringsProgramMedsTab => '药物';

  @override
  String get saglikDetayStringsProgramRoutineTab => '例行事项';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      '此页面显示你已保存的计划。通过聊天修改计划的功能即将推出。';

  @override
  String get saglikDetayStringsProgramActive => '进行中';

  @override
  String get saglikDetayStringsProgramPaused => '已暂停';

  @override
  String get brainCycleEdit => '编辑';

  @override
  String get brainCycleLengthRow => '周期长度';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天';
  }

  @override
  String get brainCycleStatusRow => '状态';

  @override
  String get brainCycleRegularityRegular => '规律';

  @override
  String get brainCycleRegularityIrregular => '不规律';

  @override
  String get brainCycleStatusPregnancy => '怀孕';

  @override
  String get brainCycleStatusBreastfeeding => '哺乳期';

  @override
  String get brainCycleStatusBirthControl => '避孕';

  @override
  String get brainCycleStatusPerimenopause => '围绝经期';

  @override
  String get brainCycleSyncAction => '从健康数据更新';

  @override
  String get brainCycleSyncDialogTitle => '更新周期起始日期？';

  @override
  String brainCycleSyncDialogBody(String date) {
    return '健康数据显示上次月经开始日期为 $date。是否将周期起始日期更新为这一天？';
  }

  @override
  String get brainCycleSyncDialogConfirm => '更新';

  @override
  String get brainCycleSyncDialogCancel => '取消';

  @override
  String get brainCycleSyncNoData => '健康数据中未找到月经记录。';

  @override
  String get brainCycleSyncDenied => '权限被拒绝。请在健康设置中允许访问，以便同步。';

  @override
  String get brainCycleSyncPrivacyNote =>
      '直接读取 Apple Health / Health Connect，数据不会离开你的设备。';

  @override
  String get brainMoodErrorRead => '暂时无法读取。你的数据安全地保存在设备上。';

  @override
  String get brainMoodRetry => '再试一次';

  @override
  String get brainMoodTodayLabel => '今天';

  @override
  String get brainMoodEditLink => '编辑';

  @override
  String get brainMoodRow => '你的心情';

  @override
  String get brainEnergyRow => '精力';

  @override
  String get brainMoodFormTitle => '你今天感觉如何？';

  @override
  String get brainMoodLabel => '心情';

  @override
  String get brainMoodFactorsLabel => '影响因素';

  @override
  String get brainMoodFactorsHide => '隐藏';

  @override
  String get brainMoodFactorsAdd => '添加';

  @override
  String get brainMoodSaving => '保存中…';

  @override
  String get brainMoodSave => '保存';

  @override
  String get brainMoodHistoryDisconnected => '无法连接。你的数据安全地保存在设备上。';

  @override
  String get brainMoodHistoryEmpty => '尚无心情记录，来添加第一条吧。';

  @override
  String get brainMoodHistoryLast30 => '最近 30 天';

  @override
  String get brainMoodHistorySubtitle => '逐日查看心情，数值越高表示心情越好。';

  @override
  String get brainMoodHistoryRecentEntries => '最近记录';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · 精力 $energy/5';
  }

  @override
  String get brainStreakCurrent => '当前连续记录';

  @override
  String get brainStreakLongest => '最长连续记录';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '重新开始吧，你的最佳纪录是 $_temp0 天 💪';
  }

  @override
  String get brainStreakOneDay => '1 天';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天';
  }

  @override
  String get brainStreakFreezeActive => '冻结保护已生效，连续记录受到保护';

  @override
  String get brainStreakHeatmapEmpty => '尚无数据。完成第一天的记录吧。';

  @override
  String get brainStreakLegendCompleted => '已完成';

  @override
  String get brainStreakLegendSkipped => '已跳过';

  @override
  String get brainStreakLegendMissed => '未完成';

  @override
  String get brainStreakBadgeDay => '天';

  @override
  String get brainDomainAddAction => '+ 添加';

  @override
  String get brainDomainTodayLabel => '今天';

  @override
  String get brainDomainDailySummaryEmpty => '今天尚无摘要，会随着一天的记录逐步补充。';

  @override
  String get educationAreaTitle => '领域 · 学习';

  @override
  String get educationPillToday => '今天';

  @override
  String get educationPillCourses => '课程';

  @override
  String get educationPillBooks => '书籍';

  @override
  String get educationCoursesEmpty => '你尚未添加课程。';

  @override
  String get educationBooksEmpty => '你尚未添加书籍。';

  @override
  String get lifeDailySummaryTitle => '每日摘要';

  @override
  String get domainContentEmptyDefault => '尚无数据，添加第一条记录吧。';

  @override
  String get healthRoleCoach => '教练';

  @override
  String get brainMetricWater => '饮水';

  @override
  String get brainMetricSleep => '睡眠';

  @override
  String get brainMetricSteps => '步数';

  @override
  String get brainMetricMood => '心情';

  @override
  String get brainMetricWorkout => '锻炼';

  @override
  String get brainMetricWeight => '体重';

  @override
  String get brainMetricCaffeine => '咖啡因';

  @override
  String get brainMetricScreenTime => '屏幕使用时间';

  @override
  String get brainMetricMeditation => '冥想';

  @override
  String get brainMetricReading => '阅读';

  @override
  String get brainMetricGratitude => '感恩';

  @override
  String get brainMetricEnergy => '精力';

  @override
  String get brainMetricCyclePhase => '周期阶段';

  @override
  String get brainMetricCalories => '卡路里';

  @override
  String get brainMetricAnxiety => '焦虑';

  @override
  String get brainMetricHeight => '身高';

  @override
  String get brainMetricSpending => '支出';

  @override
  String get mcpApproveUnnamed =>
      '部分记录不会被共享：无法确定它们是由你自己输入的，或者本应用在你的语言中没有它们的名称。';

  @override
  String get educationPillPomodoro => '番茄钟';

  @override
  String get educationPillPlan => '计划';

  @override
  String get educationPillReview => '回顾';

  @override
  String get educationAddTaskTemplateChip => '添加任务 / 模板';

  @override
  String get educationHubSheetTitle => '学习 · 添加任务 / 模板';

  @override
  String get educationHubSheetSubtitle => '快速添加任务、使用现成模板，或打开高级工具。';

  @override
  String get educationSectionQuickAdd => '快速添加';

  @override
  String get educationHubNewTaskTitle => '新任务';

  @override
  String get educationHubNewTaskSub => '添加课程、书籍或作业';

  @override
  String get educationHubNewBookTitle => '新书籍';

  @override
  String get educationHubNewBookSub => '加入阅读清单';

  @override
  String get educationSectionStudyTemplates => '学习模板';

  @override
  String get educationHubPomodoroVariantsTitle => '番茄钟变体';

  @override
  String get educationHubPomodoroVariantsSub => '经典 25/5、52/17、90 分钟 · 5 种变体';

  @override
  String get educationHubStudyTechniquesTitle => '学习方法';

  @override
  String get educationHubStudyTechniquesSub => '间隔重复、主动回忆、费曼学习法';

  @override
  String get educationSectionAdvancedTools => '高级工具';

  @override
  String get educationHubWeeklyPlanningTitle => '每周规划';

  @override
  String get educationHubWeeklyPlanningSub => '按课程设置每周学习目标';

  @override
  String get educationHubWeeklyReviewTitle => '每周回顾';

  @override
  String get educationHubWeeklyReviewSub => '将已记录的学习时间与每周计划进行比较';

  @override
  String get educationHubRoutineTemplatesTitle => '例行事项模板';

  @override
  String get educationHubRoutineTemplatesSub => '晨间学习时段';

  @override
  String get educationHubHistoryTitle => '历史记录';

  @override
  String get educationHubHistorySub => '已记录的学习历史';

  @override
  String get educationHeroThisWeek => '本周';

  @override
  String get educationHeroStudyLabel => '已学习';

  @override
  String get educationPomodoroAppBar => '学习 · 番茄钟';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '第 $session 次专注，还剩 $_temp0 分钟。';
  }

  @override
  String get educationPomodoroFocusMode => '专注模式';

  @override
  String get educationPomodoroShortBreak => '短休息';

  @override
  String get educationPomodoroLongBreak => '长休息';

  @override
  String get educationPomodoroPause => '暂停';

  @override
  String get educationPomodoroResume => '继续';

  @override
  String get educationPomodoroBreak => '休息';

  @override
  String get educationPomodoroReset => '重置';

  @override
  String get educationPomodoroTodaySessions => '今天的学习记录';

  @override
  String get educationPomodoroTodayTotalFocus => '今天的学习时间';

  @override
  String get educationHistoryAppBar => '学习 · 历史记录';

  @override
  String get educationHistoryStudyHistory => '学习历史';

  @override
  String get educationHistorySubtitle => '查看持续性与最近几周的情况。';

  @override
  String get educationHistoryEmpty => '尚未记录学习时间。完成的番茄钟及你手动添加的学习记录，将构成这里的历史。';

  @override
  String get educationHistoryRecentWeeks => '最近几周';

  @override
  String get educationHistoryThisWeek => '本周';

  @override
  String get educationHistoryLastWeek => '上周';

  @override
  String get educationHistoryTwoWeeksAgo => '两周前';

  @override
  String get educationHistoryThreeWeeksAgo => '三周前';

  @override
  String get educationHistoryConsistencyHeatmap => '持续性热力图';

  @override
  String get educationHistoryLast90Days => '最近 90 天';

  @override
  String get educationRoutineEditorAppBar => '学习 · 编辑日程';

  @override
  String get educationRoutineEditorNoBlocks => '这一天没有安排时段';

  @override
  String get educationRoutineEditorAddBlock => '添加时段';

  @override
  String get educationRoutineEditorNewBlock => '新时段';

  @override
  String get educationRoutineEditorAddStudyBlock => '添加学习时段';

  @override
  String get educationRoutineEditorTitleHint => '标题（例如：晨间学习）';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return '开始：$time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return '结束：$time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => '科目（可选）';

  @override
  String get educationTaskDetailTitleFallback => '任务';

  @override
  String get educationTaskDetailNotFound => '未找到任务。';

  @override
  String get educationTaskDetailNoEstimate => '无预估时间';

  @override
  String get educationTaskDetailCompleted => '已完成';

  @override
  String get educationTaskDetailInProgress => '进行中';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '今天已学习 $minutes min';
  }

  @override
  String get educationTaskDetailProgress => '进度';

  @override
  String get educationTaskDetailAddSession => '添加学习时段记录';

  @override
  String get educationTaskDetailMinutesHint => '分钟';

  @override
  String get educationTaskDetailAddSessionButton => '添加记录';

  @override
  String get educationTaskDetailMarkCompleted => '标记为已完成';

  @override
  String get educationTaskDetailTaskCompleted => '任务已完成';

  @override
  String get educationTaskDetailTodayActivity => '今天的活动';

  @override
  String get saglikStringsSleepDetail => '睡眠详情';

  @override
  String get saglikStringsWeek => '周';

  @override
  String get saglikStringsMonth => '月';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '近 $_temp0 晚 · 平均';
  }

  @override
  String get saglikStringsSleepBest => '最佳';

  @override
  String get saglikStringsSleepShortest => '最短';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '近 $_temp0 晚';
  }

  @override
  String get saglikStringsSleepTarget7 => '目标 7 小时';

  @override
  String get saglikStringsLastNight => '昨晚';

  @override
  String get saglikStringsSleepTotal => '睡眠时长';

  @override
  String get saglikStringsSleepInBed => '在床时间';

  @override
  String get saglikStringsSleepScore => '睡眠评分';

  @override
  String get saglikStringsSleepScoreHow =>
      '根据你睡了多久，以及在已知时，躺在床上的时间里有多少在睡觉。每一晚单独计算。';

  @override
  String get saglikStringsSleepAwake => '清醒';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return '最近记录 · $month/$day';
  }

  @override
  String get saglikStringsSleepEfficiency => '睡眠效率';

  @override
  String get saglikStringsSleepEmpty => '还没有睡眠记录。你可以在聊天中告诉我。';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return '此期间你的平均睡眠比目标低 $pct%。';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return '$_temp0 个已记录夜晚的平均值达到或高于你的目标。';
  }

  @override
  String get saglikStringsHourUnit => '小时';

  @override
  String get saglikStringsMinUnit => '分钟';

  @override
  String get saglikStringsNoData => '暂无数据。';

  @override
  String get saglikStringsStressFactors => '影响因素';

  @override
  String get saglikStringsStressNoInputsNote => '分数仅使用来自你设备和记录的数据；缺失的因素按默认值计算。';

  @override
  String get saglikStringsMedsTaken => '已服用';

  @override
  String get saglikStringsMedsPending => '待服用';

  @override
  String get saglikStringsMedsEmpty => '今天没有药物或补剂计划。';

  @override
  String get saglikStringsMealsEmpty => '今天没有饮食计划。';

  @override
  String get saglikStringsWaterToday => '饮水 · 今天';

  @override
  String get saglikStringsWaterEmpty => '今天还没有饮水记录。';

  @override
  String get saglikStringsWaterLogs => '今天的记录';

  @override
  String saglikStringsWaterGoal(int ml) {
    return '目标 $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => '今天是休息日。';

  @override
  String get saglikStringsProgramToday => '今天的计划';

  @override
  String get saglikStringsCardioEmpty => '今天没有有氧运动计划。';

  @override
  String get saglikStringsStretchEmpty => '今天没有拉伸计划。';

  @override
  String get saglikStringsDone => '完成';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · 已学习 $minutes min';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '已保存 $minutes min · $percent%';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '学习 · 测量';

  @override
  String get educationTrackerDetailNotFound => '未找到测量。';

  @override
  String get educationTrackerDetailCurrentProgress => '当前进度';

  @override
  String get educationTrackerDetailThisWeek => '本周';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '距离目标还差 $_temp0 分钟';
  }

  @override
  String get educationTrackerDetailOnPlan => '符合计划';

  @override
  String get educationTrackerDetailGoals => '目标';

  @override
  String get educationTrackerDetailWeeklyGoal => '每周目标';

  @override
  String get educationTrackerDetailMonthlyGoal => '每月目标';

  @override
  String get educationTrackerDetailDeadline => '截止日期';

  @override
  String get educationTrackerDetailHealthScore => '测量健康评分';

  @override
  String educationTrackerDetailScore(Object score) {
    return '评分：$score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• 一切看起来都很不错！';

  @override
  String get educationTrackerDetailHealthLockedScore => '评分：85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 持续记录中…';

  @override
  String get educationTrackerDetailForecast => '长期预测';

  @override
  String get educationTrackerDetailForecastLocked =>
      '按当前进度（平均每周 140 min），你将完成年度目标的约 78%。';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '自适应目标建议';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '你本周的目标完成得很出色（$percent%）！要提高 10% 吗？';
  }

  @override
  String get educationTrackerDetailApply => '应用';

  @override
  String get educationTrackerDetailAddToTomorrow => '加入明天的计划（+30 min）';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '加入每周计划包';

  @override
  String get educationWeeklyReviewAppBar => '学习 · 每周回顾';

  @override
  String get educationWeeklyReviewExporting => '正在导出报告…';

  @override
  String get educationWeeklyReviewThisWeek => '本周';

  @override
  String get educationWeeklyReviewSubtitle => '查看你的每周表现。';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '每周表现';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '已学习 $hours';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '本周你完成了 $score% 的目标。';
  }

  @override
  String get educationWeeklyReviewBySubject => '按科目';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI 教练 · 下周';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => '自动调整目标';

  @override
  String get educationAnalyticsAppBar => '学习 · 分析';

  @override
  String get educationAnalyticsSubtitle => '你的 30 天概览。';

  @override
  String get educationAnalyticsKpiTotalHours => '总小时数';

  @override
  String get educationAnalyticsKpiActiveDays => '活跃天数';

  @override
  String get educationAnalyticsKpiStreak => '连续记录';

  @override
  String get educationAnalyticsKpiFocusPercent => '专注 %';

  @override
  String get educationAnalyticsDailyHours => '最近 30 天 · 每日小时数';

  @override
  String get educationAnalyticsLegendLow => '低';

  @override
  String get educationAnalyticsLegendHigh => '高';

  @override
  String get educationAnalyticsLegendToday => '今天';

  @override
  String get educationAnalyticsFocusByHour => '各时段专注强度';

  @override
  String get educationAnalyticsSubjectDistribution => '科目分布';

  @override
  String get educationAnalyticsFootnote =>
      '专注百分比会考虑番茄钟期间的中断和手机使用情况。各时段强度基于滚动 90 天的数据。';

  @override
  String get educationWeeklyPlanAppBar => '学习 · 每周计划';

  @override
  String get educationWeeklyPlanGoalLabel => '每周目标';

  @override
  String get educationWeeklyPlanSetGoal => '设置你的目标。';

  @override
  String get educationWeeklyPlanTotalHours => '每周总小时数';

  @override
  String get educationWeeklyPlanAllocate => '分配时间';

  @override
  String get educationWeeklyPlanDistribute => '将目标小时数分配到活跃课程中。';

  @override
  String get educationWeeklyPlanNoCourses => '没有可用于规划的课程。';

  @override
  String get educationWeeklyPlanSave => '保存每周计划';

  @override
  String get educationWeeklyPlanSaved => '计划已保存！';

  @override
  String get financePillToday => '今天';

  @override
  String get financePillPortfolio => '投资组合';

  @override
  String get financePillBudget => '预算';

  @override
  String get financePillGoals => '目标';

  @override
  String get financePillSubscriptions => '订阅';

  @override
  String get financePillNews => '新闻';

  @override
  String get financeTopBarHome => '领域 · 财务';

  @override
  String get financeTopBarPortfolio => '财务 · 投资组合';

  @override
  String get financeTopBarBudget => '财务 · 预算';

  @override
  String get financeTopBarGoals => '财务 · 目标';

  @override
  String get financeTopBarNews => '财务 · 新闻';

  @override
  String get financeTopBarNewEntry => '财务 · 新交易';

  @override
  String get financeRoleTagFinance => '财务';

  @override
  String get financeRoleTagPlanner => '规划助手';

  @override
  String get financeRoleTagGuide => '指南';

  @override
  String get financeRoleTagCommentator => '分析师';

  @override
  String get financeAddTransactionTemplateChip => '添加交易 / 模板';

  @override
  String get financeHubSheetTitle => '财务 · 添加交易 / 模板';

  @override
  String get financeHubSheetSubtitle => '快速记录交易、使用现成财务模板，或进入管理页面。';

  @override
  String get financeSectionQuickTransaction => '快速交易';

  @override
  String get financeHubQuickEntryTitle => '快速交易录入';

  @override
  String get financeHubQuickEntrySub => '收入、支出、转账，一张表单完成';

  @override
  String get financeSectionFinanceTemplates => '财务模板';

  @override
  String get financeHubBudgetSystemsTitle => '预算体系';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20、零基预算、信封法 · 4 种体系';

  @override
  String get financeHubInvestmentStrategiesTitle => '投资策略';

  @override
  String get financeHubInvestmentStrategiesSub => 'DCA、三基金、60/40、全天候、FIRE';

  @override
  String get financeHubDebtPlansTitle => '还债计划';

  @override
  String get financeHubDebtPlansSub => '雪球法、雪崩法、债务整合';

  @override
  String get financeSectionManagement => '管理';

  @override
  String get financeHubPortfolioMgmtTitle => '投资组合管理';

  @override
  String get financeHubPortfolioMgmtSub => '资产配置';

  @override
  String get financeHubBudgetSub => '分类限额';

  @override
  String get financeHubGoalsSub => '应急储备、住房、旅行';

  @override
  String get financeHubSubscriptionsSub => '查看活跃与闲置订阅';

  @override
  String get financeHubNewsSub => '市场与投资组合';

  @override
  String get financeHubRulesTitle => '自动分类规则';

  @override
  String get financeHubRulesSub => '商家 → 分类';

  @override
  String get financeHeroNetWorthLabel => '净资产';

  @override
  String get financeEntryAddIncomeTitle => '添加收入';

  @override
  String get financeEntryAddExpenseTitle => '添加支出';

  @override
  String get financeEntryAddSavingsTitle => '添加储蓄';

  @override
  String get financeEntryDefaultTitle => '财务';

  @override
  String get financeEntryNounIncome => '收入';

  @override
  String get financeEntryNounExpense => '支出';

  @override
  String get financeEntryNounSavings => '储蓄';

  @override
  String get financeEntryNounRecord => '记录';

  @override
  String get financeEntryTodaysTotal => '今天的总额';

  @override
  String get financeEntryAmountLabel => '金额';

  @override
  String get financeEntryCategoryLabel => '分类';

  @override
  String get financeEntryTargetInvestmentLabel => '目标投资';

  @override
  String get financeEntryNoteHint => '备注（可选）';

  @override
  String financeEntrySaveButton(Object noun) {
    return '保存$noun';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '今天的$noun记录';
  }

  @override
  String get financeEntryInvalidAmountSnack => '请输入有效金额';

  @override
  String get financeQuickSaveButton => '保存交易';

  @override
  String get financeQuickSegmentExpense => '支出';

  @override
  String get financeQuickSegmentIncome => '收入';

  @override
  String get financeQuickSegmentTransfer => '转账';

  @override
  String get financeQuickFieldDescription => '描述';

  @override
  String get financeQuickFieldDate => '日期';

  @override
  String get financeQuickFieldAccount => '账户';

  @override
  String get financeQuickFieldTag => '标签';

  @override
  String get financeQuickAddTagPlaceholder => '+ 添加标签';

  @override
  String get financeQuickCategoryLabel => '分类';

  @override
  String get financeCategoryGroceries => '日用杂货';

  @override
  String get financeCategoryFood => '食物';

  @override
  String get financeCategoryTransport => '交通';

  @override
  String get financeCategoryBills => '账单';

  @override
  String get financeCategoryHealth => '健康';

  @override
  String get financeCategoryEntertainment => '娱乐';

  @override
  String get financeCategoryEducation => '学习';

  @override
  String get financeCategoryOther => '其他';

  @override
  String get financeQuickAiCategorized => '已将其标记为“日用杂货”分类。';

  @override
  String get financeQuickAiCategorizedDetail =>
      '位置 + 金额 + 时间 → 匹配到 Migros 杂货消费模式。如有误，请在下方更改。';

  @override
  String get financeBudgetSectionCategories => '分类';

  @override
  String get financeBudgetSectionFixedExpenses => '固定支出（自动）';

  @override
  String get financeRulesBackLabel => '财务';

  @override
  String get financeRulesNewRuleLink => '+ 新规则';

  @override
  String get financeRulesHeroTitle => '自动分类\n规则。';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return '自动分类规则 · $count 条生效';
  }

  @override
  String get financeRulesHeroSubtitle => '“收到交易时，将依次检查这些规则，并采用首个匹配的分类。”';

  @override
  String get financeRulesStatActive => '生效规则';

  @override
  String get financeRulesStatTotal => '规则总数';

  @override
  String get financeRulesStatAccuracy => '准确率';

  @override
  String financeRulesDeletedSnack(Object name) {
    return '已删除规则“$name”';
  }

  @override
  String get financeRulesFooterNote => '规则按顺序执行，首个匹配项优先。新交易会自动分类，你随时可以手动更改分类。';

  @override
  String get financeRulesDismissDelete => '删除';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '优先级 $priority';
  }

  @override
  String get financeRulesEmptyState => '“尚无规则。添加一条规则，让之后的交易自动分类。”';

  @override
  String get financeRulesCreateFirstButton => '+ 创建第一条规则';

  @override
  String get financeRulesEditorTitle => '新规则。';

  @override
  String get financeRulesEditorSubtitle => '“填写条件，选择目标分类。我会在第一笔交易中测试它。”';

  @override
  String get financeRulesEditorIfLabel => '如果';

  @override
  String get financeRulesFieldDescription => '描述';

  @override
  String get financeRulesFieldAmount => '金额';

  @override
  String get financeRulesFieldAccount => '账户';

  @override
  String get financeRulesContainsLabel => '包含';

  @override
  String get financeRulesValueHint => 'Starbucks、咖啡店';

  @override
  String get financeRulesAssignCategoryLabel => '指定分类';

  @override
  String get financeRulesCategoryHint => '咖啡馆';

  @override
  String get financeRulesApplyNote =>
      '“从现在起，添加符合此规则的交易时，系统会自动分类。已有交易将保留原来的分类。”';

  @override
  String get financeRulesCancelButton => '取消';

  @override
  String get financeRulesSaveButton => '保存规则';

  @override
  String get financeGoalsSectionActive => '进行中的目标';

  @override
  String get financeGoalsSectionCompleted => '已完成';

  @override
  String get financeGoalsHeaderLabel => '目标总体进度';

  @override
  String get financeNewsSectionMarketSummary => '市场摘要';

  @override
  String get financeNewsHeroTitle => '今日要闻。';

  @override
  String get financeNewsEmptyState => '暂无新闻。';

  @override
  String get financeNewsSentimentPositive => '看涨';

  @override
  String get financeNewsSentimentNegative => '看跌';

  @override
  String get financeNewsSentimentNeutral => '中性';

  @override
  String get financePortfolioSectionAllocation => '配置';

  @override
  String get financePortfolioSectionHoldings => '持仓';

  @override
  String get financePortfolioSectionMonthlySummary => '月度摘要';

  @override
  String get financePortfolioNetWorthLabel => '净资产';

  @override
  String get financePortfolioLast30Days => '最近 30 天';

  @override
  String get financeSubsBackLabel => '财务';

  @override
  String get financeSubsAddButton => '+ 添加订阅';

  @override
  String get financeSubsCancelBothLink => '取消两项 →';

  @override
  String get financeSubsFooterNote => '使用情况根据你保存的银行对账单及打开应用的频率计算。';

  @override
  String get financeSubsUnusedBadge => '未使用';

  @override
  String get healthTopBarLabel => '领域 · 健康';

  @override
  String get healthPillToday => '今天';

  @override
  String get healthPillTraining => '训练';

  @override
  String get healthPillNutrition => '营养';

  @override
  String get healthPillSleep => '睡眠';

  @override
  String get healthPillStress => '压力';

  @override
  String get healthPillMedication => '用药';

  @override
  String get healthPillMeasurement => '测量';

  @override
  String get healthPillBloodwork => '血液检查';

  @override
  String get healthAddRoutineLog => '添加例行事项 / 记录';

  @override
  String get healthStressNowLevel => '当前压力水平';

  @override
  String get healthStressCalm => '平静';

  @override
  String get healthStressVeryHigh => '很高';

  @override
  String get healthStressSaveNow => '立即记录';

  @override
  String get healthLast24Hours => '最近 24 小时';

  @override
  String get healthStressLevelLabel => '压力水平';

  @override
  String healthStressSavedSnack(Object level) {
    return '已保存压力值 $level/10';
  }

  @override
  String get healthNewMeasurement => '新测量';

  @override
  String get healthMeasurementType => '测量类型';

  @override
  String get healthMeasureWeight => '体重（kg）';

  @override
  String get healthMeasureBodyFat => '体脂（%）';

  @override
  String get healthMeasureWaist => '腰围（cm）';

  @override
  String get healthMeasureHip => '臀围（cm）';

  @override
  String get healthMeasureChest => '胸围（cm）';

  @override
  String get healthMeasureArm => '臂围（cm）';

  @override
  String get healthValueLabel => '数值';

  @override
  String get healthValueHintExample => '例如：75.5';

  @override
  String get healthSaveButton => '保存';

  @override
  String get healthRecentMeasurements => '最近测量';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '已保存 $type：$value';
  }

  @override
  String get healthHubSheetTitle => '健康 · 添加例行事项 / 记录';

  @override
  String get healthHubSheetSubtitle => '选择快速记录、现成模板或管理中心。';

  @override
  String get healthQuickLog => '快速记录';

  @override
  String get healthAddActivity => '添加活动';

  @override
  String get healthAddActivitySub => '训练、餐食、测量，一张表单完成';

  @override
  String get healthReadyTemplates => '现成模板';

  @override
  String get healthWorkoutPrograms => '训练计划';

  @override
  String get healthWorkoutProgramsSub => 'StrongLifts、PPL、Couch to 5K · 8 个计划';

  @override
  String get healthNutritionPlans => '营养计划';

  @override
  String get healthNutritionPlansSub => '地中海、生酮、间歇性禁食、减脂/增肌 · 9 个计划';

  @override
  String get healthHubMedsTitle => '药物';

  @override
  String get healthHubMedsSub => '记录服用了什么以及何时服用';

  @override
  String get healthHubStretchTitle => '拉伸计划';

  @override
  String get healthHubStretchSub => '循序渐进的活动度练习';

  @override
  String get healthSupplementStacks => '补充剂组合';

  @override
  String get healthSupplementStacksSub => '早晨、晚间、训练前 · 8 种组合';

  @override
  String get healthManagement => '管理';

  @override
  String get healthTrainingManagementMenu => '训练管理';

  @override
  String get healthTrainingManagementMenuSub => '计划、组数、进度';

  @override
  String get healthNutritionManagementMenu => '营养管理';

  @override
  String get healthNutritionManagementMenuSub => '宏量营养素目标、餐食模板';

  @override
  String get healthMedsSupplementMenu => '药物与补充剂';

  @override
  String get healthMedsSupplementMenuSub => '当前方案';

  @override
  String get healthRoutinesMenu => '例行事项';

  @override
  String get healthRoutinesMenuSub => '晨间 / 晚间方案';

  @override
  String get healthTimelineMenu => '健康时间线';

  @override
  String get healthTimelineMenuSub => '事件、里程碑';

  @override
  String get healthRecoveryMenu => '恢复分析';

  @override
  String get healthRecoveryMenuSub => 'HRV、睡眠、压力负荷';

  @override
  String get healthStressAnalyticsMenu => '压力分析';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX、频率';

  @override
  String get healthIntegrationsMenu => '健康集成';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub => '相关性、表现与营养不足洞察';

  @override
  String get healthBiologyMenu => '生理与生命体征';

  @override
  String get healthBiologyMenuSub => '生命体征趋势、血液与营养指标组';

  @override
  String get healthBodyMenu => '身体围度';

  @override
  String get healthBodyMenuSub => '腰围、臀围、胸围与臂围';

  @override
  String get healthBloodworkMenu => '血液检查';

  @override
  String get healthBloodworkMenuSub => '指标、参考范围与趋势';

  @override
  String get healthWellnessScoreMenu => '健康状态评分';

  @override
  String get healthWellnessScoreMenuSub => '每日准备状态与各领域分项';

  @override
  String get healthReadinessLabel => '准备状态';

  @override
  String get healthStringsHealthTitle => '健康';

  @override
  String get healthStringsHealthReadiness => '准备状态 · 今天';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return '可信度 $pct%';
  }

  @override
  String get healthStringsHealthNoScore => '暂无分数。随着数据积累会自动计算。';

  @override
  String get healthStringsAreaTraining => '训练';

  @override
  String get healthStringsAreaTrainingSub => '训练课程与身体成分';

  @override
  String get healthStringsAreaNutrition => '营养';

  @override
  String get healthStringsAreaNutritionSub => '饮食与宏量营养素';

  @override
  String get healthStringsAreaHydration => '饮水';

  @override
  String get healthStringsAreaHydrationSub => '今日饮水与目标';

  @override
  String get healthStringsAreaSleep => '睡眠';

  @override
  String get healthStringsAreaSleepSub => '时长与规律';

  @override
  String get healthStringsAreaMeds => '药物';

  @override
  String get healthStringsAreaMedsSub => '今天的安排';

  @override
  String get healthStringsAreaBiology => '生理与生命体征';

  @override
  String get healthStringsAreaBiologySub => '心率、血压、血氧';

  @override
  String get healthStringsAreaBloodwork => '血液检查';

  @override
  String get healthStringsAreaBloodworkSub => '指标与检查套餐';

  @override
  String get healthStringsAreaBody => '身体测量';

  @override
  String get healthStringsAreaBodySub => '体重、体脂、围度';

  @override
  String get healthStringsAreaStress => '压力与心理';

  @override
  String get healthStringsAreaStressSub => '压力水平与呼吸';

  @override
  String get healthStringsAreaChronic => '慢性病管理';

  @override
  String get healthStringsAreaChronicSub => '药物、测量与检查集中在一处';

  @override
  String get healthStringsAreaTimeline => '时间线';

  @override
  String get healthStringsAreaTimelineSub => '健康事件的时间流';

  @override
  String get healthStringsAreaHealthAnalytics => '健康分析';

  @override
  String get healthStringsAreaHealthAnalyticsSub => '趋势与详细分析';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 次训练';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '$n 种使用中';
  }

  @override
  String get healthStringsLoading => '加载中';

  @override
  String get healthStringsLoadError => '无法加载数据。';

  @override
  String get healthStringsSeeAll => '全部测量';

  @override
  String get healthStringsBloodworkLink => '血液检查';

  @override
  String get healthMetricMovement => '活动';

  @override
  String get healthBiologyVitalsHeader => '生理与生命体征';

  @override
  String get healthVitalTrendsTitle => '生命体征趋势与指标组。';

  @override
  String get healthVitalTrendsHeader => '生命体征趋势';

  @override
  String get healthBloodPanelHeader => '血液指标组';

  @override
  String get healthLastBloodPanel => '最近一次血液检查';

  @override
  String get healthNutrientPanelHeader => '营养指标组';

  @override
  String get healthRecordsHeader => '健康记录';

  @override
  String get healthAllergies => '过敏';

  @override
  String get healthNotRecorded => '未记录';

  @override
  String get healthVitalHeartRate => '心率';

  @override
  String get healthVitalBloodOxygen => '血氧';

  @override
  String get healthVitalBodyTemp => '体温';

  @override
  String get healthVitalBloodGlucose => '血糖';

  @override
  String get healthBodyTopBarLabel => '健康 · 身体';

  @override
  String get healthBodyTrackingTitle => '身体跟踪。';

  @override
  String get healthWeightTrend90d => '体重趋势 · 90 天';

  @override
  String get healthLast5Measurements => '最近 5 次测量';

  @override
  String get healthNewMeasurementButton => '+ 新测量';

  @override
  String get healthFromSmartScale => '从智能体重秤获取';

  @override
  String get healthNutritionTopBarLabel => '健康 · 营养';

  @override
  String get healthDailyNutritionHeader => '每日营养';

  @override
  String get healthTodaysBalanceTitle => '今天的平衡。';

  @override
  String get healthMealTimelineHeader => '餐食时间线';

  @override
  String get healthLowProteinWarning => '蛋白质摄入偏低，可以考虑补充蛋白奶昔。';

  @override
  String get healthMacroCalories => '热量';

  @override
  String get healthMacroProtein => '蛋白质';

  @override
  String get healthMacroCarbs => '碳水';

  @override
  String get healthMacroFat => '脂肪';

  @override
  String get healthTrainingTopBarLabel => '健康 · 训练';

  @override
  String get healthFitnessBodyHeader => '体能与身体';

  @override
  String get healthTrainingFormTitle => '训练与体能。';

  @override
  String get healthWeeklyProgressHeader => '每周进度';

  @override
  String get healthSparklineSoon => '迷你趋势图（即将推出）';

  @override
  String get healthTrainingProgramHeader => '训练计划';

  @override
  String get healthNoPlan => '暂无计划';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '活动 $_temp0 分钟';
  }

  @override
  String get healthBodyCompositionHeader => '身体成分';

  @override
  String get healthNoDataYet => '暂无数据。';

  @override
  String get healthStatWeight => '体重';

  @override
  String get healthStatFat => '脂肪';

  @override
  String get healthStatMuscle => '肌肉';

  @override
  String get healthWellnessTopBarLabel => '健康 · 健康状态评分';

  @override
  String get healthWellnessScoreTitle => '健康状态评分';

  @override
  String get healthDailyReadinessSubtitle => '每日准备状态';

  @override
  String get healthTotalWellness => '总体健康状态';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '可信度较低（$percent%）。部分数据缺失，例如睡眠、HRV 或活动数据。';
  }

  @override
  String get healthDomainDistribution => '领域分项';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '最近 7 天 · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return '可信度 $percent%';
  }

  @override
  String get healthScoreLoadError => '暂时无法计算评分。';

  @override
  String get healthDimFitness => '体能';

  @override
  String get healthDimStrength => '力量';

  @override
  String get healthDimSleep => '睡眠';

  @override
  String get healthDimNutrition => '营养';

  @override
  String get healthDimStress => '压力';

  @override
  String get healthDimCardio => '心血管代谢';

  @override
  String get healthHowTitle => '此评分如何计算';

  @override
  String get healthHowShrinkage =>
      '每个领域的可信度由已记录的数据量决定。低可信度领域的得分会向中性值 70 收缩，并降低其权重，避免少量数据造成虚高评分。';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return '权重 $weight% · 可信度 $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim：未纳入，数据尚不足';
  }

  @override
  String healthHowStrain(Object delta) {
    return '系统负荷调整：$delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return '恢复平衡调整：$delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0 个领域中有 $active 个数据充足 · 平均可信度 $percent%';
  }

  @override
  String get healthFactors => '影响因素';

  @override
  String get healthSuggestion => '建议';

  @override
  String get healthMedicalDisclaimer => '仅供参考，不构成医疗建议。';

  @override
  String get healthMedTopBarLabel => '健康 · 用药';

  @override
  String get healthMedSupplementHeader => '药物与补充剂';

  @override
  String get healthTodaysScheduleTitle => '今天的安排。';

  @override
  String get healthTodaysScheduleHeader => '今天的安排';

  @override
  String get healthNoMedsToday => '今天没有用药安排。';

  @override
  String get healthInteractionWarning => '相互作用警告';

  @override
  String get healthInteractionWarningBody => '镁与抗生素若在 2 小时内服用，可能发生相互作用。';

  @override
  String get healthSupplementStackHeader => '补充剂组合';

  @override
  String get healthVitalsTopBarLabel => '健康 · 生命体征';

  @override
  String get healthVitalSignalsTitle => '生命体征。';

  @override
  String get healthBloodworkTopBarLabel => '健康 · 生理 · 血液检查';

  @override
  String get healthAllMarkersTitle => '全部指标。';

  @override
  String get healthAddPanelButton => '+ 添加指标组';

  @override
  String get healthDownloadPdf => '下载为 PDF';

  @override
  String get healthShareWithDoctor => '与医生分享';

  @override
  String get healthBloodworkFooterHelp =>
      '拖放检查报告 PDF 或拍照，AI 会自动提取指标。参考范围会按各实验室进行标准化。';

  @override
  String get healthMarkerLabel => '指标';

  @override
  String get healthNoteOptionalHint => '备注（可选）';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '已保存 $marker';
  }

  @override
  String get healthMarkerSearchHint => '搜索指标…';

  @override
  String get healthMarkerNotFound => '未找到指标';

  @override
  String get healthEnterNewValue => '输入新数值';

  @override
  String get healthReferenceRange => '参考范围';

  @override
  String get bloodTrendTitle => '趋势';

  @override
  String get bloodTrendSingle => '至少需要两次检查才能查看趋势，下次检查后将在此显示曲线。';

  @override
  String get bloodTrendLatest => '最新';

  @override
  String get bloodTrendPrevious => '上一次';

  @override
  String get bloodTrendRising => '上升';

  @override
  String get bloodTrendFalling => '下降';

  @override
  String get bloodTrendStable => '稳定';

  @override
  String get bloodConsultPersistent => '最近两次检查中，此数值均超出参考范围。可以考虑咨询医疗专业人员。';

  @override
  String get bloodConsultSevere => '此数值明显超出参考范围。可以考虑咨询医疗专业人员。';

  @override
  String get bloodConsultDisclaimer => 'LifeOS 不作诊断，这只是你本人数据的摘要。有关决定请与你的医生讨论。';

  @override
  String get healthTrainingManagementTitle => '训练管理';

  @override
  String get healthAddProgram => '添加计划';

  @override
  String get healthMedsManagementTitle => '药物与补充剂';

  @override
  String get healthNutritionLabTitle => '营养实验室';

  @override
  String get healthRoutinesManagementTitle => '每日与每周例行事项';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 问卷';

  @override
  String get healthTimelineScreenTitle => '健康时间线';

  @override
  String get healthConnectScreenTitle => '健康集成';

  @override
  String get healthAnalyticsScreenTitle => '健康分析';

  @override
  String homeTopBarAreas(Object date) {
    return '5 个领域 · $date';
  }

  @override
  String get homeDomainHealth => '健康';

  @override
  String get homeDomainFinance => '财务';

  @override
  String get homeDomainEducation => '学习';

  @override
  String get homeDomainLife => '生活';

  @override
  String get homeDomainVehicle => '车辆';

  @override
  String homeVehicleWithName(Object name) {
    return '车辆 · $name';
  }

  @override
  String get homeVehicleNoneAdded => '尚未添加车辆';

  @override
  String homeVehicleService(Object date) {
    return '保养 $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '睡眠 ${hours}h';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '连续 $_temp0 天';
  }

  @override
  String get healthStringsTrainingSessions => '最近的训练';

  @override
  String get healthStringsTrainingEmpty => '还没有训练记录。';

  @override
  String get healthStringsBodyComposition => '身体成分';

  @override
  String get healthStringsBodyEmpty => '暂无身体数据。';

  @override
  String get healthStringsNutritionToday => '今日平衡';

  @override
  String get healthStringsNutritionEmpty => '今天没有饮食记录。';

  @override
  String get healthStringsMeals => '饮食';

  @override
  String get healthStringsCalories => '热量';

  @override
  String get healthStringsProtein => '蛋白质';

  @override
  String get healthStringsCarbs => '碳水化合物';

  @override
  String get healthStringsFat => '脂肪';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return '目标 $target kcal';
  }

  @override
  String get healthStringsVitals => '生命体征';

  @override
  String get healthStringsVitalsEmpty => '还没有生命体征记录。';

  @override
  String get healthStringsMedsToday => '今天的安排';

  @override
  String get healthStringsMedsEmpty => '今天没有药物。';

  @override
  String get healthStringsTaken => '已服用';

  @override
  String get healthStringsPending => '待服用';

  @override
  String get healthStringsSupplementStack => '补剂清单';

  @override
  String get healthStringsChronicTitle => '慢性病管理';

  @override
  String get healthStringsChronicIntro => '你的定期用药、测量和检查追踪，集中在一个页面。';

  @override
  String get healthStringsBodyTitle => '身体测量';

  @override
  String get healthStringsBodyRecords => '记录';

  @override
  String get healthStringsBodyNone => '还没有测量记录。';

  @override
  String get healthStringsScoreTitle => '健康分数';

  @override
  String get healthStringsComponents => '组成部分';

  @override
  String get healthStringsHowTitle => '分数如何计算';

  @override
  String get healthStringsLowConfidence => '可信度较低；分数基于不完整的数据。';

  @override
  String get healthStringsPssBody =>
      '你在聊天中回答 PSS-10：我会逐个提出 10 个问题，最后把总分展示给你确认。要开始，请在聊天中输入“我们来做 PSS-10”。这不是诊断或医学解读。';

  @override
  String get healthStringsPssSafety =>
      '如果你感到不堪重负或不安全，请在聊天中告诉我们，我们会显示求助选项。紧急情况下，请拨打当地紧急电话。';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '今天 $minutes min';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$completed/$_temp0 项任务';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '目标一致度 $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个习惯',
      one: '1 个习惯',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => '领域 · 生活';

  @override
  String get lifeTopBarHabits => '生活 · 习惯';

  @override
  String get lifeTopBarQuarterlyPlan => '生活 · 季度计划';

  @override
  String get lifeTopBarGoals => '生活 · 目标';

  @override
  String get lifeTopBarCharacter => '生活 · 性格';

  @override
  String get lifeTopBarMeditation => '生活 · 冥想';

  @override
  String get lifeTopBarBreathing => '生活 · 呼吸';

  @override
  String get lifeTopBarVision => '生活 · 愿景';

  @override
  String get lifeTopBarLifestyle => '生活 · 生活方式';

  @override
  String get lifeTopBarFreedom => '生活 · 财务自由模拟器';

  @override
  String get lifeTopBarGratitude => '生活 · 感恩';

  @override
  String get lifeCenterScreenTitle => '生活中心';

  @override
  String get lifePillToday => '今天';

  @override
  String get lifePillGoals => '目标';

  @override
  String get lifePillAlignment => '目标一致度';

  @override
  String get lifePillCharacter => '性格';

  @override
  String get lifePillVision => '愿景';

  @override
  String get lifeRoleTagPsychologist => '心理学家';

  @override
  String get lifeAddLife => '添加生活事项';

  @override
  String get lifeHeroAlignmentThisMonth => '本月目标一致度';

  @override
  String get lifeTodayAlignmentQuestion => '今天你的行动与你的价值观有多一致？';

  @override
  String get lifeTodayHabits => '今天的习惯';

  @override
  String get lifeTodayJournal => '今天的日记';

  @override
  String get lifeHabitsLoading => '正在加载习惯…';

  @override
  String get lifeNoHabitsYet => '尚无习惯。';

  @override
  String get lifeAddHabit => '添加习惯';

  @override
  String get lifeGoalsLoading => '正在加载目标…';

  @override
  String get lifeNoActiveQuarterlyPlan => '暂无进行中的季度计划。';

  @override
  String get lifeCreateQuarterlyPlanCta => '创建季度计划';

  @override
  String get lifeGoalTotal => '总计';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '$goalCount 个目标 · 平均 $average · 第 $week/12 周',
      one: '1 个目标 · 平均 $average · 第 $week/12 周',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => '本季度';

  @override
  String get lifeMonthlyAlignmentTrend => '每月目标一致度趋势';

  @override
  String get lifeTrendThisWeek => '本周';

  @override
  String get lifeTrendAverage => '平均';

  @override
  String get lifeTrendLastWeek => '上周';

  @override
  String get lifeTrendTwoWeeksAgo => '两周前';

  @override
  String get lifeTrendThreeWeeksAgo => '三周前';

  @override
  String get lifeTrendMonthly => '每月';

  @override
  String get lifeTrendRising => '上升';

  @override
  String get lifeTrendFalling => '下降';

  @override
  String get lifeTrendNotEnoughData => '数据尚不足';

  @override
  String get lifeCharacterEmptyMessage => '积累足够的日记和习惯数据后，你的性格特征会显示在这里。';

  @override
  String get lifeOpenCharacterFarm => '打开性格农场';

  @override
  String get lifeVisionEmptyMessage => '你尚未写下十年愿景。可以在这里描述生活各个领域中你期望的未来。';

  @override
  String get lifeOpenVisionNotebook => '打开愿景笔记本';

  @override
  String get lifeJournalHint => '今天有什么心事？';

  @override
  String get lifeSaveArrow => '保存 →';

  @override
  String get lifeJournalDefaultTitle => '日记';

  @override
  String get lifeJournalSaved => '日记已保存';

  @override
  String get lifeHubTitle => '生活 · 添加';

  @override
  String get lifeHubSubtitle => '目标、模板、工具，尽在同一菜单。';

  @override
  String get lifeHubSectionGoalMgmt => '目标与管理';

  @override
  String get lifeHubNewGoal => '新目标';

  @override
  String get lifeHubNewGoalSub => '创建 SMART 目标';

  @override
  String get lifeHubQuarterlyPlan => '季度计划';

  @override
  String get lifeHubQuarterlyPlanSub => '12 周 · 愿景 → 任务';

  @override
  String get lifeHubHabits => '习惯';

  @override
  String get lifeHubHabitsSub => '跟踪与进度';

  @override
  String get lifeHubLifeCenter => '生活中心';

  @override
  String get lifeHubLifeCenterSub => '记录今天对你重要的事情，用于计算目标一致度评分';

  @override
  String get todayQuickChipLifeCenter => '+ 生活中心';

  @override
  String get lifeHubLifestyle => '生活方式';

  @override
  String get lifeHubLifestyleSub => '从日记中提取的电影、剧集、书籍和游戏';

  @override
  String get lifeHubTemplates => '模板浏览器';

  @override
  String get lifeHubTemplatesSub => '涵盖各领域的现成计划';

  @override
  String get lifeHubSectionTemplates => '生活模板';

  @override
  String get lifeHubHabitFrameworks => '习惯框架';

  @override
  String get lifeHubMeditationPrograms => '冥想计划';

  @override
  String get lifeHubBreathingExercises => '呼吸练习';

  @override
  String get lifeHubGratitudeJournalTemplate => '感恩与日记';

  @override
  String get lifeHubGoalFrameworks => '目标框架';

  @override
  String get lifeHubSectionTools => '生活工具';

  @override
  String get lifeHubProjects => '项目';

  @override
  String get lifeHubProjectsSub => '本季度进行中的项目';

  @override
  String get lifeHubCharacterFarm => '性格农场';

  @override
  String get lifeHubCharacterFarmSub => '6 种特征 · 长期习惯';

  @override
  String get lifeHubVisionNotebook => '愿景笔记本';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10 年的梦想';

  @override
  String get lifeHubFreedomSimulator => '财务自由模拟器';

  @override
  String get lifeHubFreedomSimulatorSub => '被动收入与支出可支撑时长';

  @override
  String get lifeHubLifeJournal => '生活日记';

  @override
  String get lifeHubLifeJournalSub => '当下感受与每日反思';

  @override
  String get lifeHubBreathingSub => '练习页面';

  @override
  String get lifeHubGratitudeJournal => '感恩日记';

  @override
  String get lifeHubGratitudeJournalSub => '3 项 · 晚间仪式';

  @override
  String get lifeHubMeditationProgramsSub => '6 个计划 · 7–30 天';

  @override
  String get lifeHabitsTitle => '习惯';

  @override
  String get lifeHabitsEmptyTitle => '尚未添加习惯';

  @override
  String get lifeHabitsEmptyHint => '点击下方的 + 按钮开始';

  @override
  String get lifeHabitsAllDone => '太好了！所有习惯都已完成！';

  @override
  String get lifeHabitsKeepGoing => '继续加油，就快完成了！';

  @override
  String get lifeHabitChained => '已串联';

  @override
  String get lifeNewHabit => '新习惯';

  @override
  String get lifeHabitNameHint => '习惯名称…';

  @override
  String get lifeChooseIcon => '选择图标';

  @override
  String get lifeFrequency => '频率';

  @override
  String get lifeFreqDaily => '每天';

  @override
  String get lifeFreqWeekdays => '工作日';

  @override
  String get lifeFreqWeekends => '周末';

  @override
  String get lifeFreqCustom => '自定义';

  @override
  String get lifeFreqFlexible => '灵活';

  @override
  String get lifeWeeklyTargetLabel => '每周天数';

  @override
  String get lifeWeeklyTargetHint => '漏掉一天没关系，只按整周完成情况计算。';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '本周 $done/$target';
  }

  @override
  String get lifeAddHabitButton => '添加习惯';

  @override
  String get lifeQpEmptyTitle => '暂无进行中的季度计划';

  @override
  String get lifeQpEmptyBody => '创建一份 12 周计划，\n将精力投入真正重要的事情。';

  @override
  String get lifeQpCreateButton => '创建季度计划';

  @override
  String get lifeQpNotStarted => '计划尚未开始';

  @override
  String get lifeQpCompleted => '计划已完成';

  @override
  String get lifeQpVision => '愿景';

  @override
  String get lifeQpVisionPlaceholder => '点击填写季度愿景…';

  @override
  String get lifeQpAddFirstGoal => '点击 + 按钮添加第一个目标，最多可添加 4 个';

  @override
  String get lifeQpTimelineTitle => '12 周时间线';

  @override
  String get lifeQpVisionStatementTitle => '愿景陈述';

  @override
  String get lifeQpVisionHint => '你希望本季度围绕什么展开？';

  @override
  String get lifeSave => '保存';

  @override
  String get lifeNewGoalTitle => '新目标';

  @override
  String get lifeEditGoalTitle => '编辑目标';

  @override
  String get lifeGoalName => '目标名称';

  @override
  String get lifeDescriptionOptional => '描述（可选）';

  @override
  String get lifeModule => '模块';

  @override
  String get lifeTargetValue => '目标值';

  @override
  String get lifeUnit => '单位';

  @override
  String get lifeCurrentValue => '当前值';

  @override
  String get lifePriorityRange => '优先级（1-4）';

  @override
  String get lifeAdd => '添加';

  @override
  String get lifeUpdate => '更新';

  @override
  String get lifeModuleHealth => '健康';

  @override
  String get lifeModuleEducation => '学习';

  @override
  String get lifeModuleFinance => '财务';

  @override
  String get lifeModuleLife => '生活';

  @override
  String get lifeDeleteGoalTitle => '删除目标';

  @override
  String get lifeCancel => '取消';

  @override
  String get lifeDelete => '删除';

  @override
  String get lifeDeletePlanTitle => '删除计划';

  @override
  String get lifeDeletePlanConfirm => '确定要删除此季度计划吗？';

  @override
  String get lifeCenterDailyAlignment => '每日目标一致度';

  @override
  String get lifeCenterScoreEducation => '学习';

  @override
  String get lifeCenterScoreHealth => '健康';

  @override
  String get lifeCenterScoreFinance => '财务';

  @override
  String get lifeCenterScoreLifeCenter => '生活中心';

  @override
  String get lifeCenterScoreSleep => '睡眠';

  @override
  String get lifeCenterLongTermQuestion => '今天为长期目标做了些什么？';

  @override
  String get lifeCenterEntryHint => '例如：为考试学习 2 小时，投递 3 份求职申请…';

  @override
  String get lifeCenterCategory => '分类';

  @override
  String get lifeCenterAddEntry => '添加记录';

  @override
  String get lifeCenterNoEntries => '尚无记录，来回顾一下自己的进展吧。';

  @override
  String get lifeCenterEmptyEntryWarning => '写一点关于进展的内容';

  @override
  String get lifeGoalCreateTitle => '创建目标';

  @override
  String get lifeGoalCreateSubtitle => '定义 SMART 目标';

  @override
  String get lifeGoalInfoSection => '目标详情';

  @override
  String get lifeGoalFieldTitle => '标题';

  @override
  String get lifeGoalTitleHint => '你的目标名称';

  @override
  String get lifeGoalFieldDescription => '描述';

  @override
  String get lifeGoalDescriptionHint => '详细描述你的目标';

  @override
  String get lifeGoalCategory => '分类';

  @override
  String get lifeGoalCatHealth => '健康';

  @override
  String get lifeGoalCatFinance => '财务';

  @override
  String get lifeGoalCatEducation => '学习';

  @override
  String get lifeGoalCatCareer => '职业';

  @override
  String get lifeGoalCatRelationships => '人际关系';

  @override
  String get lifeGoalCatPersonalGrowth => '个人成长';

  @override
  String get lifeGoalTermType => '期限类型';

  @override
  String get lifeGoalTermShort => '短期';

  @override
  String get lifeGoalTermShortRange => '1-3 个月';

  @override
  String get lifeGoalTermMedium => '中期';

  @override
  String get lifeGoalTermMediumRange => '3-12 个月';

  @override
  String get lifeGoalTermLong => '长期';

  @override
  String get lifeGoalTermLongRange => '1-5 年';

  @override
  String get lifeGoalMeasurable => '可衡量的目标';

  @override
  String get lifeGoalTargetValue => '目标值';

  @override
  String get lifeGoalUnit => '单位';

  @override
  String get lifeGoalUnitHint => 'km、\$、本…';

  @override
  String get lifeGoalDeadline => '截止日期';

  @override
  String get lifeGoalPickDate => '选择日期…';

  @override
  String get lifeGoalMilestones => '里程碑';

  @override
  String get lifeGoalAddMilestone => '添加里程碑';

  @override
  String get lifeGoalPriority => '优先级';

  @override
  String get lifeGoalPriorityLow => '低';

  @override
  String get lifeGoalPriorityMedium => '中等';

  @override
  String get lifeGoalPriorityHigh => '高';

  @override
  String get lifeGoalPriorityCritical => '关键';

  @override
  String get lifeGoalCreateButton => '创建目标';

  @override
  String get lifeGoalActiveGoals => '进行中的目标';

  @override
  String get lifeMilestoneDialogTitle => '里程碑';

  @override
  String get lifeMilestoneNameHint => '子目标名称';

  @override
  String get lifeMilestoneDateOptional => '选择日期（可选）';

  @override
  String get lifeGoalEmptyTitleWarning => '请输入目标标题';

  @override
  String get lifeGoalCreated => '目标已创建';

  @override
  String get lifeLifestyleHubTitle => '生活方式中心';

  @override
  String get lifeLifestyleTabWatch => '观影';

  @override
  String get lifeLifestyleTabLibrary => '书库';

  @override
  String get lifeLifestyleTabPlay => '游戏';

  @override
  String get lifeLifestyleAddComingSoon => '即将推出：添加活动';

  @override
  String get lifeLifestyleEmptyWatch => '尚无电影或剧集';

  @override
  String get lifeLifestyleEmptyRead => '尚无书籍';

  @override
  String get lifeLifestyleEmptyPlay => '尚无游戏或爱好';

  @override
  String get lifeMeditationTitle => '冥想计划';

  @override
  String get lifeMeditationSubtitle => '从入门到进阶的引导练习';

  @override
  String get lifeMeditationSessions => '练习次数';

  @override
  String get lifeMeditationStart => '开始计划';

  @override
  String get lifeBreathingTitle => '呼吸计时器。';

  @override
  String get lifeBreathingPhaseInhale => '吸气';

  @override
  String get lifeBreathingPhaseHold => '屏息';

  @override
  String get lifeBreathingPhaseExhale => '呼气';

  @override
  String get lifeBreathingRhythm => '节奏';

  @override
  String get lifeBreathingPatternBox => '方形呼吸';

  @override
  String get lifeBreathingPatternCalm => '平静';

  @override
  String get lifeBreathingPatternBalance => '平衡';

  @override
  String get lifeBreathingPatternLong => '延长';

  @override
  String get lifeBreathingPause => '暂停';

  @override
  String get lifeBreathingResume => '继续';

  @override
  String get lifeCharacterTitle => '性格农场。';

  @override
  String get lifeCharacterAvgLast30d => '平均 · 最近 30 天';

  @override
  String get lifeCharacterFooter =>
      '性格评分根据日记、习惯、财务及心情数据的关联自动计算，无法手动编辑，而是随你的生活变化。';

  @override
  String get lifeFreedomTitle => '离财务自由还有多远？';

  @override
  String get lifeFreedomNetWorth => '净资产';

  @override
  String get lifeFreedomPassiveIncome => '被动收入';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ 月 · 股息 + 利息';

  @override
  String get lifeFreedomMonthlySpendLabel => '你希望每月支出的金额';

  @override
  String get lifeFreedomAssumptions => '假设条件';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '每月 DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '预期年回报率';

  @override
  String get lifeFreedomAssumptionInflation => '通胀';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '安全提取率';

  @override
  String get lifeFreedomAssumptionTargetCapital => '目标本金';

  @override
  String get lifeFreedomDisclaimer => '这只是估算，不构成投资建议。你可以通过调整假设条件来修改模型。';

  @override
  String get lifeGratitudeTitle => '今天的感恩。';

  @override
  String get lifeGratitudePrompt => '“今天值得感恩的 3 件事…”';

  @override
  String get lifeGratitudeHint1 => '第一件…';

  @override
  String get lifeGratitudeHint2 => '第二件…';

  @override
  String get lifeGratitudeHint3 => '第三件…';

  @override
  String get lifeGratitudeSkip => '跳过';

  @override
  String get lifeGratitudeSaved => '今天的感恩记录已保存。';

  @override
  String get lifeGratitudeLast7DaysPattern => '最近 7 天的模式';

  @override
  String get lifeVisionYear1 => '一年后。';

  @override
  String get lifeVisionYear3 => '三年后。';

  @override
  String get lifeVisionYear5 => '五年后。';

  @override
  String get lifeVisionYear10 => '十年后。';

  @override
  String get lifeVisionEdit => '编辑';

  @override
  String get lifeVisionChipFamily => '+ 家庭';

  @override
  String get lifeVisionChipPlace => '+ 地点';

  @override
  String get lifeVisionChipWork => '+ 工作';

  @override
  String get lifeVisionChipHabit => '+ 习惯';

  @override
  String get lifeVisionChipRelationship => '+ 关系';

  @override
  String get lifeVisionFooter => '愿景会用于你的目标和目标一致度面板。查看目标一致度 →';

  @override
  String get lifeProjectDetailHeader => '项目详情';

  @override
  String get lifeProjectStatus => '状态';

  @override
  String get lifeProjectCompleted => '已完成';

  @override
  String get lifeProjectInProgress => '进行中';

  @override
  String get lifeProjectMilestones => '里程碑';

  @override
  String get lifeProjectRequiredResources => '所需资源';

  @override
  String get miscVehicleTopBarLabel => '领域 · 车辆';

  @override
  String get miscVehicleHubChip => '+ 加油 / 保养 / 模板';

  @override
  String get miscVehiclePillToday => '今天';

  @override
  String get miscVehiclePillService => '保养';

  @override
  String get miscVehiclePillInsurance => '保险';

  @override
  String get miscVehiclePillFuel => '燃油';

  @override
  String get miscVehiclePillCost => '费用';

  @override
  String get miscVehiclePillVehicles => '车辆';

  @override
  String get miscVehicleHubSheetTitle => '车辆 · 添加';

  @override
  String get miscVehicleHubSheetSubtitle => '添加加油、保养、费用或保养模板。';

  @override
  String get miscVehicleSectionQuickAdd => '快速添加';

  @override
  String get miscVehicleQuickFuelTitle => '加油';

  @override
  String get miscVehicleQuickFuelSub => '升数、价格、加油站';

  @override
  String get miscVehicleQuickServiceTitle => '保养记录';

  @override
  String get miscVehicleQuickServiceSub => '机油、滤清器、零件';

  @override
  String get miscVehicleQuickExpenseTitle => '支出';

  @override
  String get miscVehicleQuickExpenseSub => '停车费、通行费、保险';

  @override
  String get miscVehicleSectionTemplates => '保养模板';

  @override
  String get miscVehicleTplScheduleTitle => '保养日程';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · 标准';

  @override
  String get miscVehicleTplByFuelTitle => '按燃料类型';

  @override
  String get miscVehicleTplByFuelSub => '适用于汽油、柴油、混合动力 / 电动车';

  @override
  String get miscVehicleTplSeasonalTitle => '换季准备';

  @override
  String get miscVehicleTplSeasonalSub => '冬季（10 月）· 夏季（3 月）';

  @override
  String get miscVehicleKpiConsumption => '油耗';

  @override
  String get miscVehicleKpiConsumptionSub => '最近 30 天平均';

  @override
  String get miscVehicleKpiThisMonth => '本月';

  @override
  String get miscVehicleKpiMonthly => '每月';

  @override
  String get miscVehicleKpiMonthlySub => '燃油 + 保养';

  @override
  String get miscProgramsTopBarLabel => '计划';

  @override
  String get miscProgramsHeroSubtitle => '跨越多天的安排，循序渐进地改变，比单一习惯带来更深入的变化。';

  @override
  String get miscSectionActive => '进行中';

  @override
  String get miscProgramUnknown => '未知';

  @override
  String get miscProgramsSectionLibrary => '资料库';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '第 $currentDay / $total 天';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get miscProgramCtaActive => '进行中';

  @override
  String get miscProgramStart => '开始计划';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ 你已开始“$name”计划';
  }

  @override
  String get miscProgramDetailTopBarLabel => '计划';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return '第 $currentDay 天 · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '已继续“$name”';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 第 $day 天已完成 · 新增 $_temp0 项例行事项';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ 第 $day 天已完成';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '已重新开始“$name”';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ 你已开始“$name”计划';
  }

  @override
  String get miscProgramStartButton => '开始计划';

  @override
  String get miscProgramSectionDays => '天数';

  @override
  String get miscProgramPauseButton => '暂停计划';

  @override
  String miscProgramPausedSnack(Object name) {
    return '“$name”已暂停，随时可以继续';
  }

  @override
  String get miscProgramAbandonTitle => '退出计划？';

  @override
  String miscProgramAbandonBody(Object name) {
    return '“$name”将停止。进度会保存，你可以随时重新开始。';
  }

  @override
  String get miscCancel => '取消';

  @override
  String get miscProgramAbandonConfirm => '退出';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '“$name”已停止';
  }

  @override
  String get miscProgramAbandonFooter => '退出计划';

  @override
  String miscProgramDayLabel(Object day) {
    return '第 $day 天';
  }

  @override
  String get miscProgramPausedBadge => '已暂停';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '“$name”目前已暂停。随时可以继续，从停下的那一天接着进行，不会丢失天数。';
  }

  @override
  String get miscProgramResumeButton => '继续';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '今天——第 $day 天';
  }

  @override
  String get miscProgramTodayDone => '今天已完成 ✓';

  @override
  String get miscProgramCompleteToday => '完成今天的事项';

  @override
  String get miscProgramFinishedBadge => '已完成';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '已完成 $_temp0 天 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => '在智能构建器中创建自己的例行事项';

  @override
  String get miscProgramRestartButton => '重新开始计划';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '第 $week 周 · 给你的信';
  }

  @override
  String get miscProgramLetterPreparing => '正在准备给你的信…';

  @override
  String get miscZRaporuTopBarLabel => '生活 · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 份报告';
  }

  @override
  String get miscZRaporuTitle => '每日 Z-Report';

  @override
  String get miscZRaporuSubtitle => '用 5 分钟总结你的一天';

  @override
  String get miscZRaporuMicroTip => '让每日 Z-Report 更连贯！最近 7 天你已提交 4 份报告。';

  @override
  String get miscZRaporuRecording => '录音中…';

  @override
  String get miscZRaporuTapToSpeak => '点击开始讲述';

  @override
  String get miscZRaporuTextHint => '也可以在此输入…';

  @override
  String get miscZRaporuExtractFields => '待提取字段';

  @override
  String get miscZRaporuModuleHealth => '健康';

  @override
  String get miscZRaporuModuleFinance => '财务';

  @override
  String get miscZRaporuModuleEducation => '学习';

  @override
  String get miscZRaporuModuleLife => '生活';

  @override
  String get miscZRaporuSubmit => '提交我的报告';

  @override
  String get miscZRaporuExtractedData => '已提取数据';

  @override
  String get miscZRaporuPreviousReports => '以往报告';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已提取 $_temp0 项数据';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => '请输入文本或录音';

  @override
  String get miscZRaporuProcessing => '正在处理报告…';

  @override
  String get miscPaywallDisclaimerHeader => '说明';

  @override
  String get miscPaywallDisclaimerBody =>
      '订阅将在每个周期结束时自动续订，你可以随时取消。付款通过 App Store / Google Play 收取。';

  @override
  String get miscPaywallRightOfWithdrawal => '撤销权';

  @override
  String get miscPaywallTermsOfUse => '使用条款';

  @override
  String get miscPaywallPrivacyNotice => '隐私说明';

  @override
  String get miscPaywallFree => '免费';

  @override
  String get miscPaywallProductUnavailable => '暂时无法从商店获取所选产品，请几秒后重试。';

  @override
  String get miscPaywallPurchasePending => '你的购买正在等待批准，确认后会通知你。';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '恢复失败：$error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain 是 Premium 功能';
  }

  @override
  String get miscPaywallLockedBody => '开始订阅，解锁全部领域并使用高级分析功能。';

  @override
  String get miscPaywallUpgrade => '升级';

  @override
  String get miscWeeklyTopBarLabel => '生活 · 反思';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => '本周要点';

  @override
  String get miscWeeklyAiRoleTag => '反思 · AI';

  @override
  String get miscWeeklySectionRetreat => '每周反思';

  @override
  String get miscErrorStateTitle => '出现了问题';

  @override
  String get onboardingConsentDialogTitle => '最后确认';

  @override
  String get onboardingConsentIntro => '开始使用 LifeOS 前，我们需要你确认以下事项：';

  @override
  String get onboardingConsentPrivacyTitle => '我已阅读并接受隐私政策';

  @override
  String get onboardingConsentPrivacyLink => '阅读隐私政策';

  @override
  String get onboardingConsentTermsTitle => '我接受使用条款';

  @override
  String get onboardingConsentTermsLink => '阅读条款';

  @override
  String get onboardingConsentAiTitle => '启用 AI 功能（你的查询将由 AI 服务处理）';

  @override
  String get onboardingConsentAiHint => '你的历史数据不会用于训练 AI。之后可在“我 → 隐私”中关闭。';

  @override
  String get onboardingConsentSyncTitle => '云同步（可选）';

  @override
  String get onboardingConsentSyncHint => '用于在设备间同步。如果你愿意，也可以保持关闭。';

  @override
  String get onboardingConsentCancelButton => '取消';

  @override
  String get onboardingConsentConfirmButton => '确认并开始';

  @override
  String get onboardingRecoTopBar => '为你推荐';

  @override
  String get onboardingRecoTitle => '从哪里开始？';

  @override
  String get onboardingRecoSubtitle => '选择一个领域，我会推荐有科学依据的入门组合。';

  @override
  String get onboardingRecoFocusSleep => '改善睡眠';

  @override
  String get onboardingRecoFocusFitness => '活动';

  @override
  String get onboardingRecoFocusMind => '心理 / 压力';

  @override
  String get onboardingRecoFocusLearning => '学习 / 专注';

  @override
  String get onboardingRecoFocusNutrition => '营养';

  @override
  String get onboardingRecoFocusNewHabit => '新习惯';

  @override
  String get onboardingRecoSeededNote => '根据你的入门问卷答案选定，可按需要更改。';

  @override
  String get onboardingRecoDailyTimeLabel => '每日用时';

  @override
  String get onboardingRecoTimeLow => '轻量 · 5 分钟';

  @override
  String get onboardingRecoTimeMedium => '适中 · 15 分钟';

  @override
  String get onboardingRecoTimeHigh => '充裕 · 45 分钟';

  @override
  String get onboardingRecoStructureTitle => '我想参加引导计划';

  @override
  String get onboardingRecoStructureSubtitle => '添加一个为期多天、循序渐进的旅程。';

  @override
  String get onboardingRecoForYouLabel => '为你精选';

  @override
  String get onboardingRecoProgramLabel => '计划';

  @override
  String get onboardingRecoProgramSubtitle => '引导旅程';

  @override
  String get onboardingRecoRoutinesLabel => '例行事项';

  @override
  String get onboardingRecoAddAllButton => '全部添加';

  @override
  String get onboardingRecoSkip => '暂时跳过';

  @override
  String get onboardingPersonaHeaderLabel => '身份选择';

  @override
  String get onboardingPersonaTitle => '你是谁？';

  @override
  String get onboardingPersonaSubtitle =>
      '你的选择将帮助 LifeOS 围绕你进行设置，调整仪表盘、默认目标和 AI 建议。';

  @override
  String get onboardingPersonaConfirmEmpty => '选择身份';

  @override
  String get onboardingPersonaConfirmSelected => '确认我的身份 →';

  @override
  String get onboardingPersonaAthleteTitle => '运动员';

  @override
  String get onboardingPersonaAthleteTagline => '表现、恢复、训练';

  @override
  String get onboardingPersonaProfessionalTitle => '职场人士';

  @override
  String get onboardingPersonaProfessionalTagline => '效率、财务、平衡';

  @override
  String get onboardingPersonaStudentTitle => '学生';

  @override
  String get onboardingPersonaStudentTagline => '学习、记忆卡、专注';

  @override
  String get onboardingPersonaParentTitle => '家长';

  @override
  String get onboardingPersonaParentTagline => '家庭、例行事项、规划';

  @override
  String get onboardingPersonaRetireeTitle => '退休人士';

  @override
  String get onboardingPersonaRetireeTagline => '健康、社交、爱好';

  @override
  String get onboardingPersonaEntrepreneurTitle => '创业者';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR、指标、增长';

  @override
  String get onboardingPersonaCustomTitle => '自定义';

  @override
  String get onboardingPersonaCustomTagline => '启用全部仪表盘，自行设置';

  @override
  String get onboardingHealthAppBarTitle => '健康档案';

  @override
  String get onboardingHealthStep1Title => '基本信息';

  @override
  String get onboardingHealthStep1Desc => '我们需要这些信息来准确计算你的 BMR 和 TDEE。';

  @override
  String get onboardingHealthFillAllError => '请填写所有字段';

  @override
  String get onboardingHealthGenderMale => '男';

  @override
  String get onboardingHealthGenderFemale => '女';

  @override
  String get onboardingHealthFieldAge => '年龄';

  @override
  String get onboardingHealthFieldHeight => '身高';

  @override
  String get onboardingHealthFieldWeight => '体重';

  @override
  String get onboardingHealthStep2Title => '病史';

  @override
  String get onboardingHealthStep2Desc => '是否有现患疾病、过敏或正在使用的药物？';

  @override
  String get onboardingHealthAddMedicalItem => '添加医疗记录（可选）';

  @override
  String get onboardingHealthStep3Title => '主要目标';

  @override
  String get onboardingHealthStep3Desc => '你希望实现什么？';

  @override
  String get onboardingHealthGoalCut => '减脂';

  @override
  String get onboardingHealthGoalBulk => '增重';

  @override
  String get onboardingHealthGoalMaintain => '保持';

  @override
  String get onboardingHealthGoalRecomp => '体态重塑';

  @override
  String get onboardingHealthStep4Title => '活动水平';

  @override
  String get onboardingHealthStep4Desc => '你平时的活动量如何？';

  @override
  String get onboardingHealthActivitySedentary => '久坐（1.2）';

  @override
  String get onboardingHealthActivityLight => '轻度（1.375）';

  @override
  String get onboardingHealthActivityModerate => '中度（1.55）';

  @override
  String get onboardingHealthActivityActive => '活跃（1.725）';

  @override
  String get onboardingHealthStep5Title => '饮食偏好';

  @override
  String get onboardingHealthStep5Desc => '你希望如何分配宏量营养素？';

  @override
  String get onboardingHealthDietBalanced => '均衡';

  @override
  String get onboardingHealthDietHighProtein => '高蛋白';

  @override
  String get onboardingHealthDietLowCarb => '低碳水';

  @override
  String get onboardingHealthStep6Title => '训练安排';

  @override
  String get onboardingHealthStep6Desc => '确定每周的分化训练安排。';

  @override
  String get onboardingHealthStep6Placeholder => '训练安排草稿…暂时请点“下一步”。';

  @override
  String get onboardingHealthStep7Title => '动作构建器';

  @override
  String get onboardingHealthStep7Desc => '为每天选择训练动作。';

  @override
  String get onboardingHealthStep7Placeholder => '制定例行训练…点“下一步”继续设置有氧运动';

  @override
  String get onboardingHealthStep8Title => '有氧运动目标';

  @override
  String get onboardingHealthStep8Desc => '每周目标分钟数。';

  @override
  String get onboardingHealthFieldMinPerWeek => '分钟 / 周';

  @override
  String get onboardingHealthStep9Title => '饮水目标';

  @override
  String get onboardingHealthStep9Desc => '我们建议每公斤体重摄入 35 ml。';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / 天';

  @override
  String get onboardingHealthStep10Title => '睡眠目标';

  @override
  String get onboardingHealthStep10Desc => '争取每晚睡 7–9 小时。';

  @override
  String get onboardingHealthFieldHours => '小时';

  @override
  String get onboardingHealthStep11Title => '检查并构建引擎';

  @override
  String get onboardingHealthStep11Desc => '以下是计算出的基础数值。';

  @override
  String get onboardingHealthSummaryGoal => '目标';

  @override
  String get onboardingHealthSummaryTargetCalories => '目标热量';

  @override
  String get onboardingHealthSummaryProtein => '蛋白质';

  @override
  String get onboardingHealthSummaryFat => '脂肪';

  @override
  String get onboardingHealthSummaryCarbs => '碳水';

  @override
  String get onboardingHealthSubmitBuilding => '正在构建…';

  @override
  String get onboardingHealthSubmitButton => '完成设置';

  @override
  String get onboardingWizardBack => '返回';

  @override
  String get onboardingFinanceAppBarTitle => '财务设置';

  @override
  String get onboardingFinanceSkip => '跳过';

  @override
  String get onboardingFinanceStep1Title => '收入类型';

  @override
  String get onboardingFinanceStep1Subtitle => '你的主要收入来源是什么？';

  @override
  String get onboardingFinanceIncomeSalary => '工资';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '自雇';

  @override
  String get onboardingFinanceIncomeMixed => '混合';

  @override
  String get onboardingFinancePayFreqLabel => '发薪频率';

  @override
  String get onboardingFinancePayWeekly => '每周';

  @override
  String get onboardingFinancePayBiweekly => '每两周';

  @override
  String get onboardingFinancePayMonthly => '每月';

  @override
  String get onboardingFinanceStep2Title => '月度金额';

  @override
  String get onboardingFinanceStep2Subtitle => '请输入每月的大致金额。';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '月收入';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '每月固定支出';

  @override
  String get onboardingFinanceDailyNetBudget => '每日净预算';

  @override
  String get onboardingFinanceStep3Title => '财务义务';

  @override
  String get onboardingFinanceStep3Subtitle => '你是否有未偿债务或持续的财务义务？';

  @override
  String get onboardingFinanceDebtNo => '无债务';

  @override
  String get onboardingFinanceDebtYes => '有债务';

  @override
  String get onboardingFinanceObligationLabel => '义务水平';

  @override
  String get onboardingFinanceLevelLow => '低';

  @override
  String get onboardingFinanceLevelMedium => '中等';

  @override
  String get onboardingFinanceLevelHigh => '高';

  @override
  String get onboardingFinanceStep4Title => '风险偏好';

  @override
  String get onboardingFinanceStep4Subtitle => '你对投资风险的接受程度如何？';

  @override
  String get onboardingFinanceRiskConservative => '保守型';

  @override
  String get onboardingFinanceRiskBalanced => '均衡';

  @override
  String get onboardingFinanceRiskAggressive => '进取型';

  @override
  String get onboardingFinanceHorizonLabel => '投资期限';

  @override
  String get onboardingFinanceHorizonShort => '短期（少于 2 年）';

  @override
  String get onboardingFinanceHorizonMedium => '中期（2–5 年）';

  @override
  String get onboardingFinanceHorizonLong => '长期（5 年以上）';

  @override
  String get onboardingFinanceStep5Title => '投资组合';

  @override
  String get onboardingFinanceStep5Subtitle => '如有需要，可添加现有资产。此步骤可以跳过。';

  @override
  String get onboardingFinanceAddAsset => '添加资产';

  @override
  String get onboardingFinanceStep6Title => '储蓄目标';

  @override
  String get onboardingFinanceStep6Subtitle => '设定你的财务目标。';

  @override
  String get onboardingFinanceSavingsRate => '储蓄率';

  @override
  String get onboardingFinanceEmergencyFund => '应急基金';

  @override
  String get onboardingFinanceMonthlySavings => '每月储蓄';

  @override
  String get onboardingFinanceEmergencyFundTarget => '应急基金目标';

  @override
  String get onboardingFinanceStep7Title => '检查并创建';

  @override
  String get onboardingFinanceStep7Subtitle => '你的财务环境已准备就绪。';

  @override
  String get onboardingFinanceSubmitButton => '完成设置';

  @override
  String get onboardingFinanceSummaryIncomeType => '收入类型';

  @override
  String get onboardingFinanceSummaryPayFreq => '发薪频率';

  @override
  String get onboardingFinanceSummaryFixedExpense => '固定支出';

  @override
  String get onboardingFinanceSummaryRiskProfile => '风险偏好';

  @override
  String get onboardingFinanceSummaryHorizon => '期限';

  @override
  String get onboardingFinanceSummaryAssets => '资产';

  @override
  String get onboardingFinanceSummaryTargetSavings => '目标储蓄';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '添加资产';

  @override
  String get onboardingFinanceAssetFieldType => '类型';

  @override
  String get onboardingFinanceAssetFieldName => '名称（可选）';

  @override
  String get onboardingFinanceDialogCancel => '取消';

  @override
  String get onboardingFinanceDialogAdd => '添加';

  @override
  String get routinesTopBarTitle => '我的例行事项';

  @override
  String get routinesNewFab => '新建例行事项';

  @override
  String get routinesModuleAll => '全部';

  @override
  String get routinesModuleHealth => '健康';

  @override
  String get routinesModuleLife => '生活';

  @override
  String get routinesModuleEducation => '学习';

  @override
  String get routinesModuleFinance => '财务';

  @override
  String get routinesActiveHeading => '进行中的例行事项';

  @override
  String get routinesSearchHint => '搜索例行事项…';

  @override
  String get routinesNoFilterMatch => '没有符合筛选条件的例行事项';

  @override
  String get routinesEmptyTitle => '你还没有例行事项';

  @override
  String get routinesEmptySubtitle => '从模板库中选择，或从零开始创建。';

  @override
  String get routinesBrowseTemplates => '浏览模板';

  @override
  String get routinesDeleteDialogTitle => '删除例行事项？';

  @override
  String get routinesCancel => '取消';

  @override
  String get routinesDelete => '删除';

  @override
  String get routinesGentleStreakTooltip => '宽松连续记录：允许跳过 1 次';

  @override
  String get routinesCompleteTodayTooltip => '完成今天的事项';

  @override
  String get routinesDetailTopBarTitle => '例行事项';

  @override
  String get routinesPillCritical => '关键';

  @override
  String get routinesPillGentleStreak => '宽松连续记录';

  @override
  String get routinesPillStrictStreak => '严格连续记录';

  @override
  String get routinesHeatmapSectionLabel => '最近 12 周';

  @override
  String get routinesConsistencySectionLabel => '坚持程度 · 7 天平均';

  @override
  String get routinesEditButton => '编辑';

  @override
  String get routinesCompleteTodayButton => '完成今天的事项';

  @override
  String get routinesDeleteRoutineButton => '删除例行事项';

  @override
  String get routinesTemplateSourceLabel => '模板来源';

  @override
  String get routinesIdentityLabel => '身份 · 动机';

  @override
  String get routinesNotesLabel => '备注';

  @override
  String get routinesConsistencyChartEmpty => '完成几天后，这里会显示你的坚持曲线。';

  @override
  String get routinesBuilderEditTopBar => '编辑';

  @override
  String get routinesBuilderNewTopBar => '新建例行事项';

  @override
  String get routinesBuilderEditHeading => '编辑例行事项';

  @override
  String get routinesBuilderNewHeading => '从零创建例行事项';

  @override
  String get routinesBuilderEditSubtitle => '更新此例行事项的字段。以往完成记录会保留。';

  @override
  String get routinesBuilderNewSubtitle => '不使用模板，添加自己的事项。所有设置都在同一屏幕。';

  @override
  String get routinesBuilderNameLabel => '名称';

  @override
  String get routinesBuilderNameHint => '例如：晨间冥想 10 分钟';

  @override
  String get routinesBuilderIdentityLabel => '身份 · 动机（可选）';

  @override
  String get routinesBuilderIdentityHelp => '这项例行事项会让你成为怎样的人？基于身份的习惯更容易持久。';

  @override
  String get routinesBuilderIdentityHint => '例如：我想成为健康、自律的人';

  @override
  String get routinesBuilderTrackTypeLabel => '如何记录？';

  @override
  String get routinesKindCheckbox => '勾选';

  @override
  String get routinesKindQuantity => '计数';

  @override
  String get routinesKindDuration => '时长（分钟）';

  @override
  String get routinesKindTargetByDate => '截止日期';

  @override
  String get routinesKindAvoid => '戒除';

  @override
  String get routinesHealthSourceSteps => '步数';

  @override
  String get routinesHealthSourceSleep => '睡眠';

  @override
  String get routinesHealthSourceWorkout => '锻炼';

  @override
  String get routinesModuleLifeChip => '生活';

  @override
  String get routinesWeekdayMon => '周一';

  @override
  String get routinesWeekdayTue => '周二';

  @override
  String get routinesWeekdayWed => '周三';

  @override
  String get routinesWeekdayThu => '周四';

  @override
  String get routinesWeekdayFri => '周五';

  @override
  String get routinesWeekdaySat => '周六';

  @override
  String get routinesWeekdaySun => '周日';

  @override
  String get routinesBuilderNotFoundSnack => '未找到例行事项';

  @override
  String get routinesBuilderNameRequiredSnack => '请为例行事项命名';

  @override
  String get routinesBuilderPickDaySnack => '请至少选择一天';

  @override
  String get routinesAvoidExplainer =>
      '戒除类例行事项：避免不想做的事（饮酒、看屏幕、吸烟等）。每天未做时进行标记，连续记录会统计“未做天数”。';

  @override
  String get routinesTargetHint3 => '目标（例如：3）';

  @override
  String get routinesUnitHintGlass => '单位（例如：杯）';

  @override
  String get routinesDurationHint20 => '时长，单位为分钟（例如：20）';

  @override
  String get routinesTargetHint5 => '目标（例如：5）';

  @override
  String get routinesUnitHintKg => '单位（例如：kg）';

  @override
  String get routinesPickEndDate => '选择结束日期';

  @override
  String get routinesHealthAutoLabel => '根据健康数据自动完成（可选）';

  @override
  String get routinesHealthStepsExplainer =>
      '每日步数超过 7,000 步时，Apple Health / Health Connect 会自动标记完成。将在设备上请求权限。';

  @override
  String get routinesHealthSleepExplainer =>
      '夜间睡眠超过 6 小时（360 分钟）时，此事项会自动完成。将在设备上请求权限。';

  @override
  String get routinesHealthWorkoutExplainer => '当天有训练记录时，此事项会自动完成。将在设备上请求权限。';

  @override
  String get routinesAreaLabel => '哪个领域？';

  @override
  String get routinesFrequencyLabel => '频率';

  @override
  String get routinesFreqDailySegment => '每天';

  @override
  String get routinesFreqSpecificDaysSegment => '指定日期';

  @override
  String get routinesDescriptionLabel => '描述（可选）';

  @override
  String get routinesDescriptionHint => '例如：每天起床后立即进行';

  @override
  String get routinesReminderLabel => '提醒';

  @override
  String get routinesReminderNone => '无提醒（添加一个）';

  @override
  String routinesReminderSuggestion(Object time) {
    return '你通常在 $time 左右记录';
  }

  @override
  String get routinesReminderUseSuggestion => '使用';

  @override
  String get routinesCriticalLabel => '关键例行事项';

  @override
  String get routinesCriticalSub => '跳过此事项会让当天获得“完成一半”的评分';

  @override
  String get routinesGentleStreakLabel => '宽松连续记录';

  @override
  String get routinesGentleStreakSub => '开启：允许跳过 1 次。关闭：严格模式，漏一次就会重置连续记录。';

  @override
  String get routinesSaveChangesButton => '保存更改';

  @override
  String get routinesSaveRoutineButton => '保存例行事项';

  @override
  String get routinesInsightsTopBar => '洞察';

  @override
  String get routinesInsightsEmpty => '还没有例行事项。添加并完成几项后，这里会显示洞察。';

  @override
  String get routinesInsightsHeading => '例行事项洞察';

  @override
  String get routinesStatActive => '进行中的例行事项';

  @override
  String get routinesStatTotalCompletions => '完成总次数';

  @override
  String get routinesStatLast30 => '最近 30 天';

  @override
  String get routinesStatConsistency => '坚持程度';

  @override
  String get routinesInsightMostConsistent => '坚持最稳定的事项';

  @override
  String get routinesInsightStrongestWeekday => '表现最好的一天';

  @override
  String get routinesModuleBreakdownLabel => '模块分布';

  @override
  String get routinesHealthSectionLabel => '健康';

  @override
  String get routinesHealthSyncDescription =>
      '从 Apple Health / Health Connect 读取步数、睡眠和训练数据，自动完成匹配的例行事项。将在设备上请求权限。';

  @override
  String get routinesHealthSyncFailed => '无法读取健康数据，需要在设备上授予权限。';

  @override
  String get routinesHealthSyncNoMatch => '未找到可用于完成事项的匹配健康数据。';

  @override
  String get routinesHealthSyncBusy => '正在同步…';

  @override
  String get routinesHealthSyncButton => '同步健康数据';

  @override
  String get routinesValueCheckInEnterValue => '输入今天的数值';

  @override
  String get routinesValueCheckInValueHint => '数值';

  @override
  String get routinesValueCheckInNoteHint => '备注（可选）';

  @override
  String get routinesValueCheckInInvalidNumber => '请输入有效数字';

  @override
  String get routinesValueCheckInCancel => '取消';

  @override
  String get routinesSaveButton => '保存';

  @override
  String get routinesTodaySectionLabel => '我的例行事项';

  @override
  String get routinesTodaySeeAll => '查看全部';

  @override
  String get routinesTodayEmptyTitle => '你还没有例行事项';

  @override
  String get routinesTodayEmptySubtitle => '从模板库中选择，或创建自己的例行事项';

  @override
  String get routinesTodayGentleStreakTooltip => '宽松连续记录';

  @override
  String get routinesTodayCompleteTooltip => '完成';

  @override
  String get routinesMonthJan => '1 月';

  @override
  String get routinesMonthFeb => '2 月';

  @override
  String get routinesMonthMar => '3 月';

  @override
  String get routinesMonthApr => '4 月';

  @override
  String get routinesMonthMay => '5 月';

  @override
  String get routinesMonthJun => '6 月';

  @override
  String get routinesMonthJul => '7 月';

  @override
  String get routinesMonthAug => '8 月';

  @override
  String get routinesMonthSep => '9 月';

  @override
  String get routinesMonthOct => '10 月';

  @override
  String get routinesMonthNov => '11 月';

  @override
  String get routinesMonthDec => '12 月';

  @override
  String get settingsTopBarTitle => '设置';

  @override
  String get settingsHeroTitle => '我。';

  @override
  String get settingsSectionProfile => '个人资料';

  @override
  String get settingsRowIdentityTitle => '你的身份';

  @override
  String get settingsRowIdentitySub => '身体指标、目标、睡眠时段';

  @override
  String get settingsRowArchivedCategoriesTitle => '已归档分类';

  @override
  String get settingsRowArchivedCategoriesSub => '查看并恢复已归档内容';

  @override
  String get settingsRowMentorPersonaTitle => '导师风格';

  @override
  String get settingsRowMentorPersonaSub => '选择 AI 指导的语气';

  @override
  String get settingsRowAiMemoryTitle => 'AI 记忆';

  @override
  String get settingsRowAiMemorySub => 'AI 记住的关于你的信息';

  @override
  String get settingsRowRoutinesTitle => '我的例行事项';

  @override
  String get settingsRowRoutinesSub => '查看、完成和编辑进行中的例行事项';

  @override
  String get settingsRowInsightsTitle => '洞察';

  @override
  String get settingsRowInsightsSub => '坚持程度、最稳定的事项、模块分布';

  @override
  String get settingsRowBrainSetupTitle => '大脑初始化';

  @override
  String get settingsRowBrainSetupSub => '将健康档案、当前与理想自我、目标导入大脑';

  @override
  String get settingsRowBrainInsightsTitle => '大脑洞察';

  @override
  String get settingsRowBrainInsightsSub => '跨领域关联，并向大脑提出个人问题';

  @override
  String get settingsRowZReportTitle => 'Z-Report（每日）';

  @override
  String get settingsRowZReportSub => '每晚用语音或文字将一天记录到大脑中';

  @override
  String get settingsRowBrainSettingsTitle => '大脑设置';

  @override
  String get settingsRowBrainSettingsSub => '隐私及重置大脑';

  @override
  String get settingsRowProgramsTitle => '计划';

  @override
  String get settingsRowProgramsSub => '多日计划，例如 21 天晨间重启';

  @override
  String get settingsSectionFinance => '财务';

  @override
  String get settingsRowCategoryRulesTitle => '自动分类规则';

  @override
  String get settingsRowCategoryRulesSub => '商家 → 分类分配';

  @override
  String get settingsRowSubscriptionsTitle => '订阅';

  @override
  String get settingsRowSubscriptionsSub => '追踪使用中及闲置的订阅';

  @override
  String get settingsSectionAccount => '账户';

  @override
  String get settingsRowSignInTitle => '登录 / 注册';

  @override
  String get settingsRowSignInSub => '用于云同步';

  @override
  String get settingsRowSignOutTitle => '退出登录';

  @override
  String get settingsRowSignOutSub => '此设备将停止云同步';

  @override
  String get settingsSignOutDialogTitle => '退出登录？';

  @override
  String get settingsSignOutDialogBody => '本地数据将保留在此设备上。再次登录前，云同步将暂停。';

  @override
  String get settingsSignedOutSnack => '已退出登录。';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      '已在此设备上退出登录，但无法确认服务器会话已撤销。';

  @override
  String get settingsSignOutProviderBlockedSnack => '无法移除提供方凭证。请再次尝试退出登录。';

  @override
  String get settingsRowPlansTitle => '方案 / 升级';

  @override
  String get settingsRowPlansSub => '免费版 / Premium · 商店选项';

  @override
  String get settingsSectionData => '数据';

  @override
  String get settingsRowCategoriesTitle => '分类';

  @override
  String get settingsRowCategoriesSub => '使用中及已归档的追踪分类';

  @override
  String get settingsRowTrackersTitle => '自定义测量';

  @override
  String get settingsRowTrackersSub => '用自己的每日指标追踪任何事项';

  @override
  String get settingsRowTemplateLibraryTitle => '模板库';

  @override
  String get settingsRowTemplateLibrarySub => '60 个以上现成计划 · 训练、饮食、财务、习惯';

  @override
  String get settingsRowSyncNowTitle => '立即同步';

  @override
  String get settingsRowSyncNowSub => '手动与云端同步';

  @override
  String get settingsSyncStartedSnack => '同步已开始。';

  @override
  String get settingsSyncDoneSnack => '同步完成，数据已更新。';

  @override
  String get settingsSyncHeldSub => '有些记录被暂缓——点按查看';

  @override
  String get settingsSyncHeldDialogTitle => '暂缓的记录';

  @override
  String get settingsSyncHeldDialogBody =>
      '此设备离线超过 30 天，因此服务器上已不存在的部分记录没有上传——可能已在其他设备上被删除。重新同步会先在此设备保存备份，再从服务器加载完整状态（以服务器为准，已删除的记录保持删除），并重新发送你尚未发送的更改。对在别处已删除记录的更改会被丢弃。';

  @override
  String get settingsSyncResyncAction => '重新同步';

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
    return '重新同步完成：已重新发送 $_temp0 项更改，因记录在别处已删除而丢弃 $_temp1 项。备份保留在此设备上。';
  }

  @override
  String get syncBackupsTitle => '同步备份';

  @override
  String get syncBackupsIntro =>
      '每次重新同步前，未发送的更改和暂缓的记录会保存在此设备上。恢复会将它们写回并重新发送；备份会保留。';

  @override
  String get syncBackupsEmpty => '暂无备份。首次重新同步时会出现在这里。';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 条记录';
  }

  @override
  String syncBackupsMore(Object count) {
    return '另有 $count 条';
  }

  @override
  String get syncBackupsRestoreAction => '恢复';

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
    return '已恢复 $_temp0 条记录，跳过 $_temp1 条（已永久删除或缺少其测量）。';
  }

  @override
  String get syncBackupsConfirmBody =>
      '恢复会覆盖这些记录在此设备上的当前版本，同步后也会覆盖你其他设备上的版本。要继续吗？';

  @override
  String get settingsSyncBackupsRowTitle => '同步备份';

  @override
  String get settingsSyncBackupsRowSub => '重新同步前保存的记录';

  @override
  String get settingsSyncQuotaSnack =>
      '云存储已满。新记录和变长的更改只保存在此设备上。要腾出空间，请在归档中心中永久删除分类。其他设备上的更改仍会同步过来。';

  @override
  String get settingsSyncTooLargeSnack => '有一条记录太大，无法同步。它会保留在此设备上，不影响其他记录。';

  @override
  String get settingsSyncQuotaRowSub => '云存储已满：新记录保存在此设备上';

  @override
  String get settingsSyncPausedSub => '同步已在我们这边暂停。你的数据在此设备上是安全的';

  @override
  String get settingsSyncPausedSnack =>
      '同步已在我们这边暂停一段时间。你的数据在此设备上是安全的，没有丢失任何内容。稍后会自动继续。';

  @override
  String get syncReviewTitle => '在两台设备上更改';

  @override
  String syncReviewRowSub(int count) {
    return '待查看：$count';
  }

  @override
  String get syncReviewIntro =>
      '你的两台设备更改了同一条记录，或者此设备无法读取自己的版本。采用的版本排在前面。另一个版本保留在这里，在你看过 30 天后移除。';

  @override
  String get syncReviewClock => '哪个更晚由设备的时钟决定。如果其中一个时钟不准，可能会采用错误的版本。';

  @override
  String get syncReviewSeenBefore => '已看过';

  @override
  String get syncReviewMore => '两个版本还有此处未显示的差异，例如图标、颜色或频率。';

  @override
  String get syncReviewEmpty => '没有需要查看的内容。';

  @override
  String get syncReviewCounts => '已采用此版本';

  @override
  String get syncReviewOther => '未采用此版本';

  @override
  String get syncReviewThisDevice => '此设备';

  @override
  String get syncReviewOtherDevice => '其他设备';

  @override
  String get syncReviewDeleted => '已删除';

  @override
  String get syncReviewSeen => '我已查看';

  @override
  String syncReviewDropped(int count) {
    return '因列表已满而不再保留的旧版本：$count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return '由更新版本的 LifeOS 保存：$count。更新应用即可查看。';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return '无法读取：$count。它们仍在服务器上，我们会重试。';
  }

  @override
  String get syncRefusedNotYours => '未显示属于其他账户的记录。';

  @override
  String get syncUpdateAppSnack => '同步完成。部分记录需要更新版本的 LifeOS：请更新应用。';

  @override
  String get settingsRowExportTitle => '导出';

  @override
  String get settingsRowExportSub => '下载 JSON / CSV';

  @override
  String get settingsRowDoctorReportTitle => '医生报告（PDF）';

  @override
  String get settingsRowDoctorReportSub => '分享简明的健康数据摘要';

  @override
  String get doctorReportPeriodTitle => '报告时间段';

  @override
  String get doctorReportPeriod7 => '最近 7 天';

  @override
  String get doctorReportPeriod30 => '最近 30 天';

  @override
  String get doctorReportPeriod90 => '最近 90 天';

  @override
  String get doctorReportNote => 'PDF 将以英语生成，方便与临床医生分享。除非你选择分享，否则数据不会离开设备。';

  @override
  String get doctorReportGenerate => '生成并分享';

  @override
  String get settingsRowBackupTitle => '备份';

  @override
  String get settingsRowBackupSub => '本地部分备份';

  @override
  String get settingsRowArchiveTitle => '归档';

  @override
  String get settingsRowArchiveSub => '全部月度报告';

  @override
  String get settingsSectionDiagnostics => '诊断';

  @override
  String get settingsRowDiagnosticsTitle => '诊断';

  @override
  String get settingsRowDiagnosticsSub => '应用日志、崩溃报告';

  @override
  String get settingsRowHealthLogsTitle => '应用日志';

  @override
  String get settingsRowHealthLogsSub => '详细的应用技术日志';

  @override
  String get settingsRowPrivacyTitle => '隐私';

  @override
  String get settingsRowPrivacySub => '数据控制及可选的崩溃报告';

  @override
  String get settingsRowPrivacyPolicyTitle => '隐私政策';

  @override
  String get settingsRowPrivacyPolicySub => '数据使用、GDPR、KVKK';

  @override
  String get settingsRowTermsTitle => '使用条款';

  @override
  String get settingsRowTermsSub => '服务条款、订阅规则';

  @override
  String get settingsSectionAccountActions => '账户操作';

  @override
  String get settingsRowDeleteAccountTitle => '永久删除我的账户';

  @override
  String get settingsRowDeleteAccountSub => '请求在线删除，并清除此设备上该账户的数据。';

  @override
  String get settingsAppFooter => 'LifeOS · 离线优先的个人生活操作系统。';

  @override
  String get settingsDeleteDialogTitle => '删除账户';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => '删除账户后，将发生以下情况：';

  @override
  String get settingsDeleteDialogBulletData =>
      '• 应用会先请求我们的服务器删除你的在线账户和已同步的记录。只有在服务器确认删除后，应用才会清除此设备上该账户的数据；这部手机上的访客区域和其他账户会保留。如果手机上没有其他人的数据，手机上的所有内容都会被清除，应用将从初始设置流程重新开始。如果应用无法确认这一点，则只清除该账户的数据。旧版应用留下的、不属于任何账户的文件，在其他人仍使用这部手机时会保留。如果删除失败或无法确认，此设备上不会清除任何记录（你自己为外部数据服务输入的密钥会先被移除）；你会看到仍保留的内容，并可以重试。';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 如果有有效订阅，你还必须单独在 App Store / Play 中取消订阅。';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• 此操作无法撤销。';

  @override
  String get settingsDeleteConfirmPrompt => '请在下方输入“DELETE”以确认：';

  @override
  String get settingsCancelButton => '取消';

  @override
  String get settingsDeleteAccountButton => '删除我的账户';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle => '尚未确认在线账户删除';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      '此设备上的数据已清除。我们无法确认在线账户及云端数据已删除，它们可能仍然存在。请重新登录以请求删除，或通过隐私政策中的联系方式联系支持。';

  @override
  String get settingsAccountDeletedSnack => '你的账户已删除。正在退出登录…';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return '无法删除账户：$error';
  }

  @override
  String get settingsDialogDismissButton => '关闭';

  @override
  String get settingsDialogConfirmButton => '确定';

  @override
  String get settingsDomainFinance => '财务';

  @override
  String get settingsDomainLife => '生活';

  @override
  String get settingsDomainHealth => '健康';

  @override
  String get settingsDomainVehicle => '车辆';

  @override
  String get settingsDomainCalendar => '日历';

  @override
  String get settingsDomainEducation => '学习';

  @override
  String get settingsMemoryHero => 'AI 记住的信息。';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已保存 $_temp0 条信息';
  }

  @override
  String get settingsMemoryComposerHint => '添加新信息…';

  @override
  String get settingsMemorySaveUnconfirmed => '无法确认保存是否成功。你的输入仍然保留。';

  @override
  String get settingsMemoryDeleteUnconfirmed => '无法确认删除是否成功。';

  @override
  String get settingsMemoryAddPreviewNoAi => '我会按原文保存，不添加分类。';

  @override
  String settingsMemoryFilterAll(Object count) {
    return '全部 · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return '健康 · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return '财务 · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '学习 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return '生活 · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '车辆 · $count';
  }

  @override
  String get settingsMemoryFooter => '这里是你保存的笔记，可在此添加或移除。';

  @override
  String get settingsMemoryCategoriesTitle => '记忆可以学习的内容';

  @override
  String get settingsMemoryCategoriesSub => '从你确认过的记录中学习。关闭某个类别会删除从中学到的内容。';

  @override
  String get settingsMemoryCategoryRelationships => '人际关系';

  @override
  String get settingsMemoryLearning => '从我的记录中学习';

  @override
  String get settingsMemoryCategoryUnanswered => '尚未回答：在你开启之前，不会从中学习任何内容。';

  @override
  String get settingsMemoryReset => '重置记忆';

  @override
  String get settingsMemoryResetConfirm => '要忘记记忆中的所有内容吗？已学到的规律不会自行恢复。';

  @override
  String get settingsMemoryDerivedMeta => '从你的记录中学到 · 这些记录被删除时一并删除';

  @override
  String get mentorNoticeTitle => '你的导师';

  @override
  String get mentorNoticeBody => '从你的记录中得出了一条观察。打开应用，在“洞察”中查看。';

  @override
  String get settingsMentorNoticeTitle => '导师提醒';

  @override
  String get settingsMentorNoticeSub =>
      '当从你确认过的记录中得出观察时，发送一条简短提示。观察内容和来源可在应用中查看。没有依据时不会发送。如果你选择了“每天”并设置了例行事项提醒，它会包含在该提醒中，而不会单独发送。';

  @override
  String get settingsMentorNoticeDaily => '每天';

  @override
  String get settingsMentorNoticeWeekly => '每周';

  @override
  String get settingsMentorNoticeOff => '关闭';

  @override
  String get mentorAskSectionLabel => '问问你的记录';

  @override
  String get mentorAskHelper => '回答只来自你确认过的记录，并在下方注明来源。可离线使用。';

  @override
  String get mentorAskHint => '例如：我最近睡得怎么样？';

  @override
  String get mentorAskButton => '提问';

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
    return '$label：最近 7 天平均 $recent（$_temp0 天），之前 30 天为 $baseline（$_temp1 天）。';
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
    return '$label：最近 7 天平均 $recent（$_temp0 天）；没有更早的数据可比较。';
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
    return '$label：最近 7 天没有记录；之前 30 天平均 $baseline（$_temp0 天）。';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label：最近 37 天没有记录。';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '来源：你 $_temp0 天的记录。规律不等于原因。';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return '无法把这个问题对应到你的记录。你有记录的项目：$list。';
  }

  @override
  String get mentorAnswerNoRecords => '还没有可用于回答的记录。';

  @override
  String get peopleSuggestLabel => '关联到人物卡片（可选）';

  @override
  String get peopleTitle => '人物';

  @override
  String get peopleSettingsSub => '人物卡片，仅在此设备上';

  @override
  String get peopleIntro => '当你写到某人时，可以在确认界面把对方关联到一张卡片。卡片只保存在此设备上，从不发送。';

  @override
  String get peopleEmpty => '还没有人物卡片。';

  @override
  String get peopleOff => '记忆设置中的人际关系已关闭，因此人物卡片已隐藏，也不会推荐名字。';

  @override
  String peopleMentionCount(int count) {
    return '提及：$count';
  }

  @override
  String peopleLastSeen(String date) {
    return '最近：$date';
  }

  @override
  String get peopleDeleteTitle => '删除这张卡片？';

  @override
  String get peopleDeleteBody => '卡片及其关联会被移除。你的笔记会保留。';

  @override
  String get relatedRecordsTitle => '相关记录';

  @override
  String onThisDayTitle(String date) {
    return '一年前的今天 · $date';
  }

  @override
  String get onThisDaySource => '来源：你那天确认过的记录。';

  @override
  String get onThisDayShowFeelings => '显示当天的心情';

  @override
  String memoryAddedLine(String sentence) {
    return '已加入记忆：$sentence';
  }

  @override
  String get memoryAddedUndo => '撤销';

  @override
  String memoryProposalLine(String sentence) {
    return '保留在记忆中吗？$sentence';
  }

  @override
  String get memoryProposalKeep => '保留';

  @override
  String get memoryProposalNo => '不';

  @override
  String get memoryFactPending => '已建议，保留之前不在记忆中';

  @override
  String get memoryFactUnsupported => '数据已不再支持这一点 · 未使用';

  @override
  String get memoryFactKept => '从你的记录中学到 · 已在记忆中，可在此删除';

  @override
  String get memoryChatKnowsNothing => '我还没有了解到关于你的任何信息。';

  @override
  String get memoryChatKnows => '我所知道的关于你的信息：';

  @override
  String memoryChatForgetAsk(String fact) {
    return '要忘记这条吗？“$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '要把“$fact”改为“$words”吗？';
  }

  @override
  String get memoryChatChoose => '有多条符合。你指的是哪一条？';

  @override
  String get memoryChatDone => '已完成。更改会显示在记忆页面中。';

  @override
  String get memoryChatNotFound => '我所知道的内容中没有符合这些词的。没有任何更改。';

  @override
  String get memoryChatFailed => '无法保存。没有任何更改。';

  @override
  String get memoryChatUnchanged => '好的，没有任何更改。';

  @override
  String get memoryChatForget => '忘记';

  @override
  String get memoryChatChange => '更改';

  @override
  String get settingsMentorSaveButton => '选择风格';

  @override
  String get settingsMentorSectionLabel => '导师风格';

  @override
  String get settingsMentorIntroQuote => '选择一种语气。下方示例展示了各自的风格。';

  @override
  String get settingsMentorPersonaCalmName => '温和教练';

  @override
  String get settingsMentorPersonaToughName => '严格教练';

  @override
  String get settingsMentorPersonaStoicName => '斯多葛智者';

  @override
  String get settingsMentorFooter => '点按风格即可选择，可在此更改。';

  @override
  String get settingsProfileAppBarTitle => '个人资料';

  @override
  String get settingsProfileSectionPersonal => '个人信息';

  @override
  String get settingsProfileFieldFullName => '姓名';

  @override
  String get settingsProfileFieldEmail => '电子邮箱';

  @override
  String get settingsProfileFieldBirthDate => '出生日期';

  @override
  String get settingsProfileFieldGender => '性别';

  @override
  String get settingsProfileFieldHeight => '身高（cm）';

  @override
  String get settingsProfileFieldWeight => '体重（kg）';

  @override
  String get settingsProfileGenderMale => '男';

  @override
  String get settingsProfileGenderFemale => '女';

  @override
  String get settingsProfileGenderOther => '其他';

  @override
  String get settingsProfileFieldBloodType => '血型';

  @override
  String get settingsProfileFieldChronicDiseases => '慢性疾病';

  @override
  String get settingsProfileFieldAllergies => '过敏';

  @override
  String get settingsProfileAllergiesHint => '用逗号分隔';

  @override
  String get settingsProfileSectionGoals => '目标';

  @override
  String get settingsProfileGoalDailyCalories => '每日热量';

  @override
  String get settingsProfileGoalDailyWater => '每日饮水';

  @override
  String get settingsProfileGoalSleep => '睡眠目标';

  @override
  String get settingsProfileGoalWeeklyExercise => '每周运动';

  @override
  String get settingsProfileGoalMonthlySavings => '每月储蓄';

  @override
  String get settingsProfileGoalYearlyReading => '年度阅读';

  @override
  String get settingsProfileUnitHours => '小时';

  @override
  String get settingsProfileUnitDays => '天';

  @override
  String get settingsProfileUnitBooks => '本书';

  @override
  String get settingsProfileSectionPreferences => '偏好设置';

  @override
  String get settingsProfileFieldLanguage => '语言';

  @override
  String get settingsProfileFieldTheme => '主题';

  @override
  String get settingsProfileUpdateButton => '更新资料';

  @override
  String get settingsProfileUpdatedSnack => '资料已更新';

  @override
  String get todayDomainFinance => '财务';

  @override
  String get todayDomainEducation => '学习';

  @override
  String get todayDomainLife => '生活';

  @override
  String get todayDomainVehicle => '车辆';

  @override
  String get todayGreetingMorning => '早上好';

  @override
  String get todayGreetingAfternoon => '下午好';

  @override
  String get todayGreetingEvening => '晚上好';

  @override
  String get todayGreetingNight => '晚安';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get todaySectionQuickAdd => '快速添加';

  @override
  String get todayQuickChipWeight => '+ 体重';

  @override
  String get todayQuickChipMeal => '+ 餐食';

  @override
  String get todayQuickChipTransaction => '+ 交易';

  @override
  String get todayQuickChipPomodoro => '+ 番茄钟';

  @override
  String get todayQuickChipMood => '+ 心情';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => '日记';

  @override
  String get todayJournalHint => '今天有什么心事？';

  @override
  String get todayJournalSave => '保存 →';

  @override
  String get todayJournalDefaultTitle => '日记';

  @override
  String get todayMonthJanuary => '1 月';

  @override
  String get todayMonthFebruary => '2 月';

  @override
  String get todayMonthMarch => '3 月';

  @override
  String get todayMonthApril => '4 月';

  @override
  String get todayMonthMay => '5 月';

  @override
  String get todayMonthJune => '6 月';

  @override
  String get todayMonthJuly => '7 月';

  @override
  String get todayMonthAugust => '8 月';

  @override
  String get todayMonthSeptember => '9 月';

  @override
  String get todayMonthOctober => '10 月';

  @override
  String get todayMonthNovember => '11 月';

  @override
  String get todayMonthDecember => '12 月';

  @override
  String get todayWeekdayMonday => '星期一';

  @override
  String get todayWeekdayTuesday => '星期二';

  @override
  String get todayWeekdayWednesday => '星期三';

  @override
  String get todayWeekdayThursday => '星期四';

  @override
  String get todayWeekdayFriday => '星期五';

  @override
  String get todayWeekdaySaturday => '星期六';

  @override
  String get todayWeekdaySunday => '星期日';

  @override
  String get todayWeekdayShortMon => '周一';

  @override
  String get todayWeekdayShortTue => '周二';

  @override
  String get todayWeekdayShortWed => '周三';

  @override
  String get todayWeekdayShortThu => '周四';

  @override
  String get todayWeekdayShortFri => '周五';

  @override
  String get todayWeekdayShortSat => '周六';

  @override
  String get todayWeekdayShortSun => '周日';

  @override
  String get todayTabToday => '今天';

  @override
  String get todayTabAreas => '发现';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个领域';
  }

  @override
  String get discoverAskInChat => '在聊天中提问';

  @override
  String get discoverNotMedical => '这不是医疗建议。';

  @override
  String get discoverNotInvestment => '这不是投资建议。';

  @override
  String get discoverLensesTitle => '发现视角';

  @override
  String get discoverLensEducationWorkTitle => '学习与工作';

  @override
  String get discoverLensLifeQuestion => '目标、例行事项、重要日期';

  @override
  String get discoverLensFinanceQuestion => '未来30天钱花在哪里？';

  @override
  String get discoverLensHealthQuestion => '仅限你开启的健康信号';

  @override
  String get discoverLensEducationWorkQuestion => '你的专注与学习计划';

  @override
  String get discoverLensAssetsQuestion => '保修、保单与维护';

  @override
  String get todayTabInsights => '洞察';

  @override
  String get todayTabMe => '我';

  @override
  String get todayHowComputedHeader => '计算方式';

  @override
  String get todaySleepTitle => '睡眠';

  @override
  String get todaySleepManualEntryHeader => '手动记录睡眠';

  @override
  String get todaySleepBedtime => '就寝时间';

  @override
  String get todaySleepWaketime => '起床时间';

  @override
  String get todaySleepSol => '入睡潜伏期（SOL）';

  @override
  String get todaySleepWaso => '夜间清醒时间（WASO）';

  @override
  String todayMinutesShort(Object count) {
    return '$count 分钟';
  }

  @override
  String get todaySleepSave => '保存睡眠数据';

  @override
  String get todaySaved => '已保存';

  @override
  String get todaySectionLast7Days => '最近 7 天';

  @override
  String get todayStressTitle => '压力';

  @override
  String get todayStressFactorBreakdownHeader => '因素明细';

  @override
  String get todayStressManualInputsHeader => '手动输入（可选）';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD（ms）';

  @override
  String get todayStressInputRestingHr => '静息心率（bpm）';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX（0–100）';

  @override
  String get todayStressSave => '保存压力评分';

  @override
  String get todayStressFactorDefaultSuffix => '（默认）';

  @override
  String get todayDietTitle => '营养';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '还剩 $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => '添加自定义食物';

  @override
  String get todayDietFoodNameHint => '食物名称';

  @override
  String get todayAddButton => '添加';

  @override
  String get todayHydrationGoalTitle => '每日饮水目标';

  @override
  String get todayHydrationTitle => '补水';

  @override
  String get todaySectionQuickAddShort => '快速添加';

  @override
  String get todayHydrationCustomMlHint => '自定义 ml';

  @override
  String get todayHydrationTodaysLogHeader => '今日记录';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => '暂无记录。';

  @override
  String get todayMedsTitle => '药物与补充剂';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '已服用 $taken / $total';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '还剩 $count';
  }

  @override
  String get todayMedsGroupMeds => '药物';

  @override
  String get todayMedsGroupSupplements => '补充剂';

  @override
  String todayMedsMissingHeader(Object count) {
    return '今日漏服（$count）';
  }

  @override
  String get todayMedsTaken => '已服用';

  @override
  String get todayMedsTapToTake => '点按以标记服用';

  @override
  String get todayMoodTitle => '心情追踪';

  @override
  String get todayMoodEnergyLevel => '精力水平';

  @override
  String get todayMoodAnxietyLevel => '焦虑程度';

  @override
  String get todayMoodEmotionsHeader => '情绪';

  @override
  String get todayMoodStressTriggersHeader => '压力诱因';

  @override
  String get todayMoodGratitudeHeader => '今天你感恩什么？';

  @override
  String get todayMoodGratitudeHint => '你的感恩笔记…';

  @override
  String get todayMoodJournalNoteHeader => '日记备注';

  @override
  String get todayMoodJournalNoteHint => '今天过得怎么样…';

  @override
  String get todayMoodSelectorHeader => '你今天感觉如何？';

  @override
  String get todayMoodLabelVeryBad => '很差';

  @override
  String get todayMoodLabelBad => '差';

  @override
  String get todayMoodLabelNormal => '正常';

  @override
  String get todayMoodLabelGood => '好';

  @override
  String get todayMoodLabelVeryGood => '很好';

  @override
  String get todayMoodSavedSnack => '心情已保存';

  @override
  String get todaySaveButton => '保存';

  @override
  String get todayCardioTitle => '有氧运动';

  @override
  String get todayCardioCustomMinutesHint => '自定义分钟数';

  @override
  String get todaySaveButtonAlt => '保存';

  @override
  String get todayWorkoutTitle => '锻炼';

  @override
  String get todayWorkoutRestDay => '休息日，无训练。';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '已完成 $done/$_temp0 组';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return '第 $number 组';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 次';
  }

  @override
  String get todayStretchTitle => '拉伸与活动度';

  @override
  String get todayLifestyleTitle => '生活方式日记';

  @override
  String get todayLifestyleCaffeine => '咖啡因';

  @override
  String get todayLifestyleCaffeineSub => '今天的杯数';

  @override
  String get todayLifestyleAlcohol => '酒精';

  @override
  String get todayLifestyleAlcoholSub => '今天的单位数';

  @override
  String get todayLifestyleScreenTime => '屏幕时间';

  @override
  String get todayLifestyleOutdoorTime => '户外时间';

  @override
  String get todayLifestyleSocial => '社交互动';

  @override
  String get todayLifestyleSocialSub => '有意义的联系';

  @override
  String get todayLifestyleStressLevel => '压力水平';

  @override
  String get todayLifestyleStressCalm => '平静';

  @override
  String get todayLifestyleStressMax => '最高';

  @override
  String get todayLifestyleNotes => '备注';

  @override
  String get todayLifestyleNotesHint => '今天有什么值得记录的事…';

  @override
  String get todayLifestyleSave => '保存日记';

  @override
  String get todayLifestyleSavedSnack => '生活方式日记已保存';

  @override
  String authResetLinkSent(Object email) {
    return '如果有账户使用 $email，重置链接正在发送中。';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '数值（$unit）';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '学习 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 已超出限额';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '$habitCount 个习惯进行中 · 连续 $streak 天有记录',
      one: '1 个习惯进行中 · 连续 $streak 天有记录',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '今天已完成 $completed/$total';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '还剩 $_temp0 周';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '优先级 $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '确定要删除目标“$title”吗？';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · 第 $cycle/$total 轮';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '第 $cycle/$total 轮';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '“按照目前的进度，即每季度定投、储蓄率 38%，你将在 $age 岁实现财务自由。”';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0 年后 · 4% 安全提取率';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '已开始 $title 计划';
  }

  @override
  String lifeProjectTitle(Object title) {
    return '生活 · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '“你于 2025 年 12 月写下它，并在过去 4 个月里读了 3 次。仍有 $_temp0 个段落未改动。”';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '今日记录（$count）';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • $_temp0 条记录';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '数值：$value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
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
    return '你的“$programName”旅程已完成。你完成了 $completed/$_temp0 天（坚持程度 $consistency%）$missedSuffix。';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · 你漏了 $_temp0 天';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '第 $week 周结束了，你几乎每天都完成了（$days/7）。你正在适应“$program”的节奏，别忘了这件事以前有多难。上周可能还觉得遥远，现在正在变成习惯。这样的节奏很棒。';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '第 $week 周，你在 $days/7 天迈出了这一步。身心正在适应，你已超过一半，这是可持续的频率。那些顺利坚持的日子有什么共同点？下周试着保留那样的环境。';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '第 $week 周完成了 $days/7 天。这并不少，总比零好。别因漏掉几天而责备自己，原因不是懒惰，而是缺少触发提示或难度过高。把一步缩小，例如用 3 分钟代替 10 分钟，下周重新开始。';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '第 $week 周结束了。目前还没养成习惯，没关系。大多数人开始时都会跌倒、站起来，再试一次。计划不会催你，随时可以从第 1 天开始。这周缺少什么？调整好再回来。';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '每天 $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · 最近 30 天完成 $_temp0 次';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已根据健康数据完成 $_temp0 项例行事项。';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ 今天已完成“$name”';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '已保存 $_temp0 项例行事项';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · 来自模板或从零创建';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · 显示 $shown 项';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '“$name”将被删除，此操作无法撤销。';
  }

  @override
  String routinesReminderAt(Object time) {
    return '提醒 $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ “$name”已更新';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ 已创建例行事项“$name”';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return '结束日期：$year-$month-$day';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return '目标：$target · 你今天完成了多少？';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个专业设计 · 选择 → 自定义 → 使用';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个模板';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个步骤';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · 模板';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '“$title”的自定义功能即将推出';
  }

  @override
  String templatesNoResults(Object query) {
    return '未找到“$query”的结果';
  }

  @override
  String get authErrorEmailPasswordRequired => '“请填写邮箱和密码。”';

  @override
  String get authErrorPasswordPolicy => '“密码不符合安全要求。”';

  @override
  String get authConfirmEmailNotice => '“请查收邮件并确认你的账户。”';

  @override
  String get authErrorCredentialsMismatch => '“邮箱或密码不匹配。要再试一次吗？”';

  @override
  String get authForgotPasswordTitle => '重置密码';

  @override
  String get authForgotPasswordBody => '重置链接将发送到你的邮箱。';

  @override
  String get authEmailHint => '电子邮箱';

  @override
  String get authCancel => '取消';

  @override
  String get authSend => '发送';

  @override
  String get authErrorValidEmailRequired => '“请输入有效邮箱。”';

  @override
  String get authWelcomeTitle => '欢迎使用\nLifeOS。';

  @override
  String get authWelcomeSubtitle => '“你的数据属于你。”';

  @override
  String get authEmailLabel => '电子邮箱';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authForgotPasswordLink => '忘记密码';

  @override
  String get authPasswordMinHint => '至少 8 个字符';

  @override
  String get authPasswordRuleMinLength => '至少 8 个字符';

  @override
  String get authPasswordRuleUppercase => '至少 1 个大写字母';

  @override
  String get authPasswordRuleLowercase => '至少 1 个小写字母';

  @override
  String get authPasswordRuleDigit => '至少 1 个数字';

  @override
  String get authPasswordRuleSpecial => '至少 1 个特殊字符（!@#\$%^&*...）';

  @override
  String get authErrorEmailAlreadyRegistered => '此邮箱可能已注册账号。请尝试登录或重置密码。';

  @override
  String get authErrorLabel => '错误';

  @override
  String get authCreateAccount => '创建账户';

  @override
  String get authSignIn => '登录';

  @override
  String get authLegalPrefix => '继续即表示你接受';

  @override
  String get authTermsOfUse => '使用条款';

  @override
  String get authLegalAnd => '及';

  @override
  String get authPrivacyPolicy => '隐私政策';

  @override
  String get authLegalSuffix => '。';

  @override
  String get authSignInTab => '登录';

  @override
  String get authSignUpTab => '注册';

  @override
  String get routinesDeleteConfirmTitle => '删除例行事项？';

  @override
  String get routinesDeleteCancel => '取消';

  @override
  String get routinesDeleteConfirmButton => '删除';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ 今天已完成“$name”';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '“$name”已删除';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ “$name”已完成';
  }

  @override
  String get routineReminderChannelName => '例行事项提醒';

  @override
  String get routineReminderChannelDesc => '你的例行事项每日提醒';

  @override
  String get routineReminderTitle => '例行事项时间到了';

  @override
  String get routineReminderBodyCalm => '温柔提醒：你的例行事项在等你，准备好时再开始。';

  @override
  String get routineReminderBodyTough => '别找借口。现在就完成今天的例行事项。';

  @override
  String get routineReminderBodyStoic => '你能掌控的事：这项例行事项。用心完成它。';

  @override
  String get routineReminderActionDone => '完成';

  @override
  String get logEditTopBarLabel => '记录 · 编辑';

  @override
  String get logEditTitle => '每日记录';

  @override
  String get logEditSearchHint => '搜索分类';

  @override
  String get logEditNoValueYet => '暂无数值';

  @override
  String get logEditNoRecordsYet => '暂无记录';

  @override
  String get logEditSaveButton => '保存';

  @override
  String get logEditCancelButton => '取消';

  @override
  String get logEditTextLabel => '文本';

  @override
  String get lifeMilestoneCancelButton => '取消';

  @override
  String get lifeMilestoneAddButton => '添加';

  @override
  String get healthBodyLastMeasurementMeta => '最近测量 · 今天早上 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '最近更新 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '数值';

  @override
  String get healthBloodworkSaveButton => '保存';

  @override
  String get financeBudgetMonthHeader => '本月 · 4 月';

  @override
  String get financeSubsRoleTagFinance => '财务';

  @override
  String get financeSubsSectionActive => '使用中 · 5';

  @override
  String get financeSubsSectionUnused => '未使用 · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => '生活设置';

  @override
  String get onboardingFlowSkip => '跳过';

  @override
  String get onboardingFlowNext => '下一步';

  @override
  String get onboardingFlowBuilding => '正在构建…';

  @override
  String get onboardingFlowLifeIdentityTitle => '你想成为怎样的人？';

  @override
  String get onboardingFlowLifeIdentitySubtitle => '描述你努力想成为的那个人。';

  @override
  String get onboardingFlowLifeIdentityHint => '例如：一个自律、经济独立、按自己的方式生活的创作者。';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => '身份标签';

  @override
  String get onboardingFlowLifeDomainTitle => '生活优先事项';

  @override
  String get onboardingFlowLifeDomainSubtitle => '评估各领域对你的重要程度（1–5）。';

  @override
  String get onboardingFlowLifeDomainHealth => '健康';

  @override
  String get onboardingFlowLifeDomainFinance => '财务';

  @override
  String get onboardingFlowLifeDomainEducation => '学习';

  @override
  String get onboardingFlowLifeDomainRelationships => '人际关系';

  @override
  String get onboardingFlowLifeDomainMindset => '心态';

  @override
  String get onboardingFlowLifeDomainFreedom => '自由';

  @override
  String get onboardingFlowLifeVisionTitle => '长期愿景';

  @override
  String get onboardingFlowLifeVisionSubtitle => '添加不同时间跨度的目标。';

  @override
  String get onboardingFlowLifeAddGoal => '添加目标';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '期限';

  @override
  String get onboardingFlowLifeGoalTitleLabel => '标题';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '可衡量的目标';

  @override
  String get onboardingFlowLifeGoalTargetHint => '例如：净资产 10 万美元';

  @override
  String get onboardingFlowCancel => '取消';

  @override
  String get onboardingFlowAdd => '添加';

  @override
  String get onboardingFlowLifeDirectionTitle => '战略方向';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '今年什么在引导你的决策？';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '今年的主要重点';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '例如：通过创业实现经济独立';

  @override
  String get onboardingFlowLifeChangeLabel => '必须改变的事';

  @override
  String get onboardingFlowLifeChangeHint => '例如：不再拖延深度工作时段';

  @override
  String get onboardingFlowLifeAlignmentTitle => '目标一致度规则';

  @override
  String get onboardingFlowLifeAlignmentSubtitle => '什么样的一天才算与目标一致？';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '至少完成 1 项关键任务';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '记录 3 小时以上的高效工作';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '遵循每日例行安排';

  @override
  String get onboardingFlowLifeAlignmentCustom => '自定义规则';

  @override
  String get onboardingFlowLifeFinishButton => '完成生活设置';

  @override
  String get onboardingFlowEducationAppBarTitle => '学习设置';

  @override
  String get onboardingFlowEducationFocusTitle => '当前重点';

  @override
  String get onboardingFlowEducationFocusSubtitle => '你目前最主要的教育或职业目标是什么？';

  @override
  String get onboardingFlowEducationFocusUniversity => '大学';

  @override
  String get onboardingFlowEducationFocusExam => '考试';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => '转行';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => '技能培养';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '兴趣标签';

  @override
  String get onboardingFlowEducationWeeklyTarget => '每周目标';

  @override
  String get onboardingFlowEducationItemsTitle => '学习主题';

  @override
  String get onboardingFlowEducationItemsSubtitle => '添加你正在学习的课程、阅读的书籍或进行的项目。';

  @override
  String get onboardingFlowEducationAddItem => '添加主题';

  @override
  String get onboardingFlowEducationAddItemHint => '例如：微积分 101、Python 训练营';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '每周可用时间';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle => '哪些天可以学习？';

  @override
  String get onboardingFlowDayMonday => '星期一';

  @override
  String get onboardingFlowDayTuesday => '星期二';

  @override
  String get onboardingFlowDayWednesday => '星期三';

  @override
  String get onboardingFlowDayThursday => '星期四';

  @override
  String get onboardingFlowDayFriday => '星期五';

  @override
  String get onboardingFlowDaySaturday => '星期六';

  @override
  String get onboardingFlowDaySunday => '星期日';

  @override
  String get onboardingFlowEducationScheduleTitle => '日程构建器';

  @override
  String get onboardingFlowEducationScheduleSubtitle => '我们已将每周分钟数平均分配，可按需要调整。';

  @override
  String get onboardingFlowEducationScheduleEmpty => '尚未创建日程。';

  @override
  String get onboardingFlowEducationReviewTitle => '检查并创建';

  @override
  String get onboardingFlowEducationReviewSubtitle => '你的学习环境已准备就绪。';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '重点';

  @override
  String get onboardingFlowEducationReviewActiveItems => '进行中的主题';

  @override
  String get onboardingFlowEducationFinishButton => '完成设置';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '当前价值（\$）';

  @override
  String get templatesLibraryTitle => '模板库';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return '模板 · $domain';
  }

  @override
  String get templatesScratchRoutine => '从零创建例行事项';

  @override
  String get templatesReadyHeading => '现成模板';

  @override
  String get templatesRecommendCta => '不知道从哪里开始？让我推荐一个有科学依据的起点。';

  @override
  String get templatesSearchHint => '搜索模板…';

  @override
  String get templatesDomainAll => '全部';

  @override
  String get templatesNoMatch => '没有匹配的模板';

  @override
  String get templatesNotFoundTitle => '未找到模板';

  @override
  String get templatesNotFoundHeading => '此模板不存在';

  @override
  String templatesIdLabel(Object id) {
    return 'ID：$id';
  }

  @override
  String get templatesSectionDescription => '说明';

  @override
  String get templatesSectionWhy => '为什么选它？';

  @override
  String get templatesSectionContents => '内容';

  @override
  String get templatesSectionEvidence => '科学依据';

  @override
  String get templatesUseCta => '使用此模板';

  @override
  String get templatesCustomizeFirst => '先自定义';

  @override
  String get templatesStartStepByStep => '逐步开始';

  @override
  String templatesAddedToList(Object title) {
    return '✓ “$title”已添加到例行事项列表';
  }

  @override
  String get templatesPlayerTitle => '逐步进行';

  @override
  String get templatesNoSteps => '此模板没有步骤';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return '第 $number 步';
  }

  @override
  String get templatesBack => '返回';

  @override
  String get templatesFinishAddRoutine => '完成并添加到例行事项';

  @override
  String get templatesNextStep => '下一步';

  @override
  String get templatesUniversalTitle => '资料库';

  @override
  String get templatesUniversalSearchHint => '搜索模板、指标组、方案…';

  @override
  String get templatesUniversalEmptyCategory => '此分类暂无内容';

  @override
  String get categoriesTitle => '分类';

  @override
  String get categoriesArchive => '归档';

  @override
  String get categoriesEmptyTitle => '暂无分类';

  @override
  String get categoriesEmptyMessage => '添加第一个分类以开始。';

  @override
  String get categoriesSearchHint => '搜索分类';

  @override
  String get categoriesNoMatchTitle => '没有匹配项';

  @override
  String get categoriesNoMatchMessage => '请尝试其他搜索词。';

  @override
  String get categoriesInactive => '未启用';

  @override
  String get categoriesBuiltIn => '内置';

  @override
  String get categoriesUnarchived => '分类已取消归档';

  @override
  String get categoriesArchived => '分类已归档';

  @override
  String get categoriesActionFailed => '操作失败';

  @override
  String get categoriesLoadFailedTitle => '无法加载分类';

  @override
  String get categoriesTryAgain => '请重试。';

  @override
  String get categoriesNewCategory => '新建分类';

  @override
  String get categoriesFieldTitle => '标题';

  @override
  String get categoriesFieldType => '类型';

  @override
  String get categoriesTypeBoolean => '是/否（完成 / 未完成）';

  @override
  String get categoriesTypeNumeric => '数值（kg、分钟、₺、次数）';

  @override
  String get categoriesTypeText => '文本';

  @override
  String get categoriesTypeScale => '量表（1–10、0–5）';

  @override
  String get categoriesFieldUnit => '单位';

  @override
  String get categoriesFieldMin => '最低';

  @override
  String get categoriesFieldMax => '最高';

  @override
  String get categoriesFieldColor => '颜色';

  @override
  String get categoriesFieldIcon => '图标';

  @override
  String get categoriesCancel => '取消';

  @override
  String get categoriesCreate => '创建';

  @override
  String get categoriesNameRequired => '请填写名称';

  @override
  String get categoriesNameTaken => '名称已被使用';

  @override
  String get categoriesCreated => '分类已创建';

  @override
  String get categoriesCreateFailed => '无法创建分类';

  @override
  String get categoriesTypeShortBoolean => '是/否';

  @override
  String get categoriesTypeShortScale => '量表';

  @override
  String get categoriesTypeShortNumeric => '数值';

  @override
  String get categoriesDetailFallback => '分类';

  @override
  String get categoriesNotFound => '未找到分类';

  @override
  String categoriesDetailHeader(Object title) {
    return '分类 · $title';
  }

  @override
  String get categoriesSectionDetails => '详情';

  @override
  String get categoriesActive => '已启用';

  @override
  String get categoriesSave => '保存';

  @override
  String get categoriesSectionLogs => '记录条目';

  @override
  String get categoriesNoEntries => '暂无条目。';

  @override
  String get categoriesSectionPlans => '计划';

  @override
  String get categoriesAddPlan => '添加计划';

  @override
  String get categoriesNoPlans => '暂无计划。';

  @override
  String get categoriesYes => '是';

  @override
  String get categoriesNo => '否';

  @override
  String categoriesSourceLabel(Object source) {
    return '来源：$source';
  }

  @override
  String get categoriesFilterAll => '全部';

  @override
  String get categoriesCadenceDaily => '每日';

  @override
  String get categoriesCadenceWeekly => '每周';

  @override
  String get categoriesCadenceMonthly => '每月';

  @override
  String get categoriesCadenceYearly => '每年';

  @override
  String get categoriesFilterWithNotes => '含备注';

  @override
  String get categoriesFilterRecent => '最近';

  @override
  String get categoriesFilter7d => '7 天';

  @override
  String get categoriesFilter30d => '30 天';

  @override
  String get categoriesFilter90d => '90 天';

  @override
  String get categoriesSummaryCount => '条目';

  @override
  String get categoriesSummaryTotal => '总计';

  @override
  String get categoriesSummaryAvg => '平均';

  @override
  String get categoriesNewEntry => '新建条目';

  @override
  String get categoriesEditEntry => '编辑条目';

  @override
  String get categoriesPickDate => '选择日期';

  @override
  String get categoriesCompleted => '已完成';

  @override
  String get categoriesFieldNote => '备注';

  @override
  String get categoriesFieldSource => '来源';

  @override
  String get categoriesDeleteConfirmTitle => '删除分类？';

  @override
  String get categoriesDeleteConfirmBody => '此分类下的全部条目将被删除。';

  @override
  String get categoriesDelete => '删除';

  @override
  String get categoriesNewPlan => '新建计划';

  @override
  String get categoriesEditPlan => '编辑计划';

  @override
  String get categoriesFieldCadence => '频率';

  @override
  String get categoriesFieldDetailOptional => '详情（可选）';

  @override
  String get categoriesDeletePlanTitle => '删除计划？';

  @override
  String get categoriesDeletePlanBody => '此计划将被永久删除。';

  @override
  String onboardingStepOf(Object step, Object total) {
    return '第 $step / $total 步';
  }

  @override
  String get onboardingBack => '返回';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingInitialize => '初始化 LifeOS';

  @override
  String get onboardingOptionalSuffix => '（可选）';

  @override
  String get onboardingStepActorTitle => '主角';

  @override
  String get onboardingStepActorSubtitle => '你的身体指标是 LifeOS 计算各项指标的基础。';

  @override
  String get onboardingGenderLabel => '性别';

  @override
  String get onboardingGenderMale => '男';

  @override
  String get onboardingGenderFemale => '女';

  @override
  String get onboardingAgeLabel => '年龄';

  @override
  String get onboardingUnitYears => '岁';

  @override
  String get onboardingHeightLabel => '身高';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => '体重';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => '引擎';

  @override
  String get onboardingStepEngineSubtitle =>
      '现患疾病、药物和补充剂，用于让 AI 建议更安全、更符合个人情况。';

  @override
  String get onboardingConditionsLabel => '疾病';

  @override
  String get onboardingConditionsHint => '例如：哮喘、高血压';

  @override
  String get onboardingMedicationsLabel => '正在使用的药物';

  @override
  String get onboardingMedicationNamePlaceholder => '药物名称';

  @override
  String get onboardingMedicationDosePlaceholder => '剂量（例如：10 mg）';

  @override
  String get onboardingMedicationFreqPlaceholder => '频率（例如：每天 1 次）';

  @override
  String get onboardingSupplementsLabel => '补充剂';

  @override
  String get onboardingSupplementNamePlaceholder => '补充剂名称';

  @override
  String get onboardingSupplementFreqPlaceholder => '频率（例如：每天）';

  @override
  String get onboardingAllergiesLabel => '过敏';

  @override
  String get onboardingAllergiesHint => '例如：花生、青霉素';

  @override
  String get onboardingStepMotionTitle => '运动';

  @override
  String get onboardingStepMotionSubtitle => '设定活动基线，以及能稳定训练的日期。';

  @override
  String get onboardingActivityLevelLabel => '活动水平';

  @override
  String get onboardingActivitySedentary => '久坐';

  @override
  String get onboardingActivitySedentaryDesc => '办公工作，大部分时间坐着。';

  @override
  String get onboardingActivityLight => '轻度活跃';

  @override
  String get onboardingActivityLightDesc => '每周 1–3 次轻度运动。';

  @override
  String get onboardingActivityModerate => '中度活跃';

  @override
  String get onboardingActivityModerateDesc => '每周 3–5 次中等强度运动。';

  @override
  String get onboardingActivityVery => '高度活跃';

  @override
  String get onboardingActivityVeryDesc => '每周 6 次以上高强度运动。';

  @override
  String get onboardingActivitySuper => '极度活跃';

  @override
  String get onboardingActivitySuperDesc => '运动员 / 体力工作者。';

  @override
  String get onboardingWorkoutDaysLabel => '训练日期';

  @override
  String get onboardingDayMon => '一';

  @override
  String get onboardingDayTue => '二';

  @override
  String get onboardingDayWed => '三';

  @override
  String get onboardingDayThu => '四';

  @override
  String get onboardingDayFri => '五';

  @override
  String get onboardingDaySat => '六';

  @override
  String get onboardingDaySun => '日';

  @override
  String get onboardingStepRechargeTitle => '充电';

  @override
  String get onboardingStepRechargeSubtitle => '优质睡眠是其他所有指标的基础。';

  @override
  String get onboardingSleepTargetLabel => '目标睡眠时长';

  @override
  String get onboardingUnitHours => '小时';

  @override
  String get onboardingScheduleLabel => '日程';

  @override
  String get onboardingBedtimeLabel => '就寝时间';

  @override
  String get onboardingWakeUpLabel => '起床';

  @override
  String get onboardingStepNorthStarTitle => '北极星';

  @override
  String get onboardingStepNorthStarSubtitle => '选择方向，剩下的交给我们计算。';

  @override
  String get onboardingGoalLose => '减重';

  @override
  String get onboardingGoalLoseDesc => '持续热量缺口，同时保留瘦体重。';

  @override
  String get onboardingGoalMaintain => '保持';

  @override
  String get onboardingGoalMaintainDesc => '保持体重稳定，关注表现和恢复。';

  @override
  String get onboardingGoalGain => '增重';

  @override
  String get onboardingGoalGainDesc => '通过热量盈余促进肌肉增长。';

  @override
  String get onboardingDailyFuelLabel => '你的每日能量';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => '蛋白质';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => '设置新密码';

  @override
  String get resetPasswordBody => '为你的账户输入新密码。';

  @override
  String get resetPasswordSubmit => '更新密码';

  @override
  String get resetPasswordSuccess => '密码已更新。';

  @override
  String get resetPasswordFailed => '无法更新密码，请重试。';

  @override
  String get authErrorOffline => '你处于离线状态，请检查网络后重试。';

  @override
  String get authErrorRateLimited =>
      '短时间内尝试次数过多。为保护账户，我们会暂停新的尝试几分钟。请检查地址和密码后再试；已请求的邮件最多可能需要一小时才能送达。';

  @override
  String get authErrorRateLimitedMail =>
      '短时间内请求的邮件过多。为保护账户，我们会暂停新的请求一段时间。请查看收件箱和垃圾邮件文件夹；稍后即可重新请求邮件，最迟一小时内。';

  @override
  String get authErrorEmailUnconfirmed => '请先确认邮箱再登录。';

  @override
  String get authErrorRecoveryExpired => '此重置链接已过期或已使用，请申请新链接。';

  @override
  String get authErrorSessionExpired => '会话已过期，请重新登录。';

  @override
  String get authErrorSessionEnded => '你已退出登录。你的记录仍保存在这部手机上。登录同一账号即可查看。';

  @override
  String get authErrorSessionChanged => '会话已更改，请打开新的重置链接以继续。';

  @override
  String get authErrorUnavailable => '无法完成此请求，请重试。';

  @override
  String get authErrorCaptchaFailed => '安全验证未通过，请重试。';

  @override
  String get authCaptchaLabel => '安全验证';

  @override
  String get authCheckEmailTitle => '请查收邮件';

  @override
  String authCheckEmailBody(Object email) {
    return '如果 $email 可用于新账户，确认链接正在发送中。打开链接即可完成账户设置。已用这个地址注册过账户？请登录或重置密码。';
  }

  @override
  String get authCheckEmailResend => '重新发送邮件';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds 秒后可重新发送';
  }

  @override
  String get authCheckEmailResent => '如果此地址可以接收链接，链接正在发送中。';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return '请先确认 $email：打开我们发送的邮件中的链接。如果没有收到或已过期，请在下方重新获取。';
  }

  @override
  String get authCheckEmailChange => '使用其他地址';

  @override
  String get authLinkWorking => '正在打开链接…';

  @override
  String get authLinkSwitchTitle => '要切换账号吗？';

  @override
  String authLinkSwitchBody(Object email) {
    return '你已登录 $email。此链接会打开它所发送到的账号，并在这部手机上退出当前账号。仅当这封邮件是你本人申请的，才打开它。';
  }

  @override
  String get authLinkSwitchConfirm => '打开链接';

  @override
  String get authLinkConfirmedTitle => '邮箱已确认';

  @override
  String authLinkConfirmedBody(Object email) {
    return '你已登录 $email。';
  }

  @override
  String get authLinkFailedTitle => '此链接无法使用';

  @override
  String get authLinkExpired => '链接已过期或已使用。如果邮箱已确认，直接登录即可；否则请给自己发送一封新邮件。';

  @override
  String get authLinkDamaged =>
      '链接不完整、已损坏或并非来自 LifeOS。请直接从我们的邮件中打开，或给自己发送一封新邮件。';

  @override
  String get authLinkSendConfirmation => '发送新的确认邮件';

  @override
  String get authLinkSendReset => '发送新的重置邮件';

  @override
  String authLinkSent(Object email) {
    return '如果 $email 有待处理的账号，新邮件很快就会送达。';
  }

  @override
  String get authErrorNotInThisVersion => '此版本暂不支持账号登录。你的数据仍保存在这部手机上。';

  @override
  String get onb2HeroTitle => '洞察你整个生活的 AI。';

  @override
  String get onb2HeroTitleNoAi => '你的整个生活，尽在一处。';

  @override
  String get onb2HeroQuote => '本地记录，手动记录可离线使用。';

  @override
  String get onb2Proof1T => '本地记录';

  @override
  String get onb2Proof1D => '在设备上保存每日记录。云同步为可选功能。';

  @override
  String get onb2Proof2T => '无需账户';

  @override
  String get onb2Proof2D => '无需邮箱，从第一秒起即可完整使用。';

  @override
  String get onb2Proof3T => '经你批准的 AI';

  @override
  String get onb2Proof3D => '在线 AI 可用时，在发送前检查准确文本及具名提供方。';

  @override
  String get onb2Disclaimer => 'LifeOS 不是医疗应用，不进行诊断或治疗。展示的模式仅为相关性，不代表因果关系。';

  @override
  String get onb2DisclaimerAck => '明白了';

  @override
  String get onb2Start => '开始使用';

  @override
  String get onboardingPhoneEnough => '无需智能手表，LifeOS 可通过手机数据和手动记录完整运行。';

  @override
  String get onboardingAhaExampleTag => '洞察示例';

  @override
  String get onboardingAhaExampleInsight => '在你睡眠不足 6 小时的那些周里，支出会增加 23%。';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS 会在你选择记录的数据中寻找关联。这只是说明性示例，并非预测；发现模式需要足够的重叠数据，无法保证一定发现。';

  @override
  String get onb2IntentTitle => '你现在最想改善什么？';

  @override
  String get onb2IntentSub => '选择一项，你的数字分身从这里开始。之后随时可更改。';

  @override
  String get onb2IntentSleep => '改善睡眠';

  @override
  String get onb2IntentSleepD => '节律 + 休息';

  @override
  String get onb2IntentEnergy => '更多精力';

  @override
  String get onb2IntentEnergyD => '运动 + 营养';

  @override
  String get onb2IntentMoney => '掌控财务';

  @override
  String get onb2IntentMoneyD => '预算 + 储蓄';

  @override
  String get onb2IntentFocus => '专注与学习';

  @override
  String get onb2IntentFocusD => '深度工作';

  @override
  String get onb2IntentHabit => '坚持习惯';

  @override
  String get onb2IntentHabitD => '例行事项 + 连续记录';

  @override
  String get onb2IntentBalance => '整体平衡';

  @override
  String get onb2IntentBalanceD => '各方面兼顾';

  @override
  String get onb2SkipForNow => '暂时跳过';

  @override
  String get onb2Continue => '继续';

  @override
  String get onb2ContextTitle => '几个简单的问题。';

  @override
  String get onb2ContextSub => '复杂信息（药物、身体指标）留到首次使用相关功能时再填写。';

  @override
  String get onb2BedtimeQ => '你通常几点睡觉？';

  @override
  String get onb2BedBefore22 => '22:00 之前';

  @override
  String get onb2BedAfter01 => '01:00 之后';

  @override
  String get onb2WakeQ => '目标起床时间？';

  @override
  String get onb2WakeVariable => '不固定';

  @override
  String get onb2SleepTargetLabel => '目标睡眠';

  @override
  String get onb2SkipStep => '跳过';

  @override
  String get onb2TwinForming => '你的数字分身正在形成。';

  @override
  String get onb2TwinFormingSub => '根据你的选择，编织一个切实的起点。';

  @override
  String get onb2SeedRoutineSub => '3 个步骤 · 每天';

  @override
  String get onb2SeedTrackingT => '追踪已就绪';

  @override
  String get onb2SeedTrackingD => '快速添加和手动记录';

  @override
  String get onb2SeedInsightT => '首个洞察目标';

  @override
  String get onb2SeedInsightD => '用 14 天的数据发现首个模式';

  @override
  String get onb2Ready => '就绪';

  @override
  String get onb2RoutineSleep => '晚间放松';

  @override
  String get onb2RoutineEnergy => '晨间活力例行安排';

  @override
  String get onb2RoutineMoney => '晚间支出记录';

  @override
  String get onb2RoutineFocus => '深度专注时段';

  @override
  String get onb2RoutineHabit => '每日锚点例行安排';

  @override
  String get onb2RoutineBalance => '晚间平衡例行安排';

  @override
  String get onb2FirstTouchTitle => '今天，只需点一下。';

  @override
  String get onb2FirstTouchSub => '记录饮水，你的数字分身从这里开始学习。';

  @override
  String get onb2WaterCup => '一杯水';

  @override
  String get onb2WaterHint => '边喝边记录 · 目标 2.5 L';

  @override
  String get onb2FirstLogCelebrate => '点按“继续”时将保存所选的量。';

  @override
  String get onb2WaterRecorded => '此数量已记录，继续不会重复添加。';

  @override
  String get onb2DoLater => '稍后再做';

  @override
  String get onb2NotifTitle => '想为晚间例行事项设置提醒吗？';

  @override
  String get onb2NotifSub => '用导师的语气，每天最多 1 次，随时可关闭。';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · 导师';

  @override
  String get onb2NotifFootnote => '没有骚扰，仅在例行事项的时间温柔提醒一次。';

  @override
  String get privacyHookPermissionMicro => '提醒在设备上安排，相关信息不会离开设备。';

  @override
  String get onb2NotifDecline => '暂时不用';

  @override
  String get onb2NotifAccept => '提醒我';

  @override
  String get onb2PaywallTitle => '三个领域，一个应用？';

  @override
  String get onb2PaywallSub => '健康、财务与学习汇聚一处。从免费版开始，探索 Premium 选项。';

  @override
  String get onb2FreeFeatures => '5 大领域 · 快速添加 · 每周摘要 · 5 项进行中的例行事项';

  @override
  String get onb2ProFeatures => '更多例行事项 · 可用时选择在线 AI，每次请求前批准文本 · 跨领域模式 · 月度摘要';

  @override
  String get onb2ProFeaturesNoAi => '更多例行事项 · 跨领域模式 · 月度摘要';

  @override
  String get onb2ContinueFree => '继续使用免费版';

  @override
  String get onb2TryPro => '探索 Premium';

  @override
  String get todayNowKickerRoutine => '现在 · 例行事项';

  @override
  String get todayNowKickerBreak => '现在 · 深呼吸';

  @override
  String get todayNowKickerEvening => '现在 · 一天结束';

  @override
  String get todayNowMoodSub => '午间记录 · 10 秒';

  @override
  String get todayNowEveningTitle => '用 5 分钟讲述今天。';

  @override
  String get todayNowEveningSub => 'Z-Report · 语音或文字';

  @override
  String get todayNowStartZ => '开始 Z-Report';

  @override
  String get todayNowTomorrow => '明天';

  @override
  String get todayNowComplete => '完成';

  @override
  String get todayNowSnooze => '稍后';

  @override
  String get todayNowAllDone => '今天全部完成，看看领域脉动吧。';

  @override
  String get todayNowTodayTag => '今天';

  @override
  String get todaySectionPulse => '领域脉动';

  @override
  String get todayArchiveRow => '归档——过去的日子';

  @override
  String get pw2Hero => '健康、财务与学习，一个数字分身。';

  @override
  String get pw2HeroSub => '免费版将继续提供。Premium 增加分析和连接功能。';

  @override
  String get pw2TableTitle => '如实对比';

  @override
  String get pw2RowDomains => '5 大领域基础追踪';

  @override
  String get pw2RowQuickAdd => '快速添加';

  @override
  String get pw2RowWeekly => '每周摘要';

  @override
  String get pw2RowRoutines => '进行中的例行事项';

  @override
  String get pw2RowTrackers => '自定义测量';

  @override
  String get pw2RowAiJournal => '可用时选择在线 AI 日记分析';

  @override
  String get pw2RowCross => '跨领域相关性';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => '每月摘要';

  @override
  String get pw2RowVoiceZ => '语音 Z-Report';

  @override
  String get pw2RowAnalytics => '高级分析';

  @override
  String get pw2RowExport => '数据导出';

  @override
  String get pw2TrialTitle => '14 天试用 · 各阶段说明';

  @override
  String get pw2TrialNoSurprise => '没有意外，日期清晰。';

  @override
  String get pw2TrialN1T => '今天 · 完整访问';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · 全部 Pro 功能';
  }

  @override
  String get pw2TrialN2T => '第 12 天 · 仍然免费';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 还剩 2 天，可随时在商店取消';
  }

  @override
  String get pw2TrialN3T => '第 14 天 · 开始计费';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 若未取消，商店将扣费';
  }

  @override
  String get pw2TrialCta => '免费试用 14 天';

  @override
  String get pw2OfferConfirmationNote => '确认前，商店会显示价格、计费条款及你可享用的优惠。';

  @override
  String get pw2GoPro => '升级至 Premium';

  @override
  String get pw2AlreadyPremium => '你已是 Premium 用户';

  @override
  String get pw2CheckingAccount => '正在核对此账户的购买记录…';

  @override
  String get pw2CheckFailed => '无法核对此账户的购买记录，因此你拥有的权益可能暂时不会显示在这里。请检查网络连接后重试。';

  @override
  String get restoreRefusedOtherAccount => '此购买属于另一个 LifeOS 账户。请登录该账户后使用。';

  @override
  String get restoreRefusedSignIn => '请登录你的 LifeOS 账户，然后重新恢复购买。';

  @override
  String get restoreRefusedNotConfirmed => '商店未确认此账户有有效的购买。';

  @override
  String get restoreRefusedUnreachable => '目前无法核实此购买。没有任何更改。请稍后重试。';

  @override
  String get onb2PlusActive => '你的 Plus 方案已生效';

  @override
  String get paywallPlusTitle => '你正在使用 Plus 方案，其中包括：';

  @override
  String get paywallPlusOther =>
      '其他功能属于 Premium。如需切换，请在商店中取消 Plus。到期后，你可以在这里开通 Premium。';

  @override
  String get paywallManageSubscription => '管理订阅';

  @override
  String get pw2GoPlus => '升级至 Plus';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/月 · 自动续订 · 随时可取消';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/年 · 自动续订 · 随时可取消';
  }

  @override
  String get pw2PeriodMonthly => '每月';

  @override
  String get pw2PeriodYearly => '每年';

  @override
  String pw2YearlySavings(Object percent) {
    return '节省 $percent%';
  }

  @override
  String get pw2YearlyTrialNote => '免费试用适用于月度方案，年度方案将立即开始。';

  @override
  String get pw2NoTrialNote => '此产品不提供试用，但免费版始终完整且不限量。你可以先试用免费版。';

  @override
  String get pw2StoreFailMsg => '无法连接商店，价格未加载，请检查网络。';

  @override
  String get pw2CtaWaitsPrice => '价格加载后启用';

  @override
  String get pw2FreeWorks => '即使价格加载失败，免费版也始终可以完整使用。';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 => '你的方案不会自动启用云同步。可选连接需在设置中单独管理。';

  @override
  String get paywallFreeTierPromise => '免费版不会突然被取消，今天免费的功能将继续免费。';

  @override
  String get twinStateEmpty => '我们刚认识。你提供的记录越多，我就越清晰。';

  @override
  String get twinStateSparse => '我正在逐渐成形，再给我几天。';

  @override
  String get twinStateRich => '现在我很了解你了，有什么想问的吗？';

  @override
  String get twinStateDormant => '我在这里等你，准备好了再回来。';

  @override
  String get twinLabel => '你的数字分身';

  @override
  String get healthConnectTitle => '连接健康数据';

  @override
  String healthConnectBody(String source) {
    return '从 $source 读取你允许的步数、睡眠和训练数据。可在设备健康设置中控制访问权限。';
  }

  @override
  String get healthConnectCta => '连接';

  @override
  String get healthConnectConnected => '已连接';

  @override
  String get healthConnectAppleRequestCompleted => '访问请求已完成';

  @override
  String get healthConnectAppleReadAccessHint =>
      '请在 Apple Health 中管理读取权限。LifeOS 无法检查你允许了哪些数据类型。';

  @override
  String get healthConnectSyncNow => '立即同步';

  @override
  String get healthConnectSyncing => '正在同步…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return '今天 $_temp0 步';
  }

  @override
  String get healthConnectDenied => '需要权限，请在设置中启用健康数据访问。';

  @override
  String get healthPhoneEnough => '没有可穿戴设备？LifeOS 仅使用手机也能完整运行。';

  @override
  String get privacyHook2 => '在一处追踪健康、习惯和例行事项。健康数据访问与云同步均为可选，功能可用性取决于设备和权限。';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => '已根据健康数据自动完成';

  @override
  String get healthCoachEmpty => '随着你记录数据，教练将在这里开始提供指导。';

  @override
  String get healthReadinessEmptyHint =>
      '连接 Apple Health 或添加记录，你的准备状态评分与指标会根据真实数据在这里逐渐形成。';

  @override
  String get healthEmptyToday => '今天暂无条目，添加记录后会显示在这里。';

  @override
  String get healthEmptyWorkout => '尚未记录训练。';

  @override
  String get healthEmptyNutrition => '尚未记录餐食。';

  @override
  String get healthEmptySleep => '尚未记录睡眠。';

  @override
  String get healthEmptyMedication => '尚未记录药物或补充剂。';

  @override
  String get healthEmptyBloodwork => '尚未记录血液检查。';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes 分钟 · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return '蛋白质 $p · 碳水 $c · 脂肪 $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '睡眠 $hours 小时 $minutes 分钟';
  }

  @override
  String get healthHubWorkoutLogTitle => '记录一次训练';

  @override
  String get healthHubWorkoutLogSub => '力量或有氧训练，记录时长和热量';

  @override
  String get healthHubNutritionLogTitle => '记录一餐';

  @override
  String get healthHubNutritionLogSub => '记录餐食热量和宏量营养素，不进行估算';

  @override
  String get healthEmptyMeasurementHistory => '尚未记录测量数据。';

  @override
  String get healthEmptyLogCta => '添加记录';

  @override
  String get chronicTitle => '慢性病追踪';

  @override
  String get chronicIntro => '适合定期记录药物、测量或血液检查的人，让信息汇聚一处。';

  @override
  String chronicMedsCount(String count) {
    return '正在使用的药物：$count';
  }

  @override
  String get chronicEmptyMeds => '尚无正在使用的药物，点按添加。';

  @override
  String chronicMeasurementsLast(String date) {
    return '最近测量：$date';
  }

  @override
  String get chronicEmptyMeasurements => '尚无测量记录，点按添加。';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已记录 $_temp0 组检查 · 最近：$date';
  }

  @override
  String get chronicEmptyBloodwork => '尚无血液检查记录，点按添加第一组检查。';

  @override
  String get healthChronicRowTitle => '慢性病追踪';

  @override
  String get healthChronicRowSub => '在一处追踪药物、测量和血液检查';

  @override
  String get educationMentorEmpty => '随着你记录学习，导师将在这里开始提供指导。';

  @override
  String get educationMentorRoleTag => '导师';

  @override
  String get educationHeroEmptyHint => '随着学习时间记录增加，这里会显示每周总计和每日明细。';

  @override
  String get educationEmptyToday => '今天尚无学习记录。';

  @override
  String get educationEmptyCourses => '你尚未添加课程。';

  @override
  String get educationEmptyBooks => '你尚未添加书籍。';

  @override
  String get educationEmptyPomodoro => '尚无番茄钟记录。';

  @override
  String get educationEmptyPlan => '尚无每周计划。';

  @override
  String get educationEmptyReview => '回顾需要至少几天的学习数据。';

  @override
  String get educationEmptyAddCta => '添加任务 / 模板';

  @override
  String get miscVehicleEmpty => '你还没有添加车辆。添加后，可在一处追踪燃油、保养和费用。';

  @override
  String get miscVehicleEmptyCta => '添加车辆';

  @override
  String get healthBloodworkEmpty => '尚未添加血液检查。输入检查结果后，这里会显示指标、参考范围和趋势。';

  @override
  String get healthVitalsEmptyMessage =>
      '连接 Apple Health 或 Health Connect 后，或手动记录数据时，这里会显示生命体征。';

  @override
  String get healthBodyMeasurementsEmpty =>
      '尚无身体测量数据。记录首次测量后，这里会显示体重、腰围、体脂和肌肉趋势。';

  @override
  String get weeklyEssenceEmpty => '目前还没有足够数据生成每周摘要。追踪心情、专注和习惯后，本周要点会显示在这里。';

  @override
  String get weeklyReflectionEmpty => '尚无反思。积累足够日记后，这里会显示每周摘要。';

  @override
  String get mealBreakfast => '早餐';

  @override
  String get mealLunch => '午餐';

  @override
  String get mealDinner => '晚餐';

  @override
  String get mealSnack => '加餐';

  @override
  String get mealPreWorkout => '训练前';

  @override
  String get mealPostWorkout => '训练后';

  @override
  String get healthLogWorkoutTitle => '记录训练';

  @override
  String get healthLogCardioTitle => '记录有氧运动';

  @override
  String get healthLogMealTitle => '记录餐食';

  @override
  String get healthLogVitalTitle => '记录测量';

  @override
  String get healthLogSheetSubtitle => '仅保存你输入的内容，不进行估算。';

  @override
  String get healthFieldName => '名称（可选）';

  @override
  String get healthFieldDurationMin => '时长（分钟）';

  @override
  String get healthFieldCaloriesKcal => '热量（kcal）';

  @override
  String get healthFieldActivityName => '活动';

  @override
  String get healthFieldDistanceKm => '距离（km，可选）';

  @override
  String get healthFieldProteinG => '蛋白质（g）';

  @override
  String get healthFieldCarbsG => '碳水化合物（g）';

  @override
  String get healthFieldFatG => '脂肪（g）';

  @override
  String get healthFieldValue => '数值';

  @override
  String get healthLogSave => '保存';

  @override
  String get healthLogPositiveNumber => '请输入大于 0 的数字';

  @override
  String get healthLogSavedSnack => '已保存';

  @override
  String get healthLogFailedSnack => '无法保存，未写入任何内容，请重试。';

  @override
  String get commonNotSavedSnack => '无法应用，未发生更改。请重试。';

  @override
  String get healthVitalRestingHr => '静息心率';

  @override
  String get healthVitalSystolic => '收缩压';

  @override
  String get healthVitalDiastolic => '舒张压';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => '活动度';

  @override
  String get healthTrainingTypeOther => '其他';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 次训练 · $minutes 分钟';
  }

  @override
  String get healthBodyCompAllMeasurements => '全部测量';

  @override
  String healthBodyCompLatest(String date) {
    return '最近：$date';
  }

  @override
  String get healthStatWaist => '腰围';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 餐',
      one: '1 餐',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => '上一周';

  @override
  String get weeklyNextWeek => '下一周';

  @override
  String get weeklyMetricSleep => '平均睡眠';

  @override
  String get weeklyMetricWater => '饮水';

  @override
  String get weeklyMetricFocus => '专注时间';

  @override
  String get monthlySummarySection => '月度摘要';

  @override
  String get weeklyMetricHabits => '习惯';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '完成 $_temp0 次';
  }

  @override
  String get weeklyMetricRoutines => '例行事项完成情况';

  @override
  String get weeklyMetricAlignment => '目标一致度';

  @override
  String get weeklyMetricJournal => '日记条目';

  @override
  String weeklyValueHours(String hours) {
    return '$hours 小时';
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
    return '来自 $start – $end 的笔记';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      '财务自由模拟器使用真实净资产和储蓄数据。在财务中添加资产及每月储蓄后，这里会显示预计何时实现财务自由。';

  @override
  String get lifeProjectMilestonesEmpty => '暂无里程碑。编辑此项目以添加目标。';

  @override
  String get lifeProjectResourcesEmpty => '暂无资源。为此项目添加预算、时间等资源。';

  @override
  String lifeProjectDeadline(String date) {
    return '截止日期：$date';
  }

  @override
  String get alignSuggestPushTask => '推进一项关键任务。';

  @override
  String get alignSuggestFixPhysical => '调整身体相关例行安排。';

  @override
  String get alignSuggestControlSpending => '控制支出。';

  @override
  String get alignSuggestLogGoals => '为长期目标记录一项进展。';

  @override
  String get alignSuggestImproveSleep => '改善睡眠质量。';

  @override
  String get alignSuggestSolidDiscipline => '今天的自律表现不错。';

  @override
  String get alignSuggestStartLogging => '今天记录一件事，评分从你实际记录的内容开始。';

  @override
  String get alignNoDataYet => '暂无数据';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1——偏离方向 · 10——完全一致 · 今天 $score';
  }

  @override
  String get profileChronicDiabetes => '糖尿病';

  @override
  String get profileChronicHypertension => '高血压';

  @override
  String get profileChronicAsthma => '哮喘';

  @override
  String get profileChronicHeart => '心脏疾病';

  @override
  String get profileChronicThyroid => '甲状腺';

  @override
  String get profileChronicOther => '其他';

  @override
  String get profileFieldSelectPlaceholder => '选择…';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupLoadingTitle => '正在加载';

  @override
  String get backupLoadingMessage => '正在准备备份工具…';

  @override
  String get backupToolsUnavailable => '备份工具不可用';

  @override
  String get backupSectionBackup => '备份';

  @override
  String get backupPartialScopeNotice =>
      '仅包含测量分类、测量条目、测量计划、日记条目和删除记录。不包含模块数据库及其他应用数据。这不是完整的 LifeOS 备份。';

  @override
  String get backupLocalFileNotice =>
      '导出的 JSON 文件未加密。它保存在此设备的 LifeOS 内；此屏幕不会分享文件，也不会将其传输至 iCloud 或 Google Drive。卸载应用或丢失设备可能导致此副本丢失。';

  @override
  String get backupExportToFile => '将备份导出为文件';

  @override
  String backupExportedTo(String path) {
    return '已导出至 $path';
  }

  @override
  String backupLastExport(String path) {
    return '上次导出：$path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return '导出时间：$dateTime';
  }

  @override
  String get backupSectionRestore => '恢复';

  @override
  String get backupRestoreMode => '恢复模式';

  @override
  String get backupModeReplace => '替换';

  @override
  String get backupFilePickerUnsupported => '暂不支持文件选择器';

  @override
  String get backupChooseFile => '选择备份文件';

  @override
  String get backupPasteFilePath => '粘贴文件路径';

  @override
  String get backupLoadPreview => '加载预览';

  @override
  String get backupReplaceWarning => '替换会覆盖本地数据。';

  @override
  String get backupRestoreButton => '恢复备份';

  @override
  String get backupPreviewTitle => '预览';

  @override
  String backupPreviewSchema(String version) {
    return '结构版本：$version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return '导出时间：$date';
  }

  @override
  String backupPreviewCategories(int count) {
    return '分类：$count';
  }

  @override
  String backupPreviewEntries(int count) {
    return '条目：$count';
  }

  @override
  String backupPreviewPlans(int count) {
    return '计划：$count';
  }

  @override
  String backupPreviewNotes(int count) {
    return '日记条目：$count';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return '已跳过无效项：$count';
  }

  @override
  String get backupRestoreDialogTitle => '恢复备份？';

  @override
  String get backupRestoreDialogBody => '这将替换本地数据，请确保有安全的备份。';

  @override
  String get backupCancel => '取消';

  @override
  String get backupRestoreConfirm => '恢复';

  @override
  String get backupRestoreCompleted => '恢复完成';

  @override
  String get privacyTitle => '隐私与数据';

  @override
  String get privacyYourDataTitle => '你的数据';

  @override
  String get privacyYourDataBody1 => 'LifeOS 主要将数据存储在你的设备上。';

  @override
  String get privacyYourDataBody2 => '条目、分类、计划和笔记通过应用存储保存在本地。';

  @override
  String get privacyYourDataBody3 =>
      '可选同步、在线 AI、外部数据源和崩溃报告可依据各自的设置或批准，将数据发送给相关提供方。';

  @override
  String get privacySyncTitle => '同步（可选）';

  @override
  String get privacySyncBody1 => '如果为已登录账户启用云同步，支持的测量和条目将复制到该账户。';

  @override
  String get privacySyncBody2 => '同步并非完整备份。更新或删除可能替换各设备上的记录。';

  @override
  String get privacySyncBody3 => '无需启用同步也能使用 LifeOS。';

  @override
  String get privacyBackupTitle => '备份与导出';

  @override
  String get privacyBackupBody1 => '备份工具会导出备份屏幕所列的受支持数据。';

  @override
  String get privacyBackupBody2 => '备份屏幕会显示范围和文件保存位置。导出文件与云同步相互独立。';

  @override
  String get privacyBackupBody3 => '导出文件可能包含敏感信息。';

  @override
  String get privacyLogsTitle => '日志与诊断';

  @override
  String get privacyLogsBody1 => 'LifeOS 在设备上保留技术日志，以帮助诊断问题。';

  @override
  String get privacyLogsBody2 => '本地日志详细程度与发送崩溃报告是两个独立设置。';

  @override
  String get privacyDiagnosticsLogsLabel => '诊断日志';

  @override
  String get privacyVerbosityQuiet => '精简';

  @override
  String get privacyVerbosityNormal => '正常';

  @override
  String get privacyVerbosityVerbose => '详细';

  @override
  String get privacyVerbosityHelp => '精简模式仅记录警告和错误，详细模式会添加更多信息供支持排查。';

  @override
  String get privacyCrashReportsTitle => '崩溃报告';

  @override
  String get privacyCrashReportsBody =>
      '在你明确启用前，不会发送崩溃报告。发送前会移除用户和邮箱字段，但可能保留技术错误背景。之后可再次关闭。';

  @override
  String get privacyCrashReportsToggle => '发送可选崩溃报告';

  @override
  String get privacyControlTitle => '你的控制权';

  @override
  String get privacyControlBody1 => '随时删除或归档数据';

  @override
  String get privacyControlBody2 => '导出或恢复数据';

  @override
  String get privacyControlBody3 => '关闭同步';

  @override
  String get privacyControlBody4 => '清除日志';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get privacyPolicyButton => '查看隐私政策';

  @override
  String get healthConnectAppleHealthDescription => '连接 Apple Health 以自动同步数据';

  @override
  String get healthConnectHealthConnectDescription =>
      '连接 Google Health Connect 以自动同步数据';

  @override
  String healthConnectLastSync(String time) {
    return '上次同步：$time';
  }

  @override
  String get healthConnectDataPermissions => '数据权限';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '未获准访问$metric';
  }

  @override
  String get healthConnectConflictResolutionTitle => '数据冲突处理';

  @override
  String get healthConnectConflictResolutionDescription => '同一指标同时存在手动和自动数据时：';

  @override
  String get healthConnectPreferAutomaticLabel => '优先自动数据（默认）';

  @override
  String get healthConnectPreferAutomaticDescription =>
      '使用可穿戴设备 / API 数据，手动记录保留作参考。';

  @override
  String get healthConnectPreferManualLabel => '优先手动数据';

  @override
  String get healthConnectPreferManualDescription => '两者同时存在时，手动记录覆盖自动数据。';

  @override
  String get healthConnectMetricSteps => '步数';

  @override
  String get healthConnectMetricWorkouts => '训练';

  @override
  String get healthConnectMetricActiveMinutes => '活动分钟数';

  @override
  String get healthConnectMetricSleepDuration => '睡眠时长';

  @override
  String get healthConnectMetricSleepStages => '睡眠阶段';

  @override
  String get healthConnectMetricRestingHeartRate => '静息心率';

  @override
  String get healthConnectMetricHrv => 'HRV（RMSSD）';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => '血压';

  @override
  String get quickAddTitle => '快速添加';

  @override
  String quickAddDateLabel(String date) {
    return '日期：$date';
  }

  @override
  String get quickAddEmptyTitle => '没有置顶分类';

  @override
  String get quickAddEmptyMessage => '将分类置顶以使用快速添加。';

  @override
  String get quickAddAddAllFilled => '添加全部已填项';

  @override
  String get quickAddNothingToAdd => '没有可添加内容';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已添加 $_temp0 条记录';
  }

  @override
  String get quickAddInvalidNumber => '无效数字';

  @override
  String get quickAddNoteTooltip => '备注';

  @override
  String get quickAddDone => '完成';

  @override
  String get quickAddTextLabel => '文本';

  @override
  String get quickAddValueLabel => '数值';

  @override
  String get quickAddNoteLabel => '备注';

  @override
  String quickAddAddedSingle(String title) {
    return '已添加：$title';
  }

  @override
  String get quickAddAddButton => '添加';

  @override
  String get quickAddUndo => '撤销';

  @override
  String get quickAddUndone => '已撤销';

  @override
  String get educationWeeklyReviewCoachEmpty => '随着学习记录增加，导师会根据数据开始提供个人建议。';

  @override
  String get healthScoreEmptyMessage =>
      '准备状态评分根据真实健康数据计算。连接 Apple Health，或记录睡眠、活动、HRV 后，这里会显示评分。';

  @override
  String get healthScoreEmptyCta => '连接健康数据';

  @override
  String get financeDeleteConfirmTitle => '删除？';

  @override
  String get financeDeleteConfirmBody => '确定要删除此项吗？此操作无法撤销。';

  @override
  String get financeDeleteCancel => '取消';

  @override
  String get financeDeleteConfirm => '删除';

  @override
  String get healthStressHistoryEmpty => '暂无压力记录';

  @override
  String get healthTrainingEmpty => '暂无训练计划。添加第一个计划以开始。';

  @override
  String get healthTrainingNewProgram => '新建计划';

  @override
  String get healthTrainingEditProgram => '编辑计划';

  @override
  String get healthTrainingProgramName => '计划名称';

  @override
  String get healthTrainingTypeStrength => '力量';

  @override
  String get healthTrainingTypeCardio => '有氧运动';

  @override
  String get healthTrainingTypeStretch => '拉伸';

  @override
  String get healthTrainingTypeSport => '运动';

  @override
  String get healthTrainingWeeklyFrequency => '每周频次';

  @override
  String get healthTrainingDurationMin => '时长（分钟）';

  @override
  String get healthTrainingIntensityLow => '低';

  @override
  String get healthTrainingIntensityModerate => '中等';

  @override
  String get healthTrainingIntensityHigh => '高';

  @override
  String get healthTrainingNotes => '备注';

  @override
  String get healthTrainingActive => '进行中';

  @override
  String get healthTrainingCancel => '取消';

  @override
  String get healthTrainingSave => '保存';

  @override
  String get healthTrainingUnnamed => '未命名';

  @override
  String get healthTrainingPerWeekShort => '次/周';

  @override
  String get healthTrainingMinutesShort => '分钟';

  @override
  String get healthNutritionEmpty => '暂无饮食计划。添加第一个计划以开始。';

  @override
  String get healthNutritionAddPlan => '添加计划';

  @override
  String get healthNutritionNewPlan => '新建计划';

  @override
  String get healthNutritionEditPlan => '编辑计划';

  @override
  String get healthNutritionPlanName => '计划名称';

  @override
  String get healthNutritionTypeDaily => '每日';

  @override
  String get healthNutritionTypeWeekly => '每周';

  @override
  String get healthNutritionTargetCalories => '目标热量';

  @override
  String get healthNutritionProteinG => '蛋白质（g）';

  @override
  String get healthNutritionCarbsG => '碳水化合物（g）';

  @override
  String get healthNutritionFatsG => '脂肪（g）';

  @override
  String get healthNutritionMealsPerDay => '每日餐数';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 餐';
  }

  @override
  String get healthNutritionNotes => '备注';

  @override
  String get healthNutritionActive => '进行中';

  @override
  String get healthNutritionCancel => '取消';

  @override
  String get healthNutritionSave => '保存';

  @override
  String get healthNutritionUnnamed => '未命名';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty => '暂无药物或补充剂。添加第一项以开始。';

  @override
  String get healthMedsAddItem => '添加药物 / 补充剂';

  @override
  String get healthMedsNewItem => '新建项目';

  @override
  String get healthMedsEditItem => '编辑项目';

  @override
  String get healthMedsName => '名称';

  @override
  String get healthMedsTypeMedication => '药物';

  @override
  String get healthMedsTypeSupplement => '补充剂';

  @override
  String get healthMedsDose => '剂量';

  @override
  String get healthMedsFrequencyDaily => '每日';

  @override
  String get healthMedsFrequencyWeekly => '每周';

  @override
  String get healthMedsNotes => '备注';

  @override
  String get healthMedsActive => '使用中';

  @override
  String get healthMedsCancel => '取消';

  @override
  String get healthMedsSave => '保存';

  @override
  String get healthMedsUnnamed => '未命名';

  @override
  String get healthRoutineEmpty => '暂无例行事项。添加第一项以开始。';

  @override
  String get healthRoutineAddRoutine => '添加例行事项';

  @override
  String get healthRoutineNewRoutine => '新建例行事项';

  @override
  String get healthRoutineEditRoutine => '编辑例行事项';

  @override
  String get healthRoutineName => '例行事项名称';

  @override
  String get healthRoutineTypeDaily => '每日';

  @override
  String get healthRoutineTypeWeekly => '每周';

  @override
  String get healthRoutineCategoryHealth => '健康';

  @override
  String get healthRoutineCategoryMindset => '心态';

  @override
  String get healthRoutineCategoryMobility => '活动度';

  @override
  String get healthRoutineCategoryRecovery => '恢复';

  @override
  String get healthRoutineNotes => '备注';

  @override
  String get healthRoutineReminder => '提醒';

  @override
  String get healthRoutineActive => '进行中';

  @override
  String get healthRoutineCancel => '取消';

  @override
  String get healthRoutineSave => '保存';

  @override
  String get healthRoutineUnnamed => '未命名';

  @override
  String get healthRecoveryScreenTitle => '恢复中心';

  @override
  String get healthRecoveryLogTooltip => '记录睡眠数据';

  @override
  String get healthRecoveryAasmDisclaimer =>
      '睡眠评分基于 AASM 建议。HRV 和静息心率使用个人基线趋势，不使用统一阈值。';

  @override
  String get healthRecoveryEmpty => '暂无恢复数据。记录睡眠、HRV 或心率数据以查看恢复洞察。';

  @override
  String get healthRecoveryEmptyCta => '记录睡眠数据';

  @override
  String get healthRecoverySleepError => '加载睡眠数据时出错';

  @override
  String get healthRecoverySleepDurationTitle => '睡眠时长';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7 天平均：$hours 小时';
  }

  @override
  String get healthRecoveryMeetsAasm => '达到 AASM 建议';

  @override
  String get healthRecoveryBelowAasm => '低于 AASM 建议（7 小时以上）';

  @override
  String get healthRecoverySleepDebtTitle => '睡眠债（7 天）';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return '比 AASM 目标少 $hours 小时';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV（RMSSD）基线';

  @override
  String get healthRecoveryHrvNote => '个人 21 天基线，不使用统一阈值。';

  @override
  String get healthRecoveryRhrTitle => '静息心率基线';

  @override
  String get healthRecoveryRhrNote => '静息心率高于个人基线可能表示尚未完全恢复。';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => '次/分';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return '当前：$value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return '基线：$value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => '准备状态评分';

  @override
  String get healthStressScreenTitle => '压力与心理';

  @override
  String get healthStressLogTooltip => '记录压力数据';

  @override
  String get healthStressPss10Title => 'PSS-10 感知压力问卷';

  @override
  String healthStressPss10LatestScore(int score) {
    return '最近评分：$score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return '完成时间：$date';
  }

  @override
  String get healthStressPss10Citation => 'PSS-10 衡量自我报告的感知压力，不提供诊断或评分分界值。';

  @override
  String get healthStressDailyLogTitle => '每日压力记录';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本周：$_temp0 条记录，$average';
  }

  @override
  String get healthStressDailyHint => '每日快速输入（0–10）。PSS-10 不可用时使用。';

  @override
  String get healthStressLogToday => '记录今天的压力';

  @override
  String get healthStressBreathworkTitle => '呼吸练习与冥想';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本周 $_temp0 次';
  }

  @override
  String get healthStressBreathworkNote => '行为修正项：最多为压力评分增加 +5 分（上限）';

  @override
  String get healthStressMoodTitle => '心情与认知';

  @override
  String get healthStressMoodEmpty => '本时段暂无心情条目。可在“今天”屏幕记录心情。';

  @override
  String get healthStressMoodSummaryTitle => '心情摘要';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本时段 $_temp0 条心情记录';
  }

  @override
  String get healthStressCorrelationTitle => '相关性洞察';

  @override
  String get healthStressCorrelationEmpty => '数据充足时，这里会显示压力、睡眠与 HRV 之间的相关性。';

  @override
  String get healthStressCorrelationNote => '相关性不代表因果关系，这些仅是观察到的模式。';

  @override
  String get healthPss10ResultDisclaimer =>
      '此评分反映你过去一个月的感知压力，并非临床诊断。如果压力显著，请考虑咨询医疗专业人员。';

  @override
  String get healthPss10Reference =>
      '参考文献：Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => '从不';

  @override
  String get healthPss10OptionAlmostNever => '几乎从不';

  @override
  String get healthPss10OptionSometimes => '有时';

  @override
  String get healthPss10OptionFairlyOften => '较常';

  @override
  String get healthPss10OptionVeryOften => '很常';

  @override
  String get healthPss10Question1 => '过去一个月中，你有多常因意外发生的事而感到不安？';

  @override
  String get healthPss10Question2 => '过去一个月中，你有多常觉得无法控制生活中的重要事情？';

  @override
  String get healthPss10Question3 => '过去一个月中，你有多常感到紧张和有压力？';

  @override
  String get healthPss10Question4 => '过去一个月中，你有多常对自己处理个人问题的能力感到有信心？';

  @override
  String get healthPss10Question5 => '过去一个月中，你有多常觉得事情正朝着对自己有利的方向发展？';

  @override
  String get healthPss10Question6 => '过去一个月中，你有多常觉得无法应付所有必须做的事情？';

  @override
  String get healthPss10Question7 => '过去一个月中，你有多常能够控制生活中的烦心事？';

  @override
  String get healthPss10Question8 => '过去一个月中，你有多常觉得一切尽在掌握之中？';

  @override
  String get healthPss10Question9 => '过去一个月中，你有多常因无法控制的事情而生气？';

  @override
  String get healthPss10Question10 => '过去一个月中，你有多常觉得困难堆积如山，无法克服？';

  @override
  String get healthTimelinePreventiveTitle => '预防性筛查';

  @override
  String get healthTimelineDueOverdue => '到期 / 逾期';

  @override
  String get healthTimelineUpcoming => '即将到来';

  @override
  String get healthTimelineHistory => '历史记录';

  @override
  String get healthTimelinePreventiveDisclaimer => '一般健康提醒。个性化建议请咨询医疗服务提供者。';

  @override
  String get healthAnalyticsCorrelationTitle => '相关性矩阵';

  @override
  String get healthAnalyticsNeedsMoreData => '分析至少需要几周的数据';

  @override
  String get healthAnalyticsPerformanceTitle => '表现分析';

  @override
  String get healthAnalyticsNoPerformanceIssues => '未发现表现问题';

  @override
  String get healthAnalyticsDeficiencyTitle => '缺乏检测';

  @override
  String get healthAnalyticsNoDeficiencies => '未发现缺乏情况';

  @override
  String get healthAnalyticsInjuryTitle => '受伤预测';

  @override
  String get healthAnalyticsLoadError => '无法加载数据';

  @override
  String get healthFitnessLoadError => '无法加载数据';

  @override
  String get educationAnalyticsEmpty => '尚无学习活动。添加科目并记录学习后，这里会显示分析。';

  @override
  String get educationAnalyticsNoSubjects => '此范围内暂无学习记录。';

  @override
  String get educationAnalyticsError => '无法加载分析。';

  @override
  String get educationAnalyticsUnitHours => '小时';

  @override
  String get educationAnalyticsUnitDays => '天';

  @override
  String get trackersTitle => '测量';

  @override
  String get trackersAddTooltip => '添加测量';

  @override
  String get trackersSegmentActive => '使用中';

  @override
  String get trackersSegmentArchived => '已归档';

  @override
  String get trackersEmptyActive => '暂无测量。';

  @override
  String get trackersEmptyArchived => '没有已归档的测量。';

  @override
  String get trackersMenuEdit => '编辑';

  @override
  String get trackersMenuPin => '置顶';

  @override
  String get trackersMenuUnpin => '取消置顶';

  @override
  String get trackersMenuMoveUp => '上移置顶项';

  @override
  String get trackersMenuMoveDown => '下移置顶项';

  @override
  String get trackersMenuArchive => '归档';

  @override
  String get trackersMenuUnarchive => '取消归档';

  @override
  String get trackersMaxPinned => '最多置顶 6 项';

  @override
  String get trackersInvalidTarget => '无效目标值';

  @override
  String get trackersSheetNewTitle => '新建测量';

  @override
  String get trackersSheetEditTitle => '编辑测量';

  @override
  String get trackersFieldTitle => '标题';

  @override
  String get trackersFieldValueType => '数值类型';

  @override
  String get trackersFieldUnit => '单位（可选）';

  @override
  String get trackersFieldEnableTarget => '启用目标';

  @override
  String get trackersFieldTargetValue => '目标值';

  @override
  String get trackersFieldTargetDirection => '目标方向';

  @override
  String get trackersFieldAggregation => '汇总方式';

  @override
  String get trackersFieldScaleMin => '量表最小值';

  @override
  String get trackersFieldScaleMax => '量表最大值';

  @override
  String get trackersFieldIcon => '图标';

  @override
  String get trackersFieldColor => '颜色';

  @override
  String get trackersDirectionAtLeast => '至少';

  @override
  String get trackersDirectionAtMost => '至多';

  @override
  String get trackersDirectionExact => '恰好';

  @override
  String get trackersAggregationSum => '求和';

  @override
  String get trackersAggregationAverage => '平均';

  @override
  String get trackersAggregationLast => '最后一项';

  @override
  String get trackersButtonCancel => '取消';

  @override
  String get trackersButtonSave => '保存';

  @override
  String get trackersTypeBoolean => '是/否';

  @override
  String get trackersTypeText => '文本';

  @override
  String get trackersTypeScale => '量表';

  @override
  String get trackersTypeNumeric => '数值';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackersIconFitness => '体能';

  @override
  String get trackersIconFood => '食物';

  @override
  String get trackersIconMoney => '金钱';

  @override
  String get trackersIconRead => '阅读';

  @override
  String get trackersIconMood => '心情';

  @override
  String get trackersIconWater => '饮水';

  @override
  String get trackersIconSleep => '睡眠';

  @override
  String get trackersIconCheck => '勾选';

  @override
  String get trackersIconStar => '星标';

  @override
  String get trackersColorDefault => '默认';

  @override
  String get trackersColorBlue => '蓝色';

  @override
  String get trackersColorGreen => '绿色';

  @override
  String get trackersColorOrange => '橙色';

  @override
  String get trackersColorPurple => '紫色';

  @override
  String get trackersColorPink => '粉色';

  @override
  String get trackersColorRed => '红色';

  @override
  String get trackersColorTeal => '蓝绿色';

  @override
  String get trackerDetailDeletedEntriesTitle => '已删除条目';

  @override
  String get trackerDetailDeletedEntriesEmpty => '没有可恢复的已删除条目。';

  @override
  String get trackerDetailRestoreEntry => '恢复';

  @override
  String get trackerDetailRestoreExplanation => '恢复会将相同数值、日期和备注重新添加到此测量。';

  @override
  String get trackerDetailTitle => '测量';

  @override
  String get trackerDetailNotFound => '未找到测量';

  @override
  String get trackerDetailAddEntryTooltip => '添加条目';

  @override
  String get trackerDetailEmptyEntries => '暂无条目。';

  @override
  String get trackerDetailMenuEdit => '编辑';

  @override
  String get trackerDetailMenuDelete => '删除';

  @override
  String get trackerDetailDeleteDialogTitle => '删除条目？';

  @override
  String get trackerDetailDeleteDialogBody => '这将从测量中移除此条目。';

  @override
  String get trackerDetailButtonCancel => '取消';

  @override
  String get trackerDetailButtonDelete => '删除';

  @override
  String get trackerDetailButtonSave => '保存';

  @override
  String get trackerDetailEntrySheetNewTitle => '新建条目';

  @override
  String get trackerDetailEntrySheetEditTitle => '编辑条目';

  @override
  String get trackerDetailPickDate => '选择日期';

  @override
  String get trackerDetailPickTime => '选择时间';

  @override
  String get trackerDetailEntryDone => '完成';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackerDetailEntryFieldText => '文本';

  @override
  String get trackerDetailEntryFieldValue => '数值';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get trackerDetailEntryFieldNote => '备注（可选）';

  @override
  String get trackerDetailValueDone => '完成';

  @override
  String get trackerDetailValueNotDone => '未完成';

  @override
  String get trackerDetailValueText => '文本';

  @override
  String get trackerDetailTypeBoolean => '是/否';

  @override
  String get trackerDetailTypeText => '文本';

  @override
  String get trackerDetailTypeScale => '量表';

  @override
  String get trackerDetailTypeNumeric => '数值';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return '数值（$unit）';
  }

  @override
  String get archiveTitle => '归档中心';

  @override
  String get archiveActionCancel => '取消';

  @override
  String get archiveActionSelect => '选择';

  @override
  String get archiveSearchLabel => '搜索已归档分类';

  @override
  String get archiveEmptyTitle => '没有已归档分类';

  @override
  String get archiveEmptyMessage => '已归档分类会显示在这里。';

  @override
  String archiveArchivedOn(String date) {
    return '归档于 $date';
  }

  @override
  String get archiveMenuUnarchive => '取消归档';

  @override
  String get archiveMenuDeletePermanently => '永久删除';

  @override
  String archiveSelectedCount(int count) {
    return '已选择：$count';
  }

  @override
  String get archiveBulkDelete => '删除';

  @override
  String archiveBulkUnarchive(int count) {
    return '取消归档（$count）';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '取消归档“$title”？';
  }

  @override
  String get archiveUnarchiveManyTitle => '取消归档所选分类？';

  @override
  String get archiveDialogCancel => '取消';

  @override
  String get archiveDialogUnarchive => '取消归档';

  @override
  String get archiveDialogDeletePermanently => '永久删除';

  @override
  String archiveDeleteOneTitle(String title) {
    return '永久删除“$title”？';
  }

  @override
  String get archiveDeleteOneBody =>
      '此操作无法撤销。此测量及其条目和计划将被删除。云端删除需要网络连接，确认前会保持待处理状态。';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '永久删除 $_temp0 个分类？';
  }

  @override
  String get archiveDeleteManyBody =>
      '此操作无法撤销。这些测量及其条目和计划将被删除。云端删除需要网络连接，确认前会保持待处理状态。';

  @override
  String get archiveRemotePending => '云端删除尚未确认，请连接网络并重试。';

  @override
  String get archiveDeletedLocally => '已从此设备删除，云端删除待处理。';

  @override
  String get archiveRemoteConfirmed => '云端删除已确认。';

  @override
  String get archiveSelectionChanged => '归档内容已更改，请检查选择后重试。';

  @override
  String get archiveSnackRestored => '已恢复';

  @override
  String get archiveSnackDeleted => '已永久删除';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已永久删除 $_temp0 个分类';
  }

  @override
  String get archiveDateToday => '今天';

  @override
  String get archiveDateYesterday => '昨天';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 天前';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$year/$month/$day';
  }

  @override
  String get exportTitle => '导出';

  @override
  String get exportSectionFormat => '格式';

  @override
  String get exportSectionCategory => '分类';

  @override
  String get exportSectionDateRange => '日期范围';

  @override
  String get exportSectionPreview => '预览';

  @override
  String get exportAllCategories => '全部分类';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title（已归档）';
  }

  @override
  String get exportFieldCategory => '分类';

  @override
  String get exportIncludeArchived => '包含已归档分类';

  @override
  String get exportRangeCustom => '自定义';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '将导出：$_temp0 条记录';
  }

  @override
  String exportPreviewSkipped(int count) {
    return '已跳过无效项：$count';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return '范围：$start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return '分类：$label';
  }

  @override
  String get exportButtonExport => '导出到文件';

  @override
  String get exportButtonExporting => '正在导出…';

  @override
  String get exportLastPathTitle => '上次导出路径';

  @override
  String get exportCopyPath => '复制路径';

  @override
  String get exportSnackPathCopied => '路径已复制';

  @override
  String get exportErrorTitle => '导出失败';

  @override
  String get exportSnackFailed => '导出失败';

  @override
  String get exportSnackDone => '已导出';

  @override
  String get searchTitle => '搜索';

  @override
  String searchTabEntries(int count) {
    return '条目（$count）';
  }

  @override
  String searchTabCategories(int count) {
    return '分类（$count）';
  }

  @override
  String get searchLoadingTitle => '正在加载';

  @override
  String get searchLoadingMessage => '正在准备搜索…';

  @override
  String get searchTypeToSearchTitle => '输入以搜索';

  @override
  String get searchEntriesHint => '按备注、数值或分类搜索条目。';

  @override
  String get searchCategoriesHint => '按标题搜索分类。';

  @override
  String get searchNoResultsTitle => '没有结果';

  @override
  String get searchNoResultsMessage => '请尝试其他搜索词。';

  @override
  String get searchAreasOffNote => '已关闭的记忆类别中的记录不会被搜索。';

  @override
  String get searchAreasOffOpen => '打开记忆设置';

  @override
  String searchShowingLatest(int count) {
    return '显示最近 $count 条（细化搜索可查看更多）';
  }

  @override
  String get searchFieldLabel => '搜索';

  @override
  String get searchFilterAll => '全部';

  @override
  String get searchFilterCustom => '自定义';

  @override
  String get searchIncludeArchived => '包含已归档项';

  @override
  String get searchFieldCategory => '分类';

  @override
  String get searchAllCategories => '全部分类';

  @override
  String get searchCategoryArchived => '已归档';

  @override
  String get searchCategoryActive => '进行中';

  @override
  String get searchErrorTitle => '无法加载搜索';

  @override
  String get healthLogsTitle => '应用日志';

  @override
  String get healthLogsLoadingTitle => '正在加载日志';

  @override
  String get healthLogsLoadingMessage => '正在获取最近的应用日志…';

  @override
  String get healthLogsErrorTitle => '无法加载日志';

  @override
  String get healthLogsRetry => '重试';

  @override
  String get healthLogsFilterAll => '全部';

  @override
  String get healthLogsFilterError => '错误';

  @override
  String get healthLogsFilterWarn => '警告';

  @override
  String get healthLogsFilterInfo => '信息';

  @override
  String get healthLogsCopy => '复制';

  @override
  String get healthLogsExport => '导出';

  @override
  String get healthLogsClear => '清除';

  @override
  String healthLogsShowingLatest(int count) {
    return '显示最近 $count 条';
  }

  @override
  String get healthLogsEmptyTitle => '暂无日志';

  @override
  String get healthLogsEmptyMessage => '应用日志会显示在这里。';

  @override
  String get healthLogsEmptyFilterTitle => '此筛选条件下暂无日志';

  @override
  String get healthLogsEmptyFilterMessage => '请尝试其他筛选条件。';

  @override
  String get healthLogsSnackCopied => '已复制';

  @override
  String get healthLogsExportUnsupported => '暂不支持导出';

  @override
  String healthLogsExportedTo(String path) {
    return '已导出至 $path';
  }

  @override
  String get healthLogsExportFailed => '导出失败';

  @override
  String get healthLogsClearDialogTitle => '清除全部应用日志？';

  @override
  String get healthLogsClearDialogBody => '这将永久移除全部应用日志。';

  @override
  String get healthLogsDialogCancel => '取消';

  @override
  String get healthLogsDialogClear => '清除';

  @override
  String get healthLogsSnackCleared => '日志已清除';

  @override
  String get calendarTitle => '归档';

  @override
  String get calendarEmptyDay => '当天暂无条目。';

  @override
  String get calendarUnknownLabel => '未知';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return '月度 • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => '上一个';

  @override
  String get monthlyNextTooltip => '下一个';

  @override
  String monthlyBestStreak(int count) {
    return '最长连续记录：$count';
  }

  @override
  String get monthlyWeekdayMon => '周一';

  @override
  String get monthlyWeekdayTue => '周二';

  @override
  String get monthlyWeekdayWed => '周三';

  @override
  String get monthlyWeekdayThu => '周四';

  @override
  String get monthlyWeekdayFri => '周五';

  @override
  String get monthlyWeekdaySat => '周六';

  @override
  String get monthlyWeekdaySun => '周日';

  @override
  String monthlyDayDone(int done, int total) {
    return '已完成：$done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项指标';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0 小时';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0 周';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '每周 $_temp0 天';
  }

  @override
  String get templatesMetaFastCycle => '快速周期';

  @override
  String get templatesMetaSustainable => '可持续';

  @override
  String get templatesMetaLowCarbGrams => '碳水少于 100 g';

  @override
  String get templatesMetaMinuteRange => '45–60 分钟';

  @override
  String get templatesMetaDaily => '每日';

  @override
  String get templatesDomainBloodwork => '血液';

  @override
  String get templatesDomainBreathing => '呼吸';

  @override
  String get templatesDomainRoutine => '例行事项';

  @override
  String get templatesDomainDiet => '饮食';

  @override
  String get templatesDomainWorkout => '锻炼';

  @override
  String get templatesDomainSleep => '睡眠';

  @override
  String get templatesBreathingBoxTitle => '箱式呼吸';

  @override
  String get templatesBreathingBoxTagline => '平衡与专注';

  @override
  String get templatesBreathing478Title => '4-7-8 技巧';

  @override
  String get templatesBreathing478Tagline => '睡前平静';

  @override
  String get templatesBreathingCoherentTitle => '协调呼吸';

  @override
  String get templatesBreathingCoherentTagline => '心率变异性';

  @override
  String get templatesBreathingTriangleTitle => '三角呼吸';

  @override
  String get templatesBreathingTriangleTagline => '简单入门';

  @override
  String get templatesBreathingExtendedTitle => '延长呼气';

  @override
  String get templatesBreathingExtendedTagline => '副交感神经激活';

  @override
  String get templatesBreathingWimHofTitle => 'Wim Hof';

  @override
  String get templatesBreathingWimHofTagline => '精力与韧性';

  @override
  String get templatesRoutineMorningTitle => '晨间例行安排';

  @override
  String get templatesRoutineMorningTagline => '理想一天的开始';

  @override
  String get templatesRoutineEveningTitle => '晚间例行安排';

  @override
  String get templatesRoutineEveningTagline => '休息与准备';

  @override
  String get templatesRoutineDeepWorkTitle => '深度工作时段';

  @override
  String get templatesRoutineDeepWorkTagline => '90 分钟专注时段';

  @override
  String get templatesDietMediterraneanTitle => '地中海饮食';

  @override
  String get templatesDietMediterraneanTagline => '长期均衡';

  @override
  String get templatesDietLowCarbTitle => '低碳水';

  @override
  String get templatesDietLowCarbTagline => '血糖控制';

  @override
  String get templatesDietFasting168Title => '16/8 间歇性禁食';

  @override
  String get templatesDietFasting168Tagline => '代谢灵活性';

  @override
  String get templatesWorkoutPplTitle => '推 / 拉 / 腿';

  @override
  String get templatesWorkoutPplTagline => '经典增肌训练';

  @override
  String get templatesWorkoutFullBodyTitle => '全身训练';

  @override
  String get templatesWorkoutFullBodyTagline => '初级';

  @override
  String get templatesWorkoutZone2Title => '二区有氧';

  @override
  String get templatesWorkoutZone2Tagline => '线粒体能力';

  @override
  String get templatesSleepHygieneTitle => '睡眠卫生方案';

  @override
  String get templatesSleepHygieneTagline => '昼夜节律重置';

  @override
  String get templatesSleepBlueLightTitle => '减少蓝光';

  @override
  String get templatesSleepBlueLightTagline => '保护褪黑素';

  @override
  String get todayMoodTrendEmpty => '暂无心情条目，从记录今天开始。';

  @override
  String get todayMoodSaveError => '无法保存，请重试。';

  @override
  String get todayMoodEmotionHappy => '开心';

  @override
  String get todayMoodEmotionPeaceful => '平静';

  @override
  String get todayMoodEmotionMotivated => '有动力';

  @override
  String get todayMoodEmotionWorried => '担忧';

  @override
  String get todayMoodEmotionStressed => '有压力';

  @override
  String get todayMoodEmotionTired => '疲惫';

  @override
  String get todayMoodEmotionSad => '悲伤';

  @override
  String get todayMoodEmotionAngry => '生气';

  @override
  String get todayMoodEmotionFocused => '专注';

  @override
  String get todayMoodEmotionJoyful => '喜悦';

  @override
  String get todayMoodEmotionGrateful => '感恩';

  @override
  String get todayMoodEmotionAnxious => '焦虑';

  @override
  String get todayMoodTriggerWork => '工作';

  @override
  String get todayMoodTriggerFamily => '家庭';

  @override
  String get todayMoodTriggerHealth => '健康';

  @override
  String get todayMoodTriggerMoney => '金钱';

  @override
  String get todayMoodTriggerRelationship => '关系';

  @override
  String get todayMoodTriggerSleep => '睡眠';

  @override
  String get todayMoodTriggerOther => '其他';

  @override
  String get lifeMeditationOutlineNote => '这是计划大纲，请按自己的节奏完成上方步骤。';

  @override
  String get financePortfolioEmptyTitle => '你尚未添加资产。';

  @override
  String get financePortfolioEmptyBody => '输入所拥有资产的当前价值，这里会显示净资产和配置比例。';

  @override
  String get financePortfolioAddAssetButton => '添加资产';

  @override
  String get financePortfolioFormAddTitle => '添加资产';

  @override
  String get financePortfolioFormEditTitle => '编辑资产';

  @override
  String get financePortfolioFieldName => '资产名称';

  @override
  String get financePortfolioFieldType => '类型（例如：现金、黄金、基金）';

  @override
  String get financePortfolioFieldValue => '当前价值';

  @override
  String get financeFormSaveButton => '保存';

  @override
  String get financeFormDeleteButton => '删除';

  @override
  String get financeAssetTypeOther => '其他';

  @override
  String get financeBudgetEmptyTitle => '你尚未添加预算。';

  @override
  String get financeBudgetEmptyBody => '为各分类设置每月限额，支出会根据真实交易自动计算。';

  @override
  String get financeBudgetAddButton => '添加预算';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ $total 预算';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '已使用 $percent%';
  }

  @override
  String get financeBudgetFormAddTitle => '添加预算';

  @override
  String get financeBudgetFormEditTitle => '编辑预算';

  @override
  String get financeBudgetFieldCategory => '分类';

  @override
  String get financeBudgetFieldLimit => '每月限额';

  @override
  String get financeGoalsEmptyTitle => '你尚未添加目标。';

  @override
  String get financeGoalsEmptyBody => '设定储蓄目标，我们会追踪进度和预计完成时间。';

  @override
  String get financeGoalsAddButton => '添加目标';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 个进行中的目标 · 平均';
  }

  @override
  String get financeGoalsEtaCompleted => '已完成';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '约 $_temp0 个月 · 每月 $amount';
  }

  @override
  String get financeGoalsEtaNoContribution => '未设置每月投入';

  @override
  String get financeGoalsFormAddTitle => '添加目标';

  @override
  String get financeGoalsFormEditTitle => '编辑目标';

  @override
  String get financeGoalsFieldName => '目标名称';

  @override
  String get financeGoalsFieldTarget => '目标金额';

  @override
  String get financeGoalsFieldCurrent => '当前金额';

  @override
  String get financeGoalsFieldMonthly => '每月投入';

  @override
  String get financeSubsEmptyTitle => '你尚未添加订阅。';

  @override
  String get financeSubsEmptyBody => '添加有效订阅，在一处查看每月总费用。';

  @override
  String get financeSubsAddSubscriptionButton => '添加订阅';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 项有效订阅';
  }

  @override
  String get financeSubsPerMonth => '/ 月';

  @override
  String get financeSubsPerYear => '/ 年';

  @override
  String get financeSubsFormAddTitle => '添加订阅';

  @override
  String get financeSubsFormEditTitle => '编辑订阅';

  @override
  String get financeSubsFieldName => '名称';

  @override
  String get financeSubsFieldAmount => '金额';

  @override
  String get financeSubsFieldCategory => '分类（例如：娱乐）';

  @override
  String get financeSubsPeriodMonthly => '每月';

  @override
  String get financeSubsPeriodYearly => '每年';

  @override
  String get diagnosticsTopBarLabel => '设置 · 诊断';

  @override
  String get diagnosticsTitle => '诊断';

  @override
  String get diagnosticsIntro => '此文件包含技术信息和最近日志，用于排查问题。';

  @override
  String get diagnosticsGenerating => '正在生成…';

  @override
  String get diagnosticsGenerateExport => '生成并导出';

  @override
  String get diagnosticsExportFailed => '导出失败';

  @override
  String get diagnosticsExportSuccess => '诊断信息已导出';

  @override
  String get diagnosticsLastGenerated => '上次生成';

  @override
  String get diagnosticsCopyPath => '复制路径';

  @override
  String get diagnosticsPathCopied => '路径已复制';

  @override
  String get aiJournalTitle => '快速记录';

  @override
  String get aiJournalInstruction => '告诉我你今天做了什么，我来帮你记录。';

  @override
  String get aiJournalHint => '例如：“训练了 45 分钟，吃了鸡肉沙拉约 500 卡，喝了 2L 水，学了 30 分钟数学”';

  @override
  String get aiJournalSubmitButton => '分析并记录';

  @override
  String get aiJournalStatusAnalyzing => '正在分析…';

  @override
  String get aiJournalStatusApplying => '正在应用…';

  @override
  String get aiJournalStatusCancelled => '已取消。';

  @override
  String get aiJournalNothingApplied => '未能保存任何内容，你的文本仍在。请重试或手动记录。';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '已应用 $_temp0 项操作';
  }

  @override
  String get aiJournalCloudDisabled => 'AI 未启用。文本已保留，仍可手动记录。';

  @override
  String get healthNoTrainingYet => '尚未记录训练。使用添加按钮记录首次训练。';

  @override
  String get healthNoBodyDataYet => '暂无身体成分数据。';

  @override
  String get healthNoNutritionYet => '尚未记录饮食。使用添加按钮记录第一餐。';

  @override
  String get healthNoMealsLogged => '今天尚未记录餐食。';

  @override
  String get healthBiologyTopBarLabel => '健康 · 生物指标';

  @override
  String get healthNoVitalsYet => '暂无生命体征测量。使用添加按钮记录首次读数。';

  @override
  String get healthNoBloodPanelYet => '尚未记录血液检查组。';

  @override
  String get healthNoNutrientPanelYet => '尚未记录营养检查组。';

  @override
  String get healthSupplementStackTitle => '今日补充剂';

  @override
  String get archivedCatsTitle => '已归档分类';

  @override
  String get archivedCatsEmptyTitle => '没有已归档标题';

  @override
  String get archivedCatsEmptyMessage => '归档一个分类后即可在此查看。';

  @override
  String get archivedCatsErrorTitle => '无法加载已归档分类';

  @override
  String get archivedCatsErrorMessage => '请重试。';

  @override
  String archivedCatsUnitLabel(String unit) {
    return '单位：$unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => '取消归档';

  @override
  String get archivedCatsUnarchivedSnack => '分类已取消归档';

  @override
  String get archivedCatsActionFailedSnack => '操作失败';

  @override
  String get archivedCatsTypeBoolean => '是/否';

  @override
  String get archivedCatsTypeText => '文本';

  @override
  String get archivedCatsTypeScale => '量表';

  @override
  String get archivedCatsTypeNumeric => '数值';

  @override
  String get sysRecoverySecurityWarning => '安全警告';

  @override
  String get sysRecoveryDbFailed => '无法打开数据库。';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      '应用目前无法访问数据安全密钥。请在安全存储可用时重试，或联系支持。重置本地数据无法恢复密钥访问。';

  @override
  String get sysRecoveryTemporaryFault =>
      '你的数据仍在这部手机上。请释放存储空间或稍等片刻，然后再试一次。如果问题仍然存在，请联系支持。';

  @override
  String get sysRecoveryResetUnfinished => '重置尚未完成。部分数据可能已被删除。继续操作会删除其余数据。';

  @override
  String get sysRecoveryFaultPersists =>
      '应用多次启动都无法打开你的数据。数据仍在这部手机上。请先重启手机、更新应用，然后再试一次。如果仍然无效，请联系支持，或重置并重新开始。';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return '你的数据仍在这部手机上，但在手机备份或更换时，其安全密钥没有一并转移过来。\n\n请在旧手机上更新应用，并通过设置中的“$feature”创建迁移文件。或者，从加密的电脑备份中重新设置这部手机。\n\n如果你已不再拥有旧手机，这些数据将无法打开。你可以重置并重新开始。';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return '你的数据仍在这部手机上，但在手机备份或更换时，其安全密钥没有一并转移过来。\n\n请在旧手机上更新应用，并通过设置中的“$feature”创建迁移文件。\n\n如果你已不再拥有旧手机，这些数据将无法打开。你可以重置并重新开始。';
  }

  @override
  String get sysRecoveryKeyMissingResetNote => '重置会永久删除这部手机上的数据，且无法撤销。';

  @override
  String get sysRecoveryRetry => '再试一次';

  @override
  String get sysRecoveryResetLocalDestructive => '重置本地数据（破坏性操作）';

  @override
  String get sysRecoveryResetTitle => '重置全部本地数据？';

  @override
  String get sysRecoveryResetWarning => '这将永久删除所有本地健康、财务及个人数据。';

  @override
  String get sysRecoveryResetIrreversible => '此操作无法撤销。';

  @override
  String get sysRecoveryCancel => '取消';

  @override
  String get sysRecoveryResetEverything => '重置全部内容';

  @override
  String get sysRecoveryConfirmTitle => '确认重置';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return '请输入“$token”以确认：';
  }

  @override
  String get sysRecoveryConfirm => '确认';

  @override
  String get safeRecoveryCriticalError => '严重错误';

  @override
  String get safeRecoveryHeadline => '出现了问题。';

  @override
  String get safeRecoveryQuote => '“LifeOS 无法安全继续运行，请尝试重启应用。”';

  @override
  String get safeRecoveryRestart => '重启应用';

  @override
  String get safeRecoveryResetLocal => '重置本地数据';

  @override
  String get safeRecoveryResetDialogTitle => '重置数据？';

  @override
  String get safeRecoveryResetDialogBody => '全部本地数据将被删除，此操作无法撤销。';

  @override
  String get safeRecoveryResetDialogCancel => '取消';

  @override
  String get safeRecoveryResetDialogConfirm => '重置';

  @override
  String get backFabLabel => '返回';

  @override
  String get dosedTagAdd => '添加';

  @override
  String get aiConfirmReviewTitle => '检查 AI 结果';

  @override
  String get aiConfirmActionsTitle => '确认操作';

  @override
  String aiConfirmConfidence(int percent) {
    return '置信度：$percent%';
  }

  @override
  String get aiConfirmCancel => '取消';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '应用 $count 项操作',
      one: '应用 $count 项操作',
      zero: '应用操作',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty => '暂无进行中的目标。请在上方创建第一个目标。';

  @override
  String get educationPomodoroFocusTip => '保护专注时段，这次先处理最难的任务，把干扰留到之后。';

  @override
  String get educationPomodoroFocusLabel => '专注时段';

  @override
  String get educationPomodoroBreakLabel => '休息';

  @override
  String get educationPomodoroSessionsEmpty => '今天暂无学习记录。';

  @override
  String get educationPomodoroCourseLabel => '科目';

  @override
  String get educationPomodoroCoursePick => '选择科目';

  @override
  String get educationPomodoroNoCourses => '请先添加科目，以便保存专注时间并在分析中显示。';

  @override
  String get educationPomodoroAddCourse => '添加科目';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个已完成的专注时段无法保存。',
      one: '1 个已完成的专注时段无法保存。',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => '今天已保存';

  @override
  String get educationPomodoroStatusDone => '完成';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get stressLevelOptimal => '最佳——就绪';

  @override
  String get stressLevelLow => '低压力';

  @override
  String get stressLevelModerate => '中等负荷';

  @override
  String get stressLevelHigh => '高负担';

  @override
  String get stressLevelOverreached => '负荷过度';

  @override
  String get stressFactorHrv => 'HRV（RMSSD）';

  @override
  String get stressFactorRestingHr => '静息心率';

  @override
  String get stressFactorSleepDebt => '睡眠债';

  @override
  String get stressFactorTrainingLoad => '训练负荷';

  @override
  String get stressFactorNasaTlx => '主观评分（NASA-TLX）';

  @override
  String get recoveryLevelReady => '就绪';

  @override
  String get recoveryLevelModerate => '中等';

  @override
  String get recoveryLevelFatigued => '疲劳';

  @override
  String get recoveryLevelRest => '休息';

  @override
  String get recoveryRecHrvBelowBaseline => 'HRV 低于基线，考虑安排轻松的一天';

  @override
  String get recoveryRecHrvSuppressed => 'HRV 明显下降，请优先休息';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return '静息心率升高 $bpm bpm';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return '昨晚仅睡了 $hours 小时';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '累计睡眠债 $hours 小时';
  }

  @override
  String get recoveryRecHighTrainingLoad => '近期训练负荷较高，请关注恢复';

  @override
  String get recoveryRecGood => '恢复状况良好，可以准备训练';

  @override
  String get financeTodayNoTransactions => '今天暂无交易。';

  @override
  String get categoriesHeading => '分类';

  @override
  String get brainMoodSaveFailed => '无法保存，请重试。';

  @override
  String get brainMoodScaleVeryBad => '很差';

  @override
  String get brainMoodScaleBad => '差';

  @override
  String get brainMoodScaleOkay => '还行';

  @override
  String get brainMoodScaleGood => '好';

  @override
  String get brainMoodScaleVeryGood => '很好';

  @override
  String get brainEnergyScaleVeryLow => '很低';

  @override
  String get brainEnergyScaleLow => '低';

  @override
  String get brainEnergyScaleMedium => '中等';

  @override
  String get brainEnergyScaleHigh => '高';

  @override
  String get brainEnergyScaleVeryHigh => '很高';

  @override
  String get brainCycleSaveFailed => '无法保存，请重试。';

  @override
  String get brainCyclePhaseBlurbMenstrual => '周期开始了，给自己一些空间。';

  @override
  String get brainCyclePhaseBlurbFollicular => '精力上升，适合尝试新事物。';

  @override
  String get brainCyclePhaseBlurbOvulation => '精力高峰时段。';

  @override
  String get brainCyclePhaseBlurbLuteal => '节奏放缓的阶段，请优先休息。';

  @override
  String get brainCyclePhaseMenstrual => '月经期';

  @override
  String get brainCyclePhaseFollicular => '卵泡期';

  @override
  String get brainCyclePhaseOvulation => '排卵期';

  @override
  String get brainCyclePhaseLuteal => '黄体期';

  @override
  String get onboardingRecoAddFailed => '无法添加，请重试。';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已添加 $_temp0 项例行事项和 1 个计划';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 已添加 $_temp0 项例行事项';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7 天睡眠重启';

  @override
  String get onboardingRecoProgramMorningReset21 => '21 天晨间重启';

  @override
  String get onboardingRecoProgramHabit66 => '66 天新习惯';

  @override
  String get todayHydrationAddButton => '添加';

  @override
  String get healthInsightSleepDebtTitle => '累计睡眠债';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return '过去一周检测到 $hours 小时睡眠债。AASM 建议每晚睡眠 7 小时以上。';
  }

  @override
  String get healthInsightSleepDebtStep1 => '接下来几晚争取多睡 30–60 分钟';

  @override
  String get healthInsightSleepDebtStep2 => '保持稳定的睡眠作息';

  @override
  String get healthInsightSleepDebtStep3 => '睡前 1 小时限制屏幕时间';

  @override
  String get healthInsightLoadSpikeTitle => '训练负荷骤增';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return '每周训练负荷比上周增加 $percent%。负荷迅速增加可能提高受伤风险。';
  }

  @override
  String get healthInsightLoadSpikeStep1 => '考虑安排较轻的训练或主动恢复日';

  @override
  String get healthInsightLoadSpikeStep2 => '留意异常疲劳或关节不适';

  @override
  String get healthInsightLoadSpikeStep3 => '每周逐步增加 10–15% 的训练负荷';

  @override
  String get healthInsightStressHighTitle => '检测到压力升高';

  @override
  String healthInsightStressHighReason(int score) {
    return '你的压力评分为 $score/100。';
  }

  @override
  String get healthInsightStressHighStep1 => '尝试 5 分钟呼吸练习';

  @override
  String get healthInsightStressHighStep2 => '如有可能，到户外短暂散步';

  @override
  String get healthInsightStressHighStep3 => '可考虑记录压力来源，帮助提高觉察。';

  @override
  String get healthInsightNutritionTitle => '营养偏离目标';

  @override
  String healthInsightNutritionReason(int score) {
    return '你的饮食达标评分为 $score/100。';
  }

  @override
  String get healthInsightNutritionStep1 => '检查热量和宏量营养素目标';

  @override
  String get healthInsightNutritionStep2 => '提前规划接下来 2–3 天的餐食';

  @override
  String get healthInsightNutritionStep3 => '如果记录困难，先关注蛋白质摄入';

  @override
  String get healthInsightCardioTitle => '心血管代谢指标';

  @override
  String get healthInsightCardioReason => '部分心血管代谢指标超出正常范围。';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return '你的平均血压（$systolic/$diastolic mmHg）超出正常范围。';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return '你的 HbA1c（$value）超出正常范围。';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return '你的平均血压（$systolic/$diastolic mmHg）和 HbA1c（$hba1c）超出正常范围。';
  }

  @override
  String get healthInsightCardioStep1 => '与医疗服务提供者讨论这些趋势';

  @override
  String get healthInsightCardioStep2 => '继续定期监测';

  @override
  String get healthInsightCardioDisclaimer => '这不是医学诊断。临床解读请咨询医疗专业人员。';

  @override
  String get healthInsightSystemStrainTitleHigh => '系统负担较高';

  @override
  String get healthInsightSystemStrainTitleElevated => '系统负担升高';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return '综合负担评分：$score/100。$factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor => '检测到多个压力信号。';

  @override
  String get healthInsightSystemStrainStep1 => '今晚优先保证 8 小时以上睡眠';

  @override
  String get healthInsightSystemStrainStep2 => '考虑安排休息日或主动恢复日';

  @override
  String get healthInsightSystemStrainStep3 => '减少咖啡因和其他兴奋性物质的摄入';

  @override
  String get healthInsightAutonomicTitle => '交感神经活动升高';

  @override
  String get healthInsightAutonomicStep1 => '练习深呼吸或箱式呼吸（4-7-8 模式）';

  @override
  String get healthInsightAutonomicStep2 => '暂时限制高强度训练';

  @override
  String get healthInsightAutonomicStep3 => '关注副交感神经激活：自然中散步、冥想';

  @override
  String get healthInsightCardioRiskTitle => '心血管代谢风险升高';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return '风险评分：$score/100。$factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => '发现多个风险因素。';

  @override
  String get healthInsightCardioRiskStep1 => '与医疗服务提供者讨论风险情况';

  @override
  String get healthInsightCardioRiskStep2 => '关注可改变的因素：运动、饮食、压力管理';

  @override
  String get healthInsightCrpSpikeTitle => '检测到炎症指标骤升';

  @override
  String get healthInsightCrpSpikeStep1 => '监测症状，并记录任何疾病';

  @override
  String get healthInsightCrpSpikeStep2 => '确保充分休息与恢复';

  @override
  String get healthInsightCrpSpikeStep3 => '考虑在 2–4 周后复查 CRP';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项筛查到期',
      one: '1 项筛查到期',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你可能有 $count 项预防性筛查需要预约。',
      one: '你可能有 1 项预防性筛查需要预约。',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 => '在健康时间线中检查筛查安排';

  @override
  String get healthInsightScreeningOverdueStep2 => '与医疗服务提供者预约逾期检查';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      '一般健康提醒。实际筛查安排由医疗服务提供者确定。';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return '评分：$score/100。';
  }

  @override
  String get healthInsightFitnessLowTitle => '体能需要关注';

  @override
  String get healthInsightFitnessModerateTitle => '体能有待改善';

  @override
  String get healthInsightStrengthLowTitle => '力量需要关注';

  @override
  String get healthInsightStrengthModerateTitle => '力量有待改善';

  @override
  String get healthInsightSleepLowTitle => '睡眠需要关注';

  @override
  String get healthInsightSleepModerateTitle => '睡眠有待改善';

  @override
  String get healthInsightNutritionLowTitle => '营养需要关注';

  @override
  String get healthInsightNutritionModerateTitle => '营养有待改善';

  @override
  String get healthInsightStressLowTitle => '压力需要关注';

  @override
  String get healthInsightStressModerateTitle => '压力状况有待改善';

  @override
  String get healthInsightCardiometabolicLowTitle => '心血管代谢需要关注';

  @override
  String get healthInsightCardiometabolicModerateTitle => '心血管代谢有待改善';

  @override
  String get healthInsightFitnessActionStep1 => '争取每周进行 150 分钟以上中等强度活动（WHO）';

  @override
  String get healthInsightFitnessActionStep2 => '从每次散步 10 分钟开始，逐步增加';

  @override
  String get healthInsightStrengthActionStep1 => '目标为每周至少 2 天力量训练（WHO）';

  @override
  String get healthInsightStrengthActionStep2 => '关注主要肌群的复合动作';

  @override
  String get healthInsightSleepActionStep1 => '争取每晚睡眠 7 小时以上（AASM）';

  @override
  String get healthInsightSleepActionStep2 => '保持稳定的睡眠作息';

  @override
  String get healthInsightNutritionActionStep1 => '持续记录餐食，改善追踪效果';

  @override
  String get healthInsightNutritionActionStep2 => '先关注达到蛋白质目标';

  @override
  String get healthInsightStressActionStep1 => '查看最近的压力记录';

  @override
  String get healthInsightStressActionStep2 => '每天尝试 5 分钟呼吸练习或冥想';

  @override
  String get healthInsightCardiometabolicActionStep1 => '继续定期监测';

  @override
  String get healthInsightCardiometabolicActionStep2 => '咨询医疗服务提供者进行解读';

  @override
  String get screeningAnnualCheckupTitle => '年度健康体检';

  @override
  String get screeningAnnualCheckupRationale => '建议所有成年人每年进行一次。';

  @override
  String get screeningBloodPanelTitle => '年度血液检查组';

  @override
  String get screeningBloodPanelRationale => '每年进行全面血液检查，用于追踪基线。';

  @override
  String get screeningDentalTitle => '牙科检查';

  @override
  String get screeningDentalRationale => '为维护口腔健康，建议每 6 个月检查一次。';

  @override
  String get screeningEyeExamTitle => '眼科检查';

  @override
  String get screeningEyeExamRationale => '建议每 1–2 年进行眼科检查。';

  @override
  String get screeningEyeExamRationaleSenior => '建议 60 岁以上成年人每年进行眼科检查。';

  @override
  String get screeningBloodPressureTitle => '血压检查';

  @override
  String get screeningBloodPressureRationale => '建议所有成年人定期监测血压。';

  @override
  String get screeningLipidPanelTitle => '血脂检查组';

  @override
  String get screeningLipidPanelRationale => '未满 40 岁的成年人每 4–6 年进行血脂筛查。';

  @override
  String get screeningLipidPanelRationaleSenior => '建议 40 岁以上成年人每年进行血脂检测。';

  @override
  String get screeningDiabetesTitle => '糖尿病筛查（HbA1c / 空腹血糖）';

  @override
  String get screeningDiabetesRationale => '建议 35 岁以上成年人每 3 年进行糖尿病筛查。';

  @override
  String get screeningColonTitle => '结直肠癌筛查';

  @override
  String get screeningColonRationale => '建议从 45 岁开始进行结直肠筛查。';

  @override
  String get screeningSkinTitle => '皮肤癌筛查';

  @override
  String get screeningSkinRationale => '建议每年进行皮肤检查。';

  @override
  String get healthAnalyticsEmpty => '目前健康数据不足以分析。开始记录活动、睡眠和饮食后，这里会显示个人洞察。';

  @override
  String get genericError => '出现了问题，请重试。';

  @override
  String get paywallUpgradeCta => '升级';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => '月度摘要';

  @override
  String get paywallLabelHealthAnalytics => '健康分析';

  @override
  String get paywallLabelEducationAnalytics => '教育分析';

  @override
  String get appShellOfflineBanner => '离线——更改正在保存到本地';

  @override
  String get paywallLabelAiJournal => 'AI 日记';

  @override
  String get lifeJournalSaveFailed => '无法保存，文本仍在输入框中，请重试。';

  @override
  String get paywallLabelTrackers => '测量';

  @override
  String get paywallLabelCrossDomain => '跨领域洞察';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value 分钟';
  }

  @override
  String get unitHourShort => '小时';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target 分钟';
  }

  @override
  String unitDaysShort(String value) {
    return '$value 天';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get routineTypeAvoidLabel => '戒除';

  @override
  String get bloodCategoryHematology => '血液学';

  @override
  String get bloodCategoryMetabolic => '代谢';

  @override
  String get bloodCategoryLipid => '血脂';

  @override
  String get bloodCategoryLiver => '肝脏';

  @override
  String get bloodCategoryKidney => '肾脏';

  @override
  String get bloodCategoryThyroid => '甲状腺';

  @override
  String get bloodCategoryHormone => '激素';

  @override
  String get bloodCategoryVitamin => '维生素';

  @override
  String get bloodCategoryMineral => '矿物质';

  @override
  String get bloodCategoryInflammation => '炎症';

  @override
  String get bloodCategoryCardiac => '心脏';

  @override
  String get meditationLevelBeginner => '初级';

  @override
  String get meditationLevelIntermediate => '中级';

  @override
  String get meditationLevelAdvanced => '高级';

  @override
  String get meditationProg1Title => '7 天正念';

  @override
  String get meditationProg1Style => '正念';

  @override
  String get meditationProg1Duration => '7 天 × 10 分钟';

  @override
  String get meditationProg1Desc => '回归呼吸、身体扫描、觉察当下。';

  @override
  String get meditationProg1S1 => '第 1 天——只关注呼吸（10 分钟）';

  @override
  String get meditationProg1S2 => '第 2 天——身体扫描（10 分钟）';

  @override
  String get meditationProg1S3 => '第 3 天——观察想法（12 分钟）';

  @override
  String get meditationProg1S4 => '第 4 天——声音觉察（10 分钟）';

  @override
  String get meditationProg1S5 => '第 5 天——行走冥想（15 分钟）';

  @override
  String get meditationProg1S6 => '第 6 天——开放觉察（15 分钟）';

  @override
  String get meditationProg1S7 => '第 7 天——感恩与意图（12 分钟）';

  @override
  String get meditationProg2Title => 'Metta（慈心）';

  @override
  String get meditationProg2Style => '慈心';

  @override
  String get meditationProg2Duration => '14 天 × 12 分钟';

  @override
  String get meditationProg2Desc => '先向自己，再向亲近的人，最后向所有人传递慈悲。';

  @override
  String get meditationProg2S1 => '第 1 周——关爱自己';

  @override
  String get meditationProg2S2 => '第 2 周——面向亲人、陌生人及所有人';

  @override
  String get meditationProg3Title => '呼吸练习计划';

  @override
  String get meditationProg3Style => '调息法';

  @override
  String get meditationProg3Duration => '21 天 × 15 分钟';

  @override
  String get meditationProg3Desc => '4-7-8、箱式呼吸和交替鼻孔呼吸技巧。';

  @override
  String get meditationProg3S1 => '第 1 周——4-7-8 呼吸';

  @override
  String get meditationProg3S2 => '第 2 周——箱式呼吸（4-4-4-4）';

  @override
  String get meditationProg3S3 => '第 3 周——Nadi Shodhana（交替鼻孔呼吸）';

  @override
  String get meditationProg4Title => '睡眠冥想';

  @override
  String get meditationProg4Style => '瑜伽休息术';

  @override
  String get meditationProg4Duration => '灵活安排 × 20 分钟';

  @override
  String get meditationProg4Desc => '在床上放松全身，逐渐进入睡眠。';

  @override
  String get meditationProg4S1 => '身体扫描（20 分钟）';

  @override
  String get meditationProg4S2 => '瑜伽休息术轮换觉察（20 分钟）';

  @override
  String get meditationProg4S3 => '计数与呼吸（15 分钟）';

  @override
  String get meditationProg5Title => '专注力培养';

  @override
  String get meditationProg5Style => '集中注意力';

  @override
  String get meditationProg5Duration => '30 天 × 12 分钟';

  @override
  String get meditationProg5Desc => '单点专注与持续注意。';

  @override
  String get meditationProg5S1 => '第 1 周——凝视烛焰';

  @override
  String get meditationProg5S2 => '第 2 周——重复真言';

  @override
  String get meditationProg5S3 => '第 3 周——计数（1–10）';

  @override
  String get meditationProg5S4 => '第 4 周——开放注意';

  @override
  String get meditationProg6Title => 'Vipassana（内观）';

  @override
  String get meditationProg6Style => '内观';

  @override
  String get meditationProg6Duration => '60 天 × 30 分钟';

  @override
  String get meditationProg6Desc => '观察想法与感受的无常本质。';

  @override
  String get meditationProg6S1 => '第 1 个月——Anapana（呼吸觉察）';

  @override
  String get meditationProg6S2 => '第 2 个月——Vipassana（身体感受）';

  @override
  String legalLastUpdated(String date) {
    return '最后更新：$date';
  }

  @override
  String get legalPrivacyTitle => '隐私政策';

  @override
  String get legalPrivacyUpdatedDate => '2026年12月30日';

  @override
  String get legalPrivacyContact =>
      '数据删除、可携带或反对处理请求请联系：support@yulalab.com。依据 GDPR / KVKK，将在 30 天内答复。';

  @override
  String get legalPrivacyS1Heading => '1. 我们收集的数据';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS 主要在设备上处理健康、财务、教育和生活数据。如果创建账户，邮箱和身份验证记录会存储在 Supabase 中。应用使用随机生成的设备标识符，区分安装实例和同步冲突。';

  @override
  String get legalPrivacyS1P2 => '可能收集的数据：';

  @override
  String get legalPrivacyS1P3 => '• 账户：邮箱、经过哈希处理的密码';

  @override
  String get legalPrivacyS1P4 =>
      '• 健康：你自己记录的睡眠、训练、饮食、药物和生命体征数据。经你许可，LifeOS 只从 Apple Health / Health Connect 读取步数、睡眠和锻炼数据；只有在周期记录中另行允许时，才会读取经期日期。LifeOS 不会向这些应用写入任何内容。';

  @override
  String get legalPrivacyS1P5 => '• 财务：交易、预算、目标和订阅记录';

  @override
  String get legalPrivacyS1P6 => '• 生活：习惯、日记、感恩、愿景';

  @override
  String get legalPrivacyS1P7 =>
      '• 诊断：仅在你明确启用崩溃报告时发送 Sentry 错误报告。发送前会移除用户和邮箱字段，但可能保留设备、操作系统及错误的技术背景。';

  @override
  String get legalPrivacyS1P8 =>
      '• AI：在线文本处理需要每次请求单独批准。批准界面会显示所选文本、相关本地参考日期、提供方和模型。云同步同意并不授权 AI 数据共享。';

  @override
  String get legalPrivacyS1P9 => '• 技术标识：随机生成的设备标识符、应用版本和同步状态信息';

  @override
  String get legalPrivacyS2Heading => '2. 数据存储';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS 在应用本地存储中保存记录。保护措施取决于平台和存储类型；大脑设置会显示当前存储状态。可选云同步在你启用前保持关闭。';

  @override
  String get legalPrivacyS2P2 =>
      '如果你明确启用云同步，受支持的追踪器内容、设备标识符及时间戳将发送至 Supabase。访问受账户身份和行级安全性限制；对在线系统不作绝对访问或可用性保证。';

  @override
  String get legalPrivacyS3Heading => '3. 第三方服务';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase（账户及可选同步）：处理邮箱和身份验证记录；启用同步后，还会处理受支持的追踪器内容和同步技术字段。';

  @override
  String get legalPrivacyS3P2 => '• 在线 AI 为可选功能，每次请求均需单独批准确切文本。手动记录无需 AI。';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry（可选诊断）：仅在你明确启用崩溃报告时，才可能发送错误和性能事件。自动会话追踪已关闭；用户和邮箱字段会移除，但可能保留技术背景。';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing：订阅管理。';

  @override
  String get legalPrivacyS3P5 => '• Apple Health / Health Connect：仅经你许可后读取。';

  @override
  String get legalPrivacyS4Heading => '4. AI 数据使用';

  @override
  String get legalPrivacyS4P1 =>
      '在线 AI 可用时，已批准文本经身份验证的 LifeOS 网关传递给批准界面具名的提供方。仅发送所选文本及所需参考日期，不会自动附加已保存记录、音频或照片。网关会保留请求标识符、账户 / 会话标识符、配额时间戳及令牌 / 费用计数，用于访问和用量控制；配额账本不存储原始提示词或模型回复。提供方处理受其适用条款约束。本地手动记录不需要 AI 或云同步。';

  @override
  String get legalPrivacyS5Heading => '5. 你的 GDPR / KVKK 权利';

  @override
  String get legalPrivacyS5P1 => '依据 GDPR 和 KVKK，你享有以下权利：';

  @override
  String get legalPrivacyS5P2 => '• 访问数据并索取副本（我 → 导出）';

  @override
  String get legalPrivacyS5P3 => '• 更正数据';

  @override
  String get legalPrivacyS5P4 =>
      '• 请求删除账户和数据（设置 → 账号 → 永久删除我的账户，或使用网页删除步骤）。本地结果无法证明远程删除，请等待单独确认。出于运营或法律要求，删除回执、服务错误日志、安全或审计记录以及商店账单历史可能会被保留。';

  @override
  String get legalPrivacyS5P5 => '• 反对处理';

  @override
  String get legalPrivacyS5P6 => '• 将数据迁移至其他服务（JSON 导出）';

  @override
  String get legalPrivacyS6Heading => '6. 儿童隐私';

  @override
  String get legalPrivacyS6P1 => 'LifeOS 仅面向成年人。你必须年满 18 岁才能使用。';

  @override
  String get legalPrivacyS7Heading => '7. 变更';

  @override
  String get legalPrivacyS7P1 => '政策变更时，我们会发送应用内通知。对于重大变更，我们会再次征求你的同意。';

  @override
  String get legalTermsTitle => '服务条款';

  @override
  String get legalTermsUpdatedDate => '2026年10月20日';

  @override
  String get legalTermsContact => '法律问题与投诉请联系：support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. 服务说明';

  @override
  String get legalTermsS1P1 =>
      'LifeOS 是个人生活操作系统，帮助你在一个应用中追踪健康、财务、教育、生活和车辆数据。它仅供信息参考，不构成医疗、财务或法律建议。';

  @override
  String get legalTermsS2Heading => '2. 账户责任';

  @override
  String get legalTermsS2P1 => '你有责任维护账户安全并对密码保密。如发现账户被未经授权使用，请尽快通知我们。';

  @override
  String get legalTermsS3Heading => '3. 订阅与费用';

  @override
  String get legalTermsS3P1 =>
      'LifeOS 核心功能免费。可用方案名称、计费周期、价格和销售状态，以购买时 App Store 或 Google Play 的已签名购买界面所示内容为准。旧版购买也可能被识别，用于恢复或迁移；本文件不构成任何特定方案的要约。';

  @override
  String get legalTermsS3P2 =>
      '订阅将按照商店显示的价格、计费周期和续订条款自动续订。请根据该商店的条款，在下一计费日期前管理或取消续订。卸载 LifeOS 或删除 LifeOS 账户，并不会自动取消商店订阅。';

  @override
  String get legalTermsS3P3 =>
      '请通过购买订阅的商店管理订阅或申请退款。Apple：https://support.apple.com/118428 和 https://support.apple.com/118223。Google Play：https://support.google.com/googleplay/answer/7018481 和 https://support.google.com/googleplay/answer/2479637。退款资格和取消规则因国家或地区而异。你的强制性法定权利不受影响。';

  @override
  String get legalTermsS4Heading => '4. 禁止用途';

  @override
  String get legalTermsS4P1 => '禁止将 LifeOS 用于以下行为：';

  @override
  String get legalTermsS4P2 => '• 非法活动';

  @override
  String get legalTermsS4P3 => '• 未经授权访问其他用户的数据';

  @override
  String get legalTermsS4P4 => '• 对服务进行逆向工程';

  @override
  String get legalTermsS4P5 => '• 发送垃圾信息、创建虚假账户、自动抓取数据';

  @override
  String get legalTermsS5Heading => '5. 医疗 / 财务免责声明';

  @override
  String get legalTermsS5P1 =>
      'LifeOS 健康建议和 AI 洞察仅供信息参考。医疗问题请咨询医生，财务决策请咨询财务顾问。';

  @override
  String get legalTermsS6Heading => '6. 责任限制';

  @override
  String get legalTermsS6P1 =>
      'LifeOS 按“现状”提供，不保证不间断或无错误运行。我们不承担数据丢失或直接、间接损害责任，建议定期备份。';

  @override
  String get legalTermsS7Heading => '7. 终止';

  @override
  String get legalTermsS7P1 =>
      '如果违反本条款，我们保留暂停或关闭账户的权利。你也可随时删除账户（设置 → 账号 → 永久删除我的账户）。';

  @override
  String get legalTermsS8Heading => '8. 适用法律';

  @override
  String get legalTermsS8P1 => '本条款适用土耳其共和国法律。争议由伊斯坦布尔法院管辖。';

  @override
  String get routerMissingDateParam => '缺少日期参数';

  @override
  String get routerMissingTrackerId => '缺少测量 ID';

  @override
  String get routerMissingTaskId => '缺少任务 ID';

  @override
  String get routerNotFoundTitle => '未找到页面';

  @override
  String routerNotFoundMessage(String location) {
    return '找不到你要查找的内容。\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => '返回首页';

  @override
  String get homeDomainAssets => '资产';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
      one: '1 项资产',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项到期',
      one: '1 项到期',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => '资产';

  @override
  String get assetsEmpty => '暂无资产。添加第一项资产，例如车辆、家电或其他想追踪的物品。';

  @override
  String get assetsEmptyCta => '添加资产';

  @override
  String get assetsKindVehicle => '车辆';

  @override
  String get assetsKindAppliance => '家电';

  @override
  String get assetsKindElectronics => '电子产品';

  @override
  String get assetsKindOther => '其他';

  @override
  String get assetsFuelGasoline => '汽油';

  @override
  String get assetsFuelDiesel => '柴油';

  @override
  String get assetsFuelHybrid => '混合动力';

  @override
  String get assetsFuelEv => '纯电（EV）';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => '其他';

  @override
  String get assetsFieldName => '名称';

  @override
  String get assetsFieldPurchaseDate => '购买日期（可选）';

  @override
  String get assetsFieldPurchaseCost => '购买费用（可选）';

  @override
  String get assetsFieldWarrantyUntil => '保修截止日期（可选）';

  @override
  String get assetsFieldInsuranceRenewal => '保险续保日期（可选）';

  @override
  String get assetsFieldSerialNo => '序列号（可选）';

  @override
  String get assetsFieldMake => '品牌';

  @override
  String get assetsFieldModel => '车型';

  @override
  String get assetsFieldModelYear => '车型年份';

  @override
  String get assetsFieldMileage => '里程（km）';

  @override
  String get assetsSectionVehicleDetails => '车辆详情';

  @override
  String get assetsSave => '保存';

  @override
  String get assetsFormAddTitle => '添加资产';

  @override
  String get assetsFormEditTitle => '编辑资产';

  @override
  String get assetsValidationNameRequired => '请填写名称';

  @override
  String get assetsEditButton => '编辑';

  @override
  String get assetsSectionReminders => '提醒';

  @override
  String get assetsSectionRecords => '记录';

  @override
  String get assetsReminderKindOilChange => '更换机油';

  @override
  String get assetsReminderKindInspection => '检查';

  @override
  String get assetsReminderKindTireSeasonal => '季节性轮胎';

  @override
  String get assetsReminderKindBattery12v => '12V 电池';

  @override
  String get assetsReminderKindBrakeFluid => '制动液';

  @override
  String get assetsReminderKindService => '保养';

  @override
  String get assetsReminderKindCustom => '提醒';

  @override
  String get assetsReminderWarranty => '保修即将到期';

  @override
  String get assetsReminderInsurance => '保险续保';

  @override
  String get assetsDueBadge => '当前到期';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后',
      one: '1 天后',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '还剩 $km km',
      one: '还剩 1 km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => '设置保养日程';

  @override
  String get assetsApplyTemplatesSub => '根据车辆燃料类型，添加标准提醒（更换机油、轮胎、检查等）。';

  @override
  String get assetsApplyTemplatesDone => '保养提醒已安排，日期临近时会显示在这里。';

  @override
  String get assetsRemindersEmpty => '暂无提醒。';

  @override
  String get assetsRecordsEmpty => '暂无记录。';

  @override
  String get assetsRecordAdd => '添加记录';

  @override
  String get assetsRecordTypeService => '保养';

  @override
  String get assetsRecordTypeFuel => '燃油';

  @override
  String get assetsRecordTypeCharge => '充电';

  @override
  String get assetsRecordTypeInsurance => '保险';

  @override
  String get assetsRecordTypeTax => '税费';

  @override
  String get assetsRecordTypeRepair => '维修';

  @override
  String get assetsRecordTypeInspection => '检查';

  @override
  String get assetsRecordTypeOther => '其他';

  @override
  String get assetsRecordFieldAmount => '金额（可选）';

  @override
  String get assetsRecordFieldDate => '日期';

  @override
  String get assetsRecordFieldOdometer => '里程表读数（km，可选）';

  @override
  String get assetsRecordFieldEnergy => '能量（kWh，可选）';

  @override
  String get assetsRecordFieldNote => '备注（可选）';

  @override
  String get assetsDeleteConfirmTitle => '删除资产？';

  @override
  String get assetsDeleteConfirmBody => '其记录和提醒也将一并删除。此操作无法撤销。';

  @override
  String get assetsDeleteConfirmConfirm => '删除';

  @override
  String get assetsDeleteConfirmCancel => '取消';

  @override
  String get assetsRecordDeleteConfirmTitle => '删除记录？';

  @override
  String get assetsRecordDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get assetsMileageUpdate => '更新里程';

  @override
  String get assetsMileageUpdateField => '当前里程（km）';

  @override
  String get assetsRecordFinanceToggle => '同时在财务中记录为支出';

  @override
  String get assetsRecordFinanceSnack => '记录已添加 · 已记入财务';

  @override
  String get assetsRecordBridgedTag => '已记入财务';

  @override
  String get assetsDueNotifTitle => '你的一项资产有日期即将到来';

  @override
  String get assetsDueNotifBody => '检查相关提醒，未经你操作不会记录任何内容。';

  @override
  String get importTitle => '导入数据';

  @override
  String get importIntro =>
      '你的数据属于你。导入从其他应用导出的文件，在任何数据进入 LifeOS 前，你都可以查看并批准每一行。';

  @override
  String get importSupportedFormats =>
      '支持格式：Fuelio · Drivvo · Daylio · Loop Habit Tracker · 通用 CSV';

  @override
  String get importPickFile => '选择文件';

  @override
  String get importDrivvoUnsupported => '无法验证此 Drivvo 文件的具体格式。请与我们分享，我们将添加支持。';

  @override
  String get importGenericPreviewTitle => '前 5 行';

  @override
  String get importHasHeader => '首行为表头';

  @override
  String get importColumnDate => '日期 *';

  @override
  String get importColumnAmount => '金额 *';

  @override
  String get importColumnType => '类型';

  @override
  String get importColumnCategory => '分类';

  @override
  String get importColumnNote => '备注';

  @override
  String get importColumnNone => '无';

  @override
  String importColumnGeneric(int index) {
    return '第 $index 列';
  }

  @override
  String get importPreviewButton => '预览';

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
    return '已读取 $_temp0 行 · $_temp1 个错误';
  }

  @override
  String importErrorLine(int line, String reason) {
    return '第 $line 行：$reason';
  }

  @override
  String get importReasonBadDate => '无法读取日期';

  @override
  String get importReasonBadNumber => '无法读取数字';

  @override
  String get importReasonMissingField => '缺少必填字段';

  @override
  String get importReasonUnknownMood => '无法识别心情标签';

  @override
  String get importReasonEmptyRow => '空行';

  @override
  String get importReasonTooFewColumns => '列数不足';

  @override
  String get importWarnMultiVehicle => '此文件包含多辆车，仅读取了第一辆车的记录。';

  @override
  String importFormatDetected(String format) {
    return '格式：$format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => '通用 CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => '目标车辆';

  @override
  String get importTargetVehicleMissing => '请先在资产中添加车辆，燃油和费用行需要目标车辆。';

  @override
  String get importTargetVehicleMissingCta => '前往资产';

  @override
  String get importTargetHabitsTitle => '习惯映射';

  @override
  String get importSkipHabit => '跳过';

  @override
  String get importIncludeDuplicates => '同时添加重复项';

  @override
  String get importIncludeDuplicatesWarn => '重复行也会写入，每日总计可能因此偏高。';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '待写入 $apply 行 · 重复 $duplicate 行 · 无目标 $noTarget 行';
  }

  @override
  String get importDecisionApply => '应用';

  @override
  String get importDecisionDuplicate => '重复';

  @override
  String get importDecisionNoTarget => '无目标';

  @override
  String get importApplyCta => '导入';

  @override
  String get importResultTitle => '导入完成';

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
    return '已写入 $_temp0 行 · 跳过 $_temp1 行重复项 · 跳过 $_temp2 行无目标项';
  }

  @override
  String importResultByKind(String parts) {
    return '已写入 $parts';
  }

  @override
  String get importKindFinanceExpense => '支出';

  @override
  String get importKindFinanceIncome => '收入条目';

  @override
  String get importKindMood => '心情条目';

  @override
  String get importKindFuelRecord => '燃油记录';

  @override
  String get importKindCostRecord => '费用记录';

  @override
  String get importKindHabitCheck => '习惯勾选';

  @override
  String get importDoneCta => '完成';

  @override
  String get importRestartCta => '导入另一个文件';

  @override
  String get settingsRowImportTitle => '导入数据';

  @override
  String get settingsRowImportSub => '从 Fuelio、Daylio、Loop 或 CSV 文件导入数据';

  @override
  String get yourDataNoLockIn => '你的数据属于你：随时导出，或从其他应用导入。';

  @override
  String get exportNoLockInIntro => '不被锁定：这里导出的所有内容都归你保留。';

  @override
  String get importMoodMapTitle => '匹配心情标签';

  @override
  String get importMoodMapSub => '此文件使用了默认无法识别的自定义心情标签。请将各标签匹配到相应级别，或跳过。';

  @override
  String get importMoodMapSkip => '跳过';

  @override
  String get importMoodLevel1 => '1 糟糕';

  @override
  String get importMoodLevel2 => '2 差';

  @override
  String get importMoodLevel3 => '3 一般';

  @override
  String get importMoodLevel4 => '4 好';

  @override
  String get importMoodLevel5 => '5 很棒';

  @override
  String get importMoodMapContinue => '继续';

  @override
  String get importDecimalSep => '小数分隔符';

  @override
  String get importDecimalSepAuto => '自动';

  @override
  String get importDecimalSepDot => '点号（1234.56）';

  @override
  String get importDecimalSepComma => '逗号（1234,56）';

  @override
  String get importReasonAmbiguousNumber => '数字含义不明确，请选择小数分隔符';

  @override
  String get importWarnMultiMood => '部分日期有多条心情记录，仅保留了文件中最后一条。';

  @override
  String get coursesTitle => '课程';

  @override
  String get coursesEmpty => '暂无课程。添加第一项，可以是学校课程、在线课程或正在研读的书籍。';

  @override
  String get coursesEmptyCta => '添加课程';

  @override
  String get booksAddCta => '添加书籍';

  @override
  String get booksEditTitle => '编辑书籍';

  @override
  String get courseFormAddTitle => '添加课程';

  @override
  String get courseFormEditTitle => '编辑课程';

  @override
  String get courseFormFieldName => '名称';

  @override
  String get courseFormFieldPlatform => '平台（可选）';

  @override
  String get courseFormFieldStartDate => '开始日期';

  @override
  String get courseFormFieldEndDate => '结束日期（可选）';

  @override
  String get courseFormFieldProgress => '进度（%）';

  @override
  String get courseFormFieldCertificateUrl => '证书 URL（可选）';

  @override
  String get courseFormSave => '保存';

  @override
  String get courseFormValidationNameRequired => '请填写名称';

  @override
  String get courseFormValidationCertificateUrl =>
      '请输入有效链接（以 http:// 或 https:// 开头）';

  @override
  String get courseFormValidationEndDate => '结束日期不能早于开始日期';

  @override
  String get courseTypeSchool => '学校';

  @override
  String get courseTypeOnline => '在线';

  @override
  String get courseTypeSelfStudy => '自学';

  @override
  String get courseTypeBook => '书籍';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => '打开证书';

  @override
  String get coursesDeleteConfirmTitle => '删除课程？';

  @override
  String get coursesDeleteAlso => '学习记录和每周目标也将一并删除。';

  @override
  String get coursesDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get coursesDeleteConfirmConfirm => '删除';

  @override
  String get coursesDeleteConfirmCancel => '取消';

  @override
  String get daySummaryPrefix => '今天：';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 节课',
      one: '1 节课',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项例行事项',
      one: '1 项例行事项',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
      one: '1 次训练',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => '无法确认你的订阅';

  @override
  String get entitlementRepairBody =>
      '无法为你的账户验证此订阅。请登录购买时使用的 LifeOS 账户后重试。如果问题持续，请联系支持。';

  @override
  String get entitlementRepairAction => '重新验证';

  @override
  String get entitlementRepairBusy => '正在验证…';

  @override
  String get providerKeysTitle => '提供方密钥';

  @override
  String get providerKeysSubtitle => '管理设备安全存储中的提供方访问权限';

  @override
  String get providerStateNotConfigured => '未配置';

  @override
  String get providerStateStoredUnverified => '已存储，未验证';

  @override
  String get providerStateActiveVerified => '已启用，已验证';

  @override
  String get providerStateAccessDisabled => '访问已禁用';

  @override
  String get providerStateStorageUnavailable => '存储不可用';

  @override
  String get providerKeyFieldLabel => '提供方密钥';

  @override
  String get providerSaveUnverified => '保存，暂不验证';

  @override
  String get providerVerify => '验证';

  @override
  String get providerRemoveKey => '移除密钥';

  @override
  String get providerKeyRemoved => '密钥已移除';

  @override
  String get providerKeyRemovalIncomplete => '提供方访问已禁用，但安全移除尚未完成';

  @override
  String get v6AppearanceTitle => '外观';

  @override
  String get v6ReduceGlass => '减少透明玻璃效果';

  @override
  String get v6ReduceGlassHelp => '使用不透明表面，方便阅读。';

  @override
  String get v6ReduceMotion => '减少动态效果';

  @override
  String get v6AppearanceSaveFailed => '无法保存偏好设置，请重试。';

  @override
  String get v6DailyFlow => '每日流程';

  @override
  String get v6Mood => '心情';

  @override
  String v6OpenArea(String area) {
    return '$area工具';
  }

  @override
  String v6AddRecord(String area) {
    return '在$area中添加记录';
  }

  @override
  String get v6RecordsUnavailable => '无法加载记录';

  @override
  String get v6TodayRecords => '今日记录';

  @override
  String get v6Pending => '到期提醒';

  @override
  String get v6JournalFocus => '添加笔记';

  @override
  String get v6Tasks => '任务';

  @override
  String get v6Inventory => '物品清单';

  @override
  String get v6Study => '学习';

  @override
  String get v6NoRecords => '暂无记录';

  @override
  String get nightBootPreparing => '正在准备工作区…';

  @override
  String get nightBootMigrating => '正在更新本地数据…';

  @override
  String get nightBootMigrationHint => '这可能需要几秒钟。';

  @override
  String get nightBootSecurity => '正在准备安全存储…';

  @override
  String get nightBootKeepOpen => '请保持 LifeOS 开启。';

  @override
  String get todayCaptureUncertain => '部分条目可能已保存。提交修正内容前，请先检查记录。此草稿不会再次提交。';

  @override
  String get todayCaptureBeforeWriteError => '无法打开确认界面。未保存任何内容，草稿可以重试。';

  @override
  String get brainZReportPreviewTitle => '保存前检查';

  @override
  String get brainZReportPreviewBody =>
      '尚未保存任何内容。请检查数值，并选择要保存的新测量数据。现有测量及“今天”条目保持不变。';

  @override
  String get brainZReportAlreadyRecorded => '当天已记录一项测量。该记录会保留，不会重复添加。';

  @override
  String get brainZReportRejected => '部分测量使用不受支持的单位或数据存在冲突，已被排除。请在原始条目中检查。';

  @override
  String get brainZReportConfirmSelected => '保存所选测量';

  @override
  String get brainZReportDiscardPreview => '放弃预览';

  @override
  String get brainZReportUndoSaved => '撤销此次保存';

  @override
  String get brainZReportUndoScope => '只要此屏幕仍然打开且记录未更改，你就可以撤销此次保存。';

  @override
  String get brainZReportReviewFailed =>
      '保存或撤销未能完成。现有数据已保留。请重新检查；如果记录已更改，请在原始条目中查看。';

  @override
  String get brainZReportSaveUndone => '此次保存已撤销，以前的记录保持不变。';

  @override
  String get aiGatewayTitle => '在线 AI';

  @override
  String get aiGatewayDescription =>
      '在线 AI 对每段文本单独征求批准。只有你批准的文本才会发送给 AI 提供方；不使用 AI 时不会共享任何内容。服务器控制每日限额和可用性。手动记录无需 AI。';

  @override
  String get aiGatewayStatusAvailable => '在线 AI 可用。';

  @override
  String get aiGatewayStatusUnavailable => '在线 AI 目前不可用。';

  @override
  String get aiGatewayUnavailable => 'AI 不可用，或会话需要处理。文本已保留，你可以使用手动输入。';

  @override
  String get aiGatewayPaused => 'AI 已在我们这边暂停一段时间。你的文本已保留，没有计入任何次数。你可以使用手动输入。';

  @override
  String get aiGatewayLimit => '已达到 AI 使用限额。文本已保留，仍可手动输入。';

  @override
  String get aiShareTitle => '将此文本分享给 AI？';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return '此文本将经由 LifeOS 服务器发送至 $provider（模型：$model），用于将其转换为可供你核对的记录或回答你的问题。文本可能包含你写下的健康信息或其他敏感个人信息，并将被传输至美国并在当地处理。不会添加其他记录、音频或照片。LifeOS 不会在其服务器上存储该文本或 AI 回复；Anthropic 依据其商业条款保留这些内容。根据 Anthropic 的商业条款，这些内容不会用于训练模型。文本一经发送便无法撤回。每日限额：$limit 次 AI 请求。请检查下方文本。';
  }

  @override
  String get aiShareSend => '我同意，发送';

  @override
  String get aiShareConsentLabel =>
      '我明确同意 Anthropic 为本次请求在美国处理此文本，包括其中可能含有的健康信息。';

  @override
  String get aiSharePrivacyLink => '隐私政策';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC（美国）';

  @override
  String get aiAnswerQuestionOnly => '仅根据你的问题回答，未分享已保存的历史记录。';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      '此回答中的金额并非来自你的记录，可能不准确。要查询你自己的数据，请使用“向我的记录提问”。';

  @override
  String get aiGatewayReviewRequired =>
      '上一次 AI 结果未知。文本已保留。约十分钟后可以发送新的 AI 请求。仍可手动添加记录。';

  @override
  String get aiGatewayNotRetryable =>
      '此文本的上一次结果未知，因此暂时无法再次发送。文本已保留。请约十分钟后重试，或手动添加记录。';

  @override
  String get aiGatewayModelRefused => 'AI 未回应此请求。文本已保留。';

  @override
  String get aiGatewayModelOutputInvalid => 'AI 的回复无法使用。文本已保留，你可以稍后重试。';

  @override
  String get supportSummaryTitle => '支持摘要';

  @override
  String get supportSummaryDescription =>
      '复制前请检查摘要。内容包括应用及构建版本、操作系统、UTC 生成时间、数据结构版本和已保存的同步状态代码。缺失值保持未知。不包含日志和个人内容，不会自动发送任何信息。';

  @override
  String get supportSummaryGenerate => '创建摘要';

  @override
  String get supportSummaryRefresh => '刷新摘要';

  @override
  String get supportSummaryCopy => '复制摘要';

  @override
  String get supportSummaryCopied => '摘要已复制';

  @override
  String get supportSummaryCopyFailed => '无法复制摘要，请重试。';

  @override
  String get supportSummaryGenerateFailed => '无法创建摘要，请重试。';

  @override
  String get legalPrivacyS4P2 =>
      '语音日记和 Z-Report 可能使用系统语音识别。根据设备、操作系统和设置，语音服务提供方可能通过网络处理音频。不保证服务始终可用，也不保证全部处理均在设备上完成。你可以选择键入文本。';

  @override
  String get healthPss10CollectionPaused =>
      '在审核量表使用许可和语言版本期间，暂不提供新的 PSS-10 问卷。现有记录保持不变。其他压力跟踪功能仍可使用。';

  @override
  String get financeManualPendingNotice =>
      '之前的一条记录可能尚未完成。请继续处理该记录，或选择“财务 · 新交易”开始另一条独立记录。';

  @override
  String get financeManualResumeButton => '继续处理记录';

  @override
  String get settingsReauthTitle => '为了你的安全，请重新登录';

  @override
  String get settingsReauthBody =>
      '要删除账户，你最近一次登录必须在过去 10 分钟内。请使用此账户重新登录。你的账户尚未删除。';

  @override
  String get settingsReauthButton => '重新登录';

  @override
  String get settingsReauthButtonSemantics => '重新登录以继续删除你的账户';

  @override
  String get settingsReauthCancelled => '登录未完成。你的账户尚未删除。';

  @override
  String get settingsReauthOtherAccount => '你使用了其他账户登录，因此删除未继续。没有删除任何账户。';

  @override
  String get settingsReauthStillRequired => '无法确认你的登录是最近进行的。你的账户尚未删除。请重试。';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      '目前无法确认能否安全地仅删除此账户。账户和本地记录均未删除。';

  @override
  String get todayStressComputationHeader =>
      '压力指数 — 计算方式\n\n得分 = Σ（权重 × 归一化值）× 100';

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
    return '▸ $name$suffix\n   原始值：$raw\n   $formula\n   归一化值：$normalized\n   权重：$weight\n   贡献：$contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return '合计 = $total\n得分 = $score/100（$level）\n\n参考文献\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 健康：$details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value 千卡';
  }

  @override
  String aiSummaryProtein(String value) {
    return '蛋白质 $value 克';
  }

  @override
  String aiSummaryWater(String value) {
    return '饮水 $value 毫升';
  }

  @override
  String aiSummarySleep(String value) {
    return '睡眠 $value 小时';
  }

  @override
  String aiSummaryCardio(String value) {
    return '有氧 $value 分钟';
  }

  @override
  String get aiSummaryWorkoutDone => '训练 ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type：$amount';
  }

  @override
  String get aiSummaryTxInvest => '投资';

  @override
  String get aiSummaryTxWithdraw => '取款';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 学习：$minutes 分钟';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 一致度：$score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ 无法理解：$reason';
  }

  @override
  String healthStressAverage(String value) {
    return '平均：$value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label：$value';
  }

  @override
  String get healthCardioFactorAge => '年龄';

  @override
  String get healthCardioFactorSystolic => '收缩压';

  @override
  String get healthCardioFactorTotalCholesterol => '总胆固醇';

  @override
  String get healthCardioFactorMaleSex => '男性';

  @override
  String get healthCardioFactorSmoking => '目前吸烟';

  @override
  String get receiptScanAction => '扫描小票';

  @override
  String get receiptScanRationaleTitle => '扫描小票';

  @override
  String get receiptScanRationaleBody =>
      '相机只为这次扫描打开。小票在你的设备上读取；图片不会保存，也不会发送到任何地方。识别出的金额、日期和商家会先给你确认。';

  @override
  String get receiptScanContinue => '继续';

  @override
  String get receiptScanCancel => '取消';

  @override
  String get receiptScanUnavailable => '小票扫描暂时不可用。你可以直接输入金额。';

  @override
  String get receiptScanNoTotal => '这张小票上没有找到合计金额。请让整张小票入镜后重试，或直接输入金额。';

  @override
  String get receiptScanFallbackLabel => '小票';

  @override
  String receiptScanSheetDated(String date) {
    return '小票日期：$date。图片已在你的设备上读取，未被保留。';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return '小票上没有清晰的日期，因此将记录在 $date。图片已在你的设备上读取，未被保留。';
  }

  @override
  String get mcpSettingsTitle => '连接你的 AI 客户端';

  @override
  String get mcpSettingsSub => '为你自己的 AI 应用提供只读访问';

  @override
  String get mcpIntro => '让你自己的 AI 应用（Claude、ChatGPT 等）以只读方式访问你所选类别的摘要。';

  @override
  String get mcpConsent =>
      '通过此连接，所选类别的摘要会加密存储在服务器上。当你的 AI 客户端请求时，服务器只在那一刻打开它，且不保存。任何持有令牌的人都能读取此摘要；请勿分享。';

  @override
  String get mcpLabelField => '连接名称';

  @override
  String get mcpCategoriesLabel => '类别';

  @override
  String get mcpCategoryOffHint => '已在导师记忆中关闭';

  @override
  String get mcpDurationLabel => '时长';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0 天';
  }

  @override
  String get mcpCreate => '创建连接';

  @override
  String get mcpNoCategory => '请至少选择一个类别。';

  @override
  String get mcpTokenOnceTitle => '现在复制你的令牌';

  @override
  String get mcpTokenOnceBody => '此令牌不会再次显示。持有者都能读取摘要；请勿分享。';

  @override
  String get mcpCopy => '复制';

  @override
  String get mcpCopied => '已复制';

  @override
  String get mcpDone => '完成';

  @override
  String get mcpConnections => '你的连接';

  @override
  String mcpExpires(String date) {
    return '$date 到期';
  }

  @override
  String get mcpRevoked => '已撤销';

  @override
  String get mcpRevokeWaiting => '已在此手机上结束。一旦能连接到服务器，就会通知服务器。';

  @override
  String get mcpRevoke => '撤销';

  @override
  String get mcpAccessLog => '访问日志';

  @override
  String get mcpAccessLogEmpty => '暂无访问。';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0 项';
  }

  @override
  String get mcpUnavailable => '连接服务器尚未就绪。';

  @override
  String get mcpApproveTitle => '访问请求';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client 请求读取你的记录摘要。回复将发送到 $host。';
  }

  @override
  String get mcpPeriodLabel => '数据范围：最近';

  @override
  String get mcpApproveSample => '它将收到的内容示例';

  @override
  String get mcpApproveSampleEmpty => '这段时间内这些领域没有内容。';

  @override
  String mcpApproveKinds(String kinds) {
    return '按天分享的内容：$kinds。';
  }

  @override
  String get mcpApprovePatterns => '以及这段时间内它们之间发现的规律。';

  @override
  String get mcpApproveSampleFailed => '无法生成摘要，因此现在无法分享任何内容。';

  @override
  String mcpApproveEnds(String client) {
    return '$client 取走访问权 15 分钟后访问结束；你撤销时立即结束。';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client 请求了健康领域。健康记录不会与外部应用共享。';
  }

  @override
  String get mcpApproveHealthNote =>
      '来自 Apple Health 或 Health Connect 的数据绝不会被共享。';

  @override
  String get mcpApproveIrreversible => '应用已经读取的内容无法收回。';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client 所在国家：$country。你允许共享的内容会离开本应用并发送到那里。';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client 收到的内容适用它自己的条款，而不是 LifeOS 的条款。';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return '根据其条款，$client 不会用这些数据训练 AI 模型。';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return '根据其条款，$client 可能会用这些数据训练 AI 模型。';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return '根据其条款，你可以在 $client 的设置中决定是否允许用这些数据训练 AI 模型。';
  }

  @override
  String get mcpApproveTermsLink => '阅读其条款';

  @override
  String get mcpApproveAllow => '允许';

  @override
  String get mcpApproveDeny => '拒绝';

  @override
  String mcpApproveDone(String client) {
    return '已授予访问。你可以返回 $client。';
  }

  @override
  String get mcpApproveRefused => '无法回应此请求：发送请求的应用未知，或链接不完整。';

  @override
  String get mcpApproveConsent => '请先在隐私设置中允许外部应用访问。';

  @override
  String get mcpServerAddress => 'AI 应用的地址';

  @override
  String get mcpServerAddressHint => '在你的 AI 应用中添加此地址。之后它每次都会在这里请求你的批准。';

  @override
  String get aiReportEmailAction => '通过邮件发送给支持团队';

  @override
  String get aiReportIncludeAnswer => '附上回答内容';

  @override
  String get aiReportEmailSubject => 'LifeOS AI 回答报告';

  @override
  String aiReportNoMail(String email) {
    return '未找到邮件应用。请写信至 $email。';
  }

  @override
  String get crisisTitle => '你并不孤单';

  @override
  String get crisisBody =>
      '谢谢你写下这些。LifeOS 无法在紧急情况下提供帮助，这段文字也没有发送给 AI。如果你正处于紧急危险中，请拨打当地的紧急电话。你可以在下方找到你所在国家免费且保密的求助热线。';

  @override
  String get crisisFindHelpline => '查找求助热线';

  @override
  String get crisisClose => '关闭';

  @override
  String get settingsRowCoachingTitle => '辅导';

  @override
  String get settingsRowCoachingSub => '选择辅导语气';

  @override
  String get settingsRowMemoryTitle => '记忆';

  @override
  String get settingsRowMemorySub => 'LifeOS 从你确认的记录中记住的内容';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOS 记住的内容。';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return '你的记录中，$a和$b之间还没有稳定的关联。';
  }

  @override
  String get aiShareTemporaryNote =>
      '临时聊天：LifeOS 服务器既不保存这段文字，也不保存用于识别它的校验值。（其余不变）';

  @override
  String dataGoesTo(String places) {
    return '去向：$places。';
  }

  @override
  String get dataPlaceThisPhone => '这部手机';

  @override
  String get dataPlaceLifeosServer => 'LifeOS 服务器（Supabase）';

  @override
  String dataPlaceAiProvider(String provider) {
    return '在线 AI 提供方 $provider';
  }

  @override
  String get dataPlaceApprovedAiText => '经 LifeOS 服务器发往在线 AI，仅限你每次批准的文字';

  @override
  String get dataPlaceCrashService => '崩溃报告服务 Sentry';

  @override
  String get dataPlaceExternalTool => '你连接的外部 AI 工具';

  @override
  String get aiMadeTag => '由 AI 生成';

  @override
  String get dataPlaceSpeechService => '手机的语音识别服务（可能在线处理你的语音）';

  @override
  String get dataPlaceAiProviderUnnamed => '在线 AI 提供方，每次发送前会告知名称';

  @override
  String get mcpConsentNeeded => '外部 AI 访问已关闭，因此没有发送任何内容。请先在“权限”中开启。';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '本次对话最近的 $_temp0 条消息（你的问题和 AI 回复）也会作为上下文一并发送。LifeOS 不会在服务器上保存这些内容。';
  }

  @override
  String get aiAnswerConversationOnly => '仅根据本次对话回答，未分享已保存的记录。';

  @override
  String get brainChatNew => '新对话';

  @override
  String get brainChatDeviceOnly => '本次对话仅保存在此设备的内存中，不会被存储或同步。';

  @override
  String get xferFeatureName => '我要换手机';

  @override
  String get xferNewPhoneEntry => '我有旧手机的备份';

  @override
  String get xferSettingsSub => '通过加密文件，将你的数据迁移到新手机';

  @override
  String get xferExportIntro =>
      '这会生成一个包含你数据的加密文件和一个代码。请将文件放到新手机上，并在新手机上输入该代码。除非你分享该文件，否则任何内容都不会离开这部手机。';

  @override
  String get xferExportCreate => '创建迁移文件';

  @override
  String get xferExportWorking => '正在准备你的文件…';

  @override
  String get xferExportCodeTitle => '你的迁移代码';

  @override
  String get xferExportCodeNote =>
      '请记下此代码，或将其保存在安全的地方。没有它就无法打开文件，且应用不会保存该代码。请不要将代码与文件一起发送。';

  @override
  String get xferExportShare => '分享文件';

  @override
  String xferExportErrKeys(String contact) {
    return '无法读取这部手机上的安全密钥，因此没有打包任何内容。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return '无法打开你的数据进行打包。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferExportErrConsistency => '目前无法生成你数据的一致副本。未做任何更改。请关闭其他应用后重试。';

  @override
  String get xferExportErrVerify => '无法验证副本，因此未生成文件。未做任何更改。请重试。';

  @override
  String xferExportErrUnsupported(String contact) {
    return '这部手机上有一个此版本无法安全打包的数据文件，因此未创建迁移文件：数据不全的文件比没有文件更糟。这部手机上的数据完好无损。请联系 $contact，我们会帮助你迁移。';
  }

  @override
  String xferExportErrOther(String contact) {
    return '无法创建迁移文件。未做任何更改。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferContactSupport => '联系支持';

  @override
  String get xferRestoreIntro =>
      '请选择你在旧手机上创建的迁移文件，并输入其代码。此操作仅适用于尚无 LifeOS 数据的手机。';

  @override
  String get xferRestorePickFile => '选择迁移文件';

  @override
  String xferRestoreFileChosen(String name) {
    return '文件：$name';
  }

  @override
  String get xferRestoreCodeLabel => '迁移代码';

  @override
  String get xferRestoreStart => '将我的数据迁移到这部手机';

  @override
  String get xferRestoreWorking => '正在检查文件并迁移你的数据…';

  @override
  String get xferRestoreErrCodeFormat => '这看起来不是迁移代码。请检查后重试。';

  @override
  String get xferRestoreErrWrong => '代码错误或文件已损坏。这部手机上未做任何更改。请检查代码和文件。';

  @override
  String get xferRestoreErrNotPackage => '这不是 LifeOS 迁移文件。未做任何更改。';

  @override
  String get xferRestoreErrNewer =>
      '此文件由更新版本的 LifeOS 创建。请更新这部手机上的应用后重试。未做任何更改。';

  @override
  String get xferRestoreErrDamaged => '文件不完整或已损坏。请从旧手机重新复制。未做任何更改。';

  @override
  String get xferRestoreErrHasData =>
      '这部手机上已有 LifeOS 数据，因此未替换任何内容。迁移数据仅适用于没有数据的手机。';

  @override
  String get xferRestoreErrStorage => '目前无法读取手机的安全存储。未做任何更改。请稍后重试。';

  @override
  String get xferRestoreErrPlacement =>
      '数据迁移被中断。你的文件是安全的。请完全关闭 LifeOS 后重新打开，迁移将继续。';

  @override
  String get xferRestoreErrPending => '已有一项迁移正在进行。请完全关闭 LifeOS 后重新打开以继续。';

  @override
  String xferRestoreErrOther(String contact) {
    return '无法迁移你的数据。未删除任何内容。请重试；如果问题持续出现，请联系 $contact。';
  }

  @override
  String get xferRestoreDoneTitle => '你的数据已在这部手机上';

  @override
  String get xferRestoreDoneBody => '请完全关闭 LifeOS 后重新打开，以继续。';

  @override
  String get xferRestoreAsideNote => '这部手机上无法读取的文件已被单独存放，并未删除。';

  @override
  String get xferResumeFailedTitle => '迁移已中断';

  @override
  String get xferResumeFailedBody =>
      'LifeOS 未能完成数据迁移。未删除任何内容。你可以重试，也可以放弃本次迁移并正常打开应用。';

  @override
  String get xferResumeAbandon => '放弃本次迁移';

  @override
  String get xferLegacyTitle => '旧的未加密备份';

  @override
  String xferLegacyBody(int count) {
    return '早期版本留下的旧备份文件：$count 个。它们未经加密存放在这部手机上，并以纯文本形式包含记录。';
  }

  @override
  String get todayPriorityTitle => '需要优先处理';

  @override
  String get todayPriorityWhyNow => '为什么是现在';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$kind：已逾期 $_temp0';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind：今天';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind：明天';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$kind：$_temp0后';
  }

  @override
  String get todayPriorityWarrantyToday => '保修今天到期';

  @override
  String get todayPriorityWarrantyTomorrow => '保修明天到期';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '保修将在 $_temp0后到期';
  }

  @override
  String get todayPrioritySheetRaw => '你输入的内容';

  @override
  String get todayPrioritySheetType => '类型';

  @override
  String get todayPrioritySheetDate => '日期';

  @override
  String get todayPrioritySheetSource => '来源';

  @override
  String get todayPrioritySheetConfirmed => '确认时间';

  @override
  String get todayPrioritySourceUserManual => '手动输入';

  @override
  String get todayPrioritySourceImportCsv => 'CSV 导入';

  @override
  String get todayPrioritySourceHealthkit => '健康数据';

  @override
  String get todayPrioritySourceCalendar => '日历';

  @override
  String get todayPrioritySourcePhotoOcr => '照片扫描';

  @override
  String get todayPrioritySourceParsedAi => '从你的文字中识别';

  @override
  String xferLegacyHint(String feature) {
    return '想保留一份副本吗？请先用“$feature”创建一个加密文件。';
  }

  @override
  String get xferLegacyDelete => '删除';

  @override
  String get xferLegacyKeep => '暂时保留';

  @override
  String get xferLegacyConfirmTitle => '要删除旧的备份文件吗？';

  @override
  String get xferLegacyConfirmBody => '它们将从这部手机上删除，且无法恢复。';

  @override
  String get xferLegacyDeleted => '旧的备份文件已删除。';

  @override
  String get xferLegacyShared => '这些文件中也可能包含在这部手机上使用过本应用的其他人的记录。';

  @override
  String get xferLegacyOnlyCopy => '其中一个文件可能包含应用中没有的记录。如果删除该文件，这些记录将永久丢失。';

  @override
  String get xferLegacyReview => '查看';

  @override
  String get xferLegacyDeleteFailed => '无法删除旧的备份文件。请重试。';

  @override
  String get xferDeviceBackupNotice =>
      '手机自带的备份（iCloud 或 Google）不包含你的 LifeOS 数据。更换手机前，请在此创建迁移文件。感恩日记的内容目前还不在该文件中。';

  @override
  String xferBackupNotice(String feature) {
    return '不再创建新的纯文本备份。如需备份或迁移你的数据，请使用设置中的“$feature”。';
  }

  @override
  String get memoryAskEntry => '向我的记录提问';

  @override
  String get memoryAskHint => '例如：上个月哪些账单到期？';

  @override
  String get memoryAskSend => '提问';

  @override
  String get memoryNotUnderstood => '我没听懂。你可以这样问：';

  @override
  String get memoryExampleBill => '上个月哪些账单到期？';

  @override
  String get memoryExampleWarranty => '有快到期的保修吗？';

  @override
  String get memoryExampleAppointment => '这周有预约吗？';

  @override
  String get memoryUnreadable => '我现在无法读取你的记录，所以无法回答。请稍后再试。';

  @override
  String get memoryUnsupported => '我暂时还不能根据你的记录回答这个问题。支出、收入、合计和健康记录不包含在内。';

  @override
  String get memoryTopicBill => '账单';

  @override
  String get memoryTopicAppointment => '预约';

  @override
  String get memoryTopicWarranty => '保修';

  @override
  String get memoryPeriodAll => '所有日期';

  @override
  String get memoryPeriodToday => '今天';

  @override
  String get memoryPeriodTomorrow => '明天';

  @override
  String get memoryPeriodThisWeek => '本周';

  @override
  String get memoryPeriodLastWeek => '上周';

  @override
  String get memoryPeriodThisMonth => '本月';

  @override
  String get memoryPeriodLastMonth => '上个月';

  @override
  String get memoryPeriodUpcoming => '即将到来（今天起至 30 天后）';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '未来 $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '最近 $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return '时间范围：$period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条$topic记录',
      one: '1 条$topic记录',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => '有';

  @override
  String memoryNoneInRange(String topic) {
    return '这段时间内你没有已确认的$topic记录。';
  }

  @override
  String memoryNoRecords(String topic) {
    return '你还没有确认过任何$topic记录，所以我不知道。';
  }

  @override
  String get memoryLimitsTitle => '限制';

  @override
  String get memoryLimitOnlyConfirmed => '只统计你已确认的记录。';

  @override
  String get memoryLimitBillNoPayment => '账单不保存付款状态，所以我无法判断哪些已付款。';

  @override
  String get memoryLimitWarrantyEnd => '保修中保存的日期按到期日处理。';

  @override
  String get memorySourcesTitle => '来源记录';

  @override
  String get memoryItemAmount => '金额';

  @override
  String get settingsStreakShowTitle => '显示连续记录';

  @override
  String get settingsStreakShowSub => '默认关闭。漏掉一天不会中断连续记录。';

  @override
  String get settingsStreakPauseTitle => '暂停连续记录';

  @override
  String get settingsStreakPauseSub => '暂停的日子既不会中断也不计入连续记录。关闭即可恢复。';

  @override
  String get todayFocusTitle => '今日关注领域';

  @override
  String get todayFocusSub => '选择今日优先显示的内容';

  @override
  String get todayFocusIntro => '选择希望今日优先显示的内容。留空则使用常规排序。';

  @override
  String get todayFocusAreaBills => '账单';

  @override
  String get todayFocusAreaAppointments => '预约';

  @override
  String get todayFocusAreaWarranties => '保修';

  @override
  String get todayFocusGeneralHint => '未选择：今日使用常规排序。';

  @override
  String get todayFocusSave => '保存';

  @override
  String get todayFocusSaved => '已保存关注领域';

  @override
  String get todayFocusOnbTitle => '今日应优先显示什么？（可选）';

  @override
  String get nehirSensitiveShow => '显示敏感记录';

  @override
  String get nehirSensitiveShowSub => '在当天动态中显示健康、金钱和个人记录。开启前保持关闭。';

  @override
  String get nehirSensitiveJournalHidden => '敏感记录关闭时，以往的日记保持隐藏。';

  @override
  String get nehirAxisPast => '过去';

  @override
  String get nehirAxisNow => '现在';

  @override
  String get nehirAxisFuture => '即将到来';

  @override
  String get nehirAxisDayEnd => '日终';

  @override
  String get nehirAxisTimed => '定时';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '明天 · $_temp0 项';
  }

  @override
  String get nehirTomorrowNone => '明天 · 暂无安排';

  @override
  String get nehirEmptyPlan => '今天暂无安排。';

  @override
  String get nehirSaySomething => '你可以说：';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => '有没有保修即将到期的设备？';

  @override
  String get nehirMood => '心情';

  @override
  String get nehirJournalHint => '日记…你在想什么？';

  @override
  String get nehirJournalSave => '保存';

  @override
  String get nehirJournalSaved => '日记已保存';

  @override
  String get nehirJournalReadOnly => '日记只能在当天书写；这一天仅可查看。';

  @override
  String get nehirJournalNone => '这一天没有日记。';

  @override
  String get nehirMore => '更多';

  @override
  String get nehirArchive => '归档 — 过去的日子';

  @override
  String get nehirPrograms => '计划';

  @override
  String get nehirAiJournal => 'AI 日记';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => '快速记录';

  @override
  String get nehirQuickTitle => '快速记录';

  @override
  String get nehirQuickNote => '手动输入。主要方式：讲述或提问。';

  @override
  String get nehirSummaryTitle => '当日摘要';

  @override
  String get nehirSummaryNone => '这一天没有任何记录。';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return '例行事项：已完成 $done / $total';
  }

  @override
  String nehirSummaryRecords(int n) {
    return '已确认记录：$n';
  }

  @override
  String nehirSummaryWater(int ml) {
    return '饮水：$ml 毫升';
  }

  @override
  String get nehirWaterTitle => '饮水';

  @override
  String get nehirWaterAdd250 => '+250 毫升';

  @override
  String get nehirWaterAdd500 => '+500 毫升';

  @override
  String get nehirWaterTodayOnly => '只能为今天添加饮水。';

  @override
  String get nehirJumpTomorrow => '明天';

  @override
  String get nehirJumpNextWeek => '下周';

  @override
  String get nehirJumpNextMonth => '下个月';

  @override
  String get nehirJumpClose => '关闭';

  @override
  String get nehirPrevMonth => '上个月';

  @override
  String get nehirNextMonth => '下个月';

  @override
  String get nehirPrevWeek => '上一周';

  @override
  String get nehirNextWeek => '下一周';

  @override
  String get nehirWeeklySummary => '每周摘要';

  @override
  String get nehirMonthlyDigest => '每月摘要';

  @override
  String get nehirCellToday => '今天';

  @override
  String get nehirAmendKeepsOld => '旧值会保留在修改历史中。';

  @override
  String get nehirAmendSaved => '更正已保存；旧值在历史记录中。';

  @override
  String get nehirAmendFailed => '无法保存更正；记录未更改。';

  @override
  String get nehirAmendNotForKind => '测量和财务记录也会写入其他页面，因此无法在此更正；请到对应页面编辑。';

  @override
  String get nehirAmendFuture => '已完成的记录（收据）不能移到未来的日期。';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天 $count 笔交易',
      one: '今天 1 笔交易',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天 $count 条健康记录',
      one: '今天 1 条健康记录',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个进行中的例行事项',
      one: '1 个进行中的例行事项',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote => '打开现有的领域页面；你的记录仍保留在原处。';

  @override
  String get importPdfFormatNote => '包含可选中文本的 PDF 对账单也会在你的设备上读取；不支持扫描版 PDF。';

  @override
  String get importPdfNoText => '此 PDF 中未找到文本。它可能是扫描件，而 LifeOS 不进行 OCR。';

  @override
  String get importPdfNoRows => '此 PDF 中未找到包含日期和金额的行。';

  @override
  String get importPdfEncrypted => '此 PDF 受密码保护或已加密；请移除保护后重试。';

  @override
  String get importPdfUnreadable => '无法读取此 PDF；文件可能已损坏。';

  @override
  String importPdfTooManyPages(int max) {
    return '此 PDF 超过 $max 页；请拆分后重试。';
  }

  @override
  String get nehirChangesTitle => '变化';

  @override
  String get nehirChangesPeriodLabel => '时间范围';

  @override
  String get nehirChangesPeriodWeek => '上周';

  @override
  String get nehirChangesPeriodMonth => '本月';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此范围内有 $count 天有记录',
      one: '此范围内有 1 天有记录',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => '来源：测量记录';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '来源：$count 个共同日',
      one: '来源：1 个共同日',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => '可信度：根据记录统计';

  @override
  String get nehirChangesConfStrong => '可信度：高';

  @override
  String get nehirChangesConfCandidate => '可信度：候选';

  @override
  String get nehirChangesRelationLabel => '可能的关联（非因果）';

  @override
  String get nehirChangesNoDiff => '尚无与上一范围的对比；这里仅显示可从记录中统计的内容。';

  @override
  String get nehirChangesEmpty => '此范围内没有可显示的记录。添加记录后会显示在这里。';

  @override
  String get nehirChangesMismatchLabel => '不一致';

  @override
  String get lifeStringsChatAdd => '在聊天中添加';

  @override
  String get lifeStringsChatReply => '在聊天中回复';

  @override
  String get lifeStringsChatFix => '在聊天中修正';

  @override
  String get lifeStringsChatAsk => '在聊天中提问';

  @override
  String get lifeStringsNotMedical => '这不是医疗建议。';

  @override
  String get lifeStringsNotInvestment => '这不是投资建议。';

  @override
  String get lifeStringsCorrelationNote => '规律只是相关性，不是因果关系。这不是诊断或建议，只是值得留意的信号。';

  @override
  String get lifeStringsToday => '今天';

  @override
  String get lifeStringsGoalsLabel => '今日目标';

  @override
  String get lifeStringsSearch => '搜索';

  @override
  String lifeStringsTasksProgress(int pct) {
    return '任务完成 $pct%';
  }

  @override
  String get lifeStringsTasksName => '每日任务';

  @override
  String get lifeStringsWaterName => '饮水';

  @override
  String get lifeStringsCaloriesIn => '摄入热量';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 项任务';
  }

  @override
  String get lifeStringsRoutines => '例行事项';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '已完成 $done / $total';
  }

  @override
  String get lifeStringsRoutinesEmpty => '暂无例行事项。';

  @override
  String get lifeStringsTasksTitle => '今日任务';

  @override
  String get lifeStringsDiscover => '发现';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 个领域';
  }

  @override
  String get lifeStringsInsights => '洞察';

  @override
  String get lifeStringsPatternsTag => '规律';

  @override
  String get lifeStringsInsightTag => '洞察';

  @override
  String get lifeStringsSuggestionTag => '建议';

  @override
  String get yasamStringsSections => '板块';

  @override
  String get yasamStringsAlignmentBarLabel => '今日目标一致度';

  @override
  String get yasamStringsGoalIntroTitle => '设定目标已不在此页面进行';

  @override
  String get yasamStringsGoalIntroBody => '通过聊天设定目标的功能即将推出。目前此页面显示你已保存的目标。';

  @override
  String get yasamStringsGoalSafetyNote =>
      '设定目标不是医学或心理评估。如果你正在考虑伤害自己，聊天会为你指引求助热线；紧急情况下，请拨打当地紧急电话。';

  @override
  String get yasamStringsGoalsSaved => '已保存的目标';

  @override
  String get yasamStringsGoalsNoneSaved => '还没有已保存的目标。';

  @override
  String get yasamStringsHabitsTitle => '你的习惯';

  @override
  String get yasamStringsHabitsEmpty => '还没有习惯。';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n天';
  }

  @override
  String get yasamStringsHabitDoneToday => '今天已完成';

  @override
  String get yasamStringsHabitNotYet => '今天还没做';

  @override
  String yasamStringsWeekOf(int w) {
    return '第 $w 周 / 12';
  }

  @override
  String get yasamStringsQpGoals => '目标';

  @override
  String get yasamStringsQpEmptyBody => '本季度没有计划。';

  @override
  String get yasamStringsQpTimeline => '里程碑';

  @override
  String get yasamStringsQpNoMilestones => '还没有里程碑。';

  @override
  String get benStringsSettingsTitle => '我';

  @override
  String get benStringsForget => '忘记';

  @override
  String get benStringsAddFact => '添加';

  @override
  String get benStringsSelected => '已选择';

  @override
  String get benStringsProfileSummaryLabel => '资料摘要';

  @override
  String get benStringsSaving => '保存中';

  @override
  String get benStringsPlanSelected => '已选择';

  @override
  String get benStringsPlanNotSelected => '未选择';

  @override
  String get benStringsLastBackup => '上次备份';

  @override
  String get benStringsNoBackupYet => '还没有备份';

  @override
  String get benStringsOnThisDevice => '在此设备上';

  @override
  String get benStringsDays7 => '7 天';

  @override
  String get benStringsDays30 => '30 天';

  @override
  String get benStringsArchivedSection => '已归档';

  @override
  String get benStringsSupportSection => '支持';

  @override
  String get benStringsExportSection => '导出';

  @override
  String get benStringsLogsLevelSection => '级别';

  @override
  String get benStringsLogsActionsSection => '操作';

  @override
  String get benStringsLogsEntriesSection => '条目';

  @override
  String get yasamStringsGratitudeScreenTitle => '感恩日记';

  @override
  String get yasamStringsGratitudeWeekLabel => '近 7 天';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 条笔记';
  }

  @override
  String get yasamStringsGratitudeYesterday => '昨天';

  @override
  String get yasamStringsGratitudeEmpty => '还没有感恩笔记。';

  @override
  String get yasamStringsMeditationScreenTitle => '冥想';

  @override
  String get yasamStringsBreathingScreenTitle => '呼吸';

  @override
  String get yasamStringsLifestyleActivitiesTitle => '生活方式活动';

  @override
  String get yasamStringsStatusTodo => '待办';

  @override
  String get yasamStringsStatusInProgress => '进行中';

  @override
  String get yasamStringsStatusCompleted => '已完成';

  @override
  String get yasamStringsStatusDropped => '已放弃';

  @override
  String get yasamStringsJournalNoEntry => '今天没有记录。';

  @override
  String get yasamStringsJournalRecent => '最近记录';

  @override
  String get yasamStringsJournalCaffeine => '咖啡因（杯）';

  @override
  String get yasamStringsJournalAlcohol => '酒精（单位）';

  @override
  String get yasamStringsJournalScreen => '屏幕时间';

  @override
  String get yasamStringsJournalOutdoor => '户外时间';

  @override
  String get yasamStringsJournalSocial => '社交接触';

  @override
  String get yasamStringsJournalStress => '压力水平';

  @override
  String get yasamStringsJournalNotes => '备注';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m分钟';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h小时$r分钟';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h小时';
  }

  @override
  String get yasamStringsCharacterScreenTitle => '性格';

  @override
  String get yasamStringsVisionScreenTitle => '愿景';

  @override
  String get yasamStringsVisionEmpty => '还没有写下愿景。';

  @override
  String get yasamStringsAreaHealth => '健康';

  @override
  String get yasamStringsAreaWealth => '财富';

  @override
  String get yasamStringsAreaRelationships => '人际关系';

  @override
  String get yasamStringsAreaGrowth => '成长';

  @override
  String get yasamStringsAreaContribution => '贡献';

  @override
  String get yasamStringsAreaLifestyle => '生活方式';

  @override
  String get yasamStringsProjectScreenTitle => '项目';

  @override
  String get yasamStringsProjectNoSteps => '还没有步骤。';

  @override
  String get yasamStringsProjectSteps => '步骤';

  @override
  String get yasamStringsFreedomScreenTitle => '自由计算器';

  @override
  String get yasamStringsTemplatesChatHint => '通过聊天应用模板的功能即将推出。';

  @override
  String get financeForecastTitle => '未来 30/90 天';

  @override
  String get financeForecastRowSub => '根据你的记录估算';

  @override
  String get financeForecastRange30 => '30 天';

  @override
  String get financeForecastRange90 => '90 天';

  @override
  String get financeForecastLoad => '订阅和账单';

  @override
  String get financeForecastIncome => '预期收入';

  @override
  String get financeForecastVar => '预估日常支出';

  @override
  String get financeForecastNet => '净额';

  @override
  String financeForecastSkipped(int count) {
    return '未计入估算的记录：$count 条（没有可用的日期或周期）';
  }

  @override
  String get financeForecastEmptyTitle => '暂时没有可估算的内容';

  @override
  String get financeForecastEmptyBody => '添加带有到期日的订阅或收入，再加上几天的支出，这里就会出现估算。';

  @override
  String get financeForecastDisclaimer => '这只是估算，并非确定。依据是你保存的记录和过去的支出。';

  @override
  String get financeForecastError => '无法加载估算。';

  @override
  String financeForecastRangeLine(String low, String high) {
    return '可能的范围：$low 至 $high';
  }

  @override
  String get financeForecastRangeNote => '根据你过去 90 天的日常支出得出的范围。这只是估算，实际情况可能不同。';

  @override
  String get chatClose => '关闭聊天';

  @override
  String get chatGuide => '写下、说出或拍下你今天做的事，LifeOS 会为你记录。你也可以在这里询问自己的记录。';

  @override
  String get chatHint => '消息';

  @override
  String get chatHintAiOff => '先写下，稍后处理';

  @override
  String get chatAiOffTitle => 'AI 目前已关闭';

  @override
  String get chatAiOffBody => '我已把你写的内容保存为笔记。AI 开启后，我会把它转成记录并请你确认。';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '待处理笔记 $_temp0 条';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'AI 已开启。要把你的 $_temp0 条待处理笔记转成记录吗？';
  }

  @override
  String get chatProcessNow => '立即处理';

  @override
  String get chatAdd => '添加';

  @override
  String get chatPhoto => '照片';

  @override
  String get chatReceipt => '小票';

  @override
  String get chatGallery => '相册';

  @override
  String get chatPhotoReceived => '已收到你的照片。目前还不能从图片中读取记录；告诉我图片内容，我来记录。';

  @override
  String get chatPhotoLost => '应用关闭前你选择的一张照片未能保留。如仍需要，请重新选择。';

  @override
  String get chatTemporaryStart => '开始临时聊天';

  @override
  String get chatTemporaryEnd => '结束临时聊天';

  @override
  String get chatTemporaryBanner =>
      '临时聊天：离开后，这部手机上不会留下任何内容。你自己保存的内容会保留，但不含这些话。';

  @override
  String get chatTemporaryToPhone => '你的话不会发给任何人：只在这部手机上读取。';

  @override
  String get chatTemporaryToAi => '……LifeOS 服务器既不保存文字，也不保存用于识别它的校验值……（其余不变）';

  @override
  String get chatTemporaryNotKept => '未保存：临时聊天不会为以后保留任何内容。如需保存，请在普通聊天中再说一遍。';

  @override
  String get chatVoiceStart => '语音输入';

  @override
  String get chatVoiceStop => '停止聆听';

  @override
  String get chatSend => '发送';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '我找到了 $_temp0 条记录。你确认后我就保存：';
  }

  @override
  String get chatApprove => '确认';

  @override
  String get chatFix => '修改';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '已保存 $_temp0 条记录。';
  }

  @override
  String get chatNothingApplied => '没有保存成功。你的文字仍保留，可以再试一次。';

  @override
  String get chatFixHint => '修改消息后再发送一次。';

  @override
  String get chatFixKeptPending => '输入框里已有文字；你的待处理笔记已保留。';

  @override
  String get chatDeleteNote => '删除笔记';

  @override
  String get chatNoRecords => '我没能把它转成记录。可以再补充一点细节吗？';

  @override
  String get chatThinking => '思考中…';

  @override
  String get chatUnknownRow => '未能理解';

  @override
  String get chatSaveFailed => '没能保存笔记。你的文字仍保留，请再试一次。';

  @override
  String get chatTwinSkipped => '已有类似记录，未重复添加。';

  @override
  String get chatFailedBeforeWrite => '无法处理。没有保存任何内容。';

  @override
  String get chatKindWater => '饮水';

  @override
  String get chatKindSleep => '睡眠';

  @override
  String get chatKindExpense => '支出';

  @override
  String get chatKindIncome => '收入';

  @override
  String get chatKindMood => '心情';

  @override
  String get chatKindRecord => '记录';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '买菜 120 元';

  @override
  String get chatExampleIncome => '3000 元 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return '记录这个需要确切的数量（$names）。我没有保存任何记录；请带上数量重新写一次。例如：$example';
  }

  @override
  String chatRawLine(String raw) {
    return '你写的是：“$raw”';
  }

  @override
  String get chatHedgeNote => '这句话的表述不太确定（可能是否定、过去或将来）。请核对原文，无误后再确认。';

  @override
  String chatLabUnitNote(String unit) {
    return '（未写单位，将按 $unit 保存）';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return '化验值：$marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker：未写数值';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker：数字不清楚（小数点分隔符？）';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker：单位不是 $unit；我不做单位换算';
  }

  @override
  String chatAskLab(String parts) {
    return '化验记录需要明确的数值和单位。没有保存任何内容。$parts。例如：hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => '早上';

  @override
  String get chatTimingNoon => '中午';

  @override
  String get chatTimingEvening => '晚上';

  @override
  String get chatMedKindSupplement => '补充剂';

  @override
  String get chatMedKindMedication => '药物';

  @override
  String get chatFreqWeekly => '每周';

  @override
  String get chatFreqDaily => '每天';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind计划：$name · $dose · $freq$timing · 开始：今天';
  }

  @override
  String chatMedExists(String name) {
    return '$name 已在你的计划中，未重复添加。';
  }

  @override
  String get chatHabitFreqDaily => '每天';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '每周 $_temp0 天';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return '新习惯：$name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return '习惯“$name”已存在，未重复添加。';
  }

  @override
  String chatHabitDoneRow(String name) {
    return '习惯已完成：$name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name 今天已打卡；我没有写入任何内容。';
  }

  @override
  String chatGoalRow(String title, String target) {
    return '新目标：$title · 目标值：$target · 领域：生活';
  }

  @override
  String chatGoalExists(String title) {
    return '目标“$title”已在计划中，未重复添加。';
  }

  @override
  String get chatGoalNoPlan =>
      '没有有效的季度计划；请先创建一个（例如：create 2026 Q4 plan）。我没有写入任何内容。';

  @override
  String get chatGoalPlanFull => '当前计划已有 4 个目标；我没有再添加。';

  @override
  String chatPlanRow(String title, String range) {
    return '季度计划：$title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return '$year年1–3月';
  }

  @override
  String chatQuarterRange2(int year) {
    return '$year年4–6月';
  }

  @override
  String chatQuarterRange3(int year) {
    return '$year年7–9月';
  }

  @override
  String chatQuarterRange4(int year) {
    return '$year年10–12月';
  }

  @override
  String chatPlanExists(String title) {
    return '已存在 $title 的计划（或时间重叠的计划），未重复添加。';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return '感恩日记（今天，第 $line 行）：$text';
  }

  @override
  String get chatGratitudeFull => '今天的感恩日记已有 3 行；我没有覆盖。';

  @override
  String get chatGratitudeExists => '这一行已在今天的感恩日记中，未重复添加。';

  @override
  String chatMixedLife(String parts) {
    return '一条消息里有多个条目；我一个都没有写入。请分开发送：$parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name：未写剂量';
  }

  @override
  String get chatAskMedNoName => '未写名称';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name：未写频率（每天／每周）';
  }

  @override
  String get chatAskHabitNoName => '未写习惯名称';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name：每周几天（1-7）？';
  }

  @override
  String get chatAskHabitNotFound => '没有找到这个名称的习惯';

  @override
  String get chatAskGoalNoName => '未写目标名称';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name：目标值不是单个数字（例如 12 本书）';
  }

  @override
  String get chatAskPlanNoQuarter => '哪个季度？（例如：create 2026 Q4 plan）';

  @override
  String get chatAskGratitudeNoText =>
      '未写感恩内容（例如：gratitude: my family is well）';

  @override
  String chatAskLife(String parts) {
    return '缺少一些信息。没有保存任何内容。$parts。例如：add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10：回想过去一个月。我会问 10 个问题；请用 0–4 的数字或文字回答（$scale）。输入 \"cancel\" 可停止。这不是诊断，也不是医学解读。';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return '问题 $n/10：$text';
  }

  @override
  String get chatPssInvalid =>
      '我无法把这当作回答；没有保存任何内容。请输入 0–4 的数字或其中一个选项。我再问一次同一个问题。';

  @override
  String get chatPssCancelled => '已取消 PSS-10。没有保存任何内容。';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 已完成。总分：$total/40。你确认后我就保存：';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return '第 $n 项：$answer（$label）';
  }

  @override
  String chatPssTotalRow(int total) {
    return '总分：$total/40（第 4、5、7、8 项反向计分）';
  }

  @override
  String get chatEditKindMed => '药物/补充剂计划';

  @override
  String get chatEditKindHabit => '习惯';

  @override
  String get chatEditKindGoal => '目标';

  @override
  String get chatEditKindGratitude => '感恩行';

  @override
  String get chatEditKindWater => '饮水记录';

  @override
  String get chatEditKindSleep => '睡眠记录';

  @override
  String get chatEditKindExpense => '支出记录';

  @override
  String get chatEditKindIncome => '收入记录';

  @override
  String get chatEditKindMood => '心情记录';

  @override
  String get chatEditKindLab => '化验记录';

  @override
  String get chatEditKindPlan => '季度计划';

  @override
  String get chatEditAnyKind => '可修改的记录';

  @override
  String get chatEditBulk =>
      '我不会批量删除。请指定单条记录（例如 “delete the last medication”），或在设置中清除全部数据。我没有删除任何内容。';

  @override
  String get chatEditLastUntracked =>
      '我写入的最近一条记录属于无法在聊天中删除的类型（饮水、睡眠、支出、心情、化验等）；我没有删除其他记录。请在对应页面中删除。我没有改动任何内容。';

  @override
  String get chatEditMulti => '你提到了不止一种类型；是哪一种？请只说一种。我没有改动任何内容。';

  @override
  String get chatEditNeedKind =>
      '要修改什么？请写明类型（例如 “make the goal 12”、“make the dose 10 mg”）。我没有改动任何内容。';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return '我无法在聊天中删除$kind：它会写入多个位置，无法安全撤销。请在对应页面中删除。我没有改动任何内容。';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return '我无法在聊天中修改$kind：它会写入多个位置，无法安全撤销。请在对应页面中修改。我没有改动任何内容。';
  }

  @override
  String chatEditNone(String kind) {
    return '在本次会话中，我没有找到通过聊天写入的$kind。我没有改动任何内容。';
  }

  @override
  String chatEditChooseDelete(String list) {
    return '有多条记录；要删除哪一条？请回复编号或名称（或 “cancel”）：\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return '有多条记录；要修改哪一条？请回复编号或名称（或 “cancel”）：\n$list';
  }

  @override
  String get chatEditChoiceDropped => '我没听懂你的选择；没有改动任何内容。需要的话请再说一次。';

  @override
  String get chatEditCancelled => '好的，已取消；我没有改动任何内容。';

  @override
  String get chatEditChanged => '该记录已不存在或之后有变动；我没有动它。';

  @override
  String get chatEditHabitHasLogs => '这个习惯有已打卡的日期；删除会永久清除它们。请在“习惯”页面中删除。我没有动它。';

  @override
  String get chatEditGoalProgress => '这个目标有进度；删除会一并清除。请在“目标”页面中删除。我没有动它。';

  @override
  String get chatEditNeedDose =>
      '请写出带单位的新剂量（例如 “make the dose 10 mg”）。我没有改动任何内容。';

  @override
  String get chatEditNeedNumber =>
      '请把新数值写成单个数字（例如 “make the goal 12”）。我没有改动任何内容。';

  @override
  String get chatEditDeleteTitle => '确认删除这条记录吗？此操作无法撤销：';

  @override
  String get chatEditFixTitle => '确认这项修改吗？';

  @override
  String get chatConfirmDelete => '删除';

  @override
  String get chatConfirmFix => '更改';

  @override
  String get chatCancelEdit => '取消';

  @override
  String get chatDeletedOk => '已删除。';

  @override
  String get chatFixedOk => '已更改。';

  @override
  String get chatEditNotDone => '没有任何更改：该记录已不存在或之后有变动。';

  @override
  String chatDelRow(String item) {
    return '将删除：$item';
  }

  @override
  String get chatHealthDeleteNote => '健康数据：将从你的用药计划中永久删除。这不是医疗建议；停药前请咨询医生。';

  @override
  String get chatDelTracesRow => '由它衍生的一切（当日合计、关联记录）会一并删除，无法撤销。';

  @override
  String get chatEditBlocked => '我没有删除任何内容：同一条记录上有你自己的备注或因素。请在对应页面删除。';

  @override
  String get chatEraseUnfinished => '删除已开始，但尚未完成。其余部分会在下次打开应用时继续。';

  @override
  String get chatEraseNotStarted => '无法开始删除，未删除任何内容。你可以重试。';

  @override
  String get chatEraseGone => '这条记录已不存在，或之后已被更改。';

  @override
  String chatFixRow(String item, String to) {
    return '将更改：$item → $to';
  }

  @override
  String get chatLifestyleCatWatch => '电影 / 剧集';

  @override
  String get chatLifestyleCatRead => '书籍';

  @override
  String get chatLifestyleCatPlay => '游戏';

  @override
  String get chatLifestyleCatHobby => '爱好';

  @override
  String get chatLifestyleStatusDone => '已完成';

  @override
  String get chatLifestyleStatusProgress => '进行中';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return '生活方式列表：$category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title”已在你的生活方式列表中，没有重复添加。';
  }

  @override
  String get chatAskLifestyleTitle =>
      '我没听清名称，所以什么都没保存。例如：我看了 Severance · 我开始读 Dune · 爱好：国际象棋';

  @override
  String get chatEditKindLifestyle => '生活方式记录';

  @override
  String get chatEditFixLifestyleUnsupported =>
      '我无法在聊天中修改生活方式记录。请删除后用正确的信息重新添加。我没有改动任何内容。';

  @override
  String get backupFileUnusable => '无法使用此备份文件。请检查文件后重试。';

  @override
  String get fullExportRowTitle => '下载我的全部数据（可读）';

  @override
  String get fullExportIntro =>
      '获取一个 ZIP 文件，其中以简单、可读的文件保存你的全部数据。它用于阅读你的数据并带到其他地方；无法恢复到应用中。';

  @override
  String get fullExportWarning => '此文件未加密，其中包含你的健康和财务数据。请注意保存位置以及发送给谁。';

  @override
  String get fullExportButton => '创建并分享文件';

  @override
  String get fullExportWorking => '正在准备你的文件…';

  @override
  String get fullExportError => '无法创建文件。未做任何更改。请重试。';

  @override
  String get fullExportReadme =>
      'LifeOS - 你全部数据的可读导出\n=============================\n此 ZIP 是你数据的普通、未加密副本，方便你阅读并带到其他地方。其中包含健康和财务信息，请妥善保管。\n- manifest.json 列出每个文件、其行数，以及哪些内容被排除及原因。\n- db/<表>.json：每个数据库表对应一个 JSON 数组。\n- boxes/<盒>.json：每个应用存储盒对应一个由键和值组成的 JSON 数组。\n- 机密、密钥、缓存和系统记录不包含在内（见 manifest）。\n- 此文件无法恢复到应用中。如需恢复，请使用加密的迁移文件。\n';

  @override
  String get consentTitle => '权限';

  @override
  String get consentRequiredBadge => '此请求需要';

  @override
  String get consentAiTitle => '发送给 AI';

  @override
  String get consentAiBody =>
      '你写下的文字会通过 LifeOS 服务器发送给 AI 服务商，用来回答你或转成记录。其中可能包含你写下的健康信息或其他敏感信息，并会在美国处理。发送后无法撤回。';

  @override
  String get consentAiGrant => '允许发送给 AI';

  @override
  String get consentAiWithdraw => '撤回 AI 权限';

  @override
  String get consentAiReconsent => '重新确认 AI 权限';

  @override
  String get consentHealthTitle => '健康数据';

  @override
  String get consentHealthBody => '你允许在应用中处理健康平台里的数据。';

  @override
  String get consentHealthGrant => '允许健康数据';

  @override
  String get consentHealthWithdraw => '撤回健康权限';

  @override
  String get consentHealthReconsent => '重新确认健康权限';

  @override
  String get consentCrashTitle => '崩溃报告';

  @override
  String get consentCrashBody => '应用崩溃时，会发送不含个人内容的技术报告。';

  @override
  String get consentCrashGrant => '允许崩溃报告';

  @override
  String get consentCrashWithdraw => '撤回崩溃报告权限';

  @override
  String get consentCrashReconsent => '重新确认崩溃报告权限';

  @override
  String get consentExternalTitle => '外部 AI 访问';

  @override
  String get consentExternalBody => '你允许外部 AI 工具访问你选定的摘要。';

  @override
  String get consentExternalGrant => '允许外部访问';

  @override
  String get consentExternalWithdraw => '撤回外部访问权限';

  @override
  String get consentExternalReconsent => '重新确认外部访问权限';

  @override
  String get consentUsageTitle => '首月统计';

  @override
  String get consentUsageBody =>
      '帮助我们了解 LifeOS 在第一个月是否有用。只有四个标记会发送到我们的服务器：你第一次保存的记录，以及你是否在次日、第 7 至 13 天和第 30 至 36 天再次打开应用，每个都带有你开始的那一周和到达我们服务器的日期。标记与你的账户关联，最多保留 90 天。只有在第一次记录当天或之前允许，才会计入。不含内容、金额或健康数据。关闭后，应用下次在你登录状态下连接到我们的服务器时会删除已发送的内容，此账户也不会再计入。无论开关，应用都照常工作。';

  @override
  String get consentUsageGrant => '允许统计';

  @override
  String get consentUsageWithdraw => '停止统计';

  @override
  String get consentUsageReconsent => '再次确认统计';

  @override
  String get consentNotNow => '暂不';

  @override
  String get consentStatusNotAsked => '已关闭';

  @override
  String get consentStatusGranted => '已开启';

  @override
  String get consentStatusWithdrawn => '已撤回';

  @override
  String get consentStatusNeedsReconsent => '文字已更改，请重新确认';

  @override
  String get consentStatusOtherAccount => '此账户已关闭';

  @override
  String get consentScopeFinance => '财务文字';

  @override
  String get consentScopeRelationships => '关系笔记';

  @override
  String get consentAiTasksTitle => 'AI 功能';

  @override
  String get consentTaskAsk => '聊天';

  @override
  String get consentTaskJournalExtract => '从日记生成记录';

  @override
  String get consentTaskMetricsExtract => '从测量值生成记录';

  @override
  String get consentTaskOpen => '已开启';

  @override
  String get consentTaskClosed => '已关闭';

  @override
  String get consentExtractionNeedsBoth => '此功能需要同时拥有健康和财务权限；缺少任何一项都会保持关闭。';

  @override
  String get consentGrantFinance => '允许财务文字';

  @override
  String get consentGrantRelationships => '允许关系笔记';

  @override
  String get consentOutcomeSignedOut => '请先登录再使用此权限。';

  @override
  String get consentOutcomeStorageFailed => '无法保存你的选择；权限未开启。';

  @override
  String get consentOutcomeServerPending =>
      '已保存，但未能送达服务器；会在重新打开应用、重新登录或打开此页面时再试。';

  @override
  String get consentOutcomeWithdrawnUnsaved => '权限已关闭，但记录未能保存；重新打开应用时请再检查一次。';

  @override
  String get privacyConsentCardTitle => '权限';

  @override
  String get privacyConsentCardBody =>
      '查看并更改 LifeOS 可以如何使用 AI、健康数据、崩溃报告和外部访问。每项权限相互独立，在你开启之前保持关闭。';

  @override
  String get privacyConsentCardButton => '管理权限';

  @override
  String get appFailureNetworkWhat => '你当前离线，无法连接互联网。';

  @override
  String get appFailureNetworkSafe => '你的数据在此设备上是安全的。';

  @override
  String get appFailureNetworkAction => '请检查网络连接后重试。';

  @override
  String get appFailureSessionWhat => '你的登录已过期。';

  @override
  String get appFailureSessionSafe => '你在这里保存的内容都没有丢失。';

  @override
  String get appFailureSessionAction => '请重新登录后继续。';

  @override
  String get appFailureRateLimitedWhat => '短时间内请求过多。';

  @override
  String get appFailureRateLimitedSafe => '你的数据在此设备上是安全的。';

  @override
  String get appFailureRateLimitedAction => '请稍等片刻再试。';

  @override
  String get appFailureConflictWhat => '这项内容同时在别处被修改了。';

  @override
  String get appFailureConflictSafe => '两个版本发生了冲突；此设备上的版本仍然保留。';

  @override
  String get appFailureConflictAction => '请刷新查看最新版本，如有需要再重新修改。';

  @override
  String get appFailureOutcomeUnknownWhat => '我们无法确认操作是否已完成。';

  @override
  String get appFailureOutcomeUnknownSafe => '你的记录仍保留在此设备上。';

  @override
  String get appFailureOutcomeUnknownAction => '重试前请先查看列表，它可能已经保存。';

  @override
  String get appFailureStorageWhat => '此设备无法读取或写入受保护的存储。';

  @override
  String get appFailureStorageSafe => '我们没有删除任何内容。';

  @override
  String get appFailureStorageAction => '请释放空间或重启应用后重试。';

  @override
  String get appFailureValidationWhat => '部分信息无效。';

  @override
  String get appFailureValidationSafe => '目前还没有保存任何内容，也没有丢失任何内容。';

  @override
  String get appFailureValidationAction => '请修正信息后重试。';

  @override
  String get appFailureUnknownWhat => '出现了意外问题。';

  @override
  String get appFailureUnknownSafe => '没有任何内容被删除；但你最近的修改可能没有保存。';

  @override
  String get appFailureUnknownAction => '请重启应用。如果问题持续，请联系支持。';

  @override
  String get consentCardTitle => '需要授权';

  @override
  String consentCardBody(String classes) {
    return '此请求包含以下类别的数据：$classes。发送前需要你先允许。';
  }

  @override
  String get consentCardOpen => '打开权限';

  @override
  String get consentCardClassNormal => '一般';

  @override
  String get consentCardClassHealth => '健康';

  @override
  String get consentCardClassFinance => '财务';

  @override
  String get consentCardClassRelationships => '人际关系';

  @override
  String get settingsGroupAccount => '账号';

  @override
  String get settingsGroupMyData => '我的数据';

  @override
  String get settingsGroupPrivacyConsent => '隐私与授权';

  @override
  String get settingsGroupAppearanceLanguage => '外观与语言';

  @override
  String get settingsGroupSubscription => '订阅';

  @override
  String get nehirTabToday => '今天';

  @override
  String get nehirTabDiscover => '发现';

  @override
  String get nehirTabInsights => '洞察';

  @override
  String get nehirTabMe => '我';

  @override
  String get nehirZoomLabel => '视图';

  @override
  String get nehirZoomDay => '日';

  @override
  String get nehirZoomWeek => '周';

  @override
  String get nehirZoomMonth => '月';

  @override
  String get nehirTodayButton => '今天';

  @override
  String get nehirGoToDate => '跳转到日期';

  @override
  String get nehirPastInfo => '过去的日期：仅可查看。“完成/跳过”只适用于今天。';

  @override
  String get nehirFutureInfo => '未来的日期：仅可查看。“完成/跳过”只适用于今天。';

  @override
  String get nehirStatusPlanned => '已计划';

  @override
  String get nehirStatusDetected => '已识别 · 待确认';

  @override
  String get nehirStatusConfirmed => '已确认';

  @override
  String get nehirStatusDone => '已完成';

  @override
  String get nehirStatusDevice => '来自设备';

  @override
  String get nehirStatusSkipped => '已跳过';

  @override
  String get nehirStatusPrefix => '状态';

  @override
  String get nehirComplete => '完成';

  @override
  String get nehirSkip => '跳过';

  @override
  String get nehirGroupUntimed => '任意时间';

  @override
  String get nehirEmptyDay => '这一天没有记录';

  @override
  String get nehirEmptyDayHint => '添加例行事项或确认一条记录后，会显示在这里。';

  @override
  String get nehirEmptyWeek => '本周没有记录';

  @override
  String get nehirLoadError => '无法读取记录';

  @override
  String get nehirSourceManual => '手动输入';

  @override
  String get nehirSourceImport => '已导入';

  @override
  String get nehirSourceHealth => '健康数据';

  @override
  String get nehirSourceCalendar => '日历';

  @override
  String get nehirSourcePhoto => '照片';

  @override
  String get nehirSourceAi => '从文字中解析';

  @override
  String get nehirSourcePrefix => '来源';

  @override
  String get nehirRoutineSource => '例行事项';

  @override
  String get nehirAreasTitle => '领域';

  @override
  String get nehirAreaFinance => '财务';

  @override
  String get nehirAreaHealth => '健康';

  @override
  String get nehirAreaEducation => '学习与工作';

  @override
  String get nehirAreaLife => '生活';

  @override
  String get nehirAreaAssets => '资产';

  @override
  String get nehirKindExpense => '支出';

  @override
  String get nehirKindIncome => '收入';

  @override
  String get nehirKindWater => '饮水';

  @override
  String get nehirKindSleep => '睡眠';

  @override
  String get nehirKindCaffeine => '咖啡因';

  @override
  String get nehirKindWorkout => '运动';

  @override
  String get nehirKindSteps => '步数';

  @override
  String get nehirKindMood => '心情';

  @override
  String get nehirKindBill => '账单';

  @override
  String get nehirKindAppointment => '预约';

  @override
  String get nehirKindWarranty => '保修';

  @override
  String get nehirKindReceipt => '收据';

  @override
  String get nehirKindUnknown => '无法识别';

  @override
  String get nehirInputHint => '说说看，或者提问…';

  @override
  String get nehirSend => '发送';

  @override
  String get nehirNotUnderstood =>
      '我没看懂。请输入一条记录（例如\"450 TL at the market today\"）或一个问题（例如\"my bills in the next 14 days?\"）。';

  @override
  String get nehirOutOfScope => '我无法根据你的本地记录回答这个问题。你只能询问已确认的账单、预约和保修记录。';

  @override
  String get nehirClose => '关闭';

  @override
  String get nehirAnswerSources => '来源记录';

  @override
  String get nehirAskedLabel => '你的问题';

  @override
  String get nehirNoWriteNote => '该问题没有被保存。';

  @override
  String nehirPendingTitle(int n) {
    return '$n 条待确认';
  }

  @override
  String get nehirPendingNote => '草稿不是记录：确认之前不会计入任何汇总。关闭应用后草稿仍会保留。';

  @override
  String get nehirUnderstood => '我的理解';

  @override
  String get nehirFieldKind => '类型';

  @override
  String get nehirFieldAmount => '金额';

  @override
  String get nehirFieldDate => '日期';

  @override
  String get nehirDateMissing => '日期？（未选择）';

  @override
  String get nehirDateAskHint => '此类型需要日期；请用“修改”来选择。';

  @override
  String get nehirDateIsSelectedDay => '所选日期';

  @override
  String get nehirTimeNote => '时间不单独保存，保留在原始文字中。';

  @override
  String get nehirConfirm => '确认';

  @override
  String get nehirFix => '修改';

  @override
  String get nehirDiscard => '放弃';

  @override
  String get nehirCheckedLabel => '我已检查，没有问题';

  @override
  String get nehirLowConfidence => '可信度较低：请检查金额和日期。';

  @override
  String get nehirDetectedNotDone => '仅为识别结果；确认之前不算记录。';

  @override
  String get nehirTwinTitle => '已存在相似的记录。';

  @override
  String get nehirTwinAdd => '仍然添加';

  @override
  String get nehirSavedDuplicate => '这条记录已存在，没有重复写入。';

  @override
  String get nehirRejectedWrite => '无法保存（数值无效）。没有保存任何内容。';

  @override
  String get nehirCurrencyMismatch => '货币与你的个人资料不一致，没有保存任何内容。';

  @override
  String nehirCurrencyUnclear(String button) {
    return '无法识别货币（支持：TRY、USD、EUR），不会保存。请用“$button”更改文字。';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return '文字中是 $textCode，你的资料是 $profileCode；不更改单位就不会保存。请用“$button”更改金额或文字。';
  }

  @override
  String get nehirWriteError => '发生错误，记录已撤销。';

  @override
  String get nehirSavedOk => '已保存。';

  @override
  String get nehirFutureMeasureNote =>
      '未来的日期不能记录，只能做计划：实际的支出或测量值不会保存到未来的日期。请选择今天或过去的日期。';

  @override
  String nehirWillBeSavedOn(String target) {
    return '将保存到 $target。';
  }

  @override
  String get nehirFixTitle => '修改记录';

  @override
  String get nehirAmountField => '金额 / 数值';

  @override
  String get nehirPickDate => '选择日期';

  @override
  String get nehirSave => '保存';

  @override
  String get nehirInvalidAmount => '请输入有效的数字。';

  @override
  String get nehirDetailTitle => '记录详情';

  @override
  String get nehirDetailRaw => '原始文字';

  @override
  String get nehirDetailConfirmedAt => '确认时间';

  @override
  String get nehirDetailConfidence => '可信度';

  @override
  String get nehirDetailEdits => '修改历史';

  @override
  String get nehirDetailNoEdits => '没有修改';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
      zero: '没有记录',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '请约 $seconds 秒后再试。',
      one: '请约 $seconds 秒后再试。',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '请约 $minutes 分钟后再试。',
      one: '请约 $minutes 分钟后再试。',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water，$amount 毫升';
  }

  @override
  String get smartQuestionTitle => '有个问题';

  @override
  String smartQuestionShift(String metric) {
    return '今天的“$metric”和平时不太一样。可以在聊天中补充一条备注。';
  }

  @override
  String smartQuestionGap(String metric) {
    return '你大多数天都会记录“$metric”，今天还没有。可以在聊天中补上。';
  }

  @override
  String get smartQuestionAnswer => '打开聊天';

  @override
  String get smartQuestionDismiss => '暂时不用';

  @override
  String smartQuestionDraft(String metric) {
    return '今天的$metric';
  }

  @override
  String get guestMemoryTitle => '要把访客区域的记忆移到你的账户吗？';

  @override
  String get guestMemoryWhat =>
      '在你未登录使用这部手机期间，LifeOS 在访客区域建立了记忆：来自你记录的笔记、它们之间的关联，以及关于你的信息和洞察。';

  @override
  String guestMemoryCount(int count) {
    return '可移动的条目：$count 条';
  }

  @override
  String guestMemoryStaying(int count) {
    return '因你的账户中已有同一事项的记录或账户记忆已满而留在访客区域的条目：$count 条。';
  }

  @override
  String get guestMemoryToThisAccount => '移到：此账户';

  @override
  String guestMemoryToAccount(String account) {
    return '移到：$account';
  }

  @override
  String get guestMemoryYesMeans => '移动后，它们只属于此账户，并从访客区域移除。此操作无法撤销。';

  @override
  String guestMemoryNoMeans(String screen) {
    return '如果保持分开，一切不变。你以后可以在设置的“$screen”中移动。';
  }

  @override
  String get guestMemoryMoneyStays => '无论如何选择，财务记录都会留在访客区域。记忆中关于钱的信息会随记忆一起移动。';

  @override
  String get guestMemoryRecordsHere => '如果访客区域曾有个人资料、日记或健康记录，它们已经属于此账户。';

  @override
  String get guestMemoryRecordsStay => '访客区域的个人资料、日记和健康记录会留在访客区域。';

  @override
  String get guestMemoryKeep => '保持分开';

  @override
  String get guestMemoryMove => '移到我的账户';

  @override
  String get guestMemoryMoved => '访客区域的记忆现在已在你的账户中。';

  @override
  String get guestMemoryUnfinished => '移动尚未完成。LifeOS 会自动完成。';

  @override
  String get guestMemoryNotMoved => '没有移动任何内容。你可以在设置中重试。';

  @override
  String get guestMemoryCardTitle => '访客区域的记忆';

  @override
  String pw2TermsPricePeriod(String price) {
    return '每月 $price';
  }

  @override
  String get pw2TermsRenewal => '在你取消之前，每月自动续订。';

  @override
  String get pw2TermsTrialEnd =>
      '如果商店向你提供免费试用，试用结束后将转为付费的按月订阅，除非你及时取消：App Store 须至少在结束前 24 小时取消，Google Play 须在结束前取消。';

  @override
  String get pw2TermsCancel =>
      '你可以随时在 App Store 或 Google Play 的“订阅”中取消。移除应用不会取消订阅。';

  @override
  String get pw2TermsImmediateStart =>
      '购买即表示你要求 Premium 立即开始。在法律规定的情形下，此后你可能无法再行使撤销权。你的强制性权利予以保留。';

  @override
  String aiDailyLimitNote(int count) {
    return '每天最多 $count 次 AI 请求。';
  }

  @override
  String get rk1Title => '你的恢复代码';

  @override
  String get rk1Why => '有了此代码，即使旧手机已不在手边，你也可以在新手机上打开已同步的数据。';

  @override
  String get rk1Keep => '请将代码写在纸上，并存放在手机以外的地方。也可以使用不依赖这部手机就能打开的密码管理器。';

  @override
  String get rk1Avoid =>
      '请不要截屏，不要将代码存放在这部手机的备忘录中，也不要发送给任何人。我们团队的任何人都绝不会向你索要此代码。';

  @override
  String get rk1Lost =>
      '如果代码丢失，但你的某部手机仍能打开数据，请在那部手机上创建新代码。如果连这样的手机也没有，任何人都无法打开你已同步的数据，我们也不能。';

  @override
  String get rk1Seen =>
      '可能有人看到了你的旧代码。新代码将取代它：从现在起你同步的内容，旧代码无法打开。至少一周内，旧代码加上你的账户登录仍能打开今天之前同步的内容，因此请保护好你的账户登录。你的其他手机会被退出登录，并停止同步，直到你再次批准它们。别人已经复制的数据无法收回。';

  @override
  String get rk1Confirm => '请再次输入代码，以便我们确认你记录无误。';

  @override
  String get rk1Invalid => '这看起来不像恢复代码。请检查后重试。';

  @override
  String get rk1Newer => '此代码由更新版本的 LifeOS 创建。请更新这部手机上的应用，然后重试。';

  @override
  String get syncNeedsPairing =>
      '你的账户中已有加密数据。要在这台手机上打开，请在一台已经同步的手机上批准这台手机，或输入你的恢复代码。没有任何内容被更改或发送。';

  @override
  String get syncRootConflict =>
      '这台手机上的密钥与你的账户不同。同步已停止，以免任何内容被覆盖。这台手机上的数据仍会保留。';

  @override
  String get pairingCompareTitle => '要添加新手机吗？';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '“$device”请求打开你的同步数据。只有当那台手机显示相同的代码时才同意：$code';
  }

  @override
  String get pairingRefusedUsed => '此请求已被使用。请在新手机上重新开始。';

  @override
  String get pairingRefusedExpired => '此请求已过期。请在新手机上重新开始。';

  @override
  String get pairingRefusedChanged => '此请求中有内容发生了变化，因此没有共享任何内容。请在新手机上重新开始。';

  @override
  String get pairingRefusedForeign => '此请求属于另一个账户。';

  @override
  String get pairingRefusedRepeated => '这台手机已经可以访问你的同步数据。';

  @override
  String get pairingRefusedNotConfirmed => '代码未经确认，因此没有共享任何内容。';

  @override
  String get aiSourceFieldAmount => '金额';

  @override
  String get aiSourceFieldCurrency => '货币';

  @override
  String get aiSourceFieldUnit => '单位';

  @override
  String get aiSourceFieldType => '类型';

  @override
  String get aiSourceFieldPerson => '人物';

  @override
  String get aiSourceFieldDay => '日期';

  @override
  String get aiSourceFieldTime => '时间';

  @override
  String aiSourceNotInText(String field) {
    return '$field：你的文字里没有';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '确认$field：$value';
  }

  @override
  String get aiSourceRefused => '不保存：这部分是在给助手下指令';

  @override
  String get routePlanNotSaved => '这看起来是一个计划，所以没有保存任何内容。等它发生后再写一次。';

  @override
  String get routeNegationNotSaved => '你说这件事没有发生，所以没有保存任何内容。';

  @override
  String get routeChangeAsk => '要更改之前的记录，请打开它并在那里修改或删除。没有保存任何新内容。';

  @override
  String get routeQuestionOffline => 'AI 关闭时我无法回答问题。问题中的内容没有被保存。';

  @override
  String get storyWorkoutCardio => '有氧运动';

  @override
  String get storyWorkoutStretch => '拉伸';

  @override
  String get storyWorkoutStrength => '力量训练';

  @override
  String get storyWorkoutOther => '其他锻炼';

  @override
  String get storyMealBreakfast => '早餐';

  @override
  String get storyMealLunch => '午餐';

  @override
  String get storyMealDinner => '晚餐';

  @override
  String get storyMealSnack => '零食';

  @override
  String get storyBodyWeight => '体重';

  @override
  String get storyBodyFat => '体脂率';

  @override
  String get storyBodyWaist => '腰围';

  @override
  String get storyBodyHips => '臀围';

  @override
  String get storyBodyChest => '胸围';

  @override
  String get storyBodyNeck => '颈围';

  @override
  String get storyVitalsPulse => '脉搏';

  @override
  String get storyVitalsRestingPulse => '静息脉搏';

  @override
  String get storyVitalsPressure => '血压';

  @override
  String get srcStateNotConnected => '未连接';

  @override
  String get srcStateReading => '正在读取…';

  @override
  String get srcStateOk => '已读取';

  @override
  String get srcStatePartial => '部分读取：有些类型未获允许';

  @override
  String get srcStateRefused => '访问被拒绝';

  @override
  String get srcStateRevoked => '访问已撤回';

  @override
  String get srcStateCancelled => '已取消';

  @override
  String get srcStateError => '无法读取';

  @override
  String get srcStatePaused => '已暂停';

  @override
  String get srcNeverRead => '尚未读取';

  @override
  String srcLastRead(String time) {
    return '上次读取：$time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return '新的 $newCount · 之前已保存 $known · 待核对 $conflicts · 未能读取 $rejects';
  }

  @override
  String srcUndone(int count) {
    return '你撤销的：$count';
  }

  @override
  String get srcReadNow => '立即读取';

  @override
  String get srcPause => '暂停';

  @override
  String get srcForget => '忘记';

  @override
  String get storyTrackerExists => '你已有一个同名的测量项。不会添加新内容。';

  @override
  String get storyTrackerUnitDiffers => '你这个名称的测量项使用的是另一个单位。请检查单位。';

  @override
  String get storyTrackerUnchecked => '暂时无法读取你的测量项，因此还不能添加这一项。';

  @override
  String get storyTrackerLimit => '你的有效测量项已达到上限。归档一个即可添加新的。';

  @override
  String storyBubbleExample(String text) {
    return '示例，不会保存任何内容：$text';
  }

  @override
  String get storyBubbleClose => '关闭建议';

  @override
  String get storyOriginTitle => '来自你的话';

  @override
  String get storyOriginSaid => '按你的原话';

  @override
  String get storyOriginFromSource => '来自已连接的来源';

  @override
  String get storyOriginInferred => '部分数值由应用补全';

  @override
  String get storyOriginComputed => '由应用根据其他记录生成';

  @override
  String get storyOriginUnconfirmed => '未经询问直接保存';

  @override
  String get storyRoutineStateDone => '已完成';

  @override
  String get storyRoutineStateSkipped => '已跳过';

  @override
  String get storyRoutineFreqDaily => '每天';

  @override
  String get storyRoutineFreqWeekdays => '工作日';

  @override
  String get storyRoutineFreqDays => '特定日期';

  @override
  String get storyRoutineMinutesRange => '分钟必须是 1 到 1440 之间的整数。';

  @override
  String get storyRoutineTimeNotATime => '这不是一个时间。';

  @override
  String get storyRoutineDaysAsked => '哪几天？';

  @override
  String get storyRoutineWhich => '哪个例行事项？你的例行事项里没有与这些词匹配的。';

  @override
  String get stripSave => '保存';

  @override
  String get stripDrop => '放弃';

  @override
  String get stripFix => '更正';

  @override
  String get stripUndo => '撤销';

  @override
  String get stripSaveAgain => '再次保存';

  @override
  String get stripSaved => '已保存';

  @override
  String get stripSavedWithoutAsking => '已保存，未询问';

  @override
  String get stripDropped => '已放弃，未保存任何内容';

  @override
  String get stripUndone => '已撤销';

  @override
  String get stripRefused => '未保存：这些数值来自指令，而不是你说的话。';

  @override
  String get stripFailed => '尚未保存。请重试；不会重复保存。';

  @override
  String get stripAsked => '未说明';

  @override
  String stripCheckField(String field) {
    return '请检查$field';
  }

  @override
  String stripOtherReading(int n, int m) {
    return '另一种理解（$n/$m）';
  }

  @override
  String stripAlreadySaved(String summary) {
    return '已保存：$summary';
  }

  @override
  String get stripKeepExisting => '保留已保存的';

  @override
  String get stripKeepBoth => '两者都保留';

  @override
  String get stripReplace => '替换';

  @override
  String get stripCurrencyUnclear => '货币不明确，因此未保存。';

  @override
  String stripFromSource(String source) {
    return '来自$source';
  }

  @override
  String get stripNoteDuplicate => '已经保存过一次；没有保存新内容。';

  @override
  String get stripNoteForeignOwner => '当前打开的是另一个账户；没有任何更改。';

  @override
  String get stripNoteNoGate => '此手机上暂不能从这里保存；未保存任何内容。';

  @override
  String get stripNoteInterfered => '该记录在保存后被更改；未撤销任何内容。';

  @override
  String get stripNoteExpired => '现在在这里撤销已经太晚了。';

  @override
  String get stripNoteRejected => '有数值无效；未保存任何内容。';

  @override
  String get stripNoteNotUnderstood => '未能理解；没有保存其中任何内容。';

  @override
  String get stripKindExpense => '支出';

  @override
  String get stripKindMeasure => '测量';

  @override
  String get stripKindPerson => '人物';

  @override
  String get stripFieldPersonName => '名字';

  @override
  String get stripFieldPersonCard => '是哪一位？';

  @override
  String get stripPersonNew => '一位新的人';

  @override
  String get stripFieldAmount => '金额';

  @override
  String get stripFieldDay => '日期';

  @override
  String get stripFieldTime => '时间';

  @override
  String get stripFieldValue => '数值';

  @override
  String get stripFieldNote => '备注';

  @override
  String get stripCurrency => '货币';

  @override
  String get stripInvalid => '这不是有效的数值。';

  @override
  String get stripFixCancel => '取消';

  @override
  String get stripFixDone => '完成';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '已撤销：撤回了 $n 条记录。',
      one: '已撤销：撤回了 1 条记录。',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => '再次发送';

  @override
  String chatPendingMaybeSaved(String text) {
    return '这条笔记可能已经保存（保存时应用关闭了）：“$text”。请先检查，然后再次发送或删除。';
  }

  @override
  String get stripKeepSeparately => '分开保留';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return '规则：$pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return '含这些词的已保存流水：$matching 笔。已在此分类：$already 笔。';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return '在其他分类、保持原样供你查看的：$count 笔';
  }

  @override
  String get storyFinanceRuleNewOnly => '只有新的流水会得到这个分类；已保存的不会改变。';

  @override
  String get storyFinanceRuleNoPreview => '尚未保存：请先查看这条规则的预览。';

  @override
  String get storyFinanceRuleConflict => '这些词已经归到另一个分类。请先只保留一条规则。';

  @override
  String get storyFinanceRuleTooGeneral => '请写出商家或备注里的词；不会创建适用于所有流水的规则。';

  @override
  String storyBudgetTitle(String category, String amount) {
    return '预算：$category · 每月 $amount';
  }

  @override
  String get storyBudgetLimitOnly => '只保存上限；你的支出按你的收支记录计算。';

  @override
  String get storyBudgetMonthOnly => '预算按月保存。请填写每月金额；不会替你换算。';

  @override
  String storyBudgetExists(String category) {
    return '$category已有预算。请替换或保留；不会再建第二个。';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return '储蓄目标：$name · $amount';
  }

  @override
  String get storyFinanceGoalApart => '保存到你的理财目标，而不是人生目标。';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return '此目标以 $currency 记录。不会用其他货币修改，也不会换算。';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name 已有储蓄目标。替换或保留它；不会再建第二个。';
  }

  @override
  String get storyCategoryExists => '你已有一个同名的类别。不会添加新内容。';

  @override
  String get storyCategoryUnchecked => '暂时无法读取你的类别，因此还不能添加这一项。';

  @override
  String get storyCategoryLimit => '你的有效类别已达到上限。归档一个即可添加新的。';

  @override
  String get storyPlanCategoryNotFound => '你没有这个名称的类别。计划只能添加到已有的类别中。';

  @override
  String get storyPlanUnchecked => '暂时无法读取你的类别和计划，因此还不能添加这个计划。';

  @override
  String get storyPlanExists => '你已有这个计划。不会添加新内容。';

  @override
  String get settingsDeleteNotDoneTitle => '账户删除未确认';

  @override
  String get settingsDeleteNotDoneBody =>
      '我们服务器上的删除失败或无法确认。此手机上的记录没有被删除；只有你自己为外部数据服务输入的密钥已被移除，如果你在使用，请重新添加。你的账户及其在我们服务器上的数据很可能也仍然存在，除非在连接中断或回复到达之前，服务器已删除了全部或部分内容。请稍后重试。如果仍然失败，请联系支持。';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      '无法确认删除。你在这部手机上的数据会保留：在我们的服务器确认删除之前不会清除任何内容，只要你仍登录此账户，应用会在下次启动时再次确认。请重试。你为外部数据服务自行输入的密钥可能已被移除。';

  @override
  String get ageGateEraseGuestData => '清除此手机上的我的数据';

  @override
  String get guestEraseDialogTitle => '清除此手机上的数据';

  @override
  String get guestEraseDialogIntro =>
      '你尚未登录。如果你有账户，账户会保留。要删除账户，请先登录。你的记录只在这部手机上。如果清除这些记录：';

  @override
  String get guestEraseDialogBulletRecords =>
      '• 此手机上应用内的记录会被清除，你为外部数据服务自行输入的密钥也会被清除。';

  @override
  String get guestEraseDialogBulletBackups => '• 应用在此手机上的自有备份也可能被清除。';

  @override
  String get guestEraseButton => '清除';

  @override
  String get guestErasedSnack => '此手机上的记录已清除。';

  @override
  String get guestEraseFailedSnack => '清除未完成。部分数据可能已被清除。请重试。';

  @override
  String get settingsDeleteOtherAccountNow => '现在登录的是另一个账户，因此删除没有继续。';

  @override
  String get settingsDeleteStoppedBody =>
      '你的账户已从我们的服务器删除。但此手机上的记录没有全部清除；其中可能有一条无法读取。请先重试。如果仍然停止，你可以清除应用在此手机上的所有内容。';

  @override
  String get settingsEraseEverythingButton => '清除此手机上的所有内容';

  @override
  String get settingsEraseEverythingIntro =>
      '应用保存在此手机上的所有内容都会被清除，应用将从设置重新开始。手机上的其他内容不受影响。';

  @override
  String get settingsEraseEverythingOthers =>
      '• 如果有访客区域和在此手机上使用过的其他账户的记录，也会一并清除。仅保存在此手机上的记录无法恢复。';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return '订阅：$name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal => '预计的续订，不是付款：不计为支出。';

  @override
  String storySubscriptionExists(String name) {
    return '$name 已保存。替换金额和日期，或保留它；不会再建第二个。';
  }

  @override
  String get storySubscriptionNoDay => '未说明扣费日；在你填写之前保持为空。';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return '持有资产：$name · $quantity';
  }

  @override
  String get storyPortfolioToldValue => '这是你说出的金额。LifeOS 不会查询任何市场价格。';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return '你的投资组合以 $currency 记账。请用 $currency 填写金额；不会进行任何换算。';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name 已在你的投资组合中。用你说的内容替换或保留它；不会再创建第二个。';
  }

  @override
  String storyAssetThingTitle(String name) {
    return '新物品：$name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name 的保修期至 $date';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name 的提醒：$due';
  }

  @override
  String get storyAssetChooseThing => '是你的哪件物品？在你选择之前不会保存任何内容。';

  @override
  String get storyAssetNoThing => '没有匹配的物品。请先添加该物品；未保存任何内容。';

  @override
  String storyAssetOneReminder(String name) {
    return '$name 已有此提醒。替换其日期或保留；不会创建第二个。';
  }

  @override
  String get storyStudyTypeCourse => '课程';

  @override
  String get storyStudyTypeBook => '书';

  @override
  String get storyStudyNameTooLong => '名称太长。最多使用 80 个字符。';

  @override
  String get srcErrSignRule => '选择此对账单如何表示支出：用负号还是正号。';

  @override
  String get srcErrCurrency => '选择此对账单的币种。';

  @override
  String get srcErrEncrypted => '此文件受密码保护。未读取任何内容。';

  @override
  String get srcErrNotStatement => '无法将此文件作为对账单读取。没有任何更改。';

  @override
  String get srcErrNoTextPdf => '此 PDF 没有文字，看起来是扫描件。未读取任何内容。';

  @override
  String get srcErrTooLarge => '此文件太大。未读取任何内容。';

  @override
  String get srcErrAccount => '选择此对账单属于哪个账户。';

  @override
  String get srcErrDateOrder => '选择此对账单的日期写法：先日还是先月。';

  @override
  String get storyTaskStateOpen => '待办';

  @override
  String get storyTaskStateDone => '已完成';

  @override
  String get storyTaskDayPast => '这一天早于你写下它的日期。请选择那一天或之后的日期。';

  @override
  String get storyTaskDayWeek => '这一天不在你说的那一周。请选择那一周中的某一天。';

  @override
  String get storyTaskCloseOnly => '只有在它完成你的某个待办任务时才会保存。';

  @override
  String get recordsPdfButton => '生成易读的 PDF';

  @override
  String get recordsPdfHint =>
      '或者把你的全部记录导出为一个 PDF，方便阅读或打印：按类型和日期分组，免费且未加密。PDF 的标题为英文，中文字符可能无法显示；ZIP 导出完整保留所有内容。';

  @override
  String get recordsPdfExportRow => '我全部记录的易读 PDF（免费）';

  @override
  String get recordsPdfTitle => '我的记录';

  @override
  String get recordsPdfFileIntro => '此文件包含你在 LifeOS 中的个人记录。文件未加密，请妥善保管。';

  @override
  String recordsPdfCreatedOn(String date) {
    return '创建于 $date';
  }

  @override
  String get recordsPdfContents => '目录';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '$count 条记录',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => '个人资料';

  @override
  String get recordsPdfGroupToday => '日常、笔记和总结';

  @override
  String get recordsPdfGroupRoutines => '例行事项和习惯';

  @override
  String get recordsPdfGroupGoals => '目标';

  @override
  String get recordsPdfGroupHealth => '健康';

  @override
  String get recordsPdfGroupNutrition => '营养';

  @override
  String get recordsPdfGroupEducation => '学习';

  @override
  String get recordsPdfGroupFinance => '财务';

  @override
  String get recordsPdfGroupBelongings => '物品和车辆';

  @override
  String get recordsPdfGroupMemory => '记忆';

  @override
  String get recordsPdfGroupRecords => '记录';

  @override
  String get recordsPdfGroupSettings => '设置';

  @override
  String get recordsPdfGroupHistory => '历史和保留的副本';

  @override
  String get recordsPdfGroupOther => '其他记录';

  @override
  String get recordsPdfNoDate => '无日期';

  @override
  String get recordsPdfDeleted => '已删除';

  @override
  String get recordsPdfNotInFile => '不在此文件中';

  @override
  String get recordsPdfBinary => '文件内容（在 ZIP 导出中）';

  @override
  String get recordsPdfUnreadableValue => '无法读取（在 ZIP 导出中）';

  @override
  String get recordsPdfUnmapped => '这些类型还没有归类，它们的记录在“其他记录”下：';

  @override
  String get recordsPdfIncomplete => '这些类型无法读取，不在此文件中：';

  @override
  String get recordsPdfYes => '是';

  @override
  String get recordsPdfNo => '否';

  @override
  String get recordsPdfScriptNote =>
      '部分文字使用了此 PDF 无法显示的文字系统。易读的 ZIP 导出中完整保留了它们。';

  @override
  String searchTabRecords(int count) {
    return '历史（$count）';
  }

  @override
  String get searchReadyTitle => '现成视图';

  @override
  String get searchReadyWeek => '最近7天';

  @override
  String get searchReadyMoney => '财务，最近30天';

  @override
  String get searchReadyHealth => '健康，最近7天';

  @override
  String get searchRecordGone => '此记录已无法显示。';

  @override
  String get searchRecordRelated => '相关记录';

  @override
  String get searchRecordOpenPlace => '在保存位置打开';

  @override
  String searchAnswerTotal(String amount) {
    return '这些记录的合计：$amount';
  }

  @override
  String get storyHistoryOpen => '从你的话中保存的记录';

  @override
  String get storyHistoryTitle => '从你的话中保存的记录';

  @override
  String get storyHistoryEmpty => '还没有从你的话中保存任何内容。';

  @override
  String get storyHistorySaved => '已保存';

  @override
  String get storyHistoryChanged => '已更正';

  @override
  String get storyHistoryDeleted => '已删除';

  @override
  String get storyHistoryCorrect => '更正';

  @override
  String get storyHistoryDeleteAsk => '删除这条记录？之后可以立即撤销。';

  @override
  String get storyHistoryDone => '完成';

  @override
  String get storyHistoryNotDone => '无法更改。未保存任何内容。';

  @override
  String get storyHistoryUndoLate => '此后它又被更改过。未撤销任何内容。';

  @override
  String get storyHistoryAmount => '金额';

  @override
  String get storyHistoryNote => '备注';

  @override
  String get storyHistoryWords => '或写下更正';

  @override
  String get storyHistoryValueOther => '还保存了一项其他内容';

  @override
  String get sickDayMark => '我今天生病了';

  @override
  String get sickDayMarked => '你把今天标记为生病日。';

  @override
  String get sickDayUnmark => '取消标记';

  @override
  String get sickDayAsk => '想推迟其中的哪些吗？你不回答，什么都不会变动。';

  @override
  String get sickDayHow => '任务和计划移到明天。日常习惯只跳过今天。';

  @override
  String get sickDayPutOff => '推迟选中的';

  @override
  String get sickDayKeep => '全部保留';

  @override
  String sickDayCount(int count) {
    return '今天已推迟：$count';
  }

  @override
  String get sickDayNotAll => '未能全部推迟。剩下的仍在这里。';

  @override
  String get storyTasksOpen => '待办';

  @override
  String get storyTasksDone => '今天完成';

  @override
  String get storyTasksLater => '以后';

  @override
  String get assistantSaveSettingTitle => '允许 Siri 保存';

  @override
  String get assistantSaveSettingSub => '你对 Siri 说的话会进入聊天输入框。未经你确认，不会保存任何内容。';

  @override
  String get assistantMemorySettingTitle => '允许 Siri 查询你的记忆';

  @override
  String get assistantMemorySettingSub =>
      '带着你的问题打开应用。答案只来自你自己的记录并附来源，手机锁定时绝不显示。';

  @override
  String get periodAiAsk => '让 AI 挑选重点';

  @override
  String get periodAiLabel => '由 AI 挑选 · 每个数字都由你的记录计算';

  @override
  String get periodAiNothing => '这里没有能附带依据显示的内容。';

  @override
  String periodAiCount(String label, String value) {
    return '$label，记录数：$value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label：合计 $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label：平均 $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label：最低 $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label：最高 $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条记录',
      one: '1 条记录',
    );
    return '来源：$_temp0';
  }

  @override
  String get lifeTextFinTransactions => '交易';

  @override
  String get lifeTextFinUpcomingTitle => '即将到期的付款';

  @override
  String get lifeTextFinTxDetailTitle => '交易';

  @override
  String get lifeTextFinLoadError => '无法加载。';

  @override
  String get lifeTextFinSectionsLabel => '板块';

  @override
  String get lifeTextFinRulesRow => '分类规则';

  @override
  String get lifeTextFinCashflowRow => '现金流';

  @override
  String get lifeTextFinRemaining => '剩余';

  @override
  String get lifeTextFinOver => '超支';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · 剩余';
  }

  @override
  String get lifeTextFinLastMonthSameDay => '上月同一天';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ 截至目前比上月少 $amount';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ 截至目前比上月多 $amount';
  }

  @override
  String get lifeTextFinNoMonthActivity => '本月暂无动态。';

  @override
  String get lifeTextFinDueTitle => '现已到期';

  @override
  String lifeTextFinDueLogged(String title) {
    return '已记录 $title。';
  }

  @override
  String get lifeTextFinGoalsSection => '储蓄与投资目标';

  @override
  String get lifeTextFinNoGoals => '还没有目标。';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return '上月 · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => '周末回顾';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return '本周共支出 $total，占比最大的是 $top。';
  }

  @override
  String get lifeTextFinYesterday => '昨天';

  @override
  String get lifeTextFinNoTxToday => '今天还没有交易。';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return '即将到期的付款 · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => '本月没有即将到期的付款。';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · 剩余付款';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 笔付款',
      one: '1 笔付款',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => '到期';

  @override
  String get lifeTextFinNoPayments => '还没有付款。';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from–$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return '收入 $income · 剩余 $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => '本月还没有交易。';

  @override
  String get lifeTextFinBudgetImpact => '对预算的影响';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return '本月还剩 $amount';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '超支 $amount';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month预算';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '上限 $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '已花费 $pct% · 本月第 $day 天（$dayPct%）';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat超出预算 $amount。';
  }

  @override
  String get lifeTextFinNoBudgets => '还没有预算。';

  @override
  String get lifeTextFinMethodFlat => '固定限额';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => '预算方法';

  @override
  String get lifeTextFinNoIncomeNote => '本月没有收入记录，无法计算目标。';

  @override
  String get lifeTextFinAllAssigned => '收入已全部分配。';

  @override
  String lifeTextFinUnassigned(String amount) {
    return '未分配：$amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return '超额分配 $amount';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · 超出 $amount';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return '第$n周';
  }

  @override
  String get lifeTextFinTopMerchants => '最多';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 笔消费',
      one: '1 笔消费',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat每周支出图表';
  }

  @override
  String get lifeTextFinNoCategoryTx => '本月此分类下没有交易。';

  @override
  String get lifeTextFinTotalGoalProgress => '目标总进度';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个目标的平均值',
      one: '1 个目标的平均值',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => '目标已达成。';

  @override
  String lifeTextFinEtaAt(String when) {
    return '按当前进度，约在 $when 完成';
  }

  @override
  String get lifeTextFinEtaNone => '没有每月投入，无法估算。';

  @override
  String get lifeTextFinEstimatedEnd => '预计完成';

  @override
  String get lifeTextFinTargetDate => '目标日期';

  @override
  String get lifeTextFinNeededPerMonth => '按期达成每月所需金额';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项资产',
      one: '1 项资产',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => '配置';

  @override
  String get lifeTextFinHoldings => '持仓';

  @override
  String get lifeTextFinNoAssets => '还没有资产。';

  @override
  String get lifeTextFinShare => '占投资组合比例';

  @override
  String get lifeTextFinQuantity => '数量';

  @override
  String get lifeTextFinAvgCost => '平均成本';

  @override
  String get lifeTextFinTotalCost => '总成本';

  @override
  String get lifeTextFinVsCost => '对比成本';

  @override
  String get lifeTextFinPricesDelayed => '价格可能有延迟。';

  @override
  String get lifeTextFinValuesUserEntered => '数值基于你输入的内容。';

  @override
  String get lifeTextFinMonthlyTotal => '每月合计（约）';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项订阅 · 每年约 $yearly',
      one: '1 项订阅 · 每年约 $yearly',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => '还没有订阅。';

  @override
  String get lifeTextFinDueBadge => '到期';

  @override
  String lifeTextFinNextCharge(String date) {
    return '下次：$date';
  }

  @override
  String get lifeTextFinPerMonth => '/月';

  @override
  String get lifeTextFinPerYear => '/年';

  @override
  String get lifeTextFinanceRecordTitle => '财务记录';

  @override
  String get lifeTextFinanceRecordTag => '添加方法';

  @override
  String get lifeTextFinanceRecordHow =>
      '在聊天中写下你的支出或收入，例如“买菜花了640”。也可以用聊天里的 + 按钮添加小票照片。';

  @override
  String get lifeTextFinanceRecordPendingTitle => '未完成的记录';

  @override
  String get lifeTextFinanceRecordPendingNote => '之前的记录可能尚未完成，继续即可完成。';

  @override
  String get lifeTextFinanceRecordResume => '完成记录';

  @override
  String get lifeTextFinanceRulesScreenTitle => '分类规则';

  @override
  String get lifeTextFinanceRulesIntro => '交易与规则匹配时，会自动归入该分类。规则按顺序检查，先匹配到的生效。';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 条规则中 $active 条已开启',
      one: '1 条规则中 $active 条已开启',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => '还没有规则。';

  @override
  String get lifeTextFinanceRulesOpContains => '包含';

  @override
  String get lifeTextFinanceRulesOpEquals => '等于';

  @override
  String get lifeTextFinanceRulesOpStartsWith => '开头为';

  @override
  String get lifeTextFinanceRulesClearsCategory => '清除分类';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return '优先级 $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => '现金流';

  @override
  String get lifeTextCashflowBeta => '试用';

  @override
  String get lifeTextCashflowWeeklyOutTitle => '每周支出';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return '第$n周';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return '每周预计支出柱状图。$summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return '预计支出最高的是第 $week 周：$amount。';
  }

  @override
  String get lifeTextAssetsHeroLabel => '你的资产';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项待办',
      one: '1 项待办',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => '没有待办';

  @override
  String get lifeTextAssetsEmptyNeutral => '还没有资产。';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 项任务',
      one: '1 项任务',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => '购买日期';

  @override
  String get lifeTextAssetsKvPurchaseCost => '购买成本';

  @override
  String get lifeTextAssetsKvWarranty => '保修到期';

  @override
  String get lifeTextAssetsKvSerial => '序列号';

  @override
  String get lifeTextAssetsKvMileage => '里程';

  @override
  String get lifeTextAssetsInFinance => '已计入财务';

  @override
  String get lifeTextAssetsNotFound => '找不到该资产。';

  @override
  String get lifeTextAssetsGateTitle => '添加和编辑资产';

  @override
  String get lifeTextAssetsGateBody => '此页面不能添加或编辑资产，只能查看；有疑问可以在聊天中询问。';

  @override
  String get lifeTextLifeCenterHeroLabel => '每日目标一致度 · 今天';

  @override
  String get lifeTextLifeCenterEntriesTitle => '今天的记录';

  @override
  String get lifeTextLifeCenterEntriesEmpty => '今天没有记录。';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条记录',
      one: '1 条记录',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 条结果',
      one: '1 条结果',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => '记录的整理方式。';

  @override
  String get lifeTextCatEmpty => '还没有分类。';

  @override
  String get lifeTextCatNoMatch => '没有匹配的分类。';

  @override
  String get lifeTextCatLoadFailed => '无法加载分类。';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个分类',
      one: '1 个分类',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => '找不到该分类。';

  @override
  String get lifeTextCatDelete => '删除分类';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d天';
  }

  @override
  String get lifeTextArchivedIntro => '已归档的分类会被隐藏，其过往记录仍会保留。';

  @override
  String get lifeTextArchivedEmpty => '没有已归档的分类。';

  @override
  String get lifeTextTrkIntro => '你追踪的内容和目标。';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return '已置顶 · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => '选项';

  @override
  String get lifeTextTrkDeletedTitle => '已删除的记录';

  @override
  String get lifeTextTrkDeletedEmpty => '没有已删除的记录。';

  @override
  String get lifeTextTrkTarget => '目标';

  @override
  String get lifeTextTrkLoadFailed => '无法加载记录。';

  @override
  String get lifeTextEduWeekLabel => '本周 · 学习';

  @override
  String get lifeTextEduWeekChartLabel => '最近 7 天 · 每天学习分钟数';

  @override
  String get lifeTextEduWeekHint => '记录学习后，这里会逐步显示本周总量和每日分布。';

  @override
  String get lifeTextEduTodayTitle => '今日学习';

  @override
  String get lifeTextEduTodayEmpty => '今天还没有学习记录。';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return '今日共 $duration';
  }

  @override
  String get lifeTextEduMoreTitle => '学习工具';

  @override
  String get lifeTextEduNavPlan => '每周计划';

  @override
  String get lifeTextEduNavAnalytics => '分析';

  @override
  String get lifeTextEduLoadError => '无法加载数据。';

  @override
  String get lifeTextEduCoursesEmpty => '还没有课程。';

  @override
  String get lifeTextEduBooksEmpty => '还没有书。';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '进行中 · $n 门课程',
      one: '进行中 · 1 门课程',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '在读 · $n 本书',
      one: '在读 · 1 本书',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => '在线课程';

  @override
  String get lifeTextEduTypeSelfStudy => '自学';

  @override
  String get lifeTextEduFocusNoCourses =>
      '还没有可以记录专注时间的科目。在聊天中添加带科目名称的学习记录后，就能在这里选择。';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '已完成 $done/$total 轮';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => '每周计划';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '已在 $n 门课程中安排学习',
      one: '已在 1 门课程中安排学习',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => '没有已保存的每周计划。';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '已学 $done / 计划 $planned';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '已学 $done · 本周无计划';
  }

  @override
  String get lifeTextEduReviewStudied => '已学习';

  @override
  String get lifeTextEduReviewSubjects => '按科目';

  @override
  String get lifeTextEduReviewEmpty => '本周没有学习记录。';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ 已达成目标';

  @override
  String get lifeTextEduSubjectLow => '↓ 不足目标的一半';

  @override
  String get lifeTextEduSubjectOnTrack => '→ 进度正常';

  @override
  String get lifeTextEduAnalyticsTitle => '学习分析';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => '最近 30 天 · 学习';

  @override
  String get lifeTextEduAnalyticsByWeekday => '按星期平均（分钟）';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return '按星期的平均学习分钟数。$detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return '你在$day学得最多，平均每天约 $minutes 分钟。';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => '科目分布';

  @override
  String get lifeTextEduAnalyticsEmpty => '最近 30 天没有学习记录。';

  @override
  String get lifeTextEduHistoryHeatmap => '坚持度地图';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return '最近 90 天中有 $days 天学习；最活跃的是$top。';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => '最近几周';

  @override
  String get lifeTextEduHistoryRecentDays => '最近的学习日';

  @override
  String get lifeTextEduHistoryYesterday => '昨天';

  @override
  String get lifeTextEduHistoryEmpty => '还没有学习记录。';

  @override
  String get lifeTextEduRoutineTitle => '每周例行事项';

  @override
  String get lifeTextEduRoutineNone => '没有已保存的每周例行事项。';

  @override
  String get lifeTextEduRoutineDayEmpty => '这一天没有时间段。';

  @override
  String get lifeTextStudyChatAdd => '在聊天中添加学习记录';

  @override
  String get lifeTextProgramDaysSection => '每日安排';

  @override
  String get lifeTextProgramLoadFailed => '无法加载计划。';

  @override
  String get lifeTextProgramNoneTitle => '还没有计划';

  @override
  String get lifeTextProgramNoneNote => '没有可用的计划。';

  @override
  String get lifeTextProgramChatNote => '关于计划的问题，可以在聊天中提问。';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return '第 $day 天 / 共 $total 天';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已完成 $done/$total 天',
      one: '已完成 $done/1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return '第 $day 天';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return '第 $week 周 · 你的信';
  }

  @override
  String get lifeTextProgramStart => '开始计划';

  @override
  String get lifeTextProgramStartedTag => '已开始';

  @override
  String get lifeTextProgramAbandon => '退出计划';

  @override
  String get lifeTextProgramTodayDone => '今天已完成';

  @override
  String get lifeTextProgramFinishedTag => '已结束';

  @override
  String get lifeTextProgramStatusPending => '待办';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '已开始“$name”。';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '已继续“$name”。';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '已暂停“$name”，随时可以继续。';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '已重新开始“$name”。';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '已停止“$name”。';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return '第 $day 天已完成。';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第 $day 天已完成 · 已添加 $count 项例行事项。',
      one: '第 $day 天已完成 · 已添加 1 项例行事项。',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => '退出计划？';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name”将停止。你的进度会保留，可以重新开始。';
  }

  @override
  String get lifeTextProgramAbandonConfirm => '退出';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name”已暂停。继续后会从你停下的地方接着进行。';
  }

  @override
  String get lifeTextProgramRoutineAsk => '计划已结束，可以在聊天中提问。';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '跳过了 $missed 天',
      one: '跳过了 1 天',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个目标',
      one: '1 个目标',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '每月 $monthly';
  }

  @override
  String get lifeTextAssetsNearestToday => '最近的就是今天';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '最近的在 $days 天后',
      one: '最近的在 1 天后',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => '查看全部';

  @override
  String get lifeTextFinTypeTransfer => '转账';

  @override
  String get lifeTextFinMethodZero => '零基预算';

  @override
  String get lifeTextFinanceRecordRetry => '重试';

  @override
  String get lifeTextFinanceRulesOn => '已开启';

  @override
  String get lifeTextAssetsDetailInfo => '详情';

  @override
  String get lifeTextCatStateArchived => '已归档';

  @override
  String get lifeTextCatEntryCount => '记录数';

  @override
  String get lifeTextTrkArchived => '已归档';

  @override
  String get lifeTextTrkEmptyArchived => '没有已归档的测量。';

  @override
  String get lifeTextTrkNoTarget => '无目标';

  @override
  String get lifeTextEduRetry => '重试';

  @override
  String get lifeTextEduOngoing => '进行中';

  @override
  String get lifeTextEduFinished => '已完成';

  @override
  String get lifeTextEduPlanCoursesLabel => '课程';

  @override
  String get lifeTextEduReviewPlanned => '计划';

  @override
  String get lifeTextEduAnalyticsStreak => '连续天数';

  @override
  String get lifeTextProgramActiveSection => '进行中';

  @override
  String get crisisBodyOfficial =>
      '谢谢你写下这些。LifeOS 无法在紧急情况下提供帮助，这段文字没有发送给 AI。如果你正处于紧急危险中，请拨打当地的紧急电话。';

  @override
  String get crisisNoCheckedLine => '这里没有经过核实的你所在国家的求助热线。当地的紧急电话随时可以提供帮助。';

  @override
  String crisisCallLine(String name, String number) {
    return '拨打$name：$number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return '来源：$host，于$date查阅';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return '紧急电话：$number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return '平均：$value · 记录：$count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return '最低：$low · 最高：$high';
  }

  @override
  String searchHealthTotal(String value) {
    return '合计：$value';
  }

  @override
  String get searchHealthNote => '仅为你自己的记录相加。这不是医学评估。';

  @override
  String crisisLinesCountry(String country) {
    return '这些号码适用于此手机似乎所在的国家或地区（$country，根据移动网络或时区判断）。如果你在其他地方，请拨打当地的紧急电话。';
  }

  @override
  String get imageTextEntry => '从照片读取文字';

  @override
  String get imageTextTitle => '照片中的文字';

  @override
  String get imageTextIntro =>
      '照片在这台手机上读取，不会发送到任何地方，离开此页面时即被删除。在你亲自发送文字之前，不会保存任何内容。';

  @override
  String get imageTextUnavailable => '这台手机暂时无法读取照片中的文字。你可以直接输入文字。';

  @override
  String get imageTextLatinOnly => '这台手机只能读取拉丁字母（A、B、C），其他文字可能会变成错误的字母。';

  @override
  String get imageTextOtherLetters =>
      '这台手机只能从照片中读取拉丁字母（A、B、C），无法读取中文。你可以直接输入文字。';

  @override
  String get imageTextFromGallery => '选择照片';

  @override
  String get imageTextFromCamera => '拍照';

  @override
  String get imageTextCropHint => '在照片上拖动，只读取其中一部分。';

  @override
  String get imageTextReadPart => '读取这部分';

  @override
  String get imageTextWholePhoto => '整张照片';

  @override
  String get imageTextNothingFound => '这里没有找到文字。试试其他部分或其他照片。';

  @override
  String get imageTextFailed => '无法读取这张照片。请换一张试试。';

  @override
  String get imageTextCheckFigures => '请检查标记的行：读取错误大多出现在数字上。每一行都可以修改。';

  @override
  String get imageTextUse => '使用这段文字';

  @override
  String get srcImportTitle => '从其他应用导入';

  @override
  String get srcImportAsk => '这个文件来自哪个应用？';

  @override
  String get srcImportAskOther => '都不是';

  @override
  String get srcImportHabits => '每个习惯对应你的哪个例行事项？未选择例行事项的习惯不会导入。';

  @override
  String get srcImportMoods => '这些标签各是什么心情？未选择心情的标签不会导入。';

  @override
  String get srcImportSkip => '不导入';

  @override
  String get srcImportShowPreview => '显示预览';

  @override
  String get srcImportPreviewNote => '在你确认之前，不会保存任何内容。';

  @override
  String srcImportToAdd(int count) {
    return '待添加：$count';
  }

  @override
  String srcImportKnown(int count) {
    return '已存在：$count';
  }

  @override
  String srcImportMaybe(int count) {
    return '可能已存在，保持原样：$count';
  }

  @override
  String srcImportAttachments(int count) {
    return '附件已计数，未导入：$count';
  }

  @override
  String srcImportRefused(int count) {
    return '未采用：$count';
  }

  @override
  String srcImportSave(int count) {
    return '确认保存（$count）';
  }

  @override
  String get srcImportNothingNew => '没有新的内容需要添加。';

  @override
  String srcImportSaved(int count) {
    return '已保存：$count';
  }

  @override
  String get srcImportUndo => '撤销这次全部导入';

  @override
  String srcImportUndone(int count) {
    return '已撤回：$count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return '导入后已被修改，因此保留：$count';
  }

  @override
  String get srcImportOtherOwner => '账户已切换。没有保存任何内容。';

  @override
  String get srcImportFileError => '无法读取此文件。没有保存任何内容。';

  @override
  String get srcImportTooLarge => '此文件太大，无法导入。没有保存任何内容。';

  @override
  String get srcImportReasonDate => '日期无法读取';

  @override
  String get srcImportReasonMood => '未知心情';

  @override
  String get srcImportReasonValue => '未知数值';

  @override
  String get srcImportReasonPeriod => '日期超出可导入的范围';

  @override
  String get srcImportReasonNoTarget => '没有可保存的位置（未选择例行事项或没有文字）';

  @override
  String get srcImportReasonEarlierMood => '同一天较早的心情';

  @override
  String get srcImportReasonNotMarked => '由应用填写，而不是你';

  @override
  String get srcImportReasonMissed => '标记为未完成';

  @override
  String get srcImportReasonOther => '不是可读的格式';

  @override
  String get srcImportReasonSameDay => '同一天的另一个标记';

  @override
  String srcImportNotSaved(int count) {
    return '未保存：$count';
  }

  @override
  String get srcImportSaveStopped => '保存因错误而停止。已保存的会保留；再次打开文件即可查看。';

  @override
  String get srcImportUndoStopped => '撤销因错误而停止。请重试。';

  @override
  String get srcImportUndoOtherOwner => '账户已更换。没有撤回任何内容。';

  @override
  String get srcImportNothingUndone => '没有可撤回的内容。';

  @override
  String srcImportUndoOpen(int count) {
    return '尚未撤回：$count。请再次撤销。';
  }

  @override
  String get srcStatementName => '银行或银行卡对账单';

  @override
  String get srcStatementAccount => '账户名称';

  @override
  String get srcStatementAccountHint => '每次都为此账户使用相同的名称，这样每个文件中的交易都能被识别。';

  @override
  String get srcStatementSignMinus => '支出带减号';

  @override
  String get srcStatementSignPlus => '支出带加号或没有符号';

  @override
  String get srcStatementSignAllIn => '没有支出，全部是收入';

  @override
  String get srcStatementDayFirst => '日在前';

  @override
  String get srcStatementMonthFirst => '月在前';

  @override
  String get srcStatementDecimal => '此文件如何书写小数？';

  @override
  String srcStatementTotals(String income, String expense) {
    return '收入：$income · 支出：$expense';
  }

  @override
  String get srcStatementCheck => '确认之前，请检查金额和正负号。';

  @override
  String get srcStatementMaybe => '这些可能已在你的记录中。已保存的会保留；只有当它是另一笔交易时才选择“两者都保留”。';

  @override
  String get srcImportReasonCurrency => '货币与你的财务资料不同';

  @override
  String get srcImportReasonTransfer => '你自己账户之间的转账';

  @override
  String get srcMonarchNote => '你自己账户之间的转账，如果带有 Monarch 的英文类别名称，则不会导入。';

  @override
  String get affordTitle => '我负担得起吗？';

  @override
  String get affordIntro => '你自己最近三个完整月份的资金记录，与你输入的价格并列显示。这不是理财建议，由你自己决定。';

  @override
  String get affordPriceLabel => '价格';

  @override
  String affordPriceLine(String price) {
    return '你输入的价格：$price';
  }

  @override
  String get affordPriceInvalid => '请输入金额，例如 120 或 120.50。';

  @override
  String get affordMoneyIn => '收入';

  @override
  String get affordMoneyOut => '支出';

  @override
  String get affordNoRecords => '无记录';

  @override
  String get affordNothing => '你的记录中没有最近三个完整月份可显示的资金记录，或者财务领域已关闭。';

  @override
  String get weeklySupportTitle => '你每周关注的内容';

  @override
  String get weeklySupportIntro =>
      '你选择的每一项，都会并列显示你自己最近两个完整周的记录。没有目标，没有建议；怎么做由你决定。';

  @override
  String get weeklySupportNoneChosen => '选择你每周想关注的内容。';

  @override
  String get weeklySupportNothing => '这一周没有可显示的记录。';

  @override
  String get weeklySupportChoose => '选择关注内容';

  @override
  String get experimentTitle => '你自己的实验';

  @override
  String get experimentIntro =>
      '选一项你记录的内容和一项你测量的内容。应用会把有前者的日子与其他日子并列显示，只用你自己的记录，只在这部手机上。';

  @override
  String get experimentStart => '开始实验';

  @override
  String get experimentConditionLabel => '有以下内容的日子';

  @override
  String get experimentOutcomeLabel => '查看';

  @override
  String get experimentConsent =>
      '从今天起，应用会在这部手机上读取你的健康记录，把这两项并列显示。任何内容都不会离开手机。这并不说明原因，也不是医疗建议。你可以随时停止，停止后不会保留实验的任何内容。';

  @override
  String get experimentAgree => '我同意';

  @override
  String experimentDaysWith(String thing) {
    return '有$thing的日子';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '没有$thing的日子';
  }

  @override
  String get experimentNoCause => '这并不说明原因：只是把你的记录并列在一起。';

  @override
  String get experimentStop => '停止实验';

  @override
  String get experimentTooEarly => '自开始以来还没有过完整的一天。';

  @override
  String get experimentNothing => '这些日子没有可显示的记录。';

  @override
  String get decisionNotWhole => '此处不显示：这些记录已关闭，或无法完整读取。';

  @override
  String get stripKindAsset => '你的物品';

  @override
  String get stripKindTracker => '新的测量';

  @override
  String get stripKindCategory => '新的类别';

  @override
  String get stripKindPlan => '计划';

  @override
  String get stripKindFinanceRule => '分类规则';

  @override
  String get stripKindBudget => '预算';

  @override
  String get stripKindFinanceGoal => '储蓄目标';

  @override
  String get stripKindSubscription => '订阅';

  @override
  String get stripKindPortfolio => '持仓';

  @override
  String get stripKindStudy => '学习';

  @override
  String get stripKindWorkout => '锻炼';

  @override
  String get stripKindMeal => '餐食';

  @override
  String get stripKindBody => '身体测量';

  @override
  String get stripKindVitals => '脉搏和血压';

  @override
  String get stripKindTask => '任务';

  @override
  String get stripKindRoutine => '例行事项';

  @override
  String get stripKindLifePlan => '人生规划';

  @override
  String get stripKindLifePlanProgress => '计划进度';

  @override
  String get stripKindHabitCheck => '习惯';

  @override
  String get stripKindJournal => '日记';

  @override
  String get stripKindOther => '记录';

  @override
  String get stripFieldEntity => '关联到';

  @override
  String get stripFieldName => '名称';

  @override
  String get stripFieldTitle => '标题';

  @override
  String get stripFieldCategory => '类别';

  @override
  String get stripFieldPeriod => '周期';

  @override
  String get stripFieldNextCharge => '下次扣费';

  @override
  String get stripFieldPattern => '备注中的词';

  @override
  String get stripFieldType => '类型';

  @override
  String get stripFieldQuantity => '数量';

  @override
  String get stripFieldAmountTold => '你说的金额';

  @override
  String get stripFieldRole => '金额是';

  @override
  String get stripFieldThing => '物品';

  @override
  String get stripFieldThingKind => '物品类型';

  @override
  String get stripFieldBoughtOn => '购买日期';

  @override
  String get stripFieldWarranty => '保修至';

  @override
  String get stripFieldReminder => '提醒';

  @override
  String get stripFieldDue => '到期';

  @override
  String get stripFieldKm => '里程';

  @override
  String get stripFieldCadence => '频率';

  @override
  String get stripFieldTarget => '目标';

  @override
  String get stripFieldUnit => '单位';

  @override
  String get stripFieldMinutes => '分钟';

  @override
  String get stripFieldFoods => '食物';

  @override
  String get stripFieldCalories => '热量';

  @override
  String get stripFieldGrams => '克数';

  @override
  String get stripFieldMeal => '餐次';

  @override
  String get stripFieldMetric => '测量项';

  @override
  String get stripFieldLower => '低压值';

  @override
  String get stripFieldUpper => '高压值';

  @override
  String get stripFieldActivity => '活动';

  @override
  String get stripFieldState => '状态';

  @override
  String get stripFieldCloses => '完成的任务';

  @override
  String get stripFieldRoutine => '例行事项';

  @override
  String get stripFieldDays => '日子';

  @override
  String get stripFieldHorizon => '期限';

  @override
  String get stripFieldPlan => '计划';

  @override
  String get stripFieldPercent => '进度';

  @override
  String get stripFieldText => '正文';

  @override
  String get stripFieldPreview => '预览';

  @override
  String get stripFieldCourse => '课程或书';

  @override
  String get stripFieldOther => '细节';

  @override
  String get stripEntityNone => '都不是';

  @override
  String get stripEntityChoose => '你有多条记录叫这个名字。选择一条，或都不选。';

  @override
  String get stripValueUnreadable => '不清楚';

  @override
  String get stripPeriodQuarterly => '每三个月';

  @override
  String get stripPortfolioTypeStock => '股票';

  @override
  String get stripPortfolioTypeCrypto => '加密货币';

  @override
  String get stripPortfolioTypeGold => '黄金';

  @override
  String get stripPortfolioRoleUnit => '单价';

  @override
  String get stripPortfolioRoleTotal => '总共支付';

  @override
  String get stripPortfolioRoleValue => '你说的当前价值';

  @override
  String stripProblemAsked(String field) {
    return '还没有说$field。点按即可填写。';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field不是日期。请选择日期。';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field晚于今天。请选择今天或更早的日期。';
  }

  @override
  String stripProblemPast(String field) {
    return '$field必须晚于今天。';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field太长了，请缩短。';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field必须大于零。';
  }

  @override
  String stripProblemRange(String field) {
    return '$field超出可保存的范围，请检查。';
  }

  @override
  String get stripProblemMoodRange => '心情是 1 到 5 的整数。';

  @override
  String stripProblemUnit(String field) {
    return '$field的单位不匹配，请检查。';
  }

  @override
  String stripProblemChoose(String field) {
    return '请选择$field。';
  }

  @override
  String stripProblemNoSource(String field) {
    return '在你的话中没有找到$field，请检查。';
  }

  @override
  String get stripProblemPressureOrder => '低压值必须低于高压值。';

  @override
  String get stripAlreadySavedThatDay => '那天你已经保存过类似的记录。';

  @override
  String get storyFinanceRuleExists => '你已经有这条规则。不会新增内容。';

  @override
  String storyAssetThingExists(String name) {
    return '$name已经在你的物品中。保持不变；不会再建第二个。';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '1 年',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value 分钟';
  }

  @override
  String stripUnitHours(String value) {
    return '$value 小时';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 步',
      one: '1 步',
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
      other: '$countString 杯',
      one: '1 杯',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '$value/5';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value 次/分';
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
      other: '$countString 份',
      one: '1 份',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => '人物';

  @override
  String get stripEntityKindAccount => '账户';

  @override
  String get stripEntityKindPlace => '地点';

  @override
  String get stripEntityKindThing => '物品';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return '此订阅以 $currency 记录。不会用其他货币修改，也不会换算。';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name 已保存为另一种资产类型。不会更改类型；没有保存任何内容。';
  }

  @override
  String get stripCurrencyKept => '这条记录以另一种货币记录。不会用其他货币修改，也不会换算。';

  @override
  String get storyFinanceRuleNoMovements => '这里无法读取你的收支记录，所以这条规则没有预览。不会保存任何内容。';

  @override
  String get stripSourceBank => '你的银行对账单';

  @override
  String get stripSourceFile => '你导入的文件';

  @override
  String get searchWordOther => '其他';

  @override
  String get searchWordAssetStock => '股票';

  @override
  String get searchWordAssetCrypto => '加密货币';

  @override
  String get searchWordAssetGold => '黄金';

  @override
  String get searchWordAssetCash => '现金';

  @override
  String get searchWordBiweekly => '每两周';

  @override
  String get searchWordQuarterly => '每三个月';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
      one: '1年',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => '已暂停';

  @override
  String get searchWordStopped => '已放弃';

  @override
  String get searchWordCompleted => '已完成';

  @override
  String get searchWordStudy => '学习';

  @override
  String get meaningConsentTitle => '通过外部服务按含义搜索';

  @override
  String meaningConsentBody(String recipient, String country) {
    return '为了按含义而不只是按字词找到记录，LifeOS 会向$recipient（处理所在国家：$country）发送：搜索可以读取的记录和已保存记忆的文本（仅限你开启的领域）、你搜索的字词，以及代表你账户的一个代码（不是你的姓名或邮箱）。该服务把文本转换成数字并返回。在你于此处同意之前，不会发送任何内容。';
  }

  @override
  String get meaningConsentHealth =>
      '这些文本可能包含健康信息。同意即表示你明确同意这次传输。此同意独立于其他所有权限，拒绝不会改变其他任何设置。';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient只用这些文本生成数字，不作其他用途。它保存文本的时间不超过回答所需，并在你撤回同意后 30 天内删除为你的账户保存的全部内容。在这部手机上，数字只在应用运行时保留。';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return '你可以随时撤回同意。之后搜索只使用字词，这部手机上的数字会被删除，并会要求$recipient删除为你的账户保存的内容。';
  }

  @override
  String get meaningConsentOn => '已允许';

  @override
  String get meaningConsentOff => '未允许';

  @override
  String get meaningConsentGrant => '我同意';

  @override
  String get meaningConsentWithdraw => '撤回同意';

  @override
  String get meaningConsentFailed => '无法保存。你的选择保持不变。';

  @override
  String meaningConsentForgetPending(String recipient) {
    return '已撤回同意。$recipient尚未确认删除；每次打开此页面时，LifeOS 都会再次请求。';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '也给其他含有“$words”这些词的记录填入 $value 吗？';
  }

  @override
  String get correctionLearnOnce => '仅此一次';

  @override
  String get correctionLearnAlways => '始终';

  @override
  String get correctionLearnPreviewTitle => '在任何更改之前';

  @override
  String get correctionLearnPreviewSub =>
      '这些已保存的记录含有相同的词。取消勾选要保持原样的记录。每项更改都可以在历史中单独撤销。';

  @override
  String get correctionLearnPreviewNone => '没有其他已保存的记录会改变。此规则适用于你今后讲述的内容。';

  @override
  String correctionLearnNowNew(String from, String to) {
    return '当前：$from · 新值：$to';
  }

  @override
  String correctionLearnConflict(String value) {
    return '相同词语的规则已经填入 $value。请先撤回它。';
  }

  @override
  String get correctionLearnTakeBackOld => '撤回那条规则';

  @override
  String get correctionLearnApply => '保留规则';

  @override
  String correctionLearnKept(int changed, int left) {
    return '规则已保留。已更改：$changed · 保持原样：$left';
  }

  @override
  String get correctionLearnNotKept => '规则未保留。没有任何更改。';

  @override
  String get correctionRulesTitle => '从你的更正中学到的';

  @override
  String get correctionRulesEmpty => '还没有规则。更正之后你可以选择“始终”。';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”：$value';
  }

  @override
  String get correctionRulesWithdrawn => '已撤回';

  @override
  String get correctionRulesWithdraw => '撤回';

  @override
  String get correctionRulesWithdrawAsk => '撤回这条规则？今后它不会再更改任何内容。';

  @override
  String get correctionRulesWithdrawUndo => '撤回并撤销其更改';

  @override
  String get correctionRulesWithdrawKeep => '撤回，保留其更改';

  @override
  String get correctionRulesErase => '删除';

  @override
  String get correctionRulesEraseAsk => '从手机中删除这条规则？它更改过的内容保持原样。';

  @override
  String correctionRulesLeft(int count) {
    return '此后再次更改、保持原样的记录：$count';
  }

  @override
  String get correctionLearnWords => '此规则适用于含有以下全部词语的记录（点按某个词可将其排除）：';

  @override
  String get countryNameAT => '奥地利';

  @override
  String get countryNameBE => '比利时';

  @override
  String get countryNameBG => '保加利亚';

  @override
  String get countryNameHR => '克罗地亚';

  @override
  String get countryNameCY => '塞浦路斯';

  @override
  String get countryNameCZ => '捷克';

  @override
  String get countryNameDK => '丹麦';

  @override
  String get countryNameEE => '爱沙尼亚';

  @override
  String get countryNameFI => '芬兰';

  @override
  String get countryNameFR => '法国';

  @override
  String get countryNameDE => '德国';

  @override
  String get countryNameGR => '希腊';

  @override
  String get countryNameHU => '匈牙利';

  @override
  String get countryNameIE => '爱尔兰';

  @override
  String get countryNameIT => '意大利';

  @override
  String get countryNameLV => '拉脱维亚';

  @override
  String get countryNameLT => '立陶宛';

  @override
  String get countryNameLU => '卢森堡';

  @override
  String get countryNameMT => '马耳他';

  @override
  String get countryNameNL => '荷兰';

  @override
  String get countryNamePL => '波兰';

  @override
  String get countryNamePT => '葡萄牙';

  @override
  String get countryNameRO => '罗马尼亚';

  @override
  String get countryNameSK => '斯洛伐克';

  @override
  String get countryNameSI => '斯洛文尼亚';

  @override
  String get countryNameES => '西班牙';

  @override
  String get countryNameSE => '瑞典';

  @override
  String get countryNameUS => '美国';

  @override
  String get countryNameGB => '英国';

  @override
  String get countryNameBR => '巴西';

  @override
  String get countryNameJP => '日本';

  @override
  String get countryNameKR => '韩国';

  @override
  String get countryNameTR => '土耳其';

  @override
  String get healthReadTypes => '读取内容';

  @override
  String get healthTypeSleep => '睡眠';

  @override
  String get healthTypeWorkout => '锻炼';

  @override
  String get healthTypeSteps => '步数';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最近 $count 天',
      one: '最近 $count 天',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return '将读取：$what，$period。';
  }

  @override
  String get healthReadNothing => '请至少选择一种类型。';

  @override
  String get healthPausedNote => '已暂停：在你选择立即读取之前不会读取任何内容。';

  @override
  String get healthReadCancelled => '已取消读取。未保留任何内容。';

  @override
  String get healthForgetTitle => '忘记此来源？';

  @override
  String get healthForgetStays => '保留：你已保存的记录。';

  @override
  String get healthForgetGoes => '移除：连接、其标记、你对类型和时段的选择，以及此页面已读取但未保存的内容。';

  @override
  String get healthForgetSystem => '你在系统中授予的权限只能在系统设置中撤回。';

  @override
  String chatEntryFrom(String area) {
    return '来自$area';
  }

  @override
  String get chatEntryHide => '隐藏';

  @override
  String get chatEntryExampleHealth => '例如：睡了7小时，喝了2升水';

  @override
  String get chatEntryExampleFinance => '例如：午饭花了40';

  @override
  String get chatEntryExampleEducation => '例如：学了30分钟英语';

  @override
  String get chatEntryExampleLife => '例如：早上跑步了，周五给妈妈打电话';

  @override
  String get chatEntryExampleVehicle => '例如：今天在45,000公里时保养了车';

  @override
  String get rk1WroteDown => '我已记下';

  @override
  String get rk1Field => '恢复代码';

  @override
  String get rk1Check => '检查代码';

  @override
  String get rk1ShowAgain => '再次显示代码';

  @override
  String get rk1Hidden => 'LifeOS 在后台时，代码会被隐藏。';

  @override
  String get rk1NotWritten => '新代码未保存。请重试；在保存成功之前，请保留你之前的代码（如有）。';

  @override
  String get syncKeysRowTitle => '加密同步密钥';

  @override
  String get syncKeysRowSub => '恢复代码、你的手机、找回方法';

  @override
  String get syncKeysTitle => '加密同步';

  @override
  String get syncKeysSignedOut => '这台手机上未为此账户开启加密同步。';

  @override
  String get syncKeysStartRowSub => '这台手机上未开启。可在这里开始';

  @override
  String get syncKeysStartsWithCode =>
      '这台手机上未开启加密同步。创建恢复代码后，它会在这里自动开始。同步的数据会以加密形式离开这台手机。';

  @override
  String get syncKeysStartsWithPairing =>
      '这台手机上未开启加密同步。这台手机获得批准，或你的恢复代码打开你的数据后，它会在这里自动开始。';

  @override
  String get syncKeysSignInAgain => '为了你的安全，请重新登录你的账户，然后再试一次。';

  @override
  String get syncKeysFailed => '操作未成功。请检查网络连接后重试。';

  @override
  String get syncKeysTryAgain => '重试';

  @override
  String get syncKeysCancel => '取消';

  @override
  String get syncKeysCodeNoMatch => '此代码无法打开此账户的同步数据。请检查后重试。';

  @override
  String get syncKeysSignInNeeded => '在新手机上，你需要先登录此账户，然后输入代码。仅有代码是不够的。';

  @override
  String get syncKeysSignInApple =>
      '此账户没有密码：它通过 Apple 登录。在新手机上，你需要先用同一个 Apple 账户登录，然后输入代码。';

  @override
  String get syncKeysSignInGoogle =>
      '此账户没有密码：它通过 Google 登录。在新手机上，你需要先用同一个 Google 账户登录，然后输入代码。';

  @override
  String syncKeysStartedOver(String date) {
    return '你的加密同步已于 $date 重新开始。在此之前同步的内容，无法在之后设置的手机上打开。';
  }

  @override
  String get syncKeysOwed => '你的密钥已更改。请立即创建新的恢复代码，以便你随时都能找回你的数据。';

  @override
  String get syncKeysNoCode => '你还没有恢复代码。请立即创建一个，以便在新手机上打开你的数据。';

  @override
  String get syncKeysReady => '这台手机正在进行加密同步。只有你的手机，或你的恢复代码加上你的账户，才能打开你的数据。';

  @override
  String get syncKeysNewCode => '创建新的恢复代码';

  @override
  String get syncKeysAddPhone => '添加手机';

  @override
  String get syncKeysCodeSeen => '可能有人看到了我的代码';

  @override
  String get syncKeysRemoveOthers => '移除所有其他手机';

  @override
  String get syncKeysRemoveOthersBody =>
      '你的所有其他手机都会停止同步，并且无法读取你从现在起添加的内容。它们上面已有的内容会保留。你可能需要重新登录，之后你需要创建新的恢复代码。';

  @override
  String get syncKeysRemoveOthersYes => '移除';

  @override
  String get syncKeysOlderStays => '此步骤之前同步的内容，仍可在原本拥有这些内容的手机上打开，也可用你的新恢复代码打开。';

  @override
  String get syncKeysPairThis => '在我的另一台手机上批准这台手机';

  @override
  String get syncKeysEnterCode => '输入恢复代码';

  @override
  String get syncKeysEnterCodeBody => '输入你记下的恢复代码。在这台手机上保存任何内容之前，会先检查它。';

  @override
  String get syncKeysOpen => '打开我的数据';

  @override
  String get syncKeysOpened => '你的同步数据又可以在这台手机上打开了。';

  @override
  String get syncKeysOpenedOlder =>
      '你的代码打开了部分数据：你的密钥在此代码创建后发生了更改，打开的是那次更改之前同步的内容。其余部分，请在你的另一台手机上批准这台手机。如果没有这样的手机，请返回查看其他方法。';

  @override
  String get syncKeysTakeBack => '取回我的账户';

  @override
  String get syncKeysTakeBackBody =>
      '这台手机保存着重新开始之前的你的密钥。取回后，这些密钥会再次成为你账户的密钥。你的所有其他手机都会停止同步，直到你再次批准它们；重新开始之后设置的手机从那时起同步的内容，在这里无法打开。你可能需要重新登录，之后你需要创建新的恢复代码。';

  @override
  String get syncKeysTakeBackNo => '这台手机无法取回你的账户。请使用你之前同步过的另一台手机，或你的恢复代码。';

  @override
  String get syncKeysStartOver => '重新开始';

  @override
  String get syncKeysStartOverFirst =>
      '你还有恢复代码，或另一台存有你数据的手机吗？请先试试那个；它也许能打开你的数据，而无需重新开始。';

  @override
  String get syncKeysStartOverBody =>
      '如果你重新开始，到目前为止同步的所有内容都会保持锁定：无法在这台手机上打开，任何人都无法替你打开，我们也不能。这台手机上的数据会保留。你的其他手机会停止同步，直到你再次批准它们。';

  @override
  String get syncKeysStartOverAgree => '我明白，我之前同步的数据无法在这里打开。';

  @override
  String get syncKeysStartedOverDone => '同步已重新开始。请立即创建新的恢复代码。';

  @override
  String get syncKeysSetAside => '使用我账户的密钥';

  @override
  String get syncKeysSetAsideBody =>
      '这台手机的密钥会被放在一边，而不是删除。然后，请在你的另一台手机上批准这台手机，或输入你的恢复代码。';

  @override
  String get syncKeysPairWaiting =>
      '在一台已经同步的手机上，依次打开“设置”、“加密同步密钥”、“添加手机”。请保持此屏幕打开。';

  @override
  String get syncKeysPairCompare => '你的另一台手机现在显示了一个代码。只有当它与这里的代码相同时，才在那台手机上同意：';

  @override
  String get syncKeysPaired => '这台手机现在可以打开你的同步数据了。';

  @override
  String get syncKeysAddWaiting => '正在等待新手机。请保持此屏幕打开。';

  @override
  String get syncKeysAddNone => '目前没有手机发出请求。请在新手机上登录，然后选择“在我的另一台手机上批准这台手机”。';

  @override
  String get syncKeysAddWho => '以下手机请求打开你的同步数据。只有当你刚刚在自己手中的手机上亲自发出请求时，才选择其中一台：';

  @override
  String get syncKeysLookAgain => '重新查看';

  @override
  String get syncKeysSameCode => '代码相同，添加这台手机';

  @override
  String get syncKeysNotSame => '代码不同';

  @override
  String get syncKeysAdded => '新手机已添加。从现在起它会同步。';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '“$device”请求打开你的同步数据。只有当你刚刚在自己手中的手机上亲自发出请求，并且它显示相同的代码时，才同意：$code';
  }

  @override
  String get syncKeysNotYouPassword => '如果不是你本人，请更改密码，并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouApple =>
      '如果不是你本人，请保护你的 Apple 账户（例如在那里设置新密码），并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouGoogle =>
      '如果不是你本人，请保护你的 Google 账户（例如在那里设置新密码），并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysNotYouOther => '如果不是你本人，请保护你的登录方式，并且不要批准任何你不认识的手机。';

  @override
  String get syncKeysStartOverNotNeeded => '这台手机已经可以打开你的同步数据。无需重新开始。';

  @override
  String get syncKeysStartOverNothing => '目前还没有可以重新开始的加密同步。';

  @override
  String get syncKeysStartOverRaced => '另一台手机在同一时刻更改了你的密钥。这里没有做任何更改。请返回并重新查看。';

  @override
  String get syncKeysStartOverOlderBody =>
      '这台手机仍能打开它在使用期间同步的内容。如果你重新开始，在这台手机停止同步之后你的其他手机同步的内容将保持锁定：无法在这台手机上打开，任何人都无法替你打开，我们也不能。你的其他手机会停止同步，直到你再次批准它们。';

  @override
  String get syncKeysStartOverOlderAgree => '我明白，我的其他手机之后同步的数据无法在这里打开。';

  @override
  String get syncKeysPairDiffer => '如果代码不同，请不要在另一台手机上批准任何内容，并在这里从头再来。';

  @override
  String get syncKeysStartAgain => '从头再来';

  @override
  String get syncKeysNotSameNext => '请在新手机上点按“从头再来”，然后在这里再次选择它。';

  @override
  String get syncKeysChanged => '在此期间，你的账户或这台手机发生了变化。请先重新查看，再试一次。';

  @override
  String get searchClearTooltip => '清除搜索';

  @override
  String get zReportPhotoRemove => '移除照片';

  @override
  String get healthReadNoneHere => '这部手机无法提供这些健康类型中的任何一种。';

  @override
  String get startSimpleIntro => '先在聊天中讲讲你的一天。你使用得越多，这里显示的内容就越多。';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 个领域，使用后会显示在这里',
      one: '还有 1 个领域，使用后会显示在这里',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => '显示完整的开始界面';

  @override
  String get startShowSimple => '使用更简单的开始界面';

  @override
  String get correctionValueGone => '已不存在的记录';

  @override
  String get ritualTitleMorning => '你的早晨';

  @override
  String get ritualTitleEvening => '你的晚上';

  @override
  String get ritualCardStart => '几个简短的问题，你使用的每个领域一个。';

  @override
  String get ritualCardContinue => '从上次停下的地方继续。';

  @override
  String get ritualQuestionSleep => '睡得怎么样？';

  @override
  String get ritualQuestionIntention => '今天对你来说最重要的是什么？';

  @override
  String get ritualQuestionMood => '今晚感觉怎么样？';

  @override
  String get ritualQuestionSpend => '有花钱或付款吗？';

  @override
  String get ritualQuestionLearn => '有学到或想学的东西吗？';

  @override
  String get ritualQuestionDone => '今天完成了什么？';

  @override
  String get ritualQuestionVehicle => '关于你的车辆有什么吗，比如加油或保养？';

  @override
  String get ritualQuestionOpen => '有什么想记下来的吗？';

  @override
  String ritualStep(int current, int total) {
    return '第 $current 题，共 $total 题';
  }

  @override
  String get ritualAnswerHint => '你的回答';

  @override
  String get ritualSend => '发送';

  @override
  String get ritualSkip => '跳过';

  @override
  String get ritualNotToday => '今天不了';

  @override
  String get ritualDoneMorning => '今天早上就到这里。';

  @override
  String get ritualDoneEvening => '今天晚上就到这里。';

  @override
  String get ritualNothingTaken => '这里没有要保存的内容。你随时可以在聊天中说。';

  @override
  String get ritualSettled => '现在没有别的要问了。';

  @override
  String get ritualSkipped => '好的，下次见。';

  @override
  String get ritualIsOff => '早晚问题已关闭。';

  @override
  String get ritualEnded => '这次问答已开启一段时间，不再接收回答。';

  @override
  String get ritualOtherAccount => '现在登录的是另一个账户，因此这里不会保存任何内容。';

  @override
  String ritualDayNote(String day) {
    return '这些回答会记到 $day。';
  }

  @override
  String get ritualTurnOff => '关闭';

  @override
  String get ritualTurnOn => '开启';

  @override
  String get ritualOffSaid => '早晚问题已关闭。你可以在设置中重新开启。';

  @override
  String get ritualChoiceNotKept => '无法保存这个选择。请重试。';

  @override
  String get ritualBackToToday => '返回今天';

  @override
  String get ritualSettingsTitle => '早晚问题';

  @override
  String get ritualSettingsSub => '早上和晚上在今天页面上的几个简短问题。随时都可以跳过。';

  @override
  String get settingsNoticesTitle => '通知';

  @override
  String get settingsNoticesSub =>
      '你设置的提醒会准时送达。LifeOS 主动发送的通知每周最多三次，夜间不会发送。关闭后不会收到任何通知。';

  @override
  String get settingsNoticesBlocked => '你的手机不允许 LifeOS 发送通知。你可以在手机设置中更改。';

  @override
  String get startShowRiver => '显示一日之河';

  @override
  String get healthNeedsSignIn => '请先登录。健康数据的权限属于你的账户；没有账户时，不会询问，也不会读取任何内容。';

  @override
  String healthNeedsPermission(String source) {
    return '请先在 LifeOS 中允许使用健康数据。之后 $source 会询问可以读取哪些内容。';
  }

  @override
  String healthStoreNotHere(String source) {
    return '$source 无法在这部手机上使用。你仍然可以把睡眠和锻炼告诉 LifeOS。';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source 未安装或需要更新。请先完成，然后重试。';
  }

  @override
  String get healthStoreGet => '打开应用商店';

  @override
  String healthSheetFailed(String source) {
    return '$source 的权限页面没有打开。没有读取任何内容。';
  }

  @override
  String get importPickerFailed => '无法打开文件窗口或该文件。没有更改任何内容。请重试或选择其他文件。';

  @override
  String get confirmSwitchTitle => '保存前询问';

  @override
  String get confirmSwitchSub =>
      '关闭后，你在聊天中写下的明确的新支出会立即保存，标记为“已保存，未询问”，并且可以撤销。其他内容仍会询问。';

  @override
  String get confirmSwitchCardOff => '明确的支出直接保存，不询问';

  @override
  String get confirmSwitchCardOn => '保存前重新询问';

  @override
  String get confirmSwitchSaidOff =>
      '从现在起，明确的新支出会直接保存，不再询问。你可以撤销，其他内容仍会询问。要改回来，请写“保存前询问”。';

  @override
  String get confirmSwitchSaidOn => '保存前会先询问。';

  @override
  String get openChoiceTitle => '有一项选择待定';

  @override
  String openChoiceLastCommon(String value) {
    return '上一个共同的值：$value';
  }

  @override
  String get openChoiceNoCommon => '还没有共同的值';

  @override
  String get openChoiceKeepBoth => '两个都保留';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录有待选择；总计使用上一个共同的值';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0 条记录未计入总计：没有共同的值';
  }

  @override
  String get recordFieldDirection => '方向';

  @override
  String get recordFieldTxType => '交易类型';

  @override
  String get recordFieldAvgPrice => '平均价格';

  @override
  String get recordFieldOdometerKm => '里程表（公里）';

  @override
  String get recordFieldEnergyKwh => '电量（千瓦时）';

  @override
  String get recordFieldSets => '组数';

  @override
  String get recordFieldReps => '次数';

  @override
  String get recordFieldAvgHeartRate => '平均心率';

  @override
  String get recordFieldMaxHeartRate => '最高心率';

  @override
  String get recordFieldHrZoneMinutes => '心率区间分钟数';

  @override
  String get recordFieldDistanceKm => '距离（公里）';

  @override
  String get recordFieldZoneMinutes => '区间分钟数';

  @override
  String get recordFieldSodiumMg => '钠（毫克）';

  @override
  String get recordFieldPotassiumMg => '钾（毫克）';

  @override
  String get recordFieldMagnesiumMg => '镁（毫克）';

  @override
  String get recordFieldOmega3G => '欧米伽-3（克）';

  @override
  String get recordFieldIronMg => '铁（毫克）';

  @override
  String get recordFieldVitB12Mcg => '维生素 B12（微克）';

  @override
  String get recordFieldVitDIu => '维生素 D（国际单位）';

  @override
  String get recordFieldZincMg => '锌（毫克）';

  @override
  String get recordFieldGlycemicLoad => '血糖负荷';

  @override
  String get recordFieldPortionGrams => '份量（克）';

  @override
  String get recordFieldLeftArmCm => '左臂（厘米）';

  @override
  String get recordFieldRightArmCm => '右臂（厘米）';

  @override
  String get recordFieldLeftThighCm => '左大腿（厘米）';

  @override
  String get recordFieldRightThighCm => '右大腿（厘米）';

  @override
  String get recordFieldLeftCalfCm => '左小腿（厘米）';

  @override
  String get recordFieldRightCalfCm => '右小腿（厘米）';

  @override
  String get recordFieldShouldersCm => '肩部（厘米）';

  @override
  String get recordFieldLabName => '化验机构';

  @override
  String get recordFieldBurnoutScore => '倦怠评分';

  @override
  String get recordFieldMentalClarity => '思维清晰度';

  @override
  String get recordFieldDeepWorkHours => '深度工作（小时）';

  @override
  String get recordFieldBreathworkMinutes => '呼吸练习（分钟）';

  @override
  String get recordFieldIntakeTiming => '服用时机';

  @override
  String get recordFieldScheduledTimes => '计划时间（多个）';

  @override
  String get recordFieldIsCyclic => '按周期服用';

  @override
  String get recordFieldCycleDaysOn => '服用天数';

  @override
  String get recordFieldCycleDaysOff => '停用天数';

  @override
  String get recordFieldScheduledTime => '计划时间';

  @override
  String get recordFieldIsTaken => '已服用';

  @override
  String get recordFieldCompletedDaysJson => '已完成的天数';

  @override
  String get recordFieldScore => '分数';
}
