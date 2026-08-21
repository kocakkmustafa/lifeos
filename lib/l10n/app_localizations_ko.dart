// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get health => '건강';

  @override
  String get finance => '재정';

  @override
  String get education => '교육';

  @override
  String get life => '라이프';

  @override
  String get profile => '프로필';

  @override
  String get steps => '걸음';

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
  String get edit => '편집';

  @override
  String get add => '추가';

  @override
  String get search => '검색';

  @override
  String get loading => '로드 중...';

  @override
  String get error => '오류';

  @override
  String get success => '성공';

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
  String get medicalDisclaimerTitle => '의학적 면책 조항';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS는 개인의 건강 지표를 기록하기 위한 도구입니다. 본 앱은 질병의 진단, 치료 또는 의료적 조언 제공을 목적으로 하지 않습니다. 앱의 데이터와 인사이트는 자격을 갖춘 의료 전문가를 대체할 수 없습니다.\n\nLifeOS 데이터만을 근거로 건강 관련 결정을 내리지 마세요. 약물, 치료 또는 새로운 생활 습관을 변경하기 전에 반드시 면허가 있는 의료 제공자와 상담하세요.\n\n응급 상황에서는 즉시 현지 응급 전화번호로 연락하세요.\n\nLifeOS를 사용함으로써 본 면책 조항에 동의한 것으로 간주됩니다.';

  @override
  String get medicalDisclaimerAcceptCheckbox => '면책 조항을 읽었으며 동의합니다';

  @override
  String get medicalDisclaimerAcceptButton => '계속';

  @override
  String get medicalDisclaimerCloseButton => '닫기';

  @override
  String get close => '닫기';

  @override
  String get restorePurchases => '복원';

  @override
  String get restoreCompleted => '복원이 완료되었습니다.';

  @override
  String get subscriptionActivated => '구독이 활성화되었습니다.';

  @override
  String get addVehicle => '차량 추가';

  @override
  String get invalidNumber => '유효한 숫자를 입력하세요';

  @override
  String get biologicalAge => '생물학적 나이';

  @override
  String get brainTopBarLabel => '브레인';

  @override
  String get brainCrossPatternsHero => '교차 패턴.';

  @override
  String brainInsightsLoadError(Object error) {
    return '인사이트를 불러오지 못했습니다: $error';
  }

  @override
  String get brainAskSectionLabel => '브레인에게 묻기';

  @override
  String get brainAskHelper =>
      '당신의 생활 데이터를 바탕으로 질문해 보세요 — 예: \"가장 잘 잔 날엔 무엇을 하고 있나요?\"';

  @override
  String get brainAskThinking => '브레인이 생각 중…';

  @override
  String get brainAskButton => '브레인에게 묻기';

  @override
  String get brainDisclaimerShort => '제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainInsightsEmpty =>
      '아직 패턴이 없어요 — 브레인에는 최소 5일의 겹치는 데이터가 필요합니다.\n같은 두 가지(예: 기분 + 수면)를 5일간 기록하면 첫 번째 영역 간 연결이 여기에 나타납니다.';

  @override
  String get brainInsightsEmptyCta => '템플릿으로 시작하기';

  @override
  String get brainInsightActionCta => '이것을 루틴으로 만들기';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return '$total개의 관계를 포착했어요 — 그중 $strong개가 강한 신호입니다. 어떤 걸 살펴볼까요?';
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
  String get brainInsightsLast90Days => '지난 90일';

  @override
  String get brainNoStrongInFilter => '이 필터에는 강한 패턴이 없습니다.';

  @override
  String get brainCorrelationFootnote =>
      '패턴은 상관관계입니다. 강도 ≥ 0.85 확실 · 0.60–0.85 가능. 인과관계를 의미하지 않으며, 함께 움직이는 신호입니다.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '\"$a\"이(가) 올라갈수록 \"$b\"도 올라가는 경향이 있습니다.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '\"$a\"이(가) 올라갈수록 \"$b\"는 내려가는 경향이 있습니다.';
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
  String get brainInsightHideWrong => '틀림 · 숨기기';

  @override
  String get brainMiniChartInsufficient => '데이터 부족';

  @override
  String get brainAskFieldHint => '브레인에게 질문해 보세요…';

  @override
  String get brainAnswerNeedsModel =>
      '채팅에는 기기 내 AI 모델이 필요합니다(설정 → \"브레인 AI 다운로드\"). 그전까지는 위 패턴이 루틴을 기록할수록 데이터에서 드러나는 연결을 보여줍니다.';

  @override
  String get brainAnswerRoleTag => '브레인';

  @override
  String brainAnswerGroundedCells(Object count) {
    return '$count개 셀 기반 — 오직 당신의 데이터.';
  }

  @override
  String get brainSettingsTopBar => '브레인 설정';

  @override
  String get brainSettingsSubtitle => '기기 내 브레인의 상태, 개인정보, 관리 — 모두 당신의 통제 아래에.';

  @override
  String get brainSettingsPrivacySection => '🔒 개인정보';

  @override
  String get brainSettingsAiModelSection => '🧩 AI 모델 상태';

  @override
  String brainSettingsModelReadError(Object error) {
    return '모델 상태를 읽지 못했습니다: $error';
  }

  @override
  String get brainSettingsPreparing => '준비 중…';

  @override
  String get brainSettingsDownloadAi => '브레인 AI 다운로드';

  @override
  String get brainModelDownloadConfirmTitle => 'AI 모델을 다운로드할까요?';

  @override
  String get brainModelDownloadConfirmBody =>
      '온디바이스 AI 모델은 대용량 다운로드입니다(약 2.4 GB). Wi-Fi 권장 — 모바일 데이터 사용 시 요금이 발생할 수 있습니다. 선택 사항입니다: LifeOS의 다른 모든 기능은 모델 없이도 작동하며, 데이터는 기기 밖으로 나가지 않습니다.';

  @override
  String get brainModelDownloadConfirmCta => '다운로드';

  @override
  String get brainSettingsCycleSection => '🩸 생리 / 주기 추적';

  @override
  String get brainSettingsCycleDesc =>
      '전부 기기에만 저장됩니다. 켜면 오늘 화면에 주기 카드가 나타나고, 단계 정보가 기분/수면과 함께 인사이트에 반영됩니다.';

  @override
  String get brainSettingsOpenCycleTracking => '주기 추적 켜기';

  @override
  String get brainSettingsCycleCardOpened => '오늘 화면에 주기 카드를 켰습니다.';

  @override
  String get brainSettingsStatsSection => '📊 브레인 통계';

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
    return '셀 수를 읽지 못했습니다: $error';
  }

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
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      '당신의 브레인은 암호화되어 기기에 남습니다. 제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainSettingsPrivacyCard =>
      '당신의 브레인은 100% 기기 내에 있으며 암호화되어 있습니다(sqlite3mc). 개인 데이터는 절대 외부로 나가지 않습니다. 가격/뉴스/날씨를 위한 익명 쿼리만 전송됩니다.';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'AI 브레인이 아직 다운로드되지 않았습니다. 다운로드하면 하루를 자동으로 구성하고 브레인에 개인적인 질문을 할 수 있습니다. 그전까지는 직접 입력한 정보에서만 패턴을 찾습니다.';

  @override
  String get brainSettingsModelLabel => '모델';

  @override
  String get brainSettingsTierLabel => '등급';

  @override
  String get brainSettingsStatusLabel => '상태';

  @override
  String get brainSettingsStatusLoaded => '로드됨';

  @override
  String get brainSettingsStatusDownloaded => '다운로드됨';

  @override
  String get brainSettingsStatusNotDownloaded => '다운로드 안 됨';

  @override
  String get brainSettingsCapabilitiesLabel => '기능';

  @override
  String get brainTierBasic => '기본 (텍스트만)';

  @override
  String get brainTierStandard => '표준 (텍스트 + RAG)';

  @override
  String get brainTierFull => '전체 (멀티모달)';

  @override
  String get brainTierNone => '없음';

  @override
  String get brainCapabilityGenerate => '텍스트 생성';

  @override
  String get brainCapabilityEmbed => '의미 검색';

  @override
  String get brainCapabilityFunctionCall => '구조화된 추출';

  @override
  String get brainCapabilityTranscribe => '음성을 텍스트로 변환';

  @override
  String get brainCapabilityVision => '시각적 이해';

  @override
  String get brainSettingsCellCountEmpty =>
      '브레인에 아직 지식 셀이 없습니다. \"브레인 설정\"으로 시드하거나 \"Z-리포트\"로 하루를 처리하세요.';

  @override
  String brainSettingsCellCount(Object count) {
    return '브레인에 $count개의 지식 셀이 있습니다.';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'AI 모델을 다운로드/로드하는 중… 첫 모델은 크므로(~2.4GB) Wi-Fi를 권장합니다. 완료되면 상태가 업데이트됩니다.';

  @override
  String get brainSettingsDownloadSuccess =>
      'AI 브레인 준비 완료 ✅ — 이제 제안이 기기에서 생성됩니다.';

  @override
  String get brainSettingsDownloadFailed =>
      '모델을 로드하지 못했습니다. 필요 사항: 네트워크 + 충분한 기기 메모리(embedder/1B용 HuggingFace 토큰). 다시 시도할 수 있습니다.';

  @override
  String get brainSettingsResetDone => '브레인이 초기화되었습니다.';

  @override
  String get brainSettingsResetDialogBody =>
      '브레인의 모든 지식 셀(건강 프로필, 목표, 처리된 날들, 추출된 패턴)이 영구적으로 삭제됩니다.';

  @override
  String get brainSettingsResetIrreversible => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get brainSettingsCancel => '취소';

  @override
  String get brainSetupTopBar => '브레인 설정';

  @override
  String get brainSetupTitle => '브레인을 시드하기';

  @override
  String get brainSetupSubtitle =>
      '입력하는 정보는 기기에 저장되어 당신만의 브레인을 만듭니다. 클라우드로 전송되지 않으며, 원하는 만큼만 공유하면 됩니다 — 모두 선택 사항입니다.';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 건강 프로필';

  @override
  String get brainSetupHealthDesc =>
      '브레인이 제안을 안전하게 유지하도록 하기 위함입니다 — 입력하는 내용은 진단이 아니라 맥락일 뿐입니다.';

  @override
  String get brainSetupDiseasesLabel => '질환';

  @override
  String get brainSetupDiseasesHint => '예: 제2형 당뇨병';

  @override
  String get brainSetupAllergiesLabel => '알레르기';

  @override
  String get brainSetupAllergiesHint => '예: 땅콩, 꽃가루';

  @override
  String get brainSetupMedicationsLabel => '약물';

  @override
  String get brainSetupMedicationsHint => '예: 메트포르민';

  @override
  String get brainSetupSupplementsLabel => '보충제';

  @override
  String get brainSetupSupplementsHint => '예: 비타민 D, 오메가-3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 지금의 나';

  @override
  String get brainSetupCurrentSelfHint => '지금의 자신을 어떻게 표현하나요?';

  @override
  String get brainSetupDreamSelfSection => '✨ 꿈꾸는 나';

  @override
  String get brainSetupDreamSelfHint => '어떤 사람이 되고 싶나요?';

  @override
  String get brainSetupGoalsSection => '🎯 목표';

  @override
  String get brainSetupGoalsDesc => '구체적이어도, 추상적이어도 됩니다.';

  @override
  String get brainSetupGoalsLabel => '당신의 목표';

  @override
  String get brainSetupGoalsHint => '마라톤 완주 / 화면 시간 줄이기…';

  @override
  String get brainSetupSeeding => '브레인 생성 중…';

  @override
  String get brainSetupBuildButton => '내 브레인 만들기';

  @override
  String get brainSetupSkipButton => '지금은 건너뛰기';

  @override
  String get brainSetupNeedAtLeastOne =>
      '브레인을 만들려면 정보를 하나 이상 추가하세요(질환, 목표, 또는 \"지금의 나\").';

  @override
  String brainSetupBuiltSnack(Object count) {
    return '브레인이 $count개의 정보로 만들어졌습니다.';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return '브레인이 $count개의 정보로 만들어졌습니다. 이제 오직 당신의 데이터만으로 하루를 읽을 준비가 되었습니다.';
  }

  @override
  String get brainSetupResultEmpty =>
      '브레인에 추가할 정보를 찾지 못했습니다. 원한다면 항목을 채우고 다시 시도하세요.';

  @override
  String get brainSetupResultRoleTag => '브레인 · 생성됨';

  @override
  String get brainSetupDisclaimer =>
      '입력한 정보는 기기에 남습니다. 제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainSetupAddButton => '추가';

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
  String get brainZReportTopBar => 'Z-리포트';

  @override
  String get brainZReportTitle => '하루를 브레인에 처리하기';

  @override
  String get brainZReportSubtitle =>
      '저녁에 몇 문장으로 하루를 이야기하세요 — 브레인은 오직 당신의 데이터에서만 배우며 기기 안에서 비공개로 유지됩니다.';

  @override
  String get brainZReportVoiceSection => '🎙 음성 리포트';

  @override
  String get brainZReportVoiceDesc =>
      '녹음을 시작하고 하루를 이야기한 뒤 멈추세요. 변환되면 아래 텍스트를 편집할 수 있으며, 직접 입력할 수도 있습니다.';

  @override
  String get brainZReportFoodSection => '🍽 음식 사진';

  @override
  String get brainZReportFoodDesc =>
      '식사를 촬영하세요 — AI가 준비되면 각 사진을 자동으로 분석합니다(음식 종류 + 양).';

  @override
  String get brainZReportTakePhoto => '사진 찍기';

  @override
  String get brainZReportPickGallery => '갤러리에서 선택';

  @override
  String get brainZReportAutoAnalyzed => 'AI가 준비되면 자동으로 분석됩니다.';

  @override
  String get brainZReportProcessSection => '📝 하루 처리하기';

  @override
  String get brainZReportProcessing => '브레인이 처리 중…';

  @override
  String get brainZReportEmptyNote =>
      '처리하려면 먼저 하루를 몇 문장으로 이야기하거나 음식 사진을 추가하세요.';

  @override
  String get brainZReportNoMetrics =>
      '이 리포트에서는 아직 측정 가능한 것을 추출하지 못했습니다. AI 브레인을 다운로드하면 하루를 자동으로 구성합니다.';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count개의 측정값이 브레인에 처리되었습니다. 당신의 하루가 영역 간 패턴의 일부가 되었습니다.';
  }

  @override
  String get brainZReportResultRoleTag => '브레인 · 처리됨';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '다음 지표는 확인을 기다리고 있습니다(중복 집계 의심): $metrics.';
  }

  @override
  String get brainZReportTranscriptHint =>
      '오늘 무엇을 했나요? 예: \"물 2리터를 마시고, 8천 보를 걷고, 저녁에 30분 산책했어요…\"';

  @override
  String get brainZReportTranscribing => '변환 중…';

  @override
  String get brainZReportStopRecording => '녹음 중지';

  @override
  String get brainZReportStartRecording => '녹음 시작';

  @override
  String get brainZReportRecordingPulse => '녹음 중';

  @override
  String get brainZReportDisclaimer =>
      '수집된 데이터는 기기에 남습니다. 제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainCycleOptInQuestion => '생리 / 주기를 추적하시겠어요?';

  @override
  String get brainCycleOptInPrivacy =>
      '전부 기기에만 저장되며 절대 외부로 나가지 않습니다. 언제든 끄고 모든 데이터를 삭제할 수 있습니다.';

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
  String get brainCycleStatusOptional => '상태 (선택)';

  @override
  String get brainCycleClear => '지우기';

  @override
  String get brainCycleSaving => '저장 중…';

  @override
  String get brainCycleSave => '저장';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value일';
  }

  @override
  String get brainCycleChange => '변경';

  @override
  String get brainCycleTodaysPhase => '오늘의 단계';

  @override
  String get brainCycleEdit => '편집';

  @override
  String get brainCycleLengthRow => '주기 길이';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count일';
  }

  @override
  String get brainCycleStatusRow => '상태';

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
  String get brainMoodErrorRead => '지금은 읽을 수 없습니다. 데이터는 기기에서 안전합니다.';

  @override
  String get brainMoodRetry => '다시 시도';

  @override
  String get brainMoodTodayLabel => '오늘';

  @override
  String get brainMoodEditLink => '편집';

  @override
  String get brainMoodRow => '당신의 기분';

  @override
  String get brainEnergyRow => '에너지';

  @override
  String get brainMoodFormTitle => '오늘 기분은 어때요?';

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
  String get brainMoodHistoryDisconnected => '연결할 수 없습니다. 데이터는 기기에서 안전합니다.';

  @override
  String get brainMoodHistoryEmpty => '아직 기분 기록이 없습니다. 첫 기록을 남겨 보세요.';

  @override
  String get brainMoodHistoryLast30 => '지난 30일';

  @override
  String get brainMoodHistorySubtitle => '날마다의 기분. 높을수록 좋습니다.';

  @override
  String get brainMoodHistoryRecentEntries => '최근 기록';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · 에너지 $energy/5';
  }

  @override
  String get brainStreakCurrent => '현재 연속';

  @override
  String get brainStreakLongest => '최장';

  @override
  String brainStreakRestart(Object days) {
    return '다시 시작해요 — 최고 기록은 $days일이었어요 💪';
  }

  @override
  String get brainStreakOneDay => '1일';

  @override
  String brainStreakDays(Object count) {
    return '$count일';
  }

  @override
  String get brainStreakFreezeActive => '프리즈 활성 — 연속 기록이 보호됩니다';

  @override
  String get brainStreakHeatmapEmpty => '아직 데이터가 없습니다. 첫날을 완료하세요.';

  @override
  String get brainStreakLegendCompleted => '완료';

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
  String get brainDomainDailySummaryEmpty => '오늘의 요약이 아직 없습니다. 하루가 지나면서 채워집니다.';

  @override
  String get educationAreaTitle => '영역 · 교육';

  @override
  String get educationPillToday => '오늘';

  @override
  String get educationPillCourses => '강의';

  @override
  String get educationPillBooks => '도서';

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
  String get educationPillPomodoro => '뽀모도로';

  @override
  String get educationPillPlan => '계획';

  @override
  String get educationPillReview => '평가';

  @override
  String get educationAddTaskTemplateChip => '+ 작업 / 템플릿 추가';

  @override
  String get educationHubSheetTitle => '교육 · 작업 / 템플릿 추가';

  @override
  String get educationHubSheetSubtitle => '빠른 작업, 준비된 템플릿 또는 고급 도구.';

  @override
  String get educationSectionQuickAdd => '빠른 추가';

  @override
  String get educationHubNewTaskTitle => '새 작업';

  @override
  String get educationHubNewTaskSub => '강의, 도서, 과제 추가';

  @override
  String get educationHubNewBookTitle => '새 도서';

  @override
  String get educationHubNewBookSub => '읽기 목록에 추가';

  @override
  String get educationSectionStudyTemplates => '학습 템플릿';

  @override
  String get educationHubPomodoroVariantsTitle => '뽀모도로 변형';

  @override
  String get educationHubPomodoroVariantsSub => '클래식 25/5, 52/17, 90분 · 5가지';

  @override
  String get educationHubStudyTechniquesTitle => '학습 기법';

  @override
  String get educationHubStudyTechniquesSub => '분산 반복, 능동 회상, 파인만';

  @override
  String get educationSectionAdvancedTools => '고급 도구';

  @override
  String get educationHubWeeklyPlanningTitle => '주간 계획';

  @override
  String get educationHubWeeklyPlanningSub => '12시간 배분';

  @override
  String get educationHubWeeklyReviewTitle => '주간 평가';

  @override
  String get educationHubWeeklyReviewSub => '시간, 세션, ROI 요약';

  @override
  String get educationHubRoutineTemplatesTitle => '루틴 템플릿';

  @override
  String get educationHubRoutineTemplatesSub => '아침 학습 블록';

  @override
  String get educationHubHistoryTitle => '기록';

  @override
  String get educationHubHistorySub => '완료된 모든 작업';

  @override
  String get educationHeroThisWeek => '이번 주';

  @override
  String get educationHeroStudyLabel => '학습';

  @override
  String get educationPomodoroAppBar => '교육 · 뽀모도로';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return '$session번째 세션 · $minutes분 남음.';
  }

  @override
  String get educationPomodoroFocusMode => '집중 모드';

  @override
  String get educationPomodoroShortBreak => '짧은 휴식';

  @override
  String get educationPomodoroLongBreak => '긴 휴식';

  @override
  String get educationPomodoroPause => '일시정지';

  @override
  String get educationPomodoroResume => '계속';

  @override
  String get educationPomodoroBreak => '휴식';

  @override
  String get educationPomodoroReset => '초기화';

  @override
  String get educationPomodoroTodaySessions => '오늘의 세션';

  @override
  String get educationPomodoroTodayTotalFocus => '오늘 총 집중 시간';

  @override
  String get educationHistoryAppBar => '교육 · 기록';

  @override
  String get educationHistoryStudyHistory => '학습 기록';

  @override
  String get educationHistorySubtitle => '일관성과 최근 몇 주.';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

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
  String get educationHistoryConsistencyHeatmap => '일관성 히트맵';

  @override
  String get educationHistoryLast90Days => '최근 90일';

  @override
  String get educationRoutineEditorAppBar => '교육 · 일정 편집';

  @override
  String get educationRoutineEditorNoBlocks => '이 날의 블록이 없습니다';

  @override
  String get educationRoutineEditorAddBlock => '블록 추가';

  @override
  String get educationRoutineEditorNewBlock => '새 블록';

  @override
  String get educationRoutineEditorAddStudyBlock => '학습 블록 추가';

  @override
  String get educationRoutineEditorTitleHint => '제목 (예: 아침 학습)';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return '시작: $time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return '종료: $time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => '주제 (선택)';

  @override
  String get educationTaskDetailTitleFallback => '작업';

  @override
  String get educationTaskDetailNotFound => '작업을 찾을 수 없습니다.';

  @override
  String get educationTaskDetailNoEstimate => '예상 없음';

  @override
  String get educationTaskDetailCompleted => '완료됨';

  @override
  String get educationTaskDetailInProgress => '진행 중';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '오늘 $minutes분 학습함';
  }

  @override
  String get educationTaskDetailProgress => '진행률';

  @override
  String get educationTaskDetailAddSession => '학습 세션 추가';

  @override
  String get educationTaskDetailMinutesHint => '분';

  @override
  String get educationTaskDetailAddSessionButton => '세션 추가';

  @override
  String get educationTaskDetailMarkCompleted => '완료로 표시';

  @override
  String get educationTaskDetailTaskCompleted => '작업 완료';

  @override
  String get educationTaskDetailTodayActivity => '오늘의 활동';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes분 학습함';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes분 · $percent% 저장됨';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '교육 · 트래커';

  @override
  String get educationTrackerDetailNotFound => '트래커를 찾을 수 없습니다.';

  @override
  String get educationTrackerDetailCurrentProgress => '현재 진행률';

  @override
  String get educationTrackerDetailThisWeek => '이번 주';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '목표보다 $minutes분 뒤처짐';
  }

  @override
  String get educationTrackerDetailOnPlan => '계획대로';

  @override
  String get educationTrackerDetailGoals => '목표';

  @override
  String get educationTrackerDetailWeeklyGoal => '주간 목표';

  @override
  String get educationTrackerDetailMonthlyGoal => '월간 목표';

  @override
  String get educationTrackerDetailDeadline => '마감일';

  @override
  String get educationTrackerDetailHealthScore => '트래커 건강 점수';

  @override
  String educationTrackerDetailScore(Object score) {
    return '점수: $score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• 모든 것이 좋아 보여요!';

  @override
  String get educationTrackerDetailHealthLockedScore => '점수: 85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 꾸준한 기록...';

  @override
  String get educationTrackerDetailForecast => '장기 예측';

  @override
  String get educationTrackerDetailForecastLocked =>
      '현재 속도(주당 평균 140분)라면 연간 목표의 약 78%에 도달합니다.';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '적응형 목표 제안';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '주간 목표를 초과 달성 중이에요($percent%)! 목표를 10% 올릴까요?';
  }

  @override
  String get educationTrackerDetailApply => '적용';

  @override
  String get educationTrackerDetailAddToTomorrow => '내일 계획에 추가 (+30분)';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '주간 패키지에 추가';

  @override
  String get educationWeeklyReviewAppBar => '교육 · 주간 평가';

  @override
  String get educationWeeklyReviewExporting => '보고서를 내보내는 중...';

  @override
  String educationWeeklyReviewError(Object error) {
    return '오류: $error';
  }

  @override
  String get educationWeeklyReviewThisWeek => '이번 주';

  @override
  String get educationWeeklyReviewSubtitle => '주간 성과입니다.';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '주간 성과';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours 학습';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '이번 주 목표의 $score%를 달성했어요.';
  }

  @override
  String get educationWeeklyReviewBySubject => '과목별';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AI 코치 · 다음 주';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => '목표 자동 조정';

  @override
  String get educationAnalyticsAppBar => '교육 · 분석';

  @override
  String get educationAnalyticsSubtitle => '지난 30일의 지도.';

  @override
  String get educationAnalyticsKpiTotalHours => '총 시간';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => '연속 기록';

  @override
  String get educationAnalyticsKpiFocusPercent => '집중 %';

  @override
  String get educationAnalyticsDailyHours => '최근 30일 · 일일 시간';

  @override
  String get educationAnalyticsLegendLow => '적음';

  @override
  String get educationAnalyticsLegendHigh => '많음';

  @override
  String get educationAnalyticsLegendToday => '오늘';

  @override
  String get educationAnalyticsFocusByHour => '시간대별 집중 강도';

  @override
  String get educationAnalyticsSubjectDistribution => '과목 분포';

  @override
  String get educationAnalyticsFootnote =>
      '집중 %는 뽀모도로 중 방해와 휴대폰 사용을 반영합니다. 시간별 강도는 최근 90일 이동 평균입니다.';

  @override
  String get educationWeeklyPlanAppBar => '교육 · 주간 계획';

  @override
  String get educationWeeklyPlanGoalLabel => '주간 목표';

  @override
  String get educationWeeklyPlanSetGoal => '목표를 설정하세요.';

  @override
  String get educationWeeklyPlanTotalHours => '주간 총 시간';

  @override
  String get educationWeeklyPlanAllocate => '시간 배분';

  @override
  String get educationWeeklyPlanDistribute => '목표 시간을 활성 강의에 배분하세요.';

  @override
  String get educationWeeklyPlanNoCourses => '계획할 강의가 없어요.';

  @override
  String get educationWeeklyPlanSave => '주간 계획 저장';

  @override
  String get educationWeeklyPlanSaved => '계획이 저장되었어요!';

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
  String get financeTopBarHome => '영역 · 재무';

  @override
  String get financeTopBarPortfolio => '재무 · 포트폴리오';

  @override
  String get financeTopBarBudget => '재무 · 예산';

  @override
  String get financeTopBarGoals => '재무 · 목표';

  @override
  String get financeTopBarNews => '재무 · 뉴스';

  @override
  String get financeTopBarNewEntry => '재무 · 새 거래';

  @override
  String get financeRoleTagFinance => '재무';

  @override
  String get financeRoleTagPlanner => '플래너';

  @override
  String get financeRoleTagGuide => '가이드';

  @override
  String get financeRoleTagCommentator => '해설자';

  @override
  String get financeAddTransactionTemplateChip => '+ 거래 / 템플릿 추가';

  @override
  String get financeHubSheetTitle => '재무 · 거래 / 템플릿 추가';

  @override
  String get financeHubSheetSubtitle => '빠른 거래, 준비된 금융 템플릿 또는 관리.';

  @override
  String get financeSectionQuickTransaction => '빠른 거래';

  @override
  String get financeHubQuickEntryTitle => '빠른 거래 입력';

  @override
  String get financeHubQuickEntrySub => '수입, 지출, 이체 · 하나의 양식에서';

  @override
  String get financeSectionFinanceTemplates => '금융 템플릿';

  @override
  String get financeHubBudgetSystemsTitle => '예산 시스템';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20, 제로 기반, 봉투 · 4가지 시스템';

  @override
  String get financeHubInvestmentStrategiesTitle => '투자 전략';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA, 3-Fund, 60/40, All Weather, FIRE';

  @override
  String get financeHubDebtPlansTitle => '부채 상환 계획';

  @override
  String get financeHubDebtPlansSub => '스노우볼, 어밸런치, 통합';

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
  String get financeHubSubscriptionsSub => '활성 + 미사용 보기';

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
  String get financeEntryDefaultTitle => '재무';

  @override
  String get financeEntryNounIncome => '수입';

  @override
  String get financeEntryNounExpense => '지출';

  @override
  String get financeEntryNounSavings => '저축';

  @override
  String get financeEntryNounRecord => '기록';

  @override
  String get financeEntryTodaysTotal => '오늘 총액';

  @override
  String get financeEntryAmountLabel => '금액';

  @override
  String get financeEntryCategoryLabel => '카테고리';

  @override
  String get financeEntryTargetInvestmentLabel => '대상 투자';

  @override
  String get financeEntryNoteHint => '메모 (선택 사항)';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$noun 저장';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '오늘의 $noun 기록';
  }

  @override
  String get financeEntryInvalidAmountSnack => '유효한 금액을 입력하세요';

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
  String get financeCategoryGroceries => '장보기';

  @override
  String get financeCategoryFood => '음식';

  @override
  String get financeCategoryTransport => '교통';

  @override
  String get financeCategoryBills => '청구서';

  @override
  String get financeCategoryHealth => '건강';

  @override
  String get financeCategoryEntertainment => '엔터테인먼트';

  @override
  String get financeCategoryEducation => '교육';

  @override
  String get financeCategoryOther => '기타';

  @override
  String get financeQuickAiCategorized => '\"장보기\" 카테고리로 표시했습니다.';

  @override
  String get financeQuickAiCategorizedDetail =>
      '위치 + 금액 + 시간 → Migros 마트 패턴과 일치했습니다. 잘못된 경우 아래에서 변경하세요.';

  @override
  String get financeBudgetSectionCategories => '카테고리';

  @override
  String get financeBudgetSectionFixedExpenses => '고정 지출 (자동)';

  @override
  String get financeRulesBackLabel => '재무';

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
      '\"거래가 들어오면 이 규칙들을 순서대로 확인하여 가장 먼저 일치하는 카테고리가 지정됩니다.\"';

  @override
  String get financeRulesStatActive => '활성 규칙';

  @override
  String get financeRulesStatTotal => '전체 규칙';

  @override
  String get financeRulesStatAccuracy => '정확도';

  @override
  String financeRulesDeletedSnack(Object name) {
    return '\"$name\" 규칙이 삭제되었습니다';
  }

  @override
  String get financeRulesFooterNote =>
      '규칙은 순서대로 실행됩니다. 일치하는 항목이 없으면 AI가 카테고리를 제안합니다. 승인하거나 수정하면 다음에 학습합니다.';

  @override
  String get financeRulesDismissDelete => '삭제';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '우선순위 $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '\"아직 규칙이 없습니다. 하나 추가하면 향후 거래가 자동으로 분류됩니다.\"';

  @override
  String get financeRulesCreateFirstButton => '+ 첫 규칙 만들기';

  @override
  String get financeRulesEditorTitle => '새 규칙.';

  @override
  String get financeRulesEditorSubtitle =>
      '\"조건을 작성하고 대상 카테고리를 선택하세요. 첫 거래에서 테스트하겠습니다.\"';

  @override
  String get financeRulesEditorIfLabel => '조건';

  @override
  String get financeRulesFieldDescription => '설명';

  @override
  String get financeRulesFieldAmount => '금액';

  @override
  String get financeRulesFieldAccount => '계좌';

  @override
  String get financeRulesContainsLabel => '포함하면';

  @override
  String get financeRulesValueHint => '스타벅스, 커피숍';

  @override
  String get financeRulesAssignCategoryLabel => '카테고리 지정';

  @override
  String get financeRulesCategoryHint => '카페';

  @override
  String get financeRulesApplyNote =>
      '\"이 규칙을 지난 30일간의 거래에 적용합니다. 일치하는 항목은 자동으로 분류됩니다.\"';

  @override
  String get financeRulesCancelButton => '취소';

  @override
  String get financeRulesSaveButton => '규칙 저장';

  @override
  String get financeGoalsSectionActive => '활성 목표';

  @override
  String get financeGoalsSectionCompleted => '완료됨';

  @override
  String get financeGoalsHeaderLabel => '전체 목표 진행률';

  @override
  String get financeNewsSectionMarketSummary => '시장 요약';

  @override
  String get financeNewsHeroTitle => '오늘의 헤드라인.';

  @override
  String get financeNewsEmptyState => '뉴스가 없습니다.';

  @override
  String financeNewsErrorPrefix(Object error) {
    return '오류: $error';
  }

  @override
  String get financeNewsSentimentPositive => '상승';

  @override
  String get financeNewsSentimentNegative => '하락';

  @override
  String get financeNewsSentimentNeutral => '중립';

  @override
  String get financePortfolioSectionAllocation => '배분';

  @override
  String get financePortfolioSectionHoldings => '보유 자산';

  @override
  String get financePortfolioSectionMonthlySummary => '월간 요약';

  @override
  String get financePortfolioNetWorthLabel => '순자산';

  @override
  String get financePortfolioLast30Days => '지난 30일';

  @override
  String get financeSubsBackLabel => '재무';

  @override
  String get financeSubsAddButton => '+ 구독 추가';

  @override
  String get financeSubsCancelBothLink => '둘 다 취소 →';

  @override
  String get financeSubsFooterNote =>
      '사용 데이터는 저장된 은행 명세서와 앱 실행 빈도를 기반으로 계산됩니다.';

  @override
  String get financeSubsUnusedBadge => '미사용';

  @override
  String get healthTopBarLabel => '영역 · 건강';

  @override
  String get healthPillToday => '오늘';

  @override
  String get healthPillTraining => '운동';

  @override
  String get healthPillNutrition => '영양';

  @override
  String get healthPillSleep => '수면';

  @override
  String get healthPillStress => '스트레스';

  @override
  String get healthPillMedication => '약';

  @override
  String get healthPillMeasurement => '측정';

  @override
  String get healthPillBloodwork => '혈액 검사';

  @override
  String get healthAddRoutineLog => '+ 루틴 / 기록 추가';

  @override
  String get healthStressNowLevel => '현재 스트레스 수준';

  @override
  String get healthStressCalm => '차분함';

  @override
  String get healthStressVeryHigh => '매우 높음';

  @override
  String get healthStressSaveNow => '지금 기록';

  @override
  String get healthLast24Hours => '지난 24시간';

  @override
  String get healthStressLevelLabel => '스트레스 수준';

  @override
  String healthStressSavedSnack(Object level) {
    return '스트레스 $level/10 저장됨';
  }

  @override
  String get healthNewMeasurement => '새 측정';

  @override
  String get healthMeasurementType => '측정 유형';

  @override
  String get healthMeasureWeight => '체중 (kg)';

  @override
  String get healthMeasureBodyFat => '체지방률 (%)';

  @override
  String get healthMeasureWaist => '허리 (cm)';

  @override
  String get healthMeasureHip => '엉덩이 (cm)';

  @override
  String get healthMeasureChest => '가슴 (cm)';

  @override
  String get healthMeasureArm => '팔 (cm)';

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
    return '$type: $value 저장됨';
  }

  @override
  String get healthHubSheetTitle => '건강 · 루틴 / 기록 추가';

  @override
  String get healthHubSheetSubtitle => '빠른 기록, 준비된 템플릿 또는 관리 센터를 선택하세요.';

  @override
  String get healthQuickLog => '빠른 기록';

  @override
  String get healthAddActivity => '활동 추가';

  @override
  String get healthAddActivitySub => '운동, 식사, 측정 — 하나의 양식으로';

  @override
  String get healthReadyTemplates => '준비된 템플릿';

  @override
  String get healthWorkoutPrograms => '운동 프로그램';

  @override
  String get healthWorkoutProgramsSub =>
      'StrongLifts, PPL, Couch to 5K · 8개 프로그램';

  @override
  String get healthNutritionPlans => '영양 플랜';

  @override
  String get healthNutritionPlansSub => '지중해식, 키토, 간헐적 단식, 감량/증량 · 9개 플랜';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => '보충제 스택';

  @override
  String get healthSupplementStacksSub => '아침, 저녁, 프리워크아웃 · 8개 스택';

  @override
  String get healthManagement => '관리';

  @override
  String get healthTrainingManagementMenu => '운동 관리';

  @override
  String get healthTrainingManagementMenuSub => '계획, 세트, 진행';

  @override
  String get healthNutritionManagementMenu => '영양 관리';

  @override
  String get healthNutritionManagementMenuSub => '매크로 목표, 식단 템플릿';

  @override
  String get healthMedsSupplementMenu => '약 및 보충제';

  @override
  String get healthMedsSupplementMenuSub => '활성 요법';

  @override
  String get healthRoutinesMenu => '루틴';

  @override
  String get healthRoutinesMenuSub => '아침/저녁 프로토콜';

  @override
  String get healthTimelineMenu => '건강 타임라인';

  @override
  String get healthTimelineMenuSub => '이벤트, 마일스톤';

  @override
  String get healthRecoveryMenu => '회복 분석';

  @override
  String get healthRecoveryMenuSub => 'HRV, 수면, 스트레스 부하';

  @override
  String get healthStressAnalyticsMenu => '스트레스 분석';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX, 빈도';

  @override
  String get healthPss10Menu => 'PSS-10 척도';

  @override
  String get healthPss10MenuSub => '10문항 · 인지된 스트레스';

  @override
  String get healthIntegrationsMenu => '건강 연동';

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
  String get healthReadinessLabel => '준비도';

  @override
  String get healthMetricMovement => '활동량';

  @override
  String healthErrorWithDetail(Object error) {
    return '오류: $error';
  }

  @override
  String get healthBiologyVitalsHeader => '생체 & 활력 징후';

  @override
  String get healthVitalTrendsTitle => '활력 징후 추세와 패널.';

  @override
  String get healthVitalTrendsHeader => '활력 징후 추세';

  @override
  String get healthBloodPanelHeader => '혈액 패널';

  @override
  String get healthLastBloodPanel => '최근 혈액 패널';

  @override
  String get healthStatusNormal => '정상';

  @override
  String get healthNutrientPanelHeader => '영양소 패널';

  @override
  String get healthStatusLow => '낮음';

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
  String get healthBodyTrackingTitle => '신체 추적.';

  @override
  String get healthWeightTrend90d => '체중 추세 · 90일';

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
  String get healthLowProteinWarning => '단백질 섭취가 부족합니다 — 프로틴 셰이크를 고려해 보세요.';

  @override
  String get healthMacroCalories => '칼로리';

  @override
  String get healthMacroProtein => '단백질';

  @override
  String get healthMacroCarbs => '탄수화물';

  @override
  String get healthMacroFat => '지방';

  @override
  String get healthTrainingTopBarLabel => '건강 · 운동';

  @override
  String get healthFitnessBodyHeader => '피트니스 & 신체';

  @override
  String get healthTrainingFormTitle => '운동과 컨디션.';

  @override
  String get healthWeeklyProgressHeader => '주간 진행';

  @override
  String get healthSparklineSoon => '스파크라인 (곧 제공)';

  @override
  String get healthTrainingProgramHeader => '운동 프로그램';

  @override
  String get healthNoPlan => '계획 없음';

  @override
  String healthActiveMinutes(Object minutes) {
    return '활동 $minutes분';
  }

  @override
  String get healthBodyCompositionHeader => '신체 구성';

  @override
  String get healthNoDataYet => '아직 데이터가 없습니다.';

  @override
  String get healthStatWeight => '체중';

  @override
  String get healthStatFat => '지방';

  @override
  String get healthStatMuscle => '근육';

  @override
  String get healthWellnessTopBarLabel => '건강 · 웰니스 점수';

  @override
  String get healthWellnessScoreTitle => '웰니스 점수';

  @override
  String get healthDailyReadinessSubtitle => '일일 준비도';

  @override
  String get healthTotalWellness => '전체 웰니스';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '신뢰도가 낮습니다 ($percent%). 일부 데이터가 없습니다 (수면, HRV 또는 활동).';
  }

  @override
  String get healthDomainDistribution => '영역별 분포';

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
  String get healthFactors => '요인';

  @override
  String get healthSuggestion => '제안';

  @override
  String get healthMedicalDisclaimer => '정보 제공 목적이며 의학적 조언이 아닙니다.';

  @override
  String get healthMedTopBarLabel => '건강 · 약';

  @override
  String get healthMedSupplementHeader => '약 & 보충제';

  @override
  String get healthTodaysScheduleTitle => '오늘의 일정.';

  @override
  String get healthTodaysScheduleHeader => '오늘의 일정';

  @override
  String get healthNoMedsToday => '오늘 예정된 약이 없습니다.';

  @override
  String get healthInteractionWarning => '상호작용 경고';

  @override
  String get healthInteractionWarningBody =>
      '마그네슘과 항생제를 2시간 이내에 복용하면 상호작용이 있을 수 있습니다.';

  @override
  String get healthSupplementStackHeader => '보충제 스택';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return '약을 저장할 수 없습니다: $error';
  }

  @override
  String get healthVitalsTopBarLabel => '건강 · 활력 징후';

  @override
  String get healthVitalSignalsTitle => '활력 신호.';

  @override
  String get healthBloodworkTopBarLabel => '건강 · 생체 · 혈액 검사';

  @override
  String get healthAllMarkersTitle => '모든 마커.';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count개 마커 · 3개 범위 초과';
  }

  @override
  String get healthAddPanelButton => '+ 패널 추가';

  @override
  String get healthDownloadPdf => 'PDF로 다운로드';

  @override
  String get healthShareWithDoctor => '의사와 공유';

  @override
  String get healthBloodworkFooterHelp =>
      '패널 PDF를 드래그 앤 드롭하거나 사진을 찍으면 AI가 마커를 자동으로 추출합니다. 참고 범위는 검사실별로 정규화됩니다.';

  @override
  String get healthBloodworkEntryTitle => '새 기록';

  @override
  String get healthMarkerLabel => '마커';

  @override
  String get healthNoteOptionalHint => '메모 (선택)';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker 저장됨';
  }

  @override
  String get healthMarkerSearchHint => '마커 검색…';

  @override
  String get healthStatusOutOfOptimal => '최적 범위 밖';

  @override
  String get healthMarkerNotFound => '마커를 찾을 수 없습니다';

  @override
  String get healthEnterNewValue => '새 값 입력';

  @override
  String get healthReferenceRange => '참고 범위';

  @override
  String get healthStatusOptimal => '최적';

  @override
  String get healthStatusBorderlineLong => '경계';

  @override
  String get healthStatusHigh => '높음';

  @override
  String get healthWhenLow => '낮을 때';

  @override
  String get healthWhenHigh => '높을 때';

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
  String get healthTrainingManagementTitle => '운동 관리';

  @override
  String get healthAddProgram => '프로그램 추가';

  @override
  String get healthMedsManagementTitle => '약 & 보충제';

  @override
  String get healthNutritionLabTitle => '영양 랩';

  @override
  String get healthRoutinesManagementTitle => '일일 & 주간 루틴';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 평가';

  @override
  String get healthTimelineScreenTitle => '건강 타임라인';

  @override
  String get healthConnectScreenTitle => '건강 연동';

  @override
  String get healthAnalyticsScreenTitle => '건강 분석';

  @override
  String homeTopBarAreas(Object date) {
    return '5개 영역 · $date';
  }

  @override
  String get homeDomainHealth => '건강';

  @override
  String get homeDomainFinance => '재무';

  @override
  String get homeDomainEducation => '교육';

  @override
  String get homeDomainLife => '라이프';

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
    return '$hours시간 수면';
  }

  @override
  String homeMetricStreak(Object days) {
    return '연속 $days일';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '오늘 $minutes분';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total 작업';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '정렬 $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '습관 $count개';
  }

  @override
  String get lifeTopBarHome => '영역 · 라이프';

  @override
  String get lifeTopBarHabits => '라이프 · 습관';

  @override
  String get lifeTopBarQuarterlyPlan => '라이프 · 분기 계획';

  @override
  String get lifeTopBarGoals => '라이프 · 목표';

  @override
  String get lifeTopBarCharacter => '라이프 · 인격';

  @override
  String get lifeTopBarMeditation => '라이프 · 명상';

  @override
  String get lifeTopBarBreathing => '라이프 · 호흡';

  @override
  String get lifeTopBarVision => '라이프 · 비전';

  @override
  String get lifeTopBarLifestyle => '라이프 · 라이프스타일';

  @override
  String get lifeTopBarFreedom => '라이프 · 자유 시뮬레이터';

  @override
  String get lifeTopBarGratitude => '라이프 · 감사';

  @override
  String get lifeCenterScreenTitle => '라이프 센터';

  @override
  String get lifePillToday => '오늘';

  @override
  String get lifePillGoals => '목표';

  @override
  String get lifePillAlignment => '정렬';

  @override
  String get lifePillCharacter => '인격';

  @override
  String get lifePillVision => '비전';

  @override
  String get lifeRoleTagPsychologist => '심리상담사';

  @override
  String get lifeAddLife => '+ 라이프 추가';

  @override
  String get lifeHeroAlignmentThisMonth => '이번 달 정렬';

  @override
  String get lifeTodayAlignmentQuestion => '오늘 당신의 가치관과 얼마나 일치했나요?';

  @override
  String get lifeTodayHabits => '오늘의 습관';

  @override
  String get lifeTodayJournal => '오늘의 저널';

  @override
  String get lifeHabitsLoading => '습관 불러오는 중…';

  @override
  String get lifeNoHabitsYet => '아직 습관이 없습니다.';

  @override
  String get lifeAddHabit => '습관 추가';

  @override
  String get lifeGoalsLoading => '목표 불러오는 중…';

  @override
  String get lifeNoActiveQuarterlyPlan => '활성 분기 계획이 없습니다.';

  @override
  String get lifeCreateQuarterlyPlanCta => '분기 계획 만들기';

  @override
  String get lifeGoalTotal => '합계';

  @override
  String get lifeThisQuarter => '이번 분기';

  @override
  String get lifeMonthlyAlignmentTrend => '월간 정렬 추세';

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
  String get lifeTrendNotEnoughData => '아직 데이터가 충분하지 않습니다';

  @override
  String get lifeCharacterEmptyMessage => '전용 농장 화면에서 인격 특성을 관리하세요.';

  @override
  String get lifeOpenCharacterFarm => '인격 농장 열기';

  @override
  String get lifeVisionEmptyMessage => '1/3/5/10년 비전을 전용 노트에 작성하세요.';

  @override
  String get lifeOpenVisionNotebook => '비전 노트 열기';

  @override
  String get lifeJournalHint => '오늘 무슨 생각을 하고 있나요?';

  @override
  String get lifeSaveArrow => '저장 →';

  @override
  String get lifeJournalDefaultTitle => '저널';

  @override
  String get lifeJournalSaved => '저널을 저장했습니다';

  @override
  String get lifeHubTitle => '라이프 · 추가';

  @override
  String get lifeHubSubtitle => '목표, 템플릿, 도구 — 모두 한 메뉴에.';

  @override
  String get lifeHubSectionGoalMgmt => '목표 및 관리';

  @override
  String get lifeHubNewGoal => '새 목표';

  @override
  String get lifeHubNewGoalSub => 'SMART 목표 만들기';

  @override
  String get lifeHubQuarterlyPlan => '분기 계획';

  @override
  String get lifeHubQuarterlyPlanSub => '12주 · 비전 → 작업';

  @override
  String get lifeHubHabits => '습관';

  @override
  String get lifeHubHabitsSub => '추적 + 진행 상황';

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
  String get lifeHubSectionTemplates => '라이프 템플릿';

  @override
  String get lifeHubHabitFrameworks => '습관 프레임워크';

  @override
  String get lifeHubMeditationPrograms => '명상 프로그램';

  @override
  String get lifeHubBreathingExercises => '호흡 운동';

  @override
  String get lifeHubGratitudeJournalTemplate => '감사 및 저널';

  @override
  String get lifeHubGoalFrameworks => '목표 프레임워크';

  @override
  String get lifeHubSectionTools => '라이프 도구';

  @override
  String get lifeHubProjects => '프로젝트';

  @override
  String get lifeHubProjectsSub => '진행 중인 분기 프로젝트';

  @override
  String get lifeHubCharacterFarm => '인격 농장';

  @override
  String get lifeHubCharacterFarmSub => '특성 6개 · 장기 습관';

  @override
  String get lifeHubVisionNotebook => '비전 노트';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10년 꿈';

  @override
  String get lifeHubFreedomSimulator => '자유 시뮬레이터';

  @override
  String get lifeHubFreedomSimulatorSub => '수동 소득 대 지출 런웨이';

  @override
  String get lifeHubLifeJournal => '라이프 저널';

  @override
  String get lifeHubLifeJournalSub => '순간의 감정 + 매일의 성찰';

  @override
  String get lifeHubBreathingSub => '연습 화면';

  @override
  String get lifeHubGratitudeJournal => '감사 일기';

  @override
  String get lifeHubGratitudeJournalSub => '3가지 · 저녁 의식';

  @override
  String get lifeHubMeditationProgramsSub => '프로그램 6개 · 7~30일';

  @override
  String get lifeHabitsTitle => '습관';

  @override
  String get lifeHabitsEmptyTitle => '아직 추가된 습관이 없습니다';

  @override
  String get lifeHabitsEmptyHint => '아래 + 버튼을 눌러 시작하세요';

  @override
  String get lifeHabitsAllDone => '훌륭해요! 모든 습관 완료!';

  @override
  String get lifeHabitsKeepGoing => '계속하세요, 거의 다 왔어요!';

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
  String get lifeAddHabitButton => '습관 추가';

  @override
  String get lifeQpEmptyTitle => '활성 분기 계획이 없습니다';

  @override
  String get lifeQpEmptyBody => '12주 계획을 세우고\n중요한 일에 에너지를 집중하세요.';

  @override
  String get lifeQpCreateButton => '분기 계획 만들기';

  @override
  String get lifeQpNotStarted => '계획이 아직 시작되지 않았습니다';

  @override
  String get lifeQpCompleted => '계획 완료';

  @override
  String get lifeQpVision => '비전';

  @override
  String get lifeQpVisionPlaceholder => '분기 비전을 작성하려면 누르세요...';

  @override
  String get lifeQpAddFirstGoal => '+ 버튼을 눌러 첫 목표를 추가하세요 (최대 4개)';

  @override
  String get lifeQpTimelineTitle => '12주 타임라인';

  @override
  String get lifeQpVisionStatementTitle => '비전 선언문';

  @override
  String get lifeQpVisionHint => '이번 분기를 무엇에 관한 것으로 만들고 싶나요?';

  @override
  String get lifeSave => '저장';

  @override
  String get lifeNewGoalTitle => '새 목표';

  @override
  String get lifeEditGoalTitle => '목표 편집';

  @override
  String get lifeGoalName => '목표 이름';

  @override
  String get lifeDescriptionOptional => '설명 (선택)';

  @override
  String get lifeModule => '모듈';

  @override
  String get lifeTargetValue => '목표값';

  @override
  String get lifeUnit => '단위';

  @override
  String get lifeCurrentValue => '현재값';

  @override
  String get lifePriorityRange => '우선순위 (1-4)';

  @override
  String get lifeAdd => '추가';

  @override
  String get lifeUpdate => '업데이트';

  @override
  String get lifeModuleHealth => '건강';

  @override
  String get lifeModuleEducation => '교육';

  @override
  String get lifeModuleFinance => '재정';

  @override
  String get lifeModuleLife => '라이프';

  @override
  String get lifeDeleteGoalTitle => '목표 삭제';

  @override
  String get lifeCancel => '취소';

  @override
  String get lifeDelete => '삭제';

  @override
  String get lifeDeletePlanTitle => '계획 삭제';

  @override
  String get lifeDeletePlanConfirm => '이 분기 계획을 삭제하시겠습니까?';

  @override
  String get lifeCenterDailyAlignment => '일일 정렬';

  @override
  String get lifeCenterScoreEducation => '교육';

  @override
  String get lifeCenterScoreHealth => '건강';

  @override
  String get lifeCenterScoreFinance => '재정';

  @override
  String get lifeCenterScoreLifeCenter => '라이프 센터';

  @override
  String get lifeCenterScoreSleep => '수면';

  @override
  String get lifeCenterLongTermQuestion => '오늘 장기 목표를 위해 무엇을 했나요?';

  @override
  String get lifeCenterEntryHint => '예: 시험공부 2시간, 입사 지원 3건...';

  @override
  String get lifeCenterCategory => '카테고리';

  @override
  String get lifeCenterAddEntry => '기록 추가';

  @override
  String get lifeCenterNoEntries => '아직 기록이 없습니다. 진행 상황을 되돌아보세요.';

  @override
  String get lifeCenterEmptyEntryWarning => '진행 상황에 대해 무언가 적어보세요';

  @override
  String get lifeGoalCreateTitle => '목표 만들기';

  @override
  String get lifeGoalCreateSubtitle => 'SMART 목표 정의';

  @override
  String get lifeGoalInfoSection => '목표 정보';

  @override
  String get lifeGoalFieldTitle => '제목';

  @override
  String get lifeGoalTitleHint => '목표 이름';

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
  String get lifeGoalCatEducation => '교육';

  @override
  String get lifeGoalCatCareer => '커리어';

  @override
  String get lifeGoalCatRelationships => '관계';

  @override
  String get lifeGoalCatPersonalGrowth => '자기계발';

  @override
  String get lifeGoalTermType => '기간 유형';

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
  String get lifeGoalUnitHint => 'km, 원, 권...';

  @override
  String get lifeGoalDeadline => '마감일';

  @override
  String get lifeGoalPickDate => '날짜 선택...';

  @override
  String get lifeGoalMilestones => '마일스톤';

  @override
  String get lifeGoalAddMilestone => '마일스톤 추가';

  @override
  String get lifeGoalPriority => '우선순위';

  @override
  String get lifeGoalPriorityLow => '낮음';

  @override
  String get lifeGoalPriorityMedium => '보통';

  @override
  String get lifeGoalPriorityHigh => '높음';

  @override
  String get lifeGoalPriorityCritical => '긴급';

  @override
  String get lifeGoalCreateButton => '목표 만들기';

  @override
  String get lifeGoalActiveGoals => '활성 목표';

  @override
  String get lifeMilestoneDialogTitle => '마일스톤';

  @override
  String get lifeMilestoneNameHint => '하위 목표 이름';

  @override
  String get lifeMilestoneDateOptional => '날짜 선택 (선택)';

  @override
  String get lifeGoalEmptyTitleWarning => '목표 제목을 입력하세요';

  @override
  String get lifeGoalCreated => '목표가 생성되었습니다';

  @override
  String get lifeLifestyleHubTitle => '라이프스타일 허브';

  @override
  String get lifeLifestyleTabWatch => '시청';

  @override
  String get lifeLifestyleTabLibrary => '라이브러리';

  @override
  String get lifeLifestyleTabPlay => '게임';

  @override
  String get lifeLifestyleAddComingSoon => '곧 제공: 활동 추가';

  @override
  String get lifeLifestyleEmptyWatch => '아직 영화나 드라마가 없습니다';

  @override
  String get lifeLifestyleEmptyRead => '아직 책이 없습니다';

  @override
  String get lifeLifestyleEmptyPlay => '아직 게임이나 취미가 없습니다';

  @override
  String get lifeMeditationTitle => '명상 프로그램';

  @override
  String get lifeMeditationSubtitle => '초급부터 고급까지 가이드 연습';

  @override
  String get lifeMeditationSessions => '세션';

  @override
  String get lifeMeditationStart => '프로그램 시작';

  @override
  String get lifeBreathingTitle => '4분 호흡.';

  @override
  String get lifeBreathingPhaseInhale => '들이쉬기';

  @override
  String get lifeBreathingPhaseHold => '멈추기';

  @override
  String get lifeBreathingPhaseExhale => '내쉬기';

  @override
  String get lifeBreathingRhythm => '리듬';

  @override
  String get lifeBreathingPatternBox => '박스';

  @override
  String get lifeBreathingPatternCalm => '차분함';

  @override
  String get lifeBreathingPatternBalance => '균형';

  @override
  String get lifeBreathingPatternLong => '롱';

  @override
  String get lifeBreathingPause => '일시정지';

  @override
  String get lifeBreathingResume => '계속';

  @override
  String get lifeCharacterTitle => '인격 농장.';

  @override
  String get lifeCharacterAvgLast30d => '평균 · 최근 30일';

  @override
  String get lifeCharacterFooter =>
      '특성 점수는 저널, 습관, 재정, 기분 데이터의 상관관계로부터 자동 계산됩니다. 직접 수정할 수 없으며, 살아가면서 변합니다.';

  @override
  String get lifeFreedomTitle => '자유까지 얼마나?';

  @override
  String get lifeFreedomNetWorth => '순자산';

  @override
  String get lifeFreedomPassiveIncome => '수동 소득';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ 월 · 배당 + 이자';

  @override
  String get lifeFreedomMonthlySpendLabel => '월별 지출 희망액';

  @override
  String get lifeFreedomAssumptions => '가정';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '월별 DCA';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '예상 연간 수익률';

  @override
  String get lifeFreedomAssumptionInflation => '인플레이션';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '안전 인출';

  @override
  String get lifeFreedomAssumptionTargetCapital => '목표 자본';

  @override
  String get lifeFreedomDisclaimer =>
      '이것은 추정치이며 투자 조언이 아닙니다. 가정에서 모델을 조정할 수 있습니다.';

  @override
  String get lifeGratitudeTitle => '오늘의 감사.';

  @override
  String get lifeGratitudePrompt => '\"오늘의 3가지...\"';

  @override
  String get lifeGratitudeHint1 => '첫 번째...';

  @override
  String get lifeGratitudeHint2 => '두 번째...';

  @override
  String get lifeGratitudeHint3 => '세 번째...';

  @override
  String get lifeGratitudeSkip => '건너뛰기';

  @override
  String get lifeGratitudeSaved => '오늘의 감사를 저장했습니다.';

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
  String get lifeVisionEdit => '편집';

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
  String get lifeVisionFooter => '비전은 목표와 정렬 패널에 반영됩니다. 목표 정렬 보기 →';

  @override
  String get lifeProjectDetailHeader => '프로젝트 상세';

  @override
  String get lifeProjectStatus => '상태';

  @override
  String get lifeProjectCompleted => '완료됨';

  @override
  String get lifeProjectInProgress => '진행 중';

  @override
  String get lifeProjectMilestones => '마일스톤';

  @override
  String get lifeProjectRequiredResources => '필요한 자원';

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
  String get miscVehicleHubSheetSubtitle => '주유, 정비, 지출 또는 정비 템플릿을 추가하세요.';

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
  String get miscVehicleSectionTemplates => '정비 템플릿';

  @override
  String get miscVehicleTplScheduleTitle => '정비 일정';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · 표준';

  @override
  String get miscVehicleTplByFuelTitle => '연료 유형별';

  @override
  String get miscVehicleTplByFuelSub => '가솔린, 디젤, 하이브리드/EV 전용';

  @override
  String get miscVehicleTplSeasonalTitle => '계절 준비';

  @override
  String get miscVehicleTplSeasonalSub => '겨울(10월) · 여름(3월)';

  @override
  String get miscVehicleKpiConsumption => '연비';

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
      '여러 날에 걸친 구조, 점진적 진화. 단 하나의 습관보다 훨씬 깊은 변화.';

  @override
  String get miscSectionActive => '진행 중';

  @override
  String get miscProgramUnknown => '알 수 없음';

  @override
  String get miscProgramsSectionLibrary => '라이브러리';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '$total일 중 $currentDay일째';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days일';
  }

  @override
  String get miscProgramCtaActive => '진행 중';

  @override
  String get miscProgramStart => '프로그램 시작';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ \"$name\" 프로그램을 시작했습니다';
  }

  @override
  String miscLoadFailed(Object error) {
    return '불러오기 실패: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => '프로그램';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return '$currentDay일째 · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '\"$name\" 다시 시작됨';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ $day일째 완료 · 새 루틴 $count개 추가됨';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ $day일째 완료';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '\"$name\" 다시 시작됨';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ \"$name\" 프로그램을 시작했습니다';
  }

  @override
  String get miscProgramStartButton => '프로그램 시작';

  @override
  String get miscProgramSectionDays => '일정';

  @override
  String get miscProgramPauseButton => '프로그램 일시정지';

  @override
  String miscProgramPausedSnack(Object name) {
    return '\"$name\" 일시정지됨 — 언제든 다시 시작하세요';
  }

  @override
  String get miscProgramAbandonTitle => '프로그램을 그만둘까요?';

  @override
  String miscProgramAbandonBody(Object name) {
    return '\"$name\"이(가) 중단됩니다. 진행 상황은 저장되며 언제든 다시 시작할 수 있습니다.';
  }

  @override
  String get miscCancel => '취소';

  @override
  String get miscProgramAbandonConfirm => '그만두기';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '\"$name\" 중단됨';
  }

  @override
  String get miscProgramAbandonFooter => '프로그램 그만두기';

  @override
  String miscProgramDayLabel(Object day) {
    return '$day일째';
  }

  @override
  String get miscProgramPausedBadge => '일시정지됨';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '\"$name\"은(는) 현재 일시정지 상태입니다. 언제든 다시 시작하세요 — 멈춘 날부터 이어지며, 잃는 날은 없습니다.';
  }

  @override
  String get miscProgramResumeButton => '계속하기';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '오늘 — $day일째';
  }

  @override
  String get miscProgramTodayDone => '오늘 완료 ✓';

  @override
  String get miscProgramCompleteToday => '오늘 완료하기';

  @override
  String get miscProgramFinishedBadge => '완료';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days일 완료 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => 'Smart Builder에서 나만의 루틴 만들기';

  @override
  String get miscProgramRestartButton => '프로그램 다시 시작';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '$week주차 · 당신에게 보내는 편지';
  }

  @override
  String get miscProgramLetterPreparing => '편지를 준비하는 중…';

  @override
  String get miscZRaporuTopBarLabel => '라이프 · Z-리포트';

  @override
  String miscZRaporuReportCount(Object count) {
    return '리포트 $count개';
  }

  @override
  String get miscZRaporuTitle => '일일 Z-리포트';

  @override
  String get miscZRaporuSubtitle => '5분 만에 하루를 정리하세요';

  @override
  String get miscZRaporuMicroTip =>
      '일일 Z-리포트의 일관성을 높이세요! 지난 7일간 4개의 리포트를 보냈습니다.';

  @override
  String get miscZRaporuRecording => '녹음 중...';

  @override
  String get miscZRaporuTapToSpeak => '탭하여 말하기';

  @override
  String get miscZRaporuTextHint => '또는 여기에 입력하세요...';

  @override
  String get miscZRaporuExtractFields => '추출할 영역';

  @override
  String get miscZRaporuModuleHealth => '건강';

  @override
  String get miscZRaporuModuleFinance => '재정';

  @override
  String get miscZRaporuModuleEducation => '교육';

  @override
  String get miscZRaporuModuleLife => '라이프';

  @override
  String get miscZRaporuSubmit => '내 리포트 제출';

  @override
  String get miscZRaporuExtractedData => '추출된 데이터';

  @override
  String get miscZRaporuPreviousReports => '이전 리포트';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '데이터 $count개 추출됨';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => '텍스트를 입력하거나 녹음하세요';

  @override
  String get miscZRaporuProcessing => '리포트 처리 중...';

  @override
  String get miscPaywallDisclaimerHeader => '안내';

  @override
  String get miscPaywallDisclaimerBody =>
      '구독은 각 기간이 끝날 때 자동으로 갱신되며 언제든 취소할 수 있습니다. 결제는 App Store / Google Play를 통해 청구됩니다. ';

  @override
  String get miscPaywallRightOfWithdrawal => '철회권';

  @override
  String get miscPaywallTermsOfUse => '이용약관';

  @override
  String get miscPaywallPrivacyNotice => '개인정보 처리방침';

  @override
  String get miscPaywallFree => '무료';

  @override
  String get miscPaywallProductUnavailable =>
      '선택한 상품을 지금 스토어에서 가져올 수 없습니다. 몇 초 후 다시 시도하세요.';

  @override
  String get miscPaywallPurchasePending => '구매가 승인 대기 중입니다. 확인되면 알려드립니다.';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '복원 실패: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return '구매 실패: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain은(는) Premium 기능입니다';
  }

  @override
  String get miscPaywallLockedBody => '구독을 시작하여 모든 영역의 잠금을 해제하고 고급 분석을 이용하세요.';

  @override
  String get miscPaywallUpgrade => '업그레이드';

  @override
  String get miscWeeklyTopBarLabel => '라이프 · 회고';

  @override
  String get miscWeeklyTitle => 'Z-리포트';

  @override
  String get miscWeeklySectionEssence => '이번 주의 핵심';

  @override
  String get miscWeeklyAiRoleTag => '회고 · AI';

  @override
  String get miscWeeklySectionRetreat => '3가지 질문 리트릿';

  @override
  String get miscErrorStateTitle => '문제가 발생했습니다';

  @override
  String get onboardingConsentDialogTitle => '최종 확인';

  @override
  String get onboardingConsentIntro => 'LifeOS 사용을 시작하기 전에 다음 동의가 필요합니다:';

  @override
  String get onboardingConsentPrivacyTitle => '개인정보 처리방침을 읽고 동의합니다';

  @override
  String get onboardingConsentPrivacyLink => '개인정보 처리방침 읽기';

  @override
  String get onboardingConsentTermsTitle => '이용약관에 동의합니다';

  @override
  String get onboardingConsentTermsLink => '약관 읽기';

  @override
  String get onboardingConsentAiTitle => 'AI 기능 활성화 (요청이 Google Gemini로 전송됩니다)';

  @override
  String get onboardingConsentAiHint =>
      '과거 데이터는 AI 학습에 사용되지 않습니다. 나중에 나 → 개인정보에서 끌 수 있습니다.';

  @override
  String get onboardingConsentSyncTitle => '클라우드 동기화 (선택 사항)';

  @override
  String get onboardingConsentSyncHint => '기기 간 동기화를 위한 것입니다. 원하지 않으면 꺼 두세요.';

  @override
  String get onboardingConsentCancelButton => '취소';

  @override
  String get onboardingConsentConfirmButton => '확인하고 시작';

  @override
  String get onboardingRecoTopBar => '맞춤 추천';

  @override
  String get onboardingRecoTitle => '어디서부터 시작할까요?';

  @override
  String get onboardingRecoSubtitle =>
      '분야를 선택하세요 — 과학적 근거가 있는 시작 세트를 추천해 드릴게요.';

  @override
  String get onboardingRecoFocusSleep => '더 나은 수면';

  @override
  String get onboardingRecoFocusFitness => '활동';

  @override
  String get onboardingRecoFocusMind => '마음 / 스트레스';

  @override
  String get onboardingRecoFocusLearning => '학습 / 집중';

  @override
  String get onboardingRecoFocusNutrition => '영양';

  @override
  String get onboardingRecoFocusNewHabit => '새로운 습관';

  @override
  String get onboardingRecoSeededNote => '온보딩 답변을 바탕으로 선택되었습니다 — 원하면 변경하세요.';

  @override
  String get onboardingRecoDailyTimeLabel => '하루 시간';

  @override
  String get onboardingRecoTimeLow => '적게 · 5분';

  @override
  String get onboardingRecoTimeMedium => '보통 · 15분';

  @override
  String get onboardingRecoTimeHigh => '충분히 · 45분';

  @override
  String get onboardingRecoStructureTitle => '가이드 프로그램을 원해요';

  @override
  String get onboardingRecoStructureSubtitle => '여러 날에 걸친 단계적 여정을 추가합니다.';

  @override
  String get onboardingRecoForYouLabel => '당신을 위해';

  @override
  String get onboardingRecoProgramLabel => '프로그램';

  @override
  String get onboardingRecoProgramSubtitle => '가이드 여정';

  @override
  String get onboardingRecoRoutinesLabel => '루틴';

  @override
  String get onboardingRecoAddAllButton => '모두 추가';

  @override
  String get onboardingRecoSkip => '지금은 건너뛰기';

  @override
  String get onboardingPersonaHeaderLabel => '정체성 선택';

  @override
  String get onboardingPersonaTitle => '당신은 누구인가요?';

  @override
  String get onboardingPersonaSubtitle =>
      '당신의 선택이 LifeOS를 당신 중심으로 구성합니다 — 대시보드, 기본 목표, AI 제안이 그에 맞춰 형성됩니다.';

  @override
  String get onboardingPersonaConfirmEmpty => '정체성을 선택하세요';

  @override
  String get onboardingPersonaConfirmSelected => '내 정체성 확인 →';

  @override
  String get onboardingPersonaAthleteTitle => '운동선수';

  @override
  String get onboardingPersonaAthleteTagline => '퍼포먼스, 회복, 훈련';

  @override
  String get onboardingPersonaProfessionalTitle => '전문직';

  @override
  String get onboardingPersonaProfessionalTagline => '생산성, 재무, 균형';

  @override
  String get onboardingPersonaStudentTitle => '학생';

  @override
  String get onboardingPersonaStudentTagline => '공부, 플래시카드, 집중';

  @override
  String get onboardingPersonaParentTitle => '부모';

  @override
  String get onboardingPersonaParentTagline => '가족, 루틴, 계획';

  @override
  String get onboardingPersonaRetireeTitle => '은퇴자';

  @override
  String get onboardingPersonaRetireeTagline => '건강, 사교, 취미';

  @override
  String get onboardingPersonaEntrepreneurTitle => '창업가';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR, 지표, 성장';

  @override
  String get onboardingPersonaCustomTitle => '사용자 지정';

  @override
  String get onboardingPersonaCustomTagline => '모든 대시보드 켜짐, 직접 설정';

  @override
  String get onboardingHealthAppBarTitle => '건강 프로필';

  @override
  String get onboardingHealthStep1Title => '기본 정보';

  @override
  String get onboardingHealthStep1Desc =>
      '기초대사량(BMR)과 총에너지소비량(TDEE)을 정확히 계산하기 위해 필요합니다.';

  @override
  String get onboardingHealthFillAllError => '모든 항목을 입력해 주세요';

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
  String get onboardingHealthStep2Desc => '현재 질환, 알레르기 또는 복용 약이 있나요?';

  @override
  String get onboardingHealthAddMedicalItem => '의료 항목 추가 (선택 사항)';

  @override
  String get onboardingHealthStep3Title => '주요 목표';

  @override
  String get onboardingHealthStep3Desc => '무엇을 이루고 싶나요?';

  @override
  String get onboardingHealthGoalCut => '체지방 감량';

  @override
  String get onboardingHealthGoalBulk => '근육 증량';

  @override
  String get onboardingHealthGoalMaintain => '유지';

  @override
  String get onboardingHealthGoalRecomp => '리컴포지션';

  @override
  String get onboardingHealthStep4Title => '활동 수준';

  @override
  String get onboardingHealthStep4Desc => '평균적으로 얼마나 활동적인가요?';

  @override
  String get onboardingHealthActivitySedentary => '비활동적 (1.2)';

  @override
  String get onboardingHealthActivityLight => '가벼움 (1.375)';

  @override
  String get onboardingHealthActivityModerate => '보통 (1.55)';

  @override
  String get onboardingHealthActivityActive => '활동적 (1.725)';

  @override
  String get onboardingHealthStep5Title => '식단 선호';

  @override
  String get onboardingHealthStep5Desc => '다량영양소를 어떻게 분배하고 싶나요?';

  @override
  String get onboardingHealthDietBalanced => '균형';

  @override
  String get onboardingHealthDietHighProtein => '고단백';

  @override
  String get onboardingHealthDietLowCarb => '저탄수화물';

  @override
  String get onboardingHealthStep6Title => '운동 구성';

  @override
  String get onboardingHealthStep6Desc => '주간 운동 분할을 정의하세요.';

  @override
  String get onboardingHealthStep6Placeholder => '분할 구성 초안... 지금은 다음을 누르세요.';

  @override
  String get onboardingHealthStep7Title => '운동 빌더';

  @override
  String get onboardingHealthStep7Desc => '날마다 할 운동을 선택하세요.';

  @override
  String get onboardingHealthStep7Placeholder =>
      '루틴을 만드세요... 유산소로 넘어가려면 다음을 누르세요';

  @override
  String get onboardingHealthStep8Title => '유산소 목표';

  @override
  String get onboardingHealthStep8Desc => '주간 목표 분.';

  @override
  String get onboardingHealthFieldMinPerWeek => '분 / 주';

  @override
  String get onboardingHealthStep9Title => '수분 목표';

  @override
  String get onboardingHealthStep9Desc => '체중 1kg당 35ml를 권장합니다.';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / 일';

  @override
  String get onboardingHealthStep10Title => '수면 목표';

  @override
  String get onboardingHealthStep10Desc => '하룻밤에 7~9시간을 목표로 하세요.';

  @override
  String get onboardingHealthFieldHours => '시간';

  @override
  String get onboardingHealthStep11Title => '검토 및 엔진 구성';

  @override
  String get onboardingHealthStep11Desc => '계산된 기준값은 다음과 같습니다.';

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
  String get onboardingHealthSubmitBuilding => '생성 중...';

  @override
  String get onboardingHealthSubmitButton => '설정 완료';

  @override
  String get onboardingWizardBack => '뒤로';

  @override
  String get onboardingFinanceAppBarTitle => '금융 설정';

  @override
  String get onboardingFinanceSkip => '건너뛰기';

  @override
  String get onboardingFinanceStep1Title => '소득 유형';

  @override
  String get onboardingFinanceStep1Subtitle => '주 소득은 어떻게 얻나요?';

  @override
  String get onboardingFinanceIncomeSalary => '급여';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '자영업';

  @override
  String get onboardingFinanceIncomeMixed => '혼합';

  @override
  String get onboardingFinancePayFreqLabel => '지급 주기';

  @override
  String get onboardingFinancePayWeekly => '매주';

  @override
  String get onboardingFinancePayBiweekly => '격주';

  @override
  String get onboardingFinancePayMonthly => '매월';

  @override
  String get onboardingFinanceStep2Title => '월간 수치';

  @override
  String get onboardingFinanceStep2Subtitle => '대략적인 월별 금액을 입력하세요.';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '월 소득';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '월 고정 지출';

  @override
  String get onboardingFinanceDailyNetBudget => '하루 순예산';

  @override
  String get onboardingFinanceStep3Title => '부채/의무';

  @override
  String get onboardingFinanceStep3Subtitle => '현재 부채나 지속적인 의무가 있나요?';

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
  String get onboardingFinanceStep4Subtitle => '투자 위험을 얼마나 감수할 수 있나요?';

  @override
  String get onboardingFinanceRiskConservative => '보수적';

  @override
  String get onboardingFinanceRiskBalanced => '균형';

  @override
  String get onboardingFinanceRiskAggressive => '공격적';

  @override
  String get onboardingFinanceHorizonLabel => '투자 기간';

  @override
  String get onboardingFinanceHorizonShort => '단기 (2년 미만)';

  @override
  String get onboardingFinanceHorizonMedium => '중기 (2~5년)';

  @override
  String get onboardingFinanceHorizonLong => '장기 (5년 이상)';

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
  String get onboardingFinanceStep6Subtitle => '재무 목표를 설정하세요.';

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
  String get onboardingFinanceStep7Subtitle => '금융 환경이 준비되었습니다.';

  @override
  String get onboardingFinanceSubmitButton => '설정 마치기';

  @override
  String get onboardingFinanceSummaryIncomeType => '소득 유형';

  @override
  String get onboardingFinanceSummaryPayFreq => '지급 주기';

  @override
  String get onboardingFinanceSummaryFixedExpense => '고정 지출';

  @override
  String get onboardingFinanceSummaryRiskProfile => '위험 성향';

  @override
  String get onboardingFinanceSummaryHorizon => '기간';

  @override
  String get onboardingFinanceSummaryAssets => '자산';

  @override
  String get onboardingFinanceSummaryTargetSavings => '목표 저축';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '자산 추가';

  @override
  String get onboardingFinanceAssetFieldType => '유형';

  @override
  String get onboardingFinanceAssetFieldName => '이름 (선택 사항)';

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
  String get routinesModuleLife => '라이프';

  @override
  String get routinesModuleEducation => '교육';

  @override
  String get routinesModuleFinance => '금융';

  @override
  String get routinesActiveHeading => '활성 루틴';

  @override
  String get routinesSearchHint => '루틴 검색…';

  @override
  String get routinesNoFilterMatch => '필터에 맞는 루틴이 없습니다';

  @override
  String get routinesEmptyTitle => '아직 루틴이 없습니다';

  @override
  String get routinesEmptySubtitle => '템플릿 라이브러리에서 선택하거나 처음부터 나만의 루틴을 만들어 보세요.';

  @override
  String get routinesBrowseTemplates => '템플릿 둘러보기';

  @override
  String get routinesDeleteDialogTitle => '루틴을 삭제할까요?';

  @override
  String get routinesCancel => '취소';

  @override
  String get routinesDelete => '삭제';

  @override
  String get routinesGentleStreakTooltip => '관대한 연속: 1회 건너뛰기 허용';

  @override
  String get routinesCompleteTodayTooltip => '오늘 완료';

  @override
  String get routinesDetailTopBarTitle => '루틴';

  @override
  String get routinesPillCritical => '필수';

  @override
  String get routinesPillGentleStreak => '관대한 연속';

  @override
  String get routinesPillStrictStreak => '엄격한 연속';

  @override
  String get routinesHeatmapSectionLabel => '최근 12주';

  @override
  String get routinesConsistencySectionLabel => '일관성 · 7일 평균';

  @override
  String get routinesEditButton => '편집';

  @override
  String get routinesCompleteTodayButton => '오늘 완료';

  @override
  String get routinesDeleteRoutineButton => '루틴 삭제';

  @override
  String get routinesTemplateSourceLabel => '템플릿 출처';

  @override
  String get routinesIdentityLabel => '정체성 · 이유';

  @override
  String get routinesNotesLabel => '메모';

  @override
  String get routinesConsistencyChartEmpty => '며칠을 완료하면 여기에 일관성 곡선이 나타납니다.';

  @override
  String get routinesBuilderEditTopBar => '편집';

  @override
  String get routinesBuilderNewTopBar => '새 루틴';

  @override
  String get routinesBuilderEditHeading => '루틴 편집';

  @override
  String get routinesBuilderNewHeading => '처음부터 루틴';

  @override
  String get routinesBuilderEditSubtitle =>
      '이 루틴의 항목을 업데이트하세요. 과거 완료 기록은 유지됩니다.';

  @override
  String get routinesBuilderNewSubtitle =>
      '템플릿 대신 직접 만든 루틴을 추가하세요. 모든 것이 한 화면에.';

  @override
  String get routinesBuilderNameLabel => '이름';

  @override
  String get routinesBuilderNameHint => '예: 아침 10분 명상';

  @override
  String get routinesBuilderIdentityLabel => '정체성 · 이유 (선택)';

  @override
  String get routinesBuilderIdentityHelp =>
      '이 루틴이 당신을 어떤 사람으로 만드나요? 정체성 기반 습관이 더 오래갑니다.';

  @override
  String get routinesBuilderIdentityHint => '예: 건강하고 규율 있는 사람이 되고 싶어요';

  @override
  String get routinesBuilderTrackTypeLabel => '어떻게 기록하나요?';

  @override
  String get routinesKindCheckbox => '체크';

  @override
  String get routinesKindQuantity => '횟수';

  @override
  String get routinesKindDuration => '시간 (분)';

  @override
  String get routinesKindTargetByDate => '기한';

  @override
  String get routinesKindAvoid => '끊기';

  @override
  String get routinesHealthSourceSteps => '걸음 수';

  @override
  String get routinesHealthSourceSleep => '수면';

  @override
  String get routinesHealthSourceWorkout => '운동';

  @override
  String get routinesModuleLifeChip => '라이프';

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
  String get routinesBuilderNotFoundSnack => '루틴을 찾을 수 없습니다';

  @override
  String get routinesBuilderNameRequiredSnack => '루틴에 이름이 필요합니다';

  @override
  String get routinesBuilderPickDaySnack => '최소 하루를 선택하세요';

  @override
  String get routinesAvoidExplainer =>
      '끊기 루틴: 하고 싶지 않은 것(음주, 화면, 흡연…)을 피합니다. 깨끗하게 보낸 날마다 표시하세요 — 연속 기록이 \"깨끗한 날\"을 셉니다.';

  @override
  String get routinesTargetHint3 => '목표 (예: 3)';

  @override
  String get routinesUnitHintGlass => '단위 (예: 잔)';

  @override
  String get routinesDurationHint20 => '시간(분) (예: 20)';

  @override
  String get routinesTargetHint5 => '목표 (예: 5)';

  @override
  String get routinesUnitHintKg => '단위 (예: kg)';

  @override
  String get routinesPickEndDate => '종료일 선택';

  @override
  String get routinesHealthAutoLabel => '건강에서 자동 완료 (선택)';

  @override
  String get routinesHealthStepsExplainer =>
      '일일 걸음 수가 7,000을 넘으면 Apple Health / Health Connect가 이 루틴을 자동으로 표시합니다. 권한은 기기에서 요청됩니다.';

  @override
  String get routinesHealthSleepExplainer =>
      '밤 수면이 6시간(360분)을 넘으면 이 루틴이 자동으로 완료됩니다. 권한은 기기에서 요청됩니다.';

  @override
  String get routinesHealthWorkoutExplainer =>
      '그날 기록된 운동이 있으면 이 루틴이 자동으로 완료됩니다. 권한은 기기에서 요청됩니다.';

  @override
  String get routinesAreaLabel => '어느 영역?';

  @override
  String get routinesFrequencyLabel => '빈도';

  @override
  String get routinesFreqDailySegment => '매일';

  @override
  String get routinesFreqSpecificDaysSegment => '특정 요일';

  @override
  String get routinesDescriptionLabel => '설명 (선택)';

  @override
  String get routinesDescriptionHint => '예: 매일 일어나자마자';

  @override
  String get routinesReminderLabel => '알림';

  @override
  String get routinesReminderNone => '알림 없음 (추가)';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      '알림 시스템은 다음 업데이트에서 제공됩니다. 지금은 저장만 됩니다.';

  @override
  String get routinesCriticalLabel => '필수 루틴';

  @override
  String get routinesCriticalSub => '이 루틴을 건너뛰면 그날은 \"미완\" 점수를 받습니다';

  @override
  String get routinesGentleStreakLabel => '관대한 연속';

  @override
  String get routinesGentleStreakSub =>
      '켜짐: 1회 건너뛰기 허용. 꺼짐: 엄격 — 한 번만 놓쳐도 연속이 초기화됩니다.';

  @override
  String get routinesSaveChangesButton => '변경 사항 저장';

  @override
  String get routinesSaveRoutineButton => '루틴 저장';

  @override
  String get routinesNotifTrackerComingSoon => '알림 및 트래커 연동은 다음 업데이트에서 제공됩니다.';

  @override
  String get routinesInsightsTopBar => '인사이트';

  @override
  String get routinesInsightsEmpty =>
      '아직 루틴이 없습니다. 루틴을 추가하고 완료하면 여기에 인사이트가 나타납니다.';

  @override
  String get routinesInsightsHeading => '루틴 인사이트';

  @override
  String get routinesStatActive => '활성 루틴';

  @override
  String get routinesStatTotalCompletions => '총 완료 수';

  @override
  String get routinesStatLast30 => '최근 30일';

  @override
  String get routinesStatConsistency => '일관성';

  @override
  String get routinesInsightMostConsistent => '가장 꾸준한';

  @override
  String get routinesInsightStrongestWeekday => '가장 강한 요일';

  @override
  String get routinesModuleBreakdownLabel => '모듈별 분석';

  @override
  String get routinesHealthSectionLabel => '건강';

  @override
  String get routinesHealthSyncDescription =>
      'Apple Health / Health Connect에서 걸음 수, 수면, 운동 데이터를 읽어 일치하는 루틴을 자동으로 완료합니다. 권한은 기기에서 요청됩니다.';

  @override
  String get routinesHealthSyncFailed => '건강 데이터를 읽을 수 없습니다 — 기기에서 권한이 필요합니다.';

  @override
  String get routinesHealthSyncNoMatch => '완료할 일치하는 건강 데이터를 찾을 수 없습니다.';

  @override
  String get routinesHealthSyncBusy => '동기화 중…';

  @override
  String get routinesHealthSyncButton => '건강 데이터와 동기화';

  @override
  String get routinesValueCheckInEnterValue => '오늘 값을 입력하세요';

  @override
  String get routinesValueCheckInValueHint => '값';

  @override
  String get routinesValueCheckInNoteHint => '메모 (선택)';

  @override
  String get routinesValueCheckInInvalidNumber => '유효한 숫자를 입력하세요';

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
  String get routinesTodayGentleStreakTooltip => '관대한 연속';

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
  String get settingsRowIdentityTitle => '내 정보';

  @override
  String get settingsRowIdentitySub => '생체 정보, 목표, 수면 시간대';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => '멘토 페르소나';

  @override
  String get settingsRowMentorPersonaSub => 'AI 코칭 톤 선택';

  @override
  String get settingsRowAiMemoryTitle => 'AI 메모리';

  @override
  String get settingsRowAiMemorySub => 'AI가 당신에 대해 기억하는 사실';

  @override
  String get settingsRowRoutinesTitle => '내 루틴';

  @override
  String get settingsRowRoutinesSub => '활성 루틴 보기, 완료, 편집';

  @override
  String get settingsRowInsightsTitle => '인사이트';

  @override
  String get settingsRowInsightsSub => '일관성, 가장 안정적인 루틴, 모듈 분포';

  @override
  String get settingsRowBrainSetupTitle => '브레인 설정';

  @override
  String get settingsRowBrainSetupSub => '건강 프로필 + 현재/이상적인 나 + 목표로 브레인 시드 생성';

  @override
  String get settingsRowBrainInsightsTitle => '브레인 인사이트';

  @override
  String get settingsRowBrainInsightsSub => '영역 간 패턴 + 브레인에 개인적인 질문하기';

  @override
  String get settingsRowZReportTitle => 'Z-리포트 (매일)';

  @override
  String get settingsRowZReportSub => '저녁에 음성/텍스트로 하루를 브레인에 기록';

  @override
  String get settingsRowBrainSettingsTitle => '브레인 설정';

  @override
  String get settingsRowBrainSettingsSub => '모델 상태 + 다운로드 + 개인정보 + 브레인 초기화';

  @override
  String get settingsRowProgramsTitle => '프로그램';

  @override
  String get settingsRowProgramsSub => '여러 날 프로그램 — 21일 아침 리셋 등';

  @override
  String get settingsRowHouseholdTitle => '가구';

  @override
  String get settingsRowHouseholdSub => '가족 / 파트너와 데이터 공유';

  @override
  String get settingsSectionFinance => '금융';

  @override
  String get settingsRowCategoryRulesTitle => '자동 카테고리 규칙';

  @override
  String get settingsRowCategoryRulesSub => '가맹점 → 카테고리 지정';

  @override
  String get settingsRowSubscriptionsTitle => '구독';

  @override
  String get settingsRowSubscriptionsSub => '활성 + 미사용 구독 추적';

  @override
  String get settingsSectionAccount => '계정';

  @override
  String get settingsRowSignInTitle => '로그인 / 회원가입';

  @override
  String get settingsRowSignInSub => '클라우드 동기화를 위해';

  @override
  String get settingsRowSignOutTitle => '로그아웃';

  @override
  String get settingsRowSignOutSub => '이 기기에서 클라우드 동기화가 중지됩니다';

  @override
  String get settingsSignOutDialogTitle => '로그아웃할까요?';

  @override
  String get settingsSignOutDialogBody =>
      '로컬 데이터는 이 기기에 남아 있습니다. 다시 로그인할 때까지 클라우드 동기화가 일시 중지됩니다.';

  @override
  String get settingsSignedOutSnack => '로그아웃되었습니다.';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return '로그아웃 실패: $error';
  }

  @override
  String get settingsRowPlansTitle => '요금제 / 업그레이드';

  @override
  String get settingsRowPlansSub => '무료 / 중급 / 풀 — 1개월 무료 체험';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsRowCategoriesTitle => '카테고리';

  @override
  String get settingsRowCategoriesSub => '활성 + 보관된 추적 카테고리';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => '템플릿 라이브러리';

  @override
  String get settingsRowTemplateLibrarySub => '60개 이상의 준비된 플랜 · 운동, 영양, 금융, 습관';

  @override
  String get settingsRowSyncNowTitle => '지금 동기화';

  @override
  String get settingsRowSyncNowSub => '클라우드와 수동 동기화';

  @override
  String get settingsSyncStartedSnack => '동기화를 시작했습니다.';

  @override
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsRowExportTitle => '내보내기';

  @override
  String get settingsRowExportSub => 'JSON / CSV 다운로드';

  @override
  String get settingsRowDoctorReportTitle => '의사용 리포트 (PDF)';

  @override
  String get settingsRowDoctorReportSub => '건강 데이터 요약을 공유하세요';

  @override
  String get doctorReportPeriodTitle => '리포트 기간';

  @override
  String get doctorReportPeriod7 => '최근 7일';

  @override
  String get doctorReportPeriod30 => '최근 30일';

  @override
  String get doctorReportPeriod90 => '최근 90일';

  @override
  String get doctorReportNote =>
      'PDF는 의료진과 공유하기 쉽도록 영어로 생성됩니다. 직접 공유하지 않는 한 어떤 것도 기기 밖으로 나가지 않습니다.';

  @override
  String get doctorReportGenerate => '생성 및 공유';

  @override
  String doctorReportFailed(Object error) {
    return '리포트를 생성하지 못했습니다: $error';
  }

  @override
  String get settingsRowBackupTitle => '백업';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => '보관함';

  @override
  String get settingsRowArchiveSub => '모든 월간 리포트';

  @override
  String get settingsSectionDiagnostics => '진단';

  @override
  String get settingsRowDiagnosticsTitle => '진단';

  @override
  String get settingsRowDiagnosticsSub => '앱 상태 로그, 크래시 리포트';

  @override
  String get settingsRowHealthLogsTitle => '상태 로그';

  @override
  String get settingsRowHealthLogsSub => '상세한 앱 상태 저널';

  @override
  String get settingsRowPrivacyTitle => '개인정보';

  @override
  String get settingsRowPrivacySub => 'GDPR 및 Sentry 옵트아웃';

  @override
  String get settingsRowPrivacyPolicyTitle => '개인정보 처리방침';

  @override
  String get settingsRowPrivacyPolicySub => '데이터 사용, GDPR, KVKK';

  @override
  String get settingsRowTermsTitle => '이용 약관';

  @override
  String get settingsRowTermsSub => '서비스 약관, 구독 규칙';

  @override
  String get settingsSectionAccountActions => '계정 작업';

  @override
  String get settingsRowDeleteAccountTitle => '내 계정 영구 삭제';

  @override
  String get settingsRowDeleteAccountSub => '모든 데이터가 삭제됩니다. 되돌릴 수 없습니다.';

  @override
  String get settingsAppFooter => 'LifeOS v1.5.0 · 오프라인 우선 개인 라이프 운영체제.';

  @override
  String get settingsDeleteDialogTitle => '계정 삭제';

  @override
  String get settingsDeleteConfirmWord => '삭제';

  @override
  String get settingsDeleteDialogIntro => '계정을 삭제하면 다음과 같이 됩니다:';

  @override
  String get settingsDeleteDialogBulletData => '• 모든 데이터(습관, 목표, 로그)가 삭제됩니다.';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 활성 구독이 있는 경우 App Store/Play에서 별도로 취소해야 합니다.';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• 이 작업은 되돌릴 수 없습니다.';

  @override
  String get settingsDeleteConfirmPrompt => '확인하려면 아래에 \"삭제\"를 입력하세요:';

  @override
  String get settingsCancelButton => '취소';

  @override
  String get settingsDeleteAccountButton => '내 계정 삭제';

  @override
  String get settingsAccountDeletedSnack => '계정이 삭제되었습니다. 로그아웃 중...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return '계정을 삭제할 수 없습니다: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => '가구 만들기';

  @override
  String get settingsHouseholdCreateDialogHint => '집';

  @override
  String get settingsHouseholdJoinDialogTitle => '코드로 참여';

  @override
  String get settingsHouseholdJoinedSnack => '가구에 참여했습니다.';

  @override
  String get settingsHouseholdOfflineSnack =>
      '가구를 공유하려면 먼저 계정을 만드세요 — 설정 → 계정.';

  @override
  String get settingsDialogDismissButton => '취소';

  @override
  String get settingsDialogConfirmButton => '확인';

  @override
  String get settingsHouseholdEmptyHero => '가구.';

  @override
  String get settingsHouseholdEmptyLabel => '아직 가구가 없습니다';

  @override
  String get settingsHouseholdEmptyQuote =>
      '\"가구를 만드세요 — 파트너, 자녀, 손님이 당신이 선택한 영역을 함께 공유할 수 있습니다.\"';

  @override
  String get settingsHouseholdCreateButton => '가구 만들기';

  @override
  String get settingsHouseholdJoinButton => '코드로 참여';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return '가구: $name.';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count명 · 공유 5개';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      '공유는 실시간입니다. 한 구성원이 기록하면 모두에게 즉시 표시됩니다. 소유자는 항상 모든 데이터에 접근할 수 있습니다.';

  @override
  String get settingsHouseholdSelf => '나';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '\"소유자\"';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return '구성원\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '\"$role\"';
  }

  @override
  String get settingsHouseholdRoleOwner => '소유자';

  @override
  String get settingsHouseholdRolePartner => '파트너';

  @override
  String get settingsHouseholdRoleGuest => '손님';

  @override
  String get settingsHouseholdShareLevelFull => '전체 접근';

  @override
  String get settingsHouseholdShareLevelReadOnly => '읽기 전용';

  @override
  String get settingsHouseholdShareNotShared => '공유 안 함';

  @override
  String get settingsDomainFinance => '금융';

  @override
  String get settingsDomainLife => '라이프';

  @override
  String get settingsDomainHealth => '건강';

  @override
  String get settingsDomainVehicle => '차량';

  @override
  String get settingsDomainCalendar => '캘린더';

  @override
  String get settingsDomainEducation => '교육';

  @override
  String get settingsHouseholdGenerateInviteLoading => '초대 코드 생성 중…';

  @override
  String get settingsHouseholdGenerateInvite => '초대 코드 생성';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '\"코드는 72시간 동안 유효합니다. 새 구성원은 당신이 부여한 권한만 볼 수 있습니다.\"';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '\"이 코드를 공유하세요 — 한 명이 참여할 때까지 유효합니다.\"';

  @override
  String get settingsHouseholdCodeValid72h => '72시간 유효';

  @override
  String get settingsHouseholdCopyButton => '복사';

  @override
  String get settingsHouseholdShareButton => '공유';

  @override
  String get settingsMemoryHero => 'AI가 기억하는 것.';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count개 사실 저장됨';
  }

  @override
  String get settingsMemoryComposerHint => '새 사실 추가...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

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
    return '금융 · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '교육 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return '라이프 · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '차량 · $count';
  }

  @override
  String get settingsMemoryFooter => 'AI는 모든 응답 전에 이 사실들을 읽고 당신에게 맞게 개인화합니다.';

  @override
  String get settingsMentorSaveButton => '저장';

  @override
  String get settingsMentorSectionLabel => '멘토 페르소나';

  @override
  String get settingsMentorIntroQuote => '\"톤을 선택하세요. AI는 모든 답변을 이 목소리로 합니다.\"';

  @override
  String get settingsMentorPersonaCalmName => '차분한 코치';

  @override
  String get settingsMentorPersonaToughName => '엄격한 코치';

  @override
  String get settingsMentorPersonaStoicName => '스토아 현자';

  @override
  String get settingsMentorFooter =>
      '페르소나는 AI의 일일 표현, 성찰 질문, Z-리포트 요약을 결정합니다. 대화 중 언제든 변경할 수 있습니다.';

  @override
  String get settingsProfileAppBarTitle => '프로필';

  @override
  String get settingsProfileSectionPersonal => '개인 정보';

  @override
  String get settingsProfileFieldFullName => '이름';

  @override
  String get settingsProfileFieldEmail => '이메일';

  @override
  String get settingsProfileFieldBirthDate => '생년월일';

  @override
  String get settingsProfileFieldGender => '성별';

  @override
  String get settingsProfileFieldHeight => '키 (cm)';

  @override
  String get settingsProfileFieldWeight => '체중 (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => '혈액형';

  @override
  String get settingsProfileFieldChronicDiseases => '만성 질환';

  @override
  String get settingsProfileFieldAllergies => '알레르기';

  @override
  String get settingsProfileAllergiesHint => '쉼표로 구분';

  @override
  String get settingsProfileSectionGoals => '목표';

  @override
  String get settingsProfileGoalDailyCalories => '하루 칼로리';

  @override
  String get settingsProfileGoalDailyWater => '하루 수분';

  @override
  String get settingsProfileGoalSleep => '수면 목표';

  @override
  String get settingsProfileGoalWeeklyExercise => '주간 운동';

  @override
  String get settingsProfileGoalMonthlySavings => '월간 저축';

  @override
  String get settingsProfileGoalYearlyReading => '연간 독서';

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
  String get settingsProfileUpdatedSnack => '프로필이 업데이트되었습니다';

  @override
  String get todayDomainFinance => '재무';

  @override
  String get todayDomainEducation => '교육';

  @override
  String get todayDomainLife => '라이프';

  @override
  String get todayDomainVehicle => '차량';

  @override
  String get todayGreetingMorning => '좋은 아침이에요';

  @override
  String get todayGreetingAfternoon => '좋은 오후예요';

  @override
  String get todayGreetingEvening => '좋은 저녁이에요';

  @override
  String get todayGreetingNight => '안녕히 주무세요';

  @override
  String todayStreakDays(Object days) {
    return '$days일';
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
  String get todayQuickChipPomodoro => '+ 뽀모도로';

  @override
  String get todayQuickChipMood => '+ 기분';

  @override
  String get todayQuickChipKm => '+ km';

  @override
  String get todaySectionJournal => '일지';

  @override
  String get todayJournalHint => '오늘 무슨 생각을 하고 있나요?';

  @override
  String get todayJournalSave => '저장 →';

  @override
  String get todayJournalDefaultTitle => '일지';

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
  String get todayTabAreas => '영역';

  @override
  String get todayTabInsights => '인사이트';

  @override
  String get todayTabMe => '나';

  @override
  String get todayHowComputedHeader => '계산 방식';

  @override
  String get todaySleepTitle => '수면';

  @override
  String get todaySleepManualEntryHeader => '수면 수동 입력';

  @override
  String get todaySleepBedtime => '취침 시각';

  @override
  String get todaySleepWaketime => '기상 시각';

  @override
  String get todaySleepSol => '수면 잠복기 (SOL)';

  @override
  String get todaySleepWaso => '야간 각성 (WASO)';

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
  String get todayStressFactorBreakdownHeader => '요인 분석';

  @override
  String get todayStressManualInputsHeader => '수동 입력 (선택)';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => '안정시 심박수 (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0-100)';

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
  String get todayDietCustomFoodHeader => '사용자 지정 음식 추가';

  @override
  String get todayDietFoodNameHint => '음식 이름';

  @override
  String get todayAddButton => '추가';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => '수분 섭취';

  @override
  String get todaySectionQuickAddShort => '빠른 추가';

  @override
  String get todayHydrationCustomMlHint => '사용자 지정 ml';

  @override
  String get todayHydrationTodaysLogHeader => '오늘의 기록';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count건';
  }

  @override
  String get todayHydrationEmpty => '아직 기록이 없습니다.';

  @override
  String get todayMedsTitle => '약물 및 보충제';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total 복용함';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '$count개 남음';
  }

  @override
  String get todayMedsGroupMeds => '약물';

  @override
  String get todayMedsGroupSupplements => '보충제';

  @override
  String todayMedsMissingHeader(Object count) {
    return '오늘 누락 ($count)';
  }

  @override
  String get todayMedsTaken => '복용함';

  @override
  String get todayMedsTapToTake => '탭하여 복용';

  @override
  String get todayMoodTitle => '기분 추적';

  @override
  String get todayMoodEnergyLevel => '에너지 수준';

  @override
  String get todayMoodAnxietyLevel => '불안 수준';

  @override
  String get todayMoodEmotionsHeader => '감정';

  @override
  String get todayMoodStressTriggersHeader => '스트레스 요인';

  @override
  String get todayMoodGratitudeHeader => '오늘 무엇에 감사한가요?';

  @override
  String get todayMoodGratitudeHint => '감사 메모...';

  @override
  String get todayMoodJournalNoteHeader => '일지 메모';

  @override
  String get todayMoodJournalNoteHint => '오늘 하루는 어땠나요...';

  @override
  String get todayMoodSelectorHeader => '오늘 기분은 어떤가요?';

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
  String get todayMoodSavedSnack => '기분이 저장되었습니다';

  @override
  String get todaySaveButton => '저장';

  @override
  String get todayCardioTitle => '유산소';

  @override
  String get todayCardioCustomMinutesHint => '사용자 지정 분';

  @override
  String get todaySaveButtonAlt => '저장';

  @override
  String get todayWorkoutTitle => '운동';

  @override
  String get todayWorkoutRestDay => '휴식일 — 운동 없음.';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total 세트 완료';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return '세트 $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count회';
  }

  @override
  String get todayStretchTitle => '스트레칭 및 가동성';

  @override
  String get todayLifestyleTitle => '라이프스타일 일지';

  @override
  String get todayLifestyleCaffeine => '카페인';

  @override
  String get todayLifestyleCaffeineSub => '오늘 마신 잔';

  @override
  String get todayLifestyleAlcohol => '알코올';

  @override
  String get todayLifestyleAlcoholSub => '오늘 마신 잔(단위)';

  @override
  String get todayLifestyleScreenTime => '화면 시간';

  @override
  String get todayLifestyleOutdoorTime => '야외 활동 시간';

  @override
  String get todayLifestyleSocial => '사회적 상호작용';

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
  String get todayLifestyleNotesHint => '오늘 눈에 띈 점...';

  @override
  String get todayLifestyleSave => '일지 저장';

  @override
  String get todayLifestyleSavedSnack => '라이프스타일 일지가 저장되었습니다';

  @override
  String authResetLinkSent(Object email) {
    return '재설정 링크를 $email(으)로 보냈습니다';
  }

  @override
  String authResetFailed(Object error) {
    return '재설정을 보낼 수 없습니다: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '값 ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '교육 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 한도 초과';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '목표 $habitCount개 활성 · $streak일 연속';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '오늘 $completed/$total 완료';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return '$weeks주 남음';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '우선순위 $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '\"$title\" 목표를 삭제하시겠습니까?';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · 사이클 $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total 사이클 · 심박 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '\"지금 속도라면 — 즉 분기별 적립식 투자, 38% 저축 — $age세에 자유로워집니다.\"';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return '$years년 후 · 안전 인출률 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title 프로그램을 시작했습니다';
  }

  @override
  String lifeProjectTitle(Object title) {
    return '라이프 · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '\"2025년 12월에 쓰고 지난 4개월 동안 3번 읽었습니다. $count개 단락은 아직 그대로입니다.\"';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '오늘의 기록 ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count개 기록';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count개 기록';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '값: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count개 항목';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return '설정 실패: $error. 다시 시도하세요.';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return '설정 실패: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days일';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return '\"$programName\" 여정을 마쳤습니다. $completed/$total일을 체크했습니다(꾸준함 $consistency%)$missedSuffix.';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · $missedDays일 건너뜀';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '$week주 차가 끝났고 거의 매일 체크했습니다($days/7). \"$program\"의 리듬에 자리 잡고 있어요 — 이번 주에 건너뛴 일이 한때 얼마나 힘들었는지 잊지 마세요. 지난주에는 멀게 느껴졌을지 몰라도 이제 습관이 되고 있습니다. 이 속도는 훌륭합니다.';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '$week주 차에 $days/7일 실천했습니다. 몸과 마음이 적응하고 있어요 — 절반을 넘겼고 지속 가능한 속도입니다. 거르지 않은 날들의 공통점은 무엇이었나요? 다음 주에도 그 환경을 유지해 보세요.';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$week주 차 $days/7. 적지 않습니다 — 0보다 낫습니다. 못한 날들로 자책하지 마세요. 이유는 게으름이 아니라 신호가 없었거나 난이도가 너무 높았던 것입니다. 한 걸음을 줄이세요: 예를 들어 10분 대신 3분을 해보세요. 다음 주에 시작하세요.';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '$week주 차가 끝났습니다. 아직 자리 잡지 못했지만 괜찮습니다. 대부분의 사람은 처음에 넘어지고, 일어나고, 다시 시도합니다. 프로그램은 당신을 기다리지 않습니다 — 원할 때 언제든 1일 차부터 시작할 수 있어요. 이번 주에 부족했던 것은 무엇이었나요? 그것을 해결하고 프로그램으로 돌아오세요.';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '매일 $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · 지난 30일간 $count회';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ 건강 데이터에서 $count개 루틴을 완료했습니다.';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ \"$name\" 오늘 완료';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total개 루틴 저장됨';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · 템플릿에서 또는 처음부터';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown개 표시 중';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '\"$name\"이(가) 삭제됩니다. 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String routinesReminderAt(Object time) {
    return '알림 $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ \"$name\" 업데이트됨';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ \"$name\" 루틴이 생성되었습니다';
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
  String templatesExpertDesignsTagline(Object count) {
    return '전문가 디자인 $count개 · 선택 → 맞춤 설정 → 사용';
  }

  @override
  String templatesCount(Object count) {
    return '템플릿 $count개';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count단계';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · 템플릿';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count개 항목';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '\"$title\" 맞춤 설정 기능 곧 제공';
  }

  @override
  String templatesNoResults(Object query) {
    return '\"$query\"에 대한 결과가 없습니다';
  }

  @override
  String get authErrorEmailPasswordRequired => '\"이메일과 비밀번호가 필요합니다.\"';

  @override
  String get authErrorPasswordPolicy => '\"비밀번호가 보안 요건을 충족하지 않습니다.\"';

  @override
  String get authConfirmEmailNotice => '\"이메일을 확인하고 계정을 인증하세요.\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"이메일 또는 비밀번호가 일치하지 않습니다. 다시 시도하시겠어요?\"';

  @override
  String get authForgotPasswordTitle => '비밀번호 재설정';

  @override
  String get authForgotPasswordBody => '재설정 링크가 이메일 주소로 전송됩니다.';

  @override
  String get authEmailHint => '이메일';

  @override
  String get authCancel => '취소';

  @override
  String get authSend => '보내기';

  @override
  String get authErrorValidEmailRequired => '\"유효한 이메일이 필요합니다.\"';

  @override
  String get authWelcomeTitle => 'LifeOS에\n오신 것을 환영합니다.';

  @override
  String get authWelcomeSubtitle => '\"데이터는 당신의 것입니다.\"';

  @override
  String get authEmailLabel => '이메일';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => '비밀번호';

  @override
  String get authForgotPasswordLink => '비밀번호를 잊으셨나요';

  @override
  String get authPasswordMinHint => '8자 이상';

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
  String get authLegalSuffix => '에 동의하게 됩니다.';

  @override
  String get authSignInTab => '로그인';

  @override
  String get authSignUpTab => '회원가입';

  @override
  String get routinesDeleteConfirmTitle => '루틴을 삭제할까요?';

  @override
  String get routinesDeleteCancel => '취소';

  @override
  String get routinesDeleteConfirmButton => '삭제';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ \"$name\" 오늘 완료';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '\"$name\" 삭제됨';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ \"$name\" 완료';
  }

  @override
  String get routineReminderChannelName => '루틴 리마인더';

  @override
  String get routineReminderChannelDesc => '루틴을 위한 일일 알림';

  @override
  String get routineReminderBodyCalm => '부드러운 한마디: 루틴이 기다리고 있어요 — 준비되면 언제든지요.';

  @override
  String get routineReminderBodyTough => '변명은 없어요. 오늘의 루틴을 끝내세요 — 지금요.';

  @override
  String get routineReminderBodyStoic => '당신이 통제할 수 있는 것: 이 루틴. 정성껏 돌보세요.';

  @override
  String get routineReminderActionDone => '완료';

  @override
  String get logEditTopBarLabel => '로그 · 편집';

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
  String get healthBodyLastMeasurementMeta => '마지막 측정 · 오늘 아침 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '마지막 업데이트 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '값';

  @override
  String get healthBloodworkSaveButton => '저장';

  @override
  String get financeBudgetMonthHeader => '이번 달 · 4월';

  @override
  String get financeSubsRoleTagFinance => '재무';

  @override
  String get financeSubsSectionActive => '활성 · 5';

  @override
  String get financeSubsSectionUnused => '미사용 · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => '라이프 설정';

  @override
  String get onboardingFlowSkip => '건너뛰기';

  @override
  String get onboardingFlowNext => '다음';

  @override
  String get onboardingFlowBuilding => '생성 중...';

  @override
  String get onboardingFlowLifeIdentityTitle => '어떤 사람이 되고 싶나요?';

  @override
  String get onboardingFlowLifeIdentitySubtitle => '되고자 하는 사람을 묘사하세요.';

  @override
  String get onboardingFlowLifeIdentityHint =>
      '예: 자신의 방식대로 살며 규율 있고 경제적으로 독립한 창작자.';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => '정체성 태그';

  @override
  String get onboardingFlowLifeDomainTitle => '삶의 우선순위';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      '각 영역이 삶에서 얼마나 중요한지 평가하세요 (1–5).';

  @override
  String get onboardingFlowLifeDomainHealth => '건강';

  @override
  String get onboardingFlowLifeDomainFinance => '재정';

  @override
  String get onboardingFlowLifeDomainEducation => '교육';

  @override
  String get onboardingFlowLifeDomainRelationships => '관계';

  @override
  String get onboardingFlowLifeDomainMindset => '마인드셋';

  @override
  String get onboardingFlowLifeDomainFreedom => '자유';

  @override
  String get onboardingFlowLifeVisionTitle => '장기 비전';

  @override
  String get onboardingFlowLifeVisionSubtitle => '다양한 시간 범위에 목표를 추가하세요.';

  @override
  String get onboardingFlowLifeAddGoal => '목표 추가';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '기간';

  @override
  String get onboardingFlowLifeGoalTitleLabel => '제목';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '측정 가능한 목표';

  @override
  String get onboardingFlowLifeGoalTargetHint => '예: 순자산 1억';

  @override
  String get onboardingFlowCancel => '취소';

  @override
  String get onboardingFlowAdd => '추가';

  @override
  String get onboardingFlowLifeDirectionTitle => '전략적 방향';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '올해 당신의 결정을 이끄는 것은 무엇인가요?';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '올해의 핵심 초점';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '예: 내 스타트업으로 경제적 자립 구축하기';

  @override
  String get onboardingFlowLifeChangeLabel => '무엇이 바뀌어야 하는가';

  @override
  String get onboardingFlowLifeChangeHint => '예: 딥 워크 세션 미루기를 그만두기';

  @override
  String get onboardingFlowLifeAlignmentTitle => '정렬 규칙';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      '하루가 언제 목표에 부합한 것으로 간주되어야 하나요?';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '최소 1개의 핵심 작업 완료';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '생산적인 시간 3시간 이상 기록';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '나의 일일 루틴 따르기';

  @override
  String get onboardingFlowLifeAlignmentCustom => '맞춤 규칙';

  @override
  String get onboardingFlowLifeFinishButton => '라이프 설정 완료';

  @override
  String get onboardingFlowEducationAppBarTitle => '교육 설정';

  @override
  String get onboardingFlowEducationFocusTitle => '현재 초점';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '지금 당신의 주요 교육 또는 커리어 목표는 무엇인가요?';

  @override
  String get onboardingFlowEducationFocusUniversity => '대학';

  @override
  String get onboardingFlowEducationFocusExam => '시험';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => '커리어 전환';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => '역량 개발';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '관심 태그';

  @override
  String get onboardingFlowEducationWeeklyTarget => '주간 목표';

  @override
  String get onboardingFlowEducationItemsTitle => '학습 주제';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      '현재 진행 중인 강좌, 책 또는 프로젝트를 추가하세요.';

  @override
  String get onboardingFlowEducationAddItem => '주제 추가';

  @override
  String get onboardingFlowEducationAddItemHint => '예: 미적분학 101, 파이썬 부트캠프';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '주간 가용성';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle => '어떤 요일에 공부할 수 있나요?';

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
  String get onboardingFlowEducationScheduleTitle => '일정 생성기';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      '주간 시간을 균등하게 나눴습니다. 필요하면 조정하세요.';

  @override
  String get onboardingFlowEducationScheduleEmpty => '아직 일정이 생성되지 않았습니다.';

  @override
  String get onboardingFlowEducationReviewTitle => '검토 및 생성';

  @override
  String get onboardingFlowEducationReviewSubtitle => '학습 환경이 준비되었습니다.';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '초점';

  @override
  String get onboardingFlowEducationReviewActiveItems => '활성 주제';

  @override
  String get onboardingFlowEducationFinishButton => '설정 완료';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '현재 가치 (\$)';

  @override
  String get templatesLibraryTitle => '템플릿 라이브러리';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return '템플릿 · $domain';
  }

  @override
  String get templatesScratchRoutine => '처음부터 루틴';

  @override
  String get templatesReadyHeading => '준비된 템플릿';

  @override
  String get templatesRecommendCta =>
      '어디서 시작해야 할지 모르겠나요? 과학에 기반한 출발점을 추천해 드릴게요.';

  @override
  String get templatesSearchHint => '템플릿 검색...';

  @override
  String get templatesDomainAll => '전체';

  @override
  String get templatesNoMatch => '일치하는 템플릿이 없습니다';

  @override
  String get templatesNotFoundTitle => '템플릿을 찾을 수 없습니다';

  @override
  String get templatesNotFoundHeading => '이 템플릿은 존재하지 않습니다';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => '설명';

  @override
  String get templatesSectionWhy => '왜 이것인가요?';

  @override
  String get templatesSectionContents => '내용';

  @override
  String get templatesSectionEvidence => '과학적 근거';

  @override
  String get templatesUseCta => '이 템플릿 사용';

  @override
  String get templatesCustomizeFirst => '먼저 사용자 지정';

  @override
  String get templatesStartStepByStep => '단계별로 시작';

  @override
  String templatesSaveFailed(Object error) {
    return '루틴을 저장할 수 없습니다: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ \"$title\"이(가) 루틴 목록에 추가되었습니다';
  }

  @override
  String get templatesPlayerTitle => '단계별';

  @override
  String get templatesNoSteps => '이 템플릿에는 단계가 없습니다';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return '단계 $number';
  }

  @override
  String get templatesBack => '뒤로';

  @override
  String get templatesFinishAddRoutine => '완료하고 루틴에 추가';

  @override
  String get templatesNextStep => '다음 단계';

  @override
  String templatesAddFailed(Object error) {
    return '추가할 수 없습니다: $error';
  }

  @override
  String get templatesUniversalTitle => '라이브러리';

  @override
  String get templatesUniversalSearchHint => '템플릿, 패널, 프로토콜 검색…';

  @override
  String get templatesUniversalEmptyCategory => '이 카테고리에 콘텐츠가 없습니다';

  @override
  String get categoriesTitle => '카테고리';

  @override
  String get categoriesArchive => '보관함';

  @override
  String get categoriesEmptyTitle => '아직 카테고리가 없습니다';

  @override
  String get categoriesEmptyMessage => '시작하려면 첫 카테고리를 추가하세요.';

  @override
  String get categoriesSearchHint => '카테고리 검색';

  @override
  String get categoriesNoMatchTitle => '일치 항목 없음';

  @override
  String get categoriesNoMatchMessage => '다른 검색어를 사용해 보세요.';

  @override
  String get categoriesInactive => '비활성';

  @override
  String get categoriesBuiltIn => '기본 제공';

  @override
  String get categoriesUnarchived => '카테고리 보관 취소됨';

  @override
  String get categoriesArchived => '카테고리 보관됨';

  @override
  String get categoriesActionFailed => '작업 실패';

  @override
  String get categoriesLoadFailedTitle => '카테고리를 불러올 수 없습니다';

  @override
  String get categoriesTryAgain => '다시 시도해 주세요.';

  @override
  String get categoriesNewCategory => '새 카테고리';

  @override
  String get categoriesFieldTitle => '제목';

  @override
  String get categoriesFieldType => '유형';

  @override
  String get categoriesTypeBoolean => '불리언 (완료 / 미완료)';

  @override
  String get categoriesTypeNumeric => '숫자 (kg, 분, ₺, 횟수)';

  @override
  String get categoriesTypeText => '텍스트';

  @override
  String get categoriesTypeScale => '척도 (1-10, 0-5)';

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
  String get categoriesCreated => '카테고리가 생성되었습니다';

  @override
  String get categoriesCreateFailed => '카테고리를 만들 수 없습니다';

  @override
  String get categoriesTypeShortBoolean => '불리언';

  @override
  String get categoriesTypeShortScale => '척도';

  @override
  String get categoriesTypeShortNumeric => '숫자';

  @override
  String get categoriesDetailFallback => '카테고리';

  @override
  String get categoriesNotFound => '카테고리를 찾을 수 없습니다';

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
  String get categoriesEditEntry => '기록 편집';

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
  String get categoriesEditPlan => '계획 편집';

  @override
  String get categoriesFieldCadence => '빈도';

  @override
  String get categoriesFieldDetailOptional => '세부 정보 (선택)';

  @override
  String get categoriesDeletePlanTitle => '계획을 삭제할까요?';

  @override
  String get categoriesDeletePlanBody => '이 계획은 영구적으로 삭제됩니다.';

  @override
  String onboardingStepOf(Object step, Object total) {
    return '단계 $step / $total';
  }

  @override
  String get onboardingBack => '뒤로';

  @override
  String get onboardingContinue => '계속';

  @override
  String get onboardingInitialize => 'LifeOS 시작';

  @override
  String get onboardingOptionalSuffix => '(선택)';

  @override
  String get onboardingStepActorTitle => '액터';

  @override
  String get onboardingStepActorSubtitle =>
      '신체 데이터는 LifeOS가 계산하는 모든 지표의 기준이 됩니다.';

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
      '현재 질환, 복용 중인 약, 보충제 — AI 조언을 안전하고 맞춤형으로 유지하는 데 사용됩니다.';

  @override
  String get onboardingConditionsLabel => '질환';

  @override
  String get onboardingConditionsHint => '예: 천식, 고혈압';

  @override
  String get onboardingMedicationsLabel => '복용 중인 약';

  @override
  String get onboardingMedicationNamePlaceholder => '약 이름';

  @override
  String get onboardingMedicationDosePlaceholder => '용량 (예: 10 mg)';

  @override
  String get onboardingMedicationFreqPlaceholder => '복용 빈도 (예: 하루 1회)';

  @override
  String get onboardingSupplementsLabel => '보충제';

  @override
  String get onboardingSupplementNamePlaceholder => '보충제 이름';

  @override
  String get onboardingSupplementDosePlaceholder => '용량 (예: 1000 IU)';

  @override
  String get onboardingSupplementFreqPlaceholder => '빈도 (예: 매일)';

  @override
  String get onboardingAllergiesLabel => '알레르기';

  @override
  String get onboardingAllergiesHint => '예: 땅콩, 페니실린';

  @override
  String get onboardingStepMotionTitle => '모션';

  @override
  String get onboardingStepMotionSubtitle => '활동 기준과 꾸준히 운동하는 요일을 설정하세요.';

  @override
  String get onboardingActivityLevelLabel => '활동 수준';

  @override
  String get onboardingActivitySedentary => '좌식 생활';

  @override
  String get onboardingActivitySedentaryDesc => '사무직, 대부분 앉아서 생활.';

  @override
  String get onboardingActivityLight => '가볍게 활동';

  @override
  String get onboardingActivityLightDesc => '주 1–3회 가벼운 운동.';

  @override
  String get onboardingActivityModerate => '보통 활동';

  @override
  String get onboardingActivityModerateDesc => '주 3–5회 중간 강도 운동.';

  @override
  String get onboardingActivityVery => '매우 활동적';

  @override
  String get onboardingActivityVeryDesc => '주 6회 이상 고강도 운동.';

  @override
  String get onboardingActivitySuper => '최고 활동';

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
  String get onboardingScheduleLabel => '수면 일정';

  @override
  String get onboardingBedtimeLabel => '취침';

  @override
  String get onboardingWakeUpLabel => '기상';

  @override
  String get onboardingStepNorthStarTitle => '북극성';

  @override
  String get onboardingStepNorthStarSubtitle => '방향을 선택하세요. 나머지는 저희가 계산합니다.';

  @override
  String get onboardingGoalLose => '감량';

  @override
  String get onboardingGoalLoseDesc => '제지방량을 유지하며 지속적인 칼로리 적자.';

  @override
  String get onboardingGoalMaintain => '유지';

  @override
  String get onboardingGoalMaintainDesc => '체중 유지, 퍼포먼스와 회복에 집중.';

  @override
  String get onboardingGoalGain => '증량';

  @override
  String get onboardingGoalGainDesc => '근비대를 위한 칼로리 잉여.';

  @override
  String get onboardingDailyFuelLabel => '하루 연료';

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
  String get resetPasswordBody => '계정의 새 비밀번호를 입력하세요.';

  @override
  String get resetPasswordSubmit => '비밀번호 업데이트';

  @override
  String get resetPasswordSuccess => '비밀번호가 업데이트되었습니다.';

  @override
  String get resetPasswordFailed => '비밀번호를 업데이트하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get onb2HeroTitle => '당신의 삶 전체를 보는 AI.';

  @override
  String get onb2HeroQuote => '동기화를 켜지 않는 한 어떤 것도 기기 밖으로 나가지 않습니다.';

  @override
  String get onb2Proof1T => '암호화';

  @override
  String get onb2Proof1D => 'SQLCipher로 기기에 잠금. 클라우드는 선택.';

  @override
  String get onb2Proof2T => '계정 불필요';

  @override
  String get onb2Proof2D => '이메일 없이 첫 순간부터 모든 기능.';

  @override
  String get onb2Proof3T => '온디바이스 AI';

  @override
  String get onb2Proof3D => 'Gemma는 당신의 폰에서 실행됩니다 — 서버 없음.';

  @override
  String get onb2Disclaimer =>
      'LifeOS는 의료 앱이 아니며 진단이나 치료를 하지 않습니다. 표시되는 패턴은 상관관계이며 인과관계가 아닙니다.';

  @override
  String get onb2DisclaimerAck => '확인했어요';

  @override
  String get onb2Start => '시작하기';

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
  String get onb2IntentTitle => '지금 가장 개선하고 싶은 것은 무엇인가요?';

  @override
  String get onb2IntentSub => '하나를 선택하세요 — 트윈이 여기서 시작됩니다. 나중에 언제든 바꿀 수 있어요.';

  @override
  String get onb2IntentSleep => '더 나은 수면';

  @override
  String get onb2IntentSleepD => '리듬 + 휴식';

  @override
  String get onb2IntentEnergy => '더 많은 에너지';

  @override
  String get onb2IntentEnergyD => '움직임 + 영양';

  @override
  String get onb2IntentMoney => '돈 관리';

  @override
  String get onb2IntentMoneyD => '예산 + 저축';

  @override
  String get onb2IntentFocus => '집중과 학습';

  @override
  String get onb2IntentFocusD => '딥 워크';

  @override
  String get onb2IntentHabit => 'habit 꾸준함';

  @override
  String get onb2IntentHabitD => '루틴 + 연속 기록';

  @override
  String get onb2IntentBalance => '전반적 균형';

  @override
  String get onb2IntentBalanceD => '조금씩 모두';

  @override
  String get onb2SkipForNow => '지금은 건너뛰기';

  @override
  String get onb2Continue => '계속';

  @override
  String get onb2ContextTitle => '가벼운 질문 몇 가지.';

  @override
  String get onb2ContextSub => '무거운 항목(약, 신체 정보)은 나중에 — 해당 기능을 처음 쓸 때요.';

  @override
  String get onb2BedtimeQ => '보통 몇 시에 주무세요?';

  @override
  String get onb2BedBefore22 => '22:00 이전';

  @override
  String get onb2BedAfter01 => '01:00 이후';

  @override
  String get onb2WakeQ => '기상 목표는?';

  @override
  String get onb2WakeVariable => '유동적';

  @override
  String get onb2SleepTargetLabel => '목표 수면';

  @override
  String get onb2SkipStep => '건너뛰기';

  @override
  String get onb2TwinForming => '트윈이 만들어지고 있어요.';

  @override
  String get onb2TwinFormingSub => '선택을 바탕으로 진짜 시작을 엮고 있어요.';

  @override
  String get onb2SeedRoutineSub => '3단계 · 매일';

  @override
  String get onb2SeedTrackingT => '트래킹 준비 완료';

  @override
  String get onb2SeedTrackingD => '빠른 추가 + 수동 또는 HealthKit';

  @override
  String get onb2SeedInsightT => '첫 인사이트 목표';

  @override
  String get onb2SeedInsightD => '5일 데이터로 첫 패턴';

  @override
  String get onb2Ready => '준비 완료';

  @override
  String get onb2RoutineSleep => '저녁 마무리 루틴';

  @override
  String get onb2RoutineEnergy => '아침 에너지 루틴';

  @override
  String get onb2RoutineMoney => '저녁 지출 기록';

  @override
  String get onb2RoutineFocus => '딥 포커스 블록';

  @override
  String get onb2RoutineHabit => '데일리 앵커 루틴';

  @override
  String get onb2RoutineBalance => '저녁 균형 루틴';

  @override
  String get onb2FirstTouchTitle => '오늘은 한 번의 탭.';

  @override
  String get onb2FirstTouchSub => '물을 기록하세요 — 트윈은 여기서 배우기 시작해요.';

  @override
  String get onb2WaterCup => '물 한 잔';

  @override
  String get onb2WaterHint => '마실 때마다 채우기 · 목표 2.5L';

  @override
  String get onb2FirstLogCelebrate =>
      '첫 기록이 들어왔어요. 트윈이 배우기 시작했어요 — 5일 데이터로 첫 패턴을 보여줄 거예요.';

  @override
  String get onb2DoLater => '나중에 할게요';

  @override
  String get onb2NotifTitle => '저녁 루틴을 알려드릴까요?';

  @override
  String get onb2NotifSub => '멘토의 목소리로, 하루 최대 1회. 언제든 끌 수 있어요.';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · 멘토';

  @override
  String get onb2NotifPreviewBody => '\"저녁 마무리 시간이 다가와요. 오늘을 정리할 준비 됐나요?\"';

  @override
  String get onb2NotifFootnote => '스팸 없음. 루틴 시간에만, 부드러운 한 번의 알림.';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => '지금은 끔';

  @override
  String get onb2NotifAccept => '알림 받기';

  @override
  String get onb2PaywallTitle => '트윈을 더 깊게 만들까요?';

  @override
  String get onb2PaywallSub => 'Free로 자유롭게 시작하세요. Pro는 더 깊은 분석을 엽니다.';

  @override
  String get onb2FreeFeatures => '5개 영역 · 빠른 추가 · 주간 요약 · 활성 루틴 5개';

  @override
  String get onb2ProFeatures =>
      '무제한 루틴 · 온디바이스 AI · 영역 간 상관관계 · HealthKit · 월간 요약 · 암호화 동기화';

  @override
  String get onb2ContinueFree => 'Free로 계속';

  @override
  String get onb2TryPro => 'Pro 사용해 보기';

  @override
  String get todayNowKickerRoutine => '지금 · 루틴';

  @override
  String get todayNowKickerBreak => '지금 · 잠깐 쉬기';

  @override
  String get todayNowKickerEvening => '지금 · 하루 마무리';

  @override
  String get todayNowMoodSub => '점심 체크인 · 10초';

  @override
  String get todayNowEveningTitle => '오늘을 5분으로 들려주세요.';

  @override
  String get todayNowEveningSub => 'Z-리포트 · 음성 또는 텍스트';

  @override
  String get todayNowStartZ => 'Z-리포트 시작';

  @override
  String get todayNowTomorrow => '내일';

  @override
  String get todayNowComplete => '완료';

  @override
  String get todayNowSnooze => '나중에';

  @override
  String get todayNowAllDone => '오늘은 끝 — 펄스만 지켜보세요.';

  @override
  String get todayNowTodayTag => '오늘';

  @override
  String get todaySectionPulse => '영역 펄스';

  @override
  String get todayArchiveRow => '아카이브 — 지난 날들';

  @override
  String get pw2Hero => '트윈을 더 깊게.';

  @override
  String get pw2HeroSub =>
      'Free로 자유롭게 시작하세요. Pro는 영역 간 상관관계와 일일 온디바이스 분석을 엽니다.';

  @override
  String get pw2TableTitle => '정직한 비교';

  @override
  String get pw2RowDomains => '5개 영역 기본 트래킹';

  @override
  String get pw2RowQuickAdd => '빠른 추가';

  @override
  String get pw2RowWeekly => '주간 요약';

  @override
  String get pw2RowRoutines => '활성 루틴';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => '온디바이스 AI 저널 분석';

  @override
  String get pw2RowCross => '영역 간 상관관계';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => '월간 요약';

  @override
  String get pw2RowVoiceZ => '음성 Z-리포트';

  @override
  String get pw2RowAnalytics => '고급 분석';

  @override
  String get pw2RowSync => '기기 간 트래킹 동기화';

  @override
  String get pw2RowExport => '데이터 내보내기';

  @override
  String get pw2TrialTitle => '14일 체험 · 언제 무엇이';

  @override
  String get pw2TrialNoSurprise => '서프라이즈 없음. 날짜는 명확.';

  @override
  String get pw2TrialN1T => '오늘 · 전체 이용';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · 모든 Pro 기능';
  }

  @override
  String get pw2TrialN2T => '12일째 · 아직 무료';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 2일 남음 — 스토어에서 언제든 해지할 수 있어요';
  }

  @override
  String get pw2TrialN3T => '14일째 · 결제 시작';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 취소하지 않으면 스토어가 청구';
  }

  @override
  String get pw2TrialCta => '14일 무료 체험';

  @override
  String get pw2GoPro => 'Pro로 전환';

  @override
  String get pw2GoPlus => 'Plus로 전환';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/월 · 자동 갱신 · 언제든 취소';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/년 · 자동 갱신 · 언제든 취소';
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
  String get pw2YearlyTrialNote => '무료 체험은 월간 플랜에만 적용돼요 — 연간 플랜은 바로 시작됩니다.';

  @override
  String get pw2NoTrialNote =>
      '이 제품엔 체험판이 없어요 — 하지만 Free는 언제나 완전하고 무제한입니다. 먼저 써보세요.';

  @override
  String get pw2StoreFailMsg => '스토어에 연결할 수 없어요. 가격을 불러오지 못했습니다 — 연결을 확인하세요.';

  @override
  String get pw2CtaWaitsPrice => '가격이 로드되면 활성화';

  @override
  String get pw2FreeWorks => 'Free는 언제나 완전하게 작동합니다 — 가격이 안 떠도요.';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'The one thing that doesn\'t change when you upgrade: your data still stays on your phone — nothing leaves unless you turn on sync.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

  @override
  String get twinStateEmpty => '이제 막 만났어요. 채울수록 또렷해질 거예요.';

  @override
  String get twinStateSparse => '모양을 갖추는 중이에요 — 며칠만 더요.';

  @override
  String get twinStateRich => '이제 당신을 잘 알아요. 궁금한 게 있나요?';

  @override
  String get twinStateDormant => '여기서 기다릴게요. 준비되면 돌아오세요.';

  @override
  String get twinLabel => '나의 트윈';

  @override
  String get healthConnectTitle => '건강 데이터 연결';

  @override
  String healthConnectBody(String source) {
    return '걸음 수, 수면, 심박수, 운동을 $source에서 자동으로 가져옵니다. 데이터는 기기에 암호화되어 보관됩니다.';
  }

  @override
  String get healthConnectCta => '연결';

  @override
  String get healthConnectConnected => '연결됨';

  @override
  String get healthConnectSyncNow => '지금 동기화';

  @override
  String get healthConnectSyncing => '동기화 중…';

  @override
  String healthConnectStepsToday(String steps) {
    return '오늘 $steps 걸음';
  }

  @override
  String get healthConnectDenied => '권한 필요 — 설정에서 건강 접근을 켜세요.';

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
  String get routinesTodayHealthTrackedTooltip => '건강 데이터에서 자동 완료';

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
  String get entitlementRepairTitle => '구독을 확인하지 못했습니다';

  @override
  String get entitlementRepairBody =>
      '구매는 이 기기에서 활성 상태이지만 서버가 계정과 연결하지 못했습니다. 재설치하거나 기기를 바꾸면 접근 권한을 잃을 수 있습니다. 복원은 몇 초면 완료됩니다.';

  @override
  String get entitlementRepairAction => '구매 복원';

  @override
  String get entitlementRepairBusy => '복원 중…';
}
