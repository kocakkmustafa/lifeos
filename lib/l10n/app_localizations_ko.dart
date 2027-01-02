// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => '개인정보 알림';

  @override
  String get pendingWithdrawalBannerClosed => '안전을 위해 일부 권한이 꺼졌어요.';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      '일부 권한 끄기를 완료하지 못해 재시도를 멈췄어요.';

  @override
  String get pendingWithdrawalBannerOk => '확인';

  @override
  String get pendingWithdrawalBannerReopen => '권한 다시 켜기';

  @override
  String get bloodCatalogRangeTitle => '이 범위에 관하여';

  @override
  String get bloodCatalogRangeBody =>
      '이 범위는 카탈로그에 제시된 범위이며, 본인의 검사 결과지에 나온 범위가 아닙니다. 결과지의 단위와 참고 범위를 확인하세요.';

  @override
  String get bloodCatalogReviewTitle => '검사 결과 확인';

  @override
  String get bloodCatalogReviewBody =>
      '값이 이 범위 안이나 밖에 있다는 사실만으로 질환을 진단하거나 배제할 수는 없습니다. 자격을 갖춘 의료진과 결과를 상의하세요.';

  @override
  String get bloodCatalogUrgentNotice =>
      '이 화면은 응급 상황을 판단하지 않습니다. 긴급한 증상이 있으면 즉시 응급 진료를 받으세요.';

  @override
  String get lifeGratitudeGuidance => '빈칸으로 두어도 됩니다. 준비되면 저장하세요.';

  @override
  String get lifeBreathingGuidance =>
      '호흡 리듬을 선택하고 타이머에 맞춰 따라 하세요. 언제든 일시 정지할 수 있습니다.';

  @override
  String get settingsMentorSampleLabel => '말투 예시';

  @override
  String get settingsMentorCalmSample1 => '오늘 감당할 수 있는 작은 한 걸음을 골라 보세요.';

  @override
  String get settingsMentorCalmSample2 => '계획을 포기하지 않고도 조정할 수 있어요.';

  @override
  String get settingsMentorToughSample1 => '다음에 할 행동을 정하고 언제 실행할지 결정하세요.';

  @override
  String get settingsMentorToughSample2 => '계획을 구체화하세요. 무엇을, 언제, 어디서 할 건가요?';

  @override
  String get settingsMentorStoicSample1 => '오늘 영향을 줄 수 있는 일에 집중하세요.';

  @override
  String get settingsMentorStoicSample2 => '스스로 통제할 수 있는 다음 단계로 돌아오세요.';

  @override
  String get settingsMemoryCategoryEmpty => '이 카테고리에 저장된 메모가 아직 없습니다.';

  @override
  String get settingsMemoryEmpty => '저장된 메모가 아직 없습니다. 기억해 둘 취향이나 정보를 위에 추가하세요.';

  @override
  String get settingsMemoryExamples => '예: ‘아침 운동을 선호해요’, ‘조용한 방에서 공부가 잘돼요’.';

  @override
  String settingsMemoryAddedOn(String date) {
    return '추가일: $date';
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
    return '수면 지표 — 계산 방법\n\n1) 침대에 머문 시간(TIB)\n   = 기상 시각 − 취침 시각\n   = $wakeTime − $bedTime\n   = $tibMinutes분  ($tibHours시간)\n\n2) 총 수면 시간(TST)\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes분  ($tstHours시간)\n\n3) 수면 효율(SE%)\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\n용어\n  SOL  = 수면 잠복기(잠드는 데 걸린 시간)\n  WASO = 수면 시작 후 각성 시간(밤중에 깨어 있던 시간)\n\n참고: Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — 하루를 시작할 때 해 보세요';

  @override
  String get routinesSuggestMindRationale => '아침 일정에 맞는 조용한 시간을 찾아보세요.';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — 취침 한 시간 전';

  @override
  String get routinesSuggestSleepRationale => '자신에게 맞는 일정한 취침 전 시간을 정하세요.';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — 늦은 오후';

  @override
  String get routinesSuggestMovementRationale => '이 시간에 시도해 보고 일정에 맞게 조정하세요.';

  @override
  String get routinesSuggestNutritionHeadline => '08:00 — 아침 식사와 함께';

  @override
  String get routinesSuggestNutritionRationale => '아침 식사를 루틴을 떠올리는 계기로 삼으세요.';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — 아침 집중 시간';

  @override
  String get routinesSuggestFocusRationale => '하루 일정에 맞는 집중 시간을 확보하세요.';

  @override
  String get rutinStringsRoutinesTitle => '내 루틴';

  @override
  String get rutinStringsRoutineScreenTitle => '루틴';

  @override
  String get rutinStringsRoutinesTodayLabel => '오늘';

  @override
  String get rutinStringsRoutinesTodayCaption => '개 루틴 완료';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => '오늘 할 루틴이 없어요';

  @override
  String get rutinStringsRoutineDoneToday => '오늘 완료';

  @override
  String get rutinStringsRoutineWaitingToday => '오늘 대기 중';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '최근 7일 $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => '오늘 완료하기';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '$name 오늘 완료하기';
  }

  @override
  String get rutinStringsRoutineMarkedDone => '완료했어요';

  @override
  String get rutinStringsRoutinesInsightsLink => '루틴 인사이트';

  @override
  String get rutinStringsRoutinesEmptyTitle => '아직 루틴이 없어요';

  @override
  String get rutinStringsRoutinesEmptyBody => '저장된 루틴이 없어요. 루틴이 생기면 여기에 표시돼요.';

  @override
  String get rutinStringsRoutinesCountSuffix => '개 루틴';

  @override
  String get rutinStringsInsightsTitle => '루틴 인사이트';

  @override
  String get rutinStringsInsightsConsistency => '꾸준함';

  @override
  String get rutinStringsInsightsConsistencyCaption => '최근 30일, 루틴별 평균';

  @override
  String get rutinStringsInsightsStatActive => '활성 루틴';

  @override
  String get rutinStringsInsightsStatLast30 => '최근 30일';

  @override
  String get rutinStringsInsightsStatTotal => '합계';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '최근 30일 동안 가장 많이 완료한 루틴: $name ($_temp0일).';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return '가장 잘 해낸 요일: $day.';
  }

  @override
  String get rutinStringsInsightsModulesTitle => '분야별';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '완료 $_temp0회 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => '건강 데이터';

  @override
  String get rutinStringsRoutineStreakCaption => '일 연속';

  @override
  String get rutinStringsRoutineLongest => '최장';

  @override
  String get rutinStringsRoutineStrength => '습관 강도';

  @override
  String get rutinStringsRoutineLast30 => '최근 30일';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n일';
  }

  @override
  String get rutinStringsRoutineFreezeNote => '유예일을 사용해서 연속 기록이 이어지고 있어요.';

  @override
  String get rutinStringsRoutineTodayTitle => '오늘';

  @override
  String get rutinStringsRoutineDetailsTitle => '상세';

  @override
  String get rutinStringsRoutineKvArea => '분야';

  @override
  String get rutinStringsRoutineKvFrequency => '빈도';

  @override
  String get rutinStringsRoutineKvStreakType => '연속 기록 유형';

  @override
  String get rutinStringsRoutineKvCritical => '중요';

  @override
  String get rutinStringsRoutineKvReminder => '알림';

  @override
  String get rutinStringsRoutineKvTracking => '추적';

  @override
  String get rutinStringsRoutineKvIdentity => '정체성 문장';

  @override
  String get rutinStringsRoutineKvTemplate => '템플릿 출처';

  @override
  String get rutinStringsRoutineYes => '예';

  @override
  String get rutinStringsHeatmapTitle => '최근 12주';

  @override
  String get rutinStringsHeatmapLegendDone => '완료';

  @override
  String get rutinStringsHeatmapLegendSkipped => '건너뜀';

  @override
  String get rutinStringsHeatmapLegendNone => '기록 없음';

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
    return '최근 12주: $_temp0일 완료, $_temp1일 건너뜀.';
  }

  @override
  String get rutinStringsHeatmapStateDone => '완료';

  @override
  String get rutinStringsHeatmapStateSkipped => '건너뜀';

  @override
  String get rutinStringsHeatmapStateNone => '기록 없음';

  @override
  String get rutinStringsWeeklyTitle => '주간 완료';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return '주별 완료 일수: $list';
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
    return '12주 동안 총 $_temp0일 완료. 가장 많이 한 주: $_temp1일.';
  }

  @override
  String get rutinStringsWeeklyEmpty => '이 기간에 완료한 날이 없어요.';

  @override
  String get rutinStringsRoutineNotesTitle => '메모';

  @override
  String get routinesSuggestFinanceWeeklyHeadline => '일요일 20:00 — 주간 점검';

  @override
  String get routinesSuggestFinanceWeeklyRationale => '매주 재정을 돌아볼 시간을 마련하세요.';

  @override
  String get routinesSuggestHealthFallbackHeadline => '07:30에 해 보세요';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      '하루 일정에 맞는 규칙적인 시간을 정하세요.';

  @override
  String get routinesSuggestFinanceFallbackHeadline => '주간 점검을 고려해 보세요';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      '주간 일정으로 시작하고 필요에 따라 조정하세요.';

  @override
  String get routinesSuggestEducationFallbackHeadline => '09:00 — 아침 집중 시간대';

  @override
  String get routinesSuggestEducationFallbackRationale => '일정에 맞는 공부 시간을 정하세요.';

  @override
  String get financeMerchantLabel => '가맹점';

  @override
  String get lifeJournalTemplatesSub => '감사 일기, 스토아식 일기, 모닝 페이지';

  @override
  String get brainInsightsRecordedData => '기록된 데이터';

  @override
  String get nightThemeSystem => '시스템 설정';

  @override
  String get nightThemeLight => '라이트';

  @override
  String get nightThemeDark => '다크';

  @override
  String get nightThemeHelp => '시스템 설정을 선택하면 기기의 화면 모드를 따릅니다.';

  @override
  String get ageGateTitle => '시작하기 전에';

  @override
  String get ageGateIntro =>
      '태어난 연도와 월을 알려 주세요. 이 확인의 결과만 보관하며, 생년월일은 절대 저장하지 않습니다.';

  @override
  String get ageGateYearLabel => '출생 연도';

  @override
  String get ageGateMonthLabel => '출생 월';

  @override
  String get ageGateContinue => '계속';

  @override
  String get ageGateLockedTitle => '지금은 LifeOS를 이용하실 수 없습니다';

  @override
  String get ageGateLockedBody =>
      '솔직하게 알려 주셔서 감사합니다. LifeOS는 성인을 위한 앱이라 앱을 열어 드릴 수 없습니다. 이 기기의 데이터는 하나도 삭제되지 않았으며, 언제든 데이터를 내보낼 수 있습니다.';

  @override
  String get ageGateExportData => '내 데이터 내보내기';

  @override
  String get health => '건강';

  @override
  String get finance => '재정';

  @override
  String get education => '학습';

  @override
  String get life => '생활';

  @override
  String get profile => '프로필';

  @override
  String get steps => '걸음 수';

  @override
  String get sleep => '수면';

  @override
  String get heartRate => '심박수';

  @override
  String get weight => '체중';

  @override
  String get budget => '예산';

  @override
  String get goals => '목표';

  @override
  String get journal => '일기';

  @override
  String get vehicle => '차량';

  @override
  String get today => '오늘';

  @override
  String get save => '저장';

  @override
  String get cancel => '취소';

  @override
  String get delete => '삭제';

  @override
  String get edit => '수정';

  @override
  String get add => '추가';

  @override
  String get search => '검색';

  @override
  String get loading => '불러오는 중...';

  @override
  String get error => '오류';

  @override
  String get success => '완료';

  @override
  String get retry => '다시 시도';

  @override
  String get version => '버전';

  @override
  String get calories => '칼로리';

  @override
  String get protein => '단백질';

  @override
  String get carbs => '탄수화물';

  @override
  String get fat => '지방';

  @override
  String get fiber => '식이섬유';

  @override
  String get water => '물';

  @override
  String get medicalDisclaimerTitle => '의료 관련 면책 안내';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS는 개인 건강 지표를 기록하도록 돕는 도구입니다. 진단, 치료 또는 의학적 조언을 제공하기 위한 앱이 아닙니다. 앱의 데이터와 분석은 자격을 갖춘 의료 전문가를 대신할 수 없습니다.\n\nLifeOS 데이터만으로 건강에 관한 결정을 내리지 마세요. 약물이나 치료를 변경하거나 새로운 관리 방법을 시작하기 전에 면허를 가진 의료진과 상담하세요.\n\n응급 상황에서는 즉시 해당 지역의 응급 전화번호로 연락하세요.\n\nLifeOS를 사용하면 이 면책 안내에 동의한 것으로 간주됩니다.';

  @override
  String get medicalDisclaimerAcceptCheckbox => '이 면책 안내를 읽었으며 동의합니다';

  @override
  String get medicalDisclaimerAcceptButton => '계속';

  @override
  String get medicalDisclaimerCloseButton => '닫기';

  @override
  String get close => '닫기';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get restoreCompleted =>
      '복원을 요청했습니다. 구매 확인이 완료되면 이용 권한이 표시됩니다. 변경 사항이 없으면 스토어에서 사용한 계정을 확인하세요.';

  @override
  String get subscriptionActivated => '구독이 활성화되었습니다.';

  @override
  String get addVehicle => '차량 추가';

  @override
  String get invalidNumber => '올바른 숫자를 입력하세요';

  @override
  String get biologicalAge => '생물학적 나이';

  @override
  String get brainTopBarLabel => '브레인';

  @override
  String get brainCrossPatternsHero => '서로 연결된 패턴.';

  @override
  String get appFailureDetailsLabel => '세부 정보';

  @override
  String get brainAskSectionLabel => '브레인에 질문하기';

  @override
  String get brainAskHelper =>
      '자신의 생활 데이터를 바탕으로 질문해 보세요. 예: ‘잠을 가장 잘 잔 날에는 무엇을 하나요?’';

  @override
  String get brainAskThinking => '브레인이 생각하고 있어요…';

  @override
  String get brainAskButton => '브레인에 질문하기';

  @override
  String get brainDisclaimerShort => '제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainInsightsEmpty =>
      '아직 패턴이 없습니다. 분석하려면 같은 날의 기분과 수면처럼 최소 14일간 겹치는 데이터가 필요합니다. 데이터가 충분해도 패턴이 반드시 발견되는 것은 아닙니다.';

  @override
  String get brainInsightsEmptyCta => '템플릿으로 시작하기';

  @override
  String get brainInsightActionCta => '루틴으로 만들기';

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
    return '$_temp0개의 관계를 찾았어요. 그중 $_temp1개는 강한 신호예요. 어떤 것을 살펴볼까요?';
  }

  @override
  String brainFilterAll(Object count) {
    return '전체 · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return '강함 · $count';
  }

  @override
  String get brainNoStrongInFilter => '이 필터에는 강한 패턴이 없습니다.';

  @override
  String get brainCorrelationFootnote =>
      '패턴은 상관관계입니다. 강도 ≥ 0.85: 강함 · 0.60–0.85: 가능성 있음 · 공통 기록 최소 14일. 인과관계를 뜻하지 않으며, 함께 움직이는 신호입니다.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '‘$a’가 높아지면 ‘$b’도 높아지는 경향이 있습니다.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '‘$a’가 높아지면 ‘$b’는 낮아지는 경향이 있습니다.';
  }

  @override
  String get brainVerdictStrong => '강함';

  @override
  String get brainVerdictCandidate => '가능성 있음';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '공통 기록 $_temp0일을 기준으로 측정했습니다(r = $r).';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return '기간: $start – $end';
  }

  @override
  String get brainInsightNotCausation =>
      '인과관계가 아닌 상관관계입니다. 살펴볼 만한 신호이며 진단은 아닙니다.';

  @override
  String get brainInsightConfHigh => '신뢰도 높음';

  @override
  String get brainInsightConfMedium => '신뢰도 보통';

  @override
  String get brainInsightConfLow => '신뢰도 낮음';

  @override
  String get brainInsightConfUncertain => '불확실';

  @override
  String get periodSummaryTitle => '기간 요약';

  @override
  String get periodSummaryComputedNote => '내 기록을 바탕으로 이 기기에서 계산했어요.';

  @override
  String get periodSummaryWeek => '이번 주';

  @override
  String get periodSummaryMonth => '이번 달';

  @override
  String get periodSummaryWeekSoFar => '이번 주 지금까지를 지난주 같은 기간과 비교했어요.';

  @override
  String get periodSummaryMonthSoFar => '이번 달 지금까지를 지난달 같은 기간과 비교했어요.';

  @override
  String get periodSummaryEmpty => '이 기간에는 이 분야에 아직 기록이 없어요.';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count건',
      one: '기록 1건',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 동안',
      one: '1일 동안',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return '평균 $mean (최저 $min, 최고 $max)';
  }

  @override
  String periodSummarySingleValue(String value) {
    return '값 하나: $value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '‘없었음’으로 표시된 기록 $count건을 0으로 계산',
      one: '‘없었음’으로 표시된 기록 1건을 0으로 계산',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => '이 기간에는 기록이 없어요';

  @override
  String periodSummaryPrevious(String records) {
    return '이전 기간: $records';
  }

  @override
  String get periodSummaryNoPrevious => '이전 기간에 기록이 없어서 비교하지 않았어요.';

  @override
  String periodSummaryMeanChange(String delta) {
    return '평균 차이: $delta';
  }

  @override
  String get periodSummaryMeanSame => '평균 변화 없음';

  @override
  String get periodSummaryMeanTooLittle => '평균을 비교하기에는 값이 너무 적어요.';

  @override
  String get periodSummaryMeanNotComparable => '평균을 비교할 수 없었어요.';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count건',
      one: '기록 1건',
    );
    return '출처: $_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count건이 더 있지만 표시하지 않았어요',
      one: '기록 1건이 더 있지만 표시하지 않았어요',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => '없었음';

  @override
  String get periodSummaryHiddenNote => '기억 설정에서 카테고리가 꺼져 있는 분야는 여기에 표시되지 않아요.';

  @override
  String get periodSummaryNearZero => '거의 0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0일치 데이터';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '데이터 부족($_temp0일) — 관계를 주장하지 않습니다';
  }

  @override
  String get brainInsightConfNotCausationShort => '원인이 아니라 관계입니다';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return '\"$a\"이(가) 높았던 다음 날에는 \"$b\"도 높은 경향이 있습니다.';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return '\"$a\"이(가) 높았던 다음 날에는 \"$b\"이(가) 낮은 경향이 있습니다.';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r의 95% 범위: $low ~ $high.';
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
    return '\"$a\"이(가) 높은 날(n=$highDays): \"$b\" 평균 $highMean · 낮은 날(n=$lowDays): $lowMean.';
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
    return '\"$a\"이(가) 높은 날의 다음 날(n=$highDays): \"$b\" 평균 $highMean · 낮은 날의 다음 날(n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '\"$a\"이(가) 높았던 날의 $_temp0일 후에는 \"$b\"도 높은 경향이 있습니다.';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '\"$a\"이(가) 높았던 날의 $_temp0일 후에는 \"$b\"이(가) 낮은 경향이 있습니다.';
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
    return '\"$a\"이(가) 높은 날의 $_temp0일 후(n=$highDays): \"$b\" 평균 $highMean · 낮은 날의 $days일 후(n=$lowDays): $lowMean.';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '\"$a\" × \"$b\": 아직 공통 기록일이 부족합니다 — 더 필요한 일수: $days.';
  }

  @override
  String get appLockTitle => 'LifeOS가 잠겨 있습니다';

  @override
  String get appLockSubtitle => '계속하려면 잠금을 해제하세요.';

  @override
  String get appLockUnlock => '잠금 해제';

  @override
  String get appLockReason => '데이터를 보려면 LifeOS 잠금을 해제하세요';

  @override
  String get appLockUnavailable =>
      '앱 잠금을 사용하려면 Face ID, Touch ID, 지문 또는 기기 암호를 설정하세요.';

  @override
  String get appLockSettingTitle => '앱 잠금';

  @override
  String get appLockSettingSub => 'LifeOS를 열 때 Face ID, 지문 또는 기기 암호를 요청합니다.';

  @override
  String get brainStreakForgivenessNote =>
      '하루를 건너뛰어도 습관이 무너지지는 않아요. 연구에 따르면 한 번 빠지는 것이 그동안의 노력을 되돌리지는 않아요. 멈춘 곳에서 다시 시작하세요.';

  @override
  String get reengageChannelName => '부드러운 안부 알림';

  @override
  String get reengageChannelDesc =>
      '디지털 트윈이 배운 내용을 돌아보도록 가끔 다정하게 초대합니다. 재촉하지 않습니다.';

  @override
  String get earlyWindowTitle => '둘째 주 — 가장 까다로운 고비';

  @override
  String get earlyWindowBody =>
      '습관이 자리 잡는 데에는 평균 약 66일이 걸리며, 2–3주 차에 가장 많이 흐트러져요. 하루를 놓쳐도 이전 노력이 사라지지 않아요. 작게 계속하는 것으로 충분해요.';

  @override
  String get reengageTitle => '조용한 한 주였어도 괜찮아요';

  @override
  String get reengageBody =>
      '디지털 트윈이 나에 대해 배운 내용을 살펴보는 데 2분이면 충분해요. 새로 기록하지 않아도 돼요.';

  @override
  String get routinesTodayCompleteAction => '완료';

  @override
  String get routinesSkipToday => '오늘은 의도적으로 건너뛰기';

  @override
  String get routinesSkipTodaySub =>
      '연속 기록이나 습관 강도가 줄지 않아요. 빠뜨린 것이 아니라 선택한 거예요.';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '오늘 $name을(를) 건너뛰었습니다. 연속 기록은 유지됩니다.';
  }

  @override
  String get todayFreshStartKicker => '새로운 시작';

  @override
  String get todayFreshStartWeek => '새로운 한 주예요. 작은 일을 시작하기 좋은 때예요.';

  @override
  String get todayFreshStartMonth => '새로운 달이에요. 작은 일을 시작하기 좋은 때예요.';

  @override
  String get todayFreshStartCta => '프로그램 둘러보기';

  @override
  String get todayFreshStartDismiss => '오늘은 안 할게요';

  @override
  String get routinesStrengthLabel => '습관 강도';

  @override
  String get routinesStrengthHint =>
      '최근 기록일수록 더 크게 반영됩니다. 하루를 놓치면 조금 낮아지지만 초기화되지는 않습니다.';

  @override
  String get settingsRowYourDataTitle => '내 데이터 알아보기';

  @override
  String get settingsRowYourDataSub => '저장 위치, AI에 전달되는 내용, 동기화 범위';

  @override
  String get yourDataTitle => '내 데이터';

  @override
  String get yourDataHero => '기기에 기록. 수동 입력은 오프라인에서도 작동합니다.';

  @override
  String get yourDataWhereTitle => '데이터 저장 위치';

  @override
  String get yourDataWhereBody =>
      'LifeOS는 이 기기에 기록을 보관합니다. 클라우드 동기화를 켜면 지원되는 측정 기록이 계정으로도 전송됩니다. 저장 보호 수준은 플랫폼과 저장 방식에 따라 다릅니다.';

  @override
  String get yourDataAiTitle => 'AI에 전달되는 내용';

  @override
  String get yourDataAiBody =>
      '온라인 AI에는 요청마다 별도의 승인 화면에 표시된 텍스트만 전달되며, 필요한 경우 현지 기준 날짜가 포함됩니다. 승인 화면에는 제공업체와 모델이 표시됩니다. 저장된 기록, 사진, 음성은 자동으로 첨부되지 않습니다. 수동 기록은 AI 없이 오프라인에서도 사용할 수 있습니다.';

  @override
  String get yourDataSyncTitle => '동기화를 켰을 때만 전송되는 내용';

  @override
  String get yourDataSyncBody =>
      '클라우드 동기화는 로그인한 계정에서 직접 켜기 전까지 꺼져 있습니다. 지원되는 측정과 기록이 동기화되며, 모든 영역의 완전한 백업은 아닙니다. 동기화나 외부 데이터 출처를 사용하기 전에 개인정보 안내를 확인하세요.';

  @override
  String get yourDataProofTitle => '직접 확인하기';

  @override
  String get yourDataProofBody =>
      '수동 기록과 사용 가능한 기기 내 분석은 오프라인에서도 작동합니다. 선택 사항인 온라인 AI에는 인터넷 연결, 이용 가능한 서비스, 요청마다 정확한 텍스트에 대한 승인이 필요합니다. 클라우드 동기화는 별도의 선택 사항이며, AI를 이용할 수 없어도 수동 입력은 계속할 수 있습니다.';

  @override
  String get yourDataYoursTitle => '직접 가져갈 수 있는 내 데이터';

  @override
  String get yourDataBackupCta => '데이터 백업';

  @override
  String get yourDataPolicyCta => '개인정보 처리방침';

  @override
  String get todayCaptureHint => '입력해 보세요: ‘커피 45, 물 500, 8시간 수면’';

  @override
  String get todayCaptureVoiceStart => '하루를 말해 보세요';

  @override
  String get todayCaptureVoiceStop => '중지하고 텍스트 넣기';

  @override
  String get todayCaptureVoiceUnavailable =>
      '이 기기나 언어에서는 음성 입력을 사용할 수 없습니다. 직접 입력할 수 있습니다.';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개를 저장했습니다';
  }

  @override
  String get captureSheetTitle => '이렇게 이해했어요';

  @override
  String get captureSheetUnknown => '이해하지 못함 — 저장되지 않습니다';

  @override
  String get captureSheetUnknownLabel => '이해하지 못함';

  @override
  String get captureSheetLowConfidence => '확인해 주세요';

  @override
  String get captureSheetEdit => '값 수정';

  @override
  String get captureSheetEditInvalid => '이 값은 이 기록 유형에 맞지 않습니다.';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개 추가';
  }

  @override
  String get captureSheetCancel => '취소';

  @override
  String get captureTypeExpense => '지출';

  @override
  String get captureTypeIncome => '수입';

  @override
  String get captureTypeWater => '물';

  @override
  String get captureTypeSleep => '수면';

  @override
  String get captureTypeCaffeine => '카페인';

  @override
  String get captureTypeWorkout => '운동';

  @override
  String get captureTypeSteps => '걸음 수';

  @override
  String get captureTypeMood => '기분';

  @override
  String get captureTypeBill => '청구서';

  @override
  String get captureTypeAppointment => '약속';

  @override
  String get captureTypeWarranty => '보증';

  @override
  String get captureTypeReceipt => '영수증';

  @override
  String get captureSheetDateNeeded => '날짜 필요';

  @override
  String get captureTwinTitle => '중복으로 보입니다';

  @override
  String get captureTwinBody => '매우 비슷한 기록이 이미 저장되어 있어요. 그래도 추가할까요?';

  @override
  String get captureTwinAdd => '그래도 추가';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count건은 이미 저장되어 건너뜀';
  }

  @override
  String get financeDueTitle => '지금 납부할 항목';

  @override
  String get financeDueConfirm => '기록하기';

  @override
  String get financeDueSkip => '건너뛰기';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$title을(를) 기록했습니다';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '≈ $amount / 년';
  }

  @override
  String get financeSubsDueBadge => '납부일 도래';

  @override
  String get financeSubKindSubscription => '구독';

  @override
  String get financeSubKindBill => '청구서';

  @override
  String get financeSubKindRent => '임대료';

  @override
  String get financeSubKindSalary => '급여';

  @override
  String get financeSubsFieldNextCharge => '다음 납부일(선택 사항)';

  @override
  String get financeBudgetMethodFlat => '자유 형식';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => '제로 기반';

  @override
  String financeBudgetUnassigned(Object amount) {
    return '미배정: $amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return '초과 배정: $amount';
  }

  @override
  String get financeBudgetAllAssigned => '모든 금액에 용도가 정해졌어요.';

  @override
  String get financeBudgetNoIncomeNote =>
      '이번 달에 기록된 수입이 없어 목표를 계산할 수 없습니다. 임의로 만들지 않습니다.';

  @override
  String get financeBudgetApply503020 => '실제 수입을 기준으로 적용';

  @override
  String get financeBudget503020Applied => '이번 달 실제 수입을 기준으로 예산 봉투 3개를 설정했습니다';

  @override
  String get financeBudgetCatNeeds => '필수 지출';

  @override
  String get financeBudgetCatWants => '원하는 지출';

  @override
  String get financeBudgetCatSavings => '저축';

  @override
  String get financeReflectTitle => '주간 돌아보기';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return '이번 주 지출은 $amount이며, 가장 큰 항목은 $category입니다.';
  }

  @override
  String get financeReflectQuestion =>
      '어떤 지출이 만족스러웠고, 어떤 지출이 습관적이었나요? 판단하지 말고 가볍게 살펴보세요.';

  @override
  String get financeReflectCta => '메모 남기기';

  @override
  String get financeReflectJournalTitle => '한 주의 재정 돌아보기';

  @override
  String get financeReflectSaved => '일기에 저장했습니다';

  @override
  String get financeDueNotifTitle => '정기 항목의 납부일입니다';

  @override
  String get financeDueNotifBody =>
      '재정 화면에서 확인하거나 건너뛰세요. 직접 확인하기 전에는 기록되지 않습니다.';

  @override
  String get financeReflectNotifTitle => '2분 재정 돌아보기';

  @override
  String get financeReflectNotifBody => '한 주가 마무리되어 가요. 어디에 썼는지 잠깐 살펴보세요.';

  @override
  String get brainInsightHideWrong => '잘못됨 · 숨기기';

  @override
  String get brainMiniChartInsufficient => '데이터 부족';

  @override
  String get brainAskFieldHint => '브레인에 질문해 보세요…';

  @override
  String get brainAnswerNeedsModel =>
      'AI를 이용할 수 없습니다. 저장된 데이터와 기기 내 패턴은 계속 확인할 수 있습니다.';

  @override
  String get brainAnswerRoleTag => '브레인';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0개의 셀을 바탕으로 했으며, 본인의 데이터만 사용했습니다.';
  }

  @override
  String get brainSettingsTopBar => '브레인 설정';

  @override
  String get brainSettingsSubtitle =>
      '브레인 이용 가능 여부, 기기 내 저장 공간 및 개인정보 설정을 관리합니다.';

  @override
  String get brainSettingsPrivacySection => '🔒 개인정보 보호';

  @override
  String get brainSettingsPreparing => '준비 중…';

  @override
  String get brainSettingsCycleSection => '🩸 생리 / 주기 기록';

  @override
  String get brainSettingsCycleDesc =>
      '모든 정보는 이 기기에만 보관됩니다. 켜면 오늘 화면에 주기 카드가 표시되고, 기분·수면과 함께 주기 단계 정보가 분석에 반영됩니다.';

  @override
  String get brainSettingsOpenCycleTracking => '주기 기록 켜기';

  @override
  String get brainSettingsCycleCardOpened => '오늘 화면에 주기 카드를 켰습니다.';

  @override
  String get brainSettingsStatsSection => '📊 브레인 통계';

  @override
  String get brainSettingsReportDesc =>
      'AI의 답변이 잘못되었거나 부적절한가요? 표시해 주세요. 신고 내용은 이 기기에만 비공개로 보관됩니다.';

  @override
  String get aiReportTitle => 'AI 응답 신고';

  @override
  String get aiReportSubtitle =>
      '부정확하거나 부적절한 AI 답변을 신고하세요. 신고는 이 기기에 저장되며, 원하면 지원팀에 직접 이메일로 보낼 수도 있어요.';

  @override
  String get aiReportReasonInaccurate => '부정확함';

  @override
  String get aiReportReasonInappropriate => '부적절함';

  @override
  String get aiReportReasonUnhelpful => '도움이 되지 않음';

  @override
  String get aiReportReasonOther => '기타';

  @override
  String get aiReportNoteHint => '자세한 내용 추가(선택 사항)';

  @override
  String get aiReportSubmit => '신고 저장';

  @override
  String get aiReportSaved => '감사합니다. 신고 내용을 이 기기에 저장했습니다.';

  @override
  String get brainSettingsResetSection => '🗑 브레인 초기화';

  @override
  String get brainSettingsResetDesc =>
      '브레인의 모든 지식 셀을 영구적으로 삭제합니다. 되돌릴 수 없으니 주의하세요.';

  @override
  String get brainSettingsResetting => '초기화 중…';

  @override
  String get brainSettingsResetButton => '브레인 초기화';

  @override
  String get brainSettingsDisclaimerPlain =>
      '브레인은 이 기기에 보관되며, 온라인 AI는 요청마다 승인한 텍스트만 받습니다. 제안은 정보 제공용이며, 의료 또는 투자 조언이 아닙니다.';

  @override
  String get brainSettingsDisclaimer =>
      '브레인의 제안은 앱에서 이용할 수 있는 정보를 사용합니다. 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainSettingsPrivacyCard =>
      '브레인 기록은 이 기기에 저장됩니다. 임시 기록인 경우의 경고를 포함하여 저장 상태가 여기에 표시됩니다. 선택 사항인 온라인 AI에는 요청마다 승인한 텍스트만 전달됩니다. 클라우드 동기화와 외부 데이터 출처는 별도로 선택합니다.';

  @override
  String get brainStorageFallbackWarning =>
      '이 기기에서 암호화된 브레인 데이터베이스를 열지 못해 임시 메모리에서 실행 중입니다. 이번 실행 중에 작성한 내용은 저장되지 않으며 앱을 닫으면 사라집니다. 일반적으로 앱을 다시 시작하면 해결됩니다.';

  @override
  String get brainSettingsModelLabel => '모델';

  @override
  String get brainSettingsTierLabel => '등급';

  @override
  String get brainSettingsStatusLabel => '상태';

  @override
  String get brainSettingsStatusLoaded => '불러옴';

  @override
  String get brainSettingsCapabilitiesLabel => '기능';

  @override
  String get brainTierBasic => '기본(텍스트 전용)';

  @override
  String get brainTierStandard => '표준(텍스트 + RAG)';

  @override
  String get brainTierFull => '전체(멀티모달)';

  @override
  String get brainTierNone => '없음';

  @override
  String get brainCapabilityGenerate => '텍스트 생성';

  @override
  String get brainCapabilityEmbed => '의미 기반 검색';

  @override
  String get brainCapabilityFunctionCall => '구조화된 정보 추출';

  @override
  String get brainCapabilityTranscribe => '음성을 텍스트로 변환';

  @override
  String get brainCapabilityVision => '이미지 이해';

  @override
  String get brainSettingsCellCountEmpty =>
      '브레인에 아직 지식 셀이 없습니다. ‘브레인 만들기’로 정보를 추가하거나 ‘Z-Report’로 하루를 처리하세요.';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '브레인에 지식 셀이 $_temp0개 있습니다.';
  }

  @override
  String get brainSettingsDownloadFailed =>
      '모델을 불러오지 못했습니다. 기기의 여유 메모리를 확인하세요. 새로 다운로드하려면 네트워크 연결, 다운로드 동의 및 확인된 Hugging Face 인증 정보가 필요합니다. 다시 시도할 수 있습니다.';

  @override
  String get brainSettingsResetDone => '브레인을 초기화했습니다.';

  @override
  String get brainSettingsResetDialogBody =>
      '브레인의 모든 지식 셀(건강 프로필, 목표, 처리한 일자, 추출된 패턴)이 영구적으로 삭제됩니다.';

  @override
  String get brainSettingsResetIrreversible => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get brainSettingsCancel => '취소';

  @override
  String get brainSetupTopBar => '브레인 만들기';

  @override
  String get brainSetupTitle => '브레인에 정보 추가하기';

  @override
  String get brainSetupSubtitle =>
      '입력한 정보는 이 기기에 보관되며 개인 브레인의 바탕이 됩니다. 온라인 AI 요청에 자동으로 첨부되지 않으며, 선택 사항인 AI는 매번 승인한 텍스트만 전송합니다. 원하는 만큼 알려 주세요. 모두 선택 사항입니다.';

  @override
  String get privacyHook3 =>
      '선택 사항인 온라인 AI에는 연결과 요청마다 정확한 텍스트에 대한 승인이 필요합니다. 승인 화면에는 제공업체와 모델이 표시됩니다. 수동 입력은 AI 없이 사용할 수 있습니다.';

  @override
  String get brainSetupHealthSection => '🩺 건강 프로필';

  @override
  String get brainSetupHealthDesc =>
      '브레인이 안전한 제안을 하는 데 참고합니다. 입력한 내용은 진단이 아니라 배경 정보입니다.';

  @override
  String get brainSetupDiseasesLabel => '질환';

  @override
  String get brainSetupDiseasesHint => '예: 제2형 당뇨병';

  @override
  String get brainSetupAllergiesLabel => '알레르기';

  @override
  String get brainSetupAllergiesHint => '예: 땅콩, 꽃가루';

  @override
  String get brainSetupMedicationsLabel => '복용 중인 약';

  @override
  String get brainSetupMedicationsHint => '예: 메트포르민';

  @override
  String get brainSetupSupplementsLabel => '보충제';

  @override
  String get brainSetupSupplementsHint => '예: 비타민 D, 오메가-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 현재의 나';

  @override
  String get brainSetupCurrentSelfHint => '지금 자신을 어떻게 설명하고 싶나요?';

  @override
  String get brainSetupDreamSelfSection => '✨ 내가 꿈꾸는 모습';

  @override
  String get brainSetupDreamSelfHint => '어떤 사람이 되고 싶나요?';

  @override
  String get brainSetupGoalsSection => '🎯 목표';

  @override
  String get brainSetupGoalsDesc => '구체적이거나 추상적인 목표 모두 괜찮습니다.';

  @override
  String get brainSetupGoalsLabel => '나의 목표';

  @override
  String get brainSetupGoalsHint => '마라톤 완주 / 화면 보는 시간 줄이기…';

  @override
  String get brainSetupSeeding => '브레인을 만드는 중…';

  @override
  String get brainSetupBuildButton => '내 브레인 만들기';

  @override
  String get brainSetupSkipButton => '지금은 건너뛰기';

  @override
  String get brainSetupNeedAtLeastOne =>
      '브레인을 만들려면 정보(질환, 목표 또는 ‘현재의 나’)를 하나 이상 추가하세요.';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0개의 정보로 브레인을 만들었습니다.';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0개의 정보로 브레인을 만들었습니다. 이제 본인의 데이터만으로 하루를 살펴볼 준비가 되었습니다.';
  }

  @override
  String get brainSetupResultEmpty =>
      '브레인에 추가할 정보를 찾지 못했습니다. 원하면 항목을 입력하고 다시 시도하세요.';

  @override
  String get brainSetupResultRoleTag => '브레인 · 생성됨';

  @override
  String get brainSetupDisclaimer =>
      '입력한 정보는 기기에 보관됩니다. 제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainSetupAddButton => '추가';

  @override
  String get brainZReportMicFailed =>
      '마이크를 시작하지 못해 녹음이 시작되지 않았으며 아무것도 수집되지 않았습니다. 마이크 권한을 확인하거나 아래에 하루를 직접 입력하세요.';

  @override
  String get brainZReportMicDenied =>
      '마이크 접근이 거부되어 녹음이 시작되지 않았습니다. 허용하려면 설정을 열고 이 앱의 권한에서 마이크를 켜세요. 또는 아래에 하루를 직접 입력해도 됩니다.';

  @override
  String get brainZReportMicOpenSettings => '설정 열기';

  @override
  String get brainZReportPhotoPrompt =>
      '이 사진에 보이는 음식과 음료를 대략적인 분량과 함께 설명하세요. 짧은 문장 하나로 답하세요. 확실하지 않으면 추측하지 말고 그렇다고 말하세요.';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      '일부 사진은 분석하지 못해 제외했습니다. 처리하기 전에 위의 텍스트를 확인하세요.';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      '사진을 분석하지 않았습니다. 지금은 사진 분석을 사용할 수 없습니다. 오늘 보고서에 추가되지 않았습니다.';

  @override
  String get brainZReportAbsentValue => '없었음';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => '하루를 브레인에 반영하기';

  @override
  String get brainZReportSubtitle =>
      '저녁에 몇 문장으로 하루를 설명하세요. 브레인은 본인의 데이터만으로 학습하며, 데이터는 기기에 보관됩니다. 온라인 AI로 처리하면 승인한 텍스트만 전송됩니다.';

  @override
  String get brainZReportVoiceSection => '🎙 음성 보고서';

  @override
  String get brainZReportVoiceDesc =>
      '녹음을 시작하고 하루를 이야기한 뒤 중지하세요. 텍스트로 변환되면 아래에서 수정하거나 직접 입력할 수 있습니다.';

  @override
  String get brainZReportFoodSection => '🍽 음식 사진';

  @override
  String get brainZReportFoodDesc =>
      '식사 사진을 찍으세요. AI가 준비되면 각 사진을 자동으로 분석합니다(음식 종류 + 분량).';

  @override
  String get brainZReportTakePhoto => '사진 촬영';

  @override
  String get brainZReportPickGallery => '갤러리에서 선택';

  @override
  String get brainZReportAutoAnalyzed => 'AI가 준비되면 자동으로 분석합니다.';

  @override
  String get brainZReportProcessSection => '📝 하루 처리';

  @override
  String get brainZReportProcessing => '브레인이 처리 중입니다…';

  @override
  String get brainZReportEmptyNote => '처리하려면 먼저 몇 문장으로 하루를 설명하거나 음식 사진을 추가하세요.';

  @override
  String get brainZReportNoMetrics => '이 보고서에서 아직 측정 가능한 항목을 추출하지 못했습니다.';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '측정값 $_temp0개를 브레인에 반영했습니다. 이제 오늘 기록이 여러 영역의 패턴에 포함됩니다.';
  }

  @override
  String get brainZReportResultRoleTag => '브레인 · 처리됨';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '다음 지표는 중복 집계 가능성이 있어 확인을 기다리고 있습니다: $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      '오늘 무엇을 했나요? 예: ‘물 2리터를 마시고 8,000보를 걸었으며 저녁에 30분 산책했어요…’';

  @override
  String get brainZReportTranscribing => '텍스트로 변환 중…';

  @override
  String get brainZReportStopRecording => '녹음 중지';

  @override
  String get brainZReportStartRecording => '녹음 시작';

  @override
  String get brainZReportRecordingPulse => '녹음 중';

  @override
  String get brainZReportDisclaimer => '제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainCycleOptInQuestion => '생리 / 주기를 기록할까요?';

  @override
  String get brainCycleOptInPrivacy =>
      '모든 정보는 이 기기에만 보관되며 외부로 전송되지 않습니다. 언제든 끄고 모든 데이터를 삭제할 수 있습니다.';

  @override
  String get brainCycleOptInYes => '네, 설정할게요';

  @override
  String get brainCycleOptInNo => '아니요';

  @override
  String get brainCycleOptInSkip => '지금은 건너뛰기';

  @override
  String get brainCycleSetupTitle => '주기 설정';

  @override
  String get brainCycleAvgLength => '평균 주기 길이';

  @override
  String get brainCycleLastPeriodStart => '마지막 생리 시작일';

  @override
  String get brainCycleRegularityLabel => '규칙성';

  @override
  String get brainCycleStatusOptional => '상태(선택 사항)';

  @override
  String get brainCycleClear => '지우기';

  @override
  String get brainCycleSaving => '저장 중…';

  @override
  String get brainCycleSave => '저장';

  @override
  String brainCycleStepperDays(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value',
      one: '$value',
    );
    return '$_temp0일';
  }

  @override
  String get brainCycleChange => '변경';

  @override
  String get brainCycleTodaysPhase => '오늘의 주기 단계';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return '최근 검사 · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => '항목';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return '기준 $low–$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => '이 값';

  @override
  String get saglikDetayStringsConsultTag => '의사와 상담';

  @override
  String get saglikDetayStringsRecoveryToday => '회복 · 오늘';

  @override
  String get saglikDetayStringsFactors => '요인';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      '수면, HRV 또는 심박수 데이터가 생기면 회복 상태가 여기에 표시돼요.';

  @override
  String get saglikDetayStringsStressDailyEmpty => '아직 스트레스 기록이 없어요.';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => '분석 · 최신';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return '퍼포먼스 $perf건 · 영양 및 대사 $def건';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => '개 인사이트';

  @override
  String get saglikDetayStringsSeverityAlert => '경고';

  @override
  String get saglikDetayStringsSeverityWarning => '주의';

  @override
  String get saglikDetayStringsSeverityNudge => '제안';

  @override
  String get saglikDetayStringsSeverityInfo => '정보';

  @override
  String get saglikDetayStringsProgramTrainingTab => '운동';

  @override
  String get saglikDetayStringsProgramNutritionTab => '영양';

  @override
  String get saglikDetayStringsProgramMedsTab => '약';

  @override
  String get saglikDetayStringsProgramRoutineTab => '루틴';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      '이 화면에는 저장된 프로그램이 표시돼요. 채팅으로 변경하는 기능은 곧 제공될 예정이에요.';

  @override
  String get saglikDetayStringsProgramActive => '활성';

  @override
  String get saglikDetayStringsProgramPaused => '일시 중지됨';

  @override
  String get brainCycleEdit => '수정';

  @override
  String get brainCycleLengthRow => '주기 길이';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0일';
  }

  @override
  String get brainCycleStatusRow => '상태';

  @override
  String get brainCycleRegularityRegular => '규칙적';

  @override
  String get brainCycleRegularityIrregular => '불규칙적';

  @override
  String get brainCycleStatusPregnancy => '임신';

  @override
  String get brainCycleStatusBreastfeeding => '수유';

  @override
  String get brainCycleStatusBirthControl => '피임';

  @override
  String get brainCycleStatusPerimenopause => '폐경 이행기';

  @override
  String get brainCycleSyncAction => '건강 데이터에서 업데이트';

  @override
  String get brainCycleSyncDialogTitle => '주기 기준일을 업데이트할까요?';

  @override
  String brainCycleSyncDialogBody(String date) {
    return '건강 데이터의 마지막 생리 시작일은 $date입니다. 주기 기준일을 이 날짜로 업데이트할까요?';
  }

  @override
  String get brainCycleSyncDialogConfirm => '업데이트';

  @override
  String get brainCycleSyncDialogCancel => '취소';

  @override
  String get brainCycleSyncNoData => '건강 데이터에서 생리 기록을 찾지 못했습니다.';

  @override
  String get brainCycleSyncDenied => '권한이 거부되었습니다. 동기화하려면 건강 설정에서 접근을 허용하세요.';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Apple Health / Health Connect에서 직접 읽습니다. 기기 밖으로 전송되지 않습니다.';

  @override
  String get brainMoodErrorRead => '지금은 읽을 수 없습니다. 데이터는 기기에 안전하게 보관되어 있습니다.';

  @override
  String get brainMoodRetry => '다시 시도';

  @override
  String get brainMoodTodayLabel => '오늘';

  @override
  String get brainMoodEditLink => '수정';

  @override
  String get brainMoodRow => '나의 기분';

  @override
  String get brainEnergyRow => '에너지';

  @override
  String get brainMoodFormTitle => '오늘 기분이 어떤가요?';

  @override
  String get brainMoodLabel => '기분';

  @override
  String get brainMoodFactorsLabel => '영향을 준 요인';

  @override
  String get brainMoodFactorsHide => '숨기기';

  @override
  String get brainMoodFactorsAdd => '추가';

  @override
  String get brainMoodSaving => '저장 중…';

  @override
  String get brainMoodSave => '저장';

  @override
  String get brainMoodHistoryDisconnected =>
      '연결하지 못했습니다. 데이터는 기기에 안전하게 보관되어 있습니다.';

  @override
  String get brainMoodHistoryEmpty => '아직 기분 기록이 없습니다. 첫 기록을 남겨 보세요.';

  @override
  String get brainMoodHistoryLast30 => '최근 30일';

  @override
  String get brainMoodHistorySubtitle => '날짜별 기분입니다. 높을수록 기분이 좋습니다.';

  @override
  String get brainMoodHistoryRecentEntries => '최근 기록';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · 에너지 $energy/5';
  }

  @override
  String get brainStreakCurrent => '현재 연속 기록';

  @override
  String get brainStreakLongest => '최장 연속 기록';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '다시 시작해 보세요. 최고 기록은 $_temp0일이었어요 💪';
  }

  @override
  String get brainStreakOneDay => '1일';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0일';
  }

  @override
  String get brainStreakFreezeActive => '보호 기능 사용 중 — 연속 기록이 유지됩니다';

  @override
  String get brainStreakHeatmapEmpty => '아직 데이터가 없습니다. 첫날을 완료해 보세요.';

  @override
  String get brainStreakLegendCompleted => '완료함';

  @override
  String get brainStreakLegendSkipped => '건너뜀';

  @override
  String get brainStreakLegendMissed => '놓침';

  @override
  String get brainStreakBadgeDay => '일';

  @override
  String get brainDomainAddAction => '+ 추가';

  @override
  String get brainDomainTodayLabel => '오늘';

  @override
  String get brainDomainDailySummaryEmpty =>
      '오늘 요약이 아직 없습니다. 하루 동안 기록이 쌓이면 채워집니다.';

  @override
  String get educationAreaTitle => '영역 · 학습';

  @override
  String get educationPillToday => '오늘';

  @override
  String get educationPillCourses => '강의';

  @override
  String get educationPillBooks => '도서';

  @override
  String get educationCoursesEmpty => '아직 추가한 강의가 없습니다.';

  @override
  String get educationBooksEmpty => '아직 추가한 도서가 없습니다.';

  @override
  String get lifeDailySummaryTitle => '하루 요약';

  @override
  String get domainContentEmptyDefault => '아직 데이터가 없습니다. 첫 기록을 남겨 보세요.';

  @override
  String get healthRoleCoach => '코치';

  @override
  String get brainMetricWater => '물';

  @override
  String get brainMetricSleep => '수면';

  @override
  String get brainMetricSteps => '걸음 수';

  @override
  String get brainMetricMood => '기분';

  @override
  String get brainMetricWorkout => '운동';

  @override
  String get brainMetricWeight => '체중';

  @override
  String get brainMetricCaffeine => '카페인';

  @override
  String get brainMetricScreenTime => '화면 사용 시간';

  @override
  String get brainMetricMeditation => '명상';

  @override
  String get brainMetricReading => '독서';

  @override
  String get brainMetricGratitude => '감사';

  @override
  String get brainMetricEnergy => '에너지';

  @override
  String get brainMetricCyclePhase => '주기 단계';

  @override
  String get brainMetricCalories => '칼로리';

  @override
  String get brainMetricAnxiety => '불안';

  @override
  String get brainMetricHeight => '키';

  @override
  String get brainMetricSpending => '지출';

  @override
  String get mcpApproveUnnamed =>
      '일부 기록은 공유되지 않습니다. 직접 입력했는지 확실하지 않거나, 앱에 사용자의 언어로 된 이름이 없기 때문입니다.';

  @override
  String get educationPillPomodoro => '포모도로';

  @override
  String get educationPillPlan => '계획';

  @override
  String get educationPillReview => '돌아보기';

  @override
  String get educationAddTaskTemplateChip => '할 일 / 템플릿 추가';

  @override
  String get educationHubSheetTitle => '학습 · 할 일 / 템플릿 추가';

  @override
  String get educationHubSheetSubtitle => '빠른 할 일, 준비된 템플릿 또는 고급 도구.';

  @override
  String get educationSectionQuickAdd => '빠른 추가';

  @override
  String get educationHubNewTaskTitle => '새 할 일';

  @override
  String get educationHubNewTaskSub => '강의, 도서, 과제 추가';

  @override
  String get educationHubNewBookTitle => '새 도서';

  @override
  String get educationHubNewBookSub => '읽을 책 목록에 추가';

  @override
  String get educationSectionStudyTemplates => '학습 템플릿';

  @override
  String get educationHubPomodoroVariantsTitle => '포모도로 방식';

  @override
  String get educationHubPomodoroVariantsSub => '기본 25/5, 52/17, 90분 · 5가지 방식';

  @override
  String get educationHubStudyTechniquesTitle => '학습 기법';

  @override
  String get educationHubStudyTechniquesSub => '간격 반복, 능동 회상, 파인만 기법';

  @override
  String get educationSectionAdvancedTools => '고급 도구';

  @override
  String get educationHubWeeklyPlanningTitle => '주간 계획';

  @override
  String get educationHubWeeklyPlanningSub => '강의별 주간 학습 목표';

  @override
  String get educationHubWeeklyReviewTitle => '주간 돌아보기';

  @override
  String get educationHubWeeklyReviewSub => '기록된 학습 시간을 주간 계획과 비교하세요';

  @override
  String get educationHubRoutineTemplatesTitle => '루틴 템플릿';

  @override
  String get educationHubRoutineTemplatesSub => '아침 학습 시간';

  @override
  String get educationHubHistoryTitle => '기록';

  @override
  String get educationHubHistorySub => '기록된 학습 내역';

  @override
  String get educationHeroThisWeek => '이번 주';

  @override
  String get educationHeroStudyLabel => '학습함';

  @override
  String get educationPomodoroAppBar => '학습 · 포모도로';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '세션 $session · $_temp0분 남음.';
  }

  @override
  String get educationPomodoroFocusMode => '집중 모드';

  @override
  String get educationPomodoroShortBreak => '짧은 휴식';

  @override
  String get educationPomodoroLongBreak => '긴 휴식';

  @override
  String get educationPomodoroPause => '일시 정지';

  @override
  String get educationPomodoroResume => '다시 시작';

  @override
  String get educationPomodoroBreak => '휴식';

  @override
  String get educationPomodoroReset => '초기화';

  @override
  String get educationPomodoroTodaySessions => '오늘의 학습 기록';

  @override
  String get educationPomodoroTodayTotalFocus => '오늘의 학습 시간';

  @override
  String get educationHistoryAppBar => '학습 · 기록';

  @override
  String get educationHistoryStudyHistory => '학습 기록';

  @override
  String get educationHistorySubtitle => '꾸준함과 최근 몇 주의 흐름.';

  @override
  String get educationHistoryEmpty =>
      '아직 학습 시간이 기록되지 않았습니다. 완료한 포모도로 세션과 직접 입력한 학습 기록이 여기에 쌓입니다.';

  @override
  String get educationHistoryRecentWeeks => '최근 몇 주';

  @override
  String get educationHistoryThisWeek => '이번 주';

  @override
  String get educationHistoryLastWeek => '지난주';

  @override
  String get educationHistoryTwoWeeksAgo => '2주 전';

  @override
  String get educationHistoryThreeWeeksAgo => '3주 전';

  @override
  String get educationHistoryConsistencyHeatmap => '꾸준함 히트맵';

  @override
  String get educationHistoryLast90Days => '최근 90일';

  @override
  String get educationRoutineEditorAppBar => '학습 · 시간표 수정';

  @override
  String get educationRoutineEditorNoBlocks => '이날에는 시간 블록이 없습니다';

  @override
  String get educationRoutineEditorAddBlock => '시간 블록 추가';

  @override
  String get educationRoutineEditorNewBlock => '새 시간 블록';

  @override
  String get educationRoutineEditorAddStudyBlock => '학습 시간 추가';

  @override
  String get educationRoutineEditorTitleHint => '제목(예: 아침 공부)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return '시작: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return '종료: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => '과목(선택 사항)';

  @override
  String get educationTaskDetailTitleFallback => '할 일';

  @override
  String get educationTaskDetailNotFound => '할 일을 찾지 못했습니다.';

  @override
  String get educationTaskDetailNoEstimate => '예상 시간 없음';

  @override
  String get educationTaskDetailCompleted => '완료됨';

  @override
  String get educationTaskDetailInProgress => '진행 중';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '오늘 $minutes분 진행';
  }

  @override
  String get educationTaskDetailProgress => '진행 상황';

  @override
  String get educationTaskDetailAddSession => '학습 세션 추가';

  @override
  String get educationTaskDetailMinutesHint => '분';

  @override
  String get educationTaskDetailAddSessionButton => '세션 추가';

  @override
  String get educationTaskDetailMarkCompleted => '완료로 표시';

  @override
  String get educationTaskDetailTaskCompleted => '할 일을 완료했습니다';

  @override
  String get educationTaskDetailTodayActivity => '오늘의 활동';

  @override
  String get saglikStringsSleepDetail => '수면 상세';

  @override
  String get saglikStringsWeek => '주';

  @override
  String get saglikStringsMonth => '월';

  @override
  String saglikStringsSleepAvgLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '최근 $_temp0일 밤 · 평균';
  }

  @override
  String get saglikStringsSleepBest => '최고';

  @override
  String get saglikStringsSleepShortest => '최단';

  @override
  String saglikStringsSleepChartTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '최근 $_temp0일 밤';
  }

  @override
  String get saglikStringsSleepTarget7 => '목표 7시간';

  @override
  String get saglikStringsLastNight => '어젯밤';

  @override
  String get saglikStringsSleepTotal => '수면 시간';

  @override
  String get saglikStringsSleepInBed => '침대에 있던 시간';

  @override
  String get saglikStringsSleepScore => '수면 점수';

  @override
  String get saglikStringsSleepScoreHow =>
      '얼마나 잤는지, 그리고 알 수 있다면 침대에 있던 시간 중 잠든 비율로 계산해요. 밤마다 따로 계산돼요.';

  @override
  String get saglikStringsSleepAwake => '깨어 있던 시간';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return '마지막 기록 · $month월 $day일';
  }

  @override
  String get saglikStringsSleepEfficiency => '수면 효율';

  @override
  String get saglikStringsSleepEmpty => '아직 수면 기록이 없어요. 채팅으로 말해 줘도 돼요.';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return '이 기간의 평균 수면 시간이 목표보다 $pct% 적어요.';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return '기록된 $_temp0일 밤의 평균이 목표와 같거나 그 이상이에요.';
  }

  @override
  String get saglikStringsHourUnit => '시간';

  @override
  String get saglikStringsMinUnit => '분';

  @override
  String get saglikStringsNoData => '아직 데이터가 없어요.';

  @override
  String get saglikStringsStressFactors => '요인';

  @override
  String get saglikStringsStressNoInputsNote =>
      '점수는 기기와 기록의 데이터만으로 계산돼요. 없는 요인은 기본값으로 계산돼요.';

  @override
  String get saglikStringsMedsTaken => '복용함';

  @override
  String get saglikStringsMedsPending => '대기 중';

  @override
  String get saglikStringsMedsEmpty => '오늘은 약이나 보충제 계획이 없어요.';

  @override
  String get saglikStringsMealsEmpty => '오늘은 식사 계획이 없어요.';

  @override
  String get saglikStringsWaterToday => '수분 · 오늘';

  @override
  String get saglikStringsWaterEmpty => '오늘은 아직 물 기록이 없어요.';

  @override
  String get saglikStringsWaterLogs => '오늘의 기록';

  @override
  String saglikStringsWaterGoal(int ml) {
    return '목표 $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => '오늘은 쉬는 날이에요.';

  @override
  String get saglikStringsProgramToday => '오늘의 프로그램';

  @override
  String get saglikStringsCardioEmpty => '오늘은 유산소 운동 계획이 없어요.';

  @override
  String get saglikStringsStretchEmpty => '오늘은 스트레칭 계획이 없어요.';

  @override
  String get saglikStringsDone => '완료';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes분 진행';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes분 · $percent%를 저장했습니다';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '학습 · 측정';

  @override
  String get educationTrackerDetailNotFound => '측정을 찾지 못했습니다.';

  @override
  String get educationTrackerDetailCurrentProgress => '현재 진행 상황';

  @override
  String get educationTrackerDetailThisWeek => '이번 주';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '목표보다 $_temp0분 부족';
  }

  @override
  String get educationTrackerDetailOnPlan => '계획대로 진행 중';

  @override
  String get educationTrackerDetailGoals => '목표';

  @override
  String get educationTrackerDetailWeeklyGoal => '주간 목표';

  @override
  String get educationTrackerDetailMonthlyGoal => '월간 목표';

  @override
  String get educationTrackerDetailDeadline => '마감일';

  @override
  String get educationTrackerDetailHealthScore => '측정 상태 점수';

  @override
  String educationTrackerDetailScore(Object score) {
    return '점수: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• 모두 좋아 보여요!';

  @override
  String get educationTrackerDetailHealthLockedScore => '점수: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 꾸준한 기록...';

  @override
  String get educationTrackerDetailForecast => '장기 전망';

  @override
  String get educationTrackerDetailForecastLocked =>
      '현재 속도(주당 평균 140분)라면 연간 목표의 약 78%에 도달할 수 있습니다.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '진행 상황에 맞춘 목표 제안';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '주간 목표를 크게 앞서고 있어요($percent%)! 목표를 10% 높일까요?';
  }

  @override
  String get educationTrackerDetailApply => '적용';

  @override
  String get educationTrackerDetailAddToTomorrow => '내일 계획에 추가(+30분)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '주간 묶음에 추가';

  @override
  String get educationWeeklyReviewAppBar => '학습 · 주간 돌아보기';

  @override
  String get educationWeeklyReviewExporting => '보고서 내보내는 중...';

  @override
  String get educationWeeklyReviewThisWeek => '이번 주';

  @override
  String get educationWeeklyReviewSubtitle => '한 주의 성과입니다.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '주간 성과';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours 학습';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '이번 주 목표의 $score%를 완료했습니다.';
  }

  @override
  String get educationWeeklyReviewBySubject => '과목별';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI 코치 · 다음 주';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => '목표 자동 조정';

  @override
  String get educationAnalyticsAppBar => '학습 · 분석';

  @override
  String get educationAnalyticsSubtitle => '지난 30일을 한눈에.';

  @override
  String get educationAnalyticsKpiTotalHours => '총 시간';

  @override
  String get educationAnalyticsKpiActiveDays => '활동 일수';

  @override
  String get educationAnalyticsKpiStreak => '연속 기록';

  @override
  String get educationAnalyticsKpiFocusPercent => '집중 %';

  @override
  String get educationAnalyticsDailyHours => '최근 30일 · 일별 시간';

  @override
  String get educationAnalyticsLegendLow => '낮음';

  @override
  String get educationAnalyticsLegendHigh => '높음';

  @override
  String get educationAnalyticsLegendToday => '오늘';

  @override
  String get educationAnalyticsFocusByHour => '시간대별 집중 강도';

  @override
  String get educationAnalyticsSubjectDistribution => '과목별 비중';

  @override
  String get educationAnalyticsFootnote =>
      '집중 %에는 포모도로 중의 중단과 휴대전화 사용이 반영됩니다. 시간대별 강도는 최근 90일을 기준으로 합니다.';

  @override
  String get educationWeeklyPlanAppBar => '학습 · 주간 계획';

  @override
  String get educationWeeklyPlanGoalLabel => '주간 목표';

  @override
  String get educationWeeklyPlanSetGoal => '목표를 설정하세요.';

  @override
  String get educationWeeklyPlanTotalHours => '주간 총 시간';

  @override
  String get educationWeeklyPlanAllocate => '시간 배분';

  @override
  String get educationWeeklyPlanDistribute => '목표 시간을 수강 중인 강의에 나누어 배정하세요.';

  @override
  String get educationWeeklyPlanNoCourses => '계획할 강의가 없습니다.';

  @override
  String get educationWeeklyPlanSave => '주간 계획 저장';

  @override
  String get educationWeeklyPlanSaved => '계획을 저장했습니다!';

  @override
  String get financePillToday => '오늘';

  @override
  String get financePillPortfolio => '포트폴리오';

  @override
  String get financePillBudget => '예산';

  @override
  String get financePillGoals => '목표';

  @override
  String get financePillSubscriptions => '구독';

  @override
  String get financePillNews => '뉴스';

  @override
  String get financeTopBarHome => '영역 · 재정';

  @override
  String get financeTopBarPortfolio => '재정 · 포트폴리오';

  @override
  String get financeTopBarBudget => '재정 · 예산';

  @override
  String get financeTopBarGoals => '재정 · 목표';

  @override
  String get financeTopBarNews => '재정 · 뉴스';

  @override
  String get financeTopBarNewEntry => '재정 · 새 거래';

  @override
  String get financeRoleTagFinance => '재정';

  @override
  String get financeRoleTagPlanner => '플래너';

  @override
  String get financeRoleTagGuide => '가이드';

  @override
  String get financeRoleTagCommentator => '분석가';

  @override
  String get financeAddTransactionTemplateChip => '거래 / 템플릿 추가';

  @override
  String get financeHubSheetTitle => '재정 · 거래 / 템플릿 추가';

  @override
  String get financeHubSheetSubtitle => '빠른 거래, 준비된 재정 템플릿 또는 관리.';

  @override
  String get financeSectionQuickTransaction => '빠른 거래';

  @override
  String get financeHubQuickEntryTitle => '빠른 거래 입력';

  @override
  String get financeHubQuickEntrySub => '수입, 지출, 이체를 하나의 양식으로';

  @override
  String get financeSectionFinanceTemplates => '재정 템플릿';

  @override
  String get financeHubBudgetSystemsTitle => '예산 관리 방식';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20, 제로 기반, 봉투 방식 · 4가지 방식';

  @override
  String get financeHubInvestmentStrategiesTitle => '투자 전략';

  @override
  String get financeHubInvestmentStrategiesSub => 'DCA, 3펀드, 60/40, 올웨더, FIRE';

  @override
  String get financeHubDebtPlansTitle => '부채 상환 계획';

  @override
  String get financeHubDebtPlansSub => '눈덩이 방식, 고금리 우선 방식, 채무 통합';

  @override
  String get financeSectionManagement => '관리';

  @override
  String get financeHubPortfolioMgmtTitle => '포트폴리오 관리';

  @override
  String get financeHubPortfolioMgmtSub => '자산 배분';

  @override
  String get financeHubBudgetSub => '카테고리 한도';

  @override
  String get financeHubGoalsSub => '비상금, 주택, 휴가';

  @override
  String get financeHubSubscriptionsSub => '사용 중 및 미사용 항목 확인';

  @override
  String get financeHubNewsSub => '시장 + 포트폴리오';

  @override
  String get financeHubRulesTitle => '자동 카테고리 규칙';

  @override
  String get financeHubRulesSub => '가맹점 → 카테고리';

  @override
  String get financeHeroNetWorthLabel => '순자산';

  @override
  String get financeEntryAddIncomeTitle => '수입 추가';

  @override
  String get financeEntryAddExpenseTitle => '지출 추가';

  @override
  String get financeEntryAddSavingsTitle => '저축 추가';

  @override
  String get financeEntryDefaultTitle => '재정';

  @override
  String get financeEntryNounIncome => '수입';

  @override
  String get financeEntryNounExpense => '지출';

  @override
  String get financeEntryNounSavings => '저축';

  @override
  String get financeEntryNounRecord => '기록';

  @override
  String get financeEntryTodaysTotal => '오늘의 합계';

  @override
  String get financeEntryAmountLabel => '금액';

  @override
  String get financeEntryCategoryLabel => '카테고리';

  @override
  String get financeEntryTargetInvestmentLabel => '목표 투자';

  @override
  String get financeEntryNoteHint => '메모(선택 사항)';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$noun 저장';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '오늘의 $noun 기록';
  }

  @override
  String get financeEntryInvalidAmountSnack => '올바른 금액을 입력하세요';

  @override
  String get financeQuickSaveButton => '거래 저장';

  @override
  String get financeQuickSegmentExpense => '지출';

  @override
  String get financeQuickSegmentIncome => '수입';

  @override
  String get financeQuickSegmentTransfer => '이체';

  @override
  String get financeQuickFieldDescription => '설명';

  @override
  String get financeQuickFieldDate => '날짜';

  @override
  String get financeQuickFieldAccount => '계좌';

  @override
  String get financeQuickFieldTag => '태그';

  @override
  String get financeQuickAddTagPlaceholder => '+ 태그 추가';

  @override
  String get financeQuickCategoryLabel => '카테고리';

  @override
  String get financeCategoryGroceries => '식료품';

  @override
  String get financeCategoryFood => '음식';

  @override
  String get financeCategoryTransport => '교통';

  @override
  String get financeCategoryBills => '공과금';

  @override
  String get financeCategoryHealth => '건강';

  @override
  String get financeCategoryEntertainment => '여가';

  @override
  String get financeCategoryEducation => '학습';

  @override
  String get financeCategoryOther => '기타';

  @override
  String get financeQuickAiCategorized => '‘식료품’ 카테고리로 분류했어요.';

  @override
  String get financeQuickAiCategorizedDetail =>
      '위치 + 금액 + 시간 → Migros 식료품 패턴과 일치했습니다. 잘못되었다면 아래에서 변경하세요.';

  @override
  String get financeBudgetSectionCategories => '카테고리';

  @override
  String get financeBudgetSectionFixedExpenses => '고정 지출(자동)';

  @override
  String get financeRulesBackLabel => '재정';

  @override
  String get financeRulesNewRuleLink => '+ 새 규칙';

  @override
  String get financeRulesHeroTitle => '자동 카테고리\n규칙.';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return '자동 카테고리 규칙 · $count개 활성';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '‘거래가 추가되면 이 규칙을 순서대로 확인하고, 처음 일치하는 카테고리를 지정합니다.’';

  @override
  String get financeRulesStatActive => '활성 규칙';

  @override
  String get financeRulesStatTotal => '전체 규칙';

  @override
  String get financeRulesStatAccuracy => '정확도';

  @override
  String financeRulesDeletedSnack(Object name) {
    return '‘$name’ 규칙을 삭제했습니다';
  }

  @override
  String get financeRulesFooterNote =>
      '규칙은 순서대로 실행되며 처음 일치하는 규칙이 적용됩니다. 새 거래는 자동으로 분류되며, 언제든 카테고리를 직접 바꿀 수 있습니다.';

  @override
  String get financeRulesDismissDelete => '삭제';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '우선순위 $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '‘아직 규칙이 없습니다. 규칙을 추가하면 이후 거래가 자동으로 분류됩니다.’';

  @override
  String get financeRulesCreateFirstButton => '+ 첫 규칙 만들기';

  @override
  String get financeRulesEditorTitle => '새 규칙.';

  @override
  String get financeRulesEditorSubtitle =>
      '‘조건을 입력하고 대상 카테고리를 선택하세요. 첫 거래에 적용해 볼게요.’';

  @override
  String get financeRulesEditorIfLabel => '조건';

  @override
  String get financeRulesFieldDescription => '설명';

  @override
  String get financeRulesFieldAmount => '금액';

  @override
  String get financeRulesFieldAccount => '계좌';

  @override
  String get financeRulesContainsLabel => '포함';

  @override
  String get financeRulesValueHint => '스타벅스, 커피숍';

  @override
  String get financeRulesAssignCategoryLabel => '카테고리 지정';

  @override
  String get financeRulesCategoryHint => '카페';

  @override
  String get financeRulesApplyNote =>
      '‘이제 이 규칙과 일치하는 거래를 추가하면 자동으로 분류됩니다. 기존 거래의 카테고리는 유지됩니다.’';

  @override
  String get financeRulesCancelButton => '취소';

  @override
  String get financeRulesSaveButton => '규칙 저장';

  @override
  String get financeGoalsSectionActive => '진행 중인 목표';

  @override
  String get financeGoalsSectionCompleted => '완료됨';

  @override
  String get financeGoalsHeaderLabel => '전체 목표 진행률';

  @override
  String get financeNewsSectionMarketSummary => '시장 요약';

  @override
  String get financeNewsHeroTitle => '오늘의 주요 소식.';

  @override
  String get financeNewsEmptyState => '뉴스가 없습니다.';

  @override
  String get financeNewsSentimentPositive => '강세';

  @override
  String get financeNewsSentimentNegative => '약세';

  @override
  String get financeNewsSentimentNeutral => '중립';

  @override
  String get financePortfolioSectionAllocation => '자산 배분';

  @override
  String get financePortfolioSectionHoldings => '보유 자산';

  @override
  String get financePortfolioSectionMonthlySummary => '월간 요약';

  @override
  String get financePortfolioNetWorthLabel => '순자산';

  @override
  String get financePortfolioLast30Days => '최근 30일';

  @override
  String get financeSubsBackLabel => '재정';

  @override
  String get financeSubsAddButton => '+ 구독 추가';

  @override
  String get financeSubsCancelBothLink => '둘 다 취소 →';

  @override
  String get financeSubsFooterNote =>
      '이용 데이터는 저장된 은행 명세서와 앱을 여는 빈도를 바탕으로 계산됩니다.';

  @override
  String get financeSubsUnusedBadge => '미사용';

  @override
  String get healthTopBarLabel => '영역 · 건강';

  @override
  String get healthPillToday => '오늘';

  @override
  String get healthPillTraining => '훈련';

  @override
  String get healthPillNutrition => '영양';

  @override
  String get healthPillSleep => '수면';

  @override
  String get healthPillStress => '스트레스';

  @override
  String get healthPillMedication => '복약';

  @override
  String get healthPillMeasurement => '측정';

  @override
  String get healthPillBloodwork => '혈액 검사';

  @override
  String get healthAddRoutineLog => '루틴 / 기록 추가';

  @override
  String get healthStressNowLevel => '현재 스트레스 수준';

  @override
  String get healthStressCalm => '차분함';

  @override
  String get healthStressVeryHigh => '매우 높음';

  @override
  String get healthStressSaveNow => '지금 기록';

  @override
  String get healthLast24Hours => '최근 24시간';

  @override
  String get healthStressLevelLabel => '스트레스 수준';

  @override
  String healthStressSavedSnack(Object level) {
    return '스트레스 $level/10을 저장했습니다';
  }

  @override
  String get healthNewMeasurement => '새 측정';

  @override
  String get healthMeasurementType => '측정 종류';

  @override
  String get healthMeasureWeight => '체중(kg)';

  @override
  String get healthMeasureBodyFat => '체지방(%)';

  @override
  String get healthMeasureWaist => '허리둘레(cm)';

  @override
  String get healthMeasureHip => '엉덩이둘레(cm)';

  @override
  String get healthMeasureChest => '가슴둘레(cm)';

  @override
  String get healthMeasureArm => '팔둘레(cm)';

  @override
  String get healthValueLabel => '값';

  @override
  String get healthValueHintExample => '예: 75.5';

  @override
  String get healthSaveButton => '저장';

  @override
  String get healthRecentMeasurements => '최근 측정';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value을(를) 저장했습니다';
  }

  @override
  String get healthHubSheetTitle => '건강 · 루틴 / 기록 추가';

  @override
  String get healthHubSheetSubtitle => '빠른 기록, 준비된 템플릿 또는 관리 메뉴를 선택하세요.';

  @override
  String get healthQuickLog => '빠른 기록';

  @override
  String get healthAddActivity => '활동 추가';

  @override
  String get healthAddActivitySub => '운동, 식사, 측정을 하나의 양식으로';

  @override
  String get healthReadyTemplates => '준비된 템플릿';

  @override
  String get healthWorkoutPrograms => '운동 프로그램';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8개 프로그램';

  @override
  String get healthNutritionPlans => '영양 계획';

  @override
  String get healthNutritionPlansSub => '지중해식, 키토, IF, 감량/증량 · 9개 계획';

  @override
  String get healthHubMedsTitle => '복용 중인 약';

  @override
  String get healthHubMedsSub => '복용 항목과 시간을 기록하세요';

  @override
  String get healthHubStretchTitle => '스트레칭 프로그램';

  @override
  String get healthHubStretchSub => '단계별 가동성 루틴';

  @override
  String get healthSupplementStacks => '보충제 조합';

  @override
  String get healthSupplementStacksSub => '아침, 저녁, 운동 전 · 8개 조합';

  @override
  String get healthManagement => '관리';

  @override
  String get healthTrainingManagementMenu => '훈련 관리';

  @override
  String get healthTrainingManagementMenuSub => '계획, 세트, 진행 상황';

  @override
  String get healthNutritionManagementMenu => '영양 관리';

  @override
  String get healthNutritionManagementMenuSub => '주요 영양소 목표, 식사 템플릿';

  @override
  String get healthMedsSupplementMenu => '약 및 보충제';

  @override
  String get healthMedsSupplementMenuSub => '현재 복용 계획';

  @override
  String get healthRoutinesMenu => '루틴';

  @override
  String get healthRoutinesMenuSub => '아침/저녁 관리 절차';

  @override
  String get healthTimelineMenu => '건강 타임라인';

  @override
  String get healthTimelineMenuSub => '이벤트, 주요 시점';

  @override
  String get healthRecoveryMenu => '회복 분석';

  @override
  String get healthRecoveryMenuSub => 'HRV, 수면, 스트레스 부하';

  @override
  String get healthStressAnalyticsMenu => '스트레스 분석';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, 빈도';

  @override
  String get healthIntegrationsMenu => '건강 서비스 연동';

  @override
  String get healthIntegrationsMenuSub => 'Apple Health / Watch / Fit';

  @override
  String get healthAnalyticsMenuSub => '상관관계, 성과 및 결핍 관련 분석';

  @override
  String get healthBiologyMenu => '생물학 및 활력 징후';

  @override
  String get healthBiologyMenuSub => '활력 징후 추이, 혈액 및 영양소 검사';

  @override
  String get healthBodyMenu => '신체 치수';

  @override
  String get healthBodyMenuSub => '허리, 엉덩이, 가슴 및 팔둘레';

  @override
  String get healthBloodworkMenu => '혈액 검사';

  @override
  String get healthBloodworkMenuSub => '지표, 참고 범위 및 추이';

  @override
  String get healthWellnessScoreMenu => '웰니스 점수';

  @override
  String get healthWellnessScoreMenuSub => '일일 준비도 및 영역별 분석';

  @override
  String get healthReadinessLabel => '준비도';

  @override
  String get healthStringsHealthTitle => '건강';

  @override
  String get healthStringsHealthReadiness => '준비도 · 오늘';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return '신뢰도 $pct%';
  }

  @override
  String get healthStringsHealthNoScore => '아직 점수가 없어요. 데이터가 쌓이면 계산돼요.';

  @override
  String get healthStringsAreaTraining => '운동';

  @override
  String get healthStringsAreaTrainingSub => '세션과 체성분';

  @override
  String get healthStringsAreaNutrition => '영양';

  @override
  String get healthStringsAreaNutritionSub => '식사와 다량 영양소';

  @override
  String get healthStringsAreaHydration => '수분';

  @override
  String get healthStringsAreaHydrationSub => '오늘의 물 섭취와 목표';

  @override
  String get healthStringsAreaSleep => '수면';

  @override
  String get healthStringsAreaSleepSub => '시간과 규칙성';

  @override
  String get healthStringsAreaMeds => '약';

  @override
  String get healthStringsAreaMedsSub => '오늘의 일정';

  @override
  String get healthStringsAreaBiology => '생체 정보와 활력 징후';

  @override
  String get healthStringsAreaBiologySub => '심박수, 혈압, 산소';

  @override
  String get healthStringsAreaBloodwork => '혈액 검사';

  @override
  String get healthStringsAreaBloodworkSub => '지표와 패널';

  @override
  String get healthStringsAreaBody => '신체 측정';

  @override
  String get healthStringsAreaBodySub => '체중, 체지방, 둘레';

  @override
  String get healthStringsAreaStress => '스트레스와 마음';

  @override
  String get healthStringsAreaStressSub => '스트레스 수준과 호흡';

  @override
  String get healthStringsAreaChronic => '만성 질환 관리';

  @override
  String get healthStringsAreaChronicSub => '약, 측정, 검사를 한곳에서';

  @override
  String get healthStringsAreaTimeline => '타임라인';

  @override
  String get healthStringsAreaTimelineSub => '건강 관련 사건의 흐름';

  @override
  String get healthStringsAreaHealthAnalytics => '건강 분석';

  @override
  String get healthStringsAreaHealthAnalyticsSub => '추세와 상세 분석';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0회 세션';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '활성 $n개';
  }

  @override
  String get healthStringsLoading => '불러오는 중';

  @override
  String get healthStringsLoadError => '데이터를 불러오지 못했어요.';

  @override
  String get healthStringsSeeAll => '모든 측정';

  @override
  String get healthStringsBloodworkLink => '혈액 검사';

  @override
  String get healthMetricMovement => '움직임';

  @override
  String get healthBiologyVitalsHeader => '생물학 및 활력 징후';

  @override
  String get healthVitalTrendsTitle => '활력 징후 추이와 검사.';

  @override
  String get healthVitalTrendsHeader => '활력 징후 추이';

  @override
  String get healthBloodPanelHeader => '혈액 검사';

  @override
  String get healthLastBloodPanel => '최근 혈액 검사';

  @override
  String get healthNutrientPanelHeader => '영양소 검사';

  @override
  String get healthRecordsHeader => '건강 기록';

  @override
  String get healthAllergies => '알레르기';

  @override
  String get healthNotRecorded => '기록되지 않음';

  @override
  String get healthVitalHeartRate => '심박수';

  @override
  String get healthVitalBloodOxygen => '혈중 산소';

  @override
  String get healthVitalBodyTemp => '체온';

  @override
  String get healthVitalBloodGlucose => '혈당';

  @override
  String get healthBodyTopBarLabel => '건강 · 신체';

  @override
  String get healthBodyTrackingTitle => '신체 기록.';

  @override
  String get healthWeightTrend90d => '체중 추이 · 90일';

  @override
  String get healthLast5Measurements => '최근 5회 측정';

  @override
  String get healthNewMeasurementButton => '+ 새 측정';

  @override
  String get healthFromSmartScale => '스마트 체중계에서 가져오기';

  @override
  String get healthNutritionTopBarLabel => '건강 · 영양';

  @override
  String get healthDailyNutritionHeader => '일일 영양';

  @override
  String get healthTodaysBalanceTitle => '오늘의 균형.';

  @override
  String get healthMealTimelineHeader => '식사 타임라인';

  @override
  String get healthLowProteinWarning => '단백질 섭취가 적습니다. 단백질 셰이크를 고려해 볼 수 있습니다.';

  @override
  String get healthMacroCalories => '칼로리';

  @override
  String get healthMacroProtein => '단백질';

  @override
  String get healthMacroCarbs => '탄수화물';

  @override
  String get healthMacroFat => '지방';

  @override
  String get healthTrainingTopBarLabel => '건강 · 훈련';

  @override
  String get healthFitnessBodyHeader => '체력 및 신체';

  @override
  String get healthTrainingFormTitle => '훈련과 체력.';

  @override
  String get healthWeeklyProgressHeader => '주간 진행 상황';

  @override
  String get healthSparklineSoon => '미니 추이 그래프(예정)';

  @override
  String get healthTrainingProgramHeader => '훈련 프로그램';

  @override
  String get healthNoPlan => '계획 없음';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '활동 시간 $_temp0분';
  }

  @override
  String get healthBodyCompositionHeader => '체성분';

  @override
  String get healthNoDataYet => '아직 데이터가 없습니다.';

  @override
  String get healthStatWeight => '체중';

  @override
  String get healthStatFat => '체지방';

  @override
  String get healthStatMuscle => '근육';

  @override
  String get healthWellnessTopBarLabel => '건강 · 웰니스 점수';

  @override
  String get healthWellnessScoreTitle => '웰니스 점수';

  @override
  String get healthDailyReadinessSubtitle => '일일 준비도';

  @override
  String get healthTotalWellness => '종합 웰니스';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '신뢰도가 낮습니다($percent%). 일부 데이터(수면, HRV 또는 활동)가 누락되었습니다.';
  }

  @override
  String get healthDomainDistribution => '영역별 분석';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '최근 7일 · $start – $end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return '신뢰도 $percent%';
  }

  @override
  String get healthScoreLoadError => '지금은 점수를 계산할 수 없습니다.';

  @override
  String get healthDimFitness => '체력';

  @override
  String get healthDimStrength => '근력';

  @override
  String get healthDimSleep => '수면';

  @override
  String get healthDimNutrition => '영양';

  @override
  String get healthDimStress => '스트레스';

  @override
  String get healthDimCardio => '심혈관·대사';

  @override
  String get healthHowTitle => '점수 계산 방법';

  @override
  String get healthHowShrinkage =>
      '각 영역의 신뢰도는 기록한 데이터의 양에 따라 정해집니다. 신뢰도가 낮은 영역은 중립값인 70에 가깝게 조정되고 가중치가 낮아져, 적은 데이터만으로 높은 점수가 나오지 않도록 합니다.';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return '가중치 $weight% · 신뢰도 $confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim: 제외됨 — 아직 데이터가 부족합니다';
  }

  @override
  String healthHowStrain(Object delta) {
    return '전신 부담 조정: $delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return '회복 균형 조정: $delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0개 영역 중 $active개에 데이터가 충분합니다 · 평균 신뢰도 $percent%';
  }

  @override
  String get healthFactors => '요인';

  @override
  String get healthSuggestion => '제안';

  @override
  String get healthMedicalDisclaimer => '정보 제공용이며, 의료 조언이 아닙니다.';

  @override
  String get healthMedTopBarLabel => '건강 · 복약';

  @override
  String get healthMedSupplementHeader => '약 및 보충제';

  @override
  String get healthTodaysScheduleTitle => '오늘의 일정.';

  @override
  String get healthTodaysScheduleHeader => '오늘의 일정';

  @override
  String get healthNoMedsToday => '오늘 예정된 복약이 없습니다.';

  @override
  String get healthInteractionWarning => '상호작용 경고';

  @override
  String get healthInteractionWarningBody =>
      '마그네슘과 항생제를 2시간 이내의 간격으로 복용하면 상호작용이 생길 수 있습니다.';

  @override
  String get healthSupplementStackHeader => '보충제 조합';

  @override
  String get healthVitalsTopBarLabel => '건강 · 활력 징후';

  @override
  String get healthVitalSignalsTitle => '활력 징후.';

  @override
  String get healthBloodworkTopBarLabel => '건강 · 생물학 · 혈액 검사';

  @override
  String get healthAllMarkersTitle => '모든 지표.';

  @override
  String get healthAddPanelButton => '+ 검사 묶음 추가';

  @override
  String get healthDownloadPdf => 'PDF로 다운로드';

  @override
  String get healthShareWithDoctor => '의사와 공유';

  @override
  String get healthBloodworkFooterHelp =>
      '검사 결과 PDF를 끌어다 놓거나 사진을 찍으세요. AI가 지표를 자동으로 추출합니다. 참고 범위는 검사실별로 정규화됩니다.';

  @override
  String get healthMarkerLabel => '지표';

  @override
  String get healthNoteOptionalHint => '메모(선택 사항)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker을(를) 저장했습니다';
  }

  @override
  String get healthMarkerSearchHint => '지표 검색…';

  @override
  String get healthMarkerNotFound => '지표를 찾지 못했습니다';

  @override
  String get healthEnterNewValue => '새 값 입력';

  @override
  String get healthReferenceRange => '참고 범위';

  @override
  String get bloodTrendTitle => '추이';

  @override
  String get bloodTrendSingle =>
      '추이를 보려면 검사를 두 번 이상 받아야 합니다. 다음 검사 후 여기에 곡선이 표시됩니다.';

  @override
  String get bloodTrendLatest => '최근';

  @override
  String get bloodTrendPrevious => '이전';

  @override
  String get bloodTrendRising => '상승';

  @override
  String get bloodTrendFalling => '하락';

  @override
  String get bloodTrendStable => '안정적';

  @override
  String get bloodConsultPersistent =>
      '최근 두 번의 검사에서 이 값이 참고 범위를 벗어났습니다. 의료 전문가와 상담을 고려해 볼 수 있습니다.';

  @override
  String get bloodConsultSevere =>
      '이 값은 참고 범위에서 크게 벗어났습니다. 의료 전문가와 상담을 고려해 볼 수 있습니다.';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOS는 진단하지 않습니다. 본인의 데이터를 요약할 뿐입니다. 결정에 관해서는 의사와 상담하세요.';

  @override
  String get healthTrainingManagementTitle => '훈련 관리';

  @override
  String get healthAddProgram => '프로그램 추가';

  @override
  String get healthMedsManagementTitle => '약 및 보충제';

  @override
  String get healthNutritionLabTitle => '영양 연구실';

  @override
  String get healthRoutinesManagementTitle => '일일 및 주간 루틴';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 설문';

  @override
  String get healthTimelineScreenTitle => '건강 타임라인';

  @override
  String get healthConnectScreenTitle => '건강 서비스 연동';

  @override
  String get healthAnalyticsScreenTitle => '건강 분석';

  @override
  String homeTopBarAreas(Object date) {
    return '5개 영역 · $date';
  }

  @override
  String get homeDomainHealth => '건강';

  @override
  String get homeDomainFinance => '재정';

  @override
  String get homeDomainEducation => '학습';

  @override
  String get homeDomainLife => '생활';

  @override
  String get homeDomainVehicle => '차량';

  @override
  String homeVehicleWithName(Object name) {
    return '차량 · $name';
  }

  @override
  String get homeVehicleNoneAdded => '추가된 차량 없음';

  @override
  String homeVehicleService(Object date) {
    return '정비 $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '수면 $hours시간';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '연속 기록 $_temp0일';
  }

  @override
  String get healthStringsTrainingSessions => '최근 세션';

  @override
  String get healthStringsTrainingEmpty => '아직 운동 기록이 없어요.';

  @override
  String get healthStringsBodyComposition => '체성분';

  @override
  String get healthStringsBodyEmpty => '아직 신체 데이터가 없어요.';

  @override
  String get healthStringsNutritionToday => '오늘의 균형';

  @override
  String get healthStringsNutritionEmpty => '오늘은 식사 기록이 없어요.';

  @override
  String get healthStringsMeals => '식사';

  @override
  String get healthStringsCalories => '칼로리';

  @override
  String get healthStringsProtein => '단백질';

  @override
  String get healthStringsCarbs => '탄수화물';

  @override
  String get healthStringsFat => '지방';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return '목표 $target kcal';
  }

  @override
  String get healthStringsVitals => '활력 징후';

  @override
  String get healthStringsVitalsEmpty => '아직 활력 징후 기록이 없어요.';

  @override
  String get healthStringsMedsToday => '오늘의 일정';

  @override
  String get healthStringsMedsEmpty => '오늘은 약이 없어요.';

  @override
  String get healthStringsTaken => '복용함';

  @override
  String get healthStringsPending => '대기 중';

  @override
  String get healthStringsSupplementStack => '보충제 목록';

  @override
  String get healthStringsChronicTitle => '만성 질환 관리';

  @override
  String get healthStringsChronicIntro => '정기적인 약, 측정, 검사 기록을 한 화면에서 확인해요.';

  @override
  String get healthStringsBodyTitle => '신체 측정';

  @override
  String get healthStringsBodyRecords => '기록';

  @override
  String get healthStringsBodyNone => '아직 측정 기록이 없어요.';

  @override
  String get healthStringsScoreTitle => '건강 점수';

  @override
  String get healthStringsComponents => '구성 요소';

  @override
  String get healthStringsHowTitle => '점수 계산 방법';

  @override
  String get healthStringsLowConfidence => '신뢰도가 낮아요. 점수가 일부 데이터에 기반하고 있어요.';

  @override
  String get healthStringsPssBody =>
      'PSS-10은 채팅으로 답해요. 제가 10개의 질문을 하나씩 드리고, 마지막에 합계를 보여 드려 승인을 받아요. 시작하려면 채팅에 “PSS-10 하자”라고 써 주세요. 이것은 진단이나 의학적 해석이 아니에요.';

  @override
  String get healthStringsPssSafety =>
      '너무 벅차거나 안전하지 않다고 느껴지면 채팅에 써 주세요. 도움을 받을 수 있는 방법을 보여 드릴게요. 응급 상황에서는 현지 응급 전화번호로 전화하세요.';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '오늘 $minutes분';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '할 일 $completed/$_temp0개';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '가치 일치도 $score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '습관 $count개',
      one: '습관 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => '영역 · 생활';

  @override
  String get lifeTopBarHabits => '생활 · 습관';

  @override
  String get lifeTopBarQuarterlyPlan => '생활 · 분기 계획';

  @override
  String get lifeTopBarGoals => '생활 · 목표';

  @override
  String get lifeTopBarCharacter => '생활 · 성격';

  @override
  String get lifeTopBarMeditation => '생활 · 명상';

  @override
  String get lifeTopBarBreathing => '생활 · 호흡';

  @override
  String get lifeTopBarVision => '생활 · 비전';

  @override
  String get lifeTopBarLifestyle => '생활 · 라이프스타일';

  @override
  String get lifeTopBarFreedom => '생활 · 자유 시뮬레이터';

  @override
  String get lifeTopBarGratitude => '생활 · 감사';

  @override
  String get lifeCenterScreenTitle => '생활 센터';

  @override
  String get lifePillToday => '오늘';

  @override
  String get lifePillGoals => '목표';

  @override
  String get lifePillAlignment => '가치 일치도';

  @override
  String get lifePillCharacter => '성격';

  @override
  String get lifePillVision => '비전';

  @override
  String get lifeRoleTagPsychologist => '심리학자';

  @override
  String get lifeAddLife => '생활 추가';

  @override
  String get lifeHeroAlignmentThisMonth => '이번 달의 가치 일치도';

  @override
  String get lifeTodayAlignmentQuestion => '오늘 자신의 가치에 얼마나 맞게 살았나요?';

  @override
  String get lifeTodayHabits => '오늘의 습관';

  @override
  String get lifeTodayJournal => '오늘의 일기';

  @override
  String get lifeHabitsLoading => '습관 불러오는 중…';

  @override
  String get lifeNoHabitsYet => '아직 습관이 없습니다.';

  @override
  String get lifeAddHabit => '습관 추가';

  @override
  String get lifeGoalsLoading => '목표 불러오는 중…';

  @override
  String get lifeNoActiveQuarterlyPlan => '진행 중인 분기 계획이 없습니다.';

  @override
  String get lifeCreateQuarterlyPlanCta => '분기 계획 만들기';

  @override
  String get lifeGoalTotal => '합계';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '목표 $goalCount개 · 평균 $average · $week/12주',
      one: '목표 1개 · 평균 $average · $week/12주',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => '이번 분기';

  @override
  String get lifeMonthlyAlignmentTrend => '월별 가치 일치도 추이';

  @override
  String get lifeTrendThisWeek => '이번 주';

  @override
  String get lifeTrendAverage => '평균';

  @override
  String get lifeTrendLastWeek => '지난주';

  @override
  String get lifeTrendTwoWeeksAgo => '2주 전';

  @override
  String get lifeTrendThreeWeeksAgo => '3주 전';

  @override
  String get lifeTrendMonthly => '월간';

  @override
  String get lifeTrendRising => '상승';

  @override
  String get lifeTrendFalling => '하락';

  @override
  String get lifeTrendNotEnoughData => '아직 데이터가 부족합니다';

  @override
  String get lifeCharacterEmptyMessage =>
      '일기와 습관 데이터가 충분히 쌓이면 여기에 성격 특성이 표시됩니다.';

  @override
  String get lifeOpenCharacterFarm => '성격 농장 열기';

  @override
  String get lifeVisionEmptyMessage =>
      '아직 10년 후 비전을 작성하지 않았습니다. 삶의 각 영역에서 원하는 미래를 여기에 적어 보세요.';

  @override
  String get lifeOpenVisionNotebook => '비전 노트 열기';

  @override
  String get lifeJournalHint => '오늘 어떤 생각을 하고 있나요?';

  @override
  String get lifeSaveArrow => '저장 →';

  @override
  String get lifeJournalDefaultTitle => '일기';

  @override
  String get lifeJournalSaved => '일기를 저장했습니다';

  @override
  String get lifeHubTitle => '생활 · 추가';

  @override
  String get lifeHubSubtitle => '목표, 템플릿, 도구를 한 메뉴에서.';

  @override
  String get lifeHubSectionGoalMgmt => '목표 및 관리';

  @override
  String get lifeHubNewGoal => '새 목표';

  @override
  String get lifeHubNewGoalSub => 'SMART 목표 만들기';

  @override
  String get lifeHubQuarterlyPlan => '분기 계획';

  @override
  String get lifeHubQuarterlyPlanSub => '12주 · 비전 → 할 일';

  @override
  String get lifeHubHabits => '습관';

  @override
  String get lifeHubHabitsSub => '기록 + 진행 상황';

  @override
  String get lifeHubLifeCenter => '생활 센터';

  @override
  String get lifeHubLifeCenterSub => '오늘 중요했던 일을 기록하세요. 가치 일치도 점수에 반영됩니다';

  @override
  String get todayQuickChipLifeCenter => '+ 생활 센터';

  @override
  String get lifeHubLifestyle => '라이프스타일';

  @override
  String get lifeHubLifestyleSub => '일기에서 추출한 영화, 시리즈, 도서 및 게임';

  @override
  String get lifeHubTemplates => '템플릿 둘러보기';

  @override
  String get lifeHubTemplatesSub => '모든 영역을 위한 준비된 프로그램';

  @override
  String get lifeHubSectionTemplates => '생활 템플릿';

  @override
  String get lifeHubHabitFrameworks => '습관 형성 체계';

  @override
  String get lifeHubMeditationPrograms => '명상 프로그램';

  @override
  String get lifeHubBreathingExercises => '호흡 운동';

  @override
  String get lifeHubGratitudeJournalTemplate => '감사 및 일기';

  @override
  String get lifeHubGoalFrameworks => '목표 설정 체계';

  @override
  String get lifeHubSectionTools => '생활 도구';

  @override
  String get lifeHubProjects => '프로젝트';

  @override
  String get lifeHubProjectsSub => '이번 분기에 진행 중인 프로젝트';

  @override
  String get lifeHubCharacterFarm => '성격 농장';

  @override
  String get lifeHubCharacterFarmSub => '6가지 특성 · 장기 습관';

  @override
  String get lifeHubVisionNotebook => '비전 노트';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10년 후의 꿈';

  @override
  String get lifeHubFreedomSimulator => '자유 시뮬레이터';

  @override
  String get lifeHubFreedomSimulatorSub => '수동 소득과 지출 지속 가능 기간 비교';

  @override
  String get lifeHubLifeJournal => '생활 일기';

  @override
  String get lifeHubLifeJournalSub => '순간의 감정 + 하루 돌아보기';

  @override
  String get lifeHubBreathingSub => '연습 화면';

  @override
  String get lifeHubGratitudeJournal => '감사 일기';

  @override
  String get lifeHubGratitudeJournalSub => '3가지 항목 · 저녁 습관';

  @override
  String get lifeHubMeditationProgramsSub => '6개 프로그램 · 7–30일';

  @override
  String get lifeHabitsTitle => '습관';

  @override
  String get lifeHabitsEmptyTitle => '아직 추가한 습관이 없습니다';

  @override
  String get lifeHabitsEmptyHint => '시작하려면 아래의 + 버튼을 누르세요';

  @override
  String get lifeHabitsAllDone => '잘했어요! 모든 습관을 완료했어요!';

  @override
  String get lifeHabitsKeepGoing => '계속해 보세요. 거의 다 왔어요!';

  @override
  String get lifeHabitChained => '연결됨';

  @override
  String get lifeNewHabit => '새 습관';

  @override
  String get lifeHabitNameHint => '습관 이름...';

  @override
  String get lifeChooseIcon => '아이콘 선택';

  @override
  String get lifeFrequency => '빈도';

  @override
  String get lifeFreqDaily => '매일';

  @override
  String get lifeFreqWeekdays => '평일';

  @override
  String get lifeFreqWeekends => '주말';

  @override
  String get lifeFreqCustom => '사용자 지정';

  @override
  String get lifeFreqFlexible => '유연하게';

  @override
  String get lifeWeeklyTargetLabel => '주당 일수';

  @override
  String get lifeWeeklyTargetHint => '하루를 놓쳐도 괜찮아요. 한 주 전체로 계산해요.';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '이번 주 $done/$target';
  }

  @override
  String get lifeAddHabitButton => '습관 추가';

  @override
  String get lifeQpEmptyTitle => '진행 중인 분기 계획이 없습니다';

  @override
  String get lifeQpEmptyBody => '12주 계획을 만들고\n중요한 일에 에너지를 집중하세요.';

  @override
  String get lifeQpCreateButton => '분기 계획 만들기';

  @override
  String get lifeQpNotStarted => '계획이 아직 시작되지 않았습니다';

  @override
  String get lifeQpCompleted => '계획을 완료했습니다';

  @override
  String get lifeQpVision => '비전';

  @override
  String get lifeQpVisionPlaceholder => '눌러서 이번 분기 비전을 작성하세요...';

  @override
  String get lifeQpAddFirstGoal => '+ 버튼을 눌러 첫 목표를 추가하세요(최대 4개)';

  @override
  String get lifeQpTimelineTitle => '12주 타임라인';

  @override
  String get lifeQpVisionStatementTitle => '비전 선언문';

  @override
  String get lifeQpVisionHint => '이번 분기에 무엇에 집중하고 싶나요?';

  @override
  String get lifeSave => '저장';

  @override
  String get lifeNewGoalTitle => '새 목표';

  @override
  String get lifeEditGoalTitle => '목표 수정';

  @override
  String get lifeGoalName => '목표 이름';

  @override
  String get lifeDescriptionOptional => '설명(선택 사항)';

  @override
  String get lifeModule => '모듈';

  @override
  String get lifeTargetValue => '목표값';

  @override
  String get lifeUnit => '단위';

  @override
  String get lifeCurrentValue => '현재 값';

  @override
  String get lifePriorityRange => '우선순위(1-4)';

  @override
  String get lifeAdd => '추가';

  @override
  String get lifeUpdate => '업데이트';

  @override
  String get lifeModuleHealth => '건강';

  @override
  String get lifeModuleEducation => '학습';

  @override
  String get lifeModuleFinance => '재정';

  @override
  String get lifeModuleLife => '생활';

  @override
  String get lifeDeleteGoalTitle => '목표 삭제';

  @override
  String get lifeCancel => '취소';

  @override
  String get lifeDelete => '삭제';

  @override
  String get lifeDeletePlanTitle => '계획 삭제';

  @override
  String get lifeDeletePlanConfirm => '이 분기 계획을 삭제할까요?';

  @override
  String get lifeCenterDailyAlignment => '일일 가치 일치도';

  @override
  String get lifeCenterScoreEducation => '학습';

  @override
  String get lifeCenterScoreHealth => '건강';

  @override
  String get lifeCenterScoreFinance => '재정';

  @override
  String get lifeCenterScoreLifeCenter => '생활 센터';

  @override
  String get lifeCenterScoreSleep => '수면';

  @override
  String get lifeCenterLongTermQuestion => '장기 목표를 위해 오늘 무엇을 했나요?';

  @override
  String get lifeCenterEntryHint => '예: 시험 공부 2시간, 입사지원서 3건 제출...';

  @override
  String get lifeCenterCategory => '카테고리';

  @override
  String get lifeCenterAddEntry => '기록 추가';

  @override
  String get lifeCenterNoEntries => '아직 기록이 없습니다. 진행 상황을 돌아보세요.';

  @override
  String get lifeCenterEmptyEntryWarning => '진행 상황에 관해 적어 주세요';

  @override
  String get lifeGoalCreateTitle => '목표 만들기';

  @override
  String get lifeGoalCreateSubtitle => 'SMART 목표 정의하기';

  @override
  String get lifeGoalInfoSection => '목표 세부 정보';

  @override
  String get lifeGoalFieldTitle => '제목';

  @override
  String get lifeGoalTitleHint => '목표의 이름';

  @override
  String get lifeGoalFieldDescription => '설명';

  @override
  String get lifeGoalDescriptionHint => '목표를 자세히 설명하세요';

  @override
  String get lifeGoalCategory => '카테고리';

  @override
  String get lifeGoalCatHealth => '건강';

  @override
  String get lifeGoalCatFinance => '재정';

  @override
  String get lifeGoalCatEducation => '학습';

  @override
  String get lifeGoalCatCareer => '경력';

  @override
  String get lifeGoalCatRelationships => '관계';

  @override
  String get lifeGoalCatPersonalGrowth => '개인 성장';

  @override
  String get lifeGoalTermType => '목표 기간';

  @override
  String get lifeGoalTermShort => '단기';

  @override
  String get lifeGoalTermShortRange => '1-3개월';

  @override
  String get lifeGoalTermMedium => '중기';

  @override
  String get lifeGoalTermMediumRange => '3-12개월';

  @override
  String get lifeGoalTermLong => '장기';

  @override
  String get lifeGoalTermLongRange => '1-5년';

  @override
  String get lifeGoalMeasurable => '측정 가능한 목표';

  @override
  String get lifeGoalTargetValue => '목표값';

  @override
  String get lifeGoalUnit => '단위';

  @override
  String get lifeGoalUnitHint => 'km, \$, 권...';

  @override
  String get lifeGoalDeadline => '마감일';

  @override
  String get lifeGoalPickDate => '날짜 선택...';

  @override
  String get lifeGoalMilestones => '중간 목표';

  @override
  String get lifeGoalAddMilestone => '중간 목표 추가';

  @override
  String get lifeGoalPriority => '우선순위';

  @override
  String get lifeGoalPriorityLow => '낮음';

  @override
  String get lifeGoalPriorityMedium => '보통';

  @override
  String get lifeGoalPriorityHigh => '높음';

  @override
  String get lifeGoalPriorityCritical => '매우 중요';

  @override
  String get lifeGoalCreateButton => '목표 만들기';

  @override
  String get lifeGoalActiveGoals => '진행 중인 목표';

  @override
  String get lifeMilestoneDialogTitle => '중간 목표';

  @override
  String get lifeMilestoneNameHint => '하위 목표 이름';

  @override
  String get lifeMilestoneDateOptional => '날짜 선택(선택 사항)';

  @override
  String get lifeGoalEmptyTitleWarning => '목표 제목을 입력하세요';

  @override
  String get lifeGoalCreated => '목표를 만들었습니다';

  @override
  String get lifeLifestyleHubTitle => '라이프스타일 허브';

  @override
  String get lifeLifestyleTabWatch => '시청 중';

  @override
  String get lifeLifestyleTabLibrary => '라이브러리';

  @override
  String get lifeLifestyleTabPlay => '게임';

  @override
  String get lifeLifestyleAddComingSoon => '예정: 활동 추가';

  @override
  String get lifeLifestyleEmptyWatch => '아직 영화나 시리즈가 없습니다';

  @override
  String get lifeLifestyleEmptyRead => '아직 도서가 없습니다';

  @override
  String get lifeLifestyleEmptyPlay => '아직 게임이나 취미가 없습니다';

  @override
  String get lifeMeditationTitle => '명상 프로그램';

  @override
  String get lifeMeditationSubtitle => '입문부터 고급까지 단계별 연습';

  @override
  String get lifeMeditationSessions => '세션';

  @override
  String get lifeMeditationStart => '프로그램 시작';

  @override
  String get lifeBreathingTitle => '호흡 타이머.';

  @override
  String get lifeBreathingPhaseInhale => '들이쉬기';

  @override
  String get lifeBreathingPhaseHold => '멈추기';

  @override
  String get lifeBreathingPhaseExhale => '내쉬기';

  @override
  String get lifeBreathingRhythm => '리듬';

  @override
  String get lifeBreathingPatternBox => '박스 호흡';

  @override
  String get lifeBreathingPatternCalm => '차분한 호흡';

  @override
  String get lifeBreathingPatternBalance => '균형 호흡';

  @override
  String get lifeBreathingPatternLong => '긴 호흡';

  @override
  String get lifeBreathingPause => '일시 정지';

  @override
  String get lifeBreathingResume => '다시 시작';

  @override
  String get lifeCharacterTitle => '성격 농장.';

  @override
  String get lifeCharacterAvgLast30d => '평균 · 최근 30일';

  @override
  String get lifeCharacterFooter =>
      '특성 점수는 일기, 습관, 재정 및 기분 데이터의 상관관계로 자동 계산됩니다. 직접 수정할 수 없으며 생활하면서 변화합니다.';

  @override
  String get lifeFreedomTitle => '자유까지 얼마나 남았을까요?';

  @override
  String get lifeFreedomNetWorth => '순자산';

  @override
  String get lifeFreedomPassiveIncome => '수동 소득';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ 월 · 배당금 + 이자';

  @override
  String get lifeFreedomMonthlySpendLabel => '매달 쓰고 싶은 금액';

  @override
  String get lifeFreedomAssumptions => '가정';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '월별 DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '예상 연간 수익률';

  @override
  String get lifeFreedomAssumptionInflation => '인플레이션';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '안전 인출률';

  @override
  String get lifeFreedomAssumptionTargetCapital => '목표 자본';

  @override
  String get lifeFreedomDisclaimer =>
      '이 결과는 추정치이며 투자 조언이 아닙니다. 가정을 바꾸어 모델을 조정할 수 있습니다.';

  @override
  String get lifeGratitudeTitle => '오늘의 감사.';

  @override
  String get lifeGratitudePrompt => '‘오늘 감사한 일 3가지...’';

  @override
  String get lifeGratitudeHint1 => '첫 번째...';

  @override
  String get lifeGratitudeHint2 => '두 번째...';

  @override
  String get lifeGratitudeHint3 => '세 번째...';

  @override
  String get lifeGratitudeSkip => '건너뛰기';

  @override
  String get lifeGratitudeSaved => '오늘의 감사 기록을 저장했습니다.';

  @override
  String get lifeGratitudeLast7DaysPattern => '최근 7일의 패턴';

  @override
  String get lifeVisionYear1 => '1년 후.';

  @override
  String get lifeVisionYear3 => '3년 후.';

  @override
  String get lifeVisionYear5 => '5년 후.';

  @override
  String get lifeVisionYear10 => '10년 후.';

  @override
  String get lifeVisionEdit => '수정';

  @override
  String get lifeVisionChipFamily => '+ 가족';

  @override
  String get lifeVisionChipPlace => '+ 장소';

  @override
  String get lifeVisionChipWork => '+ 일';

  @override
  String get lifeVisionChipHabit => '+ 습관';

  @override
  String get lifeVisionChipRelationship => '+ 관계';

  @override
  String get lifeVisionFooter => '비전은 목표와 가치 일치도 패널에 반영됩니다. 목표 일치도 보기 →';

  @override
  String get lifeProjectDetailHeader => '프로젝트 세부 정보';

  @override
  String get lifeProjectStatus => '상태';

  @override
  String get lifeProjectCompleted => '완료됨';

  @override
  String get lifeProjectInProgress => '진행 중';

  @override
  String get lifeProjectMilestones => '중간 목표';

  @override
  String get lifeProjectRequiredResources => '필요 자원';

  @override
  String get miscVehicleTopBarLabel => '영역 · 차량';

  @override
  String get miscVehicleHubChip => '+ 주유 / 정비 / 템플릿';

  @override
  String get miscVehiclePillToday => '오늘';

  @override
  String get miscVehiclePillService => '정비';

  @override
  String get miscVehiclePillInsurance => '보험';

  @override
  String get miscVehiclePillFuel => '연료';

  @override
  String get miscVehiclePillCost => '비용';

  @override
  String get miscVehiclePillVehicles => '차량';

  @override
  String get miscVehicleHubSheetTitle => '차량 · 추가';

  @override
  String get miscVehicleHubSheetSubtitle => '주유, 정비, 비용 또는 유지보수 템플릿을 추가하세요.';

  @override
  String get miscVehicleSectionQuickAdd => '빠른 추가';

  @override
  String get miscVehicleQuickFuelTitle => '주유';

  @override
  String get miscVehicleQuickFuelSub => '리터, 가격, 주유소';

  @override
  String get miscVehicleQuickServiceTitle => '정비 기록';

  @override
  String get miscVehicleQuickServiceSub => '오일, 필터, 부품';

  @override
  String get miscVehicleQuickExpenseTitle => '지출';

  @override
  String get miscVehicleQuickExpenseSub => '주차, 통행료, 보험';

  @override
  String get miscVehicleSectionTemplates => '유지보수 템플릿';

  @override
  String get miscVehicleTplScheduleTitle => '정비 일정';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · 기본';

  @override
  String get miscVehicleTplByFuelTitle => '연료 종류별';

  @override
  String get miscVehicleTplByFuelSub => '가솔린, 디젤, 하이브리드/전기차별';

  @override
  String get miscVehicleTplSeasonalTitle => '계절별 준비';

  @override
  String get miscVehicleTplSeasonalSub => '겨울(10월) · 여름(3월)';

  @override
  String get miscVehicleKpiConsumption => '연료 소비';

  @override
  String get miscVehicleKpiConsumptionSub => '최근 30일 평균';

  @override
  String get miscVehicleKpiThisMonth => '이번 달';

  @override
  String get miscVehicleKpiMonthly => '월간';

  @override
  String get miscVehicleKpiMonthlySub => '연료 + 정비';

  @override
  String get miscProgramsTopBarLabel => '프로그램';

  @override
  String get miscProgramsHeroSubtitle =>
      '여러 날에 걸친 구성으로 차근차근 변화합니다. 하나의 습관보다 훨씬 깊은 변화를 만듭니다.';

  @override
  String get miscSectionActive => '진행 중';

  @override
  String get miscProgramUnknown => '알 수 없음';

  @override
  String get miscProgramsSectionLibrary => '라이브러리';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '$currentDay / $total일 차';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0일';
  }

  @override
  String get miscProgramCtaActive => '진행 중';

  @override
  String get miscProgramStart => '프로그램 시작';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ ‘$name’ 프로그램을 시작했습니다';
  }

  @override
  String get miscProgramDetailTopBarLabel => '프로그램';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return '$currentDay일 차 · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '‘$name’을(를) 다시 시작했습니다';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $day일 차 완료 · 새 루틴 $_temp0개 추가';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ $day일 차 완료';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '‘$name’을(를) 처음부터 다시 시작했습니다';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ ‘$name’ 프로그램을 시작했습니다';
  }

  @override
  String get miscProgramStartButton => '프로그램 시작';

  @override
  String get miscProgramSectionDays => '일정';

  @override
  String get miscProgramPauseButton => '프로그램 일시 정지';

  @override
  String miscProgramPausedSnack(Object name) {
    return '‘$name’을(를) 일시 정지했습니다. 언제든 다시 시작하세요';
  }

  @override
  String get miscProgramAbandonTitle => '프로그램을 그만둘까요?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '‘$name’을(를) 중지합니다. 진행 상황은 저장되며 언제든 다시 시작할 수 있습니다.';
  }

  @override
  String get miscCancel => '취소';

  @override
  String get miscProgramAbandonConfirm => '그만두기';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '‘$name’을(를) 중지했습니다';
  }

  @override
  String get miscProgramAbandonFooter => '프로그램 그만두기';

  @override
  String miscProgramDayLabel(Object day) {
    return '$day일 차';
  }

  @override
  String get miscProgramPausedBadge => '일시 정지됨';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '‘$name’은(는) 현재 일시 정지 상태입니다. 언제든 다시 시작하면 멈춘 날부터 이어서 진행하며, 날짜를 잃지 않습니다.';
  }

  @override
  String get miscProgramResumeButton => '다시 시작';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '오늘 — $day일 차';
  }

  @override
  String get miscProgramTodayDone => '오늘 완료함 ✓';

  @override
  String get miscProgramCompleteToday => '오늘 완료하기';

  @override
  String get miscProgramFinishedBadge => '완료됨';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0일 완료 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => '스마트 빌더에서 나만의 루틴 만들기';

  @override
  String get miscProgramRestartButton => '프로그램 처음부터 다시 시작';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '$week주 차 · 나에게 온 편지';
  }

  @override
  String get miscProgramLetterPreparing => '편지를 준비하는 중…';

  @override
  String get miscZRaporuTopBarLabel => '생활 · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '보고서 $_temp0개';
  }

  @override
  String get miscZRaporuTitle => '일일 Z-Report';

  @override
  String get miscZRaporuSubtitle => '5분 안에 하루를 정리하세요';

  @override
  String get miscZRaporuMicroTip =>
      '매일 Z-Report를 꾸준히 작성해 보세요! 최근 7일 동안 보고서를 4개 보냈어요.';

  @override
  String get miscZRaporuRecording => '녹음 중...';

  @override
  String get miscZRaporuTapToSpeak => '눌러서 말하기';

  @override
  String get miscZRaporuTextHint => '또는 여기에 입력하세요...';

  @override
  String get miscZRaporuExtractFields => '추출할 항목';

  @override
  String get miscZRaporuModuleHealth => '건강';

  @override
  String get miscZRaporuModuleFinance => '재정';

  @override
  String get miscZRaporuModuleEducation => '학습';

  @override
  String get miscZRaporuModuleLife => '생활';

  @override
  String get miscZRaporuSubmit => '내 보고서 제출';

  @override
  String get miscZRaporuExtractedData => '추출된 데이터';

  @override
  String get miscZRaporuPreviousReports => '이전 보고서';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '데이터 항목 $_temp0개를 추출했습니다';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => '텍스트를 입력하거나 녹음하세요';

  @override
  String get miscZRaporuProcessing => '보고서 처리 중...';

  @override
  String get miscPaywallDisclaimerHeader => '안내';

  @override
  String get miscPaywallDisclaimerBody =>
      '구독은 각 이용 기간이 끝날 때 자동으로 갱신되며, 언제든 취소할 수 있습니다. App Store / Google Play를 통해 결제됩니다. ';

  @override
  String get miscPaywallRightOfWithdrawal => '청약 철회권';

  @override
  String get miscPaywallTermsOfUse => '이용약관';

  @override
  String get miscPaywallPrivacyNotice => '개인정보 안내';

  @override
  String get miscPaywallFree => '무료';

  @override
  String get miscPaywallProductUnavailable =>
      '지금은 스토어에서 선택한 상품을 불러올 수 없습니다. 잠시 후 다시 시도하세요.';

  @override
  String get miscPaywallPurchasePending => '구매 승인을 기다리는 중입니다. 확인되면 알림을 받게 됩니다.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '복원 실패: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain은(는) Premium 기능입니다';
  }

  @override
  String get miscPaywallLockedBody => '구독을 시작하여 모든 영역과 고급 분석을 이용하세요.';

  @override
  String get miscPaywallUpgrade => '업그레이드';

  @override
  String get miscWeeklyTopBarLabel => '생활 · 돌아보기';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => '이번 주의 핵심';

  @override
  String get miscWeeklyAiRoleTag => '돌아보기 · AI';

  @override
  String get miscWeeklySectionRetreat => '주간 돌아보기';

  @override
  String get miscErrorStateTitle => '문제가 발생했습니다';

  @override
  String get onboardingConsentDialogTitle => '최종 확인';

  @override
  String get onboardingConsentIntro => 'LifeOS를 사용하기 전에 다음 내용을 확인해 주세요:';

  @override
  String get onboardingConsentPrivacyTitle => '개인정보 처리방침을 읽었으며 동의합니다';

  @override
  String get onboardingConsentPrivacyLink => '개인정보 처리방침 읽기';

  @override
  String get onboardingConsentTermsTitle => '이용약관에 동의합니다';

  @override
  String get onboardingConsentTermsLink => '약관 읽기';

  @override
  String get onboardingConsentAiTitle => 'AI 기능 켜기(질문이 AI 서비스에서 처리됩니다)';

  @override
  String get onboardingConsentAiHint =>
      '이전 데이터는 AI 학습에 사용되지 않습니다. 나 → 개인정보에서 나중에 끌 수 있습니다.';

  @override
  String get onboardingConsentSyncTitle => '클라우드 동기화(선택 사항)';

  @override
  String get onboardingConsentSyncHint => '여러 기기 간 동기화에 사용됩니다. 원하지 않으면 꺼 두세요.';

  @override
  String get onboardingConsentCancelButton => '취소';

  @override
  String get onboardingConsentConfirmButton => '확인하고 시작';

  @override
  String get onboardingRecoTopBar => '맞춤 추천';

  @override
  String get onboardingRecoTitle => '어디서 시작할까요?';

  @override
  String get onboardingRecoSubtitle => '영역을 선택하면 과학적 근거가 있는 입문 구성을 제안해 드릴게요.';

  @override
  String get onboardingRecoFocusSleep => '더 나은 수면';

  @override
  String get onboardingRecoFocusFitness => '움직임';

  @override
  String get onboardingRecoFocusMind => '마음 / 스트레스';

  @override
  String get onboardingRecoFocusLearning => '학습 / 집중';

  @override
  String get onboardingRecoFocusNutrition => '영양';

  @override
  String get onboardingRecoFocusNewHabit => '새 습관';

  @override
  String get onboardingRecoSeededNote => '초기 설정 답변을 바탕으로 선택했습니다. 원하면 변경하세요.';

  @override
  String get onboardingRecoDailyTimeLabel => '하루에 쓸 시간';

  @override
  String get onboardingRecoTimeLow => '가볍게 · 5분';

  @override
  String get onboardingRecoTimeMedium => '적당히 · 15분';

  @override
  String get onboardingRecoTimeHigh => '넉넉하게 · 45분';

  @override
  String get onboardingRecoStructureTitle => '안내에 따라 진행하는 프로그램을 원해요';

  @override
  String get onboardingRecoStructureSubtitle => '여러 날에 걸쳐 단계별로 진행하는 과정을 추가합니다.';

  @override
  String get onboardingRecoForYouLabel => '맞춤 추천';

  @override
  String get onboardingRecoProgramLabel => '프로그램';

  @override
  String get onboardingRecoProgramSubtitle => '안내에 따른 과정';

  @override
  String get onboardingRecoRoutinesLabel => '루틴';

  @override
  String get onboardingRecoAddAllButton => '모두 추가';

  @override
  String get onboardingRecoSkip => '지금은 건너뛰기';

  @override
  String get onboardingPersonaHeaderLabel => '정체성 선택';

  @override
  String get onboardingPersonaTitle => '어떤 사람인가요?';

  @override
  String get onboardingPersonaSubtitle =>
      '선택에 따라 대시보드, 기본 목표 및 AI 제안을 구성하여 LifeOS를 맞춤 설정합니다.';

  @override
  String get onboardingPersonaConfirmEmpty => '정체성을 선택하세요';

  @override
  String get onboardingPersonaConfirmSelected => '내 정체성 확인 →';

  @override
  String get onboardingPersonaAthleteTitle => '운동인';

  @override
  String get onboardingPersonaAthleteTagline => '성과, 회복, 훈련';

  @override
  String get onboardingPersonaProfessionalTitle => '직장인';

  @override
  String get onboardingPersonaProfessionalTagline => '생산성, 재정, 균형';

  @override
  String get onboardingPersonaStudentTitle => '학생';

  @override
  String get onboardingPersonaStudentTagline => '공부, 암기 카드, 집중';

  @override
  String get onboardingPersonaParentTitle => '부모';

  @override
  String get onboardingPersonaParentTagline => '가족, 루틴, 계획';

  @override
  String get onboardingPersonaRetireeTitle => '은퇴자';

  @override
  String get onboardingPersonaRetireeTagline => '건강, 교류, 취미';

  @override
  String get onboardingPersonaEntrepreneurTitle => '창업가';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, 지표, 성장';

  @override
  String get onboardingPersonaCustomTitle => '사용자 지정';

  @override
  String get onboardingPersonaCustomTagline => '모든 대시보드를 켜고 직접 설정';

  @override
  String get onboardingHealthAppBarTitle => '건강 프로필';

  @override
  String get onboardingHealthStep1Title => '기본 정보';

  @override
  String get onboardingHealthStep1Desc =>
      '기초대사량(BMR)과 일일 총에너지 소비량(TDEE)을 정확히 계산하는 데 필요합니다.';

  @override
  String get onboardingHealthFillAllError => '모든 항목을 입력하세요';

  @override
  String get onboardingHealthGenderMale => '남성';

  @override
  String get onboardingHealthGenderFemale => '여성';

  @override
  String get onboardingHealthFieldAge => '나이';

  @override
  String get onboardingHealthFieldHeight => '키';

  @override
  String get onboardingHealthFieldWeight => '체중';

  @override
  String get onboardingHealthStep2Title => '병력';

  @override
  String get onboardingHealthStep2Desc => '현재 질환, 알레르기 또는 복용 중인 약이 있나요?';

  @override
  String get onboardingHealthAddMedicalItem => '의료 항목 추가(선택 사항)';

  @override
  String get onboardingHealthStep3Title => '주요 목표';

  @override
  String get onboardingHealthStep3Desc => '무엇을 이루고 싶나요?';

  @override
  String get onboardingHealthGoalCut => '체지방 감량';

  @override
  String get onboardingHealthGoalBulk => '체중 증량';

  @override
  String get onboardingHealthGoalMaintain => '유지';

  @override
  String get onboardingHealthGoalRecomp => '체성분 개선';

  @override
  String get onboardingHealthStep4Title => '활동 수준';

  @override
  String get onboardingHealthStep4Desc => '평소 얼마나 활동적인가요?';

  @override
  String get onboardingHealthActivitySedentary => '주로 앉아서 생활(1.2)';

  @override
  String get onboardingHealthActivityLight => '가벼운 활동(1.375)';

  @override
  String get onboardingHealthActivityModerate => '보통 수준의 활동(1.55)';

  @override
  String get onboardingHealthActivityActive => '활동적(1.725)';

  @override
  String get onboardingHealthStep5Title => '선호하는 식단';

  @override
  String get onboardingHealthStep5Desc => '주요 영양소를 어떻게 배분하고 싶나요?';

  @override
  String get onboardingHealthDietBalanced => '균형형';

  @override
  String get onboardingHealthDietHighProtein => '고단백';

  @override
  String get onboardingHealthDietLowCarb => '저탄수화물';

  @override
  String get onboardingHealthStep6Title => '운동 구성';

  @override
  String get onboardingHealthStep6Desc => '주간 분할 운동을 정하세요.';

  @override
  String get onboardingHealthStep6Placeholder => '분할 운동 구성 초안... 지금은 다음을 누르세요.';

  @override
  String get onboardingHealthStep7Title => '운동 만들기';

  @override
  String get onboardingHealthStep7Desc => '요일별 운동을 선택하세요.';

  @override
  String get onboardingHealthStep7Placeholder =>
      '루틴을 구성하세요... 다음을 눌러 유산소 운동으로 이동하세요';

  @override
  String get onboardingHealthStep8Title => '유산소 운동 목표';

  @override
  String get onboardingHealthStep8Desc => '주간 목표 시간(분).';

  @override
  String get onboardingHealthFieldMinPerWeek => '분 / 주';

  @override
  String get onboardingHealthStep9Title => '수분 섭취 목표';

  @override
  String get onboardingHealthStep9Desc => '체중 1kg당 35ml를 권장합니다.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / 일';

  @override
  String get onboardingHealthStep10Title => '수면 목표';

  @override
  String get onboardingHealthStep10Desc => '매일 밤 7–9시간을 목표로 하세요.';

  @override
  String get onboardingHealthFieldHours => '시간';

  @override
  String get onboardingHealthStep11Title => '검토 및 계산 엔진 구성';

  @override
  String get onboardingHealthStep11Desc => '계산된 기본값입니다.';

  @override
  String get onboardingHealthSummaryGoal => '목표';

  @override
  String get onboardingHealthSummaryTargetCalories => '목표 칼로리';

  @override
  String get onboardingHealthSummaryProtein => '단백질';

  @override
  String get onboardingHealthSummaryFat => '지방';

  @override
  String get onboardingHealthSummaryCarbs => '탄수화물';

  @override
  String get onboardingHealthSubmitBuilding => '구성 중...';

  @override
  String get onboardingHealthSubmitButton => '설정 완료';

  @override
  String get onboardingWizardBack => '뒤로';

  @override
  String get onboardingFinanceAppBarTitle => '재정 설정';

  @override
  String get onboardingFinanceSkip => '건너뛰기';

  @override
  String get onboardingFinanceStep1Title => '수입 유형';

  @override
  String get onboardingFinanceStep1Subtitle => '주 수입은 어떻게 얻나요?';

  @override
  String get onboardingFinanceIncomeSalary => '급여';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '자영업 / 프리랜서';

  @override
  String get onboardingFinanceIncomeMixed => '혼합';

  @override
  String get onboardingFinancePayFreqLabel => '급여 지급 주기';

  @override
  String get onboardingFinancePayWeekly => '매주';

  @override
  String get onboardingFinancePayBiweekly => '2주마다';

  @override
  String get onboardingFinancePayMonthly => '매월';

  @override
  String get onboardingFinanceStep2Title => '월간 금액';

  @override
  String get onboardingFinanceStep2Subtitle => '대략적인 월간 금액을 입력하세요.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '월수입';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '월 고정 지출';

  @override
  String get onboardingFinanceDailyNetBudget => '일일 순예산';

  @override
  String get onboardingFinanceStep3Title => '채무 및 의무';

  @override
  String get onboardingFinanceStep3Subtitle => '현재 부채나 지속적인 지급 의무가 있나요?';

  @override
  String get onboardingFinanceDebtNo => '부채 없음';

  @override
  String get onboardingFinanceDebtYes => '부채 있음';

  @override
  String get onboardingFinanceObligationLabel => '의무 수준';

  @override
  String get onboardingFinanceLevelLow => '낮음';

  @override
  String get onboardingFinanceLevelMedium => '보통';

  @override
  String get onboardingFinanceLevelHigh => '높음';

  @override
  String get onboardingFinanceStep4Title => '위험 성향';

  @override
  String get onboardingFinanceStep4Subtitle => '투자 위험을 어느 정도 감수할 수 있나요?';

  @override
  String get onboardingFinanceRiskConservative => '보수적';

  @override
  String get onboardingFinanceRiskBalanced => '균형적';

  @override
  String get onboardingFinanceRiskAggressive => '공격적';

  @override
  String get onboardingFinanceHorizonLabel => '투자 기간';

  @override
  String get onboardingFinanceHorizonShort => '단기(2년 미만)';

  @override
  String get onboardingFinanceHorizonMedium => '중기(2–5년)';

  @override
  String get onboardingFinanceHorizonLong => '장기(5년 이상)';

  @override
  String get onboardingFinanceStep5Title => '포트폴리오';

  @override
  String get onboardingFinanceStep5Subtitle =>
      '원하면 기존 자산을 추가하세요. 이 단계는 건너뛸 수 있습니다.';

  @override
  String get onboardingFinanceAddAsset => '자산 추가';

  @override
  String get onboardingFinanceStep6Title => '저축 목표';

  @override
  String get onboardingFinanceStep6Subtitle => '재정 목표를 설정하세요.';

  @override
  String get onboardingFinanceSavingsRate => '저축률';

  @override
  String get onboardingFinanceEmergencyFund => '비상금';

  @override
  String get onboardingFinanceMonthlySavings => '월 저축액';

  @override
  String get onboardingFinanceEmergencyFundTarget => '비상금 목표';

  @override
  String get onboardingFinanceStep7Title => '검토 및 생성';

  @override
  String get onboardingFinanceStep7Subtitle => '재정 환경이 준비되었습니다.';

  @override
  String get onboardingFinanceSubmitButton => '설정 마치기';

  @override
  String get onboardingFinanceSummaryIncomeType => '수입 유형';

  @override
  String get onboardingFinanceSummaryPayFreq => '급여 지급 주기';

  @override
  String get onboardingFinanceSummaryFixedExpense => '고정 지출';

  @override
  String get onboardingFinanceSummaryRiskProfile => '위험 성향';

  @override
  String get onboardingFinanceSummaryHorizon => '기간';

  @override
  String get onboardingFinanceSummaryAssets => '자산';

  @override
  String get onboardingFinanceSummaryTargetSavings => '목표 저축액';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '자산 추가';

  @override
  String get onboardingFinanceAssetFieldType => '유형';

  @override
  String get onboardingFinanceAssetFieldName => '이름(선택 사항)';

  @override
  String get onboardingFinanceDialogCancel => '취소';

  @override
  String get onboardingFinanceDialogAdd => '추가';

  @override
  String get routinesTopBarTitle => '내 루틴';

  @override
  String get routinesNewFab => '새 루틴';

  @override
  String get routinesModuleAll => '전체';

  @override
  String get routinesModuleHealth => '건강';

  @override
  String get routinesModuleLife => '생활';

  @override
  String get routinesModuleEducation => '학습';

  @override
  String get routinesModuleFinance => '재정';

  @override
  String get routinesActiveHeading => '진행 중인 루틴';

  @override
  String get routinesSearchHint => '루틴 검색…';

  @override
  String get routinesNoFilterMatch => '필터에 맞는 루틴이 없습니다';

  @override
  String get routinesEmptyTitle => '아직 루틴이 없습니다';

  @override
  String get routinesEmptySubtitle => '템플릿 라이브러리에서 선택하거나 처음부터 직접 만드세요.';

  @override
  String get routinesBrowseTemplates => '템플릿 둘러보기';

  @override
  String get routinesDeleteDialogTitle => '루틴을 삭제할까요?';

  @override
  String get routinesCancel => '취소';

  @override
  String get routinesDelete => '삭제';

  @override
  String get routinesGentleStreakTooltip => '유연한 연속 기록: 한 번 건너뛰어도 유지';

  @override
  String get routinesCompleteTodayTooltip => '오늘 완료하기';

  @override
  String get routinesDetailTopBarTitle => '루틴';

  @override
  String get routinesPillCritical => '매우 중요';

  @override
  String get routinesPillGentleStreak => '유연한 연속 기록';

  @override
  String get routinesPillStrictStreak => '엄격한 연속 기록';

  @override
  String get routinesHeatmapSectionLabel => '최근 12주';

  @override
  String get routinesConsistencySectionLabel => '꾸준함 · 7일 평균';

  @override
  String get routinesEditButton => '수정';

  @override
  String get routinesCompleteTodayButton => '오늘 완료하기';

  @override
  String get routinesDeleteRoutineButton => '루틴 삭제';

  @override
  String get routinesTemplateSourceLabel => '템플릿 출처';

  @override
  String get routinesIdentityLabel => '정체성 · 이유';

  @override
  String get routinesNotesLabel => '메모';

  @override
  String get routinesConsistencyChartEmpty => '며칠 동안 완료하면 여기에 꾸준함 곡선이 표시됩니다.';

  @override
  String get routinesBuilderEditTopBar => '수정';

  @override
  String get routinesBuilderNewTopBar => '새 루틴';

  @override
  String get routinesBuilderEditHeading => '루틴 수정';

  @override
  String get routinesBuilderNewHeading => '처음부터 루틴 만들기';

  @override
  String get routinesBuilderEditSubtitle => '루틴의 항목을 수정하세요. 이전 완료 기록은 유지됩니다.';

  @override
  String get routinesBuilderNewSubtitle =>
      '템플릿 대신 직접 만들어 보세요. 한 화면에서 모두 설정할 수 있습니다.';

  @override
  String get routinesBuilderNameLabel => '이름';

  @override
  String get routinesBuilderNameHint => '예: 아침 명상 10분';

  @override
  String get routinesBuilderIdentityLabel => '정체성 · 이유(선택 사항)';

  @override
  String get routinesBuilderIdentityHelp =>
      '이 루틴으로 어떤 사람이 되나요? 정체성을 바탕으로 한 습관은 더 오래 이어집니다.';

  @override
  String get routinesBuilderIdentityHint => '예: 건강하고 절제력 있는 사람이 되고 싶어요';

  @override
  String get routinesBuilderTrackTypeLabel => '어떻게 기록하나요?';

  @override
  String get routinesKindCheckbox => '체크';

  @override
  String get routinesKindQuantity => '횟수';

  @override
  String get routinesKindDuration => '시간(분)';

  @override
  String get routinesKindTargetByDate => '기한까지';

  @override
  String get routinesKindAvoid => '끊기';

  @override
  String get routinesHealthSourceSteps => '걸음 수';

  @override
  String get routinesHealthSourceSleep => '수면';

  @override
  String get routinesHealthSourceWorkout => '운동';

  @override
  String get routinesModuleLifeChip => '생활';

  @override
  String get routinesWeekdayMon => '월';

  @override
  String get routinesWeekdayTue => '화';

  @override
  String get routinesWeekdayWed => '수';

  @override
  String get routinesWeekdayThu => '목';

  @override
  String get routinesWeekdayFri => '금';

  @override
  String get routinesWeekdaySat => '토';

  @override
  String get routinesWeekdaySun => '일';

  @override
  String get routinesBuilderNotFoundSnack => '루틴을 찾지 못했습니다';

  @override
  String get routinesBuilderNameRequiredSnack => '루틴 이름을 입력하세요';

  @override
  String get routinesBuilderPickDaySnack => '하루 이상 선택하세요';

  @override
  String get routinesAvoidExplainer =>
      '끊기 루틴: 하고 싶지 않은 행동(음주, 화면 보기, 흡연 등)을 피합니다. 하지 않은 날마다 표시하세요. 연속 기록은 그 행동을 하지 않은 날을 셉니다.';

  @override
  String get routinesTargetHint3 => '목표(예: 3)';

  @override
  String get routinesUnitHintGlass => '단위(예: 잔)';

  @override
  String get routinesDurationHint20 => '시간(분, 예: 20)';

  @override
  String get routinesTargetHint5 => '목표(예: 5)';

  @override
  String get routinesUnitHintKg => '단위(예: kg)';

  @override
  String get routinesPickEndDate => '종료일 선택';

  @override
  String get routinesHealthAutoLabel => '건강 데이터로 자동 완료(선택 사항)';

  @override
  String get routinesHealthStepsExplainer =>
      '하루 걸음 수가 7,000보를 넘으면 Apple Health / Health Connect를 통해 이 루틴을 자동으로 완료 표시합니다. 기기에서 권한을 요청합니다.';

  @override
  String get routinesHealthSleepExplainer =>
      '밤 수면 시간이 6시간(360분)을 넘으면 이 루틴이 자동으로 완료됩니다. 기기에서 권한을 요청합니다.';

  @override
  String get routinesHealthWorkoutExplainer =>
      '해당 날짜에 운동 기록이 있으면 이 루틴이 자동으로 완료됩니다. 기기에서 권한을 요청합니다.';

  @override
  String get routinesAreaLabel => '어느 영역인가요?';

  @override
  String get routinesFrequencyLabel => '빈도';

  @override
  String get routinesFreqDailySegment => '매일';

  @override
  String get routinesFreqSpecificDaysSegment => '특정 요일';

  @override
  String get routinesDescriptionLabel => '설명(선택 사항)';

  @override
  String get routinesDescriptionHint => '예: 매일 일어난 직후';

  @override
  String get routinesReminderLabel => '알림';

  @override
  String get routinesReminderNone => '알림 없음(추가)';

  @override
  String routinesReminderSuggestion(Object time) {
    return '주로 $time쯤 기록합니다';
  }

  @override
  String get routinesReminderUseSuggestion => '사용';

  @override
  String get routinesCriticalLabel => '중요 루틴';

  @override
  String get routinesCriticalSub => '이 루틴을 건너뛰면 해당 날짜의 점수가 ‘절반 완료’가 됩니다';

  @override
  String get routinesGentleStreakLabel => '유연한 연속 기록';

  @override
  String get routinesGentleStreakSub =>
      '켜기: 한 번 건너뛸 수 있습니다. 끄기: 엄격하게 적용되며 한 번 놓쳐도 연속 기록이 초기화됩니다.';

  @override
  String get routinesSaveChangesButton => '변경 사항 저장';

  @override
  String get routinesSaveRoutineButton => '루틴 저장';

  @override
  String get routinesInsightsTopBar => '인사이트';

  @override
  String get routinesInsightsEmpty =>
      '아직 루틴이 없습니다. 루틴을 추가하고 몇 차례 완료하면 여기에 분석이 표시됩니다.';

  @override
  String get routinesInsightsHeading => '루틴 인사이트';

  @override
  String get routinesStatActive => '진행 중인 루틴';

  @override
  String get routinesStatTotalCompletions => '총 완료 횟수';

  @override
  String get routinesStatLast30 => '최근 30일';

  @override
  String get routinesStatConsistency => '꾸준함';

  @override
  String get routinesInsightMostConsistent => '가장 꾸준한 루틴';

  @override
  String get routinesInsightStrongestWeekday => '가장 잘한 요일';

  @override
  String get routinesModuleBreakdownLabel => '모듈별 분석';

  @override
  String get routinesHealthSectionLabel => '건강';

  @override
  String get routinesHealthSyncDescription =>
      'Apple Health / Health Connect에서 걸음 수, 수면 및 운동 데이터를 읽어 일치하는 루틴을 자동 완료합니다. 기기에서 권한을 요청합니다.';

  @override
  String get routinesHealthSyncFailed => '건강 데이터를 읽지 못했습니다. 기기에서 권한이 필요합니다.';

  @override
  String get routinesHealthSyncNoMatch => '완료에 해당하는 건강 데이터를 찾지 못했습니다.';

  @override
  String get routinesHealthSyncBusy => '동기화 중…';

  @override
  String get routinesHealthSyncButton => '건강 데이터와 동기화';

  @override
  String get routinesValueCheckInEnterValue => '오늘의 값 입력';

  @override
  String get routinesValueCheckInValueHint => '값';

  @override
  String get routinesValueCheckInNoteHint => '메모(선택 사항)';

  @override
  String get routinesValueCheckInInvalidNumber => '올바른 숫자를 입력하세요';

  @override
  String get routinesValueCheckInCancel => '취소';

  @override
  String get routinesSaveButton => '저장';

  @override
  String get routinesTodaySectionLabel => '내 루틴';

  @override
  String get routinesTodaySeeAll => '모두 보기';

  @override
  String get routinesTodayEmptyTitle => '아직 루틴이 없습니다';

  @override
  String get routinesTodayEmptySubtitle => '템플릿 라이브러리에서 선택하거나 나만의 루틴을 만드세요';

  @override
  String get routinesTodayGentleStreakTooltip => '유연한 연속 기록';

  @override
  String get routinesTodayCompleteTooltip => '완료';

  @override
  String get routinesMonthJan => '1월';

  @override
  String get routinesMonthFeb => '2월';

  @override
  String get routinesMonthMar => '3월';

  @override
  String get routinesMonthApr => '4월';

  @override
  String get routinesMonthMay => '5월';

  @override
  String get routinesMonthJun => '6월';

  @override
  String get routinesMonthJul => '7월';

  @override
  String get routinesMonthAug => '8월';

  @override
  String get routinesMonthSep => '9월';

  @override
  String get routinesMonthOct => '10월';

  @override
  String get routinesMonthNov => '11월';

  @override
  String get routinesMonthDec => '12월';

  @override
  String get settingsTopBarTitle => '설정';

  @override
  String get settingsHeroTitle => '나.';

  @override
  String get settingsSectionProfile => '프로필';

  @override
  String get settingsRowIdentityTitle => '나의 정체성';

  @override
  String get settingsRowIdentitySub => '신체 지표, 목표, 수면 시간대';

  @override
  String get settingsRowArchivedCategoriesTitle => '보관한 카테고리';

  @override
  String get settingsRowArchivedCategoriesSub => '보관한 항목 확인 및 복원';

  @override
  String get settingsRowMentorPersonaTitle => '멘토 페르소나';

  @override
  String get settingsRowMentorPersonaSub => 'AI 코칭 말투 선택';

  @override
  String get settingsRowAiMemoryTitle => 'AI 기억';

  @override
  String get settingsRowAiMemorySub => 'AI가 기억하는 나에 관한 정보';

  @override
  String get settingsRowRoutinesTitle => '내 루틴';

  @override
  String get settingsRowRoutinesSub => '진행 중인 루틴 확인, 완료 및 수정';

  @override
  String get settingsRowInsightsTitle => '인사이트';

  @override
  String get settingsRowInsightsSub => '꾸준함, 가장 안정적인 루틴, 모듈별 분석';

  @override
  String get settingsRowBrainSetupTitle => '브레인 만들기';

  @override
  String get settingsRowBrainSetupSub => '건강 프로필 + 현재/꿈꾸는 모습 + 목표를 브레인에 추가';

  @override
  String get settingsRowBrainInsightsTitle => '브레인 인사이트';

  @override
  String get settingsRowBrainInsightsSub => '여러 영역의 패턴 + 브레인에 개인적인 질문하기';

  @override
  String get settingsRowZReportTitle => 'Z-Report(일일)';

  @override
  String get settingsRowZReportSub => '매일 저녁 음성이나 텍스트로 하루를 브레인에 기록';

  @override
  String get settingsRowBrainSettingsTitle => '브레인 설정';

  @override
  String get settingsRowBrainSettingsSub => '개인정보 + 브레인 초기화';

  @override
  String get settingsRowProgramsTitle => '프로그램';

  @override
  String get settingsRowProgramsSub => '여러 날에 걸친 프로그램 — 21일 아침 재정비 등';

  @override
  String get settingsSectionFinance => '재정';

  @override
  String get settingsRowCategoryRulesTitle => '자동 카테고리 규칙';

  @override
  String get settingsRowCategoryRulesSub => '가맹점 → 카테고리 지정';

  @override
  String get settingsRowSubscriptionsTitle => '구독';

  @override
  String get settingsRowSubscriptionsSub => '사용 중 및 미사용 구독 관리';

  @override
  String get settingsSectionAccount => '계정';

  @override
  String get settingsRowSignInTitle => '로그인 / 가입';

  @override
  String get settingsRowSignInSub => '클라우드 동기화용';

  @override
  String get settingsRowSignOutTitle => '로그아웃';

  @override
  String get settingsRowSignOutSub => '이 기기의 클라우드 동기화가 중지됩니다';

  @override
  String get settingsSignOutDialogTitle => '로그아웃할까요?';

  @override
  String get settingsSignOutDialogBody =>
      '로컬 데이터는 이 기기에 남습니다. 다시 로그인할 때까지 클라우드 동기화가 일시 중지됩니다.';

  @override
  String get settingsSignedOutSnack => '로그아웃했습니다.';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      '이 기기에서 로그아웃했습니다. 서버 세션 해제는 확인하지 못했습니다.';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      '제공업체 인증 정보를 삭제하지 못했습니다. 다시 로그아웃해 보세요.';

  @override
  String get settingsRowPlansTitle => '요금제 / 업그레이드';

  @override
  String get settingsRowPlansSub => '무료 / Premium — 스토어 옵션';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsRowCategoriesTitle => '카테고리';

  @override
  String get settingsRowCategoriesSub => '사용 중 및 보관한 기록 카테고리';

  @override
  String get settingsRowTrackersTitle => '맞춤 측정';

  @override
  String get settingsRowTrackersSub => '나만의 일일 지표로 원하는 것을 기록';

  @override
  String get settingsRowTemplateLibraryTitle => '템플릿 라이브러리';

  @override
  String get settingsRowTemplateLibrarySub => '준비된 계획 60개 이상 · 훈련, 영양, 재정, 습관';

  @override
  String get settingsRowSyncNowTitle => '지금 동기화';

  @override
  String get settingsRowSyncNowSub => '클라우드와 수동 동기화';

  @override
  String get settingsSyncStartedSnack => '동기화를 시작했습니다.';

  @override
  String get settingsSyncDoneSnack => '동기화 완료 — 데이터가 최신 상태입니다.';

  @override
  String get settingsSyncHeldSub => '보류된 기록이 있어요 — 탭해서 확인';

  @override
  String get settingsSyncHeldDialogTitle => '보류된 기록';

  @override
  String get settingsSyncHeldDialogBody =>
      '이 기기가 30일 넘게 오프라인이어서 서버에 더 이상 없는 일부 기록은 업로드하지 않았어요 — 다른 기기에서 삭제했을 수 있어요. 다시 동기화하면 먼저 이 기기에 백업을 저장하고, 서버의 전체 상태를 불러온 뒤(서버가 우선하며 삭제된 기록은 삭제된 채로 유지) 아직 보내지 않은 변경을 다시 보내요. 다른 곳에서 삭제된 기록의 변경은 버려져요.';

  @override
  String get settingsSyncResyncAction => '다시 동기화';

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
    return '다시 동기화 완료: 변경 $_temp0건을 다시 보냈고, 기록이 다른 곳에서 삭제되어 $_temp1건을 버렸어요. 백업은 이 기기에 남아요.';
  }

  @override
  String get syncBackupsTitle => '동기화 백업';

  @override
  String get syncBackupsIntro =>
      '다시 동기화하기 전에 전송되지 않은 변경 사항과 보류된 기록이 이 기기에 저장됩니다. 복원하면 다시 쓰고 다시 전송하며, 백업은 그대로 남습니다.';

  @override
  String get syncBackupsEmpty => '아직 백업이 없습니다. 처음 다시 동기화하면 여기에 나타납니다.';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · 기록 $_temp0개';
  }

  @override
  String syncBackupsMore(Object count) {
    return '+$count개 더';
  }

  @override
  String get syncBackupsRestoreAction => '복원';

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
    return '기록 $_temp0개 복원, $_temp1개 건너뜀(영구 삭제되었거나 측정 없음).';
  }

  @override
  String get syncBackupsConfirmBody =>
      '복원하면 이 기록의 현재 버전이 이 기기에서, 동기화 후에는 다른 기기에서도 덮어쓰기됩니다. 계속할까요?';

  @override
  String get settingsSyncBackupsRowTitle => '동기화 백업';

  @override
  String get settingsSyncBackupsRowSub => '다시 동기화 전에 저장된 기록';

  @override
  String get settingsSyncQuotaSnack =>
      '클라우드 저장 공간이 가득 찼습니다. 새 기록과 더 길어진 변경 사항은 이 기기에만 남습니다. 공간을 만들려면 보관 센터에서 카테고리를 영구적으로 삭제하세요. 다른 기기의 변경 사항은 계속 들어옵니다.';

  @override
  String get settingsSyncTooLargeSnack =>
      '기록 하나가 너무 커서 동기화할 수 없습니다. 이 기록은 이 기기에 남으며 다른 기록을 막지 않습니다.';

  @override
  String get settingsSyncQuotaRowSub => '클라우드 저장 공간 가득 참: 새 기록은 이 기기에 남습니다';

  @override
  String get settingsSyncPausedSub =>
      '동기화가 저희 쪽에서 일시 중지되었습니다. 데이터는 이 기기에 안전하게 있습니다';

  @override
  String get settingsSyncPausedSnack =>
      '동기화가 저희 쪽에서 잠시 일시 중지되었습니다. 데이터는 이 기기에 안전하게 있으며 아무것도 잃지 않았습니다. 나중에 자동으로 계속됩니다.';

  @override
  String get syncReviewTitle => '두 기기에서 변경됨';

  @override
  String syncReviewRowSub(int count) {
    return '확인할 항목: $count';
  }

  @override
  String get syncReviewIntro =>
      '두 기기에서 같은 기록을 변경했거나 이 기기가 자신의 버전을 읽지 못했어요. 적용되는 버전이 먼저 나와요. 다른 버전은 여기에 남아 있다가 확인한 지 30일 후에 삭제돼요.';

  @override
  String get syncReviewClock =>
      '어느 쪽이 나중인지는 기기의 시계가 정해요. 시계가 틀리면 잘못된 버전이 적용될 수 있어요.';

  @override
  String get syncReviewSeenBefore => '이미 확인함';

  @override
  String get syncReviewMore => '두 버전은 아이콘, 색상, 빈도처럼 여기에 표시되지 않는 부분도 달라요.';

  @override
  String get syncReviewEmpty => '확인할 항목이 없어요.';

  @override
  String get syncReviewCounts => '이 버전이 적용됨';

  @override
  String get syncReviewOther => '이 버전은 적용되지 않음';

  @override
  String get syncReviewThisDevice => '이 기기';

  @override
  String get syncReviewOtherDevice => '다른 기기';

  @override
  String get syncReviewDeleted => '삭제됨';

  @override
  String get syncReviewSeen => '확인했어요';

  @override
  String syncReviewDropped(int count) {
    return '목록이 가득 차서 남아 있지 않은 이전 버전: $count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return '더 새로운 LifeOS 버전에서 저장됨: $count. 보려면 앱을 업데이트하세요.';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return '읽을 수 없음: $count. 서버에 남아 있으며 다시 시도할게요.';
  }

  @override
  String get syncRefusedNotYours => '다른 계정의 기록은 표시하지 않았어요.';

  @override
  String get syncUpdateAppSnack =>
      '동기화가 끝났어요. 일부 기록은 더 새로운 LifeOS 버전이 필요해요. 앱을 업데이트하세요.';

  @override
  String get settingsRowExportTitle => '내보내기';

  @override
  String get settingsRowExportSub => 'JSON / CSV 다운로드';

  @override
  String get settingsRowDoctorReportTitle => '의료진용 보고서(PDF)';

  @override
  String get settingsRowDoctorReportSub => '건강 데이터를 정리한 요약 공유';

  @override
  String get doctorReportPeriodTitle => '보고 기간';

  @override
  String get doctorReportPeriod7 => '최근 7일';

  @override
  String get doctorReportPeriod30 => '최근 30일';

  @override
  String get doctorReportPeriod90 => '최근 90일';

  @override
  String get doctorReportNote =>
      '의료진과 쉽게 공유할 수 있도록 PDF는 영어로 생성됩니다. 직접 공유하기 전에는 어떤 내용도 기기 밖으로 나가지 않습니다.';

  @override
  String get doctorReportGenerate => '생성 및 공유';

  @override
  String get settingsRowBackupTitle => '백업';

  @override
  String get settingsRowBackupSub => '기기 내 부분 백업';

  @override
  String get settingsRowArchiveTitle => '보관함';

  @override
  String get settingsRowArchiveSub => '모든 월간 보고서';

  @override
  String get settingsSectionDiagnostics => '진단 정보';

  @override
  String get settingsRowDiagnosticsTitle => '진단 정보';

  @override
  String get settingsRowDiagnosticsSub => '앱 상태 로그, 오류 보고서';

  @override
  String get settingsRowHealthLogsTitle => '앱 상태 로그';

  @override
  String get settingsRowHealthLogsSub => '자세한 앱 상태 기록';

  @override
  String get settingsRowPrivacyTitle => '개인정보';

  @override
  String get settingsRowPrivacySub => '데이터 관리 및 선택적 오류 보고';

  @override
  String get settingsRowPrivacyPolicyTitle => '개인정보 처리방침';

  @override
  String get settingsRowPrivacyPolicySub => '데이터 사용, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => '이용약관';

  @override
  String get settingsRowTermsSub => '이용약관, 구독 규칙';

  @override
  String get settingsSectionAccountActions => '계정 작업';

  @override
  String get settingsRowDeleteAccountTitle => '내 계정 영구 삭제';

  @override
  String get settingsRowDeleteAccountSub =>
      '온라인 삭제를 요청하고 이 기기에 있는 이 계정의 데이터를 지웁니다.';

  @override
  String get settingsAppFooter => 'LifeOS · 오프라인 우선 개인 생활 운영체제.';

  @override
  String get settingsDeleteDialogTitle => '계정 삭제';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => '계정을 삭제하면 다음과 같이 처리됩니다:';

  @override
  String get settingsDeleteDialogBulletData =>
      '• 앱은 먼저 서버에 온라인 계정과 동기화된 기록의 삭제를 요청합니다. 서버가 삭제를 확인한 뒤에만 이 기기에 있는 이 계정의 데이터를 지웁니다. 이 휴대폰의 게스트 영역과 다른 계정은 남습니다. 휴대폰에 다른 사람의 데이터가 없으면 모든 것이 지워지고 앱이 설정부터 다시 시작합니다. 앱이 이를 확인할 수 없으면 이 계정의 데이터만 지웁니다. 어떤 계정에도 속하지 않는 이전 버전 앱의 파일은 다른 사람이 휴대폰을 사용하는 동안 남습니다. 삭제에 실패하거나 확인할 수 없으면 이 기기의 기록은 아무것도 지워지지 않습니다(외부 데이터 서비스용으로 직접 입력한 키는 먼저 삭제됩니다). 무엇이 남아 있는지 보고 다시 시도할 수 있습니다.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 구독 중이라면 App Store/Play에서 별도로 취소해야 합니다.';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• 이 작업은 되돌릴 수 없습니다.';

  @override
  String get settingsDeleteConfirmPrompt => '확인하려면 아래에 ‘DELETE’를 입력하세요:';

  @override
  String get settingsCancelButton => '취소';

  @override
  String get settingsDeleteAccountButton => '내 계정 삭제';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle => '온라인 계정 삭제가 확인되지 않았습니다';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      '이 기기의 데이터는 삭제되었습니다. 온라인 계정과 클라우드 데이터의 삭제를 확인하지 못했으며, 해당 데이터가 남아 있을 수 있습니다. 다시 로그인하여 삭제를 요청하거나 개인정보 처리방침의 연락처로 지원팀에 문의하세요.';

  @override
  String get settingsAccountDeletedSnack => '계정이 삭제되었습니다. 로그아웃하는 중...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return '계정을 삭제하지 못했습니다: $error';
  }

  @override
  String get settingsDialogDismissButton => '닫기';

  @override
  String get settingsDialogConfirmButton => '확인';

  @override
  String get settingsDomainFinance => '재정';

  @override
  String get settingsDomainLife => '생활';

  @override
  String get settingsDomainHealth => '건강';

  @override
  String get settingsDomainVehicle => '차량';

  @override
  String get settingsDomainCalendar => '캘린더';

  @override
  String get settingsDomainEducation => '학습';

  @override
  String get settingsMemoryHero => 'AI가 기억하는 내용.';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '저장된 정보 $_temp0개';
  }

  @override
  String get settingsMemoryComposerHint => '새 정보 추가...';

  @override
  String get settingsMemorySaveUnconfirmed =>
      '저장을 확인하지 못했습니다. 입력한 내용은 지우지 않았습니다.';

  @override
  String get settingsMemoryDeleteUnconfirmed => '삭제를 확인하지 못했습니다.';

  @override
  String get settingsMemoryAddPreviewNoAi => '분류 없이 작성한 그대로 저장합니다.';

  @override
  String settingsMemoryFilterAll(Object count) {
    return '전체 · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return '건강 · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return '재정 · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '학습 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return '생활 · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '차량 · $count';
  }

  @override
  String get settingsMemoryFooter => '저장된 메모입니다. 여기에서 추가하거나 삭제할 수 있습니다.';

  @override
  String get settingsMemoryCategoriesTitle => '기억이 배울 수 있는 것';

  @override
  String get settingsMemoryCategoriesSub =>
      '확인한 기록에서 배웁니다. 카테고리를 끄면 그 카테고리에서 배운 내용이 삭제됩니다.';

  @override
  String get settingsMemoryCategoryRelationships => '관계';

  @override
  String get settingsMemoryLearning => '내 기록에서 배우기';

  @override
  String get settingsMemoryCategoryUnanswered =>
      '아직 답하지 않았어요. 켜기 전까지 여기서는 아무것도 배우지 않아요.';

  @override
  String get settingsMemoryReset => '기억 초기화';

  @override
  String get settingsMemoryResetConfirm =>
      '기억에 저장된 모든 것을 지울까요? 학습된 패턴은 저절로 돌아오지 않습니다.';

  @override
  String get settingsMemoryDerivedMeta => '기록에서 학습됨 · 해당 기록이 삭제되면 함께 삭제됨';

  @override
  String get mentorNoticeTitle => '나의 멘토';

  @override
  String get mentorNoticeBody => '기록에서 발견한 내용이 있어요. 앱을 열고 ‘인사이트’에서 확인하세요.';

  @override
  String get settingsMentorNoticeTitle => '멘토 알림';

  @override
  String get settingsMentorNoticeSub =>
      '확인한 기록에서 발견한 내용이 있을 때 보내는 짧은 메모예요. 내용과 출처는 앱에서 읽을 수 있고, 근거가 없으면 보내지 않아요. ‘매일’을 선택했고 루틴 알림이 있으면 따로 오지 않고 그 알림 안에 함께 와요.';

  @override
  String get settingsMentorNoticeDaily => '매일';

  @override
  String get settingsMentorNoticeWeekly => '매주';

  @override
  String get settingsMentorNoticeOff => '끄기';

  @override
  String get mentorAskSectionLabel => '기록에 묻기';

  @override
  String get mentorAskHelper => '답은 확인한 기록에서만 만들고 아래에 출처를 보여 줘요. 오프라인에서도 돼요.';

  @override
  String get mentorAskHint => '예: 요즘 수면은 어때?';

  @override
  String get mentorAskButton => '묻기';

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
    return '$label: 최근 7일 평균 $recent ($_temp0일), 그 전 30일 $baseline ($_temp1일).';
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
    return '$label: 최근 7일 평균 $recent ($_temp0일); 비교할 이전 기록이 없어요.';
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
    return '$label: 최근 7일 기록 없음; 그 전 30일 평균 $baseline ($_temp0일).';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label: 최근 37일 동안 기록이 없어요.';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '출처: $_temp0일간의 기록. 패턴은 원인이 아니에요.';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return '이 질문을 기록과 연결하지 못했어요. 기록이 있는 항목: $list.';
  }

  @override
  String get mentorAnswerNoRecords => '아직 답할 기록이 없어요.';

  @override
  String get peopleSuggestLabel => '인물 카드에 연결(선택)';

  @override
  String get peopleTitle => '사람';

  @override
  String get peopleSettingsSub => '인물 카드, 이 기기에만';

  @override
  String get peopleIntro =>
      '누군가에 대해 쓸 때 확인 화면에서 그 사람을 카드에 연결할 수 있어요. 카드는 이 기기에만 있고 어디로도 보내지지 않아요.';

  @override
  String get peopleEmpty => '아직 인물 카드가 없어요.';

  @override
  String get peopleOff => '기억 설정에서 관계가 꺼져 있어 인물 카드가 숨겨지고 이름을 제안하지 않아요.';

  @override
  String peopleMentionCount(int count) {
    return '언급: $count';
  }

  @override
  String peopleLastSeen(String date) {
    return '마지막: $date';
  }

  @override
  String get peopleDeleteTitle => '이 카드를 삭제할까요?';

  @override
  String get peopleDeleteBody => '카드와 연결이 삭제돼요. 메모는 그대로 남아요.';

  @override
  String get relatedRecordsTitle => '관련 기록';

  @override
  String onThisDayTitle(String date) {
    return '1년 전 오늘 · $date';
  }

  @override
  String get onThisDaySource => '출처: 그날 확인한 기록.';

  @override
  String get onThisDayShowFeelings => '그날의 기분 보기';

  @override
  String memoryAddedLine(String sentence) {
    return '기억에 추가됨: $sentence';
  }

  @override
  String get memoryAddedUndo => '실행 취소';

  @override
  String memoryProposalLine(String sentence) {
    return '기억에 남길까요? $sentence';
  }

  @override
  String get memoryProposalKeep => '남기기';

  @override
  String get memoryProposalNo => '아니요';

  @override
  String get memoryFactPending => '제안됨, 남기기 전까지는 기억에 없음';

  @override
  String get memoryFactUnsupported => '숫자가 더 이상 뒷받침하지 않음 · 사용 안 함';

  @override
  String get memoryFactKept => '내 기록에서 학습 · 기억에 있음, 여기서 지울 수 있음';

  @override
  String get memoryChatKnowsNothing => '아직 당신에 대해 배운 것이 없어요.';

  @override
  String get memoryChatKnows => '당신에 대해 아는 것:';

  @override
  String memoryChatForgetAsk(String fact) {
    return '이것을 잊을까요? “$fact”';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '“$fact”을(를) “$words”(으)로 바꿀까요?';
  }

  @override
  String get memoryChatChoose => '여러 항목이 해당돼요. 어느 것을 말씀하시나요?';

  @override
  String get memoryChatDone => '완료했어요. 변경 사항은 기억 화면에 표시돼요.';

  @override
  String get memoryChatNotFound => '아는 것 중 이 말에 해당하는 것이 없어요. 아무것도 바뀌지 않았어요.';

  @override
  String get memoryChatFailed => '저장할 수 없었어요. 아무것도 바뀌지 않았어요.';

  @override
  String get memoryChatUnchanged => '알겠어요, 아무것도 바뀌지 않았어요.';

  @override
  String get memoryChatForget => '잊기';

  @override
  String get memoryChatChange => '바꾸기';

  @override
  String get settingsMentorSaveButton => '말투 선택';

  @override
  String get settingsMentorSectionLabel => '멘토 페르소나';

  @override
  String get settingsMentorIntroQuote =>
      '말투를 선택하세요. 아래 예시에서 각 스타일을 확인할 수 있습니다.';

  @override
  String get settingsMentorPersonaCalmName => '차분한 코치';

  @override
  String get settingsMentorPersonaToughName => '단호한 코치';

  @override
  String get settingsMentorPersonaStoicName => '스토아 철학의 현자';

  @override
  String get settingsMentorFooter => '원하는 말투를 눌러 선택하세요. 여기에서 선택을 바꿀 수 있습니다.';

  @override
  String get settingsProfileAppBarTitle => '프로필';

  @override
  String get settingsProfileSectionPersonal => '개인정보';

  @override
  String get settingsProfileFieldFullName => '전체 이름';

  @override
  String get settingsProfileFieldEmail => '이메일';

  @override
  String get settingsProfileFieldBirthDate => '생년월일';

  @override
  String get settingsProfileFieldGender => '성별';

  @override
  String get settingsProfileFieldHeight => '키(cm)';

  @override
  String get settingsProfileFieldWeight => '체중(kg)';

  @override
  String get settingsProfileGenderMale => '남성';

  @override
  String get settingsProfileGenderFemale => '여성';

  @override
  String get settingsProfileGenderOther => '기타';

  @override
  String get settingsProfileFieldBloodType => '혈액형';

  @override
  String get settingsProfileFieldChronicDiseases => '만성 질환';

  @override
  String get settingsProfileFieldAllergies => '알레르기';

  @override
  String get settingsProfileAllergiesHint => '쉼표로 구분하세요';

  @override
  String get settingsProfileSectionGoals => '목표';

  @override
  String get settingsProfileGoalDailyCalories => '일일 칼로리';

  @override
  String get settingsProfileGoalDailyWater => '일일 수분 섭취량';

  @override
  String get settingsProfileGoalSleep => '수면 목표';

  @override
  String get settingsProfileGoalWeeklyExercise => '주간 운동';

  @override
  String get settingsProfileGoalMonthlySavings => '월 저축액';

  @override
  String get settingsProfileGoalYearlyReading => '연간 독서량';

  @override
  String get settingsProfileUnitHours => '시간';

  @override
  String get settingsProfileUnitDays => '일';

  @override
  String get settingsProfileUnitBooks => '권';

  @override
  String get settingsProfileSectionPreferences => '환경설정';

  @override
  String get settingsProfileFieldLanguage => '언어';

  @override
  String get settingsProfileFieldTheme => '테마';

  @override
  String get settingsProfileUpdateButton => '프로필 업데이트';

  @override
  String get settingsProfileUpdatedSnack => '프로필을 업데이트했습니다';

  @override
  String get todayDomainFinance => '재정';

  @override
  String get todayDomainEducation => '학습';

  @override
  String get todayDomainLife => '생활';

  @override
  String get todayDomainVehicle => '차량';

  @override
  String get todayGreetingMorning => '좋은 아침이에요';

  @override
  String get todayGreetingAfternoon => '좋은 오후예요';

  @override
  String get todayGreetingEvening => '좋은 저녁이에요';

  @override
  String get todayGreetingNight => '편안한 밤 보내세요';

  @override
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0일';
  }

  @override
  String get todaySectionQuickAdd => '빠른 추가';

  @override
  String get todayQuickChipWeight => '+ 체중';

  @override
  String get todayQuickChipMeal => '+ 식사';

  @override
  String get todayQuickChipTransaction => '+ 거래';

  @override
  String get todayQuickChipPomodoro => '+ 포모도로';

  @override
  String get todayQuickChipMood => '+ 기분';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => '일기';

  @override
  String get todayJournalHint => '오늘 어떤 생각을 하고 있나요?';

  @override
  String get todayJournalSave => '저장 →';

  @override
  String get todayJournalDefaultTitle => '일기';

  @override
  String get todayMonthJanuary => '1월';

  @override
  String get todayMonthFebruary => '2월';

  @override
  String get todayMonthMarch => '3월';

  @override
  String get todayMonthApril => '4월';

  @override
  String get todayMonthMay => '5월';

  @override
  String get todayMonthJune => '6월';

  @override
  String get todayMonthJuly => '7월';

  @override
  String get todayMonthAugust => '8월';

  @override
  String get todayMonthSeptember => '9월';

  @override
  String get todayMonthOctober => '10월';

  @override
  String get todayMonthNovember => '11월';

  @override
  String get todayMonthDecember => '12월';

  @override
  String get todayWeekdayMonday => '월요일';

  @override
  String get todayWeekdayTuesday => '화요일';

  @override
  String get todayWeekdayWednesday => '수요일';

  @override
  String get todayWeekdayThursday => '목요일';

  @override
  String get todayWeekdayFriday => '금요일';

  @override
  String get todayWeekdaySaturday => '토요일';

  @override
  String get todayWeekdaySunday => '일요일';

  @override
  String get todayWeekdayShortMon => '월';

  @override
  String get todayWeekdayShortTue => '화';

  @override
  String get todayWeekdayShortWed => '수';

  @override
  String get todayWeekdayShortThu => '목';

  @override
  String get todayWeekdayShortFri => '금';

  @override
  String get todayWeekdayShortSat => '토';

  @override
  String get todayWeekdayShortSun => '일';

  @override
  String get todayTabToday => '오늘';

  @override
  String get todayTabAreas => '탐색';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '영역 $_temp0개';
  }

  @override
  String get discoverAskInChat => '채팅에서 질문';

  @override
  String get discoverNotMedical => '의학적 조언이 아닙니다.';

  @override
  String get discoverNotInvestment => '투자 조언이 아닙니다.';

  @override
  String get discoverLensesTitle => '탐색 렌즈';

  @override
  String get discoverLensEducationWorkTitle => '교육 및 업무';

  @override
  String get discoverLensLifeQuestion => '목표, 루틴, 중요한 날짜';

  @override
  String get discoverLensFinanceQuestion => '앞으로 30일간 돈은 어디로 가나요?';

  @override
  String get discoverLensHealthQuestion => '직접 켠 건강 신호만';

  @override
  String get discoverLensEducationWorkQuestion => '집중 및 학습 계획';

  @override
  String get discoverLensAssetsQuestion => '보증, 보험, 정비';

  @override
  String get todayTabInsights => '인사이트';

  @override
  String get todayTabMe => '나';

  @override
  String get todayHowComputedHeader => '계산 방법';

  @override
  String get todaySleepTitle => '수면';

  @override
  String get todaySleepManualEntryHeader => '수면 수동 입력';

  @override
  String get todaySleepBedtime => '취침 시각';

  @override
  String get todaySleepWaketime => '기상 시각';

  @override
  String get todaySleepSol => '수면 잠복기(SOL)';

  @override
  String get todaySleepWaso => '수면 중 각성 시간(WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count분';
  }

  @override
  String get todaySleepSave => '수면 데이터 저장';

  @override
  String get todaySaved => '저장됨';

  @override
  String get todaySectionLast7Days => '최근 7일';

  @override
  String get todayStressTitle => '스트레스';

  @override
  String get todayStressFactorBreakdownHeader => '요인별 분석';

  @override
  String get todayStressManualInputsHeader => '수동 입력(선택 사항)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD(ms)';

  @override
  String get todayStressInputRestingHr => '안정 시 심박수(bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX(0-100)';

  @override
  String get todayStressSave => '스트레스 점수 저장';

  @override
  String get todayStressFactorDefaultSuffix => ' (기본값)';

  @override
  String get todayDietTitle => '영양';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '$kcal kcal 남음';
  }

  @override
  String get todayDietCustomFoodHeader => '직접 음식 추가';

  @override
  String get todayDietFoodNameHint => '음식 이름';

  @override
  String get todayAddButton => '추가';

  @override
  String get todayHydrationGoalTitle => '일일 수분 섭취 목표';

  @override
  String get todayHydrationTitle => '수분 섭취';

  @override
  String get todaySectionQuickAddShort => '빠른 추가';

  @override
  String get todayHydrationCustomMlHint => '직접 입력(ml)';

  @override
  String get todayHydrationTodaysLogHeader => '오늘의 기록';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count개',
      one: '기록 1개',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => '아직 기록이 없습니다.';

  @override
  String get todayMedsTitle => '약 및 보충제';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total 복용함';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count개 남음';
  }

  @override
  String get todayMedsGroupMeds => '약';

  @override
  String get todayMedsGroupSupplements => '보충제';

  @override
  String todayMedsMissingHeader(Object count) {
    return '오늘 놓친 항목($count)';
  }

  @override
  String get todayMedsTaken => '복용함';

  @override
  String get todayMedsTapToTake => '눌러서 복용 표시';

  @override
  String get todayMoodTitle => '기분 기록';

  @override
  String get todayMoodEnergyLevel => '에너지 수준';

  @override
  String get todayMoodAnxietyLevel => '불안 수준';

  @override
  String get todayMoodEmotionsHeader => '감정';

  @override
  String get todayMoodStressTriggersHeader => '스트레스 유발 요인';

  @override
  String get todayMoodGratitudeHeader => '오늘 무엇에 감사하나요?';

  @override
  String get todayMoodGratitudeHint => '감사 메모...';

  @override
  String get todayMoodJournalNoteHeader => '일기 메모';

  @override
  String get todayMoodJournalNoteHint => '오늘 하루는 어땠나요...';

  @override
  String get todayMoodSelectorHeader => '오늘 기분이 어떤가요?';

  @override
  String get todayMoodLabelVeryBad => '매우 나쁨';

  @override
  String get todayMoodLabelBad => '나쁨';

  @override
  String get todayMoodLabelNormal => '보통';

  @override
  String get todayMoodLabelGood => '좋음';

  @override
  String get todayMoodLabelVeryGood => '매우 좋음';

  @override
  String get todayMoodSavedSnack => '기분을 저장했습니다';

  @override
  String get todaySaveButton => '저장';

  @override
  String get todayCardioTitle => '유산소 운동';

  @override
  String get todayCardioCustomMinutesHint => '직접 입력(분)';

  @override
  String get todaySaveButtonAlt => '저장';

  @override
  String get todayWorkoutTitle => '운동';

  @override
  String get todayWorkoutRestDay => '쉬는 날 — 운동 없음.';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done/$_temp0세트 완료';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return '$number세트';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0회';
  }

  @override
  String get todayStretchTitle => '스트레칭 및 가동성';

  @override
  String get todayLifestyleTitle => '라이프스타일 일기';

  @override
  String get todayLifestyleCaffeine => '카페인';

  @override
  String get todayLifestyleCaffeineSub => '오늘 마신 잔 수';

  @override
  String get todayLifestyleAlcohol => '음주';

  @override
  String get todayLifestyleAlcoholSub => '오늘의 음주 단위';

  @override
  String get todayLifestyleScreenTime => '화면 사용 시간';

  @override
  String get todayLifestyleOutdoorTime => '야외 활동 시간';

  @override
  String get todayLifestyleSocial => '사회적 교류';

  @override
  String get todayLifestyleSocialSub => '의미 있는 교류';

  @override
  String get todayLifestyleStressLevel => '스트레스 수준';

  @override
  String get todayLifestyleStressCalm => '차분함';

  @override
  String get todayLifestyleStressMax => '최대';

  @override
  String get todayLifestyleNotes => '메모';

  @override
  String get todayLifestyleNotesHint => '오늘 특별히 기억할 일...';

  @override
  String get todayLifestyleSave => '일기 저장';

  @override
  String get todayLifestyleSavedSnack => '라이프스타일 일기를 저장했습니다';

  @override
  String authResetLinkSent(Object email) {
    return '$email을(를) 쓰는 계정이 있다면 재설정 링크가 곧 도착해요.';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '값($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '학습 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 한도 초과';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '습관 $habitCount개 진행 중 · 기록 $streak일 연속',
      one: '습관 1개 진행 중 · 기록 $streak일 연속',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '오늘 $completed/$total개 완료';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0주 남음';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '우선순위 $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '‘$title’ 목표를 삭제할까요?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · $cycle/$total회';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total회';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '‘현재 속도, 즉 분기별 DCA와 저축률 38%라면 $age세에 자유를 얻습니다.’';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0년 후 · 안전 인출률 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title 프로그램을 시작했습니다';
  }

  @override
  String lifeProjectTitle(Object title) {
    return '생활 · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '‘2025년 12월에 작성했으며 최근 4개월 동안 3번 읽었습니다. $_temp0개 문단이 아직 그대로입니다.’';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '오늘의 기록($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • 기록 $_temp0개';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '값: $value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '항목 $_temp0개';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0일';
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
    return '‘$programName’ 여정을 완료했습니다. $completed/$_temp0일을 완료했습니다(꾸준함 $consistency%)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · $_temp0일을 놓쳤습니다';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '$week주 차가 끝났고 거의 매일 완료했어요($days/7일). ‘$program’의 리듬에 익숙해지고 있군요. 이번 주에 거뜬히 해낸 일이 예전에는 얼마나 어려웠는지 기억해 보세요. 지난주에는 멀게 느껴졌어도 이제 습관이 되어 가고 있어요. 이 속도가 참 좋아요.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '$week주 차에 7일 중 $days일을 실천했어요. 몸과 마음이 적응하고 있어요. 절반을 넘겼으며, 꾸준히 이어갈 수 있는 속도예요. 놓치지 않은 날에는 어떤 공통점이 있었나요? 다음 주에도 그 환경을 유지해 보세요.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$week주 차에 7일 중 $days일을 실천했어요. 적은 것이 아니며, 전혀 하지 않은 것보다 나아요. 놓친 날 때문에 자신을 탓하지 마세요. 게으름보다 계기가 부족했거나 너무 어려웠기 때문일 수 있어요. 한 단계를 줄여 보세요. 예를 들어 10분 대신 3분부터 시작하는 거예요. 다음 주에 시작해 보세요.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '$week주 차가 끝났어요. 아직 익숙해지지 않았어도 괜찮아요. 처음에는 대부분 넘어졌다가 일어나 다시 시도해요. 프로그램에 쫓길 필요는 없어요. 원할 때 언제든 1일 차부터 시작할 수 있어요. 이번 주에 무엇이 부족했나요? 그것을 보완하고 돌아오세요.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '매일 $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · 최근 30일 동안 $_temp0회';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 건강 데이터로 루틴 $_temp0개를 완료했습니다.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ 오늘 ‘$name’ 완료';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '루틴 $_temp0개 저장됨';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · 템플릿 또는 직접 생성';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown개 표시';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '‘$name’을(를) 삭제합니다. 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String routinesReminderAt(Object time) {
    return '알림 $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ ‘$name’을(를) 업데이트했습니다';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ ‘$name’ 루틴을 만들었습니다';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return '종료: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return '목표: $target · 오늘 무엇을 했나요?';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '전문가 설계 $_temp0개 · 선택 → 맞춤 설정 → 사용';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '템플릿 $_temp0개';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0단계';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · 템플릿';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '항목 $_temp0개';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '‘$title’ 맞춤 설정은 곧 제공됩니다';
  }

  @override
  String templatesNoResults(Object query) {
    return '‘$query’에 대한 결과가 없습니다';
  }

  @override
  String get authErrorEmailPasswordRequired => '‘이메일과 비밀번호가 필요합니다.’';

  @override
  String get authErrorPasswordPolicy => '‘비밀번호가 보안 요건을 충족하지 않습니다.’';

  @override
  String get authConfirmEmailNotice => '‘이메일을 확인하여 계정을 인증하세요.’';

  @override
  String get authErrorCredentialsMismatch =>
      '‘이메일 또는 비밀번호가 일치하지 않습니다. 다시 시도할까요?’';

  @override
  String get authForgotPasswordTitle => '비밀번호 재설정';

  @override
  String get authForgotPasswordBody => '이메일 주소로 재설정 링크가 전송됩니다.';

  @override
  String get authEmailHint => '이메일';

  @override
  String get authCancel => '취소';

  @override
  String get authSend => '보내기';

  @override
  String get authErrorValidEmailRequired => '‘올바른 이메일 주소가 필요합니다.’';

  @override
  String get authWelcomeTitle => 'LifeOS에\n오신 것을 환영합니다.';

  @override
  String get authWelcomeSubtitle => '‘내 데이터는 나의 것입니다.’';

  @override
  String get authEmailLabel => '이메일';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => '비밀번호';

  @override
  String get authForgotPasswordLink => '비밀번호 찾기';

  @override
  String get authPasswordMinHint => '8자 이상';

  @override
  String get authPasswordRuleMinLength => '8자 이상';

  @override
  String get authPasswordRuleUppercase => '대문자 1자 이상';

  @override
  String get authPasswordRuleLowercase => '소문자 1자 이상';

  @override
  String get authPasswordRuleDigit => '숫자 1자 이상';

  @override
  String get authPasswordRuleSpecial => '특수문자 1자 이상 (!@#\$%^&*...)';

  @override
  String get authErrorEmailAlreadyRegistered =>
      '이 이메일로 이미 가입된 계정이 있을 수 있어요. 로그인하거나 비밀번호를 재설정해 보세요.';

  @override
  String get authErrorLabel => '오류';

  @override
  String get authCreateAccount => '계정 만들기';

  @override
  String get authSignIn => '로그인';

  @override
  String get authLegalPrefix => '계속하면 ';

  @override
  String get authTermsOfUse => '이용약관';

  @override
  String get authLegalAnd => ' 및 ';

  @override
  String get authPrivacyPolicy => '개인정보 처리방침';

  @override
  String get authLegalSuffix => '에 동의합니다.';

  @override
  String get authSignInTab => '로그인';

  @override
  String get authSignUpTab => '가입';

  @override
  String get routinesDeleteConfirmTitle => '루틴을 삭제할까요?';

  @override
  String get routinesDeleteCancel => '취소';

  @override
  String get routinesDeleteConfirmButton => '삭제';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ 오늘 ‘$name’ 완료';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '‘$name’을(를) 삭제했습니다';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ ‘$name’ 완료';
  }

  @override
  String get routineReminderChannelName => '루틴 알림';

  @override
  String get routineReminderChannelDesc => '루틴을 위한 일일 알림';

  @override
  String get routineReminderTitle => '루틴 시간이에요';

  @override
  String get routineReminderBodyCalm => '가볍게 알려드려요. 준비되면 언제든 루틴을 시작하세요.';

  @override
  String get routineReminderBodyTough => '핑계는 그만. 오늘의 루틴을 지금 완료하세요.';

  @override
  String get routineReminderBodyStoic => '이 루틴은 스스로 통제할 수 있는 일입니다. 정성을 다하세요.';

  @override
  String get routineReminderActionDone => '완료';

  @override
  String get logEditTopBarLabel => '기록 · 수정';

  @override
  String get logEditTitle => '일일 체크인';

  @override
  String get logEditSearchHint => '카테고리 검색';

  @override
  String get logEditNoValueYet => '아직 값이 없습니다';

  @override
  String get logEditNoRecordsYet => '아직 기록이 없습니다';

  @override
  String get logEditSaveButton => '저장';

  @override
  String get logEditCancelButton => '취소';

  @override
  String get logEditTextLabel => '텍스트';

  @override
  String get lifeMilestoneCancelButton => '취소';

  @override
  String get lifeMilestoneAddButton => '추가';

  @override
  String get healthBodyLastMeasurementMeta => '최근 측정 · 오늘 아침 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '최근 업데이트 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '값';

  @override
  String get healthBloodworkSaveButton => '저장';

  @override
  String get financeBudgetMonthHeader => '이번 달 · 4월';

  @override
  String get financeSubsRoleTagFinance => '재정';

  @override
  String get financeSubsSectionActive => '사용 중 · 5';

  @override
  String get financeSubsSectionUnused => '미사용 · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => '생활 설정';

  @override
  String get onboardingFlowSkip => '건너뛰기';

  @override
  String get onboardingFlowNext => '다음';

  @override
  String get onboardingFlowBuilding => '구성 중...';

  @override
  String get onboardingFlowLifeIdentityTitle => '어떤 사람이 되고 싶나요?';

  @override
  String get onboardingFlowLifeIdentitySubtitle => '되고 싶은 사람의 모습을 설명하세요.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      '예: 자기 기준에 따라 살아가는 절제력 있고 경제적으로 독립한 창작자.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => '정체성 태그';

  @override
  String get onboardingFlowLifeDomainTitle => '삶의 우선순위';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      '각 영역이 삶에서 얼마나 중요한지 평가하세요(1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => '건강';

  @override
  String get onboardingFlowLifeDomainFinance => '재정';

  @override
  String get onboardingFlowLifeDomainEducation => '학습';

  @override
  String get onboardingFlowLifeDomainRelationships => '관계';

  @override
  String get onboardingFlowLifeDomainMindset => '마음가짐';

  @override
  String get onboardingFlowLifeDomainFreedom => '자유';

  @override
  String get onboardingFlowLifeVisionTitle => '장기 비전';

  @override
  String get onboardingFlowLifeVisionSubtitle => '다양한 기간의 목표를 추가하세요.';

  @override
  String get onboardingFlowLifeAddGoal => '목표 추가';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '기간';

  @override
  String get onboardingFlowLifeGoalTitleLabel => '제목';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '측정 가능한 목표';

  @override
  String get onboardingFlowLifeGoalTargetHint => '예: 순자산 \$100k';

  @override
  String get onboardingFlowCancel => '취소';

  @override
  String get onboardingFlowAdd => '추가';

  @override
  String get onboardingFlowLifeDirectionTitle => '전략적 방향';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '올해 어떤 기준으로 결정을 내리나요?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '올해의 주요 관심사';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '예: 창업을 통해 경제적 독립 이루기';

  @override
  String get onboardingFlowLifeChangeLabel => '바꿔야 할 것';

  @override
  String get onboardingFlowLifeChangeHint => '예: 깊이 집중하는 시간을 더 이상 미루지 않기';

  @override
  String get onboardingFlowLifeAlignmentTitle => '가치 일치도 규칙';

  @override
  String get onboardingFlowLifeAlignmentSubtitle => '어떤 날을 목표에 맞게 보낸 날로 볼까요?';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '중요한 할 일 최소 1개 완료';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '생산적인 시간 3시간 이상 기록';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '일일 루틴 실천';

  @override
  String get onboardingFlowLifeAlignmentCustom => '사용자 지정 규칙';

  @override
  String get onboardingFlowLifeFinishButton => '생활 설정 마치기';

  @override
  String get onboardingFlowEducationAppBarTitle => '학습 설정';

  @override
  String get onboardingFlowEducationFocusTitle => '현재 집중 분야';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '현재 가장 중요한 학업 또는 경력 목표는 무엇인가요?';

  @override
  String get onboardingFlowEducationFocusUniversity => '대학교';

  @override
  String get onboardingFlowEducationFocusExam => '시험';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => '직무 전환';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => '역량 개발';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '관심 분야 태그';

  @override
  String get onboardingFlowEducationWeeklyTarget => '주간 목표';

  @override
  String get onboardingFlowEducationItemsTitle => '학습 주제';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      '현재 진행 중인 강의, 도서 또는 프로젝트를 추가하세요.';

  @override
  String get onboardingFlowEducationAddItem => '주제 추가';

  @override
  String get onboardingFlowEducationAddItemHint => '예: 미적분학 입문, Python 부트캠프';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '주간 가능 시간';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle => '어느 요일에 공부할 수 있나요?';

  @override
  String get onboardingFlowDayMonday => '월요일';

  @override
  String get onboardingFlowDayTuesday => '화요일';

  @override
  String get onboardingFlowDayWednesday => '수요일';

  @override
  String get onboardingFlowDayThursday => '목요일';

  @override
  String get onboardingFlowDayFriday => '금요일';

  @override
  String get onboardingFlowDaySaturday => '토요일';

  @override
  String get onboardingFlowDaySunday => '일요일';

  @override
  String get onboardingFlowEducationScheduleTitle => '시간표 만들기';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      '주간 시간을 균등하게 나누었습니다. 필요하면 조정하세요.';

  @override
  String get onboardingFlowEducationScheduleEmpty => '아직 시간표가 없습니다.';

  @override
  String get onboardingFlowEducationReviewTitle => '검토 및 생성';

  @override
  String get onboardingFlowEducationReviewSubtitle => '학습 환경이 준비되었습니다.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '집중 분야';

  @override
  String get onboardingFlowEducationReviewActiveItems => '진행 중인 주제';

  @override
  String get onboardingFlowEducationFinishButton => '설정 마치기';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '현재 가치(\$)';

  @override
  String get templatesLibraryTitle => '템플릿 라이브러리';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return '템플릿 · $domain';
  }

  @override
  String get templatesScratchRoutine => '처음부터 루틴 만들기';

  @override
  String get templatesReadyHeading => '준비된 템플릿';

  @override
  String get templatesRecommendCta =>
      '어디서 시작할지 모르겠나요? 과학적 근거가 있는 출발점을 제안해 드릴게요.';

  @override
  String get templatesSearchHint => '템플릿 검색...';

  @override
  String get templatesDomainAll => '전체';

  @override
  String get templatesNoMatch => '일치하는 템플릿이 없습니다';

  @override
  String get templatesNotFoundTitle => '템플릿을 찾지 못했습니다';

  @override
  String get templatesNotFoundHeading => '이 템플릿은 존재하지 않습니다';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => '설명';

  @override
  String get templatesSectionWhy => '왜 이 방법인가요?';

  @override
  String get templatesSectionContents => '구성';

  @override
  String get templatesSectionEvidence => '과학적 근거';

  @override
  String get templatesUseCta => '이 템플릿 사용';

  @override
  String get templatesCustomizeFirst => '먼저 맞춤 설정';

  @override
  String get templatesStartStepByStep => '단계별로 시작';

  @override
  String templatesAddedToList(Object title) {
    return '✓ ‘$title’을(를) 루틴 목록에 추가했습니다';
  }

  @override
  String get templatesPlayerTitle => '단계별로';

  @override
  String get templatesNoSteps => '이 템플릿에는 단계가 없습니다';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return '$number단계';
  }

  @override
  String get templatesBack => '뒤로';

  @override
  String get templatesFinishAddRoutine => '완료하고 루틴에 추가';

  @override
  String get templatesNextStep => '다음 단계';

  @override
  String get templatesUniversalTitle => '라이브러리';

  @override
  String get templatesUniversalSearchHint => '템플릿, 검사, 관리 절차 검색…';

  @override
  String get templatesUniversalEmptyCategory => '이 카테고리에 콘텐츠가 없습니다';

  @override
  String get categoriesTitle => '카테고리';

  @override
  String get categoriesArchive => '보관함';

  @override
  String get categoriesEmptyTitle => '아직 카테고리가 없습니다';

  @override
  String get categoriesEmptyMessage => '첫 카테고리를 추가하여 시작하세요.';

  @override
  String get categoriesSearchHint => '카테고리 검색';

  @override
  String get categoriesNoMatchTitle => '일치 항목 없음';

  @override
  String get categoriesNoMatchMessage => '다른 검색어로 시도하세요.';

  @override
  String get categoriesInactive => '비활성';

  @override
  String get categoriesBuiltIn => '기본 제공';

  @override
  String get categoriesUnarchived => '카테고리 보관을 해제했습니다';

  @override
  String get categoriesArchived => '카테고리를 보관했습니다';

  @override
  String get categoriesActionFailed => '작업에 실패했습니다';

  @override
  String get categoriesLoadFailedTitle => '카테고리를 불러오지 못했습니다';

  @override
  String get categoriesTryAgain => '다시 시도하세요.';

  @override
  String get categoriesNewCategory => '새 카테고리';

  @override
  String get categoriesFieldTitle => '제목';

  @override
  String get categoriesFieldType => '유형';

  @override
  String get categoriesTypeBoolean => '예/아니요(완료 / 미완료)';

  @override
  String get categoriesTypeNumeric => '숫자(kg, 분, ₺, 개수)';

  @override
  String get categoriesTypeText => '텍스트';

  @override
  String get categoriesTypeScale => '척도(1-10, 0-5)';

  @override
  String get categoriesFieldUnit => '단위';

  @override
  String get categoriesFieldMin => '최소';

  @override
  String get categoriesFieldMax => '최대';

  @override
  String get categoriesFieldColor => '색상';

  @override
  String get categoriesFieldIcon => '아이콘';

  @override
  String get categoriesCancel => '취소';

  @override
  String get categoriesCreate => '만들기';

  @override
  String get categoriesNameRequired => '이름이 필요합니다';

  @override
  String get categoriesNameTaken => '이미 사용 중인 이름입니다';

  @override
  String get categoriesCreated => '카테고리를 만들었습니다';

  @override
  String get categoriesCreateFailed => '카테고리를 만들지 못했습니다';

  @override
  String get categoriesTypeShortBoolean => '예/아니요';

  @override
  String get categoriesTypeShortScale => '척도';

  @override
  String get categoriesTypeShortNumeric => '숫자';

  @override
  String get categoriesDetailFallback => '카테고리';

  @override
  String get categoriesNotFound => '카테고리를 찾지 못했습니다';

  @override
  String categoriesDetailHeader(Object title) {
    return '카테고리 · $title';
  }

  @override
  String get categoriesSectionDetails => '세부 정보';

  @override
  String get categoriesActive => '활성';

  @override
  String get categoriesSave => '저장';

  @override
  String get categoriesSectionLogs => '기록 항목';

  @override
  String get categoriesNoEntries => '아직 기록이 없습니다.';

  @override
  String get categoriesSectionPlans => '계획';

  @override
  String get categoriesAddPlan => '계획 추가';

  @override
  String get categoriesNoPlans => '아직 계획이 없습니다.';

  @override
  String get categoriesYes => '예';

  @override
  String get categoriesNo => '아니요';

  @override
  String categoriesSourceLabel(Object source) {
    return '출처: $source';
  }

  @override
  String get categoriesFilterAll => '전체';

  @override
  String get categoriesCadenceDaily => '매일';

  @override
  String get categoriesCadenceWeekly => '매주';

  @override
  String get categoriesCadenceMonthly => '매월';

  @override
  String get categoriesCadenceYearly => '매년';

  @override
  String get categoriesFilterWithNotes => '메모 있음';

  @override
  String get categoriesFilterRecent => '최근';

  @override
  String get categoriesFilter7d => '7일';

  @override
  String get categoriesFilter30d => '30일';

  @override
  String get categoriesFilter90d => '90일';

  @override
  String get categoriesSummaryCount => '기록';

  @override
  String get categoriesSummaryTotal => '합계';

  @override
  String get categoriesSummaryAvg => '평균';

  @override
  String get categoriesNewEntry => '새 기록';

  @override
  String get categoriesEditEntry => '기록 수정';

  @override
  String get categoriesPickDate => '날짜 선택';

  @override
  String get categoriesCompleted => '완료됨';

  @override
  String get categoriesFieldNote => '메모';

  @override
  String get categoriesFieldSource => '출처';

  @override
  String get categoriesDeleteConfirmTitle => '카테고리를 삭제할까요?';

  @override
  String get categoriesDeleteConfirmBody => '이 카테고리의 모든 기록이 삭제됩니다.';

  @override
  String get categoriesDelete => '삭제';

  @override
  String get categoriesNewPlan => '새 계획';

  @override
  String get categoriesEditPlan => '계획 수정';

  @override
  String get categoriesFieldCadence => '빈도';

  @override
  String get categoriesFieldDetailOptional => '세부 정보(선택 사항)';

  @override
  String get categoriesDeletePlanTitle => '계획을 삭제할까요?';

  @override
  String get categoriesDeletePlanBody => '이 계획은 영구적으로 삭제됩니다.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get onboardingBack => '뒤로';

  @override
  String get onboardingContinue => '계속';

  @override
  String get onboardingInitialize => 'LifeOS 시작 설정';

  @override
  String get onboardingOptionalSuffix => '(선택 사항)';

  @override
  String get onboardingStepActorTitle => '주인공';

  @override
  String get onboardingStepActorSubtitle =>
      '신체 지표는 LifeOS가 계산하는 모든 지표의 기준이 됩니다.';

  @override
  String get onboardingGenderLabel => '성별';

  @override
  String get onboardingGenderMale => '남성';

  @override
  String get onboardingGenderFemale => '여성';

  @override
  String get onboardingAgeLabel => '나이';

  @override
  String get onboardingUnitYears => '세';

  @override
  String get onboardingHeightLabel => '키';

  @override
  String get onboardingUnitCm => 'cm';

  @override
  String get onboardingUnitFt => 'ft';

  @override
  String get onboardingWeightLabel => '체중';

  @override
  String get onboardingUnitKg => 'kg';

  @override
  String get onboardingUnitLb => 'lb';

  @override
  String get onboardingStepEngineTitle => '엔진';

  @override
  String get onboardingStepEngineSubtitle =>
      '현재 질환, 약 및 보충제는 안전한 맞춤 AI 조언을 제공하는 데 사용됩니다.';

  @override
  String get onboardingConditionsLabel => '질환';

  @override
  String get onboardingConditionsHint => '예: 천식, 고혈압';

  @override
  String get onboardingMedicationsLabel => '현재 복용 중인 약';

  @override
  String get onboardingMedicationNamePlaceholder => '약 이름';

  @override
  String get onboardingMedicationDosePlaceholder => '복용량(예: 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => '빈도(예: 1일 1회)';

  @override
  String get onboardingSupplementsLabel => '보충제';

  @override
  String get onboardingSupplementNamePlaceholder => '보충제 이름';

  @override
  String get onboardingSupplementFreqPlaceholder => '빈도(예: 매일)';

  @override
  String get onboardingAllergiesLabel => '알레르기';

  @override
  String get onboardingAllergiesHint => '예: 땅콩, 페니실린';

  @override
  String get onboardingStepMotionTitle => '움직임';

  @override
  String get onboardingStepMotionSubtitle => '평소 활동 수준과 규칙적으로 운동하는 요일을 설정하세요.';

  @override
  String get onboardingActivityLevelLabel => '활동 수준';

  @override
  String get onboardingActivitySedentary => '주로 앉아서 생활';

  @override
  String get onboardingActivitySedentaryDesc => '주로 앉아서 하는 사무직.';

  @override
  String get onboardingActivityLight => '가볍게 활동';

  @override
  String get onboardingActivityLightDesc => '주 1–3회 가벼운 운동.';

  @override
  String get onboardingActivityModerate => '보통 수준으로 활동';

  @override
  String get onboardingActivityModerateDesc => '주 3–5회 중간 강도 운동.';

  @override
  String get onboardingActivityVery => '매우 활동적';

  @override
  String get onboardingActivityVeryDesc => '주 6회 이상 고강도 운동.';

  @override
  String get onboardingActivitySuper => '아주 높은 활동량';

  @override
  String get onboardingActivitySuperDesc => '운동선수 / 육체노동.';

  @override
  String get onboardingWorkoutDaysLabel => '운동 요일';

  @override
  String get onboardingDayMon => '월';

  @override
  String get onboardingDayTue => '화';

  @override
  String get onboardingDayWed => '수';

  @override
  String get onboardingDayThu => '목';

  @override
  String get onboardingDayFri => '금';

  @override
  String get onboardingDaySat => '토';

  @override
  String get onboardingDaySun => '일';

  @override
  String get onboardingStepRechargeTitle => '재충전';

  @override
  String get onboardingStepRechargeSubtitle => '양질의 수면은 다른 모든 지표의 기초입니다.';

  @override
  String get onboardingSleepTargetLabel => '목표 수면 시간';

  @override
  String get onboardingUnitHours => '시간';

  @override
  String get onboardingScheduleLabel => '일정';

  @override
  String get onboardingBedtimeLabel => '취침 시각';

  @override
  String get onboardingWakeUpLabel => '기상';

  @override
  String get onboardingStepNorthStarTitle => '북극성';

  @override
  String get onboardingStepNorthStarSubtitle => '방향을 선택하세요. 나머지는 계산해 드립니다.';

  @override
  String get onboardingGoalLose => '감량';

  @override
  String get onboardingGoalLoseDesc => '제지방량을 유지하면서 지속적으로 칼로리 적자를 만듭니다.';

  @override
  String get onboardingGoalMaintain => '유지';

  @override
  String get onboardingGoalMaintainDesc => '체중을 유지하면서 운동 능력과 회복에 집중합니다.';

  @override
  String get onboardingGoalGain => '증량';

  @override
  String get onboardingGoalGainDesc => '근육 성장을 목표로 칼로리를 더 섭취합니다.';

  @override
  String get onboardingDailyFuelLabel => '하루에 필요한 에너지';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => '단백질';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => '새 비밀번호 설정';

  @override
  String get resetPasswordBody => '계정에 사용할 새 비밀번호를 입력하세요.';

  @override
  String get resetPasswordSubmit => '비밀번호 업데이트';

  @override
  String get resetPasswordSuccess => '비밀번호를 업데이트했습니다.';

  @override
  String get resetPasswordFailed => '비밀번호를 업데이트하지 못했습니다. 다시 시도하세요.';

  @override
  String get authErrorOffline => '오프라인 상태입니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get authErrorRateLimited =>
      '짧은 시간에 시도가 너무 많았어요. 계정을 보호하기 위해 몇 분 동안 새 시도를 멈춰요. 주소와 비밀번호를 확인한 뒤 다시 시도하세요. 요청한 메일은 도착까지 최대 1시간이 걸릴 수 있어요.';

  @override
  String get authErrorRateLimitedMail =>
      '짧은 시간에 메일 요청이 너무 많았어요. 계정을 보호하기 위해 잠시 새 요청을 멈춰요. 받은편지함과 스팸함을 확인하세요. 새 메일은 조금 뒤에, 늦어도 1시간 안에 다시 요청할 수 있어요.';

  @override
  String get authErrorEmailUnconfirmed => '로그인하기 전에 이메일을 인증하세요.';

  @override
  String get authErrorRecoveryExpired =>
      '이 재설정 링크는 만료되었거나 이미 사용되었습니다. 새 링크를 요청하세요.';

  @override
  String get authErrorSessionExpired => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get authErrorSessionEnded =>
      '로그아웃되었습니다. 기록은 이 휴대폰에 그대로 있습니다. 같은 계정으로 로그인하면 볼 수 있습니다.';

  @override
  String get authErrorSessionChanged => '세션이 변경되었습니다. 계속하려면 새 재설정 링크를 여세요.';

  @override
  String get authErrorUnavailable => '요청을 완료하지 못했습니다. 다시 시도하세요.';

  @override
  String get authErrorCaptchaFailed => '보안 확인을 통과하지 못했습니다. 다시 시도하세요.';

  @override
  String get authCaptchaLabel => '보안 확인';

  @override
  String get authCheckEmailTitle => '이메일을 확인하세요';

  @override
  String authCheckEmailBody(Object email) {
    return '$email(으)로 새 계정을 만들 수 있다면 확인 링크가 곧 도착해요. 링크를 열어 계정 설정을 마치세요. 이 주소로 이미 계정이 있나요? 로그인하거나 비밀번호를 재설정하세요.';
  }

  @override
  String get authCheckEmailResend => '이메일 다시 보내기';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds초 후 다시 보내기';
  }

  @override
  String get authCheckEmailResent => '이 주소로 링크를 받을 수 있다면 곧 도착해요.';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return '먼저 $email을(를) 인증하세요. 보내 드린 메일의 링크를 여세요. 메일이 오지 않았거나 만료되었다면 아래에서 새 링크를 요청하세요.';
  }

  @override
  String get authCheckEmailChange => '다른 주소 사용';

  @override
  String get authLinkWorking => '링크를 여는 중…';

  @override
  String get authLinkSwitchTitle => '계정을 바꿀까요?';

  @override
  String authLinkSwitchBody(Object email) {
    return '$email 계정으로 로그인되어 있습니다. 이 링크는 메일을 받은 계정을 열고 이 휴대전화의 현재 로그인을 종료합니다. 직접 요청한 이메일일 때만 여세요.';
  }

  @override
  String get authLinkSwitchConfirm => '링크 열기';

  @override
  String get authLinkConfirmedTitle => '이메일 확인 완료';

  @override
  String authLinkConfirmedBody(Object email) {
    return '$email 계정으로 로그인했습니다.';
  }

  @override
  String get authLinkFailedTitle => '이 링크가 작동하지 않았습니다';

  @override
  String get authLinkExpired =>
      '만료되었거나 이미 사용된 링크입니다. 이메일이 이미 확인되었다면 로그인하면 됩니다. 아니라면 새 이메일을 보내세요.';

  @override
  String get authLinkDamaged =>
      '링크가 불완전하거나 손상되었거나 LifeOS의 링크가 아닙니다. LifeOS 이메일에서 직접 열거나 새 이메일을 보내세요.';

  @override
  String get authLinkSendConfirmation => '새 확인 이메일 보내기';

  @override
  String get authLinkSendReset => '새 재설정 이메일 보내기';

  @override
  String authLinkSent(Object email) {
    return '$email 주소로 대기 중인 계정이 있으면 새 이메일이 곧 도착합니다.';
  }

  @override
  String get authErrorNotInThisVersion =>
      '이 버전에서는 계정 로그인을 사용할 수 없습니다. 데이터는 이 휴대전화에 그대로 남아 있습니다.';

  @override
  String get onb2HeroTitle => '삶 전체를 살펴보는 AI.';

  @override
  String get onb2HeroTitleNoAi => '삶의 모든 것을 한곳에.';

  @override
  String get onb2HeroQuote => '기기에 기록. 수동 입력은 오프라인에서도 작동합니다.';

  @override
  String get onb2Proof1T => '기기 내 기록';

  @override
  String get onb2Proof1D => '일일 기록을 기기에 보관하세요. 클라우드 동기화는 선택 사항입니다.';

  @override
  String get onb2Proof2T => '계정 없이';

  @override
  String get onb2Proof2D => '이메일 없이 처음부터 모든 기능을 사용하세요.';

  @override
  String get onb2Proof3T => '내 승인으로 사용하는 AI';

  @override
  String get onb2Proof3D =>
      '온라인 AI를 사용할 수 있을 때, 보내기 전에 정확한 텍스트와 표시된 제공업체를 확인하세요.';

  @override
  String get onb2Disclaimer =>
      'LifeOS는 의료 앱이 아니며 진단이나 치료를 제공하지 않습니다. 표시되는 패턴은 상관관계이며 인과관계가 아닙니다.';

  @override
  String get onb2DisclaimerAck => '알겠습니다';

  @override
  String get onb2Start => '시작하기';

  @override
  String get onboardingPhoneEnough =>
      '스마트워치가 없어도 됩니다. LifeOS는 휴대전화 데이터와 직접 입력한 기록만으로 모든 기능을 사용할 수 있습니다.';

  @override
  String get onboardingAhaExampleTag => '분석 예시';

  @override
  String get onboardingAhaExampleInsight =>
      '수면이 6시간 미만으로 줄어든 주에는 지출이 23% 증가합니다.';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOS는 직접 기록하기로 선택한 데이터에서 관계를 찾습니다. 이는 설명을 위한 예시이며 예측이 아닙니다. 패턴을 찾으려면 충분히 겹치는 데이터가 필요하며, 발견이 보장되지는 않습니다.';

  @override
  String get onb2IntentTitle => '지금 가장 개선하고 싶은 것은 무엇인가요?';

  @override
  String get onb2IntentSub =>
      '하나를 선택하세요. 디지털 트윈이 여기서 시작합니다. 나중에 언제든 변경할 수 있습니다.';

  @override
  String get onb2IntentSleep => '더 나은 수면';

  @override
  String get onb2IntentSleepD => '리듬 + 휴식';

  @override
  String get onb2IntentEnergy => '더 많은 에너지';

  @override
  String get onb2IntentEnergyD => '움직임 + 영양';

  @override
  String get onb2IntentMoney => '재정 관리';

  @override
  String get onb2IntentMoneyD => '예산 + 저축';

  @override
  String get onb2IntentFocus => '집중 및 학습';

  @override
  String get onb2IntentFocusD => '깊이 몰입하기';

  @override
  String get onb2IntentHabit => '꾸준한 습관';

  @override
  String get onb2IntentHabitD => '루틴 + 연속 기록';

  @override
  String get onb2IntentBalance => '전반적인 균형';

  @override
  String get onb2IntentBalanceD => '여러 영역을 조금씩';

  @override
  String get onb2SkipForNow => '지금은 건너뛰기';

  @override
  String get onb2Continue => '계속';

  @override
  String get onb2ContextTitle => '가벼운 질문 몇 가지.';

  @override
  String get onb2ContextSub => '약이나 신체 지표 같은 자세한 내용은 해당 기능을 처음 사용할 때 물어봅니다.';

  @override
  String get onb2BedtimeQ => '보통 몇 시에 잠자리에 드나요?';

  @override
  String get onb2BedBefore22 => '22:00 이전';

  @override
  String get onb2BedAfter01 => '01:00 이후';

  @override
  String get onb2WakeQ => '목표 기상 시각은?';

  @override
  String get onb2WakeVariable => '일정하지 않음';

  @override
  String get onb2SleepTargetLabel => '목표 수면';

  @override
  String get onb2SkipStep => '건너뛰기';

  @override
  String get onb2TwinForming => '디지털 트윈을 만드는 중입니다.';

  @override
  String get onb2TwinFormingSub => '선택한 내용을 바탕으로 나에게 맞는 시작을 준비합니다.';

  @override
  String get onb2SeedRoutineSub => '3단계 · 매일';

  @override
  String get onb2SeedTrackingT => '기록할 준비가 되었습니다';

  @override
  String get onb2SeedTrackingD => '빠른 추가 및 수동 입력';

  @override
  String get onb2SeedInsightT => '첫 분석 목표';

  @override
  String get onb2SeedInsightD => '14일간의 데이터로 첫 패턴 찾기';

  @override
  String get onb2Ready => '준비됨';

  @override
  String get onb2RoutineSleep => '저녁 마무리';

  @override
  String get onb2RoutineEnergy => '아침 에너지 루틴';

  @override
  String get onb2RoutineMoney => '저녁 지출 기록';

  @override
  String get onb2RoutineFocus => '깊은 집중 시간';

  @override
  String get onb2RoutineHabit => '일일 기준 루틴';

  @override
  String get onb2RoutineBalance => '저녁 균형 루틴';

  @override
  String get onb2FirstTouchTitle => '오늘을 위한 한 번의 터치.';

  @override
  String get onb2FirstTouchSub => '물을 마신 양을 기록하세요. 디지털 트윈이 여기서 배우기 시작합니다.';

  @override
  String get onb2WaterCup => '물 한 잔';

  @override
  String get onb2WaterHint => '마실 때마다 채우세요 · 목표 2.5 L';

  @override
  String get onb2FirstLogCelebrate => '계속을 누르면 선택한 양이 저장됩니다.';

  @override
  String get onb2WaterRecorded => '이 양은 이미 기록되었습니다. 계속해도 중복 추가되지 않습니다.';

  @override
  String get onb2DoLater => '나중에 할게요';

  @override
  String get onb2NotifTitle => '저녁 루틴 알림을 받을까요?';

  @override
  String get onb2NotifSub => '멘토의 말투로 하루 최대 1회 알려드립니다. 언제든 끌 수 있습니다.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · 멘토';

  @override
  String get onb2NotifFootnote => '스팸 없이, 루틴 시간에만 한 번 부드럽게 알려드립니다.';

  @override
  String get privacyHookPermissionMicro =>
      '알림은 기기에서 예약되며, 알림 관련 정보는 기기 밖으로 나가지 않습니다.';

  @override
  String get onb2NotifDecline => '지금은 안 할게요';

  @override
  String get onb2NotifAccept => '알려 주세요';

  @override
  String get onb2PaywallTitle => '세 가지를 한 앱에서?';

  @override
  String get onb2PaywallSub => '건강, 재정, 학습을 한곳에서. 무료로 시작하고 Premium 옵션을 살펴보세요.';

  @override
  String get onb2FreeFeatures => '5개 영역 · 빠른 추가 · 주간 요약 · 활성 루틴 5개';

  @override
  String get onb2ProFeatures =>
      '더 많은 루틴 · 이용 가능할 때 요청별 텍스트 승인으로 사용하는 선택적 온라인 AI · 영역 간 패턴 · 월간 요약';

  @override
  String get onb2ProFeaturesNoAi => '더 많은 루틴 · 영역 간 패턴 · 월간 요약';

  @override
  String get onb2ContinueFree => '무료로 계속';

  @override
  String get onb2TryPro => 'Premium 살펴보기';

  @override
  String get todayNowKickerRoutine => '지금 · 루틴';

  @override
  String get todayNowKickerBreak => '지금 · 잠시 숨 고르기';

  @override
  String get todayNowKickerEvening => '지금 · 하루 마무리';

  @override
  String get todayNowMoodSub => '한낮 체크인 · 10초';

  @override
  String get todayNowEveningTitle => '5분 안에 하루를 이야기하세요.';

  @override
  String get todayNowEveningSub => 'Z-Report · 음성 또는 텍스트';

  @override
  String get todayNowStartZ => 'Z-Report 시작';

  @override
  String get todayNowTomorrow => '내일';

  @override
  String get todayNowComplete => '완료';

  @override
  String get todayNowSnooze => '나중에';

  @override
  String get todayNowAllDone => '오늘 할 일을 모두 마쳤어요. 이제 흐름을 살펴보세요.';

  @override
  String get todayNowTodayTag => '오늘';

  @override
  String get todaySectionPulse => '영역별 흐름';

  @override
  String get todayArchiveRow => '보관함 — 지난날';

  @override
  String get pw2Hero => '건강, 재정, 학습을 하나의 트윈으로.';

  @override
  String get pw2HeroSub => '무료 등급은 계속 이용할 수 있습니다. Premium에는 분석 및 연결 기능이 추가됩니다.';

  @override
  String get pw2TableTitle => '솔직한 비교';

  @override
  String get pw2RowDomains => '5개 영역 기본 기록';

  @override
  String get pw2RowQuickAdd => '빠른 추가';

  @override
  String get pw2RowWeekly => '주간 요약';

  @override
  String get pw2RowRoutines => '진행 중인 루틴';

  @override
  String get pw2RowTrackers => '맞춤 측정';

  @override
  String get pw2RowAiJournal => '이용 가능할 때 선택적으로 사용하는 온라인 AI 일기 분석';

  @override
  String get pw2RowCross => '영역 간 상관관계';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => '월간 요약';

  @override
  String get pw2RowVoiceZ => '음성 Z-Report';

  @override
  String get pw2RowAnalytics => '고급 분석';

  @override
  String get pw2RowExport => '데이터 내보내기';

  @override
  String get pw2TrialTitle => '14일 체험 · 진행 일정';

  @override
  String get pw2TrialNoSurprise => '예상치 못한 일 없이 날짜를 명확히 알려드립니다.';

  @override
  String get pw2TrialN1T => '오늘 · 전체 이용';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · 모든 Pro 기능';
  }

  @override
  String get pw2TrialN2T => '12일 차 · 여전히 무료';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2일 남음 — 스토어에서 언제든 취소';
  }

  @override
  String get pw2TrialN3T => '14일 차 · 결제 시작';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 취소하지 않으면 스토어에서 요금이 청구됩니다';
  }

  @override
  String get pw2TrialCta => '14일 무료 체험';

  @override
  String get pw2OfferConfirmationNote =>
      '확정하기 전에 스토어에서 가격, 결제 조건 및 이용 가능한 혜택을 보여드립니다.';

  @override
  String get pw2GoPro => 'Premium 이용';

  @override
  String get pw2AlreadyPremium => '이미 Premium입니다';

  @override
  String get pw2CheckingAccount => '이 계정의 구매 내역을 확인하는 중…';

  @override
  String get pw2CheckFailed =>
      '이 계정의 구매 내역을 확인하지 못했습니다. 보유한 권리가 아직 여기에 표시되지 않을 수 있습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get restoreRefusedOtherAccount =>
      '이 구매는 다른 LifeOS 계정에 속해 있습니다. 사용하려면 해당 계정으로 로그인하세요.';

  @override
  String get restoreRefusedSignIn => 'LifeOS 계정에 로그인한 다음 다시 복원하세요.';

  @override
  String get restoreRefusedNotConfirmed => '스토어에서 이 계정의 활성 구매를 확인하지 못했습니다.';

  @override
  String get restoreRefusedUnreachable =>
      '지금은 구매를 확인할 수 없습니다. 변경된 내용은 없습니다. 나중에 다시 시도하세요.';

  @override
  String get onb2PlusActive => 'Plus 요금제가 활성화되어 있습니다';

  @override
  String get paywallPlusTitle => 'Plus 요금제를 이용 중입니다. 포함된 기능:';

  @override
  String get paywallPlusOther =>
      '나머지 기능은 Premium에 포함됩니다. 전환하려면 스토어에서 Plus를 해지하세요. 기간이 끝나면 여기에서 Premium을 시작할 수 있습니다.';

  @override
  String get paywallManageSubscription => '구독 관리';

  @override
  String get pw2GoPlus => 'Plus 이용';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/월 · 자동 갱신 · 언제든 취소 가능';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/년 · 자동 갱신 · 언제든 취소 가능';
  }

  @override
  String get pw2PeriodMonthly => '월간';

  @override
  String get pw2PeriodYearly => '연간';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent% 절약';
  }

  @override
  String get pw2YearlyTrialNote => '무료 체험은 월간 요금제에 적용되며, 연간 요금제는 즉시 시작됩니다.';

  @override
  String get pw2NoTrialNote =>
      '이 상품에는 체험이 없지만 무료 등급은 항상 모든 기능을 제한 없이 제공합니다. 원하면 먼저 사용해 보세요.';

  @override
  String get pw2StoreFailMsg => '스토어에 연결하지 못했습니다. 가격을 불러오지 못했으니 연결을 확인하세요.';

  @override
  String get pw2CtaWaitsPrice => '가격을 불러오면 활성화됩니다';

  @override
  String get pw2FreeWorks => '가격을 불러오지 못해도 무료 등급은 언제나 모든 기능을 계속 사용할 수 있습니다.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      '요금제를 선택해도 클라우드 동기화가 켜지지는 않습니다. 선택적 연결은 설정에서 별도로 관리합니다.';

  @override
  String get paywallFreeTierPromise =>
      '무료 등급이 갑자기 사라지는 일은 없습니다. 오늘 무료인 기능은 계속 무료입니다.';

  @override
  String get twinStateEmpty => '이제 막 만났어요. 기록을 쌓아 주면 더 잘 이해할게요.';

  @override
  String get twinStateSparse => '모습을 갖춰 가고 있어요. 며칠만 더 기록해 주세요.';

  @override
  String get twinStateRich => '이제 당신을 꽤 잘 알아요. 물어보고 싶은 것이 있나요?';

  @override
  String get twinStateDormant => '여기에서 기다릴게요. 준비되면 돌아오세요.';

  @override
  String get twinLabel => '나의 트윈';

  @override
  String get healthConnectTitle => '건강 데이터 연결';

  @override
  String healthConnectBody(String source) {
    return '$source에서 허용한 걸음 수, 수면 및 운동 데이터를 읽습니다. 기기의 건강 설정에서 접근을 관리할 수 있습니다.';
  }

  @override
  String get healthConnectCta => '연결';

  @override
  String get healthConnectConnected => '연결됨';

  @override
  String get healthConnectAppleRequestCompleted => '접근 요청 완료';

  @override
  String get healthConnectAppleReadAccessHint =>
      'Apple Health에서 읽기 접근을 관리하세요. LifeOS는 어떤 데이터 유형을 허용했는지 확인할 수 없습니다.';

  @override
  String get healthConnectSyncNow => '지금 동기화';

  @override
  String get healthConnectSyncing => '동기화 중…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return '오늘 $_temp0보';
  }

  @override
  String get healthConnectDenied => '권한이 필요합니다. 설정에서 건강 데이터 접근을 허용하세요.';

  @override
  String get healthPhoneEnough =>
      '웨어러블이 없나요? LifeOS는 휴대전화만으로 모든 기능을 사용할 수 있습니다.';

  @override
  String get privacyHook2 =>
      '건강, 습관 및 루틴을 한곳에서 기록하세요. 건강 데이터 접근과 클라우드 동기화는 선택 사항이며, 사용 가능한 기능은 기기와 권한에 따라 다릅니다.';

  @override
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => '건강 데이터로 자동 완료됨';

  @override
  String get healthCoachEmpty => '데이터를 기록하면 코치가 여기에 이야기를 시작합니다.';

  @override
  String get healthReadinessEmptyHint =>
      'Apple Health를 연결하거나 기록을 추가하세요. 실제 데이터를 바탕으로 준비도 점수와 지표가 여기에 쌓입니다.';

  @override
  String get healthEmptyToday => '오늘 기록이 없습니다. 추가하는 대로 여기에 표시됩니다.';

  @override
  String get healthEmptyWorkout => '아직 운동 기록이 없습니다.';

  @override
  String get healthEmptyNutrition => '아직 식사 기록이 없습니다.';

  @override
  String get healthEmptySleep => '아직 수면 기록이 없습니다.';

  @override
  String get healthEmptyMedication => '아직 약이나 보충제 기록이 없습니다.';

  @override
  String get healthEmptyBloodwork => '아직 혈액 검사 기록이 없습니다.';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes분 · $kcal kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return '단백질 $p · 탄수화물 $c · 지방 $f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '수면 $hours시간 $minutes분';
  }

  @override
  String get healthHubWorkoutLogTitle => '운동 기록';

  @override
  String get healthHubWorkoutLogSub => '시간과 칼로리를 포함한 근력 또는 유산소 운동';

  @override
  String get healthHubNutritionLogTitle => '식사 기록';

  @override
  String get healthHubNutritionLogSub => '칼로리와 주요 영양소를 포함한 식사 — 추정값은 사용하지 않습니다';

  @override
  String get healthEmptyMeasurementHistory => '아직 측정 기록이 없습니다.';

  @override
  String get healthEmptyLogCta => '기록 추가';

  @override
  String get chronicTitle => '만성 질환 관리';

  @override
  String get chronicIntro =>
      '약, 측정값 또는 혈액 검사를 정기적으로 기록하는 분을 위해 모든 정보를 한곳에 모았습니다.';

  @override
  String chronicMedsCount(String count) {
    return '복용 중인 약: $count개';
  }

  @override
  String get chronicEmptyMeds => '아직 복용 중인 약이 없습니다. 눌러서 추가하세요.';

  @override
  String chronicMeasurementsLast(String date) {
    return '최근 측정: $date';
  }

  @override
  String get chronicEmptyMeasurements => '아직 측정 기록이 없습니다. 눌러서 추가하세요.';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '검사 묶음 $_temp0개 기록 · 최근: $date';
  }

  @override
  String get chronicEmptyBloodwork => '아직 혈액 검사 기록이 없습니다. 눌러서 첫 검사 묶음을 추가하세요.';

  @override
  String get healthChronicRowTitle => '만성 질환 관리';

  @override
  String get healthChronicRowSub => '약, 측정값 및 혈액 검사를 한곳에서 기록하세요';

  @override
  String get educationMentorEmpty => '학습을 기록하면 멘토가 여기에 이야기를 시작합니다.';

  @override
  String get educationMentorRoleTag => '멘토';

  @override
  String get educationHeroEmptyHint => '학습 시간을 기록하면 여기에 주간 합계와 일별 내역이 쌓입니다.';

  @override
  String get educationEmptyToday => '오늘 학습 기록이 없습니다.';

  @override
  String get educationEmptyCourses => '아직 추가한 강의가 없습니다.';

  @override
  String get educationEmptyBooks => '아직 추가한 도서가 없습니다.';

  @override
  String get educationEmptyPomodoro => '아직 포모도로 세션이 없습니다.';

  @override
  String get educationEmptyPlan => '아직 주간 계획이 없습니다.';

  @override
  String get educationEmptyReview => '돌아보려면 며칠 이상의 학습 데이터가 필요합니다.';

  @override
  String get educationEmptyAddCta => '할 일 / 템플릿 추가';

  @override
  String get miscVehicleEmpty =>
      '아직 차량을 추가하지 않았습니다. 차량을 추가하여 주유, 정비 및 비용을 한곳에서 기록하세요.';

  @override
  String get miscVehicleEmptyCta => '차량 추가';

  @override
  String get healthBloodworkEmpty =>
      '아직 혈액 검사 기록이 없습니다. 검사 결과를 입력하면 지표, 참고 범위 및 추이가 여기에 표시됩니다.';

  @override
  String get healthVitalsEmptyMessage =>
      'Apple Health 또는 Health Connect를 연결하거나 데이터를 기록하면 활력 징후가 여기에 표시됩니다.';

  @override
  String get healthBodyMeasurementsEmpty =>
      '아직 신체 치수 기록이 없습니다. 첫 측정값을 기록하면 체중, 허리둘레, 체지방 및 근육의 추이가 여기에 표시됩니다.';

  @override
  String get weeklyEssenceEmpty =>
      '주간 요약을 만들기에는 아직 데이터가 부족합니다. 기분, 집중 및 습관을 기록하면 이번 주의 핵심이 여기에 표시됩니다.';

  @override
  String get weeklyReflectionEmpty =>
      '아직 돌아보기가 없습니다. 일기 기록이 충분히 쌓이면 주간 요약이 여기에 표시됩니다.';

  @override
  String get mealBreakfast => '아침 식사';

  @override
  String get mealLunch => '점심 식사';

  @override
  String get mealDinner => '저녁 식사';

  @override
  String get mealSnack => '간식';

  @override
  String get mealPreWorkout => '운동 전';

  @override
  String get mealPostWorkout => '운동 후';

  @override
  String get healthLogWorkoutTitle => '운동 기록';

  @override
  String get healthLogCardioTitle => '유산소 운동 기록';

  @override
  String get healthLogMealTitle => '식사 기록';

  @override
  String get healthLogVitalTitle => '측정값 기록';

  @override
  String get healthLogSheetSubtitle => '입력한 내용만 저장되며, 추정값은 사용하지 않습니다.';

  @override
  String get healthFieldName => '이름(선택 사항)';

  @override
  String get healthFieldDurationMin => '시간(분)';

  @override
  String get healthFieldCaloriesKcal => '칼로리(kcal)';

  @override
  String get healthFieldActivityName => '활동';

  @override
  String get healthFieldDistanceKm => '거리(km, 선택 사항)';

  @override
  String get healthFieldProteinG => '단백질(g)';

  @override
  String get healthFieldCarbsG => '탄수화물(g)';

  @override
  String get healthFieldFatG => '지방(g)';

  @override
  String get healthFieldValue => '값';

  @override
  String get healthLogSave => '저장';

  @override
  String get healthLogPositiveNumber => '0보다 큰 숫자를 입력하세요';

  @override
  String get healthLogSavedSnack => '저장됨';

  @override
  String get healthLogFailedSnack => '저장하지 못했습니다. 기록된 내용은 없습니다. 다시 시도하세요.';

  @override
  String get commonNotSavedSnack => '적용하지 못해 변경된 내용이 없습니다. 다시 시도하세요.';

  @override
  String get healthVitalRestingHr => '안정 시 심박수';

  @override
  String get healthVitalSystolic => '수축기';

  @override
  String get healthVitalDiastolic => '이완기';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => '가동성';

  @override
  String get healthTrainingTypeOther => '기타';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0회 · $minutes분';
  }

  @override
  String get healthBodyCompAllMeasurements => '모든 측정값';

  @override
  String healthBodyCompLatest(String date) {
    return '최근: $date';
  }

  @override
  String get healthStatWaist => '허리둘레';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '식사 $count회',
      one: '식사 1회',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get weeklyPrevWeek => '이전 주';

  @override
  String get weeklyNextWeek => '다음 주';

  @override
  String get weeklyMetricSleep => '평균 수면';

  @override
  String get weeklyMetricWater => '물';

  @override
  String get weeklyMetricFocus => '집중 시간';

  @override
  String get monthlySummarySection => '월간 요약';

  @override
  String get weeklyMetricHabits => '습관';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0회 완료';
  }

  @override
  String get weeklyMetricRoutines => '루틴 완료율';

  @override
  String get weeklyMetricAlignment => '가치 일치도';

  @override
  String get weeklyMetricJournal => '일기 기록';

  @override
  String weeklyValueHours(String hours) {
    return '$hours시간';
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
    return '$start – $end 사이의 메모를 바탕으로 함';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      '자유 시뮬레이터는 실제 순자산과 저축 데이터를 사용합니다. 재정에서 자산과 월 저축액을 추가하면 언제 경제적 자유에 도달하는지 여기에 표시됩니다.';

  @override
  String get lifeProjectMilestonesEmpty =>
      '아직 중간 목표가 없습니다. 이 프로젝트를 수정하여 목표를 추가하세요.';

  @override
  String get lifeProjectResourcesEmpty =>
      '아직 자원이 없습니다. 이 프로젝트에 예산, 시간 등의 자원을 추가하세요.';

  @override
  String lifeProjectDeadline(String date) {
    return '마감일: $date';
  }

  @override
  String get alignSuggestPushTask => '중요한 할 일 하나를 진행하세요.';

  @override
  String get alignSuggestFixPhysical => '신체 활동 루틴을 바로잡으세요.';

  @override
  String get alignSuggestControlSpending => '지출을 관리하세요.';

  @override
  String get alignSuggestLogGoals => '장기 목표를 위해 한 가지를 기록하세요.';

  @override
  String get alignSuggestImproveSleep => '수면의 질을 개선하세요.';

  @override
  String get alignSuggestSolidDiscipline => '오늘은 절제력을 잘 발휘했어요.';

  @override
  String get alignSuggestStartLogging =>
      '오늘 한 가지를 기록하세요. 실제로 남긴 기록에서 점수가 시작됩니다.';

  @override
  String get alignNoDataYet => '아직 데이터 없음';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — 방향에서 벗어남 · 10 — 완전히 일치 · 오늘 $score';
  }

  @override
  String get profileChronicDiabetes => '당뇨병';

  @override
  String get profileChronicHypertension => '고혈압';

  @override
  String get profileChronicAsthma => '천식';

  @override
  String get profileChronicHeart => '심장 질환';

  @override
  String get profileChronicThyroid => '갑상선';

  @override
  String get profileChronicOther => '기타';

  @override
  String get profileFieldSelectPlaceholder => '선택...';

  @override
  String get backupTitle => '백업 및 복원';

  @override
  String get backupLoadingTitle => '불러오는 중';

  @override
  String get backupLoadingMessage => '백업 도구 준비 중...';

  @override
  String get backupToolsUnavailable => '백업 도구를 사용할 수 없습니다';

  @override
  String get backupSectionBackup => '백업';

  @override
  String get backupPartialScopeNotice =>
      '측정 카테고리, 측정 기록, 측정 계획, 일기 기록 및 삭제 기록만 포함됩니다. 모듈 데이터베이스와 기타 앱 데이터는 포함되지 않습니다. LifeOS 전체 백업이 아닙니다.';

  @override
  String get backupLocalFileNotice =>
      '내보낸 JSON 파일은 암호화되지 않습니다. 이 기기의 LifeOS 내부에 저장되며, 이 화면에서는 파일을 공유하거나 iCloud 또는 Google Drive로 전송하지 않습니다. 앱을 삭제하거나 기기를 분실하면 이 사본이 사라질 수 있습니다.';

  @override
  String get backupExportToFile => '백업을 파일로 내보내기';

  @override
  String backupExportedTo(String path) {
    return '내보낸 위치: $path';
  }

  @override
  String backupLastExport(String path) {
    return '최근 내보내기: $path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return '내보낸 시각: $dateTime';
  }

  @override
  String get backupSectionRestore => '복원';

  @override
  String get backupRestoreMode => '복원 방식';

  @override
  String get backupModeReplace => '바꾸기';

  @override
  String get backupFilePickerUnsupported => '파일 선택은 아직 지원되지 않습니다';

  @override
  String get backupChooseFile => '백업 파일 선택';

  @override
  String get backupPasteFilePath => '파일 경로 붙여넣기';

  @override
  String get backupLoadPreview => '미리보기 불러오기';

  @override
  String get backupReplaceWarning => '바꾸기를 실행하면 로컬 데이터를 덮어씁니다.';

  @override
  String get backupRestoreButton => '백업 복원';

  @override
  String get backupPreviewTitle => '미리보기';

  @override
  String backupPreviewSchema(String version) {
    return '스키마: $version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return '내보낸 시각: $date';
  }

  @override
  String backupPreviewCategories(int count) {
    return '카테고리: $count개';
  }

  @override
  String backupPreviewEntries(int count) {
    return '기록: $count개';
  }

  @override
  String backupPreviewPlans(int count) {
    return '계획: $count개';
  }

  @override
  String backupPreviewNotes(int count) {
    return '일기 기록: $count개';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return '잘못되어 건너뛴 항목: $count개';
  }

  @override
  String get backupRestoreDialogTitle => '백업을 복원할까요?';

  @override
  String get backupRestoreDialogBody => '로컬 데이터가 바뀝니다. 안전한 백업이 있는지 확인하세요.';

  @override
  String get backupCancel => '취소';

  @override
  String get backupRestoreConfirm => '복원';

  @override
  String get backupRestoreCompleted => '복원이 완료되었습니다';

  @override
  String get privacyTitle => '개인정보 및 데이터';

  @override
  String get privacyYourDataTitle => '내 데이터';

  @override
  String get privacyYourDataBody1 => 'LifeOS는 데이터를 주로 기기에 저장합니다.';

  @override
  String get privacyYourDataBody2 =>
      '기록, 카테고리, 계획 및 메모는 앱 저장 공간을 사용하여 기기에 저장됩니다.';

  @override
  String get privacyYourDataBody3 =>
      '선택적 동기화, 온라인 AI, 외부 데이터 출처 및 오류 보고는 각각의 설정이나 승인에 따라 해당 제공업체로 데이터를 전송할 수 있습니다.';

  @override
  String get privacySyncTitle => '동기화(선택 사항)';

  @override
  String get privacySyncBody1 =>
      '로그인한 계정에서 클라우드 동기화를 켜면 지원되는 측정과 기록이 해당 계정에 복사됩니다.';

  @override
  String get privacySyncBody2 =>
      '동기화는 전체 백업이 아닙니다. 업데이트나 삭제가 여러 기기의 기록을 바꿀 수 있습니다.';

  @override
  String get privacySyncBody3 => '동기화를 켜지 않고도 LifeOS를 사용할 수 있습니다.';

  @override
  String get privacyBackupTitle => '백업 및 내보내기';

  @override
  String get privacyBackupBody1 => '백업 도구는 백업 화면에 표시된 지원 데이터를 내보냅니다.';

  @override
  String get privacyBackupBody2 =>
      '백업 화면에는 포함 범위와 저장된 파일의 위치가 표시됩니다. 내보낸 파일은 클라우드 동기화와 별개입니다.';

  @override
  String get privacyBackupBody3 => '내보낸 파일에는 민감한 정보가 포함될 수 있습니다.';

  @override
  String get privacyLogsTitle => '로그 및 진단 정보';

  @override
  String get privacyLogsBody1 => 'LifeOS는 문제 진단에 도움이 되는 기술 로그를 기기에 보관합니다.';

  @override
  String get privacyLogsBody2 => '로컬 로그의 상세 수준과 오류 보고 전송은 별개의 설정입니다.';

  @override
  String get privacyDiagnosticsLogsLabel => '진단 로그';

  @override
  String get privacyVerbosityQuiet => '최소';

  @override
  String get privacyVerbosityNormal => '기본';

  @override
  String get privacyVerbosityVerbose => '상세';

  @override
  String get privacyVerbosityHelp =>
      '최소 모드에서는 경고와 오류만 기록합니다. 상세 모드에서는 지원을 위한 자세한 정보가 추가됩니다.';

  @override
  String get privacyCrashReportsTitle => '오류 보고서';

  @override
  String get privacyCrashReportsBody =>
      '오류 보고는 직접 켜기 전까지 꺼져 있습니다. 전송 전에 사용자 및 이메일 필드는 제거되지만 기술적 오류 맥락은 남을 수 있습니다. 다시 끌 수 있습니다.';

  @override
  String get privacyCrashReportsToggle => '선택적 오류 보고 전송';

  @override
  String get privacyControlTitle => '직접 관리';

  @override
  String get privacyControlBody1 => '언제든 데이터 삭제 또는 보관';

  @override
  String get privacyControlBody2 => '데이터 내보내기 또는 복원';

  @override
  String get privacyControlBody3 => '동기화 끄기';

  @override
  String get privacyControlBody4 => '로그 지우기';

  @override
  String get privacyPolicyTitle => '개인정보 처리방침';

  @override
  String get privacyPolicyButton => '개인정보 처리방침 보기';

  @override
  String get healthConnectAppleHealthDescription =>
      '자동 데이터 동기화를 위해 Apple Health에 연결';

  @override
  String get healthConnectHealthConnectDescription =>
      '자동 데이터 동기화를 위해 Google Health Connect에 연결';

  @override
  String healthConnectLastSync(String time) {
    return '최근 동기화: $time';
  }

  @override
  String get healthConnectDataPermissions => '데이터 권한';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '$metric에 대한 권한이 거부되었습니다';
  }

  @override
  String get healthConnectConflictResolutionTitle => '데이터 충돌 해결';

  @override
  String get healthConnectConflictResolutionDescription =>
      '동일한 지표에 수동 및 자동 데이터가 모두 있는 경우:';

  @override
  String get healthConnectPreferAutomaticLabel => '자동 우선(기본값)';

  @override
  String get healthConnectPreferAutomaticDescription =>
      '웨어러블/API 데이터를 사용합니다. 수동 입력은 참고용으로 유지됩니다.';

  @override
  String get healthConnectPreferManualLabel => '수동 우선';

  @override
  String get healthConnectPreferManualDescription =>
      '둘 다 있는 경우 수동 입력을 자동 데이터보다 우선합니다.';

  @override
  String get healthConnectMetricSteps => '걸음 수';

  @override
  String get healthConnectMetricWorkouts => '운동';

  @override
  String get healthConnectMetricActiveMinutes => '활동 시간(분)';

  @override
  String get healthConnectMetricSleepDuration => '수면 시간';

  @override
  String get healthConnectMetricSleepStages => '수면 단계';

  @override
  String get healthConnectMetricRestingHeartRate => '안정 시 심박수';

  @override
  String get healthConnectMetricHrv => 'HRV(RMSSD)';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => '혈압';

  @override
  String get quickAddTitle => '빠른 추가';

  @override
  String quickAddDateLabel(String date) {
    return '날짜: $date';
  }

  @override
  String get quickAddEmptyTitle => '고정된 카테고리가 없습니다';

  @override
  String get quickAddEmptyMessage => '빠른 추가를 사용하려면 카테고리를 고정하세요.';

  @override
  String get quickAddAddAllFilled => '입력한 항목 모두 추가';

  @override
  String get quickAddNothingToAdd => '추가할 내용이 없습니다';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개를 추가했습니다';
  }

  @override
  String get quickAddInvalidNumber => '잘못된 숫자';

  @override
  String get quickAddNoteTooltip => '메모';

  @override
  String get quickAddDone => '완료';

  @override
  String get quickAddTextLabel => '텍스트';

  @override
  String get quickAddValueLabel => '값';

  @override
  String get quickAddNoteLabel => '메모';

  @override
  String quickAddAddedSingle(String title) {
    return '추가됨: $title';
  }

  @override
  String get quickAddAddButton => '추가';

  @override
  String get quickAddUndo => '실행 취소';

  @override
  String get quickAddUndone => '실행 취소됨';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      '학습 기록이 쌓이면 멘토가 이 데이터를 바탕으로 맞춤 제안을 시작합니다.';

  @override
  String get healthScoreEmptyMessage =>
      '준비도 점수는 실제 건강 데이터로 계산됩니다. Apple Health를 연결하거나 수면/활동/HRV를 기록하면 점수가 여기에 표시됩니다.';

  @override
  String get healthScoreEmptyCta => '건강 데이터 연결';

  @override
  String get financeDeleteConfirmTitle => '삭제할까요?';

  @override
  String get financeDeleteConfirmBody => '이 항목을 삭제할까요? 되돌릴 수 없습니다.';

  @override
  String get financeDeleteCancel => '취소';

  @override
  String get financeDeleteConfirm => '삭제';

  @override
  String get healthStressHistoryEmpty => '아직 스트레스 기록이 없습니다';

  @override
  String get healthTrainingEmpty => '아직 훈련 프로그램이 없습니다. 첫 프로그램을 추가하여 시작하세요.';

  @override
  String get healthTrainingNewProgram => '새 프로그램';

  @override
  String get healthTrainingEditProgram => '프로그램 수정';

  @override
  String get healthTrainingProgramName => '프로그램 이름';

  @override
  String get healthTrainingTypeStrength => '근력';

  @override
  String get healthTrainingTypeCardio => '유산소 운동';

  @override
  String get healthTrainingTypeStretch => '스트레칭';

  @override
  String get healthTrainingTypeSport => '스포츠';

  @override
  String get healthTrainingWeeklyFrequency => '주간 빈도';

  @override
  String get healthTrainingDurationMin => '시간(분)';

  @override
  String get healthTrainingIntensityLow => '낮음';

  @override
  String get healthTrainingIntensityModerate => '보통';

  @override
  String get healthTrainingIntensityHigh => '높음';

  @override
  String get healthTrainingNotes => '메모';

  @override
  String get healthTrainingActive => '활성';

  @override
  String get healthTrainingCancel => '취소';

  @override
  String get healthTrainingSave => '저장';

  @override
  String get healthTrainingUnnamed => '이름 없음';

  @override
  String get healthTrainingPerWeekShort => '회/주';

  @override
  String get healthTrainingMinutesShort => '분';

  @override
  String get healthNutritionEmpty => '아직 영양 계획이 없습니다. 첫 계획을 추가하여 시작하세요.';

  @override
  String get healthNutritionAddPlan => '계획 추가';

  @override
  String get healthNutritionNewPlan => '새 계획';

  @override
  String get healthNutritionEditPlan => '계획 수정';

  @override
  String get healthNutritionPlanName => '계획 이름';

  @override
  String get healthNutritionTypeDaily => '매일';

  @override
  String get healthNutritionTypeWeekly => '매주';

  @override
  String get healthNutritionTargetCalories => '목표 칼로리';

  @override
  String get healthNutritionProteinG => '단백질(g)';

  @override
  String get healthNutritionCarbsG => '탄수화물(g)';

  @override
  String get healthNutritionFatsG => '지방(g)';

  @override
  String get healthNutritionMealsPerDay => '하루 식사 횟수';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '식사 $_temp0회';
  }

  @override
  String get healthNutritionNotes => '메모';

  @override
  String get healthNutritionActive => '활성';

  @override
  String get healthNutritionCancel => '취소';

  @override
  String get healthNutritionSave => '저장';

  @override
  String get healthNutritionUnnamed => '이름 없음';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty => '아직 약이나 보충제가 없습니다. 첫 항목을 추가하여 시작하세요.';

  @override
  String get healthMedsAddItem => '약 / 보충제 추가';

  @override
  String get healthMedsNewItem => '새 항목';

  @override
  String get healthMedsEditItem => '항목 수정';

  @override
  String get healthMedsName => '이름';

  @override
  String get healthMedsTypeMedication => '약';

  @override
  String get healthMedsTypeSupplement => '보충제';

  @override
  String get healthMedsDose => '복용량';

  @override
  String get healthMedsFrequencyDaily => '매일';

  @override
  String get healthMedsFrequencyWeekly => '매주';

  @override
  String get healthMedsNotes => '메모';

  @override
  String get healthMedsActive => '활성';

  @override
  String get healthMedsCancel => '취소';

  @override
  String get healthMedsSave => '저장';

  @override
  String get healthMedsUnnamed => '이름 없음';

  @override
  String get healthRoutineEmpty => '아직 루틴이 없습니다. 첫 루틴을 추가하여 시작하세요.';

  @override
  String get healthRoutineAddRoutine => '루틴 추가';

  @override
  String get healthRoutineNewRoutine => '새 루틴';

  @override
  String get healthRoutineEditRoutine => '루틴 수정';

  @override
  String get healthRoutineName => '루틴 이름';

  @override
  String get healthRoutineTypeDaily => '매일';

  @override
  String get healthRoutineTypeWeekly => '매주';

  @override
  String get healthRoutineCategoryHealth => '건강';

  @override
  String get healthRoutineCategoryMindset => '마음가짐';

  @override
  String get healthRoutineCategoryMobility => '가동성';

  @override
  String get healthRoutineCategoryRecovery => '회복';

  @override
  String get healthRoutineNotes => '메모';

  @override
  String get healthRoutineReminder => '알림';

  @override
  String get healthRoutineActive => '활성';

  @override
  String get healthRoutineCancel => '취소';

  @override
  String get healthRoutineSave => '저장';

  @override
  String get healthRoutineUnnamed => '이름 없음';

  @override
  String get healthRecoveryScreenTitle => '회복 센터';

  @override
  String get healthRecoveryLogTooltip => '수면 데이터 기록';

  @override
  String get healthRecoveryAasmDisclaimer =>
      '수면 점수는 AASM 권고를 바탕으로 합니다. HRV와 안정 시 심박수에는 보편적인 기준값 대신 개인 기준선 추이를 사용합니다.';

  @override
  String get healthRecoveryEmpty =>
      '아직 회복 데이터가 없습니다. 수면, HRV 또는 심박수 데이터를 기록하여 회복 분석을 확인하세요.';

  @override
  String get healthRecoveryEmptyCta => '수면 데이터 기록';

  @override
  String get healthRecoverySleepError => '수면 데이터를 불러오는 중 오류가 발생했습니다';

  @override
  String get healthRecoverySleepDurationTitle => '수면 시간';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7일 평균: $hours시간';
  }

  @override
  String get healthRecoveryMeetsAasm => 'AASM 기준 충족';

  @override
  String get healthRecoveryBelowAasm => 'AASM 기준 미달(7시간 이상)';

  @override
  String get healthRecoverySleepDebtTitle => '수면 부채(7일)';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'AASM 목표보다 $hours시간 부족';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV(RMSSD) 기준선';

  @override
  String get healthRecoveryHrvNote => '개인 21일 기준선입니다. 보편적인 기준값은 적용하지 않습니다.';

  @override
  String get healthRecoveryRhrTitle => '안정 시 심박수 기준선';

  @override
  String get healthRecoveryRhrNote =>
      '안정 시 심박수가 개인 기준선보다 높으면 회복이 충분하지 않을 수 있습니다.';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return '현재: $value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return '기준선: $value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => '준비도 점수';

  @override
  String get healthStressScreenTitle => '스트레스 및 마음';

  @override
  String get healthStressLogTooltip => '스트레스 데이터 기록';

  @override
  String get healthStressPss10Title => 'PSS-10 지각된 스트레스 설문';

  @override
  String healthStressPss10LatestScore(int score) {
    return '최근 점수: $score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return '완료일: $date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10은 스스로 보고한 지각된 스트레스를 측정합니다. 진단이나 점수 기준값을 제공하지 않습니다.';

  @override
  String get healthStressDailyLogTitle => '일일 스트레스 기록';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '이번 주: 기록 $_temp0개, $average';
  }

  @override
  String get healthStressDailyHint => '간단한 일일 입력(0-10). PSS-10이 없을 때 사용됩니다.';

  @override
  String get healthStressLogToday => '오늘의 스트레스 기록';

  @override
  String get healthStressBreathworkTitle => '호흡 훈련 및 명상';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '이번 주 $_temp0회';
  }

  @override
  String get healthStressBreathworkNote => '행동 보정: 스트레스 점수에 최대 +5 추가(상한)';

  @override
  String get healthStressMoodTitle => '기분 및 인지';

  @override
  String get healthStressMoodEmpty => '이 기간에는 기분 기록이 없습니다. 오늘 화면에서 기분을 기록하세요.';

  @override
  String get healthStressMoodSummaryTitle => '기분 요약';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '이 기간의 기분 기록 $_temp0개';
  }

  @override
  String get healthStressCorrelationTitle => '상관관계 분석';

  @override
  String get healthStressCorrelationEmpty =>
      '데이터가 충분히 쌓이면 스트레스, 수면, HRV 사이의 상관관계가 여기에 표시됩니다.';

  @override
  String get healthStressCorrelationNote =>
      '상관관계는 인과관계를 뜻하지 않습니다. 관찰된 패턴일 뿐입니다.';

  @override
  String get healthPss10ResultDisclaimer =>
      '이 점수는 지난 한 달 동안 느낀 스트레스를 반영하며, 임상 진단이 아닙니다. 심한 스트레스를 겪고 있다면 의료 전문가와 상담을 고려하세요.';

  @override
  String get healthPss10Reference =>
      '참고: Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => '전혀 없음';

  @override
  String get healthPss10OptionAlmostNever => '거의 없음';

  @override
  String get healthPss10OptionSometimes => '가끔';

  @override
  String get healthPss10OptionFairlyOften => '꽤 자주';

  @override
  String get healthPss10OptionVeryOften => '매우 자주';

  @override
  String get healthPss10Question1 =>
      '지난 한 달 동안, 예상치 못한 일이 생겨 속상했던 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question2 =>
      '지난 한 달 동안, 삶의 중요한 일을 통제할 수 없다고 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question3 =>
      '지난 한 달 동안, 긴장하거나 스트레스를 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question4 =>
      '지난 한 달 동안, 개인적인 문제를 해결할 능력에 자신감을 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question5 =>
      '지난 한 달 동안, 일이 뜻대로 풀린다고 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question6 =>
      '지난 한 달 동안, 해야 할 모든 일을 감당할 수 없다고 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question7 =>
      '지난 한 달 동안, 일상에서 짜증 나는 일을 잘 다스릴 수 있었던 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question8 =>
      '지난 한 달 동안, 상황을 잘 이끌어 가고 있다고 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question9 =>
      '지난 한 달 동안, 통제할 수 없는 일 때문에 화가 난 적이 얼마나 자주 있었나요?';

  @override
  String get healthPss10Question10 =>
      '지난 한 달 동안, 어려움이 너무 많이 쌓여 극복할 수 없다고 느낀 적이 얼마나 자주 있었나요?';

  @override
  String get healthTimelinePreventiveTitle => '예방 검진';

  @override
  String get healthTimelineDueOverdue => '예정일 도래 / 지남';

  @override
  String get healthTimelineUpcoming => '예정';

  @override
  String get healthTimelineHistory => '기록';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      '일반적인 건강 관심을 위한 알림입니다. 개인별 권고는 담당 의료진과 상담하세요.';

  @override
  String get healthAnalyticsCorrelationTitle => '상관관계 행렬';

  @override
  String get healthAnalyticsNeedsMoreData => '분석하려면 최소 몇 주간의 데이터가 필요합니다';

  @override
  String get healthAnalyticsPerformanceTitle => '성과 분석';

  @override
  String get healthAnalyticsNoPerformanceIssues => '감지된 성과 문제가 없습니다';

  @override
  String get healthAnalyticsDeficiencyTitle => '결핍 감지';

  @override
  String get healthAnalyticsNoDeficiencies => '감지된 결핍이 없습니다';

  @override
  String get healthAnalyticsInjuryTitle => '부상 예측';

  @override
  String get healthAnalyticsLoadError => '데이터를 불러오지 못했습니다';

  @override
  String get healthFitnessLoadError => '데이터를 불러오지 못했습니다';

  @override
  String get educationAnalyticsEmpty =>
      '아직 학습 활동이 없습니다. 과목을 추가하고 학습 세션을 기록하면 여기에 분석이 표시됩니다.';

  @override
  String get educationAnalyticsNoSubjects => '이 기간에는 학습 기록이 없습니다.';

  @override
  String get educationAnalyticsError => '분석을 불러오지 못했습니다.';

  @override
  String get educationAnalyticsUnitHours => '시간';

  @override
  String get educationAnalyticsUnitDays => '일';

  @override
  String get trackersTitle => '측정';

  @override
  String get trackersAddTooltip => '측정 추가';

  @override
  String get trackersSegmentActive => '사용 중';

  @override
  String get trackersSegmentArchived => '보관됨';

  @override
  String get trackersEmptyActive => '아직 측정이 없습니다.';

  @override
  String get trackersEmptyArchived => '보관된 측정이 없습니다.';

  @override
  String get trackersMenuEdit => '수정';

  @override
  String get trackersMenuPin => '고정';

  @override
  String get trackersMenuUnpin => '고정 해제';

  @override
  String get trackersMenuMoveUp => '고정 항목 위로 이동';

  @override
  String get trackersMenuMoveDown => '고정 항목 아래로 이동';

  @override
  String get trackersMenuArchive => '보관';

  @override
  String get trackersMenuUnarchive => '보관 해제';

  @override
  String get trackersMaxPinned => '최대 6개 고정 가능';

  @override
  String get trackersInvalidTarget => '잘못된 목표값';

  @override
  String get trackersSheetNewTitle => '새 측정';

  @override
  String get trackersSheetEditTitle => '측정 수정';

  @override
  String get trackersFieldTitle => '제목';

  @override
  String get trackersFieldValueType => '값 유형';

  @override
  String get trackersFieldUnit => '단위(선택 사항)';

  @override
  String get trackersFieldEnableTarget => '목표 사용';

  @override
  String get trackersFieldTargetValue => '목표값';

  @override
  String get trackersFieldTargetDirection => '목표 방향';

  @override
  String get trackersFieldAggregation => '집계 방식';

  @override
  String get trackersFieldScaleMin => '척도 최솟값';

  @override
  String get trackersFieldScaleMax => '척도 최댓값';

  @override
  String get trackersFieldIcon => '아이콘';

  @override
  String get trackersFieldColor => '색상';

  @override
  String get trackersDirectionAtLeast => '이상';

  @override
  String get trackersDirectionAtMost => '이하';

  @override
  String get trackersDirectionExact => '정확히';

  @override
  String get trackersAggregationSum => '합계';

  @override
  String get trackersAggregationAverage => '평균';

  @override
  String get trackersAggregationLast => '마지막 값';

  @override
  String get trackersButtonCancel => '취소';

  @override
  String get trackersButtonSave => '저장';

  @override
  String get trackersTypeBoolean => '예/아니요';

  @override
  String get trackersTypeText => '텍스트';

  @override
  String get trackersTypeScale => '척도';

  @override
  String get trackersTypeNumeric => '숫자';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return '숫자($unit)';
  }

  @override
  String get trackersIconFitness => '체력';

  @override
  String get trackersIconFood => '음식';

  @override
  String get trackersIconMoney => '돈';

  @override
  String get trackersIconRead => '독서';

  @override
  String get trackersIconMood => '기분';

  @override
  String get trackersIconWater => '물';

  @override
  String get trackersIconSleep => '수면';

  @override
  String get trackersIconCheck => '체크';

  @override
  String get trackersIconStar => '별';

  @override
  String get trackersColorDefault => '기본값';

  @override
  String get trackersColorBlue => '파랑';

  @override
  String get trackersColorGreen => '초록';

  @override
  String get trackersColorOrange => '주황';

  @override
  String get trackersColorPurple => '보라';

  @override
  String get trackersColorPink => '분홍';

  @override
  String get trackersColorRed => '빨강';

  @override
  String get trackersColorTeal => '청록';

  @override
  String get trackerDetailDeletedEntriesTitle => '삭제된 기록';

  @override
  String get trackerDetailDeletedEntriesEmpty => '복원할 삭제 기록이 없습니다.';

  @override
  String get trackerDetailRestoreEntry => '복원';

  @override
  String get trackerDetailRestoreExplanation =>
      '복원하면 동일한 값, 날짜 및 메모가 이 측정에 다시 추가됩니다.';

  @override
  String get trackerDetailTitle => '측정';

  @override
  String get trackerDetailNotFound => '측정을 찾지 못했습니다';

  @override
  String get trackerDetailAddEntryTooltip => '기록 추가';

  @override
  String get trackerDetailEmptyEntries => '아직 기록이 없습니다.';

  @override
  String get trackerDetailMenuEdit => '수정';

  @override
  String get trackerDetailMenuDelete => '삭제';

  @override
  String get trackerDetailDeleteDialogTitle => '기록을 삭제할까요?';

  @override
  String get trackerDetailDeleteDialogBody => '이 측정에서 해당 기록이 삭제됩니다.';

  @override
  String get trackerDetailButtonCancel => '취소';

  @override
  String get trackerDetailButtonDelete => '삭제';

  @override
  String get trackerDetailButtonSave => '저장';

  @override
  String get trackerDetailEntrySheetNewTitle => '새 기록';

  @override
  String get trackerDetailEntrySheetEditTitle => '기록 수정';

  @override
  String get trackerDetailPickDate => '날짜 선택';

  @override
  String get trackerDetailPickTime => '시간 선택';

  @override
  String get trackerDetailEntryDone => '완료';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return '값($unit)';
  }

  @override
  String get trackerDetailEntryFieldText => '텍스트';

  @override
  String get trackerDetailEntryFieldValue => '값';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return '값($unit)';
  }

  @override
  String get trackerDetailEntryFieldNote => '메모(선택 사항)';

  @override
  String get trackerDetailValueDone => '완료';

  @override
  String get trackerDetailValueNotDone => '미완료';

  @override
  String get trackerDetailValueText => '텍스트';

  @override
  String get trackerDetailTypeBoolean => '예/아니요';

  @override
  String get trackerDetailTypeText => '텍스트';

  @override
  String get trackerDetailTypeScale => '척도';

  @override
  String get trackerDetailTypeNumeric => '숫자';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return '숫자($unit)';
  }

  @override
  String get archiveTitle => '보관 센터';

  @override
  String get archiveActionCancel => '취소';

  @override
  String get archiveActionSelect => '선택';

  @override
  String get archiveSearchLabel => '보관된 카테고리 검색';

  @override
  String get archiveEmptyTitle => '보관된 카테고리가 없습니다';

  @override
  String get archiveEmptyMessage => '보관된 카테고리가 여기에 표시됩니다.';

  @override
  String archiveArchivedOn(String date) {
    return '보관일: $date';
  }

  @override
  String get archiveMenuUnarchive => '보관 해제';

  @override
  String get archiveMenuDeletePermanently => '영구 삭제';

  @override
  String archiveSelectedCount(int count) {
    return '선택됨: $count';
  }

  @override
  String get archiveBulkDelete => '삭제';

  @override
  String archiveBulkUnarchive(int count) {
    return '보관 해제($count)';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '‘$title’의 보관을 해제할까요?';
  }

  @override
  String get archiveUnarchiveManyTitle => '선택한 카테고리의 보관을 해제할까요?';

  @override
  String get archiveDialogCancel => '취소';

  @override
  String get archiveDialogUnarchive => '보관 해제';

  @override
  String get archiveDialogDeletePermanently => '영구 삭제';

  @override
  String archiveDeleteOneTitle(String title) {
    return '‘$title’을(를) 영구적으로 삭제할까요?';
  }

  @override
  String get archiveDeleteOneBody =>
      '이 작업은 되돌릴 수 없습니다. 이 측정과 해당 기록 및 계획이 삭제됩니다. 클라우드 삭제에는 연결이 필요하며 확인될 때까지 대기 상태로 남습니다.';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '카테고리 $_temp0개를 영구적으로 삭제할까요?';
  }

  @override
  String get archiveDeleteManyBody =>
      '이 작업은 되돌릴 수 없습니다. 선택한 측정과 해당 기록 및 계획이 삭제됩니다. 클라우드 삭제에는 연결이 필요하며 확인될 때까지 대기 상태로 남습니다.';

  @override
  String get archiveRemotePending =>
      '클라우드 삭제가 아직 확인되지 않았습니다. 인터넷에 연결하고 다시 시도하세요.';

  @override
  String get archiveDeletedLocally => '이 기기에서 삭제되었습니다. 클라우드 삭제는 대기 중입니다.';

  @override
  String get archiveRemoteConfirmed => '클라우드 삭제가 확인되었습니다.';

  @override
  String get archiveSelectionChanged => '보관함이 변경되었습니다. 선택 항목을 확인하고 다시 시도하세요.';

  @override
  String get archiveSnackRestored => '복원됨';

  @override
  String get archiveSnackDeleted => '영구 삭제됨';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '카테고리 $_temp0개를 영구적으로 삭제했습니다';
  }

  @override
  String get archiveDateToday => '오늘';

  @override
  String get archiveDateYesterday => '어제';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0일 전';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$year년 $month월 $day일';
  }

  @override
  String get exportTitle => '내보내기';

  @override
  String get exportSectionFormat => '형식';

  @override
  String get exportSectionCategory => '카테고리';

  @override
  String get exportSectionDateRange => '날짜 범위';

  @override
  String get exportSectionPreview => '미리보기';

  @override
  String get exportAllCategories => '모든 카테고리';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title(보관됨)';
  }

  @override
  String get exportFieldCategory => '카테고리';

  @override
  String get exportIncludeArchived => '보관된 카테고리 포함';

  @override
  String get exportRangeCustom => '사용자 지정';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '내보낼 기록: $_temp0개';
  }

  @override
  String exportPreviewSkipped(int count) {
    return '잘못되어 건너뛴 항목: $count개';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return '범위: $start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return '카테고리: $label';
  }

  @override
  String get exportButtonExport => '파일로 내보내기';

  @override
  String get exportButtonExporting => '내보내는 중...';

  @override
  String get exportLastPathTitle => '최근 내보내기 경로';

  @override
  String get exportCopyPath => '경로 복사';

  @override
  String get exportSnackPathCopied => '경로를 복사했습니다';

  @override
  String get exportErrorTitle => '내보내기 실패';

  @override
  String get exportSnackFailed => '내보내기 실패';

  @override
  String get exportSnackDone => '내보냄';

  @override
  String get searchTitle => '검색';

  @override
  String searchTabEntries(int count) {
    return '기록($count)';
  }

  @override
  String searchTabCategories(int count) {
    return '카테고리($count)';
  }

  @override
  String get searchLoadingTitle => '불러오는 중';

  @override
  String get searchLoadingMessage => '검색 준비 중…';

  @override
  String get searchTypeToSearchTitle => '검색어를 입력하세요';

  @override
  String get searchEntriesHint => '메모, 값 또는 카테고리로 기록을 검색하세요.';

  @override
  String get searchCategoriesHint => '제목으로 카테고리를 검색하세요.';

  @override
  String get searchNoResultsTitle => '결과 없음';

  @override
  String get searchNoResultsMessage => '다른 검색어로 시도하세요.';

  @override
  String get searchAreasOffNote => '꺼져 있는 기억 카테고리의 기록은 검색되지 않아요.';

  @override
  String get searchAreasOffOpen => '기억 설정 열기';

  @override
  String searchShowingLatest(int count) {
    return '최근 $count개 표시 중(더 보려면 검색을 좁히세요)';
  }

  @override
  String get searchFieldLabel => '검색';

  @override
  String get searchFilterAll => '전체';

  @override
  String get searchFilterCustom => '사용자 지정';

  @override
  String get searchIncludeArchived => '보관된 항목 포함';

  @override
  String get searchFieldCategory => '카테고리';

  @override
  String get searchAllCategories => '모든 카테고리';

  @override
  String get searchCategoryArchived => '보관됨';

  @override
  String get searchCategoryActive => '사용 중';

  @override
  String get searchErrorTitle => '검색을 불러오지 못했습니다';

  @override
  String get healthLogsTitle => '앱 상태 로그';

  @override
  String get healthLogsLoadingTitle => '로그 불러오는 중';

  @override
  String get healthLogsLoadingMessage => '최근 앱 상태 로그를 가져오는 중...';

  @override
  String get healthLogsErrorTitle => '로그를 불러오지 못했습니다';

  @override
  String get healthLogsRetry => '다시 시도';

  @override
  String get healthLogsFilterAll => '전체';

  @override
  String get healthLogsFilterError => '오류';

  @override
  String get healthLogsFilterWarn => '경고';

  @override
  String get healthLogsFilterInfo => '정보';

  @override
  String get healthLogsCopy => '복사';

  @override
  String get healthLogsExport => '내보내기';

  @override
  String get healthLogsClear => '지우기';

  @override
  String healthLogsShowingLatest(int count) {
    return '최근 $count개 표시 중';
  }

  @override
  String get healthLogsEmptyTitle => '아직 로그가 없습니다';

  @override
  String get healthLogsEmptyMessage => '앱 상태 로그가 여기에 표시됩니다.';

  @override
  String get healthLogsEmptyFilterTitle => '이 필터에 해당하는 로그가 없습니다';

  @override
  String get healthLogsEmptyFilterMessage => '다른 필터를 사용해 보세요.';

  @override
  String get healthLogsSnackCopied => '복사됨';

  @override
  String get healthLogsExportUnsupported => '내보내기는 아직 지원되지 않습니다';

  @override
  String healthLogsExportedTo(String path) {
    return '내보낸 위치: $path';
  }

  @override
  String get healthLogsExportFailed => '내보내기 실패';

  @override
  String get healthLogsClearDialogTitle => '모든 앱 상태 로그를 지울까요?';

  @override
  String get healthLogsClearDialogBody => '모든 로그가 영구적으로 삭제됩니다.';

  @override
  String get healthLogsDialogCancel => '취소';

  @override
  String get healthLogsDialogClear => '지우기';

  @override
  String get healthLogsSnackCleared => '로그를 지웠습니다';

  @override
  String get calendarTitle => '보관함';

  @override
  String get calendarEmptyDay => '이 날짜에는 기록이 없습니다.';

  @override
  String get calendarUnknownLabel => '알 수 없음';

  @override
  String calendarKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return '월간 • $year-$month';
  }

  @override
  String get monthlyPrevTooltip => '이전';

  @override
  String get monthlyNextTooltip => '다음';

  @override
  String monthlyBestStreak(int count) {
    return '최장 연속 기록: $count';
  }

  @override
  String get monthlyWeekdayMon => '월';

  @override
  String get monthlyWeekdayTue => '화';

  @override
  String get monthlyWeekdayWed => '수';

  @override
  String get monthlyWeekdayThu => '목';

  @override
  String get monthlyWeekdayFri => '금';

  @override
  String get monthlyWeekdaySat => '토';

  @override
  String get monthlyWeekdaySun => '일';

  @override
  String monthlyDayDone(int done, int total) {
    return '완료: $done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '지표 $_temp0개';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0시간';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0주';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '주 $_temp0일';
  }

  @override
  String get templatesMetaFastCycle => '빠른 주기';

  @override
  String get templatesMetaSustainable => '지속 가능';

  @override
  String get templatesMetaLowCarbGrams => '탄수화물 100 g 미만';

  @override
  String get templatesMetaMinuteRange => '45-60분';

  @override
  String get templatesMetaDaily => '매일';

  @override
  String get templatesDomainBloodwork => '혈액';

  @override
  String get templatesDomainBreathing => '호흡';

  @override
  String get templatesDomainRoutine => '루틴';

  @override
  String get templatesDomainDiet => '식단';

  @override
  String get templatesDomainWorkout => '운동';

  @override
  String get templatesDomainSleep => '수면';

  @override
  String get templatesBreathingBoxTitle => '박스 호흡';

  @override
  String get templatesBreathingBoxTagline => '균형과 집중';

  @override
  String get templatesBreathing478Title => '4-7-8 기법';

  @override
  String get templatesBreathing478Tagline => '잠들기 전 마음 안정';

  @override
  String get templatesBreathingCoherentTitle => '코히어런트 호흡';

  @override
  String get templatesBreathingCoherentTagline => '심박 변이도';

  @override
  String get templatesBreathingTriangleTitle => '삼각 호흡';

  @override
  String get templatesBreathingTriangleTagline => '간단한 시작';

  @override
  String get templatesBreathingExtendedTitle => '날숨 늘리기';

  @override
  String get templatesBreathingExtendedTagline => '부교감신경 활성화';

  @override
  String get templatesBreathingWimHofTitle => '윔 호프';

  @override
  String get templatesBreathingWimHofTagline => '에너지와 회복 탄력성';

  @override
  String get templatesRoutineMorningTitle => '아침 루틴';

  @override
  String get templatesRoutineMorningTagline => '이상적인 하루의 시작';

  @override
  String get templatesRoutineEveningTitle => '저녁 루틴';

  @override
  String get templatesRoutineEveningTagline => '휴식과 준비';

  @override
  String get templatesRoutineDeepWorkTitle => '깊은 집중 시간';

  @override
  String get templatesRoutineDeepWorkTagline => '90분 집중 세션';

  @override
  String get templatesDietMediterraneanTitle => '지중해식 식단';

  @override
  String get templatesDietMediterraneanTagline => '장기적으로 균형 있게';

  @override
  String get templatesDietLowCarbTitle => '저탄수화물';

  @override
  String get templatesDietLowCarbTagline => '혈당 관리';

  @override
  String get templatesDietFasting168Title => '16/8 간헐적 단식';

  @override
  String get templatesDietFasting168Tagline => '대사 유연성';

  @override
  String get templatesWorkoutPplTitle => '밀기 / 당기기 / 하체';

  @override
  String get templatesWorkoutPplTagline => '기본 근비대 훈련';

  @override
  String get templatesWorkoutFullBodyTitle => '전신 운동';

  @override
  String get templatesWorkoutFullBodyTagline => '입문 수준';

  @override
  String get templatesWorkoutZone2Title => '존 2 유산소 운동';

  @override
  String get templatesWorkoutZone2Tagline => '미토콘드리아 역량';

  @override
  String get templatesSleepHygieneTitle => '수면 위생 관리';

  @override
  String get templatesSleepHygieneTagline => '일주기 리듬 재정비';

  @override
  String get templatesSleepBlueLightTitle => '블루라이트 줄이기';

  @override
  String get templatesSleepBlueLightTagline => '멜라토닌 보호';

  @override
  String get todayMoodTrendEmpty => '아직 기분 기록이 없습니다. 오늘부터 기록해 보세요.';

  @override
  String get todayMoodSaveError => '저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get todayMoodEmotionHappy => '행복함';

  @override
  String get todayMoodEmotionPeaceful => '평온함';

  @override
  String get todayMoodEmotionMotivated => '의욕적';

  @override
  String get todayMoodEmotionWorried => '걱정됨';

  @override
  String get todayMoodEmotionStressed => '스트레스 받음';

  @override
  String get todayMoodEmotionTired => '피곤함';

  @override
  String get todayMoodEmotionSad => '슬픔';

  @override
  String get todayMoodEmotionAngry => '화남';

  @override
  String get todayMoodEmotionFocused => '집중됨';

  @override
  String get todayMoodEmotionJoyful => '즐거움';

  @override
  String get todayMoodEmotionGrateful => '감사함';

  @override
  String get todayMoodEmotionAnxious => '불안함';

  @override
  String get todayMoodTriggerWork => '일';

  @override
  String get todayMoodTriggerFamily => '가족';

  @override
  String get todayMoodTriggerHealth => '건강';

  @override
  String get todayMoodTriggerMoney => '돈';

  @override
  String get todayMoodTriggerRelationship => '관계';

  @override
  String get todayMoodTriggerSleep => '수면';

  @override
  String get todayMoodTriggerOther => '기타';

  @override
  String get lifeMeditationOutlineNote =>
      '프로그램 개요입니다. 위의 단계를 자신의 속도에 맞춰 진행하세요.';

  @override
  String get financePortfolioEmptyTitle => '아직 자산을 추가하지 않았습니다.';

  @override
  String get financePortfolioEmptyBody =>
      '보유 자산의 현재 가치를 입력하면 여기에 순자산과 자산 배분이 표시됩니다.';

  @override
  String get financePortfolioAddAssetButton => '자산 추가';

  @override
  String get financePortfolioFormAddTitle => '자산 추가';

  @override
  String get financePortfolioFormEditTitle => '자산 수정';

  @override
  String get financePortfolioFieldName => '자산 이름';

  @override
  String get financePortfolioFieldType => '종류(예: 현금, 금, 펀드)';

  @override
  String get financePortfolioFieldValue => '현재 가치';

  @override
  String get financeFormSaveButton => '저장';

  @override
  String get financeFormDeleteButton => '삭제';

  @override
  String get financeAssetTypeOther => '기타';

  @override
  String get financeBudgetEmptyTitle => '아직 예산을 추가하지 않았습니다.';

  @override
  String get financeBudgetEmptyBody =>
      '카테고리별 월 한도를 설정하세요. 지출은 실제 거래를 바탕으로 자동 계산됩니다.';

  @override
  String get financeBudgetAddButton => '예산 추가';

  @override
  String financeBudgetOfTotal(String total) {
    return '/ 예산 $total';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent% 사용';
  }

  @override
  String get financeBudgetFormAddTitle => '예산 추가';

  @override
  String get financeBudgetFormEditTitle => '예산 수정';

  @override
  String get financeBudgetFieldCategory => '카테고리';

  @override
  String get financeBudgetFieldLimit => '월 한도';

  @override
  String get financeGoalsEmptyTitle => '아직 목표를 추가하지 않았습니다.';

  @override
  String get financeGoalsEmptyBody => '저축 목표를 설정하면 진행 상황과 예상 완료 시점을 추적합니다.';

  @override
  String get financeGoalsAddButton => '목표 추가';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '진행 중인 목표 $_temp0개 · 평균';
  }

  @override
  String get financeGoalsEtaCompleted => '완료함';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '약 $_temp0개월 · 월 $amount';
  }

  @override
  String get financeGoalsEtaNoContribution => '월 납입액 미설정';

  @override
  String get financeGoalsFormAddTitle => '목표 추가';

  @override
  String get financeGoalsFormEditTitle => '목표 수정';

  @override
  String get financeGoalsFieldName => '목표 이름';

  @override
  String get financeGoalsFieldTarget => '목표 금액';

  @override
  String get financeGoalsFieldCurrent => '현재 금액';

  @override
  String get financeGoalsFieldMonthly => '월 납입액';

  @override
  String get financeSubsEmptyTitle => '아직 구독을 추가하지 않았습니다.';

  @override
  String get financeSubsEmptyBody => '이용 중인 구독을 추가하여 한곳에서 월 총비용을 확인하세요.';

  @override
  String get financeSubsAddSubscriptionButton => '구독 추가';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '이용 중인 구독 $_temp0개';
  }

  @override
  String get financeSubsPerMonth => '/ 월';

  @override
  String get financeSubsPerYear => '/ 년';

  @override
  String get financeSubsFormAddTitle => '구독 추가';

  @override
  String get financeSubsFormEditTitle => '구독 수정';

  @override
  String get financeSubsFieldName => '이름';

  @override
  String get financeSubsFieldAmount => '금액';

  @override
  String get financeSubsFieldCategory => '카테고리(예: 여가)';

  @override
  String get financeSubsPeriodMonthly => '월간';

  @override
  String get financeSubsPeriodYearly => '연간';

  @override
  String get diagnosticsTopBarLabel => '설정 · 진단 정보';

  @override
  String get diagnosticsTitle => '진단 정보';

  @override
  String get diagnosticsIntro => '문제 해결에 사용되는 기술 정보와 최근 로그가 포함된 파일입니다.';

  @override
  String get diagnosticsGenerating => '생성 중...';

  @override
  String get diagnosticsGenerateExport => '생성 및 내보내기';

  @override
  String get diagnosticsExportFailed => '내보내기 실패';

  @override
  String get diagnosticsExportSuccess => '진단 정보를 내보냈습니다';

  @override
  String get diagnosticsLastGenerated => '최근 생성';

  @override
  String get diagnosticsCopyPath => '경로 복사';

  @override
  String get diagnosticsPathCopied => '경로를 복사했습니다';

  @override
  String get aiJournalTitle => '빠른 입력';

  @override
  String get aiJournalInstruction => '오늘 한 일을 이야기하면 대신 기록해 드릴게요.';

  @override
  String get aiJournalHint => '예: ‘45분 운동, 치킨 샐러드 약 500칼로리, 물 2L, 수학 공부 30분’';

  @override
  String get aiJournalSubmitButton => '분석 및 기록';

  @override
  String get aiJournalStatusAnalyzing => '분석 중…';

  @override
  String get aiJournalStatusApplying => '적용 중…';

  @override
  String get aiJournalStatusCancelled => '취소되었습니다.';

  @override
  String get aiJournalNothingApplied =>
      '아무것도 저장하지 못했습니다. 입력한 텍스트는 그대로 있습니다. 다시 시도하거나 직접 기록하세요.';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '작업 $_temp0개를 적용했습니다';
  }

  @override
  String get aiJournalCloudDisabled =>
      'AI가 켜져 있지 않습니다. 텍스트는 유지되며 수동 입력을 계속 사용할 수 있습니다.';

  @override
  String get healthNoTrainingYet => '아직 훈련 기록이 없습니다. 추가 버튼으로 첫 세션을 기록하세요.';

  @override
  String get healthNoBodyDataYet => '아직 체성분 데이터가 없습니다.';

  @override
  String get healthNoNutritionYet => '아직 영양 기록이 없습니다. 추가 버튼으로 첫 식사를 기록하세요.';

  @override
  String get healthNoMealsLogged => '오늘 식사 기록이 없습니다.';

  @override
  String get healthBiologyTopBarLabel => '건강 · 생물학';

  @override
  String get healthNoVitalsYet => '아직 활력 징후 측정값이 없습니다. 추가 버튼으로 첫 측정값을 기록하세요.';

  @override
  String get healthNoBloodPanelYet => '아직 혈액 검사 묶음 기록이 없습니다.';

  @override
  String get healthNoNutrientPanelYet => '아직 영양소 검사 묶음 기록이 없습니다.';

  @override
  String get healthSupplementStackTitle => '오늘의 보충제';

  @override
  String get archivedCatsTitle => '보관된 카테고리';

  @override
  String get archivedCatsEmptyTitle => '보관된 항목이 없습니다';

  @override
  String get archivedCatsEmptyMessage => '카테고리를 보관하면 여기에 표시됩니다.';

  @override
  String get archivedCatsErrorTitle => '보관된 카테고리를 불러오지 못했습니다';

  @override
  String get archivedCatsErrorMessage => '다시 시도하세요.';

  @override
  String archivedCatsUnitLabel(String unit) {
    return '단위: $unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => '보관 해제';

  @override
  String get archivedCatsUnarchivedSnack => '카테고리 보관을 해제했습니다';

  @override
  String get archivedCatsActionFailedSnack => '작업에 실패했습니다';

  @override
  String get archivedCatsTypeBoolean => '예/아니요';

  @override
  String get archivedCatsTypeText => '텍스트';

  @override
  String get archivedCatsTypeScale => '척도';

  @override
  String get archivedCatsTypeNumeric => '숫자';

  @override
  String get sysRecoverySecurityWarning => '보안 경고';

  @override
  String get sysRecoveryDbFailed => '데이터베이스를 열지 못했습니다.';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      '현재 데이터 보안 키에 접근할 수 없습니다. 보안 저장소를 사용할 수 있을 때 다시 시도하거나 지원팀에 문의하세요. 로컬 데이터를 초기화해도 키 접근은 복구되지 않습니다.';

  @override
  String get sysRecoveryTemporaryFault =>
      '데이터는 아직 이 휴대전화에 있습니다. 저장 공간을 확보하거나 잠시 기다린 후 다시 시도하세요. 문제가 계속되면 지원팀에 문의하세요.';

  @override
  String get sysRecoveryResetUnfinished =>
      '초기화가 끝나지 않았습니다. 일부 데이터가 이미 삭제되었을 수 있습니다. 계속하면 나머지도 삭제됩니다.';

  @override
  String get sysRecoveryFaultPersists =>
      '앱을 여러 번 시작했지만 데이터를 열 수 없었습니다. 데이터는 아직 이 휴대전화에 있습니다. 먼저 휴대전화를 다시 시작하고 앱을 업데이트한 후 다시 시도하세요. 그래도 해결되지 않으면 지원팀에 문의하거나 초기화하고 새로 시작하세요.';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return '데이터는 아직 이 휴대전화에 있지만, 휴대전화를 백업하거나 바꿀 때 보안 키가 함께 넘어오지 않았습니다.\n\n이전 휴대전화에서 앱을 업데이트하고 설정의 “$feature”로 전송 파일을 만드세요. 또는 암호화된 컴퓨터 백업으로 이 휴대전화를 다시 설정하세요.\n\n이전 휴대전화가 더 이상 없다면 이 데이터는 열 수 없습니다. 초기화하고 새로 시작할 수 있습니다.';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return '데이터는 아직 이 휴대전화에 있지만, 휴대전화를 백업하거나 바꿀 때 보안 키가 함께 넘어오지 않았습니다.\n\n이전 휴대전화에서 앱을 업데이트하고 설정의 “$feature”로 전송 파일을 만드세요.\n\n이전 휴대전화가 더 이상 없다면 이 데이터는 열 수 없습니다. 초기화하고 새로 시작할 수 있습니다.';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      '초기화하면 이 휴대전화의 데이터가 영구적으로 삭제되며 되돌릴 수 없습니다.';

  @override
  String get sysRecoveryRetry => '다시 시도';

  @override
  String get sysRecoveryResetLocalDestructive => '로컬 데이터 초기화(삭제됨)';

  @override
  String get sysRecoveryResetTitle => '모든 로컬 데이터를 초기화할까요?';

  @override
  String get sysRecoveryResetWarning => '기기의 모든 건강, 재정 및 개인 데이터가 영구적으로 삭제됩니다.';

  @override
  String get sysRecoveryResetIrreversible => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get sysRecoveryCancel => '취소';

  @override
  String get sysRecoveryResetEverything => '모두 초기화';

  @override
  String get sysRecoveryConfirmTitle => '초기화 확인';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return '확인하려면 ‘$token’을(를) 입력하세요:';
  }

  @override
  String get sysRecoveryConfirm => '확인';

  @override
  String get safeRecoveryCriticalError => '심각한 오류';

  @override
  String get safeRecoveryHeadline => '문제가 발생했습니다.';

  @override
  String get safeRecoveryQuote =>
      '‘LifeOS를 안전하게 계속 실행할 수 없습니다. 앱을 다시 시작해 보세요.’';

  @override
  String get safeRecoveryRestart => '앱 다시 시작';

  @override
  String get safeRecoveryResetLocal => '로컬 데이터 초기화';

  @override
  String get safeRecoveryResetDialogTitle => '데이터를 초기화할까요?';

  @override
  String get safeRecoveryResetDialogBody =>
      '모든 로컬 데이터가 삭제됩니다. 이 작업은 되돌릴 수 없습니다.';

  @override
  String get safeRecoveryResetDialogCancel => '취소';

  @override
  String get safeRecoveryResetDialogConfirm => '초기화';

  @override
  String get backFabLabel => '뒤로';

  @override
  String get dosedTagAdd => '추가';

  @override
  String get aiConfirmReviewTitle => 'AI 결과 검토';

  @override
  String get aiConfirmActionsTitle => '작업 확인';

  @override
  String aiConfirmConfidence(int percent) {
    return '신뢰도: $percent%';
  }

  @override
  String get aiConfirmCancel => '취소';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작업 $count개 적용',
      one: '작업 $count개 적용',
      zero: '작업 적용',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty => '아직 진행 중인 목표가 없습니다. 위에서 첫 목표를 만드세요.';

  @override
  String get educationPomodoroFocusTip =>
      '집중 시간을 지키세요. 이번 세션에 가장 어려운 일을 하고, 방해되는 일은 나중으로 미루세요.';

  @override
  String get educationPomodoroFocusLabel => '집중 세션';

  @override
  String get educationPomodoroBreakLabel => '휴식';

  @override
  String get educationPomodoroSessionsEmpty => '오늘 학습 기록이 없습니다.';

  @override
  String get educationPomodoroCourseLabel => '과목';

  @override
  String get educationPomodoroCoursePick => '과목 선택';

  @override
  String get educationPomodoroNoCourses =>
      '집중 시간이 저장되고 분석에 표시되도록 먼저 과목을 추가하세요.';

  @override
  String get educationPomodoroAddCourse => '과목 추가';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '완료한 집중 블록 $count개를 저장하지 못했습니다.',
      one: '완료한 집중 블록 1개를 저장하지 못했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => '오늘 저장됨';

  @override
  String get educationPomodoroStatusDone => '완료';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get stressLevelOptimal => '적정 – 준비됨';

  @override
  String get stressLevelLow => '낮은 스트레스';

  @override
  String get stressLevelModerate => '중간 수준 부하';

  @override
  String get stressLevelHigh => '높은 부담';

  @override
  String get stressLevelOverreached => '과도한 부담';

  @override
  String get stressFactorHrv => 'HRV(RMSSD)';

  @override
  String get stressFactorRestingHr => '안정 시 심박수';

  @override
  String get stressFactorSleepDebt => '수면 부채';

  @override
  String get stressFactorTrainingLoad => '훈련 부하';

  @override
  String get stressFactorNasaTlx => '주관적 평가(NASA-TLX)';

  @override
  String get recoveryLevelReady => '준비됨';

  @override
  String get recoveryLevelModerate => '보통';

  @override
  String get recoveryLevelFatigued => '피로함';

  @override
  String get recoveryLevelRest => '휴식';

  @override
  String get recoveryRecHrvBelowBaseline => 'HRV가 기준선보다 낮습니다. 가벼운 활동을 고려하세요';

  @override
  String get recoveryRecHrvSuppressed => 'HRV가 크게 낮아졌습니다. 휴식을 우선하세요';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return '안정 시 심박수가 $bpm bpm 높아졌습니다';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return '지난밤 수면이 $hours시간뿐입니다';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '수면 부채가 $hours시간 누적되었습니다';
  }

  @override
  String get recoveryRecHighTrainingLoad => '최근 훈련 부하가 높습니다. 회복 상태를 살펴보세요';

  @override
  String get recoveryRecGood => '회복 상태가 좋아 보이며 훈련할 준비가 되었습니다';

  @override
  String get financeTodayNoTransactions => '오늘 거래가 없습니다.';

  @override
  String get categoriesHeading => '카테고리';

  @override
  String get brainMoodSaveFailed => '저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get brainMoodScaleVeryBad => '매우 나쁨';

  @override
  String get brainMoodScaleBad => '나쁨';

  @override
  String get brainMoodScaleOkay => '괜찮음';

  @override
  String get brainMoodScaleGood => '좋음';

  @override
  String get brainMoodScaleVeryGood => '매우 좋음';

  @override
  String get brainEnergyScaleVeryLow => '매우 낮음';

  @override
  String get brainEnergyScaleLow => '낮음';

  @override
  String get brainEnergyScaleMedium => '보통';

  @override
  String get brainEnergyScaleHigh => '높음';

  @override
  String get brainEnergyScaleVeryHigh => '매우 높음';

  @override
  String get brainCycleSaveFailed => '저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get brainCyclePhaseBlurbMenstrual => '주기의 시작입니다. 자신에게 여유를 주세요.';

  @override
  String get brainCyclePhaseBlurbFollicular =>
      '에너지가 높아집니다. 새로운 일을 하기 좋은 시기입니다.';

  @override
  String get brainCyclePhaseBlurbOvulation => '에너지가 가장 높은 시기입니다.';

  @override
  String get brainCyclePhaseBlurbLuteal => '속도를 늦추는 시기입니다. 휴식을 우선하세요.';

  @override
  String get brainCyclePhaseMenstrual => '월경기';

  @override
  String get brainCyclePhaseFollicular => '난포기';

  @override
  String get brainCyclePhaseOvulation => '배란기';

  @override
  String get brainCyclePhaseLuteal => '황체기';

  @override
  String get onboardingRecoAddFailed => '추가하지 못했습니다. 다시 시도하세요.';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 루틴 $_temp0개 + 프로그램 1개 추가';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ 루틴 $_temp0개 추가';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7일 수면 재정비';

  @override
  String get onboardingRecoProgramMorningReset21 => '21일 아침 재정비';

  @override
  String get onboardingRecoProgramHabit66 => '66일 새 습관';

  @override
  String get todayHydrationAddButton => '추가';

  @override
  String get healthInsightSleepDebtTitle => '누적 수면 부채';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return '지난주에 수면 부채 $hours시간이 확인되었습니다. AASM은 하룻밤 7시간 이상을 권장합니다.';
  }

  @override
  String get healthInsightSleepDebtStep1 => '앞으로 며칠 동안 30-60분 더 자는 것을 목표로 하세요';

  @override
  String get healthInsightSleepDebtStep2 => '일정한 수면 시간을 유지하세요';

  @override
  String get healthInsightSleepDebtStep3 => '잠들기 1시간 전에는 화면 사용을 줄이세요';

  @override
  String get healthInsightLoadSpikeTitle => '훈련 부하 급증';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return '주간 훈련 부하가 지난주보다 $percent% 증가했습니다. 부하가 급격히 증가하면 부상 위험이 높아질 수 있습니다.';
  }

  @override
  String get healthInsightLoadSpikeStep1 => '가벼운 운동이나 활동적 회복일을 고려하세요';

  @override
  String get healthInsightLoadSpikeStep2 => '평소와 다른 피로나 관절 불편감이 있는지 살펴보세요';

  @override
  String get healthInsightLoadSpikeStep3 => '훈련 부하를 매주 10-15%씩 점진적으로 높이세요';

  @override
  String get healthInsightStressHighTitle => '높아진 스트레스 감지';

  @override
  String healthInsightStressHighReason(int score) {
    return '스트레스 점수는 $score/100입니다.';
  }

  @override
  String get healthInsightStressHighStep1 => '5분 호흡 운동을 해 보세요';

  @override
  String get healthInsightStressHighStep2 => '가능하면 야외에서 짧게 산책하세요';

  @override
  String get healthInsightStressHighStep3 =>
      '무엇이 스트레스를 유발하는지 알아보기 위해 기록을 고려하세요';

  @override
  String get healthInsightNutritionTitle => '영양 목표에서 벗어남';

  @override
  String healthInsightNutritionReason(int score) {
    return '영양 목표 준수 점수는 $score/100입니다.';
  }

  @override
  String get healthInsightNutritionStep1 => '칼로리와 주요 영양소 목표를 검토하세요';

  @override
  String get healthInsightNutritionStep2 => '앞으로 2-3일의 식사를 미리 계획하세요';

  @override
  String get healthInsightNutritionStep3 => '기록이 어렵다면 우선 단백질 섭취에 집중하세요';

  @override
  String get healthInsightCardioTitle => '심혈관·대사 지표';

  @override
  String get healthInsightCardioReason => '일부 심혈관·대사 지표가 정상 범위를 벗어났습니다.';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return '평균 혈압($systolic/$diastolic mmHg)이 정상 범위를 벗어났습니다.';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'HbA1c 수치($value)가 정상 범위를 벗어났습니다.';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return '평균 혈압($systolic/$diastolic mmHg)과 HbA1c 수치($hba1c)가 정상 범위를 벗어났습니다.';
  }

  @override
  String get healthInsightCardioStep1 => '이 추이에 관해 담당 의료진과 상의하세요';

  @override
  String get healthInsightCardioStep2 => '규칙적인 관찰을 계속하세요';

  @override
  String get healthInsightCardioDisclaimer =>
      '의학적 진단이 아닙니다. 임상적 해석은 의료 전문가와 상담하세요.';

  @override
  String get healthInsightSystemStrainTitleHigh => '높은 전신 부담';

  @override
  String get healthInsightSystemStrainTitleElevated => '전신 부담 증가';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return '종합 부담 점수: $score/100. $factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor => '여러 스트레스 신호가 감지되었습니다.';

  @override
  String get healthInsightSystemStrainStep1 => '오늘 밤 8시간 이상 수면을 우선하세요';

  @override
  String get healthInsightSystemStrainStep2 => '휴식일이나 활동적 회복일을 고려하세요';

  @override
  String get healthInsightSystemStrainStep3 => '카페인과 자극제 섭취를 줄이세요';

  @override
  String get healthInsightAutonomicTitle => '교감신경 활동 증가';

  @override
  String get healthInsightAutonomicStep1 => '심호흡 또는 박스 호흡(4-7-8 패턴)을 연습하세요';

  @override
  String get healthInsightAutonomicStep2 => '일시적으로 고강도 훈련을 줄이세요';

  @override
  String get healthInsightAutonomicStep3 => '자연 속 산책, 명상 등 부교감신경 활성화에 집중하세요';

  @override
  String get healthInsightCardioRiskTitle => '심혈관·대사 위험 증가';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return '위험 점수: $score/100. $factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => '여러 위험 요인이 확인되었습니다.';

  @override
  String get healthInsightCardioRiskStep1 => '위험 요인에 관해 담당 의료진과 상의하세요';

  @override
  String get healthInsightCardioRiskStep2 =>
      '운동, 식단, 스트레스 관리처럼 바꿀 수 있는 요인에 집중하세요';

  @override
  String get healthInsightCrpSpikeTitle => '염증 급증 감지';

  @override
  String get healthInsightCrpSpikeStep1 => '증상을 살펴보고 질병이 있으면 기록하세요';

  @override
  String get healthInsightCrpSpikeStep2 => '충분한 휴식과 회복을 확보하세요';

  @override
  String get healthInsightCrpSpikeStep3 => '2-4주 후 CRP 재검사를 고려하세요';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '검진 $count건 예정',
      one: '검진 1건 예정',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예약 시기가 되었을 수 있는 예방 검진이 $count건 있습니다.',
      one: '예약 시기가 되었을 수 있는 예방 검진이 1건 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 => '건강 타임라인에서 검진 일정을 확인하세요';

  @override
  String get healthInsightScreeningOverdueStep2 => '예정일이 지난 검진은 의료진과 일정을 잡으세요';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      '일반적인 관심을 위한 알림입니다. 실제 검진 일정은 의료진이 결정합니다.';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return '점수: $score/100.';
  }

  @override
  String get healthInsightFitnessLowTitle => '체력 관리가 필요합니다';

  @override
  String get healthInsightFitnessModerateTitle => '체력을 개선할 수 있습니다';

  @override
  String get healthInsightStrengthLowTitle => '근력 관리가 필요합니다';

  @override
  String get healthInsightStrengthModerateTitle => '근력을 개선할 수 있습니다';

  @override
  String get healthInsightSleepLowTitle => '수면 관리가 필요합니다';

  @override
  String get healthInsightSleepModerateTitle => '수면을 개선할 수 있습니다';

  @override
  String get healthInsightNutritionLowTitle => '영양 관리가 필요합니다';

  @override
  String get healthInsightNutritionModerateTitle => '영양을 개선할 수 있습니다';

  @override
  String get healthInsightStressLowTitle => '스트레스 관리가 필요합니다';

  @override
  String get healthInsightStressModerateTitle => '스트레스를 개선할 수 있습니다';

  @override
  String get healthInsightCardiometabolicLowTitle => '심혈관·대사 관리가 필요합니다';

  @override
  String get healthInsightCardiometabolicModerateTitle =>
      '심혈관·대사 상태를 개선할 수 있습니다';

  @override
  String get healthInsightFitnessActionStep1 =>
      '주당 중간 강도 활동 150분 이상을 목표로 하세요(WHO)';

  @override
  String get healthInsightFitnessActionStep2 => '10분 걷기부터 시작해 점차 늘리세요';

  @override
  String get healthInsightStrengthActionStep1 => '주당 근력 운동 2일 이상을 목표로 하세요(WHO)';

  @override
  String get healthInsightStrengthActionStep2 => '주요 근육군을 쓰는 복합 운동에 집중하세요';

  @override
  String get healthInsightSleepActionStep1 => '매일 밤 7시간 이상 수면을 목표로 하세요(AASM)';

  @override
  String get healthInsightSleepActionStep2 => '일정한 수면 시간을 지키세요';

  @override
  String get healthInsightNutritionActionStep1 => '더 잘 관리할 수 있도록 식사를 꾸준히 기록하세요';

  @override
  String get healthInsightNutritionActionStep2 => '우선 단백질 목표를 채우는 데 집중하세요';

  @override
  String get healthInsightStressActionStep1 => '최근 스트레스 기록을 확인하세요';

  @override
  String get healthInsightStressActionStep2 => '매일 5분간 호흡 훈련이나 명상을 해 보세요';

  @override
  String get healthInsightCardiometabolicActionStep1 => '규칙적인 관찰을 계속하세요';

  @override
  String get healthInsightCardiometabolicActionStep2 => '해석은 담당 의료진과 상담하세요';

  @override
  String get screeningAnnualCheckupTitle => '연례 건강 검진';

  @override
  String get screeningAnnualCheckupRationale => '모든 성인에게 매년 권장됩니다.';

  @override
  String get screeningBloodPanelTitle => '연례 혈액 검사';

  @override
  String get screeningBloodPanelRationale => '기준선 추적을 위한 연례 종합 혈액 검사입니다.';

  @override
  String get screeningDentalTitle => '치과 검진';

  @override
  String get screeningDentalRationale => '구강 건강을 위해 6개월마다 권장됩니다.';

  @override
  String get screeningEyeExamTitle => '안과 검사';

  @override
  String get screeningEyeExamRationale => '1-2년마다 안과 검사가 권장됩니다.';

  @override
  String get screeningEyeExamRationaleSenior => '60세 이상 성인에게 매년 안과 검사가 권장됩니다.';

  @override
  String get screeningBloodPressureTitle => '혈압 확인';

  @override
  String get screeningBloodPressureRationale => '모든 성인에게 정기적인 혈압 관찰이 권장됩니다.';

  @override
  String get screeningLipidPanelTitle => '지질 검사';

  @override
  String get screeningLipidPanelRationale => '40세 미만 성인은 4-6년마다 지질 검사가 권장됩니다.';

  @override
  String get screeningLipidPanelRationaleSenior =>
      '40세 이상 성인에게 매년 지질 검사가 권장됩니다.';

  @override
  String get screeningDiabetesTitle => '당뇨병 검사(HbA1c/공복 혈당)';

  @override
  String get screeningDiabetesRationale => '35세 이상 성인에게 3년마다 당뇨병 검사가 권장됩니다.';

  @override
  String get screeningColonTitle => '대장암 검진';

  @override
  String get screeningColonRationale => '45세부터 대장암 검진이 권장됩니다.';

  @override
  String get screeningSkinTitle => '피부암 검진';

  @override
  String get screeningSkinRationale => '매년 피부 검사가 권장됩니다.';

  @override
  String get healthAnalyticsEmpty =>
      '분석을 위한 건강 데이터가 아직 부족합니다. 활동, 수면 및 영양을 기록하기 시작하면 여기에 맞춤 분석이 표시됩니다.';

  @override
  String get genericError => '문제가 발생했습니다. 다시 시도하세요.';

  @override
  String get paywallUpgradeCta => '업그레이드';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => '월간 요약';

  @override
  String get paywallLabelHealthAnalytics => '건강 분석';

  @override
  String get paywallLabelEducationAnalytics => '학습 분석';

  @override
  String get appShellOfflineBanner => '오프라인 — 변경 사항은 기기에 저장됩니다';

  @override
  String get paywallLabelAiJournal => 'AI 일기';

  @override
  String get lifeJournalSaveFailed => '저장하지 못했습니다. 입력한 텍스트는 그대로 있으니 다시 시도하세요.';

  @override
  String get paywallLabelTrackers => '측정';

  @override
  String get paywallLabelCrossDomain => '영역 간 분석';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value분';
  }

  @override
  String get unitHourShort => '시간';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged / $target분';
  }

  @override
  String unitDaysShort(String value) {
    return '$value일';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get routineTypeAvoidLabel => '끊기';

  @override
  String get bloodCategoryHematology => '혈액학';

  @override
  String get bloodCategoryMetabolic => '대사';

  @override
  String get bloodCategoryLipid => '지질';

  @override
  String get bloodCategoryLiver => '간';

  @override
  String get bloodCategoryKidney => '신장';

  @override
  String get bloodCategoryThyroid => '갑상선';

  @override
  String get bloodCategoryHormone => '호르몬';

  @override
  String get bloodCategoryVitamin => '비타민';

  @override
  String get bloodCategoryMineral => '미네랄';

  @override
  String get bloodCategoryInflammation => '염증';

  @override
  String get bloodCategoryCardiac => '심장';

  @override
  String get meditationLevelBeginner => '입문';

  @override
  String get meditationLevelIntermediate => '중급';

  @override
  String get meditationLevelAdvanced => '고급';

  @override
  String get meditationProg1Title => '7일 마음챙김';

  @override
  String get meditationProg1Style => '마음챙김';

  @override
  String get meditationProg1Duration => '7일 × 10분';

  @override
  String get meditationProg1Desc => '호흡으로 돌아오기, 바디 스캔, 현재 순간 알아차리기.';

  @override
  String get meditationProg1S1 => '1일 차 — 호흡만 하기(10분)';

  @override
  String get meditationProg1S2 => '2일 차 — 바디 스캔(10분)';

  @override
  String get meditationProg1S3 => '3일 차 — 생각 관찰하기(12분)';

  @override
  String get meditationProg1S4 => '4일 차 — 소리 알아차리기(10분)';

  @override
  String get meditationProg1S5 => '5일 차 — 걷기 명상(15분)';

  @override
  String get meditationProg1S6 => '6일 차 — 열린 알아차림(15분)';

  @override
  String get meditationProg1S7 => '7일 차 — 감사 + 의도(12분)';

  @override
  String get meditationProg2Title => '메타(자애 명상)';

  @override
  String get meditationProg2Style => '자애';

  @override
  String get meditationProg2Duration => '14일 × 12분';

  @override
  String get meditationProg2Desc =>
      '먼저 자신에게, 다음으로 사랑하는 사람에게, 마지막으로 모두에게 자비를 보냅니다.';

  @override
  String get meditationProg2S1 => '1주 차 — 자신을 사랑하기';

  @override
  String get meditationProg2S2 => '2주 차 — 사랑하는 사람, 낯선 사람, 모두에게';

  @override
  String get meditationProg3Title => '호흡 훈련 프로그램';

  @override
  String get meditationProg3Style => '프라나야마';

  @override
  String get meditationProg3Duration => '21일 × 15분';

  @override
  String get meditationProg3Desc => '4-7-8, 박스 호흡 및 교대 콧구멍 호흡 기법.';

  @override
  String get meditationProg3S1 => '1주 차 — 4-7-8 호흡';

  @override
  String get meditationProg3S2 => '2주 차 — 박스 호흡(4-4-4-4)';

  @override
  String get meditationProg3S3 => '3주 차 — 나디 쇼다나(교대 콧구멍 호흡)';

  @override
  String get meditationProg4Title => '수면 명상';

  @override
  String get meditationProg4Style => '요가 니드라';

  @override
  String get meditationProg4Duration => '유연한 일정 × 20분';

  @override
  String get meditationProg4Desc => '침대에서 온몸의 긴장을 풀고 잠으로 넘어갑니다.';

  @override
  String get meditationProg4S1 => '바디 스캔(20분)';

  @override
  String get meditationProg4S2 => '요가 니드라 순환(20분)';

  @override
  String get meditationProg4S3 => '숫자 세기 + 호흡(15분)';

  @override
  String get meditationProg5Title => '집중력 기르기';

  @override
  String get meditationProg5Style => '집중';

  @override
  String get meditationProg5Duration => '30일 × 12분';

  @override
  String get meditationProg5Desc => '한 대상에 집중하고 주의를 유지합니다.';

  @override
  String get meditationProg5S1 => '1주 차 — 촛불 바라보기';

  @override
  String get meditationProg5S2 => '2주 차 — 만트라 반복';

  @override
  String get meditationProg5S3 => '3주 차 — 숫자 세기(1-10)';

  @override
  String get meditationProg5S4 => '4주 차 — 열린 주의';

  @override
  String get meditationProg6Title => '위빠사나(통찰)';

  @override
  String get meditationProg6Style => '통찰';

  @override
  String get meditationProg6Duration => '60일 × 30분';

  @override
  String get meditationProg6Desc => '생각과 감정이 끊임없이 변하는 성질을 관찰합니다.';

  @override
  String get meditationProg6S1 => '1개월 차 — 아나파나(호흡 알아차림)';

  @override
  String get meditationProg6S2 => '2개월 차 — 위빠사나(신체 감각)';

  @override
  String legalLastUpdated(String date) {
    return '최근 업데이트: $date';
  }

  @override
  String get legalPrivacyTitle => '개인정보 처리방침';

  @override
  String get legalPrivacyUpdatedDate => '2026년 12월 30일';

  @override
  String get legalPrivacyContact =>
      '데이터 삭제, 이동 또는 처리 이의 제기 요청: support@yulalab.com — GDPR/KVKK에 따라 30일 이내에 답변합니다.';

  @override
  String get legalPrivacyS1Heading => '1. 수집하는 데이터';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOS는 건강, 재정, 학습 및 생활 데이터를 주로 기기에서 처리합니다. 계정을 만들면 이메일 주소와 인증 기록이 Supabase에 저장됩니다. 앱은 설치 기기와 동기화 충돌을 구분하기 위해 무작위로 생성된 기기 식별자를 사용합니다.';

  @override
  String get legalPrivacyS1P2 => '수집될 수 있는 데이터:';

  @override
  String get legalPrivacyS1P3 => '• 계정: 이메일, 해시 처리된 비밀번호';

  @override
  String get legalPrivacyS1P4 =>
      '• 건강: 직접 입력한 수면, 운동, 영양, 복약 및 활력 징후 기록. 허용한 경우 LifeOS는 Apple Health / Health Connect에서 걸음 수, 수면, 운동 데이터만 읽습니다. 월경일 데이터는 주기 기록에서 따로 허용한 경우에만 읽습니다. LifeOS는 이 앱들에 아무것도 쓰지 않습니다.';

  @override
  String get legalPrivacyS1P5 => '• 재정: 거래, 예산, 목표 및 구독 기록';

  @override
  String get legalPrivacyS1P6 => '• 생활: 습관, 일기, 감사, 비전';

  @override
  String get legalPrivacyS1P7 =>
      '• 진단 정보: Sentry 오류 보고서는 오류 보고를 명시적으로 켠 경우에만 전송됩니다. 전송 전에 사용자 및 이메일 필드는 제거되지만, 기기·운영체제·오류에 관한 기술적 맥락은 남을 수 있습니다.';

  @override
  String get legalPrivacyS1P8 =>
      '• AI: 온라인 텍스트 처리에는 요청마다 별도의 승인이 필요합니다. 승인 화면에는 선택한 텍스트, 현지 기준 날짜, 제공업체 및 모델이 표시됩니다. 클라우드 동기화에 동의해도 AI 공유를 허용한 것은 아닙니다.';

  @override
  String get legalPrivacyS1P9 =>
      '• 기술 식별 정보: 무작위로 생성된 기기 식별자, 앱 버전 및 동기화 상태 정보';

  @override
  String get legalPrivacyS2Heading => '2. 데이터 저장';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOS는 앱의 로컬 저장 공간에 기록을 보관합니다. 보호 수준은 플랫폼과 저장 방식에 따라 다르며, 브레인 설정에서 현재 저장 상태를 확인할 수 있습니다. 선택 사항인 클라우드 동기화는 직접 켜기 전까지 꺼져 있습니다.';

  @override
  String get legalPrivacyS2P2 =>
      '클라우드 동기화를 명시적으로 켜면 지원되는 트래커 콘텐츠, 기기 식별자 및 타임스탬프가 Supabase로 전송됩니다. 접근은 계정 신원과 Row Level Security로 제한되며, 온라인 시스템의 접근이나 이용 가능성이 절대적으로 보장되지는 않습니다.';

  @override
  String get legalPrivacyS3Heading => '3. 제3자 서비스';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase(계정 + 선택적 동기화): 이메일과 인증 기록을 처리하며, 동기화를 켜면 지원되는 트래커 콘텐츠와 기술적 동기화 필드도 처리합니다.';

  @override
  String get legalPrivacyS3P2 =>
      '• 온라인 AI는 선택 사항이며 요청마다 정확한 텍스트에 대한 별도의 승인이 필요합니다. 수동 기록은 AI 없이 작동합니다.';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry(선택적 진단): 오류 보고를 명시적으로 켠 경우에만 오류 및 성능 이벤트를 전송할 수 있습니다. 자동 세션 추적은 꺼져 있습니다. 사용자 및 이메일 필드는 제거되지만 기술적 맥락은 남을 수 있습니다.';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store / Google Play Billing: 구독 관리.';

  @override
  String get legalPrivacyS3P5 =>
      '• Apple Health / Health Connect: 허용한 경우에만 읽기.';

  @override
  String get legalPrivacyS4Heading => '4. AI 데이터 사용';

  @override
  String get legalPrivacyS4P1 =>
      '온라인 AI를 사용할 수 있을 때 승인한 텍스트가 인증된 LifeOS 게이트웨이를 거쳐 승인 화면에 표시된 제공업체로 전달됩니다. 선택한 텍스트와 필요한 기준 날짜만 전송되며, 저장된 기록·음성·사진은 자동으로 첨부되지 않습니다. 게이트웨이는 접근 및 사용량 관리를 위해 요청 식별자, 계정/세션 식별자, 할당량 타임스탬프 및 토큰/비용 카운터를 보관합니다. 원문 프롬프트와 모델 응답은 할당량 원장에 저장되지 않습니다. 제공업체의 처리에는 해당 업체의 적용 약관이 적용됩니다. 기기 내 수동 기록에는 AI나 클라우드 동기화가 필요하지 않습니다.';

  @override
  String get legalPrivacyS5Heading => '5. GDPR / KVKK에 따른 권리';

  @override
  String get legalPrivacyS5P1 => 'GDPR 및 KVKK에 따라 다음 권리가 있습니다:';

  @override
  String get legalPrivacyS5P2 => '• 데이터 접근 및 사본 요청(나 → 내보내기)';

  @override
  String get legalPrivacyS5P3 => '• 데이터 정정';

  @override
  String get legalPrivacyS5P4 =>
      '• 계정 및 데이터 삭제 요청(설정 → 계정 → 내 계정 영구 삭제 또는 웹 삭제 절차). 기기 내 결과만으로 원격 삭제가 입증되지는 않으므로 별도의 확인을 기다리세요. 삭제 확인 기록, 서비스 오류 로그, 보안·감사 기록 및 스토어 결제 내역은 운영상 또는 법적 필요에 따라 보관될 수 있습니다.';

  @override
  String get legalPrivacyS5P5 => '• 처리에 대한 이의 제기';

  @override
  String get legalPrivacyS5P6 => '• 다른 서비스로 데이터 이동(JSON 내보내기)';

  @override
  String get legalPrivacyS6Heading => '6. 아동 개인정보 보호';

  @override
  String get legalPrivacyS6P1 => 'LifeOS는 성인 전용입니다. 만 18세 이상이어야 사용할 수 있습니다.';

  @override
  String get legalPrivacyS7Heading => '7. 변경';

  @override
  String get legalPrivacyS7P1 =>
      '이 방침이 변경되면 앱 내 알림을 보냅니다. 중요한 변경 사항에 대해서는 다시 동의를 요청합니다.';

  @override
  String get legalTermsTitle => '이용약관';

  @override
  String get legalTermsUpdatedDate => '2026년 10월 20일';

  @override
  String get legalTermsContact => '법률 문의 및 불만 접수: support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. 서비스 설명';

  @override
  String get legalTermsS1P1 =>
      'LifeOS는 건강, 재정, 학습, 생활 및 차량 데이터를 하나의 앱에서 기록하도록 돕는 개인 생활 운영체제입니다. 정보 제공용이며 의료, 재무 또는 법률 조언이 아닙니다.';

  @override
  String get legalTermsS2Heading => '2. 계정 책임';

  @override
  String get legalTermsS2P1 =>
      '계정 보안에 대한 책임은 본인에게 있습니다. 비밀번호를 비밀로 유지해야 합니다. 계정이 무단으로 사용된 경우 가능한 한 빨리 알려 주세요.';

  @override
  String get legalTermsS3Heading => '3. 구독 및 요금';

  @override
  String get legalTermsS3P1 =>
      'LifeOS의 핵심 기능은 무료입니다. 이용 가능한 요금제 이름, 결제 주기, 가격 및 판매 가능 여부는 구매 시점에 서명된 App Store 또는 Google Play 구매 화면에 표시되는 내용과 정확히 같습니다. 기존 구매는 복원이나 이전을 위해 인정될 수도 있습니다. 이 문서는 특정 요금제의 판매 제안이 아닙니다.';

  @override
  String get legalTermsS3P2 =>
      '구독은 스토어에 표시된 가격, 결제 주기 및 갱신 조건에 따라 자동으로 갱신됩니다. 해당 스토어의 조건에 따라 다음 결제일 전에 갱신을 관리하거나 취소하세요. LifeOS 앱을 삭제하거나 LifeOS 계정을 삭제해도 스토어 구독이 자동으로 취소되지는 않습니다.';

  @override
  String get legalTermsS3P3 =>
      '구독을 관리하거나 환불을 요청하려면 구매한 스토어를 이용하세요. Apple: https://support.apple.com/118428 및 https://support.apple.com/118223. Google Play: https://support.google.com/googleplay/answer/7018481 및 https://support.google.com/googleplay/answer/2479637. 환불 자격과 취소 규칙은 국가 또는 지역에 따라 다릅니다. 법률상 강행 규정에 따른 권리는 영향을 받지 않습니다.';

  @override
  String get legalTermsS4Heading => '4. 금지된 사용';

  @override
  String get legalTermsS4P1 => '다음 목적으로 LifeOS를 사용하는 것은 금지됩니다:';

  @override
  String get legalTermsS4P2 => '• 불법 활동';

  @override
  String get legalTermsS4P3 => '• 다른 사용자 데이터에 대한 무단 접근';

  @override
  String get legalTermsS4P4 => '• 서비스 역공학';

  @override
  String get legalTermsS4P5 => '• 스팸, 허위 계정 생성, 자동 데이터 수집';

  @override
  String get legalTermsS5Heading => '5. 의료 / 재무 면책 안내';

  @override
  String get legalTermsS5P1 =>
      'LifeOS의 건강 제안과 AI 분석은 정보 제공용입니다. 질환은 의사와, 재정적 결정은 재무 전문가와 상담하세요.';

  @override
  String get legalTermsS6Heading => '6. 책임 제한';

  @override
  String get legalTermsS6P1 =>
      'LifeOS는 ‘있는 그대로’ 제공됩니다. 중단이나 오류 없이 작동하는 것을 보장하지 않습니다. 데이터 손실이나 직접적·간접적 손해에 대해 책임을 지지 않으며, 정기적인 백업을 권장합니다.';

  @override
  String get legalTermsS7Heading => '7. 종료';

  @override
  String get legalTermsS7P1 =>
      '이 약관을 위반하면 계정을 정지하거나 폐쇄할 권리가 있습니다. 언제든 계정을 직접 삭제할 수도 있습니다(설정 → 계정 → 내 계정 영구 삭제).';

  @override
  String get legalTermsS8Heading => '8. 준거법';

  @override
  String get legalTermsS8P1 =>
      '이 약관은 튀르키예 공화국 법률의 적용을 받습니다. 분쟁은 이스탄불 법원의 관할에 따릅니다.';

  @override
  String get routerMissingDateParam => '날짜 매개변수 누락';

  @override
  String get routerMissingTrackerId => '측정 ID 누락';

  @override
  String get routerMissingTaskId => '할 일 ID 누락';

  @override
  String get routerNotFoundTitle => '페이지를 찾지 못했습니다';

  @override
  String routerNotFoundMessage(String location) {
    return '찾으시는 내용을 찾지 못했습니다.\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => '홈으로 이동';

  @override
  String get homeDomainAssets => '자산';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '자산 $count개',
      one: '자산 1개',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예정 $count건',
      one: '예정 1건',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => '자산';

  @override
  String get assetsEmpty =>
      '아직 자산이 없습니다. 차량, 가전제품 또는 기록하고 싶은 다른 자산을 처음으로 추가해 보세요.';

  @override
  String get assetsEmptyCta => '자산 추가';

  @override
  String get assetsKindVehicle => '차량';

  @override
  String get assetsKindAppliance => '가전제품';

  @override
  String get assetsKindElectronics => '전자기기';

  @override
  String get assetsKindOther => '기타';

  @override
  String get assetsFuelGasoline => '가솔린';

  @override
  String get assetsFuelDiesel => '디젤';

  @override
  String get assetsFuelHybrid => '하이브리드';

  @override
  String get assetsFuelEv => '전기차(EV)';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => '기타';

  @override
  String get assetsFieldName => '이름';

  @override
  String get assetsFieldPurchaseDate => '구매일(선택 사항)';

  @override
  String get assetsFieldPurchaseCost => '구매 비용(선택 사항)';

  @override
  String get assetsFieldWarrantyUntil => '보증 만료일(선택 사항)';

  @override
  String get assetsFieldInsuranceRenewal => '보험 갱신일(선택 사항)';

  @override
  String get assetsFieldSerialNo => '일련번호(선택 사항)';

  @override
  String get assetsFieldMake => '제조사';

  @override
  String get assetsFieldModel => '모델';

  @override
  String get assetsFieldModelYear => '연식';

  @override
  String get assetsFieldMileage => '주행거리(km)';

  @override
  String get assetsSectionVehicleDetails => '차량 세부 정보';

  @override
  String get assetsSave => '저장';

  @override
  String get assetsFormAddTitle => '자산 추가';

  @override
  String get assetsFormEditTitle => '자산 수정';

  @override
  String get assetsValidationNameRequired => '이름이 필요합니다';

  @override
  String get assetsEditButton => '수정';

  @override
  String get assetsSectionReminders => '알림';

  @override
  String get assetsSectionRecords => '기록';

  @override
  String get assetsReminderKindOilChange => '오일 교환';

  @override
  String get assetsReminderKindInspection => '검사';

  @override
  String get assetsReminderKindTireSeasonal => '계절용 타이어';

  @override
  String get assetsReminderKindBattery12v => '12V 배터리';

  @override
  String get assetsReminderKindBrakeFluid => '브레이크액';

  @override
  String get assetsReminderKindService => '정비';

  @override
  String get assetsReminderKindCustom => '알림';

  @override
  String get assetsReminderWarranty => '보증 만료';

  @override
  String get assetsReminderInsurance => '보험 갱신';

  @override
  String get assetsDueBadge => '예정일 도래';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 후',
      one: '1일 후',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km km 남음',
      one: '1 km 남음',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => '유지보수 일정 설정';

  @override
  String get assetsApplyTemplatesSub =>
      '이 차량의 연료 종류에 따라 기본 알림(오일 교환, 타이어, 검사 등)을 추가합니다.';

  @override
  String get assetsApplyTemplatesDone =>
      '유지보수 알림이 예약되었습니다. 날짜가 가까워지면 여기에 표시됩니다.';

  @override
  String get assetsRemindersEmpty => '아직 알림이 없습니다.';

  @override
  String get assetsRecordsEmpty => '아직 기록이 없습니다.';

  @override
  String get assetsRecordAdd => '기록 추가';

  @override
  String get assetsRecordTypeService => '정비';

  @override
  String get assetsRecordTypeFuel => '연료';

  @override
  String get assetsRecordTypeCharge => '충전';

  @override
  String get assetsRecordTypeInsurance => '보험';

  @override
  String get assetsRecordTypeTax => '세금';

  @override
  String get assetsRecordTypeRepair => '수리';

  @override
  String get assetsRecordTypeInspection => '검사';

  @override
  String get assetsRecordTypeOther => '기타';

  @override
  String get assetsRecordFieldAmount => '금액(선택 사항)';

  @override
  String get assetsRecordFieldDate => '날짜';

  @override
  String get assetsRecordFieldOdometer => '누적 주행거리(km, 선택 사항)';

  @override
  String get assetsRecordFieldEnergy => '에너지(kWh, 선택 사항)';

  @override
  String get assetsRecordFieldNote => '메모(선택 사항)';

  @override
  String get assetsDeleteConfirmTitle => '자산을 삭제할까요?';

  @override
  String get assetsDeleteConfirmBody => '해당 기록과 알림도 삭제됩니다. 이 작업은 되돌릴 수 없습니다.';

  @override
  String get assetsDeleteConfirmConfirm => '삭제';

  @override
  String get assetsDeleteConfirmCancel => '취소';

  @override
  String get assetsRecordDeleteConfirmTitle => '기록을 삭제할까요?';

  @override
  String get assetsRecordDeleteConfirmBody => '되돌릴 수 없습니다.';

  @override
  String get assetsMileageUpdate => '주행거리 업데이트';

  @override
  String get assetsMileageUpdateField => '현재 주행거리(km)';

  @override
  String get assetsRecordFinanceToggle => '재정에도 지출로 기록';

  @override
  String get assetsRecordFinanceSnack => '기록 추가됨 · 재정에 기록됨';

  @override
  String get assetsRecordBridgedTag => '재정에 기록됨';

  @override
  String get assetsDueNotifTitle => '자산 중 하나의 예정일이 다가옵니다';

  @override
  String get assetsDueNotifBody => '알림을 확인하세요. 직접 확인하기 전에는 기록되지 않습니다.';

  @override
  String get importTitle => '데이터 가져오기';

  @override
  String get importIntro =>
      '내 데이터는 나의 것입니다. 다른 앱에서 내보낸 파일을 가져오세요. LifeOS에 저장되기 전에 모든 행을 확인하고 승인할 수 있습니다.';

  @override
  String get importSupportedFormats =>
      '지원 형식: Fuelio · Drivvo · Daylio · Loop Habit Tracker · 일반 CSV';

  @override
  String get importPickFile => '파일 선택';

  @override
  String get importDrivvoUnsupported =>
      '이 Drivvo 파일의 형식을 확인하지 못했습니다. 파일을 공유해 주시면 지원을 추가하겠습니다.';

  @override
  String get importGenericPreviewTitle => '처음 5개 행';

  @override
  String get importHasHeader => '첫 행은 머리글';

  @override
  String get importColumnDate => '날짜 *';

  @override
  String get importColumnAmount => '금액 *';

  @override
  String get importColumnType => '유형';

  @override
  String get importColumnCategory => '카테고리';

  @override
  String get importColumnNote => '메모';

  @override
  String get importColumnNone => '없음';

  @override
  String importColumnGeneric(int index) {
    return '$index열';
  }

  @override
  String get importPreviewButton => '미리보기';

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
    return '$_temp0개 행 읽음 · 오류 $_temp1개';
  }

  @override
  String importErrorLine(int line, String reason) {
    return '$line행: $reason';
  }

  @override
  String get importReasonBadDate => '날짜를 읽지 못했습니다';

  @override
  String get importReasonBadNumber => '숫자를 읽지 못했습니다';

  @override
  String get importReasonMissingField => '필수 항목이 누락되었습니다';

  @override
  String get importReasonUnknownMood => '알 수 없는 기분 라벨';

  @override
  String get importReasonEmptyRow => '빈 행';

  @override
  String get importReasonTooFewColumns => '열이 부족합니다';

  @override
  String get importWarnMultiVehicle =>
      '이 파일에는 차량이 두 대 이상 있습니다. 첫 차량의 기록만 읽었습니다.';

  @override
  String importFormatDetected(String format) {
    return '형식: $format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => '일반 CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => '대상 차량';

  @override
  String get importTargetVehicleMissing =>
      '먼저 자산에 차량을 추가하세요. 주유 및 비용 행에는 대상이 필요합니다.';

  @override
  String get importTargetVehicleMissingCta => '자산으로 이동';

  @override
  String get importTargetHabitsTitle => '습관 연결';

  @override
  String get importSkipHabit => '건너뛰기';

  @override
  String get importIncludeDuplicates => '중복 항목도 추가';

  @override
  String get importIncludeDuplicatesWarn => '중복 행도 기록되어 일일 합계가 부풀려질 수 있습니다.';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '저장 $apply개 · 중복 $duplicate개 · 대상 없음 $noTarget개';
  }

  @override
  String get importDecisionApply => '적용';

  @override
  String get importDecisionDuplicate => '중복';

  @override
  String get importDecisionNoTarget => '대상 없음';

  @override
  String get importApplyCta => '가져오기';

  @override
  String get importResultTitle => '가져오기 완료';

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
    return '$_temp0개 기록 · 중복 $_temp1개 건너뜀 · 대상 없는 행 $_temp2개 건너뜀';
  }

  @override
  String importResultByKind(String parts) {
    return '$parts 기록됨';
  }

  @override
  String get importKindFinanceExpense => '지출';

  @override
  String get importKindFinanceIncome => '수입 기록';

  @override
  String get importKindMood => '기분 기록';

  @override
  String get importKindFuelRecord => '주유 기록';

  @override
  String get importKindCostRecord => '비용 기록';

  @override
  String get importKindHabitCheck => '습관 체크';

  @override
  String get importDoneCta => '완료';

  @override
  String get importRestartCta => '다른 파일 가져오기';

  @override
  String get settingsRowImportTitle => '데이터 가져오기';

  @override
  String get settingsRowImportSub =>
      'Fuelio, Daylio, Loop 또는 CSV 파일에서 데이터 가져오기';

  @override
  String get yourDataNoLockIn => '내 데이터는 나의 것입니다. 언제든 내보내거나 다른 앱에서 가져올 수 있습니다.';

  @override
  String get exportNoLockInIntro =>
      '서비스에 종속되지 않습니다. 여기에서 내보낸 모든 데이터는 직접 보관할 수 있습니다.';

  @override
  String get importMoodMapTitle => '기분 라벨 연결';

  @override
  String get importMoodMapSub =>
      '이 파일에는 기본적으로 인식되지 않는 맞춤 기분 라벨이 있습니다. 각 라벨을 수준에 연결하거나 건너뛰세요.';

  @override
  String get importMoodMapSkip => '건너뛰기';

  @override
  String get importMoodLevel1 => '1 최악';

  @override
  String get importMoodLevel2 => '2 나쁨';

  @override
  String get importMoodLevel3 => '3 그저 그럼';

  @override
  String get importMoodLevel4 => '4 좋음';

  @override
  String get importMoodLevel5 => '5 최고';

  @override
  String get importMoodMapContinue => '계속';

  @override
  String get importDecimalSep => '소수점 구분 기호';

  @override
  String get importDecimalSepAuto => '자동';

  @override
  String get importDecimalSepDot => '점(1234.56)';

  @override
  String get importDecimalSepComma => '쉼표(1234,56)';

  @override
  String get importReasonAmbiguousNumber => '숫자가 모호합니다. 소수점 구분 기호를 선택하세요';

  @override
  String get importWarnMultiMood => '일부 날짜에 기분 기록이 여러 개 있어 파일의 마지막 기록만 유지했습니다.';

  @override
  String get coursesTitle => '강의';

  @override
  String get coursesEmpty =>
      '아직 강의가 없습니다. 학교 수업, 온라인 강의 또는 공부 중인 도서를 첫 항목으로 추가하세요.';

  @override
  String get coursesEmptyCta => '강의 추가';

  @override
  String get booksAddCta => '도서 추가';

  @override
  String get booksEditTitle => '도서 수정';

  @override
  String get courseFormAddTitle => '강의 추가';

  @override
  String get courseFormEditTitle => '강의 수정';

  @override
  String get courseFormFieldName => '이름';

  @override
  String get courseFormFieldPlatform => '플랫폼(선택 사항)';

  @override
  String get courseFormFieldStartDate => '시작일';

  @override
  String get courseFormFieldEndDate => '종료일(선택 사항)';

  @override
  String get courseFormFieldProgress => '진행률(%)';

  @override
  String get courseFormFieldCertificateUrl => '수료증 URL(선택 사항)';

  @override
  String get courseFormSave => '저장';

  @override
  String get courseFormValidationNameRequired => '이름이 필요합니다';

  @override
  String get courseFormValidationCertificateUrl =>
      '올바른 링크를 입력하세요(http:// 또는 https://로 시작)';

  @override
  String get courseFormValidationEndDate => '종료일은 시작일보다 빠를 수 없습니다';

  @override
  String get courseTypeSchool => '학교';

  @override
  String get courseTypeOnline => '온라인';

  @override
  String get courseTypeSelfStudy => '독학';

  @override
  String get courseTypeBook => '도서';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => '수료증 열기';

  @override
  String get coursesDeleteConfirmTitle => '강의를 삭제할까요?';

  @override
  String get coursesDeleteAlso => '학습 기록과 주간 목표도 삭제됩니다.';

  @override
  String get coursesDeleteConfirmBody => '되돌릴 수 없습니다.';

  @override
  String get coursesDeleteConfirmConfirm => '삭제';

  @override
  String get coursesDeleteConfirmCancel => '취소';

  @override
  String get daySummaryPrefix => '오늘:';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '수업 $count개',
      one: '수업 1개',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개',
      one: '루틴 1개',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동 $count회',
      one: '운동 1회',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => '구독을 확인하지 못했습니다';

  @override
  String get entitlementRepairBody =>
      '이 계정의 구독을 확인하지 못했습니다. 구매할 때 사용한 LifeOS 계정으로 로그인하고 다시 시도하세요. 문제가 계속되면 지원팀에 문의하세요.';

  @override
  String get entitlementRepairAction => '확인 다시 시도';

  @override
  String get entitlementRepairBusy => '확인 중…';

  @override
  String get providerKeysTitle => '제공업체 키';

  @override
  String get providerKeysSubtitle => '기기에서 안전하게 보관되는 제공업체 접근 관리';

  @override
  String get providerStateNotConfigured => '설정되지 않음';

  @override
  String get providerStateStoredUnverified => '저장됨 · 미확인';

  @override
  String get providerStateActiveVerified => '사용 중 · 확인됨';

  @override
  String get providerStateAccessDisabled => '접근 비활성화됨';

  @override
  String get providerStateStorageUnavailable => '저장소 이용 불가';

  @override
  String get providerKeyFieldLabel => '제공업체 키';

  @override
  String get providerSaveUnverified => '확인하지 않고 저장';

  @override
  String get providerVerify => '확인';

  @override
  String get providerRemoveKey => '키 삭제';

  @override
  String get providerKeyRemoved => '키를 삭제했습니다';

  @override
  String get providerKeyRemovalIncomplete =>
      '제공업체 접근은 비활성화되었지만 안전한 삭제는 완료되지 않았습니다';

  @override
  String get v6AppearanceTitle => '화면 모드';

  @override
  String get v6ReduceGlass => '유리 효과 줄이기';

  @override
  String get v6ReduceGlassHelp => '읽기 쉽도록 불투명한 표면을 사용합니다.';

  @override
  String get v6ReduceMotion => '동작 줄이기';

  @override
  String get v6AppearanceSaveFailed => '설정을 저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get v6DailyFlow => '하루의 흐름';

  @override
  String get v6Mood => '기분';

  @override
  String v6OpenArea(String area) {
    return '$area 도구';
  }

  @override
  String v6AddRecord(String area) {
    return '$area에 기록 추가';
  }

  @override
  String get v6RecordsUnavailable => '기록을 불러오지 못했습니다';

  @override
  String get v6TodayRecords => '오늘의 기록';

  @override
  String get v6Pending => '예정일이 된 알림';

  @override
  String get v6JournalFocus => '메모 추가';

  @override
  String get v6Tasks => '할 일';

  @override
  String get v6Inventory => '보유 항목';

  @override
  String get v6Study => '공부';

  @override
  String get v6NoRecords => '아직 기록이 없습니다';

  @override
  String get nightBootPreparing => '작업 공간 준비 중…';

  @override
  String get nightBootMigrating => '로컬 데이터 업데이트 중…';

  @override
  String get nightBootMigrationHint => '몇 초 정도 걸릴 수 있습니다.';

  @override
  String get nightBootSecurity => '보안 저장소 준비 중…';

  @override
  String get nightBootKeepOpen => 'LifeOS를 열어 두세요.';

  @override
  String get todayCaptureUncertain =>
      '일부 기록이 저장되었을 수 있습니다. 수정한 내용을 입력하기 전에 기록을 확인하세요. 이 초안은 다시 제출되지 않습니다.';

  @override
  String get todayCaptureBeforeWriteError =>
      '확인 화면을 열지 못했습니다. 아무것도 저장되지 않았으며 초안은 다시 시도할 수 있도록 남아 있습니다.';

  @override
  String get brainZReportPreviewTitle => '저장 전 검토';

  @override
  String get brainZReportPreviewBody =>
      '아직 아무것도 저장되지 않았습니다. 양을 확인하고 저장할 새 측정값을 선택하세요. 기존 측정값과 오늘 기록은 바뀌지 않습니다.';

  @override
  String get brainZReportAlreadyRecorded =>
      '이 날짜에 이미 측정값이 기록되어 있습니다. 기존 값은 유지되며 다시 추가되지 않습니다.';

  @override
  String get brainZReportRejected =>
      '지원되지 않는 단위나 충돌하는 데이터가 있는 일부 측정값은 제외했습니다. 원래 기록에서 확인하세요.';

  @override
  String get brainZReportConfirmSelected => '선택한 측정값 저장';

  @override
  String get brainZReportDiscardPreview => '미리보기 버리기';

  @override
  String get brainZReportUndoSaved => '이번 저장 실행 취소';

  @override
  String get brainZReportUndoScope =>
      '기록이 변경되지 않았다면 이 화면을 열어 둔 동안 이번 저장을 취소할 수 있습니다.';

  @override
  String get brainZReportReviewFailed =>
      '저장 또는 실행 취소를 완료하지 못했습니다. 기존 데이터는 유지되었습니다. 다시 검토하세요. 기록이 변경되었다면 원래 기록에서 확인하세요.';

  @override
  String get brainZReportSaveUndone => '이번 저장을 취소했습니다. 이전 기록은 바뀌지 않았습니다.';

  @override
  String get aiGatewayTitle => '온라인 AI';

  @override
  String get aiGatewayDescription =>
      '온라인 AI에는 텍스트마다 별도의 승인이 필요합니다. AI 제공업체에는 승인한 텍스트만 전송되며, AI를 사용하지 않으면 아무것도 공유되지 않습니다. 일일 한도와 이용 가능 여부는 서버에서 관리합니다. 수동 기록은 AI 없이 작동합니다.';

  @override
  String get aiGatewayStatusAvailable => '온라인 AI를 이용할 수 있습니다.';

  @override
  String get aiGatewayStatusUnavailable => '현재 온라인 AI는 이용할 수 없습니다.';

  @override
  String get aiGatewayUnavailable =>
      'AI를 이용할 수 없거나 세션 확인이 필요합니다. 입력한 텍스트는 유지되었습니다. 수동 입력을 사용할 수 있습니다.';

  @override
  String get aiGatewayPaused =>
      '저희 쪽에서 AI를 잠시 중지했습니다. 입력한 텍스트는 그대로 남아 있으며 사용 횟수도 집계되지 않았습니다. 수동 입력을 사용할 수 있습니다.';

  @override
  String get aiGatewayLimit =>
      'AI 사용 한도에 도달했습니다. 입력한 텍스트는 유지되며 수동 입력을 계속 사용할 수 있습니다.';

  @override
  String get aiShareTitle => '이 텍스트를 AI와 공유할까요?';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return '이 텍스트는 검토할 수 있는 기록으로 변환하거나 질문에 답하기 위해 LifeOS 서버를 거쳐 $provider(모델: $model)에 전송됩니다. 텍스트에는 직접 작성한 건강 정보나 기타 민감한 개인정보가 포함될 수 있으며, 미국으로 이전되어 그곳에서 처리됩니다. 다른 기록, 음성 또는 사진은 추가되지 않습니다. LifeOS는 텍스트와 AI 응답을 서버에 저장하지 않으며, Anthropic은 자사 상업 약관에 따라 이를 보관합니다. Anthropic의 상업 약관에 따르면 이는 모델 학습에 사용되지 않습니다. 전송된 텍스트는 되돌릴 수 없습니다. 일일 한도는 AI 요청 $limit회입니다. 아래 텍스트를 확인하세요.';
  }

  @override
  String get aiShareSend => '동의하고 보내기';

  @override
  String get aiShareConsentLabel =>
      '건강 정보를 포함하여 이 텍스트가 이번 요청을 위해 미국에서 Anthropic에 의해 처리되는 것에 명시적으로 동의합니다.';

  @override
  String get aiSharePrivacyLink => '개인정보 처리방침';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC(미국)';

  @override
  String get aiAnswerQuestionOnly => '질문만을 바탕으로 작성되었습니다. 저장된 기록은 공유되지 않았습니다.';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      '이 답변의 금액은 내 기록에서 온 것이 아니며 정확하지 않을 수 있습니다. 내 데이터는 ‘내 기록에 질문하기’를 사용하세요.';

  @override
  String get aiGatewayReviewRequired =>
      '이전 AI 요청의 결과를 알 수 없습니다. 텍스트는 유지되었습니다. 약 10분 후에 새 AI 요청을 보낼 수 있습니다. 수동으로는 계속 기록할 수 있습니다.';

  @override
  String get aiGatewayNotRetryable =>
      '이 텍스트에 대한 이전 결과를 알 수 없어 아직 다시 보낼 수 없습니다. 텍스트는 유지되었습니다. 약 10분 후에 다시 시도하거나 직접 기록하세요.';

  @override
  String get aiGatewayModelRefused => 'AI가 이 요청에 응답하지 않았습니다. 입력한 텍스트는 유지되었습니다.';

  @override
  String get aiGatewayModelOutputInvalid =>
      'AI의 응답을 사용할 수 없습니다. 입력한 텍스트는 유지되었습니다. 나중에 다시 시도할 수 있습니다.';

  @override
  String get supportSummaryTitle => '지원용 요약';

  @override
  String get supportSummaryDescription =>
      '복사하기 전에 요약을 확인하세요. 앱 및 빌드 버전, 운영체제, UTC 생성 시각, 데이터 스키마 버전과 저장된 동기화 상태 코드가 포함됩니다. 누락된 값은 알 수 없음으로 남습니다. 로그와 개인 콘텐츠는 제외됩니다. 자동으로 전송되는 내용은 없습니다.';

  @override
  String get supportSummaryGenerate => '요약 만들기';

  @override
  String get supportSummaryRefresh => '요약 새로고침';

  @override
  String get supportSummaryCopy => '요약 복사';

  @override
  String get supportSummaryCopied => '요약을 복사했습니다';

  @override
  String get supportSummaryCopyFailed => '요약을 복사하지 못했습니다. 다시 시도하세요.';

  @override
  String get supportSummaryGenerateFailed => '요약을 만들지 못했습니다. 다시 시도하세요.';

  @override
  String get legalPrivacyS4P2 =>
      '음성 일기와 Z-Report는 시스템 음성 인식을 사용할 수 있습니다. 기기, 운영체제 및 설정에 따라 음성 서비스 제공업체가 네트워크를 통해 음성을 처리할 수 있습니다. 서비스 이용 가능 여부와 모든 처리가 기기 내에서 이루어지는 것은 보장되지 않습니다. 대신 직접 입력할 수 있습니다.';

  @override
  String get healthPss10CollectionPaused =>
      '척도의 이용 허락과 언어별 버전을 검토하는 동안 새 PSS-10 설문은 일시적으로 이용할 수 없습니다. 기존 기록은 변경되지 않았습니다. 다른 스트레스 추적 기능은 계속 이용할 수 있습니다.';

  @override
  String get financeManualPendingNotice =>
      '이전 기록이 완료되지 않았을 수 있습니다. 해당 기록의 처리를 재개하거나 ‘재정 · 새 거래’를 선택해 별도 기록을 시작하세요.';

  @override
  String get financeManualResumeButton => '기록 처리 재개';

  @override
  String get settingsReauthTitle => '보안을 위해 다시 로그인하세요';

  @override
  String get settingsReauthBody =>
      '계정을 삭제하려면 마지막 로그인이 최근 10분 이내여야 합니다. 이 계정으로 다시 로그인하세요. 계정은 삭제되지 않았습니다.';

  @override
  String get settingsReauthButton => '다시 로그인';

  @override
  String get settingsReauthButtonSemantics => '계정 삭제를 계속하려면 다시 로그인';

  @override
  String get settingsReauthCancelled => '로그인이 완료되지 않았습니다. 계정은 삭제되지 않았습니다.';

  @override
  String get settingsReauthOtherAccount =>
      '다른 계정으로 로그인하여 삭제가 계속되지 않았습니다. 삭제된 계정은 없습니다.';

  @override
  String get settingsReauthStillRequired =>
      '최근 로그인임을 확인할 수 없습니다. 계정은 삭제되지 않았습니다. 다시 시도하세요.';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      '현재 이 계정에 한정된 안전한 삭제를 확인할 수 없습니다. 계정과 기기의 기록은 삭제되지 않았습니다.';

  @override
  String get todayStressComputationHeader =>
      '스트레스 지수 — 계산 방법\n\n점수 = Σ (가중치 × 정규화 값) × 100';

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
    return '▸ $name$suffix\n   원시 값: $raw\n   $formula\n   정규화 값: $normalized\n   가중치: $weight\n   기여도: $contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return '합계 = $total\n점수 = $score/100 ($level)\n\n참고 문헌\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 건강: $details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '${value}kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return '단백질 ${value}g';
  }

  @override
  String aiSummaryWater(String value) {
    return '물 ${value}ml';
  }

  @override
  String aiSummarySleep(String value) {
    return '수면 $value시간';
  }

  @override
  String aiSummaryCardio(String value) {
    return '유산소 $value분';
  }

  @override
  String get aiSummaryWorkoutDone => '운동 ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => '투자';

  @override
  String get aiSummaryTxWithdraw => '출금';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 공부: $minutes분';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 일치도: $score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ 이해하지 못함: $reason';
  }

  @override
  String healthStressAverage(String value) {
    return '평균: $value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => '나이';

  @override
  String get healthCardioFactorSystolic => '수축기 혈압';

  @override
  String get healthCardioFactorTotalCholesterol => '총콜레스테롤';

  @override
  String get healthCardioFactorMaleSex => '남성';

  @override
  String get healthCardioFactorSmoking => '현재 흡연';

  @override
  String get receiptScanAction => '영수증 스캔';

  @override
  String get receiptScanRationaleTitle => '영수증 스캔';

  @override
  String get receiptScanRationaleBody =>
      '카메라는 이번 스캔에만 열립니다. 영수증은 기기에서 읽힙니다. 이미지는 저장되지 않으며 어디에도 전송되지 않습니다. 찾은 금액, 날짜, 상호는 확인을 위해 표시됩니다.';

  @override
  String get receiptScanContinue => '계속';

  @override
  String get receiptScanCancel => '취소';

  @override
  String get receiptScanUnavailable =>
      '지금은 영수증 스캔을 사용할 수 없습니다. 금액을 직접 입력할 수 있습니다.';

  @override
  String get receiptScanNoTotal =>
      '이 영수증에서 합계를 찾지 못했습니다. 영수증 전체가 보이도록 다시 시도하거나 금액을 입력하세요.';

  @override
  String get receiptScanFallbackLabel => '영수증';

  @override
  String receiptScanSheetDated(String date) {
    return '영수증 날짜: $date. 이미지는 기기에서 읽혔으며 보관되지 않았습니다.';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return '영수증에 날짜가 분명하지 않아 $date 기록으로 저장됩니다. 이미지는 기기에서 읽혔으며 보관되지 않았습니다.';
  }

  @override
  String get mcpSettingsTitle => 'AI 클라이언트 연결';

  @override
  String get mcpSettingsSub => '내 AI 앱에 읽기 전용 접근';

  @override
  String get mcpIntro =>
      '선택한 카테고리의 요약을 내 AI 앱(Claude, ChatGPT 등)에서 읽기 전용으로 볼 수 있게 합니다.';

  @override
  String get mcpConsent =>
      '이 연결로 선택한 카테고리의 요약이 서버에 암호화되어 저장돼요. AI 클라이언트가 요청할 때만 서버가 그 순간 열고 저장하지 않아요. 토큰이 있는 사람은 누구나 이 요약을 읽을 수 있으니 공유하지 마세요.';

  @override
  String get mcpLabelField => '연결 이름';

  @override
  String get mcpCategoriesLabel => '카테고리';

  @override
  String get mcpCategoryOffHint => '멘토 기억에서 꺼짐';

  @override
  String get mcpDurationLabel => '기간';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0일';
  }

  @override
  String get mcpCreate => '연결 만들기';

  @override
  String get mcpNoCategory => '카테고리를 하나 이상 선택하세요.';

  @override
  String get mcpTokenOnceTitle => '지금 토큰을 복사하세요';

  @override
  String get mcpTokenOnceBody =>
      '이 토큰은 다시 표시되지 않아요. 가진 사람은 누구나 요약을 읽을 수 있으니 공유하지 마세요.';

  @override
  String get mcpCopy => '복사';

  @override
  String get mcpCopied => '복사됨';

  @override
  String get mcpDone => '완료';

  @override
  String get mcpConnections => '내 연결';

  @override
  String mcpExpires(String date) {
    return '$date 종료';
  }

  @override
  String get mcpRevoked => '철회됨';

  @override
  String get mcpRevokeWaiting => '이 휴대폰에서는 종료되었습니다. 서버에 연결되는 대로 서버에도 알립니다.';

  @override
  String get mcpRevoke => '접근 철회';

  @override
  String get mcpAccessLog => '접근 기록';

  @override
  String get mcpAccessLogEmpty => '아직 접근이 없습니다.';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0개';
  }

  @override
  String get mcpUnavailable => '연결 서버가 아직 준비되지 않았어요.';

  @override
  String get mcpApproveTitle => '접근 요청';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client이(가) 기록 요약을 읽으려고 합니다. 응답은 $host(으)로 갑니다.';
  }

  @override
  String get mcpPeriodLabel => '데이터 기간: 최근';

  @override
  String get mcpApproveSample => '받게 될 내용 예시';

  @override
  String get mcpApproveSampleEmpty => '이 기간에 이 영역에는 아무것도 없습니다.';

  @override
  String mcpApproveKinds(String kinds) {
    return '날짜별로 공유되는 항목: $kinds.';
  }

  @override
  String get mcpApprovePatterns => '이 기간에 이들 사이에서 찾은 패턴도 함께 공유됩니다.';

  @override
  String get mcpApproveSampleFailed => '요약을 만들 수 없어서 지금은 아무것도 공유할 수 없습니다.';

  @override
  String mcpApproveEnds(String client) {
    return '접근은 $client이(가) 가져간 뒤 15분 후에 끝나며, 접근을 철회하면 즉시 끝납니다.';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client에서 건강 영역을 요청했습니다. 건강 기록은 외부 앱과 공유되지 않습니다.';
  }

  @override
  String get mcpApproveHealthNote =>
      'Apple Health 또는 Health Connect의 데이터는 절대 공유되지 않습니다.';

  @override
  String get mcpApproveIrreversible => '앱이 이미 읽은 내용은 되돌릴 수 없습니다.';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client의 소재 국가: $country. 허용한 내용은 앱을 벗어나 그곳으로 전송됩니다.';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client에 전달된 내용에는 LifeOS가 아니라 해당 서비스의 약관이 적용됩니다.';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return '약관에 따르면 $client에서는 이 데이터로 AI 모델을 학습시키지 않습니다.';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return '약관에 따르면 $client에서 이 데이터로 AI 모델을 학습시킬 수 있습니다.';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return '약관에 따르면 이 데이터로 AI 모델을 학습시켜도 되는지 $client 설정에서 직접 선택할 수 있습니다.';
  }

  @override
  String get mcpApproveTermsLink => '약관 읽기';

  @override
  String get mcpApproveAllow => '허용';

  @override
  String get mcpApproveDeny => '거부';

  @override
  String mcpApproveDone(String client) {
    return '접근을 허용했습니다. $client(으)로 돌아갈 수 있습니다.';
  }

  @override
  String get mcpApproveRefused => '이 요청에 응답할 수 없습니다. 보낸 앱을 알 수 없거나 링크가 불완전합니다.';

  @override
  String get mcpApproveConsent => '먼저 개인정보 설정에서 외부 앱의 접근을 허용하세요.';

  @override
  String get mcpServerAddress => 'AI 앱용 주소';

  @override
  String get mcpServerAddressHint =>
      '이 주소를 AI 앱에 추가하세요. 그러면 매번 여기에서 승인을 요청합니다.';

  @override
  String get aiReportEmailAction => '지원팀에 이메일로 보내기';

  @override
  String get aiReportIncludeAnswer => '답변 내용 포함';

  @override
  String get aiReportEmailSubject => 'LifeOS AI 답변 신고';

  @override
  String aiReportNoMail(String email) {
    return '메일 앱을 찾을 수 없어요. $email(으)로 보내 주세요.';
  }

  @override
  String get crisisTitle => '당신은 혼자가 아니에요';

  @override
  String get crisisBody =>
      '적어 주셔서 고마워요. LifeOS는 위급한 상황에서 도울 수 없으며, 이 글은 AI로 보내지지 않았어요. 즉각적인 위험이 있다면 지역 긴급 전화번호로 연락하세요. 아래에서 거주 국가의 무료·비밀 보장 상담 전화를 찾을 수 있어요.';

  @override
  String get crisisFindHelpline => '상담 전화 찾기';

  @override
  String get crisisClose => '닫기';

  @override
  String get settingsRowCoachingTitle => '코칭';

  @override
  String get settingsRowCoachingSub => '코칭 말투를 선택하세요';

  @override
  String get settingsRowMemoryTitle => '기억';

  @override
  String get settingsRowMemorySub => '확인한 기록에서 LifeOS가 기억하는 것';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOS가 기억하는 것.';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return '기록에서 $a와(과) $b 사이에 아직 일관된 연관성이 없어요.';
  }

  @override
  String get aiShareTemporaryNote =>
      '임시 채팅: LifeOS 서버는 이 텍스트도, 텍스트를 식별하는 확인 값도 보관하지 않습니다. (Rest unchanged.)';

  @override
  String dataGoesTo(String places) {
    return '보내지는 곳: $places.';
  }

  @override
  String get dataPlaceThisPhone => '이 휴대폰';

  @override
  String get dataPlaceLifeosServer => 'LifeOS 서버(Supabase)';

  @override
  String dataPlaceAiProvider(String provider) {
    return '온라인 AI 제공업체 $provider';
  }

  @override
  String get dataPlaceApprovedAiText => 'LifeOS 서버를 거쳐 온라인 AI로, 매번 승인한 텍스트에서만';

  @override
  String get dataPlaceCrashService => '오류 보고 서비스 Sentry';

  @override
  String get dataPlaceExternalTool => '연결한 외부 AI 도구';

  @override
  String get aiMadeTag => 'AI가 만듦';

  @override
  String get dataPlaceSpeechService => '휴대폰의 음성 인식 서비스(음성을 온라인으로 처리할 수 있음)';

  @override
  String get dataPlaceAiProviderUnnamed => '온라인 AI 제공업체, 보낼 때마다 미리 알려 줌';

  @override
  String get mcpConsentNeeded =>
      '외부 AI 접근이 꺼져 있어 아무것도 보내지 않았습니다. 먼저 권한에서 켜 주세요.';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '이 대화의 최근 메시지 $_temp0개(내 질문과 AI 답변)도 맥락으로 함께 전송됩니다. LifeOS는 이를 서버에 저장하지 않습니다.';
  }

  @override
  String get aiAnswerConversationOnly =>
      '이 대화만을 바탕으로 작성되었습니다. 저장된 기록은 공유되지 않았습니다.';

  @override
  String get brainChatNew => '새 대화';

  @override
  String get brainChatDeviceOnly => '이 대화는 이 기기의 메모리에만 있으며 저장되거나 동기화되지 않습니다.';

  @override
  String get xferFeatureName => '휴대전화를 바꿔요';

  @override
  String get xferNewPhoneEntry => '이전 휴대전화의 백업이 있어요';

  @override
  String get xferSettingsSub => '암호화된 파일로 데이터를 새 휴대전화로 옮기세요';

  @override
  String get xferExportIntro =>
      '데이터가 담긴 암호화된 파일과 코드가 만들어져요. 파일을 새 휴대전화로 옮기고, 그곳에서 코드를 입력하세요. 파일을 직접 공유하지 않는 한 이 휴대전화 밖으로 나가는 것은 아무것도 없어요.';

  @override
  String get xferExportCreate => '전송 파일 만들기';

  @override
  String get xferExportWorking => '파일을 준비하고 있어요…';

  @override
  String get xferExportCodeTitle => '전송 코드';

  @override
  String get xferExportCodeNote =>
      '이 코드를 적어 두거나 안전한 곳에 보관하세요. 코드 없이는 파일을 열 수 없으며, 앱은 코드를 저장하지 않아요. 코드를 파일과 함께 보내지 마세요.';

  @override
  String get xferExportShare => '파일 공유하기';

  @override
  String xferExportErrKeys(String contact) {
    return '이 휴대전화의 보안 키를 읽지 못해 아무것도 담지 못했어요. 아무것도 변경되지 않았어요. 다시 시도해 주세요. 계속 발생하면 $contact에 문의해 주세요.';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return '파일에 담기 위해 데이터를 열지 못했어요. 아무것도 변경되지 않았어요. 다시 시도해 주세요. 계속 발생하면 $contact에 문의해 주세요.';
  }

  @override
  String get xferExportErrConsistency =>
      '지금은 데이터의 일관된 사본을 만들 수 없어요. 아무것도 변경되지 않았어요. 다른 앱을 닫고 다시 시도해 주세요.';

  @override
  String get xferExportErrVerify =>
      '사본을 확인하지 못해 파일을 만들지 않았어요. 아무것도 변경되지 않았어요. 다시 시도해 주세요.';

  @override
  String xferExportErrUnsupported(String contact) {
    return '이 휴대전화에는 이 버전이 안전하게 담을 수 없는 데이터 파일이 있어 전송 파일을 만들지 않았어요. 데이터가 빠진 파일은 파일이 없는 것보다 나쁘기 때문이에요. 이 휴대전화의 데이터는 그대로 있어요. $contact에 문의해 주시면 옮기는 것을 도와 드릴게요.';
  }

  @override
  String xferExportErrOther(String contact) {
    return '전송 파일을 만들지 못했어요. 아무것도 변경되지 않았어요. 다시 시도해 주세요. 계속 발생하면 $contact에 문의해 주세요.';
  }

  @override
  String get xferContactSupport => '지원팀에 문의하기';

  @override
  String get xferRestoreIntro =>
      '이전 휴대전화에서 만든 전송 파일을 선택하고 코드를 입력하세요. 아직 LifeOS 데이터가 없는 휴대전화에서만 작동해요.';

  @override
  String get xferRestorePickFile => '전송 파일 선택';

  @override
  String xferRestoreFileChosen(String name) {
    return '파일: $name';
  }

  @override
  String get xferRestoreCodeLabel => '전송 코드';

  @override
  String get xferRestoreStart => '내 데이터를 이 휴대전화로 옮기기';

  @override
  String get xferRestoreWorking => '파일을 확인하고 데이터를 옮기는 중이에요…';

  @override
  String get xferRestoreErrCodeFormat => '전송 코드가 아닌 것 같아요. 확인한 뒤 다시 시도해 주세요.';

  @override
  String get xferRestoreErrWrong =>
      '코드가 틀렸거나 파일이 손상되었어요. 이 휴대전화에서는 아무것도 변경되지 않았어요. 코드와 파일을 확인해 주세요.';

  @override
  String get xferRestoreErrNotPackage => 'LifeOS 전송 파일이 아니에요. 아무것도 변경되지 않았어요.';

  @override
  String get xferRestoreErrNewer =>
      '이 파일은 더 새로운 버전의 LifeOS로 만들어졌어요. 이 휴대전화의 앱을 업데이트한 뒤 다시 시도해 주세요. 아무것도 변경되지 않았어요.';

  @override
  String get xferRestoreErrDamaged =>
      '파일이 불완전하거나 손상되었어요. 이전 휴대전화에서 다시 복사해 주세요. 아무것도 변경되지 않았어요.';

  @override
  String get xferRestoreErrHasData =>
      '이 휴대전화에는 이미 LifeOS 데이터가 있어 아무것도 바꾸지 않았어요. 데이터 옮기기는 데이터가 없는 휴대전화에서만 가능해요.';

  @override
  String get xferRestoreErrStorage =>
      '휴대전화의 보안 저장소를 지금은 읽을 수 없어요. 아무것도 변경되지 않았어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get xferRestoreErrPlacement =>
      '데이터 옮기기가 중간에 멈췄어요. 파일은 안전하게 보관되어 있어요. LifeOS를 완전히 종료한 뒤 다시 열어 주세요. 이어서 진행돼요.';

  @override
  String get xferRestoreErrPending =>
      '이미 진행 중인 옮기기가 있어요. 계속하려면 LifeOS를 완전히 종료한 뒤 다시 열어 주세요.';

  @override
  String xferRestoreErrOther(String contact) {
    return '데이터를 옮기지 못했어요. 아무것도 삭제되지 않았어요. 다시 시도해 주세요. 계속 발생하면 $contact에 문의해 주세요.';
  }

  @override
  String get xferRestoreDoneTitle => '데이터가 이 휴대전화에 있어요';

  @override
  String get xferRestoreDoneBody => '계속하려면 LifeOS를 완전히 종료한 뒤 다시 열어 주세요.';

  @override
  String get xferRestoreAsideNote => '이 휴대전화에서 읽을 수 없던 파일은 삭제하지 않고 따로 보관했어요.';

  @override
  String get xferResumeFailedTitle => '옮기기가 중간에 멈췄어요';

  @override
  String get xferResumeFailedBody =>
      'LifeOS가 데이터 옮기기를 마치지 못했어요. 아무것도 삭제되지 않았어요. 다시 시도하거나, 이 옮기기를 포기하고 앱을 평소처럼 열 수 있어요.';

  @override
  String get xferResumeAbandon => '이 옮기기 포기하기';

  @override
  String get xferLegacyTitle => '이전의 암호화되지 않은 백업';

  @override
  String xferLegacyBody(int count) {
    return '이전 버전에서 만든 백업 파일: $count개. 이 휴대전화에 암호화되지 않은 상태로 저장되어 있으며, 기록이 일반 텍스트로 들어 있어요.';
  }

  @override
  String get todayPriorityTitle => '먼저 확인할 것';

  @override
  String get todayPriorityWhyNow => '왜 지금인가요';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '$kind: $_temp0 지남';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind: 오늘';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind: 내일';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '$kind: $_temp0 후';
  }

  @override
  String get todayPriorityWarrantyToday => '보증이 오늘 종료됩니다';

  @override
  String get todayPriorityWarrantyTomorrow => '보증이 내일 종료됩니다';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '보증이 $_temp0 후 종료됩니다';
  }

  @override
  String get todayPrioritySheetRaw => '입력한 내용';

  @override
  String get todayPrioritySheetType => '종류';

  @override
  String get todayPrioritySheetDate => '날짜';

  @override
  String get todayPrioritySheetSource => '출처';

  @override
  String get todayPrioritySheetConfirmed => '확인한 시각';

  @override
  String get todayPrioritySourceUserManual => '직접 입력';

  @override
  String get todayPrioritySourceImportCsv => 'CSV 가져오기';

  @override
  String get todayPrioritySourceHealthkit => '건강 데이터';

  @override
  String get todayPrioritySourceCalendar => '캘린더';

  @override
  String get todayPrioritySourcePhotoOcr => '사진 스캔';

  @override
  String get todayPrioritySourceParsedAi => '입력한 글에서 해석';

  @override
  String xferLegacyHint(String feature) {
    return '사본을 보관하고 싶으세요? 먼저 “$feature”로 암호화된 파일을 만드세요.';
  }

  @override
  String get xferLegacyDelete => '삭제하기';

  @override
  String get xferLegacyKeep => '일단 그대로 두기';

  @override
  String get xferLegacyConfirmTitle => '이전 백업 파일을 삭제할까요?';

  @override
  String get xferLegacyConfirmBody => '이 휴대전화에서 삭제되며 되돌릴 수 없어요.';

  @override
  String get xferLegacyDeleted => '이전 백업 파일을 삭제했어요.';

  @override
  String get xferLegacyShared =>
      '이 파일에는 이 휴대전화에서 앱을 사용한 다른 사람의 기록도 들어 있을 수 있어요.';

  @override
  String get xferLegacyOnlyCopy =>
      '이 파일 중 하나에 앱에 없는 기록이 들어 있을 수 있어요. 삭제하면 그 기록은 되돌릴 수 없어요.';

  @override
  String get xferLegacyReview => '살펴보기';

  @override
  String get xferLegacyDeleteFailed => '이전 백업 파일을 삭제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get xferDeviceBackupNotice =>
      '휴대전화 자체 백업(iCloud 또는 Google)에는 LifeOS 데이터가 포함되지 않습니다. 휴대전화를 바꾸기 전에 여기에서 전송 파일을 만드세요. 감사 일기 내용은 아직 이 파일에 포함되지 않습니다.';

  @override
  String xferBackupNotice(String feature) {
    return '이제 새 일반 텍스트 백업은 만들어지지 않아요. 데이터를 백업하거나 옮기려면 설정의 “$feature”를 사용하세요.';
  }

  @override
  String get memoryAskEntry => '내 기록에 질문하기';

  @override
  String get memoryAskHint => '예: 지난달 납부 기한이던 청구서는?';

  @override
  String get memoryAskSend => '질문';

  @override
  String get memoryNotUnderstood => '이해하지 못했어요. 이런 질문을 해 보세요:';

  @override
  String get memoryExampleBill => '지난달 납부 기한이던 청구서는?';

  @override
  String get memoryExampleWarranty => '곧 만료되는 보증이 있어?';

  @override
  String get memoryExampleAppointment => '이번 주 약속이 있어?';

  @override
  String get memoryUnreadable => '지금은 기록을 읽을 수 없어서 답할 수 없어요. 나중에 다시 시도해 주세요.';

  @override
  String get memoryUnsupported =>
      '이 질문은 아직 기록으로 답할 수 없어요. 지출, 수입, 합계, 건강 기록은 포함되지 않아요.';

  @override
  String get memoryTopicBill => '청구서';

  @override
  String get memoryTopicAppointment => '약속';

  @override
  String get memoryTopicWarranty => '보증';

  @override
  String get memoryPeriodAll => '모든 날짜';

  @override
  String get memoryPeriodToday => '오늘';

  @override
  String get memoryPeriodTomorrow => '내일';

  @override
  String get memoryPeriodThisWeek => '이번 주';

  @override
  String get memoryPeriodLastWeek => '지난주';

  @override
  String get memoryPeriodThisMonth => '이번 달';

  @override
  String get memoryPeriodLastMonth => '지난달';

  @override
  String get memoryPeriodUpcoming => '다가오는 일정 (오늘부터 30일 후까지)';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '앞으로 $_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '최근 $_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return '기간: $period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$topic 기록 $n건',
      one: '$topic 기록 1건',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => '네';

  @override
  String memoryNoneInRange(String topic) {
    return '이 기간에 확인한 $topic 기록이 없어요.';
  }

  @override
  String memoryNoRecords(String topic) {
    return '확인한 $topic 기록이 아직 없어서 알 수 없어요.';
  }

  @override
  String get memoryLimitsTitle => '한계';

  @override
  String get memoryLimitOnlyConfirmed => '직접 확인한 기록만 집계돼요.';

  @override
  String get memoryLimitBillNoPayment =>
      '청구서에는 결제 상태가 저장되지 않아서 어떤 것이 결제됐는지 알 수 없어요.';

  @override
  String get memoryLimitWarrantyEnd => '보증에 저장된 날짜는 종료일로 취급해요.';

  @override
  String get memorySourcesTitle => '출처 기록';

  @override
  String get memoryItemAmount => '금액';

  @override
  String get settingsStreakShowTitle => '연속 기록 표시';

  @override
  String get settingsStreakShowSub =>
      '기본값은 꺼짐입니다. 하루 거르는 것만으로는 연속 기록이 끊기지 않습니다.';

  @override
  String get settingsStreakPauseTitle => '연속 기록 일시정지';

  @override
  String get settingsStreakPauseSub =>
      '일시정지한 날은 연속 기록을 끊지도, 세어지지도 않습니다. 끄면 다시 시작합니다.';

  @override
  String get todayFocusTitle => '오늘 집중 영역';

  @override
  String get todayFocusSub => '오늘에서 먼저 보여 줄 항목 선택';

  @override
  String get todayFocusIntro => '오늘에서 먼저 보고 싶은 항목을 고르세요. 비워 두면 기본 순서를 사용합니다.';

  @override
  String get todayFocusAreaBills => '청구서';

  @override
  String get todayFocusAreaAppointments => '약속';

  @override
  String get todayFocusAreaWarranties => '보증서';

  @override
  String get todayFocusGeneralHint => '선택 없음: 오늘은 기본 순서를 사용합니다.';

  @override
  String get todayFocusSave => '저장';

  @override
  String get todayFocusSaved => '집중 영역을 저장했습니다';

  @override
  String get todayFocusOnbTitle => '오늘에서 무엇을 먼저 보여 줄까요? (선택)';

  @override
  String get nehirSensitiveShow => '민감한 기록 표시';

  @override
  String get nehirSensitiveShowSub =>
      '이 하루 흐름에 건강, 돈, 개인 기록을 표시합니다. 직접 켜기 전에는 꺼져 있습니다.';

  @override
  String get nehirSensitiveJournalHidden => '민감한 기록이 꺼져 있으면 지난 일기는 숨겨집니다.';

  @override
  String get nehirAxisPast => '지난 일';

  @override
  String get nehirAxisNow => '지금';

  @override
  String get nehirAxisFuture => '예정';

  @override
  String get nehirAxisDayEnd => '하루 끝';

  @override
  String get nehirAxisTimed => '시간 지정';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '내일 · $_temp0개';
  }

  @override
  String get nehirTomorrowNone => '내일 · 계획 없음';

  @override
  String get nehirEmptyPlan => '오늘 계획된 일이 없어요.';

  @override
  String get nehirSaySomething => '이렇게 말해 보세요:';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => '곧 보증 기간이 끝나는 기기가 있나요?';

  @override
  String get nehirMood => '기분';

  @override
  String get nehirJournalHint => '일기… 지금 무슨 생각을 하고 있나요?';

  @override
  String get nehirJournalSave => '저장';

  @override
  String get nehirJournalSaved => '일기를 저장했어요';

  @override
  String get nehirJournalReadOnly => '일기는 오늘만 쓸 수 있어요. 이 날은 보기만 가능해요.';

  @override
  String get nehirJournalNone => '이 날의 일기가 없어요.';

  @override
  String get nehirMore => '더 보기';

  @override
  String get nehirArchive => '보관함 — 지난 날';

  @override
  String get nehirPrograms => '프로그램';

  @override
  String get nehirAiJournal => 'AI 일기';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => '빠른 기록';

  @override
  String get nehirQuickTitle => '빠른 기록';

  @override
  String get nehirQuickNote => '직접 입력이에요. 기본 방법: 말하거나 물어보세요.';

  @override
  String get nehirSummaryTitle => '하루 요약';

  @override
  String get nehirSummaryNone => '이 날 기록된 내용이 없어요.';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return '루틴: $total개 중 $done개 완료';
  }

  @override
  String nehirSummaryRecords(int n) {
    return '확인된 기록: $n개';
  }

  @override
  String nehirSummaryWater(int ml) {
    return '물: $ml mL';
  }

  @override
  String get nehirWaterTitle => '물';

  @override
  String get nehirWaterAdd250 => '+250 mL';

  @override
  String get nehirWaterAdd500 => '+500 mL';

  @override
  String get nehirWaterTodayOnly => '물은 오늘만 추가할 수 있어요.';

  @override
  String get nehirJumpTomorrow => '내일';

  @override
  String get nehirJumpNextWeek => '다음 주';

  @override
  String get nehirJumpNextMonth => '다음 달';

  @override
  String get nehirJumpClose => '닫기';

  @override
  String get nehirPrevMonth => '이전 달';

  @override
  String get nehirNextMonth => '다음 달';

  @override
  String get nehirPrevWeek => '이전 주';

  @override
  String get nehirNextWeek => '다음 주';

  @override
  String get nehirWeeklySummary => '주간 요약';

  @override
  String get nehirMonthlyDigest => '월간 요약';

  @override
  String get nehirCellToday => '오늘';

  @override
  String get nehirAmendKeepsOld => '이전 값은 수정 기록에 남아요.';

  @override
  String get nehirAmendSaved => '수정 내용을 저장했어요. 이전 값은 수정 기록에 있어요.';

  @override
  String get nehirAmendFailed => '수정 내용을 저장하지 못했어요. 기록은 그대로예요.';

  @override
  String get nehirAmendNotForKind =>
      '측정 및 재정 기록은 다른 화면에도 저장되므로 여기서 수정할 수 없어요. 해당 화면에서 수정해 주세요.';

  @override
  String get nehirAmendFuture => '완료된 기록(영수증)은 미래 날짜로 옮길 수 없어요.';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 거래 $count건',
      one: '오늘 거래 1건',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 건강 기록 $count건',
      one: '오늘 건강 기록 1건',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '활성 루틴 $count개',
      one: '활성 루틴 1개',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote => '기존 영역 화면을 열어요. 기록은 있던 자리에 그대로 있어요.';

  @override
  String get importPdfFormatNote =>
      '텍스트를 선택할 수 있는 PDF 명세서도 기기에서 읽습니다. 스캔한 PDF는 지원하지 않습니다.';

  @override
  String get importPdfNoText =>
      '이 PDF에서 텍스트를 찾지 못했습니다. 스캔본일 수 있으며, LifeOS는 OCR을 하지 않습니다.';

  @override
  String get importPdfNoRows => '이 PDF에서 날짜와 금액이 있는 행을 찾지 못했습니다.';

  @override
  String get importPdfEncrypted =>
      '이 PDF는 비밀번호로 보호되었거나 암호화되어 있습니다. 보호를 해제한 후 다시 시도하세요.';

  @override
  String get importPdfUnreadable => '이 PDF를 읽을 수 없습니다. 파일이 손상되었을 수 있습니다.';

  @override
  String importPdfTooManyPages(int max) {
    return '이 PDF는 $max페이지를 초과합니다. 나눈 후 다시 시도하세요.';
  }

  @override
  String get nehirChangesTitle => '변화';

  @override
  String get nehirChangesPeriodLabel => '기간';

  @override
  String get nehirChangesPeriodWeek => '지난주';

  @override
  String get nehirChangesPeriodMonth => '이번 달';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 기간 중 기록이 있는 날: $count일',
      one: '이 기간 중 기록이 있는 날: 1일',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => '출처: 측정 기록';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '출처: 공통 날짜 $count일',
      one: '출처: 공통 날짜 1일',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => '신뢰도: 기록에서 집계';

  @override
  String get nehirChangesConfStrong => '신뢰도: 높음';

  @override
  String get nehirChangesConfCandidate => '신뢰도: 후보';

  @override
  String get nehirChangesRelationLabel => '가능한 관계(인과 아님)';

  @override
  String get nehirChangesNoDiff =>
      '이전 기간과의 비교는 아직 없어요. 여기에는 기록에서 집계할 수 있는 것만 표시돼요.';

  @override
  String get nehirChangesEmpty => '이 기간에 표시할 기록이 없어요. 기록을 추가하면 여기에 나타나요.';

  @override
  String get nehirChangesMismatchLabel => '불일치';

  @override
  String get lifeStringsChatAdd => '채팅에서 추가';

  @override
  String get lifeStringsChatReply => '채팅에서 답장';

  @override
  String get lifeStringsChatFix => '채팅에서 수정';

  @override
  String get lifeStringsChatAsk => '채팅에서 질문';

  @override
  String get lifeStringsNotMedical => '의학적 조언이 아닙니다.';

  @override
  String get lifeStringsNotInvestment => '투자 조언이 아닙니다.';

  @override
  String get lifeStringsCorrelationNote =>
      '패턴은 상관관계일 뿐 원인이 아닙니다. 진단이나 조언이 아니라 지켜볼 만한 신호입니다.';

  @override
  String get lifeStringsToday => '오늘';

  @override
  String get lifeStringsGoalsLabel => '오늘의 목표';

  @override
  String get lifeStringsSearch => '검색';

  @override
  String lifeStringsTasksProgress(int pct) {
    return '완료한 할 일 $pct%';
  }

  @override
  String get lifeStringsTasksName => '일일 할 일';

  @override
  String get lifeStringsWaterName => '물';

  @override
  String get lifeStringsCaloriesIn => '섭취 칼로리';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '할 일 $done / $_temp0개';
  }

  @override
  String get lifeStringsRoutines => '루틴';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total 완료';
  }

  @override
  String get lifeStringsRoutinesEmpty => '아직 루틴이 없습니다.';

  @override
  String get lifeStringsTasksTitle => '오늘의 할 일';

  @override
  String get lifeStringsDiscover => '탐색';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '영역 $_temp0개';
  }

  @override
  String get lifeStringsInsights => '인사이트';

  @override
  String get lifeStringsPatternsTag => '패턴';

  @override
  String get lifeStringsInsightTag => '인사이트';

  @override
  String get lifeStringsSuggestionTag => '제안';

  @override
  String get yasamStringsSections => '섹션';

  @override
  String get yasamStringsAlignmentBarLabel => '오늘의 가치 일치도';

  @override
  String get yasamStringsGoalIntroTitle => '목표 설정은 이 화면에서 사라졌어요';

  @override
  String get yasamStringsGoalIntroBody =>
      '채팅으로 목표를 설정하는 기능은 곧 제공될 예정이에요. 지금은 이 화면에 저장된 목표가 표시돼요.';

  @override
  String get yasamStringsGoalSafetyNote =>
      '목표를 세우는 것은 의학적 또는 심리적 평가가 아니에요. 스스로를 해치는 생각이 든다면 채팅에서 상담 전화를 안내해 드려요. 응급 상황에서는 현지 응급 전화번호로 전화하세요.';

  @override
  String get yasamStringsGoalsSaved => '저장된 목표';

  @override
  String get yasamStringsGoalsNoneSaved => '아직 저장된 목표가 없어요.';

  @override
  String get yasamStringsHabitsTitle => '나의 습관';

  @override
  String get yasamStringsHabitsEmpty => '아직 습관이 없어요.';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n일';
  }

  @override
  String get yasamStringsHabitDoneToday => '오늘 완료';

  @override
  String get yasamStringsHabitNotYet => '오늘은 아직';

  @override
  String yasamStringsWeekOf(int w) {
    return '$w주차 / 12';
  }

  @override
  String get yasamStringsQpGoals => '목표';

  @override
  String get yasamStringsQpEmptyBody => '이번 분기에는 계획이 없어요.';

  @override
  String get yasamStringsQpTimeline => '마일스톤';

  @override
  String get yasamStringsQpNoMilestones => '아직 마일스톤이 없어요.';

  @override
  String get benStringsSettingsTitle => '나';

  @override
  String get benStringsForget => '잊기';

  @override
  String get benStringsAddFact => '추가';

  @override
  String get benStringsSelected => '선택됨';

  @override
  String get benStringsProfileSummaryLabel => '프로필 요약';

  @override
  String get benStringsSaving => '저장 중';

  @override
  String get benStringsPlanSelected => '선택됨';

  @override
  String get benStringsPlanNotSelected => '선택 안 됨';

  @override
  String get benStringsLastBackup => '마지막 백업';

  @override
  String get benStringsNoBackupYet => '아직 백업이 없어요';

  @override
  String get benStringsOnThisDevice => '이 기기에';

  @override
  String get benStringsDays7 => '7일';

  @override
  String get benStringsDays30 => '30일';

  @override
  String get benStringsArchivedSection => '보관됨';

  @override
  String get benStringsSupportSection => '지원';

  @override
  String get benStringsExportSection => '내보내기';

  @override
  String get benStringsLogsLevelSection => '수준';

  @override
  String get benStringsLogsActionsSection => '작업';

  @override
  String get benStringsLogsEntriesSection => '로그';

  @override
  String get yasamStringsGratitudeScreenTitle => '감사 일기';

  @override
  String get yasamStringsGratitudeWeekLabel => '최근 7일';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '메모 $_temp0개';
  }

  @override
  String get yasamStringsGratitudeYesterday => '어제';

  @override
  String get yasamStringsGratitudeEmpty => '아직 감사 메모가 없어요.';

  @override
  String get yasamStringsMeditationScreenTitle => '명상';

  @override
  String get yasamStringsBreathingScreenTitle => '호흡';

  @override
  String get yasamStringsLifestyleActivitiesTitle => '라이프스타일';

  @override
  String get yasamStringsStatusTodo => '할 일';

  @override
  String get yasamStringsStatusInProgress => '진행 중';

  @override
  String get yasamStringsStatusCompleted => '완료';

  @override
  String get yasamStringsStatusDropped => '중단';

  @override
  String get yasamStringsJournalNoEntry => '오늘 기록이 없어요.';

  @override
  String get yasamStringsJournalRecent => '최근 기록';

  @override
  String get yasamStringsJournalCaffeine => '카페인 (잔)';

  @override
  String get yasamStringsJournalAlcohol => '알코올 (단위)';

  @override
  String get yasamStringsJournalScreen => '화면 시청 시간';

  @override
  String get yasamStringsJournalOutdoor => '야외에서 보낸 시간';

  @override
  String get yasamStringsJournalSocial => '사람들과의 교류';

  @override
  String get yasamStringsJournalStress => '스트레스 수준';

  @override
  String get yasamStringsJournalNotes => '메모';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m분';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h시간 $r분';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h시간';
  }

  @override
  String get yasamStringsCharacterScreenTitle => '성격';

  @override
  String get yasamStringsVisionScreenTitle => '비전';

  @override
  String get yasamStringsVisionEmpty => '아직 작성된 비전이 없어요.';

  @override
  String get yasamStringsAreaHealth => '건강';

  @override
  String get yasamStringsAreaWealth => '돈';

  @override
  String get yasamStringsAreaRelationships => '관계';

  @override
  String get yasamStringsAreaGrowth => '성장';

  @override
  String get yasamStringsAreaContribution => '기여';

  @override
  String get yasamStringsAreaLifestyle => '라이프스타일';

  @override
  String get yasamStringsProjectScreenTitle => '프로젝트';

  @override
  String get yasamStringsProjectNoSteps => '아직 단계가 없어요.';

  @override
  String get yasamStringsProjectSteps => '단계';

  @override
  String get yasamStringsFreedomScreenTitle => '자유 계산기';

  @override
  String get yasamStringsTemplatesChatHint => '채팅으로 템플릿을 적용하는 기능은 곧 제공될 예정이에요.';

  @override
  String get financeForecastTitle => '앞으로 30/90일';

  @override
  String get financeForecastRowSub => '기록 기반 예상';

  @override
  String get financeForecastRange30 => '30일';

  @override
  String get financeForecastRange90 => '90일';

  @override
  String get financeForecastLoad => '구독 및 청구';

  @override
  String get financeForecastIncome => '예상 수입';

  @override
  String get financeForecastVar => '예상 일상 지출';

  @override
  String get financeForecastNet => '순액';

  @override
  String financeForecastSkipped(int count) {
    return '예상에서 제외된 기록: $count건 (사용할 수 있는 날짜나 주기 없음)';
  }

  @override
  String get financeForecastEmptyTitle => '아직 예상할 데이터가 없어요';

  @override
  String get financeForecastEmptyBody =>
      '결제일이 있는 구독이나 수입, 그리고 며칠 치 지출을 추가하면 여기에 예상이 나타나요.';

  @override
  String get financeForecastDisclaimer =>
      '확정이 아닌 예상치예요. 저장한 기록과 과거 지출을 바탕으로 해요.';

  @override
  String get financeForecastError => '예상을 불러오지 못했어요.';

  @override
  String financeForecastRangeLine(String low, String high) {
    return '예상 범위: $low ~ $high';
  }

  @override
  String get financeForecastRangeNote =>
      '지난 90일간의 일상 지출을 바탕으로 한 범위예요. 예상치이므로 실제와 다를 수 있어요.';

  @override
  String get chatClose => '채팅 닫기';

  @override
  String get chatGuide =>
      '오늘 한 일을 쓰거나 말하거나 사진으로 남기면 LifeOS가 기록합니다. 기록에 대해 질문할 수도 있습니다.';

  @override
  String get chatHint => '메시지';

  @override
  String get chatHintAiOff => '지금 쓰기, 나중에 처리';

  @override
  String get chatAiOffTitle => '지금은 AI가 꺼져 있습니다';

  @override
  String get chatAiOffBody =>
      '작성한 내용을 메모로 저장했습니다. AI가 켜지면 기록으로 바꿔 승인을 요청하겠습니다.';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '대기 중인 메모 $_temp0개';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'AI가 켜졌습니다. 대기 중인 메모 $_temp0개를 기록으로 바꿀까요?';
  }

  @override
  String get chatProcessNow => '지금 처리';

  @override
  String get chatAdd => '추가';

  @override
  String get chatPhoto => '사진';

  @override
  String get chatReceipt => '영수증';

  @override
  String get chatGallery => '갤러리';

  @override
  String get chatPhotoReceived =>
      '사진을 받았습니다. 이미지에서 기록을 읽는 기능은 아직 연결되지 않았습니다. 무엇인지 알려 주시면 기록하겠습니다.';

  @override
  String get chatPhotoLost => '앱이 닫히기 전에 고른 사진을 보관하지 못했습니다. 아직 필요하면 다시 골라 주세요.';

  @override
  String get chatTemporaryStart => '임시 채팅 시작';

  @override
  String get chatTemporaryEnd => '임시 채팅 끝내기';

  @override
  String get chatTemporaryBanner =>
      '임시 채팅: 나가면 이 휴대폰에 아무것도 남지 않습니다. 직접 저장한 것은 남지만 이 말은 남지 않습니다.';

  @override
  String get chatTemporaryToPhone => '내 말은 어디에도 보내지지 않으며 이 휴대폰에서만 읽힙니다.';

  @override
  String get chatTemporaryToAi =>
      '… LifeOS 서버는 텍스트도, 텍스트를 식별하는 확인 값도 보관하지 않으며 … (Rest unchanged.)';

  @override
  String get chatTemporaryNotKept =>
      '보관되지 않음: 임시 채팅은 나중을 위해 아무것도 남기지 않습니다. 저장하려면 일반 채팅에서 다시 말해 주세요.';

  @override
  String get chatVoiceStart => '음성 입력';

  @override
  String get chatVoiceStop => '듣기 중지';

  @override
  String get chatSend => '보내기';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '기록 $_temp0개를 찾았습니다. 승인하시면 저장하겠습니다:';
  }

  @override
  String get chatApprove => '승인';

  @override
  String get chatFix => '수정';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '기록 $_temp0개를 저장했습니다.';
  }

  @override
  String get chatNothingApplied =>
      '아무것도 저장하지 못했습니다. 입력한 글은 그대로 있으니 다시 시도해 보세요.';

  @override
  String get chatFixHint => '메시지를 수정해서 다시 보내세요.';

  @override
  String get chatFixKeptPending => '입력란에 글이 있습니다. 대기 중인 메모는 그대로 유지했습니다.';

  @override
  String get chatDeleteNote => '메모 삭제';

  @override
  String get chatNoRecords => '기록으로 바꾸지 못했습니다. 조금 더 자세히 적어 주시겠어요?';

  @override
  String get chatThinking => '생각 중…';

  @override
  String get chatUnknownRow => '이해하지 못했습니다';

  @override
  String get chatSaveFailed => '메모를 저장하지 못했습니다. 입력한 글은 그대로 있으니 다시 시도해 보세요.';

  @override
  String get chatTwinSkipped => '비슷한 기록이 이미 있어 다시 추가하지 않았습니다.';

  @override
  String get chatFailedBeforeWrite => '처리하지 못했습니다. 아무것도 저장되지 않았습니다.';

  @override
  String get chatKindWater => '물';

  @override
  String get chatKindSleep => '수면';

  @override
  String get chatKindExpense => '지출';

  @override
  String get chatKindIncome => '수입';

  @override
  String get chatKindMood => '기분';

  @override
  String get chatKindRecord => '기록';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '식료품 ₩120';

  @override
  String get chatExampleIncome => '₩3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return '기록하려면 정확한 양이 필요합니다($names). 아무것도 저장하지 않았습니다. 양을 포함해 다시 써 주시겠어요? 예: $example';
  }

  @override
  String chatRawLine(String raw) {
    return '입력한 내용: “$raw”';
  }

  @override
  String get chatHedgeNote =>
      '표현이 불확실해 보입니다(부정, 과거 또는 미래일 수 있음). 원문을 확인하고 맞을 때만 승인하세요.';

  @override
  String chatLabUnitNote(String unit) {
    return ' (단위 미입력, $unit(으)로 저장)';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return '검사 수치: $marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker: 값이 입력되지 않음';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker: 숫자가 명확하지 않음(소수점 구분?)';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker: 단위가 $unit이(가) 아님, 단위는 변환하지 않음';
  }

  @override
  String chatAskLab(String parts) {
    return '검사 기록에는 명확한 값과 단위가 필요합니다. 아무것도 저장하지 않았습니다. $parts. 예: hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => '아침';

  @override
  String get chatTimingNoon => '점심';

  @override
  String get chatTimingEvening => '저녁';

  @override
  String get chatMedKindSupplement => '보충제';

  @override
  String get chatMedKindMedication => '약';

  @override
  String get chatFreqWeekly => '매주';

  @override
  String get chatFreqDaily => '매일';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kind 계획: $name · $dose · $freq$timing · 시작: 오늘';
  }

  @override
  String chatMedExists(String name) {
    return '$name은(는) 이미 계획에 있어 다시 추가하지 않았습니다.';
  }

  @override
  String get chatHabitFreqDaily => '매일';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '주 $_temp0일';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return '새 습관: $name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return '습관 $name은(는) 이미 있어 다시 추가하지 않았습니다.';
  }

  @override
  String chatHabitDoneRow(String name) {
    return '습관 완료: $name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name은(는) 오늘 이미 체크되어 있어 아무것도 쓰지 않았습니다.';
  }

  @override
  String chatGoalRow(String title, String target) {
    return '새 목표: $title · 목표 값: $target · 영역: 생활';
  }

  @override
  String chatGoalExists(String title) {
    return '목표 $title은(는) 이미 계획에 있어 다시 추가하지 않았습니다.';
  }

  @override
  String get chatGoalNoPlan =>
      '활성 분기 계획이 없습니다. 먼저 만들어 주세요(예: create 2026 Q4 plan). 아무것도 쓰지 않았습니다.';

  @override
  String get chatGoalPlanFull => '활성 계획에 이미 목표가 4개 있어 추가하지 않았습니다.';

  @override
  String chatPlanRow(String title, String range) {
    return '분기 계획: $title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return '$year년 1–3월';
  }

  @override
  String chatQuarterRange2(int year) {
    return '$year년 4–6월';
  }

  @override
  String chatQuarterRange3(int year) {
    return '$year년 7–9월';
  }

  @override
  String chatQuarterRange4(int year) {
    return '$year년 10–12월';
  }

  @override
  String chatPlanExists(String title) {
    return '$title 계획(또는 겹치는 계획)이 이미 있어 다시 추가하지 않았습니다.';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return '감사 일기(오늘, $line번째 줄): $text';
  }

  @override
  String get chatGratitudeFull => '오늘의 감사 일기에 이미 3줄이 있어 덮어쓰지 않았습니다.';

  @override
  String get chatGratitudeExists => '그 줄은 오늘의 감사 일기에 이미 있어 다시 추가하지 않았습니다.';

  @override
  String chatMixedLife(String parts) {
    return '한 메시지에 항목이 여러 개 있어 아무것도 쓰지 않았습니다. 다음을 따로 보내 주세요: $parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name: 용량이 입력되지 않음';
  }

  @override
  String get chatAskMedNoName => '이름이 입력되지 않음';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name: 빈도가 입력되지 않음(매일 / 매주)';
  }

  @override
  String get chatAskHabitNoName => '습관 이름이 입력되지 않음';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name: 주 몇 일인가요(1-7)?';
  }

  @override
  String get chatAskHabitNotFound => '그 이름의 습관을 찾지 못했습니다';

  @override
  String get chatAskGoalNoName => '목표 이름이 입력되지 않음';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name: 목표 값이 하나의 숫자로 적혀 있지 않음(예: 책 12권)';
  }

  @override
  String get chatAskPlanNoQuarter => '어느 분기인가요? (예: create 2026 Q4 plan)';

  @override
  String get chatAskGratitudeNoText =>
      '감사 문구가 입력되지 않음(예: gratitude: my family is well)';

  @override
  String chatAskLife(String parts) {
    return '필요한 정보가 부족합니다. 아무것도 저장하지 않았습니다. $parts. 예: add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10: 지난 한 달을 떠올려 보세요. 질문 10개를 드립니다. 각각 0–4 숫자나 말로 답해 주세요($scale). 그만하려면 \"cancel\"을 입력하세요. 이는 진단이나 의학적 해석이 아닙니다.';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return '질문 $n/10: $text';
  }

  @override
  String get chatPssInvalid =>
      '답변으로 이해하지 못했습니다. 아무것도 저장하지 않았습니다. 0–4 숫자나 보기 중 하나를 입력해 주세요. 같은 질문을 다시 드립니다.';

  @override
  String get chatPssCancelled => 'PSS-10을 취소했습니다. 아무것도 저장되지 않았습니다.';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10을 완료했습니다. 합계: $total/40. 승인하시면 저장하겠습니다:';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return '문항 $n: $answer($label)';
  }

  @override
  String chatPssTotalRow(int total) {
    return '합계: $total/40(4, 5, 7, 8번 문항은 역채점)';
  }

  @override
  String get chatEditKindMed => '약/보충제 계획';

  @override
  String get chatEditKindHabit => '습관';

  @override
  String get chatEditKindGoal => '목표';

  @override
  String get chatEditKindGratitude => '감사 문구';

  @override
  String get chatEditKindWater => '물 기록';

  @override
  String get chatEditKindSleep => '수면 기록';

  @override
  String get chatEditKindExpense => '지출 기록';

  @override
  String get chatEditKindIncome => '수입 기록';

  @override
  String get chatEditKindMood => '기분 기록';

  @override
  String get chatEditKindLab => '검사 기록';

  @override
  String get chatEditKindPlan => '분기 계획';

  @override
  String get chatEditAnyKind => '수정할 수 있는 기록';

  @override
  String get chatEditBulk =>
      '일괄 삭제는 하지 않습니다. 기록을 하나씩 지정하거나(예: “delete the last medication”) 설정에서 모든 데이터를 지워 주세요. 아무것도 삭제하지 않았습니다.';

  @override
  String get chatEditLastUntracked =>
      '마지막으로 쓴 기록은 채팅에서 삭제할 수 없는 종류입니다(물, 수면, 지출, 기분, 검사 등). 다른 기록은 삭제하지 않았습니다. 해당 화면에서 삭제해 주세요. 아무것도 변경하지 않았습니다.';

  @override
  String get chatEditMulti =>
      '종류를 둘 이상 말씀하셨습니다. 어느 것인가요? 하나만 말해 주세요. 아무것도 변경하지 않았습니다.';

  @override
  String get chatEditNeedKind =>
      '무엇을 고칠까요? 종류를 적어 주세요(예: “make the goal 12”, “make the dose 10 mg”). 아무것도 변경하지 않았습니다.';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return '채팅에서 $kind을(를) 삭제할 수 없습니다. 여러 곳에 기록되어 안전하게 되돌릴 수 없기 때문입니다. 해당 화면에서 삭제해 주세요. 아무것도 변경하지 않았습니다.';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return '채팅에서 $kind을(를) 수정할 수 없습니다. 여러 곳에 기록되어 안전하게 되돌릴 수 없기 때문입니다. 해당 화면에서 수정해 주세요. 아무것도 변경하지 않았습니다.';
  }

  @override
  String chatEditNone(String kind) {
    return '이번 세션에서 채팅으로 쓴 $kind을(를) 찾지 못했습니다. 아무것도 변경하지 않았습니다.';
  }

  @override
  String chatEditChooseDelete(String list) {
    return '기록이 여러 개 있습니다. 어느 것을 삭제할까요? 번호나 이름으로 답해 주세요(취소하려면 “cancel”):\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return '기록이 여러 개 있습니다. 어느 것을 고칠까요? 번호나 이름으로 답해 주세요(취소하려면 “cancel”):\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      '선택을 이해하지 못했습니다. 아무것도 변경하지 않았습니다. 원하시면 다시 말씀해 주세요.';

  @override
  String get chatEditCancelled => '알겠습니다. 취소했습니다. 아무것도 변경하지 않았습니다.';

  @override
  String get chatEditChanged => '그 기록은 이미 없거나 그 사이에 바뀌었습니다. 건드리지 않았습니다.';

  @override
  String get chatEditHabitHasLogs =>
      '이 습관에는 체크한 날이 있어, 삭제하면 되돌릴 수 없이 함께 사라집니다. 습관 화면에서 삭제해 주세요. 건드리지 않았습니다.';

  @override
  String get chatEditGoalProgress =>
      '이 목표에는 진행 기록이 있어, 삭제하면 함께 사라집니다. 목표 화면에서 삭제해 주세요. 건드리지 않았습니다.';

  @override
  String get chatEditNeedDose =>
      '새 용량을 단위와 함께 적어 주세요(예: “make the dose 10 mg”). 아무것도 변경하지 않았습니다.';

  @override
  String get chatEditNeedNumber =>
      '새 값을 하나의 숫자로 적어 주세요(예: “make the goal 12”). 아무것도 변경하지 않았습니다.';

  @override
  String get chatEditDeleteTitle => '이 기록을 삭제할까요? 되돌릴 수 없습니다:';

  @override
  String get chatEditFixTitle => '이 변경을 확정할까요?';

  @override
  String get chatConfirmDelete => '삭제';

  @override
  String get chatConfirmFix => '변경';

  @override
  String get chatCancelEdit => '취소';

  @override
  String get chatDeletedOk => '삭제했습니다.';

  @override
  String get chatFixedOk => '변경했습니다.';

  @override
  String get chatEditNotDone => '변경된 것이 없습니다. 기록이 이미 없거나 그 사이에 바뀌었습니다.';

  @override
  String chatDelRow(String item) {
    return '삭제 대상: $item';
  }

  @override
  String get chatHealthDeleteNote =>
      '건강 데이터: 복약 계획에서 영구적으로 삭제됩니다. 이는 의학적 조언이 아닙니다. 약을 중단하기 전에 의사와 상담하세요.';

  @override
  String get chatDelTracesRow =>
      '여기서 파생된 모든 것(일일 합계, 연결된 기록)이 함께 삭제됩니다. 되돌릴 수 없습니다.';

  @override
  String get chatEditBlocked =>
      '아무것도 삭제하지 않았습니다. 같은 기록에 직접 쓴 메모나 요인이 있습니다. 해당 화면에서 삭제하세요.';

  @override
  String get chatEraseUnfinished =>
      '삭제를 시작했지만 끝나지 않았습니다. 나머지는 다음에 앱을 열 때 이어서 진행됩니다.';

  @override
  String get chatEraseNotStarted =>
      '삭제를 시작하지 못해 아무것도 삭제되지 않았습니다. 다시 시도할 수 있습니다.';

  @override
  String get chatEraseGone => '이 기록은 더 이상 없거나 이후에 변경되었습니다.';

  @override
  String chatFixRow(String item, String to) {
    return '변경 예정: $item → $to';
  }

  @override
  String get chatLifestyleCatWatch => '영화 / 드라마';

  @override
  String get chatLifestyleCatRead => '책';

  @override
  String get chatLifestyleCatPlay => '게임';

  @override
  String get chatLifestyleCatHobby => '취미';

  @override
  String get chatLifestyleStatusDone => '완료';

  @override
  String get chatLifestyleStatusProgress => '진행 중';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return '라이프스타일 목록: $category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '“$title”은(는) 이미 라이프스타일 목록에 있어 다시 추가하지 않았습니다.';
  }

  @override
  String get chatAskLifestyleTitle =>
      '제목을 알아듣지 못해 아무것도 저장하지 않았습니다. 예: Severance 봤어 · Dune 읽기 시작했어 · 취미: 체스';

  @override
  String get chatEditKindLifestyle => '라이프스타일 기록';

  @override
  String get chatEditFixLifestyleUnsupported =>
      '라이프스타일 기록은 채팅에서 고칠 수 없습니다. 삭제한 뒤 올바른 내용으로 다시 추가해 주세요. 아무것도 바꾸지 않았습니다.';

  @override
  String get backupFileUnusable =>
      '이 백업 파일을 사용할 수 없습니다. 파일을 확인하신 후 다시 시도해 주세요.';

  @override
  String get fullExportRowTitle => '내 모든 데이터 내려받기(읽을 수 있는 형식)';

  @override
  String get fullExportIntro =>
      '모든 데이터를 단순하고 읽을 수 있는 파일로 담은 ZIP 파일 하나를 받으세요. 데이터를 읽고 다른 곳으로 가져가기 위한 파일이며, 앱으로 복원할 수는 없어요.';

  @override
  String get fullExportWarning =>
      '이 파일은 암호화되어 있지 않아요. 건강 및 재정 데이터가 들어 있으니 저장 위치와 보낼 대상에 주의하세요.';

  @override
  String get fullExportButton => '파일 만들고 공유하기';

  @override
  String get fullExportWorking => '파일을 준비하고 있어요…';

  @override
  String get fullExportError => '파일을 만들지 못했어요. 바뀐 것은 없어요. 다시 시도해 주세요.';

  @override
  String get fullExportReadme =>
      'LifeOS - 내 모든 데이터의 읽을 수 있는 내보내기\n=============================\n이 ZIP은 데이터를 읽고 다른 곳으로 가져갈 수 있도록 만든, 암호화되지 않은 단순 사본입니다. 건강 및 재정 정보가 들어 있으니 신중하게 보관하세요.\n- manifest.json에는 모든 파일, 행 수, 제외된 항목과 그 이유가 나와 있습니다.\n- db/<테이블>.json: 데이터베이스 테이블마다 JSON 배열 하나.\n- boxes/<박스>.json: 앱 저장 박스마다 키와 값 쌍으로 이루어진 JSON 배열 하나.\n- 비밀 정보, 키, 캐시, 시스템 기록은 포함되지 않습니다(manifest 참조).\n- 이 파일은 앱으로 복원할 수 없습니다. 복원에는 암호화된 전송 파일을 사용하세요.\n';

  @override
  String get consentTitle => '권한';

  @override
  String get consentRequiredBadge => '이 요청에 필요해요';

  @override
  String get consentAiTitle => 'AI로 보내기';

  @override
  String get consentAiBody =>
      '내가 쓴 텍스트는 답변을 만들거나 기록으로 바꾸기 위해 LifeOS 서버를 거쳐 AI 제공업체로 전송돼요. 내가 쓴 건강 정보나 다른 민감한 정보가 들어 있을 수 있고, 미국에서 처리돼요. 보낸 뒤에는 되돌릴 수 없어요.';

  @override
  String get consentAiGrant => 'AI로 보내기 허용';

  @override
  String get consentAiWithdraw => 'AI 권한 철회';

  @override
  String get consentAiReconsent => 'AI 권한 다시 확인';

  @override
  String get consentHealthTitle => '건강 데이터';

  @override
  String get consentHealthBody => '건강 플랫폼의 데이터를 앱에서 처리하는 것을 허용해요.';

  @override
  String get consentHealthGrant => '건강 데이터 허용';

  @override
  String get consentHealthWithdraw => '건강 권한 철회';

  @override
  String get consentHealthReconsent => '건강 권한 다시 확인';

  @override
  String get consentCrashTitle => '오류 보고서';

  @override
  String get consentCrashBody => '앱이 비정상 종료되면 개인 내용이 없는 기술 보고서를 보내요.';

  @override
  String get consentCrashGrant => '오류 보고서 허용';

  @override
  String get consentCrashWithdraw => '오류 보고서 권한 철회';

  @override
  String get consentCrashReconsent => '오류 보고서 권한 다시 확인';

  @override
  String get consentExternalTitle => '외부 AI 접근';

  @override
  String get consentExternalBody => '외부 AI 도구가 내가 고른 요약에 접근하는 것을 허용해요.';

  @override
  String get consentExternalGrant => '외부 접근 허용';

  @override
  String get consentExternalWithdraw => '외부 접근 권한 철회';

  @override
  String get consentExternalReconsent => '외부 접근 권한 다시 확인';

  @override
  String get consentUsageTitle => '첫 한 달 집계';

  @override
  String get consentUsageBody =>
      'LifeOS가 첫 한 달 동안 쓸모 있는지 알아보는 데 도움이 돼요. 서버로 가는 것은 네 가지 표시뿐이에요: 처음 저장한 기록, 그리고 다음 날, 7~13일째, 30~36일째에 앱을 다시 여는지 여부이며 각각 시작한 주와 서버에 도착한 날이 함께 가요. 표시는 계정에 연결되며 최대 90일 동안 보관돼요. 첫 기록을 한 날까지 허용한 경우에만 집계돼요. 내용, 금액, 건강 데이터는 보내지 않아요. 끄면 로그인된 상태에서 앱이 다음번에 서버에 연결될 때 보낸 것이 삭제되고, 이 계정은 다시 집계되지 않아요. 앱은 어느 쪽이든 똑같이 작동해요.';

  @override
  String get consentUsageGrant => '집계 허용';

  @override
  String get consentUsageWithdraw => '집계 중지';

  @override
  String get consentUsageReconsent => '집계 다시 확인';

  @override
  String get consentNotNow => '지금은 아니요';

  @override
  String get consentStatusNotAsked => '꺼짐';

  @override
  String get consentStatusGranted => '켜짐';

  @override
  String get consentStatusWithdrawn => '철회됨';

  @override
  String get consentStatusNeedsReconsent => '문구가 바뀌었어요. 다시 확인해 주세요';

  @override
  String get consentStatusOtherAccount => '이 계정에서는 꺼짐';

  @override
  String get consentScopeFinance => '재정 텍스트';

  @override
  String get consentScopeRelationships => '관계 메모';

  @override
  String get consentAiTasksTitle => 'AI 기능';

  @override
  String get consentTaskAsk => '채팅';

  @override
  String get consentTaskJournalExtract => '일기에서 기록 만들기';

  @override
  String get consentTaskMetricsExtract => '측정값에서 기록 만들기';

  @override
  String get consentTaskOpen => '켜짐';

  @override
  String get consentTaskClosed => '꺼짐';

  @override
  String get consentExtractionNeedsBoth =>
      '이 기능은 건강과 재정 권한이 모두 필요해요. 하나라도 없으면 꺼진 채로 있어요.';

  @override
  String get consentGrantFinance => '재정 텍스트 허용';

  @override
  String get consentGrantRelationships => '관계 메모 허용';

  @override
  String get consentOutcomeSignedOut => '이 권한을 쓰려면 먼저 로그인해 주세요.';

  @override
  String get consentOutcomeStorageFailed => '선택을 저장하지 못했어요. 권한은 켜지지 않았어요.';

  @override
  String get consentOutcomeServerPending =>
      '저장했지만 서버에 닿지 못했어요. 앱을 다시 열 때, 다시 로그인할 때, 이 화면을 열 때 다시 시도해요.';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      '권한은 껐지만 기록을 저장하지 못했어요. 앱을 다시 열 때 한 번 더 확인해 주세요.';

  @override
  String get privacyConsentCardTitle => '권한';

  @override
  String get privacyConsentCardBody =>
      'LifeOS가 AI, 건강 데이터, 오류 보고서, 외부 접근으로 무엇을 할 수 있는지 보고 바꿀 수 있어요. 권한은 각각 따로이며 내가 켜기 전까지 꺼져 있어요.';

  @override
  String get privacyConsentCardButton => '권한 관리';

  @override
  String get appFailureNetworkWhat => '오프라인 상태라 인터넷에 연결하지 못했어요.';

  @override
  String get appFailureNetworkSafe => '데이터는 이 기기에 안전하게 있어요.';

  @override
  String get appFailureNetworkAction => '연결을 확인하고 다시 시도해 주세요.';

  @override
  String get appFailureSessionWhat => '세션이 종료되었어요.';

  @override
  String get appFailureSessionSafe => '여기에 저장한 내용은 사라지지 않았어요.';

  @override
  String get appFailureSessionAction => '계속하려면 다시 로그인해 주세요.';

  @override
  String get appFailureRateLimitedWhat => '짧은 시간에 요청이 너무 많았어요.';

  @override
  String get appFailureRateLimitedSafe => '데이터는 이 기기에 안전하게 있어요.';

  @override
  String get appFailureRateLimitedAction => '잠시 기다린 뒤 다시 시도해 주세요.';

  @override
  String get appFailureConflictWhat => '같은 시간에 다른 곳에서도 변경되었어요.';

  @override
  String get appFailureConflictSafe => '두 버전이 충돌했어요. 이 기기의 버전은 그대로 있어요.';

  @override
  String get appFailureConflictAction =>
      '새로고침해서 최신 버전을 확인하고, 필요하면 수정을 다시 해 주세요.';

  @override
  String get appFailureOutcomeUnknownWhat => '작업이 완료되었는지 확인하지 못했어요.';

  @override
  String get appFailureOutcomeUnknownSafe => '기록은 이 기기에 그대로 있어요.';

  @override
  String get appFailureOutcomeUnknownAction =>
      '다시 하기 전에 목록을 확인해 주세요. 이미 저장되었을 수 있어요.';

  @override
  String get appFailureStorageWhat => '이 기기의 보호된 저장소를 읽거나 쓰지 못했어요.';

  @override
  String get appFailureStorageSafe => '삭제한 것은 없어요.';

  @override
  String get appFailureStorageAction => '저장 공간을 확보하거나 앱을 다시 시작한 뒤 다시 시도해 주세요.';

  @override
  String get appFailureValidationWhat => '올바르지 않은 정보가 있어요.';

  @override
  String get appFailureValidationSafe => '아직 저장된 것도, 사라진 것도 없어요.';

  @override
  String get appFailureValidationAction => '정보를 고치고 다시 시도해 주세요.';

  @override
  String get appFailureUnknownWhat => '예상하지 못한 문제가 생겼어요.';

  @override
  String get appFailureUnknownSafe => '삭제된 것은 없지만, 마지막 변경은 저장되지 않았을 수 있어요.';

  @override
  String get appFailureUnknownAction => '앱을 다시 시작해 주세요. 계속되면 지원팀에 문의해 주세요.';

  @override
  String get consentCardTitle => '권한이 필요해요';

  @override
  String consentCardBody(String classes) {
    return '이 요청에는 다음 영역의 데이터가 포함돼 있어요: $classes. 보내기 전에 먼저 허용해 주세요.';
  }

  @override
  String get consentCardOpen => '권한 열기';

  @override
  String get consentCardClassNormal => '일반';

  @override
  String get consentCardClassHealth => '건강';

  @override
  String get consentCardClassFinance => '재정';

  @override
  String get consentCardClassRelationships => '인간관계';

  @override
  String get settingsGroupAccount => '계정';

  @override
  String get settingsGroupMyData => '내 데이터';

  @override
  String get settingsGroupPrivacyConsent => '개인정보 및 동의';

  @override
  String get settingsGroupAppearanceLanguage => '화면 및 언어';

  @override
  String get settingsGroupSubscription => '구독';

  @override
  String get nehirTabToday => '오늘';

  @override
  String get nehirTabDiscover => '탐색';

  @override
  String get nehirTabInsights => '인사이트';

  @override
  String get nehirTabMe => '나';

  @override
  String get nehirZoomLabel => '보기';

  @override
  String get nehirZoomDay => '일';

  @override
  String get nehirZoomWeek => '주';

  @override
  String get nehirZoomMonth => '월';

  @override
  String get nehirTodayButton => '오늘';

  @override
  String get nehirGoToDate => '날짜로 이동';

  @override
  String get nehirPastInfo => '지난 날: 보기 전용이에요. 완료/건너뛰기는 오늘만 사용할 수 있어요.';

  @override
  String get nehirFutureInfo => '다가올 날: 보기 전용이에요. 완료/건너뛰기는 오늘만 사용할 수 있어요.';

  @override
  String get nehirStatusPlanned => '예정';

  @override
  String get nehirStatusDetected => '감지됨 · 확인 대기';

  @override
  String get nehirStatusConfirmed => '확인됨';

  @override
  String get nehirStatusDone => '완료됨';

  @override
  String get nehirStatusDevice => '기기에서';

  @override
  String get nehirStatusSkipped => '건너뜀';

  @override
  String get nehirStatusPrefix => '상태';

  @override
  String get nehirComplete => '완료';

  @override
  String get nehirSkip => '건너뛰기';

  @override
  String get nehirGroupUntimed => '시간 무관';

  @override
  String get nehirEmptyDay => '이 날 기록이 없어요';

  @override
  String get nehirEmptyDayHint => '루틴을 추가하거나 기록을 확인하면 여기에 나타나요.';

  @override
  String get nehirEmptyWeek => '이번 주 기록이 없어요';

  @override
  String get nehirLoadError => '기록을 읽을 수 없어요';

  @override
  String get nehirSourceManual => '직접 입력';

  @override
  String get nehirSourceImport => '가져옴';

  @override
  String get nehirSourceHealth => '건강 데이터';

  @override
  String get nehirSourceCalendar => '캘린더';

  @override
  String get nehirSourcePhoto => '사진';

  @override
  String get nehirSourceAi => '텍스트에서 분석';

  @override
  String get nehirSourcePrefix => '출처';

  @override
  String get nehirRoutineSource => '루틴';

  @override
  String get nehirAreasTitle => '영역';

  @override
  String get nehirAreaFinance => '재정';

  @override
  String get nehirAreaHealth => '건강';

  @override
  String get nehirAreaEducation => '학업과 일';

  @override
  String get nehirAreaLife => '생활';

  @override
  String get nehirAreaAssets => '자산';

  @override
  String get nehirKindExpense => '지출';

  @override
  String get nehirKindIncome => '수입';

  @override
  String get nehirKindWater => '물';

  @override
  String get nehirKindSleep => '수면';

  @override
  String get nehirKindCaffeine => '카페인';

  @override
  String get nehirKindWorkout => '운동';

  @override
  String get nehirKindSteps => '걸음 수';

  @override
  String get nehirKindMood => '기분';

  @override
  String get nehirKindBill => '청구서';

  @override
  String get nehirKindAppointment => '약속';

  @override
  String get nehirKindWarranty => '보증';

  @override
  String get nehirKindReceipt => '영수증';

  @override
  String get nehirKindUnknown => '알 수 없음';

  @override
  String get nehirInputHint => '말하거나 물어보세요…';

  @override
  String get nehirSend => '보내기';

  @override
  String get nehirNotUnderstood =>
      '이해하지 못했어요. 기록(예: \"450 TL at the market today\")이나 질문(예: \"my bills in the next 14 days?\")을 입력해 보세요.';

  @override
  String get nehirOutOfScope =>
      '기기 안의 기록으로는 답할 수 없어요. 확인된 청구서, 약속, 보증만 물어볼 수 있어요.';

  @override
  String get nehirClose => '닫기';

  @override
  String get nehirAnswerSources => '근거 기록';

  @override
  String get nehirAskedLabel => '내 질문';

  @override
  String get nehirNoWriteNote => '질문은 저장되지 않았어요.';

  @override
  String nehirPendingTitle(int n) {
    return '확인 대기 $n건';
  }

  @override
  String get nehirPendingNote =>
      '초안은 기록이 아니에요. 확인하기 전에는 어떤 요약에도 들어가지 않아요. 앱을 닫아도 남아 있어요.';

  @override
  String get nehirUnderstood => '이해한 내용';

  @override
  String get nehirFieldKind => '종류';

  @override
  String get nehirFieldAmount => '금액';

  @override
  String get nehirFieldDate => '날짜';

  @override
  String get nehirDateMissing => '날짜? (선택 안 됨)';

  @override
  String get nehirDateAskHint => '이 종류에는 날짜가 필요해요. 수정에서 선택하세요.';

  @override
  String get nehirDateIsSelectedDay => '선택한 날';

  @override
  String get nehirTimeNote => '시간은 따로 저장되지 않고 원문에 남아요.';

  @override
  String get nehirConfirm => '확인';

  @override
  String get nehirFix => '수정';

  @override
  String get nehirDiscard => '버리기';

  @override
  String get nehirCheckedLabel => '확인했고 맞아요';

  @override
  String get nehirLowConfidence => '신뢰도가 낮아요. 금액과 날짜를 확인하세요.';

  @override
  String get nehirDetectedNotDone => '감지만 되었어요. 확인하기 전에는 기록이 아니에요.';

  @override
  String get nehirTwinTitle => '비슷한 기록이 이미 있어요.';

  @override
  String get nehirTwinAdd => '그래도 추가';

  @override
  String get nehirSavedDuplicate => '이미 있는 기록이라 다시 쓰지 않았어요.';

  @override
  String get nehirRejectedWrite => '저장하지 못했어요(값이 올바르지 않음). 아무것도 저장되지 않았어요.';

  @override
  String get nehirCurrencyMismatch => '통화가 프로필과 달라요. 아무것도 저장되지 않았어요.';

  @override
  String nehirCurrencyUnclear(String button) {
    return '통화를 알 수 없어요(지원: TRY, USD, EUR). 저장되지 않아요. $button에서 텍스트를 바꾸세요.';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return '텍스트는 $textCode, 프로필은 $profileCode예요. 단위를 바꾸지 않으면 저장되지 않아요. $button에서 금액이나 텍스트를 바꾸세요.';
  }

  @override
  String get nehirWriteError => '오류가 발생해 기록을 되돌렸어요.';

  @override
  String get nehirSavedOk => '저장했어요.';

  @override
  String get nehirFutureMeasureNote =>
      '다가올 날에는 기록 없이 계획만 둘 수 있어요. 실제 지출이나 측정값은 다가올 날에 저장되지 않아요. 오늘이나 지난 날을 선택하세요.';

  @override
  String nehirWillBeSavedOn(String target) {
    return '$target에 저장돼요.';
  }

  @override
  String get nehirFixTitle => '기록 수정';

  @override
  String get nehirAmountField => '금액 / 값';

  @override
  String get nehirPickDate => '날짜 선택';

  @override
  String get nehirSave => '저장';

  @override
  String get nehirInvalidAmount => '올바른 숫자를 입력하세요.';

  @override
  String get nehirDetailTitle => '기록 상세';

  @override
  String get nehirDetailRaw => '원문';

  @override
  String get nehirDetailConfirmedAt => '확인 시각';

  @override
  String get nehirDetailConfidence => '신뢰도';

  @override
  String get nehirDetailEdits => '수정 기록';

  @override
  String get nehirDetailNoEdits => '수정 없음';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count건',
      one: '1건',
      zero: '기록 없음',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '약 $seconds초 뒤에 다시 시도해 주세요.',
      one: '약 $seconds초 뒤에 다시 시도해 주세요.',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '약 $minutes분 뒤에 다시 시도해 주세요.',
      one: '약 $minutes분 뒤에 다시 시도해 주세요.',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water, ${amount}ml';
  }

  @override
  String get smartQuestionTitle => '질문 하나';

  @override
  String smartQuestionShift(String metric) {
    return '오늘 ‘$metric’은(는) 평소와 다르게 보입니다. 채팅에서 메모를 남길 수 있습니다.';
  }

  @override
  String smartQuestionGap(String metric) {
    return '‘$metric’ 기록은 대부분의 날에 있는데 오늘은 아직 없습니다. 채팅에서 추가할 수 있습니다.';
  }

  @override
  String get smartQuestionAnswer => '채팅 열기';

  @override
  String get smartQuestionDismiss => '나중에';

  @override
  String smartQuestionDraft(String metric) {
    return '오늘 $metric';
  }

  @override
  String get guestMemoryTitle => '게스트 영역의 기억을 내 계정으로 옮길까요?';

  @override
  String get guestMemoryWhat =>
      '로그인하지 않고 이 휴대폰을 사용하는 동안 LifeOS가 게스트 영역에 기억을 만들었습니다. 기록에서 나온 메모, 메모 사이의 연결, 나에 관한 정보와 분석입니다.';

  @override
  String guestMemoryCount(int count) {
    return '옮길 수 있는 항목: $count개';
  }

  @override
  String guestMemoryStaying(int count) {
    return '계정에 같은 것에 대한 별도의 기록이 있거나 계정의 기억이 가득 차서 게스트 영역에 남는 항목: $count개.';
  }

  @override
  String get guestMemoryToThisAccount => '옮길 곳: 이 계정';

  @override
  String guestMemoryToAccount(String account) {
    return '옮길 곳: $account';
  }

  @override
  String get guestMemoryYesMeans =>
      '옮기면 이 계정에만 속하고 게스트 영역에서는 사라집니다. 되돌릴 수 없습니다.';

  @override
  String guestMemoryNoMeans(String screen) {
    return '따로 두면 아무것도 바뀌지 않습니다. 나중에 설정의 ‘$screen’에서 옮길 수 있습니다.';
  }

  @override
  String get guestMemoryMoneyStays =>
      '돈 기록은 어느 쪽을 선택해도 게스트 영역에 남습니다. 기억에 있는 돈에 관한 정보는 기억과 함께 옮겨집니다.';

  @override
  String get guestMemoryRecordsHere =>
      '게스트 영역에 프로필, 일기, 건강 기록이 있었다면 이미 이 계정에 속해 있습니다.';

  @override
  String get guestMemoryRecordsStay => '게스트 영역의 프로필, 일기, 건강 기록은 게스트 영역에 남습니다.';

  @override
  String get guestMemoryKeep => '따로 두기';

  @override
  String get guestMemoryMove => '내 계정으로 옮기기';

  @override
  String get guestMemoryMoved => '게스트 영역의 기억을 내 계정으로 옮겼습니다.';

  @override
  String get guestMemoryUnfinished => '아직 다 옮기지 못했습니다. LifeOS가 알아서 마무리합니다.';

  @override
  String get guestMemoryNotMoved => '아무것도 옮기지 않았습니다. 설정에서 다시 시도할 수 있습니다.';

  @override
  String get guestMemoryCardTitle => '게스트 영역의 기억';

  @override
  String pw2TermsPricePeriod(String price) {
    return '월 $price';
  }

  @override
  String get pw2TermsRenewal => '취소할 때까지 매월 자동으로 갱신됩니다.';

  @override
  String get pw2TermsTrialEnd =>
      '스토어에서 무료 체험을 제공하는 경우, 제때 취소하지 않으면 종료 시 유료 월간 구독으로 전환됩니다. App Store에서는 종료 최소 24시간 전에, Google Play에서는 종료 전에 취소하세요.';

  @override
  String get pw2TermsCancel =>
      'App Store 또는 Google Play의 구독 메뉴에서 언제든지 취소할 수 있습니다. 앱을 제거해도 구독은 취소되지 않습니다.';

  @override
  String get pw2TermsImmediateStart =>
      '구매하면 Premium을 즉시 시작하도록 요청하는 것입니다. 법률에서 정한 경우 이후에는 청약 철회권을 행사하지 못할 수 있습니다. 강행 법규상 권리는 영향을 받지 않습니다.';

  @override
  String aiDailyLimitNote(int count) {
    return 'AI 요청은 하루 최대 $count회입니다.';
  }

  @override
  String get rk1Title => '복구 코드';

  @override
  String get rk1Why => '이 코드가 있으면 이전 휴대폰이 없어도 새 휴대폰에서 동기화된 데이터를 열 수 있습니다.';

  @override
  String get rk1Keep =>
      '코드를 종이에 적어 휴대폰과 다른 곳에 보관하세요. 이 휴대폰 없이도 열 수 있는 비밀번호 관리 앱도 괜찮습니다.';

  @override
  String get rk1Avoid =>
      '스크린샷을 찍거나, 이 휴대폰의 메모에 저장하거나, 다른 사람에게 보내지 마세요. 저희 팀의 누구도 이 코드를 묻지 않습니다.';

  @override
  String get rk1Lost =>
      '코드를 잃어버렸지만 사용 중인 휴대폰 중 하나에서 데이터가 아직 열린다면, 그 휴대폰에서 새 코드를 만드세요. 그런 휴대폰도 없다면 동기화된 데이터는 아무도 열 수 없고, 저희도 열 수 없습니다.';

  @override
  String get rk1Seen =>
      '누군가 이전 코드를 봤을 수 있습니다. 이 새 코드가 이전 코드를 대신합니다. 앞으로 동기화하는 데이터는 이전 코드로 열 수 없습니다. 적어도 일주일 동안은 이전 코드와 계정 로그인이 함께 있으면 오늘 이전에 동기화된 데이터를 여전히 열 수 있으니, 로그인 정보를 안전하게 지키세요. 다른 휴대폰은 로그아웃되며, 다시 승인할 때까지 동기화를 멈춥니다. 누군가 이미 복사한 데이터는 되돌릴 수 없습니다.';

  @override
  String get rk1Confirm => '올바르게 적었는지 확인할 수 있도록 코드를 한 번 더 입력하세요.';

  @override
  String get rk1Invalid => '복구 코드가 아닌 것 같습니다. 확인하고 다시 시도하세요.';

  @override
  String get rk1Newer =>
      '이 코드는 더 새로운 버전의 LifeOS에서 만들어졌습니다. 이 휴대폰의 앱을 업데이트하고 다시 시도하세요.';

  @override
  String get syncNeedsPairing =>
      '계정에 이미 암호화된 데이터가 있습니다. 이 휴대폰에서 열려면 이미 동기화 중인 휴대폰에서 이 휴대폰을 승인하거나 복구 코드를 입력하세요. 아무것도 변경되거나 전송되지 않았습니다.';

  @override
  String get syncRootConflict =>
      '이 휴대폰에는 계정과 다른 키가 있습니다. 아무것도 덮어쓰지 않도록 동기화를 멈췄습니다. 이 휴대폰의 데이터는 그대로 남아 있습니다.';

  @override
  String get pairingCompareTitle => '새 휴대폰을 추가할까요?';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '‘$device’에서 동기화된 데이터를 열려고 합니다. 그 휴대폰에도 같은 코드가 표시될 때만 허용하세요: $code';
  }

  @override
  String get pairingRefusedUsed => '이 요청은 이미 사용되었습니다. 새 휴대폰에서 다시 시작하세요.';

  @override
  String get pairingRefusedExpired => '이 요청은 만료되었습니다. 새 휴대폰에서 다시 시작하세요.';

  @override
  String get pairingRefusedChanged =>
      '이 요청의 내용이 바뀌어 아무것도 공유되지 않았습니다. 새 휴대폰에서 다시 시작하세요.';

  @override
  String get pairingRefusedForeign => '이 요청은 다른 계정의 요청입니다.';

  @override
  String get pairingRefusedRepeated => '이 휴대폰은 이미 동기화된 데이터에 접근할 수 있습니다.';

  @override
  String get pairingRefusedNotConfirmed => '코드가 확인되지 않아 아무것도 공유되지 않았습니다.';

  @override
  String get aiSourceFieldAmount => '금액';

  @override
  String get aiSourceFieldCurrency => '통화';

  @override
  String get aiSourceFieldUnit => '단위';

  @override
  String get aiSourceFieldType => '종류';

  @override
  String get aiSourceFieldPerson => '사람';

  @override
  String get aiSourceFieldDay => '날짜';

  @override
  String get aiSourceFieldTime => '시간';

  @override
  String aiSourceNotInText(String field) {
    return '$field: 입력한 글에 없어요';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '$field 확인: $value';
  }

  @override
  String get aiSourceRefused => '저장하지 않아요: 이 부분은 어시스턴트에게 내리는 지시예요';

  @override
  String get routePlanNotSaved =>
      '계획처럼 보여서 아무것도 저장하지 않았습니다. 실제로 일어난 뒤에 다시 적어 주세요.';

  @override
  String get routeNegationNotSaved => '일어나지 않았다고 해서 아무것도 저장하지 않았습니다.';

  @override
  String get routeChangeAsk =>
      '이전 기록을 바꾸려면 그 기록을 열어 수정하거나 삭제해 주세요. 새로 저장한 것은 없습니다.';

  @override
  String get routeQuestionOffline =>
      'AI가 꺼져 있을 때는 질문에 답할 수 없습니다. 질문에서는 아무것도 저장하지 않았습니다.';

  @override
  String get storyWorkoutCardio => '유산소';

  @override
  String get storyWorkoutStretch => '스트레칭';

  @override
  String get storyWorkoutStrength => '근력';

  @override
  String get storyWorkoutOther => '기타 운동';

  @override
  String get storyMealBreakfast => '아침';

  @override
  String get storyMealLunch => '점심';

  @override
  String get storyMealDinner => '저녁';

  @override
  String get storyMealSnack => '간식';

  @override
  String get storyBodyWeight => '체중';

  @override
  String get storyBodyFat => '체지방률';

  @override
  String get storyBodyWaist => '허리';

  @override
  String get storyBodyHips => '엉덩이';

  @override
  String get storyBodyChest => '가슴';

  @override
  String get storyBodyNeck => '목';

  @override
  String get storyVitalsPulse => '맥박';

  @override
  String get storyVitalsRestingPulse => '안정 시 맥박';

  @override
  String get storyVitalsPressure => '혈압';

  @override
  String get srcStateNotConnected => '연결되지 않음';

  @override
  String get srcStateReading => '읽는 중…';

  @override
  String get srcStateOk => '읽음';

  @override
  String get srcStatePartial => '일부만 읽음: 허용되지 않은 유형이 있습니다';

  @override
  String get srcStateRefused => '접근 거부됨';

  @override
  String get srcStateRevoked => '접근 철회됨';

  @override
  String get srcStateCancelled => '취소됨';

  @override
  String get srcStateError => '읽을 수 없음';

  @override
  String get srcStatePaused => '일시 중지됨';

  @override
  String get srcNeverRead => '아직 읽지 않음';

  @override
  String srcLastRead(String time) {
    return '마지막 읽기: $time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return '새 항목 $newCount · 이미 저장됨 $known · 확인 필요 $conflicts · 읽지 못함 $rejects';
  }

  @override
  String srcUndone(int count) {
    return '직접 취소한 항목: $count';
  }

  @override
  String get srcReadNow => '지금 읽기';

  @override
  String get srcPause => '일시 중지';

  @override
  String get srcForget => '잊기';

  @override
  String get storyTrackerExists => '이 이름의 측정이 이미 있습니다. 새로 추가되는 것은 없습니다.';

  @override
  String get storyTrackerUnitDiffers => '이 이름의 측정은 다른 단위를 사용합니다. 단위를 확인하세요.';

  @override
  String get storyTrackerUnchecked => '지금은 측정을 읽을 수 없어 이 항목을 아직 추가할 수 없습니다.';

  @override
  String get storyTrackerLimit => '활성 측정 수에 도달했습니다. 다른 측정을 추가하려면 하나를 보관하세요.';

  @override
  String storyBubbleExample(String text) {
    return '예시, 아무것도 저장되지 않음: $text';
  }

  @override
  String get storyBubbleClose => '제안 닫기';

  @override
  String get storyOriginTitle => '내가 쓴 말에서';

  @override
  String get storyOriginSaid => '내가 쓴 말 그대로';

  @override
  String get storyOriginFromSource => '연결된 소스에서';

  @override
  String get storyOriginInferred => '일부 값은 앱이 채웠어요';

  @override
  String get storyOriginComputed => '앱이 다른 기록으로 만들었어요';

  @override
  String get storyOriginUnconfirmed => '묻지 않고 저장됨';

  @override
  String get storyRoutineStateDone => '완료';

  @override
  String get storyRoutineStateSkipped => '건너뜀';

  @override
  String get storyRoutineFreqDaily => '매일';

  @override
  String get storyRoutineFreqWeekdays => '평일';

  @override
  String get storyRoutineFreqDays => '특정 요일';

  @override
  String get storyRoutineMinutesRange => '분은 1에서 1440 사이의 정수여야 합니다.';

  @override
  String get storyRoutineTimeNotATime => '시각이 아닙니다.';

  @override
  String get storyRoutineDaysAsked => '어떤 요일인가요?';

  @override
  String get storyRoutineWhich => '어떤 루틴인가요? 내 루틴 중 이 말과 맞는 것이 없습니다.';

  @override
  String get stripSave => '저장';

  @override
  String get stripDrop => '버리기';

  @override
  String get stripFix => '수정';

  @override
  String get stripUndo => '실행 취소';

  @override
  String get stripSaveAgain => '다시 저장';

  @override
  String get stripSaved => '저장됨';

  @override
  String get stripSavedWithoutAsking => '묻지 않고 저장됨';

  @override
  String get stripDropped => '버림, 아무것도 저장하지 않음';

  @override
  String get stripUndone => '취소됨';

  @override
  String get stripRefused => '저장하지 않음: 이 값은 말씀하신 내용이 아니라 지시에서 나왔습니다.';

  @override
  String get stripFailed => '아직 저장되지 않았습니다. 다시 시도하세요. 두 번 저장되지 않습니다.';

  @override
  String get stripAsked => '말하지 않음';

  @override
  String stripCheckField(String field) {
    return '$field 확인';
  }

  @override
  String stripOtherReading(int n, int m) {
    return '다른 해석 ($n/$m)';
  }

  @override
  String stripAlreadySaved(String summary) {
    return '이미 저장됨: $summary';
  }

  @override
  String get stripKeepExisting => '저장된 것 유지';

  @override
  String get stripKeepBoth => '둘 다 유지';

  @override
  String get stripReplace => '바꾸기';

  @override
  String get stripCurrencyUnclear => '통화가 분명하지 않아 저장하지 않았습니다.';

  @override
  String stripFromSource(String source) {
    return '$source에서';
  }

  @override
  String get stripNoteDuplicate => '이미 한 번 저장되었습니다. 새로 저장하지 않았습니다.';

  @override
  String get stripNoteForeignOwner => '지금 다른 계정이 열려 있습니다. 아무것도 바뀌지 않았습니다.';

  @override
  String get stripNoteNoGate =>
      '이 휴대폰에서는 여기서 저장하는 기능이 아직 준비되지 않았습니다. 아무것도 저장하지 않았습니다.';

  @override
  String get stripNoteInterfered => '저장 후 이 기록이 바뀌었습니다. 취소하지 않았습니다.';

  @override
  String get stripNoteExpired => '여기서 취소하기에는 너무 늦었습니다.';

  @override
  String get stripNoteRejected => '올바르지 않은 값이 있어 저장하지 않았습니다.';

  @override
  String get stripNoteNotUnderstood => '이해하지 못했습니다. 아무것도 저장하지 않았습니다.';

  @override
  String get stripKindExpense => '지출';

  @override
  String get stripKindMeasure => '측정';

  @override
  String get stripKindPerson => '사람';

  @override
  String get stripFieldPersonName => '이름';

  @override
  String get stripFieldPersonCard => '어느 사람인가요?';

  @override
  String get stripPersonNew => '새로운 사람';

  @override
  String get stripFieldAmount => '금액';

  @override
  String get stripFieldDay => '날짜';

  @override
  String get stripFieldTime => '시간';

  @override
  String get stripFieldValue => '값';

  @override
  String get stripFieldNote => '메모';

  @override
  String get stripCurrency => '통화';

  @override
  String get stripInvalid => '올바른 값이 아닙니다.';

  @override
  String get stripFixCancel => '취소';

  @override
  String get stripFixDone => '완료';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '취소됨: 기록 $n개를 되돌렸습니다.',
      one: '취소됨: 기록 1개를 되돌렸습니다.',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => '다시 보내기';

  @override
  String chatPendingMaybeSaved(String text) {
    return '이 메모는 이미 저장되었을 수 있습니다(저장 중에 앱이 닫혔습니다): \"$text\". 확인한 뒤 다시 보내거나 삭제하세요.';
  }

  @override
  String get stripKeepSeparately => '따로 두기';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return '규칙: $pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return '이 단어가 들어간 저장된 거래: $matching건. 이미 이 분류에 있음: $already건.';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return '다른 분류에 있어 검토용으로 그대로 둔 항목: $count건';
  }

  @override
  String get storyFinanceRuleNewOnly => '새 거래에만 이 분류가 붙습니다. 저장된 거래는 바뀌지 않습니다.';

  @override
  String get storyFinanceRuleNoPreview =>
      '아직 저장되지 않았습니다. 먼저 이 규칙의 미리보기를 확인하세요.';

  @override
  String get storyFinanceRuleConflict =>
      '이 단어는 이미 다른 분류로 갑니다. 먼저 규칙을 하나만 남기세요.';

  @override
  String get storyFinanceRuleTooGeneral =>
      '가게나 메모의 단어를 적어 주세요. 모든 거래에 맞는 규칙은 만들지 않습니다.';

  @override
  String storyBudgetTitle(String category, String amount) {
    return '예산: $category · 월 $amount';
  }

  @override
  String get storyBudgetLimitOnly => '한도만 저장됩니다. 지출은 내 거래 내역에서 계산됩니다.';

  @override
  String get storyBudgetMonthOnly =>
      '예산은 월 단위로 저장됩니다. 월 금액을 입력하세요. 대신 환산하지 않습니다.';

  @override
  String storyBudgetExists(String category) {
    return '$category에는 이미 예산이 있습니다. 바꾸거나 유지하세요. 두 번째 예산은 만들지 않습니다.';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return '저축 목표: $name · $amount';
  }

  @override
  String get storyFinanceGoalApart => '인생 목표가 아니라 돈 목표에 저장됩니다.';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return '이 목표는 $currency(으)로 관리됩니다. 다른 통화로는 바꾸지 않으며 아무것도 환산하지 않습니다.';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$name에는 이미 저축 목표가 있습니다. 바꾸거나 그대로 두세요. 두 번째는 만들지 않습니다.';
  }

  @override
  String get storyCategoryExists => '이 이름의 카테고리가 이미 있습니다. 새로 추가되는 것은 없습니다.';

  @override
  String get storyCategoryUnchecked => '지금은 카테고리를 읽을 수 없어 이 항목을 아직 추가할 수 없습니다.';

  @override
  String get storyCategoryLimit =>
      '활성 카테고리 수에 도달했습니다. 다른 카테고리를 추가하려면 하나를 보관하세요.';

  @override
  String get storyPlanCategoryNotFound =>
      '이 이름의 카테고리가 없습니다. 계획은 이미 있는 카테고리에만 추가됩니다.';

  @override
  String get storyPlanUnchecked => '지금은 카테고리와 계획을 읽을 수 없어 이 계획을 아직 추가할 수 없습니다.';

  @override
  String get storyPlanExists => '이 계획이 이미 있습니다. 새로 추가되는 것은 없습니다.';

  @override
  String get settingsDeleteNotDoneTitle => '계정 삭제가 확인되지 않았습니다';

  @override
  String get settingsDeleteNotDoneBody =>
      '서버에서 삭제하지 못했거나 삭제를 확인할 수 없습니다. 이 휴대폰의 기록은 지워지지 않았습니다. 외부 데이터 서비스용으로 직접 입력한 키만 삭제되었으니, 사용 중이라면 다시 추가하세요. 서버의 계정과 데이터도 아마 그대로 있을 것입니다. 단, 연결이 끊기거나 응답이 도착하기 전에 서버가 이미 전부 또는 일부를 삭제한 경우는 예외입니다. 나중에 다시 시도하세요. 계속 실패하면 지원팀에 문의하세요.';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      '삭제를 확인할 수 없습니다. 이 휴대폰의 데이터는 그대로 남습니다. 서버가 삭제를 확인하기 전에는 아무것도 지워지지 않으며, 이 계정에 로그인한 상태라면 앱이 다음에 시작할 때 다시 확인합니다. 다시 시도하세요. 외부 데이터 서비스를 위해 직접 입력한 키는 이미 삭제되었을 수 있습니다.';

  @override
  String get ageGateEraseGuestData => '이 휴대폰의 내 데이터 지우기';

  @override
  String get guestEraseDialogTitle => '이 휴대폰의 데이터 지우기';

  @override
  String get guestEraseDialogIntro =>
      '로그인하지 않았습니다. 계정이 있다면 그대로 남습니다. 계정을 삭제하려면 먼저 로그인하세요. 기록은 이 휴대폰에만 있습니다. 기록을 지우면:';

  @override
  String get guestEraseDialogBulletRecords =>
      '• 이 휴대폰의 앱 기록과 외부 데이터 서비스를 위해 직접 입력한 키가 지워집니다.';

  @override
  String get guestEraseDialogBulletBackups =>
      '• 이 휴대폰에 있는 앱 자체 백업도 지워질 수 있습니다.';

  @override
  String get guestEraseButton => '지우기';

  @override
  String get guestErasedSnack => '이 휴대폰의 기록을 지웠습니다.';

  @override
  String get guestEraseFailedSnack =>
      '지우기가 완료되지 않았습니다. 데이터 일부가 이미 지워졌을 수 있습니다. 다시 시도하세요.';

  @override
  String get settingsDeleteOtherAccountNow =>
      '지금 다른 계정으로 로그인되어 있어 삭제가 계속되지 않았습니다.';

  @override
  String get settingsDeleteStoppedBody =>
      '계정이 서버에서 삭제되었습니다. 하지만 이 휴대폰의 기록 지우기는 끝나지 않았습니다. 읽을 수 없는 기록이 있을 수 있습니다. 먼저 다시 시도하세요. 또 멈추면 이 휴대폰에 있는 앱의 모든 데이터를 지울 수 있습니다.';

  @override
  String get settingsEraseEverythingButton => '이 휴대폰의 모든 것 지우기';

  @override
  String get settingsEraseEverythingIntro =>
      '앱이 이 휴대폰에 보관하는 모든 것이 지워지고 앱이 설정부터 다시 시작합니다. 휴대폰의 다른 것은 건드리지 않습니다.';

  @override
  String get settingsEraseEverythingOthers =>
      '• 게스트 영역과 이 휴대폰에서 사용한 다른 계정의 기록이 있으면 함께 지워집니다. 이 휴대폰에만 있는 기록은 되돌릴 수 없습니다.';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return '구독: $name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal => '예정된 갱신이며 결제가 아닙니다. 지출로 계산하지 않습니다.';

  @override
  String storySubscriptionExists(String name) {
    return '$name은(는) 이미 저장되어 있습니다. 금액과 날짜를 바꾸거나 그대로 두세요. 두 번째는 만들지 않습니다.';
  }

  @override
  String get storySubscriptionNoDay => '결제일을 말하지 않았습니다. 입력할 때까지 비워 둡니다.';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return '보유 자산: $name · $quantity';
  }

  @override
  String get storyPortfolioToldValue =>
      '직접 말한 금액입니다. LifeOS는 시장 가격을 조회하지 않습니다.';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return '포트폴리오는 $currency(으)로 관리됩니다. 금액을 $currency(으)로 입력하세요. 아무것도 환산하지 않습니다.';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name은(는) 이미 포트폴리오에 있습니다. 말한 내용으로 바꾸거나 유지하세요. 두 번째는 만들지 않습니다.';
  }

  @override
  String storyAssetThingTitle(String name) {
    return '새 물건: $name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name 보증 기간: $date까지';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name 알림: $due';
  }

  @override
  String get storyAssetChooseThing => '어느 물건인가요? 하나를 고를 때까지 아무것도 저장되지 않습니다.';

  @override
  String get storyAssetNoThing => '맞는 물건이 없습니다. 먼저 물건을 추가하세요. 아무것도 저장되지 않았습니다.';

  @override
  String storyAssetOneReminder(String name) {
    return '$name에 이미 이 알림이 있습니다. 날짜를 바꾸거나 그대로 두세요. 두 번째 알림은 만들어지지 않습니다.';
  }

  @override
  String get storyStudyTypeCourse => '강좌';

  @override
  String get storyStudyTypeBook => '책';

  @override
  String get storyStudyNameTooLong => '이름이 너무 깁니다. 80자 이하로 입력하세요.';

  @override
  String get srcErrSignRule => '이 명세서가 나가는 돈을 어떻게 표시하는지 선택하세요: 마이너스 또는 플러스.';

  @override
  String get srcErrCurrency => '이 명세서의 통화를 선택하세요.';

  @override
  String get srcErrEncrypted => '이 파일은 비밀번호로 보호되어 있습니다. 아무것도 읽지 않았습니다.';

  @override
  String get srcErrNotStatement => '이 파일을 명세서로 읽을 수 없습니다. 아무것도 바뀌지 않았습니다.';

  @override
  String get srcErrNoTextPdf => '이 PDF에는 텍스트가 없으며 스캔본으로 보입니다. 아무것도 읽지 않았습니다.';

  @override
  String get srcErrTooLarge => '이 파일은 너무 큽니다. 아무것도 읽지 않았습니다.';

  @override
  String get srcErrAccount => '이 명세서가 어느 계좌의 것인지 선택하세요.';

  @override
  String get srcErrDateOrder => '이 명세서의 날짜가 어떻게 쓰였는지 선택하세요: 일 먼저 또는 월 먼저.';

  @override
  String get storyTaskStateOpen => '할 일';

  @override
  String get storyTaskStateDone => '완료';

  @override
  String get storyTaskDayPast => '이 날짜는 작성한 날보다 이전입니다. 그날이나 그 이후 날짜를 선택하세요.';

  @override
  String get storyTaskDayWeek => '이 날짜는 말한 주에 속하지 않습니다. 그 주의 날짜를 선택하세요.';

  @override
  String get storyTaskCloseOnly => '열려 있는 할 일 중 하나를 끝내는 경우에만 저장됩니다.';

  @override
  String get recordsPdfButton => '읽기 쉬운 PDF 만들기';

  @override
  String get recordsPdfHint =>
      '또는 모든 기록을 하나의 PDF로 받아 읽거나 인쇄하세요. 종류와 날짜별로 묶이며, 무료이고 암호화되지 않습니다. PDF의 제목은 영어이며 한국어 글자는 표시되지 않을 수 있습니다. ZIP 내보내기에는 모든 내용이 그대로 들어 있습니다.';

  @override
  String get recordsPdfExportRow => '모든 기록의 읽기 쉬운 PDF (무료)';

  @override
  String get recordsPdfTitle => '내 기록';

  @override
  String get recordsPdfFileIntro =>
      '이 파일에는 LifeOS의 내 기록이 들어 있습니다. 암호화되어 있지 않으니 안전한 곳에 보관하세요.';

  @override
  String recordsPdfCreatedOn(String date) {
    return '만든 날짜 $date';
  }

  @override
  String get recordsPdfContents => '목차';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count개',
      one: '기록 $count개',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => '프로필';

  @override
  String get recordsPdfGroupToday => '하루, 메모, 요약';

  @override
  String get recordsPdfGroupRoutines => '루틴과 습관';

  @override
  String get recordsPdfGroupGoals => '목표';

  @override
  String get recordsPdfGroupHealth => '건강';

  @override
  String get recordsPdfGroupNutrition => '영양';

  @override
  String get recordsPdfGroupEducation => '학습';

  @override
  String get recordsPdfGroupFinance => '돈';

  @override
  String get recordsPdfGroupBelongings => '소지품과 차량';

  @override
  String get recordsPdfGroupMemory => '기억';

  @override
  String get recordsPdfGroupRecords => '기록';

  @override
  String get recordsPdfGroupSettings => '설정';

  @override
  String get recordsPdfGroupHistory => '기록 내역과 보관된 사본';

  @override
  String get recordsPdfGroupOther => '기타 기록';

  @override
  String get recordsPdfNoDate => '날짜 없음';

  @override
  String get recordsPdfDeleted => '삭제됨';

  @override
  String get recordsPdfNotInFile => '이 파일에 없음';

  @override
  String get recordsPdfBinary => '파일 내용 (ZIP 내보내기에 있음)';

  @override
  String get recordsPdfUnreadableValue => '읽을 수 없음 (ZIP 내보내기에 있음)';

  @override
  String get recordsPdfUnmapped => '이 종류들은 아직 자리가 없습니다. 기록은 \"기타 기록\"에 있습니다:';

  @override
  String get recordsPdfIncomplete => '이 종류들은 읽을 수 없어 이 파일에 없습니다:';

  @override
  String get recordsPdfYes => '예';

  @override
  String get recordsPdfNo => '아니요';

  @override
  String get recordsPdfScriptNote =>
      '일부 텍스트는 이 PDF가 그릴 수 없는 문자를 사용합니다. 읽기 쉬운 ZIP 내보내기에는 그대로 들어 있습니다.';

  @override
  String searchTabRecords(int count) {
    return '내역($count)';
  }

  @override
  String get searchReadyTitle => '준비된 보기';

  @override
  String get searchReadyWeek => '최근 7일';

  @override
  String get searchReadyMoney => '재정, 최근 30일';

  @override
  String get searchReadyHealth => '건강, 최근 7일';

  @override
  String get searchRecordGone => '이 기록은 더 이상 표시할 수 없습니다.';

  @override
  String get searchRecordRelated => '관련 기록';

  @override
  String get searchRecordOpenPlace => '저장된 곳에서 열기';

  @override
  String searchAnswerTotal(String amount) {
    return '이 기록의 합계: $amount';
  }

  @override
  String get storyHistoryOpen => '내 말에서 저장된 기록';

  @override
  String get storyHistoryTitle => '내 말에서 저장된 기록';

  @override
  String get storyHistoryEmpty => '아직 내 말에서 저장된 기록이 없습니다.';

  @override
  String get storyHistorySaved => '저장됨';

  @override
  String get storyHistoryChanged => '수정됨';

  @override
  String get storyHistoryDeleted => '삭제됨';

  @override
  String get storyHistoryCorrect => '수정';

  @override
  String get storyHistoryDeleteAsk => '이 기록을 삭제할까요? 바로 실행 취소할 수 있습니다.';

  @override
  String get storyHistoryDone => '완료';

  @override
  String get storyHistoryNotDone => '변경할 수 없었습니다. 아무것도 저장되지 않았습니다.';

  @override
  String get storyHistoryUndoLate => '그 사이 다시 변경되었습니다. 아무것도 되돌리지 않았습니다.';

  @override
  String get storyHistoryAmount => '금액';

  @override
  String get storyHistoryNote => '메모';

  @override
  String get storyHistoryWords => '또는 수정 내용을 쓰세요';

  @override
  String get storyHistoryValueOther => '저장된 항목이 하나 더 있습니다';

  @override
  String get sickDayMark => '오늘 아파요';

  @override
  String get sickDayMarked => '오늘을 아픈 날로 표시했어요.';

  @override
  String get sickDayUnmark => '표시 지우기';

  @override
  String get sickDayAsk => '이 중에서 미루고 싶은 것이 있나요? 답하기 전에는 아무것도 옮기지 않아요.';

  @override
  String get sickDayHow => '할 일과 프로그램은 내일로 옮겨져요. 루틴은 오늘만 건너뛰어요.';

  @override
  String get sickDayPutOff => '선택한 항목 미루기';

  @override
  String get sickDayKeep => '모두 그대로 두기';

  @override
  String sickDayCount(int count) {
    return '오늘 미룬 항목: $count';
  }

  @override
  String get sickDayNotAll => '모두 미루지는 못했어요. 남은 항목은 여기에 그대로 있어요.';

  @override
  String get storyTasksOpen => '할 일';

  @override
  String get storyTasksDone => '오늘 한 일';

  @override
  String get storyTasksLater => '나중에';

  @override
  String get assistantSaveSettingTitle => 'Siri로 저장';

  @override
  String get assistantSaveSettingSub =>
      'Siri에게 말한 내용은 채팅 입력란에 들어갑니다. 내 확인 없이는 아무것도 저장되지 않습니다.';

  @override
  String get assistantMemorySettingTitle => 'Siri로 기억에 질문';

  @override
  String get assistantMemorySettingSub =>
      '질문과 함께 앱을 엽니다. 답은 내 기록에서만 출처와 함께 나오며, 휴대폰이 잠겨 있을 때는 나오지 않습니다.';

  @override
  String get periodAiAsk => 'AI가 주요 내용을 고르게 하기';

  @override
  String get periodAiLabel => 'AI가 선택 · 모든 숫자는 기록에서 계산';

  @override
  String get periodAiNothing => '근거와 함께 보여 줄 수 있는 내용이 없습니다.';

  @override
  String periodAiCount(String label, String value) {
    return '$label, 기록 수: $value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label: 합계 $value';
  }

  @override
  String periodAiAverage(String label, String value) {
    return '$label: 평균 $value';
  }

  @override
  String periodAiMin(String label, String value) {
    return '$label: 최저 $value';
  }

  @override
  String periodAiMax(String label, String value) {
    return '$label: 최고 $value';
  }

  @override
  String periodAiSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 $count개',
      one: '기록 1개',
    );
    return '출처: $_temp0';
  }

  @override
  String get lifeTextFinTransactions => '거래';

  @override
  String get lifeTextFinUpcomingTitle => '예정된 결제';

  @override
  String get lifeTextFinTxDetailTitle => '거래';

  @override
  String get lifeTextFinLoadError => '불러오지 못했습니다.';

  @override
  String get lifeTextFinSectionsLabel => '섹션';

  @override
  String get lifeTextFinRulesRow => '카테고리 규칙';

  @override
  String get lifeTextFinCashflowRow => '현금 흐름';

  @override
  String get lifeTextFinRemaining => '남음';

  @override
  String get lifeTextFinOver => '초과';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · 남음';
  }

  @override
  String get lifeTextFinLastMonthSameDay => '지난달 같은 날';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ 지금까지 지난달보다 $amount 적음';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ 지금까지 지난달보다 $amount 많음';
  }

  @override
  String get lifeTextFinNoMonthActivity => '이번 달에는 아직 활동이 없습니다.';

  @override
  String get lifeTextFinDueTitle => '지금 만기';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title을(를) 기록했습니다.';
  }

  @override
  String get lifeTextFinGoalsSection => '저축 및 투자 목표';

  @override
  String get lifeTextFinNoGoals => '아직 목표가 없습니다.';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return '지난달 · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => '주말 돌아보기';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return '이번 주에 $total을(를) 썼고, 가장 큰 비중을 차지한 항목은 $top입니다.';
  }

  @override
  String get lifeTextFinYesterday => '어제';

  @override
  String get lifeTextFinNoTxToday => '오늘은 아직 거래가 없습니다.';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return '예정된 결제 · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => '이번 달에 예정된 결제가 없습니다.';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · 남은 결제';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '결제 $n건',
      one: '결제 1건',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => '만기';

  @override
  String get lifeTextFinNoPayments => '아직 결제가 없습니다.';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from~$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return '수입 $income · 남음 $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => '이번 달에는 아직 거래가 없습니다.';

  @override
  String get lifeTextFinBudgetImpact => '예산에 미치는 영향';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return '이번 달 $amount 남음';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '$amount 초과';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$month 예산';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '한도 $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% 사용 · 이번 달 $day일째 ($dayPct%)';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$cat이(가) 예산을 $amount 초과했습니다.';
  }

  @override
  String get lifeTextFinNoBudgets => '아직 예산이 없습니다.';

  @override
  String get lifeTextFinMethodFlat => '고정 한도';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => '예산 방식';

  @override
  String get lifeTextFinNoIncomeNote => '이번 달에 기록된 수입이 없어 목표를 계산할 수 없습니다.';

  @override
  String get lifeTextFinAllAssigned => '모든 수입이 배분되었습니다.';

  @override
  String lifeTextFinUnassigned(String amount) {
    return '미배분: $amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return '$amount 초과 배분';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · $amount 초과';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return '$n주';
  }

  @override
  String get lifeTextFinTopMerchants => '가장 많이 쓴 곳';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '구매 $n건',
      one: '구매 1건',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$cat 주간 지출 차트';
  }

  @override
  String get lifeTextFinNoCategoryTx => '이번 달 이 카테고리에는 거래가 없습니다.';

  @override
  String get lifeTextFinTotalGoalProgress => '목표 전체 진행률';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '목표 $n개 평균',
      one: '목표 1개 평균',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => '목표를 달성했습니다.';

  @override
  String lifeTextFinEtaAt(String when) {
    return '이 속도라면 $when쯤 완료됩니다';
  }

  @override
  String get lifeTextFinEtaNone => '월 납입액이 없어 예상할 수 없습니다.';

  @override
  String get lifeTextFinEstimatedEnd => '예상 완료';

  @override
  String get lifeTextFinTargetDate => '목표일';

  @override
  String get lifeTextFinNeededPerMonth => '기한을 맞추기 위한 월 필요액';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '자산 $n개',
      one: '자산 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => '자산 배분';

  @override
  String get lifeTextFinHoldings => '보유 자산';

  @override
  String get lifeTextFinNoAssets => '아직 자산이 없습니다.';

  @override
  String get lifeTextFinShare => '포트폴리오 비중';

  @override
  String get lifeTextFinQuantity => '수량';

  @override
  String get lifeTextFinAvgCost => '평균 단가';

  @override
  String get lifeTextFinTotalCost => '총 비용';

  @override
  String get lifeTextFinVsCost => '비용 대비';

  @override
  String get lifeTextFinPricesDelayed => '가격이 지연될 수 있습니다.';

  @override
  String get lifeTextFinValuesUserEntered => '값은 직접 입력한 내용을 기준으로 합니다.';

  @override
  String get lifeTextFinMonthlyTotal => '월 합계(약)';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '구독 $n개 · 연 ≈ $yearly',
      one: '구독 1개 · 연 ≈ $yearly',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => '아직 구독이 없습니다.';

  @override
  String get lifeTextFinDueBadge => '만기';

  @override
  String lifeTextFinNextCharge(String date) {
    return '다음: $date';
  }

  @override
  String get lifeTextFinPerMonth => '/월';

  @override
  String get lifeTextFinPerYear => '/년';

  @override
  String get lifeTextFinanceRecordTitle => '재정 기록';

  @override
  String get lifeTextFinanceRecordTag => '추가 방법';

  @override
  String get lifeTextFinanceRecordHow =>
      '채팅에 지출이나 수입을 적어 보세요. 예: “장보는 데 640 썼어”. 채팅의 + 버튼으로 영수증 사진도 추가할 수 있습니다.';

  @override
  String get lifeTextFinanceRecordPendingTitle => '완료하지 않은 기록';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      '이전 기록이 완료되지 않았을 수 있습니다. 이어서 완료하세요.';

  @override
  String get lifeTextFinanceRecordResume => '기록 완료하기';

  @override
  String get lifeTextFinanceRulesScreenTitle => '카테고리 규칙';

  @override
  String get lifeTextFinanceRulesIntro =>
      '거래가 규칙과 일치하면 자동으로 해당 카테고리에 들어갑니다. 규칙은 순서대로 확인하며, 처음 일치하는 규칙이 적용됩니다.';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '규칙 $total개 중 $active개가 켜져 있음',
      one: '규칙 1개 중 $active개가 켜져 있음',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => '아직 규칙이 없습니다.';

  @override
  String get lifeTextFinanceRulesOpContains => '포함';

  @override
  String get lifeTextFinanceRulesOpEquals => '일치';

  @override
  String get lifeTextFinanceRulesOpStartsWith => '(으)로 시작';

  @override
  String get lifeTextFinanceRulesClearsCategory => '카테고리를 지움';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return '우선순위 $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => '현금 흐름';

  @override
  String get lifeTextCashflowBeta => '시험판';

  @override
  String get lifeTextCashflowWeeklyOutTitle => '주간 지출';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return '$n주';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return '주간 예상 지출 막대 차트. $summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return '예상 지출이 가장 많은 주는 $week주차로 $amount입니다.';
  }

  @override
  String get lifeTextAssetsHeroLabel => '내 자산';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '예정된 작업 $n개',
      one: '예정된 작업 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => '예정된 작업 없음';

  @override
  String get lifeTextAssetsEmptyNeutral => '아직 자산이 없습니다.';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '작업 $n개',
      one: '작업 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => '구입일';

  @override
  String get lifeTextAssetsKvPurchaseCost => '구입 비용';

  @override
  String get lifeTextAssetsKvWarranty => '보증 만료';

  @override
  String get lifeTextAssetsKvSerial => '일련번호';

  @override
  String get lifeTextAssetsKvMileage => '주행 거리';

  @override
  String get lifeTextAssetsInFinance => '재정에 기록됨';

  @override
  String get lifeTextAssetsNotFound => '자산을 찾을 수 없습니다.';

  @override
  String get lifeTextAssetsGateTitle => '자산 추가 및 편집';

  @override
  String get lifeTextAssetsGateBody =>
      '이 화면에서는 자산을 추가하거나 편집하지 않습니다. 여기서는 보기만 가능하며, 궁금한 점은 채팅에서 물어보세요.';

  @override
  String get lifeTextLifeCenterHeroLabel => '일일 가치 일치도 · 오늘';

  @override
  String get lifeTextLifeCenterEntriesTitle => '오늘의 기록';

  @override
  String get lifeTextLifeCenterEntriesEmpty => '오늘 기록이 없습니다.';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '기록 $n개',
      one: '기록 1개',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '결과 $n개',
      one: '결과 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => '기록이 정리되는 방식입니다.';

  @override
  String get lifeTextCatEmpty => '아직 카테고리가 없습니다.';

  @override
  String get lifeTextCatNoMatch => '일치하는 카테고리가 없습니다.';

  @override
  String get lifeTextCatLoadFailed => '카테고리를 불러오지 못했습니다.';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '카테고리 $n개',
      one: '카테고리 1개',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => '카테고리를 찾을 수 없습니다.';

  @override
  String get lifeTextCatDelete => '카테고리 삭제';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d일';
  }

  @override
  String get lifeTextArchivedIntro => '보관된 카테고리는 숨겨지며, 이전 기록은 그대로 유지됩니다.';

  @override
  String get lifeTextArchivedEmpty => '보관된 카테고리가 없습니다.';

  @override
  String get lifeTextTrkIntro => '추적하는 항목과 목표입니다.';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return '고정됨 · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => '옵션';

  @override
  String get lifeTextTrkDeletedTitle => '삭제된 기록';

  @override
  String get lifeTextTrkDeletedEmpty => '삭제된 기록이 없습니다.';

  @override
  String get lifeTextTrkTarget => '목표';

  @override
  String get lifeTextTrkLoadFailed => '기록을 불러오지 못했습니다.';

  @override
  String get lifeTextEduWeekLabel => '이번 주 · 공부';

  @override
  String get lifeTextEduWeekChartLabel => '최근 7일 · 하루 공부 시간(분)';

  @override
  String get lifeTextEduWeekHint => '공부를 기록하면 주간 합계와 일별 분포가 여기에 쌓입니다.';

  @override
  String get lifeTextEduTodayTitle => '오늘의 공부';

  @override
  String get lifeTextEduTodayEmpty => '오늘은 기록된 공부가 없습니다.';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return '오늘 합계 $duration';
  }

  @override
  String get lifeTextEduMoreTitle => '학습 도구';

  @override
  String get lifeTextEduNavPlan => '주간 계획';

  @override
  String get lifeTextEduNavAnalytics => '분석';

  @override
  String get lifeTextEduLoadError => '데이터를 불러오지 못했습니다.';

  @override
  String get lifeTextEduCoursesEmpty => '아직 강좌가 없습니다.';

  @override
  String get lifeTextEduBooksEmpty => '아직 책이 없습니다.';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '진행 중 · 강좌 $n개',
      one: '진행 중 · 강좌 1개',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '읽는 중 · 책 $n권',
      one: '읽는 중 · 책 1권',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => '온라인 강좌';

  @override
  String get lifeTextEduTypeSelfStudy => '독학';

  @override
  String get lifeTextEduFocusNoCourses =>
      '집중 시간을 기록할 과목이 아직 없습니다. 채팅에서 과목 이름이 있는 공부 기록을 추가하면 여기서 고를 수 있습니다.';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$total회 중 $done회 완료';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => '주간 계획';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '강좌 $n개에 공부 계획',
      one: '강좌 1개에 공부 계획',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => '저장된 주간 계획이 없습니다.';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '계획 $planned 중 $done 공부함';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done 공부함 · 이번 주 계획 없음';
  }

  @override
  String get lifeTextEduReviewStudied => '공부함';

  @override
  String get lifeTextEduReviewSubjects => '과목별';

  @override
  String get lifeTextEduReviewEmpty => '이번 주에는 기록된 공부가 없습니다.';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ 목표 달성';

  @override
  String get lifeTextEduSubjectLow => '↓ 목표의 절반 미만';

  @override
  String get lifeTextEduSubjectOnTrack => '→ 순조로움';

  @override
  String get lifeTextEduAnalyticsTitle => '공부 분석';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => '최근 30일 · 공부';

  @override
  String get lifeTextEduAnalyticsByWeekday => '요일별 평균(분)';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return '요일별 평균 공부 시간(분). $detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return '$day에 가장 많이 공부하며, 하루 약 $minutes분입니다.';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => '과목별 비중';

  @override
  String get lifeTextEduAnalyticsEmpty => '최근 30일간 기록된 공부가 없습니다.';

  @override
  String get lifeTextEduHistoryHeatmap => '꾸준함 지도';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return '최근 90일 중 $days일 공부했고, 가장 많이 공부한 날은 $top입니다.';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => '최근 몇 주';

  @override
  String get lifeTextEduHistoryRecentDays => '최근 공부한 날';

  @override
  String get lifeTextEduHistoryYesterday => '어제';

  @override
  String get lifeTextEduHistoryEmpty => '아직 기록된 공부가 없습니다.';

  @override
  String get lifeTextEduRoutineTitle => '주간 루틴';

  @override
  String get lifeTextEduRoutineNone => '저장된 주간 루틴이 없습니다.';

  @override
  String get lifeTextEduRoutineDayEmpty => '이 날에는 블록이 없습니다.';

  @override
  String get lifeTextStudyChatAdd => '채팅에서 공부 기록 추가';

  @override
  String get lifeTextProgramDaysSection => '일정';

  @override
  String get lifeTextProgramLoadFailed => '프로그램을 불러오지 못했습니다.';

  @override
  String get lifeTextProgramNoneTitle => '아직 프로그램이 없습니다';

  @override
  String get lifeTextProgramNoneNote => '이용할 수 있는 프로그램이 없습니다.';

  @override
  String get lifeTextProgramChatNote => '프로그램에 대한 질문은 채팅에서 할 수 있습니다.';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return '$day일째 / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total일 중 $done일 완료',
      one: '1일 중 $done일 완료',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return '$day일째';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return '$week주차 · 나에게 온 편지';
  }

  @override
  String get lifeTextProgramStart => '프로그램 시작';

  @override
  String get lifeTextProgramStartedTag => '시작됨';

  @override
  String get lifeTextProgramAbandon => '프로그램 그만두기';

  @override
  String get lifeTextProgramTodayDone => '오늘은 완료했습니다';

  @override
  String get lifeTextProgramFinishedTag => '완료됨';

  @override
  String get lifeTextProgramStatusPending => '대기 중';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '“$name”을(를) 시작했습니다.';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '“$name”을(를) 다시 시작했습니다.';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '“$name”을(를) 일시중지했습니다. 언제든 다시 시작할 수 있습니다.';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '“$name”을(를) 처음부터 다시 시작했습니다.';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '“$name”을(를) 중단했습니다.';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return '$day일째를 완료했습니다.';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day일째 완료 · 루틴 $count개를 추가했습니다.',
      one: '$day일째 완료 · 루틴 1개를 추가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => '프로그램을 그만둘까요?';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '“$name”이(가) 중단됩니다. 진행 상황은 유지되며 다시 시작할 수 있습니다.';
  }

  @override
  String get lifeTextProgramAbandonConfirm => '그만두기';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '“$name”이(가) 일시중지되었습니다. 다시 시작하면 멈춘 곳부터 이어집니다.';
  }

  @override
  String get lifeTextProgramRoutineAsk => '프로그램이 끝났습니다. 채팅에서 질문할 수 있습니다.';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed일 건너뜀',
      one: '1일 건너뜀',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '목표 $n개',
      one: '목표 1개',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '월 $monthly';
  }

  @override
  String get lifeTextAssetsNearestToday => '가장 가까운 것은 오늘입니다';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '가장 가까운 것은 $days일 후입니다',
      one: '가장 가까운 것은 1일 후입니다',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => '모두 보기';

  @override
  String get lifeTextFinTypeTransfer => '이체';

  @override
  String get lifeTextFinMethodZero => '제로 베이스';

  @override
  String get lifeTextFinanceRecordRetry => '다시 시도';

  @override
  String get lifeTextFinanceRulesOn => '켜짐';

  @override
  String get lifeTextAssetsDetailInfo => '상세';

  @override
  String get lifeTextCatStateArchived => '보관됨';

  @override
  String get lifeTextCatEntryCount => '기록 수';

  @override
  String get lifeTextTrkArchived => '보관됨';

  @override
  String get lifeTextTrkEmptyArchived => '보관된 측정이 없습니다.';

  @override
  String get lifeTextTrkNoTarget => '목표 없음';

  @override
  String get lifeTextEduRetry => '다시 시도';

  @override
  String get lifeTextEduOngoing => '진행 중';

  @override
  String get lifeTextEduFinished => '완료됨';

  @override
  String get lifeTextEduPlanCoursesLabel => '강좌';

  @override
  String get lifeTextEduReviewPlanned => '계획';

  @override
  String get lifeTextEduAnalyticsStreak => '연속 일수';

  @override
  String get lifeTextProgramActiveSection => '진행 중';

  @override
  String get crisisBodyOfficial =>
      '이 글을 써 주셔서 고마워요. LifeOS는 응급 상황에서 도울 수 없으며, 이 글은 AI로 전송되지 않았어요. 지금 위험하다면 지역 응급 번호로 전화하세요.';

  @override
  String get crisisNoCheckedLine =>
      '여기에는 당신의 국가에 대해 확인된 상담 전화가 없어요. 지역 응급 번호는 언제든지 도움이 돼요.';

  @override
  String crisisCallLine(String name, String number) {
    return '$name에 전화: $number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return '출처: $host, $date에 확인';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return '응급 번호: $number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return '평균: $value · 기록: $count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return '최저: $low · 최고: $high';
  }

  @override
  String searchHealthTotal(String value) {
    return '합계: $value';
  }

  @override
  String get searchHealthNote => '내 기록만 합산한 값입니다. 의학적 평가가 아닙니다.';

  @override
  String crisisLinesCountry(String country) {
    return '이 번호는 이 휴대전화가 있는 것으로 보이는 국가($country)의 번호예요(모바일 네트워크 또는 시간대 기준). 다른 곳에 있다면 그곳의 응급 번호로 전화하세요.';
  }

  @override
  String get imageTextEntry => '사진에서 텍스트 읽기';

  @override
  String get imageTextTitle => '사진 속 텍스트';

  @override
  String get imageTextIntro =>
      '사진은 이 휴대폰에서 읽습니다. 어디에도 보내지 않으며 이 화면을 나가면 삭제됩니다. 직접 텍스트를 보내기 전까지는 아무것도 저장되지 않습니다.';

  @override
  String get imageTextUnavailable =>
      '이 휴대폰은 아직 사진에서 텍스트를 읽을 수 없습니다. 대신 텍스트를 입력할 수 있습니다.';

  @override
  String get imageTextLatinOnly =>
      '이 휴대폰에서는 라틴 문자(A, B, C)만 읽습니다. 다른 문자는 잘못된 글자로 나올 수 있습니다.';

  @override
  String get imageTextOtherLetters =>
      '이 휴대폰에서는 사진에서 라틴 문자(A, B, C)만 읽을 수 있고 한글은 읽을 수 없습니다. 대신 텍스트를 입력할 수 있습니다.';

  @override
  String get imageTextFromGallery => '사진 선택';

  @override
  String get imageTextFromCamera => '사진 찍기';

  @override
  String get imageTextCropHint => '일부만 읽으려면 사진 위를 드래그하세요.';

  @override
  String get imageTextReadPart => '이 부분 읽기';

  @override
  String get imageTextWholePhoto => '사진 전체';

  @override
  String get imageTextNothingFound =>
      '여기에서 텍스트를 찾지 못했습니다. 다른 부분이나 다른 사진을 시도해 보세요.';

  @override
  String get imageTextFailed => '이 사진을 읽을 수 없습니다. 다른 사진을 시도해 보세요.';

  @override
  String get imageTextCheckFigures =>
      '표시된 줄을 확인하세요. 읽기 오류는 주로 숫자에서 생깁니다. 모든 줄을 고칠 수 있습니다.';

  @override
  String get imageTextUse => '이 텍스트 사용';

  @override
  String get srcImportTitle => '다른 앱에서 가져오기';

  @override
  String get srcImportAsk => '이 파일은 어느 앱의 파일인가요?';

  @override
  String get srcImportAskOther => '해당 없음';

  @override
  String get srcImportHabits => '각 습관은 어떤 루틴인가요? 루틴을 고르지 않은 습관은 가져오지 않아요.';

  @override
  String get srcImportMoods => '각 라벨은 어떤 기분인가요? 기분을 고르지 않은 라벨은 가져오지 않아요.';

  @override
  String get srcImportSkip => '가져오지 않기';

  @override
  String get srcImportShowPreview => '미리보기 보기';

  @override
  String get srcImportPreviewNote => '\'예\'라고 할 때까지 아무것도 저장하지 않아요.';

  @override
  String srcImportToAdd(int count) {
    return '추가할 항목: $count';
  }

  @override
  String srcImportKnown(int count) {
    return '이미 있음: $count';
  }

  @override
  String srcImportMaybe(int count) {
    return '이미 있을 수 있어 그대로 둠: $count';
  }

  @override
  String srcImportAttachments(int count) {
    return '첨부는 세기만 하고 가져오지 않음: $count';
  }

  @override
  String srcImportRefused(int count) {
    return '가져오지 않음: $count';
  }

  @override
  String srcImportSave(int count) {
    return '예, 저장 ($count)';
  }

  @override
  String get srcImportNothingNew => '새로 추가할 것이 없어요.';

  @override
  String srcImportSaved(int count) {
    return '저장됨: $count';
  }

  @override
  String get srcImportUndo => '이번 가져오기 전체 되돌리기';

  @override
  String srcImportUndone(int count) {
    return '되돌림: $count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return '가져온 뒤 바뀌어서 유지함: $count';
  }

  @override
  String get srcImportOtherOwner => '계정이 바뀌었어요. 아무것도 저장하지 않았어요.';

  @override
  String get srcImportFileError => '이 파일을 읽을 수 없어요. 아무것도 저장하지 않았어요.';

  @override
  String get srcImportTooLarge => '이 파일은 가져오기에 너무 커요. 아무것도 저장하지 않았어요.';

  @override
  String get srcImportReasonDate => '날짜를 읽을 수 없음';

  @override
  String get srcImportReasonMood => '알 수 없는 기분';

  @override
  String get srcImportReasonValue => '알 수 없는 값';

  @override
  String get srcImportReasonPeriod => '가져올 수 있는 범위 밖의 날짜';

  @override
  String get srcImportReasonNoTarget => '저장할 곳 없음(루틴을 고르지 않았거나 글이 없음)';

  @override
  String get srcImportReasonEarlierMood => '같은 날의 이전 기분';

  @override
  String get srcImportReasonNotMarked => '내가 아니라 앱이 채움';

  @override
  String get srcImportReasonMissed => '못 함으로 표시됨';

  @override
  String get srcImportReasonOther => '읽을 수 있는 형식이 아님';

  @override
  String get srcImportReasonSameDay => '같은 날의 다른 표시';

  @override
  String srcImportNotSaved(int count) {
    return '저장되지 않음: $count';
  }

  @override
  String get srcImportSaveStopped =>
      '오류로 저장이 멈췄어요. 저장된 것은 남아 있어요. 파일을 다시 열면 볼 수 있어요.';

  @override
  String get srcImportUndoStopped => '오류로 실행 취소가 멈췄어요. 다시 시도해 주세요.';

  @override
  String get srcImportUndoOtherOwner => '계정이 바뀌었어요. 되돌린 것이 없어요.';

  @override
  String get srcImportNothingUndone => '되돌릴 것이 없었어요.';

  @override
  String srcImportUndoOpen(int count) {
    return '아직 되돌리지 못함: $count. 다시 실행 취소해 주세요.';
  }

  @override
  String get srcStatementName => '은행 또는 카드 명세서';

  @override
  String get srcStatementAccount => '계좌 이름';

  @override
  String get srcStatementAccountHint =>
      '이 계좌에는 항상 같은 이름을 사용하세요. 그래야 모든 파일에서 거래를 알아볼 수 있어요.';

  @override
  String get srcStatementSignMinus => '나간 돈에 마이너스가 있음';

  @override
  String get srcStatementSignPlus => '나간 돈에 플러스가 있거나 부호가 없음';

  @override
  String get srcStatementSignAllIn => '나간 돈 없이 모두 들어온 돈';

  @override
  String get srcStatementDayFirst => '일 먼저';

  @override
  String get srcStatementMonthFirst => '월 먼저';

  @override
  String get srcStatementDecimal => '이 파일은 소수를 어떻게 표시하나요?';

  @override
  String srcStatementTotals(String income, String expense) {
    return '들어온 돈: $income · 나간 돈: $expense';
  }

  @override
  String get srcStatementCheck => '저장하기 전에 금액과 부호를 확인하세요.';

  @override
  String get srcStatementMaybe =>
      '이미 기록에 있을 수 있어요. 저장된 것은 그대로 유지돼요. 다른 거래일 때만 ‘둘 다 유지’를 선택하세요.';

  @override
  String get srcImportReasonCurrency => '재무 프로필과 다른 통화';

  @override
  String get srcImportReasonTransfer => '내 계좌 간 이체';

  @override
  String get srcMonarchNote => '내 계좌 간 이체는 Monarch의 영어 카테고리 이름이 있을 때 제외돼요.';

  @override
  String get affordTitle => '이걸 살 여유가 있을까?';

  @override
  String get affordIntro =>
      '최근 3개월(이번 달 제외) 동안의 내 돈 기록을 입력한 가격 옆에 보여 줍니다. 재무 조언이 아니며, 결정은 본인이 합니다.';

  @override
  String get affordPriceLabel => '가격';

  @override
  String affordPriceLine(String price) {
    return '입력한 가격: $price';
  }

  @override
  String get affordPriceInvalid => '120 또는 120.50처럼 금액을 입력하세요.';

  @override
  String get affordMoneyIn => '들어온 돈';

  @override
  String get affordMoneyOut => '나간 돈';

  @override
  String get affordNoRecords => '기록 없음';

  @override
  String get affordNothing => '지난 3개월 동안 보여 줄 수 있는 돈 기록이 없거나 재정 영역이 꺼져 있습니다.';

  @override
  String get weeklySupportTitle => '주마다 살펴보는 것';

  @override
  String get weeklySupportIntro =>
      '고른 항목마다 최근 2주(이번 주 제외) 동안의 내 기록을 나란히 보여 줍니다. 목표도 조언도 없으며, 무엇을 할지는 본인이 정합니다.';

  @override
  String get weeklySupportNoneChosen => '매주 살펴볼 항목을 고르세요.';

  @override
  String get weeklySupportNothing => '이번 주에 보여 줄 기록이 없습니다.';

  @override
  String get weeklySupportChoose => '살펴볼 항목 고르기';

  @override
  String get experimentTitle => '나만의 실험';

  @override
  String get experimentIntro =>
      '기록하는 것 하나와 측정하는 것 하나를 고르세요. 앱이 첫 번째가 있는 날과 나머지 날을 내 기록만으로, 이 휴대폰 안에서 나란히 보여 줍니다.';

  @override
  String get experimentStart => '실험 시작';

  @override
  String get experimentConditionLabel => '기록이 있는 날';

  @override
  String get experimentOutcomeLabel => '살펴볼 항목';

  @override
  String get experimentConsent =>
      '오늘부터 앱이 이 휴대폰에서 내 건강 기록을 읽어 이 두 가지를 나란히 보여 줍니다. 휴대폰 밖으로 나가는 것은 없습니다. 원인을 보여 주지 않으며 의학적 조언도 아닙니다. 언제든 멈출 수 있고, 그러면 실험의 어떤 것도 남지 않습니다.';

  @override
  String get experimentAgree => '동의합니다';

  @override
  String experimentDaysWith(String thing) {
    return '$thing 기록이 있는 날';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '$thing 기록이 없는 날';
  }

  @override
  String get experimentNoCause => '이것은 원인을 보여 주지 않습니다. 내 기록을 나란히 놓은 것일 뿐입니다.';

  @override
  String get experimentStop => '실험 멈추기';

  @override
  String get experimentTooEarly => '시작한 뒤 아직 온전한 하루가 지나지 않았습니다.';

  @override
  String get experimentNothing => '이 날들에 보여 줄 기록이 없습니다.';

  @override
  String get decisionNotWhole => '여기에는 표시하지 않습니다. 이 기록이 꺼져 있거나 전부 읽을 수 없습니다.';

  @override
  String get stripKindAsset => '내 물건';

  @override
  String get stripKindTracker => '새 측정';

  @override
  String get stripKindCategory => '새 카테고리';

  @override
  String get stripKindPlan => '계획';

  @override
  String get stripKindFinanceRule => '카테고리 규칙';

  @override
  String get stripKindBudget => '예산';

  @override
  String get stripKindFinanceGoal => '저축 목표';

  @override
  String get stripKindSubscription => '구독';

  @override
  String get stripKindPortfolio => '보유 자산';

  @override
  String get stripKindStudy => '공부';

  @override
  String get stripKindWorkout => '운동';

  @override
  String get stripKindMeal => '식사';

  @override
  String get stripKindBody => '신체 측정';

  @override
  String get stripKindVitals => '맥박과 혈압';

  @override
  String get stripKindTask => '할 일';

  @override
  String get stripKindRoutine => '루틴';

  @override
  String get stripKindLifePlan => '인생 계획';

  @override
  String get stripKindLifePlanProgress => '계획 진행';

  @override
  String get stripKindHabitCheck => '습관';

  @override
  String get stripKindJournal => '일기';

  @override
  String get stripKindOther => '기록';

  @override
  String get stripFieldEntity => '연결 대상';

  @override
  String get stripFieldName => '이름';

  @override
  String get stripFieldTitle => '제목';

  @override
  String get stripFieldCategory => '카테고리';

  @override
  String get stripFieldPeriod => '주기';

  @override
  String get stripFieldNextCharge => '다음 결제';

  @override
  String get stripFieldPattern => '메모의 단어';

  @override
  String get stripFieldType => '유형';

  @override
  String get stripFieldQuantity => '수량';

  @override
  String get stripFieldAmountTold => '말한 금액';

  @override
  String get stripFieldRole => '금액 기준';

  @override
  String get stripFieldThing => '물건';

  @override
  String get stripFieldThingKind => '물건 종류';

  @override
  String get stripFieldBoughtOn => '구입일';

  @override
  String get stripFieldWarranty => '보증 만료일';

  @override
  String get stripFieldReminder => '알림';

  @override
  String get stripFieldDue => '기한';

  @override
  String get stripFieldKm => '주행 거리';

  @override
  String get stripFieldCadence => '얼마나 자주';

  @override
  String get stripFieldTarget => '목표';

  @override
  String get stripFieldUnit => '단위';

  @override
  String get stripFieldMinutes => '분';

  @override
  String get stripFieldFoods => '음식';

  @override
  String get stripFieldCalories => '칼로리';

  @override
  String get stripFieldGrams => '그램';

  @override
  String get stripFieldMeal => '식사';

  @override
  String get stripFieldMetric => '측정 항목';

  @override
  String get stripFieldLower => '낮은 값';

  @override
  String get stripFieldUpper => '높은 값';

  @override
  String get stripFieldActivity => '활동';

  @override
  String get stripFieldState => '상태';

  @override
  String get stripFieldCloses => '완료할 할 일';

  @override
  String get stripFieldRoutine => '루틴';

  @override
  String get stripFieldDays => '요일';

  @override
  String get stripFieldHorizon => '기간';

  @override
  String get stripFieldPlan => '계획';

  @override
  String get stripFieldPercent => '진행률';

  @override
  String get stripFieldText => '내용';

  @override
  String get stripFieldPreview => '미리 보기';

  @override
  String get stripFieldCourse => '강의 또는 책';

  @override
  String get stripFieldOther => '항목';

  @override
  String get stripEntityNone => '해당 없음';

  @override
  String get stripEntityChoose =>
      '이 이름을 가진 기록이 여러 개 있습니다. 하나를 고르거나 해당 없음을 고르세요.';

  @override
  String get stripValueUnreadable => '불분명';

  @override
  String get stripPeriodQuarterly => '3개월마다';

  @override
  String get stripPortfolioTypeStock => '주식';

  @override
  String get stripPortfolioTypeCrypto => '암호화폐';

  @override
  String get stripPortfolioTypeGold => '금';

  @override
  String get stripPortfolioRoleUnit => '1개당 가격';

  @override
  String get stripPortfolioRoleTotal => '총 지불액';

  @override
  String get stripPortfolioRoleValue => '말한 현재 가치';

  @override
  String stripProblemAsked(String field) {
    return '$field이(가) 아직 없습니다. 눌러서 입력하세요.';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$field이(가) 날짜가 아닙니다. 날짜를 고르세요.';
  }

  @override
  String stripProblemFuture(String field) {
    return '$field이(가) 오늘 이후입니다. 오늘이나 이전 날짜를 고르세요.';
  }

  @override
  String stripProblemPast(String field) {
    return '$field은(는) 오늘 이후여야 합니다.';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$field이(가) 너무 깁니다. 줄여 주세요.';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$field은(는) 0보다 커야 합니다.';
  }

  @override
  String stripProblemRange(String field) {
    return '$field이(가) 저장할 수 있는 범위를 벗어났습니다. 확인하세요.';
  }

  @override
  String get stripProblemMoodRange => '기분은 1에서 5 사이의 정수입니다.';

  @override
  String stripProblemUnit(String field) {
    return '$field의 단위가 맞지 않습니다. 확인하세요.';
  }

  @override
  String stripProblemChoose(String field) {
    return '$field을(를) 고르세요.';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$field이(가) 입력한 말에 없습니다. 확인하세요.';
  }

  @override
  String get stripProblemPressureOrder => '낮은 값은 높은 값보다 작아야 합니다.';

  @override
  String get stripAlreadySavedThatDay => '그날 비슷한 기록이 이미 있습니다.';

  @override
  String get storyFinanceRuleExists => '이 규칙이 이미 있습니다. 새로 추가되는 것은 없습니다.';

  @override
  String storyAssetThingExists(String name) {
    return '$name은(는) 이미 내 물건에 있습니다. 그대로 유지되며 두 번째는 만들어지지 않습니다.';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
      one: '1년',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value분';
  }

  @override
  String stripUnitHours(String value) {
    return '$value시간';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString걸음',
      one: '1걸음',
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
      other: '$countString잔',
      one: '1잔',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '5점 중 $value';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value회/분';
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
      other: '$countString개',
      one: '1개',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => '사람';

  @override
  String get stripEntityKindAccount => '계좌';

  @override
  String get stripEntityKindPlace => '장소';

  @override
  String get stripEntityKindThing => '물건';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return '이 구독은 $currency(으)로 관리됩니다. 다른 통화로는 바꾸지 않으며 아무것도 환산하지 않습니다.';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$name은(는) 다른 종류의 자산으로 저장되어 있습니다. 종류는 바꾸지 않으며 아무것도 저장되지 않았습니다.';
  }

  @override
  String get stripCurrencyKept =>
      '이 기록은 다른 통화로 관리됩니다. 다른 통화로는 바꾸지 않으며 아무것도 환산하지 않습니다.';

  @override
  String get storyFinanceRuleNoMovements =>
      '여기서는 거래 내역을 읽을 수 없어 이 규칙의 미리보기가 없습니다. 아무것도 저장되지 않습니다.';

  @override
  String get stripSourceBank => '은행 거래내역';

  @override
  String get stripSourceFile => '가져온 파일';

  @override
  String get searchWordOther => '기타';

  @override
  String get searchWordAssetStock => '주식';

  @override
  String get searchWordAssetCrypto => '암호화폐';

  @override
  String get searchWordAssetGold => '금';

  @override
  String get searchWordAssetCash => '현금';

  @override
  String get searchWordBiweekly => '2주마다';

  @override
  String get searchWordQuarterly => '3개월마다';

  @override
  String searchWordYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
      one: '1년',
    );
    return '$_temp0';
  }

  @override
  String get searchWordPaused => '일시 중지됨';

  @override
  String get searchWordStopped => '중단됨';

  @override
  String get searchWordCompleted => '완료됨';

  @override
  String get searchWordStudy => '공부';

  @override
  String get meaningConsentTitle => '외부 서비스를 이용한 의미 검색';

  @override
  String meaningConsentBody(String recipient, String country) {
    return '기록을 단어뿐 아니라 의미로도 찾을 수 있도록 LifeOS는 $recipient(처리 국가: $country)에 다음을 보냅니다: 검색이 읽을 수 있는 기록과 저장된 기억의 텍스트(켜 둔 영역만), 검색하는 단어, 계정을 나타내는 코드(이름이나 이메일이 아님). 서비스는 텍스트를 숫자로 바꿔 돌려보냅니다. 여기서 동의하기 전에는 아무것도 보내지 않습니다.';
  }

  @override
  String get meaningConsentHealth =>
      '이 텍스트에는 건강 정보가 들어 있을 수 있습니다. 동의하면 이 전송에 명시적으로 동의하는 것입니다. 이 동의는 다른 모든 권한과 별개이며, 거부해도 다른 것은 바뀌지 않습니다.';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient은(는) 텍스트를 이 숫자를 만드는 데만 사용하고 다른 용도로는 쓰지 않습니다. 응답에 필요한 기간보다 오래 보관하지 않으며, 동의를 철회하면 30일 이내에 계정에 대해 보관한 모든 것을 삭제합니다. 이 휴대폰에서는 앱이 실행되는 동안에만 숫자를 보관합니다.';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return '언제든지 동의를 철회할 수 있습니다. 그러면 검색은 단어만 사용하고, 이 휴대폰의 숫자는 삭제되며, $recipient에 계정에 대해 보관한 것을 삭제하도록 요청합니다.';
  }

  @override
  String get meaningConsentOn => '허용됨';

  @override
  String get meaningConsentOff => '허용 안 됨';

  @override
  String get meaningConsentGrant => '동의합니다';

  @override
  String get meaningConsentWithdraw => '동의 철회';

  @override
  String get meaningConsentFailed => '저장하지 못했습니다. 선택은 이전 그대로입니다.';

  @override
  String meaningConsentForgetPending(String recipient) {
    return '동의를 철회했습니다. $recipient이(가) 아직 삭제를 확인하지 않았습니다. 이 페이지를 열 때마다 LifeOS가 다시 요청합니다.';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '“$words” 단어가 있는 다른 기록에도 $value 값을 넣을까요?';
  }

  @override
  String get correctionLearnOnce => '이번만';

  @override
  String get correctionLearnAlways => '항상';

  @override
  String get correctionLearnPreviewTitle => '무언가 바뀌기 전에';

  @override
  String get correctionLearnPreviewSub =>
      '이 저장된 기록들에 같은 단어가 있어요. 그대로 둘 기록은 체크를 해제하세요. 각 변경은 기록 내역에서 하나씩 되돌릴 수 있어요.';

  @override
  String get correctionLearnPreviewNone =>
      '다른 저장된 기록은 바뀌지 않아요. 이 규칙은 앞으로 말하는 내용에 적용돼요.';

  @override
  String correctionLearnNowNew(String from, String to) {
    return '현재: $from · 새 값: $to';
  }

  @override
  String correctionLearnConflict(String value) {
    return '같은 단어에 대한 규칙이 이미 $value 값을 넣고 있어요. 먼저 그 규칙을 철회하세요.';
  }

  @override
  String get correctionLearnTakeBackOld => '그 규칙 철회';

  @override
  String get correctionLearnApply => '규칙 저장';

  @override
  String correctionLearnKept(int changed, int left) {
    return '규칙을 저장했어요. 변경: $changed · 그대로 둠: $left';
  }

  @override
  String get correctionLearnNotKept => '규칙을 저장하지 않았어요. 바뀐 것은 없어요.';

  @override
  String get correctionRulesTitle => '수정에서 배운 것';

  @override
  String get correctionRulesEmpty => '아직 규칙이 없어요. 수정한 뒤 “항상”을 고를 수 있어요.';

  @override
  String correctionRulesRule(String words, String value) {
    return '“$words”: $value';
  }

  @override
  String get correctionRulesWithdrawn => '철회됨';

  @override
  String get correctionRulesWithdraw => '철회';

  @override
  String get correctionRulesWithdrawAsk => '이 규칙을 철회할까요? 앞으로는 아무것도 바꾸지 않아요.';

  @override
  String get correctionRulesWithdrawUndo => '철회하고 변경도 되돌리기';

  @override
  String get correctionRulesWithdrawKeep => '철회하고 변경은 유지';

  @override
  String get correctionRulesErase => '삭제';

  @override
  String get correctionRulesEraseAsk => '이 규칙을 휴대폰에서 삭제할까요? 바꾼 내용은 그대로 남아요.';

  @override
  String correctionRulesLeft(int count) {
    return '그 뒤 다시 바뀌어 그대로 둔 기록: $count';
  }

  @override
  String get correctionLearnWords =>
      '이 규칙은 이 단어가 모두 있는 기록에 적용돼요(빼려면 단어를 누르세요):';

  @override
  String get countryNameAT => '오스트리아';

  @override
  String get countryNameBE => '벨기에';

  @override
  String get countryNameBG => '불가리아';

  @override
  String get countryNameHR => '크로아티아';

  @override
  String get countryNameCY => '키프로스';

  @override
  String get countryNameCZ => '체코';

  @override
  String get countryNameDK => '덴마크';

  @override
  String get countryNameEE => '에스토니아';

  @override
  String get countryNameFI => '핀란드';

  @override
  String get countryNameFR => '프랑스';

  @override
  String get countryNameDE => '독일';

  @override
  String get countryNameGR => '그리스';

  @override
  String get countryNameHU => '헝가리';

  @override
  String get countryNameIE => '아일랜드';

  @override
  String get countryNameIT => '이탈리아';

  @override
  String get countryNameLV => '라트비아';

  @override
  String get countryNameLT => '리투아니아';

  @override
  String get countryNameLU => '룩셈부르크';

  @override
  String get countryNameMT => '몰타';

  @override
  String get countryNameNL => '네덜란드';

  @override
  String get countryNamePL => '폴란드';

  @override
  String get countryNamePT => '포르투갈';

  @override
  String get countryNameRO => '루마니아';

  @override
  String get countryNameSK => '슬로바키아';

  @override
  String get countryNameSI => '슬로베니아';

  @override
  String get countryNameES => '스페인';

  @override
  String get countryNameSE => '스웨덴';

  @override
  String get countryNameUS => '미국';

  @override
  String get countryNameGB => '영국';

  @override
  String get countryNameBR => '브라질';

  @override
  String get countryNameJP => '일본';

  @override
  String get countryNameKR => '대한민국';

  @override
  String get countryNameTR => '튀르키예';

  @override
  String get healthReadTypes => '읽을 항목';

  @override
  String get healthTypeSleep => '수면';

  @override
  String get healthTypeWorkout => '운동';

  @override
  String get healthTypeSteps => '걸음 수';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최근 $count일',
      one: '최근 $count일',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return '읽을 내용: $what, $period.';
  }

  @override
  String get healthReadNothing => '종류를 하나 이상 선택하세요.';

  @override
  String get healthPausedNote => '일시 중지됨: 지금 읽기를 선택할 때까지 아무것도 읽지 않아요.';

  @override
  String get healthReadCancelled => '읽기가 취소되었어요. 아무것도 남기지 않았어요.';

  @override
  String get healthForgetTitle => '이 소스를 잊을까요?';

  @override
  String get healthForgetStays => '남는 것: 이미 저장한 기록.';

  @override
  String get healthForgetGoes =>
      '사라지는 것: 연결, 그 표시, 종류와 기간 선택, 이 화면에서 읽었지만 저장하지 않은 것.';

  @override
  String get healthForgetSystem => '시스템에서 준 권한은 시스템 설정에서만 철회할 수 있어요.';

  @override
  String chatEntryFrom(String area) {
    return '$area에서';
  }

  @override
  String get chatEntryHide => '숨기기';

  @override
  String get chatEntryExampleHealth => '예: 7시간 잤고 물 2리터 마셨어';

  @override
  String get chatEntryExampleFinance => '예: 점심에 40 썼어';

  @override
  String get chatEntryExampleEducation => '예: 영어 30분 공부했어';

  @override
  String get chatEntryExampleLife => '예: 아침에 달리기했어, 금요일에 엄마한테 전화';

  @override
  String get chatEntryExampleVehicle => '예: 오늘 45,000km에서 차 정비했어';

  @override
  String get rk1WroteDown => '적어 두었습니다';

  @override
  String get rk1Field => '복구 코드';

  @override
  String get rk1Check => '코드 확인';

  @override
  String get rk1ShowAgain => '코드 다시 보기';

  @override
  String get rk1Hidden => 'LifeOS가 백그라운드에 있는 동안 코드는 숨겨집니다.';

  @override
  String get rk1NotWritten =>
      '새 코드가 저장되지 않았습니다. 다시 시도하세요. 저장될 때까지는 이전에 가지고 있던 코드를 보관해 두세요.';

  @override
  String get syncKeysRowTitle => '암호화 동기화 키';

  @override
  String get syncKeysRowSub => '복구 코드, 내 휴대폰, 되돌아가는 방법';

  @override
  String get syncKeysTitle => '암호화 동기화';

  @override
  String get syncKeysSignedOut => '이 휴대폰에서는 이 계정의 암호화 동기화가 켜져 있지 않습니다.';

  @override
  String get syncKeysStartRowSub => '이 휴대폰에서는 꺼져 있습니다. 여기에서 시작합니다';

  @override
  String get syncKeysStartsWithCode =>
      '이 휴대폰에서는 암호화 동기화가 꺼져 있습니다. 복구 코드를 만들면 여기에서 자동으로 시작됩니다. 동기화되는 데이터는 암호화된 상태로 이 휴대폰에서 전송됩니다.';

  @override
  String get syncKeysStartsWithPairing =>
      '이 휴대폰에서는 암호화 동기화가 꺼져 있습니다. 이 휴대폰이 승인되거나 복구 코드로 데이터가 열리면 여기에서 자동으로 시작됩니다.';

  @override
  String get syncKeysSignInAgain => '보안을 위해 계정에 다시 로그인한 다음 한 번 더 시도하세요.';

  @override
  String get syncKeysFailed => '잘 되지 않았습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get syncKeysTryAgain => '다시 시도';

  @override
  String get syncKeysCancel => '취소';

  @override
  String get syncKeysCodeNoMatch =>
      '이 코드로는 이 계정의 동기화된 데이터를 열 수 없습니다. 확인하고 다시 시도하세요.';

  @override
  String get syncKeysSignInNeeded =>
      '새 휴대폰에서는 먼저 이 계정에 로그인한 다음 코드를 입력합니다. 코드만으로는 충분하지 않습니다.';

  @override
  String get syncKeysSignInApple =>
      '이 계정에는 비밀번호가 없으며 Apple로 로그인합니다. 새 휴대폰에서는 먼저 같은 Apple 계정으로 로그인한 다음 코드를 입력합니다.';

  @override
  String get syncKeysSignInGoogle =>
      '이 계정에는 비밀번호가 없으며 Google로 로그인합니다. 새 휴대폰에서는 먼저 같은 Google 계정으로 로그인한 다음 코드를 입력합니다.';

  @override
  String syncKeysStartedOver(String date) {
    return '암호화 동기화가 $date에 새로 시작되었습니다. 그 전에 동기화된 데이터는 그 이후에 설정한 휴대폰에서 열리지 않습니다.';
  }

  @override
  String get syncKeysOwed => '키가 바뀌었습니다. 언제든 데이터로 돌아갈 수 있도록 지금 새 복구 코드를 만드세요.';

  @override
  String get syncKeysNoCode => '아직 복구 코드가 없습니다. 새 휴대폰에서 데이터를 열 수 있도록 지금 만드세요.';

  @override
  String get syncKeysReady =>
      '이 휴대폰은 암호화하여 동기화합니다. 내 휴대폰, 또는 복구 코드와 계정을 함께 사용해야만 데이터를 열 수 있습니다.';

  @override
  String get syncKeysNewCode => '새 복구 코드 만들기';

  @override
  String get syncKeysAddPhone => '휴대폰 추가';

  @override
  String get syncKeysCodeSeen => '누군가 내 코드를 봤을 수 있음';

  @override
  String get syncKeysRemoveOthers => '다른 휴대폰 모두 제거';

  @override
  String get syncKeysRemoveOthersBody =>
      '다른 휴대폰은 모두 동기화를 멈추고, 앞으로 추가하는 데이터를 읽을 수 없습니다. 그 휴대폰에 이미 있는 데이터는 그대로 남습니다. 다시 로그인하라는 요청을 받을 수 있으며, 그다음 새 복구 코드를 만듭니다.';

  @override
  String get syncKeysRemoveOthersYes => '제거';

  @override
  String get syncKeysOlderStays =>
      '이 단계 이전에 동기화된 데이터는 그 데이터를 가지고 있던 휴대폰과 새 복구 코드로 계속 열 수 있습니다.';

  @override
  String get syncKeysPairThis => '다른 휴대폰에서 이 휴대폰 승인';

  @override
  String get syncKeysEnterCode => '복구 코드 입력';

  @override
  String get syncKeysEnterCodeBody =>
      '적어 둔 복구 코드를 입력하세요. 이 휴대폰에 무엇이든 저장하기 전에 확인합니다.';

  @override
  String get syncKeysOpen => '내 데이터 열기';

  @override
  String get syncKeysOpened => '동기화된 데이터가 이 휴대폰에서 다시 열립니다.';

  @override
  String get syncKeysOpenedOlder =>
      '코드로 데이터의 일부를 열었습니다. 이 코드를 만든 뒤 키가 바뀌었고, 열린 것은 그 변경 전에 동기화된 데이터입니다. 나머지는 다른 휴대폰에서 이 휴대폰을 승인하세요. 그런 휴대폰이 없다면 뒤로 돌아가 다른 방법을 확인하세요.';

  @override
  String get syncKeysTakeBack => '내 계정 되찾기';

  @override
  String get syncKeysTakeBackBody =>
      '이 휴대폰에는 새로 시작하기 전의 키가 있습니다. 되찾으면 이 키가 다시 계정의 키가 됩니다. 다른 휴대폰은 모두 다시 승인할 때까지 동기화를 멈추며, 새로 시작한 뒤에 설정한 휴대폰이 그때부터 동기화한 데이터는 여기서 열리지 않습니다. 다시 로그인하라는 요청을 받을 수 있으며, 그다음 새 복구 코드를 만듭니다.';

  @override
  String get syncKeysTakeBackNo =>
      '이 휴대폰으로는 계정을 되찾을 수 없습니다. 이전에 동기화했던 다른 휴대폰이나 복구 코드를 사용하세요.';

  @override
  String get syncKeysStartOver => '새로 시작';

  @override
  String get syncKeysStartOverFirst =>
      '복구 코드나 데이터가 있는 다른 휴대폰이 아직 있나요? 먼저 그것을 시도하세요. 새로 시작하지 않고도 데이터를 열 수 있을지 모릅니다.';

  @override
  String get syncKeysStartOverBody =>
      '새로 시작하면 지금까지 동기화된 모든 데이터는 잠긴 채로 남습니다. 이 휴대폰에서 열 수 없고, 누구도 대신 열어 줄 수 없습니다. 저희도 마찬가지입니다. 이 휴대폰의 데이터는 그대로 남습니다. 다른 휴대폰은 다시 승인할 때까지 동기화를 멈춥니다.';

  @override
  String get syncKeysStartOverAgree => '이전에 동기화된 내 데이터를 여기서 열 수 없다는 것을 이해합니다.';

  @override
  String get syncKeysStartedOverDone => '동기화를 새로 시작했습니다. 지금 새 복구 코드를 만드세요.';

  @override
  String get syncKeysSetAside => '내 계정의 키 사용';

  @override
  String get syncKeysSetAsideBody =>
      '이 휴대폰의 키는 삭제되지 않고 따로 보관됩니다. 그다음 다른 휴대폰에서 이 휴대폰을 승인하거나 복구 코드를 입력하세요.';

  @override
  String get syncKeysPairWaiting =>
      '이미 동기화 중인 휴대폰에서 설정, 암호화 동기화 키, 휴대폰 추가를 여세요. 이 화면은 열어 두세요.';

  @override
  String get syncKeysPairCompare =>
      '다른 휴대폰에 지금 코드가 표시됩니다. 이 코드와 같을 때만 그 휴대폰에서 허용하세요:';

  @override
  String get syncKeysPaired => '이제 이 휴대폰에서 동기화된 데이터를 열 수 있습니다.';

  @override
  String get syncKeysAddWaiting => '새 휴대폰을 기다리는 중입니다. 이 화면은 열어 두세요.';

  @override
  String get syncKeysAddNone =>
      '지금 요청 중인 휴대폰이 없습니다. 새 휴대폰에서 로그인한 다음 ‘다른 휴대폰에서 이 휴대폰 승인’을 선택하세요.';

  @override
  String get syncKeysAddWho =>
      '다음 휴대폰이 동기화된 데이터를 열려고 합니다. 방금 직접 손에 들고 있는 휴대폰에서 요청한 경우에만 선택하세요:';

  @override
  String get syncKeysLookAgain => '다시 확인';

  @override
  String get syncKeysSameCode => '같은 코드, 이 휴대폰 추가';

  @override
  String get syncKeysNotSame => '코드가 다름';

  @override
  String get syncKeysAdded => '새 휴대폰이 추가되었습니다. 지금부터 동기화합니다.';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '‘$device’에서 동기화된 데이터를 열려고 합니다. 방금 직접 손에 들고 있는 휴대폰에서 요청했고, 그 휴대폰에 같은 코드가 표시될 때만 허용하세요: $code';
  }

  @override
  String get syncKeysNotYouPassword =>
      '본인이 아니라면 비밀번호를 변경하고, 모르는 휴대폰은 승인하지 마세요.';

  @override
  String get syncKeysNotYouApple =>
      '본인이 아니라면 Apple 계정을 보호하고(예: 그곳에서 새 비밀번호 설정), 모르는 휴대폰은 승인하지 마세요.';

  @override
  String get syncKeysNotYouGoogle =>
      '본인이 아니라면 Google 계정을 보호하고(예: 그곳에서 새 비밀번호 설정), 모르는 휴대폰은 승인하지 마세요.';

  @override
  String get syncKeysNotYouOther => '본인이 아니라면 로그인 방법을 보호하고, 모르는 휴대폰은 승인하지 마세요.';

  @override
  String get syncKeysStartOverNotNeeded =>
      '이 휴대폰은 이미 동기화된 데이터를 열 수 있습니다. 새로 시작할 필요가 없습니다.';

  @override
  String get syncKeysStartOverNothing => '아직 새로 시작할 암호화 동기화가 없습니다.';

  @override
  String get syncKeysStartOverRaced =>
      '다른 휴대폰이 같은 순간에 키를 변경했습니다. 여기서는 아무것도 변경되지 않았습니다. 뒤로 돌아가 다시 확인하세요.';

  @override
  String get syncKeysStartOverOlderBody =>
      '이 휴대폰은 사용 중일 때 동기화된 데이터를 계속 열 수 있습니다. 새로 시작하면 이 휴대폰이 동기화를 멈춘 뒤 다른 휴대폰이 동기화한 데이터는 잠긴 채로 남습니다. 이 휴대폰에서 열 수 없고, 누구도 대신 열어 줄 수 없습니다. 저희도 마찬가지입니다. 다른 휴대폰은 다시 승인할 때까지 동기화를 멈춥니다.';

  @override
  String get syncKeysStartOverOlderAgree =>
      '다른 휴대폰이 나중에 동기화한 데이터를 여기서 열 수 없다는 것을 이해합니다.';

  @override
  String get syncKeysPairDiffer =>
      '코드가 같지 않으면 다른 휴대폰에서 아무것도 승인하지 말고 여기서 다시 시작하세요.';

  @override
  String get syncKeysStartAgain => '다시 시작';

  @override
  String get syncKeysNotSameNext =>
      '새 휴대폰에서 ‘다시 시작’을 누른 다음, 여기서 그 휴대폰을 한 번 더 선택하세요.';

  @override
  String get syncKeysChanged => '그동안 계정이나 이 휴대폰이 바뀌었습니다. 다시 시도하기 전에 다시 확인하세요.';

  @override
  String get searchClearTooltip => '검색어 지우기';

  @override
  String get zReportPhotoRemove => '사진 삭제';

  @override
  String get healthReadNoneHere => '이 휴대폰은 이 건강 유형 중 어느 것도 제공할 수 없어요.';

  @override
  String get startSimpleIntro =>
      '채팅에서 오늘 하루를 이야기하며 시작하세요. 앱을 쓸수록 여기에 더 많은 것이 나타납니다.';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영역 $count개가 더 있으며, 사용하면 여기에 나타납니다',
      one: '영역 1개가 더 있으며, 사용하면 여기에 나타납니다',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => '전체 시작 화면 보기';

  @override
  String get startShowSimple => '더 간단한 시작 화면 사용';

  @override
  String get correctionValueGone => '더 이상 없는 기록';

  @override
  String get ritualTitleMorning => '나의 아침';

  @override
  String get ritualTitleEvening => '나의 저녁';

  @override
  String get ritualCardStart => '사용하는 영역마다 하나씩, 짧은 질문 몇 가지예요.';

  @override
  String get ritualCardContinue => '멈춘 곳에서 이어서 하세요.';

  @override
  String get ritualQuestionSleep => '잘 주무셨나요?';

  @override
  String get ritualQuestionIntention => '오늘 가장 중요한 것은 무엇인가요?';

  @override
  String get ritualQuestionMood => '오늘 저녁 기분은 어떠세요?';

  @override
  String get ritualQuestionSpend => '지출이나 결제가 있었나요?';

  @override
  String get ritualQuestionLearn => '배운 것이나 배우고 싶은 것이 있나요?';

  @override
  String get ritualQuestionDone => '오늘 무엇을 끝냈나요?';

  @override
  String get ritualQuestionVehicle => '주유나 정비처럼 차량에 관한 일이 있나요?';

  @override
  String get ritualQuestionOpen => '기록해 둘 것이 있나요?';

  @override
  String ritualStep(int current, int total) {
    return '질문 $current / $total';
  }

  @override
  String get ritualAnswerHint => '내 답변';

  @override
  String get ritualSend => '보내기';

  @override
  String get ritualSkip => '건너뛰기';

  @override
  String get ritualNotToday => '오늘은 안 할래요';

  @override
  String get ritualDoneMorning => '오늘 아침은 여기까지예요.';

  @override
  String get ritualDoneEvening => '오늘 저녁은 여기까지예요.';

  @override
  String get ritualNothingTaken => '여기에는 저장할 것이 없어요. 언제든 채팅에서 말해 주세요.';

  @override
  String get ritualSettled => '지금은 더 물어볼 것이 없어요.';

  @override
  String get ritualSkipped => '알겠어요. 다음에 봐요.';

  @override
  String get ritualIsOff => '아침과 저녁 질문이 꺼져 있어요.';

  @override
  String get ritualEnded => '이 질문은 열린 지 오래되어 더 이상 답변을 받지 않아요.';

  @override
  String get ritualOtherAccount => '지금은 다른 계정으로 로그인되어 있어서 여기에는 아무것도 저장되지 않아요.';

  @override
  String ritualDayNote(String day) {
    return '이 답변은 $day에 기록돼요.';
  }

  @override
  String get ritualTurnOff => '끄기';

  @override
  String get ritualTurnOn => '켜기';

  @override
  String get ritualOffSaid => '아침과 저녁 질문을 껐어요. 설정에서 다시 켤 수 있어요.';

  @override
  String get ritualChoiceNotKept => '그 선택을 저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get ritualBackToToday => '오늘로 돌아가기';

  @override
  String get ritualSettingsTitle => '아침과 저녁 질문';

  @override
  String get ritualSettingsSub => '아침과 저녁에 오늘 화면에서 짧은 질문 몇 가지. 건너뛰어도 언제나 괜찮아요.';

  @override
  String get settingsNoticesTitle => '알림';

  @override
  String get settingsNoticesSub =>
      '직접 설정한 알림은 정해진 시간에 옵니다. LifeOS가 먼저 보내는 알림은 일주일에 최대 세 번이며 밤에는 오지 않습니다. 끄면 아무것도 오지 않습니다.';

  @override
  String get settingsNoticesBlocked =>
      '휴대전화에서 LifeOS 알림이 허용되지 않았습니다. 휴대전화 설정에서 바꿀 수 있습니다.';

  @override
  String get startShowRiver => '하루의 흐름 보기';

  @override
  String get healthNeedsSignIn =>
      '먼저 로그인하세요. 건강 데이터 권한은 계정에 속하므로, 계정이 없으면 아무것도 묻거나 읽지 않아요.';

  @override
  String healthNeedsPermission(String source) {
    return '먼저 LifeOS에서 건강 데이터를 허용하세요. 그다음 무엇을 읽어도 되는지 $source에서 물어봐요.';
  }

  @override
  String healthStoreNotHere(String source) {
    return '이 휴대폰에서는 $source를 사용할 수 없어요. 수면과 운동은 LifeOS에 직접 말해도 돼요.';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source가 설치되어 있지 않거나 업데이트가 필요해요. 먼저 처리한 뒤 다시 시도하세요.';
  }

  @override
  String get healthStoreGet => '스토어 열기';

  @override
  String healthSheetFailed(String source) {
    return '$source 권한 화면이 열리지 않았어요. 아무것도 읽지 않았어요.';
  }

  @override
  String get importPickerFailed =>
      '파일 창이나 파일을 열 수 없었습니다. 아무것도 변경되지 않았습니다. 다시 시도하거나 다른 파일을 선택하세요.';

  @override
  String get confirmSwitchTitle => '저장하기 전에 묻기';

  @override
  String get confirmSwitchSub =>
      '끄면 채팅에 쓴 명확한 새 지출이 바로 저장되고 “묻지 않고 저장됨”으로 표시되며, 실행 취소할 수 있습니다. 나머지는 계속 묻습니다.';

  @override
  String get confirmSwitchCardOff => '명확한 지출은 묻지 않고 저장';

  @override
  String get confirmSwitchCardOn => '저장하기 전에 다시 묻기';

  @override
  String get confirmSwitchSaidOff =>
      '이제부터 명확한 새 지출은 묻지 않고 저장합니다. 실행 취소할 수 있고, 나머지는 계속 묻습니다. 되돌리려면 “저장하기 전에 물어봐”라고 쓰세요.';

  @override
  String get confirmSwitchSaidOn => '저장하기 전에 묻습니다.';

  @override
  String get openChoiceTitle => '선택할 항목이 있습니다';

  @override
  String openChoiceLastCommon(String value) {
    return '마지막 공통 값: $value';
  }

  @override
  String get openChoiceNoCommon => '아직 공통 값이 없습니다';

  @override
  String get openChoiceKeepBoth => '둘 다 유지';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개에 선택이 남아 있습니다. 합계에는 마지막 공통 값을 사용합니다';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '기록 $_temp0개는 합계에 포함되지 않았습니다: 공통 값 없음';
  }

  @override
  String get recordFieldDirection => '방향';

  @override
  String get recordFieldTxType => '거래 유형';

  @override
  String get recordFieldAvgPrice => '평균 가격';

  @override
  String get recordFieldOdometerKm => '주행 거리계(km)';

  @override
  String get recordFieldEnergyKwh => '전력량(kWh)';

  @override
  String get recordFieldSets => '세트';

  @override
  String get recordFieldReps => '반복 횟수';

  @override
  String get recordFieldAvgHeartRate => '평균 심박수';

  @override
  String get recordFieldMaxHeartRate => '최고 심박수';

  @override
  String get recordFieldHrZoneMinutes => '심박 구간별 시간(분)';

  @override
  String get recordFieldDistanceKm => '거리(km)';

  @override
  String get recordFieldZoneMinutes => '구간별 시간(분)';

  @override
  String get recordFieldSodiumMg => '나트륨(mg)';

  @override
  String get recordFieldPotassiumMg => '칼륨(mg)';

  @override
  String get recordFieldMagnesiumMg => '마그네슘(mg)';

  @override
  String get recordFieldOmega3G => '오메가-3(g)';

  @override
  String get recordFieldIronMg => '철분(mg)';

  @override
  String get recordFieldVitB12Mcg => '비타민 B12(µg)';

  @override
  String get recordFieldVitDIu => '비타민 D(IU)';

  @override
  String get recordFieldZincMg => '아연(mg)';

  @override
  String get recordFieldGlycemicLoad => '혈당 부하';

  @override
  String get recordFieldPortionGrams => '1회 분량(g)';

  @override
  String get recordFieldLeftArmCm => '왼팔(cm)';

  @override
  String get recordFieldRightArmCm => '오른팔(cm)';

  @override
  String get recordFieldLeftThighCm => '왼쪽 허벅지(cm)';

  @override
  String get recordFieldRightThighCm => '오른쪽 허벅지(cm)';

  @override
  String get recordFieldLeftCalfCm => '왼쪽 종아리(cm)';

  @override
  String get recordFieldRightCalfCm => '오른쪽 종아리(cm)';

  @override
  String get recordFieldShouldersCm => '어깨(cm)';

  @override
  String get recordFieldLabName => '검사실';

  @override
  String get recordFieldBurnoutScore => '번아웃 점수';

  @override
  String get recordFieldMentalClarity => '정신적 명료함';

  @override
  String get recordFieldDeepWorkHours => '몰입 작업(시간)';

  @override
  String get recordFieldBreathworkMinutes => '호흡 운동(분)';

  @override
  String get recordFieldIntakeTiming => '복용 시점';

  @override
  String get recordFieldScheduledTimes => '예정 시각 목록';

  @override
  String get recordFieldIsCyclic => '주기적 복용';

  @override
  String get recordFieldCycleDaysOn => '복용일 수';

  @override
  String get recordFieldCycleDaysOff => '쉬는 날 수';

  @override
  String get recordFieldScheduledTime => '예정 시각';

  @override
  String get recordFieldIsTaken => '복용함';

  @override
  String get recordFieldCompletedDaysJson => '완료한 날';

  @override
  String get recordFieldScore => '점수';
}
