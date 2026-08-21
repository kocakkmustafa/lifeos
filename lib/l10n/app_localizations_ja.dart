// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get health => '健康';

  @override
  String get finance => 'ファイナンス';

  @override
  String get education => '教育';

  @override
  String get life => 'ライフ';

  @override
  String get profile => 'プロフィール';

  @override
  String get steps => '歩数';

  @override
  String get sleep => '睡眠';

  @override
  String get heartRate => '心拍数';

  @override
  String get weight => '体重';

  @override
  String get budget => '予算';

  @override
  String get goals => '目標';

  @override
  String get journal => 'ジャーナル';

  @override
  String get vehicle => '車両';

  @override
  String get today => '今日';

  @override
  String get save => '保存';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get add => '追加';

  @override
  String get search => '検索';

  @override
  String get loading => '読み込み中...';

  @override
  String get error => 'エラー';

  @override
  String get success => '成功';

  @override
  String get retry => '再試行';

  @override
  String get version => 'バージョン';

  @override
  String get calories => 'カロリー';

  @override
  String get protein => 'タンパク質';

  @override
  String get carbs => '炭水化物';

  @override
  String get fat => '脂質';

  @override
  String get fiber => '食物繊維';

  @override
  String get water => '水';

  @override
  String get medicalDisclaimerTitle => '医療に関する免責事項';

  @override
  String get medicalDisclaimerBody =>
      'LifeOS は、個人の健康指標を記録するためのツールです。本アプリは疾病の診断、治療、または医学的助言の提供を目的としていません。アプリ内のデータや分析は、有資格の医療従事者の代替にはなりません。\n\nLifeOS のデータのみに基づいて健康に関する判断を行わないでください。投薬、治療、新しい習慣を始める前に、必ず認定された医療提供者にご相談ください。\n\n緊急時にはただちに地域の緊急通報番号にお電話ください。\n\nLifeOS をご利用いただくことで、本免責事項に同意したものとみなします。';

  @override
  String get medicalDisclaimerAcceptCheckbox => '免責事項を読み、同意します';

  @override
  String get medicalDisclaimerAcceptButton => '続ける';

  @override
  String get medicalDisclaimerCloseButton => '閉じる';

  @override
  String get close => '閉じる';

  @override
  String get restorePurchases => '復元';

  @override
  String get restoreCompleted => '復元が完了しました。';

  @override
  String get subscriptionActivated => 'サブスクリプションが有効になりました。';

  @override
  String get addVehicle => '車両を追加';

  @override
  String get invalidNumber => '有効な数値を入力してください';

  @override
  String get biologicalAge => '生物学的年齢';

  @override
  String get brainTopBarLabel => 'ブレイン';

  @override
  String get brainCrossPatternsHero => 'クロスパターン。';

  @override
  String brainInsightsLoadError(Object error) {
    return 'インサイトを読み込めませんでした: $error';
  }

  @override
  String get brainAskSectionLabel => 'ブレインに聞く';

  @override
  String get brainAskHelper =>
      'あなた自身のライフデータに基づいて質問してください — 例：「いちばんよく眠れた日に何をしている？」';

  @override
  String get brainAskThinking => 'ブレインが考えています…';

  @override
  String get brainAskButton => 'ブレインに聞く';

  @override
  String get brainDisclaimerShort => '提案は情報提供のみを目的としており、診断や投資助言ではありません。';

  @override
  String get brainInsightsEmpty =>
      'まだパターンはありません — ブレインには最低5日分の重なり合うデータが必要です。\n同じ2つの項目（例：気分＋睡眠）を5日間記録すると、最初の領域横断のつながりがここに表示されます。';

  @override
  String get brainInsightsEmptyCta => 'テンプレートで始める';

  @override
  String get brainInsightActionCta => 'これをルーティンにする';

  @override
  String brainInsightsSummary(Object total, Object strong) {
    return '$total 件の関係を捉えました — うち $strong 件が強いシグナルです。どれを見てみますか？';
  }

  @override
  String brainFilterAll(Object count) {
    return 'すべて · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return '強い · $count';
  }

  @override
  String get brainInsightsLast90Days => '過去90日';

  @override
  String get brainNoStrongInFilter => 'このフィルターには強いパターンがありません。';

  @override
  String get brainCorrelationFootnote =>
      'パターンは相関です。強さ ≥ 0.85 は確か · 0.60–0.85 は可能性あり。因果関係を示すものではなく、一緒に動くシグナルです。';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '「$a」が上がると、「$b」も上がる傾向があります。';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '「$a」が上がると、「$b」は下がる傾向があります。';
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
  String get brainInsightHideWrong => '違う · 隠す';

  @override
  String get brainMiniChartInsufficient => 'データ不足';

  @override
  String get brainAskFieldHint => 'ブレインに質問してみよう…';

  @override
  String get brainAnswerNeedsModel =>
      'チャットにはデバイス上のAIモデルが必要です（設定 →「ブレインAIをダウンロード」）。それまでは、上のパターンが、ルーティンを記録するにつれてデータから見えるつながりを示します。';

  @override
  String get brainAnswerRoleTag => 'ブレイン';

  @override
  String brainAnswerGroundedCells(Object count) {
    return '$count 個のセルに基づく — あなたのデータのみ。';
  }

  @override
  String get brainSettingsTopBar => 'ブレイン設定';

  @override
  String get brainSettingsSubtitle => 'デバイス上のブレインの状態・プライバシー・管理 — すべてあなたの手の中に。';

  @override
  String get brainSettingsPrivacySection => '🔒 プライバシー';

  @override
  String get brainSettingsAiModelSection => '🧩 AIモデルの状態';

  @override
  String brainSettingsModelReadError(Object error) {
    return 'モデルの状態を読み取れませんでした: $error';
  }

  @override
  String get brainSettingsPreparing => '準備中…';

  @override
  String get brainSettingsDownloadAi => 'ブレインAIをダウンロード';

  @override
  String get brainModelDownloadConfirmTitle => 'AIモデルをダウンロードしますか？';

  @override
  String get brainModelDownloadConfirmBody =>
      'オンデバイスAIモデルは大容量のダウンロードです（約2.4 GB）。Wi-Fi推奨 — モバイルデータでは通信料が発生する場合があります。任意です：LifeOSの他の機能はモデルなしで動作し、データが端末の外に出ることはありません。';

  @override
  String get brainModelDownloadConfirmCta => 'ダウンロード';

  @override
  String get brainSettingsCycleSection => '🩸 生理・周期トラッキング';

  @override
  String get brainSettingsCycleDesc =>
      'すべてデバイス内に保存されます。オンにすると「今日」画面に周期カードが表示され、フェーズ情報が気分・睡眠とともにインサイトに加わります。';

  @override
  String get brainSettingsOpenCycleTracking => '周期トラッキングをオンにする';

  @override
  String get brainSettingsCycleCardOpened => '「今日」画面に周期カードを表示しました。';

  @override
  String get brainSettingsStatsSection => '📊 ブレイン統計';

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
    return 'セル数を読み取れませんでした: $error';
  }

  @override
  String get brainSettingsResetSection => '🗑 ブレインをリセット';

  @override
  String get brainSettingsResetDesc =>
      'ブレイン内のすべての知識セルを完全に削除します。元に戻せません — ご注意ください。';

  @override
  String get brainSettingsResetting => 'リセット中…';

  @override
  String get brainSettingsResetButton => 'ブレインをリセット';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Your brain stays on this device. Suggestions are informational; they are not medical or investment advice.';

  @override
  String get brainSettingsDisclaimer =>
      'あなたのブレインは暗号化されてデバイス内に残ります。提案は情報提供のみを目的としており、診断や投資助言ではありません。';

  @override
  String get brainSettingsPrivacyCard =>
      'あなたのブレインは100%デバイス内にあり、暗号化されています（sqlite3mc）。個人データは一切外に出ません。価格・ニュース・天気のための匿名クエリのみが送信されます。';

  @override
  String get brainStorageFallbackWarning =>
      'The encrypted brain database could not be opened on this device, so the brain is running in temporary memory: anything written this session is NOT saved and will be lost when you close the app. Restarting the app usually fixes it.';

  @override
  String get brainSettingsModelNotDownloaded =>
      'AIブレインはまだダウンロードされていません。ダウンロードすると、あなたの一日を自動的に構造化し、ブレインに個人的な質問ができるようになります。それまでは、手動で入力した情報だけからパターンを見つけます。';

  @override
  String get brainSettingsModelLabel => 'モデル';

  @override
  String get brainSettingsTierLabel => 'ティア';

  @override
  String get brainSettingsStatusLabel => '状態';

  @override
  String get brainSettingsStatusLoaded => '読み込み済み';

  @override
  String get brainSettingsStatusDownloaded => 'ダウンロード済み';

  @override
  String get brainSettingsStatusNotDownloaded => '未ダウンロード';

  @override
  String get brainSettingsCapabilitiesLabel => '機能';

  @override
  String get brainTierBasic => 'ベーシック（テキストのみ）';

  @override
  String get brainTierStandard => 'スタンダード（テキスト + RAG）';

  @override
  String get brainTierFull => 'フル（マルチモーダル）';

  @override
  String get brainTierNone => 'なし';

  @override
  String get brainCapabilityGenerate => 'テキスト生成';

  @override
  String get brainCapabilityEmbed => 'セマンティック検索';

  @override
  String get brainCapabilityFunctionCall => '構造化抽出';

  @override
  String get brainCapabilityTranscribe => '音声をテキストに変換';

  @override
  String get brainCapabilityVision => '視覚的理解';

  @override
  String get brainSettingsCellCountEmpty =>
      'ブレインにはまだ知識セルがありません。「ブレイン設定」で初期化するか、「Zレポート」で一日を処理してください。';

  @override
  String brainSettingsCellCount(Object count) {
    return 'ブレインには $count 個の知識セルがあります。';
  }

  @override
  String get brainSettingsDownloadSnack =>
      'AIモデルをダウンロード/読み込み中… 最初のモデルは大きい（約2.4GB）ため、Wi-Fiを推奨します。完了すると状態が更新されます。';

  @override
  String get brainSettingsDownloadSuccess =>
      'AIブレインの準備が完了しました ✅ — 提案はこれからデバイス上で生成されます。';

  @override
  String get brainSettingsDownloadFailed =>
      'モデルを読み込めませんでした。必要なもの：ネットワーク + 十分なデバイスメモリ（embedder/1B には HuggingFace トークン）。もう一度お試しください。';

  @override
  String get brainSettingsResetDone => 'ブレインをリセットしました。';

  @override
  String get brainSettingsResetDialogBody =>
      'ブレイン内のすべての知識セル（健康プロフィール、目標、処理済みの日々、抽出されたパターン）が完全に削除されます。';

  @override
  String get brainSettingsResetIrreversible => 'この操作は元に戻せません。';

  @override
  String get brainSettingsCancel => 'キャンセル';

  @override
  String get brainSetupTopBar => 'ブレイン設定';

  @override
  String get brainSetupTitle => 'ブレインを初期化する';

  @override
  String get brainSetupSubtitle =>
      'あなたが入力した情報はデバイス内に保存され、あなた専用のブレインを作ります。クラウドには一切送信されません — 好きなだけ共有してください。すべて任意です。';

  @override
  String get privacyHook3 =>
      'You\'re not asking a server — you\'re asking your own phone. LifeOS\'s AI thinks entirely on-device, without ever touching the internet.';

  @override
  String get brainSetupHealthSection => '🩺 健康プロフィール';

  @override
  String get brainSetupHealthDesc =>
      'ブレインが提案を安全に保つためです — 入力する内容は診断ではなく、あくまで文脈です。';

  @override
  String get brainSetupDiseasesLabel => '病気';

  @override
  String get brainSetupDiseasesHint => '例：2型糖尿病';

  @override
  String get brainSetupAllergiesLabel => 'アレルギー';

  @override
  String get brainSetupAllergiesHint => '例：ピーナッツ、花粉';

  @override
  String get brainSetupMedicationsLabel => '薬';

  @override
  String get brainSetupMedicationsHint => '例：メトホルミン';

  @override
  String get brainSetupSupplementsLabel => 'サプリメント';

  @override
  String get brainSetupSupplementsHint => '例：ビタミンD、オメガ3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 今の自分';

  @override
  String get brainSetupCurrentSelfHint => '今の自分をどう表現しますか？';

  @override
  String get brainSetupDreamSelfSection => '✨ 理想の自分';

  @override
  String get brainSetupDreamSelfHint => 'どんな自分になりたいですか？';

  @override
  String get brainSetupGoalsSection => '🎯 目標';

  @override
  String get brainSetupGoalsDesc => '具体的でも抽象的でもかまいません。';

  @override
  String get brainSetupGoalsLabel => 'あなたの目標';

  @override
  String get brainSetupGoalsHint => 'マラソンを走る / スクリーンタイムを減らす…';

  @override
  String get brainSetupSeeding => 'ブレインを構築中…';

  @override
  String get brainSetupBuildButton => 'ブレインを作成';

  @override
  String get brainSetupSkipButton => '今はスキップ';

  @override
  String get brainSetupNeedAtLeastOne =>
      'ブレインを作るには、少なくとも1つの情報を追加してください（病気、目標、または「今の自分」）。';

  @override
  String brainSetupBuiltSnack(Object count) {
    return 'ブレインを $count 件の情報で構築しました。';
  }

  @override
  String brainSetupResultSuccess(Object count) {
    return 'ブレインを $count 件の情報で構築しました。これで、あなたのデータだけからあなたの一日を読み取る準備が整いました。';
  }

  @override
  String get brainSetupResultEmpty =>
      'ブレインに追加できる情報が見つかりませんでした。よければ各項目を入力して、もう一度お試しください。';

  @override
  String get brainSetupResultRoleTag => 'ブレイン · 構築完了';

  @override
  String get brainSetupDisclaimer =>
      'あなたが入力した情報はデバイス内に残ります。提案は情報提供のみを目的としており、診断や投資助言ではありません。';

  @override
  String get brainSetupAddButton => '追加';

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
  String get brainZReportTopBar => 'Zレポート';

  @override
  String get brainZReportTitle => '一日をブレインに取り込む';

  @override
  String get brainZReportSubtitle =>
      '夜に数文で一日を語ってください — ブレインはあなたのデータだけから学び、デバイス内で非公開のままです。';

  @override
  String get brainZReportVoiceSection => '🎙 音声レポート';

  @override
  String get brainZReportVoiceDesc =>
      '録音を開始し、一日を話して、停止します。文字起こしされたら下のテキストを編集できます — 自分で入力してもかまいません。';

  @override
  String get brainZReportFoodSection => '🍽 食事の写真';

  @override
  String get brainZReportFoodDesc =>
      '食事を撮影してください — AIの準備が整うと、各写真を自動的に分析します（料理の種類 + 分量）。';

  @override
  String get brainZReportTakePhoto => '写真を撮る';

  @override
  String get brainZReportPickGallery => 'ギャラリーから選ぶ';

  @override
  String get brainZReportAutoAnalyzed => 'AIの準備が整うと自動的に分析されます。';

  @override
  String get brainZReportProcessSection => '📝 一日を処理する';

  @override
  String get brainZReportProcessing => 'ブレインが処理中…';

  @override
  String get brainZReportEmptyNote => '処理するには、まず一日を数文で語るか、食事の写真を追加してください。';

  @override
  String get brainZReportNoMetrics =>
      'このレポートからは、まだ測定可能なものを抽出できませんでした。AIブレインをダウンロードすると、一日を自動的に構造化します。';

  @override
  String brainZReportResultProcessed(Object count) {
    return '$count 件の測定値がブレインに取り込まれました。あなたの一日は、領域をまたいだパターンの一部になりました。';
  }

  @override
  String get brainZReportResultRoleTag => 'ブレイン · 処理済み';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '次の指標は確認待ちです（二重計上の疑い）：$metrics。';
  }

  @override
  String get brainZReportTranscriptHint =>
      '今日は何をしましたか？ 例：「水を2リットル飲んで、8千歩あるいて、夜に30分歩いた…」';

  @override
  String get brainZReportTranscribing => '文字起こし中…';

  @override
  String get brainZReportStopRecording => '録音を停止';

  @override
  String get brainZReportStartRecording => '録音を開始';

  @override
  String get brainZReportRecordingPulse => '録音中';

  @override
  String get brainZReportDisclaimer =>
      '取得したデータはデバイス内に残ります。提案は情報提供のみを目的としており、診断や投資助言ではありません。';

  @override
  String get brainCycleOptInQuestion => '生理・周期をトラッキングしますか？';

  @override
  String get brainCycleOptInPrivacy =>
      'すべてデバイス内に保存され、外に出ることはありません。いつでもオフにして、すべてのデータを削除できます。';

  @override
  String get brainCycleOptInYes => 'はい、設定する';

  @override
  String get brainCycleOptInNo => 'いいえ';

  @override
  String get brainCycleOptInSkip => '今はスキップ';

  @override
  String get brainCycleSetupTitle => '周期の設定';

  @override
  String get brainCycleAvgLength => '平均周期の長さ';

  @override
  String get brainCycleLastPeriodStart => '前回の生理開始日';

  @override
  String get brainCycleRegularityLabel => '規則性';

  @override
  String get brainCycleStatusOptional => '状態（任意）';

  @override
  String get brainCycleClear => 'クリア';

  @override
  String get brainCycleSaving => '保存中…';

  @override
  String get brainCycleSave => '保存';

  @override
  String brainCycleStepperDays(Object value) {
    return '$value日';
  }

  @override
  String get brainCycleChange => '変更';

  @override
  String get brainCycleTodaysPhase => '今日のフェーズ';

  @override
  String get brainCycleEdit => '編集';

  @override
  String get brainCycleLengthRow => '周期の長さ';

  @override
  String brainCycleLengthDaysValue(Object count) {
    return '$count日';
  }

  @override
  String get brainCycleStatusRow => '状態';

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
  String get brainMoodErrorRead => '今は読み取れませんでした。データはデバイス内で安全です。';

  @override
  String get brainMoodRetry => 'もう一度試す';

  @override
  String get brainMoodTodayLabel => '今日';

  @override
  String get brainMoodEditLink => '編集';

  @override
  String get brainMoodRow => 'あなたの気分';

  @override
  String get brainEnergyRow => 'エネルギー';

  @override
  String get brainMoodFormTitle => '今日の調子は？';

  @override
  String get brainMoodLabel => '気分';

  @override
  String get brainMoodFactorsLabel => '影響した要因';

  @override
  String get brainMoodFactorsHide => '隠す';

  @override
  String get brainMoodFactorsAdd => '追加';

  @override
  String get brainMoodSaving => '保存中…';

  @override
  String get brainMoodSave => '保存';

  @override
  String get brainMoodHistoryDisconnected => '接続できませんでした。データはデバイス内で安全です。';

  @override
  String get brainMoodHistoryEmpty => 'まだ気分の記録がありません。最初の記録をしましょう。';

  @override
  String get brainMoodHistoryLast30 => '過去30日';

  @override
  String get brainMoodHistorySubtitle => '気分の推移を日ごとに。高いほど良い状態です。';

  @override
  String get brainMoodHistoryRecentEntries => '最近の記録';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '$mood · エネルギー $energy/5';
  }

  @override
  String get brainStreakCurrent => '現在の連続記録';

  @override
  String get brainStreakLongest => '最長';

  @override
  String brainStreakRestart(Object days) {
    return 'もう一度始めよう — ベストは$days日でした 💪';
  }

  @override
  String get brainStreakOneDay => '1日';

  @override
  String brainStreakDays(Object count) {
    return '$count日';
  }

  @override
  String get brainStreakFreezeActive => 'フリーズ有効 — 連続記録は保護されています';

  @override
  String get brainStreakHeatmapEmpty => 'まだデータがありません。最初の1日を達成しましょう。';

  @override
  String get brainStreakLegendCompleted => '達成';

  @override
  String get brainStreakLegendSkipped => 'スキップ';

  @override
  String get brainStreakLegendMissed => '未達成';

  @override
  String get brainStreakBadgeDay => '日';

  @override
  String get brainDomainAddAction => '+ 追加';

  @override
  String get brainDomainTodayLabel => '今日';

  @override
  String get brainDomainDailySummaryEmpty => '今日の要約はまだありません。一日が進むにつれて埋まっていきます。';

  @override
  String get educationAreaTitle => '領域 · 学習';

  @override
  String get educationPillToday => '今日';

  @override
  String get educationPillCourses => 'コース';

  @override
  String get educationPillBooks => '書籍';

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
  String get educationPillPomodoro => 'ポモドーロ';

  @override
  String get educationPillPlan => 'プラン';

  @override
  String get educationPillReview => 'レビュー';

  @override
  String get educationAddTaskTemplateChip => '+ タスク / テンプレートを追加';

  @override
  String get educationHubSheetTitle => '学習 · タスク / テンプレートを追加';

  @override
  String get educationHubSheetSubtitle => 'クイックタスク、既製テンプレート、または高度なツール。';

  @override
  String get educationSectionQuickAdd => 'クイック追加';

  @override
  String get educationHubNewTaskTitle => '新しいタスク';

  @override
  String get educationHubNewTaskSub => 'コース・書籍・課題を追加';

  @override
  String get educationHubNewBookTitle => '新しい書籍';

  @override
  String get educationHubNewBookSub => '読書リストに追加';

  @override
  String get educationSectionStudyTemplates => '学習テンプレート';

  @override
  String get educationHubPomodoroVariantsTitle => 'ポモドーロのバリエーション';

  @override
  String get educationHubPomodoroVariantsSub => 'クラシック 25/5、52/17、90分 · 5種類';

  @override
  String get educationHubStudyTechniquesTitle => '学習テクニック';

  @override
  String get educationHubStudyTechniquesSub => '間隔反復、アクティブリコール、ファインマン';

  @override
  String get educationSectionAdvancedTools => '高度なツール';

  @override
  String get educationHubWeeklyPlanningTitle => '週間プランニング';

  @override
  String get educationHubWeeklyPlanningSub => '12時間の配分';

  @override
  String get educationHubWeeklyReviewTitle => '週間レビュー';

  @override
  String get educationHubWeeklyReviewSub => '時間・セッション・ROIの概要';

  @override
  String get educationHubRoutineTemplatesTitle => 'ルーティンテンプレート';

  @override
  String get educationHubRoutineTemplatesSub => '朝の学習ブロック';

  @override
  String get educationHubHistoryTitle => '履歴';

  @override
  String get educationHubHistorySub => '完了したすべてのタスク';

  @override
  String get educationHeroThisWeek => '今週';

  @override
  String get educationHeroStudyLabel => '学習';

  @override
  String get educationPomodoroAppBar => '学習 · ポモドーロ';

  @override
  String educationPomodoroSessionHeadline(Object session, Object minutes) {
    return '$session 回目のセッション · 残り $minutes 分。';
  }

  @override
  String get educationPomodoroFocusMode => '集中モード';

  @override
  String get educationPomodoroShortBreak => '短い休憩';

  @override
  String get educationPomodoroLongBreak => '長い休憩';

  @override
  String get educationPomodoroPause => '一時停止';

  @override
  String get educationPomodoroResume => '再開';

  @override
  String get educationPomodoroBreak => '休憩';

  @override
  String get educationPomodoroReset => 'リセット';

  @override
  String get educationPomodoroTodaySessions => '今日のセッション';

  @override
  String get educationPomodoroTodayTotalFocus => '今日の合計集中時間';

  @override
  String get educationHistoryAppBar => '学習 · 履歴';

  @override
  String get educationHistoryStudyHistory => '学習履歴';

  @override
  String get educationHistorySubtitle => '継続性と直近の週。';

  @override
  String get educationHistoryEmpty =>
      'No study time recorded yet. Finished Pomodoro sessions (and study logs you enter) will build your history here.';

  @override
  String get educationHistoryRecentWeeks => '直近の週';

  @override
  String get educationHistoryThisWeek => '今週';

  @override
  String get educationHistoryLastWeek => '先週';

  @override
  String get educationHistoryTwoWeeksAgo => '2週間前';

  @override
  String get educationHistoryThreeWeeksAgo => '3週間前';

  @override
  String get educationHistoryConsistencyHeatmap => '継続性ヒートマップ';

  @override
  String get educationHistoryLast90Days => '直近90日';

  @override
  String get educationRoutineEditorAppBar => '学習 · スケジュール編集';

  @override
  String get educationRoutineEditorNoBlocks => 'この日のブロックはありません';

  @override
  String get educationRoutineEditorAddBlock => 'ブロックを追加';

  @override
  String get educationRoutineEditorNewBlock => '新しいブロック';

  @override
  String get educationRoutineEditorAddStudyBlock => '学習ブロックを追加';

  @override
  String get educationRoutineEditorTitleHint => 'タイトル（例：朝の学習）';

  @override
  String educationRoutineEditorStartTime(Object time) {
    return '開始：$time';
  }

  @override
  String educationRoutineEditorEndTime(Object time) {
    return '終了：$time';
  }

  @override
  String get educationRoutineEditorSubjectOptional => '科目（任意）';

  @override
  String get educationTaskDetailTitleFallback => 'タスク';

  @override
  String get educationTaskDetailNotFound => 'タスクが見つかりません。';

  @override
  String get educationTaskDetailNoEstimate => '見積もりなし';

  @override
  String get educationTaskDetailCompleted => '完了';

  @override
  String get educationTaskDetailInProgress => '進行中';

  @override
  String educationTaskDetailMinutesWorkedToday(Object minutes) {
    return '今日 $minutes 分取り組みました';
  }

  @override
  String get educationTaskDetailProgress => '進捗';

  @override
  String get educationTaskDetailAddSession => '学習セッションを追加';

  @override
  String get educationTaskDetailMinutesHint => '分';

  @override
  String get educationTaskDetailAddSessionButton => 'セッションを追加';

  @override
  String get educationTaskDetailMarkCompleted => '完了としてマーク';

  @override
  String get educationTaskDetailTaskCompleted => 'タスク完了';

  @override
  String get educationTaskDetailTodayActivity => '今日のアクティビティ';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes 分取り組みました';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes 分 · $percent% を保存しました';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '学習 · トラッカー';

  @override
  String get educationTrackerDetailNotFound => 'トラッカーが見つかりません。';

  @override
  String get educationTrackerDetailCurrentProgress => '現在の進捗';

  @override
  String get educationTrackerDetailThisWeek => '今週';

  @override
  String educationTrackerDetailBehindByMinutes(Object minutes) {
    return '目標より $minutes 分遅れています';
  }

  @override
  String get educationTrackerDetailOnPlan => '計画どおり';

  @override
  String get educationTrackerDetailGoals => '目標';

  @override
  String get educationTrackerDetailWeeklyGoal => '週間目標';

  @override
  String get educationTrackerDetailMonthlyGoal => '月間目標';

  @override
  String get educationTrackerDetailDeadline => '締め切り';

  @override
  String get educationTrackerDetailHealthScore => 'トラッカー健全度スコア';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'スコア：$score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• すべて順調です！';

  @override
  String get educationTrackerDetailHealthLockedScore => 'スコア：85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 一貫した記録...';

  @override
  String get educationTrackerDetailForecast => '長期予測';

  @override
  String get educationTrackerDetailForecastLocked =>
      '現在のペース（平均140分/週）では、年間目標の約78%に到達します。';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '適応型目標の提案';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '週間目標を達成しています（$percent%）！10% 引き上げますか？';
  }

  @override
  String get educationTrackerDetailApply => '適用';

  @override
  String get educationTrackerDetailAddToTomorrow => '明日のプランに追加（+30分）';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '週間パッケージに追加';

  @override
  String get educationWeeklyReviewAppBar => '学習 · 週間レビュー';

  @override
  String get educationWeeklyReviewExporting => 'レポートをエクスポート中...';

  @override
  String educationWeeklyReviewError(Object error) {
    return 'エラー：$error';
  }

  @override
  String get educationWeeklyReviewThisWeek => '今週';

  @override
  String get educationWeeklyReviewSubtitle => '今週のパフォーマンス。';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '週間パフォーマンス';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours 学習';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '今週は目標の $score% を達成しました。';
  }

  @override
  String get educationWeeklyReviewBySubject => '科目別';

  @override
  String get educationWeeklyReviewAiCoachTag => 'AIコーチ · 来週';

  @override
  String get educationWeeklyReviewAutoAdjustGoals => '目標を自動調整';

  @override
  String get educationAnalyticsAppBar => '学習 · 分析';

  @override
  String get educationAnalyticsSubtitle => '30日間のマップ。';

  @override
  String get educationAnalyticsKpiTotalHours => '合計時間';

  @override
  String get educationAnalyticsKpiActiveDays => 'Active days';

  @override
  String get educationAnalyticsKpiStreak => '連続記録';

  @override
  String get educationAnalyticsKpiFocusPercent => '集中 %';

  @override
  String get educationAnalyticsDailyHours => '直近30日 · 1日あたりの時間';

  @override
  String get educationAnalyticsLegendLow => '少';

  @override
  String get educationAnalyticsLegendHigh => '多';

  @override
  String get educationAnalyticsLegendToday => '今日';

  @override
  String get educationAnalyticsFocusByHour => '時間帯別の集中強度';

  @override
  String get educationAnalyticsSubjectDistribution => '科目の分布';

  @override
  String get educationAnalyticsFootnote =>
      '集中%はポモドーロ中の中断とスマホ利用を考慮します。時間別強度は直近90日のローリングです。';

  @override
  String get educationWeeklyPlanAppBar => '学習 · 週間プラン';

  @override
  String get educationWeeklyPlanGoalLabel => '週間目標';

  @override
  String get educationWeeklyPlanSetGoal => '目標を設定しましょう。';

  @override
  String get educationWeeklyPlanTotalHours => '週間の合計時間';

  @override
  String get educationWeeklyPlanAllocate => '時間を割り当て';

  @override
  String get educationWeeklyPlanDistribute => '目標時間をアクティブなコースに配分しましょう。';

  @override
  String get educationWeeklyPlanNoCourses => '計画する講座がありません。';

  @override
  String get educationWeeklyPlanSave => '週間プランを保存';

  @override
  String get educationWeeklyPlanSaved => 'プランを保存しました！';

  @override
  String get financePillToday => '今日';

  @override
  String get financePillPortfolio => 'ポートフォリオ';

  @override
  String get financePillBudget => '予算';

  @override
  String get financePillGoals => '目標';

  @override
  String get financePillSubscriptions => 'サブスクリプション';

  @override
  String get financePillNews => 'ニュース';

  @override
  String get financeTopBarHome => 'エリア · 財務';

  @override
  String get financeTopBarPortfolio => '財務 · ポートフォリオ';

  @override
  String get financeTopBarBudget => '財務 · 予算';

  @override
  String get financeTopBarGoals => '財務 · 目標';

  @override
  String get financeTopBarNews => '財務 · ニュース';

  @override
  String get financeTopBarNewEntry => '財務 · 新規取引';

  @override
  String get financeRoleTagFinance => '財務';

  @override
  String get financeRoleTagPlanner => 'プランナー';

  @override
  String get financeRoleTagGuide => 'ガイド';

  @override
  String get financeRoleTagCommentator => 'アナリスト';

  @override
  String get financeAddTransactionTemplateChip => '+ 取引 / テンプレートを追加';

  @override
  String get financeHubSheetTitle => '財務 · 取引 / テンプレートを追加';

  @override
  String get financeHubSheetSubtitle => 'クイック取引、既製の金融テンプレート、または管理。';

  @override
  String get financeSectionQuickTransaction => 'クイック取引';

  @override
  String get financeHubQuickEntryTitle => 'クイック取引入力';

  @override
  String get financeHubQuickEntrySub => '収入、支出、振替 · 1つのフォームで';

  @override
  String get financeSectionFinanceTemplates => '金融テンプレート';

  @override
  String get financeHubBudgetSystemsTitle => '予算システム';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20、ゼロベース、エンベロープ · 4システム';

  @override
  String get financeHubInvestmentStrategiesTitle => '投資戦略';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA、3-Fund、60/40、All Weather、FIRE';

  @override
  String get financeHubDebtPlansTitle => '債務返済プラン';

  @override
  String get financeHubDebtPlansSub => 'スノーボール、アバランチ、統合';

  @override
  String get financeSectionManagement => '管理';

  @override
  String get financeHubPortfolioMgmtTitle => 'ポートフォリオ管理';

  @override
  String get financeHubPortfolioMgmtSub => '資産配分';

  @override
  String get financeHubBudgetSub => 'カテゴリ上限';

  @override
  String get financeHubGoalsSub => '緊急資金、住宅、休暇';

  @override
  String get financeHubSubscriptionsSub => 'アクティブ + 未使用を表示';

  @override
  String get financeHubNewsSub => '市場 + ポートフォリオ';

  @override
  String get financeHubRulesTitle => '自動カテゴリルール';

  @override
  String get financeHubRulesSub => '加盟店 → カテゴリ';

  @override
  String get financeHeroNetWorthLabel => '純資産';

  @override
  String get financeEntryAddIncomeTitle => '収入を追加';

  @override
  String get financeEntryAddExpenseTitle => '支出を追加';

  @override
  String get financeEntryAddSavingsTitle => '貯蓄を追加';

  @override
  String get financeEntryDefaultTitle => '財務';

  @override
  String get financeEntryNounIncome => '収入';

  @override
  String get financeEntryNounExpense => '支出';

  @override
  String get financeEntryNounSavings => '貯蓄';

  @override
  String get financeEntryNounRecord => '記録';

  @override
  String get financeEntryTodaysTotal => '今日の合計';

  @override
  String get financeEntryAmountLabel => '金額';

  @override
  String get financeEntryCategoryLabel => 'カテゴリ';

  @override
  String get financeEntryTargetInvestmentLabel => '対象投資';

  @override
  String get financeEntryNoteHint => 'メモ（任意）';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$nounを保存';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '本日の$noun記録';
  }

  @override
  String get financeEntryInvalidAmountSnack => '有効な金額を入力してください';

  @override
  String get financeQuickSaveButton => '取引を保存';

  @override
  String get financeQuickSegmentExpense => '支出';

  @override
  String get financeQuickSegmentIncome => '収入';

  @override
  String get financeQuickSegmentTransfer => '振替';

  @override
  String get financeQuickFieldDescription => '説明';

  @override
  String get financeQuickFieldDate => '日付';

  @override
  String get financeQuickFieldAccount => '口座';

  @override
  String get financeQuickFieldTag => 'タグ';

  @override
  String get financeQuickAddTagPlaceholder => '+ タグを追加';

  @override
  String get financeQuickCategoryLabel => 'カテゴリ';

  @override
  String get financeCategoryGroceries => '食料品';

  @override
  String get financeCategoryFood => '食事';

  @override
  String get financeCategoryTransport => '交通';

  @override
  String get financeCategoryBills => '請求';

  @override
  String get financeCategoryHealth => '健康';

  @override
  String get financeCategoryEntertainment => '娯楽';

  @override
  String get financeCategoryEducation => '教育';

  @override
  String get financeCategoryOther => 'その他';

  @override
  String get financeQuickAiCategorized => '「食料品」カテゴリとして登録しました。';

  @override
  String get financeQuickAiCategorizedDetail =>
      '場所 + 金額 + 時刻 → Migrosスーパーのパターンに一致しました。間違っている場合は下で変更してください。';

  @override
  String get financeBudgetSectionCategories => 'カテゴリ';

  @override
  String get financeBudgetSectionFixedExpenses => '固定費（自動）';

  @override
  String get financeRulesBackLabel => '財務';

  @override
  String get financeRulesNewRuleLink => '+ 新しいルール';

  @override
  String get financeRulesHeroTitle => '自動カテゴリ\nルール。';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return '自動カテゴリルール · $count 件アクティブ';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '「取引が届くと、これらのルールを順番に確認し、最初に一致したカテゴリが割り当てられます。」';

  @override
  String get financeRulesStatActive => 'アクティブなルール';

  @override
  String get financeRulesStatTotal => 'ルール合計';

  @override
  String get financeRulesStatAccuracy => '正確度';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'ルール「$name」を削除しました';
  }

  @override
  String get financeRulesFooterNote =>
      'ルールは順番に実行されます。一致しない場合、AIがカテゴリを提案します。承認または修正すると、次回に向けて学習します。';

  @override
  String get financeRulesDismissDelete => '削除';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '優先度 $priority';
  }

  @override
  String get financeRulesEmptyState =>
      '「まだルールがありません。1つ追加すれば、今後の取引が自動的に分類されます。」';

  @override
  String get financeRulesCreateFirstButton => '+ 最初のルールを作成';

  @override
  String get financeRulesEditorTitle => '新しいルール。';

  @override
  String get financeRulesEditorSubtitle =>
      '「条件を書いて、対象カテゴリを選んでください。最初の取引でテストします。」';

  @override
  String get financeRulesEditorIfLabel => '条件';

  @override
  String get financeRulesFieldDescription => '説明';

  @override
  String get financeRulesFieldAmount => '金額';

  @override
  String get financeRulesFieldAccount => '口座';

  @override
  String get financeRulesContainsLabel => '含む場合';

  @override
  String get financeRulesValueHint => 'スターバックス、カフェ';

  @override
  String get financeRulesAssignCategoryLabel => 'カテゴリを割り当て';

  @override
  String get financeRulesCategoryHint => 'カフェ';

  @override
  String get financeRulesApplyNote =>
      '「このルールを過去30日間の取引に適用します。一致したものは自動的に分類されます。」';

  @override
  String get financeRulesCancelButton => 'キャンセル';

  @override
  String get financeRulesSaveButton => 'ルールを保存';

  @override
  String get financeGoalsSectionActive => 'アクティブな目標';

  @override
  String get financeGoalsSectionCompleted => '完了';

  @override
  String get financeGoalsHeaderLabel => '目標の総進捗';

  @override
  String get financeNewsSectionMarketSummary => '市場サマリー';

  @override
  String get financeNewsHeroTitle => '今日の見出し。';

  @override
  String get financeNewsEmptyState => 'ニュースはありません。';

  @override
  String financeNewsErrorPrefix(Object error) {
    return 'エラー: $error';
  }

  @override
  String get financeNewsSentimentPositive => '上昇';

  @override
  String get financeNewsSentimentNegative => '下落';

  @override
  String get financeNewsSentimentNeutral => '中立';

  @override
  String get financePortfolioSectionAllocation => '配分';

  @override
  String get financePortfolioSectionHoldings => '保有資産';

  @override
  String get financePortfolioSectionMonthlySummary => '月次サマリー';

  @override
  String get financePortfolioNetWorthLabel => '純資産';

  @override
  String get financePortfolioLast30Days => '過去30日間';

  @override
  String get financeSubsBackLabel => '財務';

  @override
  String get financeSubsAddButton => '+ サブスクリプションを追加';

  @override
  String get financeSubsCancelBothLink => '両方を解約 →';

  @override
  String get financeSubsFooterNote => '利用データは、保存された銀行明細とアプリの起動頻度から算出されます。';

  @override
  String get financeSubsUnusedBadge => '未使用';

  @override
  String get healthTopBarLabel => 'エリア · 健康';

  @override
  String get healthPillToday => '今日';

  @override
  String get healthPillTraining => 'トレーニング';

  @override
  String get healthPillNutrition => '栄養';

  @override
  String get healthPillSleep => '睡眠';

  @override
  String get healthPillStress => 'ストレス';

  @override
  String get healthPillMedication => '薬';

  @override
  String get healthPillMeasurement => '測定';

  @override
  String get healthPillBloodwork => '血液検査';

  @override
  String get healthAddRoutineLog => '+ ルーティン / ログを追加';

  @override
  String get healthStressNowLevel => '現在のストレスレベル';

  @override
  String get healthStressCalm => '穏やか';

  @override
  String get healthStressVeryHigh => '非常に高い';

  @override
  String get healthStressSaveNow => '今すぐ記録';

  @override
  String get healthLast24Hours => '過去24時間';

  @override
  String get healthStressLevelLabel => 'ストレスレベル';

  @override
  String healthStressSavedSnack(Object level) {
    return 'ストレス $level/10 を保存しました';
  }

  @override
  String get healthNewMeasurement => '新しい測定';

  @override
  String get healthMeasurementType => '測定タイプ';

  @override
  String get healthMeasureWeight => '体重 (kg)';

  @override
  String get healthMeasureBodyFat => '体脂肪率 (%)';

  @override
  String get healthMeasureWaist => 'ウエスト (cm)';

  @override
  String get healthMeasureHip => 'ヒップ (cm)';

  @override
  String get healthMeasureChest => '胸囲 (cm)';

  @override
  String get healthMeasureArm => '腕 (cm)';

  @override
  String get healthValueLabel => '値';

  @override
  String get healthValueHintExample => '例: 75.5';

  @override
  String get healthSaveButton => '保存';

  @override
  String get healthRecentMeasurements => '最近の測定';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type: $value を保存しました';
  }

  @override
  String get healthHubSheetTitle => '健康 · ルーティン / ログを追加';

  @override
  String get healthHubSheetSubtitle => 'クイックログ、既成テンプレート、または管理センターを選択。';

  @override
  String get healthQuickLog => 'クイックログ';

  @override
  String get healthAddActivity => 'アクティビティを追加';

  @override
  String get healthAddActivitySub => 'トレーニング、食事、測定 — 一つのフォームで';

  @override
  String get healthReadyTemplates => '既成テンプレート';

  @override
  String get healthWorkoutPrograms => 'トレーニングプログラム';

  @override
  String get healthWorkoutProgramsSub => 'StrongLifts、PPL、Couch to 5K · 8プログラム';

  @override
  String get healthNutritionPlans => '栄養プラン';

  @override
  String get healthNutritionPlansSub => '地中海式、ケト、IF、減量/増量 · 9プラン';

  @override
  String get healthHubMedsTitle => 'Medications';

  @override
  String get healthHubMedsSub => 'Track what you take and when';

  @override
  String get healthHubStretchTitle => 'Stretching program';

  @override
  String get healthHubStretchSub => 'Mobility routine, step by step';

  @override
  String get healthSupplementStacks => 'サプリメントスタック';

  @override
  String get healthSupplementStacksSub => '朝、夜、プレワークアウト · 8スタック';

  @override
  String get healthManagement => '管理';

  @override
  String get healthTrainingManagementMenu => 'トレーニング管理';

  @override
  String get healthTrainingManagementMenuSub => 'プラン、セット、進捗';

  @override
  String get healthNutritionManagementMenu => '栄養管理';

  @override
  String get healthNutritionManagementMenuSub => 'マクロ目標、食事テンプレート';

  @override
  String get healthMedsSupplementMenu => '薬とサプリメント';

  @override
  String get healthMedsSupplementMenuSub => '現在の処方';

  @override
  String get healthRoutinesMenu => 'ルーティン';

  @override
  String get healthRoutinesMenuSub => '朝・夜のプロトコル';

  @override
  String get healthTimelineMenu => '健康タイムライン';

  @override
  String get healthTimelineMenuSub => 'イベント、マイルストーン';

  @override
  String get healthRecoveryMenu => '回復分析';

  @override
  String get healthRecoveryMenuSub => 'HRV、睡眠、ストレス負荷';

  @override
  String get healthStressAnalyticsMenu => 'ストレス分析';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX、頻度';

  @override
  String get healthPss10Menu => 'PSS-10スケール';

  @override
  String get healthPss10MenuSub => '10問 · 知覚ストレス';

  @override
  String get healthIntegrationsMenu => '健康連携';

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
  String get healthReadinessLabel => 'レディネス';

  @override
  String get healthMetricMovement => '運動';

  @override
  String healthErrorWithDetail(Object error) {
    return 'エラー: $error';
  }

  @override
  String get healthBiologyVitalsHeader => '生体 & バイタル';

  @override
  String get healthVitalTrendsTitle => 'バイタルの傾向とパネル。';

  @override
  String get healthVitalTrendsHeader => 'バイタルの傾向';

  @override
  String get healthBloodPanelHeader => '血液パネル';

  @override
  String get healthLastBloodPanel => '最新の血液パネル';

  @override
  String get healthStatusNormal => '正常';

  @override
  String get healthNutrientPanelHeader => '栄養素パネル';

  @override
  String get healthStatusLow => '低い';

  @override
  String get healthRecordsHeader => '健康記録';

  @override
  String get healthAllergies => 'アレルギー';

  @override
  String get healthNotRecorded => '未記録';

  @override
  String get healthVitalHeartRate => '心拍数';

  @override
  String get healthVitalBloodOxygen => '血中酸素';

  @override
  String get healthVitalBodyTemp => '体温';

  @override
  String get healthVitalBloodGlucose => '血糖値';

  @override
  String get healthBodyTopBarLabel => '健康 · 身体';

  @override
  String get healthBodyTrackingTitle => '身体トラッキング。';

  @override
  String get healthWeightTrend90d => '体重トレンド · 90日';

  @override
  String get healthLast5Measurements => '直近5回の測定';

  @override
  String get healthNewMeasurementButton => '+ 新しい測定';

  @override
  String get healthFromSmartScale => 'スマート体重計から取得';

  @override
  String get healthNutritionTopBarLabel => '健康 · 栄養';

  @override
  String get healthDailyNutritionHeader => '今日の栄養';

  @override
  String get healthTodaysBalanceTitle => '今日のバランス。';

  @override
  String get healthMealTimelineHeader => '食事タイムライン';

  @override
  String get healthLowProteinWarning => 'タンパク質摂取が少なめ — プロテインシェイクを検討しても良いでしょう。';

  @override
  String get healthMacroCalories => 'カロリー';

  @override
  String get healthMacroProtein => 'タンパク質';

  @override
  String get healthMacroCarbs => '炭水化物';

  @override
  String get healthMacroFat => '脂質';

  @override
  String get healthTrainingTopBarLabel => '健康 · トレーニング';

  @override
  String get healthFitnessBodyHeader => 'フィットネス & 身体';

  @override
  String get healthTrainingFormTitle => 'トレーニングとコンディション。';

  @override
  String get healthWeeklyProgressHeader => '週間の進捗';

  @override
  String get healthSparklineSoon => 'スパークライン（近日公開）';

  @override
  String get healthTrainingProgramHeader => 'トレーニングプログラム';

  @override
  String get healthNoPlan => 'プランなし';

  @override
  String healthActiveMinutes(Object minutes) {
    return 'アクティブ $minutes 分';
  }

  @override
  String get healthBodyCompositionHeader => '身体組成';

  @override
  String get healthNoDataYet => 'まだデータがありません。';

  @override
  String get healthStatWeight => '体重';

  @override
  String get healthStatFat => '脂肪';

  @override
  String get healthStatMuscle => '筋肉';

  @override
  String get healthWellnessTopBarLabel => '健康 · ウェルネススコア';

  @override
  String get healthWellnessScoreTitle => 'ウェルネススコア';

  @override
  String get healthDailyReadinessSubtitle => '今日のレディネス';

  @override
  String get healthTotalWellness => '総合ウェルネス';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '信頼度が低めです（$percent%）。一部のデータが不足しています（睡眠、HRV、または活動量）。';
  }

  @override
  String get healthDomainDistribution => '領域別の内訳';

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
  String get healthFactors => '要因';

  @override
  String get healthSuggestion => '提案';

  @override
  String get healthMedicalDisclaimer => '情報提供を目的としており、医療上の助言ではありません。';

  @override
  String get healthMedTopBarLabel => '健康 · 薬';

  @override
  String get healthMedSupplementHeader => '薬 & サプリメント';

  @override
  String get healthTodaysScheduleTitle => '今日のスケジュール。';

  @override
  String get healthTodaysScheduleHeader => '今日のスケジュール';

  @override
  String get healthNoMedsToday => '今日の予定された薬はありません。';

  @override
  String get healthInteractionWarning => '相互作用の警告';

  @override
  String get healthInteractionWarningBody =>
      'マグネシウムと抗生物質を2時間以内に摂取すると相互作用の可能性があります。';

  @override
  String get healthSupplementStackHeader => 'サプリメントスタック';

  @override
  String healthMedSaveFailedSnack(Object error) {
    return '薬を保存できませんでした: $error';
  }

  @override
  String get healthVitalsTopBarLabel => '健康 · バイタル';

  @override
  String get healthVitalSignalsTitle => 'バイタルサイン。';

  @override
  String get healthBloodworkTopBarLabel => '健康 · 生体 · 血液検査';

  @override
  String get healthAllMarkersTitle => 'すべてのマーカー。';

  @override
  String healthMarkersOutOfRangeMeta(Object count) {
    return '$count マーカー · 3件が範囲外';
  }

  @override
  String get healthAddPanelButton => '+ パネルを追加';

  @override
  String get healthDownloadPdf => 'PDFとしてダウンロード';

  @override
  String get healthShareWithDoctor => '医師と共有';

  @override
  String get healthBloodworkFooterHelp =>
      'パネルのPDFをドラッグ＆ドロップするか写真を撮ると、AIがマーカーを自動抽出します。基準範囲は検査機関ごとに正規化されます。';

  @override
  String get healthBloodworkEntryTitle => '新規登録';

  @override
  String get healthMarkerLabel => 'マーカー';

  @override
  String get healthNoteOptionalHint => 'メモ（任意）';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$marker を保存しました';
  }

  @override
  String get healthMarkerSearchHint => 'マーカーを検索…';

  @override
  String get healthStatusOutOfOptimal => '最適範囲外';

  @override
  String get healthMarkerNotFound => 'マーカーが見つかりません';

  @override
  String get healthEnterNewValue => '新しい値を入力';

  @override
  String get healthReferenceRange => '基準範囲';

  @override
  String get healthStatusOptimal => '最適';

  @override
  String get healthStatusBorderlineLong => '境界域';

  @override
  String get healthStatusHigh => '高い';

  @override
  String get healthWhenLow => '低いとき';

  @override
  String get healthWhenHigh => '高いとき';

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
  String get healthTrainingManagementTitle => 'トレーニング管理';

  @override
  String get healthAddProgram => 'プログラムを追加';

  @override
  String get healthMedsManagementTitle => '薬 & サプリメント';

  @override
  String get healthNutritionLabTitle => '栄養ラボ';

  @override
  String get healthRoutinesManagementTitle => '毎日・毎週のルーティン';

  @override
  String get healthPss10ScreenTitle => 'PSS-10 評価';

  @override
  String get healthTimelineScreenTitle => '健康タイムライン';

  @override
  String get healthConnectScreenTitle => '健康連携';

  @override
  String get healthAnalyticsScreenTitle => '健康アナリティクス';

  @override
  String homeTopBarAreas(Object date) {
    return '5 領域 · $date';
  }

  @override
  String get homeDomainHealth => '健康';

  @override
  String get homeDomainFinance => 'ファイナンス';

  @override
  String get homeDomainEducation => '学習';

  @override
  String get homeDomainLife => 'ライフ';

  @override
  String get homeDomainVehicle => '車両';

  @override
  String homeVehicleWithName(Object name) {
    return '車両 · $name';
  }

  @override
  String get homeVehicleNoneAdded => '車両が追加されていません';

  @override
  String homeVehicleService(Object date) {
    return '整備 $date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '$hours時間睡眠';
  }

  @override
  String homeMetricStreak(Object days) {
    return '連続 $days 日';
  }

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '本日 $minutes 分';
  }

  @override
  String homeMetricTasks(Object completed, Object total) {
    return '$completed/$total タスク';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '整合性 $score/10';
  }

  @override
  String homeMetricHabits(Object count) {
    return '$count 個の習慣';
  }

  @override
  String get lifeTopBarHome => '領域 · ライフ';

  @override
  String get lifeTopBarHabits => 'ライフ · 習慣';

  @override
  String get lifeTopBarQuarterlyPlan => 'ライフ · 四半期プラン';

  @override
  String get lifeTopBarGoals => 'ライフ · 目標';

  @override
  String get lifeTopBarCharacter => 'ライフ · 人格';

  @override
  String get lifeTopBarMeditation => 'ライフ · 瞑想';

  @override
  String get lifeTopBarBreathing => 'ライフ · 呼吸';

  @override
  String get lifeTopBarVision => 'ライフ · ビジョン';

  @override
  String get lifeTopBarLifestyle => 'ライフ · ライフスタイル';

  @override
  String get lifeTopBarFreedom => 'ライフ · 自由シミュレーター';

  @override
  String get lifeTopBarGratitude => 'ライフ · 感謝';

  @override
  String get lifeCenterScreenTitle => 'ライフセンター';

  @override
  String get lifePillToday => '今日';

  @override
  String get lifePillGoals => '目標';

  @override
  String get lifePillAlignment => '整合';

  @override
  String get lifePillCharacter => '人格';

  @override
  String get lifePillVision => 'ビジョン';

  @override
  String get lifeRoleTagPsychologist => '心理士';

  @override
  String get lifeAddLife => '+ ライフを追加';

  @override
  String get lifeHeroAlignmentThisMonth => '今月の整合';

  @override
  String get lifeTodayAlignmentQuestion => '今日、あなたの価値観とどれだけ整合していましたか？';

  @override
  String get lifeTodayHabits => '今日の習慣';

  @override
  String get lifeTodayJournal => '今日のジャーナル';

  @override
  String get lifeHabitsLoading => '習慣を読み込み中…';

  @override
  String get lifeNoHabitsYet => 'まだ習慣がありません。';

  @override
  String get lifeAddHabit => '習慣を追加';

  @override
  String get lifeGoalsLoading => '目標を読み込み中…';

  @override
  String get lifeNoActiveQuarterlyPlan => 'アクティブな四半期プランがありません。';

  @override
  String get lifeCreateQuarterlyPlanCta => '四半期プランを作成';

  @override
  String get lifeGoalTotal => '合計';

  @override
  String get lifeThisQuarter => '今四半期';

  @override
  String get lifeMonthlyAlignmentTrend => '月間の整合トレンド';

  @override
  String get lifeTrendThisWeek => '今週';

  @override
  String get lifeTrendAverage => '平均';

  @override
  String get lifeTrendLastWeek => '先週';

  @override
  String get lifeTrendTwoWeeksAgo => '2週間前';

  @override
  String get lifeTrendThreeWeeksAgo => '3週間前';

  @override
  String get lifeTrendMonthly => '月間';

  @override
  String get lifeTrendRising => '上昇';

  @override
  String get lifeTrendFalling => '下降';

  @override
  String get lifeTrendNotEnoughData => 'まだ十分なデータがありません';

  @override
  String get lifeCharacterEmptyMessage => '専用のファーム画面で人格特性を管理しましょう。';

  @override
  String get lifeOpenCharacterFarm => '人格ファームを開く';

  @override
  String get lifeVisionEmptyMessage => '1/3/5/10年のビジョンを専用ノートに書きましょう。';

  @override
  String get lifeOpenVisionNotebook => 'ビジョンノートを開く';

  @override
  String get lifeJournalHint => '今日は何を考えていますか？';

  @override
  String get lifeSaveArrow => '保存 →';

  @override
  String get lifeJournalDefaultTitle => 'ジャーナル';

  @override
  String get lifeJournalSaved => 'ジャーナルを保存しました';

  @override
  String get lifeHubTitle => 'ライフ · 追加';

  @override
  String get lifeHubSubtitle => '目標、テンプレート、ツール — すべて一つのメニューに。';

  @override
  String get lifeHubSectionGoalMgmt => '目標と管理';

  @override
  String get lifeHubNewGoal => '新しい目標';

  @override
  String get lifeHubNewGoalSub => 'SMART 目標を作成';

  @override
  String get lifeHubQuarterlyPlan => '四半期プラン';

  @override
  String get lifeHubQuarterlyPlanSub => '12週間 · ビジョン → タスク';

  @override
  String get lifeHubHabits => '習慣';

  @override
  String get lifeHubHabitsSub => '追跡 + 進捗';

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
  String get lifeHubSectionTemplates => 'ライフテンプレート';

  @override
  String get lifeHubHabitFrameworks => '習慣フレームワーク';

  @override
  String get lifeHubMeditationPrograms => '瞑想プログラム';

  @override
  String get lifeHubBreathingExercises => '呼吸エクササイズ';

  @override
  String get lifeHubGratitudeJournalTemplate => '感謝とジャーナル';

  @override
  String get lifeHubGoalFrameworks => '目標フレームワーク';

  @override
  String get lifeHubSectionTools => 'ライフツール';

  @override
  String get lifeHubProjects => 'プロジェクト';

  @override
  String get lifeHubProjectsSub => '進行中の四半期プロジェクト';

  @override
  String get lifeHubCharacterFarm => '人格ファーム';

  @override
  String get lifeHubCharacterFarmSub => '6つの特性 · 長期的な習慣';

  @override
  String get lifeHubVisionNotebook => 'ビジョンノート';

  @override
  String get lifeHubVisionNotebookSub => '1/3/5/10年の夢';

  @override
  String get lifeHubFreedomSimulator => '自由シミュレーター';

  @override
  String get lifeHubFreedomSimulatorSub => '不労所得と支出ランウェイ';

  @override
  String get lifeHubLifeJournal => 'ライフジャーナル';

  @override
  String get lifeHubLifeJournalSub => 'その時の気持ち + 毎日の振り返り';

  @override
  String get lifeHubBreathingSub => '練習画面';

  @override
  String get lifeHubGratitudeJournal => '感謝ジャーナル';

  @override
  String get lifeHubGratitudeJournalSub => '3項目 · 夜の習慣';

  @override
  String get lifeHubMeditationProgramsSub => '6プログラム · 7〜30日';

  @override
  String get lifeHabitsTitle => '習慣';

  @override
  String get lifeHabitsEmptyTitle => 'まだ習慣が追加されていません';

  @override
  String get lifeHabitsEmptyHint => '下の + ボタンをタップして始めましょう';

  @override
  String get lifeHabitsAllDone => '素晴らしい！すべての習慣が完了！';

  @override
  String get lifeHabitsKeepGoing => 'その調子、もうすぐです！';

  @override
  String get lifeHabitChained => '連結';

  @override
  String get lifeNewHabit => '新しい習慣';

  @override
  String get lifeHabitNameHint => '習慣の名前…';

  @override
  String get lifeChooseIcon => 'アイコンを選択';

  @override
  String get lifeFrequency => '頻度';

  @override
  String get lifeFreqDaily => '毎日';

  @override
  String get lifeFreqWeekdays => '平日';

  @override
  String get lifeFreqWeekends => '週末';

  @override
  String get lifeFreqCustom => 'カスタム';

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
  String get lifeAddHabitButton => '習慣を追加';

  @override
  String get lifeQpEmptyTitle => 'アクティブな四半期プランがありません';

  @override
  String get lifeQpEmptyBody => '12週間のプランを作成し、\nエネルギーを大切なことに向けましょう。';

  @override
  String get lifeQpCreateButton => '四半期プランを作成';

  @override
  String get lifeQpNotStarted => 'プランはまだ始まっていません';

  @override
  String get lifeQpCompleted => 'プラン完了';

  @override
  String get lifeQpVision => 'ビジョン';

  @override
  String get lifeQpVisionPlaceholder => 'タップして四半期のビジョンを書く…';

  @override
  String get lifeQpAddFirstGoal => '+ ボタンをタップして最初の目標を追加（最大4件）';

  @override
  String get lifeQpTimelineTitle => '12週間のタイムライン';

  @override
  String get lifeQpVisionStatementTitle => 'ビジョン・ステートメント';

  @override
  String get lifeQpVisionHint => 'この四半期は何についてのものにしたいですか？';

  @override
  String get lifeSave => '保存';

  @override
  String get lifeNewGoalTitle => '新しい目標';

  @override
  String get lifeEditGoalTitle => '目標を編集';

  @override
  String get lifeGoalName => '目標名';

  @override
  String get lifeDescriptionOptional => '説明（任意）';

  @override
  String get lifeModule => 'モジュール';

  @override
  String get lifeTargetValue => '目標値';

  @override
  String get lifeUnit => '単位';

  @override
  String get lifeCurrentValue => '現在値';

  @override
  String get lifePriorityRange => '優先度（1〜4）';

  @override
  String get lifeAdd => '追加';

  @override
  String get lifeUpdate => '更新';

  @override
  String get lifeModuleHealth => '健康';

  @override
  String get lifeModuleEducation => '教育';

  @override
  String get lifeModuleFinance => 'ファイナンス';

  @override
  String get lifeModuleLife => 'ライフ';

  @override
  String get lifeDeleteGoalTitle => '目標を削除';

  @override
  String get lifeCancel => 'キャンセル';

  @override
  String get lifeDelete => '削除';

  @override
  String get lifeDeletePlanTitle => 'プランを削除';

  @override
  String get lifeDeletePlanConfirm => 'この四半期プランを削除してもよろしいですか？';

  @override
  String get lifeCenterDailyAlignment => '日々の整合';

  @override
  String get lifeCenterScoreEducation => '教育';

  @override
  String get lifeCenterScoreHealth => '健康';

  @override
  String get lifeCenterScoreFinance => 'ファイナンス';

  @override
  String get lifeCenterScoreLifeCenter => 'ライフセンター';

  @override
  String get lifeCenterScoreSleep => '睡眠';

  @override
  String get lifeCenterLongTermQuestion => '今日、長期的な目標のために何をしましたか？';

  @override
  String get lifeCenterEntryHint => '例：試験勉強を2時間、求人に3件応募…';

  @override
  String get lifeCenterCategory => 'カテゴリー';

  @override
  String get lifeCenterAddEntry => '記録を追加';

  @override
  String get lifeCenterNoEntries => 'まだ記録がありません。進捗を振り返りましょう。';

  @override
  String get lifeCenterEmptyEntryWarning => '進捗について何か書いてください';

  @override
  String get lifeGoalCreateTitle => '目標を作成';

  @override
  String get lifeGoalCreateSubtitle => 'SMART 目標を定義する';

  @override
  String get lifeGoalInfoSection => '目標の詳細';

  @override
  String get lifeGoalFieldTitle => 'タイトル';

  @override
  String get lifeGoalTitleHint => '目標の名前';

  @override
  String get lifeGoalFieldDescription => '説明';

  @override
  String get lifeGoalDescriptionHint => '目標を詳しく説明してください';

  @override
  String get lifeGoalCategory => 'カテゴリー';

  @override
  String get lifeGoalCatHealth => '健康';

  @override
  String get lifeGoalCatFinance => 'ファイナンス';

  @override
  String get lifeGoalCatEducation => '教育';

  @override
  String get lifeGoalCatCareer => 'キャリア';

  @override
  String get lifeGoalCatRelationships => '人間関係';

  @override
  String get lifeGoalCatPersonalGrowth => '自己成長';

  @override
  String get lifeGoalTermType => '期間タイプ';

  @override
  String get lifeGoalTermShort => '短期';

  @override
  String get lifeGoalTermShortRange => '1〜3か月';

  @override
  String get lifeGoalTermMedium => '中期';

  @override
  String get lifeGoalTermMediumRange => '3〜12か月';

  @override
  String get lifeGoalTermLong => '長期';

  @override
  String get lifeGoalTermLongRange => '1〜5年';

  @override
  String get lifeGoalMeasurable => '測定可能な目標';

  @override
  String get lifeGoalTargetValue => '目標値';

  @override
  String get lifeGoalUnit => '単位';

  @override
  String get lifeGoalUnitHint => 'km、円、冊…';

  @override
  String get lifeGoalDeadline => '期限';

  @override
  String get lifeGoalPickDate => '日付を選択…';

  @override
  String get lifeGoalMilestones => 'マイルストーン';

  @override
  String get lifeGoalAddMilestone => 'マイルストーンを追加';

  @override
  String get lifeGoalPriority => '優先度';

  @override
  String get lifeGoalPriorityLow => '低';

  @override
  String get lifeGoalPriorityMedium => '中';

  @override
  String get lifeGoalPriorityHigh => '高';

  @override
  String get lifeGoalPriorityCritical => '緊急';

  @override
  String get lifeGoalCreateButton => '目標を作成';

  @override
  String get lifeGoalActiveGoals => 'アクティブな目標';

  @override
  String get lifeMilestoneDialogTitle => 'マイルストーン';

  @override
  String get lifeMilestoneNameHint => 'サブ目標の名前';

  @override
  String get lifeMilestoneDateOptional => '日付を選択（任意）';

  @override
  String get lifeGoalEmptyTitleWarning => '目標のタイトルを入力してください';

  @override
  String get lifeGoalCreated => '目標を作成しました';

  @override
  String get lifeLifestyleHubTitle => 'ライフスタイルハブ';

  @override
  String get lifeLifestyleTabWatch => '視聴';

  @override
  String get lifeLifestyleTabLibrary => 'ライブラリ';

  @override
  String get lifeLifestyleTabPlay => 'ゲーム';

  @override
  String get lifeLifestyleAddComingSoon => '近日公開：アクティビティの追加';

  @override
  String get lifeLifestyleEmptyWatch => 'まだ映画やドラマがありません';

  @override
  String get lifeLifestyleEmptyRead => 'まだ本がありません';

  @override
  String get lifeLifestyleEmptyPlay => 'まだゲームや趣味がありません';

  @override
  String get lifeMeditationTitle => '瞑想プログラム';

  @override
  String get lifeMeditationSubtitle => '初級から上級までのガイド付き練習';

  @override
  String get lifeMeditationSessions => 'セッション';

  @override
  String get lifeMeditationStart => 'プログラムを開始';

  @override
  String get lifeBreathingTitle => '4分間の呼吸。';

  @override
  String get lifeBreathingPhaseInhale => '吸う';

  @override
  String get lifeBreathingPhaseHold => '止める';

  @override
  String get lifeBreathingPhaseExhale => '吐く';

  @override
  String get lifeBreathingRhythm => 'リズム';

  @override
  String get lifeBreathingPatternBox => 'ボックス';

  @override
  String get lifeBreathingPatternCalm => '落ち着き';

  @override
  String get lifeBreathingPatternBalance => 'バランス';

  @override
  String get lifeBreathingPatternLong => 'ロング';

  @override
  String get lifeBreathingPause => '一時停止';

  @override
  String get lifeBreathingResume => '再開';

  @override
  String get lifeCharacterTitle => '人格ファーム。';

  @override
  String get lifeCharacterAvgLast30d => '平均 · 過去30日';

  @override
  String get lifeCharacterFooter =>
      '特性スコアは、ジャーナル・習慣・財務・気分データの相関から自動的に算出されます。手動では編集できず、生活を通じて変化します。';

  @override
  String get lifeFreedomTitle => '自由まであとどれくらい？';

  @override
  String get lifeFreedomNetWorth => '純資産';

  @override
  String get lifeFreedomPassiveIncome => '不労所得';

  @override
  String get lifeFreedomPassiveIncomeDelta => '/ 月 · 配当 + 利息';

  @override
  String get lifeFreedomMonthlySpendLabel => '毎月使いたい額';

  @override
  String get lifeFreedomAssumptions => '前提';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '月次ドルコスト平均';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '期待年間リターン';

  @override
  String get lifeFreedomAssumptionInflation => 'インフレ';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '安全引き出し';

  @override
  String get lifeFreedomAssumptionTargetCapital => '目標資本';

  @override
  String get lifeFreedomDisclaimer => 'これは推定であり、投資助言ではありません。前提からモデルを調整できます。';

  @override
  String get lifeGratitudeTitle => '今日の感謝。';

  @override
  String get lifeGratitudePrompt => '「今日の3つのこと…」';

  @override
  String get lifeGratitudeHint1 => '1つ目…';

  @override
  String get lifeGratitudeHint2 => '2つ目…';

  @override
  String get lifeGratitudeHint3 => '3つ目…';

  @override
  String get lifeGratitudeSkip => 'スキップ';

  @override
  String get lifeGratitudeSaved => '今日の感謝を保存しました。';

  @override
  String get lifeGratitudeLast7DaysPattern => '過去7日間のパターン';

  @override
  String get lifeVisionYear1 => '1年後。';

  @override
  String get lifeVisionYear3 => '3年後。';

  @override
  String get lifeVisionYear5 => '5年後。';

  @override
  String get lifeVisionYear10 => '10年後。';

  @override
  String get lifeVisionEdit => '編集';

  @override
  String get lifeVisionChipFamily => '+ 家族';

  @override
  String get lifeVisionChipPlace => '+ 場所';

  @override
  String get lifeVisionChipWork => '+ 仕事';

  @override
  String get lifeVisionChipHabit => '+ 習慣';

  @override
  String get lifeVisionChipRelationship => '+ 人間関係';

  @override
  String get lifeVisionFooter => 'ビジョンは目標と整合パネルに反映されます。目標の整合を見る →';

  @override
  String get lifeProjectDetailHeader => 'プロジェクト詳細';

  @override
  String get lifeProjectStatus => 'ステータス';

  @override
  String get lifeProjectCompleted => '完了';

  @override
  String get lifeProjectInProgress => '進行中';

  @override
  String get lifeProjectMilestones => 'マイルストーン';

  @override
  String get lifeProjectRequiredResources => '必要なリソース';

  @override
  String get miscVehicleTopBarLabel => '分野 · 車両';

  @override
  String get miscVehicleHubChip => '+ 給油 / 整備 / テンプレート';

  @override
  String get miscVehiclePillToday => '今日';

  @override
  String get miscVehiclePillService => '整備';

  @override
  String get miscVehiclePillInsurance => '保険';

  @override
  String get miscVehiclePillFuel => '燃料';

  @override
  String get miscVehiclePillCost => 'コスト';

  @override
  String get miscVehiclePillVehicles => '車両';

  @override
  String get miscVehicleHubSheetTitle => '車両 · 追加';

  @override
  String get miscVehicleHubSheetSubtitle => '給油、整備、支出、またはメンテナンステンプレートを追加します。';

  @override
  String get miscVehicleSectionQuickAdd => 'クイック追加';

  @override
  String get miscVehicleQuickFuelTitle => '給油';

  @override
  String get miscVehicleQuickFuelSub => 'リットル、価格、スタンド';

  @override
  String get miscVehicleQuickServiceTitle => '整備記録';

  @override
  String get miscVehicleQuickServiceSub => 'オイル、フィルター、部品';

  @override
  String get miscVehicleQuickExpenseTitle => '支出';

  @override
  String get miscVehicleQuickExpenseSub => '駐車、通行料、保険';

  @override
  String get miscVehicleSectionTemplates => 'メンテナンステンプレート';

  @override
  String get miscVehicleTplScheduleTitle => '整備スケジュール';

  @override
  String get miscVehicleTplScheduleSub => '10K/20K/40K/60K km · 標準';

  @override
  String get miscVehicleTplByFuelTitle => '燃料タイプ別';

  @override
  String get miscVehicleTplByFuelSub => 'ガソリン、ディーゼル、ハイブリッド/EV専用';

  @override
  String get miscVehicleTplSeasonalTitle => '季節の準備';

  @override
  String get miscVehicleTplSeasonalSub => '冬（10月）· 夏（3月）';

  @override
  String get miscVehicleKpiConsumption => '燃費';

  @override
  String get miscVehicleKpiConsumptionSub => '過去30日平均';

  @override
  String get miscVehicleKpiThisMonth => '今月';

  @override
  String get miscVehicleKpiMonthly => '月間';

  @override
  String get miscVehicleKpiMonthlySub => '燃料 + 整備';

  @override
  String get miscProgramsTopBarLabel => 'プログラム';

  @override
  String get miscProgramsHeroSubtitle => '数日間の構成、段階的な進化。単一の習慣よりもはるかに深い変化を。';

  @override
  String get miscSectionActive => '進行中';

  @override
  String get miscProgramUnknown => '不明';

  @override
  String get miscProgramsSectionLibrary => 'ライブラリ';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '$total日中 $currentDay日目';
  }

  @override
  String miscProgramDurationDays(Object days) {
    return '$days日';
  }

  @override
  String get miscProgramCtaActive => '進行中';

  @override
  String get miscProgramStart => 'プログラムを始める';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓ プログラム「$name」を開始しました';
  }

  @override
  String miscLoadFailed(Object error) {
    return '読み込みに失敗しました: $error';
  }

  @override
  String get miscProgramDetailTopBarLabel => 'プログラム';

  @override
  String miscProgramDayProgressPill(
    Object currentDay,
    Object completed,
    Object total,
  ) {
    return '$currentDay日目 · $completed/$total';
  }

  @override
  String miscProgramResumedSnack(Object name) {
    return '「$name」を再開しました';
  }

  @override
  String miscProgramDayDoneWithRoutines(Object day, Object count) {
    return '✓ $day日目完了 · 新しいルーティンを$count件追加';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ $day日目完了';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '「$name」を再開しました';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓ プログラム「$name」を開始しました';
  }

  @override
  String get miscProgramStartButton => 'プログラムを始める';

  @override
  String get miscProgramSectionDays => '日程';

  @override
  String get miscProgramPauseButton => 'プログラムを一時停止';

  @override
  String miscProgramPausedSnack(Object name) {
    return '「$name」を一時停止しました — いつでも再開できます';
  }

  @override
  String get miscProgramAbandonTitle => 'プログラムをやめますか？';

  @override
  String miscProgramAbandonBody(Object name) {
    return '「$name」を停止します。進捗は保存され、いつでも再開できます。';
  }

  @override
  String get miscCancel => 'キャンセル';

  @override
  String get miscProgramAbandonConfirm => 'やめる';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '「$name」を停止しました';
  }

  @override
  String get miscProgramAbandonFooter => 'プログラムをやめる';

  @override
  String miscProgramDayLabel(Object day) {
    return '$day日目';
  }

  @override
  String get miscProgramPausedBadge => '一時停止中';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '「$name」は現在一時停止中です。いつでも再開できます — 中断した日から続けられ、失われる日はありません。';
  }

  @override
  String get miscProgramResumeButton => '再開';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '今日 — $day日目';
  }

  @override
  String get miscProgramTodayDone => '今日完了 ✓';

  @override
  String get miscProgramCompleteToday => '今日を完了する';

  @override
  String get miscProgramFinishedBadge => '完了';

  @override
  String miscProgramDaysCompleted(Object days) {
    return '$days日完了 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => 'Smart Builder で自分のルーティンを作る';

  @override
  String get miscProgramRestartButton => 'プログラムを再開する';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '第$week週 · あなたへの手紙';
  }

  @override
  String get miscProgramLetterPreparing => '手紙を準備しています…';

  @override
  String get miscZRaporuTopBarLabel => 'ライフ · Zレポート';

  @override
  String miscZRaporuReportCount(Object count) {
    return '$count件のレポート';
  }

  @override
  String get miscZRaporuTitle => '毎日のZレポート';

  @override
  String get miscZRaporuSubtitle => '5分で一日を振り返る';

  @override
  String get miscZRaporuMicroTip => '毎日のZレポートの継続性を高めましょう！過去7日間で4件のレポートを送信しました。';

  @override
  String get miscZRaporuRecording => '録音中...';

  @override
  String get miscZRaporuTapToSpeak => 'タップして話す';

  @override
  String get miscZRaporuTextHint => 'またはここに入力...';

  @override
  String get miscZRaporuExtractFields => '抽出する分野';

  @override
  String get miscZRaporuModuleHealth => '健康';

  @override
  String get miscZRaporuModuleFinance => 'ファイナンス';

  @override
  String get miscZRaporuModuleEducation => '教育';

  @override
  String get miscZRaporuModuleLife => 'ライフ';

  @override
  String get miscZRaporuSubmit => 'レポートを送信';

  @override
  String get miscZRaporuExtractedData => '抽出されたデータ';

  @override
  String get miscZRaporuPreviousReports => '過去のレポート';

  @override
  String miscZRaporuDataExtractedCount(Object count) {
    return '$count件のデータを抽出';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'テキストを入力するか録音してください';

  @override
  String get miscZRaporuProcessing => 'レポートを処理中...';

  @override
  String get miscPaywallDisclaimerHeader => 'お知らせ';

  @override
  String get miscPaywallDisclaimerBody =>
      'サブスクリプションは各期間の終了時に自動更新されます。いつでも解約できます。お支払いは App Store / Google Play 経由で行われます。 ';

  @override
  String get miscPaywallRightOfWithdrawal => '解約権';

  @override
  String get miscPaywallTermsOfUse => '利用規約';

  @override
  String get miscPaywallPrivacyNotice => 'プライバシーに関する通知';

  @override
  String get miscPaywallFree => '無料';

  @override
  String get miscPaywallProductUnavailable =>
      '選択した商品を現在ストアから取得できません。数秒後にもう一度お試しください。';

  @override
  String get miscPaywallPurchasePending => '購入は承認待ちです。確認されたらお知らせします。';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '復元に失敗しました: $error';
  }

  @override
  String miscPaywallPurchaseFailed(Object error) {
    return '購入に失敗しました: $error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domain は Premium 機能です';
  }

  @override
  String get miscPaywallLockedBody =>
      'サブスクリプションを開始して、すべての分野のロックを解除し、高度な分析にアクセスしましょう。';

  @override
  String get miscPaywallUpgrade => 'アップグレード';

  @override
  String get miscWeeklyTopBarLabel => 'ライフ · 振り返り';

  @override
  String get miscWeeklyTitle => 'Zレポート';

  @override
  String get miscWeeklySectionEssence => '今週のエッセンス';

  @override
  String get miscWeeklyAiRoleTag => '振り返り · AI';

  @override
  String get miscWeeklySectionRetreat => '3つの問いの内省';

  @override
  String get miscErrorStateTitle => '問題が発生しました';

  @override
  String get onboardingConsentDialogTitle => '最終確認';

  @override
  String get onboardingConsentIntro => 'LifeOS の利用を開始する前に、次の同意が必要です:';

  @override
  String get onboardingConsentPrivacyTitle => 'プライバシーポリシーを読み、同意します';

  @override
  String get onboardingConsentPrivacyLink => 'プライバシーポリシーを読む';

  @override
  String get onboardingConsentTermsTitle => '利用規約に同意します';

  @override
  String get onboardingConsentTermsLink => '規約を読む';

  @override
  String get onboardingConsentAiTitle =>
      'AI 機能を有効にする(クエリは Google Gemini に送信されます)';

  @override
  String get onboardingConsentAiHint =>
      '過去のデータが AI の学習に使われることはありません。後で「自分 → プライバシー」からオフにできます。';

  @override
  String get onboardingConsentSyncTitle => 'クラウド同期(任意)';

  @override
  String get onboardingConsentSyncHint => 'デバイス間の同期用です。不要ならオフのままにしてください。';

  @override
  String get onboardingConsentCancelButton => 'キャンセル';

  @override
  String get onboardingConsentConfirmButton => '確認して開始';

  @override
  String get onboardingRecoTopBar => 'あなたへのおすすめ';

  @override
  String get onboardingRecoTitle => 'どこから始めますか?';

  @override
  String get onboardingRecoSubtitle => '分野を選んでください — 科学的根拠に基づくスターターセットを提案します。';

  @override
  String get onboardingRecoFocusSleep => 'より良い睡眠';

  @override
  String get onboardingRecoFocusFitness => '運動';

  @override
  String get onboardingRecoFocusMind => '心 / ストレス';

  @override
  String get onboardingRecoFocusLearning => '学習 / 集中';

  @override
  String get onboardingRecoFocusNutrition => '栄養';

  @override
  String get onboardingRecoFocusNewHabit => '新しい習慣';

  @override
  String get onboardingRecoSeededNote =>
      'オンボーディングの回答に基づいて選択されました — 必要なら変更してください。';

  @override
  String get onboardingRecoDailyTimeLabel => '1日の時間';

  @override
  String get onboardingRecoTimeLow => '少なめ · 5分';

  @override
  String get onboardingRecoTimeMedium => '普通 · 15分';

  @override
  String get onboardingRecoTimeHigh => 'たっぷり · 45分';

  @override
  String get onboardingRecoStructureTitle => 'ガイド付きプログラムが欲しい';

  @override
  String get onboardingRecoStructureSubtitle => '複数日にわたる段階的な道のりを追加します。';

  @override
  String get onboardingRecoForYouLabel => 'あなたへ';

  @override
  String get onboardingRecoProgramLabel => 'プログラム';

  @override
  String get onboardingRecoProgramSubtitle => 'ガイド付きの道のり';

  @override
  String get onboardingRecoRoutinesLabel => 'ルーティン';

  @override
  String get onboardingRecoAddAllButton => 'すべて追加';

  @override
  String get onboardingRecoSkip => '今はスキップ';

  @override
  String get onboardingPersonaHeaderLabel => 'アイデンティティの選択';

  @override
  String get onboardingPersonaTitle => 'あなたは誰ですか?';

  @override
  String get onboardingPersonaSubtitle =>
      'あなたの選択が LifeOS をあなた中心に構築します — ダッシュボード、既定の目標、AI の提案がそれに合わせて形作られます。';

  @override
  String get onboardingPersonaConfirmEmpty => 'アイデンティティを選択';

  @override
  String get onboardingPersonaConfirmSelected => '自分のアイデンティティを確定 →';

  @override
  String get onboardingPersonaAthleteTitle => 'アスリート';

  @override
  String get onboardingPersonaAthleteTagline => 'パフォーマンス、回復、トレーニング';

  @override
  String get onboardingPersonaProfessionalTitle => 'プロフェッショナル';

  @override
  String get onboardingPersonaProfessionalTagline => '生産性、ファイナンス、バランス';

  @override
  String get onboardingPersonaStudentTitle => '学生';

  @override
  String get onboardingPersonaStudentTagline => '学習、フラッシュカード、集中';

  @override
  String get onboardingPersonaParentTitle => '親';

  @override
  String get onboardingPersonaParentTagline => '家族、ルーティン、計画';

  @override
  String get onboardingPersonaRetireeTitle => '退職者';

  @override
  String get onboardingPersonaRetireeTagline => '健康、社交、趣味';

  @override
  String get onboardingPersonaEntrepreneurTitle => '起業家';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR、指標、グロース';

  @override
  String get onboardingPersonaCustomTitle => 'カスタム';

  @override
  String get onboardingPersonaCustomTagline => 'すべてのダッシュボードをオン、自分で設定';

  @override
  String get onboardingHealthAppBarTitle => '健康プロフィール';

  @override
  String get onboardingHealthStep1Title => '基本情報';

  @override
  String get onboardingHealthStep1Desc => 'BMR と TDEE を正確に計算するために必要です。';

  @override
  String get onboardingHealthFillAllError => 'すべての項目を入力してください';

  @override
  String get onboardingHealthGenderMale => '男性';

  @override
  String get onboardingHealthGenderFemale => '女性';

  @override
  String get onboardingHealthFieldAge => '年齢';

  @override
  String get onboardingHealthFieldHeight => '身長';

  @override
  String get onboardingHealthFieldWeight => '体重';

  @override
  String get onboardingHealthStep2Title => '病歴';

  @override
  String get onboardingHealthStep2Desc => '現在の疾患、アレルギー、服用中の薬はありますか?';

  @override
  String get onboardingHealthAddMedicalItem => '医療項目を追加(任意)';

  @override
  String get onboardingHealthStep3Title => '主な目標';

  @override
  String get onboardingHealthStep3Desc => '何を達成しようとしていますか?';

  @override
  String get onboardingHealthGoalCut => '脂肪減少';

  @override
  String get onboardingHealthGoalBulk => '増量';

  @override
  String get onboardingHealthGoalMaintain => '維持';

  @override
  String get onboardingHealthGoalRecomp => 'リコンポジション';

  @override
  String get onboardingHealthStep4Title => '活動レベル';

  @override
  String get onboardingHealthStep4Desc => '平均してどのくらい活動的ですか?';

  @override
  String get onboardingHealthActivitySedentary => '座りがち (1.2)';

  @override
  String get onboardingHealthActivityLight => '軽い (1.375)';

  @override
  String get onboardingHealthActivityModerate => '中程度 (1.55)';

  @override
  String get onboardingHealthActivityActive => '活発 (1.725)';

  @override
  String get onboardingHealthStep5Title => '食事の好み';

  @override
  String get onboardingHealthStep5Desc => 'マクロ栄養素の配分はどうしたいですか?';

  @override
  String get onboardingHealthDietBalanced => 'バランス型';

  @override
  String get onboardingHealthDietHighProtein => '高タンパク';

  @override
  String get onboardingHealthDietLowCarb => '低炭水化物';

  @override
  String get onboardingHealthStep6Title => 'トレーニング構成';

  @override
  String get onboardingHealthStep6Desc => '週ごとのトレーニング分割を設定してください。';

  @override
  String get onboardingHealthStep6Placeholder =>
      '分割構成の下書き… ひとまず「次へ」をタップしてください。';

  @override
  String get onboardingHealthStep7Title => 'エクササイズビルダー';

  @override
  String get onboardingHealthStep7Desc => '日ごとにエクササイズを選んでください。';

  @override
  String get onboardingHealthStep7Placeholder => 'ルーティンを作成… 有酸素運動に進むには「次へ」をタップ';

  @override
  String get onboardingHealthStep8Title => '有酸素運動の目標';

  @override
  String get onboardingHealthStep8Desc => '週ごとの目標時間(分)。';

  @override
  String get onboardingHealthFieldMinPerWeek => '分 / 週';

  @override
  String get onboardingHealthStep9Title => '水分摂取目標';

  @override
  String get onboardingHealthStep9Desc => '体重 1kg あたり 35ml を推奨します。';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml / 日';

  @override
  String get onboardingHealthStep10Title => '睡眠目標';

  @override
  String get onboardingHealthStep10Desc => '1 晩あたり 7〜9 時間を目指しましょう。';

  @override
  String get onboardingHealthFieldHours => '時間';

  @override
  String get onboardingHealthStep11Title => '確認してエンジンを構築';

  @override
  String get onboardingHealthStep11Desc => '計算された基準値はこちらです。';

  @override
  String get onboardingHealthSummaryGoal => '目標';

  @override
  String get onboardingHealthSummaryTargetCalories => '目標カロリー';

  @override
  String get onboardingHealthSummaryProtein => 'タンパク質';

  @override
  String get onboardingHealthSummaryFat => '脂質';

  @override
  String get onboardingHealthSummaryCarbs => '炭水化物';

  @override
  String get onboardingHealthSubmitBuilding => '作成中...';

  @override
  String get onboardingHealthSubmitButton => 'セットアップを完了';

  @override
  String get onboardingWizardBack => '戻る';

  @override
  String get onboardingFinanceAppBarTitle => 'ファイナンス設定';

  @override
  String get onboardingFinanceSkip => 'スキップ';

  @override
  String get onboardingFinanceStep1Title => '収入の種類';

  @override
  String get onboardingFinanceStep1Subtitle => '主な収入はどのように得ていますか?';

  @override
  String get onboardingFinanceIncomeSalary => '給与';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '自営業';

  @override
  String get onboardingFinanceIncomeMixed => '混合';

  @override
  String get onboardingFinancePayFreqLabel => '支払い頻度';

  @override
  String get onboardingFinancePayWeekly => '毎週';

  @override
  String get onboardingFinancePayBiweekly => '隔週';

  @override
  String get onboardingFinancePayMonthly => '毎月';

  @override
  String get onboardingFinanceStep2Title => '月間の数値';

  @override
  String get onboardingFinanceStep2Subtitle => 'おおよその月額を入力してください。';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '月収';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '月間固定費';

  @override
  String get onboardingFinanceDailyNetBudget => '1日の純予算';

  @override
  String get onboardingFinanceStep3Title => '債務・義務';

  @override
  String get onboardingFinanceStep3Subtitle => '現在の借入や継続的な支払い義務はありますか?';

  @override
  String get onboardingFinanceDebtNo => '借入なし';

  @override
  String get onboardingFinanceDebtYes => '借入あり';

  @override
  String get onboardingFinanceObligationLabel => '債務レベル';

  @override
  String get onboardingFinanceLevelLow => '低';

  @override
  String get onboardingFinanceLevelMedium => '中';

  @override
  String get onboardingFinanceLevelHigh => '高';

  @override
  String get onboardingFinanceStep4Title => 'リスクプロファイル';

  @override
  String get onboardingFinanceStep4Subtitle => '投資リスクにどの程度抵抗がありませんか?';

  @override
  String get onboardingFinanceRiskConservative => '保守的';

  @override
  String get onboardingFinanceRiskBalanced => 'バランス型';

  @override
  String get onboardingFinanceRiskAggressive => '積極的';

  @override
  String get onboardingFinanceHorizonLabel => '投資期間';

  @override
  String get onboardingFinanceHorizonShort => '短期(2年未満)';

  @override
  String get onboardingFinanceHorizonMedium => '中期(2〜5年)';

  @override
  String get onboardingFinanceHorizonLong => '長期(5年以上)';

  @override
  String get onboardingFinanceStep5Title => 'ポートフォリオ';

  @override
  String get onboardingFinanceStep5Subtitle =>
      '必要なら既存の資産を追加してください。このステップはスキップできます。';

  @override
  String get onboardingFinanceAddAsset => '資産を追加';

  @override
  String get onboardingFinanceStep6Title => '貯蓄目標';

  @override
  String get onboardingFinanceStep6Subtitle => '資金目標を設定してください。';

  @override
  String get onboardingFinanceSavingsRate => '貯蓄率';

  @override
  String get onboardingFinanceEmergencyFund => '緊急予備資金';

  @override
  String get onboardingFinanceMonthlySavings => '月間貯蓄';

  @override
  String get onboardingFinanceEmergencyFundTarget => '緊急予備資金の目標';

  @override
  String get onboardingFinanceStep7Title => '確認して作成';

  @override
  String get onboardingFinanceStep7Subtitle => 'ファイナンス環境の準備ができました。';

  @override
  String get onboardingFinanceSubmitButton => 'セットアップを完了';

  @override
  String get onboardingFinanceSummaryIncomeType => '収入の種類';

  @override
  String get onboardingFinanceSummaryPayFreq => '支払い頻度';

  @override
  String get onboardingFinanceSummaryFixedExpense => '固定費';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'リスクプロファイル';

  @override
  String get onboardingFinanceSummaryHorizon => '期間';

  @override
  String get onboardingFinanceSummaryAssets => '資産';

  @override
  String get onboardingFinanceSummaryTargetSavings => '目標貯蓄';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '資産を追加';

  @override
  String get onboardingFinanceAssetFieldType => '種類';

  @override
  String get onboardingFinanceAssetFieldName => '名前(任意)';

  @override
  String get onboardingFinanceDialogCancel => 'キャンセル';

  @override
  String get onboardingFinanceDialogAdd => '追加';

  @override
  String get routinesTopBarTitle => 'マイルーティン';

  @override
  String get routinesNewFab => '新しいルーティン';

  @override
  String get routinesModuleAll => 'すべて';

  @override
  String get routinesModuleHealth => '健康';

  @override
  String get routinesModuleLife => 'ライフ';

  @override
  String get routinesModuleEducation => '学習';

  @override
  String get routinesModuleFinance => 'ファイナンス';

  @override
  String get routinesActiveHeading => 'アクティブなルーティン';

  @override
  String get routinesSearchHint => 'ルーティンを検索…';

  @override
  String get routinesNoFilterMatch => 'フィルターに一致するルーティンはありません';

  @override
  String get routinesEmptyTitle => 'まだルーティンがありません';

  @override
  String get routinesEmptySubtitle => 'テンプレートライブラリから選ぶか、ゼロから自分専用のルーティンを作りましょう。';

  @override
  String get routinesBrowseTemplates => 'テンプレートを見る';

  @override
  String get routinesDeleteDialogTitle => 'ルーティンを削除しますか？';

  @override
  String get routinesCancel => 'キャンセル';

  @override
  String get routinesDelete => '削除';

  @override
  String get routinesGentleStreakTooltip => 'やさしいストリーク：1回のスキップOK';

  @override
  String get routinesCompleteTodayTooltip => '今日完了する';

  @override
  String get routinesDetailTopBarTitle => 'ルーティン';

  @override
  String get routinesPillCritical => '重要';

  @override
  String get routinesPillGentleStreak => 'やさしいストリーク';

  @override
  String get routinesPillStrictStreak => '厳格なストリーク';

  @override
  String get routinesHeatmapSectionLabel => '直近12週間';

  @override
  String get routinesConsistencySectionLabel => '継続度 · 7日間平均';

  @override
  String get routinesEditButton => '編集';

  @override
  String get routinesCompleteTodayButton => '今日完了する';

  @override
  String get routinesDeleteRoutineButton => 'ルーティンを削除';

  @override
  String get routinesTemplateSourceLabel => 'テンプレートの出典';

  @override
  String get routinesIdentityLabel => 'アイデンティティ · なぜ';

  @override
  String get routinesNotesLabel => 'メモ';

  @override
  String get routinesConsistencyChartEmpty => '数日分を完了すると、ここに継続度の曲線が表示されます。';

  @override
  String get routinesBuilderEditTopBar => '編集';

  @override
  String get routinesBuilderNewTopBar => '新しいルーティン';

  @override
  String get routinesBuilderEditHeading => 'ルーティンを編集';

  @override
  String get routinesBuilderNewHeading => 'ゼロからルーティン';

  @override
  String get routinesBuilderEditSubtitle => 'このルーティンの項目を更新します。過去の完了記録は保持されます。';

  @override
  String get routinesBuilderNewSubtitle => 'テンプレートの代わりに自分のものを追加。すべて1画面で。';

  @override
  String get routinesBuilderNameLabel => '名前';

  @override
  String get routinesBuilderNameHint => '例：朝の10分瞑想';

  @override
  String get routinesBuilderIdentityLabel => 'アイデンティティ · なぜ（任意）';

  @override
  String get routinesBuilderIdentityHelp =>
      'このルーティンはあなたをどんな人にしますか？アイデンティティに根ざした習慣はより長続きします。';

  @override
  String get routinesBuilderIdentityHint => '例：健康で規律ある人になりたい';

  @override
  String get routinesBuilderTrackTypeLabel => 'どう記録しますか？';

  @override
  String get routinesKindCheckbox => 'チェック';

  @override
  String get routinesKindQuantity => '数値';

  @override
  String get routinesKindDuration => '時間（分）';

  @override
  String get routinesKindTargetByDate => '期日付き';

  @override
  String get routinesKindAvoid => 'やめる';

  @override
  String get routinesHealthSourceSteps => '歩数';

  @override
  String get routinesHealthSourceSleep => '睡眠';

  @override
  String get routinesHealthSourceWorkout => 'ワークアウト';

  @override
  String get routinesModuleLifeChip => 'ライフ';

  @override
  String get routinesWeekdayMon => '月';

  @override
  String get routinesWeekdayTue => '火';

  @override
  String get routinesWeekdayWed => '水';

  @override
  String get routinesWeekdayThu => '木';

  @override
  String get routinesWeekdayFri => '金';

  @override
  String get routinesWeekdaySat => '土';

  @override
  String get routinesWeekdaySun => '日';

  @override
  String get routinesBuilderNotFoundSnack => 'ルーティンが見つかりません';

  @override
  String get routinesBuilderNameRequiredSnack => 'ルーティンには名前が必要です';

  @override
  String get routinesBuilderPickDaySnack => '少なくとも1日を選んでください';

  @override
  String get routinesAvoidExplainer =>
      'やめるルーティン：やりたくないこと（飲酒、スクリーン、喫煙…）を避けます。クリーンに過ごせた日をマークしましょう — ストリークは「クリーンな日」を数えます。';

  @override
  String get routinesTargetHint3 => '目標（例：3）';

  @override
  String get routinesUnitHintGlass => '単位（例：杯）';

  @override
  String get routinesDurationHint20 => '時間（分）（例：20）';

  @override
  String get routinesTargetHint5 => '目標（例：5）';

  @override
  String get routinesUnitHintKg => '単位（例：kg）';

  @override
  String get routinesPickEndDate => '終了日を選択';

  @override
  String get routinesHealthAutoLabel => 'ヘルスから自動完了（任意）';

  @override
  String get routinesHealthStepsExplainer =>
      '1日の歩数が7,000を超えると、Apple Health / Health Connect がこのルーティンを自動でマークします。許可は端末上で求められます。';

  @override
  String get routinesHealthSleepExplainer =>
      '夜の睡眠が6時間（360分）を超えると、このルーティンは自動的に完了します。許可は端末上で求められます。';

  @override
  String get routinesHealthWorkoutExplainer =>
      'その日に記録されたワークアウトがあると、このルーティンは自動的に完了します。許可は端末上で求められます。';

  @override
  String get routinesAreaLabel => 'どの分野？';

  @override
  String get routinesFrequencyLabel => '頻度';

  @override
  String get routinesFreqDailySegment => '毎日';

  @override
  String get routinesFreqSpecificDaysSegment => '特定の曜日';

  @override
  String get routinesDescriptionLabel => '説明（任意）';

  @override
  String get routinesDescriptionHint => '例：毎日起きてすぐ';

  @override
  String get routinesReminderLabel => 'リマインダー';

  @override
  String get routinesReminderNone => 'リマインダーなし（追加）';

  @override
  String routinesReminderSuggestion(Object time) {
    return 'You usually log around $time';
  }

  @override
  String get routinesReminderUseSuggestion => 'Use';

  @override
  String get routinesReminderComingSoon =>
      '通知システムは今後のアップデートで提供されます。今のところ保存されるだけです。';

  @override
  String get routinesCriticalLabel => '重要なルーティン';

  @override
  String get routinesCriticalSub => 'このルーティンを飛ばすと、その日は「半分」評価になります';

  @override
  String get routinesGentleStreakLabel => 'やさしいストリーク';

  @override
  String get routinesGentleStreakSub =>
      'オン：1回のスキップOK。オフ：厳格 — 1回でも逃すとストリークがリセットされます。';

  @override
  String get routinesSaveChangesButton => '変更を保存';

  @override
  String get routinesSaveRoutineButton => 'ルーティンを保存';

  @override
  String get routinesNotifTrackerComingSoon => '通知とトラッカー連携は今後のアップデートで提供されます。';

  @override
  String get routinesInsightsTopBar => 'インサイト';

  @override
  String get routinesInsightsEmpty =>
      'まだルーティンがありません。いくつかのルーティンを追加して完了すると、ここにインサイトが表示されます。';

  @override
  String get routinesInsightsHeading => 'ルーティンのインサイト';

  @override
  String get routinesStatActive => 'アクティブなルーティン';

  @override
  String get routinesStatTotalCompletions => '完了の合計';

  @override
  String get routinesStatLast30 => '直近30日';

  @override
  String get routinesStatConsistency => '継続度';

  @override
  String get routinesInsightMostConsistent => '最も継続的';

  @override
  String get routinesInsightStrongestWeekday => '最も強い曜日';

  @override
  String get routinesModuleBreakdownLabel => 'モジュール別内訳';

  @override
  String get routinesHealthSectionLabel => '健康';

  @override
  String get routinesHealthSyncDescription =>
      'Apple Health / Health Connect から歩数・睡眠・ワークアウトのデータを読み取り、一致するルーティンを自動で完了します。許可は端末上で求められます。';

  @override
  String get routinesHealthSyncFailed => 'ヘルスデータを読み取れませんでした — 端末で許可が必要です。';

  @override
  String get routinesHealthSyncNoMatch => '完了できる一致するヘルスデータが見つかりませんでした。';

  @override
  String get routinesHealthSyncBusy => '同期中…';

  @override
  String get routinesHealthSyncButton => 'ヘルスデータと同期';

  @override
  String get routinesValueCheckInEnterValue => '今日の値を入力';

  @override
  String get routinesValueCheckInValueHint => '値';

  @override
  String get routinesValueCheckInNoteHint => 'メモ（任意）';

  @override
  String get routinesValueCheckInInvalidNumber => '有効な数値を入力してください';

  @override
  String get routinesValueCheckInCancel => 'キャンセル';

  @override
  String get routinesSaveButton => '保存';

  @override
  String get routinesTodaySectionLabel => 'マイルーティン';

  @override
  String get routinesTodaySeeAll => 'すべて見る';

  @override
  String get routinesTodayEmptyTitle => 'まだルーティンがありません';

  @override
  String get routinesTodayEmptySubtitle => 'テンプレートライブラリから選ぶか、自分のルーティンを作りましょう';

  @override
  String get routinesTodayGentleStreakTooltip => 'やさしいストリーク';

  @override
  String get routinesTodayCompleteTooltip => '完了';

  @override
  String get routinesMonthJan => '1月';

  @override
  String get routinesMonthFeb => '2月';

  @override
  String get routinesMonthMar => '3月';

  @override
  String get routinesMonthApr => '4月';

  @override
  String get routinesMonthMay => '5月';

  @override
  String get routinesMonthJun => '6月';

  @override
  String get routinesMonthJul => '7月';

  @override
  String get routinesMonthAug => '8月';

  @override
  String get routinesMonthSep => '9月';

  @override
  String get routinesMonthOct => '10月';

  @override
  String get routinesMonthNov => '11月';

  @override
  String get routinesMonthDec => '12月';

  @override
  String get settingsTopBarTitle => '設定';

  @override
  String get settingsHeroTitle => '私。';

  @override
  String get settingsSectionProfile => 'プロフィール';

  @override
  String get settingsRowIdentityTitle => 'あなたのアイデンティティ';

  @override
  String get settingsRowIdentitySub => '生体データ、目標、睡眠ウィンドウ';

  @override
  String get settingsRowArchivedCategoriesTitle => 'Archived categories';

  @override
  String get settingsRowArchivedCategoriesSub =>
      'See and restore what you archived';

  @override
  String get settingsRowMentorPersonaTitle => 'メンターのペルソナ';

  @override
  String get settingsRowMentorPersonaSub => 'AIコーチングのトーンを選ぶ';

  @override
  String get settingsRowAiMemoryTitle => 'AIメモリ';

  @override
  String get settingsRowAiMemorySub => 'AIがあなたについて覚えている事実';

  @override
  String get settingsRowRoutinesTitle => 'マイルーティン';

  @override
  String get settingsRowRoutinesSub => 'アクティブなルーティンを表示・完了・編集';

  @override
  String get settingsRowInsightsTitle => 'インサイト';

  @override
  String get settingsRowInsightsSub => '一貫性、最も安定したルーティン、モジュール分布';

  @override
  String get settingsRowBrainSetupTitle => 'ブレインのセットアップ';

  @override
  String get settingsRowBrainSetupSub => '健康プロフィール+現在/理想の自分+目標でブレインを育てる';

  @override
  String get settingsRowBrainInsightsTitle => 'ブレインのインサイト';

  @override
  String get settingsRowBrainInsightsSub => '領域横断のパターン+ブレインに個人的な質問をする';

  @override
  String get settingsRowZReportTitle => 'Zレポート（毎日）';

  @override
  String get settingsRowZReportSub => '夜に音声/テキストで一日をブレインに記録';

  @override
  String get settingsRowBrainSettingsTitle => 'ブレインの設定';

  @override
  String get settingsRowBrainSettingsSub => 'モデルの状態+ダウンロード+プライバシー+ブレインのリセット';

  @override
  String get settingsRowProgramsTitle => 'プログラム';

  @override
  String get settingsRowProgramsSub => '複数日のプログラム — 21日間の朝リセットなど';

  @override
  String get settingsRowHouseholdTitle => '世帯';

  @override
  String get settingsRowHouseholdSub => '家族／パートナーとのデータ共有';

  @override
  String get settingsSectionFinance => 'ファイナンス';

  @override
  String get settingsRowCategoryRulesTitle => '自動カテゴリルール';

  @override
  String get settingsRowCategoryRulesSub => '店舗 → カテゴリの割り当て';

  @override
  String get settingsRowSubscriptionsTitle => 'サブスクリプション';

  @override
  String get settingsRowSubscriptionsSub => 'アクティブ＋未使用のサブスクを追跡';

  @override
  String get settingsSectionAccount => 'アカウント';

  @override
  String get settingsRowSignInTitle => 'ログイン／新規登録';

  @override
  String get settingsRowSignInSub => 'クラウド同期のために';

  @override
  String get settingsRowSignOutTitle => 'サインアウト';

  @override
  String get settingsRowSignOutSub => 'このデバイスでのクラウド同期が停止します';

  @override
  String get settingsSignOutDialogTitle => 'サインアウトしますか？';

  @override
  String get settingsSignOutDialogBody =>
      'ローカルデータはこのデバイスに残ります。再度サインインするまでクラウド同期は一時停止します。';

  @override
  String get settingsSignedOutSnack => 'サインアウトしました。';

  @override
  String settingsSignOutFailedSnack(Object error) {
    return 'サインアウトに失敗しました: $error';
  }

  @override
  String get settingsRowPlansTitle => 'プラン／アップグレード';

  @override
  String get settingsRowPlansSub => '無料／ミドル／フル — 1か月無料トライアル';

  @override
  String get settingsSectionData => 'データ';

  @override
  String get settingsRowCategoriesTitle => 'カテゴリ';

  @override
  String get settingsRowCategoriesSub => 'アクティブ＋アーカイブ済みのトラッキングカテゴリ';

  @override
  String get settingsRowTrackersTitle => 'Custom trackers';

  @override
  String get settingsRowTrackersSub =>
      'Track anything with your own daily metrics';

  @override
  String get settingsRowTemplateLibraryTitle => 'テンプレートライブラリ';

  @override
  String get settingsRowTemplateLibrarySub =>
      '60以上の既製プラン · トレーニング、栄養、ファイナンス、習慣';

  @override
  String get settingsRowSyncNowTitle => '今すぐ同期';

  @override
  String get settingsRowSyncNowSub => 'クラウドとの手動同期';

  @override
  String get settingsSyncStartedSnack => '同期を開始しました。';

  @override
  String get settingsSyncDoneSnack =>
      'Sync complete — your data is up to date.';

  @override
  String settingsSyncFailedSnack(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsRowExportTitle => 'エクスポート';

  @override
  String get settingsRowExportSub => 'JSON / CSV をダウンロード';

  @override
  String get settingsRowDoctorReportTitle => '医師用レポート（PDF）';

  @override
  String get settingsRowDoctorReportSub => '健康データの要約を共有';

  @override
  String get doctorReportPeriodTitle => 'レポート期間';

  @override
  String get doctorReportPeriod7 => '過去7日間';

  @override
  String get doctorReportPeriod30 => '過去30日間';

  @override
  String get doctorReportPeriod90 => '過去90日間';

  @override
  String get doctorReportNote =>
      'PDFは医療者と共有しやすいよう英語で作成されます。共有しない限り、データが端末の外に出ることはありません。';

  @override
  String get doctorReportGenerate => '作成して共有';

  @override
  String doctorReportFailed(Object error) {
    return 'レポートを作成できませんでした：$error';
  }

  @override
  String get settingsRowBackupTitle => 'バックアップ';

  @override
  String get settingsRowBackupSub => 'iCloud / Google Drive';

  @override
  String get settingsRowArchiveTitle => 'アーカイブ';

  @override
  String get settingsRowArchiveSub => 'すべての月次レポート';

  @override
  String get settingsSectionDiagnostics => '診断';

  @override
  String get settingsRowDiagnosticsTitle => '診断';

  @override
  String get settingsRowDiagnosticsSub => 'アプリのヘルスログ、クラッシュレポート';

  @override
  String get settingsRowHealthLogsTitle => 'ヘルスログ';

  @override
  String get settingsRowHealthLogsSub => '詳細なアプリヘルスジャーナル';

  @override
  String get settingsRowPrivacyTitle => 'プライバシー';

  @override
  String get settingsRowPrivacySub => 'GDPR・Sentry のオプトアウト';

  @override
  String get settingsRowPrivacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get settingsRowPrivacyPolicySub => 'データ利用、GDPR、KVKK';

  @override
  String get settingsRowTermsTitle => '利用規約';

  @override
  String get settingsRowTermsSub => 'サービス利用規約、サブスクリプション規則';

  @override
  String get settingsSectionAccountActions => 'アカウント操作';

  @override
  String get settingsRowDeleteAccountTitle => 'アカウントを完全に削除';

  @override
  String get settingsRowDeleteAccountSub => 'すべてのデータが削除されます。元に戻せません。';

  @override
  String get settingsAppFooter => 'LifeOS v1.5.0 · オフラインファーストの個人ライフOS。';

  @override
  String get settingsDeleteDialogTitle => 'アカウントを削除';

  @override
  String get settingsDeleteConfirmWord => '削除';

  @override
  String get settingsDeleteDialogIntro => 'アカウントを削除すると、次のようになります：';

  @override
  String get settingsDeleteDialogBulletData => '• すべてのデータ（習慣、目標、ログ）が削除されます。';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 有効なサブスクリプションがある場合は、App Store/Play で別途解約する必要があります。';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• この操作は元に戻せません。';

  @override
  String get settingsDeleteConfirmPrompt => '確認のため、下に「削除」と入力してください：';

  @override
  String get settingsCancelButton => 'キャンセル';

  @override
  String get settingsDeleteAccountButton => 'アカウントを削除';

  @override
  String get settingsAccountDeletedSnack => 'アカウントを削除しました。ログアウトしています...';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'アカウントを削除できませんでした: $error';
  }

  @override
  String get settingsHouseholdCreateDialogTitle => '世帯を作成';

  @override
  String get settingsHouseholdCreateDialogHint => '自宅';

  @override
  String get settingsHouseholdJoinDialogTitle => 'コードで参加';

  @override
  String get settingsHouseholdJoinedSnack => '世帯に参加しました。';

  @override
  String get settingsHouseholdOfflineSnack =>
      '世帯を共有するには、まずアカウントを作成してください — 設定 → アカウント。';

  @override
  String get settingsDialogDismissButton => '取り消す';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsHouseholdEmptyHero => '世帯。';

  @override
  String get settingsHouseholdEmptyLabel => 'まだ世帯がありません';

  @override
  String get settingsHouseholdEmptyQuote =>
      '「世帯を作成しましょう — パートナーや子ども、ゲストが、あなたが選んだ領域をあなたと共有できます。」';

  @override
  String get settingsHouseholdCreateButton => '世帯を作成';

  @override
  String get settingsHouseholdJoinButton => 'コードで参加';

  @override
  String settingsHouseholdDetailHero(Object name) {
    return '世帯：$name。';
  }

  @override
  String settingsHouseholdMembersShares(Object count) {
    return '$count メンバー · 5 共有';
  }

  @override
  String get settingsHouseholdFooterPreview =>
      'Your choices are saved, but nothing is shared yet: cross-member sharing isn\'t switched on. When it goes live you\'ll be told exactly what becomes visible before anything leaves your device.';

  @override
  String get settingsHouseholdUnavailable =>
      'Shared household isn\'t available right now: this device can\'t reach the household service. Nothing has been saved or shared. Your own data is untouched.';

  @override
  String get settingsHouseholdFooter =>
      '共有はリアルタイムです。あるメンバーが記録すると、全員にすぐ表示されます。オーナーは常にすべてのデータにアクセスできます。';

  @override
  String get settingsHouseholdSelf => 'あなた';

  @override
  String get settingsHouseholdRoleOwnerQuoted => '「オーナー」';

  @override
  String settingsHouseholdMemberSince(Object date) {
    return 'メンバー\n$date';
  }

  @override
  String settingsHouseholdRoleQuoted(Object role) {
    return '「$role」';
  }

  @override
  String get settingsHouseholdRoleOwner => 'オーナー';

  @override
  String get settingsHouseholdRolePartner => 'パートナー';

  @override
  String get settingsHouseholdRoleGuest => 'ゲスト';

  @override
  String get settingsHouseholdShareLevelFull => 'フルアクセス';

  @override
  String get settingsHouseholdShareLevelReadOnly => '読み取り専用';

  @override
  String get settingsHouseholdShareNotShared => '共有されていません';

  @override
  String get settingsDomainFinance => 'ファイナンス';

  @override
  String get settingsDomainLife => 'ライフ';

  @override
  String get settingsDomainHealth => 'ヘルス';

  @override
  String get settingsDomainVehicle => '車両';

  @override
  String get settingsDomainCalendar => 'カレンダー';

  @override
  String get settingsDomainEducation => '教育';

  @override
  String get settingsHouseholdGenerateInviteLoading => '招待コードを生成中…';

  @override
  String get settingsHouseholdGenerateInvite => '招待コードを生成';

  @override
  String get settingsHouseholdInviteHintQuote =>
      '「コードは72時間有効です。新しいメンバーには、あなたが付与した権限だけが見えます。」';

  @override
  String get settingsHouseholdShareCodeQuote =>
      '「このコードを共有しましょう — 1人が参加するまで有効です。」';

  @override
  String get settingsHouseholdCodeValid72h => '72時間有効';

  @override
  String get settingsHouseholdCopyButton => 'コピー';

  @override
  String get settingsHouseholdShareButton => '共有';

  @override
  String get settingsMemoryHero => 'AIが覚えていること。';

  @override
  String settingsMemoryFactsCount(Object count) {
    return '$count 件の事実を保存';
  }

  @override
  String get settingsMemoryComposerHint => '新しい事実を追加...';

  @override
  String get settingsMemoryAddPreviewAi =>
      '\"I\'ll categorise this on your device and save it with the confidence I actually compute. I\'ll take it into account in the next chat.\"';

  @override
  String get settingsMemoryAddPreviewNoAi =>
      '\"The on-device AI isn\'t ready, so I\'ll save this exactly as you wrote it — without a category. I\'ll still take it into account.\"';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'すべて · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return 'ヘルス · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return 'ファイナンス · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '教育 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return 'ライフ · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '車両 · $count';
  }

  @override
  String get settingsMemoryFooter => 'AIは応答のたびにこれらの事実を読み取り、あなた向けに最適化します。';

  @override
  String get settingsMentorSaveButton => '保存';

  @override
  String get settingsMentorSectionLabel => 'メンターのペルソナ';

  @override
  String get settingsMentorIntroQuote => '「トーンを選んでください。AIはすべての回答をこの声で行います。」';

  @override
  String get settingsMentorPersonaCalmName => '穏やかなコーチ';

  @override
  String get settingsMentorPersonaToughName => '厳しいコーチ';

  @override
  String get settingsMentorPersonaStoicName => 'ストア派の賢者';

  @override
  String get settingsMentorFooter =>
      'ペルソナは、AIの日々の言い回し、振り返りの質問、Zレポートの要約を左右します。チャット中いつでも変更できます。';

  @override
  String get settingsProfileAppBarTitle => 'プロフィール';

  @override
  String get settingsProfileSectionPersonal => '個人情報';

  @override
  String get settingsProfileFieldFullName => '氏名';

  @override
  String get settingsProfileFieldEmail => 'メールアドレス';

  @override
  String get settingsProfileFieldBirthDate => '生年月日';

  @override
  String get settingsProfileFieldGender => '性別';

  @override
  String get settingsProfileFieldHeight => '身長 (cm)';

  @override
  String get settingsProfileFieldWeight => '体重 (kg)';

  @override
  String get settingsProfileGenderMale => 'Male';

  @override
  String get settingsProfileGenderFemale => 'Female';

  @override
  String get settingsProfileGenderOther => 'Other';

  @override
  String get settingsProfileFieldBloodType => '血液型';

  @override
  String get settingsProfileFieldChronicDiseases => '慢性疾患';

  @override
  String get settingsProfileFieldAllergies => 'アレルギー';

  @override
  String get settingsProfileAllergiesHint => 'カンマで区切る';

  @override
  String get settingsProfileSectionGoals => '目標';

  @override
  String get settingsProfileGoalDailyCalories => '1日のカロリー';

  @override
  String get settingsProfileGoalDailyWater => '1日の水分';

  @override
  String get settingsProfileGoalSleep => '睡眠目標';

  @override
  String get settingsProfileGoalWeeklyExercise => '週間の運動';

  @override
  String get settingsProfileGoalMonthlySavings => '月間の貯蓄';

  @override
  String get settingsProfileGoalYearlyReading => '年間の読書';

  @override
  String get settingsProfileUnitHours => '時間';

  @override
  String get settingsProfileUnitDays => '日';

  @override
  String get settingsProfileUnitBooks => '冊';

  @override
  String get settingsProfileSectionPreferences => '設定';

  @override
  String get settingsProfileFieldLanguage => '言語';

  @override
  String get settingsProfileFieldTheme => 'テーマ';

  @override
  String get settingsProfileUpdateButton => 'プロフィールを更新';

  @override
  String get settingsProfileUpdatedSnack => 'プロフィールを更新しました';

  @override
  String get todayDomainFinance => 'ファイナンス';

  @override
  String get todayDomainEducation => '学習';

  @override
  String get todayDomainLife => 'ライフ';

  @override
  String get todayDomainVehicle => '車両';

  @override
  String get todayGreetingMorning => 'おはようございます';

  @override
  String get todayGreetingAfternoon => 'こんにちは';

  @override
  String get todayGreetingEvening => 'こんばんは';

  @override
  String get todayGreetingNight => 'おやすみなさい';

  @override
  String todayStreakDays(Object days) {
    return '$days日';
  }

  @override
  String get todaySectionQuickAdd => 'クイック追加';

  @override
  String get todayQuickChipWeight => '＋ 体重';

  @override
  String get todayQuickChipMeal => '＋ 食事';

  @override
  String get todayQuickChipTransaction => '＋ 取引';

  @override
  String get todayQuickChipPomodoro => '＋ ポモドーロ';

  @override
  String get todayQuickChipMood => '＋ 気分';

  @override
  String get todayQuickChipKm => '＋ km';

  @override
  String get todaySectionJournal => 'ジャーナル';

  @override
  String get todayJournalHint => '今日は何を考えていますか？';

  @override
  String get todayJournalSave => '保存 →';

  @override
  String get todayJournalDefaultTitle => 'ジャーナル';

  @override
  String get todayMonthJanuary => '1月';

  @override
  String get todayMonthFebruary => '2月';

  @override
  String get todayMonthMarch => '3月';

  @override
  String get todayMonthApril => '4月';

  @override
  String get todayMonthMay => '5月';

  @override
  String get todayMonthJune => '6月';

  @override
  String get todayMonthJuly => '7月';

  @override
  String get todayMonthAugust => '8月';

  @override
  String get todayMonthSeptember => '9月';

  @override
  String get todayMonthOctober => '10月';

  @override
  String get todayMonthNovember => '11月';

  @override
  String get todayMonthDecember => '12月';

  @override
  String get todayWeekdayMonday => '月曜日';

  @override
  String get todayWeekdayTuesday => '火曜日';

  @override
  String get todayWeekdayWednesday => '水曜日';

  @override
  String get todayWeekdayThursday => '木曜日';

  @override
  String get todayWeekdayFriday => '金曜日';

  @override
  String get todayWeekdaySaturday => '土曜日';

  @override
  String get todayWeekdaySunday => '日曜日';

  @override
  String get todayWeekdayShortMon => '月';

  @override
  String get todayWeekdayShortTue => '火';

  @override
  String get todayWeekdayShortWed => '水';

  @override
  String get todayWeekdayShortThu => '木';

  @override
  String get todayWeekdayShortFri => '金';

  @override
  String get todayWeekdayShortSat => '土';

  @override
  String get todayWeekdayShortSun => '日';

  @override
  String get todayTabToday => '今日';

  @override
  String get todayTabAreas => 'エリア';

  @override
  String get todayTabInsights => 'インサイト';

  @override
  String get todayTabMe => 'マイ';

  @override
  String get todayHowComputedHeader => '計算方法';

  @override
  String get todaySleepTitle => '睡眠';

  @override
  String get todaySleepManualEntryHeader => '睡眠の手動入力';

  @override
  String get todaySleepBedtime => '就寝時刻';

  @override
  String get todaySleepWaketime => '起床時刻';

  @override
  String get todaySleepSol => '入眠潜時 (SOL)';

  @override
  String get todaySleepWaso => '中途覚醒 (WASO)';

  @override
  String todayMinutesShort(Object count) {
    return '$count分';
  }

  @override
  String get todaySleepSave => '睡眠データを保存';

  @override
  String get todaySaved => '保存しました';

  @override
  String get todaySectionLast7Days => '過去7日間';

  @override
  String get todayStressTitle => 'ストレス';

  @override
  String get todayStressFactorBreakdownHeader => '要因の内訳';

  @override
  String get todayStressManualInputsHeader => '手動入力（任意）';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD (ms)';

  @override
  String get todayStressInputRestingHr => '安静時心拍数 (bpm)';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX (0〜100)';

  @override
  String get todayStressSave => 'ストレススコアを保存';

  @override
  String get todayStressFactorDefaultSuffix => '（デフォルト）';

  @override
  String get todayDietTitle => '栄養';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '残り $kcal kcal';
  }

  @override
  String get todayDietCustomFoodHeader => 'カスタム食品を追加';

  @override
  String get todayDietFoodNameHint => '食品名';

  @override
  String get todayAddButton => '追加';

  @override
  String get todayHydrationGoalTitle => 'Daily water goal';

  @override
  String get todayHydrationTitle => '水分補給';

  @override
  String get todaySectionQuickAddShort => 'クイック追加';

  @override
  String get todayHydrationCustomMlHint => 'カスタム ml';

  @override
  String get todayHydrationTodaysLogHeader => '今日の記録';

  @override
  String todayHydrationRecordCount(Object count) {
    return '$count 件';
  }

  @override
  String get todayHydrationEmpty => 'まだ記録がありません。';

  @override
  String get todayMedsTitle => '薬とサプリメント';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken / $total 服用済み';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '残り $count';
  }

  @override
  String get todayMedsGroupMeds => '薬';

  @override
  String get todayMedsGroupSupplements => 'サプリメント';

  @override
  String todayMedsMissingHeader(Object count) {
    return '今日の未服用（$count）';
  }

  @override
  String get todayMedsTaken => '服用済み';

  @override
  String get todayMedsTapToTake => 'タップして服用';

  @override
  String get todayMoodTitle => '気分トラッキング';

  @override
  String get todayMoodEnergyLevel => 'エネルギーレベル';

  @override
  String get todayMoodAnxietyLevel => '不安レベル';

  @override
  String get todayMoodEmotionsHeader => '感情';

  @override
  String get todayMoodStressTriggersHeader => 'ストレス要因';

  @override
  String get todayMoodGratitudeHeader => '今日は何に感謝していますか？';

  @override
  String get todayMoodGratitudeHint => '感謝のメモ…';

  @override
  String get todayMoodJournalNoteHeader => 'ジャーナルメモ';

  @override
  String get todayMoodJournalNoteHint => '今日はどんな一日でしたか…';

  @override
  String get todayMoodSelectorHeader => '今日の気分はどうですか？';

  @override
  String get todayMoodLabelVeryBad => 'とても悪い';

  @override
  String get todayMoodLabelBad => '悪い';

  @override
  String get todayMoodLabelNormal => '普通';

  @override
  String get todayMoodLabelGood => '良い';

  @override
  String get todayMoodLabelVeryGood => 'とても良い';

  @override
  String get todayMoodSavedSnack => '気分を保存しました';

  @override
  String get todaySaveButton => '保存';

  @override
  String get todayCardioTitle => '有酸素運動';

  @override
  String get todayCardioCustomMinutesHint => 'カスタム分数';

  @override
  String get todaySaveButtonAlt => '保存';

  @override
  String get todayWorkoutTitle => 'トレーニング';

  @override
  String get todayWorkoutRestDay => '休養日 — トレーニングなし。';

  @override
  String todayWorkoutSetsCompleted(Object done, Object total) {
    return '$done/$total セット完了';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'セット $number';
  }

  @override
  String todayWorkoutRepsLabel(Object count) {
    return '$count 回';
  }

  @override
  String get todayStretchTitle => 'ストレッチとモビリティ';

  @override
  String get todayLifestyleTitle => 'ライフスタイル日記';

  @override
  String get todayLifestyleCaffeine => 'カフェイン';

  @override
  String get todayLifestyleCaffeineSub => '今日のカップ数';

  @override
  String get todayLifestyleAlcohol => 'アルコール';

  @override
  String get todayLifestyleAlcoholSub => '今日のユニット数';

  @override
  String get todayLifestyleScreenTime => 'スクリーンタイム';

  @override
  String get todayLifestyleOutdoorTime => '屋外で過ごした時間';

  @override
  String get todayLifestyleSocial => '社会的交流';

  @override
  String get todayLifestyleSocialSub => '意味のある交流';

  @override
  String get todayLifestyleStressLevel => 'ストレスレベル';

  @override
  String get todayLifestyleStressCalm => '穏やか';

  @override
  String get todayLifestyleStressMax => '最大';

  @override
  String get todayLifestyleNotes => 'メモ';

  @override
  String get todayLifestyleNotesHint => '今日の気づきは…';

  @override
  String get todayLifestyleSave => '日記を保存';

  @override
  String get todayLifestyleSavedSnack => 'ライフスタイル日記を保存しました';

  @override
  String authResetLinkSent(Object email) {
    return 'リセットリンクを $email に送信しました';
  }

  @override
  String authResetFailed(Object error) {
    return 'リセットを送信できませんでした: $error';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '値 ($unit)';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '教育 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 上限超過';
  }

  @override
  String lifeDashboardGoalsStreak(Object habitCount, Object streak) {
    return '$habitCount 個の目標が有効 · $streak 日連続';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '本日 $completed/$total 完了';
  }

  @override
  String lifeQpWeeksLeft(Object weeks) {
    return '残り $weeks 週間';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '優先度 $priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '目標「$title」を削除してもよろしいですか？';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · サイクル $cycle/$total';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$total サイクル · 心拍 64 → 58 bpm';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '「今のペース — つまり四半期ごとの積立、38% の貯蓄 — なら $age 歳で自由になれます。」';
  }

  @override
  String lifeFreedomYearsSwr(Object years) {
    return '$years 年後 · 安全な引き出し率 4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$title プログラムを開始しました';
  }

  @override
  String lifeProjectTitle(Object title) {
    return 'ライフ · $title';
  }

  @override
  String lifeVisionReadQuote(Object count) {
    return '「2025 年 12 月に書き、過去 4 か月で 3 回読み返しました。$count 段落はまだ変わっていません。」';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '本日の記録 ($count)';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, Object count) {
    return '$value $unit • $count 件';
  }

  @override
  String logEditRecordsCount(Object count) {
    return '$count 件';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '値: $value $unit';
  }

  @override
  String onboardingItemsCount(Object count) {
    return '$count 件';
  }

  @override
  String onboardingSetupFailedRetry(Object error) {
    return 'セットアップに失敗しました: $error。もう一度お試しください。';
  }

  @override
  String onboardingSetupFailed(Object error) {
    return 'セットアップに失敗しました: $error';
  }

  @override
  String programsDurationDays(Object days) {
    return '$days 日';
  }

  @override
  String programsGraduationSummary(
    Object programName,
    Object completed,
    Object total,
    Object consistency,
    Object missedSuffix,
  ) {
    return '「$programName」の旅が完了しました。$completed/$total 日にチェックしました（一貫性 $consistency%）$missedSuffix。';
  }

  @override
  String programsGraduationMissedSuffix(Object missedDays) {
    return ' · $missedDays 日スキップ';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '$week 週目が終わり、ほぼ毎日チェックできました（$days/7）。「$program」のリズムに馴染んできています — 今週飛ばしたことがかつてどれほど大変だったか忘れないで。先週は遠く感じたかもしれませんが、今では習慣になりつつあります。このペースは素晴らしいです。';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '$week 週目は $days/7 日、一歩を踏み出しました。体と心が適応しています — 半分を超えており、これは持続可能なペースです。続けられた日に共通していたことは何でしたか？来週もその環境を保つようにしましょう。';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$week 週目は $days/7。少なくありません — ゼロよりずっと良いです。できなかった日のことで自分を責めないで。原因は怠けではなく、きっかけの不足か難易度の高さです。一歩を小さく: 例えば 10 分ではなく 3 分にしてみましょう。来週から始めましょう。';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '$week 週目が終わりました。まだ定着していませんが、それで大丈夫です。たいていの人は最初に転び、立ち上がり、また挑戦します。プログラムはあなたを待ってはいません — いつでも 1 日目から始められます。今週足りなかったものは何でしたか？それを解決して、プログラムに戻りましょう。';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '毎日 $time';
  }

  @override
  String routinesInsightTopRoutine(Object name, Object count) {
    return '$name · 過去 30 日で $count 回';
  }

  @override
  String routinesHealthSyncCompleted(Object count) {
    return '✓ ヘルスデータから $count 件のルーティンを完了しました。';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ 「$name」を本日分として完了しました';
  }

  @override
  String routinesCountRegistered(Object total) {
    return '$total 件のルーティンを保存済み';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · テンプレートから、またはゼロから';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown 件表示中';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '「$name」を削除します。この操作は取り消せません。';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'リマインダー $time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓ 「$name」を更新しました';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ ルーティン「$name」を作成しました';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return '終了: $day.$month.$year';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return '目標: $target · 今日は何をしましたか？';
  }

  @override
  String templatesExpertDesignsTagline(Object count) {
    return '$count 件のエキスパート設計 · 選ぶ → カスタマイズ → 使う';
  }

  @override
  String templatesCount(Object count) {
    return '$count 件のテンプレート';
  }

  @override
  String templatesStepsCount(Object count) {
    return '$count ステップ';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · テンプレート';
  }

  @override
  String templatesItemsCount(Object count) {
    return '$count 件';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '「$title」のカスタマイズは近日公開';
  }

  @override
  String templatesNoResults(Object query) {
    return '「$query」の結果はありません';
  }

  @override
  String get authErrorEmailPasswordRequired => '\"メールアドレスとパスワードが必要です。\"';

  @override
  String get authErrorPasswordPolicy => '\"パスワードがセキュリティ要件を満たしていません。\"';

  @override
  String get authConfirmEmailNotice => '\"メールを確認して、アカウントを認証してください。\"';

  @override
  String get authErrorCredentialsMismatch =>
      '\"メールアドレスかパスワードが一致しません。もう一度お試しになりますか？\"';

  @override
  String get authForgotPasswordTitle => 'パスワードをリセット';

  @override
  String get authForgotPasswordBody => 'リセット用のリンクがメールアドレスに送信されます。';

  @override
  String get authEmailHint => 'メールアドレス';

  @override
  String get authCancel => 'キャンセル';

  @override
  String get authSend => '送信';

  @override
  String get authErrorValidEmailRequired => '\"有効なメールアドレスが必要です。\"';

  @override
  String get authWelcomeTitle => 'LifeOSへ\nようこそ。';

  @override
  String get authWelcomeSubtitle => '\"データはあなたのものです。\"';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'パスワード';

  @override
  String get authForgotPasswordLink => 'パスワードをお忘れですか';

  @override
  String get authPasswordMinHint => '8文字以上';

  @override
  String get authErrorLabel => 'エラー';

  @override
  String get authCreateAccount => 'アカウントを作成';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authLegalPrefix => '続行すると、';

  @override
  String get authTermsOfUse => '利用規約';

  @override
  String get authLegalAnd => 'と';

  @override
  String get authPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get authLegalSuffix => 'に同意したことになります。';

  @override
  String get authSignInTab => 'ログイン';

  @override
  String get authSignUpTab => '新規登録';

  @override
  String get routinesDeleteConfirmTitle => 'ルーティンを削除しますか?';

  @override
  String get routinesDeleteCancel => 'やめる';

  @override
  String get routinesDeleteConfirmButton => '削除';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ 「$name」を今日完了しました';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '「$name」を削除しました';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓ 「$name」を完了しました';
  }

  @override
  String get routineReminderChannelName => 'ルーティンのリマインダー';

  @override
  String get routineReminderChannelDesc => '毎日のルーティンのためのリマインダー';

  @override
  String get routineReminderBodyCalm => 'そっとひと押し：ルーティンが待っています — 準備ができたらどうぞ。';

  @override
  String get routineReminderBodyTough => '言い訳はなし。今日のルーティンを片付けよう — 今すぐ。';

  @override
  String get routineReminderBodyStoic => 'あなたの力の及ぶもの：このルーティン。心を込めて取り組もう。';

  @override
  String get routineReminderActionDone => '完了';

  @override
  String get logEditTopBarLabel => 'ログ · 編集';

  @override
  String get logEditTitle => 'デイリーチェックイン';

  @override
  String get logEditSearchHint => 'カテゴリを検索';

  @override
  String get logEditNoValueYet => 'まだ値がありません';

  @override
  String get logEditNoRecordsYet => 'まだ記録がありません';

  @override
  String get logEditSaveButton => '保存';

  @override
  String get logEditCancelButton => 'キャンセル';

  @override
  String get logEditTextLabel => 'テキスト';

  @override
  String get lifeMilestoneCancelButton => 'キャンセル';

  @override
  String get lifeMilestoneAddButton => '追加';

  @override
  String get healthBodyLastMeasurementMeta => '最終測定 · 今朝 07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '最終更新 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '値';

  @override
  String get healthBloodworkSaveButton => '保存';

  @override
  String get financeBudgetMonthHeader => '今月 · 4月';

  @override
  String get financeSubsRoleTagFinance => 'ファイナンス';

  @override
  String get financeSubsSectionActive => 'アクティブ · 5';

  @override
  String get financeSubsSectionUnused => '未使用 · 2';

  @override
  String get onboardingFlowLifeAppBarTitle => 'ライフ設定';

  @override
  String get onboardingFlowSkip => 'スキップ';

  @override
  String get onboardingFlowNext => '次へ';

  @override
  String get onboardingFlowBuilding => '作成中...';

  @override
  String get onboardingFlowLifeIdentityTitle => 'どんな自分になりたいですか？';

  @override
  String get onboardingFlowLifeIdentitySubtitle => 'なろうとしている自分を表現してください。';

  @override
  String get onboardingFlowLifeIdentityHint =>
      '例：自分の価値観で生き、規律正しく経済的に自立したクリエイター。';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'アイデンティティタグ';

  @override
  String get onboardingFlowLifeDomainTitle => '人生の優先事項';

  @override
  String get onboardingFlowLifeDomainSubtitle => '各分野が人生でどれほど重要か評価してください（1〜5）。';

  @override
  String get onboardingFlowLifeDomainHealth => '健康';

  @override
  String get onboardingFlowLifeDomainFinance => 'ファイナンス';

  @override
  String get onboardingFlowLifeDomainEducation => '教育';

  @override
  String get onboardingFlowLifeDomainRelationships => '人間関係';

  @override
  String get onboardingFlowLifeDomainMindset => 'マインドセット';

  @override
  String get onboardingFlowLifeDomainFreedom => '自由';

  @override
  String get onboardingFlowLifeVisionTitle => '長期的なビジョン';

  @override
  String get onboardingFlowLifeVisionSubtitle => 'さまざまな時間軸で目標を追加しましょう。';

  @override
  String get onboardingFlowLifeAddGoal => '目標を追加';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '期間';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'タイトル';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '測定可能な目標';

  @override
  String get onboardingFlowLifeGoalTargetHint => '例：純資産1,000万円';

  @override
  String get onboardingFlowCancel => 'キャンセル';

  @override
  String get onboardingFlowAdd => '追加';

  @override
  String get onboardingFlowLifeDirectionTitle => '戦略的な方向性';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '今年の決断を導いているものは何ですか？';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '今年の最優先事項';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '例：自分のスタートアップで経済的自立を築く';

  @override
  String get onboardingFlowLifeChangeLabel => '何を変えるべきか';

  @override
  String get onboardingFlowLifeChangeHint => '例：ディープワークの先延ばしをやめる';

  @override
  String get onboardingFlowLifeAlignmentTitle => '整合ルール';

  @override
  String get onboardingFlowLifeAlignmentSubtitle =>
      'どんなときに、その日が目標に沿っていたとみなすべきですか？';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '重要なタスクを少なくとも1つ完了する';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '3時間以上の生産的な時間を記録する';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '毎日のルーティンに従う';

  @override
  String get onboardingFlowLifeAlignmentCustom => 'カスタムルール';

  @override
  String get onboardingFlowLifeFinishButton => 'ライフ設定を完了';

  @override
  String get onboardingFlowEducationAppBarTitle => '学習設定';

  @override
  String get onboardingFlowEducationFocusTitle => '現在の重点';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '今、あなたの主な学習またはキャリアの目標は何ですか？';

  @override
  String get onboardingFlowEducationFocusUniversity => '大学';

  @override
  String get onboardingFlowEducationFocusExam => '試験';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'キャリアチェンジ';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'スキル習得';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '興味タグ';

  @override
  String get onboardingFlowEducationWeeklyTarget => '週間目標';

  @override
  String get onboardingFlowEducationItemsTitle => '学習トピック';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      '現在取り組んでいる講座・書籍・プロジェクトを追加しましょう。';

  @override
  String get onboardingFlowEducationAddItem => 'トピックを追加';

  @override
  String get onboardingFlowEducationAddItemHint => '例：微積分101、Pythonブートキャンプ';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '週間の空き状況';

  @override
  String get onboardingFlowEducationAvailabilitySubtitle => 'どの曜日に勉強できますか？';

  @override
  String get onboardingFlowDayMonday => '月曜日';

  @override
  String get onboardingFlowDayTuesday => '火曜日';

  @override
  String get onboardingFlowDayWednesday => '水曜日';

  @override
  String get onboardingFlowDayThursday => '木曜日';

  @override
  String get onboardingFlowDayFriday => '金曜日';

  @override
  String get onboardingFlowDaySaturday => '土曜日';

  @override
  String get onboardingFlowDaySunday => '日曜日';

  @override
  String get onboardingFlowEducationScheduleTitle => 'スケジュール作成';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      '週の分数を均等に振り分けました。必要に応じて調整してください。';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'まだスケジュールが作成されていません。';

  @override
  String get onboardingFlowEducationReviewTitle => '確認して作成';

  @override
  String get onboardingFlowEducationReviewSubtitle => '学習環境の準備が整いました。';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '重点';

  @override
  String get onboardingFlowEducationReviewActiveItems => 'アクティブなトピック';

  @override
  String get onboardingFlowEducationFinishButton => 'セットアップを完了';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '現在価値（\$）';

  @override
  String get templatesLibraryTitle => 'テンプレートライブラリ';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'テンプレート · $domain';
  }

  @override
  String get templatesScratchRoutine => 'ゼロからルーティン';

  @override
  String get templatesReadyHeading => '既製テンプレート';

  @override
  String get templatesRecommendCta => 'どこから始めればいいか分からない？科学に基づいたスタート地点を提案します。';

  @override
  String get templatesSearchHint => 'テンプレートを検索...';

  @override
  String get templatesDomainAll => 'すべて';

  @override
  String get templatesNoMatch => '一致するテンプレートがありません';

  @override
  String get templatesNotFoundTitle => 'テンプレートが見つかりません';

  @override
  String get templatesNotFoundHeading => 'このテンプレートは存在しません';

  @override
  String templatesIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String get templatesSectionDescription => '説明';

  @override
  String get templatesSectionWhy => 'なぜこれ？';

  @override
  String get templatesSectionContents => '内容';

  @override
  String get templatesSectionEvidence => '科学的根拠';

  @override
  String get templatesUseCta => 'このテンプレートを使う';

  @override
  String get templatesCustomizeFirst => '先にカスタマイズ';

  @override
  String get templatesStartStepByStep => 'ステップごとに開始';

  @override
  String templatesSaveFailed(Object error) {
    return 'ルーティンを保存できませんでした: $error';
  }

  @override
  String templatesAddedToList(Object title) {
    return '✓ 「$title」をルーティンリストに追加しました';
  }

  @override
  String get templatesPlayerTitle => 'ステップごと';

  @override
  String get templatesNoSteps => 'このテンプレートにはステップがありません';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ステップ $number';
  }

  @override
  String get templatesBack => '戻る';

  @override
  String get templatesFinishAddRoutine => '完了してルーティンに追加';

  @override
  String get templatesNextStep => '次のステップ';

  @override
  String templatesAddFailed(Object error) {
    return '追加できませんでした: $error';
  }

  @override
  String get templatesUniversalTitle => 'ライブラリ';

  @override
  String get templatesUniversalSearchHint => 'テンプレート・パネル・プロトコルを検索…';

  @override
  String get templatesUniversalEmptyCategory => 'このカテゴリーにコンテンツがありません';

  @override
  String get categoriesTitle => 'カテゴリー';

  @override
  String get categoriesArchive => 'アーカイブ';

  @override
  String get categoriesEmptyTitle => 'まだカテゴリーがありません';

  @override
  String get categoriesEmptyMessage => '最初のカテゴリーを追加して始めましょう。';

  @override
  String get categoriesSearchHint => 'カテゴリーを検索';

  @override
  String get categoriesNoMatchTitle => '一致なし';

  @override
  String get categoriesNoMatchMessage => '別のキーワードで検索してみてください。';

  @override
  String get categoriesInactive => '非アクティブ';

  @override
  String get categoriesBuiltIn => '標準';

  @override
  String get categoriesUnarchived => 'カテゴリーをアーカイブ解除しました';

  @override
  String get categoriesArchived => 'カテゴリーをアーカイブしました';

  @override
  String get categoriesActionFailed => '操作に失敗しました';

  @override
  String get categoriesLoadFailedTitle => 'カテゴリーを読み込めませんでした';

  @override
  String get categoriesTryAgain => 'もう一度お試しください。';

  @override
  String get categoriesNewCategory => '新しいカテゴリー';

  @override
  String get categoriesFieldTitle => 'タイトル';

  @override
  String get categoriesFieldType => 'タイプ';

  @override
  String get categoriesTypeBoolean => 'ブール（実施／未実施）';

  @override
  String get categoriesTypeNumeric => '数値（kg、分、₺、回数）';

  @override
  String get categoriesTypeText => 'テキスト';

  @override
  String get categoriesTypeScale => 'スケール（1-10、0-5）';

  @override
  String get categoriesFieldUnit => '単位';

  @override
  String get categoriesFieldMin => '最小';

  @override
  String get categoriesFieldMax => '最大';

  @override
  String get categoriesFieldColor => '色';

  @override
  String get categoriesFieldIcon => 'アイコン';

  @override
  String get categoriesCancel => 'キャンセル';

  @override
  String get categoriesCreate => '作成';

  @override
  String get categoriesNameRequired => '名前が必要です';

  @override
  String get categoriesNameTaken => 'その名前は既に使われています';

  @override
  String get categoriesCreated => 'カテゴリーを作成しました';

  @override
  String get categoriesCreateFailed => 'カテゴリーを作成できませんでした';

  @override
  String get categoriesTypeShortBoolean => 'ブール';

  @override
  String get categoriesTypeShortScale => 'スケール';

  @override
  String get categoriesTypeShortNumeric => '数値';

  @override
  String get categoriesDetailFallback => 'カテゴリー';

  @override
  String get categoriesNotFound => 'カテゴリーが見つかりません';

  @override
  String categoriesDetailHeader(Object title) {
    return 'カテゴリー · $title';
  }

  @override
  String get categoriesSectionDetails => '詳細';

  @override
  String get categoriesActive => 'アクティブ';

  @override
  String get categoriesSave => '保存';

  @override
  String get categoriesSectionLogs => 'ログ記録';

  @override
  String get categoriesNoEntries => 'まだ記録がありません。';

  @override
  String get categoriesSectionPlans => 'プラン';

  @override
  String get categoriesAddPlan => 'プランを追加';

  @override
  String get categoriesNoPlans => 'まだプランがありません。';

  @override
  String get categoriesYes => 'はい';

  @override
  String get categoriesNo => 'いいえ';

  @override
  String categoriesSourceLabel(Object source) {
    return '出典: $source';
  }

  @override
  String get categoriesFilterAll => 'すべて';

  @override
  String get categoriesCadenceDaily => '毎日';

  @override
  String get categoriesCadenceWeekly => '毎週';

  @override
  String get categoriesCadenceMonthly => '毎月';

  @override
  String get categoriesCadenceYearly => '毎年';

  @override
  String get categoriesFilterWithNotes => 'メモあり';

  @override
  String get categoriesFilterRecent => '最近';

  @override
  String get categoriesFilter7d => '7日';

  @override
  String get categoriesFilter30d => '30日';

  @override
  String get categoriesFilter90d => '90日';

  @override
  String get categoriesSummaryCount => '記録';

  @override
  String get categoriesSummaryTotal => '合計';

  @override
  String get categoriesSummaryAvg => '平均';

  @override
  String get categoriesNewEntry => '新しい記録';

  @override
  String get categoriesEditEntry => '記録を編集';

  @override
  String get categoriesPickDate => '日付を選択';

  @override
  String get categoriesCompleted => '完了';

  @override
  String get categoriesFieldNote => 'メモ';

  @override
  String get categoriesFieldSource => '出典';

  @override
  String get categoriesDeleteConfirmTitle => 'カテゴリーを削除しますか？';

  @override
  String get categoriesDeleteConfirmBody => 'このカテゴリーのすべての記録が削除されます。';

  @override
  String get categoriesDelete => '削除';

  @override
  String get categoriesNewPlan => '新しいプラン';

  @override
  String get categoriesEditPlan => 'プランを編集';

  @override
  String get categoriesFieldCadence => '頻度';

  @override
  String get categoriesFieldDetailOptional => '詳細（任意）';

  @override
  String get categoriesDeletePlanTitle => 'プランを削除しますか？';

  @override
  String get categoriesDeletePlanBody => 'このプランは完全に削除されます。';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'ステップ $step / $total';
  }

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingContinue => '次へ';

  @override
  String get onboardingInitialize => 'LifeOSを開始';

  @override
  String get onboardingOptionalSuffix => '（任意）';

  @override
  String get onboardingStepActorTitle => 'アクター';

  @override
  String get onboardingStepActorSubtitle =>
      'あなたの身体データは、LifeOSが計算するすべての指標の基礎になります。';

  @override
  String get onboardingGenderLabel => '性別';

  @override
  String get onboardingGenderMale => '男性';

  @override
  String get onboardingGenderFemale => '女性';

  @override
  String get onboardingAgeLabel => '年齢';

  @override
  String get onboardingUnitYears => '歳';

  @override
  String get onboardingHeightLabel => '身長';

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
  String get onboardingStepEngineTitle => 'エンジン';

  @override
  String get onboardingStepEngineSubtitle =>
      '持病・服用中の薬・サプリメント — AIのアドバイスを安全で適切に保つために使われます。';

  @override
  String get onboardingConditionsLabel => '持病';

  @override
  String get onboardingConditionsHint => '例：喘息、高血圧';

  @override
  String get onboardingMedicationsLabel => '服用中の薬';

  @override
  String get onboardingMedicationNamePlaceholder => '薬の名前';

  @override
  String get onboardingMedicationDosePlaceholder => '用量（例：10 mg）';

  @override
  String get onboardingMedicationFreqPlaceholder => '頻度（例：1日1回）';

  @override
  String get onboardingSupplementsLabel => 'サプリメント';

  @override
  String get onboardingSupplementNamePlaceholder => 'サプリ名';

  @override
  String get onboardingSupplementDosePlaceholder => '用量（例：1000 IU）';

  @override
  String get onboardingSupplementFreqPlaceholder => '頻度（例：毎日）';

  @override
  String get onboardingAllergiesLabel => 'アレルギー';

  @override
  String get onboardingAllergiesHint => '例：ピーナッツ、ペニシリン';

  @override
  String get onboardingStepMotionTitle => 'モーション';

  @override
  String get onboardingStepMotionSubtitle => '活動量のベースラインと、確実にトレーニングする曜日を設定します。';

  @override
  String get onboardingActivityLevelLabel => '活動レベル';

  @override
  String get onboardingActivitySedentary => '座りがち';

  @override
  String get onboardingActivitySedentaryDesc => 'デスクワーク中心、ほぼ座って過ごす。';

  @override
  String get onboardingActivityLight => 'やや活動的';

  @override
  String get onboardingActivityLightDesc => '週1〜3回の軽い運動。';

  @override
  String get onboardingActivityModerate => '中程度に活動的';

  @override
  String get onboardingActivityModerateDesc => '週3〜5回の中強度の運動。';

  @override
  String get onboardingActivityVery => 'とても活動的';

  @override
  String get onboardingActivityVeryDesc => '週6回以上の高強度の運動。';

  @override
  String get onboardingActivitySuper => '非常に活動的';

  @override
  String get onboardingActivitySuperDesc => 'アスリート／肉体労働。';

  @override
  String get onboardingWorkoutDaysLabel => 'トレーニング曜日';

  @override
  String get onboardingDayMon => '月';

  @override
  String get onboardingDayTue => '火';

  @override
  String get onboardingDayWed => '水';

  @override
  String get onboardingDayThu => '木';

  @override
  String get onboardingDayFri => '金';

  @override
  String get onboardingDaySat => '土';

  @override
  String get onboardingDaySun => '日';

  @override
  String get onboardingStepRechargeTitle => 'リチャージ';

  @override
  String get onboardingStepRechargeSubtitle => '質の高い睡眠は、他のすべての指標の土台です。';

  @override
  String get onboardingSleepTargetLabel => '目標睡眠時間';

  @override
  String get onboardingUnitHours => '時間';

  @override
  String get onboardingScheduleLabel => 'スケジュール';

  @override
  String get onboardingBedtimeLabel => '就寝';

  @override
  String get onboardingWakeUpLabel => '起床';

  @override
  String get onboardingStepNorthStarTitle => 'ノーススター';

  @override
  String get onboardingStepNorthStarSubtitle => '方向を選んでください。あとは自動で計算します。';

  @override
  String get onboardingGoalLose => '減量';

  @override
  String get onboardingGoalLoseDesc => '除脂肪体重を維持しながら持続的なカロリー不足を保つ。';

  @override
  String get onboardingGoalMaintain => '維持';

  @override
  String get onboardingGoalMaintainDesc => '体重を維持し、パフォーマンスと回復を重視。';

  @override
  String get onboardingGoalGain => '増量';

  @override
  String get onboardingGoalGainDesc => '筋肥大を狙ったカロリー余剰。';

  @override
  String get onboardingDailyFuelLabel => '1日の燃料';

  @override
  String onboardingDailyCalories(Object calories) {
    return '$calories kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'タンパク質';

  @override
  String onboardingProteinGrams(Object grams) {
    return '$grams g';
  }

  @override
  String get resetPasswordTitle => '新しいパスワードを設定';

  @override
  String get resetPasswordBody => 'アカウントの新しいパスワードを入力してください。';

  @override
  String get resetPasswordSubmit => 'パスワードを更新';

  @override
  String get resetPasswordSuccess => 'パスワードを更新しました。';

  @override
  String get resetPasswordFailed => 'パスワードを更新できませんでした。もう一度お試しください。';

  @override
  String get onb2HeroTitle => 'あなたの人生のすべてを見るAI。';

  @override
  String get onb2HeroQuote => '同期をオンにしない限り、何もあなたの端末から出ません。';

  @override
  String get onb2Proof1T => '暗号化';

  @override
  String get onb2Proof1D => 'SQLCipherで端末内に保護。クラウドは任意。';

  @override
  String get onb2Proof2T => 'アカウント不要';

  @override
  String get onb2Proof2D => 'メール不要。最初の1秒からフル機能。';

  @override
  String get onb2Proof3T => 'オンデバイスAI';

  @override
  String get onb2Proof3D => 'Gemmaはあなたのスマホで動く — サーバーなし。';

  @override
  String get onb2Disclaimer =>
      'LifeOSは医療アプリではなく、診断や治療を行いません。表示されるパターンは相関であり、因果ではありません。';

  @override
  String get onb2DisclaimerAck => '了解';

  @override
  String get onb2Start => 'はじめる';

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
  String get onb2IntentTitle => '今いちばん良くしたいことは？';

  @override
  String get onb2IntentSub => 'ひとつ選んで — あなたのツインはここから始まります。あとでいつでも変更できます。';

  @override
  String get onb2IntentSleep => 'より良い睡眠';

  @override
  String get onb2IntentSleepD => 'リズム＋休息';

  @override
  String get onb2IntentEnergy => 'もっと元気に';

  @override
  String get onb2IntentEnergyD => '運動＋栄養';

  @override
  String get onb2IntentMoney => 'お金の管理';

  @override
  String get onb2IntentMoneyD => '予算＋貯蓄';

  @override
  String get onb2IntentFocus => '集中と学び';

  @override
  String get onb2IntentFocusD => 'ディープワーク';

  @override
  String get onb2IntentHabit => '習慣の継続';

  @override
  String get onb2IntentHabitD => 'ルーティン＋連続記録';

  @override
  String get onb2IntentBalance => '全体のバランス';

  @override
  String get onb2IntentBalanceD => '少しずつ全部';

  @override
  String get onb2SkipForNow => '今はスキップ';

  @override
  String get onb2Continue => 'つづける';

  @override
  String get onb2ContextTitle => 'かんたんな質問をいくつか。';

  @override
  String get onb2ContextSub => '重いもの（薬・体組成）は後で — その機能を初めて使うときに。';

  @override
  String get onb2BedtimeQ => 'ふだん何時に寝ますか？';

  @override
  String get onb2BedBefore22 => '22:00より前';

  @override
  String get onb2BedAfter01 => '01:00より後';

  @override
  String get onb2WakeQ => '起床の目標は？';

  @override
  String get onb2WakeVariable => 'まちまち';

  @override
  String get onb2SleepTargetLabel => '目標睡眠時間';

  @override
  String get onb2SkipStep => 'スキップ';

  @override
  String get onb2TwinForming => 'あなたのツインが生まれつつあります。';

  @override
  String get onb2TwinFormingSub => 'あなたの選択から、本物のスタートを編んでいます。';

  @override
  String get onb2SeedRoutineSub => '3ステップ · 毎日';

  @override
  String get onb2SeedTrackingT => 'トラッキング準備完了';

  @override
  String get onb2SeedTrackingD => 'クイック追加＋手動またはHealthKit';

  @override
  String get onb2SeedInsightT => '最初のインサイト目標';

  @override
  String get onb2SeedInsightD => '5日分のデータで最初のパターン';

  @override
  String get onb2Ready => '準備OK';

  @override
  String get onb2RoutineSleep => '夜のクールダウン';

  @override
  String get onb2RoutineEnergy => '朝のエナジールーティン';

  @override
  String get onb2RoutineMoney => '夜の支出記録';

  @override
  String get onb2RoutineFocus => 'ディープフォーカス枠';

  @override
  String get onb2RoutineHabit => '毎日のアンカールーティン';

  @override
  String get onb2RoutineBalance => '夜のバランスルーティン';

  @override
  String get onb2FirstTouchTitle => '今日のワンタップ。';

  @override
  String get onb2FirstTouchSub => '水を記録 — ここからツインが学び始めます。';

  @override
  String get onb2WaterCup => 'コップ一杯の水';

  @override
  String get onb2WaterHint => '飲んだら満たす · 目標2.5L';

  @override
  String get onb2FirstLogCelebrate =>
      '最初のログが入りました。ツインが学び始めました — 5日分のデータで最初のパターンを示します。';

  @override
  String get onb2DoLater => 'あとでやる';

  @override
  String get onb2NotifTitle => '夜のルーティンをお知らせしましょうか？';

  @override
  String get onb2NotifSub => 'メンターの声で、1日最大1回。いつでもオフにできます。';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · メンター';

  @override
  String get onb2NotifPreviewBody => '「夜のクールダウンの時間が近づいています。今日を締めくくる準備はいい？」';

  @override
  String get onb2NotifFootnote => 'スパムなし。ルーティンの時間にだけ、やさしくひと押し。';

  @override
  String get privacyHookPermissionMicro =>
      'Reminders are scheduled on your device — nothing about them leaves it.';

  @override
  String get onb2NotifDecline => '今はオフ';

  @override
  String get onb2NotifAccept => 'リマインドする';

  @override
  String get onb2PaywallTitle => 'ツインをもっと深く？';

  @override
  String get onb2PaywallSub => 'Freeで自由に始められます。Proはより深い分析を解放します。';

  @override
  String get onb2FreeFeatures => '5領域 · クイック追加 · 週間ダイジェスト · ルーティン5件';

  @override
  String get onb2ProFeatures =>
      '無制限ルーティン · オンデバイスAI · 領域横断相関 · HealthKit · 月間ダイジェスト · 暗号化同期';

  @override
  String get onb2ContinueFree => 'Freeでつづける';

  @override
  String get onb2TryPro => 'Proを試す';

  @override
  String get todayNowKickerRoutine => 'いま · ルーティン';

  @override
  String get todayNowKickerBreak => 'いま · ひと息';

  @override
  String get todayNowKickerEvening => 'いま · 一日の締め';

  @override
  String get todayNowMoodSub => '昼のチェックイン · 10秒';

  @override
  String get todayNowEveningTitle => '今日を5分で語ろう。';

  @override
  String get todayNowEveningSub => 'Zレポート · 音声または文字';

  @override
  String get todayNowStartZ => 'Zレポートを開始';

  @override
  String get todayNowTomorrow => 'また明日';

  @override
  String get todayNowComplete => '完了する';

  @override
  String get todayNowSnooze => 'あとで';

  @override
  String get todayNowAllDone => '今日は完了 — あとはパルスを眺めるだけ。';

  @override
  String get todayNowTodayTag => '今日';

  @override
  String get todaySectionPulse => '領域パルス';

  @override
  String get todayArchiveRow => 'アーカイブ — 過去の日々';

  @override
  String get pw2Hero => 'ツインをもっと深く。';

  @override
  String get pw2HeroSub => 'Freeで自由に始められます。Proは領域横断の相関と毎日のオンデバイス分析を解放します。';

  @override
  String get pw2TableTitle => '正直な比較';

  @override
  String get pw2RowDomains => '5領域の基本トラッキング';

  @override
  String get pw2RowQuickAdd => 'クイック追加';

  @override
  String get pw2RowWeekly => '週間ダイジェスト';

  @override
  String get pw2RowRoutines => 'アクティブなルーティン';

  @override
  String get pw2RowTrackers => 'Custom trackers';

  @override
  String get pw2RowAiJournal => 'オンデバイスAIジャーナル分析';

  @override
  String get pw2RowCross => '領域横断の相関';

  @override
  String get pw2RowHealth => 'HealthKit / Health Connect';

  @override
  String get pw2RowMonthly => '月間ダイジェスト';

  @override
  String get pw2RowVoiceZ => '音声Zレポート';

  @override
  String get pw2RowAnalytics => '高度な分析';

  @override
  String get pw2RowSync => '端末間のトラッキング同期';

  @override
  String get pw2RowExport => 'データエクスポート';

  @override
  String get pw2TrialTitle => '14日間トライアル · いつ何が起きる';

  @override
  String get pw2TrialNoSurprise => 'サプライズなし。日付は明確。';

  @override
  String get pw2TrialN1T => '今日 · フルアクセス';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · Proの全機能';
  }

  @override
  String get pw2TrialN2T => '12日目 · まだ無料';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 残り2日 — ストアからいつでも解約できます';
  }

  @override
  String get pw2TrialN3T => '14日目 · 課金開始';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 解約しない限りストアが請求';
  }

  @override
  String get pw2TrialCta => '14日間無料で試す';

  @override
  String get pw2GoPro => 'Proにする';

  @override
  String get pw2GoPlus => 'Plusにする';

  @override
  String pw2PriceCaption(Object price) {
    return '$price/月 · 自動更新 · いつでも解約可';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price/年 · 自動更新 · いつでも解約可';
  }

  @override
  String get pw2PeriodMonthly => '月額';

  @override
  String get pw2PeriodYearly => '年額';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent%お得';
  }

  @override
  String get pw2YearlyTrialNote => '無料トライアルは月額プランのみ — 年額プランはすぐに開始されます。';

  @override
  String get pw2NoTrialNote => 'この製品にトライアルはありません — でもFreeは常にフルで無期限。まず試してみて。';

  @override
  String get pw2StoreFailMsg => 'ストアに接続できません。価格を読み込めませんでした — 接続を確認してください。';

  @override
  String get pw2CtaWaitsPrice => '価格の読み込み後に有効化';

  @override
  String get pw2FreeWorks => 'Freeは常にフルで使えます — 価格が読み込めなくても。';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 =>
      'The one thing that doesn\'t change when you upgrade: your data still stays on your phone — nothing leaves unless you turn on sync.';

  @override
  String get paywallFreeTierPromise =>
      'The free tier will never be pulled out from under you — what\'s free today stays free.';

  @override
  String get twinStateEmpty => 'まだ出会ったばかり。育てるほど、はっきりしていきます。';

  @override
  String get twinStateSparse => '形になってきました — あと数日。';

  @override
  String get twinStateRich => 'あなたをよく知っています。聞きたいことはありますか？';

  @override
  String get twinStateDormant => 'ここにいます、待っています。準備ができたら戻ってきて。';

  @override
  String get twinLabel => 'あなたのツイン';

  @override
  String get healthConnectTitle => 'ヘルスデータを接続';

  @override
  String healthConnectBody(String source) {
    return '歩数・睡眠・心拍数・ワークアウトを$sourceから自動取得。データは端末内で暗号化されたまま。';
  }

  @override
  String get healthConnectCta => '接続';

  @override
  String get healthConnectConnected => '接続済み';

  @override
  String get healthConnectSyncNow => '今すぐ同期';

  @override
  String get healthConnectSyncing => '同期中…';

  @override
  String healthConnectStepsToday(String steps) {
    return '今日 $steps 歩';
  }

  @override
  String get healthConnectDenied => '権限が必要 — 設定でヘルスアクセスを有効に。';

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
  String get routinesTodayHealthTrackedTooltip => 'ヘルスデータから自動で完了';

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
  String get entitlementRepairTitle => 'サブスクリプションを確認できませんでした';

  @override
  String get entitlementRepairBody =>
      '購入はこの端末で有効ですが、サーバーがアカウントと照合できませんでした。再インストールや機種変更でアクセスを失う可能性があります。復元は数秒で完了します。';

  @override
  String get entitlementRepairAction => '購入を復元';

  @override
  String get entitlementRepairBusy => '復元中…';
}
