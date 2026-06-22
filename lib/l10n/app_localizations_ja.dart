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
      'パターンは相関です。強さ ≥ 0.7 は確か · 0.5–0.7 は可能性あり。因果関係を示すものではなく、一緒に動くシグナルです。';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '「$a」が上がると、「$b」も上がる傾向があります。';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '「$a」が上がると、「$b」は下がる傾向があります。';
  }

  @override
  String get brainInsightStrengthLabel => '強さ';

  @override
  String brainInsightDetailMeasured(Object note, Object n, Object r) {
    return '$note\n共通する $n 日で測定 (r = $r)。';
  }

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
  String get brainSettingsDisclaimer =>
      'あなたのブレインは暗号化されてデバイス内に残ります。提案は情報提供のみを目的としており、診断や投資助言ではありません。';

  @override
  String get brainSettingsPrivacyCard =>
      'あなたのブレインは100%デバイス内にあり、暗号化されています（sqlite3mc）。個人データは一切外に出ません。価格・ニュース・天気のための匿名クエリのみが送信されます。';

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
  String get healthLastBloodworkMeta => '最新の検査 · 2月14日 · パネル3';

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
  String get miscWeeklyCardMood => '平均的な気分';

  @override
  String get miscWeeklyCardFocus => '集中時間';

  @override
  String get miscWeeklyCardHabit => '習慣';

  @override
  String get miscWeeklyCardAlignment => 'アライメント';

  @override
  String get miscWeeklyAiRoleTag => '振り返り · AI';

  @override
  String get miscWeeklySectionRetreat => '3つの問いの内省';

  @override
  String get miscWeeklyQuestion1Label => '質問 1';

  @override
  String get miscWeeklyQuestion2Label => '質問 2';

  @override
  String get miscWeeklyQuestion3Label => '質問 3';

  @override
  String get miscWeeklySectionThemes => 'テーマクラウド（過去30日）';

  @override
  String get miscWeeklySaveReport => '週次レポートを保存';

  @override
  String get miscWeeklyPastReports => '過去のレポート（28）';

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
  String get settingsMemoryAddPreviewQuote =>
      '「これをライフのカテゴリに、72%の確信度で保存します。次の会話で考慮します。」';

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
  String get onb2HeroTitle => 'あなたの人生のすべてを見る、唯一のAI。';

  @override
  String get onb2HeroQuote => '何もあなたの端末から出ません。';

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
  String get pw2RowSync => '暗号化クラウド同期＋バックアップ';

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
  String get pw2TrialN2T => '12日目 · リマインド';

  @override
  String pw2TrialN2D(Object date) {
    return '$date ·「2日後に課金」通知';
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
  String get healthSourceApple => 'Apple Health';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => 'ヘルスデータから自動で完了';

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
