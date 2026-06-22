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
      '패턴은 상관관계입니다. 강도 ≥ 0.7 확실 · 0.5–0.7 가능. 인과관계를 의미하지 않으며, 함께 움직이는 신호입니다.';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '\"$a\"이(가) 올라갈수록 \"$b\"도 올라가는 경향이 있습니다.';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '\"$a\"이(가) 올라갈수록 \"$b\"는 내려가는 경향이 있습니다.';
  }

  @override
  String get brainInsightStrengthLabel => '강도';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\n공통 $n일 동안 측정됨 (r = $r).';
  }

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
  String get brainSettingsDisclaimer =>
      '당신의 브레인은 암호화되어 기기에 남습니다. 제안은 정보 제공용이며, 진단이나 투자 조언이 아닙니다.';

  @override
  String get brainSettingsPrivacyCard =>
      '당신의 브레인은 100% 기기 내에 있으며 암호화되어 있습니다(sqlite3mc). 개인 데이터는 절대 외부로 나가지 않습니다. 가격/뉴스/날씨를 위한 익명 쿼리만 전송됩니다.';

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
  String get healthLastBloodworkMeta => '최근 검사 · 2월 14일 · 패널 3';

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
  String get miscWeeklyCardMood => '평균 기분';

  @override
  String get miscWeeklyCardFocus => '집중 시간';

  @override
  String get miscWeeklyCardHabit => '습관';

  @override
  String get miscWeeklyCardAlignment => '정렬';

  @override
  String get miscWeeklyAiRoleTag => '회고 · AI';

  @override
  String get miscWeeklySectionRetreat => '3가지 질문 리트릿';

  @override
  String get miscWeeklyQuestion1Label => '질문 1';

  @override
  String get miscWeeklyQuestion2Label => '질문 2';

  @override
  String get miscWeeklyQuestion3Label => '질문 3';

  @override
  String get miscWeeklySectionThemes => '테마 클라우드 (최근 30일)';

  @override
  String get miscWeeklySaveReport => '주간 리포트 저장';

  @override
  String get miscWeeklyPastReports => '지난 리포트 (28)';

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
  String get settingsMemoryAddPreviewQuote =>
      '\"이것을 라이프 카테고리에 72% 확신으로 저장할게요. 다음 대화에서 반영하겠습니다.\"';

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
  String get onb2HeroTitle => '당신의 삶 전체를 보는 단 하나의 AI.';

  @override
  String get onb2HeroQuote => '어떤 것도 기기 밖으로 나가지 않습니다.';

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
  String get pw2RowSync => '암호화 클라우드 동기화+백업';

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
  String get pw2TrialN2T => '12일째 · 알림';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · \'2일 후 결제\' 알림';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => '건강 데이터에서 자동 완료';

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
